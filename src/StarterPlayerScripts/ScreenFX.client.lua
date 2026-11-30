local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Screen effects: boss roars shake the camera, madness warps your view.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
while not workspace.CurrentCamera do
	task.wait()
end
local camera = workspace.CurrentCamera

local blur = Instance.new("BlurEffect")
blur.Name = "MadnessBlur"
blur.Size = 0
blur.Parent = Lighting
local tint = Instance.new("ColorCorrectionEffect")
tint.Name = "MadnessTint"
tint.Parent = Lighting

RunService:BindToRenderStep("ScreenFX", Enum.RenderPriority.Camera.Value + 2, function()
	local now = workspace:GetServerTimeNow()
	local t = os.clock()

	local mad = (player:GetAttribute("MadnessUntil") or 0) > now
	blur.Size = mad and (6 + math.sin(t * 2) * 4) or 0
	tint.TintColor = mad and Color3.fromRGB(190, 150, 230) or Color3.new(1, 1, 1)
	tint.Saturation = mad and -0.4 or 0

	local offset = CFrame.new()
	local shakeAt = workspace:GetAttribute("ShakeAt")
	if shakeAt and now - shakeAt < 0.8 then
		local strength = (1 - (now - shakeAt) / 0.8) * 0.8
		offset = CFrame.new((math.random() - 0.5) * strength, (math.random() - 0.5) * strength, 0)
	end
	if mad then
		offset = offset * CFrame.Angles(0, 0, math.sin(t * 3) * 0.05)
	end
	if offset ~= CFrame.new() then
		camera.CFrame = camera.CFrame * offset
	end
end)
