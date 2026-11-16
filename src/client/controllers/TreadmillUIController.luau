--[[
	TreadmillUIController - Minigame de burbujas en la cinta
	Burbujas que encogen con multiplicadores 0.3x - 1.5x
	Animación de correr en la cinta + efectos visuales
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)
local TreadmillConfig = require(ReplicatedStorage.Shared.TreadmillConfig) -- Se copiará

local TreadmillUIController = {}

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui: ScreenGui?
local bubbleContainer: Frame?
local sessionFrame: Frame?
local isOnTreadmill = false
local currentTreadmillId: string?
local activeBubbles: { [number]: { frame: Frame, multiplier: number, endTime: number, clicked: boolean } } = {}
local bubbleIdCounter = 0
local perfectStreak = 0
local sessionXP = 0

-- Animación de correr
local runAnimationTrack: AnimationTrack?
local runAnimId = "rbxassetid://507768875" -- Run animation estándar de Roblox
local dustParticles: { [string]: ParticleEmitter } = {}

function TreadmillUIController.Initialize()
	print("[TreadmillUIController] Inicializando...")

	TreadmillUIController.CreateUI()

	-- Escuchar eventos del servidor
	local remotes = ReplicatedStorage:WaitForChild("Remotes")

	remotes.BubbleSpawned.OnClientEvent:Connect(
		function(bubbleId: number, multiplier: number, lifetime: number, color: Color3)
			TreadmillUIController.SpawnBubble(bubbleId, multiplier, lifetime, color)
		end
	)

	remotes.ShowEffect.OnClientEvent:Connect(function(effectType: string, data: any)
		if effectType == "BubblePop" then
			TreadmillUIController.ShowPopEffect(data)
		elseif effectType == "BubbleExpired" then
			TreadmillUIController.ShowServerMissEffect(data.bubbleId)
		end
	end)

	remotes.BubbleClicked.OnClientEvent:Connect(function(bubbleId: number, multiplier: number, speedGain: number)
		TreadmillUIController.OnBubbleClicked(bubbleId, multiplier, speedGain)
	end)

	remotes.TreadmillUpdate.OnClientEvent:Connect(function(data: any)
		if data.sessionStart then
			TreadmillUIController.StartSession(data.treadmillId, data.beltColor)
		elseif data.sessionEnd then
			TreadmillUIController.EndSession()
		elseif data.upgradeSuccess then
			TreadmillUIController.OnUpgradeSuccess(data)
		end
	end)

	-- Detectar cuando el personaje se mueve (para sincronizar animación)
	RunService.Heartbeat:Connect(function()
		if isOnTreadmill then
			TreadmillUIController.UpdateRunAnimation()
		end
	end)

	print("[TreadmillUIController] Listo")
end

function TreadmillUIController.CreateUI()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TreadmillUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Enabled = false
	screenGui.Parent = playerGui

	-- Contenedor de burbujas (cubre toda la pantalla)
	bubbleContainer = Instance.new("Frame")
	bubbleContainer.Name = "BubbleContainer"
	bubbleContainer.Size = UDim2.fromScale(1, 1)
	bubbleContainer.BackgroundTransparency = 1
	bubbleContainer.ClipsDescendants = false -- Burbujas pueden salir un poco
	bubbleContainer.Parent = screenGui

	-- Panel de sesión (esquina inferior)
	sessionFrame = Instance.new("Frame")
	sessionFrame.Name = "SessionFrame"
	sessionFrame.Size = UDim2.fromOffset(300, 120)
	sessionFrame.Position = UDim2.new(0.5, -150, 1, -140)
	sessionFrame.AnchorPoint = Vector2.new(0, 1)
	sessionFrame.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
	sessionFrame.BackgroundTransparency = 0.1
	sessionFrame.BorderSizePixel = 0
	sessionFrame.Visible = false
	sessionFrame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = sessionFrame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(100, 200, 255)
	stroke.Thickness = 2
	stroke.Parent = sessionFrame

	-- Layout
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = sessionFrame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 12)
	padding.PaddingLeft = UDim.new(0, 16)
	padding.PaddingRight = UDim.new(0, 16)
	padding.Parent = sessionFrame

	-- Nombre cinta
	local treadmillNameLabel = Instance.new("TextLabel")
	treadmillNameLabel.Name = "TreadmillName"
	treadmillNameLabel.Size = UDim2.new(1, 0, 0, 24)
	treadmillNameLabel.BackgroundTransparency = 1
	treadmillNameLabel.Text = "Cinta Básica"
	treadmillNameLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
	treadmillNameLabel.TextSize = 18
	treadmillNameLabel.Font = Enum.Font.GothamBold
	treadmillNameLabel.Parent = sessionFrame

	-- Stats row
	local statsFrame = Instance.new("Frame")
	statsFrame.Name = "StatsFrame"
	statsFrame.Size = UDim2.new(1, 0, 0, 24)
	statsFrame.BackgroundTransparency = 1
	statsFrame.Parent = sessionFrame

	local statsLayout = Instance.new("UIListLayout")
	statsLayout.FillDirection = Enum.FillDirection.Horizontal
	statsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	statsLayout.Padding = UDim.new(0, 20)
	statsLayout.Parent = statsFrame

	-- Perfect streak
	local streakFrame = Instance.new("Frame")
	streakFrame.Size = UDim2.fromOffset(80, 24)
	streakFrame.BackgroundTransparency = 1
	streakFrame.Parent = statsFrame

	local streakLabel = Instance.new("TextLabel")
	streakLabel.Name = "StreakLabel"
	streakLabel.Size = UDim2.fromScale(1, 1)
	streakLabel.BackgroundTransparency = 1
	streakLabel.Text = "🔥 0"
	streakLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
	streakLabel.TextSize = 16
	streakLabel.Font = Enum.Font.GothamBold
	streakLabel.Parent = streakFrame

	-- XP ganada
	local xpFrame = Instance.new("Frame")
	xpFrame.Size = UDim2.fromOffset(100, 24)
	xpFrame.BackgroundTransparency = 1
	xpFrame.Parent = statsFrame

	local xpLabel = Instance.new("TextLabel")
	xpLabel.Name = "XPLabel"
	xpLabel.Size = UDim2.fromScale(1, 1)
	xpLabel.BackgroundTransparency = 1
	xpLabel.Text = "⚡ +0 XP"
	xpLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
	xpLabel.TextSize = 16
	xpLabel.Font = Enum.Font.GothamBold
	xpLabel.Parent = xpFrame

	-- Tiempo restante
	local timeFrame = Instance.new("Frame")
	timeFrame.Size = UDim2.fromOffset(100, 24)
	timeFrame.BackgroundTransparency = 1
	timeFrame.Parent = statsFrame

	local timeLabel = Instance.new("TextLabel")
	timeLabel.Name = "TimeLabel"
	timeLabel.Size = UDim2.fromScale(1, 1)
	timeLabel.BackgroundTransparency = 1
	timeLabel.Text = "⏱ 5:00"
	timeLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
	timeLabel.TextSize = 14
	timeLabel.Font = Enum.Font.GothamMedium
	timeLabel.Parent = timeFrame

	-- Barra de progreso de sesión
	local sessionProgressBg = Instance.new("Frame")
	sessionProgressBg.Name = "SessionProgressBg"
	sessionProgressBg.Size = UDim2.new(1, 0, 0, 8)
	sessionProgressBg.BackgroundColor3 = Color3.fromRGB(40, 45, 55)
	sessionProgressBg.BorderSizePixel = 0
	sessionProgressBg.Parent = sessionFrame

	local spCorner = Instance.new("UICorner")
	spCorner.CornerRadius = UDim.new(1, 0)
	spCorner.Parent = sessionProgressBg

	local sessionProgressBar = Instance.new("Frame")
	sessionProgressBar.Name = "SessionProgressBar"
	sessionProgressBar.Size = UDim2.fromScale(0, 1)
	sessionProgressBar.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
	sessionProgressBar.BorderSizePixel = 0
	sessionProgressBar.Parent = sessionProgressBg

	local spbCorner = Instance.new("UICorner")
	spbCorner.CornerRadius = UDim.new(1, 0)
	spbCorner.Parent = sessionProgressBar

	-- Botón salir
	local exitBtn = Instance.new("TextButton")
	exitBtn.Name = "ExitBtn"
	exitBtn.Size = UDim2.fromOffset(100, 32)
	exitBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
	exitBtn.BackgroundTransparency = 0.2
	exitBtn.Text = "SALIR"
	exitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	exitBtn.TextSize = 13
	exitBtn.Font = Enum.Font.GothamBold
	exitBtn.Parent = sessionFrame

	local exitCorner = Instance.new("UICorner")
	exitCorner.CornerRadius = UDim.new(0, 8)
	exitCorner.Parent = exitBtn

	exitBtn.MouseButton1Click:Connect(function()
		TreadmillUIController.RequestExit()
	end)
