local Create = require(script.Parent.Parent.UI.Create)
local Sounds = require(script.Parent.Parent.Sounds)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)

local LabGunViews = {}
LabGunViews.__index = LabGunViews

LabGunViews.handlers = {
	Serum = "onSerum",
	SerumPop = "onSerumPop",
	Nails = "onNails",
	NailGone = "onNailGone",
	Shrink = "onShrink"
}

local color = Color3.fromRGB(255, 80, 200)
local color2 = Color3.fromRGB(255, 205, 240)

local color3 = Color3.fromRGB(220, 226, 236)
local color4 = Color3.fromRGB(40, 42, 54)

local color5 = Color3.fromRGB(200, 90, 255)
local color6 = Color3.fromRGB(120, 240, 255)

function LabGunViews.new(matchView)
	local object = setmetatable({}, LabGunViews)
	object.matchView = matchView
	local layers = matchView.view.layers
	object.marks = layers.Marks or layers.Aura
	object.effects = layers.Effects
	object.serum = {}
	object.serumOrder = 0
	object.serumCount = 0
	object.nails = {}
	object.shrunk = {}
	object.shrinkMarks = 0
	return object
end

function LabGunViews:now()
	return self.matchView.time
end

function LabGunViews:fx()
	local pixel = self.matchView.pixel
	return pixel and pixel.fx
end

function LabGunViews:sprite(p: string)
	local v = self:fx()
	return v and v.sprites:get(p)
end

function LabGunViews:enemy(p: number)
	return self.matchView.enemies.views[p]
end

local function sound(object, p: string, p2: number, p3: number, p4: number) -- 3 equivalent calls inferred from this helper
	Sounds.play(p, p4 * object.matchView:volumeAt(p2, p3))
end

function LabGunViews:dropSerum(p: number)
	local v = self.serum[p]

	if not v then
		return
	end

	if v.entry then
		self:fx():stop(v.entry)
	end

	if v.label then
		v.label:Destroy()
	end

	self.serum[p] = nil
	self.serumCount -= 1
end

function LabGunViews:onSerum(p)
	local untilTime = self:now() + (tonumber(p.time) or 3)
	local v = self:fx()
	local v2 = self:sprite("fx_syringe_stuck") ~= nil

	for _, v3 in p.ids or {} do
		local v4 = self.serum[v3]

		if v4 then
			v4.untilTime = untilTime
		else
			local enemy = self:enemy(v3)

			if enemy then
				if self.serumCount >= 40 then
					local v5 = 1e999
					local v6 = nil

					for k, v7 in self.serum do
						if not (v7.order < v5) then
							continue
						end

						v5 = v7.order
						v6 = k
					end

					if v6 then
						self:dropSerum(v6)
					end
				end

				self.serumOrder += 1
				local v5 = { untilTime = untilTime, order = self.serumOrder }

				if v2 and v then
					v5.entry = v:play("fx_syringe_stuck", enemy.x, enemy.y, {
						loop = true,
						z = 6,
						fps = 4
					})
				end

				if not v5.entry then
					local v6 = Create("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Size = UDim2.fromOffset(4, 9),
						BackgroundColor3 = color,
						BorderSizePixel = 0,
						Rotation = 35,
						ZIndex = 40,
						Parent = self.effects
					})

					Create("UIStroke", { Color = color4, Thickness = 1, Parent = v6 })
					Create("Frame", {
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromScale(0.5, 1),
						Size = UDim2.fromOffset(1, 5),
						BackgroundColor3 = color2,
						BorderSizePixel = 0,
						Parent = v6
					})

					v5.label = v6
				end

				self.serum[v3] = v5
				self.serumCount += 1
			end
		end
	end
end

function LabGunViews:onSerumPop(p)
	local list = p.list

	if typeof(list) ~= "table" then
		return
	end

	local v = self:fx()
	local effects = self.matchView.effects
	local sprite = self:sprite("fx_serum_burst")
	local v2 = sprite ~= nil
	local fps = (not sprite or typeof(sprite.fps) ~= "number") and 14 or sprite.fps

	for i = 1, #list - 2, 3 do
		local item = list[i]
		local item2 = list[i + 1]
		local item3 = list[i + 2]

		if not (item and item2 and item3) then
			break
		end

		if not (v2 and v and v:play("fx_serum_burst", item, item2 - 10, { z = 50, fps = fps })) then
			effects:ring(item, item2 - 6, item3 * 0.8, color)
			effects:sparks(item, item2 - 10, math.random() * 3.141592653589793 * 2, color2, 6)
			effects:bubble(item - 6, item2 - 14, color)
			effects:bubble(item + 5, item2 - 18, color)
		end

		if v and v.glowPulse then
			v:glowPulse(item, item2 - 10, 40, color, 0.25)
		end

		sound(self, "SerumPop", item, item2, 1) -- inferred equivalent call
	end
