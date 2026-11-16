--[[
	SectorSystem - Sectores policiales, kioscos, robo y persecución
	Construye el mapa, gestiona kioscos, policía (patrulla/persecución), zona segura
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local ProductsConfig = require(script.Parent.Parent.Parent.Shared.ProductsConfig)
local TreadmillConfig = require(script.Parent.Parent.Parent.Shared.TreadmillConfig)
local GameConfig = require(script.Parent.Parent.config.GameConfig)
local Validation = require(script.Parent.Parent.Parent.Shared.Validation)

-- Lazy require para evitar dependencia circular
local function getDataSystem()
	return require(script.Parent.DataSystem)
end

local SectorSystem = {}

-- ========== ESTADO ==========
local playerSlots: { [number]: number } = {} -- userId -> slot (1-6)
local slotOwners: { [number]: number } = {} -- slot -> userId
local sectorModels: { [number]: Model } = {}
local policeUnits: { [number]: { patrol: Model?, chasers: { Model } } } = {}
local activeChases: { [number]: { player: Player, sector: number, chasers: { Model } } } = {}
local lootVisuals: { [Player]: Part } = {}

-- Guard contra inicialización doble (global para evitar doble require)
local isInitialized = _G.__SectorSystemInitialized == true
_G.__SectorSystemInitialized = true

print("[SectorSystem] TOP-LEVEL MODULE LOAD - isInitialized:", isInitialized)

-- ========== CONSTANTES MAPA ==========
-- Slots en la zona de negocios (Z=-110, zona de pavimento de 380x80)
local SLOT_POSITIONS = {
	-- Lado izquierdo (slots 1-3) - zona de negocios
	[1] = { x = -140, z = -110, side = -1 },
	[2] = { x = -70, z = -110, side = -1 },
	[3] = { x = -210, z = -110, side = -1 },
	-- Lado derecho (slots 4-6) - zona de negocios
	[4] = { x = 140, z = -110, side = 1 },
	[5] = { x = 70, z = -110, side = 1 },
	[6] = { x = 210, z = -110, side = 1 },
}

-- Sectores empiezan después de la zona de policía (Z=-200, zona de 120 de largo = hasta Z=-260)
local SECTOR_START_Z = -270
local SECTOR_Z_OFFSETS = { 0, -200, -450, -750 } -- Inicio de cada sector (más separados)

-- ========== HELPERS ==========
local function getPlayerSlot(player: Player): number?
	return playerSlots[player.UserId]
end

-- Forward declarations
local applyUpgradeVisuals
local applyBusinessVisuals
local updateBusinessProducts

local function assignSlot(player: Player): number
	-- Buscar slot libre
	for slot = 1, 6 do
		if not slotOwners[slot] then
			slotOwners[slot] = player.UserId
			playerSlots[player.UserId] = slot
			return slot
		end
	end
	return 1 -- Fallback
end

local function releaseSlot(player: Player)
	local slot = playerSlots[player.UserId]
	if slot then
		slotOwners[slot] = nil
		playerSlots[player.UserId] = nil

		-- Limpiar modelo del negocio
		local worldFolder = Workspace:FindFirstChild("SectorWorld")
		if worldFolder then
			local businessModel = worldFolder:FindFirstChild(`Business_${slot}`)
			if businessModel then
				businessModel:Destroy()
			end
		end
	end
end

-- ========== HELPERS DE CONSTRUCCIÓN (definidos antes de buildWorld) ==========
local function buildTrees(worldFolder: Folder)
	local positions = {
		Vector3.new(-160, 0, -120),
		Vector3.new(-160, 0, 0),
		Vector3.new(-160, 0, 120),
		Vector3.new(160, 0, -120),
		Vector3.new(160, 0, 0),
		Vector3.new(160, 0, 120),
		Vector3.new(-70, 0, 130),
		Vector3.new(70, 0, 130),
	}

	for _, pos in ipairs(positions) do
		-- Tronco
		local trunk = Instance.new("Part")
		trunk.Name = "TreeTrunk"
		trunk.Size = Vector3.new(3, 10, 3)
		trunk.Position = pos + Vector3.new(0, 5, 0)
		trunk.Anchored = true
		trunk.Color = Color3.fromRGB(111, 75, 48)
		trunk.Material = Enum.Material.WoodPlanks
		trunk.Parent = worldFolder

		-- Copas
		for i, leafData in ipairs({
			{ size = Vector3.new(14, 8, 14), offset = Vector3.new(0, 12, 0), color = Color3.fromRGB(70, 139, 60) },
			{ size = Vector3.new(10, 7, 10), offset = Vector3.new(0, 18, 0), color = Color3.fromRGB(91, 166, 67) },
			{ size = Vector3.new(6, 6, 6), offset = Vector3.new(0, 23, 0), color = Color3.fromRGB(112, 188, 75) },
		}) do
			local leaves = Instance.new("Part")
			leaves.Name = "TreeLeaves"
			leaves.Size = leafData.size
			leaves.Position = pos + leafData.offset
			leaves.Anchored = true
			leaves.Color = leafData.color
			leaves.Material = Enum.Material.Grass
			leaves.Parent = worldFolder
		end
	end
end

local function buildKiosk(sectorModel: Model, sector: Types.SectorConfig, kioskX: number, kioskZ: number)
	-- Base
	local base = Instance.new("Part")
	base.Name = "KioskBase"
	base.Size = Vector3.new(24, 1, 20)
	base.Position = Vector3.new(kioskX, 0.5, kioskZ)
	base.Anchored = true
	base.Color = Color3.fromRGB(79, 73, 61)
	base.Material = Enum.Material.WoodPlanks
	base.Parent = sectorModel

	-- Pared trasera
	local backWall = Instance.new("Part")
	backWall.Name = "KioskBackWall"
	backWall.Size = Vector3.new(20, 12, 2)
	backWall.Position = Vector3.new(kioskX, 6.5, kioskZ + 9)
	backWall.Anchored = true
	backWall.Color = Color3.fromRGB(139, 116, 92)
	backWall.Material = Enum.Material.WoodPlanks
	backWall.Parent = sectorModel

	-- Techo
	local roof = Instance.new("Part")
	roof.Name = "KioskRoof"
	roof.Size = Vector3.new(28, 1, 24)
	roof.Position = Vector3.new(kioskX, 13, kioskZ)
	roof.Anchored = true
	roof.Color = Color3.fromRGB(95, 62, 37)
	roof.Material = Enum.Material.WoodPlanks
	roof.Parent = sectorModel

	-- Billboard productos
	local productSign = Instance.new("Part")
	productSign.Name = "ProductSign"
	productSign.Size = Vector3.new(1, 1, 1)
	productSign.Position = Vector3.new(kioskX, 16, kioskZ - 10)
	productSign.Anchored = true
	productSign.Transparency = 1
	productSign.CanCollide = false
	productSign.Parent = sectorModel

	local productBillboard = Instance.new("BillboardGui")
	productBillboard.Name = "ProductBillboard"
	productBillboard.Size = UDim2.fromScale(8, 4)
	productBillboard.MaxDistance = 60
	productBillboard.AlwaysOnTop = true
	productBillboard.StudsOffset = Vector3.new(0, 1, 0)
	productBillboard.LightInfluence = 0
	productBillboard.Adornee = productSign
	productBillboard.Parent = productSign

	local productLabel = Instance.new("TextLabel")
	productLabel.Name = "ProductList"
	productLabel.Size = UDim2.fromScale(1, 1)
	productLabel.BackgroundColor3 = Color3.fromRGB(47, 54, 53)
	productLabel.BackgroundTransparency = 0.15
	productLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	productLabel.TextSize = 18
	productLabel.Font = Enum.Font.GothamMedium
	productLabel.TextWrapped = true
	productLabel.TextXAlignment = Enum.TextXAlignment.Left
	productLabel.TextYAlignment = Enum.TextYAlignment.Top
	productLabel.Parent = productBillboard

	-- Actualizar lista de productos
	task.spawn(function()
		while productSign.Parent do
			local players = Players:GetPlayers()
			if #players > 0 then
				local profile = getDataSystem().GetProfile(players[1])
				if profile then
					local ownedList = {}
					for pid, owned in pairs(profile.shop.ownedProducts) do
						if owned then
							local p = ProductsConfig.allProducts[pid]
							if p then
								table.insert(
									ownedList,
									p.displayName .. " ($" .. Utils.formatNumber(p.baseValue) .. ")"
								)
							end
						end
					end
					if #ownedList > 0 then
						productLabel.Text = "VENDIENDO:\n" .. table.concat(ownedList, "\n")
					else
						productLabel.Text = "VENDIENDO:\n(Sin productos)"
					end
				end
			end
			task.wait(5)
		end
	end)
end

-- ========== POLICÍA (definidos antes de buildSector) ==========
local function createPoliceModel(name: string, position: Vector3, color: Color3, parent: Instance): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent

	-- Root
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Position = position
	root.Anchored = true
	root.CanCollide = false
	root.Transparency = 1
	root.Parent = model

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = model
	humanoid.WalkSpeed = 0
	humanoid.MaxHealth = 100
	humanoid.Health = 100

	model.PrimaryPart = root

	-- Partes del cuerpo (simple blocky)
	local parts = {
		{
			name = "Torso",
			size = Vector3.new(3, 4, 2),
			offset = Vector3.new(0, 0.5, 0),
			color = Color3.fromRGB(35, 67, 113),
		},
		{
			name = "Head",
			size = Vector3.new(2, 2, 2),
			offset = Vector3.new(0, 3.5, 0),
			color = Color3.fromRGB(224, 183, 145),
		},
		{
			name = "Hat",
			size = Vector3.new(2.5, 1, 2.5),
			offset = Vector3.new(0, 4.8, 0),
			color = Color3.fromRGB(25, 45, 82),
		},
		{
			name = "LeftLeg",
			size = Vector3.new(1, 3, 1),
			offset = Vector3.new(-0.7, -2.5, 0),
			color = Color3.fromRGB(29, 40, 57),
		},
		{
			name = "RightLeg",
			size = Vector3.new(1, 3, 1),
			offset = Vector3.new(0.7, -2.5, 0),
			color = Color3.fromRGB(29, 40, 57),
		},
		{
			name = "LeftArm",
			size = Vector3.new(1, 3, 1),
			offset = Vector3.new(-2, 0.5, 0),
			color = Color3.fromRGB(35, 67, 113),
		},
		{
			name = "RightArm",
			size = Vector3.new(1, 3, 1),
			offset = Vector3.new(2, 0.5, 0),
			color = Color3.fromRGB(35, 67, 113),
		},
		{
			name = "Badge",
			size = Vector3.new(1, 1, 0.2),
			offset = Vector3.new(0.8, 1, -1.1),
			color = Color3.fromRGB(244, 205, 104),
		},
	}

	for _, p in ipairs(parts) do
		local part = Instance.new("Part")
		part.Name = p.name
		part.Size = p.size
		part.Position = position + p.offset
		part.Anchored = true
		part.CanCollide = false
		part.Color = p.color
		part.Material = Enum.Material.SmoothPlastic
		part.Parent = model

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = part
		weld.Parent = part
	end

	return model
end

local function walkPolice(model: Model, target: Vector3, speed: number): boolean
	local root = model.PrimaryPart
	if not root then
		return true
	end

	local targetPos = Vector3.new(target.X, root.Position.Y, target.Z)
	local delta = targetPos - root.Position

	if delta.Magnitude < 2 then
		return true
	end

	local step = math.min(speed * 0.1, delta.Magnitude)
	local nextPos = root.Position + delta.Unit * step

	-- Pivot model
	model:PivotTo(CFrame.lookAt(nextPos, targetPos))

	-- Animación piernas/brazos simple
	local phase = os.clock() * 12
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") and part.Name:find("Leg") then
			local swing = math.sin(phase) * 0.5
			part.CFrame = root.CFrame * CFrame.new(part.Position - root.Position) * CFrame.Angles(swing, 0, 0)
		elseif part:IsA("BasePart") and part.Name:find("Arm") then
			local swing = -math.sin(phase) * 0.5
			part.CFrame = root.CFrame * CFrame.new(part.Position - root.Position) * CFrame.Angles(swing, 0, 0)
		end
	end

	return delta.Magnitude <= step + 2
end

local function spawnPatrols(sectorModel: Model, sector: Types.SectorConfig, zStart: number, zEnd: number)
	if not policeUnits[sector.id] then
		policeUnits[sector.id] = { patrol = {}, chasers = {} }
	end

	for i = 1, sector.patrolCount do
		local x = math.random(-80, 80)
		local z = math.random(zEnd + 10, zStart - 10)
		local pos = Vector3.new(x, 3, z)

		local police = createPoliceModel(`Patrol_${sector.id}_${i}`, pos, sector.themeColor, sectorModel)
		table.insert(policeUnits[sector.id].patrol, police)

		task.spawn(function()
			while police.Parent do
				local target = Vector3.new(math.random(-80, 80), 3, math.random(zEnd + 10, zStart - 10))

				while police.Parent and not walkPolice(police, target, sector.patrolSpeed) do
					task.wait(0.1)
				end

				if police.Parent then
					task.wait(math.random(3, 8))
				end
			end
		end)
	end
end

local function buildSector(worldFolder: Folder, sector: Types.SectorConfig)
	local sectorModel = Instance.new("Model")
	sectorModel.Name = `Sector_${sector.id}_${sector.name:gsub("%s+", "_")}`
	sectorModel.Parent = worldFolder
	sectorModels[sector.id] = sectorModel

	local zStart = SECTOR_START_Z + SECTOR_Z_OFFSETS[sector.id]
	local zEnd = zStart - sector.zoneLength
	local zCenter = (zStart + zEnd) / 2

	-- Banda de suelo coloreada
	local zoneBand = Instance.new("Part")
	zoneBand.Name = "ZoneBand"
	zoneBand.Size = Vector3.new(200, 0.5, sector.zoneLength)
	zoneBand.Position = Vector3.new(0, 0.2, zCenter)
	zoneBand.Anchored = true
	zoneBand.Color = sector.themeColor
	zoneBand.Material = Enum.Material.SmoothPlastic
	zoneBand.Transparency = 0.85
	zoneBand.CanCollide = false
	zoneBand.Parent = sectorModel

	-- Kiosco
	local kioskX = sector.side * 50
	local kioskZ = zCenter

	buildKiosk(sectorModel, sector, kioskX, kioskZ)

	-- Billboard sector
	local sectorSign = Instance.new("Part")
	sectorSign.Name = "SectorSign"
	sectorSign.Size = Vector3.new(1, 1, 1)
	sectorSign.Position = Vector3.new(0, 18, zCenter)
	sectorSign.Anchored = true
	sectorSign.Transparency = 1
	sectorSign.CanCollide = false
	sectorSign.Parent = sectorModel

	local sectorBillboard = Instance.new("BillboardGui")
	sectorBillboard.Size = UDim2.fromScale(8, 2)
	sectorBillboard.MaxDistance = 120
	sectorBillboard.AlwaysOnTop = true
	sectorBillboard.StudsOffset = Vector3.new(0, 1, 0)
	sectorBillboard.LightInfluence = 0
	sectorBillboard.Adornee = sectorSign
	sectorBillboard.Parent = sectorSign

	local sectorLabel = Instance.new("TextLabel")
	sectorLabel.Size = UDim2.fromScale(1, 1)
	sectorLabel.BackgroundColor3 = Color3.fromRGB(47, 54, 53)
	sectorLabel.BackgroundTransparency = 0.2
	sectorLabel.Text = sector.name
	sectorLabel.TextColor3 = sector.themeColor
	sectorLabel.TextScaled = true
	sectorLabel.TextWrapped = true
	sectorLabel.TextXAlignment = Enum.TextXAlignment.Center
	sectorLabel.Font = Enum.Font.GothamBold
	sectorLabel.Parent = sectorBillboard

	-- Barrera visual inicio sector
	local barrier = Instance.new("Part")
	barrier.Name = "SectorBarrier"
	barrier.Size = Vector3.new(120, 4, 2)
	barrier.Position = Vector3.new(0, 2, zStart)
	barrier.Anchored = true
	barrier.Color = sector.themeColor
	barrier.Material = Enum.Material.Neon
	barrier.Transparency = 0.5
	barrier.CanCollide = false
	barrier.Parent = sectorModel

	-- Patrullas policiales
	spawnPatrols(sectorModel, sector, zStart, zEnd)
end

-- ========== CONSTRUCCIÓN DEL MUNDO ==========
local function buildWorld()
	print("[SectorSystem] Construyendo mundo...")

	-- Limpiar anterior - destruir SectorWorld completo para evitar duplicados
	local existingWorld = Workspace:FindFirstChild("SectorWorld")
	if existingWorld then
		existingWorld:Destroy()
	end

	-- Limpiar sectorModels
	for _, model in pairs(sectorModels) do
		if model.Parent then
			model:Destroy()
		end
	end
	sectorModels = {}

	-- Carpeta contenedora nueva
	local worldFolder = Instance.new("Folder")
	worldFolder.Name = "SectorWorld"
	worldFolder.Parent = Workspace

	-- Baseplate
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if not baseplate or not baseplate:IsA("BasePart") then
		baseplate = Instance.new("Part")
		baseplate.Name = "Baseplate"
		baseplate.Parent = Workspace
	end
	baseplate.Size = Vector3.new(1536, 2, 1536)
	baseplate.Position = Vector3.new(0, -1, 0)
	baseplate.Anchored = true
	baseplate.Material = Enum.Material.Grass
	baseplate.Color = Color3.fromRGB(82, 150, 68)
	baseplate.TopSurface = Enum.SurfaceType.Smooth
	baseplate.BottomSurface = Enum.SurfaceType.Smooth

	-- Limpiar SpawnLocations
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("SpawnLocation") then
			obj:Destroy()
		end
	end

	-- ========== LIMPIEZA CINTA_13, CINTA_21, CINTA_5 (RetroGrassWorld.Training) ==========
	local training = Workspace:FindFirstChild("RetroGrassWorld")
		and Workspace.RetroGrassWorld:FindFirstChild("Training")
	if training then
		for _, name in ipairs({ "cinta_13", "cinta_21", "cinta_5" }) do
			local part = training:FindFirstChild(name)
			if part then
				part:Destroy()
				print(`[SectorSystem] Eliminada Part antigua: ${name}`)
			end
		end
	end

	-- ========== ZONA SEGURA (LOBBY) - AGRANDADA ==========
	local safeZone = Instance.new("Part")
	safeZone.Name = "ZonaSegura"
	safeZone.Size = Vector3.new(400, 30, 300)
	safeZone.Position = Vector3.new(0, 15, 0)
	safeZone.Anchored = true
	safeZone.Transparency = 1
	safeZone.CanCollide = false
	safeZone.CanTouch = true
	safeZone.Parent = worldFolder

	-- Touch: entregar botín
	safeZone.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return
		end

		local player = Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end

		local profile = getDataSystem().GetProfile(player)
		if not profile or not profile.inventory or not next(profile.inventory) then
			return
		end

		-- Vender todo el inventario Y agregar productos únicos a la tienda
		local totalEarned = 0
		local newProductsAdded = {}

		for productId, amount in pairs(profile.inventory) do
			-- Buscar valor del producto
			local product = ProductsConfig.allProducts[productId]
			if product then
				local rarityMult = Constants.RARITY_VALUE_MULTIPLIERS[product.rarity] or 1
				-- Encontrar sector
				local sectorMult = 1
				for _, sector in pairs(ProductsConfig.sectors) do
					for _, p in ipairs(sector.products) do
						if p.id == productId then
							sectorMult = sector.rewardMultiplier
							break
						end
					end
				end
				local value = math.floor(
					product.baseValue
						* rarityMult
						* sectorMult
						* amount
						* profile.evolutions.moneyMultiplier
						* profile.evolutions.luckMultiplier
				)
				totalEarned += value

				-- Agregar producto a la tienda si no lo tiene (primera vez que lo entrega)
				if not profile.shop.ownedProducts[productId] then
					table.insert(newProductsAdded, productId)
				end
			end
		end

		if totalEarned > 0 then
			getDataSystem().AddMoney(player, totalEarned, "SectorDelivery")
			profile.inventory = {}
			profile.stats.totalSold += 1
			getDataSystem().SetValue(player, "inventory", {})
			getDataSystem().IncrementValue(player, "stats.totalSold", 1)

			-- Agregar productos nuevos a la tienda
			for _, productId in ipairs(newProductsAdded) do
				getDataSystem().SetValue(player, `shop.ownedProducts.${productId}`, true)
			end

			-- Notificar cliente
			local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
			if notify then
				(notify :: RemoteEvent):FireClient(
					player,
					`¡Entregaste botín por $${Utils.formatNumber(totalEarned)}!`,
					"Success"
				)

				-- Notificar productos nuevos desbloqueados
				for _, productId in ipairs(newProductsAdded) do
					local product = ProductsConfig.allProducts[productId]
					local productName = product and product.displayName or productId
					task.wait(0.5);
					(notify :: RemoteEvent):FireClient(
						player,
						`¡Nuevo producto desbloqueado en tu tienda: ${productName}!`,
						"Success"
					)
				end
			end

			-- Refrescar visuales del negocio
			local slot = playerSlots[player.UserId]
			if slot then
				local worldFolder = Workspace:FindFirstChild("SectorWorld")
				if worldFolder then
					local businessModel = worldFolder:FindFirstChild(`Business_${slot}`)
					if businessModel then
						updateBusinessProducts(businessModel, profile)
						-- Ya no es "nuevo jugador" si tiene productos
						businessModel:SetAttribute("IsNewPlayer", false)
					end
				end
			end

			-- Notificar al ShopSystem para actualizar NPCs
			local shopSystem = require(script.Parent.ShopSystem)
			if shopSystem and shopSystem.AddStolenProductToShop then
				for _, productId in ipairs(newProductsAdded) do
					shopSystem.AddStolenProductToShop(player, productId)
				end
			end

			-- Quitar visual de botín
			local visual = lootVisuals[player]
			if visual and visual.Parent then
				visual:Destroy()
			end
			lootVisuals[player] = nil
		end
	end)

	-- ========== LOBBY MEJORADO: PISO LLANO + ZONA DE NEGOCIOS ANCHA + MUROS LATERALES ==========

	-- Piso principal del lobby - PLANO Y AMPLIO (400x300)
	local lobbyFloor = Instance.new("Part")
	lobbyFloor.Name = "LobbyFloor"
	lobbyFloor.Size = Vector3.new(400, 1, 300)
	lobbyFloor.Position = Vector3.new(0, 0.5, 0)
	lobbyFloor.Anchored = true
	lobbyFloor.Material = Enum.Material.SmoothPlastic
	lobbyFloor.Color = Color3.fromRGB(120, 190, 85) -- Verde pasto vibrante
	lobbyFloor.Parent = worldFolder
	lobbyFloor.TopSurface = Enum.SurfaceType.Smooth

	-- Base de concreto debajo del pasto (para que se vea sólido)
	local lobbyBase = Instance.new("Part")
	lobbyBase.Name = "LobbyBase"
	lobbyBase.Size = Vector3.new(404, 4, 304)
	lobbyBase.Position = Vector3.new(0, -2, 0)
	lobbyBase.Anchored = true
	lobbyBase.Material = Enum.Material.Concrete
	lobbyBase.Color = Color3.fromRGB(100, 100, 100)
	lobbyBase.Parent = worldFolder

	-- ========== MUROS GRANDES EN LOS LADOS (Límites del lobby) ==========
	-- Muro izquierdo
	local leftWall = Instance.new("Part")
	leftWall.Name = "LeftWall"
	leftWall.Size = Vector3.new(8, 25, 320)
	leftWall.Position = Vector3.new(-204, 12.5, 0)
	leftWall.Anchored = true
	leftWall.Material = Enum.Material.Brick
	leftWall.Color = Color3.fromRGB(140, 90, 60)
	leftWall.Parent = worldFolder

	-- Muro derecho
	local rightWall = Instance.new("Part")
	rightWall.Name = "RightWall"
	rightWall.Size = Vector3.new(8, 25, 320)
	rightWall.Position = Vector3.new(204, 12.5, 0)
	rightWall.Anchored = true
	rightWall.Material = Enum.Material.Brick
	rightWall.Color = Color3.fromRGB(140, 90, 60)
	rightWall.Parent = worldFolder

	-- Muro trasero (detrás de la zona de spawn)
	local backWall = Instance.new("Part")
	backWall.Name = "BackWall"
	backWall.Size = Vector3.new(420, 25, 8)
	backWall.Position = Vector3.new(0, 12.5, 154)
	backWall.Anchored = true
	backWall.Material = Enum.Material.Brick
	backWall.Color = Color3.fromRGB(140, 90, 60)
	backWall.Parent = worldFolder

	-- Muro frontal (hacia los sectores/policía) - MÁS BAJO para ver los sectores
	local frontWall = Instance.new("Part")
	frontWall.Name = "FrontWall"
	frontWall.Size = Vector3.new(420, 12, 8)
	frontWall.Position = Vector3.new(0, 6, -154)
	frontWall.Anchored = true
	frontWall.Material = Enum.Material.Brick
	frontWall.Color = Color3.fromRGB(140, 90, 60)
	frontWall.Parent = worldFolder

	-- ========== CORREDOR AMURALLADO DE ROBO (Zona Negocios → Policía → Sectores) ==========
	-- Este corredor guía a los jugadores desde sus negocios hacia los kioscos de robo
	-- Tiene muros a los lados para mantener el movimiento recto y delimitado

	-- Parámetros del corredor
	local CORRIDOR_WIDTH = 30
	local CORRIDOR_WALL_HEIGHT = 16
	local CORRIDOR_WALL_THICKNESS = 4
	local CORRIDOR_START_Z = -150  -- Empieza al final de la zona de negocios
	local CORRIDOR_END_Z = -900    -- Llega hasta el final del último sector

	-- Muro IZQUIERDO del corredor (continúa desde el muro del lobby)
	local corridorLeftWall = Instance.new("Part")
	corridorLeftWall.Name = "CorridorLeftWall"
	corridorLeftWall.Size = Vector3.new(CORRIDOR_WALL_THICKNESS, CORRIDOR_WALL_HEIGHT, CORRIDOR_END_Z - CORRIDOR_START_Z)
	corridorLeftWall.Position = Vector3.new(-204 - CORRIDOR_WALL_THICKNESS/2, CORRIDOR_WALL_HEIGHT/2, (CORRIDOR_START_Z + CORRIDOR_END_Z)/2)
	corridorLeftWall.Anchored = true
	corridorLeftWall.Material = Enum.Material.Concrete
	corridorLeftWall.Color = Color3.fromRGB(80, 70, 65)
	corridorLeftWall.Parent = worldFolder

	-- Muro DERECHO del corredor
	local corridorRightWall = Instance.new("Part")
	corridorRightWall.Name = "CorridorRightWall"
	corridorRightWall.Size = Vector3.new(CORRIDOR_WALL_THICKNESS, CORRIDOR_WALL_HEIGHT, CORRIDOR_END_Z - CORRIDOR_START_Z)
	corridorRightWall.Position = Vector3.new(204 + CORRIDOR_WALL_THICKNESS/2, CORRIDOR_WALL_HEIGHT/2, (CORRIDOR_START_Z + CORRIDOR_END_Z)/2)
	corridorRightWall.Anchored = true
	corridorRightWall.Material = Enum.Material.Concrete
	corridorRightWall.Color = Color3.fromRGB(80, 70, 65)
	corridorRightWall.Parent = worldFolder

	-- Suelo del corredor (asfalto oscuro - zona de "peligro")
	local corridorFloor = Instance.new("Part")
	corridorFloor.Name = "CorridorFloor"
	corridorFloor.Size = Vector3.new(CORRIDOR_WIDTH + 4, 0.5, CORRIDOR_END_Z - CORRIDOR_START_Z)
	corridorFloor.Position = Vector3.new(0, 0.75, (CORRIDOR_START_Z + CORRIDOR_END_Z)/2)
	corridorFloor.Anchored = true
	corridorFloor.Material = Enum.Material.Asphalt
	corridorFloor.Color = Color3.fromRGB(45, 45, 50)
	corridorFloor.Parent = worldFolder

	-- Base de concreto bajo el corredor
	local corridorBase = Instance.new("Part")
	corridorBase.Name = "CorridorBase"
	corridorBase.Size = Vector3.new(CORRIDOR_WIDTH + 8, 4, CORRIDOR_END_Z - CORRIDOR_START_Z)
	corridorBase.Position = Vector3.new(0, -2, (CORRIDOR_START_Z + CORRIDOR_END_Z)/2)
	corridorBase.Anchored = true
	corridorBase.Material = Enum.Material.Concrete
	corridorBase.Color = Color3.fromRGB(60, 60, 60)
	corridorBase.Parent = worldFolder

	-- Líneas amarillas centrales (estilo carretera)
	for i = CORRIDOR_START_Z, CORRIDOR_END_Z, 25 do
		local line = Instance.new("Part")
		line.Name = "CorridorCenterLine"
		line.Size = Vector3.new(2, 0.1, 12)
		line.Position = Vector3.new(0, 0.85, i)
		line.Anchored = true
		line.Material = Enum.Material.Neon
		line.Color = Color3.fromRGB(255, 200, 50)
		line.CanCollide = false
		line.Parent = worldFolder
	end

	-- Postes de luz cada 40 studs a lo largo del corredor
	for z = CORRIDOR_START_Z, CORRIDOR_END_Z, 40 do
		for _, side in ipairs({ -1, 1 }) do
			local postX = side * (CORRIDOR_WIDTH/2 + 2)
			local post = Instance.new("Part")
			post.Name = `CorridorLightPost_${side > 0 and "R" or "L"}_${math.abs(z)}`
			post.Size = Vector3.new(1.5, CORRIDOR_WALL_HEIGHT + 4, 1.5)
			post.Position = Vector3.new(postX, CORRIDOR_WALL_HEIGHT/2 + 2, z)
			post.Anchored = true
			post.Material = Enum.Material.Metal
			post.Color = Color3.fromRGB(60, 60, 65)
			post.Parent = worldFolder

			-- Luz en el poste
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 180, 100)
			light.Brightness = 1.5
			light.Range = 25
			light.Shadows = true
			light.Parent = post

			-- Parte superior del poste (lámpara)
			local lamp = Instance.new("Part")
			lamp.Name = "Lamp"
			lamp.Size = Vector3.new(3, 1, 3)
			lamp.Shape = Enum.PartType.Cylinder
			lamp.Orientation = Vector3.new(0, 0, 90)
			lamp.Position = Vector3.new(postX, CORRIDOR_WALL_HEIGHT + 3.5, z)
			lamp.Anchored = true
			lamp.Material = Enum.Material.Neon
			lamp.Color = Color3.fromRGB(255, 220, 150)
			lamp.Parent = post
		end
	end

	-- Marcadores de sectores a lo largo del corredor (indican dónde empieza cada sector)
	for _, sector in ipairs(ProductsConfig.sectors) do
		local sectorZ = SECTOR_START_Z + SECTOR_Z_OFFSETS[sector.id]
		local markerZ = sectorZ + 20 -- Justo antes de la barrera del sector

		-- Panel informativo en el muro izquierdo
		local infoPanel = Instance.new("Part")
		infoPanel.Name = `SectorMarker_${sector.id}_${sector.name:gsub("%s+", "_")}`
		infoPanel.Size = Vector3.new(0.5, 8, 6)
		infoPanel.Position = Vector3.new(-204 - CORRIDOR_WALL_THICKNESS/2 - 0.25, 10, markerZ)
		infoPanel.Anchored = true
		infoPanel.Material = Enum.Material.Neon
		infoPanel.Color = sector.themeColor
		infoPanel.Transparency = 0.3
		infoPanel.CanCollide = false
		infoPanel.Parent = worldFolder

		-- Billboard con info del sector (tamaño normal, informativo)
		local markerSign = Instance.new("Part")
		markerSign.Name = "MarkerSign"
		markerSign.Size = Vector3.new(1, 1, 1)
		markerSign.Position = Vector3.new(-204 - CORRIDOR_WALL_THICKNESS/2 - 2, 14, markerZ)
		markerSign.Anchored = true
		markerSign.Transparency = 1
		markerSign.CanCollide = false
		markerSign.Parent = worldFolder

		local markerBillboard = Instance.new("BillboardGui")
		markerBillboard.Size = UDim2.fromScale(8, 2.5)  -- Tamaño normal
		markerBillboard.MaxDistance = 100
		markerBillboard.AlwaysOnTop = true
		markerBillboard.StudsOffset = Vector3.new(0, 2, 0)
		markerBillboard.LightInfluence = 0
		markerBillboard.Adornee = markerSign
		markerBillboard.Parent = markerSign

		local markerLabel = Instance.new("TextLabel")
		markerLabel.Size = UDim2.fromScale(1, 1)
		markerLabel.BackgroundTransparency = 0.4
		markerLabel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
		markerLabel.TextColor3 = sector.themeColor
		markerLabel.TextScaled = true
		markerLabel.TextWrapped = true
		markerLabel.TextXAlignment = Enum.TextXAlignment.Center
		markerLabel.TextYAlignment = Enum.TextYAlignment.Center
		markerLabel.Font = Enum.Font.GothamMedium
		markerLabel.TextStrokeTransparency = 0
		markerLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		markerLabel.Text = `SECTOR ${sector.id}: ${sector.name}\nVel. req: ${sector.requiredSpeed} | Mult: ${sector.rewardMultiplier}x`
		markerLabel.Parent = markerBillboard
	end

	-- Barreras de seguridad al inicio del corredor (puerta de entrada)
	for _, side in ipairs({ -1, 1 }) do
		local gate = Instance.new("Part")
		gate.Name = `CorridorGate_${side > 0 and "Right" or "Left"}`
		gate.Size = Vector3.new(6, 8, 2)
		gate.Position = Vector3.new(side * (CORRIDOR_WIDTH/2 + 1), 4, CORRIDOR_START_Z + 10)
		gate.Anchored = true
		gate.Material = Enum.Material.Metal
		gate.Color = Color3.fromRGB(100, 100, 110)
		gate.Parent = worldFolder

		-- Leva/barrera animada (visual)
		local barrier = Instance.new("Part")
		barrier.Name = "GateBarrier"
		barrier.Size = Vector3.new(2, 0.5, CORRIDOR_WIDTH - 4)
		barrier.Position = Vector3.new(0, 6, CORRIDOR_START_Z + 10)
		barrier.Anchored = true
		barrier.Material = Enum.Material.Neon
		barrier.Color = Color3.fromRGB(255, 100, 100)
		barrier.Transparency = 0.5
		barrier.CanCollide = false
		barrier.Parent = worldFolder

		-- Efecto de parpadeo en la barrera
		task.spawn(function()
			while barrier.Parent do
				barrier.Transparency = 0.3
				task.wait(0.5)
				barrier.Transparency = 0.7
				task.wait(0.5)
			end
		end)
	end

	-- Billboard de entrada al corredor (tamaño normal, advertencia clara)
	local corridorEntrySign = Instance.new("Part")
	corridorEntrySign.Name = "CorridorEntrySign"
	corridorEntrySign.Size = Vector3.new(1, 1, 1)
	corridorEntrySign.Position = Vector3.new(0, 18, CORRIDOR_START_Z + 10)
	corridorEntrySign.Anchored = true
	corridorEntrySign.Transparency = 1
	corridorEntrySign.CanCollide = false
	corridorEntrySign.Parent = worldFolder

	local entryBillboard = Instance.new("BillboardGui")
	entryBillboard.Size = UDim2.fromScale(10, 2.5)  -- Tamaño normal
	entryBillboard.MaxDistance = 100
	entryBillboard.AlwaysOnTop = true
	entryBillboard.StudsOffset = Vector3.new(0, 2, 0)
	entryBillboard.LightInfluence = 0
	entryBillboard.Adornee = corridorEntrySign
	entryBillboard.Parent = corridorEntrySign

	local entryLabel = Instance.new("TextLabel")
	entryLabel.Size = UDim2.fromScale(1, 1)
	entryLabel.BackgroundTransparency = 0.3
	entryLabel.BackgroundColor3 = Color3.fromRGB(25, 15, 15)
	entryLabel.TextColor3 = Color3.fromRGB(255, 180, 80)
	entryLabel.TextScaled = true
	entryLabel.TextWrapped = true
	entryLabel.TextXAlignment = Enum.TextXAlignment.Center
	entryLabel.TextYAlignment = Enum.TextYAlignment.Center
	entryLabel.Font = Enum.Font.GothamBold
	entryLabel.TextStrokeTransparency = 0
	entryLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	entryLabel.Text = "⚠ ZONA DE RIESGO ⚠\nCorre a los kioscos • Evita policía • Entrega en zona segura"
	entryLabel.Parent = entryBillboard

	-- Postes decorativos en las esquinas de los muros
	for _, corner in ipairs({
		{ x = -204, z = -154 }, { x = 204, z = -154 },
		{ x = -204, z = 154 }, { x = 204, z = 154 },
	}) do
		local post = Instance.new("Part")
		post.Name = "CornerPost"
		post.Size = Vector3.new(2, 28, 2)
		post.Position = Vector3.new(corner.x, 14, corner.z)
		post.Anchored = true
		post.Material = Enum.Material.WoodPlanks
		post.Color = Color3.fromRGB(80, 50, 30)
		post.Parent = worldFolder

		-- Luz en el poste
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 220, 150)
		light.Brightness = 1
		light.Range = 20
		light.Parent = post
	end

	-- Senderos de piedra en los bordes internos
	for _, pathData in ipairs({
		{ pos = Vector3.new(0, 0.6, -145), size = Vector3.new(380, 0.2, 8), name = "PathFront" },
		{ pos = Vector3.new(0, 0.6, 145), size = Vector3.new(380, 0.2, 8), name = "PathBack" },
		{ pos = Vector3.new(-195, 0.6, 0), size = Vector3.new(8, 0.2, 280), name = "PathLeft" },
		{ pos = Vector3.new(195, 0.6, 0), size = Vector3.new(8, 0.2, 280), name = "PathRight" },
	}) do
		local path = Instance.new("Part")
		path.Name = pathData.name
		path.Size = pathData.size
		path.Position = pathData.pos
		path.Anchored = true
		path.Material = Enum.Material.Cobblestone
		path.Color = Color3.fromRGB(130, 120, 110)
		path.Parent = worldFolder
	end

	-- ========== ZONA DE NEGOCIOS AMPLIADA (entre lobby y sectores) ==========
	-- Esta zona es donde aparecen los negocios de los jugadores
	local businessZone = Instance.new("Part")
	businessZone.Name = "BusinessZone"
	businessZone.Size = Vector3.new(380, 0.5, 80)
	businessZone.Position = Vector3.new(0, 0.75, -110)
	businessZone.Anchored = true
	businessZone.Material = Enum.Material.Pavement
	businessZone.Color = Color3.fromRGB(110, 105, 95) -- Gris pavimento
	businessZone.Parent = worldFolder

	-- Bordes de la zona de negocios
	for _, edgeData in ipairs({
		{ pos = Vector3.new(0, 0.8, -70), size = Vector3.new(380, 0.3, 4), name = "BizEdgeFront" },
		{ pos = Vector3.new(0, 0.8, -150), size = Vector3.new(380, 0.3, 4), name = "BizEdgeBack" },
		{ pos = Vector3.new(-190, 0.8, -110), size = Vector3.new(4, 0.3, 80), name = "BizEdgeLeft" },
		{ pos = Vector3.new(190, 0.8, -110), size = Vector3.new(4, 0.3, 80), name = "BizEdgeRight" },
	}) do
		local edge = Instance.new("Part")
		edge.Name = edgeData.name
		edge.Size = edgeData.size
		edge.Position = edgeData.pos
		edge.Anchored = true
		edge.Material = Enum.Material.Cobblestone
		edge.Color = Color3.fromRGB(100, 95, 85)
		edge.Parent = worldFolder
	end

	-- ========== ZONA DE POLICÍA / ENTRADA A SECTORES (MÁS AMPLIA) ==========
	-- Área amplia frente al lobby donde patrullan los policías y se accede a sectores
	local policeZone = Instance.new("Part")
	policeZone.Name = "PoliceZone"
	policeZone.Size = Vector3.new(380, 0.5, 120)
	policeZone.Position = Vector3.new(0, 0.75, -200)
	policeZone.Anchored = true
	policeZone.Material = Enum.Material.Asphalt
	policeZone.Color = Color3.fromRGB(60, 60, 65) -- Asfalto oscuro
	policeZone.Parent = worldFolder

	-- Líneas amarillas en zona de policía (estilo carretera)
	for i = -180, 180, 30 do
		local line = Instance.new("Part")
		line.Name = "RoadLine"
		line.Size = Vector3.new(15, 0.1, 0.5)
		line.Position = Vector3.new(i, 0.8, -200)
		line.Anchored = true
		line.Material = Enum.Material.Neon
		line.Color = Color3.fromRGB(255, 220, 50)
		line.CanCollide = false
		line.Parent = worldFolder
	end

	-- Barreras laterales en zona de policía
	for _, side in ipairs({ -1, 1 }) do
		local barrier = Instance.new("Part")
		barrier.Name = `PoliceBarrier_${side > 0 and "Right" or "Left"}`
		barrier.Size = Vector3.new(4, 3, 140)
		barrier.Position = Vector3.new(side * 195, 1.5, -200)
		barrier.Anchored = true
		barrier.Material = Enum.Material.Concrete
		barrier.Color = Color3.fromRGB(180, 180, 180)
		barrier.Parent = worldFolder

		-- Reflectores en barreras
		for z = -250, -150, 20 do
			local reflector = Instance.new("Part")
			reflector.Name = "Reflector"
			reflector.Size = Vector3.new(0.5, 0.5, 0.5)
			reflector.Shape = Enum.PartType.Ball
			reflector.Position = Vector3.new(side * 197, 2.5, z)
			reflector.Anchored = true
			reflector.Material = Enum.Material.Neon
			reflector.Color = Color3.fromRGB(255, 100, 100)
			reflector.CanCollide = false
			reflector.Parent = barrier
		end
	end

	-- ========== ZONA DE SPAWN CENTRAL MEJORADA ==========
	local spawnZone = Instance.new("Part")
	spawnZone.Name = "SpawnZone"
	spawnZone.Size = Vector3.new(40, 1, 40)
	spawnZone.Position = Vector3.new(0, 1.5, 50)
	spawnZone.Anchored = true
	spawnZone.Transparency = 0.3
	spawnZone.Color = Color3.fromRGB(100, 255, 150)
	spawnZone.Material = Enum.Material.Neon
	spawnZone.CanCollide = false
	spawnZone.Parent = worldFolder

	-- Anillo decoratorio alrededor del spawn
	for i = 1, 8 do
		local angle = math.rad(i * 45)
		local ringPart = Instance.new("Part")
		ringPart.Name = `SpawnRing_${i}`
		ringPart.Size = Vector3.new(3, 0.5, 3)
		ringPart.Position = Vector3.new(math.cos(angle) * 25, 1.25, 50 + math.sin(angle) * 25)
		ringPart.Anchored = true
		ringPart.Material = Enum.Material.Neon
		ringPart.Color = Color3.fromRGB(100, 255, 150)
		ringPart.Transparency = 0.5
		ringPart.CanCollide = false
		ringPart.Parent = worldFolder
	end

	-- Billboard "ZONA DE INICIO" (centrado en nueva spawn zone Z=50)
	local spawnSign = Instance.new("Part")
	spawnSign.Name = "SpawnSign"
	spawnSign.Size = Vector3.new(1, 1, 1)
	spawnSign.Position = Vector3.new(0, 12, 50)
	spawnSign.Anchored = true
	spawnSign.Transparency = 1
	spawnSign.CanCollide = false
	spawnSign.Parent = worldFolder

	local spawnBillboard = Instance.new("BillboardGui")
	spawnBillboard.Size = UDim2.fromScale(12, 2.5)
	spawnBillboard.MaxDistance = 80
	spawnBillboard.AlwaysOnTop = true
	spawnBillboard.StudsOffset = Vector3.new(0, 2, 0)
	spawnBillboard.LightInfluence = 0
	spawnBillboard.Adornee = spawnSign
	spawnBillboard.Parent = spawnSign

	local spawnLabel = Instance.new("TextLabel")
	spawnLabel.Size = UDim2.fromScale(1, 1)
	spawnLabel.BackgroundTransparency = 1
	spawnLabel.Text = "🏠 ZONA DE INICIO - TU NEGOCIO ESTÁ EN LA ZONA DE PAVIMENTO"
	spawnLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
	spawnLabel.TextScaled = true
	spawnLabel.TextWrapped = true
	spawnLabel.TextXAlignment = Enum.TextXAlignment.Center
	spawnLabel.Font = Enum.Font.GothamBold
	spawnLabel.Parent = spawnBillboard

	-- Billboard lobby (arriba del muro trasero)
	local lobbySign = Instance.new("Part")
	lobbySign.Name = "LobbySign"
	lobbySign.Size = Vector3.new(1, 1, 1)
	lobbySign.Position = Vector3.new(0, 25, 140)
	lobbySign.Anchored = true
	lobbySign.Transparency = 1
	lobbySign.CanCollide = false
	lobbySign.Parent = worldFolder

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(10, 2)
	billboard.MaxDistance = 100
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.LightInfluence = 0
	billboard.Adornee = lobbySign
	billboard.Parent = lobbySign

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(47, 54, 53)
	label.BackgroundTransparency = 0.1
	label.Text = "ZONA SEGURA - ENTREGA TU BOTIN AQUI"
	label.TextColor3 = Color3.fromRGB(244, 205, 104)
	label.TextScaled = true
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard

	-- ========== SECTORES Y KIOSCOS ==========
	for _, sector in ipairs(ProductsConfig.sectors) do
		buildSector(worldFolder, sector)
	end

	-- Árboles decorativos
	buildTrees(worldFolder)

	print("[SectorSystem] Mundo construido")
