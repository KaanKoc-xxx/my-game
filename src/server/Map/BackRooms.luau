--[[
	BackRooms
	Employee-only areas behind the sales floor:
	  Storage   X -59..-21, Z -41..-11  (racks, pallets, loading bay roll-up door)
	  BreakRoom X -19..3,   Z -41..-19
	  Security  X 5..23,    Z -41..-19  (CCTV monitors, desk, server rack)
	  Office    X 33..59,   Z -41..-11  (manager desk, rota, paperwork)
	  Corridors H: X -19..31, Z -17..-11 and V: X 25..31, Z -41..-17
]]

local Theme = require(script.Parent.Theme)
local Props = require(script.Parent.Props)
local Furniture = require(script.Parent.Furniture)

local C = Theme.Colors
local M = Theme.Materials
local FY = Theme.FLOOR_Y

local BackRooms = {}

local function buildStorage(ctx, fixtures)
	local storage = Theme.folder(ctx.folders.back, "Storage")
	local rng = ctx.rng

	-- Metal racks along the west wall and one on the corridor wall.
	Furniture.storageRack(storage, "RackWestA", -57.4, -35, 11, FY, rng)
	Furniture.storageRack(storage, "RackWestB", -57.4, -21, 11, FY, rng, { fill = 0.7 })
	Furniture.storageRack(storage, "RackEast", -22.6, -34, 11, FY, rng, { fill = 0.65 })

	-- Floor pallets with stock and back room clutter.
	Furniture.pallet(storage, "PalletA", -46, -20, FY, rng, 4)
	Furniture.pallet(storage, "PalletB", -36, -36, FY, rng, 3)
	Furniture.pallet(storage, "PalletC", -32, -17, FY, rng, 3)

	-- Pallet jack left in the middle of the floor.
	local jack = Theme.folder(storage, "PalletJack")
	Theme.solid(jack, "Body", Vector3.new(1.0, 0.9, 2.2), CFrame.new(-37.2, FY + 0.45, -25), Color3.fromRGB(166, 138, 42), M.Metal)
	Theme.decor(jack, "Handle", Vector3.new(0.16, 3.0, 0.16), CFrame.new(-37.2, FY + 2.2, -24.0), C.MetalDark, M.Metal)

	-- Roll-up loading bay door in the back wall opening (X -52..-40, up to Y 12).
	local bay = Theme.folder(storage, "LoadingBayDoor")
	local slatH = (11.9 - 0.35) / 6
	for i = 1, 6 do
		local y = 0.35 + slatH * (i - 0.5)
		Theme.solid(bay, "Slat" .. i, Vector3.new(12.05, slatH - 0.04, 0.25), CFrame.new(-46, y, -42), Color3.fromRGB(102, 106, 108), M.Metal, { shadow = false })
	end
	Theme.solid(bay, "RailLeft", Vector3.new(0.35, 12, 0.5), CFrame.new(-52.15, 6, -41.8), C.Trim, M.Metal)
	Theme.solid(bay, "RailRight", Vector3.new(0.35, 12, 0.5), CFrame.new(-39.85, 6, -41.8), C.Trim, M.Metal)

	-- Sign above the bay door, seen from inside the storage room.
	Props.signBoard(storage, "BaySignInside", Vector3.new(8, 1.2, 0.12), CFrame.new(-46, 13.6, -40.93), Enum.NormalId.Back, nil, "LOADING BAY 1", {
		textSize = 34,
		pixelsPerStud = 56,
		color = C.SignBoardDark,
	})

	-- "STORAGE" sign above the corridor door (corridor side).
	Props.signBoard(storage, "StorageSign", Vector3.new(0.12, 1.0, 4.6), CFrame.new(-18.93, 11.3, -15), Enum.NormalId.Right, nil, "STORAGE", {
		textSize = 32,
		pixelsPerStud = 56,
		color = C.SignBoardDark,
	})

	-- Yellow bay lane markings on the floor.
	Theme.decor(storage, "BayLaneLineA", Vector3.new(0.22, 0.03, 26), CFrame.new(-51.6, FY + 0.015, -27), C.HazardYellow, M.Plastic)
	Theme.decor(storage, "BayLaneLineB", Vector3.new(0.22, 0.03, 26), CFrame.new(-40.4, FY + 0.015, -27), C.HazardYellow, M.Plastic)
	Theme.decor(storage, "BayLaneStop", Vector3.new(11.4, 0.03, 0.22), CFrame.new(-46, FY + 0.015, -14.2), C.HazardYellow, M.Plastic)

	-- Loose stock boxes on the floor.
	for i = 1, 5 do
		Props.box(storage, -30.5 + rng:NextNumber(-1.5, 1.5) + (i % 2) * 2.2, FY + 0.3 * (i % 2), -30 + i * 1.9 + rng:NextNumber(-0.5, 0.5), rng:NextNumber(1.3, 1.8), rng)
	end

	-- Three brighter lights: one unstable near the bay, two steady fill lights.
	Props.fluorescent(fixtures, "StorageLightA", -38, -26, { rotY = 90, length = 4.6, mode = "unstable", brightness = 0.85, range = 30, color = C.LightCold })
	Props.fluorescent(fixtures, "StorageLightB", -50, -18, { rotY = 90, length = 3.6, mode = "steady", brightness = 0.75, range = 28, color = C.LightCold })
	Props.fluorescent(fixtures, "StorageLightC", -30, -35, { rotY = 90, length = 4.6, mode = "dying", brightness = 0.8, range = 28, color = C.LightCold })
