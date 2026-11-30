-- Builds the port: sea, quay, 8 wooden docks with barriers, a moored ship at each, anchors and lamps.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Hub" then return end
local UI = require(ReplicatedStorage:WaitForChild("UITheme"))

-- remove the Baseplate template's ground and spawn
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end
for _, inst in ipairs(workspace:GetChildren()) do
	if inst:IsA("SpawnLocation") then inst:Destroy() end
end

-- Mood: cold dusk, heavy fog
Lighting.ClockTime = 19
Lighting.Brightness = 1.2
Lighting.Ambient = Color3.fromRGB(34, 42, 50)
Lighting.OutdoorAmbient = Color3.fromRGB(52, 62, 72)
Lighting.FogColor = Color3.fromRGB(38, 52, 56)
Lighting.FogStart = 60
Lighting.FogEnd = 650

local atm = Instance.new("Atmosphere")
atm.Density = 0.55
atm.Offset = 0.1
atm.Color = Color3.fromRGB(110, 130, 128)
atm.Decay = Color3.fromRGB(40, 55, 58)
atm.Glare = 0
atm.Haze = 2.2
atm.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.45
bloom.Threshold = 1
bloom.Parent = Lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Saturation = -0.25
cc.Contrast = 0.2
cc.TintColor = Color3.fromRGB(205, 225, 220)
cc.Parent = Lighting

local WOOD = Color3.fromRGB(86, 62, 42)
local DARK_WOOD = Color3.fromRGB(52, 38, 28)
local IRON = Color3.fromRGB(60, 62, 62)
local STONE = Color3.fromRGB(70, 74, 76)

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

local hub = Instance.new("Folder")
hub.Name = "Hub"
hub.Parent = workspace

-- Sea (touching it sends you back to the quay) and seabed
local sea = mk(hub, "Sea", Vector3.new(2000, 1, 2000), CFrame.new(0, -1.5, 0), Color3.fromRGB(14, 36, 42), Enum.Material.Glass, { Transparency = 0.3, CanCollide = false })
mk(hub, "Seabed", Vector3.new(2000, 1, 2000), CFrame.new(0, -14, 0), Color3.fromRGB(24, 30, 30), Enum.Material.Sand)

local debounce = setmetatable({}, { __mode = "k" })
sea.Touched:Connect(function(hit)
	local char = hit.Parent
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and not debounce[char] then
		debounce[char] = true
		char:PivotTo(CFrame.new(0, 6, 8))
		task.delay(1, function()
			debounce[char] = nil
		end)
	end
end)

-- Quay
mk(hub, "Quay", Vector3.new(240, 3, 60), CFrame.new(0, 0.5, 0), STONE, Enum.Material.Cobblestone)

-- Spawn
local spawn = Instance.new("SpawnLocation")
spawn.Name = "HubSpawn"
spawn.Size = Vector3.new(14, 1, 14)
spawn.CFrame = CFrame.new(0, 2.5, 6)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Material = Enum.Material.WoodPlanks
spawn.Color = DARK_WOOD
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.Parent = hub

-- Lighthouse landmark at the back of the quay
mk(hub, "TowerBase", Vector3.new(50, 16, 16), CFrame.new(0, 27, 24) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(190, 190, 184), Enum.Material.Concrete, { Shape = Enum.PartType.Cylinder })
mk(hub, "TowerBand", Vector3.new(6, 16.4, 16.4), CFrame.new(0, 20, 24) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(110, 40, 36), Enum.Material.Concrete, { Shape = Enum.PartType.Cylinder })
mk(hub, "TowerBand2", Vector3.new(6, 16.4, 16.4), CFrame.new(0, 36, 24) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(110, 40, 36), Enum.Material.Concrete, { Shape = Enum.PartType.Cylinder })
mk(hub, "TowerRoof", Vector3.new(3, 14, 14), CFrame.new(0, 53.5, 24) * CFrame.Angles(0, 0, math.rad(90)), IRON, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
local towerLamp = mk(hub, "TowerLamp", Vector3.new(8, 9, 9), CFrame.new(0, 58, 24) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 214, 140), Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, CanCollide = false })
local towerLight = Instance.new("PointLight")
towerLight.Range = 90
towerLight.Brightness = 2
towerLight.Color = Color3.fromRGB(255, 200, 130)
towerLight.Parent = towerLamp

