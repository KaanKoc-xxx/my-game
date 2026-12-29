--[[
	SalesFloor
	Everything inside the shop floor: checkout lanes, aisle shelves with
	products, the refrigerator run on the west wall, small entrance details
	and the ceiling lights.

	Layout reminder: sales floor is X -59..59, Z -9..39. Entrance is at Z = 39.
]]

local Theme = require(script.Parent.Theme)
local Props = require(script.Parent.Props)
local Furniture = require(script.Parent.Furniture)

local C = Theme.Colors
local M = Theme.Materials
local FY = Theme.FLOOR_Y

local SalesFloor = {}

-- Product color sets by aisle type. rng picks a color and a kind from each set.
local PALETTES = {
	canned = {
		colors = { Color3.fromRGB(158, 46, 38), Color3.fromRGB(62, 104, 58), Color3.fromRGB(184, 146, 52), Color3.fromRGB(48, 82, 128), Color3.fromRGB(120, 96, 64) },
		kinds = { "can", "can", "can", "box" },
	},
	cereal = {
		colors = { Color3.fromRGB(190, 132, 48), Color3.fromRGB(168, 58, 44), Color3.fromRGB(56, 112, 138), Color3.fromRGB(196, 172, 88), Color3.fromRGB(92, 126, 68) },
		kinds = { "box", "box", "box" },
	},
	pasta = {
		colors = { Color3.fromRGB(196, 168, 86), Color3.fromRGB(156, 56, 44), Color3.fromRGB(70, 110, 62), Color3.fromRGB(214, 198, 150) },
		kinds = { "box", "box", "can" },
	},
	snacks = {
		colors = { Color3.fromRGB(188, 64, 48), Color3.fromRGB(206, 158, 42), Color3.fromRGB(58, 118, 164), Color3.fromRGB(122, 72, 148), Color3.fromRGB(64, 140, 88) },
		kinds = { "box", "box", "can" },
	},
	bakery = {
		colors = { Color3.fromRGB(166, 122, 74), Color3.fromRGB(196, 176, 132), Color3.fromRGB(142, 92, 62), Color3.fromRGB(214, 200, 166) },
		kinds = { "box", "box" },
	},
	drinks = {
		colors = { Color3.fromRGB(52, 108, 168), Color3.fromRGB(62, 142, 84), Color3.fromRGB(172, 60, 52), Color3.fromRGB(204, 142, 42), Color3.fromRGB(96, 158, 176) },
		kinds = { "bottle", "bottle", "box" },
	},
	household = {
		colors = { Color3.fromRGB(172, 178, 184), Color3.fromRGB(54, 96, 138), Color3.fromRGB(70, 128, 118), Color3.fromRGB(112, 86, 146), Color3.fromRGB(190, 190, 176) },
		kinds = { "box", "bottle", "box" },
	},
	pet = {
		colors = { Color3.fromRGB(154, 104, 58), Color3.fromRGB(70, 112, 82), Color3.fromRGB(174, 142, 64), Color3.fromRGB(120, 66, 54) },
		kinds = { "box", "can" },
	},
	dairy = {
		colors = { Color3.fromRGB(224, 224, 214), Color3.fromRGB(118, 156, 186), Color3.fromRGB(196, 178, 128), Color3.fromRGB(214, 206, 190), Color3.fromRGB(166, 74, 62) },
		kinds = { "box", "bottle", "box" },
	},
}

-- Aisle runs: X position, palette key, sign text.
local AISLES = {
	{ x = -48, key = "canned", title = "CANNED GOODS" },
	{ x = -38, key = "cereal", title = "CEREAL & BREAKFAST" },
	{ x = -28, key = "pasta", title = "PASTA & SAUCES" },
	{ x = -18, key = "snacks", title = "SNACKS & CANDY" },
	{ x = 18, key = "bakery", title = "BAKERY" },
	{ x = 28, key = "drinks", title = "DRINKS & JUICE" },
	{ x = 38, key = "household", title = "HOUSEHOLD" },
	{ x = 48, key = "pet", title = "PET FOOD" },
}

