--[[
	CaseUIController - Animación de ruleta estilo CS2 / Case Opening
	Rodillo que gira y frena con efecto de rareza
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)
local CaseConfig = require(ReplicatedStorage.Shared.CaseConfig) -- Se copiará

local CaseUIController = {}

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui: ScreenGui?
local mainFrame: Frame?
local rollFrame: Frame?
local itemContainer: Frame?
local resultFrame: Frame?
local closeBtn: TextButton?
local glowPulse: Tween?
local isAnimating = false
local currentCaseId: string?
local rollItems: { Frame } = {}

function CaseUIController.Initialize()
	print("[CaseUIController] Inicializando...")

	CaseUIController.CreateUI()

	-- Escuchar evento de apertura
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	remotes.ShowCaseAnimation.OnClientEvent:Connect(function(caseId: string, rewardId: string, isEvolved: boolean)
		CaseUIController.PlayAnimation(caseId, rewardId, isEvolved)
	end)

	remotes.CaseResult.OnClientEvent:Connect(function(data: any)
		CaseUIController.ShowResult(data)
	end)

	print("[CaseUIController] Listo")
end

function CaseUIController.CreateUI()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CaseUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Enabled = false
	screenGui.Parent = playerGui

	-- Backdrop
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	backdrop.BackgroundTransparency = 0.7
	backdrop.Parent = screenGui

	backdrop.InputBegan:Connect(function()
		if not isAnimating then
			CaseUIController.Close()
		end
	end)

	-- Panel principal
	mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.fromOffset(700, 450)
	mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 20)
	corner.Parent = mainFrame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(80, 120, 180)
	stroke.Thickness = 3
	stroke.Parent = mainFrame

	-- Header
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 80)
	header.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	header.BorderSizePixel = 0
	header.Parent = mainFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 20)
	headerCorner.Parent = header

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 20)
	headerFix.Position = UDim2.fromScale(0, 1)
	headerFix.AnchorPoint = Vector2.new(0, 1)
	headerFix.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	headerFix.BorderSizePixel = 0
	headerFix.Parent = header

	-- Título caso
	local caseTitle = Instance.new("TextLabel")
	caseTitle.Name = "CaseTitle"
	caseTitle.Size = UDim2.new(1, -100, 1, 0)
	caseTitle.Position = UDim2.fromOffset(30, 0)
	caseTitle.BackgroundTransparency = 1
	caseTitle.Text = "Caja Común"
	caseTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	caseTitle.TextSize = 28
	caseTitle.Font = Enum.Font.GothamBold
	caseTitle.TextXAlignment = Enum.TextXAlignment.Left
	caseTitle.Parent = header

	-- Botón cerrar
	closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseBtn"
	closeBtn.Size = UDim2.fromOffset(50, 50)
	closeBtn.Position = UDim2.new(1, -60, 0.5, -25)
	closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
	closeBtn.BackgroundTransparency = 0.2
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextSize = 22
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.Visible = false
	closeBtn.Parent = header

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(1, 0)
	closeCorner.Parent = closeBtn

	closeBtn.MouseButton1Click:Connect(CaseUIController.Close)

	-- Área de rodillo
	rollFrame = Instance.new("Frame")
	rollFrame.Name = "RollFrame"
	rollFrame.Size = UDim2.new(1, -40, 0, 180)
	rollFrame.Position = UDim2.fromOffset(20, 100)
	rollFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
	rollFrame.BorderSizePixel = 0
	rollFrame.ClipsDescendants = true
	rollFrame.Parent = mainFrame

	local rollCorner = Instance.new("UICorner")
	rollCorner.CornerRadius = UDim.new(0, 16)
	rollCorner.Parent = rollFrame

	local rollStroke = Instance.new("UIStroke")
	rollStroke.Color = Color3.fromRGB(60, 60, 80)
	rollStroke.Thickness = 2
	rollStroke.Parent = rollFrame

	-- Contenedor de items (se mueve horizontalmente)
	itemContainer = Instance.new("Frame")
	itemContainer.Name = "ItemContainer"
	itemContainer.Size = UDim2.fromScale(1, 1)
	itemContainer.BackgroundTransparency = 1
	itemContainer.Parent = rollFrame

	-- Línea central (donde cae el item)
	local centerLine = Instance.new("Frame")
	centerLine.Name = "CenterLine"
	centerLine.Size = UDim2.new(0, 4, 1, 0)
	centerLine.Position = UDim2.fromScale(0.5, 0)
	centerLine.AnchorPoint = Vector2.new(0.5, 0)
	centerLine.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
	centerLine.BorderSizePixel = 0
	centerLine.ZIndex = 10
	centerLine.Parent = rollFrame

	-- Efecto glow en línea central
	local centerGlow = Instance.new("Frame")
	centerGlow.Size = UDim2.new(0, 60, 1, 0)
	centerGlow.Position = UDim2.fromScale(0.5, 0)
	centerGlow.AnchorPoint = Vector2.new(0.5, 0)
	centerGlow.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
	centerGlow.BackgroundTransparency = 0.9
	centerGlow.BorderSizePixel = 0
	centerGlow.ZIndex = 5
	centerGlow.Parent = rollFrame

	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(0, 30)
	glowCorner.Parent = centerGlow

	-- Pulso en glow
	glowPulse =
		TweenService:Create(centerGlow, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			BackgroundTransparency = 0.7,
			Size = UDim2.new(0, 80, 1, 0),
		})

	-- Panel de resultado (inicialmente oculto)
	resultFrame = Instance.new("Frame")
	resultFrame.Name = "ResultFrame"
	resultFrame.Size = UDim2.new(1, -40, 0, 200)
	resultFrame.Position = UDim2.fromOffset(20, 300)
	resultFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	resultFrame.BorderSizePixel = 0
	resultFrame.Visible = false
	resultFrame.Parent = mainFrame

	local resultCorner = Instance.new("UICorner")
	resultCorner.CornerRadius = UDim.new(0, 16)
	resultCorner.Parent = resultFrame

	local resultStroke = Instance.new("UIStroke")
	resultStroke.Thickness = 2
	resultStroke.Parent = resultFrame

	local resultLayout = Instance.new("UIListLayout")
	resultLayout.Padding = UDim.new(0, 16)
	resultLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	resultLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	resultLayout.Parent = resultFrame

	-- Item grande
	local resultItem = Instance.new("Frame")
	resultItem.Name = "ResultItem"
	resultItem.Size = UDim2.fromOffset(140, 140)
	resultItem.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	resultItem.BorderSizePixel = 0
	resultItem.Parent = resultFrame

	local riCorner = Instance.new("UICorner")
	riCorner.CornerRadius = UDim.new(0, 20)
	riCorner.Parent = resultItem

	local riStroke = Instance.new("UIStroke")
	riStroke.Thickness = 3
	riStroke.Parent = resultItem

	local resultItemLabel = Instance.new("TextLabel")
	resultItemLabel.Name = "Label"
	resultItemLabel.Size = UDim2.fromScale(1, 1)
	resultItemLabel.BackgroundTransparency = 1
	resultItemLabel.Text = "Item"
	resultItemLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	resultItemLabel.TextSize = 20
	resultItemLabel.Font = Enum.Font.GothamBold
	resultItemLabel.TextWrapped = true
	resultItemLabel.Parent = resultItem

	-- Rareza tag
	local rarityTag = Instance.new("TextLabel")
	rarityTag.Name = "RarityTag"
	rarityTag.Size = UDim2.new(1, 0, 0, 30)
	rarityTag.BackgroundTransparency = 1
	rarityTag.Text = "RARO"
	rarityTag.TextColor3 = Color3.fromRGB(80, 150, 255)
	rarityTag.TextSize = 18
	rarityTag.Font = Enum.Font.GothamBold
	rarityTag.Parent = resultFrame

	-- Valor
	local valueLabel = Instance.new("TextLabel")
	valueLabel.Name = "ValueLabel"
	valueLabel.Size = UDim2.new(1, 0, 0, 24)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = "Valor: $100"
	valueLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
	valueLabel.TextSize = 16
	valueLabel.Font = Enum.Font.GothamMedium
	valueLabel.Parent = resultFrame

	-- Botón continuar
	local continueBtn = Instance.new("TextButton")
	continueBtn.Name = "ContinueBtn"
	continueBtn.Size = UDim2.fromOffset(180, 48)
	continueBtn.BackgroundColor3 = Color3.fromRGB(80, 150, 255)
	continueBtn.Text = "CONTINUAR"
	continueBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	continueBtn.TextSize = 16
	continueBtn.Font = Enum.Font.GothamBold
	continueBtn.Parent = resultFrame

	local cbCorner = Instance.new("UICorner")
	cbCorner.CornerRadius = UDim.new(0, 12)
	cbCorner.Parent = continueBtn

	continueBtn.MouseButton1Click:Connect(function()
		CaseUIController.ContinueAnimation()
	end)
