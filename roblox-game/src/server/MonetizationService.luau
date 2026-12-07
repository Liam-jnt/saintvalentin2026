--!nocheck
-- Game Passes + Developer Products (Robux)
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Util = require(Shared.Util)

local MonetizationService = {}
local S
local owned = {} -- [player] = { [passName] = true }

function MonetizationService.Init(services)
	S = services
end

function MonetizationService.OwnsPass(player, name): boolean
	local t = owned[player]
	return t ~= nil and t[name] == true
end

local function applyPassEffects(player)
	S.Base.RefreshSlots(player)
	S.Steal.UpdateSpeed(player)
	if MonetizationService.OwnsPass(player, "VIP") then
		player:SetAttribute("VIP", true)
	end
end

function MonetizationService.LoadPasses(player)
	owned[player] = {}
	for name, pass in Config.GamePasses do
		if pass.Id ~= 0 then
			local ok, has = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
			end)
			if ok and has then
				owned[player][name] = true
			end
		end
	end
	applyPassEffects(player)
end

function MonetizationService.OnLeave(player)
	owned[player] = nil
end

-- Que fait chaque produit
local handlers = {}

local function cashPack(product)
	return function(player)
		local perSec = math.max(S.Base.IncomePerSec(player), 1)
		local amount = math.floor(math.max(product.Min, perSec * 60 * product.Minutes))
		S.Progress.AddCash(player, amount)
		S.Notify(player, "+" .. Util.Money(amount) .. "! Thanks for your support!", Color3.fromRGB(110, 255, 110))
		return true
	end
end

handlers.CashSmall = cashPack(Config.DevProducts.CashSmall)
handlers.CashMedium = cashPack(Config.DevProducts.CashMedium)
handlers.CashLarge = cashPack(Config.DevProducts.CashLarge)

handlers.ServerLuck = function(player)
	S.Event.StartLuck(3, Config.DevProducts.ServerLuck.Duration, player.DisplayName)
	return true
end

handlers.LuckyGoober = function(player)
	if not S.Base.FreeSlot(player) then
		-- pas de place : on donne quand même la valeur en cash
		local id, mut = S.Event.Roll(3)
		local Factory = require(script.Parent.GooberFactory)
		S.Progress.AddCash(player, Factory.GetPrice(id, mut))
		S.Notify(player, "Base full - got its value in cash instead!", Color3.fromRGB(255, 230, 90))
		return true
	end
	local id, mut = S.Event.Roll(3) -- Epic minimum
	S.Base.AddGoober(player, { Id = id, Mut = mut })
	local Goobers = require(Shared.Goobers)
	local def = Goobers.ById[id]
	S.NotifyAll(player.DisplayName .. " opened a Lucky Brainrot: " .. (mut ~= "Normal" and (mut .. " ") or "") .. def.Name .. " (" .. def.Rarity .. ")!", Config.RarityByName[def.Rarity].Color)
	return true
end

-- Caisses : Brainrot garanti (rareté minimum), sans les raretés de Noël
local function crate(key)
	local product = Config.DevProducts[key]
	return function(player)
		local id, mut = S.Event.Roll(product.MinOrder, true)
		local Goobers = require(Shared.Goobers)
		local Factory = require(script.Parent.GooberFactory)
		local def = Goobers.ById[id]
		local rarity = Config.RarityByName[def.Rarity]
		local name = (mut ~= "Normal" and (mut .. " ") or "") .. def.Name
		if S.Base.FreeSlot(player) then
			S.Base.AddGoober(player, { Id = id, Mut = mut })
		else
			S.Progress.AddCash(player, Factory.GetPrice(id, mut))
			S.Notify(player, "Base full - got its value in cash instead!", Color3.fromRGB(255, 230, 90))
		end
		local grad = Config.Gradients[rarity.Gradient or ""]
		local color = grad and grad[1] or rarity.Color
		S.Event.Hype(player.DisplayName .. " OPENED A " .. product.Name:upper() .. "!\n" .. name .. " (" .. def.Rarity .. ")", color, rarity.Order >= 7 and 3 or 2)
		if rarity.Order >= Config.GlobalAnnounceOrder then
			S.Event.Global(player.DisplayName .. " unboxed a " .. def.Rarity:upper() .. " " .. name .. "!", color)
		end
		return true
	end
