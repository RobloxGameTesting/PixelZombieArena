local PixelArt = require(script.Parent.Parent.PixelArt)
local Sprites = require(script.Parent.Sprites)

local v = {
	{ 1, 0 },
	{ -1, 0 },
	{ 0, 1 },
	{ 0, -1 }
}

local v2 = { Crates = true, Sandbags = true }

local v3 = { Ships = "MapShip", Subway = "MapSubway", [""] = "MapStreet" }

local v4 = {
	Ships = {
		["."] = { 118, 128, 136 },
		["="] = { 130, 96, 62 }
	},
	Subway = {
		["."] = { 120, 124, 130 },
		["="] = { 96, 104, 112 },
		["~"] = { 44, 40, 38 },
		["#"] = { 30, 34, 44 }
	},
	Lab = {
		["."] = { 196, 204, 210 },
		["#"] = { 34, 38, 50 }
	}
}

local v5 = { 24, 20, 37 }
local color = Color3.fromRGB(150, 110, 80)

local Map = {}
Map.__index = Map

local editables = {}

function Map.release()
	for _, v6 in editables do
		v6:Destroy()
	end

	table.clear(editables)
end

function Map.newEditable(vector2: Vector2, p: string)
	local editable, v6 = PixelArt.newEditable(vector2, "Bake")

	if editable then
		table.insert(editables, editable)
		return editable
	end

	PixelArt.reportFailure("Bake", v6, false, p)

	return editable
end

