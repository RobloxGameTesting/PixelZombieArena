local Haptics = require(script.Parent.Parent.Haptics)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local TileStrip = require(script.Parent.Parent.Pixel.TileStrip)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FrostMath = require(ReplicatedStorage.Shared.FrostMath)

local color = Color3.fromRGB(180, 235, 255)
local color2 = Color3.fromRGB(240, 252, 255)
local color3 = Color3.fromRGB(90, 160, 220)
local color4 = Color3.fromRGB(20, 30, 50)

local color5 = Color3.fromRGB(18, 15, 28)
local v = { 0.8, 0.6 }

local v2 = { 110, 72, 40 }

local v3 = { fx_glacier = 70, fx_glacier_s = 52 }

local v4 = { 6, 4, 2 }

local v5 = { 0.32, 0.12 }

local v6 = { 0.78, 0.82, 0.9 }

local v7 = { "fx_frost_flake_s", "fx_frost_flake_m", "fx_frost_flake_l" }
local v8 = { 70, 40, 14 }
local v9 = { 0.06, 0.1, 0.2 }
local v10 = { 14, 9, 4 }
local v11 = { 0.2, 0.32, 0.7 }

local v12 = { 3, 3, 1.8 }

local FrostViews = {}
FrostViews.__index = FrostViews

function FrostViews.new(matchView)
	local object = setmetatable({}, FrostViews)
	object.matchView = matchView
	local layers = matchView.view.layers
	object.ground = layers.Aura
	object.effects = layers.Effects
	object.enemyLayer = layers.Enemies
	object.items = {}
	object.orbs = {}
	object.wyrms = {}
	object.wyrmMarks = {}
	object.frozenFx = {}
	object.glacierViews = {}
	object.orbShardCount = 0
	object.snow = {}
	return object
end

function FrostViews:pixelFx()
	local pixel = self.matchView.pixel
	return pixel and pixel.fx
end

function FrostViews:now()
	return self.matchView.time
end

function FrostViews:serverNow()
	local matchView = self.matchView
	return (matchView.serverTime or 0) + (matchView.time - (matchView.serverTimeAt or matchView.time))
end

function FrostViews:mine(p: number?): boolean
	return p ~= nil and p == self.matchView.slot
end

function FrostViews:volume(p: number?, p2: number, p3: number)
	if self:mine(p) then
		return 1
	end

	return 0.6 * (self.matchView.volumeAt and self.matchView:volumeAt(p2, p3) or 1)
end

local function soundOr(p: string, p2: string) -- 2 equivalent calls inferred from this helper
	return if Sounds.has(p) then p else p2
end

function FrostViews:reachOf(p: number, p2: number, p3: number, p4: number)
	local geometry = self.matchView.geometry

	if not geometry then
		return p4
	end

	local v13 = math.cos(p3)
	local v14 = math.sin(p3)
	local v15 = 0

	while v15 < p4 do
		local v16 = math.min(p4, v15 + 16)

		if geometry:isSolid(p + v13 * v16, p2 + v14 * v16) then
			return v15
		end

		v15 = v16
	end

	return p4
end

function FrostViews:keep(instance, life: number, update, finish, value: number?)
	if #self.items >= 220 then
		if instance then
			instance:Destroy()
		end
	else
		table.insert(self.items, {
			root = instance,
			start = self:now() + (value or 0),
			life = life,
			update = update,
			finish = finish
		})
	end
end

local function box(parent, p: number, p2: number, p3: number, p4: number, color6: Color3, zIndex: number, value: number?)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p4),
		Rotation = value or 0,
		BackgroundColor3 = color6,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})

	Create("UIStroke", { Color = color3, Thickness = 1.5, Parent = parent2 })
	return parent2
end

local function disc(ground, p: number, p2: number, p3: number, color6: Color3, backgroundTransparency: number, zIndex: number)
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p3),
		BackgroundColor3 = color6,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = ground
	})

	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent })
	return parent
end

function FrostViews:flyer(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number)
	local geometry = self.matchView.geometry
	local v13 = math.cos(p3)
	local v14 = math.sin(p3)

	if geometry then
		local v15 = 0

		while v15 < p5 do
			local v16 = math.min(p5, v15 + 16)

			if geometry:isSolid(p + v13 * v16, p2 + v14 * v16) then
				break
			end

			v15 = v16
		end

		p5 = v15
	end

	local v15 = box(self.effects, p, p2, p6, p7, color2, 40, math.deg(p3))
	v15.Visible = p8 <= 0
	self:keep(v15, math.max(0.05, p5 / math.max(p4, 1)), function(p9)
		v15.Visible = true
		local v16 = p5 * p9
		v15.Position = UDim2.fromOffset(p + v13 * v16, p2 + v14 * v16)
	end, nil, p8)
end

function FrostViews:shardFlight(p: string, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number)
	local pixelFx = self:pixelFx()

	if not pixelFx or self.orbShardCount >= LowEnd.pick(v2[1], v2[2], v2[3]) then
		return
	end

	local reach = self:reachOf(p2, p3, p4, p6)

	if reach <= p7 then
		return
	end

	local v13 = math.cos(p4)
	local v14 = math.sin(p4)
	local v15 = pixelFx:play(p, p2 + v13 * p7, p3 + v14 * p7, {
		loop = true,
		rotation = math.deg(p4),
		z = 30,
		glow = "frostShard",
		glowSize = 14,
		glowColor = color
	})

	if not v15 then
		return
	end

	self.orbShardCount += 1
	local serial = v15.serial
	self:keep(nil, math.max(0.03, (reach - p7) / math.max(p5, 1)), function(p8)
		local pixelFx2 = self:pixelFx()

		if pixelFx2 and v15.serial == serial and not v15.released then
			local v16 = p7 + (reach - p7) * p8
			pixelFx2:move(v15, p2 + v13 * v16, p3 + v14 * v16)
		end
	end, function()
		self.orbShardCount -= 1
		local pixelFx2 = self:pixelFx()

		if pixelFx2 and v15.serial == serial and not v15.released then
			pixelFx2:stop(v15)
		end
	end)
end

function FrostViews:orbShard(p, p2: number, p3: number, p4: number, p5: number)
	local pixelFx = self:pixelFx()

	if pixelFx and pixelFx.sprites:get("fx_orb_shard") then
		self:shardFlight("fx_orb_shard", p2, p3, p4, p.shardSpeed, p.shardRange, p5)
	elseif #self.items < 220 then
		self:flyer(p2, p3, p4, p.shardSpeed, math.max(0, p.shardRange - p5), 12, 5, 0)
	end
end

