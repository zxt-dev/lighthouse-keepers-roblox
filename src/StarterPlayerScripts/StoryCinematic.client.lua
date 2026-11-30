local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- The opening story: slow camera shots over the island with subtitles. It changes with the group size.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local Story = require(ReplicatedStorage:WaitForChild("Story"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer
while not workspace.CurrentCamera do
	task.wait()
end
local camera = workspace.CurrentCamera

local gui = new("ScreenGui", { Name = "StoryGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60, Enabled = false }, player:WaitForChild("PlayerGui"))
local fade = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, gui)
UI.Vignette(gui, 0.15)
new("Frame", { Size = UDim2.new(1, 0, 0.13, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 5 }, gui)
new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0.13, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 5 }, gui)

local title = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0.72, 0),
	Size = UDim2.new(0.8, 0, 0.08, 0),
	Font = UI.TitleFont,
	TextColor3 = C.Gold,
	TextScaled = true,
	Text = "",
	ZIndex = 6,
}, gui)
new("UITextSizeConstraint", { MaxTextSize = 40 }, title)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2 }, title)

local body = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.73, 0),
	Size = UDim2.new(0.72, 0, 0.14, 0),
	Font = UI.BodyFont,
	TextColor3 = C.Bone,
	TextScaled = true,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
	Text = "",
	ZIndex = 6,
}, gui)
new("UITextSizeConstraint", { MaxTextSize = 22 }, body)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5 }, body)

local skipBtn = UI.Button(gui, "Skip", { Size = UDim2.new(0, 120, 0, 34), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), MaxTextSize = 20 })
skipBtn.ZIndex = 10

local SHOTS = {
	sea = { Vector3.new(-300, 45, 300), Vector3.new(0, 30, 0), Vector3.new(-130, 28, 150), Vector3.new(0, 30, 0) },
	dock = { Vector3.new(40, 10, 270), Vector3.new(0, 6, 180), Vector3.new(14, 7, 225), Vector3.new(0, 6, 180) },
	lighthouse = { Vector3.new(70, 10, 60), Vector3.new(0, 40, 0), Vector3.new(-60, 22, 55), Vector3.new(0, 48, 0) },
	night = { Vector3.new(-40, 12, 50), Vector3.new(0, 6, -80), Vector3.new(-25, 9, 35), Vector3.new(0, 20, -120) },
}

local playing = false
local skipped = false
skipBtn.Activated:Connect(function()
	skipped = true
end)

local function play()
	if playing then return end
	playing = true
	skipped = false
	local count = workspace:GetAttribute("StoryCount") or 1
	local cards = Story.Cards(count)

	gui.Enabled = true
	camera.CameraType = Enum.CameraType.Scriptable
	fade.BackgroundTransparency = 0

	for _, card in ipairs(cards) do
		if skipped or workspace:GetAttribute("Phase") ~= "Story" then break end
		local shot = SHOTS[card.shot] or SHOTS.sea
		title.Text = card.title
		body.Text = card.text
		body.MaxVisibleGraphemes = 0
		fade.BackgroundTransparency = 0
		UI.tween(fade, 1.2, { BackgroundTransparency = 0.55 })

		local start = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			camera.CameraType = Enum.CameraType.Scriptable
			local a = math.clamp((os.clock() - start) / card.time, 0, 1)
			camera.CFrame = CFrame.lookAt(shot[1]:Lerp(shot[3], a), shot[2]:Lerp(shot[4], a))
		end)

		local total = #card.text
		local typeTime = card.time * 0.6
		while os.clock() - start < card.time and not skipped and workspace:GetAttribute("Phase") == "Story" do
			local f = math.clamp((os.clock() - start) / typeTime, 0, 1)
			body.MaxVisibleGraphemes = math.floor(total * f)
			task.wait(0.04)
		end
		conn:Disconnect()
		if not skipped then
			UI.tween(fade, 0.6, { BackgroundTransparency = 0 })
			task.wait(0.6)
		end
	end

	gui.Enabled = false
	camera.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		camera.CameraSubject = hum
	end
	playing = false
end

workspace:GetAttributeChangedSignal("Phase"):Connect(function()
	if workspace:GetAttribute("Phase") == "Story" then
		task.spawn(play)
	end
end)
if workspace:GetAttribute("Phase") == "Story" then
	task.spawn(play)
end
