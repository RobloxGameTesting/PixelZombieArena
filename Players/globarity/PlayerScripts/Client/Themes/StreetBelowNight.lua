local StreetBelow = require(script.Parent.StreetBelow)

local color = Color3.fromRGB(255, 214, 140)
local color2 = Color3.fromRGB(255, 226, 150)

local object = setmetatable({
	night = { color = Color3.fromRGB(8, 12, 36), transparency = 0.68 }
}, { __index = StreetBelow })

function object.decorate(object2, p: number, p2: number, object3)
	StreetBelow.decorate(object2, p, p2, object3)

	for _, v in StreetBelow.lampSpots(p, p2) do
		object2:place(v[1], v[2], 54, 54, color, { z = 7, round = true, transparency = 0.55 })
		object2:place(v[1], v[2], 8, 8, color, { z = 8, round = true })
	end

	local blockArea, v, v2 = StreetBelow.blockArea(p, p2)

	for _ = 1, object3:NextInteger(5, 9) do
		local integer = object3:NextInteger(7, 12)
		object2:place(
			blockArea + object3:NextNumber() * v2,
			v + object3:NextNumber() * v2,
			integer,
			math.floor(integer * 0.7),
			color2,
			{ z = 4, transparency = object3:NextNumber(0, 0.2) }
		)
	end
end

return object