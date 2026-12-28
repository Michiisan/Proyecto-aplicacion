import { getSupabase } from '@/services/supabase';
import type {
  Order,
  OrderFilters,
  DateRange,
  DashboardMetrics,
  FunnelData,
  OrderItem,
  StripeCheckoutSession,
  OrderRow,
  FulfillmentUpdateRequest,
  PaymentStatusUpdateRequest,
} from '@/types/order';
import { handleApiError } from './errors';
import { getSupabaseUrl } from '@/utils/env';
import { mockCreateOrderFromStripe, isMockCheckoutEnabled } from '@/services/mockCheckout';
import { mockOrdersApi, isMockOrdersEnabled } from '@/services/mockOrders';

function mapOrderRow(row: OrderRow): Order {
  return {
    id: row.id,
    merchant_id: row.merchant_id,
    customer_email: row.customer_email,
    items: row.items as unknown as OrderItem[],
    subtotal_cents: row.subtotal_cents,
    tax_cents: row.tax_cents,
    shipping_cents: row.shipping_cents,
    total_cents: row.total_cents,
    status: row.status,
    payment_status: row.payment_status,
    fulfillment_status: row.fulfillment_status,
    tracking_number: row.tracking_number,
    tracking_carrier: row.tracking_carrier,
    tracking_url: row.tracking_url,
    shipped_at: row.shipped_at,
    delivered_at: row.delivered_at,
    processed_at: row.processed_at,
    packed_at: row.packed_at,
    stripe_session_id: row.stripe_session_id,
    created_at: row.created_at,
    updated_at: row.updated_at,
  };
}

