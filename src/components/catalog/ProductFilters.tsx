import { useState, useCallback, useEffect } from 'react';
import { useSearchParams } from 'react-router-dom';
import { Select } from '@/components/ui/Select';
import { Input } from '@/components/ui/Input';
import { Slider } from '@/components/ui/Slider';
import { Button } from '@/components/ui/Button';
import { useDebounce } from '@/hooks/useDebounce';
import { formatCurrencyUSD } from '@/utils/format';

interface ProductFiltersProps {
  categories: string[];
  initialFilters?: {
    category?: string;
    search?: string;
    minPrice?: number;
    maxPrice?: number;
    sortBy?: string;
    sortOrder?: 'asc' | 'desc';
  };
}

export function ProductFilters({ categories, initialFilters = {} }: ProductFiltersProps) {
  const [searchParams, setSearchParams] = useSearchParams();
  const [category, setCategory] = useState(
    initialFilters.category || searchParams.get('category') || ''
  );
  const [search, setSearch] = useState(initialFilters.search || searchParams.get('search') || '');
  const [minPrice, setMinPrice] = useState(
    initialFilters.minPrice || Number(searchParams.get('minPrice')) || 0
  );
  const [maxPrice, setMaxPrice] = useState(
    initialFilters.maxPrice || Number(searchParams.get('maxPrice')) || 100000
  );
  const [sortBy, setSortBy] = useState(
    initialFilters.sortBy || searchParams.get('sortBy') || 'created_at'
  );
  const [sortOrder, setSortOrder] = useState<'asc' | 'desc'>(
    initialFilters.sortOrder || (searchParams.get('sortOrder') as 'asc' | 'desc') || 'desc'
  );

  const debouncedSearch = useDebounce(search, 300);
  const debouncedMinPrice = useDebounce(minPrice, 300);
  const debouncedMaxPrice = useDebounce(maxPrice, 300);

  const updateFilters = useCallback(() => {
    const params = new URLSearchParams();
    if (category) params.set('category', category);
    if (debouncedSearch) params.set('search', debouncedSearch);
    if (debouncedMinPrice > 0) params.set('minPrice', debouncedMinPrice.toString());
    if (debouncedMaxPrice < 100000) params.set('maxPrice', debouncedMaxPrice.toString());
    if (sortBy !== 'created_at') params.set('sortBy', sortBy);
    if (sortOrder !== 'desc') params.set('sortOrder', sortOrder);
    setSearchParams(params, { replace: true });
  }, [
    category,
    debouncedSearch,
    debouncedMinPrice,
    debouncedMaxPrice,
    sortBy,
    sortOrder,
    setSearchParams,
  ]);

  // Update URL when filters change
  useEffect(() => {
    updateFilters();
  }, [updateFilters]);

  const handleClear = () => {
    setCategory('');
    setSearch('');
    setMinPrice(0);
    setMaxPrice(100000);
    setSortBy('created_at');
    setSortOrder('desc');
    setSearchParams({}, { replace: true });
  };

  const hasActiveFilters =
    category || debouncedSearch || debouncedMinPrice > 0 || debouncedMaxPrice < 100000;

  return (
    <div className="bg-[var(--color-surface-elevated)] border border-[var(--color-border)] rounded-lg p-4 mb-6">
      <div className="flex flex-col sm:flex-row gap-4 items-start sm:items-center justify-between mb-4">
        <h2 className="text-lg font-semibold text-[var(--color-text)]">Filtros</h2>
        {hasActiveFilters && (
          <Button variant="ghost" size="sm" onClick={handleClear}>
            Limpiar filtros
          </Button>
        )}
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <div className="lg:col-span-2">
          <Input
            label="Buscar"
            placeholder="Nombre del producto..."
            value={search}
            onChange={e => setSearch(e.target.value)}
            aria-label="Buscar productos"
          />
        </div>

        <div>
          <Select
            label="Categoría"
            options={[
              { value: '', label: 'Todas' },
              ...categories.map(c => ({ value: c, label: c })),
            ]}
            value={category}
            onChange={setCategory}
            placeholder="Todas las categorías"
          />
        </div>

        <div className="lg:col-span-2">
          <Slider
            label="Rango de precio (USD)"
            min={0}
            max={100000}
            step={100}
            value={[minPrice, maxPrice]}
            onChange={value => {
              const [min, max] = value as [number, number];
              setMinPrice(min);
              setMaxPrice(max);
            }}
            showValues
            formatValue={v => formatCurrencyUSD(v)}
          />
        </div>

        <div>
          <Select
            label="Ordenar por"
            options={[
              { value: 'created_at', label: 'Más recientes' },
              { value: 'name', label: 'Nombre (A-Z)' },
              { value: 'price_cents', label: 'Precio: menor a mayor' },
              { value: 'updated_at', label: 'Actualizados recientemente' },
            ]}
            value={sortBy}
            onChange={setSortBy}
          />
        </div>
      </div>
    </div>
  );
}
