local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Shows your equipped weapon in your right hand and swaps it when you equip another.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MythBuilder = require(ReplicatedStorage:WaitForChild("MythBuilder"))
local Weapons = require(ReplicatedStorage:WaitForChild("Weapons"))

local function equip(player, char)
	local old = char:FindFirstChild("EquippedWeapon")
	if old then
		old:Destroy()
	end
	local hand = char:WaitForChild("RightHand", 5) or char:FindFirstChild("Right Arm")
	if not hand then return end

	local def = Weapons.Get(player:GetAttribute("Weapon")) or Weapons.Get("rusty_cutlass")
	local model = MythBuilder.Weapon(def)
	model.Name = "EquippedWeapon"
	local handle = model.PrimaryPart
	local weld = Instance.new("Weld")
	weld.Name = "WeaponGrip"
	weld.Part0 = hand
	weld.Part1 = handle
	weld.C0 = CFrame.new(0, -0.2, -1.5) * CFrame.Angles(math.rad(-90), 0, 0)
	weld.Parent = handle
	model.Parent = char
end

local function onPlayer(player)
	player.CharacterAdded:Connect(function(char)
		equip(player, char)
	end)
	player:GetAttributeChangedSignal("Weapon"):Connect(function()
		if player.Character then
			task.spawn(equip, player, player.Character)
		end
	end)
	if player.Character then
		task.spawn(equip, player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayer(p)
end
