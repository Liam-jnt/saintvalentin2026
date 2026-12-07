--!nocheck
-- ============================================================
--  GOOBER GRAB - Point d'entrée serveur
-- ============================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Util = require(Shared.Util)

-- Remotes
local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "Remotes"
local function remote(class, name)
	local r = Instance.new(class)
	r.Name = name
	r.Parent = remotesFolder
	return r
end
local Remotes = {
	Notify = remote("RemoteEvent", "Notify"),
	State = remote("RemoteEvent", "State"),
	Knockback = remote("RemoteEvent", "Knockback"),
	Hype = remote("RemoteEvent", "Hype"),
	Rebirth = remote("RemoteFunction", "Rebirth"),
	ClaimDaily = remote("RemoteFunction", "ClaimDaily"),
	ClaimAdvent = remote("RemoteFunction", "ClaimAdvent"),
	BuyUpgrade = remote("RemoteFunction", "BuyUpgrade"),
	TestBuy = remote("RemoteFunction", "TestBuy"),
}
remotesFolder.Parent = ReplicatedStorage

local World = require(script.Parent.World)

local S = {
	Remotes = Remotes,
	Data = require(script.Parent.DataService),
	Base = require(script.Parent.BaseService),
	Conveyor = require(script.Parent.ConveyorService),
	Steal = require(script.Parent.StealService),
	Progress = require(script.Parent.ProgressService),
	Monetization = require(script.Parent.MonetizationService),
	Event = require(script.Parent.EventService),
	Leaderboard = require(script.Parent.LeaderboardService),
	Christmas = require(script.Parent.ChristmasService),
}

function S.Notify(player, text, color)
	Remotes.Notify:FireClient(player, text, color)
end

function S.NotifyAll(text, color)
	Remotes.Notify:FireAllClients(text, color)
end

local bases, boardList = World.Build()
S.Base.SetBases(bases)
S.Leaderboard.SetBoard(boardList)

local SERVICES = { "Data", "Event", "Monetization", "Progress", "Base", "Steal", "Conveyor", "Leaderboard", "Christmas" }
for _, name in SERVICES do
	S[name].Init(S)
end
for _, name in SERVICES do
	S[name].Start()
end

-- ------------------------------------------------------------
-- Commandes admin (chat)
-- ------------------------------------------------------------
local function isAdmin(player)
	if game:GetService("RunService"):IsStudio() then
		return true -- tous les commandes marchent quand tu testes dans Studio
	end
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
		return true
	end
	return table.find(Config.Admins, player.UserId) ~= nil
end

local function onChat(player, msg)
	if not isAdmin(player) then
		return
	end
	-- accepte "!abuse" comme "/abuse" (le chat de Roblox peut avaler les messages en "/")
	if string.sub(msg, 1, 1) == "!" then
		msg = "/" .. string.sub(msg, 2)
	end
	local args = string.split(msg, " ")
	local cmd = string.lower(args[1] or "")
	if cmd == "/event" and args[2] == "luck" then
		S.Event.StartLuck(Config.EventLuckMult, Config.EventDuration)
	elseif cmd == "/event" and args[2] == "cash" then
		S.Event.StartCash(Config.EventCashMult, Config.EventDuration)
	elseif cmd == "/event" and args[2] == "snow" then
		S.Event.StartWeather("Snowstorm", Config.EventDuration)
	elseif cmd == "/event" and args[2] == "lava" then
		S.Event.StartWeather("LavaRain", Config.EventDuration)
	elseif cmd == "/event" and args[2] == "galaxy" then
		S.Event.StartWeather("GalaxyNight", Config.EventDuration)
	elseif cmd == "/abuse" then
		S.Event.StartAdminAbuse(tonumber(args[2]) or Config.AdminAbuse.Duration, player.DisplayName)
	elseif cmd == "/give" and args[2] then
		-- /give gooberissimo Galaxy  -> te donne ce brainrot (pour tester)
		local Goobers = require(Shared.Goobers)
		local mut = args[3] or "Normal"
		if Goobers.ById[args[2]] and Config.MutationByName[mut] then
			S.Base.AddGoober(player, { Id = args[2], Mut = mut })
		else
			S.Notify(player, "Unknown id or mutation", Color3.fromRGB(255, 120, 120))
		end
	elseif cmd == "/cash" and tonumber(args[2]) then
		S.Progress.AddCash(player, tonumber(args[2]))
		S.Notify(player, "+" .. Util.Money(tonumber(args[2])), Color3.fromRGB(110, 255, 110))
	end
end

-- ------------------------------------------------------------
-- Joueurs
-- ------------------------------------------------------------
local function onCharacter(player, char)
	local base = S.Base.GetBase(player)
	task.spawn(S.Steal.HookCharacter, player, char)
	if base then
		local hrp = char:WaitForChild("HumanoidRootPart", 10)
		if hrp then
			task.wait()
			char:PivotTo(base.SpawnCFrame)
			S.Christmas.ApplyTrail(player)
		end
	end
end

local function onPlayerAdded(player)
	local data = S.Data.Load(player)
	if not data or player.Parent ~= Players then
		S.Data.Release(player)
		return
	end
	local base = S.Base.AssignBase(player)
	if not base then
		player:Kick("Server is full, please join another server!")
		return
	end
	S.Monetization.LoadPasses(player)
	for _, g in data.Goobers do
		if not S.Base.AddGoober(player, g) then
			break
		end
	end
	S.Progress.OnJoin(player)
	S.Christmas.OnJoin(player)

	player.Chatted:Connect(function(msg)
		onChat(player, msg)
	end)
	player.CharacterAdded:Connect(function(char)
		onCharacter(player, char)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end

	task.delay(3, function()
		S.Notify(player, "Buy Brainrots on the conveyor, steal from others, SLAP thieves!", Color3.fromRGB(255, 255, 255))
	end)
end

local function onPlayerRemoving(player)
	S.Steal.OnLeave(player)
	if S.Data.Get(player) then
		S.Base.CollectAll(player, true)
		local data = S.Data.Get(player)
		data.Goobers = S.Base.Snapshot(player)
		S.Base.Release(player)
		S.Data.Save(player)
	else
		S.Base.Release(player)
	end
	S.Progress.OnLeave(player)
	S.Monetization.OnLeave(player)
	S.Data.Release(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayerAdded, p)
end
