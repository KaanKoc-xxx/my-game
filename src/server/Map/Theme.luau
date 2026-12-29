--[[
	Theme
	Shared colors, materials and part helpers for the NIGHT SHIFT map.
	Every map module builds parts through these helpers so the look stays
	consistent and small details stay cheap (no collision, no raycasts, no shadows).
]]

local Theme = {}

-- Top of the interior floor in studs.
Theme.FLOOR_Y = 0.35
-- Top of the outside ground (asphalt, concrete, grass).
Theme.GROUND_Y = 0.1
-- Ceiling underside.
Theme.CEILING_Y = 16

Theme.Colors = {
	-- Structure
	OuterWall = Color3.fromRGB(92, 94, 96),
	InnerWall = Color3.fromRGB(138, 139, 133),
	BackWall = Color3.fromRGB(118, 119, 114),
	Trim = Color3.fromRGB(58, 60, 64),
	ShelfMetal = Color3.fromRGB(152, 155, 156),
	ShelfDark = Color3.fromRGB(72, 75, 78),
	Ceiling = Color3.fromRGB(84, 86, 86),
	Concrete = Color3.fromRGB(112, 112, 108),
	ConcreteDark = Color3.fromRGB(82, 82, 80),
	Asphalt = Color3.fromRGB(38, 39, 42),
	Sidewalk = Color3.fromRGB(122, 122, 118),
	Grass = Color3.fromRGB(24, 34, 24),
	Boundary = Color3.fromRGB(50, 52, 56),
	Glass = Color3.fromRGB(160, 188, 196),
	DoorGlass = Color3.fromRGB(175, 205, 212),
	LineWhite = Color3.fromRGB(188, 188, 178),
	LineYellow = Color3.fromRGB(176, 148, 46),

	-- Lights
	LightHousing = Color3.fromRGB(120, 122, 120),
	LightOn = Color3.fromRGB(232, 232, 214),
	LightOff = Color3.fromRGB(62, 62, 58),
	LightCold = Color3.fromRGB(200, 226, 232),
	LightWarm = Color3.fromRGB(240, 224, 190),

	-- Signs
	SignBoard = Color3.fromRGB(22, 52, 40),
	SignBoardDark = Color3.fromRGB(24, 26, 30),
	SignText = Color3.fromRGB(226, 222, 202),
	SignRed = Color3.fromRGB(170, 48, 42),

	-- Products
	Cardboard = Color3.fromRGB(148, 118, 82),
	CardboardDark = Color3.fromRGB(124, 98, 68),
	Wood = Color3.fromRGB(104, 82, 58),
	Metal = Color3.fromRGB(118, 122, 126),
	MetalDark = Color3.fromRGB(54, 56, 60),
	PlasticDark = Color3.fromRGB(34, 35, 38),
	Screen = Color3.fromRGB(10, 26, 22),
	ScreenText = Color3.fromRGB(126, 208, 158),
	NeonGreen = Color3.fromRGB(80, 220, 120),
	Red = Color3.fromRGB(162, 44, 40),
	Yellow = Color3.fromRGB(196, 162, 38),
	Paper = Color3.fromRGB(206, 202, 188),

	-- Surfaces
	FloorTile = Color3.fromRGB(146, 147, 139),
	FloorTileDark = Color3.fromRGB(114, 115, 108),
	PriceRail = Color3.fromRGB(190, 188, 172),
	HazardYellow = Color3.fromRGB(184, 152, 44),
	CeilingTile = Color3.fromRGB(198, 198, 192),
	CeilingTileShade = Color3.fromRGB(186, 186, 180),
	BackFloor = Color3.fromRGB(108, 108, 104),
	Road = Color3.fromRGB(42, 43, 46),
}

-- Common materials.
Theme.Materials = {
	Concrete = Enum.Material.Concrete,
	Plaster = Enum.Material.Plaster,
	Plastic = Enum.Material.SmoothPlastic,
	Metal = Enum.Material.Metal,
	DiamondPlate = Enum.Material.DiamondPlate,
	Glass = Enum.Material.Glass,
	Neon = Enum.Material.Neon,
	Wood = Enum.Material.Wood,
	WoodPlanks = Enum.Material.WoodPlanks,
	Fabric = Enum.Material.Fabric,
	Asphalt = Enum.Material.Asphalt,
	Grass = Enum.Material.Grass,
	ForceField = Enum.Material.ForceField,
}

