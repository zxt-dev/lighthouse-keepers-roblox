-- ModelBuilder: every model in the game is built from Parts in code.
-- No Blender, no PC and no asset uploads needed.
-- Make a ModuleScript in ReplicatedStorage named "ModelBuilder" and paste this in.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local UI = require(ReplicatedStorage:WaitForChild("UITheme"))

local M = {}

local STEEL = Color3.fromRGB(74, 72, 68)
local RUST = Color3.fromRGB(110, 70, 46)
local WOOD = Color3.fromRGB(86, 62, 42)
local DARK_WOOD = Color3.fromRGB(52, 38, 28)
local ALGAE = Color3.fromRGB(32, 62, 44)
local BONE = Color3.fromRGB(196, 188, 164)
local SLATE = Enum.Material.Slate

local function newPart(parent, name, size, color, material, props)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.Massless = true
	if props then
		for key, value in pairs(props) do
			p[key] = value
		end
	end
	p.Parent = parent
	return p
end

local function mesh(part, meshType)
	local m = Instance.new("SpecialMesh")
	m.MeshType = meshType
	m.Parent = part
	return m
end

local function joint(kind, p0, p1, c0, c1, name)
	local j = Instance.new(kind)
	j.Name = name or kind
	j.Part0 = p0
	j.Part1 = p1
	j.C0 = c0 or CFrame.new()
	j.C1 = c1 or CFrame.new()
	j.Parent = p0
	return j
end

local function attach(base, p, offset)
	return joint("Weld", base, p, offset, nil, "Decor")
end

local function light(parent, range, brightness, color)
	local l = Instance.new("PointLight")
	l.Range = range
	l.Brightness = brightness
	l.Color = color
	l.Parent = parent
	return l
end

