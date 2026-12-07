import { forwardRef, type InputHTMLAttributes, useEffect, useState, useRef } from 'react';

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

    // Animated progress fill
    const [animatedProgress, setAnimatedProgress] = useState<number>(0);
    const [animatedProgressEnd, setAnimatedProgressEnd] = useState<number>(0);

    // Thumb bounce animation trigger
    const [shouldBounce, setShouldBounce] = useState<boolean>(false);
    const prevValueRef = useRef<number | [number, number]>(value);

    const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
      const newValue = isRange
        ? (e.target.value.split(',').map(Number) as [number, number])
        : Number(e.target.value);
      onChange(newValue);
    };

    // Animate progress fill when value changes
    useEffect(() => {
      if (isRange) {
        const startPct = ((value[0] - min) / (max - min)) * 100;
        const endPct = ((value[1] - min) / (max - min)) * 100;
        setAnimatedProgress(startPct);
        setAnimatedProgressEnd(endPct);
      } else {
        const pct = ((value - min) / (max - min)) * 100;
        setAnimatedProgress(pct);
      }
    }, [value, min, max, isRange]);

    // Trigger thumb bounce when value changes (not on initial render)
    useEffect(() => {
      const prev = prevValueRef.current;
      const curr = value;
      const hasChanged = isRange
        ? (prev as [number, number])[0] !== (curr as [number, number])[0] ||
          (prev as [number, number])[1] !== (curr as [number, number])[1]
        : prev !== curr;

      if (hasChanged && prev !== undefined) {
        setShouldBounce(true);
        // Reset after animation completes
        setTimeout(() => setShouldBounce(false), 400);
      }
      prevValueRef.current = value;
    }, [value, isRange]);

    // Calculate progress for CSS variable
    const progressStyle = isRange
      ? { '--progress-start': `${animatedProgress}%`, '--progress-end': `${animatedProgressEnd}%` }
      : { '--progress': `${animatedProgress}%` };

    return (
      <div className="w-full relative">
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
        <div
          className="relative h-2 bg-[var(--color-border)] rounded-lg overflow-hidden"
          style={progressStyle as React.CSSProperties}
        >
          {/* Animated progress fill */}
          <div
            className="absolute top-0 bottom-0 bg-[var(--color-primary)] rounded-lg transition-all duration-500 ease-out"
            style={{
              ...(isRange
                ? { left: 'var(--progress-start)', right: `calc(100% - var(--progress-end))` }
                : { width: 'var(--progress)' }),
            }}
          />
          {/* Subtle shimmer animation on track */}
          <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/10 to-transparent animate-shimmer" />
          <input
            ref={ref}
            id={sliderId}
            type="range"
            min={min}
            max={max}
            step={step}
            value={isRange ? value.join(',') : value}
            onChange={handleChange}
            data-bounce={shouldBounce ? 'true' : 'false'}
            className={`
              relative w-full h-2 bg-transparent appearance-none cursor-pointer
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
              [&::-webkit-slider-thumb]:active:scale-120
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
        </div>
        <div className="flex justify-between text-xs text-[var(--color-text-muted)] mt-1 font-mono">
          <span>{min}</span>
          <span>{max}</span>
        </div>
      </div>
    );
  }
);
Slider.displayName = 'Slider';
