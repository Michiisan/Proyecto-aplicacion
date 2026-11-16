--[[
	Constantes y Enums compartidos (Luau --!strict)
	Evita magic numbers y strings hardcodeados en todo el código
	Incluye: ShopSystem v2, PoliceSystem v2, TreadmillSystem v2
]]

--!strict

-- ========== RAREZAS ==========
export type Rarity = string -- "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Diamond"

local RARITY_ORDER: { [Rarity]: number } = {
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Diamond = 6,
}

local RARITY_COLORS: { [Rarity]: Color3 } = {
	Common = Color3.fromRGB(180, 180, 180),
	Uncommon = Color3.fromRGB(80, 200, 80),
	Rare = Color3.fromRGB(80, 150, 255),
	Epic = Color3.fromRGB(180, 80, 255),
	Legendary = Color3.fromRGB(255, 200, 40),
	Diamond = Color3.fromRGB(100, 255, 255),
}

local RARITY_CHAT_TAGS: { [Rarity]: string } = {
	Common = "[Común]",
	Uncommon = "[Poco Común]",
	Rare = "[Raro]",
	Epic = "[Épico]",
	Legendary = "[Legendario]",
	Diamond = "[Diamante]",
}

local RARITY_VALUE_MULTIPLIERS: { [Rarity]: number } = {
	Common = 1,
	Uncommon = 1.5,
	Rare = 3,
	Epic = 6,
	Legendary = 15,
	Diamond = 50,
}

local RARITY_PARTICLES: { [Rarity]: boolean } = {
	Common = false,
	Uncommon = true,
	Rare = true,
	Epic = true,
	Legendary = true,
	Diamond = true,
}

-- ========== SECTORES ==========
export type SectorId = number

local SECTOR_NAMES: { [number]: string } = {
	[1] = "BARRIO POBRE",
	[2] = "AVENIDA COMERCIAL",
	[3] = "CENTRO FINANCIERO",
	[4] = "ALTA SEGURIDAD",
}

local SECTOR_THEME_COLORS: { [number]: Color3 } = {
	[1] = Color3.fromRGB(104, 201, 71),
	[2] = Color3.fromRGB(44, 190, 177),
	[3] = Color3.fromRGB(231, 151, 76),
	[4] = Color3.fromRGB(157, 120, 220),
}

-- ========== MONEDAS ==========
export type CurrencyType = string

local CURRENCY_ICONS: { [string]: string } = {
	Money = "rbxassetid://123456789",
	Gems = "rbxassetid://123456790",
	Tokens = "rbxassetid://123456791",
}

-- ========== NOTIFICACIONES ==========
export type NotificationType = string -- "Info" | "Success" | "Warning" | "Error"

local NOTIFICATION_COLORS: { [NotificationType]: Color3 } = {
	Info = Color3.fromRGB(80, 150, 255),
	Success = Color3.fromRGB(80, 200, 80),
	Warning = Color3.fromRGB(255, 200, 40),
	Error = Color3.fromRGB(255, 80, 80),
}

-- ========== MINIGAME BURBUJAS (Legacy) ==========
export type BubbleResult = string -- "Perfect" | "Good" | "Miss"

local BUBBLE_RESULT_MULTIPLIERS: { [BubbleResult]: number } = {
	Perfect = 1.5,
	Good = 1.0,
	Miss = 0.0,
}

-- ========== ESTADOS JUGADOR ==========
export type PlayerState = string -- "InLobby" | "Training" | "Robbing" | "Escaping" | "InShop" | "OnTreadmill" | "OpeningCase"

-- ========== TREADMILL SYSTEM v2 ==========
export type ExerciseMode = string -- "walk" | "run" | "sprint" | "endurance" | "hiit"

export type RhythmResult = string -- "perfect" | "good" | "miss"

local EXERCISE_MODE_NAMES: { [ExerciseMode]: string } = {
	walk = "Caminar",
	run = "Correr",
	sprint = "Sprint",
	endurance = "Resistencia",
	hiit = "HIIT",
}

local RHYTHM_RESULT_COLORS: { [RhythmResult]: Color3 } = {
	perfect = Color3.fromRGB(255, 255, 100),
	good = Color3.fromRGB(100, 255, 150),
	miss = Color3.fromRGB(255, 100, 100),
}

-- ========== SHOP SYSTEM v2 ==========
-- Tipos de upgrade de tienda
export type ShopUpgradeType = string
-- "Shelves" | "Decor" | "Security" | "Employees" | "Marketing"
-- | "Logistics" | "Technology" | "Exterior" | "Lighting" | "Flooring"
-- | "Display" | "Entrance" | "Interior" | "Core"

