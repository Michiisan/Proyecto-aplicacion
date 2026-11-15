--[[
	TreadmillSystem - Cintas de correr + Minigame de burbujas
	Burbujas que encogen con multiplicadores 0.3x - 1.5x
	Detección de jugador en cinta para activar animación de correr

	⚡ MODO TEST: Logs de debug activados para ver spawns, clicks, progreso en consola
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local GameConfig = require(script.Parent.Parent.config.GameConfig)
local TreadmillConfig = require(script.Parent.Parent.Parent.Shared.TreadmillConfig)
local DataSystem = require(script.DataSystem)

local TreadmillSystem = {}

-- Estado
local activeBubbles: { [number]: { player: Player, multiplier: number, startTime: number, endTime: number, uiRef: any } } = {}
local bubbleCounter = 0
local playerSessions: { [Player]: { treadmillId: string, perfectStreak: number, sessionStart: number, xpGained: number } } = {}

-- Jugadores actualmente en su cinta personal (para spawn de burbujas)
local playersOnPersonalTreadmill: { [Player]: { belt: Part, config: any, slot: number } } = {}

-- ========== FUNCIONES AUXILIARES ==========

-- Obtener config de cinta equipada
local function getEquippedTreadmillConfig(player: Player): Types.TreadmillConfig?
	local profile = DataSystem.GetProfile(player)
	if not profile then return nil end

	local treadmillId = profile.treadmills.equipped
	if not treadmillId then return nil end

	for _, t in ipairs(TreadmillConfig.treadmills) do
		if t.id == treadmillId then return t end
	end
	return nil
end

-- Seleccionar multiplicador aleatorio ponderado
local function rollBubbleMultiplier(config: Types.TreadmillConfig): number
	local bubbleConfig = config.bubbleConfig
	local weights = bubbleConfig.weights
	local multipliers = bubbleConfig.multipliers

	local total = 0
	for _, w in ipairs(weights) do total += w end

	local roll = math.random() * total
	local cumulative = 0

	for i, w in ipairs(weights) do
		cumulative += w
		if roll <= cumulative then
			return multipliers[i]
		end
	end

	return multipliers[#multipliers]
end

-- Spawnear burbuja para jugador
local function spawnBubbleForPlayer(player: Player)
	local config = getEquippedTreadmillConfig(player)
	if not config then return end

	local bubbleConfig = config.bubbleConfig

	-- Verificar límite de burbujas activas
	local activeCount = 0
	for _, bubble in pairs(activeBubbles) do
		if bubble.player == player then activeCount += 1 end
	end

	if activeCount >= bubbleConfig.maxActiveBubbles then return end

	bubbleCounter += 1
	local bubbleId = bubbleCounter

	local multiplier = rollBubbleMultiplier(config)
	local now = os.clock()
	local endTime = now + bubbleConfig.bubbleLifetime

	-- Color según multiplicador
	local color = TreadmillConfig.bubbleGlobal.multiplierColors[multiplier] or Color3.fromRGB(255, 255, 255)

	activeBubbles[bubbleId] = {
		player = player,
		multiplier = multiplier,
		startTime = now,
		endTime = endTime,
		color = color,
	}

	-- ⚡ DEBUG LOG: Spawn de burbuja
	print(`[TreadmillSystem] 🎈 BURBUJA SPAWN | Player: ${player.Name} | ID: ${bubbleId} | Mult: ${multiplier}x | Lifetime: ${bubbleConfig.bubbleLifetime}s | Active: ${activeCount + 1}/${bubbleConfig.maxActiveBubbles}`)

	-- Notificar al cliente para mostrar burbuja
	local remotes = ReplicatedStorage.Remotes
	local bubbleSpawned = remotes:FindFirstChild("BubbleSpawned")
	if bubbleSpawned then
		(bubbleSpawned :: RemoteEvent):FireClient(player, bubbleId, multiplier, bubbleConfig.bubbleLifetime, color)
	end
end

-- Procesar click en burbuja
function TreadmillSystem.ProcessBubbleClick(player: Player, multiplier: number, isPerfect: boolean): { progressGain: number }
	local profile = DataSystem.GetProfile(player)
	if not profile then return { progressGain = 0 } end

	-- Encontrar la burbuja (validación básica)
	local foundBubble = nil
	for id, bubble in pairs(activeBubbles) do
		if bubble.player == player and math.abs(bubble.multiplier - multiplier) < 0.01 then
			foundBubble = id
			break
		end
	end

	if not foundBubble then
		warn(`[TreadmillSystem] ❌ CLICK INVÁLIDO | Player: ${player.Name} | Mult: ${multiplier}x | Perfect: ${isPerfect} | Burbuja no encontrada/expirada`)
		return { progressGain = 0 } -- Burbuja inválida/ya expirada
	end

	local bubble = activeBubbles[foundBubble]
	activeBubbles[foundBubble] = nil

	-- Calcular ganancia de progreso
	local config = getEquippedTreadmillConfig(player)
	if not config then return { progressGain = 0 } end

	local baseProgress = 10 -- Progreso base por burbuja
	local finalProgress = math.floor(baseProgress * multiplier)

	-- Bonus por perfect
	if isPerfect then
		finalProgress = math.floor(finalProgress * 1.5)
	end

	-- Bonus por racha de perfectos
	local session = playerSessions[player]
	if session then
		if isPerfect then
			session.perfectStreak += 1
			for threshold, bonus in pairs(config.bubbleConfig.perfectStreakBonus or {}) do
				if session.perfectStreak >= threshold then
					finalProgress = math.floor(finalProgress * bonus)
				end
			end
		else
			session.perfectStreak = 0
		end

		session.xpGained += finalProgress
	end

	-- ⚡ DEBUG LOG: Click en burbuja
	local perfectStr = isPerfect and "✨ PERFECT" or "👍 GOOD"
	print(`[TreadmillSystem] ${perfectStr} | Player: ${player.Name} | Mult: ${multiplier}x | BaseProg: ${baseProgress} | FinalProg: ${finalProgress} | Streak: ${session and session.perfectStreak or 0} | TotalSessionXP: ${session and session.xpGained or 0}`)

	-- Aplicar progreso de velocidad
	DataSystem.AddSpeedXP(player, finalProgress)

	-- Efecto en cliente
	local showEffect = ReplicatedStorage.Remotes:FindFirstChild("ShowEffect")
	if showEffect then
		(showEffect :: RemoteEvent):FireClient(player, "BubblePop", {
			multiplier = multiplier,
			isPerfect = isPerfect,
			progressGain = finalProgress,
			color = bubble.color,
		})
	end

	return { progressGain = finalProgress }
end

-- Iniciar sesión en cinta personal
local function startTreadmillSession(player: Player, belt: Part, config: any, slot: number)
	playerSessions[player] = {
		treadmillId = config.id,
		perfectStreak = 0,
		sessionStart = os.clock(),
		xpGained = 0,
	}

	playersOnPersonalTreadmill[player] = { belt = belt, config = config, slot = slot }

	-- ⚡ DEBUG LOG: Inicio de sesión
	print(`[TreadmillSystem] 🏃 INICIO SESIÓN | Player: ${player.Name} | Cinta: ${config.name} (${config.id}) | Slot: ${slot} | XP Mult: ${config.baseXpMultiplier}x | SpawnInterval: ${config.bubbleConfig.spawnInterval}s | MaxBubbles: ${config.bubbleConfig.maxActiveBubbles} | Lifetime: ${config.bubbleConfig.bubbleLifetime}s | PerfectWindow: ${config.bubbleConfig.perfectWindow}s`)

	-- Loop de spawn de burbujas
	task.spawn(function()
		while playerSessions[player] and player.Parent do
			local session = playerSessions[player]
			if not session then break end

			-- Verificar duración máxima de sesión
			if os.clock() - session.sessionStart > TreadmillConfig.speedProgression.sessionDuration then
				print(`[TreadmillSystem] ⏰ SESIÓN EXPIRADA (tiempo máx) | Player: ${player.Name}`)
				break
			end

			-- Verificar XP máximo por sesión
			if session.xpGained >= TreadmillConfig.speedProgression.maxXpPerSession then
				print(`[TreadmillSystem] ⏰ SESIÓN EXPIRADA (XP máx) | Player: ${player.Name} | XP: ${session.xpGained}`)
				break
			end

			spawnBubbleForPlayer(player)
			task.wait(config.bubbleConfig.spawnInterval)
		end
	end)
end

-- Terminar sesión
local function endTreadmillSession(player: Player)
	local session = playerSessions[player]
	if session then
		local duration = os.clock() - session.sessionStart
		print(`[TreadmillSystem] 🛑 FIN SESIÓN | Player: ${player.Name} | Duración: ${math.floor(duration)}s | XP Ganado: ${session.xpGained} | Perfect Streak Final: ${session.perfectStreak}`)
	end

	playerSessions[player] = nil
	playersOnPersonalTreadmill[player] = nil

	-- Limpiar burbujas del jugador
	local cleaned = 0
	for id, bubble in pairs(activeBubbles) do
		if bubble.player == player then
			activeBubbles[id] = nil
			cleaned += 1
		end
	end
	if cleaned > 0 then
		print(`[TreadmillSystem] 🧹 Limpieza burbujas | Player: ${player.Name} | Eliminadas: ${cleaned}`)
	end
end

-- ========== API PÚBLICA ==========

function TreadmillSystem.Initialize()
	print("[TreadmillSystem] Inicializando...")

	-- RemoteEvents para cliente
	local remotes = ReplicatedStorage:WaitForChild("Remotes")

	-- Cliente notifica que empezó a correr en su cinta
	local startSession = Instance.new("RemoteEvent")
	startSession.Name = "StartTreadmillSession"
	startSession.Parent = remotes

	startSession.OnServerEvent:Connect(function(player: Player, slot: number)
		local profile = DataSystem.GetProfile(player)
		if not profile then return end

		-- Verificar que el slot pertenece al jugador
		local sectorSystem = require(script.SectorSystem)
		local playerSlots = sectorSystem.GetPlayerSlots()
		if playerSlots[player.UserId] ~= slot then
			return
		end

		-- Obtener cinta equipada
		local equippedTmId = profile.treadmills.equipped or "treadmill_basic"
		local tmConfig = nil
		for _, t in ipairs(TreadmillConfig.treadmills) do
			if t.id == equippedTmId then
				tmConfig = t
				break
			end
		end
		if not tmConfig then tmConfig = TreadmillConfig.treadmills[1] end

		if not profile.treadmills.owned[equippedTmId] then
			local notify = remotes:FindFirstChild("Notify")
			if notify then (notify :: RemoteEvent):FireClient(player, "No posees esta cinta", "Error") end
			return
		end

		-- Obtener la banda de la cinta del slot
		local slotData = sectorSystem.GetSlotData and sectorSystem.GetSlotData(slot)
		if slotData and slotData.treadmillModel then
			local belt = slotData.treadmillModel:FindFirstChild("BandaCinta")
			if belt then
				startTreadmillSession(player, belt, tmConfig, slot)

				-- Notificar cliente para activar animación de correr
				local treadmillUpdate = remotes:FindFirstChild("TreadmillUpdate")
				if treadmillUpdate then
					(treadmillUpdate :: RemoteEvent):FireClient(player, { sessionStart = true, treadmillId = tmConfig.id, beltColor = tmConfig.beltColor })
				end

				local notify = remotes:FindFirstChild("Notify")
				if notify then
					(notify :: RemoteEvent):FireClient(player, `Entrenando en ${tmConfig.name} (x${tmConfig.baseXpMultiplier} XP)`, "Success")
				end
			end
		end
	end)

	-- Cliente notifica que salió de la cinta
	local endSession = Instance.new("RemoteEvent")
	endSession.Name = "EndTreadmillSession"
	endSession.Parent = remotes

	endSession.OnServerEvent:Connect(function(player: Player)
		endTreadmillSession(player)

		-- Notificar cliente para parar animación
		local treadmillUpdate = remotes:FindFirstChild("TreadmillUpdate")
		if treadmillUpdate then
			(treadmillUpdate :: RemoteEvent):FireClient(player, { sessionEnd = true })
		end
	end)

	-- Click en burbuja (RemoteFunction para validación)
	local bubbleClick = Instance.new("RemoteFunction")
	bubbleClick.Name = "BubbleClicked"
	bubbleClick.Parent = remotes

	bubbleClick.OnServerInvoke = function(player: Player, multiplier: number, isPerfect: boolean)
		return TreadmillSystem.ProcessBubbleClick(player, multiplier, isPerfect)
	end

	print("[TreadmillSystem] Listo")
end

function TreadmillSystem.Update(dt: number)
	-- Actualizar burbujas (expirar las viejas)
	local now = os.clock()
	for id, bubble in pairs(activeBubbles) do
		if now >= bubble.endTime then
			activeBubbles[id] = nil

			-- ⚡ DEBUG LOG: Burbuja expirada (miss)
			print(`[TreadmillSystem] 💨 BURBUJA EXPIRADA (MISS) | Player: ${bubble.player.Name} | ID: ${id} | Mult: ${bubble.multiplier}x`)

			-- Notificar cliente que burbuja expiró
			local showEffect = ReplicatedStorage.Remotes:FindFirstChild("ShowEffect")
			if showEffect then
				(showEffect :: RemoteEvent):FireClient(bubble.player, "BubbleExpired", { bubbleId = id })
			end

			-- Penalty por miss
			local config = getEquippedTreadmillConfig(bubble.player)
			if config then
				local penalty = config.bubbleConfig.missPenalty
				if penalty > 0 then
					DataSystem.IncrementValue(bubble.player, "speedProgress", -penalty)
					warn(`[TreadmillSystem] ⚠️ PENALTY MISS | Player: ${bubble.player.Name} | -${penalty} progreso`)
				end
			end
		end
	end
end

function TreadmillSystem.SlowUpdate()
	-- Verificar sesiones abandonadas
	for player, session in pairs(playerSessions) do
		if not player.Parent then
			playerSessions[player] = nil
			playersOnPersonalTreadmill[player] = nil
		end
	end
end

-- Obtener estado de sesión actual
function TreadmillSystem.GetSessionState(player: Player)
	return playerSessions[player]
end

-- Obtener burbujas activas para un jugador
function TreadmillSystem.GetActiveBubbles(player: Player): { [number]: any }
	local result = {}
	for id, bubble in pairs(activeBubbles) do
		if bubble.player == player then
			result[id] = bubble
		end
	end
	return result
end

-- Verificar si jugador está en su cinta
function TreadmillSystem.IsPlayerOnTreadmill(player: Player): boolean
	return playersOnPersonalTreadmill[player] ~= nil
end

-- Obtener info de cinta del jugador
function TreadmillSystem.GetPlayerTreadmillInfo(player: Player): { belt: Part, config: any, slot: number }?
	return playersOnPersonalTreadmill[player]
end

return TreadmillSystem