end

function TreadmillUIController.StartSession(treadmillId: string, beltColor: Color3?)
	isOnTreadmill = true
	currentTreadmillId = treadmillId
	perfectStreak = 0
	sessionXP = 0
	activeBubbles = {}

	-- Configurar UI
	if sessionFrame then
		sessionFrame.Visible = true

		-- Nombre de cinta
		local config = TreadmillConfig and TreadmillConfig.treadmills
		if config then
			for _, t in ipairs(config) do
				if t.id == treadmillId then
					local nameLabel = sessionFrame:FindFirstChild("TreadmillName")
					if nameLabel then
						nameLabel.Text = t.name
					end
					break
				end
			end
		end
	end

	if screenGui then
		screenGui.Enabled = true
	end

	-- Iniciar animación de correr
	TreadmillUIController.StartRunAnimation(beltColor)

	-- Notificar servidor que empezó sesión
	local remotes = ReplicatedStorage.Remotes
	local startSession = remotes:FindFirstChild("StartTreadmillSession")
	if startSession then
		(startSession :: RemoteEvent):FireServer(treadmillId)
	end
end

function TreadmillUIController.EndSession()
	isOnTreadmill = false
	currentTreadmillId = nil

	-- Parar animación de correr
	TreadmillUIController.StopRunAnimation()

	-- Limpiar burbujas
	for _, bubble in pairs(activeBubbles) do
		if bubble.frame and bubble.frame.Parent then
			bubble.frame:Destroy()
		end
	end
	activeBubbles = {}

	if sessionFrame then
		sessionFrame.Visible = false
	end

	if screenGui then
		screenGui.Enabled = false
	end

	-- Notificar servidor
	local remotes = ReplicatedStorage.Remotes
	local endSession = remotes:FindFirstChild("EndTreadmillSession")
	if endSession then
		(endSession :: RemoteEvent):FireServer()
	end
