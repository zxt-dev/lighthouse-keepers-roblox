local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Main game loop: days, nights, bosses, ships, rescue.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ModelBuilder = require(ReplicatedStorage:WaitForChild("ModelBuilder"))

-- SETTINGS
local TOTAL_DAYS = 100
local BOSS_EVERY = 10
local DAY_LENGTH = 60
local INTRO_TIME = 10
local RESCUE_TIME = 60
local SHIP_TRAVEL = 45
local SHIP_LIGHT_RANGE = 400
local SHIP_LIGHT_ANGLE = 30
local SHIP_SAFE_RATIO = 0.5
local CRASH_LIGHTHOUSE_DAMAGE = 100
local CRASH_RESOURCE_LOSS = 0.5
local SHIP_REWARD = { Wood = 5, Scrap = 3, Food = 2 }

local spawns = workspace:WaitForChild("Spawns"):GetChildren()
local lighthouse = workspace:WaitForChild("Lighthouse")
local lighthouseHealth = lighthouse:WaitForChild("Health")
local lamp = workspace:WaitForChild("Lamp")
local shipPath = workspace:WaitForChild("ShipPath")
local dock = workspace:WaitForChild("Dock")
local template = ServerStorage:WaitForChild("SeaCreature")
local bossFolder = ServerStorage:WaitForChild("Bosses")

local alive = 0
local pendingShips = 0
local currentOpts = { health = 50, damage = 10, lhDamage = 5 }

local function flatDistance(a, b)
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- move a Model smoothly (works for anchored models)
local function tweenModel(model, targetCF, seconds)
	local value = Instance.new("CFrameValue")
	value.Value = model:GetPivot()
	local conn = value.Changed:Connect(function(cf)
		model:PivotTo(cf)
	end)
	local tween = TweenService:Create(value, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Value = targetCF })
	tween.Completed:Connect(function()
		conn:Disconnect()
		value:Destroy()
	end)
	tween:Play()
	return tween
end

-- Bosses fire this event to summon minions
local minionEvent = ServerStorage:FindFirstChild("SpawnMinions")
if not minionEvent then
	minionEvent = Instance.new("BindableEvent")
	minionEvent.Name = "SpawnMinions"
	minionEvent.Parent = ServerStorage
end

-- On-screen notices
local noticeId = 0
local function notice(text)
	noticeId += 1
	local id = noticeId
	workspace:SetAttribute("Notice", text)
	task.delay(6, function()
		if noticeId == id then workspace:SetAttribute("Notice", "") end
	end)
end

local function bossReward()
	for _, p in ipairs(Players:GetPlayers()) do
		p:SetAttribute("Wood", (p:GetAttribute("Wood") or 0) + 10)
		p:SetAttribute("Scrap", (p:GetAttribute("Scrap") or 0) + 5)
		p:SetAttribute("Food", (p:GetAttribute("Food") or 0) + 2)
	end
	notice("Boss defeated! Supplies recovered.")
end

