-- Config.luau - Configuración centralizada del juego
-- Modifica aquí todos los valores de balanceo sin tocar la lógica

local Config = {}

-- ========== CONFIGURACIÓN GENERAL ==========
Config.General = {
	MAX_SPEED = 60,
	TRAINING_SECONDS_PER_LEVEL = 5,
	TRAINING_DISTANCE = 20,
	MAX_PROGRESS = 100,
	START_POSITION = Vector3.new(0, 12, 45),
	GROUND_Y = 0,
}

-- ========== MUNDO Y MAPA ==========
Config.World = {
	BASEPLATE_SIZE = Vector3.new(1536, 2, 1536),
	BASEPLATE_COLOR = Color3.fromRGB(82, 150, 68),
	BASEPLATE_MATERIAL = Enum.Material.Grass,

	LOBBY = {
		FOUNDATION_SIZE = Vector3.new(260, 4, 180),
		FOUNDATION_POS = Vector3.new(0, 2, 0),
		FOUNDATION_COLOR = Color3.fromRGB(55, 67, 78),
		STONE_SIZE = Vector3.new(240, 2, 160),
		STONE_POS = Vector3.new(0, 5, 0),
		STONE_COLOR = Color3.fromRGB(119, 127, 116),
		GRASS_SIZE = Vector3.new(220, 2, 140),
		GRASS_POS = Vector3.new(0, 7, 0),
		GRASS_COLOR = Color3.fromRGB(102, 185, 76),
		SAFE_ZONE_SIZE = Vector3.new(220, 30, 140),
		SAFE_ZONE_POS = Vector3.new(0, 15, 0),
		BILLBOARD_POS = Vector3.new(0, 24, 62),
		BILLBOARD_TEXT = "LOBBY SEGURO  |  ENTRENA Y ENTREGA EL BOTIN",
		BILLBOARD_COLOR = Color3.fromRGB(244, 205, 104),
	},

	RACE_TRACK = {
		START_Z = -102,
		LENGTH = 600,
		WIDTH = 48,
		TRACK_COLOR = Color3.fromRGB(139, 91, 57),
		TRACK_MATERIAL = Enum.Material.Ground,
		BORDER_WIDTH = 2,
		BORDER_HEIGHT = 4,
		BORDER_COLOR = Color3.fromRGB(64, 91, 56),
		BORDER_MATERIAL = Enum.Material.WoodPlanks,
		LANE_MARKER_SIZE = Vector3.new(2, 0.24, 16),
		LANE_MARKER_COLOR = Color3.fromRGB(247, 219, 145),
		LANE_MARKER_SPACING = 40,
		CHECKERED_TILE_SIZE = Vector3.new(4, 0.24, 4),
		CHECKERED_LIGHT = Color3.fromRGB(244, 231, 193),
		CHECKERED_DARK = Color3.fromRGB(47, 54, 53),
		CHECKERED_TILES = 12,
		CHECKERED_TILE_WIDTH = 4,
		ARCH_COLUMN_SIZE = Vector3.new(4, 16, 4),
		ARCH_COLUMN_COLOR = Color3.fromRGB(157, 120, 220),
		ARCH_LINTEL_SIZE = Vector3.new(60, 4, 4),
		ARCH_BANNER_SIZE = Vector3.new(40, 9, 1),
		ARCH_BANNER_COLOR = Color3.fromRGB(47, 54, 53),
		START_TEXT = "INICIO",
		START_COLOR = Color3.fromRGB(44, 190, 177),
		FINISH_TEXT = "META",
		FINISH_COLOR = Color3.fromRGB(244, 205, 104),
	},

	STAIRS = {
		COUNT = 4,
		STEP_SIZE = Vector3.new(48, 2, 8),
		START_Y = 8,
		START_Z = -74,
		STEP_HEIGHT = 2,
		STEP_DEPTH = 8,
		COLOR = Color3.fromRGB(119, 127, 116),
		MATERIAL = Enum.Material.Cobblestone,
	},

	TREES = {
		POSITIONS = {
			Vector2.new(-158, -108), Vector2.new(-158, 0), Vector2.new(-158, 108),
			Vector2.new(158, -108), Vector2.new(158, 0), Vector2.new(158, 108),
			Vector2.new(-60, 112), Vector2.new(60, 112),
		},
		TRUNK_SIZE = Vector3.new(3, 10, 3),
		TRUNK_COLOR = Color3.fromRGB(111, 75, 48),
		TRUNK_MATERIAL = Enum.Material.WoodPlanks,
		LEAVES = {
			{ Size = Vector3.new(14, 8, 14), Offset = Vector3.new(0, 12, 0), Color = Color3.fromRGB(70, 139, 60) },
			{ Size = Vector3.new(10, 7, 10), Offset = Vector3.new(0, 18, 0), Color = Color3.fromRGB(91, 166, 67) },
			{ Size = Vector3.new(6, 6, 6), Offset = Vector3.new(0, 23.5, 0), Color = Color3.fromRGB(112, 188, 75) },
		},
		LEAVES_MATERIAL = Enum.Material.Grass,
	},

	GRASS_TUFTS = {
		Z_POSITIONS = { -135, -225, -315, -405, -495, -585, -675 },
		X_OFFSETS = { -38, 38 },
		HEIGHT = 3,
		WIDTH = 0.5,
		COLORS = {
			Color3.fromRGB(139, 218, 76),
			Color3.fromRGB(104, 201, 71),
		},
		TWEEN_TIME = 1.5,
		TWEEN_EASING = Enum.EasingStyle.Sine,
		ROTATION_X = math.rad(8),
		ROTATION_Z = math.rad(12),
	},
}

