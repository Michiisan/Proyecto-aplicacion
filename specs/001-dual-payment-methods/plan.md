# Implementation Plan: Dual Payment Methods

**Branch**: `001-dual-payment-methods` | **Date**: 2026-12-03 | **Spec**: [specs/001-dual-payment-methods/spec.md](specs/001-dual-payment-methods/spec.md)

**Input**: Feature specification from `/specs/001-dual-payment-methods/spec.md`

## Summary

Add Mercado Pago as a second payment method alongside existing Stripe integration. Customers choose at checkout: Stripe (EUR, international cards) or Mercado Pago (ARS, local Argentine methods with QR code). Both flows create unified orders in the same database table with `payment_method` and `currency` fields. Stripe flow remains unchanged. Mercado Pago requires new Edge Function for preference creation, webhook handler, and database migration for new order fields.

## Technical Context

**Language/Version**: TypeScript 5.x, React 18, Deno (Edge Functions)

**Primary Dependencies**: 
- `@mercadopago/sdk-node` or `mercadopago` npm package (server-side)
- `@supabase/supabase-js` (existing)
- `stripe` (existing)
- Zustand (cart state)
- TanStack Query (server state)
- TanStack Table (admin tables)

**Storage**: Supabase PostgreSQL (existing), localStorage (cart)

**Testing**: Vitest + React Testing Library (unit/integration), Playwright (E2E)

**Target Platform**: Vercel (frontend), Supabase (backend/Edge Functions)

**Project Type**: Web application (frontend + backend Edge Functions)

**Performance Goals**: Checkout initiation < 2s, webhook processing < 1s, QR render < 500ms

**Constraints**: 
- Mercado Pago credentials in Supabase secrets (not repo)
- Webhook URL must be publicly accessible (Supabase Edge Function)
- ARS prices stored in cents (integer) like EUR
- Test mode uses sandbox credentials

**Scale/Scope**: Single merchant initially, ~50 concurrent checkouts, 2 payment methods

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| TDD always | ✅ | Tests first for new MP functions |
| Spec Kit flow | ✅ | Spec → Plan → Tasks → Implement |
| MCP-first (tavily) | ✅ | Will research MP SDK patterns |
| Zero secrets | ✅ | MP credentials in Supabase secrets |
| Atomic commits | ✅ | One logical change per commit |
| Verification before done | ✅ | Tests + lint + build = pass |
| Persistent memory | ✅ | Decisions logged to .claude/memory |
| Telemetry | ✅ | Hooks capture metrics |
| Portfolio-ready | ✅ | Dual payment = real skill demo |

## Project Structure

### Documentation (this feature)

```text
specs/001-dual-payment-methods/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
└── tasks.md             # Phase 2 output (/speckit-tasks)
```

### Source Code (repository root)

```text
# Web application (frontend + backend Edge Functions)
src/
├── components/
│   ├── checkout/
│   │   ├── PaymentMethodSelector.tsx    # NEW: Radio buttons Stripe vs MP
│   │   ├── MercadoPagoQR.tsx            # NEW: QR code display component
│   │   └── CheckoutFlow.tsx             # MODIFIED: Handle both flows
│   ├── admin/
│   │   └── OrdersTable.tsx              # MODIFIED: Add payment_method, currency columns
│   └── ui/
│       └── QRCode.tsx                   # NEW: Reusable QR component
├── hooks/
│   ├── useMercadoPago.ts                # NEW: MP preference creation hook
│   └── useCheckout.ts                   # MODIFIED: Unified checkout logic
├── services/
│   ├── stripe.ts                        # EXISTING: Unchanged
│   ├── mercadopago.ts                   # NEW: MP API client + preference creation
│   └── api/
│       └── orders.ts                    # MODIFIED: Add payment_method, currency types
├── stores/
│   └── cartStore.ts                     # MODIFIED: Add paymentMethod selection
├── types/
│   ├── order.ts                         # MODIFIED: Add payment_method, currency, mp fields
│   └── mercadopago.ts                   # NEW: MP types (Preference, Payment, Webhook)
└── utils/
    └── currency.ts                      # NEW: ARS formatting, conversion helpers

supabase/
├── functions/
│   ├── create-checkout/                 # EXISTING: Stripe only (unchanged)
│   ├── create-mercadopago-preference/   # NEW: Create MP preference, return QR + init_point
│   ├── mercadopago-webhook/             # NEW: Handle MP notifications, create order
│   └── stripe-webhook/                  # EXISTING: Unchanged
└── migrations/
    └── 20261203000000_add_payment_method_fields.sql  # NEW: Add columns to orders

tests/
├── unit/
│   ├── mercadopago.test.ts              # NEW: MP service tests
│   └── currency.test.ts                 # NEW: ARS formatting tests
├── integration/
│   └── checkout-dual-flow.test.tsx      # NEW: Both payment flows
└── e2e/
    └── mercadopago-checkout.spec.ts     # NEW: Playwright E2E MP flow
```

**Structure Decision**: Web application structure (Option 2). Frontend in `src/`, backend Edge Functions in `supabase/functions/`, migrations in `supabase/migrations/`. New Mercado Pago files follow existing patterns.

## Complexity Tracking

> No constitution violations - all new code follows existing patterns.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |

---

## Phase 0: Research (research.md)

### Research Tasks

1. **Mercado Pago Node SDK v2+ usage patterns** - How to create preference server-side, handle webhooks, refresh tokens
2. **QR code generation in React** - Best library (qrcode.react vs manual SVG), accessibility
3. **Currency handling ARS** - Formatting (Intl.NumberFormat), cent conversion, no decimals in ARS
4. **Supabase Edge Function patterns for MP** - CORS, secrets access, error handling
5. **Webhook signature verification** - MP webhook security (x-signature header)
6. **Dual payment UX patterns** - Radio selector, loading states, error handling per method

### Research Output Format

Each finding in `research.md`:
```markdown
## Decision: [what was chosen]
## Rationale: [why chosen]
## Alternatives considered: [what else evaluated]
```

---

## Phase 1: Design & Contracts

### data-model.md

Entities from spec:
- **Order** (extended): payment_method, currency, mercadopago_preference_id, mercadopago_payment_id
- **MercadoPagoPreference**: items, payer, back_urls, notification_url, auto_return
- **MercadoPagoPayment**: id, status, payment_method_id, transaction_amount, currency_id
- **MercadoPagoWebhook**: action, data.id, type, date_created

### contracts/

- `mercadopago-preference-request.json` - POST body for create-preference Edge Function
- `mercadopago-preference-response.json` - Response with qr_code, init_point, preference_id
- `mercadopago-webhook-payload.json` - Incoming webhook structure
- `order-create-input.json` - Unified order creation (both methods)

### quickstart.md

Runnable validation:
1. Start dev server: `npm run dev`
2. Configure MP sandbox credentials in Supabase secrets
3. Add items to cart → Checkout → Select Mercado Pago
4. Scan QR with MP test app → Approve payment
5. Verify order in `/admin/orders` with payment_method=mercadopago, currency=ARS
6. Repeat for Stripe → verify payment_method=stripe, currency=EUR