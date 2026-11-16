--[[
	Punto de entrada del servidor (Luau --!strict)
	Inicializa todos los sistemas y configura RemoteEvents
]]

--!strict

-- Guard global contra doble inicialización
if _G.__ServerInitialized == true then
	warn("[Server] Ya inicializado globalmente, omitiendo...")
	return
end
_G.__ServerInitialized = true

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

-- ========== CONFIGURAR REMOTE EVENTS (PRIMERO, antes de cargar sistemas) ==========
local function setupRemotes()
	local remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes.Parent = ReplicatedStorage

	-- Data
	Instance.new("RemoteFunction", remotes).Name = "RequestProfile"
	Instance.new("RemoteEvent", remotes).Name = "ProfileUpdated"

	-- Sectores/Robo
	Instance.new("RemoteFunction", remotes).Name = "AttemptRob"
	Instance.new("RemoteEvent", remotes).Name = "EnterSector"
	Instance.new("RemoteEvent", remotes).Name = "SectorUpdate"

	-- Tienda del jugador
	Instance.new("RemoteFunction", remotes).Name = "UpgradeShop"
	Instance.new("RemoteFunction", remotes).Name = "CollectShopEarnings"
	Instance.new("RemoteFunction", remotes).Name = "AddProductToShop"
	Instance.new("RemoteEvent", remotes).Name = "ShopUpdate"

	-- Cintas
	Instance.new("RemoteFunction", remotes).Name = "BuyTreadmill"
	Instance.new("RemoteFunction", remotes).Name = "EquipTreadmill"
	Instance.new("RemoteFunction", remotes).Name = "UpgradeTreadmill"
	Instance.new("RemoteEvent", remotes).Name = "BubbleSpawned"
	Instance.new("RemoteEvent", remotes).Name = "BubbleClicked"
	Instance.new("RemoteEvent", remotes).Name = "TreadmillUpdate"

	-- Cases
	Instance.new("RemoteFunction", remotes).Name = "OpenCase"
	Instance.new("RemoteFunction", remotes).Name = "ClaimFreeCase"
	Instance.new("RemoteEvent", remotes).Name = "ShowCaseAnimation"
	Instance.new("RemoteEvent", remotes).Name = "CaseResult"

	-- Evoluciones
	Instance.new("RemoteFunction", remotes).Name = "BuyTrail"
	Instance.new("RemoteFunction", remotes).Name = "EquipTrail"
	Instance.new("RemoteFunction", remotes).Name = "BuyPet"
	Instance.new("RemoteFunction", remotes).Name = "EquipPet"
	Instance.new("RemoteEvent", remotes).Name = "EvolutionUpdate"

	-- UI/Notificaciones
	Instance.new("RemoteEvent", remotes).Name = "Notify"
	Instance.new("RemoteEvent", remotes).Name = "ShowEffect"

	return remotes
end

-- ========== CARGAR SISTEMAS (después de crear Remotes) ==========
local DataSystem = require(script.systems.DataSystem)
local SectorSystem = require(script.systems.SectorSystem)
local ShopSystem = require(script.systems.ShopSystem)
local TreadmillSystem = require(script.systems.TreadmillSystem)
local CaseSystem = require(script.systems.CaseSystem)
local EvolutionSystem = require(script.systems.EvolutionSystem)
local SectorSignsSystem = require(script.systems.SectorSignsSystem)

-- ========== MÓDULOS DE SEGURIDAD ==========
local RateLimiter = require(script.Parent.Parent.Shared.RateLimiter)
local Validation = require(script.Parent.Parent.Shared.Validation)

-- ========== HELPER: Rate limit + validación wrapper ==========
local function secureInvoke(actionName: string, validator: (Player, ...any) -> (boolean, string?, ...any), handler: (Player, ...any) -> any)
	return function(player: Player, ...: any)
		-- Rate limiting
		if not RateLimiter.CheckRateLimit(player, actionName) then
			warn(`[RateLimit] {player.Name} excedió límite en {actionName}`)
			return { success = false, error = "Demasiadas solicitudes. Intenta de nuevo más tarde." }
		end

		-- Validación de argumentos
		local valid, err, ...validatedArgs = validator(player, ...)
		if not valid then
			warn(`[Validation] {player.Name} falló validación en {actionName}: {err}`)
			return { success = false, error = err or "Argumentos inválidos" }
		end

		-- Ejecutar handler con argumentos validados
		return handler(player, ...validatedArgs)
	end
end