end

local function buildBreakRoom(ctx, fixtures)
	local br = Theme.folder(ctx.folders.back, "BreakRoom")
	local rng = ctx.rng

	-- Lockers on the north wall.
	Furniture.lockerBank(br, "Lockers", -11, -40.15, 4, FY)

	-- Break table with chairs on both sides.
	Furniture.table(br, "BreakTable", -8.5, -29.5, FY, 6, 3)
	local tableTop = FY + 2.59
	Furniture.chair(br, "ChairA", -10.2, -27.3, FY, 0)
	Furniture.chair(br, "ChairB", -6.8, -27.3, FY, 0)
	Furniture.chair(br, "ChairC", -10.2, -31.7, FY, 180)
	Furniture.chair(br, "ChairD", -6.8, -31.7, FY, 180)
	Theme.decor(br, "Mug", Vector3.new(0.8, 0.44, 0.44), CFrame.new(-7.4, tableTop + 0.4, -29.3), Color3.fromRGB(206, 198, 178), M.Plastic, { shape = Enum.PartType.Cylinder })
	Theme.decor(br, "Papers", Vector3.new(1.0, 0.03, 1.3), CFrame.new(-9.9, tableTop + 0.02, -29.9), C.Paper, M.Plastic)

	-- Counter along the east wall with a microwave and a coffee maker.
	local counter = Theme.folder(br, "Kitchenette")
	Theme.solid(counter, "Counter", Vector3.new(1.8, 2.8, 8), CFrame.new(2.05, FY + 1.4, -33), Color3.fromRGB(122, 124, 124), M.Plastic)
	Theme.solid(counter, "CounterTop", Vector3.new(2.0, 0.12, 8.2), CFrame.new(2.0, FY + 2.86, -33), Color3.fromRGB(68, 70, 74), M.Plastic)
	local counterTop = FY + 2.92
	Theme.decor(counter, "Microwave", Vector3.new(1.2, 0.9, 1.6), CFrame.new(2.0, counterTop + 0.45, -35.2), Color3.fromRGB(146, 146, 140), M.Metal)
	Theme.decor(counter, "MicrowaveDoor", Vector3.new(0.06, 0.66, 1.05), CFrame.new(1.38, counterTop + 0.46, -35.38), Color3.fromRGB(28, 32, 36), M.Plastic)
	Theme.decor(counter, "CoffeeMaker", Vector3.new(0.8, 1.1, 0.9), CFrame.new(2.1, counterTop + 0.55, -31.2), C.PlasticDark, M.Plastic)

	-- Vending machine on the west wall, out of order.
	Furniture.vendingMachine(br, "VendingMachine", -18.05, -24, FY)

	-- Notice board on the east wall. Environmental storytelling.
	local board = Theme.solid(br, "NoticeBoard", Vector3.new(0.12, 3.2, 5.0), CFrame.new(2.94, 5.6, -24.2), Color3.fromRGB(40, 37, 32), M.Plastic, { shadow = false })
	Theme.textOn(board, Enum.NormalId.Left,
		"NIGHT CREW NOTICE\n\n- Restock aisle 4 by 03:00\n- Do NOT use the back freezer\n- If lights flicker, keep working\n- Report odd sounds to manager", {
			textColor = Color3.fromRGB(224, 216, 190),
			backColor = Color3.fromRGB(40, 37, 32),
			textSize = 22,
			pixelsPerStud = 80,
			font = Enum.Font.SourceSansBold,
			wrap = true,
			xAlign = Enum.TextXAlignment.Left,
			yAlign = Enum.TextYAlignment.Top,
			pad = 8,
		})

	-- Trash bin in the corner.
	Theme.decor(br, "TrashBin", Vector3.new(1.8, 1.0, 1.0), CFrame.new(-17.9, FY + 0.9, -37.6), Color3.fromRGB(44, 48, 46), M.Metal, { shape = Enum.PartType.Cylinder })

	-- "BREAK ROOM" sign above the corridor door.
	Props.signBoard(br, "BreakRoomSign", Vector3.new(4.6, 1.0, 0.12), CFrame.new(-8, 11.3, -17.07), Enum.NormalId.Back, nil, "BREAK ROOM", {
		textSize = 32,
		pixelsPerStud = 56,
		color = C.SignBoardDark,
	})

	-- Kettle next to the coffee maker.
	Theme.decor(counter, "Kettle", Vector3.new(0.7, 0.6, 0.7), CFrame.new(2.05, counterTop + 0.3, -33.1), Color3.fromRGB(196, 194, 186), M.Metal)
	Theme.decor(counter, "KettleLid", Vector3.new(0.24, 0.14, 0.24), CFrame.new(2.05, counterTop + 0.67, -33.1), C.PlasticDark, M.Plastic)

	-- Wall clock on the north wall.
	Props.wallClock(br, "WallClock", -14, 8.2, -19.14, Enum.NormalId.Back, "03:12")

	-- Poster on the back wall: employee of the month.
	Props.signBoard(br, "PosterEmployee", Vector3.new(4.4, 2.8, 0.16), CFrame.new(-11, 6.8, -40.85), Enum.NormalId.Back, nil, "EMPLOYEE OF THE MONTH\n\n(VACANT)", {
		color = C.SignBoardDark,
		textColor = C.SignText,
		textSize = 26,
		pixelsPerStud = 56,
		pad = 6,
	})

	-- Two warm lights: the main fixture and a smaller one over the kitchenette.
	Props.fluorescent(fixtures, "BreakRoomLight", -10, -29, { rotY = 90, length = 4.0, mode = "dying", brightness = 0.9, range = 26, color = C.LightWarm })
	Props.fluorescent(fixtures, "BreakRoomLightB", -3, -33, { rotY = 0, length = 2.6, mode = "steady", brightness = 0.8, range = 20, color = C.LightWarm })
