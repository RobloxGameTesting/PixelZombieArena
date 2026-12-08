local LowEnd = require(script.Parent.Parent.LowEnd)
local Sprites = require(script.Parent.Sprites)

local trail2 = {
	step = 13,
	side = 2,
	life = 1.5,
	fade = 0.45,
	popTime = 0.08,
	jump = 40,
	perMax = 2,
	lowShare = 0.5,
	previewGap = 0.32,
	previewSteps = 2,
	previewStride = 4,
	previewSide = 3
}

local clone = table.clone(trail2)
clone.life = 0.75
clone.perMax = 1

local clone2 = table.clone(trail2)
clone2.frameTimes = { 0.08, 0.5, 0.95 }
clone2.fade = 0.8
clone2.fadeTo = 0.4
clone2.previewGap = 0.45
clone2.previewSteps = 3
clone2.previewStride = 7
clone2.previewFrom = 3
clone2.raise = 2
local v = {
	fx_sparkles = { sprite = "fx_extra_sparkle", gap = 0.3, life = 0.6, fade = 1 },
	fx_gold_stars = {
		sprite = "fx_extra_star",
		gap = 0.3,
		life = 0.6,
		fade = 1,
		shoot = {
			sprite = "fx_extra_shootingstar",
			every = { 2.5, 4 },
			time = 0.5,
			fps = 12,
			from = { -24, -34 },
			to = { 22, -4 },
			jitter = 5,
			tilt = 10,
			mirror = 1 / 3,
			fade = 0.8
		}
	},
	fx_hearts = {
		sprite = "fx_extra_heart",
		gap = 0.6,
		life = 1.4,
		fade = 0.6,
		rise = 10
	},
	fx_snow = {
		sprite = "fx_extra_snow",
		gap = 0.8,
		life = 1.8,
		fade = 0.6,
		fall = 8,
		limit = 2
	},
	fx_blizzard = {
		sprite = "fx_extra_blizzard",
		blizzard = {
			box = { 40, 54 },
			slope = 1.6,
			flakes = 11,
			flakeSpeed = 28,
			flakeJitter = { 0.82, 1.18 },
			sway = 2,
			swayHz = 1.6,
			flakeWeights = { 0.4, 0.35, 0.25 },
			sparkleEvery = 2.2,
			sparkleTime = 0.15,
			streaks = 5,
			streakSprite = "fx_extra_blizzard_streak",
			streakSpeed = 42,
			streakJitter = { 0.85, 1.15 },
			frontEvery = 5,
			frontClear = 6,
			puff = { sprite = "fx_extra_blizzard_puff", every = 0.7, side = 9, life = 0.35 },
			lowFlakes = 6,
			lowStreaks = 3
		}
	},
	fx_buddy_sparks = { sprite = "fx_extra_buddy", gap = 0.4, life = 0.8, fade = 1 },
	fx_moonlight = {
		sprite = "fx_extra_moonstar",
		gap = 0.9,
		life = 0.8,
		fade = 1,
		alt = {
			sprite = "fx_extra_moon",
			gap = 0.9,
			life = 0.9,
			fade = 1,
			offset = 0.45
		}
	},
	fx_paw_prints = { sprite = "fx_extra_paw", trail = trail2, dirs = "fx_extra_paw_", tint = true },
	fx_neon_steps = {
		sprite = "fx_extra_neon",
		trail = clone,
		dirs = "fx_extra_neon_",
		tint = true,
		colors = { Color3.fromRGB(255, 70, 170), Color3.fromRGB(60, 230, 230) },
		glow = true
	},
	fx_snow_steps = { sprite = "fx_extra_snowstep", trail = trail2, dirs = "fx_extra_snowstep_" },
	fx_flower_steps = {
		sprite = "fx_extra_flower_1",
		trail = clone2,
		cycle = {
			"fx_extra_flower_1",
			"fx_extra_flower_2",
			"fx_extra_flower_3",
			"fx_extra_flower_4"
		}
	},
	fx_star_halo = { sprite = "fx_extra_starhalo", halo = true }
}

local v2 = { 1, 2, 3, 2, 1, 8, 7, 8 }
local v3 = { [4] = true, [5] = true, [6] = true }
local color = Color3.fromHex("f478a0")

local Aura = {}
Aura.__index = Aura

