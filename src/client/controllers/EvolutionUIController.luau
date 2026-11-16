--[[
	EvolutionUIController - Tienda de Evoluciones (Estelas + Mascotas)
	Compra, equipa, ve multiplicadores y habilidades
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)
local EvolutionConfig = require(ReplicatedStorage.Shared.EvolutionConfig) -- Se copiará

local EvolutionUIController = {}

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui: ScreenGui?
local mainFrame: Frame?
local isOpen = false
local currentProfile: any = nil
local currentTab = "Trails"

-- Almacenar referencias UI (SetAttribute no soporta tablas)
local uiRefs = {
	tabButtons = {} :: { [string]: TextButton },
	contentFrame = nil :: Frame?,
	currentTab = "Estelas"
}

function EvolutionUIController.Initialize()
	print("[EvolutionUIController] Inicializando...")

	EvolutionUIController.CreateUI()

	-- Toggle con tecla 'Y'
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Y then
			EvolutionUIController.Toggle()
		end
	end)

	-- Escuchar actualizaciones
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	remotes.ProfileUpdated.OnClientEvent:Connect(function(profile)
		currentProfile = profile
		if isOpen then
			EvolutionUIController.Refresh()
		end
	end)

	remotes.EvolutionUpdate.OnClientEvent:Connect(function()
		if isOpen then
			EvolutionUIController.Refresh()
		end
	end)

	-- Solicitar perfil inicial
	local requestProfile = remotes:WaitForChild("RequestProfile")
	local profile = requestProfile:InvokeServer()
	if profile then
		currentProfile = profile
	end

	print("[EvolutionUIController] Listo")
end

function EvolutionUIController.CreateUI()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "EvolutionUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Enabled = false
	screenGui.Parent = playerGui

	-- Backdrop
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	backdrop.BackgroundTransparency = 0.5
	backdrop.Parent = screenGui

	backdrop.InputBegan:Connect(function()
		EvolutionUIController.Close()
	end)

	-- Panel principal
	mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.fromOffset(700, 550)
	mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.BackgroundColor3 = Color3.fromRGB(15, 18, 25)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = mainFrame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(180, 100, 255)
	stroke.Thickness = 2
	stroke.Parent = mainFrame

	-- Header
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 70)
	header.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
	header.BorderSizePixel = 0
	header.Parent = mainFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 16)
	headerCorner.Parent = header

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 16)
	headerFix.Position = UDim2.fromScale(0, 1)
	headerFix.AnchorPoint = Vector2.new(0, 1)
	headerFix.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
	headerFix.BorderSizePixel = 0
	headerFix.Parent = header

	-- Título
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -100, 1, 0)
	title.Position = UDim2.fromOffset(20, 0)
	title.BackgroundTransparency = 1
	title.Text = "✨ EVOLUCIONES"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 28
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = header

	-- Multiplicadores actuales
	local multFrame = Instance.new("Frame")
	multFrame.Name = "MultFrame"
	multFrame.Size = UDim2.fromOffset(250, 50)
	multFrame.Position = UDim2.new(1, -270, 0.5, -25)
	multFrame.BackgroundTransparency = 1
	multFrame.Parent = header

	local multLayout = Instance.new("UIListLayout")
	multLayout.FillDirection = Enum.FillDirection.Horizontal
	multLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	multLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	multLayout.Padding = UDim.new(0, 12)
	multLayout.Parent = multFrame

	-- Cerrar
	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseBtn"
	closeBtn.Size = UDim2.fromOffset(44, 44)
	closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
	closeBtn.BackgroundTransparency = 0.2
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextSize = 20
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.Parent = header

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(1, 0)
	closeCorner.Parent = closeBtn

	closeBtn.MouseButton1Click:Connect(EvolutionUIController.Close)

	-- Tabs
	local tabFrame = Instance.new("Frame")
	tabFrame.Name = "TabFrame"
	tabFrame.Size = UDim2.new(1, -20, 0, 44)
	tabFrame.Position = UDim2.fromOffset(10, 80)
	tabFrame.BackgroundTransparency = 1
	tabFrame.Parent = mainFrame

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.Parent = tabFrame

	local tabs = { "Estelas", "Mascotas", "Sets" }
	local tabButtons: { [string]: TextButton } = {}

	for _, tabName in ipairs(tabs) do
		local btn = Instance.new("TextButton")
		btn.Name = `Tab_{tabName}`
		btn.Size = UDim2.fromOffset(120, 40)
		btn.BackgroundColor3 = Color3.fromRGB(40, 45, 60)
		btn.Text = tabName
		btn.TextColor3 = Color3.fromRGB(180, 180, 200)
		btn.TextSize = 14
		btn.Font = Enum.Font.GothamMedium
		btn.Parent = tabFrame

		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 8)
		btnCorner.Parent = btn

		btn.MouseButton1Click:Connect(function()
			EvolutionUIController.SwitchTab(tabName)
		end)

		tabButtons[tabName] = btn
	end

	-- Contenido
	local contentFrame = Instance.new("ScrollingFrame")
	contentFrame.Name = "ContentFrame"
	contentFrame.Size = UDim2.new(1, -20, 1, -140)
	contentFrame.Position = UDim2.fromOffset(10, 130)
	contentFrame.BackgroundTransparency = 1
	contentFrame.ScrollBarThickness = 6
	contentFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 150)
	contentFrame.Parent = mainFrame

	local contentLayout = Instance.new("UIListLayout")
	contentLayout.Padding = UDim.new(0, 12)
	contentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	contentLayout.Parent = contentFrame

	-- Guardar referencias en tabla local (SetAttribute no soporta tablas)
	uiRefs.tabButtons = tabButtons
	uiRefs.contentFrame = contentFrame
	uiRefs.currentTab = "Estelas"

	EvolutionUIController.Refresh()
