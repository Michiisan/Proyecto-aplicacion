# Implementation Plan: Customer Order History + Admin Order Fulfillment

**Branch**: `003-customer-order-history` | **Date**: 2026-12-05 | **Spec**: specs/003-customer-order-history/spec.md

**Input**: Feature specification from `/specs/003-customer-order-history/spec.md`

## Summary

Implement customer order history page at `/orders` with paginated order list, order details modal/drawer with items, pricing breakdown, payment/fulfillment status, and tracking info. Extend admin orders with dual status badges (payment_status + fulfillment_status) and fulfillment workflow: pending → processing → packed → shipped → delivered. Update Stripe webhook to set payment_status="paid" and fulfillment_status="pending" on order creation. Add tracking carrier templates for manual carrier selection.

## Technical Context

**Language/Version**: TypeScript 5.x (React 18 + Vite)

**Primary Dependencies**: 
- React 18, Vite, Tailwind CSS v4 (OKLCH colors, CSS variables)
- Zustand + persist middleware (cart state, localStorage)
- Supabase (Auth, Postgres with RLS, Edge Functions: create-checkout, stripe-webhook, admin-analytics-dashboard)
- Stripe Checkout test mode
- TanStack Query v5 (server state), TanStack Table v9 (admin tables)
- Vitest + React Testing Library (unit/integration), Playwright (E2E)
- Zod (validation), React Hook Form (forms)

**Storage**: Supabase PostgreSQL (orders table with RLS: customer_email = auth.email()), localStorage (cart via Zustand persist)

**Testing**: Vitest (unit), React Testing Library (integration), Playwright (E2E: chromium, mobile-chrome, mobile-safari)

**Target Platform**: Web (Vercel/Netlify deploy with custom domain + SSL)

**Project Type**: Web application (e-commerce portfolio project)

**Performance Goals**: 
- Customer order history loads in <2s on 3G (SC-001)
- Tracking info visible within 5s of admin marking shipped (SC-002)
- Admin completes fulfillment workflow (paid → delivered) in <2min (SC-003)
- 100% Stripe paid orders show payment_status="paid" within 10s of webhook (SC-004)

**Constraints**: 
- TDD mandatory (Red-Green-Refactor)
- Atomic commits (conventional commits)
- Verification before completion (tests + lint + build pass)
- Zero secrets in code (.env.local only)
- Spec Kit workflow: specify → clarify → plan → tasks → implement
- RLS enforces customer order isolation

**Scale/Scope**: 
- Single merchant per auth user
- Customer order history page + admin fulfillment workflow
- ~5-10 key components/pages, ~15-20 API/service functions
- Database: orders table extended with payment_status, fulfillment_status, tracking fields

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Based on CLAUDE.md project rules:

| Rule | Status | Notes |
|------|--------|-------|
| TDD siempre (test primero) | ✅ PASS | Will enforce in tasks.md |
| Spec Kit: specify → plan → tasks → implement | ✅ PASS | Currently in plan phase |
| MCP-First: tavily + anymd antes de asumir | ✅ PASS | Will use for research |
| Zero secrets (.env solo local) | ✅ PASS | Supabase/Stripe keys in env |
| Commits atómicos (conventional commits) | ✅ PASS | Will enforce |
| Verificación antes de "listo" (tests + lint + build) | ✅ PASS | verification-before-completion skill |
| Memoria persistente (claude-memory) | ✅ PASS | Will update project-decisions.md |
| Telemetría y observabilidad | ✅ PASS | Hooks configured |
| Portfolio-ready (real skills, no tutorial clones) | ✅ PASS | Real Stripe, Supabase, E2E tests |

**No violations found.** All project constitution rules are compatible with this feature.

## Project Structure

### Documentation (this feature)

```text
specs/003-customer-order-history/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (if needed)
└── tasks.md             # Phase 2 output (/speckit-tasks)
```

### Source Code (repository root)

```text
# Web application (frontend + Supabase backend)
src/
├── components/
│   ├── admin/           # Admin components (OrdersTable, OrderDetailsDialog)
│   ├── customer/        # Customer components (OrderHistory, OrderDetailDrawer)
│   ├── layout/          # Layout (Header, Footer, Layout)
│   └── ui/              # Base UI (Button, Badge, Modal, Select, etc.)
├── hooks/               # Custom hooks (useOrders, useOrderDetails, useFulfillment)
├── pages/
│   ├── customer/        # /orders page
│   └── admin/           # /admin/orders page
├── services/
│   ├── api/             # API clients (orders.ts, products.ts)
│   ├── supabase.ts      # Supabase client
│   └── mockCheckout.ts  # Mock mode for dev
├── stores/              # Zustand stores (cartStore, userStore)
├── types/               # TypeScript types (order.ts, product.ts)
├── utils/               # Helpers (format, env, tracking)
└── styles/              # CSS variables, global styles (OKLCH tokens)

tests/
├── unit/                # Vitest unit tests
├── integration/         # Integration tests
└── e2e/                 # Playwright E2E tests
    ├── checkout.spec.ts
    └── order-history.spec.ts  # New for this feature

supabase/
├── functions/           # Edge Functions
│   ├── create-checkout/
│   ├── stripe-webhook/
│   └── admin-analytics-dashboard/
├── migrations/          # SQL migrations (new: add fulfillment fields)
└── seed/                # Seed data
```

**Structure Decision**: Web application structure with React frontend + Supabase backend (Edge Functions + Postgres). Customer-facing pages under `src/pages/customer/`, admin under `src/pages/admin/`. Shared components in `src/components/` organized by domain (admin, customer, layout, ui).

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| (none) | N/A | N/A |