--!nocheck
-- ============================================================
--  LES BRAINROTS (créatures 100% originales, style "brainrot" italien)
--  Income = $ par seconde. Weight = chance relative dans sa rareté.
--
--  Chaque créature est construite en 3D à partir de ces options :
--   Rig   : "human" (vrai corps) | "legs" (objet sur jambes) | "float" (flotte)
--   Head  : fruit, person, snowman, banana, cup, bread, toaster, fridge, octopus,
--           frog, penguin, cactus, shark, helicopter, cow, bulb, dino, helmet,
--           volcano, spaghetti, ghost, robot, gift, planet, diamond
--   Hat   : crown, chef, cap, tophat, halo, santa, horns, antlers, sombrero, headphones
--   Face  : happy, angry, shades, mustache, teeth, derp, crazy
--   Shirt / Pants / Shoes / Gloves / Accent : couleurs des vêtements
--   Wings / Cape / Arms / Spots / Stripes / Beard / RedNose : true
--
--  Astuce : mets un vrai modèle 3D dans ReplicatedStorage > GooberModels
--  avec le même nom que l'Id, il remplacera automatiquement la version en blocs.
-- ============================================================
local Goobers = {}

local C = Color3.fromRGB
local M = Enum.Material

Goobers.List = {
	-- ===== COMMON =====
	{ Id = "bananito", Name = "Bananito Baffuto", Rarity = "Common", Price = 25, Income = 1,
		Rig = "human", Head = "banana", Color = C(255, 225, 60), Color2 = C(110, 80, 30), Face = "mustache",
		Shirt = C(60, 140, 255), Pants = C(40, 50, 90), Shoes = C(255, 70, 70), Accent = C(255, 230, 80) },
	{ Id = "tazzone", Name = "Cappuccina Saltellina", Rarity = "Common", Price = 80, Income = 3,
		Rig = "legs", Head = "cup", Color = C(250, 250, 250), Color2 = C(120, 70, 40), Face = "happy", Arms = true,
		Pants = C(255, 160, 200), Shoes = C(255, 110, 180) },
	{ Id = "ciabattino", Name = "Ciabattino Corridore", Rarity = "Common", Price = 200, Income = 6,
		Rig = "legs", Head = "bread", Color = C(230, 180, 110), Color2 = C(170, 110, 50), Face = "derp",
		Pants = C(80, 80, 95), Shoes = C(60, 200, 255), HeadScale = 1.1 },
	{ Id = "anguriello", Name = "Anguriello Rotolone", Rarity = "Common", Price = 350, Income = 9,
		Rig = "legs", Head = "fruit", Color = C(60, 170, 70), Color2 = C(30, 110, 40), Stripes = true, Face = "crazy", Arms = true,
		Pants = C(230, 60, 80), Shoes = C(255, 255, 255) },
	{ Id = "pomodorino", Name = "Pomodorino Arrabbiato", Rarity = "Common", Price = 500, Income = 12,
		Rig = "human", Head = "fruit", Color = C(235, 45, 40), Color2 = C(40, 160, 60), Face = "angry",
		Shirt = C(255, 255, 255), Pants = C(60, 160, 70), Shoes = C(30, 30, 30), Accent = C(235, 45, 40) },

	-- ===== RARE =====
	{ Id = "polpo", Name = "Polpo Pompiere", Rarity = "Rare", Price = 1500, Income = 30,
		Rig = "float", Head = "octopus", Color = C(255, 120, 170), Color2 = C(220, 30, 30), Hat = "cap", Face = "happy", Arms = true, Gloves = C(255, 230, 80) },
	{ Id = "gattostiera", Name = "Gatto Tostapane", Rarity = "Rare", Price = 4000, Income = 70,
		Rig = "human", Head = "toaster", Color = C(200, 205, 215), Color2 = C(255, 150, 60), Face = "derp",
		Shirt = C(255, 150, 60), Pants = C(50, 50, 60), Shoes = C(255, 255, 255), Accent = C(255, 255, 255) },
	{ Id = "frigorifero", Name = "Frigorifero Furioso", Rarity = "Rare", Price = 10000, Income = 150,
		Rig = "human", Head = "fridge", Color = C(235, 242, 250), Color2 = C(60, 60, 70), Face = "angry", HeadScale = 0.95,
		Shirt = C(40, 40, 50), Pants = C(70, 110, 200), Shoes = C(255, 220, 40), Accent = C(120, 220, 255) },

	-- ===== EPIC =====
	{ Id = "ranaravioli", Name = "Rana Raviolona", Rarity = "Epic", Price = 30000, Income = 400,
		Rig = "human", Head = "frog", Color = C(90, 210, 90), Color2 = C(240, 230, 150), Hat = "chef",
		Shirt = C(250, 250, 250), Pants = C(220, 50, 50), Shoes = C(30, 30, 30), Accent = C(220, 50, 50) },
	{ Id = "pinguinopiano", Name = "Pinguino Pianoforte", Rarity = "Epic", Price = 80000, Income = 900,
		Rig = "legs", Head = "penguin", Color = C(35, 35, 50), Color2 = C(250, 250, 250), Hat = "tophat", Face = "shades",
		Pants = C(35, 35, 50), Shoes = C(255, 150, 30), HeadScale = 1.05 },
	{ Id = "cactusso", Name = "Cactusso Cantante", Rarity = "Epic", Price = 200000, Income = 2000,
		Rig = "legs", Head = "cactus", Color = C(70, 180, 90), Color2 = C(255, 90, 200), Hat = "sombrero", Face = "teeth",
		Pants = C(60, 90, 200), Shoes = C(255, 230, 60) },
	{ Id = "squalino", Name = "Squalino Scarpino", Rarity = "Epic", Price = 400000, Income = 3500,
		Rig = "legs", Head = "shark", Color = C(90, 150, 220), Color2 = C(245, 250, 255), Face = "teeth",
		Pants = C(90, 150, 220), Shoes = C(60, 100, 255), HeadScale = 1.1 },

	-- ===== LEGENDARY =====
	{ Id = "elicotterino", Name = "Elicotterino Tortellino", Rarity = "Legendary", Price = 600000, Income = 5000,
		Rig = "legs", Head = "helicopter", Color = C(255, 200, 60), Color2 = C(220, 60, 40), Face = "shades",
		Pants = C(220, 60, 40), Shoes = C(30, 30, 30) },
	{ Id = "muccavolante", Name = "Mucca Mozzarella Volante", Rarity = "Legendary", Price = 1500000, Income = 11000,
		Rig = "human", Head = "cow", Color = C(250, 250, 250), Color2 = C(30, 30, 30), Spots = true, Hat = "horns", Face = "derp", Wings = true,
		Shirt = C(120, 200, 255), Pants = C(40, 40, 50), Shoes = C(255, 90, 160), Accent = C(255, 255, 255) },
	{ Id = "lampadina", Name = "Lampadina Lupacchiotto", Rarity = "Legendary", Price = 4000000, Income = 26000,
		Rig = "human", Head = "bulb", Color = C(255, 240, 140), Color2 = C(120, 120, 130), Face = "teeth",
		Shirt = C(30, 30, 40), Pants = C(30, 30, 40), Shoes = C(255, 255, 255), Accent = C(255, 230, 80) },

	-- ===== MYTHIC =====
	{ Id = "dinodisco", Name = "Dinosauro Discoteca", Rarity = "Mythic", Price = 12000000, Income = 70000,
		Rig = "human", Head = "dino", Color = C(90, 220, 120), Color2 = C(255, 60, 200), Face = "shades", Hat = "headphones",
		Shirt = C(255, 60, 200), ShirtMaterial = M.Foil, Pants = C(250, 250, 250), Shoes = C(255, 215, 0), Accent = C(0, 255, 255) },
	{ Id = "astrolasagna", Name = "Astronauta Lasagnone", Rarity = "Mythic", Price = 35000000, Income = 180000,
		Rig = "human", Head = "helmet", Color = C(245, 245, 250), Color2 = C(255, 120, 40), Face = "happy",
		Shirt = C(245, 245, 250), Pants = C(245, 245, 250), Shoes = C(120, 120, 140), Accent = C(255, 120, 40) },
	{ Id = "cappuccinja", Name = "Cappuccinja Assassina", Rarity = "Mythic", Price = 60000000, Income = 300000,
		Rig = "human", Head = "cup", Color = C(40, 40, 50), Color2 = C(120, 70, 40), Face = "angry", Hat = "headphones", Cape = true, CapeColor = C(30, 30, 40),
		Shirt = C(30, 30, 40), Pants = C(30, 30, 40), Shoes = C(220, 30, 50), Accent = C(220, 30, 50), Gloves = C(30, 30, 40) },

	-- ===== BRAINROT GOD =====
	{ Id = "vulcano", Name = "Vulcano Vongolone", Rarity = "Brainrot God", Price = 100000000, Income = 450000,
		Rig = "human", Head = "volcano", Color = C(90, 60, 55), Color2 = C(255, 90, 20), Face = "angry",
		Shirt = C(255, 90, 20), ShirtMaterial = M.CrackedLava, Pants = C(50, 40, 40), Shoes = C(255, 200, 40), Accent = C(255, 220, 60) },
	{ Id = "respaghettone", Name = "Re Spaghettone", Rarity = "Brainrot God", Price = 300000000, Income = 1200000,
		Rig = "human", Head = "spaghetti", Color = C(250, 215, 110), Color2 = C(220, 40, 30), Hat = "crown", Face = "mustache", Cape = true,
		Shirt = C(150, 30, 200), Pants = C(250, 250, 250), Shoes = C(255, 215, 0), Accent = C(255, 215, 0) },
	{ Id = "dragonissimo", Name = "Dragonissimo Pizzaiolo", Rarity = "Brainrot God", Price = 600000000, Income = 2200000,
		Rig = "human", Head = "dino", Color = C(220, 40, 40), Color2 = C(255, 200, 40), Hat = "horns", Face = "teeth", Wings = true, WingColor = C(255, 120, 40),
		Shirt = C(30, 30, 30), Pants = C(220, 40, 40), Shoes = C(255, 200, 40), Accent = C(255, 120, 40) },

	-- ===== SECRET =====
	{ Id = "fantasmino", Name = "Fantasmino Fettuccino", Rarity = "Secret", Price = 1000000000, Income = 3500000,
		Rig = "float", Head = "ghost", Color = C(235, 240, 255), Color2 = C(120, 200, 255), Hat = "halo", Face = "derp", Arms = true, Gloves = C(200, 230, 255) },
	{ Id = "robottone", Name = "Robottone Risottone", Rarity = "Secret", Price = 3500000000, Income = 10000000,
		Rig = "human", Head = "robot", Color = C(130, 140, 160), Color2 = C(0, 255, 200),
		Shirt = C(90, 95, 110), ShirtMaterial = M.DiamondPlate, Pants = C(60, 60, 70), Shoes = C(0, 255, 200), Accent = C(0, 255, 200), Gloves = C(150, 150, 165) },
	{ Id = "squaloombra", Name = "Squalo Ombra Supremo", Rarity = "Secret", Price = 7000000000, Income = 18000000,
		Rig = "legs", Head = "shark", Color = C(30, 30, 40), Color2 = C(255, 30, 60), Material = M.Slate, Face = "angry", HeadScale = 1.2, Arms = true,
		Pants = C(30, 30, 40), Shoes = C(255, 30, 60), Gloves = C(255, 30, 60) },

	-- ===== OG (1 chance sur 1 million) =====
	{ Id = "gooberissimo", Name = "Il Gooberissimo Supremo", Rarity = "OG", Price = 25000000000, Income = 60000000,
		Rig = "human", Head = "shark", Color = C(255, 205, 40), Color2 = C(255, 250, 220), Material = M.Foil, Hat = "crown", Face = "shades",
		Wings = true, WingColor = C(255, 230, 120), Cape = true, CapeColor = C(200, 20, 40),
		Shirt = C(255, 255, 255), Pants = C(255, 205, 40), Shoes = C(0, 220, 255), Accent = C(0, 220, 255), Gloves = C(255, 215, 0) },

	-- ===== CELESTIAL (1 chance sur 5 millions) =====
	{ Id = "angelotto", Name = "Angelotto Diamantino", Rarity = "Celestial", Price = 150000000000, Income = 300000000,
		Rig = "human", Head = "diamond", Color = C(170, 240, 255), Color2 = C(255, 120, 255), Hat = "halo", Face = "happy",
		Wings = true, WingColor = C(200, 245, 255),
		Shirt = C(250, 250, 255), ShirtMaterial = M.Glass, Pants = C(200, 235, 255), Shoes = C(255, 150, 255), Accent = C(170, 240, 255) },
	{ Id = "pianetino", Name = "Pianetino Saturnino", Rarity = "Celestial", Price = 400000000000, Income = 750000000,
		Rig = "float", Head = "planet", Color = C(255, 170, 80), Color2 = C(120, 220, 255), Face = "crazy", Arms = true, HeadScale = 1.1, Gloves = C(255, 240, 200) },

	-- ===== INFINITY (1 chance sur 50 millions) =====
	{ Id = "infinitissimo", Name = "L'INFINITISSIMO", Rarity = "Infinity", Price = 2000000000000, Income = 4000000000,
		Rig = "human", Head = "planet", Color = C(110, 40, 220), Color2 = C(0, 255, 255), Material = M.Neon, Hat = "crown", Face = "shades",
		Wings = true, WingColor = C(255, 80, 220), Cape = true, CapeColor = C(20, 10, 40),
		Shirt = C(20, 10, 40), ShirtMaterial = M.Neon, Pants = C(10, 10, 20), Shoes = C(255, 215, 0), Accent = C(0, 255, 255), Gloves = C(255, 215, 0) },

	-- ===== FESTIVE (Noël) — Weight 0 = jamais sur le tapis =====
	{ Id = "snowgoob", Name = "Pupazzo Panettone", Rarity = "Festive", Price = 50000, Income = 600, Weight = 1,
		Rig = "legs", Head = "snowman", Color = C(250, 250, 255), Color2 = C(220, 30, 40), Material = M.Snow, Hat = "tophat", Face = "happy", Arms = true,
		Pants = C(220, 30, 40), Shoes = C(40, 40, 40), Gloves = C(220, 30, 40) },
	{ Id = "gingergus", Name = "Biscottino Zenzerino", Rarity = "Festive", Price = 250000, Income = 2600, Weight = 1,
		Rig = "human", Head = "person", Color = C(185, 115, 60), Color2 = C(255, 255, 255), Face = "happy",
		Shirt = C(185, 115, 60), Pants = C(185, 115, 60), Shoes = C(255, 255, 255), Accent = C(255, 255, 255), Gloves = C(185, 115, 60) },
	{ Id = "elfiejingles", Name = "Elfo Campanello", Rarity = "Festive", Price = 900000, Income = 8000, Weight = 0.8,
		Rig = "human", Head = "person", Color = C(255, 215, 185), Color2 = C(60, 200, 90), Hat = "santa", Face = "teeth",
		Shirt = C(60, 200, 90), Pants = C(220, 30, 40), Shoes = C(60, 200, 90), Accent = C(255, 215, 0) },
	{ Id = "rudolfo", Name = "Rennardo Nasone", Rarity = "Festive", Price = 4000000, Income = 30000, Weight = 0.5,
		Rig = "legs", Head = "cow", Color = C(150, 95, 55), Color2 = C(100, 60, 30), RedNose = true, Hat = "antlers", Face = "derp",
		Pants = C(150, 95, 55), Shoes = C(220, 30, 40) },
	{ Id = "presentmimic", Name = "Regalo Mordicchio", Rarity = "Festive", Price = 15000000, Income = 95000, Weight = 0.25,
		Rig = "human", Head = "gift", Color = C(220, 30, 50), Color2 = C(255, 215, 0), Face = "teeth",
		Shirt = C(30, 140, 60), Pants = C(220, 30, 50), Shoes = C(255, 215, 0), Accent = C(255, 215, 0) },
	{ Id = "santagoober", Name = "Babbo Gooberone", Rarity = "Festive", Price = 120000000, Income = 600000, Weight = 0.04,
		Rig = "human", Head = "person", Color = C(255, 215, 185), Color2 = C(255, 255, 255), Beard = true, Hat = "santa", Face = "happy",
		Shirt = C(220, 30, 40), Pants = C(220, 30, 40), Shoes = C(30, 30, 30), Accent = C(255, 255, 255), Gloves = C(30, 30, 30), HeadScale = 1.1 },
	{ Id = "goldenreindeer", Name = "Renna d'Oro", Rarity = "Festive", Price = 40000000, Income = 200000, Weight = 0,
		Rig = "human", Head = "cow", Color = C(255, 200, 40), Color2 = C(255, 255, 255), Material = M.Foil, Hat = "antlers", Face = "shades", Wings = true, WingColor = C(255, 230, 120),
		Shirt = C(255, 255, 255), Pants = C(255, 200, 40), Shoes = C(220, 30, 40), Accent = C(255, 200, 40) },
}

Goobers.ById = {}
Goobers.ByRarity = {}
for _, g in Goobers.List do
	Goobers.ById[g.Id] = g
	Goobers.ByRarity[g.Rarity] = Goobers.ByRarity[g.Rarity] or {}
	table.insert(Goobers.ByRarity[g.Rarity], g)
end

return Goobers
