-- Analytics schema for unified dashboard endpoint
-- Run with: supabase migration up

-- 1. Analytics events table (for funnel tracking)
create table if not exists public.analytics_events (
  id uuid primary key default gen_random_uuid(),
  merchant_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null check (event_type in (
    'page_view',
    'product_view',
    'add_to_cart',
    'remove_from_cart',
    'checkout_start',
    'checkout_complete',
    'purchase'
  )),
  session_id text not null,
  user_id uuid references auth.users(id) on delete set null,
  properties jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Indexes for common queries
create index if not exists idx_analytics_events_merchant_created
  on public.analytics_events (merchant_id, created_at desc);

create index if not exists idx_analytics_events_type_created
  on public.analytics_events (event_type, created_at desc);

create index if not exists idx_analytics_events_session
  on public.analytics_events (session_id);

-- RLS: merchants can only see their own events
alter table public.analytics_events enable row level security;

create policy "Merchants can view their own analytics events"
  on public.analytics_events for select
  using (auth.uid() = merchant_id);

create policy "System can insert analytics events"
  on public.analytics_events for insert
  with check (true); -- Allow inserts from client-side tracking or edge functions

-- 2. Materialized view for daily revenue aggregation (refreshed daily or on demand)
create materialized view if not exists public.daily_revenue_stats as
select
  o.merchant_id,
  date(o.created_at) as revenue_date,
  sum(o.total_cents) as total_revenue_cents,
  count(*) as order_count
from public.orders o
where o.status in ('delivered', 'processing', 'shipped')
group by o.merchant_id, date(o.created_at);

create unique index if not exists idx_daily_revenue_stats_merchant_date
  on public.daily_revenue_stats (merchant_id, revenue_date);

-- 3. Materialized view for funnel metrics (daily)
create materialized view if not exists public.daily_funnel_stats as
select
  ae.merchant_id,
  date(ae.created_at) as funnel_date,
  ae.event_type,
  count(distinct ae.session_id) as unique_sessions,
  count(*) as total_events
from public.analytics_events ae
where ae.event_type in ('page_view', 'add_to_cart', 'checkout_start', 'purchase')
group by ae.merchant_id, date(ae.created_at), ae.event_type;

create unique index if not exists idx_daily_funnel_stats_merchant_date_type
  on public.daily_funnel_stats (merchant_id, funnel_date, event_type);

-- 4. Function to get unified dashboard data
create or replace function public.get_admin_dashboard(
  p_merchant_id uuid,
  p_from_date date,
  p_to_date date,
  p_compare_from_date date default null,
  p_compare_to_date date default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_result jsonb;
  v_metrics jsonb;
  v_funnel jsonb;
  v_revenue_trend jsonb;
  v_recent_orders jsonb;
  v_comparison jsonb;
begin
  -- Current period metrics
  select jsonb_build_object(
    'totalRevenueCents', coalesce(sum(o.total_cents), 0),
    'orderCount', count(*),
    'averageOrderValueCents', case when count(*) > 0
      then round(sum(o.total_cents)::numeric / count(*)) else 0 end,
    'conversionRate', case when coalesce(f.funnel_visitors, 0) > 0
      then round((coalesce(f.funnel_purchases, 0)::numeric / f.funnel_visitors) * 100, 2)
      else 0 end
  ) into v_metrics
  from public.orders o
  cross join lateral (
    select
      count(distinct case when event_type = 'page_view' then session_id end) as funnel_visitors,
      count(distinct case when event_type = 'purchase' then session_id end) as funnel_purchases
    from public.analytics_events
    where merchant_id = p_merchant_id
      and created_at >= p_from_date
      and created_at <= p_to_date + interval '1 day'
  ) f
  where o.merchant_id = p_merchant_id
    and o.created_at >= p_from_date
    and o.created_at <= p_to_date + interval '1 day'
    and o.status in ('delivered', 'processing', 'shipped', 'paid');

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
$$;

-- 5. Function to refresh materialized views (call via pg_cron or manually)
create or replace function public.refresh_analytics_views()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  refresh materialized view concurrently public.daily_revenue_stats;
  refresh materialized view concurrently public.daily_funnel_stats;
end;
$$;

-- Grant permissions
grant execute on function public.get_admin_dashboard(uuid, date, date, date, date) to authenticated;
grant execute on function public.refresh_analytics_views() to authenticated;
grant select on public.daily_revenue_stats to authenticated;
grant select on public.daily_funnel_stats to authenticated;