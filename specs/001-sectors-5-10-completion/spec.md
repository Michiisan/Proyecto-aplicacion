# Feature Specification: Completar Sectores 5-10

**Feature Branch**: `001-sectors-5-10-completion`

**Created**: 2026-11-24

**Status**: Draft

**Input**: User description: "completar sectores 5-10: poblar ProductsConfig.sectors[5-10] con productos balanceados, shelfConfigs, decorThemes, visual upgrades, rewardMultipliers coherentes con progresión 1-4. Sectores: 5-Puerto Industrial, 6-Distrito Tecnológico, 7-Casco Antiguo, 8-Zona Cero, 9-Ciudad Flotante, 10-Núcleo Divino. Incluir rarezas Común a Divino, categorías BusinessCategory, iconAssetIds placeholder, descripciones temáticas, weighted random weights."

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Robar en sectores nuevos (Priority: P1)

**Description**: Como jugador, quiero poder robar productos en los sectores 5 al 10, cada uno con su temática única, productos exclusivos y dificultad progresiva, para sentir progresión real al desbloquear nuevos sectores.

**Why this priority**: Los sectores 5-10 están vacíos (products = {}), bloqueando el 60% del contenido del mapa. Sin productos, no hay gameplay en esos sectores.

**Independent Test**: Entrar al sector 5 (requiere 100 speed), robar un producto del kiosco, huir a zona segura, vender y ver ganancias. Repetir para sectores 6-10.

**Acceptance Scenarios**:
1. **Given** jugador con 100+ speed en sector 5, **When** interactúa con ProximityPrompt del kiosco, **Then** roba producto válido del sector 5 y se inicia persecución policial
2. **Given** jugador en sector 8 (requiere 250 speed), **When** roba producto "Legendario" o superior, **Then** recompensa tiene valor acorde a rewardMultiplier 25x y rareza correcta
3. **Given** jugador completa robo en sector 10, **When** entrega en zona segura, **Then** gana dinero con multiplicador 50x y puede ver producto en inventario

---

### User Story 2 - Visuales y atmósfera por sector (Priority: P2)

**Description**: Como jugador, quiero que cada sector (5-10) tenga su propia identidad visual: decoración temática, estanterías apropiadas, iluminación, props y upgrades visuales de tienda coherentes con su nivel de seguridad.

**Why this priority**: Los sectores 1-4 ya tienen decorThemes, shelfConfigs, shopVisualUpgrades definidos. Los 5-10 necesitan paridad visual para mantener inmersión.

**Independent Test**: Entrar a cada sector y verificar: zona band color = themeColor, kiosco usa shelfConfig correcto, suelo/paredes/materiales = decorTheme, billboard muestra nombre y requisitos.

**Acceptance Scenarios**:
1. **Given** sector 5 (Puerto Industrial), **When** jugador entra, **Then** ve suelo Concrete, paredes Brick, iluminación ámbar, props: contenedores, grúas, filtraciones
2. **Given** sector 9 (Ciudad Flotante), **When** jugador entra, **Then** ve suelo Glass/ForceField, paredes neón cyan/magenta, props: plataformas flotantes, hologramas, drones
3. **Given** tienda nivel 15 en sector 6, **When** jugador mira exterior, **Then** ve upgrade visual "HolographicDisplay" activo

---

### User Story 3 - Balanceo de progresión y economía (Priority: P2)

**Description**: Como diseñador, quiero que los rewardMultipliers, requiredSpeed, police stats, y rareza weights escalen coherentemente desde sector 4 (5x, 70 speed) hasta sector 10 (50x, 400 speed), manteniendo curva de dificultad justa y recompensas significativas.

**Why this priority**: Sin balanceo correcto, sectores altos son imposibles o triviales, rompiendo progresión.

**Independent Test**: Simular 1000 robos por sector y verificar: tiempo promedio para robar + escapar < 5 min, ganancia/hora escala ~2x por sector, tasa de arrestos 10-30% según skill.

