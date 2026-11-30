local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Saving (game server).
-- Per player: best day reached, number of escapes.
-- Per run (keyed by the lobby OWNER): day, lighthouse health, difficulty and everyone's supplies, race and weapons.
-- To test in Studio: Game Settings > Security > Enable Studio Access to API Services.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Roster = require(ReplicatedStorage:WaitForChild("Roster"))

local playerStore = DataStoreService:GetDataStore("PlayerData_v1")
local runStore = DataStoreService:GetDataStore("RunData_v1")

local lighthouseHealth = workspace:WaitForChild("Lighthouse"):WaitForChild("Health")
local returnRemote = ReplicatedStorage:WaitForChild("ReturnToHub")

local persistent = false
local runKey = nil
local runData = { day = 1, health = lighthouseHealth.Value, difficulty = "Normal", inv = {} }
local ended = false

local function safeGet(store, key)
	for _ = 1, 3 do
		local ok, result = pcall(function()
			return store:GetAsync(key)
		end)
		if ok then return true, result end
		task.wait(1)
	end
	return false, nil
end

local function safeSet(store, key, value)
	for _ = 1, 3 do
		local ok = pcall(function()
			store:SetAsync(key, value)
		end)
		if ok then return true end
		task.wait(1)
	end
	return false
end

local function snapshotInv(player)
	return {
		Wood = player:GetAttribute("Wood") or 0,
		Scrap = player:GetAttribute("Scrap") or 0,
		Food = player:GetAttribute("Food") or 0,
		Race = player:GetAttribute("Race") or "",
		Weapon = player:GetAttribute("Weapon") or "",
		Weapons = player:GetAttribute("Weapons") or "",
	}
end

local function loadPlayer(player)
	if player:GetAttribute("DataLoading") then return end
	player:SetAttribute("DataLoading", true)
	repeat task.wait(0.2) until workspace:GetAttribute("SaveReady")

	local ok, data = safeGet(playerStore, "player_" .. player.UserId)
	if not ok or type(data) ~= "table" then data = {} end
	player:SetAttribute("BestDay", data.BestDay or 0)
	player:SetAttribute("Escapes", data.Escapes or 0)

	local inv = runData.inv[tostring(player.UserId)]
	if not inv then
		local day = workspace:GetAttribute("Night") or runData.day or 1
		local tier = math.floor(day / 10)
		inv = { Wood = 10 + tier * 5, Scrap = 5 + tier * 3, Food = 0 }
	end
	for name, value in pairs(inv) do
		if value ~= "" then
			player:SetAttribute(name, value)
		end
	end
	if not player:GetAttribute("Weapons") then
		player:SetAttribute("Weapons", "rusty_cutlass")
		player:SetAttribute("Weapon", "rusty_cutlass")
	end
	if player:GetAttribute("Race") then
		player:SetAttribute("RaceRarity", require(ReplicatedStorage.Races).ById[player:GetAttribute("Race")] and require(ReplicatedStorage.Races).ById[player:GetAttribute("Race")].rarity or "Common")
	end
	player:SetAttribute("DataLoaded", true)
end

local function savePlayer(player)
	if not player:GetAttribute("DataLoaded") then return end
	local day = workspace:GetAttribute("Night") or 0
	local best = math.max(player:GetAttribute("BestDay") or 0, day)
	safeSet(playerStore, "player_" .. player.UserId, {
		BestDay = best,
		Escapes = player:GetAttribute("Escapes") or 0,
	})
end

local function saveRun()
	if not persistent or ended then return end
	runData.day = workspace:GetAttribute("Night") or runData.day
	runData.health = lighthouseHealth.Value
	for _, p in ipairs(Players:GetPlayers()) do
		if p:GetAttribute("DataLoaded") then
			runData.inv[tostring(p.UserId)] = snapshotInv(p)
		end
	end
	safeSet(runStore, runKey, runData)
end

Players.PlayerAdded:Connect(loadPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(loadPlayer, p)
end

-- Learn who owns this run, and the difficulty, from the first player's teleport data (sent by the port)
task.spawn(function()
	local first = Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
	local joinData = first:GetJoinData()
	local td = joinData and joinData.TeleportData
	if type(td) == "table" and td.ownerId then
		persistent = true
		runKey = "run_owner_" .. tostring(td.ownerId)
		if Roster.DifficultyById[td.difficulty] then
			runData.difficulty = td.difficulty
		end
		if td.continueRun then
			local ok, data = safeGet(runStore, runKey)
			if ok and type(data) == "table" then
				runData = data
				runData.inv = runData.inv or {}
				runData.difficulty = Roster.DifficultyById[data.difficulty] and data.difficulty or "Normal"
				if runData.health and runData.health > 0 then
					lighthouseHealth.Value = runData.health
				end
			end
		end
	end
	workspace:SetAttribute("Difficulty", runData.difficulty)
	workspace:SetAttribute("StartDay", runData.day or 1)
	workspace:SetAttribute("SaveReady", true)
end)

Players.PlayerRemoving:Connect(function(player)
	if player:GetAttribute("DataLoaded") then
		runData.inv[tostring(player.UserId)] = snapshotInv(player)
	end
	savePlayer(player)
	saveRun()
end)

workspace:GetAttributeChangedSignal("Night"):Connect(saveRun)
task.spawn(function()
	while true do
		task.wait(120)
		saveRun()
	end
end)

returnRemote.OnServerEvent:Connect(function(player)
	pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { player })
	end)
end)

workspace:GetAttributeChangedSignal("Phase"):Connect(function()
	local phase = workspace:GetAttribute("Phase")
	if phase ~= "Victory" and phase ~= "GameOver" then return end
	ended = true

	for _, p in ipairs(Players:GetPlayers()) do
		if phase == "Victory" and p:GetAttribute("Escaped") then
			p:SetAttribute("Escapes", (p:GetAttribute("Escapes") or 0) + 1)
		end
		savePlayer(p)
	end

	if persistent then
		pcall(function()
			runStore:RemoveAsync(runKey)
		end)
	end

	task.delay(20, function()
		local list = Players:GetPlayers()
		if #list > 0 then
			pcall(function()
				TeleportService:TeleportAsync(game.PlaceId, list)
			end)
		end
	end)
end)

game:BindToClose(function()
	for _, p in ipairs(Players:GetPlayers()) do
		if p:GetAttribute("DataLoaded") then
			runData.inv[tostring(p.UserId)] = snapshotInv(p)
		end
		savePlayer(p)
	end
	saveRun()
end)
