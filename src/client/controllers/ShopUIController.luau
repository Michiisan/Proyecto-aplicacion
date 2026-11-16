--[[
	ShopUIController - Panel de la tienda del jugador (Tycoon)
	Mejoras, NPCs, ganancias, productos a la venta
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Utils = require(ReplicatedStorage.Shared.Utils)
local ProductsConfig = require(ReplicatedStorage.Shared.ProductsConfig) -- Se copiará al cliente

local ShopUIController = {}

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui: ScreenGui?
local mainFrame: Frame?
local isOpen = false
local currentProfile: any = nil
local shopButtons: { [string]: TextButton } = {}

-- Almacenar referencias UI (SetAttribute no soporta tablas)
local uiRefs = {
	tabButtons = {} :: { [string]: TextButton },
	contentFrame = nil :: Frame?,
	currentTab = "Resumen"
}

function ShopUIController.Initialize()
	print("[ShopUIController] Inicializando...")

	ShopUIController.CreateUI()

	-- Toggle con tecla 'T' o botón
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.T then
			ShopUIController.Toggle()
		end
	end)

	-- Escuchar actualizaciones
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	remotes.ProfileUpdated.OnClientEvent:Connect(function(profile)
		currentProfile = profile
		if isOpen then
			ShopUIController.Refresh()
		end
	end)

	remotes.ShopUpdate.OnClientEvent:Connect(function()
		if isOpen then
			ShopUIController.Refresh()
		end
	end)

	-- Solicitar perfil inicial
	local requestProfile = remotes:WaitForChild("RequestProfile")
	local profile = requestProfile:InvokeServer()
	if profile then
		currentProfile = profile
	end

	print("[ShopUIController] Listo")
end

function ShopUIController.CreateUI()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ShopUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Enabled = false
	screenGui.Parent = playerGui

	-- Fondo semi-transparente
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	backdrop.BackgroundTransparency = 0.4
	backdrop.Parent = screenGui

	backdrop.InputBegan:Connect(function()
		ShopUIController.Close()
	end)

	-- Panel principal
	mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.fromOffset(520, 580)
	mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = mainFrame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(80, 120, 180)
	stroke.Thickness = 2
	stroke.Parent = mainFrame

	-- Header
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 70)
	header.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
	header.BorderSizePixel = 0
	header.Parent = mainFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 16)
	headerCorner.Parent = header

	-- Fix corners bottom
	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 16)
	headerFix.Position = UDim2.fromScale(0, 1)
	headerFix.AnchorPoint = Vector2.new(0, 1)
	headerFix.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
	headerFix.BorderSizePixel = 0
	headerFix.Parent = header

	-- Título
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -100, 1, 0)
	title.Position = UDim2.fromOffset(20, 0)
	title.BackgroundTransparency = 1
	title.Text = "🏪 MI TIENDA"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 28
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = header

	-- Botón cerrar
	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseBtn"
	closeBtn.Size = UDim2.fromOffset(44, 44)
	closeBtn.Position = UDim2.new(1, -54, 0.5, -22)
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

	closeBtn.MouseButton1Click:Connect(ShopUIController.Close)

	-- Contenido con tabs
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

	local tabs = { "Resumen", "Mejoras", "Productos", "Ganancias" }
	local tabButtons: { [string]: TextButton } = {}
	local currentTab = "Resumen"

	for _, tabName in ipairs(tabs) do
		local btn = Instance.new("TextButton")
		btn.Name = `Tab_{tabName}`
		btn.Size = UDim2.fromOffset(110, 40)
		btn.BackgroundColor3 = Color3.fromRGB(50, 55, 70)
		btn.Text = tabName
		btn.TextColor3 = Color3.fromRGB(180, 180, 200)
		btn.TextSize = 14
		btn.Font = Enum.Font.GothamMedium
		btn.Parent = tabFrame

		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 8)
		btnCorner.Parent = btn

		btn.MouseButton1Click:Connect(function()
			ShopUIController.SwitchTab(tabName)
		end)

		tabButtons[tabName] = btn
	end

	-- Contenedor de contenido
	local contentFrame = Instance.new("Frame")
	contentFrame.Name = "ContentFrame"
	contentFrame.Size = UDim2.new(1, -20, 1, -140)
	contentFrame.Position = UDim2.fromOffset(10, 130)
	contentFrame.BackgroundTransparency = 1
	contentFrame.ClipsDescendants = true
	contentFrame.Parent = mainFrame

	-- Guardar referencias en tabla local (SetAttribute no soporta tablas)
	uiRefs.tabButtons = tabButtons
	uiRefs.contentFrame = contentFrame
	uiRefs.currentTab = "Resumen"

	ShopUIController.Refresh()