local SHOP_UPGRADE_CATEGORIES: { [ShopUpgradeType]: string } = {
	Shelves = "Estanterías",
	Decor = "Decoración",
	Security = "Seguridad",
	Employees = "Empleados",
	Marketing = "Marketing",
	Logistics = "Logística",
	Technology = "Tecnología",
	Exterior = "Exterior",
	Lighting = "Iluminación",
	Flooring = "Suelo",
	Display = "Exhibición",
	Entrance = "Entrada",
	Interior = "Interior",
	Core = "Núcleo",
}

local SHOP_UPGRADE_ICONS: { [ShopUpgradeType]: string } = {
	Shelves = "rbxassetid://0",
	Decor = "rbxassetid://0",
	Security = "rbxassetid://0",
	Employees = "rbxassetid://0",
	Marketing = "rbxassetid://0",
	Logistics = "rbxassetid://0",
	Technology = "rbxassetid://0",
	Exterior = "rbxassetid://0",
	Lighting = "rbxassetid://0",
	Flooring = "rbxassetid://0",
	Display = "rbxassetid://0",
	Entrance = "rbxassetid://0",
	Interior = "rbxassetid://0",
	Core = "rbxassetid://0",
}

-- Layouts de tienda
export type ShopLayoutType = string -- "L-Shape" | "U-Shape" | "Island" | "Wall"

-- Temas de decoración
export type DecorTheme = string -- "UrbanDecay" | "Modern" | "Executive" | "HighTech"

-- Tipos de estantería
export type ShelfType = string
-- "ShelfProduce" | "ShelfAccessories" | "ShelfFootwear" | "ShelfElectronics"
-- | "ShelfLuxury" | "ShelfCash" | "ShelfDocuments" | "ShelfSecure" | "ShelfArtifact"

-- Estado de NPC cliente
export type CustomerState = string
-- "Spawning" | "WalkingToShelf" | "Browsing" | "WalkingToCounter"
-- | "Buying" | "Leaving" | "Fleeing"

-- Tipo de cliente
export type CustomerType = string
-- "Regular" | "Impatient" | "BargainHunter" | "Collector" | "VIP" | "Thief"

local CUSTOMER_TYPE_WEIGHTS: { [CustomerType]: number } = {
	Regular = 50,
	Impatient = 15,
	BargainHunter = 15,
	Collector = 10,
	VIP = 5,
	Thief = 5,
}

local CUSTOMER_TYPE_MODIFIERS: {
	[CustomerType]: {
		patienceMult: number,
		buyChanceMult: number,
		priceMult: number,
		stealChance: number,
		lootMultiplier: number,
	},
} =
	{
		Regular = { patienceMult = 1.0, buyChanceMult = 1.0, priceMult = 1.0, stealChance = 0, lootMultiplier = 1.0 },
		Impatient = { patienceMult = 0.5, buyChanceMult = 1.2, priceMult = 1.0, stealChance = 0, lootMultiplier = 1.0 },
		BargainHunter = {
			patienceMult = 1.5,
			buyChanceMult = 0.8,
			priceMult = 0.8,
			stealChance = 0,
			lootMultiplier = 1.0,
		},
		Collector = { patienceMult = 2.0, buyChanceMult = 1.5, priceMult = 1.5, stealChance = 0, lootMultiplier = 1.5 },
		VIP = { patienceMult = 3.0, buyChanceMult = 2.0, priceMult = 2.0, stealChance = 0, lootMultiplier = 3.0 },
		Thief = { patienceMult = 0.3, buyChanceMult = 0.0, priceMult = 0.0, stealChance = 0.3, lootMultiplier = 0.0 },
	}

-- ========== POLICE SYSTEM v2 ==========
-- Tipos de policía
export type PoliceType = string
-- "Patrol" | "Chase" | "SWAT" | "K9" | "Helicopter" | "Sniper" | "Drone" | "Commander"

