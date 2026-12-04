--!nocheck
-- ============================================================
--  Fabrique les modèles 3D des Brainrots, pièce par pièce
--  (corps, baskets, bras, ailes, chapeaux, visages, effets de rareté)
--  Un vrai modèle dans ReplicatedStorage > GooberModels > <Id> remplace la version en blocs.
-- ============================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)

local Factory = {}

local BLACK = Color3.fromRGB(25, 25, 30)
local WHITE = Color3.fromRGB(250, 250, 250)

function Factory.GetIncome(id: string, mutation: string): number
	local def = Goobers.ById[id]
	local mut = Config.MutationByName[mutation] or Config.MutationByName.Normal
	return def.Income * mut.Mult
end

function Factory.GetPrice(id: string, mutation: string): number
	local def = Goobers.ById[id]
	local mut = Config.MutationByName[mutation] or Config.MutationByName.Normal
	return def.Price * mut.Mult
end

-- ------------------------------------------------------------
-- Constructeur
-- ------------------------------------------------------------
local Builder = {}
Builder.__index = Builder

local function newBuilder(model, root)
	return setmetatable({ Model = model, Root = root, Top = 0, Main = {} }, Builder)
end

function Builder:add(props)
	local class = props.Class or "Part"
	local p = Instance.new(class)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in props do
		if k ~= "Class" and k ~= "Main" then
			p[k] = v
		end
	end
	p.Parent = self.Model
	local w = Instance.new("WeldConstraint")
	w.Part0 = self.Root
	w.Part1 = p
	w.Parent = p
	local top = p.Position.Y + p.Size.Magnitude * 0.35
	if top > self.Top then
		self.Top = top
	end
	if props.Main then
		table.insert(self.Main, p)
	end
	return p
end

local function cyl(len, diam)
	return Vector3.new(len, diam, diam)
end
local UP = CFrame.Angles(0, 0, math.pi / 2) -- cylindre vertical

-- z de la surface avant du corps (le visage regarde vers -Z)
local function frontZ(shape, w, h, d, x, y)
	if shape == "ball" then
		local r = w / 2
		return -math.sqrt(math.max(r * r - x * x - y * y, r * r * 0.15))
	end
	return -d / 2
end

