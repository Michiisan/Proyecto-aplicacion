# Plantilla de Proyecto IA-First con Tavily Research Automático

## 🎯 Objetivo
Configuración base para **cualquier proyecto futuro** que use:
- **Tavily** como motor de investigación automático (docs, APIs, best practices, errores)
- **Claude Code** + **Spec Kit** (speckit-*) como metodología de desarrollo
- **Zero dependencias de motor** (no Roblox, no Unity, no Figma — agnóstico)

---

## 📁 Estructura de Carpetas Inicial

```
proyecto-nuevo/
├── .claude/
│   ├── settings.local.json          # Permisos + hooks auto-format/lint
│   ├── hooks/
│   │   └── format-lint.sh           # Auto-format en Write/Edit
│   └── skills/                      # Skills locales del proyecto (speckit-*)
├── .specify/
│   ├── memory/                      # Constitución, decisiones, contexto
│   ├── scripts/                     # Scripts PowerShell/Python utilitarios
│   ├── templates/                   # Plantillas spec/plan/tasks/checklist
│   ├── workflows/                   # Workflows GitHub Actions / Speckit
│   └── integrations/                # Manifests de integración (claude, speckit)
├── specs/                           # Especificaciones por feature (spec.md, plan.md, tasks.md)
├── src/                             # Código fuente (agnóstico a lenguaje)
├── tests/                           # Tests (TDD obligatorio)
├── docs/                            # Documentación generada
├── .mcp.json                        # MCP servers (tavily, playwright, etc.)
├── .gitignore
├── README.md
├── CLAUDE.md                        # Instrucciones globales del proyecto
└── PROJECT_TEMPLATE.md              # Este archivo
```

---

## ⚙️ Configuración `.mcp.json` (Obligatoria)

```json
{
  "mcpServers": {
    "tavily": {
      "command": "npx",
      "args": ["-y", "tavily-mcp@latest"],
      "env": {
        "TAVILY_API_KEY": "${TAVILY_API_KEY}"
      }
    },
    "playwright": {
      "command": "npx",
      "args": ["@playwright/mcp@latest"]
    }
  }
}
```

> **Nota:** `TAVILY_API_KEY` debe estar en variables de entorno del sistema o en `.env` (no commitear).

---

## 🔧 `.claude/settings.local.json` (Optimizada)

```json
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
            "command": ".claude/hooks/format-lint.sh $FILE",
            "timeout": 30
          }
        ]
      }
    ],
    "PreToolUse": [
      {
        "matcher": "Task",
        "hooks": [
          {
            "type": "command",
            "command": "echo '🔍 Subagent dispatched: $TOOL_INPUT'",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

---

## 🪝 `.claude/hooks/format-lint.sh` (Multi-lenguaje)

```bash
#!/usr/bin/env bash
FILE="${1:-$(cat)}"

case "$FILE" in
  *.lua|*.luau)     stylua "$FILE" && selene "$FILE" ;;
  *.py)             ruff format "$FILE" && ruff check "$FILE" ;;
  *.rs)             rustfmt "$FILE" && cargo clippy --quiet ;;
  *.go)             gofmt -w "$FILE" && go vet "$FILE" ;;
  *.js|*.ts|*.jsx|*.tsx)  prettier --write "$FILE" && eslint "$FILE" ;;
  *.sh)             shfmt -w "$FILE" && shellcheck "$FILE" ;;
  *.md)             prettier --write "$FILE" ;;
  *)                echo "No formatter for $FILE" ;;
esac
```

---

## 📋 `.specify/templates/spec-template.md` (Con Tavily integrado)

```markdown
# Especificación: [NOMBRE_FEATURE]

## Contexto
- **Proyecto**: [NOMBRE_PROYECTO]
- **Fecha**: {{DATE}}
- **Investigación Tavily**: [AUTO: se ejecuta al crear spec]

