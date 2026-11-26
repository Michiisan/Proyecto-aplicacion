# Implementation Plan: Completar Sectores 5-10

**Branch**: `001-sectors-5-10-completion` | **Date**: 2026-11-24 | **Spec**: specs/001-sectors-5-10-completion/spec.md

**Input**: Feature specification from `specs/001-sectors-5-10-completion/spec.md`

## Summary

Completar los 6 sectores finales (5-10) del mapa "Roba una Tienda" poblando `ProductsConfig.sectors[5-10]` con 36-42 productos temáticos balanceados, shelfConfigs, decorThemes, shopVisualUpgrades y rewardMultipliers coherentes con la progresión exponencial de sectores 1-4. Cada sector tendrá identidad visual única (Puerto Industrial → Núcleo Divino) y curva de dificultad/recompensa que escale 8x→50x rewardMultiplier y 100→400 requiredSpeed.

## Technical Context

**Language/Version**: Luau (Roblox) --!strict
**Primary Dependencies**: 
- ProfileStore 1.0.3 (DataStore con session locking)
- Net (sleitnick/net) (remotes tipados type-safe)
- Wally 0.3.2 (package manager)
- Rojo 7.7.1 (sync VS Code ↔ Studio)
**Storage**: ProfileStore (PlayerData DataStore) + ConfigService (LiveOps)
**Testing**: TestEZ (unit tests), Playtest manual F5 (integration), Selene (lint), StyLua (format)
**Target Platform**: Roblox (Windows, Mobile, Xbox, VR)
**Project Type**: Roblox Experience (Game)
**Performance Goals**: Server startup < 3s, memory < 100MB, 60 FPS server, maxPartsActive < 5000
**Constraints**: Server-authoritative, rate limiting en remotes, anti-cheat validations, streaming enabled
**Scale/Scope**: 6 sectores, 36-42 productos, 6 decorThemes, ~10 shelfConfigs, ~15 shopVisualUpgrades

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Compliance | Notes |
|-----------|------------|-------|
| I. Arquitectura Modular Server-Authoritative | ✅ | ProductsConfig es shared config, SectorSystem construye mundo server-side |
| II. Rojo-First Development | ✅ | Cambios en src/shared/ProductsConfig.luau sync via Rojo |
| III. Type-Safety First | ✅ | Types.luau define ProductData, SectorConfig; --!strict en ProductsConfig |
| IV. Testing en Roblox | ✅ | Playtest F5 requerido para validar robo/escapar/vender en sectores 5-10 |
| V. Performance & Streaming | ✅ | Productos son data tables, no instancias; decorThemes aplicados en buildWorld() |
| VI. Visual Quality Standards | ✅ | decorThemes con floor/wall materials, lighting, props, upgradeVisuals por level |
| VII. Simplicity & YAGNI | ✅ | Reutilizar createProduct helper, patterns existentes, no nuevo sistemas |

**Gate Status**: ✅ PASS - No violations, all principles satisfied

## Project Structure

### Documentation (this feature)

```text
specs/001-sectors-5-10-completion/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (empty - no new remotes)
└── tasks.md             # Phase 2 output (/speckit-tasks command)
```

### Source Code (repository root)

```text
src/
├── shared/
│   ├── ProductsConfig.luau      # MAIN: sectores 5-10 products, shelfConfigs, decorThemes, shopVisualUpgrades
│   ├── Types.luau               # Types: ProductData, SectorConfig, ShelfConfig, DecorTheme, ShopVisualUpgrade
│   ├── Constants.luau           # RARITY_ORDER, RARITY_VALUE_MULTIPLIERS, BASE_RARITY_WEIGHTS
│   ├── Config.luau              # ConfigService wrapper (LiveOps)
│   └── Utils.luau               # formatNumber, formatTime helpers
├── server/
│   ├── systems/
│   │   ├── SectorSystem.luau    # buildWorld(), buildSector(), buildKiosk() - usa ProductsConfig
│   │   └── DataSystem.luau      # ProfileTemplate incluye shop.upgrades visuales
│   └── config/
│       └── GameConfig.luau      # shopBaseNPCSpawnRate, shopUpgradeCostMultiplier, etc.
└── client/
    ├── ui/
    │   ├── panels/
    │   │   └── ShopPanel.luau   # Muestra upgrades visuales de tienda
    │   └── components/
    └── controllers/
        └── SectorUIController.luau # Barreras visuales, indicadores sector
```

**Structure Decision**: Single project (Roblox experience). Modifications concentrated in `src/shared/ProductsConfig.luau` (data) and `src/server/systems/SectorSystem.luau` (world building). No new systems or remotes needed.

## Complexity Tracking

> No Constitution Check violations - all changes align with existing patterns

## Phase 0: Research

### Research Tasks Dispatched

