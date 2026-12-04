--!nocheck
-- Argent, multiplicateurs, rebirth, récompense quotidienne, gains hors-ligne, bonus amis
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Util = require(Shared.Util)

local ProgressService = {}
local S
local friendCount = {} -- [player] = n
local friendCache = {} -- ["a_b"] = bool

function ProgressService.Init(services)
	S = services
end

local function updateLeaderstats(player)
	local data = S.Data.Get(player)
	local ls = player:FindFirstChild("leaderstats")
	if not data or not ls then
		return
	end
	ls.Cash.Value = Util.Money(data.Cash)
	ls.Rebirths.Value = data.Rebirths
	ls.Steals.Value = data.Steals
end

function ProgressService.CreateLeaderstats(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local cash = Instance.new("StringValue")
	cash.Name = "Cash"
	cash.Parent = ls
	local reb = Instance.new("IntValue")
	reb.Name = "Rebirths"
	reb.Parent = ls
	local steals = Instance.new("IntValue")
	steals.Name = "Steals"
	steals.Parent = ls
	ls.Parent = player
	updateLeaderstats(player)
end

function ProgressService.Level(player, key): number
	local data = S.Data.Get(player)
	return data and data.Upgrades and data.Upgrades[key] or 0
end

local function buyUpgrade(player, key)
	local data = S.Data.Get(player)
	local u = Config.UpgradeByKey[key]
	if not data or not u then
		return false, "?"
	end
	local lvl = data.Upgrades[key] or 0
	if lvl >= u.Max then
		return false, "MAX level!"
	end
	local cost = Config.UpgradeCost(key, lvl)
	if not ProgressService.SpendCash(player, cost) then
		return false, "You need " .. Util.Money(cost)
	end
	data.Upgrades[key] = lvl + 1
	if key == "Speed" then
		S.Steal.UpdateSpeed(player)
	end
	return true, u.Name .. " -> Level " .. (lvl + 1) .. "!"
end

function ProgressService.GetMultiplier(player): number
	local data = S.Data.Get(player)
	if not data then
		return 1
	end
	local m = 1 + data.Rebirths * Config.RebirthBonus
	if S.Monetization.OwnsPass(player, "DoubleCash") then
		m *= 2
	end
	if S.Monetization.OwnsPass(player, "VIP") then
		m *= 1 + Config.VipCashBonus
	end
	if S.Monetization.OwnsPass(player, "TripleCash") then
		m *= 3
	end
	m *= 1 + ProgressService.Level(player, "Cash") * Config.UpgradeByKey.Cash.Per
	if (data.BoostEndsAt or 0) > os.time() then
		m *= 2
	end
	m *= 1 + math.min((friendCount[player] or 0) * Config.FriendBonusPerFriend, Config.FriendBonusMax)
	m *= S.Event.GetCashMult()
	return m
end

function ProgressService.AddCash(player, amount)
	local data = S.Data.Get(player)
	if not data or amount <= 0 then
		return
	end
	data.Cash += amount
	data.TotalEarned += amount
end

function ProgressService.SpendCash(player, amount): boolean
	local data = S.Data.Get(player)
	if not data or data.Cash < amount then
		return false
	end
	data.Cash -= amount
	return true
end

-- ---------- Bonus amis ----------
local function areFriends(a, b)
	local k = math.min(a.UserId, b.UserId) .. "_" .. math.max(a.UserId, b.UserId)
	if friendCache[k] == nil then
		local ok, res = pcall(function()
			return a:IsFriendsWith(b.UserId)
		end)
		friendCache[k] = ok and res or false
	end
	return friendCache[k]
end

local function recomputeFriends()
	local list = Players:GetPlayers()
	for _, p in list do
		local n = 0
		for _, q in list do
			if p ~= q and areFriends(p, q) then
				n += 1
			end
		end
		friendCount[p] = n
	end
end

-- ---------- Rebirth ----------
local function rebirth(player)
	local data = S.Data.Get(player)
	if not data then
		return false, "Data not loaded"
	end
	if S.Steal.IsCarrying(player) then
		return false, "Drop your brainrot first"
	end
	local cost = Config.RebirthCost(data.Rebirths)
	if data.Cash < cost then
		return false, "You need " .. Util.Money(cost)
	end
	S.Base.ClearGoobers(player)
	data.Cash = Config.StartingCash
	data.Rebirths += 1
	S.Base.RefreshSlots(player)
	S.NotifyAll(player.DisplayName .. " REBIRTHED! (x" .. data.Rebirths .. ")", Color3.fromRGB(255, 120, 255))
	task.spawn(S.Data.Save, player)
	return true, "Rebirth complete! Permanent +" .. math.floor(Config.RebirthBonus * 100) .. "% cash"
end

-- ---------- Daily ----------
local function dailyState(data)
	local t = os.time()
	local available = t - data.LastDaily >= Config.DailyCooldownHours * 3600
	local streak = data.DailyStreak
	if t - data.LastDaily >= Config.DailyStreakResetHours * 3600 then
		streak = 0
	end
	local nextStreak = math.min(streak + 1, Config.DailyMaxStreak)
	return available, nextStreak, data.LastDaily + Config.DailyCooldownHours * 3600 - t
end

local function claimDaily(player)
	local data = S.Data.Get(player)
	if not data then
		return false, "Data not loaded"
	end
	local available, nextStreak = dailyState(data)
	if not available then
		return false, "Come back later!"
	end
	local perSec = S.Base.IncomePerSec(player)
	local reward = math.floor(math.max(Config.DailyBaseReward * nextStreak, perSec * 60 * Config.DailyIncomeMinutes * nextStreak))
	data.DailyStreak = nextStreak
	data.LastDaily = os.time()
	ProgressService.AddCash(player, reward)
	return true, "Day " .. nextStreak .. " reward: +" .. Util.Money(reward)
end

-- ---------- Arrivée d'un joueur ----------
function ProgressService.OnJoin(player)
	local data = S.Data.Get(player)
	if not data then
		return
	end
	ProgressService.CreateLeaderstats(player)
	-- Gains hors-ligne
	if data.LastOnline > 0 and #data.Goobers > 0 then
		local away = math.min(os.time() - data.LastOnline, Config.OfflineMaxSeconds)
		if away > 60 then
			local Factory = require(script.Parent.GooberFactory)
			local perSec = 0
			for _, g in data.Goobers do
				perSec += Factory.GetIncome(g.Id, g.Mut)
			end
			local rate = Config.OfflineRate + (data.Upgrades.Offline or 0) * Config.UpgradeByKey.Offline.Per
			local earned = math.floor(perSec * (1 + data.Rebirths * Config.RebirthBonus) * away * rate)
			if earned > 0 then
				ProgressService.AddCash(player, earned)
				task.delay(4, function()
					S.Notify(player, "Welcome back! Offline earnings: +" .. Util.Money(earned), Color3.fromRGB(110, 255, 110))
				end)
			end
		end
	end
	task.spawn(recomputeFriends)
end

function ProgressService.OnLeave(player)
	friendCount[player] = nil
	task.spawn(recomputeFriends)
end

function ProgressService.Start()
	S.Remotes.Rebirth.OnServerInvoke = rebirth
	S.Remotes.ClaimDaily.OnServerInvoke = claimDaily
	S.Remotes.BuyUpgrade.OnServerInvoke = buyUpgrade

	-- Envoie l'état au HUD de chaque joueur
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, player in Players:GetPlayers() do
				local data = S.Data.Get(player)
				if data then
					updateLeaderstats(player)
					local available, nextStreak, wait = dailyState(data)
					S.Remotes.State:FireClient(player, {
						Cash = data.Cash,
						PerSec = S.Base.IncomePerSec(player),
						Mult = ProgressService.GetMultiplier(player),
						Rebirths = data.Rebirths,
						RebirthCost = Config.RebirthCost(data.Rebirths),
						Slots = S.Base.SlotCount(player),
						Friends = friendCount[player] or 0,
						DailyAvailable = available,
						DailyStreak = nextStreak,
						DailyWait = wait,
						Upgrades = data.Upgrades,
						BoostLeft = math.max(0, (data.BoostEndsAt or 0) - os.time()),
					})
				end
			end
		end
	end)
end

return ProgressService
