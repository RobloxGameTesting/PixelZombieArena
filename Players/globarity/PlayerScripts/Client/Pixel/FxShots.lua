local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Glow = require(script.Parent.Glow)
local Juice = require(script.Parent.Juice)
local Pool = require(script.Parent.Parent.Util.Pool)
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

local v3 = { fx_proj_skull = true }

local v4 = {
	clusterGrenade = "fx_proj_grenade",
	molotov = "fx_proj_molotov",
	frostGrenade = "fx_proj_frost",
	toxicFlask = "fx_proj_flask",
	boltClump = "fx_bolt_clump",
	clusterGrenadeSpin = "fx_proj_grenade_spin",
	shockwave = "fx_proj_trap_spin",
	maelstrom = "fx_maelstrom_shot"
}

local v5 = { toxicFlask = Color3.fromRGB(160, 232, 80) }

local color4 = Color3.fromRGB(196, 192, 184)

local color5 = Color3.fromRGB(150, 98, 222)

local color6 = Color3.fromRGB(255, 214, 90)
local v6 = {
	fx_proj_skull = true,
	fx_proj_plasma = true,
	fx_proj_crescent = true,
	fx_proj_syringe = true,
	fx_proj_shrink = true
}

local FxShots = {}
FxShots.__index = FxShots
FxShots.GOLD_TINT = color2

local v7 = false
local v8 = -1e999
local function snapOff() -- 1 equivalent call inferred from this helper
	if not isStudio then
		return false
	end

	local now = os.clock()

	if now - v8 > 0.25 then
		v8 = now
		v7 = workspace:GetAttribute("BulletSnapOff") == true
	end

	return v7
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
	local v9 = { holder = holder, slot = Sprites.slot(holder, 1), glow = Glow.label(holder, 0) }

	local object = setmetatable({}, {
		__newindex = function(_, p3, p4)
			if p3 == "Position" then
				self:place(v9, p4.X.Scale, p4.Y.Scale)
			elseif p3 == "Rotation" then
				self:turn(v9, p4)
			end
		end
	})

	self.records[object] = v9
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

function FxShots:tailOf(data)
	local sprite = data.sprite
	local v9 = self.sprites.unit * data.scale
	local tail = sprite.points and sprite.points.tail
	local sx = data.sx or data.x
	local sy = data.sy or data.y

	if tail and tail[data.frame] then
		local v10 = tail[data.frame]
		return sx + (v10[1] - sprite.anchor[1]) * v9, sy + (v10[2] - sprite.anchor[2]) * v9
	end

	local degrees = math.rad(data.degrees)
	local v10 = sprite.anchor[1] * v9
	return sx - math.cos(degrees) * v10, sy - math.sin(degrees) * v10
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

	local v9 = p3 * self.sprites.unit
	self.matchView.effects:particle({
		x = p,
		y = p2,
		vx = (math.random() - 0.5) * 16,
		vy = -16 * (0.6 + math.random() * 0.8),
		w = v9,
		h = v9,
		color = color7,
		drag = 2,
		life = (value or 0.35) * (0.8 + math.random() * 0.4)
	})
end

function FxShots:place(state, p: number, p2: number)
	local sprites = self.sprites

	if state.hidden and state.startX then
		local v9 = p - state.startX
		local v10 = p2 - state.startY

		if v9 * v9 + v10 * v10 >= state.hideFor * state.hideFor then
			state.hidden = false
			state.slot.label.ImageTransparency = 0

			if state.glowOn then
				state.glow.ImageTransparency = state.glowSpec.alpha
			end
		end
	end

	local v9, v10

	if state.offX then
		local v11 = p - state.startX
		local v12 = p2 - state.startY
		local v13 = 1 - math.sqrt(v11 * v11 + v12 * v12) / 110

		if v13 > 0 then
			v9 = p + state.offX * v13
			v10 = p2 + state.offY * v13
		else
			state.offX = nil
			v10 = p2
			v9 = p
		end
	else
		v10 = p2
		v9 = p
	end

	if state.trace then
		self.fx:traceTo(state.trace, v9, v10)
	end

	local snapped = sprites:snap(v9)
	local snapped2 = sprites:snap(v10)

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
		local v11 = p - state.x
		local v12 = p2 - state.y
		state.smokeLeft -= math.sqrt(v11 * v11 + v12 * v12)

		if state.smokeLeft <= 0 then
			state.smokeLeft += state.smokeEvery
			local tail, v13 = self:tailOf(state)
			self:smoke(tail, v13, state.smokeColor, 2)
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