1. **Rarity weight distribution patterns** - Analyze existing sectors 1-4 weights to derive formula for sectors 5-10
2. **DecorTheme visual progression** - Map UrbanDecay → Modern → Executive → HighTech progression to new sectors
3. **RewardMultiplier exponential curve** - Validate 8→12→18→25→35→50 scaling with economy simulation
4. **ShopVisualUpgrade tier mapping** - Determine which unlocks at shop levels 15-50 for sectors 5-10

### Research Findings (research.md)

**Decision**: Use existing `createProduct` helper with RARITY_MAP and CATEGORIES mappings. Weight formula: Common≈50% total, Uncommon≈25%, Rare≈12%, Epic≈6%, Legendary≈3%, Mythic≈1.5%, Cosmic≈1%, Secreto≈0.5%, Eterno≈0.25%, Divino≈0.1%, Nada≈5.6% (112). Sum ≈ 2000.

**Rationale**: Matches BASE_RARITY_WEIGHTS in Constants.luau. Sectors 1-4 use same distribution with sector-specific weight adjustments.

**Alternatives considered**: Flat weights per sector (rejected - breaks progression), manual per-product weights (rejected - 42 products × 11 rarities = error-prone).

**DecorTheme mapping**: 
- Sector 5 (Puerto Industrial): UrbanDecay (reused - gritty industrial)
- Sector 6 (Distrito Tecnológico): HighTech (neon, forcefield, holograms)
- Sector 7 (Casco Antiguo): Executive (marble, wood, chandeliers - premium antique)
- Sector 8 (Zona Cero): HighTech variant (radiation warning, containment)
- Sector 9 (Ciudad Flotante): HighTech variant (glass, antigravity, ethereal)
- Sector 10 (Núcleo Divino): Executive variant (gold, divine light, ultimate luxury)

**RewardMultiplier curve**: 
- Sector 4: 5.0x (base)
- Sector 5: 8.0x (1.6×)
- Sector 6: 12.0x (1.5×)
- Sector 7: 18.0x (1.5×)
- Sector 8: 25.0x (1.39×)
- Sector 9: 35.0x (1.4×)
- Sector 10: 50.0x (1.43×)
Average ~1.45× per sector, exponential feel.

**ShopVisualUpgrades for levels 15-50**: 
- Tier 3 (level 15): holographic_display, auto_doors
- Tier 4 (level 25): vip_lounge, drone_delivery
- Tier 5 (level 50): quantum_core
Existing upgrades in ProductsConfig cover this - just need applyToTheme mapping.

## Phase 1: Design & Contracts

### Data Model (data-model.md)

#### Extended Entities

**SectorConfig** (extends existing in ProductsConfig):
```lua
type SectorConfig = {
  id: number,                    -- 5-10
  name: string,                  -- "PUERTO INDUSTRIAL", etc.
  themeColor: Color3,
  requiredSpeed: number,         -- 100, 140, 190, 250, 320, 400
  kioskName: string,
  kioskModel: string,
  side: number,                  -- -1 or 1 (alternating)
  products: { ProductData },     -- 6-7 products each
  policeSpeed: number,           -- scaled from base
  patrolSpeed: number,
  patrolCount: number,           -- sectorId + 1
  zoneLength: number,            -- 350, 400, 450, 500, 550, 600
  rewardMultiplier: number,      -- 8, 12, 18, 25, 35, 50
  unlockRequirement: { type: "speed", value: number },
  shopConfig: {
    baseNpcSpawnRate: number,
    baseMaxCustomers: number,
    shelfLayout: string,         -- "L-Shape", "U-Shape", "Island", "Wall"
    decorTheme: string,          -- "UrbanDecay", "HighTech", "Executive"
    securityLevel: number,       -- sectorId - 1
  }
}
```

**ProductData** (existing, populated for sectors 5-10):
```lua
type ProductData = {
  id: string,
  name: string,
  rarity: Types.Rarity,          -- Común → Divino
  baseValue: number,             -- scaled by sector
  category: Types.BusinessCategory, -- Armas, Tools, Pets, Boosts, Cosmetics, Utility
  sectorOrigin: number,          -- 5-10
  iconAssetId: number,           -- 0 (placeholder)
  description: string,
  -- Visual fields (prefixed _)
  _shelfModel: string,           -- "ShelfSecure", "ShelfArtifact", etc.
  _shelfScale: Vector3,
  _displayOffset: Vector3,
  _restockTime: number,
  _weight: number,               -- for weighted random
}
```

**ShelfConfig** (new entries in ProductsConfig.shelfConfigs):
```lua
type ShelfConfig = {
  name: string,
  modelAssetId: number,          -- 0
  capacity: number,
  rows: number,
  columns: number,
  spacing: Vector3,
  baseColor: Color3,
  theme: string,                 -- "UrbanDecay", "HighTech", "Executive", "HighTech"
  restockEffect: string,
}
```
New: ShelfIndustrial, ShelfTechComponents, ShelfAntiques, ShelfContainment, ShelfAntigravity, ShelfDivine

