-- GameModes.luau - Configuraciones predefinidas para diferentes modos de juego
-- Demuestra la flexibilidad del sistema de configuración centralizado

local GameModes = {}

-- ========== MODO CLÁSICO (Balanceado) ==========
GameModes.Classic = {
	name = "Clásico",
	description = "Experiencia balanceada original",

	General = {
		MAX_SPEED = 60,
		TRAINING_SECONDS_PER_LEVEL = 5,
		TRAINING_DISTANCE = 20,
	},

	Training = {
		SPEED_GAIN_PER_LEVEL = 2,
		PROGRESS_RATE = 10,
	},

	Sectors = {
		{ name = "SECTOR 1 - BARRIO", startZ = -102, endZ = -252, side = -1, color = Color3.fromRGB(104, 201, 71), requiredSpeed = 16, policeSpeed = 20, patrolSpeed = 9, patrolCount = 2, reward = 100 },
		{ name = "SECTOR 2 - AVENIDA", startZ = -252, endZ = -402, side = 1, color = Color3.fromRGB(44, 190, 177), requiredSpeed = 24, policeSpeed = 28, patrolSpeed = 11, patrolCount = 3, reward = 250 },
		{ name = "SECTOR 3 - CENTRO", startZ = -402, endZ = -552, side = -1, color = Color3.fromRGB(231, 151, 76), requiredSpeed = 32, policeSpeed = 36, patrolSpeed = 13, patrolCount = 4, reward = 500 },
		{ name = "SECTOR 4 - ALTA SEGURIDAD", startZ = -552, endZ = -702, side = 1, color = Color3.fromRGB(157, 120, 220), requiredSpeed = 40, policeSpeed = 44, patrolSpeed = 15, patrolCount = 5, reward = 1000 },
	},
}

-- ========== MODO SPEEDRUN (Progresión rápida) ==========
GameModes.Speedrun = {
	name = "Speedrun",
	description = "Progresión rápida para partidas cortas",

	General = {
		MAX_SPEED = 100,
		TRAINING_SECONDS_PER_LEVEL = 2,
		TRAINING_DISTANCE = 30,
	},

	Training = {
		SPEED_GAIN_PER_LEVEL = 5,
		PROGRESS_RATE = 25,
	},

	Sectors = {
		{ name = "SECTOR 1", startZ = -102, endZ = -200, side = -1, color = Color3.fromRGB(104, 201, 71), requiredSpeed = 20, policeSpeed = 25, patrolSpeed = 12, patrolCount = 1, reward = 500 },
		{ name = "SECTOR 2", startZ = -200, endZ = -350, side = 1, color = Color3.fromRGB(44, 190, 177), requiredSpeed = 35, policeSpeed = 40, patrolSpeed = 15, patrolCount = 2, reward = 1500 },
		{ name = "SECTOR 3", startZ = -350, endZ = -500, side = -1, color = Color3.fromRGB(231, 151, 76), requiredSpeed = 50, policeSpeed = 55, patrolSpeed = 18, patrolCount = 2, reward = 3000 },
		{ name = "SECTOR 4", startZ = -500, endZ = -650, side = 1, color = Color3.fromRGB(157, 120, 220), requiredSpeed = 70, policeSpeed = 75, patrolSpeed = 22, patrolCount = 3, reward = 5000 },
	},
}

-- ========== MODO HARDCORE (Desafiante) ==========
GameModes.Hardcore = {
	name = "Hardcore",
	description = "Policías más rápidos, menos recompensas, entrenamiento lento",

	General = {
		MAX_SPEED = 50,
		TRAINING_SECONDS_PER_LEVEL = 10,
		TRAINING_DISTANCE = 15,
	},

	Training = {
		SPEED_GAIN_PER_LEVEL = 1,
		PROGRESS_RATE = 5,
	},

	Sectors = {
		{ name = "SECTOR 1 - BARRIO", startZ = -102, endZ = -252, side = -1, color = Color3.fromRGB(104, 201, 71), requiredSpeed = 18, policeSpeed = 22, patrolSpeed = 10, patrolCount = 3, reward = 50 },
		{ name = "SECTOR 2 - AVENIDA", startZ = -252, endZ = -402, side = 1, color = Color3.fromRGB(44, 190, 177), requiredSpeed = 26, policeSpeed = 32, patrolSpeed = 13, patrolCount = 4, reward = 150 },
		{ name = "SECTOR 3 - CENTRO", startZ = -402, endZ = -552, side = -1, color = Color3.fromRGB(231, 151, 76), requiredSpeed = 34, policeSpeed = 40, patrolSpeed = 15, patrolCount = 5, reward = 300 },
		{ name = "SECTOR 4 - ALTA SEGURIDAD", startZ = -552, endZ = -702, side = 1, color = Color3.fromRGB(157, 120, 220), requiredSpeed = 42, policeSpeed = 48, patrolSpeed = 18, patrolCount = 6, reward = 600 },
	},
}

-- ========== MODO SANDBOX (Sin límites) ==========
GameModes.Sandbox = {
	name = "Sandbox",
	description = "Sin límites de velocidad, sin policía, para testing",

	General = {
		MAX_SPEED = 200,
		TRAINING_SECONDS_PER_LEVEL = 1,
		TRAINING_DISTANCE = 100,
	},

	Training = {
		SPEED_GAIN_PER_LEVEL = 10,
		PROGRESS_RATE = 50,
	},

	Sectors = {
		{ name = "ZONA LIBRE 1", startZ = -102, endZ = -300, side = -1, color = Color3.fromRGB(104, 201, 71), requiredSpeed = 1, policeSpeed = 0, patrolSpeed = 0, patrolCount = 0, reward = 1000 },
		{ name = "ZONA LIBRE 2", startZ = -300, endZ = -500, side = 1, color = Color3.fromRGB(44, 190, 177), requiredSpeed = 1, policeSpeed = 0, patrolSpeed = 0, patrolCount = 0, reward = 2000 },
		{ name = "ZONA LIBRE 3", startZ = -500, endZ = -700, side = -1, color = Color3.fromRGB(231, 151, 76), requiredSpeed = 1, policeSpeed = 0, patrolSpeed = 0, patrolCount = 0, reward = 5000 },
		{ name = "ZONA LIBRE 4", startZ = -700, endZ = -900, side = 1, color = Color3.fromRGB(157, 120, 220), requiredSpeed = 1, policeSpeed = 0, patrolSpeed = 0, patrolCount = 0, reward = 10000 },
	},
}

-- ========== APLICADOR DE MODO ==========
function GameModes.apply(modeName: string): boolean
	local mode = GameModes[modeName]
	if not mode then
		warn("[GameModes] Modo no encontrado: " .. modeName)
		return false
	end

	-- Nota: En implementación real, esto requeriría recargar Config
	-- o usar un sistema de configuración dinámica
	print("[GameModes] Modo '" .. mode.name .. "' seleccionado: " .. mode.description)
	print("[GameModes] Reinicia el servidor para aplicar cambios completos")

	return true
end

function GameModes.getAvailableModes(): { string }
	local modes = {}
	for name, _ in pairs(GameModes) do
		if type(_) == "table" and _.name then
			table.insert(modes, name)
		end
	end
	return modes
end

return GameModes