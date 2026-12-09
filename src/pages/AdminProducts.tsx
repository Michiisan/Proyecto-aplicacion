import { useState, useCallback, Suspense, lazy } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useToast } from '@/components/ui/ToastContext';
import { Button } from '@/components/ui/Button';
import { productsApi } from '@/services/api/products';
import type { Product, ProductFilters } from '@/types/product';
import type { SortingState } from '@tanstack/react-table';
import type { ProductFormData } from '@/utils/validation';

// Lazy load heavy TanStack Table component and Dialog for code splitting
const ProductTable = lazy(() =>
  import('@/components/admin/ProductTable').then(m => ({ default: m.ProductTable }))
);
const ProductDialog = lazy(() =>
  import('@/components/admin/ProductDialog').then(m => ({ default: m.ProductDialog }))
);

const PAGE_SIZE = 10;

export function AdminProducts() {
  const queryClient = useQueryClient();
  const { showToast } = useToast();
  const [filters, setFilters] = useState<ProductFilters>({
    page: 0,
    pageSize: PAGE_SIZE,
    sortBy: 'created_at',
    sortOrder: 'desc',
    activeOnly: false,
  });
  const [sorting, setSorting] = useState<SortingState>([{ id: 'created_at', desc: true }]);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editingProduct, setEditingProduct] = useState<Product | null>(null);
  const [dialogLoading, setDialogLoading] = useState(false);

  // Fetch products
  const { data, isLoading } = useQuery({
    queryKey: ['admin-products', filters],
    queryFn: () => productsApi.list(filters),
    placeholderData: prev => prev,
  });

  // Create product mutation
  const createMutation = useMutation({
    mutationFn: (input: ProductFormData) => productsApi.create(input),
    onSuccess: () => {
      showToast({ type: 'success', title: 'Producto creado correctamente' });
      setDialogOpen(false);
      queryClient.invalidateQueries({ queryKey: ['admin-products'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al crear producto' });
    },
  });

  // Update product mutation
  const updateMutation = useMutation({
    mutationFn: ({ id, input }: { id: string; input: Partial<ProductFormData> }) =>
      productsApi.update(id, input),
    onSuccess: () => {
      showToast({ type: 'success', title: 'Producto actualizado correctamente' });
      setDialogOpen(false);
      setEditingProduct(null);
      queryClient.invalidateQueries({ queryKey: ['admin-products'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al actualizar producto' });
    },
  });

  // Archive/Restore product mutation
  const archiveMutation = useMutation({
    mutationFn: ({ id, archived }: { id: string; archived: boolean }) =>
      productsApi.update(id, { archived }),
    onSuccess: (_, { archived }) => {
      showToast({
        type: 'success',
        title: archived ? 'Producto archivado' : 'Producto restaurado',
      });
      queryClient.invalidateQueries({ queryKey: ['admin-products'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al archivar/restaurar producto' });
    },
  });

  // Delete product mutation (hard delete)
  const deleteMutation = useMutation({
    mutationFn: (id: string) => productsApi.delete(id),
    onSuccess: () => {
      showToast({ type: 'success', title: 'Producto eliminado correctamente' });
      queryClient.invalidateQueries({ queryKey: ['admin-products'] });
    },
    onError: (error: Error) => {
      showToast({ type: 'error', title: error.message || 'Error al eliminar producto' });
    },
  });

  // Handle form submit
  const handleSubmit = useCallback(
    async (formData: ProductFormData) => {
      setDialogLoading(true);
      try {
        if (editingProduct) {
          await updateMutation.mutateAsync({ id: editingProduct.id, input: formData });
        } else {
          await createMutation.mutateAsync(formData);
        }
      } finally {
        setDialogLoading(false);
      }
    },
    [editingProduct, createMutation, updateMutation]
  );

  // Handle edit
  const handleEdit = useCallback((product: Product) => {
    setEditingProduct(product);
    setDialogOpen(true);
  }, []);

  // Handle archive/restore
  const handleArchive = useCallback(
    (product: Product) => {
      archiveMutation.mutate({ id: product.id, archived: !product.archived });
    },
    [archiveMutation]
  );

  // Handle delete (hard delete)
  const handleDelete = useCallback(
    (product: Product) => {
      if (
        window.confirm(
          `¿Eliminar definitivamente "${product.name}"? Esta acción no se puede deshacer.`
        )
      ) {
        deleteMutation.mutate(product.id);
      }
    },
    [deleteMutation]
  );

  // Handle filter changes
  const handleFilterChange = useCallback((newFilters: Partial<ProductFilters>) => {
    setFilters(prev => ({ ...prev, ...newFilters, page: 0 }));
  }, []);

  // Handle sorting change - update both sorting state and filters
  const handleSortingChange = useCallback((newSorting: SortingState) => {
    setSorting(newSorting);
    if (newSorting.length > 0) {
      const sortBy = newSorting[0].id as ProductFilters['sortBy'];
      const sortOrder = newSorting[0].desc ? 'desc' : 'asc';
      setFilters(prev => ({ ...prev, sortBy, sortOrder, page: 0 }));
    }
  }, []);

  const products = data?.data || [];
  const totalCount = data?.count || 0;
  const pageCount = Math.ceil(totalCount / PAGE_SIZE);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-[var(--color-text)]">Productos</h1>
          <p className="text-[var(--color-text-muted)] mt-1">Gestiona tu catálogo de productos</p>
        </div>
        <Button
          onClick={() => {
            setEditingProduct(null);
            setDialogOpen(true);
          }}
        >
          Nuevo producto
        </Button>
      </div>

      {/* Filters */}
      <div className="bg-[var(--color-surface-elevated)] rounded-lg shadow-sm border border-[var(--color-border)] p-4">
        <div className="flex flex-col sm:flex-row gap-4">
          <div className="flex-1">
            <label htmlFor="search" className="sr-only">
              Buscar productos
            </label>
            <input
              id="search"
              type="text"
              placeholder="Buscar por nombre..."
              className="w-full px-3 py-2 border border-[var(--color-border)] rounded-md focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] bg-[var(--color-surface)] text-[var(--color-text)] placeholder-[var(--color-text-muted)]"
              value={filters.search || ''}
              onChange={e => handleFilterChange({ search: e.target.value || undefined })}
            />
          </div>
          <select
            className="px-3 py-2 border border-[var(--color-border)] rounded-md focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] bg-[var(--color-surface)] text-[var(--color-text)]"
            value={filters.category || ''}
            onChange={e => handleFilterChange({ category: e.target.value || undefined })}
          >
            <option value="">Todas las categorías</option>
            <option value="Electrónica">Electrónica</option>
            <option value="Ropa">Ropa</option>
            <option value="Hogar">Hogar</option>
            <option value="Deportes">Deportes</option>
            <option value="Libros">Libros</option>
            <option value="Juguetes">Juguetes</option>
            <option value="Salud y Belleza">Salud y Belleza</option>
            <option value="Automóvil">Automóvil</option>
            <option value="Otro">Otro</option>
          </select>
          <select
            className="px-3 py-2 border border-[var(--color-border)] rounded-md focus:outline-none focus:ring-2 focus:ring-[var(--color-primary)] bg-[var(--color-surface)] text-[var(--color-text)]"
            value={filters.activeOnly ? 'active' : filters.archived ? 'archived' : 'all'}
            onChange={e => {
              const val = e.target.value;
              if (val === 'active') handleFilterChange({ activeOnly: true, archived: false });
              else if (val === 'archived')
                handleFilterChange({ activeOnly: false, archived: true });
              else handleFilterChange({ activeOnly: false, archived: false });
            }}
          >
            <option value="all">Todos los estados</option>
            <option value="active">Activos</option>
            <option value="archived">Archivados</option>
            <option value="inactive">Inactivos</option>
          </select>
        </div>
      </div>

      {/* Product Table */}
      <div className="bg-[var(--color-surface-elevated)] rounded-lg shadow-sm border border-[var(--color-border)]">
        <Suspense
          fallback={<div className="h-80 animate-pulse bg-[var(--color-border)] rounded" />}
        >
          <ProductTable
            products={products}
            isLoading={isLoading}
            onEdit={handleEdit}
            onArchive={handleArchive}
            onRestore={handleArchive}
            onDelete={handleDelete}
            pageCount={pageCount}
            currentPage={filters.page || 0}
            onPageChange={page => setFilters(prev => ({ ...prev, page }))}
            pageSize={PAGE_SIZE}
            onPageSizeChange={pageSize => setFilters(prev => ({ ...prev, pageSize, page: 0 }))}
            sorting={sorting}
            onSortingChange={handleSortingChange}
          />
        </Suspense>
      </div>

      {/* Pagination info */}
      <div className="flex items-center justify-between text-sm text-[var(--color-text-muted)]">
        <p>
          Mostrando {products.length > 0 ? (filters.page || 0) * PAGE_SIZE + 1 : 0} a{' '}
          {Math.min(((filters.page || 0) + 1) * PAGE_SIZE, totalCount)} de {totalCount} productos
        </p>
      </div>

      {/* Product Dialog */}
      <ProductDialog
        isOpen={dialogOpen}
        onClose={() => {
          setDialogOpen(false);
          setEditingProduct(null);
        }}
        onSubmit={handleSubmit}
        product={editingProduct}
        isLoading={dialogLoading || createMutation.isPending || updateMutation.isPending}
      />
    </div>
  );
}
