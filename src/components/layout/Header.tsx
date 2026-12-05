import { Link, useLocation } from 'react-router-dom';
import { useAuth } from '@/hooks/useAuth';
import { useCartStore } from '@/stores/cartStore';
import { Button } from '@/components/ui/Button';
import { Drawer } from '@/components/ui/Drawer';
import { CartDrawerContent } from '@/components/cart/CartDrawerContent';

export function Header() {
  const location = useLocation();
  const { isAuthenticated, isMerchant, user, signOut } = useAuth();
  const { isOpen, openCart, closeCart, getItemCount } = useCartStore();
  const cartCount = getItemCount();

  const navLinks = [
    { path: '/', label: 'Inicio' },
    ...(isAuthenticated && !isMerchant
      ? [{ path: '/orders', label: 'Mis Pedidos' }]
      : []),
    ...(isMerchant
      ? [
          { path: '/dashboard', label: 'Dashboard' },
          { path: '/admin', label: 'Admin' },
        ]
      : []),
  ];

  return (
    <header className="sticky top-0 z-40 bg-[var(--color-surface)] border-b border-[var(--color-border)]">
      <nav className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8" aria-label="Navegación principal">
        <div className="flex h-16 items-center justify-between">
          <div className="flex items-center gap-8">
            <Link
              to="/"
              className="text-xl font-bold text-[var(--color-primary)]"
              aria-label="Ir al inicio"
            >
              E-Analytics
            </Link>
            <div className="hidden md:flex items-center gap-6">
              {navLinks.map(link => (
                <Link
                  key={link.path}
                  to={link.path}
                  className={`text-sm font-medium transition-colors ${
                    location.pathname === link.path
                      ? 'text-[var(--color-primary)]'
                      : 'text-[var(--color-text-muted)] hover:text-[var(--color-text)]'
                  }`}
                >
                  {link.label}
                </Link>
              ))}
            </div>
          </div>

          <div className="flex items-center gap-4">
            {isAuthenticated ? (
              <>
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={openCart}
                  aria-label={`Carrito (${cartCount} items)`}
                >
                  <svg
                    className="w-5 h-5"
                    fill="none"
                    stroke="currentColor"
                    viewBox="0 0 24 24"
                    aria-hidden="true"
                  >
                    <path
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      strokeWidth={2}
                      d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z"
                    />
                  </svg>
                  {cartCount > 0 && (
                    <span className="absolute -top-1 -right-1 flex h-5 w-5 items-center justify-center rounded-full bg-[var(--color-primary)] text-white text-xs">
                      {cartCount > 99 ? '99+' : cartCount}
                    </span>
                  )}
                </Button>

                <div className="flex items-center gap-3">
                  <span className="text-sm text-[var(--color-text-muted)] hidden sm:block">
                    {user?.email}
                  </span>
                  <Button variant="ghost" size="sm" onClick={signOut}>
                    Cerrar sesión
                  </Button>
                </div>
              </>
            ) : (
              <div className="flex items-center gap-2">
                <Link to="/login">
                  <Button variant="ghost" size="sm">
                    Iniciar sesión
                  </Button>
                </Link>
                <Link to="/register">
                  <Button size="sm">Registrarse</Button>
                </Link>
              </div>
            )}
          </div>
        </div>
      </nav>

      <Drawer isOpen={isOpen} onClose={closeCart} title="Carrito" position="right" size="lg">
        <CartDrawerContent onClose={closeCart} />
      </Drawer>
    </header>
  );
}
