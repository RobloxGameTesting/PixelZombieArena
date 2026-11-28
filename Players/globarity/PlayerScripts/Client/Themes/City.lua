local v = {
	ground = Color3.fromRGB(76, 80, 74),
	road = Color3.fromRGB(52, 54, 58),
	roadPatch = Color3.fromRGB(62, 63, 66),
	roadPatchDark = Color3.fromRGB(44, 45, 48),
	pothole = Color3.fromRGB(32, 32, 34),
	potholeRim = Color3.fromRGB(70, 70, 72),
	skid = Color3.fromRGB(34, 34, 36),
	curb = Color3.fromRGB(132, 130, 122),
	sidewalk = Color3.fromRGB(116, 114, 106),
	sidewalkEdge = Color3.fromRGB(84, 82, 76),
	tileJoint = Color3.fromRGB(96, 94, 88),
	dash = Color3.fromRGB(206, 176, 70),
	edgeLine = Color3.fromRGB(214, 214, 206),
	zebra = Color3.fromRGB(222, 222, 214),
	crack = Color3.fromRGB(56, 59, 55),
	stain = Color3.fromRGB(44, 46, 44),
	grass = { Color3.fromRGB(84, 122, 62), Color3.fromRGB(100, 142, 72) },
	debris = { Color3.fromRGB(104, 100, 92), Color3.fromRGB(90, 84, 78) },
	cars = {
		Color3.fromRGB(146, 64, 58),
		Color3.fromRGB(64, 94, 134),
		Color3.fromRGB(178, 178, 168),
		Color3.fromRGB(190, 160, 64)
	},
	window = Color3.fromRGB(44, 58, 72),
	tire = Color3.fromRGB(28, 28, 30),
	rust = Color3.fromRGB(112, 72, 46),
	barrel = Color3.fromRGB(172, 84, 44),
	barrelRim = Color3.fromRGB(98, 50, 28),
	barrelTop = Color3.fromRGB(140, 68, 36),
	crate = Color3.fromRGB(142, 104, 64),
	crateLine = Color3.fromRGB(104, 74, 44),
	manhole = Color3.fromRGB(64, 64, 66),
	manholeRim = Color3.fromRGB(90, 90, 92),
	drain = Color3.fromRGB(30, 31, 33),
	drainFrame = Color3.fromRGB(96, 96, 94),
	shadow = Color3.new(0, 0, 0)
}

local City = {
	chunkSize = 512,
	loadMargin = 138,
	background = v.ground,
	poster = { x = 170, y = 150 },
	sidewalkOuter = 122
}

local v2 = 1024

local function roadDistance(p: number) -- 8 equivalent calls inferred from this helper
	local v3 = p % v2
	return (math.min(v3, v2 - v3))
end

local function isNearRoad(p: number, p2: number, p3: number): boolean -- 1 equivalent call inferred from this helper
	local v3 = p3 + 122
	return roadDistance(p) < v3 or roadDistance(p2) < v3 -- inferred equivalent call
end

local function findSpot(object, p: number, p2: number, p3: number)
	for _ = 1, 8 do
		local v3 = p + object:NextNumber() * 512
		local v4 = p2 + object:NextNumber() * 512

		if not isNearRoad(v3, v4, p3) then -- inferred equivalent call
			return v3, v4
		end
	end

	return nil, nil
end

