# Feature Specification: Dual Payment Methods

**Feature Branch**: `001-dual-payment-methods`

**Created**: 2026-12-03

**Status**: Draft

**Input**: User description: "Dual payment methods: Stripe (EUR/USD) + Mercado Pago (ARS) with QR code. User selects payment method at checkout. Mercado Pago creates preference, returns QR code + payment link. Webhook confirms payment and creates order. Stripe flow unchanged. Both write to same orders table with payment_method field."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Select Payment Method at Checkout (Priority: P1)

Customer views cart and chooses between Stripe (international cards) or Mercado Pago (ARS, local Argentine methods) before paying.

**Why this priority**: Core feature - without payment selection, users can't choose their preferred method.

**Independent Test**: Can be tested by adding items to cart, proceeding to checkout, seeing both payment options, selecting each one, and verifying the correct payment flow initiates.

**Acceptance Scenarios**:

1. **Given** a cart with items, **When** customer goes to checkout, **Then** they see two payment options: "Tarjeta (Stripe)" and "Mercado Pago (ARS)"
2. **Given** customer selects "Tarjeta (Stripe)", **When** they click "Pagar", **Then** they are redirected to Stripe Checkout in EUR
3. **Given** customer selects "Mercado Pago (ARS)", **When** they click "Pagar", **Then** they see a QR code and payment link for Mercado Pago

---

### User Story 2 - Stripe Payment Flow (Priority: P1)

Customer pays with international card via Stripe Checkout (existing flow unchanged).

**Why this priority**: Existing revenue path must continue working.

**Independent Test**: Can be tested by selecting Stripe, completing test payment with 4242 4242 4242 4242, and verifying order appears in admin.

**Acceptance Scenarios**:

1. **Given** customer selects Stripe, **When** they complete payment on Stripe Checkout, **Then** webhook creates order with `payment_method = 'stripe'` and `currency = 'EUR'`
2. **Given** Stripe payment fails, **When** customer returns to cart, **Then** they see error message and can retry

---

### User Story 3 - Mercado Pago Payment Flow with QR (Priority: P1)

Customer pays in ARS via Mercado Pago, sees QR code and payment link, completes payment in Mercado Pago app or web.

**Why this priority**: New local payment method for Argentine market.

**Independent Test**: Can be tested by selecting Mercado Pago, scanning QR with Mercado Pago test app or clicking payment link, completing test payment, and verifying order appears in admin.

**Acceptance Scenarios**:

1. **Given** customer selects Mercado Pago, **When** they click "Pagar", **Then** system creates Mercado Pago preference and returns QR code image + payment URL
2. **Given** QR code is displayed, **When** customer scans with Mercado Pago app, **Then** they can approve payment
3. **Given** payment is approved in Mercado Pago, **When** webhook fires, **Then** order is created with `payment_method = 'mercadopago'` and `currency = 'ARS'`
4. **Given** payment is pending/rejected, **When** webhook fires with status, **Then** order reflects correct status

---

### User Story 4 - Admin Sees Unified Orders (Priority: P2)

Merchant views all orders in one table regardless of payment method, with method and currency shown.

**Why this priority**: Merchant needs single source of truth for all sales.

**Independent Test**: Can be tested by creating orders via both methods and verifying both appear in `/admin/orders` with correct `payment_method` and `currency` columns.

**Acceptance Scenarios**:

1. **Given** orders exist from both Stripe and Mercado Pago, **When** merchant opens `/admin/orders`, **Then** all orders are listed with payment_method and currency visible
2. **Given** merchant filters by payment_method, **When** they select "mercadopago", **Then** only ARS orders show

---

### Edge Cases

- What happens when Mercado Pago webhook arrives before customer returns from payment? Order created via webhook, customer sees success page on return.
- What happens if customer closes browser after seeing QR but before paying? Preference expires (configurable, default 30 min), no order created.
- How does system handle currency mismatch? Cart shows prices in store currency (ARS), Stripe converts EUR→ARS at checkout, Mercado Pago uses ARS natively.
- What if Stripe webhook fails? Retry logic with exponential backoff, manual reconciliation via admin.
- What if Mercado Pago access token expires? System refreshes token automatically using refresh_token.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST allow customer to select payment method (Stripe or Mercado Pago) at checkout
- **FR-002**: System MUST display QR code and payment link when Mercado Pago is selected
- **FR-003**: System MUST create Mercado Pago preference with cart items, prices in ARS, and merchant credentials
- **FR-004**: System MUST handle Mercado Pago webhook notifications (approved, rejected, pending, cancelled)
- **FR-005**: System MUST create order in database when payment is confirmed (both Stripe and Mercado Pago)
- **FR-006**: Orders table MUST include `payment_method` field ('stripe' | 'mercadopago') and `currency` field ('EUR' | 'ARS')
- **FR-007**: System MUST validate cart items exist and have stock before creating payment preference
- **FR-008**: System MUST use Mercado Pago SDK/server-side preference creation (not client-side)
- **FR-009**: System MUST store Mercado Pago `preference_id` and `payment_id` on order for reconciliation
- **FR-010**: Admin orders table MUST display payment_method and currency columns with filter capability
- **FR-011**: Stripe flow MUST remain unchanged (backward compatible)
- **FR-012**: System MUST handle Mercado Pago access token refresh automatically
- **FR-013**: Customer MUST see clear pricing in ARS when Mercado Pago is selected
- **FR-014**: System MUST support Mercado Pago test mode for development (separate credentials)

### Key Entities

- **Payment Preference**: Mercado Pago preference object containing items, payer info, back URLs, notification URL. Created server-side, returns QR code + init_point.
- **Order**: Unified order record with fields: id, merchant_id, customer_email, items, subtotal_cents, tax_cents, shipping_cents, total_cents, currency, status, payment_method, stripe_session_id, mercadopago_preference_id, mercadopago_payment_id, created_at, updated_at.
- **Webhook Event**: Incoming notification from Mercado Pago with payment status, payment_id, preference_id, merchant_order_id.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Customer can complete checkout using either payment method in under 3 minutes
- **SC-002**: 95% of Mercado Pago test payments successfully create orders via webhook within 10 seconds
- **SC-003**: Admin sees all orders (both methods) in single table with correct payment_method and currency
- **SC-004**: Zero regression in existing Stripe checkout flow (all existing tests pass)
- **SC-005**: QR code renders correctly on desktop and mobile viewports
- **SC-006**: System handles 50 concurrent checkout sessions without errors

## Assumptions

- Store base currency is ARS (Argentine Peso); Stripe prices converted at checkout using fixed rate or Stripe's conversion
- Merchant has both Stripe account (international) and Mercado Pago account (Argentina)
- Mercado Pago credentials (client_id, client_secret, access_token, refresh_token) stored in Supabase Edge Function secrets
- Mercado Pago webhook URL configured in Mercado Pago developer dashboard pointing to Supabase Edge Function
- Existing orders table schema can be extended with payment_method, currency, mercadopago_* fields via migration
- Stripe continues to operate in EUR for international customers
- Cart persists in localStorage (Zustand) - no server-side cart
- Test mode uses Mercado Pago sandbox credentials