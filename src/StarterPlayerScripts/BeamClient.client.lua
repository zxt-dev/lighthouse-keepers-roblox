local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Aims the lamp beam while you operate it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local aimEvent = ReplicatedStorage:WaitForChild("AimBeam")
local controlEvent = ReplicatedStorage:WaitForChild("BeamControl")
local mouse = Players.LocalPlayer:GetMouse()

local operating = false
local last = 0

controlEvent.OnClientEvent:Connect(function(state)
	operating = state
end)

RunService.RenderStepped:Connect(function()
	if operating and tick() - last > 0.1 then
		last = tick()
		aimEvent:FireServer(mouse.Hit.Position)
	end
end)