local function pick(object, list) -- 3 equivalent calls inferred from this helper
	return list[object:NextInteger(1, #list)]
end

local function drawRoad(object, object2, p: number, p2: number, flag: boolean)
	local v3

	if flag then
		v3 = p
	else
		v3 = p2
	end

	if flag then
		p = p2
	end

	local v4 = p + 256

	local function place(p3: number, p4: number, p5: number, p6: number, p7, p8) -- 20 equivalent calls inferred from this helper
		if flag then
			object:place(v3 + p3, p4, p5, p6, p7, p8)
		else
			object:place(p4, v3 + p3, p6, p5, p7, p8)
		end
	end

	local function nearCrossing(p3: number, p4: number): boolean
		local v5 = p3 % v2
		return math.min(v5, v2 - v5) < p4
	end

	for _, v5 in { -1, 1 } do
		place(v5 * 100, v4, 44, 514, v.sidewalk, { z = 1 }) -- inferred equivalent call
		place(v5 * 121, v4, 2, 514, v.sidewalkEdge, { z = 2 }) -- inferred equivalent call

		for i = p + 22, p + 512, 44 do
			place(v5 * 100, i, 44, 2, v.tileJoint, { z = 2 }) -- inferred equivalent call
		end

		place(v5 * 100, v4, 2, 514, v.tileJoint, { z = 2, transparency = 0.5 }) -- inferred equivalent call
	end

	place(-74, v4, 8, 514, v.curb, { z = 3 }) -- inferred equivalent call
	place(74, v4, 8, 514, v.curb, { z = 3 }) -- inferred equivalent call
	place(0, v4, 140, 514, v.road, { z = 4 }) -- inferred equivalent call

	for i = p + 32, p + 512, 64 do
		if not (roadDistance(i) < 136) then -- inferred equivalent call
			place(0, i, 5, 28, v.dash, { z = 6, transparency = 0.15 }) -- inferred equivalent call
		end
	end

	local v5

	if p % v2 == 0 then
		v5 = p + 136
	else
		v5 = p
	end

	local v6

	if (p + 512) % v2 == 0 then
		v6 = p + 512 - 136
	else
		v6 = p + 512
	end

	if v5 < v6 then
		for _, v7 in { -1, 1 } do
			place(v7 * 61, (v5 + v6) / 2, 2, v6 - v5 + 1, v.edgeLine, { z = 6, transparency = 0.55 }) -- inferred equivalent call
		end
	end

	for _, v7 in { p, p + 512 } do
		if v7 % v2 ~= 0 then
			continue
		end

		local v8 = v7 + (v7 == p and 1 or -1) * 108

		for i = 0, 4 do
			local number = object2:NextNumber()

			place(i * 11 * 2 + -44, v8, 11, 40 - number * 8, v.zebra, { -- inferred equivalent call
				z = 6,
				transparency = 0.25 + number * 0.35
			})
		end
	end

	for _ = 1, object2:NextInteger(1, 2) do
		local v7 = p + object2:NextNumber() * 512

		if roadDistance(v7) < 98 then -- inferred equivalent call
			continue
		end

		local v8

		if object2:NextNumber() < 0.5 then
			v8 = v.roadPatch
		else
			v8 = v.roadPatchDark
		end

		place(object2:NextNumber(-40, 40), v7, object2:NextInteger(30, 60), object2:NextInteger(40, 90), v8, { -- inferred equivalent call
			z = 5,
			transparency = 0.25
		})
	end

	if object2:NextNumber() < 0.45 then
		local v7 = p + object2:NextNumber() * 512

		if not (roadDistance(v7) < 98) then -- inferred equivalent call
			local integer = object2:NextInteger(14, 24)
			local number = object2:NextNumber(-45, 45)
			place(number, v7, integer, math.floor(integer * 0.8), v.pothole, { -- inferred equivalent call
				z = 5,
				round = true,
				stroke = v.potholeRim,
				strokeThickness = 2
			})

			place(number + integer * 0.12, v7 + integer * 0.1, integer * 0.5, integer * 0.35, v.roadPatchDark, { -- inferred equivalent call
				z = 5,
				round = true
			})
		end
	end

	if object2:NextNumber() < 0.5 then
		local v7 = p + object2:NextNumber() * 512
		local number = object2:NextNumber(-30, 30)
		local integer = object2:NextInteger(70, 150)
		local v8 = 78 + integer / 2

		if not (roadDistance(v7) < v8) then -- inferred equivalent call
			for _, v9 in { -12, 12 } do
				place(number + v9, v7, 4, integer, v.skid, { z = 5, transparency = 0.55 }) -- inferred equivalent call
			end
		end
	end

	if object2:NextNumber() < 0.6 then
		local v7 = p + object2:NextNumber() * 512

		if not (roadDistance(v7) < 108) then -- inferred equivalent call
			local v8 = object2:NextNumber() < 0.5 and -1 or 1
			place(v8 * 62, v7, 14, 26, v.drainFrame, { z = 7, outline = true }) -- inferred equivalent call
			place(v8 * 62, v7, 10, 22, v.drain, { z = 7 }) -- inferred equivalent call

			for i = -1, 1 do
				place(v8 * 62, v7 + i * 6, 10, 2, v.drainFrame, { z = 7 }) -- inferred equivalent call
			end
		end
	end

	if object2:NextNumber() < 0.3 then
		local v7 = p + object2:NextNumber() * 512

		if roadDistance(v7) > 100 then -- inferred equivalent call
			local v8 = object2:NextNumber() * 60 - 30
			place(v8, v7, 26, 26, v.manhole, { -- inferred equivalent call
				z = 7,
				round = true,
				stroke = v.manholeRim,
				strokeThickness = 3
			})

			place(v8, v7, 14, 14, v.manhole, { -- inferred equivalent call
				z = 7,
				round = true,
				stroke = v.manholeRim,
				strokeThickness = 1
			})

			for _, v9 in { -6, 6 } do
				place(v8 + v9, v7 - 2, 3, 3, v.drain, { z = 7, round = true }) -- inferred equivalent call
			end
		end
	end
end

local function crack(object, object2, p: number, p2: number)
	local spot, v3 = findSpot(object2, p, p2, 10)

	if not (spot and v3) then
		return
	end

	local v4 = object2:NextNumber() < 0.5 and -1 or 1
	local v5 = object2:NextNumber() < 0.5 and -1 or 1
	local v6 = object2:NextNumber() < 0.5

	for _ = 1, object2:NextInteger(5, 8) do
		local integer = object2:NextInteger(6, 16)

		if v6 then
			object:place(spot + v4 * integer / 2, v3, integer + 2, 2, v.crack, { z = 4 })
			spot += v4 * integer
		else
			object:place(spot, v3 + v5 * integer / 2, 2, integer + 2, v.crack, { z = 4 })
			v3 += v5 * integer
		end

		v6 = not v6
	end
end

local function stain(object, object2, p: number, p2: number)
	local spot, v3 = findSpot(object2, p, p2, 48)

	if not (spot and v3) then
		return
	end

	local integer = object2:NextInteger(40, 90)
	local integer2 = object2:NextInteger(24, 50)
	local stain2 = v.stain
	local v4 = { z = 3, round = true, transparency = 0.35 }
	local number = object2:NextNumber(-0.12, 0.12)

	object:place(spot, v3, integer, integer2, stain2, v4)
	object:place(spot + integer * (0.32 + number), v3 + integer2 * 0.18, integer * 0.5, integer2 * 0.62, stain2, v4)
end

local function grassTuft(object, object2, p: number, p2: number)
	local spot, v3 = findSpot(object2, p, p2, 8)

	if not (spot and v3) then
		return
	end

	local v4 = pick(object2, v.grass) -- inferred equivalent call

	for i = -1, 1 do
		local integer = object2:NextInteger(6, 12)
		object:place(spot + i * 4, v3 - integer / 2, 3, integer, v4, { z = 5 })
	end
end

local function debris(object, object2, p: number, p2: number)
	local spot, v3 = findSpot(object2, p, p2, 8)

	if not (spot and v3) then
		return
	end

	local integer = object2:NextInteger(5, 11)
	object:place(spot, v3, integer, math.max(3, integer - object2:NextInteger(0, 4)), pick(object2, v.debris), { -- inferred equivalent call
		z = 5
	})
end

local function car(object, object2, p: number, p2: number)
	local spot, v3 = findSpot(object2, p, p2, 50)

	if not (spot and v3) then
		return
	end

	local color = pick(object2, v.cars) -- inferred equivalent call
	local lerped = color:Lerp(Color3.new(0, 0, 0), 0.2)

	local options = { z = 6, outline = true }
	local options2 = { z = 9, outline = true }
	object:placeGroup(spot, v3, object2:NextNumber() < 0.5 and 0 or 1.5707963267948966, {
		{
			x = 5,
			y = 7,
			w = 98,
			h = 50,
			color = v.shadow,
			options = { z = 5, transparency = 0.6 }
		},
		{
			x = -28,
			y = -24,
			w = 18,
			h = 7,
			color = v.tire,
			options = options
		},
		{
			x = 28,
			y = -24,
			w = 18,
			h = 7,
			color = v.tire,
			options = options
		},
		{
			x = -28,
			y = 24,
			w = 18,
			h = 7,
			color = v.tire,
			options = options
		},
		{
			x = 28,
			y = 24,
			w = 18,
			h = 7,
			color = v.tire,
			options = options
		},
		{
			x = 0,
			y = 0,
			w = 94,
			h = 44,
			color = color,
			options = { z = 7, corner = 9, outline = true }
		},
		{
			x = -4,
			y = 0,
			w = 44,
			h = 34,
			color = lerped,
			options = { z = 8, corner = 6, outline = true }
		},
		{
			x = 24,
			y = 0,
			w = 10,
			h = 32,
			color = v.window,
			options = options2
		},
		{
			x = -31,
			y = 0,
			w = 8,
			h = 30,
			color = v.window,
			options = options2
		},
		{
			x = object2:NextInteger(-30, 30),
			y = object2:NextInteger(-14, 14),
			w = 12,
			h = 8,
			color = v.rust,
			options = { z = 9, transparency = 0.2 }
		}
	})
end

local function barrels(object, object2, p: number, p2: number)
	local spot, v3 = findSpot(object2, p, p2, 30)

	if not (spot and v3) then
		return
	end

	local v4 = {}

	for _ = 1, object2:NextInteger(1, 3) do
		table.insert(v4, {
			x = spot + object2:NextInteger(-22, 22),
			y = v3 + object2:NextInteger(-22, 22)
		})
	end

	table.sort(v4, function(a, b): boolean
		return a.y < b.y
	end)

	for k, v5 in v4 do
		local v6 = 6 + k * 2
		object:place(v5.x + 4, v5.y + 4, 22, 26, v.shadow, { z = 5, transparency = 0.6 })
		object:place(v5.x, v5.y, 20, 22, v.barrel, { z = v6, outline = true })

		for _, v7 in { -4, 5 } do
			object:place(v5.x, v5.y + v7, 20, 2, v.barrelRim, { z = v6 })
		end

		object:place(v5.x, v5.y - 12, 20, 10, v.barrelTop, {
			z = v6 + 1,
			round = true,
			outline = true
		})
	end
end

local function crate(object, object2, p: number, p2: number)
	local spot, v3 = findSpot(object2, p, p2, 30)

	if not (spot and v3) then
		return
	end

	object:place(spot + 4, v3 + 5, 32, 32, v.shadow, { z = 6, transparency = 0.6 })
	object:place(spot, v3 + 4, 30, 22, v.crate, { z = 7, outline = true })
	object:place(spot, v3 - 13, 30, 12, v.crate:Lerp(Color3.new(1, 1, 1), 0.18), {
		z = 7,
		outline = true
	})

	for _, v4 in { -3, 4 } do
		object:place(spot, v3 + 4 + v4, 26, 2, v.crateLine, { z = 8 })
	end

	for _, v4 in { -1, 1 } do
		object:place(spot + v4 * 12, v3 + 4, 3, 20, v.crateLine, { z = 8 })
	end
end

function City.decorate(p, p2: number, p3: number, object)
	local v3 = p2 * 512
	local v4 = p3 * 512
	v2 = p.theme.roadSpacing or 1024

	if v3 % v2 == 0 then
		drawRoad(p, object, v3, v4, true)
	end

	if v4 % v2 == 0 then
		drawRoad(p, object, v3, v4, false)
	end

	crack(p, object, v3, v4)
	crack(p, object, v3, v4)

	if object:NextNumber() < 0.7 then
		stain(p, object, v3, v4)
	end

	grassTuft(p, object, v3, v4)
	grassTuft(p, object, v3, v4)
	grassTuft(p, object, v3, v4)

	debris(p, object, v3, v4)
	debris(p, object, v3, v4)
	debris(p, object, v3, v4)
	debris(p, object, v3, v4)

	local number = object:NextNumber()

	if p.theme.props == false then
		return
	end

	if number < 0.35 then
		car(p, object, v3, v4)
	elseif number < 0.7 then
		barrels(p, object, v3, v4)
	else
		crate(p, object, v3, v4)
	end
end

return City