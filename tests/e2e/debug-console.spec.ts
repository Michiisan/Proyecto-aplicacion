import { test } from '@playwright/test';

test('debug with intercepts - check selectors', async ({ page }) => {
  const errors = [];
  page.on('console', msg => {
    if (msg.type() === 'error') {
      errors.push(msg.text());
    }
  });
  page.on('pageerror', error => {
    errors.push(error.message);
  });

  // Set up intercepts like in catalog.spec.ts
  await page.route('**/rest/v1/products*', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify([
        { id: 'prod-1', merchant_id: 'merchant-1', name: 'Laptop Gaming', description: 'Potente laptop', price_cents: 129999, stock: 10, category: 'Electrónica', images: ['https://example.com/laptop.jpg'], active: true, archived: false, created_at: '2024-01-15T10:00:00Z', updated_at: '2024-01-15T10:00:00Z' },
        { id: 'prod-2', merchant_id: 'merchant-1', name: 'Mouse Inalámbrico', description: 'Mouse ergonómico', price_cents: 2999, stock: 50, category: 'Electrónica', images: ['https://example.com/mouse.jpg'], active: true, archived: false, created_at: '2024-02-20T10:00:00Z', updated_at: '2024-02-20T10:00:00Z' },
        { id: 'prod-3', merchant_id: 'merchant-1', name: 'Camiseta Básica', description: 'Algodón 100%', price_cents: 1999, stock: 100, category: 'Ropa', images: ['https://example.com/tshirt.jpg'], active: true, archived: false, created_at: '2024-03-10T10:00:00Z', updated_at: '2024-03-10T10:00:00Z' },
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

  await page.route('**/auth/v1/**', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({ user: null }),
    });
  });

  await page.goto('/');
  await page.waitForLoadState('networkidle');
  await page.waitForTimeout(2000);

  console.log('Console errors:', errors);

  // Check for select elements
  const selects = await page.locator('select').all();
  console.log('Number of select elements:', selects.length);
  for (const select of selects) {
    const id = await select.getAttribute('id');
    const ariaLabel = await select.getAttribute('aria-label');
    console.log('Select - id:', id, 'aria-label:', ariaLabel);
  }

  // Check for input elements
  const inputs = await page.locator('input').all();
  console.log('Number of input elements:', inputs.length);
  for (const input of inputs) {
    const type = await input.getAttribute('type');
    const id = await input.getAttribute('id');
    const ariaLabel = await input.getAttribute('aria-label');
    const placeholder = await input.getAttribute('placeholder');
    console.log('Input - type:', type, 'id:', id, 'aria-label:', ariaLabel, 'placeholder:', placeholder);
  }

  // Check for labels
  const labels = await page.locator('label').all();
  console.log('Number of label elements:', labels.length);
  for (const label of labels) {
    const text = await label.textContent();
    const htmlFor = await label.getAttribute('for');
    console.log('Label - text:', text, 'for:', htmlFor);
  }
});