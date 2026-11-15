-- LootSystem.luau - Sistema de botín (visual, entrega, pérdida)
-- Responsabilidad única: visual del botín, zona segura, entrega de dinero

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Utils = require(ReplicatedStorage.Shared.Utils)
local PlayerManager = require(script.Parent.PlayerManager)

local LootSystem = {}
LootSystem.__index = LootSystem

-- Estado interno
local safeZone: Part?

-- ========== INICIALIZACIÓN ==========
function LootSystem.initialize(): ()
	LootSystem._setupSafeZone()
	print("[LootSystem] Inicializado")
end

function LootSystem._setupSafeZone(): ()
	safeZone = Workspace.RetroGrassWorld:FindFirstChild("ZonaSegura")

	if safeZone then
		safeZone.Touched:Connect(LootSystem._onSafeZoneTouched)
	end
end

function LootSystem._onSafeZoneTouched(hit: BasePart): ()
	local character = hit.Parent
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end

	if not PlayerManager.isCarryingLoot(player) then return end

	-- Entregar botín
	local value = PlayerManager.deliverLoot(player)
	LootSystem.destroyVisual(player)

	print(`[LootSystem] {player.Name} entregó botín: ${value}`)
end

-- ========== VISUAL DEL BOTÍN ==========
function LootSystem.createVisual(player: Player, color: Color3): Part?
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return nil end

	-- Limpiar visual anterior si existe
	LootSystem.destroyVisual(player)

	local cfg = Config.Loot
	local loot = Utils.createPart({
		Name = "BotinVisual",
		Size = cfg.VISUAL_SIZE,
		CFrame = rootPart.CFrame * cfg.VISUAL_OFFSET,
		Anchored = false,
		Color = color,
		Material = cfg.VISUAL_MATERIAL,
		CanCollide = false,
		Massless = true,
		Parent = character,
	})

	-- Weld al root part
	local weld = Utils.createInstance("WeldConstraint", {
		Part0 = rootPart,
		Part1 = loot,
		Parent = loot,
	})

	return loot
end

function LootSystem.destroyVisual(player: Player): ()
	local character = player.Character
	if not character then return end

	local visual = character:FindFirstChild("BotinVisual")
	if visual then
		visual:Destroy()
	end
end

-- ========== ENTREGA Y PÉRDIDA ==========
function LootSystem.deliverLoot(player: Player): number
	return PlayerManager.deliverLoot(player)
end

function LootSystem.loseLoot(player: Player): ()
	PlayerManager.clearLoot(player)
	LootSystem.destroyVisual(player)
	print(`[LootSystem] {player.Name} perdió el botín`)
end

-- ========== LIMPIEZA ==========
function LootSystem.cleanup(): ()
	if safeZone then
		-- La conexión se limpia al destruir la parte
	end
	safeZone = nil
end

return LootSystem