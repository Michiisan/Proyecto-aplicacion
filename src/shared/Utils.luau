-- Utils.luau - Funciones utilitarias compartidas
-- Funciones puras sin efectos secundarios para facilitar testing

local Utils = {}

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

function Utils.distance(a: Vector3, b: Vector3): number
	return (a - b).Magnitude
end

function Utils.distance2D(a: Vector3, b: Vector3): number
	return Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude
end

function Utils.randomInRange(min: number, max: number): number
	return math.random() * (max - min) + min
end

function Utils.randomVector3(xRange: { number }, y: number, zRange: { number }): Vector3
	return Vector3.new(
		Utils.randomInRange(xRange[1], xRange[2]),
		y,
		Utils.randomInRange(zRange[1], zRange[2])
	)
end

-- ========== CFRAME ==========
function Utils.lookAt(from: Vector3, to: Vector3): CFrame
	return CFrame.lookAt(from, to)
end

function Utils.moveTowards(current: Vector3, target: Vector3, maxDistance: number): Vector3
	local direction = (target - current)
	local distance = direction.Magnitude
	if distance <= maxDistance then
		return target
	end
	return current + direction.Unit * maxDistance
end

-- ========== INSTANCIAS ==========
function Utils.createPart(properties: { [string]: any }): Part
	local part = Instance.new("Part")
	for key, value in pairs(properties) do
		part[key] = value
	end
	return part
end

function Utils.createInstance(className: string, properties: { [string]: any }, parent: Instance?): Instance
	local instance = Instance.new(className)
	for key, value in pairs(properties) do
		instance[key] = value
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

function Utils.safeDestroy(instance: Instance?): ()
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

-- ========== ATRIBUTOS ==========
function Utils.getAttribute(instance: Instance, name: string, default: any): any
	local value = instance:GetAttribute(name)
	return value ~= nil and value or default
end

function Utils.setAttributes(instance: Instance, attributes: { [string]: any }): ()
	for name, value in pairs(attributes) do
		instance:SetAttribute(name, value)
	end
end

-- ========== TWEEN ==========
function Utils.createTween(instance: Instance, tweenInfo: TweenInfo, properties: { [string]: any }): Tween
	local TweenService = game:GetService("TweenService")
	return TweenService:Create(instance, tweenInfo, properties)
end

function Utils.playTween(tween: Tween): ()
	tween:Play()
	return tween
end

function Utils.tweenLoop(instance: Instance, tweenInfo: TweenInfo, properties: { [string]: any }): Tween
	local tween = Utils.createTween(instance, tweenInfo, properties)
	tween.Completed:Connect(function()
		if tween.PlaybackState == Enum.PlaybackState.Completed then
			tween:Play()
		end
	end)
	tween:Play()
	return tween
end

-- ========== STRING ==========
function Utils.format(template: string, ...: any): string
	return string.format(template, ...)
end

function Utils.truncate(str: string, maxLength: number): string
	if #str <= maxLength then return str end
	return str:sub(1, maxLength - 3) .. "..."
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

function Utils.filter<T>(t: { T }, predicate: (T) -> boolean): { T }
	local result = {}
	for _, v in ipairs(t) do
		if predicate(v) then
			table.insert(result, v)
		end
	end
	return result
end

function Utils.map<T, U>(t: { T }, transform: (T) -> U): { U }
	local result = {}
	for _, v in ipairs(t) do
		table.insert(result, transform(v))
	end
	return result
end

function Utils.any<T>(t: { T }, predicate: (T) -> boolean): boolean
	for _, v in ipairs(t) do
		if predicate(v) then return true end
	end
	return false
end

function Utils.all<T>(t: { T }, predicate: (T) -> boolean): boolean
	for _, v in ipairs(t) do
		if not predicate(v) then return false end
	end
	return true
end

-- ========== VALIDACIÓN ==========
function Utils.validatePlayer(player: Player?): boolean
	return player ~= nil and player.Parent ~= nil
end

function Utils.validateCharacter(character: Model?): boolean
	return character ~= nil and character.Parent ~= nil and character:FindFirstChild("Humanoid") ~= nil
end

function Utils.validateRootPart(rootPart: Part?): boolean
	return rootPart ~= nil and rootPart.Parent ~= nil
end

-- ========== TIEMPO ==========
function Utils.wait(seconds: number): ()
	task.wait(seconds)
end

function Utils.spawn(fn: () -> ()): thread
	return task.spawn(fn)
end

function Utils.delay(seconds: number, fn: () -> ()): thread
	return task.delay(seconds, fn)
end

-- ========== DEBUG ==========
function Utils.debugPrint(tag: string, ...: any)
	if game:GetService("RunService"):IsStudio() then
		print(`[{tag}]`, ...)
	end
end

function Utils.warnPrint(tag: string, ...: any)
	warn(`[{tag}]`, ...)
end

-- ========== COLORS ==========
function Utils.hexToColor3(hex: string): Color3
	hex = hex:gsub("#", "")
	local r = tonumber(hex:sub(1, 2), 16) / 255
	local g = tonumber(hex:sub(3, 4), 16) / 255
	local b = tonumber(hex:sub(5, 6), 16) / 255
	return Color3.new(r, g, b)
end

function Utils.color3ToHex(color: Color3): string
	return string.format("#%02X%02X%02X",
		math.floor(color.R * 255),
		math.floor(color.G * 255),
		math.floor(color.B * 255)
	)
end

return Utils