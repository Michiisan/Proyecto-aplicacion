import {
  AreaChart,
  Area,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  Legend,
} from 'recharts';
import { formatCurrency } from '@/utils/format';

interface RevenueDataPoint {
  date: string; // ISO date or formatted date
  revenue: number;
  orders: number;
}

interface RevenueChartProps {
  data: RevenueDataPoint[];
  isLoading?: boolean;
  className?: string;
}

export function RevenueChart({ data, isLoading = false, className = '' }: RevenueChartProps) {
  if (isLoading) {
    return (
      <div className={`h-80 ${className}`} role="status" aria-label="Cargando gráfico de ingresos">
        <div className="h-full flex items-center justify-center">
          <div className="animate-pulse bg-gray-200 h-full w-full rounded" />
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
          <p>No hay datos de ingresos</p>
          <p className="text-sm mt-1">Selecciona un rango de fechas con datos</p>
        </div>
      </div>
    );
  }

  // Format dates for display
  const chartData = data.map(point => ({
    ...point,
    formattedDate: new Date(point.date).toLocaleDateString('es-ES', {
      day: '2-digit',
      month: 'short',
    }),
  }));

  return (
    <div className={`w-full ${className}`} role="img" aria-label="Tendencia de ingresos">
      <div className="mb-4">
        <h3 className="text-lg font-semibold text-gray-900">Tendencia de Ingresos</h3>
        <p className="text-sm text-gray-500">Ingresos diarios en el período seleccionado</p>
      </div>
      <div className="h-80">
        <ResponsiveContainer width="100%" height="100%">
          <AreaChart data={chartData} margin={{ top: 10, right: 30, left: 0, bottom: 10 }}>
            <defs>
              <linearGradient id="revenueGradient" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stopColor="var(--color-primary)" stopOpacity={0.3} />
                <stop offset="100%" stopColor="var(--color-primary)" stopOpacity={0} />
              </linearGradient>
            </defs>
            <CartesianGrid strokeDasharray="3 3" opacity={0.3} vertical={false} />
            <XAxis
              dataKey="formattedDate"
              tickLine={false}
              axisLine={false}
              tick={{ fill: 'var(--color-text-muted)', fontSize: 12 }}
              interval={Math.max(1, Math.ceil(chartData.length / 8))}
            />
            <YAxis
              type="number"
              domain={['auto', 'auto']}
              tickFormatter={value => formatCurrency(value).replace('€', '').trim()}
              tickLine={false}
              axisLine={false}
              tick={{ fill: 'var(--color-text-muted)', fontSize: 12 }}
              width={80}
            />
            <Tooltip
              contentStyle={{
                backgroundColor: 'var(--color-surface-elevated)',
                border: '1px solid var(--color-border)',
                borderRadius: '8px',
                boxShadow: 'var(--shadow-lg)',
              }}
              // eslint-disable-next-line @typescript-eslint/no-explicit-any
              formatter={(value: any) => [value ? formatCurrency(value) : '€0,00', 'Ingresos']}
              // eslint-disable-next-line @typescript-eslint/no-explicit-any
              labelFormatter={(label: any) => `Fecha: ${label ?? ''}`}
            />
            <Legend
              wrapperStyle={{ paddingTop: '20px' }}
              formatter={value => <span style={{ color: 'var(--color-text)' }}>{value}</span>}
            />
            <Area
              type="monotone"
              dataKey="revenue"
              name="Ingresos"
              stroke="var(--color-primary)"
              strokeWidth={2}
              fillOpacity={1}
              fill="url(#revenueGradient)"
              dot={false}
              activeDot={{
                r: 6,
                strokeWidth: 2,
                stroke: 'var(--color-primary)',
                fill: 'var(--color-surface-elevated)',
              }}
            />
            <Area
              type="monotone"
              dataKey="orders"
              name="Órdenes"
              stroke="oklch(0.6 0.18 260)"
              strokeWidth={2}
              fillOpacity={0}
              dot={false}
              yAxisId="right"
            />
          </AreaChart>
        </ResponsiveContainer>
      </div>
      {/* Summary stats */}
      <div className="mt-4 grid grid-cols-2 md:grid-cols-4 gap-4">
        <div className="p-3 bg-gray-50 rounded-lg">
          <p className="text-xs text-gray-500">Total Ingresos</p>
          <p className="text-lg font-bold text-gray-900">
            {formatCurrency(data.reduce((sum, d) => sum + d.revenue, 0))}
          </p>
        </div>
        <div className="p-3 bg-gray-50 rounded-lg">
          <p className="text-xs text-gray-500">Total Órdenes</p>
          <p className="text-lg font-bold text-gray-900">
            {data.reduce((sum, d) => sum + d.orders, 0).toLocaleString('es-ES')}
          </p>
        </div>
        <div className="p-3 bg-gray-50 rounded-lg">
          <p className="text-xs text-gray-500">AOV</p>
          <p className="text-lg font-bold text-gray-900">
            {formatCurrency(
              data.reduce((sum, d) => sum + d.revenue, 0) /
                Math.max(
                  1,
                  data.reduce((sum, d) => sum + d.orders, 0)
                )
            )}
          </p>
        </div>
        <div className="p-3 bg-gray-50 rounded-lg">
          <p className="text-xs text-gray-500">Promedio Diario</p>
          <p className="text-lg font-bold text-gray-900">
            {formatCurrency(data.reduce((sum, d) => sum + d.revenue, 0) / Math.max(1, data.length))}
          </p>
        </div>
      </div>
    </div>
  );
}
