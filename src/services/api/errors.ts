export class ApiError extends Error {
  constructor(
    message: string,
    public code: string,
    public status: number,
    public details?: unknown
  ) {
    super(message);
    this.name = 'ApiError';
  }
}

export function handleApiError(error: unknown): ApiError {
  if (error instanceof ApiError) return error;

  // Supabase/PostgREST errors
  if (error && typeof error === 'object' && 'code' in error) {
    const supabaseError = error as {
      code?: string;
      message?: string;
      details?: string;
      hint?: string;
      status?: number;
    };
    // Log full details for debugging (client-side console)
    console.error('[Supabase Error]', {
      code: supabaseError.code,
      message: supabaseError.message,
      details: supabaseError.details,
      hint: supabaseError.hint,
    });

    // Return only safe info to UI
    return new ApiError(
      supabaseError.message || 'Error de base de datos',
      'SUPABASE_ERROR',
      supabaseError.status || 500,
      { code: supabaseError.code } // Only non-sensitive code
    );
  }

  if (error instanceof Error) return new ApiError(error.message, 'UNKNOWN', 500);
  return new ApiError('Error desconocido', 'UNKNOWN', 500);
}

export const ERROR_CODES = {
  UNAUTHORIZED: 'UNAUTHORIZED',
  FORBIDDEN: 'FORBIDDEN',
  NOT_FOUND: 'NOT_FOUND',
  VALIDATION_ERROR: 'VALIDATION_ERROR',
  STRIPE_ERROR: 'STRIPE_ERROR',
  SUPABASE_ERROR: 'SUPABASE_ERROR',
  NETWORK_ERROR: 'NETWORK_ERROR',
  UNKNOWN: 'UNKNOWN',
} as const;

export type ErrorCode = (typeof ERROR_CODES)[keyof typeof ERROR_CODES];
