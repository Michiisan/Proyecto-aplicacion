import { test, expect } from '@playwright/test';

test('complete checkout flow with auth', async ({ page }) => {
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

  // Go to homepage
  await page.goto('http://localhost:3000');
  await page.waitForLoadState('networkidle');
  
  // Try to log in first - check if there's a login button
  const loginButton = page.locator('button:has-text("Iniciar sesión"), a:has-text("Iniciar sesión"), button:has-text("Login"), a:has-text("Login")').first();
  if (await loginButton.count() > 0) {
    await loginButton.click({ force: true });
    await page.waitForTimeout(1000);
    
    // Fill login form
    const emailInput = page.locator('input[type="email"]').first();
    const passwordInput = page.locator('input[type="password"]').first();
    const submitButton = page.locator('button[type="submit"]:has-text("Iniciar"), button[type="submit"]:has-text("Login")').first();
    
    if (await emailInput.count() > 0) {
      await emailInput.fill('customer@test.com');
      await passwordInput.fill('password123');
      await submitButton.click({ force: true });
      await page.waitForTimeout(3000);
      console.log('Logged in');
    }
  }
  
  // Wait for products to load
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