end

local function buildSecurity(ctx, fixtures)
	local sec = Theme.folder(ctx.folders.back, "Security")

	-- CCTV monitor bank on the north wall.
	local cctv = Theme.folder(sec, "CCTV")
	local monitorBoard = Theme.decor(cctv, "MonitorBoard", Vector3.new(10.6, 4.4, 0.25), CFrame.new(14, FY + 6.9, -40.87), C.PlasticDark, M.Plastic)
	-- Soft screen glow from the monitor bank.
	Props.attachLight(monitorBoard, { class = "PointLight", color = Color3.fromRGB(150, 210, 180), brightness = 0.55, range = 14, mode = "steady" })

	local feeds = {
		{ x = 10.4, y = FY + 5.9, text = "CAM 01\nSALES FLOOR" },
		{ x = 14.0, y = FY + 5.9, text = "CAM 02\nCHECKOUT" },
		{ x = 17.6, y = FY + 5.9, text = "CAM 03\nAISLES" },
		{ x = 10.4, y = FY + 8.0, text = "CAM 04\nENTRANCE" },
		{ x = 14.0, y = FY + 8.0, text = "CAM 05\nSTORAGE" },
		{ x = 17.6, y = FY + 8.0, text = "CAM 06\nNO SIGNAL" },
	}
	for i, feed in ipairs(feeds) do
		Furniture.cctvMonitor(cctv, "Monitor" .. i, feed.x, feed.y, -40.55, feed.text)
	end

	-- Desk, chair and small items.
	Furniture.desk(sec, "SecurityDesk", 14, -28.5, FY, 7, 2.8, Color3.fromRGB(74, 78, 82))
	local deskTop = FY + 2.49
	Theme.decor(sec, "Keyboard", Vector3.new(1.8, 0.08, 0.6), CFrame.new(14, deskTop + 0.04, -29.3), C.PlasticDark, M.Plastic)
	Theme.decor(sec, "Radio", Vector3.new(0.8, 0.5, 0.5), CFrame.new(16.6, deskTop + 0.25, -28.1), C.PlasticDark, M.Plastic)
	Theme.decor(sec, "Mug", Vector3.new(0.75, 0.44, 0.44), CFrame.new(11.6, deskTop + 0.37, -28.0), Color3.fromRGB(198, 192, 174), M.Plastic, { shape = Enum.PartType.Cylinder })
	Furniture.chair(sec, "SecurityChair", 14, -26.6, FY, 0)

	-- Server rack against the east wall with a small status LED strip.
	Theme.solid(sec, "ServerRack", Vector3.new(1.8, 6.5, 2.4), CFrame.new(22.05, FY + 3.25, -37), Color3.fromRGB(26, 27, 30), M.Metal)
	Theme.decor(sec, "ServerLED_A", Vector3.new(0.06, 0.14, 1.7), CFrame.new(21.13, FY + 4.8, -37), C.NeonGreen, M.Neon)
	Theme.decor(sec, "ServerLED_B", Vector3.new(0.06, 0.12, 0.5), CFrame.new(21.13, FY + 4.1, -36.4), Color3.fromRGB(210, 160, 60), M.Neon)

	-- "SECURITY" sign above the door on the corridor V side.
	Props.signBoard(sec, "SecuritySign", Vector3.new(0.12, 1.0, 4.4), CFrame.new(25.07, 11.3, -28), Enum.NormalId.Right, nil, "SECURITY", {
		textSize = 32,
		pixelsPerStud = 56,
		color = C.SignBoardDark,
	})

	Props.fluorescent(fixtures, "SecurityLight", 14, -31, { rotY = 90, length = 3.6, mode = "unstable", brightness = 0.85, range = 26, color = C.LightCold })