function Map.new(matchView, sprites)
	Map.release()
	local object = setmetatable({}, Map)
	local map = matchView.map
	object.sprites = sprites
	object.layers = matchView.view.layers
	object.tiles = map.tiles
	object.size = map.tileSize
	local cols = #map.tiles[1]
	local rows = #map.tiles
	object.cols = cols
	object.rows = rows
	local minX = map.bounds.minX
	local minY = map.bounds.minY
	object.left = minX
	object.top = minY
	object.count = 0
	object.animated = {}
	object.time = 0
	object.matchView = matchView
	object.map = map

	object.night = matchView.difficulty ~= nil and matchView.difficulty.night == true or map.storm ~= nil
	local MapSwitch = require(script.Parent.MapSwitch)
	MapSwitch.apply(sprites)

	if matchView.farGround then
		matchView.farGround.Visible = false

		function matchView.ground.update() end
	end

	local random = Random.new(map.seed or 7)

	local tileRoof1Floor = sprites:get("tile_roof1_floor")
	local v6 = tileRoof1Floor and sprites.data.sheets[tileRoof1Floor.sheet]
	object.baked = map.view == nil
		and workspace:GetAttribute("PixelBakeFloor") ~= false
		and v6
		and v6.editable
		and {}
		or nil

	object.roofOf = {}
	local count = 0

	for i = 0, object.rows - 1 do
		for j = 0, object.cols - 1 do
			if object:at(j, i) ~= "." or object.roofOf[i * object.cols + j] then
				continue
			end

			count += 1

			object.roofOf[i * object.cols + j] = count
			local v7 = {
				{ j, i }
			}

			while #v7 > 0 do
				local v8 = table.remove(v7)

				for _, v9 in v do
					local v10 = v8[1] + v9[1]
					local v11 = v8[2] + v9[2]
					local v12 = v11 * object.cols + v10

					if object:at(v10, v11) ~= "." or object.roofOf[v12] then
						continue
					end

					object.roofOf[v12] = count
					table.insert(v7, { v10, v11 })
				end
			end
		end
	end

	local ground = object.layers.Ground
	local decals = object.layers.Decals

	local art = map.art or map.id
	local v7 = `map_{art}_floor`

	if map.bootCamp and sprites:get(`{v7}_bootcamp`) then
		v7 ..= "_bootcamp"
	end

	local v8 = sprites:get(v7) or sprites:get(`{v7}_1`)

	if v8 and not sprites:get(v7) then
		object.baked = nil
		local v9 = object.top - (map.floorAbove or 0)
		local v10 = 1

		while sprites:get(`{v7}_{v10}`) do
			local place = object:place(ground, `{v7}_{v10}`, object.left, v9, 3)
			object.floorSlot = object.floorSlot or place

			if (object.night or map.dark or map.floorLights) and sprites:get(`map_{art}_lights_{v10}`) then
				object:place(object.layers.Night, `map_{art}_lights_{v10}`, object.left, v9, 3)
			end

			v9 += sprites:get(`{v7}_{v10}`).frames[1][4] * sprites.unit
			v10 += 1
		end
	elseif v8 then
		object.baked = nil
		object.floorSlot = object:place(ground, v7, object.left, object.top, 3)

		if object.night and sprites:get(`map_{art}_lights`) then
			object.lightsSlot = object:place(object.layers.Night, `map_{art}_lights`, object.left, object.top, 3)
		end
	elseif map.view ~= nil then
		object.placeholder = true
		object:placeholderFloor(ground)
	end

	for i = 0, (v8 or map.view ~= nil) and -1 or object.rows - 1 do
		for j = 0, object.cols - 1 do
			local v9 = object:at(j, i)
			local v10 = object.left + j * object.size
			local v11 = object.top + i * object.size

			if v9 == "." then
				local v12 = (object.roofOf[i * object.cols + j] - 1) % 3 + 1
				object:place(ground, `tile_roof{v12}_floor`, v10, v11, 3)

				if object:at(j, i - 1) == "~" then
					object:place(ground, `tile_roof{v12}_lip_n`, v10, v11, 5)
				end

				if object:at(j, i + 1) == "~" then
					local v13 = sprites:get(`tile_roof{v12}_lip_s`)
					local v14 = not v13 and 8 or v13.frames[1][4] * sprites.unit
					object:place(ground, `tile_roof{v12}_lip_s`, v10, v11 + object.size - v14, 5)
					object:place(ground, `tile_roof{v12}_facade`, v10, v11 + object.size, 2)
				end

				if object:at(j - 1, i) == "~" then
					object:place(ground, `tile_roof{v12}_lip_w`, v10, v11, 4)
				end

				if object:at(j + 1, i) == "~" then
					local v13 = sprites:get(`tile_roof{v12}_lip_e`)
					local v14 = not v13 and 8 or v13.frames[1][3] * sprites.unit
					object:place(ground, `tile_roof{v12}_lip_e`, v10 + object.size - v14, v11, 4)
				end
			elseif v9 == "=" then
				object:place(ground, "tile_bridge", v10, v11, 3)
			elseif object:at(j, i - 1) ~= "." then
				object:place(ground, random:NextNumber() < 0.06 and "tile_void_lit" or "tile_void", v10, v11, 1)
			end
		end
	end

	local v9 = v3[map.view or ""]
	local extra

	if v9 then
		local module = require(script.Parent[v9])
		extra = module.new(object)
	end

	object.extra = extra

	for _, v10 in map.props do
		if not (v10.kind ~= "Wall" and v10.kind ~= "SecurityDoor" and (not v10.baked or object.placeholder)) then
			continue
		end

		local propName, v11 = object:propName(v10)
		local sprite = sprites:get(propName)

		if object.extra and object.extra.prop and object.extra:prop(v10, propName, sprite) then
			continue
		end

		if sprite or not object.placeholder then
			if sprite then
				local v12 = v10.y + v10.h / 2
				local v13

				if v2[v10.kind] then
					v13 = sprite.frames[1][3] - 2
				else
					v13 = sprites:px(v10.w)
				end

				local v14

				if v2[v10.kind] then
					v14 = v10.x - v13 * sprites.unit / 2
				else
					v14 = v10.x - v10.w / 2
				end

				local flipped = v11 or v10.mirror == true
				local ox = not flipped and 0 or v13
				local place = object:place(
					object.layers.Structures,
					propName,
					v14,
					v12,
					math.floor(v12 / 4) + 100,
					flipped,
					ox
				)

				place.label.Name = propName

				if #sprite.frames > 1 then
					table.insert(object.animated, {
						slot = place,
						sprite = sprite,
						fps = Sprites.fps(sprite, nil, 8),
						flipped = flipped,
						ox = ox
					})
				end
			end
		else
			object:placeholderProp(v10)
		end
	end

	for _, v10 in map.decor or {} do
		if v10.kind == "Helipad" then
			object:place(decals, "decor_Helipad", v10.x, v10.y, 2)
		end
	end

	if object.baked then
		object:bake(ground)
	end

	print(`[Pixel] map {map.id}: {object.count} images{object.baked and " (floor baked into one)" or ""}`)
	return object
end

