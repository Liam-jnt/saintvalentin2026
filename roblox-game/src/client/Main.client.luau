--!nocheck
-- ============================================================
--  GOOBER GRAB - Client : HUD, boutique, notifications, effets
-- ============================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local SocialService = game:GetService("SocialService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Util = require(Shared.Util)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local state = { Cash = 0, PerSec = 0, Mult = 1, Rebirths = 0, RebirthCost = 0, Slots = 8, Friends = 0, DailyAvailable = false, DailyStreak = 1, DailyWait = 0 }

-- ------------------------------------------------------------
-- Helpers UI
-- ------------------------------------------------------------
local function new(class, props, children)
	local inst = Instance.new(class)
	for k, v in props or {} do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	for _, c in children or {} do
		c.Parent = inst
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 12) })
end

local function stroke(color, thickness)
	return new("UIStroke", { Color = color or Color3.new(0, 0, 0), Thickness = thickness or 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function text(props)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.Font = props.Font or Enum.Font.FredokaOne
	props.TextScaled = true
	props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
	props.TextStrokeTransparency = props.TextStrokeTransparency or 0
	return new("TextLabel", props)
end

local function button(props, onClick)
	props.Font = Enum.Font.FredokaOne
	props.TextScaled = true
	props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
	props.TextStrokeTransparency = 0
	props.AutoButtonColor = true
	local b = new("TextButton", props, { corner(12), stroke(Color3.new(0, 0, 0), 3), new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }) })
	b.MouseButton1Click:Connect(function()
		local s = b.Size
		TweenService:Create(b, TweenInfo.new(0.06), { Size = UDim2.new(s.X.Scale * 0.92, s.X.Offset * 0.92, s.Y.Scale * 0.92, s.Y.Offset * 0.92) }):Play()
		task.delay(0.07, function()
			TweenService:Create(b, TweenInfo.new(0.1, Enum.EasingStyle.Back), { Size = s }):Play()
		end)
		onClick()
	end)
	return b
end

local gui = new("ScreenGui", { Name = "GooberHUD", ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })

-- ------------------------------------------------------------
-- Barre du haut : argent
-- ------------------------------------------------------------
local top = new("Frame", { Size = UDim2.new(0, 340, 0, 90), Position = UDim2.new(0.5, 0, 0, 8), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(30, 30, 45), BackgroundTransparency = 0.15, Parent = gui }, { corner(16), stroke(Color3.fromRGB(255, 215, 0), 3) })
local cashLabel = text({ Size = UDim2.new(1, -16, 0.55, 0), Position = UDim2.new(0, 8, 0, 4), Text = "$0", TextColor3 = Color3.fromRGB(120, 255, 120), Parent = top })
local perSecLabel = text({ Size = UDim2.new(0.6, -8, 0.35, 0), Position = UDim2.new(0, 8, 0.6, 0), Text = "+$0/s", TextColor3 = Color3.fromRGB(255, 255, 255), TextXAlignment = Enum.TextXAlignment.Left, Parent = top })
local multLabel = text({ Size = UDim2.new(0.4, -8, 0.35, 0), Position = UDim2.new(0.6, 0, 0.6, 0), Text = "x1", TextColor3 = Color3.fromRGB(255, 200, 80), TextXAlignment = Enum.TextXAlignment.Right, Parent = top })

local eventBanner = text({ Size = UDim2.new(0, 420, 0, 34), Position = UDim2.new(0.5, 0, 0, 104), AnchorPoint = Vector2.new(0.5, 0), Text = "", TextColor3 = Color3.fromRGB(255, 215, 0), Visible = false, Parent = gui })

local abuseLabel = text({ Size = UDim2.new(0, 360, 0, 24), Position = UDim2.new(0.5, 0, 0, 140), AnchorPoint = Vector2.new(0.5, 0), Text = "", TextColor3 = Color3.fromRGB(255, 120, 120), Parent = gui })

local carryLabel = text({ Size = UDim2.new(0, 500, 0, 44), Position = UDim2.new(0.5, 0, 0.72, 0), AnchorPoint = Vector2.new(0.5, 0.5), Text = "RUN TO YOUR BASE!", TextColor3 = Color3.fromRGB(255, 80, 80), Visible = false, Parent = gui })