function FrostViews:onOrb(data)
	local v13 = {
		id = data.id,
		slot = data.slot,
		x = data.x,
		y = data.y,
		angle = data.angle or 0,
		speed = data.speed or 260,
		reach = data.reach or 520,
		at = data.at or self:serverNow(),
		gap = data.gap or 0.1,
		per = data.per or 3,
		spin = data.spin or 0.65,
		radius = data.radius or 26,
		shardSpeed = data.shardSpeed or 700,
		shardRange = data.shardRange or 140,
		small = data.small == true,
		split = data.split,
		tick = 1,
		trailAt = 0,
		steamAt = 0,
		spinDir = math.cos(data.angle or 0) < 0 and -1 or 1
	}

	local serverNow = self:serverNow()

	while FrostMath.tickAt(v13, v13.tick) < serverNow - v13.shardRange / math.max(v13.shardSpeed, 1) do
		v13.tick += 1
	end

	local pixelFx = self:pixelFx()
	local orbAt, v14 = FrostMath.orbAt(v13, serverNow)
	local v15 = data.small and pixelFx and pixelFx.sprites:get("fx_frozen_orb_s") and "fx_frozen_orb_s"
		or "fx_frozen_orb"

	if pixelFx and pixelFx.sprites:get(v15) then
		v13.entry = pixelFx:play(v15, orbAt, v14, {
			loop = true,
			always = true,
			z = 42,
			glow = "frostBody",
			glowSize = (data.small and 0.6 or 1) * 54,
			glowColor = color
		})

		v13.serial = v13.entry and v13.entry.serial
	else
		v13.frame = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(orbAt, v14),
			Size = UDim2.fromOffset(v13.radius * 1.4, v13.radius * 1.4),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			ZIndex = 42,
			Parent = self.effects
		})

		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = v13.frame })
		Create("UIStroke", { Color = color2, Thickness = 2, Parent = v13.frame })
	end

	self.orbs[v13.id] = v13

	if not data.small then
		Sounds.play(soundOr("OrbLaunch", "FrostBurst"), 0.4 * self:volume(data.slot, data.x, data.y), 1.3) -- inferred equivalent call
	end
end

function FrostViews:clearOrb(data)
	self.orbs[data.id] = nil
	local pixelFx = self:pixelFx()

	if data.entry and pixelFx and data.entry.serial == data.serial and not data.entry.released then
		pixelFx:stop(data.entry)
	end

	if data.frame then
		data.frame:Destroy()
	end
end

function FrostViews:updateOrb(state, p: number)
	local v13 = math.min(state.at + state.reach / math.max(state.speed, 1), state.split or 1e999)
	local endAt = state.endAt or v13
	local orbAt, v14 = FrostMath.orbAt(state, (math.min(p, endAt)))
	local pixelFx = self:pixelFx()

	if state.entry and pixelFx and state.entry.serial == state.serial and not state.entry.released then
		pixelFx:move(state.entry, orbAt, v14)
	elseif state.frame then
		state.frame.Position = UDim2.fromOffset(orbAt, v14)
	end

	if p < endAt and pixelFx and self.matchView.time >= state.trailAt and pixelFx.sprites:get("fx_orb_trail") then
		state.trailAt = self.matchView.time + 0.06
		pixelFx:play("fx_orb_trail", orbAt, v14, { z = 41 })
	end

	if p < endAt and pixelFx and self.matchView.time >= (state.snowAt or 0) then
		state.snowAt = self.matchView.time + LowEnd.pick(v9[1], v9[2], v9[3])
		local v15 = state.angle + 3.141592653589793 + (math.random() - 0.5) * 1.6
		local v16 = 20 + math.random() * 40
		self:snowFlake(
			orbAt + (math.random() - 0.5) * state.radius * 1.2,
			v14 + (math.random() - 0.5) * state.radius * 0.8,
			math.cos(v15) * v16,
			math.sin(v15) * v16 + 18,
			0.6 + math.random() * 0.4
		)
	end

	if p < endAt and pixelFx and self.matchView.time >= state.steamAt and pixelFx.sprites:get("fx_frost_steam") then
		state.steamAt = self.matchView.time + 0.16
		pixelFx:play("fx_frost_steam", orbAt + (math.random() - 0.5) * 16, v14 + 6, { z = 40 })
	end

	while true do
		local v15 = FrostMath.tickAt(state, state.tick)

		if p < v15 or endAt <= v15 then
			break
		end

		local orbAt2, v16 = FrostMath.orbAt(state, v15)
		local v17 = (p - v15) * state.shardSpeed

		for i = 1, state.per do
			self:orbShard(state, orbAt2, v16, FrostMath.shardAngle(state, state.tick, i), v17)
		end

		if p - v15 < 0.12 and Sounds.has("FrostShardTing") then
			Sounds.play(
				"FrostShardTing",
				(state.small and 0.6 or 1) * self:volume(state.slot, orbAt2, v16),
				1 + (math.random() - 0.5) * 0.12
			)
		end

		state.tick += 1
	end

	if not state.endAt and v13 + 0.6 < p then
		self:clearOrb(state)
	end
end

function FrostViews:onOrbBurst(data)
	local orb = self.orbs[data.id]
	local x = data.x
	local y = data.y

	if orb then
		orb.endAt = data.at or self:serverNow()
		self:updateOrb(orb, (math.max(self:serverNow(), orb.endAt)))
		self:clearOrb(orb)
	end

	local pixelFx = self:pixelFx()
	local count = data.count or 0
	local v13 = not orb and 0 or orb.angle
	local v14 = orb or {
		angle = 0,
		shardSpeed = 700,
		shardRange = 140,
		x = x,
		y = y,
		speed = 1,
		reach = 0,
		at = 0
	}

	for i = 1, count do
		self:orbShard(v14, x, y, v13 + (i - 1) * (6.283185307179586 / math.max(count, 1)), 0)
	end

	local v15 = data.small and pixelFx and pixelFx.sprites:get("fx_orb_burst_s") and "fx_orb_burst_s" or "fx_orb_burst"

	if pixelFx and pixelFx.sprites:get(v15) then
		pixelFx:play(v15, x, y, { z = 40, always = true })
	else
		local effects = self.matchView.effects
		effects:ring(x, y, 60, color)
		effects:shards(x, y, 50, color)
	end

	if pixelFx then
		pixelFx:glowPulse(x, y, data.small and 120 or 200, color, 0.35)
	end

	Sounds.play(
		soundOr("OrbBurst", "IceShatter"), -- inferred equivalent call
		(data.small and 0.3 or 0.5) * self:volume(data.slot, x, y),
		data.small and 1.3 or 1.1
	)
end

function FrostViews:onHit(p)
	local pts = p.pts or {}
	local pixelFx = self:pixelFx()
	local fxOrbHit = pixelFx and pixelFx.sprites:get("fx_orb_hit")
	local count = 0

	for i = 1, #pts - 1, 2 do
		if count >= 8 then
			break
		end

		count += 1

		if fxOrbHit then
			pixelFx:play("fx_orb_hit", pts[i], pts[i + 1], { z = 31 })
		else
			self.matchView.effects:shards(pts[i], pts[i + 1], 18, color)
		end
	end
end

local function firstPoint(list) -- 3 equivalent calls inferred from this helper
	if typeof(list) == "table" and typeof(list[1]) == "table" then
		return list[1]
	end

	return list
end