function Map:bake(p)
	local sprites = self.sprites
	local unit = sprites.unit
	local v6 = math.round(self.size / unit)
	local v7 = self.cols * v6
	local v8 = self.rows * v6
	local editable = Map.newEditable(Vector2.new(v7, v8), "Map")

	if editable then
		local buf = buffer.create(v7 * v8 * 4)

		table.sort(self.baked, function(a, b): boolean
			if a.order == b.order then
				return a.z < b.z
			end

			return a.order < b.order
		end)
		local v9 = {}

		for _, v10 in self.baked do
			local v11 = sprites:get(v10.name)

			if not v11 then
				continue
			end

			local frame = v11.frames[1]
			local v12 = frame[3]
			local v13 = frame[4]
			local v14 = v9[v10.name]

			if not v14 then
				v14 = sprites.data.sheets[v11.sheet].editable:ReadPixelsBuffer(
					Vector2.new(frame[1], frame[2]),
					Vector2.new(v12, v13)
				)
				v9[v10.name] = v14
			end

			local v15 = math.round((v10.x - self.left) / unit) - v11.anchor[1]
			local v16 = math.round((v10.y - self.top) / unit) - v11.anchor[2]

			for i = 0, v13 - 1 do
				local v17 = v16 + i

				if not (v17 >= 0 and v17 < v8) then
					continue
				end

				for j = 0, v12 - 1 do
					local v18 = v15 + j
					local v19 = (i * v12 + j) * 4

					if not (v18 >= 0 and v18 < v7 and buffer.readu8(v14, v19 + 3) > 0) then
						continue
					end

					buffer.writeu32(buf, (v17 * v7 + v18) * 4, (buffer.readu32(v14, v19)))
				end
			end
		end

		editable:WritePixelsBuffer(Vector2.zero, Vector2.new(v7, v8), buf)
		local bakedFloor = sprites:holder(p, 1)
		bakedFloor.Name = "BakedFloor"
		bakedFloor.Position = UDim2.fromScale(sprites:snap(self.left), sprites:snap(self.top))
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
		imageLabel.ImageContent = Content.fromObject(editable)
		imageLabel.Size = UDim2.fromOffset(v7, v8)
		imageLabel.Parent = bakedFloor
		self.count += 1
	else
		local baked = self.baked
		self.baked = nil

		for _, v9 in baked do
			local v10

			if v9.order == 1 then
				v10 = self.layers.Ground
			else
				v10 = self.layers.Decals
			end

			self:place(v10, v9.name, v9.x, v9.y, v9.z)
		end
	end
end

