-- Fix RLS Policies - Security Hardening
-- Addresses cross-user access vulnerabilities identified in audit

-- ============================================
-- 1. PROFILES TABLE - Fix "Merchants view all profiles" data leak
-- ============================================
-- PROBLEM: Any merchant can see ALL profiles (other merchants + customers)
-- FIX: Merchants only see their own profile. Customers see their own profile.
--      Admin/service role access via separate policy if needed.

DROP POLICY IF EXISTS "Merchants view all profiles" ON profiles;
DROP POLICY IF EXISTS "Users view own profile" ON profiles;
DROP POLICY IF EXISTS "Users update own profile" ON profiles;

-- Users (both clients and merchants) can view their own profile
CREATE POLICY "Users view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

-- Service role can view all profiles (for admin operations, webhooks, etc.)
CREATE POLICY "Service role view all profiles" ON profiles
  FOR SELECT USING (auth.role() = 'service_role');

-- ============================================
-- 2. ANALYTICS_EVENTS TABLE - Restrict INSERT to service role only
-- ============================================
-- PROBLEM: Any authenticated user can insert analytics events for any merchant_id
-- FIX: Only service role (edge functions, webhooks) can insert analytics events

DROP POLICY IF EXISTS "System can insert analytics events" ON analytics_events;

-- Only service role can insert analytics events (called from edge functions/webhooks)
CREATE POLICY "Service role insert analytics events" ON analytics_events
  FOR INSERT WITH CHECK (auth.role() = 'service_role');

-- Merchants can view their own analytics events (existing policy is correct)
-- "Merchants can view their own analytics events" - KEEP

-- ============================================
-- 3. ORDERS TABLE - Verify and strengthen policies
-- ============================================
-- Current policies look correct:
-- - "Customers can view their own orders" - uses auth.email() = customer_email
-- - "Merchants manage own orders" - uses auth.uid() = merchant_id
-- These are correct but let's ensure they use proper checks

DROP POLICY IF EXISTS "Customers can view their own orders" ON orders;
DROP POLICY IF EXISTS "Merchants manage own orders" ON orders;

-- Customers can view their own orders (by email match)
CREATE POLICY "Customers view own orders" ON orders
  FOR SELECT USING (auth.email() = customer_email);

-- Merchants can manage their own orders (all operations)
CREATE POLICY "Merchants manage own orders" ON orders
  FOR ALL USING (auth.uid() = merchant_id) WITH CHECK (auth.uid() = merchant_id);

-- Service role full access for webhooks/admin
CREATE POLICY "Service role manage all orders" ON orders
  FOR ALL USING (auth.role() = 'service_role') WITH CHECK (auth.role() = 'service_role');

-- ============================================
-- 4. PRODUCTS TABLE - Verify policies (no changes needed)
-- ============================================
-- Current policies:
-- - "Merchants manage own products" - correct (auth.uid() = merchant_id)
-- - "Public read active products" - correct (active=true, archived=false, deleted_at IS NULL)
-- These are correct, no changes needed

-- ============================================
-- 5. SECURITY DEFINER FUNCTIONS - Add authorization checks
-- ============================================

-- 5a. Fix update_order_payment_status - CRITICAL: was missing auth check
DROP FUNCTION IF EXISTS public.update_order_payment_status(uuid, text);

CREATE OR REPLACE FUNCTION public.update_order_payment_status(p_order_id uuid, p_new_payment_status text)
RETURNS orders
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
declare
  v_order public.orders%rowtype;
begin
  -- Validate payment status
  if p_new_payment_status not in ('pending', 'paid', 'partially_refunded', 'refunded', 'failed') then
    raise exception 'Invalid payment_status: %', p_new_payment_status;
  end if;

  -- Authorization: verify merchant owns this order
  -- SECURITY DEFINER bypasses RLS, so we MUST check ownership manually
  select * into v_order
  from public.orders
  where id = p_order_id;

  if not found then
    raise exception 'Order not found: %', p_order_id;
  end if;

  -- Only the merchant who owns the order OR service role can update payment status
  if v_order.merchant_id != auth.uid() and auth.role() != 'service_role' then
    raise exception 'Not authorized to update this order payment status';
  end if;

  -- Update order with new status
  update public.orders
  set
    payment_status = p_new_payment_status,
    updated_at = now()
  where id = p_order_id
  returning * into v_order;

  return v_order;
end;
$function$;

