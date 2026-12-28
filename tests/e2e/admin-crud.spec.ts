import { test, expect } from '@playwright/test';

// Factory function to create fresh mock products for each test
function createMockProducts() {
  return [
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
}

test.describe('Admin CRUD - US2 (merchant)', () => {
  test.beforeEach(async ({ page }) => {
    // Fresh mock products for each test to avoid test pollution
    const mockProducts = createMockProducts();
    // Capture all network requests
    page.on('request', request => {
      const url = request.url();
      if (url.includes('supabase') || url.includes('auth') || url.includes('rest/v1')) {
        console.log('REQUEST:', request.method(), url);
      }
    });

    page.on('requestfailed', request => {
      console.log('REQUEST FAILED:', request.method(), request.url(), request.failure()?.errorText);
    });

    // Capture console errors
    page.on('console', msg => {
      if (msg.type() === 'error') console.log('CONSOLE ERROR:', msg.text());
    });

    // Reset Supabase client so it picks up test env
    await page.addInitScript(() => {
      if (window.resetSupabaseClientForTests) {
        window.resetSupabaseClientForTests();
      }
    });

    // Set up test env before Supabase client is created
    await page.addInitScript(() => {
      window.__TEST_ENV__ = {
        VITE_SUPABASE_URL: 'https://test.supabase.co',
        VITE_SUPABASE_ANON_KEY: 'test-anon-key',
        VITE_STRIPE_PUBLISHABLE_KEY: 'pk_test_test-key',
      };
    });

    // Set up auth state in localStorage before page load
    await page.addInitScript(() => {
      console.log('Setting up localStorage auth state');
      // Zustand persist key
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

      // Supabase client's auth key (format: sb-<project-ref>-auth-token)
      // Project ref from VITE_SUPABASE_URL: https://test.supabase.co -> "test"
      // The Supabase client stores the session object DIRECTLY, not wrapped in currentSession
      const supabaseSession = {
        access_token: 'mock-token',
        token_type: 'bearer',
        expires_in: 3600,
        expires_at: Math.floor(Date.now() / 1000) + 3600,
        refresh_token: 'mock-refresh-token',
        user: {
          id: 'merchant-1',
          email: 'merchant@test.com',
          user_metadata: { role: 'merchant', business_name: 'Test Store' },
          app_metadata: {},
          aud: 'authenticated',
          created_at: new Date().toISOString(),
        },
      };
      // Use the correct key for the test project ref
      localStorage.setItem('sb-test-auth-token', JSON.stringify(supabaseSession));
      console.log('localStorage auth set up done');
    });

    // Mock Supabase auth API calls - intercept and return test session
    // This needs to be done BEFORE the app initializes
    await page.route('**/auth/v1/**', async route => {
      const url = route.request().url();
      console.log('Mocking auth request:', url);

      // Mock getSession
      if (url.includes('/auth/v1/session') || url.includes('/auth/v1/user')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({
            user: {
              id: 'merchant-1',
              email: 'merchant@test.com',
              user_metadata: { role: 'merchant', business_name: 'Test Store' },
              app_metadata: {},
              aud: 'authenticated',
              created_at: new Date().toISOString(),
            },
          }),
        });
        return;
      }

      // Mock token refresh
      if (url.includes('/auth/v1/token')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({
            access_token: 'mock-token',
            token_type: 'bearer',
            expires_in: 3600,
            refresh_token: 'mock-refresh-token',
            user: {
              id: 'merchant-1',
              email: 'merchant@test.com',
              user_metadata: { role: 'merchant', business_name: 'Test Store' },
              app_metadata: {},
              aud: 'authenticated',
              created_at: new Date().toISOString(),
            },
          }),
        });
        return;
      }

      // Fallback
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          user: {
            id: 'merchant-1',
            email: 'merchant@test.com',
            user_metadata: { role: 'merchant', business_name: 'Test Store' },
          },
        }),
      });
    });

    // Mock products API
    await page.route('**/rest/v1/products*', async route => {
      const url = new URL(route.request().url());
      const method = route.request().method();
      console.log('[MOCK PRODUCTS]', method, route.request().url());

      try {
        if (method === 'GET' || method === 'HEAD') {
          await route.fulfill({
            status: 200,
            contentType: 'application/json',
            body: method === 'GET' ? JSON.stringify(mockProducts) : '',
          });
        } else if (method === 'POST') {
          const postData = route.request().postDataJSON();
          console.log('[MOCK PRODUCTS] POST data:', postData);
          const newProduct = {
            ...postData,
            id: 'prod-' + Date.now(),
            merchant_id: 'merchant-1',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString(),
          };
          mockProducts.push(newProduct);
          await route.fulfill({
            status: 201,
            contentType: 'application/json',
            body: JSON.stringify(newProduct),
          });
        } else if (method === 'PATCH') {
        // Handle both path-based (products/prod-1) and query-based (products?id=eq.prod-1) URLs
        let productId = url.pathname.split('/').pop();
        if (productId === 'products' || productId === '') {
          // Extract from query params: ?id=eq.prod-1
          productId = url.searchParams.get('id')?.replace('eq.', '') || '';
        }
        const patchData = route.request().postDataJSON();
        const index = mockProducts.findIndex(p => p.id === productId);
        if (index !== -1) {
          mockProducts[index] = { ...mockProducts[index], ...patchData, updated_at: new Date().toISOString() };
          await route.fulfill({
            status: 200,
            contentType: 'application/json',
            body: JSON.stringify(mockProducts[index]),
          });
        } else {
          await route.fulfill({ status: 404 });
        }
      } else if (method === 'DELETE') {
        // Handle both path-based and query-based URLs
        let productId = url.pathname.split('/').pop();
        if (productId === 'products' || productId === '') {
          productId = url.searchParams.get('id')?.replace('eq.', '') || '';
        }
        const index = mockProducts.findIndex(p => p.id === productId);
        if (index !== -1) {
          mockProducts[index] = { ...mockProducts[index], archived: true };
          await route.fulfill({ status: 204 });
        } else {
          await route.fulfill({ status: 404 });
        }
      } else {
        await route.fulfill({ status: 404 });
      }
    } catch (error) {
      console.error('[MOCK PRODUCTS] Error:', error);
      await route.fulfill({ status: 500, body: 'Mock error' });
    }
    });

    // Mock categories
    await page.route('**/rest/v1/categories*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(['Electrónica', 'Ropa', 'Deportes']),
      });
    });

    // Mock analytics events to prevent failed requests
    await page.route('**/rest/v1/analytics_events*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({}),
      });
    });

    // Mock orders API (for admin orders page)
    await page.route('**/rest/v1/orders*', async route => {
      const method = route.request().method();
      if (method === 'GET' || method === 'HEAD') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: method === 'GET' ? JSON.stringify([]) : '',
        });
      } else {
        await route.fulfill({ status: 404 });
      }
    });

    // Mock admin analytics dashboard function
    await page.route('**/functions/v1/admin-analytics-dashboard*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          metrics: { totalRevenueCents: 0, orderCount: 0, averageOrderValueCents: 0, conversionRate: 0 },
          funnel: [],
          revenueTrend: [],
          recentOrders: [],
        }),
      });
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

    // Mock example.com images to prevent ERR_NAME_NOT_RESOLVED errors
    await page.route('**/example.com/**', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'image/svg+xml',
        body: '<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200"><rect fill="#e0e0e0" width="200" height="200"/></svg>',
      });
    });

    await page.goto('/admin/products');
    await page.waitForLoadState('networkidle');
    await page.waitForTimeout(1000);
  });

  test('should load admin products page with table', async ({ page }) => {
    // Check page title - use the specific h1 for Productos
    await expect(page.locator('h1:has-text("Productos")')).toBeVisible();

    // Check table is visible
    await expect(page.locator('[data-testid="test-product-grid"], table')).toBeVisible({ timeout: 10000 });

    // Check products appear
    await expect(page.locator('text=Laptop Gaming')).toBeVisible();
    await expect(page.locator('text=Mouse Inalámbrico')).toBeVisible();
  });

  test('should open create product dialog', async ({ page }) => {
    // Click create button
    const createButton = page.locator('button:has-text("Nuevo producto")').first();
    await expect(createButton).toBeVisible({ timeout: 10000 });
    await createButton.click();

    // Check dialog opens with title "Nuevo producto"
    await expect(page.locator('[role="dialog"]')).toBeVisible({ timeout: 5000 });
    await expect(page.locator('text=Nuevo producto').first()).toBeVisible();
  });

  test('should create new product', async ({ page }) => {
    // Open create dialog
    const createButton = page.locator('button:has-text("Nuevo producto")').first();
    await createButton.click();

    // Fill form
    await page.fill('input#name', 'Nuevo Producto Test');
    await page.fill('textarea#description', 'Descripción del producto test');
    await page.fill('input#price_cents', '4999');
    await page.fill('input#stock', '25');
    await page.selectOption('select#category', 'Electrónica');
    // Image input uses name attribute, not id
    await page.fill('input[name="images.0"]', 'https://example.com/test.jpg');

    // Submit
    await page.click('button[type="submit"]:has-text("Crear producto")');

    // Wait for dialog to close
    await expect(page.locator('[role="dialog"]')).not.toBeVisible({ timeout: 5000 });

    // Check new product appears in table
    await expect(page.locator('text=Nuevo Producto Test')).toBeVisible({ timeout: 5000 });
  });

  test('should edit existing product', async ({ page }) => {
    // Find edit button for first product
    const editButton = page.locator('button:has-text("Editar")').first();
    await expect(editButton).toBeVisible({ timeout: 10000 });
    await editButton.click();

    // Check dialog opens with product data
    await expect(page.locator('[role="dialog"]')).toBeVisible({ timeout: 5000 });
    await expect(page.locator('input#name')).toHaveValue('Laptop Gaming');

    // Modify name
    await page.fill('input#name', 'Laptop Gaming Pro');

    // Submit
    await page.click('button[type="submit"]:has-text("Actualizar producto")');

    // Wait for dialog to close
    await expect(page.locator('[role="dialog"]')).not.toBeVisible({ timeout: 5000 });

    // Check updated product appears
    await expect(page.locator('text=Laptop Gaming Pro')).toBeVisible({ timeout: 5000 });
  });

  test('should archive product', async ({ page }) => {
    // Find archive button for first product
    const archiveButton = page.locator('button:has-text("Archivar")').first();
    await expect(archiveButton).toBeVisible({ timeout: 10000 });

    // Click and wait for the PATCH request to complete
    await Promise.all([
      page.waitForResponse(response =>
        response.url().includes('/rest/v1/products') && response.request().method() === 'PATCH'
      ),
      archiveButton.click()
    ]);

    // Wait for the mutation to complete and toast to appear
    await expect(page.locator('text=Producto archivado').first()).toBeVisible({ timeout: 5000 });
  });

  test('should navigate between admin sections', async ({ page }) => {
    // Check sidebar navigation - use role='link' to be more specific
    await expect(page.locator('a:has-text("Productos")').first()).toBeVisible();
    await expect(page.locator('a:has-text("Órdenes")').first()).toBeVisible();
    await expect(page.locator('a:has-text("Dashboard")').first()).toBeVisible();

    // Click Órdenes
    await page.click('a:has-text("Órdenes")');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('h1:has-text("Órdenes")')).toBeVisible();

    // Click Dashboard
    await page.click('a:has-text("Dashboard")');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('h1:has-text("Dashboard")')).toBeVisible();

    // Back to Productos
    await page.click('a:has-text("Productos")');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('h1:has-text("Productos")')).toBeVisible();
  });
});