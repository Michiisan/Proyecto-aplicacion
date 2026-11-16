--[[
	TreadmillSystem v3 - Cintas de correr por jugador
	- Spawn automático en slot al unirse
	- Billboard de upgrade al lado (click para mejorar = +velocidad)
	- Animación de entrada al subirse
	- Minigame: números en círculo (apretar = +velocidad permanente)
	- Upgrade de cinta = bonus velocidad permanente
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local TreadmillConfig = require(script.Parent.Parent.Parent.Shared.TreadmillConfig)
local Validation = require(script.Parent.Parent.Parent.Shared.Validation)
local RateLimiter = require(script.Parent.Parent.Parent.Shared.RateLimiter)
local GameConfig = require(script.Parent.Parent.config.GameConfig)

-- Lazy require para evitar dependencia circular
local function getDataSystem()
	return require(script.DataSystem)
end
local function getSectorSystem()
	return require(script.SectorSystem)
end

local TreadmillSystem = {}

-- ========== ESTADO ==========
export type ExerciseMode = string -- "walk" | "run" | "sprint" | "endurance" | "hiit"

export type TreadmillSession = {
	player: Player,
	treadmillId: string,
	config: Types.TreadmillConfig,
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
	numberCircle: Types.NumberCircleSession?,
	-- v3: upgrade level
	upgradeLevel: number,
	-- v4: sistema de burbujas flotantes
	bubbleSystem: {
		nextBubbleTime: number,
		activeBubbles: {
			[number]: { id: number, multiplier: number, spawnTime: number, endTime: number, clicked: boolean },
		},
		bubbleIdCounter: number,
		speedGainPerSecond: number,
	}?,
}

local activeSessions: { [Player]: TreadmillSession } = {}
local numberCirclePrompts: { [Player]: { prompt: ProximityPrompt, connection: RBXScriptConnection } } = {}

-- Forward declarations for local functions
local finishNumberCircleMinigame: (session: TreadmillSession) -> ()
local fireNumberCircleStart: (player: Player, config: Types.NumberCircleMinigameConfig) -> ()
local fireNumberCircleSequence: (player: Player, sequence: { number }, displayTime: number) -> ()
local fireNumberCircleFeedback: (player: Player, correct: boolean, number: number, speedGain: number, perfectRound: boolean?) -> ()
local fireNumberCircleEnd: (player: Player, summary: { [string]: any }) -> ()
local applySpeedGain: (player: Player, amount: number) -> ()
local generateNumberSequence: (maxNumber: number, length: number) -> { number }
local processNumberCircleInput: (session: TreadmillSession, pressedNumber: number) -> boolean

-- ========== SECURITY WRAPPERS (local) ==========
local function secureInvokeLocal(actionName: string, validator: (Player, ...any) -> (boolean, string?, ...any), handler: (Player, ...any) -> any)
	return function(player: Player, ...: any)
		-- Rate limiting
		if not RateLimiter.CheckRateLimit(player, actionName) then
			warn(`[RateLimit] {player.Name} excedió límite en {actionName}`)
			return { success = false, error = "Demasiadas solicitudes. Intenta de nuevo más tarde." }
		end

		-- Validación de argumentos
		local valid, err, ...validatedArgs = validator(player, ...)
		if not valid then
			warn(`[Validation] {player.Name} falló validación en {actionName}: {err}`)
			return { success = false, error = err or "Argumentos inválidos" }
		end

		-- Ejecutar handler con argumentos validados
		return handler(player, ...validatedArgs)
	end
end

local function secureEventLocal(actionName: string, validator: (Player, ...any) -> (boolean, string?, ...any), handler: (Player, ...any) -> ())
	return function(player: Player, ...: any)
		-- Rate limiting
		if not RateLimiter.CheckRateLimit(player, actionName) then
			warn(`[RateLimit] {player.Name} excedió límite en {actionName}`)
			return
		end

		-- Validación de argumentos
		local valid, err, ...validatedArgs = validator(player, ...)
		if not valid then
			warn(`[Validation] {player.Name} falló validación en {actionName}: {err}`)
			return
		end

		-- Ejecutar handler con argumentos validados
		handler(player, ...validatedArgs)
	end
end

-- Configuración de modos de ejercicio (legacy compat)
local EXERCISE_MODES: {
	[ExerciseMode]: {
		name: string,
		baseXPPerSec: number,
		speedMultiplier: number,
		rhythmInterval: number,
		perfectWindow: number,
		goodWindow: number,
		missPenalty: number,
		maxDuration: number,
		unlockLevel: number,
	},
} =
	{
		walk = {
			name = "Caminar",
			baseXPPerSec = 8,
			speedMultiplier = 1.0,
			rhythmInterval = 3.0,
			perfectWindow = 0.8,
			goodWindow = 1.5,
			missPenalty = 2,
			maxDuration = 300,
			unlockLevel = 1,
		},
		run = {
			name = "Correr",
			baseXPPerSec = 15,
			speedMultiplier = 1.5,
			rhythmInterval = 2.0,
			perfectWindow = 0.6,
			goodWindow = 1.2,
			missPenalty = 5,
			maxDuration = 180,
			unlockLevel = 10,
		},
		sprint = {
			name = "Sprint",
			baseXPPerSec = 30,
			speedMultiplier = 2.5,
			rhythmInterval = 1.0,
			perfectWindow = 0.4,
			goodWindow = 0.8,
			missPenalty = 10,
			maxDuration = 60,
			unlockLevel = 25,
		},
		endurance = {
			name = "Resistencia",
			baseXPPerSec = 12,
			speedMultiplier = 1.2,
			rhythmInterval = 4.0,
			perfectWindow = 1.0,
			goodWindow = 2.0,
			missPenalty = 1,
			maxDuration = 600,
			unlockLevel = 40,
		},
		hiit = {
			name = "HIIT",
			baseXPPerSec = 25,
			speedMultiplier = 2.0,
			rhythmInterval = 1.5,
			perfectWindow = 0.5,
			goodWindow = 1.0,
			missPenalty = 8,
			maxDuration = 120,
			unlockLevel = 50,
		},
	}

-- ========== VISUAL EFFECTS ==========
local function createTreadmillVFX(treadmillModel: Model, config: Types.TreadmillConfig, intensity: number)
	local effects = {}

	local belt = treadmillModel:FindFirstChild("Belt")
	if belt then
		local attachment = Instance.new("Attachment")
		attachment.Name = "VFXAttachment"
		attachment.Position = Vector3.new(0, 1, 0)
		attachment.Parent = belt

		local particles = Instance.new("ParticleEmitter")
		particles.Name = "SpeedParticles"
		particles.Color = ColorSequence.new(config.beltColor)
		particles.Size = NumberSequence.new(0.5 * intensity, 1.5 * intensity)
		particles.Lifetime = NumberRange.new(0.5, 1.5)
		particles.Rate = 20 * intensity
		particles.Speed = NumberRange.new(5, 15) * intensity
		particles.SpreadAngle = Vector2.new(45, 45)
		particles.Drag = 2
		particles.Parent = attachment
		table.insert(effects, attachment)
	end

	for _, side in ipairs({ "LeftSide", "RightSide" }) do
		local part = treadmillModel:FindFirstChild(side)
		if part then
			local trail = Instance.new("Trail")
			trail.Name = "SideTrail"
			trail.Color = ColorSequence.new(config.beltColor)
			trail.Lifetime = 0.3
			trail.MinLength = 0.5
			trail.MaxLength = 5
			trail.WidthScale = NumberSequence.new(intensity)
			trail.Transparency =
				NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
			trail.LightEmission = 0.5
			trail.Parent = part
			table.insert(effects, trail)
		end
	end

	local console = treadmillModel:FindFirstChild("Console")
	if console then
		local pointLight = Instance.new("PointLight")
		pointLight.Name = "IntensityLight"
		pointLight.Color = config.beltColor
		pointLight.Brightness = 2 * intensity
		pointLight.Range = 15
		pointLight.Parent = console
		table.insert(effects, pointLight)
	end

	return effects
end

local function updateVFXIntensity(effects: { Instance }, intensity: number)
	for _, effect in ipairs(effects) do
		if effect:IsA("ParticleEmitter") then
			effect.Rate = 20 * intensity
			effect.Speed = NumberRange.new(5, 15) * intensity
		elseif effect:IsA("Trail") then
			effect.WidthScale = NumberSequence.new(intensity)
		elseif effect:IsA("PointLight") then
			effect.Brightness = 2 * intensity
		end
	end
end

local function destroyVFX(effects: { Instance })
	for _, effect in ipairs(effects) do
		if effect.Parent then
			effect:Destroy()
		end
	end
end

-- ========== ANIMACIÓN DE ENTRADA ==========
local function playEntryAnimation(player: Player, treadmillModel: Model, callback: () -> ())
	local character = player.Character
	if not character then
		callback()
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then
		callback()
		return
	end

	local animConfig = TreadmillConfig.entryAnimation
	if not animConfig.enabled then
		callback()
		return
	end

	-- Posición de montaje (detrás de la cinta)
	local mountPos = treadmillModel:GetPivot() * animConfig.mountOffset
	local targetCFrame = CFrame.lookAt(mountPos.Position, treadmillModel:GetPivot().Position)

	-- Animar movimiento del personaje hacia la cinta
	local tweenInfo = TweenInfo.new(animConfig.duration, animConfig.easingStyle, animConfig.easingDirection)

	-- Desactivar control del jugador temporalmente
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0

	-- Tween de posición
	local tween = TweenService:Create(rootPart, tweenInfo, { CFrame = targetCFrame })
	tween:Play()

	-- Opcional: animación de caminar
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator and animConfig.animationId ~= "" then
		local anim = Instance.new("Animation")
		anim.AnimationId = animConfig.animationId
		local track = animator:LoadAnimation(anim)
		track:Play()
		task.delay(animConfig.duration, function()
			track:Stop()
		end)
	end

	tween.Completed:Connect(function()
		-- Restaurar control
		humanoid.WalkSpeed = 16 -- se actualizará con la velocidad real después
		humanoid.JumpPower = 50
		callback()
	end)
end

local function playExitAnimation(player: Player, treadmillModel: Model)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then
		return
	end

	local animConfig = TreadmillConfig.entryAnimation
	if not animConfig.enabled then
		return
	end

	local dismountPos = treadmillModel:GetPivot() * animConfig.dismountOffset
	rootPart.CFrame = dismountPos
end

-- ========== MINIGAME NÚMEROS EN CÍRCULO v3 ==========
local function startNumberCircleMinigame(session: TreadmillSession)
	local player = session.player
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local minigameConfig = TreadmillConfig.numberCircleMinigame
	if not minigameConfig.enabled then
		return
	end

	-- Inicializar sesión de minigame
	session.numberCircle = {
		player = player,
		currentRound = 1,
		totalRounds = minigameConfig.roundsPerSession,
		currentSequence = {},
		sequenceIndex = 1,
		correctInRound = 0,
		perfectRounds = 0,
		totalSpeedGained = 0,
		totalXPGained = 0,
		isActive = true,
		waitingForInput = false,
		currentNumber = nil,
		numberStartTime = 0,
	}

	-- Crear ProximityPrompt para input de números
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "NumberCirclePrompt"
	prompt.ActionText = "🔢 NÚMERO"
	prompt.ObjectText = "Círculo"
	prompt.KeyboardKeyCode = Enum.KeyCode.E -- Se cambia dinámicamente
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonA
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 15
	prompt.RequiresLineOfSight = false
	prompt.ClickablePrompt = true
	prompt.Parent = humanoid

	local connection
	connection = prompt.Triggered:Connect(function()
		if not session.isActive then
			return
		end
		if not session.numberCircle or not session.numberCircle.isActive then
			return
		end
		if not session.numberCircle.waitingForInput then
			return
		end

		local nc = session.numberCircle
		local expectedNumber = nc.currentSequence[nc.sequenceIndex]
		-- En el cliente, el número presionado se envía vía RemoteEvent
		-- Aquí solo procesamos el resultado que viene del cliente
	end)

	numberCirclePrompts[player] = { prompt = prompt, connection = connection }

	-- Notificar cliente para iniciar UI del círculo
	fireNumberCircleStart(player, minigameConfig)

	-- Loop del minigame
	task.spawn(function()
		while session.isActive and session.numberCircle and session.numberCircle.isActive do
			local nc = session.numberCircle

			if nc.currentRound > nc.totalRounds then
				-- Minigame completado
				finishNumberCircleMinigame(session)
				break
			end

			-- Generar nueva secuencia para esta ronda
			nc.currentSequence = generateNumberSequence(minigameConfig.numbersCount, minigameConfig.sequenceLength)
			nc.sequenceIndex = 1
			nc.correctInRound = 0
			nc.waitingForInput = true

			-- Enviar secuencia al cliente
			fireNumberCircleSequence(player, nc.currentSequence, minigameConfig.numberDisplayTime)

			-- Esperar a que complete la secuencia o timeout
			local roundStartTime = os.clock()
			local sequenceTimeout = minigameConfig.sequenceLength * minigameConfig.numberDisplayTime + 2

			while session.isActive and nc.isActive and nc.waitingForInput and nc.sequenceIndex <= #nc.currentSequence do
				if os.clock() - roundStartTime > sequenceTimeout then
					-- Timeout de ronda
					break
				end
				task.wait(0.1)
			end

			if not session.isActive or not nc.isActive then
				break
			end

			nc.currentRound += 1
			nc.waitingForInput = false

			-- Descanso entre rondas
			if nc.currentRound <= nc.totalRounds then
				task.wait(minigameConfig.restBetweenRounds)
			end
		end

		if connection then
			connection:Disconnect()
		end
		if prompt.Parent then
			prompt:Destroy()
		end
		numberCirclePrompts[player] = nil
	end)
end

local function generateNumberSequence(maxNumber: number, length: number): { number }
	local sequence = {}
	for i = 1, length do
		table.insert(sequence, math.random(1, maxNumber))
	end
	return sequence
end

local function processNumberCircleInput(session: TreadmillSession, pressedNumber: number): boolean
	local nc = session.numberCircle
	if not nc or not nc.isActive or not nc.waitingForInput then
		return false
	end

	local expectedNumber = nc.currentSequence[nc.sequenceIndex]
	local isCorrect = (pressedNumber == expectedNumber)

	if isCorrect then
		nc.correctInRound += 1
		nc.sequenceIndex += 1

		-- Ganancia de velocidad
		local speedGain = TreadmillConfig.numberCircleMinigame.speedGainPerCorrect
		nc.totalSpeedGained += speedGain
		session.totalXP += TreadmillConfig.numberCircleMinigame.xpPerCorrect
		nc.totalXPGained += TreadmillConfig.numberCircleMinigame.xpPerCorrect

		-- Aplicar velocidad al jugador INMEDIATAMENTE
		applySpeedGain(session.player, speedGain)

		-- XP
		getDataSystem().AddSpeedXP(session.player, TreadmillConfig.numberCircleMinigame.xpPerCorrect)

		-- Feedback
		fireNumberCircleFeedback(session.player, true, pressedNumber, speedGain)

		-- Verificar si completó la secuencia
		if nc.sequenceIndex > #nc.currentSequence then
			-- Ronda perfecta
			nc.perfectRounds += 1
			local bonusSpeed = TreadmillConfig.numberCircleMinigame.speedGainPerfectBonus
			nc.totalSpeedGained += bonusSpeed
			applySpeedGain(session.player, bonusSpeed)
			nc.totalXPGained += TreadmillConfig.numberCircleMinigame.xpPerfectBonus
			session.totalXP += TreadmillConfig.numberCircleMinigame.xpPerfectBonus
			getDataSystem().AddSpeedXP(session.player, TreadmillConfig.numberCircleMinigame.xpPerfectBonus)
			fireNumberCircleFeedback(session.player, true, 0, bonusSpeed, true) -- perfect round
		end
	else
		-- Fallo
		nc.waitingForInput = false
		session.totalXP += TreadmillConfig.numberCircleMinigame.missPenaltyXP
		getDataSystem().AddSpeedXP(session.player, TreadmillConfig.numberCircleMinigame.missPenaltyXP)
		fireNumberCircleFeedback(session.player, false, pressedNumber, 0)
	end

	return isCorrect
end

local function finishNumberCircleMinigame(session: TreadmillSession)
	local nc = session.numberCircle
	if not nc then
		return
	end

	nc.isActive = false
	nc.waitingForInput = false

	-- Notificar cliente fin
	fireNumberCircleEnd(session.player, {
		totalRounds = nc.totalRounds,
		perfectRounds = nc.perfectRounds,
		totalSpeedGained = nc.totalSpeedGained,
		totalXPGained = nc.totalXPGained,
	})

	-- Logro: 10 rondas perfectas
	if nc.perfectRounds >= 10 then
		-- TODO: Sistema de logros
	end
end

local function applySpeedGain(player: Player, amount: number)
	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return
	end

	-- Añadir a currentSpeed (base speed)
	profile.currentSpeed = math.min(Constants.VALIDATION_LIMITS.MAX_WALK_SPEED or 100, profile.currentSpeed + amount)
	profile.stats.totalSpeedGained += amount
	profile.updatedAt = os.time()

	-- Actualizar WalkSpeed del personaje con multiplicadores
	local char = player.Character
	if char then
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local finalSpeed = math.floor(profile.currentSpeed * profile.evolutions.speedMultiplier)
			humanoid.WalkSpeed = finalSpeed
		end
	end

	-- Replicar al cliente
	getDataSystem().SetValue(player, "currentSpeed", profile.currentSpeed)
	getDataSystem().IncrementValue(player, "stats.totalSpeedGained", amount)
end

-- ========== SISTEMA DE BURBUJAS FLOTANTES v4 ==========
-- Burbujas que se achican con el tiempo, dan multiplicadores x2, x1.5, x1, x0.5
-- Al clickear: ganancia de velocidad instantánea + bonus

local BUBBLE_MULTIPLIERS = { 2.0, 1.5, 1.0, 0.5 }
local BUBBLE_COLORS = {
	[2.0] = Color3.fromRGB(255, 215, 0), -- Dorado (x2)
	[1.5] = Color3.fromRGB(100, 255, 150), -- Verde menta (x1.5)
	[1.0] = Color3.fromRGB(100, 200, 255), -- Azul (x1)
	[0.5] = Color3.fromRGB(200, 200, 200), -- Gris (x0.5)
}

local function initBubbleSystem(session: TreadmillSession)
	local baseSpeedGain = 0.3 -- velocidad base por segundo en la cinta
	local upgradeBonus = session.upgradeLevel * 0.05 -- +5% por nivel de upgrade
	local modeConfig = EXERCISE_MODES[session.mode] or EXERCISE_MODES.walk
	local modeMultiplier = modeConfig.speedMultiplier

	session.bubbleSystem = {
		nextBubbleTime = os.clock() + 3, -- primera burbuja a los 3 segundos
		activeBubbles = {},
		bubbleIdCounter = 0,
		speedGainPerSecond = baseSpeedGain * (1 + upgradeBonus) * modeMultiplier,
	}
end

local function spawnBubble(session: TreadmillSession)
	if not session.bubbleSystem then
		return
	end
	if not session.isActive then
		return
	end

	local bs = session.bubbleSystem
	bs.bubbleIdCounter += 1
	local bubbleId = bs.bubbleIdCounter

	-- Seleccionar multiplicador aleatorio (sesgado hacia valores bajos)
	local rand = math.random()
	local multiplier
	if rand < 0.1 then
		multiplier = 2.0 -- 10% x2
	elseif rand < 0.25 then
		multiplier = 1.5 -- 15% x1.5
	elseif rand < 0.55 then
		multiplier = 1.0 -- 30% x1
	else
		multiplier = 0.5 -- 45% x0.5
	end

	local spawnTime = os.clock()
	local lifetime = 4 -- segundos antes de que desaparezca
	local endTime = spawnTime + lifetime

	bs.activeBubbles[bubbleId] = {
		id = bubbleId,
		multiplier = multiplier,
		spawnTime = spawnTime,
		endTime = endTime,
		clicked = false,
	}

	-- Notificar al cliente para mostrar la burbuja
	fireBubbleSpawned(session.player, bubbleId, multiplier, lifetime, BUBBLE_COLORS[multiplier])

	-- Programar próxima burbuja (cada 2-5 segundos)
	local nextInterval = math.random(2, 5)
	bs.nextBubbleTime = os.clock() + nextInterval
end

local function updateBubbleSystem(session: TreadmillSession)
	if not session.bubbleSystem then
		return
	end
	if not session.isActive then
		return
	end

	local bs = session.bubbleSystem
	local now = os.clock()

	-- Spawn nuevas burbujas
	if now >= bs.nextBubbleTime then
		spawnBubble(session)
	end

	-- Ganancia pasiva de velocidad por estar en la cinta
	local dt = now - (session.lastBubbleUpdate or now)
	if dt > 0 then
		local passiveGain = bs.speedGainPerSecond * dt
		if passiveGain > 0.01 then -- solo aplicar si es significativo
			applySpeedGain(session.player, passiveGain)
		end
	end
	session.lastBubbleUpdate = now

	-- Limpiar burbujas expiradas
	for id, bubble in pairs(bs.activeBubbles) do
		if now >= bubble.endTime and not bubble.clicked then
			-- Burbuja expirada sin click - notificar cliente
			fireBubbleExpired(session.player, id)
			bs.activeBubbles[id] = nil
		end
	end
end

local function processBubbleClick(
	player: Player,
	bubbleId: number
): { success: boolean, multiplier: number?, speedGain: number? }
	local session = activeSessions[player]
	if not session or not session.bubbleSystem then
		return { success = false }
	end

	local bs = session.bubbleSystem
	local bubble = bs.activeBubbles[bubbleId]
	if not bubble or bubble.clicked then
		return { success = false }
	end

	-- Marcar como clickeada
	bubble.clicked = true
	bs.activeBubbles[bubbleId] = nil

	-- Calcular ganancia de velocidad
	local baseGain = 0.5 -- base por click
	local multiplier = bubble.multiplier
	local speedGain = baseGain * multiplier * (1 + session.upgradeLevel * 0.05)

	-- Aplicar ganancia
	applySpeedGain(player, speedGain)

	-- Bonus XP
	local xpGain = math.floor(10 * multiplier)
	session.totalXP += xpGain
	getDataSystem().AddSpeedXP(player, xpGain)

	-- Notificar cliente del resultado
	fireBubbleClicked(player, bubbleId, multiplier, speedGain)

	return { success = true, multiplier = multiplier, speedGain = speedGain }
end

-- ========== REMOTE EVENTS PARA BURBUJAS ==========
local function fireBubbleSpawned(player: Player, bubbleId: number, multiplier: number, lifetime: number, color: Color3)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("BubbleSpawned")
	if event then
		(event :: RemoteEvent):FireClient(player, bubbleId, multiplier, lifetime, color)
	end
end

local function fireBubbleClicked(player: Player, bubbleId: number, multiplier: number, speedGain: number)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("BubbleClicked")
	if event then
		(event :: RemoteEvent):FireClient(player, bubbleId, multiplier, speedGain)
	end
end

local function fireBubbleExpired(player: Player, bubbleId: number)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("ShowEffect")
	if event then
		(event :: RemoteEvent):FireClient(player, "BubbleExpired", { bubbleId = bubbleId })
	end
end

-- ========== REMOTE EVENTS ==========
local function fireTreadmillUpdate(player: Player, data: { [string]: any })
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("TreadmillUpdate")
	if event then
		(event :: RemoteEvent):FireClient(player, data)
	end
end

function fireNumberCircleStart(player: Player, config: Types.NumberCircleMinigameConfig)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("NumberCircleStart")
	if event then
		(event :: RemoteEvent):FireClient(player, config)
	end
end

local function fireNumberCircleSequence(player: Player, sequence: { number }, displayTime: number)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("NumberCircleSequence")
	if event then
		(event :: RemoteEvent):FireClient(player, sequence, displayTime)
	end
end

local function fireNumberCircleFeedback(
	player: Player,
	correct: boolean,
	number: number,
	speedGain: number,
	perfectRound: boolean?
)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("NumberCircleFeedback")
	if event then
		(event :: RemoteEvent):FireClient(player, correct, number, speedGain, perfectRound)
	end
end

local function fireNumberCircleEnd(player: Player, summary: { [string]: any })
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end
	local event = remotes:FindFirstChild("NumberCircleEnd")
	if event then
		(event :: RemoteEvent):FireClient(player, summary)
	end
end

-- ========== SESIÓN ==========
local function getUnlockedModes(player: Player): { ExerciseMode }
	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return { "walk" }
	end

	local unlocked = {}
	for mode, config in pairs(EXERCISE_MODES) do
		if profile.speedLevel >= config.unlockLevel then
			table.insert(unlocked, mode)
		end
	end
	return unlocked
end

function TreadmillSystem.StartSession(player: Player, mode: ExerciseMode?): { success: boolean, error: string? }
	-- Validación de modo
	if mode and type(mode) ~= "string" then
		return { success = false, error = "Modo inválido" }
	end
	if mode and not EXERCISE_MODES[mode] then
		return { success = false, error = "Modo no existe" }
	end

	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return { success = false, error = "Perfil no cargado" }
	end

	-- Anti-cheat: límite de sesiones simultáneas
	if activeSessions[player] then
		return { success = false, error = "Ya tienes una sesión activa" }
	end

	-- Rate limiting adicional (por si el rate limiter falla)
	local now = os.clock()
	if not player:GetAttribute("_LastTreadmillStart") then
		player:SetAttribute("_LastTreadmillStart", now)
	elseif now - player:GetAttribute("_LastTreadmillStart") < 2 then
		return { success = false, error = "Espera antes de iniciar otra sesión" }
	end
	player:SetAttribute("_LastTreadmillStart", now)

	-- Verificar slot y cinta
	local slot = getSectorSystem().GetPlayerSlot(player)
	if not slot then
		return { success = false, error = "Sin slot asignado" }
	end

	local slotData = getSectorSystem().GetSlotData(slot)
	if not slotData or not slotData.treadmillModel then
		return { success = false, error = "No hay cinta en tu slot" }
	end

	local equippedId = profile.treadmills.equipped or "treadmill_basic"
	local config = nil
	for _, t in ipairs(TreadmillConfig.treadmills) do
		if t.id == equippedId then
			config = t
			break
		end
	end
	if not config then
		config = TreadmillConfig.treadmills[1]
	end

	if not profile.treadmills.owned[equippedId] then
		return { success = false, error = "No posees esta cinta" }
	end

	-- Verificar modo desbloqueado
	mode = mode or "walk"
	local unlocked = getUnlockedModes(player)
	if not table.find(unlocked, mode) then
		local modeConfig = EXERCISE_MODES[mode]
		return { success = false, error = `Requiere nivel de velocidad ${modeConfig.unlockLevel}` }
	end

	-- Obtener nivel de upgrade
	local upgradeLevel = 0
	if profile.treadmills.upgradeLevels then
		upgradeLevel = profile.treadmills.upgradeLevels[equippedId] or 0
	end

	-- Validar upgrade level
	if upgradeLevel < 0 or upgradeLevel > 50 then
		upgradeLevel = 0
	end

	-- Crear sesión
	local session: TreadmillSession = {
		player = player,
		treadmillId = equippedId,
		config = config,
		slot = slot,
		mode = mode,
		startTime = os.clock(),
		lastInputTime = os.clock(),
		rhythmStreak = 0,
		perfectStreak = 0,
		totalXP = 0,
		distance = 0,
		calories = 0,
		isActive = true,
		currentInterval = 1,
		intervalType = "work",
		visualEffects = {},
		numberCircle = nil,
		upgradeLevel = upgradeLevel,
		bubbleSystem = nil,
	}

	activeSessions[player] = session

	-- Inicializar sistema de burbujas
	initBubbleSystem(session)

	-- Animación de entrada
	playEntryAnimation(player, slotData.treadmillModel, function()
		-- Efectos visuales
		local intensity = EXERCISE_MODES[mode].speedMultiplier
		session.visualEffects = createTreadmillVFX(slotData.treadmillModel, config, intensity)

		-- Notificar cliente inicio sesión
		fireTreadmillUpdate(player, {
			sessionStart = true,
			mode = mode,
			treadmillId = equippedId,
			beltColor = config.beltColor,
			unlockedModes = unlocked,
			maxDuration = EXERCISE_MODES[mode].maxDuration,
			upgradeLevel = upgradeLevel,
			speedBonus = math.floor(upgradeLevel * TreadmillConfig.upgradeSystem.speedPerLevel),
		})

		-- Iniciar minigame de números en círculo
		startNumberCircleMinigame(session)
	end)

	-- Auto-end por duración máxima
	task.delay(EXERCISE_MODES[mode].maxDuration, function()
		if activeSessions[player] == session then
			TreadmillSystem.EndSession(player)
		end
	end)

	return { success = true }
end

function TreadmillSystem.EndSession(player: Player): { success: boolean, totalXP: number, distance: number }?
	local session = activeSessions[player]
	if not session then
		return nil
	end

	session.isActive = false
	activeSessions[player] = nil

	-- Animación de salida
	local slotData = getSectorSystem().GetSlotData(session.slot)
	playExitAnimation(player, session.config and slotData and slotData.treadmillModel)

	-- Limpiar VFX
	destroyVFX(session.visualEffects)

	-- Limpiar number circle prompt
	local promptData = numberCirclePrompts[player]
	if promptData then
		if promptData.connection then
			promptData.connection:Disconnect()
		end
		if promptData.prompt.Parent then
			promptData.prompt:Destroy()
		end
		numberCirclePrompts[player] = nil
	end

	-- Notificar cliente
	fireTreadmillUpdate(player, {
		sessionEnd = true,
		totalXP = session.totalXP,
		distance = session.distance,
		duration = os.clock() - session.startTime,
		maxStreak = session.perfectStreak,
		numberCircleSummary = session.numberCircle and {
			totalSpeedGained = session.numberCircle.totalSpeedGained,
			perfectRounds = session.numberCircle.perfectRounds,
			totalRounds = session.numberCircle.totalRounds,
		} or nil,
	})

	return { success = true, totalXP = session.totalXP, distance = session.distance }
end

function TreadmillSystem.SwitchMode(player: Player, newMode: ExerciseMode): { success: boolean, error: string? }
	-- Validación de entrada
	if not newMode or type(newMode) ~= "string" then
		return { success = false, error = "Modo inválido" }
	end
	if not EXERCISE_MODES[newMode] then
		return { success = false, error = "Modo no existe" }
	end

	local session = activeSessions[player]
	if not session then
		return { success = false, error = "Sin sesión activa" }
	end

	-- Anti-cheat: cooldown entre cambios de modo
	local now = os.clock()
	if not session._lastModeSwitch then
		session._lastModeSwitch = now
	elseif now - session._lastModeSwitch < 5 then
		return { success = false, error = "Espera antes de cambiar de modo" }
	end
	session._lastModeSwitch = now

	local unlocked = getUnlockedModes(player)
	if not table.find(unlocked, newMode) then
		return { success = false, error = "Modo no desbloqueado" }
	end

	-- Actualizar VFX intensity
	local intensity = EXERCISE_MODES[newMode].speedMultiplier
	updateVFXIntensity(session.visualEffects, intensity)

	session.mode = newMode
	session.currentInterval = 1
	session.intervalType = "work"

	fireTreadmillUpdate(player, {
		modeSwitched = true,
		newMode = newMode,
		maxDuration = EXERCISE_MODES[newMode].maxDuration,
	})

	return { success = true }
end

-- Handler para input del minigame círculo (desde cliente)
function TreadmillSystem.ProcessNumberCircleInput(player: Player, pressedNumber: number): { success: boolean }
	-- Validación de entrada
	local ok, err = Validation.RequireNumberInRange(pressedNumber, 1, 99, "pressedNumber")
	if not ok then
		warn(`[ProcessNumberCircleInput] Validación fallida para ${player.Name}: ${err}`)
		return { success = false }
	end

	local session = activeSessions[player]
	if not session or not session.numberCircle then
		return { success = false }
	end

	local correct = processNumberCircleInput(session, pressedNumber)
	return { success = correct }
end

-- Handler para upgrade de cinta (desde billboard)
function TreadmillSystem.UpgradeTreadmill(
	player: Player
): { success: boolean, newLevel: number, speedBonus: number, error: string? }
	local result = getDataSystem().UpgradeTreadmill(
		player,
		(getDataSystem().GetProfile(player) or { treadmills = { equipped = "treadmill_basic" } }).treadmills.equipped
	)
	if result.success then
		-- Actualizar visual en el slot
		local slot = getSectorSystem().GetPlayerSlot(player)
		if slot then
			getSectorSystem().GetSlotData(slot) -- Fuerza refresh
		end
		-- Notificar cliente
		fireTreadmillUpdate(player, {
			upgradeSuccess = true,
			newLevel = result.newLevel,
			speedBonus = result.speedBonus,
		})
	end
	return result
end

-- ========== API PÚBLICA ==========
function TreadmillSystem.Initialize()
	print("[TreadmillSystem v3] Inicializando...")

	local remotes = ReplicatedStorage:WaitForChild("Remotes")

	-- RemoteEvents para cliente
	local events = {
		"TreadmillUpdate",
		"NumberCircleStart",
		"NumberCircleSequence",
		"NumberCircleFeedback",
		"NumberCircleEnd",
	}
	for _, name in ipairs(events) do
		if not remotes:FindFirstChild(name) then
			Instance.new("RemoteEvent", remotes).Name = name
		end
	end

	-- RemoteFunctions with security wrappers
	local startFn = Instance.new("RemoteFunction")
	startFn.Name = "StartTreadmillSession"
	startFn.Parent = remotes
	startFn.OnServerInvoke = secureInvokeLocal("StartTreadmillSession", function(player, mode: string?)
		if mode and type(mode) ~= "string" then
			return false, "Modo inválido"
		end
		if mode and not EXERCISE_MODES[mode] then
			return false, "Modo no existe"
		end
		return true, nil, mode
	end, function(player, mode: string?)
		return TreadmillSystem.StartSession(player, mode :: ExerciseMode)
	end)

	local endFn = Instance.new("RemoteFunction")
	endFn.Name = "EndTreadmillSession"
	endFn.Parent = remotes
	endFn.OnServerInvoke = secureInvokeLocal("StopTreadmillSession", function(player)
		return true, nil
	end, function(player)
		return TreadmillSystem.EndSession(player)
	end)

	local switchFn = Instance.new("RemoteFunction")
	switchFn.Name = "SwitchTreadmillMode"
	switchFn.Parent = remotes
	switchFn.OnServerInvoke = secureInvokeLocal("SwitchTreadmillMode", function(player, mode: string)
		if mode and not EXERCISE_MODES[mode] then
			return false, "Modo no existe"
		end
		return true, nil, mode
	end, function(player, mode: string)
		return TreadmillSystem.SwitchMode(player, mode :: ExerciseMode)
	end)

	local getModesFn = Instance.new("RemoteFunction")
	getModesFn.Name = "GetUnlockedTreadmillModes"
	getModesFn.Parent = remotes
	getModesFn.OnServerInvoke = secureInvokeLocal("GetUnlockedTreadmillModes", function(player)
		return true, nil
	end, function(player)
		return getUnlockedModes(player)
	end)

	-- Number circle input
	local numberInputFn = Instance.new("RemoteFunction")
	numberInputFn.Name = "NumberCircleInput"
	numberInputFn.Parent = remotes
	numberInputFn.OnServerInvoke = secureInvokeLocal("NumberCircleInput", function(player, number: number)
		local ok, err = Validation.RequireNumberInRange(number, 1, 99, "pressedNumber")
		if not ok then return false, err end
		return true, nil, number
	end, function(player, number: number)
		return TreadmillSystem.ProcessNumberCircleInput(player, number)
	end)

	-- Get upgrade info
	local getUpgradeInfoFn = Instance.new("RemoteFunction")
	getUpgradeInfoFn.Name = "GetTreadmillUpgradeInfo"
	getUpgradeInfoFn.Parent = remotes
	getUpgradeInfoFn.OnServerInvoke = secureInvokeLocal("GetTreadmillUpgradeInfo", function(player, treadmillId: string)
		local ok, err = Validation.RequireValidTreadmillId(treadmillId)
		if not ok then return false, err end
		return true, nil, treadmillId
	end, function(player, treadmillId: string)
		return getDataSystem().GetTreadmillUpgradeInfo(player, treadmillId)
	end)

	-- Limpiar al salir
	Players.PlayerRemoving:Connect(function(player)
		if activeSessions[player] then
			TreadmillSystem.EndSession(player)
		end
	end)

	print("[TreadmillSystem v3] Listo")
end

function TreadmillSystem.Update(dt: number)
	-- Verificar sesiones expiradas y actualizar sistema de burbujas
	for player, session in pairs(activeSessions) do
		if not player.Parent then
			TreadmillSystem.EndSession(player)
		elseif session.isActive and session.bubbleSystem then
			updateBubbleSystem(session)
		end
	end
end

function TreadmillSystem.GetSessionState(player: Player)
	return activeSessions[player]
end

function TreadmillSystem.GetUnlockedModes(player: Player)
	return getUnlockedModes(player)
end

-- Procesar click en burbuja (RemoteEvent desde cliente)
function TreadmillSystem.ProcessBubbleClick(player: Player, bubbleId: number)
	-- Validación de entrada
	local ok, err = Validation.RequireNumberInRange(bubbleId, 1, 999999, "bubbleId")
	if not ok then
		warn(`[ProcessBubbleClick] Validación fallida para ${player.Name}: ${err}`)
		return { success = false }
	end

	return processBubbleClick(player, bubbleId)
end

return TreadmillSystem