end

function CaseUIController.PlayAnimation(caseId: string, rewardId: string, isEvolved: boolean)
	if isAnimating then
		return
	end
	isAnimating = true
	currentCaseId = caseId

	-- Configurar UI
	if screenGui then
		screenGui.Enabled = true
	end
	if resultFrame then
		resultFrame.Visible = false
	end
	if closeBtn then
		closeBtn.Visible = false
	end

	-- Obtener config del caso
	local caseCfg = nil
	if CaseConfig and CaseConfig.cases then
		for _, c in ipairs(CaseConfig.cases) do
			if c.id == caseId then
				caseCfg = c
				break
			end
		end
	end

	if caseCfg then
		local titleLabel = mainFrame
			and mainFrame:FindFirstChild("Header")
			and mainFrame.Header:FindFirstChild("CaseTitle")
		if titleLabel then
			titleLabel.Text = caseCfg.name
		end
	end

	-- Limpiar items anteriores
	for _, item in ipairs(rollItems) do
		if item.Parent then
			item:Destroy()
		end
	end
	rollItems = {}

	-- Generar items para el rodillo (basado en loot table)
	local lootTable = caseCfg and caseCfg.lootTable or {}
	local displayItems = {}

	-- Añadir items del loot table (repetidos para llenar)
	for _, entry in ipairs(lootTable) do
		table.insert(displayItems, entry)
	end

	-- Duplicar para tener suficientes items
	while #displayItems < 50 do
		for _, entry in ipairs(lootTable) do
			table.insert(displayItems, entry)
			if #displayItems >= 50 then
				break
			end
		end
	end

	-- Asegurar que el reward esté en posición ganadora (índice 25 aprox)
	local rewardIndex = 25
	for i, entry in ipairs(displayItems) do
		if entry.productId == rewardId and entry.isEvolved == isEvolved then
			-- Mover a posición rewardIndex
			displayItems[i], displayItems[rewardIndex] = displayItems[rewardIndex], displayItems[i]
			break
		end
	end

	-- Crear frames de items
	local itemWidth = 120
	local spacing = 10
	local totalWidth = #displayItems * (itemWidth + spacing)

	itemContainer.Size = UDim2.fromOffset(totalWidth, 180)
	itemContainer.Position = UDim2.fromOffset(0, 0)

	for i, entry in ipairs(displayItems) do
		local itemFrame = CaseUIController.CreateItemFrame(entry, itemWidth)
		itemFrame.Position = UDim2.fromOffset((i - 1) * (itemWidth + spacing) + spacing / 2, 15)
		itemFrame.Parent = itemContainer
		table.insert(rollItems, itemFrame)
	end

	-- Calcular posición final (centrar item 25 en el centro)
	local targetX = -(
		(rewardIndex - 1) * (itemWidth + spacing)
		+ spacing / 2
		- (rollFrame.AbsoluteSize.X / 2)
		+ itemWidth / 2
	)

	-- Animación de rodillo estilo CS2
	local animationDuration = caseCfg and caseCfg.animationDuration or 5

	-- Fase 1: Aceleración rápida
	local phase1 =
		TweenService:Create(itemContainer, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(targetX - 2000, 0),
		})

	-- Fase 2: Velocidad constante
	local phase2 = TweenService:Create(
		itemContainer,
		TweenInfo.new(animationDuration - 1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
		{
			Position = UDim2.fromOffset(targetX - 100, 0),
		}
	)

	-- Fase 3: Desaceleración con overshoot
	local phase3 =
		TweenService:Create(itemContainer, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(targetX + 20, 0),
		})

	-- Fase 4: Rebote final
	local phase4 =
		TweenService:Create(itemContainer, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(targetX, 0),
		})

	-- Reproducir sonido de inicio
	CaseUIController.PlaySound("rollStart")

	-- Sonido de tick durante el rodillo
	local tickConnection
	tickConnection = RunService.Heartbeat:Connect(function()
		if not isAnimating then
			tickConnection:Disconnect()
		end
	end)

	-- Ejecutar secuencia
	phase1:Play()
	phase1.Completed:Connect(function()
		phase2:Play()
		phase2.Completed:Connect(function()
			phase3:Play()
			phase3.Completed:Connect(function()
				phase4:Play()
				phase4.Completed:Connect(function()
					CaseUIController.OnAnimationComplete(rewardId, isEvolved)
				end)
			end)
		end)
	end)

	-- Efecto visual en línea central
	glowPulse:Play()
