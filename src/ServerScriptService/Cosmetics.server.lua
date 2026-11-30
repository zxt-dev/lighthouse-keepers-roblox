local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Cosmetic-only purchases (no gameplay advantage). Beam colors.
-- 1) Create Game Passes in the Roblox Creator Dashboard.  2) Paste their IDs below (0 = not set).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local BEAM_PASSES = {
	{ id = 0, name = "Crimson Beam", color = Color3.fromRGB(220, 40, 40) },
	{ id = 0, name = "Emerald Beam", color = Color3.fromRGB(60, 220, 120) },
	{ id = 0, name = "Violet Beam", color = Color3.fromRGB(150, 90, 255) },
}
local DEFAULT_COLOR = Color3.fromRGB(255, 240, 200)

local lamp = workspace:WaitForChild("Lamp")
local light = lamp:FindFirstChildOfClass("SpotLight")

local function loadCosmetics(player)
	for _, pass in ipairs(BEAM_PASSES) do
		if pass.id ~= 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.id)
			end)
			if ok and owns then
				player:SetAttribute("BeamColor", pass.color)
				return
			end
		end
	end
end

Players.PlayerAdded:Connect(loadCosmetics)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(loadCosmetics, p)
end

-- Color the lamp beam with the operator's cosmetic
lamp:GetAttributeChangedSignal("OperatorId"):Connect(function()
	if not light then return end
	local id = lamp:GetAttribute("OperatorId")
	local player = id and id ~= 0 and Players:GetPlayerByUserId(id)
	light.Color = (player and player:GetAttribute("BeamColor")) or DEFAULT_COLOR
end)
