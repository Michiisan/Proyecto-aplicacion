import {
  createClient,
  type SupabaseClient,
  type AuthChangeEvent,
  type Session,
} from '@supabase/supabase-js';
import { getSupabaseUrl, getSupabaseAnonKey } from '@/utils/env';

let supabaseInstance: SupabaseClient | null = null;

export function getSupabaseClient(): SupabaseClient {
  if (!supabaseInstance) {
    supabaseInstance = createClient(getSupabaseUrl(), getSupabaseAnonKey(), {
      auth: {
        autoRefreshToken: true,
        persistSession: true,
        detectSessionInUrl: true,
      },
    });
  }
  return supabaseInstance;
}

// Allow resetting the instance for tests
export function resetSupabaseClientForTests(): void {
  supabaseInstance = null;
}

// Expose reset function globally for Playwright tests
if (typeof window !== 'undefined' && import.meta.env.MODE === 'test') {
  (window as Window & { resetSupabaseClientForTests?: () => void }).resetSupabaseClientForTests =
    resetSupabaseClientForTests;
}

// For SSR environments (if needed in future)
export function createServerSupabaseClient(): SupabaseClient {
  return createClient(getSupabaseUrl(), getSupabaseAnonKey(), {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}

// Export getter for direct use (lazy evaluation)
export function getSupabase(): SupabaseClient {
  return getSupabaseClient();
}

// Auth helpers
export async function getSession() {
  const {
    data: { session },
    error,
  } = await getSupabase().auth.getSession();
  if (error) throw error;
  return session;
}

export async function getUser() {
  const {
    data: { user },
    error,
  } = await getSupabase().auth.getUser();
  if (error) throw error;
  return user;
}

export function onAuthStateChange(
  callback: (event: AuthChangeEvent, session: Session | null) => void
) {
  return getSupabase().auth.onAuthStateChange(callback);
}
