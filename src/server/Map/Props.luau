--[[
	Props
	Reusable supermarket fixtures. Each function builds one object out of a few
	parts and returns the parts that later systems (doors, lights) may need.

	All builders take parent, position values and options. They never touch
	gameplay state.
]]

local Theme = require(script.Parent.Theme)

local C = Theme.Colors
local M = Theme.Materials
local FY = Theme.FLOOR_Y

local Props = {}

--[[
	Hanging or wall sign board with text on one or two faces.
	faceA / faceB: NormalId for each text side (faceB may be nil).
	opts: textSize, textColor, backColor (part color), pixelsPerStud, font, wrap, xAlign, yAlign, pad
]]
function Props.signBoard(parent: Instance, name: string, size: Vector3, cf: CFrame, faceA: Enum.NormalId, faceB: Enum.NormalId?, text: string, opts: any?): Part
	opts = opts or {}
	local board = Theme.solid(parent, name, size, cf, opts.color or C.SignBoard, M.Plastic, { shadow = false })

	local guiOpts = {
		textColor = opts.textColor or C.SignText,
		textSize = opts.textSize or 28,
		pixelsPerStud = opts.pixelsPerStud or 50,
		font = opts.font,
		wrap = opts.wrap,
		xAlign = opts.xAlign,
		yAlign = opts.yAlign,
		pad = opts.pad,
		backColor = opts.color or C.SignBoard,
	}

	Theme.textOn(board, faceA, text, guiOpts)
	if faceB then
		Theme.textOn(board, faceB, text, guiOpts)
	end
	return board
end

-- A hanging ceiling sign with two thin rods.
function Props.hangingSign(parent: Instance, name: string, x: number, z: number, width: number, text: string, opts: any?): Part
	opts = opts or {}
	local y = opts.y or 12.6
	local height = opts.height or 1.6
	local board = Props.signBoard(parent, name, Vector3.new(width, height, 0.25), CFrame.new(x, y, z), Enum.NormalId.Back, Enum.NormalId.Front, text, opts)

	local rodY = (y + height / 2 + Theme.CEILING_Y) / 2
	local rodH = Theme.CEILING_Y - (y + height / 2)
	for _, side in ipairs({ -1, 1 }) do
		Theme.decor(parent, name .. "_Rod", Vector3.new(0.12, rodH, 0.12), CFrame.new(x + side * (width / 2 - 0.6), rodY, z), C.MetalDark, M.Metal)
	end
	return board
end

--[[
	Adds a light to an already made part and marks it for the client flicker script.
	opts: class ("SurfaceLight" or "PointLight"), color, brightness, range, mode, face, angle, shadows
]]
function Props.attachLight(part: BasePart, opts: any?): Instance
	opts = opts or {}
	local color = opts.color or C.LightWarm
	local mode = opts.mode or "steady"
	local brightness = opts.brightness or 0.85

	part:SetAttribute("FlickerMode", mode)
	part:SetAttribute("BaseBrightness", brightness)
	part:SetAttribute("BaseRange", opts.range or 20)
	part:SetAttribute("BaseColorR", color.R)
	part:SetAttribute("BaseColorG", color.G)
	part:SetAttribute("BaseColorB", color.B)

	local light = Instance.new(opts.class or "SurfaceLight")
	light.Name = "Light"
	light.Color = color
	light.Brightness = brightness
	light.Range = opts.range or 20
	if opts.class == "PointLight" then
		light.Shadows = opts.shadows == true
	else
		light.Face = opts.face or Enum.NormalId.Bottom
		light.Angle = opts.angle or 110
		light.Shadows = false
	end
	light.Parent = part
	return light
end

