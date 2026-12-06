# Quickstart: Customer Order History + Admin Order Fulfillment

**Feature**: specs/003-customer-order-history  
**Date**: 2026-12-05

## Prerequisites

- Node.js 22+ (Vercel default)
- pnpm 9+
- Supabase CLI (for local development)
- Stripe CLI (for webhook testing)
- Vercel CLI (for deployment)

```bash
# Install dependencies
pnpm install

# Start Supabase local (optional, for offline dev)
supabase start

# Start Stripe CLI webhook forwarding (separate terminal)
stripe listen --forward-to localhost:54321/functions/v1/stripe-webhook

# Start dev server
pnpm run dev
```

## Validation Scenarios

### Scenario 1: Customer Order History - Empty State

**Prerequisites**: Customer user exists (customer@test.com / password123)

**Steps**:
1. Login as customer
2. Navigate to `/orders`
3. Verify empty state shows "No tienes órdenes aún" with "Explorar productos" button
4. Click CTA → redirects to `/` (catalog)

**Expected**: Empty state visible, CTA works

---

### Scenario 2: Customer Order History - With Orders

**Prerequisites**: Customer has at least one completed order

**Steps**:
1. Login as customer
2. Navigate to `/orders`
3. Verify paginated list shows orders (most recent first) with:
   - Order ID (short)
   - Date
   - Total
   - Payment status badge
   - Fulfillment status badge
   - Item count
4. Click "Ver detalles" on first order
5. Verify drawer/modal shows:
   - Items (image, name, price, quantity)
   - Pricing breakdown (subtotal, tax, shipping, total)
   - Payment status
   - Fulfillment status
   - Shipping address
   - Tracking info (if shipped/delivered): carrier, number, clickable link
   - Delivered date + "Valorar productos" (if delivered)

**Expected**: All order data displayed correctly

---

### Scenario 3: Customer Sees Tracking After Admin Ships

**Prerequisites**: Admin has marked order as shipped with tracking

**Steps**:
1. Login as customer
2. Navigate to `/orders`
3. Click order with fulfillment_status = "shipped"
4. Verify tracking number displayed as clickable link
5. Click tracking link → opens carrier URL in new tab

**Expected**: Tracking visible and link works (SC-002: within 5s)

---

### Scenario 4: Admin Orders List - Dual Status Badges

**Prerequisites**: Merchant user exists (admin@test.com / password123), orders with various statuses exist

**Steps**:
1. Login as merchant
2. Navigate to `/admin/orders`
3. Verify table shows columns: ID, Cliente, Total, **Estado de pago**, **Estado de fulfillment**, Fecha, Acciones
4. Verify badges:
   - Payment: "Pagado" (green), "Pendiente" (yellow), "Reembolsado" (red), "Fallido" (default)
   - Fulfillment: "Procesando" (info), "Empaquetado" (info), "Enviado" (warning), "Entregado" (success), "Cancelado" (danger)

**Expected**: Dual badges visible and correct per order

---

### Scenario 5: Admin Fulfillment Workflow - Happy Path

**Prerequisites**: Order with payment_status = "paid", fulfillment_status = "pending"

**Steps**:
1. Login as merchant → `/admin/orders`
2. Find paid order with fulfillment "pending"
3. Click "Ver detalles" → verify "Iniciar procesado" button enabled
4. Click "Iniciar procesado" → fulfillment_status becomes "processing", "Marcar empaquetado" appears
5. Click "Marcar empaquetado" → fulfillment_status becomes "packed", "Enviar" appears
6. Click "Enviar" → modal opens for carrier + tracking number
7. Select "Correos", enter tracking "CD123456789ES" → save
8. Verify fulfillment_status = "shipped", tracking fields populated, "Marcar entregado" appears
9. Click "Marcar entregado" → fulfillment_status = "delivered", delivered_at set

**Expected**: Full workflow completes in <2 minutes (SC-003)

---

