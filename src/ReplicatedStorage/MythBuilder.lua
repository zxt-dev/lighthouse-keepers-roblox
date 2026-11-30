-- MythBuilder: the ten legends, every enemy type and every weapon, built from Parts in code.
-- No meshes, no PC, no uploads. Joints named "Tentacle*" sway, "Spin*" spin (see CreatureAnimator).
-- Make a ModuleScript in ReplicatedStorage named "MythBuilder" and paste this in.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ModelBuilder = require(ReplicatedStorage:WaitForChild("ModelBuilder"))
local Weapons = require(ReplicatedStorage:WaitForChild("Weapons"))

local M = {}

local SLATE = Enum.Material.Slate
local BALL = Enum.PartType.Ball
local BONE = Color3.fromRGB(196, 188, 164)
local RUST = Color3.fromRGB(110, 70, 46)
local STEEL = Color3.fromRGB(74, 72, 68)
local ALGAE = Color3.fromRGB(32, 62, 44)
local GOLD = Color3.fromRGB(200, 160, 70)
local DARK_WOOD = Color3.fromRGB(52, 38, 28)
local BLACK = Color3.fromRGB(8, 10, 12)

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

-- smoke, sparks or mist using Roblox's built-in particle textures
local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.Texture = props.Texture or "rbxasset://textures/particles/smoke_main.dds"
	e.Rate = props.Rate or 8
	e.Lifetime = NumberRange.new(props.Life or 2, (props.Life or 2) + 2)
	e.Speed = NumberRange.new(props.Speed or 1, (props.Speed or 1) + 2)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, props.Size or 4), NumberSequenceKeypoint.new(1, (props.Size or 4) * 1.8) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, props.Alpha or 0.6), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(props.Color or Color3.fromRGB(120, 130, 130))
	e.LightEmission = props.Light or 0
	e.SpreadAngle = Vector2.new(props.Spread or 180, props.Spread or 180)
	e.Parent = parent
	return e
end

local function blob(model, base, name, size, offset, color, material, shape)
	local p = newPart(model, name, size, color, material, shape and { Shape = shape } or nil)
	attach(base, p, offset)
	return p
end

local function cone(model, base, name, size, offset, color, material)
	local p = newPart(model, name, size, color, material or SLATE)
	mesh(p, Enum.MeshType.Cone)
	attach(base, p, offset)
	return p
end

-- a chain of segments (tentacle, neck, tail). Segments extend along their local -Y from each joint.
local function chain(model, base, prefix, count, c0, w, len, taper, color, material, bend, shape)
	local prev, prevLen = base, 0
	local segs = {}
	for j = 1, count do
		local sw = math.max(0.2, w * (1 - taper * (j - 1)))
		local sl = len * (1 - taper * 0.4 * (j - 1))
		local seg = newPart(model, "Seg", Vector3.new(sw, sl, sw), color, material, shape and { Shape = shape } or nil)
		local first
		if j == 1 then
			first = c0
		else
			local b = bend
			if type(bend) == "function" then
				b = bend(j)
			end
			first = CFrame.new(0, -prevLen / 2, 0) * (b or CFrame.new())
		end
		joint("Motor6D", prev, seg, first, CFrame.new(0, sl / 2, 0), prefix .. "_" .. j)
		table.insert(segs, { part = seg, len = sl, width = sw })
		prev, prevLen = seg, sl
	end
	return segs
end

-- the invisible-or-visible R6 skeleton every enemy uses (so Humanoid, MoveTo and animation joints work)
local function baseRig(name, opts)
	opts = opts or {}
	local skin = opts.Skin or Color3.fromRGB(58, 82, 80)
	local cloth = opts.Cloth or Color3.fromRGB(24, 30, 30)
	local hide = opts.Hidden and 1 or 0

	local model = Instance.new("Model")
	model.Name = name
	local hrp = newPart(model, "HumanoidRootPart", Vector3.new(2.4, 2.6, 1.4), skin, nil, { Transparency = 1, CanCollide = true, Massless = false })
	local p = { hrp = hrp }
	p.torso = newPart(model, "Torso", Vector3.new(2.4, 2.6, 1.4), skin, SLATE, { Transparency = hide })
	p.head = newPart(model, "Head", Vector3.new(1.5, 1.6, 1.5), skin, SLATE, { Transparency = hide })
	p.armL = newPart(model, "Left Arm", Vector3.new(0.9, 3.4, 0.9), skin, SLATE, { Transparency = hide })
	p.armR = newPart(model, "Right Arm", Vector3.new(0.9, 3.4, 0.9), skin, SLATE, { Transparency = hide })
	p.legL = newPart(model, "Left Leg", Vector3.new(1.1, 2.8, 1.1), cloth, Enum.Material.Fabric, { Transparency = hide })
	p.legR = newPart(model, "Right Leg", Vector3.new(1.1, 2.8, 1.1), cloth, Enum.Material.Fabric, { Transparency = hide })

	joint("Motor6D", hrp, p.torso, opts.Lean and CFrame.Angles(math.rad(-opts.Lean), 0, 0) or CFrame.new(), nil, "RootJoint")
	joint("Motor6D", p.torso, p.head, CFrame.new(0, 1.3, 0.15) * CFrame.Angles(math.rad(-10), 0, 0), CFrame.new(0, -0.8, 0), "Neck")
	joint("Motor6D", p.torso, p.armL, CFrame.new(-1.65, 1.15, 0) * CFrame.Angles(0, 0, math.rad(6)), CFrame.new(0, 1.7, 0), "Left Shoulder")
	joint("Motor6D", p.torso, p.armR, CFrame.new(1.65, 1.15, 0) * CFrame.Angles(0, 0, math.rad(-6)), CFrame.new(0, 1.7, 0), "Right Shoulder")
	joint("Motor6D", p.torso, p.legL, CFrame.new(-0.6, -1.3, 0), CFrame.new(0, 1.4, 0), "Left Hip")
	joint("Motor6D", p.torso, p.legR, CFrame.new(0.6, -1.3, 0), CFrame.new(0, 1.4, 0), "Right Hip")

	local hum = Instance.new("Humanoid")
	hum.RigType = Enum.HumanoidRigType.R6
	hum.WalkSpeed = 12
	hum.BreakJointsOnDeath = false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.Parent = model
	model.PrimaryPart = hrp
	return model, p
end

