local Glow = require(script.Parent.Glow)
local Haptics = require(script.Parent.Parent.Haptics)
local LowEnd = require(script.Parent.Parent.LowEnd)
local v = {}
local Pool = require(script.Parent.Parent.Util.Pool)
local Shapes = require(script.Parent.Parent.Shapes)
local Sounds = require(script.Parent.Parent.Sounds)
local Sprites = require(script.Parent.Sprites)

local v2 = { 0.05, 0.18 }
local v3 = { 0.6, 4 }

local MapSubway = {}
MapSubway.__index = MapSubway

function MapSubway.new(pixelMap)
	local object = setmetatable({}, MapSubway)
	local sprites = pixelMap.sprites
	object.pixelMap = pixelMap
	object.sprites = sprites
	object.matchView = pixelMap.matchView
	object.layers = pixelMap.layers
	object.pillars = {}
	object.nearby = {}
	object.flickers = {}
	object.random = Random.new()

	local v4 = sprites:get(`map_{pixelMap.map.art or pixelMap.map.id}_lights`)
	local fxSubwayFlicker = sprites:get("fx_subway_flicker")
	local flicker = v4 and v4.points and v4.points.flicker

	if pixelMap.night and fxSubwayFlicker and flicker then
		for _, v5 in flicker do
			local holder = sprites:holder(object.layers.Night, 4)
			holder.Position = UDim2.fromScale(
				sprites:snap(pixelMap.left + v5[1] * sprites.unit),
				sprites:snap(pixelMap.top + v5[2] * sprites.unit)
			)

			local slot = Sprites.slot(holder, 1)
			sprites:apply(slot, fxSubwayFlicker, 2)
			table.insert(object.flickers, {
				slot = slot,
				on = false,
				timer = object.random:NextNumber(0, v3[2])
			})
		end
	end

	object.flicker = fxSubwayFlicker

	if pixelMap.map.doorTell then
		object:createTrain(pixelMap)
	end

	return object
end

local color = Color3.fromRGB(70, 80, 96)
local color2 = Color3.fromRGB(235, 60, 60)
local color3 = Color3.fromRGB(14, 14, 20)

local vector2 = Vector2.new(70, 46)
local color4 = Color3.fromRGB(30, 34, 48)
local color5 = Color3.fromRGB(70, 110, 80)

local v4 = { 0, 0.5, 1 }

local v5 = { 5, 11 }
local v6 = { 3, 6 }
local v7 = { 0.08, 0.06, 0.1, 0.05, 0.14 }
local v8 = { 1.2, 3.5 }
local v9 = { 0.08, 0.4 }
local v10 = { 3, 7 }

local function trainBox(parent, data, backgroundColor: Color3, zIndex: number)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(data.x, data.y)
	frame.Size = UDim2.fromScale(data.w, data.h)
	frame.BackgroundColor3 = backgroundColor
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	frame.Parent = parent
	return frame
end

local function between(list) -- 8 equivalent calls inferred from this helper
	return list[1] + math.random() * (list[2] - list[1])
end

function MapSubway:createTrain(p)
	local map = p.map
	local v11 = nil

	for _, v12 in map.props do
		if v12.kind == "Train" then
			v11 = v12
		end
	end

	if not v11 then
		return
	end

	self.openDoors = {}
	self.litCount = -1
	self.swayAt = 0
	self.trainTime = 0
	local art = map.art or map.id
	local v12 = self.sprites:get(`map_{art}_floor`)
	local points = v12 and v12.points
	self.art = art

	if points and points.doors and self.sprites:get(`map_{art}_door`) then
		self:createNeonTrain(p, points)
	else
		self:createTrainBoxes(p, v11)
	end
end

