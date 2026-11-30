-- "Faster shaders": trades some beauty for a much better frame rate on weak devices.
-- Turns off shadows, post effects, fog bands, decorative lights, particles and UI animation.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UI = require(ReplicatedStorage:WaitForChild("UITheme"))
local player = Players.LocalPlayer

local fast = false
local atmosphereSaved = {}

local function handle(d, on)
	if d:IsA("PointLight") or d:IsA("SpotLight") then
		local keep = d.Parent and (d.Parent.Name == "Lamp" or d.Parent.Name == "LanternRoom")
		if not keep then
			if on then
				if d:GetAttribute("FastPrev") == nil then
					d:SetAttribute("FastPrev", d.Enabled)
				end
				d.Enabled = false
			else
				local prev = d:GetAttribute("FastPrev")
				if prev ~= nil then
					d.Enabled = prev
					d:SetAttribute("FastPrev", nil)
				end
			end
		end
	elseif d:IsA("ParticleEmitter") then
		if on then
			if d:GetAttribute("FastPrev") == nil then
				d:SetAttribute("FastPrev", d.Enabled)
			end
			d.Enabled = false
		else
			local prev = d:GetAttribute("FastPrev")
			if prev ~= nil then
				d.Enabled = prev
				d:SetAttribute("FastPrev", nil)
			end
		end
	elseif d:IsA("BasePart") then
		d.CastShadow = not on
	end
end

local function handleLighting(e, on)
	if e:IsA("BloomEffect") or e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") or e:IsA("ColorCorrectionEffect") then
		e.Enabled = not on
	elseif e:IsA("Atmosphere") then
		if on then
			atmosphereSaved[e] = { Density = e.Density, Haze = e.Haze }
			e.Density = math.min(e.Density, 0.15)
			e.Haze = 0
		else
			local s = atmosphereSaved[e]
			if s then
				e.Density = s.Density
				e.Haze = s.Haze
			end
		end
	end
end

local function apply(on)
	fast = on
	UI.SetFast(on)
	Lighting.GlobalShadows = not on
	for _, e in ipairs(Lighting:GetChildren()) do
		handleLighting(e, on)
	end
	for _, d in ipairs(workspace:GetDescendants()) do
		handle(d, on)
	end
end

workspace.DescendantAdded:Connect(function(d)
	if fast then
		handle(d, true)
	end
end)
Lighting.ChildAdded:Connect(function(e)
	if fast then
		handleLighting(e, true)
	end
end)

player:GetAttributeChangedSignal("FastMode"):Connect(function()
	apply(player:GetAttribute("FastMode") == true)
end)
task.delay(3, function()
	if player:GetAttribute("FastMode") == true and not fast then
		apply(true)
	end
end)
