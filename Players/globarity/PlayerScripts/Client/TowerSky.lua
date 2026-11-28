local Create = require(script.Parent.UI.Create)
local LowEnd = require(script.Parent.LowEnd)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Platformer = require(ReplicatedStorage.Shared.Platformer)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local TowerMap = require(ReplicatedStorage2.Shared.TowerMap)

local tile = Platformer.TILE

local v = {
	{ 0, Color3.fromRGB(46, 58, 104) },
	{ 60, Color3.fromRGB(40, 50, 96) },
	{ 120, Color3.fromRGB(34, 42, 86) },
	{ 180, Color3.fromRGB(28, 33, 74) },
	{ 240, Color3.fromRGB(22, 25, 62) },
	{ 300, Color3.fromRGB(16, 18, 50) },
	{ 350, Color3.fromRGB(12, 13, 39) },
	{ 400, Color3.fromRGB(9, 9, 28) }
}

local count = #v

local v2 = {
	{
		sprite = "tower_stars",
		tileX = true,
		tileY = true,
		from = 240,
		fade = 40,
		parallax = 0.3,
		z = 1
	},
	{
		sprite = "tower_aurora",
		tileX = true,
		tileY = true,
		from = 400,
		fade = 30,
		parallax = 0.4,
		z = 2
	},
	{
		sprite = "tower_moon",
		step = 350,
		ax = 400,
		parallax = 0.3,
		z = 3
	},
	{
		sprite = "tower_shootstar",
		step = 320,
		ax = 130,
		parallax = 0.3,
		z = 3
	},
	{
		sprite = "tower_shootstar",
		step = 375,
		ax = 330,
		parallax = 0.3,
		z = 3
	},
	{
		sprite = "tower_shootstar",
		step = 430,
		ax = 90,
		parallax = 0.3,
		z = 3
	},
	{
		sprite = "tower_cloudband_a",
		step = 55,
		ax = 270,
		tileX = true,
		parallax = 0.35,
		z = 4
	},
	{
		sprite = "tower_cloudband_b",
		step = 95,
		ax = 270,
		tileX = true,
		parallax = 0.45,
		z = 4
	},
	{
		sprite = "tower_cloudband_a",
		step = 140,
		ax = 270,
		tileX = true,
		parallax = 0.4,
		z = 4
	},
	{
		sprite = "tower_cloudband_b",
		step = 200,
		ax = 270,
		tileX = true,
		parallax = 0.4,
		z = 4
	},
	{
		sprite = "tower_cloud_l",
		step = 115,
		ax = 150,
		parallax = 0.5,
		z = 4
	},
	{
		sprite = "tower_birds",
		step = 125,
		ax = 400,
		parallax = 0.55,
		z = 4
	},
	{
		sprite = "tower_cloud_m",
		step = 150,
		ax = 420,
		parallax = 0.5,
		z = 4
	},
	{
		sprite = "tower_cloud_s",
		step = 165,
		ax = 260,
		parallax = 0.5,
		z = 4
	},
	{
		sprite = "tower_blimp",
		step = 185,
		ax = 120,
		parallax = 0.45,
		z = 4
	},
	{
		sprite = "tower_cloud_m",
		step = 215,
		ax = 90,
		parallax = 0.5,
		z = 4
	},
	{
		sprite = "tower_birds",
		step = 228,
		ax = 330,
		parallax = 0.55,
		z = 4
	},
	{
		sprite = "tower_cloud_l",
		step = 240,
		ax = 380,
		parallax = 0.5,
		z = 4
	},
	{
		sprite = "tower_sleigh",
		step = 262,
		ax = 200,
		parallax = 0.4,
		z = 4
	},
	{
		sprite = "tower_cloud_s",
		step = 275,
		ax = 170,
		parallax = 0.5,
		z = 4
	},
	{
		sprite = "tower_cloud_m",
		step = 295,
		ax = 460,
		parallax = 0.5,
		z = 4
	},
	{
		sprite = "tower_city",
		floor = true,
		tileX = true,
		parallax = 0.4,
		z = 5
	}
}

local v3 = { 40, 20, 0 }
local v4 = { 10, 22 }

local v5 = { 0.6, 1.5 }

