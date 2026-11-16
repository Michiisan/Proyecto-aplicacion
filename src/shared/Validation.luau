--[[
	Validation - Validación de argumentos para RemoteEvents/Functions
	Servidor siempre es la autoridad
]]

--!strict

local GameConfig = require(script.GameConfig)
local ProductsConfig = require(script.ProductsConfig)
local TreadmillConfig = require(script.TreadmillConfig)
local CaseConfig = require(script.CaseConfig)
local EvolutionConfig = require(script.EvolutionConfig)
local Constants = require(script.Constants)

local Validation = {}

-- ========== VALIDADORES BÁSICOS ==========

-- Validar que un valor existe y es del tipo correcto
function Validation.RequireType(value: any, expectedType: string, argName: string): (boolean, string?)
	if value == nil then
		return false, `{argName} es requerido`
	end
	if type(value) ~= expectedType then
		return false, `{argName} debe ser {expectedType}, recibido {type(value)}`
	end
	return true, nil
end

-- Validar número en rango
function Validation.RequireNumberInRange(value: number?, min: number, max: number, argName: string): (boolean, string?)
	local ok, err = Validation.RequireType(value, "number", argName)
	if not ok then
		return false, err
	end
	if value < min or value > max then
		return false, `{argName} debe estar entre {min} y {max}`
	end
	return true, nil
end

-- Validar string no vacío
function Validation.RequireNonEmptyString(value: string?, argName: string): (boolean, string?)
	local ok, err = Validation.RequireType(value, "string", argName)
	if not ok then
		return false, err
	end
	if value == "" then
		return false, `{argName} no puede estar vacío`
	end
	return true, nil
end

-- Validar UserId válido
function Validation.RequireValidUserId(value: number?, argName: string): (boolean, string?)
	return Validation.RequireNumberInRange(value, 1, 2^31-1, argName)
end

-- ========== VALIDADORES DE JUEGO ==========

-- Validar sectorId
function Validation.RequireValidSectorId(value: number?): (boolean, string?)
	local ok, err = Validation.RequireNumberInRange(value, 1, 4, "sectorId")
	if not ok then
		return false, err
	end
	return true, nil
end

-- Validar productId existe
function Validation.RequireValidProductId(value: string?): (boolean, string?)
	local ok, err = Validation.RequireNonEmptyString(value, "productId")
	if not ok then
		return false, err
	end
	if not ProductsConfig.allProducts[value] then
		return false, `Producto '{value}' no existe`
	end
	return true, nil
end

-- Validar treadmillId existe
function Validation.RequireValidTreadmillId(value: string?): (boolean, string?)
	local ok, err = Validation.RequireNonEmptyString(value, "treadmillId")
	if not ok then
		return false, err
	end
	local found = false
	for _, t in ipairs(TreadmillConfig.treadmills) do
		if t.id == value then
			found = true
			break
		end
	end
	if not found then
		return false, `Cinta '{value}' no existe`
	end
	return true, nil
end

-- Validar caseId existe
function Validation.RequireValidCaseId(value: string?): (boolean, string?)
	local ok, err = Validation.RequireNonEmptyString(value, "caseId")
	if not ok then
		return false, err
	end
	local found = false
	for _, c in ipairs(CaseConfig.cases) do
		if c.id == value then
			found = true
			break
		end
	end
	if not found then
		return false, `Caja '{value}' no existe`
	end
	return true, nil
end

-- Validar trailId existe
function Validation.RequireValidTrailId(value: string?): (boolean, string?)
	local ok, err = Validation.RequireNonEmptyString(value, "trailId")
	if not ok then
		return false, err
	end
	local found = false
	for _, t in ipairs(EvolutionConfig.trails) do
		if t.id == value then
			found = true
			break
		end
	end
	if not found then
		return false, `Estela '{value}' no existe`
	end
	return true, nil
end

-- Validar petId existe
function Validation.RequireValidPetId(value: string?): (boolean, string?)
	local ok, err = Validation.RequireNonEmptyString(value, "petId")
	if not ok then
		return false, err
	end
	local found = false
	for _, p in ipairs(EvolutionConfig.pets) do
		if p.id == value then
			found = true
			break
		end
	end
	if not found then
		return false, `Mascota '{value}' no existe`
	end
	return true, nil
end

