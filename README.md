# E-Commerce Junior

Tienda online completa (mock-first, localStorage) construida como proyecto de portfolio de desarrollador frontend.

> **Demo en vivo:** [https://aplicacion-wine.vercel.app](https://aplicacion-wine.vercel.app)

---

## 🔗 Demo en Vivo

**🌐 [https://aplicacion-wine.vercel.app](https://aplicacion-wine.vercel.app)** (Vercel + SSL)

### Credenciales de prueba

| Rol | Email | Contraseña |
|-----|-------|------------|
| **Cliente** | `cliente1797109676432@example.com` | `ClientePass123!` |
| **Comerciante (Admin)** | `admin1797108606230@example.com` | `AdminPass123!` |

> El backend es mock-first con `localStorage` — cualquier email/contraseña válida funciona en modo demo.

---

## ✨ Características Principales

### 🛍️ Catálogo Público
- Grid de productos responsive con imágenes, precios y categorías
- Filtros: búsqueda por texto, categoría, rango de precio
- **Persistencia de carrito** en localStorage (Zustand + persist middleware)

### 🛒 Carrito Lateral (Drawer)
- Añadir/eliminar productos
- Modificar cantidades (+/−)
- Resumen: subtotal, impuestos, envío, total
- Checkout → simulación de pago (Stripe mock)

### 💳 Checkout (Modo Mock)
- Simulación de flujo de pago completo
- Página de éxito `/checkout/success`
- Orden creada en localStorage con `payment_status = pagado`

### 🔐 Autenticación
- Login / Cerrar sesión
- Roles: `cliente` | `merchant` (admin)
- Protección de rutas por rol

### 👨‍💼 Panel Admin (Merchant)
- **Órdenes**: Tabla con filtros por email, fecha y estado de envío
- **Fulfillment**: Cambiar estado de envío (Pendiente → Procesando → Empaquetado → Enviado → Entregado)
- **Tracking**: Seleccionar transportista (Correos, MRW, Seur, DHL, UPS, Otro) + número de seguimiento
- **Reembolsos**: Botón "Reembolsar" (solo visible si `payment_status = pagado`) → pasa a `Reembolsado` y `fulfillment_status = Cancelado`
- **Seguridad**: `applyFilters` impone `merchant_id` primero (protección contra IDOR)

### 📦 Historial de Órdenes (Cliente)
- Lista de órdenes con estado, fecha, total
- Detalle expandible: items, tracking, timeline de fulfillment

---

## 🧪 Testing

Resultado de la verificación final (`npm run verify`):

| Comando | Resultado |
|---------|-----------|
| `npm run test:run` | ✅ **149 tests pasando** (13 archivos) |
| `npm run lint` | ✅ Limpio (0 errores) |
| `npm run build` | ✅ Build de producción generado en `dist/` |

**Suites de test:**
- Product filters, cart store, hooks (useFulfillment, useOrders, useOrderDetails)
- Catalog flow, checkout flow (integración)
- OrderDetailDrawer, OrderHistory, TrackingModal
- Product form, router lazy loading
- App router

---

## 🏗️ Stack Tecnológico

| Capa | Tecnología | Versión | Propósito |
|------|------------|---------|-----------|
| **Frontend** | React + Vite | 19 / 8 | SPA moderna, HMR rápido |
| **Styling** | Tailwind CSS | v4 | Utility-first, OKLCH colors |
| **State (Client)** | Zustand + persist | 5 | Carrito, auth, UI global (localStorage) |
| **Forms** | React Hook Form + Zod | 7 / 4 | Validación tipada end-to-end |
| **Routing** | React Router | 7 | SPA routing, protected routes |
| **Payments** | Stripe (mock) | — | Simulación de checkout |
| **Charts** | Recharts | 3 | Dashboard analytics |
| **Testing (Unit)** | Vitest + React Testing Library | 2 / 16 | 149 tests pasando |
| **Testing (E2E)** | Playwright | 1.65 | Flujos críticos: checkout, login, admin CRUD |
| **Lint/Format** | ESLint + Prettier | 10 / 3 | Código consistente |
| **Deploy** | Vercel | — | Producción + SSL automático |

---

## 🚀 Ejecución Local

### Prerrequisitos
- Node.js 22+
- npm

### Instalación
```bash
# Clonar
git clone https://github.com/Michiisan/Proyecto-aplicacion.git
cd Proyecto-aplicacion

# Dependencias
npm install

# Variables de entorno (copia y rellena)
cp .env.example .env.local
```

### Desarrollo
```bash
npm run dev          # http://localhost:3000
npm run test:run     # Tests unitarios
npm run lint         # ESLint
npm run format       # Prettier
npm run build        # Build producción
npm run verify       # test:run + lint + format:check + build
```

### Variables de Entorno (`.env.local`)
```env
# Modo mock (localStorage, sin backend real)
VITE_MOCK_AUTH=true
VITE_MOCK_PRODUCTS=true
VITE_MOCK_CHECKOUT=true
```

---

## 📋 Decisiones Técnicas Clave

| Decisión | Justificación |
|----------|---------------|
| **Zustand + persist** | Simple, persist automático en localStorage, devtools |
| **Tailwind v4** | OKLCH colors, sin config file, dark mode nativo |
| **Mock-first (localStorage)** | Funciona sin backend, ideal para portfolio y demos |
| **Dual status de órdenes** | `payment_status` y `fulfillment_status` separados (flujo real de e-commerce) |
| **Seguridad IDOR** | `applyFilters` impone `merchant_id` primero; `customerEmail` es restricción adicional, no reemplazo |
| **TDD** | Test primero → código → refactor → verify → commit |

---

## 📸 Flujo Verificado (E2E Manual)

Todo ejecutado con Playwright contra `http://localhost:3000` y verificado por texto (sin capturas):

1. **Cliente** compra Camiseta Básica ($29,99) + Zapatillas Running ($89,99) = **$119,98**
2. **Vendedor** prepara el producto (Pendiente → Procesando → Empaquetado → Enviado)
3. **Vendedor** agrega tracking: Correos + `TRACK-ES-2026-0001`
4. **Vendedor** marca como **Entregado**
5. **Vendedor** hace **Reembolso** → `payment_status = Reembolsado`, `fulfillment_status = Cancelado`

---

## 🔗 Links Relevantes

| Recurso | URL |
|---------|-----|
| **Demo Live** | https://aplicacion-wine.vercel.app |
| **GitHub Repo** | https://github.com/Michiisan/Proyecto-aplicacion |
| **Vercel Project** | https://vercel.com/michiisan/aplicacion-wine |

---

## 👨‍💻 Autor

**Michii** — Junior Full-Stack Developer

- GitHub: [@Michiisan](https://github.com/Michiisan)
- LinkedIn: [Michii](https://linkedin.com/in/michii)
- Portfolio: [michii.dev](https://michii.dev)

---

## 📄 Licencia

MIT License — ver [LICENSE](LICENSE) para detalles.

---

> **Nota para reclutadores**: Este proyecto demuestra competencias en: React + TypeScript, state management (Zustand), testing (Vitest + Playwright), pagos simulados, deployment (Vercel + SSL), design system (Tailwind v4), y seguridad (protección contra IDOR). Código limpio, commits atómicos, 149 tests pasando, desplegado en producción.