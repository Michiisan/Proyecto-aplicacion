import { test } from '@playwright/test';

test('debug auth state - check localStorage and Zustand', async ({ page }) => {
  // Log all console messages
  page.on('console', msg => {
    console.log('CONSOLE:', msg.type(), msg.text());
  });
  page.on('pageerror', error => {
    console.log('PAGE ERROR:', error.message);
  });

  // Mock Supabase auth API - catch ALL auth calls
  await page.route('**/auth/**', async route => {
    console.log('MOCKING AUTH REQUEST:', route.request().method(), route.request().url());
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
            app_metadata: {},
            aud: 'authenticated',
            created_at: new Date().toISOString(),
          },
        },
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

  // Set up auth state in localStorage before page load
  await page.addInitScript(() => {
    console.log('addInitScript running - setting localStorage');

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
    console.log('Set auth-storage:', localStorage.getItem('auth-storage'));

    // Supabase client's auth key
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
    localStorage.setItem('sb-auth-token', JSON.stringify(supabaseAuthState));
    localStorage.setItem('sb-localhost-auth-token', JSON.stringify(supabaseAuthState));
    localStorage.setItem('supabase.auth.token', JSON.stringify(supabaseAuthState.currentSession));

    // Also set a flag to check if script ran
    localStorage.setItem('debug-init-script-ran', 'true');
  });

  // Go directly to admin products page
  await page.goto('/admin/products', { timeout: 60000 });
  await page.waitForLoadState('networkidle');
  await page.waitForTimeout(3000);

  console.log('=== AFTER NAVIGATION TO ADMIN ===');
  console.log('Final URL:', page.url());

  const authStorageAfter = await page.evaluate(() => localStorage.getItem('auth-storage'));
  console.log('auth-storage after:', authStorageAfter);

  const sbAuthToken = await page.evaluate(() => localStorage.getItem('sb-auth-token'));
  console.log('sb-auth-token after:', sbAuthToken);

  console.log('Body HTML (first 3000 chars):', (await page.locator('body').innerHTML()).substring(0, 3000));
});