## Investigación Automática (Tavily)
> **Ejecutar ANTES de escribir la spec:**
```bash
# Buscar: best practices, patrones, librerías, errores comunes
tavily_search "best practices [TECNOLOGÍA] [DOMINIO] 2024"
tavily_search "[LIBRERÍA] common errors production"
tavily_search "[PATRÓN] architecture example"
```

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
```

---

## 🎯 Flujo de Trabajo Automatizado (Prompt Maestro)

### Para NUEVO PROYECTO — Copia y pega esto en Claude Code:

```markdown
# INICIO DE PROYECTO IA-FIRST

## 1. CONFIGURACIÓN BASE
Crea la estructura completa en `[RUTA_PROYECTO]`:

- [ ] `.claude/` con settings.local.json, hooks/, skills/ (speckit-*)
- [ ] `.specify/` con memory/, scripts/, templates/, workflows/, integrations/
- [ ] `.mcp.json` con tavily + playwright
- [ ] `.gitignore` estándar (node_modules, .env, dist, build, *.log, .DS_Store)
- [ ] `CLAUDE.md` con instrucciones globales (ver abajo)
- [ ] `README.md` básico
- [ ] `src/`, `tests/`, `docs/`, `specs/`

## 2. INVESTIGACIÓN INICIAL (Tavily)
**Ejecuta AUTOMÁTICAMENTE al arrancar:**
```bash
# 1. Stack tecnológico recomendado para [TIPO_PROYECTO]
tavily_research "best tech stack for [TIPO_PROYECTO] 2024 production ready"

# 2. Arquitectura recomendada
tavily_search "[PATRÓN_ARQUITECTURA] best practices 2024"

# 3. Librerías maduras vs experimentales
tavily_search "[LIBRERÍA_PRINCIPAL] vs [ALTERNATIVA] production 2024"

# 4. Errores comunes en producción
tavily_search "[TECNOLOGÍA] common production errors debugging"

# 5. CI/CD y testing strategies
tavily_search "[LENGUAJE] testing strategy CI/CD 2024"
```

## 3. CONSTITUCIÓN DEL PROYECTO (speckit-constitution)
Crea `.specify/memory/constitution.md` con:
- Principios técnicos (SOLID, DRY, KISS, YAGNI)
- Estándares de código (naming, tipos, testing)
- Decisiones arquitectónicas (monorepo vs multi, sync vs async)
- Reglas de seguridad (no secrets, validación input, rate limiting)
- Definición de "Done" (tests pass, lint clean, docs updated, reviewed)

## 4. PRIMERA FEATURE (speckit-specify → plan → tasks → implement)
```bash
# Especificar
/speckit-specify "Descripción de la feature en lenguaje natural"

# Planificar (auto tras clarify)
/speckit-plan

# Taskificar
/speckit-tasks

# Implementar (TDD: test → code → refactor)
/speckit-implement
```

## 5. VERIFICACIÓN CONTINUA
- Pre-commit: format + lint + typecheck + tests
- Pre-push: full test suite + build verification
- Post-merge: deploy preview + smoke tests

---

## 📝 CLAUDE.md BASE (Copiar a cada proyecto)

```markdown
# [NOMBRE_PROYECTO] - Instrucciones para Claude Code

## Stack Tecnológico
- Lenguaje: [Rust/Go/Python/TypeScript/...]
- Framework: [Axum/Actix/FastAPI/Next.js/...]
- DB: [PostgreSQL/SQLite/MongoDB/...]
- Testing: [pytest/cargo test/go test/jest/...]
- Lint/Format: [ruff+stylua/eslint+prettier/...]

## Reglas Obligatorias
1. **TDD siempre**: Test primero, código después
2. **Spec Kit**: speckit-specify → plan → tasks → implement
3. **Tavily para todo**: docs, APIs, errores, best practices, comparativas
4. **Zero secrets**: .env solo local, secrets en vault/manager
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
- PostToolUse: auto-format/lint en Write/Edit
- PreToolUse: log subagent dispatch

## MCP Servers
- tavily: investigación web automática
- playwright: testing E2E / scraping si needed
```

---

## 🚀 Comandos Rápidos (Alias sugeridos para `.bashrc` / `.zshrc`)

