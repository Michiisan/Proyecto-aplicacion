# Case Study: E-Commerce Analytics Dashboard

## Project Overview

**Role**: Junior Full-Stack Developer (Solo Project)
**Timeline**: 7 days (Spec Kit driven)
**Live Demo**: https://ecommerce-junior.vercel.app
**Repository**: github.com/Michiisan/Proyecto-aplicacion

---

## Problem Statement

Build a production-ready e-commerce application that demonstrates modern React ecosystem mastery for a junior developer portfolio. The project needed to showcase:

- Full-stack capabilities (frontend + backend-as-a-service)
- Real payment integration (not mock)
- Admin panel with data management
- Comprehensive testing strategy
- Professional deployment with CI/CD
- Modern design system implementation

---

## Technical Approach

### Architecture Decisions

| Decision | Rationale |
|----------|-----------|
| **React 19 + Vite 8** | Modern, fast HMR, excellent TS support |
| **Tailwind CSS v4 + OKLCH** | Perceptually uniform colors, no config file, native dark mode |
| **Zustand + persist** | Minimal boilerplate, automatic localStorage sync, devtools |
| **TanStack Query v5** | Server state separation, smart caching, deduping, invalidation |
| **Supabase (Auth + Postgres + Edge Functions)** | Real backend, RLS policies, Deno runtime edge functions |
| **Stripe Checkout** | PCI compliant, tested UX, webhook-driven order creation |
| **Spec Kit (spec→plan→tasks)** | Traceable requirements, documented decisions, TDD enforcement |

### Key Technical Challenges Solved

1. **Type-Safe Full Stack**: End-to-end TypeScript from database (Supabase generated types) → API → UI components
2. **State Management Separation**: Clear distinction between client state (Zustand) and server state (TanStack Query)
3. **Real Payment Flow**: Stripe Checkout Sessions + idempotent webhook → Supabase order creation
4. **Role-Based Access Control**: Supabase Auth + RLS + React Router protected routes
5. **Image Optimization**: Supabase Storage transformations (resize, format, quality) + LQIP placeholders
6. **PWA Implementation**: Workbox runtime caching (CacheFirst images, NetworkFirst API) + install prompts
7. **Code Splitting**: Route-level lazy loading for all major pages
8. **Comprehensive Testing**: 149 unit/integration tests + 78 E2E tests across 3 browsers

---

## Features Delivered

### Customer-Facing
- **Product Catalog**: Responsive grid, search, category filter, price slider, pagination
- **Persistent Cart**: Drawer UI, quantity controls, localStorage persistence via Zustand
- **Stripe Checkout**: Test mode with real Stripe JS, success page with order verification
- **Order History**: List with expandable details, fulfillment timeline tracking
- **Authentication**: Login/register/password reset, session persistence

### Admin Panel (Merchant Role)
- **Product CRUD**: Create/edit/archive with Zod-validated forms, image upload to Supabase Storage
- **Orders Management**: Filterable/paginated table, detail modal with tracking updates
- **Analytics Dashboard**: Revenue charts, order funnel, recent orders, date range picker

### Technical Features
- **PWA**: Service Worker, Web Manifest, offline-ready, native install prompt
- **Image Optimization**: Supabase Storage transformations, WebP/AVIF, srcSet, blur placeholders
- **Code Splitting**: Lazy routes for Dashboard, AdminProducts, AdminOrders, ProductDetail, Checkout, OrderHistory
- **Design System**: OKLCH colors, CSS variables, dark mode, 10+ reusable components

---

## Testing Strategy

```
┌─────────────────────────────────────────────────────────────┐
│                    TEST PYRAMID                             │
├─────────────────────────────────────────────────────────────┤
│  E2E (Playwright)          ████ 78 tests  3 browsers       │
│  Integration (Vitest)      ████████ 22 tests                 │
│  Unit (Vitest + RTL)       ████████████████████ 127 tests   │
└─────────────────────────────────────────────────────────────┘
Total: 227 tests passing
```

### Coverage Highlights
- **Stores**: Cart persistence, auth state, product filtering
- **Hooks**: useAuth, useCart, useProducts, useOrders, useFulfillment
- **Components**: ProductCard, CartDrawer, ProductForm, TrackingModal, OrderDetailDrawer
- **Utils**: Validation, formatting, tracking number generation, fulfillment simulation
- **E2E Flows**: Full catalog interaction, checkout → Stripe → success, admin CRUD, auth protection

---

## Development Process (Spec Kit)

