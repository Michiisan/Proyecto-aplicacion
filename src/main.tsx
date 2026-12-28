import { StrictMode, useEffect, useState } from 'react';
import { createRoot } from 'react-dom/client';
import { initializeAuth, useAuthStore } from './stores/authStore';
import { trackPageView } from './services/analytics';
import App from './App';
import './style.css';

// Track page views on route changes
let lastPath = window.location.pathname;
const observer = new MutationObserver(() => {
  const currentPath = window.location.pathname;
  if (currentPath !== lastPath) {
    lastPath = currentPath;
    trackPageView(currentPath);
  }
});
observer.observe(document.body, { childList: true, subtree: true });

// Initial page view
trackPageView(window.location.pathname);

// Auth initialization wrapper - ensures auth is fully restored before router mounts
function AuthInit({ children }: { children: React.ReactNode }) {
  const [authReady, setAuthReady] = useState(false);
  const loading = useAuthStore(state => state.loading);

  useEffect(() => {
    let mounted = true;
    initializeAuth().then(() => {
      if (mounted) setAuthReady(true);
    });
    return () => {
      mounted = false;
    };
  }, []);

  // Wait for both initialization to complete AND loading to be false
  if (!authReady || loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-50">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-[var(--color-primary)]" />
      </div>
    );
  }

  return <>{children}</>;
}

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <AuthInit>
      <App />
    </AuthInit>
  </StrictMode>
);
