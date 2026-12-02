export interface CartItem {
  product_id: string;
  name: string;
  price_cents: number;
  quantity: number;
  image: string | null;
  merchant_id: string;
}

export interface CartState {
  items: CartItem[];
  isOpen: boolean;
  addItem: (item: Omit<CartItem, 'quantity'>) => void;
  removeItem: (productId: string) => void;
  updateQuantity: (productId: string, quantity: number) => void;
  clearCart: () => void;
  toggleCart: () => void;
  openCart: () => void;
  closeCart: () => void;
  getTotalPrice: () => number;
  getItemCount: () => number;
  // Stripe checkout integration
  createCheckoutSession: (customerEmail: string) => Promise<{ sessionId: string; url: string }>;
  redirectToCheckout: (sessionId: string, url?: string) => Promise<void>;
}

export const CART_STORAGE_KEY = 'cart-storage';
export const CART_EXPIRY_DAYS = 30;