local function secureEvent(actionName: string, validator: (Player, ...any) -> (boolean, string?, ...any), handler: (Player, ...any) -> ())
	return function(player: Player, ...: any)
		-- Rate limiting
		if not RateLimiter.CheckRateLimit(player, actionName) then
			warn(`[RateLimit] {player.Name} excedió límite en {actionName}`)
			return
		end

		-- Validación de argumentos
		local valid, err, ...validatedArgs = validator(player, ...)
		if not valid then
			warn(`[Validation] {player.Name} falló validación en {actionName}: {err}`)
			return
		end

		-- Ejecutar handler con argumentos validados
		handler(player, ...validatedArgs)
	end
end

-- ========== CONECTAR HANDLERS REMOTOS ==========
local function connectRemoteHandlers(remotes: Folder)
	-- RequestProfile (cliente pide su perfil al entrar)
	remotes.RequestProfile.OnServerInvoke = secureInvoke("RequestProfile", function(player)
		return true, nil
	end, function(player)
		return DataSystem.WaitForProfile(player)
	end)

	-- AttemptRob
	remotes.AttemptRob.OnServerInvoke = secureInvoke("AttemptRob", function(player, sectorId: number, productId: string)
		local ok, err = Validation.RequireValidSectorId(sectorId)
		if not ok then return false, err end
		local ok, err = Validation.RequireValidProductId(productId)
		if not ok then return false, err end
		return true, nil, sectorId, productId
	end, function(player, sectorId: number, productId: string)
		return SectorSystem.AttemptRob(player, sectorId, productId)
	end)

	-- EnterSector
	remotes.EnterSector.OnServerEvent:Connect(secureEvent("EnterSector", function(player, sectorId: number)
		local ok, err = Validation.RequireValidSectorId(sectorId)
		if not ok then return false, err end
		return true, nil, sectorId
	end, function(player, sectorId: number)
		SectorSystem.EnterSector(player, sectorId)
	end))

	-- UpgradeShop
	remotes.UpgradeShop.OnServerInvoke = secureInvoke("UpgradeShop", function(player)
		return true, nil
	end, function(player)
		local result = DataSystem.UpgradeShop(player)
		if result.success then
			SectorSystem.RefreshPlayerSlotVisuals(player)
		end
		return result
	end)

	-- CollectShopEarnings
	remotes.CollectShopEarnings.OnServerInvoke = secureInvoke("CollectShopEarnings", function(player)
		return true, nil
	end, function(player)
		return DataSystem.CollectShopEarnings(player)
	end)

	-- AddProductToShop
	remotes.AddProductToShop.OnServerInvoke = secureInvoke("AddProductToShop", function(player, productId: string)
		local ok, err = Validation.RequireValidProductId(productId)
		if not ok then return false, err end
		return true, nil, productId
	end, function(player, productId: string)
		local result = DataSystem.AddProductToShop(player, productId)
		if result.success then
			SectorSystem.RefreshBusinessProducts(player)
		end
		return result
	end)

	-- BuyTreadmill
	remotes.BuyTreadmill.OnServerInvoke = secureInvoke("BuyTreadmill", function(player, treadmillId: string)
		local ok, err = Validation.RequireValidTreadmillId(treadmillId)
		if not ok then return false, err end
		return true, nil, treadmillId
	end, function(player, treadmillId: string)
		local result = DataSystem.BuyTreadmill(player, treadmillId)
		if result.success then
			SectorSystem.RefreshPlayerSlotVisuals(player)
		end
		return result
	end)

	-- EquipTreadmill
	remotes.EquipTreadmill.OnServerInvoke = secureInvoke("EquipTreadmill", function(player, treadmillId: string)
		local ok, err = Validation.RequireValidTreadmillId(treadmillId)
		if not ok then return false, err end
		return true, nil, treadmillId
	end, function(player, treadmillId: string)
		local result = DataSystem.EquipTreadmill(player, treadmillId)
		if result.success then
			SectorSystem.RefreshPlayerSlotVisuals(player)
		end
		return result
	end)

	-- UpgradeTreadmill
	remotes.UpgradeTreadmill.OnServerInvoke = secureInvoke("UpgradeTreadmill", function(player)
		-- Validar que el jugador tiene perfil y cinta equipada
		local profile = DataSystem.GetProfile(player)
		if not profile then
			return false, "Perfil no cargado"
		end
		if not profile.treadmills.equipped then
			return false, "No tienes cinta equipada"
		end
		if not profile.treadmills.owned[profile.treadmills.equipped] then
			return false, "No posees la cinta equipada"
		end
		return true, nil
	end, function(player)
		local result = TreadmillSystem.UpgradeTreadmill(player)
		if result.success then
			SectorSystem.RefreshPlayerSlotVisuals(player)
		end
		return result
	end)

	-- BubbleClicked (nuevo sistema de burbujas flotantes - RemoteEvent)
	remotes.BubbleClicked.OnServerEvent:Connect(secureEvent("BubbleClicked", function(player, bubbleId: number)
		local ok, err = Validation.RequireNumberInRange(bubbleId, 1, 999999, "bubbleId")
		if not ok then return false, err end
		return true, nil, bubbleId
	end, function(player, bubbleId: number)
		TreadmillSystem.ProcessBubbleClick(player, bubbleId)
	end))

	-- OpenCase
	remotes.OpenCase.OnServerInvoke = secureInvoke("OpenCase", function(player, caseId: string)
		local ok, err = Validation.RequireValidCaseId(caseId)
		if not ok then return false, err end
		return true, nil, caseId
	end, function(player, caseId: string)
		return CaseSystem.OpenCase(player, caseId)
	end)

	-- ClaimFreeCase
	remotes.ClaimFreeCase.OnServerInvoke = secureInvoke("ClaimFreeCase", function(player)
		-- Validar que el jugador tiene perfil cargado
		local profile = DataSystem.GetProfile(player)
		if not profile then
			return false, "Perfil no cargado"
		end
		return true, nil
	end, function(player)
		return CaseSystem.ClaimFreeCase(player)
	end)

	-- BuyTrail
	remotes.BuyTrail.OnServerInvoke = secureInvoke("BuyTrail", function(player, trailId: string)
		local ok, err = Validation.RequireValidTrailId(trailId)
		if not ok then return false, err end
		return true, nil, trailId
	end, function(player, trailId: string)
		return DataSystem.BuyTrail(player, trailId)
	end)

	-- EquipTrail
	remotes.EquipTrail.OnServerInvoke = secureInvoke("EquipTrail", function(player, trailId: string?)
		if trailId then
			local ok, err = Validation.RequireValidTrailId(trailId)
			if not ok then return false, err end
		end
		return true, nil, trailId
	end, function(player, trailId: string?)
		return DataSystem.EquipTrail(player, trailId)
	end)

	-- BuyPet
	remotes.BuyPet.OnServerInvoke = secureInvoke("BuyPet", function(player, petId: string)
		local ok, err = Validation.RequireValidPetId(petId)
		if not ok then return false, err end
		return true, nil, petId
	end, function(player, petId: string)
		return DataSystem.BuyPet(player, petId)
	end)

	-- EquipPet
	remotes.EquipPet.OnServerInvoke = secureInvoke("EquipPet", function(player, petId: string?)
		if petId then
			local ok, err = Validation.RequireValidPetId(petId)
			if not ok then return false, err end
		end
		return true, nil, petId
	end, function(player, petId: string?)
		return DataSystem.EquipPet(player, petId)
	end)
