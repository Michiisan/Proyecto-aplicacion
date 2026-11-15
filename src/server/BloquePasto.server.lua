-- BloquePasto.server.lua - Main entry point
-- Arquitectura modular para mejor mantenibilidad y escalabilidad

local ServerScriptService = game:GetService("ServerScriptService")

-- Cargar GameManager (que a su vez carga sistemas y shared)
local GameManager = require(ServerScriptService.Server.Modules.GameManager)

-- Iniciar juego automáticamente
GameManager.start()

-- Exponer GameManager globalmente para debugging/admin (opcional)
_G.GameManager = GameManager

print("[BloquePasto] Servidor listo - Usa _G.GameManager para comandos admin")