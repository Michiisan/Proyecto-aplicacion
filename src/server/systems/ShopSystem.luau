--[[
	ShopSystem - Tienda del jugador (Tycoon)
	NPCs compran productos, genera dinero pasivo, mejoras de tienda
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local GameConfig = require(script.Parent.Parent.config.GameConfig)
local ProductsConfig = require(script.Parent.Parent.Parent.Shared.ProductsConfig)
local DataSystem = require(script.DataSystem)
local SectorSystem = require(script.SectorSystem)

local ShopSystem = {}

-- Estado
local npcModels: { [number]: Model } = {}
local customerThreads: { [number]: thread } = {}
local earningsAccumulator: { [number]: number } = {} -- userId -> dinero acumulado

-- Referencia a playerSlots del SectorSystem
local playerSlots: { [number]: number } = {}

-- ========== FUNCIONES AUXILIARES ==========

-- Obtener valor de venta de un producto (precio base * rareza * multiplicadores)
local function getProductSellValue(productId: string, profile: Types.PlayerProfile): number
	-- Buscar producto en configs
	local product: Types.Product?
	for _, sector in pairs(ProductsConfig.sectors) do
		for _, p in ipairs(sector.products) do
			if p.id == productId then
				product = p
				break
			end
		end
		if product then break end
	end

	if not product then return 0 end

	local rarityMult = Constants.RARITY_VALUE_MULTIPLIERS[product.rarity] or 1
	local sectorMult = 1

	-- Encontrar sector del producto
	for _, sector in pairs(ProductsConfig.sectors) do
		for _, p in ipairs(sector.products) do
			if p.id == productId then
				sectorMult = sector.rewardMultiplier
				break
			end
		end
	end

	local baseValue = product.baseValue * rarityMult * sectorMult
	local finalValue = math.floor(baseValue * profile.evolutions.moneyMultiplier * profile.evolutions.luckMultiplier)

	return finalValue
end

-- Crear NPC cliente
local function spawnCustomer(player: Player, profile: Types.PlayerProfile)
	local character = player.Character
	if not character then return end

	-- Obtener posición de la tienda del jugador desde SectorSystem
	local SectorSystem = require(script.SectorSystem)
	local slot = playerSlots[player.UserId]
	if not slot then return end

	local side = slot <= 3 and -1 or 1
	local index = (slot - 1) % 3
	local shopX = -95 * side + (index * 55 * -side)
	local shopZ = 30
	local shopPos = Vector3.new(shopX, 3, shopZ)

	-- Spawn NPC cerca de la tienda
	local spawnPos = shopPos + Vector3.new(math.random(-15, 15) * -side, 0, math.random(-15, 15))
	spawnPos = Vector3.new(spawnPos.X, 3, spawnPos.Z)

	local npc = Instance.new("Model")
	npc.Name = "Customer_" .. player.UserId .. "_" .. #npcModels

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = npc
	humanoid.WalkSpeed = 8

	local npcRoot = Instance.new("Part")
	npcRoot.Name = "HumanoidRootPart"
	npcRoot.Size = Vector3.new(2, 2, 1)
	npcRoot.Position = spawnPos
	npcRoot.Anchored = false
	npcRoot.CanCollide = true
	npcRoot.Parent = npc

	local torso = Instance.new("Part")
	torso.Name = "Torso"
	torso.Size = Vector3.new(2, 2, 1)
	torso.Position = spawnPos + Vector3.new(0, 1.5, 0)
	torso.Anchored = false
	torso.CanCollide = false
	torso.Parent = npc

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = npcRoot
	weld.Part1 = torso
	weld.Parent = torso

	humanoid.RootPart = npcRoot
	npc.PrimaryPart = npcRoot
	npc.Parent = workspace

	table.insert(npcModels, npc)

	-- Comportamiento: caminar a tienda, comprar, irse
	customerThreads[npc] = task.spawn(function()
		-- Caminar a tienda
		humanoid:MoveTo(shopPos)
		humanoid.MoveToFinished:Wait(5)

		if not npc.Parent then return end

		-- Comprar producto aleatorio de los que vende
		local ownedProducts = {}
		for pid, owned in pairs(profile.shop.ownedProducts) do
			if owned then table.insert(ownedProducts, pid) end
		end

		if #ownedProducts > 0 then
			local productId = ownedProducts[math.random(1, #ownedProducts)]
			local value = getProductSellValue(productId, profile)

			-- Acumular ganancias
			earningsAccumulator[player.UserId] = (earningsAccumulator[player.UserId] or 0) + value

			-- Efecto visual de compra
			local billboard = Instance.new("BillboardGui")
			billboard.Size = UDim2.fromOffset(200, 50)
			billboard.AlwaysOnTop = true
			billboard.Adornee = npcRoot
			billboard.Parent = npcRoot

			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.Text = `+$${Utils.formatNumber(value)}`
			label.TextColor3 = Color3.fromRGB(80, 255, 80)
			label.TextScaled = true
			label.Font = Enum.Font.GothamBold
			label.Parent = billboard

			task.wait(2)
			if billboard.Parent then billboard:Destroy() end
		end

		-- Irse
		local exitPos = spawnPos + Vector3.new(math.random(-50, 50), 0, math.random(-50, 50))
		humanoid:MoveTo(exitPos)
		humanoid.MoveToFinished:Wait(5)

		if npc.Parent then npc:Destroy() end
		npcModels[npc] = nil
		customerThreads[npc] = nil
	end)
end

-- ========== API PÚBLICA ==========

function ShopSystem.Initialize()
	print("[ShopSystem] Inicializando...")

	-- Sincronizar playerSlots desde SectorSystem
	task.spawn(function()
		while true do
			task.wait(5)
			-- Obtener playerSlots del SectorSystem
			local success, slots = pcall(function()
				return require(script.SectorSystem).GetPlayerSlots()
			end)
			if success and slots then
				playerSlots = slots
			end
		end
	end)

	-- Loop de spawn de NPCs
	task.spawn(function()
		while true do
			task.wait(10) -- Check cada 10 segundos

			for _, player in ipairs(Players:GetPlayers()) do
				local profile = DataSystem.GetProfile(player)
				if not profile then continue end

				-- Verificar si tiene tienda y productos
				if profile.shop.level >= 1 and next(profile.shop.ownedProducts) then
					local maxCustomers = profile.shop.maxCustomers
					local currentCustomers = 0

					for _, npc in ipairs(npcModels) do
						if npc.Name:find(`Customer_${player.UserId}`) then
							currentCustomers += 1
						end
					end

					if currentCustomers < maxCustomers then
						-- Chance de spawn basado en tasa
						if math.random() < profile.shop.npcSpawnRate then
							spawnCustomer(player, profile)
						end
					end
				end
			end
		end
	end)

	-- Loop de acumulación de ganancias (cada segundo)
	task.spawn(function()
		while true do
			task.wait(1)

			for _, player in ipairs(Players:GetPlayers()) do
				local earnings = earningsAccumulator[player.UserId]
				if earnings and earnings > 0 then
					local profile = DataSystem.GetProfile(player)
					if profile then
						DataSystem.IncrementValue(player, "shop.dailyEarnings", earnings)
						earningsAccumulator[player.UserId] = 0
					end
				end
			end
		end
	end)

	print("[ShopSystem] Listo")
end

function ShopSystem.Update(dt: number)
	-- NPCs se manejan en threads propios
end

function ShopSystem.SlowUpdate()
	-- Limpiar NPCs rotos
	for i = #npcModels, 1, -1 do
		local npc = npcModels[i]
		if not npc.Parent or not npc:FindFirstChild("Humanoid") then
			table.remove(npcModels, i)
		end
	end
end

-- Obtener ganancias pendientes (para UI)
function ShopSystem.GetPendingEarnings(player: Player): number
	return earningsAccumulator[player.UserId] or 0
end

return ShopSystem