--!nocheck
-- ============================================================
--  Construit toute la map en code :
--  terrain (herbe, allées pavées, étangs), arbres, buissons, lampadaires,
--  fontaine, tapis roulant avec portails, 8 maisons-bases avec piédestaux,
--  spawn et classement.
-- ============================================================
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local World = {}

local BASE_W = 56 -- largeur (X local)
local BASE_D = 50 -- profondeur (Z local)
local WALL_H = 20
local WINTER = Config.IsWinter()
local DOOR_W = 14
local UP = CFrame.Angles(0, 0, math.pi / 2) -- cylindre vertical

local M = Enum.Material
local C = Color3.fromRGB

local function part(props)
	local p = Instance.new(props.Class or "Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = M.SmoothPlastic
	for k, v in props do
		if k ~= "Parent" and k ~= "Class" then
			p[k] = v
		end
	end
	p.Parent = props.Parent
	return p
end

local function surfaceText(parentPart, face, text, color, bg)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 30
	sg.LightInfluence = 0
	sg.Parent = parentPart
	local l = Instance.new("TextLabel")
	l.Name = "Text"
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundColor3 = bg or C(30, 30, 40)
	l.BackgroundTransparency = bg and 0 or 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.2
	l.Text = text
	l.Parent = sg
	return l
end

local function light(parent, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness or 1.5
	l.Shadows = false
	l.Parent = parent
	return l
end

-- ------------------------------------------------------------
-- Lumière & ciel
-- ------------------------------------------------------------
local function setupLighting()
	Lighting.ClockTime = 14.3
	Lighting.Brightness = 3
	Lighting.GlobalShadows = true
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.ShadowSoftness = 0.25
	Lighting.Ambient = C(70, 70, 80)
	Lighting.OutdoorAmbient = C(150, 150, 165)
	local a = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	a.Density = 0.32
	a.Offset = 0.1
	a.Color = C(199, 220, 255)
	a.Decay = C(110, 150, 230)
	a.Glare = 0.3
	a.Haze = 1.2
	a.Parent = Lighting
	if not Lighting:FindFirstChildOfClass("Sky") then
		local sky = Instance.new("Sky")
		sky.SunAngularSize = 14
		sky.Parent = Lighting
	end
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.6
	bloom.Size = 30
	bloom.Threshold = 1.2
	bloom.Parent = Lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.08
	rays.Spread = 0.6
	rays.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "MainGrade"
	cc.Saturation = 0.25
	cc.Contrast = 0.08
	cc.Brightness = 0.02
	cc.Parent = Lighting
end

-- ------------------------------------------------------------
-- Terrain
-- ------------------------------------------------------------
local function buildTerrain()
	local T = workspace.Terrain
	T:Clear()
	-- sol en herbe (surface à y = 0)
	T:FillBlock(CFrame.new(0, -8, 0), Vector3.new(1100, 16, 940), M.Grass)
	if WINTER then
		-- l'hiver : une couche de neige par-dessus l'herbe, avec quelques touffes qui dépassent
		T:FillBlock(CFrame.new(0, -1, 0), Vector3.new(1100, 2, 940), M.Snow)
		local rng = Random.new(77)
		for _ = 1, 60 do
			local x, z = rng:NextNumber(-280, 280), rng:NextNumber(-210, 210)
			if math.abs(z) > 40 then
				T:FillCylinder(CFrame.new(x, -1, z), 2, rng:NextNumber(4, 9), M.Grass)
			end
		end
		-- petites congères
		for _ = 1, 40 do
			local x, z = rng:NextNumber(-280, 280), rng:NextNumber(-210, 210)
			if math.abs(z) > 45 then
				T:FillBall(Vector3.new(x, -2, z), rng:NextNumber(4, 7), M.Snow)
			end
		end
	end
	-- grandes allées pavées de chaque côté du tapis roulant
	for _, z in { 20, -20 } do
		T:FillBlock(CFrame.new(0, -1, z), Vector3.new(360, 2.2, 24), M.Pavement)
	end
	-- bordures en pierre
	for _, z in { 33, -33, 7.5, -7.5 } do
		T:FillBlock(CFrame.new(0, -1, z), Vector3.new(360, 2.2, 3), M.Cobblestone)
	end
	-- place du spawn
	T:FillCylinder(CFrame.new(0, -1, 20), 2.2, 16, M.Cobblestone)
	-- allées derrière les bases
	for _, x in { -140, -70, 0, 70, 140 } do
		T:FillBlock(CFrame.new(x, -1, 110), Vector3.new(10, 2.2, 60), M.Ground)
		T:FillBlock(CFrame.new(x, -1, -110), Vector3.new(10, 2.2, 60), M.Ground)
	end
	-- étangs dans les coins
	for _, p in { Vector3.new(-225, 0, 150), Vector3.new(225, 0, -150), Vector3.new(-230, 0, -40), Vector3.new(230, 0, 40) } do
		T:FillCylinder(CFrame.new(p + Vector3.new(0, -3, 0)), 5, 22, M.Sand)
		T:FillCylinder(CFrame.new(p + Vector3.new(0, -2.2, 0)), 4, 19, WINTER and M.Glacier or M.Water)
	end
	pcall(function()
		T.Decoration = true -- herbe animée
	end)
	T.WaterColor = C(40, 150, 200)
	T.WaterTransparency = 0.6
	T.WaterWaveSize = 0.12
	if not T:FindFirstChildOfClass("Clouds") then
		local clouds = Instance.new("Clouds")
		clouds.Cover = 0.55
		clouds.Density = 0.6
		clouds.Parent = T
	end
end

-- ------------------------------------------------------------
-- Décor : arbres, buissons, rochers, lampadaires, fontaine
-- ------------------------------------------------------------
local function tree(parent, pos, scale, rng)
	local m = Instance.new("Model")
	m.Name = "Tree"
	m.Parent = parent
	local h = 10 * scale
	part({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 1.8 * scale, 1.8 * scale), CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * UP, Color = C(110, 75, 45), Material = M.Wood, Parent = m })
	local greens = { C(70, 170, 70), C(90, 190, 80), C(55, 150, 75), C(110, 200, 90) }
	for i = 1, 4 do
		local off = Vector3.new(rng:NextNumber(-2.5, 2.5) * scale, h + rng:NextNumber(-1, 3) * scale, rng:NextNumber(-2.5, 2.5) * scale)
		local s = rng:NextNumber(6, 9) * scale
		part({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.one * s, CFrame = CFrame.new(pos + off), Color = greens[rng:NextInteger(1, #greens)], Material = M.Grass, CanCollide = false, Parent = m })
		if WINTER then
			part({ Name = "SnowCap", Shape = Enum.PartType.Ball, Size = Vector3.one * s * 0.8, CFrame = CFrame.new(pos + off + Vector3.new(0, s * 0.18, 0)), Color = C(250, 252, 255), Material = M.Snow, CanCollide = false, Parent = m })
		end
	end
	return m
end

-- sapin enneigé (étages de cônes)
local function pine(parent, pos, scale)
	local m = Instance.new("Model")
	m.Name = "Pine"
	m.Parent = parent
	part({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(4 * scale, 1.6 * scale, 1.6 * scale), CFrame = CFrame.new(pos + Vector3.new(0, 2 * scale, 0)) * UP, Color = C(100, 65, 40), Material = M.Wood, Parent = m })
	for i = 0, 3 do
		local w = (11 - i * 2.4) * scale
		local y = (4 + i * 3.4) * scale
		for k = 0, 2 do
			local ww = w * (1 - k * 0.3)
			part({ Name = "Needles", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2 * scale, ww, ww), CFrame = CFrame.new(pos + Vector3.new(0, y + k * 1.1 * scale, 0)) * UP, Color = C(30, 110, 70), Material = M.Grass, CanCollide = false, Parent = m })
		end
		part({ Name = "SnowCap", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5 * scale, w * 0.42, w * 0.42), CFrame = CFrame.new(pos + Vector3.new(0, y + 3 * scale, 0)) * UP, Color = C(250, 252, 255), Material = M.Snow, CanCollide = false, Parent = m })
	end
	part({ Name = "Top", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.4 * scale, CFrame = CFrame.new(pos + Vector3.new(0, 17.6 * scale, 0)), Color = C(250, 252, 255), Material = M.Snow, CanCollide = false, Parent = m })
	return m
end

local function bush(parent, pos, s, rng)
	part({ Name = "Bush", Shape = Enum.PartType.Ball, Size = Vector3.one * s, CFrame = CFrame.new(pos + Vector3.new(0, s * 0.3, 0)), Color = C(60, 160, 70):Lerp(C(110, 200, 90), rng:NextNumber()), Material = M.Grass, Parent = parent })
	if rng:NextNumber() < 0.5 then
		for _ = 1, 3 do
			local o = Vector3.new(rng:NextNumber(-s / 2.5, s / 2.5), s * 0.55, rng:NextNumber(-s / 2.5, s / 2.5))
			part({ Name = "Flower", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.7, CFrame = CFrame.new(pos + o), Color = ({ C(255, 90, 140), C(255, 230, 80), C(255, 255, 255), C(170, 110, 255) })[rng:NextInteger(1, 4)], Material = M.Neon, CanCollide = false, Parent = parent })
		end
	end
end

local function lamp(parent, pos)
	part({ Name = "LampBase", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 2.2, 2.2), CFrame = CFrame.new(pos + Vector3.new(0, 0.5, 0)) * UP, Color = C(35, 35, 40), Material = M.Metal, Parent = parent })
	part({ Name = "LampPole", Shape = Enum.PartType.Cylinder, Size = Vector3.new(11, 0.6, 0.6), CFrame = CFrame.new(pos + Vector3.new(0, 6, 0)) * UP, Color = C(35, 35, 40), Material = M.Metal, Parent = parent })
	local bulb = part({ Name = "LampBulb", Shape = Enum.PartType.Ball, Size = Vector3.one * 2.2, CFrame = CFrame.new(pos + Vector3.new(0, 12, 0)), Color = C(255, 220, 150), Material = M.Neon, CanCollide = false, Parent = parent })
	part({ Name = "LampCap", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 2.8, 2.8), CFrame = CFrame.new(pos + Vector3.new(0, 13.3, 0)) * UP, Color = C(35, 35, 40), Material = M.Metal, Parent = parent })
	light(bulb, C(255, 210, 150), 28, 1.6)
end

local function fountain(parent, pos)
	local m = Instance.new("Model")
	m.Name = "Fountain"
	m.Parent = parent
	part({ Name = "Rim", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 20, 20), CFrame = CFrame.new(pos + Vector3.new(0, 1, 0)) * UP, Color = C(225, 220, 210), Material = M.Marble, Parent = m })
	part({ Name = "Water", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 17.5, 17.5), CFrame = CFrame.new(pos + Vector3.new(0, 1.9, 0)) * UP, Color = C(60, 170, 230), Material = M.Glass, Transparency = 0.25, CanCollide = false, Parent = m })
	part({ Name = "Column", Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 2.5, 2.5), CFrame = CFrame.new(pos + Vector3.new(0, 4, 0)) * UP, Color = C(225, 220, 210), Material = M.Marble, Parent = m })
	part({ Name = "Bowl", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 8, 8), CFrame = CFrame.new(pos + Vector3.new(0, 7.2, 0)) * UP, Color = C(225, 220, 210), Material = M.Marble, Parent = m })
	local top = part({ Name = "TopWater", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 7, 7), CFrame = CFrame.new(pos + Vector3.new(0, 7.75, 0)) * UP, Color = C(60, 170, 230), Material = M.Glass, Transparency = 0.25, CanCollide = false, Parent = m })
	local spray = Instance.new("ParticleEmitter")
	spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spray.Color = ColorSequence.new(C(200, 235, 255))
	spray.Rate = 80
	spray.Lifetime = NumberRange.new(1, 1.5)
	spray.Speed = NumberRange.new(12, 16)
	spray.SpreadAngle = Vector2.new(12, 12)
	spray.Acceleration = Vector3.new(0, -25, 0)
	spray.Size = NumberSequence.new(0.5)
	spray.EmissionDirection = Enum.NormalId.Right -- axe X du cylindre = vers le haut
	spray.LightEmission = 0.5
	spray.Parent = top
	light(top, C(120, 200, 255), 18, 1)