-- ========== SISTEMA DE ENTRENAMIENTO ==========
Config.Training = {
	PADS = {
		{ x = -54, z = 38, color = Color3.fromRGB(44, 190, 177), name = "CINTA 1" },
		{ x = 0, z = 38, color = Color3.fromRGB(244, 205, 104), name = "CINTA 2" },
		{ x = 54, z = 38, color = Color3.fromRGB(231, 151, 76), name = "CINTA 3" },
	},
	PAD_BASE_SIZE = Vector3.new(28, 1, 22),
	PAD_BASE_COLOR = Color3.fromRGB(48, 61, 67),
	PAD_BASE_MATERIAL = Enum.Material.Metal,
	STRIP_SIZE = Vector3.new(22, 0.25, 14),
	STRIPE_SIZE = Vector3.new(1, 0.12, 12),
	STRIPE_COLOR = Color3.fromRGB(220, 240, 225),
	STRIPE_COUNT = 5,
	STRIPE_SPACING = 4,
	STRIPE_TWEEN_TIME = 0.8,
	BILLBOARD_TEXT = "CINTA %d  |  5 SEGUNDOS = 1 NIVEL",
	PROXIMITY_ACTION = "Empezar / parar",
	PROXIMITY_OBJECT = "Entrenamiento de velocidad",
	PROXIMITY_HOLD = 0.4,
	PROXIMITY_DISTANCE = 14,
	SPEED_GAIN_PER_LEVEL = 2,
	PROGRESS_RATE = 100 * 0.1, -- por segundo
}