end

function CaseUIController.CreateItemFrame(entry: any, width: number): Frame
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(width, 150)
	frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	frame.BorderSizePixel = 0

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = entry.rarity and Constants.RARITY_COLORS[entry.rarity] or Color3.fromRGB(100, 100, 100)
	stroke.Thickness = entry.isEvolved and 3 or 1.5
	stroke.Transparency = 0.3
	stroke.Parent = frame

	-- Glow para evolucionados
	if entry.isEvolved then
		local glow = Instance.new("Frame")
		glow.Size = UDim2.fromScale(1, 1)
		glow.BackgroundTransparency = 0.8
		glow.BackgroundColor3 = stroke.Color
		glow.BorderSizePixel = 0
		glow.Parent = frame

		local gc = Instance.new("UICorner")
		gc.CornerRadius = UDim.new(0, 12)
		gc.Parent = glow

		-- Animación de brillo
		TweenService:Create(glow, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			BackgroundTransparency = 0.5,
		}):Play()
	end

	-- Nombre
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -10, 0, 50)
	nameLabel.Position = UDim2.fromOffset(5, 5)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = entry.evolvedName or entry.productId
	nameLabel.TextColor3 = entry.rarity and Constants.RARITY_COLORS[entry.rarity] or Color3.fromRGB(255, 255, 255)
	nameLabel.TextSize = 13
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextWrapped = true
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	nameLabel.TextYAlignment = Enum.TextYAlignment.Top
	nameLabel.Parent = frame

	-- Tag rareza
	local rarityTag = Instance.new("TextLabel")
	rarityTag.Size = UDim2.new(1, -10, 0, 20)
	rarityTag.Position = UDim2.fromOffset(5, 125)
	rarityTag.BackgroundTransparency = 1
	rarityTag.Text = entry.rarity and Constants.RARITY_CHAT_TAGS[entry.rarity] or ""
	rarityTag.TextColor3 = entry.rarity and Constants.RARITY_COLORS[entry.rarity] or Color3.fromRGB(150, 150, 150)
	rarityTag.TextSize = 11
	rarityTag.Font = Enum.Font.GothamMedium
	rarityTag.TextXAlignment = Enum.TextXAlignment.Center
	rarityTag.Parent = frame

	return frame