end

local function buildOffice(ctx, fixtures)
	local office = Theme.folder(ctx.folders.back, "Office")
	local rng = ctx.rng

	-- Manager desk facing the sales floor window.
	Furniture.desk(office, "ManagerDesk", 48, -14.2, FY, 8, 3.2, Color3.fromRGB(82, 64, 46))
	local deskTop = FY + 2.49

	-- Monitor screen faces +Z, so staff on the sales floor can read it through the window.
	local monitor = Theme.part(office, "DeskMonitor", Vector3.new(2.8, 1.8, 0.14), CFrame.new(48, deskTop + 1.05, -14.6), C.PlasticDark, M.Plastic, { collide = true, shadow = false })
	Theme.textOn(monitor, Enum.NormalId.Back, "INCIDENT LOG\nNIGHT 14\n03:12 AISLE 4\n03:14 CAM 05 LOST\n03:16 REAR DOOR", {
		textColor = C.ScreenText,
		backColor = C.Screen,
		textSize = 15,
		font = Enum.Font.Code,
		pixelsPerStud = 64,
		pad = 5,
	})
	Theme.decor(office, "MonitorStand", Vector3.new(0.5, 0.4, 0.35), CFrame.new(48, deskTop + 0.2, -14.55), C.PlasticDark, M.Plastic)
	Theme.decor(office, "Keyboard", Vector3.new(1.8, 0.06, 0.55), CFrame.new(48, deskTop + 0.03, -15.2), C.PlasticDark, M.Plastic)
	Theme.decor(office, "PaperStack", Vector3.new(1.1, 0.1, 1.4), CFrame.new(45.4, deskTop + 0.05, -14.3), C.Paper, M.Plastic)
	Theme.decor(office, "Phone", Vector3.new(0.75, 0.25, 0.5), CFrame.new(50.6, deskTop + 0.12, -14.6), C.PlasticDark, M.Plastic)

	-- Desk lamp with a warm bulb and a small pool of light on the desk.
	Theme.decor(office, "LampBase", Vector3.new(0.5, 0.08, 0.5), CFrame.new(51.3, deskTop + 0.04, -13.4), C.MetalDark, M.Metal)
	Theme.decor(office, "LampPole", Vector3.new(0.08, 1.1, 0.08), CFrame.new(51.3, deskTop + 0.6, -13.4), C.MetalDark, M.Metal)
	local lampShade = Theme.decor(office, "LampShade", Vector3.new(0.65, 0.3, 0.65), CFrame.new(51.3, deskTop + 1.25, -13.4), Color3.fromRGB(160, 146, 104), M.Neon)
	Props.attachLight(lampShade, { class = "PointLight", color = Color3.fromRGB(240, 208, 150), brightness = 0.85, range = 12, mode = "steady" })

	-- Wall clock on the west wall.
	Props.wallClock(office, "OfficeClock", 33.16, 8.4, -36, Enum.NormalId.Right, "02:47")

	Furniture.chair(office, "ManagerChair", 48, -17.2, FY, 180)

	-- Filing cabinet, bookshelf, dead plant.
	Furniture.filingCabinet(office, "FilingCabinet", 34.0, -37.5, FY)
	Furniture.bookshelf(office, "Bookshelf", 41, -40.2, FY, 6, rng)
	Theme.decor(office, "PlantPot", Vector3.new(0.95, 0.95, 0.95), CFrame.new(57.5, FY + 0.47, -12.3), Color3.fromRGB(96, 74, 58), M.Plastic, { shape = Enum.PartType.Cylinder })
	Theme.decor(office, "DeadStem", Vector3.new(0.1, 1.7, 0.1), CFrame.new(57.5, FY + 1.7, -12.3), Color3.fromRGB(84, 70, 46), M.Plastic)

	-- Staff rota board on the west wall. Environmental storytelling.
	local rota = Theme.solid(office, "StaffRota", Vector3.new(0.12, 3.0, 4.6), CFrame.new(33.07, 5.8, -22), Color3.fromRGB(36, 38, 40), M.Plastic, { shadow = false })
	Theme.textOn(rota, Enum.NormalId.Right,
		"STAFF ROTA - NIGHT SHIFT\n\nMGR:  E. HALEWAY\nFLOOR: J. OKAFOR\nTILLS: M. REYES\nCLEANER: (VACANT)", {
			textColor = C.Paper,
			backColor = Color3.fromRGB(36, 38, 40),
			textSize = 24,
			pixelsPerStud = 80,
			font = Enum.Font.SourceSansBold,
			wrap = true,
			xAlign = Enum.TextXAlignment.Left,
			yAlign = Enum.TextYAlignment.Top,
			pad = 8,
		})

	-- "MANAGER" sign above the door on the corridor V side.
	Props.signBoard(office, "OfficeSign", Vector3.new(0.12, 1.0, 4.4), CFrame.new(30.93, 11.3, -28), Enum.NormalId.Left, nil, "MANAGER", {
		textSize = 32,
		pixelsPerStud = 56,
		color = C.SignBoardDark,
	})

	Props.fluorescent(fixtures, "OfficeLight", 45, -26, { rotY = 90, length = 4.4, mode = "steady", brightness = 0.95, range = 28, color = C.LightWarm })
