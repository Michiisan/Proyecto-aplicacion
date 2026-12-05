import { Outlet, useLocation } from 'react-router-dom';
import { Header } from './Header';
import { Footer } from './Footer';

export function Layout() {
  const location = useLocation();

  const isCheckoutPage = location.pathname.startsWith('/checkout');
  const isAdminPage = location.pathname.startsWith('/admin');
  const isLoginPage = location.pathname === '/login';

  return (
    <div className="min-h-screen bg-[var(--color-surface)] text-[var(--color-text)] flex flex-col">
      {!isAdminPage && !isLoginPage && <Header />}

      <main className="flex-1 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 w-full">
        <Outlet />
      </main>

      {!isAdminPage && !isLoginPage && !isCheckoutPage && <Footer />}
    </div>
  );
}

export default Layout;
