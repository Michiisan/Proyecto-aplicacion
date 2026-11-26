#!/usr/bin/env powershell
<#
.SYNOPSIS
    Crea estructura completa de proyecto IA-First con Tavily + Spec Kit
.DESCRIPTION
    Genera toda la carpeta .claude/, .specify/, specs/, configs, hooks, skills
    Listo para usar con Claude Code inmediatamente.
.PARAMETER ProjectPath
    Ruta donde crear el proyecto (default: directorio actual)
.PARAMETER ProjectName
    Nombre del proyecto (para CLAUDE.md, README.md)
.PARAMETER Language
    Lenguaje principal: rust, go, python, typescript, javascript, lua, csharp
.EXAMPLE
    .\setup-ai-project.ps1 -ProjectPath "C:\Proyectos\mi-app" -ProjectName "MiApp" -Language typescript
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectPath = ".",

    [Parameter(Mandatory=$false)]
    [string]$ProjectName = "NuevoProyectoIA",

    [Parameter(Mandatory=$false)]
    [ValidateSet("rust", "go", "python", "typescript", "javascript", "lua", "csharp")]
    [string]$Language = "typescript"
)

$ErrorActionPreference = "Stop"

Write-Host "🚀 Creando proyecto IA-First: $ProjectName en $ProjectPath" -ForegroundColor Cyan
Write-Host "📦 Lenguaje: $Language" -ForegroundColor Gray

# ============================================================
# 1. ESTRUCTURA DE CARPETAS
# ============================================================
$dirs = @(
    ".claude/hooks",
    ".claude/skills",
    ".specify/memory",
    ".specify/scripts/powershell",
    ".specify/scripts/python",
    ".specify/templates",
    ".specify/workflows/speckit",
    ".specify/integrations",
    "specs",
    "src",
    "tests",
    "docs",
    "scripts"
)

foreach ($dir in $dirs) {
    $fullPath = Join-Path $ProjectPath $dir
    if (-not (Test-Path $fullPath)) {
        New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        Write-Host "  📁 $dir" -ForegroundColor Green
    }
}

# ============================================================
# 2. ARCHIVOS BASE
# ============================================================

# .gitignore
$gitignore = @"
# Dependencies
node_modules/
target/
vendor/
__pycache__/
.pytest_cache/
*.egg-info/

# Build outputs
dist/
build/
*.exe
*.dll
*.so
*.dylib

# Environment
.env
.env.local
.env.*.local
*.log

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Tavily/Research
.research_cache/
tavily-*.json

