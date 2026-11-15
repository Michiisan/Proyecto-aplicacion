-- SectorSystem.luau - Gestión de sectores policiales y kioscos
-- Responsabilidad única: crear sectores, kioscos, productos, billboards

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Utils = require(ReplicatedStorage.Shared.Utils)
local PlayerManager = require(script.Parent.PlayerManager)
local PoliceSystem = require(script.Parent.PoliceSystem)
local LootSystem = require(script.Parent.LootSystem)

local SectorSystem = {}
SectorSystem.__index = SectorSystem

-- Estado interno
local sectors: { SectorSystem.SectorState } = {}

-- ========== TIPOS LOCALES ==========
export type SectorState = {
	config: Config.SectorConfig,
	kioskPosition: Vector3,
	productPart: Part?,
	zoneBand: Part?,
	sectorBarrier: Part?,
	billboard: Part?,
	policeUnits: { PoliceSystem.PoliceUnit },
}

-- ========== INICIALIZACIÓN ==========
function SectorSystem.initialize(): ()
	SectorSystem._createAllSectors()
	print("[SectorSystem] Inicializado con " .. #sectors .. " sectores")
end

function SectorSystem._createAllSectors(): ()
	for zoneIndex, zoneConfig in ipairs(Config.Sectors) do
		local sector = SectorSystem._createSector(zoneConfig, zoneIndex)
		table.insert(sectors, sector)
	end
end

function SectorSystem._createSector(zoneConfig: Config.SectorConfig, zoneIndex: number): SectorState
	-- Añadir índice al config
	zoneConfig.index = zoneIndex

	-- Posición del kiosko
	local kioskX = zoneConfig.side * 42
	local kioskZ = (zoneConfig.startZ + zoneConfig.endZ) / 2
	local halfLength = (zoneConfig.startZ - zoneConfig.endZ) / 2

	-- Banda de zona (suelo coloreado transparente)
	local zoneBand = Utils.createPart({
		Name = "ZonaPolicial",
		Size = Vector3.new(150, 0.2, halfLength * 2 - 4),
		Position = Vector3.new(0, Config.Kiosk.ZONE_BAND_HEIGHT, kioskZ),
		Anchored = true,
		Color = zoneConfig.color,
		Material = Enum.Material.SmoothPlastic,
		Transparency = Config.Kiosk.ZONE_BAND_TRANSPARENCY,
		CanCollide = false,
		Parent = workspace.RetroGrassWorld,
	})

	-- Billboard del sector
	local sectorBillboard = Utils.createInstance("BillboardGui", {
		Name = "SectorBillboard",
		Size = Config.Billboard.SIZE,
		AlwaysOnTop = Config.Billboard.ALWAYS_ON_TOP,
		Parent = workspace.RetroGrassWorld,
	})

	local anchor = Utils.createPart({
		Name = "BillboardAnchor",
		Size = Vector3.new(1, 1, 1),
		Position = Vector3.new(0, 18, kioskZ),
		Anchored = true,
		Transparency = 1,
		CanCollide = false,
		Parent = workspace.RetroGrassWorld,
	})
	sectorBillboard.Adornee = anchor

	Utils.createInstance("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Config.Billboard.LABEL_BG_COLOR,
		BackgroundTransparency = Config.Billboard.LABEL_BG_TRANSPARENCY,
		Text = zoneConfig.name,
		TextColor3 = zoneConfig.color,
		TextScaled = Config.Billboard.LABEL_TEXT_SCALED,
		Font = Config.Billboard.LABEL_FONT,
		Parent = sectorBillboard,
	})

	-- Barrera visual del sector
	local sectorBarrier = Utils.createPart({
		Name = "BarreraSector",
		Size = Config.Kiosk.SECTOR_BARRIER_SIZE,
		Position = Vector3.new(0, Config.Kiosk.SECTOR_BARRIER_HEIGHT, zoneConfig.startZ),
		Anchored = true,
		Color = zoneConfig.color,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false, -- Solo visual
		Parent = workspace.RetroGrassWorld,
	})

	-- Construir kiosko
	SectorSystem._buildKiosk(zoneConfig, kioskX, kioskZ)

	-- Crear producto robable
	local productPart = SectorSystem._createProduct(zoneConfig, kioskX, kioskZ)

	-- Crear patrullas iniciales
	local policeUnits = {}
	for patrolIndex = 1, zoneConfig.patrolCount do
		local patrolX = math.random(Config.Police.PATROL_X_RANGE[1], Config.Police.PATROL_X_RANGE[2])
		local patrolZ = math.random(zoneConfig.endZ + Config.Police.PATROL_Z_MARGIN, zoneConfig.startZ - Config.Police.PATROL_Z_MARGIN)
		local unit = PoliceSystem.createPoliceUnit(
			Vector3.new(patrolX, Config.Police.CHASER_SPAWN_Y, patrolZ),
			"patrol",
			zoneConfig
		)
		table.insert(policeUnits, unit)
		PoliceSystem.startPatrol(unit, zoneConfig)
	end

	return {
		config = zoneConfig,
		kioskPosition = Vector3.new(kioskX, 0, kioskZ),
		productPart = productPart,
		zoneBand = zoneBand,
		sectorBarrier = sectorBarrier,
		billboard = anchor,
		policeUnits = policeUnits,
	}
