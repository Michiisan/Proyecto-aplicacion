/**
 * Mock Products Service - Simula Supabase Products API
 * Solo para desarrollo local sin backend
 * Activar con: VITE_MOCK_PRODUCTS=true en .env.local
 */

import type {
  Product,
  ProductFilters,
  CreateProductInput,
  UpdateProductInput,
  ProductRow,
} from '@/types/product';
import { v4 as uuidv4 } from 'uuid';
import { DEMO_MERCHANT_ID } from './mockAuth';

// ============================================
// DATOS MOCK INICIALES
// ============================================

const MOCK_PRODUCTS: ProductRow[] = [
  {
    id: 'prod_1',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Camiseta Básica Algodón Orgánico',
    description: 'Camiseta 100% algodón orgánico, corte clásico, disponible en varios colores.',
    price_cents: 2999,
    stock: 50,
    category: 'Ropa',
    images: ['https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-01T10:00:00Z',
    updated_at: '2026-12-01T10:00:00Z',
  },
  {
    id: 'prod_2',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Pantalones Chino Slim Fit',
    description: 'Pantalones chinos elásticos, corte moderno, ideales para oficina o casual.',
    price_cents: 4999,
    stock: 30,
    category: 'Ropa',
    images: ['https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-01T10:00:00Z',
    updated_at: '2026-12-01T10:00:00Z',
  },
  {
    id: 'prod_3',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Zapatillas Running Pro',
    description: 'Zapatillas ligeras con amortiguación reactiva, malla transpirable.',
    price_cents: 8999,
    stock: 25,
    category: 'Calzado',
    images: ['https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-02T10:00:00Z',
    updated_at: '2026-12-02T10:00:00Z',
  },
  {
    id: 'prod_4',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Mochila Urban 25L',
    description: 'Mochila resistente al agua, compartimento portátil 15", organizador interno.',
    price_cents: 5999,
    stock: 20,
    category: 'Accesorios',
    images: ['https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-02T10:00:00Z',
    updated_at: '2026-12-02T10:00:00Z',
  },
  {
    id: 'prod_5',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Reloj Inteligente Sport',
    description:
      'Monitor ritmo cardíaco, GPS, notificaciones, 7 días batería, resistente al agua 50m.',
    price_cents: 19999,
    stock: 15,
    category: 'Electrónica',
    images: ['https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-03T10:00:00Z',
    updated_at: '2026-12-03T10:00:00Z',
  },
  {
    id: 'prod_6',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Auriculares Cancelación Ruido',
    description: 'Bluetooth 5.0, ANC híbrido, 30h batería, carga rápida 5min=1h.',
    price_cents: 14999,
    stock: 18,
    category: 'Electrónica',
    images: ['https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-03T10:00:00Z',
    updated_at: '2026-12-03T10:00:00Z',
  },
  {
    id: 'prod_7',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Chaqueta Impermeable Ligera',
    description: 'Tejido técnico transpirable, costuras selladas, se pliega en su bolsillo.',
    price_cents: 7999,
    stock: 22,
    category: 'Ropa',
    images: ['https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-04T10:00:00Z',
    updated_at: '2026-12-04T10:00:00Z',
  },
  {
    id: 'prod_8',
    merchant_id: DEMO_MERCHANT_ID,
    name: 'Botella Térmica 500ml',
    description: 'Acero inoxidable, doble pared, mantiene frío 24h / calor 12h, libre BPA.',
    price_cents: 2499,
    stock: 40,
    category: 'Accesorios',
    images: ['https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=400'],
    active: true,
    archived: false,
    created_at: '2026-12-04T10:00:00Z',
    updated_at: '2026-12-04T10:00:00Z',
  },
];

// ============================================
// STORAGE KEYS
// ============================================

const STORAGE_KEY = 'mock_products';
const STORAGE_VERSION_KEY = 'mock_products_version';
const CURRENT_VERSION = 3; // Incrementado para usar DEMO_MERCHANT_ID consistente
const MERCHANT_ID = DEMO_MERCHANT_ID;

// ============================================
// HELPERS
// ============================================

function getStoredProducts(): ProductRow[] {
  if (typeof window === 'undefined') return [...MOCK_PRODUCTS];
  try {
    // Verificar versión para migrar datos si cambió
    const storedVersion = parseInt(localStorage.getItem(STORAGE_VERSION_KEY) || '0', 10);
    if (storedVersion < CURRENT_VERSION) {
      // Versión antigua o sin versión: resetear a datos actuales
      localStorage.setItem(STORAGE_KEY, JSON.stringify(MOCK_PRODUCTS));
      localStorage.setItem(STORAGE_VERSION_KEY, String(CURRENT_VERSION));
      return [...MOCK_PRODUCTS];
    }

    const stored = localStorage.getItem(STORAGE_KEY);
    if (stored) return JSON.parse(stored);
    // Primera vez: guardar datos iniciales
    localStorage.setItem(STORAGE_KEY, JSON.stringify(MOCK_PRODUCTS));
    localStorage.setItem(STORAGE_VERSION_KEY, String(CURRENT_VERSION));
    return [...MOCK_PRODUCTS];
  } catch {
    return [...MOCK_PRODUCTS];
  }
}

function saveProducts(products: ProductRow[]): void {
  if (typeof window !== 'undefined') {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(products));
  }
}

function simulateLatency(ms: number = 300): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}

function applyFilters(products: ProductRow[], filters?: ProductFilters): ProductRow[] {
  let result = [...products];

  // Filtro active/archived
  if (filters?.activeOnly !== false) {
    result = result.filter(p => p.active && !p.archived);
  } else if (filters?.archived) {
    result = result.filter(p => p.archived);
  }

  // Categoría
  if (filters?.category) {
    result = result.filter(p => p.category === filters.category);
  }

  // Búsqueda por nombre
  if (filters?.search) {
    const search = filters.search.toLowerCase();
    result = result.filter(p => p.name.toLowerCase().includes(search));
  }

  // Rango de precio
  if (filters?.minPrice !== undefined) {
    result = result.filter(p => p.price_cents >= filters.minPrice!);
  }
  if (filters?.maxPrice !== undefined) {
    result = result.filter(p => p.price_cents <= filters.maxPrice!);
  }

  // Ordenación
  const sortBy = filters?.sortBy || 'created_at';
  const sortOrder = filters?.sortOrder || 'desc';
  result.sort((a, b) => {
    const aVal = a[sortBy];
    const bVal = b[sortBy];
    // Handle null/undefined values
    if (aVal == null && bVal == null) return 0;
    if (aVal == null) return sortOrder === 'asc' ? -1 : 1;
    if (bVal == null) return sortOrder === 'asc' ? 1 : -1;
    if (aVal < bVal) return sortOrder === 'asc' ? -1 : 1;
    if (aVal > bVal) return sortOrder === 'asc' ? 1 : -1;
    return 0;
  });

  return result;
}

function mapRowToProduct(row: ProductRow): Product {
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

// ============================================
// MOCK API
// ============================================

export const mockProductsApi = {
  async list(filters?: ProductFilters): Promise<{ data: Product[]; count: number }> {
    await simulateLatency(200);

    const allProducts = getStoredProducts();
    const filtered = applyFilters(allProducts, filters);

    const count = filtered.length;

    // Paginación
    const page = filters?.page || 0;
    const pageSize = filters?.pageSize || 12;
    const from = page * pageSize;
    const to = from + pageSize;
    const paginated = filtered.slice(from, to);

    return {
      data: paginated.map(mapRowToProduct),
      count,
    };
  },

  async get(id: string): Promise<Product | null> {
    await simulateLatency(150);

    const allProducts = getStoredProducts();
    const product = allProducts.find(p => p.id === id);
    return product ? mapRowToProduct(product) : null;
  },

  async create(input: CreateProductInput): Promise<Product> {
    await simulateLatency(400);

    const allProducts = getStoredProducts();

    const now = new Date().toISOString();
    const newProduct: ProductRow = {
      id: `prod_${uuidv4().replace(/-/g, '').slice(0, 16)}`,
      merchant_id: MERCHANT_ID,
      name: input.name,
      description: input.description || null,
      price_cents: input.price_cents,
      stock: input.stock || 0,
      category: input.category || null,
      images: (input.images || []).filter(img => img && img.trim() !== ''),
      active: input.active ?? true,
      archived: false,
      created_at: now,
      updated_at: now,
    };

    const updated = [newProduct, ...allProducts];
    saveProducts(updated);

    return mapRowToProduct(newProduct);
  },

  async update(id: string, input: UpdateProductInput): Promise<Product> {
    await simulateLatency(300);

    const allProducts = getStoredProducts();
    const index = allProducts.findIndex(p => p.id === id);

    if (index === -1) {
      throw new Error('Producto no encontrado');
    }

    const updatedProduct = {
      ...allProducts[index],
      ...input,
      images: input.images
        ? input.images.filter(img => img && img.trim() !== '')
        : allProducts[index].images,
      updated_at: new Date().toISOString(),
    };

    allProducts[index] = updatedProduct;
    saveProducts(allProducts);

    return mapRowToProduct(updatedProduct);
  },

  async delete(id: string): Promise<void> {
    await simulateLatency(200);

    const allProducts = getStoredProducts();
    const filtered = allProducts.filter(p => p.id !== id);
    saveProducts(filtered);
  },

  async restore(id: string): Promise<Product> {
    await simulateLatency(300);

    const allProducts = getStoredProducts();
    const index = allProducts.findIndex(p => p.id === id);

    if (index === -1) {
      throw new Error('Producto no encontrado');
    }

    const restored = {
      ...allProducts[index],
      archived: false,
      updated_at: new Date().toISOString(),
    };

    allProducts[index] = restored;
    saveProducts(allProducts);

    return mapRowToProduct(restored);
  },

  // Utilidades para testing/debug
  _reset(): void {
    if (typeof window !== 'undefined') {
      localStorage.removeItem(STORAGE_KEY);
    }
  },

  _getAll(): ProductRow[] {
    return getStoredProducts();
  },
};

// ============================================
// DETECTOR DE MODO MOCK
// ============================================
// SECURITY NOTE: This intentionally does NOT check import.meta.env.DEV
// This is a MOCK-FIRST PORTFOLIO PROJECT - mock mode IS production mode.
// There is no real backend (Supabase/Stripe). The app runs entirely on localStorage.
// Deploy target: Vercel with VITE_MOCK_*=true env vars.
// Adding && import.meta.env.DEV would BREAK the live portfolio deployment.
// See: project-decisions.md "Mock-first offline e-commerce"
export function isMockProductsEnabled(): boolean {
  return import.meta.env.VITE_MOCK_PRODUCTS === 'true';
}
