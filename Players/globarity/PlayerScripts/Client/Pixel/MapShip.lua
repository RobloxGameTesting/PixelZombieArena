local UserInputService = game:GetService("UserInputService")

local MapSwitch = require(script.Parent.MapSwitch)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sprites = require(script.Parent.Sprites)

local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and 2 or 4

local v2 = { 3, 9 }
local v3 = { 10, 16 }

local v4 = {
	{ "map_fog_wisp_l", 0.3 },
	{ "map_fog_wisp_m", 0.4 },
	{ "map_fog_wisp_s", 0.3 }
}

local vector2 = Vector2.new(-10, 0)

local v5 = { 2.5, 5 }

local _ = {
	day = "133735062230790",
	night = "98145482146043",
	storm = "116630851481495",
	size = 32
}

local v6 = {
	day = {
		{ 38, 96, 140 },
		{ 64, 128, 170 }
	},
	night = {
		{ 14, 30, 58 },
		{ 30, 52, 86 }
	}
}

local MapShip = {}
MapShip.__index = MapShip

local function between(list) -- 3 equivalent calls inferred from this helper
	return list[1] + math.random() * (list[2] - list[1])
end

local function seaImage(pixelMap, night: boolean)
	local v7 = pixelMap.map.storm and "116630851481495" or night and "98145482146043" or "133735062230790"

	if v7 ~= "" then
		return `rbxassetid://{v7}`, 32
	end

	local editable = pixelMap.newEditable(Vector2.new(16, 16), "Sea")

	if not editable then
		return nil, 16
	end

	local v8 = if night then v6.night else v6.day
	local buf = buffer.create(1024)

	for i = 0, 15 do
		for j = 0, 15 do
			local v9

			if i == 4 and j % 8 < 5 then
				v9 = true
			elseif i == 12 then
				v9 = (j + 4) % 8 < 5
			else
				v9 = false
			end

			local v10 = if v9 then v8[2] else v8[1]
			local v11 = (i * 16 + j) * 4
			buffer.writeu8(buf, v11, v10[1])
			buffer.writeu8(buf, v11 + 1, v10[2])
			buffer.writeu8(buf, v11 + 2, v10[3])
			buffer.writeu8(buf, v11 + 3, 255)
		end
	end

	editable:WritePixelsBuffer(Vector2.zero, Vector2.new(16, 16), buf)
	return Content.fromObject(editable), 16
end

