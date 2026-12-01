import { createBrowserRouter, Navigate } from 'react-router-dom';
import { useAuthStore } from '@/stores/authStore';
import Layout from './components/layout/Layout';
import { Home } from './pages/Home';
import { Cart } from './pages/Cart';
import { Checkout } from './pages/Checkout';
import { CheckoutSuccess } from './pages/CheckoutSuccess';
import { Login } from './pages/Login';
import { Register } from './pages/Register';
import { AdminLayout } from './components/admin/AdminLayout';
import { AdminProducts } from './pages/AdminProducts';
import { AdminOrders } from './pages/AdminOrders';
import { Dashboard } from './pages/Dashboard';
import { ProtectedMerchantRoute } from './components/auth/ProtectedMerchantRoute';

// Public route wrapper (redirects authenticated users away from login)
function PublicRoute({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuthStore();

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-[var(--color-primary)]" />
      </div>
    );
  }

  if (user) {
    return <Navigate to="/admin" replace />;
  }

  return <>{children}</>;
}

export const router = createBrowserRouter([
  {
    path: '/',
    element: <Layout />,
    errorElement: <div>Error loading page</div>,
    children: [
      {
        index: true,
        element: <Home />,
      },
      {
        path: 'cart',
        element: <Cart />,
      },
      {
        path: 'checkout',
        element: <Checkout />,
      },
      {
        path: 'checkout/success',
        element: <CheckoutSuccess />,
      },
      {
        path: 'login',
        element: (
          <PublicRoute>
            <Login />
          </PublicRoute>
        ),
      },
      {
        path: 'register',
        element: (
          <PublicRoute>
            <Register />
          </PublicRoute>
        ),
      },
    ],
  },
  {
    path: '/admin',
    element: <ProtectedMerchantRoute />,
    errorElement: <div>Error loading admin</div>,
    children: [
      {
        index: true,
        element: <Navigate to="/admin/products" replace />,
      },
      {
        path: 'products',
        element: (
          <AdminLayout>
            <AdminProducts />
          </AdminLayout>
        ),
      },
      {
        path: 'orders',
        element: (
          <AdminLayout>
            <AdminOrders />
          </AdminLayout>
        ),
      },
      {
        path: 'dashboard',
        element: (
          <AdminLayout>
            <Dashboard />
          </AdminLayout>
        ),
      },
    ],
  },
]);
