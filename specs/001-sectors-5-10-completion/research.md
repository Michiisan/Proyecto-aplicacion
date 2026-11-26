# Research: Completar Sectores 5-10

**Feature**: specs/001-sectors-5-10-completion
**Date**: 2026-11-24

---

## Research Task 1: Rarity Weight Distribution Patterns

**Question**: How should rarity weights be distributed across sectors 5-10 to maintain progression consistency with sectors 1-4?

**Findings**:
- Constants.BASE_RARITY_WEIGHTS sums to ~2012 (target ~2000)
- Distribution: Common 1000 (49.7%), Uncommon 500 (24.9%), Rare 200 (9.9%), Epic 100 (5.0%), Legendary 50 (2.5%), Mythic 20 (1.0%), Cosmic 10 (0.5%), Secreto 5 (0.25%), Eterno 2 (0.1%), Divino 1 (0.05%), Nada 112 (5.6%)
- Sectors 1-4 use same base weights with sector-specific product selection (higher sectors have higher rarity products in their loot tables)

**Decision**: Use identical weight distribution for all sectors. Progression achieved via:
1. Product baseValue scaling per sector (sector 5: ~2000-50000, sector 10: ~50000-500000+)
2. rewardMultiplier scaling (8x → 50x)
3. Product rarity mix per sector: sectors 5-6 include more Common/Uncommon, sectors 9-10 include more Legendary/Divino

**Rationale**: Matches existing pattern. Weight normalization automatic in DataSystem.OpenCase and SectorSystem loot calculation.

---

## Research Task 2: DecorTheme Visual Progression

**Question**: Which decorThemes map to sectors 5-10 for coherent visual progression?

**Findings**:
Existing themes in ProductsConfig.decorThemes:
- UrbanDecay (sector 1): Concrete, Brick, warm amber lights, trash/grime props
- Modern (sector 2): SmoothPlastic, white/gray walls, cyan lights, plants/digital signage
- Executive (sector 3): Marble, Wood, gold lights, leather/chandelier/art
- HighTech (sector 4): Neon, ForceField, blue/purple lights, holograms/scanners

**Decision - Sector Theme Mapping**:
| Sector | Name | Theme | Variant Reasoning |
|--------|------|-------|-------------------|
| 5 | Puerto Industrial | UrbanDecay | Reused - gritty industrial, containers, cranes |
| 6 | Distrito Tecnológico | HighTech | Neon, holograms, servers, clean tech aesthetic |
| 7 | Casco Antiguo | Executive | Premium antique - marble, wood, chandeliers, vaulted |
| 8 | Zona Cero | HighTech (Radiation) | Containment - warning stripes, radiation symbols, forcefields |
| 9 | Ciudad Flotante | HighTech (Ethereal) | Glass, antigravity platforms, ethereal cyan/white, drones |
| 10 | Núcleo Divino | Executive (Divine) | Gold, divine light, marble columns, ultimate luxury |

**Rationale**: Alternates Industrial → Tech → Premium → Tech variants → Ultimate Premium. Creates visual rhythm.

---

## Research Task 3: RewardMultiplier Exponential Curve

**Question**: Does 8→12→18→25→35→50 rewardMultiplier scaling produce fair economy progression?

**Findings**:
- Sector 4: 5.0x (base, 70 speed)
- Sector 5: 8.0x (100 speed) = 1.6× sector 4
- Sector 6: 12.0x (140 speed) = 1.5× sector 5
- Sector 7: 18.0x (190 speed) = 1.5× sector 6
- Sector 8: 25.0x (250 speed) = 1.39× sector 7
- Sector 9: 35.0x (320 speed) = 1.4× sector 8
- Sector 10: 50.0x (400 speed) = 1.43× sector 9

Speed requirement growth: 100→140 (1.4×) →190 (1.36×) →250 (1.32×) →320 (1.28×) →400 (1.25×)

**Decision**: Keep specified multipliers. Slight deceleration in speed requirement growth vs reward growth = fair risk/reward.

**Validation Method**: Simulate 1000 robos per sector with average player skill. Target: money/hour sector 5 ≈ 2× sector 4, sector 10 ≈ 10× sector 4.

---

## Research Task 4: ShopVisualUpgrade Tier Mapping

**Question**: Which shopVisualUpgrades unlock at shop levels relevant to sectors 5-10 (levels 15-50)?

