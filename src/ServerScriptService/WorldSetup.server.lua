local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Builds the island: sea, ground, rusted lighthouse, lamp, dock, resource nodes and all enemy models.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ModelBuilder = require(ReplicatedStorage:WaitForChild("ModelBuilder"))
local MythBuilder = require(ReplicatedStorage:WaitForChild("MythBuilder"))

-- clear template leftovers
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end
for _, inst in ipairs(workspace:GetChildren()) do
	if inst:IsA("SpawnLocation") then inst:Destroy() end
end

local IRON = Color3.fromRGB(60, 62, 62)
local WOOD = Color3.fromRGB(86, 62, 42)
local DARK_WOOD = Color3.fromRGB(52, 38, 28)

local function mk(parent, name, size, cframe, color, material, extra)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for key, value in pairs(extra) do
			p[key] = value
		end
	end
	p.Parent = parent
	return p
end

local world = Instance.new("Folder")
world.Name = "World"
world.Parent = workspace

-- sea and seabed
local sea = mk(world, "Sea", Vector3.new(2400, 1, 2400), CFrame.new(0, -1.5, 0), Color3.fromRGB(14, 36, 42), Enum.Material.Glass, { Transparency = 0.3, CanCollide = false })
mk(world, "Seabed", Vector3.new(2400, 1, 2400), CFrame.new(0, -14, 0), Color3.fromRGB(24, 30, 30), Enum.Material.Sand)
local debounce = setmetatable({}, { __mode = "k" })
sea.Touched:Connect(function(hit)
	local char = hit.Parent
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and not debounce[char] then
		debounce[char] = true
		char:PivotTo(CFrame.new(-20, 6, 30))
		task.delay(1, function()
			debounce[char] = nil
		end)
	end
end)

-- island and beach (flat cylinders)
local upright = CFrame.Angles(0, 0, math.rad(90))
mk(world, "IslandGround", Vector3.new(6, 380, 380), CFrame.new(0, -3, 0) * upright, Color3.fromRGB(58, 66, 54), Enum.Material.Ground, { Shape = Enum.PartType.Cylinder })
mk(world, "Beach", Vector3.new(4, 424, 424), CFrame.new(0, -3.4, 0) * upright, Color3.fromRGB(92, 88, 76), Enum.Material.Sand, { Shape = Enum.PartType.Cylinder })

-- shoreline rocks
local rng = Random.new(5)
for _ = 1, 28 do
	local a = rng:NextNumber(0, math.pi * 2)
	local r = rng:NextNumber(176, 198)
	ModelBuilder.Rock(CFrame.new(math.cos(a) * r, 0, math.sin(a) * r) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), rng:NextNumber(6, 14)).Parent = world
end

-- spawn point
local spawn = Instance.new("SpawnLocation")
spawn.Name = "IslandSpawn"
spawn.Size = Vector3.new(8, 1, 8)
spawn.CFrame = CFrame.new(-20, 0.5, 30)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Material = Enum.Material.WoodPlanks
spawn.Color = DARK_WOOD
spawn.Parent = world

-- the lighthouse: the Part named "Lighthouse" is the tower (enemies attack it, it holds the Health value)
local lighthouse = mk(workspace, "Lighthouse", Vector3.new(60, 14, 14), CFrame.new(0, 30, 0) * upright, Color3.fromRGB(205, 205, 198), Enum.Material.Concrete, { Shape = Enum.PartType.Cylinder })
local hp = Instance.new("NumberValue")
hp.Name = "Health"
hp.Value = 1000
hp.Parent = lighthouse
ModelBuilder.DecorateLighthouse(lighthouse).Parent = world

-- the lamp: walk up and hold the prompt to operate the beam
local post = mk(world, "LampPost", Vector3.new(1, 6, 1), CFrame.new(0, 3, 18), IRON, Enum.Material.Metal)
local lamp = mk(workspace, "Lamp", Vector3.new(4, 4, 6), CFrame.new(0, 8, 18), Color3.fromRGB(255, 220, 130), Enum.Material.Neon, { CanCollide = false })
local spot = Instance.new("SpotLight")
spot.Range = 60
spot.Angle = 60
spot.Brightness = 5
spot.Parent = lamp
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Operate Light"
prompt.MaxActivationDistance = 12
prompt.Parent = lamp

