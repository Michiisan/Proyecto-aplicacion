import { useMemo } from 'react';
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
import type { Order } from '@/types/order';
import { Button } from '@/components/ui/Button';
import { Badge } from '@/components/ui/Badge';
import { formatCurrency } from '@/utils/format';

interface OrdersTableProps {
  orders: Order[];
  isLoading: boolean;
  onViewDetails: (order: Order) => void;
  onUpdateStatus: (order: Order, newStatus: Order['status']) => void;
  pageCount: number;
  currentPage: number;
  onPageChange: (page: number) => void;
  pageSize: number;
  onPageSizeChange: (pageSize: number) => void;
  sorting: SortingState;
  onSortingChange: (sorting: SortingState) => void;
}

const columnHelper = createColumnHelper();

const STATUS_LABELS: Record<Order['status'], string> = {
  pending: 'Pendiente',
  processing: 'Procesando',
  shipped: 'Enviado',
  delivered: 'Entregado',
  cancelled: 'Cancelado',
  refunded: 'Reembolsado',
};

const STATUS_VARIANTS: Record<
  Order['status'],
  'default' | 'info' | 'warning' | 'success' | 'danger'
> = {
  pending: 'default',
  processing: 'info',
  shipped: 'warning',
  delivered: 'success',
  cancelled: 'danger',
  refunded: 'default',
};

// Valid status transitions
const VALID_TRANSITIONS: Record<Order['status'], Order['status'][]> = {
  pending: ['processing', 'cancelled'],
  processing: ['shipped', 'cancelled'],
  shipped: ['delivered', 'cancelled'],
  delivered: ['refunded'],
  cancelled: [],
  refunded: [],
};

export function OrdersTable({
  orders,
  isLoading,
  onViewDetails,
  onUpdateStatus,
  pageCount,
  currentPage,
  onPageChange,
  pageSize,
  onPageSizeChange,
  sorting,
  onSortingChange,
}: OrdersTableProps) {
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
      columnHelper.accessor('status', {
        header: 'Estado',
        cell: info => {
          const status = info.getValue() as Order['status'];
          return <Badge variant={STATUS_VARIANTS[status]}>{STATUS_LABELS[status]}</Badge>;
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
          const validNextStatuses = VALID_TRANSITIONS[order.status] || [];

          return (
            <div className="flex items-center gap-2">
              <Button variant="ghost" size="sm" onClick={() => onViewDetails(order)}>
                Ver
              </Button>
              {validNextStatuses.length > 0 && (
                <select
                  className="text-sm border border-gray-300 rounded px-2 py-1 bg-white"
                  onChange={e => onUpdateStatus(order, e.target.value as Order['status'])}
                  disabled={validNextStatuses.length === 0}
                >
                  <option value="" disabled selected>
                    Cambiar estado
                  </option>
                  {validNextStatuses.map(s => (
                    <option key={s} value={s}>
                      {STATUS_LABELS[s]}
                    </option>
                  ))}
                </select>
              )}
            </div>
          );
        },
      }),
    ],
    [onViewDetails, onUpdateStatus]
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
  );
}
