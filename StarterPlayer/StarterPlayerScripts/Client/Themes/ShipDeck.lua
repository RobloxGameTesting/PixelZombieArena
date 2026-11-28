local Sea = require(script.Parent.Sea)

local v = {
	floor = Color3.fromRGB(122, 136, 130),
	line = Color3.fromRGB(92, 104, 100),
	rail = Color3.fromRGB(226, 228, 222),
	railFace = Color3.fromRGB(150, 154, 150),
	railPost = Color3.fromRGB(158, 160, 155),
	plank = Color3.fromRGB(150, 112, 70),
	plankAlt = Color3.fromRGB(136, 100, 62),
	plankJoint = Color3.fromRGB(94, 68, 42),
	rope = Color3.fromRGB(216, 192, 140),
	post = Color3.fromRGB(116, 86, 54)
}

local ShipDeck = {
	chunkSize = Sea.chunkSize,
	loadMargin = Sea.loadMargin,
	background = Sea.background,
	poster = { x = 0, y = 0 }
}

local function rail(object, p: number, p2: number)
	local midpoint = (p + p2) / 2
	local v2 = p2 - p
	object:place(midpoint, -43, v2, 6, v.rail, { z = 15, outline = true })
	object:place(midpoint, -38, v2, 4, v.railFace, { z = 14, outline = true })

	for i = p + 20, p2, 40 do
		object:place(i, -43, 4, 8, v.railPost, { z = 16 })
	end
end

local function drawDeck(object)
	object:place(0, 327, 1400, 746, v.floor, { z = 10 })

	for i = -660, 699, 80 do
		object:place(i, 327, 2, 746, v.line, { z = 11, transparency = 0.35 })
	end

	for i = 34, 699, 80 do
		object:place(0, i, 1400, 2, v.line, { z = 11, transparency = 0.35 })
	end

	rail(object, -700, -165)
	rail(object, -85, 700)
end

local function drawPlank(object, object2)
	object:place(-125, -183, 80, 274, v.plank, { z = 18, outline = true })

	for i = 0, 18 do
		local v2 = (i + 0.5) * (274 / 19) + -137

		if object2:NextNumber() < 0.25 then
			object:place(-125, v2 + -183, 76, 491 / 38, v.plankAlt, { z = 19 })
		end

		if i > 0 then
			object:place(-125, v2 + -183 - 137 / 19, 76, 1.5, v.plankJoint, { z = 20 })
		end
	end

	for _, v2 in { -1, 1 } do
		local v3 = -125 + v2 * 37
		object:place(v3, -183, 3, 274, v.rope, { z = 21, outline = true })

		for i = -52, -320, -60 do
			object:place(v3, i, 7, 7, v.post, { z = 22, outline = true })
		end
	end
end

function ShipDeck.decorate(p, p2: number, p3: number, p4)
	Sea.decorate(p, p2, p3, p4)

	if p2 == 0 and p3 == 0 then
		drawDeck(p)
		drawPlank(p, p4)
	end
end

return ShipDeck