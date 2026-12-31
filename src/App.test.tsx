import { describe, it, expect } from 'vitest';
import { render } from '@testing-library/react';
import { screen } from '@testing-library/dom';
import { RouterProvider } from 'react-router-dom';
import { createRouter } from './router';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ToastProvider } from '@/components/ui/ToastProvider';

function createWrapper() {
  const queryClient = new QueryClient({
    defaultOptions: { queries: { retry: false } },
  });
  return function Wrapper({ children }: { children: React.ReactNode }) {
    return (
      <QueryClientProvider client={queryClient}>
        <ToastProvider>{children}</ToastProvider>
      </QueryClientProvider>
    );
  };
}

describe('App', () => {
  it('renders router without crashing', () => {
    const router = createRouter();
    render(<RouterProvider router={router} />, { wrapper: createWrapper() });
    // Home page renders "Catálogo de Productos" heading
    expect(screen.getByText('Catálogo de Productos')).toBeInTheDocument();
  });

  it('renders navigation in Header', () => {
    const router = createRouter();
    render(<RouterProvider router={router} />, { wrapper: createWrapper() });
    // Header has brand and auth links when not authenticated
    expect(screen.getByText('E-commerce Junior')).toBeInTheDocument();
    expect(screen.getByText('Iniciar sesión')).toBeInTheDocument();
    expect(screen.getByText('Registrarse')).toBeInTheDocument();
  });
});