end

-- ------------------------------------------------------------
-- Enceinte : clôture en bois avec lanternes, rangée de sapins,
-- et un cercle de montagnes (enneigées l'hiver) tout autour :
-- on ne voit plus jamais le vide au bord de la map.
-- ------------------------------------------------------------
local EDGE_X, EDGE_Z = 288, 208

local function perimeter(step, inset, fn)
	local x, z = EDGE_X - inset, EDGE_Z - inset
	for px = -x, x, step do
		fn(Vector3.new(px, 0, -z), Vector3.new(0, 0, -1))
		fn(Vector3.new(px, 0, z), Vector3.new(0, 0, 1))
	end
	for pz = -z + step, z - step, step do
		fn(Vector3.new(-x, 0, pz), Vector3.new(-1, 0, 0))
		fn(Vector3.new(x, 0, pz), Vector3.new(1, 0, 0))
	end
end

local function buildEnclosure(deco)
	local T = workspace.Terrain
	local rng = Random.new(1225)
	local rock = M.Rock
	local top = WINTER and M.Snow or M.Grass

	-- montagnes : un anneau proche + un anneau lointain plus haut
	local function mountain(pos, r)
		T:FillBall(pos + Vector3.new(0, -r * 0.25, 0), r, rock)
		T:FillBall(pos + Vector3.new(0, r * 0.12, 0), r * 0.72, top)
		if not WINTER then
			-- l'été : sommets en roche, flancs en herbe
			T:FillBall(pos + Vector3.new(0, r * 0.42, 0), r * 0.38, rock)
		end
	end
	perimeter(46, 0, function(p, out)
		local r = rng:NextNumber(34, 58)
		mountain(p + out * (r * 0.95 + 4) + Vector3.new(rng:NextNumber(-10, 10), 0, rng:NextNumber(-10, 10)) * (Vector3.one - out:Abs()), r)
	end)
	perimeter(95, -40, function(p, out)
		local r = rng:NextNumber(70, 105)
		mountain(p + out * (r * 0.9 + 30), r)
	end)
	-- gros pics dans les coins
	for _, c in { Vector3.new(1, 0, 1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, -1) } do
		mountain(Vector3.new(c.X * (EDGE_X + 90), 0, c.Z * (EDGE_Z + 90)), 115)
	end

	-- clôture en bois (poteaux + 2 lisses) avec lanternes
	local fence = Instance.new("Folder")
	fence.Name = "Fence"
	fence.Parent = deco
	local woodC = C(120, 80, 50)
	perimeter(8, 0, function(p)
		part({ Name = "FencePost", Size = Vector3.new(1, 5, 1), CFrame = CFrame.new(p + Vector3.new(0, 2.5, 0)), Color = woodC, Material = M.WoodPlanks, Parent = fence })
		if WINTER then
			part({ Name = "PostSnow", Size = Vector3.new(1.3, 0.45, 1.3), CFrame = CFrame.new(p + Vector3.new(0, 5.2, 0)), Color = C(250, 252, 255), Material = M.Snow, CanCollide = false, Parent = fence })
		end
	end)
	for _, side in {
		{ Vector3.new(0, 0, -EDGE_Z), Vector3.new(EDGE_X * 2, 0, 0) },
		{ Vector3.new(0, 0, EDGE_Z), Vector3.new(EDGE_X * 2, 0, 0) },
		{ Vector3.new(-EDGE_X, 0, 0), Vector3.new(0, 0, EDGE_Z * 2) },
		{ Vector3.new(EDGE_X, 0, 0), Vector3.new(0, 0, EDGE_Z * 2) },
	} do
		for _, y in { 1.8, 3.8 } do
			part({ Name = "FenceRail", Size = side[2] + Vector3.new(0.5, 0.5, 0.5), CFrame = CFrame.new(side[1] + Vector3.new(0, y, 0)), Color = woodC:Lerp(C(255, 255, 255), 0.1), Material = M.WoodPlanks, Parent = fence })
		end
	end
	perimeter(40, 0, function(p)
		part({ Name = "LanternPost", Size = Vector3.new(0.8, 8, 0.8), CFrame = CFrame.new(p + Vector3.new(0, 4, 0)), Color = C(40, 40, 45), Material = M.Metal, Parent = fence })
		local glow = part({ Name = "Lantern", Size = Vector3.new(1.6, 2, 1.6), CFrame = CFrame.new(p + Vector3.new(0, 8.6, 0)), Color = C(255, 205, 130), Material = M.Neon, CanCollide = false, Parent = fence })
		part({ Name = "LanternCap", Size = Vector3.new(2.2, 0.4, 2.2), CFrame = CFrame.new(p + Vector3.new(0, 9.8, 0)), Color = C(40, 40, 45), Material = M.Metal, Parent = fence })
		light(glow, C(255, 190, 120), 22, 1.3)
	end)

	-- rangée d'arbres juste derrière la clôture (côté montagnes)
	perimeter(17, -9, function(p)
		local pos = p + Vector3.new(rng:NextNumber(-4, 4), 0, rng:NextNumber(-4, 4))
		if WINTER or rng:NextNumber() < 0.4 then
			pine(deco, pos, rng:NextNumber(1.1, 1.8))
		else
			tree(deco, pos, rng:NextNumber(1.2, 1.8), rng)
		end
	end)
end

local function buildDecor(map)
	local deco = Instance.new("Folder")
	deco.Name = "Decor"
	deco.Parent = map
	local rng = Random.new(2026)

	-- forêt tout autour
	local placed = 0
	local tries = 0
	while placed < 70 and tries < 800 do
		tries += 1
		local x, z = rng:NextNumber(-285, 285), rng:NextNumber(-205, 205)
		local outside = math.abs(z) > 96 or math.abs(x) > 168
		local nearPond = false
		for _, p in { Vector3.new(-225, 0, 150), Vector3.new(225, 0, -150), Vector3.new(-230, 0, -40), Vector3.new(230, 0, 40) } do
			if (Vector3.new(x, 0, z) - p).Magnitude < 28 then
				nearPond = true
			end
		end
		local onPath = false
		for _, px in { -140, -70, 0, 70, 140 } do
			if math.abs(x - px) < 9 and math.abs(z) < 145 then
				onPath = true
			end
		end
		if outside and not nearPond and not onPath then
			if WINTER and rng:NextNumber() < 0.5 then
				pine(deco, Vector3.new(x, 0, z), rng:NextNumber(0.9, 1.5))
			else
				tree(deco, Vector3.new(x, 0, z), rng:NextNumber(0.9, 1.6), rng)
			end
			placed += 1
		end
	end
	-- buissons fleuris le long des allées
	for x = -160, 160, 16 do
		for _, z in { 34.5, -34.5 } do
			local nearDoor = false
			for _, dx in { -105, -35, 35, 105 } do
				if math.abs(x - dx) < 12 then
					nearDoor = true
				end
			end
			if not nearDoor and math.abs(x) > 14 then
				bush(deco, Vector3.new(x, 0, z + (z > 0 and -0.5 or 0.5)), rng:NextNumber(3, 4.5), rng)
			end
		end
	end
	-- rochers
	for _ = 1, 18 do
		local x, z = rng:NextNumber(-280, 280), rng:NextNumber(-200, 200)
		if math.abs(z) > 100 or math.abs(x) > 170 then
			local s = rng:NextNumber(3, 7)
			part({ Name = "Rock", Shape = Enum.PartType.Ball, Size = Vector3.one * s, CFrame = CFrame.new(x, s * 0.2, z), Color = C(120, 125, 130), Material = M.Slate, Parent = deco })
		end
	end
	-- lampadaires
	for _, x in { -140, -70, 70, 140 } do
		for _, z in { 31, -31 } do
			lamp(deco, Vector3.new(x, 0, z))
		end
	end
	for _, x in { -170, 170 } do
		lamp(deco, Vector3.new(x, 0, 12))
		lamp(deco, Vector3.new(x, 0, -12))
	end
	-- fontaine (remplacée par le grand sapin pendant Noël)
	if not Config.IsChristmas() then
		fountain(deco, Vector3.new(0, 0, -20))
	end
	buildEnclosure(deco)

	-- murs invisibles au bord de la map
	for _, w in { { Vector3.new(0, 30, 212), Vector3.new(600, 80, 2) }, { Vector3.new(0, 30, -212), Vector3.new(600, 80, 2) }, { Vector3.new(292, 30, 0), Vector3.new(2, 80, 440) }, { Vector3.new(-292, 30, 0), Vector3.new(2, 80, 440) } } do
		part({ Name = "Boundary", Size = w[2], CFrame = CFrame.new(w[1]), Transparency = 1, Parent = deco })
	end
end

-- ------------------------------------------------------------
-- Tapis roulant
-- ------------------------------------------------------------
local function buildConveyor(map)
	local length = Config.ConveyorEndX - Config.ConveyorStartX + 20
	part({ Name = "ConveyorFrame", Size = Vector3.new(length + 4, 0.7, 16), CFrame = CFrame.new(0, 0.35, 0), Color = C(55, 58, 68), Material = M.Metal, Parent = map })
	local belt = part({ Name = "Conveyor", Size = Vector3.new(length, 0.4, 11), CFrame = CFrame.new(0, 0.8, 0), Color = C(32, 32, 38), Material = M.Fabric, Parent = map })
	belt:SetAttribute("Length", length)
	for _, z in { -6.6, 6.6 } do
		part({ Name = "Rail", Size = Vector3.new(length, 1.4, 1.2), CFrame = CFrame.new(0, 1.4, z), Color = C(255, 200, 40), Material = M.Metal, Parent = map })
		part({ Name = "RailGlow", Size = Vector3.new(length, 0.25, 1.25), CFrame = CFrame.new(0, 2.15, z), Color = C(255, 240, 150), Material = M.Neon, Parent = map })
	end
	-- arches / portails aux deux bouts
	for i, x in { Config.ConveyorStartX - 6, Config.ConveyorEndX + 6 } do
		local arch = Instance.new("Model")
		arch.Name = "Gate"
		arch.Parent = map
		for _, z in { -9, 9 } do
			part({ Name = "Pillar", Size = Vector3.new(4, 20, 4), CFrame = CFrame.new(x, 10, z), Color = C(70, 60, 110), Material = M.Slate, Parent = arch })
			local orb = part({ Name = "Orb", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.5, CFrame = CFrame.new(x, 21.5, z), Color = C(190, 120, 255), Material = M.Neon, Parent = arch })
			light(orb, C(190, 120, 255), 20, 2)
		end
		part({ Name = "Lintel", Size = Vector3.new(5, 4, 22), CFrame = CFrame.new(x, 19, 0), Color = C(70, 60, 110), Material = M.Slate, Parent = arch })
		local portal = part({ Name = "Portal", Size = Vector3.new(0.6, 15, 14), CFrame = CFrame.new(x, 8.5, 0), Color = C(150, 80, 255), Material = M.Neon, Transparency = 0.35, CanCollide = false, Parent = arch })
		local swirl = Instance.new("ParticleEmitter")
		swirl.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		swirl.Color = ColorSequence.new(C(220, 160, 255), C(120, 220, 255))
		swirl.Rate = 30
		swirl.Lifetime = NumberRange.new(1, 2)
		swirl.Speed = NumberRange.new(2, 4)
		swirl.SpreadAngle = Vector2.new(180, 180)
		swirl.Size = NumberSequence.new(0.6)
		swirl.LightEmission = 1
		swirl.Parent = portal
		-- panneau sur la face intérieure (côté joueurs)
		local sign = part({ Name = "GateSign", Size = Vector3.new(1, 3.2, 20), CFrame = CFrame.new(x + (i == 1 and 3 or -3), 19, 0), Color = C(255, 200, 40), Parent = arch })
		surfaceText(sign, i == 1 and Enum.NormalId.Right or Enum.NormalId.Left, i == 1 and "BRAINROTS IN" or "LAST CHANCE!", C(40, 20, 0))
	end
end

-- ------------------------------------------------------------
-- Bases = maisons
-- ------------------------------------------------------------
local function buildBase(index, center, parent)
	local cf = CFrame.lookAt(center, Vector3.new(center.X, center.Y, 0))
	local model = Instance.new("Model")
	model.Name = "Base" .. index
	model:SetAttribute("Index", index)
	model:SetAttribute("OwnerId", 0)
	model:SetAttribute("LockedUntil", 0)
	model:SetAttribute("LockReadyAt", 0)
	model.Parent = parent

	local hue = (index - 1) / Config.BaseCount
	local accent = Color3.fromHSV(hue, 0.65, 1)
	local wallColor = Color3.fromHSV(hue, 0.25, 0.95)
	local trim = C(245, 240, 230)

	-- ===== MAISON "AESTHETIC" =====
	local wood = C(205, 160, 115)
	local darkWood = C(95, 62, 42)
	local plaster = Color3.fromHSV(hue, 0.2, 1)
	local soft = accent:Lerp(Color3.new(1, 1, 1), 0.65)

	-- parquet + grand tapis pastel bordé de néon
	part({ Name = "Floor", Size = Vector3.new(BASE_W, 1, BASE_D), CFrame = cf * CFrame.new(0, 0.5, 0), Color = wood, Material = M.WoodPlanks, Parent = model })
	part({ Name = "Rug", Size = Vector3.new(BASE_W - 8, 0.12, BASE_D - 14), CFrame = cf * CFrame.new(0, 1.06, 3), Color = soft, Material = M.Fabric, CanCollide = false, Parent = model })
	for _, e in {
		{ Vector3.new(BASE_W - 8, 0.14, 0.35), Vector3.new(0, 1.1, 3 - (BASE_D - 14) / 2) },
		{ Vector3.new(BASE_W - 8, 0.14, 0.35), Vector3.new(0, 1.1, 3 + (BASE_D - 14) / 2) },
		{ Vector3.new(0.35, 0.14, BASE_D - 14), Vector3.new(-(BASE_W - 8) / 2, 1.1, 3) },
		{ Vector3.new(0.35, 0.14, BASE_D - 14), Vector3.new((BASE_W - 8) / 2, 1.1, 3) },
	} do
		part({ Name = "RugGlow", Size = e[1], CFrame = cf * CFrame.new(e[2]), Color = accent, Material = M.Neon, CanCollide = false, Parent = model })
	end
	-- allée d'entrée dehors
	part({ Name = "Path", Size = Vector3.new(DOOR_W, 0.4, 10), CFrame = cf * CFrame.new(0, 0.2, -BASE_D / 2 - 5), Color = C(225, 220, 210), Material = M.Slate, Parent = model })
	part({ Name = "Carpet", Size = Vector3.new(DOOR_W - 2, 0.12, 10), CFrame = cf * CFrame.new(0, 1.06, -BASE_D / 2 + 5), Color = accent:Lerp(Color3.new(0, 0, 0), 0.15), Material = M.Fabric, CanCollide = false, Parent = model })

	-- murs : enduit pastel, soubassement en bois, ruban LED en haut
	local frontSeg = (BASE_W - DOOR_W) / 2
	local walls = {
		{ Vector3.new(frontSeg, WALL_H, 1), CFrame.new(-(DOOR_W / 2 + frontSeg / 2), WALL_H / 2 + 1, -BASE_D / 2) },
		{ Vector3.new(frontSeg, WALL_H, 1), CFrame.new(DOOR_W / 2 + frontSeg / 2, WALL_H / 2 + 1, -BASE_D / 2) },
		{ Vector3.new(1, WALL_H, BASE_D), CFrame.new(-BASE_W / 2, WALL_H / 2 + 1, 0) },
		{ Vector3.new(1, WALL_H, BASE_D), CFrame.new(BASE_W / 2, WALL_H / 2 + 1, 0) },
		{ Vector3.new(BASE_W, WALL_H, 1), CFrame.new(0, WALL_H / 2 + 1, BASE_D / 2) },
	}
	for _, w in walls do
		local flat = w[1] * Vector3.new(1, 0, 1)
		part({ Name = "Wall", Size = w[1], CFrame = cf * w[2], Color = plaster, Material = M.Plaster, Parent = model })
		part({ Name = "Wainscot", Size = flat + Vector3.new(0.3, 5, 0.3), CFrame = cf * w[2] * CFrame.new(0, -WALL_H / 2 + 2.5, 0), Color = darkWood, Material = M.WoodPlanks, Parent = model })
		part({ Name = "Trim", Size = flat + Vector3.new(0.4, 0.4, 0.4), CFrame = cf * w[2] * CFrame.new(0, -WALL_H / 2 + 5.1, 0), Color = C(255, 250, 240), Parent = model })
		part({ Name = "Cornice", Size = flat + Vector3.new(0.6, 1, 0.6), CFrame = cf * w[2] * CFrame.new(0, WALL_H / 2 - 0.5, 0), Color = C(255, 250, 240), Parent = model })
		part({ Name = "LED", Size = flat + Vector3.new(0.3, 0.35, 0.3), CFrame = cf * w[2] * CFrame.new(0, WALL_H / 2 - 1.6, 0), Color = accent, Material = M.Neon, CanCollide = false, Parent = model })
	end
	-- poteaux d'angle en bois avec lanternes
	for _, px in { -BASE_W / 2, BASE_W / 2 } do
		for _, pz in { -BASE_D / 2, BASE_D / 2 } do
			part({ Name = "Pillar", Size = Vector3.new(2.4, WALL_H + 1, 2.4), CFrame = cf * CFrame.new(px, WALL_H / 2 + 1.5, pz), Color = darkWood, Material = M.WoodPlanks, Parent = model })
			part({ Name = "Lantern", Size = Vector3.new(2.2, 2.6, 2.2), CFrame = cf * CFrame.new(px, WALL_H + 4.4, pz), Color = C(255, 240, 210), Material = M.Glass, Transparency = 0.3, Parent = model })
			local core = part({ Name = "LanternCore", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.3, CFrame = cf * CFrame.new(px, WALL_H + 4.4, pz), Color = C(255, 205, 130), Material = M.Neon, CanCollide = false, Parent = model })
			part({ Name = "LanternCap", Size = Vector3.new(2.6, 0.4, 2.6), CFrame = cf * CFrame.new(px, WALL_H + 5.9, pz), Color = darkWood, Material = M.Metal, Parent = model })
			light(core, C(255, 200, 130), 18, 1.4)
		end
	end
	-- grandes baies vitrées + jardinières fleuries
	local flowerColors = { C(255, 120, 180), C(255, 220, 80), C(190, 120, 255), C(255, 255, 255), C(255, 140, 90) }
	local fi = 0
	local function flowers(cframe, length, alongX)
		for k = 0, math.floor(length / 1.6) do
			fi += 1
			local off = -length / 2 + k * 1.6
			local pos = alongX and Vector3.new(off, 0.9, 0) or Vector3.new(0, 0.9, off)
			part({ Name = "Flower", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.1, CFrame = cframe * CFrame.new(pos), Color = flowerColors[fi % #flowerColors + 1], CanCollide = false, Parent = model })
			part({ Name = "Leaf", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.3, CFrame = cframe * CFrame.new(pos * Vector3.new(1, 0.4, 1) + (alongX and Vector3.new(0.8, 0, 0) or Vector3.new(0, 0, 0.8))), Color = C(70, 170, 80), Material = M.Grass, CanCollide = false, Parent = model })
		end
	end
	for _, side in { -1, 1 } do
		for _, z in { -10, 10 } do
			part({ Name = "WindowFrame", Size = Vector3.new(1.4, 10.6, 12.6), CFrame = cf * CFrame.new(side * BASE_W / 2, 12, z), Color = C(255, 250, 240), Parent = model })
			part({ Name = "Window", Size = Vector3.new(1.5, 9.6, 11.6), CFrame = cf * CFrame.new(side * BASE_W / 2, 12, z), Color = C(185, 225, 255), Material = M.Glass, Transparency = 0.4, Parent = model })
			part({ Name = "Mullion", Size = Vector3.new(1.6, 9.6, 0.4), CFrame = cf * CFrame.new(side * BASE_W / 2, 12, z), Color = C(255, 250, 240), Parent = model })
			local box = cf * CFrame.new(side * (BASE_W / 2 + 1.3), 6.4, z)
			part({ Name = "Planter", Size = Vector3.new(1.6, 1.2, 12), CFrame = box, Color = darkWood, Material = M.WoodPlanks, Parent = model })
			flowers(box, 11, false)
		end
	end
	for _, x in { -16, 16 } do
		part({ Name = "WindowFrame", Size = Vector3.new(12.6, 10.6, 1.4), CFrame = cf * CFrame.new(x, 12, BASE_D / 2), Color = C(255, 250, 240), Parent = model })
		part({ Name = "Window", Size = Vector3.new(11.6, 9.6, 1.5), CFrame = cf * CFrame.new(x, 12, BASE_D / 2), Color = C(185, 225, 255), Material = M.Glass, Transparency = 0.4, Parent = model })
	end
	-- toit plat avec grande verrière, bordure néon et guirlande lumineuse
	local roofY = WALL_H + 1.6
	local rim = 7
	for _, r in {
		{ Vector3.new(BASE_W + 6, 1.2, rim), Vector3.new(0, roofY, -(BASE_D + 6) / 2 + rim / 2) },
		{ Vector3.new(BASE_W + 6, 1.2, rim), Vector3.new(0, roofY, (BASE_D + 6) / 2 - rim / 2) },
		{ Vector3.new(rim, 1.2, BASE_D + 6 - rim * 2), Vector3.new(-(BASE_W + 6) / 2 + rim / 2, roofY, 0) },
		{ Vector3.new(rim, 1.2, BASE_D + 6 - rim * 2), Vector3.new((BASE_W + 6) / 2 - rim / 2, roofY, 0) },
	} do
		part({ Name = "RoofRim", Size = r[1], CFrame = cf * CFrame.new(r[2]), Color = C(250, 248, 245), Parent = model })
	end
	part({ Name = "Roof", Size = Vector3.new(BASE_W + 6 - rim * 2, 0.4, BASE_D + 6 - rim * 2), CFrame = cf * CFrame.new(0, roofY + 0.3, 0), Color = soft, Material = M.Glass, Transparency = 0.6, Parent = model })
	for _, x in { -BASE_W / 4, 0, BASE_W / 4 } do
		part({ Name = "Beam", Size = Vector3.new(0.8, 0.8, BASE_D + 6 - rim * 2), CFrame = cf * CFrame.new(x, roofY + 0.5, 0), Color = darkWood, Material = M.WoodPlanks, Parent = model })
	end
	for _, e in {
		{ Vector3.new(BASE_W + 6.4, 0.4, 0.4), Vector3.new(0, roofY - 0.4, -(BASE_D + 6) / 2) },
		{ Vector3.new(BASE_W + 6.4, 0.4, 0.4), Vector3.new(0, roofY - 0.4, (BASE_D + 6) / 2) },
		{ Vector3.new(0.4, 0.4, BASE_D + 6.4), Vector3.new(-(BASE_W + 6) / 2, roofY - 0.4, 0) },
		{ Vector3.new(0.4, 0.4, BASE_D + 6.4), Vector3.new((BASE_W + 6) / 2, roofY - 0.4, 0) },
	} do
		part({ Name = "RoofGlow", Size = e[1], CFrame = cf * CFrame.new(e[2]), Color = accent, Material = M.Neon, CanCollide = false, Parent = model })
	end
	local bulbColors = { C(255, 90, 90), C(255, 220, 80), C(90, 220, 255), C(150, 255, 120), C(255, 120, 230) }
	for k = 0, 19 do
		local x = -(BASE_W + 4) / 2 + k * (BASE_W + 4) / 19
		local sag = math.sin((k % 5) / 4 * math.pi) * 0.8
		part({ Name = "StringLight", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.7, CFrame = cf * CFrame.new(x, roofY - 1.3 - sag, -(BASE_D + 6) / 2 + 0.3), Color = bulbColors[k % #bulbColors + 1], Material = M.Neon, CanCollide = false, Parent = model })
	end
	-- jardin devant : massifs, petits sapins/arbustes et lanternes sur pied
	for _, side in { -1, 1 } do
		local bed = cf * CFrame.new(side * (DOOR_W / 2 + 8), 0.6, -BASE_D / 2 - 4)
		part({ Name = "GardenBed", Size = Vector3.new(12, 1.2, 6), CFrame = bed, Color = darkWood, Material = M.WoodPlanks, Parent = model })
		part({ Name = "Soil", Size = Vector3.new(11.2, 0.2, 5.2), CFrame = bed * CFrame.new(0, 0.6, 0), Color = WINTER and C(245, 248, 255) or C(90, 60, 40), Material = WINTER and M.Snow or M.Ground, Parent = model })
		flowers(bed * CFrame.new(0, 0.2, -1.2), 10, true)
		part({ Name = "Shrub", Shape = Enum.PartType.Ball, Size = Vector3.one * 4.2, CFrame = bed * CFrame.new(side * 3.5, 2.4, 1), Color = C(60, 150, 80), Material = M.Grass, CanCollide = false, Parent = model })
		if WINTER then
			part({ Name = "SnowCap", Shape = Enum.PartType.Ball, Size = Vector3.one * 3.4, CFrame = bed * CFrame.new(side * 3.5, 3.4, 1), Color = C(250, 252, 255), Material = M.Snow, CanCollide = false, Parent = model })
		end
		local post = cf * CFrame.new(side * (DOOR_W / 2 + 1.5), 0, -BASE_D / 2 - 9)
		part({ Name = "LampPost", Size = Vector3.new(0.6, 6, 0.6), CFrame = post * CFrame.new(0, 3, 0), Color = darkWood, Material = M.Metal, Parent = model })
		local lb = part({ Name = "LampGlow", Size = Vector3.new(1.4, 1.6, 1.4), CFrame = post * CFrame.new(0, 6.6, 0), Color = C(255, 210, 140), Material = M.Neon, CanCollide = false, Parent = model })
		light(lb, C(255, 200, 130), 14, 1.2)
	end

	-- porte : encadrement + barrière laser
	for _, side in { -1, 1 } do
		part({ Name = "DoorPost", Size = Vector3.new(2, WALL_H + 2, 2), CFrame = cf * CFrame.new(side * (DOOR_W / 2 + 1), WALL_H / 2 + 2, -BASE_D / 2 - 0.4), Color = accent, Material = M.SmoothPlastic, Parent = model })
	end
	local barrier = part({
		Name = "Barrier",
		Size = Vector3.new(DOOR_W, WALL_H, 0.4),
		CFrame = cf * CFrame.new(0, WALL_H / 2 + 1, -BASE_D / 2),
		Color = C(255, 40, 60),
		Material = M.ForceField,
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		Parent = model,
	})
	local lasers = {}
	for k = 1, 7 do
		table.insert(lasers, part({ Name = "Laser", Size = Vector3.new(DOOR_W, 0.25, 0.25), CFrame = cf * CFrame.new(0, 1 + k * 2.6, -BASE_D / 2), Color = C(255, 30, 50), Material = M.Neon, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, Parent = model }))
	end

	-- enseigne
	local sign = part({ Name = "Sign", Size = Vector3.new(DOOR_W + 8, 4.5, 1), CFrame = cf * CFrame.new(0, WALL_H + 5.4, -BASE_D / 2 - 3.6), Color = C(35, 30, 45), Parent = model })
	part({ Name = "SignFrame", Size = Vector3.new(DOOR_W + 9, 5.5, 0.8), CFrame = cf * CFrame.new(0, WALL_H + 5.4, -BASE_D / 2 - 3.2), Color = accent, Material = M.Neon, Parent = model })
	local signLabel = surfaceText(sign, Enum.NormalId.Front, "Free Base", C(255, 255, 255))
	local statusPart = part({ Name = "Status", Size = Vector3.new(DOOR_W, 2.4, 0.5), CFrame = cf * CFrame.new(0, WALL_H - 1.4, -BASE_D / 2 - 1), Color = C(25, 25, 32), Parent = model })
	local statusLabel = surfaceText(statusPart, Enum.NormalId.Front, "OPEN", C(120, 255, 120))

	-- bouton de verrouillage
	part({ Name = "LockStand", Size = Vector3.new(4.4, 2, 4.4), CFrame = cf * CFrame.new(BASE_W / 2 - 6, 2, -BASE_D / 2 + 6), Color = C(60, 60, 70), Material = M.Metal, Parent = model })
	local lockButton = part({
		Name = "LockButton",
		Size = Vector3.new(3.6, 0.8, 3.6),
		CFrame = cf * CFrame.new(BASE_W / 2 - 6, 3.4, -BASE_D / 2 + 6),
		Color = C(255, 50, 60),
		Material = M.Neon,
		Parent = model,
	})
	surfaceText(lockButton, Enum.NormalId.Top, "LOCK", C(255, 255, 255))

	-- plaque de collecte dorée
	part({ Name = "CollectBorder", Size = Vector3.new(9, 0.5, 9), CFrame = cf * CFrame.new(-(BASE_W / 2 - 7), 1.2, -BASE_D / 2 + 7), Color = C(255, 240, 160), Material = M.Neon, Parent = model })
	local collectPad = part({
		Name = "CollectPad",
		Size = Vector3.new(8, 0.7, 8),
		CFrame = cf * CFrame.new(-(BASE_W / 2 - 7), 1.35, -BASE_D / 2 + 7),
		Color = C(255, 200, 40),
		Material = M.Foil,
		Parent = model,
	})
	local collectLabel = surfaceText(collectPad, Enum.NormalId.Top, "COLLECT", C(60, 30, 0))
	local coins = Instance.new("ParticleEmitter")
	coins.Name = "Coins"
	coins.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	coins.Color = ColorSequence.new(C(255, 220, 60))
	coins.Rate = 0
	coins.Lifetime = NumberRange.new(0.6, 1)
	coins.Speed = NumberRange.new(8, 14)
	coins.SpreadAngle = Vector2.new(30, 30)
	coins.Acceleration = Vector3.new(0, -30, 0)
	coins.Size = NumberSequence.new(0.6)
	coins.LightEmission = 1
	coins.EmissionDirection = Enum.NormalId.Top
	coins.Parent = collectPad

	-- plantes dans les coins intérieurs
	for _, px in { -BASE_W / 2 + 3, BASE_W / 2 - 3 } do
		local pz = BASE_D / 2 - 3
		part({ Name = "Pot", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.4, 3, 3), CFrame = cf * CFrame.new(px, 2.2, pz) * UP, Color = C(190, 100, 60), Material = M.Concrete, Parent = model })
		part({ Name = "Plant", Shape = Enum.PartType.Ball, Size = Vector3.one * 4, CFrame = cf * CFrame.new(px, 5, pz), Color = C(70, 170, 80), Material = M.Grass, CanCollide = false, Parent = model })
	end

	-- piédestaux (5 colonnes x 4 rangées = 20)
	local slots = {}
	local i = 0
	for row = 0, 3 do
		for col = -2, 2 do
			i += 1
			local padCF = cf * CFrame.new(col * 10, 1.6, -3 + row * 8.5)
			local pad = part({
				Name = "Slot" .. i,
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(1.2, 6.4, 6.4),
				CFrame = padCF * UP,
				Color = C(235, 235, 240),
				Material = M.Marble,
				Transparency = 1,
				CanCollide = false,
				Parent = model,
			})
			local ring = part({
				Name = "Ring" .. i,
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.3, 6.9, 6.9),
				CFrame = padCF * CFrame.new(0, 0.6, 0) * UP,
				Color = accent,
				Material = M.Neon,
				Transparency = 1,
				CanCollide = false,
				Parent = model,
			})
			local bb = Instance.new("BillboardGui")
			bb.Name = "Stored"
			bb.Size = UDim2.new(0, 130, 0, 32)
			bb.StudsOffset = Vector3.new(0, 1.6, 0)
			bb.MaxDistance = 45
			bb.LightInfluence = 0
			bb.Enabled = false
			bb.Parent = pad
			local l = Instance.new("TextLabel")
			l.Name = "Text"
			l.Size = UDim2.fromScale(1, 1)
			l.BackgroundTransparency = 1
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.TextColor3 = C(120, 255, 120)
			l.TextStrokeTransparency = 0
			l.Text = "$0"
			l.Parent = bb
			slots[i] = { Index = i, Pad = pad, Ring = ring, Accent = accent, CFrame = padCF * CFrame.new(0, 0.75, 0), Label = l, Billboard = bb, Model = nil, Data = nil, Stored = 0 }
		end
	end

	return {
		Index = index,
		Model = model,
		CFrame = cf,
		Accent = accent,
		Barrier = barrier,
		Lasers = lasers,
		LockButton = lockButton,
		CollectPad = collectPad,
		CollectLabel = collectLabel,
		SignLabel = signLabel,
		StatusLabel = statusLabel,
		Slots = slots,
		SpawnCFrame = cf * CFrame.new(0, 4, -BASE_D / 2 + 10) * CFrame.Angles(0, math.pi, 0),
		Owner = nil,
	}
end

function World.IsInsideBase(base, position: Vector3): boolean
	local p = base.CFrame:PointToObjectSpace(position)
	return math.abs(p.X) < BASE_W / 2 and math.abs(p.Z) < BASE_D / 2 and p.Y < WALL_H + 2
end

function World.Build()
	setupLighting()
	buildTerrain()

	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace

	buildConveyor(map)
	buildDecor(map)

	-- spawn
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(10, 0.6, 10)
	spawn.CFrame = CFrame.new(0, 0.3, 18)
	spawn.Color = C(240, 240, 245)
	spawn.Material = M.Marble
	spawn.Parent = map
	for _, d in spawn:GetChildren() do
		if d:IsA("Decal") then
			d:Destroy()
		end
	end
	part({ Name = "SpawnRing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 14, 14), CFrame = CFrame.new(0, 0.1, 18) * UP, Color = C(255, 200, 40), Material = M.Neon, CanCollide = false, Parent = map })

	-- bases
	local basesFolder = Instance.new("Folder")
	basesFolder.Name = "Bases"
	basesFolder.Parent = workspace
	local bases = {}
	local xs = { -105, -35, 35, 105 }
	local idx = 0
	for _, z in { 60, -60 } do
		for _, x in xs do
			idx += 1
			if idx > Config.BaseCount then
				break
			end
			bases[idx] = buildBase(idx, Vector3.new(x, 0, z), basesFolder)
		end
	end

	-- tableau du classement
	local board = part({ Name = "Leaderboard", Size = Vector3.new(20, 24, 1), CFrame = CFrame.new(0, 14, 31), Color = C(25, 22, 35), Parent = map })
	part({ Name = "BoardFrame", Size = Vector3.new(21.5, 25.5, 0.8), CFrame = CFrame.new(0, 14, 31.3), Color = C(255, 200, 40), Material = M.Neon, Parent = map })
	for _, x in { -9, 9 } do
		part({ Name = "BoardLeg", Size = Vector3.new(1.4, 3, 1.4), CFrame = CFrame.new(x, 1.5, 31.3), Color = C(40, 40, 45), Material = M.Metal, Parent = map })
	end
	local sg = Instance.new("SurfaceGui")
	sg.Name = "BoardGui"
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 25
	sg.LightInfluence = 0
	sg.Parent = board
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.1, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = C(255, 215, 0)
	title.Text = "TOP EARNERS"
	title.Parent = sg
	local list = Instance.new("Frame")
	list.Name = "List"
	list.Size = UDim2.new(1, -20, 0.88, 0)
	list.Position = UDim2.new(0, 10, 0.11, 0)
	list.BackgroundTransparency = 1
	list.Parent = sg
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	return bases, list
end

return World