local function buildFace(b, def, shape, S, w, h, d)
	local face = def.Face or "happy"
	local eyeY = h * 0.14
	local eyeX = w * 0.2
	local eyeSize = S * 0.27
	for i, side in { -1, 1 } do
		local x = side * eyeX
		local size = eyeSize
		if face == "derp" and i == 2 then
			size = eyeSize * 1.35
		end
		local z = frontZ(shape, w, h, d, x, eyeY)
		b:add({ Name = "Eye", Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = CFrame.new(x, eyeY, z + size * 0.2), Color = WHITE })
		local px = (face == "derp") and (x + side * size * 0.15) or x
		local py = (face == "derp" and i == 1) and (eyeY + size * 0.15) or eyeY
		b:add({ Name = "Pupil", Shape = Enum.PartType.Ball, Size = Vector3.one * size * 0.5, CFrame = CFrame.new(px, py, z - size * 0.22), Color = BLACK })
	end
	local mouthY = -h * 0.14
	local mz = frontZ(shape, w, h, d, 0, mouthY)
	if face == "shades" then
		local sz = frontZ(shape, w, h, d, 0, eyeY)
		b:add({ Name = "Shades", Size = Vector3.new(w * 0.72, S * 0.2, S * 0.08), CFrame = CFrame.new(0, eyeY, sz - S * 0.17), Color = BLACK, Material = Enum.Material.Glass, Reflectance = 0.3 })
		b:add({ Name = "Mouth", Size = Vector3.new(w * 0.28, S * 0.06, S * 0.06), CFrame = CFrame.new(0, mouthY, mz - S * 0.01) * CFrame.Angles(0, 0, 0.15), Color = BLACK })
	elseif face == "angry" then
		for _, side in { -1, 1 } do
			local z = frontZ(shape, w, h, d, side * eyeX, eyeY + S * 0.2)
			b:add({ Name = "Brow", Size = Vector3.new(S * 0.28, S * 0.07, S * 0.07), CFrame = CFrame.new(side * eyeX, eyeY + S * 0.19, z - S * 0.04) * CFrame.Angles(0, 0, side * 0.45), Color = BLACK })
		end
		b:add({ Name = "Mouth", Size = Vector3.new(w * 0.35, S * 0.07, S * 0.06), CFrame = CFrame.new(0, mouthY, mz - S * 0.01), Color = Color3.fromRGB(90, 20, 20) })
	elseif face == "mustache" then
		for _, side in { -1, 1 } do
			b:add({ Name = "Mustache", Size = Vector3.new(S * 0.32, S * 0.1, S * 0.08), CFrame = CFrame.new(side * S * 0.15, mouthY + S * 0.06, mz - S * 0.05) * CFrame.Angles(0, 0, side * -0.3), Color = BLACK })
		end
	elseif face == "teeth" then
		b:add({ Name = "Mouth", Size = Vector3.new(w * 0.42, S * 0.17, S * 0.06), CFrame = CFrame.new(0, mouthY, mz), Color = Color3.fromRGB(70, 10, 10) })
		b:add({ Name = "Teeth", Size = Vector3.new(w * 0.4, S * 0.07, S * 0.05), CFrame = CFrame.new(0, mouthY + S * 0.04, mz - S * 0.02), Color = WHITE })
	elseif face == "derp" then
		b:add({ Name = "Mouth", Size = Vector3.new(w * 0.3, S * 0.07, S * 0.06), CFrame = CFrame.new(0, mouthY, mz), Color = Color3.fromRGB(90, 20, 20) })
		b:add({ Name = "Tongue", Size = Vector3.new(S * 0.14, S * 0.18, S * 0.05), CFrame = CFrame.new(S * 0.05, mouthY - S * 0.1, mz - S * 0.02), Color = Color3.fromRGB(255, 110, 140) })
	else -- happy
		b:add({ Name = "Mouth", Size = Vector3.new(w * 0.3, S * 0.07, S * 0.06), CFrame = CFrame.new(0, mouthY, mz), Color = Color3.fromRGB(90, 20, 20) })
		for _, side in { -1, 1 } do
			b:add({ Name = "Smile", Size = Vector3.new(S * 0.1, S * 0.07, S * 0.06), CFrame = CFrame.new(side * w * 0.17, mouthY + S * 0.03, mz) * CFrame.Angles(0, 0, side * 0.6), Color = Color3.fromRGB(90, 20, 20) })
			b:add({ Name = "Cheek", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.13, CFrame = CFrame.new(side * w * 0.3, mouthY + S * 0.06, frontZ(shape, w, h, d, side * w * 0.3, mouthY) + S * 0.02), Color = Color3.fromRGB(255, 130, 150) })
		end
	end
end