# Spec Kit
.specify/memory/*.tmp
"@
Set-Content -Path (Join-Path $ProjectPath ".gitignore") -Value $gitignore -Encoding UTF8

# .mcp.json (CONFIGURABLE - descomenta lo que necesites)
$mcpConfig = @"
{
  "mcpServers": {
    "tavily": {
      "command": "npx",
      "args": ["-y", "tavily-mcp@latest"],
      "env": {
        "TAVILY_API_KEY": "\${TAVILY_API_KEY}"
      }
    },
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    },
    // "figma": {                    // DESIGN ↔ CODE (descomenta si usas Figma)
    //   "command": "npx",
    //   "args": ["-y", "figma-mcp@latest"],
    //   "env": { "FIGMA_API_KEY": "\${FIGMA_API_KEY}" }
    // },
    // "github": {                   // GitHub API nativo (descomenta para CI/CD automation)
    //   "command": "npx",
    //   "args": ["-y", "@modelcontextprotocol/server-github"],
    //   "env": { "GITHUB_PERSONAL_ACCESS_TOKEN": "\${GITHUB_TOKEN}" }
    // },
    // "filesystem": {               // File ops extendidos (built-in en Claude Code)
    //   "command": "npx",
    //   "args": ["-y", "@modelcontextprotocol/server-filesystem", "."]
    // }
  }
}
"@
Set-Content -Path (Join-Path $ProjectPath ".mcp.json") -Value $mcpConfig -Encoding UTF8

# .claude/settings.local.json
$claudeSettings = @"
{
  "permissions": {
    "allow": [
      "Bash(npx tavily-*:*)",
      "Bash(npx @playwright/mcp:*)",
      "Bash(stylua:*)",
      "Bash(selene:*)",
      "Bash(ruff:*)",
      "Bash(pytest:*)",
      "Bash(cargo:*)",
      "Bash(go:*)",
      "Bash(npm:*)",
      "Bash(python:*)",
      "Bash(dotnet:*)",
      "Bash(.claude/hooks/format-lint.sh:*)"
    ]
  },
  "enabledMcpjsonServers": ["tavily", "playwright"],
  "disabledMcpjsonServers": [],
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": ".claude/hooks/format-lint.sh \$FILE",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
"@
Set-Content -Path (Join-Path $ProjectPath ".claude/settings.local.json") -Value $claudeSettings -Encoding UTF8

# .claude/hooks/format-lint.sh
$hookScript = @'#!/usr/bin/env bash
FILE="${1:-$(cat)}"

case "$FILE" in
  *.lua|*.luau)     stylua "$FILE" 2>/dev/null && selene "$FILE" 2>/dev/null ;;
  *.py)             ruff format "$FILE" 2>/dev/null && ruff check "$FILE" 2>/dev/null ;;
  *.rs)             rustfmt "$FILE" 2>/dev/null && cargo clippy --quiet 2>/dev/null ;;
  *.go)             gofmt -w "$FILE" 2>/dev/null && go vet "$FILE" 2>/dev/null ;;
  *.js|*.ts|*.jsx|*.tsx)  prettier --write "$FILE" 2>/dev/null && eslint "$FILE" 2>/dev/null ;;
  *.sh)             shfmt -w "$FILE" 2>/dev/null && shellcheck "$FILE" 2>/dev/null ;;
  *.cs)             dotnet format "$FILE" 2>/dev/null ;;
  *.md)             prettier --write "$FILE" 2>/dev/null ;;
  *)                echo "No formatter for $FILE" ;;
esac
'@
Set-Content -Path (Join-Path $ProjectPath ".claude/hooks/format-lint.sh") -Value $hookScript -Encoding UTF8

# Hacer ejecutable en Unix
if (Test-Path "chmod") { chmod +x (Join-Path $ProjectPath ".claude/hooks/format-lint.sh") }

# ============================================================
# 3. PLANTILLAS SPEC KIT
# ============================================================

# spec-template.md
$specTemplate = @"
# Especificación: [NOMBRE_FEATURE]

## Contexto
- **Proyecto**: $ProjectName
- **Fecha**: \$(date +%Y-%m-%d)
- **Investigación Tavily**: [AUTO: se ejecuta al crear spec]

## Investigación Automática (Tavily)
> **Ejecutar ANTES de escribir la spec:**
\`\`\`bash
tavily_search \"best practices [TECNOLOGÍA] [DOMINIO] 2024\"
tavily_search \"[LIBRERÍA] common errors production\"
tavily_search \"[PATRÓN] architecture example\"
\`\`\`

## Requisitos Funcionales
- [ ] RF-001: ...
- [ ] RF-002: ...

## Requisitos No Funcionales
- [ ] RNF-001: Performance (< X ms)
- [ ] RNF-002: Security (OWASP Top 10)
- [ ] RNF-003: Accessibility (WCAG 2.1 AA)

## Criterios de Aceptación
| ID | Escenario | Given | When | Then |
|----|-----------|-------|------|------|
| CA-001 | ... | ... | ... | ... |

## Investigación Pendiente (Tavily)
- [ ] Comparar librerías: [A] vs [B] vs [C]
- [ ] Verificar límite de [API/Servicio]
- [ ] Buscar caso de uso similar en producción
"@
Set-Content -Path (Join-Path $ProjectPath ".specify/templates/spec-template.md") -Value $specTemplate -Encoding UTF8

# plan-template.md
$planTemplate = @"
# Plan de Implementación: [NOMBRE_FEATURE]

## Arquitectura
- **Patrón**: [Clean Architecture / Hexagonal / MVC / ...]
- **Módulos**: [Lista de módulos afectados]
- **Dependencias**: [Nuevas librerías necesarias]

## Investigación Tavily (Completada)
- [ ] Stack validado: [LIBRERÍAS_ELEGIDAS]
- [ ] Patrones confirmados: [PATRONES]
- [ ] Riesgos identificados: [RIESGOS]

## Fases de Implementación
### Fase 1: Foundation
- [ ] Configuración proyecto / dependencias
- [ ] Estructura de carpetas
- [ ] Tests base (TDD)

### Fase 2: Core Logic
- [ ] Módulo A: [Descripción]
- [ ] Módulo B: [Descripción]
- [ ] Integración entre módulos

### Fase 3: API / Interface
- [ ] Endpoints / CLI / UI
- [ ] Validación y error handling
- [ ] Documentación OpenAPI / README

### Fase 4: Quality
- [ ] Tests unitarios (cobertura > 80%)
- [ ] Tests integración
- [ ] Performance benchmarks
- [ ] Security audit

### Fase 5: Deploy
- [ ] CI/CD pipeline
- [ ] Staging deploy
- [ ] Production deploy
- [ ] Monitoring/alerts

## Criterios de Done
- [ ] Tests pass (unit + integration)
- [ ] Lint clean
- [ ] Typecheck clean
- [ ] Build success
- [ ] Docs updated
- [ ] Code reviewed
"@
Set-Content -Path (Join-Path $ProjectPath ".specify/templates/plan-template.md") -Value $planTemplate -Encoding UTF8

# tasks-template.md
$tasksTemplate = @"
# Tareas: [NOMBRE_FEATURE]

> Generado automáticamente desde plan.md y spec.md
> **Regla**: Una tarea = un commit atómico = test + código + docs

## Phase 1: Foundation
- [ ] T-001: Inicializar proyecto con dependencias base
- [ ] T-002: Configurar lint/format/test scripts
- [ ] T-003: Crear estructura de carpetas src/tests
- [ ] T-004: Escribir test base (falla inicialmente) - TDD

## Phase 2: Core Logic
- [ ] T-005: Implementar Módulo A - [función específica]
- [ ] T-006: Test Módulo A pasa
- [ ] T-007: Implementar Módulo B - [función específica]
- [ ] T-008: Test Módulo B pasa
- [ ] T-009: Integrar A + B
- [ ] T-010: Test integración pasa

## Phase 3: API / Interface
- [ ] T-011: Definir contrato API / CLI / UI
- [ ] T-012: Implementar endpoints / comandos
- [ ] T-013: Validación input + error handling
- [ ] T-014: Tests E2E / Contract

## Phase 4: Quality
- [ ] T-015: Cobertura tests > 80%
- [ ] T-016: Benchmarks performance
- [ ] T-017: Security scan (dependencies + code)
- [ ] T-018: Accessibility check (si UI)

## Phase 5: Deploy
- [ ] T-019: CI/CD pipeline configurado
- [ ] T-020: Deploy staging
- [ ] T-021: Smoke tests staging
- [ ] T-022: Deploy production
- [ ] T-023: Monitoring + alerts
"@
Set-Content -Path (Join-Path $ProjectPath ".specify/templates/tasks-template.md") -Encoding UTF8

# checklist-template.md
$checklistTemplate = @"
# Checklist: [NOMBRE_FEATURE]

## Código
- [ ] Nombres claros (variables, funciones, tipos)
- [ ] Funciones pequeñas (< 50 líneas)
- [ ] Sin código duplicado (DRY)
- [ ] Manejo de errores consistente
- [ ] Logging estructurado (no print/console.log)

## Tests
- [ ] Test unitario por cada función pública
- [ ] Test de edge cases (null, vacío, límites)
- [ ] Test de error paths
- [ ] Cobertura > 80% (líneas + branches)

## Seguridad
- [ ] Validación de entrada (schema/parser)
- [ ] Sanitización output (XSS, injection)
- [ ] Sin secrets hardcodeados
- [ ] Rate limiting en APIs públicas
- [ ] AuthZ/AuthN verificado

## Performance
- [ ] Sin N+1 queries
- [ ] Caché donde aplica
- [ ] Paginación en listas
- [ ] Timeouts en llamadas externas

## Documentación
- [ ] README actualizado
- [ ] Docstrings / comentarios en APIs públicas
- [ ] Changelog entry
- [ ] Diagrama arquitectura si cambió
"@
Set-Content -Path (Join-Path $ProjectPath ".specify/templates/checklist-template.md") -Encoding UTF8

# constitution-template.md
$constitutionTemplate = @"
# Constitución del Proyecto: $ProjectName

## Principios Técnicos
1. **SOLID** - Responsabilidad única, abierto/cerrado, sustitución Liskov, segregación interfaces, inversión dependencias
2. **DRY** - Don't Repeat Yourself - abstraer lo común
3. **KISS** - Keep It Simple Stupid - solución más simple que funciona
4. **YAGNI** - You Aren't Gonna Need It - no construir para futuro hipotético
5. **Fail Fast** - Fallar temprano, fallar ruidoso, fallar seguro

## Estándares de Código
- **Tipado estricto**: Tipos en todas las funciones públicas
- **Naming**: [snake_case / camelCase / PascalCase] según lenguaje
- **Archivos**: Un concepto por archivo, < 500 líneas
- **Comentarios**: Solo *por qué*, no *qué* (código autoexplicativo)

## Testing (TDD Obligatorio)
1. **Red**: Escribir test que falla
2. **Green**: Código mínimo para pasar
3. **Refactor**: Limpiar manteniendo tests verdes
- Cobertura mínima: 80% líneas, 70% branches
- Tests determinísticos, rápidos, aislados

## Arquitectura
- **Separación de capas**: Domain / Application / Infrastructure / Interface
- **Inyección de dependencias**: Sin singletons globales
- **Event-driven** para desacoplamiento
- **Observabilidad**: Logs, métricas, traces desde día 1

## Seguridad
- **Zero Trust**: Validar todo input, nunca confiar
- **Principio menor privilegio**: Permisos mínimos necesarios
- **Secrets management**: Vault / env vars, nunca en código
- **Auditoría**: Log de acciones sensibles

## Definición de Done
- [ ] Tests pass (unit + integration + e2e si aplica)
- [ ] Lint clean (0 warnings, 0 errors)
- [ ] Typecheck clean
- [ ] Build success (release mode)
- [ ] Docs actualizadas (README, API docs, changelog)
- [ ] Code review aprobado (min 1 reviewer)
- [ ] Deploy a staging verificado
- [ ] Monitoring/alerts configurados

## Decisiones Técnicas (Registrar aquí)
| Fecha | Decisión | Alternativas | Razón |
|-------|----------|--------------|-------|
| \$(date +%Y-%m-%d) | Lenguaje: $Language | [otras] | [razón] |
| \$(date +%Y-%m-%d) | Stack: [framework, DB, etc.] | [otras] | [razón] |

---
*Esta constitución es vinculante. Cambios requieren consenso del equipo y actualización de este documento.*
"@
Set-Content -Path (Join-Path $ProjectPath ".specify/templates/constitution-template.md") -Value $constitutionTemplate -Encoding UTF8

# ============================================================
# 4. CLAUDE.md PERSONALIZADO POR LENGUAJE
# ============================================================

$claudeMd = @"
# $ProjectName - Instrucciones para Claude Code

## Stack Tecnológico
- **Lenguaje**: $Language
$(switch ($Language) {
    "rust" { "- **Framework**: Axum / Actix-web / Tauri
- **DB**: SQLx + PostgreSQL / SQLite
- **Testing**: cargo test + proptest
- **Lint/Format**: rustfmt + clippy" }
    "go" { "- **Framework**: Chi / Gin / Fiber
- **DB**: sqlc + PostgreSQL / GORM
- **Testing**: go test + testify
- **Lint/Format**: gofmt + golangci-lint" }
    "python" { "- **Framework**: FastAPI / Litestar / Django
- **DB**: SQLAlchemy + PostgreSQL / SQLite
- **Testing**: pytest + hypothesis
- **Lint/Format**: ruff + mypy" }
    "typescript" { "- **Framework**: Next.js / Hono / NestJS
- **DB**: Prisma / Drizzle + PostgreSQL
- **Testing**: vitest + playwright
- **Lint/Format**: eslint + prettier + tsc" }
    "javascript" { "- **Framework**: Next.js / Hono / Express
- **DB**: Prisma / Drizzle + PostgreSQL
- **Testing**: vitest + playwright
- **Lint/Format**: eslint + prettier" }
    "lua" { "- **Runtime**: Luau / Lua 5.4 / LÖVE
- **Testing**: busted / TestEZ
- **Lint/Format**: stylua + selene" }
    "csharp" { "- **Framework**: ASP.NET Core / .NET MAUI
- **DB**: Entity Framework Core + PostgreSQL
- **Testing**: xUnit + FluentAssertions
- **Lint/Format**: dotnet format + Roslyn analyzers" }
})

## Reglas Obligatorias
1. **TDD siempre**: Test primero (Red), código después (Green), refactor (Refactor)
2. **Spec Kit**: \`/speckit-specify\` → \`/speckit-plan\` → \`/speckit-tasks\` → \`/speckit-implement\`
3. **Tavily para TODO**: docs, APIs, errores, best practices, comparativas, migraciones
4. **Zero secrets**: \`.env\` solo local, secrets en vault/manager (1Password, Bitwarden, AWS Secrets)
5. **Commits atómicos**: Un cambio lógico = un commit con mensaje convencional
6. **Verificación antes de \"listo\"**: tests + lint + typecheck + build pass

## Skills Automáticas Activas
- \`using-superpowers\` (inicio conversación - **OBLIGATORIA**)
- \`brainstorming\` (nuevas features, arquitectura)
- \`systematic-debugging\` (bugs, errores, comportamientos extraños)
- \`test-driven-development\` (cualquier implementación)
- \`verification-before-completion\` (antes de decir \"completado\")
- \`tavily-search\` / \`tavily-research\` (investigación web automática)
- \`speckit-*\` (ciclo completo spec→plan→tasks→implement→analyze→converge)

## Hooks Configurados
- **PostToolUse**: Auto-format/lint en Write/Edit (.\.claude\hooks\format-lint.sh)
- **PreToolUse**: Log de subagentes despachados

## MCP Servers Disponibles (en .mcp.json - descomenta según necesidad)
- **tavily**: Investigación web automática (docs, APIs, errores, best practices, comparativas)
- **playwright**: Testing E2E / Scraping SPAs / Screenshots / Visual regression / Auth debugging
- **figma** (opcional): Design ↔ Code bidireccional, design system sync, component mapping
- **github** (opcional): GitHub API nativo (issues, PRs, code search, workflow dispatch)
- **filesystem** (built-in): File ops extendidos (Read/Write/Glob/Grep nativos en Claude Code)

## Flujo de Trabajo Estándar
\`\`\`
Usuario: \"Quiero [feature]\"
    │
    ├─► [speckit-clarify] → Preguntas críticas (max 5)
    ├─► [tavily-research] → Investiga stack/patrones/librerías
    ├─► [speckit-specify]  → Crea specs/xxx/spec.md
    ├─► [speckit-plan]     → Crea specs/xxx/plan.md
    ├─► [speckit-tasks]    → Crea specs/xxx/tasks.md
    ├─► [speckit-implement]→ Ejecuta tasks (TDD: test→code→refactor)
    ├─► [speckit-analyze]  → Verifica consistencia spec/plan/tasks
    └─► [verification-before-completion] → Tests + lint + build = PASS
\`\`\`

## Comandos Útiles
\`\`\`bash
# Investigación rápida
tavily_search \"best practices [TEMA] 2024\"
tavily_research \"compare [A] vs [B] for [CASO_USO]\"

# Spec Kit
/speckit-specify \"descripción feature\"
/speckit-plan
/speckit-tasks
/speckit-implement
/speckit-analyze
/speckit-converge
\`\`\`

---
*Generado automáticamente por setup-ai-project.ps1 - Personaliza según necesidades del proyecto*
"@
Set-Content -Path (Join-Path $ProjectPath "CLAUDE.md") -Value $claudeMd -Encoding UTF8

# ============================================================
# 5. README.md BÁSICO
# ============================================================
$readme = @"
# $ProjectName

> Proyecto IA-First con Tavily Research + Spec Kit + Claude Code

## Stack
- **Lenguaje**: $Language
- **Metodología**: Spec Kit (spec → plan → tasks → implement)
- **Investigación**: Tavily (automática para docs, APIs, best practices)
- **IA**: Claude Code (hooks, skills, MCP servers)

## Inicio Rápido

\`\`\`bash
# 1. Instalar dependencias (según lenguaje)
$(switch ($Language) {
    "rust" { "cargo build" }
    "go" { "go mod tidy" }
    "python" { "pip install -r requirements.txt" }
    "typescript" { "npm install" }
    "javascript" { "npm install" }
    "lua" { "# Luau: rojo build / wally install" }
    "csharp" { "dotnet restore" }
})

# 2. Verificar configuración
claude-code  # Abre en directorio del proyecto

# 3. En Claude Code:
#    > Inicia proyecto: [descripción de tu feature]
\`\`\`

## Estructura
\`\`\`
$ProjectName/
├── .claude/           # Config Claude Code + hooks + skills
├── .specify/          # Spec Kit: memory, templates, scripts, workflows
├── specs/             # Especificaciones por feature
├── src/               # Código fuente
├── tests/             # Tests (TDD)
├── docs/              # Documentación
├── CLAUDE.md          # Instrucciones para Claude Code
├── .mcp.json          # MCP servers (tavily, playwright)
└── .gitignore
\`\`\`

## Flujo de Desarrollo

1. **Investigar** → \`tavily_search\"..."\` / \`tavily_research\"..."\`
2. **Especificar** → \`/speckit-specify \"feature\"\`
3. **Planificar** → \`/speckit-plan\`
4. **Taskificar** → \`/speckit-tasks\`
5. **Implementar (TDD)** → \`/speckit-implement\`
6. **Verificar** → Tests + Lint + Build = ✅

## Scripts Disponibles
- \`scripts/setup-ai-project.ps1\` - Regenerar plantilla
- \`.claude/hooks/format-lint.sh\` - Auto-format/lint (hook)

## Licencia
MIT
"@
Set-Content -Path (Join-Path $ProjectPath "README.md") -Value $readme -Encoding UTF8

# ============================================================
# 6. COPIAR SPECKIT SKILLS (si existen en plantilla original)
# ============================================================
$sourceSkills = "C:\Program Files\Git\Proyecto\aplicacion\.claude\skills"
if (Test-Path $sourceSkills) {
    Write-Host "📋 Copiando skills speckit..." -ForegroundColor Yellow
    Copy-Item -Path (Join-Path $sourceSkills "*") -Destination (Join-Path $ProjectPath ".claude\skills") -Recurse -Force
}

# ============================================================
# 7. COPIAR PLANTILLAS ADICIONALES (workflows, scripts, etc.)
# ============================================================
$sourceSpecify = "C:\Program Files\Git\Proyecto\aplicacion\.specify"
if (Test-Path $sourceSpecify) {
    Write-Host "📋 Copiando workflows e integraciones Specify..." -ForegroundColor Yellow
    # Workflows
    if (Test-Path (Join-Path $sourceSpecify "workflows")) {
        Copy-Item -Path (Join-Path $sourceSpecify "workflows\*") -Destination (Join-Path $ProjectPath ".specify\workflows") -Recurse -Force
    }
    # Integrations (manifests)
    if (Test-Path (Join-Path $sourceSpecify "integrations")) {
        Copy-Item -Path (Join-Path $sourceSpecify "integrations\*") -Destination (Join-Path $ProjectPath ".specify\integrations") -Recurse -Force
    }
    # Scripts Python adicionales
    if (Test-Path (Join-Path $sourceSpecify "scripts\python")) {
        Copy-Item -Path (Join-Path $sourceSpecify "scripts\python\*") -Destination (Join-Path $ProjectPath ".specify\scripts\python") -Recurse -Force
    }
}

# ============================================================
# 8. GIT INIT
# ============================================================
Write-Host "🔧 Inicializando Git..." -ForegroundColor Cyan
Set-Location $ProjectPath
git init -q
git add -A
git commit -m "chore: initial IA-First project structure

- .claude/ settings, hooks, speckit skills
- .specify/ memory, templates, scripts, workflows
- specs/ folder for feature specifications
- CLAUDE.md with project instructions
- .mcp.json with tavily + playwright
- README.md and .gitignore

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" -q

Write-Host ""
Write-Host "✅ PROYECTO CREADO EXITOSAMENTE" -ForegroundColor Green
Write-Host ""
Write-Host "📍 Ubicación: $ProjectPath" -ForegroundColor Cyan
Write-Host ""
Write-Host "🚀 PRÓXIMOS PASOS:" -ForegroundColor Yellow
Write-Host "  1. cd $ProjectPath"
Write-Host "  2. Edita CLAUDE.md si necesitas ajustar stack"
Write-Host "  3. Configura TAVILY_API_KEY en variables de entorno"
Write-Host "  4. Ejecuta: claude-code"
Write-Host "  5. En Claude: \"Inicia proyecto: [tu idea]\""
Write-Host ""
Write-Host "🔑 Tavily API Key: https://tavily.com/get-api-key" -ForegroundColor Gray