import { useCartStore } from '@/stores/cartStore';
import { Button } from '@/components/ui/Button';

export function CheckoutButton() {
  const { getTotalPrice, getItemCount, createCheckoutSession, redirectToCheckout } = useCartStore();

  const total = getTotalPrice();
  const itemCount = getItemCount();
  const disabled = itemCount === 0;

  const handleCheckout = async () => {
    if (disabled) return;

    try {
      const { sessionId } = await createCheckoutSession('customer@example.com');
      await redirectToCheckout(sessionId);
    } catch (error) {
      console.error('Checkout failed:', error);
    }
  };

  return (
    <Button onClick={handleCheckout} disabled={disabled} className="w-full" size="lg">
      {disabled ? 'Carrito vacío' : `Finalizar compra - ${(total / 100).toFixed(2)} €`}
    </Button>
  );
}