-- =====================================================================
-- Sea creature (R6 style rig so Humanoid, MoveTo and animation joints work)
-- =====================================================================
function M.SeaCreature(opts)
	opts = opts or {}
	local skin = opts.Skin or Color3.fromRGB(58, 82, 80)
	local cloth = Color3.fromRGB(24, 30, 30)
	local glow = opts.Glow or Color3.fromRGB(190, 240, 225)
	local rng = Random.new(opts.Seed or 7)

	local model = Instance.new("Model")
	model.Name = opts.Name or "SeaCreature"

	local hrp = newPart(model, "HumanoidRootPart", Vector3.new(2.4, 2.6, 1.4), skin, nil, { Transparency = 1, CanCollide = true, Massless = false })
	local torso = newPart(model, "Torso", Vector3.new(2.4, 2.6, 1.4), skin, SLATE)
	local head = newPart(model, "Head", Vector3.new(1.5, 1.6, 1.5), skin, SLATE)
	local armL = newPart(model, "Left Arm", Vector3.new(0.9, 3.4, 0.9), skin, SLATE)
	local armR = newPart(model, "Right Arm", Vector3.new(0.9, 3.4, 0.9), skin, SLATE)
	local legL = newPart(model, "Left Leg", Vector3.new(1.1, 2.8, 1.1), cloth, Enum.Material.Fabric)
	local legR = newPart(model, "Right Leg", Vector3.new(1.1, 2.8, 1.1), cloth, Enum.Material.Fabric)

	-- joints (the client animator moves these)
	joint("Motor6D", hrp, torso, CFrame.Angles(math.rad(-14), 0, 0), nil, "RootJoint")
	joint("Motor6D", torso, head, CFrame.new(0, 1.3, 0.15) * CFrame.Angles(math.rad(-12), 0, 0), CFrame.new(0, -0.8, 0), "Neck")
	joint("Motor6D", torso, armL, CFrame.new(-1.65, 1.15, 0) * CFrame.Angles(0, 0, math.rad(6)), CFrame.new(0, 1.7, 0), "Left Shoulder")
	joint("Motor6D", torso, armR, CFrame.new(1.65, 1.15, 0) * CFrame.Angles(0, 0, math.rad(-6)), CFrame.new(0, 1.7, 0), "Right Shoulder")
	joint("Motor6D", torso, legL, CFrame.new(-0.6, -1.3, 0), CFrame.new(0, 1.4, 0), "Left Hip")
	joint("Motor6D", torso, legR, CFrame.new(0.6, -1.3, 0), CFrame.new(0, 1.4, 0), "Right Hip")

	-- ragged cloak and waist tatters
	local cloak = newPart(model, "Cloak", Vector3.new(2.9, 3.6, 0.16), cloth, Enum.Material.Fabric)
	attach(torso, cloak, CFrame.new(0, -0.5, 0.82) * CFrame.Angles(math.rad(8), 0, 0))
	for i = 1, 7 do
		local a = (i / 7) * math.pi * 2
		local len = 1.8 + (i % 3) * 0.5
		local strip = newPart(model, "Tatter", Vector3.new(0.5, len, 0.1), cloth, Enum.Material.Fabric)
		attach(torso, strip, CFrame.new(math.cos(a) * 1.2, -1.1 - len / 2, math.sin(a) * 0.7) * CFrame.Angles(0, -a + math.pi / 2, 0))
	end

	-- barnacles
	for _ = 1, 14 do
		local s = rng:NextNumber(0.25, 0.55)
		local b = newPart(model, "Barnacle", Vector3.new(s, s, s), Color3.fromRGB(150, 156, 150), SLATE, { Shape = Enum.PartType.Ball })
		local target = ({ torso, torso, armL, armR })[rng:NextInteger(1, 4)]
		local size = target.Size
		attach(target, b, CFrame.new(rng:NextNumber(-0.5, 0.5) * size.X, rng:NextNumber(-0.5, 0.5) * size.Y, (rng:NextInteger(0, 1) == 0 and -0.5 or 0.5) * size.Z))
	end

	-- hanging seaweed
	for _ = 1, 9 do
		local len = rng:NextNumber(1.6, 3.2)
		local strand = newPart(model, "Seaweed", Vector3.new(0.14, len, 0.14), ALGAE, Enum.Material.Fabric)
		local target = ({ torso, head, armL, armR })[rng:NextInteger(1, 4)]
		local size = target.Size
		attach(target, strand, CFrame.new(rng:NextNumber(-0.5, 0.5) * size.X, rng:NextNumber(-0.2, 0.5) * size.Y - len / 2, (rng:NextInteger(0, 1) == 0 and -0.55 or 0.55) * size.Z))
	end

	-- rusted chains across the chest
	for _, tilt in ipairs({ 32, -32 }) do
		local chain = newPart(model, "Chain", Vector3.new(3.1, 0.26, 0.26), RUST, Enum.Material.Metal)
		attach(torso, chain, CFrame.new(0, 0.2, -0.78) * CFrame.Angles(0, 0, math.rad(tilt)))
	end
	local lock = newPart(model, "Padlock", Vector3.new(0.5, 0.6, 0.3), STEEL, Enum.Material.Metal)
	attach(torso, lock, CFrame.new(0, 0.2, -0.95))

	-- eyes and mouth
	for _, side in ipairs({ -1, 1 }) do
		local eye = newPart(model, "Eye", Vector3.new(0.3, 0.14, 0.1), glow, Enum.Material.Neon)
		attach(head, eye, CFrame.new(side * 0.4, 0.2, -0.76))
		if side == -1 then
			light(eye, 8, 1.4, glow)
		end
	end
	local mouth = newPart(model, "Mouth", Vector3.new(0.9, 0.18, 0.1), Color3.fromRGB(8, 10, 10))
	attach(head, mouth, CFrame.new(0, -0.35, -0.76))

	-- claws
	for _, arm in ipairs({ armL, armR }) do
		for k = -1, 1 do
			local claw = newPart(model, "Claw", Vector3.new(0.18, 0.85, 0.18), BONE, SLATE)
			mesh(claw, Enum.MeshType.Cone)
			attach(arm, claw, CFrame.new(k * 0.25, -2.1, -0.1) * CFrame.Angles(math.rad(180), 0, 0))
		end
	end

	local hum = Instance.new("Humanoid")
	hum.RigType = Enum.HumanoidRigType.R6
	hum.WalkSpeed = opts.WalkSpeed or 12
	hum.BreakJointsOnDeath = false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.Parent = model

	model.PrimaryPart = hrp
	if opts.Scale and opts.Scale ~= 1 then
		model:ScaleTo(opts.Scale)
	end
	return model
end

