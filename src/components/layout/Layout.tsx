import { Outlet, Link, useLocation } from 'react-router-dom';
import { useCartStore } from '@/stores/cartStore';
import { CartDrawer } from '@/components/cart/CartDrawer';

export function Layout() {
  const location = useLocation();
  const { isOpen, getItemCount, openCart, closeCart } = useCartStore();
  const itemCount = getItemCount();

  const isCartPage = location.pathname === '/cart';
  const isCheckoutPage = location.pathname.startsWith('/checkout');
  const isAdminPage = location.pathname.startsWith('/admin');
  const isLoginPage = location.pathname === '/login';

  return (
    <div className="min-h-screen bg-[var(--color-surface)] text-[var(--color-text)]">
      <header className="border-b border-[var(--color-border)] bg-[var(--color-surface-elevated)] sticky top-0 z-50">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <Link to="/" className="text-xl font-semibold text-[var(--color-text)]">
              E-commerce Analytics
            </Link>

            {!isAdminPage && !isLoginPage && (
              <nav className="flex items-center gap-4">
                <Link
                  to="/"
                  className={`text-sm transition-colors ${
                    location.pathname === '/'
                      ? 'text-[var(--color-primary)]'
                      : 'text-[var(--color-text-muted)] hover:text-[var(--color-text)]'
                  }`}
                >
                  Catálogo
                </Link>
                <Link
                  to="/cart"
                  className={`text-sm transition-colors relative ${
                    location.pathname === '/cart'
                      ? 'text-[var(--color-primary)]'
                      : 'text-[var(--color-text-muted)] hover:text-[var(--color-text)]'
                  }`}
                  onClick={isCartPage ? undefined : openCart}
                >
                  Carrito
                  {itemCount > 0 && (
                    <span className="absolute -top-2 -right-2 w-5 h-5 bg-[var(--color-primary)] text-white text-xs rounded-full flex items-center justify-center">
                      {itemCount > 99 ? '99+' : itemCount}
                    </span>
                  )}
                </Link>
                <Link
                  to="/login"
                  className={`text-sm transition-colors ${
                    location.pathname === '/login'
                      ? 'text-[var(--color-primary)]'
                      : 'text-[var(--color-text-muted)] hover:text-[var(--color-text)]'
                  }`}
                >
                  Login
                </Link>
              </nav>
            )}
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <Outlet />
      </main>

      <footer className="border-t border-[var(--color-border)] bg-[var(--color-surface-elevated)] mt-12">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
          <p className="text-sm text-[var(--color-text-muted)] text-center">
            E-commerce Analytics Dashboard — Proyecto de aprendizaje
          </p>
        </div>
      </footer>

      {/* Cart Drawer - only show on non-cart/checkout pages */}
      {!isCartPage && !isCheckoutPage && !isAdminPage && !isLoginPage && (
        <CartDrawer isOpen={isOpen} onClose={closeCart} />
      )}
    </div>
  );
}

export default Layout;