-- ------------------------------------------------------------
-- Notifications
-- ------------------------------------------------------------
local toastHolder = new("Frame", { Size = UDim2.new(0, 520, 0, 260), Position = UDim2.new(0.5, 0, 1, -110), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Parent = gui }, {
	new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local toastCount = 0
local function toast(msg, color)
	toastCount += 1
	local l = text({ Size = UDim2.new(1, 0, 0, 30), Text = msg, TextColor3 = color or Color3.new(1, 1, 1), LayoutOrder = toastCount, TextTransparency = 1, TextStrokeTransparency = 1, Parent = toastHolder })
	TweenService:Create(l, TweenInfo.new(0.2), { TextTransparency = 0, TextStrokeTransparency = 0 }):Play()
	task.delay(4, function()
		local tw = TweenService:Create(l, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 })
		tw:Play()
		tw.Completed:Wait()
		l:Destroy()
	end)
	local items = {}
	for _, c in toastHolder:GetChildren() do
		if c:IsA("TextLabel") then
			table.insert(items, c)
		end
	end
	if #items > 7 then
		table.sort(items, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		items[1]:Destroy()
	end
end
Remotes.Notify.OnClientEvent:Connect(toast)

-- ------------------------------------------------------------
-- Panneaux
-- ------------------------------------------------------------
local panels = {}
local function panel(name, title, color)
	local f = new("Frame", { Name = name, Size = UDim2.new(0, 460, 0, 380), Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(35, 35, 55), Visible = false, Parent = gui }, {
		corner(18),
		stroke(color, 4),
		new("UISizeConstraint", { MaxSize = Vector2.new(460, 380) }),
	})
	text({ Size = UDim2.new(1, -70, 0, 46), Position = UDim2.new(0, 16, 0, 8), Text = title, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Parent = f })
	button({ Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(1, -54, 0, 8), Text = "X", BackgroundColor3 = Color3.fromRGB(230, 60, 60), Parent = f }, function()
		f.Visible = false
	end)
	panels[name] = f
	return f
end

local function toggle(name)
	for n, p in panels do
		p.Visible = (n == name) and not p.Visible
	end
end

-- ============================================================
--  BOUTIQUE (grande, avec onglets) : Upgrades ($ du jeu), Crates,
--  Boosts, Passes, Noël
-- ============================================================
local shop = panel("Shop", "SHOP", Color3.fromRGB(255, 215, 0))
shop.Size = UDim2.new(0.86, 0, 0.8, 0)
shop:FindFirstChildOfClass("UISizeConstraint").MaxSize = Vector2.new(820, 560)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(60, 45, 110), Color3.fromRGB(25, 25, 45)), Parent = shop })

local tabBar = new("Frame", { Size = UDim2.new(1, -24, 0, 44), Position = UDim2.new(0, 12, 0, 58), BackgroundTransparency = 1, Parent = shop }, {
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local pages = {}
local tabButtons = {}
local function showTab(name)
	for n, pg in pages do
		pg.Visible = n == name
		tabButtons[n].BackgroundTransparency = n == name and 0 or 0.45
	end
end
local function tab(order, name, label, color)
	local pg = new("ScrollingFrame", {
		Size = UDim2.new(1, -24, 1, -118), Position = UDim2.new(0, 12, 0, 108), BackgroundTransparency = 1,
		ScrollBarThickness = 8, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = shop,
	}, {
		new("UIGridLayout", { CellSize = UDim2.new(0.5, -8, 0, 150), CellPadding = UDim2.new(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 12) }),
	})
	pages[name] = pg
	tabButtons[name] = button({ Size = UDim2.new(0.19, -5, 1, 0), Text = label, BackgroundColor3 = color, LayoutOrder = order, Parent = tabBar }, function()
		showTab(name)
	end)
	return pg
end

local function card(pg, order, title, desc, color, badge)
	local c = new("Frame", { BackgroundColor3 = color, LayoutOrder = order, Parent = pg }, {
		corner(14),
		stroke(color:Lerp(Color3.new(1, 1, 1), 0.5), 3),
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 170)) }),
	})
	local titleLabel = text({ Size = UDim2.new(1, -16, 0, 32), Position = UDim2.new(0, 8, 0, 6), Text = title, TextXAlignment = Enum.TextXAlignment.Left, Parent = c })
	text({ Size = UDim2.new(1, -16, 0, 38), Position = UDim2.new(0, 8, 0, 38), Text = desc, Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(240, 240, 240), TextStrokeTransparency = 0.5, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = c })
	if badge then
		local b = text({ Size = UDim2.new(0, 110, 0, 26), Position = UDim2.new(1, -6, 0, -8), AnchorPoint = Vector2.new(1, 0), Text = badge, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(255, 50, 80), Rotation = 6, ZIndex = 3, Parent = c }, nil)
		corner(8).Parent = b
		new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), Parent = b })
		CollectionService:AddTag(b, "ShopBadge")
	end
	return c, titleLabel
end

local function robuxCard(pg, order, item, isPass, color)
	local c = card(pg, order, item.Name, item.Desc, color, item.Badge)
	button({ Size = UDim2.new(1, -16, 0, 50), Position = UDim2.new(0, 8, 1, -58), Text = "R$ " .. item.Price, BackgroundColor3 = Color3.fromRGB(40, 200, 90), Parent = c }, function()
		if item.Id == 0 then
			if RunService:IsStudio() then
				-- dans Studio : achat de test gratuit pour essayer l'objet
				local key
				for k, v in (isPass and Config.GamePasses or Config.DevProducts) do
					if v == item then
						key = k
					end
				end
				local ok, msg = Remotes.TestBuy:InvokeServer(isPass and "Pass" or "Product", key)
				toast(msg, ok and Color3.fromRGB(110, 255, 110) or Color3.fromRGB(255, 120, 120))
			else
				toast("Coming soon!", Color3.fromRGB(255, 200, 80))
			end
			return
		end
		if isPass then
			MarketplaceService:PromptGamePassPurchase(player, item.Id)
		else
			MarketplaceService:PromptProductPurchase(player, item.Id)
		end
	end)
