# Configuración de Dominio Personalizado + SSL

## Resumen

Vercel provee **SSL automático (Let's Encrypt)** y configuración DNS simple.

## Paso 1: Agregar dominio en Vercel

### Dashboard

1. **Settings → Domains** → Add
2. Ingresa: `tudominio.com`
3. Click **Add**

### CLI

```bash
vercel domains add tudominio.com
```

## Paso 2: Configurar DNS

Vercel te mostrará los registros a configurar. Típicamente:

### Para apex domain (`tudominio.com`)

| Tipo | Nombre | Valor |
|------|--------|-------|
| A | `@` | `76.76.21.21` |

### Para www subdomain (`www.tudominio.com`)

| Tipo | Nombre | Valor |
|------|--------|-------|
| CNAME | `www` | `cname.vercel-dns.com` |

### En tu proveedor DNS

Ejemplos comunes:

#### Cloudflare
1. DNS → Records → Add record
2. Type: `A`, Name: `@`, IPv4: `76.76.21.21`, Proxy: **DNS Only** (nube gris)
3. Type: `CNAME`, Name: `www`, Target: `cname.vercel-dns.com`, Proxy: **DNS Only**

#### GoDaddy
1. Domain Portfolio → DNS → Add
2. A record: Host `@`, Points to `76.76.21.21`
3. CNAME: Host `www`, Points to `cname.vercel-dns.com`

#### Namecheap
1. Domain List → Manage → Advanced DNS → Add New Record
2. A Record: Host `@`, Value `76.76.21.21`
3. CNAME Record: Host `www`, Value `cname.vercel-dns.com`

#### AWS Route 53
1. Hosted Zones → Create Record
2. A: Alias → No, Value `76.76.21.21`
3. CNAME: Alias → No, Value `cname.vercel-dns.com`

## Paso 3: Verificar propagación

```bash
# Verificar A record
dig tudominio.com A

# Verificar CNAME
dig www.tudominio.com CNAME

# Verificar SSL
curl -I https://tudominio.com
```

Debería mostrar `200 OK` y `SSL Certificate: Valid` en Vercel Dashboard.

## Paso 4: Forzar HTTPS

**Vercel Dashboard → Settings → Domains** → `tudominio.com` → **Enforce HTTPS** → ✅

Esto redirige todo tráfico HTTP → HTTPS automáticamente.

## Paso 5: Actualizar Supabase Auth URLs

En **Supabase Dashboard → Authentication → URL Configuration**:

| Campo | Valor |
|-------|-------|
| Site URL | `https://tudominio.com` |
| Redirect URLs | `https://tudominio.com/**` |

## Paso 6: Actualizar Stripe Webhook URL

En **Stripe Dashboard → Developers → Webhooks** → tu endpoint → Edit:
- URL: `https://your-project.supabase.co/functions/v1/stripe-webhook`
  (No cambia - apunta a Supabase, no a tu dominio)

Pero actualiza `success_url` y `cancel_url` en frontend si están hardcodeados:
- En `cartStore.ts` usan `window.location.origin` → **automático** ✅

## Verificación final

### Checklist

- [ ] `dig tudominio.com A` → `76.76.21.21`
- [ ] `dig www.tudominio.com CNAME` → `cname.vercel-dns.com`
- [ ] `https://tudominio.com` carga correctamente
- [ ] `https://www.tudominio.com` redirige a `https://tudominio.com` (o viceversa)
- [ ] Vercel Dashboard → Domains → SSL Certificate: **Valid**
- [ ] Vercel Dashboard → Domains → Enforce HTTPS: **Enabled**
- [ ] Supabase Auth URLs actualizadas
- [ ] No mixed content warnings en browser console

### Herramientas de verificación

```bash
# SSL Labs test
https://www.ssllabs.com/ssltest/analyze.html?d=tudominio.com

# Security headers
https://securityheaders.com/?q=tudominio.com

# Vercel DNS check
vercel dns tudominio.com
```

## Troubleshooting

### "Domain not configured" en Vercel

- DNS no propagado aún (puede tardar hasta 48h, usualmente minutos)
- Verifica `dig` muestra records correctos
- En Cloudflare: asegúrate que Proxy está **OFF** (nube gris)

### SSL Certificate: "Pending"

- Normal por unos minutos tras agregar dominio
- Si persiste > 1h: verifica DNS, elimina y re-agrega dominio en Vercel

### Redirect loop (too many redirects)

- Verifica `Enforce HTTPS` en Vercel
- Verifica no hay redirect HTTP→HTTPS en tu código (Vite/React no debería)
- Limpia cache browser / prueba incógnito

### www no funciona

- Verifica CNAME `www` → `cname.vercel-dns.com`
- En Vercel: both `tudominio.com` y `www.tudominio.com` deben estar agregados
- Uno será **Primary**, el otro **Redirected**

### Mixed Content (HTTP resources en HTTPS page)

- Browser console muestra warnings
- Busca `http://` hardcoded en código
- Todas las URLs externas (APIs, images) deben ser `https://`

## Subdominios adicionales

Para `admin.tudominio.com`, `api.tudominio.com`, etc.:

1. Vercel → Domains → Add `admin.tudominio.com`
2. DNS: CNAME `admin` → `cname.vercel-dns.com`
3. En `vercel.json` puedes configurar rewrites por subdominio si necesitas apps separadas

## Renovación SSL

**Automática** - Vercel renueva certificados Let's Encrypt ~30 días antes de expirar. No requieres acción manual.

## Costos

- **Vercel**: Gratis en plan Hobby (incluye custom domain + SSL)
- **Dominio**: ~$10-15/año (Namecheap, Cloudflare, Porkbun, etc.)
- **Cloudflare** (opcional): Gratis para DNS + proxy + WAF