end

function CaseUIController.OnAnimationComplete(rewardId: string, isEvolved: boolean)
	isAnimating = false
	glowPulse:Pause()

	-- Efecto de "aterrizaje"
	local centerItem = rollItems[25] -- El item centrado
	if centerItem then
		-- Pop animation
		local popTween =
			TweenService:Create(centerItem, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(140, 170),
			})
		popTween:Play()

		-- Efecto de rareza
		local stroke = centerItem:FindFirstChild("UIStroke")
		if stroke then
			local rarity = isEvolved and "Legendary" or "Epic"
			stroke.Color = Constants.RARITY_COLORS[rarity]
			stroke.Thickness = 4

			-- Pulse
			TweenService
				:Create(stroke, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 3, true), {
					Thickness = 6,
					Transparency = 0,
				})
				:Play()
		end
	end

	-- Sonido según rareza
	CaseUIController.PlaySound(isEvolved and "LegendaryReveal" or "EpicReveal")

	-- Mostrar resultado después de un delay
	task.wait(0.8)
	CaseUIController.ShowResultFrame(rewardId, isEvolved)
end

function CaseUIController.ShowResultFrame(rewardId: string, isEvolved: boolean)
	if not resultFrame then
		return
	end

	-- Encontrar info del producto
	local productName = rewardId
	local rarity = "Common"
	local value = 100
	local rarityColor = Color3.fromRGB(180, 180, 180)

	-- Buscar en configs (simplificado)
	if isEvolved then
		rarity = "Legendary"
		rarityColor = Constants.RARITY_COLORS.Legendary
		productName = rewardId:gsub("_", " ")
		value = 5000
	else
		rarity = "Rare"
		rarityColor = Constants.RARITY_COLORS.Rare
		value = 500
	end

	-- Configurar frame resultado
	local resultItem = resultFrame:FindFirstChild("ResultItem")
	local resultStroke = resultItem and resultItem:FindFirstChild("UIStroke")
	local resultLabel = resultItem and resultItem:FindFirstChild("Label")
	local rarityTag = resultFrame:FindFirstChild("RarityTag")
	local valueLabel = resultFrame:FindFirstChild("ValueLabel")

	if resultItem then
		resultItem.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	end
	if resultStroke then
		resultStroke.Color = rarityColor
		resultStroke.Thickness = 4
		-- Animar grosor
		TweenService
			:Create(resultStroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				Thickness = 6,
			})
			:Play()
	end
	if resultLabel then
		resultLabel.Text = productName
		resultLabel.TextColor3 = rarityColor
	end
	if rarityTag then
		rarityTag.Text = Constants.RARITY_CHAT_TAGS[rarity] or rarity
		rarityTag.TextColor3 = rarityColor
	end
	if valueLabel then
		valueLabel.Text = `Valor: ${Utils.formatNumber(value)}`
	end

	-- Animar entrada
	resultFrame.Visible = true
	resultFrame.Size = UDim2.new(1, -40, 0, 0)
	resultFrame.BackgroundTransparency = 1

	local appearTween =
		TweenService:Create(resultFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, -40, 0, 200),
			BackgroundTransparency = 0,
		})
	appearTween:Play()

	-- Efecto de partículas si es legendario/diamante
	if rarity == "Legendary" or rarity == "Diamond" then
		CaseUIController.SpawnConfetti(rarityColor)
	end

	-- Mostrar botón cerrar
	if closeBtn then
		closeBtn.Visible = true
		closeBtn.BackgroundTransparency = 1
		TweenService:Create(closeBtn, TweenInfo.new(0.3), { BackgroundTransparency = 0.2 }):Play()
	end