end

local catchPlayer

local function startChase(player: Player, sectorId: number, kioskX: number, kioskZ: number)
	local sector = ProductsConfig.sectors[sectorId]
	if not sector then
		return
	end

	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return
	end

	-- Cancelar persecución anterior si existe
	if activeChases[player.UserId] then
		for _, chaser in ipairs(activeChases[player.UserId].chasers) do
			if chaser.Parent then
				chaser:Destroy()
			end
		end
	end

	local chasers = {}
	local numChasers = math.min(sector.patrolCount + 1, 4)

	for i = 1, numChasers do
		local spawnX = kioskX + (i - 2) * 5
		local spawnZ = kioskZ - 20 - i * 5
		local pos = Vector3.new(spawnX, 3, spawnZ)

		local chaser = createPoliceModel(`Chaser_${player.UserId}_${i}`, pos, Color3.fromRGB(255, 100, 100), Workspace)
		table.insert(chasers, chaser)
	end

	activeChases[player.UserId] = {
		player = player,
		sector = sectorId,
		chasers = chasers,
	}

	task.spawn(function()
		while activeChases[player.UserId] and player.Parent do
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not root then
				break
			end

			local target = Vector3.new(root.Position.X, 3, root.Position.Z)
			local allArrived = true

			for _, chaser in ipairs(chasers) do
				if chaser.Parent then
					local arrived = walkPolice(chaser, target, sector.policeSpeed)
					if not arrived then
						allArrived = false
					end

					-- Check catch
					local chaserRoot = chaser.PrimaryPart
					if chaserRoot and (chaserRoot.Position - target).Magnitude < 5 then
						catchPlayer(player)
						return
					end
				end
			end

			if allArrived then
				task.wait(0.1)
			else
				task.wait(0.1)
			end
		end

		-- Limpiar
		for _, chaser in ipairs(chasers) do
			if chaser.Parent then
				chaser:Destroy()
			end
		end
		activeChases[player.UserId] = nil
	end)
