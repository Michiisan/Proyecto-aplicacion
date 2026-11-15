-- WorldBuilder.luau - Construcción y gestión del mundo del juego
-- Responsabilidad única: crear y limpiar partes estáticas del mapa

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Utils = require(ReplicatedStorage.Shared.Utils)

local WorldBuilder = {}
WorldBuilder.__index = WorldBuilder

-- Estado interno
local worldFolder: Folder?
local createdParts: { Part } = {}
local activeTweens: { Tween } = {}

-- ========== HELPERS PRIVADOS ==========
local function getWorldFolder(): Folder
	if not worldFolder then
		worldFolder = Workspace:FindFirstChild("RetroGrassWorld")
		if not worldFolder then
			worldFolder = Instance.new("Folder")
			worldFolder.Name = "RetroGrassWorld"
			worldFolder.Parent = Workspace
		end
	end
	return worldFolder
end

local function trackPart(part: Part): Part
	table.insert(createdParts, part)
	return part
end

local function trackTween(tween: Tween): Tween
	table.insert(activeTweens, tween)
	return tween
end

-- ========== API PÚBLICA ==========
function WorldBuilder.build(): ()
	WorldBuilder.cleanup()
	WorldBuilder._buildBaseplate()
	WorldBuilder._buildLobby()
	WorldBuilder._buildRaceTrack()
	WorldBuilder._buildStairs()
	WorldBuilder._buildTrees()
	WorldBuilder._buildGrassTufts()
	print("[WorldBuilder] Mundo construido")
end

function WorldBuilder.cleanup(): ()
	-- Detener tweens activos
	for _, tween in ipairs(activeTweens) do
		if tween.PlaybackState == Enum.PlaybackState.Playing then
			tween:Cancel()
		end
	end
	activeTweens = {}

	-- Destruir partes creadas
	for _, part in ipairs(createdParts) do
		Utils.safeDestroy(part)
	end
	createdParts = {}

	-- Limpiar carpeta del mundo
	if worldFolder then
		worldFolder:ClearAllChildren()
	end

	print("[WorldBuilder] Mundo limpiado")
end

function WorldBuilder.createPart(
	name: string,
	size: Vector3,
	position: Vector3,
	color: Color3,
	material: Enum.Material,
	parent: Instance?
): Part
	local part = Utils.createPart({
		Name = name,
		Size = size,
		Position = position,
		Anchored = true,
		Color = color,
		Material = material,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
		Parent = parent or getWorldFolder(),
	})
	return trackPart(part)
end

function WorldBuilder.createBillboard(
	text: string,
	position: Vector3,
	color: Color3
): Part
	local anchor = WorldBuilder.createPart(
		"BillboardAnchor",
		Vector3.new(1, 1, 1),
		position,
		color,
		Enum.Material.SmoothPlastic
	)
	anchor.Transparency = 1
	anchor.CanCollide = false

	local billboard = Utils.createInstance("BillboardGui", {
		Size = Config.Billboard.SIZE,
		AlwaysOnTop = Config.Billboard.ALWAYS_ON_TOP,
		Adornee = anchor,
		Parent = anchor,
	})

	local label = Utils.createInstance("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Config.Billboard.LABEL_BG_COLOR,
		BackgroundTransparency = Config.Billboard.LABEL_BG_TRANSPARENCY,
		Text = text,
		TextColor3 = color,
		TextScaled = Config.Billboard.LABEL_TEXT_SCALED,
		Font = Config.Billboard.LABEL_FONT,
		Parent = billboard,
	})

	return trackPart(anchor)
end

