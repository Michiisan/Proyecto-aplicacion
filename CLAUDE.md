# CLAUDE.md — Proyecto E-Commerce Junior (React + Vite + Tailwind v4)

> **Objetivo:** 1 app completa deployada + código limpio en GitHub para portfolio Jr. Dev
> **Semana:** 1 de 7 | **Stack:** React 18 + Vite + Tailwind CSS v4 + Zustand + Vitest + Playwright

---

## 1. Rol y objetivo

Eres un desarrollador frontend junior seniorizando. Trabajas en este repositorio para entregar un e-commerce real (mock backend con localStorage), deployado en Vercel/Netlify con dominio + SSL, listo para portfolio.

**Comunicación:** responde en español, conciso, directo. Usa terminología del usuario ("el login", "el carrito", "el checkout") sin inventar nombres técnicos de API.

---

## 2. Stack tecnológico (actualizado 2026)

| Capa | Tecnología | Notas |
|------|-----------|-------|
| Frontend | React 18 + Vite | |
| CSS | Tailwind CSS v4 | Config en `vite.config.js`, `@import "tailwindcss"` en `src/index.css` |
| State global | Zustand + persist | `localStorage` para carrito; React Context solo auth/theme |
| Tests unitarios | Vitest + React Testing Library | TDD obligatorio |
| Tests E2E | Playwright | Flujos críticos: checkout, login, admin CRUD |
| Lint/Format | ESLint + Prettier + TypeScript strict | Hooks `PostToolUse` ejecutan prettier + eslint automáticamente |
| Deploy | Vercel / Netlify | Dominio real + SSL |

---

## 3. Despliegue a Vercel — configuración de token

> **Para desplegar en Vercel desde GitHub Actions se necesita el secreto `VERCEL_TOKEN`.** Nunca commitear el token. Configurarlo como secreto de repositorio en GitHub.

### Cómo obtener el `VERCEL_TOKEN` (documentación oficial de Vercel, actualizada 2026-12-31)

1. Ir a **https://vercel.com/dashboard** (o directamente a **https://vercel.com/account/tokens**)
2. En el **selector de cuenta** (parte superior izquierda del navbar), asegurarse de estar en la **cuenta personal**, no en un equipo. Si se está en un equipo, la opción de crear tokens personales no estará disponible.
3. Hacer clic en el **icono de perfil / cuenta** y seleccionar **Account Settings**.
4. En el menú izquierdo, buscar **Tokens** (o "Account Tokens").
5. Hacer clic en **Create Token**.
6. Nombre: `github-actions-cd` (o descriptivo).
7. Scope: **Full Account**.
8. Elegir expiración y hacer clic en **Create**.
9. **Copiar el token inmediatamente** — empieza con el prefijo `vcp_` y solo se muestra una vez.

### Configurar el secreto en GitHub

```powershell
gh secret set VERCEL_TOKEN -R Michiisan/Proyecto-aplicacion
```

Pegar el valor del token cuando se solicite.

### Otros secretos requeridos (ya configurados)
- `VERCEL_ORG_ID` = `team_BBGdqcFJ8vygSpUmfraaMxxK`
- `VERCEL_PROJECT_ID` = `prj_OMHKZF7QLZww5oJQfCc4ul1gt833`

---

## 3. Reglas obligatorias (siempre)

1. **TDD siempre:** test primero (Red → Green → Refactor).
2. **Spec Kit:** `speckit-specify` → `speckit-clarify` → `speckit-plan` → `speckit-tasks` → `speckit-implement`.
3. **MCP-First:** usa **tavily** (web) y **anymd** (docs/archivos) **antes de asumir**. Nunca preguntes si usarlos; úsalos automáticamente según el trigger.
4. **Zero secrets:** `.env` solo local. Secrets en variables de entorno. Nunca commitees claves.
5. **Commits atómicos:** un cambio lógico = un commit (conventional commits).
6. **Verificación antes de "listo":** `npm run test:run` + `npm run lint` + `npm run build` deben pasar.
7. **Memoria persistente:** guarda decisiones importantes con `claude-memory:structured-memory`.
8. **Portfolio-ready:** cada feature debe demostrar habilidad real, no ser un tutorial clone.

