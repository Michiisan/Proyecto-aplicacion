import { useMutation, useQueryClient, type UseMutationResult } from '@tanstack/react-query';
import { ordersApi } from '@/services/api/orders';
import type { Order, FulfillmentStatus } from '@/types/order';
import { buildTrackingUrl } from '@/utils/tracking';

const VALID_FULFILLMENT_TRANSITIONS: Record<FulfillmentStatus, FulfillmentStatus[]> = {
  pending: ['processing', 'cancelled'],
  processing: ['packed', 'cancelled'],
  packed: ['shipped', 'cancelled'],
  shipped: ['delivered', 'cancelled'],
  delivered: ['cancelled'],
  cancelled: [],
};

const NEXT_STATUS_LABELS: Record<FulfillmentStatus, string> = {
  pending: 'Procesando',
  processing: 'Empaquetado',
  packed: 'Enviar',
  shipped: 'Entregado',
  delivered: '',
  cancelled: '',
};

interface UpdateFulfillmentVariables {
  id: string;
  fulfillment_status: FulfillmentStatus;
  tracking_number?: string;
  tracking_carrier?: string;
}

interface UseFulfillmentReturn {
  getValidTransitions: (status: FulfillmentStatus) => FulfillmentStatus[];
  canFulfill: (order: Order) => boolean;
  isTrackingRequired: (status: FulfillmentStatus) => boolean;
  getNextStatusLabel: (status: FulfillmentStatus) => string;
  updateFulfillment: UseMutationResult<Order, Error, UpdateFulfillmentVariables, unknown>;
}

export function useFulfillment(): UseFulfillmentReturn {
  const queryClient = useQueryClient();

  const updateFulfillment = useMutation({
    mutationFn: ({
      id,
      fulfillment_status,
      tracking_number,
      tracking_carrier,
    }: {
      id: string;
      fulfillment_status: FulfillmentStatus;
      tracking_number?: string;
      tracking_carrier?: string;
    }) => {
      const tracking_url =
        tracking_number && tracking_carrier
          ? buildTrackingUrl(tracking_carrier, tracking_number)
          : undefined;

      return ordersApi.updateFulfillmentStatus(id, {
        fulfillment_status,
        tracking_number,
        tracking_carrier,
        tracking_url,
      });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-orders'] });
      queryClient.invalidateQueries({ queryKey: ['admin-dashboard'] });
    },
  });

  const getValidTransitions = (status: FulfillmentStatus): FulfillmentStatus[] => {
    return VALID_FULFILLMENT_TRANSITIONS[status] || [];
  };

  const canFulfill = (order: Order): boolean => {
    return order.payment_status === 'paid';
  };

  const isTrackingRequired = (status: FulfillmentStatus): boolean => {
    return status === 'shipped';
  };

  const getNextStatusLabel = (status: FulfillmentStatus): string => {
    return NEXT_STATUS_LABELS[status] || '';
  };

  return {
    getValidTransitions,
    canFulfill,
    isTrackingRequired,
    getNextStatusLabel,
    updateFulfillment,
  };
}
