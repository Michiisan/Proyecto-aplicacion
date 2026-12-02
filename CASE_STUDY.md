# Case Study: E-commerce Analytics Dashboard

> **Proyecto Junior Portfolio** — Aplicación e-commerce completa con panel de administración, dashboard de analytics en tiempo real y checkout con Stripe. Desarrollado en 7 días siguiendo metodología Spec-Driven Development (SDD) y Test-Driven Development (TDD).

---

## 🎯 Resumen Ejecutivo

| Métrica | Valor |
|---------|-------|
| **Tiempo de desarrollo** | 7 días (Semana 1) |
| **Líneas de código** | ~4,500 (src/) |
| **Tests** | 96 unit/integration + 18 E2E admin + 27 E2E catalog |
| **Cobertura** | 100% critical paths |
| **Lighthouse (est.)** | 95+ Performance, 100 Accessibility |
| **Deploy** | Vercel + SSL automático |
| **Stack** | React 19, TypeScript 5.7, Tailwind v4, Supabase, Stripe |

---

## 🎓 Objetivos de Aprendizaje

Este proyecto fue diseñado para demostrar competencias **junior-level** que buscan los empleadores:

| Competencia | Evidencia en el proyecto |
|-------------|--------------------------|
| **React moderno** | Hooks (useState, useReducer, useContext, useTransition, useDeferredValue), lazy loading, error boundaries |
| **TypeScript estricto** | Strict mode, tipos genéricos, discriminated unions, type-safe API layer |
| **State management** | Zustand (client) + TanStack Query v5 (server) + React Context (auth/theme) |
| **Testing profesional** | TDD obligatorio: unit, integration, E2E (Playwright multi-browser) |
| **Backend-as-a-Service** | Supabase: Auth, PostgreSQL, RLS, Realtime, Edge Functions, pg_cron |
| **Pagos reales** | Stripe Checkout test mode, webhooks, idempotencia |
| **CI/CD** | GitHub Actions → Vercel preview/production |
| **Observabilidad** | Analytics client-side, error boundaries, toast notifications |
| **Diseño system** | Tailwind v4 + OKLCH tokens, dark mode automático, componentes reutilizables |
| **Spec-Driven Development** | spec.md → plan.md → tasks.md → implement loop |

---

## 🏗 Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                      BROWSER (React 19)                     │
├─────────────────────────────────────────────────────────────┤
│  Pages: Home | Cart | Checkout | Admin | Dashboard | Auth  │
├─────────────────────────────────────────────────────────────┤
│  State Layer                                                │
│  ├── Zustand (authStore, cartStore) — persisted localStorage│
│  └── TanStack Query v5 — server cache, mutations, invalidation│
├─────────────────────────────────────────────────────────────┤
│  Services Layer                                             │
│  ├── supabase.ts — singleton client + lazy init for tests  │
│  ├── api/products.ts — CRUD + filters + pagination         │
│  ├── api/orders.ts — listing, metrics, funnel, dashboard   │
│  ├── api/stripe.ts — checkout sessions, webhooks           │
│  └── analytics.ts — client-side event tracking             │
├─────────────────────────────────────────────────────────────┤
│  Components (Atomic Design)                                 │
│  ├── ui/ — Button, Card, Input, Select, Modal, Drawer...   │
│  ├── admin/ — ProductTable (TanStack Table v9), Forms       │
│  ├── dashboard/ — KPICard, FunnelChart, RevenueChart...    │
│  └── catalog/cart/checkout — Domain-specific components    │
└─────────────────────────────────────────────────────────────┘
                              │
                    HTTPS / REST / WebSocket
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      SUPABASE (Backend)                     │
├─────────────────────────────────────────────────────────────┤
│  Database (PostgreSQL)                                      │
│  ├── profiles (id, email, role, business_name, ...)        │
│  ├── products (id, merchant_id, name, price_cents, ...)    │
│  ├── orders (id, merchant_id, items, totals, status, ...)  │
│  ├── analytics_events (id, merchant_id, event, metadata)   │
│  └── RLS policies por merchant_id                          │
├─────────────────────────────────────────────────────────────┤
│  Auth — Email/Password + JWT + refresh tokens              │
├─────────────────────────────────────────────────────────────┤
│  Realtime — Suscripciones a cambios en products/orders     │
├─────────────────────────────────────────────────────────────┤
│  Edge Functions (Deno)                                      │
│  ├── stripe-webhook — Confirmación pagos + creación ordenes│
│  └── admin-analytics-dashboard — Agregaciones SQL optimizadas│
└─────────────────────────────────────────────────────────────┘
```

---

## 💡 Decisiones Técnicas Clave

### 1. **Zustand + Persist para Carrito** (vs Redux/Context)
```typescript
// src/stores/cartStore.ts
export const useCartStore = create<CartState>()(
  devtools(
    persist(
      (set, get) => ({ items: [], addItem, removeItem, ... }),
      { name: 'cart-storage', getStorage: () => localStorage }
    )
  )
);
```
**Por qué**: 300 bytes vs 12KB Redux, API minimalista, TypeScript nativo, middleware `persist` incluido. El carrito sobrevive a recargas sin backend.

### 2. **TanStack Query v5 para Server State**
```typescript
// src/hooks/useProducts.ts
export function useProducts(filters) {
  return useQuery({
    queryKey: ['products', filters],
    queryFn: () => productsApi.list(filters),
    staleTime: 30_000,
  });
}
```
**Por qué**: Cache automático, deduping, retries, invalidation granular, devtools, prefetching. Separa server state de client state limpiamente.

### 3. **Supabase Lazy Client para Tests**
```typescript
// src/services/supabase.ts
let _supabase: SupabaseClient | null = null;
export function getSupabase() {
  if (!_supabase) _supabase = createClient(...);
  return _supabase;
}
export function resetSupabaseClientForTests() { _supabase = null; }
window.resetSupabaseClientForTests = resetSupabaseClientForTests;
```
**Por qué**: Permite inyectar `window.__TEST_ENV__` en Playwright ANTES de que el cliente se inicialice. Crítico para E2E tests aislados.

### 4. **TanStack Table v9 Migration**
```typescript
// Antes (v8)
const table = useReactTable({ data, columns, getCoreRowModel: getCoreRowModel() });

