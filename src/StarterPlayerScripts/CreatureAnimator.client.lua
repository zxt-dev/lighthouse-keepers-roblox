local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Animates enemy and boss joints on each player's own screen (walking, breathing, attacks, tentacles).
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local rigs = {}

local function setup(model)
	if rigs[model] then return end
	local data = { motors = {}, tentacles = {}, spinners = {}, phase = math.random() * 6 }
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Motor6D") then
			data.motors[d.Name] = d
if string.sub(d.Name, 1, 8) == "Tentacle" then
				table.insert(data.tentacles, d)
			elseif string.sub(d.Name, 1, 4) == "Spin" then
				table.insert(data.spinners, d)
			end
		end
	end
	data.hrp = model:FindFirstChild("HumanoidRootPart")
	rigs[model] = data
end

for _, model in ipairs(CollectionService:GetTagged("Enemy")) do
	setup(model)
end
CollectionService:GetInstanceAddedSignal("Enemy"):Connect(setup)
CollectionService:GetInstanceRemovingSignal("Enemy"):Connect(function(model)
	rigs[model] = nil
end)

local function pose(motor, cf)
	if motor then
		motor.Transform = cf
	end
end

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for model, d in pairs(rigs) do
		if model.Parent and d.hrp and d.hrp.Parent then
			local v = d.hrp.AssemblyLinearVelocity
			local speed = Vector3.new(v.X, 0, v.Z).Magnitude
			local move = math.min(1, speed / 4)
			local ph = t * (3.5 + speed * 0.22) + d.phase
			local swing = math.sin(ph) * 0.75 * move
			local breathe = math.sin(t * 1.6 + d.phase) * 0.05

			pose(d.motors["Left Hip"], CFrame.Angles(swing, 0, 0))
			pose(d.motors["Right Hip"], CFrame.Angles(-swing, 0, 0))

			local raise = 0
			local attackAt = model:GetAttribute("AttackAt")
			if attackAt then
				local since = workspace:GetServerTimeNow() - attackAt
				if since >= 0 and since < 0.55 then
					raise = math.sin((since / 0.55) * math.pi) * 2.1
				end
			end
			pose(d.motors["Left Shoulder"], CFrame.Angles(-swing * 0.8 + raise + breathe, 0, 0))
			pose(d.motors["Right Shoulder"], CFrame.Angles(swing * 0.8 + raise - breathe, 0, 0))
			pose(d.motors["Neck"], CFrame.Angles(breathe * 2 - raise * 0.1, math.sin(t * 0.7 + d.phase) * 0.15, 0))

for i, motor in ipairs(d.tentacles) do
				local s = math.sin(t * 2 + d.phase + i * 0.7)
				motor.Transform = CFrame.Angles(s * 0.28, 0, math.cos(t * 1.7 + i) * 0.18)
			end
			for _, motor in ipairs(d.spinners) do
				motor.Transform = CFrame.Angles(t * 1.8, 0, 0)
			end
		end
	end
end)
