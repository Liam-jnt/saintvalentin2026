--!nocheck
-- ============================================================
--  GOOBER GRAB - CONFIGURATION
--  Tout l'équilibrage du jeu se règle ici.
-- ============================================================
local Config = {}

Config.GameName = "Goober Grab"
Config.DataStoreName = "GooberGrab_Data_v1"
Config.LeaderboardStoreName = "GooberGrab_TotalEarned_v1"

-- Admins (UserId Roblox) : peuvent taper /event luck, /event cash, /cash 1000
Config.Admins = {
	-- 123456789,
}

-- ------------------------------------------------------------
-- Économie
-- ------------------------------------------------------------
Config.StartingCash = 100
Config.StartingSlots = 8
Config.SlotsPerRebirth = 1
Config.ExtraSlotsPass = 5
Config.MaxSlots = 20
Config.SellRatio = 0.5 -- revente = 50% du prix

Config.RebirthBonus = 0.5 -- +50% de gains par rebirth
function Config.RebirthCost(rebirths: number): number
	return math.floor(2.5e6 * (4 ^ rebirths))
end

Config.OfflineMaxSeconds = 2 * 3600 -- gains hors-ligne max 2h
Config.OfflineRate = 0.25 -- 25% du revenu normal

Config.FriendBonusPerFriend = 0.10 -- +10% par ami dans le serveur (pousse à inviter !)
Config.FriendBonusMax = 0.50

Config.VipCashBonus = 0.25

Config.DailyBaseReward = 500
Config.DailyIncomeMinutes = 3 -- récompense = 3 min de revenu x jour de série
Config.DailyMaxStreak = 7
Config.DailyCooldownHours = 20
Config.DailyStreakResetHours = 48

-- ------------------------------------------------------------
-- Base / vol
-- ------------------------------------------------------------
Config.BaseCount = 8 -- = nombre max de joueurs par serveur
Config.LockDuration = 60
Config.LockCooldown = 20
Config.JoinShieldSeconds = 90 -- bouclier quand on arrive
Config.StealHoldDuration = 1.2
Config.CarryWalkSpeed = 11
Config.DefaultWalkSpeed = 16
Config.FastWalkSpeed = 24
Config.SlapCooldown = 1.0
Config.SlapRange = 9
Config.SlapForce = 85

-- ------------------------------------------------------------
-- Tapis roulant
-- ------------------------------------------------------------
Config.ConveyorStartX = -150
Config.ConveyorEndX = 150
Config.ConveyorSpeed = 7
Config.SpawnInterval = 2.2

-- ------------------------------------------------------------
-- Événements serveur automatiques
-- ------------------------------------------------------------
Config.EventInterval = 12 * 60
Config.EventDuration = 3 * 60
Config.EventLuckMult = 3
Config.EventCashMult = 2

-- Météos spéciales (tirées au hasard avec les autres événements)
Config.Weathers = {
	LavaRain = { Title = "LAVA RAIN", Color = Color3.fromRGB(255, 110, 30) },
	GalaxyNight = { Title = "GALAXY NIGHT", Color = Color3.fromRGB(170, 110, 255) },
	Snowstorm = { Title = "SNOWSTORM", Color = Color3.fromRGB(190, 235, 255), Holiday = true },
}

-- ADMIN ABUSE : chaque semaine à heure fixe (UTC). Gros pic de joueurs !
-- WeekDay : 1 = dimanche, 7 = samedi
Config.AdminAbuse = {
	WeekDay = 7,
	HourUTC = 17,
	Duration = 30 * 60,
	Luck = 10, -- chance x10
	CashMult = 2,
	TopRarityMult = 25, -- Secret / OG x25 en plus
	SpawnInterval = 1.2, -- le tapis va plus vite
	WeatherEvery = 5 * 60, -- une nouvelle météo toutes les 5 min
}

-- Annonces dans TOUS les serveurs à partir de cette rareté (ordre)
Config.GlobalAnnounceOrder = 7

