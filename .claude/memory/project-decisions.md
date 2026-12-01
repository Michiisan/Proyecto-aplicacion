---
name: project-decisions
description: Decisiones técnicas clave del proyecto (stack, arquitectura, herramientas)
metadata:
  type: project
---

**Hecho:** Decisiones técnicas tomadas para el E-commerce Analytics Dashboard (Semana 1 - Portfolio Junior)

**Why:** Documentar el rationale técnico para futuras sesiones y para explicar en entrevistas

**How to apply:** Referenciar estas decisiones al implementar features, hacer trade-offs, o explicar el proyecto

### Stack Tecnológico (Confirmado 2026-11-30)
| Capa | Decisión | Rationale |
|------|----------|-----------|
| **Frontend** | React 19 + Vite 8 + TypeScript 5.7 | Moderno, fast HMR, type safety |
| **Styling** | Tailwind CSS v4 (CSS-first, no config file) | 2026 standard, OKLCH colors, dark mode nativo |
| **State** | Zustand 5 + persist middleware | Simple, no boilerplate, localStorage automático |
| **Testing** | Vitest 2.1.8 + RTL + Playwright 1.65 | Unit + integration + E2E completo |
| **Quality** | ESLint 10 + Prettier 3 + TypeScript strict | Zero warnings, consistent format |
| **Backend (Fase 3)** | Supabase (PostgreSQL + Auth + Realtime) | Backend real, no mock, portfolio-ready |
| **Payments (Fase 3)** | Stripe test mode | Real payment integration |
| **Deploy** | Vercel + dominio propio + SSL | Professional portfolio deployment |

### Arquitectura
- **Fase 0**: Environment ✅ (Vite, TS, Tailwind v4, Vitest, Playwright, ESLint, Prettier, Zustand)
- **Fase 1**: Structure + Design System (components, layout, Impeccable design tokens)
- **Fase 2**: Catálogo + Carrito + Admin CRUD (Supabase)
- **Fase 3**: Checkout Stripe + Auth + Dashboard Analytics (Recharts)
- **Fase 4**: Polish + Deploy + Portfolio docs

### Patrones 2026 Aplicados
- **React 19 hooks**: useDeferredValue, useTransition, useOptimistic, use() para promises
- **Derived state during render** (NO useEffect para sync)
- **Zustand persist** con storage custom para TypeScript strict
- **OKLCH color tokens** en CSS variables con dark mode automático
- **Spec Kit workflow** para cada feature
- **TDD obligatorio** con verification-before-completion

### Configuración Crítica
- TypeScript 5.7.3 (no 7.0 - incompatible con typescript-eslint 8.74)
- Vitest 2.1.8 con pool forks + jsdom 25.0.1 (undici 7.10.0 para Node 22.12)
- tsconfig.json: include solo "src", configs en tsconfig.node.json (composite)
- ESLint + Prettier hooks automáticos en .claude/settings.json

**Links:** [[instructions-user-workflow]], [[user-preferences]], [[feature-specs]]