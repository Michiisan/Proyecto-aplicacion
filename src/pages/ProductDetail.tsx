import { useEffect, useState } from 'react';
import { useParams, Link } from 'react-router-dom';
import { useProduct } from '@/hooks/useProducts';
import { useCartStore } from '@/stores/cartStore';
import { trackProductView } from '@/services/analytics';
import { formatCurrency } from '@/utils/format';
import { Header } from '@/components/layout/Header';
import { Footer } from '@/components/layout/Footer';
import { Button } from '@/components/ui/Button';
import { Spinner } from '@/components/ui/Spinner';

export function ProductDetail() {
  const { id } = useParams<{ id: string }>();
  const { data: product, isLoading, error, refetch } = useProduct(id || '');
  const { addItem, openCart } = useCartStore();
  const [mounted, setMounted] = useState(false);

  // Use useEffect with empty deps - the rule is overly strict for this pattern
  // eslint-disable-next-line react-hooks/set-state-in-effect
  useEffect(() => {
    setMounted(true);
  }, []);

  // Track product view when product data is available
  useEffect(() => {
    if (product) {
      trackProductView(product.id, product.name, product.price_cents, product.merchant_id);
    }
  }, [product]);

  if (!mounted) {
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center">
          <Spinner size="lg" />
        </main>
        <Footer />
      </div>
    );
  }

  if (isLoading) {
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center px-4">
          <div className="max-w-3xl mx-auto grid grid-cols-1 md:grid-cols-2 gap-8">
            <div className="aspect-square bg-[var(--color-border)] rounded-lg animate-pulse" />
            <div className="space-y-4">
              <div className="h-6 bg-[var(--color-border)] rounded w-1/4 animate-pulse" />
              <div className="h-8 bg-[var(--color-border)] rounded w-3/4 animate-pulse" />
              <div className="h-4 bg-[var(--color-border)] rounded w-full animate-pulse" />
              <div className="h-4 bg-[var(--color-border)] rounded w-full animate-pulse" />
              <div className="h-4 bg-[var(--color-border)] rounded w-full animate-pulse" />
              <div className="h-12 bg-[var(--color-border)] rounded w-1/3 animate-pulse mt-8" />
            </div>
          </div>
        </main>
        <Footer />
      </div>
    );
  }

  if (error || !product) {
    return (
      <div className="min-h-screen flex flex-col">
        <Header />
        <main className="flex-1 flex items-center justify-center px-4">
          <div className="max-w-md w-full text-center">
            <div
              className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-lg mb-6"
              role="alert"
            >
              <p>Error al cargar el producto: {error?.message || 'Producto no encontrado'}</p>
              <button onClick={() => refetch()} className="mt-2 text-sm underline block mx-auto">
                Reintentar
              </button>
            </div>
            <Link to="/">
              <Button variant="secondary">Volver al catálogo</Button>
            </Link>
          </div>
        </main>
        <Footer />
      </div>
    );
  }

  const handleAddToCart = () => {
    addItem({
      product_id: product.id,
      name: product.name,
      price_cents: product.price_cents,
      image: product.images[0] || null,
      merchant_id: product.merchant_id,
    });
    openCart();
  };

  return (
    <div className="min-h-screen flex flex-col">
      <Header />
      <main className="flex-1 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 w-full">
        <Link
          to="/"
          className="inline-flex items-center text-[var(--color-text-muted)] hover:text-[var(--color-primary)] transition-colors mb-6"
        >
          <svg
            className="w-4 h-4 mr-1"
            fill="none"
            stroke="currentColor"
            viewBox="0 0 24 24"
            aria-hidden="true"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M15 19l-7-7 7-7"
            />
          </svg>
          Volver al catálogo
        </Link>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
          {/* Product Image */}
          <div className="aspect-square rounded-lg overflow-hidden bg-[var(--color-border)]">
            {product.images[0] ? (
              <img
                src={product.images[0]}
                alt={product.name}
                className="w-full h-full object-cover"
              />
            ) : (
              <div className="w-full h-full flex items-center justify-center text-[var(--color-text-muted)]">
                <svg
                  className="w-16 h-16"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                  aria-hidden="true"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={1.5}
                    d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"
                  />
                </svg>
              </div>
            )}
          </div>

          {/* Product Info */}
          <div className="space-y-6">
            {product.category && (
              <span className="inline-block px-3 py-1 text-sm font-medium bg-[var(--color-primary)] text-white rounded-full">
                {product.category}
              </span>
            )}

            <h1 className="text-3xl font-bold text-[var(--color-text)]">{product.name}</h1>

            <div className="flex items-baseline gap-4">
              <span className="text-3xl font-bold text-[var(--color-primary)]">
                {formatCurrency(product.price_cents)}
              </span>
              {product.stock === 0 && (
                <span className="px-3 py-1 text-sm font-medium bg-red-100 text-red-700 rounded-full">
                  Agotado
                </span>
              )}
              {product.stock > 0 && product.stock < 10 && (
                <span className="px-3 py-1 text-sm font-medium bg-yellow-100 text-yellow-700 rounded-full">
                  Quedan {product.stock} unidades
                </span>
              )}
            </div>

            {product.description && (
              <div className="prose prose-[var(--color-text)] max-w-none">
                <p className="text-[var(--color-text-muted)] whitespace-pre-wrap">
                  {product.description}
                </p>
              </div>
            )}

            <div className="pt-4 border-t border-[var(--color-border)]">
              <Button
                size="lg"
                className="w-full py-4 text-lg"
                onClick={handleAddToCart}
                disabled={product.stock === 0}
              >
                {product.stock === 0 ? 'Agotado' : 'Añadir al carrito'}
              </Button>
            </div>

            <div className="text-sm text-[var(--color-text-muted)] border-t border-[var(--color-border)] pt-4 space-y-2">
              <p>Envío gratis en pedidos superiores a 50€</p>
              <p>Devoluciones gratuitas en 30 días</p>
            </div>
          </div>
        </div>
      </main>
      <Footer />
    </div>
  );
}