end

function SectorSystem._buildKiosk(zoneConfig: Config.SectorConfig, kioskX: number, kioskZ: number): ()
	local cfg = Config.Kiosk

	-- Plataforma base
	Utils.createPart({
		Name = "PlataformaKiosco",
		Size = cfg.PLATFORM_SIZE,
		Position = Vector3.new(kioskX, 0.5, kioskZ),
		Anchored = true,
		Color = cfg.PLATFORM_COLOR,
		Material = cfg.PLATFORM_MATERIAL,
		Parent = workspace.RetroGrassWorld,
	})

	-- Pared trasera
	Utils.createPart({
		Name = "ParedTraseraKiosco",
		Size = cfg.BACK_WALL_SIZE,
		Position = Vector3.new(kioskX, 5.5, kioskZ + 7),
		Anchored = true,
		Color = cfg.BACK_WALL_COLOR,
		Material = cfg.BACK_WALL_MATERIAL,
		Parent = workspace.RetroGrassWorld,
	})

	-- Paredes laterales
	for _, sideOffset in ipairs({ -8.5, 8.5 }) do
		Utils.createPart({
			Name = "ParedLateralKiosco",
			Size = cfg.SIDE_WALL_SIZE,
			Position = Vector3.new(kioskX + sideOffset, 5, kioskZ),
			Anchored = true,
			Color = cfg.SIDE_WALL_COLOR,
			Material = cfg.SIDE_WALL_MATERIAL,
			Parent = workspace.RetroGrassWorld,
		})
	end

	-- Techo
	Utils.createPart({
		Name = "TechoKiosco",
		Size = cfg.ROOF_SIZE,
		Position = Vector3.new(kioskX, 10.5, kioskZ),
		Anchored = true,
		Color = zoneConfig.color,
		Material = Enum.Material.SmoothPlastic,
		Parent = workspace.RetroGrassWorld,
	})

	-- Mostrador (lado opuesto al sector)
	local counterX = kioskX - zoneConfig.side * 7
	Utils.createPart({
		Name = "MostradorKiosco",
		Size = cfg.COUNTER_SIZE,
		Position = Vector3.new(counterX, 2, kioskZ - 1),
		Anchored = true,
		Color = cfg.COUNTER_COLOR,
		Material = cfg.COUNTER_MATERIAL,
		Parent = workspace.RetroGrassWorld,
	})

	Utils.createPart({
		Name = "BordeMostrador",
		Size = cfg.COUNTER_EDGE_SIZE,
		Position = Vector3.new(counterX, 3.2, kioskZ - 1),
		Anchored = true,
		Color = zoneConfig.color,
		Material = Enum.Material.SmoothPlastic,
		Parent = workspace.RetroGrassWorld,
	})

	-- Billboard de requisitos
	local reqAnchor = Utils.createPart({
		Name = "ReqBillboardAnchor",
		Size = Vector3.new(1, 1, 1),
		Position = Vector3.new(kioskX, cfg.BILLBOARD_HEIGHT, kioskZ),
		Anchored = true,
		Transparency = 1,
		CanCollide = false,
		Parent = workspace.RetroGrassWorld,
	})

	local reqBillboard = Utils.createInstance("BillboardGui", {
		Size = Config.Billboard.SIZE,
		AlwaysOnTop = Config.Billboard.ALWAYS_ON_TOP,
		Adornee = reqAnchor,
		Parent = reqAnchor,
	})

	Utils.createInstance("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Config.Billboard.LABEL_BG_COLOR,
		BackgroundTransparency = Config.Billboard.LABEL_BG_TRANSPARENCY,
		Text = string.format(cfg.BILLBOARD_TEXT, zoneConfig.requiredSpeed, zoneConfig.reward),
		TextColor3 = zoneConfig.color,
		TextScaled = Config.Billboard.LABEL_TEXT_SCALED,
		Font = Config.Billboard.LABEL_FONT,
		Parent = reqBillboard,
	})
