interface EnvConfig {
  VITE_SUPABASE_URL: string;
  VITE_SUPABASE_ANON_KEY: string;
  VITE_STRIPE_PUBLISHABLE_KEY: string;
}

// Extend Window interface for test environment
declare global {
  interface Window {
    __TEST_ENV__?: Partial<EnvConfig>;
  }
}

// Allow overriding for tests
let _testEnv: Partial<EnvConfig> | null = null;

export function setTestEnv(env: Partial<EnvConfig>) {
  _testEnv = env;
}

export function clearTestEnv() {
  _testEnv = null;
}

function getEnvVar(key: keyof EnvConfig): string {
  // Check test env first (set via setTestEnv)
  if (_testEnv && _testEnv[key]) {
    return _testEnv[key]!;
  }
  // Check test env set via window (for Playwright tests)
  if (typeof window !== 'undefined' && window.__TEST_ENV__ && window.__TEST_ENV__[key]) {
    return window.__TEST_ENV__[key];
  }
  // Fall back to import.meta.env
  const value = import.meta.env[key];
  if (!value) {
    throw new Error(`Missing required environment variable: ${key}`);
  }
  return value;
}

// Use getter functions to allow lazy evaluation (after test env is set)
export function getSupabaseUrl(): string {
  return getEnvVar('VITE_SUPABASE_URL');
}

export function getSupabaseAnonKey(): string {
  return getEnvVar('VITE_SUPABASE_ANON_KEY');
}

export function getStripePublishableKey(): string {
  return getEnvVar('VITE_STRIPE_PUBLISHABLE_KEY');
}

// For backwards compatibility - use getters
export const env = {
  get VITE_SUPABASE_URL() {
    return getSupabaseUrl();
  },
  get VITE_SUPABASE_ANON_KEY() {
    return getSupabaseAnonKey();
  },
  get VITE_STRIPE_PUBLISHABLE_KEY() {
    return getStripePublishableKey();
  },
} as const;