end

catchPlayer = function(player: Player)
	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return
	end

	-- Perder inventario
	profile.inventory = {}
	getDataSystem().SetValue(player, "inventory", {})

	-- Teleport a zona segura
	local char = player.Character
	if char then
		char:PivotTo(CFrame.new(0, 10, 40))
	end

	-- Quitar visual botín
	local visual = lootVisuals[player]
	if visual and visual.Parent then
		visual:Destroy()
	end
	lootVisuals[player] = nil

	-- Notificar
	local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
	if notify then
		(notify :: RemoteEvent):FireClient(player, "¡Te atraparon! Perdiste todo el botín.", "Error")
	end

	activeChases[player.UserId] = nil
end

-- ========== ROBO ==========
local function attemptRob(player: Player, sectorId: number, productId: string, productPart: Part)
	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return
	end

	local sector = ProductsConfig.sectors[sectorId]
	if not sector then
		return
	end

	-- Verificar velocidad
	if profile.currentSpeed < sector.requiredSpeed then
		local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
		if notify then
			(notify :: RemoteEvent):FireClient(
				player,
				`Necesitas ${sector.requiredSpeed} de velocidad. Tienes ${profile.currentSpeed}.`,
				"Error"
			)
		end
		return
	end

	-- Verificar cooldown (anti-spam)
	local now = os.clock()
	if productPart:GetAttribute("LastRob") and now - productPart:GetAttribute("LastRob") < 3 then
		return
	end
	productPart:SetAttribute("LastRob", now)

	-- Añadir al inventario
	local success = getDataSystem().AddToInventory(player, productId, 1)
	if not success then
		return
	end

	-- Visual de botín en jugador
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		local visual = Instance.new("Part")
		visual.Name = "LootVisual"
		visual.Size = Vector3.new(2, 2, 2)
		visual.Shape = Enum.PartType.Ball
		visual.Color = sector.themeColor
		visual.Material = Enum.Material.Neon
		visual.CanCollide = false
		visual.Massless = true
		visual.CFrame = root.CFrame * CFrame.new(0, 2, -2)
		visual.Parent = char

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = visual
		weld.Parent = visual

		lootVisuals[player] = visual
	end

	-- Iniciar persecución
	local kioskX = sector.side * 50
	local kioskZ = SECTOR_START_Z + SECTOR_Z_OFFSETS[sectorId]
	startChase(player, sectorId, kioskX, kioskZ)

	-- Notificar
	local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
	if notify then
		(notify :: RemoteEvent):FireClient(
			player,
			`¡Robaste ${ProductsConfig.allProducts[productId].displayName}! Corre a la zona segura.`,
			"Success"
		)
	end
