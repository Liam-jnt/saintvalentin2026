--!nocheck
-- ============================================================
--  BRAINROT RIG : construit des personnages façon "brainrot"
--  = un objet absurde en guise de tête (requin, tasse, frigo, banane...)
--  posé sur un VRAI corps (baskets, jambes, t-shirt, bras, gants)
--
--  Rig :  "human" (corps complet) | "legs" (objet sur 2 jambes) | "float" (flotte)
--  Head : voir HEADS plus bas
--  Couleurs : Color / Color2 (tête), Shirt, Pants, Shoes, Gloves
--  Bonus : Hat, Face, Wings, Cape, Arms (pour "legs"/"float"), HeadScale
-- ============================================================
local Rig = {}

local V = Vector3.new
local CF = CFrame.new
local C = Color3.fromRGB
local M = Enum.Material
local SMOOTH = M.SmoothPlastic
local UP = CFrame.Angles(0, 0, math.pi / 2) -- cylindre vertical
local ALONG_Z = CFrame.Angles(0, math.pi / 2, 0) -- cylindre le long de Z

local BLACK = C(20, 20, 26)
local WHITE = C(250, 250, 250)
local DARKRED = C(90, 15, 25)
local PINK = C(255, 120, 150)
local GOLD = C(255, 205, 40)

-- ------------------------------------------------------------
-- Primitives
-- ------------------------------------------------------------
local function P(b, name, cf, size, color, mat, o)
	local props = { Name = name, CFrame = cf, Size = size, Color = color, Material = mat or SMOOTH }
	if o then
		for k, v in o do
			props[k] = v
		end
	end
	return b:add(props)
end

local function box(b, name, pos, size, color, mat, o, rot)
	return P(b, name, CF(pos) * (rot or CFrame.identity), size, color, mat, o)
end

local function ball(b, name, pos, d, color, mat, o)
	o = o or {}
	o.Shape = Enum.PartType.Ball
	return P(b, name, CF(pos), V(d, d, d), color, mat, o)
end

-- ellipsoïde (bloc + mesh sphère) : formes rondes et organiques
local function ell(b, name, pos, size, color, mat, o, rot)
	local p = P(b, name, CF(pos) * (rot or CFrame.identity), size, color, mat, o)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end

local function cylV(b, name, pos, h, d, color, mat, o, rot)
	o = o or {}
	o.Shape = Enum.PartType.Cylinder
	return P(b, name, CF(pos) * (rot or CFrame.identity) * UP, V(h, d, d), color, mat, o)
end

local function cylZ(b, name, pos, len, d, color, mat, o)
	o = o or {}
	o.Shape = Enum.PartType.Cylinder
	return P(b, name, CF(pos) * ALONG_Z, V(len, d, d), color, mat, o)
end

local function cylX(b, name, pos, len, d, color, mat, o)
	o = o or {}
	o.Shape = Enum.PartType.Cylinder
	return P(b, name, CF(pos), V(len, d, d), color, mat, o)
end

local function main(o)
	o = o or {}
	o.Main = true
	return o
end

-- ------------------------------------------------------------
-- Visages (sur un plan vertical à z = f.Z, le perso regarde vers -Z)
-- ------------------------------------------------------------
local function buildFace(b, kind, f)
	local W = f.W
	local e = W * 0.3
	local X = f.X or 0
	local ey = f.Y + W * 0.1
	for i, side in { -1, 1 } do
		local x = X + side * W * 0.22
		local size = (kind == "derp" and i == 2) and e * 1.3 or e
		ball(b, "Eye", V(x, ey, f.Z - size * 0.1), size, WHITE)
		local px = kind == "derp" and (x + side * size * 0.15) or x
		local py = (kind == "derp" and i == 1) and (ey + size * 0.12) or (ey - size * 0.05)
		ball(b, "Pupil", V(px, py, f.Z - size * 0.38), size * 0.55, BLACK)
		ball(b, "Shine", V(px - size * 0.1, py + size * 0.12, f.Z - size * 0.6), size * 0.2, WHITE, M.Neon)
	end
	if kind == "shades" then
		box(b, "Shades", V(X, ey, f.Z - e * 0.62), V(W * 0.9, e * 0.8, e * 0.15), BLACK, M.Glass, { Reflectance = 0.35 })
	elseif kind == "angry" then
		for _, side in { -1, 1 } do
			box(b, "Brow", V(X + side * W * 0.22, ey + e * 0.68, f.Z - e * 0.45), V(e * 1.15, e * 0.24, e * 0.2), BLACK, nil, nil, CFrame.Angles(0, 0, side * 0.42))
		end
	end
	if f.NoMouth then
		return
	end
	local my = f.MouthY or (f.Y - W * 0.25)
	local mz = (f.MouthZ or f.Z) - e * 0.05
	if kind == "teeth" then
		box(b, "Mouth", V(X, my, mz), V(W * 0.46, e * 0.62, e * 0.12), DARKRED)
		box(b, "Teeth", V(X, my + e * 0.18, mz - e * 0.04), V(W * 0.43, e * 0.22, e * 0.14), WHITE)
	elseif kind == "angry" then
		box(b, "Mouth", V(X, my, mz), V(W * 0.34, e * 0.18, e * 0.14), DARKRED)
	elseif kind == "mustache" then
		box(b, "Mouth", V(X, my - e * 0.15, mz), V(W * 0.2, e * 0.15, e * 0.12), DARKRED)
		for _, side in { -1, 1 } do
			ell(b, "Mustache", V(X + side * W * 0.15, my + e * 0.2, mz - e * 0.1), V(W * 0.3, e * 0.32, e * 0.22), BLACK, nil, nil, CFrame.Angles(0, 0, side * -0.3))
		end
	elseif kind == "derp" then
		box(b, "Mouth", V(X, my, mz), V(W * 0.32, e * 0.16, e * 0.12), DARKRED)
		box(b, "Tongue", V(X + W * 0.06, my - e * 0.28, mz - e * 0.06), V(e * 0.42, e * 0.5, e * 0.12), PINK)
	elseif kind == "crazy" then
		ell(b, "Mouth", V(X, my, mz), V(W * 0.42, e * 1.0, e * 0.16), DARKRED)
		ell(b, "Tongue", V(X, my - e * 0.25, mz - e * 0.05), V(W * 0.26, e * 0.4, e * 0.12), PINK)
		box(b, "Teeth", V(X, my + e * 0.38, mz - e * 0.06), V(W * 0.3, e * 0.16, e * 0.1), WHITE)
	else -- happy / cute
		box(b, "Smile", V(X, my, mz), V(W * 0.26, e * 0.18, e * 0.14), DARKRED)
		for _, side in { -1, 1 } do
			box(b, "Smile", V(X + side * W * 0.16, my + e * 0.12, mz), V(W * 0.11, e * 0.18, e * 0.14), DARKRED, nil, nil, CFrame.Angles(0, 0, side * 0.6))
			ball(b, "Cheek", V(X + side * W * 0.36, my + e * 0.3, mz + e * 0.02), e * 0.5, C(255, 140, 160))
		end
	end
