import { forwardRef, type HTMLAttributes, useEffect, useCallback } from 'react';
import { createPortal } from 'react-dom';

interface DrawerProps extends HTMLAttributes<HTMLDivElement> {
  isOpen: boolean;
  onClose: () => void;
  title?: string;
  description?: string;
  position?: 'left' | 'right' | 'top' | 'bottom';
  size?: 'sm' | 'md' | 'lg' | 'full';
  closeOnOverlayClick?: boolean;
  closeOnEscape?: boolean;
}

export const Drawer = forwardRef<HTMLDivElement, DrawerProps>(
  (
    {
      className = '',
      isOpen,
      onClose,
      title,
      description,
      position = 'right',
      size = 'md',
      closeOnOverlayClick = true,
      closeOnEscape = true,
      children,
      ...props
    },
    ref
  ) => {
    const positions = {
      left: 'left-0',
      right: 'right-0',
      top: 'top-0',
      bottom: 'bottom-0',
    };

    const sizes = {
      sm: position === 'top' || position === 'bottom' ? 'h-64' : 'w-64',
      md: position === 'top' || position === 'bottom' ? 'h-96' : 'w-96',
      lg: position === 'top' || position === 'bottom' ? 'h-[70vh]' : 'w-[70vw]',
      full: position === 'top' || position === 'bottom' ? 'h-full' : 'w-full',
    };

    const flexDirection = position === 'top' || position === 'bottom' ? 'flex-col' : 'flex-row';

    const handleKeyDown = useCallback(
      (e: KeyboardEvent) => {
        if (e.key === 'Escape' && closeOnEscape) {
          onClose();
        }
      },
      [closeOnEscape, onClose]
    );

    useEffect(() => {
      if (!isOpen) return;
      document.addEventListener('keydown', handleKeyDown);
      document.body.style.overflow = 'hidden';
      return () => {
        document.removeEventListener('keydown', handleKeyDown);
        document.body.style.overflow = 'unset';
      };
    }, [isOpen, handleKeyDown]);

    if (!isOpen) return null;

    const drawerContent = (
      <div
        className="fixed inset-0 z-50 overflow-hidden"
        role="dialog"
        aria-modal="true"
        aria-labelledby={title ? 'drawer-title' : undefined}
        aria-describedby={description ? 'drawer-description' : undefined}
      >
        <div
          className="fixed inset-0 bg-black/30 transition-opacity"
          aria-hidden="true"
          onClick={closeOnOverlayClick ? onClose : undefined}
        />
        <div
          ref={ref}
          className={`
            fixed ${positions[position]} ${sizes[size]} ${flexDirection}
            bg-[var(--color-surface)] shadow-xl
            transform transition-transform duration-300 ease-out animate-slide-in
            flex flex-col ${className}
          `}
          {...props}
        >
          {(title || description) && (
            <div className="flex items-start justify-between p-4 border-b border-[var(--color-border)] flex-shrink-0">
              <div>
                {title && (
                  <h2 id="drawer-title" className="text-lg font-semibold text-[var(--color-text)]">
                    {title}
                  </h2>
                )}
                {description && (
                  <p
                    id="drawer-description"
                    className="mt-1 text-sm text-[var(--color-text-muted)]"
                  >
                    {description}
                  </p>
                )}
              </div>
              <button
                onClick={onClose}
                className="p-1 rounded-md text-[var(--color-text-muted)] hover:text-[var(--color-text)] hover:bg-[var(--color-border)] transition-colors flex-shrink-0"
                aria-label="Cerrar panel lateral"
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
                    d="M6 18L18 6M6 6l12 12"
                  />
                </svg>
              </button>
            </div>
          )}
          <div className="flex-1 overflow-y-auto p-4">{children}</div>
        </div>
      </div>
    );

    if (typeof window === 'undefined') {
      return drawerContent;
    }

    return createPortal(drawerContent, document.body);
  }
);
Drawer.displayName = 'Drawer';