**Acceptance Scenarios**:
1. **Given** sector 5 (100 speed, 8x multiplier), **When** jugador promedio roba producto Rare, **Then** valor base ~3000-5000, ganancia final ~24k-40k
2. **Given** sector 10 (400 speed, 50x multiplier), **When** jugador roba producto Divino, **Then** valor base 500k+, ganancia final 25M+ (endgame)
3. **Given** policía sector 7, **When** detecta jugador, **Then** speed 45, detection range 82, FOV 112° (escalado correcto desde sector 1)

---

### Edge Cases

- ¿Qué pasa si jugador entra a sector sin speed requerido? → Barrera visual rechaza, notificación "Necesitas X speed"
- ¿Qué pasa si producto peso total ≠ 2000? → Normalizar weights para que suma ≈ 2000 (consistente con sectores 1-4)
- ¿Qué pasa si iconAssetId = 0? → Usar fallback: icono genérico por rareza (ya implementado en UI)
- ¿Sector 10 productos "Divino" weight = 1? → Sí, ultra-raro, consistente con BASE_RARITY_WEIGHTS

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST populate `ProductsConfig.sectors[5].products` with 6-7 products themed "Puerto Industrial" (contenedores, maquinaria, combustible, carga, herramientas, electrónica naval, manifiestos)
- **FR-002**: System MUST populate `ProductsConfig.sectors[6].products` with 6-7 products themed "Distrito Tecnológico" (componentes PC, drones, servidores, chips IA, realidad virtual, ciberdecks, núcleos cuánticos)
- **FR-003**: System MUST populate `ProductsConfig.sectors[7].products` with 6-7 products themed "Casco Antiguo" (antigüedades, arte, joyas vintage, manuscritos, relojes, monedas, reliquias)
- **FR-004**: System MUST populate `ProductsConfig.sectors[8].products` with 6-7 products themed "Zona Cero" (materiales radiactivos, mutágenos, tech prohibida, armamento, datos clasificados, artefactos extraños, núcleos inestables)
- **FR-005**: System MUST populate `ProductsConfig.sectors[9].products` with 6-7 products themed "Ciudad Flotante" (tecnología antigravedad, energía limpia, bio-ingeniería, IA consciente, teleportadores, materia programable, núcleos estelares)
- **FR-006**: System MUST populate `ProductsConfig.sectors[10].products` with 6-7 products themed "Núcleo Divino" (esencia divina, fragmentos de creación, omnitools, singularidades, archivos akáshicos, llaves universales, chispa primordial)
- **FR-007**: Each product MUST have: id, name, rarity (Común→Divino), baseValue (escalado), category (BusinessCategory), sectorOrigin, iconAssetId (0 placeholder), description, _shelfModel, _shelfScale, _displayOffset, _restockTime, _weight
- **FR-008**: Rarity weights per sector MUST sum to ~2000 and follow progression: sectors 5-6 more Common/Uncommon, sectors 7-8 more Rare/Epic, sectors 9-10 more Legendary/Divino
- **FR-009**: `rewardMultiplier` MUST progress: 5→8→12→18→25→35→50 (sectors 4-10) - exponential curve
- **FR-010**: `requiredSpeed` MUST progress: 70→100→140→190→250→320→400 (sectors 4-10)
- **FR-011**: Police stats MUST scale: policeSpeed, patrolSpeed, patrolCount per sector config
- **FR-012**: Each sector MUST have `shopConfig` with baseNpcSpawnRate, baseMaxCustomers, shelfLayout, decorTheme, securityLevel
- **FR-013**: `ProductsConfig.shelfConfigs` MUST include configs for new shelf types referenced by sectors 5-10
- **FR-014**: `ProductsConfig.decorThemes` MUST include themes for sectors 5-10 with floorMaterial, wallMaterial, lighting, props, upgradeVisuals
- **FR-015**: `ProductsConfig.shopVisualUpgrades` MUST include upgrades unlockable at shop levels relevant to sectors 5-10 (levels 15-50)
- **FR-016**: `ProductsConfig.shopLayouts` MUST support shelfLayouts used by sectors 5-10 (Island, Wall, U-Shape, L-Shape)
- **FR-017**: All new products MUST be added to `ProductsConfig.allProducts` lookup table automatically

