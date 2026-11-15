-- PlayerManager.luau - Gestión completa del ciclo de vida del jugador
-- Responsabilidad única: stats, spawning, atributos, sincronización

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Utils = require(ReplicatedStorage.Shared.Utils)

local PlayerManager = {}
PlayerManager.__index = PlayerManager

-- Estado interno
local playerStates: { [Player]: PlayerManager.PlayerState } = {}

-- ========== TIPOS LOCALES ==========
export type PlayerState = {
	player: Player,
	speed: number,
	level: number,
	money: number,
	isTraining: boolean,
	trainingProgress: number,
	carryingLoot: boolean,
	lootValue: number,
	policeActive: boolean,
	character: Model?,
	humanoid: Humanoid?,
	rootPart: Part?,
	leaderstats: Folder?,
}

-- ========== INICIALIZACIÓN ==========
function PlayerManager.initialize(): ()
	Players.PlayerAdded:Connect(PlayerManager._onPlayerAdded)
	Players.PlayerRemoving:Connect(PlayerManager._onPlayerRemoving)

	-- Jugadores ya existentes
	for _, player in ipairs(Players:GetPlayers()) do
		PlayerManager._onPlayerAdded(player)
	end

	print("[PlayerManager] Inicializado")
end

function PlayerManager._onPlayerAdded(player: Player): ()
	PlayerManager.setupPlayer(player)
end

function PlayerManager._onPlayerRemoving(player: Player): ()
	playerStates[player] = nil
end

-- ========== SETUP DEL JUGADOR ==========
function PlayerManager.setupPlayer(player: Player): ()
	-- Crear leaderstats
	local stats = Utils.createInstance("Folder", {
		Name = "leaderstats",
		Parent = player,
	})

	local speedStat = Utils.createInstance("IntValue", {
		Name = Config.Player.LEADERSTATS.SPEED.name,
		Value = Config.Player.LEADERSTATS.SPEED.default,
		Parent = stats,
	})

	local levelStat = Utils.createInstance("IntValue", {
		Name = Config.Player.LEADERSTATS.LEVEL.name,
		Value = Config.Player.LEADERSTATS.LEVEL.default,
		Parent = stats,
	})

	local moneyStat = Utils.createInstance("IntValue", {
		Name = Config.Player.LEADERSTATS.MONEY.name,
		Value = Config.Player.LEADERSTATS.MONEY.default,
		Parent = stats,
	})

	-- Estado inicial
	local state: PlayerState = {
		player = player,
		speed = Config.Player.LEADERSTATS.SPEED.default,
		level = Config.Player.LEADERSTATS.LEVEL.default,
		money = Config.Player.LEADERSTATS.MONEY.default,
		isTraining = false,
		trainingProgress = 0,
		carryingLoot = false,
		lootValue = 0,
		policeActive = false,
		character = nil,
		humanoid = nil,
		rootPart = nil,
		leaderstats = stats,
	}

	playerStates[player] = state

	-- Atributos del jugador
	Utils.setAttributes(player, {
		[Config.Loot.ATTRIBUTES.CARRYING] = false,
		[Config.Loot.ATTRIBUTES.VALUE] = 0,
		[Config.Loot.ATTRIBUTES.POLICE_ACTIVE] = false,
		[Config.Loot.ATTRIBUTES.TRAINING] = false,
		[Config.Loot.ATTRIBUTES.PROGRESS] = 0,
	})

	-- Evento de personaje
	player.CharacterAdded:Connect(function(character)
		PlayerManager._onCharacterAdded(player, character)
	end)

	-- Personaje existente
	if player.Character then
		task.spawn(function()
			PlayerManager._onCharacterAdded(player, player.Character)
		end)
	end
end

function PlayerManager._onCharacterAdded(player: Player, character: Model): ()
	local state = playerStates[player]
	if not state then return end

	local humanoid = character:WaitForChild("Humanoid")
	local rootPart = character:WaitForChild("HumanoidRootPart")

	-- Actualizar estado
	state.character = character
	state.humanoid = humanoid
	state.rootPart = rootPart

	-- Sincronizar velocidad
	if Config.Player.WALK_SPEED_SYNC then
		humanoid.WalkSpeed = state.speed
	end

	-- Spawn en posición inicial
	task.wait(Config.Player.SPAWN_DELAY)
	character:PivotTo(CFrame.new(Config.General.START_POSITION))

	print(`[PlayerManager] {player.Name} spawneado`)
end

-- ========== GETTERS ==========
function PlayerManager.getPlayerState(player: Player): PlayerState?
	return playerStates[player]
end

function PlayerManager.getSpeed(player: Player): number
	local state = playerStates[player]
	return state and state.speed or Config.Player.LEADERSTATS.SPEED.default
end

function PlayerManager.getLevel(player: Player): number
	local state = playerStates[player]
	return state and state.level or Config.Player.LEADERSTATS.LEVEL.default
end

function PlayerManager.getMoney(player: Player): number
	local state = playerStates[player]
	return state and state.money or 0
end

function PlayerManager.isTraining(player: Player): boolean
	local state = playerStates[player]
	return state and state.isTraining or false
end

