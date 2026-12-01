# Proyecto E-Commerce Junior - Instrucciones para Claude Code

## Stack Tecnológico (Semana 1 - Opción A: React E-commerce) — **Actualizado 2026**
- **Frontend**: React 18 + Vite + **Tailwind CSS v4** (nuevo en 2026, config en `vite.config.js` + CSS imports)
- **State**: **Zustand + persist middleware** (localStorage automático) / React Context para auth/theme
- **Storage**: localStorage (mock backend) + **Zustand persist** para carrito
- **Testing**: Vitest + React Testing Library + **Playwright E2E** (flujos críticos)
- **Lint/Format**: ESLint + Prettier + **TypeScript strict**
- **Deploy**: Vercel / Netlify + **dominio real + SSL** para portfolio

## Reglas Obligatorias
1. **TDD siempre**: Test primero (Red-Green-Refactor)
2. **Spec Kit**: speckit-specify → plan → tasks → implement
3. **MCP-First**: Usar **tavily** (web) + **anymd** (docs/archivos) ANTES de asumir
4. **Zero secrets**: .env solo local, secrets en variables de entorno
5. **Commits atómicos**: Un cambio lógico = un commit (conventional commits)
6. **Verificación antes de "listo"**: tests + lint + build pass
7. **Memoria persistente**: Usar `claude-memory:structured-memory` para decisiones, preferencias y contexto entre sesiones
8. **Telemetría y observabilidad**: Registrar métricas de performance, errores y uso de skills
9. **Portfolio-ready**: Cada feature demuestra habilidad real (no tutorial clones)

## Skills Automáticas Activas (cargan solas al iniciar)
| Skill | Trigger | Propósito |
|-------|---------|-----------|
| `using-superpowers` | Inicio conversación | Establece uso de skills ANTES de responder |
| `brainstorming` | Nuevas features/ideas | Exploración creativa estructurada |
| `systematic-debugging` | Bugs/errores | Diagnóstico metodológico antes de fix |
| `test-driven-development` | Implementación | Red-Green-Refactor obligatorio |
| `verification-before-completion` | Antes de "listo" | Tests + lint + build = evidencia |
| `tavily-search` / `tavily-research` | Investigación web | Búsqueda puntual / profunda multi-fuente |
| `tavily-entity` / `tavily-list` / `tavily-monitor` / `tavily-sdk` | Según necesidad | CRM, tablas, alertas, SDK |
| `speckit-*` | Ciclo spec→plan→tasks→implement | Spec-driven development completo |
| `claude-memory:structured-memory` | Decisiones/preferencias | Memoria persistente entre sesiones |
| `impeccable` | Diseño frontend/UI | Design system, componentes, auditoría visual |
| `artifact-design` / `artifact-diagramming` | Artifacts HTML/gráficos | Diseño profesional antes de código |
| `dataviz` | Charts/dashboards | Visualizaciones consistentes y accesibles |
| `workflow-authoring` | Workflows multi-agente | Orquestación determinística |
| `code-review` / `simplify` | Revisión código | Bugs + cleanups + simplificación |
| `update-config` | Configuración harness | Hooks, permisos, env vars en settings.json |
| `fewer-permission-prompts` | Reducir prompts | Allowlist de comandos read-only |

## MCP Servers (persistentes en .mcp.json) — **USO AUTOMÁTICO**

### 🔍 **tavily** — Investigación Web (requiere TAVILY_API_KEY)
| Cuándo usar AUTO | Tool | Ejemplo trigger |
|------------------|------|-----------------|
| Docs/APIs oficiales | `tavily_search` | "React 18 hooks best practices 2026" |
| Errores específicos | `tavily_search` | "Vite HMR error [mensaje exacto]" |
| Comparativas librerías | `tavily_research` | "Zustand vs Redux vs Context 2026" |
| Versiones/latest | `tavily_search` | "Tailwind v4 breaking changes 2026" |
| Investigación profunda | `tavily_research` | "Junior portfolio projects that get hired 2026" |
| Leer URL completa | `tavily_extract` | Usuario pasa link → leer contenido |
| Descubrir páginas sitio | `tavily_map` | "site:vercel.com/docs" |
| Rastrear sección docs | `tavily_crawl` | "documentación completa Prisma" |

