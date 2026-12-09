# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: admin-crud.spec.ts >> Admin CRUD - US2 (merchant) >> should load admin products page with table
- Location: tests\e2e\admin-crud.spec.ts:275:3

# Error details

```
TimeoutError: page.waitForLoadState: Timeout 30000ms exceeded.
```

# Page snapshot

```yaml
- generic [ref=f1e2]:
  - generic [ref=f1e3]:
    - complementary [ref=f1e4]:
      - generic [ref=f1e5]:
        - heading "Admin Panel" [level=1] [ref=f1e7]
        - navigation [ref=f1e8]:
          - link "Productos" [ref=f1e9] [cursor=pointer]:
            - /url: /admin/products
          - link "Órdenes" [ref=f1e10] [cursor=pointer]:
            - /url: /admin/orders
          - link "Dashboard" [ref=f1e11] [cursor=pointer]:
            - /url: /admin/dashboard
        - generic [ref=f1e12]:
          - generic [ref=f1e14]:
            - paragraph [ref=f1e15]: merchant@test.com
            - paragraph
          - button "Cerrar sesión" [ref=f1e16]
    - generic [ref=f1e17]:
      - banner [ref=f1e18]:
        - generic [ref=f1e19]:
          - heading "Panel de Administración" [level=2] [ref=f1e20]
          - link "Volver a E-Analytics" [ref=f1e21] [cursor=pointer]:
            - /url: /
      - main [ref=f1e24]:
        - generic [ref=f1e25]:
          - generic [ref=f1e26]:
            - generic [ref=f1e27]:
              - heading "Productos" [level=1] [ref=f1e28]
              - paragraph [ref=f1e29]: Gestiona tu catálogo de productos
            - button "Nuevo producto" [ref=f1e30]
          - generic [ref=f1e32]:
            - generic [ref=f1e33]:
              - generic [ref=f1e34]: Buscar productos
              - textbox "Buscar productos" [ref=f1e35]:
                - /placeholder: Buscar por nombre...
            - combobox [ref=f1e36]:
              - option "Todas las categorías" [selected]
              - option "Electrónica"
              - option "Ropa"
              - option "Hogar"
              - option "Deportes"
              - option "Libros"
              - option "Juguetes"
              - option "Salud y Belleza"
              - option "Automóvil"
              - option "Otro"
            - combobox [ref=f1e37]:
              - option "Todos los estados" [selected]
              - option "Activos"
              - option "Archivados"
              - option "Inactivos"
          - paragraph [ref=f1e40]: No hay productos
          - paragraph [ref=f1e42]: Mostrando 0 a 0 de 0 productos
  - generic "Notificaciones"
  - button "Open Tanstack query devtools" [ref=f1e93] [cursor=pointer]
```

# Test source

