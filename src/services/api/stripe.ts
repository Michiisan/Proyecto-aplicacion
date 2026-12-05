import { getSupabase } from '@/services/supabase';
import type {
  CreateCheckoutInput,
  CheckoutSessionResponse,
  StripeCheckoutSession,
} from '@/services/stripe';
import { handleApiError } from './errors';
import { mockVerifyCheckoutSession, isMockCheckoutEnabled } from '@/services/mockCheckout';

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
    // MOCK MODE
    if (isMockCheckoutEnabled()) {
      return mockVerifyCheckoutSession(sessionId);
    }

    // REAL MODE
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
