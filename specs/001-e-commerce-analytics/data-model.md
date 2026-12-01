# Data Model: E-commerce Analytics Dashboard

**Feature**: 001-e-commerce-analytics
**Date**: 2026-11-30
**Source**: Spec FR-001 to FR-020, Key Entities, research.md

---

## Entities

### Product
Represents a sellable item in the merchant's catalog.

**Attributes**:
| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID | PK, default gen_random_uuid() | Unique identifier |
| merchant_id | UUID | FK → auth.users(id), NOT NULL | Owner (RLS) |
| name | TEXT | NOT NULL, max 100 | Product display name |
| description | TEXT | NULLABLE | Product details |
| price_cents | INTEGER | NOT NULL, CHECK >= 0 | Price in cents (avoid float) |
| stock | INTEGER | NOT NULL DEFAULT 0, CHECK >= 0 | Available quantity |
| category | TEXT | NULLABLE, max 50 | Category for filtering |
| images | TEXT[] | DEFAULT '{}' | Array of image URLs |
| active | BOOLEAN | NOT NULL DEFAULT true | Visible in catalog |
| archived | BOOLEAN | NOT NULL DEFAULT false | Soft delete flag |
| created_at | TIMESTAMPTZ | NOT NULL DEFAULT now() | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL DEFAULT now() | Last update timestamp |

**Relationships**:
- `merchant_id` → `auth.users.id` (many-to-one)
- `orders.items[]` references `product_id` (many-to-many via JSONB)

**Validation Rules** (from spec FR-001, FR-009, FR-018):
- Name required, max 100 chars
- Price ≥ 0 (stored as cents)
- Stock ≥ 0
- Soft delete: `archived = true` instead of hard delete
- Only `active = true AND archived = false` visible in public catalog

**State Transitions**:
```
Draft → Active (merchant publishes)
Active → Archived (merchant deletes)
Archived → Active (merchant restores)
Active → Inactive (merchant toggles, hidden from catalog)
```

---

### Order
Represents a completed purchase by a customer.

**Attributes**:
| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID | PK, default gen_random_uuid() | Unique identifier |
| merchant_id | UUID | FK → auth.users(id), NOT NULL | Owner (RLS) |
| customer_email | TEXT | NOT NULL | Buyer email |
| items | JSONB | NOT NULL | Array of line items |
| subtotal_cents | INTEGER | NOT NULL, CHECK >= 0 | Sum of line items |
| tax_cents | INTEGER | NOT NULL DEFAULT 0, CHECK >= 0 | Tax amount |
| shipping_cents | INTEGER | NOT NULL DEFAULT 0, CHECK >= 0 | Shipping cost |
| total_cents | INTEGER | NOT NULL, CHECK >= 0 | Grand total |
| status | TEXT | NOT NULL DEFAULT 'pending' | Order state |
| stripe_session_id | TEXT | UNIQUE, NULLABLE | Stripe Checkout session |
| created_at | TIMESTAMPTZ | NOT NULL DEFAULT now() | Order timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL DEFAULT now() | Last update |

**Items JSONB Structure**:
```json
[
  {
    "product_id": "uuid",
    "name": "Product Name",
    "price_cents": 2999,
    "quantity": 2,
    "image": "https://..."
  }
]
```

**Status Values**:
- `pending` - Created, awaiting payment
- `paid` - Payment confirmed (Stripe webhook)
- `fulfilled` - Merchant shipped/delivered
- `cancelled` - Cancelled by merchant/customer
- `refunded` - Refund processed

**Relationships**:
- `merchant_id` → `auth.users.id` (many-to-one)
- `items[].product_id` → `products.id` (reference only, no FK for historical accuracy)

**Validation Rules** (from spec FR-005, FR-006):
- Created only after successful Stripe payment
- `stripe_session_id` unique to prevent duplicates
- Totals calculated server-side (not trusted from client)

---

### CartItem (Client-Side Only)
Shopping cart item stored in Zustand + localStorage.

**Attributes**:
| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| product_id | string | REQUIRED | Reference to Product.id |
| name | string | REQUIRED | Denormalized for display |
| price_cents | number | REQUIRED, ≥ 0 | Denormalized price at add time |
| quantity | number | REQUIRED, ≥ 1 | Current quantity |
| image | string | OPTIONAL | Denormalized image URL |

