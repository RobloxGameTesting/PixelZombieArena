local Pool = require(script.Parent.Parent.Util.Pool)
local Fx = require(script.Parent.Fx)
local Sprites = require(script.Parent.Sprites)

local color = Color3.new(1, 1, 1)
local v = {
	fxPlus = "fx_plus",
	fxSnowflake = "fx_snowflake",
	fxSoul = "fx_soul",
	fxStar = "fx_star",
	fxTear = "fx_tear",
	fxAnger = "fx_anger",
	emoteLove = "fx_heart",
	emoteDance = "fx_note",
	emoteHuh = "fx_huh",
	thumbUp = "fx_thumb_pop",
	fxBubble = "fx_bubble"
}

local v2 = { thumbUp = true }
local v3 = { fxBubble = true }

local FxBits = {}
FxBits.__index = FxBits

function FxBits.new(fx)
	local object = setmetatable({}, FxBits)
	object.fx = fx
	object.sprites = fx.sprites
	object.matchView = fx.matchView
	object.glyphs = {}
	object.driftCount = 0
	object.climbs = {}
	object.climbHeads = {}
	object.marks = {}
	return object
end

local function stepped(value: number) -- 3 equivalent calls inferred from this helper
	return math.round(math.clamp(value, 0, 1) * 4) / 4
end

function FxBits:healPlus(data): boolean
	local fxHeal = self.sprites:get("fx_heal")

	if not fxHeal then
		return false
	end

	if #self.glyphs >= 90 then
		return true
	end

	local x = data.x
	local y = data.y
	local drag = data.drag or 0

	if drag >= 3 then
		x += (data.vx or 0) / drag
		y += (data.vy or 0) / drag
	end

	local frame = fxHeal.frames[1]
	local scale = math.clamp(math.round(data.size / (frame[3] * self.sprites.unit)), 1, 2)
	self.fx:play("fx_heal", x, y + 6 * self.sprites.unit * scale, {
		scale = scale,
		delay = data.delay,
		z = 2
	})

	return true
end

function FxBits:glyph(data): boolean
	if data.icon == "fxPlus" and self:healPlus(data) then
		return true
	end

	local v4 = v[data.icon]
	local sprite

	if v4 then
		sprite = self.sprites:get(v4)
	end

	if not sprite then
		return false
	end

	if #self.glyphs >= 90 or data.drift and self.driftCount >= 36 then
		return true
	end

	local frame = sprite.frames[1]
	local base = math.clamp(math.round(data.size / (math.max(frame[3], frame[4]) * self.sprites.unit)), 1, 2)
	local poolFor = self.fx:poolFor("Effects", "glyph")
	local entry = poolFor:acquire()
	entry.holder.ZIndex = 2
	entry.holder.Rotation = 0
	local label = entry.slot.label
	local imageColor

	if v3[data.icon] and data.color then
		imageColor = data.color
	else
		imageColor = color
	end

	label.ImageColor3 = imageColor
	label.ImageTransparency = 1
	Sprites.reset(entry.slot)
	self.sprites:apply(entry.slot, sprite, 1, false, base)

	if data.drift then
		self.driftCount += 1
	end

	local glyphs = self.glyphs
	local v5 = {
		entry = entry,
		pool = poolFor,
		sprite = sprite,
		x = data.x,
		y = data.y,
		vx = data.vx or 0,
		vy = data.vy or 0,
		drag = data.drag or 0,
		rise = data.rise or 0,
		base = base,
		age = -(data.delay or 0),
		life = data.life,
		pop = data.pop ~= false and base >= 2,
		fadeIn = data.fadeIn or 0,
		alpha = data.alpha or 0,
		shown = 1,
		drift = data.drift == true,
		sway = data.sway or 0,
		swayPhase = math.random() * 3.141592653589793 * 2,
		frameFps = v2[data.icon] and (sprite.fps or 10) or nil
	}
	table.insert(glyphs, v5)

	return true
end

