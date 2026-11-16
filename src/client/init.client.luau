--[[
	Punto de entrada del cliente (Luau --!strict)
	Inicializa todos los controladores de UI
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Cargar controladores desde ReplicatedStorage.ClientModules (son ModuleScripts)
local ClientModules = ReplicatedStorage:WaitForChild("ClientModules")
local controllers = ClientModules:WaitForChild("controllers")

local HUDController = require(controllers.HUDController)
local ShopUIController = require(controllers.ShopUIController)
local TreadmillUIController = require(controllers.TreadmillUIController)
local CaseUIController = require(controllers.CaseUIController)
local EvolutionUIController = require(controllers.EvolutionUIController)
local SectorSignsClientController = require(controllers.SectorSignsClientController)

-- Inicializar todos
print("[Client] Inicializando controladores...")

HUDController.Initialize()
ShopUIController.Initialize()
TreadmillUIController.Initialize()
CaseUIController.Initialize()
EvolutionUIController.Initialize()
SectorSignsClientController.Initialize()

print("[Client] Todos los controladores inicializados")
