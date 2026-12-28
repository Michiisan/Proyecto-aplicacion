import { loadStripe, type Stripe } from '@stripe/stripe-js';
import { getStripePublishableKey } from '@/utils/env';
import { getSupabase } from '@/services/supabase';
import {
  mockCreateCheckoutSession,
  mockVerifyCheckoutSession,
  isMockCheckoutEnabled,
} from './mockCheckout';

let stripePromise: Promise<Stripe | null>;

export function getStripe(): Promise<Stripe | null> {
  if (!stripePromise) {
    stripePromise = loadStripe(getStripePublishableKey());
  }
  return stripePromise;
}

export async function redirectToCheckout(sessionId: string, checkoutUrl?: string): Promise<void> {
  // Modern Stripe.js no longer supports redirectToCheckout
  // Redirect directly to the checkout URL with validation
  if (checkoutUrl) {
    try {
      // Allow relative URLs (starting with / but not //) - used in mock mode
      if (checkoutUrl.startsWith('/') && !checkoutUrl.startsWith('//')) {
        window.location.href = checkoutUrl;
        return;
      }

      const url = new URL(checkoutUrl);
      // Allow Stripe checkout domains, localhost, AND current origin for mock mode
      const allowedHosts = ['checkout.stripe.com', 'pay.stripe.com', 'localhost'];
      const isMockMode = isMockCheckoutEnabled();
      const currentOrigin = window.location.origin;
      const isCurrentOrigin = url.origin === currentOrigin;

      if (
        !allowedHosts.includes(url.hostname) &&
        !url.hostname.startsWith('127.0.0.1') &&
        !(isMockMode && isCurrentOrigin)
      ) {
        throw new Error('Invalid checkout URL host');
      }
      // Optionally verify it's a valid checkout session path
      // Stripe Checkout URLs can have paths like /pay/, /session/, /g/pay/, etc.
      // Also allow /checkout/success for mock mode
      if (
        !url.pathname.includes('/pay/') &&
        !url.pathname.includes('/session/') &&
        !url.pathname.includes('/g/pay/') &&
        !url.pathname.startsWith('/checkout/success')
      ) {
        throw new Error('Invalid checkout URL path');
      }
    } catch {
      throw new Error('Invalid checkout URL');
    }
    window.location.href = checkoutUrl;
    return;
  }

  // Fallback: try to construct URL from sessionId (for real Stripe sessions)
  // This would need a real backend to get the actual checkout URL
  const stripe = await getStripe();
  if (!stripe) {
    throw new Error('Failed to load Stripe');
  }
  // @ts-expect-error - redirectToCheckout exists on Stripe instance
  const { error } = await stripe.redirectToCheckout({ sessionId });
  if (error) {
    throw new Error(`Stripe redirect failed: ${error.message}`);
  }
}

export interface CreateCheckoutInput {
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
}

export interface CheckoutSessionResponse {
  sessionId: string;
  url: string;
}

export interface StripeCheckoutSession {
  id: string;
  customer_email: string;
  line_items?: Array<{
    price_data: {
      unit_amount: number;
      currency: string;
      product_data: { name: string; images?: string[] };
    };
    quantity: number;
  }>;
  items?: Array<{
    product_id: string;
    name: string;
    price_cents: number;
    quantity: number;
    image?: string;
  }>;
  amount_total: number;
  amount_subtotal: number;
  amount_tax: number | null;
  shipping_cost: { amount_total: number } | null;
  metadata?: Record<string, string>;
}

export async function createCheckoutSession(
  input: CreateCheckoutInput
): Promise<CheckoutSessionResponse> {
  // MOCK MODE: Simular checkout sin backend
  if (isMockCheckoutEnabled()) {
    console.log('[MOCK] Creating checkout session...');
    return mockCreateCheckoutSession(input);
  }

  // REAL MODE: Usar Supabase Edge Function
  const supabaseClient = getSupabase();

  // Get session if available (guest checkout supported - auth is optional)
  const {
    data: { session },
  } = await supabaseClient.auth.getSession();

  const headers: Record<string, string> = {};
  if (session?.access_token) {
    headers.Authorization = `Bearer ${session.access_token}`;
  }

  const { data, error } = await supabaseClient.functions.invoke('create-checkout', {
    body: input,
    headers,
  });

  if (error) {
    console.error('[Stripe] Edge function error:', error);
    throw new Error(error.message || 'Failed to create checkout session');
  }

  if (!data?.sessionId || !data?.url) {
    throw new Error('Invalid response from checkout service');
  }

  return {
    sessionId: data.sessionId,
    url: data.url,
  };
}

export async function verifyCheckoutSession(
  sessionId: string
): Promise<StripeCheckoutSession | null> {
  // MOCK MODE
  if (isMockCheckoutEnabled()) {
    return mockVerifyCheckoutSession(sessionId);
  }

  // REAL MODE: TODO - Replace with actual Supabase Edge Function call
  // const { data, error } = await supabase.functions.invoke('verify-checkout', { body: { sessionId } })
  // if (error) throw error
  // return data

  // Mock implementation for development
  console.log('[Stripe] Verifying checkout session (mock):', sessionId);
  return null;
}
