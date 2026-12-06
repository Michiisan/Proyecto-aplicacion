import { X, Truck, Package, CheckCircle, Clock, ExternalLink } from 'lucide-react';
import { format } from 'date-fns';
import { es } from 'date-fns/locale';
import type { Order } from '@/types/order';
import { Button } from '@/components/ui/Button';
import {
  PAYMENT_STATUS_VARIANTS,
  FULFILLMENT_STATUS_VARIANTS,
  PAYMENT_STATUS_LABELS,
  FULFILLMENT_STATUS_LABELS,
  deriveLegacyStatus,
} from '@/utils/fulfillment';
import { buildTrackingUrl } from '@/utils/tracking';

interface OrderDetailDrawerProps {
  isOpen: boolean;
  onClose: () => void;
  order: Order;
}

const STATUS_TIMELINE = [
  { key: 'processed_at', label: 'Procesando', icon: Clock },
  { key: 'packed_at', label: 'Empaquetado', icon: Package },
  { key: 'shipped_at', label: 'Enviado', icon: Truck },
  { key: 'delivered_at', label: 'Entregado', icon: CheckCircle },
] as const;

function formatDate(dateStr: string | null): string {
  if (!dateStr) return '';
  return format(new Date(dateStr), "d 'de' MMMM 'de' yyyy, HH:mm", { locale: es });
}

function formatCurrency(cents: number): string {
  return (cents / 100).toLocaleString('es-ES', { style: 'currency', currency: 'EUR' });
}

