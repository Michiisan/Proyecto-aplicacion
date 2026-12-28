import { Link, useNavigate } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { useEffect, useState } from 'react';
import { useAuth } from '@/hooks/useAuth';
import { useToast } from '@/components/ui/ToastContext';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { registerFormSchema, type RegisterFormData } from '@/utils/validation';
import { mockAuthApi } from '@/services/mockAuth';

const ROLE_OPTIONS = [
  { value: 'client', label: 'Cliente' },
  { value: 'merchant', label: 'Comerciante (panel admin)' },
];

export function Register() {
  const navigate = useNavigate();
  const { signUp, loading, error, clearError } = useAuth();
  const { showToast } = useToast();
  const [allowMerchant, setAllowMerchant] = useState(true);

  // Check if merchant already exists on mount
  useEffect(() => {
    const checkMerchant = async () => {
      const hasMerchant = mockAuthApi._hasMerchant?.() || false;
      setAllowMerchant(!hasMerchant);
    };
    checkMerchant();
  }, []);

  const {
    register,
    handleSubmit,
    watch,
    formState: { errors, isSubmitting },
  } = useForm<RegisterFormData>({
    resolver: zodResolver(registerFormSchema),
    defaultValues: { role: 'client' as const },
  });

  const password = watch('password');
  const confirmPassword = watch('confirmPassword');

  const onSubmit = async (data: RegisterFormData) => {
    clearError();
    try {
      const { session } = await signUp({
        email: data.email,
        password: data.password,
        role: data.role,
      });
      if (session) {
        showToast({
          type: 'success',
          title: '¡Cuenta creada!',
          message: 'Redirigiendo...',
        });
        // Redirect based on role: merchants to admin, clients to home
        const redirectTo = data.role === 'merchant' ? '/admin' : '/';
        navigate(redirectTo, { replace: true });
      } else {
        // Email confirmation required - redirect to login
        showToast({
          type: 'info',
          title: '¡Cuenta creada!',
          message: 'Revisa tu email para confirmar la cuenta. Luego inicia sesión.',
        });
        navigate('/login', { replace: true });
      }
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Error al registrarse';
      showToast({ type: 'error', title: 'Error', message });
    }
  };

  // Show error from auth store if any
  if (error) {
    showToast({ type: 'error', title: 'Error', message: error });
    clearError();
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
      <div className="max-w-md w-full space-y-8">
        <div>
          <Link to="/" className="text-3xl font-bold text-[var(--color-primary)] block text-center">
            E-Analytics
          </Link>
          <h2 className="mt-6 text-center text-2xl font-bold text-gray-900">Crear cuenta</h2>
          <p className="mt-2 text-center text-sm text-gray-600">
            ¿Ya tienes cuenta?{' '}
            <Link
              to="/login"
              className="font-medium text-[var(--color-primary)] hover:text-[var(--color-primary-hover)]"
            >
              Inicia sesión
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

            <Input
              label="Contraseña"
              type="password"
              autoComplete="new-password"
              error={errors.password?.message}
              helperText={password && password.length < 8 ? 'Mínimo 8 caracteres' : undefined}
              {...register('password')}
            />

            <Input
              label="Confirmar contraseña"
              type="password"
              autoComplete="new-password"
              error={errors.confirmPassword?.message}
              helperText={
                password && confirmPassword && password !== confirmPassword
                  ? 'Las contraseñas no coinciden'
                  : undefined
              }
              {...register('confirmPassword')}
            />

            <Select
              label="Tipo de cuenta"
              options={
                allowMerchant ? ROLE_OPTIONS : ROLE_OPTIONS.filter(o => o.value !== 'merchant')
              }
              error={errors.role?.message}
              value={watch('role')}
              onChangeEvent={register('role').onChange}
              disabled={!allowMerchant}
            />
            {!allowMerchant && (
              <p className="text-sm text-gray-500 text-center">
                Ya existe una cuenta de administrador. Solo se permite una.
              </p>
            )}
          </div>

          <Button type="submit" className="w-full" size="lg" disabled={isSubmitting || loading}>
            {isSubmitting || loading ? 'Creando cuenta...' : 'Crear cuenta'}
          </Button>
        </form>

        <p className="text-center text-sm text-gray-500">
          Al registrarte, aceptas nuestros{' '}
          <Link to="/terms" className="text-[var(--color-primary)] hover:underline">
            Términos de servicio
          </Link>{' '}
          y{' '}
          <Link to="/privacy" className="text-[var(--color-primary)] hover:underline">
            Política de privacidad
          </Link>
        </p>
      </div>
    </div>
  );
}
