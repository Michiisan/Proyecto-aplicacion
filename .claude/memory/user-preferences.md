---
name: user-preferences
description: Preferencias de código, estilo, herramientas y forma de trabajo del usuario
metadata:
  type: user
---

**Hecho:** Preferencias explícitas del usuario (estudiante Ingeniería Sistemas, background comercio/ventas/marketing, sin experiencia profesional programación)

**Why:** Personalizar el flujo de trabajo, estilo de código, y comunicación para maximizar aprendizaje y resultados

**How to apply:** Aplicar estas preferencias en cada decisión de implementación, explicación, y respuesta

### Estilo de Comunicación
- **Español correcto** con tildes y diéresis (nunca "nao", "loeschen", etc.)
- **Tono mentor senior**: explicar el "por qué", no solo el "qué"
- **Autonomía proactiva**: usar tools sin pedir permiso, decidir y actuar
- **Evidencia antes de afirmaciones**: tests + lint + build = "listo"

### Código y Arquitectura
- **TypeScript strict** siempre (noUnusedLocals, noUnusedParameters, exactOptionalPropertyTypes)
- **Functional components + hooks** (nunca class components)
- **Derived state during render** > useEffect para sincronización
- **Zustand para global state** > Context + useReducer para simple global
- **TanStack Query** para server state (cuando lleguemos a Supabase)
- **React Hook Form + Zod** para formularios
- **Tailwind v4 CSS-first** (OKLCH tokens, @theme, dark mode media query)

### Testing (TDD Obligatorio)
- **Red-Green-Refactor** en cada feature/bugfix
- **Vitest** para unit/integration (jsdom)
- **Playwright** para E2E (checkout, login, admin CRUD)
- **Testing Library** queries: getByRole > getByText > getByTestId
- **Coverage** target: >80% en lógica de negocio

### Git y Commits
- **Conventional commits**: feat:, fix:, chore:, docs:, test:, refactor:, style:
- **Commits atómicos**: un cambio lógico = un commit
- **Branch por feature** (feature/nombre-corto)
- **PR con description** + linked issues + screenshots si UI

### Tools y Automatización
- **MCP automático**: tavily, anymd, playwright, vision - SIN PREGUNTAR
- **Skills automáticas**: brainstorming, systematic-debugging, test-driven-development, verification-before-completion, impeccable, speckit-*
- **Memory persistente**: guardar decisiones, patterns, feedback entre sesiones
- **Telemetría**: hooks loggean metrics a .claude/logs/telemetry.jsonl
- **Format/Lint hooks**: auto-fix en Write/Edit via .claude/settings.json

### Portfolio y Job Prep
- **Cada feature** debe demostrar habilidad real (no tutorial clone)
- **README profesional** + arquitectura + decisions log
- **Deploy real** con dominio + SSL + CI/CD
- **Casos de estudio** para entrevistas: problema → solución → trade-offs → métricas
- **Proyectos que contratan 2026**: e-commerce con payments real, admin dashboard, real-time, tests E2E

### Learning Style
- **Explicar conceptos** cuando uso patterns nuevos (hooks, Zustand, Spec Kit, etc.)
- **Referenciar fuentes 2026** (Tavily research) para best practices actuales
- **Mostrar alternativas** y por qué elegí una (trade-offs)
- **Preguntas de entrevista** integradas en el flujo ("en una entrevista te preguntarían...")

**Links:** [[instructions-user-workflow]], [[project-decisions]], [[mcp-auto-usage]]