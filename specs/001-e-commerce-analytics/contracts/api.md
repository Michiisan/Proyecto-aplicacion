# API Contracts: E-commerce Analytics Dashboard

**Feature**: 001-e-commerce-analytics
**Date**: 2026-11-30
**Type**: TypeScript interface contracts for Supabase client layer

---

## Products API

```typescript
// src/services/api/products.ts

import type { Product, ProductFilters } from '@/types'

export interface ProductsApi {
  /** List products with optional filters */
  list(filters?: ProductFilters): Promise<Product[]>

  /** Get single product by ID */
  get(id: string): Promise<Product | null>

  /** Create new product (merchant only) */
  create(data: CreateProductInput): Promise<Product>

  /** Update product (merchant only) */
  update(id: string, data: UpdateProductInput): Promise<Product>

  /** Soft delete product (merchant only) */
  delete(id: string): Promise<void>

  /** Restore archived product (merchant only) */
  restore(id: string): Promise<Product>
}

export interface ProductFilters {
  category?: string
  search?: string
  minPrice?: number // cents
  maxPrice?: number // cents
  activeOnly?: boolean // default true for public, false for admin
  page?: number
  pageSize?: number
  sortBy?: 'name' | 'price_cents' | 'created_at' | 'updated_at'
  sortOrder?: 'asc' | 'desc'
}

export interface CreateProductInput {
  name: string
  description?: string
  price_cents: number
  stock: number
  category?: string
  images?: string[]
  active?: boolean
}

export interface UpdateProductInput {
  name?: string
  description?: string
  price_cents?: number
  stock?: number
  category?: string
  images?: string[]
  active?: boolean
  archived?: boolean
}

// Implementation uses Supabase client with RLS
// Merchant automatically filtered by auth.uid() = merchant_id
// Public catalog: active = true AND archived = false
```

---

## Orders API

```typescript
// src/services/api/orders.ts

import type { Order, OrderFilters } from '@/types'

export interface OrdersApi {
  /** List orders with filters (merchant only) */
  list(filters?: OrderFilters): Promise<Order[]>

  /** Get single order by ID (merchant only) */
  get(id: string): Promise<Order | null>

  /** Create order from Stripe session (internal) */
  createFromStripe(session: StripeCheckoutSession): Promise<Order>

  /** Update order status (merchant only) */
  updateStatus(id: string, status: Order['status']): Promise<Order>

  /** Get dashboard metrics (merchant only) */
  getMetrics(dateRange: DateRange): Promise<DashboardMetrics>

  /** Get funnel data (merchant only) */
  getFunnel(dateRange: DateRange): Promise<FunnelData[]>
}

export interface OrderFilters {
  status?: Order['status'][]
  dateFrom?: string // ISO date
  dateTo?: string // ISO date
  customerEmail?: string
  page?: number
  pageSize?: number
  sortBy?: 'created_at' | 'total_cents' | 'status'
  sortOrder?: 'asc' | 'desc'
}

export interface DateRange {
  from: string // ISO date
  to: string // ISO date
}

export interface DashboardMetrics {
  totalRevenueCents: number
  orderCount: number
  averageOrderValueCents: number
  conversionRate: number // 0-100
}

export interface FunnelData {
  stage: 'visitors' | 'cart_additions' | 'checkout_started' | 'purchases'
  count: number
  percentage: number
}

export interface StripeCheckoutSession {
  id: string
  customer_email: string
  line_items: Array<{
    price_data: { unit_amount: number; currency: string; product_data: { name: string; images?: string[] } }
    quantity: number
  }>
  amount_total: number
  amount_subtotal: number
  amount_tax: number | null
  shipping_cost: { amount_total: number } | null
  metadata?: Record<string, string>
}
```

---

## Auth API

```typescript
// src/services/api/auth.ts

import type { User, Session } from '@supabase/supabase-js'

export interface AuthApi {
  /** Get current session */
  getSession(): Promise<Session | null>

  /** Sign up new user */
  signUp(email: string, password: string, role?: 'client' | 'merchant'): Promise<{ user: User | null; session: Session | null }>

  /** Sign in with email/password */
  signIn(email: string, password: string): Promise<{ user: User | null; session: Session | null }>

  /** Sign out */
  signOut(): Promise<void>

  /** Request password reset email */
  resetPassword(email: string): Promise<void>

  /** Update password (after reset) */
  updatePassword(newPassword: string): Promise<void>

  /** Subscribe to auth state changes */
  onAuthStateChange(callback: (event: string, session: Session | null) => void): { data: { subscription: { unsubscribe: () => void } } }

  /** Get current user profile with role */
  getUserProfile(): Promise<UserProfile | null>
}

export interface UserProfile {
  id: string
  email: string
  role: 'client' | 'merchant'
  business_name?: string
  created_at: string
}

// Role helpers
export function isMerchant(user: UserProfile | null): boolean {
  return user?.role === 'merchant'
}

export function isClient(user: UserProfile | null): boolean {
  return user?.role === 'client'
}
```

