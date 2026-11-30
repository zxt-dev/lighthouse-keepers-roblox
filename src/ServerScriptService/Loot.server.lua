local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Boss drops: every player rolls their own reward. Poseidon always drops his Trident.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Roster = require(ReplicatedStorage:WaitForChild("Roster"))
local Weapons = require(ReplicatedStorage:WaitForChild("Weapons"))

local defeated = ServerStorage:FindFirstChild("BossDefeated")
if not defeated then
	defeated = Instance.new("BindableEvent")
	defeated.Name = "BossDefeated"
	defeated.Parent = ServerStorage
end
local equipRemote = ReplicatedStorage:WaitForChild("EquipWeapon")
local lootRemote = ReplicatedStorage:WaitForChild("LootDrop")

local rng = Random.new()

local function rollRarity(weights)
	local total = 0
	for _, w in pairs(weights) do
		total += w
	end
	local pick = rng:NextNumber(0, total)
	for _, rarity in ipairs(Weapons.RarityOrder) do
		local w = weights[rarity]
		if w then
			pick -= w
			if pick <= 0 then return rarity end
		end
	end
	return "Common"
end

local function give(player, weaponId)
	local owned = Weapons.ParseList(player:GetAttribute("Weapons"))
	if not table.find(owned, weaponId) then
		table.insert(owned, weaponId)
		player:SetAttribute("Weapons", table.concat(owned, ","))
	end
	local current = Weapons.Get(player:GetAttribute("Weapon"))
	local new = Weapons.Get(weaponId)
	if new and (not current or Weapons.RarityRank[new.rarity] > Weapons.RarityRank[current.rarity]) then
		player:SetAttribute("Weapon", weaponId)
	end
	lootRemote:FireClient(player, weaponId)
end

local function drop(player, def)
	if def.guaranteed and not Weapons.Owns(player:GetAttribute("Weapons"), def.guaranteed) then
		give(player, def.guaranteed)
		return
	end
	for _ = 1, 6 do
		local rarity = rollRarity(def.loot or { Common = 100 })
		local pool = Weapons.ByRarity(rarity)
		if #pool > 0 then
			local pick = pool[rng:NextInteger(1, #pool)]
			if not Weapons.Owns(player:GetAttribute("Weapons"), pick.id) then
				give(player, pick.id)
				return
			end
		end
	end
	-- already owns everything it rolled: give a random weapon of the top rarity in the table
	local rarity = rollRarity(def.loot or { Common = 100 })
	local pool = Weapons.ByRarity(rarity)
	if #pool > 0 then
		give(player, pool[rng:NextInteger(1, #pool)].id)
	end
end

local lastDef = {}
defeated.Event:Connect(function(bossId, lastOne)
	local def = Roster.Bosses[bossId]
	if def then
		lastDef[#lastDef + 1] = def
	end
	if lastOne then
		for _, d in ipairs(lastDef) do
			for _, p in ipairs(Players:GetPlayers()) do
				drop(p, d)
			end
		end
		lastDef = {}
	end
end)

equipRemote.OnServerEvent:Connect(function(player, weaponId)
	if type(weaponId) ~= "string" then return end
	if not Weapons.Owns(player:GetAttribute("Weapons"), weaponId) then return end
	player:SetAttribute("Weapon", weaponId)
end)
