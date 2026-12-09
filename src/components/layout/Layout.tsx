import { useEffect } from 'react';
import { Outlet, useLocation } from 'react-router-dom';
import { Header } from './Header';
import { Footer } from './Footer';
import { PWARegistration } from '@/components/pwa/PWARegistration';

const SEO_DEFAULTS = {
  title: 'E-Analytics — E-commerce Dashboard & Analytics',
  description:
    'Panel de administración y analíticas para tu tienda online. Gestiona productos, órdenes y métricas en tiempo real.',
  ogType: 'website',
  ogImage: '/og-image.png',
  twitterCard: 'summary_large_image',
};

const PAGE_META: Record<string, Partial<typeof SEO_DEFAULTS> & { title?: string }> = {
  '/': {
    title: 'E-Analytics — Tu Dashboard de E-commerce',
    description:
      'Dashboard profesional para gestionar tu tienda online. Analíticas en tiempo real, gestión de productos y órdenes.',
  },
  '/cart': {
    title: 'Carrito — E-Analytics',
    description: 'Revisa y gestiona tu carrito de compras.',
  },
  '/checkout': {
    title: 'Checkout — E-Analytics',
    description: 'Completa tu compra de forma segura.',
  },
  '/checkout/success': {
    title: 'Pedido Confirmado — E-Analytics',
    description: 'Tu pedido ha sido procesado correctamente.',
  },
  '/login': {
    title: 'Iniciar Sesión — E-Analytics',
    description: 'Accede a tu cuenta de E-Analytics.',
  },
  '/register': {
    title: 'Registrarse — E-Analytics',
    description: 'Crea tu cuenta en E-Analytics.',
  },
  '/admin': {
    title: 'Panel de Administración — E-Analytics',
    description: 'Gestiona productos, órdenes y métricas de tu tienda.',
  },
  '/admin/products': {
    title: 'Productos — Admin E-Analytics',
    description: 'Catálogo de productos: crear, editar, archivar y eliminar.',
  },
  '/admin/orders': {
    title: 'Órdenes — Admin E-Analytics',
    description: 'Gestión de órdenes y estados de envío.',
  },
  '/admin/dashboard': {
    title: 'Dashboard — Admin E-Analytics',
    description: 'Métricas y analíticas en tiempo real de tu tienda.',
  },
  '/orders': {
    title: 'Mis Pedidos — E-Analytics',
    description: 'Historial de tus compras y estado de envíos.',
  },
};

function updateMetaTags(pathname: string) {
  let meta = PAGE_META[pathname];

  if (!meta) {
    if (pathname.startsWith('/product/')) {
      meta = {
        title: 'Producto — E-Analytics',
        description: 'Detalles del producto y compra.',
      };
    }
  }

  const finalMeta = { ...SEO_DEFAULTS, ...meta };
  const fullTitle = finalMeta.title || SEO_DEFAULTS.title;

  document.title = fullTitle;

  const updateOrCreateMeta = (name: string, content: string, property = false) => {
    const selector = property ? `meta[property="${name}"]` : `meta[name="${name}"]`;
    let tag = document.querySelector<HTMLMetaElement>(selector);
    if (!tag) {
      tag = document.createElement('meta');
      if (property) {
        tag.setAttribute('property', name);
      } else {
        tag.setAttribute('name', name);
      }
      document.head.appendChild(tag);
    }
    tag.setAttribute('content', content);
  };

  updateOrCreateMeta('description', finalMeta.description);
  updateOrCreateMeta('og:title', fullTitle, true);
  updateOrCreateMeta('og:description', finalMeta.description, true);
  updateOrCreateMeta('og:type', finalMeta.ogType, true);
  updateOrCreateMeta('og:image', finalMeta.ogImage, true);
  updateOrCreateMeta('twitter:card', finalMeta.twitterCard, true);
  updateOrCreateMeta('twitter:title', fullTitle, true);
  updateOrCreateMeta('twitter:description', finalMeta.description, true);
}

export function Layout() {
  const location = useLocation();

  useEffect(() => {
    updateMetaTags(location.pathname);
  }, [location.pathname]);

  const isCheckoutPage = location.pathname.startsWith('/checkout');
  const isAdminPage = location.pathname.startsWith('/admin');
  const isLoginPage = location.pathname === '/login';

  return (
    <div className="min-h-screen bg-[var(--color-surface)] text-[var(--color-text)] flex flex-col">
      <PWARegistration />
      {!isAdminPage && !isLoginPage && <Header />}

      <main className="flex-1 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 w-full">
        <Outlet />
      </main>

      {!isAdminPage && !isLoginPage && !isCheckoutPage && <Footer />}
    </div>
  );
}

export default Layout;
