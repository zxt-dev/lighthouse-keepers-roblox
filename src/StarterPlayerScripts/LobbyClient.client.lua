-- Lobby UI: create-lobby panel, lobby info, Leave / Set Sail / Invite buttons, invite list and invite popups.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
if Config.Mode ~= "Hub" then return end
local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local Roster = require(ReplicatedStorage:WaitForChild("Roster"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer

local function remote(name)
	return ReplicatedStorage:WaitForChild(name)
end
local promptRemote = remote("LobbyPrompt")
local createRemote = remote("LobbyCreate")
local leaveRemote = remote("LobbyLeave")
local startRemote = remote("LobbyStart")
local inviteRemote = remote("LobbyInvite")
local updateRemote = remote("LobbyUpdate")
local receivedRemote = remote("InviteReceived")
local responseRemote = remote("InviteResponse")
local messageRemote = remote("LobbyMessage")

local gui = new("ScreenGui", { Name = "LobbyGui", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 20 }, player:WaitForChild("PlayerGui"))

local MODE_NAMES = { Public = "Public", Friends = "Friends only", Invite = "Invite only" }

-- ===== toasts =====
local toastHolder = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.new(0, 400, 0, 160) }, gui)
new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
local toastCount = 0

local function toast(text)
	toastCount += 1
	local pill = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.15, BorderSizePixel = 0, LayoutOrder = toastCount }, toastHolder)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
	local stroke = new("UIStroke", { Color = C.Gold, Thickness = 1.2, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pill)
	local label = new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		Text = text,
		Font = UI.BodyFont,
		TextColor3 = C.Bone,
		TextScaled = true,
	}, pill)
	new("UITextSizeConstraint", { MaxTextSize = 15 }, label)
	task.delay(4, function()
		UI.tween(pill, 0.5, { BackgroundTransparency = 1 })
		UI.tween(label, 0.5, { TextTransparency = 1 })
		UI.tween(stroke, 0.5, { Transparency = 1 })
		task.wait(0.55)
		pill:Destroy()
	end)
end
messageRemote.OnClientEvent:Connect(toast)

-- ===== state =====
local current = nil
local createDock = nil
local selectedMode = "Public"
local selectedDifficulty = "Normal"
local crewSize = 4
local wantsContinue = false
local savedDayValue = nil
local invitedUntil = {}
local refreshCreate

-- ===== create-lobby panel =====
local createPanel, createContent = UI.Panel(gui, { Name = "Create", Size = UDim2.new(0.92, 0, 0.96, 0), Title = "Open a Lobby", Visible = false, ZIndex = 6, Algae = 12 })
new("UISizeConstraint", { MaxSize = Vector2.new(520, 410) }, createPanel)
new("UIListLayout", { Padding = UDim.new(0, 3), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, createContent)

local dockLabel = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = UI.TitleFont, TextColor3 = C.Bone, TextScaled = true, Text = "", LayoutOrder = 1 }, createContent)
new("UITextSizeConstraint", { MaxTextSize = 18 }, dockLabel)

local modeRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 2 }, createContent)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, modeRow)

local descLabel = new("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 34),
	Font = UI.BodyFont,
	TextColor3 = Color3.fromRGB(190, 184, 166),
	TextSize = 13,
	TextWrapped = true,
	Text = "",
	LayoutOrder = 3,
}, createContent)

local diffRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 4 }, createContent)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, diffRow)
local diffDesc = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Font = UI.BodyFont, TextColor3 = Color3.fromRGB(190, 184, 166), TextSize = 12, TextWrapped = true, Text = "", LayoutOrder = 5 }, createContent)
local diffButtons = {}
for i, d in ipairs(Roster.Difficulties) do
	local b = UI.Button(diffRow, d.name, { Style = "Primary", Size = UDim2.new(0.24, 0, 1, 0), LayoutOrder = i, MaxTextSize = 16 })
	diffButtons[d.id] = b
	b.Activated:Connect(function()
		selectedDifficulty = d.id
		refreshCreate()
	end)
end

local crewRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 6 }, createContent)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, crewRow)
new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0, 90, 0, 30), Font = UI.TitleFont, TextColor3 = C.Gold, TextScaled = true, Text = "Crew size", LayoutOrder = 1 }, crewRow)
local minusBtn = UI.RoundButton(crewRow, "-", { Size = UDim2.new(0, 34, 0, 34), MaxTextSize = 22, LayoutOrder = 2 })
local crewLabel = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0, 40, 0, 34), Font = UI.TitleFont, TextColor3 = C.Bone, TextScaled = true, Text = "4", LayoutOrder = 3 }, crewRow)
local plusBtn = UI.RoundButton(crewRow, "+", { Size = UDim2.new(0, 34, 0, 34), MaxTextSize = 22, LayoutOrder = 4 })

local continueBtn = UI.Button(createContent, "Continue", { Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 7, MaxTextSize = 17 })
continueBtn.Visible = false

local actionsRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42), LayoutOrder = 8 }, createContent)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, actionsRow)
local openBtn = UI.Button(actionsRow, "Open Lobby", { Style = "Primary", Size = UDim2.new(0.5, 0, 1, 0), LayoutOrder = 1 })
local cancelBtn = UI.Button(actionsRow, "Cancel", { Size = UDim2.new(0.38, 0, 1, 0), LayoutOrder = 2 })

local modeButtons = {}
for i, key in ipairs({ "Public", "Friends", "Invite" }) do
	local b = UI.Button(modeRow, MODE_NAMES[key], { Style = "Primary", Size = UDim2.new(0.32, 0, 1, 0), LayoutOrder = i, MaxTextSize = 19 })
	modeButtons[key] = b
	b.Activated:Connect(function()
		selectedMode = key
		refreshCreate()
	end)
end

local function describe(mode)
	local seconds = Config.COUNTDOWN[mode]
	if mode == "Public" then
		return string.format("Anyone may step aboard. The ship sails in %ds, or when you say so.", seconds)
	elseif mode == "Friends" then
		return string.format("Only your Roblox friends may board. The ship sails in %ds.", seconds)
	end
	return string.format("Only those you invite may board. You have %ds to gather your crew.", seconds)
end

refreshCreate = function()
	for key, b in pairs(modeButtons) do
		b.BackgroundColor3 = (key == selectedMode) and Color3.fromRGB(44, 70, 66) or Color3.fromRGB(18, 28, 30)
		b.BackgroundTransparency = (key == selectedMode) and 0 or 0.35
	end
	descLabel.Text = describe(selectedMode)
	for id, b in pairs(diffButtons) do
		b.BackgroundColor3 = (id == selectedDifficulty) and Color3.fromRGB(44, 70, 66) or Color3.fromRGB(18, 28, 30)
		b.BackgroundTransparency = (id == selectedDifficulty) and 0 or 0.35
	end
	diffDesc.Text = Roster.DifficultyById[selectedDifficulty].blurb
	crewLabel.Text = tostring(crewSize)
	continueBtn.Visible = savedDayValue ~= nil
	if savedDayValue then
		continueBtn.Text = string.format("Continue saved run (day %d): %s", savedDayValue, wantsContinue and "YES" or "NO")
	end
end

minusBtn.Activated:Connect(function()
	crewSize = math.max(1, crewSize - 1)
	refreshCreate()
end)
plusBtn.Activated:Connect(function()
	crewSize = math.min(Config.MAX_PLAYERS, crewSize + 1)
	refreshCreate()
end)
continueBtn.Activated:Connect(function()
	wantsContinue = not wantsContinue
	refreshCreate()
end)
openBtn.Activated:Connect(function()
	if createDock then
		createRemote:FireServer(createDock, selectedMode, crewSize, wantsContinue, selectedDifficulty)
	end
	createDock = nil
	createPanel.Visible = false
end)
cancelBtn.Activated:Connect(function()
	if createDock then
		leaveRemote:FireServer() -- cancels the pending dock
	end
	createDock = nil
	createPanel.Visible = false
end)

promptRemote.OnClientEvent:Connect(function(dockId, savedDay)
	createDock = dockId
	selectedMode = "Public"
	crewSize = 4
	selectedDifficulty = "Normal"
	wantsContinue = false
	savedDayValue = savedDay
	dockLabel.Text = "Dock " .. dockId
	refreshCreate()
	createPanel.Visible = true
end)

