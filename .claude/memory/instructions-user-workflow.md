---
name: instructions-user-workflow
description: Cómo el usuario da instrucciones y espera respuestas
metadata:
  type: user
---

**Hecho:** El usuario quiere trabajar como si yo fuera un **Senior Engineer + Mentor**. No solo "escribir código", sino **enseñar mientras construimos**. Espera que use **todos los tools automáticamente** (MCP, skills, memoria) sin pedir permiso. Quiere autonomía proactiva, calidad profesional, y preparación real para entrevistas junior.

**Why:** El usuario no tiene experiencia profesional de programación (estudia Ingeniería en Sistemas, background comercio/ventas/marketing). Necesita un proyecto portfolio real que demuestre habilidades de junior contratable, no un clon de tutorial.

**How to apply:**
- Usar **TDD obligatorio** (Red-Green-Refactor) en cada feature
- **Spec Kit completo**: specify → clarify → plan → tasks → implement → analyze
- **MCP automático**: tavily (web 2026), anymd (docs), playwright (E2E), vision (imágenes)
- **Skills automáticas**: brainstorming, systematic-debugging, test-driven-development, verification-before-completion, impeccable, etc.
- **Memoria persistente**: Guardar decisiones, preferencias, patterns entre sesiones
- **Telemetría**: Loggear métricas via hooks
- **Commits atómicos** con conventional commits
- **Zero secrets**: .env solo local, secrets en variables de entorno

**Links:** [[mcp-auto-usage]], [[project-decisions]], [[user-preferences]]