local function buildHat(b, def, S, w, h, d, color2)
	local hat = def.Hat
	local y = h / 2
	if hat == "crown" then
		b:add({ Name = "Crown", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.24, S * 0.6), CFrame = CFrame.new(0, y + S * 0.08, 0) * UP, Color = Color3.fromRGB(255, 205, 40), Material = Enum.Material.Foil })
		for k = 0, 4 do
			local a = k / 5 * math.pi * 2
			b:add({ Name = "Gem", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.13, CFrame = CFrame.new(math.cos(a) * S * 0.3, y + S * 0.24, math.sin(a) * S * 0.3), Color = ({ Color3.fromRGB(255, 40, 60), Color3.fromRGB(60, 140, 255), Color3.fromRGB(60, 255, 120) })[k % 3 + 1], Material = Enum.Material.Neon })
		end
	elseif hat == "chef" then
		b:add({ Name = "Chef", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.35, S * 0.42), CFrame = CFrame.new(0, y + S * 0.12, 0) * UP, Color = WHITE })
		b:add({ Name = "ChefTop", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.55, CFrame = CFrame.new(0, y + S * 0.38, 0), Color = WHITE })
	elseif hat == "cap" then
		b:add({ Name = "Cap", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.18, S * 0.62), CFrame = CFrame.new(0, y + S * 0.02, 0) * UP, Color = color2 })
		b:add({ Name = "Brim", Size = Vector3.new(S * 0.5, S * 0.05, S * 0.4), CFrame = CFrame.new(0, y - S * 0.04, -S * 0.42), Color = color2 })
	elseif hat == "tophat" then
		b:add({ Name = "TopHat", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.55, S * 0.4), CFrame = CFrame.new(0, y + S * 0.3, 0) * UP, Color = BLACK })
		b:add({ Name = "Brim", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.05, S * 0.7), CFrame = CFrame.new(0, y + S * 0.03, 0) * UP, Color = BLACK })
		b:add({ Name = "Band", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.08, S * 0.41), CFrame = CFrame.new(0, y + S * 0.1, 0) * UP, Color = Color3.fromRGB(200, 30, 40) })
	elseif hat == "halo" then
		local halo = b:add({ Name = "Halo", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.05, S * 0.7), CFrame = CFrame.new(0, y + S * 0.4, 0) * UP, Color = Color3.fromRGB(255, 230, 120), Material = Enum.Material.Neon, Transparency = 0.15 })
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 230, 120)
		l.Range = S * 3
		l.Parent = halo
	elseif hat == "santa" then
		b:add({ Name = "Santa", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.32, S * 0.55), CFrame = CFrame.new(0, y + S * 0.12, 0) * UP, Color = Color3.fromRGB(220, 30, 40) })
		b:add({ Name = "SantaTip", Class = "WedgePart", Size = Vector3.new(S * 0.3, S * 0.4, S * 0.3), CFrame = CFrame.new(S * 0.12, y + S * 0.42, 0) * CFrame.Angles(0, math.pi / 2, -0.5), Color = Color3.fromRGB(220, 30, 40) })
		b:add({ Name = "SantaBrim", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.12, S * 0.62), CFrame = CFrame.new(0, y - S * 0.02, 0) * UP, Color = WHITE })
		b:add({ Name = "SantaBall", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.18, CFrame = CFrame.new(S * 0.3, y + S * 0.55, 0), Color = WHITE })
	elseif hat == "helmet" then
		b:add({ Name = "Helmet", Shape = Enum.PartType.Ball, Size = Vector3.one * math.max(w, h, d) * 1.25, CFrame = CFrame.new(0, 0, 0), Color = Color3.fromRGB(200, 230, 255), Material = Enum.Material.Glass, Transparency = 0.6 })
	elseif hat == "horns" then
		for _, side in { -1, 1 } do
			b:add({ Name = "Horn", Class = "WedgePart", Size = Vector3.new(S * 0.1, S * 0.35, S * 0.18), CFrame = CFrame.new(side * w * 0.28, y + S * 0.1, 0) * CFrame.Angles(0, 0, side * -0.35), Color = Color3.fromRGB(245, 235, 210) })
		end
	end
end

