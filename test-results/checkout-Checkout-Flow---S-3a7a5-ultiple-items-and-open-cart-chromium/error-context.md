# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: checkout.spec.ts >> Checkout Flow - Scenario 2 (quickstart.md) >> add multiple items and open cart
- Location: tests\e2e\checkout.spec.ts:78:3

# Error details

```
TimeoutError: locator.click: Timeout 10000ms exceeded.
Call log:
  - waiting for locator('[data-testid^="test-add-to-cart-"]').nth(1)
    - locator resolved to <button data-testid="test-add-to-cart-prod-2" aria-label="Añadir Mouse Inalámbrico al carrito" class="inline-flex items-center justify-center font-medium rounded-md transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-allowed bg-[var(--color-primary)] text-white hover:bg-[var(--color-primary-hover)] focus:ring-[var(--color-primary)] px-3 py-1.5 text-sm gap-1.5 ">Añadir</button>
  - attempting click action
    - waiting for element to be visible, enabled and stable
    - element is visible, enabled and stable
    - scrolling into view if needed
    - done scrolling
    - <div class="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">…</div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
  - retrying click action
    - waiting for element to be visible, enabled and stable
    - element is visible, enabled and stable
    - scrolling into view if needed
    - done scrolling
    - <div aria-hidden="true" class="fixed inset-0 bg-black/30 transition-opacity"></div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
  - retrying click action
    - waiting 20ms
    2 × waiting for element to be visible, enabled and stable
      - element is visible, enabled and stable
      - scrolling into view if needed
      - done scrolling
      - <div class="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">…</div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
    - retrying click action
      - waiting 100ms
    4 × waiting for element to be visible, enabled and stable
      - element is visible, enabled and stable
      - scrolling into view if needed
      - done scrolling
      - <div class="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">…</div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
    - retrying click action
      - waiting 500ms
      - waiting for element to be visible, enabled and stable
      - element is visible, enabled and stable
      - scrolling into view if needed
      - done scrolling
      - <div aria-hidden="true" class="fixed inset-0 bg-black/30 transition-opacity"></div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
    - retrying click action
      - waiting 500ms
      - waiting for element to be visible, enabled and stable
      - element is visible, enabled and stable
      - scrolling into view if needed
      - done scrolling
      - <div class="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">…</div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
    - retrying click action
      - waiting 500ms
      - waiting for element to be visible, enabled and stable
      - element is visible, enabled and stable
      - scrolling into view if needed
      - done scrolling
      - <div class="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">…</div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
    - retrying click action
      - waiting 500ms
    - waiting for element to be visible, enabled and stable
    - element is visible, enabled and stable
    - scrolling into view if needed
    - done scrolling
    - <div class="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">…</div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
  - retrying click action
    - waiting 500ms
    - waiting for element to be visible, enabled and stable
    - element is visible, enabled and stable
    - scrolling into view if needed
    - done scrolling
    - <div aria-hidden="true" class="fixed inset-0 bg-black/30 transition-opacity"></div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
  - retrying click action
    - waiting 500ms

```

# Page snapshot

