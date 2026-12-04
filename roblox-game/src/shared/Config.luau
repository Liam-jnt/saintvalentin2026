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

-- ------------------------------------------------------------
-- Raretés
-- ------------------------------------------------------------
Config.Rarities = {
	{ Name = "Common", Color = Color3.fromRGB(200, 200, 200), Weight = 100, Size = 2.6, Order = 1 },
	{ Name = "Uncommon", Color = Color3.fromRGB(90, 220, 110), Weight = 40, Size = 3.0, Order = 2 },
	{ Name = "Rare", Color = Color3.fromRGB(70, 150, 255), Weight = 15, Size = 3.4, Order = 3 },
	{ Name = "Epic", Color = Color3.fromRGB(180, 80, 255), Weight = 5, Size = 3.9, Order = 4 },
	{ Name = "Legendary", Color = Color3.fromRGB(255, 190, 40), Weight = 1.2, Size = 4.5, Order = 5 },
	{ Name = "Mythic", Color = Color3.fromRGB(255, 60, 90), Weight = 0.25, Size = 5.2, Order = 6 },
	{ Name = "Secret", Color = Color3.fromRGB(20, 20, 20), Weight = 0.04, Size = 6.0, Order = 7 },
}
Config.RarityByName = {}
for _, r in Config.Rarities do
	Config.RarityByName[r.Name] = r
end

-- Mutations (multiplient prix ET revenu)
Config.Mutations = {
	{ Name = "Normal", Mult = 1, Weight = 1000 },
	{ Name = "Gold", Mult = 2, Weight = 60, Color = Color3.fromRGB(255, 205, 50), Material = Enum.Material.Foil },
	{ Name = "Diamond", Mult = 5, Weight = 12, Color = Color3.fromRGB(120, 240, 255), Material = Enum.Material.Glass },
	{ Name = "Rainbow", Mult = 10, Weight = 2, Material = Enum.Material.Neon },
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
	ExtraSlots = { Id = 0, Name = "+5 Slots", Desc = "5 more goober slots in your base", Price = 149 },
	FastWalk = { Id = 0, Name = "Speed Boots", Desc = "Run faster to steal & escape", Price = 99 },
}

Config.DevProducts = {
	CashSmall = { Id = 0, Name = "Cash Bag", Desc = "10 min of income (min $5K)", Price = 25, Minutes = 10, Min = 5000 },
	CashMedium = { Id = 0, Name = "Cash Chest", Desc = "1 hour of income (min $50K)", Price = 99, Minutes = 60, Min = 50000 },
	CashLarge = { Id = 0, Name = "Cash Vault", Desc = "8 hours of income (min $1M)", Price = 399, Minutes = 480, Min = 1000000 },
	ServerLuck = { Id = 0, Name = "Server Luck x3", Desc = "x3 luck for EVERYONE for 10 min", Price = 149, Duration = 600 },
	LuckyGoober = { Id = 0, Name = "Lucky Goober", Desc = "Instantly get an Epic or better", Price = 79 },
	InstantLock = { Id = 0, Name = "Instant Lock", Desc = "Lock your base now, no cooldown", Price = 15 },
}

return Config
