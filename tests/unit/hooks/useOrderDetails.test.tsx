import { renderHook, waitFor } from '@testing-library/react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactNode } from 'react';

// Mock ordersApi
vi.mock('@/services/api/orders', () => ({
  ordersApi: {
    get: vi.fn(),
  },
}));

import { useOrderDetails } from '@/hooks/useOrderDetails';
import { ordersApi } from '@/services/api/orders';

const mockOrdersApi = ordersApi as { get: ReturnType<typeof vi.fn> };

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

const mockOrder = {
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
};

describe('useOrderDetails hook', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('fetches order details by ID', async () => {
    mockOrdersApi.get.mockResolvedValue(mockOrder);

    const { result } = renderHook(() => useOrderDetails('ord_1'), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(result.current.data).toEqual(mockOrder);
    expect(result.current.isError).toBe(false);
    expect(mockOrdersApi.get).toHaveBeenCalledWith('ord_1');
  });

  it('returns null when order not found', async () => {
    mockOrdersApi.get.mockResolvedValue(null);

    const { result } = renderHook(() => useOrderDetails('ord_1'), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(result.current.data).toBeNull();
    expect(result.current.isError).toBe(false);
  });

  it('handles fetch error', async () => {
    mockOrdersApi.get.mockRejectedValue(new Error('Not found'));

    const { result } = renderHook(() => useOrderDetails('ord_1'), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(result.current.isError).toBe(true);
    expect(result.current.error).toEqual(new Error('Not found'));
    expect(result.current.data).toBeUndefined();
  });

  it('does not fetch when ID is empty', async () => {
    const { result } = renderHook(() => useOrderDetails(''), { wrapper: TestWrapper });

    expect(result.current.data).toBeUndefined();
    expect(result.current.isLoading).toBe(false);
    expect(mockOrdersApi.get).not.toHaveBeenCalled();
  });

  it('returns refetch function', async () => {
    mockOrdersApi.get.mockResolvedValue(mockOrder);

    const { result } = renderHook(() => useOrderDetails('ord_1'), { wrapper: TestWrapper });

    await waitFor(() => expect(result.current.isLoading).toBe(false));

    expect(typeof result.current.refetch).toBe('function');
  });
});