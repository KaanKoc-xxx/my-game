--[[
	MapBuilder (server only)
	Builds the whole NIGHT SHIFT supermarket from code and puts it in
	Workspace.NightShiftMap. Call MapBuilder.build() once at server start.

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

-- Builds the map and returns the root folder.
function MapBuilder.build()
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

	-- Door logic runs on the server. Clients only see the moving panels.
	Exterior.startDoors(doorHandles)

	Theme.log(string.format("NIGHT SHIFT map built: %d parts", countParts(root)))
	return root
end

return MapBuilder