```yaml
- generic [ref=e1]:
  - generic [ref=e2]:
    - generic [ref=e3]:
      - banner [ref=e4]:
        - generic [ref=e6]:
          - link "E-commerce Analytics" [ref=e7] [cursor=pointer]:
            - /url: /
          - navigation [ref=e8]:
            - link "Catálogo" [ref=e9] [cursor=pointer]:
              - /url: /
            - link "Carrito 1" [ref=e10] [cursor=pointer]:
              - /url: /cart
              - text: Carrito
              - generic [ref=e11]: "1"
            - link "Login" [ref=e12] [cursor=pointer]:
              - /url: /login
      - main [ref=e13]:
        - generic [ref=e14]:
          - navigation "Navegación principal" [ref=e16]:
            - generic [ref=e17]:
              - generic [ref=e18]:
                - link "Ir al inicio" [ref=e19] [cursor=pointer]:
                  - /url: /
                  - text: E-Analytics
                - link "Inicio" [ref=e21] [cursor=pointer]:
                  - /url: /
              - generic [ref=e23]:
                - link [ref=e24] [cursor=pointer]:
                  - /url: /login
                  - button "Iniciar sesión" [ref=e25]
                - link [ref=e26] [cursor=pointer]:
                  - /url: /register
                  - button "Registrarse" [ref=e27]
          - main [ref=e28]:
            - generic [ref=e29]:
              - heading "Catálogo de Productos" [level=1] [ref=e30]
              - paragraph [ref=e31]: Explora nuestra selección de productos. Usa los filtros para encontrar exactamente lo que buscas.
            - generic [ref=e32]:
              - heading "Filtros" [level=2] [ref=e34]
              - generic [ref=e35]:
                - generic [ref=e37]:
                  - generic [ref=e38]: Buscar
                  - textbox "Buscar productos" [ref=e39]:
                    - /placeholder: Nombre del producto...
                - generic [ref=e41]:
                  - generic [ref=e42]: Categoría
                  - combobox "Categoría" [ref=e43]:
                    - option "Todas las categorías" [disabled] [selected]
                    - option "Todas"
                    - option "Electrónica"
                - generic [ref=e45]:
                  - generic [ref=e46]:
                    - generic [ref=e47]: Rango de precio (€)
                    - generic [ref=e48]: 0 - 100000
                  - slider "Rango de precio (€)" [ref=e49] [cursor=pointer]: "50000"
                  - generic [ref=e50]:
                    - generic [ref=e51]: "0"
                    - generic [ref=e52]: "100000"
                - generic [ref=e54]:
                  - generic [ref=e55]: Ordenar por
                  - combobox "Ordenar por" [ref=e56]:
                    - option "Más recientes" [selected]
                    - option "Nombre (A-Z)"
                    - 'option "Precio: menor a mayor"'
                    - option "Actualizados recientemente"
            - list [ref=e57]:
              - listitem [ref=e58]:
                - generic [ref=e59]:
                  - link "Laptop Gaming Electrónica" [ref=e60] [cursor=pointer]:
                    - /url: /product/prod-1
                    - generic [ref=e61]:
                      - img "Laptop Gaming" [ref=e62]
                      - generic [ref=e63]: Electrónica
                  - generic [ref=e64]:
                    - link [ref=e65] [cursor=pointer]:
                      - /url: /product/prod-1
                      - heading "Laptop Gaming" [level=3] [ref=e66]
                    - paragraph [ref=e67]: Potente laptop para gaming
                    - generic [ref=e68]:
                      - generic [ref=e69]: 1299,99 €
                      - button "Añadir Laptop Gaming al carrito" [active] [ref=e70]: Añadir
              - listitem [ref=e71]:
                - generic [ref=e72]:
                  - link "Mouse Inalámbrico Electrónica" [ref=e73] [cursor=pointer]:
                    - /url: /product/prod-2
                    - generic [ref=e74]:
                      - img "Mouse Inalámbrico" [ref=e75]
                      - generic [ref=e76]: Electrónica
                  - generic [ref=e77]:
                    - link [ref=e78] [cursor=pointer]:
                      - /url: /product/prod-2
                      - heading "Mouse Inalámbrico" [level=3] [ref=e79]
                    - paragraph [ref=e80]: Mouse ergonómico
                    - generic [ref=e81]:
                      - generic [ref=e82]: 29,99 €
                      - button "Añadir Mouse Inalámbrico al carrito" [ref=e83]: Añadir
          - generic [ref=e85]:
            - generic [ref=e86]:
              - generic [ref=e87]:
                - heading "Producto" [level=3] [ref=e88]
                - list [ref=e89]:
                  - listitem [ref=e90]:
                    - link "Catálogo" [ref=e91] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e92]:
                    - link "Precios" [ref=e93] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e94]:
                    - link "Características" [ref=e95] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e96]:
                    - link "Integraciones" [ref=e97] [cursor=pointer]:
                      - /url: /
              - generic [ref=e98]:
                - heading "Empresa" [level=3] [ref=e99]
                - list [ref=e100]:
                  - listitem [ref=e101]:
                    - link "Sobre nosotros" [ref=e102] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e103]:
                    - link "Blog" [ref=e104] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e105]:
                    - link "Empleos" [ref=e106] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e107]:
                    - link "Prensa" [ref=e108] [cursor=pointer]:
                      - /url: /
              - generic [ref=e109]:
                - heading "Recursos" [level=3] [ref=e110]
                - list [ref=e111]:
                  - listitem [ref=e112]:
                    - link "Documentación" [ref=e113] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e114]:
                    - link "Ayuda" [ref=e115] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e116]:
                    - link "Comunidad" [ref=e117] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e118]:
                    - link "Estado del sistema" [ref=e119] [cursor=pointer]:
                      - /url: /
              - generic [ref=e120]:
                - heading "Legal" [level=3] [ref=e121]
                - list [ref=e122]:
                  - listitem [ref=e123]:
                    - link "Privacidad" [ref=e124] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e125]:
                    - link "Términos" [ref=e126] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e127]:
                    - link "Cookies" [ref=e128] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e129]:
                    - link "Licencias" [ref=e130] [cursor=pointer]:
                      - /url: /
            - generic [ref=e131]:
              - paragraph [ref=e132]: © 2026 E-Analytics Dashboard. Todos los derechos reservados.
              - generic [ref=e133]:
                - link "Twitter" [ref=e134] [cursor=pointer]:
                  - /url: "#"
                - link "GitHub" [ref=e137] [cursor=pointer]:
                  - /url: "#"
                - link "LinkedIn" [ref=e140] [cursor=pointer]:
                  - /url: "#"
      - contentinfo [ref=e143]:
        - paragraph [ref=e145]: E-commerce Analytics Dashboard — Proyecto de aprendizaje
    - generic "Notificaciones"
    - button "Open Tanstack query devtools" [ref=e196] [cursor=pointer]
  - dialog "Carrito" [ref=e245]:
    - generic [ref=e247]:
      - generic [ref=e248]:
        - heading "Carrito" [level=2] [ref=e250]
        - button "Cerrar panel lateral" [ref=e251]
      - generic [ref=e255]:
        - list [ref=e257]:
          - listitem [ref=e258]:
            - generic [ref=e260]:
              - generic [ref=e261]:
                - heading "Laptop Gaming" [level=4] [ref=e262]
                - paragraph [ref=e263]: 1299,99 €
              - generic [ref=e264]:
                - generic [ref=e265]:
                  - button "Disminuir cantidad de Laptop Gaming" [ref=e266]
                  - generic [ref=e268]: "1"
                  - button "Aumentar cantidad de Laptop Gaming" [ref=e269]
                - button "Eliminar Laptop Gaming del carrito" [ref=e272]
        - generic [ref=e275]:
          - generic [ref=e276]:
            - generic [ref=e277]:
              - term [ref=e278]: Subtotal (1 items)
              - definition [ref=e279]: 1299,99 €
            - generic [ref=e280]:
              - term [ref=e281]: Total
              - definition [ref=e282]: 1299,99 €
          - generic [ref=e283]:
            - button "Finalizar compra" [ref=e284]
            - button "Seguir comprando" [ref=e285]
          - paragraph [ref=e286]: Pago seguro con Stripe (modo prueba)
  - dialog "Carrito" [ref=e287]:
    - generic [ref=e289]:
      - generic [ref=e290]:
        - heading "Carrito de compra" [level=2] [ref=e292]
        - button "Cerrar panel lateral" [ref=e293]
      - generic [ref=e297]:
        - list [ref=e299]:
          - listitem [ref=e300]:
            - generic [ref=e302]:
              - generic [ref=e303]:
                - heading "Laptop Gaming" [level=4] [ref=e304]
                - paragraph [ref=e305]: 1299,99 €
              - generic [ref=e306]:
                - generic [ref=e307]:
                  - button "Disminuir cantidad de Laptop Gaming" [ref=e308]
                  - generic [ref=e310]: "1"
                  - button "Aumentar cantidad de Laptop Gaming" [ref=e311]
                - button "Eliminar Laptop Gaming del carrito" [ref=e314]
        - generic [ref=e317]:
          - generic [ref=e318]:
            - generic [ref=e319]:
              - term [ref=e320]: Subtotal (1 items)
              - definition [ref=e321]: 1299,99 €
            - generic [ref=e322]:
              - term [ref=e323]: Total
              - definition [ref=e324]: 1299,99 €
          - generic [ref=e325]:
            - button "Finalizar compra" [ref=e326]
            - button "Seguir comprando" [ref=e327]
          - paragraph [ref=e328]: Pago seguro con Stripe (modo prueba)
```

