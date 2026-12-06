# Feature Specification: Customer Order History + Admin Order Fulfillment

**Feature Branch**: `003-customer-order-history`

**Created**: 2026-12-05

**Status**: Draft

**Input**: User description: "Historial de compra del comprador (no tiene uno) + problema con procesado de productos: no confirma que el producto esté pagado por el cliente ni aparece la parte de enviar productos y empaquetado"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Historial de compras como cliente (Priority: P1)

Un cliente autenticado accede a su historial de compras para ver sus órdenes pasadas, estado actual, detalles de productos y seguimiento de envíos.

**Why this priority**: Los clientes necesitan ver sus compras previas, rastrear envíos y consultar detalles de órdenes. Sin esto no hay experiencia post-compra completa.

**Independent Test**: Login como cliente → acceder a /orders o /account/orders → ver lista de sus órdenes con estado, fechas, totales → clic en orden → ver detalle con items, estado de pago, tracking de envío.

**Acceptance Scenarios**:

1. **Given** cliente autenticado en /orders, **When** carga la página, **Then** ve lista paginada de sus órdenes (más recientes primero) con: ID, fecha, total, estado, número de items
2. **Given** cliente con órdenes, **When** hace clic en "Ver detalles" de una orden, **Then** ve modal/drawer con: items (imagen, nombre, precio, cantidad), subtotal, impuestos, envío, total, estado de pago, dirección de envío
3. **Given** orden con estado "shipped" o "delivered", **When** ve detalles, **Then** ve número de tracking y enlace al transportista (si disponible)
4. **Given** orden con estado "delivered", **When** ve detalles, **Then** muestra "Entregado el [fecha]" con opción de valorar productos
5. **Given** cliente sin órdenes, **When** accede a /orders, **Then** ve estado vacío con CTA "Explorar productos" que lleva al catálogo
6. **Given** orden "cancelled" o "refunded", **When** ve detalles, **Then** muestra razón de cancelación/reembolso y fecha

---

### User Story 2 - Confirmación de pago y procesado en admin (Priority: P1)

Un comerciante ve claramente qué órdenes están pagadas (confirmadas por Stripe) y puede iniciar el procesado: preparar paquete, generar etiqueta, marcar como enviado con tracking.

**Why this priority**: El flujo actual no distingue visualmente órdenes pagadas vs pendientes de pago, y no hay workflow de fulfillment (empaquetado/envío). El comerciante necesita saber qué enviar y cuándo.

**Independent Test**: Login comerciante → /admin/orders → ve columna "Estado de pago" (Pagado/Pendiente/Reembolsado) + "Estado de fulfillment" (Procesando/Enviado/Entregado) → orden pagada → botón "Procesar" → "Empaquetar" → "Enviar con tracking" → "Marcar entregado".

**Acceptance Scenarios**:

1. **Given** comerciante en /admin/orders, **When** ve la lista, **Then** cada orden muestra: Estado de pago (badge: Pagado/Pendiente/Reembolsado/Parcial) y Estado de fulfillment (Procesando/Empaquetado/Enviado/Entregado)
2. **Given** orden con estado de pago "paid" (confirmado por Stripe webhook), **When** comerciante la ve, **Then** muestra badge verde "Pagado" y botón "Iniciar procesado" disponible
3. **Given** orden pagada en estado "pending" fulfillment, **When** comerciante hace clic "Iniciar procesado", **Then** estado fulfillment cambia a "processing" y muestra botón "Marcar empaquetado"
4. **Given** orden en fulfillment "processing", **When** comerciante hace clic "Marcar empaquetado", **Then** estado cambia a "packed" (empaquetado) y muestra botón "Enviar"
5. **Given** orden empaquetada ("packed"), **When** comerciante hace clic "Enviar", **Then** se abre modal para ingresar: transportista, número de tracking, URL de tracking → al guardar, estado fulfillment = "shipped"
4. **Given** orden "shipped" con tracking, **When** comerciante ve detalles, **Then** muestra número de tracking clickeable (abre URL transportista) y botón "Marcar entregado"
5. **Given** orden "shipped", **When** comerciante hace clic "Marcar entregado", **Then** estado fulfillment = "delivered" y registra fecha de entrega
6. **Given** orden con pago "pending" (Stripe no confirmó), **When** comerciante la ve, **Then** muestra badge amarillo "Pendiente de pago" y botones de fulfillment deshabilitados
7. **Given** orden con pago "refunded", **When** comerciante la ve, **Then** muestra badge rojo "Reembolsado" y fulfillment bloqueado

---

### User Story 3 - Flujo completo cliente → admin (Priority: P2)

El cliente compra → Stripe confirma pago → webhook crea orden con status "paid" + fulfillment "pending" → comerciante ve orden pagada → procesa → envía con tracking → cliente ve tracking en su historial.

**Why this priority**: End-to-end validation del ciclo completo de vida de la orden.

**Independent Test**: Compra completa en test mode → verificar webhook crea orden correctamente → comerciante procesa → cliente ve actualización en tiempo real (o tras refresh).

**Acceptance Scenarios**:

1. **Given** checkout completado en Stripe test, **When** webhook recibe evento, **Then** orden se crea con: payment_status = "paid", fulfillment_status = "pending"
2. **Given** orden creada por webhook, **When** comerciante recarga /admin/orders, **Then** ve la orden con badges correctos
3. **Given** comerciante envía con tracking, **When** cliente recarga /orders, **Then** ve número de tracking actualizado

---

## Requirements *(mandatory)*

### Functional Requirements

#### Customer Order History
- **FR-001**: System MUST provide authenticated customers a page at `/orders` showing their order history
- **FR-002**: System MUST display paginated list of customer orders with: order ID (short), date, total, payment status, fulfillment status, item count
- **FR-003**: System MUST allow customers to view order details: items (image, name, price, quantity), pricing breakdown, payment status, fulfillment status, shipping address, tracking info
- **FR-004**: System MUST show tracking number and carrier link when fulfillment status is "shipped" or "delivered"
- **FR-005**: System MUST show empty state with CTA to catalog when customer has no orders
- **FR-006**: System MUST restrict order history to authenticated customer's own orders only (RLS: customer_email = auth.email())

#### Admin Order Fulfillment
- **FR-007**: System MUST extend Order entity with `payment_status` enum: pending | paid | partially_refunded | refunded | failed
- **FR-008**: System MUST extend Order entity with `fulfillment_status` enum: pending | processing | packed | shipped | delivered | cancelled
- **FR-009**: System MUST add `tracking_number`, `tracking_carrier`, `tracking_url`, `shipped_at`, `delivered_at` fields to Order
- **FR-010**: System MUST display both payment_status and fulfillment_status badges in admin orders list
- **FR-011**: System MUST enable fulfillment actions only when payment_status = "paid"
- **FR-012**: System MUST provide fulfillment workflow: pending → processing → packed → shipped → delivered
- **FR-013**: System MUST require carrier + tracking number when marking as shipped
- **FR-014**: System MUST record timestamps for each fulfillment transition (processed_at, packed_at, shipped_at, delivered_at)
- **FR-015**: System MUST show fulfillment timeline in order details dialog
- **FR-016**: System MUST disable fulfillment actions for refunded/failed payment orders

#### Integration
- **FR-017**: System MUST update order payment_status to "paid" via Stripe webhook on checkout.session.completed
- **FR-018**: System MUST create order with payment_status="paid", fulfillment_status="pending" from webhook
- **FR-019**: System MUST sync payment_status from Stripe session on verify-checkout fallback

### Key Entities

- **Order** (extended): 
  - Existing: id, merchant_id, customer_email, items[], subtotal_cents, tax_cents, shipping_cents, total_cents, status, stripe_session_id, created_at, updated_at
  - New: payment_status (pending|paid|partially_refunded|refunded|failed), fulfillment_status (pending|processing|packed|shipped|delivered|cancelled), tracking_number, tracking_carrier, tracking_url, shipped_at, delivered_at, processed_at, packed_at

- **OrderStatus** (legacy, being replaced): pending | processing | shipped | delivered | cancelled | refunded
  - Note: payment_status + fulfillment_status replace single status field for clarity

- **FulfillmentAction**: Enum of valid transitions per current fulfillment_status

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Customer can access order history in under 2 seconds on 3G
- **SC-002**: Customer sees tracking info within 5 seconds of admin marking shipped
- **SC-003**: Admin can complete fulfillment workflow (paid → delivered) in under 2 minutes
- **SC-004**: 100% of Stripe paid orders show payment_status="paid" within 10 seconds of webhook
- **SC-005**: Zero orders with payment_status="pending" have fulfillment actions enabled
- **SC-006**: Customer order history shows only their orders (RLS verified)
- **SC-007**: Build + test + lint + deploy pipeline passes

---

## Assumptions

- Supabase RLS policies enforce customer_email = auth.email() for customer order access
- Stripe webhook (checkout.session.completed) is the source of truth for payment confirmation
- Single merchant per auth user (existing assumption)
- Tracking URL format: carrier-specific template (e.g., Correos: `https://www.correos.es/ssi/seguimiento/envio/{tracking}`)
- Fulfillment timeline timestamps stored in order row (no separate audit table for v1)
- Email notifications for status changes are out of scope (v2)
- Packing slip generation (PDF) is out of scope (v2)
- Multi-carrier integration: manual carrier selection + tracking input for v1
- Orders created via webhook have fulfillment_status="pending" by default
- Legacy `status` field kept for backward compatibility but derived from payment_status + fulfillment_status

---

## Clarifications

### Session 2026-12-05

- Q: ¿Reemplazamos el campo `status` actual (pending/processing/shipped/delivered/cancelled/refunded) por los dos nuevos campos payment_status + fulfillment_status, o los mantenemos ambos?
  - A: **Mantenemos ambos para compatibilidad**. `status` se deriva de payment_status + fulfillment_status: si payment_status != paid → status = payment_status; si payment_status = paid → status = fulfillment_status. Esto evita migración compleja.

- Q: ¿El historial de cliente está en `/orders` o `/account/orders`?
  - A: **`/orders`** (más directo, coincide con expectativa de usuario). `/account/orders` puede ser alias.

- Q: ¿Transportistas soportados v1?
  - A: **Manual input**: comerciante elige carrier de lista (Correos, MRW, Seur, DHL, UPS, Otro) e ingresa tracking number. URL se construye con template o se ingresa manual si "Otro".