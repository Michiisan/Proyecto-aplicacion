import { useState, useEffect } from 'react';
import {
  isSupabaseStorageUrl,
  getOptimizedImageUrl,
  getPlaceholderUrl,
  generateSrcSet,
  PRODUCT_CARD_SRCSET_SIZES,
  PRODUCT_DETAIL_SRCSET_SIZES,
  IMAGE_SIZES,
  type ImageTransformOptions,
} from '@/utils/imageOptimization';

interface OptimizedImageProps {
  src: string;
  alt: string;
  width?: number;
  height?: number;
  className?: string;
  loading?: 'lazy' | 'eager';
  sizes?: string;
  preset?: keyof typeof IMAGE_SIZES;
  priority?: boolean; // For above-the-fold images
  onLoad?: () => void;
  onError?: () => void;
  // Custom transform options (merged with preset if provided)
  transform?: ImageTransformOptions;
}

export function OptimizedImage({
  src,
  alt,
  width,
  height,
  className = '',
  loading = 'lazy',
  sizes,
  preset,
  priority = false,
  onLoad,
  onError,
  transform,
}: OptimizedImageProps) {
  const [isLoaded, setIsLoaded] = useState(false);
  const [hasError, setHasError] = useState(false);

  // Determine final transform options
  const finalTransform: ImageTransformOptions = {
    ...(preset ? IMAGE_SIZES[preset] : {}),
    ...transform,
    width: width || (preset ? IMAGE_SIZES[preset].width : undefined),
    height: height || (preset ? IMAGE_SIZES[preset].height : undefined),
  };

  const optimizedSrc = getOptimizedImageUrl(src, finalTransform);
  const placeholderSrc = isSupabaseStorageUrl(src) ? getPlaceholderUrl(src) : undefined;

  // Omit width/height from finalTransform for srcSet generation
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  const { width: _, height: __, ...transformForSrcSet } = finalTransform;

  // Generate srcSet for responsive images (only for Supabase Storage URLs)
  const srcSet = isSupabaseStorageUrl(src)
    ? generateSrcSet(
        src,
        preset === 'thumbnail' || preset === 'small'
          ? PRODUCT_CARD_SRCSET_SIZES
          : PRODUCT_DETAIL_SRCSET_SIZES,
        transformForSrcSet
      )
    : undefined;

  // Handle load
  const handleLoad = () => {
    setIsLoaded(true);
    onLoad?.();
  };

  const handleError = () => {
    setHasError(true);
    onError?.();
  };

  // Preload for priority images
  useEffect(() => {
    if (priority && optimizedSrc) {
      const link = document.createElement('link');
      link.rel = 'preload';
      link.as = 'image';
      link.href = optimizedSrc;
      document.head.appendChild(link);
      return () => {
        document.head.removeChild(link);
      };
    }
  }, [optimizedSrc, priority]);

  // If error, show fallback
  if (hasError) {
    return (
      <div
        className={`aspect-square bg-[var(--color-border)] rounded-lg flex items-center justify-center ${className}`}
        role="img"
        aria-label={alt}
      >
        <svg
          className="w-12 h-12 text-[var(--color-text-muted)]"
          fill="none"
          stroke="currentColor"
          viewBox="0 0 24 24"
          aria-hidden="true"
        >
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={1.5}
            d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"
          />
        </svg>
      </div>
    );
  }

  return (
    <picture>
      {/* WebP/AVIF source for Supabase Storage */}
      {isSupabaseStorageUrl(src) && (
        <>
          <source
            type="image/avif"
            srcSet={generateSrcSet(src, PRODUCT_DETAIL_SRCSET_SIZES, {
              ...transformForSrcSet,
              format: 'avif',
            })}
            sizes={sizes}
          />
          <source
            type="image/webp"
            srcSet={generateSrcSet(src, PRODUCT_DETAIL_SRCSET_SIZES, {
              ...transformForSrcSet,
              format: 'webp',
            })}
            sizes={sizes}
          />
        </>
      )}
      <img
        src={optimizedSrc}
        srcSet={srcSet}
        sizes={sizes}
        alt={alt}
        width={width}
        height={height}
        loading={loading}
        className={`
          transition-opacity duration-300
          ${isLoaded ? 'opacity-100' : 'opacity-0'}
          ${placeholderSrc && !isLoaded ? 'blur-sm' : ''}
          ${className}
        `.trim()}
        style={{
          backgroundImage: placeholderSrc && !isLoaded ? `url(${placeholderSrc})` : undefined,
          backgroundSize: 'cover',
          backgroundPosition: 'center',
        }}
        onLoad={handleLoad}
        onError={handleError}
        decoding={priority ? 'sync' : 'async'}
        fetchPriority={priority ? 'high' : 'auto'}
      />
    </picture>
  );
}

/**
 * Convenience component for product card images
 */
export function ProductCardImage({
  src,
  alt,
  className = '',
  ...props
}: Omit<OptimizedImageProps, 'preset'>) {
  return (
    <OptimizedImage
      src={src}
      alt={alt}
      preset="small"
      loading="lazy"
      sizes="(max-width: 640px) 200px, (max-width: 1024px) 300px, 400px"
      className={`object-cover w-full h-full transition-transform duration-300 ${className}`}
      {...props}
    />
  );
}

/**
 * Convenience component for product detail images
 */
export function ProductDetailImage({
  src,
  alt,
  className = '',
  ...props
}: Omit<OptimizedImageProps, 'preset'>) {
  return (
    <OptimizedImage
      src={src}
      alt={alt}
      preset="medium"
      loading="eager"
      priority
      sizes="(max-width: 768px) 100vw, 50vw"
      className={`object-cover w-full h-full ${className}`}
      {...props}
    />
  );
}