end

-- ========== VISUALES QUE CAMBIAN SEGÚN NIVEL DE TIENDA (definido antes de buildPlayerBusiness) ==========
applyBusinessVisuals = function(businessModel: Model, level: number)
	local baseX = businessModel:GetAttribute("BaseX") or 0
	local baseZ = businessModel:GetAttribute("BaseZ") or 0
	-- Limpiar upgrades visuales previos
	local upgrades = businessModel:FindFirstChild("UpgradesVisual")
	if upgrades then
		upgrades:Destroy()
	end
	upgrades = Instance.new("Folder")
	upgrades.Name = "UpgradesVisual"
	upgrades.Parent = businessModel

	if level >= 5 then
		-- Mejorar materiales: paredes de ladrillo
		local backWall = businessModel:FindFirstChild("BackWall")
		if backWall then
			backWall.Material = Enum.Material.Brick
			backWall.Color = Color3.fromRGB(160, 100, 80)
		end
		-- Techo mejorado
		local roof = businessModel:FindFirstChild("Roof")
		if roof then
			roof.Material = Enum.Material.Slate
			roof.Color = Color3.fromRGB(80, 80, 90)
		end
	end

	if level >= 10 then
		-- Ventanas en la pared trasera
		for i = 1, 3 do
			local window = Instance.new("Part")
			window.Name = `Window_${i}`
			window.Size = Vector3.new(3, 2, 0.1)
			window.Position = Vector3.new(baseX - 6 + i * 6, 4, baseZ + 7.55)
			window.Anchored = true
			window.Material = Enum.Material.Glass
			window.Color = Color3.fromRGB(150, 200, 255)
			window.Transparency = 0.3
			window.Parent = upgrades
		end
		-- Letrero iluminado
		local signBoard = businessModel:FindFirstChild("SignBoard")
		if signBoard then
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 220, 150)
			light.Brightness = 2
			light.Range = 15
			light.Parent = signBoard
		end
	end

	if level >= 15 then
		-- Expansión: segunda planta (visual)
		local secondFloor = Instance.new("Part")
		secondFloor.Name = "SecondFloor"
		secondFloor.Size = Vector3.new(18, 4, 14)
		secondFloor.Position = Vector3.new(baseX, 9.5, baseZ)
		secondFloor.Anchored = true
		secondFloor.Material = Enum.Material.Brick
		secondFloor.Color = Color3.fromRGB(180, 120, 90)
		secondFloor.Parent = upgrades

		-- Barandilla
		for _, pos in ipairs({ { -8, 0 }, { 8, 0 }, { 0, -6 }, { 0, 6 } }) do
			local rail = Instance.new("Part")
			rail.Name = "BalconyRail"
			rail.Size = pos[1] == 0 and Vector3.new(16, 1, 0.2) or Vector3.new(0.2, 1, 12)
			rail.Position = Vector3.new(baseX + pos[1], 10.5, baseZ + pos[2])
			rail.Anchored = true
			rail.Material = Enum.Material.Metal
			rail.Color = Color3.fromRGB(100, 100, 120)
			rail.Parent = upgrades
		end
	end

	if level >= 20 then
		-- Nivel máximo: Tienda Premium - neón, cristal, efectos
		local backWall = businessModel:FindFirstChild("BackWall")
		if backWall then
			backWall.Material = Enum.Material.Glass
			backWall.Color = Color3.fromRGB(180, 220, 255)
			backWall.Transparency = 0.2
		end

		-- Techo de cristal
		local roof = businessModel:FindFirstChild("Roof")
		if roof then
			roof.Material = Enum.Material.Glass
			roof.Color = Color3.fromRGB(200, 230, 255)
			roof.Transparency = 0.3
		end

		-- Luces neón alrededor
		for _, side in ipairs({ "Left", "Right", "Front" }) do
			local neon = Instance.new("Part")
			neon.Name = `Neon_${side}`
			if side == "Front" then
				neon.Size = Vector3.new(20, 0.5, 0.2)
				neon.Position = Vector3.new(baseX, 3, baseZ - 8)
			else
				neon.Size = Vector3.new(0.2, 4, 16)
				neon.Position = Vector3.new(baseX + (side == "Left" and -10 or 10), 3.5, baseZ)
			end
			neon.Anchored = true
			neon.Material = Enum.Material.Neon
			neon.Color = Color3.fromRGB(255, 100, 200)
			neon.Parent = upgrades
		end

		-- Partículas de brillo
		local collectZone = businessModel:FindFirstChild("CollectZone")
		if collectZone then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
			emitter.Size = NumberSequence.new(0.5, 0)
			emitter.Lifetime = NumberRange.new(1, 2)
			emitter.Rate = 20
			emitter.Speed = NumberRange.new(1, 3)
			emitter.SpreadAngle = Vector2.new(180, 180)
			emitter.Drag = 1
			emitter.Parent = collectZone
		end
	end

	-- Actualizar nivel en letrero
	local levelSign = businessModel:FindFirstChild("LevelSign")
	local levelGui = levelSign and levelSign:FindFirstChild("BillboardGui")
	local levelLabel = levelGui and levelGui:FindFirstChild("TextLabel")
	if levelLabel then
		levelLabel.Text = `Nv. ${level}`
	end
end

