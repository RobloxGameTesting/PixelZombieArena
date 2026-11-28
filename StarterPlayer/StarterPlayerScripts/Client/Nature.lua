local Fx = require(script.Parent.Fx)
local Shapes = require(script.Parent.Shapes)

local outline = Shapes.OUTLINE

local v = {
	trunk = Color3.fromRGB(108, 80, 54),
	trunkDark = Color3.fromRGB(80, 58, 38),
	leafDark = Color3.fromRGB(58, 102, 52),
	leaf = Color3.fromRGB(76, 128, 62),
	leafLight = Color3.fromRGB(100, 154, 76),
	leafShine = Color3.fromRGB(132, 182, 94),
	grass = { Color3.fromRGB(96, 136, 66), Color3.fromRGB(112, 150, 74), Color3.fromRGB(84, 120, 58) },
	blade = Color3.fromRGB(120, 166, 82)
}

local v2 = {
	{ -46, -86, 46, -56, v.leafDark, 9 },
	{ -50, -130, 50, -80, v.leaf, 12 },
	{ -32, -152, 34, -118, v.leafLight, 10 }
}

local v3 = {
	{ -38, -122, -24, -114 },
	{ 16, -100, 30, -93 },
	{ -20, -146, -8, -139 }
}
local Nature = {}

function Nature.tree(p, p2: number, p3: number, p4: number)
	local baseY = p3 + p4 / 2
	Fx.shadow(p.Structures, p2 + 12, baseY - 10, 96, 36, { alpha = 0.28, z = 1 })
	local group = Shapes.group(p.Players, p2, baseY, Shapes.depth(baseY))
	Shapes.box(group, -14, -4, 14, 0, v.trunkDark, { z = 1 })
	Shapes.box(group, -7, -64, 7, -2, v.trunk, { z = 2, stroke = outline, strokeThickness = 1.5 })
	Shapes.box(group, 2, -62, 7, -2, v.trunkDark, { z = 3 })
	local frames = {}
	local uiStrokes = {}

	for k, v4 in v2 do
		local box = Shapes.box(group, v4[1], v4[2], v4[3], v4[4], v4[5], {
			z = 3 + k,
			corner = v4[6],
			stroke = outline,
			strokeThickness = 1.5
		})

		table.insert(frames, box)
		table.insert(uiStrokes, box:FindFirstChildOfClass("UIStroke"))
	end

	for _, v4 in v3 do
		table.insert(frames, Shapes.box(group, v4[1], v4[2], v4[3], v4[4], v.leafShine, {
			z = 10,
			corner = 3
		}))
	end

	return {
		frames = frames,
		strokes = uiStrokes,
		x = p2,
		y = baseY - 108,
		radiusX = 60,
		radiusY = 50,
		baseY = baseY,
		fade = 0
	}
end

function Nature.fade(items, p: number, p2: number, p3: number)
	for _, item in items do
		local v4 = (p2 - item.x) / item.radiusX
		local v5 = (p3 - item.y) / item.radiusY
		local v6 = v4 * v4 + v5 * v5 < 1.4 and p3 < item.baseY + 10 and 0.55 or 0

		if item.fade == v6 then
			continue
		end

		item.fade += math.clamp(v6 - item.fade, p * -6, p * 6)

		for _, v7 in item.frames or {} do
			v7.BackgroundTransparency = item.fade
		end

		for _, v7 in item.strokes or {} do
			v7.Transparency = item.fade
		end

		for _, v7 in item.images or {} do
			v7.ImageTransparency = item.fade
		end
	end
end

function Nature.grass(p, p2: number, p3: number, p4: number)
	local random = Random.new((math.floor(p2 * 13 + p3 * 7)))
	local group = Shapes.group(p, p2, p3, 1)

	for _ = 1, p4 < 40 and 2 or 4 do
		local v4 = p4 * random:NextNumber(0.6, 1)
		Shapes.circle(
			group,
			random:NextNumber(-0.4, 0.4) * p4,
			random:NextNumber(-0.25, 0.25) * p4,
			v4,
			v4 * 0.55,
			v.grass[random:NextInteger(1, #v.grass)],
			{ z = 1, transparency = 0.15 }
		)
	end

	for _ = 1, math.clamp(math.floor(p4 / 6), 3, 9) do
		local v4 = random:NextNumber(-0.6, 0.6) * p4
		local v5 = random:NextNumber(-0.35, 0.35) * p4

		for i = -1, 1 do
			Shapes.rect(group, v4 + i * 4, v5 - 4, 3, random:NextInteger(7, 13), v.blade, { z = 2 })
		end
	end
end

return Nature