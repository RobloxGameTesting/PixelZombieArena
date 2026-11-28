local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Raid = require(ReplicatedStorage.Shared.Defs.Raid)

local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local Sounds = require(script.Parent.Parent.Sounds)

local _ = {
	up = 1,
	drop = 2,
	rise = 3,
	down = 4,
	dead = 5,
	warn = 6
}
local v = { ceiling = 1, down = 2, rage = 4, dead = 5 }
local _ = { normal = 1, rage = 2, dead = 3 }

local v2 = { 1, 0.86, 0.72 }
local v3 = { 0.9, 1, 1.15 }
local color = Color3.fromRGB(150, 146, 140)
local color2 = Color3.fromRGB(255, 205, 110)
local color3 = Color3.fromRGB(46, 44, 50)

local color4 = Color3.fromRGB(255, 40, 30)

local v4 = { Color3.fromRGB(104, 110, 126), Color3.fromRGB(150, 156, 170), Color3.fromRGB(62, 64, 74) }

local v5 = { count = 10, time = 1.1, spreadX = 26, finale = "fx_boom_l" }
local v6 = {
	count = 18,
	time = 1.8,
	spreadX = 120,
	spreadY = 120,
	finale = "fx_boss_boom"
}

local color5 = Color3.fromRGB(255, 170, 80)

local v7 = { Arms = true, Eye = true, Escape = true }

local OverseerViews = {}
OverseerViews.__index = OverseerViews

local function slots(holder, p: number, p2: number)
	local result = {}

	for i = 1, p do
		result[i] = Sprites.slot(holder, p2 + i)
	end

	return result
end

function OverseerViews.new(lab)
	local pixel = lab.matchView.pixel
	local sprites = pixel and pixel.sprites
	local overseer = lab.baseMap.overseer

	if not (sprites and overseer and sprites:get("zombie_OverseerArm") and sprites:get("zombie_OverseerArm_seg")) then
		return nil
	end

	local object = setmetatable({}, OverseerViews)
	object.lab = lab
	object.matchView = lab.matchView
	object.sprites = sprites
	object.spec = overseer
	local layers = object.matchView.view.layers
	local unit = sprites.unit
	object.unit = unit
	object.scale = Raid.overseerScale()
	object.artScale = sprites:get("zombie_OverseerArm").frames[1][3] / 80
	object.drawScale = object.scale / object.artScale
	local core = overseer.core
	local v8, v9 = object:pick("map_ZombieLab_core")
	object.coreHalf = not v8 and 0 or v8.frames[1][3] / 2 * unit * v9
	local coreTop

	if v8 and core then
		coreTop = core.y - v8.anchor[2] * unit * v9
	end

	object.coreTop = coreTop

	if v8 and core then
		local holder = sprites:holder(layers.Structures, 5)
		holder.Position = UDim2.fromScale(sprites:snap(core.x), sprites:snap(core.y))
		object.coreBox = holder
		object.coreSlot = Sprites.slot(holder, 1)
		object.coreFrame = nil
		object:setCore(1)
	end

	local v10, v11 = object:pick("zombie_OverseerArm")
	local top = v10.points and v10.points.top
	object.clawUp = (v10.anchor[2] - (not top and 0 or top[2])) * unit * v11
	local v12, v13 = object:pick("zombie_OverseerEye")
	local top2 = v12 and v12.points and v12.points.top
	object.eyeUp = not v12 and 0 or (v12.anchor[2] - (not top2 and 0 or top2[2])) * unit * v13
	object.warnFrame = #v10.frames >= 6 and 6 or 2
	object.clawHold = 50 * object.scale
	object.arms = {}

	for k, arm in overseer.arms do
		local x = arm.home.x
		local middle

		if core == nil then
			middle = false
		else
			middle = math.abs(x - core.x) < object.coreHalf
		end

		local hang = object:hangOf(x)
		local holder = sprites:holder(layers.Structures, 6)
		holder.Position = UDim2.fromScale(sprites:snap(x), sprites:snap(hang))
		object.arms[k] = {
			index = k,
			x = x,
			hangY = hang,
			middle = middle,
			box = holder,
			fromX = x,
			toX = x,
			xMoveAt = -1e999,
			xMoveTime = 0,
			follow = nil,
			segs = slots(holder, 48, 0),
			mount = Sprites.slot(holder, 50),
			wreck = Sprites.slot(holder, 51),
			state = "up",
			y = arm.home.y,
			fromY = arm.home.y,
			toY = arm.home.y,
			moveAt = -1e999,
			moveTime = 0,
			id = nil,
			drawn = nil
		}
	end

	local holder = sprites:holder(layers.Structures, 6)
	object.neckBox = holder
	object.neck = slots(holder, 48, 0)
	object.neckWreck = Sprites.slot(holder, 51)
	local overseerEyeCeiling = Raid.overseerEyeCeiling(overseer)
	object.eyeCeiling = overseerEyeCeiling
	object.eye = {
		state = "ceiling",
		y = overseerEyeCeiling,
		fromY = overseerEyeCeiling,
		toY = overseerEyeCeiling,
		moveAt = -1e999,
		moveTime = 0,
		id = nil
	}

	object.pull = 0
	object.barAt = -1e999
	object.barY = nil
	return object