-- ========== NEGOCIO INICIAL DEL JUGADOR (BARRIO HUMILDE) ==========
local function buildPlayerBusiness(worldFolder: Folder, slot: number, profile: Types.PlayerProfile)
	local pos = SLOT_POSITIONS[slot]
	if not pos then
		return
	end

	local side = pos.side
	-- Posición entre el slot (Z=30) y la zona de spawn (Z=80) -> Z=55
	local businessX = pos.x + (side * -15) -- A un lado del slot
	local businessZ = 55 -- Entre slot y zona de spawn, accesible para NPCs

	-- Determinar si es un jugador NUEVO (sin productos propios)
	local isNewPlayer = profile.shop.level <= 1 and (not next(profile.shop.ownedProducts))

	-- Modelo del negocio
	local businessModel = Instance.new("Model")
	businessModel.Name = `Business_${slot}`
	businessModel.Parent = worldFolder
	businessModel:SetAttribute("Slot", slot)
	businessModel:SetAttribute("Owner", profile.userId)
	businessModel:SetAttribute("Level", profile.shop.level)
	businessModel:SetAttribute("BaseX", businessX)
	businessModel:SetAttribute("BaseZ", businessZ)
	businessModel:SetAttribute("IsNewPlayer", isNewPlayer)

	-- ========== TIENDA TIPO "BARRIO HUMILDE" - NIVEL 1 (INICIO POBRE) ==========
	-- Suelo de la tienda - concreto crudo, sin pulir
	local shopFloor = Instance.new("Part")
	shopFloor.Name = "ShopFloor"
	shopFloor.Size = Vector3.new(20, 0.5, 15)
	shopFloor.Position = Vector3.new(businessX, 1.25, businessZ)
	shopFloor.Anchored = true
	shopFloor.Material = Enum.Material.Concrete
	shopFloor.Color = Color3.fromRGB(110, 100, 90) -- Concreto gris sucio
	shopFloor.Parent = businessModel

	-- Grietas en el suelo (detalle visual de pobreza)
	for i = 1, 5 do
		local crack = Instance.new("Part")
		crack.Name = `FloorCrack_${i}`
		crack.Size = Vector3.new(math.random(2, 5), 0.05, 0.1)
		crack.Position = Vector3.new(businessX + math.random(-9, 9), 1.27, businessZ + math.random(-7, 7))
		crack.Anchored = true
		crack.Material = Enum.Material.Concrete
		crack.Color = Color3.fromRGB(60, 55, 50)
		crack.Parent = businessModel
	end

	-- Pared trasera - chapa metálica oxidada, con agujeros
	local backWall = Instance.new("Part")
	backWall.Name = "BackWall"
	backWall.Size = Vector3.new(20, 6, 1)
	backWall.Position = Vector3.new(businessX, 3.5, businessZ + 7.5)
	backWall.Anchored = true
	backWall.Material = Enum.Material.CorrodedMetal
	backWall.Color = Color3.fromRGB(80, 60, 45)
	backWall.Parent = businessModel

	-- Agujeros en la pared (detalle visual)
	for i = 1, 3 do
		local hole = Instance.new("Part")
		hole.Name = `WallHole_${i}`
		hole.Size = Vector3.new(1, 1, 1.2)
		hole.Position = Vector3.new(businessX + math.random(-8, 8), 3.5 + math.random(-1, 2), businessZ + 8)
		hole.Anchored = true
		hole.Material = Enum.Material.Air
		hole.Transparency = 1
		hole.CanCollide = false
		hole.Parent = businessModel
	end

	-- Techo de lámina ondulada vieja
	local roof = Instance.new("Part")
	roof.Name = "Roof"
	roof.Size = Vector3.new(22, 0.3, 18)
	roof.Position = Vector3.new(businessX, 6.5, businessZ)
	roof.Anchored = true
	roof.Material = Enum.Material.CorrodedMetal
	roof.Color = Color3.fromRGB(90, 75, 60)
	roof.Parent = businessModel

	-- Gotera en el techo (partícula de agua)
	local drip = Instance.new("Part")
	drip.Name = "RoofDrip"
	drip.Size = Vector3.new(0.2, 2, 0.2)
	drip.Position = Vector3.new(businessX + math.random(-5, 5), 5.5, businessZ + math.random(-5, 5))
	drip.Anchored = true
	drip.Material = Enum.Material.Glass
	drip.Color = Color3.fromRGB(100, 150, 255)
	drip.Transparency = 0.7
	drip.CanCollide = false
	drip.Parent = businessModel

	-- Partícula de gotera
	local dripEmitter = Instance.new("ParticleEmitter")
	dripEmitter.Color = ColorSequence.new(Color3.fromRGB(100, 180, 255))
	dripEmitter.Size = NumberSequence.new(0.1, 0)
	dripEmitter.Lifetime = NumberRange.new(1, 2)
	dripEmitter.Rate = 2
	dripEmitter.Speed = NumberRange.new(5, 8)
	dripEmitter.SpreadAngle = Vector2.new(5, 5)
	dripEmitter.Acceleration = Vector3.new(0, -20, 0)
	dripEmitter.Parent = drip

	-- Postes de soporte (madera gastada, algunos torcidos)
	for _, corner in ipairs({ { -9, -7 }, { 9, -7 }, { -9, 7 }, { 9, 7 } }) do
		local post = Instance.new("Part")
		post.Name = "SupportPost"
		post.Size = Vector3.new(0.8, 6.5, 0.8)
		post.Position = Vector3.new(businessX + corner[1], 3.25, businessZ + corner[2])
		post.Anchored = true
		post.Material = Enum.Material.WoodPlanks
		post.Color = Color3.fromRGB(70, 45, 25)
		post.Parent = businessModel

		-- Algunos postes torcidos (visual de pobreza)
		if math.random() < 0.5 then
			post.CFrame = post.CFrame * CFrame.Angles(math.rad(math.random(-3, 3)), 0, math.rad(math.random(-3, 3)))
		end
	end

	-- ========== ESTANTERÍAS VACÍAS (esperando productos robados) ==========
	-- Estantería lateral izquierda - VACÍA al inicio
	local shelfLeft = Instance.new("Part")
	shelfLeft.Name = "Shelf_Left"
	shelfLeft.Size = Vector3.new(2, 5, 10)
	shelfLeft.Position = Vector3.new(businessX - 9, 3, businessZ + 2)
	shelfLeft.Anchored = true
	shelfLeft.Material = Enum.Material.WoodPlanks
	shelfLeft.Color = Color3.fromRGB(70, 50, 30)
	shelfLeft.Parent = businessModel

	-- Estantes internos izquierda - MARCADOS COMO VACÍOS
	for i = 1, 4 do
		local shelf = Instance.new("Part")
		shelf.Name = `ShelfLevel_${i}_L`
		shelf.Size = Vector3.new(1.8, 0.15, 9)
		shelf.Position = Vector3.new(businessX - 9, 1.2 + i * 1.1, businessZ + 2)
		shelf.Anchored = true
		shelf.Material = Enum.Material.WoodPlanks
		shelf.Color = Color3.fromRGB(80, 55, 35)
		shelf.Parent = businessModel

		-- Etiqueta "VACÍO" en estantes de jugadores nuevos
		if isNewPlayer then
			local emptyLabel = Instance.new("SurfaceGui")
			emptyLabel.Face = Enum.NormalId.Front
			emptyLabel.Adornee = shelf
			emptyLabel.Parent = shelf
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Text = "📦 VACÍO - Roba productos"
			text.TextColor3 = Color3.fromRGB(150, 100, 50)
			text.TextScaled = true
			text.Font = Enum.Font.Gotham
			text.Parent = emptyLabel
		end
	end

	-- Estantería lateral derecha - VACÍA al inicio
	local shelfRight = Instance.new("Part")
	shelfRight.Name = "Shelf_Right"
	shelfRight.Size = Vector3.new(2, 5, 10)
	shelfRight.Position = Vector3.new(businessX + 9, 3, businessZ + 2)
	shelfRight.Anchored = true
	shelfRight.Material = Enum.Material.WoodPlanks
	shelfRight.Color = Color3.fromRGB(70, 50, 30)
	shelfRight.Parent = businessModel

	-- Estantes internos derecha - MARCADOS COMO VACÍOS
	for i = 1, 4 do
		local shelf = Instance.new("Part")
		shelf.Name = `ShelfLevel_${i}_R`
		shelf.Size = Vector3.new(1.8, 0.15, 9)
		shelf.Position = Vector3.new(businessX + 9, 1.2 + i * 1.1, businessZ + 2)
		shelf.Anchored = true
		shelf.Material = Enum.Material.WoodPlanks
		shelf.Color = Color3.fromRGB(80, 55, 35)
		shelf.Parent = businessModel

		-- Etiqueta "VACÍO" en estantes de jugadores nuevos
		if isNewPlayer then
			local emptyLabel = Instance.new("SurfaceGui")
			emptyLabel.Face = Enum.NormalId.Front
			emptyLabel.Adornee = shelf
			emptyLabel.Parent = shelf
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Text = "📦 VACÍO - Roba productos"
			text.TextColor3 = Color3.fromRGB(150, 100, 50)
			text.TextScaled = true
			text.Font = Enum.Font.Gotham
			text.Parent = emptyLabel
		end
	end

	-- ========== PRODUCTOS VISUALES EN ESTANTERÍAS (SOLO LO QUE EL JUGADOR TIENE) ==========
	local function createProductVisual(productId: string, position: Vector3, parent: Instance)
		local product = ProductsConfig.allProducts[productId]
		if not product then
			return
		end

		local item = Instance.new("Part")
		item.Name = `Product_${productId}`
		item.Size = Vector3.new(1.2, 1.5, 1)
		item.Position = position
		item.Anchored = true
		item.Material = Enum.Material.Plastic
		item.Parent = parent

		-- Color según tipo de producto
		if productId == "cocacola" then
			item.Color = Color3.fromRGB(220, 20, 60) -- Rojo Coca-Cola
			-- Etiqueta
			local label = Instance.new("SurfaceGui")
			label.Face = Enum.NormalId.Front
			label.Adornee = item
			label.Parent = item
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Text = "Coca-Cola"
			text.TextColor3 = Color3.fromRGB(255, 255, 255)
			text.TextScaled = true
			text.Font = Enum.Font.GothamBold
			text.Parent = label
		elseif productId:find("manzana") then
			item.Color = Color3.fromRGB(180, 40, 40)
		elseif productId:find("cartera") then
			item.Color = Color3.fromRGB(100, 60, 30)
		elseif productId:find("reloj") then
			item.Color = Color3.fromRGB(180, 160, 80)
		elseif productId:find("zapatilla") then
			item.Color = Color3.fromRGB(60, 60, 60)
		else
			item.Color = Color3.fromRGB(150, 150, 150)
		end

		-- Rotación lenta para mostrar
		task.spawn(function()
			while item.Parent do
				item.CFrame = item.CFrame * CFrame.Angles(0, math.rad(1), 0)
				task.wait(0.05)
			end
		end)
	end

	-- SOLO colocar productos que el jugador REALMENTE tiene en su tienda
	local ownedProducts = {}
	for pid, owned in pairs(profile.shop.ownedProducts) do
		if owned then
			table.insert(ownedProducts, pid)
		end
	end

	-- Si es jugador nuevo SIN productos, NO poner productos de ejemplo
	-- Las estanterías se quedan vacías con cartel "VACÍO"
	if #ownedProducts > 0 then
		-- Colocar productos reales del jugador en las estanterías
		local shelfPositions = {
			Vector3.new(businessX - 7, 2.5, businessZ + 2),
			Vector3.new(businessX - 7, 3.6, businessZ + 2),
			Vector3.new(businessX - 7, 4.7, businessZ + 2),
			Vector3.new(businessX - 7, 5.8, businessZ + 2),
			Vector3.new(businessX + 7, 2.5, businessZ + 2),
			Vector3.new(businessX + 7, 3.6, businessZ + 2),
			Vector3.new(businessX + 7, 4.7, businessZ + 2),
			Vector3.new(businessX + 7, 5.8, businessZ + 2),
		}

		for i, productId in ipairs(ownedProducts) do
			if i <= #shelfPositions then
				createProductVisual(productId, shelfPositions[i], businessModel)
			end
		end
	end

	-- Mostrador frontal
	local counter = Instance.new("Part")
	counter.Name = "Counter"
	counter.Size = Vector3.new(18, 3, 2)
	counter.Position = Vector3.new(businessX, 1.5, businessZ - 7.5)
	counter.Anchored = true
	counter.Material = Enum.Material.WoodPlanks
	counter.Color = Color3.fromRGB(70, 45, 25)
	counter.Parent = businessModel

	-- Tapa del mostrador
	local counterTop = Instance.new("Part")
	counterTop.Name = "CounterTop"
	counterTop.Size = Vector3.new(18.5, 0.3, 2.5)
	counterTop.Position = Vector3.new(businessX, 3.15, businessZ - 7.5)
	counterTop.Anchored = true
	counterTop.Material = Enum.Material.WoodPlanks
	counterTop.Color = Color3.fromRGB(90, 60, 35)
	counterTop.Parent = businessModel

	-- Estantería trasera simple
	for i = 1, 3 do
		local shelf = Instance.new("Part")
		shelf.Name = `Shelf_${i}`
		shelf.Size = Vector3.new(16, 0.3, 2)
		shelf.Position = Vector3.new(businessX, 2 + i * 1.5, businessZ + 6)
		shelf.Anchored = true
		shelf.Material = Enum.Material.WoodPlanks
		shelf.Color = Color3.fromRGB(80, 55, 35)
		shelf.Parent = businessModel
	end

	-- Productos en estantería (visuales)
	for i = 1, 3 do
		for j = 1, 4 do
			local item = Instance.new("Part")
			item.Name = `Item_${i}_${j}`
			item.Size = Vector3.new(1.5, 1.8, 1.2)
			item.Position = Vector3.new(businessX - 6 + j * 4, 3.3 + i * 1.5, businessZ + 5.8)
			item.Anchored = true
			item.Material = Enum.Material.Plastic
			-- Colores variados para productos humildes
			local colors = {
				Color3.fromRGB(139, 69, 19), -- Marrón (cajas)
				Color3.fromRGB(180, 180, 180), -- Gris (latas)
				Color3.fromRGB(200, 150, 100), -- Beige (bolsas)
				Color3.fromRGB(100, 100, 100), -- Gris oscuro
			}
			item.Color = colors[math.random(1, #colors)]
			item.Parent = businessModel
		end
	end

	-- Toldo frontal (lona gastada)
	local awning = Instance.new("Part")
	awning.Name = "Awning"
	awning.Size = Vector3.new(20, 0.2, 6)
	awning.Position = Vector3.new(businessX, 5.5, businessZ - 10)
	awning.Anchored = true
	awning.Material = Enum.Material.Fabric
	awning.Color = Color3.fromRGB(160, 120, 80) -- Lona beige gastada
	awning.Parent = businessModel

	-- Flecos del toldo
	for i = 1, 10 do
		local fringe = Instance.new("Part")
		fringe.Name = `Fringe_${i}`
		fringe.Size = Vector3.new(0.1, 1.5, 0.1)
		fringe.Position = Vector3.new(businessX - 9.5 + i * 2, 4.5, businessZ - 10)
		fringe.Anchored = true
		fringe.Material = Enum.Material.Fabric
		fringe.Color = Color3.fromRGB(140, 100, 60)
		fringe.Parent = businessModel
	end

	-- Letrero del negocio
	local signPost = Instance.new("Part")
	signPost.Name = "SignPost"
	signPost.Size = Vector3.new(0.3, 8, 0.3)
	signPost.Position = Vector3.new(businessX, 5.5, businessZ - 11)
	signPost.Anchored = true
	signPost.Material = Enum.Material.WoodPlanks
	signPost.Color = Color3.fromRGB(60, 40, 25)
	signPost.Parent = businessModel

	local signBoard = Instance.new("Part")
	signBoard.Name = "SignBoard"
	signBoard.Size = Vector3.new(10, 3, 0.2)
	signBoard.Position = Vector3.new(businessX, 8, businessZ - 11)
	signBoard.Anchored = true
	signBoard.Material = Enum.Material.WoodPlanks
	signBoard.Color = Color3.fromRGB(80, 50, 30)
	signBoard.Parent = businessModel

	local signGui = Instance.new("SurfaceGui")
	signGui.Face = Enum.NormalId.Front
	signGui.Adornee = signBoard
	signGui.Parent = signBoard

	local signLabel = Instance.new("TextLabel")
	signLabel.Size = UDim2.fromScale(1, 1)
	signLabel.BackgroundTransparency = 1
	signLabel.Text = profile.shop.name or `Tienda de ${profile.username}`
	signLabel.TextColor3 = Color3.fromRGB(255, 220, 150)
	signLabel.TextScaled = true
	signLabel.Font = Enum.Font.GothamBold
	signLabel.Parent = signGui

	-- Nivel del negocio (billboard pequeño)
	local levelSign = Instance.new("Part")
	levelSign.Name = "LevelSign"
	levelSign.Size = Vector3.new(1, 1, 1)
	levelSign.Position = Vector3.new(businessX + 10, 8, businessZ - 11)
	levelSign.Anchored = true
	levelSign.Transparency = 1
	levelSign.CanCollide = false
	levelSign.Parent = businessModel

	local levelGui = Instance.new("BillboardGui")
	levelGui.Size = UDim2.fromScale(4, 1.5)
	levelGui.MaxDistance = 60
	levelGui.AlwaysOnTop = true
	levelGui.StudsOffset = Vector3.new(0, 1, 0)
	levelGui.LightInfluence = 0
	levelGui.Adornee = levelSign
	levelGui.Parent = levelSign

	local levelLabel = Instance.new("TextLabel")
	levelLabel.Size = UDim2.fromScale(1, 1)
	levelLabel.BackgroundTransparency = 1
	levelLabel.Text = `Nv. ${profile.shop.level}`
	levelLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
	levelLabel.TextScaled = true
	levelLabel.TextWrapped = true
	levelLabel.TextXAlignment = Enum.TextXAlignment.Center
	levelLabel.Font = Enum.Font.GothamBold
	levelLabel.Parent = levelGui

	-- Zona de recolección de ganancias (frente al mostrador)
	local collectZone = Instance.new("Part")
	collectZone.Name = "CollectZone"
	collectZone.Size = Vector3.new(6, 1, 3)
	collectZone.Position = Vector3.new(businessX, 1.5, businessZ - 11)
	collectZone.Anchored = true
	collectZone.Transparency = 0.8
	collectZone.Color = Color3.fromRGB(100, 255, 150)
	collectZone.Material = Enum.Material.Neon
	collectZone.CanCollide = false
	collectZone.Parent = businessModel

	-- SafeZone: zona segura para entregar botín (detrás del mostrador)
	local safeZone = Instance.new("Part")
	safeZone.Name = "SafeZone"
	safeZone.Size = Vector3.new(10, 5, 8)
	safeZone.Position = Vector3.new(businessX, 3, businessZ + 12)
	safeZone.Anchored = true
	safeZone.Transparency = 0.5
	safeZone.Color = Color3.fromRGB(100, 255, 100)
	safeZone.Material = Enum.Material.Neon
	safeZone.CanCollide = false
	safeZone.CanTouch = true
	safeZone.Parent = businessModel

	safeZone.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end

		local player = Players:GetPlayerFromCharacter(character)
		if not player or player.UserId ~= profile.userId then return end

		-- Reutilizar la lógica de entrega de la zona segura principal
		local playerProfile = getDataSystem().GetProfile(player)
		if not playerProfile or not playerProfile.inventory or not next(playerProfile.inventory) then return end

		local totalEarned = 0
		local newProductsAdded = {}

		for productId, amount in pairs(playerProfile.inventory) do
			local product = ProductsConfig.allProducts[productId]
			if product then
				local rarityMult = Constants.RARITY_VALUE_MULTIPLIERS[product.rarity] or 1
				local sectorMult = 1
				for _, sector in pairs(ProductsConfig.sectors) do
					for _, p in ipairs(sector.products) do
						if p.id == productId then
							sectorMult = sector.rewardMultiplier
							break
						end
					end
				end
				local value = math.floor(
					product.baseValue * rarityMult * sectorMult * amount
						* playerProfile.evolutions.moneyMultiplier
						* playerProfile.evolutions.luckMultiplier
				)
				totalEarned += value

				if not playerProfile.shop.ownedProducts[productId] then
					table.insert(newProductsAdded, productId)
				end
			end
		end

		if totalEarned > 0 then
			getDataSystem().AddMoney(player, totalEarned, "SectorDelivery")
			playerProfile.inventory = {}
			getDataSystem().SetValue(player, "inventory", {})

			for _, productId in ipairs(newProductsAdded) do
				getDataSystem().SetValue(player, `shop.ownedProducts.${productId}`, true)
			end

			local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
			if notify then
				(notify :: RemoteEvent):FireClient(
					player,
					`¡Entregaste botín por $${Utils.formatNumber(totalEarned)}!`,
					"Success"
				)
				for _, productId in ipairs(newProductsAdded) do
					local product = ProductsConfig.allProducts[productId]
					local productName = product and product.displayName or productId
					task.wait(0.5);
					(notify :: RemoteEvent):FireClient(
						player,
						`¡Nuevo producto desbloqueado en tu tienda: ${productName}!`,
						"Success"
					)
				end
			end

			local slot = playerSlots[player.UserId]
			if slot then
				local wFolder = Workspace:FindFirstChild("SectorWorld")
				if wFolder then
					local bModel = wFolder:FindFirstChild(`Business_${slot}`)
					if bModel then
						updateBusinessProducts(bModel, playerProfile)
						bModel:SetAttribute("IsNewPlayer", false)
					end
				end
			end

			local shopSystem = require(script.Parent.ShopSystem)
			if shopSystem and shopSystem.AddStolenProductToShop then
				for _, productId in ipairs(newProductsAdded) do
					shopSystem.AddStolenProductToShop(player, productId)
				end
			end

			local visual = lootVisuals[player]
			if visual and visual.Parent then visual:Destroy() end
			lootVisuals[player] = nil
		end
	end)

	local collectPrompt = Instance.new("ProximityPrompt")
	collectPrompt.Name = "CollectPrompt"
	collectPrompt.ActionText = "Cobrar"
	collectPrompt.ObjectText = "Ganancias"
	collectPrompt.KeyboardKeyCode = Enum.KeyCode.E
	collectPrompt.HoldDuration = 0.5
	collectPrompt.MaxActivationDistance = 10
	collectPrompt.RequiresLineOfSight = false
	collectPrompt.Parent = collectZone

	collectPrompt.Triggered:Connect(function(player: Player)
		if player.UserId == profile.userId then
			local result = getDataSystem().CollectShopEarnings(player)
			if result.success then
				-- Efecto visual
				local earningsLabel = Instance.new("TextLabel")
				earningsLabel.Size = UDim2.fromOffset(200, 50)
				earningsLabel.Position = UDim2.new(0.5, -100, 0.5, -50)
				earningsLabel.BackgroundTransparency = 1
				earningsLabel.Text = `+$${result.amount}`
				earningsLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
				earningsLabel.TextSize = 28
				earningsLabel.Font = Enum.Font.GothamBold
				earningsLabel.TextStrokeTransparency = 0
				earningsLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
				earningsLabel.ZIndex = 30
				earningsLabel.Parent = player.PlayerGui:WaitForChild("TreadmillUI") or player.PlayerGui

				local tween = TweenService:Create(
					earningsLabel,
					TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						Position = UDim2.new(0.5, -100, 0.5, -100),
						TextTransparency = 1,
					}
				)
				tween:Play()
				tween.Completed:Connect(function()
					earningsLabel:Destroy()
				end)
			end
		end
	end)

	-- Aplicar visuales según nivel de tienda
	applyBusinessVisuals(businessModel, profile.shop.level)