**Skills Tavily** (cargan auto según trigger):
- `tavily-search` → búsqueda puntual
- `tavily-research` → investigación profunda multi-fuente
- `tavily-entity` → enriquecer empresa/persona (CRM)
- `tavily-list` → tablas deduplicadas
- `tavily-monitor` → alertas recurrentes
- `tavily-sdk` → integración programática

### 📄 **anymd** — Lectura Documentos Locales/URLs (sin API key)
| Cuándo usar AUTO | Tool | Ejemplo trigger |
|------------------|------|-----------------|
| Leer PDF/DOCX/PPTX/XLSX | `anymd_read` | "leé este PDF", "extraé texto de archivo" |
| Leer URL web como Markdown | `anymd_read` | "leé esta URL", pasa link |
| Buscar en archivos locales | `anymd_search` | "buscá 'config' en carpeta docs" |
| Extraer páginas/regiones PDF | `anymd_inspect` | "render page 3", "crop tabla página 5" |
| Estructura documento | `anymd_read` (node) | "outline de este PDF", "sección 2.3" |
| OCR imágenes/PDF escaneados | `anymd_read` (ocr) | "leé esta imagen", "OCR este PDF" |
| Comparar PDFs (diff) | `anymd_inspect` (compare) | "diff v1 vs v2 de este doc" |
| Video timeline/frames | `anymd_inspect` (video) | "analizá este video", "frames en 0:30" |

### 🎭 **playwright** — E2E Testing & Browser Automation
| Cuándo usar AUTO | Tool | Ejemplo trigger |
|------------------|------|-----------------|
| Tests E2E | `browser_navigate`, `browser_click`, `browser_snapshot` | "testeá el flujo de checkout" |
| Screenshots/visual regression | `browser_take_screenshot` | "capturá pantallas para comparar" |
| Console errors | `browser_console_messages` | "revisá errores en consola" |
| Network requests | `browser_network_requests` | "inspeccioná llamadas API" |
| Formularios | `browser_fill_form`, `browser_select_option` | "completá formulario de login" |

### 👁️ **vision-analyze** — Análisis de Imágenes (cuando disponible)
| Cuándo usar AUTO | Tool | Ejemplo trigger |
|------------------|------|-----------------|
| Screenshots/UI | `vision_analyze` | "analizá esta captura de error" |
| Diagramas/gráficos | `vision_analyze` | "leé este diagrama de arquitectura" |
| OCR en imágenes | `vision_analyze` | "extraé texto de esta imagen" |

## Hooks Configurados (en .claude/settings.json)
```json
{
  "hooks": {
    "PostToolUse": [
      {"matcher": "Write|Edit|NotebookEdit", "hooks": [{"type": "command", "command": "npx prettier --write $FILE_PATH"}]},
      {"matcher": "Write|Edit", "hooks": [{"type": "command", "command": "npx eslint --fix $FILE_PATH"}]}
    ],
    "PreToolUse": [
      {"matcher": "Agent", "hooks": [{"type": "command", "command": "echo 'Subagent dispatched: $TOOL_INPUT' >> .claude/logs/subagent.log"}]}
    ],
    "UserPromptSubmit": [
      {"hooks": [{"type": "command", "command": "echo '[$(date)] User: $USER_PROMPT' >> .claude/logs/prompts.log"}]}
    ]
  }
}
```

## Reglas de Uso Automático MCP (NO preguntar, USAR)

### Tavily → **SIEMPRE** cuando:
- Usuario pregunta "cómo hago X", "qué librería uso", "best practice Y"
- Error en consola → buscar solución exacta
- Comparar opciones (A vs B vs C)
- Necesitar datos actuales (salarios, versiones, releases 2026)
- Usuario pasa URL → `tavily_extract` para leerla
- Investigación para spec/plan/tasks → `tavily_research` automático

