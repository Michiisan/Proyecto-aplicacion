import { getSupabase } from '@/services/supabase';
import { v4 as uuidv4 } from 'uuid';

type AnalyticsEventType =
  | 'page_view'
  | 'product_view'
  | 'add_to_cart'
  | 'remove_from_cart'
  | 'checkout_start'
  | 'checkout_complete'
  | 'purchase';

interface AnalyticsEvent {
  event_type: AnalyticsEventType;
  session_id: string;
  user_id?: string;
  properties?: Record<string, unknown>;
}

// Get or create session ID (stored in sessionStorage for session-level tracking)
function getSessionId(): string {
  let sessionId = sessionStorage.getItem('analytics_session_id');
  if (!sessionId) {
    sessionId = uuidv4();
    sessionStorage.setItem('analytics_session_id', sessionId);
  }
  return sessionId;
}

// Get current user ID if authenticated
async function getCurrentUserId(): Promise<string | undefined> {
  const {
    data: { user },
  } = await getSupabase().auth.getUser();
  return user?.id;
}

/**
 * Track an analytics event
 * Fire-and-forget: doesn't await to avoid blocking UI
 */
export async function trackEvent(
  eventType: AnalyticsEventType,
  properties?: Record<string, unknown>
): Promise<void> {
  try {
    const sessionId = getSessionId();
    const userId = await getCurrentUserId();

    const event: AnalyticsEvent = {
      event_type: eventType,
      session_id: sessionId,
      user_id: userId,
      properties,
    };

    // Fire and forget - don't await to avoid blocking user interactions
    getSupabase()
      .from('analytics_events')
      .insert(event)
      .then(({ error }) => {
        if (error) {
          console.warn('Analytics event failed:', error.message);
        }
      });
  } catch (error) {
    // Silently fail - analytics should never break the app
    console.warn('Analytics tracking error:', error);
  }
}

/**
 * Track page view (call on route change)
 */
export function trackPageView(path: string): void {
  trackEvent('page_view', { path });
}

/**
 * Track product view
 */
export function trackProductView(productId: string, productName: string, priceCents: number): void {
  trackEvent('product_view', {
    product_id: productId,
    product_name: productName,
    price_cents: priceCents,
  });
}

/**
 * Track add to cart
 */
export function trackAddToCart(
  productId: string,
  productName: string,
  priceCents: number,
  quantity: number
): void {
  trackEvent('add_to_cart', {
    product_id: productId,
    product_name: productName,
    price_cents: priceCents,
    quantity,
  });
}

/**
 * Track remove from cart
 */
export function trackRemoveFromCart(productId: string, quantity: number): void {
  trackEvent('remove_from_cart', { product_id: productId, quantity });
}

/**
 * Track checkout start
 */
export function trackCheckoutStart(cartValueCents: number, itemCount: number): void {
  trackEvent('checkout_start', { cart_value_cents: cartValueCents, item_count: itemCount });
}

/**
 * Track checkout complete (before payment)
 */
export function trackCheckoutComplete(cartValueCents: number, itemCount: number): void {
  trackEvent('checkout_complete', { cart_value_cents: cartValueCents, item_count: itemCount });
}

/**
 * Track successful purchase
 */
export function trackPurchase(
  orderId: string,
  totalCents: number,
  itemCount: number,
  items: Array<{ product_id: string; name: string; price_cents: number; quantity: number }>
): void {
  trackEvent('purchase', {
    order_id: orderId,
    total_cents: totalCents,
    item_count: itemCount,
    items: items.map(i => ({
      product_id: i.product_id,
      name: i.name,
      price_cents: i.price_cents,
      quantity: i.quantity,
    })),
  });
}
