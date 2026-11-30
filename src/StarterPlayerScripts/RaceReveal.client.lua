local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- The race roll: a slot-machine reel that lands on your blood.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local Races = require(ReplicatedStorage:WaitForChild("Races"))
local Weapons = require(ReplicatedStorage:WaitForChild("Weapons"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer
local gui = new("ScreenGui", { Name = "RaceGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 55 }, player:WaitForChild("PlayerGui"))

local panel, content = UI.Panel(gui, { Name = "Race", Size = UDim2.new(0.86, 0, 0.8, 0), Title = "Your Blood", Visible = false, Algae = 12, ZIndex = 3 })
new("UISizeConstraint", { MaxSize = Vector2.new(480, 330) }, panel)
new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, content)

local reel = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Font = UI.TitleFont, TextColor3 = C.Bone, TextScaled = true, Text = "", LayoutOrder = 1 }, content)
new("UITextSizeConstraint", { MaxTextSize = 44 }, reel)
local rarityLabel = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), Font = UI.TitleFont, TextColor3 = C.Gold, TextSize = 20, Text = "", LayoutOrder = 2 }, content)
local desc = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), Font = UI.BodyFont, TextColor3 = C.Bone, TextSize = 15, TextWrapped = true, Text = "", LayoutOrder = 3 }, content)
local weaponLabel = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Font = UI.BodyFont, TextColor3 = C.Gold, TextSize = 14, TextWrapped = true, Text = "", LayoutOrder = 4 }, content)

local names = {}
for _, race in ipairs(Races.List) do
	table.insert(names, race.name)
end

local showing = false
local function show()
	if showing then return end
	showing = true
	panel.Visible = true
	rarityLabel.Text = ""
	desc.Text = ""
	weaponLabel.Text = ""
	for _ = 1, 26 do
		if workspace:GetAttribute("Phase") ~= "Race" then break end
		reel.Text = names[math.random(#names)]
		reel.TextColor3 = C.Bone
		task.wait(0.11)
	end
	local waited = os.clock()
	while not player:GetAttribute("Race") and os.clock() - waited < 8 do
		task.wait(0.2)
	end
	local race = Races.ById[player:GetAttribute("Race")]
	if race then
		local color = Weapons.RarityColor[race.rarity]
		reel.Text = race.name
		reel.TextColor3 = color
		rarityLabel.Text = string.upper(race.rarity)
		rarityLabel.TextColor3 = color
		desc.Text = race.desc
		local weapon = Weapons.Get(player:GetAttribute("Weapon"))
		if weapon then
			weaponLabel.Text = "Starting weapon: " .. weapon.name .. "\n" .. weapon.blurb
		end
	end
end

workspace:GetAttributeChangedSignal("Phase"):Connect(function()
	if workspace:GetAttribute("Phase") == "Race" then
		task.spawn(show)
	else
		panel.Visible = false
		showing = false
	end
end)
if workspace:GetAttribute("Phase") == "Race" then
	task.spawn(show)
end
