import { test } from '@playwright/test';

test('debug admin page - check network', async ({ page }) => {
  // Log all network requests
  page.on('request', request => {
    console.log('REQUEST:', request.method(), request.url());
  });
  page.on('response', response => {
    console.log('RESPONSE:', response.status(), response.url());
  });

  // Set up auth state in localStorage before page load
  await page.addInitScript(() => {
    const authState = {
      state: {
        user: { id: 'merchant-1', email: 'merchant@test.com' },
        session: { access_token: 'mock-token', user: { id: 'merchant-1', email: 'merchant@test.com' } },
        profile: { id: 'merchant-1', email: 'merchant@test.com', role: 'merchant', business_name: 'Test Store', created_at: new Date().toISOString() },
        loading: false,
        error: null,
      },
      version: 0,
    };
    localStorage.setItem('auth-storage', JSON.stringify(authState));
  });

  // Mock Supabase auth API - more specific URL matching
  await page.route('**/auth/v1/token*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({
        access_token: 'mock-token',
        user: { id: 'merchant-1', email: 'merchant@test.com' }
      }),
    });
  });

  await page.route('**/auth/v1/user*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({
        user: {
          id: 'merchant-1',
          email: 'merchant@test.com',
          user_metadata: { role: 'merchant', business_name: 'Test Store' }
        }
      }),
    });
  });

  // Mock products API
  await page.route('**/rest/v1/products*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify([
        { id: 'prod-1', merchant_id: 'merchant-1', name: 'Laptop Gaming', description: 'Potente laptop', price_cents: 129999, stock: 10, category: 'Electrónica', images: ['https://example.com/laptop.jpg'], active: true, archived: false, created_at: '2024-01-15T10:00:00Z', updated_at: '2024-01-15T10:00:00Z' },
        { id: 'prod-2', merchant_id: 'merchant-1', name: 'Mouse Inalámbrico', description: 'Mouse ergonómico', price_cents: 2999, stock: 50, category: 'Electrónica', images: ['https://example.com/mouse.jpg'], active: true, archived: false, created_at: '2024-02-20T10:00:00Z', updated_at: '2024-02-20T10:00:00Z' },
      ]),
    });
  });

  await page.route('**/rest/v1/categories*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify(['Electrónica', 'Ropa', 'Deportes']),
    });
  });

  await page.goto('/admin/products');
  await page.waitForLoadState('networkidle');
  await page.waitForTimeout(3000);

  console.log('Final URL:', page.url());
  console.log('Body HTML:', await page.locator('body').innerHTML());
});