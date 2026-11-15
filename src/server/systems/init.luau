-- Server Systems Index - Exporta todos los sistemas del servidor
-- Permite: local Systems = require(ServerScriptService.Server.Systems)

local WorldBuilder = require(script.WorldBuilder)
local PlayerManager = require(script.PlayerManager)
local TrainingSystem = require(script.TrainingSystem)
local SectorSystem = require(script.SectorSystem)
local PoliceSystem = require(script.PoliceSystem)
local LootSystem = require(script.LootSystem)

return {
	WorldBuilder = WorldBuilder,
	PlayerManager = PlayerManager,
	TrainingSystem = TrainingSystem,
	SectorSystem = SectorSystem,
	PoliceSystem = PoliceSystem,
	LootSystem = LootSystem,
}