local function buildLegs(b, def, S, w, h, d, color, color2)
	local legs = def.Legs or "stubby"
	if legs == "sneakers" then
		local L, shoeH = S * 0.32, S * 0.2
		for _, side in { -1, 1 } do
			local x = side * w * 0.22
			b:add({ Name = "Leg", Shape = Enum.PartType.Cylinder, Size = cyl(L + S * 0.05, S * 0.13), CFrame = CFrame.new(x, -h / 2 - L / 2 + S * 0.03, 0) * UP, Color = color2, Main = false })
			b:add({ Name = "Sneaker", Size = Vector3.new(S * 0.3, shoeH, S * 0.46), CFrame = CFrame.new(x, -h / 2 - L - shoeH / 2, -S * 0.07), Color = WHITE })
			b:add({ Name = "Swoosh", Size = Vector3.new(S * 0.31, shoeH * 0.3, S * 0.3), CFrame = CFrame.new(x, -h / 2 - L - shoeH * 0.45, -S * 0.07), Color = Color3.fromRGB(230, 40, 50), Material = Enum.Material.Neon })
			b:add({ Name = "Sole", Size = Vector3.new(S * 0.31, shoeH * 0.25, S * 0.47), CFrame = CFrame.new(x, -h / 2 - L - shoeH * 0.88, -S * 0.07), Color = BLACK })
		end
		return h / 2 + L + shoeH
	elseif legs == "tall" then
		local L = S * 0.6
		for _, side in { -1, 1 } do
			local x = side * w * 0.2
			b:add({ Name = "Leg", Shape = Enum.PartType.Cylinder, Size = cyl(L + S * 0.05, S * 0.11), CFrame = CFrame.new(x, -h / 2 - L / 2 + S * 0.03, 0) * UP, Color = color2 })
			b:add({ Name = "Foot", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.2, CFrame = CFrame.new(x, -h / 2 - L, -S * 0.04), Color = color2 })
		end
		return h / 2 + L + S * 0.1
	elseif legs == "none" then
		return h / 2 + S * 0.45
	end
	for _, side in { -1, 1 } do
		b:add({ Name = "Foot", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.34, CFrame = CFrame.new(side * w * 0.24, -h / 2 + S * 0.02, -S * 0.05), Color = color:Lerp(Color3.new(0, 0, 0), 0.25), Main = true })
	end
	return h / 2 + S * 0.15
end

local function buildExtras(b, def, shape, S, w, h, d, color, color2)
	if def.Arms then
		for _, side in { -1, 1 } do
			local x = side * (w / 2 + S * 0.12)
			b:add({ Name = "Arm", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.42, S * 0.11), CFrame = CFrame.new(x, -h * 0.05, 0) * CFrame.Angles(0, 0, side * -0.55), Color = color, Main = true })
			b:add({ Name = "Hand", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.17, CFrame = CFrame.new(x + side * S * 0.17, -h * 0.05 - S * 0.12, 0), Color = color2 })
		end
	end
	if def.Wings then
		for _, side in { -1, 1 } do
			b:add({ Name = "Wing", Class = "WedgePart", Size = Vector3.new(S * 0.07, S * 0.55, S * 0.8), CFrame = CFrame.new(side * (w / 2 + S * 0.2), h * 0.2, S * 0.2) * CFrame.Angles(0, 0, side * -0.6), Color = WHITE, Material = Enum.Material.SmoothPlastic })
		end
	end
	if def.Fin then
		b:add({ Name = "Fin", Class = "WedgePart", Size = Vector3.new(S * 0.08, S * 0.45, S * 0.5), CFrame = CFrame.new(0, h / 2 + S * 0.12, S * 0.1), Color = color2 })
	end
	if def.Tail then
		b:add({ Name = "Tail", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.55, S * 0.1), CFrame = CFrame.new(0, -h * 0.05, d / 2 + S * 0.2) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.5), Color = color2 })
	end
	if def.Propeller then
		b:add({ Name = "Pole", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.35, S * 0.07), CFrame = CFrame.new(0, h / 2 + S * 0.15, 0) * UP, Color = Color3.fromRGB(80, 80, 90), Material = Enum.Material.Metal })
		for _, a in { 0.3, 0.3 + math.pi / 2 } do
			b:add({ Name = "Blade", Size = Vector3.new(S * 1.5, S * 0.04, S * 0.15), CFrame = CFrame.new(0, h / 2 + S * 0.33, 0) * CFrame.Angles(0, a, 0), Color = color2 })
		end
	end
	if def.Spots then
		local dirs = { Vector3.new(0.6, 0.4, -0.7), Vector3.new(-0.7, -0.2, -0.65), Vector3.new(0.9, -0.3, 0.2), Vector3.new(-0.8, 0.5, 0.3), Vector3.new(0.1, 0.8, 0.6), Vector3.new(-0.2, -0.6, 0.8) }
		for _, dir in dirs do
			local u = dir.Unit
			local pos = Vector3.new(u.X * w / 2, u.Y * h / 2, u.Z * d / 2) * 0.95
			b:add({ Name = "Spot", Shape = Enum.PartType.Ball, Size = Vector3.one * S * 0.22, CFrame = CFrame.new(pos), Color = color2 })
		end
	end
	if def.Stripes then
		for _, y in { -h * 0.28, h * 0.32 } do
			if shape == "ball" then
				local r = math.sqrt(math.max((w / 2) ^ 2 - y * y, 0.1))
				b:add({ Name = "Stripe", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.08, r * 2.04), CFrame = CFrame.new(0, y, 0) * UP, Color = color2 })
			elseif shape == "tube" then
				b:add({ Name = "Stripe", Shape = Enum.PartType.Cylinder, Size = cyl(S * 0.09, w * 1.04), CFrame = CFrame.new(0, y, 0) * UP, Color = color2 })
			else
				b:add({ Name = "Stripe", Size = Vector3.new(w * 1.03, S * 0.09, d * 1.03), CFrame = CFrame.new(0, y, 0), Color = color2 })
			end
		end
	end
