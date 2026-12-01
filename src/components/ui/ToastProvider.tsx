import { useState, useCallback, type ReactNode } from 'react';
import { ToastContext } from './ToastContext';
import { ToastContainer } from './ToastContainer';
import type { Toast, ToastContextValue } from './ToastContext';

export function ToastProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<Toast[]>([]);

  const hideToast = useCallback((id: string) => {
    setToasts(prev => prev.filter(t => t.id !== id));
  }, []);

  const showToast = useCallback(
    (toast: Omit<Toast, 'id'>) => {
      const id = Math.random().toString(36).substr(2, 9);
      const newToast = { ...toast, id };
      setToasts(prev => [...prev, newToast]);

      if (toast.duration !== 0) {
        setTimeout(() => {
          hideToast(id);
        }, toast.duration || 4000);
      }
    },
    [hideToast]
  );

  const value: ToastContextValue = { toasts, showToast, hideToast };

  return (
    <ToastContext.Provider value={value}>
      {children}
      <ToastContainer toasts={toasts} onClose={hideToast} />
    </ToastContext.Provider>
  );
}