function FrostViews:onWyrm(data)
	local pixelFx = self:pixelFx()
	local dir = (data.dir or 1) < 0 and -1 or 1
	local unit = not pixelFx and 2 or pixelFx.sprites.unit
	local v13 = {
		id = data.id,
		slot = data.slot,
		x0 = data.x0 or 0,
		y = data.y or 0,
		dir = dir,
		speed = math.max(data.speed or 1600, 1),
		start = data.start or self:serverNow(),
		half = data.half or 55,
		length = data.length or 1280,
		shatter = data.shatter or 0.8,
		shatterHalf = data.shatterHalf or data.half or 55,
		mine = self:mine(data.slot),
		fly = 80 * unit,
		lead = 80 * unit,
		unit = unit,
		tile = 32 * unit,
		tiles = {},
		iceDone = 0,
		cracked = 0,
		steamAt = 0,
		rumbleAt = 0,
		hissAt = 0,
		breathing = false,
		bodyDx = 0,
		mouthDx = 0,
		mouthDy = 0,
		mouthFrames = nil
	}

	local fxFrostWyrm = pixelFx and pixelFx.sprites:get("fx_frost_wyrm")

	self:wyrmPath(v13, fxFrostWyrm, unit)
	v13.fly = v13.hExit * unit
	v13.lead = math.max(v13.hExit, 40) * unit

	if fxFrostWyrm then
		local anchor = fxFrostWyrm.anchor or { 0, 0 }
		local points = fxFrostWyrm.points or {}
		local v14 = firstPoint(points.mouth) or anchor -- inferred equivalent call
		local v15 = firstPoint(points.eye) -- inferred equivalent call
		local v16 = firstPoint(points.body) or anchor -- inferred equivalent call
		local mouthDx = (v14[1] - anchor[1]) * unit * dir
		local mouthDy = (v14[2] - anchor[2]) * unit
		v13.mouthDx = mouthDx
		v13.mouthDy = mouthDy
		v13.bodyDx = (v16[1] - v14[1]) * unit * dir
		local mouth = points.mouth

		if typeof(mouth) == "table" and typeof(mouth[1]) == "table" and #mouth > 1 then
			v13.mouthFrames = {}

			for k, v17 in mouth do
				v13.mouthFrames[k] = { (v17[1] - v14[1]) * unit * dir, (v17[2] - v14[2]) * unit }
			end
		end

		if v15 then
			local eyeDx = (v15[1] - v14[1]) * unit * dir
			local eyeDy = (v15[2] - v14[2]) * unit
			v13.eyeDx = eyeDx
			v13.eyeDy = eyeDy
		end

		v13.entry = pixelFx:play("fx_frost_wyrm", v13.x0, v13.y - v13.fly, {
			loop = true,
			always = true,
			layer = "Enemies",
			z = 906500,
			flipped = dir < 0
		})

		v13.serial = v13.entry and v13.entry.serial
	else
		v13.body = box(self.enemyLayer, v13.x0, v13.y - v13.fly, 160, 60, color, 906500)
	end

	if pixelFx and pixelFx.sprites:get("fx_wyrm_shadow") then
		v13.shadowEntry = pixelFx:play("fx_wyrm_shadow", v13.x0, v13.y, {
			loop = true,
			always = true,
			layer = "Aura",
			z = 18,
			flipped = dir < 0,
			pool = "wyrmShadow"
		})

		v13.shadowSerial = v13.shadowEntry and v13.shadowEntry.serial

		if v13.shadowEntry then
			v13.shadowEntry.slot.label.ImageTransparency = 0.6
		end
	else
		v13.shadow = disc(self.ground, v13.x0, v13.y, 200, color4, 0.55, 18)
		v13.shadow.Size = UDim2.fromOffset(200, 56.00000000000001)
	end

	if v13.eyeDx then
		v13.eyeRoot = Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 906501,
			Parent = self.enemyLayer
		})

		if not Glow.attach(v13.eyeRoot, "frostBody", 22, color) then
			v13.eyeRoot:Destroy()
			v13.eyeRoot = nil
		end
	end

	v13.breath = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 906499,
		Visible = false,
		Parent = self.enemyLayer
	})

	v13.bodySprite = pixelFx and pixelFx.sprites:get("fx_wyrm_breath_body")
	v13.tipSprite = pixelFx and pixelFx.sprites:get("fx_wyrm_breath_tip")
	v13.startSprite = pixelFx and pixelFx.sprites:get("fx_wyrm_breath_start")
	v13.startLen = 0

	if v13.startSprite and v13.startSprite.frames[1] then
		v13.startLen = v13.startSprite.frames[1][3] - (v13.startSprite.anchor or { 0, 0 })[1]
	end

	if v13.bodySprite then
		v13.breathHolder = pixelFx.sprites:holder(self.enemyLayer, 906499)
		v13.breathStrip = TileStrip.new(v13.breathHolder, 1)
		v13.breathStrip:setTransparency(1)
	end

	local v14 = v13.lead * dir
	local fly = v13.fly
	local vector2 = Vector2.new(v14 * 0.5, fly * 0.5)
	local vector2_2 = Vector2.new(math.abs(v14) * 1.1 + 40, math.abs(fly) * 1.1 + 40)

	if not (v13.bodySprite or pixelFx and pixelFx.sprites:get("fx_wyrm_breath")) then
		local v15 = math.sqrt(v14 * v14 + fly * fly)
		local parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(v14 * 0.5, fly * 0.5 - v15 * 0.5),
			Rotation = -math.deg((math.atan2(v14, fly))),
			Size = UDim2.fromOffset(26, v15),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			ZIndex = 906499,
			Parent = v13.breath
		})

		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.4, 1),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = 906499,
			Parent = parent
		})
	end

	local breathGlow = Glow.attach(v13.breath, "frostBody", 1, color)

	if breathGlow then
		breathGlow.Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y)
		breathGlow.Position = UDim2.fromOffset(vector2.X, vector2.Y)
		v13.breathGlow = breathGlow
	end

	if not (pixelFx and pixelFx.sprites:get("fx_wyrm_ice")) then
		v13.ice = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(v13.x0, v13.y),
			Size = UDim2.fromOffset(0, v13.half * 1.1),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = 17,
			Visible = false,
			Parent = self.ground
		})

		Create("UIStroke", { Color = color2, Thickness = 1.5, Transparency = 0.2, Parent = v13.ice })
	end

	self.wyrms[v13.id] = v13
	self:updateWyrm(v13)

	local volume = self:volume(data.slot, v13.x0 + dir * v13.length * 0.5, v13.y)
	Sounds.play("WyrmCall", volume * (data.second and 0.6 or 1))

	if v13.mine and not data.second then
		self.matchView:shake(3)
		Haptics.play("stomp", 0.5)
	end
end

function FrostViews:wyrmPath(state, p, p2: number)
	local view = self.matchView.view
	local scale = view.scale or 1
	local visibleSize, v13 = view:getVisibleSize()
	local v14 = Kit.isTouch() and 0 or Kit.topBarBottom()
	local hEntry = math.clamp(
		math.floor((v13 * 0.5 - v14 / scale) / p2 - ((not p and 30 or (p.anchor or { 0, 0 })[2]) + 1) - 4),
		-16,
		80
	)
	local hExit = math.min(hEntry, 27)
	state.hEntry = hEntry
	state.hExit = hExit
	state.width = math.max(visibleSize / p2, 1)
	state.slope = (hEntry - hExit) / state.width
	state.pitch = state.dir * math.deg((math.atan(state.slope)))
	state.entryX = (view.cameraX or state.x0) - state.dir * visibleSize * 0.5
end

function FrostViews:wyrmHeight(data, p: number)
	local v13 = (p - data.entryX) * data.dir / data.unit
	return data.hEntry - data.slope * math.min(v13, data.width)
end

function FrostViews:wyrmMarkGroup(state)
	if state.markGroup then
		return state.markGroup
	end

	local slot = state.slot or 0
	local v13 = self.wyrmMarks[slot]

	if not v13 then
		v13 = {}
		self.wyrmMarks[slot] = v13
	end

	while #v13 >= 2 do
		self:clearMarkGroup(table.remove(v13, 1))
	end

	local markGroup = { entries = {}, roots = {} }
	table.insert(v13, markGroup)
	state.markGroup = markGroup
	return markGroup