-- =====================================================================
-- Bosses: one per tier (day 10, 20 ... 100), each bigger and stranger
-- =====================================================================
function M.Boss(tier)
	tier = math.clamp(tier, 1, 10)
	local t = (tier - 1) / 9
	local glow = Color3.fromRGB(190, 240, 225):Lerp(Color3.fromRGB(255, 70, 50), t)
	local skin = Color3.fromRGB(58, 82, 80):Lerp(Color3.fromRGB(40, 48, 58), t)
	local gold = Color3.fromRGB(190, 150, 70)

	local model = M.SeaCreature({ Name = "Boss_" .. tier * 10, Skin = skin, Glow = glow, Seed = tier * 13, WalkSpeed = 13 })
	local torso = model.Torso
	local head = model.Head
	local armR = model["Right Arm"]

	if tier >= 2 then -- horns
		for _, s in ipairs({ -1, 1 }) do
			local horn = newPart(model, "Horn", Vector3.new(0.4, 1.8, 0.4), BONE, SLATE)
			mesh(horn, Enum.MeshType.Cone)
			attach(head, horn, CFrame.new(s * 0.55, 1.1, 0.1) * CFrame.Angles(0, 0, math.rad(-s * 28)))
		end
	end

	if tier >= 3 then -- tentacles from the back
		local count = 2 * math.floor(tier / 3)
		for i = 1, count do
			local side = (i % 2 == 0) and 1 or -1
			local row = math.ceil(i / 2)
			local prev = torso
			local prevLen = 0
			for j = 1, 4 do
				local len = 2.2 - j * 0.3
				local w = 0.55 - j * 0.07
				local seg = newPart(model, "TentacleSeg", Vector3.new(w, len, w), ALGAE, SLATE)
				local c0
				if j == 1 then
					c0 = CFrame.new(side * (0.5 + row * 0.35), 0.9 - row * 0.5, 0.8) * CFrame.Angles(math.rad(-35), 0, math.rad(-side * 25))
				else
					c0 = CFrame.new(0, -prevLen / 2, 0)
				end
				joint("Motor6D", prev, seg, c0, CFrame.new(0, len / 2, 0), "Tentacle" .. i .. "_" .. j)
				prev = seg
				prevLen = len
			end
		end
	end

	if tier >= 4 then -- carries a giant anchor
		local anchor = UI.BuildAnchorModel()
		anchor:ScaleTo(0.5)
		local shank = anchor.PrimaryPart
		local parts = {}
		for _, p in ipairs(anchor:GetChildren()) do
			if p:IsA("BasePart") then
				p.Anchored = false
				p.CanCollide = false
				p.Massless = true
				table.insert(parts, p)
			end
		end
		local shankCF = shank.CFrame
		for _, p in ipairs(parts) do
			if p ~= shank then
				joint("Weld", shank, p, shankCF:ToObjectSpace(p.CFrame), nil, "AnchorPart")
			end
		end
		joint("Weld", armR, shank, CFrame.new(0, -1.7, -1.2) * shankCF, nil, "AnchorGrip")
		for _, p in ipairs(parts) do
			p.Parent = model
		end
		anchor:Destroy()
	end

	if tier >= 5 then -- glowing runes on the chest
		for i = 1, 3 do
			local rune = newPart(model, "Rune", Vector3.new(1.4 - i * 0.25, 0.1, 0.06), glow, Enum.Material.Neon)
			attach(torso, rune, CFrame.new(0, 1.0 - i * 0.55, -0.74))
		end
	end

	if tier >= 7 then -- floating lantern and halo
		local lamp = newPart(model, "HaloLamp", Vector3.new(0.9, 0.9, 0.9), glow, Enum.Material.Neon, { Shape = Enum.PartType.Ball })
		attach(head, lamp, CFrame.new(0, 2.7, 0))
		light(lamp, 24, 2, glow)
		local ring = newPart(model, "Halo", Vector3.new(0.1, 2.6, 2.6), glow, Enum.Material.Neon, { Shape = Enum.PartType.Cylinder })
		attach(head, ring, CFrame.new(0, 1.9, 0) * CFrame.Angles(0, 0, math.rad(90)))
	end

	if tier == 10 then -- crown
		for i = 1, 8 do
			local a = (i / 8) * math.pi * 2
			local spike = newPart(model, "Crown", Vector3.new(0.3, 1.1, 0.3), gold, Enum.Material.Metal)
			mesh(spike, Enum.MeshType.Cone)
			attach(head, spike, CFrame.new(math.cos(a) * 0.7, 1.15, math.sin(a) * 0.7))
		end
	end

	model:ScaleTo(2.1 + tier * 0.14)
	return model
