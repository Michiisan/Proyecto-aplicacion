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
    - waiting for element to be visible, enabled and stable
    - element is visible, enabled and stable
    - scrolling into view if needed
    - done scrolling
    - <div class="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">…</div> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
  2 × retrying click action
      - waiting 100ms
      - waiting for element to be visible, enabled and stable
      - element is visible, enabled and stable
      - scrolling into view if needed
      - done scrolling
      - <h2 id="drawer-title" class="text-lg font-semibold text-[var(--color-text)]">Carrito de compra</h2> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
  3 × retrying click action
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
      - <h2 id="drawer-title" class="text-lg font-semibold text-[var(--color-text)]">Carrito de compra</h2> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
    - retrying click action
      - waiting 500ms
      - waiting for element to be visible, enabled and stable
      - element is visible, enabled and stable
      - scrolling into view if needed
      - done scrolling
      - <h2 id="drawer-title" class="text-lg font-semibold text-[var(--color-text)]">Carrito de compra</h2> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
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
    - <h2 id="drawer-title" class="text-lg font-semibold text-[var(--color-text)]">Carrito de compra</h2> from <div role="dialog" aria-modal="true" aria-labelledby="drawer-title" class="fixed inset-0 z-50 overflow-hidden">…</div> subtree intercepts pointer events
  - retrying click action
    - waiting 500ms