### Scenario 6: Admin Fulfillment Blocked for Unpaid Orders

**Prerequisites**: Order with payment_status = "pending" or "refunded"

**Steps**:
1. Login as merchant → `/admin/orders`
2. Find order with payment_status = "pending"
3. Verify fulfillment action buttons disabled/grayed out
4. Find order with payment_status = "refunded"
5. Verify fulfillment actions blocked, badge shows "Reembolsado"

**Expected**: No fulfillment actions for unpaid/refunded orders (SC-005)

---

### Scenario 7: Stripe Webhook Creates Order with Correct Statuses

**Prerequisites**: Stripe CLI forwarding webhook to local Supabase

**Steps**:
1. Start Stripe CLI: `stripe listen --forward-to localhost:54321/functions/v1/stripe-webhook`
2. Complete test checkout on frontend
3. Wait for webhook to process
4. Check Supabase orders table:
   - New row created
   - payment_status = "paid"
   - fulfillment_status = "pending"
   - legacy status = "processing" (derived)

**Expected**: Order created with correct initial statuses within 10s (SC-004)

---

### Scenario 8: RLS - Customer Sees Only Their Orders

**Prerequisites**: Two customer accounts with orders each

**Steps**:
1. Login as customer A → `/orders` → verify only A's orders
2. Login as customer B → `/orders` → verify only B's orders
3. Attempt direct API call to another customer's order ID → 404/denied

**Expected**: Strict isolation enforced (SC-006)

---

### Scenario 9: Performance - Order History Load Time

**Prerequisites**: Customer with 20+ orders

**Steps**:
1. Login as customer
2. Navigate to `/orders`
3. Measure time to interactive (devtools Network tab)

**Expected**: <2 seconds on 3G throttling (SC-001)

---

### Scenario 10: Full E2E - Customer Purchase → Admin Fulfillment → Customer Tracking

**Prerequisites**: Full stack running (frontend + Supabase + Stripe test mode)

**Steps**:
1. Customer: browse catalog, add to cart, checkout (Stripe test card 4242 4242 4242 4242)
2. Customer: redirected to `/checkout/success` → verify success page
3. Admin: login → `/admin/orders` → verify new order with payment_status="paid", fulfillment_status="pending"
4. Admin: complete fulfillment workflow (Scenario 5)
5. Customer: refresh `/orders` → click order → verify tracking visible
6. Customer: click tracking link → opens Correos tracking page

**Expected**: End-to-end cycle works (SC-003, SC-007)

---

## Test Commands

```bash
# Run all tests
pnpm run test:run

# Run unit tests only
pnpm run test:run -- --project=unit

# Run E2E tests
pnpm run test:e2e

# Run specific E2E test file
pnpm run test:e2e -- tests/e2e/order-history.spec.ts

# Lint
pnpm run lint

# Format check
pnpm run format:check

# Build
pnpm run build

# Type check
pnpm run typecheck
```

## Verification Checklist (Pre-Deploy)

- [ ] All unit tests pass (`pnpm run test:run`)
- [ ] All E2E tests pass (`pnpm run test:e2e`)
- [ ] Lint passes (`pnpm run lint` → 0 errors, 0 warnings)
- [ ] Format check passes (`pnpm run format:check`)
- [ ] Build succeeds (`pnpm run build`)
- [ ] TypeScript compiles (`pnpm run typecheck`)
- [ ] Manual validation: Scenarios 1-10 above
- [ ] Deploy preview works on Vercel

## Deployment

```bash
# Deploy to Vercel preview
vercel

# Deploy to production (after verification)
vercel --prod
```

## Related Artifacts

- **Spec**: `specs/003-customer-order-history/spec.md`
- **Plan**: `specs/003-customer-order-history/plan.md`
- **Research**: `specs/003-customer-order-history/research.md`
- **Data Model**: `specs/003-customer-order-history/data-model.md`
- **Tasks**: `specs/003-customer-order-history/tasks.md` (generated by `/speckit-tasks`)