-- PoliceSystem.luau - Sistema de policía (patrullas y persecución)
-- Responsabilidad única: crear modelos, movimiento, IA de patrulla/persecución

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Utils = require(ReplicatedStorage.Shared.Utils)
local PlayerManager = require(script.Parent.PlayerManager)

local PoliceSystem = {}
PoliceSystem.__index = PoliceSystem

-- Estado interno
local activePatrols: { PoliceSystem.PoliceUnit } = {}
local activeChasers: { PoliceSystem.PoliceUnit } = {}
local patrolThreads: { thread } = {}
local chaserThreads: { thread } = {}

-- ========== TIPOS LOCALES ==========
export type PoliceUnit = {
	model: Model,
	root: Part,
	type: "patrol" | "chaser",
	zone: Config.SectorConfig?,
	targetPlayer: Player?,
	targetPosition: Vector3?,
	isActive: boolean,
	thread: thread?,
}

-- ========== INICIALIZACIÓN ==========
function PoliceSystem.initialize(): ()
	-- Los hilos de actualización se manejan por unidad
	print("[PoliceSystem] Inicializado")
end

-- ========== CREACIÓN DE MODELOS ==========
function PoliceSystem.createPoliceUnit(
	position: Vector3,
	unitType: "patrol" | "chaser",
	zone: Config.SectorConfig?
): PoliceUnit
	local cfg = Config.Police

	-- Modelo contenedor
	local model = Utils.createInstance("Model", {
		Name = unitType == "patrol" and "PoliciaPatrulla" or "PoliciaPerseguidor",
		Parent = workspace.RetroGrassWorld,
	})

	-- Root part (invisible)
	local root = Utils.createPart({
		Name = "HumanoidRootPart",
		Size = cfg.ROOT_SIZE,
		Position = position,
		Anchored = true,
		Color = Color3.new(1, 1, 1),
		Material = Enum.Material.SmoothPlastic,
		Transparency = cfg.ROOT_TRANSPARENCY,
		CanCollide = false,
		CanTouch = false,
		Parent = model,
	})
	model.PrimaryPart = root

	-- Partes del cuerpo
	for _, partConfig in ipairs(cfg.BODY_PARTS) do
		local part = Utils.createPart({
			Name = partConfig.name,
			Size = partConfig.size,
			Position = position + partConfig.offset,
			Anchored = true,
			Color = partConfig.color,
			Material = partConfig.material or Enum.Material.SmoothPlastic,
			CanCollide = false,
			CanTouch = false,
			Parent = model,
		})

		part:SetAttribute("OffsetFromRoot", partConfig.offset)
		if partConfig.role then
			part:SetAttribute("WalkRole", partConfig.role)
		end
	end

	local unit: PoliceUnit = {
		model = model,
		root = root,
		type = unitType,
		zone = zone,
		targetPlayer = nil,
		targetPosition = nil,
		isActive = true,
		thread = nil,
	}

	return unit
end

-- ========== MOVIMIENTO Y ANIMACIÓN ==========
function PoliceSystem.walkPolice(model: Model, root: Part, target: Vector3, speed: number): boolean
	local cfg = Config.Police

	-- Solo X y Z, mantener Y del root
	local targetPosition = Vector3.new(target.X, root.Position.Y, target.Z)
	local delta = targetPosition - root.Position

	if delta.Magnitude < cfg.ARRIVAL_THRESHOLD then
		return true -- Llegó al destino
	end

	-- Movimiento
	local step = math.min(speed * cfg.WALK_SPEED_MULTIPLIER, delta.Magnitude)
	local nextPosition = root.Position + delta.Unit * step

	-- Rotar modelo hacia objetivo
	model:PivotTo(CFrame.lookAt(nextPosition, targetPosition))

	-- Animación de caminar
	local phase = os.clock() * cfg.WALK_SWING_SPEED
	for _, part in ipairs(model:GetChildren()) do
		local role = part:GetAttribute("WalkRole")
		local offset = part:GetAttribute("OffsetFromRoot")

		if role and offset then
			local swing = math.sin(phase) * cfg.WALK_SWING_ANGLE
			if role == "Arm" then
				swing = -swing
			end
			part.CFrame = root.CFrame * CFrame.new(offset) * CFrame.Angles(swing, 0, 0)
		end
	end

	return delta.Magnitude <= step + 1
end

-- ========== PATRULLA ==========
function PoliceSystem.startPatrol(unit: PoliceUnit, zone: Config.SectorConfig): ()
	if not unit.isActive or unit.type ~= "patrol" then return end

	local thread = task.spawn(function()
		while unit.isActive and unit.model.Parent do
			-- Elegir objetivo aleatorio dentro de la zona
			local target = Vector3.new(
				math.random(Config.Police.PATROL_X_RANGE[1], Config.Police.PATROL_X_RANGE[2]),
				unit.root.Position.Y,
				math.random(zone.endZ + Config.Police.PATROL_Z_MARGIN, zone.startZ - Config.Police.PATROL_Z_MARGIN)
			)
			unit.targetPosition = target

			-- Caminar hacia objetivo
			while unit.isActive and unit.model.Parent do
				local arrived = PoliceSystem.walkPolice(unit.model, unit.root, target, zone.patrolSpeed)
				if arrived then break end
				task.wait(0.1)
			end

			-- Espera aleatoria antes de siguiente patrulla
			if unit.isActive and unit.model.Parent then
				task.wait(Utils.randomInRange(Config.Police.PATROL_WAIT_MIN, Config.Police.PATROL_WAIT_MAX))
			end
		end
	end)

	unit.thread = thread
	table.insert(patrolThreads, thread)
	table.insert(activePatrols, unit)
