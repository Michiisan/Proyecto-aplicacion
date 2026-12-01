# Configuración de Stripe para Production

## 1. Crear cuenta Stripe

1. [stripe.com](https://stripe.com) → Start now
2. Completa onboarding (negocio, cuenta bancaria, etc.)
3. **Test mode** → Activado por defecto (toggle arriba a la derecha)

## 2. API Keys

**Developers → API keys**:

| Key | Uso |
|-----|-----|
| `pk_test_xxx` / `pk_live_xxx` | Frontend (VITE_STRIPE_PUBLISHABLE_KEY) |
| `sk_test_xxx` / `sk_live_xxx` | Backend/Edge Functions (STRIPE_SECRET_KEY) |

> **Nunca** uses `sk_` keys en frontend. Solo en Supabase Edge Functions.

## 3. Configurar Webhook

### Para desarrollo local (ngrok)

```bash
# Instalar ngrok
npm i -g ngrok

# Exponer puerto 3000 (o 5173)
ngrok http 3000
# o
ngrok http 5173
```

### En Stripe Dashboard

1. **Developers → Webhooks** → Add endpoint
2. URL: `https://your-project.supabase.co/functions/v1/stripe-webhook`
   - Local: `https://xxxx.ngrok-free.app/functions/v1/stripe-webhook`
3. **Events to send**: Selecciona:
   - `checkout.session.completed`
   - `checkout.session.expired` (opcional)
   - `payment_intent.succeeded` (opcional)
   - `payment_intent.payment_failed` (opcional)
4. **Signing secret** → Copy `whsec_xxx` → `STRIPE_WEBHOOK_SECRET`

## 4. Configurar en Supabase

```bash
# Secrets para Edge Functions
supabase secrets set \
  STRIPE_SECRET_KEY=sk_test_xxx \
  STRIPE_WEBHOOK_SECRET=whsec_xxx
```

### Verificar secrets

```bash
supabase secrets list
```

## 5. Productos en Stripe (opcional - para precios fijos)

Si usas precios predefinidos en Stripe (en lugar de crear line_items dinámicos):

1. **Products → Add product**
2. Name, description, images
3. **Pricing** → Recurring o One-time
4. Copy `price_xxx` → úsalo en `price_data.price` en frontend

> **Nuestra implementación**: Usa `price_data` dinámico (crea price en el momento), no requiere productos predefinidos en Stripe.

## 6. Checkout Session (frontend)

En `cartStore.ts:createCheckoutSession`:

```typescript
const stripeItems = items.map(item => ({
  product_id: item.product_id,
  name: item.name,
  price_cents: item.price_cents,
  quantity: item.quantity,
  image: item.image,
}));

const { sessionId } = await createCheckoutSession({
  items: stripeItems,
  customerEmail,
  successUrl: `${window.location.origin}/checkout/success`,
  cancelUrl: `${window.location.origin}/cart`,
});
```

### Parámetros importantes

| Parámetro | Valor | Notas |
|-----------|-------|-------|
| `mode` | `payment` | One-time payment |
| `success_url` | `/checkout/success?session_id={CHECKOUT_SESSION_ID}` | Stripe reemplaza `{CHECKOUT_SESSION_ID}` |
| `cancel_url` | `/cart` | Usuario cancela pago |
| `customer_email` | Email del usuario | Pre-rellena en Stripe |
| `line_items` | Array dinámico | Precio en **centavos** |

## 7. Verificar sesión (CheckoutSuccess)

En `CheckoutSuccess.tsx`:

```typescript
const session = await stripeApi.verifySession(sessionId);
// Verifica: payment_status === 'paid', amount_total, customer_email
const order = await ordersApi.createFromStripe(session);
```

## 8. Test Mode Checklist

- [ ] Cuenta Stripe en **Test mode** (toggle naranja)
- [ ] `pk_test_xxx` en Vercel (Preview/Development)
- [ ] `sk_test_xxx` en Supabase secrets
- [ ] Webhook endpoint apunta a Supabase Edge Function
- [ ] `whsec_xxx` en Supabase secrets
- [ ] Tarjetas de prueba: `4242 4242 4242 4242` (éxito), `4000 0000 0000 0002` (declined)
- [ ] Test checkout flow completo: carrito → Stripe → success → orden en Supabase

## 9. Production Mode Checklist

- [ ] Completar **Stripe Account Onboarding** (información legal, bancaria)
- [ ] Activar **Live mode** (toggle verde)
- [ ] `pk_live_xxx` en Vercel (Production only)
- [ ] `sk_live_xxx` en Supabase secrets
- [ ] Webhook endpoint de **Live mode** → misma URL Supabase
- [ ] `whsec_xxx` **live** en Supabase secrets
- [ ] Verificar SSL en dominio custom
- [ ] Test con tarjeta real (monto mínimo $0.50 USD)

## 10. Monedas y locales

En `utils/format.ts`:

```typescript
export const formatCurrency = (cents: number, currency = 'EUR', locale = 'es-ES') =>
  new Intl.NumberFormat(locale, {
    style: 'currency',
    currency,
    minimumFractionDigits: 2,
  }).format(cents / 100);
```

Cambia `EUR` / `es-ES` según tu mercado.

## 11. Impuestos (Stripe Tax - opcional)

1. **Tax → Registrations** → Add registration
2. Enable **Automatic tax** en Checkout Session:
   ```typescript
   automatic_tax: { enabled: true }
   ```
3. Stripe calcula IVA/impuestos según ubicación cliente

## 12. Troubleshooting

### "No such checkout session"

- Verifica `session_id` en URL params
- Session expira a 24h
- Usa `stripeApi.verifySession(sessionId)` que maneja errores

### Webhook no recibe eventos

- Verifica URL accesible públicamente (no localhost)
- Revisa logs: `supabase functions logs stripe-webhook`
- Verifica `STRIPE_WEBHOOK_SECRET` coincide
- En Stripe: **Webhooks → endpoint → "Recent deliveries"**

### Payment succeeds pero orden no se crea

- Revisa `CheckoutSuccess.tsx` → `verifyAndCreateOrder`
- Logs en browser console + Supabase logs
- Verifica RLS en tabla `orders` permite insert al merchant

### CORS errors en Stripe.js

- Verifica `VITE_STRIPE_PUBLISHABLE_KEY` correcta
- Stripe.js carga desde `js.stripe.com` - no bloquear en CSP

## 13. Comandos útiles

```bash
# Test webhook localmente (con Stripe CLI)
stripe listen --forward-to localhost:54321/functions/v1/stripe-webhook

# Ver eventos en Stripe Dashboard
# Developers → Webhooks → tu endpoint → Recent deliveries

# Crear producto/precio via API (para testing)
stripe products create --name="Test Product"
stripe prices create --product=prod_xxx --unit-amount=1000 --currency=eur
```