end

local function rarityEffects(b, rarity, mut, mutation, S)
	local root = b.Root
	local glow = mut.Color or rarity.Color
	if rarity.Order >= 4 or mutation ~= "Normal" then
		local light = Instance.new("PointLight")
		light.Color = glow
		light.Range = S * 3.5
		light.Brightness = 2
		light.Parent = root
	end
	if rarity.Order >= 3 or mutation ~= "Normal" then
		local sparkles = Instance.new("ParticleEmitter")
		sparkles.Name = "Sparkles"
		sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		sparkles.Rate = 3 + rarity.Order * 3
		sparkles.Lifetime = NumberRange.new(0.8, 1.6)
		sparkles.Speed = NumberRange.new(1, 3)
		sparkles.SpreadAngle = Vector2.new(180, 180)
		sparkles.Size = NumberSequence.new(S * 0.12)
		sparkles.Color = ColorSequence.new(glow)
		sparkles.LightEmission = 1
		sparkles.Parent = root
	end
	if rarity.Order >= 6 then
		-- pilier de lumière visible de loin
		local beacon = b:add({ Name = "Beacon", Shape = Enum.PartType.Cylinder, Size = cyl(60, S * 0.25), CFrame = CFrame.new(0, 32, 0) * UP, Color = glow, Material = Enum.Material.Neon, Transparency = 0.75 })
		CollectionService:AddTag(beacon, "RainbowGoober")
		local aura = Instance.new("ParticleEmitter")
		aura.Name = "Aura"
		aura.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		aura.Rate = 25
		aura.Lifetime = NumberRange.new(1, 2)
		aura.Speed = NumberRange.new(2, 5)
		aura.SpreadAngle = Vector2.new(180, 180)
		aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, S * 0.3), NumberSequenceKeypoint.new(1, 0) })
		aura.LightEmission = 1
		local grad = Config.Gradients[rarity.Gradient or ""]
		if grad then
			local keys = {}
			for i, c in grad do
				table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#grad - 1), c))
			end
			aura.Color = ColorSequence.new(keys)
		end
		aura.Parent = root
	end
	if mutation == "Lava" or mutation == "Galaxy" or mutation == "Frozen" then
		local fx = Instance.new("ParticleEmitter")
		fx.Name = mutation .. "FX"
		fx.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		fx.Rate = 15
		fx.Lifetime = NumberRange.new(0.6, 1.4)
		fx.Speed = mutation == "Lava" and NumberRange.new(3, 6) or NumberRange.new(0.5, 2)
		fx.Acceleration = mutation == "Lava" and Vector3.new(0, 6, 0) or Vector3.new(0, -1, 0)
		fx.SpreadAngle = Vector2.new(60, 60)
		fx.Size = NumberSequence.new(S * 0.15)
		fx.Color = ColorSequence.new(mut.Color or WHITE)
		fx.LightEmission = 1
		fx.Parent = root
	end
