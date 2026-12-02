import { useEffect, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { Header } from '@/components/layout/Header';
import { Footer } from '@/components/layout/Footer';
import { Spinner } from '@/components/ui/Spinner';
import { Button } from '@/components/ui/Button';
import { useCartStore } from '@/stores/cartStore';

export function Checkout() {
  const [searchParams] = useSearchParams();
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const { createCheckoutSession, redirectToCheckout, getItemCount } = useCartStore();

  useEffect(() => {
    const sessionId = searchParams.get('session_id');

    if (sessionId) {
      // This is a return from Stripe success - redirect to success page
      window.location.href = `/checkout/success?session_id=${sessionId}`;
      return;
    }

    // Initiate checkout if not already done
    const initCheckout = async () => {
      if (getItemCount() === 0) {
        setError('El carrito está vacío');
        setLoading(false);
        return;
      }

      try {
        const { sessionId, url } = await createCheckoutSession('customer@example.com');
        await redirectToCheckout(sessionId, url);
      } catch (err) {
        setError(err instanceof Error ? err.message : 'Error al iniciar el pago');
        setLoading(false);
      }
    };

    initCheckout();
  }, [searchParams, createCheckoutSession, redirectToCheckout, getItemCount]);

  if (loading) {
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center">
          <div className="text-center">
            <Spinner size="lg" className="mx-auto mb-4" />
            <p className="text-[var(--color-text-muted)]">Redirigiendo a Stripe Checkout...</p>
          </div>
        </main>
        <Footer />
      </div>
    );
  }

  return (
    <div className="min-h-screen flex flex-col">
      <Header />
      <main className="flex-1 flex items-center justify-center px-4">
        <div className="max-w-md w-full text-center">
          <div
            className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-lg mb-6"
            role="alert"
          >
            <p>{error || 'No se pudo iniciar el proceso de pago'}</p>
          </div>
          <Button variant="secondary" onClick={() => window.history.back()}>
            Volver al carrito
          </Button>
        </div>
      </main>
      <Footer />
    </div>
  );
}