local POLICE_TYPE_CONFIG: {
	[PoliceType]: {
		name: string,
		model: string,
		speed: number,
		health: number,
		damage: number,
		arrestRange: number,
		detectionRange: number,
		equipment: { string },
		spawnWeight: number,
		requiredWantedLevel: number,
	},
} =
	{
		Patrol = {
			name = "Oficial de Patrulla",
			model = "PolicePatrol",
			speed = 18,
			health = 100,
			damage = 10,
			arrestRange = 8,
			detectionRange = 30,
			equipment = { "Baton", "Radio", "Handcuffs" },
			spawnWeight = 50,
			requiredWantedLevel = 1,
		},
		Chase = {
			name = "Oficial de Persecución",
			model = "PoliceChase",
			speed = 28,
			health = 120,
			damage = 15,
			arrestRange = 10,
			detectionRange = 50,
			equipment = { "Taser", "Radio", "Handcuffs", "SpikeStrip" },
			spawnWeight = 25,
			requiredWantedLevel = 2,
		},
		SWAT = {
			name = "SWAT",
			model = "PoliceSWAT",
			speed = 20,
			health = 250,
			damage = 30,
			arrestRange = 12,
			detectionRange = 40,
			equipment = { "Shield", "AssaultRifle", "Flashbang", "Handcuffs", "Armor" },
			spawnWeight = 15,
			requiredWantedLevel = 3,
		},
		K9 = {
			name = "Unidad K9",
			model = "PoliceK9",
			speed = 32,
			health = 150,
			damage = 25,
			arrestRange = 15,
			detectionRange = 80,
			equipment = { "Dog", "BiteAttack", "Tracking" },
			spawnWeight = 10,
			requiredWantedLevel = 2,
		},
		Helicopter = {
			name = "Helicóptero Policial",
			model = "PoliceHeli",
			speed = 50,
			health = 300,
			damage = 0,
			arrestRange = 0,
			detectionRange = 200,
			equipment = { "Spotlight", "ThermalCamera", "RappelTeam", "Loudspeaker" },
			spawnWeight = 5,
			requiredWantedLevel = 4,
		},
		Sniper = {
			name = "Francotirador",
			model = "PoliceSniper",
			speed = 12,
			health = 80,
			damage = 50,
			arrestRange = 0,
			detectionRange = 150,
			equipment = { "SniperRifle", "ThermalScope", "GhillieSuit" },
			spawnWeight = 5,
			requiredWantedLevel = 4,
		},
		Drone = {
			name = "Dron Policial",
			model = "PoliceDrone",
			speed = 35,
			health = 50,
			damage = 5,
			arrestRange = 5,
			detectionRange = 60,
			equipment = { "Taser", "NetLauncher", "TrackingBeacon", "EMP" },
			spawnWeight = 10,
			requiredWantedLevel = 3,
		},
		Commander = {
			name = "Comandante Policial",
			model = "PoliceCommander",
			speed = 16,
			health = 200,
			damage = 20,
			arrestRange = 10,
			detectionRange = 50,
			equipment = { "TacticalTablet", "CallBackup", "BuffAura", "Handcuffs" },
			spawnWeight = 2,
			requiredWantedLevel = 5,
		},
	}

-- Niveles de búsqueda (0-5 estrellas)
export type WantedLevel = number -- 0-5

local WANTED_LEVEL_CONFIG: {
	[WantedLevel]: {
		name: string,
		color: Color3,
		policeTypes: { PoliceType },
		maxPoliceCount: number,
		spawnInterval: number,
		chaseAggression: number,
		escapeDifficulty: number,
		rewardMultiplier: number,
		description: string,
	},
} =
	{
		[0] = {
			name = "Limpio",
			color = Color3.fromRGB(100, 255, 100),
			policeTypes = {},
			maxPoliceCount = 0,
			spawnInterval = 0,
			chaseAggression = 0,
			escapeDifficulty = 1.0,
			rewardMultiplier = 1.0,
			description = "Sin delitos recientes",
		},
		[1] = {
			name = "Sospechoso",
			color = Color3.fromRGB(255, 255, 100),
			policeTypes = { "Patrol" },
			maxPoliceCount = 2,
			spawnInterval = 30,
			chaseAggression = 0.3,
			escapeDifficulty = 1.1,
			rewardMultiplier = 1.0,
			description = "Robo menor detectado",
		},
		[2] = {
			name = "Buscado",
			color = Color3.fromRGB(255, 200, 50),
			policeTypes = { "Patrol", "Chase", "K9" },
			maxPoliceCount = 4,
			spawnInterval = 20,
			chaseAggression = 0.5,
			escapeDifficulty = 1.3,
			rewardMultiplier = 1.2,
			description = "Robo confirmado, policía alerta",
		},
		[3] = {
			name = "Peligroso",
			color = Color3.fromRGB(255, 150, 0),
			policeTypes = { "Patrol", "Chase", "SWAT", "Drone" },
			maxPoliceCount = 6,
			spawnInterval = 15,
			chaseAggression = 0.7,
			escapeDifficulty = 1.6,
			rewardMultiplier = 1.5,
			description = "Múltiples robos, SWAT desplegado",
		},
		[4] = {
			name = "Muy Peligroso",
			color = Color3.fromRGB(255, 80, 80),
			policeTypes = { "Patrol", "Chase", "SWAT", "K9", "Helicopter", "Sniper" },
			maxPoliceCount = 8,
			spawnInterval = 10,
			chaseAggression = 0.85,
			escapeDifficulty = 2.0,
			rewardMultiplier = 2.0,
			description = "Crimen organizado, apoyo aéreo",
		},
		[5] = {
			name = "Enemigo Público #1",
			color = Color3.fromRGB(200, 0, 100),
			policeTypes = { "Patrol", "Chase", "SWAT", "K9", "Helicopter", "Sniper", "Drone", "Commander" },
			maxPoliceCount = 12,
			spawnInterval = 5,
			chaseAggression = 1.0,
			escapeDifficulty = 3.0,
			rewardMultiplier = 3.0,
			description = "Máxima prioridad, todos los recursos",
		},
	}