function MapShip.new(pixelMap)
	local object = setmetatable({}, MapShip)
	local sprites = pixelMap.sprites
	local matchView = pixelMap.matchView
	object.sprites = sprites
	object.pixelMap = pixelMap
	object.view = matchView.view
	object.unit = sprites.unit
	object.drift = matchView.groundDrift or vector2
	object.time = 0
	local ground = pixelMap.layers.Ground
	local v7 = math.round(pixelMap.size / sprites.unit)
	local v8 = pixelMap.cols * v7
	local v9 = pixelMap.rows * v7

	local night = pixelMap.night or pixelMap.map.storm ~= nil
	object.night = night
	local v10, tile = seaImage(pixelMap, night)
	object.tile = tile

	if v10 then
		local sea = sprites:holder(ground, 1)
		sea.Name = "Sea"
		sea.Position = UDim2.fromScale(sprites:snap(pixelMap.left), sprites:snap(pixelMap.top))
		sea.ClipsDescendants = false
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated

		if typeof(v10) == "string" then
			imageLabel.Image = v10
		else
			imageLabel.ImageContent = v10
		end

		imageLabel.ScaleType = Enum.ScaleType.Tile
		imageLabel.TileSize = UDim2.fromOffset(tile, tile)

		local camera = pixelMap.map.camera
		local v11, v12

		if camera then
			local unit = sprites.unit
			v11 = math.min(0, (math.floor((camera.minX - pixelMap.left) / unit)))
			v12 = math.min(0, (math.floor((camera.minY - pixelMap.top) / unit)))
			v8 = math.max(v8, (math.ceil((camera.maxX - pixelMap.left) / unit)))
			v9 = math.max(v9, (math.ceil((camera.maxY - pixelMap.top) / unit)))
		else
			v11 = 0
			v12 = 0
		end

		object.cover = Vector2.new(v11, v12)
		imageLabel.Size = UDim2.fromOffset(v8 - v11 + tile * 2, v9 - v12 + tile * 2)
		imageLabel.Position = UDim2.fromOffset(v11 - tile, v12 - tile)
		imageLabel.Parent = sea
		object.sea = imageLabel
		object.shift = nil
	end

	local fxSeaGlintNight = night and sprites:get("fx_sea_glint_night")
	object.glintSprite = fxSeaGlintNight or sprites:get("fx_sea_glint")
	object.glintTransparency = night and not fxSeaGlintNight and 0.4 or 0
	object.glints = {}

	for _ = 1, 36 do
		local glint = sprites:holder(ground, 2)
		glint.Name = "Glint"
		local v11 = {
			holder = glint,
			x = 0,
			y = 0,
			age = 0,
			life = 1,
			placed = false,
			frame = 0
		}

		if object.glintSprite then
			v11.slot = Sprites.slot(glint, 1)
			v11.slot.label.ImageTransparency = object.glintTransparency
		else
			local frame = Instance.new("Frame")
			frame.Size = UDim2.fromOffset(4, 1)
			frame.BorderSizePixel = 0
			frame.BackgroundColor3 = Color3.fromRGB(236, 248, 255)
			frame.BackgroundTransparency = 1
			frame.Parent = glint
			v11.dot = frame
		end

		table.insert(object.glints, v11)
	end

	object.fogs = {}

	if MapSwitch.off(pixelMap.map.id) then
		return object
	end

	object:placeRadar(pixelMap)
	object.fogAt = between(v2) -- inferred equivalent call

	for _ = 1, v do
		local fog = sprites:holder(ground, 2)
		fog.Name = "Fog"
		Pool.hide(fog)
		table.insert(object.fogs, { holder = fog, slot = Sprites.slot(fog, 1), active = false })
	end

	return object
end

function MapShip:placeRadar(object)
	local sprites = self.sprites
	local mapShipRadar = sprites:get("map_ship_radar")

	if not mapShipRadar then
		return
	end

	for _, v7 in object.map.props do
		local propName, v8 = object:propName(v7)
		local v9 = sprites:get(propName)
		local radar = v9 and v9.points and v9.points.radar

		if not radar or (v8 or v7.mirror) then
			continue
		end

		local v10 = v7.x - v7.w / 2
		local v11 = v7.y + v7.h / 2
		local v12 = v10 + (radar[1] - v9.anchor[1]) * sprites.unit
		local v13 = v11 + (radar[2] - v9.anchor[2]) * sprites.unit
		local place = object:place(object.layers.Structures, "map_ship_radar", v12, v13, math.floor(v11 / 4) + 100 + 1)

		table.insert(object.animated, {
			slot = place,
			sprite = mapShipRadar,
			fps = Sprites.fps(mapShipRadar, nil, 4),
			flipped = false,
			ox = 0
		})
	end
end

function MapShip:spawnFog(p, p2: number, p3: number, p4: number, p5: number): boolean
	local pixelMap = self.pixelMap

	for _ = 1, 6 do
		local v7 = p2 + math.random() * 0.55 * p4
		local v8 = p3 + (math.random() - 0.5) * p5 * 0.9

		if pixelMap:at(
			math.floor((v7 - pixelMap.left) / pixelMap.size),
			(math.floor((v8 - pixelMap.top) / pixelMap.size))
		) == "~" then
			local v9 = v4[1][1]
			local v10 = math.random()

			for _, v11 in v4 do
				v10 -= v11[2]

				if v10 <= 0 then
					v9 = v11[1]
					break
				end
			end

			local sprite = self.sprites:get(v9)

			if not sprite then
				return false
			end

			p.sprite = sprite
			p.x = v7
			p.y = v8
			p.age = 0
			p.life = between(v3) -- inferred equivalent call
			p.frame = nil
			p.active = true
			return true
		end
	end

	return false
end

