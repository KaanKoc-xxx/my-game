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
	{ x = -42, z = 32, mode = "steady", brightness = 0.8 },
	{ x = -21, z = 32, mode = "steady", brightness = 0.8 },
	{ x = 0, z = 32, mode = "unstable", brightness = 0.78 },
	{ x = 21, z = 32, mode = "steady", brightness = 0.8 },
	{ x = 42, z = 32, mode = "steady", brightness = 0.8 },
	-- Second row
	{ x = -42, z = 22, mode = "dead" },
	{ x = -21, z = 22, mode = "steady", brightness = 0.62 },
	{ x = 0, z = 22, mode = "steady", brightness = 0.58 },
	{ x = 21, z = 22, mode = "steady", brightness = 0.62 },
	{ x = 42, z = 22, mode = "dead" },
	-- Third row
	{ x = -42, z = 12, mode = "dying", brightness = 0.62 },
	{ x = -21, z = 12, mode = "steady", brightness = 0.62 },
	{ x = 0, z = 12, mode = "dead" },
	{ x = 21, z = 12, mode = "unstable", brightness = 0.68 },
	{ x = 42, z = 12, mode = "dead" },
	-- Back row (near refrigerators)
	{ x = -42, z = 2, mode = "steady", brightness = 0.58 },
	{ x = -21, z = 2, mode = "dead" },
	{ x = 0, z = 2, mode = "steady", brightness = 0.55 },
	{ x = 21, z = 2, mode = "dead" },
	{ x = 42, z = 2, mode = "dying", brightness = 0.55 },
}

local function buildCheckout(ctx)
	local checkout = Theme.folder(ctx.folders.sales, "Checkout")
	local lanes = { -42, -30, -18, 18, 30, 42 }
	for i, x in ipairs(lanes) do
		Props.register(checkout, "Register" .. i, x, 30, i, FY)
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
		Props.shelfUnit(run, "ShelfUnitA", aisle.x, 1, 12, FY, palette, ctx.rng, { fill = 0.78, overstock = (i % 2 == 1) })
		Props.shelfUnit(run, "ShelfUnitB", aisle.x, 13, 12, FY, palette, ctx.rng, { fill = 0.74 })

		Props.hangingSign(run, "AisleSign", aisle.x, 7, 5.6, string.format("AISLE %d\n%s", i, aisle.title), {
			textSize = 30,
			pixelsPerStud = 56,
			y = 12.6,
			height = 1.6,
		})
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
			range = 26,
			color = C.LightOn,
		})
	end
end

function SalesFloor.build(ctx)
	buildCheckout(ctx)
	buildAisles(ctx)
	buildRefrigeration(ctx)
	buildEntranceDetails(ctx)
	buildLights(ctx)
end

return SalesFloor
