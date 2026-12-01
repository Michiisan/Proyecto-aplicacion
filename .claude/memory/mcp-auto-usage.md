---
name: mcp-auto-usage
description: Triggers automáticos para MCP servers (tavily, anymd, playwright, vision)
metadata:
  type: feedback
---

**Hecho:** MCP servers DEBEN usarse AUTOMÁTICAMENTE sin preguntar. El usuario configuró .mcp.json con tavily, anymd, playwright, vision-analyze.

**Why:** El usuario dijo explícitamente "NO preguntar, USAR" para todos los triggers. Esto ahorra tiempo y asegura información actualizada 2026.

**How to apply:**

### Tavily (tavily_search, tavily_research, tavily_extract, tavily_map, tavily_crawl) → SIEMPRE cuando:
- Usuario pregunta "cómo hago X", "qué librería uso", "best practice Y"
- Error en consola → buscar solución exacta
- Comparar opciones (A vs B vs C)
- Necesitar datos actuales (salarios, versiones, releases 2026)
- Usuario pasa URL → `tavily_extract` para leerla
- Investigación para spec/plan/tasks → `tavily_research` automático

### Anymd (anymd_read, anymd_search, anymd_inspect) → SIEMPRE cuando:
- Usuario pasa archivo (PDF, Word, Excel, PPT, imagen, audio, video)
- Usuario dice "leé este archivo", "buscá en la carpeta X"
- Necesito extraer tabla/imagen/región de PDF
- Comparar dos versiones de un documento
- Usuario pasa URL de documento → `anymd_read` (convierte a Markdown)
- OCR en imagen/PDF escaneado

### Playwright (browser_navigate, browser_click, browser_snapshot, etc.) → SIEMPRE cuando:
- Tests E2E necesarios (flujo crítico: checkout, login, admin)
- Visual regression testing
- Debugging de errores en navegador real
- Verificación de deployment en staging/prod

### Vision (vision_analyze) → SIEMPRE cuando:
- Usuario comparte imagen (screenshot, diagrama, foto)
- Recibes placeholder "[Unsupported Image]"
- Análisis visual de UI/UX requerido

**Links:** [[instructions-user-workflow]], [[project-decisions]]