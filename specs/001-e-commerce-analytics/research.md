# Research: E-commerce Analytics Dashboard

**Feature**: 001-e-commerce-analytics
**Date**: 2026-11-30
**Purpose**: Resolve technical decisions with 2026 best practices

---

## 1. Supabase + React 19 Patterns 2026

**Decision**: Use `@supabase/supabase-js` v2 with React 19, generate TypeScript types from Supabase CLI, use Row Level Security (RLS) for multi-tenant isolation.

**Rationale**: 
- Supabase is the chosen BaaS (PostgreSQL + Auth + Realtime)
- TypeScript types from DB schema ensure type safety end-to-end
- RLS policies enforce "merchant sees only their data" at database level
- React 19 `use()` hook can unwrap Supabase promises directly in components

**Alternatives Considered**:
- **Firebase**: More expensive at scale, less SQL flexibility
- **Custom backend + Prisma**: Over-engineering for portfolio project
- **Direct REST**: Loses realtime, type generation, auth helpers

**Key Patterns 2026**:
```typescript
// Type generation: supabase gen types typescript --project-id <ref> > src/types/supabase.ts
// Client singleton
import { createBrowserClient } from '@supabase/ssr'
// Or for SPA:
import { createClient } from '@supabase/supabase-js'
export const supabase = createClient(url, anonKey)

// Auth with React 19 use()
const { data: { session } } = await supabase.auth.getSession()
// Or use use() in component (React 19+)
const session = use(supabase.auth.getSession())

// RLS: Policies in SQL, zero client-side filtering needed
// Realtime: supabase.channel('products').on('postgres_changes', ...)
```

**Sources**: Supabase docs 2026, React 19 use() RFC, Tavily research "Supabase React 19 patterns 2026"

---

## 2. Stripe Checkout Test Mode Integration 2026

**Decision**: Client-side only Stripe Checkout redirect (no backend needed for test mode), handle `checkout.session.completed` via Stripe CLI webhook forwarding to local Supabase Edge Function or direct Supabase DB insert from success page.

**Rationale**:
- Stripe Checkout handles PCI compliance, 3DS, payment methods
- Test mode: use test card `4242 4242 4242 4242` 
- No backend needed for simple checkout flow
- Success page can verify session and create order in Supabase

**Alternatives Considered**:
- **Stripe Elements + PaymentIntent**: More complex, requires backend
- **Stripe Payment Links**: No customization, harder to link to orders
- **Backend Checkout Session creation**: Overkill for test mode portfolio

**Key Patterns 2026**:
```typescript
// Client-only redirect
import { loadStripe } from '@stripe/stripe-js'
const stripe = await loadStripe(publishableKey)

// Create session via Supabase Edge Function (or direct if simple)
const { data: { sessionId } } = await supabase.functions.invoke('create-checkout', {
  body: { items, customerEmail, successUrl, cancelUrl }
})

// Redirect
await stripe.redirectToCheckout({ sessionId })

// Success page: verify + create order
const params = new URLSearchParams(window.location.search)
const sessionId = params.get('session_id')
if (sessionId) {
  const { data: session } = await supabase.functions.invoke('verify-checkout', { body: { sessionId } })
  // Insert order to Supabase
}
```

**Sources**: Stripe docs 2026, "Stripe Checkout React 2026", Tavily research

---

## 3. Recharts 2.x + Tailwind CSS v4

**Decision**: Use Recharts 2.x with Tailwind v4 CSS variables for theming, responsive containers, dark mode via CSS media query.

**Rationale**:
- Recharts is React-native, declarative, tree-shakeable
- Tailwind v4 OKLCH color variables work perfectly with Recharts theming
- ResponsiveContainer handles mobile/desktop
- Dark mode via `@media (prefers-color-scheme: dark)` on CSS variables

**Alternatives Considered**:
- **Chart.js**: Imperative, wrapper needed, larger bundle
- **Victory**: Abandoned, not maintained
- **Nivo**: Great but heavier, more complex API
- **Tremor/Recharts-based UI kits**: Good but adds dependency

**Key Patterns 2026**:
```typescript
// Theme from CSS variables (OKLCH)
const CHART_COLORS = {
  primary: 'var(--color-primary)',
  secondary: 'var(--color-secondary)',
  muted: 'var(--color-text-muted)',
  grid: 'var(--color-border)',
  background: 'var(--color-surface)',
}

// Funnel chart (custom)
<FunnelChart data={funnelData} colors={[CHART_COLORS.primary, ...]} />

// Responsive
<ResponsiveContainer width="100%" height={300}>
  <AreaChart data={revenueData}>
    <defs>
      <linearGradient id="revenue-gradient" x1="0" y1="0" x2="0" y2="1">
        <stop offset="5%" stopColor={CHART_COLORS.primary} stopOpacity={0.3}/>
        <stop offset="95%" stopColor={CHART_COLORS.primary} stopOpacity={0}/>
      </linearGradient>
    </defs>
    <Area type="monotone" dataKey="value" stroke={CHART_COLORS.primary} fill="url(#revenue-gradient)" />
    <XAxis dataKey="date" stroke={CHART_COLORS.muted} tick={{ fill: CHART_COLORS.muted }} />
    <YAxis stroke={CHART_COLORS.muted} tick={{ fill: CHART_COLORS.muted }} />
    <CartesianGrid strokeDasharray="3 3" stroke={CHART_COLORS.grid} />
    <Tooltip contentStyle={{ backgroundColor: CHART_COLORS.background, border: `1px solid ${CHART_COLORS.grid}`, color: CHART_COLORS.primary }} />
  </AreaChart>
</ResponsiveContainer>
```