end

-- Onglet AMÉLIORATIONS (argent du jeu)
local upPage = tab(1, "Upgrades", "UPGRADES", Color3.fromRGB(60, 190, 90))
local upgradeWidgets = {}
for i, u in Config.Upgrades do
	local c, titleLabel = card(upPage, i, u.Name, u.Desc, u.Color)
	local barBg = new("Frame", { Size = UDim2.new(1, -16, 0, 12), Position = UDim2.new(0, 8, 0, 78), BackgroundColor3 = Color3.fromRGB(20, 20, 30), Parent = c }, { corner(6) })
	local bar = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 230, 80), Parent = barBg }, { corner(6) })
	local btn
	btn = button({ Size = UDim2.new(1, -16, 0, 46), Position = UDim2.new(0, 8, 1, -54), Text = "...", BackgroundColor3 = Color3.fromRGB(40, 200, 90), Parent = c }, function()
		local ok, msg = Remotes.BuyUpgrade:InvokeServer(u.Key)
		toast(msg, ok and Color3.fromRGB(110, 255, 110) or Color3.fromRGB(255, 120, 120))
	end)
	upgradeWidgets[u.Key] = { Bar = bar, Button = btn, Title = titleLabel }
end
local function refreshUpgrades()
	local levels = state.Upgrades or {}
	for _, u in Config.Upgrades do
		local w = upgradeWidgets[u.Key]
		local lvl = levels[u.Key] or 0
		w.Title.Text = u.Name .. "  Lv " .. lvl .. "/" .. u.Max
		w.Bar.Size = UDim2.new(lvl / u.Max, 0, 1, 0)
		if lvl >= u.Max then
			w.Button.Text = "MAX"
			w.Button.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
		else
			local cost = Config.UpgradeCost(u.Key, lvl)
			w.Button.Text = "UPGRADE  " .. Util.Money(cost)
			w.Button.BackgroundColor3 = state.Cash >= cost and Color3.fromRGB(40, 200, 90) or Color3.fromRGB(150, 70, 70)
		end
	end
end

-- Onglet CAISSES
local cratePage = tab(2, "Crates", "CRATES", Color3.fromRGB(255, 120, 40))
robuxCard(cratePage, 1, Config.DevProducts.MythicCrate, false, Color3.fromRGB(200, 40, 70))
robuxCard(cratePage, 2, Config.DevProducts.GodCrate, false, Color3.fromRGB(230, 150, 30))
robuxCard(cratePage, 3, Config.DevProducts.SecretCrate, false, Color3.fromRGB(40, 40, 50))
robuxCard(cratePage, 4, Config.DevProducts.LuckyGoober, false, Color3.fromRGB(140, 60, 220))

-- Onglet BOOSTS
local boostPage = tab(3, "Boosts", "BOOSTS", Color3.fromRGB(60, 150, 255))
local boostOrder = 0
for _, key in { "AdminAbuse", "ServerLuck", "CashBoost", "CashLarge", "CashMedium", "CashSmall", "InstantLock" } do
	boostOrder += 1
	robuxCard(boostPage, boostOrder, Config.DevProducts[key], false, key == "AdminAbuse" and Color3.fromRGB(210, 30, 40) or Color3.fromRGB(40, 110, 200))
end

-- Onglet PASSES
local passPage = tab(4, "Passes", "PASSES", Color3.fromRGB(170, 80, 255))
local passOrder = 0
for _, key in { "TripleCash", "DoubleCash", "LuckyHands", "VIP", "ExtraSlots", "FastWalk" } do
	passOrder += 1
	robuxCard(passPage, passOrder, Config.GamePasses[key], true, Color3.fromRGB(110, 50, 190))
end

-- Onglet NOËL
local CHRISTMAS = Config.IsChristmas()
if CHRISTMAS then
	local xmasPage = tab(0, "Xmas", "XMAS", Color3.fromRGB(220, 40, 50))
	robuxCard(xmasPage, 1, Config.GamePasses.FestivePass, true, Color3.fromRGB(190, 25, 40))
	local xo = 1
	for _, key in { "ChristmasBundle", "ChristmasPresent", "Snowstorm", "FrozenTouch" } do
		xo += 1
		robuxCard(xmasPage, xo, Config.DevProducts[key], false, Color3.fromRGB(30, 140, 70))
	end
end
showTab("Upgrades")

