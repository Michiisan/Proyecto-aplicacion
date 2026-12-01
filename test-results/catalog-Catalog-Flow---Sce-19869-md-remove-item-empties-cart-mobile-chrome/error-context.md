# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: catalog.spec.ts >> Catalog Flow - Scenario 1 (quickstart.md) >> remove item empties cart
- Location: tests\e2e\catalog.spec.ts:170:3

# Error details

```
Error: expect(locator).toBeVisible() failed

Locator: locator('text=Tu carrito está vacío').first()
Expected: visible
Timeout: 3000ms
Error: element(s) not found

Call log:
  - Expect "toBeVisible" locator('text=Tu carrito está vacío').first() with timeout 3000ms
  - waiting for locator('text=Tu carrito está vacío').first()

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
      - option "Ropa"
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
      - listitem:
        - link "Camiseta Básica Ropa":
          - /url: /product/prod-3
          - img "Camiseta Básica"
          - text: Ropa
        - link "Camiseta Básica":
          - /url: /product/prod-3
          - heading "Camiseta Básica" [level=3]
        - paragraph: Algodón 100%
        - text: 19,99 €
        - button "Añadir Camiseta Básica al carrito": Añadir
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
  89  |     const productCards = page.locator('[data-testid^="test-product-card-"]');
  90  |     await expect(productCards.first()).toBeVisible({ timeout: 10000 });
  91  |   });
  92  | 
  93  |   test('filter by category updates product grid', async ({ page }) => {
  94  |     // Wait for filter controls to render (ProductFilters component)
  95  |     // Select uses id="categoría" (generated from label)
  96  |     await expect(page.locator('select#categoría')).toBeVisible({ timeout: 10000 });
  97  | 
  98  |     // Select category (quickstart step 3)
  99  |     await page.selectOption('select#categoría', 'Electrónica');
  100 |     await page.waitForLoadState('networkidle');
  101 | 
  102 |     // Verify grid updates with filtered results
  103 |     await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible();
  104 |   });
  105 | 
  106 |   test('search input filters products', async ({ page }) => {
  107 |     // Search input uses id="buscar" with aria-label="Buscar productos"
  108 |     const searchInput = page.locator('input#buscar');
  109 |     await expect(searchInput).toBeVisible({ timeout: 10000 });
  110 | 
  111 |     await searchInput.fill('laptop');
  112 |     await page.waitForLoadState('networkidle');
  113 | 
  114 |     // Verify filtered results
  115 |     await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible();
  116 |   });
  117 | 
  118 |   test('price range slider filters products', async ({ page }) => {
  119 |     // Price range slider uses id="rango-de-precio-(€)" (generated from label)
  120 |     const minSlider = page.locator('input#rango-de-precio-\\(€\\)').first();
  121 | 
  122 |     if (await minSlider.count() > 0) {
  123 |       await minSlider.fill('1000');
  124 |       await page.waitForLoadState('networkidle');
  125 |       await expect(page.locator('[data-testid="test-product-grid"]')).toBeVisible();
  126 |     }
  127 |   });
  128 | 
  129 |   test('add to cart opens drawer with correct item', async ({ page }) => {
  130 |     // Find first add to cart button (data-testid from ProductCard)
  131 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  132 |     await expect(addButton).toBeVisible({ timeout: 10000 });
  133 | 
  134 |     // Click add to cart (quickstart step 4-5)
  135 |     await addButton.click();
  136 | 
  137 |     // Wait for cart drawer to open - use the drawer title which is "Carrito de compra"
  138 |     // Use first() to avoid strict mode violation from multiple dialogs
  139 |     await expect(page.locator('[role="dialog"][aria-labelledby="drawer-title"]').first()).toBeVisible({ timeout: 5000 });
  140 | 
  141 |     // Verify item in cart (quickstart step 5)
  142 |     await expect(page.locator('text=Laptop Gaming').first()).toBeVisible();
  143 |     await expect(page.locator('text=1').first()).toBeVisible(); // quantity
  144 |   });
  145 | 
  146 |   test('modify quantity updates total', async ({ page }) => {
  147 |     // Add item to cart first
  148 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  149 |     await addButton.click();
  150 | 
  151 |     // Wait for cart drawer to be fully open
  152 |     await expect(page.locator('[role="dialog"][aria-labelledby="drawer-title"]').first()).toBeVisible({ timeout: 5000 });
  153 |     // Wait for drawer animation to complete
  154 |     await page.waitForTimeout(500);
  155 | 
  156 |     // Find quantity increment button in cart (CartItem component)
  157 |     const incrementButton = page.locator('button[aria-label*="Aumentar"]').first();
  158 |     if (await incrementButton.count() > 0) {
  159 |       // Wait for button to be clickable
  160 |       await expect(incrementButton).toBeVisible();
  161 |       await expect(incrementButton).toBeEnabled();
  162 |       await incrementButton.click({ force: true });
  163 |       await page.waitForTimeout(300);
  164 | 
  165 |       // Verify quantity updated (quickstart step 6)
  166 |       await expect(page.locator('text=2').first()).toBeVisible();
  167 |     }
  168 |   });
  169 | 
  170 |   test('remove item empties cart', async ({ page }) => {
  171 |     // Add item to cart first
  172 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  173 |     await addButton.click();
  174 | 
  175 |     // Wait for cart drawer to be fully open
  176 |     await expect(page.locator('[role="dialog"][aria-labelledby="drawer-title"]').first()).toBeVisible({ timeout: 5000 });
  177 |     // Wait for drawer animation to complete
  178 |     await page.waitForTimeout(500);
  179 | 
  180 |     // Find remove button in cart
  181 |     const removeButton = page.locator('button[aria-label*="Eliminar"]').first();
  182 |     if (await removeButton.count() > 0) {
  183 |       await expect(removeButton).toBeVisible();
  184 |       await expect(removeButton).toBeEnabled();
  185 |       await removeButton.click({ force: true });
  186 |       await page.waitForTimeout(300);
  187 | 
  188 |       // Verify cart shows empty message (quickstart step 7)
> 189 |       await expect(page.locator('text=Tu carrito está vacío').first()).toBeVisible({ timeout: 3000 });
      |                                                                        ^ Error: expect(locator).toBeVisible() failed
  190 |     }
  191 |   });
  192 | 
  193 |   test('cart persists after reload', async ({ page }) => {
  194 |     // Add item to cart
  195 |     const addButton = page.locator('[data-testid^="test-add-to-cart-"]').first();
  196 |     await addButton.click();
  197 |     await page.waitForTimeout(500);
  198 | 
  199 |     // Reload page (quickstart step 8)
  200 |     await page.reload();
  201 |     await page.waitForLoadState('networkidle');
  202 | 
  203 |     // Open cart again - should persist (Zustand + localStorage)
  204 |     const cartTrigger = page.locator('button:has-text("Carrito"), button[aria-label*="carrito"]').first();
  205 |     if (await cartTrigger.count() > 0) {
  206 |       await cartTrigger.click();
  207 |       await page.waitForTimeout(300);
  208 |       await expect(page.locator('text=Laptop Gaming').first()).toBeVisible();
  209 |     }
  210 |   });
  211 | 
  212 |   test('no console errors during catalog interactions', async ({ page }) => {
  213 |     const errors: string[] = [];
  214 |     page.on('console', msg => {
  215 |       if (msg.type() === 'error') {
  216 |         errors.push(msg.text());
  217 |       }
  218 |     });
  219 | 
  220 |     // Perform various interactions
  221 |     await page.locator('[data-testid^="test-add-to-cart-"]').first().click();
  222 |     await page.waitForTimeout(500);
  223 |     await page.locator('input#buscar').fill('test');
  224 |     // Don't wait for networkidle as the search debounce may not trigger a request in test
  225 |     await page.waitForTimeout(500);
  226 | 
  227 |     // Filter out known non-critical errors
  228 |     const criticalErrors = errors.filter(e => !e.includes('favicon') && !e.includes('404'));
  229 |     expect(criticalErrors).toHaveLength(0);
  230 |   });
  231 | });
```