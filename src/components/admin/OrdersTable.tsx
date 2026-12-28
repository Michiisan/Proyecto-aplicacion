import { useCallback, useMemo, useState } from 'react';
import {
  useTable,
  flexRender,
  type SortingState,
  type PaginationState,
} from '@tanstack/react-table';
import {
  createColumnHelper,
  coreFeatures,
  rowSortingFeature,
  columnVisibilityFeature,
} from '@tanstack/table-core';
import type { Order, PaymentStatus, FulfillmentStatus } from '@/types/order';
import { Button } from '@/components/ui/Button';
import { Badge } from '@/components/ui/Badge';
import { Select } from '@/components/ui/Select';
import { formatCurrency } from '@/utils/format';
import {
  PAYMENT_STATUS_LABELS,
  PAYMENT_STATUS_VARIANTS,
  FULFILLMENT_STATUS_LABELS,
  FULFILLMENT_STATUS_VARIANTS,
} from '@/utils/fulfillment';
import { TrackingModal } from './TrackingModal';

interface OrdersTableProps {
  orders: Order[];
  isLoading: boolean;
  onViewDetails: (order: Order) => void;
  onUpdateFulfillment: (
    order: Order,
    newStatus: FulfillmentStatus,
    tracking?: { number: string; carrier: string }
  ) => void;
  onUpdatePayment?: (order: Order, payment_status: PaymentStatus) => void;
  onDeleteOrder?: (order: Order) => void;
  pageCount: number;
  currentPage: number;
  onPageChange: (page: number) => void;
  pageSize: number;
  onPageSizeChange: (pageSize: number) => void;
  sorting: SortingState;
  onSortingChange: (sorting: SortingState) => void;
  fulfillmentStatusFilter?: string;
  onFulfillmentStatusFilterChange?: (status: string) => void;
}

const columnHelper = createColumnHelper();

// Valid fulfillment transitions (only when payment_status = paid)
const VALID_FULFILLMENT_TRANSITIONS: Record<FulfillmentStatus, FulfillmentStatus[]> = {
  pending: ['processing', 'cancelled'],
  processing: ['packed', 'cancelled'],
  packed: ['shipped', 'cancelled'],
  shipped: ['delivered', 'cancelled'],
  delivered: ['cancelled'],
  cancelled: [],
};