-- ------------------------------------------------------------
-- Raretés
-- ------------------------------------------------------------
Config.Rarities = {
	{ Name = "Common", Color = Color3.fromRGB(200, 200, 200), Weight = 1000, Size = 2.6, Order = 1 },
	{ Name = "Rare", Color = Color3.fromRGB(70, 150, 255), Weight = 300, Size = 3.0, Order = 2 },
	{ Name = "Epic", Color = Color3.fromRGB(180, 80, 255), Weight = 90, Size = 3.4, Order = 3 },
	{ Name = "Legendary", Color = Color3.fromRGB(255, 190, 40), Weight = 22, Size = 3.9, Order = 4 },
	{ Name = "Mythic", Color = Color3.fromRGB(255, 50, 80), Weight = 5, Size = 4.5, Order = 5 },
	{ Name = "Brainrot God", Color = Color3.fromRGB(255, 255, 255), Weight = 0.8, Size = 5.2, Order = 6, Gradient = "Rainbow" },
	{ Name = "Secret", Color = Color3.fromRGB(255, 255, 255), Weight = 0.12, Size = 6.0, Order = 7, Gradient = "Secret" },
	-- OG : ~1 chance sur 1 000 000 par apparition. Quasiment impossible.
	{ Name = "OG", Color = Color3.fromRGB(255, 255, 255), Weight = 0.0015, Size = 7.0, Order = 8, Gradient = "OG" },
	-- Rareté de Noël : n'apparaît que pendant l'événement
	{ Name = "Festive", Color = Color3.fromRGB(255, 60, 60), Weight = 30, Size = 4.2, Order = 5, Holiday = true, Gradient = "Festive" },
}
Config.RarityByName = {}
for _, r in Config.Rarities do
	Config.RarityByName[r.Name] = r
end

-- Dégradés animés des raretés spéciales
Config.Gradients = {
	Rainbow = { Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 220, 60), Color3.fromRGB(60, 255, 120), Color3.fromRGB(60, 160, 255), Color3.fromRGB(200, 80, 255) },
	Secret = { Color3.fromRGB(20, 20, 20), Color3.fromRGB(255, 255, 255), Color3.fromRGB(20, 20, 20) },
	OG = { Color3.fromRGB(255, 215, 0), Color3.fromRGB(0, 255, 255), Color3.fromRGB(255, 0, 200), Color3.fromRGB(255, 215, 0) },
	Festive = { Color3.fromRGB(230, 30, 45), Color3.fromRGB(255, 255, 255), Color3.fromRGB(30, 170, 70) },
}

