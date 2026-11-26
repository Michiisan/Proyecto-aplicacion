# Feature Specification: Simple Shop Shelves

**Feature Branch**: `001-simple-shop-shelves`

**Created**: 2026-11-25

**Status**: Draft

**Input**: User description: "Una sola tienda simple: solo estantes para poner productos. Nada de NPCs, nada de dinero pasivo, nada de mejoras. Solo el edificio por fuera, estantes por dentro, y que el jugador pueda poner/quitar productos de su inventario en los estantes."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Jugador reclama y entra a su tienda (Priority: P1)

El jugador ve tiendas disponibles en el mapa, interactúa con una libre, se convierte en dueño y puede entrar.

**Why this priority**: Es el punto de entrada - sin esto no hay tienda que usar.

**Independent Test**: El jugador puede acercarse a una tienda sin dueño, interactuar (click/proximity), y ver que el cartel cambia a su nombre. Puede entrar al interior.

**Acceptance Scenarios**:

1. **Given** una tienda sin dueño en el mapa, **When** el jugador interactúa con ella, **Then** el cartel muestra su nombre como propietario y la tienda se marca como suya.
2. **Given** el jugador es dueño de una tienda, **When** entra al edificio, **Then** puede acceder al interior sin barreras.
3. **Given** otra tienda ya tiene dueño, **When** el jugador intenta interactuar, **Then** recibe mensaje "Esta tienda ya tiene dueño".

---

### User Story 2 - Jugador pone productos en estantes (Priority: P1)

El jugador abre su inventario, selecciona un producto y lo coloca en un estante vacío de su tienda.

**Why this priority**: Es la funcionalidad central - poner productos en estantes.

**Independent Test**: Con productos en inventario, el jugador puede hacer click en un estante vacío → selecciona producto → aparece visualmente en el estante y se quita del inventario.

**Acceptance Scenarios**:

1. **Given** el jugador tiene productos en su inventario y está dentro de su tienda, **When** hace click en un estante vacío y selecciona un producto, **Then** el producto aparece en el estante (visual 3D + nombre/rareza) y se descuenta del inventario.
2. **Given** un estante ya tiene un producto, **When** el jugador intenta poner otro, **Then** recibe mensaje "Este estante ya está ocupado".
3. **Given** el jugador no tiene el producto en inventario, **When** intenta ponerlo, **Then** recibe mensaje "No tienes este producto".

---

### User Story 3 - Jugador quita productos de estantes (Priority: P1)

El jugador puede retirar un producto de su estante y vuelve a su inventario.

**Why this priority**: Complementa la funcionalidad central - control total sobre qué está en venta.

**Independent Test**: Con un producto en estante, el jugador hace click en él → "Retirar" → producto desaparece del estante y reaparece en inventario.

**Acceptance Scenarios**:

1. **Given** un estante con un producto del jugador, **When** interactúa con él y elige "Retirar", **Then** el producto desaparece del estante visual y reaparece en su inventario.
2. **Given** un estante vacío, **When** el jugador intenta retirar, **Then** no pasa nada / mensaje "Estante vacío".

---

### User Story 4 - Persistencia entre sesiones (Priority: P2)

Los productos en estantes y la propiedad de la tienda se guardan al salir y se restauran al entrar.

**Why this priority**: Sin persistencia, el progreso se pierde cada vez que el jugador se va.

**Independent Test**: Jugador pone productos → sale del juego → entra de nuevo → tienda sigue suya con productos en los mismos estantes.

**Acceptance Scenarios**:

1. **Given** el jugador tiene tienda con productos en estantes, **When** se desconecta y reconecta, **Then** su tienda sigue siendo suya y los productos están en los mismos estantes.
2. **Given** el jugador no ha reclamado tienda, **When** entra al juego, **Then** no tiene tienda asignada.

---

### Edge Cases

