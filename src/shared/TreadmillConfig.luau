--[[
	Configuración de Cintas de Correr (Luau --!strict)
	Temáticas, precios, stats, upgrades, minigame números en círculo
	Compatible con TreadmillSystem v3 (spawn por jugador, upgrade = velocidad, minigame círculo)
]]

--!strict

local TreadmillConfig = {
	-- ========== MODOS DE EJERCICIO (legacy, mantener compatibilidad) ==========
	exerciseModes = {
		walk = {
			name = "Caminar",
			baseXPPerSec = 8,
			speedMultiplier = 1.0,
			rhythmInterval = 3.0,
			perfectWindow = 0.8,
			goodWindow = 1.5,
			missPenalty = 2,
			maxDuration = 300,
			unlockLevel = 1,
			caloriesPerSec = 2,
		},
		run = {
			name = "Correr",
			baseXPPerSec = 15,
			speedMultiplier = 1.5,
			rhythmInterval = 2.0,
			perfectWindow = 0.6,
			goodWindow = 1.2,
			missPenalty = 5,
			maxDuration = 180,
			unlockLevel = 10,
			caloriesPerSec = 5,
		},
		sprint = {
			name = "Sprint",
			baseXPPerSec = 30,
			speedMultiplier = 2.5,
			rhythmInterval = 1.0,
			perfectWindow = 0.4,
			goodWindow = 0.8,
			missPenalty = 10,
			maxDuration = 60,
			unlockLevel = 25,
			caloriesPerSec = 12,
		},
		endurance = {
			name = "Resistencia",
			baseXPPerSec = 12,
			speedMultiplier = 1.2,
			rhythmInterval = 4.0,
			perfectWindow = 1.0,
			goodWindow = 2.0,
			missPenalty = 1,
			maxDuration = 600,
			unlockLevel = 40,
			caloriesPerSec = 4,
		},
		hiit = {
			name = "HIIT",
			baseXPPerSec = 25,
			speedMultiplier = 2.0,
			rhythmInterval = 1.5,
			perfectWindow = 0.5,
			goodWindow = 1.0,
			missPenalty = 8,
			maxDuration = 120,
			unlockLevel = 50,
			caloriesPerSec = 10,
		},
	},

	-- ========== CINTAS BASE (comprar/equipar) ==========
	treadmills = {
		{
			id = "treadmill_basic",
			name = "Cinta Básica",
			theme = "Gym",
			description = "Cinta estándar de gimnasio. Buena para principiantes.",
			price = 5000,
			requiredShopLevel = 1,
			baseSpeedBonus = 2,
			baseXpMultiplier = 1.0,
			beltColor = Color3.fromRGB(44, 190, 177),
			uiColor = Color3.fromRGB(100, 200, 180),
			particleEffect = "GymDust",
			modelAssetId = 0,
		},
		{
			id = "treadmill_runner",
			name = "Cinta de Corredor",
			theme = "Sport",
			description = "Diseñada para running. Mejor amortiguación.",
			price = 15000,
			requiredShopLevel = 3,
			baseSpeedBonus = 4,
			baseXpMultiplier = 1.25,
			beltColor = Color3.fromRGB(80, 200, 120),
			uiColor = Color3.fromRGB(100, 220, 150),
			particleEffect = "SpeedLines",
			modelAssetId = 0,
		},
		{
			id = "treadmill_neon",
			name = "Cinta Neon",
			theme = "Cyberpunk",
			description = "Estética futurista. Luces RGB reactivas.",
			price = 50000,
			requiredShopLevel = 5,
			baseSpeedBonus = 6,
			baseXpMultiplier = 1.5,
			beltColor = Color3.fromRGB(255, 0, 255),
			uiColor = Color3.fromRGB(255, 100, 255),
			particleEffect = "NeonGlow",
			modelAssetId = 0,
		},
		{
			id = "treadmill_nature",
			name = "Sendero Natural",
			theme = "Nature",
			description = "Simula correr al aire libre. Hojas y brisa.",
			price = 75000,
			requiredShopLevel = 8,
			baseSpeedBonus = 8,
			baseXpMultiplier = 1.75,
			beltColor = Color3.fromRGB(60, 180, 80),
			uiColor = Color3.fromRGB(100, 220, 120),
			particleEffect = "Leaves",
			modelAssetId = 0,
		},
		{
			id = "treadmill_space",
			name = "Gravedad Cero",
			theme = "Space",
			description = "Tecnología antigravedad. Sin impacto.",
			price = 150000,
			requiredShopLevel = 12,
			baseSpeedBonus = 10,
			baseXpMultiplier = 2.0,
			beltColor = Color3.fromRGB(100, 150, 255),
			uiColor = Color3.fromRGB(130, 180, 255),
			particleEffect = "Stars",
			modelAssetId = 0,
		},
		{
			id = "treadmill_luxury",
			name = "Cinta Dorada",
			theme = "Luxury",
			description = "Acabados en oro. XP y velocidad premium.",
			price = 500000,
			requiredShopLevel = 20,
			baseSpeedBonus = 14,
			baseXpMultiplier = 2.5,
			beltColor = Color3.fromRGB(255, 215, 0),
			uiColor = Color3.fromRGB(255, 230, 80),
			particleEffect = "GoldSparkles",
			modelAssetId = 0,
		},
		{
			id = "treadmill_void",
			name = "Abismo Infinito",
			theme = "Void",
			description = "Energía del vacío. Para atletas élite.",
			price = 1500000,
			requiredShopLevel = 30,
			baseSpeedBonus = 20,
			baseXpMultiplier = 3.0,
			beltColor = Color3.fromRGB(80, 0, 120),
			uiColor = Color3.fromRGB(150, 80, 200),
			particleEffect = "VoidParticles",
			modelAssetId = 0,
		},
		{
			id = "treadmill_omega",
			name = "Cinta Omega",
			theme = "Transcendent",
			description = "La cinta definitiva. Rompe límites.",
			price = 5000000,
			requiredShopLevel = 45,
			baseSpeedBonus = 30,
			baseXpMultiplier = 5.0,
			beltColor = Color3.fromRGB(255, 255, 255),
			uiColor = Color3.fromRGB(255, 255, 255),
			particleEffect = "OmegaAura",
			modelAssetId = 0,
		},
	},

	-- ========== SISTEMA DE UPGRADES (nuevo v3) ==========
	-- Cada nivel de upgrade da +speedBonus permanente al jugador
	upgradeSystem = {
		maxLevel = 20,
		baseCost = 1000,
		costMultiplier = 1.6, -- coste escala exponencial
		speedPerLevel = 1.5, -- +1.5 velocidad base por nivel
		xpMultiplierPerLevel = 0.05, -- +5% XP por nivel
		-- Coste nivel N = baseCost * costMultiplier^(N-1)
		-- Nivel 1: 1,000 | Nivel 5: ~6,553 | Nivel 10: ~42,998 | Nivel 20: ~1,152,921
	},

	-- ========== MINIGAME NÚMEROS EN CÍRCULO (nuevo v3) ==========
	numberCircleMinigame = {
		-- Configuración general
		enabled = true,
		numbersCount = 8, -- cuántos números en el círculo (1-8)
		circleRadius = 120, -- pixels en UI
		-- Tiempo
		numberDisplayTime = 1.2, -- segundos que cada número está visible
		sequenceLength = 5, -- cuántos números por ronda
		roundsPerSession = 10, -- rondas totales
		restBetweenRounds = 1.5, -- segundos descanso
		-- Recompensas
		speedGainPerCorrect = 0.5, -- +0.5 velocidad base por acierto
		speedGainPerfectBonus = 0.3, -- extra si acierta toda la secuencia
		xpPerCorrect = 10,
		xpPerfectBonus = 25,
		-- Penalización
		missPenaltySpeed = 0, -- no quita velocidad, solo no gana
		missPenaltyXP = -5,
		-- Visual
		highlightColor = Color3.fromRGB(100, 255, 150), -- verde al acertar
		errorColor = Color3.fromRGB(255, 100, 100), -- rojo al fallar
		idleColor = Color3.fromRGB(200, 200, 200), -- gris inactivo
		activeColor = Color3.fromRGB(100, 200, 255), -- azul activo
		-- Sonidos (placeholders)
		correctSound = "rbxassetid://6895079860",
		perfectSound = "rbxassetid://6895079861",
		wrongSound = "rbxassetid://6895079863",
		numberAppearSound = "rbxassetid://6895079864",
	},

	-- ========== ANIMACIÓN DE ENTRADA ==========
	entryAnimation = {
		enabled = true,
		duration = 2.5, -- segundos
		animationId = "rbxassetid://507777826", -- Walk animation como placeholder
		easingStyle = Enum.EasingStyle.Quad,
		easingDirection = Enum.EasingDirection.Out,
		-- Posición relativa a la caminadora
		mountOffset = CFrame.new(0, 0, -3), -- detrás de la cinta
		dismountOffset = CFrame.new(0, 0, 3), -- adelante al bajar
	},

	-- ========== VISUAL GLOBAL ==========
	rhythmGlobal = {
		perfectColor = Color3.fromRGB(255, 255, 100),
		goodColor = Color3.fromRGB(100, 255, 150),
		missColor = Color3.fromRGB(255, 100, 100),
		perfectEffect = "PerfectBurst",
		goodEffect = "GoodPop",
		missEffect = "MissShrink",
		perfectSound = "rbxassetid://6895079861",
		goodSound = "rbxassetid://6895079860",
		missSound = "rbxassetid://6895079863",
		beatSound = "rbxassetid://6895079864",
		beatIndicatorSize = UDim2.fromOffset(60, 60),
		streakThresholds = { 3, 5, 10, 20, 50 },
		streakColors = {
			Color3.fromRGB(100, 255, 150),
			Color3.fromRGB(100, 200, 255),
			Color3.fromRGB(200, 150, 255),
			Color3.fromRGB(255, 200, 100),
			Color3.fromRGB(255, 100, 255),
		},
	},

	speedProgression = {
		baseXpPerSecond = 10,
		speedLevelMultiplier = 0.05,
		maxXpPerSession = 10000,
		defaultSessionDuration = 300,
	},

	achievements = {
		{
			id = "first_steps",
			name = "Primeros Pasos",
			desc = "Completa tu primera sesión",
			reward = { money = 1000, xp = 100 },
		},
		{
			id = "marathon_runner",
			name = "Maratonista",
			desc = "Corre 42km totales",
			reward = { money = 50000, xp = 5000 },
		},
		{
			id = "speed_demon",
			name = "Demonio de la Velocidad",
			desc = "Alcanza nivel 50 de velocidad",
			reward = { money = 100000, treadmill = "treadmill_neon" },
		},
		{
			id = "perfect_rhythm",
			name = "Ritmo Perfecto",
			desc = "Consigue 50 perfectos en una sesión",
			reward = { money = 25000, xp = 2500 },
		},
		{
			id = "omega_owner",
			name = "Dueño Omega",
			desc = "Compra la Cinta Omega",
			reward = { money = 500000, xp = 50000 },
		},
		-- Nuevos logros v3
		{
			id = "upgrade_master",
			name = "Maestro de Upgrades",
			desc = "Llega al nivel 20 en una cinta",
			reward = { money = 100000, xp = 10000 },
		},
		{
			id = "circle_master",
			name = "Círculo Perfecto",
			desc = "Completa 10 rondas perfectas en una sesión",
			reward = { money = 50000, xp = 5000 },
		},
	},
}

return TreadmillConfig
