local StreetBelow = require(script.Parent.StreetBelow)

local chunkSize = StreetBelow.chunkSize

local v = {
	haze = Color3.fromRGB(14, 18, 28),
	floor = Color3.fromRGB(134, 132, 124),
	alt = Color3.fromRGB(124, 122, 115),
	joint = Color3.fromRGB(106, 104, 98),
	lip = Color3.fromRGB(176, 172, 160),
	lipFace = Color3.fromRGB(112, 108, 100),
	pad = Color3.fromRGB(78, 80, 84),
	padLine = Color3.fromRGB(232, 232, 224)
}

local Rooftop = {
	chunkSize = chunkSize,
	loadMargin = StreetBelow.loadMargin,
	background = StreetBelow.background,
	poster = { x = 0, y = 0 }
}

local function drawRoof(object, object2)
	object:place(0, 327, 1400, 746, v.floor, { z = 10 })

	for i = -700, 620, 80 do
		for j = -46, 620, 80 do
			if object2:NextNumber() < 0.22 then
				object:place(i + 40, j + 40, 78, 78, v.alt, { z = 11 })
			end
		end
	end

	for i = -620, 699, 80 do
		object:place(i, 327, 2, 746, v.joint, { z = 12 })
	end

	for i = 34, 699, 80 do
		object:place(0, i, 1400, 2, v.joint, { z = 12 })
	end

	object:place(0, -42, 1400, 8, v.lip, { z = 15, outline = true })
	object:place(0, -35.5, 1400, 5, v.lipFace, { z = 14, outline = true })

	object:place(210, 96, 300, 300, v.pad, { z = 16, round = true, outline = true })
	object:place(210, 96, 276, 276, v.pad, {
		z = 17,
		round = true,
		stroke = v.padLine,
		strokeThickness = 5
	})

	for _, v2 in { -1, 1 } do
		object:place(210 + v2 * 30, 96, 16, 96, v.padLine, { z = 18 })
	end

	object:place(210, 96, 60, 16, v.padLine, { z = 18 })
end

function Rooftop.decorate(object, p: number, p2: number, p3)
	StreetBelow.decorate(object, p, p2, p3)

	if p == 0 and p2 == 0 then
		object:place(0, 0, 2800, 2800, v.haze, { z = 9, transparency = 0.42 })
		drawRoof(object, p3)
	end
end

return Rooftop