-- badges qui pulsent
RunService.Heartbeat:Connect(function()
	if not shop.Visible then
		return
	end
	local k = 6 + math.sin(os.clock() * 6) * 4
	for _, b in CollectionService:GetTagged("ShopBadge") do
		b.Rotation = k
	end
	refreshUpgrades()
end)

-- Rebirth
local rebirthPanel = panel("Rebirth", "REBIRTH", Color3.fromRGB(255, 120, 255))
local rebirthInfo = text({ Size = UDim2.new(1, -40, 0, 150), Position = UDim2.new(0, 20, 0, 70), Text = "", Font = Enum.Font.FredokaOne, Parent = rebirthPanel })
button({ Size = UDim2.new(0.7, 0, 0, 70), Position = UDim2.new(0.15, 0, 1, -100), Text = "REBIRTH!", BackgroundColor3 = Color3.fromRGB(200, 70, 220), Parent = rebirthPanel }, function()
	local ok, msg = Remotes.Rebirth:InvokeServer()
	toast(msg, ok and Color3.fromRGB(255, 120, 255) or Color3.fromRGB(255, 120, 120))
	if ok then
		rebirthPanel.Visible = false
	end
end)

-- Daily
local dailyPanel = panel("Daily", "DAILY REWARD", Color3.fromRGB(100, 200, 255))
local dailyInfo = text({ Size = UDim2.new(1, -40, 0, 150), Position = UDim2.new(0, 20, 0, 70), Text = "", Parent = dailyPanel })
local dailyButton = button({ Size = UDim2.new(0.7, 0, 0, 70), Position = UDim2.new(0.15, 0, 1, -100), Text = "CLAIM", BackgroundColor3 = Color3.fromRGB(60, 160, 255), Parent = dailyPanel }, function()
	local ok, msg = Remotes.ClaimDaily:InvokeServer()
	toast(msg, ok and Color3.fromRGB(110, 255, 110) or Color3.fromRGB(255, 120, 120))
end)