end

function SectorSystem._createProduct(zoneConfig: Config.SectorConfig, kioskX: number, kioskZ: number): Part
	local cfg = Config.Kiosk
	local productX = kioskX - zoneConfig.side * 8.5

	local product = Utils.createPart({
		Name = "ProductoParaRobar",
		Size = cfg.PRODUCT_SIZE,
		Position = Vector3.new(productX, cfg.PRODUCT_HEIGHT, kioskZ + cfg.PRODUCT_DEPTH),
		Anchored = true,
		Color = zoneConfig.color,
		Material = cfg.PRODUCT_MATERIAL,
		CanCollide = false,
		Parent = workspace.RetroGrassWorld,
	})

	-- ProximityPrompt para robar
	local prompt = Utils.createInstance("ProximityPrompt", {
		ActionText = cfg.PROXIMITY_ACTION,
		ObjectText = zoneConfig.name,
		HoldDuration = cfg.PROXIMITY_HOLD,
		MaxActivationDistance = cfg.PROXIMITY_DISTANCE,
		RequiresLineOfSight = false,
		Parent = product,
	})

	prompt.Triggered:Connect(function(player)
		SectorSystem._onProductStolen(player, zoneConfig)
	end)

	return product
end

function SectorSystem._onProductStolen(player: Player, zoneConfig: Config.SectorConfig): ()
	-- Validaciones
	if PlayerManager.isCarryingLoot(player) then return end
	if PlayerManager.getSpeed(player) < zoneConfig.requiredSpeed then return end

	-- Dar botín al jugador
	PlayerManager.pickupLoot(player, zoneConfig.reward, zoneConfig.color)
	LootSystem.createVisual(player, zoneConfig.color)

	-- Iniciar persecución
	PoliceSystem.startChase(player, zoneConfig)

	print(`[SectorSystem] {player.Name} robó en {zoneConfig.name} (${zoneConfig.reward})`)
end

function SectorSystem.getSectorAtPosition(position: Vector3): SectorState?
	for _, sector in ipairs(sectors) do
		local cfg = sector.config
		if position.Z <= cfg.startZ and position.Z >= cfg.endZ then
			return sector
		end
	end
	return nil
end

function SectorSystem.getAllSectors(): { SectorState }
	return sectors
end

function SectorSystem.cleanup(): ()
	for _, sector in ipairs(sectors) do
		Utils.safeDestroy(sector.productPart)
		Utils.safeDestroy(sector.zoneBand)
		Utils.safeDestroy(sector.sectorBarrier)
		Utils.safeDestroy(sector.billboard)

		for _, unit in ipairs(sector.policeUnits) do
			PoliceSystem.destroyUnit(unit)
		end
	end
	sectors = {}
end

return SectorSystem