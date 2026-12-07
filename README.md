# E-Commerce Analytics Dashboard

![CI](https://github.com/Michiisan/Proyecto-aplicacion/actions/workflows/ci.yml/badge.svg)
![CD](https://github.com/Michiisan/Proyecto-aplicacion/actions/workflows/cd.yml/badge.svg)
[![Deploy Status](https://img.shields.io/badge/deploy-vercel-000?logo=vercel)](https://ecommerce-analytics-dashboard-michiisan.vercel.app)
[![Tests](https://img.shields.io/badge/tests-230%20passing-brightgreen?logo=vitest)](https://github.com/Michiisan/Proyecto-aplicacion/actions)
[![TypeScript](https://img.shields.io/badge/TypeScript-strict-blue?logo=typescript)](https://www.typescriptlang.org/)
[![React](https://img.shields.io/badge/React-19-61dafb?logo=react)](https://react.dev/)
[![Tailwind](https://img.shields.io/badge/Tailwind-v4-38bdf8?logo=tailwindcss)](https://tailwindcss.com/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

> **Full-stack e-commerce application** built with modern React ecosystem. Features product catalog, persistent cart, Stripe checkout (test mode), admin panel with CRUD, authentication, and order history. Deployed on Vercel with CI/CD.

---

## 🔗 Demo en Vivo

**🌐 [https://aplicacion-wine.vercel.app](https://aplicacion-wine.vercel.app)**

### Credenciales de prueba

| Rol | Email | Contraseña |
|-----|-------|------------|
| **Cliente** | `demo@demo.com` | `demo1234` |
| **Comerciante (Admin)** | `merchant@test.com` | `merchant123` |

> *Cualquier email/contraseña válida (≥8 chars) funciona en modo demo gracias al mock de Supabase.*

---

## ✨ Características Principales

### 🛍️ Catálogo Público
- Grid de productos responsive con imágenes, precios, categorías
- Filtros: búsqueda por texto, categoría, rango de precio (slider)
- Paginación y ordenación
- **Persistencia de carrito** en localStorage (Zustand + persist middleware)

### 🛒 Carrito Lateral (Drawer)
- Añadir/eliminar productos
- Modificar cantidades (+/−)
- Resumen: subtotal, impuestos, envío, total
- Checkout button → redirige a Stripe Checkout (test mode)

### 💳 Checkout Stripe (Modo Test)
- Edge Function `create-checkout` crea sesión Stripe
- Página de éxito `/checkout/success` con verificación vía `verify-checkout`
- Webhook Stripe → crea orden en Supabase con idempotencia

### 🔐 Autenticación (Supabase Auth)
- Login / Registro / Recuperar contraseña
- Roles: `customer` | `merchant`
- Protección de rutas por rol (AdminLayout, CustomerLayout)
- Persistencia de sesión en localStorage

### 👨‍💼 Panel Admin (Merchant)
- **Productos**: CRUD completo (crear, editar, archivar) con formulario validado (Zod + React Hook Form)
- **Órdenes**: Tabla con filtros, paginación, detalle modal con tracking
- **Dashboard**: Métricas de ventas, órdenes recientes, gráficos (Recharts)

### 📦 Historial de Órdenes (Cliente)
- Lista de órdenes con estado, fecha, total
- Detalle expandible: items, tracking, timeline de fulfillment
- Mock de estados: `paid` → `fulfilled` → `shipped` → `delivered`

---

## 🏗️ Stack Tecnológico

| Capa | Tecnología | Versión | Propósito |
|------|------------|---------|-----------|
| **Frontend** | React + Vite | 18 / 5 | SPA moderna, HMR rápido |
| **Styling** | Tailwind CSS | v4 | Utility-first, OKLCH colors, CSS variables |
| **State (Client)** | Zustand + persist | 4 | Carrito, auth, UI global |
| **State (Server)** | TanStack Query | v5 | Caching, deduping, invalidation |
| **Forms** | React Hook Form + Zod | 7 / 3 | Validación tipada end-to-end |
| **Routing** | React Router | v6 | SPA routing, protected routes |
| **Auth/DB** | Supabase | 2 | Postgres, Auth, Edge Functions |
| **Payments** | Stripe | 16 | Checkout Sessions, Webhooks |
| **Charts** | Recharts | 2 | Dashboard analytics |
| **Testing (Unit)** | Vitest + RTL | 2 / 14 | 152 tests unitarios/integración |
| **Testing (E2E)** | Playwright | 1.47 | 78 tests E2E (3 navegadores) |
| **Lint/Format** | ESLint + Prettier | 9 / 3 | Código consistente |
| **Deploy** | Vercel | — | CI/CD, Edge Functions, SSL |

---

## 🏛️ Arquitectura

```
┌─────────────────────────────────────────────────────────────────┐
│                        VERCEL (Edge)                            │
│  ┌─────────────┐  ┌──────────────────┐  ┌─────────────────┐   │
│  │  Frontend   │  │  Edge Functions  │  │  Static Assets  │   │
│  │  (React)    │◄─►│  create-checkout │  │  (CDN Global)   │   │
│  └──────┬──────┘  │  verify-checkout │  └─────────────────┘   │
│         │         │  stripe-webhook  │                          │
└─────────┼─────────┴────────┬─────────┘                          │
          │                  │                                     │
          ▼                  ▼                                     │
┌─────────────────────────────────────────────────────────────────┐
│                      SUPABASE (Postgres)                        │
│  ┌──────────────┐ ┌─────────────┐ ┌────────────┐ ┌──────────┐  │
│  │  products    │ │   orders    │ │  profiles  │ │ analytics│  │
│  │  categories  │ │ order_items │ │  (auth)    │ │ _events  │  │
│  └──────────────┘ └─────────────┘ └────────────┘ └──────────┘  │
└─────────────────────────────────────────────────────────────────┘
          │
          ▼
┌─────────────────────────────────────────────────────────────────┐
│                       STRIPE (Payments)                         │
│  Checkout Sessions • Webhooks • Test Cards (4242 4242 4242 4242)│
└─────────────────────────────────────────────────────────────────┘
```

### Flujo de Datos Clave

1. **Catálogo**: `useProducts` (TanStack Query) → `GET /rest/v1/products` (Supabase)
2. **Carrito**: `useCartStore` (Zustand persist) → localStorage → UI reactiva
3. **Checkout**: Botón → `POST /functions/v1/create-checkout` → Stripe Session → Redirect
4. **Webhook**: Stripe → `POST /functions/v1/stripe-webhook` → Upsert order (idempotent by `stripe_session_id`)
5. **Admin CRUD**: Mutations (TanStack Query) → `PATCH/POST/DELETE /rest/v1/products` → Invalidate queries

---

## 🧪 Testing

### Unit & Integration (Vitest + React Testing Library)
```bash
pnpm test:run        # 152 tests passing
pnpm test:coverage   # Coverage report
```

**Cobertura**: Stores (Zustand), Hooks (useAuth, useCart, useProducts), Utils (validation, formatting, tracking), Components (Button, Input, Select, Modal, ProductCard, CartDrawer, ProductForm)

### E2E (Playwright)
```bash
pnpm test:e2e        # 78 tests passing (chromium, mobile-chrome, mobile-safari)
pnpm test:e2e:ui     # Modo interactivo
```

**Flujos cubiertos**:
- Catálogo: carga, filtros, búsqueda, precio, add-to-cart, persistencia
- Checkout: multi-item, redirect Stripe, success page, carrito vacío
- Admin: login, CRUD productos, navegación, archivado
- Auth: login, registro, protección de rutas
- Console errors: 0 critical errors en todos los flujos

---

## 🚀 Ejecución Local

### Prerrequisitos
- Node.js 22+ (LTS)
- pnpm 9+
- Cuenta Supabase (gratis) + Stripe (test mode)

### Instalación
```bash
# Clonar
git clone https://github.com/Michiisan/Proyecto-aplicacion.git
cd Proyecto-aplicacion

# Dependencias
pnpm install

# Variables de entorno (copia y rellena)
cp .env.example .env.local
```

### Variables de Entorno (`.env.local`)
```env
# Supabase
VITE_SUPABASE_URL=https://tu-proyecto.supabase.co
VITE_SUPABASE_ANON_KEY=tu-anon-key

# Stripe
VITE_STRIPE_PUBLISHABLE_KEY=pk_test_tu-clave

# App
VITE_APP_URL=http://localhost:5173
```

### Supabase Setup (SQL en `supabase/migrations/`)
1. Crear proyecto en [supabase.com](https://supabase.com)
2. Ejecutar migraciones en SQL Editor (orden cronológico)
3. Habilitar Auth → Email/Password
4. Configurar Edge Functions (`create-checkout`, `verify-checkout`, `stripe-webhook`)

### Stripe Setup
1. Cuenta en [stripe.com](https://stripe.com) (modo test)
2. Clave publicable → `VITE_STRIPE_PUBLISHABLE_KEY`
3. Webhook endpoint: `https://tu-proyecto.supabase.co/functions/v1/stripe-webhook`
4. Eventos: `checkout.session.completed`

### Desarrollo
```bash
pnpm dev          # http://localhost:5173
pnpm test         # Vitest watch mode
pnpm test:e2e     # Playwright (requiere pnpm dev en otra terminal)
pnpm lint         # ESLint
pnpm format       # Prettier
pnpm build        # Build producción
pnpm verify       # test:run + lint + build (pre-commit)
```

---

## 📁 Estructura del Proyecto

```
├── .claude/              # Configuración Claude Code (hooks, skills, memory)
├── .specify/             # Spec Kit (specs, plans, tasks)
├── specs/                # Especificaciones por feature (spec.md, plan.md, tasks.md)
├── src/
│   ├── components/       # Componentes UI (impeccable design system)
│   │   ├── admin/        # OrdersTable, ProductForm, TrackingModal
│   │   ├── catalog/      # ProductGrid, ProductCard, ProductFilters
│   │   ├── customer/     # OrderDetailDrawer, OrderHistory
│   │   ├── dashboard/    # Charts, DateRangePicker, RecentOrdersTable
│   │   ├── layout/       # Header, Sidebar, AdminLayout, CustomerLayout
│   │   └── ui/           # Button, Input, Select, Modal, Toast, Drawer...
│   ├── hooks/            # Custom hooks (useAuth, useCart, useProducts...)
│   ├── pages/            # Page components (Home, Catalog, Cart, Checkout...)
│   ├── services/         # API clients (Supabase, Stripe mock)
│   ├── stores/           # Zustand stores (cart, auth, products)
│   ├── types/            # TypeScript interfaces
│   ├── utils/            # Helpers (validation, formatting, tracking, fulfillment)
│   └── styles/           # CSS variables (OKLCH), globals, Tailwind v4 import
├── supabase/
│   ├── functions/        # Edge Functions (Deno)
│   └── migrations/       # SQL migrations
├── tests/
│   ├── unit/             # Vitest + RTL
│   ├── integration/      # Integración stores/hooks
│   └── e2e/              # Playwright specs
├── vercel.json           # Vercel config (rewrites, headers, functions)
├── DESIGN.md             # Design system (generado por Impeccable)
└── README.md             # Este archivo
```

---

## ⚙️ Configuración Vercel (`vercel.json`)

```json
{
  "buildCommand": "pnpm run build",
  "outputDirectory": "dist",
  "framework": "vite",
  "rewrites": [
    { "source": "/(.*)", "destination": "/index.html" }
  ],
  "headers": [
    { "source": "/(.*)", "headers": [
      { "key": "X-Content-Type-Options", "value": "nosniff" },
      { "key": "X-Frame-Options", "value": "DENY" },
      { "key": "Referrer-Policy", "value": "strict-origin-when-cross-origin" }
    ]},
    { "source": "/assets/(.*)", "headers": [
      { "key": "Cache-Control", "value": "public, max-age=31536000, immutable" }
    ]}
  ],
  "functions": {
    "supabase/functions/**/*.ts": {
      "runtime": "edge",
      "maxDuration": 30
    }
  }
}
```

---

## 🎨 Design System (Impeccable)

- **Colores**: OKLCH para uniformidad perceptual (`--color-primary: oklch(0.55 0.18 260)`)
- **Espaciado**: Escala `--space-1` a `--space-6` (0.25rem – 2rem)
- **Tipografía**: System UI stack, escala `--text-xs` a `--text-2xl`
- **Radio/Bordes**: `--radius-sm/md/lg`, `--color-border`
- **Sombras**: `--shadow-sm/md/lg` con OKLCH alpha
- **Dark Mode**: Automático vía `@media (prefers-color-scheme: dark)`
- **Componentes**: Button (5 variants), Input, Select, Modal, Drawer, Toast, Table, Card, Badge, Spinner

Ver `DESIGN.md` para tokens completos y guía de uso.

---

## 📋 Decisiones Técnicas Clave

| Decisión | Justificación |
|----------|---------------|
| **Zustand + persist** | Simple, sin boilerplate, persist automático en localStorage, devtools |
| **TanStack Query v5** | Server state separado, caching inteligente, deduping, invalidation |
| **TDD obligatorio** | Spec Kit → tests first → implement → refactor → verify (152 unit + 78 E2E) |
| **Tailwind v4 + CSS vars** | OKLCH colors, sin config file, mejor DX, dark mode nativo |
| **Supabase Edge Functions** | Deno runtime, cerca del usuario, sin cold starts en Vercel |
| **Stripe Checkout (no Elements)** | Menos PCI scope, UX probada, webhook idempotente |
| **Playwright 3 navegadores** | Chrome, Mobile Chrome, Mobile Safari = cobertura real |
| **Spec Kit (spec→plan→tasks)** | Trazabilidad requirements→code, decisiones documentadas |

---

## 📸 Capturas de Pantalla

| Home / Catálogo | Carrito Lateral | Checkout Stripe |
|-----------------|-----------------|-----------------|
| ![Home](docs/screens/home.png) | ![Cart](docs/screens/cart.png) | ![Checkout](docs/screens/checkout.png) |

| Admin Productos | Admin Órdenes | Dashboard |
|-----------------|---------------|-----------|
| ![Admin Products](docs/screens/admin-products.png) | ![Admin Orders](docs/screens/admin-orders.png) | ![Dashboard](docs/screens/dashboard.png) |

| Mobile Catálogo | Mobile Carrito | Historial Órdenes |
|-----------------|----------------|-------------------|
| ![Mobile Catalog](docs/screens/mobile-catalog.png) | ![Mobile Cart](docs/screens/mobile-cart.png) | ![Order History](docs/screens/order-history.png) |

> **Generar capturas**: `pnpm test:e2e -- --update-snapshots` (Playwright captura en `tests/e2e/snapshots/`)

---

## 🗺️ Roadmap / Próximos Pasos

- [ ] **Backend real**: Migrar mocks a Supabase real (RLS policies, triggers)
- [ ] **PWA**: Service Worker, manifest, offline support, install prompt
- [ ] **WebSockets**: Notificaciones tiempo real (Supabase Realtime) para tracking
- [ ] **i18n**: React i18next (ES/EN), detección de locale
- [ ] **Testing visual**: Chromatic / Playwright visual regression
- [ ] **Observabilidad**: Vercel Custom Metrics (orders, revenue, conversion)
- [ ] **SEO**: Meta tags dinámicos, sitemap, structured data (Product, Offer)
- [ ] **Accesibilidad**: Auditoría WCAG 2.2 AA completa (axe-core en CI)
- [ ] **Analytics**: Eventos GA4/Plausible + dashboard admin mejorado

---

## 📚 Documentación Adicional

- [`DESIGN.md`](DESIGN.md) — Design system completo (colores, spacing, componentes)
- [`specs/`](specs/) — Specs, planes y tasks por feature (Spec Kit)
- [`docs/PROJECT_LEARNINGS.md`](docs/PROJECT_LEARNINGS.md) — Lecciones aprendidas, decisiones, errores
- [`CLAUDE.md`](CLAUDE.md) — Instrucciones para Claude Code (stack, reglas, skills, MCP)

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

> **Nota para reclutadores**: Este proyecto demuestra competencias en: React 18 + TypeScript strict, state management (Zustand, TanStack Query), testing (TDD, Vitest, Playwright), backend-as-a-service (Supabase), pagos (Stripe), deployment (Vercel), design systems (Tailwind v4, OKLCH), y espec-driven development (Spec Kit). Código limpio, commits atómicos, 230 tests pasando.