-- enemy spawn points
local spawns = Instance.new("Folder")
spawns.Name = "Spawns"
for i, pos in ipairs({ Vector3.new(90, 3, 90), Vector3.new(-90, 3, 90), Vector3.new(90, 3, -90), Vector3.new(-90, 3, -90) }) do
	mk(spawns, "Spawn" .. i, Vector3.new(6, 1, 6), CFrame.new(pos), WOOD, nil, { Transparency = 1, CanCollide = false })
end
spawns.Parent = workspace

-- ship path (keep within 400 studs of the lamp)
local path = Instance.new("Folder")
path.Name = "ShipPath"
mk(path, "Start", Vector3.new(4, 1, 4), CFrame.new(-250, 3, -250), WOOD, nil, { Transparency = 1, CanCollide = false })
mk(path, "End", Vector3.new(4, 1, 4), CFrame.new(250, 3, -250), WOOD, nil, { Transparency = 1, CanCollide = false })
path.Parent = workspace

-- rescue dock on the south shore
local dock = mk(workspace, "Dock", Vector3.new(20, 2, 24), CFrame.new(0, 1, 180), WOOD, Enum.Material.WoodPlanks)
for _, dx in ipairs({ -9, 9 }) do
	for _, dz in ipairs({ 170, 180, 190 }) do
		mk(world, "DockPost", Vector3.new(1.4, 12, 1.4), CFrame.new(dx, -3.5, dz), DARK_WOOD, Enum.Material.Wood)
	end
	mk(world, "DockBollard", Vector3.new(2.6, 2, 2), CFrame.new(dx, 3, 191) * CFrame.Angles(0, 0, math.rad(90)), IRON, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
end
local dockLamp = mk(world, "DockLamp", Vector3.new(1.6, 1.6, 1.6), CFrame.new(0, 9, 190), Color3.fromRGB(255, 190, 110), Enum.Material.Neon, { Shape = Enum.PartType.Ball, CanCollide = false })
mk(world, "DockLampPole", Vector3.new(0.5, 8, 0.5), CFrame.new(0, 5, 190), IRON, Enum.Material.Metal)
local dockLight = Instance.new("PointLight")
dockLight.Range = 40
dockLight.Color = Color3.fromRGB(255, 170, 90)
dockLight.Parent = dockLamp

-- enemy templates: every enemy type, the seven ordinary bosses, and the ten legends
local creature = ModelBuilder.SeaCreature()
creature.Parent = ServerStorage

local enemies = Instance.new("Folder")
enemies.Name = "Enemies"
for _, kind in ipairs(MythBuilder.EnemyKinds) do
	local model = MythBuilder.Enemy(kind)
	model.Name = kind
	model.Parent = enemies
end
enemies.Parent = ServerStorage

local bosses = Instance.new("Folder")
bosses.Name = "Bosses"
for tier = 1, 7 do
	ModelBuilder.Boss(tier).Parent = bosses
end
for id in pairs(MythBuilder.BossBuilders) do
	MythBuilder.Boss(id).Parent = bosses
end
bosses.Parent = ServerStorage

-- resource nodes
local resources = Instance.new("Folder")
resources.Name = "Resources"
resources.Parent = world

local function clear(x, z)
	for _, s in ipairs({ { 90, 90 }, { -90, 90 }, { 90, -90 }, { -90, -90 } }) do
		if math.sqrt((x - s[1]) ^ 2 + (z - s[2]) ^ 2) < 20 then return false end
	end
	if math.sqrt(x ^ 2 + (z - 18) ^ 2) < 16 then return false end
	if math.sqrt(x ^ 2 + (z - 180) ^ 2) < 32 then return false end
	if math.sqrt((x + 20) ^ 2 + (z - 30) ^ 2) < 10 then return false end
	return true
end

local function scatter(builder, count, minR, maxR)
	local placed, tries = 0, 0
	while placed < count and tries < count * 30 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(minR, maxR)
		local x, z = math.cos(a) * r, math.sin(a) * r
		if clear(x, z) then
			local model = builder(CFrame.new(x, 0, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), rng:NextInteger(1, 9999))
			model.Parent = resources
			placed += 1
		end
	end
end
scatter(ModelBuilder.Tree, 22, 30, 165)
scatter(ModelBuilder.ScrapPile, 12, 30, 170)
scatter(ModelBuilder.BerryBush, 12, 30, 165)
