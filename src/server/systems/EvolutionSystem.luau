--[[
	EvolutionSystem - Estelas (Trails) y Mascotas (Pets)
	Multiplicadores, efectos visuales, habilidades especiales
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local EvolutionConfig = require(script.Parent.Parent.Parent.Shared.EvolutionConfig)
local Validation = require(script.Parent.Parent.Parent.Shared.Validation)
local GameConfig = require(script.Parent.Parent.config.GameConfig)

-- Lazy require para evitar dependencia circular
local function getDataSystem()
	return require(script.Parent.DataSystem)
end

local EvolutionSystem = {}

-- Estado
local activePets: { [Player]: Model } = {}
local activeTrails: { [Player]: { trail: Trail, attachment0: Attachment, attachment1: Attachment } } = {}
local petAbilityCooldowns: { [Player]: { [string]: number } } = {}

-- Validar nombre de habilidad
local VALID_ABILITIES = {
	["findCoins"] = true,
	["revealCaseRarity"] = true,
	["silentRob"] = true,
	["speedBurst"] = true,
	["protectLoot"] = true,
	["scoutPolice"] = true,
	["doubleMoney"] = true,
	["reviveSpeed"] = true,
	["hackTreadmill"] = true,
	["tricksterLuck"] = true,
	["voidWalk"] = true,
	["cosmicDominance"] = true,
}

local function isValidAbility(ability: string): boolean
	return VALID_ABILITIES[ability] == true
end

-- ========== FUNCIONES AUXILIARES ==========

-- Aplicar estela al personaje
local function applyTrail(player: Player, trailId: string?)
	local character = player.Character
	if not character then
		return
	end

	-- Remover estela anterior
	if activeTrails[player] then
		activeTrails[player].trail:Destroy()
		activeTrails[player].attachment0:Destroy()
		activeTrails[player].attachment1:Destroy()
		activeTrails[player] = nil
	end

	if not trailId then
		return
	end

	-- Buscar config
	local config: Types.TrailConfig?
	for _, t in ipairs(EvolutionConfig.trails) do
		if t.id == trailId then
			config = t
			break
		end
	end

	if not config then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then
		return
	end

	-- Crear attachments para la estela
	local attachment0 = Instance.new("Attachment")
	attachment0.Name = "TrailAttachment0"
	attachment0.Position = Vector3.new(0, 2, 1)
	attachment0.Parent = rootPart

	local attachment1 = Instance.new("Attachment")
	attachment1.Name = "TrailAttachment1"
	attachment1.Position = Vector3.new(0, -2, 1)
	attachment1.Parent = rootPart

	-- Crear Trail
	local trail = Instance.new("Trail")
	trail.Name = "EquippedTrail"
	trail.Attachment0 = attachment0
	trail.Attachment1 = attachment1
	trail.Color = ColorSequence.new(config.color)
	trail.Lifetime = 0.5
	trail.MinLength = 0.1
	trail.MaxLength = 10
	trail.WidthScale = NumberSequence.new(1)
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	trail.LightEmission = 0.5
	trail.LightInfluence = 0
	trail.Parent = rootPart

	-- Textura si tiene
	if config.textureAssetId and config.textureAssetId > 0 then
		trail.Texture = `rbxassetid://${config.textureAssetId}`
		trail.TextureMode = Enum.TextureMode.Stretch
		trail.TextureLength = 2
	end

	activeTrails[player] = { trail = trail, attachment0 = attachment0, attachment1 = attachment1 }
end

-- Spawn mascota siguiendo al jugador
local function spawnPet(player: Player, petId: string?)
	local character = player.Character
	if not character then
		return
	end

	-- Remover mascota anterior
	if activePets[player] then
		activePets[player]:Destroy()
		activePets[player] = nil
	end

	if not petId then
		return
	end

	-- Buscar config
	local config: Types.PetConfig?
	for _, p in ipairs(EvolutionConfig.pets) do
		if p.id == petId then
			config = p
			break
		end
	end

	if not config then
		return
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return
	end

	-- Crear modelo de mascota (placeholder: parte simple)
	local petModel = Instance.new("Model")
	petModel.Name = "EquippedPet"

	local petRoot = Instance.new("Part")
	petRoot.Name = "HumanoidRootPart"
	petRoot.Size = Vector3.new(2, 2, 2) * config.scale
	petRoot.Shape = Enum.PartType.Ball
	petRoot.Color = Constants.RARITY_COLORS[config.rarity]
	petRoot.Material = Enum.Material.Neon
	petRoot.Anchored = false
	petRoot.CanCollide = false
	petRoot.Massless = true
	petRoot.CFrame = rootPart.CFrame * CFrame.new(config.followOffset)
	petRoot.Parent = petModel

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = petModel
	humanoid.WalkSpeed = 50
	humanoid.JumpPower = 0
	humanoid.PlatformStand = true

	petModel.PrimaryPart = petRoot
	petModel.Parent = workspace

	-- Seguir al jugador
	task.spawn(function()
		while petModel.Parent and player.Parent and character.Parent do
			local targetCFrame = rootPart.CFrame * CFrame.new(config.followOffset)
			petRoot.CFrame = petRoot.CFrame:Lerp(targetCFrame, 0.15)
			task.wait(0.03)
		end

		if petModel.Parent then
			petModel:Destroy()
		end
		activePets[player] = nil
	end)

	activePets[player] = petModel
end

-- Limpiar atributos de habilidades al salir el jugador
local function cleanupPetAbilityAttributes(player: Player)
	local attributesToClear = {
		"SilentRobActive",
		"PetProtection",
		"DoubleMoneyChance",
		"TreadmillHack",
		"GuaranteedRarityUp",
		"CosmicDominance",
	}
	for _, attr in ipairs(attributesToClear) do
		player:SetAttribute(attr, nil)
	end
end

-- Activar habilidad especial de mascota
local function activatePetAbility(player: Player, ability: string): (boolean, string?)
	-- Validación de entrada
	if not isValidAbility(ability) then
		warn(`[activatePetAbility] Habilidad inválida para ${player.Name}: ${ability}`)
		return false, "Habilidad inválida"
	end

	local profile = getDataSystem().GetProfile(player)
	if not profile or not profile.evolutions.equippedPet then
		return false, "No tienes mascota equipada"
	end

	local config: Types.PetConfig?
	for _, p in ipairs(EvolutionConfig.pets) do
		if p.id == profile.evolutions.equippedPet then
			config = p
			break
		end
	end

	if not config or config.specialAbility ~= ability then
		return false, "Tu mascota no tiene esta habilidad"
	end

	-- Cooldown
	local now = os.time()
	local cooldowns = petAbilityCooldowns[player] or {}
	local lastUse = cooldowns[ability] or 0

	local cooldownTime = 60 -- default 1 min
	if ability == "tricksterLuck" then
		cooldownTime = 3600
	end -- 1 hora
	if ability == "cosmicDominance" then
		cooldownTime = 86400
	end -- 1 día
	if ability == "voidWalk" then
		cooldownTime = 1800
	end -- 30 min

	if now - lastUse < cooldownTime then
		return false, `Habilidad en cooldown: ${Utils.formatTime(cooldownTime - (now - lastUse))}`
	end

	cooldowns[ability] = now
	petAbilityCooldowns[player] = cooldowns

	-- Ejecutar habilidad con validaciones y limpieza segura
	if ability == "findCoins" then
		local amount = math.random(50, 200)
		-- Anti-cheat: limitar cantidad
		amount = math.min(amount, GameConfig.MAX_MONEY_PER_TRANSACTION)
		getDataSystem().AddMoney(player, amount, "PetAbility")
	elseif ability == "revealCaseRarity" then
		-- Se maneja en cliente/UI
	elseif ability == "silentRob" then
		-- Reducir chance de policía (se maneja en SectorSystem)
		player:SetAttribute("SilentRobActive", true)
		task.delay(30, function()
			if player and player.Parent then
				player:SetAttribute("SilentRobActive", nil)
			end
		end)
	elseif ability == "speedBurst" then
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			local originalSpeed = hum.WalkSpeed
			-- Anti-cheat: limitar multiplicador
			hum.WalkSpeed = math.floor(math.min(originalSpeed * 1.5, GameConfig.MAX_SPEED))
			task.delay(10, function()
				if hum and hum.Parent and player and player.Parent then
					hum.WalkSpeed = originalSpeed
				end
			end)
		end
	elseif ability == "protectLoot" then
		player:SetAttribute("PetProtection", true)
		task.delay(300, function()
			if player and player.Parent then
				player:SetAttribute("PetProtection", nil)
			end
		end)
	elseif ability == "scoutPolice" then
		-- Marcar policías en minimapa (cliente)
		local showEffect = ReplicatedStorage.Remotes:FindFirstChild("ShowEffect")
		if showEffect then
			(showEffect :: RemoteEvent):FireClient(player, "ScoutPolice", { duration = 30 })
		end
	elseif ability == "doubleMoney" then
		player:SetAttribute("DoubleMoneyChance", true)
		task.delay(300, function()
			if player and player.Parent then
				player:SetAttribute("DoubleMoneyChance", nil)
			end
		end)
	elseif ability == "reviveSpeed" then
		getDataSystem().AddSpeedXP(player, 500)
	elseif ability == "hackTreadmill" then
		player:SetAttribute("TreadmillHack", true)
		task.delay(120, function()
			if player and player.Parent then
				player:SetAttribute("TreadmillHack", nil)
			end
		end)
	elseif ability == "tricksterLuck" then
		player:SetAttribute("GuaranteedRarityUp", true)
		-- Se consume al abrir próxima case (no hay timeout, se limpia en OpenCase)
	elseif ability == "voidWalk" then
		local char = player.Character
		if char then
			-- Validar posición segura
			local safePos = CFrame.new(0, 12, 45)
			char:PivotTo(safePos)
		end
	elseif ability == "cosmicDominance" then
		player:SetAttribute("CosmicDominance", true)
		task.delay(30, function()
			if player and player.Parent then
				player:SetAttribute("CosmicDominance", nil)
			end
		end)
	end

	return true, nil
end

-- ========== API PÚBLICA ==========

function EvolutionSystem.Initialize()
	print("[EvolutionSystem] Inicializando...")

	-- Limpiar atributos de habilidades al salir el jugador
	Players.PlayerRemoving:Connect(function(player)
		cleanupPetAbilityAttributes(player)
		-- Limpiar cooldowns
		petAbilityCooldowns[player] = nil
	end)

	-- Re-aplicar estelas y mascotas al spawnear
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			task.wait(1)
			local profile = getDataSystem().GetProfile(player)
			if profile then
				if profile.evolutions.equippedTrail then
					applyTrail(player, profile.evolutions.equippedTrail)
				end
				if profile.evolutions.equippedPet then
					spawnPet(player, profile.evolutions.equippedPet)
				end
			end
		end)
	end)

	-- Para jugadores ya en juego
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			task.wait(0.5)
			local profile = getDataSystem().GetProfile(player)
			if profile then
				if profile.evolutions.equippedTrail then
					applyTrail(player, profile.evolutions.equippedTrail)
				end
				if profile.evolutions.equippedPet then
					spawnPet(player, profile.evolutions.equippedPet)
				end
			end
		end
	end

	print("[EvolutionSystem] Listo")
