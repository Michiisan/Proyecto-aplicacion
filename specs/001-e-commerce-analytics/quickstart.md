# Quickstart: E-commerce Analytics Dashboard

**Feature**: 001-e-commerce-analytics
**Date**: 2026-11-30
**Purpose**: Runnable validation scenarios proving feature works end-to-end

---

## Prerequisites

- Node.js 22.x (LTS)
- pnpm 12.x
- Supabase project (free tier)
- Stripe account (test mode)
- Vercel account (optional, for deploy)
- Custom domain (optional, for portfolio)

---

## Setup

```bash
# 1. Clone and install
git clone <repo>
cd ecommerce-analytics-dashboard
pnpm install

# 2. Configure environment
cp .env.example .env.local
# Edit .env.local with your keys:
# VITE_SUPABASE_URL=...
# VITE_SUPABASE_ANON_KEY=...
# VITE_STRIPE_PUBLISHABLE_KEY=...

# 3. Supabase setup
# Run SQL from data-model.md in Supabase SQL Editor
# Enable Auth: Email provider, email confirmation
# Create Storage bucket: product-images (public)

# 4. Stripe setup
# Get test keys from Dashboard → Developers → API keys
# Create webhook endpoint: /functions/v1/stripe-webhook
# Events: checkout.session.completed

# 5. Run dev server
pnpm run dev
# Open http://localhost:3000
```

---

## Validation Scenarios

### Scenario 1: Catalog Flow (P1)
**User Story**: Catálogo y compra como cliente

**Steps**:
1. Open `http://localhost:3000`
2. Verify: Hero section + "Productos Destacados" grid (4 products)
3. Test filters:
   - Select category → grid updates
   - Price range slider → grid updates
   - Search input → grid updates
4. Click "Añadir" on any product
5. Verify: Cart drawer opens, shows item, quantity=1, correct total
6. Modify quantity → total updates
7. Remove item → cart empty
8. Close/reopen browser → cart persists (localStorage)

**Expected**: All interactions smooth, no console errors, cart survives reload.

---

### Scenario 2: Checkout Flow (P1)
**User Story**: Catálogo y compra como cliente

**Steps**:
1. Add 2+ items to cart
2. Open cart drawer → click "Finalizar compra"
3. Redirect to Stripe Checkout (test mode)
4. Fill test card: `4242 4242 4242 4242`, any future date, any CVC, any postal
5. Submit payment
6. Redirect to `/checkout/success?session_id=...`
7. Verify: Success message + order details
8. Check Supabase: `orders` table has new record with status='paid'

**Expected**: Payment succeeds, order created, email sent (if configured).

---

### Scenario 3: Admin CRUD (P1)
**User Story**: Gestión de productos como comerciante

**Steps**:
1. Register new user at `/register`
2. Check email → click verification link
3. Login at `/login`
4. In Supabase Dashboard → Authentication → Users → Edit user → Set `user_metadata: { "role": "merchant" }`
5. Refresh app → navigate to `/admin`
6. Verify: Admin layout with sidebar (Productos, Órdenes)
6. Go to `/admin/products` → Click "Nuevo producto"
7. Fill form: name, price, stock, category, image URL
8. Submit → verify appears in table
9. Edit product → change price → save → verify public catalog updates
10. Delete product → verify soft delete (archived=true), hidden from catalog

**Expected**: Full CRUD works, RLS enforces merchant-only access.

---

### Scenario 4: Dashboard Metrics (P1)
**User Story**: Dashboard de métricas en tiempo real

**Steps**:
1. Login as merchant (from Scenario 3)
2. Navigate to `/dashboard`
3. Verify 4 KPI cards:
   - Ventas Totales: sum of paid orders
   - Órdenes: count of orders
   - Ticket Promedio: revenue / orders
   - Tasa Conversión: purchases / visitors (placeholder)
