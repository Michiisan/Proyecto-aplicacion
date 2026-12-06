# Data Model: Customer Order History + Admin Order Fulfillment

**Feature**: specs/003-customer-order-history  
**Date**: 2026-12-05

## Entities

### Order (Extended)

The core entity representing a customer purchase. Extended with dual status fields and fulfillment tracking.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID | PK, NOT NULL | Unique order identifier |
| merchant_id | UUID | FK → auth.users(id), NOT NULL | Merchant who owns the order |
| customer_email | TEXT | NOT NULL, INDEX | Customer email (for RLS) |
| items | JSONB | NOT NULL | Array of OrderItem objects |
| subtotal_cents | INTEGER | NOT NULL, >= 0 | Subtotal in cents |
| tax_cents | INTEGER | NOT NULL, >= 0 | Tax in cents |
| shipping_cents | INTEGER | NOT NULL, >= 0 | Shipping cost in cents |
| total_cents | INTEGER | NOT NULL, >= 0 | Total in cents |
| status | TEXT | NOT NULL, DEFAULT 'pending' | **Legacy** derived status |
| payment_status | TEXT | NOT NULL, DEFAULT 'pending', CHECK | Payment state: pending \| paid \| partially_refunded \| refunded \| failed |
| fulfillment_status | TEXT | NOT NULL, DEFAULT 'pending', CHECK | Fulfillment state: pending \| processing \| packed \| shipped \| delivered \| cancelled |
| stripe_session_id | TEXT | UNIQUE, NOT NULL | Stripe Checkout session ID |
| tracking_number | TEXT | NULLABLE | Carrier tracking number |
| tracking_carrier | TEXT | NULLABLE | Carrier name (Correos, MRW, Seur, DHL, UPS, Otro) |
| tracking_url | TEXT | NULLABLE | Full tracking URL (template or manual) |
| shipped_at | TIMESTAMPTZ | NULLABLE | When marked shipped |
| delivered_at | TIMESTAMPTZ | NULLABLE | When marked delivered |
| processed_at | TIMESTAMPTZ | NULLABLE | When moved to processing |
| packed_at | TIMESTAMPTZ | NULLABLE | When marked packed |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT now() | Order creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT now() | Last update timestamp |

**OrderItem** (stored in `items` JSONB):
```typescript
interface OrderItem {
  product_id: string;      // Product identifier
  name: string;            // Product name at purchase time
  price_cents: number;     // Unit price in cents at purchase time
  quantity: number;        // Quantity purchased
  image: string | null;    // Product image URL at purchase time
}
```

**Derived Legacy Status Logic**:
```typescript
function deriveLegacyStatus(order: Order): 'pending' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded' {
  if (order.payment_status !== 'paid') {
    return order.payment_status; // pending, failed, refunded
  }
  // Payment confirmed - map fulfillment to legacy
  const map: Record<FulfillmentStatus, Order['status']> = {
    pending: 'processing',
    processing: 'processing',
    packed: 'processing',
    shipped: 'shipped',
    delivered: 'delivered',
    cancelled: 'cancelled'
  };
  return map[order.fulfillment_status] || 'processing';
}
```

### Validation Rules

1. **Payment Status Transitions**:
   - `pending` → `paid` (webhook on checkout.session.completed)
   - `pending` → `failed` (webhook on checkout.session.expired / payment_intent.payment_failed)
   - `paid` → `partially_refunded` (webhook on charge.refunded partial)
   - `paid` → `refunded` (webhook on charge.refunded full)
   - No other transitions allowed

2. **Fulfillment Status Transitions** (only when `payment_status = 'paid'`):
   - `pending` → `processing`
   - `processing` → `packed`
   - `packed` → `shipped` (requires tracking_number + tracking_carrier)
   - `shipped` → `delivered`
   - Any → `cancelled` (if payment allows)
   - No backward transitions

3. **Tracking Requirements**:
   - `tracking_number` + `tracking_carrier` required when `fulfillment_status = 'shipped'`
   - `tracking_url` auto-generated from carrier template or manual input
   - `shipped_at` auto-set on transition to shipped
   - `delivered_at` auto-set on transition to delivered

4. **RLS Policies**:
   ```sql
   -- Customer sees only their orders
   CREATE POLICY "Customer orders select" ON orders
     FOR SELECT USING (customer_email = auth.email());
   
   -- Merchant sees orders for their merchant_id
   CREATE POLICY "Merchant orders select" ON orders
     FOR SELECT USING (merchant_id = auth.uid());
   
   -- Service role (webhook) bypasses RLS
   ```

### Indexes

```sql
CREATE INDEX idx_orders_customer_email ON orders(customer_email);
CREATE INDEX idx_orders_merchant_id ON orders(merchant_id);
CREATE INDEX idx_orders_payment_status ON orders(payment_status);
CREATE INDEX idx_orders_fulfillment_status ON orders(fulfillment_status);
CREATE INDEX idx_orders_stripe_session_id ON orders(stripe_session_id);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);
```

---

## API Contracts

### Customer Order History API

