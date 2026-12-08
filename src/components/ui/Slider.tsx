import { forwardRef, useCallback, useEffect, useMemo, useRef, useState } from 'react';
import * as SliderPrimitive from '@radix-ui/react-slider';

interface SliderProps {
  className?: string;
  label?: string;
  min: number;
  max: number;
  step?: number;
  value: number | [number, number];
  onChange: (value: number | [number, number]) => void;
  showValues?: boolean;
  formatValue?: (value: number) => string;
  id?: string;
}

const clamp = (n: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, n));

function normalizeRange(
  input: readonly number[] | undefined,
  min: number,
  max: number,
  step: number
): [number, number] {
  const snap = (v: number) => {
    const snapped = Math.round((v - min) / step) * step + min;
    return clamp(snapped, min, max);
  };
  const a = snap(input?.[0] ?? min);
  const b = snap(input?.[1] ?? max);
  return a <= b ? [a, b] : [b, a];
}

export const Slider = forwardRef<HTMLSpanElement, SliderProps>(
  (
    {
      className = '',
      label,
      min,
      max,
      step = 1,
      value,
      onChange,
      showValues = true,
      formatValue,
      id,
      ...props
    },
    ref
  ) => {
    const sliderId = id || label?.toLowerCase().replace(/\s+/g, '-');
    const isRange = Array.isArray(value);

    // Local state as single source of truth for visuals
    const [localValue, setLocalValue] = useState<[number, number]>(() => {
      if (isRange) return value;
      return [value as number, max];
    });

    // Sync local state when controlled value changes
    useEffect(() => {
      if (isRange) {
        setLocalValue(value as [number, number]);
      } else {
        setLocalValue([value as number, max]);
      }
    }, [value, isRange, max]);

    // Thumb bounce animation triggers
    const [bounceMin, setBounceMin] = useState(false);
    const [bounceMax, setBounceMax] = useState(false);

    // Hover/focus states for tooltips
    const [activeThumb, setActiveThumb] = useState<'min' | 'max' | null>(null);
    const [hoveredThumb, setHoveredThumb] = useState<'min' | 'max' | null>(null);

    const prevValueRef = useRef<[number, number]>(localValue);

    const format = formatValue || ((v: number) => `€${v.toLocaleString()}`);

    // Calculate percentages for tooltips and progress fill
    const [leftPct, rightPct] = useMemo(() => {
      const span = Math.max(1, max - min);
      return [((localValue[0] - min) / span) * 100, ((localValue[1] - min) / span) * 100];
    }, [localValue, min, max]);

    // Trigger thumb bounce when value changes (not on initial render)
    useEffect(() => {
      const prev = prevValueRef.current;
      const curr = localValue;

      if (prev !== undefined) {
        if (prev[0] !== curr[0]) {
          setBounceMin(true);
          setTimeout(() => setBounceMin(false), 400);
        }
        if (prev[1] !== curr[1]) {
          setBounceMax(true);
          setTimeout(() => setBounceMax(false), 400);
        }
      }
      prevValueRef.current = curr;
    }, [localValue]);

    const handleChange = useCallback(
      (vals: number[]) => {
        const next = normalizeRange(vals, min, max, step);
        setLocalValue(next);
        onChange(isRange ? next : next[0]);
      },
      [min, max, step, onChange, isRange]
    );

    const handleCommit = useCallback((_vals: number[]) => {
      // Optional: fire onValueCommit for debounced API calls
    }, []);

    const minValue = localValue[0];
    const maxValue = localValue[1];
    const minPercent = leftPct;
    const maxPercent = isRange ? rightPct : 100;

    // Determine which thumb is on top (for z-index when overlapping)
    const leftOnTop = localValue[0] >= max - step;

    return (
      <div className={`w-full relative ${className}`} {...props}>
        {label && (
          <div className="flex justify-between mb-2">
            <label
              id={`${sliderId}-label`}
              className="block text-sm font-medium text-[var(--color-text)]"
            >
              {label}
            </label>
            {showValues && (
              <span className="text-sm text-[var(--color-text-muted)] font-mono">
                {isRange ? `${format(minValue)} - ${format(maxValue)}` : format(minValue)}
              </span>
            )}
          </div>
        )}
        <div className="relative">
          <SliderPrimitive.Root
            ref={ref}
            min={min}
            max={max}
            step={step}
            value={localValue}
            onValueChange={handleChange}
            onValueCommit={handleCommit}
            aria-labelledby={label ? `${sliderId}-label` : undefined}
            className="relative flex w-full select-none touch-none items-center"
          >
            <SliderPrimitive.Track className="relative h-2 w-full grow overflow-hidden rounded-lg bg-[var(--color-border)]">
              {/* Shimmer animation on track */}
              <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/10 to-transparent animate-shimmer" />

              {/* Progress fill between thumbs - gradient */}
              <SliderPrimitive.Range
                className="absolute h-full rounded-lg transition-all duration-500 ease-out shadow-sm"
                style={{
                  left: `${minPercent}%`,
                  width: `${Math.max(0, maxPercent - minPercent)}%`,
                  background:
                    'linear-gradient(90deg, var(--color-primary), var(--color-primary-hover))',
                  boxShadow: '0 0 12px oklch(from var(--color-primary) l c h / 0.3)',
                }}
              />
            </SliderPrimitive.Track>

            {/* Min thumb */}
            <SliderPrimitive.Thumb
              aria-label={`Precio mínimo, valor actual ${format(minValue)}`}
              className={`
                relative block h-5 w-5 rounded-full bg-[var(--color-primary)] border-2 border-white
                shadow-[0_4px_12px_oklch(from_var(--color-primary)_l_c_h_/0.35),_0_0_0_2px_var(--color-surface)]
                transition-all duration-200 ease-out
                focus-visible:outline-none focus-visible:ring-0
                hover:scale-115 hover:shadow-[0_6px_16px_oklch(from_var(--color-primary)_l_c_h_/0.45),_0_0_0_3px_var(--color-surface)]
                active:scale-125
                data-[bounce=true]:animate-thumb-bounce
                data-[active=true]:scale-115 data-[active=true]:shadow-[0_8px_20px_oklch(from_var(--color-primary)_l_c_h_/0.5),_0_0_0_4px_var(--color-primary)]
                disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:scale-100
                ${leftOnTop ? 'z-10' : ''}
              `}
              data-bounce={bounceMin ? 'true' : 'false'}
              data-active={activeThumb === 'min' || hoveredThumb === 'min' ? 'true' : 'false'}
              onMouseEnter={() => setHoveredThumb('min')}
              onMouseLeave={() => setHoveredThumb(null)}
              onFocus={() => setActiveThumb('min')}
              onBlur={() => setActiveThumb(null)}
            />

            {/* Max thumb (only for range) */}
            {isRange && (
              <SliderPrimitive.Thumb
                aria-label={`Precio máximo, valor actual ${format(maxValue)}`}
                className={`
                  relative block h-5 w-5 rounded-full bg-[var(--color-primary)] border-2 border-white
                  shadow-[0_4px_12px_oklch(from_var(--color-primary)_l_c_h_/0.35),_0_0_0_2px_var(--color-surface)]
                  transition-all duration-200 ease-out
                  focus-visible:outline-none focus-visible:ring-0
                  hover:scale-115 hover:shadow-[0_6px_16px_oklch(from_var(--color-primary)_l_c_h_/0.45),_0_0_0_3px_var(--color-surface)]
                  active:scale-125
                  data-[bounce=true]:animate-thumb-bounce
                  data-[active=true]:scale-115 data-[active=true]:shadow-[0_8px_20px_oklch(from_var(--color-primary)_l_c_h_/0.5),_0_0_0_4px_var(--color-primary)]
                  disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:scale-100
                `}
                data-bounce={bounceMax ? 'true' : 'false'}
                data-active={activeThumb === 'max' || hoveredThumb === 'max' ? 'true' : 'false'}
                onMouseEnter={() => setHoveredThumb('max')}
                onMouseLeave={() => setHoveredThumb(null)}
                onFocus={() => setActiveThumb('max')}
                onBlur={() => setActiveThumb(null)}
              />
            )}

            {/* Value tooltips above thumbs */}
            {(activeThumb || hoveredThumb) && (
              <>
                {(activeThumb === 'min' || hoveredThumb === 'min') && (
                  <div
                    className="absolute bottom-full left-1/2 -translate-x-1/2 mb-2 px-2.5 py-1.5 bg-[var(--color-text)] text-[var(--color-surface)] text-xs font-medium rounded-lg shadow-lg whitespace-nowrap animate-fade-in-up z-10 pointer-events-none"
                    style={{ left: `${minPercent}%` }}
                  >
                    {format(minValue)}
                  </div>
                )}
                {isRange && (activeThumb === 'max' || hoveredThumb === 'max') && (
                  <div
                    className="absolute bottom-full left-1/2 -translate-x-1/2 mb-2 px-2.5 py-1.5 bg-[var(--color-text)] text-[var(--color-surface)] text-xs font-medium rounded-lg shadow-lg whitespace-nowrap animate-fade-in-up z-10 pointer-events-none"
                    style={{ left: `${maxPercent}%` }}
                  >
                    {format(maxValue)}
                  </div>
                )}
              </>
            )}
          </SliderPrimitive.Root>

          {/* Min/Max labels */}
          <div className="flex justify-between text-xs text-[var(--color-text-muted)] mt-2 font-mono">
            <span>{format(min)}</span>
            <span>{format(max)}</span>
          </div>
        </div>
      </div>
    );
  }
);
Slider.displayName = 'Slider';
