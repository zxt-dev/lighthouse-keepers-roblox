local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Creates placeholder objects if you haven't made them yet.
-- Replace them with real models later (keep the same names).
local ServerStorage = game:GetService("ServerStorage")

local function makePart(name, size, position, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Anchored = true
	if color then p.Color = color end
	return p
end

-- Lighthouse
if not workspace:FindFirstChild("Lighthouse") then
	local lh = makePart("Lighthouse", Vector3.new(14, 60, 14), Vector3.new(0, 30, 0), Color3.fromRGB(150, 150, 150))
	local hp = Instance.new("NumberValue")
	hp.Name = "Health"
	hp.Value = 1000
	hp.Parent = lh
	lh.Parent = workspace
end

-- Lamp (placed low so players can reach the prompt; move it where you like)
if not workspace:FindFirstChild("Lamp") then
	local lamp = makePart("Lamp", Vector3.new(4, 4, 6), Vector3.new(0, 6, 14), Color3.fromRGB(255, 220, 130))
	lamp.Material = Enum.Material.Neon

	local light = Instance.new("SpotLight")
	light.Range = 60
	light.Angle = 60
	light.Brightness = 5
	light.Parent = lamp

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Operate Light"
	prompt.MaxActivationDistance = 12
	prompt.Parent = lamp

	lamp.Parent = workspace
end

-- Enemy spawn points
if not workspace:FindFirstChild("Spawns") then
	local folder = Instance.new("Folder")
	folder.Name = "Spawns"
	local spots = { Vector3.new(80, 3, 80), Vector3.new(-80, 3, 80), Vector3.new(80, 3, -80), Vector3.new(-80, 3, -80) }
	for i, pos in ipairs(spots) do
		local s = makePart("Spawn" .. i, Vector3.new(6, 1, 6), pos)
		s.Transparency = 1
		s.CanCollide = false
		s.Parent = folder
	end
	folder.Parent = workspace
end

-- Ship path (keep within 400 studs of the lamp)
if not workspace:FindFirstChild("ShipPath") then
	local folder = Instance.new("Folder")
	folder.Name = "ShipPath"
	for name, pos in pairs({ Start = Vector3.new(-250, 3, -250), End = Vector3.new(250, 3, -250) }) do
		local s = makePart(name, Vector3.new(4, 1, 4), pos)
		s.Transparency = 1
		s.CanCollide = false
		s.Parent = folder
	end
	folder.Parent = workspace
end

-- Rescue dock
if not workspace:FindFirstChild("Dock") then
	local dock = makePart("Dock", Vector3.new(20, 2, 20), Vector3.new(60, 1, 60), Color3.fromRGB(110, 80, 50))
	dock.Material = Enum.Material.Wood
	dock.Parent = workspace
end

-- Placeholder enemy (simple rig; replace with your own model)
if not ServerStorage:FindFirstChild("SeaCreature") then
	local model = Instance.new("Model")
	model.Name = "SeaCreature"

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Transparency = 1
	root.Parent = model

	local torso = Instance.new("Part")
	torso.Name = "Torso"
	torso.Size = Vector3.new(3, 4, 2)
	torso.Color = Color3.fromRGB(30, 70, 60)
	torso.Material = Enum.Material.Slate
	torso.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(2, 1.5, 1.5)
	head.Position = Vector3.new(0, 3, 0)
	head.Color = Color3.fromRGB(20, 50, 45)
	head.Parent = model

	for _, p in ipairs({ torso, head }) do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = p
		weld.Parent = root
	end

	local hum = Instance.new("Humanoid")
	hum.HipHeight = 2.5
	hum.WalkSpeed = 12
	hum.Parent = model

	model.PrimaryPart = root
	model.Parent = ServerStorage
end
