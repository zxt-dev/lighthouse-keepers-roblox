local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Stamina, weapon attacks and dodge roll. Damage comes from your weapon and your race.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Weapons = require(ReplicatedStorage:WaitForChild("Weapons"))
local Races = require(ReplicatedStorage:WaitForChild("Races"))

local attackEvent = ReplicatedStorage:WaitForChild("Attack")
local dodgeEvent = ReplicatedStorage:WaitForChild("Dodge")

local MAX_STAMINA = 100
local ATTACK_COST = 15
local DODGE_COST = 25
local BASE_DAMAGE = 15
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

local function statsOf(player)
	return Races.StatsFor(player:GetAttribute("Race"))
end

local function weaponOf(player)
	return Weapons.Get(player:GetAttribute("Weapon")) or Weapons.Get("rusty_cutlass")
end

local function spend(player, cost)
	local s = player:GetAttribute("Stamina") or 0
	if s < cost then return false end
	player:SetAttribute("Stamina", s - cost)
	state[player].lastUse = os.clock()
	return true
end

-- stamina regen
task.spawn(function()
	while true do
		task.wait(0.1)
		for player, st in pairs(state) do
			if os.clock() - st.lastUse > REGEN_DELAY then
				local s = player:GetAttribute("Stamina") or 0
				if s < MAX_STAMINA then
					local rate = REGEN_PER_SEC * (1 + statsOf(player).staminaRegen)
					player:SetAttribute("Stamina", math.min(MAX_STAMINA, s + rate * 0.1))
				end
			end
		end
	end
end)

local function dot(enemyHum, damage, ticks, interval)
	task.spawn(function()
		for _ = 1, ticks do
			task.wait(interval)
			if enemyHum.Parent and enemyHum.Health > 0 then
				enemyHum:TakeDamage(damage)
			end
		end
	end)
end

local function applyPassives(player, hum, weapon, enemy, enemyHum, damage)
	if Weapons.HasPassive(weapon, "lifesteal") then
		hum.Health = math.min(hum.MaxHealth, hum.Health + damage * 0.06)
	end
	if Weapons.HasPassive(weapon, "burn") then
		dot(enemyHum, damage * 0.12, 4, 1)
	end
	if Weapons.HasPassive(weapon, "bleed") then
		dot(enemyHum, damage * 0.08, 5, 0.8)
	end
	if Weapons.HasPassive(weapon, "stun") and not enemy:GetAttribute("Boss") and math.random() < 0.18 then
		local old = enemyHum.WalkSpeed
		if old > 0 then
			enemyHum.WalkSpeed = 0
			task.delay(1, function()
				if enemyHum.Parent then
					enemyHum.WalkSpeed = old
				end
			end)
		end
	end
	if Weapons.HasPassive(weapon, "thunder") and math.random() < 0.3 then
		local root = enemy:FindFirstChild("HumanoidRootPart")
		local struck = 0
		for _, other in ipairs(CollectionService:GetTagged("Enemy")) do
			if other ~= enemy and struck < 2 then
				local oh = other:FindFirstChildOfClass("Humanoid")
				local orr = other:FindFirstChild("HumanoidRootPart")
				if oh and orr and root and oh.Health > 0 and (orr.Position - root.Position).Magnitude < 20 then
					oh:TakeDamage(damage * 0.25)
					struck += 1
				end
			end
		end
	end
end

attackEvent.OnServerEvent:Connect(function(player)
	local st = state[player]
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (st and root and hum and hum.Health > 0) then return end

	local weapon = weaponOf(player)
	local stats = statsOf(player)
	if os.clock() - st.lastAttack < weapon.cooldown then return end
	if not spend(player, ATTACK_COST * weapon.stamina) then return end
	st.lastAttack = os.clock()

	local missing = 1 - hum.Health / math.max(hum.MaxHealth, 1)
	local damage = BASE_DAMAGE * weapon.damage * (1 + stats.damage + stats.rage * missing)

	local reach = 4 + (weapon.range or 0) + stats.range
	local length = 6 + reach
	local width = Weapons.HasPassive(weapon, "cleave") and 11 or 7

	local params = OverlapParams.new()
	params.FilterDescendantsInstances = { char }
	params.FilterType = Enum.RaycastFilterType.Exclude

	local box = root.CFrame * CFrame.new(0, 0, -(length / 2 + 0.5))
	local parts = workspace:GetPartBoundsInBox(box, Vector3.new(width, 6, length), params)

	local hit = {}
	for _, part in ipairs(parts) do
		local model = part:FindFirstAncestorOfClass("Model")
		while model and not CollectionService:HasTag(model, "Enemy") do
			model = model:FindFirstAncestorOfClass("Model")
		end
		if model and not hit[model] then
			hit[model] = true
			local eh = model:FindFirstChildOfClass("Humanoid")
			if eh and eh.Health > 0 then
				eh:TakeDamage(damage)
				applyPassives(player, hum, weapon, model, eh, damage)
			end
		end
	end
end)

dodgeEvent.OnServerEvent:Connect(function(player)
	local st = state[player]
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (st and root and hum and hum.Health > 0) then return end
	if os.clock() - st.lastDodge < DODGE_COOLDOWN then return end

	local stats = statsOf(player)
	if not spend(player, DODGE_COST * (1 - stats.dodgeCost)) then return end
	st.lastDodge = os.clock()

	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then dir = root.CFrame.LookVector end
	root.AssemblyLinearVelocity = dir.Unit * 70 + Vector3.new(0, 5, 0)

	local ff = Instance.new("ForceField")
	ff.Visible = false
	ff.Parent = char
	task.delay(IFRAME_TIME * (1 + stats.iframe), function()
		ff:Destroy()
	end)
end)