-- ===== lobby info =====
local infoPanel, infoContent, infoTitle = UI.Panel(gui, {
	Name = "LobbyInfo",
	Size = UDim2.new(0, 236, 0, 132),
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 8),
	Title = "Dock",
	TitleHeight = 34,
	TitleSize = 20,
	Visible = false,
	Algae = 7,
	AlgaeLength = 24,
	Barnacles = 3,
	ZIndex = 4,
})
local infoMode = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = UI.BodyFont, TextColor3 = C.Bone, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, infoContent)
local infoTimer = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 18), Size = UDim2.new(1, 0, 0, 24), Font = UI.TitleFont, TextColor3 = C.Gold, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, infoContent)
local infoMembers = new("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 0, 32),
	Font = UI.BodyFont,
	TextColor3 = Color3.fromRGB(190, 184, 166),
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Text = "",
}, infoContent)

local leaveBtn = UI.Button(gui, "Leave", { Style = "Danger", Size = UDim2.new(0, 170, 0, 42), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16) })
leaveBtn.Visible = false

local actionRow = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -64), Size = UDim2.new(0, 360, 0, 42), Visible = false }, gui)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, actionRow)
local startBtn = UI.Button(actionRow, "Set Sail", { Style = "Primary", Size = UDim2.new(0, 160, 1, 0), LayoutOrder = 1 })
local inviteBtn = UI.Button(actionRow, "Invite", { Style = "Primary", Size = UDim2.new(0, 160, 1, 0), LayoutOrder = 2 })

-- ===== invite list =====
local invitePanel, inviteContent = UI.Panel(gui, { Name = "Invite", Size = UDim2.new(0.86, 0, 0.7, 0), Title = "Invite Crew", Visible = false, ZIndex = 7, Algae = 10 })
new("UISizeConstraint", { MaxSize = Vector2.new(340, 300) }, invitePanel)
local inviteList = new("ScrollingFrame", {
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 1, -40),
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = C.Gold,
}, inviteContent)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, inviteList)
local inviteClose = UI.Button(inviteContent, "Close", { Size = UDim2.new(0, 140, 0, 30), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), MaxTextSize = 20 })

local friendCache, friendPending = {}, {}
local refreshInvites

local function isFriend(userId)
	local cached = friendCache[userId]
	if cached ~= nil then return cached end
	if not friendPending[userId] then
		friendPending[userId] = true
		task.spawn(function()
			local ok, result = pcall(function()
				return player:IsFriendsWith(userId)
			end)
			friendCache[userId] = ok and result == true
			if invitePanel.Visible then
				refreshInvites()
			end
		end)
	end
	return false
end

refreshInvites = function()
	for _, child in ipairs(inviteList:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local order = 0
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			order += 1
			local row = new("Frame", { Size = UDim2.new(1, -4, 0, 36), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.5, BorderSizePixel = 0, LayoutOrder = order }, inviteList)
			new("UICorner", { CornerRadius = UDim.new(0, 5) }, row)
			new("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(0.52, 0, 1, 0),
				Text = other.DisplayName,
				Font = UI.BodyFont,
				TextColor3 = C.Bone,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)

			local pref = other:GetAttribute("InvitePref") or "Everyone"
			local invitedLeft = (invitedUntil[other.UserId] or 0) - os.clock()
			local status = nil
			if other:GetAttribute("InLobby") then
				status = "On a ship"
			elseif pref == "NoOne" then
				status = "Invites off"
			elseif pref == "Friends" and not isFriend(other.UserId) then
				status = "Friends only"
			elseif invitedLeft > 0 then
				status = string.format("Invited %ds", math.ceil(invitedLeft))
			end

			if status then
				new("TextLabel", {
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, 0),
					Size = UDim2.new(0.4, 0, 1, 0),
					Text = status,
					Font = UI.BodyFont,
					TextColor3 = Color3.fromRGB(150, 144, 128),
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Right,
				}, row)
			else
				local b = UI.Button(row, "Invite", { Style = "Primary", Size = UDim2.new(0, 80, 0, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), MaxTextSize = 16 })
				b.Activated:Connect(function()
					inviteRemote:FireServer(other.UserId)
					invitedUntil[other.UserId] = os.clock() + Config.INVITE_TTL
					refreshInvites()
				end)
			end
		end
	end
	if order == 0 then
		new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), Text = "No one else is in the port.", Font = UI.BodyFont, TextColor3 = Color3.fromRGB(150, 144, 128), TextSize = 14 }, inviteList)
	end
