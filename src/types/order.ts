import type { Json } from './supabase';

export interface OrderItem {
  product_id: string;
  name: string;
  price_cents: number;
  quantity: number;
  image: string | null;
}

// New enums for dual status system
export type PaymentStatus = 'pending' | 'paid' | 'partially_refunded' | 'refunded' | 'failed';
export type FulfillmentStatus =
  'pending' | 'processing' | 'packed' | 'shipped' | 'delivered' | 'cancelled';
export type LegacyOrderStatus =
  'pending' | 'paid' | 'processing' | 'shipped' | 'delivered' | 'cancelled' | 'refunded';

export interface Order {
  id: string;
  merchant_id: string;
  customer_email: string;
  items: OrderItem[];
  subtotal_cents: number;
  tax_cents: number;
  shipping_cents: number;
  total_cents: number;
  // Legacy status (derived from payment_status + fulfillment_status)
  status: LegacyOrderStatus;
  // New dual status fields
  payment_status: PaymentStatus;
  fulfillment_status: FulfillmentStatus;
  // Tracking fields
  tracking_number: string | null;
  tracking_carrier: string | null;
  tracking_url: string | null;
  // Fulfillment timestamps
  shipped_at: string | null;
  delivered_at: string | null;
  processed_at: string | null;
  packed_at: string | null;
  stripe_session_id: string | null;
  created_at: string;
  updated_at: string;
}

export interface OrderFilters {
  status?: LegacyOrderStatus[];
  payment_status?: PaymentStatus[];
  fulfillment_status?: FulfillmentStatus[];
  dateFrom?: string; // ISO date
  dateTo?: string; // ISO date
  customerEmail?: string;
  page?: number;
  pageSize?: number;
  sortBy?: 'created_at' | 'total_cents' | 'status' | 'payment_status' | 'fulfillment_status';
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

// Supabase generated types (matching DB schema)
export interface OrderRow {
  id: string;
  merchant_id: string;
  customer_email: string;
  items: Json;
  subtotal_cents: number;
  tax_cents: number;
  shipping_cents: number;
  total_cents: number;
  status: LegacyOrderStatus;
  payment_status: PaymentStatus;
  fulfillment_status: FulfillmentStatus;
  tracking_number: string | null;
  tracking_carrier: string | null;
  tracking_url: string | null;
  shipped_at: string | null;
  delivered_at: string | null;
  processed_at: string | null;
  packed_at: string | null;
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
  status?: LegacyOrderStatus;
  payment_status?: PaymentStatus;
  fulfillment_status?: FulfillmentStatus;
  tracking_number?: string | null;
  tracking_carrier?: string | null;
  tracking_url?: string | null;
  shipped_at?: string | null;
  delivered_at?: string | null;
  processed_at?: string | null;
  packed_at?: string | null;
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
  status?: LegacyOrderStatus;
  payment_status?: PaymentStatus;
  fulfillment_status?: FulfillmentStatus;
  tracking_number?: string | null;
  tracking_carrier?: string | null;
  tracking_url?: string | null;
  shipped_at?: string | null;
  delivered_at?: string | null;
  processed_at?: string | null;
  packed_at?: string | null;
  stripe_session_id?: string | null;
  created_at?: string;
  updated_at?: string;
}

// API Request/Response types
export interface FulfillmentUpdateRequest {
  fulfillment_status: FulfillmentStatus;
  tracking_number?: string;
  tracking_carrier?: string;
  tracking_url?: string;
}

export interface PaymentStatusUpdateRequest {
  payment_status: PaymentStatus;
}

export interface CarrierTemplate {
  name: string;
  urlTemplate: string; // {tracking} placeholder
}
