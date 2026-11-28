local v = {
	ground = Color3.fromRGB(42, 46, 52),
	sidewalk = Color3.fromRGB(70, 74, 80),
	road = Color3.fromRGB(32, 34, 38),
	centerLine = Color3.fromRGB(176, 154, 82),
	roofs = {
		{ edge = Color3.fromRGB(78, 72, 70), top = Color3.fromRGB(62, 58, 58) },
		{ edge = Color3.fromRGB(70, 78, 88), top = Color3.fromRGB(56, 62, 72) },
		{ edge = Color3.fromRGB(84, 78, 66), top = Color3.fromRGB(68, 62, 52) },
		{ edge = Color3.fromRGB(66, 74, 66), top = Color3.fromRGB(54, 60, 56) }
	},
	unit = Color3.fromRGB(104, 108, 112),
	tank = Color3.fromRGB(98, 80, 64),
	cars = {
		Color3.fromRGB(128, 62, 56),
		Color3.fromRGB(62, 86, 120),
		Color3.fromRGB(150, 150, 140),
		Color3.fromRGB(150, 128, 62)
	},
	carGlass = Color3.fromRGB(30, 36, 44),
	headlight = Color3.fromRGB(255, 226, 160),
	lamp = Color3.fromRGB(255, 212, 150)
}

local StreetBelow = {
	chunkSize = 512,
	loadMargin = 54,
	background = v.ground,
	poster = { x = 0, y = 0 },
	parallax = 0.3
}

local function pick(object, list) -- 2 equivalent calls inferred from this helper
	return list[object:NextInteger(1, #list)]
end

local function building(object, object2, p: number, p2: number, p3: number, p4: number)
	local v2 = pick(object2, v.roofs) -- inferred equivalent call
	object:place(p, p2, p3, p4, v2.edge, { z = 2, outline = true })
	object:place(p, p2, p3 - 10, p4 - 10, v2.top, { z = 3 })

	for _ = 1, object2:NextInteger(1, 3) do
		local integer = object2:NextInteger(10, 16)
		object:place(
			p + object2:NextNumber(-0.34, 0.34) * p3,
			p2 + object2:NextNumber(-0.34, 0.34) * p4,
			integer,
			math.floor(integer * 0.8),
			v.unit,
			{ z = 4, outline = true }
		)
	end

	if object2:NextNumber() < 0.35 then
		local integer = object2:NextInteger(18, 26)
		object:place(p + p3 * 0.24, p2 - p4 * 0.22, integer, integer, v.tank, {
			z = 4,
			round = true,
			outline = true
		})
	end
end

local function car(object, object2, p: number, p2: number, flag: boolean)
	object:place(p, p2, flag and 22 or 11, flag and 11 or 22, pick(object2, v.cars), { -- inferred equivalent call
		z = 5,
		outline = true
	})

	object:place(p, p2, 7, 7, v.carGlass, { z = 6 })

	if object2:NextNumber() < 0.4 then
		local v2 = object2:NextNumber() < 0.5 and -1 or 1

		for _, v3 in { -1, 1 } do
			local v4

			if flag then
				v4 = p + v2 * 10
			else
				v4 = p + v3 * 3
			end

			local v5

			if flag then
				v5 = p2 + v3 * 3
			else
				v5 = p2 + v2 * 10
			end

			object:place(v4, v5, 3, 3, v.headlight, { z = 6 })
		end
	end
end

local function lamp(object, p: number, p2: number)
	object:place(p, p2, 30, 30, v.lamp, { z = 7, round = true, transparency = 0.86 })
	object:place(p, p2, 5, 5, v.lamp, { z = 7, round = true, transparency = 0.1 })
end

function StreetBelow.lampSpots(p: number, p2: number)
	local v2 = p * 512
	local v3 = p2 * 512
	local result = {}

	for i = 0, 1 do
		local v4 = i == 0 and -1 or 1
		table.insert(result, { v2 + (i + 0.5) * 256, v3 + v4 * 38 })
		table.insert(result, { v2 - v4 * 38, v3 + (i + 0.5) * 256 })
	end

	return result
end

function StreetBelow.blockArea(p: number, p2: number)
	return p * 512 + 46 + 6, p2 * 512 + 46 + 6, 408
end

function StreetBelow.decorate(object, p: number, p2: number, object2)
	local v2 = p * 512
	local v3 = p2 * 512
	local v4 = v2 + 256
	local v5 = v3 + 256

	object:place(v4, v3, 514, 92, v.sidewalk, { z = 1 })
	object:place(v2, v5, 92, 514, v.sidewalk, { z = 1 })
	object:place(v4, v3, 514, 60, v.road, { z = 4 })
	object:place(v2, v5, 60, 514, v.road, { z = 4 })

	object:place(v4, v3, 420, 2, v.centerLine, { z = 5 })
	object:place(v2, v5, 2, 420, v.centerLine, { z = 5 })

	for _, v6 in { -1, 1 } do
		if object2:NextNumber() < 0.45 then
			car(object, object2, v2 + object2:NextNumber(0.15, 0.85) * 512, v3 + v6 * 30 / 2, true)
		end

		if object2:NextNumber() < 0.45 then
			car(object, object2, v2 + v6 * 30 / 2, v3 + object2:NextNumber(0.15, 0.85) * 512, false)
		end
	end

	for _, v6 in StreetBelow.lampSpots(p, p2) do
		lamp(object, v6[1], v6[2])
	end

	local blockArea, v6, v7 = StreetBelow.blockArea(p, p2)
	local v8 = math.floor(v7 * object2:NextNumber(0.38, 0.62) - 7)

	for i = 0, 1 do
		local v9

		if i == 0 then
			v9 = blockArea
		else
			v9 = blockArea + v8 + 14
		end

		local v10

		if i == 0 then
			v10 = v8
		else
			v10 = v7 - v8 - 14
		end

		if object2:NextNumber() < 0.6 then
			local v11 = math.floor(v7 * object2:NextNumber(0.38, 0.62) - 7)
			building(object, object2, v9 + v10 / 2, v6 + v11 / 2, v10, v11)
			local v12 = v7 - v11 - 14
			building(object, object2, v9 + v10 / 2, v6 + v11 + 14 + v12 / 2, v10, v12)
		else
			building(object, object2, v9 + v10 / 2, v6 + v7 / 2, v10, v7)
		end
	end
end

return StreetBelow