- Qué pasa si el jugador intenta reclamar una 2da tienda → mensaje "Ya tienes una tienda"
- Qué pasa si el servidor se cae con productos en estantes → al reiniciar, DataStore restaura el estado
- Qué pasa si dos jugadores intentan la misma tienda al mismo tiempo → el primero gana, el segundo recibe error
- Qué pasa si el jugador destruye el modelo de la tienda en workspace → el sistema debe recrearlo o protegerlo

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El sistema DEBE permitir reclamar una tienda disponible (sin dueño) mediante interacción (ProximityPrompt o click en cartel).
- **FR-002**: El sistema DEBE mostrar visualmente el nombre del dueño en el cartel exterior de la tienda.
- **FR-003**: El sistema DEBE tener estantes (display slots) dentro de la tienda con IDs únicos (1-N).
- **FR-004**: El sistema DEBE permitir colocar un producto del inventario en un estante vacío.
- **FR-005**: El sistema DEBE mostrar el producto visualmente en el estante (modelo 3D simple: cubo con color según rareza + BillboardGui con nombre).
- **FR-006**: El sistema DEBE descontar el producto del inventario del jugador al colocarlo en estante.
- **FR-007**: El sistema DEBE permitir retirar un producto de un estante ocupado.
- **FR-008**: El sistema DEBE devolver el producto al inventario del jugador al retirarlo.
- **FR-009**: El sistema DEBE persistir la propiedad de la tienda y los productos en estantes en DataStore (via DataSystem/ProfileStore).
- **FR-010**: El sistema DEBE restaurar el estado visual de la tienda (dueño + productos en estantes) al unirse el jugador.
- **FR-011**: El sistema DEBE validar que el jugador solo interactúe con SU tienda (no la de otros).
- **FR-012**: El sistema DEBE limpiar el estado visual (cartel "Disponible") cuando el dueño se desconecta, pero MANTENER la persistencia en perfil para reconexión.

### Key Entities

- **Tienda (Shop)**: Edificio en el mapa con ID único (1-6), exterior (cartel), interior (estantes). Atributos: Owner (string), OwnerUserId (number), Level (number), ShopId (number).
- **Estante (DisplaySlot)**: Parte BasePart dentro del interior con atributo DisplaySlotId (number). Atributos: Occupied (bool), ProductId (string).
- **Producto en Exhibición (DisplayedProduct)**: Referencia a producto del config (id, name, rarity, baseValue) colocada en un estante. Visual: Model con Part (color rareza) + BillboardGui + Partículas.
- **Perfil de Tienda del Jugador (PlayerShopState)**: En ProfileStore: shopId, level, productsOnDisplay {slotId: productId}.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Jugador puede reclamar tienda y ver su nombre en cartel en < 2 segundos.
- **SC-002**: Jugador puede poner producto en estante vacío en < 3 clicks (abrir UI → seleccionar → confirmar).
- **SC-003**: Producto aparece visualmente en estante inmediatamente (< 500ms) tras confirmar.
- **SC-004**: Al reconectar, tienda y productos en estantes restaurados en < 3 segundos.
- **SC-005**: 0 errores de sincronización entre workspace y perfil tras 10 ciclos de connect/disconnect.
- **SC-006**: Solo el dueño puede interactuar con sus estantes (validación server-side 100%).

## Assumptions

- Ya existe `DataSystem` con ProfileStore funcionando (GetProfile, AddToInventory, RemoveFromInventory, SetPlayerShopClaimed, GetPlayerShopState, SetPlayerShopProduct, RemovePlayerShopProduct).
- Ya existe `ProductsConfig` con sectores y productos definidos (id, name, displayName, rarity, baseValue).
- Ya existe `Constants.RARITY_COLORS` y `Constants.RARITY_VALUE_MULTIPLIERS`.
- El mapa ya tiene 6 edificios de tienda en `Workspace.Lobby.PlayerShops` con estructura: `TiendaJugador_1_Nombre`, cada uno con `Interior` conteniendo partes con atributo `DisplaySlotId`.
- Se usa `Remotes.luau` (Net framework) para comunicación client-server.
- El jugador accede a su inventario y tienda vía tecla 'B' o botón en HUD (UI existente).
- No hay NPCs compradores, no hay dinero pasivo, no hay sistema de mejoras de tienda en esta versión.
- La tienda es pura exhibición/almacenamiento visual por ahora.