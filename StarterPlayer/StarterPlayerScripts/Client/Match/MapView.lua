local Fx = require(script.Parent.Parent.Fx)
local MapArt = require(script.Parent.MapArt)
local Nature = require(script.Parent.Parent.Nature)
local Themes = require(script.Parent.Parent.Themes)

local v = {}

local v2 = {
	shade = Color3.new(0, 0, 0),
	lotAsphalt = Color3.fromRGB(62, 64, 68),
	lotAsphaltPatch = Color3.fromRGB(54, 56, 60),
	lotCrack = Color3.fromRGB(46, 48, 52),
	stallLine = Color3.fromRGB(210, 210, 200),
	wheelStop = Color3.fromRGB(150, 148, 140),
	slab = Color3.fromRGB(132, 130, 121),
	slabAlt = Color3.fromRGB(124, 122, 114),
	slabJoint = Color3.fromRGB(100, 98, 92),
	paint = Color3.fromRGB(214, 180, 70),
	courtApron = Color3.fromRGB(78, 100, 84),
	court = Color3.fromRGB(74, 92, 110),
	courtLine = Color3.fromRGB(220, 222, 214),
	courtFade = Color3.fromRGB(96, 110, 122),
	courtCrack = Color3.fromRGB(52, 62, 74),
	net = Color3.fromRGB(36, 38, 42),
	dirt = Color3.fromRGB(104, 90, 70),
	dirtDark = Color3.fromRGB(88, 76, 60),
	dirtLight = Color3.fromRGB(122, 106, 82),
	gravel = { Color3.fromRGB(142, 134, 122), Color3.fromRGB(98, 92, 84), Color3.fromRGB(120, 112, 100) },
	tarp = Color3.fromRGB(58, 98, 150),
	tarpDark = Color3.fromRGB(44, 76, 118),
	rope = Color3.fromRGB(206, 186, 140),
	oil = Color3.fromRGB(28, 28, 30),
	puddle = Color3.fromRGB(58, 72, 86),
	puddleRim = Color3.fromRGB(96, 110, 120),
	puddleShine = Color3.fromRGB(160, 180, 196),
	scorch = Color3.fromRGB(26, 22, 20),
	leaves = { Color3.fromRGB(150, 104, 60), Color3.fromRGB(128, 84, 50), Color3.fromRGB(156, 132, 74) },
	alley = Color3.fromRGB(58, 58, 60),
	roofs = {
		Color3.fromRGB(122, 76, 64),
		Color3.fromRGB(104, 106, 110),
		Color3.fromRGB(142, 128, 104),
		Color3.fromRGB(86, 90, 98),
		Color3.fromRGB(118, 110, 96)
	},
	ac = Color3.fromRGB(168, 172, 176),
	acDark = Color3.fromRGB(96, 100, 104),
	vent = Color3.fromRGB(78, 80, 84),
	skylight = Color3.fromRGB(88, 118, 138),
	skylightShine = Color3.fromRGB(150, 180, 196),
	tank = Color3.fromRGB(112, 92, 72),
	tankTop = Color3.fromRGB(134, 112, 88),
	tar = Color3.fromRGB(40, 40, 42),
	hatch = Color3.fromRGB(70, 72, 76),
	concreteTop = Color3.fromRGB(156, 156, 148),
	concreteFront = Color3.fromRGB(112, 112, 106),
	seam = Color3.fromRGB(122, 122, 116),
	seamFront = Color3.fromRGB(86, 86, 82),
	stripeYellow = Color3.fromRGB(222, 182, 52),
	stripeYellowDark = Color3.fromRGB(168, 132, 34),
	stripeDark = Color3.fromRGB(40, 40, 42),
	stripeRed = Color3.fromRGB(196, 56, 46),
	stripeWhite = Color3.fromRGB(228, 228, 220),
	wire = Color3.fromRGB(38, 38, 42),
	post = Color3.fromRGB(62, 62, 66),
	warning = Color3.fromRGB(255, 150, 50),
	lamp = Color3.fromRGB(255, 232, 170),
	lampGlow = Color3.fromRGB(255, 206, 130),
	floodGlow = Color3.fromRGB(210, 226, 255),
	metal = Color3.fromRGB(96, 100, 106),
	metalDark = Color3.fromRGB(54, 56, 62),
	cars = {
		{ body = Color3.fromRGB(150, 62, 56), roof = Color3.fromRGB(124, 50, 46) },
		{ body = Color3.fromRGB(40, 42, 48), roof = Color3.fromRGB(230, 230, 224), police = true },
		{ body = Color3.fromRGB(200, 198, 188), roof = Color3.fromRGB(222, 220, 212), van = true },
		{ body = Color3.fromRGB(64, 94, 134), roof = Color3.fromRGB(52, 78, 112) }
	},
	glass = Color3.fromRGB(40, 54, 68),
	glassShine = Color3.fromRGB(130, 156, 176),
	headlight = Color3.fromRGB(255, 236, 170),
	taillight = Color3.fromRGB(214, 52, 42),
	sirenRed = Color3.fromRGB(230, 60, 50),
	sirenBlue = Color3.fromRGB(60, 120, 240),
	tire = Color3.fromRGB(26, 26, 28),
	rust = Color3.fromRGB(112, 72, 46),
	barrels = {
		{
			body = Color3.fromRGB(176, 86, 44),
			rim = Color3.fromRGB(122, 58, 30),
			top = Color3.fromRGB(198, 110, 64)
		},
		{
			body = Color3.fromRGB(62, 96, 146),
			rim = Color3.fromRGB(40, 64, 100),
			top = Color3.fromRGB(88, 124, 172)
		},
		{
			body = Color3.fromRGB(96, 138, 62),
			rim = Color3.fromRGB(62, 92, 40),
			top = Color3.fromRGB(122, 162, 84)
		}
	}
}

