import { Button } from '@/components/ui/Button';
import { formatCurrency } from '@/utils/format';

interface CartSummaryProps {
  subtotal: number;
  tax: number;
  shipping: number;
  total: number;
  itemCount: number;
  onCheckout: () => void;
  onClose: () => void;
}

export function CartSummary({
  subtotal,
  tax,
  shipping,
  total,
  itemCount,
  onCheckout,
  onClose,
}: CartSummaryProps) {
  return (
    <div className="border-t border-[var(--color-border)] p-4 bg-[var(--color-surface-elevated)]">
      <dl className="space-y-2 text-sm">
        <div className="flex justify-between">
          <dt className="text-[var(--color-text-muted)]">Subtotal ({itemCount} items)</dt>
          <dd className="text-[var(--color-text)] font-medium">{formatCurrency(subtotal)}</dd>
        </div>
        {tax > 0 && (
          <div className="flex justify-between">
            <dt className="text-[var(--color-text-muted)]">Impuestos</dt>
            <dd className="text-[var(--color-text)]">{formatCurrency(tax)}</dd>
          </div>
        )}
        {shipping > 0 && (
          <div className="flex justify-between">
            <dt className="text-[var(--color-text-muted)]">Envío</dt>
            <dd className="text-[var(--color-text)]">{formatCurrency(shipping)}</dd>
          </div>
        )}
        <div className="flex justify-between border-t border-[var(--color-border)] pt-2">
          <dt className="text-[var(--color-text)] font-semibold">Total</dt>
          <dd className="text-[var(--color-text)] font-semibold text-lg">
            {formatCurrency(total)}
          </dd>
        </div>
      </dl>

      <div className="mt-4 space-y-2">
        <Button className="w-full" size="lg" onClick={onCheckout} disabled={itemCount === 0}>
          Finalizar compra
        </Button>
        <Button variant="secondary" className="w-full" onClick={onClose}>
          Seguir comprando
        </Button>
      </div>

      <p className="mt-4 text-center text-xs text-[var(--color-text-muted)]">
        Pago seguro con Stripe (modo prueba)
      </p>
    </div>
  );
}
