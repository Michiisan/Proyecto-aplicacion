--[[
	Tipos compartidos (Luau --!strict)
	Definiciones de tipos para type-checking en todo el proyecto
	Compatible con: TreadmillSystem v2, ShopSystem v2, PoliceSystem v2, SectorSystem
]]

--!strict

-- ========== PRODUCTO ==========
export type Product = {
	id: string,
	displayName: string,
	baseValue: number,
	rarity: string,
	weight: number,
	iconAssetId: number,
	description: string,
	-- ShopSystem v2: datos visuales
	shelfModel: string?,
	shelfScale: Vector3?,
	displayOffset: Vector3?,
	restockTime: number?,
}

-- ========== SECTOR ==========
export type SectorConfig = {
	id: number,
	name: string,
	themeColor: Color3,
	requiredSpeed: number,
	kioskName: string,
	kioskModel: string,
	products: { Product },
	policeSpeed: number,
	patrolSpeed: number,
	patrolCount: number,
	zoneLength: number,
	rewardMultiplier: number,
	unlockRequirement: { type: string, value: number }?,
	-- ShopSystem v2: configuración de tienda por sector
	shopConfig: {
		baseNpcSpawnRate: number,
		baseMaxCustomers: number,
		shelfLayout: string,
		decorTheme: string,
		securityLevel: number,
	}?,
}

-- ========== PERFIL JUGADOR ==========
export type PlayerProfile = {
	-- Metadata
	userId: number,
	username: string,
	schemaVersion: number,
	createdAt: number,
	updatedAt: number,

	-- Progresión principal
	speedLevel: number,
	currentSpeed: number,
	speedProgress: number,
	money: number,

	-- Sector actual
	currentSector: number,

	-- Inventario (productos robados)
	inventory: { [string]: number },

	-- Tienda del jugador
	shop: {
		level: number,
		name: string,
		npcSpawnRate: number,
		maxCustomers: number,
		upgradeCost: number,
		ownedProducts: { [string]: boolean },
		dailyEarnings: number,
		lastCollection: number,
		-- ShopSystem v2
		ownedUpgrades: { [string]: boolean },
		equippedShelves: { [string]: string }, -- slotId -> shelfType
		decorTheme: string,
		shelfLayout: string,
		employees: { [string]: EmployeeData },
		lastRestock: number,
	},

	-- Cintas de correr
	treadmills: {
		owned: { [string]: boolean },
		equipped: string,
		bubbleProgress: number, -- Legacy
		activeMultiplier: number,
		-- TreadmillSystem v2
		totalDistance: number,
		totalCalories: number,
		favoriteMode: string,
		dailyStreak: number,
		lastSessionDate: number,
		-- TreadmillSystem v3: upgrades por cinta
		upgradeLevels: { [string]: number }, -- treadmillId -> level (0-20)
	},

	-- Cases
	cases: {
		owned: { [string]: number },
		openedHistory: {
			{
				caseId: string,
				reward: string,
				timestamp: number,
				isEvolved: boolean,
			}
		},
		freeCaseCooldown: number,
	},

	-- Evoluciones (trails, pets)
	evolutions: {
		trails: { [string]: boolean },
		equippedTrail: string?,
		pets: { [string]: boolean },
		equippedPet: string?,
		speedMultiplier: number,
		moneyMultiplier: number,
		luckMultiplier: number,
	},

	-- Estadísticas
	stats: {
		totalRobbed: number,
		totalSold: number,
		totalMoneyEarned: number,
		totalSpeedGained: number,
		casesOpened: number,
		legendaryObtained: number,
		playtime: number,
		lastLogin: number,
		dailyStreak: number,
		-- Treadmill v2
		totalSessions: number,
		perfectRhythms: number,
		maxStreak: number,
		-- Police v2
		timesArrested: number,
		maxWantedLevel: number,
		policeEvaded: number,
	},

	-- Configuración
	settings: {
		musicVolume: number,
		sfxVolume: number,
		showParticles: boolean,
		autoCollect: boolean,
		-- Treadmill v2
		rhythmDifficulty: number, -- 1-3
		autoRhythm: boolean,
	},
}

-- ========== EMPLEADO (ShopSystem v2) ==========
-- Luau no soporta union types con | en type aliases, usamos string con validación en runtime
export type EmployeeData = {
	id: string,
	type: string, -- "Cashier" | "Restocker" | "Security" | "Cleaner" | "Manager"
	name: string,
	level: number,
	experience: number,
	efficiency: number, -- 0.5 - 2.0
	salary: number,
	hiredAt: number,
	assignedStation: string?,
}

-- ========== TREADMILL SYSTEM v3 ==========
export type ExerciseMode = string -- "walk" | "run" | "sprint" | "endurance" | "hiit"

export type RhythmResult = string -- "perfect" | "good" | "miss"

