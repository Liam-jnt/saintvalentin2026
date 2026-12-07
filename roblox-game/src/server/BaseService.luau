--!nocheck
-- Gestion des bases : attribution, emplacements, revenus, collecte, verrou
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)
local Factory = require(script.Parent.GooberFactory)

local BaseService = {}
local S
local bases = {}
local baseByPlayer = {}

local function now()
	return workspace:GetServerTimeNow()
end

local function makePrompt(parent, kind, actionText, objectText, owner, base, slotIndex, hold)
	local p = Instance.new("ProximityPrompt")
	p.Name = kind .. "Prompt"
	p.ActionText = actionText
	p.ObjectText = objectText or ""
	p.HoldDuration = hold or 0
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p:SetAttribute("Kind", kind)
	p:SetAttribute("Owner", owner and owner.UserId or 0)
	p:SetAttribute("BaseIndex", base.Index)
	if slotIndex then
		p:SetAttribute("SlotIndex", slotIndex)
	end
	CollectionService:AddTag(p, "GGPrompt")
	p.Parent = parent
	return p
end

function BaseService.Init(services)
	S = services
end

function BaseService.SetBases(list)
	bases = list
end

function BaseService.GetBases()
	return bases
end

function BaseService.GetBase(player)
	return baseByPlayer[player]
end

function BaseService.IsLocked(base): boolean
	return now() < (base.Model:GetAttribute("LockedUntil") or 0)
end

function BaseService.SlotCount(player): number
	local data = S.Data.Get(player)
	if not data then
		return Config.StartingSlots
	end
	local n = Config.StartingSlots + data.Rebirths * Config.SlotsPerRebirth
	if S.Monetization.OwnsPass(player, "ExtraSlots") then
		n += Config.ExtraSlotsPass
	end
	return math.min(n, Config.MaxSlots)
end

function BaseService.RefreshSlots(player)
	local base = baseByPlayer[player]
	if not base then
		return
	end
	local count = BaseService.SlotCount(player)
	for i, slot in base.Slots do
		local unlocked = i <= count
		slot.Pad.Transparency = unlocked and 0 or 1
		slot.Pad.CanCollide = unlocked
		slot.Ring.Transparency = unlocked and 0 or 1
	end
end

local function setRing(slot, data)
	if data then
		local def = Goobers.ById[data.Id]
		local rarity = Config.RarityByName[def.Rarity]
		local grad = Config.Gradients[rarity.Gradient or ""]
		slot.Ring.Color = grad and grad[1] or rarity.Color
	else
		slot.Ring.Color = slot.Accent
	end
end

function BaseService.FreeSlot(player)
	local base = baseByPlayer[player]
	if not base then
		return nil
	end
	for i = 1, BaseService.SlotCount(player) do
		if not base.Slots[i].Data then
			return i
		end
	end
	return nil
end

function BaseService.PlaceInSlot(base, slotIndex, data)
	local slot = base.Slots[slotIndex]
	local owner = base.Owner
	local model = Factory.Create(data.Id, data.Mut)
	local def = Goobers.ById[data.Id]
	local size = model:GetAttribute("Size")
	model:PivotTo(slot.CFrame * CFrame.new(0, size / 2, 0))
	model.PrimaryPart.Info.PriceLabel.Text = ""
	model.Parent = base.Model

	local sellValue = math.floor(Factory.GetPrice(data.Id, data.Mut) * Config.SellRatio)
	local steal = makePrompt(model.PrimaryPart, "Steal", "Steal", def.Name, owner, base, slotIndex, Config.StealHoldDuration)
	steal.KeyboardKeyCode = Enum.KeyCode.E
	steal.Triggered:Connect(function(plr)
		if base.Slots[slotIndex].Model == model then
			S.Steal.TrySteal(plr, base, slotIndex)
		end
	end)
	local sell = makePrompt(model.PrimaryPart, "Sell", "Sell " .. Util.Money(sellValue), def.Name, owner, base, slotIndex, 0.8)
	sell.KeyboardKeyCode = Enum.KeyCode.F
	sell.UIOffset = Vector2.new(0, 60)
	sell.Triggered:Connect(function(plr)
		if plr == base.Owner and base.Slots[slotIndex].Model == model then
			BaseService.Sell(plr, slotIndex)
		end
	end)

	slot.Model = model
	slot.Data = { Id = data.Id, Mut = data.Mut }
	slot.Stored = slot.Stored or 0
	slot.Billboard.Enabled = true
	setRing(slot, slot.Data)
	model:SetAttribute("Placed", true)
	return model
