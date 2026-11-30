-- Main menu: moody intro page with Play, How to Play, Updates, Stats, Settings, Credits.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Hub" then return end
local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer
while not workspace.CurrentCamera do
	task.wait()
end
local camera = workspace.CurrentCamera
local setPrefRemote = ReplicatedStorage:WaitForChild("SetInvitePref")
local fastRemote = ReplicatedStorage:WaitForChild("SetFastMode")

local started = false
local prefOverride = nil

-- hold the player in place until they press Play
local function setControls(enabled)
	pcall(function()
		local controls = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
		if enabled then
			controls:Enable()
		else
			controls:Disable()
		end
	end)
end
setControls(false)

-- slow camera orbit around the port
local function startMenuCamera()
	RunService:BindToRenderStep("MenuCamera", Enum.RenderPriority.Camera.Value + 1, function()
		camera.CameraType = Enum.CameraType.Scriptable
		local a = os.clock() * 0.05
		local center = Vector3.new(0, 14, -45)
		local pos = center + Vector3.new(math.sin(a) * 150, 36, math.cos(a) * 150)
		camera.CFrame = CFrame.lookAt(pos, center)
	end)
end

local function stopMenuCamera()
	pcall(function()
		RunService:UnbindFromRenderStep("MenuCamera")
	end)
	camera.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		camera.CameraSubject = hum
	end
end
startMenuCamera()

-- ===== backdrop =====
local gui = new("ScreenGui", { Name = "MainMenu", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, player:WaitForChild("PlayerGui"))
local backdrop = new("Frame", { Name = "Backdrop", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.42, BorderSizePixel = 0 }, gui)
UI.Fog(backdrop, 3)
UI.Vignette(backdrop, 0.1)
UI.Chain(backdrop, { Position = UDim2.new(0.08, 0, 0, -20), Length = 240 })
UI.Chain(backdrop, { Position = UDim2.new(0.13, 0, 0, -20), Length = 130 })
UI.Chain(backdrop, { Position = UDim2.new(0.92, 0, 0, -20), Length = 330 })
UI.Chain(backdrop, { Position = UDim2.new(0.87, 0, 0, -20), Length = 170 })
UI.Algae(backdrop, 26, 70, 21)

local title = new("TextLabel", {
	Name = "Title",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.07, 0),
	Size = UDim2.new(0.8, 0, 0.16, 0),
	Text = Config.GAME_NAME,
	Font = UI.TitleFont,
	TextColor3 = C.Gold,
	TextScaled = true,
}, backdrop)
new("UITextSizeConstraint", { MaxTextSize = 68, MinTextSize = 12 }, title)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 3 }, title)

new("TextLabel", {
	Name = "Tagline",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.235, 0),
	Size = UDim2.new(0.6, 0, 0.045, 0),
	Text = Config.TAGLINE,
	Font = UI.BodyFont,
	TextColor3 = Color3.fromRGB(176, 170, 150),
	TextScaled = true,
}, backdrop)
UI.Ornament(backdrop, { Position = UDim2.new(0.5, 0, 0.3, 0), Size = UDim2.new(0.5, 0, 0, 1) })

new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -14, 1, -10),
	Size = UDim2.new(0, 160, 0, 18),
	Text = Config.VERSION,
	Font = UI.BodyFont,
	TextColor3 = Color3.fromRGB(130, 126, 112),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Right,
}, backdrop)

local anchorVP = UI.Anchor3D(backdrop, { Size = UDim2.new(0.22, 0, 0.62, 0), Position = UDim2.new(0.07, 0, 0.3, 0) })
local function layout()
	anchorVP.Visible = gui.AbsoluteSize.X >= 720
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()

-- ===== buttons =====
local column = new("Frame", { Name = "Menu", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.34, 0), Size = UDim2.new(0, 260, 0, 232) }, backdrop)
new("UIListLayout", { Padding = UDim.new(0, 3), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, column)

local playBtn = UI.Button(column, "PLAY", { Style = "Primary", Size = UDim2.new(1, 0, 0, 54), LayoutOrder = 1, MaxTextSize = 32 })
new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 8), LayoutOrder = 2 }, column)

local pageButtons = {
	{ "How to Play", "howto" },
	{ "Updates", "updates" },
	{ "Stats", "stats" },
	{ "Settings", "settings" },
	{ "Credits", "credits" },
}
local buttonByPage = {}
for i, entry in ipairs(pageButtons) do
	buttonByPage[entry[2]] = UI.Button(column, entry[1], { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 2 + i, MaxTextSize = 20 })
end

-- ===== info panel =====
local panel, content, panelTitle = UI.Panel(gui, { Name = "Info", Size = UDim2.new(0.84, 0, 0.82, 0), Title = "", Visible = false, ZIndex = 5, Algae = 12 })
new("UISizeConstraint", { MaxSize = Vector2.new(600, 400) }, panel)

