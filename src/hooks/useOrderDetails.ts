import { useQuery } from '@tanstack/react-query';
import type { UseQueryResult } from '@tanstack/react-query';
import { ordersApi } from '@/services/api/orders';
import type { Order } from '@/types/order';

type UseOrderDetailsReturn = UseQueryResult<Order | null, Error> & {
  refetch: () => void;
};

export function useOrderDetails(orderId: string): UseOrderDetailsReturn {
  const query = useQuery({
    queryKey: ['order-details', orderId],
    queryFn: () => ordersApi.get(orderId),
    enabled: !!orderId,
    staleTime: 1000 * 60 * 5, // 5 minutes
  });

  return {
    ...query,
    refetch: query.refetch,
  };
}