end

function FrostViews:clearMarkGroup(p)
	local pixelFx = self:pixelFx()

	for _, entry in p.entries do
		if not pixelFx or entry.entry.serial ~= entry.serial or entry.entry.released then
			continue
		end

		pixelFx:stop(entry.entry)
	end

	for _, root in p.roots do
		root:Destroy()
	end

	table.clear(p.entries)
	table.clear(p.roots)
end

function FrostViews:crackTile(data, p: number)
	local pixelFx = self:pixelFx()
	local v13 = data.x0 + data.dir * (p - 1) * data.tile
	local tile = data.tiles[p]

	if tile and pixelFx and tile.entry.serial == tile.serial and not tile.entry.released then
		pixelFx:stop(tile.entry)
	end

	local wyrmMarkGroup = self:wyrmMarkGroup(data)
	local v14 = LowEnd.pick(v6[1], v6[2], v6[3])
	local life = LowEnd.pick(v12[1], v12[2], v12[3])

	if pixelFx and pixelFx.sprites:get("fx_wyrm_shatter") then
		pixelFx:play("fx_wyrm_shatter", v13, data.y, {
			z = 38,
			flipped = data.dir < 0
		})
	elseif #self.items < 220 then
		self.matchView.effects:shards(v13 + data.dir * data.tile * 0.5, data.y, data.shatterHalf, color)
	end

	if pixelFx and pixelFx.sprites:get("fx_wyrm_frost") then
		local entry = pixelFx:play("fx_wyrm_frost", v13, data.y, {
			layer = "Marks",
			z = 2,
			flipped = data.dir < 0,
			life = life,
			fps = 3 / life,
			pool = "wyrmFrost"
		})

		if entry then
			entry.slot.label.ImageTransparency = v14
			table.insert(wyrmMarkGroup.entries, { entry = entry, serial = entry.serial })
		end
	else
		local create = Create("Frame", {
			AnchorPoint = Vector2.new(data.dir < 0 and 1 or 0, 0.5),
			Position = UDim2.fromOffset(v13, data.y),
			Size = UDim2.fromOffset(data.tile, data.shatterHalf * 1.6),
			BackgroundColor3 = color2,
			BackgroundTransparency = v14,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = self.matchView.view.layers.Marks
		})

		table.insert(wyrmMarkGroup.roots, create)
		self:keep(nil, life, function(p2)
			local v15 = (1 - p2) * life

			if create.Parent and v15 < 1 then
				create.BackgroundTransparency = 1 - (1 - v14) * v15
			end
		end, function()
			if create.Parent then
				create:Destroy()
			end
		end)
	end

	Sounds.play("WyrmIceShatter", self:volume(data.slot, v13, data.y))
end

function FrostViews:updateWyrm(state): boolean
	local pixelFx = self:pixelFx()
	local serverNow = self:serverNow()
	local v13 = (serverNow - state.start) * state.speed
	local dir = state.dir
	local v14 = state.x0 + dir * v13

	local unit = state.unit
	local v15 = math.max(
		self:wyrmHeight(
			state,
			v14 - dir * math.max(
				self:wyrmHeight(state, v14 - dir * math.max(self:wyrmHeight(state, v14), 40) * unit),
				40
			) * unit
		),
		40
	)

	local v16 = v14 - dir * v15 * unit
	local wyrmHeight = self:wyrmHeight(state, v16)
	local lead = v15 * unit
	local fly = wyrmHeight * unit
	state.lead = lead
	state.fly = fly
	local v17 = state.y - state.fly
	local pitch = state.pitch
	local v18 = math.cos((math.rad(pitch)))
	local v19 = math.sin((math.rad(pitch)))
	local function turn(p: number, p2: number) -- 2 equivalent calls inferred from this helper
		return p * v18 - p2 * v19, p * v19 + p2 * v18
	end

	if state.entry and pixelFx and state.entry.serial == state.serial and not state.entry.released then
		pixelFx:move(state.entry, v16 - state.mouthDx, v17 - state.mouthDy + 0)

		if state.entry.holder.Rotation ~= pitch then
			state.entry.holder.Rotation = pitch
		end
	elseif state.body then
		state.body.Position = UDim2.fromOffset(v16 - state.mouthDx, v17)
		state.body.Rotation = pitch
	end

	if state.eyeRoot then
		local v20, v21 = turn(state.eyeDx, state.eyeDy) -- inferred equivalent call
		state.eyeRoot.Position = UDim2.fromOffset(v16 + v20, v17 + v21 + 0)
	end

	local v20 = v16 + state.bodyDx * v18

	if
		state.shadowEntry
		and pixelFx
		and state.shadowEntry.serial == state.shadowSerial
		and not state.shadowEntry.released
	then
		pixelFx:move(state.shadowEntry, v20, state.y)
	elseif state.shadow then
		local v21 = math.clamp(-v13 / 500, 0, 1)
		state.shadow.Position = UDim2.fromOffset(v20, state.y + state.half * 0.2)
		local v22 = (v21 * 0.6 + 1) * 200
		state.shadow.Size = UDim2.fromOffset(v22, v22 * 0.28)
		state.shadow.BackgroundTransparency = v21 * 0.25 + 0.55
	end

	local length = state.length
	local v21

	if v13 >= 0 then
		v21 = v13 <= length
	else
		v21 = false
	end

	if v21 ~= state.breathing then
		state.breathing = v21
		state.breath.Visible = v21

		if v21 then
			state.breathAt = self:now()

			if state.breathStrip then
				state.breathStrip:setTransparency(0)
			end

			if state.startSprite then
				state.startEntry = pixelFx:play("fx_wyrm_breath_start", v16, v17, {
					loop = true,
					always = true,
					layer = "Enemies",
					z = 906499,
					flipped = dir < 0
				})

				state.startSerial = state.startEntry and state.startEntry.serial
			end

			if state.tipSprite then
				state.tipEntry = pixelFx:play("fx_wyrm_breath_tip", v14, state.y, {
					loop = true,
					always = true,
					layer = "Enemies",
					z = 906499,
					flipped = dir < 0
				})

				state.tipSerial = state.tipEntry and state.tipEntry.serial
			end

			if not state.bodySprite and pixelFx and pixelFx.sprites:get("fx_wyrm_breath") then
				state.breathEntry = pixelFx:play("fx_wyrm_breath", v16, v17, {
					loop = true,
					always = true,
					layer = "Enemies",
					z = 906499,
					flipped = dir < 0
				})

				state.breathSerial = state.breathEntry and state.breathEntry.serial
			end

			if state.mine then
				self.matchView:shake(5)
				Haptics.play("boom", 0.5)
			end
		else
			self:stopWyrmBreath(state)
		end
	end

	if v21 then
		local v22 = v17 + 0
		local entry = state.entry

		if state.mouthFrames and entry and pixelFx and entry.serial == state.serial and not entry.released then
			local v23 = math.floor(math.max(0, entry.age) * entry.fps) % #state.mouthFrames + 1
			local mouthFrame = state.mouthFrames[v23]
			local v24, v25 = turn(mouthFrame[1], mouthFrame[2]) -- inferred equivalent call
			v16 += v24
			v22 += v25
		end

		state.breath.Position = UDim2.fromOffset(v16, v22)

		if state.breathGlow then
			local v23 = v14 - v16
			local v24 = state.y - v22
			state.breathGlow.Size = UDim2.fromOffset(math.abs(v23) * 1.1 + 40, math.abs(v24) * 1.1 + 40)
			state.breathGlow.Position = UDim2.fromOffset(v23 * 0.5, v24 * 0.5)
		end

		if state.breathEntry and pixelFx and state.breathEntry.serial == state.breathSerial then
			pixelFx:move(state.breathEntry, v16, v22)
		end

		if state.breathStrip and pixelFx then
			local v23 = v14 - v16
			local v24 = state.y - v22
			local sprites = pixelFx.sprites
			local v25 = math.sqrt(v23 * v23 + v24 * v24)
			local v26 = math.min(state.startLen * state.unit, v25)
			local v27 = v23 / math.max(v25, 1)
			local v28 = v24 / math.max(v25, 1)
			state.breathHolder.Position = UDim2.fromScale(sprites:snap(v16 + v27 * v26), sprites:snap(v22 + v28 * v26))
			local bodySprite = state.bodySprite
			local v29 = math.floor(math.max(0, self:now() - state.breathAt) * Sprites.fps(bodySprite, nil, 12)) % #bodySprite.frames + 1

			state.breathStrip:draw(
				sprites,
				bodySprite,
				v29,
				(v25 - v26) / state.unit,
				math.deg((math.atan2(v24, v23))),
				dir < 0
			)
		end

		if state.tipEntry and pixelFx and state.tipEntry.serial == state.tipSerial and not state.tipEntry.released then
			pixelFx:move(state.tipEntry, v14, state.y)
		end

		if
			state.startEntry
			and pixelFx
			and state.startEntry.serial == state.startSerial
			and not state.startEntry.released
		then
			pixelFx:move(state.startEntry, v16, v22)
			local rotation = math.deg((math.atan2(state.y - v22, v14 - v16)))

			if dir < 0 then
				rotation -= 180
			end

			if state.startEntry.holder.Rotation ~= rotation then
				state.startEntry.holder.Rotation = rotation
			end
		end

		local now = self:now()

		if pixelFx and state.steamAt <= now and pixelFx.sprites:get("fx_frost_steam") then
			state.steamAt = now + 0.07
			pixelFx:play(
				"fx_frost_steam",
				v14 + (math.random() - 0.5) * 30,
				state.y + (math.random() - 0.5) * state.half,
				{ z = 41 }
			)
		end

		state.breathVolume = self:volume(state.slot, v14, state.y)

		if not self.wyrmLoopOn and state.hissAt <= now then
			state.hissAt = now + 0.22
			Sounds.play("CryoHiss", 0.3 * state.breathVolume, 1.2)
		end

		if state.mine and state.rumbleAt <= now then
			state.rumbleAt = now + 0.1
			self.matchView:shake(1.6)
			Haptics.play("stomp", 0.2)
		end
	end

	local v22 = math.clamp(v13, 0, length)
	local v23 = math.clamp((serverNow - state.start - state.shatter) * state.speed, 0, length)
	local v24 = math.ceil(length / state.tile)

	if state.ice then
		local v25 = state.x0 + dir * v23
		local v26 = state.x0 + dir * v22
		state.ice.Visible = v23 < v22
		state.ice.Position = UDim2.fromOffset(math.min(v25, v26), state.y)
		state.ice.Size = UDim2.fromOffset(math.abs(v26 - v25), state.half * 1.1)
	end

	while state.iceDone < v24 and state.iceDone * state.tile <= v22 do
		state.iceDone += 1

		if state.ice or not pixelFx then
			continue
		end

		local entry = pixelFx:play("fx_wyrm_ice", state.x0 + dir * (state.iceDone - 1) * state.tile, state.y, {
			layer = "Aura",
			z = 17,
			flipped = dir < 0,
			life = state.shatter + 1.5
		})

		if entry then
			state.tiles[state.iceDone] = { entry = entry, serial = entry.serial }
		end
	end

	while state.cracked < state.iceDone and state.cracked * state.tile <= v23 do
		state.cracked += 1
		self:crackTile(state, state.cracked)
	end

	return v13 < length + 700 + state.lead or state.cracked < v24
