--[[
	Configuración global del juego (Luau --!strict)
	Valores base, límites, progresión, economía
]]

--!strict

local GameConfig = {
	-- Velocidad
	MAX_SPEED = 100,
	BASE_SPEED = 16,
	SPEED_PER_LEVEL = 2,
	TRAINING_SECONDS_PER_LEVEL = 5,
	TRAINING_DISTANCE = 25,
	MAX_PROGRESS = 100,

	-- Shop/Tienda del jugador
	SHOP_MAX_LEVEL = 50,
	SHOP_BASE_NPC_SPAWN_RATE = 0.5, -- NPCs por segundo en nivel 1
	SHOP_BASE_MAX_CUSTOMERS = 3,
	SHOP_UPGRADE_COST_MULTIPLIER = 1.5,
	SHOP_COLLECT_COOLDOWN = 60, -- segundos entre recolecciones

	-- Cases
	FREE_CASE_COOLDOWN = 14400, -- 4 horas en segundos

	-- Daily Rewards (28 días = 1 ciclo)
	DAILY_REWARDS = {
		{ day = 1, money = 500, caseId = "CommonCase" },
		{ day = 2, money = 750 },
		{ day = 3, money = 1000 },
		{ day = 4, money = 1500, caseId = "CommonCase" },
		{ day = 5, money = 2000 },
		{ day = 6, money = 3000 },
		{ day = 7, money = 5000, caseId = "RareCase" }, -- Semana 1: case raro
		{ day = 8, money = 2500 },
		{ day = 9, money = 3000 },
		{ day = 10, money = 4000, caseId = "CommonCase" },
		{ day = 11, money = 5000 },
		{ day = 12, money = 6000 },
		{ day = 13, money = 7500, caseId = "RareCase" },
		{ day = 14, money = 10000, caseId = "EpicCase" }, -- Semana 2: case épico
		{ day = 15, money = 5000 },
		{ day = 16, money = 6000 },
		{ day = 17, money = 7500, caseId = "CommonCase" },
		{ day = 18, money = 9000 },
		{ day = 19, money = 11000 },
		{ day = 20, money = 13000, caseId = "RareCase" },
		{ day = 21, money = 15000, caseId = "LegendaryCase" }, -- Semana 3: case legendario
		{ day = 22, money = 8000 },
		{ day = 23, money = 10000 },
		{ day = 24, money = 12000, caseId = "CommonCase" },
		{ day = 25, money = 14000 },
		{ day = 26, money = 16000 },
		{ day = 27, money = 20000, caseId = "EpicCase" },
		{ day = 28, money = 30000, caseId = "DiamondCase" }, -- Día 28: case diamante
	},

	-- Leaderboards
	LEADERBOARD_UPDATE_INTERVAL = 60, -- segundos

	-- Anti-cheat tolerancias
	MAX_SPEED_TOLERANCE = 5, -- studs/s extra permitidos
	MAX_MONEY_PER_SECOND = 50000, -- límite ganancia por segundo
	MAX_MONEY_PER_TRANSACTION = 10000000, -- límite por transacción individual

	-- Inventario
	MAX_INVENTORY_STACK = 10000, -- máx unidades por item
	MAX_INVENTORY_UNIQUE_ITEMS = 200, -- máx items diferentes en inventario
	MAX_INVENTORY_TOTAL = 50000, -- máx unidades totales en inventario

	-- Test mode (guardar con false en producción)
	TEST_MODE = false,
}

return GameConfig