end

function TreadmillUIController.RequestExit()
	TreadmillUIController.EndSession()
end

-- ========== ANIMACIÓN DE CORRER ==========

function TreadmillUIController.StartRunAnimation(beltColor: Color3?)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return
	end

	-- Cargar animación de correr
	local runAnim = Instance.new("Animation")
	runAnim.AnimationId = runAnimId
	runAnimationTrack = humanoid:LoadAnimation(runAnim)

	-- Correr en lugar: velocidad 0 pero animación reproduciéndose
	runAnimationTrack:Play()
	runAnimationTrack:AdjustSpeed(1.2) -- Un poco más rápido que normal
	runAnimationTrack.TimePosition = 0

	-- Bloquear movimiento del personaje (correr en lugar)
	rootPart.Anchored = true
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0

	-- Crear partículas de polvo en los pies
	TreadmillUIController.CreateDustParticles(character, beltColor)
end

function TreadmillUIController.StopRunAnimation()
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	-- Parar animación
	if runAnimationTrack then
		runAnimationTrack:Stop()
		runAnimationTrack:Destroy()
		runAnimationTrack = nil
	end

	-- Restaurar movimiento
	if rootPart then
		rootPart.Anchored = false
	end
	if humanoid then
		humanoid.WalkSpeed = 16
		humanoid.JumpPower = 50
	end

	-- Limpiar partículas
	TreadmillUIController.ClearDustParticles(character)
