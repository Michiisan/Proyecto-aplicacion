export type Json = string | number | boolean | null | { [key: string]: Json } | Json[];

export interface Database {
  public: {
    Tables: {
      products: {
        Row: {
          id: string;
          merchant_id: string;
          name: string;
          description: string | null;
          price_cents: number;
          stock: number;
          category: string | null;
          images: string[];
          active: boolean;
          archived: boolean;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          merchant_id: string;
          name: string;
          description?: string | null;
          price_cents: number;
          stock?: number;
          category?: string | null;
          images?: string[];
          active?: boolean;
          archived?: boolean;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          merchant_id?: string;
          name?: string;
          description?: string | null;
          price_cents?: number;
          stock?: number;
          category?: string | null;
          images?: string[];
          active?: boolean;
          archived?: boolean;
          created_at?: string;
          updated_at?: string;
        };
      };
      orders: {
        Row: {
          id: string;
          merchant_id: string;
          customer_email: string;
          items: Json;
          subtotal_cents: number;
          tax_cents: number;
          shipping_cents: number;
          total_cents: number;
          status: 'pending' | 'paid' | 'fulfilled' | 'cancelled' | 'refunded';
          stripe_session_id: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          merchant_id: string;
          customer_email: string;
          items: Json;
          subtotal_cents: number;
          tax_cents?: number;
          shipping_cents?: number;
          total_cents: number;
          status?: 'pending' | 'paid' | 'fulfilled' | 'cancelled' | 'refunded';
          stripe_session_id?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          merchant_id?: string;
          customer_email?: string;
          items?: Json;
          subtotal_cents?: number;
          tax_cents?: number;
          shipping_cents?: number;
          total_cents?: number;
          status?: 'pending' | 'paid' | 'fulfilled' | 'cancelled' | 'refunded';
          stripe_session_id?: string | null;
          created_at?: string;
          updated_at?: string;
        };
      };
    };
  };
}