end

function LabGunViews:dropNail(p: number)
	local nail = self.nails[p]

	if not nail then
		return
	end

	if nail.holder then
		nail.holder:Destroy()
	end

	if nail.frame then
		nail.frame:Destroy()
	end

	self.nails[p] = nil
end

function LabGunViews:onNails(p)
	local list = p.list

	if typeof(list) ~= "table" then
		return
	end

	local now = self:now()
	local slot = self.matchView.slot
	local low = LowEnd.low()
	local pixel = self.matchView.pixel
	local sprites = pixel and pixel.sprites
	local fxNailFloor = sprites and sprites:get("fx_nail_floor")
	local v = self:fx()
	local v2 = self:sprite("fx_nail_land") ~= nil
	local count = 0

	for i = 1, #list - 4, 5 do
		local item = list[i]
		local item2 = list[i + 1]
		local item3 = list[i + 2]
		local item4 = list[i + 3]
		local item5 = list[i + 4]

		if not (item and item2 and item3 and item5) then
			break
		end

		self:dropNail(item)

		if not (not low or item4 == slot or item % 2 ~= 1) then
			continue
		end

		local v3 = {
			x = item2,
			y = item3,
			slot = item4,
			untilTime = now + item5,
			born = now,
			frameIndex = 1,
			low = low
		}

		if fxNailFloor then
			local holder = sprites:holder(self.marks, 6)
			holder.Position = UDim2.fromScale(sprites:snap(item2), sprites:snap(item3))
			local slot2 = Sprites.slot(holder, 1)
			sprites:apply(slot2, fxNailFloor, 1)
			v3.holder = holder
			v3.slotLabel = slot2
			v3.sprite = fxNailFloor
		else
			local v4 = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(item2, item3),
				Size = UDim2.fromOffset(5, 5),
				Rotation = 45,
				BackgroundColor3 = color3,
				BorderSizePixel = 0,
				ZIndex = 6,
				Parent = self.marks
			})

			Create("UIStroke", { Color = color4, Thickness = 1, Parent = v4 })
			v3.frame = v4
		end

		self.nails[item] = v3

		if not (count < 3) then
			continue
		end

		count += 1

		if not (v2 and v and v:play("fx_nail_land", item2, item3, { layer = "Marks", z = 7 })) then
			self.matchView.effects:dust(item2, item3, 10, color3)
		end

		sound(self, "NailStick", item2, item3, 1) -- inferred equivalent call
	end
end

function LabGunViews:onNailGone(p)
	for _, v in p.ids or {} do
		self:dropNail(v)
	end
end

function LabGunViews:updateNails(p: number)
	for k, nail in self.nails do
		local v = nail.untilTime - p

		if v <= 0 then
			self:dropNail(k)
		else
			local v2 = v < 0.5
			local v3 = v2 and math.floor(v * 16) % 2 == 0

			if nail.slotLabel then
				local frameIndex = math.min(
					v2 and 3 or not nail.low and (p - nail.born + k * 0.13) % 0.9 < 0.1 and 2 or 1,
					#nail.sprite.frames
				)

				if frameIndex ~= nail.frameIndex then
					nail.frameIndex = frameIndex
					self.matchView.pixel.sprites:apply(nail.slotLabel, nail.sprite, frameIndex)
				end

				local imageTransparency = v3 and 1 or v2 and 0.4 or 0

				if nail.slotLabel.label.ImageTransparency ~= imageTransparency then
					nail.slotLabel.label.ImageTransparency = imageTransparency
				end
			elseif nail.frame then
				local backgroundTransparency = v3 and 1 or v2 and 0.5 or 0

				if nail.frame.BackgroundTransparency ~= backgroundTransparency then
					nail.frame.BackgroundTransparency = backgroundTransparency
				end
			end
		end
	end
end

