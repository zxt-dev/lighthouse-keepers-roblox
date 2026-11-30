-- Supplies panel: resource counts and craft buttons.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Game" then return end
local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer
local craftEvent = ReplicatedStorage:WaitForChild("Craft")

local gui = new("ScreenGui", { Name = "CraftGui", ResetOnSpawn = false, DisplayOrder = 9 }, player:WaitForChild("PlayerGui"))

local panel, content = UI.Panel(gui, {
	Name = "Supplies",
	Size = UDim2.new(0, 230, 0, 200),
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 10, 0.5, 0),
	Title = "Supplies",
	TitleHeight = 40,
	TitleSize = 22,
	Algae = 7,
	AlgaeLength = 26,
	Barnacles = 4,
})

local counts = new("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 28),
	Font = UI.BodyFont,
	TextColor3 = C.Bone,
	TextScaled = true,
	Text = "",
}, content)
new("UITextSizeConstraint", { MaxTextSize = 15 }, counts)

local repairBtn = UI.Button(content, "Repair  (10 W, 5 S)", { Style = "Primary", Size = UDim2.new(1, 0, 0, 38), Position = UDim2.new(0, 0, 0, 34), MaxTextSize = 18 })
local trapBtn = UI.Button(content, "Spike Trap  (5 W, 3 S)", { Style = "Primary", Size = UDim2.new(1, 0, 0, 38), Position = UDim2.new(0, 0, 0, 78), MaxTextSize = 18 })
repairBtn.Activated:Connect(function()
	craftEvent:FireServer("Repair")
end)
trapBtn.Activated:Connect(function()
	craftEvent:FireServer("SpikeTrap")
end)

local function refresh()
	counts.Text = string.format("Wood %d   Scrap %d   Food %d",
		player:GetAttribute("Wood") or 0,
		player:GetAttribute("Scrap") or 0,
		player:GetAttribute("Food") or 0)
end

for _, name in ipairs({ "Wood", "Scrap", "Food" }) do
	player:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()
