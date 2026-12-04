--!nocheck
-- Tapis roulant : fait apparaître des Goobers à acheter
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)
local Factory = require(script.Parent.GooberFactory)

local ConveyorService = {}
local S
local active = {}
local folder

function ConveyorService.Init(services)
	S = services
end

local function buy(player, entry)
	if entry.Sold then
		return
	end
	local data = S.Data.Get(player)
	if not data then
		return
	end
	if S.Steal.IsCarrying(player) then
		S.Notify(player, "Drop what you're carrying first!", Color3.fromRGB(255, 120, 120))
		return
	end
	if data.Cash < entry.Price then
		S.Notify(player, "Not enough cash! Need " .. Util.Money(entry.Price), Color3.fromRGB(255, 120, 120))
		return
	end
	if not S.Base.FreeSlot(player) then
		S.Notify(player, "Base full! Sell a brainrot or Rebirth for more slots", Color3.fromRGB(255, 120, 120))
		return
	end
	entry.Sold = true
	S.Progress.SpendCash(player, entry.Price)
	-- Golden Touch (amélioration) + Lucky Hands (pass) : mutation bonus à l'achat
	if entry.Mut == "Normal" then
		local chance = S.Progress.Level(player, "Golden") * Config.UpgradeByKey.Golden.Per
		local lucky = S.Monetization.OwnsPass(player, "LuckyHands")
		if lucky then
			chance += 0.15
		end
		if math.random() < chance then
			local r = math.random()
			entry.Mut = (lucky and r < 0.08) and "Rainbow" or ((lucky and r < 0.35) and "Diamond" or "Gold")
			S.Notify(player, "LUCKY! It turned " .. entry.Mut:upper() .. "!", Config.MutationByName[entry.Mut].Color or Color3.fromRGB(255, 120, 255))
		end
	end
	S.Base.AddGoober(player, { Id = entry.Id, Mut = entry.Mut })
	entry.Model:Destroy()

	local def = Goobers.ById[entry.Id]
	local rarity = Config.RarityByName[def.Rarity]
	local name = (entry.Mut ~= "Normal" and (entry.Mut .. " ") or "") .. def.Name
	S.Notify(player, "You got " .. name .. "!", rarity.Color)
	if rarity.Order >= Config.GlobalAnnounceOrder then
		S.Event.Global(player.DisplayName .. " just got a " .. def.Rarity:upper() .. " " .. name .. "!", rarity.Color)
	elseif rarity.Order >= 5 or entry.Mut == "Rainbow" or entry.Mut == "Galaxy" then
		S.NotifyAll(player.DisplayName .. " bought a " .. def.Rarity:upper() .. " " .. name .. "!", rarity.Color)
	end
end

local function spawnGoober()
	local id, mut = S.Event.Roll()
	local def = Goobers.ById[id]
	local model = Factory.Create(id, mut)
	local price = Factory.GetPrice(id, mut)
	model.PrimaryPart.Info.PriceLabel.Text = Util.Money(price)

	local entry = { Model = model, Id = id, Mut = mut, Price = price, X = Config.ConveyorStartX, T = math.random() * 10, Size = model:GetAttribute("Size") }

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "BuyPrompt"
	prompt.ActionText = "Buy " .. Util.Money(price)
	prompt.ObjectText = def.Name
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("Kind", "Buy")
	CollectionService:AddTag(prompt, "GGPrompt")
	prompt.Parent = model.PrimaryPart
	prompt.Triggered:Connect(function(player)
		buy(player, entry)
	end)

	model:PivotTo(CFrame.lookAt(Vector3.new(entry.X, 1 + entry.Size / 2, 0), Vector3.new(entry.X + 1, 1 + entry.Size / 2, 0)))
	model.Parent = folder
	table.insert(active, entry)

	-- HYPE quand un brainrot rare arrive
	local rarity = Config.RarityByName[def.Rarity]
	local name = (mut ~= "Normal" and (mut .. " ") or "") .. def.Name
	local grad = Config.Gradients[rarity.Gradient or ""]
	local hypeColor = grad and grad[1] or rarity.Color
	if rarity.Order >= Config.GlobalAnnounceOrder then
		S.Event.Hype(rarity.Name:upper() .. " SPAWNED!\n" .. name, hypeColor, 3)
		S.Event.Global("A " .. rarity.Name:upper() .. " " .. name .. " spawned in a server!", hypeColor)
	elseif rarity.Order >= 6 then
		S.Event.Hype(rarity.Name:upper() .. "!\n" .. name, hypeColor, 2)
		S.NotifyAll("A " .. rarity.Name:upper() .. " " .. name .. " is on the conveyor! RUN!", hypeColor)
	elseif rarity.Order >= 5 or mut == "Rainbow" or mut == "Galaxy" or (def.Rarity == "Festive" and (def.Weight or 1) <= 0.25) then
		S.Event.Hype(rarity.Name:upper() .. " - " .. name, hypeColor, 1)
		S.NotifyAll("A " .. rarity.Name:upper() .. " " .. name .. " is on the conveyor!", hypeColor)
	end
end

function ConveyorService.Start()
	folder = Instance.new("Folder")
	folder.Name = "ConveyorGoobers"
	folder.Parent = workspace

	task.spawn(function()
		while true do
			local ok, err = pcall(spawnGoober)
			if not ok then
				warn("[Conveyor] " .. tostring(err))
			end
			task.wait(S.Event.GetSpawnInterval())
		end
	end)

	RunService.Heartbeat:Connect(function(dt)
		for i = #active, 1, -1 do
			local e = active[i]
			if e.Sold or not e.Model.Parent then
				table.remove(active, i)
			else
				e.X += Config.ConveyorSpeed * dt
				e.T += dt
				if e.X > Config.ConveyorEndX then
					e.Sold = true
					e.Model:Destroy()
					table.remove(active, i)
				else
					-- petite marche dandinante
					local y = 1 + e.Size / 2 + math.abs(math.sin(e.T * 6)) * 0.45
					local pos = Vector3.new(e.X, y, 0)
					e.Model:PivotTo(CFrame.lookAt(pos, pos + Vector3.xAxis) * CFrame.Angles(0, 0, math.sin(e.T * 6) * 0.12))
				end
			end
		end
	end)
end

return ConveyorService
