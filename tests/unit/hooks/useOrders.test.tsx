import { renderHook, waitFor } from '@testing-library/react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactNode } from 'react';

// Mock ordersApi
vi.mock('@/services/api/orders', () => ({
  ordersApi: {
    listCustomerOrders: vi.fn(),
  },
}));

// Mock authStore to provide a user with email
vi.mock('@/stores/authStore', () => ({
  useAuthStore: vi.fn((selector) => selector({ user: { email: 'customer@test.com' } })),
}));

import { useOrders } from '@/hooks/useOrders';
import { ordersApi } from '@/services/api/orders';

const mockOrdersApi = ordersApi as { listCustomerOrders: ReturnType<typeof vi.fn> };

function TestWrapper({ children }: { children: ReactNode }) {
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: { retry: false },
    },
  });
  return (
    <QueryClientProvider client={queryClient}>
      {children}
    </QueryClientProvider>
  );
}

const mockOrders = [
  {
    id: 'ord_1',
    merchant_id: 'merchant_1',
    customer_email: 'customer@test.com',
    items: [
      { product_id: 'prod_1', name: 'Product 1', price_cents: 1000, quantity: 2, image: null },
    ],
    subtotal_cents: 2000,
    tax_cents: 420,
    shipping_cents: 0,
    total_cents: 2420,
    status: 'processing' as const,
    payment_status: 'paid' as const,
    fulfillment_status: 'pending' as const,
    tracking_number: null,
    tracking_carrier: null,
    tracking_url: null,
    shipped_at: null,
    delivered_at: null,
    processed_at: '2026-01-15T10:00:00Z',
    packed_at: null,
    stripe_session_id: 'cs_test_1',
    created_at: '2026-01-15T10:00:00Z',
    updated_at: '2026-01-15T10:00:00Z',
  },
];

describe('useOrders hook', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('fetches customer orders successfully', async () => {
    mockOrdersApi.listCustomerOrders.mockResolvedValue(mockOrders);

    const { result } = renderHook(() => useOrders(), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(result.current.data).toEqual(mockOrders);
    expect(result.current.isError).toBe(false);
    expect(mockOrdersApi.listCustomerOrders).toHaveBeenCalledWith(undefined, 'customer@test.com');
  });

  it('handles fetch error', async () => {
    mockOrdersApi.listCustomerOrders.mockRejectedValue(new Error('Network error'));

    const { result } = renderHook(() => useOrders(), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(result.current.isError).toBe(true);
    expect(result.current.error).toEqual(new Error('Network error'));
    expect(result.current.data).toBeUndefined();
  });

  it('accepts filters parameter', async () => {
    mockOrdersApi.listCustomerOrders.mockResolvedValue(mockOrders);

    const filters = { page: 2, pageSize: 10, status: ['delivered'] as const };
    const { result } = renderHook(() => useOrders(filters), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(mockOrdersApi.listCustomerOrders).toHaveBeenCalledWith(filters, 'customer@test.com');
  });

  it('returns refetch function', async () => {
    mockOrdersApi.listCustomerOrders.mockResolvedValue(mockOrders);

    const { result } = renderHook(() => useOrders(), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(typeof result.current.refetch).toBe('function');
  });

  it('returns empty array when no orders', async () => {
    mockOrdersApi.listCustomerOrders.mockResolvedValue([]);

    const { result } = renderHook(() => useOrders(), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(result.current.data).toEqual([]);
    expect(mockOrdersApi.listCustomerOrders).toHaveBeenCalledWith(undefined, 'customer@test.com');
  });
});