-- Calendrier de l'Avent
local advent = panel("Advent", "ADVENT CALENDAR", Color3.fromRGB(255, 80, 80))
local adventGrid = new("Frame", { Size = UDim2.new(1, -30, 0, 220), Position = UDim2.new(0, 15, 0, 60), BackgroundTransparency = 1, Parent = advent }, {
	new("UIGridLayout", { CellSize = UDim2.new(0, 76, 0, 38), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local adventCells = {}
for day = 1, 25 do
	adventCells[day] = text({ Text = tostring(day), LayoutOrder = day, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(60, 60, 80), Parent = adventGrid }, nil)
	new("UICorner", { CornerRadius = UDim.new(0, 8), Parent = adventCells[day] })
end
local adventButton = button({ Size = UDim2.new(0.7, 0, 0, 56), Position = UDim2.new(0.15, 0, 1, -70), Text = "OPEN TODAY'S BOX", BackgroundColor3 = Color3.fromRGB(220, 40, 50), Parent = advent }, function()
	local ok, msg = Remotes.ClaimAdvent:InvokeServer()
	toast(msg, ok and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(255, 120, 120))
end)
local function refreshAdvent()
	local today = player:GetAttribute("AdventDay") or 0
	local claimed = {}
	for _, d in string.split(player:GetAttribute("AdventClaimed") or "", ",") do
		if tonumber(d) then
			claimed[tonumber(d)] = true
		end
	end
	for day, cell in adventCells do
		local special = day == 25 or Config.Christmas.AdventGooberDays[day]
		if claimed[day] then
			cell.BackgroundColor3 = Color3.fromRGB(40, 150, 70)
			cell.Text = "OK"
		elseif day == today then
			cell.BackgroundColor3 = Color3.fromRGB(230, 50, 60)
			cell.Text = tostring(day) .. "!"
		elseif today > 0 and day < today then
			cell.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
			cell.Text = tostring(day)
		else
			cell.BackgroundColor3 = special and Color3.fromRGB(200, 160, 30) or Color3.fromRGB(70, 70, 95)
			cell.Text = tostring(day)
		end
	end
	adventButton.Text = today == 0 and "OPENS DEC 1" or (player:GetAttribute("AdventClaimedToday") and "COME BACK TOMORROW" or "OPEN TODAY'S BOX")
end
player:GetAttributeChangedSignal("AdventClaimed"):Connect(refreshAdvent)
player:GetAttributeChangedSignal("AdventDay"):Connect(refreshAdvent)
player:GetAttributeChangedSignal("AdventClaimedToday"):Connect(refreshAdvent)
refreshAdvent()

-- ------------------------------------------------------------
-- Boutons à gauche
-- ------------------------------------------------------------
local side = new("Frame", { Size = UDim2.new(0, 120, 0, 420), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundTransparency = 1, Parent = gui }, {
	new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
})
button({ Size = UDim2.new(1, 0, 0, 72), Text = "SHOP", BackgroundColor3 = Color3.fromRGB(255, 180, 0), LayoutOrder = 1, Parent = side }, function()
	toggle("Shop")
end)
button({ Size = UDim2.new(1, 0, 0, 72), Text = "REBIRTH", BackgroundColor3 = Color3.fromRGB(200, 70, 220), LayoutOrder = 2, Parent = side }, function()
	toggle("Rebirth")
end)
local dailySideButton = button({ Size = UDim2.new(1, 0, 0, 72), Text = "DAILY", BackgroundColor3 = Color3.fromRGB(60, 160, 255), LayoutOrder = 3, Parent = side }, function()
	toggle("Daily")
end)
if CHRISTMAS then
	button({ Size = UDim2.new(1, 0, 0, 72), Text = "ADVENT", BackgroundColor3 = Color3.fromRGB(220, 40, 50), LayoutOrder = 0, Parent = side }, function()
		toggle("Advent")
	end)
end
button({ Size = UDim2.new(1, 0, 0, 72), Text = "INVITE\n+10%", BackgroundColor3 = Color3.fromRGB(60, 200, 90), LayoutOrder = 4, Parent = side }, function()
	local ok, can = pcall(function()
		return SocialService:CanSendGameInviteAsync(player)
	end)
	if ok and can then
		SocialService:PromptGameInvite(player)
	else
		toast("Invites aren't available right now", Color3.fromRGB(255, 120, 120))
	end
end)

-- ------------------------------------------------------------
-- Mise à jour du HUD
-- ------------------------------------------------------------
local shownCash = 0
Remotes.State.OnClientEvent:Connect(function(s)
	state = s
	perSecLabel.Text = "+" .. Util.Money(s.PerSec) .. "/s"
	multLabel.Text = "x" .. (math.floor(s.Mult * 100) / 100) .. (s.Friends > 0 and ("  (" .. s.Friends .. " friends)") or "")
	local pct = math.clamp(s.Cash / math.max(s.RebirthCost, 1), 0, 1)
	rebirthInfo.Text = string.format(
		"Rebirths: %d\nCost: %s  (%d%%)\nReward: +%d%% cash forever\n+%d brainrot slot\nResets your cash & brainrots",
		s.Rebirths,
		Util.Money(s.RebirthCost),
		math.floor(pct * 100),
		math.floor(Config.RebirthBonus * 100),
		Config.SlotsPerRebirth
	)
	if s.DailyAvailable then
		dailyInfo.Text = "Day " .. s.DailyStreak .. " reward is ready!\nCome back every day for bigger rewards"
		dailyButton.Text = "CLAIM"
		dailySideButton.Text = "DAILY (!)"
	else
		dailyInfo.Text = "Next reward in " .. Util.Time(s.DailyWait) .. "\nStreak day " .. s.DailyStreak
		dailyButton.Text = "WAIT"
		dailySideButton.Text = "DAILY"
	end
end)

RunService.RenderStepped:Connect(function(dt)
	-- compteur d'argent animé
	shownCash += (state.Cash - shownCash) * math.min(dt * 8, 1)
	if math.abs(state.Cash - shownCash) < 1 then
		shownCash = state.Cash
	end
	cashLabel.Text = Util.Money(shownCash)

	-- couleurs arc-en-ciel
	local hue = (os.clock() * 0.25) % 1
	for _, p in CollectionService:GetTagged("RainbowGoober") do
		p.Color = Color3.fromHSV(hue, 0.8, 1)
	end

	-- bannière d'événement
	local now = workspace:GetServerTimeNow()
	local parts = {}
	local luckEnd = workspace:GetAttribute("LuckEndsAt") or 0
	if now < luckEnd then
		table.insert(parts, "LUCK x" .. (workspace:GetAttribute("LuckMult") or 1) .. " " .. Util.Time(luckEnd - now))
	end
	local cashEnd = workspace:GetAttribute("CashEndsAt") or 0
	if now < cashEnd then
		table.insert(parts, "CASH x" .. (workspace:GetAttribute("CashMult") or 1) .. " " .. Util.Time(cashEnd - now))
	end
	local weatherEnd = workspace:GetAttribute("WeatherEndsAt") or 0
	local weather = Config.Weathers[workspace:GetAttribute("Weather") or ""]
	if now < weatherEnd and weather then
		table.insert(parts, weather.Title .. " " .. Util.Time(weatherEnd - now))
	end
	if Config.IsNightAt(now) then
		table.insert(parts, "NIGHT LUCK x" .. Config.NightLuck .. " " .. Util.Time(Config.NextPhaseIn(now)))
	end
	local abuseEnd = workspace:GetAttribute("AdminAbuseEndsAt") or 0
	if now < abuseEnd then
		table.insert(parts, 1, "ADMIN ABUSE " .. Util.Time(abuseEnd - now))
	end
	local nextAbuse = workspace:GetAttribute("NextAbuseAt") or 0
	if now < abuseEnd then
		abuseLabel.Text = "ADMIN ABUSE IS LIVE!"
		abuseLabel.TextColor3 = Color3.fromHSV((os.clock() * 0.6) % 1, 0.8, 1)
	elseif nextAbuse > now then
		local left = nextAbuse - now
		local days = math.floor(left / 86400)
		abuseLabel.Text = "Admin Abuse in " .. (days > 0 and (days .. "d ") or "") .. Util.Time(left % 86400)
		abuseLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
	else
		abuseLabel.Text = ""
	end
	if #parts > 0 then
		eventBanner.Text = table.concat(parts, "  |  ")
		eventBanner.Visible = true
	else
		local nextAt = workspace:GetAttribute("NextEventAt") or 0
		eventBanner.Text = "Next event in " .. Util.Time(nextAt - now)
		eventBanner.TextColor3 = Color3.fromRGB(220, 220, 220)
		eventBanner.Visible = nextAt > now
	end
	if #parts > 0 then
		eventBanner.TextColor3 = Color3.fromRGB(255, 215, 0)
	end

	local carrying = player:GetAttribute("Carrying") == true
	carryLabel.Visible = carrying
	if carrying then
		carryLabel.Rotation = math.sin(os.clock() * 8) * 3
	end
end)

-- ------------------------------------------------------------
-- Prompts : chacun ne voit que ce qu'il peut faire
-- ------------------------------------------------------------
local function baseLocked(index)
	local base = workspace:FindFirstChild("Bases") and workspace.Bases:FindFirstChild("Base" .. tostring(index))
	return base ~= nil and workspace:GetServerTimeNow() < (base:GetAttribute("LockedUntil") or 0)
end

task.spawn(function()
	while true do
		local carrying = player:GetAttribute("Carrying") == true
		for _, p in CollectionService:GetTagged("GGPrompt") do
			local kind = p:GetAttribute("Kind")
			local mine = p:GetAttribute("Owner") == player.UserId
			if kind == "Steal" then
				p.Enabled = not mine and not carrying and not baseLocked(p:GetAttribute("BaseIndex"))
			elseif kind == "Sell" or kind == "Lock" then
				p.Enabled = mine
			elseif kind == "Buy" then
				p.Enabled = not carrying
			end
		end
		-- ma barrière ne me bloque pas
		local bases = workspace:FindFirstChild("Bases")
		if bases then
			for _, b in bases:GetChildren() do
				if b:GetAttribute("OwnerId") == player.UserId then
					local barrier = b:FindFirstChild("Barrier")
					if barrier then
						barrier.CanCollide = false
					end
				end
			end
		end
		task.wait(0.2)
	end
end)

-- ------------------------------------------------------------
-- Recul quand on se fait gifler
-- ------------------------------------------------------------
Remotes.Knockback.OnClientEvent:Connect(function(velocity)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then
		return
	end
	hum.PlatformStand = true
	hrp.AssemblyLinearVelocity = velocity
	hrp.AssemblyAngularVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-10, 10))
	task.delay(1.1, function()
		if hum.Parent then
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end)

-- ------------------------------------------------------------
-- NOËL : neige qui tombe + guirlandes qui clignotent
-- ------------------------------------------------------------
if CHRISTMAS then
	local snowPart = new("Part", { Name = "SnowEmitter", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(160, 1, 160), Parent = workspace })
	local snow = new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Rate = 140,
		Lifetime = NumberRange.new(6, 9),
		Speed = NumberRange.new(6, 10),
		EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(15, 15),
		Size = NumberSequence.new(0.35),
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		LightEmission = 0.4,
		Acceleration = Vector3.new(1.5, 0, 0.5),
		Parent = snowPart,
	})
	local camera = workspace.CurrentCamera
	RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera or camera
		snowPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 45, 0))
		-- plus de neige pendant une tempête
		local storm = workspace:GetServerTimeNow() < (workspace:GetAttribute("SnowstormEndsAt") or 0)
		snow.Rate = storm and 450 or 140
	end)

	local palette = { Color3.fromRGB(220, 30, 45), Color3.fromRGB(30, 200, 80), Color3.fromRGB(255, 205, 50), Color3.fromRGB(60, 120, 255), Color3.fromRGB(250, 250, 255) }
	task.spawn(function()
		local tick = 0
		while true do
			tick += 1
			for i, light in CollectionService:GetTagged("XmasLight") do
				light.Color = palette[((i + tick) % #palette) + 1]
			end
			task.wait(0.6)
		end
	end)

	task.delay(5, function()
		toast("MERRY GOOBMAS! Catch falling GIFTS & open the ADVENT calendar!", Color3.fromRGB(255, 90, 90))
	end)
end

-- ============================================================
--  HYPE : grosses annonces au centre de l'écran
-- ============================================================
local hypeHolder = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50, Parent = gui })
local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ZIndex = 49, Parent = gui })
local hypeQueue = {}
local hypeBusy = false

