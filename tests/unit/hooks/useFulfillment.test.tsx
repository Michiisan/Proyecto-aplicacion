import { renderHook, act } from '@testing-library/react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { useFulfillment } from '@/hooks/useFulfillment';
import { ordersApi } from '@/services/api/orders';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactNode } from 'react';
import type { FulfillmentStatus } from '@/types/order';

vi.mock('@/services/api/orders');

const mockOrdersApi = ordersApi as vi.Mocked<typeof ordersApi>;

const createWrapper = () => {
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: { retry: false },
      mutations: { retry: false },
    },
  });
  return ({ children }: { children: ReactNode }) => (
    <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
  );
};

const mockOrder = {
  id: 'ord_1',
  merchant_id: 'merchant_1',
  customer_email: 'customer@test.com',
  items: [],
  subtotal_cents: 1000,
  tax_cents: 0,
  shipping_cents: 0,
  total_cents: 1000,
  status: 'paid' as const,
  payment_status: 'paid' as const,
  fulfillment_status: 'pending' as const,
  tracking_number: null,
  tracking_carrier: null,
  tracking_url: null,
  shipped_at: null,
  delivered_at: null,
  processed_at: null,
  packed_at: null,
  stripe_session_id: 'cs_test_1',
  created_at: '2026-01-15T10:00:00Z',
  updated_at: '2026-01-15T10:00:00Z',
};

describe('useFulfillment', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('returns valid transitions for pending fulfillment status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getValidTransitions('pending')).toEqual(['processing', 'cancelled']);
  });

  it('returns valid transitions for processing fulfillment status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getValidTransitions('processing')).toEqual(['packed', 'cancelled']);
  });

  it('returns valid transitions for packed fulfillment status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getValidTransitions('packed')).toEqual(['shipped', 'cancelled']);
  });

  it('returns valid transitions for shipped fulfillment status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getValidTransitions('shipped')).toEqual(['delivered', 'cancelled']);
  });

  it('returns valid transitions for delivered fulfillment status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getValidTransitions('delivered')).toEqual(['cancelled']);
  });

  it('returns empty array for cancelled fulfillment status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getValidTransitions('cancelled')).toEqual([]);
  });

  it('returns empty array for unknown fulfillment status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getValidTransitions('unknown' as FulfillmentStatus)).toEqual([]);
  });

  it('checks if fulfillment action is allowed when payment_status is paid', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    const canFulfill = result.current.canFulfill(mockOrder);
    expect(canFulfill).toBe(true);
  });

  it('returns false for canFulfill when payment_status is pending', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    const orderPending = { ...mockOrder, payment_status: 'pending' as const };
    const canFulfill = result.current.canFulfill(orderPending);
    expect(canFulfill).toBe(false);
  });

  it('returns false for canFulfill when payment_status is refunded', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    const orderRefunded = { ...mockOrder, payment_status: 'refunded' as const };
    const canFulfill = result.current.canFulfill(orderRefunded);
    expect(canFulfill).toBe(false);
  });

  it('returns false for canFulfill when payment_status is failed', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    const orderFailed = { ...mockOrder, payment_status: 'failed' as const };
    const canFulfill = result.current.canFulfill(orderFailed);
    expect(canFulfill).toBe(false);
  });

  it('returns false for canFulfill when payment_status is partially_refunded', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    const orderPartialRefund = { ...mockOrder, payment_status: 'partially_refunded' as const };
    const canFulfill = result.current.canFulfill(orderPartialRefund);
    expect(canFulfill).toBe(false);
  });

  it('returns tracking required for shipped status', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.isTrackingRequired('shipped')).toBe(true);
    expect(result.current.isTrackingRequired('delivered')).toBe(false);
    expect(result.current.isTrackingRequired('processing')).toBe(false);
    expect(result.current.isTrackingRequired('packed')).toBe(false);
    expect(result.current.isTrackingRequired('pending')).toBe(false);
    expect(result.current.isTrackingRequired('cancelled')).toBe(false);
  });

  it('gets next fulfillment status label', () => {
    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    expect(result.current.getNextStatusLabel('pending')).toBe('Procesando');
    expect(result.current.getNextStatusLabel('processing')).toBe('Empaquetado');
    expect(result.current.getNextStatusLabel('packed')).toBe('Enviar');
    expect(result.current.getNextStatusLabel('shipped')).toBe('Entregado');
    expect(result.current.getNextStatusLabel('delivered')).toBe('');
    expect(result.current.getNextStatusLabel('cancelled')).toBe('');
  });

  it('updates fulfillment status via mutation', async () => {
    const updatedOrder = {
      ...mockOrder,
      fulfillment_status: 'processing' as const,
      processed_at: '2026-01-15T11:00:00Z',
    };

    mockOrdersApi.updateFulfillmentStatus.mockResolvedValue(updatedOrder);

    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    await act(async () => {
      await result.current.updateFulfillment.mutateAsync({
        id: 'ord_1',
        fulfillment_status: 'processing',
      });
    });

    expect(mockOrdersApi.updateFulfillmentStatus).toHaveBeenCalledWith('ord_1', {
      fulfillment_status: 'processing',
      tracking_number: undefined,
      tracking_carrier: undefined,
      tracking_url: undefined,
    });
  });

  it('updates fulfillment status with tracking for shipped', async () => {
    const updatedOrder = {
      ...mockOrder,
      fulfillment_status: 'shipped' as const,
      shipped_at: '2026-01-16T10:00:00Z',
      tracking_number: 'TRACK123',
      tracking_carrier: 'Correos',
      tracking_url: 'https://www.correos.es/ssi/seguimiento/envio/TRACK123',
    };

    mockOrdersApi.updateFulfillmentStatus.mockResolvedValue(updatedOrder);

    const { result } = renderHook(() => useFulfillment(), { wrapper: createWrapper() });

    await act(async () => {
      await result.current.updateFulfillment.mutateAsync({
        id: 'ord_1',
        fulfillment_status: 'shipped',
        tracking_number: 'TRACK123',
        tracking_carrier: 'Correos',
      });
    });

    expect(mockOrdersApi.updateFulfillmentStatus).toHaveBeenCalledWith('ord_1', {
      fulfillment_status: 'shipped',
      tracking_number: 'TRACK123',
      tracking_carrier: 'Correos',
      tracking_url: 'https://www.correos.es/ssi/seguimiento/envio/TRACK123',
    });
  });
});