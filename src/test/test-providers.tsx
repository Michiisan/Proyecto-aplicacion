import React, { type ReactElement } from 'react';
import { render, type RenderOptions } from '@testing-library/react';
import { QueryClientProvider } from '@tanstack/react-query';
import { ReactQueryDevtools } from '@tanstack/react-query-devtools';
import { MemoryRouter } from 'react-router-dom';
import { useAuthStore } from '@/stores/authStore';
import { useCartStore } from '@/stores/cartStore';
import { createTestQueryClient } from './test-query-client';
import type { QueryClient } from '@tanstack/react-query';

// Test providers wrapper
interface WrapperProps {
  children: React.ReactNode;
  queryClient?: QueryClient;
  withRouter?: boolean;
}

export function TestWrapper({ children, queryClient, withRouter = false }: WrapperProps) {
  const client = queryClient || createTestQueryClient();

  const content = (
    <QueryClientProvider client={client}>
      {children}
      <ReactQueryDevtools initialIsOpen={false} />
    </QueryClientProvider>
  );

  if (withRouter) {
    return <MemoryRouter initialEntries={['/']}>{content}</MemoryRouter>;
  }

  return content;
}

interface CustomRenderOptions extends Omit<RenderOptions, 'wrapper'> {
  queryClient?: QueryClient;
  authState?: Partial<ReturnType<typeof useAuthStore.getState>>;
  cartState?: Partial<ReturnType<typeof useCartStore.getState>>;
  withRouter?: boolean;
}

export function customRender(ui: ReactElement, options: CustomRenderOptions = {}) {
  const { queryClient, authState, cartState, withRouter = true, ...renderOptions } = options;

  // Setup auth store
  if (authState) {
    useAuthStore.setState({ ...useAuthStore.getState(), ...authState });
  }

  // Setup cart store
  if (cartState) {
    useCartStore.setState({ ...useCartStore.getState(), ...cartState });
  }

  const wrapper = ({ children }: { children: React.ReactNode }) => (
    <TestWrapper queryClient={queryClient} withRouter={withRouter}>
      {children}
    </TestWrapper>
  );

  return render(ui, { wrapper, ...renderOptions });
}