end

-- ------------------------------------------------------------
-- Têtes : fn(b, c, s, col) -> visage {Y, Z, W, ...} ou nil, haut (y)
-- c = centre (Vector3), s = taille. Half = demi-hauteur (en s)
-- ------------------------------------------------------------
local HEADS = {}

HEADS.fruit = { Half = 0.5, Fn = function(b, c, s, col)
	local r = s / 2
	ball(b, "Head", c, s, col.C1, col.Mat, main())
	if col.Def.Stripes then
		for k = -1, 1 do
			ell(b, "Stripe", c + V(k * r * 0.5, 0, 0), V(s * 0.12, s * 1.01, s * 1.01 * math.cos(k * 0.5)), col.C2, col.Mat)
		end
	end
	cylV(b, "Stem", c + V(0, r + s * 0.08, 0), s * 0.22, s * 0.08, C(110, 70, 35))
	ell(b, "Leaf", c + V(s * 0.14, r + s * 0.06, 0), V(s * 0.32, s * 0.06, s * 0.16), C(60, 180, 70), nil, nil, CFrame.Angles(0, 0, 0.3))
	return { Y = c.Y, Z = c.Z - r * 0.93, W = s * 0.72 }, c.Y + r + s * 0.2
end }

HEADS.person = { Half = 0.5, Fn = function(b, c, s, col)
	local r = s / 2
	ball(b, "Head", c, s, col.C1, col.Mat, main())
	ball(b, "Nose", c + V(0, -s * 0.04, -r * 0.98), s * 0.2, col.C1:Lerp(C(255, 90, 90), 0.25))
	for _, side in { -1, 1 } do
		ball(b, "Ear", c + V(side * r * 0.95, 0, 0), s * 0.22, col.C1)
	end
	if col.Def.Beard then
		ell(b, "Beard", c + V(0, -r * 0.55, -r * 0.45), V(s * 0.85, s * 0.55, s * 0.45), WHITE)
	end
	return { Y = c.Y + s * 0.05, Z = c.Z - r * 0.93, W = s * 0.7, NoMouth = col.Def.Beard }, c.Y + r
end }

HEADS.snowman = { Half = 0.5, Fn = function(b, c, s, col)
	local r = s / 2
	ball(b, "Head", c, s, col.C1, col.Mat, main())
	cylZ(b, "Carrot", c + V(0, -s * 0.05, -r - s * 0.12), s * 0.32, s * 0.1, C(255, 130, 30))
	return { Y = c.Y + s * 0.05, Z = c.Z - r * 0.93, W = s * 0.7 }, c.Y + r
end }

HEADS.banana = { Half = 0.5, Fn = function(b, c, s, col)
	ell(b, "Head", c, V(s * 0.46, s * 0.46, s * 0.42), col.C1, col.Mat, main())
	ell(b, "Head", c + V(s * 0.07, s * 0.3, 0), V(s * 0.36, s * 0.42, s * 0.34), col.C1, col.Mat, main(), CFrame.Angles(0, 0, -0.35))
	ell(b, "Head", c + V(s * 0.07, -s * 0.28, 0), V(s * 0.36, s * 0.42, s * 0.34), col.C1, col.Mat, main(), CFrame.Angles(0, 0, 0.35))
	cylV(b, "Tip", c + V(s * 0.16, s * 0.52, 0), s * 0.12, s * 0.1, col.C2, nil, nil, CFrame.Angles(0, 0, -0.45))
	cylV(b, "Tip", c + V(s * 0.15, -s * 0.5, 0), s * 0.08, s * 0.1, col.C2, nil, nil, CFrame.Angles(0, 0, 0.45))
	return { Y = c.Y, Z = c.Z - s * 0.2, W = s * 0.42 }, c.Y + s * 0.58
end }

HEADS.cup = { Half = 0.45, Fn = function(b, c, s, col)
	cylV(b, "Head", c, s * 0.75, s * 0.82, col.C1, col.Mat, main())
	cylV(b, "Coffee", c + V(0, s * 0.37, 0), s * 0.04, s * 0.74, col.C2)
	ell(b, "Foam", c + V(0, s * 0.39, 0), V(s * 0.42, s * 0.1, s * 0.32), C(255, 245, 225))
	cylV(b, "Saucer", c + V(0, -s * 0.4, 0), s * 0.06, s * 1.15, col.C1)
	box(b, "Handle", c + V(s * 0.54, 0, 0), V(s * 0.09, s * 0.36, s * 0.1), col.C1)
	for _, y in { -0.17, 0.17 } do
		box(b, "Handle", c + V(s * 0.46, s * y, 0), V(s * 0.17, s * 0.08, s * 0.1), col.C1)
	end
	return { Y = c.Y - s * 0.02, Z = c.Z - s * 0.41, W = s * 0.6 }, c.Y + s * 0.42
end }

