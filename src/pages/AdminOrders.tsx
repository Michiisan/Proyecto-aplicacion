import { useState, useCallback, Suspense, lazy } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useToast } from '@/components/ui/ToastContext';
import { Select } from '@/components/ui/Select';
import { Input } from '@/components/ui/Input';
import { ordersApi } from '@/services/api/orders';
import type { Order, OrderFilters, FulfillmentStatus, PaymentStatus } from '@/types/order';
import type { SortingState } from '@tanstack/react-table';

// Lazy load heavy TanStack Table component and Dialog for code splitting
const OrdersTable = lazy(() =>
  import('@/components/admin/OrdersTable').then(m => ({ default: m.OrdersTable }))
);
const OrderDetailsDialog = lazy(() =>
  import('@/components/admin/OrderDetailsDialog').then(m => ({ default: m.OrderDetailsDialog }))
);

const PAGE_SIZE = 20;

export function AdminOrders() {
  const queryClient = useQueryClient();
  const { showToast } = useToast();
  const [filters, setFilters] = useState<OrderFilters>({
    page: 1,
    pageSize: PAGE_SIZE,
    sortBy: 'created_at',
    sortOrder: 'desc',
  });
  const [fulfillmentStatusFilter, setFulfillmentStatusFilter] = useState('');
  const [sorting, setSorting] = useState<SortingState>([{ id: 'created_at', desc: true }]);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [selectedOrder, setSelectedOrder] = useState<Order | null>(null);

  // Fetch orders
  const { data, isLoading } = useQuery({
    queryKey: ['admin-orders', filters, fulfillmentStatusFilter],
    queryFn: () =>
      ordersApi.list({
        ...filters,
        fulfillment_status: fulfillmentStatusFilter
          ? [fulfillmentStatusFilter as FulfillmentStatus]
          : undefined,
      }),
    placeholderData: prev => prev,
  });

  // Update fulfillment status mutation
  const updateFulfillmentMutation = useMutation({
    mutationFn: ({
      id,
      fulfillment_status,
      tracking_number,
      tracking_carrier,
      tracking_url,
    }: {
      id: string;
      fulfillment_status: FulfillmentStatus;
      tracking_number?: string;
      tracking_carrier?: string;
      tracking_url?: string;
    }) =>
      ordersApi.updateFulfillmentStatus(id, {
        fulfillment_status,
        tracking_number,
        tracking_carrier,
        tracking_url,
      }),
    onSuccess: () => {
      showToast({ type: 'success', title: 'Estado de envío actualizado correctamente' });
      queryClient.invalidateQueries({ queryKey: ['admin-orders'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al actualizar estado de envío' });
    },
  });

  // Update payment status mutation (reembolso)
  const updatePaymentStatusMutation = useMutation({
    mutationFn: ({
      id,
      payment_status,
    }: {
      id: string;
      payment_status: PaymentStatus;
    }) => ordersApi.updatePaymentStatus(id, { payment_status }),
    onSuccess: () => {
      showToast({ type: 'success', title: 'Estado de pago actualizado correctamente' });
      queryClient.invalidateQueries({ queryKey: ['admin-orders'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al actualizar estado de pago' });
    },
  });

  // Delete order mutation
  const deleteOrderMutation = useMutation({
    mutationFn: (id: string) => ordersApi.delete(id),
    onSuccess: () => {
      showToast({ type: 'success', title: 'Orden eliminada correctamente' });
      queryClient.invalidateQueries({ queryKey: ['admin-orders'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al eliminar la orden' });
    },
  });

  // Handle view details
  const handleViewDetails = useCallback((order: Order) => {
    setSelectedOrder(order);
    setDialogOpen(true);
  }, []);

  // Handle fulfillment status change
  const handleUpdateFulfillment = useCallback(
    (
      order: Order,
      newStatus: FulfillmentStatus,
      tracking?: { number: string; carrier: string }
    ) => {
      updateFulfillmentMutation.mutate({
        id: order.id,
        fulfillment_status: newStatus,
        tracking_number: tracking?.number,
        tracking_carrier: tracking?.carrier,
        tracking_url:
          tracking?.number && tracking?.carrier
            ? `https://www.${tracking.carrier.toLowerCase()}.com/track/${tracking.number}`
            : undefined,
      });
    },
    [updateFulfillmentMutation]
  );

  // Handle payment status change (reembolso)
  const handleUpdatePayment = useCallback(
    (order: Order, payment_status: PaymentStatus) => {
      updatePaymentStatusMutation.mutate({ id: order.id, payment_status });
    },
    [updatePaymentStatusMutation]
  );

  // Handle order deletion
  const handleDeleteOrder = useCallback(
    (order: Order) => {
      deleteOrderMutation.mutate(order.id);
    },
    [deleteOrderMutation]
  );

  // Handle filter changes
  const handleFilterChange = useCallback((newFilters: Partial<OrderFilters>) => {
    setFilters(prev => ({ ...prev, ...newFilters, page: 1 }));
  }, []);

  // Handle sorting change
  const handleSortingChange = useCallback((newSorting: SortingState) => {
    setSorting(newSorting);
    if (newSorting.length > 0) {
      const sortBy = newSorting[0].id as OrderFilters['sortBy'];
      const sortOrder = newSorting[0].desc ? 'desc' : 'asc';
      setFilters(prev => ({ ...prev, sortBy, sortOrder, page: 1 }));
    }
  }, []);

  const orders = data || [];
  const totalCount = orders.length; // Note: would need count from API for full pagination
  const pageCount = Math.ceil(totalCount / PAGE_SIZE);
  const currentPage = filters.page ?? 1;

  // Status filter options (using legacy status for backward compatibility)
  const statusOptions = [
    { value: '', label: 'Todos los estados' },
    { value: 'pending', label: 'Pendiente' },
    { value: 'processing', label: 'Procesando' },
    { value: 'shipped', label: 'Enviado' },
    { value: 'delivered', label: 'Entregado' },
    { value: 'cancelled', label: 'Cancelado' },
    { value: 'refunded', label: 'Reembolsado' },
  ];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-[var(--color-text)]">Órdenes</h1>
          <p className="text-[var(--color-text-muted)] mt-1">Gestiona las órdenes de tu tienda</p>
        </div>
      </div>

      {/* Filters */}
      <div className="bg-[var(--color-surface-elevated)] rounded-lg shadow-sm border border-[var(--color-border)] p-4">
        <div className="flex flex-col sm:flex-row gap-4">
          <div className="flex-1">
            <Input
              label="Buscar por email"
              placeholder="cliente@ejemplo.com"
              value={filters.customerEmail || ''}
              onChange={e => handleFilterChange({ customerEmail: e.target.value || undefined })}
            />
          </div>
          <div>
            <Select
              label="Estado"
              options={statusOptions}
              value={filters.status?.join(',') || ''}
              onChange={val => {
                if (val) {
                  handleFilterChange({ status: val.split(',') as Order['status'][] });
                } else {
                  handleFilterChange({ status: undefined });
                }
              }}
              placeholder="Todos los estados"
            />
          </div>
          <div className="flex gap-2">
            <Input
              label="Desde"
              type="date"
              value={filters.dateFrom ? filters.dateFrom.split('T')[0] : ''}
              onChange={e =>
                handleFilterChange({
                  dateFrom: e.target.value ? e.target.value + 'T00:00:00' : undefined,
                })
              }
            />
            <Input
              label="Hasta"
              type="date"
              value={filters.dateTo ? filters.dateTo.split('T')[0] : ''}
              onChange={e =>
                handleFilterChange({
                  dateTo: e.target.value ? e.target.value + 'T23:59:59' : undefined,
                })
              }
            />
          </div>
        </div>
      </div>

      {/* Orders Table */}
      <div className="bg-[var(--color-surface-elevated)] rounded-lg shadow-sm border border-[var(--color-border)]">
        <Suspense
          fallback={<div className="h-80 animate-pulse bg-[var(--color-border)] rounded" />}
        >
          <OrdersTable
            orders={orders}
            isLoading={isLoading}
            onViewDetails={handleViewDetails}
            onUpdateFulfillment={handleUpdateFulfillment}
            onUpdatePayment={handleUpdatePayment}
            onDeleteOrder={handleDeleteOrder}
            pageCount={pageCount}
            currentPage={currentPage - 1}
            onPageChange={page => setFilters(prev => ({ ...prev, page: page + 1 }))}
            pageSize={PAGE_SIZE}
            onPageSizeChange={pageSize => setFilters(prev => ({ ...prev, pageSize, page: 1 }))}
            sorting={sorting}
            onSortingChange={handleSortingChange}
            fulfillmentStatusFilter={fulfillmentStatusFilter}
            onFulfillmentStatusFilterChange={setFulfillmentStatusFilter}
          />
        </Suspense>
      </div>

      {/* Pagination info */}
      <div className="flex items-center justify-between text-sm text-[var(--color-text-muted)]">
        <p>
          Mostrando {orders.length > 0 ? (currentPage - 1) * PAGE_SIZE + 1 : 0} a{' '}
          {Math.min(currentPage * PAGE_SIZE, totalCount)} de {totalCount} órdenes
        </p>
      </div>

      {/* Order Details Dialog */}
      <Suspense
        fallback={
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50" />
        }
      >
        <OrderDetailsDialog
          isOpen={dialogOpen}
          onClose={() => {
            setDialogOpen(false);
            setSelectedOrder(null);
          }}
          order={selectedOrder}
        />
      </Suspense>
    </div>
  );
}
