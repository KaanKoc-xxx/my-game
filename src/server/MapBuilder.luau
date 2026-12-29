--[[
	MapBuilder (server only)
	Builds the whole NIGHT SHIFT supermarket from code and puts it in
	Workspace.NightShiftMap. Call MapBuilder.build() once at server start.

	If Workspace already holds a saved NightShiftMap folder (copied from a map
	file in Studio and saved in the place), the code keeps it and does not build
	a new map. This lets you edit the map by hand in Studio.

	Folder layout under Workspace.NightShiftMap:
	  Structure   floors, walls, ceiling, office window, door frames
	  SalesFloor  Checkout, Aisles, Refrigeration, EntranceDetails
	  BackRooms   Storage, BreakRoom, Security, Office, Corridors
	  Exterior    Ground, Boundaries, Entrance, ParkingLot, LoadingArea, ServiceArea
	  Lighting    Fixtures (tubes with FlickerMode attributes)
	  Doors       SlidingDoorLeft, SlidingDoorRight
	  Spawn       SpawnPad + invisible SpawnLocation
]]

local Workspace = game:GetService("Workspace")

-- MapBuilder is a ModuleScript inside the Server script. The Map folder is its sibling.
local Map = script.Parent:WaitForChild("Map")
local Theme = require(Map.Theme)
local Shell = require(Map.Shell)
local SalesFloor = require(Map.SalesFloor)
local BackRooms = require(Map.BackRooms)
local Exterior = require(Map.Exterior)
local Atmosphere = require(Map.Atmosphere)

local MapBuilder = {}

MapBuilder.ROOT_NAME = "NightShiftMap"

-- Removes the Roblox template baseplate and any old spawn locations so the
-- new map is the only ground and players spawn at the parking lot pad.
local function cleanTemplateObjects()
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") and baseplate.Size.X > 400 and baseplate.Size.Z > 400 then
		baseplate:Destroy()
	end
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj:IsA("SpawnLocation") then
			obj:Destroy()
		end
	end
end

local function buildSpawn(folders)
	local pad = Theme.solid(folders.spawn, "SpawnPad", Vector3.new(12, 0.12, 12), CFrame.new(0, Theme.GROUND_Y + 0.06, 66), Theme.Colors.Concrete, Theme.Materials.Concrete)
	Theme.textOn(pad, Enum.NormalId.Top, "NIGHT SHIFT\nSTAFF ENTRANCE", {
		textColor = Color3.fromRGB(214, 208, 186),
		backColor = Theme.Colors.ConcreteDark,
		textSize = 44,
		pixelsPerStud = 40,
		pad = 4,
	})

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "PlayerSpawn"
	spawn.Size = Vector3.new(8, 0.2, 8)
	spawn.CFrame = CFrame.new(0, Theme.GROUND_Y + 0.45, 66)
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.CastShadow = false
	spawn.Parent = folders.spawn
end

local function countParts(root: Instance): number
	local count = 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			count += 1
		end
	end
	return count
end

-- True if the object looks like a NightShiftMap copy (has the main folders).
local function isMapRoot(inst: Instance): boolean
	if not (inst:IsA("Folder") or inst:IsA("Model")) then
		return false
	end
	return inst:FindFirstChild("Structure") ~= nil
		and inst:FindFirstChild("SalesFloor") ~= nil
		and inst:FindFirstChild("Lighting") ~= nil
end

-- Deletes any other map copies in Workspace so two maps never overlap (z-fighting).
local function removeDuplicateMaps(keep: Instance)
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj ~= keep and isMapRoot(obj) then
			obj:Destroy()
		end
	end
end

-- Glass material in Roblox smears the screen when the camera is close to it.
-- Transparent panes become clear plastic instead, so they never glitch.
local function fixGlassPanes(root: Instance)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") and d.Material == Enum.Material.Glass and (d.Transparency or 0) > 0.01 then
			d.Material = Enum.Material.SmoothPlastic
			if (d.Transparency or 0) < 0.55 then
				d.Transparency = 0.55
			end
		end
	end
