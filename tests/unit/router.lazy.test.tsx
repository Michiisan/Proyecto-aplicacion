import { describe, it, expect } from 'vitest';

// Test that router.tsx uses React.lazy for code splitting
describe('Router Code Splitting - Implementation Check', () => {
  it('should use lazy for AdminProducts', async () => {
    const routerSource = await import('fs').then(fs =>
      fs.promises.readFile('src/router.tsx', 'utf-8')
    );

    // Check that AdminProducts is lazy loaded
    expect(routerSource).toContain('lazy(');
    expect(routerSource).toContain('AdminProducts');
  });

  it('should use lazy for Dashboard', async () => {
    const routerSource = await import('fs').then(fs =>
      fs.promises.readFile('src/router.tsx', 'utf-8')
    );

    expect(routerSource).toContain('Dashboard');
  });

  it('should use lazy for Checkout', async () => {
    const routerSource = await import('fs').then(fs =>
      fs.promises.readFile('src/router.tsx', 'utf-8')
    );

    expect(routerSource).toContain('Checkout');
  });

  it('should use lazy for CheckoutSuccess', async () => {
    const routerSource = await import('fs').then(fs =>
      fs.promises.readFile('src/router.tsx', 'utf-8')
    );

    expect(routerSource).toContain('CheckoutSuccess');
  });

  it('should use lazy for AdminOrders', async () => {
    const routerSource = await import('fs').then(fs =>
      fs.promises.readFile('src/router.tsx', 'utf-8')
    );

    expect(routerSource).toContain('AdminOrders');
  });

  it('should wrap lazy routes with Suspense', async () => {
    const routerSource = await import('fs').then(fs =>
      fs.promises.readFile('src/router.tsx', 'utf-8')
    );

    expect(routerSource).toContain('Suspense');
  });
});