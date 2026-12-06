import { Dialog, DialogContent, DialogHeader, DialogTitle } from '@/components/ui/Dialog';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { Truck, X } from 'lucide-react';
import { useState } from 'react';

interface TrackingModalProps {
  isOpen: boolean;
  onConfirm: (data: { carrier: string; trackingNumber: string }) => void;
  onCancel: () => void;
  isLoading?: boolean;
  carriers?: string[];
}

export function TrackingModal({
  isOpen,
  onConfirm,
  onCancel,
  isLoading = false,
  carriers = ['Correos', 'MRW', 'Seur', 'DHL', 'UPS', 'Otro'],
}: TrackingModalProps) {
  const [selectedCarrier, setSelectedCarrier] = useState('');
  const [customCarrier, setCustomCarrier] = useState('');
  const [trackingNumber, setTrackingNumber] = useState('');
  const [carrierError, setCarrierError] = useState('');
  const [trackingError, setTrackingError] = useState('');

  const handleConfirm = () => {
    let hasError = false;

    if (!selectedCarrier) {
      setCarrierError('Selecciona un transportista');
      hasError = true;
    } else {
      setCarrierError('');
    }

    if (!trackingNumber.trim()) {
      setTrackingError('El número de seguimiento es obligatorio');
      hasError = true;
    } else {
      setTrackingError('');
    }

    if (hasError) return;

    const carrier = selectedCarrier === 'Otro' ? customCarrier.trim() : selectedCarrier;
    if (!carrier) {
      setCarrierError('Ingresa el nombre del transportista');
      return;
    }

    onConfirm({ carrier, trackingNumber: trackingNumber.trim() });
  };

  const handleCancel = () => {
    setSelectedCarrier('');
    setCustomCarrier('');
    setTrackingNumber('');
    setCarrierError('');
    setTrackingError('');
    onCancel();
  };

  const handleCarrierChange = (value: string) => {
    setSelectedCarrier(value);
    setCarrierError('');
    if (value !== 'Otro') {
      setCustomCarrier('');
    }
  };

  if (!isOpen) return null;

  return (
    <Dialog open={isOpen} onOpenChange={handleCancel}>
      <DialogContent className="max-w-md">
        <DialogHeader className="flex items-center justify-between">
          <DialogTitle className="flex items-center gap-2">
            <Truck className="w-5 h-5 text-blue-600" />
            Información de envío
          </DialogTitle>
          <button
            onClick={handleCancel}
            className="p-1 rounded-lg text-gray-400 hover:text-gray-600 hover:bg-gray-100 transition-colors"
            aria-label="Cerrar"
          >
            <X className="w-5 h-5" />
          </button>
        </DialogHeader>

        <div className="space-y-4 py-2">
          <div>
            <Select
              label="Transportista"
              options={carriers.map(c => ({ value: c, label: c }))}
              value={selectedCarrier}
              onChange={handleCarrierChange}
              placeholder="Selecciona un transportista"
              error={carrierError}
            />
          </div>

          {selectedCarrier === 'Otro' && (
            <div>
              <Input
                label="Transportista personalizado"
                placeholder="Nombre del transportista"
                value={customCarrier}
                onChange={e => setCustomCarrier(e.target.value)}
                error={carrierError}
              />
            </div>
          )}

          <div>
            <Input
              label="Número de seguimiento"
              placeholder="Ej: TRACK123456789"
              value={trackingNumber}
              onChange={e => setTrackingNumber(e.target.value)}
              error={trackingError}
              autoFocus
            />
          </div>

          <div className="flex justify-end gap-3 pt-4 border-t border-gray-200">
            <Button variant="secondary" onClick={handleCancel} disabled={isLoading}>
              Cancelar
            </Button>
            <Button onClick={handleConfirm} disabled={isLoading}>
              {isLoading ? 'Guardando...' : 'Confirmar'}
            </Button>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
}