export function OrdersTable({
  orders,
  isLoading,
  onViewDetails,
  onUpdateFulfillment,
  onUpdatePayment,
  onDeleteOrder,
  pageCount,
  currentPage,
  onPageChange,
  pageSize,
  onPageSizeChange,
  sorting,
  onSortingChange,
  fulfillmentStatusFilter,
  onFulfillmentStatusFilterChange,
}: OrdersTableProps) {
  const [trackingModalOpen, setTrackingModalOpen] = useState(false);
  const [pendingOrder, setPendingOrder] = useState<Order | null>(null);
  const [pendingStatus, setPendingStatus] = useState<FulfillmentStatus | null>(null);

  const handleTrackingConfirm = (data: { carrier: string; trackingNumber: string }) => {
    if (pendingOrder && pendingStatus) {
      onUpdateFulfillment(pendingOrder, pendingStatus, {
        number: data.trackingNumber,
        carrier: data.carrier,
      });
    }
    setTrackingModalOpen(false);
    setPendingOrder(null);
    setPendingStatus(null);
  };

  const handleTrackingCancel = () => {
    setTrackingModalOpen(false);
    setPendingOrder(null);
    setPendingStatus(null);
  };

  const handleRefund = useCallback(
    (order: Order) => {
      if (order.payment_status !== 'paid') return;
      if (!window.confirm(`¿Reembolsar la orden #${order.id.slice(0, 8)}?`)) return;
      if (onUpdatePayment) {
        onUpdatePayment(order, 'refunded');
      }
    },
    [onUpdatePayment]
  );

  const handleDeleteOrder = useCallback(
    (order: Order) => {
      if (!onDeleteOrder) return;
      if (!window.confirm(`¿Eliminar definitivamente la orden #${order.id.slice(0, 8)}?`)) return;
      onDeleteOrder(order);
    },
    [onDeleteOrder]
  );

  const fulfillmentStatusOptions = [
    { value: '', label: 'Todos los estados de envío' },
    { value: 'pending', label: 'Pendiente' },
    { value: 'processing', label: 'Procesando' },
    { value: 'packed', label: 'Empaquetado' },
    { value: 'shipped', label: 'Enviado' },
    { value: 'delivered', label: 'Entregado' },
    { value: 'cancelled', label: 'Cancelado' },
  ];

  const columns = useMemo(
    () => [
      columnHelper.accessor('id', {
        header: 'ID',
        cell: info => (
          <span className="font-mono text-xs text-gray-500">{info.getValue().slice(0, 8)}...</span>
        ),
      }),
      columnHelper.accessor('customer_email', {
        header: 'Cliente',
        cell: info => info.getValue(),
      }),
      columnHelper.accessor('total_cents', {
        header: 'Total',
        cell: info => formatCurrency(info.getValue()),
      }),
      columnHelper.accessor('payment_status', {
        header: 'Estado de pago',
        cell: info => {
          const status = info.getValue() as PaymentStatus;
          return (
            <Badge variant={PAYMENT_STATUS_VARIANTS[status]}>{PAYMENT_STATUS_LABELS[status]}</Badge>
          );
        },
      }),
      columnHelper.accessor('fulfillment_status', {
        header: 'Estado de envío',
        cell: info => {
          const status = info.getValue() as FulfillmentStatus;
          return (
            <Badge variant={FULFILLMENT_STATUS_VARIANTS[status]}>
              {FULFILLMENT_STATUS_LABELS[status]}
            </Badge>
          );
        },
      }),
      columnHelper.accessor('created_at', {
        header: 'Fecha',
        cell: info =>
          new Date(info.getValue()).toLocaleDateString('es-ES', {
            day: '2-digit',
            month: '2-digit',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
          }),
      }),
      columnHelper.display({
        id: 'actions',
        header: 'Acciones',
        cell: info => {
          const order = info.row.original as Order;
          const canFulfill = order.payment_status === 'paid';
          const validNextStatuses = VALID_FULFILLMENT_TRANSITIONS[order.fulfillment_status] || [];

          return (
            <div className="flex items-center gap-2">
              <Button variant="ghost" size="sm" onClick={() => onViewDetails(order)}>
                Ver
              </Button>
              {canFulfill && validNextStatuses.length > 0 && (
                <select
                  className="text-sm border border-gray-300 rounded px-2 py-1 bg-white"
                  onChange={e => {
                    const newStatus = e.target.value as FulfillmentStatus;
                    if (newStatus === 'shipped') {
                      setPendingOrder(order);
                      setPendingStatus(newStatus);
                      setTrackingModalOpen(true);
                    } else {
                      onUpdateFulfillment(order, newStatus);
                    }
                    // Reset select
                    e.target.value = '';
                  }}
                  disabled={validNextStatuses.length === 0}
                >
                  <option value="" disabled selected>
                    Cambiar estado
                  </option>
                  {validNextStatuses.map(s => (
                    <option key={s} value={s}>
                      {FULFILLMENT_STATUS_LABELS[s]}
                    </option>
                  ))}
                </select>
              )}
              {order.payment_status === 'paid' && onUpdatePayment && (
                <Button
                  variant="outline"
                  size="sm"
                  onClick={() => handleRefund(order)}
                  className="bg-amber-50 hover:bg-amber-100 text-amber-800 border-amber-200"
                >
                  Reembolsar
                </Button>
              )}
              {onDeleteOrder && (
                <Button
                  variant="danger"
                  size="sm"
                  onClick={() => handleDeleteOrder(order)}
                  className="text-xs"
                >
                  Eliminar
                </Button>
              )}
            </div>
          );
        },
      }),
    ],
    [
      onViewDetails,
      onUpdateFulfillment,
      onUpdatePayment,
      onDeleteOrder,
      handleRefund,
      handleDeleteOrder,
    ]
  );

  const table = useTable({
    data: orders,
    columns,
    features: {
      ...coreFeatures,
      rowSortingFeature,
      columnVisibilityFeature,
    },
    state: {
      sorting,
      pagination: {
        pageIndex: currentPage,
        pageSize,
      } as PaginationState,
    },
    onSortingChange: (updater: SortingState | ((prev: SortingState) => SortingState)) => {
      onSortingChange(typeof updater === 'function' ? updater(sorting) : updater);
    },
    onPaginationChange: (
      updater: PaginationState | ((prev: PaginationState) => PaginationState)
    ) => {
      const next =
        typeof updater === 'function' ? updater({ pageIndex: currentPage, pageSize }) : updater;
      onPageChange(next.pageIndex);
      onPageSizeChange(next.pageSize);
    },
    manualPagination: true,
    manualSorting: true,
    pageCount,
  });

  if (isLoading) {
    return (
      <div className="overflow-x-auto">
        <table className="w-full">
          <thead>
            <tr className="border-b border-gray-200">
              {columns.map((col, i) => (
                <th
                  key={i}
                  className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                >
                  {col.id === 'actions' ? 'Acciones' : String(col.id)}
                </th>
              ))}
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-200">
            {Array.from({ length: 5 }).map((_, i) => (
              <tr key={i}>
                {columns.map((_, j) => (
                  <td key={j} className="px-4 py-3">
                    <div className="h-4 bg-gray-200 animate-pulse rounded w-3/4" />
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    );
  }

  if (orders.length === 0) {
    return (
      <div className="text-center py-12">
        <p className="text-gray-500 mb-4">No hay órdenes</p>
      </div>
    );
  }

  return (
    <div className="space-y-4">
      {/* Fulfillment Status Filter */}
      {onFulfillmentStatusFilterChange && (
        <div className="bg-white rounded-lg border border-gray-200 p-4">
          <Select
            label="Filtrar por estado de envío"
            options={fulfillmentStatusOptions}
            value={fulfillmentStatusFilter || ''}
            onChange={onFulfillmentStatusFilterChange}
            placeholder="Todos los estados de envío"
            className="max-w-xs"
          />
        </div>
      )}

      <div className="overflow-x-auto">
        <table className="min-w-full divide-y divide-gray-200">
          <thead className="bg-gray-50">
            {table.getHeaderGroups().map(headerGroup => (
              <tr key={headerGroup.id}>
                {headerGroup.headers.map(header => (
                  <th
                    key={header.id}
                    className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer hover:bg-gray-100 select-none"
                    onClick={header.column.getToggleSortingHandler()}
                    style={{ userSelect: 'none' }}
                  >
                    <div className="flex items-center gap-1">
                      {flexRender(header.column.columnDef.header, header.getContext())}
                      {{
                        asc: ' ↑',
                        desc: ' ↓',
                      }[header.column.getIsSorted() as string] ?? null}
                    </div>
                  </th>
                ))}
              </tr>
            ))}
          </thead>
          <tbody className="bg-white divide-y divide-gray-200">
            {table.getRowModel().rows.map(row => (
              <tr key={row.id} className="hover:bg-gray-50">
                {row.getVisibleCells().map(cell => (
                  <td key={cell.id} className="px-4 py-3 whitespace-nowrap text-sm text-gray-900">
                    {flexRender(cell.column.columnDef.cell, cell.getContext())}
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Tracking Modal */}
      <TrackingModal
        isOpen={trackingModalOpen}
        onConfirm={handleTrackingConfirm}
        onCancel={handleTrackingCancel}
      />
    </div>
  );
}
