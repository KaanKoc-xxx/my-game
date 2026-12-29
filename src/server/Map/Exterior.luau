--[[
	Exterior
	Outside of the supermarket: front sign and automatic sliding doors, parking
	lot, lamp posts, parked cars, the loading area with the box truck, and the
	boundary walls that keep players inside the map.

	The server controls the sliding doors. They open when a player is close
	and close again when everyone moves away.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Props = require(script.Parent.Props)
local Furniture = require(script.Parent.Furniture)

local C = Theme.Colors
local M = Theme.Materials
local GY = Theme.GROUND_Y

local Exterior = {}

local DOOR_FRONT_Z = 40
local DOOR_OPEN_DISTANCE = 9.5
local DOOR_CLOSE_DISTANCE = 12.5

local function buildGround(exterior)
	local ground = Theme.folder(exterior, "Ground")

	-- Dark grass base under everything.
	Theme.solid(ground, "GrassBase", Vector3.new(300, 2, 300), CFrame.new(0, -1.1, 18), C.Grass, M.Grass)

	-- Parking lot asphalt.
	Theme.solid(ground, "ParkingAsphalt", Vector3.new(144, 0.6, 77), CFrame.new(0, GY - 0.3, 79.5), C.Road, M.Asphalt)

	-- Sidewalk in front of the building.
	Theme.solid(ground, "Sidewalk", Vector3.new(144, 0.62, 8), CFrame.new(0, GY - 0.26, 45), C.Sidewalk, M.Concrete)

	-- Loading area pad behind the storage room.
	Theme.solid(ground, "LoadingPad", Vector3.new(44, 0.6, 39), CFrame.new(-38, GY - 0.3, -62.5), C.ConcreteDark, M.Concrete)

	-- Service apron behind the office and security rooms (dumpster area).
	Theme.solid(ground, "ServiceApron", Vector3.new(26, 0.6, 9), CFrame.new(20, GY - 0.3, -47.5), C.ConcreteDark, M.Concrete)
end

local function buildBoundaries(exterior)
	local boundary = Theme.folder(exterior, "Boundaries")
	local h = 10
	local cy = 0.1 + h / 2

	-- Playable area is X -72..72, Z -82..118. Walls sit just outside those lines.
	Theme.solid(boundary, "WallWest", Vector3.new(1.5, h, 204), CFrame.new(-72.75, cy, 18), C.Boundary, M.Concrete)
	Theme.solid(boundary, "WallEast", Vector3.new(1.5, h, 204), CFrame.new(72.75, cy, 18), C.Boundary, M.Concrete)
	Theme.solid(boundary, "WallNorth", Vector3.new(147, h, 1.5), CFrame.new(0, cy, -82.75), C.Boundary, M.Concrete)
	Theme.solid(boundary, "WallSouth", Vector3.new(147, h, 1.5), CFrame.new(0, cy, 118.75), C.Boundary, M.Concrete)
end

local function buildEntrance(ctx, exterior, doorsFolder)
	local entrance = Theme.folder(exterior, "Entrance")

	-- Metal frame around the entrance opening (opening is X -8..8, up to Y 12).
	-- The posts and the lintel meet edge to edge and sit 0.1 proud of the wall,
	-- so no faces lie on the same plane as the wall (no z-fighting flicker).
	Theme.solid(entrance, "FrameLeft", Vector3.new(0.6, 11.8, 2.2), CFrame.new(-8.3, 5.9, 40), C.Trim, M.Metal)
	Theme.solid(entrance, "FrameRight", Vector3.new(0.6, 11.8, 2.2), CFrame.new(8.3, 5.9, 40), C.Trim, M.Metal)
	Theme.solid(entrance, "FrameLintel", Vector3.new(17.2, 0.4, 2.2), CFrame.new(0, 12.0, 40), C.Trim, M.Metal)

	-- Automatic door sensor above the entrance, outside.
	Theme.decor(entrance, "DoorSensor", Vector3.new(2.4, 0.4, 0.6), CFrame.new(0, 12.5, 41.25), C.PlasticDark, M.Plastic)
	Theme.decor(entrance, "DoorSensorLamp", Vector3.new(0.3, 0.14, 0.12), CFrame.new(0, 12.5, 41.58), C.Red, M.Neon)
	Theme.textOn(Theme.part(entrance, "DoorSensorPlate", Vector3.new(2.2, 0.16, 0.05), CFrame.new(0, 12.2, 41.3), C.PlasticDark, M.Plastic, { decor = true }),
		Enum.NormalId.Back, "AUTOMATIC DOOR", { textColor = Color3.fromRGB(170, 170, 160), backColor = C.PlasticDark, textSize = 14, pixelsPerStud = 100, pad = 0 })

	-- Big store sign on the front wall, facing the parking lot (+Z).
	Props.signBoard(entrance, "StoreSignMain", Vector3.new(26, 3.0, 0.35), CFrame.new(0, 14.55, 41.3), Enum.NormalId.Back, nil, "NIGHT SHIFT", {
		textSize = 104,
		pixelsPerStud = 46,
		color = C.SignBoard,
		textColor = Color3.fromRGB(232, 226, 200),
		pad = 2,
	})
	Props.signBoard(entrance, "StoreSignSub", Vector3.new(20, 1.1, 0.35), CFrame.new(0, 12.95, 41.3), Enum.NormalId.Back, nil, "SUPERMARKET  ·  OPEN 24 HOURS", {
		textSize = 38,
		pixelsPerStud = 46,
		color = C.SignBoardDark,
		textColor = Color3.fromRGB(214, 206, 178),
		pad = 2,
	})

	-- Two warm wall lights beside the store sign and a cold canopy strip over the doors.
	for _, sx in ipairs({ -14.5, 14.5 }) do
		local lens = Theme.decor(entrance, "FacadeLight", Vector3.new(0.9, 0.22, 0.3), CFrame.new(sx, 12.6, 41.06), C.LightWarm, M.Neon)
		Props.attachLight(lens, { class = "PointLight", color = C.LightWarm, brightness = 0.85, range = 22, mode = "steady" })
	end
	local canopy = Theme.decor(entrance, "DoorCanopyLight", Vector3.new(15.5, 0.14, 0.4), CFrame.new(0, 11.72, 41.0), C.LightCold, M.Neon)
	Props.attachLight(canopy, { class = "PointLight", color = C.LightCold, brightness = 1.0, range = 26, mode = "steady" })

	-- Vertical pilasters along the front wall for depth.
	for _, px in ipairs({ -52, -42, -32, -22, 22, 32, 42, 52 }) do
		Theme.decor(entrance, "Pilaster", Vector3.new(1.8, 16, 0.3), CFrame.new(px, 8, 41.06), Color3.fromRGB(74, 76, 80), M.Concrete)
	end

	-- Rooftop AC units on the roof slab.
	local roofKit = Theme.folder(exterior, "RoofUnits")
	for _, pos in ipairs({ { -28, 18 }, { 28, 18 }, { 0, -26 } }) do
		local rx, rz = pos[1], pos[2]
		Theme.decor(roofKit, "ACBody", Vector3.new(4.2, 1.7, 3.0), CFrame.new(rx, 17.65, rz), C.Metal, M.Metal)
		Theme.decor(roofKit, "ACFan", Vector3.new(1.5, 2.1, 1.5), CFrame.new(rx, 17.7, rz), C.MetalDark, M.Metal, { shape = Enum.PartType.Cylinder })
		Theme.decor(roofKit, "ACVent", Vector3.new(2.2, 0.4, 0.2), CFrame.new(rx, 17.2, rz + 1.55), C.PlasticDark, M.Plastic)
	end

	-- Outside door mat and bollards on the sidewalk.
	Theme.decor(entrance, "OuterMat", Vector3.new(13, 0.05, 4.5), CFrame.new(0, GY + 0.065, 44.2), Color3.fromRGB(52, 36, 34), M.Fabric)
	for _, bx in ipairs({ -9.6, -5.4, 5.4, 9.6 }) do
		Theme.solid(entrance, "Bollard", Vector3.new(1.0, 0.5, 0.5), CFrame.new(bx, GY + 0.45, 43.3), Color3.fromRGB(168, 146, 52), M.Metal, { shape = Enum.PartType.Cylinder })
	end

	-- Cart corral on the left side of the walkway, with one cart inside.
	local corral = Theme.folder(entrance, "CartCorral")
	for _, cx in ipairs({ -17.5, -11.5 }) do
		for _, cz in ipairs({ 50.5, 55.5 }) do
			Theme.solid(corral, "Post", Vector3.new(0.18, 2.2, 0.18), CFrame.new(cx, GY + 1.1, cz), C.Metal, M.Metal)
		end
	end
	Theme.decor(corral, "RailA", Vector3.new(6.2, 0.12, 0.12), CFrame.new(-14.5, GY + 2.05, 50.5), C.Metal, M.Metal)
	Theme.decor(corral, "RailB", Vector3.new(6.2, 0.12, 0.12), CFrame.new(-14.5, GY + 2.05, 55.5), C.Metal, M.Metal)
	Theme.decor(corral, "RailBack", Vector3.new(0.12, 0.12, 5.0), CFrame.new(-17.5, GY + 2.05, 53), C.Metal, M.Metal)
	Props.signBoard(corral, "CorralSign", Vector3.new(4.6, 0.9, 0.14), CFrame.new(-14.5, GY + 2.5, 50.5), Enum.NormalId.Back, Enum.NormalId.Front, "RETURN CARTS", {
		textSize = 26,
		pixelsPerStud = 50,
		color = C.SignBoardDark,
	})
	Props.shoppingCart(corral, "CorralCart", -14.2, 53, GY, 14)

	-- ===== Automatic sliding doors (the server moves these) =====
	local doorHeight = 11.45
	local doorY = 0.35 + doorHeight / 2
	local leftClosed = CFrame.new(-4, doorY, DOOR_FRONT_Z)
	local rightClosed = CFrame.new(4, doorY, DOOR_FRONT_Z)
	local slide = 8.05

	-- Clear plastic, not Glass material: Glass smears the screen when the camera is near it.
	local leftPanel = Theme.part(doorsFolder, "SlidingDoorLeft", Vector3.new(8.0, doorHeight, 0.22), leftClosed, C.DoorGlass, M.Plastic, {
		transparency = 0.55,
		reflectance = 0.08,
		collide = true,
		shadow = false,
	})
	local rightPanel = Theme.part(doorsFolder, "SlidingDoorRight", Vector3.new(8.0, doorHeight, 0.22), rightClosed, C.DoorGlass, M.Plastic, {
		transparency = 0.55,
		reflectance = 0.08,
		collide = true,
		shadow = false,
	})
	leftPanel:SetAttribute("SlidingDoor", true)
	rightPanel:SetAttribute("SlidingDoor", true)

	return {
		panels = { leftPanel, rightPanel },
		closed = { leftClosed, rightClosed },
		open = { leftClosed + Vector3.new(-slide, 0, 0), rightClosed + Vector3.new(slide, 0, 0) },
	}
end

local function buildParkingLot(exterior)
	local lot = Theme.folder(exterior, "ParkingLot")

	-- White stall lines for two parking rows (Row A near the store, Row B in front).
	local lineX = { -60, -52, -44, -36, -28, -20, -12, -4, 4, 12, 20, 28, 36, 44, 52, 60 }
	for _, rowZ in ipairs({ 56, 82 }) do
		for _, x in ipairs(lineX) do
			Theme.decor(lot, "StallLine", Vector3.new(0.28, 0.04, 12), CFrame.new(x, GY + 0.02, rowZ), C.LineWhite, M.Plastic)
		end
	end

	-- Two parked cars. The blue-gray one is parked at a strange angle.
	Furniture.car(lot, "CarBlueGray", -28, 56, GY, Color3.fromRGB(46, 56, 72), 7)
	Furniture.car(lot, "CarMaroon", 36, 82, GY, Color3.fromRGB(76, 40, 40), 180)
	Furniture.car(lot, "CarForest", 56, 82, GY, Color3.fromRGB(40, 60, 50), 180)

	-- Crosswalk from the parking row to the sidewalk.
	for i = 0, 4 do
		Theme.decor(lot, "CrosswalkStripe", Vector3.new(7, 0.04, 1.1), CFrame.new(0, GY + 0.02, 50 + i * 2.2), C.LineWhite, M.Plastic)
	end

	-- Lamp posts: two along the drive lane, one near the front boundary.
	local lamps = {
		{ x = -56, z = 69, mode = "steady", brightness = 1.5 },
		{ x = 56, z = 69, mode = "steady", brightness = 1.5 },
		{ x = 0, z = 111, mode = "steady", brightness = 1.4 },
	}
	for i, lamp in ipairs(lamps) do
		local folder = Theme.folder(lot, "LampPost" .. i)
		Theme.solid(folder, "Base", Vector3.new(1.2, 1.1, 1.1), CFrame.new(lamp.x, GY + 0.55, lamp.z), C.MetalDark, M.Metal, { shape = Enum.PartType.Cylinder })
		Theme.solid(folder, "Pole", Vector3.new(12, 0.5, 0.5), CFrame.new(lamp.x, GY + 6, lamp.z), C.MetalDark, M.Metal, { shape = Enum.PartType.Cylinder })
		Theme.decor(folder, "Arm", Vector3.new(2.8, 0.2, 0.3), CFrame.new(lamp.x + 1.3, GY + 11.9, lamp.z), C.MetalDark, M.Metal)
		Theme.decor(folder, "Head", Vector3.new(2.0, 0.3, 0.85), CFrame.new(lamp.x + 2.4, GY + 11.7, lamp.z), C.MetalDark, M.Metal)
		local lens = Theme.decor(folder, "Lens", Vector3.new(1.5, 0.12, 0.6), CFrame.new(lamp.x + 2.4, GY + 11.52, lamp.z), Color3.fromRGB(236, 218, 176), M.Neon)
		Props.attachLight(lens, {
			class = "PointLight",
			color = Color3.fromRGB(236, 214, 168),
			brightness = lamp.brightness,
			range = 46,
			mode = lamp.mode,
		})
	end
end

local function buildLoadingArea(ctx, exterior)
	local loading = Theme.folder(exterior, "LoadingArea")
	local rng = ctx.rng

	-- Box truck parked at the dock.
	Furniture.truck(loading, "BoxTruck", -36, -64, GY)

	-- Pallets, cones and loose stock.
	Furniture.pallet(loading, "DockPalletA", -51, -50, GY, rng, 3)
	Furniture.pallet(loading, "DockPalletB", -21, -62, GY, rng, 2)
	Furniture.cone(loading, "ConeA", -50.5, -45.5, GY)
	Furniture.cone(loading, "ConeB", -47.5, -56.5, GY)
	Furniture.cone(loading, "ConeC", -25.5, -49.5, GY)

	-- Outside sign above the bay door, facing -Z.
	Props.signBoard(loading, "BaySignOutside", Vector3.new(9, 1.4, 0.14), CFrame.new(-46, 13.6, -43.12), Enum.NormalId.Front, nil, "LOADING BAY 1  ·  KEEP CLEAR", {
		textSize = 28,
		pixelsPerStud = 50,
		color = C.SignBoardDark,
	})

	-- Wall-pack light above the bay door.
	Theme.decor(loading, "DockLightHousing", Vector3.new(1.5, 0.35, 0.7), CFrame.new(-46, 12.55, -43.35), C.PlasticDark, M.Plastic)
	local lens = Theme.decor(loading, "DockLightLens", Vector3.new(1.15, 0.14, 0.5), CFrame.new(-46, 12.32, -43.35), C.LightCold, M.Neon)
	Props.attachLight(lens, {
		class = "PointLight",
		color = C.LightCold,
		brightness = 1.1,
		range = 32,
		mode = "steady",
	})

	-- Dumpster on the service apron behind the office.
	local service = Theme.folder(exterior, "ServiceArea")
	Furniture.dumpster(service, "Dumpster", 20, -48, GY)
end

-- Starts the sliding door loop. Call once after the map is in Workspace.
function Exterior.startDoors(handles)
	if not handles then
		return
	end
	local tweenInfo = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local isOpen = false

	local function apply(open: boolean)
		isOpen = open
		local targets = open and handles.open or handles.closed
		for i, panel in ipairs(handles.panels) do
			local tween = TweenService:Create(panel, tweenInfo, { CFrame = targets[i] })
			tween:Play()
		end
	end

	local function closestPlayerDistance(): number
		local best = math.huge
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local dx = root.Position.X
				local dz = root.Position.Z - DOOR_FRONT_Z
				local dist = math.sqrt(dx * dx + dz * dz)
				if dist < best then
					best = dist
				end
			end
		end
		return best
	end

	task.spawn(function()
		while true do
			task.wait(0.15)
			local dist = closestPlayerDistance()
			if not isOpen and dist < DOOR_OPEN_DISTANCE then
				apply(true)
			elseif isOpen and dist > DOOR_CLOSE_DISTANCE then
				apply(false)
			end
		end
	end)
end

function Exterior.build(ctx)
	local exterior = ctx.folders.exterior
	buildGround(exterior)
	buildBoundaries(exterior)
	local handles = buildEntrance(ctx, exterior, ctx.folders.doors)
	buildParkingLot(exterior)
	buildLoadingArea(ctx, exterior)
	return handles
end

return Exterior