-- ========== CONSTRUCCIÓN DE ZONAS ==========
function WorldBuilder._buildBaseplate(): ()
	local cfg = Config.World
	local baseplate = Workspace:FindFirstChild("Baseplate")

	if not baseplate or not baseplate:IsA("BasePart") then
		baseplate = WorldBuilder.createPart(
			"Baseplate",
			cfg.BASEPLATE_SIZE,
			Vector3.new(0, cfg.GROUND_Y - 1, 0),
			cfg.BASEPLATE_COLOR,
			cfg.BASEPLATE_MATERIAL
		)
	else
		baseplate.Size = cfg.BASEPLATE_SIZE
		baseplate.Position = Vector3.new(0, cfg.GROUND_Y - 1, 0)
		baseplate.Anchored = true
		baseplate.Material = cfg.BASEPLATE_MATERIAL
		baseplate.Color = cfg.BASEPLATE_COLOR
		trackPart(baseplate)
	end

	-- Limpiar SpawnLocations
	for _, object in ipairs(Workspace:GetDescendants()) do
		if object:IsA("SpawnLocation") then
			object:Destroy()
		end
	end
end

function WorldBuilder._buildLobby(): ()
	local cfg = Config.World.LOBBY

	WorldBuilder.createPart(
		"CimientoLobby",
		cfg.FOUNDATION_SIZE,
		cfg.FOUNDATION_POS,
		cfg.FOUNDATION_COLOR,
		Enum.Material.Slate
	)

	WorldBuilder.createPart(
		"PisoPiedraLobby",
		cfg.STONE_SIZE,
		cfg.STONE_POS,
		cfg.STONE_COLOR,
		Enum.Material.Cobblestone
	)

	WorldBuilder.createPart(
		"PastoLobby",
		cfg.GRASS_SIZE,
		cfg.GRASS_POS,
		cfg.GRASS_COLOR,
		Enum.Material.Grass
	)

	WorldBuilder.createBillboard(
		cfg.BILLBOARD_TEXT,
		cfg.BILLBOARD_POS,
		cfg.BILLBOARD_COLOR
	)

	-- Zona segura (invisible, solo para detección)
	local safeZone = WorldBuilder.createPart(
		"ZonaSegura",
		cfg.SAFE_ZONE_SIZE,
		cfg.SAFE_ZONE_POS,
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic
	)
	safeZone.Transparency = 1
	safeZone.CanCollide = false
	safeZone.CanTouch = true
end

function WorldBuilder._buildRaceTrack(): ()
	local cfg = Config.World.RACE_TRACK
	local trackCenterZ = (cfg.START_Z + (cfg.START_Z - cfg.LENGTH)) / 2

	-- Pista principal
	WorldBuilder.createPart(
		"PistaCarrera",
		Vector3.new(cfg.WIDTH, 1, cfg.LENGTH),
		Vector3.new(0, 0.5, trackCenterZ),
		cfg.TRACK_COLOR,
		cfg.TRACK_MATERIAL
	)

	-- Bordes
	for _, side in ipairs({ -1, 1 }) do
		WorldBuilder.createPart(
			"BordePista",
			Vector3.new(cfg.BORDER_WIDTH, cfg.BORDER_HEIGHT, cfg.LENGTH),
			Vector3.new(side * 25, 2, trackCenterZ),
			cfg.BORDER_COLOR,
			cfg.BORDER_MATERIAL
		)
	end

	-- Líneas de meta cuadriculadas
	local function makeCheckeredLine(zPosition: number)
		for tileIndex = 1, cfg.CHECKERED_TILES do
			local xPosition = (tileIndex - (cfg.CHECKERED_TILES / 2 + 0.5)) * cfg.CHECKERED_TILE_WIDTH
			local tileColor = (tileIndex % 2 == 0) and cfg.CHECKERED_LIGHT or cfg.CHECKERED_DARK

			WorldBuilder.createPart(
				"BandaCuadriculada",
				cfg.CHECKERED_TILE_SIZE,
				Vector3.new(xPosition, 1.12, zPosition),
				tileColor,
				Enum.Material.SmoothPlastic
			)
		end
	end

	makeCheckeredLine(cfg.START_Z)
	makeCheckeredLine(cfg.START_Z - cfg.LENGTH)

	-- Arcos de inicio/meta
	local function makeRaceArch(zPosition: number, text: string, color: Color3)
		for _, side in ipairs({ -1, 1 }) do
			WorldBuilder.createPart(
				"ColumnaArco",
				cfg.ARCH_COLUMN_SIZE,
				Vector3.new(side * 28, 8, zPosition),
				color,
				Enum.Material.Slate
			)
		end

		WorldBuilder.createPart(
			"DintelArco",
			cfg.ARCH_LINTEL_SIZE,
			Vector3.new(0, 16, zPosition),
			color,
			Enum.Material.SmoothPlastic
		)

		local banner = WorldBuilder.createPart(
			"CartelArco",
			cfg.ARCH_BANNER_SIZE,
			Vector3.new(0, 16, zPosition + 2.6),
			cfg.ARCH_BANNER_COLOR,
			Enum.Material.SmoothPlastic
		)

		local gui = Utils.createInstance("SurfaceGui", {
			Face = Enum.NormalId.Back,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = 20,
			Parent = banner,
		})

		Utils.createInstance("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = color,
			TextScaled = true,
			Font = Enum.Font.GothamBold,
			Parent = gui,
		})
	end

	makeRaceArch(cfg.START_Z, cfg.START_TEXT, cfg.START_COLOR)
	makeRaceArch(cfg.START_Z - cfg.LENGTH, cfg.FINISH_TEXT, cfg.FINISH_COLOR)

	-- Marcas de carril
	for distance = cfg.LANE_MARKER_SPACING, cfg.LENGTH - cfg.LANE_MARKER_SPACING, cfg.LANE_MARKER_SPACING do
		WorldBuilder.createPart(
			"MarcaCarril",
			cfg.LANE_MARKER_SIZE,
			Vector3.new(0, 1.12, cfg.START_Z - distance),
			cfg.LANE_MARKER_COLOR,
			Enum.Material.SmoothPlastic
		)
	end
