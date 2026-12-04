local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Glow = require(script.Parent.Glow)
local Juice = require(script.Parent.Juice)
local Pool = require(script.Parent.Parent.Util.Pool)
local Recolor = require(script.Parent.Recolor)
local Sprites = require(script.Parent.Sprites)

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()

local color = Color3.new(1, 1, 1)

local color2 = Color3.fromRGB(255, 90, 80)

local color3 = Color3.fromRGB(110, 255, 190)

local v = { Pistol = true, Shotgun = true, AK47 = true, Minigun = true }

local v2 = {
	grenadeShell = "fx_proj_shell",
	sawBlade = "fx_proj_saw",
	skullShell = "fx_proj_skull",
	shuriken = "fx_proj_star",
	kunai = "fx_proj_kunai",
	sickle = "fx_proj_sickle",
	crescent = "fx_proj_crescent",
	stormStar = "fx_storm_star",
	snowball = "fx_bullet_snowball",
	stormStarBig = "fx_proj_star_big",
	harpoon = "fx_proj_harpoon",
	tidePellet = "fx_proj_tide",
	riptideShot = "fx_proj_riptide",
	anchorShot = "fx_proj_anchor",
	nail = "fx_proj_nail",
	syringe = "fx_proj_syringe",
	shrink = "fx_proj_shrink",
	rivet = "fx_proj_rivet",
	scanBolt = "fx_proj_scan"
}

local v3 = {
	fx_proj_crescent = true,
	fx_bullet_blaster = true,
	fx_proj_shrink = true,
	fx_bullet_soul = true,
	fx_proj_tide = true,
	fx_proj_riptide = true
}

local v4 = { fx_proj_tide = true }
local v5 = { fx_proj_tide = 0.45 }

local v6 = {
	{ back = 7, size = 3, see = 0.1 },
	{ back = 12, size = 2, see = 0.35 },
	{ back = 16, size = 2, see = 0.6 }
}
local v7 = { fx_proj_skull = true }

local v8 = {
	clusterGrenade = "fx_proj_grenade",
	molotov = "fx_proj_molotov",
	frostGrenade = "fx_proj_frost",
	toxicFlask = "fx_proj_flask",
	boltClump = "fx_bolt_clump",
	sandClump = "fx_sand_clump",
	clusterGrenadeSpin = "fx_proj_grenade_spin",
	shockwave = "fx_proj_trap_spin",
	maelstrom = "fx_maelstrom_shot"
}

local v9 = { toxicFlask = Color3.fromRGB(160, 232, 80) }

local color4 = Color3.fromRGB(196, 192, 184)

local color5 = Color3.fromRGB(150, 98, 222)

local color6 = Color3.fromRGB(255, 214, 90)
local v10 = {
	fx_proj_skull = true,
	fx_proj_plasma = true,
	fx_proj_crescent = true,
	fx_proj_syringe = true,
	fx_proj_shrink = true
}

local FxShots = {}
FxShots.__index = FxShots
FxShots.GOLD_TINT = color2

local v11 = false
local v12 = -1e999
local function snapOff() -- 1 equivalent call inferred from this helper
	if not isStudio then
		return false
	end

	local now = os.clock()

	if now - v12 > 0.25 then
		v12 = now
		v11 = workspace:GetAttribute("BulletSnapOff") == true
	end

	return v11
end

function FxShots.new(fx)
	local object = setmetatable({}, FxShots)
	object.fx = fx
	object.sprites = fx.sprites
	object.matchView = fx.matchView
	object.records = {}
	object.thrown = {}
	object.inMissiles = false
	object.missileTail = nil
	object.hasTail = false
	object.shot = {}
	object.pending = {}
	return object
end