end

function OverseerViews:hangOf(p: number)
	local core = self.spec.core

	if core and math.abs(p - core.x) < self.coreHalf then
		return core.y
	end

	return self.spec.ceilingY or core and core.y or 0
end

function OverseerViews:pick(p: string)
	return self.sprites:get(p), self.drawScale or 1
end

function OverseerViews:sizeFigure(object)
	if object and object.setBaseScale and math.abs((self.drawScale or 1) - 1) > 0.01 then
		object:setBaseScale(self.drawScale)
	end
end

function OverseerViews:setCore(coreFrame: number)
	if self.coreSlot and coreFrame ~= self.coreFrame then
		self.coreFrame = coreFrame
		local v8, v9 = self:pick("map_ZombieLab_core")
		self.sprites:apply(self.coreSlot, v8, coreFrame, false, v9, 0, 0)
	end
end

function OverseerViews:now()
	return self.matchView.time
end

function OverseerViews:onArm(data)
	local v8 = self.arms[data.index or 0]

	if not v8 and data.id then
		for _, arm in self.arms do
			if arm.id == data.id then
				v8 = arm
				break
			end
		end
	end

	if not v8 then
		return
	end

	v8.id = data.id or v8.id
	local arm = self.spec.arms[v8.index]
	v8.follow = nil

	if data.state == "dead" then
		self:armGlow(v8, false)
		v8.landAt = nil
		v8.stuckUntil = nil
		v8.state = "dead"
		local y = v8.y
		local y2 = v8.y
		v8.fromY = y
		v8.toY = y2
		v8.moveTime = 0
		local x = v8.x
		local x2 = v8.x
		v8.fromX = x
		v8.toX = x2
		v8.xMoveTime = 0
		v8.collapse = nil
	else
		self:armGlow(v8, false)
		v8.locked = false

		if data.state == "down" and data.x and data.y then
			local now = self:now()
			v8.state = "down"

			if data.stuck then
				v8.stuckUntil = now + (data.time or 2.5)
				v8.sparkAt = now
				Sounds.play("MetalClang", 0.8, 0.55)
			end

			local x = v8.x
			local x2 = data.x
			v8.fromX = x
			v8.toX = x2
			local xMoveTime = math.abs(v8.x - data.x) > 1 and 0.55 or 0
			v8.xMoveAt = now
			v8.xMoveTime = xMoveTime
			local y = v8.y
			local y2 = data.y
			v8.fromY = y
			v8.toY = y2
			local moveTime = math.abs(v8.y - data.y) > 1 and 0.35 or 0
			v8.moveAt = now
			v8.moveTime = moveTime
		else
			local v9 = math.abs(v8.x - arm.home.x) > 1
			v8.state = data.state
			v8.fromY = v8.y
			local toY

			if data.state == "down" then
				toY = arm.down.y
			else
				toY = arm.home.y
			end

			v8.toY = toY
			v8.moveAt = self:now()
			local moveTime

			if data.state == "up" and data.time then
				moveTime = data.time
			else
				moveTime = v9 and 0.6 or data.state == "down" and 0.35 or 0.5
			end

			v8.moveTime = moveTime

			local x = v8.x
			local x2 = arm.home.x
			v8.fromX = x
			v8.toX = x2
			local now = self:now()
			local xMoveTime = not v9 and 0 or v8.moveTime
			v8.xMoveAt = now
			v8.xMoveTime = xMoveTime
			v8.stuckUntil = nil
			v8.landAt = nil
		end
	end
end