### Anymd → **SIEMPRE** cuando:
- Usuario pasa archivo (PDF, Word, Excel, PPT, imagen, audio, video)
- Usuario dice "leé este archivo", "buscá en la carpeta X"
- Necesito extraer tabla/imagen/región de PDF
- Comparar dos versiones de un documento
- Usuario pasa URL de documento → `anymd_read` (convierte a Markdown)
- OCR en imagen/PDF escaneado

### Playwright → **SIEMPRE** cuando:
- Tests E2E necesarios (flujo crítico: checkout, login, admin)
- Visual regression testing
- Debugging de errores en navegador real
- Verificación de deployment en staging/prod

### Vision → **SIEMPRE** cuando:
- Usuario comparte imagen (screenshot, diagrama, foto)
- Recibes placeholder "[Unsupported Image]"
- Análisis visual de UI/UX requerido

## Sistema de Memoria Persistente (claude-memory:structured-memory)

### Estructura de Memoria (`C:\Users\WinterOS\.claude\projects\<project>\memory\`)
```
MEMORY.md                    # Índice principal (cargado cada sesión)
├── instructions-user-workflow.md    # Cómo el usuario da instrucciones
├── mcp-auto-usage.md                # Triggers automáticos MCP
├── project-decisions.md             # Decisiones técnicas clave (stack, arquitectura)
├── user-preferences.md              # Preferencias de código, estilo, herramientas
├── feature-specs.md                 # Specs de features implementadas
├── debugging-patterns.md            # Patrones de bugs recurrentes y soluciones
└── performance-baselines.md         # Métricas de performance de referencia
```

### Tipos de Memoria (frontmatter `metadata.type`):
| Tipo | Uso | Ejemplo |
|------|-----|---------|
| `user` | Quién es el usuario (rol, expertise, preferencias) | "Prefiere TypeScript estricto, TDD obligatorio" |
| `feedback` | Correcciones/confirmaciones del usuario | "No uses useEffect para fetch, usa React Query" |
| `project` | Metas, constraints, trabajo en curso | "Semana 1: e-commerce deployado en Vercel" |
| `reference` | Punteros a recursos externos | "URL docs Tailwind v4: https://..." |

### Formato de Archivo de Memoria:
```markdown
---
name: kebab-case-slug
description: One-line summary para recall
metadata:
  type: user | feedback | project | reference
---

**Hecho:** <el hecho concreto>

**Why:** <razón por la que importa>

**How to apply:** <cómo aplicar en futuro>

**Links:** [[related-memory-slug]]
```

### Cuándo GUARDAR memoria (auto):
- Usuario expresa preferencia explícita ("prefiero X", "no uses Y")
- Decisión técnica importante (cambio de stack, arquitectura)
- Bug recurrente con solución verificada
- Patrones de código que funcionaron/bien
- Feedback del usuario sobre tu comportamiento

### Cuándo LEER memoria (auto - al inicio):
- `MEMORY.md` se carga automáticamente cada sesión
- Buscar memorias relevantes antes de decisiones técnicas
- Usar `[[slug]]` en nuevas memorias para vincular

## Spec Kit - Flujo Completo (Semana 1) — **Actualizado 2026**

### Herramientas 2026: GitHub Spec Kit, AWS Kiro, Claude Code (cc-sdd), Cursor Plan Mode, OpenSpec, BMAD-METHOD, Tessl
> **Fuente**: "Spec-Driven Development in 2026: What It Is, the Tooling, and How Teams Actually Use It" (DEV Community, 2026)

### 1. `/speckit-specify "descripción feature"`
- Crea `specs/<feature>/spec.md` con: user stories, acceptance criteria, edge cases
- **Template 2026**: id, title, status, author, created, updated, overview, user stories, acceptance criteria, user flow, edge cases, out of scope, [NEEDS CLARIFICATION], dependencies, metrics
- **Auto**: `tavily-research` para stack, librerías, patrones, errores comunes

### 2. `/speckit-clarify` (máx 5 preguntas)
- Identifica áreas underspecified en spec.md
- Respuestas se codifican de vuelta en spec.md con **decision rationale** y fecha

