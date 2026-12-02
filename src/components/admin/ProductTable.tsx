import { useMemo } from 'react';
import {
  useTable,
  flexRender,
  type SortingState,
  type PaginationState,
} from '@tanstack/react-table';
import {
  createColumnHelper,
  rowSortingFeature,
  columnVisibilityFeature,
} from '@tanstack/table-core';
import type { Product } from '@/types/product';
import { Button } from '@/components/ui/Button';
import { Badge } from '@/components/ui/Badge';
import { formatCurrency } from '@/utils/format';

interface ProductTableProps {
  products: Product[];
  isLoading: boolean;
  onEdit: (product: Product) => void;
  onArchive: (product: Product) => void;
  onRestore: (product: Product) => void;
  onDelete: (product: Product) => void;
  pageCount: number;
  currentPage: number;
  onPageChange: (page: number) => void;
  pageSize: number;
  onPageSizeChange: (pageSize: number) => void;
  sorting: SortingState;
  onSortingChange: (sorting: SortingState) => void;
}

const columnHelper = createColumnHelper();

export function ProductTable({
  products,
  isLoading,
  onEdit,
  onArchive,
  onRestore,
  onDelete,
  pageCount,
  currentPage,
  onPageChange,
  pageSize,
  onPageSizeChange,
  sorting,
  onSortingChange,
}: ProductTableProps) {
  // Create columns with access to callbacks via closure
  const columns = useMemo(
    () => [
      columnHelper.accessor('name', {
        header: 'Nombre',
        cell: info => info.getValue(),
      }),
      columnHelper.accessor('category', {
        header: 'Categoría',
        cell: info => info.getValue() || '—',
      }),
      columnHelper.accessor('price_cents', {
        header: 'Precio',
        cell: info => formatCurrency(info.getValue()),
      }),
      columnHelper.accessor('stock', {
        header: 'Stock',
        cell: info => info.getValue(),
      }),
      columnHelper.accessor('active', {
        header: 'Estado',
        cell: info => (
          <Badge variant={info.getValue() ? 'success' : 'default'}>
            {info.getValue() ? 'Activo' : 'Inactivo'}
          </Badge>
        ),
      }),
      columnHelper.accessor('archived', {
        header: 'Archivado',
        cell: info => (
          <Badge variant={info.getValue() ? 'warning' : 'default'}>
            {info.getValue() ? 'Sí' : 'No'}
          </Badge>
        ),
      }),
      columnHelper.display({
        id: 'actions',
        header: 'Acciones',
        cell: info => {
          const product = info.row.original as Product;
          return (
            <div className="flex items-center gap-2">
              <Button variant="ghost" size="sm" onClick={() => onEdit(product)}>
                Editar
              </Button>
              {product.archived ? (
                <Button variant="ghost" size="sm" onClick={() => onRestore(product)}>
                  Restaurar
                </Button>
              ) : (
                <Button variant="ghost" size="sm" onClick={() => onArchive(product)}>
                  Archivar
                </Button>
              )}
              <Button
                variant="ghost"
                size="sm"
                className="text-red-600 hover:text-red-700"
                onClick={() => onDelete(product)}
              >
                Eliminar
              </Button>
            </div>
          );
        },
      }),
    ],
    [onEdit, onArchive, onRestore, onDelete]
  );

  const table = useTable({
    data: products,
    columns,
    state: {
      sorting,
      pagination: {
        pageIndex: currentPage,
        pageSize,
      } as PaginationState,
    },
    onSortingChange: (updater: SortingState | ((prev: SortingState) => SortingState)) => {
      onSortingChange(typeof updater === 'function' ? updater(sorting) : updater);
    },
    onPaginationChange: (
      updater: PaginationState | ((prev: PaginationState) => PaginationState)
    ) => {
      const next =
        typeof updater === 'function' ? updater({ pageIndex: currentPage, pageSize }) : updater;
      onPageChange(next.pageIndex);
      onPageSizeChange(next.pageSize);
    },
    manualPagination: true,
    manualSorting: true,
    pageCount,
    features: {
      rowSortingFeature,
      columnVisibilityFeature,
    },
  });

  if (isLoading) {
    return (
      <div className="overflow-x-auto">
        <table className="w-full">
          <thead>
            <tr className="border-b border-gray-200">
              {columns.map((col, i) => (
                <th
                  key={i}
                  className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
                >
                  {col.id === 'actions' ? 'Acciones' : String(col.id)}
                </th>
              ))}
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-200">
            {Array.from({ length: 5 }).map((_, i) => (
              <tr key={i}>
                {columns.map((_, j) => (
                  <td key={j} className="px-4 py-3">
                    <div className="h-4 bg-gray-200 animate-pulse rounded w-3/4" />
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    );
  }

  if (products.length === 0) {
    return (
      <div className="text-center py-12">
        <p className="text-gray-500 mb-4">No hay productos</p>
      </div>
    );
  }

  return (
    <div className="overflow-x-auto">
      <table className="min-w-full divide-y divide-gray-200">
        <thead className="bg-gray-50">
          {table.getHeaderGroups().map(headerGroup => (
            <tr key={headerGroup.id}>
              {headerGroup.headers.map(header => (
                <th
                  key={header.id}
                  className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer hover:bg-gray-100 select-none"
                  onClick={header.column.getToggleSortingHandler()}
                  style={{ userSelect: 'none' }}
                >
                  <div className="flex items-center gap-1">
                    {flexRender(header.column.columnDef.header, header.getContext())}
                    {{
                      asc: ' ↑',
                      desc: ' ↓',
                    }[header.column.getIsSorted() as string] ?? null}
                  </div>
                </th>
              ))}
            </tr>
          ))}
        </thead>
        <tbody className="bg-white divide-y divide-gray-200">
          {table.getRowModel().rows.map(row => (
            <tr key={row.id} className="hover:bg-gray-50">
              {row.getVisibleCells().map(cell => (
                <td key={cell.id} className="px-4 py-3 whitespace-nowrap text-sm text-gray-900">
                  {flexRender(cell.column.columnDef.cell, cell.getContext())}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
