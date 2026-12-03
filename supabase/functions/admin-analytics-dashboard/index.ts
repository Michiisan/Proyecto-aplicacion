import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.39.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, OPTIONS',
};

interface DashboardParams {
  from: string;
  to: string;
  preset?: string;
  compare?: string;
}

function parseDate(dateStr: string): Date {
  const date = new Date(dateStr + 'T00:00:00.000Z');
  if (isNaN(date.getTime())) {
    throw new Error(`Invalid date format: ${dateStr}. Use YYYY-MM-DD`);
  }
  return date;
}

function formatDateForDb(date: Date): string {
  return date.toISOString().split('T')[0];
}

function addDays(date: Date, days: number): Date {
  const result = new Date(date);
  result.setDate(result.getDate() + days);
  return result;
}

function getPreviousPeriod(from: Date, to: Date): { from: Date; to: Date } {
  const diffDays = Math.floor((to.getTime() - from.getTime()) / (1000 * 60 * 60 * 24));
  return {
    from: addDays(from, -diffDays - 1),
    to: addDays(from, -1),
  };
}

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  if (req.method !== 'GET') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  try {
    // Create Supabase client with service role for admin access
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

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
      return new Response(JSON.stringify({ error: 'Invalid or expired token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Check if user is merchant - check profiles table first, then user_metadata as fallback
    const { data: profile } = await supabase
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .single();

    // Also check user_metadata for role (set during signup)
    const { data: { user: authUser } } = await supabase.auth.getUser(token);
    const userMetadataRole = authUser?.user_metadata?.role;

    const isMerchant = (profile?.role === 'merchant') || (userMetadataRole === 'merchant');

    if (!isMerchant) {
      return new Response(JSON.stringify({ error: 'Forbidden: merchant access required' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Parse query parameters
    const url = new URL(req.url);
    const params: DashboardParams = {
      from: url.searchParams.get('from') || '',
      to: url.searchParams.get('to') || '',
      preset: url.searchParams.get('preset') || undefined,
      compare: url.searchParams.get('compare') || undefined,
    };

    if (!params.from || !params.to) {
      return new Response(JSON.stringify({ error: 'Missing required parameters: from, to' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const fromDate = parseDate(params.from);
    const toDate = parseDate(params.to);

    if (fromDate > toDate) {
      return new Response(JSON.stringify({ error: 'from date must be before to date' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Calculate comparison period if requested
    let compareFrom: string | null = null;
    let compareTo: string | null = null;

    if (params.compare === 'previous') {
      const prev = getPreviousPeriod(fromDate, toDate);
      compareFrom = formatDateForDb(prev.from);
      compareTo = formatDateForDb(prev.to);
    } else if (params.compare === 'year-over-year') {
      const prevFrom = new Date(fromDate);
      prevFrom.setFullYear(prevFrom.getFullYear() - 1);
      const prevTo = new Date(toDate);
      prevTo.setFullYear(prevTo.getFullYear() - 1);
      compareFrom = formatDateForDb(prevFrom);
      compareTo = formatDateForDb(prevTo);
    }

    // Call the database function
    const { data, error } = await supabase.rpc('get_admin_dashboard', {
      p_merchant_id: user.id,
      p_from_date: formatDateForDb(fromDate),
      p_to_date: formatDateForDb(toDate),
      p_compare_from_date: compareFrom,
      p_compare_to_date: compareTo,
    });

    if (error) {
      console.error('Database function error:', error);
      return new Response(JSON.stringify({ error: 'Failed to fetch dashboard data' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    return new Response(JSON.stringify(data), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    console.error('Edge function error:', err);
    return new Response(JSON.stringify({ error: 'Internal server error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});