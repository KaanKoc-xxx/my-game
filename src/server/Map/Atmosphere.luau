--[[
	Atmosphere (server only)
	Sets nighttime lighting for the whole game: dark sky, low ambient light,
	thin night mist, a soft color grade and a little bloom for the neon signs.

	The server changes Lighting once at boot. Lighting properties replicate to
	all clients.
]]

local Lighting = game:GetService("Lighting")

local Atmosphere = {}

local function removeOld(name: string)
	local old = Lighting:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

function Atmosphere.apply()
	Lighting.ClockTime = 0
	Lighting.Brightness = 2.4
	-- Brighter ambient so dark corners stay readable but the night mood remains.
	Lighting.Ambient = Color3.fromRGB(38, 42, 54)
	Lighting.OutdoorAmbient = Color3.fromRGB(52, 58, 76)
	Lighting.EnvironmentDiffuseScale = 0.45
	Lighting.EnvironmentSpecularScale = 0.35
	Lighting.GlobalShadows = true
	Lighting.ExposureCompensation = 0.15

	-- Thin night mist, lighter than before so the lot and building stay visible.
	removeOld("NS_Atmosphere")
	local mist = Instance.new("Atmosphere")
	mist.Name = "NS_Atmosphere"
	mist.Density = 0.2
	mist.Offset = 0.1
	mist.Color = Color3.fromRGB(46, 52, 68)
	mist.Decay = Color3.fromRGB(30, 34, 46)
	mist.Glare = 0.2
	mist.Haze = 1.1
	mist.Parent = Lighting

	-- Cool grade, a little brighter and less washed out.
	removeOld("NS_ColorGrade")
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "NS_ColorGrade"
	grade.Brightness = 0.03
	grade.Contrast = 0.1
	grade.Saturation = -0.08
	grade.TintColor = Color3.fromRGB(236, 242, 255)
	grade.Parent = Lighting

	-- Soft glow on neon tubes, signs and screens.
	removeOld("NS_Bloom")
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "NS_Bloom"
	bloom.Intensity = 0.45
	bloom.Size = 20
	bloom.Threshold = 0.9
	bloom.Parent = Lighting
end

return Atmosphere
