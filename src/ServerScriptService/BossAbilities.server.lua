local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Special attacks for bosses (every 10th day).
-- Slam: red circle on the ground, dodge roll out of it.
-- Summon: calls minions.  Rush: speed burst.  Fog: heavy fog cuts visibility.
-- Under 30% health a boss becomes enraged: faster and uses abilities more often.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local minionEvent = ServerStorage:WaitForChild("SpawnMinions")

-- Which abilities each boss tier uses (tier = day / 10)
local ABILITIES_BY_TIER = {
	[1] = { "Slam" },
	[2] = { "Slam", "Summon" },
	[3] = { "Slam", "Rush" },
	[4] = { "Summon", "Fog" },
	[5] = { "Slam", "Rush", "Summon" },
	[6] = { "Slam", "Fog", "Rush" },
	[7] = { "Summon", "Rush", "Fog" },
	[8] = { "Slam", "Summon", "Fog", "Rush" },
	[9] = { "Slam", "Summon", "Fog", "Rush" },
	[10] = { "Slam", "Summon", "Fog", "Rush" },
}

local fogActive = false

local function notice(text)
	workspace:SetAttribute("Notice", text)
	task.delay(5, function()
		if workspace:GetAttribute("Notice") == text then
			workspace:SetAttribute("Notice", "")
		end
	end)
end

local function playersNear(position, radius)
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health > 0 and (r.Position - position).Magnitude <= radius then
			table.insert(list, h)
		end
	end
	return list
end

local function nearestPlayerRoot(position)
	local best, bestDist = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health > 0 then
			local d = (r.Position - position).Magnitude
			if d < bestDist then
				best, bestDist = r, d
			end
		end
	end
	return best
end

local function groundPosition(position, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { ignore }
	local result = workspace:Raycast(position + Vector3.new(0, 5, 0), Vector3.new(0, -200, 0), params)
	return result and result.Position or position
end

-- Red circle that damages everyone inside after a short delay
local function telegraph(center, radius, delay, damage)
	local zone = Instance.new("Part")
	zone.Shape = Enum.PartType.Cylinder
	zone.Size = Vector3.new(0.4, radius * 2, radius * 2)
	zone.CFrame = CFrame.new(center + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90))
	zone.Anchored = true
	zone.CanCollide = false
	zone.Material = Enum.Material.Neon
	zone.Color = Color3.fromRGB(200, 30, 30)
	zone.Transparency = 0.6
	zone.Parent = workspace

	task.wait(delay)
	for _, h in ipairs(playersNear(center, radius)) do
		h:TakeDamage(damage)
	end
	zone.Color = Color3.fromRGB(255, 255, 255)
	TweenService:Create(zone, TweenInfo.new(0.4), { Transparency = 1 }):Play()
	task.delay(0.5, function()
		zone:Destroy()
	end)
end

local ABILITY = {}

function ABILITY.Slam(boss, hum, root, tier, damage)
	notice("The boss raises its fists! Dodge!")
	local center = groundPosition(root.Position, boss)
	telegraph(center, 16 + tier, 1.6, damage)
end

function ABILITY.Summon(boss, hum, root, tier, damage)
	notice("The boss calls its minions!")
	minionEvent:Fire(3 + tier)
end

function ABILITY.Rush(boss, hum, root, tier, damage)
	local target = nearestPlayerRoot(root.Position)
	if not target then return end
	notice("The boss charges!")
	local base = boss:GetAttribute("BaseSpeed") or 16
	hum.WalkSpeed = base * 2.8
	hum:MoveTo(target.Position)
	task.wait(1.8)
	if hum.Parent then hum.WalkSpeed = base end
	if root.Parent then
		for _, h in ipairs(playersNear(root.Position, 10)) do
			h:TakeDamage(damage * 1.5)
		end
	end
end

function ABILITY.Fog(boss, hum, root, tier, damage)
	if fogActive then return end
	fogActive = true
	notice("A thick fog rolls in!")
	local original = Lighting.FogEnd
	TweenService:Create(Lighting, TweenInfo.new(2), { FogEnd = 90 }):Play()
	task.wait(10)
	TweenService:Create(Lighting, TweenInfo.new(3), { FogEnd = original }):Play()
	task.wait(3)
	fogActive = false
end

local function runBoss(boss)
	local hum = boss:FindFirstChildOfClass("Humanoid")
	local root = boss:FindFirstChild("HumanoidRootPart")
	if not (hum and root) then return end

	local day = workspace:GetAttribute("Night") or 10
	local tier = math.clamp(math.floor(day / 10), 1, 10)
	local abilities = ABILITIES_BY_TIER[tier]
	local damage = 20 + tier * 4
	boss:SetAttribute("BaseSpeed", hum.WalkSpeed)

	task.wait(4)
	while hum.Health > 0 and boss.Parent do
		local enraged = hum.Health < hum.MaxHealth * 0.3
		if enraged and not boss:GetAttribute("Enraged") then
			boss:SetAttribute("Enraged", true)
			boss:SetAttribute("BaseSpeed", (boss:GetAttribute("BaseSpeed") or 16) * 1.3)
			hum.WalkSpeed = boss:GetAttribute("BaseSpeed")
			notice("The boss is enraged!")
		end

		local cooldown = math.max(3, 9 - tier * 0.4)
		if enraged then cooldown *= 0.6 end
		task.wait(cooldown)
		if hum.Health <= 0 or not boss.Parent then break end

		local pick = abilities[math.random(#abilities)]
		ABILITY[pick](boss, hum, root, tier, damage)
	end
end

CollectionService:GetInstanceAddedSignal("Enemy"):Connect(function(enemy)
	if enemy:GetAttribute("Boss") then
		task.spawn(runBoss, enemy)
	end
end)