HEADS.bread = { Half = 0.3, Fn = function(b, c, s, col)
	ell(b, "Head", c, V(s * 0.95, s * 0.6, s * 0.75), col.C1, col.Mat, main())
	for k = -1, 1 do
		box(b, "Score", c + V(k * s * 0.22, s * 0.28, 0), V(s * 0.06, s * 0.05, s * 0.4), col.C2, nil, nil, CFrame.Angles(0, 0.5, 0))
	end
	return { Y = c.Y, Z = c.Z - s * 0.355, W = s * 0.55 }, c.Y + s * 0.3
end }

HEADS.toaster = { Half = 0.35, Fn = function(b, c, s, col)
	box(b, "Head", c, V(s * 0.95, s * 0.7, s * 0.6), col.C1, col.Mat or M.Metal, main())
	for _, z in { -0.12, 0.12 } do
		box(b, "Slot", c + V(0, s * 0.35, s * z), V(s * 0.62, s * 0.02, s * 0.1), BLACK)
		box(b, "Toast", c + V(0, s * 0.47, s * z), V(s * 0.52, s * 0.3, s * 0.07), C(215, 160, 90))
	end
	for _, side in { -1, 1 } do
		box(b, "Ear", c + V(side * s * 0.33, s * 0.4, s * 0.15), V(s * 0.2, s * 0.2, s * 0.06), col.C2, nil, nil, CFrame.Angles(0, 0, math.rad(45)))
	end
	box(b, "Lever", c + V(s * 0.5, s * 0.1, 0), V(s * 0.08, s * 0.08, s * 0.15), BLACK)
	return { Y = c.Y - s * 0.05, Z = c.Z - s * 0.3, W = s * 0.68 }, c.Y + s * 0.62
end }

HEADS.fridge = { Half = 0.5, Fn = function(b, c, s, col)
	box(b, "Head", c, V(s * 0.75, s * 1.0, s * 0.65), col.C1, col.Mat or M.Metal, main())
	box(b, "DoorLine", c + V(0, s * 0.15, 0), V(s * 0.76, s * 0.025, s * 0.66), C(120, 120, 130))
	for _, y in { 0.33, -0.05 } do
		box(b, "Handle", c + V(s * 0.27, s * y, -s * 0.35), V(s * 0.05, s * 0.2, s * 0.06), C(140, 140, 150), M.Metal)
	end
	ball(b, "Magnet", c + V(-s * 0.22, s * 0.33, -s * 0.33), s * 0.08, C(255, 80, 80))
	ball(b, "Magnet", c + V(-s * 0.1, s * 0.38, -s * 0.33), s * 0.08, C(80, 200, 255))
	return { Y = c.Y - s * 0.15, Z = c.Z - s * 0.325, W = s * 0.6 }, c.Y + s * 0.5
end }

HEADS.octopus = { Half = 0.5, Fn = function(b, c, s, col)
	ell(b, "Head", c + V(0, s * 0.1, 0), V(s * 0.85, s * 0.85, s * 0.8), col.C1, col.Mat, main())
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		local p = c + V(math.cos(a) * s * 0.28, -s * 0.38, math.sin(a) * s * 0.28)
		cylV(b, "Tentacle", p, s * 0.32, s * 0.14, col.C1, col.Mat, nil, CFrame.Angles(math.sin(a) * 0.4, 0, -math.cos(a) * 0.4))
		ball(b, "Sucker", p + V(math.cos(a) * s * 0.07, -s * 0.15, math.sin(a) * s * 0.07), s * 0.12, col.C1:Lerp(WHITE, 0.4))
	end
	return { Y = c.Y + s * 0.12, Z = c.Z - s * 0.39, W = s * 0.62 }, c.Y + s * 0.52
end }

HEADS.frog = { Half = 0.35, Fn = function(b, c, s, col)
	ell(b, "Head", c, V(s * 1.0, s * 0.68, s * 0.85), col.C1, col.Mat, main())
	ell(b, "Belly", c + V(0, -s * 0.12, -s * 0.18), V(s * 0.7, s * 0.4, s * 0.55), col.C2)
	for _, side in { -1, 1 } do
		local p = c + V(side * s * 0.25, s * 0.33, -s * 0.12)
		ball(b, "EyeBump", p, s * 0.34, col.C1, col.Mat)
		ball(b, "Eye", p + V(0, s * 0.02, -s * 0.1), s * 0.24, WHITE)
		ball(b, "Pupil", p + V(0, s * 0.02, -s * 0.2), s * 0.12, BLACK)
		ball(b, "Cheek", c + V(side * s * 0.33, -s * 0.02, -s * 0.33), s * 0.12, PINK)
	end
	box(b, "Mouth", c + V(0, -s * 0.06, -s * 0.42), V(s * 0.55, s * 0.04, s * 0.05), DARKRED)
	return nil, c.Y + s * 0.52
end }

