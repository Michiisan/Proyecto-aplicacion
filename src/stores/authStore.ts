import { create } from 'zustand';
import { persist, devtools, type PersistStorage } from 'zustand/middleware';
import type { User, Session } from '@supabase/supabase-js';
import type {
  UserProfile,
  AuthState,
  SignUpInput,
  SignInInput,
  ResetPasswordInput,
  UpdatePasswordInput,
} from '@/types/user';
import { getSession, onAuthStateChange, getSupabase } from '@/services/supabase';
import { mockAuthApi, isMockAuthEnabled } from '@/services/mockAuth';
import { useCartStore } from './cartStore';

interface PersistedAuthState {
  session: Session | null;
}

const localStoragePersist: PersistStorage<PersistedAuthState> = {
  getItem: name => {
    const item = localStorage.getItem(name);
    return item ? JSON.parse(item) : null;
  },
  setItem: (name, value) => localStorage.setItem(name, JSON.stringify(value)),
  removeItem: name => localStorage.removeItem(name),
};

export const useAuthStore = create<
  AuthState & {
    signUp: (input: SignUpInput) => Promise<{ user: User | null; session: Session | null }>;
    signIn: (input: SignInInput) => Promise<{ user: User | null; session: Session | null }>;
    signOut: () => Promise<void>;
    resetPassword: (input: ResetPasswordInput) => Promise<void>;
    updatePassword: (input: UpdatePasswordInput) => Promise<void>;
    loadProfile: () => Promise<void>;
    setSession: (session: Session | null) => void;
    setProfile: (profile: UserProfile | null) => void;
    setLoading: (loading: boolean) => void;
    setError: (error: string | null) => void;
  }