end

function TreadmillUIController.UpdateRunAnimation()
	-- Mantener la animación corriendo suavemente
	if runAnimationTrack and runAnimationTrack.IsPlaying then
		-- La animación ya está corriendo en loop
	else
		-- Reanudar si se paró por alguna razón
		if isOnTreadmill and runAnimationTrack then
			runAnimationTrack:Play()
			runAnimationTrack:AdjustSpeed(1.2)
		end
	end
end

function TreadmillUIController.CreateDustParticles(character: Model, beltColor: Color3?)
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	local leftFoot = character:FindFirstChild("LeftFoot") or character:FindFirstChild("Left Leg")
	local rightFoot = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")

	if not rootPart then
		return
	end

	local color = beltColor or Color3.fromRGB(200, 200, 200)

	-- Partículas en pie izquierdo
	if leftFoot then
		local emitter1 = Instance.new("ParticleEmitter")
		emitter1.Name = "TreadmillDust"
		emitter1.Texture = "rbxassetid://241625539" -- Partícula circular simple
		emitter1.Color = ColorSequence.new(color)
		emitter1.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter1.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter1.Lifetime = NumberRange.new(0.3, 0.6)
		emitter1.Rate = 30
		emitter1.Speed = NumberRange.new(2, 5)
		emitter1.SpreadAngle = Vector2.new(45, 45)
		emitter1.VelocityInheritance = 0.1
		emitter1.Acceleration = Vector3.new(0, -5, 0)
		emitter1.Drag = 2
		emitter1.Parent = leftFoot
		dustParticles["Left"] = emitter1
	end

	-- Partículas en pie derecho
	if rightFoot then
		local emitter2 = Instance.new("ParticleEmitter")
		emitter2.Name = "TreadmillDust"
		emitter2.Texture = "rbxassetid://241625539"
		emitter2.Color = ColorSequence.new(color)
		emitter2.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter2.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter2.Lifetime = NumberRange.new(0.3, 0.6)
		emitter2.Rate = 30
		emitter2.Speed = NumberRange.new(2, 5)
		emitter2.SpreadAngle = Vector2.new(45, 45)
		emitter2.VelocityInheritance = 0.1
		emitter2.Acceleration = Vector3.new(0, -5, 0)
		emitter2.Drag = 2
		emitter2.Parent = rightFoot
		dustParticles["Right"] = emitter2
	end

	-- Partículas adicionales en el centro (estela)
	local centerEmitter = Instance.new("ParticleEmitter")
	centerEmitter.Name = "TreadmillTrail"
	centerEmitter.Texture = "rbxassetid://241625539"
	centerEmitter.Color = ColorSequence.new(color)
	centerEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0),
	})
	centerEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	centerEmitter.Lifetime = NumberRange.new(0.2, 0.4)
	centerEmitter.Rate = 20
	centerEmitter.Speed = NumberRange.new(1, 3)
	centerEmitter.SpreadAngle = Vector2.new(90, 90)
	centerEmitter.VelocityInheritance = 0
	centerEmitter.Acceleration = Vector3.new(0, -2, 0)
	centerEmitter.Drag = 3
	centerEmitter.Parent = rootPart
	dustParticles["Center"] = centerEmitter
end

function TreadmillUIController.ClearDustParticles(character: Model)
	for _, emitter in pairs(dustParticles) do
		if emitter and emitter.Parent then
			emitter.Enabled = false
			task.delay(1, function()
				if emitter.Parent then
					emitter:Destroy()
				end
			end)
		end
	end
	dustParticles = {}
end

-- ========== BURBUJAS ==========