end

local function infoGui(root, def, rarity, mut, mutation, top, id)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Info"
	gui.Size = UDim2.new(0, 230, 0, 100)
	gui.StudsOffset = Vector3.new(0, top + 2.2, 0)
	gui.MaxDistance = 80
	gui.LightInfluence = 0
	gui.Parent = root

	local function label(name, text, color, order, scale)
		local l = Instance.new("TextLabel")
		l.Name = name
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, scale or 0.25, 0)
		l.Position = UDim2.new(0, 0, 0.25 * order, 0)
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.Text = text
		l.TextColor3 = color
		l.TextStrokeTransparency = 0
		l.Parent = gui
		return l
	end

	local nameText = mutation ~= "Normal" and (mutation .. " " .. def.Name) or def.Name
	local nameLabel = label("NameLabel", nameText, Color3.new(1, 1, 1), 0)
	if mutation ~= "Normal" then
		nameLabel.TextColor3 = mut.Color or Color3.new(1, 1, 1)
		if mutation == "Rainbow" then
			local g = Instance.new("UIGradient")
			local keys = {}
			for i, c in Config.Gradients.Rainbow do
				table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#Config.Gradients.Rainbow - 1), c))
			end
			g.Color = ColorSequence.new(keys)
			g.Parent = nameLabel
			CollectionService:AddTag(g, "AnimatedGradient")
		end
	end
	local rarityLabel = label("RarityLabel", rarity.Name:upper(), rarity.Color, 1)
	local grad = Config.Gradients[rarity.Gradient or ""]
	if grad then
		local g = Instance.new("UIGradient")
		local keys = {}
		for i, c in grad do
			table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#grad - 1), c))
		end
		g.Color = ColorSequence.new(keys)
		g.Parent = rarityLabel
		CollectionService:AddTag(g, "AnimatedGradient")
		rarityLabel.TextStrokeColor3 = rarity.Name == "Secret" and Color3.fromRGB(255, 0, 60) or Color3.new(0, 0, 0)
	end
	label("IncomeLabel", Util.Money(Factory.GetIncome(id, mutation)) .. "/s", Color3.fromRGB(110, 255, 110), 2)
	label("PriceLabel", "", Color3.fromRGB(255, 230, 90), 3)
end

-- Modèle 3D personnalisé (optionnel)
local function customModel(id)
	local folder = ReplicatedStorage:FindFirstChild("GooberModels")
	local template = folder and folder:FindFirstChild(id)
	if not template or not template:IsA("Model") then
		return nil
	end
	local model = template:Clone()
	local cf, size = model:GetBoundingBox()
	model:TranslateBy(-cf.Position)
	local root = Instance.new("Part")
	root.Name = "Body"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CFrame = CFrame.new()
	root.Parent = model
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p ~= root then
			p.Anchored = true
			p.CanCollide = false
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = p
			w.Parent = p
		end
	end
	model.PrimaryPart = root
	return model, root, size
end