```bash
# Nuevo proyecto desde plantilla
alias new-ai-project='cp -r /ruta/a/PROJECT_TEMPLATE/* . && echo "✅ Estructura creada. Edita CLAUDE.md y .mcp.json"'

# Investigación rápida Tavily
alias tavily-search='npx tavily-mcp search'
alias tavily-research='npx tavily-mcp research'

# Spec Kit shortcuts
alias spec-specify='claude-code /speckit-specify'
alias spec-plan='claude-code /speckit-plan'
alias spec-tasks='claude-code /speckit-tasks'
alias spec-implement='claude-code /speckit-implement'
alias spec-analyze='claude-code /speckit-analyze'
```

---

## ✅ Checklist de Validación (Ejecutar tras setup)

- [ ] `git init` y primer commit
- [ ] `.mcp.json` válido (tavily + playwright conectan)
- [ ] `claude-code` abre sin errores
- [ ] Hook format-lint.sh ejecuta en Write/Edit test
- [ ] Skills speckit-* cargan (`/speckit-specify "test"`)
- [ ] Tavily responde (`tavily_search "test query"`)
- [ ] Constitution.md creado en `.specify/memory/`
- [ ] README.md con descripción del proyecto
- [ ] CLAUDE.md personalizado al stack
- [ ] CI/CD básico en `.github/workflows/ci.yml`

---

## 🔄 Para Proyecto FUTURO — Un Solo Comando

```bash
# 1. Clonar plantilla base
git clone https://github.com/tu-user/ai-project-template.git mi-nuevo-proyecto
cd mi-nuevo-proyecto

# 2. Personalizar
# - Editar CLAUDE.md con stack específico
# - Editar .mcp.json si añades MCP servers
# - Añadir TAIVLY_API_KEY al entorno

# 3. Arrancar
claude-code
# → "Inicia proyecto: [descripción breve]"
# → Claude ejecuta: investigación Tavily → constitución → primera spec
```

---

## 📚 Referencias Tavily (Para prompts de investigación)

| Necesidad | Prompt Tavily Optimizado |
|-----------|-------------------------|
| **Stack tecnológico** | `"best [LENGUAJE] framework for [TIPO_APP] 2024 production benchmark"` |
| **Arquitectura** | `"clean architecture [PATRÓN] example [LENGUAJE] 2024"` |
| **Librería vs librería** | `"[LIB_A] vs [LIB_B] vs [LIB_C] comparison 2024 pros cons"` |
| **Error específico** | `"[ERROR_MSG] [LENGUAJE] [FRAMEWORK] solution production"` |
| **Best practices** | `"[TECNOLOGÍA] best practices 2024 security performance"` |
| **Migración/Upgrade** | `"migrate [VERSION_OLD] to [VERSION_NEW] [FRAMEWORK] breaking changes"` |
| **Testing strategy** | `"[LENGUAJE] testing strategy unit integration e2e 2024"` |
| **CI/CD** | `"[LENGUAJE] CI/CD pipeline github actions gitlab 2024"` |
| **Performance** | `"[LENGUAJE] performance optimization profiling 2024"` |
| **Seguridad** | `"[TECNOLOGÍA] security vulnerabilities 2024 OWASP mitigation"` |

---

## 🛠️ HERRAMIENTAS MCP DISPONIBLES (Configurables en `.mcp.json`)

### 1. **Tavily** (Investigación Web Automática) ⭐ **OBLIGATORIO**
```json
"tavily": {
  "command": "npx", "args": ["-y", "tavily-mcp@latest"],
  "env": { "TAVILY_API_KEY": "${TAVILY_API_KEY}" }
}
```
| Función | Qué hace | Cuándo usarlo |
|---------|----------|---------------|
| `tavily_search` | Búsqueda web optimizada para LLMs (resultados limpios, sin ruido) | Docs, APIs, errores, versiones, comparativas |
| `tavily_research` | Investigación profunda multi-fuente con síntesis IA | Decisiones arquitectónicas, elección de stack, análisis de mercado |
| `tavily_extract` | Extrae contenido completo de URLs específicas | Leer docs oficiales, GitHub READMEs, especs técnicas |
| `tavily_crawl` | Rastrea sitio completo siguiendo enlaces | Documentación grande, knowledge bases, wikis |
| `tavily_map` | Descubre URLs de un sitio (sitemap semántico) | Encontrar páginas relevantes en docs extensas |

