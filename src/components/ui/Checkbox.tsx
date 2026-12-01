import { forwardRef, type InputHTMLAttributes } from 'react';

interface CheckboxProps extends InputHTMLAttributes<HTMLInputElement> {
  label: string;
  error?: string;
}

export const Checkbox = forwardRef<HTMLInputElement, CheckboxProps>(
  ({ label, error, className = '', id, ...props }, ref) => {
    const checkboxId = id || label.toLowerCase().replace(/\s+/g, '-');

    return (
      <div className="w-full">
        <div className="flex items-start">
          <div className="flex items-center h-5">
            <input
              ref={ref}
              type="checkbox"
              id={checkboxId}
              className={`
                h-4 w-4 rounded border-gray-300 text-primary-600
                focus:ring-2 focus:ring-primary-500 focus:ring-offset-2
                disabled:opacity-50 disabled:cursor-not-allowed
                transition-colors duration-150
                ${error ? 'border-red-500' : ''}
                ${className}
              `}
              {...props}
            />
          </div>
          <div className="ml-3 text-sm">
            <label
              htmlFor={checkboxId}
              className={`
                font-medium cursor-pointer select-none
                ${props.disabled ? 'text-gray-400 cursor-not-allowed' : 'text-gray-700'}
              `}
            >
              {label}
            </label>
            {error && <p className="text-red-600">{error}</p>}
          </div>
        </div>
      </div>
    );
  }
);

Checkbox.displayName = 'Checkbox';
