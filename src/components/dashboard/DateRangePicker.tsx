import { useState, useCallback } from 'react';
import { useSearchParams } from 'react-router-dom';
import { Select } from '@/components/ui/Select';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';

type DatePreset = '7d' | '30d' | '90d' | 'custom';

interface DateRangePickerProps {
  onChange: (range: { from: string; to: string; preset: DatePreset }) => void;
  initialRange?: { from: string; to: string; preset?: DatePreset };
}

const PRESETS: { value: DatePreset; label: string }[] = [
  { value: '7d', label: 'Últimos 7 días' },
  { value: '30d', label: 'Últimos 30 días' },
  { value: '90d', label: 'Últimos 90 días' },
  { value: 'custom', label: 'Personalizado' },
];

export function DateRangePicker({
  onChange,
  initialRange = { from: '', to: '', preset: '30d' },
}: DateRangePickerProps) {
  const [searchParams] = useSearchParams();
  const [preset, setPreset] = useState<DatePreset>(
    initialRange.preset || (searchParams.get('preset') as DatePreset) || '30d'
  );
  const [customFrom, setCustomFrom] = useState(initialRange.from || searchParams.get('from') || '');
  const [customTo, setCustomTo] = useState(initialRange.to || searchParams.get('to') || '');

  const calculateDateRange = useCallback(
    (selectedPreset: DatePreset, from?: string, to?: string) => {
      const now = new Date();
      let rangeFrom: string;
      let rangeTo: string;

      switch (selectedPreset) {
        case '7d': {
          const d = new Date(now);
          d.setDate(d.getDate() - 7);
          rangeFrom = d.toISOString().split('T')[0];
          rangeTo = now.toISOString().split('T')[0];
          break;
        }
        case '30d': {
          const d = new Date(now);
          d.setDate(d.getDate() - 30);
          rangeFrom = d.toISOString().split('T')[0];
          rangeTo = now.toISOString().split('T')[0];
          break;
        }
        case '90d': {
          const d = new Date(now);
          d.setDate(d.getDate() - 90);
          rangeFrom = d.toISOString().split('T')[0];
          rangeTo = now.toISOString().split('T')[0];
          break;
        }
        case 'custom':
        default:
          rangeFrom = from || '';
          rangeTo = to || '';
      }

      return { from: rangeFrom, to: rangeTo };
    },
    []
  );

  const handlePresetChange = useCallback(
    (newPreset: DatePreset) => {
      setPreset(newPreset);
      if (newPreset !== 'custom') {
        const range = calculateDateRange(newPreset);
        onChange({ ...range, preset: newPreset });
      }
    },
    [calculateDateRange, onChange]
  );

  // Sync with URL on mount
  const range = calculateDateRange(preset, customFrom, customTo);

  return (
    <div className="bg-white rounded-lg border border-gray-200 p-4">
      <div className="flex flex-col sm:flex-row gap-4 items-start sm:items-center justify-between mb-4">
        <h3 className="text-lg font-semibold text-gray-900">Rango de fechas</h3>
      </div>

      <div className="flex flex-col sm:flex-row gap-4">
        {/* Preset Selector */}
        <div className="flex-1 sm:w-48">
          <Select
            label="Período"
            options={PRESETS}
            value={preset}
            onChange={e => handlePresetChange(e.target.value as DatePreset)}
            placeholder="Seleccionar período"
          />
        </div>

        {/* Custom Date Inputs */}
        {preset === 'custom' && (
          <div className="flex flex-col sm:flex-row gap-2 flex-1">
            <Input
              label="Desde"
              type="date"
              value={customFrom}
              onChange={e => setCustomFrom(e.target.value)}
              max={new Date().toISOString().split('T')[0]}
            />
            <Input
              label="Hasta"
              type="date"
              value={customTo}
              onChange={e => setCustomTo(e.target.value)}
              max={new Date().toISOString().split('T')[0]}
            />
          </div>
        )}

        {/* Quick Actions */}
        <div className="flex gap-2 sm:ml-auto">
          {preset === 'custom' && (
            <Button
              variant="primary"
              size="sm"
              onClick={() => {
                if (customFrom && customTo) {
                  onChange({ from: customFrom, to: customTo, preset: 'custom' });
                }
              }}
              disabled={!customFrom || !customTo}
            >
              Aplicar
            </Button>
          )}
        </div>
      </div>

      {/* Display current range */}
      <div className="mt-4 pt-4 border-t border-gray-100 text-sm text-gray-600">
        <span>Mostrando: </span>
        <span className="font-medium">
          {range.from
            ? `${new Date(range.from).toLocaleDateString('es-ES')} - ${new Date(range.to).toLocaleDateString('es-ES')}`
            : 'Sin datos'}
        </span>
        {preset !== 'custom' && (
          <span className="ml-2 px-2 py-0.5 bg-gray-100 rounded text-xs">
            {PRESETS.find(p => p.value === preset)?.label}
          </span>
        )}
      </div>
    </div>
  );
}