HEADS.penguin = { Half = 0.5, Fn = function(b, c, s, col)
	ell(b, "Head", c, V(s * 0.8, s * 1.0, s * 0.75), col.C1, col.Mat, main())
	ell(b, "Belly", c + V(0, -s * 0.08, -s * 0.24), V(s * 0.6, s * 0.78, s * 0.32), col.C2)
	ell(b, "Beak", c + V(0, s * 0.1, -s * 0.42), V(s * 0.26, s * 0.12, s * 0.3), C(255, 160, 30))
	for _, side in { -1, 1 } do
		ell(b, "Flipper", c + V(side * s * 0.42, -s * 0.08, 0), V(s * 0.12, s * 0.5, s * 0.3), col.C1, col.Mat, nil, CFrame.Angles(0, 0, side * 0.35))
	end
	return { Y = c.Y + s * 0.2, Z = c.Z - s * 0.35, W = s * 0.5, NoMouth = true }, c.Y + s * 0.5
end }

HEADS.cactus = { Half = 0.5, Fn = function(b, c, s, col)
	cylV(b, "Head", c - V(0, s * 0.05, 0), s * 0.85, s * 0.56, col.C1, col.Mat, main())
	ball(b, "Head", c + V(0, s * 0.37, 0), s * 0.56, col.C1, col.Mat, main())
	for _, side in { -1, 1 } do
		cylX(b, "Arm", c + V(side * s * 0.36, -s * 0.05, 0), s * 0.2, s * 0.2, col.C1, col.Mat)
		cylV(b, "Arm", c + V(side * s * 0.46, s * 0.08, 0), s * 0.3, s * 0.2, col.C1, col.Mat)
		ball(b, "ArmTop", c + V(side * s * 0.46, s * 0.23, 0), s * 0.2, col.C1, col.Mat)
	end
	for k = 1, 8 do
		local a = k * 2.4
		ball(b, "Spike", c + V(math.cos(a) * s * 0.28, -s * 0.4 + k * s * 0.09, math.sin(a) * s * 0.28), s * 0.05, C(255, 250, 220))
	end
	ball(b, "Flower", c + V(s * 0.12, s * 0.66, 0), s * 0.2, col.C2, M.Neon)
	return { Y = c.Y + s * 0.15, Z = c.Z - s * 0.28, W = s * 0.45 }, c.Y + s * 0.7
end }

HEADS.shark = { Half = 0.36, Fn = function(b, c, s, col)
	ell(b, "Head", c, V(s * 0.78, s * 0.72, s * 1.6), col.C1, col.Mat, main())
	ell(b, "Belly", c + V(0, -s * 0.17, -s * 0.06), V(s * 0.62, s * 0.42, s * 1.4), col.C2)
	P(b, "Fin", CF(c + V(0, s * 0.5, s * 0.12)), V(s * 0.08, s * 0.45, s * 0.45), col.C1, col.Mat, { Class = "WedgePart" })
	box(b, "Tail", c + V(0, s * 0.18, s * 0.86), V(s * 0.08, s * 0.55, s * 0.28), col.C1, col.Mat, nil, CFrame.Angles(-0.55, 0, 0))
	box(b, "Tail", c + V(0, -s * 0.1, s * 0.84), V(s * 0.08, s * 0.35, s * 0.22), col.C1, col.Mat, nil, CFrame.Angles(0.6, 0, 0))
	for _, side in { -1, 1 } do
		box(b, "SideFin", c + V(side * s * 0.4, -s * 0.12, -s * 0.1), V(s * 0.3, s * 0.05, s * 0.22), col.C1, col.Mat, nil, CFrame.Angles(0, 0, side * -0.4))
		for k = 0, 2 do
			box(b, "Gill", c + V(side * s * 0.38, s * 0.02, s * 0.05 + k * s * 0.08), V(s * 0.03, s * 0.2, s * 0.02), col.C1:Lerp(BLACK, 0.4))
		end
	end
	return { Y = c.Y + s * 0.05, Z = c.Z - s * 0.68, W = s * 0.5, MouthY = c.Y - s * 0.12 }, c.Y + s * 0.34
end }

HEADS.helicopter = { Half = 0.36, Fn = function(b, c, s, col)
	ell(b, "Head", c, V(s * 0.85, s * 0.72, s * 1.0), col.C1, col.Mat, main())
	ell(b, "Window", c + V(0, s * 0.08, -s * 0.38), V(s * 0.62, s * 0.42, s * 0.32), C(140, 220, 255), M.Glass, { Transparency = 0.2, Reflectance = 0.2 })
	cylZ(b, "TailBoom", c + V(0, s * 0.1, s * 0.85), s * 0.85, s * 0.14, col.C1, col.Mat)
	box(b, "TailFin", c + V(0, s * 0.25, s * 1.25), V(s * 0.05, s * 0.32, s * 0.16), col.C2)
	cylV(b, "Mast", c + V(0, s * 0.42, 0), s * 0.14, s * 0.1, BLACK)
	box(b, "Rotor", c + V(0, s * 0.5, 0), V(s * 1.8, s * 0.04, s * 0.12), C(60, 60, 70), nil, { Name = "Propeller" })
	box(b, "Rotor", c + V(0, s * 0.5, 0), V(s * 0.12, s * 0.04, s * 1.8), C(60, 60, 70))
	for _, side in { -1, 1 } do
		cylZ(b, "Skid", c + V(side * s * 0.3, -s * 0.45, 0), s * 0.9, s * 0.05, BLACK)
	end
	return { Y = c.Y + s * 0.08, Z = c.Z - s * 0.52, W = s * 0.48 }, c.Y + s * 0.55
end }

