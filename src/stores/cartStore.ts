import { create } from 'zustand';
import { persist, devtools, type PersistStorage } from 'zustand/middleware';
import type { CartItem, CartState } from '@/types/cart';
import { createCheckoutSession, redirectToCheckout } from '@/services/stripe';
import { trackAddToCart, trackRemoveFromCart, trackCheckoutStart } from '@/services/analytics';

interface PersistedCartState {
  items: CartItem[];
}

const localStoragePersist: PersistStorage<PersistedCartState> = {
  getItem: name => {
    const item = localStorage.getItem(name);
    return item ? JSON.parse(item) : null;
  },
  setItem: (name, value) => localStorage.setItem(name, JSON.stringify(value)),
  removeItem: name => localStorage.removeItem(name),
};

export const useCartStore = create<CartState>()(
  devtools(
    persist(
      (set, get) => ({
        items: [],
        isOpen: false,

        addItem: item =>
          set(state => {
            // Prevent adding items from different merchants
            if (state.items.length > 0 && state.items[0].merchant_id !== item.merchant_id) {
              throw new Error(
                'No se pueden mezclar productos de diferentes vendedores. Vacía el carrito primero.'
              );
            }
            const existing = state.items.find(i => i.product_id === item.product_id);
            if (existing) {
              return {
                items: state.items.map(i =>
                  i.product_id === item.product_id ? { ...i, quantity: i.quantity + 1 } : i
                ),
              };
            }
            // Track new item added to cart
            trackAddToCart(item.product_id, item.name, item.price_cents, 1, item.merchant_id);
            return { items: [...state.items, { ...item, quantity: 1 }] };
          }),

        removeItem: productId =>
          set(state => {
            const item = state.items.find(i => i.product_id === productId);
            if (item) {
              trackRemoveFromCart(productId, item.quantity, item.merchant_id);
            }
            return {
              items: state.items.filter(i => i.product_id !== productId),
            };
          }),

        updateQuantity: (productId, quantity) =>
          set(state => ({
            items:
              quantity <= 0
                ? state.items.filter(i => i.product_id !== productId)
                : state.items.map(i => (i.product_id === productId ? { ...i, quantity } : i)),
          })),

        clearCart: () => set({ items: [] }),

        toggleCart: () => set(state => ({ isOpen: !state.isOpen })),
        openCart: () => set({ isOpen: true }),
        closeCart: () => set({ isOpen: false }),

        getTotalPrice: () =>
          get().items.reduce((total, item) => total + item.price_cents * item.quantity, 0),

        getItemCount: () => get().items.reduce((count, item) => count + item.quantity, 0),

        // Stripe checkout integration
        createCheckoutSession: async (customerEmail: string) => {
          const items = get().items;
          if (items.length === 0) throw new Error('Cart is empty');

          const totalCents = items.reduce((sum, item) => sum + item.price_cents * item.quantity, 0);
          const itemCount = items.reduce((sum, item) => sum + item.quantity, 0);

          // Get merchant_id from first item (all items from same merchant in this simple flow)
          const merchantId = items[0]?.merchant_id;

          // Track checkout start
          trackCheckoutStart(totalCents, itemCount, merchantId);

          const stripeItems = items.map(item => ({
            product_id: item.product_id,
            name: item.name,
            price_cents: item.price_cents,
            quantity: item.quantity,
            image: item.image || undefined,
          }));

          const { sessionId, url } = await createCheckoutSession({
            items: stripeItems,
            customerEmail,
            successUrl: `${window.location.origin}/checkout/success?session_id={CHECKOUT_SESSION_ID}`,
            cancelUrl: `${window.location.origin}/cart`,
            metadata: merchantId ? { merchant_id: merchantId } : {},
          });

          // Store sessionId in sessionStorage as fallback since Stripe doesn't always append it
          sessionStorage.setItem('stripe_checkout_session_id', sessionId);

          return { sessionId, url };
        },

        redirectToCheckout: async (sessionId: string, url?: string) => {
          await redirectToCheckout(sessionId, url);
        },
      }),
      {
        name: 'cart-storage',
        storage: localStoragePersist,
        partialize: state => ({
          // Only persist items, not UI state
          items: state.items,
        }),
      }
    ),
    { name: 'cart-store' }
  )
);
