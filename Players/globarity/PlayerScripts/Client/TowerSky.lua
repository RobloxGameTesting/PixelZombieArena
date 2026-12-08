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

local clones = {}

for _, v3 in v2 do
	local clone = table.clone(v3)

	if v3.sprite == "tower_stars" or v3.sprite == "tower_aurora" then
		clone.from = nil
		clone.fade = nil
	end

	table.insert(clones, clone)
end

local v3 = { 40, 20, 0 }
local v4 = { 10, 22 }

local v5 = { 0.6, 1.5 }

local color = Color3.fromRGB(240, 246, 255)
local zIndex = count + 6

local v6 = {
	{ 0, Color3.fromRGB(34, 20, 66) },
	{ 60, Color3.fromRGB(30, 18, 60) },
	{ 120, Color3.fromRGB(27, 16, 55) },
	{ 180, Color3.fromRGB(24, 14, 50) },
	{ 240, Color3.fromRGB(21, 12, 45) },
	{ 300, Color3.fromRGB(18, 10, 40) },
	{ 350, Color3.fromRGB(15, 8, 34) },
	{ 400, Color3.fromRGB(12, 6, 28) }
}

local v7 = { 40, 20, 0 }
local v8 = { 16, 30 }

local color2 = Color3.fromRGB(168, 184, 222)
local color3 = Color3.fromRGB(112, 130, 182)

local v9 = { 2, 5 }

local TowerSky = {}
TowerSky.__index = TowerSky

