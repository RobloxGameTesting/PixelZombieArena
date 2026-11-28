local colors = {
	water = Color3.fromRGB(34, 132, 186),
	deep = Color3.fromRGB(24, 108, 164),
	shallow = Color3.fromRGB(62, 158, 206),
	wave = Color3.fromRGB(118, 196, 232),
	crest = Color3.fromRGB(236, 248, 255)
}

local Sea = {
	chunkSize = 256,
	loadMargin = 40,
	background = colors.water,
	poster = { x = 0, y = 0 },
	drift = Vector2.new(-10, 0),
	colors = colors
}

function Sea.decorator(data)
	return function(object, p: number, p2: number, object2)
		local v = p * 256
		local v2 = p2 * 256
		local function anywhere() -- 2 equivalent calls inferred from this helper
			return v + object2:NextNumber() * 256, v2 + object2:NextNumber() * 256
		end

		if object2:NextNumber() < 0.7 then
			local v3, v4 = anywhere() -- inferred equivalent call
			local integer = object2:NextInteger(120, 220)
			object:place(v3, v4, integer, math.floor(integer * object2:NextNumber(0.4, 0.6)), data.deep, {
				z = 1,
				round = true,
				transparency = 0.55
			})
		end

		if object2:NextNumber() < 0.5 then
			local v3, v4 = anywhere() -- inferred equivalent call
			local integer = object2:NextInteger(90, 160)
			object:place(v3, v4, integer, math.floor(integer * 0.45), data.shallow, {
				z = 2,
				round = true,
				transparency = 0.6
			})
		end

		for _ = 1, object2:NextInteger(5, 8) do
			object:place(
				v + object2:NextNumber() * 256,
				v2 + object2:NextNumber() * 256,
				object2:NextInteger(16, 38),
				3,
				data.wave,
				{ z = 3, corner = 2, transparency = object2:NextNumber(0.15, 0.45) }
			)
		end

		for _ = 1, object2:NextInteger(0, 2) do
			object:place(
				v + object2:NextNumber() * 256,
				v2 + object2:NextNumber() * 256,
				object2:NextInteger(6, 12),
				2,
				data.crest,
				{ z = 4, corner = 1, transparency = 0.2 }
			)
		end
	end
end

Sea.decorate = Sea.decorator(colors)

return Sea