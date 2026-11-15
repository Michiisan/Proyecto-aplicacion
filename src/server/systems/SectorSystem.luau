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
local GameConfig = require(script.Parent.Parent.config.GameConfig)
local DataSystem = require(script.DataSystem)

local SectorSystem = {}

-- ========== ESTADO ==========
local playerSlots: { [number]: number } = {} -- userId -> slot (1-6)
local slotOwners: { [number]: number } = {}  -- slot -> userId
local sectorModels: { [number]: Model } = {}
local policeUnits: { [number]: { patrol: Model?, chasers: { Model } } } = {}
local activeChases: { [number]: { player: Player, sector: number, chasers: { Model } } } = {}
local lootVisuals: { [Player]: Part } = {}

-- ========== CONSTANTES MAPA ==========
local SLOT_POSITIONS = {
	-- Lado izquierdo (slots 1-3)
	[1] = { x = -95, z = 30, side = -1 },
	[2] = { x = -150, z = 30, side = -1 },
	[3] = { x = -40, z = 30, side = -1 },
	-- Lado derecho (slots 4-6)
	[4] = { x = 95, z = 30, side = 1 },
	[5] = { x = 150, z = 30, side = 1 },
	[6] = { x = 40, z = 30, side = 1 },
}

local SECTOR_START_Z = -102
local SECTOR_Z_OFFSETS = { 0, -150, -350, -600 } -- Inicio de cada sector

-- ========== HELPERS ==========
local function getPlayerSlot(player: Player): number?
	return playerSlots[player.UserId]
end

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
	end
end