end

function ShopUIController.SwitchTab(tabName: string)
	if not mainFrame then
		return
	end

	local tabButtons = uiRefs.tabButtons
	local contentFrame = uiRefs.contentFrame

	for name, btn in pairs(tabButtons) do
		local isActive = name == tabName
		btn.BackgroundColor3 = isActive and Color3.fromRGB(80, 120, 180) or Color3.fromRGB(50, 55, 70)
		btn.TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 200)
	end

	uiRefs.currentTab = tabName

	-- Limpiar contenido anterior
	for _, child in ipairs(contentFrame:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	-- Renderizar tab
	if tabName == "Resumen" then
		ShopUIController.RenderSummary(contentFrame)
	elseif tabName == "Mejoras" then
		ShopUIController.RenderUpgrades(contentFrame)
	elseif tabName == "Productos" then
		ShopUIController.RenderProducts(contentFrame)
	elseif tabName == "Ganancias" then
		ShopUIController.RenderEarnings(contentFrame)
	end
end

function ShopUIController.RenderSummary(frame: Frame)
	local profile = currentProfile
	if not profile then
		return
	end

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 16)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = frame

	-- Stat cards
	local stats = {
		{
			label = "Nivel Tienda",
			value = tostring(profile.shop.level),
			color = Color3.fromRGB(100, 200, 255),
			icon = "🏪",
		},
		{
			label = "Clientes máx",
			value = tostring(profile.shop.maxCustomers),
			color = Color3.fromRGB(100, 255, 150),
			icon = "👥",
		},
		{
			label = "Tasa spawn NPCs",
			value = string.format("%.1f/s", profile.shop.npcSpawnRate),
			color = Color3.fromRGB(255, 200, 100),
			icon = "⚡",
		},
		{
			label = "Productos en venta",
			value = tostring(Utils.countKeys(profile.shop.ownedProducts)),
			color = Color3.fromRGB(255, 150, 255),
			icon = "📦",
		},
	}

	for _, stat in ipairs(stats) do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 70)
		card.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
		card.BorderSizePixel = 0
		card.Parent = frame

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = card

		local cardLayout = Instance.new("UIListLayout")
		cardLayout.FillDirection = Enum.FillDirection.Horizontal
		cardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		cardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		cardLayout.Padding = UDim.new(0, 16)
		cardLayout.Parent = card

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 20)
		padding.PaddingRight = UDim.new(0, 20)
		padding.Parent = card

		local icon = Instance.new("TextLabel")
		icon.Size = UDim2.fromOffset(48, 48)
		icon.BackgroundTransparency = 1
		icon.Text = stat.icon
		icon.TextSize = 32
		icon.Parent = card

		local info = Instance.new("Frame")
		info.Size = UDim2.new(1, -64, 1, 0)
		info.BackgroundTransparency = 1
		info.Parent = card

		local infoLayout = Instance.new("UIListLayout")
		infoLayout.Padding = UDim.new(0, 2)
		infoLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		infoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		infoLayout.Parent = info

		local valueLabel = Instance.new("TextLabel")
		valueLabel.Size = UDim2.new(1, 0, 0, 28)
		valueLabel.BackgroundTransparency = 1
		valueLabel.Text = stat.value
		valueLabel.TextColor3 = stat.color
		valueLabel.TextSize = 24
		valueLabel.Font = Enum.Font.GothamBold
		valueLabel.TextXAlignment = Enum.TextXAlignment.Left
		valueLabel.Parent = info

		local labelLabel = Instance.new("TextLabel")
		labelLabel.Size = UDim2.new(1, 0, 0, 18)
		labelLabel.BackgroundTransparency = 1
		labelLabel.Text = stat.label
		labelLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
		labelLabel.TextSize = 13
		labelLabel.Font = Enum.Font.GothamMedium
		labelLabel.TextXAlignment = Enum.TextXAlignment.Left
		labelLabel.Parent = info
	end

	-- Ganancias pendientes
	local earnings = profile.shop.dailyEarnings or 0
	if earnings > 0 then
		local earnCard = Instance.new("Frame")
		earnCard.Size = UDim2.new(1, 0, 0, 60)
		earnCard.BackgroundColor3 = Color3.fromRGB(50, 80, 50)
		earnCard.BorderSizePixel = 0
		earnCard.Parent = frame

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = earnCard

		local earnLabel = Instance.new("TextLabel")
		earnLabel.Size = UDim2.new(1, -80, 1, 0)
		earnLabel.Position = UDim2.fromOffset(20, 0)
		earnLabel.BackgroundTransparency = 1
		earnLabel.Text = `💰 Ganancias pendientes: ${Utils.formatNumber(earnings)}`
		earnLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
		earnLabel.TextSize = 16
		earnLabel.Font = Enum.Font.GothamBold
		earnLabel.TextXAlignment = Enum.TextXAlignment.Left
		earnLabel.Parent = earnCard

		local collectBtn = Instance.new("TextButton")
		collectBtn.Size = UDim2.fromOffset(120, 40)
		collectBtn.Position = UDim2.new(1, -140, 0.5, -20)
		collectBtn.BackgroundColor3 = Color3.fromRGB(80, 200, 80)
		collectBtn.Text = "COBRAR"
		collectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		collectBtn.TextSize = 14
		collectBtn.Font = Enum.Font.GothamBold
		collectBtn.Parent = earnCard

		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 8)
		btnCorner.Parent = collectBtn

		collectBtn.MouseButton1Click:Connect(function()
			local remotes = ReplicatedStorage.Remotes
			local collect = remotes:FindFirstChild("CollectShopEarnings")
			if collect then
				(collect :: RemoteFunction):InvokeServer()
			end
		end)
	end
