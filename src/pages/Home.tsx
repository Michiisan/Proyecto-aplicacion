import { useMemo } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useProducts } from '@/hooks/useProducts';
import { ProductGrid } from '@/components/catalog/ProductGrid';
import { ProductFilters } from '@/components/catalog/ProductFilters';
import { Header } from '@/components/layout/Header';
import { Footer } from '@/components/layout/Footer';

export function Home() {
  const [searchParams] = useSearchParams();

  const filters = useMemo(
    () => ({
      category: searchParams.get('category') || undefined,
      search: searchParams.get('search') || undefined,
      minPrice: searchParams.get('minPrice') ? Number(searchParams.get('minPrice')) : undefined,
      maxPrice: searchParams.get('maxPrice') ? Number(searchParams.get('maxPrice')) : undefined,
      sortBy:
        (searchParams.get('sortBy') as 'name' | 'price_cents' | 'created_at' | 'updated_at') ||
        'created_at',
      sortOrder: (searchParams.get('sortOrder') as 'asc' | 'desc') || 'desc',
      activeOnly: true,
    }),
    [searchParams]
  );

  const { data: products, isLoading, error, refetch } = useProducts(filters);

  // Extract unique categories from products during render
  const categories = useMemo(() => {
    if (!products) return [];
    return [...new Set(products.map(p => p.category).filter(Boolean))] as string[];
  }, [products]);

  return (
    <div className="min-h-screen flex flex-col">
      <Header />
      <main className="flex-1 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 w-full">
        <div className="mb-12 text-center">
          <h1 className="text-4xl font-bold text-[var(--color-text)] mb-4">
            Catálogo de Productos
          </h1>
          <p className="text-lg text-[var(--color-text-muted)] max-w-2xl mx-auto">
            Explora nuestra selección de productos. Usa los filtros para encontrar exactamente lo
            que buscas.
          </p>
        </div>

        <ProductFilters categories={categories} initialFilters={filters} />

        {error && (
          <div
            className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-lg mb-6"
            role="alert"
          >
            <p>Error al cargar productos: {error.message}</p>
            <button onClick={() => refetch()} className="mt-2 text-sm underline">
              Reintentar
            </button>
          </div>
        )}

        <ProductGrid products={products || []} isLoading={isLoading} />
      </main>
      <Footer />
    </div>
  );
}
