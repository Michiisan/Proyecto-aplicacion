import { describe, it, expect, vi, beforeEach } from 'vitest';
import { screen, waitFor, fireEvent } from '@testing-library/react';
import { customRender } from '@/test/utils';
import { CartDrawerContent } from '@/components/cart/CartDrawerContent';
import { CartSummary } from '@/components/cart/CartSummary';
import { CartItem } from '@/components/cart/CartItem';
import { useCartStore } from '@/stores/cartStore';
import { stripeApi } from '@/services/api/stripe';
import { ordersApi } from '@/services/api/orders';

// Mock stores and services
vi.mock('@/stores/cartStore', () => ({
  useCartStore: vi.fn(),
}));

vi.mock('@/services/api/stripe', () => ({
  stripeApi: {
    createCheckoutSession: vi.fn(),
    verifySession: vi.fn(),
  },
}));

vi.mock('@/services/api/orders', () => ({
  ordersApi: {
    createFromStripe: vi.fn(),
  },
}));

const mockCartItems = [
  {
    product_id: 'prod-1',
    name: 'Laptop Gaming',
    price_cents: 129999,
    quantity: 1,
    image: 'https://example.com/laptop.jpg',
  },
  {
    product_id: 'prod-2',
    name: 'Mouse Inalámbrico',
    price_cents: 2999,
    quantity: 2,
    image: 'https://example.com/mouse.jpg',
  },
];

const mockOrder = {
  id: 'order-1',
  merchant_id: 'merchant-1',
  customer_email: 'customer@example.com',
  items: [
    {
      product_id: 'prod-1',
      name: 'Laptop Gaming',
      price_cents: 129999,
      quantity: 1,
      image: 'https://example.com/laptop.jpg',
    },
    {
      product_id: 'prod-2',
      name: 'Mouse Inalámbrico',
      price_cents: 2999,
      quantity: 2,
      image: 'https://example.com/mouse.jpg',
    },
  ],
  subtotal_cents: 135997,
  tax_cents: 0,
  shipping_cents: 0,
  total_cents: 135997,
  status: 'paid' as const,
  stripe_session_id: 'cs_test_123',
  created_at: new Date().toISOString(),
  updated_at: new Date().toISOString(),
};

