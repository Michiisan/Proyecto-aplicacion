-- TrainingSystem.luau - Sistema de entrenamiento en cintas
-- Responsabilidad única: lógica de progreso, nivel, validación de zona

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Utils = require(ReplicatedStorage.Shared.Utils)
local PlayerManager = require(script.Parent.PlayerManager)

local TrainingSystem = {}
TrainingSystem.__index = TrainingSystem

-- Estado interno
local trainingPads: { Part } = {}
local trainingConnections: { [Player]: RBXScriptConnection } = {}
local proximityPrompts: { ProximityPrompt } = {}

-- ========== INICIALIZACIÓN ==========
function TrainingSystem.initialize(): ()
	TrainingSystem._createTrainingPads()
	print("[TrainingSystem] Inicializado")
end

function TrainingSystem._createTrainingPads(): ()
	local cfg = Config.Training

	for index, padConfig in ipairs(cfg.PADS) do
		-- Base de la cinta
		local pad = Utils.createPart({
			Name = "CintaEntrenamiento",
			Size = cfg.PAD_BASE_SIZE,
			Position = Vector3.new(padConfig.x, 8.5, padConfig.z),
			Anchored = true,
			Color = cfg.PAD_BASE_COLOR,
			Material = cfg.PAD_BASE_MATERIAL,
			TopSurface = Enum.SurfaceType.Smooth,
			BottomSurface = Enum.SurfaceType.Smooth,
			Parent = workspace.RetroGrassWorld,
		})
		table.insert(trainingPads, pad)

		-- Banda de color
		Utils.createPart({
			Name = "BandaCinta",
			Size = cfg.STRIP_SIZE,
			Position = Vector3.new(padConfig.x, 9.12, padConfig.z),
			Anchored = true,
			Color = padConfig.color,
			Material = Enum.Material.Neon,
			TopSurface = Enum.SurfaceType.Smooth,
			BottomSurface = Enum.SurfaceType.Smooth,
			Parent = workspace.RetroGrassWorld,
		})

		-- Franjas animadas
		for stripe = -2, 2 do
			local stripePart = Utils.createPart({
				Name = "FranjaCinta",
				Size = cfg.STRIPE_SIZE,
				Position = Vector3.new(padConfig.x + stripe * cfg.STRIPE_SPACING, 9.31, padConfig.z),
				Anchored = true,
				Color = cfg.STRIPE_COLOR,
				Material = Enum.Material.SmoothPlastic,
				TopSurface = Enum.SurfaceType.Smooth,
				BottomSurface = Enum.SurfaceType.Smooth,
				Parent = workspace.RetroGrassWorld,
			})

			local tween = Utils.tweenLoop(stripePart, TweenInfo.new(
				cfg.STRIPE_TWEEN_TIME,
				Enum.EasingStyle.Linear,
				Enum.EasingDirection.InOut,
				-1,
				true
			), {
				CFrame = stripePart.CFrame * CFrame.new(0, 0, -4)
			})
		end

		-- Billboard
		Utils.createInstance("BillboardGui", {
			Name = "Billboard",
			Size = Config.Billboard.SIZE,
			AlwaysOnTop = Config.Billboard.ALWAYS_ON_TOP,
			Adornee = pad,
			Parent = pad,
		}).TextLabel = Utils.createInstance("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Config.Billboard.LABEL_BG_COLOR,
			BackgroundTransparency = Config.Billboard.LABEL_BG_TRANSPARENCY,
			Text = string.format(cfg.BILLBOARD_TEXT, index),
			TextColor3 = padConfig.color,
			TextScaled = Config.Billboard.LABEL_TEXT_SCALED,
			Font = Config.Billboard.LABEL_FONT,
		})

		-- ProximityPrompt
		local prompt = Utils.createInstance("ProximityPrompt", {
			ActionText = cfg.PROXIMITY_ACTION,
			ObjectText = cfg.PROXIMITY_OBJECT,
			HoldDuration = cfg.PROXIMITY_HOLD,
			MaxActivationDistance = cfg.PROXIMITY_DISTANCE,
			RequiresLineOfSight = false,
			Parent = pad,
		})

		prompt.Triggered:Connect(function(player)
			TrainingSystem._onPromptTriggered(player, pad)
		end)

		table.insert(proximityPrompts, prompt)
	end
