import type { CarrierTemplate } from '@/types/order';

/**
 * Carrier tracking URL templates for Spain/international carriers
 * Used when admin marks order as shipped with tracking
 */
export const CARRIER_TEMPLATES: CarrierTemplate[] = [
  { name: 'Correos', urlTemplate: 'https://www.correos.es/ssi/seguimiento/envio/{tracking}' },
  { name: 'MRW', urlTemplate: 'https://www.mrw.es/rastreo-envio/{tracking}' },
  { name: 'Seur', urlTemplate: 'https://www.seur.com/es/seguimiento-envio/{tracking}' },
  {
    name: 'DHL',
    urlTemplate:
      'https://www.dhl.com/es-es/home/tracking/tracking-express.html?submit=1&tracking-id={tracking}',
  },
  { name: 'UPS', urlTemplate: 'https://www.ups.com/track?loc=es_ES&tracknum={tracking}' },
  { name: 'FedEx', urlTemplate: 'https://www.fedex.com/fedextrack/?trknbr={tracking}' },
  { name: 'GLS', urlTemplate: 'https://gls-group.eu/ES/es/seguimiento?match={tracking}' },
  { name: 'Otro', urlTemplate: '' }, // Manual URL input
];

/**
 * Get carrier template by name
 */
export function getCarrierTemplate(carrierName: string): CarrierTemplate | undefined {
  return CARRIER_TEMPLATES.find(c => c.name === carrierName);
}

/**
 * Build tracking URL from carrier name and tracking number
 * Returns empty string if carrier uses manual URL (Otro)
 */
export function buildTrackingUrl(carrier: string, trackingNumber: string): string {
  const template = getCarrierTemplate(carrier);
  if (!template || !template.urlTemplate) return '';
  return template.urlTemplate.replace('{tracking}', trackingNumber);
}

/**
 * Get list of carrier names for select dropdown
 */
export function getCarrierNames(): string[] {
  return CARRIER_TEMPLATES.map(c => c.name);
}

/**
 * Validate tracking input for shipped status
 */
export function validateTrackingInput(
  carrier: string,
  trackingNumber: string
): { valid: boolean; error?: string } {
  if (!carrier) {
    return { valid: false, error: 'Transportista requerido' };
  }
  if (!trackingNumber?.trim()) {
    return { valid: false, error: 'Número de seguimiento requerido' };
  }
  if (carrier === 'Otro') {
    // For "Otro", URL will be entered manually in tracking_url field
    return { valid: true };
  }
  return { valid: true };
}