-- Mutations (multiplient prix ET revenu)
-- Weather = poids pendant une météo spéciale (sinon Weight)
Config.Mutations = {
	{ Name = "Normal", Mult = 1, Weight = 1000 },
	{ Name = "Gold", Mult = 2, Weight = 60, Color = Color3.fromRGB(255, 205, 50), Material = Enum.Material.Foil },
	{ Name = "Diamond", Mult = 4, Weight = 15, Color = Color3.fromRGB(120, 240, 255), Material = Enum.Material.Glass },
	{ Name = "Lava", Mult = 6, Weight = 0, Weather = { LavaRain = 180 }, Color = Color3.fromRGB(255, 90, 20), Material = Enum.Material.CrackedLava },
	{ Name = "Rainbow", Mult = 10, Weight = 2, Material = Enum.Material.Neon },
	{ Name = "Galaxy", Mult = 15, Weight = 0.3, Weather = { GalaxyNight = 60 }, Color = Color3.fromRGB(90, 40, 200), Material = Enum.Material.Neon },
	-- Mutation de Noël (seulement pendant l'événement)
	{ Name = "Frozen", Mult = 3, Weight = 25, Weather = { Snowstorm = 200 }, Color = Color3.fromRGB(190, 235, 255), Material = Enum.Material.Ice, Holiday = true },
}
Config.MutationByName = {}
for _, m in Config.Mutations do
	Config.MutationByName[m.Name] = m
end

-- ------------------------------------------------------------
-- MONÉTISATION : crée ces Game Passes / Developer Products
-- sur create.roblox.com puis colle les IDs ici (0 = désactivé)
-- ------------------------------------------------------------
Config.GamePasses = {
	DoubleCash = { Id = 0, Name = "2x Cash", Desc = "Double all your income forever", Price = 199 },
	VIP = { Id = 0, Name = "VIP", Desc = "+25% cash, auto-collect, VIP tag", Price = 299 },
	ExtraSlots = { Id = 0, Name = "+5 Slots", Desc = "5 more brainrot slots in your base", Price = 149 },
	FastWalk = { Id = 0, Name = "Speed Boots", Desc = "Run faster to steal & escape", Price = 99 },
	-- NOËL
	FestivePass = { Id = 0, Name = "Festive Pass", Desc = "Exclusive Golden Reindeer + x2 gifts + snow trail", Price = 349, Festive = true },
}

Config.DevProducts = {
	CashSmall = { Id = 0, Name = "Cash Bag", Desc = "10 min of income (min $5K)", Price = 25, Minutes = 10, Min = 5000 },
	CashMedium = { Id = 0, Name = "Cash Chest", Desc = "1 hour of income (min $50K)", Price = 99, Minutes = 60, Min = 50000 },
	CashLarge = { Id = 0, Name = "Cash Vault", Desc = "8 hours of income (min $1M)", Price = 399, Minutes = 480, Min = 1000000 },
	ServerLuck = { Id = 0, Name = "Server Luck x3", Desc = "x3 luck for EVERYONE for 10 min", Price = 149, Duration = 600 },
	LuckyGoober = { Id = 0, Name = "Lucky Brainrot", Desc = "Instantly get an Epic or better", Price = 79 },
	InstantLock = { Id = 0, Name = "Instant Lock", Desc = "Lock your base now, no cooldown", Price = 15 },
	-- NOËL
	ChristmasPresent = { Id = 0, Name = "Christmas Present", Desc = "A random Festive brainrot (Babbo chance!)", Price = 99, Festive = true },
	Snowstorm = { Id = 0, Name = "Snowstorm", Desc = "x5 Festive spawns for EVERYONE for 10 min", Price = 199, Duration = 600, Festive = true },
	ChristmasBundle = { Id = 0, Name = "Christmas Bundle", Desc = "2h of income + 3 Festive brainrots", Price = 499, Minutes = 120, Min = 250000, Festive = true },
	FrozenTouch = { Id = 0, Name = "Frozen Touch", Desc = "Make your best Normal brainrot Frozen (x3)", Price = 129, Festive = true },
}

-- ------------------------------------------------------------
-- ÉVÉNEMENT DE NOËL
-- Mode = "auto" (du 1er décembre au 6 janvier), true (toujours), false (jamais)
-- ------------------------------------------------------------
Config.Christmas = {
	Mode = "auto",
	GiftInterval = 40, -- un cadeau tombe du ciel toutes les 40 s
	MaxGifts = 6,
	GiftCashSeconds = 45, -- un cadeau = 45 s de revenu (min 1000)
	GiftGooberChance = 0.12, -- 12% de chance d'avoir un Goober de Noël
	SnowstormFestiveMult = 5,
	AdventGooberDays = { [6] = true, [12] = true, [18] = true, [24] = true },
	AdventFinalGoober = "santagoober", -- cadeau du 25 décembre
	PassGoober = "goldenreindeer",
}

function Config.IsChristmas(): boolean
	local mode = Config.Christmas.Mode
	if mode ~= "auto" then
		return mode == true
	end
	local d = os.date("!*t")
	return d.month == 12 or (d.month == 1 and d.day <= 6)
end

return Config
