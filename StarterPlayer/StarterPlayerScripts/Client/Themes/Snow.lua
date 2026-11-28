local v = {
	snow = Color3.fromRGB(226, 233, 241),
	drift = Color3.fromRGB(244, 247, 251),
	driftShadow = Color3.fromRGB(205, 214, 228),
	trail = Color3.fromRGB(208, 215, 226),
	rut = Color3.fromRGB(186, 194, 208),
	footprint = Color3.fromRGB(194, 203, 218),
	pine = { Color3.fromRGB(46, 92, 72), Color3.fromRGB(38, 80, 64) },
	pineLight = Color3.fromRGB(64, 116, 90),
	snowCap = Color3.fromRGB(238, 243, 248),
	shadow = Color3.fromRGB(150, 162, 182),
	rock = Color3.fromRGB(120, 124, 132),
	ice = Color3.fromRGB(175, 208, 232),
	iceRim = Color3.fromRGB(235, 245, 252),
	roof = Color3.fromRGB(104, 72, 56),
	roofRidge = Color3.fromRGB(84, 58, 46),
	chimney = Color3.fromRGB(80, 70, 66),
	fence = Color3.fromRGB(120, 88, 62),
	snowman = Color3.fromRGB(246, 248, 252),
	snowmanRim = Color3.fromRGB(200, 208, 222),
	scarf = Color3.fromRGB(200, 50, 50),
	carrot = Color3.fromRGB(240, 130, 40),
	coal = Color3.fromRGB(40, 40, 44)
}

local Snow = {
	chunkSize = 512,
	loadMargin = 62,
	background = v.snow,
	poster = { x = 300, y = 280 }
}

local function trailDistance(p: number) -- 2 equivalent calls inferred from this helper
	local v2 = p % 1024
	return (math.min(v2, 1024 - v2))
end

local function isNearTrail(p: number, p2: number, p3: number): boolean -- 1 equivalent call inferred from this helper
	local v2 = p3 + 46
	return trailDistance(p) < v2 or trailDistance(p2) < v2 -- inferred equivalent call
end

local function findSpot(object, p: number, p2: number, p3: number)
	for _ = 1, 8 do
		local v2 = p + object:NextNumber() * 512
		local v3 = p2 + object:NextNumber() * 512

		if not isNearTrail(v2, v3, p3) then -- inferred equivalent call
			return v2, v3
		end
	end

	return nil, nil
end