end

function EvolutionUIController.SwitchTab(tabName: string)
	if not mainFrame then
		return
	end

	local tabButtons = uiRefs.tabButtons
	local contentFrame = uiRefs.contentFrame

	for name, btn in pairs(tabButtons) do
		local isActive = name == tabName
		btn.BackgroundColor3 = isActive and Color3.fromRGB(180, 100, 255) or Color3.fromRGB(40, 45, 60)
		btn.TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 200)
	end

	uiRefs.currentTab = tabName
	currentTab = tabName

	-- Limpiar contenido
	for _, child in ipairs(contentFrame:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	-- Renderizar
	if tabName == "Estelas" then
		EvolutionUIController.RenderTrails(contentFrame)
	elseif tabName == "Mascotas" then
		EvolutionUIController.RenderPets(contentFrame)
	elseif tabName == "Sets" then
		EvolutionUIController.RenderSets(contentFrame)
	end
end

function EvolutionUIController.RenderTrails(frame: Frame)
	local profile = currentProfile
	if not profile then
		return
	end

	-- Stats de multiplicadores actuales
	local multFrame = Instance.new("Frame")
	multFrame.Size = UDim2.new(1, 0, 0, 50)
	multFrame.BackgroundColor3 = Color3.fromRGB(25, 30, 40)
	multFrame.BorderSizePixel = 0
	multFrame.Parent = frame

	local mfCorner = Instance.new("UICorner")
	mfCorner.CornerRadius = UDim.new(0, 10)
	mfCorner.Parent = multFrame

	local multLayout = Instance.new("UIListLayout")
	multLayout.FillDirection = Enum.FillDirection.Horizontal
	multLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	multLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	multLayout.Padding = UDim.new(0, 20)
	multLayout.Parent = multFrame

	local mults = {
		{
			label = "⚡ Velocidad",
			value = string.format("x%.2f", profile.evolutions.speedMultiplier or 1),
			color = Color3.fromRGB(100, 200, 255),
		},
		{
			label = "💰 Dinero",
			value = string.format("x%.2f", profile.evolutions.moneyMultiplier or 1),
			color = Color3.fromRGB(100, 255, 150),
		},
		{
			label = "🍀 Suerte",
			value = string.format("x%.2f", profile.evolutions.luckMultiplier or 1),
			color = Color3.fromRGB(255, 200, 100),
		},
	}

	for _, m in ipairs(mults) do
		local item = Instance.new("Frame")
		item.Size = UDim2.fromOffset(140, 40)
		item.BackgroundTransparency = 1
		item.Parent = multFrame

		local itemLayout = Instance.new("UIListLayout")
		itemLayout.Padding = UDim.new(0, 4)
		itemLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		itemLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		itemLayout.Parent = item

		local valueLabel = Instance.new("TextLabel")
		valueLabel.Size = UDim2.new(1, 0, 0, 22)
		valueLabel.BackgroundTransparency = 1
		valueLabel.Text = m.value
		valueLabel.TextColor3 = m.color
		valueLabel.TextSize = 18
		valueLabel.Font = Enum.Font.GothamBold
		valueLabel.Parent = item

		local labelLabel = Instance.new("TextLabel")
		labelLabel.Size = UDim2.new(1, 0, 0, 16)
		labelLabel.BackgroundTransparency = 1
		labelLabel.Text = m.label
		labelLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
		labelLabel.TextSize = 11
		labelLabel.Font = Enum.Font.GothamMedium
		labelLabel.Parent = item
	end

	-- Grid de estelas
	local gridFrame = Instance.new("Frame")
	gridFrame.Size = UDim2.new(1, 0, 0, 400)
	gridFrame.BackgroundTransparency = 1
	gridFrame.Parent = frame

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.fromOffset(200, 180)
	gridLayout.CellPadding = UDim2.fromOffset(12, 12)
	gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	gridLayout.Parent = gridFrame

	if EvolutionConfig and EvolutionConfig.trails then
		for _, trail in ipairs(EvolutionConfig.trails) do
			local owned = profile.evolutions.trails[trail.id] or false
			local equipped = profile.evolutions.equippedTrail == trail.id

			local card = EvolutionUIController.CreateTrailCard(trail, owned, equipped)
			card.Parent = gridFrame
		end
	end

	-- Actualizar canvas
	task.wait()
	frame.CanvasSize = UDim2.fromOffset(0, 50 + 400 + 20)
end

function EvolutionUIController.CreateTrailCard(trail: any, owned: boolean, equipped: boolean): Frame
	local card = Instance.new("Frame")
	card.Name = `Trail_{trail.id}`
	card.Size = UDim2.fromOffset(200, 180)
	card.BackgroundColor3 = owned and Color3.fromRGB(30, 35, 50) or Color3.fromRGB(25, 28, 35)
	card.BorderSizePixel = 0

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = equipped and Color3.fromRGB(255, 215, 0) or (owned and trail.color or Color3.fromRGB(60, 60, 80))
	stroke.Thickness = equipped and 3 or 1.5
	stroke.Transparency = 0.3
	stroke.Parent = card

	if equipped then
		-- Animar borde equipado
		TweenService:Create(stroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			Thickness = 4,
			Transparency = 0,
		}):Play()
	end

	-- Preview visual de la estela (línea con color)
	local previewFrame = Instance.new("Frame")
	previewFrame.Size = UDim2.new(1, -20, 0, 60)
	previewFrame.Position = UDim2.fromOffset(10, 10)
	previewFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	previewFrame.BorderSizePixel = 0
	previewFrame.Parent = card

	local pvCorner = Instance.new("UICorner")
	pvCorner.CornerRadius = UDim.new(0, 8)
	pvCorner.Parent = previewFrame

	-- Línea de estela animada
	local trailLine = Instance.new("Frame")
	trailLine.Size = UDim2.fromOffset(0, 4)
	trailLine.Position = UDim2.fromScale(0, 0.5)
	trailLine.AnchorPoint = Vector2.new(0, 0.5)
	trailLine.BackgroundColor3 = trail.color
	trailLine.BorderSizePixel = 0
	trailLine.Parent = previewFrame

	-- Animar línea
	local lineTween = TweenService:Create(
		trailLine,
		TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true),
		{
			Size = UDim2.new(1, 0, 0, 4),
			Position = UDim2.fromScale(1, 0.5),
			AnchorPoint = Vector2.new(1, 0.5),
		}
	)
	lineTween:Play()

	-- Gradient en la línea
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(0.5, trail.color),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
	})
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = trailLine

	-- Info
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -20, 0, 24)
	nameLabel.Position = UDim2.fromOffset(10, 80)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = trail.name
	nameLabel.TextColor3 = equipped and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(255, 255, 255)
	nameLabel.TextSize = 15
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	nameLabel.Parent = card

	-- Multiplicadores
	local multLabel = Instance.new("TextLabel")
	multLabel.Size = UDim2.new(1, -20, 0, 18)
	multLabel.Position = UDim2.fromOffset(10, 104)
	multLabel.BackgroundTransparency = 1
	multLabel.Text = `⚡ x{trail.speedMultiplier}  💰 x{trail.moneyMultiplier}  🍀 x{trail.luckMultiplier}`
	multLabel.TextColor3 = Color3.fromRGB(150, 180, 220)
	multLabel.TextSize = 11
	multLabel.Font = Enum.Font.GothamMedium
	multLabel.TextXAlignment = Enum.TextXAlignment.Center
	multLabel.Parent = card

	-- Requisito
	local reqLabel = Instance.new("TextLabel")
	reqLabel.Size = UDim2.new(1, -20, 0, 16)
	reqLabel.Position = UDim2.fromOffset(10, 124)
	reqLabel.BackgroundTransparency = 1
	reqLabel.Text = `Nivel req: {trail.requiredLevel}  ·  ${Utils.formatNumber(trail.price)} {trail.currency}`
	reqLabel.TextColor3 = Color3.fromRGB(120, 120, 140)
	reqLabel.TextSize = 10
	reqLabel.Font = Enum.Font.GothamMedium
	reqLabel.TextXAlignment = Enum.TextXAlignment.Center
	reqLabel.Parent = card

	-- Botón comprar/equipar
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 32)
	btn.Position = UDim2.fromOffset(10, 144)
	btn.BackgroundColor3 = equipped and Color3.fromRGB(100, 100, 120)
		or (
			owned and Color3.fromRGB(80, 150, 255)
			or (trail.currency == "Gems" and Color3.fromRGB(180, 100, 255) or Color3.fromRGB(80, 200, 80))
		)
	btn.Text = equipped and "EQUIPADA" or (owned and "EQUIPAR" or `COMPRAR`)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 13
	btn.Font = Enum.Font.GothamBold
	btn.AutoButtonColor = not equipped
		and (owned or (trail.currency == "Money" and (currentProfile and currentProfile.money or 0) >= trail.price))
	btn.Parent = card

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = btn

	if not equipped then
		if owned then
			btn.MouseButton1Click:Connect(function()
				local remotes = ReplicatedStorage.Remotes
				local equip = remotes:FindFirstChild("EquipTrail")
				if equip then
					(equip :: RemoteFunction):InvokeServer(trail.id)
				end
			end)
		else
			btn.MouseButton1Click:Connect(function()
				local remotes = ReplicatedStorage.Remotes
				local buy = remotes:FindFirstChild("BuyTrail")
				if buy then
					(buy :: RemoteFunction):InvokeServer(trail.id)
				end
			end)
		end
	end

	return card
