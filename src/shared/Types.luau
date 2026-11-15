--[[
	Tipos compartidos (Luau --!strict)
	Definiciones de tipos para type-checking en todo el proyecto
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
	},

	-- Cintas de correr
	treadmills: {
		owned: { [string]: boolean },
		equipped: string,
		bubbleProgress: number,
		activeMultiplier: number,
	},

	-- Cases
	cases: {
		owned: { [string]: number },
		openedHistory: { {
			caseId: string,
			reward: string,
			timestamp: number,
			isEvolved: boolean,
		} },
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
	},

	-- Configuración
	settings: {
		musicVolume: number,
		sfxVolume: number,
		showParticles: boolean,
		autoCollect: boolean,
	},
}

-- ========== TREADMILL ==========
export type TreadmillConfig = {
	id: string,
	name: string,
	description: string,
	price: number,
	requiredShopLevel: number,
	baseXpMultiplier: number,
	beltColor: Color3,
	bubbleConfig: {
		spawnInterval: number,
		maxActiveBubbles: number,
		bubbleLifetime: number,
		perfectWindow: number,
		missPenalty: number,
		multipliers: { number },
		weights: { number },
		perfectStreakBonus: { [number]: number }?,
	},
}

-- ========== CASE ==========
export type CaseConfig = {
	id: string,
	name: string,
	description: string,
	price: number,
	currency: string,
	lootTable: { {
		productId: string,
		weight: number,
		rarity: string,
		isEvolved: boolean,
	} },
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

-- ========== NOTIFICACIONES ==========
export type NotificationType = "Info" | "Success" | "Warning" | "Error"

-- ========== BURBUJAS ==========
export type BubbleResult = "Perfect" | "Good" | "Miss"

-- ========== ESTADOS JUGADOR ==========
export type PlayerState = "InLobby" | "Training" | "Robbing" | "Escaping" | "InShop" | "OnTreadmill" | "OpeningCase"

return {
	-- Re-exportar tipos para uso directo
}