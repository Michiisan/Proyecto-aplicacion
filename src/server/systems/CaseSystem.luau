--[[
	CaseSystem - Ruleta CS2 / Case Opening
	Animación estilo rodillo, loot tables, pity system
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local GameConfig = require(script.Parent.Parent.config.GameConfig)
local CaseConfig = require(script.Parent.Parent.Parent.Shared.CaseConfig)
local ProductsConfig = require(script.Parent.Parent.Parent.Shared.ProductsConfig)
local DataSystem = require(script.DataSystem)

local CaseSystem = {}

-- Estado
local pityCounters: { [number]: { Epic: number, Legendary: number, Diamond: number } } = {} -- userId -> counters

-- ========== FUNCIONES AUXILIARES ==========

-- Obtener contador de pity para jugador
local function getPityCounters(player: Player): { Epic: number, Legendary: number, Diamond: number }
	local userId = player.UserId
	if not pityCounters[userId] then
		pityCounters[userId] = { Epic = 0, Legendary = 0, Diamond = 0 }
	end
	return pityCounters[userId]
end

-- Seleccionar recompensa de loot table con pity
local function selectReward(caseConfig: Types.CaseConfig, player: Player): Types.CaseLootEntry
	local lootTable = caseConfig.lootTable
	local pity = getPityCounters(player)

	-- Verificar pity guarantees
	local totalWeight = 0
	for _, entry in ipairs(lootTable) do
		totalWeight += entry.weight
	end

	-- Verificar si se activa pity
	local roll = math.random() * totalWeight
	local cumulative = 0

	for _, entry in ipairs(lootTable) do
		cumulative += entry.weight
		if roll <= cumulative then
			-- Verificar pity overrides
			if entry.rarity == "Epic" then
				pity.Epic = 0
				pity.Legendary += 1
				pity.Diamond += 1
			elseif entry.rarity == "Legendary" then
				pity.Legendary = 0
				pity.Diamond += 1
			elseif entry.rarity == "Diamond" then
				pity.Diamond = 0
			else
				pity.Epic += 1
				pity.Legendary += 1
				pity.Diamond += 1
			end

			-- Pity guarantees
			if CaseConfig.pitySystem.enabled then
				if pity.Epic >= CaseConfig.pitySystem.pityLimits.Epic and entry.rarity ~= "Epic" and entry.rarity ~= "Legendary" and entry.rarity ~= "Diamond" then
					-- Forzar épico
					for _, e in ipairs(lootTable) do
						if e.rarity == "Epic" then
							pity.Epic = 0
							pity.Legendary += 1
							pity.Diamond += 1
							return e
						end
					end
				end

				if pity.Legendary >= CaseConfig.pitySystem.pityLimits.Legendary and entry.rarity ~= "Legendary" and entry.rarity ~= "Diamond" then
					for _, e in ipairs(lootTable) do
						if e.rarity == "Legendary" then
							pity.Legendary = 0
							pity.Diamond += 1
							return e
						end
					end
				end

				if pity.Diamond >= CaseConfig.pitySystem.pityLimits.Diamond and entry.rarity ~= "Diamond" then
					for _, e in ipairs(lootTable) do
						if e.rarity == "Diamond" then
							pity.Diamond = 0
							return e
						end
					end
				end
			end

			return entry
		end
	end

	-- Fallback
	return lootTable[#lootTable]
end

-- Obtener nombre de display del producto
local function getProductDisplayName(productId: string, isEvolved: boolean, evolvedName: string?): string
	if isEvolved and evolvedName then
		return evolvedName
	end

	for _, sector in pairs(ProductsConfig.sectors) do
		for _, p in ipairs(sector.products) do
			if p.id == productId then
				return p.displayName
			end
		end
	end

	return productId
end

-- Obtener rareza del producto
local function getProductRarity(productId: string, isEvolved: boolean): Types.Rarity
	if isEvolved then
		-- Buscar en evolvedProducts
		for _, sector in pairs(ProductsConfig.sectors) do
			for _, p in ipairs(sector.products) do
				local evolved = ProductsConfig.evolvedProducts[p.id]
				if evolved then
					for _, e in ipairs(evolved) do
						if e.id == productId then return e.rarity end
					end
				end
			end
		end
		return "Epic" -- default para evolucionados
	end

	for _, sector in pairs(ProductsConfig.sectors) do
		for _, p in ipairs(sector.products) do
			if p.id == productId then return p.rarity end
		end
	end

	return "Common"
end

-- ========== API PÚBLICA ==========

function CaseSystem.Initialize()
	print("[CaseSystem] Inicializando...")
	print("[CaseSystem] Listo")
end

function CaseSystem.Update(dt: number)
	-- Nada por frame
end

function CaseSystem.SlowUpdate()
	-- Limpiar contadores de jugadores que se fueron
	for userId in pairs(pityCounters) do
		if not Players:GetPlayerByUserId(userId) then
			pityCounters[userId] = nil
		end
	end
end

-- Abrir case (llamado desde RemoteFunction)
function CaseSystem.OpenCase(player: Player, caseId: string): { success: boolean, reward: string?, isEvolved: boolean, error: string? }
	local profile = DataSystem.GetProfile(player)
	if not profile then return { success = false, error = "Perfil no cargado" } end

	-- Buscar case config
	local caseConfig: Types.CaseConfig?
	for _, c in ipairs(CaseConfig.cases) do
		if c.id == caseId then caseConfig = c break end
	end

	if not caseConfig then
		return { success = false, error = "Case no encontrada" }
	end

	-- Verificar cooldown (FreeCase)
	if caseId == "FreeCase" then
		local now = os.time()
		if now < profile.cases.freeCaseCooldown then
			local remaining = profile.cases.freeCaseCooldown - now
			return { success = false, error = `Espera ${Utils.formatTime(remaining)}` }
		end
	else
		-- Verificar propiedad o pagar
		local owned = profile.cases.owned[caseId] or 0
		if owned <= 0 then
			if caseConfig.currency == "Money" then
				if profile.money < caseConfig.price then
					return { success = false, error = "Dinero insuficiente" }
				end
				DataSystem.SpendMoney(player, caseConfig.price)
			elseif caseConfig.currency == "Gems" then
				return { success = false, error = "Sistema de gems no implementado" }
			end
		else
			DataSystem.SetValue(player, `cases.owned.${caseId}`, owned - 1)
		end
	end

	-- Seleccionar recompensa
	local rewardEntry = selectReward(caseConfig, player)
	local productId = rewardEntry.productId

	-- Dar producto al inventario
	DataSystem.AddToInventory(player, productId, 1)

	-- Actualizar stats
	DataSystem.IncrementValue(player, "stats.casesOpened", 1)
	if rewardEntry.rarity == "Legendary" or rewardEntry.rarity == "Diamond" then
		DataSystem.IncrementValue(player, "stats.legendaryObtained", 1)
	end

	-- Historial
	table.insert(profile.cases.openedHistory, {
		caseId = caseId,
		reward = productId,
		timestamp = os.time(),
		isEvolved = rewardEntry.isEvolved,
	})
	if #profile.cases.openedHistory > 100 then
		table.remove(profile.cases.openedHistory, 1)
	end

	-- Cooldown free case
	if caseId == "FreeCase" then
		profile.cases.freeCaseCooldown = os.time() + GameConfig.FREE_CASE_COOLDOWN
	end

	-- Disparar animación en cliente
	local showCaseAnim = ReplicatedStorage.Remotes:FindFirstChild("ShowCaseAnimation")
	if showCaseAnim then
		(showCaseAnim :: RemoteEvent):FireClient(player, caseId, productId, rewardEntry.isEvolved)
	end

	-- Notificar
	local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
	if notify then
		local displayName = getProductDisplayName(productId, rewardEntry.isEvolved, rewardEntry.evolvedName)
		local rarity = getProductRarity(productId, rewardEntry.isEvolved)
		local tag = Constants.RARITY_CHAT_TAGS[rarity] or ""
		(notify :: RemoteEvent):FireClient(player, `¡Obtuviste ${tag} ${displayName}!`, "Success")
	end

	return {
		success = true,
		reward = productId,
		isEvolved = rewardEntry.isEvolved,
	}
end

-- Reclamar case gratis
function CaseSystem.ClaimFreeCase(player: Player): { success: boolean, caseId: string?, error: string? }
	return CaseSystem.OpenCase(player, "FreeCase")
end

-- Obtener contador de pity (para UI)
function CaseSystem.GetPityCounters(player: Player): { Epic: number, Legendary: number, Diamond: number }
	return getPityCounters(player)
end

-- Dar case al jugador (recompensa diaria, etc.)
function CaseSystem.GiveCase(player: Player, caseId: string, amount: number?): boolean
	local profile = DataSystem.GetProfile(player)
	if not profile then return false end

	amount = amount or 1
	profile.cases.owned[caseId] = (profile.cases.owned[caseId] or 0) + amount
	return true
end

return CaseSystem