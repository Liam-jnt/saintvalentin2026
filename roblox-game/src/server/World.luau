--!nocheck
-- Construit toute la map en code : sol, tapis roulant, 8 bases, spawn, leaderboard
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local World = {}

local BASE_W = 56 -- largeur (X local)
local BASE_D = 50 -- profondeur (Z local)
local WALL_H = 16
local DOOR_W = 14

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in props do
		if k ~= "Parent" then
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
	sg.Parent = parentPart
	local l = Instance.new("TextLabel")
	l.Name = "Text"
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundColor3 = bg or Color3.fromRGB(30, 30, 40)
	l.BackgroundTransparency = bg and 0 or 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.2
	l.Text = text
	l.Parent = sg
	return l
end

local function setupLighting()
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2.5
	Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local a = Instance.new("Atmosphere")
		a.Density = 0.25
		a.Color = Color3.fromRGB(200, 220, 255)
		a.Decay = Color3.fromRGB(120, 160, 255)
		a.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("Sky") then
		Instance.new("Sky").Parent = Lighting
	end
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.4
	bloom.Threshold = 1.5
	bloom.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.2
	cc.Contrast = 0.05
	cc.Parent = Lighting
end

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
	local accent = Color3.fromHSV(hue, 0.6, 0.95)

	part({
		Name = "Floor",
		Size = Vector3.new(BASE_W, 1, BASE_D),
		CFrame = cf * CFrame.new(0, 0.5, 0),
		Color = Color3.fromRGB(235, 235, 240),
		Material = Enum.Material.Concrete,
		Parent = model,
	})
	-- Murs
	local wallColor = accent:Lerp(Color3.new(1, 1, 1), 0.35)
	local frontSeg = (BASE_W - DOOR_W) / 2
	part({ Name = "Wall", Size = Vector3.new(frontSeg, WALL_H, 1), CFrame = cf * CFrame.new(-(DOOR_W / 2 + frontSeg / 2), WALL_H / 2 + 1, -BASE_D / 2), Color = wallColor, Parent = model })
	part({ Name = "Wall", Size = Vector3.new(frontSeg, WALL_H, 1), CFrame = cf * CFrame.new(DOOR_W / 2 + frontSeg / 2, WALL_H / 2 + 1, -BASE_D / 2), Color = wallColor, Parent = model })
	part({ Name = "Wall", Size = Vector3.new(1, WALL_H, BASE_D), CFrame = cf * CFrame.new(-BASE_W / 2, WALL_H / 2 + 1, 0), Color = wallColor, Parent = model })
	part({ Name = "Wall", Size = Vector3.new(1, WALL_H, BASE_D), CFrame = cf * CFrame.new(BASE_W / 2, WALL_H / 2 + 1, 0), Color = wallColor, Parent = model })
	part({ Name = "Wall", Size = Vector3.new(BASE_W, WALL_H, 1), CFrame = cf * CFrame.new(0, WALL_H / 2 + 1, BASE_D / 2), Color = wallColor, Parent = model })
	-- Toit (empêche de sauter par-dessus les murs)
	part({ Name = "Roof", Size = Vector3.new(BASE_W + 2, 1, BASE_D + 2), CFrame = cf * CFrame.new(0, WALL_H + 1.5, 0), Color = accent, Transparency = 0.6, Material = Enum.Material.Glass, Parent = model })

	-- Barrière laser (porte)
	local barrier = part({
		Name = "Barrier",
		Size = Vector3.new(DOOR_W, WALL_H, 0.6),
		CFrame = cf * CFrame.new(0, WALL_H / 2 + 1, -BASE_D / 2),
		Color = Color3.fromRGB(255, 40, 60),
		Material = Enum.Material.ForceField,
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		Parent = model,
	})

	-- Panneau au-dessus de la porte
	local sign = part({ Name = "Sign", Size = Vector3.new(DOOR_W + 6, 4, 1), CFrame = cf * CFrame.new(0, WALL_H + 3.5, -BASE_D / 2 - 0.2), Color = accent, Parent = model })
	local signLabel = surfaceText(sign, Enum.NormalId.Front, "Free Base", Color3.new(1, 1, 1))

	local statusPart = part({ Name = "Status", Size = Vector3.new(DOOR_W, 2.5, 0.5), CFrame = cf * CFrame.new(0, WALL_H + 0.25, -BASE_D / 2 - 0.8), Color = Color3.fromRGB(30, 30, 40), Parent = model })
	local statusLabel = surfaceText(statusPart, Enum.NormalId.Front, "OPEN", Color3.fromRGB(120, 255, 120))

	-- Bouton de verrouillage
	local lockButton = part({
		Name = "LockButton",
		Size = Vector3.new(4, 1, 4),
		CFrame = cf * CFrame.new(BASE_W / 2 - 6, 1.5, -BASE_D / 2 + 6),
		Color = Color3.fromRGB(255, 60, 60),
		Material = Enum.Material.Neon,
		Parent = model,
	})
	surfaceText(lockButton, Enum.NormalId.Top, "LOCK", Color3.new(1, 1, 1))

	-- Plaque de collecte
	local collectPad = part({
		Name = "CollectPad",
		Size = Vector3.new(8, 0.6, 8),
		CFrame = cf * CFrame.new(-(BASE_W / 2 - 7), 1.3, -BASE_D / 2 + 7),
		Color = Color3.fromRGB(60, 220, 90),
		Material = Enum.Material.Neon,
		Parent = model,
	})
	local collectLabel = surfaceText(collectPad, Enum.NormalId.Top, "COLLECT", Color3.new(1, 1, 1))

	-- Emplacements (5 colonnes x 4 rangées = 20)
	local slots = {}
	local i = 0
	for row = 0, 3 do
		for col = -2, 2 do
			i += 1
			local padCF = cf * CFrame.new(col * 10, 1.2, -4 + row * 8.5)
			local pad = part({
				Name = "Slot" .. i,
				Size = Vector3.new(7, 0.4, 7),
				CFrame = padCF,
				Color = accent,
				Material = Enum.Material.SmoothPlastic,
				Transparency = 1,
				CanCollide = false,
				Parent = model,
			})
			local bb = Instance.new("BillboardGui")
			bb.Name = "Stored"
			bb.Size = UDim2.new(0, 120, 0, 30)
			bb.StudsOffset = Vector3.new(0, 1.5, 0)
			bb.MaxDistance = 45
			bb.Enabled = false
			bb.Parent = pad
			local l = Instance.new("TextLabel")
			l.Name = "Text"
			l.Size = UDim2.fromScale(1, 1)
			l.BackgroundTransparency = 1
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.TextColor3 = Color3.fromRGB(120, 255, 120)
			l.TextStrokeTransparency = 0
			l.Text = "$0"
			l.Parent = bb
			slots[i] = { Index = i, Pad = pad, CFrame = padCF * CFrame.new(0, 0.2, 0), Label = l, Billboard = bb, Model = nil, Data = nil, Stored = 0 }
		end
	end

	return {
		Index = index,
		Model = model,
		CFrame = cf,
		Barrier = barrier,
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

	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace

	part({ Name = "Ground", Size = Vector3.new(520, 2, 360), CFrame = CFrame.new(0, -1, 0), Color = Color3.fromRGB(90, 190, 90), Material = Enum.Material.Grass, Parent = map })

	-- Tapis roulant
	local length = Config.ConveyorEndX - Config.ConveyorStartX + 20
	part({ Name = "Conveyor", Size = Vector3.new(length, 1, 12), CFrame = CFrame.new(0, 0.5, 0), Color = Color3.fromRGB(40, 40, 50), Material = Enum.Material.DiamondPlate, Parent = map })
	for _, z in { -6.5, 6.5 } do
		part({ Name = "Rail", Size = Vector3.new(length, 1.5, 1), CFrame = CFrame.new(0, 1.25, z), Color = Color3.fromRGB(255, 200, 0), Material = Enum.Material.Neon, Parent = map })
	end
	-- Portails d'entrée / sortie
	for _, x in { Config.ConveyorStartX - 5, Config.ConveyorEndX + 5 } do
		part({ Name = "Portal", Size = Vector3.new(2, 14, 16), CFrame = CFrame.new(x, 7, 0), Color = Color3.fromRGB(150, 80, 255), Material = Enum.Material.Neon, Transparency = 0.3, CanCollide = false, Parent = map })
	end

	-- Spawn central
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(0, 0.5, 20)
	spawn.Color = Color3.fromRGB(255, 255, 255)
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Parent = map

	-- Bases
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

	-- Tableau du classement
	local board = part({ Name = "Leaderboard", Size = Vector3.new(20, 26, 1), CFrame = CFrame.new(0, 14, 31), Color = Color3.fromRGB(25, 25, 35), Parent = map })
	local sg = Instance.new("SurfaceGui")
	sg.Name = "BoardGui"
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 25
	sg.Parent = board
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0.1, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 215, 0)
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
