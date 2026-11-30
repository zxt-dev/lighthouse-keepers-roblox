local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Gives every player a sword welded to their right hand.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ModelBuilder = require(ReplicatedStorage:WaitForChild("ModelBuilder"))

local function equip(char)
	local hand = char:WaitForChild("RightHand", 5) or char:FindFirstChild("Right Arm")
	if not hand or char:FindFirstChild("Sword") then return end

	local sword = ModelBuilder.Sword()
	local handle = sword.PrimaryPart
	local weld = Instance.new("Weld")
	weld.Name = "SwordGrip"
	weld.Part0 = hand
	weld.Part1 = handle
	weld.C0 = CFrame.new(0, -0.2, -1.5) * CFrame.Angles(math.rad(-90), 0, 0)
	weld.Parent = handle
	sword.Parent = char
end

local function onPlayer(player)
	player.CharacterAdded:Connect(equip)
	if player.Character then
		task.spawn(equip, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayer(p)
end