function TreadmillUIController.SpawnBubble(bubbleId: number, multiplier: number, lifetime: number, color: Color3)
	if not bubbleContainer then
		return
	end

	-- Posición aleatoria en zona central (evitar bordes)
	local x = math.random(200, 800) -- ajustar según resolución
	local y = math.random(150, 600)

	-- Tamaño inicial
	local startSize = 100
	local endSize = 20

	local frame = Instance.new("Frame")
	frame.Name = `Bubble_{bubbleId}`
	frame.Size = UDim2.fromOffset(startSize, startSize)
	frame.Position = UDim2.fromOffset(x - startSize / 2, y - startSize / 2)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.ZIndex = 10
	frame.Parent = bubbleContainer

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 3
	stroke.Transparency = 0.3
	stroke.Parent = frame

	-- Brillo interno
	local glow = Instance.new("Frame")
	glow.Size = UDim2.fromScale(0.8, 0.8)
	glow.Position = UDim2.fromScale(0.1, 0.1)
	glow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	glow.BackgroundTransparency = 0.7
	glow.BorderSizePixel = 0
	glow.Parent = frame

	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(1, 0)
	glowCorner.Parent = glow

	-- Texto multiplicador
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = `{multiplier}x`
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextSize = 20
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextStrokeTransparency = 0.5
	textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	textLabel.Parent = frame

	-- Efecto de "respiración" (pulso)
	local pulseTween =
		TweenService:Create(frame, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			Size = UDim2.fromOffset(startSize * 1.05, startSize * 1.05),
		})
	pulseTween:Play()

	-- Animación de encogimiento
	local shrinkTween =
		TweenService:Create(frame, TweenInfo.new(lifetime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(endSize, endSize),
			Position = UDim2.fromOffset(x - endSize / 2, y - endSize / 2),
			BackgroundTransparency = 0.8,
		})
	shrinkTween:Play()

	-- Guardar referencia
	activeBubbles[bubbleId] = {
		frame = frame,
		multiplier = multiplier,
		endTime = os.clock() + lifetime,
		clicked = false,
		pulseTween = pulseTween,
		shrinkTween = shrinkTween,
	}

	-- Click handler
	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			TreadmillUIController.ClickBubble(bubbleId)
		end
	end)

	-- Touch para móvil
	frame.TouchTap:Connect(function()
		TreadmillUIController.ClickBubble(bubbleId)
	end)
end

function TreadmillUIController.ClickBubble(bubbleId: number)
	local bubble = activeBubbles[bubbleId]
	if not bubble or bubble.clicked then
		return
	end

	bubble.clicked = true

	-- Detener tweens
	if bubble.pulseTween then
		bubble.pulseTween:Cancel()
	end
	if bubble.shrinkTween then
		bubble.shrinkTween:Cancel()
	end

	-- Calcular si es perfect/good/miss basado en tamaño actual
	local currentSize = bubble.frame.AbsoluteSize.X
	local startSize = 100
	local endSize = 20
	local progress = 1 - (currentSize - endSize) / (startSize - endSize) -- 0 = recién spawneada, 1 = casi muerta

	local isPerfect = progress < 0.3 -- Primer 30% de vida = perfect
	local isGood = progress < 0.7 -- Primer 70% = good

	local result = isPerfect and "Perfect" or (isGood and "Good" or "Miss")

	-- Efecto visual
	if result == "Perfect" then
		perfectStreak += 1
		TreadmillUIController.ShowPerfectEffect(bubble.frame, bubble.multiplier)
	elseif result == "Good" then
		perfectStreak = 0
		TreadmillUIController.ShowGoodEffect(bubble.frame, bubble.multiplier)
	else
		perfectStreak = 0
		TreadmillUIController.ShowMissEffect(bubble.frame)
	end

	-- Notificar servidor (RemoteEvent para el nuevo sistema)
	local remotes = ReplicatedStorage.Remotes
	local clickEvent = remotes:FindFirstChild("BubbleClicked")
	if clickEvent then
		(clickEvent :: RemoteEvent):FireServer(bubbleId)
	end

	-- Actualizar UI
	sessionXP += isPerfect and math.floor(15 * bubble.multiplier) or (isGood and math.floor(10 * bubble.multiplier) or 0)

	local streakLabel = sessionFrame
		and sessionFrame:FindFirstChild("StatsFrame")
		and sessionFrame.StatsFrame:FindFirstChild("StreakLabel")
	if streakLabel then
		streakLabel.Text = `🔥 {perfectStreak}`
		streakLabel.TextColor3 = perfectStreak >= 5 and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(255, 200, 50)
	end

	local xpLabel = sessionFrame
		and sessionFrame:FindFirstChild("StatsFrame")
		and sessionFrame.StatsFrame:FindFirstChild("XPLabel")
	if xpLabel then
		xpLabel.Text = `⚡ +{sessionXP} XP`
	end

	-- Destruir burbuja con animación
	local destroyTween =
		TweenService:Create(bubble.frame, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Rotation = isPerfect and 360 or -360,
		})
	destroyTween:Play()

	destroyTween.Completed:Connect(function()
		if bubble.frame.Parent then
			bubble.frame:Destroy()
		end
		activeBubbles[bubbleId] = nil
	end)
