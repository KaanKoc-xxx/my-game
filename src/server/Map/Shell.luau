--[[
	Shell
	Floors, outer walls, inner walls, ceiling/roof, the office window and	doorway frames. Room layout (top-down, X = east/west, Z = north/south):

	  Sales floor:  X -59..59,  Z -9..39   (entrance in the front wall at Z=40)
	  Storage:      X -59..-21, Z -41..-11 (bay door in the back wall at Z=-42)
	  Break room:   X -19..3,   Z -41..-19
	  Security:     X 5..23,    Z -41..-19
	  Office:       X 33..59,   Z -41..-11 (window to the sales floor)
	  Corridor H:   X -19..31,  Z -17..-11 (leads from the sales floor)
	  Corridor V:   X 25..31,   Z -41..-17 (office and security doors)
]]

local Theme = require(script.Parent.Theme)
local Props = require(script.Parent.Props)

local C = Theme.Colors
local M = Theme.Materials
local FY = Theme.FLOOR_Y

local Shell = {}

-- Wall along X: centered on z, thickness 2.
local function wallX(parent: Instance, name: string, x1: number, x2: number, y1: number, y2: number, z: number, color: Color3, material: Enum.Material)
	return Theme.solid(parent, name, Vector3.new(x2 - x1, y2 - y1, 2), CFrame.new((x1 + x2) / 2, (y1 + y2) / 2, z), color, material)
end

-- Wall along Z: centered on x, thickness 2.
local function wallZ(parent: Instance, name: string, z1: number, z2: number, y1: number, y2: number, x: number, color: Color3, material: Enum.Material)
	return Theme.solid(parent, name, Vector3.new(2, y2 - y1, z2 - z1), CFrame.new(x, (y1 + y2) / 2, (z1 + z2) / 2), color, material)
end

