local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Drop a generated model onto a boss. No code needed.
-- 1. In ServerStorage make a Folder named "Skins".
-- 2. Put your imported MeshPart (or Model) inside it and name it exactly like the boss:
--      poseidon, kraken, cthulhu, leviathan, tiamat, jormungandr, hydra, scylla, charybdis, hafgufa, umibozu
--      or Boss_10 ... Boss_70 for the ordinary bosses.
-- 3. Optional attributes on the skin: TargetHeight (studs, default 20), YawOffset (degrees, default 0; use 180 if it faces backwards).
-- The built boss keeps its rig, abilities and animation; your model is welded on top and the built look is hidden.
local ServerStorage = game:GetService("ServerStorage")

local skins = ServerStorage:FindFirstChild("Skins")
if not skins then return end
local bosses = ServerStorage:WaitForChild("Bosses")

local function applySkin(skin)
	local boss = bosses:FindFirstChild(skin.Name)
	local torso = boss and boss:FindFirstChild("Torso")
	if not torso then
		warn("BossSkins: no boss named " .. skin.Name)
		return
	end

	local height = skin:GetAttribute("TargetHeight") or 20
	local yaw = math.rad(skin:GetAttribute("YawOffset") or 0)
	local clone = skin:Clone()

	-- scale to the wanted height
	local current
	if clone:IsA("Model") then
		current = clone:GetExtentsSize().Y
		clone:ScaleTo(clone:GetScale() * height / math.max(current, 0.01))
	else
		current = clone.Size.Y
		clone.Size = clone.Size * (height / math.max(current, 0.01))
	end

	-- hide the built look, keep the rig and the invisible root
	for _, d in ipairs(boss:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			d.Transparency = 1
		end
	end

	-- the rig stands 4.1 studs above the ground at the torso centre
	local target = torso.CFrame * CFrame.new(0, -4.1 + height / 2, 0) * CFrame.Angles(0, yaw, 0)
	if clone:IsA("Model") then
		clone:PivotTo(target)
	else
		clone.CFrame = target
	end
	clone.Parent = boss

	local parts = {}
	if clone:IsA("BasePart") then
		table.insert(parts, clone)
	end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	for _, p in ipairs(parts) do
		p.Anchored = false
		p.CanCollide = false
		p.Massless = true
		local weld = Instance.new("Weld")
		weld.Name = "SkinWeld"
		weld.Part0 = torso
		weld.Part1 = p
		weld.C0 = torso.CFrame:ToObjectSpace(p.CFrame)
		weld.Parent = p
	end
end

for _, skin in ipairs(skins:GetChildren()) do
	local ok, err = pcall(applySkin, skin)
	if not ok then
		warn("BossSkins failed for " .. skin.Name .. ": " .. tostring(err))
	end
end
