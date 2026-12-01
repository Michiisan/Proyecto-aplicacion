---

description: "Task list for E-commerce Analytics Dashboard feature implementation"

---

# Tasks: E-commerce Analytics Dashboard

**Input**: Design documents from `/specs/001-e-commerce-analytics/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/, quickstart.md

**Tests**: Test tasks included for TDD approach (Red-Green-Refactor mandatory)

**Organization**: Tasks grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [ ] T001 Create project structure per implementation plan (src/components, src/stores, src/hooks, src/pages, src/services, src/types, src/utils, tests/unit, tests/integration, tests/e2e)
- [ ] T002 Initialize Vite + React 19 + TypeScript 5.7 project with pnpm dependencies
- [ ] T003 [P] Configure Tailwind CSS v4 with OKLCH design tokens in src/styles/globals.css
- [ ] T004 [P] Configure ESLint 10 + Prettier 3 + TypeScript strict (noUnusedLocals, noUnusedParameters, exactOptionalPropertyTypes)
- [ ] T005 [P] Configure Vitest 2.1.8 + jsdom 25 + React Testing Library with pool forks and maxConcurrency 1
- [ ] T006 [P] Configure Playwright 1.65 with multi-browser (chromium, firefox, webkit) and auth setup project
- [ ] T007 [P] Create .env.example with required variables (VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY, VITE_STRIPE_PUBLISHABLE_KEY)
- [ ] T008 [P] Set up GitHub Actions CI workflow (.github/workflows/ci.yml) with test:run + lint + format:check + build

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### Supabase Client & Types

- [ ] T009 Create Supabase client singleton in src/services/supabase.ts with createClient and SSR helpers
- [ ] T010 Generate TypeScript types from Supabase schema: `supabase gen types typescript --project-id <ref> > src/types/supabase.ts`
- [ ] T011 Create app-specific types in src/types/product.ts, src/types/order.ts, src/types/cart.ts, src/types/user.ts based on data-model.md entities

### Stripe Client

- [ ] T012 Create Stripe client in src/services/stripe.ts with loadStripe, createCheckoutSession, redirectToCheckout, verifySession

### Auth Framework

- [ ] T013 Create auth store in src/stores/authStore.ts (Zustand + persist) with user, session, role, signIn, signUp, signOut, resetPassword, updatePassword
- [ ] T014 Create useAuth hook in src/hooks/useAuth.ts with auth state, guards (requireAuth, requireMerchant), and onAuthStateChange subscription

### Environment & Constants

- [ ] T015 Create environment config in src/utils/env.ts with validated VITE_* variables and type-safe access
- [ ] T016 Create app constants in src/utils/constants.ts (cart storage key, expiry days, default page size, currency locale)

### Error Handling

- [ ] T017 Create ApiError class and handleApiError in src/services/api/errors.ts per contracts/api.ts
- [ ] T018 Create query keys factory in src/services/api/queryKeys.ts per contracts/api.ts

### Test Infrastructure

- [ ] T019 [P] Create test utilities in src/test/utils.tsx (renderWithProviders, mockSupabase, mockStripe, testIds)
- [ ] T020 [P] Set up MSW (Mock Service Worker) handlers for Supabase/Stripe in tests/mocks/handlers.ts

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Catálogo y compra como cliente (Priority: P1) 🎯 MVP

**Goal**: Cliente navega catálogo, filtra productos, añade al carrito persistente, y completa compra con Stripe test mode

**Independent Test**: Scenario 1 + 2 from quickstart.md (Catalog Flow + Checkout Flow)

### Tests for User Story 1 (TDD - Write FIRST, ensure they FAIL)

- [ ] T021 [P] [US1] Unit tests for product filters logic in tests/unit/products/filters.test.ts (category, price range, search, sort)
- [ ] T022 [P] [US1] Unit tests for cart store in tests/unit/cart/cartStore.test.ts (add, remove, updateQuantity, clear, persist, total, count) - extend existing
- [ ] T023 [P] [US1] Integration test for catalog flow in tests/integration/catalog.flow.test.tsx (render Home → filter → add to cart → verify cart drawer)
- [ ] T024 [P] [US1] Integration test for checkout flow in tests/integration/checkout.flow.test.tsx (cart → Stripe redirect → success page → order created)
- [ ] T025 [P] [US1] E2E test for catalog flow in tests/e2e/catalog.spec.ts (Scenario 1 from quickstart.md)
- [ ] T026 [P] [US1] E2E test for checkout flow in tests/e2e/checkout.spec.ts (Scenario 2 from quickstart.md)

### Implementation for User Story 1

#### Types & API Layer

- [ ] T027 [P] [US1] Create ProductFilters, CreateProductInput, UpdateProductInput types in src/types/product.ts (from contracts/api.ts)
- [ ] T028 [P] [US1] Create productsApi in src/services/api/products.ts implementing ProductsApi interface (list, get, create, update, delete, restore)
- [ ] T029 [P] [US1] Create ordersApi in src/services/api/orders.ts implementing OrdersApi interface (list, get, createFromStripe, updateStatus, getMetrics, getFunnel)
- [ ] T030 [P] [US1] Create stripeApi in src/services/api/stripe.ts implementing StripeApi interface (createCheckoutSession, redirectToCheckout, verifySession)

#### React Query Hooks

- [ ] T031 [P] [US1] Create useProducts hook in src/hooks/useProducts.ts with useQuery for list/get, filters, staleTime 5min
- [ ] T032 [P] [US1] Create useProduct hook in src/hooks/useProducts.ts for single product
- [ ] T033 [P] [US1] Create useCreateProduct, useUpdateProduct, useDeleteProduct mutations with optimistic updates (TanStack Query v5)

#### Cart Enhancement (extends existing cartStore.ts)

- [ ] T034 [US1] Enhance cartStore.ts with stripeCheckout method that calls stripeApi.createCheckoutSession and redirects
- [ ] T035 [US1] Create useCart hook in src/hooks/useCart.ts with actions from cartStore + checkout integration

#### UI Components (Impeccable Design System)

- [ ] T036 [P] [US1] Create base UI components in src/components/ui/: Button, Card, Input, Select, Slider, Badge, Spinner, Toast, Modal, Drawer
- [ ] T037 [P] [US1] Create layout components in src/components/layout/: Header (logo, cart icon, auth), Footer, Container
- [ ] T038 [P] [US1] Create catalog components in src/components/catalog/: ProductGrid, ProductCard, ProductFilters (category select, price slider, search input, sort select)
- [ ] T039 [P] [US1] Create cart components in src/components/cart/: CartDrawer, CartItem, CartSummary (subtotal, tax, shipping, total)
- [ ] T040 [P] [US1] Create checkout components in src/components/checkout/: CheckoutButton, StripeRedirectHandler

#### Pages

- [ ] T041 [US1] Create Home page in src/pages/Home.tsx: Hero + ProductGrid with filters, connected to useProducts
- [ ] T042 [US1] Create Cart page in src/pages/Cart.tsx: Full-page cart view (alternative to drawer)
- [ ] T043 [US1] Create Checkout page in src/pages/Checkout.tsx: Handles Stripe redirect, loading state
- [ ] T044 [US1] Create CheckoutSuccess page in src/pages/CheckoutSuccess.tsx: Verifies session, creates order via ordersApi.createFromStripe, shows success message

#### Routing & Integration

- [ ] T045 [US1] Configure React Router in src/App.tsx with routes: /, /cart, /checkout, /checkout/success, /login, /register, /admin/*, /dashboard
- [ ] T046 [US1] Add ProtectedRoute wrapper in src/components/auth/ProtectedRoute.tsx for auth-gated pages

**Checkpoint**: User Story 1 fully functional and testable independently (MVP complete)

---

## Phase 4: User Story 2 - Gestión de productos como comerciante (Priority: P1)

**Goal**: Comerciante autenticado gestiona CRUD completo de productos en panel admin

**Independent Test**: Scenario 3 from quickstart.md (Admin CRUD)

### Tests for User Story 2 (TDD)

- [ ] T047 [P] [US2] Unit tests for product form validation in tests/unit/admin/productForm.test.ts (Zod schema: name required ≤100, price ≥0, stock ≥0)
- [ ] T048 [P] [US2] Integration test for admin products CRUD in tests/integration/admin/products.crud.test.tsx (create → read → update → delete → restore)
- [ ] T049 [P] [US2] E2E test for admin products in tests/e2e/admin.spec.ts (Scenario 3 from quickstart.md)

### Implementation for User Story 2

#### Admin Layout & Navigation

- [ ] T050 [P] [US2] Create admin layout in src/components/admin/AdminLayout.tsx: Sidebar (Productos, Órdenes), Header (user menu, logout), Outlet for child routes
- [ ] T051 [P] [US2] Create ProtectedMerchantRoute in src/components/auth/ProtectedMerchantRoute.tsx (requires role='merchant')

#### Product Management Components

- [ ] T052 [P] [US2] Create ProductTable in src/components/admin/ProductTable.tsx: TanStack Table with columns (name, price, stock, category, active, actions), pagination, sorting
- [ ] T053 [P] [US2] Create ProductForm in src/components/admin/ProductForm.tsx: React Hook Form + Zod schema (from validation.ts), image upload preview
- [ ] T054 [P] [US2] Create ProductDialog in src/components/admin/ProductDialog.tsx: Modal wrapper for create/edit with ProductForm

#### Admin Pages

- [ ] T055 [US2] Create AdminProducts page in src/pages/AdminProducts.tsx: ProductTable + "Nuevo producto" button → ProductDialog(create), edit/delete actions
- [ ] T056 [US2] Create AdminOrders page in src/pages/AdminOrders.tsx: Orders table with status badges, filter by status/date, view details

#### Realtime Integration

- [ ] T057 [US2] Add realtime subscription in AdminProducts: subscribeProducts callback → invalidate products query + toast notification

**Checkpoint**: User Stories 1 AND 2 both work independently

---

## Phase 5: User Story 3 - Dashboard de métricas en tiempo real (Priority: P1)

**Goal**: Comerciante ve KPIs financieros, funnel de conversión, órdenes recientes con filtro de fechas

**Independent Test**: Scenario 4 from quickstart.md (Dashboard Metrics)

### Tests for User Story 3 (TDD)

- [ ] T058 [P] [US3] Unit tests for dashboard metrics calculations in tests/unit/dashboard/metrics.test.ts (revenue, orders, AOV, conversion rate)
- [ ] T059 [P] [US3] Unit tests for chart data transformation in tests/unit/dashboard/charts.test.ts (funnel data, revenue time series)
- [ ] T060 [P] [US3] Integration test for dashboard in tests/integration/dashboard.test.tsx (load → KPIs render → charts render → date filter updates)
- [ ] T061 [P] [US3] E2E test for dashboard in tests/e2e/dashboard.spec.ts (Scenario 4 from quickstart.md)

### Implementation for User Story 3

#### Dashboard API & Hooks

- [ ] T062 [P] [US3] Create useDashboard hook in src/hooks/useDashboard.ts: useQuery for metrics, funnel, recent orders with dateRange parameter
- [ ] T063 [P] [US3] Create useRealtimeOrders hook in src/hooks/useRealtimeOrders.ts: subscribes to orders changes → invalidates dashboard queries

#### Chart Components (Recharts + Tailwind v4 OKLCH)

- [ ] T064 [P] [US3] Create KPICard in src/components/dashboard/KPICard.tsx: Label, value (formatted currency/number), trend indicator, loading skeleton
- [ ] T065 [P] [US3] Create FunnelChart in src/components/dashboard/FunnelChart.tsx: Custom funnel using Recharts with CSS variable colors (OKLCH)
- [ ] T066 [P] [US3] Create RevenueChart in src/components/dashboard/RevenueChart.tsx: AreaChart with gradient fill, responsive, dark mode via CSS variables
- [ ] T067 [P] [US3] Create OrdersTable in src/components/dashboard/OrdersTable.tsx: Last 5 orders with ID, email, total, status badge, date

#### Date Filter & Dashboard Page

- [ ] T068 [P] [US3] Create DateRangePicker in src/components/dashboard/DateRangePicker.tsx: Presets (7d, 30d, 90d, custom), updates URL params
- [ ] T069 [US3] Create Dashboard page in src/pages/Dashboard.tsx: KPICard grid (4) + FunnelChart + RevenueChart + OrdersTable + DateRangePicker, connected to useDashboard + useRealtimeOrders

**Checkpoint**: All P1 user stories (1, 2, 3) independently functional

---

## Phase 6: User Story 4 - Autenticación y roles (Priority: P2)

**Goal**: Registro, login, verificación email, reset password, roles (client/merchant), acceso condicional

**Independent Test**: Scenario 5 from quickstart.md (Auth & Roles)

### Tests for User Story 4 (TDD)

- [ ] T070 [P] [US4] Unit tests for auth forms validation in tests/unit/auth/forms.test.ts (email format, password strength, confirm match)
- [ ] T071 [P] [US4] Integration test for auth flows in tests/integration/auth.flows.test.tsx (signup → verify → login → protected route → logout → reset password)
- [ ] T072 [P] [US4] E2E test for auth in tests/e2e/auth.spec.ts (Scenario 5 from quickstart.md)

### Implementation for User Story 4

#### Auth Forms & Pages

- [ ] T073 [P] [US4] Create LoginForm in src/components/auth/LoginForm.tsx: React Hook Form + Zod (email, password), remember me, forgot password link
- [ ] T074 [P] [US4] Create RegisterForm in src/components/auth/RegisterForm.tsx: React Hook Form + Zod (email, password, confirm), role selection (client default)
- [ ] T075 [P] [US4] Create ForgotPasswordForm in src/components/auth/ForgotPasswordForm.tsx: Email input, sends reset link
- [ ] T076 [P] [US4] Create ResetPasswordForm in src/components/auth/ResetPasswordForm.tsx: New password + confirm, token from URL
- [ ] T077 [US4] Create Login page in src/pages/Login.tsx: LoginForm + link to register
- [ ] T078 [US4] Create Register page in src/pages/Register.tsx: RegisterForm + link to login
- [ ] T079 [US4] Create ForgotPassword page in src/pages/ForgotPassword.tsx
- [ ] T080 [US4] Create ResetPassword page in src/pages/ResetPassword.tsx

#### Auth Guards & Redirects

- [ ] T081 [US4] Enhance ProtectedRoute with return URL preservation (redirect after login)
- [ ] T082 [US4] Add role-based redirect in useAuth: merchant → /dashboard, client → /
- [ ] T083 [US4] Add email verification notice banner for unverified users

**Checkpoint**: User Stories 1-4 all independently functional

---

## Phase 7: User Story 5 - Deploy y dominio real (Priority: P2)

**Goal**: Pipeline CI/CD funcional, deploy en Vercel, dominio propio con SSL, variables de entorno en producción

**Independent Test**: Scenario 6 from quickstart.md (Deploy Validation)

### Tests for User Story 5

- [ ] T084 [P] [US5] Verify pnpm run verify passes locally (tests + lint + format + build)
- [ ] T085 [P] [US5] E2E smoke test on production URL in tests/e2e/deploy.smoke.spec.ts (basic navigation, no console errors)

### Implementation for User Story 5

#### Vercel & CI/CD Config

- [ ] T086 [US5] Create vercel.json with buildCommand, outputDirectory, framework: vite
- [ ] T087 [US5] Configure GitHub Actions CI in .github/workflows/ci.yml (already T008, verify it works)
- [ ] T088 [US5] Create GitHub Actions CD workflow .github/workflows/cd.yml: on push to main → deploy to Vercel (preview/production)
- [ ] T089 [US5] Document Vercel environment variables setup in docs/deploy.md (VITE_*, STRIPE_SECRET_KEY, SUPABASE_SERVICE_ROLE_KEY, STRIPE_WEBHOOK_SECRET)

#### Supabase Production Setup

- [ ] T090 [US5] Document Supabase SQL migration from data-model.md in docs/supabase-setup.md
- [ ] T091 [US5] Configure Supabase Auth: Email provider, email templates, redirect URLs (production)
- [ ] T092 [US5] Create Storage bucket product-images (public) with CORS policy

#### Stripe Production Setup

- [ ] T093 [US5] Configure Stripe webhook endpoint in Supabase Edge Function or Vercel: /functions/v1/stripe-webhook for checkout.session.completed
- [ ] T094 [US5] Document Stripe test mode verification checklist in docs/stripe-setup.md

#### Custom Domain & SSL

- [ ] T095 [US5] Document custom domain configuration in Vercel + DNS records in docs/domain-setup.md
- [ ] T096 [US5] Verify SSL certificate auto-provisioned (Let's Encrypt via Vercel)

**Checkpoint**: Full deployment pipeline operational with custom domain + SSL

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Improvements affecting multiple user stories, portfolio readiness

### Loading & Error States

- [ ] T097 [P] Create ErrorBoundary in src/components/ui/ErrorBoundary.tsx with fallback UI and reset
- [ ] T098 [P] Add loading skeletons for ProductGrid, ProductTable, Dashboard KPIs, Charts
- [ ] T099 [P] Create EmptyState component in src/components/ui/EmptyState.tsx (illustration, message, action)
- [ ] T100 [P] Add toast notifications (success, error, info) via useToast hook + ToastContainer in layout

### Accessibility & UX

- [ ] T101 [P] Audit and fix ARIA labels, focus management, keyboard navigation across all components
- [ ] T102 [P] Ensure color contrast ratios meet WCAG AA (OKLCH tokens already designed for this)
- [ ] T103 [P] Add reduced-motion support for animations (respect prefers-reduced-motion)

### Performance

- [ ] T104 [P] Implement code splitting: lazy load admin, dashboard, checkout pages with React.lazy + Suspense
- [ ] T105 [P] Optimize images: WebP format, responsive sizes, lazy loading
- [ ] T106 [P] Add service worker for offline cart persistence (Workbox via Vite PWA plugin)

### Documentation & Portfolio

- [ ] T107 [P] Create professional README.md with: project description, tech stack, architecture diagram, setup instructions, deploy guide, screenshots
- [ ] T108 [P] Create CASE_STUDY.md for portfolio: problem, solution, challenges, learnings, metrics, live demo link
- [ ] T109 [P] Generate DESIGN.md from Impeccable design system (colors, typography, spacing, components)
- [ ] T110 [P] Add Lighthouse CI to GitHub Actions for performance budgets

### Final Validation

- [ ] T111 Run quickstart.md Scenario 1-6 validation manually
- [ ] T112 Run full test suite: pnpm run test:run + pnpm run e2e
- [ ] T113 Run verification: pnpm run verify (tests + lint + format:check + build)
- [ ] T114 Deploy to production and validate all scenarios on live URL

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-7)**: All depend on Foundational phase completion
  - User stories can proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2)
- **Polish (Phase 8)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - Integrates with US1 (products) but independently testable
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) - Requires US1 (orders) + US2 (auth merchant) for full data
- **User Story 4 (P4)**: Can start after Foundational (Phase 2) - No dependencies, but US1/2/3 need it for protected routes
- **User Story 5 (P5)**: Can start after Foundational (Phase 2) - Independent infrastructure work

### Within Each User Story

- Tests (if included) MUST be written and FAIL before implementation (TDD)
- Types → API → Hooks → Components → Pages → Integration
- Core implementation before realtime/polish
- Story complete before moving to next priority

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes, all user stories can start in parallel
- All test tasks for a user story marked [P] can run in parallel
- UI component tasks marked [P] within a story can run in parallel
- Different user stories can be worked on in parallel by different team members

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently (quickstart Scenarios 1-2)
5. Deploy/demo if ready (portfolio MVP!)

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Add User Story 4 → Test independently → Deploy/Demo
6. Add User Story 5 → Test independently → Deploy/Demo
7. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1 (Catalog/Checkout)
   - Developer B: User Story 2 (Admin CRUD)
   - Developer C: User Story 3 (Dashboard) + User Story 4 (Auth)
   - Developer D: User Story 5 (Deploy) + Polish
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Verify tests fail before implementing (TDD Red-Green-Refactor)
- Commit after each task or logical group (conventional commits)
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence
- All constrained fields from data-model.md cited in implementing tasks (Entity.field references)

---

## Task Count Summary

| Phase | Tasks | Parallel | User Story |
|-------|-------|----------|------------|
| 1: Setup | 8 | 6 | - |
| 2: Foundational | 12 | 2 | - |
| 3: US1 (Catalog/Checkout) | 26 | 10 | P1 |
| 4: US2 (Admin CRUD) | 10 | 5 | P1 |
| 5: US3 (Dashboard) | 12 | 7 | P1 |
| 6: US4 (Auth/Roles) | 14 | 4 | P2 |
| 7: US5 (Deploy) | 11 | 2 | P2 |
| 8: Polish | 17 | 10 | - |
| **Total** | **110** | **46** | **5 stories** |

**MVP Scope**: Phases 1-3 (Setup + Foundational + User Story 1) = 46 tasks