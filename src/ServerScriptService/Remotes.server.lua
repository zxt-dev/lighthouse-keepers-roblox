-- Creates all RemoteEvents the game needs (if missing)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

for _, name in ipairs({ "AimBeam", "BeamControl", "Craft", "Attack", "Dodge" }) do
	if not ReplicatedStorage:FindFirstChild(name) then
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = ReplicatedStorage
	end
end
