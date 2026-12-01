import { describe, it, expect } from 'vitest';
import type { ProductFilters } from '@/types/product';

// Helper functions for filter logic (extracted from ProductFilters component for testability)
export function buildSearchParams(filters: ProductFilters): URLSearchParams {
  const params = new URLSearchParams();
  if (filters.category) params.set('category', filters.category);
  if (filters.search) params.set('search', filters.search);
  if (filters.minPrice !== undefined && filters.minPrice > 0)
    params.set('minPrice', filters.minPrice.toString());
  if (filters.maxPrice !== undefined && filters.maxPrice < 100000)
    params.set('maxPrice', filters.maxPrice.toString());
  if (filters.sortBy && filters.sortBy !== 'created_at')
    params.set('sortBy', filters.sortBy);
  if (filters.sortOrder && filters.sortOrder !== 'desc')
    params.set('sortOrder', filters.sortOrder);
  return params;
}

export function parseSearchParams(searchParams: URLSearchParams): ProductFilters {
  return {
    category: searchParams.get('category') || undefined,
    search: searchParams.get('search') || undefined,
    minPrice: searchParams.get('minPrice')
      ? Number(searchParams.get('minPrice'))
      : undefined,
    maxPrice: searchParams.get('maxPrice')
      ? Number(searchParams.get('maxPrice'))
      : undefined,
    sortBy: (searchParams.get('sortBy') as ProductFilters['sortBy']) || 'created_at',
    sortOrder: (searchParams.get('sortOrder') as ProductFilters['sortOrder']) || 'desc',
    activeOnly: true,
  };
}

export function filterProducts(
  products: Array<{ category: string | null; name: string; price_cents: number }>,
  filters: ProductFilters
): typeof products {
  return products.filter(product => {
    if (filters.category && product.category !== filters.category) return false;
    if (
      filters.search &&
      !product.name.toLowerCase().includes(filters.search.toLowerCase())
    )
      return false;
    if (filters.minPrice !== undefined && product.price_cents < filters.minPrice)
      return false;
    if (filters.maxPrice !== undefined && product.price_cents > filters.maxPrice)
      return false;
    return true;
  });
}

export function sortProducts(
  products: Array<{ name: string; price_cents: number; created_at: string; updated_at: string }>,
  sortBy: ProductFilters['sortBy'],
  sortOrder: ProductFilters['sortOrder']
): typeof products {
  return [...products].sort((a, b) => {
    let comparison = 0;
    switch (sortBy) {
      case 'name':
        comparison = a.name.localeCompare(b.name);
        break;
      case 'price_cents':
        comparison = a.price_cents - b.price_cents;
        break;
      case 'created_at':
        comparison =
          new Date(a.created_at).getTime() - new Date(b.created_at).getTime();
        break;
      case 'updated_at':
        comparison =
          new Date(a.updated_at).getTime() - new Date(b.updated_at).getTime();
        break;
    }
    return sortOrder === 'asc' ? comparison : -comparison;
  });
}

