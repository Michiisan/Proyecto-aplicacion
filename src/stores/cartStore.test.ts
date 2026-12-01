import { describe, it, expect, beforeEach, vi } from 'vitest';
import { useCartStore } from './cartStore';

describe('cartStore', () => {
  beforeEach(() => {
    useCartStore.setState({ items: [], isOpen: false });
    vi.clearAllMocks();
  });

  it('should add item to empty cart', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    const items = useCartStore.getState().items;
    expect(items).toHaveLength(1);
    expect(items[0].quantity).toBe(1);
    expect(items[0].product_id).toBe('1');
  });

  it('should increment quantity when adding same item', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    const items = useCartStore.getState().items;
    expect(items).toHaveLength(1);
    expect(items[0].quantity).toBe(2);
  });

  it('should remove item from cart', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    useCartStore.getState().removeItem('1');
    expect(useCartStore.getState().items).toHaveLength(0);
  });

  it('should update quantity', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    useCartStore.getState().updateQuantity('1', 5);
    expect(useCartStore.getState().items[0].quantity).toBe(5);
  });

  it('should remove item when quantity set to 0', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    useCartStore.getState().updateQuantity('1', 0);
    expect(useCartStore.getState().items).toHaveLength(0);
  });

  it('should calculate total price correctly', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    useCartStore
      .getState()
      .addItem({ product_id: '2', name: 'Producto 2', price_cents: 2000, image: null });
    useCartStore.getState().updateQuantity('1', 2);
    expect(useCartStore.getState().getTotalPrice()).toBe(4000);
  });

  it('should calculate item count correctly', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    useCartStore
      .getState()
      .addItem({ product_id: '2', name: 'Producto 2', price_cents: 2000, image: null });
    useCartStore.getState().updateQuantity('1', 3);
    expect(useCartStore.getState().getItemCount()).toBe(4);
  });

  it('should toggle cart open/close', () => {
    expect(useCartStore.getState().isOpen).toBe(false);
    useCartStore.getState().toggleCart();
    expect(useCartStore.getState().isOpen).toBe(true);
    useCartStore.getState().toggleCart();
    expect(useCartStore.getState().isOpen).toBe(false);
  });

  it('should clear cart', () => {
    useCartStore
      .getState()
      .addItem({ product_id: '1', name: 'Producto 1', price_cents: 1000, image: null });
    useCartStore.getState().clearCart();
    expect(useCartStore.getState().items).toHaveLength(0);
  });
});
