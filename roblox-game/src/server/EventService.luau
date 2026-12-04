--!nocheck
-- ============================================================
--  Événements : chance du serveur, Cash Rush, météos spéciales
--  (Lava Rain, Galaxy Night, Snowstorm), ADMIN ABUSE hebdomadaire,
--  annonces globales (tous les serveurs) et tirages des Brainrots.
-- ============================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MessagingService = game:GetService("MessagingService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)

local EventService = {}
local S
local GLOBAL_TOPIC = "GooberGrab_Global"

local function now()
	return workspace:GetServerTimeNow()
end

local function attr(name)
	return workspace:GetAttribute(name) or 0
end

function EventService.Init(services)
	S = services
	workspace:SetAttribute("LuckMult", 1)
	workspace:SetAttribute("LuckEndsAt", 0)
	workspace:SetAttribute("CashMult", 1)
	workspace:SetAttribute("CashEndsAt", 0)
	workspace:SetAttribute("Weather", "")
	workspace:SetAttribute("WeatherEndsAt", 0)
	workspace:SetAttribute("SnowstormEndsAt", 0)
	workspace:SetAttribute("AdminAbuseEndsAt", 0)
	workspace:SetAttribute("Christmas", Config.IsChristmas())
	workspace:SetAttribute("NextEventAt", now() + Config.EventInterval)
end

-- ------------------------------------------------------------
-- États
-- ------------------------------------------------------------
function EventService.IsAdminAbuse(): boolean
	return now() < attr("AdminAbuseEndsAt")
end

function EventService.IsNight(): boolean
	return Config.IsNightAt(now())
end

function EventService.GetWeather(): string
	if now() < attr("WeatherEndsAt") then
		return workspace:GetAttribute("Weather") or ""
	end
	return ""
end

function EventService.GetLuck(): number
	local luck = 1
	if now() < attr("LuckEndsAt") then
		luck = workspace:GetAttribute("LuckMult") or 1
	end
	if EventService.IsAdminAbuse() then
		luck = math.max(luck, Config.AdminAbuse.Luck)
	end
	if EventService.IsNight() then
		luck *= Config.NightLuck
	end
	return luck
end

function EventService.GetCashMult(): number
	local m = 1
	if now() < attr("CashEndsAt") then
		m = workspace:GetAttribute("CashMult") or 1
	end
	if EventService.IsAdminAbuse() then
		m *= Config.AdminAbuse.CashMult
	end
	return m
end

function EventService.GetFestiveMult(): number
	if EventService.GetWeather() == "Snowstorm" then
		return Config.Christmas.SnowstormFestiveMult
	end
	return 1
end

function EventService.GetSpawnInterval(): number
	return EventService.IsAdminAbuse() and Config.AdminAbuse.SpawnInterval or Config.SpawnInterval
end

-- ------------------------------------------------------------
-- Annonces
-- ------------------------------------------------------------
function EventService.Hype(text, color, level)
	S.Remotes.Hype:FireAllClients(text, color, level or 1)
end

-- Message dans TOUS les serveurs du jeu
function EventService.Global(text, color)
	color = color or Color3.fromRGB(255, 215, 0)
	S.NotifyAll("[GLOBAL] " .. text, color)
	if RunService:IsStudio() then
		return
	end
	task.spawn(function()
		pcall(function()
			MessagingService:PublishAsync(GLOBAL_TOPIC, {
				Job = game.JobId,
				Text = text,
				R = math.floor(color.R * 255),
				G = math.floor(color.G * 255),
				B = math.floor(color.B * 255),
			})
		end)
	end)
end

-- ------------------------------------------------------------
-- Événements
-- ------------------------------------------------------------
function EventService.StartLuck(mult, duration, byName)
	local endsAt = math.max(attr("LuckEndsAt"), now()) + duration
	workspace:SetAttribute("LuckMult", math.max(mult, now() < attr("LuckEndsAt") and (workspace:GetAttribute("LuckMult") or 1) or 1))
	workspace:SetAttribute("LuckEndsAt", endsAt)
	local msg = byName and (byName .. " activated x" .. mult .. " SERVER LUCK!") or ("LUCKY RUSH! x" .. mult .. " luck for " .. Util.Time(duration))
	S.NotifyAll(msg, Color3.fromRGB(255, 215, 0))
	EventService.Hype("x" .. mult .. " LUCK!", Color3.fromRGB(255, 215, 0), 1)
end

function EventService.StartCash(mult, duration)
	workspace:SetAttribute("CashMult", mult)
	workspace:SetAttribute("CashEndsAt", now() + duration)
	S.NotifyAll("CASH RUSH! x" .. mult .. " income for " .. Util.Time(duration), Color3.fromRGB(110, 255, 110))
	EventService.Hype("CASH RUSH x" .. mult, Color3.fromRGB(110, 255, 110), 1)
end

function EventService.StartWeather(name, duration, byName)
	local w = Config.Weathers[name]
	if not w or (w.Holiday and not Config.IsChristmas()) then
		return
	end
	local endsAt = (EventService.GetWeather() == name and attr("WeatherEndsAt") or now()) + duration
	workspace:SetAttribute("Weather", name)
	workspace:SetAttribute("WeatherEndsAt", endsAt)
	if name == "Snowstorm" then
		workspace:SetAttribute("SnowstormEndsAt", endsAt)
	end
	local msg = (byName and (byName .. " started ") or "") .. w.Title .. "! Special mutations for " .. Util.Time(duration)
	S.NotifyAll(msg, w.Color)
	EventService.Hype(w.Title, w.Color, 2)
end

function EventService.StartSnowstorm(duration, byName)
	EventService.StartWeather("Snowstorm", duration, byName)
end

local function randomWeather()
	local list = {}
	for name, w in Config.Weathers do
		if not w.Holiday or Config.IsChristmas() then
			table.insert(list, name)
		end
	end
	return list[math.random(1, #list)]
end

function EventService.StartAdminAbuse(duration, byName)
	workspace:SetAttribute("AdminAbuseEndsAt", math.max(attr("AdminAbuseEndsAt"), now()) + duration)
	EventService.StartWeather(randomWeather(), Config.AdminAbuse.WeatherEvery)
	EventService.Hype("ADMIN ABUSE!!!", Color3.fromRGB(255, 60, 60), 3)
	S.NotifyAll("ADMIN ABUSE! x" .. Config.AdminAbuse.Luck .. " luck, x" .. Config.AdminAbuse.CashMult .. " cash, Secret & OG boosted for " .. Util.Time(duration) .. "!", Color3.fromRGB(255, 60, 60))
	if byName then
		EventService.Global(byName .. " started ADMIN ABUSE! Join now!", Color3.fromRGB(255, 60, 60))
	end
end

-- Prochain Admin Abuse programmé (jour + heure UTC)
local function scheduledAbuse()
	local cfg = Config.AdminAbuse
	local t = os.time()
	local d = os.date("!*t", t)
	local startOfDay = t - (d.hour * 3600 + d.min * 60 + d.sec)
	local daysAhead = (cfg.WeekDay - d.wday) % 7
	local start = startOfDay + daysAhead * 86400 + cfg.HourUTC * 3600
	if start + cfg.Duration <= t then
		start += 7 * 86400
	end
	return start
end

-- ------------------------------------------------------------
-- Tirages
-- ------------------------------------------------------------
local function pickGoober(list)
	return Util.WeightedPick(list, function(g)
		return g.Weight or 1
	end)
end

function EventService.Roll(minOrder, noHoliday)
	local luck = EventService.GetLuck()
	local abuse = EventService.IsAdminAbuse()
	local weather = EventService.GetWeather()
	local christmas = Config.IsChristmas()
	minOrder = minOrder or 1
	local pool = {}
	for _, r in Config.Rarities do
		if r.Order >= minOrder and Goobers.ByRarity[r.Name] and ((christmas and not noHoliday) or not r.Holiday) then
			table.insert(pool, r)
		end
	end
	local rarity = Util.WeightedPick(pool, function(r)
		local w = r.Order > 1 and r.Weight * luck or r.Weight
		if abuse and r.Order >= 7 then
			w *= Config.AdminAbuse.TopRarityMult
		end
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
		local w = (m.Weather and m.Weather[weather]) or m.Weight
		return m.Name ~= "Normal" and w * luck or w
	end)
	return def.Id, mut.Name
end

-- Un Brainrot de Noël garanti (cadeaux, calendrier, produits)
function EventService.RollFestive()
	local def = pickGoober(Goobers.ByRarity.Festive)
	local mut = math.random() < 0.15 and "Frozen" or "Normal"
	return def.Id, mut
end

-- ------------------------------------------------------------
-- Boucle
-- ------------------------------------------------------------
function EventService.Start()
	-- messages venus des autres serveurs
	if not RunService:IsStudio() then
		task.spawn(function()
			pcall(function()
				MessagingService:SubscribeAsync(GLOBAL_TOPIC, function(msg)
					local data = msg.Data
					if type(data) == "table" and data.Job ~= game.JobId and type(data.Text) == "string" then
						S.NotifyAll("[GLOBAL] " .. string.sub(data.Text, 1, 120), Color3.fromRGB(tonumber(data.R) or 255, tonumber(data.G) or 215, tonumber(data.B) or 0))
					end
				end)
			end)
		end)
	end

	task.spawn(function()
		local nextAbuse = scheduledAbuse()
		workspace:SetAttribute("NextAbuseAt", nextAbuse)
		local nextAbuseWeather = 0
		local cycle = 0
		local wasNight = EventService.IsNight()
		while true do
			task.wait(1)
			local t = now()

			-- Admin Abuse programmé
			if os.time() >= nextAbuse and not EventService.IsAdminAbuse() then
				local remaining = nextAbuse + Config.AdminAbuse.Duration - os.time()
				if remaining > 30 then
					EventService.StartAdminAbuse(remaining)
				end
				nextAbuse = scheduledAbuse()
				if nextAbuse <= os.time() then
					nextAbuse += 7 * 86400
				end
				workspace:SetAttribute("NextAbuseAt", nextAbuse)
			end
			-- pendant l'Admin Abuse : nouvelle météo toutes les X minutes
			if EventService.IsAdminAbuse() then
				if t >= nextAbuseWeather then
					nextAbuseWeather = t + Config.AdminAbuse.WeatherEvery
					if EventService.GetWeather() == "" then
						EventService.StartWeather(randomWeather(), Config.AdminAbuse.WeatherEvery)
					end
				end
			end

			-- tombée de la nuit / lever du jour
			local night = EventService.IsNight()
			if night ~= wasNight then
				wasNight = night
				if night then
					S.NotifyAll("NIGHT HAS FALLEN! x" .. Config.NightLuck .. " luck until sunrise!", Color3.fromRGB(140, 150, 255))
					EventService.Hype("NIGHT LUCK x" .. Config.NightLuck, Color3.fromRGB(140, 150, 255), 1)
				else
					S.NotifyAll("Good morning! The sun is up.", Color3.fromRGB(255, 220, 120))
				end
			end

			-- événements automatiques
			if t >= attr("NextEventAt") then
				workspace:SetAttribute("NextEventAt", t + Config.EventInterval + Config.EventDuration)
				cycle += 1
				local roll = cycle % 4
				if roll == 1 then
					EventService.StartLuck(Config.EventLuckMult, Config.EventDuration)
				elseif roll == 2 then
					EventService.StartWeather(randomWeather(), Config.EventDuration)
				elseif roll == 3 then
					EventService.StartCash(Config.EventCashMult, Config.EventDuration)
				else
					EventService.StartWeather(randomWeather(), Config.EventDuration)
				end
			end
		end
	end)
end

return EventService
