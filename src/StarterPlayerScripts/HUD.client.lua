-- Game HUD: day/night, the light's health, notices, end screen and "Return to Port".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Game" then return end
local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer
local lighthouse = workspace:WaitForChild("Lighthouse")
local health = lighthouse:WaitForChild("Health")
local returnRemote = ReplicatedStorage:WaitForChild("ReturnToHub")
local MAX_HEALTH = 1000

local gui = new("ScreenGui", { Name = "HudGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10 }, player:WaitForChild("PlayerGui"))
UI.Vignette(gui, 0.6)

local info = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.new(0, 380, 0, 40),
	Font = UI.TitleFont,
	TextColor3 = C.Bone,
	TextScaled = true,
	Text = "",
}, gui)
new("UITextSizeConstraint", { MaxTextSize = 34 }, info)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2 }, info)

local sub = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 48),
	Size = UDim2.new(0, 320, 0, 22),
	Font = UI.BodyFont,
	TextColor3 = C.Gold,
	TextScaled = true,
	Text = "",
}, gui)
new("UITextSizeConstraint", { MaxTextSize = 15 }, sub)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5 }, sub)

local lightBar = UI.Bar(gui, { Size = UDim2.new(0, 300, 0, 16), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 76), Color = C.Gold, Label = "THE LIGHT" })

local noticeLabel = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 100),
	Size = UDim2.new(0, 440, 0, 28),
	Font = UI.BodyFont,
	TextColor3 = Color3.fromRGB(226, 196, 130),
	TextScaled = true,
	Text = "",
}, gui)
new("UITextSizeConstraint", { MaxTextSize = 18 }, noticeLabel)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5 }, noticeLabel)

workspace:GetAttributeChangedSignal("Notice"):Connect(function()
	noticeLabel.Text = workspace:GetAttribute("Notice") or ""
end)

local function updateHealth()
	local pct = math.clamp(health.Value / MAX_HEALTH, 0, 1)
	lightBar.Set(pct, pct > 0.3 and C.Gold or C.Blood)
end
health.Changed:Connect(updateHealth)
updateHealth()

-- ===== end screen =====
local overlay = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 20, BorderSizePixel = 0 }, gui)
UI.Fog(overlay, 3)
local barTop = new("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 21 }, overlay)
local barBottom = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 21 }, overlay)
local endText = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.45, 0),
	Size = UDim2.new(0.9, 0, 0.2, 0),
	Font = UI.TitleFont,
	TextScaled = true,
	TextTransparency = 1,
	Text = "",
	ZIndex = 22,
}, overlay)
new("UITextSizeConstraint", { MaxTextSize = 90 }, endText)
local endStroke = new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 3, Transparency = 1 }, endText)
local endSub = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.6, 0),
	Size = UDim2.new(0.7, 0, 0.06, 0),
	Font = UI.BodyFont,
	TextColor3 = Color3.fromRGB(190, 184, 166),
	TextScaled = true,
	TextTransparency = 1,
	Text = "",
	ZIndex = 22,
}, overlay)
new("UITextSizeConstraint", { MaxTextSize = 20 }, endSub)

local function showEnd(text, color, subtext)
	overlay.Visible = true
	endText.Text = text
	endText.TextColor3 = color
	endSub.Text = subtext
	UI.tween(overlay, 2.5, { BackgroundTransparency = 0.3 })
	UI.tween(barTop, 2, { Size = UDim2.new(1, 0, 0.12, 0) })
	UI.tween(barBottom, 2, { Size = UDim2.new(1, 0, 0.12, 0) })
	UI.tween(endText, 3, { TextTransparency = 0 })
	UI.tween(endStroke, 3, { Transparency = 0 })
	UI.tween(endSub, 3.5, { TextTransparency = 0 })
end

local function refresh()
	local phase = workspace:GetAttribute("Phase")
	local night = workspace:GetAttribute("Night") or 1
	local total = workspace:GetAttribute("TotalNights") or 100

	if phase == "Intro" then
		info.Text = "Lighthouse Guard Assigned"
		sub.Text = "Keep the light burning."
	elseif phase == "Day" then
		info.Text = string.format("Day %d / %d", night, total)
		sub.Text = string.format("Night falls in %ds", workspace:GetAttribute("Timer") or 0)
	elseif phase == "Night" then
		info.Text = string.format("Night %d / %d", night, total)
		sub.Text = string.format("Things left in the water: %d", workspace:GetAttribute("Enemies") or 0)
	elseif phase == "Story" then
		info.Text = "The Letter"
		sub.Text = "Tap Skip to jump ahead."
	elseif phase == "Race" then
		info.Text = "Your Blood"
		sub.Text = "The sea decides what you are."
	elseif phase == "Lore" then
		info.Text = "Something stirs below"
		sub.Text = "A legend is about to rise."
	elseif phase == "Rescue" then
		info.Text = "The rescue ship has come"
		sub.Text = string.format("Reach the dock: %ds", workspace:GetAttribute("Timer") or 0)
	elseif phase == "GameOver" then
		info.Text = "The light has gone out"
		sub.Text = ""
		showEnd("LIGHTHOUSE LOST", Color3.fromRGB(170, 36, 36), "The sea keeps what it takes.")
	elseif phase == "Victory" then
		info.Text = "Dawn breaks"
		sub.Text = ""
		showEnd("DAWN RETURNS", Color3.fromRGB(222, 188, 100), "You kept the light burning.")
	end
end

for _, name in ipairs({ "Phase", "Night", "Timer", "Enemies", "TotalNights" }) do
	workspace:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()

-- ===== Return to Port =====
local leaveGui = new("ScreenGui", { Name = "HudLeave", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 11 }, player:WaitForChild("PlayerGui"))
local leaveBtn = UI.Button(leaveGui, "Return to Port", { Style = "Danger", Size = UDim2.new(0, 160, 0, 32), Position = UDim2.new(0, 10, 0, 8), MaxTextSize = 18 })
local armed = false
leaveBtn.Activated:Connect(function()
	if armed then
		returnRemote:FireServer()
		leaveBtn.Text = "Setting sail..."
		return
	end
	armed = true
	leaveBtn.Text = "Tap again to leave"
	task.delay(3, function()
		if armed and leaveBtn.Text == "Tap again to leave" then
			armed = false
			leaveBtn.Text = "Return to Port"
		end
	end)
end)

-- ===== Shaders toggle =====
local fastRemote = ReplicatedStorage:WaitForChild("SetFastMode")
local shaderBtn = UI.Button(leaveGui, "Shaders: Rich", { Style = "Primary", Size = UDim2.new(0, 160, 0, 32), Position = UDim2.new(0, 10, 0, 46), MaxTextSize = 18 })
local function refreshShader()
	shaderBtn.Text = (player:GetAttribute("FastMode") == true) and "Shaders: Faster" or "Shaders: Rich"
end
player:GetAttributeChangedSignal("FastMode"):Connect(refreshShader)
refreshShader()
shaderBtn.Activated:Connect(function()
	fastRemote:FireServer(not (player:GetAttribute("FastMode") == true))
end)
