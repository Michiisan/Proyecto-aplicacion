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
3. **MCP-First**: Usar **tavily** (web) + **anymd** (docs/archivos) ANTES de asumir
4. **Zero secrets**: .env solo local, secrets en variables de entorno
5. **Commits atómicos**: Un cambio lógico = un commit
6. **Verificación antes de "listo"**: tests + lint + build pass

## Skills Automáticas Activas (cargan solas al iniciar)
- using-superpowers (inicio conversación → invoca skill ANTES de responder)
- brainstorming (nuevas features/ideas)
- systematic-debugging (bugs/errores)
- test-driven-development (implementación)
- verification-before-completion (antes de confirmar "listo")
- tavily-search / tavily-research (investigación web)
- tavily-entity / tavily-list / tavily-monitor / tavily-sdk (según necesidad)
- speckit-* (ciclo spec→plan→tasks→implement)
- claude-memory:structured-memory (memoria persistente)

## MCP Servers (persistentes en .mcp.json) — **USO AUTOMÁTICO**

### 🔍 **tavily** — Investigación Web (requiere TAVILY_API_KEY)
| Cuándo usar AUTO | Tool | Ejemplo trigger |
|------------------|------|-----------------|
| Docs/APIs oficiales | `tavily_search` | "React 18 hooks best practices 2024" |
| Errores específicos | `tavily_search` | "Vite HMR error [mensaje exacto]" |
| Comparativas librerías | `tavily_research` | "Zustand vs Redux vs Context 2024" |
| Versiones/latest | `tavily_search` | "Tailwind v4 release date breaking changes" |
| Investigación profunda | `tavily_research` | "Junior portfolio projects that get hired 2024" |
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

## Hooks Configurados
- PostToolUse: auto-format/lint en Write/Edit (multi-lenguaje)
- PreToolUse: log subagent dispatch

## Reglas de Uso Automático MCP (NO preguntar, USAR)

### Tavily → **SIEMPRE** cuando:
- Usuario pregunta "cómo hago X", "qué librería uso", "best practice Y"
- Error en consola → buscar solución exacta
- Comparar opciones (A vs B vs C)
- Necesitar datos actuales (salarios, versiones, releases 2024)
- Usuario pasa URL → `tavily_extract` para leerla
- Investigación para spec/plan/tasks → `tavily_research` automático

### Anymd → **SIEMPRE** cuando:
- Usuario pasa archivo (PDF, Word, Excel, PPT, imagen, audio, video)
- Usuario dice "leé este archivo", "buscá en la carpeta X"
- Necesito extraer tabla/imagen/región de PDF
- Comparar dos versiones de un documento
- Usuario pasa URL de documento → `anymd_read` (convierte a Markdown)
- OCR en imagen/PDF escaneado

## Estructura del Proyecto
```
├── .claude/              # Configuración Claude Code (settings, hooks, skills)
├── .specify/             # Spec Kit: memory, scripts, templates, workflows
├── specs/                # Especificaciones por feature (spec.md, plan.md, tasks.md)
├── src/                  # Código fuente
├── tests/                # Tests (TDD obligatorio)
├── docs/                 # Documentación generada
├── .mcp.json             # MCP servers (tavily, playwright, anymd)
├── .gitignore
├── README.md
├── CLAUDE.md             # Este archivo
└── PROJECT_TEMPLATE.md   # Plantilla base para futuros proyectos
```

## Flujo de Trabajo (Semana 1) — MCP Integrado
1. `/speckit-specify "E-commerce simple: carrito, checkout mock, admin panel"`
   → **Tavily research auto**: stack, librerías, patrones, errores comunes
2. Responder `speckit-clarify` (max 5 preguntas)
3. `/speckit-plan` → arquitectura, fases, riesgos
   → **Tavily search auto**: decisiones técnicas (routing, state, deploy)
4. `/speckit-tasks` → tareas atómicas TDD para 7 días
5. `/speckit-implement` → test → código → refactor (loop diario)
   → **Tavily search auto** en cada bloque: "cómo implementar X en React 18"
   → **Anymd read auto** si hay docs/referencias locales
6. `/speckit-analyze` → consistencia spec/plan/tasks
7. `verification-before-completion` → tests + lint + build = ✅
8. Deploy a Vercel + README pro + caso de estudio

## Variables de Entorno Requeridas
```powershell
# En Windows (PowerShell) - UNA VEZ:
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

# Tavily CLI (si instalado)
tvly search "query" --depth advanced --max-results 10
tvly research "tema profundo"
tvly extract "https://url.com"

# Anymd CLI (si instalado)
anymd read "archivo.pdf"
anymd search "query" "carpeta/"
```

---
**Última actualización**: 2026-11-27  
**Proyecto**: E-commerce Junior Portfolio (Semana 1 - 7 días)  
**Objetivo**: 1 app completa deployada + código limpio en GitHub para aplicar a Jr. Dev  
**MCP Activos**: tavily (web), anymd (docs), playwright (E2E - timeout actual)