# Data Model: Completar Sectores 5-10

**Feature**: specs/001-sectors-5-10-completion
**Date**: 2026-11-24
**Source**: research.md, spec.md, Types.luau, ProductsConfig.luau

---

## Entities

### SectorConfig (Extended)

**Location**: `src/shared/ProductsConfig.luau` → `ProductsConfig.sectors[5-10]`

```lua
type SectorConfig = {
  -- Identity
  id: number,                          -- 5-10
  name: string,                        -- "PUERTO INDUSTRIAL", etc.
  themeColor: Color3,                  -- Unique per sector
  
  -- Access Requirements
  requiredSpeed: number,               -- 100, 140, 190, 250, 320, 400
  unlockRequirement: { 
    type: "speed", 
    value: number 
  },
  
  -- Kiosk Configuration
  kioskName: string,                   -- "Almacén Puerto", "TechHub", etc.
  kioskModel: string,                  -- "KioscoBase" (reused)
  side: number,                        -- -1 (left) or 1 (right), alternating
  
  -- Products (6-7 per sector)
  products: { ProductData },
  
  -- Police Configuration
  policeSpeed: number,                 -- 35, 40, 45, 50, 55, 60
  patrolSpeed: number,                 -- 26, 30, 34, 38, 42, 46
  patrolCount: number,                 -- 6, 7, 8, 9, 10, 12
  
  -- Zone Geometry
  zoneLength: number,                  -- 350, 400, 450, 500, 550, 600
  
  -- Economy
  rewardMultiplier: number,            -- 8, 12, 18, 25, 35, 50
  
  -- Shop Configuration (for player-owned shops in sector)
  shopConfig: {
    baseNpcSpawnRate: number,          -- 0.5, 0.6, 0.5, 0.4, 0.5, 0.6
    baseMaxCustomers: number,          -- 4, 5, 4, 3, 4, 5
    shelfLayout: string,               -- "L-Shape", "U-Shape", "Island", "Wall"
    decorTheme: string,                -- "UrbanDecay", "HighTech", "Executive"
    securityLevel: number,             -- 4, 5, 6, 7, 8, 9 (sectorId - 1)
  }
}
```

**Validation Rules**:
- `id` must be 5-10, unique, sequential
- `requiredSpeed` strictly increasing
- `rewardMultiplier` strictly increasing
- `themeColor` unique per sector
- `side` alternates: 5=-1, 6=1, 7=-1, 8=1, 9=-1, 10=1
- `patrolCount` = min(sectorId + 1, 12)
- `securityLevel` = sectorId - 1
- `zoneLength` = 300 + (sectorId - 4) * 50

---

### ProductData (Populated for sectors 5-10)

**Location**: `src/shared/ProductsConfig.luau` → `ProductsConfig.sectors[5-10].products` + `ProductsConfig.allProducts`

```lua
type ProductData = {
  -- Core Identity
  id: string,                          -- Unique: "container_carga", "chip_ia", etc.
  name: string,                        -- Display name: "Contenedor de Carga"
  rarity: Types.Rarity,                -- Común | Poco Común | Raro | Épico | Legendario | Mítico | Cósmico | Secreto | Eterno | Divino | Nada
  baseValue: number,                   -- Pre-multiplier value (see research.md tables)
  category: Types.BusinessCategory,    -- Armas | Tools | Pets | Boosts | Cosmetics | Utility
  sectorOrigin: number,                -- 5-10 (matches parent sector)
  
  -- Visual (placeholder)
  iconAssetId: number,                 -- 0 (assigned later by art)
  description: string,                 -- Flavor text
  
  -- ShopSystem v2 Visual Fields (prefixed _)
  _shelfModel: string,                 -- ShelfConfig key: "ShelfIndustrial", "ShelfTechComponents", etc.
  _shelfScale: Vector3,                -- Model scale
  _displayOffset: Vector3,             -- Position offset on shelf
  _restockTime: number,                -- Seconds to restock
  _weight: number,                     -- Rarity weight for weighted random (from BASE_RARITY_WEIGHTS)
}
```

**Validation Rules**:
- `id` globally unique across all sectors
- `rarity` must be valid Types.Rarity
- `category` must be valid Types.BusinessCategory
- `sectorOrigin` matches parent sector id
- `_weight` matches Constants.BASE_RARITY_WEIGHTS[rarity]
- `baseValue` within sector/rarity range (research.md)
- `_shelfModel` must exist in ProductsConfig.shelfConfigs
- Sum of `_weight` per sector ≈ 2000