end

-- Nuevo: callback cuando el servidor confirma el click en burbuja
function TreadmillUIController.OnBubbleClicked(bubbleId: number, multiplier: number, speedGain: number)
	-- Mostrar ganancia de velocidad
	local speedGainLabel = sessionFrame
		and sessionFrame:FindFirstChild("StatsFrame")
		and sessionFrame.StatsFrame:FindFirstChild("SpeedGainLabel")
	if not speedGainLabel then
		-- Crear label de ganancia de velocidad
		speedGainLabel = Instance.new("TextLabel")
		speedGainLabel.Name = "SpeedGainLabel"
		speedGainLabel.Size = UDim2.fromOffset(120, 24)
		speedGainLabel.BackgroundTransparency = 1
		speedGainLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
		speedGainLabel.TextSize = 14
		speedGainLabel.Font = Enum.Font.GothamBold
		speedGainLabel.Parent = sessionFrame:FindFirstChild("StatsFrame")
	end
	speedGainLabel.Text = `+{speedGain} vel`

	-- Animar el texto
	speedGainLabel.TextTransparency = 0
	local tween =
		TweenService:Create(speedGainLabel, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			TextTransparency = 1,
			Position = UDim2.fromOffset(speedGainLabel.Position.X.Offset, speedGainLabel.Position.Y.Offset - 30),
		})
	tween:Play()
	tween.Completed:Connect(function()
		speedGainLabel.Text = ""
	end)
end

-- Nuevo: callback cuando upgrade de cinta exitoso
function TreadmillUIController.OnUpgradeSuccess(data: any)
	if data.newLevel and data.speedBonus then
		-- Actualizar UI de nivel
		local levelLabel = sessionFrame:FindFirstChild("TreadmillName")
		if levelLabel then
			levelLabel.Text = levelLabel.Text .. ` [Nv.${data.newLevel}]`
		end

		-- Efecto visual de upgrade
		local upgradeText = Instance.new("TextLabel")
		upgradeText.Size = UDim2.fromOffset(200, 50)
		upgradeText.Position = UDim2.new(0.5, -100, 0.5, -100)
		upgradeText.BackgroundTransparency = 1
		upgradeText.Text = `¡CINTA MEJORADA A NIVEL ${data.newLevel}!`
		upgradeText.TextColor3 = Color3.fromRGB(255, 215, 0)
		upgradeText.TextSize = 24
		upgradeText.Font = Enum.Font.GothamBold
		upgradeText.TextStrokeTransparency = 0
		upgradeText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		upgradeText.ZIndex = 30
		upgradeText.Parent = bubbleContainer

		local tween =
			TweenService:Create(upgradeText, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, -100, 0.5, -150),
				TextTransparency = 1,
			})
		tween:Play()
		tween.Completed:Connect(function()
			upgradeText:Destroy()
		end)
	end
end