-- Comportamiento de IA policial
export type PoliceBehavior = string
-- "Patrol" | "Investigate" | "Chase" | "Arrest" | "Guard" | "Search" | "CallBackup" | "Retreat"

-- Estados de arresto
export type ArrestState = string
-- "None" | "Tasing" | "Tackling" | "Handcuffing" | "Escorting" | "Processing"

-- Minigame de arresto
export type ArrestMinigameType = string
-- "ButtonMash" | "Timing" | "Directional" | "Memory"

-- ========== ANIMACIONES ==========
local ANIMATION_IDS = {
	Walk = "rbxassetid://507777826",
	Run = "rbxassetid://507767714",
	Idle = "rbxassetid://507766666",
	Jump = "rbxassetid://507765000",
	Steal = "rbxassetid://5898459235",
	OpenCase = "rbxassetid://5898459236",
	Celebrate = "rbxassetid://5898459237",
	-- Policía
	PoliceWalk = "rbxassetid://507777826",
	PoliceRun = "rbxassetid://507767714",
	PoliceTaser = "rbxassetid://5898459238",
	PoliceArrest = "rbxassetid://5898459239",
	PoliceShield = "rbxassetid://5898459240",
	-- K9
	DogRun = "rbxassetid://5898459241",
	DogBite = "rbxassetid://5898459242",
	-- Arresto minigame
	ArrestStruggle = "rbxassetid://5898459243",
	ArrestEscape = "rbxassetid://5898459244",
}

-- ========== SONIDOS ==========
local SOUND_IDS = {
	ButtonClick = "rbxassetid://6895079853",
	RobSuccess = "rbxassetid://6895079854",
	RobFail = "rbxassetid://6895079855",
	LevelUp = "rbxassetid://6895079856",
	MoneyCollect = "rbxassetid://6895079857",
	CaseOpen = "rbxassetid://6895079858",
	CaseLegendary = "rbxassetid://6895079859",
	BubblePop = "rbxassetid://6895079860",
	BubblePerfect = "rbxassetid://6895079861",
	Purchase = "rbxassetid://6895079862",
	Error = "rbxassetid://6895079863",
	-- Treadmill v2
	TreadmillBeat = "rbxassetid://6895079864",
	RhythmPerfect = "rbxassetid://6895079861",
	RhythmGood = "rbxassetid://6895079860",
	RhythmMiss = "rbxassetid://6895079863",
	-- Policía
	PoliceSiren = "rbxassetid://6895079865",
	PoliceRadio = "rbxassetid://6895079866",
	PoliceTaserSound = "rbxassetid://6895079867",
	PoliceDogBark = "rbxassetid://6895079868",
	HelicopterBlades = "rbxassetid://6895079869",
	ArrestSuccess = "rbxassetid://6895079870",
	ArrestFail = "rbxassetid://6895079871",
	-- Shop v2
	CustomerEnter = "rbxassetid://6895079872",
	CustomerBuy = "rbxassetid://6895079873",
	CustomerLeave = "rbxassetid://6895079874",
	RestockSound = "rbxassetid://6895079875",
	UpgradePurchase = "rbxassetid://6895079876",
}