local MapView = {}
MapView.__index = MapView

local place = MapArt.place
local group = MapArt.group
local shadow = MapArt.shadow
local blob = MapArt.blob
local crack = MapArt.crack
local block = MapArt.block
local lighten = MapArt.lighten
local darken = MapArt.darken

local v3 = {
	Parking = function(object, data, object2)
		local ground = object.layers.Ground
		place(ground, data.x, data.y, data.w, data.h, v2.lotAsphalt, { z = 10 })

		for _ = 1, 5 do
			place(
				ground,
				data.x + object2:NextNumber(-0.45, 0.45) * data.w,
				data.y + object2:NextNumber(-0.45, 0.45) * data.h,
				object2:NextInteger(50, 120),
				object2:NextInteger(36, 80),
				v2.lotAsphaltPatch,
				{ z = 11, transparency = 0.55 }
			)
		end

		for _ = 1, 3 do
			crack(
				ground,
				data.x + object2:NextNumber(-0.4, 0.4) * data.w,
				data.y + object2:NextNumber(-0.4, 0.4) * data.h,
				object2,
				v2.lotCrack,
				12,
				7
			)
		end

		for _, v3 in object.map.props do
			if v3.kind == "Car" and object:inRect(data, v3.x, v3.y) then
				object:parkingBank(v3.x, v3.y, 5, v3.h > v3.w, object2)
			end
		end
	end,
	Forecourt = function(p, data, object)
		local ground = p.layers.Ground

		place(ground, data.x, data.y, data.w, data.h, v2.slab, { z = 10 })
		local v3 = data.x - data.w / 2
		local v4 = data.y - data.h / 2
		local v5 = math.ceil(data.w / 128)
		local v6 = math.ceil(data.h / 128)

		for i = 0, v5 - 1 do
			for j = 0, v6 - 1 do
				if not (object:NextNumber() < 0.3) then
					continue
				end

				local v7 = math.min(128, data.w - i * 128)
				local v8 = math.min(128, data.h - j * 128)
				place(ground, v3 + i * 128 + v7 / 2, v4 + j * 128 + v8 / 2, v7 - 2, v8 - 2, v2.slabAlt, {
					z = 11
				})
			end
		end

		for i = 1, v5 - 1 do
			place(ground, v3 + i * 128, data.y, 2, data.h, v2.slabJoint, { z = 12 })
		end

		for i = 1, v6 - 1 do
			place(ground, data.x, v4 + i * 128, data.w, 2, v2.slabJoint, { z = 12 })
		end

		place(ground, data.x, v4 + 26, data.w - 60, 5, v2.paint, { z = 13, transparency = 0.45 })
		local v7 = data.x + data.w * 0.18
		local v8 = data.y + data.h * 0.22
		place(ground, v7, v8, 150, 80, v2.paint, {
			z = 13,
			transparency = 0.9,
			stroke = v2.paint,
			strokeThickness = 3,
			strokeTransparency = 0.35
		})

		for i = -3, 3 do
			place(ground, v7 + i * 20, v8, 7, 72, v2.paint, { z = 13, transparency = 0.6 })
		end
	end,
	Court = function(p, data, object)
		local ground = p.layers.Ground
		place(ground, data.x, data.y, data.w, data.h, v2.lotAsphalt, { z = 10 })
		local v3 = math.min(640, data.w - 120)
		local v4 = math.min(340, data.h - 110)
		place(ground, data.x, data.y, v3, v4, v2.courtApron, {
			z = 11,
			stroke = darken(v2.courtApron, 0.3),
			strokeThickness = 2
		})

		local v5 = v3 - 110
		local v6 = v4 - 80
		local x = data.x
		local y = data.y

		place(ground, x, y, v5, v6, v2.court, {
			z = 12,
			stroke = v2.courtLine,
			strokeThickness = 3,
			strokeTransparency = 0.3
		})

		local v7 = v6 / 2 - v6 * 0.125
		local v8 = v5 / 2 * 0.54
		local v9 = { z = 13, transparency = 0.3 }

		for _, v10 in { -1, 1 } do
			place(ground, x, y + v10 * v7, v5, 3, v2.courtLine, v9)
			place(ground, x + v10 * v8, y, 3, v7 * 2, v2.courtLine, v9)
			place(ground, x + v10 * (v5 / 2 - 6), y, 12, 3, v2.courtLine, v9)
		end

		place(ground, x, y, v8 * 2, 3, v2.courtLine, v9)

		place(ground, x, y, 8, v6 + 26, v2.net, { z = 14, transparency = 0.35 })
		place(ground, x - 3, y, 2, v6 + 26, v2.courtLine, { z = 15, transparency = 0.3 })

		for _ = 1, 6 do
			blob(
				ground,
				x + object:NextNumber(-0.45, 0.45) * v5,
				y + object:NextNumber(-0.4, 0.4) * v6,
				object:NextInteger(40, 100),
				object:NextInteger(24, 56),
				v2.courtFade,
				{ z = 12, transparency = 0.55 },
				object:NextNumber(-0.12, 0.12)
			)
		end

		for _ = 1, 5 do
			crack(
				ground,
				x + object:NextNumber(-0.45, 0.45) * v3,
				y + object:NextNumber(-0.45, 0.45) * v4,
				object,
				v2.courtCrack,
				14,
				6
			)
		end
	end,
	Dirt = function(p, data, object)
		local ground = p.layers.Ground
		place(ground, data.x, data.y, data.w, data.h, v2.dirt, { z = 10 })

		for _ = 1, 10 do
			local v3

			if object:NextNumber() < 0.5 then
				v3 = v2.dirtDark
			else
				v3 = v2.dirtLight
			end

			blob(
				ground,
				data.x + object:NextNumber(-0.45, 0.45) * data.w,
				data.y + object:NextNumber(-0.45, 0.45) * data.h,
				object:NextInteger(60, 150),
				object:NextInteger(40, 90),
				v3,
				{ z = 11, transparency = 0.45 },
				object:NextNumber(-0.12, 0.12)
			)
		end

		for _ = 1, 34 do
			local integer = object:NextInteger(3, 6)
			place(
				ground,
				data.x + object:NextNumber(-0.49, 0.49) * data.w,
				data.y + object:NextNumber(-0.49, 0.49) * data.h,
				integer,
				integer,
				v2.gravel[object:NextInteger(1, #v2.gravel)],
				{ z = 12, round = true }
			)
		end

		local v3 = data.x + data.w * 0.05
		local v4 = data.y + data.h * 0.05
		local v5 = data.x - data.w / 2
		local v6 = { z = 13, transparency = 0.3 }

		for _, v7 in { -1, 1 } do
			local v8 = v7 * 14
			local v9 = v3 - v8
			local v10 = v4 + v8
			local v11 = data.y + data.h / 2
			place(ground, (v5 + v9 + 3) / 2, v10, v9 + 3 - v5, 6, v2.dirtDark, v6)
			place(ground, v9, (v10 + 3 + v11) / 2, 6, v11 - v10 - 3, v2.dirtDark, v6)
		end

		local v7 = data.x + data.w * 0.25
		local v8 = data.y - data.h * 0.2
		place(ground, v7, v8, 130, 90, v2.tarp, { z = 14, outline = true })
		place(ground, v7 + 28, v8 + 14, 60, 50, v2.tarpDark, { z = 15, transparency = 0.25 })

		for _, v9 in {
			{ -1, -1 },
			{ 1, -1 },
			{ -1, 1 },
			{ 1, 1 }
		} do
			place(ground, v7 + v9[1] * 60, v8 + v9[2] * 40, 7, 7, v2.rope, {
				z = 16,
				round = true,
				outline = true
			})
		end
	end
}

function MapView:inRect(data, p: number, p2: number): boolean
	return math.abs(p - data.x) <= data.w / 2 and math.abs(p2 - data.y) <= data.h / 2
end

function MapView:parkingBank(p: number, p2: number, p3: number, flag: boolean, object)
	local ground = self.layers.Ground
	local v4 = p3 * 76

	for i = 0, p3 do
		local v5 = -v4 / 2 + i * 76

		if flag then
			place(ground, p + v5, p2, 3, 150, v2.stallLine, { z = 13, transparency = 0.45 })
		else
			place(ground, p, p2 + v5, 150, 3, v2.stallLine, { z = 13, transparency = 0.45 })
		end
	end

	for i = 0, p3 - 1 do
		local v5 = -v4 / 2 + (i + 0.5) * 76

		if object:NextNumber() < 0.6 then
			if flag then
				place(ground, p + v5, p2 - 61, 40, 7, v2.wheelStop, { z = 14, outline = true })
			else
				place(ground, p - 61, p2 + v5, 7, 40, v2.wheelStop, { z = 14, outline = true })
			end
		end

		if not (object:NextNumber() < 0.5) then
			continue
		end

		local v6

		if flag then
			v6 = p + v5
		else
			v6 = p
		end

		local v7

		if flag then
			v7 = p2
		else
			v7 = p2 + v5
		end

		blob(
			ground,
			v6 + object:NextNumber(-10, 10),
			v7 + object:NextNumber(-20, 20),
			34,
			22,
			v2.oil,
			{ z = 14, transparency = 0.6 },
			object:NextNumber(-0.12, 0.12)
		)
	end
end

function MapView:building(p: number, p2: number, p3: number, p4: number, object)
	local ground = self.layers.Ground
	local roof = v2.roofs[object:NextInteger(1, #v2.roofs)]
	shadow(ground, p, p2, p3, p4, 3, { z = 21, alpha = 0.4 })
	place(ground, p, p2, p3, p4, lighten(roof, 0.16), { z = 22, outline = true })
	place(ground, p, p2, p3 - 14, p4 - 14, roof, {
		z = 23,
		stroke = darken(roof, 0.3),
		strokeThickness = 2
	})

	for _ = 1, object:NextInteger(1, 3) do
		place(
			ground,
			p + object:NextNumber(-0.35, 0.35) * p3,
			p2 + object:NextNumber(-0.35, 0.35) * p4,
			object:NextInteger(30, 70),
			object:NextInteger(20, 50),
			v2.tar,
			{ z = 24, transparency = 0.75 }
		)
	end

	for _ = 1, object:NextInteger(1, 3) do
		local v4 = p + object:NextNumber(-0.36, 0.36) * p3
		local v5 = p2 + object:NextNumber(-0.34, 0.34) * p4
		shadow(ground, v4, v5, 34, 28, 1, { z = 24 })
		place(ground, v4, v5, 34, 28, v2.ac, { z = 25, outline = true })
		place(ground, v4 - 3, v5, 21, 21, v2.acDark, { z = 26, round = true })
		place(ground, v4 - 3, v5, 7, 7, v2.ac, { z = 27, round = true })
		place(ground, v4 + 12, v5, 4, 18, v2.acDark, { z = 26 })
	end

	for _ = 1, object:NextInteger(0, 2) do
		local v4 = p + object:NextNumber(-0.38, 0.38) * p3
		local v5 = p2 + object:NextNumber(-0.38, 0.38) * p4
		shadow(ground, v4, v5, 14, 14, 0.8, { z = 24 })
		place(ground, v4, v5, 14, 14, v2.vent, { z = 25, round = true, outline = true })
		place(ground, v4, v5, 7, 7, v2.tar, { z = 26, round = true })
	end

	if object:NextNumber() < 0.5 then
		local v4 = p - p3 * 0.3
		local v5 = p2 + p4 * 0.28
		shadow(ground, v4, v5, 40, 34, 1.4, { z = 24 })
		place(ground, v4, v5, 40, 34, v2.hatch, { z = 25, outline = true })
		place(ground, v4, v5 - 3, 34, 20, lighten(v2.hatch, 0.12), { z = 26 })
	end

	if object:NextNumber() < 0.45 then
		local v4 = p + p3 * 0.28
		local v5 = p2 - p4 * 0.2
		shadow(ground, v4, v5, 50, 50, 2.2, { z = 24 })
		place(ground, v4, v5, 50, 50, v2.tank, { z = 25, round = true, outline = true })
		place(ground, v4, v5, 34, 34, v2.tankTop, {
			z = 26,
			round = true,
			stroke = darken(v2.tank, 0.2),
			strokeThickness = 2
		})

		place(ground, v4 + 8, v5 - 8, 10, 10, darken(v2.tank, 0.25), { z = 27, round = true })
	else
		for i = 0, object:NextInteger(1, 2) do
			local v4 = p - p3 * 0.15 + i * 44
			local v5 = p2 - p4 * 0.22
			place(ground, v4, v5, 34, 24, v2.skylight, { z = 25, outline = true })
			place(ground, v4 - 7, v5 - 5, 12, 4, v2.skylightShine, { z = 26, transparency = 0.3 })
			place(ground, v4, v5, 34, 2, v2.acDark, { z = 26 })
		end
	end
end

function MapView:buildingRow(total: number, p: number, p2: number, p3: number, flag: boolean, object)
	local v4 = p2 < p3 and 1 or -1
	local v5 = math.abs(p3 - p2)

	while total < p - 120 do
		local v6 = math.min(object:NextInteger(220, 380), p - total)
		local integer = object:NextInteger(math.floor(v5 * 0.6), (math.floor(v5)))
		local v7 = total + v6 / 2
		local v8 = p2 + v4 * integer / 2

		if flag then
			self:building(v7, v8, v6, integer, object)
		else
			self:building(v8, v7, integer, v6, object)
		end

		total += v6 + object:NextInteger(26, 48)
	end
end

function MapView:drawOutside(data, p)
	local ground = self.layers.Ground

	local v4 = Themes.City.sidewalkOuter + 30

	local function fill(p2: number, p3: number, p4: number, p5: number) -- 4 equivalent calls inferred from this helper
		place(ground, (p2 + p4) / 2, (p3 + p5) / 2, p4 - p2, p5 - p3, v2.alley, { z = 20 })
	end
	local sidewalkOuter = Themes.City.sidewalkOuter

	for _, v5 in { -1, 1 } do
		local v6 = if v5 < 0 then data.minY else data.maxY
		local v7 = v6 + v5 * 700
		fill(data.minX - 700, math.min(v6, v7), -sidewalkOuter, math.max(v6, v7)) -- inferred equivalent call
		fill(sidewalkOuter, math.min(v6, v7), data.maxX + 700, math.max(v6, v7)) -- inferred equivalent call
		local v8 = if v5 < 0 then data.minX else data.maxX
		local v9 = v8 + v5 * 700
		fill(math.min(v8, v9), data.minY, math.max(v8, v9), -sidewalkOuter) -- inferred equivalent call
		fill(math.min(v8, v9), sidewalkOuter, math.max(v8, v9), data.maxY) -- inferred equivalent call
	end

	for _, v5 in { -1, 1 } do
		local v6 = if v5 < 0 then data.minY else data.maxY
		local v7 = v6 + v5 * 46
		local v8 = v7 + v5 * 330
		self:buildingRow(data.minX - 700, -v4, v7, v8, true, p)
		self:buildingRow(v4, data.maxX + 700, v7, v8, true, p)
		local v9 = if v5 < 0 then data.minX else data.maxX
		local v10 = v9 + v5 * 46
		local v11 = v10 + v5 * 330
		self:buildingRow(data.minY + 46, -v4, v10, v11, false, p)
		self:buildingRow(v4, data.maxY - 46, v10, v11, false, p)
	end
end

local function drawConcrete(structures, data, p: number, p2)
	local v4 = p2 or v
	shadow(structures, data.x, data.y, data.w, data.h, 1.4, { z = p })
	local v5 = v4.noFront and 0 or math.min(12, data.h * 0.4)

	local v6, v7 = block(structures, data, p + 1, v2.concreteTop, v2.concreteFront, v5, v4.extendTop)
	local v8 = data.w >= data.h
	local v9 = lighten(v2.concreteTop, 0.2)

	if v8 then
		place(structures, data.x, v6 + 3, data.w - 4, 2, v9, {
			z = p + 3
		})
	else
		place(structures, data.x - data.w / 2 + 3, (v6 + v7) / 2, 2, v7 - v6 - 4, v9, {
			z = p + 3
		})
	end

	local v10 = if v8 then data.w else data.h
	local v11 = math.max(1, (math.floor(v10 / 80)))

	for i = 1, v11 - 1 do
		local v12 = -v10 / 2 + i * v10 / v11

		if v8 then
			place(structures, data.x + v12, (v6 + v7) / 2 + 2, 2, v7 - v6 - 8, v2.seam, {
				z = p + 3
			})

			if v5 > 0 then
				place(structures, data.x + v12, v7 + v5 / 2, 2, v5, v2.seamFront, {
					z = p + 3
				})
			end
		else
			place(structures, data.x, data.y + v12, data.w - 8, 2, v2.seam, {
				z = p + 3
			})
		end
	end
end

local function barrierCaps(structures, data, p: number)
	local v4 = data.w >= data.h
	local v5

	if v4 then
		v5 = data.h - math.min(12, data.h * 0.4)
	else
		v5 = data.w
	end

	for _, v6 in { -1, 1 } do
		for i = 0, 2 do
			local v7 = if v4 then data.w else data.h
			local v8 = v6 * (v7 / 2 - 6 - i * 8)
			local v9

			if i % 2 == 0 then
				v9 = v2.stripeRed
			else
				v9 = v2.stripeWhite
			end

			if v4 then
				local v10 = data.y - data.h / 2 + v5 / 2
				place(structures, data.x + v8, v10, 8, v5 - 6, v9, { z = p })
			else
				place(structures, data.x, data.y + v8, data.w - 6, 8, v9, { z = p })
			end
		end
	end
end

function MapView:drawWalls()
	local layers = self.layers
	local walls = self.map.walls

	local function joined(wall, flag: boolean): boolean
		local v4

		if flag then
			v4 = wall.y - wall.h / 2
		else
			v4 = wall.y + wall.h / 2
		end

		for _, wall2 in walls do
			if not (wall2 ~= wall and wall2.w >= wall2.h and math.abs(wall2.x - wall.x) < wall2.w / 2 + 1) then
				continue
			end

			local v5

			if flag then
				v5 = wall2.y + wall2.h / 2
			else
				v5 = wall2.y - wall2.h / 2
			end

			if math.abs(v5 - v4) < 1 then
				return true
			end
		end

		return false
	end

	for _, wall in walls do
		if wall.w >= wall.h then
			drawConcrete(layers.Structures, wall, 1)
		else
			drawConcrete(layers.Structures, wall, 1, {
				extendTop = joined(wall, true) and 12 or nil,
				noFront = joined(wall, false)
			})
		end
	end

	local function wireRun(p: number, p2: number, p3: number, p4: number)
		local v4 = p2 == p4
		local v5 = math.max(math.abs(p3 - p), (math.abs(p4 - p2)))
		local v6 = math.max(1, (math.floor(v5 / 120)))

		for i = 0, v6 do
			local v7 = i / v6
			local v8 = p + (p3 - p) * v7
			local v9 = p2 + (p4 - p2) * v7
			place(layers.Structures, v8, v9, 7, 7, v2.post, { z = 6, outline = true })
		end

		for _, v7 in { -2, 2 } do
			if v4 then
				place(layers.Structures, (p + p3) / 2, p2 + v7, v5, 1.5, v2.wire, {
					z = 5,
					transparency = 0.2
				})
			else
				place(layers.Structures, p + v7, (p2 + p4) / 2, 1.5, v5, v2.wire, {
					z = 5,
					transparency = 0.2
				})
			end
		end
	end

	for _, wall in walls do
		if wall.w >= wall.h then
			local v4

			if wall.y < 0 then
				v4 = wall.y - wall.h / 2 - 10
			else
				v4 = wall.y + wall.h / 2 + 10
			end

			wireRun(wall.x - wall.w / 2, v4, wall.x + wall.w / 2, v4)
		else
			local v4

			if wall.x < 0 then
				v4 = wall.x - wall.w / 2 - 10
			else
				v4 = wall.x + wall.w / 2 + 10
			end

			wireRun(v4, wall.y - wall.h / 2, v4, wall.y + wall.h / 2)
		end
	end
end

function MapView:drawGate(data)
	local layers = self.layers
	local v4 = data.w >= data.h
	local v5 = if v4 then data.w else data.h
	local v6 = math.max(2, (math.floor(v5 / 14)))
	local v7 = v5 / v6

	for i = 0, v6 - 1 do
		local v8 = -v5 / 2 + (i + 0.5) * v7
		local v9 = if i % 2 == 0 then v2.stripeYellow else v2.stripeDark

		if v4 then
			place(layers.Aura, data.x + v8, data.y, v7, 8, v9, { z = 1, transparency = 0.15 })
		else
			place(layers.Aura, data.x, data.y + v8, 8, v7, v9, { z = 1, transparency = 0.15 })
		end
	end

	for _, v8 in { -1, 1 } do
		local v9

		if v4 then
			v9 = data.x + v8 * (data.w / 2 + 14)
		else
			v9 = data.x
		end

		local v10

		if v4 then
			v10 = data.y
		else
			v10 = data.y + v8 * (data.h / 2 + 14)
		end

		local v11 = v4 and 28 or data.w + 4
		local v12 = not v4 and 28 or data.h + 4

		shadow(layers.Structures, v9, v10, v11, v12, 1.6, { z = 8 })
		local v13, v14 = block(
			layers.Structures,
			{ x = v9, y = v10, w = v11, h = v12 },
			9,
			v2.stripeYellow,
			v2.stripeYellowDark,
			12
		)

		local midpoint = (v13 + v14) / 2
		local v15 = v14 - v13

		for i = -1, 1, 2 do
			if v4 then
				place(layers.Structures, v9, midpoint + i * v15 * 0.25, v11 - 3, 5, v2.stripeDark, {
					z = 11
				})
			else
				place(layers.Structures, v9 + i * v11 * 0.25, midpoint, 6, v15 - 3, v2.stripeDark, {
					z = 11
				})
				place(layers.Structures, v9 + i * v11 * 0.25, v14 + 6, 6, 10, v2.stripeDark, {
					z = 11,
					transparency = 0.2
				})
			end
		end

		if v4 then
			place(layers.Structures, v9, v14 + 6, v11 - 3, 3, v2.stripeDark, { z = 11 })
		end

		place(layers.Structures, v9, midpoint, 11, 11, v2.warning, {
			z = 12,
			round = true,
			outline = true
		})
		place(layers.Structures, v9 - 2, midpoint - 2, 4, 4, lighten(v2.warning, 0.5), {
			z = 13,
			round = true
		})
		Fx.glow(layers.Aura, v9, midpoint, 150, 150, v2.warning, 0.3, 2)
	end
end

local v4 = {
	Car = function(state, data, p: number)
		local structures = state.layers.Structures
		local v4 = data.h > data.w
		local v5 = if v4 then data.h else data.w
		local v6 = if v4 then data.w else data.h
		local car = v2.cars[state.carCount % #v2.cars + 1]
		state.carCount += 1
		local v7 = group(structures, data.x, data.y, v4 and 90 or 0)
		local v8 = v5 / 2
		local v9 = v6 / 2
		local v10 = v6 - 6

		shadow(structures, data.x, data.y, data.w, data.h, 2, { z = 1, alpha = 0.38 })
		local v11 = v4 and 1 or -1

		for _, v12 in {
			{ -0.3, -1 },
			{ 0.3, -1 },
			{ -0.3, 1 },
			{ 0.3, 1 }
		} do
			v7(v12[1] * v5, v12[2] * (v9 - 4), 22, 8, v2.tire, { z = 2, corner = 3, outline = true })
		end

		v7(0, 0, v5, v10, car.body, { z = 3, corner = 10, outline = true })
		v7(0, v11 * (v10 / 2 - 2), v5 - 6, 2, lighten(car.body, 0.18), { z = 4 })

		for _, v12 in { -1, 1 } do
			v7(v12 * (v8 - 3), 0, 4, v10 - 6, darken(car.body, 0.3), { z = 4 })
		end

		if car.van then
			v7(-v5 * 0.08, 0, v5 * 0.72, v10 - 10, car.roof, { z = 4, corner = 6, outline = true })

			for i = -2, 2 do
				v7(-v5 * 0.08 + i * v5 * 0.12, 0, 2, v10 - 18, darken(car.roof, 0.12), { z = 5 })
			end

			v7(v8 - v5 * 0.14, 0, v5 * 0.1, v10 - 10, v2.glass, {
				z = 5,
				corner = 3,
				outline = true
			})
			v7(v8 - v5 * 0.14, v11 * (v10 / 2 - 12), 4, 6, v2.glassShine, {
				z = 6,
				transparency = 0.2
			})
		else
			v7(v8 - v5 * 0.34, 0, v5 * 0.14, v10 - 10, v2.glass, {
				z = 4,
				corner = 4,
				outline = true
			})
			v7(-v5 * 0.05, 0, v5 * 0.3, v10 - 10, car.roof, { z = 4, corner = 6, outline = true })
			v7(-v8 + v5 * 0.27, 0, v5 * 0.1, v10 - 12, v2.glass, {
				z = 4,
				corner = 3,
				outline = true
			})
			v7(v8 - v5 * 0.34, v11 * (v10 / 2 - 12), 5, 6, v2.glassShine, {
				z = 5,
				transparency = 0.2
			})
			v7(v8 - v5 * 0.14, 0, 2, v10 - 16, darken(car.body, 0.3), { z = 4, transparency = 0.4 })
		end

		for _, v12 in { -1, 1 } do
			v7(v8 - 4, v12 * (v10 / 2 - 8), 5, 10, v2.headlight, { z = 5, corner = 2 })
			v7(-v8 + 4, v12 * (v10 / 2 - 8), 4, 10, v2.taillight, { z = 5, corner = 2 })
			v7(v8 - v5 * 0.3, v12 * (v10 / 2 + 3), 8, 6, darken(car.body, 0.2), {
				z = 3,
				corner = 2,
				outline = true
			})
		end

		if car.police then
			for _, v12 in { -1, 1 } do
				v7(-v5 * 0.02, v12 * (v10 / 2 - 4), v5 * 0.34, 7, v2.stripeWhite, { z = 4 })
			end

			v7(-v5 * 0.05, -6, 10, 11, v2.sirenRed, { z = 6, corner = 3, outline = true })
			v7(-v5 * 0.05, 6, 10, 11, v2.sirenBlue, { z = 6, corner = 3, outline = true })
			Fx.glow(state.layers.Aura, data.x, data.y, 150, 150, v2.sirenBlue, 0.12, 1)
		end

		v7(v5 * 0.18, v6 * 0.18, 14, 9, v2.rust, { z = 6, round = true, transparency = 0.25 })

		if p % 2 == 1 then
			local v12 = v8 - v5 * 0.34
			v7(v12, v6 * 0.06, 5, 5, v2.glassShine, { z = 6 })
			v7(v12 - 4, v6 * 0.06 + 6, 3, 3, v2.glassShine, { z = 6 })
			v7(v12 + 3, v6 * 0.06 - 6, 2, 2, v2.glassShine, { z = 6 })
		end
	end,
	Crates = function(p, p2)
		MapArt.crates(p.layers.Structures, p2)
	end,
	Barrels = function(state, data)
		local structures = state.layers.Structures
		state.barrelCount += 1
		local barrel = v2.barrels[(state.barrelCount - 1) % #v2.barrels + 1]
		local v4 = math.max(1, (math.floor(data.w / 28)))
		local v5 = data.w / v4 - 2
		local v6 = data.y + data.h / 2
		local v7 = math.min(30, data.h - 12)
		shadow(structures, data.x, v6 - 8, data.w, 16, 1.2, { z = 1 })

		for i = 1, v4 do
			local v8 = data.x - data.w / 2 + (i - 0.5) * data.w / v4
			place(structures, v8, v6 - v7 / 2, v5, v7, barrel.body, {
				z = 3,
				corner = 4,
				outline = true
			})
			place(structures, v8 - v5 / 2 + 3, v6 - v7 / 2, 3, v7 - 2, lighten(barrel.body, 0.2), {
				z = 4
			})

			for _, v9 in { 0.28, 0.72 } do
				place(structures, v8, v6 - v7 * v9, v5, 3, barrel.rim, { z = 4 })
			end

			place(structures, v8, v6 - v7 - 2, v5, 12, barrel.top, {
				z = 5,
				round = true,
				outline = true
			})
			place(structures, v8 + v5 * 0.18, v6 - v7 - 3, 6, 3, barrel.rim, { z = 6, round = true })
		end
	end,
	Barrier = function(p, p2)
		drawConcrete(p.layers.Structures, p2, 1)
		barrierCaps(p.layers.Structures, p2, 5)
	end,
	Lamp = function(p, data)
		local layers = p.layers
		local v4 = data.x + data.facing * 34
		Fx.glow(layers.Aura, v4, data.y + 20, 440, 340, v2.lampGlow, 0.24, 1)
		Fx.glow(layers.Aura, v4, data.y + 10, 160, 120, v2.lamp, 0.22, 2)
		shadow(layers.Structures, data.x, data.y, data.w, data.h, 1, { z = 1 })
		place(layers.Structures, data.x, data.y, data.w, data.h, v2.metalDark, {
			z = 2,
			round = true,
			outline = true
		})
		place(layers.Structures, data.x - 2, data.y - 2, 4, 4, v2.metal, { z = 3, round = true })
		place(layers.Structures, (data.x + v4) / 2, data.y, math.abs(v4 - data.x), 4, v2.metal, {
			z = 3
		})
		place(layers.Structures, v4, data.y, 18, 10, v2.metalDark, {
			z = 4,
			corner = 3,
			outline = true
		})
		place(layers.Structures, v4, data.y + 1, 12, 5, v2.lamp, { z = 5, corner = 2 })
	end,
	Tree = function(p, data)
		table.insert(p.canopies, Nature.tree(p.layers, data.x, data.y, data.h))
	end
}

local v5 = {
	Floodlight = function(p, p2)
		local layers = p.layers
		Fx.glow(layers.Aura, p2.x, p2.y, 360, 280, v2.floodGlow, 0.16, 1)
		place(layers.Structures, p2.x, p2.y, 24, 12, v2.metalDark, {
			z = 8,
			corner = 3,
			outline = true
		})
		place(layers.Structures, p2.x, p2.y, 18, 6, v2.lamp, { z = 9, corner = 2 })
	end,
	Puddle = function(p, data)
		local decals = p.layers.Decals
		blob(decals, data.x, data.y, data.w + 8, data.h + 8, v2.puddleRim, {
			z = 1,
			transparency = 0.5
		})
		blob(decals, data.x, data.y, data.w, data.h, v2.puddle, { z = 2, transparency = 0.15 })
		place(decals, data.x - data.w * 0.12, data.y - data.h * 0.16, data.w * 0.32, 4, v2.puddleShine, {
			z = 3,
			round = true,
			transparency = 0.45
		})

		place(decals, data.x + data.w * 0.16, data.y + data.h * 0.06, 7, 3, v2.puddleShine, {
			z = 3,
			round = true,
			transparency = 0.55
		})
	end,
	Scorch = function(p, data)
		local decals = p.layers.Decals
		Fx.glow(decals, data.x, data.y, data.w * 1.8, data.h * 1.8, v2.scorch, 0.38, 1)
		local random = Random.new((math.floor(data.x * 5 + data.y * 3)))

		for _ = 1, 7 do
			local integer = random:NextInteger(4, 9)
			place(
				decals,
				data.x + random:NextNumber(-0.5, 0.5) * data.w,
				data.y + random:NextNumber(-0.5, 0.5) * data.h,
				integer,
				integer - 2,
				v2.scorch,
				{ z = 1, transparency = 0.2 }
			)
		end
	end,
	Leaves = function(p, data)
		local decals = p.layers.Decals
		local random = Random.new((math.floor(data.x * 11 + data.y * 17)))

		for _ = 1, 10 do
			local v5 = random:NextNumber() * 3.141592653589793 * 2
			local v6 = math.sqrt((random:NextNumber())) * data.radius
			local integer = random:NextInteger(4, 6)
			place(
				decals,
				data.x + math.cos(v5) * v6,
				data.y + math.sin(v5) * v6 * 0.7,
				integer,
				integer - 1,
				v2.leaves[random:NextInteger(1, #v2.leaves)],
				{ z = 1, round = true, transparency = 0.25 }
			)
		end
	end,
	Grass = function(p, data)
		Nature.grass(p.layers.Decals, data.x, data.y, data.radius)
	end,
	ParkingBank = function(object, data)
		object:parkingBank(data.x, data.y, data.count, data.vertical, Random.new((math.floor(data.x + data.y))))
	end
}

function MapView.new(p)
	local object = setmetatable({}, MapView)
	local map = p.map
	object.map = map
	object.layers = p.view.layers
	object.carCount = 0
	object.barrelCount = 0
	object.canopies = {}
	local layers = object.layers
	local random = Random.new(not map.buildings and 1 or map.buildings.seed)

	local bounds = map.bounds
	local v6 = { minX = 1e999, minY = 1e999, maxX = -1e999, maxY = -1e999 }

	for _, wall in map.walls do
		v6.minX = math.min(v6.minX, wall.x - wall.w / 2)
		v6.minY = math.min(v6.minY, wall.y - wall.h / 2)
		v6.maxX = math.max(v6.maxX, wall.x + wall.w / 2)
		v6.maxY = math.max(v6.maxY, wall.y + wall.h / 2)
	end

	local sidewalkOuter = Themes.City.sidewalkOuter
	local v7 = {
		{
			x1 = bounds.minX,
			y1 = bounds.minY,
			x2 = -sidewalkOuter,
			y2 = -sidewalkOuter
		},
		{
			x1 = sidewalkOuter,
			y1 = bounds.minY,
			x2 = bounds.maxX,
			y2 = -sidewalkOuter
		},
		{
			x1 = bounds.minX,
			y1 = sidewalkOuter,
			x2 = -sidewalkOuter,
			y2 = bounds.maxY
		},
		{ x1 = sidewalkOuter, y1 = sidewalkOuter, x2 = bounds.maxX, y2 = bounds.maxY }
	}

	for k, v8 in map.lots or {} do
		local v9 = v7[k]
		local v10 = v3[v8]

		if v9 and v10 then
			v10(object, {
				x = (v9.x1 + v9.x2) / 2,
				y = (v9.y1 + v9.y2) / 2,
				w = v9.x2 - v9.x1,
				h = v9.y2 - v9.y1
			}, random)
		end
	end

	local world = map.world
	Fx.grain(layers.Decals, {
		minX = world.minX - 700,
		minY = world.minY - 700,
		maxX = world.maxX + 700,
		maxY = world.maxY + 700
	}, 700, 0.8, 0)

	if map.buildings then
		object:drawOutside(v6, random)
	end

	local v8 = {
		minX = v6.minX - 3000,
		minY = v6.minY - 3000,
		maxX = v6.maxX + 3000,
		maxY = v6.maxY + 3000
	}

	local function shade(p2: number, p3: number, p4: number, p5: number) -- 4 equivalent calls inferred from this helper
		place(layers.Shade, (p2 + p4) / 2, (p3 + p5) / 2, p4 - p2, p5 - p3, v2.shade, {
			transparency = 0.45
		})
	end
	shade(v8.minX, v8.minY, v8.maxX, v6.minY) -- inferred equivalent call
	shade(v8.minX, v6.maxY, v8.maxX, v8.maxY) -- inferred equivalent call
	shade(v8.minX, v6.minY, v6.minX, v6.maxY) -- inferred equivalent call
	shade(v6.maxX, v6.minY, v8.maxX, v6.maxY) -- inferred equivalent call

	object:drawWalls()

	for _, v9 in map.gates or {} do
		object:drawGate(v9)
	end

	for k, v9 in map.props do
		local v10 = v4[v9.kind]

		if v10 then
			v10(object, v9, k)
		end
	end

	for _, v9 in map.decor or {} do
		local v10 = v5[v9.kind]

		if v10 then
			v10(object, v9)
		end
	end

	return object
end

function MapView.update(p, p2: number, p3: number, p4: number)
	Nature.fade(p.canopies, p2, p3, p4)
end

return MapView