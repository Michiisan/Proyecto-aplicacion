# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: catalog.spec.ts >> Catalog Flow - Scenario 1 (quickstart.md) >> no console errors during catalog interactions
- Location: tests\e2e\catalog.spec.ts:212:3

# Error details

```
Error: expect(received).toHaveLength(expected)

Expected length: 0
Received length: 1
Received array:  ["Failed to load resource: net::ERR_NAME_NOT_RESOLVED"]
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
              - generic [ref=e33]:
                - heading "Filtros" [level=2] [ref=e34]
                - button "Limpiar filtros" [ref=e35]
              - generic [ref=e36]:
                - generic [ref=e38]:
                  - generic [ref=e39]: Buscar
                  - textbox "Buscar productos" [active] [ref=e40]:
                    - /placeholder: Nombre del producto...
                    - text: test
                - generic [ref=e42]:
                  - generic [ref=e43]: Categoría
                  - combobox "Categoría" [ref=e44]:
                    - option "Todas las categorías" [disabled] [selected]
                    - option "Todas"
                    - option "Electrónica"
                    - option "Ropa"
                - generic [ref=e46]:
                  - generic [ref=e47]:
                    - generic [ref=e48]: Rango de precio (€)
                    - generic [ref=e49]: 0 - 100000
                  - slider "Rango de precio (€)" [ref=e50] [cursor=pointer]: "50000"
                  - generic [ref=e51]:
                    - generic [ref=e52]: "0"
                    - generic [ref=e53]: "100000"
                - generic [ref=e55]:
                  - generic [ref=e56]: Ordenar por
                  - combobox "Ordenar por" [ref=e57]:
                    - option "Más recientes" [selected]
                    - option "Nombre (A-Z)"
                    - 'option "Precio: menor a mayor"'
                    - option "Actualizados recientemente"
            - list [ref=e58]:
              - listitem [ref=e59]:
                - generic [ref=e60]:
                  - link "Laptop Gaming Electrónica" [ref=e61] [cursor=pointer]:
                    - /url: /product/prod-1
                    - generic [ref=e62]:
                      - img "Laptop Gaming" [ref=e63]
                      - generic [ref=e64]: Electrónica
                  - generic [ref=e65]:
                    - link [ref=e66] [cursor=pointer]:
                      - /url: /product/prod-1
                      - heading "Laptop Gaming" [level=3] [ref=e67]
                    - paragraph [ref=e68]: Potente laptop para gaming
                    - generic [ref=e69]:
                      - generic [ref=e70]: 1299,99 €
                      - button "Añadir Laptop Gaming al carrito" [ref=e71]: Añadir
              - listitem [ref=e72]:
                - generic [ref=e73]:
                  - link "Mouse Inalámbrico Electrónica" [ref=e74] [cursor=pointer]:
                    - /url: /product/prod-2
                    - generic [ref=e75]:
                      - img "Mouse Inalámbrico" [ref=e76]
                      - generic [ref=e77]: Electrónica
                  - generic [ref=e78]:
                    - link [ref=e79] [cursor=pointer]:
                      - /url: /product/prod-2
                      - heading "Mouse Inalámbrico" [level=3] [ref=e80]
                    - paragraph [ref=e81]: Mouse ergonómico
                    - generic [ref=e82]:
                      - generic [ref=e83]: 29,99 €
                      - button "Añadir Mouse Inalámbrico al carrito" [ref=e84]: Añadir
              - listitem [ref=e85]:
                - generic [ref=e86]:
                  - link "Camiseta Básica Ropa" [ref=e87] [cursor=pointer]:
                    - /url: /product/prod-3
                    - generic [ref=e88]:
                      - img "Camiseta Básica" [ref=e89]
                      - generic [ref=e90]: Ropa
                  - generic [ref=e91]:
                    - link [ref=e92] [cursor=pointer]:
                      - /url: /product/prod-3
                      - heading "Camiseta Básica" [level=3] [ref=e93]
                    - paragraph [ref=e94]: Algodón 100%
                    - generic [ref=e95]:
                      - generic [ref=e96]: 19,99 €
                      - button "Añadir Camiseta Básica al carrito" [ref=e97]: Añadir
          - generic [ref=e99]:
            - generic [ref=e100]:
              - generic [ref=e101]:
                - heading "Producto" [level=3] [ref=e102]
                - list [ref=e103]:
                  - listitem [ref=e104]:
                    - link "Catálogo" [ref=e105] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e106]:
                    - link "Precios" [ref=e107] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e108]:
                    - link "Características" [ref=e109] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e110]:
                    - link "Integraciones" [ref=e111] [cursor=pointer]:
                      - /url: /
              - generic [ref=e112]:
                - heading "Empresa" [level=3] [ref=e113]
                - list [ref=e114]:
                  - listitem [ref=e115]:
                    - link "Sobre nosotros" [ref=e116] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e117]:
                    - link "Blog" [ref=e118] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e119]:
                    - link "Empleos" [ref=e120] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e121]:
                    - link "Prensa" [ref=e122] [cursor=pointer]:
                      - /url: /
              - generic [ref=e123]:
                - heading "Recursos" [level=3] [ref=e124]
                - list [ref=e125]:
                  - listitem [ref=e126]:
                    - link "Documentación" [ref=e127] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e128]:
                    - link "Ayuda" [ref=e129] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e130]:
                    - link "Comunidad" [ref=e131] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e132]:
                    - link "Estado del sistema" [ref=e133] [cursor=pointer]:
                      - /url: /
              - generic [ref=e134]:
                - heading "Legal" [level=3] [ref=e135]
                - list [ref=e136]:
                  - listitem [ref=e137]:
                    - link "Privacidad" [ref=e138] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e139]:
                    - link "Términos" [ref=e140] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e141]:
                    - link "Cookies" [ref=e142] [cursor=pointer]:
                      - /url: /
                  - listitem [ref=e143]:
                    - link "Licencias" [ref=e144] [cursor=pointer]:
                      - /url: /
            - generic [ref=e145]:
              - paragraph [ref=e146]: © 2026 E-Analytics Dashboard. Todos los derechos reservados.
              - generic [ref=e147]:
                - link "Twitter" [ref=e148] [cursor=pointer]:
                  - /url: "#"
                - link "GitHub" [ref=e151] [cursor=pointer]:
                  - /url: "#"
                - link "LinkedIn" [ref=e154] [cursor=pointer]:
                  - /url: "#"
      - contentinfo [ref=e157]:
        - paragraph [ref=e159]: E-commerce Analytics Dashboard — Proyecto de aprendizaje
    - button "Open Tanstack query devtools" [ref=e210] [cursor=pointer]
  - dialog "Carrito" [ref=e259]:
    - generic [ref=e261]:
      - generic [ref=e262]:
        - heading "Carrito" [level=2] [ref=e264]
        - button "Cerrar panel lateral" [ref=e265]
      - generic [ref=e269]:
        - list [ref=e271]:
          - listitem [ref=e272]:
            - generic [ref=e274]:
              - generic [ref=e275]:
                - heading "Laptop Gaming" [level=4] [ref=e276]
                - paragraph [ref=e277]: 1299,99 €
              - generic [ref=e278]:
                - generic [ref=e279]:
                  - button "Disminuir cantidad de Laptop Gaming" [ref=e280]
                  - generic [ref=e282]: "1"
                  - button "Aumentar cantidad de Laptop Gaming" [ref=e283]
                - button "Eliminar Laptop Gaming del carrito" [ref=e286]
        - generic [ref=e289]:
          - generic [ref=e290]:
            - generic [ref=e291]:
              - term [ref=e292]: Subtotal (1 items)
              - definition [ref=e293]: 1299,99 €
            - generic [ref=e294]:
              - term [ref=e295]: Total
              - definition [ref=e296]: 1299,99 €
          - generic [ref=e297]:
            - button "Finalizar compra" [ref=e298]
            - button "Seguir comprando" [ref=e299]
          - paragraph [ref=e300]: Pago seguro con Stripe (modo prueba)
  - dialog "Carrito" [ref=e301]:
    - generic [ref=e303]:
      - generic [ref=e304]:
        - heading "Carrito de compra" [level=2] [ref=e306]
        - button "Cerrar panel lateral" [ref=e307]
      - generic [ref=e311]:
        - list [ref=e313]:
          - listitem [ref=e314]:
            - generic [ref=e316]:
              - generic [ref=e317]:
                - heading "Laptop Gaming" [level=4] [ref=e318]
                - paragraph [ref=e319]: 1299,99 €
              - generic [ref=e320]:
                - generic [ref=e321]:
                  - button "Disminuir cantidad de Laptop Gaming" [ref=e322]
                  - generic [ref=e324]: "1"
                  - button "Aumentar cantidad de Laptop Gaming" [ref=e325]
                - button "Eliminar Laptop Gaming del carrito" [ref=e328]
        - generic [ref=e331]:
          - generic [ref=e332]:
            - generic [ref=e333]:
              - term [ref=e334]: Subtotal (1 items)
              - definition [ref=e335]: 1299,99 €
            - generic [ref=e336]:
              - term [ref=e337]: Total
              - definition [ref=e338]: 1299,99 €
          - generic [ref=e339]:
            - button "Finalizar compra" [ref=e340]
            - button "Seguir comprando" [ref=e341]
          - paragraph [ref=e342]: Pago seguro con Stripe (modo prueba)
```

# Test source

```ts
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
  189 |       await expect(page.locator('text=Tu carrito está vacío').first()).toBeVisible({ timeout: 3000 });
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
> 229 |     expect(criticalErrors).toHaveLength(0);
      |                            ^ Error: expect(received).toHaveLength(expected)
  230 |   });
  231 | });
```