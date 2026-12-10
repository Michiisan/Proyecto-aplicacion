import { getSupabase } from '@/services/supabase';
import type {
  Product,
  ProductFilters,
  CreateProductInput,
  UpdateProductInput,
  ProductRow,
} from '@/types/product';
import { handleApiError } from './errors';
import { mockProductsApi, isMockProductsEnabled } from '@/services/mockProducts';

function mapProductRow(row: ProductRow): Product {
  return {
    id: row.id,
    merchant_id: row.merchant_id,
    name: row.name,
    description: row.description,
    price_cents: row.price_cents,
    stock: row.stock,
    category: row.category,
    images: row.images,
    active: row.active,
    archived: row.archived,
    created_at: row.created_at,
    updated_at: row.updated_at,
  };
}

export const productsApi = {
  async list(filters?: ProductFilters): Promise<{ data: Product[]; count: number }> {
    // MOCK MODE: Usar mock products sin Supabase
    if (isMockProductsEnabled()) {
      return mockProductsApi.list(filters);
    }

    // REAL MODE: Usar Supabase
    try {
      // Build count query
      let countQuery = getSupabase().from('products').select('*', { count: 'exact', head: true });

      // Apply same filters to count
      if (filters?.activeOnly !== false) {
        countQuery = countQuery.eq('active', true).eq('archived', false);
      }

      if (filters?.category) {
        countQuery = countQuery.eq('category', filters.category);
      }

      if (filters?.search) {
        countQuery = countQuery.ilike('name', `%${filters.search}%`);
      }

      if (filters?.minPrice !== undefined) {
        countQuery = countQuery.gte('price_cents', filters.minPrice);
      }

      if (filters?.maxPrice !== undefined) {
        countQuery = countQuery.lte('price_cents', filters.maxPrice);
      }

      // Build data query
      let query = getSupabase().from('products').select('*');

      // Apply filters
      if (filters?.activeOnly !== false) {
        query = query.eq('active', true).eq('archived', false);
      }

      if (filters?.category) {
        query = query.eq('category', filters.category);
      }

      if (filters?.search) {
        query = query.ilike('name', `%${filters.search}%`);
      }

      if (filters?.minPrice !== undefined) {
        query = query.gte('price_cents', filters.minPrice);
      }

      if (filters?.maxPrice !== undefined) {
        query = query.lte('price_cents', filters.maxPrice);
      }

      // Sorting
      const sortBy = filters?.sortBy || 'created_at';
      const sortOrder = filters?.sortOrder || 'desc';
      query = query.order(sortBy, { ascending: sortOrder === 'asc' });

      // Pagination
      const page = filters?.page || 0;
      const pageSize = filters?.pageSize || 12;
      const from = page * pageSize;
      const to = from + pageSize - 1;
      query = query.range(from, to);

      const [{ count, error: countError }, { data, error }] = await Promise.all([
        countQuery,
        query,
      ]);

      if (countError) throw handleApiError(countError);
      if (error) throw handleApiError(error);
      return { data: (data || []).map(mapProductRow), count: count || 0 };
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async get(id: string): Promise<Product | null> {
    // MOCK MODE
    if (isMockProductsEnabled()) {
      return mockProductsApi.get(id);
    }

    // REAL MODE
    try {
      const { data, error } = await getSupabase()
        .from('products')
        .select('*')
        .eq('id', id)
        .single();

      if (error) {
        if (error.code === 'PGRST116') return null; // Not found
        throw handleApiError(error);
      }
      return data ? mapProductRow(data) : null;
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async create(input: CreateProductInput): Promise<Product> {
    // MOCK MODE
    if (isMockProductsEnabled()) {
      return mockProductsApi.create(input);
    }

    // REAL MODE
    try {
      const {
        data: { user },
      } = await getSupabase().auth.getUser();
      if (!user) throw new Error('Unauthorized');

      // Filter out empty strings from images array
      const filteredImages = (input.images || []).filter(img => img && img.trim() !== '');

      const { data, error } = await getSupabase()
        .from('products')
        .insert({
          merchant_id: user.id,
          name: input.name,
          description: input.description,
          price_cents: input.price_cents,
          stock: input.stock || 0,
          category: input.category,
          images: filteredImages,
          active: input.active ?? true,
          archived: false,
        })
        .select()
        .single();

      if (error) throw handleApiError(error);
      return mapProductRow(data);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async update(id: string, input: UpdateProductInput): Promise<Product> {
    // MOCK MODE
    if (isMockProductsEnabled()) {
      return mockProductsApi.update(id, input);
    }

    // REAL MODE
    try {
      // Filter out empty strings from images array if provided
      const updateData = { ...input };
      if (updateData.images) {
        updateData.images = updateData.images.filter(img => img && img.trim() !== '');
      }

      const { data, error } = await getSupabase()
        .from('products')
        .update({
          ...updateData,
          updated_at: new Date().toISOString(),
        })
        .eq('id', id)
        .select()
        .single();

      if (error) throw handleApiError(error);
      return mapProductRow(data);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async delete(id: string): Promise<void> {
    // MOCK MODE
    if (isMockProductsEnabled()) {
      return mockProductsApi.delete(id);
    }

    // REAL MODE
    try {
      const { error } = await getSupabase().from('products').delete().eq('id', id);

      if (error) throw handleApiError(error);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async restore(id: string): Promise<Product> {
    // MOCK MODE
    if (isMockProductsEnabled()) {
      return mockProductsApi.restore(id);
    }

    // REAL MODE
    try {
      const { data, error } = await getSupabase()
        .from('products')
        .update({ archived: false, updated_at: new Date().toISOString() })
        .eq('id', id)
        .select()
        .single();

      if (error) throw handleApiError(error);
      return mapProductRow(data);
    } catch (error) {
      throw handleApiError(error);
    }
  },
};
