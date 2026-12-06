import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { useState } from 'react';
import { productFormSchema, type ProductFormData } from '@/utils/validation';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { Textarea } from '@/components/ui/Textarea';
import { Checkbox } from '@/components/ui/Checkbox';
import { getSupabase } from '@/services/supabase';
import { useToast } from '@/components/ui/ToastContext';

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

  const { showToast } = useToast();

  const handleSubmit = form.handleSubmit(async (data: ProductFormInternal) => {
    await onSubmit(data);
  });

  // Image upload state
  const [uploading, setUploading] = useState<string[]>([]);

  const uploadImage = async (file: File): Promise<string> => {
    const supabase = getSupabase();
    const userId = (await supabase.auth.getUser()).data.user?.id;
    if (!userId) throw new Error('No autenticado');

    const fileExt = file.name.split('.').pop();
    const fileName = `${Date.now()}-${Math.random().toString(36).slice(2)}.${fileExt}`;
    const filePath = `${userId}/${fileName}`;

    const { error } = await supabase.storage
      .from('product-images')
      .upload(filePath, file, { cacheControl: '3600', upsert: false });

    if (error) throw error;

    const { data } = supabase.storage.from('product-images').getPublicUrl(filePath);
    return data.publicUrl;
  };

  const handleFileSelect = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || []);
    if (files.length === 0) return;

    // Validate files
    for (const file of files) {
      if (!file.type.startsWith('image/')) {
        showToast({ type: 'error', title: `${file.name}: Solo se permiten imágenes` });
        return;
      }
      if (file.size > 5 * 1024 * 1024) {
        showToast({ type: 'error', title: `${file.name}: Máximo 5MB` });
        return;
      }
    }

    setUploading(files.map(f => f.name));
    const currentImages = form.getValues('images') || [];

    try {
      const urls = await Promise.all(files.map(uploadImage));
      form.setValue('images', [...currentImages, ...urls], { shouldValidate: true });
      showToast({
        type: 'success',
        title: `${files.length} imagen${files.length > 1 ? 'es' : ''} subida${files.length > 1 ? 's' : ''}`,
      });
    } catch (err) {
      showToast({ type: 'error', title: 'Error al subir imágenes' });
      console.error(err);
    } finally {
      setUploading([]);
      e.target.value = '';
    }
  };

  const handleDrop = (e: React.DragEvent<HTMLDivElement>) => {
    e.preventDefault();
    e.currentTarget.classList.remove('border-primary-500', 'bg-primary-50');
    const files = Array.from(e.dataTransfer.files);
    if (files.length > 0) {
      // Create a synthetic event for handleFileSelect
      const input = document.getElementById('image-upload') as HTMLInputElement;
      const dt = new DataTransfer();
      files.forEach(f => dt.items.add(f));
      input.files = dt.files;
      input.dispatchEvent(new Event('change', { bubbles: true }));
    }
  };

  const removeImage = (index: number) => {
    const currentImages = form.getValues('images') || [];
    const newImages = currentImages.filter((_, i) => i !== index);
    form.setValue('images', newImages, { shouldValidate: true });
  };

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
          value={form.watch('category')}
          onChangeEvent={form.register('category').onChange}
          options={categories.map(c => ({ value: c, label: c }))}
          placeholder="Seleccionar categoría"
          error={form.formState.errors.category?.message}
          disabled={isLoading}
        />
      </div>

      {/* Imágenes */}
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1">
          Imágenes{' '}
          <span className="text-gray-500 text-normal">(arrastra archivos o pega URLs)</span>
        </label>
        <div className="space-y-3">
          {/* File upload zone */}
          <div
            className="border-2 border-dashed border-gray-300 rounded-lg p-6 text-center hover:border-primary-500 transition-colors relative"
            onDragOver={e => {
              e.preventDefault();
              e.currentTarget.classList.add('border-primary-500', 'bg-primary-50');
            }}
            onDragLeave={e => {
              e.currentTarget.classList.remove('border-primary-500', 'bg-primary-50');
            }}
            onDrop={handleDrop}
          >
            <input
              type="file"
              id="image-upload"
              accept="image/*"
              multiple
              className="absolute inset-0 w-full h-full opacity-0 cursor-pointer"
              onChange={handleFileSelect}
              disabled={isLoading}
            />
            <label htmlFor="image-upload" className="cursor-pointer">
              <svg
                className="mx-auto h-12 w-12 text-gray-400"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={1.5}
                  d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"
                />
              </svg>
              <p className="mt-2 text-gray-600">
                Arrastra imágenes aquí o haz clic para seleccionar
              </p>
              <p className="text-xs text-gray-400 mt-1">Máx 5MB por imagen · JPG, PNG, WebP</p>
            </label>
          </div>

          {/* Image previews + URL inputs */}
          <div className="space-y-2">
            {form.watch('images')?.map((url, index) => (
              <div key={index} className="flex gap-2 items-center">
                {url && (
                  <div className="relative w-20 h-20 flex-shrink-0">
                    <img
                      src={url}
                      alt={`Producto ${index + 1}`}
                      className="w-full h-full object-cover rounded border"
                    />
                    <button
                      type="button"
                      onClick={() => removeImage(index)}
                      className="absolute -top-2 -right-2 bg-red-500 text-white rounded-full w-6 h-6 flex items-center justify-center text-xs hover:bg-red-600"
                    >
                      ×
                    </button>
                  </div>
                )}
                <Input
                  {...form.register(`images.${index}`)}
                  placeholder={`https://ejemplo.com/imagen${index + 1}.jpg`}
                  error={form.formState.errors.images?.[index]?.message}
                  disabled={isLoading}
                  className="flex-1"
                />
                <Button
                  type="button"
                  variant="ghost"
                  size="sm"
                  onClick={() => removeImage(index)}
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
                  className="flex-1"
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
              + Añadir URL manual
            </Button>
          </div>

          {/* Upload progress */}
          {uploading.length > 0 && (
            <div className="text-sm text-gray-500">
              Subiendo {uploading.length} imagen{uploading.length > 1 ? 'es' : ''}...
            </div>
          )}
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