-- ========== CONSTRUCCIÓN DEL MUNDO ==========
local function buildWorld()
	print("[SectorSystem] Construyendo mundo...")

	-- Limpiar anterior
	for _, model in pairs(sectorModels) do
		if model.Parent then model:Destroy() end
	end
	sectorModels = {}

	-- Carpeta contenedora
	local worldFolder = Workspace:FindFirstChild("SectorWorld")
	if not worldFolder then
		worldFolder = Instance.new("Folder")
		worldFolder.Name = "SectorWorld"
		worldFolder.Parent = Workspace
	end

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
		if obj:IsA("SpawnLocation") then obj:Destroy() end
	end

	-- ========== ZONA SEGURA (LOBBY) ==========
	local safeZone = Instance.new("Part")
	safeZone.Name = "ZonaSegura"
	safeZone.Size = Vector3.new(220, 30, 140)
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
		if not humanoid then return end

		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		local profile = DataSystem.GetProfile(player)
		if not profile or not profile.inventory or not next(profile.inventory) then return end

		-- Vender todo el inventario
		local totalEarned = 0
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
				local value = math.floor(product.baseValue * rarityMult * sectorMult * amount * profile.evolutions.moneyMultiplier * profile.evolutions.luckMultiplier)
				totalEarned += value
			end
		end

		if totalEarned > 0 then
			DataSystem.AddMoney(player, totalEarned, "SectorDelivery")
			profile.inventory = {}
			profile.stats.totalSold += 1
			DataSystem.SetValue(player, "inventory", {})
			DataSystem.IncrementValue(player, "stats.totalSold", 1)

			-- Notificar cliente
			local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
			if notify then
				(notify :: RemoteEvent):FireClient(player, `¡Entregaste botín por $${Utils.formatNumber(totalEarned)}!`, "Success")
			end

			-- Quitar visual de botín
			local visual = lootVisuals[player]
			if visual and visual.Parent then visual:Destroy() end
			lootVisuals[player] = nil
		end
	end)

	-- Suelo lobby
	local lobbyFloor = Instance.new("Part")
	lobbyFloor.Name = "PastoLobby"
	lobbyFloor.Size = Vector3.new(220, 2, 140)
	lobbyFloor.Position = Vector3.new(0, 1, 0)
	lobbyFloor.Anchored = true
	lobbyFloor.Material = Enum.Material.Grass
	lobbyFloor.Color = Color3.fromRGB(102, 185, 76)
	lobbyFloor.Parent = worldFolder

	-- Billboard lobby
	local lobbySign = Instance.new("Part")
	lobbySign.Name = "LobbySign"
	lobbySign.Size = Vector3.new(1, 1, 1)
	lobbySign.Position = Vector3.new(0, 20, 60)
	lobbySign.Anchored = true
	lobbySign.Transparency = 1
	lobbySign.CanCollide = false
	lobbySign.Parent = worldFolder

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(300, 60)
	billboard.AlwaysOnTop = true
	billboard.Adornee = lobbySign
	billboard.Parent = lobbySign

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(47, 54, 53)
	label.BackgroundTransparency = 0.1
	label.Text = "ZONA SEGURA - ENTREGA TU BOTIN AQUI"
	label.TextColor3 = Color3.fromRGB(244, 205, 104)
	label.TextScaled = true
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
	sectorBillboard.Size = UDim2.fromOffset(300, 60)
	sectorBillboard.AlwaysOnTop = true
	sectorBillboard.Adornee = sectorSign
	sectorBillboard.Parent = sectorSign

	local sectorLabel = Instance.new("TextLabel")
	sectorLabel.Size = UDim2.fromScale(1, 1)
	sectorLabel.BackgroundColor3 = Color3.fromRGB(47, 54, 53)
	sectorLabel.BackgroundTransparency = 0.1
	sectorLabel.Text = sector.name
	sectorLabel.TextColor3 = sector.themeColor
	sectorLabel.TextScaled = true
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
	backWall.Name = "BackWall"
	backWall.Size = Vector3.new(20, 10, 1)
	backWall.Position = Vector3.new(kioskX, 5.5, kioskZ + 8.5)
	backWall.Anchored = true
	backWall.Color = Color3.fromRGB(111, 78, 51)
	backWall.Material = Enum.Material.WoodPlanks
	backWall.Parent = sectorModel

	-- Paredes laterales
	for _, offset in ipairs({ -9, 9 }) do
		local sideWall = Instance.new("Part")
		sideWall.Name = "SideWall"
		sideWall.Size = Vector3.new(1, 9, 16)
		sideWall.Position = Vector3.new(kioskX + offset, 5, kioskZ)
		sideWall.Anchored = true
		sideWall.Color = Color3.fromRGB(129, 91, 57)
		sideWall.Material = Enum.Material.WoodPlanks
		sideWall.Parent = sectorModel
	end

	-- Techo
	local roof = Instance.new("Part")
	roof.Name = "Roof"
	roof.Size = Vector3.new(24, 1.5, 20)
	roof.Position = Vector3.new(kioskX, 11, kioskZ)
	roof.Anchored = true
	roof.Color = sector.themeColor
	roof.Material = Enum.Material.SmoothPlastic
	roof.Parent = sectorModel

	-- Mostrador (lado del jugador)
	local counterX = kioskX - sector.side * 8
	local counter = Instance.new("Part")
	counter.Name = "Counter"
	counter.Size = Vector3.new(2, 3, 14)
	counter.Position = Vector3.new(counterX, 2.5, kioskZ)
	counter.Anchored = true
	counter.Color = Color3.fromRGB(80, 55, 41)
	counter.Material = Enum.Material.WoodPlanks
	counter.Parent = sectorModel

	-- Producto visual (aleatorio de los del sector)
	local product = sector.products[math.random(1, #sector.products)]
	local productX = kioskX - sector.side * 10
	local productPart = Instance.new("Part")
	productPart.Name = "Product_" .. product.id
	productPart.Size = Vector3.new(3, 3, 3)
	productPart.Position = Vector3.new(productX, 5, kioskZ - 2)
	productPart.Anchored = true
	productPart.Color = sector.themeColor
	productPart.Material = Enum.Material.Neon
	productPart.CanCollide = false
	productPart:SetAttribute("ProductId", product.id)
	productPart:SetAttribute("SectorId", sector.id)
	productPart.Parent = sectorModel

	-- ProximityPrompt para robar
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Robar"
	prompt.ObjectText = product.displayName
	prompt.HoldDuration = 1.5
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = productPart

	prompt.Triggered:Connect(function(player)
		attemptRob(player, sector.id, product.id, productPart)
	end)

	-- Billboard requisitos
	local reqSign = Instance.new("Part")
	reqSign.Name = "ReqSign"
	reqSign.Size = Vector3.new(1, 1, 1)
	reqSign.Position = Vector3.new(kioskX, 15, kioskZ)
	reqSign.Anchored = true
	reqSign.Transparency = 1
	reqSign.CanCollide = false
	reqSign.Parent = sectorModel

	local reqBillboard = Instance.new("BillboardGui")
	reqBillboard.Size = UDim2.fromOffset(280, 50)
	reqBillboard.AlwaysOnTop = true
	reqBillboard.Adornee = reqSign
	reqBillboard.Parent = reqSign

	local reqLabel = Instance.new("TextLabel")
	reqLabel.Size = UDim2.fromScale(1, 1)
	reqLabel.BackgroundColor3 = Color3.fromRGB(47, 54, 53)
	reqLabel.BackgroundTransparency = 0.1
	reqLabel.Text = `REQ: ${sector.requiredSpeed} SPD | ${product.displayName} ($${product.baseValue * sector.rewardMultiplier})`
	reqLabel.TextColor3 = sector.themeColor
	reqLabel.TextScaled = true
	reqLabel.Font = Enum.Font.GothamBold
	reqLabel.Parent = reqBillboard
end

local function buildTrees(worldFolder: Folder)
	local positions = {
		Vector3.new(-160, 0, -120), Vector3.new(-160, 0, 0), Vector3.new(-160, 0, 120),
		Vector3.new(160, 0, -120), Vector3.new(160, 0, 0), Vector3.new(160, 0, 120),
		Vector3.new(-70, 0, 130), Vector3.new(70, 0, 130),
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

-- ========== POLICÍA ==========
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
		{ name = "Torso", size = Vector3.new(3, 4, 2), offset = Vector3.new(0, 0.5, 0), color = Color3.fromRGB(35, 67, 113) },
		{ name = "Head", size = Vector3.new(2, 2, 2), offset = Vector3.new(0, 3.5, 0), color = Color3.fromRGB(224, 183, 145) },
		{ name = "Hat", size = Vector3.new(2.5, 1, 2.5), offset = Vector3.new(0, 4.8, 0), color = Color3.fromRGB(25, 45, 82) },
		{ name = "LeftLeg", size = Vector3.new(1, 3, 1), offset = Vector3.new(-0.7, -2.5, 0), color = Color3.fromRGB(29, 40, 57) },
		{ name = "RightLeg", size = Vector3.new(1, 3, 1), offset = Vector3.new(0.7, -2.5, 0), color = Color3.fromRGB(29, 40, 57) },
		{ name = "LeftArm", size = Vector3.new(1, 3, 1), offset = Vector3.new(-2, 0.5, 0), color = Color3.fromRGB(35, 67, 113) },
		{ name = "RightArm", size = Vector3.new(1, 3, 1), offset = Vector3.new(2, 0.5, 0), color = Color3.fromRGB(35, 67, 113) },
		{ name = "Badge", size = Vector3.new(1, 1, 0.2), offset = Vector3.new(0.8, 1, -1.1), color = Color3.fromRGB(244, 205, 104) },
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
	if not root then return true end

	local targetPos = Vector3.new(target.X, root.Position.Y, target.Z)
	local delta = targetPos - root.Position

	if delta.Magnitude < 2 then return true end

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
				local target = Vector3.new(
					math.random(-80, 80),
					3,
					math.random(zEnd + 10, zStart - 10)
				)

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

local function startChase(player: Player, sectorId: number, kioskX: number, kioskZ: number)
	local sector = ProductsConfig.sectors[sectorId]
	if not sector then return end

	local profile = DataSystem.GetProfile(player)
	if not profile then return end

	-- Cancelar persecución anterior si existe
	if activeChases[player.UserId] then
		for _, chaser in ipairs(activeChases[player.UserId].chasers) do
			if chaser.Parent then chaser:Destroy() end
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
			if not root then break end

			local target = Vector3.new(root.Position.X, 3, root.Position.Z)
			local allArrived = true

			for _, chaser in ipairs(chasers) do
				if chaser.Parent then
					local arrived = walkPolice(chaser, target, sector.policeSpeed)
					if not arrived then allArrived = false end

					-- Check catch
					local chaserRoot = chaser.PrimaryPart
					if chaserRoot and (chaserRoot.Position - target).Magnitude < 5 then
						catchPlayer(player)
						return
					end
				end
			end

			if allArrived then task.wait(0.1) else task.wait(0.1) end
		end

		-- Limpiar
		for _, chaser in ipairs(chasers) do
			if chaser.Parent then chaser:Destroy() end
		end
		activeChases[player.UserId] = nil
	end)
end

local function catchPlayer(player: Player)
	local profile = DataSystem.GetProfile(player)
	if not profile then return end

	-- Perder inventario
	profile.inventory = {}
	DataSystem.SetValue(player, "inventory", {})

	-- Teleport a zona segura
	local char = player.Character
	if char then
		char:PivotTo(CFrame.new(0, 10, 40))
	end

	-- Quitar visual botín
	local visual = lootVisuals[player]
	if visual and visual.Parent then visual:Destroy() end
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
	local profile = DataSystem.GetProfile(player)
	if not profile then return end

	local sector = ProductsConfig.sectors[sectorId]
	if not sector then return end

	-- Verificar velocidad
	if profile.currentSpeed < sector.requiredSpeed then
		local notify = ReplicatedStorage.Remotes:FindFirstChild("Notify")
		if notify then
			(notify :: RemoteEvent):FireClient(player, `Necesitas ${sector.requiredSpeed} de velocidad. Tienes ${profile.currentSpeed}.`, "Error")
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
	local success = DataSystem.AddToInventory(player, productId, 1)
	if not success then return end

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
		(notify :: RemoteEvent):FireClient(player, `¡Robaste ${ProductsConfig.allProducts[productId].displayName}! Corre a la zona segura.`, "Success")
	end
end

-- ========== API PÚBLICA ==========
function SectorSystem.Initialize()
	print("[SectorSystem] Inicializando...")

	buildWorld()

	-- Asignar slots al unirse
	Players.PlayerAdded:Connect(function(player: Player)
		task.wait(1) -- Esperar DataSystem
		assignSlot(player)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		releaseSlot(player)
		if activeChases[player.UserId] then
			for _, chaser in ipairs(activeChases[player.UserId].chasers) do
				if chaser.Parent then chaser:Destroy() end
			end
			activeChases[player.UserId] = nil
		end
		local visual = lootVisuals[player]
		if visual and visual.Parent then visual:Destroy() end
		lootVisuals[player] = nil
	end)

	-- RemoteFunction AttemptRob (fallback por si falla ProximityPrompt)
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local attemptRobRemote = remotes:FindFirstChild("AttemptRob")
	if attemptRobRemote then
		(attemptRobRemote :: RemoteFunction).OnServerInvoke = function(player: Player, sectorId: number, productId: string)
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
			local profile = DataSystem.GetProfile(player)
			if profile and sectorId > profile.currentSector then
				DataSystem.UnlockSector(player, sectorId)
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
				if chaser.Parent then chaser:Destroy() end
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

-- Obtener datos de un slot (para TreadmillSystem)
function SectorSystem.GetSlotData(slot: number)
	local userId = slotOwners[slot]
	if not userId then return nil end

	local player = Players:GetPlayerByUserId(userId)
	if not player then return nil end

	-- Encontrar modelo de cinta en el slot
	local pos = SLOT_POSITIONS[slot]
	if not pos then return nil end

	-- Buscar en world
	for _, model in pairs(sectorModels) do
		local treadmillModel = model:FindFirstChild("Treadmill_" .. slot)
		if treadmillModel then
			return {
				treadmillModel = treadmillModel,
				position = Vector3.new(pos.x, 0, pos.z),
				side = pos.side,
			}
		end
	end

	return { position = Vector3.new(pos.x, 0, pos.z), side = pos.side }
end

-- Refrescar visuales de slot (cuando compra/mejora tienda)
function SectorSystem.RefreshPlayerSlotVisuals(player: Player)
	-- TODO: Actualizar visuales de tienda en el slot
end

return SectorSystem