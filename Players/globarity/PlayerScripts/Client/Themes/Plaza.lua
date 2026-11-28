local v = {
	ground = Color3.fromRGB(148, 128, 102),
	blots = { Color3.fromRGB(136, 116, 92), Color3.fromRGB(158, 138, 110) },
	pebbles = { Color3.fromRGB(120, 108, 92), Color3.fromRGB(172, 158, 136), Color3.fromRGB(132, 118, 98) }
}

local Plaza = {
	chunkSize = 512,
	loadMargin = 0,
	background = v.ground,
	poster = { x = 0, y = 0 }
}

local function pick(object, list) -- 2 equivalent calls inferred from this helper
	return list[object:NextInteger(1, #list)]
end

function Plaza.decorate(object, p: number, p2: number, object2)
	local v2 = p * 512
	local v3 = p2 * 512

	for _ = 1, 3 do
		local integer = object2:NextInteger(90, 180)
		object:place(
			v2 + object2:NextNumber() * 512,
			v3 + object2:NextNumber() * 512,
			integer,
			integer * object2:NextNumber(0.5, 0.8),
			pick(object2, v.blots), -- inferred equivalent call
			{ z = 1, round = true, transparency = 0.55 }
		)
	end

	for _ = 1, 14 do
		local integer = object2:NextInteger(3, 6)
		object:place(
			v2 + object2:NextNumber() * 512,
			v3 + object2:NextNumber() * 512,
			integer,
			integer - object2:NextInteger(0, 2),
			pick(object2, v.pebbles), -- inferred equivalent call
			{ z = 2, transparency = 0.2 }
		)
	end
end

return Plaza