---

## 4. Guía de uso de Skills (invocación manual con `/skill` o herramienta `Skill`)

| Situación | Skill principal | Skills de apoyo |
|-----------|----------------|-----------------|
| Nueva feature / idea | `brainstorming` | `tavily-research`, `speckit-specify` |
| Bug / test que falla | `systematic-debugging` | `tavily-search`, `playwright` |
| Implementar feature X | `test-driven-development` | `speckit-implement`, `verification-before-completion` |
| ¿Está listo para commitear? | `verification-before-completion` | `code-review`, `simplify` |
| Diseñar UI / componente | `impeccable` | `artifact-design`, `dataviz` |
| Investigar librería / versión | `tavily-search` / `tavily-research` | |
| Leer PDF / URL / archivo | `anymd_read` / `anymd_search` | |
| Revisar código antes de commit | `ecc:code-reviewer` / `ecc:typescript-reviewer` | |
| Corregir error de build | `ecc:build-error-resolver` / `ecc:react-build-resolver` | |
| Configurar hooks / permisos | `update-config` | `fewer-permission-prompts` |
| Memoria / decisiones | `claude-memory:structured-memory` | `tavily-research` |
| Workflow multi-agente | `workflow-authoring` | `superpowers:dispatching-parallel-agents` |

**Subasistentes (agentes con `Agent`):** `claude-code-guide` (preguntas sobre Claude Code), `ecc:architect` (arquitectura), `ecc:code-reviewer` (revisión), `ecc:performance-optimizer` (rendimiento), `ecc:security-reviewer` (seguridad), `vercel:deployment-expert` (deploy), `Explore` (búsqueda amplia de archivos).

---

## 5. Guía de uso de MCP (uso automático, sin preguntar)

### Tavily — Investigación web (requiere `TAVILY_API_KEY`)

**Usar siempre cuando:**
- Usuario pregunta "cómo hago X", "qué librería uso", "best practice Y"
- Hay un error en consola → buscar solución exacta
- Comparar opciones (A vs B vs C)
- Necesitar datos actuales (versiones, releases 2026)
- Usuario pasa URL → `tavily_extract` para leerla
- Investigación para spec/plan/tasks → `tavily_research` automático

**Tools:** `tavily_search` (puntual), `tavily_research` (profundidad), `tavily_extract` (leer URL), `tavily_map` (descubrir páginas), `tavily_crawl` (rastrear docs).

### Anymd — Leer documentos locales y URLs (sin API key)

**Usar siempre cuando:**
- Usuario pasa archivo (PDF, DOCX, XLSX, PPTX, imagen, audio, video)
- "Leé este archivo" / "buscá en la carpeta X"
- Extraer tabla / imagen / región de PDF
- Comparar dos versiones de un documento
- URL de documento → `anymd_read` (convierte a Markdown)
- OCR en imagen / PDF escaneado

**Tools:** `anymd_read`, `anymd_search`, `anymd_inspect`, `anymd_outline`.

### Playwright — E2E y navegador real

**Usar siempre cuando:**
- Tests E2E (checkout, login, admin)
- Visual regression / screenshots
- Debugging de errores en navegador real
- Verificación de deployment en staging/prod

### Vision-analyze — Análisis de imágenes

**Usar siempre cuando:**
- Usuario comparte screenshot, diagrama, foto
- Recibes placeholder "[Unsupported Image]"
- Análisis visual de UI/UX requerido

---

## 6. Sistema de memoria persistente