function FxShots:newRecord(p, p2: number)
	local holder = self.sprites:holder(p, p2)
	local v13 = { holder = holder, slot = Sprites.slot(holder, 1), glow = Glow.label(holder, 0) }

	local object = setmetatable({}, {
		__newindex = function(_, p3, p4)
			if p3 == "Position" then
				self:place(v13, p4.X.Scale, p4.Y.Scale)
			elseif p3 == "Rotation" then
				self:turn(v13, p4)
			end
		end
	})

	self.records[object] = v13
	return object
end

function FxShots:proxyPool(p: number)
	local projectiles = self.matchView.view.layers.Projectiles
	local records = self.records
	return Pool.new(function()
		return self:newRecord(projectiles, p)
	end, function(p2, visible: boolean)
		records[p2].holder.Visible = visible
	end, function(p2)
		local record = records[p2]
		record.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		record.sx = nil
		record.sy = nil
	end)
end

local function tailLength(sprites, sprite, scale: number) -- 1 equivalent call inferred from this helper
	local tail = sprite.tail

	if typeof(tail) == "number" then
		return tail * sprites.unit * scale
	end

	return 0
end

function FxShots:dress(state, sprite, data)
	Glow.off(state)
	state.sprite = sprite
	state.directional = (sprite.directions or #sprite.frames) >= 16

	state.perDirection = state.directional and sprite.framesPerDirection or 1
	state.dir = 0
	local fps

	if not ((state.directional or not (#sprite.frames > 1)) and not (state.perDirection > 1)) then
		fps = Sprites.fps(sprite, nil, 12)
	end

	state.fps = fps

	state.phase = math.random() * #sprite.frames
	state.scale = data.scale or 1
	state.flip = data.flip == true
	state.rotate = data.rotate == true and not state.directional
	state.flipped = false
	state.frame = 1
	state.degrees = 0

	if state.rest ~= 0 then
		state.rest = 0
		state.holder.Rotation = 0
	end

	self:dressTail(state, data.tailColor)
	state.glowScale = data.glowScale or 1
	state.smokeEvery = data.smokeEvery
	state.smokeColor = data.smokeColor
	local smokeLeft

	if data.smokeEvery then
		smokeLeft = data.smokeEvery * 0.5
	end

	state.smokeLeft = smokeLeft
	state.missile = data.missile == true
	state.x = nil
	state.y = nil

	state.hideFor = tailLength(self.sprites, sprite, state.scale) -- inferred equivalent call
	state.hidden = state.hideFor > 0
	state.slot.label.ImageColor3 = data.color or color
	state.slot.label.ImageTransparency = state.hidden and 1 or 0
	Sprites.reset(state.slot)
	self.sprites:apply(state.slot, sprite, 1, false, state.scale)
end

function FxShots:dressTail(state, backgroundColor: Color3?)
	state.tailOn = backgroundColor ~= nil
	state.tailAt = nil

	if not (backgroundColor or state.tailDots) then
		return
	end

	local tailDots = state.tailDots

	if not tailDots then
		tailDots = {}

		for k, v13 in v6 do
			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.BorderSizePixel = 0
			frame.Size = UDim2.fromOffset(v13.size, v13.size)
			frame.ZIndex = 0
			frame.Parent = state.holder
			tailDots[k] = frame
		end

		state.tailDots = tailDots
	end

	for k, v13 in v6 do
		local v14 = tailDots[k]

		if backgroundColor then
			v14.BackgroundColor3 = backgroundColor
		end

		v14.BackgroundTransparency = not backgroundColor and 1 or v13.see
	end
end

function FxShots:layTail(data)
	local v13 = math.rad(data.degrees - (data.rest or 0))
	local v14 = math.cos(v13)
	local v15 = math.sin(v13)
	local frame = data.sprite.frames[1]
	local v16 = math.max(frame[3], frame[4]) * data.scale / 2

	for k, v17 in v6 do
		local v18 = v16 + v17.back - 5
		data.tailDots[k].Position = UDim2.fromOffset(math.round(-v14 * v18), (math.round(-v15 * v18)))
	end
end

function FxShots:tailOf(data)
	local sprite = data.sprite
	local v13 = self.sprites.unit * data.scale
	local tail = sprite.points and sprite.points.tail
	local sx = data.sx or data.x
	local sy = data.sy or data.y

	if tail and tail[data.frame] then
		local v14 = tail[data.frame]
		return sx + (v14[1] - sprite.anchor[1]) * v13, sy + (v14[2] - sprite.anchor[2]) * v13
	end

	local degrees = math.rad(data.degrees)
	local v14 = sprite.anchor[1] * v13
	return sx - math.cos(degrees) * v14, sy - math.sin(degrees) * v14
end

function FxShots:smoke(p: number, p2: number, color7: Color3, p3: number, value: number?)
	local fxSmoke = self.sprites:get("fx_smoke")

	if fxSmoke then
		self.fx:play("fx_smoke", p, p2, {
			scale = p3 >= 3 and 2 or 1,
			color = color7,
			fps = #fxSmoke.frames / ((value or 0.35) * (0.8 + math.random() * 0.4))
		})

		return
	end

	local v13 = p3 * self.sprites.unit
	self.matchView.effects:particle({
		x = p,
		y = p2,
		vx = (math.random() - 0.5) * 16,
		vy = -16 * (0.6 + math.random() * 0.8),
		w = v13,
		h = v13,
		color = color7,
		drag = 2,
		life = (value or 0.35) * (0.8 + math.random() * 0.4)
	})
end

function FxShots:place(state, p: number, p2: number)
	local sprites = self.sprites

	if state.hidden and state.startX then
		local v13 = p - state.startX
		local v14 = p2 - state.startY

		if v13 * v13 + v14 * v14 >= state.hideFor * state.hideFor then
			state.hidden = false
			state.slot.label.ImageTransparency = 0

			if state.glowOn then
				state.glow.ImageTransparency = state.glowSpec.alpha
			end
		end
	end

	local v13, v14

	if state.offX then
		local v15 = p - state.startX
		local v16 = p2 - state.startY
		local v17 = 1 - math.sqrt(v15 * v15 + v16 * v16) / 110

		if v17 > 0 then
			v13 = p + state.offX * v17
			v14 = p2 + state.offY * v17
		else
			state.offX = nil
			v14 = p2
			v13 = p
		end
	else
		v14 = p2
		v13 = p
	end

	if state.trace then
		self.fx:traceTo(state.trace, v13, v14)
	end

	local snapped = sprites:snap(v13)
	local snapped2 = sprites:snap(v14)

	if snapped ~= state.sx or snapped2 ~= state.sy then
		state.sx = snapped
		state.sy = snapped2
		state.holder.Position = UDim2.fromScale(snapped, snapped2)
	end

	if state.fps then
		local frame

		if state.perDirection > 1 then
			frame = state.dir * state.perDirection + math.floor(self.matchView.time * state.fps + state.phase) % state.perDirection + 1
		else
			frame = math.floor(self.matchView.time * state.fps + state.phase) % #state.sprite.frames + 1
		end

		if frame ~= state.frame then
			state.frame = frame
			sprites:apply(state.slot, state.sprite, frame, state.flipped, state.scale)
		end
	end

	if state.smokeEvery and state.x then
		local v15 = p - state.x
		local v16 = p2 - state.y
		state.smokeLeft -= math.sqrt(v15 * v15 + v16 * v16)

		if state.smokeLeft <= 0 then
			state.smokeLeft += state.smokeEvery
			local tail, v17 = self:tailOf(state)
			self:smoke(tail, v17, state.smokeColor, 2)
		end
	end

	state.x = p
	state.y = p2
end

function FxShots:takePending()
	local pending = self.pending

	if #pending == 0 then
		return nil
	end

	self.pending = {}
	return pending
end

function FxShots:claimMuzzle(p: number?, p2: number?, list)
	if not list then
		table.clear(self.pending)
		return
	end

	for _, item in list do
		if not (p and p2) then
			continue
		end

		local offX = p - item.startX
		local offY = p2 - item.startY

		if not (offX * offX + offY * offY <= 6400) then
			continue
		end

		item.offX = offX
		item.offY = offY

		if item.trace then
			self.fx:traceFrom(item.trace, p, p2)
		end

		self:place(item, item.startX, item.startY)
	end

	table.clear(list)
end

function FxShots:turn(state, p: number)
	state.degrees = p
	local frame = state.frame
	local flipped = state.flipped

	if state.directional then
		local v13 = math.round(p / 22.5)
		state.dir = v13 % 16
		frame = state.dir * state.perDirection + 1
		local v14 = snapOff() and 0 or math.round((p - v13 * 22.5) / 0.5) * 0.5 -- inferred equivalent call

		if v14 ~= state.rest then
			state.rest = v14
			state.holder.Rotation = v14
		end
	elseif state.rotate then
		state.dir = math.round(p / 22.5) % 16
		local v13 = math.round(p / 0.5) * 0.5

		if v13 ~= state.rest then
			state.rest = v13
			state.holder.Rotation = v13
		end
	elseif state.flip then
		flipped = math.cos((math.rad(p))) < 0
	end

	if frame ~= state.frame or flipped ~= state.flipped then
		state.frame = frame
		state.flipped = flipped
		self.sprites:apply(state.slot, state.sprite, frame, flipped, state.scale)

		if state.glowOn then
			self:layGlow(state)
		end
	end

	if state.missile then
		local tail, v13 = self:tailOf(state)
		self.missileTail = self.missileTail or {}
		local missileTail = self.missileTail
		local missileTail2 = self.missileTail
		missileTail[1] = tail
		missileTail2[2] = v13
		self.hasTail = true
	end

	if state.tailOn and state.tailAt ~= p then
		state.tailAt = p
		self:layTail(state)
	end
end

function FxShots:glowOn(state, p: string, imageColor: Color3)
	if not Glow.take(state, p) then
		return
	end

	state.glowRound = state.glowSpec.round ~= nil or not state.directional
	state.glow.ImageColor3 = imageColor
	state.glow.ImageTransparency = state.hidden and 1 or state.glowSpec.alpha
	self:layGlow(state)
end

function FxShots:layGlow(data)
	local glowSpec = data.glowSpec
	local glow = data.glow
	local sprite = data.sprite
	local scale = data.scale
	local glowScale = data.glowScale or 1
	local frame = sprite.frames[1]
	local v13 = frame[3]
	local v14 = frame[4]

	local v15 = ((frame[5] or 0) + v13 / 2 - sprite.anchor[1]) * scale
	local v16 = ((frame[6] or 0) + v14 / 2 - sprite.anchor[2]) * scale

	if data.glowRound then
		local v17 = math.max(v13, v14) * (glowSpec.round or 2) * scale * glowScale
		glow.Rotation = 0
		glow.Size = UDim2.fromOffset(v17, v17)

		if data.flipped then
			v15 = -v15
		end

		glow.Position = UDim2.fromOffset(v15, v16)
	else
		local rotation = data.dir * 360 / 16
		local v17 = math.cos((math.rad(rotation)))
		local v18 = math.sin((math.rad(rotation)))
		glow.Rotation = rotation
		glow.Size = UDim2.fromOffset(
			(v13 * glowSpec.long + glowSpec.pad) * scale * glowScale,
			(v14 * glowSpec.thick + glowSpec.pad / 2) * scale * glowScale
		)

		glow.Position = UDim2.fromOffset(v17 * v15 - v18 * v16, v18 * v15 + v17 * v16)
	end
end

function FxShots:shotStyle(data, p)
	local v13 = self:shotSprite(data, p)
	local shot = self.shot

	if v13 and (not data.projectile or v10[shot.spriteName]) then
		local glow

		if p then
			glow = color2
		elseif shot.machine then
			glow = color3
		elseif data.glowColor then
			glow = data.glowColor
		elseif data.flashColor then
			glow = data.flashColor
		elseif data.bulletTint and data.color then
			glow = data.bulletColor or data.color
		else
			glow = color6
		end

		shot.glow = glow

		shot.glowRound = data.projectile ~= nil or data.orb == true
	end

	if v13 and data.element and not p and data.pellets > 1 then
		shot.glowScale = data.projectile and 0.9 or 0.55
	end

	if not v13 or not data.element or p or not shot.spriteName then
		return v13
	end

	if v3[shot.spriteName] then
		local v14 = Recolor.get(self.sprites, shot.spriteName, data.bulletColor, v5[shot.spriteName])

		if v14 then
			shot.color = color
			v13 = v14
		end
	end

	if not v3[shot.spriteName] or v4[shot.spriteName] then
		shot.tailColor = data.bulletColor
		shot.smokeEvery = nil
	end

	shot.glow = data.glowColor
	shot.glowRound = shot.glowRound or data.projectile ~= nil

	return v13
end

function FxShots:warmElement(p)
	if not (p.element and p.bulletColor) then
		return
	end

	self:shotSprite(p, nil)
	local spriteName = self.shot.spriteName
	table.clear(self.shot)

	if spriteName and v3[spriteName] then
		Recolor.get(self.sprites, spriteName, p.bulletColor, v5[spriteName])
	end
end

function FxShots:shotSprite(data, p)
	local sprites = self.sprites
	local shot = self.shot
	table.clear(shot)

	if data.machine then
		local v13 = data.machineSprite and sprites:get(data.machineSprite)

		if v13 then
			shot.color = color
			shot.noJuice = true
			shot.scale = data.bulletScale
			return v13
		else
			local fxBulletMachine = sprites:get("fx_bullet_machine")

			if fxBulletMachine then
				shot.color = color
				shot.machine = true
				shot.scale = data.bulletScale
				return fxBulletMachine
			end
		end
	end

	local bulletSprites = data.bulletSprites
	local spriteName

	if bulletSprites then
		spriteName = bulletSprites[math.random(#bulletSprites)]
	else
		spriteName = data.bulletSprite
	end

	local v13 = spriteName and sprites:get(spriteName)

	if v13 then
		shot.spriteName = spriteName
		local color7 = if p then color2 else color
		shot.color = color7
		shot.scale = data.bulletScale
		shot.rotate = data.bulletRotate == true
		return v13
	else
		local projectile = data.projectile

		if projectile then
			local spriteName2 = v2[projectile.pixel or projectile.icon]
			local v14

			if spriteName2 then
				v14 = sprites:get(spriteName2)
			end

			if not v14 then
				return nil
			end

			local frame = v14.frames[1]
			local v15 = projectile.size / (math.max(frame[3], frame[4]) * sprites.unit)

			shot.scale = projectile.pixelScale or math.max(1, (math.floor(v15 + 0.4)))
			shot.flip = v7[spriteName2] == true
			shot.spriteName = spriteName2

			if data.trail == "soul" then
				shot.smokeEvery = 34
				shot.smokeColor = color5
			elseif data.trail ~= "none" then
				shot.smokeEvery = 26
				shot.smokeColor = color4
			end

			return v14
		end

		if data.orb then
			return sprites:get("fx_proj_plasma")
		end

		if data.bolt then
			local color7 = if p then color2 else color
			shot.color = color7
			shot.spriteName = "fx_bullet_blaster"
			return sprites:get("fx_bullet_blaster")
		else
			if data.trail and data.trail ~= "none" then
				return nil
			end

			local v14

			if data.bulletKind then
				v14 = `fx_bullet_{data.bulletKind}`
			elseif (data.pellets or 1) > 1 then
				v14 = "fx_bullet_pellet"
			elseif data.slot == 4 then
				v14 = "fx_bullet_minigun"
			elseif data.slot == 3 then
				v14 = "fx_bullet_rifle"
			else
				v14 = "fx_bullet_pistol"
			end

			local v15 = (data.bulletTint or p) and sprites:get(`{v14}_tint`)

			if v15 then
				local color7

				if p then
					color7 = color2
				else
					color7 = (data.bulletColor or data.color):Lerp(color, 0.15)
				end

				shot.color = color7
				return v15
			else
				local color7

				if p then
					color7 = color2
				elseif data.color and not v[data.id] then
					color7 = data.color:Lerp(color, 0.75)
				else
					color7 = color
				end

				shot.color = color7

				return sprites:get(v14) or sprites:get("fx_bullet")
			end
		end
	end
end

function FxShots:throw(fromX: number, fromY: number, toX: number, toY: number, p: number, p2: string, p3: number?): boolean
	local v13 = p3 and p3 < 26 and "fx_proj_bomblet" or v8[p2]
	local sprite

	if v13 then
		sprite = self.sprites:get(v13)
	end

	if not sprite then
		return false
	end

	local poolFor = self.fx:poolFor("Projectiles")
	local entry = poolFor:acquire()
	entry.holder.ZIndex = 5
	entry.holder.Rotation = 0
	entry.holder.Position = UDim2.fromScale(self.sprites:snap(fromX), self.sprites:snap(fromY))
	entry.slot.label.ImageColor3 = color
	entry.slot.label.ImageTransparency = 0
	local flipped = toX < fromX
	Sprites.reset(entry.slot)
	self.sprites:apply(entry.slot, sprite, 1, flipped)
	local v14 = v9[p2]

	if v14 then
		entry.glow = entry.glow or Glow.label(entry.holder, 0)

		if Glow.take(entry, "orb") then
			local frame = sprite.frames[1]
			Glow.round(entry, math.max(frame[3], frame[4]) * entry.glowSpec.round, v14)
		end
	end

	table.insert(self.thrown, {
		entry = entry,
		pool = poolFor,
		sprite = sprite,
		fps = Sprites.fps(sprite, nil, 12),
		phase = math.random() * #sprite.frames,
		flipped = flipped,
		fromX = fromX,
		fromY = fromY,
		toX = toX,
		toY = toY,
		duration = math.max(p, 0.05),
		age = 0
	})

	return true
end

function FxShots.update(p, p2: number)
	local thrown = p.thrown

	if #thrown == 0 then
		return
	end

	local sprites = p.sprites

	for i = #thrown, 1, -1 do
		local v13 = thrown[i]
		v13.age += p2
		local v14 = v13.age / v13.duration

		if v14 >= 1 then
			Glow.off(v13.entry)
			v13.pool:release(v13.entry)
			thrown[i] = thrown[#thrown]
			thrown[#thrown] = nil
		else
			local v15 = v13.fromX + (v13.toX - v13.fromX) * v14
			local v16 = v13.fromY + (v13.toY - v13.fromY) * v14 - 280 * v14 * (1 - v14)
			v13.entry.holder.Position = UDim2.fromScale(sprites:snap(v15), sprites:snap(v16))
			local v17 = math.floor(v13.age * v13.fps + v13.phase) % #v13.sprite.frames + 1
			sprites:apply(v13.entry.slot, v13.sprite, v17, v13.flipped)
		end
	end
end

function FxShots:install(state, p, p2)
	local sprites = self.sprites
	local records = self.records

	local proxyPool = self:proxyPool(1)
	local pool = {
		release = function(_, p3)
			local record = records[p3]

			if record and record.trace then
				self.fx:traceEnd(record.trace, 0.15)
				record.trace = nil
			end

			if record then
				Glow.off(record)
			end

			proxyPool:release(p3)
		end
	}

	local spawn = p.spawn
	function p.spawn(p3, startX: number, startY: number, p4: number, data, p5, ...)
		local v13 = #p3.list
		spawn(p3, startX, startY, p4, data, p5, ...)

		if #p3.list <= v13 then
			return
		end

		local v14 = self:shotStyle(data, p5)

		if not v14 then
			return
		end

		local item = p3.list[#p3.list]

		local juice = self.fx.juice

		if juice and not self.shot.machine and not self.shot.noJuice and Juice.on() then
			local bulletSprite, v15 = juice:bulletSprite(v14, true, self.shot.color)
			v14 = bulletSprite or v14

			if v15 then
				self.shot.color = color
			end
		end

		if
			data.element
			and not (data.bulletSprite or data.bulletSprites or data.projectile or data.orb or data.bolt)
		then
			self.shot.scale = 1.5
		end

		local glow = self.shot.glow

		local every = item.mine and GunFeel.of(data).tracer.every

		if every then
			self.tracerCount = (self.tracerCount or 0) + 1

			if self.tracerCount % every == 0 then
				self.shot.scale = 2
			end
		end

		item.pool:release(item.visual)
		local visual = proxyPool:acquire()
		local record = records[visual]
		self:dress(record, v14, self.shot)
		local trace

		if data.traceLine and not data.machine then
			trace = self.fx:traceLine(startX, startY)
		end

		record.trace = trace
		self:turn(record, (math.deg(p4)))

		if glow then
			local glowRound = self.shot.glowRound
			local v15

			if self.shot.machine or self.shot.noJuice then
				v15 = "bulletMachine"
			elseif data.glowKind then
				if item.mine then
					v15 = data.glowKind
				else
					v15 = data.glowKind .. "Ally"
				end
			elseif glowRound then
				v15 = item.mine and "orb" or "orbAlly"
			else
				v15 = item.mine and "bullet" or "bulletAlly"
			end

			self:glowOn(record, v15, glow)
		end

		record.startX = startX
		record.startY = startY
		record.offX = nil
		self:place(record, startX, startY)
		table.insert(self.pending, record)
		item.visual = visual
		item.pool = pool
		item.length = 0
		item.fullLength = 0

		if self.shot.machine then
			item.hitColor = color3
			self.machineFlash = true
		end

		if record.smokeEvery or record.tailOn then
			item.trailEvery = nil
		end
	end

	local throw = state.throw
	function state.throw(p3, p4: number, p5: number, p6: number, p7: number, p8: number, p9: string, p10: number?)
		if self:throw(p4, p5, p6, p7, p8, p9, p10) then
			return
		end

		return throw(p3, p4, p5, p6, p7, p8, p9, p10)
	end

	local fxProjMissile = sprites:get("fx_proj_missile")

	if p2 and fxProjMissile then
		local proxyPool2 = self:proxyPool(6)
		local v13 = { missile = true }
		p2.missilePool = {
			acquire = function(_)
				local v14 = proxyPool2:acquire()
				self:dress(records[v14], fxProjMissile, v13)
				self.hasTail = false
				return v14
			end,
			release = function(self, p3)
				proxyPool2:release(p3)
			end
		}

		local updateMissiles = p2.updateMissiles
		function p2.updateMissiles(p3, p4: number)
			self.inMissiles = true
			local success, result = pcall(updateMissiles, p3, p4)
			self.inMissiles = false
			self.hasTail = false

			if not success then
				error(result, 0)
			end
		end
		local puff = state.puff
		function state.puff(p3, p4: number, p5: number, p6: number, color7: Color3, p7: number)
			if not self.inMissiles then
				return puff(p3, p4, p5, p6, color7, p7)
			end

			if self.hasTail then
				self.hasTail = false
				self:smoke(self.missileTail[1], self.missileTail[2], color7, 2, p7)
			else
				self:smoke(p4, p5, color7, 3, p7)
				self:smoke(p4, p5, color7, 2, p7)
			end
		end
	end
end

return FxShots