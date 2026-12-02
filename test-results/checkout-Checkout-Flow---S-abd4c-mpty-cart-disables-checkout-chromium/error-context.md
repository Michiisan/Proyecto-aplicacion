# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: checkout.spec.ts >> Checkout Flow - Scenario 2 (quickstart.md) >> empty cart disables checkout
- Location: tests\e2e\checkout.spec.ts:147:3

# Error details

```
Error: expect(locator).toBeVisible() failed

Locator: locator('text=Tu carrito está vacío')
Expected: visible
Timeout: 5000ms
Error: element(s) not found

Call log:
  - Expect "toBeVisible" locator('text=Tu carrito está vacío') with timeout 5000ms
  - waiting for locator('text=Tu carrito está vacío')

```

```yaml
- banner:
  - link "E-commerce Analytics":
    - /url: /
  - navigation:
    - link "Catálogo":
      - /url: /
    - link "Carrito 1":
      - /url: /cart
    - link "Login":
      - /url: /login
- main:
  - navigation "Navegación principal":
    - link "Ir al inicio":
      - /url: /
      - text: E-Analytics
    - link "Inicio":
      - /url: /
    - link "Iniciar sesión":
      - /url: /login
      - button "Iniciar sesión"
    - link "Registrarse":
      - /url: /register
      - button "Registrarse"
  - main:
    - heading "Catálogo de Productos" [level=1]
    - paragraph: Explora nuestra selección de productos. Usa los filtros para encontrar exactamente lo que buscas.
    - heading "Filtros" [level=2]
    - text: Buscar
    - textbox "Buscar productos":
      - /placeholder: Nombre del producto...
    - text: Categoría
    - combobox "Categoría":
      - option "Todas las categorías" [disabled] [selected]
      - option "Todas"
      - option "Electrónica"
    - text: Rango de precio (€) 0 - 100000
    - slider "Rango de precio (€)": "50000"
    - text: 0 100000 Ordenar por
    - combobox "Ordenar por":
      - option "Más recientes" [selected]
      - option "Nombre (A-Z)"
      - 'option "Precio: menor a mayor"'
      - option "Actualizados recientemente"
    - list:
      - listitem:
        - link "Laptop Gaming Electrónica":
          - /url: /product/prod-1
          - img "Laptop Gaming"
          - text: Electrónica
        - link "Laptop Gaming":
          - /url: /product/prod-1
          - heading "Laptop Gaming" [level=3]
        - paragraph: Potente laptop para gaming
        - text: 1299,99 €
        - button "Añadir Laptop Gaming al carrito": Añadir
      - listitem:
        - link "Mouse Inalámbrico Electrónica":
          - /url: /product/prod-2
          - img "Mouse Inalámbrico"
          - text: Electrónica
        - link "Mouse Inalámbrico":
          - /url: /product/prod-2
          - heading "Mouse Inalámbrico" [level=3]
        - paragraph: Mouse ergonómico
        - text: 29,99 €
        - button "Añadir Mouse Inalámbrico al carrito": Añadir
  - heading "Producto" [level=3]
  - list:
    - listitem:
      - link "Catálogo":
        - /url: /
    - listitem:
      - link "Precios":
        - /url: /
    - listitem:
      - link "Características":
        - /url: /
    - listitem:
      - link "Integraciones":
        - /url: /
  - heading "Empresa" [level=3]
  - list:
    - listitem:
      - link "Sobre nosotros":
        - /url: /
    - listitem:
      - link "Blog":
        - /url: /
    - listitem:
      - link "Empleos":
        - /url: /
    - listitem:
      - link "Prensa":
        - /url: /
  - heading "Recursos" [level=3]
  - list:
    - listitem:
      - link "Documentación":
        - /url: /
    - listitem:
      - link "Ayuda":
        - /url: /
    - listitem:
      - link "Comunidad":
        - /url: /
    - listitem:
      - link "Estado del sistema":
        - /url: /
  - heading "Legal" [level=3]
  - list:
    - listitem:
      - link "Privacidad":
        - /url: /
    - listitem:
      - link "Términos":
        - /url: /
    - listitem:
      - link "Cookies":
        - /url: /
    - listitem:
      - link "Licencias":
        - /url: /
  - paragraph: © 2026 E-Analytics Dashboard. Todos los derechos reservados.
  - link "Twitter":
    - /url: "#"
  - link "GitHub":
    - /url: "#"
  - link "LinkedIn":
    - /url: "#"
- contentinfo:
  - paragraph: E-commerce Analytics Dashboard — Proyecto de aprendizaje
- button "Open Tanstack query devtools":
  - img
- dialog "Carrito":
  - heading "Carrito" [level=2]
  - button "Cerrar panel lateral"
  - list:
    - listitem:
      - heading "Laptop Gaming" [level=4]
      - paragraph: 1299,99 €
      - button "Disminuir cantidad de Laptop Gaming"
      - text: "1"
      - button "Aumentar cantidad de Laptop Gaming"
      - button "Eliminar Laptop Gaming del carrito"
  - term: Subtotal (1 items)
  - definition: 1299,99 €
  - term: Total
  - definition: 1299,99 €
  - button "Finalizar compra"
  - button "Seguir comprando"
  - paragraph: Pago seguro con Stripe (modo prueba)
- dialog "Carrito":
  - heading "Carrito de compra" [level=2]
  - button "Cerrar panel lateral"
  - list:
    - listitem:
      - heading "Laptop Gaming" [level=4]
      - paragraph: 1299,99 €
      - button "Disminuir cantidad de Laptop Gaming"
      - text: "1"
      - button "Aumentar cantidad de Laptop Gaming"
      - button "Eliminar Laptop Gaming del carrito"
  - term: Subtotal (1 items)
  - definition: 1299,99 €
  - term: Total
  - definition: 1299,99 €
  - button "Finalizar compra"
  - button "Seguir comprando"
  - paragraph: Pago seguro con Stripe (modo prueba)
```

# Test source

```ts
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
  88  |       await addButtons.nth(1).click();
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
> 161 |     await expect(page.locator('text=Tu carrito está vacío')).toBeVisible();
      |                                                              ^ Error: expect(locator).toBeVisible() failed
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
  189 |         errors.push(msg.text());
  190 |       }
  191 |     });
  192 | 
  193 |     // Add item and go through checkout initiation
  194 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  195 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  196 |     await addButton.click();
  197 |     await page.waitForTimeout(500);
  198 | 
  199 |     const checkoutButton = page.locator('button:has-text("Finalizar compra")').first();
  200 |     await checkoutButton.click();
  201 |     await page.waitForTimeout(2000);
  202 | 
  203 |     // Filter out known non-critical errors
  204 |     const criticalErrors = errors.filter(e => !e.includes('favicon') && !e.includes('404') && !e.includes('stripe'));
  205 |     expect(criticalErrors).toHaveLength(0);
  206 |   });
  207 | });
```