end

-- =====================================================================
-- Ships (bow points to -Z). Anchored, so tween with PivotTo.
-- =====================================================================
function M.Ship()
	local model = Instance.new("Model")
	model.Name = "Ship"

	local function p(name, size, cf, color, material, props)
		local part = newPart(model, name, size, color, material, props)
		part.Anchored = true
		part.CFrame = cf
		return part
	end
	local function rope(a, b)
		local mid = (a + b) / 2
		return p("Rope", Vector3.new((b - a).Magnitude, 0.12, 0.12), CFrame.lookAt(mid, b) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(70, 58, 44), Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder })
	end

	local hull = p("Hull", Vector3.new(12, 5, 28), CFrame.new(0, 0, 0), DARK_WOOD, Enum.Material.Wood)
	model.PrimaryPart = hull
	p("Bow", Vector3.new(8.5, 5, 8.5), CFrame.new(0, 0, -14) * CFrame.Angles(0, math.rad(45), 0), DARK_WOOD, Enum.Material.Wood)
	p("Deck", Vector3.new(11, 0.4, 28), CFrame.new(0, 2.7, 0), WOOD, Enum.Material.WoodPlanks)
	p("BowDeck", Vector3.new(7.7, 0.4, 7.7), CFrame.new(0, 2.7, -14) * CFrame.Angles(0, math.rad(45), 0), WOOD, Enum.Material.WoodPlanks)

	for _, side in ipairs({ -1, 1 }) do
		p("Rail", Vector3.new(0.3, 1.2, 27), CFrame.new(side * 5.8, 3.5, 0), DARK_WOOD, Enum.Material.Wood)
		p("PlankBand", Vector3.new(0.2, 0.35, 28), CFrame.new(side * 6.05, 0.9, 0), WOOD, Enum.Material.WoodPlanks)
		p("PlankBand", Vector3.new(0.2, 0.35, 28), CFrame.new(side * 6.05, -0.7, 0), WOOD, Enum.Material.WoodPlanks)
	end

	-- stern castle with warm windows
	p("SternCastle", Vector3.new(11, 3.4, 7), CFrame.new(0, 4.6, 10.5), DARK_WOOD, Enum.Material.Wood)
	p("SternRoof", Vector3.new(12, 0.4, 8), CFrame.new(0, 6.5, 10.5), WOOD, Enum.Material.WoodPlanks)
	for _, side in ipairs({ -3, 3 }) do
		p("Window", Vector3.new(1.2, 1.2, 0.1), CFrame.new(side, 4.9, 6.95), Color3.fromRGB(255, 190, 110), Enum.Material.Neon)
	end

	-- masts, sails, flag
	p("Mast", Vector3.new(0.9, 26, 0.9), CFrame.new(0, 15.9, -2), DARK_WOOD, Enum.Material.Wood)
	p("Boom", Vector3.new(10, 0.4, 0.4), CFrame.new(0, 8, -1.5), DARK_WOOD, Enum.Material.Wood)
	p("Sail", Vector3.new(9.4, 12, 0.3), CFrame.new(0, 15, -1.3), Color3.fromRGB(150, 142, 124), Enum.Material.Fabric, { Transparency = 0.1 })
	p("ForeMast", Vector3.new(0.7, 18, 0.7), CFrame.new(0, 11.9, -10), DARK_WOOD, Enum.Material.Wood)
	p("ForeSail", Vector3.new(6.6, 9, 0.3), CFrame.new(0, 13, -9.4), Color3.fromRGB(150, 142, 124), Enum.Material.Fabric, { Transparency = 0.1 })
	p("Flag", Vector3.new(0.1, 1.8, 3), CFrame.new(0, 27.4, -0.4), Color3.fromRGB(14, 14, 14), Enum.Material.Fabric)
	p("Bowsprit", Vector3.new(0.5, 0.5, 6), CFrame.new(0, 4.4, -22) * CFrame.Angles(math.rad(12), 0, 0), DARK_WOOD, Enum.Material.Wood)

	rope(Vector3.new(0, 28, -2), Vector3.new(0, 4, -20))
	rope(Vector3.new(0, 28, -2), Vector3.new(0, 7, 13))
	rope(Vector3.new(0, 28, -2), Vector3.new(5.5, 3.5, -2))
	rope(Vector3.new(0, 28, -2), Vector3.new(-5.5, 3.5, -2))

	-- lanterns
	local bowLamp = p("BowLantern", Vector3.new(1.4, 1.4, 1.4), CFrame.new(0, 5.2, -17), Color3.fromRGB(255, 190, 110), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
	light(bowLamp, 22, 1.4, Color3.fromRGB(255, 170, 90))
	local sternLamp = p("SternLantern", Vector3.new(1.4, 1.4, 1.4), CFrame.new(0, 7.6, 14.6), Color3.fromRGB(255, 190, 110), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
	light(sternLamp, 22, 1.4, Color3.fromRGB(255, 170, 90))

	-- barrels and crates on deck
	for _, spot in ipairs({ { -3, -5 }, { 3.2, -4 }, { -3.4, 3 } }) do
		p("Barrel", Vector3.new(2.4, 2, 2), CFrame.new(spot[1], 3.9, spot[2]) * CFrame.Angles(0, 0, math.rad(90)), DARK_WOOD, Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
	end
	p("Crate", Vector3.new(2.4, 2.4, 2.4), CFrame.new(3.4, 4.1, 3.5) * CFrame.Angles(0, 0.4, 0), WOOD, Enum.Material.Wood)

	-- anchor hanging at the bow
	local anchor = UI.BuildAnchorModel()
	anchor:ScaleTo(0.4)
	anchor:PivotTo(CFrame.new(-6.6, 1.2, -11) * CFrame.Angles(0, math.rad(90), math.rad(15)))
	for _, part in ipairs(anchor:GetChildren()) do
		part.Parent = model
	end
	anchor:Destroy()

	-- weed hanging from the hull
	local rng = Random.new(21)
	for _ = 1, 10 do
		local len = rng:NextNumber(2, 4)
		p("Algae", Vector3.new(0.2, len, 0.2), CFrame.new((rng:NextInteger(0, 1) == 0 and -1 or 1) * 6.2, -2.2 - len / 2 + 1, rng:NextNumber(-12, 10)), ALGAE, Enum.Material.Fabric)
	end

	return model
end

-- =====================================================================
-- Lighthouse decoration (the Lighthouse Part itself is the tower)
-- =====================================================================
function M.DecorateLighthouse(tower)
	local folder = Instance.new("Folder")
	folder.Name = "LighthouseDecor"
	local px, pz = tower.Position.X, tower.Position.Z
	local base = tower.Position.Y - tower.Size.X / 2 -- ground level

	local function cyl(name, height, diameter, y, color, material, props)
		local part = newPart(folder, name, Vector3.new(height, diameter, diameter), color, material, props)
		part.Shape = Enum.PartType.Cylinder
		part.Anchored = true
		part.CFrame = CFrame.new(px, base + y, pz) * CFrame.Angles(0, 0, math.rad(90))
		return part
	end
	local function box(name, size, cf, color, material, props)
		local part = newPart(folder, name, size, color, material, props)
		part.Anchored = true
		part.CFrame = cf
		return part
	end

	local red = Color3.fromRGB(110, 40, 36)
	cyl("Foundation", 3, 22, 1.5, STEEL, Enum.Material.Cobblestone, { CanCollide = true })
	for _, y in ipairs({ 14, 30, 46 }) do
		cyl("Band", 6, 14.4, y, red, Enum.Material.Concrete)
	end

	-- door and windows on the +Z side (towards the lamp)
	box("Door", Vector3.new(3, 5, 0.6), CFrame.new(px, base + 3.5, pz + 7.0), DARK_WOOD, Enum.Material.Wood)
	box("DoorArch", Vector3.new(3.4, 0.5, 0.7), CFrame.new(px, base + 6.2, pz + 7.0), STEEL, Enum.Material.Metal)
	for _, y in ipairs({ 20, 38, 52 }) do
		box("Window", Vector3.new(1.6, 2.6, 0.4), CFrame.new(px, base + y, pz + 7.0), Color3.fromRGB(255, 190, 110), Enum.Material.Neon)
		box("Window", Vector3.new(1.6, 2.6, 0.4), CFrame.new(px, base + y, pz - 7.0), Color3.fromRGB(255, 190, 110), Enum.Material.Neon)
	end

	-- gallery, railing, lantern room, roof
	cyl("Gallery", 1.4, 20, 61, STEEL, Enum.Material.Metal)
	for i = 1, 16 do
		local a = (i / 16) * math.pi * 2
		box("RailPost", Vector3.new(0.25, 3, 0.25), CFrame.new(px + math.cos(a) * 9.6, base + 62.9, pz + math.sin(a) * 9.6), STEEL, Enum.Material.Metal)
	end
	local lantern = cyl("LanternRoom", 8, 9, 66, Color3.fromRGB(255, 214, 140), Enum.Material.Neon, { Transparency = 0.15 })
	light(lantern, 100, 2.5, Color3.fromRGB(255, 200, 130))
	for i = 1, 4 do
		local a = (i / 4) * math.pi * 2 + math.pi / 4
		box("LanternPost", Vector3.new(0.4, 8.4, 0.4), CFrame.new(px + math.cos(a) * 4.6, base + 66, pz + math.sin(a) * 4.6), STEEL, Enum.Material.Metal)
	end
	local roof = box("Roof", Vector3.new(12, 7, 12), CFrame.new(px, base + 73.8, pz), RUST, Enum.Material.Metal)
	mesh(roof, Enum.MeshType.Cone)
	box("Finial", Vector3.new(1.2, 1.2, 1.2), CFrame.new(px, base + 78, pz), Color3.fromRGB(190, 150, 70), Enum.Material.Metal, { Shape = Enum.PartType.Ball })

	return folder
end

-- =====================================================================
-- Resource nodes. Each returns (model, nodePart). The node Part is tagged "Resource".
-- =====================================================================
local function tagNode(node, kind, amount)
	node:SetAttribute("ResourceType", kind)
	node:SetAttribute("Amount", amount)
	CollectionService:AddTag(node, "Resource")
end

function M.Tree(cf, seed)
	local rng = Random.new(seed or 1)
	local model = Instance.new("Model")
	model.Name = "DeadTree"
	local height = rng:NextNumber(8, 12)
	local trunk = newPart(model, "Trunk", Vector3.new(1.8, height, 1.8), DARK_WOOD, Enum.Material.Wood, { Anchored = true, CanCollide = true, Massless = false })
	trunk.CFrame = cf * CFrame.new(0, height / 2, 0)
	for _ = 1, 4 do
		local len = rng:NextNumber(3, 5)
		local branch = newPart(model, "Branch", Vector3.new(0.6, len, 0.6), DARK_WOOD, Enum.Material.Wood, { Anchored = true })
		branch.CFrame = trunk.CFrame * CFrame.new(0, rng:NextNumber(0.1, 0.45) * height, 0) * CFrame.Angles(0, rng:NextNumber(0, 6.28), rng:NextNumber(0.6, 1.1)) * CFrame.new(0, len / 2, 0)
	end
	for _ = 1, 3 do
		local s = rng:NextNumber(3, 4.5)
		local moss = newPart(model, "Moss", Vector3.new(s, s * 0.8, s), ALGAE, Enum.Material.Fabric, { Anchored = true, Shape = Enum.PartType.Ball })
		moss.CFrame = trunk.CFrame * CFrame.new(rng:NextNumber(-2, 2), height * rng:NextNumber(0.3, 0.55), rng:NextNumber(-2, 2))
	end
	model.PrimaryPart = trunk
	tagNode(trunk, "Wood", 3)
	return model, trunk
end

function M.ScrapPile(cf, seed)
	local rng = Random.new(seed or 1)
	local model = Instance.new("Model")
	model.Name = "ScrapPile"
	local base = newPart(model, "Base", Vector3.new(4.2, 1.4, 4.2), STEEL, Enum.Material.Metal, { Anchored = true, CanCollide = true, Massless = false })
	base.CFrame = cf * CFrame.new(0, 0.7, 0)
	for _ = 1, 5 do
		local plank = newPart(model, "Plank", Vector3.new(0.4, 0.3, 3), DARK_WOOD, Enum.Material.Wood, { Anchored = true })
		plank.CFrame = base.CFrame * CFrame.new(rng:NextNumber(-1.2, 1.2), rng:NextNumber(0.6, 1.2), rng:NextNumber(-1.2, 1.2)) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6.28), rng:NextNumber(-0.5, 0.5))
	end
	for _ = 1, 3 do
		local sheet = newPart(model, "Sheet", Vector3.new(2.5, 0.15, 1.8), RUST, Enum.Material.CorrodedMetal, { Anchored = true })
		sheet.CFrame = base.CFrame * CFrame.new(rng:NextNumber(-1.2, 1.2), rng:NextNumber(0.7, 1.4), rng:NextNumber(-1.2, 1.2)) * CFrame.Angles(rng:NextNumber(-0.6, 0.6), rng:NextNumber(0, 6.28), rng:NextNumber(-0.6, 0.6))
	end
	local barrel = newPart(model, "Barrel", Vector3.new(2.4, 1.8, 1.8), RUST, Enum.Material.CorrodedMetal, { Anchored = true, Shape = Enum.PartType.Cylinder })
	barrel.CFrame = base.CFrame * CFrame.new(1.4, 1.6, -0.6) * CFrame.Angles(0, 0, math.rad(90))
	model.PrimaryPart = base
	tagNode(base, "Scrap", 3)
	return model, base
end

function M.BerryBush(cf, seed)
	local rng = Random.new(seed or 1)
	local model = Instance.new("Model")
	model.Name = "BerryBush"
	local core = newPart(model, "Core", Vector3.new(3.2, 2.6, 3.2), Color3.fromRGB(34, 64, 42), Enum.Material.Grass, { Anchored = true, CanCollide = true, Massless = false, Shape = Enum.PartType.Ball })
	core.CFrame = cf * CFrame.new(0, 1.3, 0)
	for _ = 1, 4 do
		local s = rng:NextNumber(1.4, 2.2)
		local lump = newPart(model, "Lump", Vector3.new(s, s, s), Color3.fromRGB(30, 58, 38), Enum.Material.Grass, { Anchored = true, Shape = Enum.PartType.Ball })
		lump.CFrame = core.CFrame * CFrame.new(rng:NextNumber(-1.2, 1.2), rng:NextNumber(-0.3, 0.8), rng:NextNumber(-1.2, 1.2))
	end
	for _ = 1, 9 do
		local berry = newPart(model, "Berry", Vector3.new(0.4, 0.4, 0.4), Color3.fromRGB(150, 30, 40), Enum.Material.SmoothPlastic, { Anchored = true, Shape = Enum.PartType.Ball })
		local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.2, 1), rng:NextNumber(-1, 1)).Unit
		berry.CFrame = core.CFrame * CFrame.new(dir * 1.7)
	end
	model.PrimaryPart = core
	tagNode(core, "Food", 2)
	return model, core