describe('Checkout Components Integration', () => {
  const mockUseCartStore = vi.mocked(useCartStore);
  const mockStripeApi = vi.mocked(stripeApi);
  const mockOrdersApi = vi.mocked(ordersApi);

  const mockCartActions = {
    items: [...mockCartItems],
    isOpen: true,
    addItem: vi.fn(),
    removeItem: vi.fn(),
    updateQuantity: vi.fn(),
    clearCart: vi.fn(),
    toggleCart: vi.fn(),
    openCart: vi.fn(),
    closeCart: vi.fn(),
    getTotalPrice: vi.fn().mockReturnValue(135997),
    getItemCount: vi.fn().mockReturnValue(3),
    createCheckoutSession: vi.fn(),
    redirectToCheckout: vi.fn(),
  };

  beforeEach(() => {
    vi.clearAllMocks();
    mockUseCartStore.mockReturnValue(mockCartActions);
    mockStripeApi.createCheckoutSession.mockResolvedValue({
      sessionId: 'cs_test_123',
      url: 'https://checkout.stripe.com/pay/cs_test_123',
    });
    mockStripeApi.verifySession.mockResolvedValue({
      id: 'cs_test_123',
      customer_email: 'customer@example.com',
      line_items: mockCartItems.map(item => ({
        price_data: {
          unit_amount: item.price_cents,
          currency: 'eur',
          product_data: { name: item.name, images: item.image ? [item.image] : [] },
        },
        quantity: item.quantity,
      })),
      amount_total: 135997,
      amount_subtotal: 135997,
      amount_tax: 0,
      shipping_cost: { amount_total: 0 },
    });
    mockOrdersApi.createFromStripe.mockResolvedValue(mockOrder);
  });

  describe('CartDrawerContent', () => {
    it('renders empty cart message when no items', () => {
      mockUseCartStore.mockReturnValue({
        ...mockCartActions,
        items: [],
        getItemCount: vi.fn().mockReturnValue(0),
        getTotalPrice: vi.fn().mockReturnValue(0),
      });

      customRender(<CartDrawerContent onClose={vi.fn()} />);

      expect(screen.getByText('Tu carrito está vacío')).toBeInTheDocument();
      expect(screen.getByText('Seguir comprando')).toBeInTheDocument();
    });

    it('renders cart items and summary when items exist', () => {
      customRender(<CartDrawerContent onClose={vi.fn()} />);

      expect(screen.getByText('Laptop Gaming')).toBeInTheDocument();
      expect(screen.getByText('Mouse Inalámbrico')).toBeInTheDocument();
      expect(screen.getByText('Finalizar compra')).toBeInTheDocument();
    });

    it('calls createCheckoutSession and redirectToCheckout on checkout', async () => {
      mockCartActions.createCheckoutSession.mockResolvedValue({
        sessionId: 'cs_test_123',
        url: 'https://checkout.stripe.com/pay/cs_test_123',
      });
      mockCartActions.redirectToCheckout.mockResolvedValue(undefined);

      customRender(<CartDrawerContent onClose={vi.fn()} />);

      const checkoutButton = screen.getByText('Finalizar compra');
      fireEvent.click(checkoutButton);

      await waitFor(() => {
        expect(mockCartActions.createCheckoutSession).toHaveBeenCalledWith('customer@example.com');
      });

      await waitFor(() => {
        expect(mockCartActions.redirectToCheckout).toHaveBeenCalledWith('cs_test_123', 'https://checkout.stripe.com/pay/cs_test_123');
      });
    });
  });

  describe('CartSummary', () => {
    it('renders subtotal, tax, shipping, and total', () => {
      customRender(
        <CartSummary
          subtotal={135997}
          tax={0}
          shipping={0}
          total={135997}
          itemCount={3}
          onCheckout={vi.fn()}
          onClose={vi.fn()}
        />
      );

      expect(screen.getByText('Subtotal (3 items)')).toBeInTheDocument();
      expect(screen.getByText('Total')).toBeInTheDocument();
      expect(screen.getByText('Pago seguro con Stripe (modo prueba)')).toBeInTheDocument();
    });

    it('shows tax and shipping when > 0', () => {
      customRender(
        <CartSummary
          subtotal={100000}
          tax={2100}
          shipping={500}
          total={102600}
          itemCount={2}
          onCheckout={vi.fn()}
          onClose={vi.fn()}
        />
      );

      expect(screen.getByText('Impuestos')).toBeInTheDocument();
      expect(screen.getByText('Envío')).toBeInTheDocument();
    });

    it('disables checkout button when itemCount is 0', () => {
      customRender(
        <CartSummary
          subtotal={0}
          tax={0}
          shipping={0}
          total={0}
          itemCount={0}
          onCheckout={vi.fn()}
          onClose={vi.fn()}
        />
      );

      const checkoutButton = screen.getByText('Finalizar compra');
      expect(checkoutButton).toBeDisabled();
    });
  });

  describe('CartItem', () => {
    it('renders item with correct data', () => {
      const item = mockCartItems[0];
      customRender(<CartItem item={item} />);

      expect(screen.getByText('Laptop Gaming')).toBeInTheDocument();
      expect(screen.getByText(/1299,99/)).toBeInTheDocument(); // Line total (European format with € symbol)
    });

    it('calls updateQuantity when clicking plus/minus', () => {
      const item = mockCartItems[0];
      customRender(<CartItem item={item} />);

      const incrementButton = screen.getByLabelText('Aumentar cantidad de Laptop Gaming');
      fireEvent.click(incrementButton);

      expect(mockCartActions.updateQuantity).toHaveBeenCalledWith('prod-1', 2);
    });

    it('calls removeItem when clicking remove', () => {
      const item = mockCartItems[0];
      customRender(<CartItem item={item} />);

      const removeButton = screen.getByLabelText('Eliminar Laptop Gaming del carrito');
      fireEvent.click(removeButton);

      expect(mockCartActions.removeItem).toHaveBeenCalledWith('prod-1');
    });
  });
});