end

function ShopUIController.RenderUpgrades(frame: Frame)
	local profile = currentProfile
	if not profile then
		return
	end

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 12)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = frame

	-- Upgrade card
	local cost = profile.shop.upgradeCost or 1000
	local maxLevel = 50

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 120)
	card.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
	card.BorderSizePixel = 0
	card.Parent = frame

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = card

	local cardLayout = Instance.new("UIListLayout")
	cardLayout.Padding = UDim.new(0, 10)
	cardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	cardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	cardLayout.Parent = card

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 16)
	padding.PaddingBottom = UDim.new(0, 16)
	padding.PaddingLeft = UDim.new(0, 20)
	padding.PaddingRight = UDim.new(0, 20)
	padding.Parent = card

	-- Nivel actual
	local levelLabel = Instance.new("TextLabel")
	levelLabel.Size = UDim2.new(1, 0, 0, 30)
	levelLabel.BackgroundTransparency = 1
	levelLabel.Text = `NIVEL ACTUAL: {profile.shop.level} / {maxLevel}`
	levelLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	levelLabel.TextSize = 18
	levelLabel.Font = Enum.Font.GothamBold
	levelLabel.Parent = card

	-- Beneficios siguientes
	local nextLevel = profile.shop.level + 1
	local nextSpawnRate = 0.5 * (1 + (nextLevel - 1) * 0.2)
	local nextMaxCustomers = 3 + math.floor((nextLevel - 1) / 3)

	local benefitsLabel = Instance.new("TextLabel")
	benefitsLabel.Size = UDim2.new(1, 0, 0, 20)
	benefitsLabel.BackgroundTransparency = 1
	benefitsLabel.Text = `Siguiente: {nextMaxCustomers} clientes máx · {string.format("%.1f", nextSpawnRate)} NPCs/s`
	benefitsLabel.TextColor3 = Color3.fromRGB(150, 200, 255)
	benefitsLabel.TextSize = 13
	benefitsLabel.Font = Enum.Font.GothamMedium
	benefitsLabel.Parent = card

	-- Botón mejorar
	local upgradeBtn = Instance.new("TextButton")
	upgradeBtn.Size = UDim2.fromOffset(200, 44)
	upgradeBtn.BackgroundColor3 = profile.money >= cost and Color3.fromRGB(80, 150, 255) or Color3.fromRGB(80, 80, 100)
	upgradeBtn.Text = profile.shop.level >= maxLevel and "MÁXIMO NIVEL" or `MEJORAR POR ${Utils.formatNumber(cost)}`
	upgradeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	upgradeBtn.TextSize = 15
	upgradeBtn.Font = Enum.Font.GothamBold
	upgradeBtn.AutoButtonColor = profile.money >= cost and profile.shop.level < maxLevel
	upgradeBtn.Parent = card

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 10)
	btnCorner.Parent = upgradeBtn

	if profile.shop.level < maxLevel then
		upgradeBtn.MouseButton1Click:Connect(function()
			if profile.money >= cost then
				local remotes = ReplicatedStorage.Remotes
				local upgrade = remotes:FindFirstChild("UpgradeShop")
				if upgrade then
					(upgrade :: RemoteFunction):InvokeServer()
				end
			end
		end)
	end
