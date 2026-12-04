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

-- Tire une rareté puis un goober puis une mutation, en tenant compte de la chance
function EventService.Roll(minOrder)
	local luck = EventService.GetLuck()
	minOrder = minOrder or 1
	local pool = {}
	for _, r in Config.Rarities do
		if r.Order >= minOrder and Goobers.ByRarity[r.Name] then
			table.insert(pool, r)
		end
	end
	local rarity = Util.WeightedPick(pool, function(r)
		return r.Order > 1 and r.Weight * luck or r.Weight
	end)
	local list = Goobers.ByRarity[rarity.Name]
	local def = list[math.random(1, #list)]
	local mut = Util.WeightedPick(Config.Mutations, function(m)
		return m.Name ~= "Normal" and m.Weight * luck or m.Weight
	end)
	return def.Id, mut.Name
end

function EventService.Start()
	task.spawn(function()
		local flip = false
		while true do
			task.wait(1)
			if now() >= workspace:GetAttribute("NextEventAt") then
				workspace:SetAttribute("NextEventAt", now() + Config.EventInterval + Config.EventDuration)
				flip = not flip
				if flip then
					EventService.StartLuck(Config.EventLuckMult, Config.EventDuration)
				else
					EventService.StartCash(Config.EventCashMult, Config.EventDuration)
				end
			end
		end
	end)
end

return EventService