4. Verify Funnel Chart: Visitantes → Carrito → Checkout → Compra
5. Verify Recent Orders table: last 5 orders with ID, email, total, status, date
6. Change date range picker → KPIs and charts update
7. Create new order via checkout → dashboard updates (realtime or refresh)

**Expected**: All metrics accurate, charts responsive, date filter works.

---

### Scenario 5: Auth & Roles (P2)
**User Story**: Autenticación y roles

**Steps**:
1. Register client → verify email → login → verify NO access to `/admin` (403/redirect)
2. Register merchant → verify email → set role in Supabase → login → verify access to `/admin` and `/dashboard`
3. Logout → verify redirect to home
4. Request password reset → check email → reset → login with new password
5. Expire session (wait or clear cookies) → try protected route → redirect to login with return URL

**Expected**: Role-based access works, auth flows complete.

---

### Scenario 6: Deploy Validation (P2)
**User Story**: Deploy y dominio real

**Local Build**:
```bash
pnpm run verify
# Should pass: tests + lint + format + build
```

**Vercel Deploy**:
1. Push to GitHub
2. Import in Vercel
3. Add env vars in Vercel dashboard
4. Deploy → verify build passes
5. Add custom domain in Vercel → verify SSL (green lock)
6. Test all scenarios on production URL

**Expected**: `pnpm run verify` exits 0, Vercel deploy succeeds, HTTPS works.

---

## Test Commands

```bash
# Unit + Integration tests
pnpm run test:run

# E2E tests (requires dev server running)
pnpm run e2e

# E2E with UI
pnpm run e2e:ui

# Lint
pnpm run lint

# Format check
pnpm run format:check

# Full verification (CI equivalent)
pnpm run verify

# Build production
pnpm run build

# Preview production build
pnpm run preview
```

---

## Expected Outcomes Checklist

| Scenario | Key Metric | Pass Criteria |
|----------|------------|---------------|
| Catalog Flow | Time to add to cart | < 10 seconds |
| Checkout Flow | Stripe success rate | 100% (test mode) |
| Admin CRUD | Create product time | < 2 minutes |
| Dashboard | Load time (3G sim) | < 2 seconds |
| Auth | Role enforcement | 100% correct |
| Deploy | Pipeline time | < 3 minutes |
| All | TypeScript errors | 0 |
| All | ESLint warnings | 0 |
| All | Prettier compliance | 100% |
| Business Logic | Test coverage | > 80% |

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Supabase connection failed | Check `VITE_SUPABASE_URL` and `ANON_KEY` in `.env.local` |
| Stripe redirect fails | Verify `VITE_STRIPE_PUBLISHABLE_KEY` starts with `pk_test_` |
| Cart not persisting | Check localStorage in DevTools → Application → Local Storage |
| Admin access denied | Verify user has `user_metadata.role = 'merchant'` in Supabase Auth |
| Charts not rendering | Ensure Recharts `ResponsiveContainer` has width/height |
| Date filter not working | Check date format ISO (YYYY-MM-DD) in URL params |
| E2E tests flaky | Add `await page.waitForLoadState('networkidle')` before assertions |
| Build fails on Vercel | Check Node version matches (22.x), all env vars set |

---

## Next Steps After Validation

1. **Custom Domain**: Configure in Vercel → DNS → SSL auto
2. **Analytics**: Add Vercel Analytics / Google Analytics
3. **Error Tracking**: Add Sentry (free tier)
4. **Performance**: Lighthouse audit > 90
5. **Accessibility**: axe-core audit, WCAG AA
6. **Documentation**: Update README with setup, architecture, decisions
7. **Portfolio**: Screenshots, case study, deploy URL

---

## References

- Spec: `specs/001-e-commerce-analytics/spec.md`
- Plan: `specs/001-e-commerce-analytics/plan.md`
- Research: `specs/001-e-commerce-analytics/research.md`
- Data Model: `specs/001-e-commerce-analytics/data-model.md`
- Contracts: `specs/001-e-commerce-analytics/contracts/api.ts`