**Sources**: Recharts 2.x docs, Tailwind v4 OKLCH guide, "Recharts dark mode 2026"

---

## 4. TanStack Query v5 + Supabase

**Decision**: Use TanStack Query v5 for server state (products, orders, auth), Supabase as query/mutation functions, enable optimistic updates for admin CRUD.

**Rationale**:
- Separates server state from client state (Zustand)
- Caching, deduplication, background refetch
- Optimistic updates for instant UI feedback
- React 19 `use()` integration for streaming

**Alternatives Considered**:
- **SWR**: Good but TanStack Query has better mutation/optimistic API
- **React Query v4**: v5 has better TypeScript, simpler API
- **Direct Supabase subscriptions**: No caching, complex cleanup

**Key Patterns 2026**:
```typescript
// Query keys factory
export const queryKeys = {
  products: (filters?: ProductFilters) => ['products', filters] as const,
  product: (id: string) => ['product', id] as const,
  orders: (filters?: OrderFilters) => ['orders', filters] as const,
  dashboard: (dateRange: DateRange) => ['dashboard', dateRange] as const,
}

// Products query
export function useProducts(filters?: ProductFilters) {
  return useQuery({
    queryKey: queryKeys.products(filters),
    queryFn: () => productsApi.list(filters),
    staleTime: 1000 * 60 * 5, // 5 min
  })
}

// Optimistic update for create product
export function useCreateProduct() {
  const queryClient = useQueryClient()
  return useMutation({
    mutationFn: productsApi.create,
    onMutate: async (newProduct) => {
      await queryClient.cancelQueries({ queryKey: queryKeys.products() })
      const previous = queryClient.getQueryData(queryKeys.products())
      queryClient.setQueryData(queryKeys.products(), (old) => [...old, { ...newProduct, id: 'temp' }])
      return { previous }
    },
    onError: (err, vars, context) => {
      queryClient.setQueryData(queryKeys.products(), context.previous)
    },
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: queryKeys.products() })
    },
  })
}
```

**Sources**: TanStack Query v5 docs, "TanStack Query Supabase 2026", official examples

---

## 5. React Hook Form + Zod 2026

**Decision**: Use React Hook Form v7 with Zod v3 for schema validation, `zodResolver` for integration, infer types from schemas.

**Rationale**:
- Best DX for forms in React 2026
- Zod gives runtime + compile-time validation
- Type-safe forms: `z.infer<typeof schema>`
- Minimal re-renders (uncontrolled inputs)

**Alternatives Considered**:
- **Formik + Yup**: Older, more boilerplate, larger bundle
- **React Hook Form + Yup**: Zod has better TypeScript inference
- **Custom forms**: Reinventing wheel, error-prone

**Key Patterns 2026**:
```typescript
// Schema
const productSchema = z.object({
  name: z.string().min(1, 'Nombre requerido').max(100),
  description: z.string().optional(),
  price_cents: z.coerce.number().int().min(0, 'Precio inválido'),
  stock: z.coerce.number().int().min(0),
  category: z.string().optional(),
  images: z.array(z.string().url()).optional(),
  active: z.boolean().default(true),
})

type ProductForm = z.infer<typeof productSchema>

// Form
const form = useForm<ProductForm>({
  resolver: zodResolver(productSchema),
  defaultValues: { name: '', price_cents: 0, stock: 0, active: true },
})

// Submit
const onSubmit = (data: ProductForm) => {
  mutateCreateProduct(data)
}
```

**Sources**: React Hook Form v7 docs, Zod v3 docs, "React Hook Form Zod 2026 best practices"

---

## 6. Vercel Deploy + Custom Domain + CI/CD 2026

**Decision**: Vercel hobby plan, GitHub Actions for CI (test + lint + build), Vercel for CD, custom domain with automatic SSL.

**Rationale**:
- Vercel: Zero-config React/Vite deploy, preview deployments, edge functions
- GitHub Actions: Free for public repos, runs on every push
- Custom domain: Professional portfolio differentiator
- Automatic SSL: Let's Encrypt via Vercel

**Alternatives Considered**:
- **Netlify**: Similar, but Vercel has better React/Next.js integration
- **Cloudflare Pages**: Good but less mature ecosystem
- **Self-hosted**: Overkill, not portfolio-ready

**Key Patterns 2026**:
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
      - uses: actions/setup-node@v4
        with: { node-version: '22', cache: 'pnpm' }
      - run: pnpm install --frozen-lockfile
      - run: pnpm run verify  # test:run + lint + format:check + build

