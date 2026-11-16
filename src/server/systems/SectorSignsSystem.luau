--[[
	SectorSignsSystem - Textos flotantes para sectores (BillboardGui)
	Con fade-in/fade-out basado en distancia del jugador
]]

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- ========== CONFIGURACIÓN DE CARTLES ==========
export type SignConfig = {
	sectorId: number,
	position: Vector3,
	text: string,
	textColor: Color3,
	textSize: number,
	bgColor: Color3?,
	bgTransparency: number?,
	-- Nuevos params para fade por distancia
	fadeStartDistance: number?,  -- Donde empieza a aparecer (transparente)
	fadeEndDistance: number?,    -- Donde es 100% visible
}

local SIGN_CONFIGS: { SignConfig } = {
	{
		sectorId = 1,
		position = Vector3.new(0, 17, -177),
		text = "🏘️ BARRIO POBRE",
		textColor = Color3.fromRGB(104, 201, 71),
		textSize = 56,  -- Más grande para legibilidad a distancia
		bgColor = Color3.fromRGB(20, 20, 30),
		bgTransparency = 0.7,  -- Muy transparente
		fadeStartDistance = 180,  -- Empieza a verse desde lejos
		fadeEndDistance = 80,     -- Totalmente visible al acercarse
	},
	{
		sectorId = 2,
		position = Vector3.new(0, 17, -327),
		text = "🏪 AVENIDA COMERCIAL",
		textColor = Color3.fromRGB(44, 190, 177),
		textSize = 56,
		bgColor = Color3.fromRGB(20, 20, 30),
		bgTransparency = 0.7,
		fadeStartDistance = 180,
		fadeEndDistance = 80,
	},
	{
		sectorId = 3,
		position = Vector3.new(0, 17, -477),
		text = "🏦 CENTRO FINANCIERO",
		textColor = Color3.fromRGB(231, 151, 76),
		textSize = 56,
		bgColor = Color3.fromRGB(20, 20, 30),
		bgTransparency = 0.7,
		fadeStartDistance = 180,
		fadeEndDistance = 80,
	},
	{
		sectorId = 4,
		position = Vector3.new(0, 17, -627),
		text = "🔒 ALTA SEGURIDAD",
		textColor = Color3.fromRGB(157, 120, 220),
		textSize = 56,
		bgColor = Color3.fromRGB(20, 20, 30),
		bgTransparency = 0.7,
		fadeStartDistance = 180,
		fadeEndDistance = 80,
	},
}

-- ========== ESTADO ==========
local signAnchors: { [number]: Part } = {}
local signBillboards: { [number]: BillboardGui } = {}
local signBgFrames: { [number]: Frame } = {}
local signTextLabels: { [number]: TextLabel } = {}

-- ========== SISTEMA ==========
local SectorSignsSystem = {}

function SectorSignsSystem.Initialize()
	print("[SectorSignsSystem] Creando textos flotantes de sectores con fade por distancia...")

	local signsFolder = Instance.new("Folder")
	signsFolder.Name = "SectorSigns"
	signsFolder.Parent = Workspace

	for _, config in SIGN_CONFIGS do
		createSign(signsFolder, config)
	end

	-- Loop de actualización de distancia (cada frame, pero ligero)
	RunService.Heartbeat:Connect(updateSignsByDistance)

	print(`[SectorSignsSystem] {#SIGN_CONFIGS} textos creados con fade-in/out`)
end

function createSign(parent: Folder, config: SignConfig)
	-- Part invisible como ancla
	local anchor = Instance.new("Part")
	anchor.Name = `SignAnchor_Sector{config.sectorId}`
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = config.position
	anchor.Parent = parent

	-- BillboardGui - GRANDE para que se lea a distancia
	local billboard = Instance.new("BillboardGui")
	billboard.Name = `Sign_Sector{config.sectorId}`
	billboard.Adornee = anchor
	billboard.Size = UDim2.fromScale(14, 3)  -- Más ancho y alto
	billboard.StudsOffset = Vector3.new(0, 0, 0)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.MaxDistance = config.fadeStartDistance or 200
	billboard.Parent = anchor

	-- Frame de fondo (transparente con borde neón)
	local bgFrame = Instance.new("Frame")
	bgFrame.Name = "Background"
	bgFrame.Size = UDim2.fromScale(1, 1)
	bgFrame.BackgroundColor3 = config.bgColor or Color3.fromRGB(20, 20, 30)
	bgFrame.BackgroundTransparency = config.bgTransparency or 0.7
	bgFrame.BorderSizePixel = 0
	bgFrame.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = bgFrame

	-- Borde neón del color del sector
	local stroke = Instance.new("UIStroke")
	stroke.Color = config.textColor
	stroke.Thickness = 3
	stroke.Transparency = 0.2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = bgFrame

	-- TextLabel principal
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Text"
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = config.text
	textLabel.TextColor3 = config.textColor
	textLabel.TextSize = config.textSize
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextScaled = true
	textLabel.TextWrapped = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Center
	textLabel.TextYAlignment = Enum.TextYAlignment.Center
	-- Sombra/outline para legibilidad
	textLabel.TextStrokeTransparency = 0
	textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	textLabel.Parent = billboard

	-- Guardar referencias para update por distancia
	signAnchors[config.sectorId] = anchor
	signBillboards[config.sectorId] = billboard
	signBgFrames[config.sectorId] = bgFrame
	signTextLabels[config.sectorId] = textLabel

	-- Animación sutil de flotación
	task.spawn(function()
		local startY = config.position.Y
		while anchor.Parent do
			local t = os.clock() * 1.2
			local offset = math.sin(t) * 0.5
			anchor.Position = Vector3.new(config.position.X, startY + offset, config.position.Z)
			RunService.Heartbeat:Wait()
		end
	end)
end

-- Actualizar transparencia basada en distancia al jugador local
function updateSignsByDistance()
	-- En servidor, no hay jugador local. El fade se maneja en cliente.
	-- Esta función es para referencia, el fade real va en un LocalScript del cliente.
end

-- Función para que el cliente la use (se llama desde un LocalScript)
function SectorSignsSystem.GetSignData()
	local data = {}
	for _, config in SIGN_CONFIGS do
		data[config.sectorId] = {
			fadeStartDistance = config.fadeStartDistance,
			fadeEndDistance = config.fadeEndDistance,
			textColor = config.textColor,
		}
	end
	return data
end

function SectorSignsSystem.Update(dt: number)
	-- No necesita update en servidor
end

function SectorSignsSystem.SlowUpdate()
	-- No necesita slow update
end

return SectorSignsSystem
