import { useState } from 'react';
import { format } from 'date-fns';
import { es } from 'date-fns/locale';
import { ChevronLeft, ChevronRight, Truck } from 'lucide-react';
import { useOrders } from '@/hooks/useOrders';
import { useOrderDetails } from '@/hooks/useOrderDetails';
import { OrderDetailDrawer } from '@/components/customer/OrderDetailDrawer';
import { Button } from '@/components/ui/Button';
import {
  PAYMENT_STATUS_VARIANTS,
  FULFILLMENT_STATUS_VARIANTS,
  PAYMENT_STATUS_LABELS,
  FULFILLMENT_STATUS_LABELS,
  deriveLegacyStatus,
} from '@/utils/fulfillment';
import type { Order } from '@/types/order';

interface OrderCardProps {
  order: Order;
  onClick: () => void;
}

function OrderCard({ order, onClick }: OrderCardProps) {
  const paymentStatusVariant = PAYMENT_STATUS_VARIANTS[order.payment_status];
  const paymentStatusLabel = PAYMENT_STATUS_LABELS[order.payment_status];
  const fulfillmentStatusVariant = FULFILLMENT_STATUS_VARIANTS[order.fulfillment_status];
  const fulfillmentStatusLabel = FULFILLMENT_STATUS_LABELS[order.fulfillment_status];
  const legacyStatus = deriveLegacyStatus(order.payment_status, order.fulfillment_status);
  const legacyStatusVariant =
    FULFILLMENT_STATUS_VARIANTS[legacyStatus as keyof typeof FULFILLMENT_STATUS_VARIANTS];
  const legacyStatusLabel =
    FULFILLMENT_STATUS_LABELS[legacyStatus as keyof typeof FULFILLMENT_STATUS_LABELS];

  const showTracking =
    order.fulfillment_status === 'shipped' || order.fulfillment_status === 'delivered';

  function formatCurrency(cents: number): string {
    return (cents / 100).toLocaleString('es-ES', { style: 'currency', currency: 'EUR' });
  }

  function formatDate(dateStr: string): string {
    return format(new Date(dateStr), "d 'de' MMMM 'de' yyyy", { locale: es });
  }

  return (
    <button
      onClick={onClick}
      className="w-full text-left p-4 bg-white border border-gray-200 rounded-lg hover:border-blue-300 hover:shadow-md transition-all cursor-pointer"
    >
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div className="flex items-center gap-4">
          <div className="flex-shrink-0">
            <p className="font-mono text-sm text-gray-500">#{order.id}</p>
            <p className="text-sm text-gray-400">{formatDate(order.created_at)}</p>
          </div>
          <div>
            <p className="font-medium text-gray-900">{order.customer_email}</p>
            <p className="text-sm text-gray-500">
              {order.items.length} producto{order.items.length !== 1 ? 's' : ''}
            </p>
          </div>
        </div>
        <div className="flex flex-col sm:items-end gap-2">
          <p className="font-semibold text-gray-900">{formatCurrency(order.total_cents)}</p>
          <div className="flex flex-wrap items-center gap-1.5">
            <span
              className={`inline-flex items-center px-2 py-0.5 rounded text-xs font-medium ${legacyStatusVariant}`}
            >
              {legacyStatusLabel}
            </span>
            <span
              className={`inline-flex items-center px-2 py-0.5 rounded text-xs font-medium ${paymentStatusVariant}`}
            >
              {paymentStatusLabel}
            </span>
            <span
              className={`inline-flex items-center px-2 py-0.5 rounded text-xs font-medium ${fulfillmentStatusVariant}`}
            >
              {fulfillmentStatusLabel}
            </span>
            {showTracking && order.tracking_carrier && (
              <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded text-xs font-medium bg-blue-50 text-blue-700 border border-blue-200">
                <Truck className="w-3 h-3" />
                {order.tracking_carrier}
              </span>
            )}
          </div>
        </div>
      </div>
    </button>
  );
}

function LoadingSkeleton() {
  return (
    <div className="space-y-4" role="status" aria-label="Cargando pedidos">
      {[1, 2, 3].map(i => (
        <div key={i} className="p-4 bg-white border border-gray-200 rounded-lg animate-pulse">
          <div className="flex gap-4">
            <div className="h-8 w-24 bg-gray-200 rounded" />
            <div className="flex-1 space-y-2">
              <div className="h-4 w-48 bg-gray-200 rounded" />
              <div className="h-3 w-32 bg-gray-200 rounded" />
            </div>
            <div className="h-8 w-24 bg-gray-200 rounded" />
          </div>
        </div>
      ))}
    </div>
  );
}

