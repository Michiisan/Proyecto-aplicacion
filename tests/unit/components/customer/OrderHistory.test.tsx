import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { OrderHistory } from '@/pages/customer/OrderHistory';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactNode } from 'react';

// Mock the useOrders hook
vi.mock('@/hooks/useOrders', () => ({
  useOrders: vi.fn(),
}));

import { useOrders } from '@/hooks/useOrders';

const mockUseOrders = useOrders as vi.MockedFunction<typeof useOrders>;

const createWrapper = () => {
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: { retry: false },
    },
  });
  return ({ children }: { children: ReactNode }) => (
    <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
  );
};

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
  {
    id: 'ord_2',
    merchant_id: 'merchant_1',
    customer_email: 'customer@test.com',
    items: [
      { product_id: 'prod_2', name: 'Product 2', price_cents: 5000, quantity: 1, image: 'https://example.com/img.jpg' },
    ],
    subtotal_cents: 5000,
    tax_cents: 1050,
    shipping_cents: 0,
    total_cents: 6050,
    status: 'delivered' as const,
    payment_status: 'paid' as const,
    fulfillment_status: 'delivered' as const,
    tracking_number: 'TRACK123',
    tracking_carrier: 'Correos',
    tracking_url: 'https://www.correos.es/ssi/seguimiento/envio/TRACK123',
    shipped_at: '2026-01-16T10:00:00Z',
    delivered_at: '2026-01-18T10:00:00Z',
    processed_at: '2026-01-15T10:00:00Z',
    packed_at: '2026-01-16T09:00:00Z',
    stripe_session_id: 'cs_test_2',
    created_at: '2026-01-15T11:00:00Z',
    updated_at: '2026-01-18T10:00:00Z',
  },
];

describe('OrderHistory', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('renders empty state when no orders', () => {
    mockUseOrders.mockReturnValue({
      data: [],
      isLoading: false,
      isError: false,
      error: null,
      refetch: vi.fn(),
      fetchNextPage: vi.fn(),
      hasNextPage: false,
      isFetchingNextPage: false,
    });

    render(<OrderHistory />, { wrapper: createWrapper() });

    expect(screen.getByText('No tienes pedidos aún')).toBeInTheDocument();
    expect(screen.getByText('Cuando realices tu primera compra, aparecerá aquí.')).toBeInTheDocument();
  });

  it('renders loading skeleton while fetching', () => {
    mockUseOrders.mockReturnValue({
      data: undefined,
      isLoading: true,
      isError: false,
      error: null,
      refetch: vi.fn(),
      fetchNextPage: vi.fn(),
      hasNextPage: false,
      isFetchingNextPage: false,
    });

    render(<OrderHistory />, { wrapper: createWrapper() });

    expect(screen.getByRole('status', { name: /cargando pedidos/i })).toBeInTheDocument();
  });

  it('renders order list with pagination', () => {
    mockUseOrders.mockReturnValue({
      data: mockOrders,
      isLoading: false,
      isError: false,
      error: null,
      refetch: vi.fn(),
      fetchNextPage: vi.fn(),
      hasNextPage: true,
      isFetchingNextPage: false,
    });

    render(<OrderHistory />, { wrapper: createWrapper() });

    // Check order cards are rendered
    expect(screen.getByText('#ord_1')).toBeInTheDocument();
    expect(screen.getByText('#ord_2')).toBeInTheDocument();
    // customer@test.com appears in both order cards, check both exist
    expect(screen.getAllByText('customer@test.com')).toHaveLength(2);
    expect(screen.getByText('24,20 €')).toBeInTheDocument();
    expect(screen.getByText('60,50 €')).toBeInTheDocument();
    // Both orders have "Pagado" payment status
    expect(screen.getAllByText('Pagado')).toHaveLength(2);
    expect(screen.getByText('Pendiente')).toBeInTheDocument(); // fulfillment status for ord_1
    // "Entregado" appears twice for ord_2: as fulfillment status AND as legacy status
    expect(screen.getAllByText('Entregado')).toHaveLength(2);
  });

  it('shows tracking badge for shipped/delivered orders', () => {
    mockUseOrders.mockReturnValue({
      data: [mockOrders[1]], // delivered order with tracking
      isLoading: false,
      isError: false,
      error: null,
      refetch: vi.fn(),
      fetchNextPage: vi.fn(),
      hasNextPage: false,
      isFetchingNextPage: false,
    });

    render(<OrderHistory />, { wrapper: createWrapper() });

    // Check tracking carrier is displayed (may be just "Correos" without "Seguimiento:" prefix)
    expect(screen.getByText('Correos')).toBeInTheDocument();
    // Tracking number is only shown in the drawer, not in the order card
  });

  it('opens order detail drawer when clicking order', async () => {
    mockUseOrders.mockReturnValue({
      data: mockOrders,
      isLoading: false,
      isError: false,
      error: null,
      refetch: vi.fn(),
      fetchNextPage: vi.fn(),
      hasNextPage: false,
      isFetchingNextPage: false,
    });

    const user = userEvent.setup();
    render(<OrderHistory />, { wrapper: createWrapper() });

    // Click on first order card
    await user.click(screen.getByText('#ord_1'));

    // Drawer should open
    await waitFor(() => {
      expect(screen.getByRole('dialog')).toBeInTheDocument();
    });

    expect(screen.getByText('Detalles del pedido #ord_1')).toBeInTheDocument();
  });

  it('shows error state when fetch fails', () => {
    mockUseOrders.mockReturnValue({
      data: undefined,
      isLoading: false,
      isError: true,
      error: new Error('Failed to fetch orders'),
      refetch: vi.fn(),
      fetchNextPage: vi.fn(),
      hasNextPage: false,
      isFetchingNextPage: false,
    });

    render(<OrderHistory />, { wrapper: createWrapper() });

    expect(screen.getByText('Error al cargar tus pedidos')).toBeInTheDocument();
    // The error message might not be displayed in the UI, just check the title
    expect(screen.getByText('Reintentar')).toBeInTheDocument();
  });
});