function PlayerManager.isCarryingLoot(player: Player): boolean
	local state = playerStates[player]
	return state and state.carryingLoot or false
end

function PlayerManager.getLootValue(player: Player): number
	local state = playerStates[player]
	return state and state.lootValue or 0
end

function PlayerManager.isPoliceActive(player: Player): boolean
	local state = playerStates[player]
	return state and state.policeActive or false
end

-- ========== SETTERS / ACCIONES ==========
function PlayerManager.updatePlayerSpeed(player: Player, newSpeed: number): ()
	local state = playerStates[player]
	if not state then return end

	state.speed = math.min(newSpeed, Config.General.MAX_SPEED)

	-- Actualizar leaderstat
	if state.leaderstats then
		local speedStat = state.leaderstats:FindFirstChild(Config.Player.LEADERSTATS.SPEED.name)
		if speedStat then
			speedStat.Value = state.speed
		end
	end

	-- Sincronizar con humanoid
	if state.humanoid and Config.Player.WALK_SPEED_SYNC then
		state.humanoid.WalkSpeed = state.speed
	end
end

function PlayerManager.levelUp(player: Player): (number, number)
	local state = playerStates[player]
	if not state then return state.level, state.speed end

	state.level += 1
	state.speed = math.min(state.speed + Config.Training.SPEED_GAIN_PER_LEVEL, Config.General.MAX_SPEED)

	-- Actualizar leaderstats
	if state.leaderstats then
		local levelStat = state.leaderstats:FindFirstChild(Config.Player.LEADERSTATS.LEVEL.name)
		local speedStat = state.leaderstats:FindFirstChild(Config.Player.LEADERSTATS.SPEED.name)
		if levelStat then levelStat.Value = state.level end
		if speedStat then speedStat.Value = state.speed end
	end

	-- Sincronizar humanoid
	if state.humanoid and Config.Player.WALK_SPEED_SYNC then
		state.humanoid.WalkSpeed = state.speed
	end

	return state.level, state.speed
end

function PlayerManager.addMoney(player: Player, amount: number): ()
	local state = playerStates[player]
	if not state then return end

	state.money += amount

	if state.leaderstats then
		local moneyStat = state.leaderstats:FindFirstChild(Config.Player.LEADERSTATS.MONEY.name)
		if moneyStat then
			moneyStat.Value = state.money
		end
	end
end

function PlayerManager.setTraining(player: Player, isTraining: boolean): ()
	local state = playerStates[player]
	if not state then return end

	state.isTraining = isTraining
	player:SetAttribute(Config.Loot.ATTRIBUTES.TRAINING, isTraining)

	if not isTraining then
		state.trainingProgress = 0
		player:SetAttribute(Config.Loot.ATTRIBUTES.PROGRESS, 0)
	end
end

function PlayerManager.updateTrainingProgress(player: Player, progress: number): ()
	local state = playerStates[player]
	if not state then return end

	state.trainingProgress = progress
	player:SetAttribute(Config.Loot.ATTRIBUTES.PROGRESS, progress)
end

function PlayerManager.pickupLoot(player: Player, value: number, color: Color3): ()
	local state = playerStates[player]
	if not state then return end

	state.carryingLoot = true
	state.lootValue = value
	state.policeActive = true

	player:SetAttribute(Config.Loot.ATTRIBUTES.CARRYING, true)
	player:SetAttribute(Config.Loot.ATTRIBUTES.VALUE, value)
	player:SetAttribute(Config.Loot.ATTRIBUTES.POLICE_ACTIVE, true)
end

function PlayerManager.clearLoot(player: Player): ()
	local state = playerStates[player]
	if not state then return end

	state.carryingLoot = false
	state.lootValue = 0
	state.policeActive = false

	player:SetAttribute(Config.Loot.ATTRIBUTES.CARRYING, false)
	player:SetAttribute(Config.Loot.ATTRIBUTES.VALUE, 0)
	player:SetAttribute(Config.Loot.ATTRIBUTES.POLICE_ACTIVE, false)
end

function PlayerManager.deliverLoot(player: Player): number
	local state = playerStates[player]
	if not state or not state.carryingLoot then return 0 end

	local value = state.lootValue
	PlayerManager.addMoney(player, value)
	PlayerManager.clearLoot(player)
	return value
end

function PlayerManager.respawnPlayer(player: Player): ()
	local state = playerStates[player]
	if not state or not state.character then return end

	PlayerManager.clearLoot(player)
	PlayerManager.setTraining(player, false)

	state.character:PivotTo(CFrame.new(Config.General.START_POSITION))
end

-- ========== UTILIDADES ==========
function PlayerManager.getAllPlayers(): { Player }
	local result = {}
	for player, _ in pairs(playerStates) do
		table.insert(result, player)
	end
	return result
end

function PlayerManager.getPlayersInTraining(): { Player }
	local result = {}
	for player, state in pairs(playerStates) do
		if state.isTraining then
			table.insert(result, player)
		end
	end
	return result
end

function PlayerManager.getPlayersWithLoot(): { Player }
	local result = {}
	for player, state in pairs(playerStates) do
		if state.carryingLoot then
			table.insert(result, player)
		end
	end
	return result
end

return PlayerManager