function Shell.build(ctx)
	local folders = ctx.folders
	local structure = Theme.folder(folders.structure, "Walls")
	local floors = Theme.folder(folders.structure, "Floors")
	local frames = Theme.folder(folders.structure, "DoorFrames")

	-- Floors. Top surface is Theme.FLOOR_Y.
	Theme.solid(floors, "SalesFloorSlab", Vector3.new(118, 0.8, 48), CFrame.new(0, FY - 0.4, 15), C.FloorTile, M.Plastic)
	Theme.solid(floors, "BackRoomsSlab", Vector3.new(118, 0.8, 32), CFrame.new(0, FY - 0.4, -25), C.BackFloor, M.Concrete)

	-- Ceiling and roof in one slab. Underside is the ceiling at Y = 16.
	Theme.solid(folders.structure, "Ceiling", Vector3.new(124, 0.8, 84), CFrame.new(0, 16.4, -1), C.Ceiling, M.Concrete)

	local outerM = M.Concrete
	local innerM = M.Plaster

	-- ===== Outer walls (Y 0..16) =====
	-- Front (south) wall at Z = 40. Entrance opening: X -8..8, up to Y 12.
	wallX(structure, "FrontWallLeft", -61, -8, 0, 16, 40, C.OuterWall, outerM)
	wallX(structure, "FrontWallRight", 8, 61, 0, 16, 40, C.OuterWall, outerM)
	wallX(structure, "FrontHeader", -8, 8, 12, 16, 40, C.OuterWall, outerM)

	-- Back (north) wall at Z = -42. Loading bay opening: X -52..-40, up to Y 12.
	wallX(structure, "BackWallLeft", -61, -52, 0, 16, -42, C.OuterWall, outerM)
	wallX(structure, "BackWallRight", -40, 61, 0, 16, -42, C.OuterWall, outerM)
	wallX(structure, "BackHeader", -52, -40, 12, 16, -42, C.OuterWall, outerM)

	-- West and east outer walls.
	wallZ(structure, "WestWall", -41, 39, 0, 16, -60, C.OuterWall, outerM)
	wallZ(structure, "EastWall", -41, 39, 0, 16, 60, C.OuterWall, outerM)

	-- ===== Wall between sales floor and back rooms (Z = -10) =====
	-- Openings: stock door X -43..-37, staff door X -1..5, office window X 42..54 (Y 4..10).
	wallX(structure, "DividerA", -59, -43, 0, 16, -10, C.InnerWall, innerM)
	wallX(structure, "StockDoorHeader", -43, -37, 10, 16, -10, C.InnerWall, innerM)
	wallX(structure, "DividerB", -37, -1, 0, 16, -10, C.InnerWall, innerM)
	wallX(structure, "StaffDoorHeader", -1, 5, 10, 16, -10, C.InnerWall, innerM)
	wallX(structure, "DividerC", 5, 42, 0, 16, -10, C.InnerWall, innerM)
	wallX(structure, "OfficeWindowSill", 42, 54, 0, 4, -10, C.InnerWall, innerM)
	wallX(structure, "OfficeWindowHeader", 42, 54, 10, 16, -10, C.InnerWall, innerM)
	wallX(structure, "DividerD", 54, 59, 0, 16, -10, C.InnerWall, innerM)

	-- Office window: glass plus two bars and a sill.
	local glass = Theme.part(structure, "OfficeWindowGlass", Vector3.new(12, 6, 0.3), CFrame.new(48, 7, -10), C.Glass, M.Plastic, {
		transparency = 0.55,
		reflectance = 0.06,
		collide = true,
		shadow = false,
	})
	glass:SetAttribute("MapGlass", true)
	Theme.decor(structure, "OfficeWindowBarA", Vector3.new(0.14, 6, 0.4), CFrame.new(46, 7, -10), C.Trim, M.Metal)
	Theme.decor(structure, "OfficeWindowBarB", Vector3.new(0.14, 6, 0.4), CFrame.new(50, 7, -10), C.Trim, M.Metal)
	Theme.solid(structure, "OfficeWindowSillBoard", Vector3.new(12.5, 0.2, 2.4), CFrame.new(48, 3.9, -10), C.Trim, M.WoodPlanks)

	-- ===== Storage east wall (X = -20) =====
	-- Door opening to the corridor: Z -17..-13.
	wallZ(structure, "StorageWallA", -41, -17, 0, 16, -20, C.BackWall, innerM)
	wallZ(structure, "StorageDoorHeader", -17, -13, 10, 16, -20, C.BackWall, innerM)
	wallZ(structure, "StorageWallB", -13, -11, 0, 16, -20, C.BackWall, innerM)

	-- ===== Corridor north wall (Z = -18) =====
	-- Segments: X -19..-10, break room door X -10..-6, X -6..23.
	wallX(structure, "CorridorWallA", -19, -10, 0, 16, -18, C.BackWall, innerM)
	wallX(structure, "BreakDoorHeader", -10, -6, 10, 16, -18, C.BackWall, innerM)
	wallX(structure, "CorridorWallB", -6, 23, 0, 16, -18, C.BackWall, innerM)

	-- ===== Break room / security partition (X = 4) =====
	wallZ(structure, "BreakSecurityWall", -41, -18, 0, 16, 4, C.BackWall, innerM)

	-- ===== Security east wall (X = 24), door opening Z -30..-26 =====
	wallZ(structure, "SecurityWallA", -41, -30, 0, 16, 24, C.BackWall, innerM)
	wallZ(structure, "SecurityDoorHeader", -30, -26, 10, 16, 24, C.BackWall, innerM)
	wallZ(structure, "SecurityWallB", -26, -18, 0, 16, 24, C.BackWall, innerM)

	-- ===== Office west wall (X = 32), door opening Z -30..-26 =====
	wallZ(structure, "OfficeWallA", -41, -30, 0, 16, 32, C.BackWall, innerM)
	wallZ(structure, "OfficeDoorHeader", -30, -26, 10, 16, 32, C.BackWall, innerM)
	wallZ(structure, "OfficeWallB", -26, -11, 0, 16, 32, C.BackWall, innerM)

	-- ===== Door frames =====
	Props.doorFrameX(frames, "StockDoorFrame", -43, -37, -10)
	Props.doorFrameX(frames, "StaffDoorFrame", -1, 5, -10)
	Props.doorFrameZ(frames, "StorageDoorFrame", -17, -13, -20)
	Props.doorFrameX(frames, "BreakDoorFrame", -10, -6, -18)
	Props.doorFrameZ(frames, "SecurityDoorFrame", -30, -26, 24)
	Props.doorFrameZ(frames, "OfficeDoorFrame", -30, -26, 32)
end

return Shell
