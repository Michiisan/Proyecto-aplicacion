import type { ProductFilters } from '@/types/product';
import type { OrderFilters, DateRange } from '@/types/order';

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
  recentOrders: (dateRange: DateRange, limit?: number) =>
    ['recentOrders', dateRange, limit] as const,

  // Auth
  session: () => ['auth', 'session'] as const,
  profile: () => ['auth', 'profile'] as const,

  // Cart (client-side, but useful for query invalidation patterns)
  cart: () => ['cart'] as const,
} as const;

// Invalidation helpers
type QueryKeyFunction = (...args: unknown[]) => readonly unknown[];

export const invalidateKeys = {
  products: () => queryKeys.products(),
  orders: () => queryKeys.orders(),
  dashboard: () =>
    ['dashboard', 'funnel', 'metrics', 'recentOrders'].flatMap(
      k => (queryKeys as Record<string, QueryKeyFunction>)[k]?.() ?? []
    ),
  auth: () => ['auth'],
  all: () =>
    ['products', 'orders', 'dashboard', 'funnel', 'metrics', 'recentOrders', 'auth'].flatMap(
      k => (queryKeys as Record<string, QueryKeyFunction>)[k]?.() ?? []
    ),
};