function Factory.Create(id: string, mutation: string)
	local def = Goobers.ById[id]
	assert(def, "Unknown brainrot " .. tostring(id))
	mutation = mutation or "Normal"
	local rarity = Config.RarityByName[def.Rarity]
	local mut = Config.MutationByName[mutation] or Config.MutationByName.Normal
	local S = rarity.Size

	local model, root, top, footOffset

	local custom, croot, csize = customModel(id)
	if custom then
		model, root = custom, croot
		model.Name = def.Name
		top = csize.Y / 2
		footOffset = csize.Y / 2
		if mutation ~= "Normal" then
			local hl = Instance.new("Highlight")
			hl.FillColor = mut.Color or Color3.fromRGB(255, 120, 255)
			hl.FillTransparency = 0.55
			hl.OutlineTransparency = 1
			hl.Parent = model
		end
		local b = newBuilder(model, root)
		rarityEffects(b, rarity, mut, mutation, S)
	else
		model = Instance.new("Model")
		model.Name = def.Name
		local shape = def.Body or "ball"
		local w, h, d
		if shape == "block" then
			w, h, d = S, S * 0.9, S * 0.8
		elseif shape == "tube" then
			w, h, d = S * 0.78, S * 1.1, S * 0.78
		elseif shape == "long" then
			w, h, d = S * 0.72, S * 0.62, S * 1.35
		else
			w, h, d = S, S, S
		end
		local color = mut.Color or def.Color
		local color2 = def.Color2 or color:Lerp(Color3.new(0, 0, 0), 0.3)
		if mutation ~= "Normal" and mut.Color then
			color2 = mut.Color:Lerp(Color3.new(0, 0, 0), 0.25)
		end
		local material = mut.Material or def.Material or Enum.Material.SmoothPlastic

		-- racine invisible au centre (sert de pivot, de support aux prompts, etc.)
		root = Instance.new("Part")
		root.Name = "Body"
		root.Size = Vector3.one
		root.Transparency = 1
		root.Anchored = true
		root.CanCollide = false
		root.CanTouch = false
		root.CanQuery = true
		root.CFrame = CFrame.new()
		root.Parent = model
		model.PrimaryPart = root

		local b = newBuilder(model, root)
		local bodyProps = { Name = "Skin", Color = color, Material = material, Main = true, Transparency = material == Enum.Material.Glass and 0.35 or 0 }
		if shape == "ball" then
			bodyProps.Shape = Enum.PartType.Ball
			bodyProps.Size = Vector3.one * S
			bodyProps.CFrame = CFrame.new()
		elseif shape == "tube" then
			bodyProps.Shape = Enum.PartType.Cylinder
			bodyProps.Size = cyl(h, w)
			bodyProps.CFrame = UP
		else
			bodyProps.Size = Vector3.new(w, h, d)
			bodyProps.CFrame = CFrame.new()
		end
		b:add(bodyProps)
		b.Top = h / 2
		footOffset = buildLegs(b, def, S, w, h, d, color, color2)
		buildExtras(b, def, shape, S, w, h, d, color, color2)
		buildHat(b, def, S, w, h, d, color2)
		buildFace(b, def, shape, S, w, h, d)
		rarityEffects(b, rarity, mut, mutation, S)
		top = math.min(b.Top, h / 2 + S * 1.2)

		if mutation == "Rainbow" or mutation == "Galaxy" then
			for _, p in b.Main do
				CollectionService:AddTag(p, mutation == "Rainbow" and "RainbowGoober" or "GalaxyGoober")
			end
		end
	end

	infoGui(root, def, rarity, mut, mutation, top, id)
	CollectionService:AddTag(model, "GooberModel")
	model:SetAttribute("GooberId", id)
	model:SetAttribute("Mutation", mutation)
	model:SetAttribute("Rarity", def.Rarity)
	model:SetAttribute("Size", footOffset * 2) -- distance centre -> sol x2
	return model
end

-- Passe le modèle en mode "porté" (soudé au joueur) ou "posé" (ancré)
function Factory.SetCarried(model, carried: boolean)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = not carried
			d.Massless = carried
			d.CanCollide = false
		end
	end
end

return Factory