export const ordersApi = {
  async list(filters?: OrderFilters): Promise<Order[]> {
    // MOCK MODE: Delegar a mockOrdersApi con merchant_id del usuario actual
    if (isMockOrdersEnabled()) {
      const { useAuthStore } = await import('@/stores/authStore');
      const currentUser = useAuthStore.getState().user;
      const merchantId = currentUser?.id;
      const result = await mockOrdersApi.list(filters, merchantId);
      return result.data;
    }

    try {
      let query = getSupabase().from('orders').select('*');

      if (filters?.status?.length) {
        query = query.in('status', filters.status);
      }

      if (filters?.dateFrom) {
        query = query.gte('created_at', filters.dateFrom);
      }

      if (filters?.dateTo) {
        query = query.lte('created_at', filters.dateTo);
      }

      if (filters?.customerEmail) {
        query = query.ilike('customer_email', `%${filters.customerEmail}%`);
      }

      const sortBy = filters?.sortBy || 'created_at';
      const sortOrder = filters?.sortOrder || 'desc';
      query = query.order(sortBy, { ascending: sortOrder === 'asc' });

      const page = filters?.page || 1;
      const pageSize = filters?.pageSize || 20;
      const from = (page - 1) * pageSize;
      const to = from + pageSize - 1;
      query = query.range(from, to);

      const { data, error } = await query;
      if (error) throw handleApiError(error);
      return (data || []).map(mapOrderRow);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async get(id: string): Promise<Order | null> {
    // MOCK MODE: Delegar a mockOrdersApi con merchant_id del usuario actual
    if (isMockOrdersEnabled()) {
      const { useAuthStore } = await import('@/stores/authStore');
      const currentUser = useAuthStore.getState().user;
      const merchantId = currentUser?.id;
      return mockOrdersApi.get(id, merchantId);
    }

    try {
      const { data, error } = await getSupabase().from('orders').select('*').eq('id', id).single();

      if (error) {
        if (error.code === 'PGRST116') return null;
        throw handleApiError(error);
      }
      return data ? mapOrderRow(data) : null;
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async createFromStripe(session: StripeCheckoutSession): Promise<Order> {
    // MOCK MODE: Simular creación de orden sin Supabase
    if (isMockCheckoutEnabled()) {
      const order = await mockCreateOrderFromStripe(
        session as unknown as import('@/services/mockCheckout').MockCheckoutSession
      );
      // Persist the order to mockOrdersApi so it appears in customer history and admin panel
      const { mockOrdersApi } = await import('@/services/mockOrders');

      // Convert Order to OrderRow format for storage
      const orderRow = {
        id: order.id,
        merchant_id: order.merchant_id,
        customer_email: order.customer_email,
        items: order.items as unknown as OrderRow['items'],
        subtotal_cents: order.subtotal_cents,
        tax_cents: order.tax_cents,
        shipping_cents: order.shipping_cents,
        total_cents: order.total_cents,
        status: order.status,
        payment_status: order.payment_status,
        fulfillment_status: order.fulfillment_status,
        tracking_number: order.tracking_number,
        tracking_carrier: order.tracking_carrier,
        tracking_url: order.tracking_url,
        shipped_at: order.shipped_at,
        delivered_at: order.delivered_at,
        processed_at: order.processed_at,
        packed_at: order.packed_at,
        stripe_session_id: order.stripe_session_id,
        created_at: order.created_at,
        updated_at: order.updated_at,
      };
      mockOrdersApi._addOrder(orderRow);
      return order;
    }

    // REAL MODE: Usar Supabase
    try {
      const {
        data: { user },
      } = await getSupabase().auth.getUser();

      // For guest checkout (no authenticated user), we rely on the webhook to create the order.
      // If the webhook hasn't processed yet, we'll poll for the order using the RPC function
      // which bypasses RLS (SECURITY DEFINER runs with service_role privileges).
      if (!user) {
        // Poll for order created by webhook (max 10 attempts, 1 second interval)
        for (let attempt = 0; attempt < 10; attempt++) {
          await new Promise(resolve => setTimeout(resolve, 1000));
          const { data: existingOrder, error: fetchError } = await getSupabase().rpc(
            'get_order_by_session_id',
            { p_session_id: session.id }
          );

          if (!fetchError && existingOrder) {
            // RPC returns the row directly (not an array)
            return mapOrderRow(existingOrder as OrderRow);
          }
          if (fetchError && fetchError.code !== 'PGRST116') {
            throw handleApiError(fetchError);
          }
        }
        throw new Error('Order not created yet. Please refresh the page.');
      }

      // First, check if order already exists (created by webhook) - search by session_id only
      const { data: existingOrder, error: fetchError } = await getSupabase()
        .from('orders')
        .select('*')
        .eq('stripe_session_id', session.id)
        .single();

      if (!fetchError && existingOrder) {
        // Order already exists (created by webhook), return it
        return mapOrderRow(existingOrder);
      }

      // If not found (PGRST116 = no rows), create it as fallback
      if (fetchError && fetchError.code !== 'PGRST116') {
        throw handleApiError(fetchError);
      }

      // Use session.items from verify-checkout (already transformed) or fallback to line_items
      const sourceItems = session.items || session.line_items || [];

      const items = sourceItems.map((item: Record<string, unknown>) => {
        // Handle both formats: verified items (with product_id, name, price_cents) and raw line_items
        const hasDirectProps = 'product_id' in item || 'name' in item || 'price_cents' in item;
        const priceData = item.price_data as
          { unit_amount?: number; product_data?: { name?: string; images?: string[] } } | undefined;
        return {
          product_id: hasDirectProps
            ? String(item.product_id || '') || priceData?.product_data?.name || ''
            : priceData?.product_data?.name || '',
          name: hasDirectProps
            ? String(item.name || '') || priceData?.product_data?.name || 'Unknown Product'
            : priceData?.product_data?.name || 'Unknown Product',
          price_cents: hasDirectProps
            ? Number(item.price_cents || 0) || priceData?.unit_amount || 0
            : priceData?.unit_amount || 0,
          quantity: Number(item.quantity || 1),
          image: hasDirectProps
            ? String(item.image || '') || priceData?.product_data?.images?.[0] || null
            : priceData?.product_data?.images?.[0] || null,
        };
      });

      const subtotal_cents = session.amount_subtotal;
      const tax_cents = session.amount_tax || 0;
      const shipping_cents = session.shipping_cost?.amount_total || 0;
      const total_cents = session.amount_total;

      // Get merchant_id from session metadata (set during checkout creation in cartStore)
      const merchantId = session.metadata?.merchant_id;
      if (!merchantId) {
        throw new Error('Cannot determine merchant_id for order creation');
      }

      // SECURITY: Validate that the authenticated user matches the customer_email
      // This prevents users from creating orders for other customers
      if (user.email && session.customer_email && user.email !== session.customer_email) {
        throw new Error('Unauthorized: customer email mismatch');
      }

      // SECURITY: In fallback mode (webhook didn't fire), we should not allow creating orders
      // for arbitrary merchants. The webhook (using service role) is the primary order creator.
      // This fallback only runs when the webhook hasn't processed yet, so we verify the session
      // belongs to the current user by checking the customer_email matches.
      // The merchant_id comes from the cart at checkout time (validated in cartStore).

      const { data, error } = await getSupabase()
        .from('orders')
        .insert({
          merchant_id: merchantId,
          customer_email: session.customer_email,
          items,
          subtotal_cents,
          tax_cents,
          shipping_cents,
          total_cents,
          status: 'processing',
          stripe_session_id: session.id,
        })
        .select()
        .single();

      if (error) throw handleApiError(error);
      return mapOrderRow(data);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async updateStatus(id: string, status: Order['status']): Promise<Order> {
    try {
      const { data, error } = await getSupabase()
        .from('orders')
        .update({ status, updated_at: new Date().toISOString() })
        .eq('id', id)
        .select()
        .single();

      if (error) throw handleApiError(error);
      return mapOrderRow(data);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async getMetrics(dateRange: DateRange): Promise<DashboardMetrics> {
    try {
      const {
        data: { user },
      } = await getSupabase().auth.getUser();
      if (!user) throw new Error('Unauthorized');

      // Use the database function for better performance
      const { data, error } = await getSupabase().rpc('get_dashboard_metrics', {
        p_merchant_id: user.id,
        p_start_date: dateRange.from,
        p_end_date: dateRange.to,
      });

      if (error) throw handleApiError(error);

      const metrics = data?.[0] || {
        total_revenue: 0,
        order_count: 0,
        avg_order_value: 0,
        conversion_rate: 0,
      };

      return {
        totalRevenueCents: Number(metrics.total_revenue),
        orderCount: Number(metrics.order_count),
        averageOrderValueCents: Number(metrics.avg_order_value),
        conversionRate: Number(metrics.conversion_rate),
      };
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async getFunnel(dateRange: DateRange): Promise<FunnelData[]> {
    try {
      const {
        data: { user },
      } = await getSupabase().auth.getUser();
      if (!user) throw new Error('Unauthorized');

      // In a real implementation, this would come from an analytics table
      // For now, we'll derive from orders data
      const { data: orders, error } = await getSupabase()
        .from('orders')
        .select('status, created_at')
        .eq('merchant_id', user.id)
        .gte('created_at', dateRange.from)
        .lte('created_at', dateRange.to);

      if (error) throw handleApiError(error);

      const totalVisitors = 1000; // Placeholder - would come from analytics
      const cartAdditions = 300; // Placeholder
      const checkoutStarted = orders?.filter(o => o.status !== 'pending').length || 0;
      const purchases = orders?.filter(o => o.status === 'paid').length || 0;

      const stages: FunnelData[] = [
        { stage: 'visitors', count: totalVisitors, percentage: 100 },
        {
          stage: 'cart_additions',
          count: cartAdditions,
          percentage: totalVisitors > 0 ? (cartAdditions / totalVisitors) * 100 : 0,
        },
        {
          stage: 'checkout_started',
          count: checkoutStarted,
          percentage: cartAdditions > 0 ? (checkoutStarted / cartAdditions) * 100 : 0,
        },
        {
          stage: 'purchases',
          count: purchases,
          percentage: checkoutStarted > 0 ? (purchases / checkoutStarted) * 100 : 0,
        },
      ];

      return stages;
    } catch (error) {
      throw handleApiError(error);
    }
  },

  // New unified dashboard endpoint
  async getDashboard(
    dateRange: DateRange,
    compare?: 'previous' | 'year-over-year'
  ): Promise<{
    metrics: DashboardMetrics & {
      comparison?: { revenuePct: number; ordersPct: number; aovPct: number; conversionPct: number };
    };
    funnel: FunnelData[];
    revenueTrend: { date: string; revenue: number; orders: number }[];
    recentOrders: {
      id: string;
      customer_email: string;
      total_cents: number;
      status: string;
      created_at: string;
    }[];
  }> {
    try {
      const {
        data: { session },
      } = await getSupabase().auth.getSession();
      if (!session) throw new Error('Unauthorized');

      const supabaseUrl = getSupabaseUrl();
      const functionUrl = `${supabaseUrl}/functions/v1/admin-analytics-dashboard`;

      const params = new URLSearchParams({
        from: dateRange.from,
        to: dateRange.to,
      });
      if (compare) {
        params.append('compare', compare);
      }

      const response = await fetch(`${functionUrl}?${params.toString()}`, {
        headers: {
          Authorization: `Bearer ${session.access_token}`,
          'Content-Type': 'application/json',
        },
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        throw new Error(errorData.error || `HTTP ${response.status}`);
      }

      const data = await response.json();

      // Transform the response to match expected types
      return {
        metrics: {
          totalRevenueCents: data.metrics?.totalRevenueCents || 0,
          orderCount: data.metrics?.orderCount || 0,
          averageOrderValueCents: data.metrics?.averageOrderValueCents || 0,
          conversionRate: data.metrics?.conversionRate || 0,
          comparison: data.comparison,
        },
        funnel: data.funnel || [],
        revenueTrend: data.revenueTrend || [],
        recentOrders: data.recentOrders || [],
      };
    } catch (error) {
      throw handleApiError(error);
    }
  },

  // Customer order history - uses RLS (customer_email = auth.email())
  async listCustomerOrders(
    filters?: Omit<OrderFilters, 'customerEmail'>,
    customerEmail?: string
  ): Promise<Order[]> {
    // MOCK MODE: Delegar a mockOrdersApi con filtro por email del usuario actual
    if (isMockOrdersEnabled()) {
      const { useAuthStore } = await import('@/stores/authStore');
      const currentUser = useAuthStore.getState().user;
      const authEmail = currentUser?.email;

      // SECURITY: Validate that caller-supplied customerEmail matches authenticated user
      if (customerEmail && customerEmail !== authEmail) {
        throw new Error('Unauthorized: cannot query orders for another user');
      }

      const result = await mockOrdersApi.list({
        ...filters,
        customerEmail: authEmail,
      });
      return result.data;
    }

    try {
      let query = getSupabase().from('orders').select('*');

      if (filters?.status?.length) {
        query = query.in('status', filters.status);
      }

      if (filters?.payment_status?.length) {
        query = query.in('payment_status', filters.payment_status);
      }

      if (filters?.fulfillment_status?.length) {
        query = query.in('fulfillment_status', filters.fulfillment_status);
      }

      if (filters?.dateFrom) {
        query = query.gte('created_at', filters.dateFrom);
      }

      if (filters?.dateTo) {
        query = query.lte('created_at', filters.dateTo);
      }

      const sortBy = filters?.sortBy || 'created_at';
      const sortOrder = filters?.sortOrder || 'desc';
      query = query.order(sortBy, { ascending: sortOrder === 'asc' });

      const page = filters?.page || 1;
      const pageSize = filters?.pageSize || 20;
      const from = (page - 1) * pageSize;
      const to = from + pageSize - 1;
      query = query.range(from, to);

      const { data, error } = await query;
      if (error) throw handleApiError(error);
      return (data || []).map(mapOrderRow);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  // Admin fulfillment update - calls DB function for validation + timestamps
  async updateFulfillmentStatus(id: string, request: FulfillmentUpdateRequest): Promise<Order> {
    // MOCK MODE: Delegar a mockOrdersApi (enforce de merchant_id interno en mockOrdersApi)
    if (isMockOrdersEnabled()) {
      const result = await mockOrdersApi.updateFulfillmentStatus(id, request);
      if (!result) throw new Error('Orden no encontrada');
      return result;
    }

    try {
      const { data, error } = await getSupabase()
        .rpc('update_order_fulfillment', {
          p_order_id: id,
          p_new_fulfillment_status: request.fulfillment_status,
          p_tracking_number: request.tracking_number,
          p_tracking_carrier: request.tracking_carrier,
          p_tracking_url: request.tracking_url,
        })
        .single();

      if (error) throw handleApiError(error);
      return mapOrderRow(data as OrderRow);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  // Payment status update (webhook use) - calls DB function
  async updatePaymentStatus(id: string, request: PaymentStatusUpdateRequest): Promise<Order> {
    // MOCK MODE: Delegar a mockOrdersApi (enforce de merchant_id interno en mockOrdersApi)
    if (isMockOrdersEnabled()) {
      const result = await mockOrdersApi.updatePaymentStatus(id, request.payment_status);
      if (!result) throw new Error('Orden no encontrada');
      return result;
    }

    try {
      const { data, error } = await getSupabase()
        .rpc('update_order_payment_status', {
          p_order_id: id,
          p_new_payment_status: request.payment_status,
        })
        .single();

      if (error) throw handleApiError(error);
      return mapOrderRow(data as OrderRow);
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async delete(id: string): Promise<void> {
    // MOCK MODE: mockOrdersApi.delete already enforces merchant_id === MERCHANT_ID internally
    if (isMockOrdersEnabled()) {
      return mockOrdersApi.delete(id);
    }

    // REAL MODE: scope delete to current merchant to prevent IDOR
    try {
      const { useAuthStore } = await import('@/stores/authStore');
      const currentUser = useAuthStore.getState().user;
      const merchantId = currentUser?.id;

      if (!merchantId) {
        throw new Error('No autorizado: usuario no autenticado');
      }

      const { error, count } = await getSupabase()
        .from('orders')
        .delete()
        .eq('id', id)
        .eq('merchant_id', merchantId);

      if (error) throw handleApiError(error);
      if (!count || count === 0) {
        throw new Error('Orden no encontrada o no autorizada');
      }
    } catch (error) {
      throw handleApiError(error);
    }
  },

  // Admin orders list with full filters
  async listAdminOrders(filters?: OrderFilters): Promise<Order[]> {
    try {
      let query = getSupabase().from('orders').select('*');

      if (filters?.status?.length) {
        query = query.in('status', filters.status);
      }

      if (filters?.payment_status?.length) {
        query = query.in('payment_status', filters.payment_status);
      }

      if (filters?.fulfillment_status?.length) {
        query = query.in('fulfillment_status', filters.fulfillment_status);
      }

      if (filters?.dateFrom) {
        query = query.gte('created_at', filters.dateFrom);
      }

      if (filters?.dateTo) {
        query = query.lte('created_at', filters.dateTo);
      }

      if (filters?.customerEmail) {
        query = query.ilike('customer_email', `%${filters.customerEmail}%`);
      }

      const sortBy = filters?.sortBy || 'created_at';
      const sortOrder = filters?.sortOrder || 'desc';
      query = query.order(sortBy, { ascending: sortOrder === 'asc' });

      const page = filters?.page || 1;
      const pageSize = filters?.pageSize || 20;
      const from = (page - 1) * pageSize;
      const to = from + pageSize - 1;
      query = query.range(from, to);

      const { data, error } = await query;
      if (error) throw handleApiError(error);
      return (data || []).map(mapOrderRow);
    } catch (error) {
      throw handleApiError(error);
    }
  },
};