end

function BaseService.AddGoober(player, data)
	local base = baseByPlayer[player]
	local i = BaseService.FreeSlot(player)
	if not base or not i then
		return nil
	end
	BaseService.PlaceInSlot(base, i, data)
	return i
end

-- Retire un goober d'un emplacement et renvoie (data, model). Le model n'est PAS détruit.
function BaseService.TakeFromSlot(base, slotIndex)
	local slot = base.Slots[slotIndex]
	local data, model = slot.Data, slot.Model
	if base.Owner and slot.Stored > 0 then
		S.Progress.AddCash(base.Owner, slot.Stored)
	end
	slot.Data, slot.Model, slot.Stored = nil, nil, 0
	slot.Billboard.Enabled = false
	setRing(slot, nil)
	if model then
		model:SetAttribute("Placed", false)
	end
	if model then
		for _, d in model:GetDescendants() do
			if d:IsA("ProximityPrompt") then
				d:Destroy()
			end
		end
	end
	return data, model
end

function BaseService.Sell(player, slotIndex)
	local base = baseByPlayer[player]
	if not base or not base.Slots[slotIndex].Data then
		return
	end
	local data, model = BaseService.TakeFromSlot(base, slotIndex)
	if model then
		model:Destroy()
	end
	local value = math.floor(Factory.GetPrice(data.Id, data.Mut) * Config.SellRatio)
	S.Progress.AddCash(player, value)
	S.Notify(player, "Sold " .. Goobers.ById[data.Id].Name .. " for " .. Util.Money(value), Color3.fromRGB(255, 230, 90))
end

function BaseService.Snapshot(player)
	local base = baseByPlayer[player]
	local list = {}
	if base then
		for _, slot in base.Slots do
			if slot.Data then
				table.insert(list, { Id = slot.Data.Id, Mut = slot.Data.Mut })
			end
		end
	end
	return list
end

function BaseService.ClearGoobers(player)
	local base = baseByPlayer[player]
	if not base then
		return
	end
	for i, slot in base.Slots do
		if slot.Data then
			local _, model = BaseService.TakeFromSlot(base, i)
			if model then
				model:Destroy()
			end
		end
	end
end

function BaseService.IncomePerSec(player): number
	local base = baseByPlayer[player]
	if not base then
		return 0
	end
	local total = 0
	for _, slot in base.Slots do
		if slot.Data then
			total += Factory.GetIncome(slot.Data.Id, slot.Data.Mut)
		end
	end
	return total * S.Progress.GetMultiplier(player)
end

function BaseService.CollectAll(player, silent)
	local base = baseByPlayer[player]
	if not base then
		return 0
	end
	local total = 0
	for _, slot in base.Slots do
		total += slot.Stored
		slot.Stored = 0
		slot.Label.Text = "$0"
	end
	if total > 0 then
		S.Progress.AddCash(player, total)
		local coins = base.CollectPad:FindFirstChild("Coins")
		if coins and not silent then
			coins:Emit(math.clamp(math.floor(math.log10(total + 1) * 6), 8, 60))
		end
		if not silent then
			S.Notify(player, "+" .. Util.Money(total) .. " collected!", Color3.fromRGB(110, 255, 110))
		end
	end
	return total
end

function BaseService.Lock(player, force)
	local base = baseByPlayer[player]
	if not base then
		return false
	end
	local t = now()
	local readyAt = base.Model:GetAttribute("LockReadyAt") or 0
	if not force and t < readyAt then
		S.Notify(player, "Lock ready in " .. math.ceil(readyAt - t) .. "s", Color3.fromRGB(255, 120, 120))
		return false
	end
	local dur = Config.LockDuration + S.Progress.Level(player, "Lock") * Config.UpgradeByKey.Lock.Per
	base.Model:SetAttribute("LockedUntil", t + dur)
	base.Model:SetAttribute("LockReadyAt", t + dur + Config.LockCooldown)
	S.Notify(player, "Base locked for " .. dur .. "s!", Color3.fromRGB(120, 200, 255))
	return true
