import { useMemo, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useProductsData } from '@/hooks/useProducts';
import { ProductGrid } from '@/components/catalog/ProductGrid';
import { ProductFilters } from '@/components/catalog/ProductFilters';

const PAGE_SIZE = 12;

export function Home() {
  const [searchParams] = useSearchParams();
  const [page, setPage] = useState(0);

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
      page,
      pageSize: PAGE_SIZE,
    }),
    [searchParams, page]
  );

  const { products, totalCount, isLoading, error, refetch } = useProductsData(filters);
  const pageCount = Math.ceil(totalCount / PAGE_SIZE);

  // Extract unique categories from products during render
  const categories = useMemo(() => {
    if (!products) return [];
    return [...new Set(products.map(p => p.category).filter(Boolean))] as string[];
  }, [products]);

  const handlePageChange = (newPage: number) => {
    setPage(newPage);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  return (
    <div className="flex-1">
      <div className="mb-12 text-center">
        <h1 className="text-4xl font-bold text-[var(--color-text)] mb-4">Catálogo de Productos</h1>
        <p className="text-lg text-[var(--color-text-muted)] max-w-2xl mx-auto">
          Explora nuestra selección de productos. Usa los filtros para encontrar exactamente lo que
          buscas.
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

      <ProductGrid products={products} isLoading={isLoading} />

      {pageCount > 1 && (
        <nav
          className="mt-8 flex items-center justify-center gap-2"
          aria-label="Paginación de productos"
        >
          <button
            onClick={() => handlePageChange(page - 1)}
            disabled={page === 0}
            className="px-4 py-2 rounded-lg border border-[var(--color-border)] text-[var(--color-text)] hover:bg-[var(--color-border)] disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
            aria-label="Página anterior"
          >
            Anterior
          </button>
          <span className="px-4 py-2 text-[var(--color-text-muted)]" aria-current="page">
            Página {page + 1} de {pageCount}
          </span>
          <button
            onClick={() => handlePageChange(page + 1)}
            disabled={page >= pageCount - 1}
            className="px-4 py-2 rounded-lg border border-[var(--color-border)] text-[var(--color-text)] hover:bg-[var(--color-border)] disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
            aria-label="Página siguiente"
          >
            Siguiente
          </button>
        </nav>
      )}
    </div>
  );
}