end

function FrostViews:stopWyrmBreath(state)
	local pixelFx = self:pixelFx()

	if
		state.breathEntry
		and pixelFx
		and state.breathEntry.serial == state.breathSerial
		and not state.breathEntry.released
	then
		pixelFx:stop(state.breathEntry)
	end

	state.breathEntry = nil

	if state.tipEntry and pixelFx and state.tipEntry.serial == state.tipSerial and not state.tipEntry.released then
		pixelFx:stop(state.tipEntry)
	end

	state.tipEntry = nil

	if
		state.startEntry
		and pixelFx
		and state.startEntry.serial == state.startSerial
		and not state.startEntry.released
	then
		state.startEntry.holder.Rotation = 0
		pixelFx:stop(state.startEntry)
	end

	state.startEntry = nil

	if state.breathStrip then
		state.breathStrip:setTransparency(1)
	end
end

function FrostViews:clearWyrm(state)
	local pixelFx = self:pixelFx()
	self:stopWyrmBreath(state)

	if pixelFx then
		for _, v13 in {
			{ "entry", "serial" },
			{ "shadowEntry", "shadowSerial" }
		} do
			local v14 = state[v13[1]]

			if not v14 or v14.serial ~= state[v13[2]] or v14.released then
				continue
			end

			pixelFx:stop(v14)
		end

		for _, tile in state.tiles do
			if tile.entry.serial ~= tile.serial or tile.entry.released then
				continue
			end

			pixelFx:stop(tile.entry)
		end
	end

	if state.breathStrip then
		state.breathStrip:destroy()
		state.breathStrip = nil
	end

	for _, v13 in { "body", "shadow", "eyeRoot", "breath", "ice", "breathHolder" } do
		if not state[v13] then
			continue
		end

		state[v13]:Destroy()
		state[v13] = nil
	end
end

function FrostViews:onWyrmHit(p)
	local pixelFx = self:pixelFx()

	if not (pixelFx and pixelFx.sprites:get("fx_wyrm_frozen")) then
		return
	end

	local views = self.matchView.enemies.views
	local now = self:now()
	local frozenFx = self.frozenFx

	for i = #frozenFx, 1, -1 do
		if frozenFx[i] < now then
			table.remove(frozenFx, i)
		end
	end

	local time = p.time or 1.2

	for _, v13 in p.ids or {} do
		if #frozenFx >= 40 then
			break
		end

		local view = views[v13]

		if not (view and view.x and pixelFx:play("fx_wyrm_frozen", view.x, view.y, {
			layer = "Enemies",
			z = 900000 + view.y,
			life = time,
			fade = 0.3
		})) then
			continue
		end

		table.insert(frozenFx, now + time)
	end
end

function FrostViews:onWyrmShards(data)
	local pixelFx = self:pixelFx()
	local v13 = pixelFx and pixelFx.sprites:get("fx_glacier_shard") ~= nil

	for _, v14 in data.pts or {} do
		for _, v15 in { -1.5707963267948966, 1.5707963267948966 } do
			if v13 then
				self:shardArt(v14, data.y, v15, data.speed or 700, data.range or 160)
			else
				self:flyer(v14, data.y, v15, data.speed or 700, data.range or 160, 18, 10, 0)
			end
		end
	end
end