export type ExerciseModeConfig = {
	name: string,
	description: string,
	baseXPPerSec: number,
	speedMultiplier: number,
	rhythmInterval: number,
	perfectWindow: number,
	goodWindow: number,
	missPenalty: number,
	maxDuration: number,
	unlockLevel: number,
	caloriesPerSec: number,
}

-- Minigame números en círculo (nuevo v3)
export type NumberCircleMinigameConfig = {
	enabled: boolean,
	numbersCount: number,
	circleRadius: number,
	numberDisplayTime: number,
	sequenceLength: number,
	roundsPerSession: number,
	restBetweenRounds: number,
	speedGainPerCorrect: number,
	speedGainPerfectBonus: number,
	xpPerCorrect: number,
	xpPerfectBonus: number,
	missPenaltySpeed: number,
	missPenaltyXP: number,
	highlightColor: Color3,
	errorColor: Color3,
	idleColor: Color3,
	activeColor: Color3,
	correctSound: string,
	perfectSound: string,
	wrongSound: string,
	numberAppearSound: string,
}

export type NumberCircleSession = {
	player: Player,
	currentRound: number,
	totalRounds: number,
	currentSequence: { number },
	sequenceIndex: number,
	correctInRound: number,
	perfectRounds: number,
	totalSpeedGained: number,
	totalXPGained: number,
	isActive: boolean,
	waitingForInput: boolean,
	currentNumber: number?,
	numberStartTime: number,
}

export type TreadmillUpgradeConfig = {
	maxLevel: number,
	baseCost: number,
	costMultiplier: number,
	speedPerLevel: number,
	xpMultiplierPerLevel: number,
}

export type TreadmillEntryAnimationConfig = {
	enabled: boolean,
	duration: number,
	animationId: string,
	easingStyle: Enum.EasingStyle,
	easingDirection: Enum.EasingDirection,
	mountOffset: CFrame,
	dismountOffset: CFrame,
}

export type TreadmillSession = {
	player: Player,
	treadmillId: string,
	config: TreadmillConfig,
	slot: number,
	mode: ExerciseMode,
	startTime: number,
	lastInputTime: number,
	rhythmStreak: number,
	perfectStreak: number,
	totalXP: number,
	distance: number,
	calories: number,
	isActive: boolean,
	currentInterval: number,
	intervalType: string, -- "work" | "rest"
	visualEffects: { Instance },
	-- v3: minigame círculo
	numberCircle: NumberCircleSession?,
	-- v3: upgrade level
	upgradeLevel: number,
}

export type TreadmillConfig = {
	id: string,
	name: string,
	theme: string,
	description: string,
	price: number,
	requiredShopLevel: number,
	baseSpeedBonus: number,
	baseXpMultiplier: number,
	beltColor: Color3,
	uiColor: Color3,
	particleEffect: string,
	modelAssetId: number,
}

export type RhythmGlobalConfig = {
	perfectColor: Color3,
	goodColor: Color3,
	missColor: Color3,
	perfectEffect: string,
	goodEffect: string,
	missEffect: string,
	perfectSound: string,
	goodSound: string,
	missSound: string,
	beatSound: string,
	beatIndicatorSize: UDim2,
	streakThresholds: { number },
	streakColors: { Color3 },
}

export type TreadmillAchievement = {
	id: string,
	name: string,
	desc: string,
	reward: { money: number?, xp: number?, treadmill: string? },
}

-- ========== CASE ==========
export type CaseConfig = {
	id: string,
	name: string,
	description: string,
	price: number,
	currency: string,
	lootTable: {
		{
			productId: string,
			weight: number,
			rarity: string,
			isEvolved: boolean,
		}
	},
	pityThreshold: number?,
	pityGuaranteed: string?,
}

-- ========== EVOLUTION ==========
export type TrailConfig = {
	id: string,
	name: string,
	description: string,
	price: number,
	currency: string,
	requiredLevel: number,
	speedMultiplier: number,
	moneyMultiplier: number,
	luckMultiplier: number,
	textureAssetId: number,
	color: Color3,
}

export type PetConfig = {
	id: string,
	name: string,
	description: string,
	price: number,
	currency: string,
	requiredLevel: number,
	speedMultiplier: number,
	moneyMultiplier: number,
	luckMultiplier: number,
	modelAssetId: number,
	animationAssetId: number,
}

-- ========== SET BONUS ==========
export type SetBonus = {
	id: string,
	name: string,
	trailIds: { string },
	petIds: { string },
	bonus: {
		speed: number,
		money: number,
		luck: number,
	},
}

-- ========== SHOP SYSTEM v2 ==========
-- Luau no soporta union types con | en type aliases, usamos string con validación en runtime
export type ShopUpgradeType = string
-- "Shelves" | "Decor" | "Security" | "Employees" | "Marketing"
-- | "Logistics" | "Technology" | "Exterior" | "Lighting" | "Flooring"
-- | "Display" | "Entrance" | "Interior" | "Core"

