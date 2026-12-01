# Feature Specification: Admin Panel CRUD

**Feature Branch**: `002-admin-panel-crud`

**Created**: 2026-12-01

**Status**: Draft

**Input**: User description: "Admin Panel CRUD para merchant: gestión productos (crear/editar/eliminar/archivar), gestión pedidos (ver/actualizar estado), dashboard métricas (Recharts: revenue, orders, AOV, conversion rate, funnel)"

## User Scenarios & Testing

### User Story 1 - Product Management (Priority: P1)

A merchant can manage their product catalog: create new products, edit existing ones, archive/restore, and delete permanently. This is the core inventory management capability.

**Why this priority**: Products are the foundation of the e-commerce business. Without product management, merchants cannot sell anything. This delivers immediate value as a standalone feature.

**Independent Test**: Can be fully tested by logging in as a merchant, navigating to /admin/products, and performing CRUD operations on products. Delivers a complete product management interface.

**Acceptance Scenarios**:

1. **Given** a logged-in merchant on the admin products page, **When** they click "Nuevo producto" and fill the form with valid data, **Then** the product is created and appears in the product list
2. **Given** a product in the list, **When** the merchant clicks "Editar" and modifies fields, **Then** changes are saved and reflected in the list
3. **Given** a product in the list, **When** the merchant clicks "Archivar", **Then** the product is hidden from the public catalog but remains in admin with "Archivado" badge
4. **Given** an archived product, **When** the merchant clicks "Restaurar", **Then** the product becomes active and visible in the public catalog again
5. **Given** a product in the list, **When** the merchant clicks "Eliminar" and confirms, **Then** the product is permanently removed
6. **Given** the product list, **When** the merchant uses search/filter/sort, **Then** the list updates accordingly

---

### User Story 2 - Order Management (Priority: P2)

A merchant can view all orders, see order details, and update order status (pending → processing → shipped → delivered / cancelled). This enables fulfillment workflow.