-- Validar cantidad de dinero (positiva, dentro de límites)
function Validation.RequireValidMoneyAmount(value: number?): (boolean, string?)
	return Validation.RequireNumberInRange(value, 1, GameConfig.MAX_MONEY_PER_TRANSACTION or 10000000, "amount")
end

-- Validar cantidad de items
function Validation.RequireValidItemAmount(value: number?): (boolean, string?)
	return Validation.RequireNumberInRange(value, 1, 1000, "amount")
end

-- ========== VALIDADORES DE PERFIL (requieren DataSystem) ==========

-- Estas validaciones se hacen en los sistemas que tienen acceso al perfil
-- Se exportan como funciones que reciben el perfil

-- Verificar que el jugador tiene suficiente dinero
function Validation.PlayerHasMoney(profile: any, amount: number): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	if (profile.money or 0) < amount then
		return false, "Dinero insuficiente"
	end
	return true, nil
end

-- Verificar que el jugador posee un item en inventario
function Validation.PlayerHasInventoryItem(profile: any, productId: string, amount: number?): (boolean, string?)
	amount = amount or 1
	if not profile then
		return false, "Perfil no encontrado"
	end
	if (profile.inventory[productId] or 0) < amount then
		return false, "No tienes este producto en inventario"
	end
	return true, nil
end

-- Verificar que el jugador posee una cinta
function Validation.PlayerOwnsTreadmill(profile: any, treadmillId: string): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	if not profile.treadmills.owned[treadmillId] then
		return false, "No posees esta cinta"
	end
	return true, nil
end

-- Verificar que el jugador tiene una cinta equipada
function Validation.PlayerHasEquippedTreadmill(profile: any, treadmillId: string): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	if profile.treadmills.equipped ~= treadmillId then
		return false, "Debes equipar la cinta primero para mejorarla"
	end
	return true, nil
end

-- Verificar nivel de tienda suficiente
function Validation.RequireShopLevel(profile: any, requiredLevel: number): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	if (profile.shop.level or 1) < requiredLevel then
		return false, `Requiere tienda nivel {requiredLevel}`
	end
	return true, nil
end

-- Verificar nivel de velocidad suficiente
function Validation.RequireSpeedLevel(profile: any, requiredLevel: number): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	if (profile.speedLevel or 1) < requiredLevel then
		return false, `Requiere nivel de velocidad {requiredLevel}`
	end
	return true, nil
end

-- Verificar que el jugador posee una estela
function Validation.PlayerOwnsTrail(profile: any, trailId: string): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	if not profile.evolutions.trails[trailId] then
		return false, "No posees esta estela"
	end
	return true, nil
end

-- Verificar que el jugador posee una mascota
function Validation.PlayerOwnsPet(profile: any, petId: string): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	if not profile.evolutions.pets[petId] then
		return false, "No posees esta mascota"
	end
	return true, nil
end

-- Verificar cooldown de case gratis
function Validation.CheckFreeCaseCooldown(profile: any): (boolean, string?)
	if not profile then
		return false, "Perfil no encontrado"
	end
	local now = os.time()
	if now < (profile.cases.freeCaseCooldown or 0) then
		local remaining = profile.cases.freeCaseCooldown - now
		return false, `Espera {math.ceil(remaining/60)}m {remaining%60}s para la caja gratis`
	end
	return true, nil
end

-- Verificar si el jugador ya tiene una case (para cases de pago)
function Validation.PlayerHasCase(profile: any, caseId: string): (boolean, number?)
	if not profile then
		return false, 0
	end
	local owned = profile.cases.owned[caseId] or 0
	return owned > 0, owned
end

-- Verificar que el jugador NO tiene ya un trail/pet equipado (opcional)
function Validation.GetEquippedTrail(profile: any): string?
	if not profile then
		return nil
	end
	return profile.evolutions.equippedTrail
end

function Validation.GetEquippedPet(profile: any): string?
	if not profile then
		return nil
	end
	return profile.evolutions.equippedPet
end

-- ========== SANITIZERS ==========

-- Sanitizar string (remover caracteres peligrosos, limitar longitud)
function Validation.SanitizeString(value: string, maxLength: number?): string
	maxLength = maxLength or 100
	-- Remover caracteres de control y limitar longitud
	local sanitized = value:gsub("[\0-\31\127]", ""):sub(1, maxLength)
	return sanitized
end

-- Sanitizar number (clamp)
function Validation.ClampNumber(value: number, min: number, max: number): number
	return math.clamp(value, min, max)
end

return Validation