-- Rusted anchors lying on the quay
local function placeAnchor(x, z, yaw, lean, scale)
	local anchor = UI.BuildAnchorModel()
	anchor:ScaleTo(scale)
	anchor:PivotTo(CFrame.new(x, 2 + 4.6 * scale, z) * CFrame.Angles(0, math.rad(yaw), math.rad(lean)))
	anchor.Parent = hub
end
placeAnchor(-62, 16, 25, 12, 1.8)
placeAnchor(70, 14, -35, -10, 1.5)
placeAnchor(-20, 22, 80, 8, 1.1)

-- Crates and barrels
local rng = Random.new(11)
for i = 1, 16 do
	local x = rng:NextNumber(-108, 108)
	local z = rng:NextNumber(8, 26)
	if not (math.abs(x) < 14) then
		if i % 2 == 0 then
			local s = rng:NextNumber(2.5, 3.5)
			mk(hub, "Crate", Vector3.new(s, s, s), CFrame.new(x, 2 + s / 2, z) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), WOOD, Enum.Material.Wood)
		else
			mk(hub, "Barrel", Vector3.new(3.4, 2.6, 2.6), CFrame.new(x, 2 + 1.7, z) * CFrame.Angles(0, 0, math.rad(90)), DARK_WOOD, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
		end
	end
end

-- Docks
local docksFolder = Instance.new("Folder")
docksFolder.Name = "Docks"
local flickerLights = {}

for i = 1, Config.DOCK_COUNT do
	local x = (i - (Config.DOCK_COUNT + 1) / 2) * 30
	local dock = Instance.new("Model")
	dock.Name = "Dock" .. i
	dock:SetAttribute("DockId", i)

	-- pier and posts
	mk(dock, "Pier", Vector3.new(16, 1.5, 62), CFrame.new(x, 1.25, -61), WOOD, Enum.Material.WoodPlanks)
	for _, dx in ipairs({ -7, 7 }) do
		for _, z in ipairs({ -36, -60, -86 }) do
			mk(dock, "Post", Vector3.new(1.4, 12, 1.4), CFrame.new(x + dx, -3.5, z), DARK_WOOD, Enum.Material.Wood)
		end
	end

	-- the white square
	local pad = mk(dock, "Pad", Vector3.new(7, 0.3, 7), CFrame.new(x, 2.15, -36), Color3.fromRGB(240, 238, 230), Enum.Material.SmoothPlastic)
	local padLight = Instance.new("PointLight")
	padLight.Range = 12
	padLight.Brightness = 0.7
	padLight.Color = Color3.fromRGB(200, 230, 220)
	padLight.Parent = pad

	-- barriers around the lobby area (front, left, right, back)
	local barrier = { Transparency = 0.6, CanTouch = false }
	local teal = Color3.fromRGB(70, 130, 130)
	mk(dock, "BarrierFront", Vector3.new(16, 20, 1), CFrame.new(x, 12, -45), teal, Enum.Material.ForceField, barrier)
	mk(dock, "BarrierLeft", Vector3.new(1, 20, 46), CFrame.new(x - 8, 12, -68), teal, Enum.Material.ForceField, barrier)
	mk(dock, "BarrierRight", Vector3.new(1, 20, 46), CFrame.new(x + 8, 12, -68), teal, Enum.Material.ForceField, barrier)
	mk(dock, "BarrierBack", Vector3.new(16, 20, 1), CFrame.new(x, 12, -91), teal, Enum.Material.ForceField, barrier)

	-- teleport targets
	mk(dock, "LobbySpawn", Vector3.new(4, 1, 4), CFrame.new(x, 3, -68), WOOD, nil, { Transparency = 1, CanCollide = false, CanTouch = false })
	mk(dock, "ExitSpawn", Vector3.new(4, 1, 4), CFrame.new(x, 3, -24), WOOD, nil, { Transparency = 1, CanCollide = false, CanTouch = false })

	-- sign
	local post = mk(dock, "SignPost", Vector3.new(1, 1, 1), CFrame.new(x, 10, -37), WOOD, nil, { Transparency = 1, CanCollide = false, CanTouch = false })
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "SignGui"
	billboard.Size = UDim2.new(0, 240, 0, 84)
	billboard.MaxDistance = 90
	billboard.Parent = post
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundColor3 = Color3.fromRGB(14, 18, 18)
	label.BackgroundTransparency = 0.25
	label.TextColor3 = Color3.fromRGB(214, 180, 110)
	label.Font = UI.TitleFont
	label.TextScaled = true
	label.Text = "DOCK " .. i
	label.Parent = billboard
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(120, 96, 56)
	stroke.Thickness = 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = label

	-- lamp poles with hanging algae
	for _, dx in ipairs({ -7.5, 7.5 }) do
		mk(dock, "LampPole", Vector3.new(0.6, 9, 0.6), CFrame.new(x + dx, 6.5, -31.5), IRON, Enum.Material.Metal)
		local head = mk(dock, "LampHead", Vector3.new(1.6, 1.6, 1.6), CFrame.new(x + dx, 11.4, -31.5), Color3.fromRGB(255, 190, 110), Enum.Material.Neon, { Shape = Enum.PartType.Ball, CanCollide = false })
		local light = Instance.new("PointLight")
		light.Range = 26
		light.Brightness = 1.6
		light.Color = Color3.fromRGB(255, 170, 90)
		light.Parent = head
		table.insert(flickerLights, light)
		for s = 1, 3 do
			local len = 3 + s * 1.4
			mk(dock, "Algae", Vector3.new(0.3, len, 0.3), CFrame.new(x + dx + (s - 2) * 0.6, 10.6 - len / 2, -31.5 + ((s % 2) * 0.5 - 0.25)), Color3.fromRGB(28, 58, 40), Enum.Material.Fabric, { CanCollide = false, CanTouch = false })
		end
	end

	-- bollards (the heavy iron posts ships are tied to)
	for _, dx in ipairs({ -6.5, 6.5 }) do
		mk(dock, "Bollard", Vector3.new(2.6, 2, 2), CFrame.new(x + dx, 3.3, -29) * CFrame.Angles(0, 0, math.rad(90)), IRON, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	end

	-- moored ship behind the lobby area
	local ship = Instance.new("Model")
	ship.Name = "Ship"
	mk(ship, "Hull", Vector3.new(12, 6, 34), CFrame.new(x, 0.5, -112), DARK_WOOD, Enum.Material.Wood)
	mk(ship, "Deck", Vector3.new(10, 0.6, 30), CFrame.new(x, 3.7, -112), WOOD, Enum.Material.WoodPlanks)
	mk(ship, "Mast", Vector3.new(1, 24, 1), CFrame.new(x, 15, -112), DARK_WOOD, Enum.Material.Wood)
	mk(ship, "Sail", Vector3.new(11, 15, 0.4), CFrame.new(x, 17, -111), Color3.fromRGB(150, 142, 124), Enum.Material.Fabric, { Transparency = 0.1 })
	local lantern = mk(ship, "Lantern", Vector3.new(1.5, 1.5, 1.5), CFrame.new(x, 5, -127.5), Color3.fromRGB(255, 190, 110), Enum.Material.Neon, { Shape = Enum.PartType.Ball, CanCollide = false })
	local lanternLight = Instance.new("PointLight")
	lanternLight.Range = 22
	lanternLight.Color = Color3.fromRGB(255, 170, 90)
	lanternLight.Parent = lantern
	table.insert(flickerLights, lanternLight)
	ship.Parent = dock

	dock.Parent = docksFolder
end

docksFolder.Parent = workspace -- parented last so other scripts see complete docks

-- candle flicker
task.spawn(function()
	local random = Random.new()
	while true do
		for _, light in ipairs(flickerLights) do
			light.Brightness = 1.2 + random:NextNumber(0, 0.8)
		end
		task.wait(0.12)
	end
end)
