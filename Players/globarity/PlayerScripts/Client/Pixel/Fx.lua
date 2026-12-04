local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local FxNumbers = require(script.Parent.FxNumbers)
local Glow = require(script.Parent.Glow)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Pool = require(script.Parent.Parent.Util.Pool)
local Juice = require(script.Parent.Juice)
local Recoil = require(script.Parent.Recoil)
local Sprites = require(script.Parent.Sprites)

local isStudio = RunService:IsStudio()

local color = Color3.fromRGB(236, 234, 228)

local color2 = Color3.fromRGB(142, 232, 255)

local v = { shell = "fx_casing_shell", bone = "fx_casing_bone", boneBig = "fx_casing_bone_l" }

local v2 = { 4, 6 }

local v3 = { "fx_debris_rock", "fx_debris_pebble", "fx_debris_metal", "fx_debris_plate" }

local v4 = { "fx_ring_s", "fx_ring" }

local v5 = { "fx_burst_s", "fx_burst" }

local color3 = Color3.fromRGB(226, 244, 255)
local v6 = { 0.65, 0.78, 0.9 }

local v7 = {
	s = "fx_flash_pop_s",
	m = "fx_flash_pop_m",
	l = "fx_flash_pop_l",
	xl = "fx_flash_pop_l"
}

local color4 = Color3.fromRGB(255, 220, 110)
local color5 = Color3.fromRGB(110, 255, 190)

local color6 = Color3.fromRGB(255, 214, 110)
local v8 = {
	fx_hit = Color3.fromRGB(255, 196, 80),
	fx_hit_soul = Color3.fromRGB(176, 96, 255),
	fx_hit_plasma = Color3.fromRGB(255, 90, 220)
}

local v9 = {
	{ 18, "fx_dust_pile_s" },
	{ 26, "fx_dust_pile_m" },
	{ 40, "fx_dust_pile_l" }
}

local Fx = {}
Fx.__index = Fx

local v10 = false
local v11 = -1e999
local function popOn(): boolean -- 1 equivalent call inferred from this helper
	if not Juice.on() then
		return false
	end

	if not isStudio then
		return true
	end

	local now = os.clock()

	if now - v11 > 0.25 then
		v11 = now
		v10 = Workspace:GetAttribute("FlashPopOff") == true
	end

	return not v10
end

function Fx.isIcy(color7: Color3): boolean
	return color7.B > color7.R + 0.1
end

local function setEntryVisible(p, visible: boolean)
	p.holder.Visible = visible
end

local function parkEntry(p)
	p.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
end

function Fx.new(sprites, matchView)
	local object = setmetatable({}, Fx)
	object.sprites = sprites
	object.matchView = matchView
	object.layers = matchView.view.layers
	object.pools = {}
	object.active = {}
	object.popups = {}
	object.casings = {}
	object.piles = {}
	object:refreshTier()
	object.popupPool = Pool.new(function()
		local holder = sprites:holder(object.layers.Effects)
		return {
			holder = holder,
			icon = Sprites.slot(holder, 1),
			glyphs = {},
			scale = 1,
			glow = Glow.label(holder, 0)
		}
	end, setEntryVisible, parkEntry)
	local numbers

	if sprites:get("font_digits") then
		numbers = FxNumbers.new(object)
	end

	object.numbers = numbers
	return object
end

function Fx:poolFor(p: string, p2: string?)
	local v12 = p2 or p
	local v13 = self.pools[v12]

	if v13 then
		return v13
	end

	local sprites = self.sprites
	local layer = self.layers[p]
	v13 = Pool.new(function()
		local holder = sprites:holder(layer)
		return { holder = holder, slot = Sprites.slot(holder, 1) }
	end, setEntryVisible, parkEntry)

	self.pools[v12] = v13

	return v13
end

function Fx:play(p: string, p2: number, p3: number, data)
	local sprite = self.sprites:get(p)

	if not sprite or #self.active >= self.maxActive and not (data and data.always) then
		return nil
	end

	local poolFor = self:poolFor(data and data.layer or "Effects", data and data.pool)
	local v12 = poolFor:acquire()
	v12.pool = poolFor
	v12.released = false
	v12.serial = (v12.serial or 0) + 1
	v12.sprite = sprite
	v12.first = data and data.first or 1
	v12.count = data and data.count or #sprite.frames
	local delay = data and data.delay or 0
	v12.age = -(data and data.hold or 0) - delay
	v12.hidden = delay > 0
	v12.fps = data and data.fps or Sprites.fps(sprite, nil, 12)
	v12.x = p2
	v12.y = p3
	v12.scale = data and data.scale or 1
	local flipped

	if data then
		flipped = data.flipped or false
	else
		flipped = false
	end

	v12.flipped = flipped
	v12.follow = nil
	local life

	if data then
		life = data.life or nil
	end

	v12.life = life
	local loop

	if data then
		loop = data.loop or false
	else
		loop = false
	end

	v12.loop = loop
	v12.stopped = false
	v12.fade = data and data.fade or 0
	v12.alpha = 0
	v12.see = data and data.see or 0
	v12.holder.ZIndex = data and data.z or 1
	v12.holder.Rotation = data and data.rotation or 0
	v12.holder.Position = UDim2.fromScale(self.sprites:snap(p2), self.sprites:snap(p3))
	v12.slot.label.ImageColor3 = data and data.color or Color3.new(1, 1, 1)
	v12.slot.label.ImageTransparency = v12.hidden and 1 or v12.see
	Sprites.reset(v12.slot)
	self.sprites:apply(v12.slot, sprite, v12.first, v12.flipped, v12.scale)

	local glow = data and data.glow
	local v13

	if not (glow or data and data.noGlow) then
		v13 = Glow.SPRITES[p]
	end

	local v14 = glow or v13 and v13.kind
	v12.glowLife = nil

	if v14 then
		v12.glow = v12.glow or Glow.label(v12.holder, 0)

		if Glow.take(v12, v14) then
			local glowSpec = v12.glowSpec

			if v13 then
				local v15 = sprite.frames[v12.first] or sprite.frames[1]
				local v16 = v15[3]
				local v17 = v15[4]
				local radius = sprite.radius or math.max(v16, v17) / 2
				local v18 = ((v15[5] or 0) + v16 / 2 - sprite.anchor[1]) * v12.scale
				local v19 = ((v15[6] or 0) + v17 / 2 - sprite.anchor[2]) * v12.scale
				v12.glowAngle = nil
				local round = Glow.round

				local v20 = radius * 2 * (glowSpec.spread or 1.5) * v12.scale
				local color7 = data and data.color or v13.color

				if v12.flipped then
					v18 = -v18
				end

				round(v12, v20, color7, v18, v19)

				v12.glowLife = glowSpec.life
			else
				local glowSize = data.glowSize or glowSpec.size
				local glowAngle = data.glowAngle
				local glowForward = data.glowForward or 0
				v12.glowAngle = glowAngle
				v12.glowForward = glowForward
				self:reglow(v12, typeof(glowSize) ~= "number" and 16 or glowSize, data.glowColor or Color3.new(1, 1, 1))
			end

			if v12.hidden then
				v12.glow.ImageTransparency = 1
			end
		end
	elseif v12.glow then
		Glow.off(v12)
	end

	table.insert(self.active, v12)
	return v12