end

local function buildCorridors(ctx, fixtures)
	local corridors = Theme.folder(ctx.folders.back, "Corridors")
	local corridorH = Theme.folder(corridors, "CorridorH")
	local corridorV = Theme.folder(corridors, "CorridorV")

	-- ===== Corridor H (sales floor to storage) =====
	Props.signBoard(corridors, "EmployeesOnlySign", Vector3.new(5.2, 1.1, 0.14), CFrame.new(2, 11.3, -8.92), Enum.NormalId.Back, nil, "EMPLOYEES ONLY", {
		textSize = 34,
		pixelsPerStud = 56,
		color = Color3.fromRGB(46, 24, 22),
		textColor = Color3.fromRGB(224, 206, 180),
	})

	-- Safety notice on the corridor side of the shop wall.
	local notice = Theme.solid(corridorH, "SafetyNotice", Vector3.new(4.2, 2.2, 0.12), CFrame.new(14, 5.6, -11.07), Color3.fromRGB(44, 40, 34), M.Plastic, { shadow = false })
	Theme.textOn(notice, Enum.NormalId.Front,
		"SAFETY NOTICE\n\nKeep freezer doors closed.\nReport leaks to the manager.", {
			textColor = Color3.fromRGB(222, 210, 178),
			backColor = Color3.fromRGB(44, 40, 34),
			textSize = 22,
			pixelsPerStud = 80,
			font = Enum.Font.SourceSansBold,
			wrap = true,
			xAlign = Enum.TextXAlignment.Left,
			yAlign = Enum.TextYAlignment.Top,
			pad = 8,
		})

	-- Fire extinguisher next to the staff door.
	Theme.decor(corridorH, "Extinguisher", Vector3.new(1.5, 0.44, 0.44), CFrame.new(7.8, 2.6, -11.35), C.Red, M.Metal, { shape = Enum.PartType.Cylinder })
	Theme.decor(corridorH, "ExtinguisherHandle", Vector3.new(0.2, 0.3, 0.3), CFrame.new(7.8, 3.5, -11.35), C.PlasticDark, M.Plastic)

	-- Pipes along the ceiling.
	Theme.decor(corridorH, "PipeA", Vector3.new(50, 0.36, 0.36), CFrame.new(6, 15.3, -16.3), Color3.fromRGB(96, 92, 82), M.Metal)
	Theme.decor(corridorH, "PipeB", Vector3.new(50, 0.24, 0.24), CFrame.new(6, 15.45, -15.8), Color3.fromRGB(74, 74, 70), M.Metal)

	-- ===== Corridor V (office and security doors) =====
	Theme.decor(corridorV, "PipeA", Vector3.new(0.32, 0.32, 24), CFrame.new(25.55, 15.32, -29), Color3.fromRGB(96, 92, 82), M.Metal)
	Theme.decor(corridorV, "PipeB", Vector3.new(0.22, 0.22, 24), CFrame.new(26.0, 15.44, -29), Color3.fromRGB(74, 74, 70), M.Metal)

	-- Electrical panel on the office wall.
	local panel = Theme.solid(corridorV, "ElectricalPanel", Vector3.new(0.45, 2.2, 1.7), CFrame.new(31.2, 5.2, -20.5), Color3.fromRGB(78, 80, 82), M.Metal, { shadow = false })
	Theme.textOn(panel, Enum.NormalId.Left, "ELECTRICAL\nDANGER", {
		textColor = Color3.fromRGB(214, 190, 120),
		backColor = Color3.fromRGB(42, 38, 32),
		textSize = 15,
		pixelsPerStud = 64,
		pad = 4,
	})

	-- Mop bucket left near the corridor wall.
	local mop = Theme.folder(corridorH, "MopBucket")
	Theme.solid(mop, "Bucket", Vector3.new(1.2, 1.2, 1.2), CFrame.new(-14.5, FY + 0.6, -11.9), C.Yellow, M.Plastic, { shape = Enum.PartType.Cylinder, shadow = false })
	Theme.decor(mop, "Wringer", Vector3.new(0.5, 0.7, 0.8), CFrame.new(-14.5, FY + 1.45, -11.9), C.ShelfDark, M.Plastic)
	Theme.decor(mop, "Handle", Vector3.new(0.1, 2.6, 0.1), CFrame.new(-14.2, FY + 2.3, -11.75), C.Wood, M.Wood)

	-- Lights: one dying in H, two steady fill lights, one unstable in V.
	Props.fluorescent(fixtures, "CorridorH_LightA", -8, -14, { rotY = 90, length = 3.2, mode = "dying", brightness = 0.85, range = 24, color = C.LightCold })
	Props.fluorescent(fixtures, "CorridorH_LightB", 16, -14, { rotY = 90, length = 3.2, mode = "steady", brightness = 0.7, range = 24, color = C.LightCold })
	Props.fluorescent(fixtures, "CorridorH_LightC", -15.5, -14, { rotY = 90, length = 2.4, mode = "steady", brightness = 0.65, range = 18, color = C.LightCold })
	Props.fluorescent(fixtures, "CorridorV_Light", 28, -31, { length = 3.6, mode = "unstable", brightness = 0.8, range = 26, color = C.LightCold })
end

function BackRooms.build(ctx)
	local fixtures = Theme.folder(ctx.folders.lighting, "Fixtures")
	buildStorage(ctx, fixtures)
	buildBreakRoom(ctx, fixtures)
	buildSecurity(ctx, fixtures)
	buildOffice(ctx, fixtures)
	buildCorridors(ctx, fixtures)
end

return BackRooms
