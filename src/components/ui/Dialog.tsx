import {
  forwardRef,
  type HTMLAttributes,
  useEffect,
  useCallback,
  useState,
  type ReactElement,
  type ReactNode,
  cloneElement,
} from 'react';
import { createPortal } from 'react-dom';

interface DialogProps extends Omit<HTMLAttributes<HTMLDivElement>, 'children'> {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  children:
    ReactNode | ((props: { open: boolean; onOpenChange: (open: boolean) => void }) => ReactNode);
}

interface DialogContentProps extends HTMLAttributes<HTMLDivElement> {
  children: ReactNode;
  className?: string;
}

interface DialogHeaderProps extends HTMLAttributes<HTMLDivElement> {
  children: ReactNode;
  className?: string;
}

interface DialogTitleProps extends HTMLAttributes<HTMLHeadingElement> {
  children: ReactNode;
  className?: string;
}

interface DialogTriggerProps extends HTMLAttributes<HTMLButtonElement> {
  children: ReactElement;
  asChild?: boolean;
}

export const Dialog = forwardRef<HTMLDivElement, DialogProps>(
  ({ open, onOpenChange, children, ...props }, ref) => {
    return (
      <div ref={ref} {...props}>
        {typeof children === 'function' ? children({ open, onOpenChange }) : children}
      </div>
    );
  }
);
Dialog.displayName = 'Dialog';

export const DialogTrigger = forwardRef<HTMLButtonElement, DialogTriggerProps>(
  ({ children, asChild = false, ...props }, ref) => {
    if (asChild && children) {
      return (
        <button ref={ref} {...props}>
          {cloneElement(children as ReactElement, props)}
        </button>
      );
    }

    return (
      <button ref={ref} {...props}>
        {children}
      </button>
    );
  }
);
DialogTrigger.displayName = 'DialogTrigger';

export const DialogContent = forwardRef<HTMLDivElement, DialogContentProps>(
  ({ children, className = '', ...props }, ref) => {
    const [isMounted, setIsMounted] = useState(false);

    useEffect(() => {
      setIsMounted(true);
      document.body.style.overflow = 'hidden';
      return () => {
        document.body.style.overflow = 'unset';
      };
    }, []);

    const handleKeyDown = useCallback((e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        // The parent should handle closing via onOpenChange
      }
    }, []);

    useEffect(() => {
      document.addEventListener('keydown', handleKeyDown);
      return () => document.removeEventListener('keydown', handleKeyDown);
    }, [handleKeyDown]);

    if (!isMounted) return null;

    const content = (
      <div
        className="fixed inset-0 z-50 overflow-y-auto"
        role="dialog"
        aria-modal="true"
        {...props}
      >
        <div className="flex min-h-full items-center justify-center p-4">
          <div
            className="fixed inset-0 bg-black/50 transition-opacity"
            aria-hidden="true"
            onClick={() => {}} // Parent handles close
          />
          <div
            ref={ref}
            className={`
              relative w-full max-w-lg bg-[var(--color-surface)] rounded-lg shadow-xl
              transform transition-all animate-fade-in
              ${className}
            `}
          >
            <div className="p-6">{children}</div>
          </div>
        </div>
      </div>
    );

    if (typeof window === 'undefined') {
      return content;
    }

    return createPortal(content, document.body);
  }
);
DialogContent.displayName = 'DialogContent';

export const DialogHeader = forwardRef<HTMLDivElement, DialogHeaderProps>(
  ({ children, className = '', ...props }, ref) => (
    <div ref={ref} className={`flex flex-col space-y-1.5 ${className}`} {...props}>
      {children}
    </div>
  )
);
DialogHeader.displayName = 'DialogHeader';

export const DialogTitle = forwardRef<HTMLHeadingElement, DialogTitleProps>(
  ({ children, className = '', ...props }, ref) => (
    <h2
      ref={ref}
      className={`text-lg font-semibold text-[var(--color-text)] ${className}`}
      {...props}
    >
      {children}
    </h2>
  )
);
DialogTitle.displayName = 'DialogTitle';
