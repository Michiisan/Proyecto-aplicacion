import { describe, it, expect, vi, beforeEach } from 'vitest';
import { screen, fireEvent } from '@testing-library/react';
import { customRender } from '@/test/utils';
import { ProductFilters } from '@/components/catalog/ProductFilters';
import { ProductGrid } from '@/components/catalog/ProductGrid';
import { ProductCard } from '@/components/catalog/ProductCard';
import { useCartStore } from '@/stores/cartStore';

// Mock useCartStore
vi.mock('@/stores/cartStore', () => ({
  useCartStore: vi.fn(),
}));

const mockProducts = [
  {
    id: 'prod-1',
    merchant_id: 'merchant-1',
    name: 'Laptop Gaming',
    description: 'Potente laptop para gaming',
    price_cents: 129999,
    stock: 10,
    category: 'Electrónica',
    images: ['https://example.com/laptop.jpg'],
    active: true,
    archived: false,
    created_at: '2024-01-15T10:00:00Z',
    updated_at: '2024-01-15T10:00:00Z',
  },
  {
    id: 'prod-2',
    merchant_id: 'merchant-1',
    name: 'Mouse Inalámbrico',
    description: 'Mouse ergonómico',
    price_cents: 2999,
    stock: 50,
    category: 'Electrónica',
    images: ['https://example.com/mouse.jpg'],
    active: true,
    archived: false,
    created_at: '2024-02-20T10:00:00Z',
    updated_at: '2024-02-20T10:00:00Z',
  },
  {
    id: 'prod-3',
    merchant_id: 'merchant-1',
    name: 'Camiseta Básica',
    description: 'Algodón 100%',
    price_cents: 1999,
    stock: 100,
    category: 'Ropa',
    images: ['https://example.com/tshirt.jpg'],
    active: true,
    archived: false,
    created_at: '2024-03-10T10:00:00Z',
    updated_at: '2024-03-10T10:00:00Z',
  },
];

describe('Catalog Components Integration', () => {
  const mockUseCartStore = vi.mocked(useCartStore);

  const mockCartActions = {
    items: [],
    isOpen: false,
    addItem: vi.fn(),
    removeItem: vi.fn(),
    updateQuantity: vi.fn(),
    clearCart: vi.fn(),
    toggleCart: vi.fn(),
    openCart: vi.fn(),
    closeCart: vi.fn(),
    getTotalPrice: vi.fn().mockReturnValue(0),
    getItemCount: vi.fn().mockReturnValue(0),
    createCheckoutSession: vi.fn(),
    redirectToCheckout: vi.fn(),
  };

  beforeEach(() => {
    vi.clearAllMocks();
    mockUseCartStore.mockReturnValue(mockCartActions);
  });

  describe('ProductFilters', () => {
    it('renders filter controls', () => {
      customRender(
        <ProductFilters
          categories={['Electrónica', 'Ropa', 'Deportes']}
          initialFilters={{}}
        />
      );

      expect(screen.getByText('Filtros')).toBeInTheDocument();
      expect(screen.getByLabelText('Buscar')).toBeInTheDocument();
      expect(screen.getByLabelText('Categoría')).toBeInTheDocument();
      expect(screen.getByLabelText('Rango de precio (USD)')).toBeInTheDocument();
      expect(screen.getByLabelText('Ordenar por')).toBeInTheDocument();
    });

    it('shows categories in select', () => {
      customRender(
        <ProductFilters
          categories={['Electrónica', 'Ropa', 'Deportes']}
          initialFilters={{}}
        />
      );

      const categorySelect = screen.getByLabelText('Categoría');
      expect(categorySelect).toHaveTextContent('Electrónica');
      expect(categorySelect).toHaveTextContent('Ropa');
      expect(categorySelect).toHaveTextContent('Deportes');
    });

    it('shows clear filters button when filters active', () => {
      customRender(
        <ProductFilters
          categories={['Electrónica']}
          initialFilters={{ search: 'laptop' }}
        />
      );

      expect(screen.getByText('Limpiar filtros')).toBeInTheDocument();
    });

    it('hides clear filters button when no filters active', () => {
      customRender(
        <ProductFilters
          categories={['Electrónica']}
          initialFilters={{}}
        />
      );

      expect(screen.queryByText('Limpiar filtros')).not.toBeInTheDocument();
    });
  });

  describe('ProductGrid', () => {
    it('renders product grid with products', () => {
      customRender(<ProductGrid products={mockProducts} />);

      expect(screen.getByTestId('test-product-grid')).toBeInTheDocument();
      expect(screen.getByText('Laptop Gaming')).toBeInTheDocument();
      expect(screen.getByText('Mouse Inalámbrico')).toBeInTheDocument();
      expect(screen.getByText('Camiseta Básica')).toBeInTheDocument();
    });

    it('shows loading skeleton when isLoading', () => {
      customRender(<ProductGrid products={[]} isLoading={true} />);

      expect(screen.getByRole('status', { name: 'Cargando productos' })).toBeInTheDocument();
    });

    it('shows empty message when no products', () => {
      customRender(<ProductGrid products={[]} emptyMessage='Sin productos' />);

      expect(screen.getByText('Sin productos')).toBeInTheDocument();
    });
  });

  describe('ProductCard', () => {
    it('renders product card with correct data', () => {
      const product = mockProducts[0];
      customRender(<ProductCard product={product} />);

      expect(screen.getByTestId('test-product-card-prod-1')).toBeInTheDocument();
      expect(screen.getByText('Laptop Gaming')).toBeInTheDocument();
      expect(screen.getByText(/1299,99/)).toBeInTheDocument(); // Formatted price (European with €)
      expect(screen.getByText('Electrónica')).toBeInTheDocument();
    });

    it('shows add to cart button', () => {
      const product = mockProducts[0];
      customRender(<ProductCard product={product} />);

      const addButton = screen.getByTestId('test-add-to-cart-prod-1');
      expect(addButton).toBeInTheDocument();
      expect(addButton).toHaveTextContent('Añadir');
    });

    it('shows out of stock when stock is 0', () => {
      const product = { ...mockProducts[0], stock: 0 };
      customRender(<ProductCard product={product} />);

      const addButton = screen.getByTestId('test-add-to-cart-prod-1');
      expect(addButton).toHaveTextContent('Agotado');
      expect(addButton).toBeDisabled();
    });

    it('calls addItem and openCart when clicking add to cart', () => {
      const product = mockProducts[0];
      customRender(<ProductCard product={product} />);

      const addButton = screen.getByTestId('test-add-to-cart-prod-1');
      fireEvent.click(addButton);

      expect(mockCartActions.addItem).toHaveBeenCalledWith({
        product_id: 'prod-1',
        name: 'Laptop Gaming',
        price_cents: 129999,
        image: 'https://example.com/laptop.jpg',
        merchant_id: 'merchant-1',
      });
      expect(mockCartActions.openCart).toHaveBeenCalled();
    });
  });
});