end

function TrainingSystem._onPromptTriggered(player: Player, pad: Part): ()
	if PlayerManager.isTraining(player) then
		TrainingSystem.stopTraining(player)
	else
		TrainingSystem.startTraining(player, pad)
	end
end

-- ========== LÓGICA DE ENTRENAMIENTO ==========
function TrainingSystem.startTraining(player: Player, pad: Part): ()
	-- Validaciones
	if PlayerManager.isTraining(player) then return end
	if PlayerManager.getSpeed(player) >= Config.General.MAX_SPEED then return end

	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	-- Verificar distancia inicial
	if (rootPart.Position - pad.Position).Magnitude > Config.General.TRAINING_DISTANCE then
		return
	end

	PlayerManager.setTraining(player, true)

	-- Loop de entrenamiento
	local connection = RunService.Heartbeat:Connect(function(deltaTime)
		TrainingSystem._updateTraining(player, pad, deltaTime)
	end)

	trainingConnections[player] = connection
	print(`[TrainingSystem] {player.Name} comenzó entrenamiento`)
end

function TrainingSystem.stopTraining(player: Player): ()
	local connection = trainingConnections[player]
	if connection then
		connection:Disconnect()
		trainingConnections[player] = nil
	end

	PlayerManager.setTraining(player, false)
	print(`[TrainingSystem] {player.Name} detuvo entrenamiento`)
end

function TrainingSystem._updateTraining(player: Player, pad: Part, deltaTime: number): ()
	-- Validar que el jugador sigue en la zona
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not rootPart then
		TrainingSystem.stopTraining(player)
		return
	end

	if (rootPart.Position - pad.Position).Magnitude > Config.General.TRAINING_DISTANCE then
		TrainingSystem.stopTraining(player)
		return
	end

	-- Actualizar progreso
	local currentProgress = PlayerManager.getPlayerState(player)?.trainingProgress or 0
	local progressGain = (Config.Training.PROGRESS_RATE / Config.General.TRAINING_SECONDS_PER_LEVEL) * deltaTime
	local newProgress = currentProgress + progressGain

	PlayerManager.updateTrainingProgress(player, newProgress)

	-- Verificar subida de nivel
	if newProgress >= Config.General.MAX_PROGRESS then
		TrainingSystem._levelUp(player, newProgress)
	end
end

function TrainingSystem._levelUp(player: Player, progress: number): ()
	local overflow = progress - Config.General.MAX_PROGRESS

	local newLevel, newSpeed = PlayerManager.levelUp(player)

	-- Verificar velocidad máxima
	if newSpeed >= Config.General.MAX_SPEED then
		PlayerManager.updateTrainingProgress(player, Config.General.MAX_PROGRESS)
		TrainingSystem.stopTraining(player)
		print(`[TrainingSystem] {player.Name} alcanzó velocidad máxima`)
	else
		PlayerManager.updateTrainingProgress(player, overflow)
		print(`[TrainingSystem] {player.Name} subió a nivel {newLevel} (velocidad: {newSpeed})`)
	end
end

-- ========== LIMPIEZA ==========
function TrainingSystem.cleanup(): ()
	for player, connection in pairs(trainingConnections) do
		connection:Disconnect()
	end
	trainingConnections = {}

	for _, prompt in ipairs(proximityPrompts) do
		Utils.safeDestroy(prompt)
	end
	proximityPrompts = {}

	for _, pad in ipairs(trainingPads) do
		Utils.safeDestroy(pad)
	end
	trainingPads = {}
end

function TrainingSystem.getTrainingPads(): { Part }
	return trainingPads
end

function TrainingSystem.isPlayerTraining(player: Player): boolean
	return PlayerManager.isTraining(player)
end

return TrainingSystem