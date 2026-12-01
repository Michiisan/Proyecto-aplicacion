import { test, expect } from '@playwright/test';

// Mock product data for admin tests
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

test.describe('Admin CRUD - US2 (merchant)', () => {
  test.beforeEach(async ({ page }) => {
    // Set up auth state in localStorage before page load
    // Need to set BOTH Zustand's persist key AND Supabase client's auth key
    await page.addInitScript(() => {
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
      // This is what the Supabase JS client uses to persist session
      const supabaseAuthState = {
        currentSession: {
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
        },
      };
      // Try common Supabase localStorage key patterns
      localStorage.setItem('sb-auth-token', JSON.stringify(supabaseAuthState));
      localStorage.setItem('sb-localhost-auth-token', JSON.stringify(supabaseAuthState));
      // Also set the generic key that some versions use
      localStorage.setItem('supabase.auth.token', JSON.stringify(supabaseAuthState.currentSession));
    });

    // Mock auth API calls - more specific routes for Supabase
    await page.route('**/auth/v1/token*', async route => {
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
    });

    await page.route('**/auth/v1/user*', async route => {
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
    });

    await page.route('**/auth/v1/session*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          session: {
            access_token: 'mock-token',
            token_type: 'bearer',
            expires_in: 3600,
            user: {
              id: 'merchant-1',
              email: 'merchant@test.com',
              user_metadata: { role: 'merchant', business_name: 'Test Store' },
            },
          },
        }),
      });
    });

    // Mock getSession call - this is called by initializeAuth()
    await page.route('**/auth/v1/**', async route => {
      // Check if it's a GET to /auth/v1/session or similar
      const url = route.request().url();
      if (url.includes('/auth/v1/session') || url.includes('/auth/v1/user')) {
        // Already handled above
        return;
      }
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

      if (method === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(mockProducts),
        });
      } else if (method === 'POST') {
        const postData = route.request().postDataJSON();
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
        const productId = url.pathname.split('/').pop();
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
        const productId = url.pathname.split('/').pop();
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
    });

    // Mock categories
    await page.route('**/rest/v1/categories*', async route => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(['Electrónica', 'Ropa', 'Deportes']),
      });
    });

    await page.goto('/admin/products');
    await page.waitForLoadState('networkidle');
    await page.waitForTimeout(1000);
  });

  test('should load admin products page with table', async ({ page }) => {
    // Check page title
    await expect(page.locator('h1')).toContainText('Productos');

    // Check table is visible
    await expect(page.locator('[data-testid="test-product-grid"], table')).toBeVisible({ timeout: 10000 });

    // Check products appear
    await expect(page.locator('text=Laptop Gaming')).toBeVisible();
    await expect(page.locator('text=Mouse Inalámbrico')).toBeVisible();
  });

  test('should open create product dialog', async ({ page }) => {
    // Click create button
    const createButton = page.locator('button:has-text("Crear producto"), button:has-text("Nuevo producto"), button:has-text("Añadir producto")').first();
    await expect(createButton).toBeVisible({ timeout: 10000 });
    await createButton.click();

    // Check dialog opens
    await expect(page.locator('[role="dialog"]')).toBeVisible({ timeout: 5000 });
    await expect(page.locator('text=Crear producto, text=Nuevo producto').first()).toBeVisible();
  });

  test('should create new product', async ({ page }) => {
    // Open create dialog
    const createButton = page.locator('button:has-text("Crear producto"), button:has-text("Nuevo producto"), button:has-text("Añadir producto")').first();
    await createButton.click();

    // Fill form
    await page.fill('input#name', 'Nuevo Producto Test');
    await page.fill('textarea#description', 'Descripción del producto test');
    await page.fill('input#price_cents', '4999');
    await page.fill('input#stock', '25');
    await page.selectOption('select#category', 'Electrónica');
    await page.fill('input[id="images.0"]', 'https://example.com/test.jpg');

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
    await archiveButton.click();

    // Product should now show as archived
    await expect(page.locator('text=Archivado').first()).toBeVisible({ timeout: 5000 });
  });

  test('should navigate between admin sections', async ({ page }) => {
    // Check sidebar navigation
    await expect(page.locator('text=Productos')).toBeVisible();
    await expect(page.locator('text=Órdenes')).toBeVisible();
    await expect(page.locator('text=Dashboard')).toBeVisible();

    // Click Órdenes
    await page.click('a:has-text("Órdenes")');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('text=Órdenes')).toBeVisible();

    // Click Dashboard
    await page.click('a:has-text("Dashboard")');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('text=Dashboard')).toBeVisible();

    // Back to Productos
    await page.click('a:has-text("Productos")');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('text=Productos')).toBeVisible();
  });
});