import { useEffect } from 'react';
import { Dialog, DialogContent, DialogHeader, DialogTitle } from '@/components/ui/Dialog';
import { ProductForm } from '@/components/admin/ProductForm';
import type { Product } from '@/types/product';
import type { ProductFormData } from '@/utils/validation';

interface ProductDialogProps {
  isOpen: boolean;
  onClose: () => void;
  onSubmit: (data: ProductFormData) => Promise<void>;
  product?: Product | null;
  isLoading?: boolean;
}

export function ProductDialog({
  isOpen,
  onClose,
  onSubmit,
  product,
  isLoading = false,
}: ProductDialogProps) {
  const isEditing = !!product;

  const defaultValues: Partial<ProductFormData> = product
    ? {
        name: product.name,
        description: product.description || '',
        price_cents: product.price_cents,
        stock: product.stock,
        category: product.category || '',
        images: product.images || [],
        active: product.active,
      }
    : {};

  // Close on escape
  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && isOpen) {
        onClose();
      }
    };
    document.addEventListener('keydown', handleKeyDown);
    return () => document.removeEventListener('keydown', handleKeyDown);
  }, [isOpen, onClose]);

  if (!isOpen) return null;

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>{isEditing ? 'Editar producto' : 'Nuevo producto'}</DialogTitle>
        </DialogHeader>
        <ProductForm
          defaultValues={defaultValues}
          onSubmit={onSubmit}
          onClose={onClose}
          isLoading={isLoading}
          isEditing={isEditing}
        />
      </DialogContent>
    </Dialog>
  );
}