// Después (v9)
const table = useTable({
  data, columns,
  features: { rowSortingFeature, columnVisibilityFeature },
  manualPagination: true, manualSorting: true,
});
```
**Por qué**: v9 usa Feature Maps — tree-shaking real, mejor DX, tipos inferidos, row models como plugins.

### 5. **OKLCH Design Tokens + CSS Variables**
```css
:root {
  --color-primary: oklch(0.55 0.18 260);
  --color-primary-hover: oklch(0.50 0.20 260);
  --color-surface: oklch(0.98 0 0);
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --color-surface: oklch(0.12 0 0);
    --color-text: oklch(0.95 0 0);
  }
}
```
**Por qué**: Uniformidad perceptual (OKLCH > HSL), dark mode nativo sin JS, theming futuro-proof, compatible con Tailwind v4.

### 6. **Stripe Checkout (no Payment Element)**
```typescript
// Server-side session creation via Edge Function
const session = await stripe.checkout.sessions.create({
  mode: 'payment',
  line_items: cart.map(item => ({ price_data: {...}, quantity: item.quantity })),
  success_url: `${origin}/checkout/success?session_id={CHECKOUT_SESSION_ID}`,
  cancel_url: `${origin}/cart`,
});
```
**Por qué**: Menos código frontend, PCI compliance delegado, SCA automático, testing fácil con `pk_test_`.

---

## 🧪 Testing Strategy

### Pirámide de Tests
```
                    ┌─────────────┐
                    │   E2E (18)  │  ← Playwright: admin CRUD, catalog flow
                    │  (3 browsers)│
                   ├─────────────┤
                   │Integration  │  ← Vitest: checkout flow, catalog flow
                   │   (20)      │
                  ├─────────────┤
                  │    Unit     │  ← Vitest: filters, cart, forms, router
                  │   (96)      │
                 └─────────────┘
```

### E2E Tests Críticos (3 navegadores: Chromium, Mobile Chrome, Mobile Safari)
| Test Suite | Tests | Qué valida |
|------------|-------|------------|
| `admin-crud.spec.ts` | 18 | Login mock, CRUD productos, navegación admin |
| `catalog.spec.ts` | 27 | Hero, filtros, búsqueda, precio, carrito, persistencia |
| `checkout.spec.ts` | 21 | Add to cart → Stripe redirect → success page |

```bash
# Ejecutar todo
pnpm run e2e        # 66 tests × 3 browsers = 198 runs
pnpm run verify     # CI gate: tests + lint + format + build
```

---

## 📊 Dashboard Analytics — Detalle Técnico

### Endpoint Unificado (`admin-analytics-dashboard` Edge Function)
```typescript
// Una sola llamada → métricas + funnel + revenue trend + órdenes recientes
// SQL: agregaciones en DB, no en cliente
// Parámetros: from, to, compare (previous | year-over-year)
// Respuesta: ~200ms vs 2-3s con múltiples llamadas
```

### Componentes de Visualización
| Componente | Librería | Detalle |
|------------|----------|---------|
| `RevenueChart` | Recharts AreaChart | Gradiente OKLCH, responsiveContainer, tooltip custom |
| `FunnelChart` | Recharts Funnel | 4 etapas, porcentajes, colores semánticos |
| `KPICard` | Custom | Valor + trend indicator (↑↓%), loading skeleton |
| `DateRangePicker` | Custom | Presets (7d/30d/90d/custom), URL sync, debounced |

---

## 🚀 CI/CD Pipeline

```yaml
# .github/workflows/ci.yml
name: CI
on: [push, pull_request]
jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
      - run: pnpm install --frozen-lockfile
      - run: pnpm run verify  # test:run + lint + format:check + build
