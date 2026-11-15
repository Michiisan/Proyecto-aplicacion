-- Shared Modules Index - Exporta todos los módulos compartidos
-- Permite: local Shared = require(ReplicatedStorage.Shared)

local Config = require(script.Config)
local Types = require(script.Types)
local Utils = require(script.Utils)

return {
	Config = Config,
	Types = Types,
	Utils = Utils,
}