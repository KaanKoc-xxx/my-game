--[[
	Furniture
	Reusable furniture and outside objects. Everything is built from parts in
	code. Small decorations have no collision so players do not get stuck.
]]

local Theme = require(script.Parent.Theme)
local Props = require(script.Parent.Props)

local C = Theme.Colors
local M = Theme.Materials

local Furniture = {}

-- Metal desk. Top surface sits at floorY + 2.4. Width along X, depth along Z.
function Furniture.desk(parent: Instance, name: string, x: number, z: number, floorY: number, width: number, depth: number, color: Color3?): Folder
	local folder = Theme.folder(parent, name)
	local c = color or Color3.fromRGB(92, 82, 68)
	Theme.solid(folder, "Top", Vector3.new(width, 0.18, depth), CFrame.new(x, floorY + 2.4, z), c, M.Wood)
	Theme.solid(folder, "SideLeft", Vector3.new(0.15, 2.32, depth - 0.2), CFrame.new(x - width / 2 + 0.3, floorY + 1.16, z), C.MetalDark, M.Plastic)
	Theme.solid(folder, "SideRight", Vector3.new(0.15, 2.32, depth - 0.2), CFrame.new(x + width / 2 - 0.3, floorY + 1.16, z), C.MetalDark, M.Plastic)
	Theme.decor(folder, "ModestyPanel", Vector3.new(width - 0.8, 1.6, 0.1), CFrame.new(x, floorY + 1.5, z + (depth / 2 - 0.25)), C.ShelfDark, M.Plastic)
	return folder
end

-- Simple chair. rotY = 0 means the back is on the +Z side (sitter faces -Z).
function Furniture.chair(parent: Instance, name: string, x: number, z: number, floorY: number, rotY: number?): Folder
	local folder = Theme.folder(parent, name)
	local root = CFrame.new(x, floorY, z) * CFrame.Angles(0, math.rad(rotY or 0), 0)
	Theme.solid(folder, "Seat", Vector3.new(1.5, 0.16, 1.5), root * CFrame.new(0, 1.45, 0), C.PlasticDark, M.Fabric)
	Theme.solid(folder, "Back", Vector3.new(1.5, 1.7, 0.16), root * CFrame.new(0, 2.35, 0.67), C.PlasticDark, M.Fabric)
	Theme.decor(folder, "Leg", Vector3.new(0.9, 1.35, 0.9), root * CFrame.new(0, 0.68, 0), C.MetalDark, M.Metal)
	return folder
end

-- Table with a top at floorY + 2.5, length along X.
function Furniture.table(parent: Instance, name: string, x: number, z: number, floorY: number, length: number, depth: number): Folder
	local folder = Theme.folder(parent, name)
	Theme.solid(folder, "Top", Vector3.new(length, 0.18, depth), CFrame.new(x, floorY + 2.5, z), Color3.fromRGB(126, 112, 92), M.Wood)
	Theme.solid(folder, "LegLeft", Vector3.new(0.18, 2.42, depth - 0.3), CFrame.new(x - length / 2 + 0.45, floorY + 1.21, z), C.MetalDark, M.Metal)
	Theme.solid(folder, "LegRight", Vector3.new(0.18, 2.42, depth - 0.3), CFrame.new(x + length / 2 - 0.45, floorY + 1.21, z), C.MetalDark, M.Metal)
	return folder
end

-- Row of lockers along X. Front faces +Z.
function Furniture.lockerBank(parent: Instance, name: string, x: number, z: number, count: number, floorY: number): Folder
	local folder = Theme.folder(parent, name)
	local width = 1.6
	local pitch = 1.72
	local startX = x - ((count - 1) * pitch) / 2
	for i = 1, count do
		local lx = startX + (i - 1) * pitch
		Theme.solid(folder, "Locker", Vector3.new(width, 5.6, 1.35), CFrame.new(lx, floorY + 2.8, z), Color3.fromRGB(72, 86, 76), M.Metal)
		Theme.decor(folder, "Vent", Vector3.new(width - 0.5, 0.12, 0.06), CFrame.new(lx, floorY + 4.9, z + 0.7), C.PlasticDark, M.Plastic)
		Theme.decor(folder, "Handle", Vector3.new(0.12, 0.55, 0.1), CFrame.new(lx + 0.55, floorY + 2.8, z + 0.72), C.MetalDark, M.Metal)
		Theme.decor(folder, "NumberPlate", Vector3.new(0.55, 0.32, 0.05), CFrame.new(lx, floorY + 3.85, z + 0.71), C.Paper, M.Plastic)
	end
	return folder