end

-- ========== API PÚBLICA ==========
function SectorSystem.Initialize()
	print("[SectorSystem] Initialize() LLAMADO")
	if isInitialized then
		warn("[SectorSystem] Ya inicializado, omitiendo...")
		return
	end
	isInitialized = true

	print("[SectorSystem] Inicializando...")

	buildWorld()

	-- Función local para inicializar jugador (usada para nuevos y existentes)
	local function initializePlayer(player: Player)
		print(`[SectorSystem] initializePlayer iniciado para ${player.Name} (UserId: ${player.UserId})`)
		task.wait(1) -- Esperar DataSystem
		local profile = getDataSystem().GetProfile(player)
		print(`[SectorSystem] Perfil para ${player.Name}: ${profile and "OK" or "NIL"}`)
		if profile then
			print(`  shop.level=${profile.shop.level}, ownedProducts=${next(profile.shop.ownedProducts) and "sí" or "no"}`)
		end
		local slot = assignSlot(player)
		print(`[SectorSystem] Jugador ${player.Name} (${player.UserId}) asignado a slot ${slot}`)
		if slot then
			-- Crear treadmill para el slot
			if profile then
				local equippedId = profile.treadmills.equipped or "treadmill_basic"
				local upgradeLevels = profile.treadmills.upgradeLevels or {}
				local upgradeLevel = upgradeLevels[equippedId] or 0
				SectorSystem.GetOrCreateTreadmill(slot, equippedId, upgradeLevel)

				-- ========== CREAR NEGOCIO INICIAL ==========
				local worldFolder = Workspace:FindFirstChild("SectorWorld")
				if worldFolder then
					-- Limpiar negocio anterior si existe (evita duplicados)
					local existingBusiness = worldFolder:FindFirstChild(`Business_${slot}`)
					if existingBusiness then
						print(`[SectorSystem] Eliminando negocio anterior Business_${slot}`)
						existingBusiness:Destroy()
					end
					buildPlayerBusiness(worldFolder, slot, profile)
					print(`[SectorSystem] Negocio Business_${slot} creado para ${player.Name}`)
				end
			else
				warn(`[SectorSystem] Perfil NO cargado para ${player.Name} tras esperar`)
			end
		else
			warn(`[SectorSystem] No se pudo asignar slot para ${player.Name}`)
		end
	end

	-- Inicializar jugadores YA existentes (importante para playtest en Studio)
	local players = Players:GetPlayers()
	print(`[SectorSystem] Jugadores existentes al iniciar: ${#players}`)
	for _, player in ipairs(players) do
		task.spawn(initializePlayer, player)
	end

	-- Asignar slots al unirse
	Players.PlayerAdded:Connect(initializePlayer)

	Players.PlayerRemoving:Connect(function(player: Player)
		releaseSlot(player)
		if activeChases[player.UserId] then
			for _, chaser in ipairs(activeChases[player.UserId].chasers) do
				if chaser.Parent then
					chaser:Destroy()
				end
			end
			activeChases[player.UserId] = nil
		end
		local visual = lootVisuals[player]
		if visual and visual.Parent then
			visual:Destroy()
		end
		lootVisuals[player] = nil
	end)

	-- RemoteFunction AttemptRob (fallback por si falla ProximityPrompt)
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local attemptRobRemote = remotes:FindFirstChild("AttemptRob")
	if attemptRobRemote then
		(attemptRobRemote :: RemoteFunction).OnServerInvoke = function(
			player: Player,
			sectorId: number,
			productId: string
		)
			-- Buscar el productPart
			local sectorModel = sectorModels[sectorId]
			if sectorModel then
				for _, obj in ipairs(sectorModel:GetDescendants()) do
					if obj:GetAttribute("ProductId") == productId and obj:GetAttribute("SectorId") == sectorId then
						attemptRob(player, sectorId, productId, obj)
						return { success = true }
					end
				end
			end
			return { success = false, error = "Producto no encontrado" }
		end
	end

	-- EnterSector (para tracking)
	local enterSector = remotes:FindFirstChild("EnterSector")
	if enterSector then
		(enterSector :: RemoteEvent).OnServerEvent:Connect(function(player: Player, sectorId: number)
			local profile = getDataSystem().GetProfile(player)
			if profile and sectorId > profile.currentSector then
				getDataSystem().UnlockSector(player, sectorId)
			end
		end)
	end

	print("[SectorSystem] Listo")
end

function SectorSystem.Update(dt: number)
	-- La policía corre en sus propios threads
end

function SectorSystem.SlowUpdate()
	-- Verificar chases rotos
	for userId, chase in pairs(activeChases) do
		local player = Players:GetPlayerByUserId(userId)
		if not player or not player.Parent then
			for _, chaser in ipairs(chase.chasers) do
				if chaser.Parent then
					chaser:Destroy()
				end
			end
			activeChases[userId] = nil
		end
	end
end

-- Obtener slot asignado de un jugador
function SectorSystem.GetPlayerSlot(player: Player): number?
	return getPlayerSlot(player)
end

-- Obtener todos los slots
function SectorSystem.GetPlayerSlots(): { [number]: number }
	return playerSlots
end

-- Refrescar visuales de slot (cuando compra/mejora tienda)
function SectorSystem.RefreshPlayerSlotVisuals(player: Player)
	local slot = getPlayerSlot(player)
	if not slot then
		return
	end

	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return
	end

	local treadmillId = profile.treadmills.equipped
	local upgradeLevels = profile.treadmills.upgradeLevels or {}
	local upgradeLevel = upgradeLevels[treadmillId] or 0

	local worldFolder = Workspace:FindFirstChild("SectorWorld")
	if not worldFolder then
		return
	end

	local treadmillModel = worldFolder:FindFirstChild(`Treadmill_${slot}`)
	if not treadmillModel then
		return
	end

	local TreadmillConfig = require(script.Parent.Parent.Parent.Shared.TreadmillConfig)

	-- Actualizar NameBillboard
	local nameBillboard = treadmillModel:FindFirstChild("NameBillboard")
	local nameGui = nameBillboard and nameBillboard:FindFirstChild("TreadmillNameGui")
	if nameGui then
		local levelLabel = nameGui:FindFirstChild("LevelLabel")
		if levelLabel then
			levelLabel.Text = `Nivel ${upgradeLevel} / ${TreadmillConfig.upgradeSystem.maxLevel}`
		end
	end

	-- Actualizar UpgradeBillboard
	local upgradeBillboard = treadmillModel:FindFirstChild("UpgradeBillboard")
	local upgradeGui = upgradeBillboard and upgradeBillboard:FindFirstChild("UpgradeGui")
	if upgradeGui then
		local frame = upgradeGui:FindFirstChild("UpgradeFrame")
		if frame then
			local levelLbl = frame:FindFirstChild("CurrentLevel")
			local speedLbl = frame:FindFirstChild("SpeedBonus")
			local costLbl = frame:FindFirstChild("CostLabel")
			if levelLbl then
				levelLbl.Text = `Nivel: ${upgradeLevel}`
			end
			if speedLbl then
				speedLbl.Text = `+Vel: ${math.floor(upgradeLevel * TreadmillConfig.upgradeSystem.speedPerLevel)}`
			end
			if costLbl then
				if upgradeLevel < TreadmillConfig.upgradeSystem.maxLevel then
					local nextCost = math.floor(
						TreadmillConfig.upgradeSystem.baseCost
							* (TreadmillConfig.upgradeSystem.costMultiplier ^ upgradeLevel)
					)
					costLbl.Text = `Siguiente: $${nextCost} → Nivel ${upgradeLevel + 1}`
					costLbl.TextColor3 = Color3.fromRGB(255, 255, 100)
				else
					costLbl.Text = "¡MÁXIMO NIVEL!"
					costLbl.TextColor3 = Color3.fromRGB(100, 255, 150)
				end
			end
			-- Actualizar ProximityPrompt ObjectText
			local upgradeBillboard = treadmillModel:FindFirstChild("UpgradeBillboard")
			local prompt = upgradeBillboard and upgradeBillboard:FindFirstChild("UpgradePrompt")
			if prompt then
				prompt.ObjectText = `Nivel ${upgradeLevel + 1}`
			end
		end
	end

	treadmillModel:SetAttribute("UpgradeLevel", upgradeLevel)

	-- Actualizar visuales del negocio
	local businessModel = worldFolder:FindFirstChild(`Business_${slot}`)
	if businessModel then
		applyBusinessVisuals(businessModel, profile.shop.level)
		updateBusinessProducts(businessModel, profile)
	end
end

-- ========== ACTUALIZAR PRODUCTOS VISUALES (definido antes de RefreshPlayerSlotVisuals) ==========
updateBusinessProducts = function(businessModel: Model, profile: Types.PlayerProfile)
	-- Limpiar productos visuales antiguos
	for _, child in ipairs(businessModel:GetChildren()) do
		if child.Name:find("Product_") then
			child:Destroy()
		end
	end

	-- Obtener productos que el jugador tiene en su tienda
	local ownedProducts = {}
	for pid, owned in pairs(profile.shop.ownedProducts) do
		if owned then
			table.insert(ownedProducts, pid)
		end
	end

	local baseX = businessModel:GetAttribute("BaseX") or 0
	local baseZ = businessModel:GetAttribute("BaseZ") or 0
	local isNewPlayer = businessModel:GetAttribute("IsNewPlayer") or false

	-- Función local para crear visual de producto
	local function createProductVisual(productId: string, position: Vector3, parent: Instance)
		local product = ProductsConfig.allProducts[productId]
		if not product then
			return
		end

		local item = Instance.new("Part")
		item.Name = `Product_${productId}`
		item.Size = Vector3.new(1.2, 1.5, 1)
		item.Position = position
		item.Anchored = true
		item.Material = Enum.Material.Plastic
		item.Parent = parent

		-- Color según tipo de producto
		if productId == "cocacola" then
			item.Color = Color3.fromRGB(220, 20, 60) -- Rojo Coca-Cola
			-- Etiqueta
			local label = Instance.new("SurfaceGui")
			label.Face = Enum.NormalId.Front
			label.Adornee = item
			label.Parent = item
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Text = "Coca-Cola"
			text.TextColor3 = Color3.fromRGB(255, 255, 255)
			text.TextScaled = true
			text.Font = Enum.Font.GothamBold
			text.Parent = label
		elseif productId:find("manzana") then
			item.Color = Color3.fromRGB(180, 40, 40)
		elseif productId:find("cartera") then
			item.Color = Color3.fromRGB(100, 60, 30)
		elseif productId:find("reloj") then
			item.Color = Color3.fromRGB(180, 160, 80)
		elseif productId:find("zapatilla") then
			item.Color = Color3.fromRGB(60, 60, 60)
		else
			item.Color = Color3.fromRGB(150, 150, 150)
		end

		-- Rotación lenta para mostrar
		task.spawn(function()
			while item.Parent do
				item.CFrame = item.CFrame * CFrame.Angles(0, math.rad(1), 0)
				task.wait(0.05)
			end
		end)
	end

	-- Colocar productos en las estanterías
	local shelfPositions = {
		-- Estantería izquierda
		Vector3.new(baseX - 7, 2.5, baseZ + 2),
		Vector3.new(baseX - 7, 3.6, baseZ + 2),
		Vector3.new(baseX - 7, 4.7, baseZ + 2),
		Vector3.new(baseX - 7, 5.8, baseZ + 2),
		-- Estantería derecha
		Vector3.new(baseX + 7, 2.5, baseZ + 2),
		Vector3.new(baseX + 7, 3.6, baseZ + 2),
		Vector3.new(baseX + 7, 4.7, baseZ + 2),
		Vector3.new(baseX + 7, 5.8, baseZ + 2),
	}

	for i, productId in ipairs(ownedProducts) do
		if i <= #shelfPositions then
			createProductVisual(productId, shelfPositions[i], businessModel)
		end
	end
end

