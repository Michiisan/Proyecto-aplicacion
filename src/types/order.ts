import type { Json } from './supabase';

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
  status: 'pending' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded';
  stripe_session_id: string | null;
  created_at: string;
  updated_at: string;
}

export interface OrderFilters {
  status?: Order['status'][];
  dateFrom?: string; // ISO date
  dateTo?: string; // ISO date
  customerEmail?: string;
  page?: number;
  pageSize?: number;
  sortBy?: 'created_at' | 'total_cents' | 'status';
  sortOrder?: 'asc' | 'desc';
}

export interface DateRange {
  from: string; // ISO date
  to: string; // ISO date
}

export interface DashboardMetrics {
  totalRevenueCents: number;
  orderCount: number;
  averageOrderValueCents: number;
  conversionRate: number; // 0-100
}

export interface FunnelData {
  stage: 'visitors' | 'cart_additions' | 'checkout_started' | 'purchases';
  count: number;
  percentage: number;
}

export interface StripeCheckoutSession {
  id: string;
  customer_email: string;
  line_items?: Array<{
    price_data: {
      unit_amount: number;
      currency: string;
      product_data: { name: string; images?: string[] };
    };
    quantity: number;
  }>;
  items?: Array<{
    product_id: string;
    name: string;
    price_cents: number;
    quantity: number;
    image?: string;
  }>;
  amount_total: number;
  amount_subtotal: number;
  amount_tax: number | null;
  shipping_cost: { amount_total: number } | null;
  metadata?: Record<string, string>;
}

// Supabase generated types
export interface OrderRow {
  id: string;
  merchant_id: string;
  customer_email: string;
  items: Json;
  subtotal_cents: number;
  tax_cents: number;
  shipping_cents: number;
  total_cents: number;
  status: 'pending' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded';
  stripe_session_id: string | null;
  created_at: string;
  updated_at: string;
}

export interface OrderInsert {
  id?: string;
  merchant_id: string;
  customer_email: string;
  items: Json;
  subtotal_cents: number;
  tax_cents?: number;
  shipping_cents?: number;
  total_cents: number;
  status?: 'pending' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded';
  stripe_session_id?: string | null;
  created_at?: string;
  updated_at?: string;
}

export interface OrderUpdate {
  id?: string;
  merchant_id?: string;
  customer_email?: string;
  items?: Json;
  subtotal_cents?: number;
  tax_cents?: number;
  shipping_cents?: number;
  total_cents?: number;
  status?: 'pending' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded';
  stripe_session_id?: string | null;
  created_at?: string;
  updated_at?: string;
}