**Persistence**:
- Key: `cart-storage` in localStorage
- Expiry: 30 days (spec FR-017)
- Schema version: Increment if structure changes

**Operations** (from spec FR-003, FR-004):
- `addItem(product)` - increment if exists, else add with qty=1
- `removeItem(product_id)` - remove entirely
- `updateQuantity(product_id, qty)` - set qty, remove if ≤0
- `clearCart()` - empty array
- `getTotalPrice()` - Σ price_cents × quantity
- `getItemCount()` - Σ quantity

---

### Merchant (Auth User with Role)
Authenticated user with merchant role.

**Attributes** (from Supabase Auth + custom metadata):
| Field | Type | Source | Description |
|-------|------|--------|-------------|
| id | UUID | auth.users.id | PK |
| email | TEXT | auth.users.email | Login email |
| business_name | TEXT | user_metadata | Store name |
| role | TEXT | user_metadata | 'merchant' or 'client' |
| created_at | TIMESTAMPTZ | auth.users.created_at | Registration date |

**Role Assignment**:
- On signup: `role: 'client'` default
- Merchant upgrade: Admin sets `role: 'merchant'` in user_metadata
- RLS policies check `auth.uid() = merchant_id`

---

### Customer (Auth User or Guest)
Authenticated or guest user making purchases.

**Attributes**:
| Field | Type | Source | Description |
|-------|------|--------|-------------|
| id | UUID | auth.users.id (if auth) | PK |
| email | TEXT | auth.users.email or checkout | Contact email |
| role | TEXT | user_metadata | 'client' |
| created_at | TIMESTAMPTZ | auth.users.created_at | Registration date |

**Guest Checkout**:
- No auth required for purchase
- Email collected at Stripe Checkout
- Order linked via `customer_email` only

---

## Database Schema (Supabase SQL)

```sql
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Products table
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id UUID REFERENCES auth.users(id) NOT NULL,
  name TEXT NOT NULL CHECK (char_length(name) <= 100),
  description TEXT,
  price_cents INTEGER NOT NULL CHECK (price_cents >= 0),
  stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  category TEXT CHECK (char_length(category) <= 50),
  images TEXT[] DEFAULT '{}',
  active BOOLEAN NOT NULL DEFAULT true,
  archived BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Orders table
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id UUID REFERENCES auth.users(id) NOT NULL,
  customer_email TEXT NOT NULL,
  items JSONB NOT NULL,
  subtotal_cents INTEGER NOT NULL CHECK (subtotal_cents >= 0),
  tax_cents INTEGER NOT NULL DEFAULT 0 CHECK (tax_cents >= 0),
  shipping_cents INTEGER NOT NULL DEFAULT 0 CHECK (shipping_cents >= 0),
  total_cents INTEGER NOT NULL CHECK (total_cents >= 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'fulfilled', 'cancelled', 'refunded')),
  stripe_session_id TEXT UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Indexes
CREATE INDEX idx_products_merchant ON products(merchant_id);
CREATE INDEX idx_products_active ON products(active, archived) WHERE active = true AND archived = false;
CREATE INDEX idx_orders_merchant ON orders(merchant_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_created ON orders(created_at DESC);
CREATE INDEX idx_orders_stripe_session ON orders(stripe_session_id);

-- Updated at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Row Level Security
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Policies: Merchant owns their data
CREATE POLICY "Merchant CRUD products" ON products
  FOR ALL USING (auth.uid() = merchant_id);

CREATE POLICY "Merchant CRUD orders" ON orders
  FOR ALL USING (auth.uid() = merchant_id);

-- Policy: Public read active products (catalog)
CREATE POLICY "Public read active products" ON products
  FOR SELECT USING (active = true AND archived = false);

-- Function for dashboard metrics (optional, for performance)
CREATE OR REPLACE FUNCTION get_dashboard_metrics(p_merchant_id UUID, p_start_date TIMESTAMPTZ, p_end_date TIMESTAMPTZ)
RETURNS TABLE (
  total_revenue BIGINT,
  order_count BIGINT,
  avg_order_value BIGINT,
  conversion_rate NUMERIC
) LANGUAGE SQL SECURITY DEFINER AS $$
  SELECT 
    COALESCE(SUM(total_cents), 0) as total_revenue,
    COUNT(*) as order_count,
    CASE WHEN COUNT(*) > 0 THEN COALESCE(SUM(total_cents), 0) / COUNT(*) ELSE 0 END as avg_order_value,
    -- Conversion rate would need visitor tracking (separate table)
    0 as conversion_rate
  FROM orders
  WHERE merchant_id = p_merchant_id
    AND created_at >= p_start_date
    AND created_at <= p_end_date
    AND status = 'paid';
$$;
```