-- Enemies
local function spawnEnemy(opts)
	local point = spawns[math.random(#spawns)]
	local enemy = (opts.template or template):Clone()
	if opts.scale then enemy:ScaleTo(opts.scale) end
	enemy:PivotTo(point.CFrame + Vector3.new(0, 8, 0))
	enemy:SetAttribute("Boss", opts.isBoss or false)
	enemy.Parent = workspace
	CollectionService:AddTag(enemy, "Enemy")

	local hum = enemy:FindFirstChildOfClass("Humanoid")
	local root = enemy:FindFirstChild("HumanoidRootPart")
	hum.MaxHealth = opts.health
	hum.Health = opts.health
	alive += 1

	local reach = opts.isBoss and 13 or 7

	hum.Died:Connect(function()
		alive -= 1
		if opts.isBoss then
			bossReward()
		end
		for _, d in ipairs(enemy:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
				TweenService:Create(d, TweenInfo.new(2.5), { Transparency = 1 }):Play()
			end
		end
		task.wait(3)
		enemy:Destroy()
	end)

	task.spawn(function()
		while hum.Health > 0 and enemy.Parent do
			local towerPoint = Vector3.new(lighthouse.Position.X, root.Position.Y, lighthouse.Position.Z)
			local targetPos = towerPoint
			local nearestHum, nearestRoot, nearestDist = nil, nil, 25

			for _, p in ipairs(Players:GetPlayers()) do
				local c = p.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if r and h and h.Health > 0 then
					local d = (r.Position - root.Position).Magnitude
					if d < nearestDist then
						nearestDist = d
						nearestHum = h
						nearestRoot = r
						targetPos = r.Position
					end
				end
			end

			hum:MoveTo(targetPos)

			if nearestHum and nearestDist < reach then
				enemy:SetAttribute("AttackAt", workspace:GetServerTimeNow())
				task.wait(0.35)
				if hum.Health > 0 and nearestRoot.Parent and (nearestRoot.Position - root.Position).Magnitude < reach + 2 then
					nearestHum:TakeDamage(opts.damage)
				end
				task.wait(1.1)
			elseif flatDistance(root.Position, lighthouse.Position) < reach + 9 then
				enemy:SetAttribute("AttackAt", workspace:GetServerTimeNow())
				task.wait(0.35)
				lighthouseHealth.Value = math.max(0, lighthouseHealth.Value - opts.lhDamage)
				task.wait(1.1)
			else
				task.wait(0.5)
			end
		end
	end)
end

minionEvent.Event:Connect(function(n)
	for _ = 1, math.clamp(n or 3, 1, 12) do
		spawnEnemy(currentOpts)
		task.wait(0.5)
	end
end)

-- Ships
local function shipLost()
	lighthouseHealth.Value = math.max(0, lighthouseHealth.Value - CRASH_LIGHTHOUSE_DAMAGE)
	for _, p in ipairs(Players:GetPlayers()) do
		for _, item in ipairs({ "Wood", "Scrap" }) do
			local v = p:GetAttribute(item) or 0
			p:SetAttribute(item, math.floor(v * (1 - CRASH_RESOURCE_LOSS)))
		end
	end
	notice("A ship crashed! Supplies lost.")
end

local function shipSaved()
	for _, p in ipairs(Players:GetPlayers()) do
		for item, amount in pairs(SHIP_REWARD) do
			p:SetAttribute(item, (p:GetAttribute(item) or 0) + amount)
		end
	end
	notice("Ship saved! Sailors send supplies.")
end

local function runShip()
	local startPos = Vector3.new(shipPath.Start.Position.X, 0.6, shipPath.Start.Position.Z)
	local endPos = Vector3.new(shipPath.End.Position.X, 0.6, shipPath.End.Position.Z)

	local ship = ModelBuilder.Ship()
	ship:PivotTo(CFrame.lookAt(startPos, endPos))
	ship.Parent = workspace

	local tween = tweenModel(ship, CFrame.lookAt(endPos, endPos + (endPos - startPos)), SHIP_TRAVEL)
	local done = false
	tween.Completed:Connect(function()
		done = true
	end)
	notice("A ship is passing! Light it up!")

	local litTicks, totalTicks = 0, 0
	while not done do
		task.wait(0.5)
		totalTicks += 1
		if lamp:GetAttribute("Operated") then
			local shipPos = ship:GetPivot().Position
			local toShip = shipPos - lamp.Position
			if toShip.Magnitude <= SHIP_LIGHT_RANGE then
				local look = lamp.CFrame.LookVector
				local angle = math.deg(math.acos(math.clamp(look:Dot(toShip.Unit), -1, 1)))
				if angle <= SHIP_LIGHT_ANGLE then litTicks += 1 end
			end
		end
	end

	ship:Destroy()
	if litTicks / math.max(totalTicks, 1) >= SHIP_SAFE_RATIO then
		shipSaved()
	else
		shipLost()
	end
	pendingShips -= 1
end

-- Main game
repeat task.wait(0.5) until workspace:GetAttribute("SaveReady")
repeat task.wait(0.5) until #Players:GetPlayers() >= 1
local startDay = workspace:GetAttribute("StartDay") or 1

workspace:SetAttribute("TotalNights", TOTAL_DAYS)
workspace:SetAttribute("Night", startDay)
workspace:SetAttribute("Timer", 0)
workspace:SetAttribute("Enemies", 0)
workspace:SetAttribute("Notice", "")

task.spawn(function()
	while true do
		workspace:SetAttribute("Enemies", alive)
		task.wait(0.5)
	end
end)

if startDay == 1 then
	workspace:SetAttribute("Phase", "Intro")
	task.wait(INTRO_TIME)
end

local won = true

for day = startDay, TOTAL_DAYS do
	workspace:SetAttribute("Night", day)
	workspace:SetAttribute("Phase", "Day")
	TweenService:Create(Lighting, TweenInfo.new(5), { ClockTime = 15 }):Play()

	for t = DAY_LENGTH, 1, -1 do
		workspace:SetAttribute("Timer", t)
		task.wait(1)
	end
	workspace:SetAttribute("Timer", 0)

	workspace:SetAttribute("Phase", "Night")
	TweenService:Create(Lighting, TweenInfo.new(5), { ClockTime = 0 }):Play()

	local isBoss = day % BOSS_EVERY == 0
	local healthMult = 1 + day * 0.04
	local damage = 10 + math.floor(day / 10) * 2
	local count = math.min(4 + math.floor(day * 0.4), 30) + #Players:GetPlayers() * 2
	if isBoss then count = math.floor(count / 2) end
	currentOpts = { health = 50 * healthMult, damage = damage, lhDamage = 5 }

	-- ships
	local shipCount = 1 + math.floor(day / 25)
	pendingShips = shipCount
	for i = 1, shipCount do
		task.delay(8 + (i - 1) * 30, runShip)
	end

	-- boss
	if isBoss then
		notice("A boss rises from the sea!")
		local bossTemplate = bossFolder:FindFirstChild("Boss_" .. day)
		spawnEnemy({
			template = bossTemplate,
			scale = if bossTemplate then nil else 2.5,
			health = 1500 + day * 60,
			damage = damage * 2.5,
			lhDamage = 30,
			isBoss = true,
		})
	end

	-- normal enemies
	for _ = 1, count do
		if lighthouseHealth.Value <= 0 then break end
		spawnEnemy(currentOpts)
		task.wait(2)
	end

	repeat
		task.wait(1)
	until (alive <= 0 and pendingShips <= 0) or lighthouseHealth.Value <= 0

	if lighthouseHealth.Value <= 0 then
		won = false
		break
	end
end

if won then
	workspace:SetAttribute("Phase", "Rescue")
	notice("A rescue ship has arrived at the dock!")

	local rescue = ModelBuilder.Ship()
	local ground = Vector3.new(dock.Position.X, 0.6, dock.Position.Z)
	rescue:PivotTo(CFrame.new(ground + Vector3.new(0, 0, 280)))
	rescue.Parent = workspace
	tweenModel(rescue, CFrame.new(ground + Vector3.new(0, 0, 38)), 20)

	for t = RESCUE_TIME, 1, -1 do
		workspace:SetAttribute("Timer", t)
		task.wait(1)
	end

	local escaped = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if root and flatDistance(root.Position, dock.Position) <= 60 then
			p:SetAttribute("Escaped", true)
			escaped += 1
		end
	end
	notice(string.format("%d player(s) escaped the island!", escaped))
	tweenModel(rescue, CFrame.new(ground + Vector3.new(0, 0, 320)), 25)
	workspace:SetAttribute("Phase", "Victory")
else
	workspace:SetAttribute("Phase", "GameOver")
end