-- ========== SECTORES POLICIALES ==========
Config.Sectors = {
	{
		name = "SECTOR 1 - BARRIO",
		startZ = -102,
		endZ = -252,
		side = -1,
		color = Color3.fromRGB(104, 201, 71),
		requiredSpeed = 16,
		policeSpeed = 20,
		patrolSpeed = 9,
		patrolCount = 2,
		reward = 100,
	},
	{
		name = "SECTOR 2 - AVENIDA",
		startZ = -252,
		endZ = -402,
		side = 1,
		color = Color3.fromRGB(44, 190, 177),
		requiredSpeed = 24,
		policeSpeed = 28,
		patrolSpeed = 11,
		patrolCount = 3,
		reward = 250,
	},
	{
		name = "SECTOR 3 - CENTRO",
		startZ = -402,
		endZ = -552,
		side = -1,
		color = Color3.fromRGB(231, 151, 76),
		requiredSpeed = 32,
		policeSpeed = 36,
		patrolSpeed = 13,
		patrolCount = 4,
		reward = 500,
	},
	{
		name = "SECTOR 4 - ALTA SEGURIDAD",
		startZ = -552,
		endZ = -702,
		side = 1,
		color = Color3.fromRGB(157, 120, 220),
		requiredSpeed = 40,
		policeSpeed = 44,
		patrolSpeed = 15,
		patrolCount = 5,
		reward = 1000,
	},
}

-- ========== KIOSCOS ==========
Config.Kiosk = {
	PLATFORM_SIZE = Vector3.new(22, 1, 18),
	PLATFORM_COLOR = Color3.fromRGB(79, 73, 61),
	PLATFORM_MATERIAL = Enum.Material.WoodPlanks,
	BACK_WALL_SIZE = Vector3.new(18, 9, 1),
	BACK_WALL_COLOR = Color3.fromRGB(111, 78, 51),
	BACK_WALL_MATERIAL = Enum.Material.WoodPlanks,
	SIDE_WALL_SIZE = Vector3.new(1, 8, 14),
	SIDE_WALL_COLOR = Color3.fromRGB(129, 91, 57),
	SIDE_WALL_MATERIAL = Enum.Material.WoodPlanks,
	ROOF_SIZE = Vector3.new(22, 1.5, 18),
	COUNTER_SIZE = Vector3.new(2, 2, 13),
	COUNTER_COLOR = Color3.fromRGB(80, 55, 41),
	COUNTER_MATERIAL = Enum.Material.WoodPlanks,
	COUNTER_EDGE_SIZE = Vector3.new(3, 0.5, 14),
	COUNTER_OFFSET_X = -7, -- relativo al lado del sector
	PRODUCT_SIZE = Vector3.new(2.5, 2.5, 2.5),
	PRODUCT_MATERIAL = Enum.Material.Neon,
	PRODUCT_OFFSET_X = -8.5,
	PRODUCT_HEIGHT = 4.5,
	PRODUCT_DEPTH = -1,
	BILLBOARD_TEXT = "REQUIERE %d VELOCIDAD  |  BOTIN $%d",
	BILLBOARD_HEIGHT = 15,
	PROXIMITY_ACTION = "Robar producto",
	PROXIMITY_HOLD = 1,
	PROXIMITY_DISTANCE = 15,
	ZONE_BAND_SIZE = Vector3.new(150, 0.2, 0), -- Z se calcula dinámicamente
	ZONE_BAND_TRANSPARENCY = 0.82,
	ZONE_BAND_HEIGHT = 0.11,
	SECTOR_BARRIER_SIZE = Vector3.new(54, 1, 2),
	SECTOR_BARRIER_HEIGHT = 0.5,
}

