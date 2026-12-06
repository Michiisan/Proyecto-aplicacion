/**
 * Mock Checkout Service - Simula Stripe Checkout + Supabase Orders
 * Solo para desarrollo local sin backend
 * Activar con: VITE_MOCK_CHECKOUT=true en .env.local
 */

import type { Order, OrderItem } from '@/types/order';
import { v4 as uuidv4 } from 'uuid';

// ============================================
// TIPOS MOCK
// ============================================

export interface MockCheckoutSession {
  id: string;
  url: string;
  customer_email: string;
  amount_total: number;
  amount_subtotal: number;
  amount_tax: number | null;
  shipping_cost: { amount_total: number } | null;
  metadata?: Record<string, string>;
  items: Array<{
    product_id: string;
    name: string;
    price_cents: number;
    quantity: number;
    image?: string;
  }>;
  line_items?: Array<{
    price_data: {
      unit_amount: number;
      currency: string;
      product_data: { name: string; images?: string[] };
    };
    quantity: number;
  }>;
}

// ============================================
// MOCK: createCheckoutSession
// Simula llamada a Edge Function create-checkout
// ============================================

export async function mockCreateCheckoutSession(input: {
  items: Array<{
    product_id: string;
    name: string;
    price_cents: number;
    quantity: number;
    image?: string;
  }>;
  customerEmail: string;
  successUrl: string;
  cancelUrl: string;
  metadata?: Record<string, string>;
}): Promise<{ sessionId: string; url: string }> {
  // Simular latencia de red
  await new Promise(resolve => setTimeout(resolve, 500));

  const sessionId = `mock_cs_${uuidv4().replace(/-/g, '').slice(0, 24)}`;
  const totalCents = input.items.reduce((sum, item) => sum + item.price_cents * item.quantity, 0);

  // Crear sesión mock completa
  const mockSession: MockCheckoutSession = {
    id: sessionId,
    url: input.successUrl.replace('{CHECKOUT_SESSION_ID}', sessionId),
    customer_email: input.customerEmail,
    amount_total: totalCents,
    amount_subtotal: totalCents,
    amount_tax: 0,
    shipping_cost: { amount_total: 0 },
    metadata: input.metadata,
    items: input.items,
    line_items: input.items.map(item => ({
      price_data: {
        unit_amount: item.price_cents,
        currency: 'usd',
        product_data: { name: item.name, images: item.image ? [item.image] : [] },
      },
      quantity: item.quantity,
    })),
  };

  // Guardar en sessionStorage para que CheckoutSuccess pueda leerla
  if (typeof window !== 'undefined') {
    sessionStorage.setItem(`mock_checkout_${sessionId}`, JSON.stringify(mockSession));
    // También guardar el sessionId actual para fallback
    sessionStorage.setItem('stripe_checkout_session_id', sessionId);
  }

  console.log('[MOCK] Checkout session created:', sessionId);
  console.log('[MOCK] Redirect URL:', mockSession.url);

  return {
    sessionId,
    url: mockSession.url,
  };
}

// ============================================
// MOCK: verifyCheckoutSession
// Simula llamada a Edge Function verify-checkout
// ============================================

export async function mockVerifyCheckoutSession(
  sessionId: string
): Promise<MockCheckoutSession | null> {
  await new Promise(resolve => setTimeout(resolve, 300));

  if (typeof window === 'undefined') return null;

  const stored = sessionStorage.getItem(`mock_checkout_${sessionId}`);
  if (!stored) {
    console.warn('[MOCK] Session not found:', sessionId);
    return null;
  }

  const session = JSON.parse(stored) as MockCheckoutSession;
  console.log('[MOCK] Session verified:', sessionId);
  return session;
}

// ============================================
// MOCK: createOrderFromStripe
// Simula ordersApi.createFromStripe
// ============================================

export async function mockCreateOrderFromStripe(session: MockCheckoutSession): Promise<Order> {
  await new Promise(resolve => setTimeout(resolve, 400));

  const now = new Date().toISOString();
  const orderId = `mock_ord_${uuidv4().replace(/-/g, '').slice(0, 16)}`;

  const items: OrderItem[] = session.items.map(item => ({
    product_id: item.product_id,
    name: item.name,
    price_cents: item.price_cents,
    quantity: item.quantity,
    image: item.image || null,
  }));

  const subtotal_cents = session.amount_subtotal;
  const tax_cents = session.amount_tax || 0;
  const shipping_cents = session.shipping_cost?.amount_total || 0;
  const total_cents = session.amount_total;

  const order: Order = {
    id: orderId,
    merchant_id: session.metadata?.merchant_id || 'mock_merchant',
    customer_email: session.customer_email,
    items,
    subtotal_cents,
    tax_cents,
    shipping_cents,
    total_cents,
    // Legacy status (derived)
    status: 'processing',
    // New dual status fields
    payment_status: 'paid',
    fulfillment_status: 'pending',
    // Tracking fields (null for new orders)
    tracking_number: null,
    tracking_carrier: null,
    tracking_url: null,
    // Fulfillment timestamps (null for new orders)
    shipped_at: null,
    delivered_at: null,
    processed_at: now, // Order is processed immediately in mock
    packed_at: null,
    stripe_session_id: session.id,
    created_at: now,
    updated_at: now,
  };

  console.log('[MOCK] Order created:', orderId);
  return order;
}

// ============================================
// MOCK: clearCart (limpiar carrito después de pedido)
// ============================================

export function mockClearCart(): void {
  if (typeof window !== 'undefined') {
    localStorage.removeItem('cart-storage');
    console.log('[MOCK] Cart cleared');
  }
}

// ============================================
// MOCK: getStoredSession (para debug)
// ============================================

export function mockGetStoredSession(sessionId: string): MockCheckoutSession | null {
  if (typeof window === 'undefined') return null;
  const stored = sessionStorage.getItem(`mock_checkout_${sessionId}`);
  return stored ? JSON.parse(stored) : null;
}

// ============================================
// UTIL: Detectar si mock está habilitado
// ============================================

export function isMockCheckoutEnabled(): boolean {
  return import.meta.env.VITE_MOCK_CHECKOUT === 'true';
}