```

# Page snapshot

```yaml
- generic [active] [ref=e1]:
  - generic [ref=e2]:
    - generic [ref=e3]:
      - banner [ref=e4]:
        - generic [ref=e6]:
          - link "E-commerce Analytics" [ref=e7]:
            - /url: /
          - navigation [ref=e8]:
            - link "Catálogo" [ref=e9]:
              - /url: /
            - link "Carrito 1" [ref=e10]:
              - /url: /cart
              - text: Carrito
              - generic [ref=e11]: "1"
            - link "Login" [ref=e12]:
              - /url: /login
      - main [ref=e13]:
        - generic [ref=e14]:
          - navigation "Navegación principal" [ref=e16]:
            - generic [ref=e17]:
              - link "Ir al inicio" [ref=e19]:
                - /url: /
                - text: E-Analytics
              - generic [ref=e21]:
                - link [ref=e22]:
                  - /url: /login
                  - button "Iniciar sesión" [ref=e23]
                - link [ref=e24]:
                  - /url: /register
                  - button "Registrarse" [ref=e25]
          - main [ref=e26]:
            - generic [ref=e27]:
              - heading "Catálogo de Productos" [level=1] [ref=e28]
              - paragraph [ref=e29]: Explora nuestra selección de productos. Usa los filtros para encontrar exactamente lo que buscas.
            - generic [ref=e30]:
              - heading "Filtros" [level=2] [ref=e32]
              - generic [ref=e33]:
                - generic [ref=e35]:
                  - generic [ref=e36]: Buscar
                  - textbox "Buscar productos" [ref=e37]:
                    - /placeholder: Nombre del producto...
                - generic [ref=e39]:
                  - generic [ref=e40]: Categoría
                  - combobox "Categoría" [ref=e41]:
                    - option "Todas las categorías" [disabled] [selected]
                    - option "Todas"
                    - option "Electrónica"
                - generic [ref=e43]:
                  - generic [ref=e44]:
                    - generic [ref=e45]: Rango de precio (€)
                    - generic [ref=e46]: 0 - 100000
                  - slider "Rango de precio (€)" [ref=e47] [cursor=pointer]: "50000"
                  - generic [ref=e48]:
                    - generic [ref=e49]: "0"
                    - generic [ref=e50]: "100000"
                - generic [ref=e52]:
                  - generic [ref=e53]: Ordenar por
                  - combobox "Ordenar por" [ref=e54]:
                    - option "Más recientes" [selected]
                    - option "Nombre (A-Z)"
                    - 'option "Precio: menor a mayor"'
                    - option "Actualizados recientemente"
            - list [ref=e55]:
              - listitem [ref=e56]:
                - generic [ref=e57]:
                  - link "Laptop Gaming Electrónica" [ref=e58]:
                    - /url: /product/prod-1
                    - generic [ref=e59]:
                      - img "Laptop Gaming" [ref=e60]
                      - generic [ref=e61]: Electrónica
                  - generic [ref=e62]:
                    - link [ref=e63]:
                      - /url: /product/prod-1
                      - heading "Laptop Gaming" [level=3] [ref=e64]
                    - paragraph [ref=e65]: Potente laptop para gaming
                    - generic [ref=e66]:
                      - generic [ref=e67]: 1299,99 €
                      - button "Añadir Laptop Gaming al carrito" [ref=e68]: Añadir
              - listitem [ref=e69]:
                - generic [ref=e70]:
                  - link "Mouse Inalámbrico Electrónica" [ref=e71]:
                    - /url: /product/prod-2
                    - generic [ref=e72]:
                      - img "Mouse Inalámbrico" [ref=e73]
                      - generic [ref=e74]: Electrónica
                  - generic [ref=e75]:
                    - link [ref=e76]:
                      - /url: /product/prod-2
                      - heading "Mouse Inalámbrico" [level=3] [ref=e77]
                    - paragraph [ref=e78]: Mouse ergonómico
                    - generic [ref=e79]:
                      - generic [ref=e80]: 29,99 €
                      - button "Añadir Mouse Inalámbrico al carrito" [ref=e81]: Añadir
          - generic [ref=e83]:
            - generic [ref=e84]:
              - generic [ref=e85]:
                - heading "Producto" [level=3] [ref=e86]
                - list [ref=e87]:
                  - listitem [ref=e88]:
                    - link "Catálogo" [ref=e89]:
                      - /url: /
                  - listitem [ref=e90]:
                    - link "Precios" [ref=e91]:
                      - /url: /
                  - listitem [ref=e92]:
                    - link "Características" [ref=e93]:
                      - /url: /
                  - listitem [ref=e94]:
                    - link "Integraciones" [ref=e95]:
                      - /url: /
              - generic [ref=e96]:
                - heading "Empresa" [level=3] [ref=e97]
                - list [ref=e98]:
                  - listitem [ref=e99]:
                    - link "Sobre nosotros" [ref=e100]:
                      - /url: /
                  - listitem [ref=e101]:
                    - link "Blog" [ref=e102]:
                      - /url: /
                  - listitem [ref=e103]:
                    - link "Empleos" [ref=e104]:
                      - /url: /
                  - listitem [ref=e105]:
                    - link "Prensa" [ref=e106]:
                      - /url: /
              - generic [ref=e107]:
                - heading "Recursos" [level=3] [ref=e108]
                - list [ref=e109]:
                  - listitem [ref=e110]:
                    - link "Documentación" [ref=e111]:
                      - /url: /
                  - listitem [ref=e112]:
                    - link "Ayuda" [ref=e113]:
                      - /url: /
                  - listitem [ref=e114]:
                    - link "Comunidad" [ref=e115]:
                      - /url: /
                  - listitem [ref=e116]:
                    - link "Estado del sistema" [ref=e117]:
                      - /url: /
              - generic [ref=e118]:
                - heading "Legal" [level=3] [ref=e119]
                - list [ref=e120]:
                  - listitem [ref=e121]:
                    - link "Privacidad" [ref=e122]:
                      - /url: /
                  - listitem [ref=e123]:
                    - link "Términos" [ref=e124]:
                      - /url: /
                  - listitem [ref=e125]:
                    - link "Cookies" [ref=e126]:
                      - /url: /
                  - listitem [ref=e127]:
                    - link "Licencias" [ref=e128]:
                      - /url: /
            - generic [ref=e129]:
              - paragraph [ref=e130]: © 2026 E-Analytics Dashboard. Todos los derechos reservados.
              - generic [ref=e131]:
                - link "Twitter" [ref=e132]:
                  - /url: "#"
                - link "GitHub" [ref=e135]:
                  - /url: "#"
                - link "LinkedIn" [ref=e138]:
                  - /url: "#"
      - contentinfo [ref=e141]:
        - paragraph [ref=e143]: E-commerce Analytics Dashboard — Proyecto de aprendizaje
    - generic "Notificaciones"
    - button "Open Tanstack query devtools" [ref=e194] [cursor=pointer]
  - dialog "Carrito" [ref=e243]:
    - generic [ref=e245]:
      - generic [ref=e246]:
        - heading "Carrito" [level=2] [ref=e248]
        - button "Cerrar panel lateral" [ref=e249]
      - generic [ref=e253]:
        - list [ref=e255]:
          - listitem [ref=e256]:
            - generic [ref=e258]:
              - generic [ref=e259]:
                - heading "Laptop Gaming" [level=4] [ref=e260]
                - paragraph [ref=e261]: 1299,99 €
              - generic [ref=e262]:
                - generic [ref=e263]:
                  - button "Disminuir cantidad de Laptop Gaming" [ref=e264]
                  - generic [ref=e266]: "1"
                  - button "Aumentar cantidad de Laptop Gaming" [ref=e267]
                - button "Eliminar Laptop Gaming del carrito" [ref=e270]
        - generic [ref=e273]:
          - generic [ref=e274]:
            - generic [ref=e275]:
              - term [ref=e276]: Subtotal (1 items)
              - definition [ref=e277]: 1299,99 €
            - generic [ref=e278]:
              - term [ref=e279]: Total
              - definition [ref=e280]: 1299,99 €
          - generic [ref=e281]:
            - button "Finalizar compra" [ref=e282]
            - button "Seguir comprando" [ref=e283]
          - paragraph [ref=e284]: Pago seguro con Stripe (modo prueba)
  - dialog "Carrito" [ref=e285]:
    - generic [ref=e287]:
      - generic [ref=e288]:
        - heading "Carrito de compra" [level=2] [ref=e290]
        - button "Cerrar panel lateral" [ref=e291]
      - generic [ref=e295]:
        - list [ref=e297]:
          - listitem [ref=e298]:
            - generic [ref=e300]:
              - generic [ref=e301]:
                - heading "Laptop Gaming" [level=4] [ref=e302]
                - paragraph [ref=e303]: 1299,99 €
              - generic [ref=e304]:
                - generic [ref=e305]:
                  - button "Disminuir cantidad de Laptop Gaming" [ref=e306]
                  - generic [ref=e308]: "1"
                  - button "Aumentar cantidad de Laptop Gaming" [ref=e309]
                - button "Eliminar Laptop Gaming del carrito" [ref=e312]
        - generic [ref=e315]:
          - generic:
            - generic:
              - term [ref=e316]: Subtotal (1 items)
              - definition [ref=e317]: 1299,99 €
            - generic:
              - term [ref=e318]: Total
              - definition [ref=e319]: 1299,99 €
          - generic:
            - button "Finalizar compra" [ref=e320]
            - button "Seguir comprando" [ref=e321]
          - paragraph: Pago seguro con Stripe (modo prueba)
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