---

## TypeScript Types (Generated from Supabase)

```typescript
// src/types/supabase.ts (generated via: supabase gen types typescript)
export type Json = string | number | boolean | null | { [key: string]: Json } | Json[]

export interface Database {
  public: {
    Tables: {
      products: {
        Row: {
          id: string
          merchant_id: string
          name: string
          description: string | null
          price_cents: number
          stock: number
          category: string | null
          images: string[]
          active: boolean
          archived: boolean
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          merchant_id: string
          name: string
          description?: string | null
          price_cents: number
          stock?: number
          category?: string | null
          images?: string[]
          active?: boolean
          archived?: boolean
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          merchant_id?: string
          name?: string
          description?: string | null
          price_cents?: number
          stock?: number
          category?: string | null
          images?: string[]
          active?: boolean
          archived?: boolean
          created_at?: string
          updated_at?: string
        }
      }
      orders: {
        Row: {
          id: string
          merchant_id: string
          customer_email: string
          items: Json
          subtotal_cents: number
          tax_cents: number
          shipping_cents: number
          total_cents: number
          status: 'pending' | 'paid' | 'fulfilled' | 'cancelled' | 'refunded'
          stripe_session_id: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          merchant_id: string
          customer_email: string
          items: Json
          subtotal_cents: number
          tax_cents?: number
          shipping_cents?: number
          total_cents: number
          status?: 'pending' | 'paid' | 'fulfilled' | 'cancelled' | 'refunded'
          stripe_session_id?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          merchant_id?: string
          customer_email?: string
          items?: Json
          subtotal_cents?: number
          tax_cents?: number
          shipping_cents?: number
          total_cents?: number
          status?: 'pending' | 'paid' | 'fulfilled' | 'cancelled' | 'refunded'
          stripe_session_id?: string | null
          created_at?: string
          updated_at?: string
        }
      }
    }
  }
}

// App-specific types
export interface Product {
  id: string
  merchant_id: string
  name: string
  description: string | null
  price_cents: number
  stock: number
  category: string | null
  images: string[]
  active: boolean
  archived: boolean
  created_at: string
  updated_at: string
}

export interface Order {
  id: string
  merchant_id: string
  customer_email: string
  items: OrderItem[]
  subtotal_cents: number
  tax_cents: number
  shipping_cents: number
  total_cents: number
  status: 'pending' | 'paid' | 'fulfilled' | 'cancelled' | 'refunded'
  stripe_session_id: string | null
  created_at: string
  updated_at: string
}

export interface OrderItem {
  product_id: string
  name: string
  price_cents: number
  quantity: number
  image: string | null
}

export interface CartItem {
  product_id: string
  name: string
  price_cents: number
  quantity: number
  image: string | null
}

export interface DashboardMetrics {
  totalRevenueCents: number
  orderCount: number
  averageOrderValueCents: number
  conversionRate: number // 0-100
}

export interface FunnelData {
  stage: 'visitors' | 'cart_additions' | 'checkout_started' | 'purchases'
  count: number
  percentage: number
}
```

---

## Validation Rules Summary

| Entity | Rule | Enforcement |
|--------|------|-------------|
| Product | name required, ≤100 chars | Zod schema + DB CHECK |
| Product | price_cents ≥ 0 | Zod + DB CHECK |
| Product | stock ≥ 0 | Zod + DB CHECK |
| Product | soft delete only | Application logic (archived flag) |
| Order | created only on paid | Stripe webhook / success page |
| Order | stripe_session_id unique | DB UNIQUE constraint |
| Order | totals match items | Server-side calculation |
| CartItem | quantity ≥ 1 | Zustand store logic |
| Cart | 30-day expiry | localStorage timestamp check |
| Merchant | role = 'merchant' for admin | RLS + auth metadata |