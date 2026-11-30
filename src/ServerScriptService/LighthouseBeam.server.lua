local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- One player operates the lamp. The beam stuns/damages enemies and lights ships.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local lamp = workspace:WaitForChild("Lamp")
local prompt = lamp:WaitForChild("ProximityPrompt")
local aimEvent = ReplicatedStorage:WaitForChild("AimBeam")
local controlEvent = ReplicatedStorage:WaitForChild("BeamControl")

local RANGE = 120
local HALF_ANGLE = 25 -- degrees
local DAMAGE = 8
local STUN_TIME = 2

local operator = nil
lamp:SetAttribute("Operated", false)
		lamp:SetAttribute("OperatorId", 0)
local aimDir = lamp.CFrame.LookVector

prompt.Triggered:Connect(function(player)
	if operator == nil then
		operator = player
		lamp:SetAttribute("Operated", true)
		lamp:SetAttribute("OperatorId", player.UserId)
		controlEvent:FireClient(player, true)
		prompt.ActionText = "Light in use"
	elseif operator == player then
		controlEvent:FireClient(player, false)
		operator = nil
		lamp:SetAttribute("Operated", false)
		lamp:SetAttribute("OperatorId", 0)
		prompt.ActionText = "Operate Light"
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if operator == player then
		operator = nil
		lamp:SetAttribute("Operated", false)
		lamp:SetAttribute("OperatorId", 0)
		prompt.ActionText = "Operate Light"
	end
end)

aimEvent.OnServerEvent:Connect(function(player, targetPos)
	if player ~= operator then return end
	if typeof(targetPos) ~= "Vector3" then return end

	local dir = targetPos - lamp.Position
	if dir.Magnitude < 1 then return end
	aimDir = dir.Unit
	lamp.CFrame = CFrame.lookAt(lamp.Position, lamp.Position + aimDir)
end)

-- Beam hits enemies in a cone
task.spawn(function()
	while true do
		task.wait(0.25)
		if operator then
			for _, enemy in ipairs(CollectionService:GetTagged("Enemy")) do
				local hum = enemy:FindFirstChildOfClass("Humanoid")
				local root = enemy:FindFirstChild("HumanoidRootPart")
				if hum and root and hum.Health > 0 then
					local toEnemy = root.Position - lamp.Position
					if toEnemy.Magnitude <= RANGE then
						local angle = math.deg(math.acos(math.clamp(aimDir:Dot(toEnemy.Unit), -1, 1)))
						if angle <= HALF_ANGLE then
							hum:TakeDamage(DAMAGE)
							-- bosses can't be stunlocked
							if not enemy:GetAttribute("Stunned") and not enemy:GetAttribute("Boss") then
								enemy:SetAttribute("Stunned", true)
								local oldSpeed = hum.WalkSpeed
								hum.WalkSpeed = 0
								task.delay(STUN_TIME, function()
									if hum.Parent then hum.WalkSpeed = oldSpeed end
									enemy:SetAttribute("Stunned", nil)
								end)
							end
						end
					end
				end
			end
		end
	end
end)
