import { useCartStore } from '@/stores/cartStore';
import { formatCurrency } from '@/utils/format';
import { Button } from '@/components/ui/Button';

interface CartItemProps {
  item: {
    product_id: string;
    name: string;
    price_cents: number;
    quantity: number;
    image: string | null;
  };
}

export function CartItem({ item }: CartItemProps) {
  const { updateQuantity, removeItem } = useCartStore();
  const lineTotal = item.price_cents * item.quantity;

  return (
    <li className="py-4 flex gap-4">
      <div className="relative h-20 w-20 flex-shrink-0 overflow-hidden rounded-md border border-[var(--color-border)]">
        {item.image ? (
          <img src={item.image} alt="" className="h-full w-full object-cover" loading="lazy" />
        ) : (
          <div className="h-full w-full flex items-center justify-center bg-[var(--color-border)] text-[var(--color-text-muted)]">
            <svg
              className="w-8 h-8"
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

      <div className="flex flex-1 flex-col">
        <div className="flex justify-between">
          <h4 className="text-sm font-medium text-[var(--color-text)]">{item.name}</h4>
          <p className="text-sm font-medium text-[var(--color-text)]">
            {formatCurrency(lineTotal)}
          </p>
        </div>
        <div className="flex flex-1 items-end justify-between mt-2">
          <div className="flex items-center gap-2">
            <Button
              variant="ghost"
              size="sm"
              onClick={() => updateQuantity(item.product_id, item.quantity - 1)}
              aria-label={`Disminuir cantidad de ${item.name}`}
            >
              <svg
                className="w-4 h-4"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
                aria-hidden="true"
              >
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M20 12H4" />
              </svg>
            </Button>
            <span className="text-sm font-medium text-[var(--color-text)] w-8 text-center">
              {item.quantity}
            </span>
            <Button
              variant="ghost"
              size="sm"
              onClick={() => updateQuantity(item.product_id, item.quantity + 1)}
              aria-label={`Aumentar cantidad de ${item.name}`}
            >
              <svg
                className="w-4 h-4"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
                aria-hidden="true"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M12 4v16m8-8H4"
                />
              </svg>
            </Button>
          </div>
          <Button
            variant="ghost"
            size="sm"
            className="text-[var(--color-text-muted)] hover:text-red-500"
            onClick={() => removeItem(item.product_id)}
            aria-label={`Eliminar ${item.name} del carrito`}
          >
            <svg
              className="w-4 h-4"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
              aria-hidden="true"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"
              />
            </svg>
          </Button>
        </div>
      </div>
    </li>
  );
}
