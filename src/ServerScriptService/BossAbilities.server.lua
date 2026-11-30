local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Boss abilities. Each boss uses the abilities listed for it in Roster.
-- Telegraphed attacks show a red zone first: dodge roll through it (the roll makes you invulnerable).
-- Under 30% health a boss enrages: faster casting and movement.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local Roster = require(ReplicatedStorage:WaitForChild("Roster"))
local minionEvent = ServerStorage:WaitForChild("SpawnMinions")

local fogActive = false

local function now()
	return workspace:GetServerTimeNow()
end

local function notice(text)
	workspace:SetAttribute("Notice", text)
	task.delay(5, function()
		if workspace:GetAttribute("Notice") == text then
			workspace:SetAttribute("Notice", "")
		end
	end)
end

local function playerList()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health > 0 then
			table.insert(list, { player = p, root = r, hum = h })
		end
	end
	return list
end

local function flat(a, b)
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function flatDir(from, to)
	local d = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if d.Magnitude < 0.01 then
		return Vector3.new(0, 0, -1)
	end
	return d.Unit
end

local function nearest(position)
	local best, bestDist = nil, math.huge
	for _, e in ipairs(playerList()) do
		local d = (e.root.Position - position).Magnitude
		if d < bestDist then
			best, bestDist = e, d
		end
	end
	return best
end

