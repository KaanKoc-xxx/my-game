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
	Lighting.Brightness = 2.6
	-- Even night lighting: bright enough to work, still reads as nighttime.
	Lighting.Ambient = Color3.fromRGB(44, 48, 58)
	Lighting.OutdoorAmbient = Color3.fromRGB(58, 64, 80)
	Lighting.EnvironmentDiffuseScale = 0.5
	Lighting.EnvironmentSpecularScale = 0.35
	Lighting.GlobalShadows = true
	Lighting.ExposureCompensation = 0.2

	-- Very light night mist so the lot and building stay clear.
	removeOld("NS_Atmosphere")
	local mist = Instance.new("Atmosphere")
	mist.Name = "NS_Atmosphere"
	mist.Density = 0.18
	mist.Offset = 0.1
	mist.Color = Color3.fromRGB(48, 54, 68)
	mist.Decay = Color3.fromRGB(32, 36, 48)
	mist.Glare = 0.18
	mist.Haze = 1.0
	mist.Parent = Lighting

	-- Near-neutral grade: clean fluorescent work lighting, only a hint of cool.
	removeOld("NS_ColorGrade")
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "NS_ColorGrade"
	grade.Brightness = 0.04
	grade.Contrast = 0.08
	grade.Saturation = -0.04
	grade.TintColor = Color3.fromRGB(240, 243, 250)
	grade.Parent = Lighting

	-- Soft glow on tubes, signs and screens.
	removeOld("NS_Bloom")
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "NS_Bloom"
	bloom.Intensity = 0.4
	bloom.Size = 20
	bloom.Threshold = 1.0
	bloom.Parent = Lighting
end

return Atmosphere
