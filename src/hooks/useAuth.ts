import { useEffect } from 'react';
import { useAuthStore } from '@/stores/authStore';
import { initializeAuth } from '@/stores/authStore';
import type { UserProfile } from '@/types/user';

// Initialize auth once
let authInitialized = false;

export function useAuth() {
  const {
    user,
    session,
    profile,
    loading,
    error,
    signUp,
    signIn,
    signOut,
    resetPassword,
    updatePassword,
    loadProfile,
    setError,
  } = useAuthStore();

  // Initialize auth on first use
  useEffect(() => {
    if (!authInitialized) {
      authInitialized = true;
      initializeAuth();
    }
  }, []);

  const isAuthenticated = !!user;
  const isMerchant = profile?.role === 'merchant';
  const isClient = profile?.role === 'client';

  return {
    // State
    user,
    session,
    profile,
    loading,
    error,
    isAuthenticated,
    isMerchant,
    isClient,

    // Actions
    signUp,
    signIn,
    signOut,
    resetPassword,
    updatePassword,
    loadProfile,
    clearError: () => setError(null),
  };
}

// Guards for protected routes (as hooks)
export function useRequireAuth(): { user: ReturnType<typeof useAuth>['user']; isLoading: boolean } {
  const { user, loading } = useAuth();
  return { user, isLoading: loading };
}

export function useRequireMerchant(): {
  user: ReturnType<typeof useAuth>['user'];
  profile: UserProfile | null;
  isLoading: boolean;
} {
  const { user, profile, loading, isMerchant } = useAuth();
  return { user, profile, isLoading: loading || !isMerchant };
}

export function useRequireClient(): {
  user: ReturnType<typeof useAuth>['user'];
  isLoading: boolean;
} {
  const { user, loading, isClient } = useAuth();
  return { user, isLoading: loading || !isClient };
}