-- ========== VISUALES SEGÚN NIVEL DE UPGRADE (definido antes de buildTreadmillForSlot) ==========
applyUpgradeVisuals = function(treadmillModel: Model, upgradeLevel: number, config: Types.TreadmillConfig)
	-- Partículas según nivel
	local particlesFolder = treadmillModel:FindFirstChild("UpgradeParticles")
	if not particlesFolder then
		particlesFolder = Instance.new("Folder")
		particlesFolder.Name = "UpgradeParticles"
		particlesFolder.Parent = treadmillModel
	else
		particlesFolder:ClearAllChildren()
	end

	if upgradeLevel >= 5 then
		-- Partículas de velocidad en los laterales
		for _, sideName in ipairs({ "LeftSide", "RightSide" }) do
			local side = treadmillModel:FindFirstChild(sideName)
			if side then
				local emitter = Instance.new("ParticleEmitter")
				emitter.Name = "SpeedLines"
				emitter.Color = ColorSequence.new(config.uiColor)
				emitter.Size = NumberSequence.new(0.3, 0)
				emitter.Lifetime = NumberRange.new(0.5, 1)
				emitter.Rate = upgradeLevel * 2
				emitter.Speed = NumberRange.new(5, 10)
				emitter.SpreadAngle = Vector2.new(10, 10)
				emitter.Drag = 2
				emitter.Parent = side
			end
		end
	end

	if upgradeLevel >= 10 then
		-- Brillo en la cinta
		local belt = treadmillModel:FindFirstChild("Belt")
		if belt then
			local glow = Instance.new("PointLight")
			glow.Name = "BeltGlow"
			glow.Color = config.uiColor
			glow.Brightness = 1
			glow.Range = 15
			glow.Parent = belt
		end

		-- Partículas de energía en motor
		local motorBox = treadmillModel:FindFirstChild("MotorBox")
		if motorBox then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = "EnergyCore"
			emitter.Color = ColorSequence.new(config.uiColor)
			emitter.Size = NumberSequence.new(0.5, 0)
			emitter.Lifetime = NumberRange.new(1, 2)
			emitter.Rate = 20
			emitter.Speed = NumberRange.new(2, 5)
			emitter.SpreadAngle = Vector2.new(180, 180)
			emitter.Drag = 1
			emitter.Parent = motorBox
		end
	end

	if upgradeLevel >= 15 then
		-- Estela al correr - partículas en rodillos
		for _, rollerName in ipairs({ "FrontRoller", "RearRoller" }) do
			local roller = treadmillModel:FindFirstChild(rollerName)
			if roller then
				local emitter = Instance.new("ParticleEmitter")
				emitter.Name = "TrailEffect"
				emitter.Color = ColorSequence.new(config.uiColor)
				emitter.Size = NumberSequence.new(0.2, 0)
				emitter.Lifetime = NumberRange.new(0.3, 0.6)
				emitter.Rate = 50
				emitter.Speed = NumberRange.new(8, 15)
				emitter.SpreadAngle = Vector2.new(5, 5)
				emitter.Drag = 3
				emitter.Parent = roller
			end
		end
	end

	if upgradeLevel >= 20 then
		-- MAX LEVEL: Efecto Omega - aura completa
		local aura = Instance.new("PointLight")
		aura.Name = "OmegaAura"
		aura.Color = config.uiColor
		aura.Brightness = 3
		aura.Range = 30
		aura.Parent = treadmillModel.PrimaryPart or treadmillModel:FindFirstChild("Base")

		-- Partículas ambientales alrededor de toda la cinta
		local base = treadmillModel:FindFirstChild("Base")
		if base then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = "OmegaParticles"
			emitter.Color = ColorSequence.new(config.uiColor)
			emitter.Size = NumberSequence.new(0.8, 0)
			emitter.Lifetime = NumberRange.new(2, 4)
			emitter.Rate = 30
			emitter.Speed = NumberRange.new(1, 3)
			emitter.SpreadAngle = Vector2.new(360, 360)
			emitter.Drag = 0.5
			emitter.Parent = base
		end

		-- Cambiar material de la cinta a Neon en max level
		local belt = treadmillModel:FindFirstChild("Belt")
		if belt then
			belt.Material = Enum.Material.Neon
			belt.Color = config.uiColor
		end
	end

	-- Actualizar LED de estado
	local statusLED = treadmillModel:FindFirstChild("StatusLED")
	if statusLED then
		if upgradeLevel == 0 then
			statusLED.Color = Color3.fromRGB(100, 100, 100) -- Gris
		elseif upgradeLevel < 5 then
			statusLED.Color = Color3.fromRGB(0, 255, 100) -- Verde
		elseif upgradeLevel < 10 then
			statusLED.Color = Color3.fromRGB(100, 200, 255) -- Azul
		elseif upgradeLevel < 15 then
			statusLED.Color = Color3.fromRGB(255, 200, 100) -- Naranja
		elseif upgradeLevel < 20 then
			statusLED.Color = Color3.fromRGB(255, 100, 255) -- Magenta
		else
			statusLED.Color = Color3.fromRGB(255, 255, 255) -- Blanco (Omega)
			-- Parpadeo
			task.spawn(function()
				while statusLED.Parent do
					statusLED.Brightness = 2
					task.wait(0.5)
					statusLED.Brightness = 5
					task.wait(0.5)
				end
			end)
		end
	end
end

-- ========== TREADMILL SPAWN v3 ==========
-- Crear modelo de caminadora para un jugador en su slot
local function buildTreadmillForSlot(slot: number, treadmillId: string, upgradeLevel: number): Model
	local pos = SLOT_POSITIONS[slot]
	if not pos then
		return nil
	end

	local worldFolder = Workspace:FindFirstChild("SectorWorld")
	if not worldFolder then
		return nil
	end

	-- Config de la cinta
	local config = nil
	for _, t in ipairs(ProductsConfig.sectors[1].products) do -- placeholder, buscar en TreadmillConfig
		-- We'll get config from TreadmillConfig via require
	end
	local TreadmillConfig = require(script.Parent.Parent.Parent.Shared.TreadmillConfig)
	for _, t in ipairs(TreadmillConfig.treadmills) do
		if t.id == treadmillId then
			config = t
			break
		end
	end
	if not config then
		config = TreadmillConfig.treadmills[1]
	end

	-- Modelo principal
	local treadmillModel = Instance.new("Model")
	treadmillModel.Name = `Treadmill_${slot}`
	treadmillModel.Parent = worldFolder

	-- ========== BASE Y ESTRUCTURA ==========
	local base = Instance.new("Part")
	base.Name = "Base"
	base.Size = Vector3.new(9, 1.2, 22)
	base.Position = Vector3.new(pos.x, 0.6, pos.z)
	base.Anchored = true
	base.Color = Color3.fromRGB(35, 35, 40)
	base.Material = Enum.Material.Metal
	base.Parent = treadmillModel

	-- Motor delantero (caja debajo de la consola)
	local motorBox = Instance.new("Part")
	motorBox.Name = "MotorBox"
	motorBox.Size = Vector3.new(5, 2, 4)
	motorBox.Position = Vector3.new(pos.x, 1.5, pos.z - 13)
	motorBox.Anchored = true
	motorBox.Color = Color3.fromRGB(50, 50, 55)
	motorBox.Material = Enum.Material.Metal
	motorBox.Parent = treadmillModel

	-- Ventilación del motor
	for _, ventPos in ipairs({ -1.5, 0, 1.5 }) do
		local vent = Instance.new("Part")
		vent.Name = "MotorVent"
		vent.Size = Vector3.new(0.3, 0.3, 3)
		vent.Position = Vector3.new(pos.x + ventPos, 1.5, pos.z - 13.5)
		vent.Anchored = true
		vent.Color = Color3.fromRGB(80, 80, 85)
		vent.Material = Enum.Material.Metal
		vent.Parent = treadmillModel
	end

	-- ========== CINTA DE CORRER (BELT) - ESTILO REALISTA ==========
	-- Rodillo trasero
	local rearRoller = Instance.new("Part")
	rearRoller.Name = "RearRoller"
	rearRoller.Size = Vector3.new(7, 1, 1)
	rearRoller.Position = Vector3.new(pos.x, 1.25, pos.z + 10.5)
	rearRoller.Anchored = true
	rearRoller.Color = Color3.fromRGB(60, 60, 65)
	rearRoller.Material = Enum.Material.Metal
	rearRoller.Shape = Enum.PartType.Cylinder
	rearRoller.Orientation = Vector3.new(0, 0, 90)
	rearRoller.Parent = treadmillModel

	-- Rodillo delantero (con motor)
	local frontRoller = Instance.new("Part")
	frontRoller.Name = "FrontRoller"
	frontRoller.Size = Vector3.new(7, 1.2, 1.2)
	frontRoller.Position = Vector3.new(pos.x, 1.25, pos.z - 10.5)
	frontRoller.Anchored = true
	frontRoller.Color = Color3.fromRGB(60, 60, 65)
	frontRoller.Material = Enum.Material.Metal
	frontRoller.Shape = Enum.PartType.Cylinder
	frontRoller.Orientation = Vector3.new(0, 0, 90)
	frontRoller.Parent = treadmillModel

	-- Polea del motor en rodillo delantero
	local motorPulley = Instance.new("Part")
	motorPulley.Name = "MotorPulley"
	motorPulley.Size = Vector3.new(7, 0.4, 0.4)
	motorPulley.Position = Vector3.new(pos.x, 1.25, pos.z - 11.5)
	motorPulley.Anchored = true
	motorPulley.Color = Color3.fromRGB(40, 40, 45)
	motorPulley.Material = Enum.Material.Metal
	motorPulley.Shape = Enum.PartType.Cylinder
	motorPulley.Orientation = Vector3.new(0, 0, 90)
	motorPulley.Parent = treadmillModel

	-- Cinta (belt) - parte visible que "se mueve"
	local belt = Instance.new("Part")
	belt.Name = "Belt"
	belt.Size = Vector3.new(6, 0.3, 20.5)
	belt.Position = Vector3.new(pos.x, 1.4, pos.z)
	belt.Anchored = true
	belt.Color = config.beltColor
	belt.Material = Enum.Material.SmoothPlastic
	belt.Parent = treadmillModel

	-- Textura de la cinta (líneas de agarre)
	for i = 1, 8 do
		local treadLine = Instance.new("Part")
		treadLine.Name = `TreadLine_${i}`
		treadLine.Size = Vector3.new(5.5, 0.05, 0.15)
		treadLine.Position = Vector3.new(pos.x, 1.56, pos.z + 9 - i * 2.8)
		treadLine.Anchored = true
		treadLine.Color = Color3.fromRGB(
			math.max(0, config.beltColor.R * 255 - 40),
			math.max(0, config.beltColor.G * 255 - 40),
			math.max(0, config.beltColor.B * 255 - 40)
		)
		treadLine.Material = Enum.Material.Rubber
		treadLine.Parent = treadmillModel
	end

	-- ========== LATERALES CON MANUBRIOS ==========
	for _, sideOffset in ipairs({ -3.8, 3.8 }) do
		-- Lateral principal
		local side = Instance.new("Part")
		side.Name = sideOffset < 0 and "LeftSide" or "RightSide"
		side.Size = Vector3.new(1.2, 3.5, 18)
		side.Position = Vector3.new(pos.x + sideOffset, 2.75, pos.z)
		side.Anchored = true
		side.Color = Color3.fromRGB(55, 55, 60)
		side.Material = Enum.Material.Metal
		side.Parent = treadmillModel

		-- Manubrio lateral (agarre)
		local handle = Instance.new("Part")
		handle.Name = `Handle_${sideOffset < 0 and "L" or "R"}`
		handle.Size = Vector3.new(0.3, 0.3, 12)
		handle.Position = Vector3.new(pos.x + sideOffset * 1.1, 4.2, pos.z)
		handle.Anchored = true
		handle.Color = Color3.fromRGB(70, 70, 75)
		handle.Material = Enum.Material.Metal
		handle.Shape = Enum.PartType.Cylinder
		handle.Orientation = Vector3.new(0, 0, 90)
		handle.Parent = treadmillModel

		-- Soporte del manubrio
		local handleSupport = Instance.new("Part")
		handleSupport.Name = `HandleSupport_${sideOffset < 0 and "L" or "R"}`
		handleSupport.Size = Vector3.new(0.2, 1.5, 0.2)
		handleSupport.Position = Vector3.new(pos.x + sideOffset * 1.1, 3.5, pos.z - 5.5)
		handleSupport.Anchored = true
		handleSupport.Color = Color3.fromRGB(65, 65, 70)
		handleSupport.Material = Enum.Material.Metal
		handleSupport.Parent = treadmillModel

		local handleSupport2 = handleSupport:Clone()
		handleSupport2.Position = Vector3.new(pos.x + sideOffset * 1.1, 3.5, pos.z + 5.5)
		handleSupport2.Parent = treadmillModel
	end

	-- Manubrio frontal (consola)
	local frontHandle = Instance.new("Part")
	frontHandle.Name = "FrontHandle"
	frontHandle.Size = Vector3.new(6, 0.3, 0.3)
	frontHandle.Position = Vector3.new(pos.x, 4.5, pos.z - 11.5)
	frontHandle.Anchored = true
	frontHandle.Color = Color3.fromRGB(70, 70, 75)
	frontHandle.Material = Enum.Material.Metal
	frontHandle.Shape = Enum.PartType.Cylinder
	frontHandle.Orientation = Vector3.new(0, 0, 90)
	frontHandle.Parent = treadmillModel

	-- ========== CONSOLA FRONTAL MEJORADA ==========
	local console = Instance.new("Part")
	console.Name = "Console"
	console.Size = Vector3.new(5, 4.5, 2.5)
	console.Position = Vector3.new(pos.x, 3.8, pos.z - 12.5)
	console.Anchored = true
	console.Color = Color3.fromRGB(25, 25, 30)
	console.Material = Enum.Material.Metal
	console.Parent = treadmillModel

	-- Pantalla principal grande
	local screen = Instance.new("Part")
	screen.Name = "Screen"
	screen.Size = Vector3.new(4.5, 3, 0.3)
	screen.Position = Vector3.new(pos.x, 4.2, pos.z - 13.55)
	screen.Anchored = true
	screen.Color = Color3.fromRGB(0, 30, 10)
	screen.Material = Enum.Material.Neon
	screen.Parent = treadmillModel

	-- Marco de la pantalla
	local screenFrame = Instance.new("Part")
	screenFrame.Name = "ScreenFrame"
	screenFrame.Size = Vector3.new(4.7, 3.2, 0.4)
	screenFrame.Position = Vector3.new(pos.x, 4.2, pos.z - 13.5)
	screenFrame.Anchored = true
	screenFrame.Color = Color3.fromRGB(20, 20, 25)
	screenFrame.Material = Enum.Material.Metal
	screenFrame.Parent = treadmillModel

	-- Botones de la consola
	for i, btnY in ipairs({ 2.5, 3.0, 3.5 }) do
		for j, btnX in ipairs({ -1.5, 0, 1.5 }) do
			local btn = Instance.new("Part")
			btn.Name = `ConsoleBtn_${i}_${j}`
			btn.Size = Vector3.new(0.8, 0.35, 0.8)
			btn.Position = Vector3.new(pos.x + btnX, btnY, pos.z - 13.3)
			btn.Anchored = true
			btn.Color = Color3.fromRGB(60, 60, 65)
			btn.Material = Enum.Material.Plastic
			btn.Parent = treadmillModel
		end
	end

	-- LED indicador de estado
	local statusLED = Instance.new("Part")
	statusLED.Name = "StatusLED"
	statusLED.Size = Vector3.new(0.4, 0.4, 0.4)
	statusLED.Position = Vector3.new(pos.x + 2, 5.2, pos.z - 13.3)
	statusLED.Anchored = true
	statusLED.Color = Color3.fromRGB(0, 255, 100)
	statusLED.Material = Enum.Material.Neon
	statusLED.Shape = Enum.PartType.Ball
	statusLED.Parent = treadmillModel

	-- Billboard con nombre de la cinta + nivel upgrade
	local nameBillboard = Instance.new("Part")
	nameBillboard.Name = "NameBillboard"
	nameBillboard.Size = Vector3.new(1, 1, 1)
	nameBillboard.Position = Vector3.new(pos.x, 8, pos.z)
	nameBillboard.Anchored = true
	nameBillboard.Transparency = 1
	nameBillboard.CanCollide = false
	nameBillboard.Parent = treadmillModel

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "TreadmillNameGui"
	billboardGui.Size = UDim2.fromScale(8, 2.5)
	billboardGui.MaxDistance = 60
	billboardGui.AlwaysOnTop = true
	billboardGui.StudsOffset = Vector3.new(0, 1, 0)
	billboardGui.LightInfluence = 0
	billboardGui.Adornee = nameBillboard
	billboardGui.Parent = nameBillboard

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.fromScale(1, 0.6)
	nameLabel.Position = UDim2.fromScale(0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = config.name
	nameLabel.TextColor3 = config.uiColor
	nameLabel.TextScaled = true
	nameLabel.TextWrapped = true
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = billboardGui

	local levelLabel = Instance.new("TextLabel")
	levelLabel.Name = "LevelLabel"
	levelLabel.Size = UDim2.fromScale(1, 0.4)
	levelLabel.Position = UDim2.fromScale(0, 0.6)
	levelLabel.BackgroundTransparency = 1
	levelLabel.Text = `Nivel ${upgradeLevel} / ${TreadmillConfig.upgradeSystem.maxLevel}`
	levelLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
	levelLabel.TextScaled = true
	levelLabel.TextWrapped = true
	levelLabel.TextXAlignment = Enum.TextXAlignment.Center
	levelLabel.Font = Enum.Font.Gotham
	levelLabel.Parent = billboardGui

	-- ========== BILLBOARD DE UPGRADE (al lado) ==========
	local upgradeBillboardPart = Instance.new("Part")
	upgradeBillboardPart.Name = "UpgradeBillboard"
	upgradeBillboardPart.Size = Vector3.new(1, 1, 1)
	upgradeBillboardPart.Position = Vector3.new(pos.x + (pos.side * 12), 6, pos.z)
	upgradeBillboardPart.Anchored = true
	upgradeBillboardPart.Transparency = 1
	upgradeBillboardPart.CanCollide = false
	upgradeBillboardPart.Parent = treadmillModel

	local upgradeGui = Instance.new("BillboardGui")
	upgradeGui.Name = "UpgradeGui"
	upgradeGui.Size = UDim2.fromScale(7, 4)
	upgradeGui.MaxDistance = 50
	upgradeGui.AlwaysOnTop = true
	upgradeGui.StudsOffset = Vector3.new(0, 1, 0)
	upgradeGui.LightInfluence = 0
	upgradeGui.Adornee = upgradeBillboardPart
	upgradeGui.Parent = upgradeBillboardPart

	-- Fondo
	local upgradeFrame = Instance.new("Frame")
	upgradeFrame.Name = "UpgradeFrame"
	upgradeFrame.Size = UDim2.fromScale(1, 1)
	upgradeFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	upgradeFrame.BackgroundTransparency = 0.1
	upgradeFrame.BorderSizePixel = 0
	upgradeFrame.Parent = upgradeGui

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 12)
	uiCorner.Parent = upgradeFrame

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = config.uiColor
	uiStroke.Thickness = 2
	uiStroke.Parent = upgradeFrame

	-- Título
	local upgradeTitle = Instance.new("TextLabel")
	upgradeTitle.Name = "Title"
	upgradeTitle.Size = UDim2.new(1, -20, 0, 35)
	upgradeTitle.Position = UDim2.fromOffset(10, 5)
	upgradeTitle.BackgroundTransparency = 1
	upgradeTitle.Text = "⬆ MEJORAR CINTA"
	upgradeTitle.TextColor3 = Color3.fromRGB(255, 200, 100)
	upgradeTitle.TextScaled = true
	upgradeTitle.Font = Enum.Font.GothamBold
	upgradeTitle.Parent = upgradeFrame

	-- Nivel actual
	local currentLevelLabel = Instance.new("TextLabel")
	currentLevelLabel.Name = "CurrentLevel"
	currentLevelLabel.Size = UDim2.new(0.5, -15, 0, 30)
	currentLevelLabel.Position = UDim2.fromOffset(10, 45)
	currentLevelLabel.BackgroundTransparency = 1
	currentLevelLabel.Text = `Nivel: ${upgradeLevel}`
	currentLevelLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	currentLevelLabel.TextScaled = true
	currentLevelLabel.Font = Enum.Font.Gotham
	currentLevelLabel.Parent = upgradeFrame

	-- Bonus velocidad
	local speedBonusLabel = Instance.new("TextLabel")
	speedBonusLabel.Name = "SpeedBonus"
	speedBonusLabel.Size = UDim2.new(0.5, -15, 0, 30)
	speedBonusLabel.Position = UDim2.fromOffset(10, 75)
	speedBonusLabel.BackgroundTransparency = 1
	speedBonusLabel.Text = `+Vel: ${math.floor(upgradeLevel * TreadmillConfig.upgradeSystem.speedPerLevel)}`
	speedBonusLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
	speedBonusLabel.TextScaled = true
	speedBonusLabel.Font = Enum.Font.Gotham
	speedBonusLabel.Parent = upgradeFrame

	-- Coste siguiente nivel
	local costLabel = Instance.new("TextLabel")
	costLabel.Name = "CostLabel"
	costLabel.Size = UDim2.new(1, -20, 0, 30)
	costLabel.Position = UDim2.fromOffset(10, 110)
	costLabel.BackgroundTransparency = 1
	if upgradeLevel < TreadmillConfig.upgradeSystem.maxLevel then
		local nextCost = math.floor(
			TreadmillConfig.upgradeSystem.baseCost * (TreadmillConfig.upgradeSystem.costMultiplier ^ upgradeLevel)
		)
		costLabel.Text = `Siguiente: $${nextCost} → Nivel ${upgradeLevel + 1}`
	else
		costLabel.Text = "¡MÁXIMO NIVEL!"
	end
	costLabel.TextColor3 = upgradeLevel < TreadmillConfig.upgradeSystem.maxLevel and Color3.fromRGB(255, 255, 100)
		or Color3.fromRGB(100, 255, 150)
	costLabel.TextScaled = true
	costLabel.Font = Enum.Font.GothamBold
	costLabel.Parent = upgradeFrame

	-- Botón upgrade (click detector en el billboard)
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 20
	clickDetector.Parent = upgradeBillboardPart

	-- ProximityPrompt para upgrade (más visible)
	local upgradePrompt = Instance.new("ProximityPrompt")
	upgradePrompt.Name = "UpgradePrompt"
	upgradePrompt.ActionText = "Mejorar"
	upgradePrompt.ObjectText = `Nivel ${upgradeLevel + 1}`
	upgradePrompt.KeyboardKeyCode = Enum.KeyCode.E
	upgradePrompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	upgradePrompt.HoldDuration = 0.5
	upgradePrompt.MaxActivationDistance = 15
	upgradePrompt.RequiresLineOfSight = false
	upgradePrompt.ClickablePrompt = true
	upgradePrompt.Parent = upgradeBillboardPart

	-- ========== CONECTAR HANDLERS DE UPGRADE ==========
	local function onUpgradeTriggered(player: Player)
		-- Verificar que es el dueño del slot
		local ownerUserId = slotOwners[slot]
		if not ownerUserId or ownerUserId ~= player.UserId then
			return
		end
		-- Llamar directo a DataSystem (estamos en servidor)
		local result = getDataSystem().UpgradeTreadmill(player, treadmillId)
		if result.success then
			SectorSystem.RefreshPlayerSlotVisuals(player)
		end
		-- Notificar cliente del resultado
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local updateEvent = remotes and remotes:FindFirstChild("TreadmillUpdate")
		if updateEvent then
			(updateEvent :: RemoteEvent):FireClient(player, {
				upgradeSuccess = result.success,
				newLevel = result.newLevel,
				speedBonus = result.speedBonus,
				error = result.error,
			})
		end
	end

	clickDetector.MouseClick:Connect(onUpgradeTriggered)
	upgradePrompt.Triggered:Connect(onUpgradeTriggered)

	-- Guardar referencias para actualizar luego
	treadmillModel:SetAttribute("TreadmillId", treadmillId)
	treadmillModel:SetAttribute("Slot", slot)
	treadmillModel:SetAttribute("UpgradeLevel", upgradeLevel)
	upgradePrompt:SetAttribute("TreadmillId", treadmillId)
	upgradePrompt:SetAttribute("Slot", slot)

	-- Aplicar visuales según nivel de upgrade
	applyUpgradeVisuals(treadmillModel, upgradeLevel, config)

	return treadmillModel
