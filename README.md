# E-commerce Analytics Dashboard

> **Proyecto Junior Portfolio** — E-commerce completo con panel admin, dashboard analytics en tiempo real y checkout Stripe. Deployado en Vercel con dominio propio + SSL.

[![Deployed on Vercel](https://img.shields.io/badge/Deployed%20on-Vercel-000?logo=vercel)](https://vercel.com)
[![React 19](https://img.shields.io/badge/React-19-61DAFB?logo=react)](https://react.dev)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.7-3178C6?logo=typescript)](https://typescriptlang.org)
[![Tailwind CSS v4](https://img.shields.io/badge/Tailwind_CSS-v4-06B6D4?logo=tailwindcss)](https://tailwindcss.com)
[![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?logo=supabase)](https://supabase.com)
[![Stripe](https://img.shields.io/badge/Stripe-Payments-635BFF?logo=stripe)](https://stripe.com)

---

## 🚀 Demo en vivo

| Ambiente | URL |
|----------|-----|
| **Production** | **https://ecommerce-analytics-dashboard-michiisan.vercel.app** |
| **Preview (PRs)** | `https://ecommerce-analytics-dashboard-git-<branch>.vercel.app` |

---

## ✨ Features implementadas

### 🛍️ Cliente (User Story 1)
- Catálogo de productos con filtros (categoría, precio, búsqueda, ordenación)
- Carrito persistente (localStorage + Zustand)
- Checkout con Stripe test mode
- Página de éxito con verificación de sesión y creación de orden

### 👨‍💼 Panel Admin (User Story 2)
- **CRUD Productos**: Tabla con paginación, ordenación, modal crear/editar, soft delete + restore
- **Gestión Órdenes**: Tabla con badges de estado, filtros, vista detalle
- **Realtime**: Suscripción a cambios → toast + invalidación queries
- Rutas protegidas por rol `merchant`

### 📊 Dashboard Analytics (User Story 3)
- **KPIs**: Revenue total, Órdenes, AOV, Tasa conversión (con comparación período anterior)
- **Funnel de conversión**: Visitantes → Carrito → Checkout → Compra (4 etapas)
- **Gráfico Revenue**: AreaChart daily con gradiente, responsive, dark mode
- **Órdenes recientes**: Top 5 con email, total, estado, fecha
- **DateRangePicker**: Presets (7d, 30d, 90d, custom) + sync con URL
- **Endpoint unificado**: 1 llamada API → métricas, funnel, revenue trend, órdenes recientes

### 🔐 Autenticación (User Story 4)
- Registro con selección de rol (client/merchant)
- Login con remember me
- Protección de rutas (cliente/admin)
- Reset password (email + token)

### 📦 Tracking Analytics Client-side
- `page_view` en navegación
- `add_to_cart`, `remove_from_cart` en carrito
- `checkout_start` al iniciar Stripe
- `purchase` en orden confirmada
- Todo en `analytics_events` table (RLS por merchant)

---

## 🛠 Stack tecnológico (2026)

| Capa | Tecnología |
|------|------------|
| **Frontend** | React 19 + Vite 8 + TypeScript 5.7 |
| **Styling** | Tailwind CSS v4 (OKLCH design tokens) |
| **State** | Zustand + persist (cart, auth) / TanStack Query v5 (server state) |
| **Forms** | React Hook Form + Zod |
| **Charts** | Recharts 3 (CSS variables OKLCH) |
| **Backend** | Supabase (PostgreSQL + Auth + Realtime + Edge Functions) |
| **Payments** | Stripe Checkout (test mode) |
| **Testing** | Vitest + React Testing Library + Playwright E2E |
| **Lint/Format** | ESLint 10 + Prettier 3 + TypeScript strict |
| **Deploy** | Vercel + GitHub Actions CI/CD |
| **Domain** | Custom domain + SSL (Let's Encrypt auto) |

---

## 📁 Estructura del proyecto

```
├── .github/workflows/     # CI (verify) + CD (Vercel deploy)
├── docs/                  # Deploy, Supabase, Stripe, Domain guides
├── public/                # Static assets
├── src/
│   ├── components/
│   │   ├── admin/         # AdminLayout, ProductTable, ProductForm, ProductDialog
│   │   ├── catalog/       # ProductGrid, ProductCard, ProductFilters
│   │   ├── cart/          # CartDrawer, CartItem, CartSummary
│   │   ├── checkout/      # CheckoutButton
│   │   ├── dashboard/     # KPICard, FunnelChart, RevenueChart, OrdersTable, DateRangePicker
│   │   ├── layout/        # Header, Footer, Layout
│   │   ├── ui/            # Button, Card, Input, Select, Spinner, Toast, Modal, Drawer, etc.
│   │   └── auth/          # ProtectedRoute, ProtectedMerchantRoute, LoginForm, RegisterForm
│   ├── hooks/
│   │   ├── useAuth.ts     # Auth state + guards
│   │   ├── useProducts.ts # Products queries/mutations
│   │   ├── useCart.ts     # Cart actions
│   │   └── useDashboard.ts# Dashboard unified query
│   ├── pages/
│   │   ├── Home.tsx       # Catálogo + Hero
│   │   ├── Cart.tsx       # Carrito full-page
│   │   ├── Checkout.tsx   # Stripe redirect
│   │   ├── CheckoutSuccess.tsx # Verificación + orden
│   │   ├── Login.tsx / Register.tsx
│   │   ├── AdminProducts.tsx
│   │   ├── AdminOrders.tsx
│   │   └── Dashboard.tsx  # Analytics completo
│   ├── services/
│   │   ├── supabase.ts    # Cliente singleton
│   │   ├── analytics.ts   # Client-side tracking
│   │   ├── stripe.ts      # Stripe.js wrapper
│   │   └── api/           # productsApi, ordersApi, stripeApi
│   ├── stores/
│   │   ├── authStore.ts   # Zustand + Supabase Auth
│   │   └── cartStore.ts   # Zustand + persist + Stripe checkout
│   ├── types/             # TypeScript types
│   ├── utils/             # format, validation, env, constants
│   └── styles/            # CSS variables (OKLCH tokens)
├── supabase/
│   ├── migrations/        # SQL migrations
│   └── functions/         # Edge Functions (stripe-webhook, admin-analytics-dashboard)
├── tests/
│   ├── unit/
│   ├── integration/
│   └── e2e/
├── vercel.json            # Vercel config
├── .env.example           # Variables de entorno template
└── package.json
```

---

## 🏃 Quickstart

### Prerrequisitos
- Node.js 22+
- pnpm 12+
- Cuenta Supabase
- Cuenta Stripe (test mode)

### Instalación

```bash
# Clonar
git clone https://github.com/tu-usuario/ecommerce-analytics-dashboard.git
cd ecommerce-analytics-dashboard

# Instalar dependencias
pnpm install

# Variables de entorno
cp .env.example .env.local
# Edita .env.local con tus keys

# Dev server
pnpm run dev
# Abre http://localhost:3000
```

### Variables de entorno (`.env.local`)

```env
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key
VITE_STRIPE_PUBLISHABLE_KEY=pk_test_your-key
```

---

## 🧪 Testing

```bash
# Unit + Integration tests
pnpm run test:run

# E2E tests (requiere variables de entorno)
pnpm run e2e

# E2E con UI
pnpm run e2e:ui

# Verificación completa (CI)
pnpm run verify
# = test:run + lint + format:check + build
```

---

## 📚 Documentación

| Guía | Descripción |
|------|-------------|
| [Deploy a Vercel](docs/deploy.md) | CI/CD, variables, custom domain, SSL |
| [Supabase Setup](docs/supabase-setup.md) | Migraciones, Auth, Storage, Edge Functions, pg_cron |
| [Stripe Setup](docs/stripe-setup.md) | Webhooks, test/live mode, troubleshooting |
| [Domain + SSL](docs/domain-setup.md) | DNS, HTTPS, verificación |

---

## 🚀 Deploy

### Automático (GitHub Actions)

```yaml
# Push a main → Production deploy
# PR → Preview deploy
```

Ver [.github/workflows/cd.yml](.github/workflows/cd.yml)

### Manual

```bash
# Preview
vercel

# Production
vercel --prod
```

### Variables en Vercel Dashboard

| Variable | Preview/Dev | Production |
|----------|-------------|------------|
| `VITE_SUPABASE_URL` | Dev project | Prod project |
| `VITE_SUPABASE_ANON_KEY` | Dev key | Prod key |
| `VITE_STRIPE_PUBLISHABLE_KEY` | `pk_test_xxx` | `pk_live_xxx` |

---

## 📈 Métricas de calidad

- **Tests**: 90 passing (unit + integration)
- **Lint**: 0 errors, 0 warnings
- **TypeScript**: Strict mode, 0 errors
- **Build**: ✅ Production ready
- **Bundle**: ~1.3MB gzipped (code-split pending)

---

## 🎯 Roadmap / Próximos pasos

- [ ] Code splitting: `React.lazy` para admin, dashboard, checkout
- [ ] Service Worker (Workbox) para offline cart
- [ ] Lighthouse CI en GitHub Actions
- [ ] Export CSV/PDF desde Dashboard
- [ ] Tests E2E para Dashboard (Playwright)
- [ ] README screenshots + architecture diagram
- [ ] CASE_STUDY.md para portfolio
- [ ] DESIGN.md generado desde Impeccable

---

## 📄 Licencia

MIT — Úsalo libremente para aprender, portfolio o base de proyectos.

---

## 🙋 Autor

**Michii** — Junior Developer Portfolio Project

[GitHub](https://github.com/tu-usuario) · [LinkedIn](https://linkedin.com/in/tu-usuario) · [Portfolio](https://tudominio.com)

---

> **Construido con Spec Kit (Spec-Driven Development), TDD obligatorio, y MCP-first approach.**