-- Ceiling lights. mode: "steady" | "unstable" | "dying" | "dead".
-- Columns at X = -42, -21, 0, 21, 42. Rows at Z = 2, 12, 22, 32.
local SALES_LIGHTS = {
	-- Front row (near entrance and checkout)
	{ x = -42, z = 32, mode = "steady", brightness = 1.05 },
	{ x = -21, z = 32, mode = "steady", brightness = 1.05 },
	{ x = 0, z = 32, mode = "unstable", brightness = 1.0 },
	{ x = 21, z = 32, mode = "steady", brightness = 1.05 },
	{ x = 42, z = 32, mode = "steady", brightness = 1.05 },
	-- Second row
	{ x = -42, z = 22, mode = "steady", brightness = 0.95 },
	{ x = -21, z = 22, mode = "steady", brightness = 0.95 },
	{ x = 0, z = 22, mode = "steady", brightness = 0.95 },
	{ x = 21, z = 22, mode = "steady", brightness = 0.95 },
	{ x = 42, z = 22, mode = "dying", brightness = 0.85 },
	-- Third row
	{ x = -42, z = 12, mode = "dying", brightness = 0.85 },
	{ x = -21, z = 12, mode = "steady", brightness = 0.95 },
	{ x = 0, z = 12, mode = "steady", brightness = 0.95 },
	{ x = 21, z = 12, mode = "unstable", brightness = 0.95 },
	{ x = 42, z = 12, mode = "dead" },
	-- Back row (near refrigerators)
	{ x = -42, z = 2, mode = "steady", brightness = 0.9 },
	{ x = -21, z = 2, mode = "dead" },
	{ x = 0, z = 2, mode = "steady", brightness = 0.9 },
	{ x = 21, z = 2, mode = "steady", brightness = 0.9 },
	{ x = 42, z = 2, mode = "dying", brightness = 0.85 },
}

local function buildCheckout(ctx)
	local checkout = Theme.folder(ctx.folders.sales, "Checkout")
	local lanes = { -42, -30, -18, 18, 30, 42 }
	for i, x in ipairs(lanes) do
		Props.register(checkout, "Register" .. i, x, 30, i, FY)
	end

	-- Small impulse snack racks at the customer side of every lane.
	for i, x in ipairs(lanes) do
		local rack = Theme.folder(checkout, "ImpulseRack" .. i)
		Theme.solid(rack, "Stand", Vector3.new(1.0, 2.2, 0.6), CFrame.new(x - 1.9, FY + 1.1, 33.1), C.ShelfDark, M.Metal, { shadow = false })
		Theme.decor(rack, "Goods", Vector3.new(0.8, 0.85, 0.45), CFrame.new(x - 1.9, FY + 1.95, 33.1), i % 2 == 1 and C.Red or C.Yellow, M.Plastic)
	end

	-- Stack of shopping baskets next to the lane 5 gap.
	for i = 0, 2 do
		Theme.decor(checkout, "BasketStack", Vector3.new(1.8, 0.4, 2.4), CFrame.new(16.2, FY + 0.22 + i * 0.3, 36.2), Color3.fromRGB(146, 44, 40), M.Plastic)
	end

	Props.hangingSign(checkout, "CheckoutSign", 0, 28, 12, "CHECKOUT", {
		textSize = 44,
		pixelsPerStud = 58,
		y = 12.8,
		height = 1.8,
	})
end

local function buildAisles(ctx)
	local aisles = Theme.folder(ctx.folders.sales, "Aisles")
	for i, aisle in ipairs(AISLES) do
		local run = Theme.folder(aisles, string.format("Aisle%d", i))
		local palette = PALETTES[aisle.key]

		-- Two 12 stud units form one 24 stud run from Z = -5 to Z = 19.
		Props.shelfUnit(run, "ShelfUnitA", aisle.x, 1, 12, FY, palette, ctx.rng, { fill = 0.84, overstock = (i % 2 == 1) })
		Props.shelfUnit(run, "ShelfUnitB", aisle.x, 13, 12, FY, palette, ctx.rng, { fill = 0.8 })

		Props.hangingSign(run, "AisleSign", aisle.x, 7, 5.6, string.format("AISLE %d\n%s", i, aisle.title), {
			textSize = 30,
			pixelsPerStud = 56,
			y = 12.6,
			height = 1.6,
		})

		-- Loose promo stock at both ends of the run.
		for _, endZ in ipairs({ -6.4, 20.6 }) do
			for k = 1, 3 do
				Props.box(run, aisle.x + ctx.rng:NextNumber(-0.7, 0.7), FY + (k - 1) * 1.15, endZ + ctx.rng:NextNumber(-0.4, 0.4), 1.5, ctx.rng)
			end
		end
	end
end

