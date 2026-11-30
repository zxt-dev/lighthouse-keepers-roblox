require(game:GetService("ReplicatedStorage"):WaitForChild("Config")) -- sets the hub/game mode early

-- Creates all RemoteEvents the game needs (if missing)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

for _, name in ipairs({
	"AimBeam", "BeamControl", "Craft", "Attack", "Dodge", "ReturnToHub",
	"LobbyPrompt", "LobbyCreate", "LobbyLeave", "LobbyStart", "LobbyInvite", "LobbyUpdate",
	"InviteReceived", "InviteResponse", "LobbyMessage", "SetInvitePref", "EquipWeapon", "LootDrop", "SetFastMode",
}) do
	if not ReplicatedStorage:FindFirstChild(name) then
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = ReplicatedStorage
	end
end