function TowerSky.new(parent, tower)
	local self = setmetatable({}, TowerSky)
	self.tower = tower
	self.map = tower.map
	self.sprites = tower.sprites
	self.hard = tower.def and tower.def.hard == true
	local v10 = if self.hard then v6 else v
	local v11 = if self.hard then clones else v2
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
		BackgroundColor3 = v10[1][2],
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = self.gui
	})

	TowerMap.ensureStep(self.map, 410)
	self.keys = {}

	for _, v12 in v10 do
		table.insert(self.keys, { y = self:stepY(v12[1]), color = v12[2] })
	end

	local snowFullY = self:stepY(180)
	local snowGoneY = self:stepY(260)
	self.snowFullY = snowFullY
	self.snowGoneY = snowGoneY
	local art = self:art("tower_skyblend")

	if art and art.frames and art.frames[1] then
		self.blend = {
			sprite = art,
			w = art.frames[1][3],
			h = art.frames[1][4],
			cols = 0,
			bands = {}
		}

		for i = 2, #self.keys do
			local v12 = {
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

			v12.scale = Create("UIScale", { Parent = v12.holder })
			table.insert(self.blend.bands, v12)
		end
	end

	self.snow = {}

	if self.hard then
		self:buildHardSnow()
	end

	for i = 1, self.hard and 0 or LowEnd.pick(v3[1], v3[2], v3[3]) do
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

	for _, def in v11 do
		local art2 = self:art(def.sprite)

		if not (art2 and art2.frames and art2.frames[1]) then
			continue
		end

		local v12 = {
			def = def,
			sprite = art2,
			w = art2.frames[1][3],
			h = art2.frames[1][4],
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

		v12.fromY = fromY
		local fullY

		if def.from and def.from > 0 then
			fullY = self:stepY(def.from + (def.fade or 0))
		end

		v12.fullY = fullY
		local toY

		if def.to then
			toY = self:stepY(def.to)
		end

		v12.toY = toY
		local goneY

		if def.to then
			goneY = self:stepY(def.to + (def.fade or 0))
		end

		v12.goneY = goneY
		v12.slots = {}

		v12.root = Create("Frame", {
			Name = def.sprite,
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = (def.z or 1) + count,
			Parent = self.gui
		})

		v12.scale = Create("UIScale", { Parent = v12.root })
		local v13 = def.tileX and 3 or 1
		local v14 = def.tileY and 3 or 1

		for i = 1, v13 do
			for j = 1, v14 do
				local slot = self.sprites.slot(v12.root, 1)
				local v15 = not def.tileX and 0 or (i - 2) * v12.w
				local v16 = not def.tileY and 0 or (j - 2) * v12.h
				self.sprites:apply(slot, art2, 1, false, 1, v15, v16)
				table.insert(v12.slots, slot)
			end
		end

		table.insert(self.pieces, v12)
	end

	return self
end

function TowerSky:art(p: string)
	local v10 = self.hard and self.sprites:get(p .. "_hard")

	if v10 then
		return v10
	end

	return self.sprites:get(p)
end

function TowerSky:buildHardSnow()
	local v10 = LowEnd.pick(v7[1], v7[2], v7[3])

	if v10 <= 0 then
		return
	end

	local gameGui = self.tower.gameGui
	local snowFront

	if gameGui then
		snowFront = Create("Frame", {
			Name = "TowerSnowFront",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 50,
			Parent = gameGui
		})
	end

	self.snowFront = snowFront

	for i = 1, v10 do
		local parent

		if self.snowFront and i % 6 == 0 then
			parent = self.snowFront
		else
			parent = self.gui
		end

		local cells = {}

		for j = 1, math.random(v9[1], v9[2]) do
			local backgroundColor = if j == 1 then color2 else color3
			table.insert(cells, Create("Frame", {
				Name = "Snow",
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = zIndex,
				Parent = parent
			}))
		end

		table.insert(self.snow, {
			cells = cells,
			size = math.random() < 0.3 and 2 or 1,
			x = nil,
			y = 0,
			fall = v8[1] + math.random() * (v8[2] - v8[1]),
			see = 1
		})
	end
end

function TowerSky:stepY(p: number)
	if p <= 0 then
		return 0
	end

	TowerMap.ensureStep(self.map, p)
	local v10 = self.map.stepRow[p]

	if v10 then
		return (v10 - 1) * tile
	end

	return 0
end

local function lerpColor(color4: Color3, color5: Color3, value: number)
	local lerped = color4:Lerp(color5, (math.clamp(value, 0, 1)))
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

	local v10 = self.map.startY + tile * 3 - screenSize.Y / 2 / view.scale
	local width = self.map.width
	local v11 = math.round(screenSize.X / 2)
	local v12 = math.round(screenSize.Y / 2)

	for _, piece in self.pieces do
		local def = piece.def
		local parallax = def.parallax or 1

		local v13 = if def.floor then v10 else piece.y
		local v14

		if self.tower.fitCameraX then
			v14 = self.tower:fitCameraX(width / 2)
		else
			v14 = width / 2
		end

		local v15

		if def.ax then
			v15 = width / 2 + (def.ax - 270) * unit
		else
			v15 = width / 2
		end

		local v16 = (v15 - v14 + (v14 - cameraX) * parallax) / unit
		local v17 = (piece.y - v13 + (v13 - cameraY) * parallax) / unit

		if def.tileX then
			v16 = (v16 + piece.w / 2) % piece.w - piece.w / 2
		end

		if def.tileY then
			v17 = (v17 + piece.h / 2) % piece.h - piece.h / 2
		end

		local v18 = not piece.fromY and 0
			or 1 - math.clamp(
				math.floor((piece.fromY - cameraY) / math.max(1, piece.fromY - piece.fullY) * 10) / 10,
				0,
				1
			)

		if piece.toY then
			v18 = math.max(
				v18,
				(math.clamp(math.floor((piece.toY - cameraY) / math.max(1, piece.toY - piece.goneY) * 10) / 10, 0, 1))
			)
		end

		if v18 ~= piece.see then
			piece.see = v18

			for _, slot in piece.slots do
				slot.label.ImageTransparency = v18
			end
		end

		if not (v18 < 1) then
			continue
		end

		if piece.scale.Scale ~= pixelStep then
			piece.scale.Scale = pixelStep
		end

		local udim = UDim2.fromOffset(v11 + math.round(v16) * pixelStep, v12 + math.round(v17) * pixelStep)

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
		local v10 = math.round(blend.sprite.anchor[1])
		local v11 = math.round(blend.sprite.anchor[2])

		for _, band in blend.bands do
			for _, slot in band.slots do
				slot.label:Destroy()
			end

			table.clear(band.slots)

			for i = 1, cols do
				local slot = self.sprites.slot(band.holder, 1)
				self.sprites:apply(slot, blend.sprite, 1, false, 1, (i - 1) * w + v10, v11)
				slot.label.ImageColor3 = band.color
				table.insert(band.slots, slot)
			end
		end
	end

	local v10 = math.round(vector2.Y / 2)
	local v11 = math.round(-p2 * 0.3 / p % w)

	for _, band in blend.bands do
		local v12 = v10 + (math.round((band.y - p3) * 0.3 / p) - math.floor(h / 2)) * scale

		if band.scale.Scale ~= scale then
			band.scale.Scale = scale
		end

		local udim = UDim2.fromOffset((v11 - w) * scale, v12)

		if band.holder.Position ~= udim then
			band.holder.Position = udim
		end

		local udim2 = UDim2.fromOffset(vector2.X, (math.clamp(v12, 0, vector2.Y)))

		if band.fill.Size ~= udim2 then
			band.fill.Size = udim2
		end
	end

	local v12 = p3 + vector2.Y / 2 / scale * p / 0.3
	local keys = self.keys
	local color4 = keys[1].color

	for i = 1, #keys do
		if v12 <= keys[i].y then
			color4 = keys[i].color
		end
	end

	return color4
end

function TowerSky:updateSnow(vector2: Vector2, p: number, p2: number, snowCameraX: number, snowCameraY: number)
	local snow = self.snow

	if #snow == 0 then
		return
	end

	local now = os.clock()
	local v10 = math.min(0.1, now - (self.snowClock or now))
	self.snowClock = now
	local snowCameraX2 = self.snowCameraX or snowCameraX
	local snowCameraY2 = self.snowCameraY or snowCameraY
	self.snowCameraX = snowCameraX
	self.snowCameraY = snowCameraY
	local v11 = -(snowCameraX - snowCameraX2) / p2 * 0.6
	local v12 = -(snowCameraY - snowCameraY2) / p2 * 0.6
	local v13 = vector2.X / 2 / p + 6
	local v14 = vector2.Y / 2 / p + 6

	local v15 = math.clamp((snowCameraY - self.snowGoneY) / math.max(1, self.snowFullY - self.snowGoneY), 0, 1)
	local v16 = math.floor(#snow * v15 + 0.5)
	local v17 = math.round(vector2.X / 2)
	local v18 = math.round(vector2.Y / 2)

	if self.hard then
		for _, v19 in snow do
			if not v19.x then
				v19.x = (math.random() * 2 - 1) * v13
				v19.y = (math.random() * 2 - 1) * v14
			end

			v19.x += v19.fall * 1.6 * v10 + v11
			v19.y += v19.fall * v10 + v12

			if v14 < v19.y then
				v19.y -= v14 * 2
				v19.x = (math.random() * 2 - 1) * v13
			elseif v19.y < -v14 then
				v19.y += v14 * 2
			end

			if v13 < v19.x then
				v19.x -= v13 * 2
			elseif v19.x < -v13 then
				v19.x += v13 * 2
			end

			if v19.see ~= 0.3 then
				v19.see = 0.3

				for _, cell in v19.cells do
					cell.BackgroundTransparency = 0.3
				end
			end

			local v20 = v19.size * p
			local udim = UDim2.fromOffset(v20, v20)
			local x = math.round(v19.x)
			local y = math.round(v19.y)

			for k, cell in v19.cells do
				local v21 = k - 1
				local udim2 = UDim2.fromOffset(
					v17 + (x - math.round(v21 * 1.6 / 1.886796226411321 * 1.2)) * p,
					v18 + (y - math.round(v21 / 1.886796226411321 * 1.2)) * p
				)

				if cell.Size ~= udim then
					cell.Size = udim
				end

				if cell.Position ~= udim2 then
					cell.Position = udim2
				end
			end
		end
	else
		for k, v19 in snow do
			if not v19.x then
				v19.x = (math.random() * 2 - 1) * v13
				v19.y = (math.random() * 2 - 1) * v14
			end

			v19.x += v10 * -2.5 + v11
			v19.y += v19.fall * v10 + v12

			if v14 < v19.y then
				v19.y -= v14 * 2
				v19.x = (math.random() * 2 - 1) * v13
			elseif v19.y < -v14 then
				v19.y += v14 * 2
			end

			if v13 < v19.x then
				v19.x -= v13 * 2
			elseif v19.x < -v13 then
				v19.x += v13 * 2
			end

			local v20 = k <= v16 and 0 or 1
			local frame = v19.frame

			if v20 ~= v19.see then
				v19.see = v20
				frame.BackgroundTransparency = v20
			end

			if not (v20 < 1) then
				continue
			end

			local v21 = v19.size * p
			local udim = UDim2.fromOffset(v21, v21)

			if frame.Size ~= udim then
				frame.Size = udim
			end

			local v22 = v19.x + math.sin(now * v19.speed + v19.phase) * 4
			local udim2 = UDim2.fromOffset(v17 + math.round(v22) * p, v18 + math.round(v19.y) * p)

			if frame.Position ~= udim2 then
				frame.Position = udim2
			end
		end
	end
end

function TowerSky.destroy(data)
	data.gui:Destroy()

	if data.snowFront then
		data.snowFront:Destroy()
	end

	table.clear(data.pieces)
end

return TowerSky