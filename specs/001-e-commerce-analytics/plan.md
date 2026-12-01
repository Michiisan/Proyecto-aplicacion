# Implementation Plan: E-commerce Analytics Dashboard

**Branch**: `001-e-commerce-analytics` | **Date**: 2026-11-30 | **Spec**: specs/001-e-commerce-analytics/spec.md

**Input**: Feature specification from `/specs/001-e-commerce-analytics/spec.md`

## Summary

E-commerce Analytics Dashboard para comerciantes no técnicos: catálogo de productos, carrito persistente (Zustand + localStorage), panel admin CRUD (Supabase), checkout Stripe test mode, dashboard merchant con KPIs financieros y funnel de conversión (Recharts), auth Supabase, deploy Vercel con dominio propio + SSL. Stack: React 19 + Vite 8 + TypeScript 5.7 + Tailwind CSS v4 + Zustand 5 + Vitest 2 + Playwright 1.65.

## Technical Context

**Language/Version**: TypeScript 5.7.3 (strict mode)

**Primary Dependencies**: 
- React 19.3.1 + React DOM 19.3.1
- Vite 8.4.0 + @vitejs/plugin-react 6.3.0
- Tailwind CSS v4.3.5 + @tailwindcss/vite 4.3.5
- Zustand 5.1.0 + persist middleware
- Supabase JS Client (pending install)
- Stripe JS + @stripe/stripe-js (pending install)
- Recharts 2.x (pending install)
- React Hook Form + Zod (pending install)
- TanStack Query v5 (pending install)

**Storage**: 
- Client: localStorage (cart, 30-day expiry via Zustand persist)
- Server: Supabase PostgreSQL (products, orders, users) + Supabase Auth

**Testing**: 
- Unit/Integration: Vitest 2.1.8 + React Testing Library + jsdom 25
- E2E: Playwright 1.65.1 (Chromium, Firefox, WebKit)
- Coverage target: >80% on business logic

**Target Platform**: Web (SPA), modern browsers (last 2 versions Chrome/Firefox/Safari/Edge)

**Project Type**: Web application (frontend + backend-as-a-service)

**Performance Goals**: 
- Dashboard load < 2s on 3G (SC-003)
- Build + test + lint + deploy < 3 min (SC-005)
- Cart persistence 30 days (SC-007)

**Constraints**: 
- TypeScript strict: noUnusedLocals, noUnusedParameters, exactOptionalPropertyTypes
- Zero ESLint warnings, 100% Prettier compliance (SC-009)
- Stripe test mode only (no real payments v1)
- Supabase free tier limits (500MB DB, 2GB bandwidth)
- Single merchant instance (multi-tenant v2)
- No SSR - SPA with Vite
- Spanish primary language, i18n structure ready

**Scale/Scope**: 
- 1 merchant, ~50-200 products, ~100-1000 orders/month
- 5 main pages: Home/Catalog, Cart, Checkout, Dashboard, Admin
- Admin: Products CRUD, Orders list
- Dashboard: 4 KPIs, Funnel chart, Recent orders, Date filter

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Based on CLAUDE.md project instructions:

- [x] **TDD siempre**: Test primero (Red-Green-Refactor) - enforced via verification-before-completion skill
- [x] **Spec Kit**: speckit-specify → plan → tasks → implement - following workflow
- [x] **MCP-First**: tavily (web) + anymd (docs) ANTES de asumir - configured in .mcp.json
- [x] **Zero secrets**: .env solo local, secrets en variables de entorno - .env.local in .gitignore
- [x] **Commits atómicos**: Un cambio lógico = un commit (conventional commits)
- [x] **Verificación antes de "listo"**: tests + lint + build pass - verify script in package.json
- [x] **Memoria persistente**: claude-memory:structured-memory - 4 files created
- [x] **Telemetría y observabilidad**: Hooks logging to .claude/logs/
- [x] **Portfolio-ready**: Cada feature demuestra habilidad real - spec designed for this

No violations. All gates pass.

## Project Structure

### Documentation (this feature)

```text
specs/001-e-commerce-analytics/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (API contracts)
└── tasks.md             # Phase 2 output (/speckit-tasks command)
```