function MapSubway:createTrainBoxes(p, data)
	local map = p.map
	local structures = self.layers.Structures
	local v11 = math.floor((data.y + data.h / 2) / 4) + 100 + 2
	self.doors = {}

	for k, door in map.doors do
		local prop = door.prop

		if not prop then
			continue
		end

		local frame = trainBox(structures, prop, color, v11 + 1)
		self.doors[k] = {
			frame = frame,
			prop = prop,
			alertUntil = 0,
			openUntil = 0,
			state = "closed"
		}
	end

	local prop = map.bossDoor and map.bossDoor.prop

	if prop then
		self.bossDoor = {
			frame = trainBox(structures, prop, color, v11 + 1),
			prop = prop,
			state = "closed"
		}
	end

	local tileSize = map.tileSize
	local v12 = data.x - data.w / 2
	local v13 = data.y - data.h / 2
	self.cars = {}

	for i = 1, 3 do
		local v14 = v12 + (i - 1) * 16 * tileSize
		local v15 = 15 * tileSize
		local v16 = {}

		for j = 1, 4 do
			local frame = trainBox(structures, {
				x = v14 + (j - 0.5) * v15 / 4,
				y = v13 + tileSize * 1.2,
				w = vector2.X,
				h = vector2.Y
			}, color4, v11 + 1)
			local figure = trainBox(frame, { x = 0.5, y = 0.62, w = 0.32, h = 0.76 }, color5, v11 + 2)
			figure.Visible = false
			v16[j] = { frame = frame, figure = figure, lit = false }
		end

		self.cars[i] = v16
	end

	local car = self.cars[2]
	self.bigFigure = trainBox(structures, {
		x = (car[2].frame.Position.X.Scale + car[3].frame.Position.X.Scale) / 2,
		y = v13 + tileSize * 1.2,
		w = vector2.X * 2.6,
		h = vector2.Y * 1.1
	}, Color3.fromRGB(150, 40, 40), v11 + 3)
	self.bigFigure.Visible = false
end

function MapSubway:createNeonTrain(data, neonFloor)
	local sprites = self.sprites
	local art = self.art
	local unit = sprites.unit
	local night = data.night
	local v11

	if night then
		v11 = self.layers.Night
	else
		v11 = self.layers.Structures
	end

	local v12 = data.top + 7 * data.size
	local v13 = night and 5 or math.floor(v12 / 4) + 100 + 2
	self.neon = true
	self.neonFloor = neonFloor
	local function overlay(x: number, y: number, p: number?)
		local holder = sprites:holder(v11, p or v13)
		local udim = UDim2.fromScale(sprites:snap(data.left + x * unit), sprites:snap(data.top + y * unit))
		holder.Position = udim
		local slot = Sprites.slot(holder, 1)
		Pool.hide(holder)
		return {
			holder = holder,
			slot = slot,
			spot = udim,
			shown = false,
			frame = 0
		}
	end

	self.doorSprite = sprites:get(`map_{art}_door`)
	self.bossSprite = sprites:get(`map_{art}_bossdoor`)
	self.winSprite = sprites:get(`map_{art}_winsil`)
	self.redSprite = sprites:get(`map_{art}_winred`)
	self.night = night

	self.doors = {}

	for _, door in neonFloor.doors do
		local v14 = overlay(door.x, door.y)
		v14.alertUntil = 0
		v14.openUntil = 0
		v14.state = "closed"
		v14.glow = { glow = Glow.label(v14.holder, 0) }
		v14.lamp = door.lamp and { door.lamp[1] - door.x + 0.5, door.lamp[2] - door.y + 0.5 }
		self.doors[door.index] = v14
	end

	if neonFloor.bossDoor and self.bossSprite then
		local bossDoor = neonFloor.bossDoor
		local bossDoor2 = overlay(bossDoor.x, bossDoor.y)
		bossDoor2.state = "closed"
		bossDoor2.glow = {
			glow = Glow.label(bossDoor2.holder, 0)
		}
		bossDoor2.lamp = bossDoor.lamp and { bossDoor.lamp[1] - bossDoor.x + 0.5, bossDoor.lamp[2] - bossDoor.y + 0.5 }
		self.bossDoor = bossDoor2
	end

	self.cars = { {}, {}, {} }

	for _, v14 in neonFloor.windows or {} do
		local v15 = overlay(v14.x, v14.y)
		v15.lit = false
		v15.car = v14.car
		table.insert(self.cars[v14.car], v15)
	end

	self.ads = {}

	for _, v14 in neonFloor.ads or {} do
		local sprite = v14.sprite and sprites:get(v14.sprite)

		if not sprite then
			continue
		end

		local v15 = overlay(v14.x, v14.y)
		v15.sprite = sprite
		table.insert(self.ads, v15)
	end

	self.adAt = between(v5) -- inferred equivalent call
	self.lampSprite = sprites:get(`map_{art}_lampoff`)
	self.lamps = {}

	if self.lampSprite then
		for _, v14 in neonFloor.lamps or {} do
			table.insert(self.lamps, overlay(v14.x, v14.y))
		end
	end

	self.lampAt = between(v8) -- inferred equivalent call

	local v14 = {}

	for _, v15 in neonFloor.tall or {} do
		table.insert(v14, {
			rect = { v15.x, v15.y, v15.w, v15.h },
			glows = {}
		})
	end

	local glow = neonFloor.glow or {}
	local v15 = if night then self.layers.Night else self.layers.Aura
	local subwayNeon = sprites:holder(v15, night and 6 or 1)
	subwayNeon.Name = "SubwayNeon"
	subwayNeon.Position = UDim2.fromScale(sprites:snap(data.left), sprites:snap(data.top))
	local reduced = LowEnd.reduced()

	for k, v16 in glow do
		if not (not reduced or k % 2 ~= 0) then
			continue
		end

		local v17 = nil

		for _, v18 in v14 do
			local rect = v18.rect

			if not (v16.x >= rect[1] and v16.x < rect[1] + rect[3] and v16.y >= rect[2] and v16.y < rect[2] + rect[4]) then
				continue
			end

			v17 = v18
		end

		if v17 then
			table.insert(v17.glows, v16)
		else
			local color6 = v16.color
			Glow.attach(
				subwayNeon,
				"subwayNeon",
				v16.r * 1.6,
				Color3.fromRGB(color6[1], color6[2], color6[3]),
				v16.x + 0.5,
				v16.y + 0.5
			)
		end
	end

	for _, v16 in v14 do
		self:createTall(data, v16.rect, v16.glows)
	end