function OverseerViews:onArmAim(p)
	local arm = self.arms[p.index or 0]

	if not arm or arm.state == "dead" then
		return
	end

	arm.state = "aim"
	arm.follow = nil
	arm.locked = false
	arm.landAt = nil
	arm.stuckUntil = nil
	self:armGlow(arm, true)
end

function OverseerViews.onArmLock(p, p2)
	local arm = p.arms[p2.index or 0]

	if arm and arm.state == "aim" then
		arm.locked = true
	end
end

function OverseerViews:onArmSlam(data)
	local arm = self.arms[data.index or 0]

	if not arm or arm.state == "dead" or not data.x then
		return
	end

	local now = self:now()
	local time = data.time or 0.3
	arm.state = "slam"
	arm.locked = false
	self:armGlow(arm, false)
	local x = arm.x
	local x2 = data.x
	arm.fromX = x
	arm.toX = x2
	arm.xMoveAt = now
	arm.xMoveTime = time
	local y = arm.y
	local y2 = data.y
	arm.fromY = y
	arm.toY = y2
	arm.moveAt = now
	arm.moveTime = time
	local landAt = now + time
	local x3 = data.x
	local y3 = data.y
	arm.landAt = landAt
	arm.landX = x3
	arm.landY = y3
end

function OverseerViews:armGlow(p, flag: boolean)
	if flag then
		if p.glowBox then
			return
		end

		local holder = self.sprites:holder(self.matchView.view.layers.Structures, 5)
		p.glowBox = holder
		p.glow = Glow.attach(holder, "labBoss", 150, color4)
	elseif p.glowBox then
		p.glowBox:Destroy()
		p.glowBox = nil
		p.glow = nil
	end
end

function OverseerViews:slamLand(p: number, p2: number)
	local effects = self.matchView.effects

	if effects then
		effects:puff(p, p2, 80, color, 0.55)
		effects:sparks(p, p2 - 12, -1.5707963267948966, color2, 10)
	end

	if Sounds.has("LabArmDown") then
		Sounds.play("LabArmDown")
	else
		Sounds.play("AbomSmash", 0.6, 1.1)
	end
end

function OverseerViews:onCrush(data)
	local arm = self.arms[data.index or 0]

	if arm then
		arm.crushUntil = self:now() + 0.35
	end

	local x = data.x or 0
	local y = data.y or 0
	local effects = self.matchView.effects

	if effects then
		effects:puff(x, y - 10, 70, color, 0.6)
		effects:sparks(x, y - 20, -1.5707963267948966, color2, 14)
		effects:gibs(x, y - 12, v4, 10, 1.2)
	end

	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx then
		fx:scrapBits(x, y - 10, 40)
	end

	Sounds.play("MetalClang", 1, 0.7)
	Sounds.play("AbomSmash", 0.7, 1.2)
end

function OverseerViews:chain(data, p: number, p2: number, p3: number)
	local now = self:now()
	self.booms = self.booms or {}

	for i = 1, data.count do
		local progress = (i - 1) / math.max(1, data.count - 1)
		local v8 = data.count - 2 < i
		local booms = self.booms
		local v9 = {
			at = now + data.time * (i / data.count) ^ 0.6,
			x = 0,
			y = 0,
			name = 0,
			big = 0,
			progress = 0
		}
		local v10

		if v8 then
			v10 = p
		else
			v10 = p + (math.random() * 2 - 1) * data.spreadX
		end

		v9.x = v10
		local v11

		if v8 then
			v11 = (p2 + p3) / 2
		else
			v11 = p2 + math.random() * (p3 - p2)
		end

		v9.y = v11
		local name

		if v8 then
			name = data.finale
		else
			name = i % 3 == 0 and "fx_boom_mech" or i % 2 == 0 and "fx_boom_s" or "fx_boom_m"
		end

		v9.name = name

		v9.big = v8 or i % 3 == 0
		v9.progress = progress
		table.insert(booms, v9)
	end
end

