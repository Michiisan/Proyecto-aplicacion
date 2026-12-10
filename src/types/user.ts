import type { User, Session } from '@supabase/supabase-js';

export interface UserProfile {
  id: string;
  email: string;
  role: 'client' | 'merchant';
  business_name?: string;
  created_at: string;
}

export interface AuthState {
  user: User | null;
  session: Session | null;
  profile: UserProfile | null;
  loading: boolean;
  error: string | null;
}

export interface SignUpInput {
  email: string;
  password: string;
  role?: 'client' | 'merchant';
  business_name?: string;
}

export interface SignInInput {
  email: string;
  password: string;
}

export interface ResetPasswordInput {
  email: string;
}

export interface UpdatePasswordInput {
  password: string;
}

export function isMerchant(profile: UserProfile | null): boolean {
  return profile?.role === 'merchant';
}

export function isClient(profile: UserProfile | null): boolean {
  return profile?.role === 'client';
}

export function isAuthenticated(user: User | null): boolean {
  return user !== null;
}
