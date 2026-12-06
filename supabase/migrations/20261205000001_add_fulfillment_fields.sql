-- Add fulfillment fields to orders table
-- Run with: supabase migration up

-- 1. Add new columns to orders table
alter table public.orders
  add column if not exists payment_status text not null default 'pending'
    check (payment_status in ('pending', 'paid', 'partially_refunded', 'refunded', 'failed')),
  add column if not exists fulfillment_status text not null default 'pending'
    check (fulfillment_status in ('pending', 'processing', 'packed', 'shipped', 'delivered', 'cancelled')),
  add column if not exists tracking_number text,
  add column if not exists tracking_carrier text,
  add column if not exists tracking_url text,
  add column if not exists shipped_at timestamptz,
  add column if not exists delivered_at timestamptz,
  add column if not exists processed_at timestamptz,
  add column if not exists packed_at timestamptz;

-- 2. Add RLS policy for customers to see their own orders
-- (Merchant policy already exists from initial setup)
create policy "Customers can view their own orders"
  on public.orders for select
  using (auth.email() = customer_email);

-- 3. Add indexes for new query patterns
create index if not exists idx_orders_customer_email on public.orders(customer_email);
create index if not exists idx_orders_payment_status on public.orders(payment_status);
create index if not exists idx_orders_fulfillment_status on public.orders(fulfillment_status);
create index if not exists idx_orders_merchant_fulfillment on public.orders(merchant_id, fulfillment_status);

-- 4. Backfill existing orders: set payment_status based on legacy status
update public.orders
set payment_status = case
  when status in ('paid', 'processing', 'shipped', 'delivered') then 'paid'
  when status = 'refunded' then 'refunded'
  when status = 'cancelled' then 'pending'
  else 'pending'
end,
fulfillment_status = case
  when status in ('paid', 'processing') then 'pending'
  when status = 'shipped' then 'shipped'
  when status = 'delivered' then 'delivered'
  when status = 'cancelled' then 'cancelled'
  when status = 'refunded' then 'cancelled'
  else 'pending'
end,
processed_at = case
  when status in ('paid', 'processing', 'shipped', 'delivered') then created_at
  else null
end,
packed_at = case
  when status in ('shipped', 'delivered') then created_at
  else null
end,
shipped_at = case
  when status = 'shipped' then created_at
  when status = 'delivered' then created_at
  else null
end,
delivered_at = case
  when status = 'delivered' then created_at
  else null
end;

-- 5. Function to validate and update fulfillment status with timestamps
create or replace function public.update_order_fulfillment(
  p_order_id uuid,
  p_new_fulfillment_status text,
  p_tracking_number text default null,
  p_tracking_carrier text default null,
  p_tracking_url text default null
)
returns public.orders
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders%rowtype;
  v_valid_transition boolean := false;
  v_now timestamptz := now();
begin
  -- Get current order
  select * into v_order
  from public.orders
  where id = p_order_id;

  if not found then
    raise exception 'Order not found: %', p_order_id;
  end if;

  -- Authorization: verify merchant owns this order
  if v_order.merchant_id != auth.uid() then
    raise exception 'Not authorized to update this order';
  end if;

  -- Validate payment_status = 'paid' for fulfillment actions
  if v_order.payment_status != 'paid' then
    raise exception 'Cannot update fulfillment: payment_status is not paid (current: %)', v_order.payment_status;
  end if;

  -- Validate transition
  v_valid_transition := case
    when v_order.fulfillment_status = 'pending' and p_new_fulfillment_status = 'processing' then true
    when v_order.fulfillment_status = 'processing' and p_new_fulfillment_status in ('packed', 'cancelled') then true
    when v_order.fulfillment_status = 'packed' and p_new_fulfillment_status in ('shipped', 'cancelled') then true
    when v_order.fulfillment_status = 'shipped' and p_new_fulfillment_status in ('delivered', 'cancelled') then true
    when v_order.fulfillment_status = 'delivered' and p_new_fulfillment_status = 'cancelled' then true
    else false
  end;

  if not v_valid_transition then
    raise exception 'Invalid fulfillment transition: % -> %', v_order.fulfillment_status, p_new_fulfillment_status;
  end if;

  -- Validate tracking required for shipped
  if p_new_fulfillment_status = 'shipped' then
    if p_tracking_number is null or p_tracking_carrier is null then
      raise exception 'Tracking number and carrier required for shipped status';
    end if;
  end if;

  -- Update order with new status and timestamps
  update public.orders
  set
    fulfillment_status = p_new_fulfillment_status,
    tracking_number = coalesce(p_tracking_number, tracking_number),
    tracking_carrier = coalesce(p_tracking_carrier, tracking_carrier),
    tracking_url = coalesce(p_tracking_url, tracking_url),
    processed_at = case when p_new_fulfillment_status = 'processing' then v_now else processed_at end,
    packed_at = case when p_new_fulfillment_status = 'packed' then v_now else packed_at end,
    shipped_at = case when p_new_fulfillment_status = 'shipped' then v_now else shipped_at end,
    delivered_at = case when p_new_fulfillment_status = 'delivered' then v_now else delivered_at end,
    updated_at = v_now
  where id = p_order_id
  returning * into v_order;

  return v_order;
end;
$$;

-- Grant execute to authenticated users (merchants)
grant execute on function public.update_order_fulfillment(uuid, text, text, text, text) to authenticated;

-- 6. Function to update payment status (for webhook use)
create or replace function public.update_order_payment_status(
  p_order_id uuid,
  p_new_payment_status text
)
returns public.orders
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders%rowtype;
begin
  -- Validate payment status
  if p_new_payment_status not in ('pending', 'paid', 'partially_refunded', 'refunded', 'failed') then
    raise exception 'Invalid payment_status: %', p_new_payment_status;
  end if;

  update public.orders
  set
    payment_status = p_new_payment_status,
    updated_at = now()
  where id = p_order_id
  returning * into v_order;

  if not found then
    raise exception 'Order not found: %', p_order_id;
  end if;

  return v_order;
end;
$$;

-- Restrict to service role only (for webhook use)
-- This function is called by the stripe-webhook Edge Function with service role key
revoke execute on function public.update_order_payment_status(uuid, text) from authenticated;
grant execute on function public.update_order_payment_status(uuid, text) to service_role;