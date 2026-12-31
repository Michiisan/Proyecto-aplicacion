import { Link, useLocation } from 'react-router-dom';
import { useState } from 'react';
import { useAuth } from '@/hooks/useAuth';
import { useCartStore } from '@/stores/cartStore';
import { Button } from '@/components/ui/Button';
import { Drawer } from '@/components/ui/Drawer';
import { CartDrawerContent } from '@/components/cart/CartDrawerContent';

export function Header() {
  const location = useLocation();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { isAuthenticated, isMerchant, user, signOut } = useAuth();
  const { isOpen: cartOpen, openCart, closeCart, getItemCount } = useCartStore();
  const cartCount = getItemCount();

  const navLinks = [
    { path: '/', label: 'Inicio' },
    ...(isAuthenticated && !isMerchant ? [{ path: '/orders', label: 'Mis Pedidos' }] : []),
    ...(isMerchant
      ? [
          { path: '/dashboard', label: 'Dashboard' },
          { path: '/admin', label: 'Admin' },
        ]
      : []),
  ];

  const handleNavLinkClick = () => {
    setMobileMenuOpen(false);
  };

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
              E-commerce Junior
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
              <div className="flex items-center gap-2 hidden md:flex">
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

            {/* Mobile menu button */}
            <button
              type="button"
              className="md:hidden p-2 rounded-lg text-[var(--color-text-muted)] hover:text-[var(--color-text)] hover:bg-[var(--color-border)] transition-colors"
              onClick={() => setMobileMenuOpen(true)}
              aria-label="Abrir menú de navegación"
              aria-expanded={mobileMenuOpen}
              aria-controls="mobile-menu-drawer"
            >
              <svg
                className="w-6 h-6"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
                aria-hidden="true"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M4 6h16M4 12h16M4 18h16"
                />
              </svg>
            </button>
          </div>
        </div>
      </nav>

      {/* Cart Drawer */}
      <Drawer isOpen={cartOpen} onClose={closeCart} title="Carrito" position="right" size="lg">
        <CartDrawerContent onClose={closeCart} />
      </Drawer>

      {/* Mobile Navigation Drawer */}
      <Drawer
        id="mobile-menu-drawer"
        isOpen={mobileMenuOpen}
        onClose={() => setMobileMenuOpen(false)}
        title="Navegación"
        position="left"
        size="md"
        closeOnOverlayClick={true}
        closeOnEscape={true}
      >
        <div className="space-y-2">
          {navLinks.map(link => (
            <Link
              key={link.path}
              to={link.path}
              onClick={handleNavLinkClick}
              className={`block px-3 py-2 rounded-lg text-base font-medium transition-colors ${
                location.pathname === link.path
                  ? 'bg-[var(--color-primary)] text-white'
                  : 'text-[var(--color-text-muted)] hover:text-[var(--color-text)] hover:bg-[var(--color-border)]'
              }`}
            >
              {link.label}
            </Link>
          ))}
          {!isAuthenticated && (
            <div className="pt-4 border-t border-[var(--color-border)] space-y-2">
              <Link
                to="/login"
                onClick={handleNavLinkClick}
                className="block px-3 py-2 rounded-lg text-base font-medium text-[var(--color-text-muted)] hover:text-[var(--color-text)] hover:bg-[var(--color-border)] transition-colors"
              >
                Iniciar sesión
              </Link>
              <Link
                to="/register"
                onClick={handleNavLinkClick}
                className="block px-3 py-2 rounded-lg text-base font-medium text-white bg-[var(--color-primary)] hover:bg-[var(--color-primary-hover)] transition-colors text-center"
              >
                Registrarse
              </Link>
            </div>
          )}
        </div>
      </Drawer>
    </header>
  );
}
