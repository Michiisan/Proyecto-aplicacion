import type { FulfillmentStatus, PaymentStatus } from '@/types/order';

/**
 * Valid fulfillment status transitions
 * Only allowed when payment_status = 'paid'
 */
const FULFILLMENT_TRANSITIONS: Record<FulfillmentStatus, FulfillmentStatus[]> = {
  pending: ['processing', 'cancelled'],
  processing: ['packed', 'cancelled'],
  packed: ['shipped', 'cancelled'],
  shipped: ['delivered', 'cancelled'],
  delivered: ['cancelled'], // Can cancel for return/refund after delivery
  cancelled: [], // Terminal state
};

/**
 * Valid payment status transitions (webhook only)
 */
const PAYMENT_TRANSITIONS: Record<PaymentStatus, PaymentStatus[]> = {
  pending: ['paid', 'failed'],
  paid: ['partially_refunded', 'refunded'],
  partially_refunded: ['refunded'],
  refunded: [], // Terminal state
  failed: [], // Terminal state
};

/**
 * Check if fulfillment transition is valid
 */
export function isValidFulfillmentTransition(
  currentStatus: FulfillmentStatus,
  newStatus: FulfillmentStatus
): boolean {
  const allowed = FULFILLMENT_TRANSITIONS[currentStatus] || [];
  return allowed.includes(newStatus);
}

/**
 * Check if payment transition is valid
 */
export function isValidPaymentTransition(
  currentStatus: PaymentStatus,
  newStatus: PaymentStatus
): boolean {
  const allowed = PAYMENT_TRANSITIONS[currentStatus] || [];
  return allowed.includes(newStatus);
}

/**
 * Get valid next fulfillment statuses for current status
 */
export function getValidNextFulfillmentStatuses(
  currentStatus: FulfillmentStatus
): FulfillmentStatus[] {
  return FULFILLMENT_TRANSITIONS[currentStatus] || [];
}

/**
 * Check if fulfillment actions should be enabled based on payment status
 */
export function canFulfill(paymentStatus: PaymentStatus): boolean {
  return paymentStatus === 'paid';
}

/**
 * Get fulfillment status label for display
 */
export const FULFILLMENT_STATUS_LABELS: Record<FulfillmentStatus, string> = {
  pending: 'Pendiente',
  processing: 'Procesando',
  packed: 'Empaquetado',
  shipped: 'Enviado',
  delivered: 'Entregado',
  cancelled: 'Cancelado',
};

/**
 * Get payment status label for display
 */
export const PAYMENT_STATUS_LABELS: Record<PaymentStatus, string> = {
  pending: 'Pendiente',
  paid: 'Pagado',
  partially_refunded: 'Reembolso parcial',
  refunded: 'Reembolsado',
  failed: 'Fallido',
};

/**
 * Get badge variant for fulfillment status
 */
export const FULFILLMENT_STATUS_VARIANTS: Record<
  FulfillmentStatus,
  'default' | 'info' | 'warning' | 'success' | 'danger'
> = {
  pending: 'default',
  processing: 'info',
  packed: 'info',
  shipped: 'warning',
  delivered: 'success',
  cancelled: 'danger',
};

/**
 * Get badge variant for payment status
 */
export const PAYMENT_STATUS_VARIANTS: Record<
  PaymentStatus,
  'default' | 'info' | 'warning' | 'success' | 'danger'
> = {
  pending: 'warning',
  paid: 'success',
  partially_refunded: 'info',
  refunded: 'danger',
  failed: 'danger',
};

/**
 * Derive legacy status from payment_status + fulfillment_status
 * For backward compatibility
 */
export function deriveLegacyStatus(
  paymentStatus: PaymentStatus,
  fulfillmentStatus: FulfillmentStatus
): 'pending' | 'paid' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded' {
  if (paymentStatus !== 'paid') {
    // Map payment statuses to legacy
    const map: Record<
      PaymentStatus,
      'pending' | 'paid' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded'
    > = {
      pending: 'pending',
      paid: 'processing', // Should not happen if payment_status=paid
      partially_refunded: 'refunded',
      refunded: 'refunded',
      failed: 'pending', // Treat failed as pending for legacy
    };
    return map[paymentStatus];
  }
  // Payment confirmed - map fulfillment to legacy
  const map: Record<
    FulfillmentStatus,
    'pending' | 'paid' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded'
  > = {
    pending: 'processing',
    processing: 'processing',
    packed: 'processing',
    shipped: 'shipped',
    delivered: 'delivered',
    cancelled: 'cancelled',
  };
  return map[fulfillmentStatus] || 'processing';
}

/**
 * Check if order is in a terminal state (no further actions possible)
 */
export function isTerminalFulfillmentStatus(status: FulfillmentStatus): boolean {
  return status === 'delivered' || status === 'cancelled';
}

/**
 * Check if order can be cancelled based on current status
 */
export function canCancelOrder(
  paymentStatus: PaymentStatus,
  fulfillmentStatus: FulfillmentStatus
): boolean {
  // Can cancel if not yet shipped, or if delivered (for return)
  if (fulfillmentStatus === 'shipped' || fulfillmentStatus === 'delivered') {
    return paymentStatus === 'paid'; // Can initiate return/refund
  }
  return fulfillmentStatus !== 'cancelled';
}
