import { useEffect, useState, useCallback, useMemo } from 'react';
import { useSearchParams, Link } from 'react-router-dom';
import { Header } from '@/components/layout/Header';
import { Footer } from '@/components/layout/Footer';
import { Spinner } from '@/components/ui/Spinner';
import { Button } from '@/components/ui/Button';
import { Card } from '@/components/ui/Card';
import { useCartStore } from '@/stores/cartStore';
import { ordersApi } from '@/services/api/orders';
import { stripeApi } from '@/services/api/stripe';
import { formatCurrency, formatDateTime } from '@/utils/format';
import { trackPurchase } from '@/services/analytics';
import type { Order, OrderItem } from '@/types/order';

export function CheckoutSuccess() {
  const [searchParams] = useSearchParams();
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [order, setOrder] = useState<Order | null>(null);
  const { clearCart } = useCartStore();

  // Check for session_id in URL or sessionStorage (fallback for Stripe not appending it)
  const sessionId = useMemo(() => {
    const fromUrl = searchParams.get('session_id');
    if (fromUrl) return fromUrl;
    // Fallback: read from sessionStorage (set by cartStore before redirect)
    if (typeof window !== 'undefined') {
      return sessionStorage.getItem('stripe_checkout_session_id');
    }
    return null;
  }, [searchParams]);

  const verifyAndCreateOrder = useCallback(
    async (sessionId: string) => {
      try {
        // Verify session with Stripe
        const session = await stripeApi.verifySession(sessionId);
        if (!session) {
          setError('No se pudo verificar la sesión de pago');
          setLoading(false);
          return;
        }

        // Create order in Supabase
        const newOrder = await ordersApi.createFromStripe(session);
        setOrder(newOrder);
        clearCart();

        // Track purchase event for analytics
        trackPurchase(
          newOrder.id,
          newOrder.total_cents,
          newOrder.items.reduce((sum, item) => sum + item.quantity, 0),
          newOrder.items.map(item => ({
            product_id: item.product_id,
            name: item.name,
            price_cents: item.price_cents,
            quantity: item.quantity,
          })),
          newOrder.merchant_id
        );
      } catch (err) {
        setError(err instanceof Error ? err.message : 'Error al procesar el pedido');
      } finally {
        setLoading(false);
        // Clear sessionStorage after use
        if (typeof window !== 'undefined') {
          sessionStorage.removeItem('stripe_checkout_session_id');
        }
      }
    },
    [clearCart]
  );

  // Only start verification if sessionId exists
  useEffect(() => {
    if (!sessionId) return;

    // eslint-disable-next-line react-hooks/set-state-in-effect -- async function, setState is not synchronous
    verifyAndCreateOrder(sessionId);
  }, [sessionId, verifyAndCreateOrder]);

  // Handle missing sessionId by rendering error directly (no setState in effect)
  if (!sessionId && !loading && !error) {
    // Clear stale sessionStorage
    if (typeof window !== 'undefined') {
      sessionStorage.removeItem('stripe_checkout_session_id');
    }
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center px-4">
          <div className="max-w-md w-full text-center">
            <Card variant="outlined" className="p-8">
              <div className="w-16 h-16 mx-auto mb-4 bg-red-100 rounded-full flex items-center justify-center">
                <svg
                  className="w-8 h-8 text-red-600"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                  aria-hidden="true"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M6 18L18 6M6 6l12 12"
                  />
                </svg>
              </div>
              <h2 className="text-2xl font-bold text-[var(--color-text)] mb-2">Error en el pago</h2>
              <p className="text-[var(--color-text-muted)] mb-6">No se encontró ID de sesión</p>
              <div className="flex gap-3 justify-center">
                <Link to="/cart">
                  <Button variant="secondary">Volver al carrito</Button>
                </Link>
                <Link to="/">
                  <Button>Ir al inicio</Button>
                </Link>
              </div>
            </Card>
          </div>
        </main>
        <Footer />
      </div>
    );
  }

  if (loading) {
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center">
          <div className="text-center">
            <Spinner size="lg" className="mx-auto mb-4" />
            <p className="text-[var(--color-text-muted)]">Verificando tu pago...</p>
          </div>
        </main>
        <Footer />
      </div>
    );
  }

  if (error) {
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center px-4">
          <div className="max-w-md w-full text-center">
            <Card variant="outlined" className="p-8">
              <div className="w-16 h-16 mx-auto mb-4 bg-red-100 rounded-full flex items-center justify-center">
                <svg
                  className="w-8 h-8 text-red-600"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                  aria-hidden="true"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M6 18L18 6M6 6l12 12"
                  />
                </svg>
              </div>
              <h2 className="text-2xl font-bold text-[var(--color-text)] mb-2">Error en el pago</h2>
              <p className="text-[var(--color-text-muted)] mb-6">{error}</p>
              <div className="flex gap-3 justify-center">
                <Link to="/cart">
                  <Button variant="secondary">Volver al carrito</Button>
                </Link>
                <Link to="/">
                  <Button>Ir al inicio</Button>
                </Link>
              </div>
            </Card>
          </div>
        </main>
        <Footer />
      </div>
    );
  }

  if (!order) {
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center">
          <div className="text-center">
            <p className="text-[var(--color-text-muted)]">Procesando...</p>
          </div>
        </main>
        <Footer />
      </div>
    );
  }

  return (
    <div className="min-h-screen flex flex-col">
      <Header />
      <main className="flex-1 max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8 w-full">
        <Card variant="elevated" className="p-8">
          <div className="text-center mb-8">
            <div className="w-20 h-20 mx-auto mb-4 bg-green-100 rounded-full flex items-center justify-center">
              <svg
                className="w-10 h-10 text-green-600"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
                aria-hidden="true"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M5 13l4 4L19 7"
                />
              </svg>
            </div>
            <h1 className="text-3xl font-bold text-[var(--color-text)] mb-2">¡Pago completado!</h1>
            <p className="text-[var(--color-text-muted)]">
              Tu pedido ha sido confirmado y está siendo procesado
            </p>
          </div>

          <div className="space-y-6">
            <div>
              <h2 className="text-lg font-semibold text-[var(--color-text)] mb-4 flex items-center gap-2">
                <svg
                  className="w-5 h-5 text-[var(--color-primary)]"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                  aria-hidden="true"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"
                  />
                </svg>
                Detalles del pedido
              </h2>
              <dl className="space-y-3 text-sm">
                <div className="flex justify-between">
                  <dt className="text-[var(--color-text-muted)]">Número de pedido</dt>
                  <dd className="text-[var(--color-text)] font-mono font-medium">
                    {order.id.slice(0, 8).toUpperCase()}
                  </dd>
                </div>
                <div className="flex justify-between">
                  <dt className="text-[var(--color-text-muted)]">Fecha</dt>
                  <dd className="text-[var(--color-text)]">{formatDateTime(order.created_at)}</dd>
                </div>
                <div className="flex justify-between">
                  <dt className="text-[var(--color-text-muted)]">Email</dt>
                  <dd className="text-[var(--color-text)]">{order.customer_email}</dd>
                </div>
                <div className="flex justify-between">
                  <dt className="text-[var(--color-text-muted)]">Estado</dt>
                  <dd className="text-green-600 font-medium">Pagado</dd>
                </div>
              </dl>
            </div>

            <div>
              <h2 className="text-lg font-semibold text-[var(--color-text)] mb-4 flex items-center gap-2">
                <svg
                  className="w-5 h-5 text-[var(--color-primary)]"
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
                Productos
              </h2>
              <ul className="divide-y divide-[var(--color-border)]" role="list">
                {order.items.map((item: OrderItem, index: number) => (
                  <li key={index} className="py-3 flex items-center gap-4">
                    <div className="flex-1 min-w-0">
                      <p className="font-medium text-[var(--color-text)] truncate">{item.name}</p>
                      <p className="text-sm text-[var(--color-text-muted)]">
                        Cantidad: {item.quantity}
                      </p>
                    </div>
                    <p className="font-medium text-[var(--color-text)]">
                      {formatCurrency(item.price_cents * item.quantity)}
                    </p>
                  </li>
                ))}
              </ul>
            </div>

            <div className="border-t border-[var(--color-border)] pt-4">
              <dl className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <dt className="text-[var(--color-text-muted)]">Subtotal</dt>
                  <dd className="text-[var(--color-text)]">
                    {formatCurrency(order.subtotal_cents)}
                  </dd>
                </div>
                {order.tax_cents > 0 && (
                  <div className="flex justify-between">
                    <dt className="text-[var(--color-text-muted)]">Impuestos</dt>
                    <dd className="text-[var(--color-text)]">{formatCurrency(order.tax_cents)}</dd>
                  </div>
                )}
                {order.shipping_cents > 0 && (
                  <div className="flex justify-between">
                    <dt className="text-[var(--color-text-muted)]">Envío</dt>
                    <dd className="text-[var(--color-text)]">
                      {formatCurrency(order.shipping_cents)}
                    </dd>
                  </div>
                )}
                <div className="flex justify-between border-t border-[var(--color-border)] pt-2 text-lg font-semibold">
                  <dt className="text-[var(--color-text)]">Total</dt>
                  <dd className="text-[var(--color-primary)]">
                    {formatCurrency(order.total_cents)}
                  </dd>
                </div>
              </dl>
            </div>

            <p className="text-sm text-[var(--color-text-muted)] text-center">
              Se ha enviado una confirmación a <strong>{order.customer_email}</strong>
            </p>
          </div>

          <div className="mt-8 flex flex-col sm:flex-row gap-3 justify-center">
            <Link to="/">
              <Button className="w-full sm:w-auto">Volver al inicio</Button>
            </Link>
            <Link to="/dashboard">
              <Button variant="secondary" className="w-full sm:w-auto">
                Ver en Dashboard
              </Button>
            </Link>
          </div>
        </Card>
      </main>
      <Footer />
    </div>
  );
}
