import type { Order } from '@/types/order';
import { Badge } from '@/components/ui/Badge';
import { formatCurrency } from '@/utils/format';
import {
  PAYMENT_STATUS_LABELS,
  PAYMENT_STATUS_VARIANTS,
  FULFILLMENT_STATUS_LABELS,
  FULFILLMENT_STATUS_VARIANTS,
} from '@/utils/fulfillment';

interface RecentOrdersTableProps {
  orders: Order[];
  isLoading?: boolean;
  onViewDetails?: (order: Order) => void;
}

export function RecentOrdersTable({
  orders,
  isLoading = false,
  onViewDetails,
}: RecentOrdersTableProps) {
  if (isLoading) {
    return (
      <div className="space-y-3" role="status" aria-label="Cargando órdenes recientes">
        {Array.from({ length: 5 }).map((_, i) => (
          <div
            key={i}
            className="animate-pulse flex items-center justify-between p-3 bg-gray-50 rounded-lg"
          >
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 bg-gray-200 rounded" />
              <div className="space-y-1">
                <div className="h-4 bg-gray-200 rounded w-24" />
                <div className="h-3 bg-gray-200 rounded w-32" />
              </div>
            </div>
            <div className="flex items-center gap-3">
              <div className="h-5 bg-gray-200 rounded w-20" />
              <div className="h-5 bg-gray-200 rounded w-16" />
            </div>
          </div>
        ))}
      </div>
    );
  }

  if (orders.length === 0) {
    return (
      <div className="text-center py-8">
        <svg
          className="w-12 h-12 mx-auto text-gray-400 mb-3"
          fill="none"
          stroke="currentColor"
          viewBox="0 0 24 24"
          aria-hidden="true"
        >
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={1.5}
            d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"
          />
        </svg>
        <p className="text-gray-500">No hay órdenes recientes</p>
      </div>
    );
  }

  return (
    <div className="space-y-3">
      {orders.map(order => (
        <div
          key={order.id}
          className="flex items-center justify-between p-3 bg-white rounded-lg border border-gray-100 hover:border-gray-200 transition-colors cursor-pointer"
          onClick={() => onViewDetails?.(order)}
          role="button"
          tabIndex={0}
          onKeyDown={e => (e.key === 'Enter' || e.key === ' ') && onViewDetails?.(order)}
        >
          <div className="flex items-center gap-3 flex-1 min-w-0">
            <div className="w-10 h-10 bg-gray-100 rounded-lg flex items-center justify-center flex-shrink-0">
              <svg
                className="w-5 h-5 text-gray-400"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
                aria-hidden="true"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"
                />
              </svg>
            </div>
            <div className="min-w-0">
              <p className="text-sm font-medium text-gray-900 truncate">#{order.id.slice(0, 8)}</p>
              <p className="text-xs text-gray-500 truncate">{order.customer_email}</p>
            </div>
          </div>
          <div className="flex items-center gap-4 ml-4">
            <span className="text-sm font-medium text-gray-900 whitespace-nowrap">
              {formatCurrency(order.total_cents)}
            </span>
            <div className="flex items-center gap-2">
              <Badge
                variant={PAYMENT_STATUS_VARIANTS[order.payment_status]}
                className="whitespace-nowrap"
              >
                {PAYMENT_STATUS_LABELS[order.payment_status]}
              </Badge>
              <Badge
                variant={FULFILLMENT_STATUS_VARIANTS[order.fulfillment_status]}
                className="whitespace-nowrap"
              >
                {FULFILLMENT_STATUS_LABELS[order.fulfillment_status]}
              </Badge>
            </div>
            <span className="text-xs text-gray-500 whitespace-nowrap">
              {new Date(order.created_at).toLocaleDateString('es-ES', {
                day: '2-digit',
                month: '2-digit',
                year: 'numeric',
              })}
            </span>
          </div>
        </div>
      ))}
    </div>
  );
}
