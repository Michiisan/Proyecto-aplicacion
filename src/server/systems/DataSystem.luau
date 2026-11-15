--[[
	DataSystem - Gestión de perfiles de jugador con ProfileService
	Fuente de verdad única para todos los datos persistentes
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local GameConfig = require(script.Parent.Parent.config.GameConfig)
local ProductsConfig = require(script.Parent.Parent.Parent.Shared.ProductsConfig)
local TreadmillConfig = require(script.Parent.Parent.Parent.Shared.TreadmillConfig)
local CaseConfig = require(script.Parent.Parent.Parent.Shared.CaseConfig)
local EvolutionConfig = require(script.Parent.Parent.Parent.Shared.EvolutionConfig)

-- ProfileService local (evita dependencia externa)
local ProfileService = require(script.Parent.Parent.modules.ProfileService)

-- ========== CONFIGURACIÓN DE DATASTORE ==========
local PROFILE_TEMPLATE: Types.PlayerProfile = {
	userId = 0,
	username = "",

	-- Progresión principal
	speedLevel = 1,
	currentSpeed = GameConfig.BASE_SPEED,
	speedProgress = 0,
	money = 100000, -- ⚡ MODO TEST: Dinero inicial para comprar/probar todo

	-- Sector actual
	currentSector = 1,

	-- Inventario de productos robados
	inventory = {},

	-- Tienda del jugador
	shop = {
		level = 50, -- ⚡ MODO TEST: Tienda max level
		name = "Mi Tienda [TEST]",
		npcSpawnRate = GameConfig.SHOP_BASE_NPC_SPAWN_RATE * 10,
		maxCustomers = GameConfig.SHOP_BASE_MAX_CUSTOMERS + 20,
		upgradeCost = 0,
		ownedProducts = {},
		dailyEarnings = 0,
		lastCollection = 0,
	},

	-- Cintas de correr
	treadmills = {
		owned = {
			["treadmill_basic"] = true,
			["treadmill_runner"] = true,
			["treadmill_neon"] = true,
			["treadmill_nature"] = true,
			["treadmill_space"] = true,
			["treadmill_luxury"] = true,
			["treadmill_void"] = true,
			["treadmill_omega"] = true,
		}, -- ⚡ MODO TEST: Todas las cintas desbloqueadas
		equipped = "treadmill_basic",
		bubbleProgress = 0,
		activeMultiplier = 1.0,
	},

	-- Cases
	cases = {
		owned = {
			["FreeCase"] = 999, -- ⚡ MODO TEST: Cajas gratis infinitas
			["CommonCase"] = 999,
			["RareCase"] = 999,
			["EpicCase"] = 999,
			["LegendaryCase"] = 999,
			["DiamondCase"] = 999,
		},
		openedHistory = {},
		freeCaseCooldown = 0,
	},

	-- Evoluciones
	evolutions = {
		trails = {},
		equippedTrail = nil,
		pets = {},
		equippedPet = nil,
		speedMultiplier = 1.0,
		moneyMultiplier = 1.0,
		luckMultiplier = 1.0,
	},

	-- Estadísticas
	stats = {
		totalRobbed = 0,
		totalSold = 0,
		totalMoneyEarned = 0,
		totalSpeedGained = 0,
		casesOpened = 0,
		legendaryObtained = 0,
		playtime = 0,
		lastLogin = os.time(),
		dailyStreak = 0,
	},

	-- Configuración
	settings = {
		musicVolume = 0.5,
		sfxVolume = 0.5,
		showParticles = true,
		autoCollect = false,
	},

	-- Metadata
	schemaVersion = Constants.SCHEMA_VERSION,
	createdAt = os.time(),
	updatedAt = os.time(),
}

local PROFILE_STORE = ProfileService.GetProfileStore(
	Constants.DATASTORE_KEYS.PLAYER_PROFILES,
	PROFILE_TEMPLATE
)

-- ========== MÓDULO DATA SYSTEM ==========
local DataSystem = {}

-- Perfiles cargados: userId -> Profile
local loadedProfiles: { [number]: ProfileService.Profile } = {}

-- Cache de perfiles para acceso rápido: userId -> PlayerProfile (data)
local profileCache: { [number]: Types.PlayerProfile } = {}

-- RemoteEvents
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local profileUpdatedEvent = remotes:WaitForChild("ProfileUpdated") :: RemoteEvent
local notifyEvent = remotes:WaitForChild("Notify") :: RemoteEvent

-- ========== FUNCIONES AUXILIARES ==========

-- Notificar al cliente
local function notify(player: Player, message: string, ntype: Types.NotificationType?)
	notifyEvent:FireClient(player, message, ntype or "Info")
end

-- Recalcular multiplicadores totales de evoluciones equipadas
local function recalculateEvolutionMultipliers(profile: Types.PlayerProfile)
	local trails = EvolutionConfig.trails
	local pets = EvolutionConfig.pets

	local speedMult = 1.0
	local moneyMult = 1.0
	local luckMult = 1.0

	-- Trail equipado
	if profile.evolutions.equippedTrail and profile.evolutions.trails[profile.evolutions.equippedTrail] then
		local trailConfig = nil
		for _, t in ipairs(trails) do
			if t.id == profile.evolutions.equippedTrail then
				trailConfig = t
				break
			end
		end
		if trailConfig then
			speedMult *= trailConfig.speedMultiplier
			moneyMult *= trailConfig.moneyMultiplier
			luckMult *= trailConfig.luckMultiplier
		end
	end

	-- Pet equipado
	if profile.evolutions.equippedPet and profile.evolutions.pets[profile.evolutions.equippedPet] then
		local petConfig = nil
		for _, p in ipairs(pets) do
			if p.id == profile.evolutions.equippedPet then
				petConfig = p
				break
			end
		end
		if petConfig then
			speedMult *= petConfig.speedMultiplier
			moneyMult *= petConfig.moneyMultiplier
			luckMult *= petConfig.luckMultiplier
		end
	end

	-- Set bonuses
	for _, set in ipairs(EvolutionConfig.setBonuses) do
		local hasTrail = false
		local hasPet = false

		for _, trailId in ipairs(set.trailIds) do
			if profile.evolutions.equippedTrail == trailId and profile.evolutions.trails[trailId] then
				hasTrail = true
				break
			end
		end

		for _, petId in ipairs(set.petIds) do
			if profile.evolutions.equippedPet == petId and profile.evolutions.pets[petId] then
				hasPet = true
				break
			end
		end

		if hasTrail and hasPet then
			speedMult *= set.bonus.speed
			moneyMult *= set.bonus.money
			luckMult *= set.bonus.luck
		end
	end

	profile.evolutions.speedMultiplier = speedMult
	profile.evolutions.moneyMultiplier = moneyMult
	profile.evolutions.luckMultiplier = luckMult

	-- Actualizar WalkSpeed actual si tiene personaje
	local player = Players:GetPlayerByUserId(profile.userId)
	if player and player.Character then
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = math.floor(profile.currentSpeed * speedMult)
		end
	end
end

-- Aplicar migraciones de schema si es necesario
local function migrateProfile(profileData: Types.PlayerProfile)
	local version = profileData.schemaVersion or 1

	if version < 2 then
		-- Migración v1 -> v2: agregar nuevos campos
		profileData.treadmills = profileData.treadmills or {
			owned = { ["treadmill_basic"] = true },
			equipped = "treadmill_basic",
			bubbleProgress = 0,
			activeMultiplier = 1.0,
		}
		profileData.cases = profileData.cases or {
			owned = { ["FreeCase"] = 1 },
			openedHistory = {},
			freeCaseCooldown = 0,
		}
		profileData.evolutions = profileData.evolutions or {
			trails = {},
			equippedTrail = nil,
			pets = {},
			equippedPet = nil,
			speedMultiplier = 1.0,
			moneyMultiplier = 1.0,
			luckMultiplier = 1.0,
		}
		profileData.shop = profileData.shop or {
			level = 1,
			name = "Mi Tienda",
			npcSpawnRate = GameConfig.SHOP_BASE_NPC_SPAWN_RATE,
			maxCustomers = GameConfig.SHOP_BASE_MAX_CUSTOMERS,
			upgradeCost = 1000,
			ownedProducts = {},
			dailyEarnings = 0,
			lastCollection = 0,
		}
		profileData.inventory = profileData.inventory or {}
		profileData.stats = profileData.stats or {
			totalRobbed = 0,
			totalSold = 0,
			totalMoneyEarned = 0,
			totalSpeedGained = 0,
			casesOpened = 0,
			legendaryObtained = 0,
			playtime = 0,
			lastLogin = os.time(),
			dailyStreak = 0,
		}
		profileData.settings = profileData.settings or {
			musicVolume = 0.5,
			sfxVolume = 0.5,
			showParticles = true,
			autoCollect = false,
		}
		profileData.currentSector = profileData.currentSector or 1
	end

	profileData.schemaVersion = Constants.SCHEMA_VERSION
	profileData.updatedAt = os.time()
end

-- ========== API PÚBLICA ==========

-- Obtener perfil (con cache)
function DataSystem.GetProfile(player: Player): Types.PlayerProfile?
	local cached = profileCache[player.UserId]
	if cached then
		return cached
	end

	local profile = loadedProfiles[player.UserId]
	if profile then
		profileCache[player.UserId] = profile.Data
		return profile.Data
	end

	return nil
end

-- Obtener perfil síncrono (espera a que cargue)
function DataSystem.WaitForProfile(player: Player, timeout: number?): Types.PlayerProfile
	local startTime = os.clock()
	local maxWait = timeout or 10

	while os.clock() - startTime < maxWait do
		local profile = DataSystem.GetProfile(player)
		if profile then
			return profile
		end
		task.wait(0.1)
	end

	error("Timeout waiting for profile: " .. player.Name)
end

-- Actualizar campo específico y replicar al cliente
function DataSystem.SetValue(player: Player, path: string, value: any): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then return false end

	-- Navegar por path (ej: "shop.level")
	local keys = string.split(path, ".")
	local current = profile.Data

	for i = 1, #keys - 1 do
		current = current[keys[i]]
		if not current then return false end
	end

	current[keys[#keys]] = value
	profile.Data.updatedAt = os.time()

	-- Recalcular multiplicadores si cambian evoluciones
	if string.find(path, "evolutions.") then
		recalculateEvolutionMultipliers(profile.Data)
	end

	-- Replicar al cliente
	profileUpdatedEvent:FireClient(player, profile.Data)
	return true
end

-- Incrementar valor numérico
function DataSystem.IncrementValue(player: Player, path: string, amount: number): number?
	local profile = loadedProfiles[player.UserId]
	if not profile then return nil end

	local keys = string.split(path, ".")
	local current = profile.Data

	for i = 1, #keys - 1 do
		current = current[keys[i]]
		if not current then return nil end
	end

	local key = keys[#keys]
	current[key] = (current[key] or 0) + amount
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	return current[key]
end

-- Añadir item a inventario
function DataSystem.AddToInventory(player: Player, productId: string, amount: number?): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then return false end

	amount = amount or 1
	profile.Data.inventory[productId] = (profile.Data.inventory[productId] or 0) + amount
	profile.Data.stats.totalRobbed += amount
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	return true
end

-- Quitar item de inventario
function DataSystem.RemoveFromInventory(player: Player, productId: string, amount: number?): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then return false end

	amount = amount or 1
	local current = profile.Data.inventory[productId] or 0

	if current < amount then
		return false
	end

	profile.Data.inventory[productId] = current - amount
	if profile.Data.inventory[productId] <= 0 then
		profile.Data.inventory[productId] = nil
	end

	profile.Data.updatedAt = os.time()
	profileUpdatedEvent:FireClient(player, profile.Data)
	return true
end

-- Añadir dinero (con validación anti-cheat)
function DataSystem.AddMoney(player: Player, amount: number, source: string?): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then return false end

	-- Validación básica anti-cheat
	if amount > GameConfig.MAX_MONEY_PER_SECOND then
		warn(`[DataSystem] {player.Name} intentó ganar {amount} dinero de golpe (fuente: {source})`)
		return false
	end

	profile.Data.money += amount
	profile.Data.stats.totalMoneyEarned += amount
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	return true
end

-- Gastar dinero
function DataSystem.SpendMoney(player: Player, amount: number): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then return false end

	if profile.Data.money < amount then
		return false
	end

	profile.Data.money -= amount
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	return true
end

-- Añadir XP de velocidad (progreso de nivel)
function DataSystem.AddSpeedXP(player: Player, amount: number): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then return false end

	-- Aplicar multiplicadores de evoluciones y cinta
	local mult = profile.Data.evolutions.speedMultiplier
	local treadmill = profile.Data.treadmills.equipped
	if treadmill then
		for _, t in ipairs(TreadmillConfig.treadmills) do
			if t.id == treadmill then
				mult *= t.baseXpMultiplier
				break
			end
		end
	end

	local finalAmount = math.floor(amount * mult)

	profile.Data.speedProgress += finalAmount
	profile.Data.stats.totalSpeedGained += finalAmount

	-- Verificar subida de nivel
	while profile.Data.speedProgress >= GameConfig.MAX_PROGRESS and profile.Data.currentSpeed < GameConfig.MAX_SPEED do
		profile.Data.speedProgress -= GameConfig.MAX_PROGRESS
		profile.Data.speedLevel += 1
		profile.Data.currentSpeed = math.min(GameConfig.MAX_SPEED, profile.Data.currentSpeed + GameConfig.SPEED_PER_LEVEL)

		-- Actualizar WalkSpeed del personaje
		local char = player.Character
		if char then
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.WalkSpeed = math.floor(profile.Data.currentSpeed * profile.Data.evolutions.speedMultiplier)
			end
		end

		notify(player, `¡Subiste al Nivel de Velocidad {profile.Data.speedLevel}! Velocidad: {profile.Data.currentSpeed}`, "Success")
	end

	profile.Data.updatedAt = os.time()
	profileUpdatedEvent:FireClient(player, profile.Data)
	return true
end

-- Desbloquear sector
function DataSystem.UnlockSector(player: Player, sectorId: number): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then return false end

	if sectorId > profile.Data.currentSector and sectorId <= 4 then
		profile.Data.currentSector = sectorId
		profile.Data.updatedAt = os.time()
		profileUpdatedEvent:FireClient(player, profile.Data)
		notify(player, `¡Nuevo sector desbloqueado: {ProductsConfig.sectors[sectorId].name}!`, "Success")
		return true
	end

	return false
end

-- Comprar cinta de correr
function DataSystem.BuyTreadmill(player: Player, treadmillId: string): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	-- Buscar config
	local config = nil
	for _, t in ipairs(TreadmillConfig.treadmills) do
		if t.id == treadmillId then
			config = t
			break
		end
	end

	if not config then
		return { success = false, error = "Cinta no encontrada" }
	end

	if profile.Data.treadmills.owned[treadmillId] then
		return { success = false, error = "Ya posees esta cinta" }
	end

	if profile.Data.shop.level < config.requiredShopLevel then
		return { success = false, error = `Requiere tienda nivel {config.requiredShopLevel}` }
	end

	if profile.Data.money < config.price then
		return { success = false, error = "Dinero insuficiente" }
	end

	-- Comprar
	profile.Data.money -= config.price
	profile.Data.treadmills.owned[treadmillId] = true
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	notify(player, `¡Compraste {config.name}!`, "Success")

	return { success = true }
end

-- Equipar cinta
function DataSystem.EquipTreadmill(player: Player, treadmillId: string): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	if not profile.Data.treadmills.owned[treadmillId] then
		return { success = false, error = "No posees esta cinta" }
	end

	profile.Data.treadmills.equipped = treadmillId
	profile.Data.treadmills.bubbleProgress = 0
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	notify(player, `Equipaste {treadmillId}`, "Info")

	return { success = true }
end

-- Abrir case
function DataSystem.OpenCase(player: Player, caseId: string): { success: boolean, reward: string?, isEvolved: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	-- Buscar case config
	local caseConfig = nil
	for _, c in ipairs(CaseConfig.cases) do
		if c.id == caseId then
			caseConfig = c
			break
		end
	end

	if not caseConfig then
		return { success = false, error = "Case no encontrada" }
	end

	-- Verificar cooldown (solo para FreeCase)
	if caseId == "FreeCase" then
		local now = os.time()
		if now < profile.Data.cases.freeCaseCooldown then
			local remaining = profile.Data.cases.freeCaseCooldown - now
			return { success = false, error = `Espera {Utils.formatTime(remaining)} para la caja gratis` }
		end
	else
		-- Verificar si tiene la case
		local owned = profile.Data.cases.owned[caseId] or 0
		if owned <= 0 then
			-- Verificar si puede pagar
			if caseConfig.currency == "Money" then
				if profile.Data.money < caseConfig.price then
					return { success = false, error = "Dinero insuficiente" }
				end
				profile.Data.money -= caseConfig.price
			elseif caseConfig.currency == "Gems" then
				-- TODO: Sistema de gems
				return { success = false, error = "Sistema de gems no implementado" }
			end
		else
			profile.Data.cases.owned[caseId] = owned - 1
		end
	end

	-- Seleccionar recompensa (weighted random)
	local lootTable = caseConfig.lootTable
	local totalWeight = 0
	for _, entry in ipairs(lootTable) do
		totalWeight += entry.weight
	end

	-- Pity system
	if CaseConfig.pitySystem.enabled then
		-- TODO: Implementar contadores de pity por jugador
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	local rewardEntry = nil

	for _, entry in ipairs(lootTable) do
		cumulative += entry.weight
		if roll <= cumulative then
			rewardEntry = entry
			break
		end
	end

	if not rewardEntry then
		rewardEntry = lootTable[#lootTable]
	end

	-- Dar recompensa
	local productId = rewardEntry.productId
	DataSystem.AddToInventory(player, productId, 1)

	-- Actualizar stats
	profile.Data.stats.casesOpened += 1
	if rewardEntry.rarity == "Legendary" or rewardEntry.rarity == "Diamond" then
		profile.Data.stats.legendaryObtained += 1
	end

	-- Historial
	table.insert(profile.Data.cases.openedHistory, {
		caseId = caseId,
		reward = productId,
		timestamp = os.time(),
		isEvolved = rewardEntry.isEvolved,
	})

	-- Mantener solo últimos 100
	if #profile.Data.cases.openedHistory > 100 then
		table.remove(profile.Data.cases.openedHistory, 1)
	end

	-- Cooldown free case
	if caseId == "FreeCase" then
		profile.Data.cases.freeCaseCooldown = os.time() + GameConfig.FREE_CASE_COOLDOWN
	end

	profile.Data.updatedAt = os.time()

	-- Disparar animación en cliente
	local showCaseAnim = remotes:FindFirstChild("ShowCaseAnimation")
	if showCaseAnim then
		(showCaseAnim :: RemoteEvent):FireClient(player, caseId, productId, rewardEntry.isEvolved)
	end

	profileUpdatedEvent:FireClient(player, profile.Data)

	return {
		success = true,
		reward = productId,
		isEvolved = rewardEntry.isEvolved,
	}
end

-- Comprar trail
function DataSystem.BuyTrail(player: Player, trailId: string): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	local config = nil
	for _, t in ipairs(EvolutionConfig.trails) do
		if t.id == trailId then
			config = t
			break
		end
	end

	if not config then return { success = false, error = "Trail no encontrado" } end
	if profile.Data.evolutions.trails[trailId] then return { success = false, error = "Ya posees este trail" } end
	if profile.Data.speedLevel < config.requiredLevel then return { success = false, error = `Requiere nivel de velocidad {config.requiredLevel}` } end

	local price = config.price
	if config.currency == "Money" then
		if profile.Data.money < price then return { success = false, error = "Dinero insuficiente" } end
		profile.Data.money -= price
	elseif config.currency == "Gems" then
		return { success = false, error = "Sistema de gems no implementado" }
	end

	profile.Data.evolutions.trails[trailId] = true
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	notify(player, `¡Desbloqueaste {config.name}!`, "Success")

	return { success = true }
end

-- Equipar trail
function DataSystem.EquipTrail(player: Player, trailId: string?): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	if trailId and not profile.Data.evolutions.trails[trailId] then
		return { success = false, error = "No posees este trail" }
	end

	profile.Data.evolutions.equippedTrail = trailId
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)

	if trailId then
		local config = nil
		for _, t in ipairs(EvolutionConfig.trails) do if t.id == trailId then config = t break end end
		notify(player, `Equipaste {config.name}`, "Info")
	else
		notify(player, "Desequipaste trail", "Info")
	end

	return { success = true }
end

-- Comprar pet
function DataSystem.BuyPet(player: Player, petId: string): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	local config = nil
	for _, p in ipairs(EvolutionConfig.pets) do
		if p.id == petId then
			config = p
			break
		end
	end

	if not config then return { success = false, error = "Pet no encontrado" } end
	if profile.Data.evolutions.pets[petId] then return { success = false, error = "Ya posees esta mascota" } end
	if profile.Data.speedLevel < config.requiredLevel then return { success = false, error = `Requiere nivel de velocidad {config.requiredLevel}` } end

	local price = config.price
	if config.currency == "Money" then
		if profile.Data.money < price then return { success = false, error = "Dinero insuficiente" } end
		profile.Data.money -= price
	elseif config.currency == "Gems" then
		return { success = false, error = "Sistema de gems no implementado" }
	end

	profile.Data.evolutions.pets[petId] = true
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	notify(player, `¡Conseguiste a {config.name}!`, "Success")

	return { success = true }
end

-- Equipar pet
function DataSystem.EquipPet(player: Player, petId: string?): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	if petId and not profile.Data.evolutions.pets[petId] then
		return { success = false, error = "No posees esta mascota" }
	end

	profile.Data.evolutions.equippedPet = petId
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)

	if petId then
		local config = nil
		for _, p in ipairs(EvolutionConfig.pets) do if p.id == petId then config = p break end end
		notify(player, `Equipaste a {config.name}`, "Info")
	else
		notify(player, "Desequipaste mascota", "Info")
	end

	return { success = true }
end

-- Recolectar ganancias de la tienda
function DataSystem.CollectShopEarnings(player: Player): { success: boolean, amount: number, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, amount = 0, error = "Perfil no cargado" } end

	local earnings = profile.Data.shop.dailyEarnings
	if earnings <= 0 then
		return { success = false, amount = 0, error = "No hay ganancias para recolectar" }
	end

	-- Cooldown
	local now = os.time()
	if now - profile.Data.shop.lastCollection < GameConfig.SHOP_COLLECT_COOLDOWN then
		return { success = false, amount = 0, error = "Espera un momento antes de recolectar de nuevo" }
	end

	profile.Data.money += earnings
	profile.Data.stats.totalMoneyEarned += earnings
	profile.Data.shop.dailyEarnings = 0
	profile.Data.shop.lastCollection = now
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	notify(player, `Recolectaste ${Utils.formatNumber(earnings)} de tu tienda`, "Success")

	return { success = true, amount = earnings }
end

-- Mejorar tienda
function DataSystem.UpgradeShop(player: Player): { success: boolean, newLevel: number, cost: number, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, newLevel = 0, cost = 0, error = "Perfil no cargado" } end

	if profile.Data.shop.level >= GameConfig.SHOP_MAX_LEVEL then
		return { success = false, newLevel = 0, cost = 0, error = "Nivel máximo alcanzado" }
	end

	local cost = math.floor(1000 * (GameConfig.SHOP_UPGRADE_COST_MULTIPLIER ^ (profile.Data.shop.level - 1)))

	if profile.Data.money < cost then
		return { success = false, newLevel = 0, cost = cost, error = "Dinero insuficiente" }
	end

	profile.Data.money -= cost
	profile.Data.shop.level += 1
	profile.Data.shop.npcSpawnRate = GameConfig.SHOP_BASE_NPC_SPAWN_RATE * (1 + (profile.Data.shop.level - 1) * 0.2)
	profile.Data.shop.maxCustomers = GameConfig.SHOP_BASE_MAX_CUSTOMERS + math.floor((profile.Data.shop.level - 1) / 3)
	profile.Data.shop.upgradeCost = math.floor(cost * GameConfig.SHOP_UPGRADE_COST_MULTIPLIER)
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)
	notify(player, `¡Tienda mejorada a nivel {profile.Data.shop.level}!`, "Success")

	return { success = true, newLevel = profile.Data.shop.level, cost = cost }
end

-- Añadir producto a la tienda (para vender)
function DataSystem.AddProductToShop(player: Player, productId: string): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then return { success = false, error = "Perfil no cargado" } end

	-- Verificar que tiene el producto en inventario
	if (profile.Data.inventory[productId] or 0) <= 0 then
		return { success = false, error = "No tienes este producto" }
	end

	-- Verificar que no lo tiene ya en la tienda
	if profile.Data.shop.ownedProducts[productId] then
		return { success = false, error = "Ya vendes este producto" }
	end

	-- Quitar 1 del inventario y añadir a tienda
	profile.Data.inventory[productId] -= 1
	if profile.Data.inventory[productId] <= 0 then
		profile.Data.inventory[productId] = nil
	end

	profile.Data.shop.ownedProducts[productId] = true
	profile.Data.updatedAt = os.time()

	profileUpdatedEvent:FireClient(player, profile.Data)

	-- Buscar nombre del producto
	local productName = productId
	for _, sector in pairs(ProductsConfig.sectors) do
		for _, p in ipairs(sector.products) do
			if p.id == productId then
				productName = p.displayName
				break
			end
		end
	end

	notify(player, `Ahora vendes {productName} en tu tienda`, "Success")

	return { success = true }
end

-- ========== INICIALIZACIÓN ==========

function DataSystem.Initialize()
	-- Cargar perfil al unirse
	Players.PlayerAdded:Connect(function(player: Player)
		local profile = PROFILE_STORE:LoadProfileAsync(`Player_{player.UserId}`, "ForceLoad")

		if profile then
			-- Migración si es necesario
			migrateProfile(profile.Data)

			-- Inicializar campos faltantes
			profile.Data.userId = player.UserId
			profile.Data.username = player.Name
			profile.Data.lastLogin = os.time()

			-- Asegurar cinta básica
			if not profile.Data.treadmills.owned["treadmill_basic"] then
				profile.Data.treadmills.owned["treadmill_basic"] = true
				profile.Data.treadmills.equipped = "treadmill_basic"
			end

			-- Asegurar case gratis
			if not profile.Data.cases.owned["FreeCase"] then
				profile.Data.cases.owned["FreeCase"] = 1
			end

			-- Recalcular multiplicadores
			recalculateEvolutionMultipliers(profile.Data)

			-- Guardar referencias
			loadedProfiles[player.UserId] = profile
			profileCache[player.UserId] = profile.Data

			-- Enviar al cliente
			profileUpdatedEvent:FireClient(player, profile.Data)

			-- Manejar liberación
			profile:AddUserId(player.UserId)
			profile:Reconcile()

			profile.OnRelease = function()
				loadedProfiles[player.UserId] = nil
				profileCache[player.UserId] = nil
			end

			print(`[DataSystem] Perfil cargado para {player.Name}`)
		else
			warn(`[DataSystem] No se pudo cargar perfil para {player.Name}`)
			player:Kick("Error cargando datos. Reintenta en unos minutos.")
		end
	end)

	-- Limpiar al irse
	Players.PlayerRemoving:Connect(function(player: Player)
		local profile = loadedProfiles[player.UserId]
		if profile then
			profile.Data.lastLogin = os.time()
			profile:Release()
		end
		loadedProfiles[player.UserId] = nil
		profileCache[player.UserId] = nil
	end)

	-- Auto-save periódico
	task.spawn(function()
		while true do
			task.wait(60) -- Cada minuto
			for userId, profile in pairs(loadedProfiles) do
				if profile:IsActive() then
					profile.Data.updatedAt = os.time()
					-- ProfileService auto-save, pero forzamos updatedAt
				end
			end
		end
	end)

	-- Playtime tracking
	RunService.Heartbeat:Connect(function(dt)
		for userId, profile in pairs(loadedProfiles) do
			if profile:IsActive() then
				profile.Data.stats.playtime += dt
			end
		end
	end)

	print("[DataSystem] Inicializado correctamente")
end

return DataSystem