local function shakeCamera(strength, duration)
	local cam = workspace.CurrentCamera
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local e = os.clock() - t0
		if e > duration then
			conn:Disconnect()
			return
		end
		local k = strength * (1 - e / duration)
		cam.CFrame = cam.CFrame * CFrame.Angles(math.rad(math.random(-10, 10) / 10 * k), math.rad(math.random(-10, 10) / 10 * k), 0)
	end)
end

local function playHype(msg, color, level)
	hypeBusy = true
	color = color or Color3.new(1, 1, 1)
	local label = text({
		Size = UDim2.new(0.8, 0, 0, level >= 3 and 150 or (level == 2 and 110 or 70)),
		Position = UDim2.new(0.5, 0, 0.3, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Text = msg,
		TextColor3 = color,
		TextStrokeTransparency = 0,
		ZIndex = 51,
		Parent = hypeHolder,
	})
	local scale = new("UIScale", { Scale = 0.2, Parent = label })
	if level >= 2 then
		local g = new("UIGradient", { Parent = label })
		local keys = {}
		local cols = level >= 3 and Config.Gradients.OG or Config.Gradients.Rainbow
		for i, c in cols do
			table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#cols - 1), c))
		end
		g.Color = ColorSequence.new(keys)
		CollectionService:AddTag(g, "AnimatedGradient")
		flash.BackgroundColor3 = color
		flash.BackgroundTransparency = level >= 3 and 0.2 or 0.55
		TweenService:Create(flash, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
		shakeCamera(level >= 3 and 2.2 or 1, level >= 3 and 1.2 or 0.6)
	end
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local t0 = os.clock()
	local hold = level >= 3 and 4 or (level == 2 and 3 or 2)
	while os.clock() - t0 < hold do
		label.Rotation = math.sin(os.clock() * 6) * (level >= 2 and 4 or 2)
		task.wait()
	end
	local tw = TweenService:Create(label, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 })
	tw:Play()
	tw.Completed:Wait()
	label:Destroy()
	hypeBusy = false
end

Remotes.Hype.OnClientEvent:Connect(function(msg, color, level)
	table.insert(hypeQueue, { msg, color, level or 1 })
	if #hypeQueue > 4 then
		table.remove(hypeQueue, 1)
	end
	if not hypeBusy then
		task.spawn(function()
			while #hypeQueue > 0 do
				local h = table.remove(hypeQueue, 1)
				playHype(h[1], h[2], h[3])
			end
		end)
	end
end)

-- ============================================================
--  ANIMATIONS : dégradés, galaxie, brainrots qui bougent, tapis
-- ============================================================
local basePivots = {}
local function trackModel(m)
	if m:IsA("Model") then
		basePivots[m] = nil
	end
end
CollectionService:GetInstanceRemovedSignal("GooberModel"):Connect(trackModel)

-- bandes du tapis roulant (100% côté client)
local belt = workspace:WaitForChild("Map", 30) and workspace.Map:WaitForChild("Conveyor", 30)
local stripes = {}
local beltLength = belt and (belt:GetAttribute("Length") or belt.Size.X) or 0
if belt then
	local folder = new("Folder", { Name = "BeltStripes", Parent = workspace.CurrentCamera })
	for i = 0, math.floor(beltLength / 6) - 1 do
		stripes[i + 1] = new("Part", {
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Size = Vector3.new(1.2, 0.05, 10.6),
			Color = Color3.fromRGB(70, 70, 80),
			Material = Enum.Material.SmoothPlastic,
			Parent = folder,
		})
	end
end

local galaxyColors = { Color3.fromRGB(90, 40, 200), Color3.fromRGB(200, 60, 255), Color3.fromRGB(40, 120, 255) }
local animT = 0
RunService.RenderStepped:Connect(function(dt)
	animT += dt
	-- dégradés de rareté qui défilent
	for _, g in CollectionService:GetTagged("AnimatedGradient") do
		g.Offset = Vector2.new(math.sin(animT * 1.5) * 0.5, 0)
	end
	-- galaxie
	local k = (math.sin(animT * 1.2) + 1) / 2
	local gc = galaxyColors[1]:Lerp(galaxyColors[2], k):Lerp(galaxyColors[3], (math.sin(animT * 0.7) + 1) / 4)
	for _, p in CollectionService:GetTagged("GalaxyGoober") do
		p.Color = gc
	end
	-- tapis qui défile
	if belt then
		local speed = Config.ConveyorSpeed
		local startX = belt.Position.X - beltLength / 2
		for i, s in stripes do
			local x = ((i - 1) * 6 + animT * speed) % beltLength
			s.CFrame = CFrame.new(startX + x, belt.Position.Y + belt.Size.Y / 2 + 0.03, belt.Position.Z)
		end
	end
	-- brainrots posés dans les bases : respiration / petit sautillement
	local cam = workspace.CurrentCamera
	for _, m in CollectionService:GetTagged("GooberModel") do
		local root = m.PrimaryPart
		if root and root.Anchored and m:GetAttribute("Placed") then
			local pivot = basePivots[m]
			if not pivot then
				pivot = m:GetPivot()
				basePivots[m] = pivot
			end
			if (pivot.Position - cam.CFrame.Position).Magnitude < 140 then
				local phase = (pivot.Position.X + pivot.Position.Z) * 0.3
				local bob = math.abs(math.sin(animT * 2.5 + phase)) * 0.35
				m:PivotTo(pivot * CFrame.new(0, bob, 0) * CFrame.Angles(0, math.sin(animT * 1.3 + phase) * 0.25, 0))
			end
		elseif basePivots[m] then
			basePivots[m] = nil
		end
	end
end)

-- ============================================================
--  MÉTÉO : ambiance visuelle (locale)
-- ============================================================
local Lighting = game:GetService("Lighting")
local grade = new("ColorCorrectionEffect", { Name = "WeatherGrade", Parent = Lighting })
local weatherPart = new("Part", { Name = "WeatherEmitter", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(180, 1, 180), Parent = workspace.CurrentCamera })
local weatherFx = new("ParticleEmitter", {
	Texture = "rbxasset://textures/particles/sparkles_main.dds",
	Rate = 0,
	Lifetime = NumberRange.new(5, 8),
	Speed = NumberRange.new(10, 16),
	EmissionDirection = Enum.NormalId.Bottom,
	SpreadAngle = Vector2.new(10, 10),
	Size = NumberSequence.new(0.6),
	LightEmission = 1,
	Parent = weatherPart,
})
local currentWeather = nil
RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	weatherPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 50, 0))
	local now = workspace:GetServerTimeNow()
	local w = now < (workspace:GetAttribute("WeatherEndsAt") or 0) and (workspace:GetAttribute("Weather") or "") or ""
	if w == currentWeather then
		return
	end
	currentWeather = w
	local goal
	if w == "LavaRain" then
		weatherFx.Rate = 120
		weatherFx.Color = ColorSequence.new(Color3.fromRGB(255, 140, 30), Color3.fromRGB(255, 40, 0))
		goal = { TintColor = Color3.fromRGB(255, 205, 180), Saturation = 0.2, Contrast = 0.1 }
	elseif w == "GalaxyNight" then
		weatherFx.Rate = 90
		weatherFx.Color = ColorSequence.new(Color3.fromRGB(200, 150, 255), Color3.fromRGB(120, 220, 255))
		goal = { TintColor = Color3.fromRGB(210, 190, 255), Saturation = 0.3, Contrast = 0.15 }
	elseif w == "Snowstorm" then
		weatherFx.Rate = 0 -- la neige de Noël s'en charge
		goal = { TintColor = Color3.fromRGB(225, 235, 255), Saturation = -0.1, Contrast = 0 }
	else
		weatherFx.Rate = 0
		goal = { TintColor = Color3.new(1, 1, 1), Saturation = 0, Contrast = 0 }
	end
	TweenService:Create(grade, TweenInfo.new(3), goal):Play()
