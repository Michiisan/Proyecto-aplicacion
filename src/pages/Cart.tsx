import { Link } from 'react-router-dom';
import { useCartStore } from '@/stores/cartStore';
import { useAuthStore } from '@/stores/authStore';
import { CartItem } from '@/components/cart/CartItem';
import { CartSummary } from '@/components/cart/CartSummary';
import { Header } from '@/components/layout/Header';
import { Footer } from '@/components/layout/Footer';
import { Button } from '@/components/ui/Button';

export function Cart() {
  const {
    items,
    getTotalPrice,
    getItemCount,
    clearCart,
    createCheckoutSession,
    redirectToCheckout,
  } = useCartStore();
  const { profile } = useAuthStore();
  const total = getTotalPrice();
  const itemCount = getItemCount();

  const handleCheckout = async () => {
    if (itemCount === 0) return;

    try {
      const customerEmail = profile?.email || 'customer@example.com';
      const { sessionId, url } = await createCheckoutSession(customerEmail);
      await redirectToCheckout(sessionId, url);
    } catch (error) {
      console.error('Checkout failed:', error);
    }
  };

  return (
    <div className="min-h-screen flex flex-col">
      <Header />
      <main className="flex-1 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 w-full">
        <div className="flex items-center justify-between mb-8">
          <h1 className="text-3xl font-bold text-[var(--color-text)]">Carrito de compra</h1>
          {itemCount > 0 && (
            <Button variant="ghost" onClick={clearCart} className="text-red-500 hover:text-red-600">
              Vaciar carrito
            </Button>
          )}
        </div>

        {itemCount === 0 ? (
          <div className="text-center py-16">
            <svg
              className="w-24 h-24 mx-auto text-[var(--color-text-muted)] mb-6"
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
            <h2 className="text-2xl font-semibold text-[var(--color-text)] mb-2">
              Tu carrito está vacío
            </h2>
            <p className="text-[var(--color-text-muted)] mb-8">
              Parece que aún no has añadido ningún producto
            </p>
            <Link to="/">
              <Button>Seguir comprando</Button>
            </Link>
          </div>
        ) : (
          <div className="grid lg:grid-cols-3 gap-8">
            <div className="lg:col-span-2">
              <ul className="divide-y divide-[var(--color-border)]" role="list">
                {items.map(item => (
                  <CartItem key={item.product_id} item={item} />
                ))}
              </ul>
            </div>

            <div className="lg:col-span-1">
              <CartSummary
                subtotal={total}
                tax={0}
                shipping={0}
                total={total}
                itemCount={itemCount}
                onCheckout={handleCheckout}
                onClose={() => {}}
              />
            </div>
          </div>
        )}
      </main>
      <Footer />
    </div>
  );
}
