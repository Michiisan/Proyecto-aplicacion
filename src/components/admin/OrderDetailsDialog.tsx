import { Dialog, DialogContent, DialogHeader, DialogTitle } from '@/components/ui/Dialog';
import { Button } from '@/components/ui/Button';
import { Badge } from '@/components/ui/Badge';
import { formatCurrency } from '@/utils/format';
import type { Order } from '@/types/order';
import {
  PAYMENT_STATUS_LABELS,
  PAYMENT_STATUS_VARIANTS,
  FULFILLMENT_STATUS_LABELS,
  FULFILLMENT_STATUS_VARIANTS,
} from '@/utils/fulfillment';

interface OrderDetailsDialogProps {
  isOpen: boolean;
  onClose: () => void;
  order: Order | null;
}

export function OrderDetailsDialog({ isOpen, onClose, order }: OrderDetailsDialogProps) {
  if (!isOpen || !order) return null;

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className="max-w-3xl max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>Detalles de la orden #{order.id.slice(0, 8)}</DialogTitle>
        </DialogHeader>

        <div className="space-y-6">
          {/* Order Info */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4 p-4 bg-gray-50 rounded-lg">
            <div>
              <p className="text-sm text-gray-500">ID de la orden</p>
              <p className="font-mono text-sm">{order.id}</p>
            </div>
            <div>
              <p className="text-sm text-gray-500">Cliente</p>
              <p>{order.customer_email}</p>
            </div>
            <div>
              <p className="text-sm text-gray-500">Estado de pago</p>
              <Badge variant={PAYMENT_STATUS_VARIANTS[order.payment_status]}>
                {PAYMENT_STATUS_LABELS[order.payment_status]}
              </Badge>
            </div>
            <div>
              <p className="text-sm text-gray-500">Estado de envío</p>
              <Badge variant={FULFILLMENT_STATUS_VARIANTS[order.fulfillment_status]}>
                {FULFILLMENT_STATUS_LABELS[order.fulfillment_status]}
              </Badge>
            </div>
            <div>
              <p className="text-sm text-gray-500">Fecha</p>
              <p>
                {new Date(order.created_at).toLocaleDateString('es-ES', {
                  day: '2-digit',
                  month: '2-digit',
                  year: 'numeric',
                  hour: '2-digit',
                  minute: '2-digit',
                })}
              </p>
            </div>
            <div>
              <p className="text-sm text-gray-500">Stripe Session</p>
              <p className="font-mono text-sm text-gray-600">
                {order.stripe_session_id ? order.stripe_session_id.slice(0, 20) + '...' : '—'}
              </p>
            </div>
            <div className="md:col-span-2">
              <p className="text-sm text-gray-500">Última actualización</p>
              <p>
                {new Date(order.updated_at).toLocaleDateString('es-ES', {
                  day: '2-digit',
                  month: '2-digit',
                  year: 'numeric',
                  hour: '2-digit',
                  minute: '2-digit',
                })}
              </p>
            </div>
          </div>

          {/* Tracking Info (if shipped/delivered) */}
          {(order.fulfillment_status === 'shipped' || order.fulfillment_status === 'delivered') && (
            <div className="p-4 bg-blue-50 border border-blue-200 rounded-lg">
              <h4 className="font-medium text-blue-900 mb-2">Información de seguimiento</h4>
              <div className="grid grid-cols-1 md:grid-cols-3 gap-4 text-sm">
                {order.tracking_carrier && (
                  <div>
                    <p className="text-blue-700">Transportista</p>
                    <p className="font-medium">{order.tracking_carrier}</p>
                  </div>
                )}
                {order.tracking_number && (
                  <div>
                    <p className="text-blue-700">Número de seguimiento</p>
                    <p className="font-mono font-medium">{order.tracking_number}</p>
                  </div>
                )}
                {order.tracking_url && (
                  <div>
                    <p className="text-blue-700">URL de seguimiento</p>
                    <a
                      href={order.tracking_url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="text-blue-600 hover:underline font-mono text-sm"
                    >
                      Ver en transportista
                    </a>
                  </div>
                )}
                {order.shipped_at && (
                  <div className="md:col-span-3">
                    <p className="text-blue-700">Fecha de envío</p>
                    <p>
                      {new Date(order.shipped_at).toLocaleDateString('es-ES', {
                        day: '2-digit',
                        month: '2-digit',
                        year: 'numeric',
                        hour: '2-digit',
                        minute: '2-digit',
                      })}
                    </p>
                  </div>
                )}
                {order.delivered_at && (
                  <div className="md:col-span-3">
                    <p className="text-blue-700">Fecha de entrega</p>
                    <p>
                      {new Date(order.delivered_at).toLocaleDateString('es-ES', {
                        day: '2-digit',
                        month: '2-digit',
                        year: 'numeric',
                        hour: '2-digit',
                        minute: '2-digit',
                      })}
                    </p>
                  </div>
                )}
              </div>
            </div>
          )}

          {/* Items */}
          <div>
            <h3 className="text-lg font-semibold mb-4">Productos</h3>
            <div className="border border-gray-200 rounded-lg overflow-hidden">
              <table className="w-full">
                <thead className="bg-gray-50">
                  <tr>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Producto
                    </th>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Precio unit.
                    </th>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Cantidad
                    </th>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Subtotal
                    </th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-200">
                  {order.items.map((item, index) => (
                    <tr key={index} className="hover:bg-gray-50">
                      <td className="px-4 py-3">
                        <div className="flex items-center gap-3">
                          {item.image && (
                            <img
                              src={item.image}
                              alt={item.name}
                              className="w-12 h-12 object-cover rounded"
                            />
                          )}
                          <span>{item.name}</span>
                        </div>
                      </td>
                      <td className="px-4 py-3">{formatCurrency(item.price_cents)}</td>
                      <td className="px-4 py-3">{item.quantity}</td>
                      <td className="px-4 py-3 font-medium">
                        {formatCurrency(item.price_cents * item.quantity)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* Totals */}
          <div className="border-t border-gray-200 pt-4 space-y-2">
            <div className="flex justify-between">
              <span className="text-gray-600">Subtotal</span>
              <span>{formatCurrency(order.subtotal_cents)}</span>
            </div>
            {order.tax_cents > 0 && (
              <div className="flex justify-between">
                <span className="text-gray-600">Impuestos</span>
                <span>{formatCurrency(order.tax_cents)}</span>
              </div>
            )}
            {order.shipping_cents > 0 && (
              <div className="flex justify-between">
                <span className="text-gray-600">Envío</span>
                <span>{formatCurrency(order.shipping_cents)}</span>
              </div>
            )}
            <div className="flex justify-between text-lg font-bold border-t border-gray-200 pt-2">
              <span>Total</span>
              <span>{formatCurrency(order.total_cents)}</span>
            </div>
          </div>

          {/* Fulfillment Timeline */}
          {(order.processed_at || order.packed_at || order.shipped_at || order.delivered_at) && (
            <div className="border-t border-gray-200 pt-4">
              <h4 className="font-medium mb-3">Cronología de envío</h4>
              <div className="space-y-2">
                {order.processed_at && (
                  <div className="flex items-center gap-3 text-sm">
                    <span className="w-8 h-8 rounded-full bg-blue-100 flex items-center justify-center text-blue-600">
                      <svg
                        className="w-4 h-4"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={2}
                          d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"
                        />
                      </svg>
                    </span>
                    <div>
                      <p className="font-medium">Procesando</p>
                      <p className="text-gray-500">
                        {new Date(order.processed_at).toLocaleDateString('es-ES', {
                          day: '2-digit',
                          month: '2-digit',
                          year: 'numeric',
                          hour: '2-digit',
                          minute: '2-digit',
                        })}
                      </p>
                    </div>
                  </div>
                )}
                {order.packed_at && (
                  <div className="flex items-center gap-3 text-sm">
                    <span className="w-8 h-8 rounded-full bg-purple-100 flex items-center justify-center text-purple-600">
                      <svg
                        className="w-4 h-4"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={2}
                          d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"
                        />
                      </svg>
                    </span>
                    <div>
                      <p className="font-medium">Empaquetado</p>
                      <p className="text-gray-500">
                        {new Date(order.packed_at).toLocaleDateString('es-ES', {
                          day: '2-digit',
                          month: '2-digit',
                          year: 'numeric',
                          hour: '2-digit',
                          minute: '2-digit',
                        })}
                      </p>
                    </div>
                  </div>
                )}
                {order.shipped_at && (
                  <div className="flex items-center gap-3 text-sm">
                    <span className="w-8 h-8 rounded-full bg-yellow-100 flex items-center justify-center text-yellow-600">
                      <svg
                        className="w-4 h-4"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={2}
                          d="M13 16V6a1 1 0 00-1-1H4a1 1 0 00-1 1v10a1 1 0 001 1h1M17 16V6a1 1 0 011-1h2a1 1 0 011 1v10a1 1 0 01-1 1h-2M9 19V5a1 1 0 011-1h2a1 1 0 011 1v14"
                        />
                      </svg>
                    </span>
                    <div>
                      <p className="font-medium">Enviado</p>
                      <p className="text-gray-500">
                        {new Date(order.shipped_at).toLocaleDateString('es-ES', {
                          day: '2-digit',
                          month: '2-digit',
                          year: 'numeric',
                          hour: '2-digit',
                          minute: '2-digit',
                        })}
                      </p>
                    </div>
                  </div>
                )}
                {order.delivered_at && (
                  <div className="flex items-center gap-3 text-sm">
                    <span className="w-8 h-8 rounded-full bg-green-100 flex items-center justify-center text-green-600">
                      <svg
                        className="w-4 h-4"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={2}
                          d="M5 13l4 4L19 7"
                        />
                      </svg>
                    </span>
                    <div>
                      <p className="font-medium">Entregado</p>
                      <p className="text-gray-500">
                        {new Date(order.delivered_at).toLocaleDateString('es-ES', {
                          day: '2-digit',
                          month: '2-digit',
                          year: 'numeric',
                          hour: '2-digit',
                          minute: '2-digit',
                        })}
                      </p>
                    </div>
                  </div>
                )}
              </div>
            </div>
          )}

          {/* Close button */}
          <div className="flex justify-end pt-4 border-t border-gray-200">
            <Button variant="secondary" onClick={onClose}>
              Cerrar
            </Button>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
}
