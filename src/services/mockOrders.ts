/**
 * Mock Orders Service - Simula Supabase Orders API
 * Solo para desarrollo local sin backend
 * Activar con: VITE_MOCK_CHECKOUT=true en .env.local (reutiliza flag de checkout)
 */

import type { Order, OrderFilters, OrderRow, PaymentStatus } from '@/types/order';
import { DEMO_MERCHANT_ID } from './mockAuth';

// ============================================
// DATOS MOCK INICIALES (pedidos de demo para merchant_demo)
// ============================================

const MOCK_ORDERS: OrderRow[] = [
  {
    id: 'mock_ord_1',
    merchant_id: DEMO_MERCHANT_ID,
    customer_email: 'cliente1@email.com',
    items: [
      {
        product_id: 'prod_1',
        name: 'Camiseta Básica Algodón Orgánico',
        price_cents: 2999,
        quantity: 2,
        image: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
      },
      {
        product_id: 'prod_3',
        name: 'Zapatillas Running Pro',
        price_cents: 8999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
      },
    ] as unknown as OrderRow['items'],
    subtotal_cents: 14997,
    tax_cents: 0,
    shipping_cents: 0,
    total_cents: 14997,
    status: 'delivered',
    payment_status: 'paid',
    fulfillment_status: 'delivered',
    tracking_number: 'TRK123456789',
    tracking_carrier: 'Correos',
    tracking_url: 'https://correos.es/tracking/TRK123456789',
    shipped_at: '2026-12-02T10:00:00Z',
    delivered_at: '2026-12-04T14:30:00Z',
    processed_at: '2026-12-01T15:00:00Z',
    packed_at: '2026-12-01T16:00:00Z',
    stripe_session_id: 'mock_cs_abc123',
    created_at: '2026-12-01T14:30:00Z',
    updated_at: '2026-12-04T14:30:00Z',
  },
  {
    id: 'mock_ord_2',
    merchant_id: DEMO_MERCHANT_ID,
    customer_email: 'cliente2@email.com',
    items: [
      {
        product_id: 'prod_2',
        name: 'Pantalones Chino Slim Fit',
        price_cents: 4999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=400',
      },
      {
        product_id: 'prod_4',
        name: 'Mochila Urban 25L',
        price_cents: 5999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400',
      },
    ] as unknown as OrderRow['items'],
    subtotal_cents: 10998,
    tax_cents: 0,
    shipping_cents: 0,
    total_cents: 10998,
    status: 'processing',
    payment_status: 'paid',
    fulfillment_status: 'shipped',
    tracking_number: 'TRK987654321',
    tracking_carrier: 'Seur',
    tracking_url: 'https://seur.com/tracking/TRK987654321',
    shipped_at: '2026-12-06T09:00:00Z',
    delivered_at: null,
    processed_at: '2026-12-05T16:00:00Z',
    packed_at: '2026-12-05T17:00:00Z',
    stripe_session_id: 'mock_cs_def456',
    created_at: '2026-12-05T15:45:00Z',
    updated_at: '2026-12-06T09:00:00Z',
  },
  {
    id: 'mock_ord_3',
    merchant_id: DEMO_MERCHANT_ID,
    customer_email: 'cliente3@email.com',
    items: [
      {
        product_id: 'prod_5',
        name: 'Reloj Inteligente Sport',
        price_cents: 19999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400',
      },
    ] as unknown as OrderRow['items'],
    subtotal_cents: 19999,
    tax_cents: 0,
    shipping_cents: 0,
    total_cents: 19999,
    status: 'pending',
    payment_status: 'paid',
    fulfillment_status: 'pending',
    tracking_number: null,
    tracking_carrier: null,
    tracking_url: null,
    shipped_at: null,
    delivered_at: null,
    processed_at: null,
    packed_at: null,
    stripe_session_id: 'mock_cs_ghi789',
    created_at: '2026-12-07T11:20:00Z',
    updated_at: '2026-12-07T11:20:00Z',
  },
  {
    id: 'mock_ord_4',
    merchant_id: DEMO_MERCHANT_ID,
    customer_email: 'cliente4@email.com',
    items: [
      {
        product_id: 'prod_6',
        name: 'Auriculares Cancelación Ruido',
        price_cents: 14999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400',
      },
      {
        product_id: 'prod_8',
        name: 'Botella Térmica 500ml',
        price_cents: 2499,
        quantity: 2,
        image: 'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=400',
      },
    ] as unknown as OrderRow['items'],
    subtotal_cents: 19997,
    tax_cents: 0,
    shipping_cents: 0,
    total_cents: 19997,
    status: 'cancelled',
    payment_status: 'refunded',
    fulfillment_status: 'cancelled',
    tracking_number: null,
    tracking_carrier: null,
    tracking_url: null,
    shipped_at: null,
    delivered_at: null,
    processed_at: '2026-12-07T10:00:00Z',
    packed_at: null,
    stripe_session_id: 'mock_cs_jkl012',
    created_at: '2026-12-07T09:30:00Z',
    updated_at: '2026-12-07T12:00:00Z',
  },
  {
    id: 'mock_ord_5',
    merchant_id: DEMO_MERCHANT_ID,
    customer_email: 'cliente5@email.com',
    items: [
      {
        product_id: 'prod_7',
        name: 'Chaqueta Impermeable Ligera',
        price_cents: 7999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=400',
      },
      {
        product_id: 'prod_1',
        name: 'Camiseta Básica Algodón Orgánico',
        price_cents: 2999,
        quantity: 3,
        image: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
      },
    ] as unknown as OrderRow['items'],
    subtotal_cents: 16996,
    tax_cents: 0,
    shipping_cents: 0,
    total_cents: 16996,
    status: 'processing',
    payment_status: 'paid',
    fulfillment_status: 'packed',
    tracking_number: null,
    tracking_carrier: null,
    tracking_url: null,
    shipped_at: null,
    delivered_at: null,
    processed_at: '2026-12-08T14:00:00Z',
    packed_at: '2026-12-08T15:00:00Z',
    stripe_session_id: 'mock_cs_mno345',
    created_at: '2026-12-08T13:15:00Z',
    updated_at: '2026-12-08T15:00:00Z',
  },
  {
    id: 'mock_ord_6',
    merchant_id: DEMO_MERCHANT_ID,
    customer_email: 'demo@cliente.com',
    items: [
      {
        product_id: 'prod_1',
        name: 'Camiseta Básica Algodón Orgánico',
        price_cents: 2999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
      },
      {
        product_id: 'prod_2',
        name: 'Pantalones Chino Slim Fit',
        price_cents: 4999,
        quantity: 1,
        image: 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=400',
      },
    ] as unknown as OrderRow['items'],
    subtotal_cents: 7998,
    tax_cents: 0,
    shipping_cents: 0,
    total_cents: 7998,
    status: 'delivered',
    payment_status: 'paid',
    fulfillment_status: 'delivered',
    tracking_number: 'TRK555666777',
    tracking_carrier: 'Correos',
    tracking_url: 'https://correos.es/tracking/TRK555666777',
    shipped_at: '2026-12-03T10:00:00Z',
    delivered_at: '2026-12-05T14:30:00Z',
    processed_at: '2026-12-02T15:00:00Z',
    packed_at: '2026-12-02T16:00:00Z',
    stripe_session_id: 'mock_cs_pqr678',
    created_at: '2026-12-02T14:30:00Z',
    updated_at: '2026-12-05T14:30:00Z',
  },
];

