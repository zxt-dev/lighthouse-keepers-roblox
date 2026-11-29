-- Stamina bar, Attack and Dodge buttons (mobile) and keys (PC).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local attackEvent = ReplicatedStorage:WaitForChild("Attack")
local dodgeEvent = ReplicatedStorage:WaitForChild("Dodge")

local gui = Instance.new("ScreenGui")
gui.Name = "CombatGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Stamina bar
local barBack = Instance.new("Frame")
barBack.Size = UDim2.new(0, 220, 0, 14)
barBack.Position = UDim2.new(0.5, -110, 1, -40)
barBack.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
barBack.Parent = gui

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(1, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(80, 160, 90)
barFill.BorderSizePixel = 0
barFill.Parent = barBack

local function updateBar()
	local s = player:GetAttribute("Stamina") or 0
	barFill.Size = UDim2.new(math.clamp(s / 100, 0, 1), 0, 1, 0)
end
player:GetAttributeChangedSignal("Stamina"):Connect(updateBar)
updateBar()

-- Buttons (phone friendly)
local function makeButton(text, pos, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 90, 0, 90)
	b.Position = pos
	b.Text = text
	b.TextScaled = true
	b.BackgroundColor3 = Color3.fromRGB(60, 40, 40)
	b.BackgroundTransparency = 0.3
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = b
	b.Activated:Connect(callback)
end

makeButton("Attack", UDim2.new(1, -120, 1, -220), function()
	attackEvent:FireServer()
end)
makeButton("Dodge", UDim2.new(1, -220, 1, -140), function()
	dodgeEvent:FireServer()
end)

-- PC keys: F = attack, Left Shift = dodge
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.F then
		attackEvent:FireServer()
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		dodgeEvent:FireServer()
	end
end)