### Source Code (repository root)

```text
src/
├── components/          # UI components (Impeccable design system)
│   ├── ui/             # Base components (Button, Card, Input, Modal, etc.)
│   ├── layout/         # Header, Footer, Sidebar, Container
│   ├── catalog/        # ProductGrid, ProductCard, Filters, Search
│   ├── cart/           # CartDrawer, CartItem, CartSummary
│   ├── checkout/       # CheckoutButton, StripeRedirect
│   ├── dashboard/      # KPICard, FunnelChart, RevenueChart, OrdersTable
│   ├── admin/          # ProductTable, ProductForm, ProductDialog
│   └── auth/           # LoginForm, RegisterForm, ProtectedRoute
├── stores/             # Zustand stores
│   ├── cartStore.ts    # ✅ Done (cart + persist)
│   ├── authStore.ts    # Auth state (user, session, roles)
│   ├── productStore.ts # Products cache + filters
│   └── orderStore.ts   # Orders for dashboard/admin
├── hooks/              # Custom hooks
│   ├── useCart.ts      # Cart actions
│   ├── useAuth.ts      # Auth actions + guards
│   ├── useProducts.ts  # Products fetching + filters
│   ├── useOrders.ts    # Orders fetching
│   └── useDashboard.ts # Dashboard metrics
├── pages/              # Page components (route-level)
│   ├── Home.tsx        # Catalog + hero
│   ├── Cart.tsx        # Cart page (alternative to drawer)
│   ├── Checkout.tsx    # Stripe redirect handler
│   ├── Dashboard.tsx   # Merchant dashboard
│   ├── Admin.tsx       # Admin layout
│   ├── AdminProducts.tsx
│   ├── AdminOrders.tsx
│   ├── Login.tsx
│   └── Register.tsx
├── services/           # External service clients
│   ├── supabase.ts     # Supabase client + helpers
│   ├── stripe.ts       # Stripe client + checkout
│   └── api.ts          # API layer (React Query)
├── utils/              # Helpers
│   ├── format.ts       # Currency, dates, numbers
│   ├── validation.ts   # Zod schemas
│   └── constants.ts    # App constants
├── types/              # TypeScript types
│   ├── product.ts
│   ├── order.ts
│   ├── cart.ts
│   └── user.ts
├── styles/             # Global styles
│   └── globals.css     # Tailwind v4 @import + @theme
├── test/               # Test setup
│   └── setup.ts        # ✅ Done
├── App.tsx             # ✅ Root + routes
├── main.tsx            # ✅ Entry point
└── vite-env.d.ts       # Vite types

tests/
├── unit/               # Vitest unit tests
├── integration/        # Vitest integration tests
└── e2e/                # Playwright E2E tests
    ├── catalog.spec.ts
    ├── cart.spec.ts
    ├── checkout.spec.ts
    ├── auth.spec.ts
    ├── admin.spec.ts
    └── dashboard.spec.ts

public/                 # Static assets
├── favicon.svg
└── placeholder-product.svg
```

**Structure Decision**: Single React SPA with feature-based organization. Backend is Supabase (BaaS), so no separate backend folder. All source under `src/` with clear domain separation: components, stores, hooks, pages, services, types.

## Complexity Tracking

No violations to justify. All complexity is warranted by feature requirements.

## Phase 0: Research (NEEDS CLARIFICATION Resolution)

All clarifications resolved in spec. Research tasks for best practices:

1. **Supabase + React 19 patterns 2026** - Auth, RLS, realtime, TypeScript types generation
2. **Stripe Checkout test mode integration 2026** - Client-only redirect, webhook handling for orders
3. **Recharts 2.x + Tailwind v4** - Responsive charts, dark mode, accessibility
4. **TanStack Query v5 + Supabase** - Query keys, invalidation, mutations, optimistic updates
5. **React Hook Form + Zod 2026** - Form validation, type-safe schemas
6. **Vercel deploy + custom domain + CI/CD** - GitHub Actions, environment variables, preview deployments
7. **Zustand persist v5 + TypeScript strict** - Storage typing, middleware composition
8. **Playwright E2E 2026 patterns** - Auth state, test isolation, visual regression

