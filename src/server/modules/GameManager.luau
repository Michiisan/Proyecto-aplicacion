-- GameManager.luau - Gestor principal del ciclo de vida del juego
-- Coordina inicio, parada, reinicio y estados del juego

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Systems = require(script.Parent.Systems)
local Config = require(ReplicatedStorage.Shared.Config)

local GameManager = {}
GameManager.__index = GameManager

-- Estado del juego
export type GameState = "stopped" | "starting" | "running" | "stopping"
GameManager.state: GameState = "stopped"
GameManager._heartbeatConnection: RBXScriptConnection? = nil

-- ========== CICLO DE VIDA ==========
function GameManager.start(): ()
	if GameManager.state ~= "stopped" then
		warn("[GameManager] El juego ya está en estado: " .. GameManager.state)
		return
	end

	GameManager.state = "starting"
	print("[GameManager] Iniciando juego...")

	-- Construir mundo
	Systems.WorldBuilder.build()

	-- Inicializar sistemas
	Systems.PlayerManager.initialize()
	Systems.TrainingSystem.initialize()
	Systems.SectorSystem.initialize()
	Systems.PoliceSystem.initialize()
	Systems.LootSystem.initialize()

	-- Heartbeat para sistemas que necesiten update por frame
	GameManager._heartbeatConnection = RunService.Heartbeat:Connect(function(deltaTime)
		GameManager._onHeartbeat(deltaTime)
	end)

	GameManager.state = "running"
	print("[GameManager] Juego iniciado correctamente")
end

function GameManager.stop(): ()
	if GameManager.state == "stopped" then
		return
	end

	GameManager.state = "stopping"
	print("[GameManager] Deteniendo juego...")

	-- Detener heartbeat
	if GameManager._heartbeatConnection then
		GameManager._heartbeatConnection:Disconnect()
		GameManager._heartbeatConnection = nil
	end

	-- Limpiar sistemas (en orden inverso)
	Systems.LootSystem.cleanup()
	Systems.PoliceSystem.cleanup()
	Systems.SectorSystem.cleanup()
	Systems.TrainingSystem.cleanup()
	-- PlayerManager no necesita cleanup explícito (se limpia con PlayerRemoving)
	Systems.WorldBuilder.cleanup()

	GameManager.state = "stopped"
	print("[GameManager] Juego detenido")
end

function GameManager.restart(): ()
	GameManager.stop()
	task.wait(1)
	GameManager.start()
end

function GameManager._onHeartbeat(deltaTime: number): ()
	-- Aquí se pueden añadir updates por frame si algún sistema lo necesita
	-- Por ahora la mayoría usa task.spawn loops internos
end

-- ========== ESTADO Y DEBUG ==========
function GameManager.getState(): GameState
	return GameManager.state
end

function GameManager.isRunning(): boolean
	return GameManager.state == "running"
end

function GameManager.getStats(): { [string]: any }
	return {
		state = GameManager.state,
		playerCount = #game:GetService("Players"):GetPlayers(),
		activePatrols = #Systems.PoliceSystem.getActivePatrols(),
		activeChasers = #Systems.PoliceSystem.getActiveChasers(),
		playersTraining = #Systems.TrainingSystem.getPlayersInTraining(),
		playersWithLoot = #Systems.PlayerManager.getPlayersWithLoot(),
	}
end

-- ========== COMANDOS DE ADMIN ==========
function GameManager.resetPlayer(player: Player): ()
	Systems.PlayerManager.respawnPlayer(player)
end

function GameManager.giveSpeed(player: Player, amount: number): ()
	local current = Systems.PlayerManager.getSpeed(player)
	Systems.PlayerManager.updatePlayerSpeed(player, current + amount)
end

function GameManager.giveMoney(player: Player, amount: number): ()
	Systems.PlayerManager.addMoney(player, amount)
end

function GameManager.setMaxSpeed(player: Player): ()
	Systems.PlayerManager.updatePlayerSpeed(player, Config.General.MAX_SPEED)
end

-- Auto-iniciar en servidor (opcional, descomenta si quieres auto-start)
-- if RunService:IsServer() then
-- 	task.spawn(GameManager.start)
-- end

return GameManager