HEADS.cow = { Half = 0.38, Fn = function(b, c, s, col)
	box(b, "Head", c, V(s * 0.75, s * 0.75, s * 0.7), col.C1, col.Mat, main())
	box(b, "Snout", c + V(0, -s * 0.2, -s * 0.42), V(s * 0.62, s * 0.32, s * 0.2), C(255, 175, 185))
	for _, side in { -1, 1 } do
		ball(b, "Nostril", c + V(side * s * 0.12, -s * 0.2, -s * 0.52), s * 0.08, DARKRED)
		box(b, "Ear", c + V(side * s * 0.46, s * 0.15, 0), V(s * 0.22, s * 0.1, s * 0.15), col.C1)
	end
	if col.Def.Spots then
		box(b, "Spot", c + V(-s * 0.2, s * 0.2, -s * 0.34), V(s * 0.25, s * 0.2, s * 0.04), col.C2)
		box(b, "Spot", c + V(s * 0.38, -s * 0.05, s * 0.1), V(s * 0.04, s * 0.3, s * 0.25), col.C2)
		box(b, "Spot", c + V(-s * 0.38, s * 0.1, s * 0.05), V(s * 0.04, s * 0.22, s * 0.3), col.C2)
	end
	if col.Def.RedNose then
		ball(b, "RedNose", c + V(0, -s * 0.15, -s * 0.55), s * 0.2, C(255, 30, 30), M.Neon)
	end
	return { Y = c.Y + s * 0.1, Z = c.Z - s * 0.35, W = s * 0.6, NoMouth = true }, c.Y + s * 0.375
end }

HEADS.bulb = { Half = 0.55, Fn = function(b, c, s, col)
	ball(b, "Head", c + V(0, s * 0.1, 0), s * 0.9, col.C1, col.Mat or M.Neon, main({ Transparency = 0.05 }))
	cylV(b, "Socket", c + V(0, -s * 0.42, 0), s * 0.28, s * 0.42, C(170, 170, 180), M.Metal)
	for k = 0, 2 do
		cylV(b, "Ridge", c + V(0, -s * 0.33 - k * s * 0.08, 0), s * 0.03, s * 0.46, C(130, 130, 140), M.Metal)
	end
	local l = Instance.new("PointLight")
	l.Color = col.C1
	l.Range = s * 4
	l.Brightness = 2
	l.Parent = b.Root
	return { Y = c.Y + s * 0.1, Z = c.Z - s * 0.42, W = s * 0.62 }, c.Y + s * 0.55
end }

HEADS.dino = { Half = 0.4, Fn = function(b, c, s, col)
	ell(b, "Head", c, V(s * 0.8, s * 0.72, s * 0.8), col.C1, col.Mat, main())
	ell(b, "Snout", c + V(0, -s * 0.12, -s * 0.45), V(s * 0.62, s * 0.42, s * 0.6), col.C1, col.Mat, main())
	for k = 0, 3 do
		box(b, "Spike", c + V(0, s * 0.36 - k * s * 0.06, s * 0.05 + k * s * 0.15), V(s * 0.06, s * 0.18, s * 0.18), col.C2, nil, nil, CFrame.Angles(math.rad(45), 0, 0))
	end
	for _, side in { -1, 1 } do
		ball(b, "Nostril", c + V(side * s * 0.1, -s * 0.02, -s * 0.74), s * 0.06, BLACK)
		box(b, "Tooth", c + V(side * s * 0.16, -s * 0.32, -s * 0.62), V(s * 0.06, s * 0.1, s * 0.05), WHITE)
	end
	return { Y = c.Y + s * 0.12, Z = c.Z - s * 0.36, W = s * 0.55, MouthY = c.Y - s * 0.24, MouthZ = c.Z - s * 0.72 }, c.Y + s * 0.42
end }

HEADS.helmet = { Half = 0.5, Fn = function(b, c, s, col)
	ball(b, "Head", c, s, col.C1, col.Mat, main())
	ell(b, "Visor", c + V(0, s * 0.04, -s * 0.34), V(s * 0.78, s * 0.58, s * 0.36), C(255, 190, 60), M.Glass, { Reflectance = 0.4, Transparency = 0.15 })
	for _, side in { -1, 1 } do
		cylX(b, "EarPiece", c + V(side * s * 0.5, 0, 0), s * 0.1, s * 0.3, col.C2)
	end
	cylV(b, "Antenna", c + V(s * 0.3, s * 0.55, 0), s * 0.3, s * 0.04, C(150, 150, 160))
	ball(b, "AntennaTip", c + V(s * 0.3, s * 0.72, 0), s * 0.09, C(255, 60, 60), M.Neon)
	-- lasagne en "chapeau"
	for k = 0, 3 do
		box(b, "Lasagna", c + V(0, s * 0.5 + k * s * 0.06, s * 0.05), V(s * 0.5, s * 0.06, s * 0.36), k % 2 == 0 and C(240, 190, 90) or C(200, 50, 30))
	end
	return { Y = c.Y + s * 0.04, Z = c.Z - s * 0.5, W = s * 0.5 }, c.Y + s * 0.74
end }

HEADS.volcano = { Half = 0.45, Fn = function(b, c, s, col)
	cylV(b, "Head", c + V(0, -s * 0.28, 0), s * 0.32, s * 1.0, col.C1, col.Mat or M.Basalt, main())
	cylV(b, "Head", c + V(0, 0, 0), s * 0.3, s * 0.82, col.C1, col.Mat or M.Basalt, main())
	cylV(b, "Head", c + V(0, s * 0.27, 0), s * 0.28, s * 0.62, col.C1, col.Mat or M.Basalt, main())
	local lava = cylV(b, "Lava", c + V(0, s * 0.42, 0), s * 0.06, s * 0.52, col.C2, M.Neon)
	for k = 0, 3 do
		local a = k * 1.7
		box(b, "Drip", c + V(math.cos(a) * s * 0.33, s * 0.18, math.sin(a) * s * 0.33), V(s * 0.08, s * 0.3, s * 0.08), col.C2, M.Neon)
	end
	local fire = Instance.new("Fire")
	fire.Size = s * 1.2
	fire.Heat = 8
	fire.Color = col.C2
	fire.SecondaryColor = C(255, 220, 60)
	fire.Parent = lava
	return { Y = c.Y - s * 0.02, Z = c.Z - s * 0.42, W = s * 0.55 }, c.Y + s * 0.5
end }