end

inviteBtn.Activated:Connect(function()
	invitePanel.Visible = not invitePanel.Visible
	if invitePanel.Visible then
		refreshInvites()
	end
end)
inviteClose.Activated:Connect(function()
	invitePanel.Visible = false
end)

task.spawn(function()
	while true do
		task.wait(1)
		if invitePanel.Visible then
			refreshInvites()
		end
	end
end)

-- ===== lobby state =====
local function refreshHud()
	local info = current
	local visible = info ~= nil
	infoPanel.Visible = visible
	leaveBtn.Visible = visible
	if not visible then
		actionRow.Visible = false
		invitePanel.Visible = false
		return
	end
	local isOwner = info.ownerId == player.UserId
	infoTitle.Text = string.format("Dock %d", info.dockId)
	infoMode.Text = string.format("%s  -  %d / %d  -  %s", MODE_NAMES[info.mode] or info.mode, info.count, info.max, info.difficulty or "Normal")
	local names = {}
	for _, member in ipairs(info.members) do
		table.insert(names, member.name)
	end
	infoMembers.Text = table.concat(names, ", ")
	actionRow.Visible = isOwner
	startBtn.Visible = isOwner
	inviteBtn.Visible = isOwner and info.mode == "Invite"
end

updateRemote.OnClientEvent:Connect(function(info)
	current = info
	refreshHud()
end)

leaveBtn.Activated:Connect(function()
	leaveRemote:FireServer()
end)
startBtn.Activated:Connect(function()
	startRemote:FireServer()
end)

task.spawn(function()
	while true do
		task.wait(0.25)
		if current then
			local remaining = math.max(0, math.ceil(current.startAt - workspace:GetServerTimeNow()))
			infoTimer.Text = remaining > 0 and string.format("Sails in %ds", remaining) or "Setting sail..."
		end
	end
end)

-- ===== invite popups =====
local inviteHolder = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.6, 0), Size = UDim2.new(0, 260, 0, 300) }, gui)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, inviteHolder)

receivedRemote.OnClientEvent:Connect(function(data)
	local popup, pc = UI.Panel(inviteHolder, { Size = UDim2.new(1, 0, 0, 130), Algae = 5, AlgaeLength = 22, Barnacles = 0 })
	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		Text = string.format("%s invites you aboard their ship (Dock %d).", data.ownerName, data.dockId),
		Font = UI.BodyFont,
		TextColor3 = C.Bone,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, pc)
	local barBack = new("Frame", { Position = UDim2.new(0, 0, 0, 46), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = C.Ink, BorderSizePixel = 0 }, pc)
	local barFill = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.Gold, BorderSizePixel = 0 }, barBack)
	TweenService:Create(barFill, TweenInfo.new(data.ttl, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) }):Play()

	local row = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 56), Size = UDim2.new(1, 0, 0, 34) }, pc)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local accept = UI.Button(row, "Board", { Style = "Primary", Size = UDim2.new(0.48, 0, 1, 0), LayoutOrder = 1, MaxTextSize = 20 })
	local decline = UI.Button(row, "Refuse", { Style = "Danger", Size = UDim2.new(0.48, 0, 1, 0), LayoutOrder = 2, MaxTextSize = 20 })
	accept.Activated:Connect(function()
		responseRemote:FireServer(data.lobbyId, true)
		popup:Destroy()
	end)
	decline.Activated:Connect(function()
		responseRemote:FireServer(data.lobbyId, false)
		popup:Destroy()
	end)
	task.delay(data.ttl, function()
		if popup.Parent then
			popup:Destroy()
		end
	end)
end)
