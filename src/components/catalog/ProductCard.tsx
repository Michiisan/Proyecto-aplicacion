import { Link } from 'react-router-dom';
import { useCartStore } from '@/stores/cartStore';
import { Card } from '@/components/ui/Card';
import { Button } from '@/components/ui/Button';
import { formatCurrency } from '@/utils/format';
import { ProductCardImage } from '@/components/ui/OptimizedImage';
import type { Product } from '@/types/product';

interface ProductCardProps {
  product: Product;
}

export function ProductCard({ product }: ProductCardProps) {
  const { addItem, openCart } = useCartStore();

  const handleAddToCart = (e: React.MouseEvent) => {
    e.preventDefault();
    e.stopPropagation();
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
    <Card
      variant="outlined"
      className="flex flex-col h-full group"
      data-testid={`test-product-card-${product.id}`}
    >
      <Link to={`/product/${product.id}`} className="block">
        <div className="aspect-square relative overflow-hidden rounded-t-lg bg-[var(--color-border)]">
          {product.images[0] ? (
            <ProductCardImage
              src={product.images[0]}
              alt={product.name}
              className="transition-transform duration-300 group-hover:scale-105"
            />
          ) : (
            <div className="h-full w-full flex items-center justify-center text-[var(--color-text-muted)]">
              <svg
                className="w-12 h-12"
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
          {product.category && (
            <span className="absolute top-2 left-2 px-2 py-1 text-xs font-medium bg-black/60 text-white rounded">
              {product.category}
            </span>
          )}
        </div>
      </Link>

      <div className="flex flex-1 flex-col p-4">
        <Link to={`/product/${product.id}`} className="block">
          <h3 className="font-medium text-[var(--color-text)] line-clamp-2 mb-2 group-hover:text-[var(--color-primary)] transition-colors">
            {product.name}
          </h3>
        </Link>
        {product.description && (
          <p className="text-sm text-[var(--color-text-muted)] line-clamp-2 mb-3 flex-1">
            {product.description}
          </p>
        )}

        <div className="flex items-center justify-between mt-auto pt-4 border-t border-[var(--color-border)]">
          <span className="text-lg font-bold text-[var(--color-primary)]">
            {formatCurrency(product.price_cents)}
          </span>
          <Button
            size="sm"
            onClick={handleAddToCart}
            disabled={product.stock === 0}
            aria-label={product.stock === 0 ? 'Sin stock' : `Añadir ${product.name} al carrito`}
            data-testid={`test-add-to-cart-${product.id}`}
          >
            {product.stock === 0 ? 'Agotado' : 'Añadir'}
          </Button>
        </div>
      </div>
    </Card>
  );
}