**DecorTheme** (new entries in ProductsConfig.decorThemes):
```lua
type DecorTheme = {
  name: string,
  floorMaterial: Enum.Material,
  floorColor: Color3,
  wallMaterial: Enum.Material,
  wallColor: Color3,
  lighting: {
    ambient: Color3,
    pointLights: { Color3 },
  },
  props: { string },
  upgradeVisuals: {
    [level: number]: { addProps: { string }, floorColor?: Color3, wallColor?: Color3, floorMaterial?: Enum.Material }
  }
}
```

**ShopVisualUpgrade** (existing, extend applyToTheme):
```lua
type ShopVisualUpgrade = {
  id: string,
  name: string,
  description: string,
  category: string,
  tier: number,
  cost: number,
  requiredShopLevel: number,
  visualEffect: string,
  applyToTheme: { string },      -- add new themes
  -- Bonus fields
  npcAttractionBonus?: number,
  theftReduction?: number,
  npcSpeedBonus?: number,
  salePriceBonus?: number,
  premiumCustomerChance?: number,
  restockSpeedMultiplier?: number,
  allStatsMultiplier?: number,
}
```

### Contracts

No new RemoteEvents/RemoteFunctions required. Feature is data-driven via ProductsConfig consumed by existing SectorSystem, ShopSystem, DataSystem.

**Existing contracts used**:
- `Sector_RequestEnter` (RemoteEvent) - player enters sector
- `Sector_RobStore` (RemoteEvent) - player robs kiosk
- `Sector_Exit` (RemoteEvent) - player leaves sector
- `ProfileUpdated` (RemoteEvent) - server → client data sync
- `Notify` (RemoteEvent) - server → client notifications
- `Data_FullSync` (RemoteEvent) - initial data sync
- `Shop_BuyLuckItem`, `Shop_BuyTrail`, `Shop_EquipLuckItem`, `Shop_EquipTrail` - shop upgrades

### Quickstart Validation Guide (quickstart.md)

#### Prerequisites
- Roblox Studio open with project place
- Rojo server running: `rojo serve` (localhost:34872)
- Wally packages installed: `wally install`
- Selene pass: `selene src` (0 errors)
- StyLua pass: `stylua src`

#### Test Procedure

1. **Start Playtest (F5)**
   - Verify Server Output shows: `[SectorSystem] Mundo construido`, `[DataSystem] Initialized with ProfileStore`

2. **Test Sector 5 Access**
   - Use admin: `/speed amount:100` (requires 100 speed)
   - Walk to sector 5 (Puerto Industrial, left side, green theme)
   - Verify: Zone band color = themeColor (104,201,71), kiosk "Almacén Puerto", billboard shows "REQ: 100 SPD"
   - Rob a product via ProximityPrompt
   - Verify: Police chase starts (6 patrols), loot visual appears on player
   - Run to Zona Segura (lobby)
   - Verify: Money added with 8x multiplier, notification "¡Entregaste botín por $X!"

3. **Test Sectors 6-10 Progression**
   - Repeat for each sector with required speed:
     - Sector 6: 140 speed, teal theme, 12x multiplier
     - Sector 7: 190 speed, orange theme, 18x multiplier
     - Sector 8: 250 speed, purple theme, 25x multiplier
     - Sector 9: 320 speed, cyan theme, 35x multiplier
     - Sector 10: 400 speed, gold theme, 50x multiplier
   - Verify each: unique decorTheme (floor/walls/props), correct police count (sectorId+1), products match theme

4. **Test Economy Balance**
   - Admin: `/coins amount:1000000` (reset money)
   - Rob 10 items per sector, sell at Zona Segura
   - Record money/hour per sector
   - Verify: Sector 5 ≈ 2× Sector 4, Sector 10 ≈ 10× Sector 4

5. **Test Shop Visual Upgrades**
   - Admin: `/setcoins amount:500000` (money for upgrades)
   - Open Shop (M key), upgrade to level 15, 25, 50
   - Verify visual upgrades appear in sector matching decorTheme

6. **Regression Test**
   - Verify sectors 1-4 unchanged (products, visuals, balance)
   - Run `selene src` - 0 errors
   - Run `rojo build` - success

#### Expected Outcomes
- All 6 sectors playable end-to-end
- 36-42 new products obtainable
- Visual parity with sectors 1-4
- Economy scaling verified
- No lint/build errors

---

## Phase 2: Tasks (Generated by `/speckit-tasks`)

*Will be created after plan approval. Tasks organized by user story:*
- US1 (P1): Products data entry (6 sectors × 6-7 products)
- US2 (P2): decorThemes, shelfConfigs, shopVisualUpgrades theme mapping
- US3 (P2): Balance validation, weight normalization, playtest verification
- Polish: Documentation, regression testing

---

**Ready for `/speckit-tasks` after plan review and approval**