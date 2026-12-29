--[[
	LightFlicker (client only)
	Cosmetic flicker for the supermarket lights. The server builds the fixtures
	and marks each tube with a FlickerMode attribute:
	  "steady"   -> left alone
	  "unstable" -> stays on, dips briefly now and then
	  "dying"    -> dim, goes dark for short or long bursts
	  "dead"     -> left alone (already off)
	Fridge strips marked with FridgeGlow shimmer softly.

	This only changes what this client sees. Gameplay light state stays on the
	server.
]]

local Workspace = game:GetService("Workspace")

local LightFlicker = {}

local OFF_COLOR = Color3.fromRGB(62, 62, 58)

local function getBaseColor(part: BasePart): Color3
	return Color3.new(
		part:GetAttribute("BaseColorR") or 0.9,
		part:GetAttribute("BaseColorG") or 0.9,
		part:GetAttribute("BaseColorB") or 0.85
	)
end

local function setLevel(entry, factor: number)
	local tube = entry.tube
	local light = entry.light

	if factor <= 0 then
		tube.Material = Enum.Material.Plastic
		tube.Color = OFF_COLOR
		if light then
			light.Enabled = false
		end
	else
		local c = entry.color
		tube.Material = Enum.Material.Neon
		tube.Color = Color3.new(c.R * factor, c.G * factor, c.B * factor)
		if light then
			light.Enabled = true
			light.Brightness = entry.baseBrightness * factor
		end
	end
end

function LightFlicker.start()
	task.spawn(function()
		local root = Workspace:WaitForChild("NightShiftMap", 60)
		if not root then
			return
		end

		local rng = Random.new()
		local tubes = {}
		local fridgeStrips = {}

		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") then
				local mode = d:GetAttribute("FlickerMode")
				if mode == "unstable" or mode == "dying" then
					table.insert(tubes, {
						tube = d,
						light = d:FindFirstChild("Light"),
						mode = mode,
						color = getBaseColor(d),
						baseBrightness = d:GetAttribute("BaseBrightness") or 0.85,
						on = true,
						timer = rng:NextNumber(0.6, 4.0),
						dead = false,
					})
				elseif d:GetAttribute("FridgeGlow") then
					table.insert(fridgeStrips, {
						tube = d,
						color = getBaseColor(d),
						speed = rng:NextNumber(1.1, 2.4),
						phase = rng:NextNumber(0, 6.28),
						baseBrightness = d:GetAttribute("BaseBrightness") or 1,
					})
				end
			end
		end

		local elapsed = 0
		while true do
			local dt = task.wait(0.07)
			if not root.Parent then
				break
			end
			elapsed += dt

			for _, e in ipairs(tubes) do
				if not e.dead then
					if not e.tube.Parent then
						e.dead = true
					else
						e.timer -= dt
						if e.mode == "unstable" then
							if e.on then
								if e.timer <= 0 then
									e.on = false
									e.timer = rng:NextNumber(0.06, 0.22)
									setLevel(e, 0)
								else
									setLevel(e, 0.92 + rng:NextNumber(0, 0.08))
								end
							elseif e.timer <= 0 then
								e.on = true
								e.timer = rng:NextNumber(1.8, 6.0)
								setLevel(e, 1)
							end
						else -- dying
							if e.on then
								if e.timer <= 0 then
									e.on = false
									if rng:NextNumber() < 0.6 then
										e.timer = rng:NextNumber(0.06, 0.3)
									else
										e.timer = rng:NextNumber(0.5, 1.6)
									end
									setLevel(e, 0)
								else
									setLevel(e, 0.68 + rng:NextNumber(0, 0.14))
								end
							elseif e.timer <= 0 then
								e.on = true
								e.timer = rng:NextNumber(0.25, 2.2)
								setLevel(e, 1)
							end
						end
					end
				end
			end

			for _, s in ipairs(fridgeStrips) do
				if s.tube.Parent then
					local f = 0.86 + 0.14 * (0.5 + 0.5 * math.sin(elapsed * s.speed + s.phase))
					local c = s.color
					s.tube.Color = Color3.new(c.R * f, c.G * f, c.B * f)
				end
			end
		end
	end)
end

return LightFlicker
