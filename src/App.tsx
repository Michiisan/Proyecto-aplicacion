function App() {
  return (
    <div className="min-h-screen bg-surface text-text">
      <header className="border-b border-border bg-surface-elevated sticky top-0 z-50">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <h1 className="text-xl font-semibold text-text">E-commerce Analytics Dashboard</h1>
            <nav className="flex items-center gap-4">
              <a href="#" className="text-sm text-text-muted hover:text-text transition-colors">
                Catálogo
              </a>
              <a href="#" className="text-sm text-text-muted hover:text-text transition-colors">
                Carrito
              </a>
              <a href="#" className="text-sm text-text-muted hover:text-text transition-colors">
                Login
              </a>
            </nav>
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <section className="mb-12">
          <h2 className="text-3xl font-bold text-text mb-4">Productos Destacados</h2>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
            {[
              {
                id: 1,
                name: 'Producto Demo 1',
                price: 29.99,
                image: 'https://via.placeholder.com/300',
              },
              {
                id: 2,
                name: 'Producto Demo 2',
                price: 49.99,
                image: 'https://via.placeholder.com/300',
              },
              {
                id: 3,
                name: 'Producto Demo 3',
                price: 19.99,
                image: 'https://via.placeholder.com/300',
              },
              {
                id: 4,
                name: 'Producto Demo 4',
                price: 39.99,
                image: 'https://via.placeholder.com/300',
              },
            ].map(product => (
              <article
                key={product.id}
                className="bg-surface-elevated rounded-lg border border-border overflow-hidden shadow-sm hover:shadow-md transition-shadow"
              >
                <img src={product.image} alt={product.name} className="w-full h-48 object-cover" />
                <div className="p-4">
                  <h3 className="font-medium text-text mb-2">{product.name}</h3>
                  <div className="flex items-center justify-between">
                    <span className="text-lg font-semibold text-primary">
                      ${product.price.toFixed(2)}
                    </span>
                    <button className="px-3 py-1.5 bg-primary text-white text-sm rounded-md hover:bg-primary-hover transition-colors">
                      Añadir
                    </button>
                  </div>
                </div>
              </article>
            ))}
          </div>
        </section>

        <section className="bg-surface-elevated border border-border rounded-lg p-6">
          <h2 className="text-2xl font-bold text-text mb-4">Estado del Proyecto</h2>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 text-sm">
            <div className="space-y-2">
              <h3 className="font-medium text-text">✅ Fase 0: Entorno</h3>
              <p className="text-text-muted">
                Vite + React 18 + TypeScript + Tailwind v4 configurado
              </p>
            </div>
            <div className="space-y-2">
              <h3 className="font-medium text-text">🔄 Fase 1: Estructura</h3>
              <p className="text-text-muted">Componentes base, layout, design system</p>
            </div>
            <div className="space-y-2">
              <h3 className="font-medium text-text">⏳ Fase 2: Catálogo</h3>
              <p className="text-text-muted">Productos, búsqueda, filtros (próximo)</p>
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t border-border bg-surface-elevated mt-12">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
          <p className="text-sm text-text-muted text-center">
            E-commerce Analytics Dashboard — Proyecto de aprendizaje
          </p>
        </div>
      </footer>
    </div>
  );
}

export default App;
