--!nocheck
-- Sauvegarde des joueurs (DataStore) avec retries, autosave et BindToClose
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local DataService = {}
local S
local profiles = {} -- [player] = { Data = {...}, CanSave = bool }

local store
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.DataStoreName)
	end)
	if ok then
		store = result
	else
		warn("[Data] DataStore indisponible : " .. tostring(result))
	end
end

local function template()
	return {
		Cash = Config.StartingCash,
		Rebirths = 0,
		TotalEarned = 0,
		Steals = 0,
		Goobers = {}, -- { {Id=, Mut=}, ... }
		DailyStreak = 0,
		LastDaily = 0,
		LastOnline = 0,
		Purchases = {}, -- [receiptId] = true (anti double-achat)
		PurchaseOrder = {},
		Advent = { Year = 0, Days = {} }, -- calendrier de l'Avent
		ReindeerClaimed = false, -- Festive Pass
		Upgrades = {}, -- [clé] = niveau
		BoostEndsAt = 0, -- x2 cash perso (os.time)
	}
end

local function reconcile(data)
	local t = template()
	for k, v in t do
		if data[k] == nil then
			data[k] = v
		end
	end
	return data
end

local function key(player)
	return "Player_" .. player.UserId
end

function DataService.Init(services)
	S = services
end

function DataService.Load(player)
	local data, ok = nil, false
	if store then
		for attempt = 1, 4 do
			ok, data = pcall(function()
				return store:GetAsync(key(player))
			end)
			if ok then
				break
			end
			task.wait(attempt)
		end
	end

	if not ok then
		if RunService:IsStudio() or not store then
			warn("[Data] Chargement impossible (active 'Studio Access to API Services'). Données temporaires.")
			profiles[player] = { Data = template(), CanSave = false }
			return profiles[player].Data
		end
		player:Kick("Could not load your data, please rejoin! (Roblox servers busy)")
		return nil
	end

	profiles[player] = { Data = reconcile(data or template()), CanSave = true }
	return profiles[player].Data
end

function DataService.Get(player)
	local p = profiles[player]
	return p and p.Data
end

function DataService.Save(player): boolean
	local p = profiles[player]
	if not p or not p.CanSave or not store then
		return false
	end
	if S.Base and S.Base.GetBase(player) then
		p.Data.Goobers = S.Base.Snapshot(player)
	end
	p.Data.LastOnline = os.time()
	local copy = table.clone(p.Data)
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			store:UpdateAsync(key(player), function()
				return copy
			end)
		end)
		if ok then
			return true
		end
		warn("[Data] Save failed (" .. attempt .. "): " .. tostring(err))
		task.wait(attempt)
	end
	return false
end

function DataService.Release(player)
	profiles[player] = nil
end

function DataService.Start()
	task.spawn(function()
		while true do
			task.wait(120)
			for _, player in Players:GetPlayers() do
				task.spawn(DataService.Save, player)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for _, player in Players:GetPlayers() do
			pending += 1
			task.spawn(function()
				if S.Base then
					S.Base.CollectAll(player, true)
				end
				DataService.Save(player)
				pending -= 1
			end)
		end
		local t = os.clock()
		while pending > 0 and os.clock() - t < 25 do
			task.wait(0.1)
		end
	end)
end

return DataService
