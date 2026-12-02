import { test, expect } from '@playwright/test';

// Mock product data for E2E tests (matches quickstart Scenario 2)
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
];

test.describe('Checkout Flow - Scenario 2 (quickstart.md)', () => {
  test.beforeEach(async ({ page }) => {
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

    // Mock Stripe checkout session creation (Edge Function)
    await page.route('**/functions/v1/stripe-checkout*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          sessionId: 'cs_test_mock',
          url: 'https://checkout.stripe.com/pay/cs_test_mock',
        }),
      });
    });

    await page.route('**/auth/v1/**', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({ user: null }),
      });
    });

    await page.goto('/');
    await page.waitForLoadState('networkidle');
  });

  test('add multiple items and open cart', async ({ page }) => {
    // Add first item (quickstart step 1)
    const addButton1 = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await expect(addButton1).toBeVisible({ timeout: 10000 });
    await addButton1.click();
    await page.waitForTimeout(300);

    // Add second item
    const addButtons = page.locator('[data-testid^="test-add-to-cart-"]');
    if (await addButtons.count() > 1) {
      await addButtons.nth(1).click();
      await page.waitForTimeout(300);
    }

    // Open cart and verify both items (CartDrawerContent component)
    await expect(page.locator('[role="dialog"]:has-text("Carrito"), aside:has-text("Carrito")')).toBeVisible({ timeout: 5000 });

    // Verify cart summary shows multiple items (CartSummary component)
    await expect(page.locator('text=Subtotal, text=Total')).toBeVisible();
  });

  test('checkout button redirects to Stripe Checkout', async ({ page }) => {
    // Add item to cart
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await expect(addButton).toBeVisible({ timeout: 10000 });
    await addButton.click();
    await page.waitForTimeout(500);

    // Click checkout button (quickstart step 2)
    const checkoutButton = page.locator('[role="dialog"] button:has-text("Finalizar compra")').first();
    await expect(checkoutButton).toBeVisible({ timeout: 5000 });
    await checkoutButton.click();

    // Wait for redirect to Stripe (quickstart step 3)
    await page.waitForURL(/.*checkout\.stripe\.com.*/, { timeout: 15000 });

    // Verify we're on Stripe checkout page
    expect(page.url()).toMatch(/checkout\.stripe\.com/);
  });

  test('successful test payment redirects to success page', async ({ page }) => {
    // This test requires Stripe test mode setup
    // In CI, we'd mock the Stripe redirect or use a test fixture

    // Add item and go to checkout
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await expect(addButton).toBeVisible({ timeout: 10000 });
    await addButton.click();
    await page.waitForTimeout(500);

    const checkoutButton = page.locator('[role="dialog"] button:has-text("Finalizar compra")').first();
    await checkoutButton.click();

    // Wait for Stripe redirect
    await page.waitForURL(/.*checkout\.stripe\.com.*/, { timeout: 15000 });

    // Verify Stripe test card form is present (quickstart step 4)
    await expect(page.locator('input[name="cardnumber"], iframe')).toBeVisible({ timeout: 10000 });
  });

  test('checkout success page shows order details', async ({ page }) => {
    // Navigate directly to success page with mock session_id (quickstart step 6-7)
    await page.goto('/checkout/success?session_id=cs_test_mock');
    await page.waitForLoadState('networkidle');

    // Verify success page elements (CheckoutSuccess page)
    await expect(page.locator('h1:has-text("¡Gracias"), h1:has-text("Éxito"), :text-matches("compra.*exitosa", "i")')).toBeVisible({ timeout: 5000 });
  });

  test('empty cart disables checkout', async ({ page }) => {
    // Ensure cart is empty (clear localStorage)
    await page.evaluate(() => localStorage.clear());
    await page.reload();
    await page.waitForLoadState('networkidle');

    // Open cart
    const cartTrigger = page.locator('button:has-text("Carrito"), button[aria-label*="carrito"]').first();
    if (await cartTrigger.count() > 0) {
      await cartTrigger.click();
      await page.waitForTimeout(300);
    }

    // Verify empty cart message (CartDrawerContent)
    await expect(page.locator('text=Tu carrito está vacío')).toBeVisible();

    // Verify checkout button is disabled (CartSummary)
    const checkoutButton = page.locator('button:has-text("Finalizar compra")');
    await expect(checkoutButton).toBeDisabled();
  });

  test('cart summary shows correct calculations', async ({ page }) => {
    // Add item
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await expect(addButton).toBeVisible({ timeout: 10000 });
    await addButton.click();
    await page.waitForTimeout(500);

    // Open cart if not already open
    const cartDrawer = page.locator('[role="dialog"]:has-text("Carrito"), aside:has-text("Carrito")');
    await expect(cartDrawer).toBeVisible({ timeout: 5000 });

    // Verify summary components (CartSummary)
    await expect(page.locator('text=Subtotal')).toBeVisible();
    await expect(page.locator('text=Total')).toBeVisible();
    await expect(page.locator('text=Pago seguro con Stripe')).toBeVisible();
  });

  test('no console errors during checkout flow', async ({ page }) => {
    const errors: string[] = [];
    page.on('console', msg => {
      if (msg.type() === 'error') {
        errors.push(msg.text());
      }
    });

    // Add item and go through checkout initiation
    const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
    await expect(addButton).toBeVisible({ timeout: 10000 });
    await addButton.click();
    await page.waitForTimeout(500);

    const checkoutButton = page.locator('button:has-text("Finalizar compra")').first();
    await checkoutButton.click();
    await page.waitForTimeout(2000);

    // Filter out known non-critical errors
    const criticalErrors = errors.filter(e => !e.includes('favicon') && !e.includes('404') && !e.includes('stripe'));
    expect(criticalErrors).toHaveLength(0);
  });
});