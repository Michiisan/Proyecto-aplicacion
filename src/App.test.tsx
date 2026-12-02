import { describe, it, expect } from 'vitest';
import { render } from '@testing-library/react';
import { screen } from '@testing-library/dom';
import App from './App';

describe('App', () => {
  it('renders header with title', () => {
    render(<App />);
    expect(screen.getByText('E-commerce Analytics Dashboard')).toBeInTheDocument();
  });

  it('renders navigation links', () => {
    render(<App />);
    expect(screen.getByText('Catálogo')).toBeInTheDocument();
    expect(screen.getByText('Carrito')).toBeInTheDocument();
    expect(screen.getByText('Login')).toBeInTheDocument();
  });

  it('renders product grid', () => {
    render(<App />);
    expect(screen.getByText('Productos Destacados')).toBeInTheDocument();
    expect(screen.getByText('Producto Demo 1')).toBeInTheDocument();
    expect(screen.getByText('Producto Demo 2')).toBeInTheDocument();
    expect(screen.getByText('Producto Demo 3')).toBeInTheDocument();
    expect(screen.getByText('Producto Demo 4')).toBeInTheDocument();
  });

  it('renders project status section', () => {
    render(<App />);
    expect(screen.getByText('Estado del Proyecto')).toBeInTheDocument();
    expect(screen.getByText('✅ Fase 0: Entorno')).toBeInTheDocument();
    expect(screen.getByText('🔄 Fase 1: Estructura')).toBeInTheDocument();
    expect(screen.getByText('⏳ Fase 2: Catálogo')).toBeInTheDocument();
  });

  it('renders footer', () => {
    render(<App />);
    expect(
      screen.getByText('E-commerce Analytics Dashboard — Proyecto de aprendizaje')
    ).toBeInTheDocument();
  });
});
