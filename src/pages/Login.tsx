import { Link, useNavigate, useLocation } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { useEffect } from 'react';
import { useAuth } from '@/hooks/useAuth';
import { useAuthStore } from '@/stores/authStore';
import { useToast } from '@/components/ui/ToastContext';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Checkbox } from '@/components/ui/Checkbox';
import { loginFormSchema, type LoginFormData } from '@/utils/validation';

export function Login() {
  const navigate = useNavigate();
  const location = useLocation();
  const { signIn, loading, error, clearError } = useAuth();
  const { showToast } = useToast();

  const from = (location.state as { from?: Location })?.from?.pathname || '/';

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormData>({
    resolver: zodResolver(loginFormSchema),
    defaultValues: { rememberMe: false },
  });

  const onSubmit = async (data: LoginFormData) => {
    clearError();
    try {
      await signIn({ email: data.email, password: data.password });
      // Get profile from store after signIn completes (loadProfile is awaited inside signIn)
      const { profile } = useAuthStore.getState();
      // Redirect based on role: merchants to admin, clients to 'from' or home
      const redirectTo = profile?.role === 'merchant' ? '/admin' : from;
      navigate(redirectTo, { replace: true });
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Error al iniciar sesión';
      showToast({ type: 'error', title: 'Error', message });
    }
  };

  // Show error from auth store if any - use useEffect to avoid setState during render
  useEffect(() => {
    if (error) {
      showToast({ type: 'error', title: 'Error', message: error });
      clearError();
    }
  }, [error, showToast, clearError]);

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
      <div className="max-w-md w-full space-y-8">
        <div>
          <Link to="/" className="text-3xl font-bold text-[var(--color-primary)] block text-center">
            E-Analytics
          </Link>
          <h2 className="mt-6 text-center text-2xl font-bold text-gray-900">Iniciar sesión</h2>
          <p className="mt-2 text-center text-sm text-gray-600">
            ¿No tienes cuenta?{' '}
            <Link
              to="/register"
              className="font-medium text-[var(--color-primary)] hover:text-[var(--color-primary-hover)]"
            >
              Regístrate
            </Link>
          </p>
        </div>

        <form className="mt-8 space-y-6" onSubmit={handleSubmit(onSubmit)}>
          <div className="space-y-4">
            <Input
              label="Correo electrónico"
              type="email"
              autoComplete="email"
              error={errors.email?.message}
              {...register('email')}
            />

            <div className="relative">
              <Input
                label="Contraseña"
                type="password"
                autoComplete="current-password"
                error={errors.password?.message}
                {...register('password')}
              />
              <Link
                to="/forgot-password"
                className="absolute right-3 bottom-3 text-sm text-[var(--color-primary)] hover:text-[var(--color-primary-hover)]"
              >
                ¿Olvidaste tu contraseña?
              </Link>
            </div>

            <div className="flex items-center justify-between">
              <Checkbox {...register('rememberMe')} id="rememberMe" label="Recordarme" />
            </div>
          </div>

          <Button type="submit" className="w-full" size="lg" disabled={isSubmitting || loading}>
            {isSubmitting || loading ? 'Iniciando sesión...' : 'Iniciar sesión'}
          </Button>
        </form>

        <p className="text-center text-sm text-gray-500">
          Demo: usa cualquier email/contraseña (mín. 8 chars) para probar
        </p>
      </div>
    </div>
  );
}