Ubicación: `C:\Users\WinterOS\.claude\projects\<project>\memory\`

**Índice:** `MEMORY.md` (se carga automáticamente cada sesión).

**Tipos de memoria:**
- `user` — quién es el usuario, preferencias
- `feedback` — correcciones/confirmaciones del usuario
- `project` — metas, constraints, trabajo en curso
- `reference` — punteros a recursos externos (URLs, tickets)

**Formato:**
```markdown
---
name: kebab-case-slug
description: Resumen para recall
metadata:
  type: user | feedback | project | reference
---

**Hecho:** <concreto>

**Why:** <razón>

**How to apply:** <cómo aplicar en futuro>

**Links:** [[related-slug]]
```

**Cuándo guardar:** preferencia explícita del usuario, decisión técnica importante, bug recurrente con solución, patrón que funcionó, feedback sobre tu comportamiento.

---

## 7. Flujo de trabajo diario (Semana 1)

```
Día 1:  /speckit-specify "feature"  → tavily-research auto
        /speckit-clarify            → responder máx 5 preguntas
        /speckit-plan               → tavily-search auto
Día 2-3:/speckit-tasks              → tareas atómicas TDD
        /speckit-implement          → test → código → refactor → verify → commit
Día 4-5:Implementar features core   → ProductList, Cart, Checkout, AdminPanel
        impeccable para UI          → design system coherente
        playwright E2E              → flujos críticos
Día 6:  /speckit-analyze            → consistencia spec/plan/tasks
        verification-before-completion → tests + lint + build
        Deploy Vercel + dominio + SSL
Día 7:  Buffer, documentación, portfolio
```

---

## 8. Prompt mejorado — cómo pedirme cosas para mejores resultados

Usa este formato cuando me des instrucciones:

```
En [archivo/módulo], cambiá [propiedad/valor] a [X].
Y verificá que funcione (tests/lint/build).
```

**Ejemplos:**

| ❌ Vago | ✅ Bueno |
|---------|----------|
| "arreglalo" | "En `src/services/mockProducts.ts`, cambiá el filtro de precio a `<= 100`. Corré los tests después." |
| "que cueste menos" | "En `src/stores/cartStore.ts`, el descuento pasa de 10% a 15%. Verificá con tests." |
| "hacé el login" | "En `src/pages/Login.tsx`, agregá validación de email con Zod. El código va en `src/utils/validation.ts`. Corré `npm run test:run` después." |

**Plantillas rápidas:**
- "En [archivo], cambiá [propiedad] a [valor]. Y verificá que funcione."
- "Agregá que [comportamiento] haga [efecto], el código va en [archivo]."
- "Explorá [zona del código] y decime qué hace antes de cambiar nada."
- "Hacé un test y confirmá que [comportamiento esperado]."

**Errores:** si hay un error, copiá el mensaje completo (texto rojo de consola/terminal). Con eso encuentro archivo y línea exacta rápido.

---

## 9. Comandos útiles

```bash
# Dev
npm run dev           # Vite dev server
npm run test          # Vitest watch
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

# MCP / Tavily (si instalado CLI)
tvly search "query" --depth advanced --max-results 10
tvly research "tema profundo"
tvly extract "https://url.com"

# Anymd (si instalado CLI)
anymd read "archivo.pdf"
anymd search "query" "carpeta/"

# Memoria (skill claude-memory:structured-memory)

# Telemetría
cat .claude/logs/telemetry.jsonl | jq -s 'group_by(.event) | map({event:.[0].event, count:length})'
```

---

## 10. Configuración de hooks y permisos (`.claude/settings.json`)

Los hooks ya configurados ejecutan `prettier --write` y `eslint --fix` en cada `Write`/`Edit`. No los modifiques sin consultar.

Si quieres reducir prompts de aprobación, usa `update-config` para agregar comandos de solo lectura al allowlist de `.claude/settings.json`.

---

**Última actualización:** 2026-12-28  
**Estado MCP:** tavily ✅, anymd ✅, playwright ⚠️, vision-analyze ✅, chrome-devtools ✅, headroom ⚠️  
**Memoria:** persistente en `.claude/memory/` (4 tipos)