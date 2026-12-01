import { forwardRef, type InputHTMLAttributes } from 'react';

interface SliderProps extends Omit<
  InputHTMLAttributes<HTMLInputElement>,
  'type' | 'value' | 'onChange'
> {
  label?: string;
  min: number;
  max: number;
  step?: number;
  value: number | [number, number];
  onChange: (value: number | [number, number]) => void;
  showValues?: boolean;
}

export const Slider = forwardRef<HTMLInputElement, SliderProps>(
  (
    { className = '', label, min, max, step = 1, value, onChange, showValues = true, id, ...props },
    ref
  ) => {
    const sliderId = id || label?.toLowerCase().replace(/\s+/g, '-');
    const isRange = Array.isArray(value);

    const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
      const newValue = isRange
        ? (e.target.value.split(',').map(Number) as [number, number])
        : Number(e.target.value);
      onChange(newValue);
    };

    return (
      <div className="w-full">
        {label && (
          <div className="flex justify-between mb-2">
            <label
              htmlFor={sliderId}
              className="block text-sm font-medium text-[var(--color-text)]"
            >
              {label}
            </label>
            {showValues && (
              <span className="text-sm text-[var(--color-text-muted)] font-mono">
                {isRange ? `${value[0]} - ${value[1]}` : value}
              </span>
            )}
          </div>
        )}
        <input
          ref={ref}
          id={sliderId}
          type="range"
          min={min}
          max={max}
          step={step}
          value={isRange ? value.join(',') : value}
          onChange={handleChange}
          className={`
            w-full h-2 bg-[var(--color-border)] rounded-lg appearance-none cursor-pointer
            [&::-webkit-slider-thumb]:appearance-none
            [&::-webkit-slider-thumb]:w-5
            [&::-webkit-slider-thumb]:h-5
            [&::-webkit-slider-thumb]:rounded-full
            [&::-webkit-slider-thumb]:bg-[var(--color-primary)]
            [&::-webkit-slider-thumb]:border-2
            [&::-webkit-slider-thumb]:border-white
            [&::-webkit-slider-thumb]:shadow-md
            [&::-webkit-slider-thumb]:transition-all
            [&::-webkit-slider-thumb]:hover:scale-110
            focus:outline-none
            focus:ring-2
            focus:ring-[var(--color-primary)]
            focus:ring-offset-2
            focus:ring-offset-[var(--color-surface)]
            disabled:opacity-50
            disabled:cursor-not-allowed
            ${className}
          `}
          {...props}
        />
        <div className="flex justify-between text-xs text-[var(--color-text-muted)] mt-1 font-mono">
          <span>{min}</span>
          <span>{max}</span>
        </div>
      </div>
    );
  }
);
Slider.displayName = 'Slider';