end

-- ========== INICIALIZAR SISTEMAS ==========
local function initializeSystems()
	print("[Server] Inicializando sistemas...")

	-- 1. DataSystem (primero, otros dependen de él)
	DataSystem.Initialize()

	-- 2. SectorSystem (mapa, kioscos, policía)
	SectorSystem.Initialize()

	-- 3. ShopSystem (tienda del jugador, NPCs)
	ShopSystem.Initialize()

	-- 4. TreadmillSystem (cintas, burbujas)
	TreadmillSystem.Initialize()

	-- 5. CaseSystem (ruleta CS2)
	CaseSystem.Initialize()

	-- 6. EvolutionSystem (estelas, mascotas)
	EvolutionSystem.Initialize()

	-- 7. SectorSignsSystem (textos flotantes de sectores)
	SectorSignsSystem.Initialize()

	print("[Server] Todos los sistemas inicializados")
end

-- ========== GAME LOOP ==========
local function startGameLoop()
	-- Loop principal de actualización (cada frame)
	RunService.Heartbeat:Connect(function(dt)
		-- Actualizar sistemas que necesitan tick
		SectorSystem.Update(dt)
		ShopSystem.Update(dt)
		TreadmillSystem.Update(dt)
		CaseSystem.Update(dt)
		EvolutionSystem.Update(dt)
	end)

	-- Loop lento (cada segundo) para cosas menos frecuentes
	task.spawn(function()
		while true do
			task.wait(1)
			SectorSystem.SlowUpdate()
			ShopSystem.SlowUpdate()
		end
	end)
end

-- ========== BOOTSTRAP ==========