function OverseerViews:updateBooms(p: number)
	local booms = self.booms

	if not booms then
		return
	end

	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local effects = self.matchView.effects

	for i = #booms, 1, -1 do
		local boom = booms[i]

		if not (boom.at <= p) then
			continue
		end

		table.remove(booms, i)
		local v8 = fx and fx:play(boom.name, boom.x, boom.y, {
			layer = "Effects",
			z = 8,
			always = true
		})

		if not v8 and fx and boom.name ~= "fx_boom_m" then
			v8 = fx:play("fx_boom_m", boom.x, boom.y, { layer = "Effects", z = 8, always = true })
		end

		if not v8 and effects then
			effects:burst(boom.x, boom.y, boom.big and 50 or 30, color5)
		end

		if effects and boom.big then
			effects:gibs(boom.x, boom.y, v4, 6, 1.1)
		end

		local v9 = 0.55 + 0.35 * boom.progress
		local v10 = 0.85 + 0.4 * boom.progress

		if Sounds.has("BossPopChain") then
			Sounds.play("BossPopChain", v9, v10)
		else
			Sounds.play("SmallExplosion", v9, v10)
		end
	end
end

function OverseerViews:onCarry(data)
	local arm = self.arms[data.index or 0]

	if not arm or arm.state == "dead" then
		return
	end

	arm.state = "carry"
	arm.follow = {
		slot = data.slot,
		fromX = data.x or arm.x,
		fromY = data.y or arm.y,
		toX = data.toX or arm.x,
		toY = data.toY or arm.y,
		at = self:now(),
		time = data.time or 1.5
	}
end

function OverseerViews:onEye(p)
	local eye = self.eye
	eye.id = p.id or eye.id

	if p.state == "down" and eye.state == "ceiling" then
		eye.fromY = eye.y
		eye.toY = self.spec.eye.y
		eye.moveAt = self:now()
		eye.moveTime = 1.2

		for _, arm in self.arms do
			if arm.middle then
				arm.hidden = true
			end
		end
	end

	if p.state == "rage" then
		self:setCore(2)
	end

	if p.state == "dead" then
		if not self.cleared then
			local eye2 = self.spec.eye

			if Sounds.has("LabEyeDeath") then
				Sounds.play("LabEyeDeath")
			else
				Sounds.play("KrakenHeadDeath", 0.8)
			end

			self:chain(v6, eye2.x, eye.y - v6.spreadY, eye.y + v6.spreadY * 0.4)
		end

		self.cleared = true
	end

	eye.state = p.state or eye.state
end