local function buildRefrigeration(ctx)
	local fridges = Theme.folder(ctx.folders.sales, "Refrigeration")
	local xBack = -58.9
	local zCenters = { -3.3, 2.3, 7.9, 13.5, 19.1 }

	for i, z in ipairs(zCenters) do
		local broken = (i == 5)
		Props.fridgeUnit(fridges, "Fridge" .. i, xBack, z, 5.4, FY, PALETTES.dairy, ctx.rng, {
			broken = broken,
			fill = broken and 0.15 or 0.74,
		})
	end

	-- Long cold aisle mat in front of the fridges.
	Theme.decor(fridges, "ColdAisleMat", Vector3.new(1.1, 0.04, 29), CFrame.new(-55.4, FY + 0.02, 8), Color3.fromRGB(48, 58, 64), M.Fabric)

	-- Big section sign on the wall above the fridges.
	Props.signBoard(fridges, "DairySectionSign", Vector3.new(0.25, 2.0, 24), CFrame.new(-58.85, 11.0, 8), Enum.NormalId.Right, nil, "DAIRY  ·  CHILLED", {
		textSize = 46,
		pixelsPerStud = 50,
		color = C.SignBoard,
	})
end

local function buildEntranceDetails(ctx)
	local entrance = Theme.folder(ctx.folders.sales, "EntranceDetails")

	-- Inside door mat.
	Theme.decor(entrance, "InnerMat", Vector3.new(13, 0.05, 4.5), CFrame.new(0, FY + 0.025, 36.6), Color3.fromRGB(44, 44, 48), M.Fabric)

	-- Checker tile row across the entrance threshold.
	for i = 0, 5 do
		Theme.decor(entrance, "ThresholdTile", Vector3.new(2.8, 0.03, 2.4), CFrame.new(-7.0 + i * 2.8, FY + 0.014, 32.8), i % 2 == 0 and C.FloorTileDark or C.Paper, M.Plastic)
	end

	-- Two shopping carts parked near the entrance.
	Props.shoppingCart(entrance, "Cart1", 10.4, 35.0, FY, 6)
	Props.shoppingCart(entrance, "Cart2", 13.1, 35.2, FY, 3)

	-- Promo pallet left of the doors.
	Furniture.pallet(entrance, "PromoPallet", -12.6, 35.2, FY, ctx.rng, 4)

	-- Spill in the aisle between snacks and pasta, plus a wet floor sign and fallen cans.
	local spill = Theme.folder(entrance, "Spill")
	Theme.decor(spill, "Puddle", Vector3.new(3.4, 0.03, 2.6), CFrame.new(-23.2, FY + 0.015, 15.2), Color3.fromRGB(58, 72, 82), M.Plastic, { transparency = 0.35 })
	Props.wetFloorSign(spill, "WetFloorSign", -21.2, 14.4, FY, -25)
	Theme.decor(spill, "FallenCanA", Vector3.new(1.1, 0.72, 0.72), CFrame.new(-24.4, FY + 0.36, 13.6), Color3.fromRGB(158, 46, 38), M.Metal, { shape = Enum.PartType.Cylinder })
	Theme.decor(spill, "FallenCanB", Vector3.new(0.65, 0.68, 0.68), CFrame.new(-24.9, FY + 0.34, 15.0), Color3.fromRGB(62, 104, 58), M.Metal, { shape = Enum.PartType.Cylinder })

	-- A lost basket near checkout lane 1.
	Theme.decor(entrance, "Basket", Vector3.new(1.8, 1.0, 2.6), CFrame.new(-45.2, FY + 0.5, 33.6), Color3.fromRGB(146, 44, 40), M.Plastic)

	-- Green EXIT sign above the doors, on the inside.
	Props.signBoard(entrance, "ExitSign", Vector3.new(4.2, 1.1, 0.14), CFrame.new(0, 11.0, 38.85), Enum.NormalId.Front, nil, "EXIT", {
		color = Color3.fromRGB(18, 46, 30),
		textColor = Color3.fromRGB(120, 240, 150),
		textSize = 44,
		pixelsPerStud = 70,
		pad = 1,
	})

	-- Promo posters on the inside of the front wall and the east wall.
	Props.signBoard(entrance, "PosterSale", Vector3.new(5.2, 3.4, 0.16), CFrame.new(-28, 6.2, 38.85), Enum.NormalId.Front, nil, "MEGA SALE\n50% OFF\nSELECTED AISLES", {
		color = Color3.fromRGB(128, 34, 30),
		textColor = Color3.fromRGB(240, 228, 204),
		textSize = 30,
		pixelsPerStud = 56,
		pad = 6,
	})
	Props.signBoard(entrance, "PosterCrew", Vector3.new(5.2, 3.4, 0.16), CFrame.new(28, 6.2, 38.85), Enum.NormalId.Front, nil, "NIGHT CREW\nSTAY SAFE\nLOCK UP AFTER 03:00", {
		color = C.SignBoardDark,
		textColor = Color3.fromRGB(214, 206, 180),
		textSize = 26,
		pixelsPerStud = 56,
		pad = 6,
	})
	Props.signBoard(entrance, "PosterFresh", Vector3.new(0.16, 3.6, 5.6), CFrame.new(58.85, 7.4, 16), Enum.NormalId.Left, nil, "FRESH DAILY\nBAKERY  ·  DAIRY", {
		color = Color3.fromRGB(28, 62, 52),
		textColor = Color3.fromRGB(230, 222, 198),
		textSize = 28,
		pixelsPerStud = 56,
		pad = 6,
	})
