# 📋 PROJECT REFERENCE - aplicacion (Roblox)

**Última actualización:** 2026-11-19
**Usuario:** WinterOS (UserId: 204161755)
**Directorio:** `C:\Program Files\Git\Proyecto\aplicacion`

---

## 🎯 ESTADO DEL PROYECTO

### ✅ Sistemas implementados y funcionando:
| Sistema | Archivo principal | Qué hace |
|---------|-------------------|----------|
| **ShopSystem** | `src/server/Systems/ShopSystem.luau` | Tienda server-authoritative (compra/equip, validación, rate limit) |
| **DataSystem** | `src/server/Systems/DataSystem.luau` | **ProfileStore real** - persistencia DataStore con session locking |
| **LeaderstatsSystem** | `src/server/Systems/LeaderstatsSystem.luau` | 💰 Monedas en leaderboard (esquina sup. der.) |
| **DailyRewardsSystem** | `src/server/Systems/DailyRewardsSystem.luau` | Recompensa diaria con racha (streak) + bonus |
| **AdminPanelSystem** | `src/server/Systems/AdminPanelSystem.luau` | 14 comandos admin (solo UserId 204161755) |

### ✅ Controllers (Client):
| Controller | Archivo | Qué hace |
|------------|---------|----------|
| **ShopUIController** | `src/client/Controllers/ShopUIController.luau` | UI tienda completa (grid, animaciones, notificaciones) |
| **DailyRewardsController** | `src/client/Controllers/DailyRewardsController.luau` | Panel 🎁 recompensa diaria (esquina sup. der.) |
| **AdminPanelController** | `src/client/Controllers/AdminPanelController.luau` | Panel admin F2 (comandos, output, autocompletado) |

### ✅ Shared (ReplicatedStorage/Shared):
- `Types.luau` - Tipos estrictos (PlayerProfile, ShopItem, DailyReward, AdminCommand, etc.)
- `Config.luau` - Valores tuneables (items, precios, cooldowns, ADMIN_USER_IDS)
- `Remotes.luau` - 11 remotes tipados (definición única)
- `Util/ShopLogic.luau` - Lógica pura testeable (validación, precios, inmutabilidad)
- `Util/ShopLogic.spec.luau` - Unit tests

---

## 🛠 TOOLCHAIN INSTALADO

| Herramienta | Versión | Cómo se usa |
|-------------|---------|-------------|
| **Rojo** | 7.7.1 | `rojo serve` → sincroniza `src/` ↔ Studio |
| **Wally** | 0.3.2 | `wally install` → descarga paquetes a `ServerPackages/` |
| **Selene** | 0.27.1 | `selene src` → lint (0 errors objetivo) |
| **StyLua** | 0.20.0 | `stylua src` → format (auto-fix) |
| **ProfileStore** | 1.0.3 | Via Wally (`lm-loleris/profilestore@1.0.3`) |

**Instalación:** Via `aftman` (ya configurado en `aftman.toml`) o `rokit`.

---

## 🚀 WORKFLOW DE DESARROLLO

### 1. Iniciar sesión de desarrollo:
```powershell
# En VS Code terminal (carpeta del proyecto)
rojo serve
# Debe decir: "Rojo server listening: localhost:34872" (puerto puede variar)
```

### 2. En Roblox Studio:
- Abrir **Baseplate** (File → New → Baseplate)
- Plugin **Rojo** → **Connect** → `localhost:PUERTO`
- Verificar en Explorer:
  ```
  ReplicatedStorage/Shared, Packages
  ServerScriptService/Server
  StarterPlayerScripts/Client
  ```

### 3. Playtest (F5):
- **Output** (Ver → Salida / Ctrl+9) → pestaña **Servidor**
- Deben aparecer:
  ```
  [aplicacion] Remotes created
  [DataSystem] Initialized with ProfileStore
  [ShopSystem] Initialized
  [LeaderstatsSystem] Initialized
  [DailyRewardsSystem] Initialized
  [AdminPanelSystem] Initialized
  [aplicacion] server started
  [DataSystem] Loaded profile for [tu_usuario]
  ```

### 4. Controles en juego:
| Tecla | Acción |
|-------|--------|
| **M** | Abrir/cerrar Tienda |
| **F2** | Abrir/cerrar Admin Panel (solo admin) |

### 5. Comandos Admin (F2 → escribir + Enter):
```
/help                      - Ver todos
/coins amount:5000         - Dar monedas
/setcoins amount:10000     - Setear monedas exactas
/giveitem itemId:vip_tag   - Dar item
/giveallitems              - Dar TODOS los items
/players                   - Listar jugadores + coins
/stats                     - Stats completos
/tp target:Jugador         - Teletransportarse
/kill target:Jugador       - Matar
/heal                      - Curar (a ti)
/speed amount:100          - Cambiar velocidad
/resetdaily                - Resetear racha diaria
/forceclaim                - Forzar daily reward
/shutdown reason:"motivo"  - ⚠️ APAGAR SERVIDOR
```

### 6. Verificar código (antes de commit):
```powershell
stylua src          # Formatea
selene src          # Lint (debe dar 0 errors)
rojo build          # Build test
```

