import { useState, useCallback } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useToast } from '@/components/ui/ToastContext';
import { OrdersTable } from '@/components/admin/OrdersTable';
import { OrderDetailsDialog } from '@/components/admin/OrderDetailsDialog';
import { Select } from '@/components/ui/Select';
import { Input } from '@/components/ui/Input';
import { ordersApi } from '@/services/api/orders';
import type { Order, OrderFilters } from '@/types/order';
import type { SortingState } from '@tanstack/react-table';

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
  const [sorting, setSorting] = useState<SortingState>([{ id: 'created_at', desc: true }]);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [selectedOrder, setSelectedOrder] = useState<Order | null>(null);

  // Fetch orders
  const { data, isLoading } = useQuery({
    queryKey: ['admin-orders', filters],
    queryFn: () => ordersApi.list(filters),
    placeholderData: prev => prev,
  });

  // Update order status mutation
  const updateStatusMutation = useMutation({
    mutationFn: ({ id, status }: { id: string; status: Order['status'] }) =>
      ordersApi.updateStatus(id, status),
    onSuccess: () => {
      showToast({ type: 'success', title: 'Estado actualizado correctamente' });
      queryClient.invalidateQueries({ queryKey: ['admin-orders'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al actualizar estado' });
    },
  });

  // Handle view details
  const handleViewDetails = useCallback((order: Order) => {
    setSelectedOrder(order);
    setDialogOpen(true);
  }, []);

  // Handle status change
  const handleUpdateStatus = useCallback(
    (order: Order, newStatus: Order['status']) => {
      updateStatusMutation.mutate({ id: order.id, status: newStatus });
    },
    [updateStatusMutation]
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

  // Status filter options
  const statusOptions = [
    { value: '', label: 'Todos los estados' },
    { value: 'pending', label: 'Pendiente' },
    { value: 'processing', label: 'Procesando' },
    { value: 'shipped', label: 'Enviado' },
    { value: 'delivered', label: 'Entregado' },
    { value: 'cancelled', label: 'Cancelado' },
  ];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Órdenes</h1>
          <p className="text-gray-500 mt-1">Gestiona las órdenes de tu tienda</p>
        </div>
      </div>

      {/* Filters */}
      <div className="bg-white rounded-lg shadow-sm border border-gray-200 p-4">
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
              onChange={e => {
                const val = e.target.value;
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
      <div className="bg-white rounded-lg shadow-sm border border-gray-200">
        <OrdersTable
          orders={orders}
          isLoading={isLoading}
          onViewDetails={handleViewDetails}
          onUpdateStatus={handleUpdateStatus}
          pageCount={pageCount}
          currentPage={currentPage - 1}
          onPageChange={page => setFilters(prev => ({ ...prev, page: page + 1 }))}
          pageSize={PAGE_SIZE}
          onPageSizeChange={pageSize => setFilters(prev => ({ ...prev, pageSize, page: 1 }))}
          sorting={sorting}
          onSortingChange={handleSortingChange}
        />
      </div>

      {/* Pagination info */}
      <div className="flex items-center justify-between text-sm text-gray-500">
        <p>
          Mostrando {orders.length > 0 ? (currentPage - 1) * PAGE_SIZE + 1 : 0} a{' '}
          {Math.min(currentPage * PAGE_SIZE, totalCount)} de {totalCount} órdenes
        </p>
      </div>

      {/* Order Details Dialog */}
      <OrderDetailsDialog
        isOpen={dialogOpen}
        onClose={() => {
          setDialogOpen(false);
          setSelectedOrder(null);
        }}
        order={selectedOrder}
      />
    </div>
  );
}
