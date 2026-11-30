local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Stamina, attack and dodge roll (server-checked).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local attackEvent = ReplicatedStorage:WaitForChild("Attack")
local dodgeEvent = ReplicatedStorage:WaitForChild("Dodge")

local MAX_STAMINA = 100
local ATTACK_COST = 15
local DODGE_COST = 25
local ATTACK_DAMAGE = 15
local ATTACK_COOLDOWN = 0.6
local DODGE_COOLDOWN = 1
local IFRAME_TIME = 0.4
local REGEN_PER_SEC = 20
local REGEN_DELAY = 1

local state = {}

local function initPlayer(player)
	player:SetAttribute("Stamina", MAX_STAMINA)
	state[player] = { lastAttack = 0, lastDodge = 0, lastUse = 0 }
end

Players.PlayerAdded:Connect(initPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	initPlayer(p)
end

Players.PlayerRemoving:Connect(function(player)
	state[player] = nil
end)

local function spend(player, cost)
	local s = player:GetAttribute("Stamina") or 0
	if s < cost then return false end
	player:SetAttribute("Stamina", s - cost)
	state[player].lastUse = os.clock()
	return true
end

-- Stamina regen
task.spawn(function()
	while true do
		task.wait(0.1)
		for player, st in pairs(state) do
			if os.clock() - st.lastUse > REGEN_DELAY then
				local s = player:GetAttribute("Stamina") or 0
				if s < MAX_STAMINA then
					player:SetAttribute("Stamina", math.min(MAX_STAMINA, s + REGEN_PER_SEC * 0.1))
				end
			end
		end
	end
end)

-- Attack
attackEvent.OnServerEvent:Connect(function(player)
	local st = state[player]
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (st and root and hum and hum.Health > 0) then return end
	if os.clock() - st.lastAttack < ATTACK_COOLDOWN then return end
	if not spend(player, ATTACK_COST) then return end
	st.lastAttack = os.clock()

	local params = OverlapParams.new()
	params.FilterDescendantsInstances = { char }
	params.FilterType = Enum.RaycastFilterType.Exclude

	local box = root.CFrame * CFrame.new(0, 0, -4)
	local parts = workspace:GetPartBoundsInBox(box, Vector3.new(7, 5, 7), params)

	local hit = {}
	for _, part in ipairs(parts) do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and not hit[model] and CollectionService:HasTag(model, "Enemy") then
			hit[model] = true
			local eh = model:FindFirstChildOfClass("Humanoid")
			if eh and eh.Health > 0 then
				eh:TakeDamage(ATTACK_DAMAGE)
			end
		end
	end
end)

-- Dodge roll
dodgeEvent.OnServerEvent:Connect(function(player)
	local st = state[player]
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (st and root and hum and hum.Health > 0) then return end
	if os.clock() - st.lastDodge < DODGE_COOLDOWN then return end
	if not spend(player, DODGE_COST) then return end
	st.lastDodge = os.clock()

	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then dir = root.CFrame.LookVector end
	root.AssemblyLinearVelocity = dir.Unit * 70 + Vector3.new(0, 5, 0)

	-- brief invincibility
	local ff = Instance.new("ForceField")
	ff.Visible = false
	ff.Parent = char
	task.delay(IFRAME_TIME, function()
		ff:Destroy()
	end)
end)