local function groundPosition(position, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { ignore }
	local result = workspace:Raycast(position + Vector3.new(0, 5, 0), Vector3.new(0, -300, 0), params)
	return result and result.Position or position
end

local function makeZone(shape, size, cframe, color, transparency)
	local zone = Instance.new("Part")
	zone.Shape = shape
	zone.Size = size
	zone.CFrame = cframe
	zone.Anchored = true
	zone.CanCollide = false
	zone.CanTouch = false
	zone.CanQuery = false
	zone.Material = Enum.Material.Neon
	zone.Color = color
	zone.Transparency = transparency or 0.6
	zone.Parent = workspace
	return zone
end

local function fadeZone(zone)
	zone.Color = Color3.fromRGB(255, 255, 255)
	TweenService:Create(zone, TweenInfo.new(0.4), { Transparency = 1 }):Play()
	task.delay(0.5, function()
		zone:Destroy()
	end)
end

local RED = Color3.fromRGB(200, 30, 30)

local function strike(position)
	local pillar = makeZone(Enum.PartType.Cylinder, Vector3.new(70, 3, 3), CFrame.new(position + Vector3.new(0, 35, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(190, 230, 255), 0.1)
	TweenService:Create(pillar, TweenInfo.new(0.35), { Transparency = 1 }):Play()
	task.delay(0.4, function()
		pillar:Destroy()
	end)
end

local function telegraphCircle(center, radius, delay, damage, opts)
	opts = opts or {}
	local zone = makeZone(Enum.PartType.Cylinder, Vector3.new(0.4, radius * 2, radius * 2), CFrame.new(center + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), opts.color or RED)
	task.wait(delay)
	for _, e in ipairs(playerList()) do
		if flat(e.root.Position, center) <= radius and math.abs(e.root.Position.Y - center.Y) < 14 then
			e.hum:TakeDamage(damage)
		end
	end
	if opts.strike then
		strike(center)
	end
	fadeZone(zone)
end

local function telegraphBox(origin, dir, length, width, delay, damage, color)
	local mid = origin + dir * (length / 2)
	local at = Vector3.new(mid.X, origin.Y + 0.3, mid.Z)
	local zone = makeZone(Enum.PartType.Block, Vector3.new(width, 0.4, length), CFrame.lookAt(at, at + dir), color or RED)
	task.wait(delay)
	for _, e in ipairs(playerList()) do
		local rel = e.root.Position - origin
		local along = rel.X * dir.X + rel.Z * dir.Z
		local side = math.abs(rel.X * (-dir.Z) + rel.Z * dir.X)
		if along >= 0 and along <= length and side <= width / 2 then
			e.hum:TakeDamage(damage)
		end
	end
	fadeZone(zone)
end

local function reachOf(c)
	return c.def.reach or 7
end

-- ===================== the abilities =====================
local A = {}

function A.Slam(c)
	notice("Brace yourselves!")
	telegraphCircle(c.foot, reachOf(c) * 1.6 + 6, 1.5, c.damage)
end

function A.Summon(c)
	notice("It calls for help!")
	minionEvent:Fire(4 + math.floor(c.day / 15), c.def.summon or "GhostPirate")
end

function A.Rush(c)
	local target = nearest(c.root.Position)
	if not target then return end
	notice("It charges!")
	local base = c.boss:GetAttribute("BaseSpeed") or 12
	c.hum.WalkSpeed = base * 2.8
	c.hum:MoveTo(target.root.Position)
	task.wait(1.8)
	if c.hum.Parent then
		c.hum.WalkSpeed = base
	end
	if c.root.Parent then
		for _, e in ipairs(playerList()) do
			if (e.root.Position - c.root.Position).Magnitude < reachOf(c) + 4 then
				e.hum:TakeDamage(c.damage * 1.4)
			end
		end
	end
end

local function fog(seconds)
	if fogActive then return end
	fogActive = true
	local original = Lighting.FogEnd
	TweenService:Create(Lighting, TweenInfo.new(2), { FogEnd = 90 }):Play()
	task.wait(seconds)
	TweenService:Create(Lighting, TweenInfo.new(3), { FogEnd = original }):Play()
	task.wait(3)
	fogActive = false
end

function A.Fog(c)
	notice("A thick fog rolls in!")
	fog(10)
end

function A.Mist(c)
	notice("Black mist rises. Everything slows.")
	for _, e in ipairs(playerList()) do
		e.player:SetAttribute("SlowUntil", now() + 8)
	end
	fog(8)
end

function A.Roar(c)
	notice("A roar shakes the island!")
	workspace:SetAttribute("ShakeAt", now())
	for _, e in ipairs(playerList()) do
		if (e.root.Position - c.root.Position).Magnitude < 55 then
			e.player:SetAttribute("SlowUntil", now() + 5)
			e.hum:TakeDamage(c.damage * 0.3)
		end
	end
end

function A.Maw(c)
	local target = nearest(c.root.Position)
	if not target then return end
	notice("The maw opens!")
	telegraphCircle(target.root.Position, 12 + reachOf(c) / 3, 1.3, c.damage * 1.3)
end

function A.Heads(c)
	local target = nearest(c.root.Position)
	if not target then return end
	notice("Six heads strike!")
	local origin = target.root.Position
	for i = 1, 6 do
		local a = math.random() * math.pi * 2
		local r = math.random(4, 18)
		local pos = origin + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		task.spawn(telegraphCircle, pos, 7, 1.1 + i * 0.15, c.damage * 0.7)
	end
end

function A.TentacleLash(c)
	local list = playerList()
	if #list == 0 then return end
	notice("Tentacles lash out!")
	for i = 1, math.min(3, #list) do
		local target = list[math.random(#list)]
		local dir = flatDir(c.foot, target.root.Position)
		task.spawn(telegraphBox, c.foot, dir, 60, 7, 1.4, c.damage)
	end
end

function A.Spit(c)
	local target = nearest(c.root.Position)
	if not target then return end
	notice("Venom!")
	local to = target.root.Position
	local orb = makeZone(Enum.PartType.Ball, Vector3.new(3, 3, 3), CFrame.new(c.root.Position + Vector3.new(0, reachOf(c), 0)), Color3.fromRGB(150, 255, 100), 0.1)
	TweenService:Create(orb, TweenInfo.new(1.2, Enum.EasingStyle.Quad), { Position = Vector3.new(to.X, to.Y + 2, to.Z) }):Play()
	task.delay(1.3, function()
		orb:Destroy()
	end)
	telegraphCircle(Vector3.new(to.X, c.foot.Y, to.Z), 9, 1.3, c.damage * 0.9, { color = Color3.fromRGB(90, 200, 60) })
end

function A.Regenerate(c)
	if c.hum.Health >= c.hum.MaxHealth * 0.9 then return end
	notice("Its wounds close!")
	c.hum.Health = math.min(c.hum.MaxHealth, c.hum.Health + c.hum.MaxHealth * 0.06)
end

function A.Whirlpool(c)
	notice("A whirlpool opens!")
	local zone = makeZone(Enum.PartType.Cylinder, Vector3.new(0.4, 110, 110), CFrame.new(c.foot + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(60, 170, 200), 0.7)
	local t0 = now()
	local lastDamage = 0
	while now() - t0 < 5 and c.hum.Health > 0 do
		for _, e in ipairs(playerList()) do
			local d = flat(e.root.Position, c.foot)
			if d < 55 then
				local dir = flatDir(e.root.Position, c.foot)
				local v = e.root.AssemblyLinearVelocity + dir * 9
				if Vector3.new(v.X, 0, v.Z).Magnitude > 38 then
					v = Vector3.new(dir.X * 38, v.Y, dir.Z * 38)
				end
				e.root.AssemblyLinearVelocity = v
				if d < 10 and now() - lastDamage > 0.5 then
					e.hum:TakeDamage(c.damage * 0.25)
				end
			end
		end
		if now() - lastDamage > 0.5 then
			lastDamage = now()
		end
		task.wait(0.1)
	end
	fadeZone(zone)
end

function A.TidalWave(c)
	notice("A wave builds on the horizon!")
	local angle = math.random() * math.pi * 2
	local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
	local perp = Vector3.new(-dir.Z, 0, dir.X)
	local startPos = dir * -170
	local endPos = dir * 170
	local y = c.foot.Y

	local strip = makeZone(Enum.PartType.Block, Vector3.new(8, 0.4, 340), CFrame.lookAt(Vector3.new(0, y + 0.3, 0), Vector3.new(dir.X, y + 0.3, dir.Z)), RED, 0.7)
	task.wait(2)
	fadeZone(strip)

	local wave = makeZone(Enum.PartType.Block, Vector3.new(170, 14, 8), CFrame.lookAt(Vector3.new(startPos.X, y + 7, startPos.Z), Vector3.new(startPos.X + dir.X, y + 7, startPos.Z + dir.Z)), Color3.fromRGB(60, 150, 200), 0.35)
	wave.CanCollide = false
	local tween = TweenService:Create(wave, TweenInfo.new(6, Enum.EasingStyle.Linear), { Position = Vector3.new(endPos.X, y + 7, endPos.Z) })
	tween:Play()
	local hit = {}
	local t0 = now()
	while now() - t0 < 6.2 do
		local wp = wave.Position
		for _, e in ipairs(playerList()) do
			if not hit[e.player] then
				local rel = e.root.Position - wp
				local along = rel.X * dir.X + rel.Z * dir.Z
				local side = math.abs(rel.X * perp.X + rel.Z * perp.Z)
				if math.abs(along) < 6 and side < 85 and e.root.Position.Y < y + 16 then
					hit[e.player] = true
					e.hum:TakeDamage(c.damage * 1.1)
					e.root.AssemblyLinearVelocity = dir * 50 + Vector3.new(0, 25, 0)
				end
			end
		end
		task.wait(0.1)
	end
	wave:Destroy()
end

function A.Lightning(c)
	local list = playerList()
	if #list == 0 then return end
	notice("The sky splits!")
	for _ = 1, 3 + math.floor(c.day / 30) do
		local target = list[math.random(#list)]
		local pos = target.root.Position
		task.spawn(telegraphCircle, Vector3.new(pos.X, c.foot.Y, pos.Z), 7, 1.5, c.damage * 0.8, { strike = true, color = Color3.fromRGB(120, 170, 255) })
		task.wait(0.2)
	end
end

function A.FireBreath(c)
	local target = nearest(c.root.Position)
	if not target then return end
	notice("It draws a breath of fire!")
	local dir = flatDir(c.foot, target.root.Position)
	telegraphBox(c.foot, dir, 55, 20, 1.3, c.damage * 0.9, Color3.fromRGB(255, 120, 30))
end

function A.SqueezeRing(c)
	notice("The serpent tightens around the island!")
	local center = Vector3.new(0, c.foot.Y, 0)
	local outer = makeZone(Enum.PartType.Cylinder, Vector3.new(0.4, 170, 170), CFrame.new(center + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), RED, 0.65)
	local inner = makeZone(Enum.PartType.Cylinder, Vector3.new(0.5, 52, 52), CFrame.new(center + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(60, 150, 140), 0.6)
	task.wait(2.4)
	for _, e in ipairs(playerList()) do
		local d = flat(e.root.Position, center)
		if d > 26 and d < 85 then
			e.hum:TakeDamage(c.damage)
		end
	end
	fadeZone(outer)
	fadeZone(inner)
end

function A.Madness(c)
	notice("Your mind frays.")
	for _, e in ipairs(playerList()) do
		e.player:SetAttribute("MadnessUntil", now() + 10)
		e.player:SetAttribute("Stamina", math.max(0, (e.player:GetAttribute("Stamina") or 0) - 40))
	end
end

-- ===================== boss loop =====================
local function runBoss(boss)
	local id = boss:GetAttribute("BossId")
	local def = id and Roster.Bosses[id]
	local hum = boss:FindFirstChildOfClass("Humanoid")
	local root = boss:FindFirstChild("HumanoidRootPart")
	if not (def and hum and root) then return end

	boss:SetAttribute("BaseSpeed", hum.WalkSpeed)
	local abilities = def.abilities
	local cooldown = def.cooldown or 8

	task.wait(4)
	while hum.Health > 0 and boss.Parent do
		local enraged = hum.Health < hum.MaxHealth * 0.3
		if enraged and not boss:GetAttribute("Enraged") then
			boss:SetAttribute("Enraged", true)
			boss:SetAttribute("BaseSpeed", (boss:GetAttribute("BaseSpeed") or 12) * 1.25)
			hum.WalkSpeed = boss:GetAttribute("BaseSpeed")
			notice(def.name .. " is enraged!")
		end

		task.wait(enraged and cooldown * 0.6 or cooldown)
		if hum.Health <= 0 or not boss.Parent then break end

		local name = abilities[math.random(#abilities)]
		local fn = A[name]
		if fn then
			local ctx = {
				boss = boss,
				hum = hum,
				root = root,
				def = def,
				damage = def.damage,
				day = workspace:GetAttribute("Night") or 10,
				foot = groundPosition(root.Position, boss),
			}
			task.spawn(function()
				local ok, err = pcall(fn, ctx)
				if not ok then
					warn("Boss ability " .. name .. " failed: " .. tostring(err))
				end
			end)
		end
	end
end

CollectionService:GetInstanceAddedSignal("Enemy"):Connect(function(enemy)
	if enemy:GetAttribute("Boss") then
		task.spawn(runBoss, enemy)
	end
end)