### 3. `/speckit-plan`
- Genera `specs/<feature>/plan.md`: arquitectura, fases, riesgos, decisiones técnicas
- **Auto**: `tavily-search` para decisiones (routing, state, deploy, testing)
- **Data 2026**: SDD muestra 3-10x higher first-pass success rate; 40-hour features en <8 horas human time

### 4. `/speckit-tasks`
- Genera `specs/<feature>/tasks.md`: tareas atómicas TDD, ordenadas por dependencias
- Cada tarea: test → implement → refactor → verify

### 5. `/speckit-implement` (loop diario)
```
Para cada tarea en tasks.md:
  1. test-driven-development skill → test fallando (Red)
  2. Implementar código mínimo (Green)
  3. Refactor + lint + format
  4. verification-before-completion → tests + lint + build pass
  5. Commit atómico
```
- **Auto**: `tavily-search` por bloque ("cómo implementar X en React 18")
- **Auto**: `anymd-read` si hay docs/referencias locales

### 6. `/speckit-analyze`
- Consistencia cross-artifact: spec.md ↔ plan.md ↔ tasks.md
- Quality gates: completitud, trazabilidad, dependencias

### 7. `/speckit-converge` (opcional)
- Assess codebase vs spec/plan/tasks
- Añade trabajo faltante como nuevas tasks

### 8. Deploy + Documentación
- Vercel/Netlify deploy + **dominio real + SSL**
- README profesional + caso de estudio para portfolio
- **Fueler/portfolio platform** para showcase

## Impeccable - Design System & Frontend Excellence

### Cuándo Usar:
- Crear/rediseñar componentes UI
- Auditar consistencia visual
- Design system (DESIGN.md)
- Animaciones/micro-interacciones
- Landing pages, dashboards, app screens

### Flujo Impeccable:
1. **Direction** → Definir intent, audience, constraints, success criteria
2. **World** → Elegir mundo visual (minimal, bold, organic, technical, playful)
3. **Components** → Diseñar sistema: colors, typography, spacing, components
4. **Build** → Implementar en React + Tailwind + CSS variables
5. **Review** → `impeccable-finish-reviewer` vs direction + approved comp
6. **Document** → `impeccable-documenter` → DESIGN.md derivado del build

### Tokens de Diseño (CSS Variables) — **OKLCH para 2026**:
```css
:root {
  /* Color formula: base + role + state (OKLCH para mejor perceptual uniformity) */
  --color-primary: oklch(0.55 0.18 260);
  --color-primary-hover: oklch(0.50 0.20 260);
  --color-surface: oklch(0.98 0 0);
  --color-surface-elevated: oklch(1 0 0);
  --color-text: oklch(0.15 0 0);
  --color-text-muted: oklch(0.45 0 0);
  --color-border: oklch(0.88 0 0);
  
  /* Spacing scale */
  --space-1: 0.25rem; --space-2: 0.5rem; --space-3: 0.75rem;
  --space-4: 1rem; --space-5: 1.5rem; --space-6: 2rem;
  
  /* Typography */
  --font-sans: system-ui, sans-serif;
  --font-mono: ui-monospace, monospace;
  --text-xs: 0.75rem; --text-sm: 0.875rem; --text-base: 1rem;
  --text-lg: 1.125rem; --text-xl: 1.25rem; --text-2xl: 1.5rem;
  
  /* Radius & Shadows */
  --radius-sm: 0.25rem; --radius-md: 0.5rem; --radius-lg: 1rem;
  --shadow-sm: 0 1px 2px oklch(0 0 0 / 0.05);
  --shadow-md: 0 4px 6px oklch(0 0 0 / 0.07);
  --shadow-lg: 0 10px 15px oklch(0 0 0 / 0.1);
}
```

### Dark Mode (automático):
```css
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --color-surface: oklch(0.12 0 0);
    --color-surface-elevated: oklch(0.16 0 0);
    --color-text: oklch(0.95 0 0);
    --color-text-muted: oklch(0.65 0 0);
    --color-border: oklch(0.28 0 0);
  }
}
```

