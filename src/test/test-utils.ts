// Test utilities - test IDs, mock data factories, async utilities
// Separated from test wrapper components to avoid fast refresh warnings

// Test ID constants
export const testIds = {
  // Layout
  header: 'test-header',
  footer: 'test-footer',
  main: 'test-main',

  // Auth
  loginForm: 'test-login-form',
  registerForm: 'test-register-form',
  emailInput: 'test-email-input',
  passwordInput: 'test-password-input',
  submitButton: 'test-submit-button',

  // Catalog
  productGrid: 'test-product-grid',
  productCard: (id: string) => `test-product-card-${id}`,
  addToCartButton: (id: string) => `test-add-to-cart-${id}`,
  categoryFilter: 'test-category-filter',
  priceSlider: 'test-price-slider',
  searchInput: 'test-search-input',
  sortSelect: 'test-sort-select',

  // Cart
  cartDrawer: 'test-cart-drawer',
  cartItem: (id: string) => `test-cart-item-${id}`,
  cartQuantity: (id: string) => `test-cart-quantity-${id}`,
  cartTotal: 'test-cart-total',
  checkoutButton: 'test-checkout-button',

  // Admin
  adminSidebar: 'test-admin-sidebar',
  productTable: 'test-product-table',
  newProductButton: 'test-new-product-button',
  productForm: 'test-product-form',
  productDialog: 'test-product-dialog',

  // Dashboard
  kpiCard: (name: string) => `test-kpi-${name}`,
  funnelChart: 'test-funnel-chart',
  revenueChart: 'test-revenue-chart',
  ordersTable: 'test-orders-table',
  dateRangePicker: 'test-date-range-picker',
} as const;

// Mock data factories
export const mockProduct = (overrides = {}) => ({
  id: 'prod-1',
  merchant_id: 'merchant-1',
  name: 'Test Product',
  description: 'A test product',
  price_cents: 2999,
  stock: 10,
  category: 'Electronics',
  images: ['https://example.com/product.jpg'],
  active: true,
  archived: false,
  created_at: new Date().toISOString(),
  updated_at: new Date().toISOString(),
  ...overrides,
});

export const mockOrder = (overrides = {}) => ({
  id: 'order-1',
  merchant_id: 'merchant-1',
  customer_email: 'customer@example.com',
  items: [
    {
      product_id: 'prod-1',
      name: 'Test Product',
      price_cents: 2999,
      quantity: 2,
      image: 'https://example.com/product.jpg',
    },
  ],
  subtotal_cents: 5998,
  tax_cents: 0,
  shipping_cents: 0,
  total_cents: 5998,
  status: 'paid' as const,
  stripe_session_id: 'cs_test_123',
  created_at: new Date().toISOString(),
  updated_at: new Date().toISOString(),
  ...overrides,
});

export const mockUser = (overrides = {}) => ({
  id: 'user-1',
  email: 'test@example.com',
  role: 'client' as const,
  created_at: new Date().toISOString(),
  ...overrides,
});

export const mockMerchant = (overrides = {}) => ({
  ...mockUser(),
  role: 'merchant' as const,
  business_name: 'Test Store',
  ...overrides,
});

// Async utilities
export function waitFor(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}

export function flushPromises(): Promise<void> {
  return new Promise(resolve => setImmediate(resolve));
}