```ts
  171 |     // Mock products API
  172 |     await page.route('**/rest/v1/products*', async route => {
  173 |       const url = new URL(route.request().url());
  174 |       const method = route.request().method();
  175 | 
  176 |       if (method === 'GET') {
  177 |         await route.fulfill({
  178 |           status: 200,
  179 |           contentType: 'application/json',
  180 |           body: JSON.stringify(mockProducts),
  181 |         });
  182 |       } else if (method === 'POST') {
  183 |         const postData = route.request().postDataJSON();
  184 |         const newProduct = {
  185 |           ...postData,
  186 |           id: 'prod-' + Date.now(),
  187 |           merchant_id: 'merchant-1',
  188 |           created_at: new Date().toISOString(),
  189 |           updated_at: new Date().toISOString(),
  190 |         };
  191 |         mockProducts.push(newProduct);
  192 |         await route.fulfill({
  193 |           status: 201,
  194 |           contentType: 'application/json',
  195 |           body: JSON.stringify(newProduct),
  196 |         });
  197 |       } else if (method === 'PATCH') {
  198 |         // Handle both path-based (products/prod-1) and query-based (products?id=eq.prod-1) URLs
  199 |         let productId = url.pathname.split('/').pop();
  200 |         if (productId === 'products' || productId === '') {
  201 |           // Extract from query params: ?id=eq.prod-1
  202 |           productId = url.searchParams.get('id')?.replace('eq.', '') || '';
  203 |         }
  204 |         const patchData = route.request().postDataJSON();
  205 |         const index = mockProducts.findIndex(p => p.id === productId);
  206 |         if (index !== -1) {
  207 |           mockProducts[index] = { ...mockProducts[index], ...patchData, updated_at: new Date().toISOString() };
  208 |           await route.fulfill({
  209 |             status: 200,
  210 |             contentType: 'application/json',
  211 |             body: JSON.stringify(mockProducts[index]),
  212 |           });
  213 |         } else {
  214 |           await route.fulfill({ status: 404 });
  215 |         }
  216 |       } else if (method === 'DELETE') {
  217 |         // Handle both path-based and query-based URLs
  218 |         let productId = url.pathname.split('/').pop();
  219 |         if (productId === 'products' || productId === '') {
  220 |           productId = url.searchParams.get('id')?.replace('eq.', '') || '';
  221 |         }
  222 |         const index = mockProducts.findIndex(p => p.id === productId);
  223 |         if (index !== -1) {
  224 |           mockProducts[index] = { ...mockProducts[index], archived: true };
  225 |           await route.fulfill({ status: 204 });
  226 |         } else {
  227 |           await route.fulfill({ status: 404 });
  228 |         }
  229 |       } else {
  230 |         await route.fulfill({ status: 404 });
  231 |       }
  232 |     });
  233 | 
  234 |     // Mock categories
  235 |     await page.route('**/rest/v1/categories*', async route => {
  236 |       await route.fulfill({
  237 |         status: 200,
  238 |         contentType: 'application/json',
  239 |         body: JSON.stringify(['Electrónica', 'Ropa', 'Deportes']),
  240 |       });
  241 |     });
  242 | 
  243 |     // Mock analytics events to prevent failed requests
  244 |     await page.route('**/rest/v1/analytics_events*', async route => {
  245 |       await route.fulfill({
  246 |         status: 200,
  247 |         contentType: 'application/json',
  248 |         body: JSON.stringify({}),
  249 |       });
  250 |     });
  251 | 
  252 |     // Mock Stripe
  253 |     await page.route('**/js.stripe.com/**', async route => {
  254 |       await route.fulfill({
  255 |         status: 200,
  256 |         contentType: 'application/javascript',
  257 |         body: '',
  258 |       });
  259 |     });
  260 | 
  261 |     // Mock m.stripe.network
  262 |     await page.route('**/m.stripe.network/**', async route => {
  263 |       await route.fulfill({
  264 |         status: 200,
  265 |         contentType: 'text/html',
  266 |         body: '',
  267 |       });
  268 |     });
  269 | 
  270 |     await page.goto('/admin/products');
> 271 |     await page.waitForLoadState('networkidle');
      |                ^ TimeoutError: page.waitForLoadState: Timeout 30000ms exceeded.
  272 |     await page.waitForTimeout(1000);
  273 |   });
  274 | 
  275 |   test('should load admin products page with table', async ({ page }) => {
  276 |     // Check page title - use the specific h1 for Productos
  277 |     await expect(page.locator('h1:has-text("Productos")')).toBeVisible();
  278 | 
  279 |     // Check table is visible
  280 |     await expect(page.locator('[data-testid="test-product-grid"], table')).toBeVisible({ timeout: 10000 });
  281 | 
  282 |     // Check products appear
  283 |     await expect(page.locator('text=Laptop Gaming')).toBeVisible();
  284 |     await expect(page.locator('text=Mouse Inalámbrico')).toBeVisible();
  285 |   });
  286 | 
  287 |   test('should open create product dialog', async ({ page }) => {
  288 |     // Click create button
  289 |     const createButton = page.locator('button:has-text("Nuevo producto")').first();
  290 |     await expect(createButton).toBeVisible({ timeout: 10000 });
  291 |     await createButton.click();
  292 | 
  293 |     // Check dialog opens with title "Nuevo producto"
  294 |     await expect(page.locator('[role="dialog"]')).toBeVisible({ timeout: 5000 });
  295 |     await expect(page.locator('text=Nuevo producto').first()).toBeVisible();
  296 |   });
  297 | 
  298 |   test('should create new product', async ({ page }) => {
  299 |     // Open create dialog
  300 |     const createButton = page.locator('button:has-text("Nuevo producto")').first();
  301 |     await createButton.click();
  302 | 
  303 |     // Fill form
  304 |     await page.fill('input#name', 'Nuevo Producto Test');
  305 |     await page.fill('textarea#description', 'Descripción del producto test');
  306 |     await page.fill('input#price_cents', '4999');
  307 |     await page.fill('input#stock', '25');
  308 |     await page.selectOption('select#category', 'Electrónica');
  309 |     // Image input uses name attribute, not id
  310 |     await page.fill('input[name="images.0"]', 'https://example.com/test.jpg');
  311 | 
  312 |     // Submit
  313 |     await page.click('button[type="submit"]:has-text("Crear producto")');
  314 | 
  315 |     // Wait for dialog to close
  316 |     await expect(page.locator('[role="dialog"]')).not.toBeVisible({ timeout: 5000 });
  317 | 
  318 |     // Check new product appears in table
  319 |     await expect(page.locator('text=Nuevo Producto Test')).toBeVisible({ timeout: 5000 });
  320 |   });
  321 | 
  322 |   test('should edit existing product', async ({ page }) => {
  323 |     // Find edit button for first product
  324 |     const editButton = page.locator('button:has-text("Editar")').first();
  325 |     await expect(editButton).toBeVisible({ timeout: 10000 });
  326 |     await editButton.click();
  327 | 
  328 |     // Check dialog opens with product data
  329 |     await expect(page.locator('[role="dialog"]')).toBeVisible({ timeout: 5000 });
  330 |     await expect(page.locator('input#name')).toHaveValue('Laptop Gaming');
  331 | 
  332 |     // Modify name
  333 |     await page.fill('input#name', 'Laptop Gaming Pro');
  334 | 
  335 |     // Submit
  336 |     await page.click('button[type="submit"]:has-text("Actualizar producto")');
  337 | 
  338 |     // Wait for dialog to close
  339 |     await expect(page.locator('[role="dialog"]')).not.toBeVisible({ timeout: 5000 });
  340 | 
  341 |     // Check updated product appears
  342 |     await expect(page.locator('text=Laptop Gaming Pro')).toBeVisible({ timeout: 5000 });
  343 |   });
  344 | 
  345 |   test('should archive product', async ({ page }) => {
  346 |     // Find archive button for first product
  347 |     const archiveButton = page.locator('button:has-text("Archivar")').first();
  348 |     await expect(archiveButton).toBeVisible({ timeout: 10000 });
  349 | 
  350 |     // Click and wait for the PATCH request to complete
  351 |     await Promise.all([
  352 |       page.waitForResponse(response =>
  353 |         response.url().includes('/rest/v1/products') && response.request().method() === 'PATCH'
  354 |       ),
  355 |       archiveButton.click()
  356 |     ]);
  357 | 
  358 |     // Wait for the mutation to complete and toast to appear
  359 |     await expect(page.locator('text=Producto archivado').first()).toBeVisible({ timeout: 5000 });
  360 |   });
  361 | 
  362 |   test('should navigate between admin sections', async ({ page }) => {
  363 |     // Check sidebar navigation - use role='link' to be more specific
  364 |     await expect(page.locator('a:has-text("Productos")').first()).toBeVisible();
  365 |     await expect(page.locator('a:has-text("Órdenes")').first()).toBeVisible();
  366 |     await expect(page.locator('a:has-text("Dashboard")').first()).toBeVisible();
  367 | 
  368 |     // Click Órdenes
  369 |     await page.click('a:has-text("Órdenes")');
  370 |     await page.waitForLoadState('networkidle');
  371 |     await expect(page.locator('h1:has-text("Órdenes")')).toBeVisible();
```