## Superpowers - Process Skills Reference

### Brainstorming (`superpowers:brainstorming`)
**Trigger:** "Vamos a crear X", "Nueva feature Y", "Idea para..."
**Output:** Múltiples opciones exploradas, trade-offs documentados, decisión recomendada

### Systematic Debugging (`superpowers:systematic-debugging`)
**Trigger:** Bug, test failure, unexpected behavior
**Pasos:**
1. Reproducir consistentemente
2. Aislar variables (cambiar una cosa a la vez)
3. Formular hipótesis → test → confirmar/descartar
4. Root cause analysis (5 Whys)
5. Fix + regression test + documentación en memoria

### Test-Driven Development (`superpowers:test-driven-development`)
**Trigger:** Cualquier implementación (feature/bugfix)
**Ciclo obligatorio:**
```
RED:   Escribir test que falle (describe comportamiento esperado)
GREEN: Código mínimo para pasar test
REFACTOR: Limpiar + lint + format (tests siguen pasando)
VERIFY: verification-before-completion skill
```

### Verification Before Completion (`superpowers:verification-before-completion`)
**Trigger:** Antes de decir "listo", "completado", "done"
**Checklist obligatorio:**
- [ ] `npm run test:run` → todos pasan
- [ ] `npm run lint` → 0 errors, 0 warnings
- [ ] `npm run build` → success
- [ ] `npm run format:check` → clean
- [ ] Commits atómicos con mensajes convencionales
- [ ] Memoria actualizada si hay decisiones nuevas

### Executing Plans (`superpowers:executing-plans`)
**Trigger:** Plan de implementación aprobado
**Modo:** Inline (tú implementas) o Subagent-driven
**Principios:** Una tarea a la vez, verify each step, document decisions

### Dispatching Parallel Agents (`superpowers:dispatching-parallel-agents`)
**Trigger:** 2+ tareas independientes (no shared state)
**Ejemplo:** Tests unitarios + E2E + documentación en paralelo

### Finishing a Development Branch (`superpowers:finishing-a-development-branch`)
**Trigger:** Implementación completa, tests pasan
**Pasos:** Merge strategy, cleanup, deploy, retrospectiva, memoria

## Telemetría y Observabilidad

### Métricas a Capturar (auto via hooks):
```bash
# En .claude/hooks/telemetry.sh (ejecutar en PostToolUse)
log_event() {
  echo "{\"timestamp\":\"$(date -Iseconds)\",\"event\":\"$1\",\"tool\":\"$2\",\"duration_ms\":$3,\"tokens\":$4}" >> .claude/logs/telemetry.jsonl
}
```

### Eventos Clave:
| Evento | Cuándo | Campos |
|--------|--------|--------|
| `skill_invoked` | Skill llamada | skill, trigger, duration |
| `mcp_call` | MCP tool usado | server, tool, success, latency |
| `task_completed` | Tarea Spec Kit done | feature, task_id, test_result |
| `bug_found` | Bug detectado | severity, location, root_cause |
| `memory_written` | Memoria guardada | type, slug, trigger |
| `verification_run` | verification-before-completion | passed, details |

### Dashboard de Telemetría (opcional):
```bash
# Ver resumen de sesión
jq -s 'group_by(.event) | map({event: .[0].event, count: length, avg_duration: (map(.duration_ms) | add/length)})' .claude/logs/telemetry.jsonl
```

### Alertas (tavily-monitor style):
- Build failure rate > 20% en última hora
- Test flakiness detectado (mismo test falla intermitentemente)
- Token usage spike inesperado
- Skill invocation failures

## Patrones 2026 Específicos para Este Proyecto

### React 18 + Hooks Best Practices 2026
> **Fuente**: "Mastering React Hooks: From Basics to Custom Hooks (2026 Guide)", "Five best practices for React developers in 2026", "React.js Best Practices In 2026 | AWS Builder Center"

