import { useEffect } from 'react';
import { useToast } from '@/components/ui/ToastContext';

export function PWARegistration() {
  const { showToast } = useToast();

  // Register service worker
  useEffect(() => {
    if ('serviceWorker' in navigator) {
      navigator.serviceWorker
        .register('/sw.js', { scope: '/' })
        .then(reg => {
          console.log('SW registered:', reg);

          // Check for updates periodically
          const interval = setInterval(
            () => {
              reg.update();
            },
            60 * 60 * 1000
          );

          // Listen for updates
          reg.addEventListener('updatefound', () => {
            const newWorker = reg.installing;
            if (newWorker) {
              newWorker.addEventListener('statechange', () => {
                if (newWorker.state === 'installed' && navigator.serviceWorker.controller) {
                  showToast({
                    type: 'info',
                    title: 'Nueva versión disponible',
                    message: 'Haz clic para actualizar',
                    duration: 0,
                    action: {
                      label: 'Actualizar',
                      onClick: () => {
                        newWorker.postMessage({ type: 'SKIP_WAITING' });
                        window.location.reload();
                      },
                    },
                  });
                }
              });
            }
          });

          return () => clearInterval(interval);
        })
        .catch(error => {
          console.error('SW registration failed:', error);
        });
    }
  }, [showToast]);

  // Listen for controller change (new SW activated)
  useEffect(() => {
    if ('serviceWorker' in navigator) {
      navigator.serviceWorker.addEventListener('controllerchange', () => {
        showToast({
          type: 'success',
          title: 'App actualizada',
          message: 'La nueva versión está activa',
          duration: 3000,
        });
      });

      // Check if page is already controlled by SW (offline ready)
      // DISABLED: User wants online-only experience without offline toast
      // if (navigator.serviceWorker.controller) {
      //   showToast({
      //     type: 'success',
      //     title: 'Listo para uso offline',
      //     message: 'La app funciona sin conexión',
      //     duration: 5000,
      //   });
      // }
    }
  }, [showToast]);

  // Listen for beforeinstallprompt event
  useEffect(() => {
    const handleBeforeInstallPrompt = (e: BeforeInstallPromptEvent) => {
      e.preventDefault();
      window.deferredPrompt = e;
      showToast({
        type: 'info',
        title: 'Instalar E-Analytics',
        message: 'Añade esta app a tu pantalla de inicio',
        duration: 0,
        action: {
          label: 'Instalar',
          onClick: async () => {
            if (window.deferredPrompt) {
              window.deferredPrompt.prompt();
              const { outcome } = await window.deferredPrompt.userChoice;
              if (outcome === 'accepted') {
                showToast({ type: 'success', title: 'Instalado correctamente' });
              }
              window.deferredPrompt = null;
            }
          },
        },
      });
    };

    window.addEventListener('beforeinstallprompt', handleBeforeInstallPrompt as EventListener);

    return () => {
      window.removeEventListener('beforeinstallprompt', handleBeforeInstallPrompt as EventListener);
    };
  }, [showToast]);

  return null;
}

declare global {
  interface Window {
    deferredPrompt: BeforeInstallPromptEvent | null;
  }

  interface BeforeInstallPromptEvent extends Event {
    prompt(): Promise<void>;
    userChoice: Promise<{ outcome: 'accepted' | 'dismissed'; platform: string }>;
  }
}
