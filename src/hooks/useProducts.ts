import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { productsApi } from '@/services/api/products';
import { queryKeys, invalidateKeys } from '@/services/api/queryKeys';
import type {
  Product,
  ProductFilters,
  CreateProductInput,
  UpdateProductInput,
} from '@/types/product';

export function useProducts(filters?: ProductFilters) {
  return useQuery({
    queryKey: queryKeys.products(filters),
    queryFn: () => productsApi.list(filters),
    staleTime: 1000 * 60 * 5, // 5 minutes
  });
}

export function useProductsData(filters?: ProductFilters) {
  const { data, isLoading, error, refetch } = useProducts(filters);
  return {
    products: data?.data || [],
    totalCount: data?.count || 0,
    isLoading,
    error,
    refetch,
  };
}

export function useProduct(id: string) {
  return useQuery({
    queryKey: queryKeys.product(id),
    queryFn: () => productsApi.get(id),
    enabled: !!id,
    staleTime: 1000 * 60 * 5,
  });
}

export function useCreateProduct() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (input: CreateProductInput) => productsApi.create(input),
    onMutate: async newProduct => {
      await queryClient.cancelQueries({ queryKey: queryKeys.products() });
      const previousProducts = queryClient.getQueryData<Product[]>(queryKeys.products());
      queryClient.setQueryData<Product[]>(queryKeys.products(), old => [
        ...(old || []),
        {
          ...newProduct,
          id: 'temp-' + Date.now(),
          merchant_id: '',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString(),
        } as Product,
      ]);
      return { previousProducts };
    },
    onError: (_err, _variables, context) => {
      if (context?.previousProducts) {
        queryClient.setQueryData(queryKeys.products(), context.previousProducts);
      }
    },
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: invalidateKeys.products() });
    },
  });
}

export function useUpdateProduct() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, input }: { id: string; input: UpdateProductInput }) =>
      productsApi.update(id, input),
    onMutate: async ({ id, input }) => {
      await queryClient.cancelQueries({ queryKey: queryKeys.products() });
      const previousProducts = queryClient.getQueryData<Product[]>(queryKeys.products());
      queryClient.setQueryData<Product[]>(queryKeys.products(), old =>
        (old || []).map(p =>
          p.id === id ? { ...p, ...input, updated_at: new Date().toISOString() } : p
        )
      );
      return { previousProducts };
    },
    onError: (_err, _variables, context) => {
      if (context?.previousProducts) {
        queryClient.setQueryData(queryKeys.products(), context.previousProducts);
      }
    },
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: invalidateKeys.products() });
    },
  });
}

export function useDeleteProduct() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => productsApi.delete(id),
    onMutate: async id => {
      await queryClient.cancelQueries({ queryKey: queryKeys.products() });
      const previousProducts = queryClient.getQueryData<Product[]>(queryKeys.products());
      queryClient.setQueryData<Product[]>(queryKeys.products(), old =>
        (old || []).map(p => (p.id === id ? { ...p, archived: true } : p))
      );
      return { previousProducts };
    },
    onError: (_err, _variables, context) => {
      if (context?.previousProducts) {
        queryClient.setQueryData(queryKeys.products(), context.previousProducts);
      }
    },
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: invalidateKeys.products() });
    },
  });
}

export function useRestoreProduct() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => productsApi.restore(id),
    onSettled: () => {
      queryClient.invalidateQueries({ queryKey: invalidateKeys.products() });
    },
  });
}