Output: `research.md` with decisions, rationale, alternatives.

## Phase 1: Design & Contracts

### Data Model (`data-model.md`)

Entities from spec with Supabase schema:

```sql
-- products table
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id UUID REFERENCES auth.users(id) NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  price_cents INTEGER NOT NULL CHECK (price_cents >= 0),
  stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  category TEXT,
  images TEXT[] DEFAULT '{}',
  active BOOLEAN NOT NULL DEFAULT true,
  archived BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- orders table
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id UUID REFERENCES auth.users(id) NOT NULL,
  customer_email TEXT NOT NULL,
  items JSONB NOT NULL, -- [{product_id, name, price_cents, quantity, image}]
  subtotal_cents INTEGER NOT NULL,
  tax_cents INTEGER NOT NULL DEFAULT 0,
  shipping_cents INTEGER NOT NULL DEFAULT 0,
  total_cents INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending', -- pending, paid, fulfilled, cancelled, refunded
  stripe_session_id TEXT UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- RLS Policies
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Merchants see only their products/orders
CREATE POLICY "Merchant owns products" ON products FOR ALL USING (auth.uid() = merchant_id);
CREATE POLICY "Merchant owns orders" ON orders FOR ALL USING (auth.uid() = merchant_id);

-- Public read for active products (catalog)
CREATE POLICY "Public read active products" ON products FOR SELECT USING (active = true AND archived = false);
```

### Contracts (`contracts/`)

**API Contracts** (Supabase client methods):

- `productsApi.list(filters?)` → Product[]
- `productsApi.get(id)` → Product
- `productsApi.create(data)` → Product
- `productsApi.update(id, data)` → Product
- `productsApi.delete(id)` → void (soft delete)
- `ordersApi.list(filters?)` → Order[]
- `ordersApi.get(id)` → Order
- `ordersApi.createFromStripe(session)` → Order

**Stripe Contract**:
- `createCheckoutSession(items, customerEmail, successUrl, cancelUrl)` → { sessionId, url }
- Webhook: `checkout.session.completed` → create order in Supabase

**Auth Contract** (Supabase Auth):
- `signUp(email, password, role)` → User
- `signIn(email, password)` → Session
- `signOut()` → void
- `resetPassword(email)` → void
- `getSession()` → Session | null
- `onAuthStateChange(callback)` → Subscription

### Quickstart (`quickstart.md`)

Validation scenarios for manual testing:

1. **Catalog Flow**: Visit `/` → see products → filter by category → search → add to cart
2. **Cart Persistence**: Add items → close browser → reopen → cart restored
3. **Checkout Flow**: Cart → Checkout → Stripe test (4242 4242 4242 4242) → Success page
4. **Admin CRUD**: Login merchant → `/admin/products` → Create/Edit/Delete → verify public catalog
5. **Dashboard**: Login merchant → `/dashboard` → KPIs + Funnel + Orders + Date filter
6. **Auth**: Register → Email verify → Login → Role-based redirect → Password reset

---

## Phase 2: Tasks (Next: `/speckit-tasks`)

Will generate `tasks.md` with atomic TDD tasks ordered by dependencies:
1. Setup: Supabase client, Stripe client, types, env
2. Auth: Store, hooks, pages, protected routes
3. Catalog: Components, store, hooks, pages
4. Cart: Enhance store, drawer, persistence tests
5. Checkout: Stripe integration, success/cancel pages
6. Admin: Products CRUD, orders list
7. Dashboard: KPIs, charts (Recharts), date filter
8. Polish: Loading states, toasts, empty states, error boundaries
9. E2E: Playwright tests for critical flows
10. Deploy: Vercel config, GitHub Actions, custom domain

---

## Completion Report

- **Branch**: `001-e-commerce-analytics`
- **Plan Path**: `specs/001-e-commerce-analytics/plan.md`
- **Generated Artifacts**: plan.md (this file)
- **Next Phase**: Phase 0 research → `/speckit-plan` will generate `research.md`
- **Ready for**: `/speckit-tasks` after research complete