# Feature Specification: E-commerce Analytics Dashboard

**Feature Branch**: `001-e-commerce-analytics`

**Created**: 2026-11-30

**Status**: Draft

**Input**: User description: "E-commerce Analytics Dashboard para comerciantes: catálogo productos, carrito persistente (Zustand+localStorage), admin panel CRUD (Supabase), checkout Stripe test, merchant dashboard con funnel conversión + KPIs financieros (Recharts), auth Supabase, deploy Vercel dominio propio. Usuario objetivo: comerciante que quiere ver su negocio en tiempo real sin saber programar."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Catálogo y compra como cliente (Priority: P1)

Un cliente visita la tienda, navega por el catálogo de productos, filtra y busca, añade productos al carrito, y completa el checkout con Stripe test mode.

**Why this priority**: Es el flujo principal que genera ingresos. Sin esto no hay e-commerce.

**Independent Test**: Se puede probar completo navegando como usuario anónimo: ver productos → añadir al carrito → checkout → confirmación de orden.

**Acceptance Scenarios**:

1. **Given** la página principal carga, **When** el usuario ve la lista de productos, **Then** ve nombre, precio, imagen y botón "Añadir al carrito" para cada producto
2. **Given** hay productos en el catálogo, **When** el usuario usa filtros (categoría, precio, búsqueda), **Then** la lista se actualiza mostrando solo productos que coinciden
3. **Given** un producto en el catálogo, **When** el usuario hace clic en "Añadir al carrito", **Then** el carrito muestra el producto con cantidad 1 y el total se actualiza
4. **Given** productos en el carrito, **When** el usuario modifica cantidades o elimina items, **Then** el carrito se actualiza y persiste en localStorage
5. **Given** carrito con items, **When** el usuario inicia checkout, **Then** es redirigido a Stripe Checkout (test mode) y al completar ve confirmación de orden

---

### User Story 2 - Gestión de productos como comerciante (Priority: P1)

Un comerciante autenticado accede al panel admin y gestiona su catálogo: crea, edita, elimina y organiza productos.

**Why this priority**: El comerciante necesita controlar su inventario sin saber programar. Es el valor core del dashboard.

**Independent Test**: Login como comerciante → acceder a /admin → CRUD completo de productos → cambios reflejados en catálogo público.

**Acceptance Scenarios**:

1. **Given** comerciante autenticado en /admin, **When** ve la lista de productos, **Then** ve tabla con nombre, precio, stock, categoría, estado y acciones
2. **Given** en /admin/products, **When** hace clic "Nuevo producto" y completa formulario, **Then** el producto aparece en la lista y en el catálogo público
3. **Given** un producto existente, **When** edita precio/stock/imagen y guarda, **Then** los cambios se reflejan inmediatamente en catálogo público
4. **Given** un producto, **When** lo elimina, **Then** desaparece del catálogo público y del admin (soft delete preferido)

---

### User Story 3 - Dashboard de métricas en tiempo real (Priority: P1)

Un comerciante ve su dashboard principal con KPIs financieros, funnel de conversión y actividad reciente sin configuración técnica.

**Why this priority**: El objetivo principal del proyecto: "ver su negocio en tiempo real sin saber programar".

**Independent Test**: Login comerciante → /dashboard → ve KPIs (ventas totales, órdenes, ticket promedio, conversión), gráfico de funnel, últimas 5 órdenes.

**Acceptance Scenarios**:

1. **Given** comerciante en /dashboard, **When** carga la página, **Then** ve 4 KPIs cards: Ventas Totales, Órdenes, Ticket Promedio, Tasa Conversión
2. **Given** datos de órdenes, **When** ve el funnel de conversión, **Then** ve etapas: Visitantes → Carrito → Checkout → Compra con porcentajes
3. **Given** actividad reciente, **When** ve la tabla de últimas órdenes, **Then** ve: ID, cliente, total, estado, fecha (últimas 5)
4. **Given** datos históricos, **When** selecciona rango de fechas, **Then** KPIs y gráficos se actualizan al rango seleccionado

---

### User Story 4 - Autenticación y roles (Priority: P2)

Sistema de auth con Supabase: registro, login, logout, recuperación de contraseña. Dos roles: cliente y comerciante.

**Why this priority**: Requerido para separar vista cliente vs admin, y para que comerciante vea solo SU data.

**Independent Test**: Registro nuevo usuario → login → acceso según rol → logout → recuperación password.

**Acceptance Scenarios**:

1. **Given** usuario nuevo, **When** se registra con email/password, **Then** recibe email verificación y al confirmar puede loguearse
2. **Given** comerciante registrado, **When** accede a /admin, **Then** ve panel admin (cliente ve 403 o redirect)
3. **Given** sesión expirada, **When** intenta acción protegida, **Then** redirige a login con return URL

---

### User Story 5 - Deploy y dominio real (Priority: P2)

Aplicación deployada en Vercel con dominio propio, SSL automático, y CI/CD configurado.

**Why this priority**: Portfolio-ready. Diferenciador clave para junior dev: "deploy real con dominio + SSL".