function LabGunViews:onShrink(data)
	local now = self:now()
	local untilTime = now + (tonumber(data.time) or 2)
	local scale = tonumber(data.scale) or 0.65
	local v = self:fx()
	local v2 = self:sprite("fx_shrink_hit") ~= nil
	local effects = self.matchView.effects
	local count = 0

	for _, v3 in data.ids or {} do
		local enemy = self:enemy(v3)

		if not enemy then
			continue
		end

		local v4 = self.shrunk[v3]

		if v4 then
			v4.untilTime = untilTime
		else
			local v5 = { startAt = now, untilTime = untilTime, scale = scale }
			self.shrunk[v3] = v5

			if count < 4 then
				count += 1
				local v6 = (enemy.radius or 14) * 1.2

				if not (v2 and v and v:play("fx_shrink_hit", enemy.x, enemy.y - v6, { z = 7 })) then
					effects:ring(enemy.x, enemy.y - v6, (enemy.radius or 14) * 1.4, color5)
				end

				sound(self, "ShrinkPop", enemy.x, enemy.y, 1) -- inferred equivalent call
			end

			if self.shrinkMarks < 40 then
				local mark = self:sprite("fx_shrink_mark") ~= nil
					and v
					and v:play("fx_shrink_mark", enemy.x, enemy.y, { loop = true, z = 8 })

				if mark then
					v5.mark = mark
				else
					local v6 = Create("Frame", {
						AnchorPoint = Vector2.new(0.5, 1),
						Size = UDim2.fromOffset(8, 4),
						BackgroundTransparency = 1,
						ZIndex = 41,
						Parent = self.effects
					})

					for i = -1, 1, 2 do
						local v7 = {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, i * 3, 0.5, 0),
							Size = UDim2.fromOffset(3, 3),
							Rotation = 45,
							BackgroundColor3 = 0,
							BorderSizePixel = 0,
							Parent = 0
						}
						local backgroundColor

						if i < 0 then
							backgroundColor = color5
						else
							backgroundColor = color6
						end

						v7.BackgroundColor3 = backgroundColor

						v7.Parent = v6
						Create("UIStroke", {
							Color = color4,
							Thickness = 1,
							Parent = Create("Frame", v7)
						})
					end

					v5.markFrame = v6
				end

				v5.counted = true
				self.shrinkMarks += 1
			end
		end
	end
end

function LabGunViews:endShrink(p: number, data, data2)
	if data.mark then
		self:fx():stop(data.mark)
	end

	if data.markFrame then
		data.markFrame:Destroy()
	end

	if data.counted then
		self.shrinkMarks -= 1
	end

	if data2 then
		if data2.figure.setBaseScale then
			data2.figure:setBaseScale(1)
		end

		local v = self:fx()

		if not (v and v:play("fx_shrink_end", data2.x, data2.y, { z = 7 })) then
			self.matchView.effects:puff(data2.x, data2.y - 8, 14, color6, 0.25)
		end
	end

	self.shrunk[p] = nil
end

function LabGunViews:updateShrink(p: number)
	for k, v in self.shrunk do
		local enemy = self:enemy(k)

		if enemy and not enemy.dead then
			local untilTime = v.untilTime

			if untilTime + 0.12 <= p then
				self:endShrink(k, v, enemy)
			else
				local v2

				if p < untilTime then
					v2 = math.min(1, (p - v.startAt) / 0.12)
				else
					v2 = 1 - (p - untilTime) / 0.12
				end

				local v3 = 1 + (v.scale - 1) * v2
				local figure = enemy.figure

				if figure.setBaseScale and math.abs((figure.baseScale or 1) - v3) > 0.01 then
					figure:setBaseScale(v3)
				end

				local v4 = (enemy.radius or 14) * 2.6 * (0.6 + 0.4 * v3)

				if v.mark then
					self:fx():move(v.mark, enemy.x, enemy.y - v4)
				elseif v.markFrame then
					v.markFrame.Position = UDim2.fromOffset(enemy.x, enemy.y - v4 + math.sin(p * 8 + k) * 1.5)
				end
			end
		else
			self:endShrink(k, v, nil)
		end
	end
end

function LabGunViews:update(_: number)
	local now = self:now()
	local v = nil

	for k, v2 in self.serum do
		local enemy = self:enemy(k)

		if enemy and not (enemy.dead or v2.untilTime <= now) then
			local radius = enemy.radius or 14
			local v3 = enemy.x + radius * 0.35
			local v4 = enemy.y - radius * 1.1

			if v2.entry then
				v = v or self:fx()
				v:move(v2.entry, v3, v4)
			elseif v2.label then
				v2.label.Position = UDim2.fromOffset(v3, v4)
			end
		else
			self:dropSerum(k)
		end
	end

	if next(self.nails) then
		self:updateNails(now)
	end

	if next(self.shrunk) then
		self:updateShrink(now)
	end
end

function LabGunViews:destroy()
	for k in self.serum do
		self:dropSerum(k)
	end

	for k in self.nails do
		self:dropNail(k)
	end

	for k, v in self.shrunk do
		self:endShrink(k, v, nil)
	end
end

return LabGunViews