# vercel.json (optional, Vite auto-detected)
{
  "buildCommand": "pnpm run build",
  "outputDirectory": "dist",
  "framework": "vite"
}
```

**Environment Variables** (Vercel dashboard):
- `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`
- `VITE_STRIPE_PUBLISHABLE_KEY`
- `STRIPE_SECRET_KEY` (for Edge Functions)
- `SUPABASE_SERVICE_ROLE_KEY` (for Edge Functions)

**Sources**: Vercel docs 2026, GitHub Actions docs, "Vercel custom domain SSL 2026"

---

## 7. Zustand Persist v5 + TypeScript Strict

**Decision**: Custom storage adapter with JSON parse/stringify, TypeScript strict mode compatible, devtools in development.

**Rationale**:
- Zustand v5 persist middleware requires proper `PersistStorage` type
- Custom adapter handles serialization correctly
- Devtools for debugging state changes
- No `any` types with strict mode

**Alternatives Considered**:
- **Redux Toolkit**: Overkill for cart + auth
- **Jotai**: Good but Zustand simpler for this scope
- **Context + useReducer**: Boilerplate, no persistence built-in

**Key Patterns 2026** (already implemented in cartStore.ts):
```typescript
import { create } from 'zustand'
import { persist, devtools, type PersistStorage } from 'zustand/middleware'

const localStoragePersist: PersistStorage<CartState> = {
  getItem: (name) => {
    const item = localStorage.getItem(name)
    return item ? JSON.parse(item) : null
  },
  setItem: (name, value) => localStorage.setItem(name, JSON.stringify(value)),
  removeItem: (name) => localStorage.removeItem(name),
}

export const useCartStore = create<CartState>()(
  devtools(
    persist((set, get) => ({ ... }), {
      name: 'cart-storage',
      storage: localStoragePersist,
    }),
    { name: 'cart-store' }
  )
)
```

**Sources**: Zustand v5 docs, "Zustand persist TypeScript strict 2026"

---

## 8. Playwright E2E 2026 Patterns

**Decision**: Playwright 1.65 with project dependencies (auth setup), test isolation via storage state, visual regression with pixelmatch, CI on GitHub Actions.

**Rationale**:
- Best cross-browser testing 2026
- Auto-wait, retry, trace viewer
- Authentication via setup project (reuse session)
- Visual regression for UI consistency

**Alternatives Considered**:
- **Cypress**: Good but single-browser, slower
- **Puppeteer**: No test runner, manual setup
- **TestCafe**: Less maintained

**Key Patterns 2026**:
```typescript
// playwright.config.ts
export default defineConfig({
  testDir: './tests/e2e',
  projects: [
    { name: 'setup', testMatch: /auth\.setup\.ts/ },
    { name: 'chromium', use: { ...devices['Desktop Chrome'] }, dependencies: ['setup'] },
    { name: 'firefox', use: { ...devices['Desktop Firefox'] }, dependencies: ['setup'] },
    { name: 'webkit', use: { ...devices['Desktop Safari'] }, dependencies: ['setup'] },
  ],
  webServer: { command: 'pnpm run dev', url: 'http://localhost:3000', reuseExistingServer: !process.env.CI },
})

// auth.setup.ts
test('authenticate as merchant', async ({ page }) => {
  await page.goto('/login')
  await page.fill('[name=email]', 'merchant@test.com')
  await page.fill('[name=password]', 'password123')
  await page.click('button[type=submit]')
  await page.waitForURL('/dashboard')
  await page.context().storageState({ path: 'tests/e2e/.auth/merchant.json' })
})

// Test using auth
test.use({ storageState: 'tests/e2e/.auth/merchant.json' })
test('merchant sees dashboard', async ({ page }) => {
  await page.goto('/dashboard')
  await expect(page.getByText('Ventas Totales')).toBeVisible()
})
```

**Sources**: Playwright 1.65 docs, "Playwright authentication 2026", "Playwright visual regression 2026"

---

## Summary of Decisions

| Area | Decision | Key Reason |
|------|----------|------------|
| Backend | Supabase (PostgreSQL + Auth + Realtime) | BaaS, free tier, TypeScript types, RLS |
| Payments | Stripe Checkout (test mode, client-only) | PCI compliance, simple integration |
| Charts | Recharts 2.x + Tailwind v4 OKLCH | React-native, theming, responsive |
| Server State | TanStack Query v5 + Supabase | Caching, optimistic updates, dedup |
| Forms | React Hook Form v7 + Zod v3 | Type-safe, minimal re-renders |
| Deploy | Vercel + GitHub Actions + Custom Domain | Zero-config, preview, SSL, portfolio-ready |
| Client State | Zustand v5 + persist (custom storage) | Simple, typed, devtools, persistence |
| E2E | Playwright 1.65 + auth setup | Cross-browser, traces, visual regression |

All NEEDS CLARIFICATION resolved. Ready for Phase 1 design artifacts.