**Skills Tavily disponibles** (se cargan auto):
- `tavily-search` → Búsqueda puntual
- `tavily-research` → Investigación profunda
- `tavily-entity` → Enriquecer CRM (empresas, personas)
- `tavily-list` → Tablas deduplicadas
- `tavily-monitor` → Alertas recurrentes
- `tavily-sdk` → Integración programática

---

### 2. **Playwright** (Testing E2E + Scraping + Screenshots)
```json
"playwright": { "command": "npx", "args": ["@playwright/mcp@latest"] }
```
| Función | Qué hace | Cuándo usarlo |
|---------|----------|---------------|
| `browser_navigate` | Navega a URL | Testing, scraping |
| `browser_click` / `type` / `select` | Interacciones usuario | E2E tests, flujos completos |
| `browser_snapshot` | Captura estado accesibilidad (ARIA) | Testing accesibilidad, debugging |
| `browser_screenshot` | Screenshot visual | Visual regression, docs |
| `browser_evaluate` | Ejecuta JS en página | Scraping datos dinámicos, extraer info |
| `browser_network` | Intercepta requests/responses | Debug APIs, auth flows |
| `browser_wait_for` | Espera condiciones | Flujos async, loading states |

**Útil para**: Tests E2E reales, scraping SPAs, screenshots para docs, visual regression, debugging auth flows.

---

### 3. **Figma** (Design ↔ Code Bidireccional)
```json
"figma": { "command": "npx", "args": ["-y", "figma-mcp@latest"] }
```
| Función | Qué hace | Cuándo usarlo |
|---------|----------|---------------|
| `get_design_context` | Extrae diseño (tokens, componentes, layout) → código | **Design-to-code**: implementar UI desde Figma |
| `use_figma` | Escribe en Figma (crea componentes, variables, pages) | **Code-to-design**: sincronizar design system |
| `generate_figma_design` | Crea pantallas completas en Figma desde código/descripción | Prototyping rápido, design reviews |
| `search_design_system` | Busca componentes/tokens en librerías | Reutilizar design system existente |
| `get_code_connect_map` / `add_code_connect_map` | Mapea componentes Figma ↔ código | Single source of truth design-code |
| `create_generative_plugin` | Crea plugins Figma reutilizables | Automatizar tareas de diseño |

**Skills Figma** (12 skills especializadas): `figma-use`, `figma-design-to-code`, `figma-generate-design`, `figma-code-connect`, `figma-generate-library`, `figma-generative-plugins`, `figma-implement-motion`, `figma-shaders`, `figma-spec`, `figma-swiftui`, `figma-use-figjam`, `figma-3d-transforms`.

---

### 4. **GitHub** (GitHub API nativo)
```json
"github": { "command": "npx", "args": ["-y", "@modelcontextprotocol/server-github"] }
```
| Función | Qué hace |
|---------|----------|
| `create_issue` / `list_issues` | Issues management |
| `create_pr` / `review_pr` | PRs automáticos |
| `search_code` / `get_file_contents` | Explorar repos |
| `create_workflow_dispatch` | Disparar CI/CD |

---

### 5. **Filesystem / Git / Shell** (Built-in Claude Code)
| Herramienta | Qué hace |
|-------------|----------|
| `Read` / `Write` / `Edit` / `Glob` / `Grep` | File ops nativas |
| `Bash` / `PowerShell` | Comandos shell |
| `Task` / `Agent` | Subagentes paralelos |
| `git` | Git nativo (commit, push, branch, diff) |

---

## 🧠 SKILLS AUTOMÁTICAS (Siempre activas en `.claude/skills/`)