end

function CaseUIController.SpawnConfetti(color: Color3)
	if not screenGui then
		return
	end

	for i = 1, 50 do
		local confetti = Instance.new("Frame")
		confetti.Size = UDim2.fromOffset(math.random(6, 12), math.random(6, 12))
		confetti.Position = UDim2.fromScale(0.5, 0.1)
		confetti.AnchorPoint = Vector2.new(0.5, 0.5)
		confetti.BackgroundColor3 = color
		confetti.BorderSizePixel = 0
		confetti.Rotation = math.random(0, 360)
		confetti.ZIndex = 20
		confetti.Parent = screenGui

		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 2)
		cc.Parent = confetti

		local targetX = math.random(-400, 400)
		local targetY = math.random(200, 500)
		local targetRot = math.random(-720, 720)

		local tween = TweenService:Create(confetti, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(screenGui.AbsoluteSize.X / 2 + targetX, screenGui.AbsoluteSize.Y / 2 + targetY),
			Rotation = targetRot,
			BackgroundTransparency = 1,
		})
		tween:Play()
		tween.Completed:Connect(function()
			confetti:Destroy()
		end)
	end
end

function CaseUIController.ContinueAnimation()
	-- Cerrar y permitir abrir otra
	if closeBtn then
		closeBtn.Visible = false
	end
	if resultFrame then
		resultFrame.Visible = false
	end

	-- Resetear para siguiente animación
	isAnimating = false
end

function CaseUIController.Close()
	if isAnimating then
		return
	end

	if screenGui then
		screenGui.Enabled = false
	end
end

function CaseUIController.PlaySound(soundName: string)
	-- Placeholder - usar SoundService
	local sounds = {
		rollStart = "rbxassetid://6895079858",
		EpicReveal = "rbxassetid://6895079869",
		LegendaryReveal = "rbxassetid://6895079870",
		DiamondReveal = "rbxassetid://6895079871",
	}

	local soundId = sounds[soundName]
	if soundId then
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = 0.5
		sound.Parent = SoundService
		sound:Play()
		sound.Ended:Connect(function()
			sound:Destroy()
		end)
	end
end

return CaseUIController
