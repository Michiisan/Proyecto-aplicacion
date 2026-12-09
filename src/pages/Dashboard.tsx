import { useState, useCallback, Suspense, lazy } from 'react';
import { useQuery } from '@tanstack/react-query';
import { KPICard } from '@/components/dashboard/KPICard';
import { DateRangePicker } from '@/components/dashboard/DateRangePicker';
import { RecentOrdersTable } from '@/components/dashboard/RecentOrdersTable';
import { Select } from '@/components/ui/Select';
import { ordersApi } from '@/services/api/orders';
import type { DateRange, Order } from '@/types/order';

// Lazy load heavy chart components (Recharts-based) for code splitting
const FunnelChart = lazy(() =>
  import('@/components/dashboard/FunnelChart').then(m => ({ default: m.FunnelChart }))
);
const RevenueChart = lazy(() =>
  import('@/components/dashboard/RevenueChart').then(m => ({ default: m.RevenueChart }))
);

type DatePreset = '7d' | '30d' | '90d' | 'custom';
type ComparePeriod = 'previous' | 'year-over-year' | undefined;

const COMPARE_OPTIONS = [
  { value: '', label: 'Sin comparación' },
  { value: 'previous', label: 'Período anterior' },
  { value: 'year-over-year', label: 'Mismo período año anterior' },
];

function getInitialDateRange(preset: DatePreset): { from: string; to: string } {
  const now = new Date();
  let rangeFrom: string;
  const rangeTo: string = now.toISOString().split('T')[0];

  switch (preset) {
    case '7d': {
      const d = new Date(now);
      d.setDate(d.getDate() - 7);
      rangeFrom = d.toISOString().split('T')[0];
      break;
    }
    case '30d': {
      const d = new Date(now);
      d.setDate(d.getDate() - 30);
      rangeFrom = d.toISOString().split('T')[0];
      break;
    }
    case '90d': {
      const d = new Date(now);
      d.setDate(d.getDate() - 90);
      rangeFrom = d.toISOString().split('T')[0];
      break;
    }
    default:
      rangeFrom = '';
  }

  return { from: rangeFrom, to: rangeTo };
}

const INITIAL_PRESET: DatePreset = '30d';
const INITIAL_RANGE = getInitialDateRange(INITIAL_PRESET);

export function Dashboard() {
  const [dateRange, setDateRange] = useState<DateRange & { preset: DatePreset }>({
    from: INITIAL_RANGE.from,
    to: INITIAL_RANGE.to,
    preset: INITIAL_PRESET,
  });
  const [comparePeriod, setComparePeriod] = useState<'previous' | 'year-over-year' | undefined>();

  // Single unified query for all dashboard data
  const { data: dashboard, isLoading } = useQuery({
    queryKey: ['admin-dashboard', dateRange, comparePeriod],
    queryFn: () => ordersApi.getDashboard(dateRange, comparePeriod),
    staleTime: 1000 * 60 * 5,
    enabled: !!dateRange.from && !!dateRange.to,
  });

  const metrics = dashboard?.metrics;
  const funnel = dashboard?.funnel || [];
  const revenueTrend = dashboard?.revenueTrend || [];
  const recentOrders = dashboard?.recentOrders || [];

  const handleDateRangeChange = useCallback((range: DateRange & { preset: DatePreset }) => {
    setDateRange(range);
  }, []);

  const handleCompareChange = useCallback((period: ComparePeriod) => {
    setComparePeriod(period);
    // Refetch will happen automatically due to queryKey change
  }, []);

  const handleViewOrderDetails = useCallback((order: Order) => {
    // Could open a dialog or navigate to order details
    console.log('View order:', order.id);
  }, []);

  // Helper to get trend data from comparison
  const getTrend = (key: 'revenuePct' | 'ordersPct' | 'aovPct' | 'conversionPct') => {
    if (!metrics?.comparison) return undefined;
    const value = metrics.comparison[key];
    return {
      value: Math.abs(value),
      label: comparePeriod === 'year-over-year' ? 'vs año anterior' : 'vs período anterior',
      isPositive: value >= 0,
    };
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-[var(--color-text)]">Dashboard</h1>
          <p className="text-[var(--color-text-muted)] mt-1">
            Métricas de tu tienda en tiempo real
          </p>
        </div>
        {/* Comparison Period Selector */}
        <div className="w-full sm:w-64">
          <Select
            label="Comparar con"
            options={COMPARE_OPTIONS}
            value={comparePeriod || ''}
            onChange={value => handleCompareChange(value as ComparePeriod)}
            placeholder="Seleccionar comparación"
          />
        </div>
      </div>

      {/* Date Range Picker */}
      <DateRangePicker onChange={handleDateRangeChange} initialRange={dateRange} />

      {/* KPI Cards */}
      <div
        className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4"
        role="region"
        aria-label="Indicadores clave"
      >
        <KPICard
          label="Ingresos Totales"
          value={metrics?.totalRevenueCents || 0}
          format="currency"
          trend={getTrend('revenuePct')}
          isLoading={isLoading}
        />
        <KPICard
          label="Órdenes"
          value={metrics?.orderCount || 0}
          format="number"
          trend={getTrend('ordersPct')}
          isLoading={isLoading}
        />
        <KPICard
          label="Valor Promedio (AOV)"
          value={metrics?.averageOrderValueCents || 0}
          format="currency"
          trend={getTrend('aovPct')}
          isLoading={isLoading}
        />
        <KPICard
          label="Tasa de Conversión"
          value={metrics?.conversionRate || 0}
          format="percent"
          trend={getTrend('conversionPct')}
          isLoading={isLoading}
        />
      </div>

      {/* Charts Row */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Suspense
          fallback={<div className="h-80 animate-pulse bg-[var(--color-border)] rounded" />}
        >
          <FunnelChart data={funnel || []} isLoading={isLoading} />
        </Suspense>
        <Suspense
          fallback={<div className="h-80 animate-pulse bg-[var(--color-border)] rounded" />}
        >
          <RevenueChart data={revenueTrend || []} isLoading={isLoading} />
        </Suspense>
      </div>

      {/* Recent Orders */}
      <div className="bg-[var(--color-surface-elevated)] rounded-lg border border-[var(--color-border)] p-6">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-lg font-semibold text-[var(--color-text)]">Órdenes Recientes</h2>
          <button
            className="text-sm text-[var(--color-primary)] hover:text-[var(--color-primary-hover)] font-medium"
            onClick={() => console.log('Navigate to orders')}
          >
            Ver todas →
          </button>
        </div>
        <RecentOrdersTable
          orders={(recentOrders || []) as Order[]}
          isLoading={isLoading}
          onViewDetails={handleViewOrderDetails}
        />
      </div>
    </div>
  );
}