end)

-- ============================================================
--  CYCLE JOUR / NUIT (calculé depuis l'heure du serveur : tout le monde
--  voit le même ciel). Lava Rain = coucher de soleil, Galaxy Night = nuit.
-- ============================================================
local shownClock = nil
local sky = Lighting:FindFirstChildOfClass("Sky")
RunService.RenderStepped:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	local target = Config.ClockAt(now)
	if currentWeather == "LavaRain" then
		target = 18.2
	elseif currentWeather == "GalaxyNight" then
		target = 0.5
	end
	if not shownClock then
		shownClock = target
	end
	-- on avance vers la cible par le chemin le plus court (24h circulaires)
	local diff = (target - shownClock + 12) % 24 - 12
	local step = math.clamp(diff, -dt * 3, dt * 3)
	if math.abs(diff) < 0.5 then
		step = diff
	end
	shownClock = (shownClock + step) % 24
	Lighting.ClockTime = shownClock
	-- la nuit reste lisible (pas tout noir) et bleutée
	local night = (shownClock >= 19 or shownClock < 6)
	local k = night and 1 or 0
	if shownClock >= 18 and shownClock < 19 then
		k = shownClock - 18
	elseif shownClock >= 6 and shownClock < 7 then
		k = 7 - shownClock
	end
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 165):Lerp(Color3.fromRGB(95, 105, 160), k)
	Lighting.Ambient = Color3.fromRGB(70, 70, 80):Lerp(Color3.fromRGB(60, 65, 105), k)
	Lighting.ExposureCompensation = 0.25 * k
	if sky then
		sky.StarCount = 3000
	else
		sky = Lighting:FindFirstChildOfClass("Sky")
	end
end)
