---
description: "Task list for Customer Order History + Admin Order Fulfillment"
---

# Tasks: Customer Order History + Admin Order Fulfillment

**Input**: Design documents from `/specs/003-customer-order-history/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, quickstart.md

**Tests**: TDD mandatory - write tests FIRST (Red), implement (Green), refactor (Refactor)

**Organization**: Tasks grouped by user story (US1: Customer History, US2: Admin Fulfillment, US3: E2E Flow) to enable independent implementation and testing.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: User story (US1, US2, US3)

---

## Phase 1: Setup & Shared Infrastructure

**Purpose**: Database migration, type definitions, shared utilities

- [ ] T001 [P] Create Supabase migration for fulfillment fields (`supabase/migrations/YYYYMMDD_add_fulfillment_fields.sql`)
- [ ] T002 [P] Update TypeScript Order types with new fields (`src/types/order.ts`)
- [ ] T003 [P] Create carrier templates utility (`src/utils/tracking.ts`)
- [ ] T004 [P] Create fulfillment status transition validation utility (`src/utils/fulfillment.ts`)
- [ ] T005 [P] Update ordersApi with new query methods for customer orders (`src/services/api/orders.ts`)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story implementation

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [ ] T006 Apply Supabase migration (run `supabase db push` or migration command)
- [ ] T007 Verify RLS policies enforce customer_email = auth.email() for SELECT on orders
- [ ] T008 Verify RLS policies enforce merchant_id = auth.uid() for admin SELECT on orders
- [ ] T009 Update Stripe webhook to set payment_status="paid", fulfillment_status="pending" on checkout.session.completed (`supabase/functions/stripe-webhook/index.ts`)
- [ ] T010 Add webhook handlers for payment_intent.payment_failed → payment_status="failed", charge.refunded → payment_status="refunded"

**Checkpoint**: Foundation ready - database schema updated, webhook creates orders with correct initial statuses, RLS verified. User story implementation can now begin.

---

## Phase 3: User Story 1 - Customer Order History (Priority: P1) 🎯 MVP

**Goal**: Authenticated customer can view their order history at `/orders` with paginated list, order details with items, pricing, status badges, and tracking info.

**Independent Test**: Login as customer → `/orders` → see list → click order → see details with tracking (if shipped)

### Tests for User Story 1 (Write FIRST - Red Phase)

- [ ] T011 [P] [US1] Unit test: OrderHistory component renders empty state (`tests/unit/components/customer/OrderHistory.test.tsx`)
- [ ] T012 [P] [US1] Unit test: OrderHistory component renders order list with pagination (`tests/unit/components/customer/OrderHistory.test.tsx`)
- [ ] T013 [P] [US1] Unit test: OrderDetailDrawer shows items, pricing, status badges (`tests/unit/components/customer/OrderDetailDrawer.test.tsx`)
- [ ] T014 [P] [US1] Unit test: OrderDetailDrawer shows tracking link when shipped (`tests/unit/components/customer/OrderDetailDrawer.test.tsx`)
- [ ] T015 [P] [US1] Unit test: useOrders hook fetches customer orders (`tests/unit/hooks/useOrders.test.ts`)
- [ ] T016 [P] [US1] Integration test: Customer order history page loads (`tests/integration/customer/order-history.test.tsx`)
- [ ] T017 [P] [US1] E2E test: Customer sees empty state, then order after purchase (`tests/e2e/order-history.spec.ts`)

### Implementation for User Story 1

- [ ] T018 [P] [US1] Create OrderHistory page component (`src/pages/customer/OrderHistory.tsx`)
- [ ] T019 [P] [US1] Create OrderList component with pagination (`src/components/customer/OrderList.tsx`)
- [ ] T020 [P] [US1] Create OrderDetailDrawer component (`src/components/customer/OrderDetailDrawer.tsx`)
- [ ] T021 [P] [US1] Create useOrders hook for customer orders (`src/hooks/useOrders.ts`)
- [ ] T022 [P] [US1] Create useOrderDetails hook for single order (`src/hooks/useOrderDetails.ts`)
- [ ] T023 [US1] Add /orders route to router (`src/App.tsx` or routing config)
- [ ] T024 [US1] Add "Mis Pedidos" link to customer header/account menu (`src/components/layout/Header.tsx`)
- [ ] T025 [US1] Style components with Tailwind v4 (OKLCH tokens, responsive)

**Checkpoint**: Customer can access `/orders`, see their orders, click for details, see tracking when available.

---

## Phase 4: User Story 2 - Admin Order Fulfillment (Priority: P1) 🎯 MVP

**Goal**: Merchant sees dual status badges (payment + fulfillment) in admin orders table and can execute fulfillment workflow: pending → processing → packed → shipped → delivered with tracking.

**Independent Test**: Login as merchant → `/admin/orders` → see dual badges → click order → execute fulfillment workflow → verify timestamps

### Tests for User Story 2 (Write FIRST - Red Phase)

- [ ] T026 [P] [US2] Unit test: OrdersTable shows payment_status + fulfillment_status badges (`tests/unit/components/admin/OrdersTable.test.tsx`)
- [ ] T027 [P] [US2] Unit test: OrdersTable disables fulfillment actions when payment_status != paid (`tests/unit/components/admin/OrdersTable.test.tsx`)
- [ ] T028 [P] [US2] Unit test: OrderDetailsDialog shows fulfillment timeline (`tests/unit/components/admin/OrderDetailsDialog.test.tsx`)
- [ ] T029 [P] [US2] Unit test: Fulfillment workflow validates transitions (`tests/unit/utils/fulfillment.test.ts`)
- [ ] T030 [P] [US2] Unit test: Tracking modal requires carrier + number for shipped (`tests/unit/components/admin/TrackingModal.test.tsx`)
- [ ] T031 [P] [US2] Integration test: Admin fulfillment workflow (`tests/integration/admin/fulfillment-workflow.test.tsx`)
- [ ] T032 [P] [US2] E2E test: Admin completes fulfillment workflow (`tests/e2e/order-history.spec.ts`)

### Implementation for User Story 2

- [ ] T033 [P] [US2] Update OrdersTable with dual status badge columns (`src/components/admin/OrdersTable.tsx`)
- [ ] T034 [P] [US2] Add fulfillment_status filter to OrdersTable (`src/components/admin/OrdersTable.tsx`)
- [ ] T035 [P] [US2] Create TrackingModal component for carrier + tracking input (`src/components/admin/TrackingModal.tsx`)
- [ ] T036 [P] [US2] Update OrderDetailsDialog with fulfillment timeline & actions (`src/components/admin/OrderDetailsDialog.tsx`)
- [ ] T037 [P] [US2] Create useFulfillment hook for admin actions (`src/hooks/useFulfillment.ts`)
- [ ] T038 [P] [US2] Add updateFulfillmentStatus API method (`src/services/api/orders.ts`)
- [ ] T039 [US2] Implement fulfillment transition validation in backend (Edge Function or DB function)
- [ ] T040 [US2] Add fulfillment timestamps auto-update (processed_at, packed_at, shipped_at, delivered_at)

**Checkpoint**: Admin sees dual badges, can execute full fulfillment workflow with tracking, timestamps recorded.

---

## Phase 5: User Story 3 - E2E Customer → Admin Flow (Priority: P2)

**Goal**: End-to-end validation: customer purchases → webhook creates order with correct statuses → admin processes → customer sees tracking.

**Independent Test**: Complete checkout in Stripe test mode → verify webhook → admin fulfills → customer sees tracking.

### Tests for User Story 3 (Write FIRST - Red Phase)

- [ ] T041 [P] [US3] E2E test: Full checkout → webhook → admin fulfillment → customer tracking (`tests/e2e/order-history.spec.ts`)
- [ ] T042 [P] [US3] Unit test: Webhook creates order with payment_status=paid, fulfillment_status=pending (`tests/unit/services/stripe-webhook.test.ts`)

### Implementation for User Story 3

- [ ] T043 [US3] Verify Stripe webhook creates order with correct initial statuses (payment_status="paid", fulfillment_status="pending")
- [ ] T044 [US3] Add webhook handling for expired/failed payments → payment_status="failed"
- [ ] T045 [US3] Add webhook handling for refunds → payment_status="refunded"/"partially_refunded"
- [ ] T046 [US3] Test complete flow end-to-end with Stripe test mode

**Checkpoint**: Full cycle works - customer buys, webhook confirms, admin fulfills, customer tracks.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements affecting multiple stories, validation, documentation

- [ ] T047 [P] Add order history link to customer account page (`src/pages/customer/Account.tsx`)
- [ ] T048 [P] Add loading skeletons for order list and details
- [ ] T049 [P] Add error boundaries and toast notifications for failed actions
- [ ] T050 [P] Update admin dashboard metrics to include fulfillment stats
- [ ] T051 [P] Run quickstart.md validation scenarios 1-10
- [ ] T052 [P] Add unit tests for edge cases (cancelled, refunded orders display)
- [ ] T053 Code cleanup and refactoring
- [ ] T054 Performance optimization (React.memo, useMemo, TanStack Query caching)
- [ ] T055 Security hardening (verify all admin actions check merchant_id)
- [ ] T056 Update README with order history + fulfillment feature docs
- [ ] T057 Update DESIGN.md if new UI patterns introduced
- [ ] T058 Run full verification: `pnpm run test:run && pnpm run lint && pnpm run format:check && pnpm run build`

---

## Dependencies & Execution Order

### Phase Dependencies

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Phase 1: Setup | None | Phase 2 |
| Phase 2: Foundational | Phase 1 | Phase 3, 4, 5 |
| Phase 3: US1 | Phase 2 | None (MVP) |
| Phase 4: US2 | Phase 2 | None (MVP) |
| Phase 5: US3 | Phase 3, 4 | None |
| Phase 6: Polish | Phase 3, 4, 5 | Deploy |

### User Story Dependencies

- **US1 (P1)**: Can start after Phase 2 - No dependencies on other stories
- **US2 (P1)**: Can start after Phase 2 - No dependencies on US1
- **US3 (P2)**: Requires US1 + US2 complete for full E2E test

### Within Each User Story

1. Tests (Red) → MUST FAIL before implementation
2. Types/Utils (parallel) → Models → Hooks → Components → Pages → Integration
3. Core implementation before polish
4. Story complete before moving to next priority

### Parallel Opportunities

- All Phase 1 tasks [P] can run in parallel
- All test tasks [P] within a user story can run in parallel
- All component/model tasks [P] within a user story can run in parallel
- US1 and US2 can be implemented in parallel by different developers after Phase 2

---

## Implementation Strategy

### MVP First (US1 + US2)

1. Complete Phase 1: Setup (types, migration, utils)
2. Complete Phase 2: Foundational (migration, webhook, RLS)
3. **Parallel**: 
   - Developer A: Phase 3 (US1 - Customer History)
   - Developer B: Phase 4 (US2 - Admin Fulfillment)
4. Complete Phase 5: US3 (E2E validation)
5. Complete Phase 6: Polish
6. **STOP and VALIDATE**: Run all quickstart scenarios

### Incremental Delivery

1. Setup + Foundational → Foundation ready
2. US1 → Test independently → Deploy preview (Customer MVP!)
3. US2 → Test independently → Deploy preview (Admin MVP!)
4. US3 → E2E test → Deploy preview (Full cycle!)
5. Polish → Production deploy

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story independently completable and testable
- **TDD MANDATORY**: Verify tests fail before implementing (Red-Green-Refactor)
- Commit after each task or logical group (conventional commits)
- Stop at any checkpoint to validate story independently
- Update memory (`claude-memory:structured-memory`) with decisions
- Verification before completion: tests + lint + build = pass