local function pick(object, pine) -- 1 equivalent call inferred from this helper
	return pine[object:NextInteger(1, #pine)]
end

local function drawTrail(object, p: number, p2: number, flag: boolean)
	local v2

	if flag then
		v2 = p
	else
		v2 = p2
	end

	if flag then
		p = p2
	end

	local v3 = p + 256

	local function place(p3: number, p4: number, color: Color3, p5) -- 3 equivalent calls inferred from this helper
		if flag then
			object:place(v2 + p3, v3, p4, 514, color, p5)
		else
			object:place(v3, v2 + p3, 514, p4, color, p5)
		end
	end
	place(0, 92, v.trail, { z = 1 }) -- inferred equivalent call
	place(-18, 4, v.rut, { z = 2, transparency = 0.2 }) -- inferred equivalent call
	place(18, 4, v.rut, { z = 2, transparency = 0.2 }) -- inferred equivalent call
end

local function drift(object, object2, p: number, p2: number)
	local spot, v2 = findSpot(object2, p, p2, 0)

	if not (spot and v2) then
		return
	end

	local integer = object2:NextInteger(90, 170)
	local integer2 = object2:NextInteger(40, 80)
	local integer3 = object2:NextInteger(-20, 20)
	object:place(spot + 4, v2 + 8, integer, integer2, v.driftShadow, {
		z = 3,
		round = true,
		rotation = integer3,
		transparency = 0.45
	})

	object:place(spot, v2, integer, integer2, v.drift, {
		z = 4,
		round = true,
		rotation = integer3,
		transparency = 0.1
	})
end

local function footprints(object, object2, p: number, p2: number)
	local spot, v2 = findSpot(object2, p, p2, 20)

	if not (spot and v2) then
		return
	end

	local v3 = object2:NextNumber() * 3.141592653589793 * 2
	local v4 = math.cos(v3)
	local v5 = math.sin(v3)

	for i = 0, object2:NextInteger(6, 11) do
		local v6 = i % 2 == 0 and 5 or -5
		object:place(spot + v4 * i * 18 - v5 * v6, v2 + v5 * i * 18 + v4 * v6, 9, 6, v.footprint, {
			z = 5,
			round = true,
			rotation = math.deg(v3)
		})
	end
end

local function pine(object, object2, p: number, p2: number, p3: number)
	local v2 = p3 * 2
	object:place(p + p3 * 0.35, p2 + p3 * 0.45, v2 * 1.15, v2 * 0.75, v.shadow, {
		z = 6,
		round = true,
		transparency = 0.55
	})

	object:place(p, p2, v2, v2, pick(object2, v.pine), { z = 7, round = true }) -- inferred equivalent call
	object:place(p - p3 * 0.2, p2 - p3 * 0.2, v2 * 0.6, v2 * 0.6, v.pineLight, {
		z = 8,
		round = true
	})
	object:place(p - p3 * 0.35, p2 - p3 * 0.4, v2 * 0.4, v2 * 0.35, v.snowCap, {
		z = 9,
		round = true
	})
end

local function pineCluster(p, object, p2: number, p3: number)
	local spot, v2 = findSpot(object, p2, p3, 40)

	if spot and v2 then
		for _ = 1, object:NextInteger(2, 4) do
			pine(
				p,
				object,
				spot + object:NextInteger(-45, 45),
				v2 + object:NextInteger(-40, 40),
				object:NextInteger(20, 32)
			)
		end
	end
end

local function rock(object, object2, p: number, p2: number)
	local spot, v2 = findSpot(object2, p, p2, 0)

	if not (spot and v2) then
		return
	end

	local integer = object2:NextInteger(16, 30)
	local integer2 = object2:NextInteger(12, 22)
	object:place(spot, v2, integer, integer2, v.rock, { z = 6, round = true })
	object:place(spot - 2, v2 - integer2 * 0.2, integer * 0.7, integer2 * 0.5, v.snowCap, {
		z = 7,
		round = true
	})
end

local function cabin(object, object2, p: number, p2: number)
	local spot, v2 = findSpot(object2, p, p2, 70)

	if spot and v2 then
		object:placeGroup(spot, v2, (object2:NextNumber() - 0.5) * 0.4, {
			{
				x = 10,
				y = 12,
				w = 124,
				h = 90,
				color = v.shadow,
				options = { z = 6, corner = 6, transparency = 0.5 }
			},
			{
				x = 0,
				y = 0,
				w = 124,
				h = 90,
				color = v.roof,
				options = { z = 7, corner = 4 }
			},
			{
				x = 0,
				y = 0,
				w = 114,
				h = 80,
				color = v.snowCap,
				options = { z = 8, corner = 8 }
			},
			{
				x = 0,
				y = 0,
				w = 118,
				h = 5,
				color = v.roofRidge,
				options = { z = 9 }
			},
			{
				x = 34,
				y = -22,
				w = 16,
				h = 16,
				color = v.chimney,
				options = { z = 10, corner = 2 }
			},
			{
				x = 34,
				y = -24,
				w = 12,
				h = 8,
				color = v.snowCap,
				options = { z = 11, corner = 3 }
			}
		})
	end
end

local function pond(object, object2, p: number, p2: number)
	local spot, v2 = findSpot(object2, p, p2, 70)

	if not (spot and v2) then
		return
	end

	local integer = object2:NextInteger(120, 180)
	local integer2 = object2:NextInteger(70, 110)
	object:place(spot, v2, integer, integer2, v.ice, {
		z = 5,
		round = true,
		rotation = object2:NextInteger(-25, 25),
		stroke = v.iceRim,
		strokeThickness = 4
	})

	for _ = 1, 3 do
		object:place(
			spot + object2:NextInteger(-integer // 4, integer // 4),
			v2 + object2:NextInteger(-integer2 // 4, integer2 // 4),
			object2:NextInteger(18, 40),
			2,
			v.iceRim,
			{ z = 6, rotation = object2:NextInteger(0, 180), transparency = 0.2 }
		)
	end
end

local function fence(object, object2, p: number, p2: number)
	local spot, v2 = findSpot(object2, p, p2, 60)

	if not (spot and v2) then
		return
	end

	local integer = object2:NextInteger(5, 8)

	local v3 = (integer - 1) * 26
	local v4 = {
		{
			x = 0,
			y = -3,
			w = v3,
			h = 3,
			color = v.fence,
			options = { z = 6 }
		},
		{
			x = 0,
			y = 3,
			w = v3,
			h = 3,
			color = v.fence,
			options = { z = 6 }
		}
	}

	for i = 0, integer - 1 do
		local v5 = -v3 / 2 + i * 26
		table.insert(v4, {
			x = v5,
			y = 0,
			w = 7,
			h = 12,
			color = v.fence,
			options = { z = 7, corner = 1 }
		})
		table.insert(v4, {
			x = v5,
			y = -4,
			w = 7,
			h = 4,
			color = v.snowCap,
			options = { z = 8, corner = 1 }
		})
	end

	object:placeGroup(
		spot,
		v2,
		(object2:NextNumber() < 0.5 and 0 or 1.5707963267948966) + (object2:NextNumber() - 0.5) * 0.3,
		v4
	)
end

local function snowman(object, object2, p: number, p2: number)
	local spot, v2 = findSpot(object2, p, p2, 30)

	if not (spot and v2) then
		return
	end

	local function ball(p3: number, p4: number, p5: number, p6: number) -- 3 equivalent calls inferred from this helper
		object:place(spot, v2 + p3, p4, p5, v.snowman, {
			z = p6,
			round = true,
			stroke = v.snowmanRim,
			strokeThickness = 2
		})
	end
	object:place(spot + 6, v2 + 14, 40, 16, v.shadow, { z = 6, round = true, transparency = 0.5 })
	ball(6, 30, 28, 7) -- inferred equivalent call
	ball(-13, 22, 20, 8) -- inferred equivalent call
	ball(-28, 16, 15, 9) -- inferred equivalent call
	object:place(spot, v2 - 21, 18, 4, v.scarf, { z = 10, corner = 2 })
	object:place(spot - 3, v2 - 30, 3, 3, v.coal, { z = 10 })
	object:place(spot + 3, v2 - 30, 3, 3, v.coal, { z = 10 })
	object:place(spot + 7, v2 - 27, 8, 3, v.carrot, { z = 10, corner = 1, rotation = 10 })
end

function Snow.decorate(p, p2: number, p3: number, object)
	local v2 = p2 * 512
	local v3 = p3 * 512

	if v2 % 1024 == 0 then
		drawTrail(p, v2, v3, true)
	end

	if v3 % 1024 == 0 then
		drawTrail(p, v2, v3, false)
	end

	drift(p, object, v2, v3)
	drift(p, object, v2, v3)

	if object:NextNumber() < 0.4 then
		footprints(p, object, v2, v3)
	end

	pineCluster(p, object, v2, v3)

	if object:NextNumber() < 0.5 then
		pineCluster(p, object, v2, v3)
	end

	rock(p, object, v2, v3)
	rock(p, object, v2, v3)

	local number = object:NextNumber()

	if number < 0.28 then
		cabin(p, object, v2, v3)
	elseif number < 0.46 then
		pond(p, object, v2, v3)
	elseif number < 0.7 then
		fence(p, object, v2, v3)
	elseif number < 0.82 then
		snowman(p, object, v2, v3)
	end
end

return Snow