local function main()

	print("=== INICIANDO SERVIDOR ROBLOX TYCOON ===")

	local remotes = setupRemotes()
	connectRemoteHandlers(remotes)
	initializeSystems()
	startGameLoop()

	-- BindToClose: guardar perfiles de emergencia al cerrar servidor
	game:BindToClose(function()
		print("[Server] Cerrando servidor - guardando perfiles de emergencia...")
		DataSystem.SaveAllProfiles()
		task.wait(2) -- dar tiempo a DataStore
		print("[Server] Perfiles guardados")
	end)

	-- ⚡ MODO TEST: Chat commands para testing rápido (legacy + TextChatService)
	-- Guardado por GameConfig.TEST_MODE (false en producción)
	if GameConfig.TEST_MODE then
		local Players = game:GetService("Players")
		local TextChatService = game:GetService("TextChatService")

		local function processChatCommand(player: Player, message: string)
			local cmd = message:lower():split(" ")[1]
			local args = message:split(" ")
			table.remove(args, 1)

			if cmd == "/testmoney" then
				local amount = tonumber(args[1]) or 1000000
				DataSystem.AddMoney(player, amount, "TestCommand")
				print(`[TEST] ${player.Name} recibió $${amount}`)
			elseif cmd == "/testspeed" then
				local level = tonumber(args[1]) or 50
				local profile = DataSystem.GetProfile(player)
				if profile then
					profile.speedLevel = level
					profile.currentSpeed = math.min(100, 16 + (level - 1) * 2)
					profile.speedProgress = 0
					DataSystem.SetValue(player, "speedLevel", level)
					DataSystem.SetValue(player, "currentSpeed", profile.currentSpeed)
					DataSystem.SetValue(player, "speedProgress", 0)
					print(`[TEST] ${player.Name} velocidad nivel ${level} (${profile.currentSpeed} studs/s)`)
				end
			elseif cmd == "/testtreadmill" then
				local tmId = args[1] or "treadmill_omega"
				DataSystem.EquipTreadmill(player, tmId)
				print(`[TEST] ${player.Name} equipó ${tmId}`)
			elseif cmd == "/testcase" then
				local caseId = args[1] or "FreeCase"
				local result = CaseSystem.OpenCase(player, caseId)
				print(`[TEST] ${player.Name} abrió ${caseId} -> ${result.reward} (evolved: ${result.isEvolved})`)
			elseif cmd == "/testslot" then
				local slots = SectorSystem.GetPlayerSlots()
				print(`[TEST] Slots actuales: ${game:GetService("HttpService"):JSONEncode(slots)}`)
			elseif cmd == "/testbubbles" then
				local bubbles = TreadmillSystem.GetActiveBubbles(player)
				print(`[TEST] ${player.Name} burbujas activas: ${#bubbles}`)
				for id, b in pairs(bubbles) do
					print(`  ID:${id} Mult:${b.multiplier}x TimeLeft:${math.floor(b.endTime - os.clock())}s`)
				end
			elseif cmd == "/testsession" then
				local session = TreadmillSystem.GetSessionState(player)
				if session then
					print(`[TEST] ${player.Name} sesión: ${game:GetService("HttpService"):JSONEncode(session)}`)
				else
					print(`[TEST] ${player.Name} no tiene sesión activa`)
				end
			elseif cmd == "/help" or cmd == "/commands" then
				local notify = remotes:FindFirstChild("Notify")
				if notify then
					(notify :: RemoteEvent):FireClient(
						player,
						"Comandos TEST: /testmoney [cant] | /testspeed [nivel] | /testtreadmill [id] | /testcase [id] | /testslot | /testbubbles | /testsession",
						"Info"
					)
				end
			end
		end

		-- Legacy chat
		Players.PlayerAdded:Connect(function(player: Player)
			player.Chatted:Connect(function(message: string)
				processChatCommand(player, message)
			end)
		end)

		-- TextChatService (nuevo sistema)
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			TextChatService.MessageReceived:Connect(function(message: TextChatMessage)
				if message.TextSource then
					local player = Players:GetPlayerByUserId(message.TextSource.UserId)
					if player then
						processChatCommand(player, message.Text)
					end
				end
			end)
			print("[TEST] TextChatService detectado - comandos habilitados")
		else
			print("[TEST] Legacy Chat detectado - comandos habilitados")
		end

		print("=== SERVIDOR LISTO ===")
		print(
			"⚡ MODO TEST ACTIVADO - Comandos: /testmoney, /testspeed, /testtreadmill, /testcase, /testslot, /testbubbles, /testsession"
		)
	else
		print("=== SERVIDOR LISTO ===")
		print("[TEST] Modo test desactivado (GameConfig.TEST_MODE = false)")
	end
end

main()
