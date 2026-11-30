local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Before each boss fight: a riddle about the creature that is coming. Can you guess it?
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer
local gui = new("ScreenGui", { Name = "LoreGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 58, Enabled = false }, player:WaitForChild("PlayerGui"))
local shade = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
UI.Fog(shade, 3)
UI.Vignette(shade, 0.1)

local title = new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.3, 0), Size = UDim2.new(0.8, 0, 0.16, 0), Font = UI.TitleFont, TextColor3 = Color3.fromRGB(170, 40, 40), TextScaled = true, TextTransparency = 1, Text = "???" }, shade)
new("UITextSizeConstraint", { MaxTextSize = 90 }, title)
local stroke = new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 3, Transparency = 1 }, title)
local text = new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.45, 0), Size = UDim2.new(0.7, 0, 0.26, 0), Font = UI.BodyFont, TextColor3 = C.Bone, TextScaled = true, TextWrapped = true, TextTransparency = 1, Text = "" }, shade)
new("UITextSizeConstraint", { MaxTextSize = 24 }, text)
local foot = new("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.78, 0), Size = UDim2.new(0.6, 0, 0.05, 0), Font = UI.BodyFont, TextColor3 = Color3.fromRGB(150, 144, 128), TextScaled = true, TextTransparency = 1, Text = "Something stirs below the water. Who do you think it is?" }, shade)
new("UITextSizeConstraint", { MaxTextSize = 16 }, foot)

local function show()
	title.Text = workspace:GetAttribute("LoreTitle") or "???"
	text.Text = workspace:GetAttribute("LoreText") or ""
	gui.Enabled = true
	UI.tween(shade, 1.5, { BackgroundTransparency = 0.35 })
	UI.tween(title, 2, { TextTransparency = 0 })
	UI.tween(stroke, 2, { Transparency = 0 })
	UI.tween(text, 2.5, { TextTransparency = 0 })
	UI.tween(foot, 3, { TextTransparency = 0 })
end

local function hide()
	if not gui.Enabled then return end
	UI.tween(shade, 1, { BackgroundTransparency = 1 })
	UI.tween(title, 1, { TextTransparency = 1 })
	UI.tween(stroke, 1, { Transparency = 1 })
	UI.tween(text, 1, { TextTransparency = 1 })
	UI.tween(foot, 1, { TextTransparency = 1 })
	task.delay(1.1, function()
		if workspace:GetAttribute("Phase") ~= "Lore" then
			gui.Enabled = false
		end
	end)
end

workspace:GetAttributeChangedSignal("Phase"):Connect(function()
	if workspace:GetAttribute("Phase") == "Lore" then
		show()
	else
		hide()
	end
end)
