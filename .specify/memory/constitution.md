# Roba una Tienda - Constitution

## Core Principles

### I. Arquitectura Modular Server-Authoritative
Cada sistema es un ModuleScript independiente en `src/server/systems/` con responsabilidad única. Shared types en `src/shared/Types.luau` (--!strict obligatorio). Remotes tipados via Net framework (sleitnick/net) en `src/shared/Remotes.luau`. ConfigService LiveOps para balanceo sin redeploy. DataSystem como fuente de verdad única con ProfileStore.

### II. Rojo-First Development
Código en `src/` → sincroniza bidireccional con Studio via `rojo serve`. Estructura fija: ReplicatedStorage/Shared, ServerScriptService/Server, StarterPlayerScripts/Client. Build test obligatorio: `rojo build` antes de commit. `default.project.json` define mapeo inmutable.

### III. Type-Safety First (Luau --!strict)
Todos los ModuleScripts con `--!strict`. Tipos compartidos en `Types.luau` (PlayerProfile, ProductData, SectorConfig, LeaderstatsData, etc.). Selene lint = 0 errors (`selene src`). StyLua para formato consistente (`stylua src`).

### IV. Testing en Roblox
Unit tests: TestEZ en `tests/` para ModuleScripts puros (ShopLogic, Validation, Utils). Integration: Playtest manual F5 + logs Server (Output → pestaña Servidor). Mock ProfileService para Studio (DataSystem ya lo tiene). No deploy sin playtest completo.

### V. Performance & Streaming
StreamingEnabled = true, maxPartsActive < 5000. Pool de NPCs/Partículas, no Instancing en loops. MicroProfiler para bottlenecks (`rbx-perf-profiling` skill). Server memory < 100MB baseline. Frame time < 16.6ms (60 FPS) en servidor vacío.

### VI. Visual Quality Standards
Parts Roblox para arquitectura base, MeshParts/Blender para props complejos. Materiales PBR, iluminación coherente por sector (themeColor). LOD para modelos lejanos. DecorThemes definidos en ProductsConfig con upgradeVisuals por shop level.

### VII. Simplicity & YAGNI
No over-engineering: un sistema por responsabilidad. Config-driven (ProductsConfig, GameConfig, Constants) sobre hardcode. Reutilizar antes de crear nuevo. Eliminar código muerto.

## Additional Constraints

### Technology Stack Requirements
- Luau (Roblox) con --!strict
- Rojo 7.7.1 para sync
- Wally 0.3.2 para packages (ProfileStore, Net)
- Selene 0.27.1 para lint
- StyLua 0.20.0 para format
- ProfileStore 1.0.3 para DataStore
- Net (sleitnick/net) para remotes tipados

### Security Requirements
- Server-authoritative: cero confianza en cliente
- Rate limiting en todos los remotes (REMOTE_RATE_LIMITS en Remotes.luau)
- Validación en Validation.luau antes de procesar
- Anti-cheat: maxMoneyPerSecond, speed verification, cooldowns

### Performance Standards
- Server startup < 3s (incluye MapGenerator)
- DataSystem profile load < 2s
- SectorSystem world build < 1s
- Memory leak free: no referencias circulares, cleanup en PlayerRemoving

## Development Workflow

### Code Review Requirements
- `selene src` = 0 errors obligatorio
- `stylua src` aplicado
- `rojo build` exitoso
- Playtest F5: verificar logs Server sin errores rojos
- No merge sin approval si toca sistemas core (DataSystem, SectorSystem, ShopSystem)

### Quality Gates
1. Lint pass (Selene)
2. Format pass (StyLua)
3. Build pass (Rojo)
4. Playtest pass (manual F5)
5. Spec compliance (feature matches spec.md)

### Deployment Approval Process
- Solo main branch deployable
- Version bump en Constants.SCHEMA_VERSION si breaking change en PlayerProfile
- Migration en DataSystem.migrateProfile() para schema changes

## Governance
- Constitution supersedes all other practices
- Amendments require documentation, approval, migration plan
- All PRs/reviews must verify compliance
- Complexity must be justified
- Spec → Clarify → Plan → Tasks → Implement (no saltar etapas)

**Version**: 1.0.0 | **Ratified**: 2026-11-24 | **Last Amended**: 2026-11-24