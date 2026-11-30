-- Hub: loads each player's invite setting and stats (best day, escapes).
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Hub" then return end

local settingsStore = DataStoreService:GetDataStore("HubSettings_v1")
local statsStore = DataStoreService:GetDataStore("PlayerData_v1")
local setPrefRemote = ReplicatedStorage:WaitForChild("SetInvitePref")

local VALID = { Everyone = true, Friends = true, NoOne = true }

local function tryGet(store, key)
	for _ = 1, 3 do
		local ok, result = pcall(function()
			return store:GetAsync(key)
		end)
		if ok then return true, result end
		task.wait(1)
	end
	return false, nil
end

local function onPlayer(player)
	player:SetAttribute("InvitePref", "Everyone")
	player:SetAttribute("BestDay", 0)
	player:SetAttribute("Escapes", 0)

	local ok, settings = tryGet(settingsStore, "hub_" .. player.UserId)
	if ok and type(settings) == "table" and VALID[settings.InvitePref] then
		player:SetAttribute("InvitePref", settings.InvitePref)
	end

	local ok2, stats = tryGet(statsStore, "player_" .. player.UserId)
	if ok2 and type(stats) == "table" then
		player:SetAttribute("BestDay", stats.BestDay or 0)
		player:SetAttribute("Escapes", stats.Escapes or 0)
	end
	player:SetAttribute("HubLoaded", true)
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayer, p)
end

setPrefRemote.OnServerEvent:Connect(function(player, pref)
	if type(pref) ~= "string" or not VALID[pref] then return end
	player:SetAttribute("InvitePref", pref)
	if not player:GetAttribute("HubLoaded") then return end
	task.spawn(function()
		pcall(function()
settingsStore:UpdateAsync("hub_" .. player.UserId, function(old)
				old = type(old) == "table" and old or {}
				old.InvitePref = pref
				return old
			end)
		end)
	end)
end)
