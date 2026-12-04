--!nocheck
-- Liste des Goobers (créatures originales). Income = $ par seconde.
local Goobers = {}

Goobers.List = {
	-- Common
	{ Id = "blobby", Name = "Blobby", Rarity = "Common", Price = 25, Income = 1, Color = Color3.fromRGB(120, 200, 255) },
	{ Id = "pebblo", Name = "Pebblo", Rarity = "Common", Price = 60, Income = 2, Color = Color3.fromRGB(150, 140, 130) },
	{ Id = "snorkle", Name = "Snorkle", Rarity = "Common", Price = 150, Income = 4, Color = Color3.fromRGB(255, 150, 170), Hat = Color3.fromRGB(255, 230, 0) },
	-- Uncommon
	{ Id = "wobblecat", Name = "Wobblecat", Rarity = "Uncommon", Price = 400, Income = 9, Color = Color3.fromRGB(255, 160, 60), Ears = true },
	{ Id = "toastini", Name = "Toastini", Rarity = "Uncommon", Price = 900, Income = 18, Color = Color3.fromRGB(225, 170, 100) },
	{ Id = "mopsy", Name = "Mopsy", Rarity = "Uncommon", Price = 2000, Income = 35, Color = Color3.fromRGB(240, 240, 220), Hat = Color3.fromRGB(80, 80, 255) },
	-- Rare
	{ Id = "glorpus", Name = "Glorpus", Rarity = "Rare", Price = 5000, Income = 80, Color = Color3.fromRGB(90, 230, 90) },
	{ Id = "banditbanana", Name = "Bandit Banana", Rarity = "Rare", Price = 12000, Income = 170, Color = Color3.fromRGB(255, 230, 60), Hat = Color3.fromRGB(30, 30, 30) },
	{ Id = "captainfluff", Name = "Captain Fluff", Rarity = "Rare", Price = 28000, Income = 350, Color = Color3.fromRGB(255, 255, 255), Ears = true, Hat = Color3.fromRGB(20, 40, 120) },
	-- Epic
	{ Id = "spaghettovolante", Name = "Spaghetto Volante", Rarity = "Epic", Price = 75000, Income = 800, Color = Color3.fromRGB(250, 210, 120), Hat = Color3.fromRGB(220, 40, 30) },
	{ Id = "duckzilla", Name = "Duckzilla", Rarity = "Epic", Price = 180000, Income = 1700, Color = Color3.fromRGB(255, 220, 0) },
	{ Id = "sirwiggles", Name = "Sir Wiggles", Rarity = "Epic", Price = 400000, Income = 3500, Color = Color3.fromRGB(200, 120, 255), Hat = Color3.fromRGB(255, 215, 0) },
	-- Legendary
	{ Id = "turbotortellini", Name = "Turbo Tortellini", Rarity = "Legendary", Price = 1200000, Income = 9000, Color = Color3.fromRGB(255, 200, 90), Hat = Color3.fromRGB(255, 50, 50) },
	{ Id = "chefkaboom", Name = "Chef Kaboom", Rarity = "Legendary", Price = 3000000, Income = 20000, Color = Color3.fromRGB(255, 120, 60), Hat = Color3.fromRGB(255, 255, 255) },
	{ Id = "discollama", Name = "Disco Llamarama", Rarity = "Legendary", Price = 8000000, Income = 48000, Color = Color3.fromRGB(255, 100, 220), Ears = true },
	-- Mythic
	{ Id = "cosmonoodle", Name = "Cosmo Noodle", Rarity = "Mythic", Price = 25000000, Income = 130000, Color = Color3.fromRGB(60, 40, 140), Hat = Color3.fromRGB(0, 255, 255) },
	{ Id = "grandgloop", Name = "Grand Gloop", Rarity = "Mythic", Price = 70000000, Income = 320000, Color = Color3.fromRGB(0, 200, 140), Ears = true },
	-- Secret
	{ Id = "gooberking", Name = "The Goober King", Rarity = "Secret", Price = 300000000, Income = 1200000, Color = Color3.fromRGB(255, 215, 0), Hat = Color3.fromRGB(180, 0, 255) },
	-- FESTIVE (Noël) — Weight = chance relative dans la rareté, 0 = jamais sur le tapis
	{ Id = "snowgoob", Name = "Snowgoob", Rarity = "Festive", Price = 50000, Income = 600, Color = Color3.fromRGB(250, 250, 255), Hat = Color3.fromRGB(220, 30, 40), Weight = 1 },
	{ Id = "gingergus", Name = "Gingerbread Gus", Rarity = "Festive", Price = 250000, Income = 2600, Color = Color3.fromRGB(170, 100, 50), Weight = 1 },
	{ Id = "elfiejingles", Name = "Elfie Jingles", Rarity = "Festive", Price = 900000, Income = 8000, Color = Color3.fromRGB(60, 200, 90), Ears = true, Hat = Color3.fromRGB(30, 140, 50), Weight = 0.8 },
	{ Id = "rudolfo", Name = "Rudolfo", Rarity = "Festive", Price = 4000000, Income = 30000, Color = Color3.fromRGB(140, 90, 50), Ears = true, Weight = 0.5 },
	{ Id = "presentmimic", Name = "Present Mimic", Rarity = "Festive", Price = 15000000, Income = 95000, Color = Color3.fromRGB(220, 30, 50), Hat = Color3.fromRGB(255, 215, 0), Weight = 0.25 },
	{ Id = "santagoober", Name = "Santa Goober", Rarity = "Festive", Price = 120000000, Income = 600000, Color = Color3.fromRGB(230, 30, 40), Hat = Color3.fromRGB(255, 255, 255), Weight = 0.04 },
	{ Id = "goldenreindeer", Name = "Golden Reindeer", Rarity = "Festive", Price = 40000000, Income = 200000, Color = Color3.fromRGB(255, 200, 40), Ears = true, Weight = 0 },
	{ Id = "glitchy", Name = "Glitchy", Rarity = "Secret", Price = 1000000000, Income = 3500000, Color = Color3.fromRGB(30, 255, 60), Ears = true },
}

Goobers.ById = {}
Goobers.ByRarity = {}
for _, g in Goobers.List do
	Goobers.ById[g.Id] = g
	Goobers.ByRarity[g.Rarity] = Goobers.ByRarity[g.Rarity] or {}
	table.insert(Goobers.ByRarity[g.Rarity], g)
end

return Goobers