end

-- Reshapes the entrance door frame on an older saved map so its faces do not
-- sit on the same planes as the wall (this caused flickering posts).
local function fixEntranceFrame(root: Instance)
	local exterior = root:FindFirstChild("Exterior")
	local entrance = exterior and exterior:FindFirstChild("Entrance")
	if not entrance then
		return
	end
	local fixes = {
		FrameLeft = { size = Vector3.new(0.6, 11.8, 2.2), cf = CFrame.new(-8.3, 5.9, 40) },
		FrameRight = { size = Vector3.new(0.6, 11.8, 2.2), cf = CFrame.new(8.3, 5.9, 40) },
		FrameLintel = { size = Vector3.new(17.2, 0.4, 2.2), cf = CFrame.new(0, 12.0, 40) },
	}
	for name, fix in pairs(fixes) do
		local part = entrance:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			part.Size = fix.size
			part.CFrame = fix.cf
		end
	end
end

-- Finds the sliding door panels inside an existing saved map.
local function findDoorHandles(root: Instance)
	local doors = root:FindFirstChild("Doors")
	if not doors then
		return nil
	end
	local left = doors:FindFirstChild("SlidingDoorLeft")
	local right = doors:FindFirstChild("SlidingDoorRight")
	if not (left and right and left:IsA("BasePart") and right:IsA("BasePart")) then
		return nil
	end
	local slide = 8.05
	return {
		panels = { left, right },
		closed = { left.CFrame, right.CFrame },
		open = { left.CFrame + Vector3.new(-slide, 0, 0), right.CFrame + Vector3.new(slide, 0, 0) },
	}
end

-- Builds the map and returns the root folder.
-- If a saved NightShiftMap folder is already in Workspace (made in Studio and
-- saved in the place), the code keeps it and does not build a new one.
function MapBuilder.build()
	local existing = Workspace:FindFirstChild(MapBuilder.ROOT_NAME)
	if existing and existing:IsA("Folder") and countParts(existing) > 100 then
		removeDuplicateMaps(existing)
		fixGlassPanes(existing)
		fixEntranceFrame(existing)
		local handles = findDoorHandles(existing)
		if handles then
			Exterior.startDoors(handles)
		end
		Atmosphere.apply()
		Theme.log(string.format("Using saved map in Workspace (%d parts). Map code did not rebuild it.", countParts(existing)))
		return existing
	end

	local old = Workspace:FindFirstChild(MapBuilder.ROOT_NAME)
	if old then
		old:Destroy()
	end
	cleanTemplateObjects()

	local root = Instance.new("Folder")
	root.Name = MapBuilder.ROOT_NAME

	local folders = {
		structure = Theme.folder(root, "Structure"),
		sales = Theme.folder(root, "SalesFloor"),
		back = Theme.folder(root, "BackRooms"),
		exterior = Theme.folder(root, "Exterior"),
		lighting = Theme.folder(root, "Lighting"),
		doors = Theme.folder(root, "Doors"),
		spawn = Theme.folder(root, "Spawn"),
	}

	-- Fixed seed: the same map and the same products on every server start.
	local ctx = {
		root = root,
		folders = folders,
		rng = Random.new(20261229),
	}

	Shell.build(ctx)
	SalesFloor.build(ctx)
	BackRooms.build(ctx)
	local doorHandles = Exterior.build(ctx)
	buildSpawn(folders)
	Atmosphere.apply()

	-- One parent assignment sends the finished map to clients in one batch.
	root.Parent = Workspace
	removeDuplicateMaps(root)
	fixGlassPanes(root)

	-- Door logic runs on the server. Clients only see the moving panels.
	Exterior.startDoors(doorHandles)

	Theme.log(string.format("NIGHT SHIFT map built: %d parts", countParts(root)))
	return root
end

return MapBuilder