# Test source

```ts
  1   | import { test, expect } from '@playwright/test';
  2   | 
  3   | // Mock product data for E2E tests (matches quickstart Scenario 2)
  4   | const mockProducts = [
  5   |   {
  6   |     id: 'prod-1',
  7   |     merchant_id: 'merchant-1',
  8   |     name: 'Laptop Gaming',
  9   |     description: 'Potente laptop para gaming',
  10  |     price_cents: 129999,
  11  |     stock: 10,
  12  |     category: 'Electrónica',
  13  |     images: ['https://example.com/laptop.jpg'],
  14  |     active: true,
  15  |     archived: false,
  16  |     created_at: '2024-01-15T10:00:00Z',
  17  |     updated_at: '2024-01-15T10:00:00Z',
  18  |   },
  19  |   {
  20  |     id: 'prod-2',
  21  |     merchant_id: 'merchant-1',
  22  |     name: 'Mouse Inalámbrico',
  23  |     description: 'Mouse ergonómico',
  24  |     price_cents: 2999,
  25  |     stock: 50,
  26  |     category: 'Electrónica',
  27  |     images: ['https://example.com/mouse.jpg'],
  28  |     active: true,
  29  |     archived: false,
  30  |     created_at: '2024-02-20T10:00:00Z',
  31  |     updated_at: '2024-02-20T10:00:00Z',
  32  |   },
  33  | ];
  34  | 
  35  | test.describe('Checkout Flow - Scenario 2 (quickstart.md)', () => {
  36  |   test.beforeEach(async ({ page }) => {
  37  |     // Mock the products API - Supabase REST API pattern
  38  |     await page.route('**/rest/v1/products*', async route => {
  39  |       await route.fulfill({
  40  |         status: 200,
  41  |         contentType: 'application/json',
  42  |         body: JSON.stringify(mockProducts),
  43  |       });
  44  |     });
  45  | 
  46  |     await page.route('**/rest/v1/categories*', async route => {
  47  |       await route.fulfill({
  48  |         status: 200,
  49  |         contentType: 'application/json',
  50  |         body: JSON.stringify(['Electrónica', 'Ropa', 'Deportes']),
  51  |       });
  52  |     });
  53  | 
  54  |     // Mock Stripe checkout session creation (Edge Function)
  55  |     await page.route('**/functions/v1/stripe-checkout*', async route => {
  56  |       await route.fulfill({
  57  |         status: 200,
  58  |         contentType: 'application/json',
  59  |         body: JSON.stringify({
  60  |           sessionId: 'cs_test_mock',
  61  |           url: 'https://checkout.stripe.com/pay/cs_test_mock',
  62  |         }),
  63  |       });
  64  |     });
  65  | 
  66  |     await page.route('**/auth/v1/**', async route => {
  67  |       await route.fulfill({
  68  |         status: 200,
  69  |         contentType: 'application/json',
  70  |         body: JSON.stringify({ user: null }),
  71  |       });
  72  |     });
  73  | 
  74  |     await page.goto('/');
  75  |     await page.waitForLoadState('networkidle');
  76  |   });
  77  | 
  78  |   test('add multiple items and open cart', async ({ page }) => {
  79  |     // Add first item (quickstart step 1)
  80  |     const addButton1 = page.locator('[data-testid^="test-add-to-cart-"]').first();
  81  |     await expect(addButton1).toBeVisible({ timeout: 10000 });
  82  |     await addButton1.click();
  83  |     await page.waitForTimeout(300);
  84  | 
  85  |     // Add second item
  86  |     const addButtons = page.locator('[data-testid^="test-add-to-cart-"]');
  87  |     if (await addButtons.count() > 1) {
> 88  |       await addButtons.nth(1).click();
      |                               ^ TimeoutError: locator.click: Timeout 10000ms exceeded.
  89  |       await page.waitForTimeout(300);
  90  |     }
  91  | 
  92  |     // Open cart and verify both items (CartDrawerContent component)
  93  |     await expect(page.locator('[role="dialog"]:has-text("Carrito"), aside:has-text("Carrito")')).toBeVisible({ timeout: 5000 });
  94  | 
  95  |     // Verify cart summary shows multiple items (CartSummary component)
  96  |     await expect(page.locator('text=Subtotal, text=Total')).toBeVisible();
  97  |   });
  98  | 
  99  |   test('checkout button redirects to Stripe Checkout', async ({ page }) => {
  100 |     // Add item to cart
  101 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  102 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  103 |     await addButton.click();
  104 |     await page.waitForTimeout(500);
  105 | 
  106 |     // Click checkout button (quickstart step 2)
  107 |     const checkoutButton = page.locator('[role="dialog"] button:has-text("Finalizar compra")').first();
  108 |     await expect(checkoutButton).toBeVisible({ timeout: 5000 });
  109 |     await checkoutButton.click();
  110 | 
  111 |     // Wait for redirect to Stripe (quickstart step 3)
  112 |     await page.waitForURL(/.*checkout\.stripe\.com.*/, { timeout: 15000 });
  113 | 
  114 |     // Verify we're on Stripe checkout page
  115 |     expect(page.url()).toMatch(/checkout\.stripe\.com/);
  116 |   });
  117 | 
  118 |   test('successful test payment redirects to success page', async ({ page }) => {
  119 |     // This test requires Stripe test mode setup
  120 |     // In CI, we'd mock the Stripe redirect or use a test fixture
  121 | 
  122 |     // Add item and go to checkout
  123 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  124 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  125 |     await addButton.click();
  126 |     await page.waitForTimeout(500);
  127 | 
  128 |     const checkoutButton = page.locator('[role="dialog"] button:has-text("Finalizar compra")').first();
  129 |     await checkoutButton.click();
  130 | 
  131 |     // Wait for Stripe redirect
  132 |     await page.waitForURL(/.*checkout\.stripe\.com.*/, { timeout: 15000 });
  133 | 
  134 |     // Verify Stripe test card form is present (quickstart step 4)
  135 |     await expect(page.locator('input[name="cardnumber"], iframe')).toBeVisible({ timeout: 10000 });
  136 |   });
  137 | 
  138 |   test('checkout success page shows order details', async ({ page }) => {
  139 |     // Navigate directly to success page with mock session_id (quickstart step 6-7)
  140 |     await page.goto('/checkout/success?session_id=cs_test_mock');
  141 |     await page.waitForLoadState('networkidle');
  142 | 
  143 |     // Verify success page elements (CheckoutSuccess page)
  144 |     await expect(page.locator('h1:has-text("¡Gracias"), h1:has-text("Éxito"), :text-matches("compra.*exitosa", "i")')).toBeVisible({ timeout: 5000 });
  145 |   });
  146 | 
  147 |   test('empty cart disables checkout', async ({ page }) => {
  148 |     // Ensure cart is empty (clear localStorage)
  149 |     await page.evaluate(() => localStorage.clear());
  150 |     await page.reload();
  151 |     await page.waitForLoadState('networkidle');
  152 | 
  153 |     // Open cart
  154 |     const cartTrigger = page.locator('button:has-text("Carrito"), button[aria-label*="carrito"]').first();
  155 |     if (await cartTrigger.count() > 0) {
  156 |       await cartTrigger.click();
  157 |       await page.waitForTimeout(300);
  158 |     }
  159 | 
  160 |     // Verify empty cart message (CartDrawerContent)
  161 |     await expect(page.locator('text=Tu carrito está vacío')).toBeVisible();
  162 | 
  163 |     // Verify checkout button is disabled (CartSummary)
  164 |     const checkoutButton = page.locator('button:has-text("Finalizar compra")');
  165 |     await expect(checkoutButton).toBeDisabled();
  166 |   });
  167 | 
  168 |   test('cart summary shows correct calculations', async ({ page }) => {
  169 |     // Add item
  170 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  171 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  172 |     await addButton.click();
  173 |     await page.waitForTimeout(500);
  174 | 
  175 |     // Open cart if not already open
  176 |     const cartDrawer = page.locator('[role="dialog"]:has-text("Carrito"), aside:has-text("Carrito")');
  177 |     await expect(cartDrawer).toBeVisible({ timeout: 5000 });
  178 | 
  179 |     // Verify summary components (CartSummary)
  180 |     await expect(page.locator('text=Subtotal')).toBeVisible();
  181 |     await expect(page.locator('text=Total')).toBeVisible();
  182 |     await expect(page.locator('text=Pago seguro con Stripe')).toBeVisible();
  183 |   });
  184 | 
  185 |   test('no console errors during checkout flow', async ({ page }) => {
  186 |     const errors: string[] = [];
  187 |     page.on('console', msg => {
  188 |       if (msg.type() === 'error') {
```