---

## Stripe API

```typescript
// src/services/api/stripe.ts

export interface StripeApi {
  /** Create Checkout Session (calls Supabase Edge Function) */
  createCheckoutSession(input: CreateCheckoutInput): Promise<{ sessionId: string; url: string }>

  /** Redirect to Stripe Checkout */
  redirectToCheckout(sessionId: string): Promise<void>

  /** Verify session on success page */
  verifySession(sessionId: string): Promise<StripeCheckoutSession | null>
}

export interface CreateCheckoutInput {
  items: Array<{
    product_id: string
    name: string
    price_cents: number
    quantity: number
    image?: string
  }>
  customerEmail: string
  successUrl: string
  cancelUrl: string
  metadata?: Record<string, string>
}

// Edge Function: create-checkout
// POST /functions/v1/create-checkout
// Body: CreateCheckoutInput
// Returns: { sessionId, url }

// Edge Function: verify-checkout
// POST /functions/v1/verify-checkout
// Body: { sessionId }
// Returns: StripeCheckoutSession | null
```

---

## Realtime Subscriptions

```typescript
// src/services/api/realtime.ts

export interface RealtimeApi {
  /** Subscribe to product changes (merchant dashboard) */
  subscribeProducts(callback: (payload: RealtimePayload<Product>) => void): RealtimeSubscription

  /** Subscribe to order changes (merchant dashboard) */
  subscribeOrders(callback: (payload: RealtimePayload<Order>) => void): RealtimeSubscription

  /** Subscribe to new orders (notification) */
  subscribeNewOrders(callback: (order: Order) => void): RealtimeSubscription
}

export interface RealtimePayload<T> {
  eventType: 'INSERT' | 'UPDATE' | 'DELETE'
  new: T | null
  old: T | null
}

export interface RealtimeSubscription {
  unsubscribe(): void
}

// Usage in dashboard:
/*
const subscription = realtime.subscribeOrders((payload) => {
  if (payload.eventType === 'INSERT') {
    queryClient.invalidateQueries({ queryKey: queryKeys.orders() })
    queryClient.invalidateQueries({ queryKey: queryKeys.dashboard() })
    toast.success('Nueva orden recibida')
  }
})
return () => subscription.unsubscribe()
*/
```

---

## Error Handling Contract

```typescript
// src/services/api/errors.ts

export class ApiError extends Error {
  constructor(
    message: string,
    public code: string,
    public status: number,
    public details?: unknown
  ) {
    super(message)
    this.name = 'ApiError'
  }
}

export function handleApiError(error: unknown): ApiError {
  if (error instanceof ApiError) return error
  if (error instanceof Error) return new ApiError(error.message, 'UNKNOWN', 500)
  return new ApiError('Error desconocido', 'UNKNOWN', 500)
}

// Common error codes
export const ERROR_CODES = {
  UNAUTHORIZED: 'UNAUTHORIZED',
  FORBIDDEN: 'FORBIDDEN',
  NOT_FOUND: 'NOT_FOUND',
  VALIDATION_ERROR: 'VALIDATION_ERROR',
  STRIPE_ERROR: 'STRIPE_ERROR',
  SUPABASE_ERROR: 'SUPABASE_ERROR',
  NETWORK_ERROR: 'NETWORK_ERROR',
  UNKNOWN: 'UNKNOWN',
} as const
```

---

## Query Keys (TanStack Query)

```typescript
// src/services/api/queryKeys.ts

export const queryKeys = {
  // Products
  products: (filters?: ProductFilters) => ['products', filters] as const,
  product: (id: string) => ['product', id] as const,

  // Orders
  orders: (filters?: OrderFilters) => ['orders', filters] as const,
  order: (id: string) => ['order', id] as const,

  // Dashboard
  dashboard: (dateRange: DateRange) => ['dashboard', dateRange] as const,
  funnel: (dateRange: DateRange) => ['funnel', dateRange] as const,
  metrics: (dateRange: DateRange) => ['metrics', dateRange] as const,

  // Auth
  session: () => ['auth', 'session'] as const,
  profile: () => ['auth', 'profile'] as const,
} as const

// Invalidation helpers
export const invalidateKeys = {
  products: () => queryKeys.products(),
  orders: () => queryKeys.orders(),
  dashboard: () => ['dashboard', 'funnel', 'metrics'].flatMap(k => queryKeys[k as keyof typeof queryKeys]()),
  all: () => ['products', 'orders', 'dashboard', 'funnel', 'metrics', 'auth'].flatMap(k => queryKeys[k as keyof typeof queryKeys]()),
}
```

---

## Environment Variables Required

```env
# Client (Vite)
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key
VITE_STRIPE_PUBLISHABLE_KEY=pk_test_your-key

# Server (Supabase Edge Functions / Vercel)
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
STRIPE_SECRET_KEY=sk_test_your-key
STRIPE_WEBHOOK_SECRET=whsec_your-secret
```