end

local function buildStructure(ctx)
	local structure = Theme.folder(ctx.folders.sales, "StructureDetails")

	-- Roof beams on a grid between the light rows.
	for _, z in ipairs({ 7, 17, 27, 37 }) do
		Theme.decor(structure, "BeamX", Vector3.new(118, 0.5, 0.4), CFrame.new(0, 15.55, z), C.Trim, M.Metal)
	end
	for _, x in ipairs({ -52, -31.5, -10.5, 10.5, 31.5, 52 }) do
		Theme.decor(structure, "BeamZ", Vector3.new(0.4, 0.5, 47), CFrame.new(x, 15.55, 15), C.Trim, M.Metal)
	end

	-- Red sprinkler pipes under the ceiling.
	Theme.decor(structure, "SprinklerPipeA", Vector3.new(114, 0.18, 0.18), CFrame.new(0, 14.9, 26), Color3.fromRGB(120, 46, 40), M.Metal)
	Theme.decor(structure, "SprinklerPipeB", Vector3.new(114, 0.14, 0.14), CFrame.new(0, 15.05, 4), Color3.fromRGB(120, 46, 40), M.Metal)

	-- Structural columns from floor to beams, with a base and a hazard stripe.
	local columns = { { -52, 7 }, { 52, 7 }, { -52, 27 }, { 52, 27 }, { -10.5, 27 }, { 10.5, 27 }, { -31.5, 7 }, { 31.5, 7 } }
	for _, pos in ipairs(columns) do
		local cx, cz = pos[1], pos[2]
		Theme.solid(structure, "Column", Vector3.new(1.3, 15.65, 1.3), CFrame.new(cx, FY + 15.65 / 2, cz), C.InnerWall, M.Concrete)
		Theme.solid(structure, "ColumnBase", Vector3.new(1.7, 0.5, 1.7), CFrame.new(cx, FY + 0.25, cz), C.Trim, M.Metal, { shadow = false })
		Theme.decor(structure, "ColumnStripe", Vector3.new(1.34, 1.1, 1.34), CFrame.new(cx, FY + 1.05, cz), C.HazardYellow, M.Plastic)
	end

	-- Baseboards along the walls of the sales floor.
	local baseH, baseT = 0.5, 0.28
	local by = FY + baseH / 2
	Theme.decor(structure, "BaseWest", Vector3.new(baseT, baseH, 47), CFrame.new(-58.86, by, 15.5), C.Trim, M.Plastic)
	Theme.decor(structure, "BaseEast", Vector3.new(baseT, baseH, 47), CFrame.new(58.86, by, 15.5), C.Trim, M.Plastic)
	Theme.decor(structure, "BaseFrontL", Vector3.new(51, baseH, baseT), CFrame.new(-33.5, by, 38.86), C.Trim, M.Plastic)
	Theme.decor(structure, "BaseFrontR", Vector3.new(51, baseH, baseT), CFrame.new(33.5, by, 38.86), C.Trim, M.Plastic)
	Theme.decor(structure, "BaseDividerA", Vector3.new(16, baseH, baseT), CFrame.new(-51, by, -8.86), C.Trim, M.Plastic)
	Theme.decor(structure, "BaseDividerB", Vector3.new(36, baseH, baseT), CFrame.new(-19, by, -8.86), C.Trim, M.Plastic)
	Theme.decor(structure, "BaseDividerC", Vector3.new(37, baseH, baseT), CFrame.new(23.5, by, -8.86), C.Trim, M.Plastic)
	Theme.decor(structure, "BaseDividerD", Vector3.new(5, baseH, baseT), CFrame.new(56.5, by, -8.86), C.Trim, M.Plastic)
end

local function buildLights(ctx)
	local fixtures = Theme.folder(ctx.folders.lighting, "Fixtures")
	for i, spec in ipairs(SALES_LIGHTS) do
		Props.fluorescent(fixtures, string.format("SalesLight%02d", i), spec.x, spec.z, {
			rotY = 90,
			length = 4.6,
			mode = spec.mode,
			lit = spec.mode ~= "dead",
			brightness = spec.brightness,
			range = 30,
			color = C.LightOn,
		})
	end
end

function SalesFloor.build(ctx)
	buildCheckout(ctx)
	buildAisles(ctx)
	buildRefrigeration(ctx)
	buildEntranceDetails(ctx)
	buildStructure(ctx)
	buildLights(ctx)
end

return SalesFloor