end

function MapSubway:createTall(data, list, items)
	local sprites = self.sprites
	local unit = sprites.unit
	local item = list[1]
	local item2 = list[2]
	local item3 = list[3]
	local item4 = list[4]
	local function cutOf(p)
		local frame = p.frames[1]
		return {
			sheet = p.sheet,
			frames = {
				{
					frame[1] + item,
					frame[2] + item2,
					item3,
					item4
				}
			},
			anchor = { 0, item4 }
		}
	end

	local v11 = sprites:get(`map_{self.art}_floor`)
	local v12 = data.top + (item2 + item4) * unit
	local subwayTall = sprites:holder(self.layers.Players)
	subwayTall.Name = "SubwayTall"
	subwayTall.ZIndex = Shapes.depth(v12)
	subwayTall.Position = UDim2.fromScale(sprites:snap(data.left + item * unit), sprites:snap(v12))
	local slot = Sprites.slot(subwayTall, 1)
	sprites:apply(slot, cutOf(v11), 1)
	local v13 = {
		x = data.left + (item + item3 / 2) * unit,
		halfW = item3 * unit / 2,
		back = v12,
		bottom = v12,
		visualTop = data.top + item2 * unit,
		fade = 0,
		parts = { slot.label }
	}

	local v14 = data.night and sprites:get(`map_{self.art}_lights`)

	if data.night then
		local nightShade = Instance.new("Frame")
		nightShade.Name = "NightShade"
		nightShade.BorderSizePixel = 0
		nightShade.BackgroundTransparency = 1
		nightShade.Size = UDim2.fromOffset(item3, item4)
		nightShade.Position = UDim2.fromOffset(0, -item4)
		nightShade.ZIndex = 2
		nightShade.Parent = subwayTall
		v13.shade = nightShade

		if v14 then
			local slot2 = Sprites.slot(subwayTall, 3)
			sprites:apply(slot2, cutOf(v14), 1)
			table.insert(v13.parts, slot2.label)
		end
	end

	for _, item5 in items do
		local color6 = item5.color
		local v15 = Glow.attach(
			subwayTall,
			"subwayNeon",
			item5.r * 1.6,
			Color3.fromRGB(color6[1], color6[2], color6[3]),
			item5.x - item + 0.5,
			item5.y - (item2 + item4) + 0.5
		)

		if v15 then
			v15.ZIndex = 4
		end
	end

	table.insert(self.pillars, v13)
end