end


-- Obtener o crear treadmill para un slot
function SectorSystem.GetOrCreateTreadmill(slot: number, treadmillId: string, upgradeLevel: number): Model?
	local pos = SLOT_POSITIONS[slot]
	if not pos then
		return nil
	end

	local worldFolder = Workspace:FindFirstChild("SectorWorld")
	if not worldFolder then
		return nil
	end

	-- Buscar existente
	local existing = worldFolder:FindFirstChild(`Treadmill_${slot}`)
	if existing then
		-- Actualizar nivel si cambió
		local currentLevel = existing:GetAttribute("UpgradeLevel") or 0
		if currentLevel ~= upgradeLevel then
			existing:SetAttribute("UpgradeLevel", upgradeLevel)
			-- Actualizar billboards
			local nameBillboard = existing:FindFirstChild("NameBillboard")
			local nameGui = nameBillboard and nameBillboard:FindFirstChild("TreadmillNameGui")
			if nameGui then
				local levelLabel = nameGui:FindFirstChild("LevelLabel")
				if levelLabel then
					levelLabel.Text = `Nivel ${upgradeLevel} / ${TreadmillConfig.upgradeSystem.maxLevel}`
				end
			end
			local upgradeBillboard = existing:FindFirstChild("UpgradeBillboard")
			local upgradeGui = upgradeBillboard and upgradeBillboard:FindFirstChild("UpgradeGui")
			if upgradeGui then
				local frame = upgradeGui:FindFirstChild("UpgradeFrame")
				if frame then
					local levelLbl = frame:FindFirstChild("CurrentLevel")
					local speedLbl = frame:FindFirstChild("SpeedBonus")
					local costLbl = frame:FindFirstChild("CostLabel")
					if levelLbl then
						levelLbl.Text = `Nivel: ${upgradeLevel}`
					end
					if speedLbl then
						speedLbl.Text =
							`+Vel: ${math.floor(upgradeLevel * TreadmillConfig.upgradeSystem.speedPerLevel)}`
					end
					if costLbl then
						if upgradeLevel < TreadmillConfig.upgradeSystem.maxLevel then
							local nextCost = math.floor(
								TreadmillConfig.upgradeSystem.baseCost
									* (TreadmillConfig.upgradeSystem.costMultiplier ^ upgradeLevel)
							)
							costLbl.Text = `Siguiente: $${nextCost} → Nivel ${upgradeLevel + 1}`
							costLbl.TextColor3 = Color3.fromRGB(255, 255, 100)
						else
							costLbl.Text = "¡MÁXIMO NIVEL!"
							costLbl.TextColor3 = Color3.fromRGB(100, 255, 150)
						end
					end
				end
			end
		end
		return existing
	end

	-- Crear nuevo
	return buildTreadmillForSlot(slot, treadmillId, upgradeLevel)
end

-- Obtener datos de un slot (para TreadmillSystem)
function SectorSystem.GetSlotData(slot: number)
	local userId = slotOwners[slot]
	if not userId then
		return nil
	end

	local player = Players:GetPlayerByUserId(userId)
	if not player then
		return nil
	end

	local pos = SLOT_POSITIONS[slot]
	if not pos then
		return nil
	end

	-- Obtener config de cinta del jugador
	local DataSystem = require(script.DataSystem)
	local profile = getDataSystem().GetProfile(player)
	local equippedId = profile and profile.treadmills.equipped or "treadmill_basic"
	local upgradeLevel = 0
	if profile and profile.treadmills.upgradeLevels then
		upgradeLevel = profile.treadmills.upgradeLevels[equippedId] or 0
	end

	-- Obtener o crear modelo
	local treadmillModel = SectorSystem.GetOrCreateTreadmill(slot, equippedId, upgradeLevel)

	return {
		treadmillModel = treadmillModel,
		position = Vector3.new(pos.x, 0, pos.z),
		side = pos.side,
		equippedId = equippedId,
		upgradeLevel = upgradeLevel,
	}
end

-- Limpiar treadmill al liberar slot
local function cleanupTreadmill(slot: number)
	local worldFolder = Workspace:FindFirstChild("SectorWorld")
	if not worldFolder then
		return
	end
	local treadmill = worldFolder:FindFirstChild(`Treadmill_${slot}`)
	if treadmill then
		treadmill:Destroy()
	end
end

-- Override releaseSlot para limpiar treadmill
local originalReleaseSlot = releaseSlot
releaseSlot = function(player: Player)
	local slot = playerSlots[player.UserId]
	originalReleaseSlot(player)
	if slot then
		cleanupTreadmill(slot)
	end
end

-- Refrescar productos visuales del negocio (cuando añade producto a tienda)
function SectorSystem.RefreshBusinessProducts(player: Player)
	local slot = getPlayerSlot(player)
	if not slot then
		return
	end

	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return
	end

	local worldFolder = Workspace:FindFirstChild("SectorWorld")
	if not worldFolder then
		return
	end

	local businessModel = worldFolder:FindFirstChild(`Business_${slot}`)
	if businessModel then
		updateBusinessProducts(businessModel, profile)
	end
end

-- ========== FUNCIONES PÚBLICAS PARA REMOTES ==========

-- AttemptRob: llamado desde el cliente para intentar robar un producto
function SectorSystem.AttemptRob(player: Player, sectorId: number, productId: string)
	-- Validación de entrada
	local ok, err = Validation.RequireValidSectorId(sectorId)
	if not ok then
		warn(`[AttemptRob] Validación sectorId fallida para ${player.Name}: ${err}`)
		return { success = false, error = err }
	end

	ok, err = Validation.RequireValidProductId(productId)
	if not ok then
		warn(`[AttemptRob] Validación productId fallida para ${player.Name}: ${err}`)
		return { success = false, error = err }
	end

	local profile = getDataSystem().GetProfile(player)
	if not profile then
		return { success = false, error = "Perfil no encontrado" }
	end

	local sector = ProductsConfig.sectors[sectorId]
	if not sector then
		return { success = false, error = "Sector inválido" }
	end

	-- Verificar velocidad requerida
	if profile.currentSpeed < sector.requiredSpeed then
		return {
			success = false,
			error = `Necesitas ${sector.requiredSpeed} de velocidad. Tienes ${profile.currentSpeed}.`
		}
	end

	-- Buscar el productPart en el sector
	local sectorModel = sectorModels[sectorId]
	if not sectorModel then
		return { success = false, error = "Sector no cargado" }
	end

	local productPart = nil
	for _, obj in ipairs(sectorModel:GetDescendants()) do
		if obj:GetAttribute("ProductId") == productId and obj:GetAttribute("SectorId") == sectorId then
			productPart = obj
			break
		end
	end

	if not productPart then
		return { success = false, error = "Producto no encontrado en el kiosco" }
	end

	-- Llamar a la función interna de robo (incluye cooldown de gameplay por kiosco: 3s)
	attemptRob(player, sectorId, productId, productPart)
	return { success = true }
end

-- EnterSector: llamado cuando el jugador entra a un sector
function SectorSystem.EnterSector(player: Player, sectorId: number)
	-- Validación de entrada
	local ok, err = Validation.RequireValidSectorId(sectorId)
	if not ok then
		warn(`[EnterSector] Validación sectorId fallida para ${player.Name}: ${err}`)
		return
	end

	local profile = getDataSystem().GetProfile(player)
	if profile and sectorId > profile.currentSector then
		getDataSystem().UnlockSector(player, sectorId)
	end
end

return SectorSystem
