import { useCartStore } from '@/stores/cartStore';
import type { CartItem } from '@/types/cart';

export function useCart() {
  const {
    items,
    isOpen,
    addItem,
    removeItem,
    updateQuantity,
    clearCart,
    toggleCart,
    openCart,
    closeCart,
    getTotalPrice,
    getItemCount,
    createCheckoutSession,
    redirectToCheckout,
  } = useCartStore();

  return {
    // State
    items,
    isOpen,
    itemCount: getItemCount(),
    totalPrice: getTotalPrice(),

    // Actions
    addItem,
    removeItem,
    updateQuantity,
    clearCart,
    toggleCart,
    openCart,
    closeCart,

    // Stripe checkout
    createCheckoutSession,
    redirectToCheckout,
  };
}

export function useCartItems(): CartItem[] {
  return useCartStore(state => state.items);
}

export function useCartIsOpen(): boolean {
  return useCartStore(state => state.isOpen);
}

export function useCartItemCount(): number {
  return useCartStore(state => state.getItemCount());
}

export function useCartTotalPrice(): number {
  return useCartStore(state => state.getTotalPrice());
}