**Relationships**:
- Belongs to one SectorConfig (sectorOrigin)
- Referenced by DataSystem.inventory, ShopSystem.shop.ownedProducts
- Lookup via ProductsConfig.allProducts[id]

---

### ShelfConfig (New Entries)

**Location**: `src/shared/ProductsConfig.luau` → `ProductsConfig.shelfConfigs`

```lua
type ShelfConfig = {
  name: string,                        -- "Estantería Industrial", etc.
  modelAssetId: number,                -- 0 (MeshPart later)
  capacity: number,                    -- Total slots
  rows: number,
  columns: number,
  spacing: Vector3,                    -- X, Y, Z spacing between items
  baseColor: Color3,                   -- Shelf tint color
  theme: string,                       -- "UrbanDecay" | "HighTech" | "Executive"
  restockEffect: string,               -- "DustPuff" | "DataStream" | "GoldGlow" | "SecureUnlock" | "AntigravityFloat" | "DivineAura"
}
```

**New ShelfConfigs for sectors 5-10**:

| Key | Name | Theme | Capacity | Rows×Cols | Spacing | BaseColor | RestockEffect |
|-----|------|-------|----------|-----------|---------|-----------|---------------|
| ShelfIndustrial | Estantería Industrial | UrbanDecay | 12 | 3×4 | (1.2,0.8,0.5) | RGB(120,100,80) | DustPuff |
| ShelfTechComponents | Estantería Componentes Tech | HighTech | 10 | 2×5 | (1.3,1,0.5) | RGB(60,80,120) | DataStream |
| ShelfAntiques | Estantería Antigüedades | Executive | 8 | 2×4 | (1.5,1.2,0.6) | RGB(180,150,100) | GoldGlow |
| ShelfContainment | Estantería Contención | HighTech | 4 | 1×4 | (2.5,2,1) | RGB(40,40,60) | SecureUnlock |
| ShelfAntigravity | Estantería Antigravedad | HighTech | 6 | 2×3 | (2,1.5,0.8) | RGB(100,200,255) | AntigravityFloat |
| ShelfDivine | Estantería Divina | Executive | 1 | 1×1 | (3,3,1.5) | RGB(255,215,0) | DivineAura |

**Validation Rules**:
- `modelAssetId` = 0 (placeholder)
- `capacity` = rows × columns
- `theme` matches decorTheme of using sector
- `restockEffect` unique per theme

---

### DecorTheme (New Entries)

**Location**: `src/shared/ProductsConfig.luau` → `ProductsConfig.decorThemes`

```lua
type DecorTheme = {
  name: string,                        -- "Puerto Industrial", etc.
  floorMaterial: Enum.Material,
  floorColor: Color3,
  wallMaterial: Enum.Material,
  wallColor: Color3,
  lighting: {
    ambient: Color3,
    pointLights: { Color3 },
  },
  props: { string },                   -- Prop names for MapGenerator
  upgradeVisuals: {                    -- Key = shop level
    [number]: {
      addProps: { string },
      floorColor?: Color3,
      wallColor?: Color3,
      floorMaterial?: Enum.Material,
    }
  }
}
```

**New DecorThemes for sectors 5-10**:

| Key | Name | Floor | Walls | Lighting | Props | UpgradeVisuals |
|-----|------|-------|-------|----------|-------|----------------|
| UrbanDecay (reuse) | Puerto Industrial | Concrete | Brick | Amber | Containers, Cranes, Pipes, Crates | Levels 2,5,10,20 |
| HighTech (reuse) | Distrito Tecnológico | SmoothPlastic | ForceField | Cyan/Purple | Holograms, Servers, Scanners, Drones | Levels 2,5,10,20 |
| Executive (reuse) | Casco Antiguo | Marble | Wood | Gold | Vases, Paintings, Chandeliers, Vaults | Levels 2,5,10,20 |
| HighTechRadiation | Zona Cero | Neon (Red) | ForceField | Red/Orange | Radiation Signs, Containment, Barrels, Geiger | Levels 2,5,10,20 |
| HighTechEthereal | Ciudad Flotante | Glass | ForceField | Cyan/White | Floating Platforms, Antigravity, Crystals, Drones | Levels 2,5,10,20 |
| ExecutiveDivine | Núcleo Divino | Marble (Gold) | Wood (Gold) | Gold/White | Divine Statues, Altars, Light Beams, Particles | Levels 2,5,10,20 |

**Validation Rules**:
- Reuse base themes where possible (UrbanDecay, HighTech, Executive)
- New variants only for unique sectors (8, 9, 10)
- `upgradeVisuals` keys: 2, 5, 10, 20 (match existing pattern)