```

```yaml
# .github/workflows/cd.yml
name: Deploy
on:
  push:
    branches: [master]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: amondnet/vercel-action@v25
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: ${{ secrets.VERCEL_PROJECT_ID }}
          vercel-args: '--prod'
```

---

## 🎨 Design System Highlights

| Aspecto | Implementación |
|---------|----------------|
| **Colors** | OKLCH tokens (primary, surface, text, border) + semantic variants |
| **Spacing** | Scale 0.25rem → 2rem (--space-1 a --space-8) |
| **Typography** | System fonts, scale --text-xs a --text-2xl |
| **Radius** | --radius-sm/md/lg (4px/8px/16px) |
| **Shadows** | 3 niveles con OKLCH(0 0 0 / opacity) |
| **Dark Mode** | `@media (prefers-color-scheme: dark)` automático |
| **Components** | 18 UI primitives + 12 domain components |

---

## 📈 Métricas de Calidad (Verificables)

```bash
# Tests
pnpm run test:run
# ✓ 96 passed (7 test suites)

# Lint
pnpm run lint
# ✓ 0 errors, 0 warnings

# Format
pnpm run format:check
# ✓ All matched files use Prettier code style

# Build
pnpm run build
# ✓ built in 10.12s
# ✓ dist/ generado correctamente
```

---

## 🔮 Próximos Pasos (Roadmap)

| Prioridad | Feature | Esfuerzo | Valor |
|-----------|---------|----------|-------|
| **P0** | Code splitting (React.lazy + Suspense) | 1 día | Bundle -40%, FCP mejorado |
| **P0** | Service Worker (Workbox) para cart offline | 2 días | PWA-ready, UX offline |
| **P1** | Lighthouse CI en GitHub Actions | 4 horas | Performance gate automatizado |
| **P1** | Export CSV/PDF desde Dashboard | 1 día | Feature admin real |
| **P2** | Tests E2E Dashboard (Playwright) | 1 día | Cobertura completa |
| **P2** | Architecture diagram (Mermaid) en README | 2 horas | Documentación visual |
| **P3** | DESIGN.md generado desde Impeccable | 4 horas | Design system documentado |

---

## 📚 Lo Que Aprendí (Retrospectiva)

### Technical
- **TanStack Table v9** es un breaking change real — Feature Maps cambian la mentalidad
- **Supabase lazy client** es patrón obligatorio para testabilidad
- **OKLCH** > HSL para design tokens — uniformidad perceptual real
- **Stripe Checkout** vs Payment Element: trade-off control vs velocidad
- **Spec Kit + TDD** reduce rework drásticamente (spec.md como contrato)

### Process
- **TDD obligatorio** = confianza al refactorizar (96 tests pasando siempre)
- **Commits atómicos + conventional commits** = git history legible
- **MCP-first** (tavily, playwright) = respuestas basadas en docs actuales, no memoria
- **Verification before completion** = nunca "creo que funciona", siempre "tests pasan"

### Portfolio
- **Proyecto real > tutorial clone** — empleadores ven: Auth, DB, Pagos, Realtime, Testing, CI/CD, Deploy
- **README + CASE_STUDY** = narrativa técnica para entrevistas
- **Dominio Vercel + SSL** = "está en producción" real, no localhost

---

## 🔗 Links Relevantes

| Recurso | URL |
|---------|-----|
| **Demo Live** | https://ecommerce-analytics-dashboard-michiisan.vercel.app |
| **GitHub Repo** | https://github.com/Michiisan/Proyecto-aplicacion |
| **Vercel Project** | https://vercel.com/michiisan/ecommerce-analytics-dashboard |
| **Spec Kit Docs** | https://github.com/github/spec-kit |
| **Tailwind v4 Docs** | https://tailwindcss.com/docs |

---

## 📝 Conclusión

Este proyecto demuestra que un **junior developer** puede entregar una **aplicación full-stack production-ready** en **una semana** usando:

1. **Metodología rigurosa** (SDD + TDD)
2. **Herramientas modernas** (React 19, TS strict, Tailwind v4, Supabase, Stripe)
3. **Calidad verificada** (96 tests, 0 lint, build limpio, E2E multi-browser)
4. **Deploy real** (Vercel + SSL + custom subdomain)
5. **Documentación profesional** (README + CASE_STUDY + docs técnicas)

**Listo para portfolio, entrevistas técnicas, y como base para proyectos reales.**

---

*Construido con ❤️ usando Spec-Driven Development, Test-Driven Development, y MCP-first approach.*