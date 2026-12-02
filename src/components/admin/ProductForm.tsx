import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { productFormSchema, type ProductFormData } from '@/utils/validation';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { Textarea } from '@/components/ui/Textarea';
import { Checkbox } from '@/components/ui/Checkbox';

// Form internal type with required 'active' since we always provide a default
type ProductFormInternal = ProductFormData & { active: boolean };

interface ProductFormProps {
  defaultValues?: Partial<ProductFormInternal>;
  onSubmit: (data: ProductFormInternal) => Promise<void>;
  onClose?: () => void;
  isLoading?: boolean;
  isEditing?: boolean;
}

const categories = [
  'Electrónica',
  'Ropa',
  'Hogar',
  'Deportes',
  'Libros',
  'Juguetes',
  'Salud y Belleza',
  'Automóvil',
  'Otro',
] as const;

export function ProductForm({
  defaultValues,
  onSubmit,
  onClose,
  isLoading = false,
  isEditing = false,
}: ProductFormProps) {
  const form = useForm<ProductFormInternal>({
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    resolver: zodResolver(productFormSchema) as any,
    defaultValues: {
      name: '',
      description: '',
      price_cents: 0,
      stock: 0,
      category: '',
      images: [],
      active: true,
      ...defaultValues,
    },
  });

  const handleSubmit = form.handleSubmit(async (data: ProductFormInternal) => {
    await onSubmit(data);
  });

  return (
    <form onSubmit={handleSubmit} className="space-y-6" noValidate>
      {/* Nombre */}
      <div>
        <label htmlFor="name" className="block text-sm font-medium text-gray-700 mb-1">
          Nombre del producto <span className="text-red-500">*</span>
        </label>
        <Input
          id="name"
          {...form.register('name')}
          placeholder="Ej: Auriculares inalámbricos"
          error={form.formState.errors.name?.message}
          disabled={isLoading}
        />
      </div>

      {/* Descripción */}
      <div>
        <label htmlFor="description" className="block text-sm font-medium text-gray-700 mb-1">
          Descripción
        </label>
        <Textarea
          id="description"
          {...form.register('description')}
          placeholder="Descripción del producto (opcional)"
          rows={3}
          error={form.formState.errors.description?.message}
          disabled={isLoading}
        />
      </div>

      {/* Precio y Stock en fila */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div>
          <label htmlFor="price_cents" className="block text-sm font-medium text-gray-700 mb-1">
            Precio (centavos) <span className="text-red-500">*</span>
          </label>
          <Input
            id="price_cents"
            type="number"
            min="1"
            step="1"
            {...form.register('price_cents', { valueAsNumber: true })}
            placeholder="Ej: 2999 para $29.99"
            error={form.formState.errors.price_cents?.message}
            disabled={isLoading}
          />
          <p className="mt-1 text-xs text-gray-500">
            Ingrese el precio en centavos (ej: 2999 = $29.99)
          </p>
        </div>

        <div>
          <label htmlFor="stock" className="block text-sm font-medium text-gray-700 mb-1">
            Stock <span className="text-red-500">*</span>
          </label>
          <Input
            id="stock"
            type="number"
            min="0"
            step="1"
            {...form.register('stock', { valueAsNumber: true })}
            placeholder="Ej: 50"
            error={form.formState.errors.stock?.message}
            disabled={isLoading}
          />
        </div>
      </div>

      {/* Categoría */}
      <div>
        <label htmlFor="category" className="block text-sm font-medium text-gray-700 mb-1">
          Categoría
        </label>
        <Select
          id="category"
          {...form.register('category')}
          options={categories.map(c => ({ value: c, label: c }))}
          placeholder="Seleccionar categoría"
          error={form.formState.errors.category?.message}
          disabled={isLoading}
        />
      </div>

      {/* Imágenes */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1">Imágenes (URLs)</label>
        <div className="space-y-2">
          {form.watch('images')?.map((_, index) => (
            <div key={index} className="flex gap-2">
              <Input
                {...form.register(`images.${index}`)}
                placeholder={`https://ejemplo.com/imagen${index + 1}.jpg`}
                error={form.formState.errors.images?.[index]?.message}
                disabled={isLoading}
              />
              <Button
                type="button"
                variant="ghost"
                size="sm"
                onClick={() => form.unregister(`images.${index}`)}
                disabled={isLoading}
              >
                Eliminar
              </Button>
            </div>
          ))}
          {(!form.watch('images') || form.watch('images')!.length === 0) && (
            <div className="flex gap-2">
              <Input
                {...form.register('images.0')}
                placeholder="https://ejemplo.com/imagen1.jpg"
                error={form.formState.errors.images?.[0]?.message}
                disabled={isLoading}
              />
              <Button
                type="button"
                variant="ghost"
                size="sm"
                onClick={() => form.unregister('images.0')}
                disabled={isLoading}
              >
                Eliminar
              </Button>
            </div>
          )}
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={() =>
              form.setValue('images', [...(form.getValues('images') || []), ''], {
                shouldValidate: true,
              })
            }
            disabled={isLoading}
          >
            + Añadir otra imagen
          </Button>
        </div>
      </div>

      {/* Activo */}
      <div>
        <Checkbox
          id="active"
          {...form.register('active')}
          label="Producto activo (visible en catálogo)"
          disabled={isLoading}
        />
      </div>

      {/* Botones */}
      <div className="flex justify-end gap-4 pt-4 border-t border-gray-200">
        <Button
          type="button"
          variant="secondary"
          onClick={() => {
            form.reset(defaultValues);
            onClose?.();
          }}
          disabled={isLoading}
        >
          Cancelar
        </Button>
        <Button type="submit" disabled={isLoading}>
          {isLoading ? 'Guardando...' : isEditing ? 'Actualizar producto' : 'Crear producto'}
        </Button>
      </div>
    </form>
  );
}
