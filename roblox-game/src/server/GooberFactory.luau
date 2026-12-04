--!nocheck
-- Fabrique les modèles 3D des Goobers en code (pas besoin d'assets)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)

local Factory = {}

local function ball(name, size, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(size, size, size)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function weld(a, b)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = a
end

local function label(parent, name, text, color, order)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 0.25, 0)
	l.Position = UDim2.new(0, 0, 0.25 * order, 0)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = text
	l.TextColor3 = color
	l.TextStrokeTransparency = 0
	l.Parent = parent
	return l
end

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

function Factory.Create(id: string, mutation: string)
	local def = Goobers.ById[id]
	assert(def, "Unknown goober " .. tostring(id))
	mutation = mutation or "Normal"
	local rarity = Config.RarityByName[def.Rarity]
	local mut = Config.MutationByName[mutation] or Config.MutationByName.Normal
	local size = rarity.Size

	local model = Instance.new("Model")
	model.Name = def.Name

	local body = ball("Body", size, mut.Color or def.Color, mut.Material)
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	-- Yeux
	for _, side in { -1, 1 } do
		local eye = ball("Eye", size * 0.32, Color3.new(1, 1, 1))
		eye.CFrame = CFrame.new(side * size * 0.19, size * 0.14, -size * 0.38)
		eye.Parent = model
		weld(body, eye)
		local pupil = ball("Pupil", size * 0.15, Color3.new(0.05, 0.05, 0.05))
		pupil.CFrame = eye.CFrame * CFrame.new(0, 0, -size * 0.11)
		pupil.Parent = model
		weld(body, pupil)
	end

	-- Bouche
	local mouth = Instance.new("Part")
	mouth.Name = "Mouth"
	mouth.Size = Vector3.new(size * 0.3, size * 0.06, size * 0.06)
	mouth.Color = Color3.fromRGB(60, 20, 20)
	mouth.Anchored = true
	mouth.CanCollide = false
	mouth.CanTouch = false
	mouth.CFrame = CFrame.new(0, -size * 0.12, -size * 0.47)
	mouth.Parent = model
	weld(body, mouth)

	-- Pieds
	for _, side in { -1, 1 } do
		local foot = ball("Foot", size * 0.3, (mut.Color or def.Color):Lerp(Color3.new(0, 0, 0), 0.25), mut.Material)
		foot.CFrame = CFrame.new(side * size * 0.22, -size * 0.45, -size * 0.05)
		foot.Parent = model
		weld(body, foot)
	end

	-- Oreilles
	if def.Ears then
		for _, side in { -1, 1 } do
			local ear = Instance.new("WedgePart")
			ear.Name = "Ear"
			ear.Size = Vector3.new(size * 0.12, size * 0.35, size * 0.25)
			ear.Color = mut.Color or def.Color
			ear.Material = mut.Material or Enum.Material.SmoothPlastic
			ear.Anchored = true
			ear.CanCollide = false
			ear.CanTouch = false
			ear.CFrame = CFrame.new(side * size * 0.28, size * 0.5, 0) * CFrame.Angles(0, 0, side * -0.3)
			ear.Parent = model
			weld(body, ear)
		end
	end

	-- Chapeau
	if def.Hat then
		local hat = Instance.new("Part")
		hat.Name = "Hat"
		hat.Shape = Enum.PartType.Cylinder
		hat.Size = Vector3.new(size * 0.35, size * 0.45, size * 0.45)
		hat.Color = def.Hat
		hat.Anchored = true
		hat.CanCollide = false
		hat.CanTouch = false
		hat.CFrame = CFrame.new(0, size * 0.55, 0) * CFrame.Angles(0, 0, math.pi / 2)
		hat.Parent = model
		weld(body, hat)
		local brim = hat:Clone()
		brim.Name = "Brim"
		brim.Size = Vector3.new(size * 0.06, size * 0.7, size * 0.7)
		brim.CFrame = CFrame.new(0, size * 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
		brim.Parent = model
		weld(body, brim)
	end

	-- Effets visuels selon rareté / mutation
	if rarity.Order >= 5 or mutation ~= "Normal" then
		local light = Instance.new("PointLight")
		light.Color = mut.Color or rarity.Color
		light.Range = size * 3
		light.Brightness = 2
		light.Parent = body
	end
	if rarity.Order >= 4 or mutation ~= "Normal" then
		local sparkles = Instance.new("ParticleEmitter")
		sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		sparkles.Rate = 4 + rarity.Order * 2
		sparkles.Lifetime = NumberRange.new(0.8, 1.4)
		sparkles.Speed = NumberRange.new(1, 3)
		sparkles.SpreadAngle = Vector2.new(180, 180)
		sparkles.Size = NumberSequence.new(0.4)
		sparkles.Color = ColorSequence.new(mut.Color or rarity.Color)
		sparkles.LightEmission = 1
		sparkles.Parent = body
	end
	if mutation == "Rainbow" then
		CollectionService:AddTag(body, "RainbowGoober")
	end

	-- Infos au-dessus de la tête
	local gui = Instance.new("BillboardGui")
	gui.Name = "Info"
	gui.Size = UDim2.new(0, 200, 0, 90)
	gui.StudsOffset = Vector3.new(0, size * 0.6 + 2, 0)
	gui.MaxDistance = 70
	gui.AlwaysOnTop = false
	gui.Parent = body

	local nameText = def.Name
	if mutation ~= "Normal" then
		nameText = mutation .. " " .. def.Name
	end
	label(gui, "NameLabel", nameText, mut.Color or Color3.new(1, 1, 1), 0)
	local rarityLabel = label(gui, "RarityLabel", def.Rarity, rarity.Color, 1)
	if def.Rarity == "Secret" then
		rarityLabel.TextColor3 = Color3.new(1, 1, 1)
		rarityLabel.TextStrokeColor3 = Color3.fromRGB(255, 0, 80)
	end
	label(gui, "IncomeLabel", Util.Money(Factory.GetIncome(id, mutation)) .. "/s", Color3.fromRGB(110, 255, 110), 2)
	label(gui, "PriceLabel", "", Color3.fromRGB(255, 230, 90), 3)

	model:SetAttribute("GooberId", id)
	model:SetAttribute("Mutation", mutation)
	model:SetAttribute("Size", size)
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