export function OrderDetailDrawer({ isOpen, onClose, order }: OrderDetailDrawerProps) {
  if (!isOpen) return null;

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
  const trackUrl =
    order.tracking_number && order.tracking_carrier
      ? buildTrackingUrl(order.tracking_carrier, order.tracking_number)
      : null;

  return (
    <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center p-4">
      <div
        className="fixed inset-0 bg-black/50 transition-opacity"
        onClick={onClose}
        aria-hidden="true"
        data-testid="drawer-overlay"
      />
      <div
        className="w-full max-w-2xl bg-white rounded-t-2xl sm:rounded-xl shadow-xl max-h-[90vh] overflow-y-auto animate-slide-up"
        role="dialog"
        aria-modal="true"
        aria-labelledby="drawer-title"
      >
        <div className="flex items-center justify-between p-4 border-b border-gray-200 sticky top-0 bg-white rounded-t-2xl sm:rounded-xl z-10">
          <h2 id="drawer-title" className="text-lg font-semibold text-gray-900">
            Detalles del pedido #{order.id}
          </h2>
          <button
            onClick={onClose}
            className="p-2 rounded-lg text-gray-400 hover:text-gray-600 hover:bg-gray-100 transition-colors"
            aria-label="Cerrar"
          >
            <X className="w-5 h-5" />
          </button>
        </div>
        <div className="p-4 space-y-6">
          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <p className="text-sm text-gray-500">ID del pedido</p>
              <p className="font-mono text-sm text-gray-900">{order.id}</p>
            </div>
            <div>
              <p className="text-sm text-gray-500">Cliente</p>
              <p className="text-sm text-gray-900">{order.customer_email}</p>
            </div>
            <div>
              <p className="text-sm text-gray-500">Fecha</p>
              <p className="text-sm text-gray-900">{formatDate(order.created_at)}</p>
            </div>
            <div>
              <p className="text-sm text-gray-500">Estado general</p>
              <span
                className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${legacyStatusVariant}`}
              >
                {legacyStatusLabel}
              </span>
            </div>
          </div>
          <div className="flex flex-wrap gap-2">
            <div className="flex items-center gap-1.5">
              <span className="text-sm text-gray-500">Estado de pago:</span>
              <span
                className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${paymentStatusVariant}`}
              >
                {paymentStatusLabel}
              </span>
            </div>
            <div className="flex items-center gap-1.5">
              <span className="text-sm text-gray-500">Estado de envío:</span>
              <span
                className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${fulfillmentStatusVariant}`}
              >
                {fulfillmentStatusLabel}
              </span>
            </div>
          </div>
          <div>
            <h3 className="text-sm font-semibold text-gray-900 mb-3">Productos</h3>
            <div className="space-y-3">
              {order.items.map((item, index) => (
                <div key={index} className="flex gap-3 p-3 bg-gray-50 rounded-lg">
                  {item.image && (
                    <img
                      src={item.image}
                      alt={item.name}
                      className="w-16 h-16 object-cover rounded-md"
                    />
                  )}
                  <div className="flex-1 min-w-0">
                    <p className="font-medium text-gray-900 truncate">{item.name}</p>
                    <p className="text-sm text-gray-500">Cantidad: {item.quantity}</p>
                    <p className="text-sm text-gray-900">{formatCurrency(item.price_cents)} c/u</p>
                  </div>
                  <div className="text-right">
                    <p className="font-semibold text-gray-900">
                      {formatCurrency(item.price_cents * item.quantity)}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>
          <div className="border-t border-gray-200 pt-4 space-y-2">
            <div className="flex justify-between text-sm">
              <span className="text-gray-500">Subtotal</span>
              <span className="text-gray-900">{formatCurrency(order.subtotal_cents)}</span>
            </div>
            <div className="flex justify-between text-sm">
              <span className="text-gray-500">Impuestos</span>
              <span className="text-gray-900">{formatCurrency(order.tax_cents)}</span>
            </div>
            {order.shipping_cents > 0 && (
              <div className="flex justify-between text-sm">
                <span className="text-gray-500">Envío</span>
                <span className="text-gray-900">{formatCurrency(order.shipping_cents)}</span>
              </div>
            )}
            <div className="flex justify-between text-base font-semibold border-t border-gray-200 pt-2">
              <span>Total</span>
              <span>{formatCurrency(order.total_cents)}</span>
            </div>
          </div>
          {showTracking && trackUrl && (
            <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
              <h3 className="text-sm font-semibold text-blue-900 mb-3 flex items-center gap-2">
                <Truck className="w-4 h-4" />
                Información de seguimiento
              </h3>
              <div className="grid gap-2 sm:grid-cols-2 text-sm">
                <div>
                  <p className="text-blue-700">Transportista</p>
                  <p className="font-medium text-blue-900">{order.tracking_carrier}</p>
                </div>
                <div>
                  <p className="text-blue-700">Número de seguimiento</p>
                  <p className="font-mono font-medium text-blue-900">{order.tracking_number}</p>
                </div>
              </div>
              <div className="mt-3">
                <a
                  href={trackUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1.5 text-sm font-medium text-blue-700 hover:text-blue-900"
                >
                  Ver en transportista
                  <ExternalLink className="w-3.5 h-3.5" />
                </a>
              </div>
              {order.shipped_at && (
                <p className="text-sm text-blue-700 mt-2">
                  Fecha de envío:{' '}
                  <span className="font-medium">{formatDate(order.shipped_at)}</span>
                </p>
              )}
            </div>
          )}
          {(order.processed_at || order.packed_at || order.shipped_at || order.delivered_at) && (
            <div>
              <h3 className="text-sm font-semibold text-gray-900 mb-3">Cronología de envío</h3>
              <div className="relative pl-4 border-l-2 border-gray-200">
                {STATUS_TIMELINE.map((step, index) => {
                  const timestamp = order[step.key as keyof Order] as string | null;
                  const isCompleted = !!timestamp;
                  const isLast = index === STATUS_TIMELINE.length - 1;
                  return (
                    <div key={step.key} className="relative pb-6 last:pb-0">
                      <div className="absolute left-[-10px] top-0 flex h-5 w-5 items-center justify-center">
                        <div
                          className={`h-2.5 w-2.5 rounded-full border-2 ${
                            isCompleted ? 'bg-blue-600 border-blue-600' : 'bg-white border-gray-300'
                          }`}
                        />
                      </div>
                      <div className="ml-3">
                        <p className={`text-sm ${isCompleted ? 'text-gray-900' : 'text-gray-400'}`}>
                          {step.label}
                        </p>
                        {isCompleted && (
                          <p className="text-xs text-gray-500">{formatDate(timestamp)}</p>
                        )}
                      </div>
                      {!isLast && (
                        <div
                          className="absolute left-[-2px] top-5 h-full w-0.5"
                          style={{
                            background: isCompleted
                              ? 'linear-gradient(to bottom, #3b82f6, #3b82f6)'
                              : 'linear-gradient(to bottom, #e5e7eb, #e5e7eb)',
                          }}
                        />
                      )}
                    </div>
                  );
                })}
              </div>
            </div>
          )}
          <div className="pt-4 border-t border-gray-200">
            <Button onClick={onClose} className="w-full" variant="secondary">
              Cerrar
            </Button>
          </div>
        </div>
      </div>
    </div>
  );
}
