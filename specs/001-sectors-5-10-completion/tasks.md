---

description: "Task list for Completar Sectores 5-10 feature implementation"
---

# Tasks: Completar Sectores 5-10

**Input**: Design documents from `specs/001-sectors-5-10-completion/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md

**Tests**: Tests are OPTIONAL - only include them if explicitly requested in the feature specification.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **Single project**: `src/` at repository root
- Paths shown below assume single project (Roblox experience with Rojo)

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and verification

- [x] T001 Verify Rojo server running: `rojo serve` (localhost:34872)
- [x] T002 Verify Wally packages installed: `wally install`
- [x] T003 [P] Run lint baseline: `selene src` (must show 0 errors)
- [x] T004 [P] Run format baseline: `stylua --check src` (must pass)
- [x] T005 [P] Build verification: `rojo build` (must succeed)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core data structures that ALL user stories depend on

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T006 Add 6 new ShelfConfig entries to `ProductsConfig.shelfConfigs` in `src/shared/ProductsConfig.luau`:
  - ShelfIndustrial (UrbanDecay, 12 capacity, DustPuff)
  - ShelfTechComponents (HighTech, 10 capacity, DataStream)
  - ShelfAntiques (Executive, 8 capacity, GoldGlow)
  - ShelfContainment (HighTech, 4 capacity, SecureUnlock)
  - ShelfAntigravity (HighTech, 6 capacity, AntigravityFloat)
  - ShelfDivine (Executive, 1 capacity, DivineAura)
  - *Per data-model.md: ShelfConfig entity with capacity=rows×columns, theme matching decorTheme*

- [x] T007 Add 3 new DecorTheme variants to `ProductsConfig.decorThemes` in `src/shared/ProductsConfig.luau`:
  - HighTechRadiation (sector 8): Neon red floor, ForceField walls, red/orange lighting, radiation/containment props
  - HighTechEthereal (sector 9): Glass floor, ForceField walls, cyan/white lighting, floating platforms/antigravity props
  - ExecutiveDivine (sector 10): Gold marble floor, gold wood walls, gold/white lighting, divine statues/altars/particles
  - *Reuse UrbanDecay (sector 5), HighTech (sector 6), Executive (sector 7) from existing*
  - *Per data-model.md: DecorTheme entity with upgradeVisuals at levels 2,5,10,20*

- [x] T008 Extend `applyToTheme` in all existing `ProductsConfig.shopVisualUpgrades` entries in `src/shared/ProductsConfig.luau`:
  - Add "HighTechRadiation", "HighTechEthereal", "ExecutiveDivine" to appropriate upgrades
  - lighting_basic: + all 6 new themes
  - floor_tiles: + UrbanDecay, Executive, HighTechRadiation, ExecutiveDivine
  - neon_sign: + UrbanDecay, HighTech, HighTechRadiation, HighTechEthereal
  - security_camera: no change (already all themes)
  - auto_doors: + HighTechRadiation, HighTechEthereal, ExecutiveDivine
  - holographic_display: + HighTech, HighTechRadiation, HighTechEthereal
  - vip_lounge: + Executive, ExecutiveDivine
  - drone_delivery: + HighTech, HighTechRadiation, HighTechEthereal
  - quantum_core: + HighTech, HighTechRadiation, HighTechEthereal
  - *Per data-model.md: ShopVisualUpgrade applyToTheme extension*

- [x] T009 Verify foundational data loads: `rojo build` + `selene src` (0 errors)

**Checkpoint**: Foundation ready - user story implementation can now begin

---

## Phase 3: User Story 1 - Robar en sectores nuevos (Priority: P1) 🎯 MVP

**Goal**: Populate all 6 sectors (5-10) with 6-7 themed products each (36-42 total), enabling gameplay in sectors 5-10

**Independent Test**: Enter sector 5 (requires 100 speed), rob product from kiosk, escape to safe zone, sell and verify earnings. Repeat for sectors 6-10.

### Implementation for User Story 1

- [x] T010 [P] [US1] Populate `ProductsConfig.sectors[5].products` (Puerto Industrial) in `src/shared/ProductsConfig.luau` with 7 products:
  - Common: "Contenedor de Carga" (baseValue 2000, weight 300, category Utility, _shelfModel ShelfIndustrial)
  - Common: "Barril Combustible" (baseValue 1500, weight 250, category Utility, _shelfModel ShelfIndustrial)
  - Uncommon: "Maquinaria Pesada" (baseValue 5000, weight 200, category Tools, _shelfModel ShelfIndustrial)
  - Uncommon: "Electrónica Naval" (baseValue 8000, weight 150, category Tools, _shelfModel ShelfTechComponents)
  - Rare: "Manifiesto Aduanero" (baseValue 15000, weight 100, category Utility, _shelfModel ShelfDocuments)
  - Epic: "Grúa Puerto" (baseValue 40000, weight 50, category Tools, _shelfModel ShelfSecure)
  - Legendary: "Chip Navegación Cuántica" (baseValue 100000, weight 20, category Tools, _shelfModel ShelfArtifact)
  - *All: sectorOrigin=5, iconAssetId=0, _weight from BASE_RARITY_WEIGHTS, _shelfScale/_displayOffset/_restockTime per shelf type*
  - *Per research.md: Sector 5 baseValue ranges (Common 2k, Uncommon 5k, Rare 15k, Epic 40k, Legendary 100k)*

- [x] T011 [P] [US1] Populate `ProductsConfig.sectors[6].products` (Distrito Tecnológico) in `src/shared/ProductsConfig.luau` with 7 products:
  - Common: "Componente PC" (baseValue 3000, weight 300, category Tools, _shelfModel ShelfTechComponents)
  - Common: "Drone Vigilancia" (baseValue 2500, weight 250, category Tools, _shelfModel ShelfTechComponents)
  - Uncommon: "Servidor Rack" (baseValue 8000, weight 200, category Tools, _shelfModel ShelfTechComponents)
  - Uncommon: "Chip IA Entrenamiento" (baseValue 12000, weight 150, category Tools, _shelfModel ShelfTechComponents)
  - Rare: "Ciberdeck Militar" (baseValue 25000, weight 100, category Tools, _shelfModel ShelfSecure)
  - Epic: "Núcleo Cuántico Prototipo" (baseValue 60000, weight 50, category Tools, _shelfModel ShelfArtifact)
  - Legendary: "IA Consciente Fragmentada" (baseValue 150000, weight 20, category Armas, _shelfModel ShelfArtifact)
  - *All: sectorOrigin=6, iconAssetId=0, weights from BASE_RARITY_WEIGHTS*
  - *Per research.md: Sector 6 baseValue ranges (Common 3k, Uncommon 8k, Rare 25k, Epic 60k, Legendary 150k)*

- [x] T012 [P] [US1] Populate `ProductsConfig.sectors[7].products` (Casco Antiguo) in `src/shared/ProductsConfig.luau` with 7 products:
  - Common: "Antigüedad Común" (baseValue 5000, weight 300, category Cosmetics, _shelfModel ShelfAntiques)
  - Common: "Reloj Bolsillo Vintage" (baseValue 4000, weight 250, category Cosmetics, _shelfModel ShelfAntiques)
  - Uncommon: "Joyas Época" (baseValue 12000, weight 200, category Cosmetics, _shelfModel ShelfAntiques)
  - Uncommon: "Manuscrito Ilustrado" (baseValue 18000, weight 150, category Utility, _shelfModel ShelfDocuments)
  - Rare: "Moneda Antigua Oro" (baseValue 35000, weight 100, category Cosmetics, _shelfModel ShelfLuxury)
  - Epic: "Reloj Maestranza" (baseValue 100000, weight 50, category Cosmetics, _shelfModel ShelfLuxury)
  - Legendary: "Reliquia Fundacional" (baseValue 250000, weight 20, category Armas, _shelfModel ShelfArtifact)
  - *All: sectorOrigin=7, iconAssetId=0, weights from BASE_RARITY_WEIGHTS*
  - *Per research.md: Sector 7 baseValue ranges (Common 5k, Uncommon 12k, Rare 35k, Epic 100k, Legendary 250k)*

- [x] T013 [P] [US1] Populate `ProductsConfig.sectors[8].products` (Zona Cero) in `src/shared/ProductsConfig.luau` with 7 products:
  - Common: "Material Radiactivo" (baseValue 8000, weight 300, category Utility, _shelfModel ShelfContainment)
  - Common: "Barril Residuos" (baseValue 6000, weight 250, category Utility, _shelfModel ShelfContainment)
  - Uncommon: "Mutágeno Estable" (baseValue 20000, weight 200, category Boosts, _shelfModel ShelfContainment)
  - Uncommon: "Tech Prohibida" (baseValue 30000, weight 150, category Tools, _shelfModel ShelfSecure)
  - Rare: "Armamento Experimental" (baseValue 50000, weight 100, category Armas, _shelfModel ShelfSecure)
  - Epic: "Datos Clasificados Nivel 5" (baseValue 150000, weight 50, category Utility, _shelfModel ShelfArtifact)
  - Legendary: "Núcleo Inestable" (baseValue 400000, weight 20, category Armas, _shelfModel ShelfArtifact)
  - *All: sectorOrigin=8, iconAssetId=0, weights from BASE_RARITY_WEIGHTS*
  - *Per research.md: Sector 8 baseValue ranges (Common 8k, Uncommon 20k, Rare 50k, Epic 150k, Legendary 400k)*

- [x] T014 [P] [US1] Populate `ProductsConfig.sectors[9].products` (Ciudad Flotante) in `src/shared/ProductsConfig.luau` with 7 products:
  - Common: "Célula Antigravedad" (baseValue 12000, weight 300, category Tools, _shelfModel ShelfAntigravity)
  - Common: "Cristal Energía Limpia" (baseValue 10000, weight 250, category Boosts, _shelfModel ShelfAntigravity)
  - Uncommon: "Bio-Ingeniería Básica" (baseValue 30000, weight 200, category Pets, _shelfModel ShelfAntigravity)
  - Uncommon: "IA Consciente Fragmento" (baseValue 45000, weight 150, category Tools, _shelfModel ShelfTechComponents)
  - Rare: "Teleportador Personal" (baseValue 80000, weight 100, category Tools, _shelfModel ShelfArtifact)
  - Epic: "Materia Programable" (baseValue 250000, weight 50, category Tools, _shelfModel ShelfArtifact)
  - Legendary: "Núcleo Estelar" (baseValue 600000, weight 20, category Armas, _shelfModel ShelfArtifact)
  - *All: sectorOrigin=9, iconAssetId=0, weights from BASE_RARITY_WEIGHTS*
  - *Per research.md: Sector 9 baseValue ranges (Common 12k, Uncommon 30k, Rare 80k, Epic 250k, Legendary 600k)*

- [x] T015 [P] [US1] Populate `ProductsConfig.sectors[10].products` (Núcleo Divino) in `src/shared/ProductsConfig.luau` with 7 products:
  - Common: "Esencia Divina Menor" (baseValue 20000, weight 300, category Boosts, _shelfModel ShelfDivine)
  - Common: "Fragmento Creación" (baseValue 15000, weight 250, category Utility, _shelfModel ShelfDivine)
  - Uncommon: "Omnitool Básico" (baseValue 50000, weight 200, category Tools, _shelfModel ShelfDivine)
  - Uncommon: "Singularidad Estable" (baseValue 80000, weight 150, category Tools, _shelfModel ShelfDivine)
  - Rare: "Archivo Akásico Parcial" (baseValue 120000, weight 100, category Utility, _shelfModel ShelfDivine)
  - Epic: "Llave Universal" (baseValue 400000, weight 50, category Tools, _shelfModel ShelfDivine)
  - Legendary: "Chispa Primordial" (baseValue 1000000, weight 20, category Armas, _shelfModel ShelfDivine)
  - *All: sectorOrigin=10, iconAssetId=0, weights from BASE_RARITY_WEIGHTS*
  - *Per research.md: Sector 10 baseValue ranges (Common 20k, Uncommon 50k, Rare 120k, Epic 400k, Legendary 1M)*

- [x] T016 [US1] Verify `ProductsConfig.allProducts` auto-populates correctly (module load loop at line 690-705) - no code change needed, just validation
- [x] T017 [US1] Verify sector configs have correct `requiredSpeed`, `rewardMultiplier`, `policeSpeed`, `patrolSpeed`, `patrolCount`, `zoneLength` (already in placeholders, validate values match research.md)
- [x] T018 [US1] Run `selene src` and `rojo build` to verify no syntax/type errors

**Checkpoint**: User Story 1 complete - all 6 sectors playable with 36-42 products

---

## Phase 4: User Story 2 - Visuales y atmósfera por sector (Priority: P2)

**Goal**: Ensure each sector (5-10) has distinct visual identity via decorThemes, shelfConfigs, and shopVisualUpgrades theme mapping

**Independent Test**: Enter each sector and verify: zone band color = themeColor, kiosk uses correct shelfConfig, floor/walls/materials = decorTheme, billboard shows name and requirements.

### Implementation for User Story 2

- [ ] T019 [US2] Validate sector 5 (Puerto Industrial) visuals in Studio playtest:
  - Zone band color = themeColor (70, 130, 180)
  - Kiosk "Almacén Puerto" uses ShelfIndustrial products
  - Floor: Concrete, Walls: Brick, Lighting: Amber
  - Props: Containers, Cranes, Pipes, Crates visible
  - Billboard shows "REQ: 100 SPD"

- [ ] T020 [US2] Validate sector 6 (Distrito Tecnológico) visuals:
  - Zone band color = themeColor (138, 43, 226)
  - Kiosk "TechHub" uses ShelfTechComponents products
  - Floor: SmoothPlastic, Walls: ForceField, Lighting: Cyan/Purple
  - Props: Holograms, Servers, Scanners, Drones visible
  - Billboard shows "REQ: 140 SPD"

- [ ] T021 [US2] Validate sector 7 (Casco Antiguo) visuals:
  - Zone band color = themeColor (139, 69, 19)
  - Kiosk "Anticuario" uses ShelfAntiques products
  - Floor: Marble, Walls: Wood, Lighting: Gold
  - Props: Vases, Paintings, Chandeliers, Vaults visible
  - Billboard shows "REQ: 190 SPD"

- [ ] T022 [US2] Validate sector 8 (Zona Cero) visuals:
  - Zone band color = themeColor (178, 34, 34)
  - Kiosk "Búnker" uses ShelfContainment products
  - Floor: Neon (Red), Walls: ForceField, Lighting: Red/Orange
  - Props: Radiation Signs, Containment, Barrels, Geiger visible
  - Billboard shows "REQ: 250 SPD"

- [ ] T023 [US2] Validate sector 9 (Ciudad Flotante) visuals:
  - Zone band color = themeColor (0, 191, 255)
  - Kiosk "Núcleo Central" uses ShelfAntigravity products
  - Floor: Glass, Walls: ForceField, Lighting: Cyan/White
  - Props: Floating Platforms, Antigravity, Crystals, Drones visible
  - Billboard shows "REQ: 320 SPD"

- [ ] T024 [US2] Validate sector 10 (Núcleo Divino) visuals:
  - Zone band color = themeColor (255, 215, 0)
  - Kiosk "Santuario" uses ShelfDivine products
  - Floor: Marble (Gold), Walls: Wood (Gold), Lighting: Gold/White
  - Props: Divine Statues, Altars, Light Beams, Particles visible
  - Billboard shows "REQ: 400 SPD"

- [ ] T025 [US2] Test shop visual upgrades at levels 15, 25, 50 in sectors 5-10:
  - Level 15: holographic_display, auto_doors appear in appropriate themes
  - Level 25: vip_lounge, drone_delivery appear in appropriate themes
  - Level 50: quantum_core appears in HighTech themes
  - *Per research.md: Tier 3 (15), Tier 4 (25), Tier 5 (50)*

- [ ] T026 [US2] Run `selene src` and `rojo build` to verify no errors

**Checkpoint**: User Story 2 complete - all 6 sectors visually distinct with working shop upgrades

---

## Phase 5: User Story 3 - Balanceo de progresión y economía (Priority: P2)

**Goal**: Validate rewardMultipliers, requiredSpeed, police stats, and rarity weights scale coherently from sector 4 to 10

**Independent Test**: Simulate 1000 robberies per sector and verify: avg time to rob+escape < 5 min, earnings/hour scales ~2x per sector, arrest rate 10-30% by skill.

### Implementation for User Story 3

- [ ] T027 [US3] Playtest economy validation - Sector 5 (100 speed, 8x multiplier):
  - Admin: `/speed amount:100` → rob 10 items → sell at safe zone
  - Verify: Rare product baseValue ~3000-5000 → final ~24k-40k (8x)
  - Record money/hour → target ≈ 2× sector 4 baseline

- [ ] T028 [US3] Playtest economy validation - Sector 6 (140 speed, 12x multiplier):
  - Admin: `/speed amount:140` → rob 10 items → sell
  - Verify: Rare product baseValue ~25000 → final ~300k (12x)
  - Record money/hour → target ≈ 3× sector 4 baseline

- [ ] T029 [US3] Playtest economy validation - Sector 7 (190 speed, 18x multiplier):
  - Admin: `/speed amount:190` → rob 10 items → sell
  - Verify: Rare product baseValue ~35000 → final ~630k (18x)
  - Record money/hour → target ≈ 5× sector 4 baseline

- [ ] T030 [US3] Playtest economy validation - Sector 8 (250 speed, 25x multiplier):
  - Admin: `/speed amount:250` → rob 10 items → sell
  - Verify: Rare product baseValue ~50000 → final ~1.25M (25x)
  - Record money/hour → target ≈ 7× sector 4 baseline

- [ ] T031 [US3] Playtest economy validation - Sector 9 (320 speed, 35x multiplier):
  - Admin: `/speed amount:320` → rob 10 items → sell
  - Verify: Rare product baseValue ~80000 → final ~2.8M (35x)
  - Record money/hour → target ≈ 9× sector 4 baseline

- [ ] T032 [US3] Playtest economy validation - Sector 10 (400 speed, 50x multiplier):
  - Admin: `/speed amount:400` → rob 10 items → sell
  - Verify: Divino product baseValue 500k+ → final 25M+ (50x, endgame)
  - Record money/hour → target ≈ 10× sector 4 baseline

- [ ] T033 [US3] Validate police scaling in playtest:
  - Sector 5: policeSpeed 35, patrolSpeed 26, patrolCount 6, HP 300
  - Sector 6: policeSpeed 40, patrolSpeed 30, patrolCount 7, HP 350
  - Sector 7: policeSpeed 45, patrolSpeed 34, patrolCount 8, HP 400
  - Sector 8: policeSpeed 50, patrolSpeed 38, patrolCount 9, HP 450
  - Sector 9: policeSpeed 55, patrolSpeed 42, patrolCount 10, HP 500
  - Sector 10: policeSpeed 60, patrolSpeed 46, patrolCount 12, HP 550
  - Verify detection range, FOV, chase persistence scale per Constants formulas

- [ ] T034 [US3] Validate rarity weight normalization:
  - Simulate 10,000 loot rolls per sector (via script or manual)
  - Verify distribution matches BASE_RARITY_WEIGHTS (±5% tolerance)
  - Common ~49.7%, Uncommon ~24.9%, Rare ~9.9%, Epic ~5%, Legendary ~2.5%, etc.

- [ ] T035 [US3] Run `selene src` and `rojo build` to verify no errors

**Checkpoint**: User Story 3 complete - economy balanced and validated

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements affecting multiple user stories, regression testing, documentation

- [ ] T036 [P] Regression test: Verify sectors 1-4 unchanged (products, visuals, balance)
  - Playtest sectors 1-4 → confirm identical behavior to before

- [ ] T037 Run full lint: `selene src` (must show 0 errors)
- [ ] T038 Run full format: `stylua src` (must pass)
- [ ] T039 Run build: `rojo build` (must succeed)
- [ ] T040 [P] Quickstart validation: Execute all 6 steps from `specs/001-sectors-5-10-completion/quickstart.md`
- [ ] T041 [P] Performance check: Server memory < 100MB, startup < 3s, maxPartsActive < 5000
- [ ] T042 [P] Documentation: Update PROJECT_REFERENCE.md with sectors 5-10 details

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - **BLOCKS all user stories**
- **User Stories (Phase 3-5)**: All depend on Foundational phase completion
  - User stories can proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P2)
- **Polish (Phase 6)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - May integrate with US1 but independently testable
- **User Story 3 (P2)**: Can start after Foundational (Phase 2) - May integrate with US1/US2 but independently testable

### Within Each User Story

- Models/data population before visual validation
- Visual validation before economy validation
- Core implementation before integration testing
- Story complete before moving to next priority

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes, all user stories can start in parallel
- US1 product population tasks (T010-T015) all marked [P] - different sectors, same file but different table sections
- US2 visual validation tasks (T019-T025) can run in parallel per sector
- US3 economy validation tasks (T027-T034) can run in parallel per sector
- All Polish tasks marked [P] can run in parallel

---

## Parallel Example: User Story 1

```bash
# Launch all product population tasks for User Story 1 together:
Task: "Populate ProductsConfig.sectors[5].products (Puerto Industrial) in src/shared/ProductsConfig.luau"
Task: "Populate ProductsConfig.sectors[6].products (Distrito Tecnológico) in src/shared/ProductsConfig.luau"
Task: "Populate ProductsConfig.sectors[7].products (Casco Antiguo) in src/shared/ProductsConfig.luau"
Task: "Populate ProductsConfig.sectors[8].products (Zona Cero) in src/shared/ProductsConfig.luau"
Task: "Populate ProductsConfig.sectors[9].products (Ciudad Flotante) in src/shared/ProductsConfig.luau"
Task: "Populate ProductsConfig.sectors[10].products (Núcleo Divino) in src/shared/ProductsConfig.luau"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1 (36-42 products across 6 sectors)
4. **STOP and VALIDATE**: Test User Story 1 independently (playtest sectors 5-10)
5. Deploy/demo if ready

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1 (product data entry)
   - Developer B: User Story 2 (visual validation in Studio)
   - Developer C: User Story 3 (economy simulation/playtest)
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies (or different table sections in same file)
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence
- **Key file**: `src/shared/ProductsConfig.luau` - all data changes concentrated here
- **Validation**: `selene src` = 0 errors, `stylua src` pass, `rojo build` success, playtest F5