# Guía de Deploy en Vercel

## Resumen

Deploy automático en Vercel con:
- **Preview deployments** en cada PR
- **Production deployment** en push a `main`
- **Custom domain + SSL** (Let's Encrypt automático)
- **Environment variables** seguras en Vercel Dashboard

## Prerrequisitos

1. Cuenta en [Vercel](https://vercel.com)
2. Cuenta en [Supabase](https://supabase.com) con proyecto creado
3. Cuenta en [Stripe](https://stripe.com) (test mode)
4. Repo en GitHub

## Paso 1: Configurar Supabase Production

### Ejecutar migraciones

```bash
# Opción A: Supabase CLI (recomendado)
supabase link --project-ref YOUR_PROJECT_REF
supabase db push

# Opción B: SQL Editor en Supabase Dashboard
# Copia y pega el contenido de supabase/migrations/20261201000001_analytics_schema.sql
```

### Configurar Auth en Supabase Dashboard

1. **Authentication → Providers → Email** → Enable
2. **Authentication → Email Templates** → Customize:
   - Confirm signup
   - Reset password
3. **Authentication → URL Configuration** → Add:
   - Site URL: `https://your-domain.com` (o `http://localhost:3000` para dev)
   - Redirect URLs: `https://your-domain.com/**`, `http://localhost:3000/**`

### Storage bucket para imágenes de productos

1. **Storage → Create bucket** → `product-images`
2. **Public bucket** → ✅
3. **Policies** → Add policy for authenticated merchants to upload

### Edge Functions (Stripe webhook)

```bash
supabase functions deploy stripe-webhook --no-verify-jwt
```

## Paso 2: Configurar Stripe

### Test Mode

1. **Developers → API keys** → Copy `Publishable key` (pk_test_...)
2. **Developers → Webhooks** → Add endpoint:
   - URL: `https://your-project-ref.supabase.co/functions/v1/stripe-webhook`
   - Events: `checkout.session.completed`
   - Copy `Signing secret` (whsec_...)

### Configurar en Supabase (Edge Function env vars)

```bash
supabase secrets set STRIPE_SECRET_KEY=sk_test_xxx STRIPE_WEBHOOK_SECRET=whsec_xxx
```

## Paso 3: Conectar Vercel con GitHub

### Opción A: Vercel Dashboard (UI)

1. [vercel.com/new](https://vercel.com/new) → Import Git Repository
2. Selecciona tu repo
3. Framework Preset: **Vite** (auto-detectado)
4. Build Command: `pnpm run build` (auto)
5. Output Directory: `dist` (auto)
6. Install Command: `pnpm install` (auto)

### Opción B: Vercel CLI

```bash
npm i -g vercel
vercel login
vercel link
# Selecciona tu proyecto o crea uno nuevo
```

## Paso 4: Variables de entorno en Vercel

En **Vercel Dashboard → Settings → Environment Variables**, agregar:

| Variable | Valor | Environments |
|----------|-------|--------------|
| `VITE_SUPABASE_URL` | `https://your-project.supabase.co` | Production, Preview, Development |
| `VITE_SUPABASE_ANON_KEY` | `your-anon-key` | Production, Preview, Development |
| `VITE_STRIPE_PUBLISHABLE_KEY` | `pk_test_xxx` / `pk_live_xxx` | Production, Preview, Development |

> **Importante**: Usa claves de **test** para Preview/Development, claves **live** solo para Production.

## Paso 5: Custom Domain + SSL

### En Vercel Dashboard

1. **Settings → Domains** → Add
2. Ingresa tu dominio: `tudominio.com`
3. Vercel te dará registros DNS a configurar:
   - **A record**: `@` → `76.76.21.21`
   - **CNAME**: `www` → `cname.vercel-dns.com`

### En tu proveedor DNS (Cloudflare, GoDaddy, Namecheap, etc.)

Agrega los registros que te indique Vercel.

### Verificar SSL

- Vercel provisiona **Let's Encrypt** automáticamente
- En **Settings → Domains** verás "SSL Certificate: Valid"
- Fuerza HTTPS: **Settings → Domains → Enforce HTTPS** → ✅

## Paso 6: Verificar Deploy

### Preview Deployment (PRs)

Cada PR crea un deployment único:
- URL: `https://your-project-git-branch-name.vercel.app`
- Variables de entorno de Preview
- Comentario automático en el PR con la URL

### Production Deployment (main)

Push a `main` → Deploy automático a:
- `https://your-project.vercel.app` (Vercel subdomain)
- `https://tudominio.com` (custom domain)

## Troubleshooting

### Build fails: "Cannot find module"

- Verifica que `pnpm-lock.yaml` esté en el repo
- `pnpm install --frozen-lockfile` en CI

### Supabase connection fails

- Verifica `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY` en Vercel
- Revisa CORS en Supabase: **API → Settings → CORS** → Add `https://your-domain.com`

### Stripe redirect fails

- Verifica `successUrl` y `cancelUrl` en `cartStore.ts` usan `window.location.origin`
- En production, `origin` será tu custom domain

### Auth redirect loop

- Verifica **Site URL** y **Redirect URLs** en Supabase Auth coinciden con tu dominio
- Limpia cookies/localStorage del navegador

## Comandos útiles

```bash
# Build local para probar
pnpm run build
pnpm run preview  # Sirve dist/ en puerto 4173

# Deploy manual a Vercel (preview)
vercel

# Deploy manual a Vercel (production)
vercel --prod

# Ver logs de deploy
vercel logs <deployment-url>

# Promover preview a production
vercel promote <preview-url>
```

## Variables de entorno por ambiente

| Variable | Development | Preview | Production |
|----------|-------------|---------|------------|
| `VITE_SUPABASE_URL` | Local Supabase / Dev project | Dev project | Prod project |
| `VITE_SUPABASE_ANON_KEY` | Dev anon key | Dev anon key | Prod anon key |
| `VITE_STRIPE_PUBLISHABLE_KEY` | `pk_test_xxx` | `pk_test_xxx` | `pk_live_xxx` |

> **Tip**: Usa proyectos Supabase/Stripe separados por ambiente para aislar datos.