end

-- Tall shelving rack for storage. Length runs along Z, stands on floorY.
function Furniture.storageRack(parent: Instance, name: string, x: number, z: number, length: number, floorY: number, rng: Random, opts: any?): Folder
	opts = opts or {}
	local folder = Theme.folder(parent, name)
	local depth = 2.4
	local height = 8
	local half = length / 2 - 0.1

	-- Four upright posts.
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			Theme.solid(folder, "Post", Vector3.new(0.16, height, 0.16), CFrame.new(x + sx * (depth / 2 - 0.1), floorY + height / 2, z + sz * half), C.MetalDark, M.Metal, { shadow = false })
		end
	end

	-- Three shelf boards.
	local levels = { 0.8, 3.1, 5.4 }
	local contents = Theme.folder(folder, "Contents")
	local fill = opts.fill or 0.8
	for _, ly in ipairs(levels) do
		Theme.solid(folder, "Shelf", Vector3.new(depth, 0.12, length), CFrame.new(x, floorY + ly, z), C.Metal, M.Metal, { shadow = false })
		local slots = { -length * 0.32, -length * 0.08, length * 0.18 }
		for _, sz in ipairs(slots) do
			if rng:NextNumber() <= fill then
				Props.box(contents, x + rng:NextNumber(-0.15, 0.15), floorY + ly + 0.06, z + sz + rng:NextNumber(-0.3, 0.3), rng:NextNumber(1.5, 2.1), rng)
			end
		end
	end
	return folder
end

-- Wooden pallet on the floor, optionally with stacked boxes.
function Furniture.pallet(parent: Instance, name: string, x: number, z: number, floorY: number, rng: Random, boxCount: number?): Folder
	local folder = Theme.folder(parent, name)
	Theme.solid(folder, "Pallet", Vector3.new(4, 0.3, 4), CFrame.new(x, floorY + 0.15, z), C.Wood, M.WoodPlanks)
	local count = boxCount or 3
	for i = 1, count do
		local bx = x + rng:NextNumber(-0.8, 0.8)
		local bz = z + rng:NextNumber(-0.8, 0.8)
		local size = rng:NextNumber(1.6, 2.1)
		local baseY = floorY + 0.3
		if i > 1 and rng:NextNumber() < 0.45 then
			baseY = floorY + 0.3 + size * 0.8
		end
		Props.box(folder, bx, baseY, bz, size, rng)
	end
	return folder
end

-- Vending machine against a wall. Front faces +X. Width along Z.
function Furniture.vendingMachine(parent: Instance, name: string, x: number, z: number, floorY: number): Folder
	local folder = Theme.folder(parent, name)
	local body = Theme.solid(folder, "Body", Vector3.new(1.8, 6.4, 3.4), CFrame.new(x, floorY + 3.2, z), Color3.fromRGB(26, 44, 78), M.Metal)
	body.CastShadow = true
	local panel = Theme.decor(folder, "GlowPanel", Vector3.new(0.08, 3.9, 2.6), CFrame.new(x + 0.93, floorY + 4.0, z - 0.05), Color3.fromRGB(58, 82, 92), M.Plastic)
	Theme.textOn(panel, Enum.NormalId.Right, "SNACKS\n\nOUT OF ORDER", {
		textColor = Color3.fromRGB(158, 186, 190),
		backColor = Color3.fromRGB(40, 58, 66),
		textSize = 22,
		font = Enum.Font.SourceSansBold,
		pixelsPerStud = 64,
		pad = 4,
	})
	Theme.decor(folder, "CoinSlot", Vector3.new(0.1, 1.0, 0.7), CFrame.new(x + 0.94, floorY + 2.2, z + 1.25), C.MetalDark, M.Metal)
	return folder
end

-- Wall-mounted CCTV monitor. The screen faces +Z.
function Furniture.cctvMonitor(parent: Instance, name: string, x: number, y: number, z: number, text: string): Part
	local monitor = Theme.part(parent, name, Vector3.new(2.8, 1.9, 0.28), CFrame.new(x, y, z), C.PlasticDark, M.Plastic, { collide = true, shadow = false })
	Theme.textOn(monitor, Enum.NormalId.Back, text, {
		textColor = C.ScreenText,
		backColor = C.Screen,
		textSize = 22,
		font = Enum.Font.Code,
		pixelsPerStud = 64,
		pad = 4,
	})
	return monitor
