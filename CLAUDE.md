# Proyecto E-Commerce Junior - Instrucciones para Claude Code

## Stack Tecnológico (Semana 1 - Opción A: React E-commerce)
- **Frontend**: React 18 + Vite + Tailwind CSS
- **State**: React Context / Zustand (simple)
- **Storage**: localStorage (mock backend)
- **Testing**: Vitest + React Testing Library
- **Lint/Format**: ESLint + Prettier
- **Deploy**: Vercel / Netlify

## Reglas Obligatorias
1. **TDD siempre**: Test primero (Red-Green-Refactor)
2. **Spec Kit**: speckit-specify → plan → tasks → implement
3. **Tavily para todo**: docs, APIs, errores, best practices, comparativas
4. **Zero secrets**: .env solo local, secrets en variables de entorno
5. **Commits atómicos**: Un cambio lógico = un commit
6. **Verificación antes de "listo"**: tests + lint + build pass

## Skills Automáticas Activas
- using-superpowers (inicio conversación)
- brainstorming (nuevas features)
- systematic-debugging (bugs)
- test-driven-development (implementación)
- verification-before-completion (antes de done)
- tavily-search / tavily-research (investigación web)
- speckit-* (ciclo spec→plan→tasks→implement)

## Hooks Configurados
- PostToolUse: auto-format/lint en Write/Edit (multi-lenguaje)
- PreToolUse: log subagent dispatch

## MCP Servers (persistentes en .mcp.json)
- **tavily**: investigación web automática (requiere TAVILY_API_KEY en env)
- **playwright**: testing E2E / scraping

## Estructura del Proyecto
```
├── .claude/              # Configuración Claude Code (settings, hooks, skills)
├── .specify/             # Spec Kit: memory, scripts, templates, workflows
├── specs/                # Especificaciones por feature (spec.md, plan.md, tasks.md)
├── src/                  # Código fuente
├── tests/                # Tests (TDD obligatorio)
├── docs/                 # Documentación generada
├── .mcp.json             # MCP servers (tavily, playwright)
├── .gitignore
├── README.md
├── CLAUDE.md             # Este archivo
└── PROJECT_TEMPLATE.md   # Plantilla base para futuros proyectos
```

## Flujo de Trabajo (Semana 1)
1. `/speckit-specify "E-commerce simple: carrito, checkout mock, admin panel"` → Tavily investiga auto
2. Responder `speckit-clarify` (max 5 preguntas)
3. `/speckit-plan` → arquitectura, fases, riesgos
4. `/speckit-tasks` → tareas atómicas TDD para 7 días
5. `/speckit-implement` → test → código → refactor (loop diario)
6. `/speckit-analyze` → consistencia spec/plan/tasks
7. `verification-before-completion` → tests + lint + build = ✅
8. Deploy a Vercel + README pro + caso de estudio

## Variables de Entorno Requeridas
```bash
# En Windows (PowerShell):
setx TAVILY_API_KEY "tu-api-key-aqui"

# En .env.local (no commitear):
TAVILY_API_KEY=tu-api-key-aqui
```

## Comandos Útiles
```bash
# Dev
npm run dev           # Vite dev server
npm run test          # Vitest watch mode
npm run test:run      # Vitest single run
npm run lint          # ESLint
npm run format        # Prettier
npm run build         # Build producción

# Spec Kit
/speckit-specify "descripción"
/speckit-plan
/speckit-tasks
/speckit-implement
/speckit-analyze
/speckit-constitution
```

---
**Última actualización**: 2026-11-27  
**Proyecto**: E-commerce Junior Portfolio (Semana 1 - 7 días)  
**Objetivo**: 1 app completa deployada + código limpio en GitHub para aplicar a Jr. Dev