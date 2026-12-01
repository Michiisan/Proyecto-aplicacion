export interface Product {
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
}

export interface ProductFilters {
  category?: string;
  search?: string;
  minPrice?: number; // cents
  maxPrice?: number; // cents
  activeOnly?: boolean; // default true for public, false for admin
  archived?: boolean; // filter by archived status
  page?: number;
  pageSize?: number;
  sortBy?: 'name' | 'price_cents' | 'created_at' | 'updated_at';
  sortOrder?: 'asc' | 'desc';
}

export interface CreateProductInput {
  name: string;
  description?: string;
  price_cents: number;
  stock: number;
  category?: string;
  images?: string[];
  active?: boolean;
}

export interface UpdateProductInput {
  name?: string;
  description?: string;
  price_cents?: number;
  stock?: number;
  category?: string;
  images?: string[];
  active?: boolean;
  archived?: boolean;
}

// Supabase generated types
export interface ProductRow {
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
}

export interface ProductInsert {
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
}

export interface ProductUpdate {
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
}