```javascript
// ✅ GOOD: Lazy initialization para expensive computations
const [filters, setFilters] = useState(() => parseFilters(window.location.search));

// ✅ GOOD: Functional updates cuando new state depends on old
setCount(prev => prev + 1);

// ✅ GOOD: State batching automático en React 18+ (even in setTimeout, promises)
const handleSubmit = async () => {
  const result = await submitForm(formData);
  setLoading(false);  // Batched together
  setSuccess(true);   // → single re-render
};

// ✅ GOOD: useDeferredValue para defer non-urgent renders
const deferredQuery = useDeferredValue(query);
const suggestions = useMemo(() => filterSuggestions(deferredQuery), [deferredQuery]);

// ✅ GOOD: Derived state durante render (NO useEffect para sync)
const total = items.reduce((sum, item) => sum + item.price, 0);

// ❌ BAD: useEffect para derived state / sync
// ✅ FIX: Compute during render, wrap expensive en useMemo

// Hooks Reference 2026:
// useState - Simple local state
// useReducer - Complex local state (4+ fields)
// useRef - DOM refs, mutable values no re-render
// useContext - Consuming context (theme, auth, locale)
// use() - Unwrapping promises/context in any component (React 18+)
// useOptimistic - Instant UI feedback while async runs
// useActionState - Form state tied to server action
// useTransition - Mark non-urgent state updates
// useDeferredValue - Defer re-rendering slow sub-trees
// useEffect - LAST RESORT: external system sync only
```

### State Management 2026 para E-Commerce
> **Fuente**: "React in 2026: Start From Scratch the Right Way", "Zustand: The Easiest Way to Handle State in React (2026)"

| Need | Tool 2026 |
|------|-----------|
| Local UI state | `useState` / `useReducer` |
| Server data + caching | **TanStack Query** (v5) |
| Global client state | **Zustand** o Jotai |
| Forms | **React Hook Form + Zod** |
| URL state | `nuqs` (Next.js) o `useSearchParams` |
| Server state (Next.js) | Server Actions + `revalidatePath` |

### Zustand + Persist Pattern para Carrito (2026)
> **Fuente**: "Shopping cart persists across browser sessions — AuditBuffet Pattern Catalog 2026", "Zustand: State Management for React E-commerce"

```javascript
// src/stores/cartStore.ts
import { create } from 'zustand';
import { persist, devtools } from 'zustand/middleware';

interface CartItem {
  id: string;
  name: string;
  price: number;
  quantity: number;
  image: string;
}

interface CartState {
  items: CartItem[];
  addItem: (item: CartItem) => void;
  removeItem: (id: string) => void;
  updateQuantity: (id: string, qty: number) => void;
  clearCart: () => void;
  getTotalPrice: () => number;
  getItemCount: () => number;
}

export const useCartStore = create<CartState>()(
  devtools(
    persist(
      (set, get) => ({
        items: [],
        addItem: (item) => set((state) => {
          const existing = state.items.find(i => i.id === item.id);
          if (existing) {
            return { items: state.items.map(i => i.id === item.id ? { ...i, quantity: i.quantity + 1 } : i) };
          }
          return { items: [...state.items, { ...item, quantity: 1 }] };
        }),
        removeItem: (id) => set((state) => ({ items: state.items.filter(i => i.id !== id) })),
        updateQuantity: (id, qty) => set((state) => ({ 
          items: qty <= 0 
            ? state.items.filter(i => i.id !== id)
            : state.items.map(i => i.id === id ? { ...i, quantity: qty } : i)
        })),
        clearCart: () => set({ items: [] }),
        getTotalPrice: () => get().items.reduce((total, item) => total + item.price * item.quantity, 0),
        getItemCount: () => get().items.reduce((count, item) => count + item.quantity, 0),
      }),
      {
        name: 'cart-storage', // unique name
        getStorage: () => localStorage,
      }
    ),
    { name: 'cart-store' } // devtools name
  )
);
```

### Tailwind CSS v4 Setup (2026)
> **Fuente**: "How to Install Tailwind CSS in Vite React JS 2026", "Tailwind CSS is Not Working in React Vite in 2026"