// ============================================
// STORAGE KEYS
// ============================================

const STORAGE_KEY = 'mock_orders';
const STORAGE_VERSION_KEY = 'mock_orders_version';
const CURRENT_VERSION = 4; // Incrementado para usar DEMO_MERCHANT_ID consistente
const MERCHANT_ID = DEMO_MERCHANT_ID;

// ============================================
// HELPERS
// ============================================

function getStoredOrders(): OrderRow[] {
  if (typeof window === 'undefined') return [...MOCK_ORDERS];
  try {
    // Verificar versión para migrar datos si cambió
    const storedVersion = parseInt(localStorage.getItem(STORAGE_VERSION_KEY) || '0', 10);
    if (storedVersion < CURRENT_VERSION) {
      // Versión antigua o sin versión: resetear a datos actuales
      localStorage.setItem(STORAGE_KEY, JSON.stringify(MOCK_ORDERS));
      localStorage.setItem(STORAGE_VERSION_KEY, String(CURRENT_VERSION));
      return [...MOCK_ORDERS];
    }

    const stored = localStorage.getItem(STORAGE_KEY);
    if (stored) return JSON.parse(stored);
    // Primera vez: guardar datos iniciales
    localStorage.setItem(STORAGE_KEY, JSON.stringify(MOCK_ORDERS));
    localStorage.setItem(STORAGE_VERSION_KEY, String(CURRENT_VERSION));
    return [...MOCK_ORDERS];
  } catch {
    return [...MOCK_ORDERS];
  }
}