-- A fluorescent ceiling fixture. Returns the light tube part.
-- opts: x, z, y (default 15.68), length (default 4.4), width (default 1.2), rotY (0 = along Z, 90 = along X),
--       lit (default true), mode ("steady"|"unstable"|"dying"|"dead"), brightness, range, color, light (default true)
function Props.fluorescent(parent: Instance, name: string, x: number, z: number, opts: any?): Part
	opts = opts or {}
	local y = opts.y or 15.7
	local length = opts.length or 4.4
	local width = opts.width or (length * 0.28)
	local rot = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(opts.rotY or 0), 0)
	local lit = opts.lit ~= false and opts.mode ~= "dead"
	local color = opts.color or C.LightOn

	-- Housing: long side along Z before rotation, with an end cap on each end.
	Theme.decor(parent, name .. "_Housing", Vector3.new(width, 0.16, length), rot * CFrame.new(0, 0.1, 0), C.LightHousing, M.Metal)
	for _, ez in ipairs({ -1, 1 }) do
		Theme.decor(parent, name .. "_Cap", Vector3.new(width + 0.06, 0.22, 0.12), rot * CFrame.new(0, 0.1, ez * (length / 2 - 0.04)), C.LightHousing, M.Metal)
	end

	local tubeColor = (lit and color) or C.LightOff
	local tube = Theme.decor(parent, name .. "_Tube", Vector3.new(width * 0.62, 0.12, length * 0.86), rot * CFrame.new(0, 0, 0), tubeColor, lit and M.Neon or M.Plastic)
	if lit and opts.light ~= false then
		Props.attachLight(tube, {
			class = "SurfaceLight",
			color = color,
			brightness = opts.brightness or 0.85,
			range = opts.range or 24,
			mode = opts.mode or "steady",
			face = Enum.NormalId.Bottom,
			angle = 120,
		})
	else
		tube:SetAttribute("FlickerMode", opts.mode or "dead")
	end

	return tube
end

-- A simple metal doorway frame around an opening in a wall along X (wall runs along X, thickness 2).
function Props.doorFrameX(parent: Instance, name: string, x1: number, x2: number, z: number, opts: any?): Folder
	opts = opts or {}
	local folder = Theme.folder(parent, name)
	local color = opts.color or C.Trim
	local t = 0.38

	Theme.solid(folder, "JambLeft", Vector3.new(t, 10, 2.3), CFrame.new(x1 - t / 2, 5, z), color, M.Metal)
	Theme.solid(folder, "JambRight", Vector3.new(t, 10, 2.3), CFrame.new(x2 + t / 2, 5, z), color, M.Metal)
	Theme.solid(folder, "Lintel", Vector3.new((x2 - x1) + t * 2, 0.32, 2.3), CFrame.new((x1 + x2) / 2, 10.1, z), color, M.Metal)
	return folder
end

-- Doorway frame for an opening in a wall along Z (wall runs along Z, thickness 2).
function Props.doorFrameZ(parent: Instance, name: string, z1: number, z2: number, x: number, opts: any?): Folder
	opts = opts or {}
	local folder = Theme.folder(parent, name)
	local color = opts.color or C.Trim
	local t = 0.38

	Theme.solid(folder, "JambNear", Vector3.new(2.3, 10, t), CFrame.new(x, 5, z1 - t / 2), color, M.Metal)
	Theme.solid(folder, "JambFar", Vector3.new(2.3, 10, t), CFrame.new(x, 5, z2 + t / 2), color, M.Metal)
	Theme.solid(folder, "Lintel", Vector3.new(2.3, 0.32, (z2 - z1) + t * 2), CFrame.new(x, 10.1, (z1 + z2) / 2), color, M.Metal)
	return folder
end