end
handlers.MythicCrate = crate("MythicCrate")
handlers.GodCrate = crate("GodCrate")
handlers.SecretCrate = crate("SecretCrate")

handlers.CashBoost = function(player)
	local data = S.Data.Get(player)
	data.BoostEndsAt = math.max(data.BoostEndsAt or 0, os.time()) + Config.DevProducts.CashBoost.Duration
	S.Notify(player, "x2 CASH BOOST active!", Color3.fromRGB(110, 255, 110))
	return true
end

handlers.AdminAbuse = function(player)
	S.Event.StartAdminAbuse(Config.DevProducts.AdminAbuse.Duration, player.DisplayName)
	return true
end

handlers.InstantLock = function(player)
	return S.Base.Lock(player, true)
end

-- Produits de Noël (définis dans ChristmasService)
for _, name in { "ChristmasPresent", "Snowstorm", "ChristmasBundle", "FrozenTouch" } do
	handlers[name] = function(player)
		return S.Christmas.Products[name](player)
	end
end

local productById = {}
for name, product in Config.DevProducts do
	if product.Id ~= 0 then
		productById[product.Id] = name
	end
end

local function processReceipt(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local data = S.Data.Get(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local rid = tostring(receipt.PurchaseId)
	if data.Purchases[rid] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local name = productById[receipt.ProductId]
	local handler = name and handlers[name]
	if not handler then
		warn("[Shop] Unknown product " .. tostring(receipt.ProductId))
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local ok, granted = pcall(handler, player)
	if not ok or not granted then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	data.Purchases[rid] = true
	table.insert(data.PurchaseOrder, rid)
	while #data.PurchaseOrder > 100 do
		local old = table.remove(data.PurchaseOrder, 1)
		data.Purchases[old] = nil
	end
	S.Data.Save(player)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function grantPass(player, name)
	local pass = Config.GamePasses[name]
	owned[player] = owned[player] or {}
	owned[player][name] = true
	applyPassEffects(player)
	if name == "FestivePass" then
		S.Christmas.GrantPassReward(player)
		S.Christmas.ApplyTrail(player)
	end
	S.Notify(player, pass.Name .. " unlocked! Thank you!", Color3.fromRGB(255, 215, 0))
	S.NotifyAll(player.DisplayName .. " just bought " .. pass.Name .. "!", Color3.fromRGB(255, 215, 0))
end

-- MODE TEST (seulement dans Roblox Studio) : simule un achat gratuit
-- pour tester les objets du shop avant d'avoir créé les vrais IDs Robux.
local function testBuy(player, kind, name)
	if not game:GetService("RunService"):IsStudio() then
		return false, "Test purchases only work in Studio"
	end
	if kind == "Pass" and Config.GamePasses[name] then
		grantPass(player, name)
		return true, "[STUDIO TEST] " .. Config.GamePasses[name].Name .. " given for free"
	elseif kind == "Product" and handlers[name] then
		local ok, granted = pcall(handlers[name], player)
		if ok and granted then
			return true, "[STUDIO TEST] " .. Config.DevProducts[name].Name .. " given for free"
		end
		return false, "Test failed: " .. tostring(granted)
	end
	return false, "Unknown item"
end

function MonetizationService.Start()
	MarketplaceService.ProcessReceipt = processReceipt
	S.Remotes.TestBuy.OnServerInvoke = testBuy

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		for name, pass in Config.GamePasses do
			if pass.Id == passId then
				grantPass(player, name)
			end
		end
	end)
end

return MonetizationService
