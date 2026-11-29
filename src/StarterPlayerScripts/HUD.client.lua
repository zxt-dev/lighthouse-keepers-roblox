-- Day/night info, lighthouse health, notices and end screen.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local lighthouse = workspace:WaitForChild("Lighthouse")
local health = lighthouse:WaitForChild("Health")
local MAX_HEALTH = 1000

local gui = Instance.new("ScreenGui")
gui.Name = "HudGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Top info text
local info = Instance.new("TextLabel")
info.Size = UDim2.new(0, 320, 0, 40)
info.Position = UDim2.new(0.5, -160, 0, 10)
info.BackgroundTransparency = 1
info.TextColor3 = Color3.fromRGB(230, 230, 230)
info.TextStrokeTransparency = 0.5
info.TextScaled = true
info.Font = Enum.Font.GothamBold
info.Parent = gui

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(0, 260, 0, 24)
sub.Position = UDim2.new(0.5, -130, 0, 50)
sub.BackgroundTransparency = 1
sub.TextColor3 = Color3.fromRGB(200, 170, 120)
sub.TextStrokeTransparency = 0.6
sub.TextScaled = true
sub.Font = Enum.Font.Gotham
sub.Parent = gui

-- Lighthouse health bar
local back = Instance.new("Frame")
back.Size = UDim2.new(0, 300, 0, 16)
back.Position = UDim2.new(0.5, -150, 0, 78)
back.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
back.BorderSizePixel = 0
back.Parent = gui

local fill = Instance.new("Frame")
fill.Size = UDim2.new(1, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(200, 160, 60)
fill.BorderSizePixel = 0
fill.Parent = back

local barLabel = Instance.new("TextLabel")
barLabel.Size = UDim2.new(1, 0, 1, 0)
barLabel.BackgroundTransparency = 1
barLabel.Text = "LIGHTHOUSE"
barLabel.TextColor3 = Color3.new(1, 1, 1)
barLabel.TextScaled = true
barLabel.Font = Enum.Font.Gotham
barLabel.Parent = back

local function updateHealth()
	local pct = math.clamp(health.Value / MAX_HEALTH, 0, 1)
	TweenService:Create(fill, TweenInfo.new(0.3), {
		Size = UDim2.new(pct, 0, 1, 0),
		BackgroundColor3 = pct > 0.3 and Color3.fromRGB(200, 160, 60) or Color3.fromRGB(180, 50, 50),
	}):Play()
end
health.Changed:Connect(updateHealth)
updateHealth()

-- Notice line (ships, bosses, rescue)
local noticeLabel = Instance.new("TextLabel")
noticeLabel.Size = UDim2.new(0, 400, 0, 36)
noticeLabel.Position = UDim2.new(0.5, -200, 0, 105)
noticeLabel.BackgroundTransparency = 1
noticeLabel.TextColor3 = Color3.fromRGB(230, 200, 120)
noticeLabel.TextStrokeTransparency = 0.5
noticeLabel.TextScaled = true
noticeLabel.Font = Enum.Font.GothamBold
noticeLabel.Parent = gui

workspace:GetAttributeChangedSignal("Notice"):Connect(function()
	noticeLabel.Text = workspace:GetAttribute("Notice") or ""
end)

-- End screen
local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.new(0, 0, 0)
overlay.BackgroundTransparency = 1
overlay.Visible = false
overlay.ZIndex = 10
overlay.Parent = gui

local endText = Instance.new("TextLabel")
endText.Size = UDim2.new(0.8, 0, 0.2, 0)
endText.Position = UDim2.new(0.1, 0, 0.4, 0)
endText.BackgroundTransparency = 1
endText.TextScaled = true
endText.Font = Enum.Font.Antique
endText.TextTransparency = 1
endText.ZIndex = 11
endText.Parent = overlay

local function showEnd(text, color)
	overlay.Visible = true
	endText.Text = text
	endText.TextColor3 = color
	TweenService:Create(overlay, TweenInfo.new(2), { BackgroundTransparency = 0.4 }):Play()
	TweenService:Create(endText, TweenInfo.new(2), { TextTransparency = 0 }):Play()
end

-- Refresh everything from workspace attributes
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
		sub.Text = string.format("Enemies left: %d", workspace:GetAttribute("Enemies") or 0)
	elseif phase == "Rescue" then
		info.Text = "The rescue ship is here!"
		sub.Text = string.format("Reach the dock: %ds", workspace:GetAttribute("Timer") or 0)
	elseif phase == "GameOver" then
		info.Text = "The light has gone out"
		sub.Text = ""
		showEnd("LIGHTHOUSE LOST", Color3.fromRGB(170, 40, 40))
	elseif phase == "Victory" then
		info.Text = "Dawn breaks"
		sub.Text = ""
		showEnd("DAWN RETURNS", Color3.fromRGB(220, 190, 90))
	end
end

for _, name in ipairs({ "Phase", "Night", "Timer", "Enemies", "TotalNights" }) do
	workspace:GetAttributeChangedSignal(name):Connect(refresh)
end
refresh()
