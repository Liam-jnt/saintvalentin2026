--!nocheck
-- Vol de Goobers + outil "Slap" pour se défendre
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Goobers = require(Shared.Goobers)
local Util = require(Shared.Util)
local Factory = require(script.Parent.GooberFactory)
local World = require(script.Parent.World)

local StealService = {}
local S
local carrying = {} -- [thief] = { Model, Data, Owner, Weld }

function StealService.Init(services)
	S = services
end

function StealService.IsCarrying(player): boolean
	return carrying[player] ~= nil
end

local function setSpeed(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	local bonus = S.Progress.Level(player, "Speed") * Config.UpgradeByKey.Speed.Per
	if carrying[player] then
		hum.WalkSpeed = Config.CarryWalkSpeed + bonus * 0.5
	elseif S.Monetization.OwnsPass(player, "FastWalk") then
		hum.WalkSpeed = Config.FastWalkSpeed + bonus
	else
		hum.WalkSpeed = Config.DefaultWalkSpeed + bonus
	end
end
StealService.UpdateSpeed = setSpeed

local function goName(data)
	return (data.Mut ~= "Normal" and (data.Mut .. " ") or "") .. Goobers.ById[data.Id].Name
end

-- Le goober retourne chez son propriétaire (ou disparaît s'il est parti)
function StealService.Drop(thief, reason)
	local c = carrying[thief]
	if not c then
		return
	end
	carrying[thief] = nil
	thief:SetAttribute("Carrying", false)
	if c.Model then
		c.Model:Destroy()
	end
	setSpeed(thief)

	local owner = c.Owner
	if owner and owner.Parent == Players and S.Base.GetBase(owner) then
		local base = S.Base.GetBase(owner)
		local slot = base.Slots[c.FromSlot]
		if slot and not slot.Data and c.FromSlot <= S.Base.SlotCount(owner) then
			S.Base.PlaceInSlot(base, c.FromSlot, c.Data)
		else
			S.Base.AddGoober(owner, c.Data)
		end
		S.Notify(owner, goName(c.Data) .. " came back home!", Color3.fromRGB(120, 255, 120))
	end
	if reason then
		S.Notify(thief, reason, Color3.fromRGB(255, 120, 120))
	end
end

function StealService.TrySteal(thief, base, slotIndex)
	local owner = base.Owner
	if not owner or owner == thief then
		return
	end
	if carrying[thief] then
		S.Notify(thief, "You can only carry one brainrot!", Color3.fromRGB(255, 120, 120))
		return
	end
	if S.Base.IsLocked(base) then
		S.Notify(thief, "This base is locked!", Color3.fromRGB(255, 120, 120))
		return
	end
	if not S.Base.GetBase(thief) then
		return
	end
	local char = thief.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	local slot = base.Slots[slotIndex]
	if not slot.Data or not slot.Model then
		return
	end
	if (slot.Model.PrimaryPart.Position - hrp.Position).Magnitude > 16 then
		return
	end

	local data, model = S.Base.TakeFromSlot(base, slotIndex)
	Factory.SetCarried(model, true)
	local size = model:GetAttribute("Size")
	model:PivotTo(hrp.CFrame * CFrame.new(0, 2.5 + size / 2, 0))
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp
	weld.Part1 = model.PrimaryPart
	weld.Parent = model.PrimaryPart
	model.Parent = char

	carrying[thief] = { Model = model, Data = data, Owner = owner, FromSlot = slotIndex }
	thief:SetAttribute("Carrying", true)
	setSpeed(thief)
	S.Notify(thief, "Run back to YOUR base!", Color3.fromRGB(255, 215, 0))
	S.Notify(owner, thief.DisplayName .. " is stealing your " .. goName(data) .. "! SLAP THEM!", Color3.fromRGB(255, 70, 70))
end

local function deliver(thief)
	local c = carrying[thief]
	carrying[thief] = nil
	thief:SetAttribute("Carrying", false)
	c.Model:Destroy()
	setSpeed(thief)

	local data = S.Data.Get(thief)
	if data then
		data.Steals += 1
		local ls = thief:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Steals") then
			ls.Steals.Value = data.Steals
		end
	end
	local name = goName(c.Data)
	if S.Base.AddGoober(thief, c.Data) then
		S.Notify(thief, "You stole " .. name .. "!", Color3.fromRGB(110, 255, 110))
	else
		local value = math.floor(Factory.GetPrice(c.Data.Id, c.Data.Mut) * Config.SellRatio)
		S.Progress.AddCash(thief, value)
		S.Notify(thief, "Base full! Sold stolen " .. name .. " for " .. Util.Money(value), Color3.fromRGB(255, 230, 90))
	end
	local ownerName = (c.Owner and c.Owner.Parent == Players) and c.Owner.DisplayName or "someone"
	S.NotifyAll(thief.DisplayName .. " stole " .. name .. " from " .. ownerName .. "!", Color3.fromRGB(255, 150, 60))
end

-- -------- Slap --------
local function makeSlapTool()
	local tool = Instance.new("Tool")
	tool.Name = "Slap"
	tool.ToolTip = "Slap thieves to get your brainrot back!"
	tool.CanBeDropped = false
	tool.Grip = CFrame.new(0, -1, 0)
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(1.6, 3, 0.4)
	handle.Color = Color3.fromRGB(255, 120, 170)
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = handle
	return tool
end

local lastSlap = {}
local function onSlap(player)
	local t = os.clock()
	if lastSlap[player] and t - lastSlap[player] < Config.SlapCooldown then
		return
	end
	lastSlap[player] = t
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	for _, other in Players:GetPlayers() do
		if other ~= player and other.Character then
			local ohrp = other.Character:FindFirstChild("HumanoidRootPart")
			local ohum = other.Character:FindFirstChildOfClass("Humanoid")
			if ohrp and ohum and ohum.Health > 0 then
				local offset = ohrp.Position - hrp.Position
				local dist = offset.Magnitude
				if dist < Config.SlapRange and dist > 0 and hrp.CFrame.LookVector:Dot(offset.Unit) > 0.2 then
					local dir = Vector3.new(offset.X, 0, offset.Z)
					dir = dir.Magnitude > 0 and dir.Unit or hrp.CFrame.LookVector
					S.Remotes.Knockback:FireClient(other, dir * Config.SlapForce + Vector3.new(0, 45, 0))
					if carrying[other] then
						StealService.Drop(other, player.DisplayName .. " slapped you! Brainrot lost!")
						S.Notify(player, "SLAPPED! You saved the brainrot!", Color3.fromRGB(110, 255, 110))
					end
				end
			end
		end
	end
end

function StealService.Start()
	local template = makeSlapTool()
	template.Parent = StarterPack

	local function hookCharacter(player, char)
		local hum = char:WaitForChild("Humanoid", 10)
		if not hum then
			return
		end
		setSpeed(player)
		hum.Died:Connect(function()
			StealService.Drop(player, "You died and dropped the brainrot!")
		end)
		char.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and child.Name == "Slap" and not child:GetAttribute("Hooked") then
				child:SetAttribute("Hooked", true)
				child.Activated:Connect(function()
					onSlap(player)
				end)
			end
		end)
	end
	StealService.HookCharacter = hookCharacter

	-- Livraison : le voleur entre dans SA base
	RunService.Heartbeat:Connect(function()
		for thief, c in carrying do
			local char = thief.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local base = S.Base.GetBase(thief)
			if not hrp or not base or not c.Model.Parent then
				StealService.Drop(thief)
			elseif World.IsInsideBase(base, hrp.Position) then
				deliver(thief)
			end
		end
	end)
end

function StealService.OnLeave(player)
	-- Le voleur part : le goober rentre chez lui
	StealService.Drop(player)
	-- Le propriétaire part : les goobers volés en route restent au voleur s'il les ramène
	for _, c in carrying do
		if c.Owner == player then
			c.Owner = nil
		end
	end
	lastSlap[player] = nil
end

return StealService