describe('Product Filters Logic', () => {
  const mockProducts = [
    {
      id: '1',
      name: 'Laptop Gaming',
      category: 'Electrónica',
      price_cents: 129999,
      created_at: '2024-01-15T10:00:00Z',
      updated_at: '2024-01-15T10:00:00Z',
    },
    {
      id: '2',
      name: 'Mouse Inalámbrico',
      category: 'Electrónica',
      price_cents: 2999,
      created_at: '2024-02-20T10:00:00Z',
      updated_at: '2024-02-20T10:00:00Z',
    },
    {
      id: '3',
      name: 'Camiseta Básica',
      category: 'Ropa',
      price_cents: 1999,
      created_at: '2024-03-10T10:00:00Z',
      updated_at: '2024-03-10T10:00:00Z',
    },
    {
      id: '4',
      name: 'Zapatillas Running',
      category: 'Deportes',
      price_cents: 8999,
      created_at: '2024-04-05T10:00:00Z',
      updated_at: '2024-04-05T10:00:00Z',
    },
  ];

  describe('buildSearchParams', () => {
    it('should build empty params for empty filters', () => {
      const params = buildSearchParams({});
      expect(params.toString()).toBe('');
    });

    it('should include category when provided', () => {
      const params = buildSearchParams({ category: 'Electrónica' });
      expect(params.get('category')).toBe('Electrónica');
    });

    it('should include search term when provided', () => {
      const params = buildSearchParams({ search: 'laptop' });
      expect(params.get('search')).toBe('laptop');
    });

    it('should include minPrice when > 0', () => {
      const params = buildSearchParams({ minPrice: 1000 });
      expect(params.get('minPrice')).toBe('1000');
    });

    it('should not include minPrice when 0', () => {
      const params = buildSearchParams({ minPrice: 0 });
      expect(params.has('minPrice')).toBe(false);
    });

    it('should include maxPrice when < 100000', () => {
      const params = buildSearchParams({ maxPrice: 50000 });
      expect(params.get('maxPrice')).toBe('50000');
    });

    it('should not include maxPrice when >= 100000', () => {
      const params = buildSearchParams({ maxPrice: 100000 });
      expect(params.has('maxPrice')).toBe(false);
    });

    it('should include sortBy when not default', () => {
      const params = buildSearchParams({ sortBy: 'price_cents' });
      expect(params.get('sortBy')).toBe('price_cents');
    });

    it('should not include sortBy when default', () => {
      const params = buildSearchParams({ sortBy: 'created_at' });
      expect(params.has('sortBy')).toBe(false);
    });

    it('should include sortOrder when not default', () => {
      const params = buildSearchParams({ sortOrder: 'asc' });
      expect(params.get('sortOrder')).toBe('asc');
    });

    it('should not include sortOrder when default', () => {
      const params = buildSearchParams({ sortOrder: 'desc' });
      expect(params.has('sortOrder')).toBe(false);
    });

    it('should combine multiple filters', () => {
      const params = buildSearchParams({
        category: 'Electrónica',
        search: 'laptop',
        minPrice: 1000,
        maxPrice: 50000,
        sortBy: 'price_cents',
        sortOrder: 'asc',
      });
      expect(params.get('category')).toBe('Electrónica');
      expect(params.get('search')).toBe('laptop');
      expect(params.get('minPrice')).toBe('1000');
      expect(params.get('maxPrice')).toBe('50000');
      expect(params.get('sortBy')).toBe('price_cents');
      expect(params.get('sortOrder')).toBe('asc');
    });
  });

  describe('parseSearchParams', () => {
    it('should parse category', () => {
      const params = new URLSearchParams('category=Electrónica');
      const filters = parseSearchParams(params);
      expect(filters.category).toBe('Electrónica');
    });

    it('should parse search', () => {
      const params = new URLSearchParams('search=laptop');
      const filters = parseSearchParams(params);
      expect(filters.search).toBe('laptop');
    });

    it('should parse minPrice as number', () => {
      const params = new URLSearchParams('minPrice=1000');
      const filters = parseSearchParams(params);
      expect(filters.minPrice).toBe(1000);
    });

    it('should parse maxPrice as number', () => {
      const params = new URLSearchParams('maxPrice=50000');
      const filters = parseSearchParams(params);
      expect(filters.maxPrice).toBe(50000);
    });

    it('should parse sortBy', () => {
      const params = new URLSearchParams('sortBy=price_cents');
      const filters = parseSearchParams(params);
      expect(filters.sortBy).toBe('price_cents');
    });

    it('should parse sortOrder', () => {
      const params = new URLSearchParams('sortOrder=asc');
      const filters = parseSearchParams(params);
      expect(filters.sortOrder).toBe('asc');
    });

    it('should use defaults when params missing', () => {
      const params = new URLSearchParams('');
      const filters = parseSearchParams(params);
      expect(filters.sortBy).toBe('created_at');
      expect(filters.sortOrder).toBe('desc');
      expect(filters.activeOnly).toBe(true);
    });
  });

  describe('filterProducts', () => {
    it('should return all products when no filters', () => {
      const result = filterProducts(mockProducts, {});
      expect(result).toHaveLength(4);
    });

    it('should filter by category', () => {
      const result = filterProducts(mockProducts, { category: 'Electrónica' });
      expect(result).toHaveLength(2);
      expect(result.every(p => p.category === 'Electrónica')).toBe(true);
    });

    it('should filter by search term (case insensitive)', () => {
      const result = filterProducts(mockProducts, { search: 'laptop' });
      expect(result).toHaveLength(1);
      expect(result[0].name).toBe('Laptop Gaming');
    });

    it('should filter by minPrice', () => {
      const result = filterProducts(mockProducts, { minPrice: 5000 });
      expect(result).toHaveLength(2);
      expect(result.every(p => p.price_cents >= 5000)).toBe(true);
    });

    it('should filter by maxPrice', () => {
      const result = filterProducts(mockProducts, { maxPrice: 5000 });
      expect(result).toHaveLength(2);
      expect(result.every(p => p.price_cents <= 5000)).toBe(true);
    });

    it('should filter by price range', () => {
      const result = filterProducts(mockProducts, { minPrice: 3000, maxPrice: 10000 });
      expect(result).toHaveLength(1); // Only Zapatillas Running (8999) in this range
      expect(result.every(p => p.price_cents >= 3000 && p.price_cents <= 10000)).toBe(true);
    });

    it('should combine multiple filters', () => {
      const result = filterProducts(mockProducts, {
        category: 'Electrónica',
        minPrice: 5000,
      });
      expect(result).toHaveLength(1);
      expect(result[0].name).toBe('Laptop Gaming');
    });
  });

  describe('sortProducts', () => {
    it('should sort by name ascending', () => {
      const result = sortProducts(mockProducts, 'name', 'asc');
      expect(result.map(p => p.name)).toEqual([
        'Camiseta Básica',
        'Laptop Gaming',
        'Mouse Inalámbrico',
        'Zapatillas Running',
      ]);
    });

    it('should sort by name descending', () => {
      const result = sortProducts(mockProducts, 'name', 'desc');
      expect(result.map(p => p.name)).toEqual([
        'Zapatillas Running',
        'Mouse Inalámbrico',
        'Laptop Gaming',
        'Camiseta Básica',
      ]);
    });

    it('should sort by price ascending', () => {
      const result = sortProducts(mockProducts, 'price_cents', 'asc');
      expect(result.map(p => p.price_cents)).toEqual([1999, 2999, 8999, 129999]);
    });

    it('should sort by price descending', () => {
      const result = sortProducts(mockProducts, 'price_cents', 'desc');
      expect(result.map(p => p.price_cents)).toEqual([129999, 8999, 2999, 1999]);
    });

    it('should sort by created_at ascending', () => {
      const result = sortProducts(mockProducts, 'created_at', 'asc');
      expect(result.map(p => p.created_at)).toEqual([
        '2024-01-15T10:00:00Z',
        '2024-02-20T10:00:00Z',
        '2024-03-10T10:00:00Z',
        '2024-04-05T10:00:00Z',
      ]);
    });

    it('should sort by created_at descending (default)', () => {
      const result = sortProducts(mockProducts, 'created_at', 'desc');
      expect(result.map(p => p.created_at)).toEqual([
        '2024-04-05T10:00:00Z',
        '2024-03-10T10:00:00Z',
        '2024-02-20T10:00:00Z',
        '2024-01-15T10:00:00Z',
      ]);
    });

    it('should not mutate original array', () => {
      const original = [...mockProducts];
      sortProducts(mockProducts, 'name', 'asc');
      expect(mockProducts).toEqual(original);
    });
  });

  describe('round-trip: buildSearchParams -> parseSearchParams', () => {
    it('should preserve filters through round-trip', () => {
      const originalFilters: ProductFilters = {
        category: 'Electrónica',
        search: 'laptop',
        minPrice: 1000,
        maxPrice: 50000,
        sortBy: 'price_cents',
        sortOrder: 'asc',
        activeOnly: true,
      };

      const params = buildSearchParams(originalFilters);
      const parsed = parseSearchParams(params);

      expect(parsed.category).toBe(originalFilters.category);
      expect(parsed.search).toBe(originalFilters.search);
      expect(parsed.minPrice).toBe(originalFilters.minPrice);
      expect(parsed.maxPrice).toBe(originalFilters.maxPrice);
      expect(parsed.sortBy).toBe(originalFilters.sortBy);
      expect(parsed.sortOrder).toBe(originalFilters.sortOrder);
      expect(parsed.activeOnly).toBe(originalFilters.activeOnly);
    });
  });
});