### **Superpowers** (15 skills - proceso de desarrollo)
| Skill | Trigger | Qué hace |
|-------|---------|----------|
| `using-superpowers` | **Inicio conversación** | Regla de oro: invocar skill ANTES de responder |
| `brainstorming` | Nueva feature/idea | Genera ideas, alternativas, exploración |
| `systematic-debugging` | Bug/error | Diagnóstico riguroso antes de fix |
| `test-driven-development` | Implementar | Test FIRST (Red-Green-Refactor) |
| `writing-plans` | Spec/requisitos multi-paso | Plan detallado antes de código |
| `verification-before-completion` | "Listo" | Ejecuta tests+lint+build ANTES de confirmar |
| `finishing-a-development-branch` | Feature completa | Decide merge strategy |
| `requesting-code-review` | Pre-PR | Auto-review antes de pedir |
| `receiving-code-review` | Feedback recibido | Análisis técnico, no acuerdo ciego |
| `dispatching-parallel-agents` | 2+ tareas independientes | Paraleliza en subagentes |
| `subagent-driven-development` | Plan con tareas independientes | Ejecuta plan via subagentes |
| `executing-plans` | Implementación inline | Tú implementas, sigues plan |
| `claude-memory:structured-memory` | "Recuerda", "configura memoria" | Memoria persistente cross-sesiones |
| `fewer-permission-prompts` | Auto | Aprende patrones → reduce prompts |
| `update-config` | Hooks, env vars, permisos | Modifica `settings.json` |

### **Spec Kit** (9 skills - ciclo spec→code)
| Skill | Comando | Qué genera |
|-------|---------|------------|
| `speckit-specify` | `/speckit-specify "desc"` | `specs/XXX/spec.md` |
| `speckit-plan` | `/speckit-plan` | `specs/XXX/plan.md` |
| `speckit-tasks` | `/speckit-tasks` | `specs/XXX/tasks.md` |
| `speckit-implement` | `/speckit-implement` | Código + tests (TDD) |
| `speckit-clarify` | Auto (antes de specify) | Preguntas críticas (max 5) |
| `speckit-checklist` | Auto | Checklist personalizado |
| `speckit-analyze` | `/speckit-analyze` | Consistencia spec/plan/tasks |
| `speckit-converge` | `/speckit-converge` | Codebase vs spec → tasks faltantes |
| `speckit-constitution` | `/speckit-constitution` | `constitution.md` principios |

---

## ⚡ HOOKS AUTOMÁTICOS (`.claude/settings.local.json`)

| Hook | Trigger | Acción |
|------|---------|--------|
| `PostToolUse` | `Write` \| `Edit` | Auto-format + lint según extensión |
| `PreToolUse` | `Task` (subagent) | Log despacho subagente |
| `UserPromptSubmit` | Nuevo prompt | (Opcional) Contexto auto |
| `PreCompact` | Resumen contexto | (Opcional) Guardar estado clave |

**Formatters por lenguaje** (`.claude/hooks/format-lint.sh`):
| Extensión | Formatter | Linter |
|-----------|-----------|--------|
| `.rs` | `rustfmt` | `cargo clippy` |
| `.go` | `gofmt` | `go vet` + `golangci-lint` |
| `.py` | `ruff format` | `ruff check` + `mypy` |
| `.ts/.js/.tsx/.jsx` | `prettier` | `eslint` + `tsc` |
| `.lua/.luau` | `stylua` | `selene` |
| `.cs` | `dotnet format` | Roslyn analyzers |
| `.sh` | `shfmt` | `shellcheck` |
| `.md` | `prettier` | `markdownlint` |

---

## 🤖 SUBAGENTES ESPECIALIZADOS (Disponibles via `Task` tool)

| Agente | Cuándo usarlo |
|--------|---------------|
| `general-purpose` | Investigación multi-paso, búsqueda amplia |
| `claude-code-guide` | Preguntas SOBRE Claude Code (features, hooks, MCP, SDK) |
| `Explore` | Búsqueda solo-lectura amplia (lee excertos, no archivos completos) |
| `Plan` | Arquitectura, planes de implementación, trade-offs |
| `impeccable-*` | Frontend: design, review, motion, assets, docs |
| `statusline-setup` | Configurar status line |

---