function MapSubway:shadeTall(p)
	local night = self.matchView.night
	local cover = night and night.cover

	if not cover then
		return
	end

	local shade = p.shade
	local backgroundTransparency = 1 - (1 - cover.BackgroundTransparency) * (1 - p.fade)

	if shade.BackgroundTransparency ~= backgroundTransparency then
		shade.BackgroundTransparency = backgroundTransparency
	end

	if shade.BackgroundColor3 ~= cover.BackgroundColor3 then
		shade.BackgroundColor3 = cover.BackgroundColor3
	end
end

local function showFrame(sprites, state, sprite, frame: number)
	if frame == state.frame and sprite == state.sprite then
		return
	end

	state.frame = frame
	state.sprite = sprite

	if frame == 0 then
		if state.shown then
			state.shown = false
			Pool.hide(state.holder)
		end
	else
		sprites:apply(state.slot, sprite, frame)

		if not state.shown then
			state.shown = true
			Pool.show(state.holder, state.spot)
		end
	end
end

function MapSubway:onWave(p)
	if not self.cars then
		return
	end

	self.openDoors = {}

	for _, v11 in p.doors or {} do
		self.openDoors[v11] = true
	end

	self.litCount = -1

	if p.bossTell and self.bossDoor then
		self.bossKnock = { start = self.trainTime, bangs = 0, tell = p.bossTell }

		if self.bigFigure then
			self.bigFigure.Visible = true
		end
	end
end

function MapSubway.onDoorOpen(p, p2)
	local v11 = p.doors and p.doors[p2.door]

	if not v11 then
		return
	end

	v11.alertStart = p.trainTime
	v11.alertUntil = p.trainTime + (p2.delay or 0.5)
	v11.openUntil = v11.alertUntil + 1.2
end