-- ========== INPUTS ==========
local INPUT_ACTIONS = {
	Train = "Train",
	Rob = "Rob",
	Interact = "Interact",
	OpenShop = "OpenShop",
	OpenCases = "OpenCases",
	OpenEvolutions = "OpenEvolutions",
	RhythmInput = "RhythmInput",
	ArrestStruggle = "ArrestStruggle",
}

-- ========== VALIDACIÓN (Anti-cheat) ==========
local VALIDATION_LIMITS = {
	MAX_WALK_SPEED = 60,
	MIN_WALK_SPEED = 16,
	MAX_MONEY_PER_TRANSACTION = 100000,
	MAX_PRODUCTS_PER_ROB = 1,
	ROB_COOLDOWN = 1,
	TRAIN_DISTANCE_TOLERANCE = 5,
	CASE_OPEN_RATE_LIMIT = 3,
	SHOP_COLLECT_COOLDOWN = 60,
	-- Treadmill v2
	MAX_RHYTHM_INPUTS_PER_SECOND = 5,
	MAX_SESSION_DURATION = 3600,
	MAX_XP_PER_SESSION = 50000,
	-- Police v2
	MAX_WANTED_LEVEL = 5,
	MAX_POLICE_DISTANCE = 500,
	ARREST_MINIGAME_TIME_LIMIT = 10,
}

-- ========== DATASTORE ==========
local DATASTORE_KEYS = {
	PLAYER_PROFILES = "PlayerProfiles_v2",
	GLOBAL_LEADERBOARDS = "GlobalLeaderboards_v1",
	DAILY_REWARDS = "DailyRewards_v1",
	GAME_CONFIG = "GameConfig_v1",
	SHOP_DATA = "ShopData_v1",
	POLICE_DATA = "PoliceData_v1",
}

-- ========== SCHEMA VERSION ==========
local SCHEMA_VERSION = 2

-- ========== PLACEHOLDER ASSETS ==========
local PLACEHOLDER_ASSETS = {
	DefaultProductIcon = 0,
	DefaultTrailTexture = 0,
	DefaultPetModel = 0,
	DefaultTreadmillModel = 0,
	DefaultCaseModel = 0,
	DefaultShelfModel = 0,
	DefaultCustomerModel = 0,
	DefaultPoliceModel = 0,
	DefaultPoliceVehicle = 0,
}

return {
	-- Rarezas
	RARITY_ORDER = RARITY_ORDER,
	RARITY_COLORS = RARITY_COLORS,
	RARITY_CHAT_TAGS = RARITY_CHAT_TAGS,
	RARITY_VALUE_MULTIPLIERS = RARITY_VALUE_MULTIPLIERS,
	RARITY_PARTICLES = RARITY_PARTICLES,
	-- Sectores
	SECTOR_NAMES = SECTOR_NAMES,
	SECTOR_THEME_COLORS = SECTOR_THEME_COLORS,
	-- Monedas
	CURRENCY_ICONS = CURRENCY_ICONS,
	-- Notificaciones
	NOTIFICATION_COLORS = NOTIFICATION_COLORS,
	-- Burbujas legacy
	BUBBLE_RESULT_MULTIPLIERS = BUBBLE_RESULT_MULTIPLIERS,
	-- Treadmill v2
	EXERCISE_MODE_NAMES = EXERCISE_MODE_NAMES,
	RHYTHM_RESULT_COLORS = RHYTHM_RESULT_COLORS,
	-- Shop v2
	SHOP_UPGRADE_CATEGORIES = SHOP_UPGRADE_CATEGORIES,
	SHOP_UPGRADE_ICONS = SHOP_UPGRADE_ICONS,
	CUSTOMER_TYPE_WEIGHTS = CUSTOMER_TYPE_WEIGHTS,
	CUSTOMER_TYPE_MODIFIERS = CUSTOMER_TYPE_MODIFIERS,
	-- Police v2
	POLICE_TYPE_CONFIG = POLICE_TYPE_CONFIG,
	WANTED_LEVEL_CONFIG = WANTED_LEVEL_CONFIG,
	-- Animaciones
	ANIMATION_IDS = ANIMATION_IDS,
	-- Sonidos
	SOUND_IDS = SOUND_IDS,
	-- Inputs
	INPUT_ACTIONS = INPUT_ACTIONS,
	-- Validación
	VALIDATION_LIMITS = VALIDATION_LIMITS,
	-- DataStore
	DATASTORE_KEYS = DATASTORE_KEYS,
	-- Schema
	SCHEMA_VERSION = SCHEMA_VERSION,
	-- Assets
	PLACEHOLDER_ASSETS = PLACEHOLDER_ASSETS,
}
