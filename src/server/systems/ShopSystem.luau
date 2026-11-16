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
local Validation = require(script.Parent.Parent.Parent.Shared.Validation)

-- Lazy require para evitar dependencia circular
local function getDataSystem()
	return require(script.Parent.DataSystem)
end
local function getSectorSystem()
	return require(script.Parent.SectorSystem)
end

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
	-- Validar productId
	if not ProductsConfig.allProducts[productId] then
		return 0
	end

	-- Buscar producto en configs
	local product: Types.Product?
	for _, sector in pairs(ProductsConfig.sectors) do
		for _, p in ipairs(sector.products) do
			if p.id == productId then
				product = p
				break
			end
		end
		if product then
			break
		end
	end

	if not product then
		return 0
	end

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

	-- Anti-cheat: clampear valor máximo por venta
	finalValue = math.min(finalValue, GameConfig.MAX_MONEY_PER_TRANSACTION)

	return finalValue
end

-- Crear NPC cliente
local function spawnCustomer(player: Player, profile: Types.PlayerProfile)
	local character = player.Character
	if not character then
		return
	end

	-- Obtener posición de la tienda del jugador desde el modelo en SectorWorld
	local worldFolder = Workspace:FindFirstChild("SectorWorld")
	if not worldFolder then
		return
	end

	local slot = playerSlots[player.UserId]
	if not slot then
		return
	end

	local businessModel = worldFolder:FindFirstChild(`Business_${slot}`)
	if not businessModel then
		return
	end

	-- Usar la posición real del mostrador del negocio
	local counter = businessModel:FindFirstChild("Counter")
	if not counter then
		return
	end

	local shopPos = counter.Position + Vector3.new(0, 2, -5) -- Frente al mostrador

	-- Spawn NPC cerca de la tienda
	local spawnPos = shopPos + Vector3.new(math.random(-10, 10), 0, math.random(-10, 10))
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

		if not npc.Parent then
			return
		end

		-- Comprar producto aleatorio de los que vende (solo productos válidos)
		local ownedProducts = {}
		for pid, owned in pairs(profile.shop.ownedProducts) do
			if owned and ProductsConfig.allProducts[pid] then
				table.insert(ownedProducts, pid)
			end
		end

		if #ownedProducts > 0 then
			local productId = ownedProducts[math.random(1, #ownedProducts)]
			local value = getProductSellValue(productId, profile)

			-- Acumular ganancias (con límite anti-cheat)
			local currentEarnings = earningsAccumulator[player.UserId] or 0
			local newEarnings = currentEarnings + value
			-- Límite máximo de ganancias acumuladas sin recolectar
			if newEarnings > GameConfig.MAX_MONEY_PER_TRANSACTION * 10 then
				newEarnings = GameConfig.MAX_MONEY_PER_TRANSACTION * 10
			end
			earningsAccumulator[player.UserId] = newEarnings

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
			if billboard.Parent then
				billboard:Destroy()
			end
		end

		-- Irse
		local exitPos = spawnPos + Vector3.new(math.random(-50, 50), 0, math.random(-50, 50))
		humanoid:MoveTo(exitPos)
		humanoid.MoveToFinished:Wait(5)

		if npc.Parent then
			npc:Destroy()
		end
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
				local profile = getDataSystem().GetProfile(player)
				if not profile then
					continue
				end

				-- Validación anti-cheat: verificar que el perfil no esté corrupto
				if profile.shop.level < 1 or profile.shop.level > GameConfig.SHOP_MAX_LEVEL then
					continue
				end
				if profile.shop.maxCustomers < 1 or profile.shop.maxCustomers > 50 then
					continue
				end
				if profile.shop.npcSpawnRate < 0 or profile.shop.npcSpawnRate > 10 then
					continue
				end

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
					local profile = getDataSystem().GetProfile(player)
					if profile then
						-- Anti-cheat: limitar ganancias máximas por segundo
						local cappedEarnings = math.min(earnings, GameConfig.MAX_MONEY_PER_SECOND)
						getDataSystem().IncrementValue(player, "shop.dailyEarnings", cappedEarnings)
						earningsAccumulator[player.UserId] = 0
					else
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

-- Agregar producto robado a la tienda del jugador
function ShopSystem.AddStolenProductToShop(player: Player, productId: string): boolean
	-- Validación de entrada
	local ok, err = Validation.RequireValidProductId(productId)
	if not ok then
		warn(`[AddStolenProductToShop] Validación fallida para ${player.Name}: ${err}`)
		return false
	end

	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return false
	end

	-- Verificar si ya tiene el producto
	if profile.shop.ownedProducts[productId] then
		return false -- Ya lo tiene
	end

	-- Verificar nivel de tienda suficiente (necesita tienda nivel 1+)
	if profile.shop.level < 1 then
		return false
	end

	-- Agregar producto a la tienda
	getDataSystem().SetValue(player, `shop.ownedProducts.${productId}`, true)

	-- Notificar al cliente
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		local notify = remotes:FindFirstChild("Notify")
		if notify then
			local product = ProductsConfig.allProducts[productId]
			local productName = product and product.displayName or productId;
			(notify :: RemoteEvent):FireClient(
				player,
				`¡Nuevo producto en tu tienda: ${productName}!`,
				"Success"
			)
		end

		-- Actualizar UI de tienda
		local shopUpdate = remotes:FindFirstChild("ShopUpdate")
		if shopUpdate then
			(shopUpdate :: RemoteEvent):FireClient(player, {
				type = "productAdded",
				productId = productId,
				ownedProducts = profile.shop.ownedProducts
			})
		end
	end

	-- Refrescar visuales del negocio en el SectorSystem
	local sectorSystem = getSectorSystem()
	if sectorSystem then
		sectorSystem.RefreshBusinessProducts(player)
	end

	return true
end

return ShopSystem
