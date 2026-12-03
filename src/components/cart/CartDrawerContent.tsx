import { useCartStore } from '@/stores/cartStore';
import { useAuthStore } from '@/stores/authStore';
import { Button } from '@/components/ui/Button';
import { CartItem } from './CartItem';
import { CartSummary } from './CartSummary';

export function CartDrawerContent({ onClose }: { onClose: () => void }) {
  const { items, getTotalPrice, getItemCount, createCheckoutSession, redirectToCheckout } =
    useCartStore();
  const { profile } = useAuthStore();
  const total = getTotalPrice();
  const itemCount = getItemCount();

  const handleCheckout = async () => {
    if (itemCount === 0) return;

    try {
      const customerEmail = profile?.email || 'customer@example.com';
      const { sessionId, url } = await createCheckoutSession(customerEmail);
      await redirectToCheckout(sessionId, url);
      onClose();
    } catch (error) {
      console.error('Checkout failed:', error);
      // Toast would be shown here
    }
  };

  if (itemCount === 0) {
    return (
      <div className="flex flex-col items-center justify-center h-full text-center py-12">
        <svg
          className="w-16 h-16 text-[var(--color-text-muted)] mb-4"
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
        <h3 className="text-lg font-medium text-[var(--color-text)] mb-1">Tu carrito está vacío</h3>
        <p className="text-[var(--color-text-muted)] mb-6">
          Añade productos para comenzar tu compra
        </p>
        <Button onClick={onClose}>Seguir comprando</Button>
      </div>
    );
  }

  return (
    <div className="flex flex-col h-full">
      <div className="flex-1 overflow-y-auto">
        <ul className="divide-y divide-[var(--color-border)]" role="list">
          {items.map(item => (
            <CartItem key={item.product_id} item={item} />
          ))}
        </ul>
      </div>

      <CartSummary
        subtotal={total}
        tax={0}
        shipping={0}
        total={total}
        itemCount={itemCount}
        onCheckout={handleCheckout}
        onClose={onClose}
      />
    </div>
  );
}