---

### ShopVisualUpgrade (Extended applyToTheme)

**Location**: `src/shared/ProductsConfig.luau` → `ProductsConfig.shopVisualUpgrades`

```lua
type ShopVisualUpgrade = {
  id: string,
  name: string,
  description: string,
  category: string,                    -- Lighting, Flooring, Exterior, Security, Entrance, Display, Interior, Logistics, Core
  tier: number,                        -- 1-5
  cost: number,
  requiredShopLevel: number,
  visualEffect: string,
  applyToTheme: { string },            -- EXTENDED: add new themes
  -- Optional bonuses
  npcAttractionBonus?: number,
  theftReduction?: number,
  npcSpeedBonus?: number,
  salePriceBonus?: number,
  premiumCustomerChance?: number,
  restockSpeedMultiplier?: number,
  allStatsMultiplier?: number,
}
```

**applyToTheme Updates**:

| Upgrade ID | Existing applyToTheme | New applyToTheme (Extended) |
|------------|----------------------|----------------------------|
| lighting_basic | UrbanDecay, Modern, Executive, HighTech | + UrbanDecay, HighTech, Executive, HighTechRadiation, HighTechEthereal, ExecutiveDivine |
| floor_tiles | UrbanDecay, Modern, Executive | + UrbanDecay, Executive, HighTechRadiation, ExecutiveDivine |
| neon_sign | UrbanDecay, Modern, HighTech | + UrbanDecay, HighTech, HighTechRadiation, HighTechEthereal |
| security_camera | All | All (no change) |
| auto_doors | Modern, Executive, HighTech | + HighTechRadiation, HighTechEthereal, ExecutiveDivine |
| holographic_display | Modern, HighTech | + HighTech, HighTechRadiation, HighTechEthereal |
| vip_lounge | Executive, HighTech | + Executive, ExecutiveDivine |
| drone_delivery | Modern, HighTech | + HighTech, HighTechRadiation, HighTechEthereal |
| quantum_core | HighTech | + HighTech, HighTechRadiation, HighTechEthereal |

**Validation Rules**:
- No new upgrades needed for levels 15-50
- Existing tiers cover: Tier 3 (level 15), Tier 4 (level 25-35), Tier 5 (level 50)
- applyToTheme includes all sector decorThemes

---

## State Transitions

### Sector Unlock Flow
```
Player.currentSpeed >= sector.requiredSpeed
    → SectorSystem.buildSector() creates zone
    → SectorSystem.spawnPatrols() spawns police
    → Player can EnterSector (RemoteEvent)
    → SectorSystem.updateBarrier(canEnter=true)
    → Player robs kiosk (ProximityPrompt)
    → SectorSystem.attemptRob() validates speed, adds to inventory
    → SectorSystem.startChase() spawns chasers
    → Player reaches ZonaSegura (Touched)
    → DataSystem.DeliverLoot() calculates value × rewardMultiplier
    → Money added, inventory cleared
```

### Shop Visual Upgrade Flow
```
Player.shop.level >= upgrade.requiredShopLevel
    → Player purchases upgrade (Shop_BuyLuckItem/Shop_BuyTrail)
    → DataSystem.SetValue("shop.upgrades", ...)
    → SectorSystem.RefreshPlayerSlotVisuals()
    → MapGenerator applies upgradeVisuals[level] for sector's decorTheme
    → Client receives ProfileUpdated with new shop data
```

---

## Lookup Tables

### ProductsConfig.allProducts
Auto-populated from `ProductsConfig.sectors[1-10].products` on module load.
```lua
ProductsConfig.allProducts[productId] = ProductData
```
Used by: DataSystem, ShopSystem, SectorSystem, UI controllers.

### Rarity Weight Normalization
```lua
-- In DataSystem.OpenCase / SectorSystem loot calculation
local totalWeight = 0
for _, entry in ipairs(lootTable) do totalWeight += entry.weight end
local roll = math.random() * totalWeight
-- Select entry where cumulative weight >= roll
```
Ensures distribution matches BASE_RARITY_WEIGHTS regardless of sector product count.

---

## Migration Notes

**Schema Version**: Increment Constants.SCHEMA_VERSION if PlayerProfile changes.
- No PlayerProfile changes for this feature (data-only in ProductsConfig)
- ProfileService.Reconcile() handles missing fields automatically
- DataSystem.migrateProfile() adds defaults for new fields

**Backward Compatibility**:
- Sectors 1-4 unchanged
- Existing products unchanged
- New sectors only accessible at requiredSpeed
- No breaking changes to remotes or data structures