function TreadmillUIController.ShowPerfectEffect(frame: Frame, multiplier: number)
	-- Partículas de explosión perfecta
	for i = 1, 8 do
		local particle = Instance.new("Frame")
		particle.Size = UDim2.fromOffset(8, 8)
		particle.Position = UDim2.fromScale(0.5, 0.5)
		particle.AnchorPoint = Vector2.new(0.5, 0.5)
		particle.BackgroundColor3 = Color3.fromRGB(255, 255, 100)
		particle.BorderSizePixel = 0
		particle.Parent = bubbleContainer

		local pc = Instance.new("UICorner")
		pc.CornerRadius = UDim.new(1, 0)
		pc.Parent = particle

		local angle = (i / 8) * math.pi * 2
		local distance = 80
		local targetPos = UDim2.fromOffset(
			frame.AbsolutePosition.X + frame.AbsoluteSize.X / 2 + math.cos(angle) * distance,
			frame.AbsolutePosition.Y + frame.AbsoluteSize.Y / 2 + math.sin(angle) * distance
		)

		local tween =
			TweenService:Create(particle, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = targetPos,
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
			})
		tween:Play()
		tween.Completed:Connect(function()
			particle:Destroy()
		end)
	end

	-- Texto "PERFECTO!"
	local perfectText = Instance.new("TextLabel")
	perfectText.Size = UDim2.fromOffset(120, 40)
	perfectText.Position =
		UDim2.fromOffset(frame.AbsolutePosition.X + frame.AbsoluteSize.X / 2 - 60, frame.AbsolutePosition.Y - 50)
	perfectText.BackgroundTransparency = 1
	perfectText.Text = "¡PERFECTO!"
	perfectText.TextColor3 = Color3.fromRGB(255, 255, 100)
	perfectText.TextSize = 18
	perfectText.Font = Enum.Font.GothamBold
	perfectText.TextStrokeTransparency = 0
	perfectText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	perfectText.ZIndex = 20
	perfectText.Parent = bubbleContainer

	local tween =
		TweenService:Create(perfectText, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(perfectText.Position.X.Offset, perfectText.Position.Y.Offset - 60),
			TextTransparency = 1,
		})
	tween:Play()
	tween.Completed:Connect(function()
		perfectText:Destroy()
	end)
end

function TreadmillUIController.ShowGoodEffect(frame: Frame, multiplier: number)
	local goodText = Instance.new("TextLabel")
	goodText.Size = UDim2.fromOffset(80, 30)
	goodText.Position =
		UDim2.fromOffset(frame.AbsolutePosition.X + frame.AbsoluteSize.X / 2 - 40, frame.AbsolutePosition.Y - 40)
	goodText.BackgroundTransparency = 1
	goodText.Text = "¡BIEN!"
	goodText.TextColor3 = Color3.fromRGB(100, 255, 150)
	goodText.TextSize = 16
	goodText.Font = Enum.Font.GothamBold
	goodText.ZIndex = 20
	goodText.Parent = bubbleContainer

	local tween = TweenService:Create(goodText, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(goodText.Position.X.Offset, goodText.Position.Y.Offset - 40),
		TextTransparency = 1,
	})
	tween:Play()
	tween.Completed:Connect(function()
		goodText:Destroy()
	end)
end

function TreadmillUIController.ShowMissEffect(frame: Frame)
	local missText = Instance.new("TextLabel")
	missText.Size = UDim2.fromOffset(80, 30)
	missText.Position =
		UDim2.fromOffset(frame.AbsolutePosition.X + frame.AbsoluteSize.X / 2 - 40, frame.AbsolutePosition.Y - 40)
	missText.BackgroundTransparency = 1
	missText.Text = "¡FALLADO!"
	missText.TextColor3 = Color3.fromRGB(255, 100, 100)
	missText.TextSize = 16
	missText.Font = Enum.Font.GothamBold
	missText.ZIndex = 20
	missText.Parent = bubbleContainer

	local tween = TweenService:Create(missText, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(missText.Position.X.Offset, missText.Position.Y.Offset - 40),
		TextTransparency = 1,
	})
	tween:Play()
	tween.Completed:Connect(function()
		missText:Destroy()
	end)
end

function TreadmillUIController.ShowPopEffect(data: any)
	-- Efecto adicional del servidor (opcional)
end

function TreadmillUIController.ShowServerMissEffect(bubbleId: number)
	local bubble = activeBubbles[bubbleId]
	if bubble and bubble.frame and bubble.frame.Parent then
		TreadmillUIController.ShowMissEffect(bubble.frame)
		activeBubbles[bubbleId] = nil
	end
end

return TreadmillUIController
