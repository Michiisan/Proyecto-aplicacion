import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { ordersApi } from '@/services/api/orders';
import { useAuthStore } from '@/stores/authStore';
import type { Order, OrderFilters, DateRange } from '@/types/order';

export function useOrders(filters?: OrderFilters) {
  const user = useAuthStore(state => state.user);
  const customerEmail = user?.email;

  return useQuery({
    queryKey: ['customer-orders', filters, customerEmail],
    queryFn: () => ordersApi.listCustomerOrders(filters, customerEmail),
    staleTime: 1000 * 60 * 5, // 5 minutes
    enabled: !!customerEmail, // Only fetch if user is logged in
  });
}

export function useAdminOrders(filters?: OrderFilters) {
  return useQuery({
    queryKey: ['admin-orders', filters],
    queryFn: () => ordersApi.list(filters),
    staleTime: 1000 * 60 * 5, // 5 minutes
  });
}

export function useOrder(id: string) {
  return useQuery({
    queryKey: ['admin-order', id],
    queryFn: () => ordersApi.get(id),
    enabled: !!id,
    staleTime: 1000 * 60 * 5,
  });
}

export function useUpdateOrderStatus() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, status }: { id: string; status: Order['status'] }) =>
      ordersApi.updateStatus(id, status),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-orders'] });
      queryClient.invalidateQueries({ queryKey: ['admin-dashboard'] });
    },
  });
}

export function useDashboardMetrics(dateRange: DateRange) {
  return useQuery({
    queryKey: ['admin-dashboard-metrics', dateRange],
    queryFn: () => ordersApi.getMetrics(dateRange),
    staleTime: 1000 * 60 * 5,
  });
}

export function useFunnelData(dateRange: DateRange) {
  return useQuery({
    queryKey: ['admin-funnel', dateRange],
    queryFn: () => ordersApi.getFunnel(dateRange),
    staleTime: 1000 * 60 * 5,
  });
}

export function useRealtimeOrders() {
  // TODO: Implement Supabase Realtime subscription for orders
  // This would subscribe to changes and invalidate queries
  return { subscribe: () => {}, unsubscribe: () => {} };
}
