import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { OrderDetailDrawer } from '@/components/customer/OrderDetailDrawer';

const mockOrder = {
  id: 'ord_1',
  merchant_id: 'merchant_1',
  customer_email: 'customer@test.com',
  items: [
    { product_id: 'prod_1', name: 'Product 1', price_cents: 1000, quantity: 2, image: null },
    { product_id: 'prod_2', name: 'Product 2', price_cents: 5000, quantity: 1, image: 'https://example.com/img.jpg' },
  ],
  subtotal_cents: 7000,
  tax_cents: 1470,
  shipping_cents: 0,
  total_cents: 8470,
  status: 'shipped' as const,
  payment_status: 'paid' as const,
  fulfillment_status: 'shipped' as const,
  tracking_number: 'TRACK123',
  tracking_carrier: 'Correos',
  tracking_url: 'https://www.correos.es/ssi/seguimiento/envio/TRACK123',
  shipped_at: '2026-01-16T10:00:00Z',
  delivered_at: null,
  processed_at: '2026-01-15T10:00:00Z',
  packed_at: '2026-01-16T09:00:00Z',
  stripe_session_id: 'cs_test_1',
  created_at: '2026-01-15T10:00:00Z',
  updated_at: '2026-01-16T10:00:00Z',
};

const mockOrderDelivered = {
  ...mockOrder,
  fulfillment_status: 'delivered' as const,
  delivered_at: '2026-01-18T10:00:00Z',
};

const mockOrderPending = {
  ...mockOrder,
  fulfillment_status: 'pending' as const,
  tracking_number: null,
  tracking_carrier: null,
  tracking_url: null,
  shipped_at: null,
  packed_at: null,
  processed_at: null,
};

describe('OrderDetailDrawer', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  const renderDrawer = (order = mockOrder, isOpen = true) => {
    return render(
      <OrderDetailDrawer isOpen={isOpen} onClose={vi.fn()} order={order} />
    );
  };

  it('renders nothing when closed', () => {
    renderDrawer(mockOrder, false);
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('renders drawer with order details when open', () => {
    renderDrawer();

    expect(screen.getByRole('dialog')).toBeInTheDocument();
    expect(screen.getByText('Detalles del pedido #ord_1')).toBeInTheDocument();
  });

  it('shows order info: ID, customer, dates', () => {
    renderDrawer();

    expect(screen.getByText('ID del pedido')).toBeInTheDocument();
    expect(screen.getByText('ord_1')).toBeInTheDocument();
    expect(screen.getByText('Cliente')).toBeInTheDocument();
    expect(screen.getByText('customer@test.com')).toBeInTheDocument();
    expect(screen.getByText('Fecha')).toBeInTheDocument();
  });

  it('shows payment status badge', () => {
    renderDrawer();

    expect(screen.getByText('Estado de pago:')).toBeInTheDocument();
    expect(screen.getByText('Pagado')).toBeInTheDocument();
  });

  it('shows fulfillment status badge', () => {
    renderDrawer();

    // Use getByRole or getByTestId for more reliable matching
    expect(screen.getByText('Estado de envío:')).toBeInTheDocument();
    // "Enviado" appears in: legacy status, fulfillment status badge, and timeline
    // Check that at least the fulfillment status badge shows "Enviado"
    expect(screen.getAllByText('Enviado')).toHaveLength(3);
  });

  it('shows items with pricing and quantities', () => {
    renderDrawer();

    expect(screen.getByText('Product 1')).toBeInTheDocument();
    expect(screen.getByText('Product 2')).toBeInTheDocument();
    // Currency format may include non-breaking space
    expect(screen.getByText(/10,00\s*€/)).toBeInTheDocument();
    // "50,00 €" appears twice: as unit price for Product 2 and as line total
    expect(screen.getAllByText(/50,00\s*€/)).toHaveLength(2);
    // Quantity "2" for Product 1, "1" for Product 2 - use specific text match
    expect(screen.getByText('Cantidad: 2')).toBeInTheDocument();
    expect(screen.getByText('Cantidad: 1')).toBeInTheDocument();
    expect(screen.getByText(/20,00\s*€/)).toBeInTheDocument();
  });

  it('shows totals breakdown', () => {
    renderDrawer();

    expect(screen.getByText('Subtotal')).toBeInTheDocument();
    expect(screen.getByText('70,00 €')).toBeInTheDocument();
    expect(screen.getByText('Impuestos')).toBeInTheDocument();
    expect(screen.getByText('14,70 €')).toBeInTheDocument();
    expect(screen.getByText('Total')).toBeInTheDocument();
    expect(screen.getByText('84,70 €')).toBeInTheDocument();
  });

  it('shows tracking info when shipped', () => {
    renderDrawer();

    expect(screen.getByText('Información de seguimiento')).toBeInTheDocument();
    expect(screen.getByText('Transportista')).toBeInTheDocument();
    expect(screen.getByText('Correos')).toBeInTheDocument();
    expect(screen.getByText('Número de seguimiento')).toBeInTheDocument();
    expect(screen.getByText('TRACK123')).toBeInTheDocument();
    expect(screen.getByText('Ver en transportista')).toBeInTheDocument();
    expect(screen.getByText(/Fecha de env[ií]o/)).toBeInTheDocument();
  });

  it('shows fulfillment timeline with processed, packed, shipped', () => {
    renderDrawer();

    expect(screen.getByText('Cronología de envío')).toBeInTheDocument();
    expect(screen.getByText('Procesando')).toBeInTheDocument();
    expect(screen.getByText('Empaquetado')).toBeInTheDocument();
    // "Enviado" appears in: legacy status, fulfillment status badge, and timeline
    expect(screen.getAllByText('Enviado')).toHaveLength(3);
    // "Entregado" appears in timeline as NOT completed (gray-400)
    expect(screen.getByText('Entregado')).toBeInTheDocument();
  });

  it('shows delivered in timeline when delivered', () => {
    renderDrawer(mockOrderDelivered);

    // "Entregado" appears 3 times: legacy status, fulfillment status badge, and timeline (completed)
    expect(screen.getAllByText('Entregado')).toHaveLength(3);
  });

  it('does not show tracking when pending', () => {
    renderDrawer(mockOrderPending);

    expect(screen.queryByText('Información de seguimiento')).not.toBeInTheDocument();
    expect(screen.queryByText('Transportista')).not.toBeInTheDocument();
  });

  it('does not show timeline when no timestamps', () => {
    renderDrawer(mockOrderPending);

    expect(screen.queryByText('Cronología de envío')).not.toBeInTheDocument();
  });

  it('closes drawer when close button clicked', async () => {
    const onClose = vi.fn();
    render(
      <OrderDetailDrawer isOpen={true} onClose={onClose} order={mockOrder} />
    );

    await userEvent.click(screen.getByText('Cerrar'));

    expect(onClose).toHaveBeenCalledTimes(1);
  });

  it('closes drawer when clicking overlay', async () => {
    const onClose = vi.fn();
    render(
      <OrderDetailDrawer isOpen={true} onClose={onClose} order={mockOrder} />
    );

    // Click on the overlay (the backdrop with bg-black/50 class)
    const overlay = screen.getByTestId('drawer-overlay') || document.querySelector('.fixed.inset-0.bg-black\\/50');
    if (overlay) {
      await userEvent.click(overlay);
    }

    expect(onClose).toHaveBeenCalledTimes(1);
  });
});