>()(
  devtools(
    persist(
      (set, get) => ({
        user: null,
        session: null,
        profile: null,
        loading: true,
        error: null,

        setSession: session => set({ session, user: session?.user ?? null }),
        setProfile: profile => set({ profile }),
        setLoading: loading => set({ loading }),
        setError: error => set({ error }),

        signUp: async input => {
          set({ loading: true, error: null });
          try {
            // MOCK MODE
            if (isMockAuthEnabled()) {
              const result = await mockAuthApi.signUp(input);
              if (result.session) {
                set({ session: result.session, user: result.user });
                await get().loadProfile();
                // Clear cart for new user
                useCartStore.getState().clearCart();
              }
              return result;
            }

            // REAL MODE
            const { data, error } = await getSupabase().auth.signUp({
              email: input.email,
              password: input.password,
              options: {
                data: { role: input.role || 'client' },
              },
            });
            if (error) throw error;
            if (data.session) {
              set({ session: data.session, user: data.user });
              await get().loadProfile();
              // Clear cart for new user
              useCartStore.getState().clearCart();
            }
            return { user: data.user, session: data.session };
          } catch (error) {
            const message = error instanceof Error ? error.message : 'Error al registrarse';
            set({ error: message });
            throw error;
          } finally {
            set({ loading: false });
          }
        },

        signIn: async input => {
          set({ loading: true, error: null });
          try {
            // MOCK MODE
            if (isMockAuthEnabled()) {
              const result = await mockAuthApi.signIn(input);
              if (result.session) {
                set({ session: result.session, user: result.user });
                await get().loadProfile();
                // Clear cart on sign in for fresh session (demo UX)
                useCartStore.getState().clearCart();
              }
              return result;
            }

            // REAL MODE
            const { data, error } = await getSupabase().auth.signInWithPassword({
              email: input.email,
              password: input.password,
            });
            if (error) throw error;
            if (data.session) {
              set({ session: data.session, user: data.user });
              await get().loadProfile();
              // Clear cart on sign in for fresh session (demo UX)
              useCartStore.getState().clearCart();
            }
            return { user: data.user, session: data.session };
          } catch (error) {
            const message = error instanceof Error ? error.message : 'Error al iniciar sesión';
            set({ error: message });
            throw error;
          } finally {
            set({ loading: false });
          }
        },

        signOut: async () => {
          set({ loading: true });
          try {
            // MOCK MODE
            if (isMockAuthEnabled()) {
              await mockAuthApi.signOut();
              // Clear Zustand persisted storage
              if (typeof window !== 'undefined') {
                localStorage.removeItem('auth-storage');
              }
              set({ user: null, session: null, profile: null });
              return;
            }

            // REAL MODE
            const { error } = await getSupabase().auth.signOut();
            if (error) throw error;
            if (typeof window !== 'undefined') {
              localStorage.removeItem('auth-storage');
            }
            set({ user: null, session: null, profile: null });
          } catch (error) {
            const message = error instanceof Error ? error.message : 'Error al cerrar sesión';
            set({ error: message });
            throw error;
          } finally {
            set({ loading: false });
          }
        },

        resetPassword: async input => {
          set({ loading: true, error: null });
          try {
            // MOCK MODE - no-op, solo simula éxito
            if (isMockAuthEnabled()) {
              await new Promise(resolve => setTimeout(resolve, 300));
              console.log('[MOCK] Password reset email sent to:', input.email);
              return;
            }

            // REAL MODE
            const { error } = await getSupabase().auth.resetPasswordForEmail(input.email, {
              redirectTo: `${window.location.origin}/reset-password`,
            });
            if (error) throw error;
          } catch (error) {
            const message =
              error instanceof Error ? error.message : 'Error al solicitar restablecimiento';
            set({ error: message });
            throw error;
          } finally {
            set({ loading: false });
          }
        },

        updatePassword: async input => {
          set({ loading: true, error: null });
          try {
            // MOCK MODE - no-op
            if (isMockAuthEnabled()) {
              await new Promise(resolve => setTimeout(resolve, 300));
              console.log('[MOCK] Password updated');
              return;
            }

            // REAL MODE
            const { error } = await getSupabase().auth.updateUser({ password: input.password });
            if (error) throw error;
          } catch (error) {
            const message =
              error instanceof Error ? error.message : 'Error al actualizar contraseña';
            set({ error: message });
            throw error;
          } finally {
            set({ loading: false });
          }
        },

        loadProfile: async () => {
          try {
            // MOCK MODE
            if (isMockAuthEnabled()) {
              const user = await mockAuthApi.getUser();
              if (!user) {
                set({ profile: null });
                return;
              }

              const role = (user.user_metadata?.role as 'client' | 'merchant') || 'client';
              const business_name = user.user_metadata?.business_name;

              set({
                profile: {
                  id: user.id,
                  email: user.email!,
                  role,
                  business_name,
                  created_at: user.created_at,
                },
              });
              return;
            }

            // REAL MODE
            const {
              data: { user },
            } = await getSupabase().auth.getUser();
            if (!user) {
              set({ profile: null });
              return;
            }

            const role = (user.user_metadata?.role as 'client' | 'merchant') || 'client';
            const business_name = user.user_metadata?.business_name;

            set({
              profile: {
                id: user.id,
                email: user.email!,
                role,
                business_name,
                created_at: user.created_at,
              },
            });
          } catch (error) {
            console.error('Failed to load profile:', error);
            set({ profile: null });
          }
        },
      }),
      {
        name: 'auth-storage',
        storage: localStoragePersist,
        partialize: state => ({
          user: state.user,
          session: state.session,
          profile: state.profile,
        }),
      }
    ),
    { name: 'auth-store' }
  )
);

export async function initializeAuth() {
  const store = useAuthStore.getState();
  store.setLoading(true);

  try {
    // MOCK MODE
    if (isMockAuthEnabled()) {
      // Crear usuarios demo si no existen
      await mockAuthApi._createDemoUsers();

      const session = await mockAuthApi.getSession();
      if (session) {
        store.setSession(session);
        await store.loadProfile();
      }
      store.setLoading(false);

      // Simular listener de auth changes para mock
      // En mock no hay real-time, pero podríamos escuchar storage events
      return;
    }

    // REAL MODE
    const session = await getSession();
    if (session) {
      store.setSession(session);
      await store.loadProfile();
    }
  } catch (error) {
    console.error('Auth initialization failed:', error);
  } finally {
    store.setLoading(false);
  }

  onAuthStateChange((_event, session) => {
    const store = useAuthStore.getState();
    if (session) {
      store.setSession(session);
      store.loadProfile();
    } else {
      store.setSession(null);
      store.setProfile(null);
    }
  });
}
