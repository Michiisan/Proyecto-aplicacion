import { forwardRef } from 'react';
import { formatCurrency } from '@/utils/format';

interface KPICardProps {
  label: string;
  value: number | string;
  trend?: {
    value: number;
    label: string;
    isPositive: boolean;
  };
  format?: 'currency' | 'number' | 'percent' | 'raw';
  isLoading?: boolean;
  className?: string;
}

export const KPICard = forwardRef<HTMLDivElement, KPICardProps>(
  ({ label, value, trend, format = 'number', isLoading = false, className = '' }, ref) => {
    const formatValue = (val: number | string): string => {
      if (typeof val === 'string') return val;
      switch (format) {
        case 'currency':
          return formatCurrency(val);
        case 'percent':
          return `${val.toFixed(1)}%`;
        case 'number':
          return val.toLocaleString('es-ES');
        default:
          return String(val);
      }
    };

    const displayValue = isLoading ? '—' : formatValue(value);

    return (
      <div
        ref={ref}
        className={`bg-white rounded-lg border border-gray-200 p-6 transition-shadow hover:shadow-md ${className}`}
        role="region"
        aria-label={label}
      >
        <div className="flex items-start justify-between">
          <div>
            <p className="text-sm font-medium text-gray-500 truncate">{label}</p>
            <p className="mt-2 text-3xl font-bold text-gray-900 tabular-nums">
              {isLoading ? (
                <span className="animate-pulse bg-gray-200 h-8 w-24 inline-block rounded" />
              ) : (
                displayValue
              )}
            </p>
            {trend && !isLoading && (
              <div className="mt-2 flex items-center gap-1">
                <span
                  className={`text-sm font-medium ${
                    trend.isPositive ? 'text-green-600' : 'text-red-600'
                  }`}
                >
                  {trend.isPositive ? '↑' : '↓'} {Math.abs(trend.value).toFixed(1)}%
                </span>
                <span className="text-sm text-gray-500">{trend.label}</span>
              </div>
            )}
          </div>
          <div className="p-3 bg-gray-50 rounded-lg text-gray-400">
            <svg
              className="w-6 h-6"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
              aria-hidden="true"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"
              />
            </svg>
          </div>
        </div>
      </div>
    );
  }
);

KPICard.displayName = 'KPICard';