function FxShots:turn(state, degrees: number)
	state.degrees = degrees
	local frame = state.frame
	local flipped = state.flipped

	if state.directional then
		local v9 = math.round(degrees / 22.5)
		state.dir = v9 % 16
		frame = state.dir * state.perDirection + 1
		local v10 = snapOff() and 0 or math.round((degrees - v9 * 22.5) / 0.5) * 0.5 -- inferred equivalent call

		if v10 ~= state.rest then
			state.rest = v10
			state.holder.Rotation = v10
		end
	elseif state.rotate then
		state.dir = math.round(degrees / 22.5) % 16
		local v9 = math.round(degrees / 0.5) * 0.5

		if v9 ~= state.rest then
			state.rest = v9
			state.holder.Rotation = v9
		end
	elseif state.flip then
		flipped = math.cos((math.rad(degrees))) < 0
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
		local tail, v9 = self:tailOf(state)
		self.missileTail = self.missileTail or {}
		local missileTail = self.missileTail
		local missileTail2 = self.missileTail
		missileTail[1] = tail
		missileTail2[2] = v9
		self.hasTail = true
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
	local frame = sprite.frames[1]
	local v9 = frame[3]
	local v10 = frame[4]

	local v11 = ((frame[5] or 0) + v9 / 2 - sprite.anchor[1]) * scale
	local v12 = ((frame[6] or 0) + v10 / 2 - sprite.anchor[2]) * scale

	if data.glowRound then
		local v13 = math.max(v9, v10) * (glowSpec.round or 2) * scale
		glow.Rotation = 0
		glow.Size = UDim2.fromOffset(v13, v13)

		if data.flipped then
			v11 = -v11
		end

		glow.Position = UDim2.fromOffset(v11, v12)
	else
		local rotation = data.dir * 360 / 16
		local v13 = math.cos((math.rad(rotation)))
		local v14 = math.sin((math.rad(rotation)))
		glow.Rotation = rotation
		glow.Size = UDim2.fromOffset(
			(v9 * glowSpec.long + glowSpec.pad) * scale,
			(v10 * glowSpec.thick + glowSpec.pad / 2) * scale
		)
		glow.Position = UDim2.fromOffset(v13 * v11 - v14 * v12, v14 * v11 + v13 * v12)
	end
end

function FxShots:shotStyle(data, p)
	local shotSprite = self:shotSprite(data, p)
	local shot = self.shot

	if not shotSprite or data.projectile and not v6[shot.spriteName] then
		return shotSprite
	end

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

	return shotSprite
end

