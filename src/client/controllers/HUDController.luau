--[[
	HUDController - Interfaz principal del jugador
	Velocidad, dinero, botín, sector, nivel, progreso
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)

local HUDController = {}

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Referencias UI
local screenGui: ScreenGui?
local mainFrame: Frame?
local speedLabel: TextLabel?
local speedBar: Frame?
local speedProgressLabel: TextLabel?
local moneyLabel: TextLabel?
local levelLabel: TextLabel?
local sectorLabel: TextLabel?
local lootFrame: Frame?
local lootLabel: TextLabel?
local lootValueLabel: TextLabel?

-- Estado local
local currentProfile: any = nil
local currentSpeedProgress = 0
local targetSpeedProgress = 0

function HUDController.Initialize()
	print("[HUDController] Inicializando...")

	-- Crear UI
	HUDController.CreateUI()

	-- Escuchar actualizaciones de perfil
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	remotes.ProfileUpdated.OnClientEvent:Connect(function(profile)
		currentProfile = profile
		HUDController.UpdateAll(profile)
	end)

	-- Solicitar perfil inicial
	local requestProfile = remotes:WaitForChild("RequestProfile")
	local profile = requestProfile:InvokeServer()
	if profile then
		currentProfile = profile
		HUDController.UpdateAll(profile)
	end

	-- Loop de animación de barra de progreso
	RunService.Heartbeat:Connect(function(dt)
		if currentSpeedProgress ~= targetSpeedProgress then
			currentSpeedProgress = Utils.lerp(currentSpeedProgress, targetSpeedProgress, dt * 5)
			if speedBar then
				speedBar.Size = UDim2.fromScale(currentSpeedProgress / 100, 1)
			end
		end
	end)

	print("[HUDController] Listo")
end

function HUDController.CreateUI()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "HUD"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui

	-- Frame principal (esquina superior izquierda)
	mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.fromOffset(280, 180)
	mainFrame.Position = UDim2.fromOffset(20, 20)
	mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	mainFrame.BackgroundTransparency = 0.15
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = mainFrame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(80, 80, 100)
	stroke.Thickness = 1.5
	stroke.Transparency = 0.5
	stroke.Parent = mainFrame

	-- Layout
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.Parent = mainFrame

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 12)
	padding.PaddingLeft = UDim.new(0, 16)
	padding.PaddingRight = UDim.new(0, 16)
	padding.Parent = mainFrame

	-- ========== VELOCIDAD ==========
	local speedFrame = Instance.new("Frame")
	speedFrame.Name = "SpeedFrame"
	speedFrame.Size = UDim2.new(1, 0, 0, 50)
	speedFrame.BackgroundTransparency = 1
	speedFrame.Parent = mainFrame

	local speedLayout = Instance.new("UIListLayout")
	speedLayout.FillDirection = Enum.FillDirection.Horizontal
	speedLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	speedLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	speedLayout.Padding = UDim.new(0, 10)
	speedLayout.Parent = speedFrame

	-- Icono velocidad
	local speedIcon = Instance.new("TextLabel")
	speedIcon.Name = "SpeedIcon"
	speedIcon.Size = UDim2.fromOffset(32, 32)
	speedIcon.BackgroundTransparency = 1
	speedIcon.Text = "⚡"
	speedIcon.TextSize = 28
	speedIcon.Font = Enum.Font.GothamBold
	speedIcon.Parent = speedFrame

	-- Info velocidad
	local speedInfo = Instance.new("Frame")
	speedInfo.Name = "SpeedInfo"
	speedInfo.Size = UDim2.new(1, -42, 1, 0)
	speedInfo.BackgroundTransparency = 1
	speedInfo.Parent = speedFrame

	local speedInfoLayout = Instance.new("UIListLayout")
	speedInfoLayout.Padding = UDim.new(0, 2)
	speedInfoLayout.Parent = speedInfo

	-- Label velocidad + nivel
	speedLabel = Instance.new("TextLabel")
	speedLabel.Name = "SpeedLabel"
	speedLabel.Size = UDim2.new(1, 0, 0, 22)
	speedLabel.BackgroundTransparency = 1
	speedLabel.Text = "Velocidad: 16  (Nivel 1)"
	speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	speedLabel.TextSize = 16
	speedLabel.Font = Enum.Font.GothamBold
	speedLabel.TextXAlignment = Enum.TextXAlignment.Left
	speedLabel.Parent = speedInfo

	-- Barra de progreso
	local progressBg = Instance.new("Frame")
	progressBg.Name = "ProgressBg"
	progressBg.Size = UDim2.new(1, 0, 0, 14)
	progressBg.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
	progressBg.BorderSizePixel = 0
	progressBg.Parent = speedInfo

	local progressCorner = Instance.new("UICorner")
	progressCorner.CornerRadius = UDim.new(1, 0)
	progressCorner.Parent = progressBg

	speedBar = Instance.new("Frame")
	speedBar.Name = "SpeedBar"
	speedBar.Size = UDim2.fromScale(0, 1)
	speedBar.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
	speedBar.BorderSizePixel = 0
	speedBar.Parent = progressBg

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(1, 0)
	barCorner.Parent = speedBar

	speedProgressLabel = Instance.new("TextLabel")
	speedProgressLabel.Name = "ProgressLabel"
	speedProgressLabel.Size = UDim2.fromScale(1, 1)
	speedProgressLabel.BackgroundTransparency = 1
	speedProgressLabel.Text = "0%"
	speedProgressLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	speedProgressLabel.TextSize = 11
	speedProgressLabel.Font = Enum.Font.GothamMedium
	speedProgressLabel.Parent = progressBg

	-- ========== DINERO ==========
	local moneyFrame = Instance.new("Frame")
	moneyFrame.Name = "MoneyFrame"
	moneyFrame.Size = UDim2.new(1, 0, 0, 30)
	moneyFrame.BackgroundTransparency = 1
	moneyFrame.Parent = mainFrame

	local moneyLayout = Instance.new("UIListLayout")
	moneyLayout.FillDirection = Enum.FillDirection.Horizontal
	moneyLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	moneyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	moneyLayout.Padding = UDim.new(0, 8)
	moneyLayout.Parent = moneyFrame

	local moneyIcon = Instance.new("TextLabel")
	moneyIcon.Size = UDim2.fromOffset(24, 24)
	moneyIcon.BackgroundTransparency = 1
	moneyIcon.Text = "💰"
	moneyIcon.TextSize = 22
	moneyIcon.Parent = moneyFrame

	moneyLabel = Instance.new("TextLabel")
	moneyLabel.Name = "MoneyLabel"
	moneyLabel.Size = UDim2.new(1, -32, 1, 0)
	moneyLabel.BackgroundTransparency = 1
	moneyLabel.Text = "Dinero: $0"
	moneyLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
	moneyLabel.TextSize = 18
	moneyLabel.Font = Enum.Font.GothamBold
	moneyLabel.TextXAlignment = Enum.TextXAlignment.Left
	moneyLabel.Parent = moneyFrame

	-- ========== SECTOR ==========
	local sectorFrame = Instance.new("Frame")
	sectorFrame.Name = "SectorFrame"
	sectorFrame.Size = UDim2.new(1, 0, 0, 28)
	sectorFrame.BackgroundTransparency = 1
	sectorFrame.Parent = mainFrame

	local sectorLayout = Instance.new("UIListLayout")
	sectorLayout.FillDirection = Enum.FillDirection.Horizontal
	sectorLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	sectorLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	sectorLayout.Padding = UDim.new(0, 8)
	sectorLayout.Parent = sectorFrame

	local sectorIcon = Instance.new("TextLabel")
	sectorIcon.Size = UDim2.fromOffset(24, 24)
	sectorIcon.BackgroundTransparency = 1
	sectorIcon.Text = "🏪"
	sectorIcon.TextSize = 20
	sectorIcon.Parent = sectorFrame

	sectorLabel = Instance.new("TextLabel")
	sectorLabel.Name = "SectorLabel"
	sectorLabel.Size = UDim2.new(1, -32, 1, 0)
	sectorLabel.BackgroundTransparency = 1
	sectorLabel.Text = "Sector: BARRIO POBRE"
	sectorLabel.TextColor3 = Color3.fromRGB(104, 201, 71)
	sectorLabel.TextSize = 15
	sectorLabel.Font = Enum.Font.GothamMedium
	sectorLabel.TextXAlignment = Enum.TextXAlignment.Left
	sectorLabel.Parent = sectorFrame

	-- ========== BOTÍN (cuando lleva) ==========
	lootFrame = Instance.new("Frame")
	lootFrame.Name = "LootFrame"
	lootFrame.Size = UDim2.new(1, 0, 0, 40)
	lootFrame.BackgroundColor3 = Color3.fromRGB(255, 200, 40)
	lootFrame.BackgroundTransparency = 0.1
	lootFrame.BorderSizePixel = 0
	lootFrame.Visible = false
	lootFrame.Parent = mainFrame

	local lootCorner = Instance.new("UICorner")
	lootCorner.CornerRadius = UDim.new(0, 8)
	lootCorner.Parent = lootFrame

	local lootStroke = Instance.new("UIStroke")
	lootStroke.Color = Color3.fromRGB(255, 200, 40)
	lootStroke.Thickness = 2
	lootStroke.Parent = lootFrame

	local lootLayout = Instance.new("UIListLayout")
	lootLayout.Padding = UDim.new(0, 2)
	lootLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lootLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	lootLayout.Parent = lootFrame

	lootLabel = Instance.new("TextLabel")
	lootLabel.Name = "LootLabel"
	lootLabel.Size = UDim2.new(1, -20, 0, 20)
	lootLabel.BackgroundTransparency = 1
	lootLabel.Text = "🎒 LLEVAS BOTÍN"
	lootLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	lootLabel.TextSize = 14
	lootLabel.Font = Enum.Font.GothamBold
	lootLabel.Parent = lootFrame

	lootValueLabel = Instance.new("TextLabel")
	lootValueLabel.Name = "LootValueLabel"
	lootValueLabel.Size = UDim2.new(1, -20, 0, 18)
	lootValueLabel.BackgroundTransparency = 1
	lootValueLabel.Text = "Valor: $0  |  Entrega en LOBBY SEGURO"
	lootValueLabel.TextColor3 = Color3.fromRGB(255, 255, 200)
	lootValueLabel.TextSize = 12
	lootValueLabel.Font = Enum.Font.GothamMedium
	lootValueLabel.Parent = lootFrame