function FxBits:updateGlyphs(p: number)
	local sprites = self.sprites
	local glyphs = self.glyphs

	for i = #glyphs, 1, -1 do
		local glyph = glyphs[i]
		glyph.age += p

		if glyph.age >= glyph.life then
			glyph.pool:release(glyph.entry)

			if glyph.drift then
				self.driftCount -= 1
			end

			glyphs[i] = glyphs[#glyphs]
			glyphs[#glyphs] = nil
		elseif not (glyph.age < 0) then
			local v4 = math.exp(-glyph.drag * p)
			glyph.vx *= v4
			glyph.vy = glyph.vy * v4 - glyph.rise * p
			glyph.x += glyph.vx * p
			glyph.y += glyph.vy * p
			local age = glyph.age
			local v5 = glyph.age / glyph.life
			local v6 = glyph.base

			if glyph.pop then
				if age < 0.06 then
					v6 = glyph.base - 1
				elseif age < 0.22 then
					v6 = glyph.base + 1
				end
			end

			local v7 = not glyph.frameFps and 1 or math.min(#glyph.sprite.frames, math.floor(age * glyph.frameFps) + 1)
			sprites:apply(glyph.entry.slot, glyph.sprite, v7, false, v6)
			local v8 = glyph.sway == 0 and 0 or math.sin(age * 7 + glyph.swayPhase) * glyph.sway
			local snapped = sprites:snap(glyph.x + v8)
			local snapped2 = sprites:snap(glyph.y)

			if snapped ~= glyph.px or snapped2 ~= glyph.py then
				glyph.px = snapped
				glyph.py = snapped2
				glyph.entry.holder.Position = UDim2.fromScale(snapped, snapped2)
			end

			local v9 = stepped(math.max( -- inferred equivalent call
				math.clamp((v5 - 0.6) / 0.4, 0, 1),
				not (glyph.fadeIn > 0) and 0 or 1 - math.clamp(v5 / glyph.fadeIn, 0, 1),
				glyph.alpha
			))

			if v9 ~= glyph.shown then
				glyph.shown = v9
				glyph.entry.slot.label.ImageTransparency = v9
			end
		end
	end
end

function FxBits:climbHands(entry): boolean
	local fxClimbHand = self.sprites:get("fx_climb_hand")

	if not fxClimbHand or not entry or #entry.hands == 0 then
		return false
	end

	local sprites = self.sprites

	if not self.climbPool then
		local aura = self.matchView.view.layers.Aura
		self.climbPool = Pool.new(function()
			local holder = sprites:holder(aura, 4)
			return {
				holder = holder,
				slots = { Sprites.slot(holder, 1), Sprites.slot(holder, 1) }
			}
		end, function(p, visible: boolean)
			p.holder.Visible = visible
		end, function(p)
			p.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		end)
	end

	local group = self.climbPool:acquire()
	local snapped = sprites:snap(entry.edgeX)
	local snapped2 = sprites:snap(entry.edgeY)
	group.holder.Position = UDim2.fromScale(snapped, snapped2)
	local hands = {}

	for k, hand in entry.hands do
		local slot = group.slots[k]

		if not slot then
			continue
		end

		local v4 = {
			slot = slot,
			x = sprites:px(hand.x - snapped),
			y = sprites:px(hand.y - snapped2) + 2,
			flipped = k % 2 == 0
		}

		Sprites.reset(slot)
		sprites:apply(slot, fxClimbHand, 1, v4.flipped, 1, v4.x, v4.y - 1)
		table.insert(hands, v4)
	end

	table.insert(self.climbs, {
		group = group,
		hands = hands,
		sprite = fxClimbHand,
		age = 0,
		life = entry.life,
		shakeAt = 0,
		entry = entry
	})

	return true
end

function FxBits:updateClimbs(p: number)
	local sprites = self.sprites
	local climbs = self.climbs

	for i = #climbs, 1, -1 do
		local climb = climbs[i]
		climb.age += p

		if climb.age >= climb.life or climb.entry.ended then
			self.climbPool:release(climb.group)
			climbs[i] = climbs[#climbs]
			climbs[#climbs] = nil
		elseif climb.age < 0.12 then
			for _, hand in climb.hands do
				sprites:apply(hand.slot, climb.sprite, 1, hand.flipped, 1, hand.x, hand.y - 1)
			end
		elseif climb.age >= climb.shakeAt then
			climb.shakeAt = climb.age + 0.06

			for _, hand in climb.hands do
				local v4 = math.random(-1, 1)
				local v5 = math.random(-1, 1)
				sprites:apply(hand.slot, climb.sprite, 1, hand.flipped, 1, hand.x + v4, hand.y + v5)
			end
		end
	end
end

function FxBits:climbHead(state): boolean
	local sprites = self.sprites

	if not state then
		return false
	end

	local climbLook, v4, v5 = self.matchView.pixel:climbLook(
		state.kind or "Walker",
		state.blood,
		state.variant,
		state.placeholder
	)
	local v6 = sprites:get(climbLook) or sprites:get("zombie_Walker")

	if not v6 then
		return false
	end

	if not self.headPool then
		local aura = self.matchView.view.layers.Aura
		self.headPool = Pool.new(function()
			local holder = sprites:holder(aura, 3)
			local frame = Instance.new("Frame")
			frame.BackgroundTransparency = 1
			frame.ClipsDescendants = true
			frame.Parent = holder

			return {
				holder = holder,
				clip = frame,
				slot = Sprites.slot(frame, 1),
				flash = Sprites.slot(frame, 2)
			}
		end, function(p, visible: boolean)
			p.holder.Visible = visible
		end, function(p)
			p.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		end)
	end

	local head = self.headPool:acquire()
	local frame = v6.frames[1]
	local v7 = frame[3]
	local v8 = math.max(1, (math.round(frame[4] * 0.55)))
	head.clip.Size = UDim2.fromOffset(v7, v8)
	head.clip.Position = UDim2.fromOffset(-math.floor(v7 / 2), -math.floor(v8 / 2))

	local v9 = state.dirX > 0
	local v10 = math.round(v6.anchor[1])
	local v11 = math.round(v6.anchor[2])
	Sprites.reset(head.slot)
	local slot = head.slot
	local v12

	if v9 then
		v12 = v7 - v10
	else
		v12 = v10
	end

	sprites:apply(slot, v6, 1, v9, 1, v12, v11)
	head.slot.label.ImageColor3 = v5 or color
	local v13 = 0.75

	head.slot.label.ImageTransparency = v13
	local flashSprite = sprites:get(v4)
	Sprites.reset(head.flash)

	if flashSprite then
		local flash = head.flash

		if v9 then
			v10 = v7 - v10
		end

		sprites:apply(flash, flashSprite, 1, v9, 1, v10, v11)
	end

	head.flash.label.ImageTransparency = 1
	local pixelHead = {
		head = head,
		entry = state,
		size = v8 * sprites.unit,
		age = 0,
		shown = v13,
		at = nil,
		flashSprite = flashSprite
	}

	state.pixelHead = pixelHead
	table.insert(self.climbHeads, pixelHead)
	self:placeClimbHead(pixelHead)
	return true
end

function FxBits:climbTint(p, imageColor: Color3?, value: number?)
	local pixelHead = p and p.pixelHead

	if not (pixelHead and pixelHead.flashSprite) then
		return
	end

	local label = pixelHead.head.flash.label

	if not imageColor then
		label.ImageTransparency = 1

		return
	end

	label.ImageColor3 = imageColor
	label.ImageTransparency = 1 - (value or 1)
end

function FxBits:placeClimbHead(state)
	local entry = state.entry
	local v4 = math.clamp(state.age / entry.life / 0.9, 0, 1)
	local v5 = state.size * (v4 * -0.55 + 0.9)
	local sprites = self.sprites
	local udim = UDim2.fromScale(
		sprites:snap(entry.edgeX + entry.dirX * v5),
		sprites:snap(entry.edgeY + entry.dirY * v5)
	)

	if udim ~= state.at then
		state.at = udim
		state.head.holder.Position = udim
	end

	local v6 = stepped((1 - v4) * 0.65) -- inferred equivalent call

	if v6 ~= state.shown then
		state.shown = v6
		state.head.slot.label.ImageTransparency = v6
	end
end

function FxBits:updateClimbHeads(p: number)
	local climbHeads = self.climbHeads

	for i = #climbHeads, 1, -1 do
		local climbHead = climbHeads[i]
		climbHead.age += p

		if climbHead.age >= climbHead.entry.life or climbHead.entry.ended then
			climbHead.head.flash.label.ImageTransparency = 1
			climbHead.entry.pixelHead = nil
			self.headPool:release(climbHead.head)
			climbHeads[i] = climbHeads[#climbHeads]
			climbHeads[#climbHeads] = nil
		else
			self:placeClimbHead(climbHead)
		end
	end
end

function FxBits:mark(p: number, p2: number, p3: number, color2: Color3, p4): boolean
	local v4 = (p4 or Fx.isIcy(color2)) and "mark_puddle"
		or math.max(color2.R, color2.G, color2.B) < 0.25
		and (p3 >= 80 and self.sprites:get("decal_scorch") and "decal_scorch" or "mark_scorch")
		or nil
	local v5

	if v4 then
		v5 = self.sprites:get(v4)
	end

	if not v5 then
		return false
	end

	local marks = self.marks

	if #marks >= 70 then
		local v6 = table.remove(marks, 1)
		v6.pool:release(v6.entry)
	end

	local sprites = self.sprites
	local poolFor = self.fx:poolFor("Marks")
	local entry = poolFor:acquire()
	entry.holder.ZIndex = not p4 and 1 or p4.z
	entry.holder.Rotation = 0
	entry.holder.Position = UDim2.fromScale(sprites:snap(p), sprites:snap(p2))
	entry.slot.label.ImageColor3 = color
	entry.slot.label.ImageTransparency = 0.25
	local v6 = v5.frames[1][3] * sprites.unit
	Sprites.reset(entry.slot)
	sprites:apply(entry.slot, v5, 1, math.random() < 0.5, (math.clamp(math.round(p3 * 1.3 / v6), 1, 2)))

	table.insert(marks, {
		entry = entry,
		pool = poolFor,
		age = 0,
		life = not p4 and 8 or p4.life,
		shown = 0.25
	})

	return true
end

function FxBits:updateMarks(p: number)
	local marks = self.marks

	for i = #marks, 1, -1 do
		local mark = marks[i]
		mark.age += p

		if mark.age >= mark.life + 2 then
			mark.pool:release(mark.entry)
			table.remove(marks, i)
		elseif mark.age > mark.life then
			local v4 = stepped(0.25 + 0.75 * (mark.age - mark.life) / 2) -- inferred equivalent call

			if v4 ~= mark.shown then
				mark.shown = v4
				mark.entry.slot.label.ImageTransparency = v4
			end
		end
	end
end

function FxBits:update(p: number)
	if #self.glyphs > 0 then
		self:updateGlyphs(p)
	end

	if #self.climbs > 0 then
		self:updateClimbs(p)
	end

	if #self.climbHeads > 0 then
		self:updateClimbHeads(p)
	end

	if #self.marks > 0 then
		self:updateMarks(p)
	end
end

function FxBits:install(state)
	state.pixelUnit = self.sprites.unit
	local glyph = state.glyph
	function state.glyph(p, p2)
		if self:glyph(p2) then
			return
		end

		return glyph(p, p2)
	end

	local bubble = state.bubble
	local size = 7 * self.sprites.unit
	function state.bubble(p, p2: number, p3: number, color2: Color3)
		if self:glyph({
			icon = "fxBubble",
			x = p2,
			y = p3,
			size = size,
			color = color2,
			vx = (math.random() - 0.5) * 10,
			vy = -24 - math.random() * 12,
			drag = 1,
			rise = 6,
			sway = 2,
			life = 0.7 + math.random() * 0.2,
			fadeIn = 0.1,
			pop = false
		}) then
			return
		end

		return bubble(p, p2, p3, color2)
	end
	local climb = state.climb
	function state.climb(p, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number, p9: string?, flag: boolean?, p10: string?, color2: Color3?)
		local v4 = climb(p, p2, p3, p4, p5, p6, p7, p8, p9, flag, p10, color2)

		if self:climbHands(v4) then
			for _, hand in v4.hands do
				p.climbPool:release(hand.visual)
			end

			v4.hands = {}
		end

		if v4 and v4.head and self:climbHead(v4) then
			p.climbHeadPool:release(v4.head)
			v4.head = nil
			v4.eyes = {}
		end

		return v4
	end

	function state.climbTint(_, p, color2: Color3?, p2: number?)
		self:climbTint(p, color2, p2)
	end
	local splat = state.splat
	function state.splat(p, p2: number, p3: number, p4: number, color2: Color3, p5)
		if self:mark(p2, p3, p4, color2, p5) then
			return
		end

		return splat(p, p2, p3, p4, color2, p5)
	end

	local fx = self.fx
	local sprites = self.sprites
	local dust = state.dust
	function state.dust(p, p2: number, p3: number, p4: number, color2: Color3)
		local v4 = sprites:get("fx_dirt") and "fx_dirt" or sprites:get("fx_dust") and "fx_dust" or nil

		if not v4 then
			return dust(p, p2, p3, p4, color2)
		end

		local v5 = sprites:get(v4).frames[1][3] * sprites.unit
		fx:play(v4, p2, p3, {
			scale = math.clamp(math.round(p4 * 1.2 / v5), 1, 3)
		})
	end

	function state.confetti(_, p: number, p2: number): boolean
		return fx:play("fx_confetti", p, p2) ~= nil
	end

	function state.steam(_, p: number, p2: number): boolean
		return fx:play("fx_steam", p, p2) ~= nil
	end
end

return FxBits