export type ShopLayoutType = string -- "L-Shape" | "U-Shape" | "Island" | "Wall"

export type DecorTheme = string -- "UrbanDecay" | "Modern" | "Executive" | "HighTech"

export type ShelfType = string
-- "ShelfProduce" | "ShelfAccessories" | "ShelfFootwear" | "ShelfElectronics"
-- | "ShelfLuxury" | "ShelfCash" | "ShelfDocuments" | "ShelfSecure" | "ShelfArtifact"

export type ShelfConfig = {
	name: string,
	modelAssetId: number,
	capacity: number,
	rows: number,
	columns: number,
	spacing: Vector3,
	baseColor: Color3,
	theme: string,
	restockEffect: string,
}

export type ShopLayout = {
	name: string,
	description: string,
	shelves: {
		{
			position: Vector3,
			rotation: CFrame,
			shelfType: ShelfType,
		}
	},
	counterPosition: Vector3,
	customerPaths: { Vector3 },
}

export type DecorThemeConfig = {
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
		[number]: {
			addProps: { string }?,
			floorColor: Color3?,
			wallColor: Color3?,
			floorMaterial: Enum.Material?,
		},
	},
}

export type CustomerState =
	string
	-- "Spawning"
	| "WalkingToShelf"
	| "Browsing"
	| "WalkingToCounter"
	| "Buying"
	| "Leaving"
	| "Fleeing"

export type CustomerType = string
-- "Regular" | "Impatient" | "BargainHunter" | "Collector" | "VIP" | "Thief"

export type CustomerData = {
	id: string,
	model: Model,
	customerType: CustomerType,
	state: CustomerState,
	targetShelf: string?,
	targetProduct: string?,
	patience: number,
	maxPatience: number,
	buyChance: number,
	priceMultiplier: number,
	stealChance: number,
	lootMultiplier: number,
	spawnTime: number,
	path: { Vector3 }?,
	pathIndex: number,
}

export type ShopUpgradeConfig = {
	id: string,
	name: string,
	description: string,
	category: ShopUpgradeType,
	tier: number,
	cost: number,
	requiredShopLevel: number,
	visualEffect: string,
	applyToTheme: { string },
	-- Efectos gameplay
	npcAttractionBonus: number?,
	theftReduction: number?,
	npcSpeedBonus: number?,
	salePriceBonus: number?,
	premiumCustomerChance: number?,
	restockSpeedMultiplier: number?,
	allStatsMultiplier: number?,
}

-- ========== POLICE SYSTEM v2 ==========
export type PoliceType = string
-- "Patrol" | "Chase" | "SWAT" | "K9" | "Helicopter" | "Sniper" | "Drone" | "Commander"

export type PoliceConfig = {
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
}

-- Niveles de búsqueda: 0 = limpio, 1-5 = escalando
export type WantedLevel = number

export type WantedLevelConfig = {
	name: string,
	color: Color3,
	policeTypes: { PoliceType },
	maxPoliceCount: number,
	spawnInterval: number,
	chaseAggression: number,
	escapeDifficulty: number,
	rewardMultiplier: number,
	description: string,
}

export type PoliceBehavior = string
-- "Patrol" | "Investigate" | "Chase" | "Arrest" | "Guard" | "Search" | "CallBackup" | "Retreat"

export type ArrestState = string
-- "None" | "Tasing" | "Tackling" | "Handcuffing" | "Escorting" | "Processing"

export type ArrestMinigameType = string
-- "ButtonMash" | "Timing" | "Directional" | "Memory"

export type PoliceOfficer = {
	id: string,
	model: Model,
	policeType: PoliceType,
	behavior: PoliceBehavior,
	target: Player?,
	patrolPoints: { Vector3 },
	patrolIndex: number,
	health: number,
	maxHealth: number,
	detectionRange: number,
	arrestRange: number,
	speed: number,
	damage: number,
	equipment: { string },
	state: ArrestState,
	arrestProgress: number,
	backupCalled: boolean,
	lastAction: number,
}

export type PoliceSpawnConfig = {
	sectorId: number,
	spawnPoints: { Vector3 },
	patrolRoutes: { { Vector3 } },
	maxOfficers: number,
	spawnInterval: number,
	wantedLevelMultipliers: { [number]: number },
}

-- ========== NOTIFICACIONES ==========
export type NotificationType = string -- "Info" | "Success" | "Warning" | "Error"

-- ========== BURBUJAS (Legacy) ==========
export type BubbleResult = string -- "Perfect" | "Good" | "Miss"

-- ========== ESTADOS JUGADOR ==========
export type PlayerState = string -- "InLobby" | "Training" | "Robbing" | "Escaping" | "InShop" | "OnTreadmill" | "OpeningCase"

return {
	-- Re-exportar tipos para uso directo
}