end

function M.Rock(cf, size)
	local rock = Instance.new("Part")
	rock.Name = "Rock"
	rock.Anchored = true
	rock.Shape = Enum.PartType.Ball
	rock.Size = Vector3.new(size, size * 0.7, size * 0.9)
	rock.Material = SLATE
	rock.Color = Color3.fromRGB(62, 66, 66)
	rock.CFrame = cf * CFrame.new(0, size * 0.2, 0)
	return rock
end

-- =====================================================================
-- Player sword (welded to the right hand by PlayerGear)
-- =====================================================================
function M.Sword()
	local model = Instance.new("Model")
	model.Name = "Sword"
	local handle = newPart(model, "Handle", Vector3.new(0.25, 1, 0.25), Color3.fromRGB(60, 40, 30), Enum.Material.Fabric)
	model.PrimaryPart = handle
	local function piece(name, size, y, color, material, shape)
		local part = newPart(model, name, size, color, material, shape and { Shape = shape } or nil)
		attach(handle, part, CFrame.new(0, y, 0))
		return part
	end
	piece("Pommel", Vector3.new(0.45, 0.45, 0.45), -0.6, STEEL, Enum.Material.Metal, Enum.PartType.Ball)
	piece("Guard", Vector3.new(1.5, 0.25, 0.4), 0.6, Color3.fromRGB(70, 66, 60), Enum.Material.Metal)
	piece("Blade", Vector3.new(0.22, 3.4, 0.6), 2.4, Color3.fromRGB(150, 154, 156), Enum.Material.Metal)
	local tip = piece("Tip", Vector3.new(0.22, 0.6, 0.6), 4.4, Color3.fromRGB(150, 154, 156), Enum.Material.Metal)
	mesh(tip, Enum.MeshType.Wedge)
	piece("Rust", Vector3.new(0.24, 0.8, 0.3), 1.6, RUST, Enum.Material.CorrodedMetal)
	return model
end

return M