function MapSubway:onBossDoor(_)
	local bossDoor = self.bossDoor

	if not bossDoor then
		return
	end

	self.bossKnock = nil

	if self.bigFigure then
		self.bigFigure.Visible = false
		bossDoor.frame.BackgroundColor3 = color3
		bossDoor.frame.Rotation = 0
	else
		showFrame(self.sprites, bossDoor, self.bossSprite, math.min(5, #self.bossSprite.frames))
		Glow.off(bossDoor.glow)
	end

	self.litCount = -1
	bossDoor.openUntil = self.trainTime + 2.4
	self.matchView:shake(9)
	Sounds.play("SmallExplosion", 0.8, 0.7)
	Haptics.play("boom", 1)
end

function MapSubway:updateWindows()
	local matchView = self.matchView
	local remaining = matchView.remaining or 0
	local snapEnemies = matchView.snapEnemies or 0
	local v11 = #self.cars[1] + #self.cars[3]
	local litCount = math.clamp(math.ceil(math.max(0, remaining - snapEnemies) / 5), 0, v11)
	local bossLit = self.bossKnock ~= nil

	if litCount == self.litCount and bossLit == self.bossLit then
		return
	end

	self.litCount = litCount
	self.bossLit = bossLit

	local function open(p: number): boolean -- 1 equivalent call inferred from this helper
		local v12 = p == 1 and 1 or 3
		return self.openDoors[v12] == true or self.openDoors[v12 + 1] == true
	end

	local v12 = {}

	for _, v13 in { 1, 3 } do
		if open(v13) then -- inferred equivalent call
			table.insert(v12, v13)
		end
	end

	for _, v13 in { 1, 3 } do
		local v14 = v13 == 1 and 1 or 3

		if self.openDoors[v14] ~= true and self.openDoors[v14 + 1] ~= true then
			table.insert(v12, v13)
		end
	end

	for _, car in self.cars do
		for _, v13 in car do
			v13.lit = false
		end
	end

	for _, v13 in v12 do
		for _, v14 in self.cars[v13] do
			if not (litCount > 0) then
				continue
			end

			v14.lit = true
			litCount -= 1
		end
	end

	if self.neon and bossLit then
		for _, v13 in self.cars[2] do
			v13.lit = true
		end
	end

	for k, car in self.cars do
		for _, v13 in car do
			if self.neon then
				local v14 = self.night

				if not v14 then
					v14 = k == 2 and bossLit
				end

				local v15

				if v14 then
					v15 = self.redSprite
				else
					v15 = self.winSprite
				end

				local frame = not v13.lit and 0 or v14 and 2 or math.random(1, #v15.frames)
				showFrame(self.sprites, v13, v15, frame)
			elseif v13.figure.Visible ~= v13.lit then
				v13.figure.Visible = v13.lit
			end
		end
	end
end

function MapSubway:doorFrame(data, p: number): number
	if p < data.alertUntil then
		local v11 = p - (data.alertStart or p)

		if data.alertUntil - p < 0.12 then
			return 5
		end

		if v11 < 0.07 then
			return 2
		end

		return if math.floor(v11 / 0.07) % 2 == 0 then 3 else 4
	else
		return if p < data.openUntil then 6 else 0
	end
end

function MapSubway:updateTrain(p: number)
	self.trainTime += p
	local trainTime = self.trainTime
	local sprites = self.sprites
	self:updateWindows()

	if self.swayAt <= trainTime then
		self.swayAt = trainTime + 0.7

		for _, car in self.cars do
			for _, v11 in car do
				if not v11.lit then
					continue
				end

				if self.neon then
					if v11.sprite == self.winSprite then
						showFrame(sprites, v11, self.winSprite, math.random(1, #self.winSprite.frames))
					end
				else
					v11.figure.Position = UDim2.fromScale(0.5 + (math.random() - 0.5) * 0.4, 0.62)
				end
			end
		end
	end

	for _, door in self.doors do
		local state = trainTime < door.alertUntil and "alert" or trainTime < door.openUntil and "open" or "closed"

		if self.neon then
			showFrame(sprites, door, self.doorSprite, self:doorFrame(door, trainTime))

			if state ~= door.state and door.lamp then
				if state == "alert" and Glow.take(door.glow, "subwayAlert") then
					Glow.round(door.glow, 16, color2, door.lamp[1], door.lamp[2])
				elseif state ~= "alert" then
					Glow.off(door.glow)
				end
			end
		elseif state == "alert" then
			local v11 = math.floor(trainTime / 0.08) % 2 == 0
			local frame = door.frame
			local backgroundColor = if v11 then color2 else color
			frame.BackgroundColor3 = backgroundColor
			door.frame.Position = UDim2.fromScale(door.prop.x + (v11 and 2 or -2), door.prop.y)
		elseif state ~= door.state then
			local frame = door.frame
			local backgroundColor

			if state == "open" then
				backgroundColor = color3
			else
				backgroundColor = color
			end

			frame.BackgroundColor3 = backgroundColor
			door.frame.Position = UDim2.fromScale(door.prop.x, door.prop.y)
		end

		door.state = state
	end

	local bossKnock = self.bossKnock
	local bossDoor = self.bossDoor

	if bossKnock and bossDoor then
		local v11 = trainTime - bossKnock.start
		local v12 = v4[bossKnock.bangs + 1]

		if v12 and v12 <= v11 then
			bossKnock.bangs += 1
			self.matchView:shake(4 + bossKnock.bangs)
			Sounds.play("AbomSmash", 0.9, 0.7)
			Haptics.play("boom", 0.6)

			if self.neon then
				showFrame(sprites, bossDoor, self.bossSprite, math.min(1 + bossKnock.bangs, 3))

				if bossDoor.lamp and Glow.take(bossDoor.glow, "subwayAlert") then
					Glow.round(bossDoor.glow, 24, color2, bossDoor.lamp[1], bossDoor.lamp[2])
				end
			else
				bossDoor.frame.BackgroundColor3 = color2
			end

			bossDoor.flashUntil = trainTime + 0.12
		end

		if bossDoor.flashUntil and bossDoor.flashUntil <= trainTime then
			bossDoor.flashUntil = nil

			if self.neon then
				Glow.off(bossDoor.glow)
			else
				bossDoor.frame.BackgroundColor3 = color
			end
		end

		if v11 >= 1.5 then
			if self.neon then
				showFrame(sprites, bossDoor, self.bossSprite, math.min(4, #self.bossSprite.frames))
			elseif bossDoor.frame.Rotation == 0 then
				bossDoor.frame.Rotation = 4
			end
		end

		if bossKnock.tell + 3 < v11 then
			self.bossKnock = nil

			if self.neon then
				local bossSprite = self.bossSprite

				if bossDoor.frame ~= 0 or bossSprite ~= bossDoor.sprite then
					bossDoor.frame = 0
					bossDoor.sprite = bossSprite

					if bossDoor.shown then
						bossDoor.shown = false
						Pool.hide(bossDoor.holder)
					end
				end

				Glow.off(bossDoor.glow)
			else
				self.bigFigure.Visible = false
				bossDoor.frame.Rotation = 0
			end
		end
	elseif bossDoor and bossDoor.openUntil and bossDoor.openUntil <= trainTime then
		bossDoor.openUntil = nil

		if self.neon then
			local bossSprite = self.bossSprite

			if bossDoor.frame ~= 0 or bossSprite ~= bossDoor.sprite then
				bossDoor.frame = 0
				bossDoor.sprite = bossSprite

				if bossDoor.shown then
					bossDoor.shown = false
					Pool.hide(bossDoor.holder)
				end
			end
		else
			bossDoor.frame.BackgroundColor3 = color
		end
	end

	if self.neon and not LowEnd.low() then
		self:updateNeon(trainTime)
	end
end

function MapSubway:updateNeon(p: number)
	local sprites = self.sprites

	if #self.ads > 0 then
		if self.adAt <= p and not self.adBusy then
			local ad = self.ads[math.random(1, #self.ads)]

			if math.random() < 0.65 then
				local untilAt = p + between(v6) -- inferred equivalent call

				ad.mode = "swap"
				ad.untilAt = untilAt
			else
				local untilAt = p + v7[1]
				ad.mode = "flicker"
				ad.step = 1
				ad.untilAt = untilAt
			end

			self.adBusy = ad
		end

		local adBusy = self.adBusy

		if adBusy then
			if adBusy.mode == "swap" then
				showFrame(sprites, adBusy, adBusy.sprite, p < adBusy.untilAt and 1 or 0)
			else
				while adBusy.untilAt <= p and adBusy.step <= #v7 do
					adBusy.step += 1
					adBusy.untilAt += v7[adBusy.step] or 0
				end

				local v11 = adBusy.step <= #v7 and adBusy.step % 2 == 1
				showFrame(sprites, adBusy, adBusy.sprite, not v11 and 0 or math.min(2, #adBusy.sprite.frames))
			end

			if adBusy.untilAt <= p and (adBusy.mode == "swap" or adBusy.step > #v7) then
				local sprite = adBusy.sprite

				if adBusy.frame ~= 0 or sprite ~= adBusy.sprite then
					adBusy.frame = 0
					adBusy.sprite = sprite

					if adBusy.shown then
						adBusy.shown = false
						Pool.hide(adBusy.holder)
					end
				end

				self.adBusy = nil
				self.adAt = p + between(v5) -- inferred equivalent call
			end
		end
	end

	if #self.lamps > 0 then
		local lampOff = self.lampOff

		if lampOff and lampOff.untilAt <= p then
			local lampSprite = self.lampSprite

			if lampOff.frame ~= 0 or lampSprite ~= lampOff.sprite then
				lampOff.frame = 0
				lampOff.sprite = lampSprite

				if lampOff.shown then
					lampOff.shown = false
					Pool.hide(lampOff.holder)
				end
			end

			self.lampOff = nil
			self.lampAt = p + between(v8) -- inferred equivalent call
		elseif not lampOff and self.lampAt <= p then
			local lamp = self.lamps[math.random(1, #self.lamps)]
			lamp.untilAt = p + between(v9) -- inferred equivalent call
			local lampSprite = self.lampSprite

			if lamp.frame ~= 1 or lampSprite ~= lamp.sprite then
				lamp.frame = 1
				lamp.sprite = lampSprite

				sprites:apply(lamp.slot, lampSprite, 1)

				if not lamp.shown then
					lamp.shown = true
					Pool.show(lamp.holder, lamp.spot)
				end
			end

			self.lampOff = lamp
		end
	end

	for _, pillar in self.pillars do
		local neon = pillar.neon

		if not neon then
			continue
		end

		pillar.nextAt = pillar.nextAt or p + between(v10) -- inferred equivalent call
		local frame = 1

		if pillar.nextAt <= p then
			local v11 = p - pillar.nextAt

			if v11 < 0.8 then
				frame = 2
			elseif v11 < 0.9 then
				frame = 3
			else
				pillar.nextAt = p + between(v10) -- inferred equivalent call
			end
		end

		if frame == pillar.frame then
			continue
		end

		pillar.frame = frame
		sprites:apply(pillar.slot, neon, (math.min(frame, #neon.frames)))
	end
end

function MapSubway.prop(data, data2, _: string, p): boolean
	if data.neonFloor and data2.kind ~= "Pillar" then
		return true
	end

	if data2.kind ~= "Pillar" then
		return false
	end

	local sprites = data.sprites
	local neon

	if data.neonFloor and data.neonFloor.pillars then
		local v11 = 1e999
		local v12 = nil

		for _, pillar in data.neonFloor.pillars do
			local v13 = math.abs(data.pixelMap.left + pillar.x * sprites.unit - (data2.x - data2.w / 2))

			if not (v13 < v11) then
				continue
			end

			v12 = pillar
			v11 = v13
		end

		neon = v12 and sprites:get(`prop_NeonPillar_{v12.kind}`)

		if neon then
			p = neon
		end
	end

	local bottom = data2.y + data2.h / 2
	local pillar = sprites:holder(data.layers.Players)
	pillar.Name = "Pillar"
	pillar.ZIndex = Shapes.depth(bottom)
	pillar.Position = UDim2.fromScale(sprites:snap(data2.x - data2.w / 2), sprites:snap(bottom))
	local v11 = {
		x = data2.x,
		halfW = data2.w / 2,
		back = data2.y - data2.h / 2,
		bottom = bottom,
		fade = 0
	}

	if p then
		local slot = Sprites.slot(pillar, 1)
		sprites:apply(slot, p, 1)
		v11.label = slot.label
		v11.slot = slot
		v11.neon = neon
		v11.frame = 1
		v11.visualTop = bottom - p.anchor[2] * sprites.unit
	else
		local frame = Instance.new("Frame")
		local v12 = sprites:px(data2.w)
		local v13 = sprites:px(129)
		frame.Size = UDim2.fromOffset(v12, v13)
		frame.Position = UDim2.fromOffset(0, -v13)
		frame.BackgroundColor3 = Color3.fromRGB(190, 184, 170)
		frame.BorderSizePixel = 0
		frame.Parent = pillar
		v11.frame = frame
		v11.visualTop = bottom - 129
	end

	table.insert(data.pillars, v11)
	return true
end

function MapSubway:pillarCovers(data): boolean
	local matchView = self.matchView
	local players = matchView.players

	if players then
		for _, view in players.views do
			if
				view.ready
				and not view.hidden
				and math.abs(view.x - data.x) < data.halfW + 22
				and view.y <= data.back
				and view.y > data.visualTop
			then
				return true
			end
		end
	end

	local enemies = matchView.enemies

	if not enemies then
		return false
	end

	local midpoint = (data.visualTop + data.bottom) / 2

	for i = 1, enemies.hash:query(data.x, midpoint, (data.bottom - data.visualTop) / 2 + 60, self.nearby) do
		local v11 = self.nearby[i]

		if
			math.abs(v11.x - data.x) < data.halfW + v11.radius
			and v11.y > data.visualTop
			and v11.y - v11.radius * 2.4 < data.bottom
		then
			return true
		end
	end

	return false
end

function MapSubway:update(p: number, _: number, _: number)
	if self.cars then
		self:updateTrain(p)
	end

	for _, pillar in self.pillars do
		local v11 = self:pillarCovers(pillar) and 0.6 or 0

		if pillar.fade ~= v11 then
			pillar.fade += math.clamp(v11 - pillar.fade, p * -6, p * 6)

			if pillar.parts then
				for _, part in pillar.parts do
					part.ImageTransparency = pillar.fade
				end
			elseif pillar.label then
				pillar.label.ImageTransparency = pillar.fade
			else
				pillar.frame.BackgroundTransparency = pillar.fade
			end
		end

		if pillar.shade then
			self:shadeTall(pillar)
		end
	end

	local v11 = if LowEnd.low() then v else self.flickers

	for _, v12 in v11 do
		v12.timer -= p

		if not (v12.timer <= 0) then
			continue
		end

		v12.on = not v12.on
		local timer

		if v12.on then
			timer = self.random:NextNumber(v2[1], v2[2])
		else
			timer = self.random:NextNumber(v3[1], v3[2])
		end

		v12.timer = timer

		self.sprites:apply(v12.slot, self.flicker, v12.on and 1 or 2)
	end
end

return MapSubway