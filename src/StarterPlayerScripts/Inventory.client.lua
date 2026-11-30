local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Gear panel: your race, your weapons, equip with one tap. Also shows boss drops.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local Weapons = require(ReplicatedStorage:WaitForChild("Weapons"))
local Races = require(ReplicatedStorage:WaitForChild("Races"))
local C = UI.Colors
local new = UI.new

local player = Players.LocalPlayer
local equipRemote = ReplicatedStorage:WaitForChild("EquipWeapon")
local lootRemote = ReplicatedStorage:WaitForChild("LootDrop")

local gui = new("ScreenGui", { Name = "GearGui", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 12 }, player:WaitForChild("PlayerGui"))
local openBtn = UI.Button(gui, "Gear", { Style = "Primary", Size = UDim2.new(0, 92, 0, 32), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), MaxTextSize = 18 })

local panel, content = UI.Panel(gui, { Name = "Gear", Size = UDim2.new(0.92, 0, 0.92, 0), Title = "Gear and Blood", Visible = false, Algae = 12, ZIndex = 6 })
new("UISizeConstraint", { MaxSize = Vector2.new(540, 400) }, panel)

local raceLabel = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46), Font = UI.BodyFont, TextColor3 = C.Bone, TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "" }, content)
local list = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 50), Size = UDim2.new(1, 0, 1, -92), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ScrollBarImageColor3 = C.Gold }, content)
new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, list)
local closeBtn = UI.Button(content, "Close", { Size = UDim2.new(0, 140, 0, 32), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), MaxTextSize = 20 })

local function describe(w)
	local parts = { string.format("Damage x%.2f", w.damage), string.format("%.2fs", w.cooldown) }
	if (w.range or 0) ~= 0 then
		table.insert(parts, string.format("reach %+g", w.range))
	end
	if #w.passives > 0 then
		table.insert(parts, table.concat(w.passives, ", "))
	end
	return table.concat(parts, "  |  ")
end

local function refresh()
	local race = Races.ById[player:GetAttribute("Race")]
	if race then
		raceLabel.Text = race.name .. "  (" .. race.rarity .. ")\n" .. race.desc
		raceLabel.TextColor3 = Weapons.RarityColor[race.rarity]
	else
		raceLabel.Text = "Your blood has not been rolled yet."
		raceLabel.TextColor3 = C.Bone
	end

	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local owned = Weapons.ParseList(player:GetAttribute("Weapons"))
	table.sort(owned, function(a, b)
		return Weapons.RarityRank[Weapons.Get(a).rarity] > Weapons.RarityRank[Weapons.Get(b).rarity]
	end)
	local equipped = player:GetAttribute("Weapon")
	for i, id in ipairs(owned) do
		local w = Weapons.Get(id)
		local color = Weapons.RarityColor[w.rarity]
		local row = new("Frame", { Size = UDim2.new(1, -4, 0, 62), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.45, BorderSizePixel = 0, LayoutOrder = i }, list)
		new("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
		new("UIStroke", { Color = color, Thickness = 1.2, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, row)
		new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(0.62, 0, 0, 20), Font = UI.TitleFont, TextColor3 = color, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left, Text = w.name .. "  -  " .. w.rarity }, row)
		new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 24), Size = UDim2.new(0.66, 0, 0, 34), Font = UI.BodyFont, TextColor3 = Color3.fromRGB(190, 184, 166), TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = describe(w) .. "\n" .. w.blurb }, row)
		local isOn = (id == equipped)
		local b = UI.Button(row, isOn and "Equipped" or "Equip", { Style = isOn and "Ghost" or "Primary", Size = UDim2.new(0, 96, 0, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), MaxTextSize = 16 })
		b.Activated:Connect(function()
			if not isOn then
				equipRemote:FireServer(id)
			end
		end)
	end
end

openBtn.Activated:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then
		refresh()
	end
end)
closeBtn.Activated:Connect(function()
	panel.Visible = false
end)
for _, name in ipairs({ "Weapon", "Weapons", "Race" }) do
	player:GetAttributeChangedSignal(name):Connect(function()
		if panel.Visible then
			refresh()
		end
	end)
end

-- boss drops
local toastLabel = new("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 120),
	Size = UDim2.new(0, 460, 0, 40),
	Font = UI.TitleFont,
	TextScaled = true,
	TextTransparency = 1,
	Text = "",
	ZIndex = 8,
}, gui)
new("UITextSizeConstraint", { MaxTextSize = 30 }, toastLabel)
new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2 }, toastLabel)

lootRemote.OnClientEvent:Connect(function(weaponId)
	local w = Weapons.Get(weaponId)
	if not w then return end
	toastLabel.Text = "Spoils: " .. w.name .. "  (" .. w.rarity .. ")"
	toastLabel.TextColor3 = Weapons.RarityColor[w.rarity]
	toastLabel.TextTransparency = 0
	task.delay(4, function()
		UI.tween(toastLabel, 1, { TextTransparency = 1 })
	end)
end)
