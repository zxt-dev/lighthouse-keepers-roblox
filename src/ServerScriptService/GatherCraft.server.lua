local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Resource gathering and crafting (all checks on the server).
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Races = require(ReplicatedStorage:WaitForChild("Races"))

local craftEvent = ReplicatedStorage:WaitForChild("Craft")
local lighthouseHealth = workspace:WaitForChild("Lighthouse"):WaitForChild("Health")

local MAX_LIGHTHOUSE = 1000
local MAX_TRAPS = 10
local RESPAWN_TIME = 30

local RECIPES = {
	Repair = { Wood = 10, Scrap = 5 },
	SpikeTrap = { Wood = 5, Scrap = 3 },
}

local function initPlayer(player)
	-- only set defaults if the save system hasn't already loaded values
	for _, name in ipairs({ "Wood", "Scrap", "Food", "Traps" }) do
		if player:GetAttribute(name) == nil then
			player:SetAttribute(name, 0)
		end
	end
end

Players.PlayerAdded:Connect(initPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	initPlayer(p)
end

-- hide / show a whole resource (a lone Part or a Model of parts)
local function setVisible(node, visible)
	local root = (node.Parent and node.Parent:IsA("Model")) and node.Parent or node
	local list = { root }
	for _, d in ipairs(root:GetDescendants()) do
		table.insert(list, d)
	end
	for _, p in ipairs(list) do
		if p:IsA("BasePart") then
			if visible then
				p.Transparency = p:GetAttribute("OrigT") or 0
				p.CanCollide = p:GetAttribute("OrigC") or false
			else
				if p:GetAttribute("OrigT") == nil then
					p:SetAttribute("OrigT", p.Transparency)
					p:SetAttribute("OrigC", p.CanCollide)
				end
				p.Transparency = 1
				p.CanCollide = false
			end
		end
	end
end

-- Gathering
local function setupNode(node)
	if node:FindFirstChildOfClass("ProximityPrompt") then return end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Gather " .. tostring(node:GetAttribute("ResourceType"))
	prompt.HoldDuration = 1
	prompt.MaxActivationDistance = 10
	prompt.Parent = node

	prompt.Triggered:Connect(function(player)
		local kind = node:GetAttribute("ResourceType")
		local amount = (node:GetAttribute("Amount") or 1) + Races.StatsFor(player:GetAttribute("Race")).gather
		if not kind or not player:GetAttribute(kind) then return end

		player:SetAttribute(kind, player:GetAttribute(kind) + amount)

		prompt.Enabled = false
		setVisible(node, false)
		task.delay(RESPAWN_TIME, function()
			setVisible(node, true)
			prompt.Enabled = true
		end)
	end)
end

for _, node in ipairs(CollectionService:GetTagged("Resource")) do
	setupNode(node)
end
CollectionService:GetInstanceAddedSignal("Resource"):Connect(setupNode)

-- Crafting
local function makeTrap(player)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return false end

	local trap = Instance.new("Part")
	trap.Name = "SpikeTrap"
	trap.Size = Vector3.new(4, 0.5, 4)
	trap.Anchored = true
	trap.Color = Color3.fromRGB(60, 60, 60)
	trap.Material = Enum.Material.Metal
	trap.Position = root.Position + root.CFrame.LookVector * 5 - Vector3.new(0, 2.5, 0)
	trap.Parent = workspace

	-- little iron spikes
	for ix = -1, 1 do
		for iz = -1, 1 do
			local spike = Instance.new("Part")
			spike.Name = "Spike"
			spike.Size = Vector3.new(0.4, 1.1, 0.4)
			spike.Anchored = true
			spike.CanCollide = false
			spike.Material = Enum.Material.Metal
			spike.Color = Color3.fromRGB(90, 86, 80)
			spike.CFrame = trap.CFrame * CFrame.new(ix * 1.2, 0.7, iz * 1.2)
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Cone
			m.Parent = spike
			spike.Parent = trap
		end
	end

	trap.Touched:Connect(function(hit)
		local enemy = hit.Parent
		if not enemy or not CollectionService:HasTag(enemy, "Enemy") then return end
		if enemy:GetAttribute("TrapCooldown") then return end
		local hum = enemy:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		hum:TakeDamage(20)
		enemy:SetAttribute("TrapCooldown", true)
		task.delay(1, function()
			if enemy.Parent then enemy:SetAttribute("TrapCooldown", nil) end
		end)
	end)

	player:SetAttribute("Traps", player:GetAttribute("Traps") + 1)
	return true
end

craftEvent.OnServerEvent:Connect(function(player, recipeName)
	if typeof(recipeName) ~= "string" then return end
	local cost = RECIPES[recipeName]
	if not cost then return end

	for item, needed in pairs(cost) do
		if (player:GetAttribute(item) or 0) < needed then return end
	end

	if recipeName == "Repair" then
		if lighthouseHealth.Value >= MAX_LIGHTHOUSE then return end
		lighthouseHealth.Value = math.min(MAX_LIGHTHOUSE, lighthouseHealth.Value + 100)
	elseif recipeName == "SpikeTrap" then
		if player:GetAttribute("Traps") >= MAX_TRAPS then return end
		if not makeTrap(player) then return end
	end

	for item, needed in pairs(cost) do
		player:SetAttribute(item, player:GetAttribute(item) - needed)
	end
end)
