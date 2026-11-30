-- Saves the "Faster shaders" preference for each player (works in the port and on the island).
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local store = DataStoreService:GetDataStore("HubSettings_v1")
local remote = ReplicatedStorage:WaitForChild("SetFastMode")

local function load(player)
	player:SetAttribute("FastMode", false)
	for _ = 1, 3 do
		local ok, data = pcall(function()
			return store:GetAsync("hub_" .. player.UserId)
		end)
		if ok then
			if type(data) == "table" and data.FastMode == true then
				player:SetAttribute("FastMode", true)
			end
			break
		end
		task.wait(1)
	end
	player:SetAttribute("FastLoaded", true)
end

Players.PlayerAdded:Connect(load)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(load, p)
end

remote.OnServerEvent:Connect(function(player, on)
	if type(on) ~= "boolean" then return end
	player:SetAttribute("FastMode", on)
	if not player:GetAttribute("FastLoaded") then return end
	task.spawn(function()
		pcall(function()
			store:UpdateAsync("hub_" .. player.UserId, function(old)
				old = type(old) == "table" and old or {}
				old.FastMode = on
				return old
			end)
		end)
	end)
end)