local function glowToCore(pixelFx, data, p: string)
	local v13 = pixelFx.sprites:get(p)
	local v14 = v13 and v13.points and v13.points.core

	if data and data.glowOn and data.glow and v14 then
		if typeof(v14[1]) == "table" then
			v14 = v14[1]
		end

		local anchor = v13.anchor or { 0, 0 }
		local v15 = (v14[1] - anchor[1]) * (data.flipped and -1 or 1)
		data.glow.Position = UDim2.fromOffset(v15, v14[2] - anchor[2])
	end
end

local function placeFalling(object, state, p: number, p2: number, y: number)
	object:move(state, p, p2)
	local v13 = (p2 - y) / object.sprites.unit

	if v13 <= 0 then
		return
	end

	local slot = state.slot
	local sprite = state.sprite

	if state.sinkSerial ~= state.serial then
		state.sinkSerial = state.serial
		state.fps = 0
		state.first = slot.frame
	end

	local frame = sprite.frames[(slot.frame - 1) % #sprite.frames + 1]
	local v14 = frame[3]
	local v15 = frame[4]
	local v16 = math.clamp(math.floor(sprite.anchor[2] - (frame[6] or 0) - v13), 1, v15)
	local scale = slot.scale or 1
	slot.label.Size = UDim2.fromOffset(v14 * scale, v16 * scale)
	local label = slot.label

	if slot.flipped then
		v14 = -v14
	end

	label.ImageRectSize = Vector2.new(v14, v16)
end

function FrostViews:glacierShadow(p: number, p2: number, p3: number)
	local pixel = self.matchView.pixel

	if pixel then
		local unit = pixel.unit
		local flatGlow = PixelUi.flatGlow(unit, {
			Position = UDim2.fromScale(math.round(p / unit) * unit, math.round(p2 / unit) * unit),
			Size = UDim2.fromOffset(0, 0),
			ImageColor3 = color5,
			ImageTransparency = v[1],
			ZIndex = 18,
			Parent = self.ground
		}, false, 1)

		local v13 = p3 * 2 / unit
		local v14 = 0

		return flatGlow, function(p4: number)
			local v15 = math.max(12, math.round(v13 * (p4 * 0.8 + 0.2) / 12) * 12)

			if v15 ~= v14 then
				v14 = v15
				local v16 = math.max(2, math.round(v14 * 0.6 / 2) * 2)
				flatGlow.Size = UDim2.fromOffset(v14 * unit, v16 * unit)
			end

			flatGlow.ImageTransparency = v[1] + (v[2] - v[1]) * p4
		end
	else
		local parent = disc(self.ground, p, p2, p3 * 0.4, color4, 0.75, 18)
		parent.Size = UDim2.fromOffset(p3 * 0.4, p3 * 0.24)

		return parent, function(p4: number)
			local v13 = p3 * 2 * (p4 * 0.8 + 0.2)
			parent.Size = UDim2.fromOffset(v13, v13 * 0.6)
			parent.BackgroundTransparency = 0.75 - p4 * 0.35
		end
	end
end

function FrostViews:onGlacier(data)
	local x = data.x
	local y = data.y
	local radius = data.radius or 150
	local Warn = data.warn or 0.55
	local glacierShadow, v13 = self:glacierShadow(x, y, radius)
	v13(0)
	local pixelFx = self:pixelFx()
	local v14 = data.small and "fx_glacier_s" or "fx_glacier"
	local v15 = pixelFx and not pixelFx.sprites:get(v14) and "fx_glacier" or v14

	local v16 = pixelFx and pixelFx.sprites:get(v15)

	if v16 then
		local v17 = math.min(Warn, data.fall or Warn)

		local view = self.matchView.view
		local _, v18 = view:getVisibleSize()
		local v19 = math.clamp(
			y - ((view.cameraY or y) - v18 * 0.5) + 12,
			260,
			(math.max(260, v16.frames[1][4] * pixelFx.sprites.unit * 2.2))
		)

		local v20 = v19 * 0
		local sink = (v3[v15] or 0) * pixelFx.sprites.unit
		local v21

		if v19 + sink > 0 then
			v21 = v17 * v19 / (v19 + sink)
		else
			v21 = v17
		end

		local falling = nil
		local v22 = nil
		local v23 = pixelFx.sprites:get("fx_glacier_trail") and "fx_glacier_trail" or nil
		local v24 = {
			x = x,
			y = y,
			slot = data.slot,
			small = data.small,
			expire = self:now() + Warn + 2.5
		}
		v24.sink = sink
		self.glacierViews[data.id] = v24
		self:keep(glacierShadow, Warn, function(p)
			v13(p)
			local v25 = p * Warn - (Warn - v17)

			if v25 < 0 then
				return
			end

			local pixelFx2 = self:pixelFx()
			local v26, v27

			if v25 < v21 then
				local v28 = v25 / v21
				local v29 = 1 - v28 * v28
				v26 = x + v20 * v29
				v27 = y - v19 * v29
			else
				local v28 = math.clamp((v25 - v21) / math.max(v17 - v21, 0.001), 0, 1)
				v26 = x
				v27 = y + sink * (1 - (1 - v28) * (1 - v28))
			end

			if falling or not pixelFx2 then
				if falling and pixelFx2 then
					placeFalling(pixelFx2, falling, v26, v27, y)

					if v22 then
						pixelFx2:move(v22, v26, (math.min(v27, y)))
					end
				end
			else
				if v23 then
					v22 = pixelFx2:play(v23, v26, v27, { loop = true, always = true, z = 39 })
				end

				falling = pixelFx2:play(v15, v26, v27, {
					loop = true,
					always = true,
					z = 40,
					glow = "frostBody",
					glowSize = data.small and 80 or 110,
					glowColor = color
				})

				v24.falling = falling
				glowToCore(pixelFx2, falling, v15)
			end
		end, function()
			local pixelFx2 = self:pixelFx()

			if pixelFx2 and v22 then
				pixelFx2:stop(v22)
			end

			if pixelFx2 and falling then
				placeFalling(pixelFx2, falling, x, y + sink, y)
			end
		end)
		Sounds.play(
			Sounds.has("GlacierFall") and "GlacierFall" or "MeteorFall",
			0.5 * self:volume(data.slot, x, y),
			0.8
		)
	else
		local parent = box(self.effects, x, y - 260, radius * 1.1, radius * 0.9, color, 45, 0)
		parent.BackgroundTransparency = 0.15
		self:keep(parent, Warn, function(p)
			v13(p)
			parent.Position = UDim2.fromOffset(x, y - 260 * (1 - p * p))
		end, function()
			glacierShadow:Destroy()
		end)
		Sounds.play(
			Sounds.has("GlacierFall") and "GlacierFall" or "MeteorFall",
			0.5 * self:volume(data.slot, x, y),
			0.8
		)
	end
end

function FrostViews:clearGlacier(p)
	local glacierView = self.glacierViews[p]

	if not glacierView then
		return
	end

	self.glacierViews[p] = nil
	local pixelFx = self:pixelFx()

	if pixelFx then
		for _, v13 in { "falling", "stuck" } do
			local v14 = glacierView[v13]

			if not v14 or v14.released then
				continue
			end

			pixelFx:stop(v14)
		end
	end
end

local function sizedName(pixelFx, value: string, small: boolean?) -- 3 equivalent calls inferred from this helper
	local v13 = string.gsub(value, "^fx_glacier_", "fx_glacier_s_")
	return if small and pixelFx.sprites:get(v13) then v13 else value
end

function FrostViews:onGlacierLand(data)
	local matchView = self.matchView
	local x = data.x
	local y = data.y
	local radius = data.radius or 150
	local stuck = data.stuck or 0.7
	local pixelFx = self:pixelFx()
	local v13 = self.glacierViews[data.id]

	if not v13 then
		v13 = { x = x, y = y, small = data.small }
		self.glacierViews[data.id] = v13
	end

	v13.expire = self:now() + stuck + 2.5
	v13.landedAt = self:now()
	v13.stuckTime = stuck

	if pixelFx then
		local v14 = sizedName(pixelFx, "fx_glacier_planted", data.small) -- inferred equivalent call

		if pixelFx.sprites:get(v14) then
			if v13.falling and not v13.falling.released then
				pixelFx:stop(v13.falling)
			end

			v13.falling = nil
			v13.stuck = pixelFx:play(v14, x, y, {
				always = true,
				z = 40,
				life = stuck + 2.5,
				glow = "frostBody",
				glowSize = data.small and 80 or 110,
				glowColor = color
			})

			glowToCore(pixelFx, v13.stuck, v14)
		elseif v13.falling and not v13.falling.released then
			placeFalling(pixelFx, v13.falling, x, y + (v13.sink or 0), y)
		else
			local v15 = data.small and pixelFx.sprites:get("fx_glacier_s") and "fx_glacier_s" or "fx_glacier"

			if pixelFx.sprites:get(v15) then
				v13.stuck = pixelFx:play(v15, x, y, {
					loop = true,
					always = true,
					z = 40,
					glow = "frostBody",
					glowSize = data.small and 80 or 110,
					glowColor = color
				})
			end
		end

		if pixelFx.sprites:get("fx_glacier_crack") then
			pixelFx:play("fx_glacier_crack", x, y, {
				layer = "Marks",
				life = stuck + 1.5,
				fade = 0.5
			})
		end

		if pixelFx.sprites:get("fx_frost_steam") then
			for i = -1, 1, 2 do
				pixelFx:play("fx_frost_steam", x + i * radius * 0.25, y + 4, {
					z = 41,
					delay = 0.08
				})
			end
		end

		pixelFx:glowPulse(x, y, radius * 1.6, color, stuck)
	end

	matchView.effects:dust(x, y, radius, color3)
	local volume = self:volume(v13.slot, x, y)

	Sounds.play("GlacierLand", volume)
	local focusX = matchView.focusX or x
	local focusY = matchView.focusY or y

	if (focusX - x) ^ 2 + (focusY - y) ^ 2 < 250000 then
		matchView:shake(3 * volume)
		Haptics.play("stomp", 0.4)
	end
end

function FrostViews:onGlacierBurst(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local x = data.x
	local y = data.y
	local radius = data.radius or 150
	local pixelFx = self:pixelFx()
	local shards = data.shards or 0
	local small = data.small
	local slot = self.glacierViews[data.id] and self.glacierViews[data.id].slot
	self:clearGlacier(data.id)

	if pixelFx and pixelFx.sprites:get("fx_glacier_break") then
		local v13 = sizedName(pixelFx, "fx_glacier_spikes", small) -- inferred equivalent call

		if pixelFx.sprites:get(v13) then
			pixelFx:play(v13, x, y, { z = 39, always = true })
		end

		pixelFx:play(sizedName(pixelFx, "fx_glacier_break", small), x, y, { z = 40, always = true }) -- inferred equivalent call

		if pixelFx.sprites:get("fx_glacier_ring") then
			pixelFx:play("fx_glacier_ring", x, y, { layer = "Marks" })
		end

		local v14 = pixelFx.sprites:get("fx_glacier_shard") ~= nil

		for i = 1, shards do
			local v15 = (data.base or 0) + 6.283185307179586 * (i - 1) / math.max(1, shards)

			if v14 then
				self:shardArt(x, y, v15, data.speed or 900, data.range or 260)
			else
				self:flyer(x, y, v15, data.speed or 900, data.range or 260, 18, 10, 0)
			end
		end
	else
		effects:ring(x, y, radius * 0.6, color2)
		effects:shards(x, y, radius, color)
		local parent = disc(self.ground, x, y, radius * 1.6, color3, 0.6, 17)
		parent.Size = UDim2.fromOffset(radius * 1.6, radius)
		self:keep(parent, 1.5, function(p)
			parent.BackgroundTransparency = 0.6 + 0.4 * p
		end)

		for i = 1, shards do
			self:flyer(
				x,
				y,
				(data.base or 0) + 6.283185307179586 * (i - 1) / math.max(1, shards),
				data.speed or 900,
				data.range or 260,
				18,
				10,
				0
			)
		end
	end

	if pixelFx then
		pixelFx:glowPulse(x, y, radius * 3.2, Color3.new(1, 1, 1), 0.3)
		pixelFx:glowPulse(x, y, radius * 2.4, color, 0.6)

		if pixelFx.sprites:get("fx_frost_steam") then
			local v13 = LowEnd.pick(v4[1], v4[2], v4[3])

			for i = 1, v13 do
				local v14 = 6.283185307179586 * (i - 1) / v13 + math.random() * 0.4
				local v15 = radius * (0.35 + 0.35 * math.random())
				pixelFx:play("fx_frost_steam", x + math.cos(v14) * v15, y + math.sin(v14) * v15 * 0.6, {
					z = 41,
					delay = i * 0.03
				})
			end
		end
	end

	for _ = 1, LowEnd.pick(v10[1], v10[2], v10[3]) do
		local v13 = math.random() * 3.141592653589793 * 2
		local v14 = radius * 0.6 * math.sqrt((math.random()))
		self:snowFlake(
			x + math.cos(v13) * v14,
			y + math.sin(v13) * v14 * 0.6,
			math.cos(v13) * (20 + math.random() * 30),
			-(50 + math.random() * 60),
			0.9 + math.random() * 0.6
		)
	end

	effects:ring(x, y, radius, Color3.new(1, 1, 1))
	effects:ring(x, y, radius * 1.25, color)
	effects:dust(x, y, radius * 1.4, color3)
	local volume = self:volume(slot, x, y)
	Sounds.play("GlacierShatter", volume)
	Sounds.play("IceShatter", 0.4 * volume, 0.75)
	local focusX = matchView.focusX or x
	local focusY = matchView.focusY or y
	local v13 = (focusX - x) ^ 2 + (focusY - y) ^ 2 < 250000

	if v13 then
		matchView:shake(8 * volume)
		Haptics.play("boom", 0.8)
	end

	if v13 and self:mine(slot) and matchView.screenFlash then
		matchView:screenFlash(Color3.new(1, 1, 1), 0.82, 0.14)
	end
end

function FrostViews:shardArt(p: number, p2: number, p3: number, p4: number, p5: number)
	local pixelFx = self:pixelFx()

	if not pixelFx then
		return
	end

	local v13 = p5
	local geometry = self.matchView.geometry

	if geometry then
		local v14 = 0

		while v14 < p5 do
			local v15 = math.min(p5, v14 + 24)

			if geometry:isSolid(p + math.cos(p3) * v15, p2 + math.sin(p3) * v15) then
				v13 = v14
				break
			end

			v14 = v15
		end
	end

	local v14 = pixelFx:play("fx_glacier_shard", p, p2, {
		loop = true,
		rotation = math.deg(p3),
		z = 30,
		glow = "frostShard",
		glowSize = 14,
		glowColor = color
	})

	if not v14 then
		return
	end

	self:keep(nil, math.max(0.05, v13 / p4), function(p6)
		local pixelFx2 = self:pixelFx()

		if pixelFx2 then
			pixelFx2:move(v14, p + math.cos(p3) * v13 * p6, p2 + math.sin(p3) * v13 * p6)
		end
	end, function()
		local pixelFx2 = self:pixelFx()

		if pixelFx2 then
			pixelFx2:stop(v14)
		end
	end)
end

function FrostViews:onImpact(data)
	local effects = self.matchView.effects
	local radius = data.radius or 100
	effects:ring(data.x, data.y, radius, color2)
	effects:shards(data.x, data.y, radius, color)
	Sounds.play("IceShatter", 0.6 * self:volume(nil, data.x, data.y), 0.75)
end

function FrostViews:snowFlake(p: number, p2: number, vx: number, vy: number, life: number, p3: string?)
	local pixelFx = self:pixelFx()

	if not pixelFx or #self.snow >= LowEnd.pick(v8[1], v8[2], v8[3]) then
		return
	end

	if not self.snowNames then
		self.snowNames = {}

		for _, v13 in v7 do
			if pixelFx.sprites:get(v13) then
				table.insert(self.snowNames, v13)
			end
		end

		if #self.snowNames == 0 and pixelFx.sprites:get("fx_snowflake") then
			table.insert(self.snowNames, "fx_snowflake")
		end
	end

	if #self.snowNames == 0 then
		return
	end

	if not (p3 and pixelFx.sprites:get(p3)) then
		p3 = self.snowNames[math.random(1, #self.snowNames)]
	end

	local entry = pixelFx:play(p3, p, p2, { loop = true, z = 43, pool = "frostSnow" })

	if entry then
		table.insert(self.snow, {
			entry = entry,
			serial = entry.serial,
			x = p,
			y = p2,
			vx = vx,
			vy = vy,
			born = self:now(),
			life = life,
			sway = 6 + math.random() * 8,
			phase = math.random() * 3.141592653589793 * 2,
			alpha = 0
		})
	end
end

function FrostViews:fieldSnow(state)
	local now = self:now()

	if now < (state.snowPuffAt or 0) then
		return
	end

	state.snowPuffAt = now + LowEnd.pick(v11[1], v11[2], v11[3])
	local v13 = math.random() * 3.141592653589793 * 2
	local v14 = (state.radius or 100) * 0.9 * math.sqrt((math.random()))
	self:snowFlake(
		state.x + math.cos(v13) * v14,
		state.y + math.sin(v13) * v14 * 0.55,
		(math.random() - 0.5) * 20,
		-(25 + math.random() * 30),
		1 + math.random() * 0.5
	)
end

function FrostViews:updateSnow(p: number, p2: number)
	local pixelFx = self:pixelFx()
	local snow = self.snow

	for i = #snow, 1, -1 do
		local v13 = snow[i]
		local entry = v13.entry
		local v14 = p - v13.born
		local v15

		if entry.serial == v13.serial then
			v15 = not entry.released
		else
			v15 = false
		end

		if pixelFx and v15 and not (v13.life <= v14) then
			v13.vx *= 1 - math.min(1, p2 * 1.5)
			v13.x += v13.vx * p2 + math.cos(v13.phase + v14 * 5) * v13.sway * p2
			v13.y += v13.vy * p2
			pixelFx:move(entry, v13.x, v13.y)
			local v16 = (v14 - v13.life * 0.55) / (v13.life * 0.45)
			local v17 = not (v16 > 0) and 0 or math.ceil(math.min(v16, 1) * 3) / 4

			if v17 ~= v13.alpha then
				v13.alpha = v17
				entry.slot.label.ImageTransparency = v17
			end
		else
			if pixelFx and v15 then
				pixelFx:stop(entry)
			end

			snow[i] = snow[#snow]
			snow[#snow] = nil
		end
	end
end

function FrostViews:update(p: number)
	local now = self:now()

	if #self.snow > 0 then
		self:updateSnow(now, p)
	end

	local serverNow = self:serverNow()

	for _, orb in self.orbs do
		self:updateOrb(orb, serverNow)
	end

	local maxBreathVolume = 0

	for k, wyrm in self.wyrms do
		if self:updateWyrm(wyrm) then
			if wyrm.breathing then
				maxBreathVolume = math.max(maxBreathVolume, wyrm.breathVolume or 0)
			end
		else
			self:clearWyrm(wyrm)
			self.wyrms[k] = nil
		end
	end

	if maxBreathVolume > 0.02 then
		self.wyrmLoopOn = Sounds.loop("FrostWyrmBreath", "WyrmBreath", maxBreathVolume)
	elseif self.wyrmLoopOn then
		Sounds.stopLoop("FrostWyrmBreath", 0.15)
		self.wyrmLoopOn = false
	end

	for k, glacierView in self.glacierViews do
		if glacierView.expire and glacierView.expire < now then
			self:clearGlacier(k)
		elseif glacierView.landedAt then
			local stuck = glacierView.stuck or glacierView.falling

			if stuck and stuck.glowOn and stuck.glow and stuck.glowSpec then
				local v13 = math.clamp(
					(now - glacierView.landedAt) / math.max(glacierView.stuckTime or 0.7, 0.05),
					0,
					1
				)
				local v14 = v5[1] + (v5[2] - v5[1]) * v13
				local v15 = math.sin((now - glacierView.landedAt) * 3.141592653589793 * 2 / v14) * 0.5 + 0.5
				stuck.glow.ImageTransparency = math.clamp(stuck.glowSpec.alpha - v13 * 0.25 - v15 * 0.15, 0, 1)
			end
		end
	end

	for i = #self.items, 1, -1 do
		local item = self.items[i]

		if now < item.start then
			continue
		end

		local v13 = (now - item.start) / item.life

		if v13 >= 1 then
			if item.update then
				item.update(1)
			end

			if item.root then
				item.root:Destroy()
			end

			if item.finish then
				item.finish()
			end

			table.remove(self.items, i)
		elseif item.update then
			item.update(v13)
		end
	end
end

function FrostViews:destroy()
	for _, item in self.items do
		if item.root then
			item.root:Destroy()
		end
	end

	self.items = {}

	for _, orb in self.orbs do
		self:clearOrb(orb)
	end

	local pixelFx = self:pixelFx()

	for _, v13 in self.snow do
		if not pixelFx or v13.entry.serial ~= v13.serial or v13.entry.released then
			continue
		end

		pixelFx:stop(v13.entry)
	end

	self.snow = {}

	for _, wyrm in self.wyrms do
		self:clearWyrm(wyrm)
	end

	self.wyrms = {}

	for _, wyrmMark in self.wyrmMarks do
		for _, v13 in wyrmMark do
			self:clearMarkGroup(v13)
		end
	end

	self.wyrmMarks = {}

	for k in self.glacierViews do
		self:clearGlacier(k)
	end
end

FrostViews.handlers = {
	FrostOrb = "onOrb",
	FrostOrbBurst = "onOrbBurst",
	FrostHit = "onHit",
	FrostWyrm = "onWyrm",
	FrostWyrmShards = "onWyrmShards",
	FrostWyrmHit = "onWyrmHit",
	FrostGlacier = "onGlacier",
	FrostGlacierLand = "onGlacierLand",
	FrostGlacierBurst = "onGlacierBurst",
	FrostImpact = "onImpact"
}

return FrostViews