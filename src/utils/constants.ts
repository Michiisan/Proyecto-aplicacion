export const APP_CONSTANTS = {
  // Cart
  CART_STORAGE_KEY: 'cart-storage',
  CART_EXPIRY_DAYS: 30,

  // Pagination
  DEFAULT_PAGE_SIZE: 12,
  ADMIN_PAGE_SIZE: 20,

  // Currency
  CURRENCY_LOCALE: 'es-ES',
  CURRENCY_CODE: 'EUR',

  // Date formats
  DATE_FORMAT_SHORT: 'dd/MM/yyyy',
  DATE_FORMAT_LONG: 'dd MMMM yyyy',
  DATE_FORMAT_ISO: 'yyyy-MM-dd',

  // Stripe
  STRIPE_SUCCESS_URL: `${window.location.origin}/checkout/success`,
  STRIPE_CANCEL_URL: `${window.location.origin}/cart`,

  // Supabase
  SUPABASE_STORAGE_BUCKET: 'product-images',

  // Realtime
  REALTIME_CHANNEL_PRODUCTS: 'products',
  REALTIME_CHANNEL_ORDERS: 'orders',

  // Cache
  QUERY_STALE_TIME_MS: 5 * 60 * 1000, // 5 minutes
  QUERY_GC_TIME_MS: 10 * 60 * 1000, // 10 minutes

  // UI
  TOAST_DURATION_MS: 4000,
  DEBOUNCE_MS: 300,
} as const;

export type AppConstants = typeof APP_CONSTANTS;
