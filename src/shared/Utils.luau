--[[
	Utilidades compartidas (Luau --!strict)
	Funciones helper reutilizables
]]

--!strict

local Utils = {}

-- ========== FORMATO NÚMEROS ==========
function Utils.formatNumber(n: number): string
	if n >= 1e12 then
		return string.format("%.1fT", n / 1e12)
	elseif n >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	else
		return tostring(math.floor(n))
	end
end

-- Formatear con separadores de miles
function Utils.formatNumberFull(n: number): string
	local formatted = tostring(math.floor(n))
	local k = 3
	while k < #formatted do
		formatted = formatted:sub(1, #formatted - k) .. "," .. formatted:sub(#formatted - k + 1)
		k += 4
	end
	return formatted
end

-- ========== FORMATO TIEMPO ==========
function Utils.formatTime(seconds: number): string
	if seconds <= 0 then return "0s" end

	if seconds >= 86400 then
		local days = math.floor(seconds / 86400)
		local hours = math.floor((seconds % 86400) / 3600)
		return string.format("%dd %dh", days, hours)
	elseif seconds >= 3600 then
		local hours = math.floor(seconds / 3600)
		local minutes = math.floor((seconds % 3600) / 60)
		return string.format("%dh %dm", hours, minutes)
	elseif seconds >= 60 then
		local minutes = math.floor(seconds / 60)
		local secs = seconds % 60
		return string.format("%dm %ds", minutes, secs)
	else
		return string.format("%ds", math.floor(seconds))
	end
end

-- Formato corto para UI
function Utils.formatTimeShort(seconds: number): string
	if seconds <= 0 then return "0s" end

	if seconds >= 86400 then
		return string.format("%.1fd", seconds / 86400)
	elseif seconds >= 3600 then
		return string.format("%.1fh", seconds / 3600)
	elseif seconds >= 60 then
		return string.format("%.1fm", seconds / 60)
	else
		return string.format("%.0fs", seconds)
	end
end

-- ========== MATEMÁTICAS ==========
function Utils.lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Utils.clamp(value: number, min: number, max: number): number
	return math.max(min, math.min(max, value))
end

function Utils.round(value: number, decimals: number?): number
	local mult = 10 ^ (decimals or 0)
	return math.floor(value * mult + 0.5) / mult
end

-- ========== TABLAS ==========
function Utils.shallowCopy<T>(t: { [any]: T }): { [any]: T }
	local copy = {}
	for k, v in pairs(t) do
		copy[k] = v
	end
	return copy
end

function Utils.deepCopy<T>(t: { [any]: T }): { [any]: T }
	local copy = {}
	for k, v in pairs(t) do
		if type(v) == "table" then
			copy[k] = Utils.deepCopy(v)
		else
			copy[k] = v
		end
	end
	return copy
end

function Utils.getOrDefault<K, V>(t: { [K]: V }, key: K, default: V): V
	local val = t[key]
	return val ~= nil and val or default
end

-- ========== STRING ==========
function Utils.trim(s: string): string
	return s:match("^%s*(.-)%s*$") or ""
end

function Utils.startsWith(s: string, prefix: string): boolean
	return s:sub(1, #prefix) == prefix
end

function Utils.endsWith(s: string, suffix: string): boolean
	return s:sub(-#suffix) == suffix
end

-- ========== INSTANCIAS ==========
function Utils.safeDestroy(instance: Instance?)
	if instance and instance.Parent then
		instance:Destroy()
	end
end

function Utils.findFirstChildOfClass(parent: Instance, className: string): Instance?
	for _, child in ipairs(parent:GetChildren()) do
		if child:IsA(className) then
			return child
		end
	end
	return nil
end

-- ========== VALIDACIÓN ==========
function Utils.validatePlayer(player: Player?): boolean
	return player ~= nil and player.Parent ~= nil
end

function Utils.validateCharacter(character: Model?): boolean
	return character ~= nil and character.Parent ~= nil and character:FindFirstChild("Humanoid") ~= nil
end

function Utils.validateRootPart(rootPart: BasePart?): boolean
	return rootPart ~= nil and rootPart.Parent ~= nil
end

return Utils