**Why this priority**: After products are sold, merchants need to manage fulfillment. This story depends on orders existing (from User Story 1's checkout), but can be tested with seed data independently.

**Independent Test**: Can be fully tested by navigating to /admin/orders with seed orders, viewing details, and changing statuses. Delivers complete order management interface.

**Acceptance Scenarios**:

1. **Given** a logged-in merchant on the admin orders page, **When** the page loads, **Then** they see a paginated list of all their orders with key info (ID, customer, total, status, date)
2. **Given** an order in the list, **When** the merchant clicks "Ver detalles", **Then** a modal/drawer shows full order info (items, shipping address, payment info, timeline)
3. **Given** an order with status "pending", **When** the merchant changes status to "processing", **Then** the status updates and timestamp is recorded
4. **Given** an order with status "processing", **When** the merchant changes status to "shipped" with tracking number, **Then** the status updates and tracking is saved
5. **Given** an order, **When** the merchant changes status to "cancelled", **Then** the order is marked cancelled and inventory is restored (if applicable)
6. **Given** the orders list, **When** the merchant filters by status/date range/customer, **Then** the list updates accordingly

---

### User Story 3 - Analytics Dashboard (Priority: P3)

A merchant sees real-time business metrics: revenue, order count, average order value, conversion rate, and a conversion funnel visualization using Recharts.

**Why this priority**: Analytics provide business insight but are not blocking for core operations. This is a "nice to have" that adds significant portfolio value.

**Independent Test**: Can be fully tested by navigating to /admin/dashboard with seed data. Charts render with mock data, showing KPIs and funnel. Delivers visual analytics interface.

**Acceptance Scenarios**:

1. **Given** a logged-in merchant on the admin dashboard, **When** the page loads, **Then** they see 4 KPI cards: Total Revenue, Total Orders, Average Order Value, Conversion Rate
2. **Given** the dashboard, **When** the merchant selects a date range (7d, 30d, 90d, custom), **Then** all metrics and charts update to reflect that range
3. **Given** the dashboard, **When** the merchant views the funnel chart, **Then** they see 4 stages: Visitors → Cart Additions → Checkout Started → Purchases with counts and conversion percentages
4. **Given** the dashboard, **When** the merchant views the revenue trend chart, **Then** they see a line chart of daily revenue over the selected period
5. **Given** the dashboard, **When** there is no data for the period, **Then** empty states are shown with helpful messages

---

### Edge Cases

- What happens when a merchant tries to create a product with duplicate SKU? → Show validation error inline
- What happens when editing a product that was deleted by another admin? → Show "not found" toast, refresh list
- What happens when changing order status to an invalid transition (e.g., delivered → pending)? → Prevent with UI disabling, show toast
- What happens when Supabase is unreachable? → Show offline banner, queue mutations for retry
- What happens when a merchant has 10,000+ products? → Pagination, virtual scrolling, server-side search
- What happens when date range has no orders? → Show zero states, not broken charts
- How does system handle concurrent edits to same product? → Last-write-wins with toast notification

## Requirements

### Functional Requirements

- **FR-001**: System MUST allow merchants to create products with name, description, price, stock, category, and multiple images
- **FR-002**: System MUST allow merchants to edit all product fields including images
- **FR-003**: System MUST allow merchants to archive products (soft delete) hiding them from public catalog
- **FR-004**: System MUST allow merchants to restore archived products
- **FR-005**: System MUST allow merchants to permanently delete products with confirmation
- **FR-006**: System MUST provide search, filter by category, filter by status (active/archived), and sort (name, price, date) on product list
- **FR-007**: System MUST display paginated order list with customer email, total, status, and creation date
- **FR-008**: System MUST allow viewing complete order details including items, shipping info, and payment status
- **FR-009**: System MUST allow merchants to update order status through defined workflow: pending → processing → shipped → delivered / cancelled
- **FR-010**: System MUST require tracking number when marking order as shipped
- **FR-011**: System MUST display 4 KPI cards: Revenue, Orders, AOV, Conversion Rate with period comparison
- **FR-012**: System MUST display a conversion funnel chart with 4 stages (Visitors, Cart Additions, Checkout Started, Purchases)
- **FR-013**: System MUST display a revenue trend line chart (daily granularity)
- **FR-014**: System MUST allow date range selection (presets: 7d, 30d, 90d, custom) for all metrics
- **FR-015**: System MUST restrict admin routes to authenticated merchants only (role-based access)
- **FR-016**: System MUST show loading skeletons while fetching data
- **FR-017**: System MUST show empty states with helpful CTAs when no data exists
- **FR-018**: System MUST provide toast notifications for all mutations (success/error)

### Key Entities

- **Product**: Represents a sellable item. Attributes: id, merchant_id, name, description, price_cents, stock, category, images[], active, archived, created_at, updated_at
- **Order**: Represents a customer purchase. Attributes: id, merchant_id, customer_email, items[], subtotal_cents, tax_cents, shipping_cents, total_cents, status, stripe_session_id, created_at, updated_at
- **OrderStatus**: Enum: pending | processing | shipped | delivered | cancelled
- **DashboardMetrics**: Aggregated KPIs for a date range. Attributes: total_revenue_cents, order_count, avg_order_value_cents, conversion_rate
- **FunnelData**: Conversion funnel stages. Attributes: stage (visitors|cart_additions|checkout_started|purchases), count, percentage

## Success Criteria

### Measurable Outcomes

- **SC-001**: Merchant can create a complete product in under 2 minutes
- **SC-002**: Merchant can update order status in under 30 seconds
- **SC-003**: Dashboard loads and renders all charts in under 3 seconds on 3G connection
- **SC-004**: 95% of merchants successfully complete product creation on first attempt without errors
- **SC-005**: Zero data loss when archiving/restoring products
- **SC-006**: Order status transitions follow valid workflow 100% of the time (invalid transitions prevented)

## Assumptions

- Merchant authentication is already implemented (Supabase Auth with role claim)
- Products API, Orders API, and Stripe API from User Story 1 are available
- Recharts library is the chosen visualization library (already in package.json)
- Date-fns or similar for date formatting is available
- Admin panel uses the same design system (Tailwind v4 + CSS variables) as public site
- Initial data seeding for testing is handled via Supabase SQL or seed scripts
- Mobile-responsive admin is desired but desktop-first is acceptable for MVP
- Real-time updates (Supabase Realtime) are out of scope for v1; manual refresh is acceptable
- Export to CSV/PDF for orders/products is out of scope for v1
- Multi-merchant (marketplace) vs single-merchant: assuming single-merchant per auth user
- Inventory deduction on order placement is handled by checkout flow (User Story 1)
- Image uploads: assuming Supabase Storage or external CDN (not implemented in this spec)

## Clarifications

### Session 2026-12-01

- Q: ¿El admin panel es para un solo merchant por usuario o un marketplace multi-merchant? → A: **Single-merchant per user** (Option A). Cada usuario autenticado = un merchant. RLS: `merchant_id = auth.uid()`.