HEADS.spaghetti = { Half = 0.35, Fn = function(b, c, s, col)
	cylV(b, "Plate", c + V(0, -s * 0.3, 0), s * 0.07, s * 1.1, WHITE)
	ell(b, "Head", c, V(s * 0.85, s * 0.6, s * 0.78), col.C1, col.Mat, main())
	ell(b, "Sauce", c + V(0, s * 0.24, 0), V(s * 0.55, s * 0.18, s * 0.5), col.C2)
	for k = 0, 2 do
		local a = k * 2.1
		ball(b, "Meatball", c + V(math.cos(a) * s * 0.16, s * 0.32, math.sin(a) * s * 0.16), s * 0.18, C(120, 60, 35))
	end
	ball(b, "Basil", c + V(0, s * 0.4, 0), s * 0.1, C(60, 170, 60))
	return { Y = c.Y - s * 0.02, Z = c.Z - s * 0.37, W = s * 0.6 }, c.Y + s * 0.42
end }

HEADS.ghost = { Half = 0.5, Fn = function(b, c, s, col)
	ell(b, "Head", c + V(0, s * 0.05, 0), V(s * 0.9, s * 0.95, s * 0.85), col.C1, col.Mat or M.Glass, main({ Transparency = 0.2 }))
	for k = 0, 4 do
		local a = k / 5 * math.pi * 2
		ball(b, "Wisp", c + V(math.cos(a) * s * 0.3, -s * 0.4, math.sin(a) * s * 0.3), s * 0.3, col.C1, col.Mat or M.Glass, { Transparency = 0.2 })
	end
	return { Y = c.Y + s * 0.1, Z = c.Z - s * 0.41, W = s * 0.62 }, c.Y + s * 0.52
end }

HEADS.robot = { Half = 0.38, Fn = function(b, c, s, col)
	box(b, "Head", c, V(s * 0.85, s * 0.75, s * 0.75), col.C1, col.Mat or M.DiamondPlate, main())
	box(b, "Visor", c + V(0, s * 0.08, -s * 0.37), V(s * 0.7, s * 0.25, s * 0.04), BLACK, M.Glass)
	for _, side in { -1, 1 } do
		ball(b, "Eye", c + V(side * s * 0.17, s * 0.08, -s * 0.39), s * 0.16, col.C2, M.Neon)
		cylX(b, "Bolt", c + V(side * s * 0.45, 0, 0), s * 0.08, s * 0.22, C(150, 150, 160), M.Metal)
	end
	for k = -2, 2 do
		box(b, "Grill", c + V(k * s * 0.08, -s * 0.2, -s * 0.38), V(s * 0.04, s * 0.14, s * 0.02), col.C2, M.Neon)
	end
	cylV(b, "Antenna", c + V(0, s * 0.5, 0), s * 0.25, s * 0.04, C(150, 150, 160))
	ball(b, "AntennaTip", c + V(0, s * 0.65, 0), s * 0.12, col.C2, M.Neon)
	return nil, c.Y + s * 0.38
end }

HEADS.gift = { Half = 0.4, Fn = function(b, c, s, col)
	box(b, "Head", c, V(s * 0.85, s * 0.8, s * 0.85), col.C1, col.Mat, main())
	box(b, "Ribbon", c, V(s * 0.87, s * 0.82, s * 0.14), col.C2, M.Foil)
	box(b, "Ribbon", c, V(s * 0.14, s * 0.82, s * 0.87), col.C2, M.Foil)
	for _, side in { -1, 1 } do
		ell(b, "Bow", c + V(side * s * 0.15, s * 0.5, 0), V(s * 0.3, s * 0.2, s * 0.14), col.C2, M.Foil, nil, CFrame.Angles(0, 0, side * 0.5))
	end
	return { Y = c.Y - s * 0.02, Z = c.Z - s * 0.425, W = s * 0.66 }, c.Y + s * 0.6
end }

HEADS.planet = { Half = 0.5, Fn = function(b, c, s, col)
	ball(b, "Head", c, s, col.C1, col.Mat, main())
	ell(b, "Band", c + V(0, s * 0.2, 0), V(s * 0.95, s * 0.12, s * 0.95), col.C1:Lerp(WHITE, 0.35), col.Mat)
	cylV(b, "Ring", c, s * 0.04, s * 1.75, col.C2, M.Neon, { Transparency = 0.25 }, CFrame.Angles(0.25, 0, 0.3))
	for k = 0, 2 do
		local a = k * 2.1
		ball(b, "Moon", c + V(math.cos(a) * s * 0.95, s * 0.35 - k * s * 0.3, math.sin(a) * s * 0.95), s * 0.14, WHITE, M.Neon)
	end
	return { Y = c.Y - s * 0.05, Z = c.Z - s * 0.47, W = s * 0.68 }, c.Y + s * 0.5
end }

HEADS.diamond = { Half = 0.55, Fn = function(b, c, s, col)
	local rot = CFrame.Angles(math.rad(45), 0, math.rad(35.26))
	box(b, "Head", c, V(s * 0.72, s * 0.72, s * 0.72), col.C1, col.Mat or M.Glass, main({ Reflectance = 0.3, Transparency = 0.1 }), rot)
	box(b, "Core", c, V(s * 0.4, s * 0.4, s * 0.4), col.C2, M.Neon, nil, rot)
	return { Y = c.Y, Z = c.Z - s * 0.52, W = s * 0.5 }, c.Y + s * 0.62
end }