--[[
	A double-sided supermarket gondola shelf run, length along Z.
	centerX, centerZ: middle of the unit. length: studs along Z.
	palette: { colors = { Color3, ... }, kinds = { "box", "can", ... } }
	opts: fill (0..1 chance a slot has a product, default 0.9), overstock (boxes on top)
	Returns the folder.
]]
function Props.shelfUnit(parent: Instance, name: string, centerX: number, centerZ: number, length: number, floorY: number, palette: any, rng: Random, opts: any?): Folder
	opts = opts or {}
	local folder = Theme.folder(parent, name)
	-- Depth 2.6 keeps a 7.4 stud clear aisle between neighbouring shelf runs.
	local depth = 2.6
	local height = 7.2
	local boardWidth = 1.15

	-- Base plinth and back panel fill the gap between both sides.
	Theme.solid(folder, "Plinth", Vector3.new(depth, 0.8, length), CFrame.new(centerX, floorY + 0.4, centerZ), C.ShelfDark, M.Plastic)
	Theme.solid(folder, "Back", Vector3.new(0.25, height - 0.8, length), CFrame.new(centerX, floorY + 0.8 + (height - 0.8) / 2, centerZ), C.ShelfMetal, M.Metal, { shadow = false })
	Theme.decor(folder, "TopCap", Vector3.new(depth, 0.15, length), CFrame.new(centerX, floorY + height + 0.075, centerZ), C.ShelfMetal, M.Metal)

	-- End panels.
	local endZ = length / 2 - 0.125
	for _, side in ipairs({ -1, 1 }) do
		Theme.solid(folder, "EndPanel", Vector3.new(depth, height, 0.25), CFrame.new(centerX, floorY + height / 2, centerZ + side * endZ), C.ShelfMetal, M.Metal, { shadow = false })
	end

	-- Shelf boards on each side.
	local boardYs = { 2.0, 3.75, 5.5 }
	local boardXs = { -0.66, 0.66 }
	for _, dx in ipairs(boardXs) do
		local facing = dx > 0 and 1 or -1
		for _, by in ipairs(boardYs) do
			Theme.decor(folder, "ShelfBoard", Vector3.new(boardWidth, 0.12, length - 0.3), CFrame.new(centerX + dx, floorY + by, centerZ), C.ShelfMetal, M.Metal)
			-- Price tag rail along the outer lip of each board.
			Theme.decor(folder, "PriceRail", Vector3.new(0.07, 0.16, length - 0.5), CFrame.new(centerX + dx + facing * 0.56, floorY + by - 0.03, centerZ), C.PriceRail, M.Plastic)
			-- Two price labels clipped to each rail (one in five is a yellow sale tag).
			for k = 0, 1 do
				local tagZ = centerZ + (k == 0 and -length * 0.24 or length * 0.24) + rng:NextNumber(-0.3, 0.3)
				local tagColor = rng:NextNumber() < 0.2 and C.Yellow or C.Paper
				Theme.decor(folder, "PriceLabel", Vector3.new(0.035, 0.15, 0.34), CFrame.new(centerX + dx + facing * 0.615, floorY + by - 0.02, tagZ), tagColor, M.Plastic)
			end
		end
	end

	-- Products in slots along Z on every board, both sides. Products are
	-- grouped in short facings of the same item so shelves look stocked.
	local slots
	if length >= 10 then
		slots = { -4.4, -2.2, 0, 2.2, 4.4 }
	else
		slots = { -length * 0.36, -length * 0.12, length * 0.12, length * 0.36 }
	end
	local fill = opts.fill or 0.9

	local products = Theme.folder(folder, "Products")
	for _, dx in ipairs(boardXs) do
		local facing = dx > 0 and 1 or -1
		for _, by in ipairs(boardYs) do
			local boardTop = floorY + by + 0.06
			local curKind = nil
			local curColor = nil
			for _, sz in ipairs(slots) do
				if rng:NextNumber() <= fill then
					-- 55% chance to repeat the last item, so products face in pairs or triples.
					if curKind == nil or rng:NextNumber() > 0.55 then
						curKind = palette.kinds[rng:NextInteger(1, #palette.kinds)]
						curColor = palette.colors[rng:NextInteger(1, #palette.colors)]
					end
					Props.product(products, centerX + dx + facing * 0.04, boardTop, centerZ + sz + rng:NextNumber(-0.08, 0.08), curKind, curColor, facing, rng)
				else
					curKind = nil
				end
			end
			-- Occasional yellow shelf-talker sale card on the rail.
			if rng:NextNumber() < 0.45 then
				Theme.decor(folder, "ShelfTalker", Vector3.new(0.05, 0.55, 0.8), CFrame.new(centerX + dx + facing * 0.72, floorY + by - 0.38, centerZ + rng:NextNumber(-length * 0.3, length * 0.3)), C.Yellow, M.Plastic)
			end
		end
	end

	-- Optional spare stock boxes on top of the unit.
	if opts.overstock then
		local top = floorY + height + 0.15
		for _, sz in ipairs({ -length * 0.25, length * 0.22 }) do
			Props.box(products, centerX + rng:NextNumber(-0.4, 0.4), top, centerZ + sz + rng:NextNumber(-0.3, 0.3), rng:NextNumber(1.4, 1.9), rng)
		end
	end

	return folder
end

-- A cardboard box. size is the rough side length. bottomY is the surface it sits on.
function Props.box(parent: Instance, x: number, bottomY: number, z: number, size: number, rng: Random): Part
	local color = rng:NextInteger(1, 2) == 1 and C.Cardboard or C.CardboardDark
	local sx = size * rng:NextNumber(0.88, 1.08)
	local h = size * rng:NextNumber(0.72, 1.0)
	local sz = size * rng:NextNumber(0.85, 1.1)
	return Theme.decor(parent, "Box", Vector3.new(sx, h, sz), CFrame.new(x, bottomY + h / 2, z), color, M.Plastic)
end

local function lighten(c: Color3, amount: number): Color3
	return Color3.new(c.R + (1 - c.R) * amount, c.G + (1 - c.G) * amount, c.B + (1 - c.B) * amount)
end

--[[
	One product sitting on a shelf. bottomY is the top of the board.
	kind picks the shape:
	  can     -> short metal can with a paper label band
	  bottle  -> tall bottle with a label band and a cap
	  jar     -> squat glass jar with a dark lid and label
	  box     -> tall carton box with a front label panel
	  packet  -> soft foil pack with a coloured band
	  carton  -> gable-top milk or juice carton
	  tray    -> low shrink-wrapped multipack
	  jug     -> big handled jug with a cap and label
	color is the main colour; the label colour is a lighter tint of it.
	facing is +1 when the front faces +X and -1 when it faces -X.
]]
function Props.product(parent: Instance, x: number, bottomY: number, z: number, kind: string, color: Color3, facing: number, rng: Random)
	local accent = lighten(color, 0.55)
	local front = facing or 1

	if kind == "can" then
		local h = rng:NextNumber(0.85, 1.15)
		local d = rng:NextNumber(0.62, 0.74)
		Theme.decor(parent, "Can", Vector3.new(h, d, d), CFrame.new(x, bottomY + h / 2, z), color, M.Metal, { shape = Enum.PartType.Cylinder })
		Theme.decor(parent, "CanLabel", Vector3.new(h * 0.55, d + 0.035, d + 0.035), CFrame.new(x, bottomY + h * 0.52, z), accent, M.Plastic, { shape = Enum.PartType.Cylinder })
	elseif kind == "bottle" then
		local h = rng:NextNumber(1.15, 1.55)
		local d = rng:NextNumber(0.55, 0.7)
		Theme.decor(parent, "Bottle", Vector3.new(h, d, d), CFrame.new(x, bottomY + h / 2, z), lighten(color, 0.35), M.Plastic, { shape = Enum.PartType.Cylinder })
		Theme.decor(parent, "BottleLabel", Vector3.new(h * 0.34, d + 0.03, d + 0.03), CFrame.new(x, bottomY + h * 0.4, z), accent, M.Plastic, { shape = Enum.PartType.Cylinder })
		Theme.decor(parent, "BottleCap", Vector3.new(0.18, d * 0.42, d * 0.42), CFrame.new(x, bottomY + h + 0.09, z), C.Paper, M.Plastic, { shape = Enum.PartType.Cylinder })
	elseif kind == "jar" then
		local h = rng:NextNumber(0.75, 0.95)
		local d = rng:NextNumber(0.7, 0.85)
		Theme.decor(parent, "Jar", Vector3.new(h, d, d), CFrame.new(x, bottomY + h / 2, z), lighten(color, 0.25), M.Plastic, { shape = Enum.PartType.Cylinder })
		Theme.decor(parent, "JarLabel", Vector3.new(h * 0.5, d + 0.03, d + 0.03), CFrame.new(x, bottomY + h * 0.5, z), accent, M.Plastic, { shape = Enum.PartType.Cylinder })
		Theme.decor(parent, "JarLid", Vector3.new(0.16, d * 0.8, d * 0.8), CFrame.new(x, bottomY + h + 0.08, z), C.MetalDark, M.Metal, { shape = Enum.PartType.Cylinder })
	elseif kind == "packet" then
		local d = rng:NextNumber(0.42, 0.55)
		local h = rng:NextNumber(1.05, 1.4)
		local w = rng:NextNumber(0.7, 0.85)
		Theme.decor(parent, "Packet", Vector3.new(d, h, w), CFrame.new(x, bottomY + h / 2, z), color, M.Plastic)
		Theme.decor(parent, "PacketBand", Vector3.new(d + 0.03, h * 0.3, w + 0.03), CFrame.new(x, bottomY + h * 0.64, z), accent, M.Plastic)
	elseif kind == "carton" then
		local d = rng:NextNumber(0.7, 0.85)
		local h = rng:NextNumber(1.0, 1.3)
		local w = rng:NextNumber(0.7, 0.85)
		Theme.decor(parent, "Carton", Vector3.new(d, h, w), CFrame.new(x, bottomY + h / 2, z), color, M.Plastic)
		Theme.decor(parent, "CartonLabel", Vector3.new(0.03, h * 0.5, w * 0.72), CFrame.new(x + front * (d / 2 + 0.005), bottomY + h * 0.46, z), accent, M.Plastic)
		Theme.decor(parent, "CartonGable", Vector3.new(d, 0.24, w * 0.5), CFrame.new(x, bottomY + h + 0.12, z), C.Paper, M.Plastic)
	elseif kind == "tray" then
		local d = rng:NextNumber(0.95, 1.05)
		local h = rng:NextNumber(0.55, 0.72)
		local w = rng:NextNumber(1.25, 1.55)
		Theme.decor(parent, "Tray", Vector3.new(d, h, w), CFrame.new(x, bottomY + h / 2, z), color, M.Plastic)
		Theme.decor(parent, "TraySleeve", Vector3.new(d + 0.035, h + 0.035, w * 0.42), CFrame.new(x, bottomY + h / 2, z), accent, M.Plastic)
	elseif kind == "jug" then
		local d = rng:NextNumber(0.9, 1.0)
		local h = rng:NextNumber(1.35, 1.65)
		local w = rng:NextNumber(0.75, 0.9)
		Theme.decor(parent, "Jug", Vector3.new(d, h, w), CFrame.new(x, bottomY + h / 2, z), color, M.Plastic)
		Theme.decor(parent, "JugLabel", Vector3.new(0.03, h * 0.42, w * 0.66), CFrame.new(x + front * (d / 2 + 0.005), bottomY + h * 0.45, z), accent, M.Plastic)
		Theme.decor(parent, "JugCap", Vector3.new(0.24, 0.16, 0.24), CFrame.new(x - front * (d * 0.22), bottomY + h + 0.08, z), accent, M.Plastic)
	else -- box: cereal, pasta, snacks
		local d = rng:NextNumber(0.75, 0.95)
		local h = rng:NextNumber(0.9, 1.45)
		local w = rng:NextNumber(0.75, 0.95)
		Theme.decor(parent, "Box", Vector3.new(d, h, w), CFrame.new(x, bottomY + h / 2, z), color, M.Plastic)
		Theme.decor(parent, "BoxLabel", Vector3.new(0.03, h * 0.55, w * 0.76), CFrame.new(x + front * (d / 2 + 0.005), bottomY + h * 0.5, z), accent, M.Plastic)
	end
end

--[[
	A glass-door refrigerator unit against a wall, facing +X.
	xBack: X of the wall face the unit stands against. The unit grows toward +X.
	zCenter, length: position along Z.
	opts: palette, fill
]]
function Props.fridgeUnit(parent: Instance, name: string, xBack: number, zCenter: number, length: number, floorY: number, palette: any, rng: Random, opts: any?): Folder
	opts = opts or {}
	local folder = Theme.folder(parent, name)
	local depth = 3.0
	local height = 8.4
	local xMid = xBack + depth / 2

	-- Body.
	Theme.solid(folder, "Back", Vector3.new(0.2, height, length), CFrame.new(xBack + 0.1, floorY + height / 2, zCenter), C.ShelfMetal, M.Metal, { shadow = false })
	Theme.solid(folder, "SideA", Vector3.new(depth, height, 0.2), CFrame.new(xMid, floorY + height / 2, zCenter - length / 2 + 0.1), C.ShelfMetal, M.Metal, { shadow = false })
	Theme.solid(folder, "SideB", Vector3.new(depth, height, 0.2), CFrame.new(xMid, floorY + height / 2, zCenter + length / 2 - 0.1), C.ShelfMetal, M.Metal, { shadow = false })
	Theme.solid(folder, "Top", Vector3.new(depth, 0.7, length), CFrame.new(xMid, floorY + height - 0.35, zCenter), C.ShelfDark, M.Metal, { shadow = false })
	Theme.solid(folder, "Base", Vector3.new(depth, 0.5, length), CFrame.new(xMid, floorY + 0.25, zCenter), C.ShelfDark, M.Metal, { shadow = false })

	-- Inner back liner gives a bright cold interior.
	Theme.decor(folder, "Liner", Vector3.new(0.06, 7.1, length - 0.5), CFrame.new(xBack + 0.23, floorY + 4.1, zCenter), Color3.fromRGB(176, 190, 192), M.Plastic)

	-- Glass door and handle. Clear plastic, not Glass material: Glass smears the screen when the camera is near it.
	local frontX = xBack + depth - 0.08
	local door = Theme.part(folder, "GlassDoor", Vector3.new(0.1, 7.1, length - 0.3), CFrame.new(frontX, floorY + 4.1, zCenter), C.DoorGlass, M.Plastic, {
		transparency = 0.55,
		reflectance = 0.08,
		collide = true,
		shadow = false,
	})
	door:SetAttribute("FridgeDoor", true)
	Theme.decor(folder, "DoorMullion", Vector3.new(0.14, 7.1, 0.14), CFrame.new(frontX + 0.04, floorY + 4.1, zCenter), C.MetalDark, M.Metal)
	Theme.decor(folder, "Handle", Vector3.new(0.14, 1.6, 0.12), CFrame.new(frontX + 0.12, floorY + 3.9, zCenter + 0.75), C.MetalDark, M.Metal)

	-- Light strip near the top inside.
	local strip = Theme.decor(folder, "LightStrip", Vector3.new(0.16, 0.12, length - 0.9), CFrame.new(xMid - 0.2, floorY + height - 0.75, zCenter), C.LightCold, M.Neon)
	strip:SetAttribute("FridgeGlow", true)
	-- Cold light shining out through the glass door.
	Props.attachLight(strip, {
		class = "SurfaceLight",
		color = C.LightCold,
		brightness = 0.7,
		range = 12,
		mode = "steady",
		face = Enum.NormalId.Right,
		angle = 110,
	})

	-- Three shelves with products behind the glass.
	local shelfYs = { 1.75, 3.45, 5.15 }
	local products = Theme.folder(folder, "Products")
	local slots = { -length * 0.32, -length * 0.1, length * 0.12, length * 0.34 }
	local fill = opts.fill or 0.88
	for _, sy in ipairs(shelfYs) do
		Theme.decor(folder, "Shelf", Vector3.new(2.35, 0.1, length - 0.4), CFrame.new(xMid - 0.08, floorY + sy, zCenter), Color3.fromRGB(168, 172, 172), M.Metal)
		local top = floorY + sy + 0.05
		local lastKind, lastColor = nil, nil
		for _, sz in ipairs(slots) do
			if rng:NextNumber() <= fill then
				if lastKind == nil or rng:NextNumber() > 0.55 then
					lastKind = palette.kinds[rng:NextInteger(1, #palette.kinds)]
					lastColor = palette.colors[rng:NextInteger(1, #palette.colors)]
				end
				Props.product(products, xMid - 0.15 + rng:NextNumber(-0.15, 0.15), top, zCenter + sz + rng:NextNumber(-0.1, 0.1), lastKind, lastColor, 1, rng)
			end
		end
	end

	return folder
end

-- One supermarket checkout register at (x, z). Lane runs along Z. Counter body is 2.2 wide, 7.5 long.
function Props.register(parent: Instance, name: string, x: number, z: number, laneNumber: number, floorY: number): Folder
	local folder = Theme.folder(parent, name)

	-- Counter with a dark belt.
	Theme.solid(folder, "Counter", Vector3.new(2.2, 2.9, 7.5), CFrame.new(x, floorY + 1.45, z), Color3.fromRGB(96, 100, 104), M.Plastic)
	Theme.decor(folder, "Belt", Vector3.new(1.5, 0.12, 4.7), CFrame.new(x, floorY + 2.96, z - 0.7), C.PlasticDark, M.Plastic)
	Theme.decor(folder, "BeltTrim", Vector3.new(2.1, 0.1, 0.25), CFrame.new(x, floorY + 2.95, z - 3.2), C.MetalDark, M.Metal)

	-- Register terminal and screen. Screen faces +X (cashier side).
	Theme.decor(folder, "Terminal", Vector3.new(0.95, 0.5, 1.0), CFrame.new(x, floorY + 3.2, z + 2.5), C.PlasticDark, M.Plastic)
	local screen = Theme.decor(folder, "Screen", Vector3.new(0.12, 0.85, 1.1), CFrame.new(x + 0.5, floorY + 4.05, z + 2.5), C.Screen, M.Plastic)
	Theme.textOn(screen, Enum.NormalId.Right, string.format("LANE %d\nCLOSED", laneNumber), {
		font = Enum.Font.Code,
		textColor = C.ScreenText,
		backColor = C.Screen,
		textSize = 18,
		pixelsPerStud = 80,
		wrap = true,
		pad = 4,
	})

	-- Card reader on the customer side.
	Theme.decor(folder, "CardReader", Vector3.new(0.45, 0.28, 0.65), CFrame.new(x - 0.95, floorY + 3.12, z + 1.5), C.PlasticDark, M.Plastic)

	-- Lane number post at the south end, visible from the entrance.
	Theme.decor(folder, "LanePost", Vector3.new(0.18, 4.2, 0.18), CFrame.new(x, floorY + 2.1, z - 3.9), C.MetalDark, M.Metal)
	local box = Props.signBoard(folder, "LaneSign", Vector3.new(0.85, 0.85, 0.4), CFrame.new(x, floorY + 4.35, z - 3.9), Enum.NormalId.Back, Enum.NormalId.Front, string.format("LANE\n%d", laneNumber), {
		color = C.SignBoardDark,
		textColor = C.SignText,
		textSize = 22,
		pixelsPerStud = 80,
		pad = 2,
		font = Enum.Font.SourceSansBold,
	})
	box.CastShadow = false

	-- Red "closed" lamp on top of the lane box.
	Theme.decor(folder, "LaneLamp", Vector3.new(0.5, 0.14, 0.3), CFrame.new(x, floorY + 4.85, z - 3.9), Color3.fromRGB(150, 42, 38), M.Neon)

	return folder
end

-- A metal shopping cart, about 2.2 wide (X), 4.2 long (Z), 3.4 tall.
function Props.shoppingCart(parent: Instance, name: string, x: number, z: number, floorY: number, rotY: number?): Model
	local model = Instance.new("Model")
	model.Name = name
	local root = CFrame.new(x, floorY, z) * CFrame.Angles(0, math.rad(rotY or 0), 0)

	local function add(partName: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material)
		local part = Theme.solid(model, partName, size, root * offset, color, material, { shadow = false })
		part.CanTouch = false
		return part
	end

	add("BasketBottom", Vector3.new(1.7, 0.08, 3.1), CFrame.new(0, 1.35, 0), C.Metal, M.DiamondPlate)
	add("BasketLeft", Vector3.new(0.08, 1.25, 3.1), CFrame.new(-0.85, 2.0, 0), C.Metal, M.DiamondPlate)
	add("BasketRight", Vector3.new(0.08, 1.25, 3.1), CFrame.new(0.85, 2.0, 0), C.Metal, M.DiamondPlate)
	add("BasketFront", Vector3.new(1.7, 1.25, 0.08), CFrame.new(0, 2.0, -1.55), C.Metal, M.DiamondPlate)
	add("BasketBack", Vector3.new(1.7, 1.0, 0.08), CFrame.new(0, 1.85, 1.55), C.Metal, M.DiamondPlate)
	add("Handle", Vector3.new(1.9, 0.14, 0.14), CFrame.new(0, 3.15, 1.75), C.MetalDark, M.Plastic)
	add("Frame", Vector3.new(1.5, 0.1, 2.9), CFrame.new(0, 0.62, 0), C.MetalDark, M.Metal)
	for _, sx in ipairs({ -0.7, 0.7 }) do
		for _, sz in ipairs({ -1.25, 1.25 }) do
			add("Wheel", Vector3.new(0.3, 0.34, 0.3), CFrame.new(sx, 0.2, sz), C.PlasticDark, M.Plastic)
		end
	end

	model.PrimaryPart = model:FindFirstChild("Frame")
	model.Parent = parent
	return model
end

-- A wet floor sign: two leaning yellow boards. Position is the floor center.
function Props.wetFloorSign(parent: Instance, name: string, x: number, z: number, floorY: number, rotY: number?): Folder
	local folder = Theme.folder(parent, name)
	local root = CFrame.new(x, floorY, z) * CFrame.Angles(0, math.rad(rotY or 0), 0)

	local a = Theme.decor(folder, "BoardA", Vector3.new(1.3, 2.05, 0.08), root * CFrame.new(0, 1.02, 0.3) * CFrame.Angles(math.rad(-16), 0, 0), C.Yellow, M.Plastic)
	Theme.decor(folder, "BoardB", Vector3.new(1.3, 2.05, 0.08), root * CFrame.new(0, 1.02, -0.3) * CFrame.Angles(math.rad(16), 0, 0), C.Yellow, M.Plastic)
	Theme.textOn(a, Enum.NormalId.Back, "CAUTION\nWET FLOOR", {
		textColor = Color3.fromRGB(28, 26, 20),
		backColor = C.Yellow,
		textSize = 14,
		font = Enum.Font.SourceSansBold,
		pixelsPerStud = 64,
		pad = 2,
	})
	return folder
end

-- Small wall clock board. face picks the side with the time text.
function Props.wallClock(parent: Instance, name: string, x: number, y: number, z: number, face: Enum.NormalId, timeText: string?): Part
	return Props.signBoard(parent, name, Vector3.new(1.7, 1.7, 0.16), CFrame.new(x, y, z), face, nil, timeText or "03:12", {
		color = C.SignBoardDark,
		textColor = C.SignText,
		textSize = 30,
		pixelsPerStud = 70,
		pad = 2,
		font = Enum.Font.Code,
	})
end

return Props
