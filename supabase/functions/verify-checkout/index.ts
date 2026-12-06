import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.0';
import Stripe from 'https://esm.sh/stripe@14.18.0';

// Allowed origins for CORS
const ALLOWED_ORIGINS = [
  'https://proyecto-aplicacion-five.vercel.app',
  'https://aplicacion-wine.vercel.app',
  'http://localhost:5173',
  'http://localhost:3000',
];

function getCorsHeaders(req: Request): Record<string, string> {
  const origin = req.headers.get('Origin') || '';
  const allowedOrigin = ALLOWED_ORIGINS.includes(origin) ? origin : ALLOWED_ORIGINS[0];

  return {
    'Access-Control-Allow-Origin': allowedOrigin,
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Credentials': 'true',
  };
}

serve(async (req) => {
  const corsHeaders = getCorsHeaders(req);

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
    // Get environment variables
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
    const stripeSecretKey = Deno.env.get('STRIPE_SECRET_KEY');

    if (!supabaseUrl || !supabaseServiceKey || !stripeSecretKey) {
      console.error('Missing environment variables');
      return new Response(JSON.stringify({ error: 'Server configuration error' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey);
    const stripe = new Stripe(stripeSecretKey, { apiVersion: '2023-10-16' });

    // Parse request body FIRST
    const body = await req.json();
    const { sessionId } = body;

    if (!sessionId) {
      return new Response(JSON.stringify({ error: 'Missing sessionId' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Validate sessionId format (Stripe Checkout Session IDs start with cs_test_ or cs_live_)
    if (!/^cs_(test|live)_/.test(sessionId)) {
      return new Response(JSON.stringify({ error: 'Invalid sessionId format' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Optional: Verify user if auth header provided
    let authenticatedUser: { id: string; email: string } | null = null;
    const authHeader = req.headers.get('Authorization');
    if (authHeader) {
      const token = authHeader.replace('Bearer ', '');
      const { data: { user }, error: authError } = await supabase.auth.getUser(token);
      if (!authError && user) {
        authenticatedUser = { id: user.id, email: user.email || '' };
      }
    }

    // Retrieve session from Stripe
    const session = await stripe.checkout.sessions.retrieve(sessionId, {
      expand: ['line_items', 'customer'],
    });

    // Verify payment status
    if (session.payment_status !== 'paid') {
      return new Response(JSON.stringify({ error: 'Payment not completed' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // If authenticated, verify session ownership
    if (authenticatedUser) {
      const sessionEmail = session.customer_details?.email || session.metadata?.customer_email;
      const sessionClientRef = session.client_reference_id;

      // Check if session belongs to authenticated user
      const ownsSession =
        (sessionEmail && sessionEmail === authenticatedUser.email) ||
        (sessionClientRef && sessionClientRef === authenticatedUser.id);

      if (!ownsSession) {
        console.warn('Auth user does not own this session, denying access');
        return new Response(JSON.stringify({ error: 'Unauthorized: session does not belong to user' }), {
          status: 403,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }
    }

    // For guest checkout (no auth), return minimal data - only what's needed for order creation
    // Full session data (customer PII) is only returned to authenticated owners
    const isGuest = !authenticatedUser;

    const lineItems = session.line_items?.data || [];
    const items = lineItems.map((item) => {
      const priceData = item.price_data || item.price;
      const productData = priceData?.product_data;
      const unitAmount = priceData?.unit_amount || (item.amount_total && item.quantity ? Math.round(item.amount_total / item.quantity) : 0);
      return {
        product_id: item.metadata?.product_id || productData?.metadata?.product_id || '',
        name: item.description || productData?.name || 'Unknown Product',
        price_cents: unitAmount,
        quantity: item.quantity || 1,
        image: productData?.images?.[0] || null,
      };
    });

    // Build response: minimal for guest, full for authenticated owner
    const responseData: Record<string, unknown> = {
      id: session.id,
      amount_total: session.amount_total,
      amount_subtotal: session.amount_subtotal,
      amount_tax: session.total_details?.amount_tax || 0,
      shipping_cost: session.shipping_cost?.amount_total || 0,
      metadata: session.metadata,
      items,
      payment_status: session.payment_status,
      created: session.created,
    };

    // Only include customer_email for authenticated owners (or if explicitly in metadata for guest)
    if (!isGuest || session.metadata?.customer_email) {
      responseData.customer_email = session.customer_details?.email || session.metadata?.customer_email;
    }

    return new Response(JSON.stringify(responseData), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    console.error('Verify checkout error:', err instanceof Error ? err.message : 'Unknown error');
    return new Response(JSON.stringify({ error: 'Internal server error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});