end

function WorldBuilder._buildStairs(): ()
	local cfg = Config.World.STAIRS

	for step = 1, cfg.COUNT do
		local topY = cfg.START_Y - (step - 1) * cfg.STEP_HEIGHT
		local stepZ = cfg.START_Z - (step - 1) * cfg.STEP_DEPTH

		WorldBuilder.createPart(
			"EscalonPista",
			cfg.STEP_SIZE,
			Vector3.new(0, topY - 1, stepZ),
			cfg.COLOR,
			cfg.MATERIAL
		)
	end
end

function WorldBuilder._buildTrees(): ()
	local cfg = Config.World.TREES

	for _, position in ipairs(cfg.POSITIONS) do
		local x, z = position.X, position.Y

		-- Tronco
		WorldBuilder.createPart(
			"Tronco",
			cfg.TRUNK_SIZE,
			Vector3.new(x, cfg.TRUNK_SIZE.Y / 2, z),
			cfg.TRUNK_COLOR,
			cfg.TRUNK_MATERIAL
		)

		-- Copas
		for _, leaf in ipairs(cfg.LEAVES) do
			WorldBuilder.createPart(
				"CopaArbol",
				leaf.Size,
				Vector3.new(x, leaf.Offset.Y, z),
				leaf.Color,
				cfg.LEAVES_MATERIAL
			)
		end
	end
end

function WorldBuilder._buildGrassTufts(): ()
	local cfg = Config.World.GRASS_TUFTS

	for index, z in ipairs(cfg.Z_POSITIONS) do
		for _, x in ipairs(cfg.X_OFFSETS) do
			local bladeColor = cfg.COLORS[(index % 2) + 1]

			local blade = WorldBuilder.createPart(
				"MechonPasto",
				Vector3.new(cfg.WIDTH, cfg.HEIGHT, cfg.WIDTH),
				Vector3.new(x, cfg.HEIGHT / 2, z),
				bladeColor,
				Enum.Material.Grass
			)

			-- Animación de balanceo
			local startCFrame = blade.CFrame
			local tweenInfo = TweenInfo.new(
				cfg.TWEEN_TIME,
				cfg.TWEEN_EASING,
				Enum.EasingDirection.InOut,
				-1,
				true
			)
			local tween = TweenService:Create(
				blade,
				tweenInfo,
				{ CFrame = startCFrame * CFrame.Angles(cfg.ROTATION_X, 0, cfg.ROTATION_Z) }
			)
			trackTween(tween)
			tween:Play()
		end
	end
end

return WorldBuilder