# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: checkout.spec.ts >> Checkout Flow - Scenario 2 (quickstart.md) >> no console errors during checkout flow
- Location: tests\e2e\checkout.spec.ts:320:3

# Error details

```
Error: expect(received).toHaveLength(expected)

Expected length: 0
Received length: 3
Received array:  ["The script has an unsupported MIME type ('text/html').", "SW registration failed: SecurityError: Failed to register a ServiceWorker for scope ('http://localhost:3000/') with script ('http://localhost:3000/sw.js'): The script has an unsupported MIME type ('text/html').", "SW registration failed: SecurityError: Failed to register a ServiceWorker for scope ('http://localhost:3000/') with script ('http://localhost:3000/sw.js'): The script has an unsupported MIME type ('text/html')."]
```

# Page snapshot

```yaml
- generic [ref=f1e2]:
  - generic [ref=f1e3]:
    - banner [ref=f1e4]:
      - navigation "Navegación principal" [ref=f1e5]:
        - generic [ref=f1e6]:
          - generic [ref=f1e7]:
            - link "Ir al inicio" [ref=f1e8] [cursor=pointer]:
              - /url: /
              - text: E-Analytics
            - link "Inicio" [ref=f1e10] [cursor=pointer]:
              - /url: /
          - generic [ref=f1e12]:
            - link [ref=f1e13] [cursor=pointer]:
              - /url: /login
              - button "Iniciar sesión" [ref=f1e14]
            - link [ref=f1e15] [cursor=pointer]:
              - /url: /register
              - button "Registrarse" [ref=f1e16]
    - main [ref=f1e17]:
      - generic [ref=f1e19]:
        - status "Cargando" [ref=f1e20]:
          - generic [ref=f1e21]: Cargando...
        - paragraph [ref=f1e22]: Verificando tu pago...
  - generic "Notificaciones":
    - alert [ref=f1e23]:
      - generic [ref=f1e27]:
        - paragraph [ref=f1e28]: Listo para uso offline
        - paragraph [ref=f1e29]: La app funciona sin conexión
      - button "Cerrar notificación" [ref=f1e30]
    - alert [ref=f1e33]:
      - generic [ref=f1e37]:
        - paragraph [ref=f1e38]: Listo para uso offline
        - paragraph [ref=f1e39]: La app funciona sin conexión
      - button "Cerrar notificación" [ref=f1e40]
  - button "Open Tanstack query devtools" [ref=f1e93] [cursor=pointer]
```

# Test source

```ts
  257 |   });
  258 | 
  259 |   test('checkout success page shows order details', async ({ page }) => {
  260 |     // Navigate directly to success page with mock session_id (quickstart step 6-7)
  261 |     await page.goto('/checkout/success?session_id=mock_cs_abc123');
  262 |     await page.waitForLoadState('networkidle');
  263 | 
  264 |     // Verify success page elements (CheckoutSuccess page) - may show error if mock session not found
  265 |     // Just check the page loads
  266 |     await expect(page.locator('main')).toBeVisible({ timeout: 5000 });
  267 |   });
  268 | 
  269 |   test('empty cart disables checkout', async ({ page }) => {
  270 |     // Add an item first to open cart (cart button only visible when authenticated, but adding item opens cart)
  271 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  272 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  273 |     await addButton.click({ force: true });
  274 |     await page.waitForTimeout(500);
  275 | 
  276 |     // Cart should be open now, verify it has the item
  277 |     await expect(page.locator('[role="dialog"]:has-text("Carrito")')).toBeVisible({ timeout: 5000 });
  278 | 
  279 |     // Remove the item to make cart empty - use aria-label since button has only SVG icon
  280 |     const removeButton = page.locator('[role="dialog"] button[aria-label^="Eliminar"]').first();
  281 |     if (await removeButton.count() > 0) {
  282 |       await removeButton.click();
  283 |       await page.waitForTimeout(300);
  284 |     }
  285 | 
  286 |     // Verify empty cart message (CartDrawerContent) - dialog shows "Carrito" as title
  287 |     // The h3 text "Tu carrito está vacío" is inside the dialog
  288 |     await expect(page.locator('[role="dialog"] h3:has-text("Tu carrito está vacío")')).toBeVisible({ timeout: 5000 });
  289 | 
  290 |     // Verify checkout button is disabled (CartSummary) - should not exist or be disabled when empty
  291 |     const checkoutButton = page.locator('[role="dialog"] button:has-text("Finalizar compra")');
  292 |     // In empty cart, the CartSummary is not rendered (CartDrawerContent returns early)
  293 |     // So the button should not be visible
  294 |     await expect(checkoutButton).not.toBeVisible();
  295 |   });
  296 | 
  297 |   test('cart summary shows correct calculations', async ({ page }) => {
  298 |     // Add item
  299 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  300 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  301 |     await addButton.click();
  302 |     await page.waitForTimeout(500);
  303 | 
  304 |     // Open cart if not already open
  305 |     const cartTrigger = page.locator('header button[aria-label^="Carrito"]').first();
  306 |     if (await cartTrigger.count() > 0) {
  307 |       await cartTrigger.click();
  308 |       await page.waitForTimeout(300);
  309 |     }
  310 | 
  311 |     const cartDrawer = page.locator('[role="dialog"]:has-text("Carrito"), aside:has-text("Carrito")');
  312 |     await expect(cartDrawer).toBeVisible({ timeout: 5000 });
  313 | 
  314 |     // Verify summary components (CartSummary)
  315 |     await expect(page.locator('[role="dialog"] >> text=Subtotal').first()).toBeVisible();
  316 |     await expect(page.locator('[role="dialog"] >> text=Total').first()).toBeVisible();
  317 |     await expect(page.locator('text=Pago seguro con Stripe')).toBeVisible();
  318 |   });
  319 | 
  320 |   test('no console errors during checkout flow', async ({ page }) => {
  321 |     const errors: string[] = [];
  322 |     page.on('console', msg => {
  323 |       if (msg.type() === 'error') {
  324 |         errors.push(msg.text());
  325 |       }
  326 |     });
  327 | 
  328 |     // Wait for product grid to load
  329 |     await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible({ timeout: 15000 });
  330 | 
  331 |     // Add item and go through checkout initiation
  332 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  333 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  334 |     await addButton.click();
  335 |     await page.waitForTimeout(500);
  336 | 
  337 |     // Open cart to see checkout button - use more specific selector for header cart button
  338 |     const cartTrigger = page.locator('header button[aria-label^="Carrito"]').first();
  339 |     if (await cartTrigger.count() > 0) {
  340 |       await cartTrigger.click();
  341 |       await page.waitForTimeout(300);
  342 |     }
  343 | 
  344 |     const checkoutButton = page.locator('[role="dialog"] button:has-text("Finalizar compra")').first();
  345 |     await checkoutButton.click();
  346 |     await page.waitForTimeout(2000);
  347 | 
  348 |     // Filter out known non-critical errors
  349 |     const criticalErrors = errors.filter(e =>
  350 |       !e.includes('favicon') &&
  351 |       !e.includes('404') &&
  352 |       !e.includes('stripe') &&
  353 |       !e.includes('ERR_NAME_NOT_RESOLVED') &&
  354 |       !e.includes('Could not resolve hostname') &&
  355 |       !e.includes('Failed to load resource')
  356 |     );
> 357 |     expect(criticalErrors).toHaveLength(0);
      |                            ^ Error: expect(received).toHaveLength(expected)
  358 |   });
  359 | });
```