end

-- Tall metal cabinet with three drawers. Front faces +X.
function Furniture.filingCabinet(parent: Instance, name: string, x: number, z: number, floorY: number): Folder
	local folder = Theme.folder(parent, name)
	Theme.solid(folder, "Body", Vector3.new(1.8, 4.2, 1.9), CFrame.new(x, floorY + 2.1, z), Color3.fromRGB(84, 88, 90), M.Metal)
	for i = 0, 2 do
		Theme.decor(folder, "Handle", Vector3.new(0.1, 0.14, 0.7), CFrame.new(x + 0.92, floorY + 0.95 + i * 1.25, z), C.MetalDark, M.Metal)
	end
	return folder
end

-- Open bookshelf with binders. Runs along X, front faces +Z.
function Furniture.bookshelf(parent: Instance, name: string, x: number, z: number, floorY: number, width: number, rng: Random): Folder
	local folder = Theme.folder(parent, name)
	local height = 6.4
	local depth = 1.4
	Theme.solid(folder, "Back", Vector3.new(width, height, 0.12), CFrame.new(x, floorY + height / 2, z - depth / 2 + 0.06), Color3.fromRGB(58, 46, 36), M.WoodPlanks)
	for _, sx in ipairs({ -1, 1 }) do
		Theme.solid(folder, "Side", Vector3.new(0.15, height, depth), CFrame.new(x + sx * (width / 2 - 0.075), floorY + height / 2, z), Color3.fromRGB(58, 46, 36), M.WoodPlanks)
	end
	local levels = { 0.3, 2.2, 4.1 }
	local binderColors = { Color3.fromRGB(112, 38, 34), Color3.fromRGB(34, 54, 86), Color3.fromRGB(40, 74, 52), Color3.fromRGB(96, 86, 44), C.Paper }
	for _, ly in ipairs(levels) do
		Theme.decor(folder, "Board", Vector3.new(width - 0.2, 0.12, depth), CFrame.new(x, floorY + ly, z), Color3.fromRGB(72, 58, 44), M.WoodPlanks)
		local count = 5
		for i = 1, count do
			if rng:NextNumber() < 0.8 then
				local bx = x - width / 2 + 0.55 + (i - 1) * ((width - 1.0) / (count - 1))
				local col = binderColors[rng:NextInteger(1, #binderColors)]
				Theme.decor(folder, "Binder", Vector3.new(0.42, rng:NextNumber(1.1, 1.35), 0.95), CFrame.new(bx, floorY + ly + 0.7, z), col, M.Plastic)
			end
		end
	end
	Theme.solid(folder, "Top", Vector3.new(width, 0.15, depth), CFrame.new(x, floorY + height, z), Color3.fromRGB(58, 46, 36), M.WoodPlanks)
	return folder
end

-- Parked car. Runs along Z (front toward -Z). roofColor is a dark glass/window tint.
function Furniture.car(parent: Instance, name: string, x: number, z: number, groundY: number, color: Color3, rotY: number?): Model
	local model = Instance.new("Model")
	model.Name = name
	local root = CFrame.new(x, groundY, z) * CFrame.Angles(0, math.rad(rotY or 0), 0)

	local function add(partName: string, size: Vector3, offset: CFrame, col: Color3, material: Enum.Material)
		local part = Theme.solid(model, partName, size, root * offset, col, material, { shadow = false })
		part.CanTouch = false
		return part
	end

	add("Body", Vector3.new(5.6, 1.9, 11.2), CFrame.new(0, 1.65, 0), color, M.Plastic)
	add("Cabin", Vector3.new(5.0, 1.55, 5.4), CFrame.new(0, 3.25, 0.5), Color3.fromRGB(26, 32, 38), M.Glass)
	add("Roof", Vector3.new(4.6, 0.16, 4.0), CFrame.new(0, 4.08, 0.5), color, M.Plastic)
	add("BumperFront", Vector3.new(5.7, 0.5, 0.5), CFrame.new(0, 0.95, -5.5), C.MetalDark, M.Plastic)
	add("BumperRear", Vector3.new(5.7, 0.5, 0.5), CFrame.new(0, 0.95, 5.5), C.MetalDark, M.Plastic)
	add("HeadlightLeft", Vector3.new(1.0, 0.45, 0.12), CFrame.new(-1.8, 1.85, -5.62), Color3.fromRGB(120, 120, 108), M.Plastic)
	add("HeadlightRight", Vector3.new(1.0, 0.45, 0.12), CFrame.new(1.8, 1.85, -5.62), Color3.fromRGB(120, 120, 108), M.Plastic)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -3.5, 3.5 }) do
			local wheel = Theme.part(model, "Wheel", Vector3.new(1.9, 1.35, 1.35), root * CFrame.new(sx * 2.65, 0.78, sz), C.PlasticDark, M.Plastic, { shape = Enum.PartType.Cylinder, axis = "x", shadow = false })
			wheel.CanTouch = false
		end
	end

	model.PrimaryPart = model:FindFirstChild("Body")
	model.Parent = parent
	return model