local color = Color3.fromRGB(240, 246, 255)
local zIndex = count + 6

local TowerSky = {}
TowerSky.__index = TowerSky

function TowerSky.new(parent, tower)
	local self = setmetatable({}, TowerSky)
	self.tower = tower
	self.map = tower.map
	self.sprites = tower.sprites
	self.gui = Create("ScreenGui", {
		Name = "TowerSky",
		DisplayOrder = -2,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent
	})

	self.sky = Create("Frame", {
		Name = "Sky",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = v[1][2],
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = self.gui
	})

	TowerMap.ensureStep(self.map, 410)
	self.keys = {}

	for _, v6 in v do
		table.insert(self.keys, { y = self:stepY(v6[1]), color = v6[2] })
	end

	local snowFullY = self:stepY(180)
	local snowGoneY = self:stepY(260)
	self.snowFullY = snowFullY
	self.snowGoneY = snowGoneY
	local towerSkyblend = self.sprites:get("tower_skyblend")

	if towerSkyblend and towerSkyblend.frames and towerSkyblend.frames[1] then
		self.blend = {
			sprite = towerSkyblend,
			w = towerSkyblend.frames[1][3],
			h = towerSkyblend.frames[1][4],
			cols = 0,
			bands = {}
		}

		for i = 2, #self.keys do
			local v6 = {
				y = self.keys[i].y,
				color = self.keys[i].color,
				fill = Create("Frame", {
					Name = `SkyStep{i}`,
					Position = UDim2.fromOffset(0, 0),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = self.keys[i].color,
					BorderSizePixel = 0,
					ZIndex = i - 1,
					Parent = self.gui
				}),
				holder = Create("Frame", {
					Name = `SkyBlend{i}`,
					Size = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
					ZIndex = i - 1,
					Parent = self.gui
				}),
				slots = {}
			}

			v6.scale = Create("UIScale", { Parent = v6.holder })
			table.insert(self.blend.bands, v6)
		end
	end

	self.snow = {}

	for i = 1, LowEnd.pick(v3[1], v3[2], v3[3]) do
		table.insert(self.snow, {
			frame = Create("Frame", {
				Name = "Snow",
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = zIndex,
				Parent = self.gui
			}),
			size = i % 3 == 0 and 2 or 1,
			x = nil,
			y = 0,
			fall = v4[1] + math.random() * (v4[2] - v4[1]),
			phase = math.random() * 3.141592653589793 * 2,
			speed = v5[1] + math.random() * (v5[2] - v5[1]),
			see = 1
		})
	end

	self.pieces = {}

	for _, def in v2 do
		local sprite = self.sprites:get(def.sprite)

		if not (sprite and sprite.frames and sprite.frames[1]) then
			continue
		end

		local v6 = {
			def = def,
			sprite = sprite,
			w = sprite.frames[1][3],
			h = sprite.frames[1][4],
			y = def.floor and 0 or self:stepY(def.step or def.from or 0),
			fromY = 0,
			fullY = 0,
			toY = 0,
			goneY = 0,
			slots = 0,
			see = nil
		}
		local fromY

		if def.from and def.from > 0 then
			fromY = self:stepY(def.from)
		end

		v6.fromY = fromY
		local fullY

		if def.from and def.from > 0 then
			fullY = self:stepY(def.from + (def.fade or 0))
		end

		v6.fullY = fullY
		local toY

		if def.to then
			toY = self:stepY(def.to)
		end

		v6.toY = toY
		local goneY

		if def.to then
			goneY = self:stepY(def.to + (def.fade or 0))
		end

		v6.goneY = goneY
		v6.slots = {}

		v6.root = Create("Frame", {
			Name = def.sprite,
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = (def.z or 1) + count,
			Parent = self.gui
		})

		v6.scale = Create("UIScale", { Parent = v6.root })
		local v7 = def.tileX and 3 or 1
		local v8 = def.tileY and 3 or 1

		for i = 1, v7 do
			for j = 1, v8 do
				local slot = self.sprites.slot(v6.root, 1)
				local v9 = not def.tileX and 0 or (i - 2) * v6.w
				local v10 = not def.tileY and 0 or (j - 2) * v6.h
				self.sprites:apply(slot, sprite, 1, false, 1, v9, v10)
				table.insert(v6.slots, slot)
			end
		end

		table.insert(self.pieces, v6)
	end

	return self
