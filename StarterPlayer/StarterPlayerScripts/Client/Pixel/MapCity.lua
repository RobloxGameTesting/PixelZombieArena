local v = { day = "101737206036031", nightLights = "102602370803047", size = 460 }

local v2 = { day = "129479519549972", nightLights = "74699098478802" }

local MapCity = {}
MapCity.__index = MapCity

function MapCity.available(): boolean
	return v.day ~= ""
end

local function outside(data, p, p2: number, p3: string)
	local sprites = data.sprites
	local size = v.size
	local v3 = math.round(data.size / sprites.unit)
	local v4 = data.cols * v3
	local v5 = data.rows * v3
	local v6 = 2 * size
	local cityOutside = sprites:holder(p, p2)
	cityOutside.Name = "CityOutside"
	cityOutside.Position = UDim2.fromScale(sprites:snap(data.left), sprites:snap(data.top))

	for _, v7 in {
		{
			-v6,
			-v6,
			v4 + v6 * 2,
			v6
		},
		{
			-v6,
			v5,
			v4 + v6 * 2,
			v6
		},
		{
			-v6,
			0,
			v6,
			v5
		},
		{ v4, 0, v6, v5 }
	} do
		local strip = Instance.new("Frame")
		strip.Name = "Strip"
		strip.BackgroundTransparency = 1
		strip.ClipsDescendants = true
		strip.Position = UDim2.fromOffset(v7[1], v7[2])
		strip.Size = UDim2.fromOffset(v7[3], v7[4])
		strip.Parent = cityOutside
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
		imageLabel.Image = `rbxassetid://{p3}`
		imageLabel.ScaleType = Enum.ScaleType.Tile
		imageLabel.TileSize = UDim2.fromOffset(size, size)
		imageLabel.Size = UDim2.fromOffset(v4 + v6 * 2, v5 + v6 * 2)
		imageLabel.Position = UDim2.fromOffset(-v6 - v7[1], -v6 - v7[2])
		imageLabel.Parent = strip
	end

	return cityOutside
end

function MapCity.new(p, p2)
	local object = setmetatable({}, MapCity)
	local v3 = if p2 then v2 else v
	object.ground = outside(p, p2 or p.layers.Ground, 1, v3.day)

	if p.night and v3.nightLights ~= "" then
		object.lights = outside(p, p2 or p.layers.Night, 2, v3.nightLights)
	end

	return object
end

function MapCity.update(_, _: number, _: number, _: number) end

return MapCity