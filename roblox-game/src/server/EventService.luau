--!nocheck
-- Chance du serveur, événements automatiques (Lucky Hour / Cash Rush), tirages
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)

local EventService = {}
local S

local function now()
	return workspace:GetServerTimeNow()
end

function EventService.Init(services)
	S = services
	workspace:SetAttribute("LuckMult", 1)
	workspace:SetAttribute("LuckEndsAt", 0)
	workspace:SetAttribute("CashMult", 1)
	workspace:SetAttribute("CashEndsAt", 0)
	workspace:SetAttribute("SnowstormEndsAt", 0)
	workspace:SetAttribute("Christmas", Config.IsChristmas())
	workspace:SetAttribute("NextEventAt", now() + Config.EventInterval)
end

function EventService.GetLuck(): number
	if now() < (workspace:GetAttribute("LuckEndsAt") or 0) then
		return workspace:GetAttribute("LuckMult") or 1
	end
	return 1
end

function EventService.GetCashMult(): number
	if now() < (workspace:GetAttribute("CashEndsAt") or 0) then
		return workspace:GetAttribute("CashMult") or 1
	end
	return 1
end

function EventService.StartLuck(mult, duration, byName)
	local endsAt = math.max(workspace:GetAttribute("LuckEndsAt") or 0, now()) + duration
	workspace:SetAttribute("LuckMult", math.max(mult, EventService.GetLuck()))
	workspace:SetAttribute("LuckEndsAt", endsAt)
	local msg = byName and (byName .. " activated x" .. mult .. " SERVER LUCK!") or ("LUCKY RUSH! x" .. mult .. " luck for " .. Util.Time(duration))
	S.NotifyAll(msg, Color3.fromRGB(255, 215, 0))
end

function EventService.StartCash(mult, duration)
	workspace:SetAttribute("CashMult", mult)
	workspace:SetAttribute("CashEndsAt", now() + duration)
	S.NotifyAll("CASH RUSH! x" .. mult .. " income for " .. Util.Time(duration), Color3.fromRGB(110, 255, 110))
end

function EventService.GetFestiveMult(): number
	if now() < (workspace:GetAttribute("SnowstormEndsAt") or 0) then
		return Config.Christmas.SnowstormFestiveMult
	end
	return 1
end

function EventService.StartSnowstorm(duration, byName)
	local endsAt = math.max(workspace:GetAttribute("SnowstormEndsAt") or 0, now()) + duration
	workspace:SetAttribute("SnowstormEndsAt", endsAt)
	local msg = byName and (byName .. " started a SNOWSTORM! x" .. Config.Christmas.SnowstormFestiveMult .. " Festive goobers!")
		or ("SNOWSTORM! x" .. Config.Christmas.SnowstormFestiveMult .. " Festive goobers for " .. Util.Time(duration))
	S.NotifyAll(msg, Color3.fromRGB(190, 235, 255))
end

local function pickGoober(list)
	return Util.WeightedPick(list, function(g)
		return g.Weight or 1
	end)
end

-- Tire une rareté puis un goober puis une mutation, en tenant compte de la chance
function EventService.Roll(minOrder)
	local luck = EventService.GetLuck()
	local christmas = Config.IsChristmas()
	minOrder = minOrder or 1
	local pool = {}
	for _, r in Config.Rarities do
		if r.Order >= minOrder and Goobers.ByRarity[r.Name] and (christmas or not r.Holiday) then
			table.insert(pool, r)
		end
	end
	local rarity = Util.WeightedPick(pool, function(r)
		local w = r.Order > 1 and r.Weight * luck or r.Weight
		if r.Holiday then
			w *= EventService.GetFestiveMult()
		end
		return w
	end)
	local def = pickGoober(Goobers.ByRarity[rarity.Name])
	local mutations = {}
	for _, m in Config.Mutations do
		if christmas or not m.Holiday then
			table.insert(mutations, m)
		end
	end
	local mut = Util.WeightedPick(mutations, function(m)
		return m.Name ~= "Normal" and m.Weight * luck or m.Weight
	end)
	return def.Id, mut.Name
end

-- Un Goober de Noël garanti (cadeaux, calendrier, produits)
function EventService.RollFestive()
	local def = pickGoober(Goobers.ByRarity.Festive)
	local mut = math.random() < 0.15 and "Frozen" or "Normal"
	return def.Id, mut
end

function EventService.Start()
	task.spawn(function()
		local flip = false
		while true do
			task.wait(1)
			if now() >= workspace:GetAttribute("NextEventAt") then
				workspace:SetAttribute("NextEventAt", now() + Config.EventInterval + Config.EventDuration)
				flip = not flip
				if Config.IsChristmas() and math.random() < 0.4 then
					EventService.StartSnowstorm(Config.EventDuration)
				elseif flip then
					EventService.StartLuck(Config.EventLuckMult, Config.EventDuration)
				else
					EventService.StartCash(Config.EventCashMult, Config.EventDuration)
				end
			end
		end
	end)
end

return EventService