end

function TowerSky:stepY(p: number)
	if p <= 0 then
		return 0
	end

	TowerMap.ensureStep(self.map, p)
	local v6 = self.map.stepRow[p]

	if v6 then
		return (v6 - 1) * tile
	end

	return 0
end

local function lerpColor(color2: Color3, color3: Color3, value: number)
	local lerped = color2:Lerp(color3, (math.clamp(value, 0, 1)))
	return Color3.fromRGB(math.round(lerped.R * 255), math.round(lerped.G * 255), (math.round(lerped.B * 255)))
end

function TowerSky:skyAt(p: number)
	local keys = self.keys

	if keys[1].y <= p then
		return keys[1].color
	end

	for i = 2, #keys do
		local key = keys[i - 1]
		local key2 = keys[i]

		if key2.y <= p then
			return lerpColor(key.color, key2.color, (key.y - p) / math.max(1, key.y - key2.y))
		end
	end

	return keys[#keys].color
end

function TowerSky:update()
	local view = self.tower.view
	local screenSize = view.screenSize
	local pixelStep = view.pixelStep
	local unit = self.sprites.unit

	if not pixelStep or pixelStep <= 0 or screenSize.X <= 1 then
		return
	end

	local cameraX = view.cameraX
	local cameraY = view.cameraY
	local backgroundColor

	if self.blend then
		backgroundColor = self:updateBlend(screenSize, pixelStep, unit, cameraX, cameraY)
	else
		backgroundColor = self:skyAt(cameraY)
	end

	if self.sky.BackgroundColor3 ~= backgroundColor then
		self.sky.BackgroundColor3 = backgroundColor
	end

	local v6 = self.map.startY + tile * 3 - screenSize.Y / 2 / view.scale
	local width = self.map.width
	local v7 = math.round(screenSize.X / 2)
	local v8 = math.round(screenSize.Y / 2)

	for _, piece in self.pieces do
		local def = piece.def
		local parallax = def.parallax or 1

		local v9 = if def.floor then v6 else piece.y
		local v10

		if self.tower.fitCameraX then
			v10 = self.tower:fitCameraX(width / 2)
		else
			v10 = width / 2
		end

		local v11

		if def.ax then
			v11 = width / 2 + (def.ax - 270) * unit
		else
			v11 = width / 2
		end

		local v12 = (v11 - v10 + (v10 - cameraX) * parallax) / unit
		local v13 = (piece.y - v9 + (v9 - cameraY) * parallax) / unit

		if def.tileX then
			v12 = (v12 + piece.w / 2) % piece.w - piece.w / 2
		end

		if def.tileY then
			v13 = (v13 + piece.h / 2) % piece.h - piece.h / 2
		end

		local v14 = not piece.fromY and 0
			or 1 - math.clamp(
				math.floor((piece.fromY - cameraY) / math.max(1, piece.fromY - piece.fullY) * 10) / 10,
				0,
				1
			)

		if piece.toY then
			v14 = math.max(
				v14,
				(math.clamp(math.floor((piece.toY - cameraY) / math.max(1, piece.toY - piece.goneY) * 10) / 10, 0, 1))
			)
		end

		if v14 ~= piece.see then
			piece.see = v14

			for _, slot in piece.slots do
				slot.label.ImageTransparency = v14
			end
		end

		if not (v14 < 1) then
			continue
		end

		if piece.scale.Scale ~= pixelStep then
			piece.scale.Scale = pixelStep
		end

		local udim = UDim2.fromOffset(v7 + math.round(v12) * pixelStep, v8 + math.round(v13) * pixelStep)

		if piece.root.Position ~= udim then
			piece.root.Position = udim
		end
	end

	self:updateSnow(screenSize, pixelStep, unit, cameraX, cameraY)
end

function TowerSky:updateBlend(vector2: Vector2, scale: number, p: number, p2: number, p3: number)
	local blend = self.blend
	local w = blend.w
	local h = blend.h
	local cols = math.ceil(vector2.X / scale / w) + 2

	if cols ~= blend.cols then
		blend.cols = cols
		local v6 = math.round(blend.sprite.anchor[1])
		local v7 = math.round(blend.sprite.anchor[2])

		for _, band in blend.bands do
			for _, slot in band.slots do
				slot.label:Destroy()
			end

			table.clear(band.slots)

			for i = 1, cols do
				local slot = self.sprites.slot(band.holder, 1)
				self.sprites:apply(slot, blend.sprite, 1, false, 1, (i - 1) * w + v6, v7)
				slot.label.ImageColor3 = band.color
				table.insert(band.slots, slot)
			end
		end
	end

	local v6 = math.round(vector2.Y / 2)
	local v7 = math.round(-p2 * 0.3 / p % w)

	for _, band in blend.bands do
		local v8 = v6 + (math.round((band.y - p3) * 0.3 / p) - math.floor(h / 2)) * scale

		if band.scale.Scale ~= scale then
			band.scale.Scale = scale
		end

		local udim = UDim2.fromOffset((v7 - w) * scale, v8)

		if band.holder.Position ~= udim then
			band.holder.Position = udim
		end

		local udim2 = UDim2.fromOffset(vector2.X, (math.clamp(v8, 0, vector2.Y)))

		if band.fill.Size ~= udim2 then
			band.fill.Size = udim2
		end
	end

	local v8 = p3 + vector2.Y / 2 / scale * p / 0.3
	local keys = self.keys
	local color2 = keys[1].color

	for i = 1, #keys do
		if v8 <= keys[i].y then
			color2 = keys[i].color
		end
	end

	return color2
end

function TowerSky:updateSnow(vector2: Vector2, p: number, p2: number, snowCameraX: number, snowCameraY: number)
	local snow = self.snow

	if #snow == 0 then
		return
	end

	local now = os.clock()
	local v6 = math.min(0.1, now - (self.snowClock or now))
	self.snowClock = now
	local snowCameraX2 = self.snowCameraX or snowCameraX
	local snowCameraY2 = self.snowCameraY or snowCameraY
	self.snowCameraX = snowCameraX
	self.snowCameraY = snowCameraY
	local v7 = -(snowCameraX - snowCameraX2) / p2 * 0.6
	local v8 = -(snowCameraY - snowCameraY2) / p2 * 0.6
	local v9 = vector2.X / 2 / p + 6
	local v10 = vector2.Y / 2 / p + 6

	local v11 = math.clamp((snowCameraY - self.snowGoneY) / math.max(1, self.snowFullY - self.snowGoneY), 0, 1)
	local v12 = math.floor(#snow * v11 + 0.5)
	local v13 = math.round(vector2.X / 2)
	local v14 = math.round(vector2.Y / 2)

	for k, v15 in snow do
		if not v15.x then
			v15.x = (math.random() * 2 - 1) * v9
			v15.y = (math.random() * 2 - 1) * v10
		end

		v15.x += v6 * -2.5 + v7
		v15.y += v15.fall * v6 + v8

		if v10 < v15.y then
			v15.y -= v10 * 2
			v15.x = (math.random() * 2 - 1) * v9
		elseif v15.y < -v10 then
			v15.y += v10 * 2
		end

		if v9 < v15.x then
			v15.x -= v9 * 2
		elseif v15.x < -v9 then
			v15.x += v9 * 2
		end

		local v16 = k <= v12 and 0 or 1
		local frame = v15.frame

		if v16 ~= v15.see then
			v15.see = v16
			frame.BackgroundTransparency = v16
		end

		if not (v16 < 1) then
			continue
		end

		local v17 = v15.size * p
		local udim = UDim2.fromOffset(v17, v17)

		if frame.Size ~= udim then
			frame.Size = udim
		end

		local v18 = v15.x + math.sin(now * v15.speed + v15.phase) * 4
		local udim2 = UDim2.fromOffset(v13 + math.round(v18) * p, v14 + math.round(v15.y) * p)

		if frame.Position ~= udim2 then
			frame.Position = udim2
		end
	end
end

function TowerSky.destroy(p)
	p.gui:Destroy()
	table.clear(p.pieces)
end

return TowerSky