end

function EvolutionSystem.Update(dt: number)
	-- Las mascotas se actualizan en su propio thread
end

function EvolutionSystem.SlowUpdate()
	-- Limpiar referencias rotas
	for player, petModel in pairs(activePets) do
		if not petModel.Parent or not player.Parent then
			activePets[player] = nil
		end
	end

	for player, trailData in pairs(activeTrails) do
		if not trailData.trail.Parent or not player.Parent then
			activeTrails[player] = nil
		end
	end
end

-- Equipar/des-equipar trail (llamado desde DataSystem)
function EvolutionSystem.OnTrailEquipped(player: Player, trailId: string?)
	applyTrail(player, trailId)
end

function EvolutionSystem.OnPetEquipped(player: Player, petId: string?)
	spawnPet(player, petId)
end

-- Activar habilidad de mascota (RemoteEvent desde cliente)
function EvolutionSystem.ActivateAbility(player: Player, ability: string): { success: boolean, error: string? }
	-- Validación de entrada
	if not isValidAbility(ability) then
		warn(`[ActivateAbility] Habilidad inválida para ${player.Name}: ${ability}`)
		return { success = false, error = "Habilidad inválida" }
	end

	local ok, err = activatePetAbility(player, ability)
	return { success = ok, error = err }
end

-- Obtener multiplicadores actuales
function EvolutionSystem.GetMultipliers(player: Player): { speed: number, money: number, luck: number }
	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return { speed = 1, money = 1, luck = 1 }
	end

	return {
		speed = profile.evolutions.speedMultiplier,
		money = profile.evolutions.moneyMultiplier,
		luck = profile.evolutions.luckMultiplier,
	}
end

return EvolutionSystem