-- fierce reptile / dog head. The snout points along local -Z.
local function reptileHead(model, parent, c0, s, skin, glow, opts)
	opts = opts or {}
	local skull = newPart(model, "Skull", Vector3.new(2.4 * s, 1.9 * s, 2.6 * s), skin, SLATE)
	attach(parent, skull, c0)
	local snout = newPart(model, "Snout", Vector3.new(1.6 * s, 1.0 * s, (opts.snout or 2.2) * s), skin, SLATE)
	attach(skull, snout, CFrame.new(0, -0.35 * s, -(1.3 + (opts.snout or 2.2) * 0.45) * s))
	local jaw = newPart(model, "Jaw", Vector3.new(1.5 * s, 0.45 * s, 2.6 * s), skin:Lerp(Color3.new(0, 0, 0), 0.25), SLATE)
	attach(skull, jaw, CFrame.new(0, -1.0 * s, -1.7 * s) * CFrame.Angles(math.rad(-8), 0, 0))
	for i = -2, 2 do
		cone(model, snout, "Tooth", Vector3.new(0.18 * s, 0.6 * s, 0.18 * s), CFrame.new(i * 0.3 * s, -0.75 * s, -0.4 * s - math.abs(i) * 0.1 * s) * CFrame.Angles(math.rad(180), 0, 0), BONE)
		cone(model, jaw, "Tooth", Vector3.new(0.16 * s, 0.5 * s, 0.16 * s), CFrame.new(i * 0.3 * s, 0.45 * s, -0.7 * s), BONE)
	end
	for _, side in ipairs({ -1, 1 }) do
		blob(model, skull, "Eye", Vector3.new(0.4 * s, 0.25 * s, 0.2 * s), CFrame.new(side * 0.85 * s, 0.35 * s, -1.2 * s), glow, Enum.Material.Neon)
		if opts.horns then
			cone(model, skull, "Horn", Vector3.new(0.4 * s, 2 * s, 0.4 * s), CFrame.new(side * 0.8 * s, 1.3 * s, 0.7 * s) * CFrame.Angles(math.rad(30), 0, math.rad(-side * 25)), BONE)
		end
	end
	return skull
end

-- hold a built model (weapon) in a hand part
local function hold(model, sub, hand, offset)
	sub.Parent = model
	joint("Weld", hand, sub.PrimaryPart, offset, nil, "Held")
end