## 📦 GESTORES DE PAQUETES / TOOLCHAINS (Instalar según lenguaje)

| Lenguaje | Toolchain | Instalación | Comandos clave |
|----------|-----------|-------------|----------------|
| **Rust** | `rustup` + `cargo` | `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \| sh` | `cargo build/test/clippy/fmt` |
| **Go** | `go` | `go.dev/dl` | `go build/test/vet/fmt` |
| **Python** | `uv` (rápido) / `pip` | `pip install uv` | `uv pip install`, `pytest`, `ruff`, `mypy` |
| **TypeScript/JS** | `npm` / `pnpm` / `bun` | `corepack enable` | `npm test`, `eslint`, `prettier`, `tsc` |
| **Lua/Luau** | `rojo` + `wally` + `selene` + `stylua` | `aftman` | `rojo build/serve`, `wally install` |
| **C#** | `.NET SDK` | `dotnet.microsoft.com` | `dotnet build/test/format` |

> **Tip**: Usa `aftman` (cross-platform toolchain manager) para versionar herramientas:
> ```toml
> # aftman.toml
> [tools]
> rojo = "rojo-rbx/rojo@7.7.1"
> wally = "UpliftGames/wally@0.3.2"
> selene = "Kampfkarren/selene@0.28.0"
> stylua = "JohnnyMorganz/StyLua@0.20.0"
> ```

---

## 🔐 GESTIÓN DE SECRETS (Zero-secrets en repo)

| Herramienta | Uso | Comando |
|-------------|-----|---------|
| **1Password CLI** | Secrets personales/equipo | `op read "op://vault/item/field"` |
| **Bitwarden CLI** | Secrets personales/equipo | `bw get password "item"` |
| **AWS Secrets Manager** | Prod/Cloud | `aws secretsmanager get-secret-value` |
| **GitHub Actions Secrets** | CI/CD | `settings/secrets/actions` |
| **direnv** | Auto-load .envrc | `direnv allow` |
| **sops** | Encriptar archivos config | `sops -e/decrypt file.yaml` |

**Regla**: `.env` en `.gitignore` SIEMPRE. Secrets reales → vault. Solo placeholders en repo.

---

## 📊 MONITOREO / OBSERVABILIDAD (Añadir al stack)

| Capa | Herramientas | Qué mide |
|------|--------------|----------|
| **Logs** | `tracing` (Rust), `zap` (Go), `structlog` (Py), `pino` (JS) | Structured logging |
| **Métricas** | `prometheus` + `grafana` | Latency, throughput, errors |
| **Traces** | `opentelemetry` + `jaeger`/`tempo` | Distributed tracing |
| **Errors** | `sentry` / `rollbar` | Exception tracking |
| **Uptime** | `healthchecks.io` / `uptime-kuma` | Availability |
| **Profiling** | `pprof` (Go), `py-spy` (Py), `perf` (Linux), `instruments` (Mac) | CPU/Memory hotspots |

---

## 🎯 FLUJO COMPLETO CON TODAS LAS HERRAMIENTAS

```mermaid
graph TD
    A[Usuario: "Quiero X"] --> B{¿Nuevo proyecto?}
    B -->|Sí| C[setup-ai-project.ps1]
    C --> D[claude-code]
    D --> E[using-superpowers carga]
    E --> F[brainstorming explora]
    F --> G[tavily_research stack/arch]
    G --> H[speckit-constitution]
    H --> I[speckit-clarify preguntas]
    I --> J[speckit-specify → spec.md]
    J --> K[speckit-plan → plan.md]
    K --> L[speckit-tasks → tasks.md]
    L --> M[speckit-implement TDD]
    M --> N[verification-before-completion]
    N --> O[Tests + Lint + Build PASS]
    O --> P[Git commit + Push]
    P --> Q[CI/CD → Deploy]
    Q --> R[Monitoring + Alerts]
    
    style A fill:#e1f5fe
    style G fill:#fff3e0
    style M fill:#e8f5e9
    style N fill:#fce4ec
```

---