### Key Entities

- **SectorConfig**: Extended with products array, themeColor, requiredSpeed, kioskName, side, policeSpeed, patrolSpeed, patrolCount, zoneLength, rewardMultiplier, unlockRequirement, shopConfig
- **ProductData**: id, name, rarity, baseValue, category, sectorOrigin, iconAssetId, description, _shelfModel, _shelfScale, _displayOffset, _restockTime, _weight
- **ShelfConfig**: name, modelAssetId, capacity, rows, columns, spacing, baseColor, theme, restockEffect
- **DecorTheme**: name, floorMaterial, floorColor, wallMaterial, wallColor, lighting, props, upgradeVisuals
- **ShopVisualUpgrade**: id, name, description, category, tier, cost, requiredShopLevel, visualEffect, applyToTheme, bonuses

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All 6 sectors (5-10) have 6-7 products each (36-42 total new products) defined and load without errors
- **SC-002**: Playtest: Player can rob, escape, and sell products from all 6 sectors in sequence (sector 5 → 10) in single session
- **SC-003**: Economy balance: Average money/hour at sector 5 ≈ 2× sector 4; sector 10 ≈ 10× sector 4 (endgame scaling)
- **SC-004**: Visual parity: Each sector has distinct decorTheme visible in Studio (floor, walls, lighting, props)
- **SC-005**: Weighted random: 10,000 simulated loot rolls per sector produce rarity distribution matching configured weights (±5%)
- **SC-006**: No regression: Sectors 1-4 unchanged, all existing tests pass, `selene src` = 0 errors, `rojo build` succeeds
- **SC-007**: Performance: Adding 42 products + 6 decorThemes + shelfConfigs increases server memory < 5MB, startup time < 1s

---

## Assumptions

- **A-001**: IconAssetIds remain 0 (placeholder) - actual asset IDs assigned later by art team
- **A-002**: Shelf modelAssetIds remain 0 - MeshParts/Blender models imported separately
- **A-003**: Existing `createProduct` helper function in ProductsConfig used for consistency
- **A-004**: RARITY_MAP and CATEGORIES mappings unchanged
- **A-005**: Sector side alternates: 5=-1, 6=1, 7=-1, 8=1, 9=-1, 10=1 (matches existing pattern)
- **A-006**: ZoneLength progression: 350→400→450→500→550→600 (existing pattern +50 per sector)
- **A-007**: Police patrolCount = sectorId + 1 (sector 5→6, sector 10→11) matching existing formula
- **A-008**: unlockRequirement type = "speed" for all (consistent with sectors 2-4)
- **A-009**: shopConfig.securityLevel = sectorId - 1 (sector 5→4, sector 10→9)
- **A-010**: decorTheme for sector 5 = "UrbanDecay" (reused), 6 = "HighTech", 7 = "Executive", 8 = "HighTech", 9 = "HighTech" (new variant), 10 = "Executive" (premium variant)

---

## Specification Quality Checklist

**Created**: 2026-11-24
**Feature**: Completar Sectores 5-10

### Content Quality
- [ ] No implementation details (languages, frameworks, APIs)
- [ ] Focused on user value and business needs
- [ ] Written for non-technical stakeholders
- [ ] All mandatory sections completed

### Requirement Completeness
- [ ] No [NEEDS CLARIFICATION] markers remain
- [ ] Requirements are testable and unambiguous
- [ ] Success criteria are measurable
- [ ] Success criteria are technology-agnostic
- [ ] All acceptance scenarios defined
- [ ] Edge cases identified
- [ ] Scope clearly bounded
- [ ] Dependencies and assumptions identified

### Feature Readiness
- [ ] All functional requirements have clear acceptance criteria
- [ ] User scenarios cover primary flows
- [ ] Feature meets measurable outcomes defined in Success Criteria
- [ ] No implementation details leak into specification

---

**Ready for `/speckit-clarify` or `/speckit-plan`**