end

-- Box truck for the loading area. Runs along Z, cab toward -Z.
function Furniture.truck(parent: Instance, name: string, x: number, z: number, groundY: number): Model
	local model = Instance.new("Model")
	model.Name = name
	local root = CFrame.new(x, groundY, z)

	local function add(partName: string, size: Vector3, offset: CFrame, col: Color3, material: Enum.Material)
		local part = Theme.solid(model, partName, size, root * offset, col, material, { shadow = false })
		part.CanTouch = false
		return part
	end

	add("Trailer", Vector3.new(9, 10, 20), CFrame.new(0, 6.4, 3), Color3.fromRGB(176, 174, 164), M.Metal)
	add("TrailerStripe", Vector3.new(9.1, 1.1, 20.1), CFrame.new(0, 4.6, 3), Color3.fromRGB(58, 78, 64), M.Plastic)
	add("Chassis", Vector3.new(7.6, 0.7, 26), CFrame.new(0, 1.25, -1), C.MetalDark, M.Plastic)
	add("Cab", Vector3.new(7.6, 5.6, 6.2), CFrame.new(0, 4.3, -12.2), Color3.fromRGB(52, 64, 78), M.Plastic)
	add("Windshield", Vector3.new(6.8, 1.9, 0.2), CFrame.new(0, 5.6, -15.25), Color3.fromRGB(22, 28, 34), M.Glass)
	add("Grille", Vector3.new(5.6, 1.2, 0.25), CFrame.new(0, 3.0, -15.3), C.MetalDark, M.Plastic)
	add("RollDoor", Vector3.new(6.6, 7.2, 0.25), CFrame.new(0, 5.6, 13.05), Color3.fromRGB(124, 126, 122), M.Metal)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -10.5, 5.5, 9.5 }) do
			local wheel = Theme.part(model, "Wheel", Vector3.new(2.6, 1.9, 1.9), root * CFrame.new(sx * 3.7, 1.05, sz), C.PlasticDark, M.Plastic, { shape = Enum.PartType.Cylinder, axis = "x", shadow = false })
			wheel.CanTouch = false
		end
	end

	model.PrimaryPart = model:FindFirstChild("Trailer")
	model.Parent = parent
	return model
end

-- Large metal dumpster. Runs along X, lid closed.
function Furniture.dumpster(parent: Instance, name: string, x: number, z: number, groundY: number): Folder
	local folder = Theme.folder(parent, name)
	Theme.solid(folder, "Body", Vector3.new(6.4, 4.2, 3.4), CFrame.new(x, groundY + 2.1, z), Color3.fromRGB(52, 74, 62), M.Metal)
	Theme.solid(folder, "Lid", Vector3.new(6.6, 0.25, 3.6), CFrame.new(x, groundY + 4.35, z), C.PlasticDark, M.Plastic)
	Theme.decor(folder, "RibLeft", Vector3.new(0.25, 3.6, 3.5), CFrame.new(x - 2.2, groundY + 2.1, z), Color3.fromRGB(44, 62, 54), M.Metal)
	Theme.decor(folder, "RibRight", Vector3.new(0.25, 3.6, 3.5), CFrame.new(x + 2.2, groundY + 2.1, z), Color3.fromRGB(44, 62, 54), M.Metal)
	return folder
end

-- Traffic cone.
function Furniture.cone(parent: Instance, name: string, x: number, z: number, groundY: number): Folder
	local folder = Theme.folder(parent, name)
	Theme.solid(folder, "Base", Vector3.new(1.2, 0.15, 1.2), CFrame.new(x, groundY + 0.075, z), C.PlasticDark, M.Plastic)
	Theme.decor(folder, "Cone", Vector3.new(1.5, 0.55, 0.55), CFrame.new(x, groundY + 0.85, z), Color3.fromRGB(186, 92, 34), M.Plastic, { shape = Enum.PartType.Cylinder })
	return folder
end

return Furniture
