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
local Validation = require(script.Parent.Parent.Parent.Shared.Validation)

local RunService = game:GetService("RunService")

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
		-- v3: niveles de upgrade por cinta
		upgradeLevels = {},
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

-- ========== MODO STUDIO: Mock ProfileStore para testing sin publicar ==========
local function createMockProfileStore(template: Types.PlayerProfile)
	local mockProfiles: { [string]: { Data: Types.PlayerProfile, MetaData: any, UserIds: { number } } } = {}

	return {
		GetProfileStore = function()
			return {
				LoadProfileAsync = function(key: string)
					-- Crear perfil mock si no existe
					if not mockProfiles[key] then
						local deepCopy
						deepCopy = function(t: any): any
							if type(t) ~= "table" then
								return t
							end
							local copy = {}
							for k, v in pairs(t) do
								copy[k] = deepCopy(v)
							end
							return copy
						end
						mockProfiles[key] = {
							Data = deepCopy(template),
							MetaData = { LastUpdate = os.time(), SessionLock = os.time(), Version = 1 },
							UserIds = {},
						}
					end

					local profile = mockProfiles[key]
					return {
						Data = profile.Data,
						UserIds = profile.UserIds,
						MetaData = profile.MetaData,
						IsActive = function()
							return true
						end,
						Release = function()
							profile.MetaData.SessionLock = nil
							profile.MetaData.LastUpdate = os.time()
						end,
						AddUserId = function(userId: number)
							table.insert(profile.UserIds, userId)
						end,
						RemoveUserId = function(userId: number)
							for i, id in ipairs(profile.UserIds) do
								if id == userId then
									table.remove(profile.UserIds, i)
									break
								end
							end
						end,
						Reconcile = function()
							-- No-op para mock
						end,
					}
				end,
			}
		end,
	}
end

-- Usar mock en Studio, real en producción
local isStudio = RunService:IsStudio()
local activeProfileService = isStudio and createMockProfileStore or ProfileService

local PROFILE_STORE = (
	isStudio and activeProfileService(PROFILE_TEMPLATE).GetProfileStore()
	or activeProfileService.GetProfileStore(Constants.DATASTORE_KEYS.PLAYER_PROFILES, PROFILE_TEMPLATE)
)

if isStudio then
	print("[DataSystem] ⚡ MODO STUDIO: Usando Mock ProfileStore (sin DataStore)")
end

-- ========== MÓDULO DATA SYSTEM ==========
local DataSystem = {}

-- Tipo local para el objeto Profile devuelto por ProfileService (sin generics, Luau no los soporta en type aliases)
type Profile = {
	Data: Types.PlayerProfile,
	UserIds: { number },
	MetaData: { LastUpdate: number, SessionLock: number?, Version: number },
	IsActive: () -> boolean,
	Release: () -> (),
	Reconcile: () -> (),
	AddUserId: (userId: number) -> (),
	RemoveUserId: (userId: number) -> (),
	OnRelease: (() -> ())?,
	_active: boolean,
	_key: string,
}

-- Perfiles cargados: userId -> Profile
local loadedProfiles: { [number]: Profile } = {}

-- Cache de perfiles para acceso rápido: userId -> PlayerProfile (data)
local profileCache: { [number]: Types.PlayerProfile } = {}

-- RemoteEvents (lazy init para evitar dependencia de orden de carga)
local function getRemotes()
	return ReplicatedStorage:WaitForChild("Remotes", 10)
end

local function getProfileUpdatedEvent()
	local remotes = getRemotes()
	return remotes and remotes:WaitForChild("ProfileUpdated", 5) :: RemoteEvent
end

local function getNotifyEvent()
	local remotes = getRemotes()
	return remotes and remotes:WaitForChild("Notify", 5) :: RemoteEvent
end

-- Helper para disparar ProfileUpdated
local function fireProfileUpdated(player: Player, profileData: any)
	local event = getProfileUpdatedEvent()
	if event then
		event:FireClient(player, profileData)
	end
end

-- ========== FUNCIONES AUXILIARES ==========