local scroll = new("ScrollingFrame", {
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 1, -44),
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = C.Gold,
}, content)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
new("UIPadding", { PaddingRight = UDim.new(0, 8) }, scroll)
local closeBtn = UI.Button(content, "Close", { Size = UDim2.new(0, 160, 0, 34), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), MaxTextSize = 22 })

local order = 0
local function clearPage()
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	order = 0
end

local function addLabel(text, opts)
	opts = opts or {}
	order += 1
	return new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = text,
		Font = opts.Font or UI.BodyFont,
		TextColor3 = opts.Color or C.Bone,
		TextSize = opts.Size or 15,
		LayoutOrder = order,
	}, scroll)
end

local function addHeading(text)
	return addLabel(text, { Font = UI.TitleFont, Color = C.Gold, Size = 22 })
end

local pages = {}

pages.howto = function()
	panelTitle.Text = "How to Survive"
	for _, entry in ipairs(Config.HOW_TO_PLAY) do
		addHeading(entry[1])
		addLabel(entry[2])
	end
end

pages.updates = function()
	panelTitle.Text = "Updates"
	for _, entry in ipairs(Config.UPDATES) do
		addHeading(entry[1])
		for _, note in ipairs(entry[2]) do
			addLabel("-  " .. note)
		end
	end
end

pages.stats = function()
	panelTitle.Text = "Your Logbook"
	addHeading("Best day reached")
	addLabel(string.format("%d / 100", player:GetAttribute("BestDay") or 0), { Size = 22 })
	addHeading("Escapes from the island")
	addLabel(tostring(player:GetAttribute("Escapes") or 0), { Size = 22 })
end

pages.credits = function()
	panelTitle.Text = "Credits"
	for _, line in ipairs(Config.CREDITS) do
		addLabel(line, { Size = 17 })
	end
end

local openPage

pages.settings = function()
	panelTitle.Text = "Settings"
	addHeading("Lobby invitations")
	addLabel("Who may invite you aboard their ship?")
	order += 1
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = order }, scroll)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local current = prefOverride or player:GetAttribute("InvitePref") or "Everyone"
	for i, option in ipairs({ { "Everyone", "Everyone" }, { "Friends", "Friends" }, { "NoOne", "No one" } }) do
		local b = UI.Button(row, option[2], { Style = "Primary", Size = UDim2.new(0.32, 0, 1, 0), LayoutOrder = i, MaxTextSize = 20 })
		if current == option[1] then
			b.BackgroundColor3 = Color3.fromRGB(44, 70, 66)
			b.BackgroundTransparency = 0
		end
		b.Activated:Connect(function()
			prefOverride = option[1]
			setPrefRemote:FireServer(option[1])
			openPage("settings")
		end)
	end

	addHeading("Faster shaders")
	addLabel("Turns off shadows, fog and extra lights. Much better frame rate on weak phones.")
	order += 1
	local fastOn = player:GetAttribute("FastMode") == true
	local fastBtn = UI.Button(scroll, fastOn and "Faster shaders: ON" or "Faster shaders: OFF", { Style = "Primary", Size = UDim2.new(1, 0, 0, 40), LayoutOrder = order, MaxTextSize = 20 })
	fastBtn.Activated:Connect(function()
		fastRemote:FireServer(not (player:GetAttribute("FastMode") == true))
		task.wait(0.3)
		openPage("settings")
	end)
end

openPage = function(name)
	clearPage()
	pages[name]()
	scroll.CanvasPosition = Vector2.new(0, 0)
	panel.Visible = true
end

for pageName, button in pairs(buttonByPage) do
	button.Activated:Connect(function()
		openPage(pageName)
	end)
end
closeBtn.Activated:Connect(function()
	panel.Visible = false
end)

-- ===== small menu button, shown after pressing Play =====
local menuGui = new("ScreenGui", { Name = "MenuButtonGui", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 30, Enabled = false }, player:WaitForChild("PlayerGui"))
local menuBtn = UI.Button(menuGui, "Menu", { Style = "Primary", Size = UDim2.new(0, 86, 0, 32), Position = UDim2.new(0, 10, 0, 8), MaxTextSize = 18 })

local function play()
	backdrop.Visible = false
	panel.Visible = false
	if not started then
		started = true
		stopMenuCamera()
		setControls(true)
		menuGui.Enabled = true
		playBtn.Text = "RESUME"
	end
end
playBtn.Activated:Connect(play)

menuBtn.Activated:Connect(function()
	backdrop.BackgroundTransparency = 0.25
	backdrop.Visible = true
end)

player.CharacterAdded:Connect(function(char)
	if started then
		camera.CameraType = Enum.CameraType.Custom
		camera.CameraSubject = char:WaitForChild("Humanoid")
	end
end)
