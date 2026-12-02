import { getSupabase } from '@/services/supabase';
import type {
  CreateCheckoutInput,
  CheckoutSessionResponse,
  StripeCheckoutSession,
} from '@/services/stripe';
import { handleApiError } from './errors';

export const stripeApi = {
  async createCheckoutSession(input: CreateCheckoutInput): Promise<CheckoutSessionResponse> {
    try {
      const { data, error } = await getSupabase().functions.invoke('create-checkout', {
        body: input,
      });
      if (error) throw handleApiError(error);
      return data;
    } catch (error) {
      throw handleApiError(error);
    }
  },

  async verifySession(sessionId: string): Promise<StripeCheckoutSession | null> {
    try {
      const { data, error } = await getSupabase().functions.invoke('verify-checkout', {
        body: { sessionId },
      });
      if (error) throw handleApiError(error);
      return data;
    } catch (error) {
      throw handleApiError(error);
    }
  },
};
