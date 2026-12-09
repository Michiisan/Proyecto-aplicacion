// Cotización USD → ARS (actualizable via env VITE_USD_TO_ARS_RATE)
const envRate = Number(import.meta.env.VITE_USD_TO_ARS_RATE);
export const USD_TO_ARS_RATE = Number.isFinite(envRate) && envRate > 0 ? envRate : 1000;

export function formatCurrency(cents: number, locale = 'es-ES', currency = 'EUR'): string {
  if (!Number.isFinite(cents) || cents < 0) return '—';
  return new Intl.NumberFormat(locale, {
    style: 'currency',
    currency,
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(cents / 100);
}

export function formatCurrencyUSD(cents: number, locale = 'en-US'): string {
  return formatCurrency(cents, locale, 'USD');
}

export function formatCurrencyARS(cents: number, locale = 'es-AR'): string {
  if (!Number.isFinite(cents) || cents < 0) return '—';
  const usdAmount = cents / 100;
  const arsAmount = usdAmount * USD_TO_ARS_RATE;
  return new Intl.NumberFormat(locale, {
    style: 'currency',
    currency: 'ARS',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0,
  }).format(arsAmount);
}

export function formatCurrencyBoth(cents: number, locale = 'es-AR'): string {
  if (!Number.isFinite(cents) || cents < 0) return '—';
  const usd = formatCurrencyUSD(cents);
  const ars = formatCurrencyARS(cents, locale);
  return `${usd} ≈ ${ars}`;
}

export function formatNumber(num: number, locale = 'es-ES'): string {
  return new Intl.NumberFormat(locale).format(num);
}

export function formatDate(
  date: string | Date,
  locale = 'es-ES',
  options?: Intl.DateTimeFormatOptions
): string {
  const d = typeof date === 'string' ? new Date(date) : date;
  return new Intl.DateTimeFormat(locale, {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    ...options,
  }).format(d);
}

export function formatDateTime(date: string | Date, locale = 'es-ES'): string {
  const d = typeof date === 'string' ? new Date(date) : date;
  return new Intl.DateTimeFormat(locale, {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  }).format(d);
}

export function formatRelativeTime(date: string | Date, locale = 'es-ES'): string {
  const d = typeof date === 'string' ? new Date(date) : date;
  const now = new Date();
  const diffMs = now.getTime() - d.getTime();
  const diffMins = Math.floor(diffMs / 60000);
  const diffHours = Math.floor(diffMs / 3600000);
  const diffDays = Math.floor(diffMs / 86400000);

  if (diffMins < 1) return 'Ahora mismo';
  if (diffMins < 60) return `Hace ${diffMins} min`;
  if (diffHours < 24) return `Hace ${diffHours} h`;
  if (diffDays < 7) return `Hace ${diffDays} días`;
  return formatDate(d, locale);
}

export function getInitials(name: string): string {
  return name
    .split(' ')
    .map(n => n[0])
    .join('')
    .toUpperCase()
    .slice(0, 2);
}

export function truncate(str: string, length: number): string {
  if (str.length <= length) return str;
  return str.slice(0, length) + '...';
}

export function slugify(str: string): string {
  return str
    .toLowerCase()
    .trim()
    .replace(/[^\w\s-]/g, '')
    .replace(/[\s_-]+/g, '-')
    .replace(/^-+|-+$/g, '');
}
