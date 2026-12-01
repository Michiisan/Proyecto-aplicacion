# Configuración de Supabase para Production

## 1. Crear proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com) → New Project
2. Organization: tu organización
3. Name: `ecommerce-analytics` (o tu nombre)
4. Database Password: **guarda esto** (necesario para CLI)
5. Region: elige la más cercana a tus usuarios
6. Plan: Free tier OK para empezar

## 2. Ejecutar migraciones SQL

### Opción A: Supabase CLI (recomendado)

```bash
# Instalar CLI
npm i -g supabase

# Login
supabase login

# Link project
supabase link --project-ref YOUR_PROJECT_REF

# Push migraciones
supabase db push
```

### Opción B: SQL Editor (Dashboard)

1. Supabase Dashboard → **SQL Editor** → New Query
2. Copia contenido de `supabase/migrations/20261201000001_analytics_schema.sql`
3. Run

### Verificar migraciones aplicadas

```bash
supabase migration list
```

Debe mostrar:
- `20261201000001_analytics_schema` (applied)

## 3. Configurar Autenticación

### Email Auth

1. **Authentication → Providers** → Email → Enable
2. **Email Templates** → Customize:
   - **Confirm signup**: Usa template personalizado con tu branding
   - **Reset password**: Link a `https://tudominio.com/reset-password`
   - **Magic Link** (opcional): Link a `https://tudominio.com/auth/callback`

### URL Configuration

**Authentication → URL Configuration**:

| Campo | Valor Development | Valor Production |
|-------|-------------------|------------------|
| Site URL | `http://localhost:3000` | `https://tudominio.com` |
| Redirect URLs | `http://localhost:3000/**` | `https://tudominio.com/**` |

> **Importante**: Los `**` son wildcards que permiten cualquier subpath.

### Roles (RLS)

Los roles se guardan en `user_metadata` al registrarse:
- `client` (default)
- `merchant` (panel admin)

Ver `authStore.ts:58-63` - se guarda en `options.data.role`.

## 4. Configurar Base de Datos (Tablas principales)

### Tabla: products

```sql
create table public.products (
  id uuid primary key default gen_random_uuid(),
  merchant_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text,
  price_cents integer not null check (price_cents > 0),
  stock integer not null default 0 check (stock >= 0),
  category text,
  images text[] default '{}',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- RLS
alter table public.products enable row level security;

-- Merchants: CRUD own products
create policy "Merchants manage own products"
  on public.products for all
  using (auth.uid() = merchant_id)
  with check (auth.uid() = merchant_id);

-- Public: read active products
create policy "Public read active products"
  on public.products for select
  using (active = true and deleted_at is null);

-- Indexes
create index idx_products_merchant on public.products(merchant_id);
create index idx_products_active on public.products(active) where active = true;
create index idx_products_category on public.products(category);
```

### Tabla: orders

```sql
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  merchant_id uuid not null references auth.users(id) on delete cascade,
  customer_email text not null,
  items jsonb not null,
  subtotal_cents integer not null,
  tax_cents integer not null default 0,
  shipping_cents integer not null default 0,
  total_cents integer not null,
  status text not null default 'pending'
    check (status in ('pending', 'paid', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded')),
  stripe_session_id text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- RLS
alter table public.orders enable row level security;

create policy "Merchants manage own orders"
  on public.orders for all
  using (auth.uid() = merchant_id)
  with check (auth.uid() = merchant_id);

-- Indexes
create index idx_orders_merchant_created on public.orders(merchant_id, created_at desc);
create index idx_orders_stripe_session on public.orders(stripe_session_id);
create index idx_orders_status on public.orders(status);
```

### Tabla: analytics_events (ya en migración)

Ver `supabase/migrations/20261201000001_analytics_schema.sql`

## 5. Configurar Storage (Imágenes productos)

1. **Storage → Create bucket** → `product-images`
2. **Public bucket** → ✅
3. **Policies** (SQL Editor):

```sql
-- Merchants can upload to their own folder
create policy "Merchants upload product images"
  on storage.objects for insert
  with check (
    bucket_id = 'product-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- Merchants can update/delete own images
create policy "Merchants manage own product images"
  on storage.objects for all
  using (
    bucket_id = 'product-images'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- Public read
create policy "Public read product images"
  on storage.objects for select
  using (bucket_id = 'product-images');
```

## 6. Edge Functions

### Stripe Webhook

Archivo: `supabase/functions/stripe-webhook/index.ts`

```bash
# Deploy
supabase functions deploy stripe-webhook --no-verify-jwt

# Set secrets
supabase secrets set STRIPE_SECRET_KEY=sk_test_xxx STRIPE_WEBHOOK_SECRET=whsec_xxx
```

### Admin Analytics Dashboard

Archivo: `supabase/functions/admin-analytics-dashboard/index.ts`

```bash
# Deploy
supabase functions deploy admin-analytics-dashboard --no-verify-jwt
```

## 7. Configurar pg_cron (Refresh vistas materializadas)

En **SQL Editor**:

```sql
-- Habilitar extensión
create extension if not exists pg_cron;

-- Schedule: cada hora
select cron.schedule(
  'refresh-analytics-views',
  '0 * * * *',  -- minuto 0 de cada hora
  'select refresh_analytics_views();'
);

-- Ver jobs
select * from cron.job;

-- Eliminar job (si necesitas cambiarlo)
select cron.unschedule('refresh-analytics-views');
```

## 8. Variables de entorno necesarias

### En Vercel (Production)

| Variable | Descripción |
|----------|-------------|
| `VITE_SUPABASE_URL` | `https://your-project.supabase.co` |
| `VITE_SUPABASE_ANON_KEY` | Project Settings → API → anon public |
| `VITE_STRIPE_PUBLISHABLE_KEY` | Stripe Dashboard → Developers → API keys |

### En Supabase (Edge Functions)

| Variable | Descripción |
|----------|-------------|
| `STRIPE_SECRET_KEY` | `sk_test_xxx` / `sk_live_xxx` |
| `STRIPE_WEBHOOK_SECRET` | `whsec_xxx` (from Stripe webhook endpoint) |

## 9. Checklist pre-deploy

- [ ] Migraciones aplicadas (`supabase db push`)
- [ ] RLS policies activas en products, orders, analytics_events
- [ ] Storage bucket `product-images` creado con policies
- [ ] Edge Functions deployadas (`stripe-webhook`, `admin-analytics-dashboard`)
- [ ] Secrets de Stripe en Supabase (`supabase secrets set`)
- [ ] Auth providers configurados (Email enabled)
- [ ] URL Configuration correcta (Site URL + Redirect URLs)
- [ ] pg_cron job programado para `refresh_analytics_views()`
- [ ] Variables de entorno en Vercel configuradas

## 10. Comandos útiles

```bash
# Ver logs de Edge Functions
supabase functions logs stripe-webhook
supabase functions logs admin-analytics-dashboard

# Test Edge Function localmente
supabase functions serve --no-verify-jwt

# Reset DB local (solo dev)
supabase db reset

# Generar tipos TypeScript
supabase gen types typescript --project-id YOUR_REF > src/types/supabase.ts

# Ver status del proyecto
supabase status
```