function saveOrders(orders: OrderRow[]): void {
  if (typeof window !== 'undefined') {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(orders));
  }
}

function simulateLatency(ms: number = 300): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}

function applyFilters(orders: OrderRow[], filters?: OrderFilters, merchantId?: string): OrderRow[] {
  let result = [...orders];

  // SECURITY: Always enforce merchant_id filtering first.
  // customerEmail is an ADDITIONAL constraint, not a replacement for merchant_id.
  // This prevents IDOR where a merchant could see orders from other merchants.
  const effectiveMerchantId = merchantId || MERCHANT_ID;
  result = result.filter(o => o.merchant_id === effectiveMerchantId);

  // Filtro por status (legacy)
  if (filters?.status?.length) {
    result = result.filter(o => filters.status!.includes(o.status));
  }

  // Filtro por payment_status
  if (filters?.payment_status?.length) {
    result = result.filter(o => filters.payment_status!.includes(o.payment_status));
  }

  // Filtro por fulfillment_status
  if (filters?.fulfillment_status?.length) {
    result = result.filter(o => filters.fulfillment_status!.includes(o.fulfillment_status));
  }

  // Filtro por rango de fechas
  if (filters?.dateFrom) {
    result = result.filter(o => o.created_at >= filters.dateFrom!);
  }
  if (filters?.dateTo) {
    result = result.filter(o => o.created_at <= filters.dateTo!);
  }

  // Filtro por email cliente (additional constraint within merchant scope)
  if (filters?.customerEmail) {
    const search = filters.customerEmail.toLowerCase();
    result = result.filter(o => o.customer_email.toLowerCase().includes(search));
  }

  // Ordenación
  const sortBy = filters?.sortBy || 'created_at';
  const sortOrder = filters?.sortOrder || 'desc';
  result.sort((a, b) => {
    const aVal = a[sortBy as keyof OrderRow];
    const bVal = b[sortBy as keyof OrderRow];
    // Handle null/undefined values
    if (aVal == null && bVal == null) return 0;
    if (aVal == null) return sortOrder === 'asc' ? -1 : 1;
    if (bVal == null) return sortOrder === 'asc' ? 1 : -1;
    if (aVal < bVal) return sortOrder === 'asc' ? -1 : 1;
    if (aVal > bVal) return sortOrder === 'asc' ? 1 : -1;
    return 0;
  });

  return result;
}

function mapRowToOrder(row: OrderRow): Order {
  return {
    id: row.id,
    merchant_id: row.merchant_id,
    customer_email: row.customer_email,
    items: row.items as unknown as Order['items'],
    subtotal_cents: row.subtotal_cents,
    tax_cents: row.tax_cents,
    shipping_cents: row.shipping_cents,
    total_cents: row.total_cents,
    status: row.status,
    payment_status: row.payment_status,
    fulfillment_status: row.fulfillment_status,
    tracking_number: row.tracking_number,
    tracking_carrier: row.tracking_carrier,
    tracking_url: row.tracking_url,
    shipped_at: row.shipped_at,
    delivered_at: row.delivered_at,
    processed_at: row.processed_at,
    packed_at: row.packed_at,
    stripe_session_id: row.stripe_session_id,
    created_at: row.created_at,
    updated_at: row.updated_at,
  };
}

// ============================================
// MOCK API
// ============================================

