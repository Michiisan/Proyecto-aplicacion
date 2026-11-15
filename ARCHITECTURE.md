# Arquitectura Modular - BloquePasto

## Resumen

Refactorización del script monolítico `BloquePasto.server.lua` a una arquitectura modular con **separation of concerns**, **configuración centralizada** y **sistemas desacoplados**.

---

## Estructura de Directorios

```
src/
├── server/
│   ├── BloquePasto.server.lua      # Entry point principal
│   ├── systems/                    # Sistemas de juego (Single Responsibility)
│   │   ├── init.luau               # Índice de exportación
│   │   ├── WorldBuilder.luau       # Construcción del mapa estático
│   │   ├── PlayerManager.luau      # Ciclo de vida del jugador
│   │   ├── TrainingSystem.luau     # Lógica de cintas de entrenamiento
│   │   ├── SectorSystem.luau       # Sectores, kioscos, productos
│   │   ├── PoliceSystem.luau       # IA de policía (patrulla/persecución)
│   │   └── LootSystem.luau         # Botín visual, zona segura, entrega
│   ├── modules/
│   │   └── GameManager.luau        # Orquestador del ciclo de vida
│   └── config/
│       └── GameModes.luau          # Configuraciones predefinidas
│
├── shared/                         # Código compartido cliente/servidor
│   ├── init.luau                   # Índice de exportación
│   ├── Config.luau                 # Configuración CENTRALIZADA (solo datos)
│   ├── Types.luau                  # Definiciones de tipos Luau
│   └── Utils.luau                  # Funciones utilitarias puras
```

---

## Principios de Diseño

### 1. Single Responsibility Principle
Cada sistema tiene **una sola razón para cambiar**:
- `WorldBuilder` → Solo crea/destruye partes del mapa
- `PlayerManager` → Solo gestiona estado del jugador
- `TrainingSystem` → Solo lógica de entrenamiento
- `SectorSystem` → Solo sectores y kioscos
- `PoliceSystem` → Solo IA de policía
- `LootSystem` → Solo botín y zona segura

### 2. Configuración Centralizada (`Config.luau`)
**Todos los valores mágicos** están en un solo lugar:
- Balanceo de juego (velocidades, recompensas, tiempos)
- Colores, tamaños, posiciones
- Textos de UI
- Parámetros de animación

> **Cambiar el balanceo ya no requiere tocar lógica**, solo editar `Config.luau`

### 3. Tipado Estricto (`Types.luau`)
- Type annotations para IDE support (autocompletado, detección de errores)
- Documentación viva de las estructuras de datos
- Interfaces de sistemas (`IWorldBuilder`, `IPlayerManager`, etc.)

### 4. Utilidades Puras (`Utils.luau`)
- Funciones sin efectos secundarios
- Fáciles de testear unitariamente
- Reutilizables entre sistemas

### 5. Inyección de Dependencias Implícita
Los sistemas requieren lo que necesitan:
```luau
local PlayerManager = require(script.Parent.PlayerManager)
local Config = require(ReplicatedStorage.Shared.Config)
```

---

## Flujo de Inicialización

```
BloquePasto.server.lua
       │
       ▼
GameManager.start()
       │
       ├─► WorldBuilder.build()        -- Mapa estático
       ├─► PlayerManager.initialize()  -- Eventos PlayerAdded/Removing
       ├─► TrainingSystem.initialize() -- Crea cintas + ProximityPrompts
       ├─► SectorSystem.initialize()   -- Crea sectores + kioscos + patrullas
       ├─► PoliceSystem.initialize()   -- Preparado para crear unidades
       └─► LootSystem.initialize()     -- Conecta ZonaSegura.Touched
```

---

## Comunicación Entre Sistemas

**Patrón: Eventos + Estado Compartido vía PlayerManager**

```luau
-- SectorSystem detecta robo → Notifica a PoliceSystem
PoliceSystem.startChase(player, zoneConfig)

-- PoliceSystem captura → Notifica a LootSystem + PlayerManager
LootSystem.loseLoot(player)
PlayerManager.respawnPlayer(player)

-- LootSystem detecta entrega en zona segura
PlayerManager.deliverLoot(player)  -- Actualiza dinero + limpia estado
LootSystem.destroyVisual(player)
```

**Ventajas:**
- Bajo acoplamiento (sistemas no se llaman directamente entre sí para todo)
- `PlayerManager` es la **única fuente de verdad** del estado del jugador
- Fácil de debuggear: `print(PlayerManager.getPlayerState(player))`

---

## Cómo Añadir Nuevas Funcionalidades

### Ejemplo: Nuevo tipo de sector "JEFE FINAL"

1. **Añadir config en `Config.luau`:**
```luau
Config.Sectors = {
    -- ... sectores existentes ...
    {
        name = "JEFE FINAL",
        startZ = -702,
        endZ = -852,
        side = 1,
        color = Color3.fromRGB(255, 50, 50),
        requiredSpeed = 50,
        policeSpeed = 60,
        patrolSpeed = 20,
        patrolCount = 3,
        reward = 5000,
        isBoss = true,        -- Nuevo campo
        bossHealth = 1000,    -- Nuevo campo
    },
}
```

2. **Extend Types.luau:**
```luau
export type SectorConfig = {
    -- ... campos existentes ...
    isBoss: boolean?,
    bossHealth: number?,
}
```

3. **Modificar SectorSystem._createSector()** para detectar `isBoss` y crear mecánica especial

4. **Crear BossSystem.luau** si la lógica es compleja

---

## Comandos de Admin (Consola Servidor)

```luau
-- Acceso vía _G.GameManager (expuesto en BloquePasto.server.lua)
_G.GameManager.getStats()           -- Estadísticas del juego
_G.GameManager.resetPlayer(player)  -- Respawn jugador
_G.GameManager.giveSpeed(player, 10)-- Dar velocidad
_G.GameManager.giveMoney(player, 1000) -- Dar dinero
_G.GameManager.setMaxSpeed(player)  -- Velocidad máxima instantánea
_G.GameManager.restart()            -- Reiniciar partida completa
```

---

## Testing

Cada sistema puede testearse independientemente:

```luau
-- Test WorldBuilder
local WorldBuilder = require(game.ServerScriptService.Server.Systems.WorldBuilder)
WorldBuilder.build()
-- Verificar que Workspace.RetroGrassWorld tiene las partes esperadas
WorldBuilder.cleanup()
-- Verificar limpieza completa

-- Test PlayerManager (mock Player)
local PlayerManager = require(...)
-- Verificar leaderstats creation, speed sync, etc.
```

---

## Migración desde Versión Anterior

| Antes (Monolítico) | Después (Modular) |
|---|---|
| Un archivo de 500+ líneas | 8 archivos < 200 líneas cada uno |
| Valores hardcodeados dispersos | `Config.luau` centralizado |
| Cambiar balanceo = buscar/editar lógica | Cambiar balanceo = editar `Config.luau` |
| Difícil testear | Cada sistema testeable independientemente |
| Añadir feature = modificar múltiples secciones | Añadir feature = crear/extender 1 sistema |
| Sin tipado | Type annotations completas |
| Debugging difícil | `PlayerManager.getPlayerState(player)` |

---

## Próximos Pasos Recomendados

1. **Sistema de Guardado** (DataStore) → `SaveSystem.luau`
2. **UI Cliente** → `src/client/` con RemoteEvents para sincronizar
3. **Logros/Estadísticas** → `StatsSystem.luau`
4. **Sistema de Rondas** → `RoundSystem.luau` en `GameManager`
5. **Config Dinámica** → Cargar `GameModes` al inicio vía voto