**Findings**:
Existing upgrades in ProductsConfig.shopVisualUpgrades:
- Tier 1 (level 2-3): lighting_basic, floor_tiles
- Tier 2 (level 5-6): neon_sign, security_camera
- Tier 3 (level 10-15): auto_doors, holographic_display
- Tier 4 (level 25-35): vip_lounge, drone_delivery
- Tier 5 (level 50): quantum_core

**Decision**: Extend applyToTheme for new decorThemes:
- UrbanDecay (sector 5): all tiers apply
- HighTech (sectors 6, 8, 9): all tiers apply (tech themes)
- Executive (sectors 7, 10): all tiers apply (premium themes)

No new upgrades needed - existing cover levels 15-50.

---

## Research Task 5: Product BaseValue Scaling

**Question**: What baseValue ranges for products in sectors 5-10?

**Findings**:
Sector 4 products: 2000 (Common) → 500000 (Diamond/Nada)
Sector 4 rewardMultiplier: 5.0x
Effective value range: 10k → 2.5M

**Decision - BaseValue Ranges (pre-multiplier)**:
| Sector | Common | Uncommon | Rare | Epic | Legendary | Mythic | Cosmic | Secreto | Eterno | Divino |
|--------|--------|----------|------|------|-----------|--------|--------|---------|--------|--------|
| 5 (8x) | 2,000 | 5,000 | 15,000 | 40,000 | 100,000 | 250,000 | 600,000 | 1.5M | 3M | 6M |
| 6 (12x) | 3,000 | 8,000 | 25,000 | 60,000 | 150,000 | 400,000 | 1M | 2.5M | 5M | 10M |
| 7 (18x) | 5,000 | 12,000 | 35,000 | 100,000 | 250,000 | 600,000 | 1.5M | 4M | 8M | 15M |
| 8 (25x) | 8,000 | 20,000 | 50,000 | 150,000 | 400,000 | 1M | 2.5M | 6M | 12M | 25M |
| 9 (35x) | 12,000 | 30,000 | 80,000 | 250,000 | 600,000 | 1.5M | 4M | 10M | 20M | 40M |
| 10 (50x) | 20,000 | 50,000 | 120,000 | 400,000 | 1M | 2.5M | 6M | 15M | 30M | 60M |

Effective (with multiplier): Sector 5 Common = 16k, Sector 10 Divino = 3B (endgame)

**Rationale**: Smooth exponential curve. Player at sector 10 with max evolutions (luckMult 2x, moneyMult 3x) can earn billions per Divino item - appropriate for endgame.

---

## Research Task 6: Police Stat Scaling

**Question**: Police stats for sectors 5-10?

**Findings**:
Constants: POLICE_PER_SECTOR = 2, POLICE_BASE_HP = 50, POLICE_HP_PER_SECTOR = 50, POLICE_BASE_SPEED = 8, POLICE_SPEED_PER_SECTOR = 2
SectorSystem uses: policeSpeed, patrolSpeed, patrolCount per sector config

**Decision**:
| Sector | policeSpeed | patrolSpeed | patrolCount | HP (base + perSector) |
|--------|-------------|-------------|-------------|----------------------|
| 5 | 35 | 26 | 6 | 300 |
| 6 | 40 | 30 | 7 | 350 |
| 7 | 45 | 34 | 8 | 400 |
| 8 | 50 | 38 | 9 | 450 |
| 9 | 55 | 42 | 10 | 500 |
| 10 | 60 | 46 | 12 | 550 |

patrolCount = sectorId + 1 (sector 5→6, sector 10→11, but cap at 12 for sector 10)
Matches existing pattern in ProductsConfig placeholders.

---

## Summary of Decisions

| Topic | Decision |
|-------|----------|
| Rarity weights | Use BASE_RARITY_WEIGHTS unchanged; progression via product mix + rewardMultiplier |
| DecorThemes | 5:UrbanDecay, 6:HighTech, 7:Executive, 8:HighTech(Rad), 9:HighTech(Ethereal), 10:Executive(Divine) |
| RewardMultipliers | 8, 12, 18, 25, 35, 50 (as specified) |
| ShopVisualUpgrades | Extend applyToTheme for new themes; no new upgrades needed |
| BaseValue ranges | Table above - smooth exponential per sector/rarity |
| Police stats | Table above - linear scaling with sectorId |

All decisions align with existing codebase patterns and Constants.luau values.