end

function ShopUIController.RenderProducts(frame: Frame)
	local profile = currentProfile
	if not profile then
		return
	end

	-- Scroll frame
	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.Size = UDim2.fromScale(1, 1)
	scrollFrame.BackgroundTransparency = 1
	scrollFrame.ScrollBarThickness = 6
	scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 150)
	scrollFrame.Parent = frame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = scrollFrame

	-- Productos en venta
	for productId, _ in pairs(profile.shop.ownedProducts) do
		-- Buscar info del producto
		local productInfo = nil
		for _, sector in pairs(ProductsConfig.sectors) do
			for _, p in ipairs(sector.products) do
				if p.id == productId then
					productInfo = p
					break
				end
			end
			if productInfo then
				break
			end
		end

		if not productInfo then
			continue
		end

		local rarityColor = Constants.RARITY_COLORS[productInfo.rarity] or Color3.fromRGB(255, 255, 255)
		local value = productInfo.baseValue * (Constants.RARITY_VALUE_MULTIPLIERS[productInfo.rarity] or 1)

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -20, 0, 60)
		card.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
		card.BorderSizePixel = 0
		card.Parent = scrollFrame

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = card

		local stroke = Instance.new("UIStroke")
		stroke.Color = rarityColor
		stroke.Thickness = 1.5
		stroke.Transparency = 0.5
		stroke.Parent = card

		local cardLayout = Instance.new("UIListLayout")
		cardLayout.FillDirection = Enum.FillDirection.Horizontal
		cardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		cardLayout.Padding = UDim.new(0, 12)
		cardLayout.Parent = card

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 16)
		padding.PaddingRight = UDim.new(0, 16)
		padding.Parent = card

		-- Rareza indicator
		local rarityDot = Instance.new("Frame")
		rarityDot.Size = UDim2.fromOffset(12, 12)
		rarityDot.BackgroundColor3 = rarityColor
		rarityDot.BorderSizePixel = 0
		rarityDot.Parent = card
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(1, 0)
		rc.Parent = rarityDot

		-- Info
		local info = Instance.new("Frame")
		info.Size = UDim2.new(1, -80, 1, 0)
		info.BackgroundTransparency = 1
		info.Parent = card

		local infoLayout = Instance.new("UIListLayout")
		infoLayout.Padding = UDim.new(0, 2)
		infoLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		infoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		infoLayout.Parent = info

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, 0, 0, 22)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = productInfo.displayName
		nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLabel.TextSize = 15
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Parent = info

		local detailLabel = Instance.new("TextLabel")
		detailLabel.Size = UDim2.new(1, 0, 0, 16)
		detailLabel.BackgroundTransparency = 1
		detailLabel.Text = `Rareza: {productInfo.rarity}  ·  Valor venta: ${Utils.formatNumber(value)}`
		detailLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
		detailLabel.TextSize = 11
		detailLabel.Font = Enum.Font.GothamMedium
		detailLabel.TextXAlignment = Enum.TextXAlignment.Left
		detailLabel.Parent = info

		-- Valor grande
		local valueLabel = Instance.new("TextLabel")
		valueLabel.Size = UDim2.fromOffset(100, 30)
		valueLabel.BackgroundTransparency = 1
		valueLabel.Text = `$${Utils.formatNumber(value)}`
		valueLabel.TextColor3 = rarityColor
		valueLabel.TextSize = 16
		valueLabel.Font = Enum.Font.GothamBold
		valueLabel.TextXAlignment = Enum.TextXAlignment.Right
		valueLabel.Parent = card
	end

	-- Productos disponibles para añadir (en inventario pero no en tienda)
	local availableFrame = Instance.new("Frame")
	availableFrame.Size = UDim2.new(1, -20, 0, 40)
	availableFrame.BackgroundTransparency = 1
	availableFrame.Parent = scrollFrame

	local availLabel = Instance.new("TextLabel")
	availLabel.Size = UDim2.fromScale(1, 1)
	availLabel.BackgroundTransparency = 1
	availLabel.Text = "📦 PRODUCTOS EN INVENTARIO (click para poner a la venta)"
	availLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
	availLabel.TextSize = 12
	availLabel.Font = Enum.Font.GothamMedium
	availLabel.Parent = availableFrame

	-- Botones de inventario
	local inventoryFrame = Instance.new("Frame")
	inventoryFrame.Size = UDim2.new(1, -20, 0, 100)
	inventoryFrame.BackgroundTransparency = 1
	inventoryFrame.Parent = scrollFrame

	local invLayout = Instance.new("UIGridLayout")
	invLayout.CellSize = UDim2.fromOffset(140, 40)
	invLayout.CellPadding = UDim2.fromOffset(8, 8)
	invLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	invLayout.Parent = inventoryFrame

	for productId, count in pairs(profile.inventory) do
		if profile.shop.ownedProducts[productId] then
			continue
		end

		local productInfo = nil
		for _, sector in pairs(ProductsConfig.sectors) do
			for _, p in ipairs(sector.products) do
				if p.id == productId then
					productInfo = p
					break
				end
			end
			if productInfo then
				break
			end
		end

		if not productInfo then
			continue
		end

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(140, 40)
		btn.BackgroundColor3 = Color3.fromRGB(50, 80, 50)
		btn.Text = `{productInfo.displayName} (x{count})`
		btn.TextColor3 = Color3.fromRGB(150, 255, 150)
		btn.TextSize = 12
		btn.Font = Enum.Font.GothamMedium
		btn.Parent = inventoryFrame

		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 8)
		btnCorner.Parent = btn

		btn.MouseButton1Click:Connect(function()
			local remotes = ReplicatedStorage.Remotes
			local add = remotes:FindFirstChild("AddProductToShop")
			if add then
				(add :: RemoteFunction):InvokeServer(productId)
			end
		end)
	end

	-- Actualizar canvas size
	task.wait()
	scrollFrame.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 20)
