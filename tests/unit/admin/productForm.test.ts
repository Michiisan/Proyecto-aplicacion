import { describe, it, expect } from 'vitest';
import { productFormSchema, type ProductFormData } from '@/utils/validation';

describe('Product Form Validation (Zod Schema)', () => {
  const validProduct: ProductFormData = {
    name: 'Producto de prueba',
    description: 'Descripción del producto',
    price_cents: 2999,
    stock: 10,
    category: 'Electrónica',
    images: ['https://example.com/image.jpg'],
    active: true,
  };

  describe('name', () => {
    it('should accept valid name', () => {
      const result = productFormSchema.safeParse(validProduct);
      expect(result.success).toBe(true);
    });

    it('should reject empty name', () => {
      const result = productFormSchema.safeParse({ ...validProduct, name: '' });
      expect(result.success).toBe(false);
      if (!result.success) {
        expect(result.error.issues[0].path).toContain('name');
        expect(result.error.issues[0].message).toMatch(/requerido|required/i);
      }
    });

    it('should reject name longer than 100 characters', () => {
      const longName = 'a'.repeat(101);
      const result = productFormSchema.safeParse({ ...validProduct, name: longName });
      expect(result.success).toBe(false);
      if (!result.success) {
        expect(result.error.issues[0].path).toContain('name');
      }
    });

    it('should accept name exactly 100 characters', () => {
      const maxName = 'a'.repeat(100);
      const result = productFormSchema.safeParse({ ...validProduct, name: maxName });
      expect(result.success).toBe(true);
    });
  });

  describe('price_cents', () => {
    it('should accept valid positive price', () => {
      const result = productFormSchema.safeParse({ ...validProduct, price_cents: 100 });
      expect(result.success).toBe(true);
    });

    it('should reject negative price', () => {
      const result = productFormSchema.safeParse({ ...validProduct, price_cents: -1 });
      expect(result.success).toBe(false);
      if (!result.success) {
        expect(result.error.issues[0].path).toContain('price_cents');
      }
    });

    it('should reject zero price', () => {
      const result = productFormSchema.safeParse({ ...validProduct, price_cents: 0 });
      expect(result.success).toBe(false);
      if (!result.success) {
        expect(result.error.issues[0].path).toContain('price_cents');
      }
    });

    it('should accept integer prices only', () => {
      const result = productFormSchema.safeParse({ ...validProduct, price_cents: 2999.5 });
      expect(result.success).toBe(false);
    });
  });

  describe('stock', () => {
    it('should accept valid stock >= 0', () => {
      const result = productFormSchema.safeParse({ ...validProduct, stock: 0 });
      expect(result.success).toBe(true);
    });

    it('should reject negative stock', () => {
      const result = productFormSchema.safeParse({ ...validProduct, stock: -1 });
      expect(result.success).toBe(false);
      if (!result.success) {
        expect(result.error.issues[0].path).toContain('stock');
      }
    });

    it('should accept integer stock only', () => {
      const result = productFormSchema.safeParse({ ...validProduct, stock: 10.5 });
      expect(result.success).toBe(false);
    });
  });

  describe('category', () => {
    it('should accept valid category', () => {
      const result = productFormSchema.safeParse({ ...validProduct, category: 'Ropa' });
      expect(result.success).toBe(true);
    });

    it('should accept empty category (optional)', () => {
      const result = productFormSchema.safeParse({ ...validProduct, category: '' });
      expect(result.success).toBe(true);
    });

    it('should accept undefined category (optional)', () => {
      const { category, ...rest } = validProduct;
      void category;
      const result = productFormSchema.safeParse(rest);
      expect(result.success).toBe(true);
    });
  });

  describe('description', () => {
    it('should accept valid description', () => {
      const result = productFormSchema.safeParse({ ...validProduct, description: 'Desc' });
      expect(result.success).toBe(true);
    });

    it('should accept empty description (optional)', () => {
      const result = productFormSchema.safeParse({ ...validProduct, description: '' });
      expect(result.success).toBe(true);
    });
  });

  describe('images', () => {
    it('should accept valid image URLs', () => {
      const result = productFormSchema.safeParse({
        ...validProduct,
        images: ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
      });
      expect(result.success).toBe(true);
    });

    it('should accept empty images array', () => {
      const result = productFormSchema.safeParse({ ...validProduct, images: [] });
      expect(result.success).toBe(true);
    });

    it('should reject invalid URL in images', () => {
      const result = productFormSchema.safeParse({
        ...validProduct,
        images: ['not-a-url'],
      });
      expect(result.success).toBe(false);
    });
  });

  describe('active', () => {
    it('should accept true', () => {
      const result = productFormSchema.safeParse({ ...validProduct, active: true });
      expect(result.success).toBe(true);
    });

    it('should accept false', () => {
      const result = productFormSchema.safeParse({ ...validProduct, active: false });
      expect(result.success).toBe(true);
    });

    it('should default to true when not provided', () => {
      const { active, ...rest } = validProduct;
      void active;
      const result = productFormSchema.safeParse(rest);
      expect(result.success).toBe(true);
      if (result.success) {
        expect(result.data.active).toBe(true);
      }
    });
  });
});