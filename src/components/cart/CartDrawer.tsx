import { useCartStore } from '@/stores/cartStore';
import { Drawer } from '@/components/ui/Drawer';
import { CartDrawerContent } from './CartDrawerContent';

export function CartDrawer({ isOpen, onClose }: { isOpen: boolean; onClose: () => void }) {
  return (
    <Drawer isOpen={isOpen} onClose={onClose} position="right" size="lg" title="Carrito de compra">
      <CartDrawerContent onClose={onClose} />
    </Drawer>
  );
}

export function CartTrigger() {
  const { openCart, getItemCount } = useCartStore();
  const itemCount = getItemCount();

  return (
    <button
      onClick={openCart}
      className="relative flex items-center gap-2 px-4 py-2 bg-[var(--color-primary)] text-white rounded-lg hover:opacity-90 transition-opacity"
      aria-label="Abrir carrito"
    >
      <svg
        className="w-5 h-5"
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
      <span>Carrito</span>
      {itemCount > 0 && (
        <span className="absolute -top-2 -right-2 w-5 h-5 bg-white text-[var(--color-primary)] text-xs rounded-full flex items-center justify-center">
          {itemCount > 99 ? '99+' : itemCount}
        </span>
      )}
    </button>
  );
}