function Map:at(p: number, p2: number)
	local tile = self.tiles[p2 + 1]

	if tile and not (p < 0 or #tile <= p) then
		return (string.sub(tile, p + 1, p + 1))
	end

	return "~"
end

function Map.swapFloor(data, p: string): boolean
	local sprites = data.sprites
	local art = data.map.art or data.map.id
	local v6 = sprites:get(`map_{art}_floor_{p}`)

	if not (v6 and data.floorSlot) then
		return false
	end

	sprites:apply(data.floorSlot, v6, 1, false, 1, 0, 0)
	local v7 = sprites:get(`map_{art}_lights_{p}`)

	if v7 and data.lightsSlot then
		sprites:apply(data.lightsSlot, v7, 1, false, 1, 0, 0)
	end

	return true
end

function Map:place(p, name: string, p2: number, p3: number, p4: number, flag: boolean?, value: number?)
	local sprites = self.sprites
	local layers = self.layers

	if self.baked and (p == layers.Ground or p == layers.Decals) then
		table.insert(self.baked, {
			name = name,
			x = p2,
			y = p3,
			z = p4,
			order = p == layers.Ground and 1 or 2
		})
		return nil
	end

	local holder = sprites:holder(p, p4)
	holder.Position = UDim2.fromScale(sprites:snap(p2), sprites:snap(p3))
	local slot = Sprites.slot(holder, 1)
	sprites:apply(slot, sprites:get(name), 1, flag == true, 1, value or 0, 0)
	self.count += 1
	return slot
end

function Map:propName(data)
	local sprites = self.sprites
	local formatted = `prop_{data.kind}`
	local model = data.model or data.color
	local facing = data.facing
	local function has(p: string): boolean -- 8 equivalent calls inferred from this helper
		return sprites:get(p) ~= nil
	end

	if model and facing and has(`{formatted}_{model}_{facing}`) then -- inferred equivalent call
		return `{formatted}_{model}_{facing}`, false
	end

	if model and facing == "W" and has(`{formatted}_{model}_E`) then -- inferred equivalent call
		return `{formatted}_{model}_E`, true
	end

	if facing and has(`{formatted}_{data.w}_{facing}`) then -- inferred equivalent call
		return `{formatted}_{data.w}_{facing}`, false
	end

	if facing and has(`{formatted}_{facing}`) then -- inferred equivalent call
		return `{formatted}_{facing}`, false
	end

	if facing == "W" and has(`{formatted}_E`) then -- inferred equivalent call
		return `{formatted}_E`, true
	end

	if model and has(`{formatted}_{model}`) then -- inferred equivalent call
		return `{formatted}_{model}`, false
	end

	if facing and has(`{formatted}_S`) then -- inferred equivalent call
		return `{formatted}_S`, false
	end

	if has(`{formatted}_{data.w}`) then -- inferred equivalent call
		return `{formatted}_{data.w}`, false
	end

	return formatted, false
end

function Map:placeholderFloor(p)
	local sprites = self.sprites
	local v6 = v4[self.map.view] or {}
	local v7 = math.round(self.size / sprites.unit)
	local v8 = self.cols * v7

	local v9 = math.max(1, (math.floor(1024 / v7)))

	for i = 0, self.rows - 1, v9 do
		self:placeholderChunk(p, v6, v7, v8, i, math.min(self.rows, i + v9) - 1)
	end
end

function Map:placeholderChunk(p, p2, p3: number, p4: number, p5: number, p6: number)
	local sprites = self.sprites
	local v6 = (p6 - p5 + 1) * p3
	local editable = Map.newEditable(Vector2.new(p4, v6), "Floor")

	if not editable then
		return
	end

	local buf = buffer.create(p4 * v6 * 4)

	for i = 0, v6 - 1 do
		local v7 = p5 + i // p3

		for j = 0, p4 - 1 do
			local v8 = j // p3
			local v9 = self:at(v8, v7)
			local v10 = p2[v9]

			if not v10 then
				continue
			end

			local v11 = j % p3
			local v12 = i % p3
			local v13

			if
				v11 == 0 and self:at(v8 - 1, v7) ~= v9
				or v11 == p3 - 1 and self:at(v8 + 1, v7) ~= v9
				or v12 == 0 and self:at(v8, v7 - 1) ~= v9
			then
				v13 = true
			elseif v12 == p3 - 1 then
				v13 = self:at(v8, v7 + 1) ~= v9
			else
				v13 = false
			end

			if v13 then
				v10 = v5
			end

			local v14 = not v13 and (v11 == 0 or v12 == 0) and 0.85 or 1

			local v15 = (i * p4 + j) * 4
			buffer.writeu8(buf, v15, (math.floor(v10[1] * v14)))
			buffer.writeu8(buf, v15 + 1, (math.floor(v10[2] * v14)))
			buffer.writeu8(buf, v15 + 2, (math.floor(v10[3] * v14)))
			buffer.writeu8(buf, v15 + 3, 255)
		end
	end

	editable:WritePixelsBuffer(Vector2.zero, Vector2.new(p4, v6), buf)
	local placeholderFloor = sprites:holder(p, 3)
	placeholderFloor.Name = "PlaceholderFloor"
	placeholderFloor.Position = UDim2.fromScale(sprites:snap(self.left), sprites:snap(self.top + p5 * self.size))
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	imageLabel.ImageContent = Content.fromObject(editable)
	imageLabel.Size = UDim2.fromOffset(p4, v6)
	imageLabel.Parent = placeholderFloor
	self.count += 1
end

function Map:placeholderProp(data)
	local v6 = math.min(data.w, data.h) * 0.6
	local v7 = data.y + data.h / 2
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = `Placeholder{data.kind}`
	textLabel.AnchorPoint = Vector2.new(0, 1)
	textLabel.Position = UDim2.fromScale(data.x - data.w / 2, v7)
	textLabel.Size = UDim2.fromScale(data.w, data.h + v6)
	textLabel.BackgroundColor3 = color
	textLabel.BorderSizePixel = 0
	textLabel.Text = data.kind
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.ZIndex = math.floor(v7 / 4) + 100
	textLabel.Parent = self.layers.Structures
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(v5[1], v5[2], v5[3])
	uiStroke.Thickness = 2
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = textLabel
	self.count += 1
end

function Map:update(p: number, p2: number, p3: number)
	if self.extra then
		self.extra:update(p, p2, p3)
	end

	if #self.animated == 0 then
		return
	end

	self.time += p

	for _, v6 in self.animated do
		local v7 = math.floor(self.time * v6.fps) + 1
		self.sprites:apply(v6.slot, v6.sprite, v7, v6.flipped, 1, v6.ox, 0)
	end
end

return Map