function Aura.supports(object, p: string?): boolean
	local v4 = p and v[p]

	if v4 == nil then
		return false
	elseif object:get(v4.sprite) == nil then
		if v4.dirs == nil then
			return false
		end

		return object:get(v4.dirs .. "1") ~= nil
	else
		return true
	end
end

function Aura.glows(p: string?): boolean
	local v4 = p and v[p]
	return v4 ~= nil and v4.glow == true
end

function Aura.haloSprite(object, p: string?)
	local v4 = p and v[p]

	if v4 and v4.halo then
		return (object:get(v4.sprite))
	end

	return nil
end

function Aura.isTrail(p: string?): boolean
	local v4 = p and v[p]
	return v4 ~= nil and v4.trail ~= nil
end

function Aura.new(sprites, parent, effect: string, ground)
	local self = setmetatable({}, Aura)
	self.sprites = sprites
	self.effect = effect
	self.recipe = v[effect]
	self.sprite = sprites:get(self.recipe.sprite)

	local v4 = self.recipe.dirs and sprites:get(self.recipe.dirs .. "1")

	if v4 then
		self.dirSprites = {}

		for i = 1, 8 do
			self.dirSprites[i] = sprites:get(self.recipe.dirs .. v2[i]) or v4
		end

		self.sprite = self.sprite or v4
	end

	if self.recipe.cycle then
		self.cycle = {}

		for _, v5 in self.recipe.cycle do
			local v6 = sprites:get(v5)

			if v6 then
				table.insert(self.cycle, v6)
			end
		end

		self.cycleAt = 0
	end

	self.color = nil
	self.parent = parent
	self.ground = ground
	self.frame = Instance.new("Frame")
	self.frame.Name = "Aura"
	self.frame.Size = UDim2.fromOffset(0, 0)
	self.frame.BackgroundTransparency = 1
	self.frame.ZIndex = 3
	self.frame.Parent = parent
	self.particles = {}
	self.free = {}
	self.timers = {}
	self.side = 1
	local shoot = self.recipe.shoot
	self.shootSprite = shoot and sprites:get(shoot.sprite)
	self.shootTimer = shoot and Aura.shootGap(shoot) or 0
	local alt = self.recipe.alt
	self.altSprite = alt and sprites:get(alt.sprite)
	self.prints = {}
	self.printFree = {}
	self.travel = 0
	self.previewTimer = 0
	self.previewStep = 0

	if not self.recipe.blizzard then
		return self
	end

	self.backFrame = Instance.new("Frame")
	self.backFrame.Name = "AuraBack"
	self.backFrame.Size = UDim2.fromOffset(0, 0)
	self.backFrame.BackgroundTransparency = 1
	self.backFrame.ZIndex = 1
	self.backFrame.Parent = parent

	return self
end

function Aura:buildBlizzard(data)
	self:clearBlizzard()
	local low = LowEnd.low()
	local v4 = data.box[1]
	local v5 = data.box[2]
	local sprite = self.sprite
	local sprite2 = self.sprites:get(data.streakSprite)
	local blizzard = {}
	local function add(sprite3, p: number, p2: number, list, frame: number, sway: boolean)
		if not sprite3 then
			return
		end

		local front = p % data.frontEvery == 0
		local slot = Sprites.slot
		local v6 = if front then self.frame else self.backFrame
		local slot2 = slot(v6, 1)
		table.insert(blizzard, {
			slot = slot2,
			sprite = sprite3,
			front = front,
			x = math.random() * v4 - v4 / 2,
			y = -math.random() * v5,
			speed = p2 * (list[1] + math.random() * (list[2] - list[1])),
			frame = frame,
			sway = sway,
			phase = math.random() * 3.141592653589793 * 2,
			sparkleAt = math.random() * data.sparkleEvery
		})
	end
	local v6 = if low then data.lowFlakes else data.flakes

	for i = 1, v6 do
		local v7 = math.random()
		local frame = data.flakeWeights[1] + data.flakeWeights[2] <= v7 and 3 or data.flakeWeights[1] <= v7 and 2 or 1

		add(sprite, i, data.flakeSpeed, data.flakeJitter, frame, true)
	end

	local v7 = if low then data.lowStreaks else data.streaks

	for i = 1, v7 do
		add(sprite2, i + 2, data.streakSpeed, data.streakJitter, math.random(1, 3), false)
	end

	self.blizzard = blizzard
	self.blizzardLow = low
	self.blizzardTime = 0
	local puffSprite

	if not low then
		puffSprite = self.sprites:get(data.puff.sprite)
	end

	self.puffSprite = puffSprite
	self.puffTimer = 0
	self.puffSide = 1