function EmptyState() {
  return (
    <div className="text-center py-12">
      <div className="mx-auto w-16 h-16 bg-gray-100 rounded-full flex items-center justify-center mb-4">
        <svg
          className="w-8 h-8 text-gray-400"
          fill="none"
          stroke="currentColor"
          viewBox="0 0 24 24"
        >
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={1.5}
            d="M16 11V7a2 2 0 00-2-2H6a2 2 0 002 2v18a2 2 0 002 2h12a2 2 0 002-2v-4"
          />
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={1.5}
            d="M22 5l-6 6-2-2-6 6"
          />
        </svg>
      </div>
      <h3 className="text-lg font-medium text-gray-900 mb-1">No tienes pedidos aún</h3>
      <p className="text-gray-500">Cuando realices tu primera compra, aparecerá aquí.</p>
    </div>
  );
}

function ErrorState({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="text-center py-12">
      <div className="mx-auto w-16 h-16 bg-red-50 rounded-full flex items-center justify-center mb-4">
        <svg className="w-8 h-8 text-red-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={1.5}
            d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"
          />
        </svg>
      </div>
      <h3 className="text-lg font-medium text-gray-900 mb-1">Error al cargar tus pedidos</h3>
      <Button onClick={onRetry} variant="outline" className="mt-2">
        Reintentar
      </Button>
    </div>
  );
}

export function OrderHistory() {
  const [selectedOrder, setSelectedOrder] = useState<Order | null>(null);
  const [page, setPage] = useState(1);

  const PAGE_SIZE = 10;
  const filters = { page, pageSize: PAGE_SIZE };

  const { data: orders = [], isLoading, isError, refetch } = useOrders(filters);

  const { data: orderDetails } = useOrderDetails(selectedOrder?.id || '');

  const handleOrderClick = (order: Order) => {
    setSelectedOrder(order);
  };

  const handleCloseDrawer = () => {
    setSelectedOrder(null);
  };

  const handlePageChange = (newPage: number) => {
    setPage(newPage);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  // Simple check: if we got exactly pageSize items, assume there might be more
  const hasNextPage = orders.length === PAGE_SIZE;

  if (isLoading && orders.length === 0) {
    return (
      <div className="space-y-6">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Mis pedidos</h1>
          <p className="text-gray-500 mt-1">Historial de tus compras</p>
        </div>
        <LoadingSkeleton />
      </div>
    );
  }

  if (isError) {
    return (
      <div className="space-y-6">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Mis pedidos</h1>
          <p className="text-gray-500 mt-1">Historial de tus compras</p>
        </div>
        <ErrorState onRetry={refetch} />
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Mis pedidos</h1>
        <p className="text-gray-500 mt-1">Historial de tus compras</p>
      </div>

      <div className="bg-white rounded-xl border border-gray-200 overflow-hidden">
        {orders.length === 0 ? (
          <EmptyState />
        ) : (
          <>
            <div className="divide-y divide-gray-200">
              {orders.map(order => (
                <OrderCard key={order.id} order={order} onClick={() => handleOrderClick(order)} />
              ))}
            </div>

            <div className="px-4 py-4 border-t border-gray-200">
              <div className="flex items-center justify-center gap-2">
                <Button
                  variant="secondary"
                  onClick={() => handlePageChange(page - 1)}
                  disabled={page <= 1}
                >
                  <ChevronLeft className="w-4 h-4 mr-1" />
                  Anterior
                </Button>
                <span className="text-sm text-gray-500">Página {page}</span>
                <Button
                  variant="secondary"
                  onClick={() => handlePageChange(page + 1)}
                  disabled={!hasNextPage}
                >
                  Siguiente
                  <ChevronRight className="w-4 h-4 ml-1" />
                </Button>
              </div>
            </div>
          </>
        )}
      </div>

      <OrderDetailDrawer
        isOpen={!!selectedOrder}
        onClose={handleCloseDrawer}
        order={orderDetails || selectedOrder!}
      />
    </div>
  );
}