```
Day 1: /speckit-specify → /speckit-clarify → /speckit-plan
Day 2-3: /speckit-tasks → /speckit-implement (TDD loop)
Day 4-5: Core features + Impeccable design system
Day 6: PWA + E2E + Polish
Day 7: Deploy + Documentation + Portfolio prep
```

### Key Spec Kit Artifacts
- `specs/ecommerce/spec.md` - Requirements, user stories, acceptance criteria
- `specs/ecommerce/plan.md` - Architecture, phases, technical decisions, risks
- `specs/ecommerce/tasks.md` - 47 atomic TDD tasks with dependencies

---

## Performance Metrics

| Metric | Value | Target |
|--------|-------|--------|
| **Build Time** | ~38s | < 60s |
| **Bundle (gzipped)** | 240 KB main | < 300 KB |
| **First Contentful Paint** | ~1.2s | < 1.5s |
| **Time to Interactive** | ~2.1s | < 3s |
| **Lighthouse Performance** | 95+ | > 90 |
| **PWA Score** | 100 | 100 |
| **Accessibility** | 98 | > 95 |

---

## Deployment Pipeline

```
Git Push → GitHub Actions (CI) → Vercel Preview → Manual Promotion → Production
                │
                ├─ pnpm test:run (149 tests)
                ├─ pnpm lint (ESLint)
                ├─ pnpm format:check (Prettier)
                └─ pnpm build (TypeScript + Vite)
```

**Production URL**: https://ecommerce-junior.vercel.app
- Custom domain ready (SSL automatic)
- Edge Functions for Stripe webhooks
- Global CDN for static assets
- Cache headers optimized (immutable assets 1yr, HTML no-cache)

---

## Lessons Learned

### What Went Well
1. **Spec Kit + TDD** prevented rework — requirements clarified before code
2. **State separation** (Zustand vs TanStack Query) eliminated sync bugs
3. **Supabase Edge Functions** simplified backend — no separate server needed
4. **Tailwind v4 + OKLCH** made dark mode trivial and colors consistent
5. **Playwright 3 browsers** caught mobile-specific issues early

### Challenges Overcome
1. **Stripe webhook idempotency**: Used `stripe_session_id` unique constraint + upsert
2. **Image optimization without CDN**: Leveraged Supabase Storage transforms
3. **PWA SW caching strategy**: CacheFirst for immutable images, NetworkFirst with timeout for API
4. **TypeScript strict mode**: Generated Supabase types eliminated manual type drift
5. **Mobile Safari quirks**: Fixed viewport, touch targets, iOS PWA install flow

---

## Portfolio Talking Points

### For Recruiters
- **"I built a production e-commerce app with real payments in 7 days using Spec Kit TDD"**
- **"227 tests passing — unit, integration, and E2E across Chrome, Mobile Chrome, Mobile Safari"**
- **"Full TypeScript stack: DB types → API → UI, zero `any` in production code"**
- **"PWA with offline support, native install prompt, and Workbox runtime caching"**
- **"Supabase Edge Functions (Deno) for Stripe webhooks — no separate backend server"**

### Technical Depth Demonstrated
- Modern React patterns: hooks, context, suspense, lazy, useTransition
- State management architecture: client vs server state separation
- Testing philosophy: TDD, test pyramid, critical path E2E coverage
- Design systems: OKLCH, CSS variables, component composition
- Deployment: CI/CD, edge functions, caching strategies, PWA

---

## Screenshots

| View | Screenshot |
|------|------------|
| Homepage / Catalog | `docs/screenshots/homepage.png` |
| Admin Products | `docs/screenshots/admin-products.png` |
| Admin Orders | `docs/screenshots/admin-orders.png` |
| Dashboard | `docs/screenshots/dashboard.png` |
| Checkout | `docs/screenshots/checkout.png` |
| Mobile Catalog | `docs/screenshots/homepage-mobile.png` |
| Mobile Dashboard | `docs/screenshots/dashboard-mobile.png` |

---

## Links

- **Live Demo**: https://ecommerce-junior.vercel.app
- **Repository**: https://github.com/Michiisan/Proyecto-aplicacion
- **Design System**: `DESIGN.md`
- **Specs**: `specs/ecommerce/`
- **Project Learnings**: `docs/PROJECT_LEARNINGS.md`

---

## Credentials for Demo

| Role | Email | Password |
|------|-------|----------|
| Customer | `demo@demo.com` | `demo1234` |
| Merchant | `merchant@test.com` | `merchant123` |
| Stripe Test Card | `4242 4242 4242 4242` | Any future date / Any CVC |