---

## 🔧 CONFIGURACIONES CLAVE

### `src/shared/Config.luau` - Línea 62:
```lua
ADMIN_USER_IDS = { 204161755 },  -- TU USERID (cambiar si otra cuenta)
```

### `default.project.json` - Mapeo Rojo:
```json
{
  "ReplicatedStorage": { "Shared": "src/shared", "Packages": "ServerPackages" },
  "ServerScriptService": { "Server": "src/server" },
  "StarterPlayer": { "StarterPlayerScripts": { "Client": "src/client" } }
}
```

### `wally.toml` - Dependencias:
```toml
[server-dependencies]
ProfileStore = "lm-loleris/profilestore@1.0.3"
```

---

## ⚠️ LIMITACIONES DE CLAUDE (IMPORTANTE)

### **NO PUEDO:**
- Ver imágenes, screenshots, imgur, PNG, JPG, videos
- Hacer playtest real (mover personaje, clickear UI, probar input M/F2)
- Acceder a tu pantalla, escritorio, Roblox Studio visual
- Instalar plugins de Python/OCR/vision
- Leer la ventana "Salida" de Studio por vos

### **SÍ PUEDO:**
- Leer/escribir archivos de texto en el proyecto (.lua, .luau, .txt, .md, .json, .toml)
- Ejecutar comandos bash/PowerShell en la carpeta del proyecto
- Buscar en código (grep, glob)
- Analizar logs/texto que **vos copiás y pegás acá**
- Build via `rojo build`, lint via `selene`, format via `stylua`

### **PARA QUE YO PUEDA AYUDAR:**
1. En Studio → **Salida (Ver → Salida / Ctrl+9)** → pestaña **Servidor**
2. **Ctrl+E** (seleccionar todo) → **Ctrl+C** (copiar)
3. **Venir acá y Ctrl+V** (pegar el texto)
4. Yo leo el error exacto y te doy el fix

---

## 🐛 DEBUG COMÚN

| Problema | Solución |
|----------|----------|
| "Infinite yield on Remotes" | Server no inició → revisar pestaña Servidor en Salida por error rojo |
| "lm-loleris_profilestore not valid member" | Path del package mal → fixear `require()` en DataSystem.luau |
| F2 no abre Admin Panel | UserId no está en `Config.ADMIN_USER_IDS` |
| M no abre tienda | Click en juego primero (capturar input) |
| Datos no persisten | ProfileStore no cargó → revisar `[DataSystem] Initialized with ProfileStore` en Servidor |
| Rojo no sincroniza | Disconnect → Connect en Studio |

---

## 📁 ESTRUCTURA COMPLETA

```
aplicacion/
├── .github/workflows/ci.yml
├── .gitignore
├── aftman.toml
├── default.project.json
├── README.md
├── rokit.toml
├── selene.toml
├── stylua.toml
├── wally.lock
├── wally.toml
├── PROJECT_REFERENCE.md      ← ESTE ARCHIVO
├── ADMIN_COMMANDS.txt        ← En Escritorio también
├── ServerPackages/           ← Wally packages (ProfileStore)
│   └── _Index/lm-loleris_profilestore@1.0.3/profilestore/ProfileStore.luau
└── src/
    ├── shared/
    │   ├── Types.luau
    │   ├── Config.luau
    │   ├── Remotes.luau
    │   └── Util/
    │       ├── ShopLogic.luau
    │       └── ShopLogic.spec.luau
    ├── server/
    │   ├── init.server.luau
    │   └── Systems/
    │       ├── DataSystem.luau
    │       ├── ShopSystem.luau
    │       ├── LeaderstatsSystem.luau
    │       ├── DailyRewardsSystem.luau
    │       └── AdminPanelSystem.luau
    └── client/
        ├── init.client.luau
        └── Controllers/
            ├── ShopUIController.luau
            ├── DailyRewardsController.luau
            └── AdminPanelController.luau
```

---

## 🎯 PRÓXIMOS PASOS SUGERIDOS

1. **Testear persistencia real** → Playtest → comprar items → reclamar daily → Stop → F5 → verificar que todo se guardó
2. **Más items tienda** → Editar `Config.SHOP_ITEMS` (precios, iconos, categorías)
3. **Nuevos sistemas** → Inventario, Quests, Combat, Pets, Leaderboard global
4. **Monetización** → Gamepasses, Developer Products (PolicyService)
5. **UI Polish** → Sonidos, animaciones, tooltips, mobile support
6. **Testing** → TestEZ unit tests, CI/CD GitHub Actions

---

## 📞 CÓMO VOLVER A EMPEZAR EN OTRA SESIÓN

1. Abrir este archivo (`PROJECT_REFERENCE.md`) o el `ADMIN_COMMANDS.txt` en Escritorio
2. Decir: *"Continuamos el proyecto aplicacion, aquí está la referencia"*
3. Yo leo el contexto y sigo desde donde quedó
4. Para debug: **Siempre pasame el texto de la pestaña "Servidor" de Salida**

---

*Generado automáticamente - Mantener actualizado al agregar sistemas*