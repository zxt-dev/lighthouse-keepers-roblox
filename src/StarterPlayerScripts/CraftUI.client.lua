-- Resource counter and craft buttons.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local craftEvent = ReplicatedStorage:WaitForChild("Craft")

local gui = Instance.new("ScreenGui")
gui.Name = "CraftGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 170)
frame.Position = UDim2.new(0, 10, 0.5, -85)
frame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
frame.BackgroundTransparency = 0.2
frame.Parent = gui

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 0, 50)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(220, 220, 220)
label.TextScaled = true
label.Parent = frame

local function makeButton(text, y, recipe)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -10, 0, 50)
	b.Position = UDim2.new(0, 5, 0, y)
	b.Text = text
	b.TextScaled = true
	b.BackgroundColor3 = Color3.fromRGB(70, 75, 90)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Parent = frame
	b.Activated:Connect(function()
		craftEvent:FireServer(recipe)
	end)
end

makeButton("Repair (10W 5S)", 55, "Repair")
makeButton("Trap (5W 3S)", 110, "SpikeTrap")

local function refresh()
	label.Text = string.format("Wood %d | Scrap %d | Food %d",
		player:GetAttribute("Wood") or 0,
		player:GetAttribute("Scrap") or 0,
		player:GetAttribute("Food") or 0)
end

for _, name in ipairs({ "Wood", "Scrap", "Food" }) do
	player:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()