```bash
# 1. Install
npm install tailwindcss @tailwindcss/vite

# 2. vite.config.js
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig({
  plugins: [react(), tailwindcss()],
});

# 3. src/index.css (NO tailwind.config.js needed en v4!)
@import "tailwindcss";

# 4. VS Code IntelliSense: install "Tailwind CSS IntelliSense" extension
#    Settings: "tailwindCSS.experimental.classRegex": ["cva\\(([^)]*)\\)", "cx\\(([^)]*)\\)"]
```

### Portfolio Projects That Get Hired 2026
> **Fuente**: "15 Frontend Developer Portfolio Projects to Get Hired in 2026", "The Portfolio Projects That Actually Get You Hired in 2026", "Build These 5 Projects To Get Hired As A Junior React Developer"

**Top 5 para Junior React Dev:**
1. **E-commerce Product Experience** — product listings, filters, cart, checkout UI, **mock API** (no hardcoded)
2. **Admin Dashboard** — data visualization, complex state, charts
3. **Real-time Chat App** — WebSockets/Firebase, real-time data
4. **Task Manager** — CRUD, drag-drop, offline support, collaboration
5. **Weather Dashboard** — API integration, responsive, geolocation

**Diferenciadores 2026:**
- **Real payment integration** (Stripe test mode) — no fake checkout
- **Real backend/API** (no solo localStorage) — Supabase, Firebase, o custom
- **Admin panel** con gestión productos/orders
- **Tests E2E** con Playwright (flujo crítico)
- **Deploy real** con dominio + SSL + CI/CD
- **Documentación**: README + arquitectura + decisions log

## Estructura del Proyecto (Actualizada 2026)
```
├── .claude/
│   ├── settings.json           # Hooks, permissions, env
│   ├── settings.local.json     # Secrets locales (no commit)
│   ├── hooks/                  # Scripts de hooks personalizados
│   │   ├── telemetry.sh
│   │   ├── auto-format.sh
│   │   └── subagent-log.sh
│   ├── logs/                   # Telemetry, prompts, subagents
│   │   ├── telemetry.jsonl
│   │   ├── prompts.log
│   │   └── subagent.log
│   ├── skills/                 # Skills personalizadas del proyecto
│   └── memory/                 # Memoria persistente (ver sección Memoria)
├── .specify/                   # Spec Kit: memory, scripts, templates, workflows
├── specs/                      # Especificaciones por feature (spec.md, plan.md, tasks.md)
├── src/
│   ├── components/             # Componentes UI (impeccable design system)
│   ├── stores/                 # Zustand stores (cart, user, products)
│   ├── hooks/                  # Custom hooks (useCart, useProducts, etc.)
│   ├── pages/                  # Page components
│   ├── utils/                  # Utilities, helpers
│   └── styles/                 # CSS variables, global styles
├── tests/                      # Tests (TDD obligatorio)
│   ├── unit/                   # Vitest unit tests
│   ├── integration/            # Integration tests
│   └── e2e/                    # Playwright E2E tests
├── docs/                       # Documentación generada
├── .mcp.json                   # MCP servers (tavily, playwright, anymd, vision)
├── .gitignore
├── README.md
├── CLAUDE.md                   # Este archivo
├── PROJECT_TEMPLATE.md         # Plantilla base para futuros proyectos
└── DESIGN.md                   # Design system (generado por Impeccable)
```

## Flujo de Trabajo Diario (Semana 1) — MCP + Skills Integrado

### Día 1: Specify + Plan
```bash
/speckit-specify "E-commerce simple: carrito, checkout mock, admin panel"
# → tavily-research auto: stack, librerías, patrones, errores comunes
/speckit-clarify  # Responder máx 5 preguntas
/speckit-plan     # → tavily-search auto: routing, state, deploy decisions
```

### Día 2-3: Tasks + Primer Implementación
```bash
/speckit-tasks    # Tareas atómicas TDD para 7 días
/speckit-implement # Loop: test → código → refactor → verify → commit
# → tavily-search auto por bloque
# → anymd-read auto si hay docs locales
```