end

function Aura:clearBlizzard()
	for _, v4 in self.blizzard or {} do
		v4.slot.label:Destroy()
	end

	self.blizzard = nil

	if self.puff then
		self.puff.slot.label:Destroy()
		self.puff = nil
	end
end

function Aura:updateBlizzard(p: number)
	local blizzard = self.recipe.blizzard

	if not self.blizzard or self.blizzardLow ~= LowEnd.low() then
		self:buildBlizzard(blizzard)
	end

	self.blizzardTime += p
	local blizzardTime = self.blizzardTime
	local v4 = blizzard.box[1]
	local v5 = blizzard.box[2]

	for _, v6 in self.blizzard do
		v6.y += v6.speed * p
		v6.x += v6.speed * blizzard.slope * p

		if v6.y > 0 then
			v6.y -= v5
		end

		v6.x = (v6.x + v4 / 2) % v4 - v4 / 2
		local x = v6.x

		if v6.sway then
			x += blizzard.sway * math.sin(v6.phase + blizzardTime * 3.141592653589793 * 2 * blizzard.swayHz)
		end

		local v7 = math.round(x)
		local y = math.round(v6.y)

		if v6.front and math.abs(v7) < blizzard.frontClear then
			self.sprites:park(v6.slot)
		else
			local frame = v6.frame
			local v8 = frame == 3
				and #v6.sprite.frames >= 4
				and (blizzardTime + v6.sparkleAt) % blizzard.sparkleEvery < blizzard.sparkleTime
				and 4
				or frame

			self.sprites:apply(v6.slot, v6.sprite, math.min(v8, #v6.sprite.frames), false, 1, v7, y)
		end
	end

	local puff = blizzard.puff

	if self.puffSprite then
		self.puffTimer += p

		if self.puffTimer >= puff.every then
			self.puffTimer -= puff.every
			self.puffSide = -self.puffSide

			if not self.puff then
				self.puff = { slot = Sprites.slot(self.frame, 1), age = 0, side = 1 }
			end

			self.puff.age = 0
			self.puff.side = self.puffSide
		end

		local puff2 = self.puff

		if puff2 then
			puff2.age += p

			if puff2.age >= puff.life then
				self.sprites:park(puff2.slot)
				return
			end

			local count = #self.puffSprite.frames
			local v6 = math.min(count, math.floor(puff2.age / puff.life * count) + 1)
			self.sprites:apply(puff2.slot, self.puffSprite, v6, false, 1, puff2.side * puff.side, 0)
		end
	end
end

function Aura.shootGap(p)
	return p.every[1] + math.random() * (p.every[2] - p.every[1])
end

function Aura:spawnShot()
	local shoot = self.recipe.shoot
	local flip = math.random() < shoot.mirror
	local v4 = flip and -1 or 1
	local jitter = shoot.jitter
	local fromX = shoot.from[1] * v4 + math.random(-jitter, jitter)
	local fromY = shoot.from[2] + math.random(-jitter, jitter)
	local v5 = shoot.to[1] * v4 + math.random(-jitter, jitter)
	local v6 = shoot.to[2] + math.random(-jitter, jitter)
	local v7 = math.rad((math.random() * 2 - 1) * shoot.tilt)
	local v8 = v5 - fromX
	local v9 = v6 - fromY
	local v10 = math.cos(v7)
	local v11 = math.sin(v7)
	local slot = table.remove(self.free) or Sprites.slot(self.frame, 1)
	slot.label.ImageTransparency = 0
	self.shot = {
		slot = slot,
		age = 0,
		alpha = 0,
		flip = flip,
		fromX = fromX,
		fromY = fromY,
		dx = v8 * v10 - v9 * v11,
		dy = v8 * v11 + v9 * v10
	}
end

function Aura:releaseShot()
	local shot = self.shot
	self.shot = nil
	self.sprites:park(shot.slot)
	table.insert(self.free, shot.slot)
end

function Aura:updateShot(p: number, p2: number)
	local shoot = self.recipe.shoot

	if not self.shot then
		self.shootTimer -= p * p2

		if self.shootTimer > 0 then
			return
		end

		self.shootTimer = Aura.shootGap(shoot)
		self:spawnShot()
	end

	local shot = self.shot
	shot.age += p
	local v4 = shot.age / shoot.time

	if v4 >= 1 then
		self:releaseShot()
		return
	end

	local v5 = shot.fromX + shot.dx * v4
	local v6 = shot.fromY + shot.dy * v4
	local v7 = math.floor(shot.age * shoot.fps) + 1
	self.sprites:apply(shot.slot, self.shootSprite, v7, shot.flip, 1, math.round(v5), (math.round(v6)))

	local v8 = not (shoot.fade < v4) and 0 or math.floor((v4 - shoot.fade) / (1 - shoot.fade) * 4) / 4

	if v8 ~= shot.alpha then
		shot.alpha = v8
		shot.slot.label.ImageTransparency = v8
	end
end

function Aura:spawn(recipe, sprite)
	local slot = table.remove(self.free) or Sprites.slot(self.frame, 1)
	local v4 = {
		slot = slot,
		age = 0,
		seed = math.random() * 3.141592653589793 * 2,
		alpha = 0,
		recipe = recipe,
		sprite = sprite
	}

	if recipe.rise then
		self.side = -self.side
		local v5 = self.side * math.random(11, 14)
		local v6 = -28 + math.random(-2, 2)
		v4.x = v5
		v4.y = v6
	elseif recipe.fall then
		local v5 = math.random(recipe.slant and -20 or -12, 12)
		local v6 = -40 + math.random(-1, 1)
		v4.x = v5
		v4.y = v6
	else
		local v5 = math.random() * 3.141592653589793 * 2
		local v6 = 0.85 + math.random() * 0.2
		v4.x = math.cos(v5) * 18 * v6
		v4.y = math.clamp(-20 + math.sin(v5) * 24 * v6, -40, -2)
	end

	slot.label.ImageTransparency = 0
	table.insert(self.particles, v4)
end

function Aura:release(p: number)
	local v4 = table.remove(self.particles, p)

	self.sprites:park(v4.slot)
	table.insert(self.free, v4.slot)
end

function Aura:emit(p, p2, p3: number, p4: number, p5: number)
	local v4 = (self.timers[p] or p.offset or 0) + p3 * p4

	if p.gap <= v4 then
		local v5 = v4 - p.gap
		local count = 0

		for _, particle in self.particles do
			if particle.recipe == p then
				count += 1
			end
		end

		if count < p5 then
			self:spawn(p, p2)
		end

		v4 = math.min(v5, p.gap)
	end

	self.timers[p] = v4
end

function Aura:printSlot(p)
	local v4 = self.printFree[p]

	if not v4 then
		v4 = {}
		self.printFree[p] = v4
	end

	return table.remove(v4) or Sprites.slot(p, 1)
end

function Aura:releasePrint(p: number)
	local v4 = table.remove(self.prints, p)
	self.sprites:park(v4.slot)
	table.insert(self.printFree[v4.parent], v4.slot)
end

function Aura:stamp(parent, p: number, p2: number, flipped: boolean, p3: number, p4)
	while p3 <= #self.prints do
		self:releasePrint(1)
	end

	if self.cycle and #self.cycle > 0 then
		self.cycleAt = self.cycleAt % #self.cycle + 1
		p4 = self.cycle[self.cycleAt]
		flipped = false
	end

	local sprite = p4 or self.sprite
	local v4 = p2 - (self.recipe.trail.raise or 0)
	local slot = self:printSlot(parent)
	slot.label.ImageTransparency = 0
	self.side = -self.side
	slot.label.ImageColor3 = self:printColor()

	local frame = #sprite.frames >= 3 and 1 or self.side > 0 and 1 or 2
	self.sprites:apply(slot, sprite, frame, flipped, 1, p, v4)
	table.insert(self.prints, {
		slot = slot,
		parent = parent,
		age = 0,
		alpha = 0,
		frame = frame,
		flipped = flipped,
		x = p,
		y = v4,
		sprite = sprite
	})
end

function Aura:printColor()
	local colors = self.recipe.colors

	if colors then
		return if self.side > 0 then colors[1] else colors[2]
	elseif self.dirSprites and self.recipe.tint then
		return self.color or color
	else
		return Color3.new(1, 1, 1)
	end
end

function Aura:setColor(color2: Color3?)
	if color2 == self.color or self.recipe.colors then
		return
	end

	self.color = color2
	local imageColor = self:printColor()

	for _, Print in self.prints do
		Print.slot.label.ImageColor3 = imageColor
	end
end

function Aura:dirSprite(p: number, p2: number)
	if not self.dirSprites then
		return nil, false
	end

	local v4 = math.round(math.atan2(p2, p) / 0.7853981633974483) % 8 + 1
	return self.dirSprites[v4], v3[v4] == true
end

function Aura:printFrame(p: number)
	return self:printFrameOf(self.sprite, p)
end

function Aura:printFrameOf(p, p2: number)
	local trail = self.recipe.trail
	local count = #p.frames

	if trail.frameTimes then
		for k, frameTime in trail.frameTimes do
			if p2 < frameTime then
				return (math.min(count, k))
			end
		end

		return count
	elseif p2 < trail.popTime then
		return 1
	else
		return (math.min(
			count,
			math.floor((p2 - trail.popTime) / math.max(0.01, trail.life * trail.fade - trail.popTime) * (count - 1)) + 2
		))
	end
end

function Aura:groundFrame()
	if not self.groundHolder then
		self.groundHolder = self.sprites:holder(self.ground, 2)
		self.groundHolder.Name = "PawPrints"
	end

	return self.groundHolder
end

function Aura:previewFrame()
	if self.previewHolder then
		return self.previewHolder
	end

	local auraPrints = Instance.new("Frame")
	auraPrints.Name = "AuraPrints"
	auraPrints.Size = UDim2.fromOffset(0, 0)
	auraPrints.BackgroundTransparency = 1
	auraPrints.ZIndex = 1
	auraPrints.Parent = self.parent
	self.previewHolder = auraPrints

	return self.previewHolder
end

function Aura:updateTrail(p: number, p2: number, fromX: number?, fromY: number?, flag: boolean?, p3: number?)
	local trail = self.recipe.trail
	local v4 = math.max(1, (math.floor(p2 * trail.perMax * LowEnd.pick(1, 1, trail.lowShare) + 0.5)))

	for i = #self.prints, 1, -1 do
		local Print = self.prints[i]
		Print.age += p
		local v5 = Print.age / trail.life

		if v5 >= 1 then
			self:releasePrint(i)
		else
			local sprite = Print.sprite or self.sprite

			if #sprite.frames >= 3 then
				local frame = self:printFrameOf(sprite, Print.age)

				if frame ~= Print.frame then
					Print.frame = frame
					self.sprites:apply(Print.slot, sprite, frame, Print.flipped, 1, Print.x, Print.y)
				end
			end

			local v6 = not (trail.fade < v5) and 0
				or trail.fadeTo
				or math.floor((v5 - trail.fade) / (1 - trail.fade) * 4) / 4

			if v6 ~= Print.alpha then
				Print.alpha = v6
				Print.slot.label.ImageTransparency = v6
			end
		end
	end

	if self.ground and fromX and fromY then
		local unit = self.sprites.unit
		local lastX2 = math.round(fromX / unit)
		local lastY2 = math.round(fromY / unit)
		local lastX = self.lastX
		local lastY = self.lastY
		self.lastX = lastX2
		self.lastY = lastY2
		local v5 = not lastX and 0 or lastX2 - lastX
		local v6 = not lastY and 0 or lastY2 - lastY
		local v7 = math.sqrt(v5 * v5 + v6 * v6)

		if flag and lastX and not (trail.jump < v7) then
			if v7 <= 0 then
				return
			end

			self.travel += v7

			if self.travel < trail.step then
				return
			end

			self.travel = math.min(self.travel - trail.step, trail.step)

			local v8 = fromX - (self.fromX or fromX)
			local v9 = fromY - (self.fromY or fromY)
			self.fromX = fromX
			self.fromY = fromY
			local v10 = math.sqrt(v8 * v8 + v9 * v9)

			if v10 < 0.001 then
				v8 = v5
				v9 = v6
			else
				v7 = v10
			end

			local v11 = -v9 / v7
			local v12 = v8 / v7
			local v13 = trail.side * -self.side
			local dirSprite, v14 = self:dirSprite(v8, v9)

			local groundFrame = self:groundFrame()
			local v15 = lastX2 + math.round(v11 * v13)
			local v16 = lastY2 + math.round(v12 * v13)

			if not dirSprite then
				v14 = v8 < 0
			end

			self:stamp(groundFrame, v15, v16, v14, v4, dirSprite)
		else
			self.travel = trail.step * 0.5
			self.fromX = fromX
			self.fromY = fromY
		end
	else
		self.previewTimer += p

		if self.previewTimer < trail.previewGap then
			return
		end

		self.previewTimer -= trail.previewGap
		local previewSteps = trail.previewSteps
		local previewStep = self.previewStep
		self.previewStep = (previewStep + 1) % (previewSteps + 1)

		if previewSteps <= previewStep then
			return
		end

		local v5 = p3 and p3 < 0 and -1 or 1
		local v6 = -v5 * (trail.previewStride * (previewSteps - previewStep) + (trail.previewFrom or 0))
		local v7 = trail.previewSide * -self.side
		local dirSprite, v8 = self:dirSprite(v5, 0)
		local previewFrame = self:previewFrame()

		if not dirSprite then
			v8 = v5 < 0
		end

		self:stamp(previewFrame, v6, v7, v8, v4, dirSprite)
	end
end

function Aura:update(p: number, p2: number, p3: number, p4: number?, p5: number?, flag: boolean?, p6: number?)
	if p3 <= 0 then
		self:clear()
		return
	end

	local recipe = self.recipe

	if recipe.trail then
		self:updateTrail(p, p3, p4, p5, flag, p6)
		return
	end

	if recipe.halo then
		return
	end

	if recipe.blizzard then
		self:updateBlizzard(p)
		return
	end

	if self.shootSprite then
		self:updateShot(p, p2)
	end

	self:emit(recipe, self.sprite, p, p2, (math.min(p3, recipe.limit or p3)))

	if self.altSprite then
		local alt = recipe.alt
		self:emit(alt, self.altSprite, p, p2, (math.min(p3, alt.limit or p3)))
	end

	for i = #self.particles, 1, -1 do
		local particle = self.particles[i]
		local recipe2 = particle.recipe
		particle.age += p
		local v4 = particle.age / recipe2.life

		if v4 >= 1 then
			self:release(i)
		else
			local x = particle.x
			local y = particle.y

			if recipe2.rise then
				y -= recipe2.rise * particle.age
				x += math.sin(particle.seed + particle.age * 6 * (recipe2.sway or 1))
			elseif recipe2.fall then
				y += recipe2.fall * particle.age

				if recipe2.slant then
					x += recipe2.slant * particle.age + math.sin(particle.seed + particle.age * 1.5) * 0.5
				else
					x += math.sin(particle.seed + particle.age * 2.5) * 1.5
				end
			end

			local count = #particle.sprite.frames
			local v5 = math.min(count, math.floor(v4 * count) + 1)
			self.sprites:apply(particle.slot, particle.sprite, v5, false, 1, math.round(x), (math.round(y)))

			local v6 = not (recipe2.fade < v4) and 0 or math.floor((v4 - recipe2.fade) / (1 - recipe2.fade) * 4) / 4

			if v6 ~= particle.alpha then
				particle.alpha = v6
				particle.slot.label.ImageTransparency = v6
			end
		end
	end
end

function Aura:clear()
	for i = #self.particles, 1, -1 do
		self:release(i)
	end

	for i = #self.prints, 1, -1 do
		self:releasePrint(i)
	end

	if self.shot then
		self:releaseShot()
	end

	table.clear(self.timers)
	self:clearBlizzard()
	self.lastX = nil
	self.lastY = nil
	self.travel = 0
	self.previewTimer = 0
	self.previewStep = 0
end

function Aura:destroy()
	self:clearBlizzard()
	self.frame:Destroy()

	if self.backFrame then
		self.backFrame:Destroy()
		self.backFrame = nil
	end

	if self.groundHolder then
		self.groundHolder:Destroy()
		self.groundHolder = nil
	end

	if self.previewHolder then
		self.previewHolder:Destroy()
		self.previewHolder = nil
	end

	self.particles = {}
	self.prints = {}
	self.free = {}
	self.printFree = {}
end

return Aura