## 🚀 COMANDOS MAESTROS (Copiar a `.bashrc` / `.zshrc` / PowerShell Profile)

```bash
# === PROYECTOS ===
alias new-ai-project='powershell.exe -File /ruta/scripts/setup-ai-project.ps1'
alias ai-init='claude-code --dangerously-skip-permissions'

# === TAVILY (Investigación) ===
alias tv-search='npx tavily-mcp search'
alias tv-research='npx tavily-mcp research'
alias tv-extract='npx tavily-mcp extract'
alias tv-crawl='npx tavily-mcp crawl'

# === SPEC KIT ===
alias spec-init='/speckit-constitution'
alias spec-new='/speckit-specify'
alias spec-plan='/speckit-plan'
alias spec-tasks='/speckit-tasks'
alias spec-do='/speckit-implement'
alias spec-check='/speckit-analyze'
alias spec-sync='/speckit-converge'

# === GIT / GITHUB ===
alias gst='git status'
alias gaa='git add -A'
alias gcm='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias glog='git log --oneline -20'
alias gco='git checkout'
alias gcb='git checkout -b'

# === DESARROLLO (según lenguaje) ===
# Rust
alias cb='cargo build'
alias ct='cargo test'
alias ccl='cargo clippy'
alias cft='cargo fmt'

# Go
alias gb='go build'
alias gt='go test ./...'
alias gv='go vet ./...'

# Python
alias pt='pytest -v'
alias pr='ruff check . && ruff format .'
alias pm='mypy .'

# TypeScript/JS
alias nt='npm test'
alias nl='npm run lint'
alias nf='npm run format'
alias ntc='npx tsc --noEmit'

# === DOCKER ===
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcl='docker compose logs -f'
alias dcb='docker compose build'

# === KUBERNETES (si aplica) ===
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kl='kubectl logs -f'
```

---

## 📋 CHECKLIST MAESTRO SETUP NUEVO PROYECTO

### Fase 1: Infraestructura (5 min)
- [ ] `setup-ai-project.ps1 -ProjectPath "ruta" -ProjectName "Nombre" -Language "ts"`
- [ ] `TAVILY_API_KEY` en variables de entorno (Windows: `setx TAVILY_API_KEY "sk-..."`)
- [ ] `claude-code` abre → verifica `.mcp.json` conecta (tavily + playwright)
- [ ] Hook format-lint.sh ejecuta en Write test
- [ ] Skills speckit-* cargan (`/speckit-specify "test"`)

### Fase 2: Constitución (10 min)
- [ ] `/speckit-constitution` → define principios, stack, done criteria
- [ ] Revisar `.specify/memory/constitution.md` generado
- [ ] Añadir decisiones técnicas específicas al proyecto

### Fase 3: Primera Feature (Variable)
- [ ] `/speckit-specify "Descripción feature"` → Tavily investiga auto
- [ ] Responder `speckit-clarify` (max 5 preguntas)
- [ ] `/speckit-plan` → arquitectura, fases, riesgos
- [ ] `/speckit-tasks` → tareas atómicas TDD
- [ ] `/speckit-implement` → test → código → refactor (loop)
- [ ] `/speckit-analyze` → consistencia spec/plan/tasks
- [ ] `verification-before-completion` → tests + lint + build = ✅

### Fase 4: CI/CD (15 min)
- [ ] `.github/workflows/ci.yml` con matrix (lint, test, build, typecheck)
- [ ] Secrets en GitHub Actions (TAVILY_API_KEY, deploy keys)
- [ ] Deploy preview automático en PR
- [ ] Smoke tests post-deploy

### Fase 5: Observabilidad (Continuo)
- [ ] Logs estructurados desde día 1
- [ ] Métricas clave (latency, errors, throughput)
- [ ] Alertas en Slack/Discord/PagerDuty
- [ ] Dashboards Grafana

---

**Última actualización**: 2026-11-25  
**Versión**: 2.0 — Completo con MCP servers, skills, hooks, subagentes, secrets, observabilidad  
**Autor**: Configurado para uso con Claude Code + Tavily + Spec Kit + Playwright + Figma (opcional)