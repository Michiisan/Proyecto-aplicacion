--[[
	RateLimiter - Limitador de tasa por jugador y acción
	Previene spam de RemoteEvents/Functions
]]

--!strict

local RunService = game:GetService("RunService")

local RateLimiter = {}

-- Estructura: userId -> actionName -> { count, windowStart, lastRequest }
local rateLimits: { [number]: { [string]: { count: number, windowStart: number, lastRequest: number } } } = {}

-- Configuración por defecto (requests por ventana de tiempo)
local DEFAULT_LIMITS: { [string]: { maxRequests: number, windowSeconds: number } } = {
	-- Economía
	["SpendMoney"] = { maxRequests = 10, windowSeconds = 1 },
	["AddMoney"] = { maxRequests = 5, windowSeconds = 1 },
	["CollectShopEarnings"] = { maxRequests = 2, windowSeconds = 5 },
	["UpgradeShop"] = { maxRequests = 1, windowSeconds = 5 },
	["AddProductToShop"] = { maxRequests = 3, windowSeconds = 5 },

	-- Cintas
	["BuyTreadmill"] = { maxRequests = 2, windowSeconds = 10 },
	["EquipTreadmill"] = { maxRequests = 3, windowSeconds = 5 },
	["UpgradeTreadmill"] = { maxRequests = 2, windowSeconds = 5 },
	["BubbleClicked"] = { maxRequests = 30, windowSeconds = 1 }, -- Minigame rápido
	["StartTreadmillSession"] = { maxRequests = 1, windowSeconds = 30 },
	["StopTreadmillSession"] = { maxRequests = 2, windowSeconds = 10 },
	["SwitchTreadmillMode"] = { maxRequests = 5, windowSeconds = 10 },
	["GetUnlockedTreadmillModes"] = { maxRequests = 10, windowSeconds = 5 },
	["NumberCircleInput"] = { maxRequests = 60, windowSeconds = 1 }, -- Minigame rápido
	["GetTreadmillUpgradeInfo"] = { maxRequests = 5, windowSeconds = 5 },

	-- Cases
	["OpenCase"] = { maxRequests = 2, windowSeconds = 5 },
	["ClaimFreeCase"] = { maxRequests = 1, windowSeconds = 10 },

	-- Evoluciones
	["BuyTrail"] = { maxRequests = 2, windowSeconds = 10 },
	["EquipTrail"] = { maxRequests = 3, windowSeconds = 5 },
	["BuyPet"] = { maxRequests = 2, windowSeconds = 10 },
	["EquipPet"] = { maxRequests = 3, windowSeconds = 5 },
	["ActivatePetAbility"] = { maxRequests = 1, windowSeconds = 5 },

	-- Sectores/Robo
	["AttemptRob"] = { maxRequests = 5, windowSeconds = 10 },
	["EnterSector"] = { maxRequests = 10, windowSeconds = 5 },

	-- Perfil
	["RequestProfile"] = { maxRequests = 3, windowSeconds = 10 },
}

-- Verificar si una acción está permitida
function RateLimiter.CheckRateLimit(
	player: Player,
	actionName: string,
	customLimits: { maxRequests: number, windowSeconds: number }?
): boolean
	local userId = player.UserId
	local now = os.clock()

	local limits = customLimits or DEFAULT_LIMITS[actionName] or { maxRequests = 10, windowSeconds = 1 }
	local maxRequests = limits.maxRequests
	local windowSeconds = limits.windowSeconds

	if not rateLimits[userId] then
		rateLimits[userId] = {}
	end

	if not rateLimits[userId][actionName] then
		rateLimits[userId][actionName] = { count = 0, windowStart = now, lastRequest = 0 }
	end

	local data = rateLimits[userId][actionName]

	-- Resetear ventana si expiró
	if now - data.windowStart >= windowSeconds then
		data.count = 0
		data.windowStart = now
	end

	-- Verificar límite
	if data.count >= maxRequests then
		return false
	end

	-- Anti-burst: mínimo 50ms entre requests de la misma acción
	if now - data.lastRequest < 0.05 then
		return false
	end

	data.count += 1
	data.lastRequest = now
	return true
end

-- Obtener requests restantes
function RateLimiter.GetRemainingRequests(player: Player, actionName: string): number
	local userId = player.UserId
	local limits = DEFAULT_LIMITS[actionName] or { maxRequests = 10, windowSeconds = 1 }

	if not rateLimits[userId] or not rateLimits[userId][actionName] then
		return limits.maxRequests
	end

	local data = rateLimits[userId][actionName]
	local now = os.clock()

	if now - data.windowStart >= limits.windowSeconds then
		return limits.maxRequests
	end

	return math.max(0, limits.maxRequests - data.count)
end

-- Limpiar datos de jugador desconectado
function RateLimiter.CleanupPlayer(player: Player)
	rateLimits[player.UserId] = nil
end

-- Limpiar todos los datos expirados (llamar periódicamente)
function RateLimiter.CleanupExpired()
	local now = os.clock()
	for userId, actions in pairs(rateLimits) do
		for actionName, data in pairs(actions) do
			local limits = DEFAULT_LIMITS[actionName] or { maxRequests = 10, windowSeconds = 1 }
			if now - data.windowStart >= limits.windowSeconds * 2 then
				actions[actionName] = nil
			end
		end
		if next(actions) == nil then
			rateLimits[userId] = nil
		end
	end
end

-- Configurar límite personalizado (para testing o acciones especiales)
function RateLimiter.SetLimit(actionName: string, maxRequests: number, windowSeconds: number)
	DEFAULT_LIMITS[actionName] = { maxRequests = maxRequests, windowSeconds = windowSeconds }
end

-- Obtener límite actual
function RateLimiter.GetLimit(actionName: string): { maxRequests: number, windowSeconds: number }
	return DEFAULT_LIMITS[actionName] or { maxRequests = 10, windowSeconds = 1 }
end

-- Cleanup periódico automático
if RunService:IsServer() then
	task.spawn(function()
		while true do
			task.wait(60)
			RateLimiter.CleanupExpired()
		end
	end)
end

return RateLimiter