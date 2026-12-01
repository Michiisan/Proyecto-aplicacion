import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  Cell,
} from 'recharts';
import type { FunnelData } from '@/types/order';

interface FunnelChartProps {
  data: FunnelData[];
  isLoading?: boolean;
  className?: string;
}

const STAGE_LABELS: Record<FunnelData['stage'], string> = {
  visitors: 'Visitantes',
  cart_additions: 'Añaden al carrito',
  checkout_started: 'Inician checkout',
  purchases: 'Compras',
};

const STAGE_COLORS = [
  'var(--color-primary)',
  'oklch(0.6 0.18 260)',
  'oklch(0.65 0.18 260)',
  'oklch(0.7 0.18 260)',
];

export function FunnelChart({ data, isLoading = false, className = '' }: FunnelChartProps) {
  if (isLoading) {
    return (
      <div className={`h-80 ${className}`} role="status" aria-label="Cargando gráfico de embudo">
        <div className="h-full flex items-center justify-center">
          <div className="animate-pulse space-y-4 w-full max-w-md">
            {Array.from({ length: 4 }).map((_, i) => (
              <div key={i} className="h-12 bg-gray-200 rounded" />
            ))}
          </div>
        </div>
      </div>
    );
  }

  if (!data || data.length === 0) {
    return (
      <div className={`h-80 flex items-center justify-center ${className}`}>
        <div className="text-center text-gray-500">
          <svg
            className="w-16 h-16 mx-auto mb-4"
            fill="none"
            stroke="currentColor"
            viewBox="0 0 24 24"
            aria-hidden="true"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={1.5}
              d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"
            />
          </svg>
          <p>No hay datos para el embudo</p>
          <p className="text-sm mt-1">Selecciona un rango de fechas con datos</p>
        </div>
      </div>
    );
  }

  // Transform funnel data for horizontal bar chart (funnel visualization)
  const chartData = data.map((stage, index) => ({
    stage: STAGE_LABELS[stage.stage],
    count: stage.count,
    percentage: stage.percentage.toFixed(1),
    color: STAGE_COLORS[index % STAGE_COLORS.length],
    originalStage: stage.stage,
  }));

  const maxCount = Math.max(...chartData.map(d => d.count));

  return (
    <div className={`w-full ${className}`} role="img" aria-label="Embudo de conversión">
      <div className="mb-4">
        <h3 className="text-lg font-semibold text-gray-900">Embudo de Conversión</h3>
        <p className="text-sm text-gray-500">
          Visitantes → Añaden al carrito → Inician checkout → Compras
        </p>
      </div>
      <div className="h-80">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart
            data={chartData}
            layout="vertical"
            margin={{ top: 10, right: 30, left: 0, bottom: 10 }}
          >
            <CartesianGrid strokeDasharray="3 3" opacity={0.3} vertical={false} />
            <XAxis
              type="number"
              domain={[0, maxCount * 1.1]}
              tickFormatter={value => (value >= 1000 ? `${(value / 1000).toFixed(1)}k` : value)}
              tickLine={false}
              axisLine={false}
              tick={{ fill: 'var(--color-text-muted)', fontSize: 12 }}
            />
            <YAxis
              type="category"
              dataKey="stage"
              width={160}
              tickLine={false}
              axisLine={false}
              tick={{ fill: 'var(--color-text)', fontSize: 13, fontWeight: 500 }}
            />
            <Tooltip
              contentStyle={{
                backgroundColor: 'var(--color-surface-elevated)',
                border: '1px solid var(--color-border)',
                borderRadius: '8px',
                boxShadow: 'var(--shadow-lg)',
              }}
              // eslint-disable-next-line @typescript-eslint/no-explicit-any
              formatter={(value: any) => [value?.toLocaleString('es-ES') || '0', '']}
              // eslint-disable-next-line @typescript-eslint/no-explicit-any
              labelFormatter={(label: any) => `Etapa: ${label ?? ''}`}
            />
            <Bar
              dataKey="count"
              radius={[0, 8, 8, 0]}
              maxBarSize={40}
              label={{
                position: 'insideRight',
                offset: 10,
                // eslint-disable-next-line @typescript-eslint/no-explicit-any
                formatter: (value: any) => value?.toLocaleString('es-ES') || '',
                fill: 'white',
                fontSize: 12,
                fontWeight: 600,
              }}
            >
              {chartData.map((_item, _index) => (
                <Cell key={_index} fill={chartData[_index].color} />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </div>
      {/* Funnel summary */}
      <div className="mt-4 grid grid-cols-2 md:grid-cols-4 gap-4">
        {chartData.map((item, _index) => (
          <div
            key={item.originalStage}
            className="p-3 bg-gray-50 rounded-lg text-center border-l-4"
            style={{ borderLeftColor: item.color }}
          >
            <p className="text-2xl font-bold text-gray-900 tabular-nums">
              {item.count.toLocaleString('es-ES')}
            </p>
            <p className="text-xs text-gray-500">{item.stage}</p>
            <p className="text-sm font-medium text-gray-700">{item.percentage}%</p>
          </div>
        ))}
      </div>
    </div>
  );
}
