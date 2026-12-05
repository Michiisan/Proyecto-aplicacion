import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.0';
import Stripe from 'https://esm.sh/stripe@14.18.0';

// Allowed origins for CORS
const ALLOWED_ORIGINS = [
  'https://ecommerce-analytics-dashboard-michiisan.vercel.app',
  'https://ecommerce-analytics-dashboard-git-master-michiisan.vercel.app',
  'https://proyecto-aplicacion-five.vercel.app',
  'https://aplicacion-wine.vercel.app',
  'http://localhost:5173',
  'http://localhost:3000',
];

// Allowed image hosts for Stripe product images
const ALLOWED_IMAGE_HOSTS = ['vnsrszrtfonvzfrzswpf.supabase.co'];

// Allowed redirect hosts for success/cancel URLs (prevent open redirect)
const ALLOWED_REDIRECT_HOSTS = [
  'ecommerce-analytics-dashboard-michiisan.vercel.app',
  'ecommerce-analytics-dashboard-git-master-michiisan.vercel.app',
  'proyecto-aplicacion-five.vercel.app',
  'aplicacion-wine.vercel.app',
  'localhost',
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

function validateImageUrl(url: string): string | null {
  try {
    const parsed = new URL(url);
    if (parsed.protocol !== 'https:') return null;
    if (!ALLOWED_IMAGE_HOSTS.includes(parsed.hostname)) return null;
    return url;
  } catch {
    return null;
  }
}

function validateRedirectUrl(url: string): string | null {
  try {
    // Allow relative URLs (starting with / but not //)
    if (url.startsWith('/') && !url.startsWith('//')) return url;

    const parsed = new URL(url);
    // Only allow HTTPS in production (HTTP allowed for localhost)
    if (parsed.protocol !== 'https:' && parsed.protocol !== 'http:') return null;
    if (parsed.protocol === 'http:' && !parsed.hostname.startsWith('localhost')) return null;

    // Check against allowed hosts - use host (hostname:port) for localhost with port
    const host = parsed.host; // includes port if non-standard
    if (ALLOWED_REDIRECT_HOSTS.includes(parsed.hostname) || ALLOWED_REDIRECT_HOSTS.includes(host)) {
      return url;
    }
    return null;
  } catch {
    return null;
  }
}

function validateQuantity(quantity: unknown): number | null {
  if (!Number.isInteger(quantity)) return null;
  if (quantity < 1) return null;
  if (quantity > 999) return null; // reasonable upper bound
  return quantity as number;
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

    console.log('Environment check:', {
      hasSupabaseUrl: !!supabaseUrl,
      hasServiceKey: !!supabaseServiceKey,
      hasStripeKey: !!stripeSecretKey
    });

    if (!supabaseUrl || !supabaseServiceKey || !stripeSecretKey) {
      console.error('Missing environment variables');
      return new Response(JSON.stringify({ error: 'Server configuration error' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey);
    const stripe = new Stripe(stripeSecretKey, { apiVersion: '2023-10-16' });

    // Get user from auth header
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Missing authorization header' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const token = authHeader.replace('Bearer ', '');
    const { data: { user }, error: authError } = await supabase.auth.getUser(token);

    if (authError || !user) {
      console.error('Auth error:', authError?.message);
      return new Response(JSON.stringify({ error: 'Invalid or expired token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    console.log('User from token:', { userId: user.id, email: user.email });

    // Parse request body
    const body = await req.json();
    const { items, customerEmail, successUrl, cancelUrl, metadata } = body;

    // Type for cart items
    interface CartItem {
      product_id: string;
      quantity: number;
      price_cents?: number;
    }

    if (!items || !items.length || !customerEmail) {
      return new Response(JSON.stringify({ error: 'Missing required fields: items, customerEmail' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Validate quantities for all items
    for (const item of items as CartItem[]) {
      const qty = validateQuantity(item.quantity);
      if (qty === null) {
        return new Response(JSON.stringify({ error: 'Invalid quantity: must be a positive integer (max 999)' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }
      // Normalize quantity to validated integer
      item.quantity = qty;
    }

    // Validate redirect URLs to prevent open redirect
    const validatedSuccessUrl = validateRedirectUrl(successUrl);
    const validatedCancelUrl = validateRedirectUrl(cancelUrl);

    if (!validatedSuccessUrl || !validatedCancelUrl) {
      return new Response(JSON.stringify({ error: 'Invalid redirect URLs' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Verify merchant_id is provided
    const merchantId = metadata?.merchant_id;
    if (!merchantId) {
      return new Response(JSON.stringify({ error: 'Missing merchant_id in metadata' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Verify the merchant exists and has merchant/admin role
    // Using RPC function to bypass RLS issues
    console.log('Checking merchant profile...');
    const { data: merchantProfile, error: merchantError } = await supabase
      .rpc('get_merchant_role', { merchant_id: merchantId });

    console.log('Merchant profile check:', { merchantId, hasProfile: !!merchantProfile, merchantRole: merchantProfile?.[0]?.role, error: merchantError?.message });

    if (merchantError) {
      console.error('Merchant query error:', merchantError.message);
      return new Response(JSON.stringify({ error: 'Server error checking merchant' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    if (!merchantProfile || merchantProfile.length === 0 || (merchantProfile[0].role !== 'merchant' && merchantProfile[0].role !== 'admin')) {
      console.error('Invalid merchant', { merchantId, hasProfile: !!merchantProfile, merchantRole: merchantProfile?.[0]?.role });
      return new Response(JSON.stringify({ error: 'Invalid merchant' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // If the user is a merchant, verify they own the products
    // Fetch user role from secure server-side source (profiles table) instead of user_metadata
    const { data: profile } = await supabase
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .single();
    const userRole = profile?.role || user.app_metadata?.role;

    if (userRole === 'merchant' && merchantId !== user.id) {
      return new Response(JSON.stringify({ error: 'Forbidden: not your products' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Validate items against database - fetch products, verify ownership, use DB price/stock
    const productIds = (items as CartItem[]).map((item) => item.product_id);
    console.log('Querying products with service role:', { productIds, merchantId });

    const { data: products, error: productsError } = await supabase
      .from('products')
      .select('id, price_cents, name, images, stock, merchant_id, active')
      .in('id', productIds)
      .eq('merchant_id', merchantId)
      .eq('active', true);

    console.log('Products validation:', { productIds, found: products?.length || 0, error: productsError?.message });

    if (productsError) {
      console.error('Products query error:', productsError);
      return new Response(JSON.stringify({ error: 'Internal server error' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const productMap = new Map((products || []).map((p) => [p.id, p]));

    // Filter items to only include available products
    const validItems: CartItem[] = [];
    const unavailableProducts: string[] = [];

    for (const item of items as CartItem[]) {
      const product = productMap.get(item.product_id);
      if (!product) {
        unavailableProducts.push(item.product_id);
        continue;
      }
      if (item.quantity > product.stock) {
        unavailableProducts.push(item.product_id);
        continue;
      }
      validItems.push(item);
    }

    if (validItems.length === 0) {
      return new Response(JSON.stringify({
        error: 'No valid products available for checkout',
        unavailableProducts
      }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Log warning if some products were filtered out
    if (unavailableProducts.length > 0) {
      console.warn('Some products unavailable, filtered out:', { unavailableProducts, validCount: validItems.length });
    }

    // Build validated line items using DB data
    const lineItems = validItems.map((item) => {
      const product = productMap.get(item.product_id)!;

      // Use validated image URL from database
      const validImage = product.images?.[0] ? validateImageUrl(product.images[0]) : null;

      return {
        price_data: {
          currency: 'eur',
          unit_amount: product.price_cents, // Use DB price, not client price
          product_data: {
            name: product.name,
            images: validImage ? [validImage] : [],
          },
        },
        quantity: item.quantity,
      };
    });

    // Create Stripe checkout session
    const session = await stripe.checkout.sessions.create({
      payment_method_types: ['card'],
      line_items: lineItems,
      mode: 'payment',
      success_url: validatedSuccessUrl,
      cancel_url: validatedCancelUrl,
      customer_email: customerEmail,
      metadata: {
        merchant_id: merchantId,
        items: JSON.stringify(validItems),
        customer_email: customerEmail,
      },
    });

    return new Response(JSON.stringify({
      sessionId: session.id,
      url: session.url,
    }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    console.error('Create checkout error:', err instanceof Error ? err.message : 'Unknown error');
    return new Response(JSON.stringify({ error: 'Internal server error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});