function FxShots:shotSprite(data, p)
	local sprites = self.sprites
	local shot = self.shot
	table.clear(shot)

	if data.machine then
		local v9 = data.machineSprite and sprites:get(data.machineSprite)

		if v9 then
			shot.color = color
			shot.noJuice = true
			shot.scale = data.bulletScale
			return v9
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
	local v9

	if bulletSprites then
		v9 = bulletSprites[math.random(#bulletSprites)]
	else
		v9 = data.bulletSprite
	end

	local v10 = v9 and sprites:get(v9)

	if v10 then
		local color7 = if p then color2 else color
		shot.color = color7
		shot.scale = data.bulletScale
		shot.rotate = data.bulletRotate == true
		return v10
	else
		local projectile = data.projectile

		if projectile then
			local spriteName = v2[projectile.pixel or projectile.icon]
			local v11

			if spriteName then
				v11 = sprites:get(spriteName)
			end

			if not v11 then
				return nil
			end

			local frame = v11.frames[1]
			local v12 = projectile.size / (math.max(frame[3], frame[4]) * sprites.unit)

			shot.scale = projectile.pixelScale or math.max(1, (math.floor(v12 + 0.4)))
			shot.flip = v3[spriteName] == true
			shot.spriteName = spriteName

			if data.trail == "soul" then
				shot.smokeEvery = 34
				shot.smokeColor = color5
			elseif data.trail ~= "none" then
				shot.smokeEvery = 26
				shot.smokeColor = color4
			end

			return v11
		end

		if data.orb then
			return sprites:get("fx_proj_plasma")
		end

		if data.bolt then
			local color7 = if p then color2 else color
			shot.color = color7
			return sprites:get("fx_bullet_blaster")
		else
			if data.trail and data.trail ~= "none" then
				return nil
			end

			local v11

			if data.bulletKind then
				v11 = `fx_bullet_{data.bulletKind}`
			elseif (data.pellets or 1) > 1 then
				v11 = "fx_bullet_pellet"
			elseif data.slot == 4 then
				v11 = "fx_bullet_minigun"
			elseif data.slot == 3 then
				v11 = "fx_bullet_rifle"
			else
				v11 = "fx_bullet_pistol"
			end

			local v12 = (data.bulletTint or p) and sprites:get(`{v11}_tint`)

			if v12 then
				local color7

				if p then
					color7 = color2
				else
					color7 = (data.bulletColor or data.color):Lerp(color, 0.15)
				end

				shot.color = color7
				return v12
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

				return sprites:get(v11) or sprites:get("fx_bullet")
			end
		end
	end
end

function FxShots:throw(fromX: number, fromY: number, toX: number, toY: number, p: number, p2: string, p3: number?): boolean
	local v9 = p3 and p3 < 26 and "fx_proj_bomblet" or v4[p2]
	local sprite

	if v9 then
		sprite = self.sprites:get(v9)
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
	local v10 = v5[p2]

	if v10 then
		entry.glow = entry.glow or Glow.label(entry.holder, 0)

		if Glow.take(entry, "orb") then
			local frame = sprite.frames[1]
			Glow.round(entry, math.max(frame[3], frame[4]) * entry.glowSpec.round, v10)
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
		local v9 = thrown[i]
		v9.age += p2
		local v10 = v9.age / v9.duration

		if v10 >= 1 then
			Glow.off(v9.entry)
			v9.pool:release(v9.entry)
			thrown[i] = thrown[#thrown]
			thrown[#thrown] = nil
		else
			local v11 = v9.fromX + (v9.toX - v9.fromX) * v10
			local v12 = v9.fromY + (v9.toY - v9.fromY) * v10 - 280 * v10 * (1 - v10)
			v9.entry.holder.Position = UDim2.fromScale(sprites:snap(v11), sprites:snap(v12))
			local v13 = math.floor(v9.age * v9.fps + v9.phase) % #v9.sprite.frames + 1
			sprites:apply(v9.entry.slot, v9.sprite, v13, v9.flipped)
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
		local v9 = #p3.list
		spawn(p3, startX, startY, p4, data, p5, ...)

		if #p3.list <= v9 then
			return
		end

		local v10 = self:shotStyle(data, p5)

		if not v10 then
			return
		end

		local item = p3.list[#p3.list]

		local juice = self.fx.juice

		if juice and not self.shot.machine and not self.shot.noJuice and Juice.on() then
			local bulletSprite, v11 = juice:bulletSprite(v10, true, self.shot.color)
			v10 = bulletSprite or v10

			if v11 then
				self.shot.color = color
			end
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
		self:dress(record, v10, self.shot)
		local trace

		if data.traceLine and not data.machine then
			trace = self.fx:traceLine(startX, startY)
		end

		record.trace = trace
		self:turn(record, (math.deg(p4)))

		if glow then
			local glowRound = self.shot.glowRound
			local v11

			if self.shot.machine or self.shot.noJuice then
				v11 = "bulletMachine"
			elseif data.glowKind then
				if item.mine then
					v11 = data.glowKind
				else
					v11 = data.glowKind .. "Ally"
				end
			elseif glowRound then
				v11 = item.mine and "orb" or "orbAlly"
			else
				v11 = item.mine and "bullet" or "bulletAlly"
			end

			self:glowOn(record, v11, glow)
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

		if record.smokeEvery then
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
		local v9 = { missile = true }
		p2.missilePool = {
			acquire = function(_)
				local v10 = proxyPool2:acquire()
				self:dress(records[v10], fxProjMissile, v9)
				self.hasTail = false
				return v10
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