local function applyShape(part: BasePart, size: Vector3, cf: CFrame, shape: Enum.PartType?, axis: string?)
	part.Size = size
	if shape == Enum.PartType.Cylinder then
		-- A Cylinder part uses its X size as the length. By default the axis is
		-- turned upright, so size = (height, diameter, diameter).
		-- axis = "x" keeps the cylinder sideways (used for wheels).
		if axis == "x" then
			part.CFrame = cf
		else
			part.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
		end
	else
		part.CFrame = cf
	end
end

--[[
	Creates one part.
	opts (optional table):
	  shape = Enum.PartType.Cylinder (default Block)
	  axis = "x"               -> keeps a cylinder sideways (wheels)
	  collide = false          -> CanCollide = false
	  decor = true             -> CanCollide false, CanTouch false, CanQuery false, CastShadow false
	  transparency, reflectance, material (overrides)
	  rotation = CFrame rotation to apply on top of the position
]]
function Theme.part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, opts: any?): Part
	opts = opts or {}

	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Color = color
	part.Material = opts.material or material or Theme.Materials.Plastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if opts.shape then
		part.Shape = opts.shape
	end
	applyShape(part, size, cf, opts.shape, opts.axis)

	if opts.decor then
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
	else
		part.CanCollide = opts.collide ~= false
		part.CastShadow = opts.shadow ~= false
	end

	if opts.transparency then
		part.Transparency = opts.transparency
	end
	if opts.reflectance then
		part.Reflectance = opts.reflectance
	end

	part.Parent = parent
	return part
end

-- A solid part that blocks players.
function Theme.solid(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, opts: any?): Part
	opts = opts or {}
	opts.collide = true
	return Theme.part(parent, name, size, cf, color, material, opts)
end

-- A visual-only part: no collision, no touch, no raycast hits, no shadow.
function Theme.decor(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, opts: any?): Part
	opts = opts or {}
	opts.decor = true
	opts.collide = false
	return Theme.part(parent, name, size, cf, color, material, opts)
end

-- Makes a new named Folder inside parent.
function Theme.folder(parent: Instance, name: string): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

--[[
	Puts a SurfaceGui text on one face of a part.
	face: Enum.NormalId.Front (-Z), Back (+Z), Left (-X), Right (+X), Top (+Y), Bottom (-Y)
	opts: textColor, backColor, textSize, font, bold, xAlign, yAlign, wrap, padding, transparency
]]
function Theme.textOn(part: BasePart, face: Enum.NormalId, text: string, opts: any?): SurfaceGui
	opts = opts or {}

	local gui = Instance.new("SurfaceGui")
	gui.Name = "TextSurface"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = opts.pixelsPerStud or 50
	gui.LightInfluence = opts.lightInfluence or 0.2
	gui.AlwaysOnTop = false

	-- SurfaceGui has no background of its own, so a Frame inside it draws the
	-- sign board color behind the text.
	local back = Instance.new("Frame")
	back.Name = "Background"
	back.BackgroundColor3 = opts.backColor or Theme.Colors.SignBoardDark
	back.BackgroundTransparency = opts.backTransparency or 0
	back.BorderSizePixel = 0
	back.Size = UDim2.fromScale(1, 1)
	back.Position = UDim2.fromScale(0, 0)
	back.ZIndex = 1
	back.Parent = gui

	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Position = UDim2.fromScale(0, 0)
	label.ZIndex = 2
	label.Font = opts.font or Enum.Font.SourceSansBold
	label.Text = text
	label.TextColor3 = opts.textColor or Theme.Colors.SignText
	label.TextSize = opts.textSize or 30
	label.TextWrapped = opts.wrap ~= false
	label.TextXAlignment = opts.xAlign or Enum.TextXAlignment.Center
	label.TextYAlignment = opts.yAlign or Enum.TextYAlignment.Center
	label.TextScaled = false
	label.Parent = gui

	-- Simple padding so text does not touch the edges.
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, opts.pad or 6)
	padding.PaddingRight = UDim.new(0, opts.pad or 6)
	padding.PaddingTop = UDim.new(0, opts.pad or 4)
	padding.PaddingBottom = UDim.new(0, opts.pad or 4)
	padding.Parent = label

	gui.Parent = part
	return gui
end

-- Formats a name for logs.
function Theme.log(message: string)
	print(string.format("[Map] %s", message))
end

return Theme