end

function EvolutionUIController.RenderPets(frame: Frame)
	local profile = currentProfile
	if not profile then
		return
	end

	-- Grid de mascotas
	local gridFrame = Instance.new("Frame")
	gridFrame.Size = UDim2.new(1, 0, 0, 500)
	gridFrame.BackgroundTransparency = 1
	gridFrame.Parent = frame

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.fromOffset(200, 220)
	gridLayout.CellPadding = UDim2.fromOffset(12, 12)
	gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	gridLayout.Parent = gridFrame

	if EvolutionConfig and EvolutionConfig.pets then
		for _, pet in ipairs(EvolutionConfig.pets) do
			local owned = profile.evolutions.pets[pet.id] or false
			local equipped = profile.evolutions.equippedPet == pet.id

			local card = EvolutionUIController.CreatePetCard(pet, owned, equipped)
			card.Parent = gridFrame
		end
	end

	task.wait()
	frame.CanvasSize = UDim2.fromOffset(0, 500 + 20)
end

function EvolutionUIController.CreatePetCard(pet: any, owned: boolean, equipped: boolean): Frame
	local card = Instance.new("Frame")
	card.Name = `Pet_{pet.id}`
	card.Size = UDim2.fromOffset(200, 220)
	card.BackgroundColor3 = owned and Color3.fromRGB(30, 35, 50) or Color3.fromRGB(25, 28, 35)
	card.BorderSizePixel = 0

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = card

	local rarityColor = Constants.RARITY_COLORS[pet.rarity] or Color3.fromRGB(255, 255, 255)

	local stroke = Instance.new("UIStroke")
	stroke.Color = equipped and Color3.fromRGB(255, 215, 0) or (owned and rarityColor or Color3.fromRGB(60, 60, 80))
	stroke.Thickness = equipped and 3 or 1.5
	stroke.Transparency = 0.3
	stroke.Parent = card

	if equipped then
		TweenService:Create(stroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			Thickness = 4,
			Transparency = 0,
		}):Play()
	end

	-- Icono/Preview mascota (círculo con color rareza)
	local previewFrame = Instance.new("Frame")
	previewFrame.Size = UDim2.fromOffset(80, 80)
	previewFrame.Position = UDim2.new(0.5, -40, 0, 15)
	previewFrame.BackgroundColor3 = rarityColor
	previewFrame.BackgroundTransparency = 0.8
	previewFrame.BorderSizePixel = 0
	previewFrame.Parent = card

	local pfCorner = Instance.new("UICorner")
	pfCorner.CornerRadius = UDim.new(1, 0)
	pfCorner.Parent = previewFrame

	local petIcon = Instance.new("TextLabel")
	petIcon.Size = UDim2.fromScale(1, 1)
	petIcon.BackgroundTransparency = 1
	petIcon.Text = EvolutionUIController.GetPetEmoji(pet.skinVariant)
	petIcon.TextSize = 40
	petIcon.Parent = previewFrame

	-- Rareza tag
	local rarityTag = Instance.new("TextLabel")
	rarityTag.Size = UDim2.fromOffset(80, 20)
	rarityTag.Position = UDim2.new(0.5, -40, 0, 100)
	rarityTag.BackgroundColor3 = rarityColor
	rarityTag.BackgroundTransparency = 0.2
	rarityTag.Text = Constants.RARITY_CHAT_TAGS[pet.rarity] or pet.rarity
	rarityTag.TextColor3 = rarityColor
	rarityTag.TextSize = 11
	rarityTag.Font = Enum.Font.GothamBold
	rarityTag.Parent = card

	local rtCorner = Instance.new("UICorner")
	rtCorner.CornerRadius = UDim.new(0, 10)
	rtCorner.Parent = rarityTag

	-- Nombre
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -20, 0, 22)
	nameLabel.Position = UDim2.fromOffset(10, 125)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = pet.name
	nameLabel.TextColor3 = equipped and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(255, 255, 255)
	nameLabel.TextSize = 15
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	nameLabel.Parent = card

	-- Skin variant
	local skinLabel = Instance.new("TextLabel")
	skinLabel.Size = UDim2.new(1, -20, 0, 16)
	skinLabel.Position = UDim2.fromOffset(10, 147)
	skinLabel.BackgroundTransparency = 1
	skinLabel.Text = `Skin: {pet.skinVariant}`
	skinLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
	skinLabel.TextSize = 11
	skinLabel.Font = Enum.Font.GothamMedium
	skinLabel.TextXAlignment = Enum.TextXAlignment.Center
	skinLabel.Parent = card

	-- Multiplicadores
	local multLabel = Instance.new("TextLabel")
	multLabel.Size = UDim2.new(1, -20, 0, 18)
	multLabel.Position = UDim2.fromOffset(10, 165)
	multLabel.BackgroundTransparency = 1
	multLabel.Text = `⚡ x{pet.speedMultiplier}  💰 x{pet.moneyMultiplier}  🍀 x{pet.luckMultiplier}`
	multLabel.TextColor3 = Color3.fromRGB(150, 180, 220)
	multLabel.TextSize = 11
	multLabel.Font = Enum.Font.GothamMedium
	multLabel.TextXAlignment = Enum.TextXAlignment.Center
	multLabel.Parent = card

	-- Habilidad especial
	if pet.specialAbility then
		local abilityLabel = Instance.new("TextLabel")
		abilityLabel.Size = UDim2.new(1, -20, 0, 16)
		abilityLabel.Position = UDim2.fromOffset(10, 183)
		abilityLabel.BackgroundTransparency = 1
		abilityLabel.Text = `✨ {EvolutionUIController.GetAbilityName(pet.specialAbility)}`
		abilityLabel.TextColor3 = Color3.fromRGB(180, 100, 255)
		abilityLabel.TextSize = 10
		abilityLabel.Font = Enum.Font.GothamMedium
		abilityLabel.TextXAlignment = Enum.TextXAlignment.Center
		abilityLabel.Parent = card
	end

	-- Requisito
	local reqLabel = Instance.new("TextLabel")
	reqLabel.Size = UDim2.new(1, -20, 0, 16)
	reqLabel.Position = UDim2.fromOffset(10, equipped and 195 or 183)
	reqLabel.BackgroundTransparency = 1
	reqLabel.Text = `Nivel req: {pet.requiredLevel}  ·  ${Utils.formatNumber(pet.price)} {pet.currency}`
	reqLabel.TextColor3 = Color3.fromRGB(120, 120, 140)
	reqLabel.TextSize = 10
	reqLabel.Font = Enum.Font.GothamMedium
	reqLabel.TextXAlignment = Enum.TextXAlignment.Center
	reqLabel.Parent = card

	-- Botón
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 32)
	btn.Position = UDim2.fromOffset(10, equipped and 220 or 208)
	btn.BackgroundColor3 = equipped and Color3.fromRGB(100, 100, 120)
		or (
			owned and Color3.fromRGB(80, 150, 255)
			or (pet.currency == "Gems" and Color3.fromRGB(180, 100, 255) or Color3.fromRGB(80, 200, 80))
		)
	btn.Text = equipped and "EQUIPADA" or (owned and "EQUIPAR" or `COMPRAR`)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 13
	btn.Font = Enum.Font.GothamBold
	btn.AutoButtonColor = not equipped
		and (owned or (pet.currency == "Money" and (currentProfile and currentProfile.money or 0) >= pet.price))
	btn.Parent = card

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = btn

	if not equipped then
		if owned then
			btn.MouseButton1Click:Connect(function()
				local remotes = ReplicatedStorage.Remotes
				local equip = remotes:FindFirstChild("EquipPet")
				if equip then
					(equip :: RemoteFunction):InvokeServer(pet.id)
				end
			end)
		else
			btn.MouseButton1Click:Connect(function()
				local remotes = ReplicatedStorage.Remotes
				local buy = remotes:FindFirstChild("BuyPet")
				if buy then
					(buy :: RemoteFunction):InvokeServer(pet.id)
				end
			end)
		end
	end

	return card
