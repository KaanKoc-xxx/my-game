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
	Lighting.Brightness = 1.5
	Lighting.Ambient = Color3.fromRGB(18, 20, 28)
	Lighting.OutdoorAmbient = Color3.fromRGB(24, 28, 40)
	Lighting.EnvironmentDiffuseScale = 0.2
	Lighting.EnvironmentSpecularScale = 0.25
	Lighting.GlobalShadows = true
	Lighting.ExposureCompensation = -0.2

	-- Night mist.
	removeOld("NS_Atmosphere")
	local mist = Instance.new("Atmosphere")
	mist.Name = "NS_Atmosphere"
	mist.Density = 0.32
	mist.Offset = 0.1
	mist.Color = Color3.fromRGB(34, 38, 50)
	mist.Decay = Color3.fromRGB(20, 22, 30)
	mist.Glare = 0.15
	mist.Haze = 1.6
	mist.Parent = Lighting

	-- Cold, slightly desaturated grade.
	removeOld("NS_ColorGrade")
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "NS_ColorGrade"
	grade.Brightness = -0.03
	grade.Contrast = 0.12
	grade.Saturation = -0.22
	grade.TintColor = Color3.fromRGB(226, 234, 255)
	grade.Parent = Lighting

	-- Soft glow on neon tubes and screens.
	removeOld("NS_Bloom")
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "NS_Bloom"
	bloom.Intensity = 0.35
	bloom.Size = 18
	bloom.Threshold = 1.1
	bloom.Parent = Lighting
end

return Atmosphere