-- Notificar al cliente
local function notify(player: Player, message: string, ntype: Types.NotificationType?)
	local event = getNotifyEvent()
	if event then
		event:FireClient(player, message, ntype or "Info")
	end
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
		profileData.treadmills = profileData.treadmills
			or {
				owned = { ["treadmill_basic"] = true },
				equipped = "treadmill_basic",
				bubbleProgress = 0,
				activeMultiplier = 1.0,
				upgradeLevels = {},
			}
		profileData.cases = profileData.cases
			or {
				owned = { ["FreeCase"] = 1 },
				openedHistory = {},
				freeCaseCooldown = 0,
			}
		profileData.evolutions = profileData.evolutions
			or {
				trails = {},
				equippedTrail = nil,
				pets = {},
				equippedPet = nil,
				speedMultiplier = 1.0,
				moneyMultiplier = 1.0,
				luckMultiplier = 1.0,
			}
		profileData.shop = profileData.shop
			or {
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
		profileData.stats = profileData.stats
			or {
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
		profileData.settings = profileData.settings
			or {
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
function DataSystem.GetProfile(player: Player?): Types.PlayerProfile?
	if not player or not player.UserId then
		return nil
	end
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

-- Whitelist de paths permitidos para SetValue/IncrementValue (seguridad: evitar modificación de campos sensibles)
local ALLOWED_SET_PATHS = {
	-- Campos que pueden modificarse vía SetValue/IncrementValue desde sistemas internos
	"stats.casesOpened",
	"stats.legendaryObtained",
	"stats.totalSpeedGained",
	"stats.totalMoneyEarned",
	"stats.totalRobbed",
	"stats.totalSold",
	"stats.playtime",
	"stats.lastLogin",
	"stats.dailyStreak",
	"shop.dailyEarnings",
	"shop.lastCollection",
	"shop.level",
	"shop.npcSpawnRate",
	"shop.maxCustomers",
	"shop.upgradeCost",
	"shop.ownedProducts",
	"shop.name",
	"treadmills.upgradeLevels",
	"treadmills.bubbleProgress",
	"treadmills.activeMultiplier",
	"cases.owned",
	"cases.freeCaseCooldown",
	"cases.openedHistory",
	"evolutions.trails",
	"evolutions.equippedTrail",
	"evolutions.pets",
	"evolutions.equippedPet",
	"evolutions.speedMultiplier",
	"evolutions.moneyMultiplier",
	"evolutions.luckMultiplier",
	"inventory",
	"settings.musicVolume",
	"settings.sfxVolume",
	"settings.showParticles",
	"settings.autoCollect",
	"updatedAt",
	"_lastCaseOpenTime",
	"_lastSpeedXPTime",
	"_speedXPThisSecond",
}

local function isPathAllowed(path: string): boolean
	for _, allowed in ipairs(ALLOWED_SET_PATHS) do
		if path == allowed or string.sub(path, 1, #allowed + 1) == allowed .. "." then
			return true
		end
	end
	return false
end

-- Campos protegidos que NUNCA deben modificarse vía SetValue/IncrementValue
local PROTECTED_PATHS = {
	"money",
	"speedLevel",
	"currentSpeed",
	"speedProgress",
	"currentSector",
	"userId",
	"username",
	"schemaVersion",
	"createdAt",
}

local function isPathProtected(path: string): boolean
	for _, protected in ipairs(PROTECTED_PATHS) do
		if path == protected or string.sub(path, 1, #protected + 1) == protected .. "." then
			return true
		end
	end
	return false
end

-- Actualizar campo específico y replicar al cliente
function DataSystem.SetValue(player: Player, path: string, value: any): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return false
	end

	-- Seguridad: bloquear paths protegidos
	if isPathProtected(path) then
		warn(`[DataSystem] Intento de modificar campo protegido: ${path} por ${player.Name}`)
		return false
	end

	-- Seguridad: solo permitir paths en whitelist (excepto TEST_MODE que bypass via commands)
	if not isPathAllowed(path) and not GameConfig.TEST_MODE then
		warn(`[DataSystem] Path no permitido: ${path} por ${player.Name}`)
		return false
	end

	-- Navegar por path (ej: "shop.level")
	local keys = string.split(path, ".")
	local current = profile.Data

	for i = 1, #keys - 1 do
		current = current[keys[i]]
		if not current then
			return false
		end
	end

	current[keys[#keys]] = value
	profile.Data.updatedAt = os.time()

	-- Recalcular multiplicadores si cambian evoluciones
	if string.find(path, "evolutions.") then
		recalculateEvolutionMultipliers(profile.Data)
	end

	-- Replicar al cliente
	fireProfileUpdated(player, profile.Data)
	return true
end

-- Incrementar valor numérico
function DataSystem.IncrementValue(player: Player, path: string, amount: number): number?
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return nil
	end

	-- Seguridad: bloquear paths protegidos
	if isPathProtected(path) then
		warn(`[DataSystem] Intento de incrementar campo protegido: ${path} por ${player.Name}`)
		return nil
	end

	-- Seguridad: solo permitir paths en whitelist
	if not isPathAllowed(path) and not GameConfig.TEST_MODE then
		warn(`[DataSystem] Path no permitido para incremento: ${path} por ${player.Name}`)
		return nil
	end

	local keys = string.split(path, ".")
	local current = profile.Data

	for i = 1, #keys - 1 do
		current = current[keys[i]]
		if not current then
			return nil
		end
	end

	local key = keys[#keys]
	current[key] = (current[key] or 0) + amount
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	return current[key]
end

-- Añadir item a inventario
function DataSystem.AddToInventory(player: Player, productId: string, amount: number?): boolean
	-- Validación de entrada
	local ok, err = Validation.RequireValidProductId(productId)
	if not ok then
		warn(`[AddToInventory] Validación fallida para ${player.Name}: ${err}`)
		return false
	end

	amount = amount or 1
	local ok, err = Validation.RequireValidItemAmount(amount)
	if not ok then
		warn(`[AddToInventory] Cantidad inválida para ${player.Name}: ${err}`)
		return false
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return false
	end

	-- Anti-cheat: límite de items en inventario (por stack)
	local currentAmount = profile.Data.inventory[productId] or 0
	if currentAmount + amount > GameConfig.MAX_INVENTORY_STACK then
		warn(`[AddToInventory] ${player.Name} excedió límite de stack para ${productId}`)
		return false
	end

	-- Anti-cheat: límite de items únicos
	local uniqueCount = 0
	for _ in pairs(profile.Data.inventory) do
		uniqueCount += 1
	end
	if currentAmount == 0 and uniqueCount >= GameConfig.MAX_INVENTORY_UNIQUE_ITEMS then
		warn(`[AddToInventory] ${player.Name} excedió límite de items únicos en inventario`)
		return false
	end

	-- Anti-cheat: límite total de items
	local totalItems = 0
	for _, v in pairs(profile.Data.inventory) do
		totalItems += v
	end
	if totalItems + amount > GameConfig.MAX_INVENTORY_TOTAL then
		warn(`[AddToInventory] ${player.Name} excedió límite total de inventario`)
		return false
	end

	profile.Data.inventory[productId] = currentAmount + amount
	profile.Data.stats.totalRobbed += amount
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	return true
end

-- Quitar item de inventario
function DataSystem.RemoveFromInventory(player: Player, productId: string, amount: number?): boolean
	-- Validación de entrada
	local ok, err = Validation.RequireValidProductId(productId)
	if not ok then
		warn(`[RemoveFromInventory] Validación fallida para ${player.Name}: ${err}`)
		return false
	end

	amount = amount or 1
	local ok, err = Validation.RequireValidItemAmount(amount)
	if not ok then
		warn(`[RemoveFromInventory] Cantidad inválida para ${player.Name}: ${err}`)
		return false
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return false
	end

	local current = profile.Data.inventory[productId] or 0

	if current < amount then
		return false
	end

	profile.Data.inventory[productId] = current - amount
	if profile.Data.inventory[productId] <= 0 then
		profile.Data.inventory[productId] = nil
	end

	profile.Data.updatedAt = os.time()
	fireProfileUpdated(player, profile.Data)
	return true
end

-- Añadir dinero (con validación anti-cheat)
function DataSystem.AddMoney(player: Player, amount: number, source: string?): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return false
	end

	-- Validación de tipo y rango
	local ok, err = Validation.RequireValidMoneyAmount(amount)
	if not ok then
		warn(`[DataSystem] {player.Name} amount inválido: {err}`)
		return false
	end

	-- Validación anti-cheat: límite por transacción
	if amount > GameConfig.MAX_MONEY_PER_TRANSACTION then
		warn(`[DataSystem] {player.Name} intentó ganar {amount} dinero de golpe (fuente: {source}, límite: {GameConfig.MAX_MONEY_PER_TRANSACTION})`)
		return false
	end

	-- Validación anti-cheat: límite por segundo (aprox)
	if amount > GameConfig.MAX_MONEY_PER_SECOND then
		warn(`[DataSystem] {player.Name} excede ganancia por segundo: {amount} (fuente: {source})`)
		return false
	end

	profile.Data.money += amount
	profile.Data.stats.totalMoneyEarned += amount
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	return true
end

-- Gastar dinero
function DataSystem.SpendMoney(player: Player, amount: number): boolean
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return false
	end

	-- Validación de tipo y rango
	local ok, err = Validation.RequireValidMoneyAmount(amount)
	if not ok then
		warn(`[DataSystem] {player.Name} SpendMoney amount inválido: {err}`)
		return false
	end

	if profile.Data.money < amount then
		return false
	end

	profile.Data.money -= amount
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	return true
end

-- Añadir XP de velocidad (progreso de nivel)
function DataSystem.AddSpeedXP(player: Player, amount: number): boolean
	-- Validación de entrada
	local ok, err = Validation.RequireNumberInRange(amount, 1, GameConfig.MAX_MONEY_PER_TRANSACTION or 10000000, "amount")
	if not ok then
		warn(`[AddSpeedXP] Validación fallida para ${player.Name}: ${err}`)
		return false
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return false
	end

	-- Anti-cheat: limitar ganancia por segundo
	local now = os.clock()
	if not profile.Data._lastSpeedXPTime then
		profile.Data._lastSpeedXPTime = now
		profile.Data._speedXPThisSecond = 0
	end
	if now - profile.Data._lastSpeedXPTime >= 1 then
		profile.Data._lastSpeedXPTime = now
		profile.Data._speedXPThisSecond = 0
	end
	profile.Data._speedXPThisSecond += amount
	if profile.Data._speedXPThisSecond > GameConfig.MAX_MONEY_PER_SECOND then
		warn(`[AddSpeedXP] ${player.Name} excedió límite de XP por segundo`)
		return false
	end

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
	finalAmount = math.min(finalAmount, GameConfig.MAX_MONEY_PER_TRANSACTION)

	profile.Data.speedProgress += finalAmount
	profile.Data.stats.totalSpeedGained += finalAmount

	-- Verificar subida de nivel
	while profile.Data.speedProgress >= GameConfig.MAX_PROGRESS and profile.Data.currentSpeed < GameConfig.MAX_SPEED do
		profile.Data.speedProgress -= GameConfig.MAX_PROGRESS
		profile.Data.speedLevel += 1
		profile.Data.currentSpeed =
			math.min(GameConfig.MAX_SPEED, profile.Data.currentSpeed + GameConfig.SPEED_PER_LEVEL)

		-- Actualizar WalkSpeed del personaje
		local char = player.Character
		if char then
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.WalkSpeed = math.floor(profile.Data.currentSpeed * profile.Data.evolutions.speedMultiplier)
			end
		end

		notify(
			player,
			`¡Subiste al Nivel de Velocidad {profile.Data.speedLevel}! Velocidad: {profile.Data.currentSpeed}`,
			"Success"
		)
	end

	profile.Data.updatedAt = os.time()
	fireProfileUpdated(player, profile.Data)
	return true
end

-- Desbloquear sector
function DataSystem.UnlockSector(player: Player, sectorId: number): boolean
	-- Validación de entrada
	local ok, err = Validation.RequireValidSectorId(sectorId)
	if not ok then
		warn(`[UnlockSector] Validación fallida para ${player.Name}: ${err}`)
		return false
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return false
	end

	-- Solo permitir desbloquear el siguiente sector (no saltarse sectores)
	if sectorId == profile.Data.currentSector + 1 and sectorId <= 4 then
		profile.Data.currentSector = sectorId
		profile.Data.updatedAt = os.time()
		fireProfileUpdated(player, profile.Data)
		notify(player, `¡Nuevo sector desbloqueado: {ProductsConfig.sectors[sectorId].name}!`, "Success")
		return true
	end

	return false
end

-- Comprar cinta de correr
function DataSystem.BuyTreadmill(player: Player, treadmillId: string): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

	-- Validación de entrada
	local ok, err = Validation.RequireValidTreadmillId(treadmillId)
	if not ok then
		return { success = false, error = err }
	end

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

	-- Validaciones de perfil
	if profile.Data.treadmills.owned[treadmillId] then
		return { success = false, error = "Ya posees esta cinta" }
	end

	if profile.Data.shop.level < config.requiredShopLevel then
		return { success = false, error = `Requiere tienda nivel {config.requiredShopLevel}` }
	end

	if profile.Data.money < config.price then
		return { success = false, error = "Dinero insuficiente" }
	end

	-- Validación de precio (anti-cheat)
	if config.price > GameConfig.MAX_MONEY_PER_TRANSACTION then
		return { success = false, error = "Precio inválido" }
	end

	-- Comprar
	profile.Data.money -= config.price
	profile.Data.treadmills.owned[treadmillId] = true
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	notify(player, `¡Compraste {config.name}!`, "Success")

	return { success = true }
end

-- Equipar cinta
function DataSystem.EquipTreadmill(player: Player, treadmillId: string): { success: boolean, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

	-- Validación de entrada
	local ok, err = Validation.RequireValidTreadmillId(treadmillId)
	if not ok then
		return { success = false, error = err }
	end

	-- Validaciones de perfil
	if not profile.Data.treadmills.owned[treadmillId] then
		return { success = false, error = "No posees esta cinta" }
	end

	profile.Data.treadmills.equipped = treadmillId
	profile.Data.treadmills.bubbleProgress = 0
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	notify(player, `Equipaste {treadmillId}`, "Info")

	return { success = true }
end

-- ========== TREADMILL UPGRADES v3 ==========
-- Calcular coste de upgrade para un nivel
local function calculateUpgradeCost(level: number): number
	local config = TreadmillConfig.upgradeSystem
	return math.floor(config.baseCost * (config.costMultiplier ^ (level - 1)))
end

-- Calcular bonus de velocidad por nivel de upgrade
local function calculateUpgradeSpeedBonus(level: number): number
	local config = TreadmillConfig.upgradeSystem
	return level * config.speedPerLevel
end

-- Calcular multiplicador XP por nivel de upgrade
local function calculateUpgradeXPMultiplier(level: number): number
	local config = TreadmillConfig.upgradeSystem
	return 1 + (level * config.xpMultiplierPerLevel)
end

-- Mejorar cinta de correr (nuevo v3)
function DataSystem.UpgradeTreadmill(
	player: Player,
	treadmillId: string
): {
	success: boolean,
	newLevel: number,
	cost: number,
	speedBonus: number,
	error: string?,
}
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, newLevel = 0, cost = 0, speedBonus = 0, error = "Perfil no cargado" }
	end

	-- Validación de entrada
	local ok, err = Validation.RequireValidTreadmillId(treadmillId)
	if not ok then
		return { success = false, newLevel = 0, cost = 0, speedBonus = 0, error = err }
	end

	-- Validaciones de perfil
	if not profile.Data.treadmills.owned[treadmillId] then
		return { success = false, newLevel = 0, cost = 0, speedBonus = 0, error = "No posees esta cinta" }
	end

	if profile.Data.treadmills.equipped ~= treadmillId then
		return {
			success = false,
			newLevel = 0,
			cost = 0,
			speedBonus = 0,
			error = "Equipa la cinta primero para mejorarla",
		}
	end

	-- Inicializar upgradeLevels si no existe
	profile.Data.treadmills.upgradeLevels = profile.Data.treadmills.upgradeLevels or {}
	local currentLevel = profile.Data.treadmills.upgradeLevels[treadmillId] or 0

	local config = TreadmillConfig.upgradeSystem
	if currentLevel >= config.maxLevel then
		return {
			success = false,
			newLevel = currentLevel,
			cost = 0,
			speedBonus = calculateUpgradeSpeedBonus(currentLevel),
			error = "Nivel máximo alcanzado",
		}
	end

	local nextLevel = currentLevel + 1
	local cost = calculateUpgradeCost(nextLevel)

	-- Validación de costo (anti-cheat)
	if cost > GameConfig.MAX_MONEY_PER_TRANSACTION then
		return { success = false, newLevel = currentLevel, cost = cost, speedBonus = 0, error = "Costo inválido" }
	end

	if profile.Data.money < cost then
		return {
			success = false,
			newLevel = currentLevel,
			cost = cost,
			speedBonus = calculateUpgradeSpeedBonus(currentLevel),
			error = "Dinero insuficiente",
		}
	end

	-- Aplicar upgrade
	profile.Data.money -= cost
	profile.Data.treadmills.upgradeLevels[treadmillId] = nextLevel
	profile.Data.updatedAt = os.time()

	-- Recalcular velocidad actual del jugador
	local speedBonus = calculateUpgradeSpeedBonus(nextLevel)
	local baseSpeed = profile.Data.currentSpeed
	local newSpeed = baseSpeed + speedBonus

	-- Clampear velocidad máxima
	newSpeed = math.min(newSpeed, GameConfig.MAX_SPEED)

	-- Actualizar WalkSpeed si tiene personaje
	local char = player.Character
	if char then
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = math.floor(newSpeed * profile.Data.evolutions.speedMultiplier)
		end
	end

	fireProfileUpdated(player, profile.Data)
	notify(
		player,
		`¡Cinta mejorada a Nivel {nextLevel}! +{speedBonus} velocidad`,
		"Success"
	)

	return { success = true, newLevel = nextLevel, cost = cost, speedBonus = speedBonus }
end

-- Obtener info de upgrade de una cinta
function DataSystem.GetTreadmillUpgradeInfo(
	player: Player,
	treadmillId: string
): {
	level: number,
	nextCost: number,
	speedBonus: number,
	xpMultiplier: number,
	maxLevel: boolean,
}
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { level = 0, nextCost = 0, speedBonus = 0, xpMultiplier = 1, maxLevel = false }
	end

	profile.Data.treadmills.upgradeLevels = profile.Data.treadmills.upgradeLevels or {}
	local currentLevel = profile.Data.treadmills.upgradeLevels[treadmillId] or 0

	local config = TreadmillConfig.upgradeSystem
	local isMax = currentLevel >= config.maxLevel

	return {
		level = currentLevel,
		nextCost = isMax and 0 or calculateUpgradeCost(currentLevel + 1),
		speedBonus = calculateUpgradeSpeedBonus(currentLevel),
		xpMultiplier = calculateUpgradeXPMultiplier(currentLevel),
		maxLevel = isMax,
	}
end

-- Abrir case
function DataSystem.OpenCase(
	player: Player,
	caseId: string
): { success: boolean, reward: string?, isEvolved: boolean, error: string? }
	-- Validación de entrada
	local ok, err = Validation.RequireValidCaseId(caseId)
	if not ok then
		warn(`[OpenCase] Validación fallida para ${player.Name}: ${err}`)
		return { success = false, error = err }
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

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

	-- Rate limiting adicional específico para cases (anti-spam)
	local now = os.time()
	if not profile.Data._lastCaseOpenTime then
		profile.Data._lastCaseOpenTime = now
	end
	if now - profile.Data._lastCaseOpenTime < 1 then -- Mínimo 1 segundo entre aperturas
		return { success = false, error = "Espera un momento antes de abrir otra caja" }
	end
	profile.Data._lastCaseOpenTime = now

	-- Verificar cooldown (solo para FreeCase)
	if caseId == "FreeCase" then
		local ok, err = Validation.CheckFreeCaseCooldown(profile.Data)
		if not ok then
			return { success = false, error = err }
		end
	else
		-- Verificar si tiene la case
		local owned = profile.Data.cases.owned[caseId] or 0
		if owned <= 0 then
			-- Verificar si puede pagar
			if caseConfig.currency == "Money" then
				-- Validación de precio (anti-cheat)
				if caseConfig.price > GameConfig.MAX_MONEY_PER_TRANSACTION then
					return { success = false, error = "Precio inválido" }
				end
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
	local remotes = getRemotes()
	local showCaseAnim = remotes and remotes:FindFirstChild("ShowCaseAnimation")
	if showCaseAnim then
		(showCaseAnim :: RemoteEvent):FireClient(player, caseId, productId, rewardEntry.isEvolved)
	end

	fireProfileUpdated(player, profile.Data)

	return {
		success = true,
		reward = productId,
		isEvolved = rewardEntry.isEvolved,
	}
end

-- Comprar trail
function DataSystem.BuyTrail(player: Player, trailId: string): { success: boolean, error: string? }
	-- Validación de entrada
	local ok, err = Validation.RequireValidTrailId(trailId)
	if not ok then
		warn(`[BuyTrail] Validación fallida para ${player.Name}: ${err}`)
		return { success = false, error = err }
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

	local config = nil
	for _, t in ipairs(EvolutionConfig.trails) do
		if t.id == trailId then
			config = t
			break
		end
	end

	if not config then
		return { success = false, error = "Trail no encontrado" }
	end
	if profile.Data.evolutions.trails[trailId] then
		return { success = false, error = "Ya posees este trail" }
	end
	if profile.Data.speedLevel < config.requiredLevel then
		return { success = false, error = `Requiere nivel de velocidad {config.requiredLevel}` }
	end

	local price = config.price
	-- Validación de precio (anti-cheat)
	if price > GameConfig.MAX_MONEY_PER_TRANSACTION then
		return { success = false, error = "Precio inválido" }
	end

	if config.currency == "Money" then
		if profile.Data.money < price then
			return { success = false, error = "Dinero insuficiente" }
		end
		profile.Data.money -= price
	elseif config.currency == "Gems" then
		return { success = false, error = "Sistema de gems no implementado" }
	end

	profile.Data.evolutions.trails[trailId] = true
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	notify(player, `¡Desbloqueaste {config.name}!`, "Success")

	return { success = true }
end

-- Equipar trail
function DataSystem.EquipTrail(player: Player, trailId: string?): { success: boolean, error: string? }
	-- Validación de entrada (trailId es opcional para desequipar)
	if trailId then
		local ok, err = Validation.RequireValidTrailId(trailId)
		if not ok then
			warn(`[EquipTrail] Validación fallida para ${player.Name}: ${err}`)
			return { success = false, error = err }
		end
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

	if trailId and not profile.Data.evolutions.trails[trailId] then
		return { success = false, error = "No posees este trail" }
	end

	profile.Data.evolutions.equippedTrail = trailId
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)

	if trailId then
		local config = nil
		for _, t in ipairs(EvolutionConfig.trails) do
			if t.id == trailId then
				config = t
				break
			end
		end
		notify(player, `Equipaste {config.name}`, "Info")
	else
		notify(player, "Desequipaste trail", "Info")
	end

	return { success = true }
end

-- Comprar pet
function DataSystem.BuyPet(player: Player, petId: string): { success: boolean, error: string? }
	-- Validación de entrada
	local ok, err = Validation.RequireValidPetId(petId)
	if not ok then
		warn(`[BuyPet] Validación fallida para ${player.Name}: ${err}`)
		return { success = false, error = err }
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

	local config = nil
	for _, p in ipairs(EvolutionConfig.pets) do
		if p.id == petId then
			config = p
			break
		end
	end

	if not config then
		return { success = false, error = "Pet no encontrado" }
	end
	if profile.Data.evolutions.pets[petId] then
		return { success = false, error = "Ya posees esta mascota" }
	end
	if profile.Data.speedLevel < config.requiredLevel then
		return { success = false, error = `Requiere nivel de velocidad {config.requiredLevel}` }
	end

	local price = config.price
	-- Validación de precio (anti-cheat)
	if price > GameConfig.MAX_MONEY_PER_TRANSACTION then
		return { success = false, error = "Precio inválido" }
	end

	if config.currency == "Money" then
		if profile.Data.money < price then
			return { success = false, error = "Dinero insuficiente" }
		end
		profile.Data.money -= price
	elseif config.currency == "Gems" then
		return { success = false, error = "Sistema de gems no implementado" }
	end

	profile.Data.evolutions.pets[petId] = true
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	notify(player, `¡Conseguiste a {config.name}!`, "Success")

	return { success = true }
end

-- Equipar pet
function DataSystem.EquipPet(player: Player, petId: string?): { success: boolean, error: string? }
	-- Validación de entrada (petId es opcional para desequipar)
	if petId then
		local ok, err = Validation.RequireValidPetId(petId)
		if not ok then
			warn(`[EquipPet] Validación fallida para ${player.Name}: ${err}`)
			return { success = false, error = err }
		end
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

	if petId and not profile.Data.evolutions.pets[petId] then
		return { success = false, error = "No posees esta mascota" }
	end

	profile.Data.evolutions.equippedPet = petId
	recalculateEvolutionMultipliers(profile.Data)
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)

	if petId then
		local config = nil
		for _, p in ipairs(EvolutionConfig.pets) do
			if p.id == petId then
				config = p
				break
			end
		end
		notify(player, `Equipaste a {config.name}`, "Info")
	else
		notify(player, "Desequipaste mascota", "Info")
	end

	return { success = true }
end

-- Recolectar ganancias de la tienda
function DataSystem.CollectShopEarnings(player: Player): { success: boolean, amount: number, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, amount = 0, error = "Perfil no cargado" }
	end

	local earnings = profile.Data.shop.dailyEarnings
	if earnings <= 0 then
		return { success = false, amount = 0, error = "No hay ganancias para recolectar" }
	end

	-- Validación anti-cheat: límite por transacción
	if earnings > GameConfig.MAX_MONEY_PER_TRANSACTION then
		return { success = false, amount = 0, error = "Ganancias inválidas" }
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

	fireProfileUpdated(player, profile.Data)
	notify(player, `Recolectaste ${Utils.formatNumber(earnings)} de tu tienda`, "Success")

	return { success = true, amount = earnings }
end

-- Mejorar tienda
function DataSystem.UpgradeShop(player: Player): { success: boolean, newLevel: number, cost: number, error: string? }
	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, newLevel = 0, cost = 0, error = "Perfil no cargado" }
	end

	if profile.Data.shop.level >= GameConfig.SHOP_MAX_LEVEL then
		return { success = false, newLevel = 0, cost = 0, error = "Nivel máximo alcanzado" }
	end

	local cost = math.floor(1000 * (GameConfig.SHOP_UPGRADE_COST_MULTIPLIER ^ (profile.Data.shop.level - 1)))

	-- Validación anti-cheat: límite por transacción
	if cost > GameConfig.MAX_MONEY_PER_TRANSACTION then
		return { success = false, newLevel = 0, cost = cost, error = "Costo inválido" }
	end

	if profile.Data.money < cost then
		return { success = false, newLevel = 0, cost = cost, error = "Dinero insuficiente" }
	end

	profile.Data.money -= cost
	profile.Data.shop.level += 1
	profile.Data.shop.npcSpawnRate = GameConfig.SHOP_BASE_NPC_SPAWN_RATE * (1 + (profile.Data.shop.level - 1) * 0.2)
	profile.Data.shop.maxCustomers = GameConfig.SHOP_BASE_MAX_CUSTOMERS + math.floor((profile.Data.shop.level - 1) / 3)
	profile.Data.shop.upgradeCost = math.floor(cost * GameConfig.SHOP_UPGRADE_COST_MULTIPLIER)
	profile.Data.updatedAt = os.time()

	fireProfileUpdated(player, profile.Data)
	notify(player, `¡Tienda mejorada a nivel {profile.Data.shop.level}!`, "Success")

	return { success = true, newLevel = profile.Data.shop.level, cost = cost }
end

-- Añadir producto a la tienda (para vender)
function DataSystem.AddProductToShop(player: Player, productId: string): { success: boolean, error: string? }
	-- Validación de entrada
	local ok, err = Validation.RequireValidProductId(productId)
	if not ok then
		warn(`[AddProductToShop] Validación fallida para ${player.Name}: ${err}`)
		return { success = false, error = err }
	end

	local profile = loadedProfiles[player.UserId]
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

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

	fireProfileUpdated(player, profile.Data)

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

-- ========== GUARDADO DE PERFILES ==========

-- Guardar y liberar todos los perfiles activos (para BindToClose)
function DataSystem.SaveAllProfiles()
	print("[DataSystem] Iniciando guardado de emergencia de todos los perfiles...")

	local saveTasks = {}

	for userId, profile in pairs(loadedProfiles) do
		if profile and profile:IsActive() then
			local task = task.spawn(function()
				local success, err = pcall(function()
					-- Release guarda en DataStore (limpia session lock y actualiza LastUpdate)
					-- Los datos ya están en profile.Data y se persisten en el UpdateAsync de Release
					profile:Release()
				end)
				if not success then
					warn(`[DataSystem] Error guardando perfil ${userId}: ${err}`)
				else
					print(`[DataSystem] Perfil ${userId} guardado y liberado`)
				end
			end)
			table.insert(saveTasks, task)
		end
	end

	-- Esperar a que terminen todos los guardados (máximo 5 segundos)
	local startTime = os.clock()
	for _, t in ipairs(saveTasks) do
		local remaining = 5 - (os.clock() - startTime)
		if remaining <= 0 then
			warn("[DataSystem] Timeout esperando guardado de perfiles")
			break
		end
		task.wait(math.min(remaining, 0.5))
	end

	print("[DataSystem] Guardado de emergencia completado")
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
			fireProfileUpdated(player, profile.Data)

			-- Manejar liberación
			profile:AddUserId(player.UserId)
			profile:Reconcile()

			print(`[DataSystem] DEBUG: Before setting loadedProfiles, loadedProfiles = ${loadedProfiles}`)
			print(`[DataSystem] DEBUG: player.UserId = ${player.UserId}`)
			print(`[DataSystem] DEBUG: profile = ${profile}`)

			loadedProfiles[player.UserId] = profile
			profileCache[player.UserId] = profile.Data

			print(
				`[DataSystem] DEBUG: After setting, loadedProfiles[${player.UserId}] = ${loadedProfiles[player.UserId]}`
			)

			profile.OnRelease = function()
				print(`[DataSystem] OnRelease called for ${player.Name}`)
				loadedProfiles[player.UserId] = nil
				profileCache[player.UserId] = nil
			end

			print(`[DataSystem] Perfil cargado para ${player.Name}`)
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
