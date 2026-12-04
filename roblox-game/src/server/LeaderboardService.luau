--!nocheck
-- Classement mondial (OrderedDataStore) affiché sur le panneau au spawn
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Util = require(Shared.Util)

local LeaderboardService = {}
local S
local listFrame
local names = {}

function LeaderboardService.Init(services)
	S = services
end

function LeaderboardService.SetBoard(frame)
	listFrame = frame
end

local function getName(userId)
	if names[userId] then
		return names[userId]
	end
	local ok, n = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	names[userId] = ok and n or "???"
	return names[userId]
end

local function render(entries)
	for _, c in listFrame:GetChildren() do
		if c:IsA("TextLabel") then
			c:Destroy()
		end
	end
	for i, e in entries do
		local l = Instance.new("TextLabel")
		l.LayoutOrder = i
		l.Size = UDim2.new(1, 0, 0.1, 0)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = i == 1 and Color3.fromRGB(255, 215, 0) or i == 2 and Color3.fromRGB(210, 210, 220) or i == 3 and Color3.fromRGB(220, 140, 80) or Color3.new(1, 1, 1)
		l.Text = string.format("#%d  %s  -  %s", i, getName(e.key), Util.Money(e.value))
		l.Parent = listFrame
	end
end

function LeaderboardService.Start()
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore(Config.LeaderboardStoreName)
	end)
	if not ok then
		return
	end
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				local data = S.Data.Get(player)
				if data then
					pcall(function()
						store:SetAsync(player.UserId, math.clamp(math.floor(data.TotalEarned), 0, 9e18))
					end)
				end
			end
			local ok2, pages = pcall(function()
				return store:GetSortedAsync(false, 10)
			end)
			if ok2 and listFrame then
				local entries = {}
				for _, e in pages:GetCurrentPage() do
					table.insert(entries, { key = tonumber(e.key), value = e.value })
				end
				render(entries)
			end
			task.wait(90)
		end
	end)
end

return LeaderboardService