**Independent Test**: Acceso a dominio propio → HTTPS válido → todas las funcionalidades operativas.

**Acceptance Scenarios**:

1. **Given** push a main, **When** Vercel deploya, **Then** build pasa (tests + lint + build) y sitio actualizado
2. **Given** dominio configurado, **When** accede a https://midominio.com, **Then** certificado SSL válido y app carga
3. **Given** cambio en código, **When** merge a main, **Then** deploy automático en <3 min

---

### Edge Cases

- Carrito vacío: checkout deshabilitado con mensaje claro
- Producto sin stock: no se puede añadir al carrito, muestra "Agotado"
- Imagen de producto falla: placeholder automático
- Stripe test mode: tarjetas de prueba documentadas (4242 4242 4242 4242)
- Comerciante sin productos: dashboard muestra estado vacío con CTA "Añadir primer producto"
- Network error en Supabase: toast de error + retry automático
- Sesión expirada mid-checkout: guardar carrito, login, restaurar checkout

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST display a product catalog with name, price, image, category, and stock status
- **FR-002**: System MUST allow clients to filter products by category, price range, and search by name
- **FR-003**: System MUST provide a persistent shopping cart using Zustand + localStorage that survives browser sessions
- **FR-004**: System MUST allow clients to add, remove, and update quantities in the cart
- **FR-005**: System MUST integrate Stripe Checkout (test mode) for payment processing
- **FR-006**: System MUST create orders in Supabase upon successful payment with: items, total, customer email, status
- **FR-007**: System MUST provide merchant authentication via Supabase Auth (email/password + email verification)
- **FR-008**: System MUST enforce role-based access: merchants see /admin and /dashboard, clients see only storefront
- **FR-009**: System MUST allow merchants to CRUD products (name, description, price, stock, category, images, active status)
- **FR-010**: System MUST display merchant dashboard with 4 KPIs: Total Revenue, Order Count, Average Order Value, Conversion Rate
- **FR-011**: System MUST display conversion funnel: Visitors → Cart Additions → Checkout Started → Purchases
- **FR-012**: System MUST display recent orders table with pagination (last 5 on dashboard, full list in /admin/orders)
- **FR-013**: System MUST allow date range filtering on dashboard metrics
- **FR-014**: System MUST use Recharts for all dashboard visualizations (KPIs trend, funnel, revenue over time)
- **FR-015**: System MUST deploy to Vercel with custom domain and automatic SSL
- **FR-016**: System MUST run CI/CD pipeline on push: tests + lint + build + deploy
- **FR-017**: System MUST persist cart in localStorage with 30-day expiry
- **FR-018**: System MUST handle soft delete for products (archived, not hard deleted)
- **FR-019**: System MUST provide password reset flow via Supabase Auth
- **FR-020**: System MUST show loading states and error toasts for all async operations

### Key Entities

- **Product**: Represents a sellable item. Attributes: id, name, description, price (cents), stock, category, images[], active, created_at, updated_at, merchant_id
- **Order**: Represents a completed purchase. Attributes: id, customer_email, items[], subtotal, tax, shipping, total, status, stripe_session_id, created_at
- **CartItem**: Client-side only. Attributes: product_id, name, price, quantity, image
- **Merchant**: Authenticated user with role=merchant. Attributes: id, email, business_name, created_at
- **Customer**: Authenticated or guest user with role=client. Attributes: id, email, created_at

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Client can browse catalog, add to cart, and complete checkout in under 3 minutes
- **SC-002**: Merchant can create a new product and see it live in catalog in under 2 minutes
- **SC-003**: Dashboard loads KPIs and charts in under 2 seconds on 3G connection
- **SC-004**: 95% of test transactions complete successfully in Stripe test mode
- **SC-005**: Build + test + lint + deploy pipeline completes in under 3 minutes
- **SC-006**: Custom domain serves HTTPS with valid certificate (SSL Labs A+ rating)
- **SC-007**: Cart persists across browser close/reopen for 30 days
- **SC-008**: Conversion funnel accurately reflects real user journey data
- **SC-009**: Zero TypeScript errors, zero ESLint warnings, 100% Prettier compliance
- **SC-010**: Test coverage >80% on business logic (cart, orders, auth, products)

## Assumptions

- Target users: Comerciantes no técnicos (pyme, emprendedores) y sus clientes
- Scope v1: Solo productos físicos simples (sin variantes, suscripciones, bundles)
- Supabase free tier sufficient for development y demo (500MB DB, 2GB bandwidth)
- Stripe test mode only - no real payments en v1
- Vercel hobby plan para deploy (incluye custom domain + SSL)
- Imágenes de productos: URLs externas (placeholder) v1, Supabase Storage v2
- Single merchant por instancia (multi-tenant v2)
- Español como idioma principal, i18n structure ready
- Navegadores modernos (últimas 2 versiones Chrome/Firefox/Safari/Edge)
- No SSR requerido - SPA con Vite (SEO no crítico para dashboard privado)