import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.0';
import Stripe from 'https://esm.sh/stripe@14.18.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type, stripe-signature',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  try {
    // Get Stripe secrets from environment
    const stripeSecretKey = Deno.env.get('STRIPE_SECRET_KEY');
    const stripeWebhookSecret = Deno.env.get('STRIPE_WEBHOOK_SECRET');

    console.log('[WEBHOOK] Called, env check:', { hasSecretKey: !!stripeSecretKey, hasWebhookSecret: !!stripeWebhookSecret });

    if (!stripeSecretKey || !stripeWebhookSecret) {
      console.error('[WEBHOOK] Missing Stripe environment variables');
      return new Response(JSON.stringify({ error: 'Server configuration error' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const stripe = new Stripe(stripeSecretKey, { apiVersion: '2023-10-16' });

    // Verify webhook signature
    const signature = req.headers.get('stripe-signature');
    if (!signature) {
      console.error('[WEBHOOK] Missing stripe-signature header');
      return new Response(JSON.stringify({ error: 'Missing stripe-signature header' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const body = await req.text();
    console.log('[WEBHOOK] Body length:', body.length);
    let event: Stripe.Event;

    try {
      // Use async version for Deno/Edge Runtime compatibility
      event = await stripe.webhooks.constructEventAsync(body, signature, stripeWebhookSecret);
      console.log('[WEBHOOK] Event constructed:', event.type, event.id);
    } catch (err) {
      console.error('[WEBHOOK] Webhook signature verification failed:', err);
      return new Response(JSON.stringify({ error: 'Invalid signature' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Create Supabase client with service role
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

    console.log('[WEBHOOK] Supabase env check:', {
      hasUrl: !!supabaseUrl,
      hasServiceKey: !!supabaseServiceKey,
      urlPrefix: supabaseUrl?.substring(0, 30)
    });

    if (!supabaseUrl || !supabaseServiceKey) {
      console.error('[WEBHOOK] Missing Supabase environment variables');
      return new Response(JSON.stringify({ error: 'Server configuration error: missing Supabase env' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey, {
      auth: { persistSession: false },
      global: { fetch: (url, options) => fetch(url, { ...options, signal: AbortSignal.timeout(10000) }) }
    });

    // Handle checkout.session.completed - Payment confirmed
    if (event.type === 'checkout.session.completed') {
      const session = event.data.object as Stripe.Checkout.Session;
      console.log('[WEBHOOK] Processing session:', session.id);

      // Get metadata
      const merchantId = session.metadata?.merchant_id;
      const itemsStr = session.metadata?.items || '[]';
      const customerEmail = session.customer_details?.email || session.metadata?.customer_email;

      console.log('[WEBHOOK] Session metadata:', { merchantId, itemsStr, customerEmail });

      if (!merchantId || !customerEmail) {
        console.error('[WEBHOOK] Missing required metadata in session:', session.metadata);
        return new Response(JSON.stringify({ error: 'Invalid session metadata: missing merchant_id or customer_email' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      let items: Array<{ price_cents: number; quantity: number }> = [];
      try {
        items = JSON.parse(itemsStr);
        console.log('[WEBHOOK] Parsed items:', items);
      } catch (parseErr) {
        console.error('[WEBHOOK] Failed to parse items JSON:', itemsStr, parseErr);
        return new Response(JSON.stringify({ error: 'Invalid items metadata' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      if (!items.length) {
        console.error('[WEBHOOK] No items in session metadata');
        return new Response(JSON.stringify({ error: 'No items in session' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      // Calculate totals
      const subtotalCents = items.reduce((sum: number, item: { price_cents: number; quantity: number }) => sum + item.price_cents * item.quantity, 0);
      const taxCents = Math.round(subtotalCents * 0.21); // 21% IVA España
      const shippingCents = 0; // Free shipping
      const totalCents = subtotalCents + taxCents + shippingCents;

      console.log('[WEBHOOK] Calculated totals:', { subtotalCents, taxCents, totalCents });

      // Check if order already exists (idempotency)
      console.log('[WEBHOOK] Checking existing order for session:', session.id);
      const { data: existingOrder, error: checkError } = await supabase
        .from('orders')
        .select('id')
        .eq('stripe_session_id', session.id)
        .maybeSingle();

      if (checkError) {
        console.error('[WEBHOOK] Error checking existing order:', checkError);
        return new Response(JSON.stringify({ error: 'Database error checking order' }), {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      if (existingOrder) {
        console.log('[WEBHOOK] Order already exists for session:', session.id, 'order_id:', existingOrder.id);
        return new Response(JSON.stringify({ received: true, order_id: existingOrder.id }), {
          status: 200,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      // Create order with NEW dual status fields
      console.log('[WEBHOOK] Creating new order...', { merchantId, customerEmail, totalCents });
      const { data: order, error: orderError } = await supabase
        .from('orders')
        .insert({
          merchant_id: merchantId,
          customer_email: customerEmail,
          items,
          subtotal_cents: subtotalCents,
          tax_cents: taxCents,
          shipping_cents: shippingCents,
          total_cents: totalCents,
          // Legacy status (derived)
          status: 'processing',
          // New dual status fields
          payment_status: 'paid',
          fulfillment_status: 'pending',
          stripe_session_id: session.id,
        })
        .select()
        .single();

      if (orderError) {
        console.error('[WEBHOOK] Error creating order:', {
          message: orderError.message,
          code: orderError.code,
          details: orderError.details,
          hint: orderError.hint
        });
        return new Response(JSON.stringify({ error: 'Failed to create order', details: orderError.message }), {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      console.log('[WEBHOOK] Order created successfully:', order.id);

      // Track purchase analytics event (non-blocking)
      try {
        console.log('[WEBHOOK] Recording analytics event...');
        const { error: analyticsError } = await supabase.from('analytics_events').insert({
          merchant_id: merchantId,
          event_type: 'purchase',
          session_id: session.id,
          user_id: null,
          properties: {
            order_id: order.id,
            total_cents: totalCents,
            items_count: items.length,
          },
        });
        if (analyticsError) {
          console.warn('[WEBHOOK] Analytics insert failed (non-blocking):', analyticsError);
        } else {
          console.log('[WEBHOOK] Analytics event recorded successfully');
        }
      } catch (analyticsError) {
        console.warn('[WEBHOOK] Analytics insert exception (non-blocking):', analyticsError);
      }

      return new Response(JSON.stringify({ received: true, order_id: order.id }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Handle checkout.session.expired - Payment failed/abandoned
    if (event.type === 'checkout.session.expired') {
      const session = event.data.object as Stripe.Checkout.Session;
      console.log('[WEBHOOK] Session expired:', session.id);

      // Find and update order to payment_status = 'failed'
      const { data: order, error } = await supabase
        .from('orders')
        .update({ payment_status: 'failed', status: 'pending', updated_at: new Date().toISOString() })
        .eq('stripe_session_id', session.id)
        .select()
        .single();

      if (error) {
        console.warn('[WEBHOOK] No order found for expired session or update failed:', session.id, error);
      } else {
        console.log('[WEBHOOK] Order updated to payment_status=failed:', order.id);
      }

      return new Response(JSON.stringify({ received: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Handle payment_intent.payment_failed - Payment failed
    if (event.type === 'payment_intent.payment_failed') {
      const paymentIntent = event.data.object as Stripe.PaymentIntent;
      console.log('[WEBHOOK] Payment failed:', paymentIntent.id);

      // Find order by metadata or session
      const sessionId = paymentIntent.metadata?.checkout_session_id;
      if (sessionId) {
        const { data: order, error } = await supabase
          .from('orders')
          .update({ payment_status: 'failed', status: 'pending', updated_at: new Date().toISOString() })
          .eq('stripe_session_id', sessionId)
          .select()
          .single();

        if (error) {
          console.warn('[WEBHOOK] No order found for failed payment or update failed:', sessionId, error);
        } else {
          console.log('[WEBHOOK] Order updated to payment_status=failed:', order.id);
        }
      }

      return new Response(JSON.stringify({ received: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Handle charge.refunded - Full or partial refund
    if (event.type === 'charge.refunded') {
      const charge = event.data.object as Stripe.Charge;
      console.log('[WEBHOOK] Charge refunded:', charge.id, 'amount_refunded:', charge.amount_refunded, 'amount:', charge.amount);

      const sessionId = charge.metadata?.checkout_session_id;
      if (sessionId) {
        const isPartial = charge.amount_refunded < charge.amount;
        const newPaymentStatus = isPartial ? 'partially_refunded' : 'refunded';
        const newLegacyStatus = isPartial ? 'paid' : 'refunded'; // Legacy: partially_refunded still shows as paid

        const { data: order, error } = await supabase
          .from('orders')
          .update({
            payment_status: newPaymentStatus,
            status: newLegacyStatus,
            updated_at: new Date().toISOString()
          })
          .eq('stripe_session_id', sessionId)
          .select()
          .single();

        if (error) {
          console.warn('[WEBHOOK] No order found for refund or update failed:', sessionId, error);
        } else {
          console.log('[WEBHOOK] Order updated to payment_status=' + newPaymentStatus + ':', order.id);
        }
      }

      return new Response(JSON.stringify({ received: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Handle payment_intent.succeeded - Fallback for confirmed payments
    if (event.type === 'payment_intent.succeeded') {
      const paymentIntent = event.data.object as Stripe.PaymentIntent;
      console.log('[WEBHOOK] Payment succeeded:', paymentIntent.id);

      const sessionId = paymentIntent.metadata?.checkout_session_id;
      if (sessionId) {
        // Check if order exists and has payment_status = pending (webhook might have missed checkout.session.completed)
        const { data: order, error } = await supabase
          .from('orders')
          .update({
            payment_status: 'paid',
            fulfillment_status: 'pending',
            status: 'processing',
            updated_at: new Date().toISOString()
          })
          .eq('stripe_session_id', sessionId)
          .eq('payment_status', 'pending')
          .select()
          .single();

        if (error) {
          console.warn('[WEBHOOK] No pending order found for succeeded payment or already processed:', sessionId, error);
        } else {
          console.log('[WEBHOOK] Order updated to payment_status=paid:', order.id);
        }
      }

      return new Response(JSON.stringify({ received: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    console.log('[WEBHOOK] Unhandled event type:', event.type);

    return new Response(JSON.stringify({ received: true }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    console.error('[WEBHOOK] Unhandled error:', err);
    return new Response(JSON.stringify({ error: 'Internal server error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});