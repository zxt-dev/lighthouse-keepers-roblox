local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
if Config.Mode ~= "Game" then return end

-- Dark Souls style look. Set Lighting > Technology = Future in Studio first.
local Lighting = game:GetService("Lighting")

Lighting.ClockTime = 0
Lighting.Brightness = 1
Lighting.Ambient = Color3.fromRGB(15, 18, 25)
Lighting.OutdoorAmbient = Color3.fromRGB(30, 35, 45)
Lighting.FogColor = Color3.fromRGB(40, 45, 55)
Lighting.FogEnd = 450

local atm = Instance.new("Atmosphere")
atm.Density = 0.45
atm.Offset = 0.25
atm.Color = Color3.fromRGB(120, 130, 145)
atm.Decay = Color3.fromRGB(60, 65, 80)
atm.Glare = 0
atm.Haze = 2
atm.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.6
bloom.Threshold = 1.5
bloom.Parent = Lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Saturation = -0.35
cc.Contrast = 0.2
cc.TintColor = Color3.fromRGB(200, 210, 230)
cc.Parent = Lighting