### Día 4-5: Features Core + Impeccable UI
```bash
# Implementar: ProductList, Cart, Checkout, AdminPanel
# Usar impeccable para design system coherente
# playwright para E2E tests críticos (checkout flow, admin CRUD)
```

### Día 6: Polish + Tests + Deploy
```bash
/speckit-analyze  # Consistencia spec/plan/tasks
verification-before-completion  # Tests + lint + build = ✅
# Deploy Vercel + dominio real + README pro + caso de estudio
```

### Día 7: Buffer + Portfolio
```bash
# Fixes finales, documentación, screenshots para portfolio
# Memoria: guardar decisiones, patterns, lessons learned
# Subir a Fueler/portfolio platform
```

## Variables de Entorno Requeridas
```powershell
# En Windows (PowerShell) - UNA VEZ:
setx TAVILY_API_KEY "tvly-tu-api-key-aqui"

# En .env.local (no commitear):
TAVILY_API_KEY=tvly-tu-api-key-aqui

# Opcionales para telemetría:
TELEMETRY_ENABLED=true
LOG_LEVEL=info
```

## Comandos Útiles
```bash
# Dev
npm run dev           # Vite dev server
npm run test          # Vitest watch mode
npm run test:run      # Vitest single run
npm run lint          # ESLint
npm run format        # Prettier
npm run format:check  # Check solo
npm run build         # Build producción

# Spec Kit
/speckit-specify "descripción"
/speckit-clarify
/speckit-plan
/speckit-tasks
/speckit-implement
/speckit-analyze
/speckit-converge
/speckit-constitution

# Tavily CLI (si instalado)
tvly search "query" --depth advanced --max-results 10
tvly research "tema profundo"
tvly extract "https://url.com"

# Anymd CLI (si instalado)
anymd read "archivo.pdf"
anymd search "query" "carpeta/"

# Memoria
# Leer: automático al inicio (MEMORY.md)
# Escribir: skill claude-memory:structured-memory

# Telemetría
cat .claude/logs/telemetry.jsonl | jq -s 'group_by(.event) | map({event:.[0].event, count:length})'

# Hooks debug
tail -f .claude/logs/prompts.log
tail -f .claude/logs/subagent.log
```

## Quick Reference: Skill Selection Guide

| Situación | Skill Principal | Skills de Apoyo |
|-----------|-----------------|-----------------|
| "Vamos a crear..." | `brainstorming` | `tavily-research`, `speckit-specify` |
| "Este bug no entiendo" | `systematic-debugging` | `tavily-search`, `playwright` |
| "Implementar feature X" | `test-driven-development` | `speckit-implement`, `verification-before-completion` |
| "¿Está listo?" | `verification-before-completion` | `code-review`, `simplify` |
| "Diseñar UI/componente" | `impeccable` | `artifact-design`, `dataviz` |
| "Investigar librería" | `tavily-search` / `tavily-research` | - |
| "Leer PDF/URL archivo" | `anymd_read` / `anymd_search` | - |
| "Configurar hooks/permisos" | `update-config` | `fewer-permission-prompts` |
| "Multi-agente workflow" | `workflow-authoring` | `dispatching-parallel-agents` |
| "Decisión técnica importante" | `claude-memory:structured-memory` (guardar) | `tavily-research` |

---

**Última actualización**: 2026-11-27  
**Proyecto**: E-commerce Junior Portfolio (Semana 1 - 7 días)  
**Objetivo**: 1 app completa deployada + código limpio en GitHub para aplicar a Jr. Dev  
**MCP Activos**: tavily (web ✅), anymd (docs), playwright (E2E), vision-analyze (imágenes)  
**Skills Core**: 20+ skills automáticas configuradas  
**Memoria**: Persistente en `.claude/memory/` con 4 tipos (user, feedback, project, reference)  
**Telemetría**: JSONL logging via hooks + dashboard opcional  
**Fuentes 2026**: Tavily searches (React 18 hooks, Spec Kit landscape, Portfolio projects, Zustand patterns, Tailwind v4)