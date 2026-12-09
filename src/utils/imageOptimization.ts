/**
 * Supabase Storage Image Optimization Utilities
 *
 * Leverages Supabase Storage's built-in image transformations:
 * - Resize (width/height)
 * - Format conversion (webp, avif, auto)
 * - Quality optimization
 * - Crop modes
 *
 * Supabase Storage transformation docs:
 * https://supabase.com/docs/guides/storage/image-transformations
 */

// Supabase Storage base URL pattern
const STORAGE_URL_PATTERN = /^https?:\/\/.*\.supabase\.co\/storage\/v1\/object\/public\//;

/**
 * Check if a URL is a Supabase Storage public URL
 */
export function isSupabaseStorageUrl(url: string): boolean {
  return STORAGE_URL_PATTERN.test(url);
}

/**
 * Extract the base Supabase Storage URL without query parameters
 */
export function getSupabaseStorageBaseUrl(url: string): string {
  const urlObj = new URL(url);
  return `${urlObj.origin}${urlObj.pathname}`;
}

/**
 * Image transformation options for Supabase Storage
 */
export interface ImageTransformOptions {
  /** Width in pixels */
  width?: number;
  /** Height in pixels */
  height?: number;
  /** Resize mode: 'cover' | 'contain' | 'fill' */
  resize?: 'cover' | 'contain' | 'fill';
  /** Output format: 'webp' | 'avif' | 'auto' | 'original' */
  format?: 'webp' | 'avif' | 'auto' | 'original';
  /** Quality 1-100 (for lossy formats) */
  quality?: number;
  /** Focal point for crop: 'center' | 'top' | 'bottom' | 'left' | 'right' */
  focalPoint?: 'center' | 'top' | 'bottom' | 'left' | 'right';
  /** Blur amount (0-100) */
  blur?: number;
}

/**
 * Generate optimized Supabase Storage image URL with transformations
 *
 * @param url - Original Supabase Storage public URL
 * @param options - Transformation options
 * @returns Optimized URL or original URL if not a Supabase Storage URL
 */
export function getOptimizedImageUrl(url: string, options: ImageTransformOptions = {}): string {
  // If not a Supabase Storage URL, return as-is
  if (!isSupabaseStorageUrl(url)) {
    return url;
  }

  const baseUrl = getSupabaseStorageBaseUrl(url);
  const params = new URLSearchParams();

  // Width
  if (options.width && options.width > 0) {
    params.set('width', options.width.toString());
  }

  // Height
  if (options.height && options.height > 0) {
    params.set('height', options.height.toString());
  }

  // Resize mode
  if (options.resize) {
    params.set('resize', options.resize);
  }

  // Format
  if (options.format && options.format !== 'original') {
    params.set('format', options.format);
  }

  // Quality
  if (options.quality && options.quality >= 1 && options.quality <= 100) {
    params.set('quality', options.quality.toString());
  }

  // Focal point
  if (options.focalPoint) {
    params.set('focal', options.focalPoint);
  }

  // Blur
  if (options.blur !== undefined && options.blur >= 0 && options.blur <= 100) {
    params.set('blur', options.blur.toString());
  }

  // If no transformations, return original
  if (params.toString() === '') {
    return url;
  }

  return `${baseUrl}?${params.toString()}`;
}

/**
 * Predefined responsive image sizes for different use cases
 */
export const IMAGE_SIZES = {
  /** Thumbnail for product cards (200x200) */
  thumbnail: {
    width: 200,
    height: 200,
    resize: 'cover' as const,
    format: 'webp' as const,
    quality: 75,
  },
  /** Small for product grid (400x400) */
  small: {
    width: 400,
    height: 400,
    resize: 'cover' as const,
    format: 'webp' as const,
    quality: 80,
  },
  /** Medium for product detail (800x800) */
  medium: {
    width: 800,
    height: 800,
    resize: 'cover' as const,
    format: 'webp' as const,
    quality: 85,
  },
  /** Large for zoom/hero (1200x1200) */
  large: {
    width: 1200,
    height: 1200,
    resize: 'cover' as const,
    format: 'webp' as const,
    quality: 90,
  },
  /** Open Graph / social sharing (1200x630) */
  og: { width: 1200, height: 630, resize: 'cover' as const, format: 'webp' as const, quality: 85 },
} as const;

/**
 * Get optimized URL with predefined size preset
 */
export function getOptimizedImageUrlPreset(
  url: string,
  preset: keyof typeof IMAGE_SIZES,
  overrides: Partial<ImageTransformOptions> = {}
): string {
  return getOptimizedImageUrl(url, { ...IMAGE_SIZES[preset], ...overrides });
}

/**
 * Generate srcSet for responsive images
 * Returns srcSet string for <img srcSet={...}>
 */
export function generateSrcSet(
  url: string,
  sizes: ReadonlyArray<{ width: number; height?: number; density?: number }>,
  baseOptions: Omit<ImageTransformOptions, 'width' | 'height'> = {}
): string {
  return sizes
    .map(size => {
      const w = size.width;
      const h = size.height || size.width;
      const density = size.density || 1;
      const descriptor = density > 1 ? `${density}x` : `${w}w`;
      const optimizedUrl = getOptimizedImageUrl(url, { ...baseOptions, width: w, height: h });
      return `${optimizedUrl} ${descriptor}`;
    })
    .join(', ');
}

/**
 * Responsive image sizes for product card (aspect-square)
 */
export const PRODUCT_CARD_SRCSET_SIZES = [
  { width: 200, height: 200 },
  { width: 400, height: 400 },
  { width: 600, height: 600 },
] as const;

/**
 * Responsive image sizes for product detail (aspect-square)
 */
export const PRODUCT_DETAIL_SRCSET_SIZES = [
  { width: 400, height: 400 },
  { width: 800, height: 800 },
  { width: 1200, height: 1200 },
  { width: 1600, height: 1600 },
] as const;

/**
 * Get fallback placeholder while image loads
 */
export function getPlaceholderUrl(url: string): string {
  // Return a tiny blurred version as placeholder
  if (isSupabaseStorageUrl(url)) {
    return getOptimizedImageUrl(url, {
      width: 20,
      height: 20,
      blur: 50,
      format: 'webp',
      quality: 20,
    });
  }
  return url;
}

/**
 * Image component props for optimized rendering
 */
export interface OptimizedImageProps {
  src: string;
  alt: string;
  width?: number;
  height?: number;
  className?: string;
  loading?: 'lazy' | 'eager';
  sizes?: string;
  preset?: keyof typeof IMAGE_SIZES;
  priority?: boolean; // For above-the-fold images (eager load, preload)
  onLoad?: () => void;
  onError?: () => void;
}

export { IMAGE_SIZES as defaultImageSizes };