function MapShip:updateFog(p: number, p2: number, p3: number, p4: number, p5: number)
	local sprites = self.sprites
	self.fogAt -= p

	if self.fogAt <= 0 then
		self.fogAt = between(v2) -- inferred equivalent call

		for _, fog in self.fogs do
			if not fog.active then
				self:spawnFog(fog, p2, p3, p4, p5)
				break
			end
		end
	end

	for _, fog in self.fogs do
		if not fog.active then
			continue
		end

		fog.age += p
		fog.x -= p * 14
		local v7 = fog.life - fog.age

		if v7 <= 0 or fog.x < p2 - p4 / 2 - 200 then
			fog.active = false
			Pool.hide(fog.holder)
		else
			local v8 = #fog.sprite.frames
			local frame = math.clamp(math.min(math.floor(fog.age / 0.8), (math.floor(v7 / 0.8))) + 1, 1, v8)
			local udim = UDim2.fromScale(sprites:snap(fog.x), sprites:snap(fog.y))

			if udim ~= fog.holder.Position then
				fog.holder.Position = udim
			end

			if frame ~= fog.frame then
				local v9 = fog.frame == nil
				fog.frame = frame
				sprites:apply(fog.slot, fog.sprite, frame)

				if v9 then
					Pool.show(fog.holder)
				end
			end
		end
	end
end

function MapShip:resetGlint(p, p2: number, p3: number, p4: number, p5: number, flag: boolean)
	local v7 = p4 / 2 + 80
	local v8 = p5 / 2 + 80

	if flag then
		v7 = (math.random() * 2 - 1) * v7
	end

	p.x = p2 + v7
	p.y = p3 + (math.random() * 2 - 1) * v8
	p.life = v5[1] + math.random() * (v5[2] - v5[1])
	p.age = not flag and 0 or math.random() * p.life
end

function MapShip:update(p: number, p2: number, p3: number)
	if LowEnd.low() then
		if not self.still then
			self.still = true

			for _, glint in self.glints do
				glint.placed = false
				Pool.hide(glint.holder)
			end

			for _, fog in self.fogs do
				if not fog.active then
					continue
				end

				fog.active = false
				Pool.hide(fog.holder)
			end
		end
	else
		if self.still then
			self.still = false

			for _, glint in self.glints do
				Pool.show(glint.holder)
			end
		end

		self.time += p
		local sprites = self.sprites

		if self.sea then
			local tile = self.tile
			local v7 = math.floor(self.drift.X * self.time / self.unit) % tile
			local v8 = math.floor(self.drift.Y * self.time / self.unit) % tile
			local shift = v7 * 1000 + v8

			if shift ~= self.shift then
				self.shift = shift
				local cover = self.cover or Vector2.zero
				self.sea.Position = UDim2.fromOffset(cover.X + v7 - tile, cover.Y + v8 - tile)
			end
		end

		local visibleSize, v7 = self.view:getVisibleSize()
		local v8 = self.drift.X * p
		local v9 = self.drift.Y * p
		local v10 = self.glintSprite and #self.glintSprite.frames or 1

		for _, glint in self.glints do
			if not glint.placed then
				glint.placed = true
				self:resetGlint(glint, p2, p3, visibleSize, v7, true)
			end

			glint.age += p
			glint.x += v8
			glint.y += v9

			if glint.age >= glint.life then
				self:resetGlint(glint, p2, p3, visibleSize, v7, true)
			else
				local v11 = math.abs(glint.y - p3)

				if v7 / 2 + 80 < v11 then
					self:resetGlint(glint, p2, p3, visibleSize, v7, true)
				elseif glint.x < p2 - visibleSize / 2 - 80 then
					self:resetGlint(glint, p2, p3, visibleSize, v7, false)
				end
			end

			local v11 = glint.age / glint.life
			local udim = UDim2.fromScale(sprites:snap(glint.x), sprites:snap(glint.y))

			if udim ~= glint.holder.Position then
				glint.holder.Position = udim
			end

			if glint.slot then
				sprites:apply(glint.slot, self.glintSprite, (math.min(v10, math.floor(v11 * v10) + 1)))
			else
				local backgroundTransparency = math.round((1 - math.sin(v11 * 3.141592653589793) * 0.75) * 10) / 10

				if backgroundTransparency ~= glint.dot.BackgroundTransparency then
					glint.dot.BackgroundTransparency = backgroundTransparency
				end
			end
		end

		if #self.fogs > 0 then
			self:updateFog(p, p2, p3, visibleSize, v7)
		end
	end
end

return MapShip