end

function PoliceSystem.stopPatrol(unit: PoliceUnit): ()
	unit.isActive = false
	if unit.thread then
		task.cancel(unit.thread)
		unit.thread = nil
	end

	-- Remover de arrays
	local idx = table.find(activePatrols, unit)
	if idx then table.remove(activePatrols, idx) end
end

-- ========== PERSECUCIÓN ==========
function PoliceSystem.startChase(player: Player, zone: Config.SectorConfig): ()
	if not PlayerManager.isCarryingLoot(player) then return end

	PlayerManager.getPlayerState(player).policeActive = true
	player:SetAttribute(Config.Loot.ATTRIBUTES.POLICE_ACTIVE, true)

	-- Spawn de múltiples policías
	local kioskX = zone.side * 42
	local kioskZ = (zone.startZ + zone.endZ) / 2

	for officerIndex = 1, zone.index do
		local offsetX = (officerIndex - 1) * Config.Police.CHASER_SPAWN_OFFSET_X
		local spawnPosition = Vector3.new(
			kioskX + offsetX,
			Config.Police.CHASER_SPAWN_Y,
			kioskZ + Config.Police.CHASER_SPAWN_Z_OFFSET + officerIndex * Config.Police.CHASER_Z_SPACING
		)

		local chaser = PoliceSystem.createPoliceUnit(spawnPosition, "chaser", zone)
		chaser.targetPlayer = player

		local thread = task.spawn(function()
			PoliceSystem._chaseLoop(chaser, player, zone)
		end)

		chaser.thread = thread
		table.insert(chaserThreads, thread)
		table.insert(activeChasers, chaser)
	end
end

function PoliceSystem._chaseLoop(chaser: PoliceUnit, player: Player, zone: Config.SectorConfig): ()
	while chaser.isActive and chaser.model.Parent do
		if not PlayerManager.isCarryingLoot(player) then
			break -- Jugador entregó o perdió el botín
		end

		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not rootPart then break end

		local target = Vector3.new(rootPart.Position.X, chaser.root.Position.Y, rootPart.Position.Z)
		chaser.targetPosition = target

		local distance = (target - chaser.root.Position).Magnitude

		-- Verificar captura
		if distance <= Config.Police.CATCH_DISTANCE then
			PoliceSystem._onCatch(player, chaser)
			break
		end

		-- Mover hacia jugador
		PoliceSystem.walkPolice(chaser.model, chaser.root, target, zone.policeSpeed)
		task.wait(Config.Police.CHASE_UPDATE_INTERVAL)
	end

	-- Limpiar
	if chaser.model.Parent then
		chaser.model:Destroy()
	end

	PoliceSystem._removeChaser(chaser)
end

function PoliceSystem._onCatch(player: Player, chaser: PoliceUnit): ()
	print(`[PoliceSystem] {player.Name} capturado por policía`)

	-- Quitar botín y teletransportar al lobby
	LootSystem.loseLoot(player)
	PlayerManager.respawnPlayer(player)

	-- Detener todos los chasers de este jugador
	PoliceSystem.stopChase(player)
end

function PoliceSystem.stopChase(player: Player): ()
	local state = PlayerManager.getPlayerState(player)
	if state then
		state.policeActive = false
		player:SetAttribute(Config.Loot.ATTRIBUTES.POLICE_ACTIVE, false)
	end

	-- Destruir chasers activos (se limpian solos en su loop)
	for _, chaser in ipairs(activeChasers) do
		if chaser.targetPlayer == player then
			chaser.isActive = false
		end
	end
end

function PoliceSystem._removeChaser(chaser: PoliceUnit): ()
	local idx = table.find(activeChasers, chaser)
	if idx then table.remove(activeChasers, idx) end

	if chaser.thread then
		task.cancel(chaser.thread)
		chaser.thread = nil
	end
end

-- ========== LIMPIEZA ==========
function PoliceSystem.destroyUnit(unit: PoliceUnit): ()
	if unit.type == "patrol" then
		PoliceSystem.stopPatrol(unit)
	else
		PoliceSystem._removeChaser(unit)
	end

	if unit.model and unit.model.Parent then
		unit.model:Destroy()
	end
end

function PoliceSystem.cleanup(): ()
	-- Detener todas las patrullas
	for _, patrol in ipairs(activePatrols) do
		PoliceSystem.stopPatrol(patrol)
	end

	-- Detener todos los chasers
	for _, chaser in ipairs(activeChasers) do
		chaser.isActive = false
		if chaser.model and chaser.model.Parent then
			chaser.model:Destroy()
		end
	end

	activePatrols = {}
	activeChasers = {}
	patrolThreads = {}
	chaserThreads = {}
end

function PoliceSystem.getActivePatrols(): { PoliceUnit }
	return activePatrols
end

function PoliceSystem.getActiveChasers(): { PoliceUnit }
	return activeChasers
end

return PoliceSystem