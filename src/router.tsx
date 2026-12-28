import { createBrowserRouter, Navigate } from 'react-router-dom';
import { useAuthStore } from '@/stores/authStore';
import { Suspense, lazy } from 'react';
import Layout from './components/layout/Layout';
import { Home } from './pages/Home';
import { Cart } from './pages/Cart';
import { Login } from './pages/Login';
import { Register } from './pages/Register';
import { AdminLayout } from './components/admin/AdminLayout';
import { ProtectedMerchantRoute } from './components/auth/ProtectedMerchantRoute';

// Lazy load heavy pages for code splitting (named exports)
const Checkout = lazy(() => import('./pages/Checkout').then(m => ({ default: m.Checkout })));
const CheckoutSuccess = lazy(() =>
  import('./pages/CheckoutSuccess').then(m => ({ default: m.CheckoutSuccess }))
);
const AdminProducts = lazy(() =>
  import('./pages/AdminProducts').then(m => ({ default: m.AdminProducts }))
);
const AdminOrders = lazy(() =>
  import('./pages/AdminOrders').then(m => ({ default: m.AdminOrders }))
);
const Dashboard = lazy(() => import('./pages/Dashboard').then(m => ({ default: m.Dashboard })));
const ProductDetail = lazy(() =>
  import('./pages/ProductDetail').then(m => ({ default: m.ProductDetail }))
);
const OrderHistory = lazy(() =>
  import('./pages/customer/OrderHistory').then(m => ({ default: m.OrderHistory }))
);

// Suspense fallback component
function PageLoading() {
  return (
    <div className="min-h-screen flex items-center justify-center">
      <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-[var(--color-primary)]" />
    </div>
  );
}

// Public route wrapper (redirects authenticated users away from login)
function PublicRoute({ children }: { children: React.ReactNode }) {
  const { user, profile, loading } = useAuthStore();

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-[var(--color-primary)]" />
      </div>
    );
  }

  if (user) {
    // Redirect based on user role: merchants to admin, clients to home
    const redirectTo = profile?.role === 'merchant' ? '/admin' : '/';
    return <Navigate to={redirectTo} replace />;
  }

  return <>{children}</>;
}

// Factory function to create router (called after auth initialization)
export function createRouter() {
  return createBrowserRouter([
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
          element: (
            <Suspense fallback={<PageLoading />}>
              <Checkout />
            </Suspense>
          ),
        },
        {
          path: 'checkout/success',
          element: (
            <Suspense fallback={<PageLoading />}>
              <CheckoutSuccess />
            </Suspense>
          ),
        },
        {
          path: 'product/:id',
          element: (
            <Suspense fallback={<PageLoading />}>
              <ProductDetail />
            </Suspense>
          ),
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
        {
          path: 'dashboard',
          element: <Navigate to="/admin/dashboard" replace />,
        },
        {
          path: 'orders',
          element: (
            <Suspense fallback={<PageLoading />}>
              <OrderHistory />
            </Suspense>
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
            <Suspense fallback={<PageLoading />}>
              <AdminLayout>
                <AdminProducts />
              </AdminLayout>
            </Suspense>
          ),
        },
        {
          path: 'orders',
          element: (
            <Suspense fallback={<PageLoading />}>
              <AdminLayout>
                <AdminOrders />
              </AdminLayout>
            </Suspense>
          ),
        },
        {
          path: 'dashboard',
          element: (
            <Suspense fallback={<PageLoading />}>
              <AdminLayout>
                <Dashboard />
              </AdminLayout>
            </Suspense>
          ),
        },
      ],
    },
  ]);
}
