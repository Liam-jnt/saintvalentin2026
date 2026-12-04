--!nocheck
-- ============================================================
--  ÉVÉNEMENT DE NOËL : déco, neige, cadeaux qui tombent du ciel,
--  calendrier de l'Avent, Festive Pass (renne doré + traînée de neige)
-- ============================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)
local Factory = require(script.Parent.GooberFactory)

local ChristmasService = {}
local S
local gifts = {}

local RED = Color3.fromRGB(220, 30, 45)
local GREEN = Color3.fromRGB(30, 160, 70)
local GOLD = Color3.fromRGB(255, 205, 50)
local WHITE = Color3.fromRGB(250, 250, 255)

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

local function goName(id, mut)
	return (mut ~= "Normal" and (mut .. " ") or "") .. Goobers.ById[id].Name
end

function ChristmasService.Init(services)
	S = services
end

-- ------------------------------------------------------------
-- Décoration
-- ------------------------------------------------------------
local function buildTree(parent, pos, height)
	local model = Instance.new("Model")
	model.Name = "ChristmasTree"
	model.Parent = parent
	part({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(height * 0.15, 3, 3), CFrame = CFrame.new(pos + Vector3.new(0, height * 0.075, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(100, 60, 30), Material = Enum.Material.Wood, Parent = model })
	local layers = 6
	for i = 1, layers do
		local t = (i - 1) / (layers - 1)
		local radius = height * (0.42 - 0.32 * t)
		local y = height * (0.15 + 0.13 * (i - 1))
		local disc = part({
			Name = "Layer",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(height * 0.14, radius * 2, radius * 2),
			CFrame = CFrame.new(pos + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			Color = GREEN:Lerp(Color3.fromRGB(10, 90, 40), t * 0.5),
			Material = Enum.Material.Grass,
			Parent = model,
		})
		-- boules
		local count = math.max(5, math.floor(radius * 1.2))
		for k = 1, count do
			local a = (k / count) * math.pi * 2 + i
			local ornament = part({
				Name = "Ornament",
				Shape = Enum.PartType.Ball,
				Size = Vector3.new(1.4, 1.4, 1.4),
				CFrame = CFrame.new(pos + Vector3.new(math.cos(a) * radius, y - height * 0.06, math.sin(a) * radius)),
				Color = ({ RED, GOLD, WHITE, Color3.fromRGB(60, 120, 255) })[(k % 4) + 1],
				Material = Enum.Material.Neon,
				CanCollide = false,
				Parent = model,
			})
			CollectionService:AddTag(ornament, "XmasLight")
		end
		disc.CanCollide = true
	end
	local star = part({ Name = "Star", Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(pos + Vector3.new(0, height * 0.88, 0)), Color = GOLD, Material = Enum.Material.Neon, CanCollide = false, Parent = model })
	local light = Instance.new("PointLight")
	light.Color = GOLD
	light.Range = 40
	light.Brightness = 3
	light.Parent = star
	local sparkles = Instance.new("Sparkles")
	sparkles.SparkleColor = GOLD
	sparkles.Parent = star
	return model
end

local function decorate()
	local map = workspace:FindFirstChild("Map")
	local deco = Instance.new("Folder")
	deco.Name = "ChristmasDeco"
	deco.Parent = workspace

	-- sol enneigé (terrain)
	-- (la neige au sol est posée par World quand c'est l'hiver)
	-- arbres et buissons enneigés, rails façon sucre d'orge
	if map then
		for _, d in map:GetDescendants() do
			if d:IsA("BasePart") then
				if d.Name == "Rail" then
					d.Color = RED
				elseif d.Name == "Portal" then
					d.Color = GREEN
				elseif d.Name == "Leaves" or d.Name == "Bush" then
					d.Color = d.Color:Lerp(WHITE, 0.55)
					d.Material = Enum.Material.Snow
				end
			end
		end
	end
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 160, 190)

	-- grand sapin entre le tapis et les bases du sud
	buildTree(deco, Vector3.new(0, 0, -22), 34)
	-- petits sapins dans les coins
	for _, p in { Vector3.new(-200, 0, 130), Vector3.new(200, 0, 130), Vector3.new(-200, 0, -130), Vector3.new(200, 0, -130), Vector3.new(-170, 0, 0), Vector3.new(170, 0, 0) } do
		buildTree(deco, p, 22)
	end

	-- guirlandes sur les bases
	for _, base in S.Base.GetBases() do
		local cf = base.CFrame
		local k = 0
		for x = -27, 27, 3 do
			k += 1
			local bulb = part({
				Name = "Bulb",
				Shape = Enum.PartType.Ball,
				Size = Vector3.new(1, 1, 1),
				CFrame = cf * CFrame.new(x, 16.5, -25.8),
				Color = ({ RED, GREEN, GOLD })[(k % 3) + 1],
				Material = Enum.Material.Neon,
				CanCollide = false,
				Parent = deco,
			})
			CollectionService:AddTag(bulb, "XmasLight")
		end
		-- bonnet de Noël sur le panneau
		-- neige sur le rebord du toit (la verrière reste transparente)
		for _, r in {
			{ Vector3.new(62, 0.5, 7), Vector3.new(0, 22.45, -25) },
			{ Vector3.new(62, 0.5, 7), Vector3.new(0, 22.45, 25) },
			{ Vector3.new(7, 0.5, 42), Vector3.new(-27.5, 22.45, 0) },
			{ Vector3.new(7, 0.5, 42), Vector3.new(27.5, 22.45, 0) },
		} do
			part({ Name = "Snow", Size = r[1], CFrame = cf * CFrame.new(r[2]), Color = WHITE, Material = Enum.Material.Snow, CanCollide = false, Parent = deco })
		end
	end

	-- bonhommes de neige près du spawn
	for _, x in { -14, 14 } do
		local base = Vector3.new(x, 0, 22)
		part({ Name = "SnowBall", Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(base + Vector3.new(0, 2.5, 0)), Color = WHITE, Material = Enum.Material.Snow, Parent = deco })
		part({ Name = "SnowBall", Shape = Enum.PartType.Ball, Size = Vector3.new(3.6, 3.6, 3.6), CFrame = CFrame.new(base + Vector3.new(0, 6.2, 0)), Color = WHITE, Material = Enum.Material.Snow, Parent = deco })
		part({ Name = "SnowBall", Shape = Enum.PartType.Ball, Size = Vector3.new(2.6, 2.6, 2.6), CFrame = CFrame.new(base + Vector3.new(0, 9, 0)), Color = WHITE, Material = Enum.Material.Snow, Parent = deco })
		part({ Name = "Nose", Size = Vector3.new(0.4, 0.4, 1.4), CFrame = CFrame.new(base + Vector3.new(0, 9, -1.6)), Color = Color3.fromRGB(255, 130, 0), Parent = deco })
		part({ Name = "Hat", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.8, 2, 2), CFrame = CFrame.new(base + Vector3.new(0, 11, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(20, 20, 20), Parent = deco })
	end

	-- panneau festif
	local sign = part({ Name = "XmasSign", Size = Vector3.new(30, 6, 1), CFrame = CFrame.new(0, 34, 31), Color = RED, Material = Enum.Material.SmoothPlastic, Parent = deco })
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 25
	sg.Parent = sign
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = WHITE
	l.TextStrokeTransparency = 0
	l.Text = "MERRY GOOBMAS!"
	l.Parent = sg
end

-- ------------------------------------------------------------
-- Cadeaux qui tombent du ciel
-- ------------------------------------------------------------
local function randomGiftPosition()
	local zone = math.random(1, 3)
	if zone == 1 then
		return Vector3.new(math.random(-150, 150), 0, math.random(12, 30) * (math.random() < 0.5 and 1 or -1))
	elseif zone == 2 then
		return Vector3.new(math.random(-150, 150), 0, math.random(92, 150) * (math.random() < 0.5 and 1 or -1))
	end
	return Vector3.new(math.random(150, 230) * (math.random() < 0.5 and 1 or -1), 0, math.random(-150, 150))
end

local function giveGift(player, gift)
	local data = S.Data.Get(player)
	if not data then
		return
	end
	local mult = S.Monetization.OwnsPass(player, "FestivePass") and 2 or 1
	if math.random() < Config.Christmas.GiftGooberChance * mult and S.Base.FreeSlot(player) then
		local id, mut = S.Event.RollFestive()
		S.Base.AddGoober(player, { Id = id, Mut = mut })
		S.NotifyAll(player.DisplayName .. " found " .. goName(id, mut) .. " in a gift!", RED)
	else
		local amount = math.floor(math.max(1000, S.Base.IncomePerSec(player) * Config.Christmas.GiftCashSeconds) * mult)
		S.Progress.AddCash(player, amount)
		S.Notify(player, "Gift opened: +" .. Util.Money(amount) .. (mult > 1 and " (Festive Pass x2)" or ""), GOLD)
	end
end

local function spawnGift()
	local pos = randomGiftPosition()
	local color = ({ RED, GREEN, Color3.fromRGB(60, 120, 255), GOLD })[math.random(1, 4)]
	local box = part({
		Name = "Gift",
		Size = Vector3.new(3, 3, 3),
		CFrame = CFrame.new(pos + Vector3.new(0, 90, 0)),
		Color = color,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Parent = workspace,
	})
	for _, size in { Vector3.new(3.1, 3.1, 0.6), Vector3.new(0.6, 3.1, 3.1) } do
		local ribbon = part({ Name = "Ribbon", Size = size, CFrame = box.CFrame, Color = WHITE, CanCollide = false, CanTouch = false, Parent = box })
		local w = Instance.new("WeldConstraint")
		w.Part0 = box
		w.Part1 = ribbon
		w.Parent = ribbon
	end
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 14
	light.Brightness = 3
	light.Parent = box
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 120, 0, 30)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 250
	bb.Parent = box
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = GOLD
	t.TextStrokeTransparency = 0
	t.Text = "GIFT!"
	t.Parent = bb

	-- chute (les ribbons sont soudées mais ancrées via la box : on les déplace avec la box)
	local target = CFrame.new(pos + Vector3.new(0, 1.5, 0))
	local tween = TweenService:Create(box, TweenInfo.new(6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = target })
	tween:Play()
	for _, r in box:GetChildren() do
		if r:IsA("BasePart") then
			r.Anchored = false
			r.Massless = true
		end
	end

	local taken = false
	box.Touched:Connect(function(hit)
		if taken then
			return
		end
		local plr = Players:GetPlayerFromCharacter(hit.Parent)
		if plr then
			taken = true
			box:Destroy()
			giveGift(plr, box)
		end
	end)
	table.insert(gifts, box)
	task.delay(150, function()
		if box.Parent then
			box:Destroy()
		end
	end)
end

-- ------------------------------------------------------------
-- Calendrier de l'Avent (1 case par jour, du 1er au 25 décembre)
-- ------------------------------------------------------------
local function adventToday()
	local d = os.date("!*t")
	if d.month == 12 and d.day <= 25 then
		return d.day, d.year
	end
	return 0, d.year
end

local function adventData(data, year)
	if type(data.Advent) ~= "table" or data.Advent.Year ~= year then
		data.Advent = { Year = year, Days = {} }
	end
	return data.Advent
end

local function updateAdventAttributes(player)
	local data = S.Data.Get(player)
	if not data then
		return
	end
	local day, year = adventToday()
	local advent = adventData(data, year)
	local claimed = {}
	for k in advent.Days do
		table.insert(claimed, string.sub(k, 2))
	end
	player:SetAttribute("AdventDay", day)
	player:SetAttribute("AdventClaimedToday", day > 0 and advent.Days["d" .. day] == true)
	player:SetAttribute("AdventClaimed", table.concat(claimed, ","))
end

local function claimAdvent(player)
	local data = S.Data.Get(player)
	if not data then
		return false, "Data not loaded"
	end
	local day, year = adventToday()
	if day == 0 then
		return false, "The Advent Calendar is open from Dec 1 to Dec 25!"
	end
	local advent = adventData(data, year)
	if advent.Days["d" .. day] then
		return false, "Already opened today! Come back tomorrow"
	end
	local msg
	if day == 25 or Config.Christmas.AdventGooberDays[day] then
		if not S.Base.FreeSlot(player) then
			return false, "Free a slot in your base to open today's box!"
		end
		local id, mut
		if day == 25 then
			id, mut = Config.Christmas.AdventFinalGoober, "Normal"
		else
			id, mut = S.Event.RollFestive()
		end
		S.Base.AddGoober(player, { Id = id, Mut = mut })
		msg = "Day " .. day .. ": you got " .. goName(id, mut) .. "!"
		S.NotifyAll(player.DisplayName .. " opened Advent day " .. day .. " and got " .. goName(id, mut) .. "!", RED)
	else
		local amount = math.floor(math.max(2000 * day, S.Base.IncomePerSec(player) * 60 * (2 + day * 0.2)))
		S.Progress.AddCash(player, amount)
		msg = "Day " .. day .. ": +" .. Util.Money(amount)
	end
	advent.Days["d" .. day] = true
	updateAdventAttributes(player)
	return true, msg
end

-- ------------------------------------------------------------
-- Festive Pass
-- ------------------------------------------------------------
function ChristmasService.ApplyTrail(player)
	if not S.Monetization.OwnsPass(player, "FestivePass") then
		return
	end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or hrp:FindFirstChild("SnowTrail") then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Name = "TrailA"
	a0.Position = Vector3.new(0, 1, 0)
	a0.Parent = hrp
	local a1 = Instance.new("Attachment")
	a1.Name = "TrailB"
	a1.Position = Vector3.new(0, -1.5, 0)
	a1.Parent = hrp
	local trail = Instance.new("Trail")
	trail.Name = "SnowTrail"
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Lifetime = 0.8
	trail.LightEmission = 0.6
	trail.Color = ColorSequence.new(WHITE, Color3.fromRGB(150, 210, 255))
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.Parent = hrp
	local snow = Instance.new("ParticleEmitter")
	snow.Name = "SnowSparkle"
	snow.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	snow.Rate = 10
	snow.Lifetime = NumberRange.new(0.6, 1.2)
	snow.Speed = NumberRange.new(0.5, 2)
	snow.Size = NumberSequence.new(0.35)
	snow.Color = ColorSequence.new(WHITE)
	snow.LightEmission = 1
	snow.Parent = a1
end

function ChristmasService.GrantPassReward(player)
	local data = S.Data.Get(player)
	if not data or data.ReindeerClaimed or not S.Monetization.OwnsPass(player, "FestivePass") then
		return
	end
	if not S.Base.FreeSlot(player) then
		S.Notify(player, "Free a slot to receive your Golden Reindeer!", GOLD)
		return
	end
	data.ReindeerClaimed = true
	S.Base.AddGoober(player, { Id = Config.Christmas.PassGoober, Mut = "Normal" })
	S.Notify(player, "Your exclusive Golden Reindeer has arrived!", GOLD)
end

-- Appelé par MonetizationService pour les produits de Noël
ChristmasService.Products = {}

local function giveFestive(player, announce)
	local id, mut = S.Event.RollFestive()
	if S.Base.FreeSlot(player) then
		S.Base.AddGoober(player, { Id = id, Mut = mut })
		if announce then
			S.NotifyAll(player.DisplayName .. " unwrapped " .. goName(id, mut) .. "!", RED)
		end
	else
		local value = Factory.GetPrice(id, mut)
		S.Progress.AddCash(player, value)
		S.Notify(player, "Base full: got " .. goName(id, mut) .. "'s value (" .. Util.Money(value) .. ")", GOLD)
	end
end

ChristmasService.Products.ChristmasPresent = function(player)
	giveFestive(player, true)
	return true
end

ChristmasService.Products.Snowstorm = function(player)
	S.Event.StartSnowstorm(Config.DevProducts.Snowstorm.Duration, player.DisplayName)
	return true
end

ChristmasService.Products.ChristmasBundle = function(player)
	local product = Config.DevProducts.ChristmasBundle
	local amount = math.floor(math.max(product.Min, math.max(S.Base.IncomePerSec(player), 1) * 60 * product.Minutes))
	S.Progress.AddCash(player, amount)
	for _ = 1, 3 do
		giveFestive(player, true)
	end
	S.Notify(player, "Christmas Bundle: +" .. Util.Money(amount) .. " and 3 Festive brainrots!", GOLD)
	return true
end

ChristmasService.Products.FrozenTouch = function(player)
	local base = S.Base.GetBase(player)
	if not base then
		return false
	end
	local best, bestIncome = nil, -1
	for i, slot in base.Slots do
		if slot.Data and slot.Data.Mut == "Normal" then
			local inc = Factory.GetIncome(slot.Data.Id, slot.Data.Mut)
			if inc > bestIncome then
				best, bestIncome = i, inc
			end
		end
	end
	if not best then
		-- rien à geler : on rembourse en argent (1h de revenu)
		local amount = math.floor(math.max(50000, S.Base.IncomePerSec(player) * 3600))
		S.Progress.AddCash(player, amount)
		S.Notify(player, "No Normal brainrot to freeze - got +" .. Util.Money(amount) .. " instead", GOLD)
		return true
	end
	local data, model = S.Base.TakeFromSlot(base, best)
	if model then
		model:Destroy()
	end
	S.Base.PlaceInSlot(base, best, { Id = data.Id, Mut = "Frozen" })
	S.NotifyAll(player.DisplayName .. " froze their " .. Goobers.ById[data.Id].Name .. "! (x3)", Color3.fromRGB(190, 235, 255))
	return true
end

function ChristmasService.OnJoin(player)
	updateAdventAttributes(player)
	ChristmasService.GrantPassReward(player)
end

function ChristmasService.Start()
	S.Remotes.ClaimAdvent.OnServerInvoke = claimAdvent
	if not Config.IsChristmas() then
		return
	end
	decorate()

	task.spawn(function()
		while true do
			task.wait(Config.Christmas.GiftInterval)
			for i = #gifts, 1, -1 do
				if not gifts[i].Parent then
					table.remove(gifts, i)
				end
			end
			if #gifts < Config.Christmas.MaxGifts and #Players:GetPlayers() > 0 then
				spawnGift()
			end
		end
	end)

	-- mise à jour du calendrier (changement de jour)
	task.spawn(function()
		while true do
			task.wait(60)
			for _, p in Players:GetPlayers() do
				updateAdventAttributes(p)
			end
		end
	end)
end

return ChristmasService