end

function EvolutionUIController.GetPetEmoji(skinVariant: string): string
	local emojis = {
		Thief = "🦝",
		Hacker = "🤖",
		Ninja = "🥷",
		Gangster = "🐕",
		Default = "🐾",
	}
	return emojis[skinVariant] or "🐾"
end

function EvolutionUIController.GetAbilityName(abilityId: string): string
	local names = {
		findCoins = "Buscador de monedas",
		revealCaseRarity = "Visión de rareza",
		silentRob = "Robo sigiloso",
		speedBurst = "Ráfaga de velocidad",
		protectLoot = "Protector de botín",
		scoutPolice = "Explorador policial",
		doubleMoney = "Doble ganancia",
		reviveSpeed = "Renacer veloz",
		hackTreadmill = "Hacker de cintas",
		tricksterLuck = "Suerte tramposa",
		voidWalk = "Caminante del vacío",
		cosmicDominance = "Dominio cósmico",
	}
	return names[abilityId] or abilityId
end

function EvolutionUIController.RenderSets(frame: Frame)
	local profile = currentProfile
	if not profile then
		return
	end

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 12)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = frame

	-- Info
	local infoLabel = Instance.new("TextLabel")
	infoLabel.Size = UDim2.new(1, 0, 0, 40)
	infoLabel.BackgroundTransparency = 1
	infoLabel.Text = "🎁 BONUS DE SETS - Equipa trail + mascota del mismo tema"
	infoLabel.TextColor3 = Color3.fromRGB(180, 100, 255)
	infoLabel.TextSize = 14
	infoLabel.Font = Enum.Font.GothamBold
	infoLabel.Parent = frame

	if EvolutionConfig and EvolutionConfig.setBonuses then
		for _, set in ipairs(EvolutionConfig.setBonuses) do
			-- Verificar si tiene el set completo
			local hasTrail = false
			local hasPet = false

			for _, trailId in ipairs(set.trailIds) do
				if profile.evolutions.equippedTrail == trailId and profile.evolutions.trails[trailId] then
					hasTrail = true
					break
				end
			end

			for _, petId in ipairs(set.petIds) do
				if profile.evolutions.equippedPet == petId and profile.evolutions.pets[petId] then
					hasPet = true
					break
				end
			end

			local active = hasTrail and hasPet

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, -20, 0, 100)
			card.BackgroundColor3 = active and Color3.fromRGB(50, 30, 60) or Color3.fromRGB(30, 35, 50)
			card.BorderSizePixel = 0
			card.Parent = frame

			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 12)
			c.Parent = card

			local stroke = Instance.new("UIStroke")
			stroke.Color = active and Color3.fromRGB(255, 100, 255) or Color3.fromRGB(80, 80, 100)
			stroke.Thickness = active and 2 or 1
			stroke.Parent = card

			if active then
				TweenService
					:Create(stroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
						Thickness = 3,
						Transparency = 0,
					})
					:Play()
			end

			local cardLayout = Instance.new("UIListLayout")
			cardLayout.Padding = UDim.new(0, 8)
			cardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			cardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			cardLayout.Parent = card

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Size = UDim2.new(1, -20, 0, 24)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Text = active and `✨ {set.name} ACTIVO` or set.name
			nameLabel.TextColor3 = active and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(255, 255, 255)
			nameLabel.TextSize = 16
			nameLabel.Font = Enum.Font.GothamBold
			nameLabel.Parent = card

			local bonusText =
				`⚡ +{(set.bonus.speed - 1) * 100}%  💰 +{(set.bonus.money - 1) * 100}%  🍀 +{(set.bonus.luck - 1) * 100}%`
			local bonusLabel = Instance.new("TextLabel")
			bonusLabel.Size = UDim2.new(1, -20, 0, 20)
			bonusLabel.BackgroundTransparency = 1
			bonusLabel.Text = bonusText
			bonusLabel.TextColor3 = active and Color3.fromRGB(150, 255, 150) or Color3.fromRGB(150, 150, 170)
			bonusLabel.TextSize = 13
			bonusLabel.Font = Enum.Font.GothamMedium
			bonusLabel.Parent = card

			-- Requisitos
			local reqText = "Requiere: "
			for _, trailId in ipairs(set.trailIds) do
				local trailName = trailId
				if EvolutionConfig.trails then
					for _, t in ipairs(EvolutionConfig.trails) do
						if t.id == trailId then
							trailName = t.name
							break
						end
					end
				end
				reqText ..= trailName .. " + "
			end
			for i, petId in ipairs(set.petIds) do
				local petName = petId
				if EvolutionConfig.pets then
					for _, p in ipairs(EvolutionConfig.pets) do
						if p.id == petId then
							petName = p.name
							break
						end
					end
				end
				reqText ..= petName .. (i < #set.petIds and " + " or "")
			end

			local reqLabel = Instance.new("TextLabel")
			reqLabel.Size = UDim2.new(1, -20, 0, 30)
			reqLabel.BackgroundTransparency = 1
			reqLabel.Text = reqText
			reqLabel.TextColor3 = Color3.fromRGB(120, 120, 140)
			reqLabel.TextSize = 11
			reqLabel.Font = Enum.Font.GothamMedium
			reqLabel.TextWrapped = true
			reqLabel.TextXAlignment = Enum.TextXAlignment.Center
			reqLabel.Parent = card
		end
	end

	task.wait()
	frame.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 20)
end

function EvolutionUIController.Refresh()
	if not isOpen or not mainFrame then
		return
	end

	local currentTab = mainFrame:GetAttribute("CurrentTab")
	if currentTab then
		EvolutionUIController.SwitchTab(currentTab)
	end
end

function EvolutionUIController.Toggle()
	if isOpen then
		EvolutionUIController.Close()
	else
		EvolutionUIController.Open()
	end
end

function EvolutionUIController.Open()
	if not screenGui then
		return
	end

	isOpen = true
	screenGui.Enabled = true

	mainFrame.Size = UDim2.fromOffset(0, 0)
	mainFrame.BackgroundTransparency = 1

	local tween = TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(700, 550),
		BackgroundTransparency = 0,
	})
	tween:Play()

	EvolutionUIController.Refresh()
end

function EvolutionUIController.Close()
	if not screenGui or not isOpen then
		return
	end

	isOpen = false

	local tween = TweenService:Create(mainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
	})
	tween:Play()

	tween.Completed:Connect(function()
		if not isOpen then
			screenGui.Enabled = false
		end
	end)
end

return EvolutionUIController