end

function BaseService.AssignBase(player)
	for _, base in bases do
		if not base.Owner then
			base.Owner = player
			baseByPlayer[player] = base
			base.Model:SetAttribute("OwnerId", player.UserId)
			base.Model:SetAttribute("LockedUntil", now() + Config.JoinShieldSeconds)
			base.Model:SetAttribute("LockReadyAt", now() + Config.JoinShieldSeconds)
			base.SignLabel.Text = player.DisplayName .. "'s Base"
			for _, d in base.LockButton:GetChildren() do
				if d:IsA("ProximityPrompt") then
					d:Destroy()
				end
			end
			local lockPrompt = makePrompt(base.LockButton, "Lock", "Lock Base", "", player, base, nil, 0)
			lockPrompt.Triggered:Connect(function(plr)
				if plr == base.Owner then
					BaseService.Lock(plr)
				end
			end)
			BaseService.RefreshSlots(player)
			return base
		end
	end
	return nil
end

function BaseService.Release(player)
	local base = baseByPlayer[player]
	if not base then
		return
	end
	BaseService.ClearGoobers(player)
	base.Owner = nil
	baseByPlayer[player] = nil
	base.Model:SetAttribute("OwnerId", 0)
	base.Model:SetAttribute("LockedUntil", 0)
	base.SignLabel.Text = "Free Base"
	for _, d in base.LockButton:GetChildren() do
		if d:IsA("ProximityPrompt") then
			d:Destroy()
		end
	end
	for _, slot in base.Slots do
		slot.Pad.Transparency = 1
		slot.Pad.CanCollide = false
		slot.Ring.Transparency = 1
	end
end

function BaseService.Start()
	-- Plaque de collecte
	for _, base in bases do
		local debounce = {}
		base.CollectPad.Touched:Connect(function(hit)
			local plr = Players:GetPlayerFromCharacter(hit.Parent)
			if plr and plr == base.Owner and not debounce[plr] then
				debounce[plr] = true
				BaseService.CollectAll(plr)
				task.delay(0.6, function()
					debounce[plr] = nil
				end)
			end
		end)
	end

	-- Revenus toutes les secondes
	task.spawn(function()
		while true do
			task.wait(1)
			for _, base in bases do
				-- pcall : une erreur sur une base ne doit jamais bloquer l'argent des autres
				local ok, err = pcall(function()
					local owner = base.Owner
					if owner and S.Data.Get(owner) then
						-- l'argent par seconde arrive DIRECTEMENT dans le porte-monnaie
						local mult = S.Progress.GetMultiplier(owner)
						local total = 0
						for _, slot in base.Slots do
							if slot.Data then
								local inc = Factory.GetIncome(slot.Data.Id, slot.Data.Mut) * mult
								total += inc
								slot.Label.Text = "+" .. Util.Money(inc) .. "/s"
							end
						end
						if total > 0 then
							S.Progress.AddCash(owner, total)
						end
						base.CollectLabel.Text = "+" .. Util.Money(total) .. "/s"
					end
				end)
				if not ok then
					warn("[Income] " .. tostring(err))
				end
			end
		end
	end)

	-- Affichage verrou / barrière
	task.spawn(function()
		while true do
			task.wait(0.25)
			local t = now()
			for _, base in bases do
				local lockedUntil = base.Model:GetAttribute("LockedUntil") or 0
				local locked = base.Owner ~= nil and t < lockedUntil
				base.Barrier.Transparency = locked and 0.7 or 1
				base.Barrier.CanCollide = locked
				for _, laser in base.Lasers do
					laser.Transparency = locked and 0 or 1
				end
				if not base.Owner then
					base.StatusLabel.Text = ""
				elseif locked then
					base.StatusLabel.Text = "LOCKED " .. math.ceil(lockedUntil - t) .. "s"
					base.StatusLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
				else
					base.StatusLabel.Text = "OPEN"
					base.StatusLabel.TextColor3 = Color3.fromRGB(120, 255, 120)
				end
			end
		end
	end)
end

return BaseService