end

function Fx:glowPulse(p: number, p2: number, p3: number, color7: Color3, life: number, value: string?)
	local v12 = value or "Effects"
	local poolFor = self:poolFor(v12, v12 == "Effects" and "glowPulse" or `glowPulse{v12}`)
	local entry = poolFor:acquire()
	entry.glow = entry.glow or Glow.label(entry.holder, 0)

	if not Glow.take(entry, "pulse") then
		poolFor:release(entry)
		return
	end

	entry.holder.ZIndex = 1
	entry.holder.Rotation = 0
	entry.holder.Position = UDim2.fromScale(self.sprites:snap(p), self.sprites:snap(p2))
	Glow.round(entry, p3 / self.sprites.unit, color7)
	self.pulses = self.pulses or {}
	table.insert(self.pulses, { entry = entry, pool = poolFor, age = 0, life = life })
end

function Fx:updatePulses(p: number)
	local pulses = self.pulses

	for i = #pulses, 1, -1 do
		local puls = pulses[i]
		puls.age += p
		local entry = puls.entry

		if puls.age >= puls.life or not entry.glowOn then
			Glow.off(entry)
			puls.pool:release(entry)
			pulses[i] = pulses[#pulses]
			pulses[#pulses] = nil
		else
			local alpha = entry.glowSpec.alpha
			entry.glow.ImageTransparency = alpha + (1 - alpha) * (puls.age / puls.life)
		end
	end
end

function Fx:reglow(data, p: number, color7: Color3?)
	if not (data and data.glowOn) then
		return
	end

	local v12 = p * data.scale
	local v13, v14

	if data.glowAngle then
		local glowAngle = math.rad(data.glowAngle)
		v13 = math.cos(glowAngle) * v12 * data.glowForward
		v14 = math.sin(glowAngle) * v12 * data.glowForward
	else
		v13 = 0
		v14 = 0
	end

	Glow.round(data, v12, color7 or data.glow.ImageColor3, v13, v14)
end

function Fx.stop(_, p)
	if p then
		p.stopped = true
		p.loop = true
	end
end

function Fx.move(p, state, p2: number, p3: number)
	if state and state.loop and not state.stopped then
		state.x = p2
		state.y = p3
		state.holder.Position = UDim2.fromScale(p.sprites:snap(p2), p.sprites:snap(p3))
	end
end

local color7 = Color3.fromRGB(255, 226, 150)

local nowsByFollow = {}

function Fx:flashName(p: string, value: string?, p2: string?)
	if p2 then
		if self.sprites:get(`{p2}_{p}`) then
			return `{p2}_{p}`
		end

		if self.sprites:get(`{p2}_big`) then
			return `{p2}_big`
		end

		if self.sprites:get(p2) then
			return p2
		end
	end

	return `fx_flash_{p}{value or ""}`
end

function Fx:flashOptions(p: string, p2: number, color8: Color3?, p3: string?, p4: string?)
	local flashName = self:flashName(p, p3, p4)
	local v12 = self.sprites:get(flashName)
	local directions = v12 and v12.directions or 16
	local framesPerDirection = v12 and v12.framesPerDirection or 3
	return flashName, {
		first = math.round(p2 / (360 / directions)) % directions * framesPerDirection + 1,
		count = framesPerDirection,
		color = color8
	}
end

function Fx:setPopupText(state, amount: number)
	local sprites = self.sprites
	local fontDigits = sprites:get("font_digits")
	local scale = state.scale
	local fxDiamond = sprites:get("fx_diamond")
	sprites:apply(state.icon, fxDiamond, 1, false, scale)
	local v12 = (math.ceil(fxDiamond.frames[1][3] / 2) + 1) * scale
	local v13 = -math.floor(fontDigits.frames[1][4] / 2) * scale
	FxNumbers.write(sprites, fontDigits, state.glyphs, state.holder, `+{amount}`, v12, v13, scale, color2, state.alpha)

	state.amount = amount
end

function Fx:diamondPopup(p: number, p2: number, p3: number, flag: boolean?)
	local v12 = p2 - 46

	for _, v13 in flag and {} or self.popups do
		if not (v13.age < 0.2) or v13.big then
			continue
		end

		local v14 = v13.x - p
		local v15 = v13.y - v12

		if v14 * v14 + v15 * v15 <= 14400 then
			self:setPopupText(v13, v13.amount + p3)
			v13.age = 0
			return
		end
	end

	if #self.popups >= 8 then
		local popup = self.popups[#self.popups]
		self:setPopupText(popup, popup.amount + p3)
	else
		local v13 = self.popupPool:acquire()
		v13.x = p
		v13.y = v12
		v13.age = 0
		v13.big = flag == true
		v13.scale = self.numbers:scaleFor(10) * (flag and 2 or 1)
		self:setPopupText(v13, p3)
		v13.alpha = nil

		self:fadePopup(v13, 0)
		v13.holder.Position = UDim2.fromScale(self.sprites:snap(p), self.sprites:snap(v12))
		table.insert(self.popups, v13)
	end
end

function Fx:fadePopup(state, p: number)
	if state.alpha == p then
		return
	end

	state.alpha = p
	state.icon.label.ImageTransparency = p

	if state.glowOn then
		state.glow.ImageTransparency = state.glowSpec.alpha + (1 - state.glowSpec.alpha) * p
	end

	for _, glyph in state.glyphs do
		glyph.label.ImageTransparency = p
	end
end

function Fx:updatePopups(p: number)
	local popups = self.popups
	local v12 = 1

	while v12 <= #popups do
		local popup = popups[v12]
		popup.age += p

		if popup.age >= 0.9 then
			Glow.off(popup)
			self.popupPool:release(popup)
			popups[v12] = popups[#popups]
			popups[#popups] = nil
		else
			local v13 = math.min(1, popup.age / 0.6000000000000001) * 24
			popup.holder.Position = UDim2.fromScale(self.sprites:snap(popup.x), self.sprites:snap(popup.y - v13))
			local v14 = (popup.age - 0.6000000000000001) / 0.3
			self:fadePopup(popup, not (v14 > 0) and 0 or math.round(v14 * 4) / 4)
			v12 += 1
		end
	end
end

function Fx:refreshTier()
	self.tierVersion = LowEnd.version
	self.maxActive = LowEnd.pick(160, 96, 48)
	self.maxDebris = LowEnd.pick(48, 24, 12)
	self.maxCasings = LowEnd.pick(60, 36, 18)
	self.maxPiles = LowEnd.pick(40, 24, 12)
end

function Fx:update(p: number)
	if self.tierVersion ~= LowEnd.version then
		self:refreshTier()
	end

	local fxSlow

	if isStudio then
		fxSlow = Workspace:GetAttribute("FxSlow")
	end

	if typeof(fxSlow) == "number" and fxSlow > 0 then
		p *= fxSlow
	end

	self:updatePopups(p)

	if self.numbers then
		self.numbers:update(p)
	end

	local active = self.active
	local v12 = 1

	while v12 <= #active do
		local v13 = active[v12]
		v13.age += p
		local v14 = math.floor(math.max(0, v13.age) * v13.fps) + 1

		if v13.loop then
			if v13.stopped then
				v14 = v13.count + 1
			else
				v14 = (v14 - 1) % v13.count + 1
			end
		elseif v13.life then
			v14 = math.min(v14, v13.count)

			if v13.age >= v13.life then
				v14 = v13.count + 1
			elseif v13.fade > 0 and not v13.hidden then
				local v15 = (v13.age - (v13.life - v13.fade)) / v13.fade
				local alpha = not (v15 > 0) and 0 or math.ceil(math.min(v15, 1) * 3) / 4

				if alpha ~= v13.alpha then
					v13.alpha = alpha
					v13.slot.label.ImageTransparency = v13.see + (1 - v13.see) * alpha
				end
			end
		end

		if v13.count < v14 then
			if v13.glowOn then
				Glow.off(v13)
			end

			v13.released = true
			v13.pool:release(v13)
			active[v12] = active[#active]
			active[#active] = nil
		else
			if v13.hidden and v13.age >= 0 then
				v13.hidden = false
				v13.slot.label.ImageTransparency = v13.see

				if v13.glowOn then
					v13.glow.ImageTransparency = v13.glowSpec.alpha
				end
			end

			if v13.glowLife and v13.glowOn and not v13.hidden then
				local alpha = v13.glowSpec.alpha

				local v15 = v13.age / v13.glowLife
				local v16 = v15 ~= v15 and 1 or math.min(math.max(v15, 0), 1)
				local imageTransparency = alpha + (1 - alpha) * v16

				if math.abs(imageTransparency - v13.glow.ImageTransparency) > 0.02 then
					v13.glow.ImageTransparency = imageTransparency
				end
			end

			if v13.follow then
				local shooterPosition, v15 = self.matchView:shooterPosition(v13.follow)

				if shooterPosition then
					v13.holder.Position = UDim2.fromScale(
						self.sprites:snap(shooterPosition + v13.offsetX),
						self.sprites:snap(v15 + v13.offsetY)
					)
				end
			end

			self.sprites:apply(v13.slot, v13.sprite, v13.first + v14 - 1, v13.flipped, v13.scale)
			v12 += 1
		end
	end

	if #self.casings > 0 then
		self:updateCasings(p)
	end

	if #self.piles > 0 then
		self:updatePiles(p)
	end

	if self.rails and #self.rails > 0 then
		self:updateRails(p)
	end

	if self.pulses and #self.pulses > 0 then
		self:updatePulses(p)
	end

	if self.traces and #self.traces > 0 then
		self:updateTraces(p)
	end

	if self.shots then
		self.shots:claimMuzzle(nil, nil)
		self.lastShotBullets = nil
	end

	if self.blasts then
		self.blasts:update(p)
	end

	if self.shots then
		self.shots:update(p)
	end

	if self.bits then
		self.bits:update(p)
	end
end

function Fx.pick(p, items, p2: number, p3: number)
	local sprites = p.sprites
	local v12 = 1e999
	local v13 = nil
	local v14 = 1

	for _, item in items do
		local v15 = sprites:get(item)

		if not v15 then
			continue
		end

		local v16 = (v15.radius or v15.frames[1][3] / 2) * sprites.unit

		for i = 1, p3 do
			local v17 = math.abs((math.log(v16 * i / math.max(p2, 1)))) + (i - 1) * 0.25

			if not (v17 < v12) then
				continue
			end

			v14 = i
			v13 = item
			v12 = v17
		end
	end

	return v13, v14
end

function Fx:ring(p: number, p2: number, p3: number, color8: Color3, p4: number?): boolean
	local v12, scale = self:pick(v4, p3, 6)

	if not v12 then
		return false
	end

	local v13 = self.sprites:get(v12)
	local fps

	if p4 then
		fps = #v13.frames / p4
	end

	self:play(v12, p, p2, { scale = scale, color = color8, fps = fps })

	return true
end

function Fx:smoke(p: number, p2: number, p3: number, color8: Color3, p4: number): boolean
	local fxSmoke = self.sprites:get("fx_smoke")

	if not fxSmoke then
		return false
	end

	self:play("fx_smoke", p, p2, {
		scale = math.clamp(math.round(p3 * 1.6 / (fxSmoke.frames[1][3] * self.sprites.unit)), 1, 3),
		color = color8,
		fps = #fxSmoke.frames / math.max(p4, 0.1)
	})
	return true
end

function Fx:railBeam(p: number, p2: number, p3: number, p4: number, imageColor: Color3?, scale: number, life: number, p5: string?): boolean
	local sprite = p5 and self.sprites:get(p5) or self.sprites:get("fx_rail_beam")

	if not sprite then
		return false
	end

	local sprites = self.sprites
	local holder = sprites:holder(self.layers.Effects, 3)
	holder.Position = UDim2.fromScale(sprites:snap(p), sprites:snap(p2))
	holder.Rotation = math.deg((math.atan2(p4 - p2, p3 - p)))
	local v12 = math.clamp(math.ceil(math.sqrt((p3 - p) ^ 2 + (p4 - p2) ^ 2) / (scale * 8 * sprites.unit)), 1, 90)
	local slots = {}

	for i = 1, v12 do
		local slot = Sprites.slot(holder, 1)

		if imageColor then
			slot.label.ImageColor3 = imageColor
		end

		sprites:apply(slot, sprite, 1, false, scale, (i - 1) * 8 * scale, 0)
		slots[i] = slot
	end

	local v13 = {
		holder = holder,
		slots = slots,
		sprite = sprite,
		scale = scale,
		age = 0,
		life = life,
		fps = Sprites.fps(sprite, nil, 20),
		frame = 1,
		glow = Glow.label(holder, 0)
	}

	if Glow.take(v13, "beam") then
		local v14 = v12 * 8 * scale
		local v15 = sprite.frames[1][4] * scale * v13.glowSpec.thick
		v13.glow.Size = UDim2.fromOffset(v14 + v15, v15)
		v13.glow.Position = UDim2.fromOffset(v14 / 2, 0)
		v13.glow.ImageColor3 = imageColor or color6
		v13.glow.ImageTransparency = v13.glowSpec.alpha
	end

	self.rails = self.rails or {}
	table.insert(self.rails, v13)
	return true
end

function Fx:traceLine(p: number, p2: number, color8: Color3?)
	local tracePool = self.tracePool

	if not tracePool then
		local effects = self.layers.Effects
		tracePool = Pool.new(function()
			local trace = Instance.new("Frame")
			trace.Name = "Trace"
			trace.AnchorPoint = Vector2.new(0.5, 0.5)
			trace.BorderSizePixel = 0
			trace.BackgroundColor3 = color3
			trace.ZIndex = 3
			trace.Parent = effects
			return trace
		end)

		self.tracePool = tracePool
		self.traces = {}
	end

	if #self.traces >= 24 then
		return nil
	end

	local line = tracePool:acquire()
	line.BackgroundTransparency = 1
	line.BackgroundColor3 = color8 or color3
	local v12 = {
		line = line,
		x1 = p,
		y1 = p2,
		x2 = p,
		y2 = p2,
		age = 0,
		life = 1e999,
		alpha = -1
	}
	table.insert(self.traces, v12)
	return v12
end

function Fx:traceFrom(state, x1: number, y1: number)
	state.x1 = x1
	state.y1 = y1
	self:traceTo(state, state.x2, state.y2)
end

function Fx:traceTo(state, x2: number, y2: number)
	state.x2 = x2
	state.y2 = y2
	local v12 = x2 - state.x1
	local v13 = y2 - state.y1
	local v14 = math.sqrt(v12 * v12 + v13 * v13)
	local line = state.line
	line.Position = UDim2.fromScale((state.x1 + x2) / 2, (state.y1 + y2) / 2)
	line.Size = UDim2.fromScale(v14, self.sprites.unit)
	line.Rotation = math.deg((math.atan2(v13, v12)))

	if state.alpha < 0 then
		state.alpha = v6[1]
		line.BackgroundTransparency = state.alpha
	end
end

function Fx.traceEnd(_, p, p2: number)
	p.fadeFrom = p.age
	p.life = p.age + p2
end

function Fx:updateTraces(p: number)
	local traces = self.traces

	for i = #traces, 1, -1 do
		local trace = traces[i]
		trace.age += p

		if trace.age >= trace.life then
			self.tracePool:release(trace.line)
			traces[i] = traces[#traces]
			traces[#traces] = nil
		elseif trace.fadeFrom and trace.alpha >= 0 then
			local v12 = (trace.age - trace.fadeFrom) / (trace.life - trace.fadeFrom)
			local v13 = v6[math.clamp(math.floor(v12 * #v6) + 1, 1, #v6)]

			if v13 ~= trace.alpha then
				trace.alpha = v13
				trace.line.BackgroundTransparency = v13
			end
		end
	end
end

function Fx:updateRails(p: number)
	local rails = self.rails

	for i = #rails, 1, -1 do
		local rail = rails[i]
		rail.age += p

		if rail.age >= rail.life then
			Glow.off(rail)
			rail.holder:Destroy()
			table.remove(rails, i)
		else
			local frame = math.floor(rail.age * rail.fps) % #rail.sprite.frames + 1

			if frame ~= rail.frame then
				rail.frame = frame

				for k, slot in rail.slots do
					self.sprites:apply(slot, rail.sprite, frame, false, rail.scale, (k - 1) * 8 * rail.scale, 0)
				end
			end

			local v12 = (rail.age / rail.life - 0.6) / 0.4
			local v13 = not (v12 > 0) and 0 or math.round(math.min(v12, 1) * 4) / 4

			if v13 ~= rail.alpha then
				rail.alpha = v13

				for _, slot in rail.slots do
					slot.label.ImageTransparency = v13
				end

				if rail.glowOn then
					local alpha = rail.glowSpec.alpha
					rail.glow.ImageTransparency = alpha + (1 - alpha) * v13
				end
			end
		end
	end
end

function Fx:casing(p: number, p2: number, p3: number, value: number?, p4: string?): boolean
	local v12 = p4 and v[p4]
	local v13 = v12 and self.sprites:get(v12)

	if p4 == "boneBig" and not v13 then
		v13 = self.sprites:get("fx_casing_bone")
	end

	local v14 = not v13 or p4 == "shell"
	local sprite = v13 or self.sprites:get("fx_casing")

	if not sprite then
		return false
	end

	local linger

	if self.juice == nil then
		linger = false
	else
		linger = Juice.on()
	end

	if #self.casings - (self.debrisCount or 0) >= self.maxCasings and not (linger and self:dropOldestCasing()) then
		return true
	end

	local v15 = p3 + (math.cos(p3) >= 0 and -1 or 1) * 3.141592653589793 / 2 + (math.random() - 0.5) * 0.6
	local v16 = (50 + math.random() * 60) * Recoil.CASING_SPEED
	local poolFor = self:poolFor("Effects", "casing")
	local entry = poolFor:acquire()
	entry.holder.ZIndex = 3
	entry.slot.label.ImageColor3 = Color3.new(1, 1, 1)
	entry.slot.label.ImageTransparency = 0
	Sprites.reset(entry.slot)
	table.insert(self.casings, {
		entry = entry,
		pool = poolFor,
		sprite = sprite,
		x = p,
		y = p2,
		z = 4,
		vx = math.cos(v15) * v16 - math.cos(p3) * 30,
		vy = math.sin(v15) * v16 * 0.5,
		vz = (170 + math.random() * 90) * Recoil.CASING_UP,
		age = 0,
		phase = math.random(0, #sprite.frames - 1),
		fps = Sprites.fps(sprite, nil, 16),
		life = linger and 2.5 or Recoil.CASING_LIFE,
		linger = linger,
		scale = v14 and (value or 0) >= Recoil.BIG_CASING_RECOIL and 2 or 1,
		shown = 0
	})

	return true
end

function Fx:dustPile(p: number, p2: number, p3: number): boolean
	if not (self.juice and Juice.on()) then
		return false
	end

	local v12 = "fx_dust_pile_l"
	local scale = 2

	for _, v13 in v9 do
		if p3 <= v13[1] then
			v12 = v13[2]
			scale = 1
			break
		end
	end

	local sprite = self.sprites:get(v12)

	if not sprite then
		return false
	end

	local piles = self.piles

	if #piles >= self.maxPiles then
		local v13 = table.remove(piles, 1)
		v13.pool:release(v13.entry)
	end

	local poolFor = self:poolFor("Marks", "pile")
	local entry = poolFor:acquire()
	entry.holder.ZIndex = 1
	entry.slot.label.ImageColor3 = Color3.new(1, 1, 1)
	entry.slot.label.ImageTransparency = 0
	Sprites.reset(entry.slot)
	local flipped = math.random() < 0.5
	self.sprites:apply(entry.slot, sprite, 1, flipped, scale)
	entry.holder.Position = UDim2.fromScale(self.sprites:snap(p), self.sprites:snap(p2))
	table.insert(piles, {
		entry = entry,
		pool = poolFor,
		sprite = sprite,
		flipped = flipped,
		scale = scale,
		age = 0,
		frame = 1,
		frameTime = 1 / Sprites.fps(sprite, nil, 5),
		shown = 0
	})

	return true
end

function Fx:updatePiles(p: number)
	local piles = self.piles
	local v12 = 1

	while v12 <= #piles do
		local pile = piles[v12]
		pile.age += p

		if pile.age >= 10 then
			pile.pool:release(pile.entry)
			table.remove(piles, v12)
		else
			if pile.frame == 1 and pile.age >= pile.frameTime and #pile.sprite.frames > 1 then
				pile.frame = 2
				self.sprites:apply(pile.entry.slot, pile.sprite, 2, pile.flipped, pile.scale)
			end

			local v13 = (pile.age - 9) / 1

			if v13 > 0 then
				local v14 = math.ceil(math.min(v13, 1) * 3) / 4

				if v14 ~= pile.shown then
					pile.shown = v14
					pile.entry.slot.label.ImageTransparency = v14
				end
			end

			v12 += 1
		end
	end
end

function Fx:releaseCasing(state)
	local entry = state.entry

	if not entry.holder.Parent then
		return
	end

	if state.grounded then
		state.grounded = false
		entry.holder.Parent = self.layers.Effects
		entry.holder.ZIndex = 3
	end

	state.pool:release(entry)
end

function Fx:dropOldestCasing(): boolean
	local casings = self.casings
	local v12 = 1e999
	local v13 = nil

	for k, casing in casings do
		if not (casing.restAt and casing.restAt < v12) then
			continue
		end

		v12 = casing.restAt
		v13 = k
	end

	if not v13 then
		return false
	end

	self:releaseCasing(casings[v13])
	casings[v13] = casings[#casings]
	casings[#casings] = nil
	return true
end

function Fx:debris(p: number, p2: number, p3: number, p4): boolean
	local v12 = p4 or v3
	local sprites = self.sprites

	if not sprites:get(v12[1]) then
		return false
	end

	local poolFor = self:poolFor("Effects", "casing")

	for i = 1, p3 do
		if (self.debrisCount or 0) >= self.maxDebris then
			break
		end

		local sprite = sprites:get(v12[(i - 1) % #v12 + 1])

		if not sprite then
			continue
		end

		self.debrisCount = (self.debrisCount or 0) + 1
		local v13 = math.random() * 3.141592653589793 * 2
		local v14 = 60 + math.random() * 150
		local entry = poolFor:acquire()
		entry.holder.ZIndex = 3
		entry.slot.label.ImageColor3 = Color3.new(1, 1, 1)
		entry.slot.label.ImageTransparency = 0
		Sprites.reset(entry.slot)
		table.insert(self.casings, {
			entry = entry,
			pool = poolFor,
			sprite = sprite,
			x = p,
			y = p2,
			z = 6,
			vx = math.cos(v13) * v14,
			vy = math.sin(v13) * v14 * 0.6,
			vz = 150 + math.random() * 170,
			age = 0,
			phase = math.random(0, #sprite.frames - 1),
			fps = Sprites.fps(sprite, nil, 12),
			shown = 0,
			life = 0.9 * (0.8 + math.random() * 0.4),
			scale = 1,
			flipped = math.random() < 0.5,
			debris = true
		})
	end

	return true
end

function Fx:ash(p: number, p2: number, p3: number, p4: number, p5: number): boolean
	local fxEmber = self.sprites:get("fx_ember")

	if not fxEmber then
		return false
	end

	local poolFor = self:poolFor("Effects", "casing")

	for _ = 1, p5 do
		if (self.debrisCount or 0) >= self.maxDebris then
			break
		end

		self.debrisCount = (self.debrisCount or 0) + 1
		local entry = poolFor:acquire()
		entry.holder.ZIndex = 3
		entry.slot.label.ImageColor3 = Color3.new(1, 1, 1)
		entry.slot.label.ImageTransparency = 0
		Sprites.reset(entry.slot)
		local baseX = p + (math.random() * 2 - 1) * p3
		table.insert(self.casings, {
			entry = entry,
			pool = poolFor,
			sprite = fxEmber,
			x = baseX,
			baseX = baseX,
			y = p2,
			z = p4 * (0.3 + math.random() * 0.7),
			vx = (math.random() * 2 - 1) * 12,
			vy = 0,
			vz = 15 + math.random() * 25,
			age = 0,
			phase = math.random(0, #fxEmber.frames - 1),
			swayPhase = math.random() * 3.141592653589793 * 2,
			fps = Sprites.fps(fxEmber, nil, 12),
			shown = 0,
			life = 2.2 + math.random() * 0.8,
			scale = 1,
			flipped = math.random() < 0.5,
			debris = true,
			ash = true
		})
	end

	return true
end

function Fx:updateCasings(p: number)
	local sprites = self.sprites
	local casings = self.casings

	for i = #casings, 1, -1 do
		local casing = casings[i]
		casing.age += p
		local life = casing.life or 0.55

		if life <= casing.age then
			if casing.debris then
				self.debrisCount -= 1
			end

			self:releaseCasing(casing)
			casings[i] = casings[#casings]
			casings[#casings] = nil
		elseif casing.restAt then
			local v12 = (casing.age - (life - 0.4)) / 0.4
			local v13 = not (v12 > 0) and 0 or math.ceil(math.min(v12, 1) * 3) / 4

			if v13 ~= casing.shown then
				casing.shown = v13
				casing.entry.slot.label.ImageTransparency = v13
			end
		else
			local v12 = casing.linger and 0.9 or 0.7

			if casing.ash then
				casing.baseX += casing.vx * p
				casing.x = casing.baseX + math.sin(casing.age * 2.4 + casing.swayPhase) * 7
				casing.vz = math.max(casing.vz - p * 45, -35)
				casing.z = math.max(casing.z + casing.vz * p, 0)
				v12 = 0.6
			else
				local v13 = math.exp(p * -3)
				casing.vx *= v13
				casing.vy *= v13
				casing.x += casing.vx * p
				casing.y += casing.vy * p
				casing.vz -= p * 900
				casing.z += casing.vz * p

				if casing.z <= 0 then
					casing.z = 0
					casing.vz = -casing.vz * 0.35
					casing.vx *= 0.5
					casing.vy *= 0.5

					if casing.linger and casing.vz < 12 and math.abs(casing.vx) + math.abs(casing.vy) < 12 then
						casing.restAt = casing.age
						casing.life = casing.age + v2[1] + math.random() * (v2[2] - v2[1])
						casing.vz = 0
						local marks = self.layers.Marks

						if marks and casing.entry.holder.Parent then
							casing.grounded = true
							casing.entry.holder.Parent = marks
							casing.entry.holder.ZIndex = 2
						end
					end
				end
			end

			local v13 = (math.floor(casing.age * casing.fps) + casing.phase) % #casing.sprite.frames + 1
			sprites:apply(casing.entry.slot, casing.sprite, v13, casing.flipped, casing.scale)
			casing.entry.holder.Position = UDim2.fromScale(sprites:snap(casing.x), sprites:snap(casing.y - casing.z))
			local v14 = (casing.age / life - v12) / (1 - v12)
			local v15 = not (v14 > 0) and 0 or math.round(math.min(v14, 1) * 4) / 4

			if v15 ~= casing.shown then
				casing.shown = v15
				casing.entry.slot.label.ImageTransparency = v15
			end
		end
	end
end

local function sizeScale(p: number): number -- 7 equivalent calls inferred from this helper
	return if p > 34 then 2 else 1
end

function Fx:scrapBits(p: number, p2: number, p3: number): boolean
	return self:play("fx_scrap_bits", p, p2, { scale = sizeScale(p3), z = 2 }) ~= nil -- inferred equivalent call
end

function Fx:bandageBits(p: number, p2: number, p3: number): boolean
	return self.sprites:get("fx_bandage_bit") ~= nil
		and self:play("fx_bandage_bit", p, p2, { scale = sizeScale(p3), z = 2 }) ~= nil -- inferred equivalent call
end

function Fx:sandPoof(p: number, p2: number, p3: number): boolean
	return self.sprites:get("fx_sand_poof") ~= nil
		and self:play("fx_sand_poof", p, p2, { scale = sizeScale(p3), z = 1 }) ~= nil -- inferred equivalent call
end

local function hitSprite(color8: Color3?) -- 1 equivalent call inferred from this helper
	if not color8 then
		return "fx_hit", nil
	end

	local hsv, v12 = color8:ToHSV()
	local v13 = hsv * 360

	if v12 < 0.25 then
		return "fx_hit_bone", nil
	end

	if v13 >= 255 and v13 < 300 then
		return "fx_hit_soul", nil
	end

	if v13 >= 300 and v13 < 345 then
		return "fx_hit_plasma", nil
	end

	if v13 >= 15 and v13 < 70 then
		return "fx_hit", nil
	end

	return "fx_hit_bone", color8
end

function Fx:install(object, p)
	local sprites = self.sprites
	local matchView = self.matchView

	local FxBlasts = require(script.Parent.FxBlasts)
	self.blasts = FxBlasts.new(self)
	self.blasts:install(object, matchView.hazards)

	local puff = object.puff
	function object.puff(p2, p3: number, p4: number, p5: number, color8: Color3, p6: number)
		if self:smoke(p3, p4, p5, color8, p6) then
			return
		end

		return puff(p2, p3, p4, p5, color8, p6)
	end

	local pulse = object.pulse
	function object.pulse(p2, p3: number, p4: number, p5: number, color8: Color3, value: number?)
		if self:ring(p3, p4, p5, color8, value or 0.7) then
			return
		end

		return pulse(p2, p3, p4, p5, color8, value)
	end
	local FxShots = require(script.Parent.FxShots)
	self.shots = FxShots.new(self)
	self.shots:install(object, p, matchView.titan)
	local FxBits = require(script.Parent.FxBits)
	self.bits = FxBits.new(self)
	self.bits:install(object)

	local fxArc = sprites:get("fx_arc")

	if fxArc and fxArc.tips then
		local framesPerDirection = fxArc.framesPerDirection or 3
		local unit = sprites.unit
		local v12 = {}
		local v13 = framesPerDirection / Sprites.fps(fxArc, nil, 20)

		function object.arc(_, list, p2: string?, _: Color3?, _: number?, fps: number?, noGlow: boolean?)
			local time = matchView.time
			local v14 = p2 and sprites:get(p2)
			local v15 = not (v14 and v14.tips) and "fx_arc" or p2
			local tips

			if v14 and v14.tips then
				tips = v14.tips
			else
				tips = fxArc.tips
			end

			for i = #v12, 1, -1 do
				if not (v12[i] <= time) then
					continue
				end

				v12[i] = v12[#v12]
				v12[#v12] = nil
			end

			local snapped = sprites:snap(list[1] or 0)
			local snapped2 = sprites:snap(list[2] or 0)

			for i = 3, #list - 1, 2 do
				local item = list[i]
				local item2 = list[i + 1]
				local count = 0

				while count < 40 and #v12 < 120 do
					local v16 = item - snapped
					local v17 = item2 - snapped2

					if v16 * v16 + v17 * v17 <= (4 * unit) ^ 2 then
						break
					end

					local v18 = math.round(math.deg((math.atan2(v17, v16))) / 22.5) % 16

					if not self:play(v15, snapped, snapped2, {
						first = v18 * framesPerDirection + 1,
						count = framesPerDirection,
						z = 4,
						fps = fps,
						noGlow = noGlow
					}) then
						break
					end

					local v19

					if fps then
						v19 = framesPerDirection / fps
					else
						v19 = v13
					end

					table.insert(v12, time + v19)
					local tip = tips[v18 + 1]
					snapped += tip[1] * unit
					snapped2 += tip[2] * unit
					count += 1
				end
			end
		end
	end

	local v12 = sprites:get("fx_flash_m") ~= nil

	local v13 = sprites:get("fx_flash_m_tint") ~= nil
	local function flashColor(flag: boolean?, color8: Color3?)
		if flag then
			return Color3.fromRGB(255, 120, 110), nil
		end

		if color8 and v13 then
			return color8:Lerp(Color3.new(1, 1, 1), 0.15), "_tint"
		end

		if not color8 and self.juice and Juice.on() then
			local lemonFlash = self.juice:lemonFlash()

			if lemonFlash then
				return nil, lemonFlash
			end

			if v13 then
				return Juice.LEMON_FLASH, "_tint"
			end
		end

		local v14

		if color8 then
			v14 = color8:Lerp(Color3.new(1, 1, 1), 0.5)
		end

		return v14, nil
	end

	function object.muzzleFlash(_, p2: number, p3: number, p4: number, p5: number, flag: boolean?, color8: Color3?, gun)
		local color9, suffix = flashColor(flag, color8)
		local sprite = gun and GunFeel.of(gun).flash.sprite

		if sprite and not (flag or gun and gun.element) and self:flashName("m", nil, sprite) ~= "fx_flash_m" then
			color9 = nil
			suffix = nil
		else
			sprite = nil
		end

		self.lastShotBullets = self.shots:takePending()
		local machineFlash = self.shots.machineFlash
		self.shots.machineFlash = false

		if gun and gun.muzzleSparks then
			object:sparks(p2, p3, p4, color7, 3)
			return nil
		end

		if not v12 then
			local scale = p5 >= 18 and 2 or 1
			return self:play("fx_muzzle", p2, p3, {
				rotation = math.deg(p4),
				scale = scale,
				color = color9
			})
		end

		local v14 = p5 < 10 and "s" or p5 < 20 and "m" or "l"
		local v15 = Recoil.flashLetter(sprites, v14)

		if machineFlash and not sprites:get(`fx_flash_machine_{v15}`) then
			v15 = v14
		end

		if machineFlash and sprites:get(`fx_flash_machine_{v15}`) then
			local _, v16 = self:flashOptions(v15, math.deg(p4), nil)
			v16.glow = "flashMachine"
			v16.glowColor = color5
			v16.glowSize = Glow.KINDS.flashMachine.size[v15]
			v16.glowAngle = math.deg(p4)
			v16.glowForward = 0.3
			return self:play(`fx_flash_machine_{v15}`, p2, p3, v16)
		else
			local flashOptions, v16 = self:flashOptions(v15, math.deg(p4), color9, suffix, sprite)

			v16.glow = "flash"
			v16.glowColor = color9 or gun and gun.flashColor or color4
			v16.glowSize = Glow.KINDS.flash.size[v15]
			v16.glowAngle = math.deg(p4)
			v16.glowForward = 0.3
			local v17 = self:play(flashOptions, p2, p3, v16)

			if not v17 then
				return v17
			end

			v17.degrees = math.deg(p4)
			v17.color = color9
			v17.suffix = suffix
			v17.own = sprite
			v17.gun = gun

			return v17
		end
	end

	local release = object.release
	function object.release(p2, p3: number, p4: number, p5: number, p6: string?)
		self.lastShotBullets = self.shots:takePending()
		return release(p2, p3, p4, p5, p6)
	end

	function object.followFlash(_, state, follow: number, p2: number, p3: number)
		local view = matchView.players:getView(follow)
		local character = view and view.character
		local v14, v15

		if character and character.muzzleWorld then
			v14, v15 = character:muzzleWorld(view.kickNextHand)

			if v14 and state and state.degrees and view.shotAt then
				local v16 = Recoil.peak(view.shotAmount, view.shotGap) * sprites.unit
				local degrees = math.rad(state.degrees)
				v14 -= math.cos(degrees) * v16
				v15 -= math.sin(degrees) * v16
			end
		end

		self.shots:claimMuzzle(v14, v15, self.lastShotBullets)
		self.lastShotBullets = nil

		if not state then
			return
		end

		if self.juice then
			self.juice:lightFlash(follow, state)
		end

		if v14 then
			state.x = v14
			state.y = v15
			state.holder.Position = UDim2.fromScale(sprites:snap(v14), sprites:snap(v15))

			local sprite = character.layerOf and character.layerOf.gun and character.layerOf.gun.sprite
			local v16 = sprite and sprite.flash
			local gun = state.gun
			local flash = gun and GunFeel.of(gun).flash

			if flash and flash.letter then
				v16 = flash.letter
			elseif flash and flash.spin then
				local now = os.clock()
				local v17 = now - (nowsByFollow[follow] or -1e999)
				nowsByFollow[follow] = now
				v16 = v17 >= 0.07 and "s" or v17 >= 0.045 and "m" or "l"
			end

			if v16 then
				v16 = Recoil.flashLetter(sprites, v16)

				if follow == matchView.slot and matchView.freshGun and matchView:freshGun() then
					v16 = Recoil.flashLetter(sprites, v16)
				end
			end

			if v12 and state.degrees and v16 and sprites:get(`fx_flash_{v16}`) then
				local flashOptions, v17 = self:flashOptions(v16, state.degrees, state.color, state.suffix, state.own)
				state.sprite = sprites:get(flashOptions) or sprites:get(`fx_flash_{v16}`)
				state.first = v17.first
				state.count = v17.count
				sprites:apply(state.slot, state.sprite, state.first, state.flipped, state.scale)
				local v18 = Glow.KINDS.flash.size[v16]

				if v18 then
					self:reglow(state, v18)
				end
			end

			local v17 = v16 and state.degrees and v7[v16]

			if v17 and self.juice and popOn() then -- inferred equivalent call
				local color8

				if state.color then
					color8 = state.color:Lerp(Color3.new(1, 1, 1), 0.6)
				end

				local v18 = self:play(v17, v14, v15, { life = 0.03, z = 2, color = color8 })

				if v18 then
					v18.follow = follow
					local offsetX = v14 - p2
					local offsetY = v15 - p3
					v18.offsetX = offsetX
					v18.offsetY = offsetY
				end
			end
		end

		state.follow = follow
		local offsetX = state.x - p2
		local offsetY = state.y - p3
		state.offsetX = offsetX
		state.offsetY = offsetY
	end

	local time = nil
	local v14 = nil
	local v15 = nil
	local burst = object.burst
	function object.burst(p2, p3: number, p4: number, p5: number, color8: Color3)
		if self.blasts:covering() then
			return
		end

		if color8 == color then
			if sprites:get("fx_poof") then
				self:play("fx_poof", p3, p4, { scale = sizeScale(p5) }) -- inferred equivalent call
				time = matchView.time
				v14 = p3
				v15 = p4
				return
			else
				local fxDust = sprites:get("fx_dust")

				if fxDust then
					local v16 = fxDust.frames[1][3] * sprites.unit
					self:play("fx_dust", p3, p4, {
						scale = math.max(1, (math.round(p5 * 2 / v16)))
					})
					return
				end
			end
		end

		local v16, scale = self:pick(v5, p5 * 1.8 / (11 / 12), 6)

		if v16 and self:play(v16, p3, p4, { scale = scale, color = color8 }) then
			return
		end

		return burst(p2, p3, p4, p5, color8)
	end

	local gibs = object.gibs

	function object.gibs(p2, p3: number, p4: number, p5, p6: number, p7: number, flag: boolean?)
		if flag and self:debris(p3, p4, p6) then
			return
		end

		if flag or not self.blasts:covering() and (time ~= matchView.time or v14 ~= p3 or v15 ~= p4) then
			return gibs(p2, p3, p4, p5, p6, p7)
		end
	end

	local gasPop = object.gasPop
	function object.gasPop(p2, p3: number, p4: number, p5: number)
		local fxGasPop = sprites:get("fx_gas_pop")

		if not fxGasPop then
			return gasPop(p2, p3, p4, p5)
		end

		local v16 = fxGasPop.frames[1][3] * sprites.unit
		self:play("fx_gas_pop", p3, p4, {
			scale = math.clamp(math.round(p5 * 2 / v16), 1, 2)
		})
	end

	if sprites:get("fx_hit") then
		function object.sparks(_, p2: number, p3: number, _: number, color8: Color3, value: number)
			local v16, LEMON_HIT = hitSprite(color8) -- inferred equivalent call

			if not sprites:get(v16) then
				v16 = "fx_hit"
				LEMON_HIT = nil
			end

			if
				v16 == "fx_hit"
				and self.juice
				and Juice.on()
				and sprites:get("fx_hit_bone")
				and (not color8 and 45 or color8:ToHSV() * 360) >= 38
			then
				LEMON_HIT = Juice.LEMON_HIT
				v16 = "fx_hit_bone"
			end

			self:play(v16, p2, p3, {
				color = LEMON_HIT,
				scale = (value or 0) >= 6 and 2 or 1,
				glow = "spark",
				glowColor = LEMON_HIT or v8[v16] or color8 or color4
			})
		end
	elseif sprites:get("fx_spark") then
		function object.sparks(_, p2: number, p3: number, _: number, _: Color3, _: number)
			self:play("fx_spark", p2, p3)
		end
	end

	local casing = object.casing
	function object.casing(object2, total: number, p2: number, p3: number, data)
		local v16 = data and GunFeel.of(data)
		local casing2 = v16 and v16.casing
		local ventColor = data and (data.ventColor or v16.flash.color or data.color)

		if casing2 == "vent" or casing2 == "sparks" then
			total += math.cos(p3) * 14
		end

		if casing2 == "vent" then
			local color8 = Color3.new(1, 1, 1)
			local v17 = p2 - 6

			if ventColor then
				color8 = ventColor:Lerp(color8, 0.45)
			end

			self:smoke(total, v17, 7, color8, 0.3)
		elseif casing2 == "sparks" then
			local unit = sprites.unit
			local v17 = math.cos(p3) >= 0 and -1 or 1

			for _ = 1, data.ventCount or 1 do
				object2:particle({
					x = total,
					y = p2,
					z = 2,
					vx = v17 * (20 + math.random() * 40),
					vy = (math.random() - 0.5) * 30,
					vz = 90 + math.random() * 70,
					gravity = 500,
					w = unit,
					h = unit,
					color = ventColor or Color3.new(1, 1, 1),
					drag = 2,
					life = 0.35
				})
			end
		elseif self:casing(total, p2, p3, v16 and v16.kick, casing2) then
			return
		else
			return casing(object2, total, p2, p3)
		end
	end

	if sprites:get("fx_diamond") and self.numbers then
		function object.diamondPopup(_, p2: number, p3: number, p4: number, flag: boolean?)
			self:diamondPopup(p2, p3, p4, flag)
		end
	end

	if self.numbers then
		local damageNumber = object.damageNumber
		function object.damageNumber(p2, p3: number, p4: number, p5: number, color8: Color3?, p6: string?, flag: boolean?)
			if self.numbers:number(p3, p4, p5, color8, p6, flag) then
				return
			end

			return damageNumber(p2, p3, p4, p5, color8, p6, flag)
		end
	end

	local shards = object.shards
	function object.shards(p2, p3: number, p4: number, p5: number, color8: Color3)
		if self.blasts:covering() then
			return
		end

		if Fx.isIcy(color8) then
			if self:play("fx_shatter", p3, p4, { scale = sizeScale(p5) }) then -- inferred equivalent call
				return
			end
		elseif self:play("fx_rail_burst", p3, p4, { scale = sizeScale(p5) }) then -- inferred equivalent call
			return
		end

		return shards(p2, p3, p4, p5, color8)
	end

	local ash = object.ash
	function object.ash(p2, p3: number, p4: number, p5: number)
		if self:play("fx_ash", p3, p4, { scale = sizeScale(p5) }) then -- inferred equivalent call
			return
		end

		return ash(p2, p3, p4, p5)
	end

	local summon = object.summon
	function object.summon(p2, p3: number, p4: number, hold: number)
		if self:play("fx_summon", p3, p4 + 6, { hold = hold, layer = "Aura", z = 4 }) then
			return
		end

		return summon(p2, p3, p4, hold)
	end

	local claw = object.claw
	function object.claw(p2, p3: number, p4: number, p5: number, color8: Color3)
		if self:play("fx_claw", p3, p4, {
			flipped = p5 < 0
		}) then
			return
		end

		return claw(p2, p3, p4, p5, color8)
	end

	local boneCrack = object.boneCrack
	function object.boneCrack(p2, p3: number, p4: number)
		if self:play("fx_bonecrack", p3, p4) then
			return
		end

		return boneCrack(p2, p3, p4)
	end
end

return Fx