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
local Rig = require(script.Parent.BrainrotRig)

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
	-- la forme d'abord, puis la taille, puis le reste (sinon Roblox peut changer la taille)
	if props.Shape then
		p.Shape = props.Shape
	end
	if props.Size then
		p.Size = props.Size
	end
	for k, v in props do
		if k ~= "Class" and k ~= "Main" and k ~= "Shape" and k ~= "Size" then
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
		local H = S * 1.9 -- hauteur totale du perso (un joueur Roblox fait ~5)
		local mutated = mutation ~= "Normal" and mut.Color ~= nil
		local function tint(c, k)
			return mutated and c:Lerp(mut.Color, k) or c
		end
		local col = {
			Def = def,
			C1 = mutated and mut.Color or def.Color,
			C2 = def.Color2 or def.Color:Lerp(Color3.new(0, 0, 0), 0.3),
			Mat = (mutation ~= "Normal" and mut.Material) or def.Material,
			Shirt = tint(def.Shirt or Color3.fromRGB(60, 120, 255), 0.6),
			Pants = tint(def.Pants or Color3.fromRGB(40, 45, 70), 0.5),
			Shoes = tint(def.Shoes or Color3.fromRGB(255, 60, 60), 0.4),
			Gloves = def.Gloves or Color3.fromRGB(250, 250, 250),
			Accent = def.Accent or def.Color2 or Color3.fromRGB(255, 220, 60),
			ShirtMat = mutation ~= "Normal" and mut.Material or def.ShirtMaterial,
		}
		if mutated then
			col.C2 = col.C2:Lerp(mut.Color, 0.5)
		end

		-- racine invisible au centre (pivot, support des prompts...) ; pieds à y = 0
		root = Instance.new("Part")
		root.Name = "Body"
		root.Size = Vector3.one
		root.Transparency = 1
		root.Anchored = true
		root.CanCollide = false
		root.CanTouch = false
		root.CanQuery = true
		root.CFrame = CFrame.new(0, H / 2, 0)
		root.Parent = model
		model.PrimaryPart = root

		local b = newBuilder(model, root)
		footOffset, top = Rig.Build(b, def, H, col, rarity.Order)
		-- hitbox pour que le prompt "Steal" soit facile à viser
		root.Size = Vector3.new(H * 0.5, H, H * 0.5)
		rarityEffects(b, rarity, mut, mutation, S)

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
