--[[
	Configuración de Cases / Ruleta CS2 (Luau --!strict)
	Estilo Counter-Strike 2: cases con loot tables, probabilidades, animación rodillo
]]

--!strict

local Types = require(script.Parent.Types)
local ProductsConfig = require(script.Parent.ProductsConfig)

local CaseConfig = {
	-- ========== CASES DISPONIBLES ==========
	cases = {
		-- FREE CASE (Cooldown 4 horas) - MODO TEST: cooldown = 0
		{
			id = "FreeCase",
			name = "Caja Gratuita [TEST]",
			description = "⚡ MODO TEST: Sin cooldown. Botín básico pero gratis.",
			price = 0,
			currency = "Money",
			cooldown = 0, -- TEST: era 14400 (4 horas)
			lootTable = {
				-- Productos base del Barrio Pobre
				{ productId = "coquinipaulini", rarity = "Common", weight = 300, isEvolved = false },
				{ productId = "laystinguini", rarity = "Common", weight = 250, isEvolved = false },
				{ productId = "panbimbochito", rarity = "Uncommon", weight = 150, isEvolved = false },
				{ productId = "chocorramos", rarity = "Rare", weight = 50, isEvolved = false },
				-- Chance muy baja de evolucionado
				{
					productId = "coquinipaulini_quantum",
					rarity = "Epic",
					weight = 3,
					isEvolved = true,
					evolvedName = "Coquinipaulini Cuántico",
				},
				{
					productId = "laystinguini_infinito",
					rarity = "Epic",
					weight = 2,
					isEvolved = true,
					evolvedName = "Laystinguini Infinito",
				},
			},
			animationDuration = 1.5, -- TEST: era 3.0
			rarityGlow = {
				Common = Color3.fromRGB(180, 180, 180),
				Uncommon = Color3.fromRGB(80, 200, 80),
				Rare = Color3.fromRGB(80, 150, 255),
				Epic = Color3.fromRGB(180, 80, 255),
				Legendary = Color3.fromRGB(255, 200, 40),
				Diamond = Color3.fromRGB(100, 255, 255),
			},
		},

		-- COMMON CASE (Barato)
		{
			id = "CommonCase",
			name = "Caja Común",
			description = "Productos del Barrio Pobre y Avenida. Buena para empezar.",
			price = 1000,
			currency = "Money",
			cooldown = 0,
			lootTable = {
				-- Barrio Pobre
				{ productId = "coquinipaulini", rarity = "Common", weight = 200, isEvolved = false },
				{ productId = "laystinguini", rarity = "Common", weight = 180, isEvolved = false },
				{ productId = "panbimbochito", rarity = "Uncommon", weight = 120, isEvolved = false },
				{ productId = "chocorramos", rarity = "Rare", weight = 60, isEvolved = false },
				{ productId = "doritos_diamantinos", rarity = "Diamond", weight = 2, isEvolved = false },
				-- Avenida
				{ productId = "fernetinipaulini", rarity = "Common", weight = 100, isEvolved = false },
				{ productId = "cheetostiguini", rarity = "Common", weight = 90, isEvolved = false },
				{ productId = "oreolucion", rarity = "Uncommon", weight = 60, isEvolved = false },
				{ productId = "nutellita_dorada", rarity = "Rare", weight = 30, isEvolved = false },
				{ productId = "kitkat_kryptonita", rarity = "Diamond", weight = 1, isEvolved = false },
				-- Evolucionados (baja prob)
				{
					productId = "coquinipaulini_quantum",
					rarity = "Epic",
					weight = 5,
					isEvolved = true,
					evolvedName = "Coquinipaulini Cuántico",
				},
				{
					productId = "fernet_legendario",
					rarity = "Epic",
					weight = 4,
					isEvolved = true,
					evolvedName = "Fernet Legendario",
				},
			},
			animationDuration = 4.0,
			rarityGlow = {
				Common = Color3.fromRGB(180, 180, 180),
				Uncommon = Color3.fromRGB(80, 200, 80),
				Rare = Color3.fromRGB(80, 150, 255),
				Epic = Color3.fromRGB(180, 80, 255),
				Legendary = Color3.fromRGB(255, 200, 40),
				Diamond = Color3.fromRGB(100, 255, 255),
			},
		},

		-- RARE CASE (Medio)
		{
			id = "RareCase",
			name = "Caja Rara",
			description = "Productos del Centro Financiero. Mejores probabilidades de épicos.",
			price = 5000,
			currency = "Money",
			cooldown = 0,
			lootTable = {
				-- Centro
				{ productId = "starbucks_frappucchino", rarity = "Common", weight = 150, isEvolved = false },
				{ productId = "haagen_dazs_diamante", rarity = "Common", weight = 130, isEvolved = false },
				{ productId = "macarons_milenarios", rarity = "Uncommon", weight = 100, isEvolved = false },
				{ productId = "caviar_de_bolsillo", rarity = "Rare", weight = 60, isEvolved = false },
				{ productId = "trufa_negra_legendaria", rarity = "Diamond", weight = 3, isEvolved = false },
				-- Evolucionados Centro (mejor rate)
				{
					productId = "frappuccino_galactico",
					rarity = "Epic",
					weight = 15,
					isEvolved = true,
					evolvedName = "Frappuccino Galáctico",
				},
				{
					productId = "haagen_dazs_estelar",
					rarity = "Epic",
					weight = 12,
					isEvolved = true,
					evolvedName = "Häagen-Dazs Estelar",
				},
				{
					productId = "macarons_eternos",
					rarity = "Epic",
					weight = 12,
					isEvolved = true,
					evolvedName = "Macarons Eternos",
				},
				{
					productId = "caviar_imperial",
					rarity = "Epic",
					weight = 10,
					isEvolved = true,
					evolvedName = "Caviar Imperial",
				},
				{
					productId = "trufa_negra_omega",
					rarity = "Legendary",
					weight = 5,
					isEvolved = true,
					evolvedName = "Trfa Negra Omega",
				},
			},
			animationDuration = 5.0,
			rarityGlow = {
				Common = Color3.fromRGB(180, 180, 180),
				Uncommon = Color3.fromRGB(80, 200, 80),
				Rare = Color3.fromRGB(80, 150, 255),
				Epic = Color3.fromRGB(180, 80, 255),
				Legendary = Color3.fromRGB(255, 200, 40),
				Diamond = Color3.fromRGB(100, 255, 255),
			},
		},

		-- EPIC CASE (Caro)
		{
			id = "EpicCase",
			name = "Caja Épica",
			description = "Alta seguridad + Centro. Probabilidad legendaria decente.",
			price = 20000,
			currency = "Money",
			cooldown = 0,
			lootTable = {
				-- Alta Seguridad
				{ productId = "rolex_falso_pero_bonito", rarity = "Common", weight = 100, isEvolved = false },
				{ productId = "iphone_15_pro_max_plus_ultra", rarity = "Common", weight = 90, isEvolved = false },
				{ productId = "bolso_hermes_falso", rarity = "Uncommon", weight = 70, isEvolved = false },
				{ productId = "crypto_cartera_fria", rarity = "Rare", weight = 40, isEvolved = false },
				{ productId = "diamante_rosa_argyle", rarity = "Diamond", weight = 5, isEvolved = false },
				-- Evolucionados Alta Seguridad
				{
					productId = "rolex_tiempo_real",
					rarity = "Epic",
					weight = 20,
					isEvolved = true,
					evolvedName = "Rolex Tiempo Real",
				},
				{
					productId = "iphone_quantum",
					rarity = "Epic",
					weight = 18,
					isEvolved = true,
					evolvedName = "iPhone Cuántico",
				},
				{
					productId = "bolso_birkin_real",
					rarity = "Epic",
					weight = 15,
					isEvolved = true,
					evolvedName = "Birkin Real (Robado)",
				},
				{
					productId = "cartera_satoshi",
					rarity = "Epic",
					weight = 12,
					isEvolved = true,
					evolvedName = "Cartera de Satoshi",
				},
				{
					productId = "rolex_eternidad",
					rarity = "Legendary",
					weight = 8,
					isEvolved = true,
					evolvedName = "Rolex Eternidad",
				},
				{
					productId = "iphone_dios",
					rarity = "Legendary",
					weight = 6,
					isEvolved = true,
					evolvedName = "iPhone de Dios",
				},
				{
					productId = "bolso_dimensiones",
					rarity = "Legendary",
					weight = 5,
					isEvolved = true,
					evolvedName = "Bolso de Dimensiones",
				},
				{
					productId = "cartera_genesis",
					rarity = "Legendary",
					weight = 4,
					isEvolved = true,
					evolvedName = "Cartera Génesis",
				},
			},
			animationDuration = 6.0,
			rarityGlow = {
				Common = Color3.fromRGB(180, 180, 180),
				Uncommon = Color3.fromRGB(80, 200, 80),
				Rare = Color3.fromRGB(80, 150, 255),
				Epic = Color3.fromRGB(180, 80, 255),
				Legendary = Color3.fromRGB(255, 200, 40),
				Diamond = Color3.fromRGB(100, 255, 255),
			},
		},

		-- LEGENDARY CASE (Muy caro, Gems)
		{
			id = "LegendaryCase",
			name = "Caja Legendaria",
			description = "Solo productos evolucionados. Garantizado Épico o mejor.",
			price = 500,
			currency = "Gems",
			cooldown = 0,
			lootTable = {
				-- Pool solo de evolucionados de todos los sectores
				-- Épicos
				{
					productId = "coquinipaulini_quantum",
					rarity = "Epic",
					weight = 50,
					isEvolved = true,
					evolvedName = "Coquinipaulini Cuántico",
				},
				{
					productId = "laystinguini_infinito",
					rarity = "Epic",
					weight = 45,
					isEvolved = true,
					evolvedName = "Laystinguini Infinito",
				},
				{
					productId = "panbimbochito_eterno",
					rarity = "Epic",
					weight = 40,
					isEvolved = true,
					evolvedName = "Pan Bimbochito Eterno",
				},
				{
					productId = "chocorramos_dioses",
					rarity = "Epic",
					weight = 35,
					isEvolved = true,
					evolvedName = "Chocorramos de los Dioses",
				},
				{
					productId = "fernet_legendario",
					rarity = "Epic",
					weight = 40,
					isEvolved = true,
					evolvedName = "Fernet Legendario",
				},
				{
					productId = "cheetostiguini_cosmico",
					rarity = "Epic",
					weight = 38,
					isEvolved = true,
					evolvedName = "Cheetostiguini Cósmico",
				},
				{
					productId = "oreolucion_suprema",
					rarity = "Epic",
					weight = 35,
					isEvolved = true,
					evolvedName = "Oreolución Suprema",
				},
				{
					productId = "nutella_universal",
					rarity = "Epic",
					weight = 30,
					isEvolved = true,
					evolvedName = "Nutella Universal",
				},
				{
					productId = "frappuccino_galactico",
					rarity = "Epic",
					weight = 35,
					isEvolved = true,
					evolvedName = "Frappuccino Galáctico",
				},
				{
					productId = "haagen_dazs_estelar",
					rarity = "Epic",
					weight = 32,
					isEvolved = true,
					evolvedName = "Häagen-Dazs Estelar",
				},
				{
					productId = "macarons_eternos",
					rarity = "Epic",
					weight = 30,
					isEvolved = true,
					evolvedName = "Macarons Eternos",
				},
				{
					productId = "caviar_imperial",
					rarity = "Epic",
					weight = 25,
					isEvolved = true,
					evolvedName = "Caviar Imperial",
				},
				{
					productId = "rolex_tiempo_real",
					rarity = "Epic",
					weight = 30,
					isEvolved = true,
					evolvedName = "Rolex Tiempo Real",
				},
				{
					productId = "iphone_quantum",
					rarity = "Epic",
					weight = 28,
					isEvolved = true,
					evolvedName = "iPhone Cuántico",
				},
				{
					productId = "bolso_birkin_real",
					rarity = "Epic",
					weight = 25,
					isEvolved = true,
					evolvedName = "Birkin Real (Robado)",
				},
				{
					productId = "cartera_satoshi",
					rarity = "Epic",
					weight = 22,
					isEvolved = true,
					evolvedName = "Cartera de Satoshi",
				},
				-- Legendarios
				{
					productId = "coquinipaulini_divina",
					rarity = "Legendary",
					weight = 15,
					isEvolved = true,
					evolvedName = "Coquinipaulini Divina",
				},
				{
					productId = "laystinguini_dorada",
					rarity = "Legendary",
					weight = 12,
					isEvolved = true,
					evolvedName = "Laystinguini Dorada",
				},
				{
					productId = "panbimbochito_vida",
					rarity = "Legendary",
					weight = 10,
					isEvolved = true,
					evolvedName = "Pan de la Vida",
				},
				{
					productId = "chocorramos_absolute",
					rarity = "Legendary",
					weight = 8,
					isEvolved = true,
					evolvedName = "Chocorramos Absoluto",
				},
				{
					productId = "fernet_inmortal",
					rarity = "Legendary",
					weight = 12,
					isEvolved = true,
					evolvedName = "Fernet Inmortal",
				},
				{
					productId = "cheetostiguini_dorado",
					rarity = "Legendary",
					weight = 10,
					isEvolved = true,
					evolvedName = "Cheetostiguini Dorado",
				},
				{
					productId = "oreolucion_absolute",
					rarity = "Legendary",
					weight = 10,
					isEvolved = true,
					evolvedName = "Oreo Absoluto",
				},
				{
					productId = "nutella_creadora",
					rarity = "Legendary",
					weight = 8,
					isEvolved = true,
					evolvedName = "Nutella Creadora",
				},
				{
					productId = "kitkat_omega",
					rarity = "Legendary",
					weight = 6,
					isEvolved = true,
					evolvedName = "KitKat Omega",
				},
				{
					productId = "frappuccino_bigbang",
					rarity = "Legendary",
					weight = 10,
					isEvolved = true,
					evolvedName = "Frappuccino Big Bang",
				},
				{
					productId = "haagen_dazs_cosmico",
					rarity = "Legendary",
					weight = 10,
					isEvolved = true,
					evolvedName = "Häagen-Dazs Cósmico",
				},
				{
					productId = "macarons_divinos",
					rarity = "Legendary",
					weight = 8,
					isEvolved = true,
					evolvedName = "Macarons Divinos",
				},
				{
					productId = "caviar_zar",
					rarity = "Legendary",
					weight = 6,
					isEvolved = true,
					evolvedName = "Caviar del Zar",
				},
				{
					productId = "trufa_negra_omega",
					rarity = "Legendary",
					weight = 5,
					isEvolved = true,
					evolvedName = "Trfa Negra Omega",
				},
				{
					productId = "rolex_eternidad",
					rarity = "Legendary",
					weight = 8,
					isEvolved = true,
					evolvedName = "Rolex Eternidad",
				},
				{
					productId = "iphone_dios",
					rarity = "Legendary",
					weight = 6,
					isEvolved = true,
					evolvedName = "iPhone de Dios",
				},
				{
					productId = "bolso_dimensiones",
					rarity = "Legendary",
					weight = 5,
					isEvolved = true,
					evolvedName = "Bolso de Dimensiones",
				},
				{
					productId = "cartera_genesis",
					rarity = "Legendary",
					weight = 4,
					isEvolved = true,
					evolvedName = "Cartera Génesis",
				},
			},
			animationDuration = 8.0,
			rarityGlow = {
				Epic = Color3.fromRGB(180, 80, 255),
				Legendary = Color3.fromRGB(255, 200, 40),
				Diamond = Color3.fromRGB(100, 255, 255),
			},
		},

		-- DIAMOND CASE (Ultra raro, solo Gems, event/seasonal)
		{
			id = "DiamondCase",
			name = "Caja Diamante",
			description = "El santo grial. Solo Legendarios y Diamantes. Exclusiva de eventos.",
			price = 2000,
			currency = "Gems",
			cooldown = 0,
			lootTable = {
				-- Legendarios altos
				{
					productId = "coquinipaulini_divina",
					rarity = "Legendary",
					weight = 30,
					isEvolved = true,
					evolvedName = "Coquinipaulini Divina",
				},
				{
					productId = "laystinguini_dorada",
					rarity = "Legendary",
					weight = 25,
					isEvolved = true,
					evolvedName = "Laystinguini Dorada",
				},
				{
					productId = "kitkat_singularidad",
					rarity = "Diamond",
					weight = 3,
					isEvolved = true,
					evolvedName = "KitKat Singularidad",
				},
				{
					productId = "doritos_singularidad",
					rarity = "Diamond",
					weight = 2,
					isEvolved = true,
					evolvedName = "Doritos Singularidad",
				},
				{
					productId = "trufa_singularidad",
					rarity = "Diamond",
					weight = 2,
					isEvolved = true,
					evolvedName = "Trfa Singularidad",
				},
				{
					productId = "corazon_del_universo",
					rarity = "Diamond",
					weight = 1,
					isEvolved = true,
					evolvedName = "Corazón del Universo",
				},
			},
			animationDuration = 10.0,
			rarityGlow = {
				Legendary = Color3.fromRGB(255, 200, 40),
				Diamond = Color3.fromRGB(100, 255, 255),
			},
		},
	},

	-- ========== CONFIGURACIÓN GLOBAL DE ANIMACIÓN ==========
	animation = {
		-- Estilo CS2: rodillo que gira y frena
		rollStyle = "decelerate", -- "constant" | "decelerate" | "spring"
		totalRollTime = 3.0, -- será sobrescrito por case.animationDuration
		decelerationTime = 1.5,
		overshootAmount = 0.1, -- pasa un poco y rebota

		-- Items visibles en el rodillo a la vez
		visibleItems = 7,
		itemHeight = 80,

		-- Efectos por rareza
		rarityEffects = {
			Common = { trail = false, sound = "CommonReveal" },
			Uncommon = { trail = true, color = Color3.fromRGB(80, 200, 80), sound = "UncommonReveal" },
			Rare = { trail = true, color = Color3.fromRGB(80, 150, 255), sound = "RareReveal", particles = true },
			Epic = {
				trail = true,
				color = Color3.fromRGB(180, 80, 255),
				sound = "EpicReveal",
				particles = true,
				screenShake = 0.3,
			},
			Legendary = {
				trail = true,
				color = Color3.fromRGB(255, 200, 40),
				sound = "LegendaryReveal",
				particles = true,
				screenShake = 0.6,
				confetti = true,
			},
			Diamond = {
				trail = true,
				color = Color3.fromRGB(100, 255, 255),
				sound = "DiamondReveal",
				particles = true,
				screenShake = 1.0,
				confetti = true,
				fullScreenFlash = true,
			},
		},

		-- Sonidos (placeholders)
		sounds = {
			rollStart = "rbxassetid://6895079858",
			rollTick = "rbxassetid://6895079864",
			rollStop = "rbxassetid://6895079865",
			CommonReveal = "rbxassetid://6895079866",
			UncommonReveal = "rbxassetid://6895079867",
			RareReveal = "rbxassetid://6895079868",
			EpicReveal = "rbxassetid://6895079869",
			LegendaryReveal = "rbxassetid://6895079870",
			DiamondReveal = "rbxassetid://6895079871",
		},
	},

	-- ========== PITY SYSTEM (Sistema de lástima) ==========
	pitySystem = {
		enabled = true,
		-- Contadores por rareza (cuántas cajas sin obtener X rareza)
		counters = {
			Epic = 0,
			Legendary = 0,
			Diamond = 0,
		},
		-- Límites de pity (garantizado en la caja N)
		pityLimits = {
			Epic = 50, -- Cada 50 cajas sin épico -> garantizado épico
			Legendary = 200, -- Cada 200 cajas sin legendario -> garantizado legendario
			Diamond = 1000, -- Cada 1000 cajas sin diamante -> garantizado diamante
		},
		-- Reset al obtener
		resetOnObtain = true,
	},
}

return CaseConfig
