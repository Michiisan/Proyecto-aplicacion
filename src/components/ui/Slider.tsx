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

export const Slider = forwardRef<HTMLDivElement, SliderProps>(
  (
    { className = '', label, min, max, step = 1, value, onChange, showValues = true, id, ...props },
    ref
  ) => {
    const sliderId = id || label?.toLowerCase().replace(/\s+/g, '-');
    const isRange = Array.isArray(value);

    // Animated progress fill
    const [animatedMin, setAnimatedMin] = useState<number>(0);
    const [animatedMax, setAnimatedMax] = useState<number>(100);

    // Thumb bounce animation triggers
    const [bounceMin, setBounceMin] = useState<boolean>(false);
    const [bounceMax, setBounceMax] = useState<boolean>(false);
    const prevValueRef = useRef<number | [number, number]>(value);

    const handleMinChange = (e: React.ChangeEvent<HTMLInputElement>) => {
      const newVal = Number(e.target.value);
      const currentMax = isRange ? value[1] : max;
      const clamped = Math.min(newVal, currentMax - step);
      onChange(isRange ? [clamped, currentMax] : clamped);
    };

    const handleMaxChange = (e: React.ChangeEvent<HTMLInputElement>) => {
      const newVal = Number(e.target.value);
      const currentMin = isRange ? value[0] : min;
      const clamped = Math.max(newVal, currentMin + step);
      onChange(isRange ? [currentMin, clamped] : clamped);
    };

    // Animate progress fill when value changes
    useEffect(() => {
      const getPercent = (val: number) => ((val - min) / (max - min)) * 100;
      if (isRange) {
        setAnimatedMin(getPercent(value[0]));
        setAnimatedMax(getPercent(value[1]));
      } else {
        setAnimatedMin(getPercent(value));
        setAnimatedMax(100);
      }
    }, [value, min, max, isRange]);

    // Trigger thumb bounce when value changes (not on initial render)
    useEffect(() => {
      const prev = prevValueRef.current;
      const curr = value;

      if (isRange) {
        const prevArr = prev as [number, number];
        const currArr = curr as [number, number];
        if (prev !== undefined) {
          if (prevArr[0] !== currArr[0]) {
            setBounceMin(true);
            setTimeout(() => setBounceMin(false), 400);
          }
          if (prevArr[1] !== currArr[1]) {
            setBounceMax(true);
            setTimeout(() => setBounceMax(false), 400);
          }
        }
      } else if (prev !== curr && prev !== undefined) {
        setBounceMin(true);
        setTimeout(() => setBounceMin(false), 400);
      }
      prevValueRef.current = value;
    }, [value, isRange]);

    const minPercent = animatedMin;
    const maxPercent = isRange ? animatedMax : 100;

    return (
      <div ref={ref} className={`w-full relative ${className}`} {...props}>
        {label && (
          <div className="flex justify-between mb-2">
            <label
              htmlFor={`${sliderId}-min`}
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
        <div className="relative">
          {/* Track container */}
          <div className="relative h-2 bg-[var(--color-border)] rounded-lg overflow-hidden">
            {/* Shimmer animation on track */}
            <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/10 to-transparent animate-shimmer" />

            {/* Progress fill between thumbs */}
            <div
              className="absolute top-0 bottom-0 bg-[var(--color-primary)] transition-all duration-500 ease-out"
              style={{
                left: `${minPercent}%`,
                width: `${Math.max(0, maxPercent - minPercent)}%`,
              }}
            />

            {/* Min thumb input */}
            <input
              id={`${sliderId}-min`}
              type="range"
              min={min}
              max={isRange ? value[1] - step : max}
              step={step}
              value={isRange ? value[0] : value}
              onChange={handleMinChange}
              data-bounce={bounceMin ? 'true' : 'false'}
              className={`
                absolute top-1/2 -translate-y-1/2 w-full h-2 bg-transparent appearance-none cursor-pointer pointer-events-none
                [&::-webkit-slider-thumb]:appearance-none
                [&::-webkit-slider-thumb]:pointer-events-auto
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
                [&::-webkit-slider-thumb]:data-[bounce=true]:animate-thumb-bounce
                focus:outline-none
                focus:ring-2
                focus:ring-[var(--color-primary)]
                focus:ring-offset-2
                focus:ring-offset-[var(--color-surface)]
                disabled:opacity-50
                disabled:cursor-not-allowed
              `}
              style={{
                left: 0,
                zIndex: 2,
              }}
            />

            {/* Max thumb input (only for range) */}
            {isRange && (
              <input
                id={`${sliderId}-max`}
                type="range"
                min={value[0] + step}
                max={max}
                step={step}
                value={value[1]}
                onChange={handleMaxChange}
                data-bounce={bounceMax ? 'true' : 'false'}
                className={`
                  absolute top-1/2 -translate-y-1/2 w-full h-2 bg-transparent appearance-none cursor-pointer pointer-events-none
                  [&::-webkit-slider-thumb]:appearance-none
                  [&::-webkit-slider-thumb]:pointer-events-auto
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
                  [&::-webkit-slider-thumb]:data-[bounce=true]:animate-thumb-bounce
                  focus:outline-none
                  focus:ring-2
                  focus:ring-[var(--color-primary)]
                  focus:ring-offset-2
                  focus:ring-offset-[var(--color-surface)]
                  disabled:opacity-50
                  disabled:cursor-not-allowed
                `}
                style={{
                  left: 0,
                  zIndex: 3,
                }}
              />
            )}
          </div>

          {/* Min/Max labels */}
          <div className="flex justify-between text-xs text-[var(--color-text-muted)] mt-1 font-mono">
            <span>{min}</span>
            <span>{max}</span>
          </div>
        </div>
      </div>
    );
  }
);
Slider.displayName = 'Slider';