**GET /api/orders** (via Supabase client)
- Query params: `page`, `pageSize`, `sortBy`, `sortOrder`
- Returns: `Order[]` (customer's orders only via RLS)
- Auth: Required (customer session)

**GET /api/orders/:id**
- Returns: `Order` with full details
- Auth: Required (customer session, RLS enforces ownership)

### Admin Orders API

**GET /api/admin/orders** (via Supabase client)
- Query params: `page`, `pageSize`, `sortBy`, `sortOrder`, `filters` (payment_status, fulfillment_status, dateRange, customerEmail)
- Returns: `Order[]` (merchant's orders via RLS)
- Auth: Required (merchant session)

**GET /api/admin/orders/:id**
- Returns: `Order` with full details + fulfillment timeline
- Auth: Required (merchant session)

**PATCH /api/admin/orders/:id/fulfillment**
- Body: `{ fulfillment_status: FulfillmentStatus, tracking_number?, tracking_carrier?, tracking_url? }`
- Validates: payment_status = 'paid', valid transition, tracking required for shipped
- Returns: Updated `Order`
- Auth: Required (merchant session)

**PATCH /api/admin/orders/:id/payment-status** (webhook only)
- Body: `{ payment_status: PaymentStatus }`
- Service role only
- Returns: Updated `Order`

---

## State Machine Diagrams

### Payment Status Flow

```
[pending] ──checkout.session.completed──► [paid]
    │                                        │
    │ checkout.session.expired               │ charge.refunded (partial)
    ▼                                        ▼
[failed]                              [partially_refunded]
                                           │
                                           │ charge.refunded (full)
                                           ▼
                                      [refunded]
```

### Fulfillment Status Flow (only when payment_status = paid)

```
[pending] ──► [processing] ──► [packed] ──► [shipped] ──► [delivered]
    │             │              │            │              │
    │             │              │            │              │
    └─────────────┴──────────────┴────────────┴──────────────┘
                              ▲
                              │
                         [cancelled]
                         (allowed from any state
                          if payment allows refund)
```

---

## TypeScript Types

```typescript
// src/types/order.ts

export type PaymentStatus = 'pending' | 'paid' | 'partially_refunded' | 'refunded' | 'failed';
export type FulfillmentStatus = 'pending' | 'processing' | 'packed' | 'shipped' | 'delivered' | 'cancelled';
export type LegacyOrderStatus = 'pending' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded';

export interface OrderItem {
  product_id: string;
  name: string;
  price_cents: number;
  quantity: number;
  image: string | null;
}

export interface Order {
  id: string;
  merchant_id: string;
  customer_email: string;
  items: OrderItem[];
  subtotal_cents: number;
  tax_cents: number;
  shipping_cents: number;
  total_cents: number;
  status: LegacyOrderStatus;           // Derived, legacy
  payment_status: PaymentStatus;       // New: payment state
  fulfillment_status: FulfillmentStatus; // New: fulfillment state
  stripe_session_id: string;
  tracking_number: string | null;
  tracking_carrier: string | null;
  tracking_url: string | null;
  shipped_at: string | null;
  delivered_at: string | null;
  processed_at: string | null;
  packed_at: string | null;
  created_at: string;
  updated_at: string;
}

// API Request/Response types
export interface OrderFilters {
  status?: LegacyOrderStatus[];
  payment_status?: PaymentStatus[];
  fulfillment_status?: FulfillmentStatus[];
  dateFrom?: string;
  dateTo?: string;
  customerEmail?: string;
  sortBy?: 'created_at' | 'total_cents' | 'status';
  sortOrder?: 'asc' | 'desc';
  page?: number;
  pageSize?: number;
}

export interface FulfillmentUpdateRequest {
  fulfillment_status: FulfillmentStatus;
  tracking_number?: string;
  tracking_carrier?: string;
  tracking_url?: string;
}

export interface CarrierTemplate {
  name: string;
  urlTemplate: string;  // {tracking} placeholder
}
```

---

## Carrier Templates (Configuration)

```typescript
// src/utils/tracking.ts

export const CARRIER_TEMPLATES: CarrierTemplate[] = [
  { name: 'Correos', urlTemplate: 'https://www.correos.es/ssi/seguimiento/envio/{tracking}' },
  { name: 'MRW', urlTemplate: 'https://www.mrw.es/rastreo-envio/{tracking}' },
  { name: 'Seur', urlTemplate: 'https://www.seur.com/es/seguimiento-envio/{tracking}' },
  { name: 'DHL', urlTemplate: 'https://www.dhl.com/es-es/home/tracking/tracking-express.html?submit=1&tracking-id={tracking}' },
  { name: 'UPS', urlTemplate: 'https://www.ups.com/track?loc=es_ES&tracknum={tracking}' },
  { name: 'Otro', urlTemplate: '' }, // Manual URL input
];

export function buildTrackingUrl(carrier: string, trackingNumber: string): string {
  const template = CARRIER_TEMPLATES.find(c => c.name === carrier);
  if (!template || !template.urlTemplate) return '';
  return template.urlTemplate.replace('{tracking}', trackingNumber);
}
```