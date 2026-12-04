--!nocheck
-- ============================================================
--  LES BRAINROTS (créatures 100% originales, style "brainrot" italien)
--  Income = $ par seconde. Weight = chance relative dans sa rareté.
--
--  Chaque créature est construite en 3D à partir de ces options :
--   Body  : "ball" | "block" | "tube" | "long"
--   Legs  : "sneakers" | "stubby" | "tall" | "none" (flotte)
--   Hat   : "crown" | "chef" | "cap" | "tophat" | "halo" | "santa" | "helmet" | "horns"
--   Face  : "happy" | "angry" | "shades" | "mustache" | "teeth" | "derp"
--   Arms / Wings / Fin / Tail / Spots / Stripes / Propeller : true
--   Material : matériau du corps (Metal, Neon, Glass...)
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
		Body = "tube", Color = C(255, 225, 60), Color2 = C(120, 90, 30), Legs = "sneakers", Face = "mustache" },
	{ Id = "tazzone", Name = "Tazzone Saltellone", Rarity = "Common", Price = 80, Income = 3,
		Body = "tube", Color = C(250, 250, 250), Color2 = C(120, 70, 40), Legs = "tall", Arms = true, Face = "happy", Stripes = true },
	{ Id = "ciabattino", Name = "Ciabattino Corridore", Rarity = "Common", Price = 200, Income = 6,
		Body = "long", Color = C(90, 160, 255), Color2 = C(255, 255, 255), Legs = "sneakers", Face = "derp" },
	{ Id = "pomodorino", Name = "Pomodorino Arrabbiato", Rarity = "Common", Price = 500, Income = 12,
		Body = "ball", Color = C(230, 40, 40), Color2 = C(40, 160, 60), Legs = "stubby", Face = "angry", Fin = true },

	-- ===== RARE =====
	{ Id = "polpo", Name = "Polpo Pompiere", Rarity = "Rare", Price = 1500, Income = 30,
		Body = "ball", Color = C(255, 120, 160), Color2 = C(220, 30, 30), Legs = "tall", Arms = true, Hat = "cap", Face = "happy" },
	{ Id = "gattostiera", Name = "Gatto Tostapane", Rarity = "Rare", Price = 4000, Income = 70,
		Body = "block", Color = C(190, 190, 200), Color2 = C(255, 150, 60), Material = M.Metal, Legs = "stubby", Hat = "horns", Face = "derp" },
	{ Id = "frigorifero", Name = "Frigorifero Furioso", Rarity = "Rare", Price = 10000, Income = 150,
		Body = "block", Color = C(235, 240, 245), Color2 = C(60, 60, 70), Material = M.Metal, Legs = "sneakers", Arms = true, Face = "angry", Stripes = true },

	-- ===== EPIC =====
	{ Id = "ranaravioli", Name = "Rana Raviolona", Rarity = "Epic", Price = 30000, Income = 400,
		Body = "ball", Color = C(80, 200, 90), Color2 = C(250, 210, 120), Legs = "stubby", Hat = "chef", Face = "happy" },
	{ Id = "pinguinopiano", Name = "Pinguino Pianoforte", Rarity = "Epic", Price = 80000, Income = 900,
		Body = "tube", Color = C(30, 30, 40), Color2 = C(250, 250, 250), Legs = "stubby", Wings = true, Hat = "tophat", Face = "shades", Stripes = true },
	{ Id = "cactusso", Name = "Cactusso Cantante", Rarity = "Epic", Price = 200000, Income = 2000,
		Body = "tube", Color = C(60, 170, 80), Color2 = C(255, 120, 200), Legs = "sneakers", Arms = true, Hat = "cap", Face = "teeth", Spots = true },

	-- ===== LEGENDARY =====
	{ Id = "elicotterino", Name = "Elicotterino Tortellino", Rarity = "Legendary", Price = 600000, Income = 5000,
		Body = "ball", Color = C(250, 200, 110), Color2 = C(220, 60, 40), Legs = "none", Propeller = true, Face = "shades", Tail = true },
	{ Id = "muccavolante", Name = "Mucca Mozzarella Volante", Rarity = "Legendary", Price = 1500000, Income = 11000,
		Body = "long", Color = C(250, 250, 250), Color2 = C(30, 30, 30), Legs = "tall", Wings = true, Hat = "horns", Face = "derp", Spots = true, Tail = true },
	{ Id = "lampadina", Name = "Lampadina Lupacchiotto", Rarity = "Legendary", Price = 4000000, Income = 26000,
		Body = "ball", Color = C(255, 240, 150), Color2 = C(120, 120, 130), Material = M.Neon, Legs = "sneakers", Hat = "horns", Face = "teeth", Tail = true },

	-- ===== MYTHIC =====
	{ Id = "dinodisco", Name = "Dinosauro Discoteca", Rarity = "Mythic", Price = 12000000, Income = 70000,
		Body = "long", Color = C(90, 220, 120), Color2 = C(255, 60, 200), Legs = "tall", Arms = true, Hat = "crown", Face = "shades", Fin = true, Tail = true, Spots = true },
	{ Id = "astrolasagna", Name = "Astronauta Lasagnone", Rarity = "Mythic", Price = 35000000, Income = 180000,
		Body = "block", Color = C(230, 150, 70), Color2 = C(200, 40, 30), Legs = "sneakers", Arms = true, Hat = "helmet", Face = "happy", Stripes = true },

	-- ===== BRAINROT GOD =====
	{ Id = "vulcano", Name = "Vulcano Vongolone", Rarity = "Brainrot God", Price = 100000000, Income = 450000,
		Body = "tube", Color = C(90, 60, 50), Color2 = C(255, 90, 20), Material = M.Basalt, Legs = "tall", Arms = true, Hat = "horns", Face = "angry", Stripes = true, Tail = true },
	{ Id = "respaghettone", Name = "Re Spaghettone", Rarity = "Brainrot God", Price = 300000000, Income = 1200000,
		Body = "ball", Color = C(250, 215, 110), Color2 = C(220, 40, 30), Legs = "sneakers", Arms = true, Hat = "crown", Face = "mustache", Wings = true },

	-- ===== SECRET =====
	{ Id = "fantasmino", Name = "Fantasmino Fettuccino", Rarity = "Secret", Price = 1000000000, Income = 3500000,
		Body = "ball", Color = C(235, 240, 255), Color2 = C(120, 200, 255), Material = M.Glass, Legs = "none", Arms = true, Hat = "halo", Face = "derp", Tail = true },
	{ Id = "robottone", Name = "Robottone Risottone", Rarity = "Secret", Price = 3500000000, Income = 10000000,
		Body = "block", Color = C(120, 130, 150), Color2 = C(0, 255, 200), Material = M.DiamondPlate, Legs = "tall", Arms = true, Hat = "horns", Face = "shades", Propeller = true, Stripes = true },

	-- ===== OG (quasiment impossible) =====
	{ Id = "gooberissimo", Name = "Il Gooberissimo Supremo", Rarity = "OG", Price = 25000000000, Income = 60000000,
		Body = "ball", Color = C(255, 215, 0), Color2 = C(0, 255, 255), Material = M.Foil, Legs = "sneakers", Arms = true, Wings = true, Hat = "crown", Face = "shades", Tail = true, Spots = true },

	-- ===== FESTIVE (Noël) — Weight 0 = jamais sur le tapis =====
	{ Id = "snowgoob", Name = "Pupazzo Panettone", Rarity = "Festive", Price = 50000, Income = 600, Weight = 1,
		Body = "ball", Color = C(250, 250, 255), Color2 = C(220, 30, 40), Material = M.Snow, Legs = "stubby", Hat = "santa", Face = "happy", Arms = true },
	{ Id = "gingergus", Name = "Biscottino Zenzerino", Rarity = "Festive", Price = 250000, Income = 2600, Weight = 1,
		Body = "block", Color = C(170, 100, 50), Color2 = C(255, 255, 255), Legs = "sneakers", Arms = true, Face = "happy", Stripes = true },
	{ Id = "elfiejingles", Name = "Elfo Campanello", Rarity = "Festive", Price = 900000, Income = 8000, Weight = 0.8,
		Body = "tube", Color = C(60, 200, 90), Color2 = C(220, 30, 40), Legs = "tall", Arms = true, Hat = "santa", Face = "teeth" },
	{ Id = "rudolfo", Name = "Rennardo Nasone", Rarity = "Festive", Price = 4000000, Income = 30000, Weight = 0.5,
		Body = "long", Color = C(140, 90, 50), Color2 = C(255, 40, 40), Legs = "tall", Hat = "horns", Face = "derp", Tail = true },
	{ Id = "presentmimic", Name = "Regalo Mordicchio", Rarity = "Festive", Price = 15000000, Income = 95000, Weight = 0.25,
		Body = "block", Color = C(220, 30, 50), Color2 = C(255, 215, 0), Legs = "stubby", Face = "teeth", Stripes = true },
	{ Id = "santagoober", Name = "Babbo Gooberone", Rarity = "Festive", Price = 120000000, Income = 600000, Weight = 0.04,
		Body = "ball", Color = C(230, 30, 40), Color2 = C(255, 255, 255), Legs = "sneakers", Arms = true, Hat = "santa", Face = "mustache" },
	{ Id = "goldenreindeer", Name = "Renna d'Oro", Rarity = "Festive", Price = 40000000, Income = 200000, Weight = 0,
		Body = "long", Color = C(255, 200, 40), Color2 = C(255, 255, 255), Material = M.Foil, Legs = "tall", Hat = "horns", Face = "shades", Wings = true, Tail = true },
}

Goobers.ById = {}
Goobers.ByRarity = {}
for _, g in Goobers.List do
	Goobers.ById[g.Id] = g
	Goobers.ByRarity[g.Rarity] = Goobers.ByRarity[g.Rarity] or {}
	table.insert(Goobers.ByRarity[g.Rarity], g)
end

return Goobers
