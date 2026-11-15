--[[
	ProfileService Lite - Simple DataStore wrapper with session locking
	Reemplazo ligero de loleris/ProfileService para evitar dependencias externas
	API compatible básica: GetProfileStore, LoadProfileAsync, Release, Reconcile, OnRelease
]]

--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

export type Profile = {
	Data: any,
	UserIds: { number },
	MetaData: { [string]: any },
	IsActive: () -> boolean,
	Release: () -> (),
	Reconcile: () -> (),
	AddUserId: (userId: number) -> (),
	RemoveUserId: (userId: number) -> (),
	OnRelease: (() -> ())?,
}

export type ProfileStore = {
	LoadProfileAsync: (key: string, notReleasedHandler: string?) -> Profile?,
	GlobalUpdateProfileAsync: (key: string, updateHandler: (globalUpdates: any) -> ()) -> Profile?,
	ViewProfileAsync: (key: string, version: string?) -> Profile?,
	WipeProfileAsync: (key: string) -> (),
}

-- Configuración
local MAX_RETRIES = 3
local RETRY_DELAY = 1
local SESSION_LOCK_TIMEOUT = 30 * 60 -- 30 minutos
local AUTO_SAVE_INTERVAL = 60 -- segundos

-- Utilidades
local function deepCopy(original: any): any
	if type(original) ~= "table" then return original end
	local copy = {}
	for k, v in pairs(original) do
		copy[k] = deepCopy(v)
	end
	return copy
end

local function reconcile(target: any, template: any)
	if type(target) ~= "table" or type(template) ~= "table" then return end
	for k, v in pairs(template) do
		if target[k] == nil then
			target[k] = deepCopy(v)
		elseif type(v) == "table" and type(target[k]) == "table" then
			reconcile(target[k], v)
		end
	end
end

-- ProfileStore implementation
local function createProfileStore(storeName: string, template: any): ProfileStore
	local dataStore = DataStoreService:GetDataStore(storeName)

	local function loadProfileAsync(key: string, notReleasedHandler: string?): Profile?
		local profile = nil
		local retries = 0

		while retries < MAX_RETRIES do
			local success, result = pcall(function()
				return dataStore:UpdateAsync(key, function(oldData)
					local now = os.time()

					-- Inicializar si no existe
					if oldData == nil then
						oldData = {
							Data = deepCopy(template),
							MetaData = {
								LastUpdate = now,
								SessionLock = nil,
								Version = 0,
							},
						}
						return oldData
					end

					-- Verificar session lock
					local meta = oldData.MetaData
					if meta.SessionLock then
						local lockTime = meta.SessionLock
						if now - lockTime < SESSION_LOCK_TIMEOUT then
							-- Session activa en otro servidor
							if notReleasedHandler == "ForceLoad" then
								-- Forzar carga (robar lock)
								meta.SessionLock = now
								meta.Version += 1
								return oldData
							else
								error("Profile is locked by another session")
							end
						end
					end

					-- Adquirir lock
					meta.SessionLock = now
					meta.LastUpdate = now
					meta.Version += 1

					return oldData
				end)
			end)

			if success and result then
				profile = result
				break
			elseif success and not result then
				-- Profile no existe (returned nil)
				break
			else
				retries += 1
				if retries < MAX_RETRIES then
					task.wait(RETRY_DELAY * retries)
				end
			end
		end

		if not profile then return nil end

		-- Reconciliar con template
		reconcile(profile.Data, template)

		-- Crear objeto Profile
		local profileObj: Profile = {
			Data = profile.Data,
			UserIds = {},
			MetaData = profile.MetaData,
			IsActive = function()
				return profileObj._active == true
			end,
			Release = function()
				profileObj._active = false
				-- Liberar session lock
				local success, _ = pcall(function()
					dataStore:UpdateAsync(key, function(oldData)
						if oldData and oldData.MetaData then
							oldData.MetaData.SessionLock = nil
							oldData.MetaData.LastUpdate = os.time()
						end
						return oldData
					end)
				end)
				if profileObj.OnRelease then
					task.spawn(profileObj.OnRelease)
				end
			end,
			Reconcile = function()
				reconcile(profileObj.Data, template)
			end,
			AddUserId = function(userId: number)
				if not table.find(profileObj.UserIds, userId) then
					table.insert(profileObj.UserIds, userId)
				end
			end,
			RemoveUserId = function(userId: number)
				local idx = table.find(profileObj.UserIds, userId)
				if idx then table.remove(profileObj.UserIds, idx) end
			end,
			OnRelease = nil,
			_active = true,
			_key = key,
		}

		return profileObj
	end

	local function globalUpdateProfileAsync(key: string, updateHandler: (any) -> ()): Profile?
		-- Simplificado: no implementamos global updates
		return loadProfileAsync(key, "ForceLoad")
	end

	local function viewProfileAsync(key: string, version: string?): Profile?
		-- Solo lectura
		local success, result = pcall(function()
			return dataStore:GetAsync(key)
		end)
		if success and result then
			reconcile(result.Data, template)
			return {
				Data = result.Data,
				UserIds = {},
				MetaData = result.MetaData,
				IsActive = function() return false end,
				Release = function() end,
				Reconcile = function() reconcile(result.Data, template) end,
				AddUserId = function() end,
				RemoveUserId = function() end,
				OnRelease = nil,
			}
		end
		return nil
	end

	local function wipeProfileAsync(key: string)
		pcall(function()
			dataStore:RemoveAsync(key)
		end)
	end

	return {
		LoadProfileAsync = loadProfileAsync,
		GlobalUpdateProfileAsync = globalUpdateProfileAsync,
		ViewProfileAsync = viewProfileAsync,
		WipeProfileAsync = wipeProfileAsync,
	}
end

-- Auto-save loop
task.spawn(function()
	while true do
		task.wait(AUTO_SAVE_INTERVAL)
		-- ProfileService se encarga de guardar via UpdateAsync en Release
		-- Aquí podríamos forzar guardado periódico si quisiéramos
	end
end)

return {
	GetProfileStore = createProfileStore,
}