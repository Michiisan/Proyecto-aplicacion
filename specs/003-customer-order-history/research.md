# Research: Customer Order History + Admin Order Fulfillment

**Feature**: specs/003-customer-order-history  
**Date**: 2026-12-05

## Research Topics

### 1. Tracking Carrier URL Templates (Spain/International)

**Decision**: Use manual carrier selection with template-based tracking URLs for v1.

**Rationale**: Spec clarification states: "Manual input: comerciante elige carrier de lista (Correos, MRW, Seur, DHL, UPS, Otro) e ingresa tracking number. URL se construye con template o se ingresa manual si 'Otro'."

**Carrier Templates**:
| Carrier | Tracking URL Template |
|---------|----------------------|
| Correos (España) | `https://www.correos.es/ssi/seguimiento/envio/{tracking}` |
| MRW | `https://www.mrw.es/rastreo-envio/{tracking}` |
| Seur | `https://www.seur.com/es/seguimiento-envio/{tracking}` |
| DHL | `https://www.dhl.com/es-es/home/tracking/tracking-express.html?submit=1&tracking-id={tracking}` |
| UPS | `https://www.ups.com/track?loc=es_ES&tracknum={tracking}` |
| Otro | Manual URL input |

**Alternatives Considered**: 
- Full carrier API integration (Shippo, EasyPost) - too complex for v1, adds cost
- Single carrier only - limits merchant flexibility

---

### 2. Dual Status Fields Pattern (payment_status + fulfillment_status)

**Decision**: Keep both legacy `status` field AND new dual fields. Derive `status` from payment_status + fulfillment_status for backward compatibility.

**Rationale**: Spec clarification: "Mantenemos ambos para compatibilidad. `status` se deriva de payment_status + fulfillment_status: si payment_status != paid → status = payment_status; si payment_status = paid → status = fulfillment_status."

**Mapping Logic**:
```typescript
function deriveLegacyStatus(order: Order): Order['status'] {
  if (order.payment_status !== 'paid') {
    return order.payment_status; // pending, failed, refunded, etc.
  }
  // Payment confirmed - show fulfillment status
  return order.fulfillment_status; // pending, processing, packed, shipped, delivered, cancelled
}
```

**Database Migration**: Add new columns with defaults, keep legacy `status` for existing code. Backfill existing orders.

**Alternatives Considered**:
- Replace `status` entirely - breaks existing admin UI, webhook logic, tests
- Single unified enum - loses clarity of payment vs fulfillment separation

---

### 3. Stripe Webhook: checkout.session.completed Handling

**Decision**: Update existing `stripe-webhook` Edge Function to:
1. Verify webhook signature
2. On `checkout.session.completed`: create order with `payment_status='paid'`, `fulfillment_status='pending'`
3. On `checkout.session.expired` / `payment_intent.payment_failed`: set `payment_status='failed'`
4. On `charge.refunded`: set `payment_status='refunded'`

**Current State**: Existing webhook creates order but may not set payment_status correctly. Need to review and update.

**Key Code Location**: `supabase/functions/stripe-webhook/index.ts`

**Rationale**: Spec FR-017/FR-018 require webhook to be source of truth for payment confirmation. Order must be created with correct initial statuses.

**Alternatives Considered**:
- Rely on client-side `createFromStripe` fallback only - unreliable, race conditions
- Separate webhook per event type - overcomplicates

---

### 4. Supabase RLS Policies for Customer Order Isolation

**Decision**: Ensure RLS policy on `orders` table enforces `customer_email = auth.email()` for SELECT.

**Current Policy Check**: Need to verify existing RLS policies. Likely already exists for admin access (merchant_id = auth.uid()).

**Required Policies**:
```sql
-- Customer can only see their own orders
CREATE POLICY "Customer orders select" ON orders
  FOR SELECT USING (customer_email = auth.email());

-- Admin (merchant) can see all orders for their merchant_id
CREATE POLICY "Merchant orders select" ON orders
  FOR SELECT USING (merchant_id = auth.uid());

-- Service role (webhook) bypasses RLS for insert/update
```

**Rationale**: Spec FR-006 and SC-006 require customer order history to show only their orders.

---

### 5. Fulfillment Workflow State Machine

**Decision**: Implement strict state transitions in backend (database function or Edge Function) and reflect in UI.

**Valid Transitions**:
```
pending → processing → packed → shipped → delivered
                ↓              ↓           ↓
              cancelled     cancelled   (terminal)
                                    ↓
                                 refunded (via payment)
```

**Backend Enforcement**: Create Supabase database function `update_fulfillment_status(order_id, new_status, tracking_info?)` that validates transitions and updates timestamps.

**Frontend**: Disable invalid transition buttons in OrdersTable and OrderDetailsDialog.

**Rationale**: Spec FR-012 requires workflow: pending → processing → packed → shipped → delivered. FR-013 requires carrier + tracking for shipped transition.

---

### 6. Order Details: Customer vs Admin Views

**Decision**: Create shared `OrderDetailsDialog` component with props to customize for customer vs admin view.

