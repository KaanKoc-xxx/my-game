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
-- Transparent panes become clear plastic with 0.9 transparency (almost see-through),
-- so they never glitch and they do not put a white veil over the view.
local PANE_NAMES = {
	SlidingDoorLeft = true,
	SlidingDoorRight = true,
	GlassDoor = true,
	OfficeWindowGlass = true,
}
local function fixGlassPanes(root: Instance)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") and (d.Transparency or 0) > 0.01 then
			local isGlass = d.Material == Enum.Material.Glass or PANE_NAMES[d.Name] == true
			if isGlass then
				d.Material = Enum.Material.SmoothPlastic
				if (d.Transparency or 0) < 0.9 then
					d.Transparency = 0.9
				end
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

--[[
	Z-FIGHT SCAN
	Finds axis-aligned opaque block parts that show two faces on the same plane
	with the same normal and an overlapping rectangle. Such faces flicker.
	It prints a summary, removes exact duplicate parts, then resizes or offsets
	the smaller part on the shared face by 0.06 studs so the faces do not fight.
]]
local function zfightScan(root: Instance)
	local function collect()
		local list = {}
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") then
				local okShape, shape = pcall(function()
					return d.Shape
				end)
				local isBlock = (not okShape) or shape == nil or shape == Enum.PartType.Block
				local tr = d.Transparency or 0
				if isBlock and tr < 0.01 then
					local cf = d.CFrame
					local ident = true
					local okv, xv = pcall(function()
						return cf.XVector, cf.YVector, cf.ZVector
					end)
					if okv and xv ~= nil then
						local x, y, z = cf.XVector, cf.YVector, cf.ZVector
						ident = math.abs(x.X - 1) < 1e-4 and math.abs(y.Y - 1) < 1e-4 and math.abs(z.Z - 1) < 1e-4
							and math.abs(x.Y) < 1e-4 and math.abs(x.Z) < 1e-4
							and math.abs(y.X) < 1e-4 and math.abs(y.Z) < 1e-4
							and math.abs(z.X) < 1e-4 and math.abs(z.Y) < 1e-4
					end
					if ident then
						local s, p = d.Size, cf.Position
						table.insert(list, {
							inst = d,
							name = d.Name,
							parent = d.Parent and d.Parent.Name or "?",
							sx = s.X, sy = s.Y, sz = s.Z,
							px = p.X, py = p.Y, pz = p.Z,
						})
					end
				end
			end
		end
		return list
	end

	local function facesOf(a)
		return {
			{ "x", 1, a.px + a.sx / 2, a.py - a.sy / 2, a.py + a.sy / 2, a.pz - a.sz / 2, a.pz + a.sz / 2 },
			{ "x", -1, a.px - a.sx / 2, a.py - a.sy / 2, a.py + a.sy / 2, a.pz - a.sz / 2, a.pz + a.sz / 2 },
			{ "y", 1, a.py + a.sy / 2, a.px - a.sx / 2, a.px + a.sx / 2, a.pz - a.sz / 2, a.pz + a.sz / 2 },
			{ "y", -1, a.py - a.sy / 2, a.px - a.sx / 2, a.px + a.sx / 2, a.pz - a.sz / 2, a.pz + a.sz / 2 },
			{ "z", 1, a.pz + a.sz / 2, a.px - a.sx / 2, a.px + a.sx / 2, a.py - a.sy / 2, a.py + a.sy / 2 },
			{ "z", -1, a.pz - a.sz / 2, a.px - a.sx / 2, a.px + a.sx / 2, a.py - a.sy / 2, a.py + a.sy / 2 },
		}
	end

	local function findConflicts()
		local parts = collect()
		local faces = {}
		for _, a in ipairs(parts) do
			for _, f in ipairs(facesOf(a)) do
				local key = f[1] .. (f[2] == 1 and "+" or "-") .. string.format("%.3f", f[3])
				faces[key] = faces[key] or {}
				table.insert(faces[key], { part = a, o1a = f[4], o1b = f[5], o2a = f[6], o2b = f[7] })
			end
		end
		local out = {}
		for key, list in pairs(faces) do
			if #list > 1 then
				for i = 1, #list do
					for j = i + 1, #list do
						local a, b = list[i], list[j]
						local o1 = math.min(a.o1b, b.o1b) - math.max(a.o1a, b.o1a)
						local o2 = math.min(a.o2b, b.o2b) - math.max(a.o2a, b.o2a)
						if o1 > 0.01 and o2 > 0.01 then
							table.insert(out, { key = key, a = a.part, b = b.part })
						end
					end
				end
			end
		end
		return out, parts
	end

	-- 1. Remove exact duplicate parts (same position, size and parent).
	local parts = collect()
	local seen = {}
	local removed = 0
	for _, a in ipairs(parts) do
		local key = string.format("%s|%.3f,%.3f,%.3f|%.3f,%.3f,%.3f", a.parent, a.px, a.py, a.pz, a.sx, a.sy, a.sz)
		if seen[key] then
			a.inst:Destroy()
			removed += 1
		else
			seen[key] = true
		end
	end

	-- 2. Find and report coplanar overlapping faces before changing anything.
	local conflicts = findConflicts()
	local models = {}
	for _, c in ipairs(conflicts) do
		local p = c.a.parent .. "/" .. c.a.name
		models[p] = (models[p] or 0) + 1
	end
	local modelList = {}
	for p, n in pairs(models) do
		table.insert(modelList, { path = p, n = n })
	end
	table.sort(modelList, function(m, n)
		return m.n > n.n
	end)
	Theme.log(string.format("Z-FIGHT SCAN: duplicates=%d, overlapping face pairs=%d across %d part groups", removed, #conflicts, #modelList))
	for i = 1, math.min(12, #modelList) do
		Theme.log(string.format("  overlap x%d: %s", modelList[i].n, modelList[i].path))
	end

	-- 3. Fix: the largest part keeps its face; smaller parts shrink or move 0.06 studs.
	local totalChanged = 0
	for _ = 1, 6 do
		local conf, all = findConflicts()
		if #conf == 0 then
			break
		end
		local groups = {}
		for _, c in ipairs(conf) do
			groups[c.key] = groups[c.key] or { ax = string.sub(c.key, 1, 1), side = (string.sub(c.key, 2, 2) == "+") and 1 or -1, list = {} }
			table.insert(groups[c.key].list, c)
		end
		local volume = {}
		for _, p in ipairs(all) do
			volume[p] = p.sx * p.sy * p.sz
		end
		local marks = {}
		local function boxesOverlapOnPlane(p, k, ax, side)
			local px0, px1 = p.px - p.sx / 2, p.px + p.sx / 2
			local py0, py1 = p.py - p.sy / 2, p.py + p.sy / 2
			local pz0, pz1 = p.pz - p.sz / 2, p.pz + p.sz / 2
			local kx0, kx1 = k.px - k.sx / 2, k.px + k.sx / 2
			local ky0, ky1 = k.py - k.sy / 2, k.py + k.sy / 2
			local kz0, kz1 = k.pz - k.sz / 2, k.pz + k.sz / 2
			local planeP = side == 1 and (ax == "x" and px1 or ax == "y" and py1 or pz1) or (ax == "x" and px0 or ax == "y" and py0 or pz0)
			local planeK = side == 1 and (ax == "x" and kx1 or ax == "y" and ky1 or kz1) or (ax == "x" and kx0 or ax == "y" and ky0 or kz0)
			if math.abs(planeP - planeK) >= 0.0015 then
				return false
			end
			local o1, o2
			if ax == "x" then
				o1 = math.min(py1, ky1) - math.max(py0, ky0)
				o2 = math.min(pz1, kz1) - math.max(pz0, kz0)
			elseif ax == "y" then
				o1 = math.min(px1, kx1) - math.max(px0, kx0)
				o2 = math.min(pz1, kz1) - math.max(pz0, kz0)
			else
				o1 = math.min(px1, kx1) - math.max(px0, kx0)
				o2 = math.min(py1, ky1) - math.max(py0, ky0)
			end
			return o1 > 0.01 and o2 > 0.01
		end
		for key, g in pairs(groups) do
			local members = {}
			local inGroup = {}
			for _, c in ipairs(g.list) do
				for _, p in ipairs({ c.a, c.b }) do
					if not inGroup[p] then
						inGroup[p] = true
						table.insert(members, p)
					end
				end
			end
			table.sort(members, function(a, b)
				if math.abs(volume[a] - volume[b]) > 1e-6 then
					return volume[a] > volume[b]
				end
				return (a.parent .. a.name) < (b.parent .. b.name)
			end)
			local keep = {}
			for _, p in ipairs(members) do
				local loser = false
				for _, k in ipairs(keep) do
					if boxesOverlapOnPlane(p, k, g.ax, g.side) then
						loser = true
						break
					end
				end
				if loser then
					marks[p] = marks[p] or {}
					marks[p][g.ax] = marks[p][g.ax] or {}
					marks[p][g.ax][g.side] = true
				else
					table.insert(keep, p)
				end
			end
		end
		local changed = 0
		for p, m in pairs(marks) do
			local sx, sy, sz = p.sx, p.sy, p.sz
			local px, py, pz = p.px, p.py, p.pz
			for ax, sides in pairs(m) do
				local thick = ax == "x" and sx or (ax == "y" and sy or sz)
				local both = sides[1] and sides[-1]
				if both then
					local inset = (thick >= 0.24) and 0.06 or math.min(0.03, thick * 0.2)
					if ax == "x" then
						sx -= inset * 2
					elseif ax == "y" then
						sy -= inset * 2
					else
						sz -= inset * 2
					end
				else
					local side = sides[1] and 1 or -1
					if thick >= 0.2 then
						local inset = 0.06
						if ax == "x" then
							sx -= inset
							px -= side * inset / 2
						elseif ax == "y" then
							sy -= inset
							py -= side * inset / 2
						else
							sz -= inset
							pz -= side * inset / 2
						end
					else
						local move = 0.06
						if ax == "x" then
							px += side * move
						elseif ax == "y" then
							py += side * move
						else
							pz += side * move
						end
					end
				end
			end
			p.sx, p.sy, p.sz = sx, sy, sz
			p.px, p.py, p.pz = px, py, pz
			local ok, err = pcall(function()
				p.inst.Size = Vector3.new(sx, sy, sz)
				p.inst.CFrame = CFrame.new(px, py, pz)
			end)
			if ok then
				changed += 1
			end
		end
		totalChanged += changed
		if changed == 0 then
			break
		end
	end
	local remaining = findConflicts()
	Theme.log(string.format("Z-FIGHT FIX: removed %d duplicate parts, adjusted %d parts by 0.06 studs, overlaps left=%d", removed, totalChanged, #remaining))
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
		zfightScan(existing)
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
	zfightScan(root)

	-- Door logic runs on the server. Clients only see the moving panels.
	Exterior.startDoors(doorHandles)

	Theme.log(string.format("NIGHT SHIFT map built: %d parts", countParts(root)))
	return root
end

return MapBuilder