end

function ShopUIController.RenderEarnings(frame: Frame)
	local profile = currentProfile
	if not profile then
		return
	end

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 12)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = frame

	-- Historial de ganancias (placeholder)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 40)
	label.BackgroundTransparency = 1
	label.Text = "📊 Estadísticas de la tienda"
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = 18
	label.Font = Enum.Font.GothamBold
	label.Parent = frame

	local stats = {
		{ "Total vendido", Utils.formatNumber(profile.stats.totalSold or 0) },
		{ "Dinero total ganado", `$${Utils.formatNumber(profile.stats.totalMoneyEarned or 0)}` },
		{ "Tiempo de juego", Utils.formatTime(profile.stats.playtime or 0) },
	}

	for _, stat in ipairs(stats) do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -20, 0, 50)
		card.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
		card.BorderSizePixel = 0
		card.Parent = frame

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = card

		local cardLayout = Instance.new("UIListLayout")
		cardLayout.FillDirection = Enum.FillDirection.Horizontal
		cardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		cardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		cardLayout.Padding = UDim.new(0, 20)
		cardLayout.Parent = card

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 20)
		padding.PaddingRight = UDim.new(0, 20)
		padding.Parent = card

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.fromOffset(180, 30)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = stat[1]
		nameLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
		nameLabel.TextSize = 14
		nameLabel.Font = Enum.Font.GothamMedium
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Parent = card

		local valueLabel = Instance.new("TextLabel")
		valueLabel.Size = UDim2.new(1, -200, 1, 0)
		valueLabel.BackgroundTransparency = 1
		valueLabel.Text = stat[2]
		valueLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		valueLabel.TextSize = 16
		valueLabel.Font = Enum.Font.GothamBold
		valueLabel.TextXAlignment = Enum.TextXAlignment.Right
		valueLabel.Parent = card
	end
end

function ShopUIController.Refresh()
	if not isOpen or not mainFrame then
		return
	end

	local currentTab = mainFrame:GetAttribute("CurrentTab")
	if currentTab then
		ShopUIController.SwitchTab(currentTab)
	end
end

function ShopUIController.Toggle()
	if isOpen then
		ShopUIController.Close()
	else
		ShopUIController.Open()
	end
end

function ShopUIController.Open()
	if not screenGui then
		return
	end

	isOpen = true
	screenGui.Enabled = true

	-- Animación de entrada
	mainFrame.Size = UDim2.fromOffset(0, 0)
	mainFrame.BackgroundTransparency = 1

	local tween = TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(520, 580),
		BackgroundTransparency = 0,
	})
	tween:Play()

	ShopUIController.Refresh()
end

function ShopUIController.Close()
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

return ShopUIController