-- =====================================================================
-- Weapons
-- =====================================================================
function M.Weapon(def)
	local model = Instance.new("Model")
	model.Name = "Weapon_" .. def.id
	local color = def.color
	local glow = def.glow
	local wood = Color3.fromRGB(80, 60, 44)
	local handle = newPart(model, "Handle", Vector3.new(0.25, 1.1, 0.25), Color3.fromRGB(58, 40, 30), Enum.Material.Fabric)
	model.PrimaryPart = handle

	local function piece(name, size, offset, c, material, shape)
		local p = newPart(model, name, size, c, material or Enum.Material.Metal, shape and { Shape = shape } or nil)
		attach(handle, p, offset)
		return p
	end

	local kind = def.kind
	local length = 3.4 + math.max(0, def.range or 0) * 0.35

	if kind == "sword" then
		piece("Pommel", Vector3.new(0.45, 0.45, 0.45), CFrame.new(0, -0.65, 0), STEEL, nil, BALL)
		piece("Guard", Vector3.new(1.5, 0.25, 0.4), CFrame.new(0, 0.6, 0), color:Lerp(STEEL, 0.5))
		piece("Blade", Vector3.new(0.22, length, 0.6), CFrame.new(0, 0.6 + length / 2, 0), color)
		local tip = piece("Tip", Vector3.new(0.22, 0.6, 0.6), CFrame.new(0, 0.6 + length + 0.3, 0), color)
		mesh(tip, Enum.MeshType.Wedge)
		if glow then
			piece("Fuller", Vector3.new(0.26, length * 0.7, 0.12), CFrame.new(0, 0.6 + length * 0.45, 0), glow, Enum.Material.Neon)
		end
	elseif kind == "spear" or kind == "trident" or kind == "bident" then
		local shaftLen = 4.5 + math.max(0, def.range or 0)
		piece("Shaft", Vector3.new(0.22, shaftLen, 0.22), CFrame.new(0, shaftLen / 2 - 0.5, 0), wood, Enum.Material.Wood)
		local top = shaftLen - 0.5
		if kind == "spear" then
			local head = piece("Head", Vector3.new(0.6, 1.5, 0.2), CFrame.new(0, top + 0.75, 0), color)
			mesh(head, Enum.MeshType.Cone)
		else
			local prongs = (kind == "trident") and { -0.7, 0, 0.7 } or { -0.5, 0.5 }
			piece("Crossbar", Vector3.new(prongs[#prongs] * 2 + 0.4, 0.22, 0.22), CFrame.new(0, top, 0), color)
			for _, x in ipairs(prongs) do
				local prong = piece("Prong", Vector3.new(0.3, 1.7, 0.3), CFrame.new(x, top + 0.9, 0), color)
				mesh(prong, Enum.MeshType.Cone)
			end
		end
		if glow then
			piece("Rune", Vector3.new(0.26, 0.9, 0.26), CFrame.new(0, top - 0.8, 0), glow, Enum.Material.Neon)
		end
	elseif kind == "hammer" then
		piece("Shaft", Vector3.new(0.25, 3.2, 0.25), CFrame.new(0, 1.0, 0), wood, Enum.Material.Wood)
		piece("Head", Vector3.new(1.6, 1.2, 1.2), CFrame.new(0, 2.8, 0), color)
		if glow then
			piece("Rune", Vector3.new(1.7, 0.25, 0.25), CFrame.new(0, 2.8, -0.65), glow, Enum.Material.Neon)
		end
	elseif kind == "axe" then
		piece("Shaft", Vector3.new(0.25, 3.2, 0.25), CFrame.new(0, 1.0, 0), wood, Enum.Material.Wood)
		piece("Blade", Vector3.new(0.25, 1.3, 1.5), CFrame.new(0, 2.5, -0.6), color)
		piece("Back", Vector3.new(0.3, 0.6, 0.5), CFrame.new(0, 2.5, 0.35), STEEL)
	elseif kind == "club" then
		piece("Head", Vector3.new(0.8, 2.2, 0.8), CFrame.new(0, 1.4, 0), color, Enum.Material.Wood)
		for i = 1, 4 do
			piece("Nail", Vector3.new(0.12, 0.4, 0.12), CFrame.new((i % 2 == 0) and 0.4 or -0.4, 1.0 + i * 0.3, 0), STEEL)
		end
	else -- hook
		piece("Shaft", Vector3.new(0.22, 4.2, 0.22), CFrame.new(0, 1.6, 0), wood, Enum.Material.Wood)
		piece("Hook", Vector3.new(0.25, 1.0, 0.25), CFrame.new(0, 3.9, -0.4) * CFrame.Angles(math.rad(50), 0, 0), color)
	end

	if def.rarity == "Legendary" or def.rarity == "Godly" then
		light(handle, 12, 1.2, glow or color)
		emitter(handle, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 4, Size = 0.5, Alpha = 0.3, Color = glow or color, Light = 1, Life = 1, Speed = 1 })
	end
	return model
end

-- =====================================================================
-- The ten legends
-- =====================================================================
function M.Umibozu()
	local black = Color3.fromRGB(10, 12, 14)
	local model, p = baseRig("Umibozu", { Hidden = true, Skin = black })
	local torso = p.torso
	local body = blob(model, torso, "Body", Vector3.new(9, 11, 9), CFrame.new(0, 2.5, 0), black, SLATE, BALL)
	blob(model, torso, "Dome", Vector3.new(6.4, 7, 6.4), CFrame.new(0, 9.5, -0.5), black, SLATE, BALL)
	for _, s in ipairs({ -1, 1 }) do
		blob(model, torso, "Eye", Vector3.new(1.7, 0.7, 0.5), CFrame.new(s * 1.5, 9.8, -3.1), Color3.fromRGB(235, 245, 250), Enum.Material.Neon, BALL)
		local segs = chain(model, torso, "Tentacle_Arm" .. (s < 0 and "L" or "R"), 5, CFrame.new(s * 4.4, 6, -1) * CFrame.Angles(math.rad(110), 0, math.rad(s * 18)), 1.5, 4.2, 0.1, black, SLATE, CFrame.Angles(math.rad(-12), 0, 0), BALL)
		local last = segs[#segs]
		for k = -1, 1 do
			cone(model, last.part, "Claw", Vector3.new(0.3, 1.4, 0.3), CFrame.new(k * 0.35, -last.len / 2 - 0.6, 0) * CFrame.Angles(math.rad(180), 0, 0), BONE)
		end
	end
	emitter(body, { Rate = 14, Size = 9, Alpha = 0.55, Color = Color3.fromRGB(34, 44, 48), Life = 4, Speed = 2 })
	return model
end

function M.Hafgufa()
	local skin = Color3.fromRGB(70, 86, 86)
	local dark = skin:Lerp(Color3.new(0, 0, 0), 0.25)
	local model, p = baseRig("Hafgufa", { Hidden = true, Skin = skin })
	local torso = p.torso
	local rng = Random.new(4)
	blob(model, torso, "Body", Vector3.new(30, 15, 46), CFrame.new(0, 3, 6), skin, SLATE, BALL)
	for _ = 1, 7 do -- the island on its back
		local s = rng:NextNumber(5, 10)
		blob(model, torso, "Rock", Vector3.new(s, s * 0.7, s), CFrame.new(rng:NextNumber(-8, 8), 9 + rng:NextNumber(0, 2), rng:NextNumber(-4, 16)), Color3.fromRGB(70, 74, 70), SLATE, BALL)
	end
	for _ = 1, 4 do
		local h = rng:NextNumber(6, 10)
		local x, z = rng:NextNumber(-7, 7), rng:NextNumber(0, 14)
		blob(model, torso, "Trunk", Vector3.new(0.9, h, 0.9), CFrame.new(x, 11 + h / 2, z), DARK_WOOD, Enum.Material.Wood)
		blob(model, torso, "Moss", Vector3.new(3, 2.4, 3), CFrame.new(x, 11 + h, z), ALGAE, Enum.Material.Fabric, BALL)
	end
	blob(model, torso, "UpperJaw", Vector3.new(15, 3, 10), CFrame.new(0, 0, -25), dark, SLATE)
	blob(model, torso, "LowerJaw", Vector3.new(14, 2.6, 12), CFrame.new(0, -4.5, -24), dark, SLATE)
	for i = -3, 3 do
		cone(model, torso, "Tooth", Vector3.new(1.3, 4.5, 1.3), CFrame.new(i * 2, -3.2, -29) * CFrame.Angles(math.rad(180), 0, 0), BONE)
		cone(model, torso, "Tooth", Vector3.new(1.2, 4, 1.2), CFrame.new(i * 2, -1.5, -28.5), BONE)
	end
	for _, s in ipairs({ -1, 1 }) do
		blob(model, torso, "Eye", Vector3.new(3, 3, 3), CFrame.new(s * 11, 3.5, -14), Color3.fromRGB(210, 225, 215), Enum.Material.Neon, BALL)
		blob(model, torso, "Pupil", Vector3.new(1.4, 1.4, 1.4), CFrame.new(s * 12.2, 3.5, -14.8), BLACK, SLATE, BALL)
		blob(model, torso, "Flipper", Vector3.new(14, 2, 6), CFrame.new(s * 16, -2, -4) * CFrame.Angles(0, 0, math.rad(s * -25)), dark, SLATE)
	end
	chain(model, torso, "Tentacle_Tail", 4, CFrame.new(0, 1, 27) * CFrame.Angles(math.rad(-90), 0, 0), 7, 10, 0.12, dark, SLATE, CFrame.Angles(math.rad(4), math.rad(8), 0), BALL)
	for _ = 1, 22 do
		local s = rng:NextNumber(0.8, 1.8)
		blob(model, torso, "Barnacle", Vector3.new(s, s, s), CFrame.new(rng:NextNumber(-12, 12), rng:NextNumber(-3, 8), rng:NextNumber(-10, 22)), Color3.fromRGB(150, 156, 150), SLATE, BALL)
	end
	return model
end

function M.Kraken()
	local skin = Color3.fromRGB(116, 52, 50)
	local model, p = baseRig("Kraken", { Hidden = true, Skin = skin })
	local torso = p.torso
	blob(model, torso, "Head", Vector3.new(10, 12, 10), CFrame.new(0, 5, 0), skin, SLATE, BALL)
	cone(model, torso, "Mantle", Vector3.new(10, 12, 10), CFrame.new(0, 10, 6) * CFrame.Angles(math.rad(35), 0, 0), skin:Lerp(Color3.new(0, 0, 0), 0.2))
	for _, s in ipairs({ -1, 1 }) do
		blob(model, torso, "Eye", Vector3.new(2.4, 2.4, 2.4), CFrame.new(s * 3.7, 5.5, -4.2), Color3.fromRGB(255, 210, 90), Enum.Material.Neon, BALL)
		blob(model, torso, "Slit", Vector3.new(0.5, 1.8, 0.4), CFrame.new(s * 3.8, 5.5, -5.3), BLACK, SLATE)
		cone(model, torso, "Beak", Vector3.new(1.8, 4, 1.8), CFrame.new(s * 0.6, 0.5, -5) * CFrame.Angles(math.rad(200), 0, 0), BONE)
	end
	for i = 1, 8 do
		local a = (i / 8) * math.pi * 2
		local pos = Vector3.new(math.cos(a) * 3.4, -1.5, math.sin(a) * 3.4)
		chain(model, torso, "Tentacle_K" .. i, 6, CFrame.lookAt(pos, pos + Vector3.new(math.cos(a), 0, math.sin(a))) * CFrame.Angles(math.rad(100), 0, 0), 2.1, 5.5, 0.13, skin, SLATE, CFrame.Angles(math.rad(-12), 0, 0), BALL)
	end
	return model
end

function M.Hydra()
	local skin = Color3.fromRGB(70, 88, 56)
	local glow = Color3.fromRGB(190, 255, 120)
	local model, p = baseRig("Hydra", { Hidden = true, Skin = skin })
	local torso = p.torso
	blob(model, torso, "Body", Vector3.new(12, 9, 18), CFrame.new(0, 2, 4), skin, SLATE, BALL)
	chain(model, torso, "Tentacle_Tail", 5, CFrame.new(0, 1, 11) * CFrame.Angles(math.rad(-90), 0, 0), 3.4, 5, 0.12, skin, SLATE, CFrame.Angles(0, math.rad(10), 0), BALL)
	for i = 1, 6 do
		cone(model, torso, "Spike", Vector3.new(1, 2.4, 1), CFrame.new(0, 6.4, -2 + i * 2.2), BONE)
	end
	for i = 1, 5 do
		local x = (i - 3) * 2.4
		local segs = chain(model, torso, "Tentacle_N" .. i, 6, CFrame.new(x, 4, -5) * CFrame.Angles(0, 0, math.rad((i - 3) * 8)) * CFrame.Angles(math.rad(160), 0, 0), 1.9, 4, 0.08, skin, SLATE, function(j)
			return CFrame.Angles(math.rad(j >= 4 and -34 or -16), 0, 0)
		end, BALL)
		local last = segs[#segs]
		reptileHead(model, last.part, CFrame.new(0, -last.len / 2 - 0.6, 0) * CFrame.Angles(math.rad(-90), 0, 0), 1.2, skin:Lerp(Color3.fromRGB(100, 120, 60), (i % 2) * 0.4), glow, { horns = i % 2 == 0 })
	end
	return model
end

function M.Charybdis()
	local skin = Color3.fromRGB(28, 44, 52)
	local model, p = baseRig("Charybdis", { Hidden = true, Skin = skin })
	local torso = p.torso
	local whirl = newPart(model, "Whirl", Vector3.new(0.6, 52, 52), Color3.fromRGB(60, 160, 180), Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, Transparency = 0.55 })
	joint("Motor6D", torso, whirl, CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.rad(90)), nil, "Spin_Whirl")
	blob(model, torso, "Hole", Vector3.new(0.8, 22, 22), CFrame.new(0, -0.8, 0) * CFrame.Angles(0, 0, math.rad(90)), BLACK, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	local rng = Random.new(8)
	for i = 1, 16 do
		local a = (i / 16) * math.pi * 2
		local h = rng:NextNumber(5, 9)
		cone(model, torso, "Tooth", Vector3.new(2.2, h, 2.2), CFrame.new(math.cos(a) * 24, h / 2 - 1, math.sin(a) * 24), BONE)
	end
	for i = 1, 10 do
		local a = rng:NextNumber(0, math.pi * 2)
		blob(model, torso, "Rock", Vector3.new(6, 4, 6), CFrame.new(math.cos(a) * 28, 0, math.sin(a) * 28), Color3.fromRGB(60, 64, 64), SLATE, BALL)
	end
	emitter(torso, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 18, Size = 3, Alpha = 0.3, Color = Color3.fromRGB(120, 220, 240), Light = 1, Speed = 4 })
	return model
end

function M.Scylla()
	local skin = Color3.fromRGB(184, 196, 190)
	local glow = Color3.fromRGB(255, 80, 60)
	local fur = Color3.fromRGB(88, 64, 52)
	local model, p = baseRig("Scylla", { Skin = skin, Cloth = fur })
	local torso = p.torso
	p.legL.Transparency = 1
	p.legR.Transparency = 1
	blob(model, torso, "Hips", Vector3.new(4.2, 3, 3), CFrame.new(0, -2, 0), fur, Enum.Material.Fabric, BALL)
	for i = 1, 6 do
		local a = (i / 6) * math.pi * 2
		local pos = Vector3.new(math.cos(a) * 1.8, -1.6, math.sin(a) * 1.4)
		local segs = chain(model, torso, "Tentacle_D" .. i, 4, CFrame.lookAt(pos, pos + Vector3.new(math.cos(a), 0, math.sin(a))) * CFrame.Angles(math.rad(100), 0, 0), 1.0, 3, 0.1, fur, Enum.Material.Fabric, CFrame.Angles(math.rad(-14), 0, 0), BALL)
		local last = segs[#segs]
		reptileHead(model, last.part, CFrame.new(0, -last.len / 2 - 0.5, 0) * CFrame.Angles(math.rad(-90), 0, 0), 1.0, fur, glow, { snout = 1.8 })
	end
	for i = 1, 4 do
		local a = (i / 4) * math.pi * 2 + 0.4
		local pos = Vector3.new(math.cos(a) * 1.6, -2.2, math.sin(a) * 1.2)
		chain(model, torso, "Tentacle_T" .. i, 5, CFrame.lookAt(pos, pos + Vector3.new(math.cos(a), 0, math.sin(a))) * CFrame.Angles(math.rad(70), 0, 0), 1.2, 3.4, 0.12, skin:Lerp(fur, 0.5), SLATE, CFrame.Angles(math.rad(-14), 0, 0), BALL)
	end
	for _, s in ipairs({ -1, 1 }) do
		blob(model, p.head, "Eye", Vector3.new(0.3, 0.2, 0.1), CFrame.new(s * 0.4, 0.2, -0.77), glow, Enum.Material.Neon)
	end
	for i = 1, 14 do
		local len = 3 + (i % 4)
		blob(model, p.head, "Hair", Vector3.new(0.14, len, 0.14), CFrame.new(((i % 7) - 3) * 0.2, 0.7 - len / 2, 0.5), Color3.fromRGB(34, 40, 44), Enum.Material.Fabric)
	end
	return model
end

-- serpent helpers (Leviathan, Jormungandr, Tiamat share a body plan)
local function serpentBody(model, torso, prefix, count, w, len, color, finColor)
	local segs = chain(model, torso, prefix, count, CFrame.new(0, 1, 6) * CFrame.Angles(math.rad(-90), 0, 0), w, len, 0.045, color, SLATE, function(j)
		return CFrame.Angles(math.rad(2), math.rad((j % 2 == 0) and 10 or -10), 0)
	end, BALL)
	for i, s in ipairs(segs) do
		if i % 2 == 1 then
			cone(model, s.part, "Fin", Vector3.new(s.width * 0.18, s.len * 0.9, s.width * 0.7), CFrame.new(0, 0, s.width / 2 + 0.5) * CFrame.Angles(math.rad(90), 0, 0), finColor)
		end
	end
	return segs
end

function M.Leviathan()
	local skin = Color3.fromRGB(20, 40, 64)
	local glow = Color3.fromRGB(255, 150, 60)
	local model, p = baseRig("Leviathan", { Hidden = true, Skin = skin })
	local torso = p.torso
	blob(model, torso, "Chest", Vector3.new(11, 9, 12), CFrame.new(0, 2, 2), skin, SLATE, BALL)
	reptileHead(model, torso, CFrame.new(0, 4, -6), 3.6, skin, glow, { horns = true })
	serpentBody(model, torso, "Tentacle_L", 16, 9, 8, skin, Color3.fromRGB(40, 80, 110))
	emitter(torso, { Rate = 10, Size = 6, Alpha = 0.7, Color = Color3.fromRGB(255, 160, 80), Light = 0.8, Speed = 4, Life = 1.5 })
	return model
end

function M.Jormungandr()
	local skin = Color3.fromRGB(48, 82, 50)
	local glow = Color3.fromRGB(150, 255, 120)
	local model, p = baseRig("Jormungandr", { Hidden = true, Skin = skin })
	local torso = p.torso
	blob(model, torso, "Chest", Vector3.new(10, 8, 12), CFrame.new(0, 2, 2), skin, SLATE, BALL)
	local skull = reptileHead(model, torso, CFrame.new(0, 4, -6), 3.4, skin, glow, {})
	for i = -3, 3 do -- a frill of golden spines
		cone(model, skull, "Frill", Vector3.new(0.5, 4.5 - math.abs(i) * 0.5, 0.5), CFrame.new(i * 1.2, 1.5, 3) * CFrame.Angles(math.rad(50), 0, math.rad(-i * 12)), GOLD, Enum.Material.Metal)
	end
	local segs = serpentBody(model, torso, "Tentacle_J", 18, 8, 8, skin, GOLD)
	for i, s in ipairs(segs) do
		if i % 3 == 0 then
			blob(model, s.part, "Band", Vector3.new(s.width + 0.3, 0.8, s.width + 0.3), CFrame.new(), GOLD, Enum.Material.Metal, BALL)
		end
	end
	return model
end

function M.Cthulhu()
	local skin = Color3.fromRGB(44, 74, 58)
	local glow = Color3.fromRGB(255, 70, 70)
	local model, p = baseRig("Cthulhu", { Skin = skin, Cloth = skin:Lerp(Color3.new(0, 0, 0), 0.3), Lean = 12 })
	local torso, head = p.torso, p.head
	blob(model, head, "Mantle", Vector3.new(2.6, 2.8, 2.6), CFrame.new(0, 0.3, 0.2), skin, SLATE, BALL)
	for _, s in ipairs({ -1, 1 }) do
		blob(model, head, "Eye", Vector3.new(0.36, 0.22, 0.12), CFrame.new(s * 0.5, 0.35, -0.95), glow, Enum.Material.Neon)
	end
	for i = 1, 7 do
		local x = (i - 4) * 0.28
		chain(model, head, "Tentacle_F" .. i, 5, CFrame.new(x, -0.45, -0.85) * CFrame.Angles(math.rad(130), 0, 0), 0.5, 1.4, 0.1, skin:Lerp(Color3.fromRGB(80, 120, 80), 0.4), SLATE, CFrame.Angles(math.rad(-14), 0, 0), BALL)
	end
	for _, s in ipairs({ -1, 1 }) do -- bat wings
		blob(model, torso, "Wing", Vector3.new(0.4, 11, 7), CFrame.new(s * 3, 1.5, 1.4) * CFrame.Angles(math.rad(10), math.rad(s * 25), math.rad(s * 20)), skin:Lerp(Color3.new(0, 0, 0), 0.4), SLATE)
		for k = 1, 4 do
			cone(model, torso, "Rib", Vector3.new(0.3, 6 - k * 0.8, 0.3), CFrame.new(s * (3 + k * 0.7), 3.5 - k * 0.3, 1.6) * CFrame.Angles(math.rad(20), 0, math.rad(s * (-40 - k * 8))), BONE)
		end
	end
	for i = 1, 3 do
		blob(model, torso, "Rune", Vector3.new(1.4 - i * 0.25, 0.1, 0.06), CFrame.new(0, 1.0 - i * 0.55, -0.74), glow, Enum.Material.Neon)
	end
	for _, arm in ipairs({ p.armL, p.armR }) do
		for k = -1, 1 do
			cone(model, arm, "Claw", Vector3.new(0.2, 1.1, 0.2), CFrame.new(k * 0.28, -2.2, -0.1) * CFrame.Angles(math.rad(180), 0, 0), BONE)
		end
	end
	emitter(torso, { Rate = 6, Size = 5, Alpha = 0.7, Color = Color3.fromRGB(40, 90, 70), Speed = 2, Life = 3 })
	return model
end

function M.Tiamat()
	local skin = Color3.fromRGB(60, 52, 96)
	local glow = Color3.fromRGB(255, 220, 120)
	local model, p = baseRig("Tiamat", { Hidden = true, Skin = skin })
	local torso = p.torso
	blob(model, torso, "Body", Vector3.new(12, 9, 18), CFrame.new(0, 2, 4), skin, SLATE, BALL)
	serpentBody(model, torso, "Tentacle_TT", 10, 6, 7, skin, GOLD)
	local tints = { Color3.fromRGB(70, 60, 110), Color3.fromRGB(40, 90, 110), Color3.fromRGB(110, 60, 70), Color3.fromRGB(60, 100, 70), Color3.fromRGB(100, 90, 50) }
	for i = 1, 5 do
		local x = (i - 3) * 2.6
		local segs = chain(model, torso, "Tentacle_H" .. i, 6, CFrame.new(x, 4, -5) * CFrame.Angles(0, 0, math.rad((i - 3) * 9)) * CFrame.Angles(math.rad(160), 0, 0), 2.0, 4.2, 0.08, tints[i], SLATE, function(j)
			return CFrame.Angles(math.rad(j >= 4 and -34 or -16), 0, 0)
		end, BALL)
		local last = segs[#segs]
		reptileHead(model, last.part, CFrame.new(0, -last.len / 2 - 0.7, 0) * CFrame.Angles(math.rad(-90), 0, 0), 1.35, tints[i], glow, { horns = true })
	end
	for _, s in ipairs({ -1, 1 }) do -- storm wings
		blob(model, torso, "Wing", Vector3.new(0.5, 14, 9), CFrame.new(s * 5, 4, 3) * CFrame.Angles(math.rad(10), math.rad(s * 30), math.rad(s * 25)), skin:Lerp(Color3.new(0, 0, 0), 0.35), SLATE)
		for k = 1, 5 do
			cone(model, torso, "Rib", Vector3.new(0.4, 8 - k, 0.4), CFrame.new(s * (4 + k * 0.9), 5.5 - k * 0.3, 3.4) * CFrame.Angles(math.rad(20), 0, math.rad(s * (-40 - k * 7))), GOLD, Enum.Material.Metal)
		end
	end
	emitter(torso, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 12, Size = 2, Alpha = 0.2, Color = Color3.fromRGB(190, 220, 255), Light = 1, Speed = 5 })
	return model
end

function M.Poseidon()
	local skin = Color3.fromRGB(86, 128, 138)
	local glow = Color3.fromRGB(100, 240, 255)
	local cloth = Color3.fromRGB(20, 60, 86)
	local model, p = baseRig("Poseidon", { Skin = skin, Cloth = cloth })
	local torso, head = p.torso, p.head

	blob(model, torso, "Cape", Vector3.new(3.4, 5.5, 0.2), CFrame.new(0, -0.8, 0.9) * CFrame.Angles(math.rad(6), 0, 0), cloth, Enum.Material.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		blob(model, torso, "Pauldron", Vector3.new(1.8, 1.4, 1.8), CFrame.new(s * 1.7, 1.5, 0), Color3.fromRGB(190, 160, 80), Enum.Material.Metal, BALL)
		blob(model, head, "Eye", Vector3.new(0.3, 0.16, 0.1), CFrame.new(s * 0.4, 0.2, -0.77), glow, Enum.Material.Neon)
	end
	for i = 1, 7 do -- the beard
		chain(model, head, "Tentacle_B" .. i, 3, CFrame.new((i - 4) * 0.2, -0.6, -0.7) * CFrame.Angles(math.rad(165), 0, 0), 0.34, 1.2, 0.12, Color3.fromRGB(220, 232, 235), Enum.Material.Fabric, CFrame.Angles(math.rad(-6), 0, 0))
	end
	for i = 1, 7 do -- the crown
		local a = (i / 7) * math.pi * 2
		cone(model, head, "Crown", Vector3.new(0.3, 1.0 + (i % 2) * 0.5, 0.3), CFrame.new(math.cos(a) * 0.65, 1.1, math.sin(a) * 0.65), GOLD, Enum.Material.Metal)
	end
	for i = 1, 3 do
		blob(model, torso, "Rune", Vector3.new(1.4 - i * 0.25, 0.1, 0.06), CFrame.new(0, 1.0 - i * 0.55, -0.74), glow, Enum.Material.Neon)
	end

	-- the Trident of Poseidon, held upright in the right hand
	local trident = M.Weapon(Weapons.Get("trident_of_poseidon"))
	trident:ScaleTo(1.9)
	hold(model, trident, p.armR, CFrame.new(0, -1.6, -0.2))

	local halo = blob(model, head, "Halo", Vector3.new(0.1, 3.4, 3.4), CFrame.new(0, 1.9, 0) * CFrame.Angles(0, 0, math.rad(90)), glow, Enum.Material.Neon, Enum.PartType.Cylinder)
	halo.Transparency = 0.3
	light(torso, 30, 2, glow)
	emitter(torso, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 16, Size = 2, Alpha = 0.2, Color = glow, Light = 1, Speed = 5 })
	emitter(torso, { Rate = 10, Size = 6, Alpha = 0.7, Color = Color3.fromRGB(200, 230, 240), Speed = 3 })
	return model
end

M.BossBuilders = {
	umibozu = M.Umibozu,
	hafgufa = M.Hafgufa,
	kraken = M.Kraken,
	hydra = M.Hydra,
	charybdis = M.Charybdis,
	scylla = M.Scylla,
	leviathan = M.Leviathan,
	jormungandr = M.Jormungandr,
	cthulhu = M.Cthulhu,
	tiamat = M.Tiamat,
	poseidon = M.Poseidon,
}

function M.Boss(id)
	local builder = M.BossBuilders[id]
	local model = builder()
	model.Name = id
	return model
end

-- =====================================================================
-- Enemy types
-- =====================================================================
local ENEMY = {}

ENEMY.Drowned = function()
	return ModelBuilder.SeaCreature()
end

ENEMY.GhostPirate = function()
	local ghost = Color3.fromRGB(150, 200, 214)
	local model, p = baseRig("GhostPirate", { Skin = ghost, Cloth = Color3.fromRGB(90, 120, 136) })
	blob(model, p.head, "Brim", Vector3.new(2.4, 0.18, 2.4), CFrame.new(0, 0.85, 0), Color3.fromRGB(40, 50, 56), Enum.Material.Fabric)
	cone(model, p.head, "Hat", Vector3.new(1.5, 1.0, 1.5), CFrame.new(0, 1.4, 0), Color3.fromRGB(40, 50, 56), Enum.Material.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		blob(model, p.head, "Eye", Vector3.new(0.3, 0.16, 0.1), CFrame.new(s * 0.4, 0.2, -0.77), Color3.fromRGB(120, 255, 255), Enum.Material.Neon)
	end
	for i = 1, 6 do
		local a = (i / 6) * math.pi * 2
		blob(model, p.torso, "Coat", Vector3.new(0.6, 2.2, 0.1), CFrame.new(math.cos(a) * 1.2, -2, math.sin(a) * 0.7) * CFrame.Angles(0, -a + math.pi / 2, 0), Color3.fromRGB(90, 120, 136), Enum.Material.Fabric)
	end
	local sword = M.Weapon(Weapons.Get("rusty_cutlass"))
	sword:ScaleTo(0.85)
	hold(model, sword, p.armR, CFrame.new(0, -1.9, -0.9) * CFrame.Angles(math.rad(-90), 0, 0))
	light(p.torso, 14, 0.8, Color3.fromRGB(120, 220, 255))
	emitter(p.torso, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 5, Size = 1, Alpha = 0.4, Color = Color3.fromRGB(150, 230, 255), Light = 1, Speed = 2 })
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Material ~= Enum.Material.Neon then
			part.Transparency = math.max(part.Transparency, 0.4)
		end
	end
	return model
end

ENEMY.Siren = function()
	local skin = Color3.fromRGB(190, 204, 208)
	local model, p = baseRig("Siren", { Skin = skin, Cloth = Color3.fromRGB(40, 90, 100) })
	local rng = Random.new(3)
	for _ = 1, 16 do
		local len = rng:NextNumber(3, 5.5)
		blob(model, p.head, "Hair", Vector3.new(0.14, len, 0.14), CFrame.new(rng:NextNumber(-0.7, 0.7), 0.7 - len / 2, rng:NextNumber(0.2, 0.75)), Color3.fromRGB(30, 80, 86), Enum.Material.Fabric)
	end
	for _, s in ipairs({ -1, 1 }) do
		blob(model, p.head, "Eye", Vector3.new(0.3, 0.2, 0.1), CFrame.new(s * 0.4, 0.2, -0.77), Color3.fromRGB(130, 220, 255), Enum.Material.Neon)
	end
	blob(model, p.head, "Mouth", Vector3.new(0.5, 0.5, 0.1), CFrame.new(0, -0.4, -0.77), BLACK, Enum.Material.SmoothPlastic, BALL)
	emitter(p.head, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 6, Size = 1.4, Alpha = 0.3, Color = Color3.fromRGB(130, 210, 255), Light = 1, Speed = 3 })
	light(p.torso, 14, 0.6, Color3.fromRGB(120, 200, 255))
	return model
end

ENEMY.Mermaid = function()
	local skin = Color3.fromRGB(60, 150, 150)
	local model, p = baseRig("Mermaid", { Skin = skin })
	p.legL.Transparency = 1
	p.legR.Transparency = 1
	local segs = chain(model, p.torso, "Tentacle_M", 4, CFrame.new(0, -1.2, 0.2) * CFrame.Angles(math.rad(20), 0, 0), 1.8, 1.9, 0.14, skin, SLATE, CFrame.Angles(math.rad(-10), 0, 0), BALL)
	local last = segs[#segs]
	for _, s in ipairs({ -1, 1 }) do
		cone(model, last.part, "Fin", Vector3.new(0.3, 2.2, 1.4), CFrame.new(s * 0.4, -last.len / 2 - 0.6, 0) * CFrame.Angles(math.rad(180), 0, math.rad(s * 30)), Color3.fromRGB(40, 100, 120))
		blob(model, p.head, "Eye", Vector3.new(0.3, 0.2, 0.1), CFrame.new(s * 0.4, 0.2, -0.77), Color3.fromRGB(255, 230, 140), Enum.Material.Neon)
		cone(model, p.head, "Shell", Vector3.new(0.5, 0.8, 0.5), CFrame.new(s * 0.6, 0.9, 0), Color3.fromRGB(220, 190, 170))
	end
	return model
end

ENEMY.Shark = function()
	local skin = Color3.fromRGB(92, 102, 110)
	local model, p = baseRig("Shark", { Skin = skin, Lean = 18 })
	p.head.Transparency = 1
	blob(model, p.torso, "SharkHead", Vector3.new(2.8, 2.2, 3.4), CFrame.new(0, 2.0, -1.8), skin, SLATE)
	cone(model, p.torso, "Nose", Vector3.new(2.2, 2.6, 2.0), CFrame.new(0, 2.0, -4.2) * CFrame.Angles(math.rad(-90), 0, 0), skin)
	if math.random() < 0.4 then
		blob(model, p.torso, "Hammer", Vector3.new(6, 1, 1.4), CFrame.new(0, 2.2, -3.4), skin, SLATE)
	end
	for i = -2, 2 do
		cone(model, p.torso, "Tooth", Vector3.new(0.3, 0.8, 0.3), CFrame.new(i * 0.5, 0.9, -3.3) * CFrame.Angles(math.rad(180), 0, 0), BONE)
	end
	for _, s in ipairs({ -1, 1 }) do
		blob(model, p.torso, "Eye", Vector3.new(0.3, 0.3, 0.2), CFrame.new(s * 1.2, 2.5, -3), Color3.fromRGB(240, 240, 240), Enum.Material.Neon, BALL)
	end
	cone(model, p.torso, "DorsalFin", Vector3.new(0.4, 2.6, 1.8), CFrame.new(0, 1.2, 1.0), skin:Lerp(Color3.new(0, 0, 0), 0.2))
	chain(model, p.torso, "Tentacle_S", 3, CFrame.new(0, -1.0, 0.8) * CFrame.Angles(math.rad(-50), 0, 0), 1.0, 2, 0.15, skin, SLATE, CFrame.Angles(math.rad(8), 0, 0), BALL)
	return model
end

ENEMY.Crocodile = function()
	local skin = Color3.fromRGB(54, 74, 46)
	local model, p = baseRig("Crocodile", { Skin = skin, Lean = 30 })
	p.head.Transparency = 1
	blob(model, p.torso, "Skull", Vector3.new(1.8, 1.4, 2.0), CFrame.new(0, 1.8, -1.6), skin, SLATE)
	local snout = blob(model, p.torso, "Snout", Vector3.new(1.3, 0.9, 3.8), CFrame.new(0, 1.5, -4), skin, SLATE)
	for i = 0, 4 do
		cone(model, snout, "Tooth", Vector3.new(0.18, 0.55, 0.18), CFrame.new(0.55, -0.6, -1.5 + i * 0.7) * CFrame.Angles(math.rad(180), 0, 0), BONE)
		cone(model, snout, "Tooth", Vector3.new(0.18, 0.55, 0.18), CFrame.new(-0.55, -0.6, -1.5 + i * 0.7) * CFrame.Angles(math.rad(180), 0, 0), BONE)
	end
	for _, s in ipairs({ -1, 1 }) do
		blob(model, p.torso, "Eye", Vector3.new(0.35, 0.3, 0.3), CFrame.new(s * 0.7, 2.5, -1.6), Color3.fromRGB(255, 220, 90), Enum.Material.Neon, BALL)
	end
	for i = 1, 6 do
		cone(model, p.torso, "Ridge", Vector3.new(0.4, 0.9, 0.4), CFrame.new(0, 1.0, -1 + i * 0.6), skin:Lerp(Color3.new(0, 0, 0), 0.3))
	end
	chain(model, p.torso, "Tentacle_C", 4, CFrame.new(0, -1.0, 0.8) * CFrame.Angles(math.rad(-60), 0, 0), 1.2, 2.2, 0.15, skin, SLATE, CFrame.Angles(math.rad(6), math.rad(8), 0), BALL)
	return model
end

ENEMY.Dinosaur = function()
	local skin = Color3.fromRGB(86, 98, 70)
	local model, p = baseRig("Dinosaur", { Skin = skin, Lean = 24 })
	p.head.Transparency = 1
	blob(model, p.torso, "Skull", Vector3.new(2.4, 2.0, 3.0), CFrame.new(0, 2.0, -2), skin, SLATE)
	blob(model, p.torso, "Frill", Vector3.new(0.3, 3.6, 3.6), CFrame.new(0, 3, -0.8) * CFrame.Angles(0, 0, math.rad(90)), skin:Lerp(Color3.fromRGB(120, 70, 60), 0.5), SLATE, Enum.PartType.Cylinder)
	for _, x in ipairs({ -0.8, 0, 0.8 }) do
		cone(model, p.torso, "Horn", Vector3.new(0.4, 2.2, 0.4), CFrame.new(x, 2.4, -3.6) * CFrame.Angles(math.rad(-50), 0, 0), BONE)
	end
	for _, s in ipairs({ -1, 1 }) do
		blob(model, p.torso, "Eye", Vector3.new(0.3, 0.3, 0.3), CFrame.new(s * 1.0, 2.5, -2.8), Color3.fromRGB(255, 120, 60), Enum.Material.Neon, BALL)
	end
	for i = 1, 5 do
		blob(model, p.torso, "Plate", Vector3.new(1.6, 0.4, 1.0), CFrame.new(0, 1.5 - i * 0.2, -0.5 + i * 0.5) * CFrame.Angles(math.rad(10), 0, 0), skin:Lerp(Color3.new(0, 0, 0), 0.3), SLATE)
	end
	chain(model, p.torso, "Tentacle_D", 5, CFrame.new(0, -1.0, 0.8) * CFrame.Angles(math.rad(-65), 0, 0), 2.0, 2.4, 0.13, skin, SLATE, CFrame.Angles(math.rad(6), math.rad(8), 0), BALL)
	return model
end

ENEMY.Whale = function()
	local skin = Color3.fromRGB(80, 94, 106)
	local model, p = baseRig("Whale", { Skin = skin, Hidden = true })
	blob(model, p.torso, "Body", Vector3.new(6.8, 5.6, 9.6), CFrame.new(0, 0.6, -0.5), skin, SLATE, BALL)
	blob(model, p.torso, "Belly", Vector3.new(5.6, 3, 8.4), CFrame.new(0, -0.8, -0.5), Color3.fromRGB(170, 180, 184), SLATE, BALL)
	blob(model, p.torso, "Jaw", Vector3.new(3.6, 1.2, 4.4), CFrame.new(0, -1.8, -4.4), skin:Lerp(Color3.new(0, 0, 0), 0.2), SLATE)
	for _, s in ipairs({ -1, 1 }) do
		blob(model, p.torso, "Flipper", Vector3.new(0.5, 3.4, 1.8), CFrame.new(s * 3.4, -0.6, -1) * CFrame.Angles(0, 0, math.rad(s * 40)), skin, SLATE)
		blob(model, p.torso, "Eye", Vector3.new(0.5, 0.5, 0.3), CFrame.new(s * 2.2, 0.6, -3.6), Color3.fromRGB(240, 240, 230), Enum.Material.Neon, BALL)
	end
	local segs = chain(model, p.torso, "Tentacle_W", 3, CFrame.new(0, 0, 4) * CFrame.Angles(math.rad(-90), 0, 0), 3.0, 3.4, 0.2, skin, SLATE, CFrame.Angles(math.rad(8), 0, 0), BALL)
	local last = segs[#segs]
	for _, s in ipairs({ -1, 1 }) do
		cone(model, last.part, "Fluke", Vector3.new(0.4, 3.4, 2.4), CFrame.new(s * 1.0, -last.len / 2 - 0.8, 0) * CFrame.Angles(math.rad(180), 0, math.rad(s * 55)), skin)
	end
	for _ = 1, 10 do
		blob(model, p.torso, "Barnacle", Vector3.new(0.6, 0.6, 0.6), CFrame.new(math.random(-28, 28) / 10, math.random(-10, 30) / 10, math.random(-40, 30) / 10), Color3.fromRGB(150, 156, 150), SLATE, BALL)
	end
	return model
end

function M.Enemy(kind)
	local builder = ENEMY[kind] or ENEMY.Drowned
	return builder()
end

M.EnemyKinds = { "Drowned", "GhostPirate", "Crocodile", "Shark", "Siren", "Mermaid", "Dinosaur", "Whale" }

return M
