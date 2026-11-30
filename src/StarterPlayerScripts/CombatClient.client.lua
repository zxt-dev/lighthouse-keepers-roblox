-- Health and stamina bars, Attack and Dodge buttons (mobile) and keys (PC).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Game" then return end
local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local new = UI.new

local player = Players.LocalPlayer
local attackEvent = ReplicatedStorage:WaitForChild("Attack")
local dodgeEvent = ReplicatedStorage:WaitForChild("Dodge")

local gui = new("ScreenGui", { Name = "CombatGui", ResetOnSpawn = false, DisplayOrder = 9 }, player:WaitForChild("PlayerGui"))

local healthBar = UI.Bar(gui, { Size = UDim2.new(0, 260, 0, 12), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -44), Color = Color3.fromRGB(150, 34, 34) })
local staminaBar = UI.Bar(gui, { Size = UDim2.new(0, 220, 0, 9), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -28), Color = Color3.fromRGB(78, 140, 86) })

local function updateStamina()
	staminaBar.Set((player:GetAttribute("Stamina") or 0) / 100)
end
player:GetAttributeChangedSignal("Stamina"):Connect(updateStamina)
updateStamina()

local function hookCharacter(char)
	local hum = char:WaitForChild("Humanoid")
	local function update()
		healthBar.Set(hum.Health / math.max(hum.MaxHealth, 1))
	end
	hum.HealthChanged:Connect(update)
	update()
end
if player.Character then
	task.spawn(hookCharacter, player.Character)
end
player.CharacterAdded:Connect(hookCharacter)

local attackBtn = UI.RoundButton(gui, "Strike", { Size = UDim2.new(0, 78, 0, 78), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -70, 1, -190), MaxTextSize = 20 })
local dodgeBtn = UI.RoundButton(gui, "Roll", { Size = UDim2.new(0, 78, 0, 78), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -160, 1, -130), MaxTextSize = 20 })
attackBtn.Activated:Connect(function()
	attackEvent:FireServer()
end)
dodgeBtn.Activated:Connect(function()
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
