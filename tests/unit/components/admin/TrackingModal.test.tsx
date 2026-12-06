import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { TrackingModal } from '@/components/admin/TrackingModal';
import { ReactNode } from 'react';

const createWrapper = () => {
  return ({ children }: { children: ReactNode }) => (
    <div>{children}</div>
  );
};

describe('TrackingModal', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  const renderModal = (isOpen = true, onConfirm = vi.fn(), onCancel = vi.fn(), isLoading = false) => {
    return render(
      <TrackingModal
        isOpen={isOpen}
        onConfirm={onConfirm}
        onCancel={onCancel}
        isLoading={isLoading}
        carriers={['Correos', 'MRW', 'Seur', 'DHL', 'UPS', 'Otro']}
      />,
      { wrapper: createWrapper() }
    );
  };

  it('renders nothing when closed', () => {
    renderModal(false);
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('renders modal with title and form fields when open', () => {
    renderModal();

    expect(screen.getByRole('dialog')).toBeInTheDocument();
    expect(screen.getByText('Información de envío')).toBeInTheDocument();
    expect(screen.getByLabelText('Transportista')).toBeInTheDocument();
    expect(screen.getByLabelText('Número de seguimiento')).toBeInTheDocument();
  });

  it('shows carrier select with predefined options', () => {
    renderModal();

    const select = screen.getByLabelText('Transportista');
    expect(select).toBeInTheDocument();
    expect(screen.getByText('Correos')).toBeInTheDocument();
    expect(screen.getByText('MRW')).toBeInTheDocument();
    expect(screen.getByText('Seur')).toBeInTheDocument();
    expect(screen.getByText('DHL')).toBeInTheDocument();
    expect(screen.getByText('UPS')).toBeInTheDocument();
    expect(screen.getByText('Otro')).toBeInTheDocument();
  });

  it('shows custom carrier input when "Otro" is selected', async () => {
    const user = userEvent.setup();
    renderModal();

    const select = screen.getByLabelText('Transportista');
    await user.selectOptions(select, 'Otro');

    // The custom carrier input should appear with its own label
    expect(screen.getByLabelText('Transportista personalizado')).toBeInTheDocument();
  });

  it('requires tracking number when confirming', async () => {
    const user = userEvent.setup();
    const onConfirm = vi.fn();
    renderModal(true, onConfirm);

    await user.click(screen.getByText('Confirmar'));

    expect(onConfirm).not.toHaveBeenCalled();
    expect(screen.getByText('El número de seguimiento es obligatorio')).toBeInTheDocument();
  });

  it('requires carrier selection when confirming', async () => {
    const user = userEvent.setup();
    const onConfirm = vi.fn();
    renderModal(true, onConfirm);

    await user.type(screen.getByLabelText('Número de seguimiento'), 'TRACK123');
    await user.click(screen.getByText('Confirmar'));

    expect(onConfirm).not.toHaveBeenCalled();
    // The error message has role="alert" (via the Select component)
    expect(screen.getByRole('alert')).toHaveTextContent('Selecciona un transportista');
  });

  it('calls onConfirm with carrier and tracking when valid', async () => {
    const user = userEvent.setup();
    const onConfirm = vi.fn();
    renderModal(true, onConfirm);

    await user.selectOptions(screen.getByLabelText('Transportista'), 'Correos');
    await user.type(screen.getByLabelText('Número de seguimiento'), 'TRACK123');
    await user.click(screen.getByText('Confirmar'));

    expect(onConfirm).toHaveBeenCalledTimes(1);
    expect(onConfirm).toHaveBeenCalledWith({
      carrier: 'Correos',
      trackingNumber: 'TRACK123',
    });
  });

  it('calls onConfirm with custom carrier when "Otro" selected', async () => {
    const user = userEvent.setup();
    const onConfirm = vi.fn();
    renderModal(true, onConfirm);

    await user.selectOptions(screen.getByLabelText('Transportista'), 'Otro');
    await user.type(screen.getByLabelText('Transportista personalizado'), 'Mi Transportista');
    await user.type(screen.getByLabelText('Número de seguimiento'), 'TRACK456');
    await user.click(screen.getByText('Confirmar'));

    expect(onConfirm).toHaveBeenCalledWith({
      carrier: 'Mi Transportista',
      trackingNumber: 'TRACK456',
    });
  });

  it('calls onCancel when cancel button clicked', async () => {
    const user = userEvent.setup();
    const onCancel = vi.fn();
    renderModal(true, vi.fn(), onCancel);

    await user.click(screen.getByText('Cancelar'));

    expect(onCancel).toHaveBeenCalledTimes(1);
  });

  it('disables confirm button while loading', async () => {
    userEvent.setup();
    renderModal(true, vi.fn(), vi.fn(), true);

    // When loading, the button shows "Guardando..." instead of "Confirmar"
    const confirmButton = screen.getByRole('button', { name: 'Guardando...' });
    expect(confirmButton).toBeDisabled();
  });
});