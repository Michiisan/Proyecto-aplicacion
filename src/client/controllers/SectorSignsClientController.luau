--[[
	SectorSignsClientController - Maneja fade-in/out de carteles de sectores
	basedo en distancia del jugador local
]]

--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SectorSignsClientController = {}

-- Configuración de fade por sector (se sincroniza desde servidor)
type SectorSignFadeConfig = {
	fadeStartDistance: number,
	fadeEndDistance: number,
	textColor: Color3,
}

local sectorFadeConfigs: { [number]: SectorSignFadeConfig } = {}
local signBillboards: { [number]: BillboardGui } = {}
local signBgFrames: { [number]: Frame } = {}
local signTextLabels: { [number]: TextLabel } = {}
local isInitialized = false

-- Inicializar controlador
function SectorSignsClientController.Initialize()
	print("[SectorSignsClientController] Inicializando...")

	-- Esperar a que existan los carteles en Workspace
	local signsFolder = Workspace:WaitForChild("SectorSigns", 10)
	if not signsFolder then
		warn("[SectorSignsClientController] No se encontró SectorSigns folder")
		return
	end

	-- Recopilar billboards existentes
	for _, child in ipairs(signsFolder:GetChildren()) do
		if child:IsA("Part") and child.Name:match("SignAnchor_Sector") then
			local billboard = child:FindFirstChildOfClass("BillboardGui")
			if billboard then
				local sectorId = tonumber(child.Name:match("Sector(%d+)"))
				if sectorId then
					signBillboards[sectorId] = billboard
					local bgFrame = billboard:FindFirstChild("Background")
					if bgFrame and bgFrame:IsA("Frame") then
						signBgFrames[sectorId] = bgFrame
					end
					local textLabel = billboard:FindFirstChild("Text")
					if textLabel and textLabel:IsA("TextLabel") then
						signTextLabels[sectorId] = textLabel
					end
				end
			end
		end
	end

	-- Configuración por defecto (fallback si no hay datos del servidor)
	for sectorId = 1, 4 do
		if not sectorFadeConfigs[sectorId] then
			sectorFadeConfigs[sectorId] = {
				fadeStartDistance = 180,
				fadeEndDistance = 80,
				textColor = Color3.fromRGB(255, 255, 255),
			}
		end
	end

	-- Loop de actualización por distancia (cada frame)
	RunService.Heartbeat:Connect(updateFadeByDistance)

	isInitialized = true
	print("[SectorSignsClientController] Listo - Fade por distancia activado")
end

-- Actualizar transparencia de todos los carteles basada en distancia al jugador
function updateFadeByDistance()
	local player = Players.LocalPlayer
	if not player then return end

	local character = player.Character
	if not character then return end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local playerPos = hrp.Position

	for sectorId, billboard in pairs(signBillboards) do
		local anchor = billboard.Adornee
		if not anchor or not anchor:IsA("BasePart") then continue end

		local signPos = anchor.Position
		-- Distancia solo en XZ (ignorar Y para que funcione mejor en corredores)
		local dx = playerPos.X - signPos.X
		local dz = playerPos.Z - signPos.Z
		local distance = math.sqrt(dx * dx + dz * dz)

		local config = sectorFadeConfigs[sectorId]
		local fadeStart = config.fadeStartDistance
		local fadeEnd = config.fadeEndDistance

		-- Calcular alpha (0 = invisible, 1 = visible)
		local alpha = 0
		if distance <= fadeEnd then
			alpha = 1  -- Totalmente visible
		elseif distance >= fadeStart then
			alpha = 0  -- Invisible
		else
			-- Interpolación suave (ease out)
			local t = (distance - fadeEnd) / (fadeStart - fadeEnd)
			alpha = 1 - t * t * (3 - 2 * t)  -- Smoothstep
		end

		-- Aplicar transparencia al billboard (afecta todo el GUI)
		billboard.Transparency = 1 - alpha

		-- También ajustar frame de fondo si existe
		local bgFrame = signBgFrames[sectorId]
		if bgFrame then
			-- Frame más transparente que el texto
			bgFrame.BackgroundTransparency = 0.7 + (0.3 * (1 - alpha))
			local stroke = bgFrame:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Transparency = 0.2 + (0.8 * (1 - alpha))
			end
		end

		-- Texto con stroke para legibilidad
		local textLabel = signTextLabels[sectorId]
		if textLabel then
			textLabel.TextTransparency = 1 - alpha
			textLabel.TextStrokeTransparency = 1 - (alpha * 0.8)
		end
	end
end

-- Función para recibir configuración del servidor (si se usa RemoteEvent)
function SectorSignsClientController.SetFadeConfig(sectorId: number, config: SectorSignFadeConfig)
	sectorFadeConfigs[sectorId] = config
end

function SectorSignsClientController.Update(dt: number)
	-- Se maneja en Heartbeat
end

return SectorSignsClientController