**Customer View** (`/orders` → click order):
- Items (image, name, price, quantity)
- Pricing breakdown (subtotal, tax, shipping, total)
- Payment status badge
- Fulfillment status badge
- Shipping address
- Tracking info (if shipped/delivered): carrier, tracking number, clickable link
- Delivered date + "Valorar productos" CTA (if delivered)
- Cancel/refund reason (if cancelled/refunded)

**Admin View** (`/admin/orders` → click order):
- All customer fields PLUS:
- Customer email
- Fulfillment timeline (processed_at, packed_at, shipped_at, delivered_at)
- Fulfillment action buttons (based on current fulfillment_status + payment_status)
- Tracking input modal (when marking shipped)

**Rationale**: DRY principle - shared component with role-based rendering. Spec FR-003 (customer) and FR-010/FR-015 (admin).

---

### 7. Playwright E2E Test Patterns for Order History

**Decision**: Add new test file `tests/e2e/order-history.spec.ts` covering:
1. Customer login → /orders → empty state → add order via checkout → see order in history
2. Customer click order → see details with tracking
3. Admin login → /admin/orders → see dual badges → fulfillment workflow
4. Admin mark shipped with tracking → customer sees tracking

**Patterns from Existing Tests**:
- Use `page.locator('button:has-text("...")')` for buttons
- Mock Supabase in E2E where needed, or use test database
- Stripe test mode: `page.waitForURL(/.*checkout\/success.*/)`
- Auth via test users (customer@test.com, admin@test.com)

**Rationale**: Spec SC-007 requires build + test + lint + deploy pipeline passes. E2E tests validate critical flows.

---

### 8. TypeScript Types for Extended Order

**Decision**: Update `src/types/order.ts` with new fields.

```typescript
export type PaymentStatus = 'pending' | 'paid' | 'partially_refunded' | 'refunded' | 'failed';
export type FulfillmentStatus = 'pending' | 'processing' | 'packed' | 'shipped' | 'delivered' | 'cancelled';

export interface Order {
  // Existing fields...
  id: string;
  merchant_id: string;
  customer_email: string;
  items: OrderItem[];
  subtotal_cents: number;
  tax_cents: number;
  shipping_cents: number;
  total_cents: number;
  status: OrderStatus; // Legacy - derived
  stripe_session_id: string;
  created_at: string;
  updated_at: string;
  
  // New fields (FR-007, FR-008, FR-009)
  payment_status: PaymentStatus;
  fulfillment_status: FulfillmentStatus;
  tracking_number: string | null;
  tracking_carrier: string | null;
  tracking_url: string | null;
  shipped_at: string | null;
  delivered_at: string | null;
  processed_at: string | null;
  packed_at: string | null;
}
```

**Rationale**: Spec Key Entities section defines all new fields. Need strict typing for frontend/backend consistency.

---

### 9. Database Migration for New Order Fields

**Decision**: Create Supabase migration to add columns to `orders` table.

```sql
-- Migration: add_fulfillment_fields_to_orders
ALTER TABLE orders ADD COLUMN IF NOT EXISTS payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending','paid','partially_refunded','refunded','failed'));
ALTER TABLE orders ADD COLUMN IF NOT EXISTS fulfillment_status TEXT DEFAULT 'pending' CHECK (fulfillment_status IN ('pending','processing','packed','shipped','delivered','cancelled'));
ALTER TABLE orders ADD COLUMN IF NOT EXISTS tracking_number TEXT;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS tracking_carrier TEXT;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS tracking_url TEXT;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS shipped_at TIMESTAMPTZ;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS delivered_at TIMESTAMPTZ;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS processed_at TIMESTAMPTZ;
ALTER TABLE orders ADD COLUMN IF NOT EXISTS packed_at TIMESTAMPTZ;

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_orders_customer_email ON orders(customer_email);
CREATE INDEX IF NOT EXISTS idx_orders_merchant_id ON orders(merchant_id);
CREATE INDEX IF NOT EXISTS idx_orders_payment_status ON orders(payment_status);
CREATE INDEX IF NOT EXISTS idx_orders_fulfillment_status ON orders(fulfillment_status);
```

**Rationale**: New fields required by spec. Defaults ensure backward compatibility. Indexes optimize admin/customer queries.

---

## Summary of Decisions

| Topic | Decision | Impact |
|-------|----------|--------|
| Carrier tracking | Manual selection + templates | Simple v1, merchant flexibility |
| Dual status | Keep legacy + derive | Backward compatible, clear separation |
| Stripe webhook | Update to set payment_status | Source of truth for payment |
| RLS | customer_email = auth.email() | Customer isolation enforced |
| Fulfillment workflow | Strict state machine | Prevents invalid transitions |
| Order details | Shared component, role-based | DRY, consistent UI |
| E2E tests | New test file for order history | Validates critical flows |
| Types | Extended Order interface | Type safety across stack |
| Migration | Add columns with defaults + indexes | Safe, performant |

---

## Open Questions (Resolved in Spec Clarifications)

All [NEEDS CLARIFICATION] markers from spec have been resolved:
1. ✅ Dual status fields kept alongside legacy status
2. ✅ Customer order history at `/orders`
3. ✅ Manual carrier selection with template URLs