export const mockOrdersApi = {
  async list(
    filters?: OrderFilters,
    merchantId?: string
  ): Promise<{ data: Order[]; count: number }> {
    await simulateLatency(200);

    const allOrders = getStoredOrders();
    const filtered = applyFilters(allOrders, filters, merchantId);

    const count = filtered.length;

    // Paginación
    const page = filters?.page || 1;
    const pageSize = filters?.pageSize || 20;
    const from = (page - 1) * pageSize;
    const to = from + pageSize;
    const paginated = filtered.slice(from, to);

    return {
      data: paginated.map(mapRowToOrder),
      count,
    };
  },

  async get(id: string, merchantId?: string): Promise<Order | null> {
    await simulateLatency(150);

    const allOrders = getStoredOrders();
    const effectiveMerchantId = merchantId || MERCHANT_ID;
    const order = allOrders.find(o => o.id === id && o.merchant_id === effectiveMerchantId);
    return order ? mapRowToOrder(order) : null;
  },

  // Utilidades para testing/debug
  _reset(): void {
    if (typeof window !== 'undefined') {
      localStorage.removeItem(STORAGE_KEY);
    }
  },

  _getAll(): OrderRow[] {
    return getStoredOrders();
  },

  // Añadir orden nueva (para testing flujo checkout completo)
  _addOrder(order: OrderRow): void {
    const allOrders = getStoredOrders();
    allOrders.unshift(order);
    saveOrders(allOrders);
  },

  // Actualizar estado de pago (reembolso, etc.)
  async updatePaymentStatus(id: string, payment_status: PaymentStatus): Promise<Order | null> {
    await simulateLatency(300);

    const allOrders = getStoredOrders();
    const index = allOrders.findIndex(o => o.id === id && o.merchant_id === MERCHANT_ID);

    if (index === -1) return null;

    const updated: OrderRow = {
      ...allOrders[index],
      payment_status,
      // Cuando se reembolsa, el estado legacy pasa a 'refunded' y fulfillment a 'cancelled'
      status: payment_status === 'refunded' ? 'refunded' : allOrders[index].status,
      fulfillment_status:
        payment_status === 'refunded' ? 'cancelled' : allOrders[index].fulfillment_status,
      updated_at: new Date().toISOString(),
    };

    allOrders[index] = updated;
    saveOrders(allOrders);

    return mapRowToOrder(updated);
  },

  // Eliminar orden (con enforce de merchant_id para evitar IDOR)
  async delete(id: string): Promise<void> {
    await simulateLatency(200);

    const allOrders = getStoredOrders();
    const filtered = allOrders.filter(o => !(o.id === id && o.merchant_id === MERCHANT_ID));

    if (filtered.length === allOrders.length) {
      throw new Error('Orden no encontrada');
    }

    saveOrders(filtered);
  },

  // Actualizar estado de cumplimiento (empaquetado, enviado, entregado, cancelado)
  async updateFulfillmentStatus(
    id: string,
    request: {
      fulfillment_status: import('@/types/order').FulfillmentStatus;
      tracking_number?: string;
      tracking_carrier?: string;
      tracking_url?: string;
    }
  ): Promise<Order | null> {
    await simulateLatency(300);

    const allOrders = getStoredOrders();
    const index = allOrders.findIndex(o => o.id === id && o.merchant_id === MERCHANT_ID);

    if (index === -1) return null;

    const now = new Date().toISOString();
    const updated: OrderRow = {
      ...allOrders[index],
      fulfillment_status: request.fulfillment_status,
      tracking_number: request.tracking_number ?? allOrders[index].tracking_number,
      tracking_carrier: request.tracking_carrier ?? allOrders[index].tracking_carrier,
      tracking_url: request.tracking_url ?? allOrders[index].tracking_url,
      updated_at: now,
    };

    // Actualizar timestamps según el estado
    if (request.fulfillment_status === 'packed') {
      updated.packed_at = now;
    }
    if (request.fulfillment_status === 'shipped') {
      updated.shipped_at = now;
    }
    if (request.fulfillment_status === 'delivered') {
      updated.delivered_at = now;
    }

    allOrders[index] = updated;
    saveOrders(allOrders);

    return mapRowToOrder(updated);
  },
};

// ============================================
// DETECTOR DE MODO MOCK
// ============================================
// SECURITY NOTE: This intentionally does NOT check import.meta.env.DEV
// This is a MOCK-FIRST PORTFOLIO PROJECT - mock mode IS production mode.
// There is no real backend (Supabase/Stripe). The app runs entirely on localStorage.
// Deploy target: Vercel with VITE_MOCK_*=true env vars.
// Adding && import.meta.env.DEV would BREAK the live portfolio deployment.
// See: project-decisions.md "Mock-first offline e-commerce"
// Reutiliza la flag de checkout ya que orders y checkout van juntos
export function isMockOrdersEnabled(): boolean {
  return import.meta.env.VITE_MOCK_CHECKOUT === 'true';
}
