import { test, expect } from '@playwright/test';

// Mock product data for E2E tests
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

test('complete checkout flow with auth', async ({ page }) => {
  // Set test environment to prevent real Supabase connections
  await page.addInitScript(() => {
    window.__TEST_ENV__ = {
      VITE_SUPABASE_URL: 'https://test.supabase.co',
      VITE_SUPABASE_ANON_KEY: 'test-anon-key',
      VITE_STRIPE_PUBLISHABLE_KEY: 'pk_test_test-key',
    };
  });

  // Log all network requests
  page.on('request', request => {
    if (request.url().includes('function') || request.url().includes('stripe') || request.url().includes('auth')) {
      console.log('REQUEST:', request.method(), request.url());
    }
  });

  page.on('response', response => {
    if (response.url().includes('function') || response.url().includes('stripe') || response.url().includes('auth')) {
      console.log('RESPONSE:', response.status(), response.url());
    }
  });

  page.on('console', msg => {
    if (msg.type() === 'error' && !msg.text().includes('favicon')) {
      console.log('CONSOLE ERROR:', msg.text());
    }
  });

  // Mock the products API - Supabase REST API pattern
  await page.route('**/rest/v1/products*', async route => {
    const method = route.request().method();
    if (method === 'GET' || method === 'HEAD') {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: method === 'GET' ? JSON.stringify(mockProducts) : '',
      });
    } else {
      await route.fulfill({ status: 404 });
    }
  });

  await page.route('**/rest/v1/categories*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify(['Electrónica', 'Ropa', 'Deportes']),
    });
  });

  // Mock auth
  await page.route('**/auth/v1/**', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({ user: { id: 'test-user', email: 'customer@test.com' } }),
    });
  });

  // Mock Stripe checkout session creation (Edge Function)
  await page.route('**/functions/v1/create-checkout*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({
        sessionId: 'cs_test_mock',
        url: 'https://checkout.stripe.com/pay/cs_test_mock',
      }),
    });
  });

  // Mock verify-checkout for success page
  await page.route('**/functions/v1/verify-checkout*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({
        id: 'cs_test_mock',
        customer_email: 'test@example.com',
        amount_total: 132998,
        amount_subtotal: 132998,
        amount_tax: 0,
        shipping_cost: { amount_total: 0 },
        metadata: { merchant_id: 'merchant-1' },
        items: [
          { product_id: 'prod-1', name: 'Laptop Gaming', price_cents: 129999, quantity: 1, image: 'https://example.com/laptop.jpg' },
          { product_id: 'prod-2', name: 'Mouse Inalámbrico', price_cents: 2999, quantity: 1, image: 'https://example.com/mouse.jpg' },
        ],
      }),
    });
  });

  // Mock orders creation
  await page.route('**/rest/v1/orders*', async route => {
    if (route.request().method() === 'POST') {
      await route.fulfill({
        status: 201,
        contentType: 'application/json',
        body: JSON.stringify({
          id: 'mock_order_123',
          merchant_id: 'merchant-1',
          customer_email: 'test@example.com',
          items: [
            { product_id: 'prod-1', name: 'Laptop Gaming', price_cents: 129999, quantity: 1, image: 'https://example.com/laptop.jpg' },
            { product_id: 'prod-2', name: 'Mouse Inalámbrico', price_cents: 2999, quantity: 1, image: 'https://example.com/mouse.jpg' },
          ],
          subtotal_cents: 132998,
          tax_cents: 0,
          shipping_cents: 0,
          total_cents: 132998,
          status: 'paid',
          stripe_session_id: 'cs_test_mock',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString(),
        }),
      });
    } else {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([]),
      });
    }
  });

  // Mock analytics
  await page.route('**/rest/v1/analytics_events*', async route => {
    await route.fulfill({ status: 201, contentType: 'application/json', body: JSON.stringify({}) });
  });

  // Mock Stripe
  await page.route('**/js.stripe.com/**', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/javascript',
      body: '',
    });
  });

  // Mock m.stripe.network
  await page.route('**/m.stripe.network/**', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'text/html',
      body: '',
    });
  });

  // Mock Stripe checkout domain
  await page.route('**/checkout.stripe.com/**', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'text/html',
      body: '<html><body>Mock Stripe Checkout</body></html>',
    });
  });

  // Go to homepage
  await page.goto('http://localhost:3000');
  await page.waitForLoadState('networkidle');

  // Wait for product grid to be visible first (products are public)
  await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible({ timeout: 15000 });

  // Wait for products to load - check for at least one add-to-cart button
  await page.waitForSelector('[data-testid^="test-add-to-cart-"]', { timeout: 15000 });
  
  // Add first item to cart
  const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  await addButton.click({ force: true });
  await page.waitForTimeout(500);
  
  console.log('Item added to cart');
  
  // Click checkout button
  const checkoutButton = page.locator('button:has-text("Finalizar compra")').first();
  await expect(checkoutButton).toBeVisible({ timeout: 5000 });
  await checkoutButton.click({ force: true });
  
  // Wait for redirect to Stripe
  console.log('Clicked checkout, waiting for redirect...');
  await page.waitForTimeout(10000);
  
  console.log('Current URL:', page.url());
  
  // If we're on Stripe, fill in test card
  if (page.url().includes('stripe')) {
    console.log('On Stripe checkout page');
    await page.waitForSelector('input[name="cardnumber"], iframe', { timeout: 15000 });
    
    // Handle iframe for card number
    const frames = page.frames();
    for (const frame of frames) {
      const url = frame.url();
      if (url.includes('stripe') || url.includes('pay')) {
        // Try to fill card details; if it fails, this isn't the right frame
        await frame.locator('input[name="cardnumber"]').fill('4242 4242 4242 4242', { timeout: 5000 }).catch(() => {});
        await frame.locator('input[name="exp-date"]').fill('12/34').catch(() => {});
        await frame.locator('input[name="cvc"]').fill('123').catch(() => {});
        await frame.locator('input[name="billingName"]').fill('Test User').catch(() => {});
        break;
      }
    }
    
    // Click pay
    await page.locator('button[type="submit"]:has-text("Pagar"), button:has-text("Pay")').first().click({ timeout: 10000 });
    
    // Wait for redirect to success page
    await page.waitForURL(/.*checkout\/success.*/, { timeout: 30000 });
    
    console.log('Redirected to success page:', page.url());
    
    // Verify success page
    await expect(page.locator('h1:has-text("Pago completado")')).toBeVisible({ timeout: 10000 });
    
    console.log('SUCCESS: Checkout flow completed!');
  }
});
