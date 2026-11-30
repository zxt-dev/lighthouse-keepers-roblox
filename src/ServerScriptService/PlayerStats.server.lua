local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Applies your race to your character: health, speed, damage reduction, regeneration, slows.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Races = require(ReplicatedStorage:WaitForChild("Races"))

local BASE_SPEED = 16
local BASE_HEALTH = 100

local function statsOf(player)
	return Races.StatsFor(player:GetAttribute("Race"))
end

local function applyHealth(player, hum)
	local s = statsOf(player)
	local ratio = hum.Health / math.max(hum.MaxHealth, 1)
	hum.MaxHealth = BASE_HEALTH * (1 + s.health)
	hum.Health = hum.MaxHealth * math.clamp(ratio, 0.05, 1)
end

local function onCharacter(player, char)
	local hum = char:WaitForChild("Humanoid")
	local s = statsOf(player)
	hum.MaxHealth = BASE_HEALTH * (1 + s.health)
	hum.Health = hum.MaxHealth

	local last = hum.Health
	hum.HealthChanged:Connect(function(h)
		local reduction = statsOf(player).reduction
		if h < last and reduction > 0 and h > 0 then
			local back = (last - h) * reduction
			last = h
			hum.Health = math.min(hum.MaxHealth, h + back)
		else
			last = h
		end
	end)
end

local function ensureRace(player)
	if player:GetAttribute("Race") then return end
	local phase = workspace:GetAttribute("Phase")
	if phase == nil or phase == "Story" or phase == "Race" then return end -- the game manager rolls these
	Races.Assign(player)
end

local function onPlayer(player)
	player.CharacterAdded:Connect(function(char)
		onCharacter(player, char)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
	player:GetAttributeChangedSignal("Race"):Connect(function()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			applyHealth(player, hum)
		end
	end)
	player:GetAttributeChangedSignal("DataLoaded"):Connect(function()
		if player:GetAttribute("DataLoaded") then
			ensureRace(player)
		end
	end)
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayer(p)
end

-- speed, slows and night regeneration
task.spawn(function()
	while true do
		task.wait(0.25)
		local t = workspace:GetServerTimeNow()
		local night = workspace:GetAttribute("Phase") == "Night"
		for _, player in ipairs(Players:GetPlayers()) do
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local s = statsOf(player)
				local slow = ((player:GetAttribute("SlowUntil") or 0) > t) and 0.65 or 1
				hum.WalkSpeed = BASE_SPEED * (1 + s.speed) * slow
				if night and s.regen > 0 then
					hum.Health = math.min(hum.MaxHealth, hum.Health + s.regen * 0.25)
				end
			end
		end
	end
end)