-- Grant execute to authenticated users (merchants) and service role
GRANT EXECUTE ON FUNCTION public.update_order_payment_status(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_order_payment_status(uuid, text) TO service_role;

-- 5b. update_order_fulfillment - Already has auth check, verify it's correct
-- The existing function has: if v_order.merchant_id != auth.uid() then raise exception
-- This is correct. No changes needed.

-- 5c. get_admin_dashboard - SECURITY DEFINER with merchant_id parameter
-- This function takes p_merchant_id as parameter and filters by it.
-- Since it's SECURITY DEFINER, we must validate the caller owns that merchant_id
DROP FUNCTION IF EXISTS public.get_admin_dashboard(uuid, date, date, date, date);

CREATE OR REPLACE FUNCTION public.get_admin_dashboard(
  p_merchant_id uuid,
  p_from_date date,
  p_to_date date,
  p_compare_from_date date DEFAULT NULL,
  p_compare_to_date date DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
declare
  v_result jsonb;
  v_metrics jsonb;
  v_funnel jsonb;
  v_revenue_trend jsonb;
  v_recent_orders jsonb;
  v_comparison jsonb;
  v_funnel_visitors bigint;
  v_funnel_purchases bigint;
  v_total_revenue bigint;
  v_order_count bigint;
  v_avg_order_value bigint;
begin
  -- Authorization: verify caller owns this merchant_id OR is service_role
  if p_merchant_id != auth.uid() and auth.role() != 'service_role' then
    raise exception 'Not authorized to access this merchant dashboard';
  end if;

  -- Get funnel metrics first (single row, no GROUP BY needed)
  select
    count(distinct case when event_type = 'page_view' then session_id end),
    count(distinct case when event_type = 'purchase' then session_id end)
  into v_funnel_visitors, v_funnel_purchases
  from public.analytics_events
  where merchant_id = p_merchant_id
    and created_at >= p_from_date
    and created_at <= p_to_date + interval '1 day';

  -- Get order metrics
  select
    coalesce(sum(total_cents), 0),
    count(*),
    case when count(*) > 0 then round(sum(total_cents)::numeric / count(*)) else 0 end
  into v_total_revenue, v_order_count, v_avg_order_value
  from public.orders
  where merchant_id = p_merchant_id
    and created_at >= p_from_date
    and created_at <= p_to_date + interval '1 day'
    and status in ('delivered', 'processing', 'shipped', 'paid');

  -- Build metrics object
  v_metrics := jsonb_build_object(
    'totalRevenueCents', v_total_revenue,
    'orderCount', v_order_count,
    'averageOrderValueCents', v_avg_order_value,
    'conversionRate', case when v_funnel_visitors > 0
      then round((v_funnel_purchases::numeric / v_funnel_visitors) * 100, 2)
      else 0 end
  );

  -- Funnel data
  select jsonb_agg(
    jsonb_build_object(
      'stage', stage,
      'count', count,
      'percentage', case when first_count > 0
        then round((count::numeric / first_count) * 100, 1)
        else 0 end
    ) order by stage_order
  ) into v_funnel
  from (
    select
      event_type as stage,
      count(distinct session_id) as count,
      row_number() over (order by
        case event_type
          when 'page_view' then 1
          when 'add_to_cart' then 2
          when 'checkout_start' then 3
          when 'purchase' then 4
        end
      ) as stage_order,
      first_value(count(distinct session_id)) over (
        order by
          case event_type
            when 'page_view' then 1
            when 'add_to_cart' then 2
            when 'checkout_start' then 3
            when 'purchase' then 4
          end
      ) as first_count
    from public.analytics_events
    where merchant_id = p_merchant_id
      and created_at >= p_from_date
      and created_at <= p_to_date + interval '1 day'
      and event_type in ('page_view', 'add_to_cart', 'checkout_start', 'purchase')
    group by event_type
  ) sub;

  -- Revenue trend (daily)
  select jsonb_agg(
    jsonb_build_object(
      'date', to_char(revenue_date, 'YYYY-MM-DD'),
      'revenue', total_revenue_cents,
      'orders', order_count
    ) order by revenue_date
  ) into v_revenue_trend
  from public.daily_revenue_stats
  where merchant_id = p_merchant_id
    and revenue_date >= p_from_date
    and revenue_date <= p_to_date;

  -- Recent orders (top 5)
  select jsonb_agg(
    jsonb_build_object(
      'id', id,
      'customer_email', customer_email,
      'total_cents', total_cents,
      'status', status,
      'created_at', created_at
    ) order by created_at desc
  ) into v_recent_orders
  from (
    select id, customer_email, total_cents, status, created_at
    from public.orders
    where merchant_id = p_merchant_id
      and created_at >= p_from_date
      and created_at <= p_to_date + interval '1 day'
    order by created_at desc
    limit 5
  ) sub;

  -- Comparison with previous period (if provided)
  if p_compare_from_date is not null and p_compare_to_date is not null then
    select jsonb_build_object(
      'revenuePct', case when prev_revenue > 0
        then round(((curr_revenue - prev_revenue)::numeric / prev_revenue) * 100, 1)
        else 0 end,
      'ordersPct', case when prev_orders > 0
        then round(((curr_orders - prev_orders)::numeric / prev_orders) * 100, 1)
        else 0 end,
      'aovPct', case when prev_aov > 0
        then round(((curr_aov - prev_aov)::numeric / prev_aov) * 100, 1)
        else 0 end,
      'conversionPct', case when prev_conversion > 0
        then round(((curr_conversion - prev_conversion)::numeric / prev_conversion) * 100, 1)
        else 0 end
    ) into v_comparison
    from (
      select
        -- Current period
        coalesce(sum(case when o.created_at >= p_from_date and o.created_at <= p_to_date + interval '1 day'
          then o.total_cents end), 0) as curr_revenue,
        count(case when o.created_at >= p_from_date and o.created_at <= p_to_date + interval '1 day'
          then 1 end) as curr_orders,
        case when count(case when o.created_at >= p_from_date and o.created_at <= p_to_date + interval '1 day'
          then 1 end) > 0
          then round(coalesce(sum(case when o.created_at >= p_from_date and o.created_at <= p_to_date + interval '1 day'
            then o.total_cents end), 0)::numeric /
            count(case when o.created_at >= p_from_date and o.created_at <= p_to_date + interval '1 day'
              then 1 end)) else 0 end as curr_aov,
        -- Previous period
        coalesce(sum(case when o.created_at >= p_compare_from_date and o.created_at <= p_compare_to_date + interval '1 day'
          then o.total_cents end), 0) as prev_revenue,
        count(case when o.created_at >= p_compare_from_date and o.created_at <= p_compare_to_date + interval '1 day'
          then 1 end) as prev_orders,
        case when count(case when o.created_at >= p_compare_from_date and o.created_at <= p_compare_to_date + interval '1 day'
          then 1 end) > 0
          then round(coalesce(sum(case when o.created_at >= p_compare_from_date and o.created_at <= p_compare_to_date + interval '1 day'
            then o.total_cents end), 0)::numeric /
            count(case when o.created_at >= p_compare_from_date and o.created_at <= p_compare_to_date + interval '1 day'
              then 1 end)) else 0 end as prev_aov,
        -- Conversion rates (simplified)
        0 as curr_conversion,
        0 as prev_conversion
      from public.orders o
      where o.merchant_id = p_merchant_id
        and o.status in ('delivered', 'processing', 'shipped', 'paid')
    ) sub;
  end if;

  -- Build final result
  v_result := jsonb_build_object(
    'metrics', v_metrics,
    'funnel', coalesce(v_funnel, '[]'::jsonb),
    'revenueTrend', coalesce(v_revenue_trend, '[]'::jsonb),
    'recentOrders', coalesce(v_recent_orders, '[]'::jsonb)
  );

  if v_comparison is not null then
    v_result := v_result || jsonb_build_object('comparison', v_comparison);
  end if;

  return v_result;
end;
$function$;

GRANT EXECUTE ON FUNCTION public.get_admin_dashboard(uuid, date, date, date, date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_admin_dashboard(uuid, date, date, date, date) TO service_role;

-- ============================================
-- 6. VERIFY RLS IS ENABLED ON ALL TABLES
-- ============================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE analytics_events ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 7. ADD COMMENTS FOR DOCUMENTATION
-- ============================================
COMMENT ON POLICY "Users view own profile" ON profiles IS 'Users can only view their own profile. Prevents cross-user data leak.';
COMMENT ON POLICY "Users update own profile" ON profiles IS 'Users can only update their own profile.';
COMMENT ON POLICY "Service role view all profiles" ON profiles IS 'Service role (edge functions, webhooks) can view all profiles for admin operations.';

COMMENT ON POLICY "Service role insert analytics events" ON analytics_events IS 'Only service role can insert analytics events (from edge functions/webhooks). Prevents spoofing.';

COMMENT ON POLICY "Customers view own orders" ON orders IS 'Customers can view orders matching their email.';
COMMENT ON POLICY "Merchants manage own orders" ON orders IS 'Merchants have full CRUD on their own orders.';
COMMENT ON POLICY "Service role manage all orders" ON orders IS 'Service role full access for webhooks/admin.';

COMMENT ON FUNCTION public.update_order_payment_status(uuid, text) IS 'Update order payment status. SECURITY DEFINER with manual auth check: only order owner (merchant) or service_role can call.';
COMMENT ON FUNCTION public.get_admin_dashboard(uuid, date, date, date, date) IS 'Get admin dashboard data. SECURITY DEFINER with manual auth check: only merchant owner or service_role can call.';