Rig.HeadNames = {}
for name in HEADS do
	table.insert(Rig.HeadNames, name)
end

-- ------------------------------------------------------------
-- Chapeaux (t = point en haut de la tête)
-- ------------------------------------------------------------
local function buildHat(b, kind, t, s, c2)
	if kind == "crown" then
		cylV(b, "Crown", t + V(0, s * 0.12, 0), s * 0.24, s * 0.62, GOLD, M.Foil)
		for k = 0, 4 do
			local a = k / 5 * math.pi * 2
			ball(b, "CrownSpike", t + V(math.cos(a) * s * 0.28, s * 0.3, math.sin(a) * s * 0.28), s * 0.14, GOLD, M.Foil)
		end
		ball(b, "Gem", t + V(0, s * 0.14, -s * 0.31), s * 0.1, C(255, 40, 80), M.Neon)
		return s * 0.4
	elseif kind == "chef" then
		cylV(b, "Chef", t + V(0, s * 0.18, 0), s * 0.36, s * 0.5, WHITE)
		ball(b, "Chef", t + V(0, s * 0.42, 0), s * 0.6, WHITE)
		return s * 0.72
	elseif kind == "cap" then
		ell(b, "Cap", t + V(0, s * 0.02, 0), V(s * 0.62, s * 0.3, s * 0.62), c2)
		box(b, "Brim", t + V(0, -s * 0.04, -s * 0.36), V(s * 0.5, s * 0.05, s * 0.34), c2:Lerp(BLACK, 0.2))
		return s * 0.17
	elseif kind == "tophat" then
		cylV(b, "Brim", t + V(0, s * 0.02, 0), s * 0.05, s * 0.75, BLACK)
		cylV(b, "TopHat", t + V(0, s * 0.3, 0), s * 0.55, s * 0.45, BLACK)
		cylV(b, "Band", t + V(0, s * 0.1, 0), s * 0.1, s * 0.46, c2)
		return s * 0.58
	elseif kind == "halo" then
		for k = 0, 9 do
			local a = k / 10 * math.pi * 2
			ball(b, "Halo", t + V(math.cos(a) * s * 0.32, s * 0.35, math.sin(a) * s * 0.32), s * 0.1, C(255, 240, 120), M.Neon)
		end
		return s * 0.42
	elseif kind == "santa" then
		cylV(b, "SantaFur", t + V(0, s * 0.05, 0), s * 0.14, s * 0.64, WHITE)
		cylV(b, "SantaHat", t + V(0, s * 0.24, 0), s * 0.26, s * 0.5, C(220, 30, 40))
		cylV(b, "SantaHat", t + V(s * 0.05, s * 0.44, 0), s * 0.2, s * 0.32, C(220, 30, 40))
		cylV(b, "SantaHat", t + V(s * 0.11, s * 0.58, 0), s * 0.14, s * 0.18, C(220, 30, 40))
		ball(b, "Pompom", t + V(s * 0.17, s * 0.68, 0), s * 0.18, WHITE)
		return s * 0.75
	elseif kind == "horns" then
		for _, side in { -1, 1 } do
			cylV(b, "Horn", t + V(side * s * 0.24, s * 0.1, 0), s * 0.35, s * 0.1, C(245, 235, 200), nil, nil, CFrame.Angles(0, 0, -side * 0.45))
		end
		return s * 0.3
	elseif kind == "antlers" then
		for _, side in { -1, 1 } do
			cylV(b, "Antler", t + V(side * s * 0.25, s * 0.18, 0), s * 0.45, s * 0.07, C(120, 80, 40), nil, nil, CFrame.Angles(0, 0, -side * 0.35))
			cylV(b, "Antler", t + V(side * s * 0.42, s * 0.3, 0), s * 0.22, s * 0.06, C(120, 80, 40), nil, nil, CFrame.Angles(0, 0, -side * 1.1))
			cylV(b, "Antler", t + V(side * s * 0.3, s * 0.38, -s * 0.05), s * 0.18, s * 0.06, C(120, 80, 40), nil, nil, CFrame.Angles(-0.5, 0, 0))
		end
		return s * 0.45
	elseif kind == "sombrero" then
		cylV(b, "Sombrero", t + V(0, s * 0.03, 0), s * 0.05, s * 1.15, c2)
		cylV(b, "Sombrero", t + V(0, s * 0.18, 0), s * 0.28, s * 0.42, c2)
		cylV(b, "Band", t + V(0, s * 0.08, 0), s * 0.06, s * 0.44, C(255, 80, 80))
		return s * 0.33
	elseif kind == "headphones" then
		box(b, "Band", t + V(0, s * 0.04, 0), V(s * 0.9, s * 0.08, s * 0.14), BLACK)
		for _, side in { -1, 1 } do
			cylX(b, "EarCup", t + V(side * s * 0.46, -s * 0.2, 0), s * 0.14, s * 0.34, c2)
		end
		return s * 0.08
	end
	return 0
end

-- ------------------------------------------------------------
-- Corps
-- ------------------------------------------------------------
local function shoesAndLegs(b, u, legTop, col)
	for _, side in { -1, 1 } do
		local x = side * 0.72 * u
		box(b, "Sole", V(x, 0.15 * u, -0.25 * u), V(1.15 * u, 0.3 * u, 1.85 * u), WHITE)
		ell(b, "Shoe", V(x, 0.58 * u, -0.22 * u), V(1.1 * u, 0.8 * u, 1.7 * u), col.Shoes)
		ell(b, "ToeCap", V(x, 0.45 * u, -0.85 * u), V(0.9 * u, 0.5 * u, 0.55 * u), WHITE)
		box(b, "Swoosh", V(x + side * 0.53 * u, 0.55 * u, -0.1 * u), V(0.06 * u, 0.18 * u, 0.9 * u), WHITE, nil, nil, CFrame.Angles(-0.25, 0, 0))
		local legH = legTop - 0.85 * u
		box(b, "Leg", V(x, 0.85 * u + legH / 2, 0), V(0.82 * u, legH, 0.86 * u), col.Pants, nil, main())
	end
