import { forwardRef, type HTMLAttributes } from 'react';

interface SpinnerProps extends HTMLAttributes<HTMLDivElement> {
  size?: 'sm' | 'md' | 'lg';
}

export const Spinner = forwardRef<HTMLDivElement, SpinnerProps>(
  ({ className = '', size = 'md', ...props }, ref) => {
    const sizes = {
      sm: 'w-4 h-4 border-2',
      md: 'w-6 h-6 border-2',
      lg: 'w-8 h-8 border-3',
    };

    return (
      <div
        ref={ref}
        className={`
          inline-block rounded-full border-[var(--color-border)]
          border-t-[var(--color-primary)]
          animate-spin
          ${sizes[size]} ${className}
        `}
        role="status"
        aria-label="Cargando"
        {...props}
      >
        <span className="sr-only">Cargando...</span>
      </div>
    );
  }
);
Spinner.displayName = 'Spinner';