end

function HUDController.UpdateAll(profile: any)
	if not profile then
		return
	end

	-- Velocidad
	local speed = profile.currentSpeed or 16
	local level = profile.speedLevel or 1
	local progress = profile.speedProgress or 0

	if speedLabel then
		speedLabel.Text = `Velocidad: {speed}  (Nivel {level})`
	end

	targetSpeedProgress = progress
	if speedProgressLabel then
		speedProgressLabel.Text = `{math.floor(progress)}%`
	end

	-- Dinero
	local money = profile.money or 0
	if moneyLabel then
		moneyLabel.Text = `Dinero: ${Utils.formatNumber(money)}`
	end

	-- Sector
	local sectorId = profile.currentSector or 1
	local sectorNames = { "BARRIO POBRE", "AVENIDA COMERCIAL", "CENTRO FINANCIERO", "ALTA SEGURIDAD" }
	local sectorColors = {
		Color3.fromRGB(104, 201, 71),
		Color3.fromRGB(44, 190, 177),
		Color3.fromRGB(231, 151, 76),
		Color3.fromRGB(157, 120, 220),
	}

	if sectorLabel then
		sectorLabel.Text = `Sector: {sectorNames[sectorId] or "DESCONOCIDO"}`
		sectorLabel.TextColor3 = sectorColors[sectorId] or Color3.fromRGB(255, 255, 255)
	end

	-- Botín
	local llevaBotin = player:GetAttribute("LlevaBotin") or false
	local valorBotin = player:GetAttribute("ValorBotin") or 0

	if lootFrame then
		lootFrame.Visible = llevaBotin
		if llevaBotin and lootValueLabel then
			lootValueLabel.Text = `Valor: ${Utils.formatNumber(valorBotin)}  |  Entrega en LOBBY SEGURO`

			-- Animación de pulso
			local tween = TweenService:Create(
				lootFrame,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{
					BackgroundTransparency = 0.3,
				}
			)
			tween:Play()
		end
	end
end

function HUDController.ShowNotification(message: string, ntype: string?)
	local notifyEvent = ReplicatedStorage.Remotes:FindFirstChild("Notify")
	if notifyEvent then
		-- La notificación la maneja NotificationController
	end
end

return HUDController