end

local function arm(b, shoulder, side, u, len, sleeveColor, glove)
	local rot = CFrame.Angles(0, 0, side * 0.14)
	local cf = CF(shoulder) * rot
	P(b, "Sleeve", cf * CF(0, -0.45 * u, 0), V(0.8 * u, 0.95 * u, 0.8 * u), sleeveColor)
	P(b, "Arm", cf * CF(0, -len / 2, 0), V(0.62 * u, len, 0.62 * u), glove:Lerp(sleeveColor, 0.15))
	local hand = (cf * CF(0, -len - 0.1 * u, 0)).Position
	ball(b, "Glove", hand, 0.85 * u, glove)
	cylV(b, "Cuff", hand + V(0, 0.35 * u, 0), 0.22 * u, 0.8 * u, glove)
end

-- ------------------------------------------------------------
-- Construction complète
-- H = hauteur totale visée. Renvoie footOffset (= H/2), top (haut relatif à la racine)
-- La racine du modèle est à (0, H/2, 0), les pieds à y = 0.
-- ------------------------------------------------------------
function Rig.Build(b, def, H, col, rarityOrder)
	local u = H / 10
	local rig = def.Rig or "human"
	local headDef = HEADS[def.Head or "fruit"] or HEADS.fruit
	local hs
	local headBase
	local backAnchor

	if rig == "human" then
		hs = 4 * u * (def.HeadScale or 1)
		shoesAndLegs(b, u, 3.2 * u, col)
		box(b, "Hips", V(0, 3.15 * u, 0), V(2.3 * u, 0.6 * u, 1.2 * u), col.Pants, nil, main())
		box(b, "Torso", V(0, 4.35 * u, 0), V(2.4 * u, 2.0 * u, 1.25 * u), col.Shirt, col.ShirtMat, main())
		box(b, "Belt", V(0, 3.42 * u, 0), V(2.42 * u, 0.25 * u, 1.27 * u), BLACK)
		box(b, "ShirtStripe", V(0, 4.55 * u, 0), V(2.44 * u, 0.32 * u, 1.29 * u), col.Accent)
		ball(b, "Logo", V(0.55 * u, 4.95 * u, -0.62 * u), 0.4 * u, col.Accent, M.Neon)
		for _, side in { -1, 1 } do
			ball(b, "Shoulder", V(side * 1.25 * u, 5.05 * u, 0), 1.0 * u, col.Shirt, col.ShirtMat)
			arm(b, V(side * 1.5 * u, 5.15 * u, 0), side, u, 1.9 * u, col.Shirt, col.Gloves)
		end
		cylV(b, "Neck", V(0, 5.5 * u, 0), 0.5 * u, 0.85 * u, col.Gloves:Lerp(col.C1, 0.5))
		headBase = 5.6 * u
		backAnchor = V(0, 4.6 * u, 0.7 * u)
	elseif rig == "legs" then
		hs = 5 * u * (def.HeadScale or 1)
		shoesAndLegs(b, u, 3.4 * u, col)
		box(b, "Hips", V(0, 3.35 * u, 0), V(2.1 * u, 0.55 * u, 1.15 * u), col.Pants, nil, main())
		headBase = 3.45 * u
	else -- float
		hs = 5.5 * u * (def.HeadScale or 1)
		headBase = 2.2 * u
	end

	local center = V(0, headBase + headDef.Half * hs, 0)
	local faceInfo, top = headDef.Fn(b, center, hs, col)
	if faceInfo then
		buildFace(b, def.Face or "happy", faceInfo)
	end
	if rig ~= "human" then
		backAnchor = center + V(0, 0, hs * 0.35)
		if def.Arms then
			for _, side in { -1, 1 } do
				arm(b, center + V(side * hs * 0.45, -hs * 0.05, 0), side, u, 1.6 * u, col.C1, col.Gloves)
			end
		end
	end
	if def.Hat then
		top += buildHat(b, def.Hat, V(0, top - hs * 0.04, center.Z), hs, col.C2)
	end
	if def.Wings then
		local wc = def.WingColor or WHITE
		local wm = rarityOrder >= 6 and M.Neon or SMOOTH
		for _, side in { -1, 1 } do
			local rot = CFrame.Angles(0, -side * 0.35, -side * 0.65)
			ell(b, "Wing", backAnchor + V(side * 1.6 * u, 1.0 * u, 0.3 * u), V(0.25 * u, 3.4 * u, 1.6 * u), wc, wm, { Transparency = wm == M.Neon and 0.15 or 0 }, rot)
			ell(b, "Wing", backAnchor + V(side * 1.2 * u, 0.2 * u, 0.35 * u), V(0.22 * u, 2.2 * u, 1.2 * u), wc:Lerp(WHITE, 0.4), wm, nil, rot)
		end
	end
	if def.Cape then
		box(b, "Cape", backAnchor + V(0, -0.6 * u, 0.15 * u), V(2.6 * u, 3.6 * u, 0.15 * u), def.CapeColor or C(200, 20, 40), M.Fabric, nil, CFrame.Angles(0.12, 0, 0))
		box(b, "CapeTrim", backAnchor + V(0, 1.15 * u, -0.05 * u), V(2.7 * u, 0.3 * u, 0.2 * u), GOLD, M.Foil)
	end
	return H / 2, top - H / 2
end

return Rig