-- ========== POLICÍA ==========
Config.Police = {
	MODEL_NAME = "Policia",
	ROOT_SIZE = Vector3.new(1, 1, 1),
	ROOT_TRANSPARENCY = 1,
	BODY_PARTS = {
		{ name = "Torso", size = Vector3.new(2.4, 3, 1.3), offset = Vector3.new(0, 0.2, 0), color = Color3.fromRGB(35, 67, 113) },
		{ name = "Chaleco", size = Vector3.new(2.45, 1.5, 1.36), offset = Vector3.new(0, 0.7, -0.02), color = Color3.fromRGB(29, 50, 82) },
		{ name = "Cabeza", size = Vector3.new(1.5, 1.5, 1.5), offset = Vector3.new(0, 2.5, 0), color = Color3.fromRGB(224, 183, 145) },
		{ name = "Gorra", size = Vector3.new(1.8, 0.45, 1.8), offset = Vector3.new(0, 3.45, 0), color = Color3.fromRGB(25, 45, 82) },
		{ name = "Visera", size = Vector3.new(1.8, 0.15, 0.8), offset = Vector3.new(0, 3.3, -0.8), color = Color3.fromRGB(25, 45, 82) },
		{ name = "Pierna", size = Vector3.new(0.9, 2, 1), offset = Vector3.new(-0.55, -2.25, 0), color = Color3.fromRGB(29, 40, 57), role = "Leg" },
		{ name = "Pierna", size = Vector3.new(0.9, 2, 1), offset = Vector3.new(0.55, -2.25, 0), color = Color3.fromRGB(29, 40, 57), role = "Leg" },
		{ name = "Brazo", size = Vector3.new(0.8, 2.5, 1), offset = Vector3.new(-1.55, 0.1, 0), color = Color3.fromRGB(35, 67, 113), role = "Arm" },
		{ name = "Brazo", size = Vector3.new(0.8, 2.5, 1), offset = Vector3.new(1.55, 0.1, 0), color = Color3.fromRGB(35, 67, 113), role = "Arm" },
		{ name = "Placa", size = Vector3.new(0.55, 0.7, 0.12), offset = Vector3.new(0.45, 0.65, -0.72), color = Color3.fromRGB(244, 205, 104) },
		{ name = "Cinturon", size = Vector3.new(2.45, 0.3, 1.36), offset = Vector3.new(0, -0.65, -0.02), color = Color3.fromRGB(20, 29, 39) },
	},
	WALK_SPEED_MULTIPLIER = 0.1,
	WALK_SWING_SPEED = 11,
	WALK_SWING_ANGLE = math.rad(28),
	ARRIVAL_THRESHOLD = 1,
	PATROL_X_RANGE = { -68, 68 },
	PATROL_Z_MARGIN = 10,
	PATROL_WAIT_MIN = 0.5,
	PATROL_WAIT_MAX = 1.8,
	CHASER_SPAWN_OFFSET_X = 4,
	CHASER_SPAWN_Y = 3.25,
	CHASER_SPAWN_Z_OFFSET = -18,
	CHASER_Z_SPACING = -3,
	CATCH_DISTANCE = 4,
	CHASE_UPDATE_INTERVAL = 0.1,
}

-- ========== BOTÍN ==========
Config.Loot = {
	VISUAL_SIZE = Vector3.new(1.8, 1.8, 1.8),
	VISUAL_MATERIAL = Enum.Material.Neon,
	VISUAL_OFFSET = CFrame.new(0, 1.5, -1.2),
	ATTRIBUTES = {
		CARRYING = "LlevaBotin",
		VALUE = "ValorBotin",
		POLICE_ACTIVE = "PoliciaActiva",
		TRAINING = "Entrenando",
		PROGRESS = "ProgresoVelocidad",
	},
}

-- ========== JUGADOR ==========
Config.Player = {
	LEADERSTATS = {
		SPEED = { name = "Velocidad", default = 16 },
		LEVEL = { name = "NivelVelocidad", default = 1 },
		MONEY = { name = "Dinero", default = 0 },
	},
	SPAWN_DELAY = 0.15,
	WALK_SPEED_SYNC = true,
}

-- ========== BILLBOARDS ==========
Config.Billboard = {
	SIZE = UDim2.fromOffset(300, 76),
	ALWAYS_ON_TOP = true,
	LABEL_BG_COLOR = Color3.fromRGB(47, 54, 53),
	LABEL_BG_TRANSPARENCY = 0.12,
	LABEL_TEXT_SCALED = true,
	LABEL_FONT = Enum.Font.GothamBold,
}

return Config