function OverseerViews:setOverload(p: number)
	self.overload = true
	local v8 = self:pick("map_ZombieLab_core")
	self:setCore(not (v8 and p <= #v8.frames) and 2 or p)
end

function OverseerViews:onClear()
	self.cleared = true

	if not self.overload then
		self:setCore(3)
	end
end

function OverseerViews.start(data, p)
	for _, v8 in p.arms or {} do
		local arm = data.arms[v8.index or 0]

		if not arm then
			continue
		end

		arm.id = v8.id
		arm.state = v8.state or "up"

		if arm.state == "dead" then
			arm.collapse = { pieces = {}, done = true }
		end

		local arm2 = data.spec.arms[arm.index]
		local v9

		if arm.state == "down" then
			v9 = arm2.down.y
		else
			v9 = arm2.home.y
		end

		arm.y = v9
		local y = arm.y
		local y2 = arm.y
		arm.fromY = y
		arm.toY = y2
	end

	if p.eye then
		data.eye.id = p.eye.id
		data.eye.state = p.eye.state or "ceiling"

		if data.eye.state ~= "ceiling" then
			data.eye.y = data.spec.eye.y
			local eye = data.eye
			local eye2 = data.eye
			local y = data.eye.y
			local y2 = data.eye.y
			eye.fromY = y
			eye2.toY = y2
		end
	end
end

local function easedX(arm, now: number) -- 1 equivalent call inferred from this helper
	if arm.xMoveTime <= 0 then
		return arm.toX
	end

	local v8 = math.clamp((now - arm.xMoveAt) / arm.xMoveTime, 0, 1)
	local v9 = v8 * v8 * (3 - v8 * 2)
	return arm.fromX + (arm.toX - arm.fromX) * v9
end

local function eased(data, now: number) -- 2 equivalent calls inferred from this helper
	if data.moveTime <= 0 then
		return data.toY
	end

	local v8 = math.clamp((now - data.moveAt) / data.moveTime, 0, 1)
	local v9 = 1 - (1 - v8) * (1 - v8)
	return data.fromY + (data.toY - data.fromY) * v9
end

local function flashing(p): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and p.tint ~= nil and (p.tintMix or 1) >= 0.5
end

function OverseerViews:flashName(p: string, flag: boolean)
	if flag and self.sprites:get(`{p}_flash`) then
		return `{p}_flash`
	end

	return p
end

function OverseerViews:stack(list, p, p2: number, p3: number, p4: string, p5: string?)
	local sprites = self.sprites
	local v8, v9 = self:pick(p4)
	local v10, v11

	if p5 then
		v10, v11 = self:pick(p5)
	else
		v11 = 1
	end

	local v12 = (not v8 and 8 or v8.frames[1][4]) * v9
	local v13 = 0

	if p then
		if v10 then
			v13 = v10.frames[1][4] * v11
			sprites:apply(p, v10, 1, false, v11, 0, v13)
		else
			sprites:apply(p, nil, 1)
		end
	end

	local v14 = sprites:px(p3 - p2) - v13
	local v15 = not (v8 and v14 > 0) and 0 or math.min(#list, (math.ceil(v14 / v12)))

	for k, item in list do
		if k <= v15 then
			sprites:apply(item, v8, 1, false, v9, 0, v13 + k * v12)
		else
			sprites:apply(item, nil, 1)
		end
	end
end

function OverseerViews:startCollapse(state, at: number)
	local sprites = self.sprites
	local layers = self.matchView.view.layers
	local arm = self.spec.arms[state.index]
	local floorY = math.max(state.y, arm.down.y)
	self:stack(state.segs, state.mount, 0, 0, "zombie_OverseerArm_seg", nil)
	sprites:apply(state.wreck, nil, 1)
	state.drawn = nil
	local pieces = {}
	local holder = sprites:holder(layers.Structures, 6)
	holder.Position = UDim2.fromScale(sprites:snap(state.x), sprites:snap(state.y))
	local slot = Sprites.slot(holder, 1)
	local v8, v9 = self:pick("zombie_OverseerArm")
	sprites:apply(slot, v8, 5, false, v9, 0, 0)
	table.insert(pieces, {
		box = holder,
		top = state.y,
		bottom = state.y,
		at = at,
		thud = 1,
		slot = slot,
		claw = true
	})

	local bottom = state.y - self.clawUp
	local v10 = state.hangY + math.floor((bottom - state.hangY) * 0.5)
	local function chunk(top: number, bottom2: number, flag: boolean, p: number, thud: number)
		if bottom2 - top < 2 then
			return
		end

		local holder2 = sprites:holder(layers.Structures, 6)
		holder2.Position = UDim2.fromScale(sprites:snap(state.x), sprites:snap(top))
		local v11 = slots(holder2, 48, 0)
		local v12

		if flag then
			v12 = Sprites.slot(holder2, 50)
		end

		self:stack(v11, v12, top, bottom2, "zombie_OverseerArm_seg", flag and "zombie_OverseerArm_mount" or nil)
		table.insert(pieces, {
			box = holder2,
			top = top,
			bottom = bottom2,
			at = at + p,
			thud = thud
		})
	end
	chunk(v10, bottom, false, 0.35, 2)
	chunk(state.hangY, v10, true, 0.75, 3)
	state.collapse = { pieces = pieces, floorY = floorY }
	self:chain(v5, state.x, state.hangY, state.y)
end

function OverseerViews:thud(p: number, p2: number, p3)
	local thud = p3.thud or 1
	local v8 = 34 * self.scale * (p3.claw and 1 or 1.25)
	Sounds.play("AbomSmash", v3[thud], v2[thud])
	Sounds.play("MetalClang", 0.8, v2[thud] * 0.85)
	local effects = self.matchView.effects

	if effects then
		effects:puff(p, p2 - 8, v8 * 1.6, color, 0.7)
		effects:sparks(p, p2 - 14, -1.5707963267948966, color2, 6 + thud * 3)

		if not p3.claw then
			effects:puff(p, p2 - 20, v8, color3, 0.5)
			effects:gibs(p, p2 - 12, v4, 6 + thud * 2, 1.2)
		end
	end

	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx then
		if not p3.claw then
			fx:scrapBits(p, p2 - 10, v8)
		end

		fx:dustPile(p, p2, v8)
	end
end

function OverseerViews:updateCollapse(p, landed: number)
	local collapse = p.collapse

	if collapse.done then
		return
	end

	local sprites = self.sprites
	local v8 = false

	for _, piece in collapse.pieces do
		if piece.gone then
			continue
		end

		v8 = true
		local v9 = landed - piece.at

		if v9 < 0 then
			continue
		end

		if piece.landed then
			local v10 = landed - piece.landed
			local label = piece.slot and piece.slot.label

			if v10 >= 3 then
				local effects = self.matchView.effects

				if effects then
					effects:puff(p.x, collapse.floorY - 12, 40 * self.scale, color, 0.5)
				end

				piece.box:Destroy()
				piece.gone = true
			elseif v10 >= 2.4 and label then
				label.ImageTransparency = math.floor((v10 - 2.4) / 0.08) % 2 == 0 and 0.65 or 0
			end
		else
			local v10 = 1300 * v9 * v9
			local v11 = math.max(0, collapse.floorY - piece.bottom)

			if v11 <= v10 then
				piece.landed = landed
				self:thud(p.x, collapse.floorY, piece)

				if piece.claw then
					v10 = v11
				else
					piece.box:Destroy()
					piece.gone = true
					continue
				end
			end

			piece.box.Position = UDim2.fromScale(sprites:snap(p.x), sprites:snap(piece.top + v10))
		end
	end

	if not v8 then
		collapse.done = true
	end
end

function OverseerViews:endCollapse(p)
	local collapse = p.collapse

	if not collapse then
		return
	end

	for _, piece in collapse.pieces do
		if piece.gone then
			continue
		end

		piece.box:Destroy()
		piece.gone = true
	end

	collapse.done = true
end

function OverseerViews:figureOf(p: number?)
	local selected = p and self.matchView.enemies.views[p]
	return selected, selected and selected.figure
end

function OverseerViews:update(_: number)
	local now = self:now()
	self:updateBooms(now)
	local enemies = self.matchView.enemies

	for _, arm in self.arms do
		if arm.hidden then
			if not arm.cleaned then
				arm.cleaned = true
				self:stack(arm.segs, arm.mount, 0, 0, "zombie_OverseerArm_seg", nil)
				self.sprites:apply(arm.wreck, nil, 1)
				self:endCollapse(arm)
			end
		elseif arm.state == "dead" then
			if not arm.collapse then
				self:startCollapse(arm, now)
			end

			self:updateCollapse(arm, now)
		else
			local figure, v8 = self:figureOf(arm.id)
			local follow = arm.follow

			if arm.state == "aim" and figure then
				local v9 = self.unit * 1 * (arm.locked and 2 or 1)
				local v10 = math.floor(now * 24) % 2 == 0 and 1 or -1
				arm.x = figure.x + v10 * v9
				arm.y = figure.y - (not arm.locked and 0 or v9 * 0.5)

				if arm.glowBox then
					arm.glowBox.Position = UDim2.fromScale(arm.x, arm.y - self.clawUp * 0.45)

					if arm.glow then
						local v11 = (arm.locked and 1.35 or 1) * 150 * (math.sin(now * 14) * 0.12 + 1)
						arm.glow.Size = UDim2.fromOffset(v11, v11)
					end
				end
			elseif arm.state == "slam" then
				local v9 = math.clamp((now - arm.moveAt) / math.max(0.01, arm.moveTime), 0, 1)
				local v10 = v9 * v9
				arm.x = arm.fromX + (arm.toX - arm.fromX) * v10
				arm.y = arm.fromY + (arm.toY - arm.fromY) * v10
			elseif follow then
				local players = self.matchView.players
				local v9 = players and players.views and players.views[follow.slot]

				if v9 then
					local x = v9.x
					local v10 = v9.y - self.clawHold
					arm.x = x
					arm.y = v10
				else
					local v10 = math.clamp((now - follow.at) / follow.time, 0, 1)
					arm.x = follow.fromX + (follow.toX - follow.fromX) * v10
					arm.y = follow.fromY + (follow.toY - follow.fromY) * v10 - self.clawHold
				end
			else
				arm.y = eased(arm, now) -- inferred equivalent call
				arm.x = easedX(arm, now) -- inferred equivalent call
			end

			local hang = self:hangOf(arm.x)
			local boxKey = math.round(arm.x) * 8192 + math.round(hang)

			if boxKey ~= arm.boxKey then
				arm.boxKey = boxKey
				arm.hangY = hang
				arm.box.Position = UDim2.fromScale(self.sprites:snap(arm.x), self.sprites:snap(hang))
				arm.drawn = nil
			end

			if arm.landAt and arm.landAt <= now then
				arm.landAt = nil
				self:slamLand(arm.landX, arm.landY)
			end

			if arm.stuckUntil then
				if arm.stuckUntil <= now then
					arm.stuckUntil = nil
				elseif arm.sparkAt <= now then
					arm.sparkAt = now + 0.22
					local effects = self.matchView.effects

					if effects then
						effects:sparks(arm.x, arm.y - 8, -1.5707963267948966 + (math.random() - 0.5) * 1.6, color2, 4)
					end
				end
			end

			if figure then
				self:sizeFigure(v8)
				figure.drawPin = {
					x = arm.x,
					y = arm.y,
					untilAt = enemies.time + 0.2
				}
				local v9 = now - arm.moveAt < arm.moveTime
				local v10

				if arm.state == "carry" then
					v10 = 3
				elseif arm.state == "aim" then
					v10 = self.warnFrame
				else
					v10 = arm.state == "slam" and 2
						or arm.crushUntil and now < arm.crushUntil and 3
						or arm.state == "down" and (v9 and 2 or 4)
						or v9 and 3
						or 1
				end

				if v8 and v8.setStillFrame then
					v8:setStillFrame(v10)
				end
			end

			local v9 = flashing(v8) -- inferred equivalent call
			local drawn = math.round(arm.y) + (v9 and 0.5 or 0)

			if drawn ~= arm.drawn then
				arm.drawn = drawn
				self:stack(
					arm.segs,
					arm.mount,
					arm.hangY,
					arm.y - self.clawUp,
					self:flashName("zombie_OverseerArm_seg", v9),
					self:flashName("zombie_OverseerArm_mount", v9)
				)

				self.sprites:apply(arm.wreck, nil, 1)
			end
		end
	end

	local eye = self.eye
	eye.y = eased(eye, now) -- inferred equivalent call
	local figure, v8 = self:figureOf(eye.id)

	if figure then
		self:sizeFigure(v8)
		figure.drawPin = {
			x = self.spec.eye.x,
			y = eye.y,
			untilAt = enemies.time + 0.2
		}

		if v8 and v8.setStillFrame then
			v8:setStillFrame(v[eye.state] or 1)
		end
	end

	local core = self.spec.core
	local v9 = flashing(v8) -- inferred equivalent call
	local neckDrawn = math.round(eye.y) + (self.cleared and 0.5 or 0) + (v9 and 0.25 or 0)

	if core and neckDrawn ~= self.neckDrawn then
		self.neckDrawn = neckDrawn
		self.neckBox.Position = UDim2.fromScale(self.sprites:snap(self.spec.eye.x), self.sprites:snap(core.y))
		self:stack(self.neck, nil, core.y, eye.y - self.eyeUp, self:flashName("zombie_OverseerEye_neck", v9), nil)

		if self.cleared and not figure then
			local v10, v11 = self:pick("zombie_OverseerEye")
			self.sprites:apply(self.neckWreck, v10, 5, false, v11, 0, self.sprites:px(eye.y - core.y))
		end
	end
end

function OverseerViews:barWorld()
	local now = os.clock()

	if now - self.barAt < 1 and self.barY then
		return self.barY
	end

	self.barAt = now
	local hud = self.matchView.hud
	local raidHead = hud and hud.raidHead
	local frame = raidHead and raidHead.frame
	local scale = self.matchView.view.scale or 1

	if frame and frame.Visible then
		local screenGui = frame:FindFirstAncestorOfClass("ScreenGui")
		local v8 = screenGui and screenGui.IgnoreGuiInset and 0 or GuiService:GetGuiInset().Y
		self.barY = (frame.AbsolutePosition.Y + frame.AbsoluteSize.Y + v8 + 8) / scale
	else
		self.barY = 0
	end

	return self.barY
end

function OverseerViews:cameraPull(p: number, p2: number, p3: number)
	local v8 = not (v7[self.lab.phase] and self.coreTop) and 0
		or math.max(0, p2 - math.max(self.coreTop - self:barWorld() + p3 / 2, p2 - p3 * 0.31999999999999995))

	self.pull += (v8 - self.pull) * math.min(1, p * 3)
	return self.pull
end

function OverseerViews:destroy()
	for _, arm in self.arms do
		self:armGlow(arm, false)
		self:endCollapse(arm)
		arm.box:Destroy()
	end

	self.neckBox:Destroy()

	if self.coreBox then
		self.coreBox:Destroy()
	end
end

return OverseerViews