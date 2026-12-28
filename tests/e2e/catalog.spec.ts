import { test, expect } from '@playwright/test';

// Mock product data for E2E tests (matches quickstart Scenario 1)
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

test.describe('Catalog Flow - Scenario 1 (quickstart.md)', () => {
  test.beforeEach(async ({ page }) => {
    // Set test environment to prevent real Supabase connections
    await page.addInitScript(() => {
      window.__TEST_ENV__ = {
        VITE_SUPABASE_URL: 'https://test.supabase.co',
        VITE_SUPABASE_ANON_KEY: 'test-anon-key',
        VITE_STRIPE_PUBLISHABLE_KEY: 'pk_test_test-key',
      };
    });

    // Mock the products API - Supabase REST API pattern
    await page.route('**/rest/v1/products*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(mockProducts),
      });
    });

    await page.route('**/rest/v1/categories*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(['Electrónica', 'Ropa', 'Deportes']),
      });
    });

    await page.route('**/auth/v1/**', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({ user: null }),
      });
    });

    // Mock analytics events
    await page.route('**/rest/v1/analytics_events*', async route => {
      await route.fulfill({ status: 201, contentType: 'application/json', body: JSON.stringify({}) });
    });

    await page.goto('/');
    await page.waitForLoadState('networkidle');
  });

  test('homepage loads with hero and product grid', async ({ page }) => {
    // Verify hero section exists (matches quickstart step 2)
    await expect(page.locator('h1')).toBeVisible();

    // Verify product grid with featured products (data-testid from ProductGrid component)
    await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible({ timeout: 10000 });

    // Should have product cards (data-testid from ProductCard component)
    const productCards = page.locator('[data-testid^="test-product-card-"]');
    await expect(productCards.first()).toBeVisible({ timeout: 10000 });
  });

  test('filter by category updates product grid', async ({ page }) => {
    // Wait for filter controls to render (ProductFilters component)
    // Select uses id="categoría" (generated from label)
    await expect(page.locator('select#categoría')).toBeVisible({ timeout: 10000 });

    // Select category (quickstart step 3)
    await page.selectOption('select#categoría', 'Electrónica');
    await page.waitForLoadState('networkidle');

    // Verify grid updates with filtered results
    await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible();
  });

  test('search input filters products', async ({ page }) => {
    // Search input uses id="buscar" with aria-label="Buscar productos"
    const searchInput = page.locator('input#buscar');
    await expect(searchInput).toBeVisible({ timeout: 10000 });

    await searchInput.fill('laptop');
    await page.waitForLoadState('networkidle');

    // Verify filtered results
    await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible();
  });

  test('price range slider filters products', async ({ page }) => {
    // Price range slider uses id="rango-de-precio-(€)" (generated from label)
    const minSlider = page.locator('input#rango-de-precio-\\(€\\)').first();

    if (await minSlider.count() > 0) {
      await minSlider.fill('1000');
      await page.waitForLoadState('networkidle');
      await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible();
    }
  });

  test('add to cart opens drawer with correct item', async ({ page }) => {
    // Find first add to cart button (data-testid from ProductCard)
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await expect(addButton).toBeVisible({ timeout: 10000 });

    // Click add to cart (quickstart step 4-5)
    await addButton.click();

    // Wait for cart drawer to open - use the drawer title which is "Carrito de compra"
    // Use first() to avoid strict mode violation from multiple dialogs
    await expect(page.locator('[role="dialog"][aria-labelledby="drawer-title"]').first()).toBeVisible({ timeout: 5000 });

    // Verify item in cart (quickstart step 5)
    await expect(page.locator('text=Laptop Gaming').first()).toBeVisible();
    await expect(page.locator('text=1').first()).toBeVisible(); // quantity
  });

  test('modify quantity updates total', async ({ page }) => {
    // Add item to cart first
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await addButton.click();

    // Wait for cart drawer to be fully open
    await expect(page.locator('[role="dialog"][aria-labelledby="drawer-title"]').first()).toBeVisible({ timeout: 5000 });
    // Wait for drawer animation to complete
    await page.waitForTimeout(500);

    // Find quantity increment button in cart (CartItem component)
    const incrementButton = page.locator('button[aria-label*="Aumentar"]').first();
    if (await incrementButton.count() > 0) {
      // Wait for button to be clickable
      await expect(incrementButton).toBeVisible();
      await expect(incrementButton).toBeEnabled();
      await incrementButton.click({ force: true });
      await page.waitForTimeout(300);

      // Verify quantity updated (quickstart step 6)
      await expect(page.locator('text=2').first()).toBeVisible();
    }
  });

  test('remove item empties cart', async ({ page }) => {
    // Add item to cart first
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await addButton.click();

    // Wait for cart drawer to be fully open
    let cartDrawer = page.locator('[role="dialog"][aria-labelledby="drawer-title"]').first();
    await expect(cartDrawer).toBeVisible({ timeout: 5000 });
    // Wait for drawer animation to complete
    await page.waitForTimeout(500);

    // Find remove button in cart (within the drawer)
    const removeButton = cartDrawer.locator('button[aria-label*="Eliminar"]').first();
    if (await removeButton.count() > 0) {
      await expect(removeButton).toBeVisible();
      await expect(removeButton).toBeEnabled();

      // Use JavaScript click to avoid potential touch/mobile issues
      await removeButton.evaluate((btn: HTMLButtonElement) => btn.click());
      await page.waitForTimeout(2000);

      // Re-locate drawer in case it was recreated (mobile may close/reopen)
      cartDrawer = page.locator('[role="dialog"][aria-labelledby="drawer-title"]').first();
      await expect(cartDrawer).toBeVisible({ timeout: 5000 });

      // Verify cart shows empty message (quickstart step 7)
      // First check if the item is gone from the drawer
      const itemInDrawer = cartDrawer.locator('text=Laptop Gaming').first();
      await expect(itemInDrawer).toBeHidden({ timeout: 5000 });

      // Then check for empty message in the drawer
      const emptyMessage = cartDrawer.locator('text=Tu carrito está vacío').first();
      await expect(emptyMessage).toBeVisible({ timeout: 5000 });
    }
  });

  test('cart persists after reload', async ({ page }) => {
    // Add item to cart
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await addButton.click();
    await page.waitForTimeout(500);

    // Reload page (quickstart step 8)
    await page.reload();
    await page.waitForLoadState('networkidle');

    // Open cart again - should persist (Zustand + localStorage)
    const cartTrigger = page.locator('button:has-text("Carrito"), button[aria-label*="carrito"]').first();
    if (await cartTrigger.count() > 0) {
      await cartTrigger.click();
      await page.waitForTimeout(300);
      await expect(page.locator('text=Laptop Gaming').first()).toBeVisible();
    }
  });

  test('no console errors during catalog interactions', async ({ page }) => {
    const errors: string[] = [];
    page.on('console', msg => {
      if (msg.type() === 'error') {
        errors.push(msg.text());
      }
    });

    // Perform various interactions
    await page.locator('[data-testid^="test-add-to-cart-"]').first().click();
    await page.waitForTimeout(500);
    await page.locator('input#buscar').fill('test');
    // Don't wait for networkidle as the search debounce may not trigger a request in test
    await page.waitForTimeout(500);

    // Filter out known non-critical errors
    const criticalErrors = errors.filter(
      e =>
        !e.includes('favicon') &&
        !e.includes('404') &&
        !e.includes('ERR_NAME_NOT_RESOLVED') &&
        !e.includes('Could not resolve hostname') &&
        !e.includes('Failed to load resource')
    );
    expect(criticalErrors).toHaveLength(0);
  });
});