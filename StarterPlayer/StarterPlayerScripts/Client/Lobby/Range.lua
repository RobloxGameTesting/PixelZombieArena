local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local PixelBodies = require(ReplicatedStorage.Shared.Defs.PixelBodies)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local pointBlank = require(ReplicatedStorage.Shared.Util.pointBlank)
local Effects = require(script.Parent.Parent.Effects)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Haptics = require(script.Parent.Parent.Haptics)
local Shapes = require(script.Parent.Parent.Shapes)
local InputMode = require(script.Parent.Parent.InputMode)
local Sounds = require(script.Parent.Parent.Sounds)
local GunMotion = require(script.Parent.Parent.Pixel.GunMotion)
local Recoil = require(script.Parent.Parent.Pixel.Recoil)
local AimAssist = require(script.Parent.Parent.Match.AimAssist)
local Bullets = require(script.Parent.Parent.Match.Bullets)
local Crosshair = require(script.Parent.Parent.Match.Crosshair)
local HazardViews = require(script.Parent.Parent.Match.HazardViews)
local StructureViews = require(script.Parent.Parent.Match.StructureViews)
local BeamViews = require(script.Parent.Parent.Match.BeamViews)
local WinterGunViews = require(script.Parent.Parent.Match.WinterGunViews)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local CampArt = require(script.Parent.CampArt)
local LobbyHud = require(script.Parent.LobbyHud)
local Style = require(script.Parent.Parent.UI.Style)

local v = { "back", "forward" }
local v2 = { "backSmall", "forwardSmall", "rest" }
local v3 = {
	rest = 1,
	back = 2,
	forward = 3,
	backSmall = 4,
	forwardSmall = 5
}
local v4 = {
	rest = 0,
	back = 1,
	forward = -1,
	backSmall = 1,
	forwardSmall = -1
}
local v5 = {
	rest = 0,
	back = 7,
	forward = -6,
	backSmall = 3,
	forwardSmall = -2
}

local v6 = { boss = false }
local color = Color3.fromRGB(200, 196, 180)

local v7 = {
	tile = 64,
	gap = 6,
	icon = 48,
	bottomGap = 10,
	hit = nil
}
local v8 = {
	tile = 84,
	gap = 24,
	icon = 62,
	bottomGap = 20,
	hit = 108
}
local v9 = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4
}

local Range = {}
Range.__index = Range

local dojo = {
	kunaiHit = function() end,
	whirl = function() end,
	stick = function() end
}

local necro = {
	endWraithNear = function() end
}

local function inArea(p: number, p2: number)
	local range = Plaza.range
	local area = range.area
	local enabled = range.enabled

	if enabled then
		if area.minX <= p and p <= area.maxX and area.minY <= p2 then
			return p2 <= area.maxY
		end

		return false
	end

	return enabled
end

local function keepInView(value: number, p: number, p2: number, p3: number, p4: number) -- 2 equivalent calls inferred from this helper
	local v10 = p2 - p4
	local v11 = p + p3

	if v11 < v10 then
		return (v10 + v11) / 2
	end

	return (math.clamp(value, v10, v11))
end

local function distanceToEdge(p: number, p2: number, p3: number)
	local area = Plaza.range.area
	local v10 = math.cos(p3)
	local v11 = math.sin(p3)
	local minValue = 1e999

	if v10 > 1e-6 then
		minValue = math.min(minValue, (area.maxX - p) / v10)
	elseif v10 < -1e-6 then
		minValue = math.min(minValue, (area.minX - p) / v10)
	end

	if v11 > 1e-6 then
		minValue = math.min(minValue, (area.maxY - p2) / v11)
	elseif v11 < -1e-6 then
		minValue = math.min(minValue, (area.minY - p2) / v11)
	end

	return (math.max(0, minValue))
end

function Range.new(lobby)
	local object = setmetatable({}, Range)
	object.lobby = lobby
	object.view = lobby.view
	object.slot = lobby.slot
	object.geometry = lobby.geometry
	object.time = 0
	object.active = false
	object.gunSlot = 1
	object.tryGun = nil
	object.aim = 3.141592653589793
	object.firing = false
	object.fireTimer = 0
	object.spin = 0
	object.spinGun = nil
	object.cast = Guns.newCast()
	object.dualSide = false
	object.swings = 0
	object.swingGun = nil
	object.assist = { skip = {} }
	object.others = {}
	object.burning = {}
	object.flames = {}
	object.nails = {}
	object.nailTimer = 0
	object.cameraBlend = 0
	local sprites

	if lobby.pixelRender then
		local Sprites = require(script.Parent.Parent.Pixel.Sprites)
		sprites = Sprites.shared()
		object.pixel = { unit = sprites.unit }
	end

	object.sprites = sprites
	object.dojo = dojo
	object.necro = necro
	object.players = {
		getView = function(_, p: number)
			return lobby.avatars.views[p]
		end
	}

	object.targets = {}
	object.enemies = object:createTargetQueries()
	object.effects = Effects.new(object)
	object.hazards = HazardViews.new(object)
	object.bullets = Bullets.new(object)

	object.beamHost = setmetatable({
		pixel = sprites and { sprites = sprites, unit = sprites.unit } or nil,
		localPlayer = { aim = 3.141592653589793, spin = 0 },
		geometry = false
	}, { __index = object })
	object.beams = BeamViews.new(object.beamHost)

	if sprites then
		local Fx = require(script.Parent.Parent.Pixel.Fx)
		local fx = Fx.new(sprites, object)
		fx:install(object.effects, object.bullets)

		local Juice = require(script.Parent.Parent.Pixel.Juice)
		fx.juice = Juice.new(fx, object)
		object.fx = fx
		object.pixel.fx = fx
	end

	object.winterGuns = WinterGunViews.new(object)
	object.zoneId = 0
	function object.bullets:onHit(p, p2: number, p3: number)
		object:onHit(self, p, p2, p3)
	end
	function object.bullets:onEnd(p: number, p2: number, p3: string?)
		object:onEnd(self, p, p2, p3)
	end

	object:createTargets()

	table.insert(lobby.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		if gameProcessed or not object.active or object.lobby:getOpenMenu() then
			return
		end

		local v10 = v9[input.KeyCode]

		if v10 then
			object:selectSlot(v10)
		end
	end))

	return object
end

function Range:volumeAt(p: number, p2: number)
	local v10 = p - self.view.cameraX
	local v11 = p2 - self.view.cameraY
	return (math.clamp(1 - math.sqrt(v10 * v10 + v11 * v11) / 900, 0, 1))
end

function Range.shake(_, _: number) end

function Range.shooterPosition(p, p2: number)
	local view = p.lobby.avatars.views[p2]

	if view and view.ready then
		return view.x, view.y
	end

	return nil, nil
end

function Range:createTargetQueries()
	local targets = self.targets
	local PixelBody = require(ReplicatedStorage.Shared.Util.PixelBody)
	local targetQueries = { views = {} }
	function targetQueries.findNear(_, p: number, p2: number, p3: number, list)
		table.clear(list)
		local count = 0

		for _, target in targets do
			local v10 = target.x - p
			local v11 = target.y - p2
			local v12 = p3 + target.radius

			if not (v10 * v10 + v11 * v11 <= v12 * v12) then
				continue
			end

			count += 1
			list[count] = target
		end

		return count
	end

	function targetQueries.findTouching(_, p: number, p2: number, p3: number, p4)
		for _, target in targets do
			if p4[target] then
				continue
			end

			local v10 = target.x - p
			local v11 = target.y - p2
			local v12 = p3 + target.radius

			if v10 * v10 + v11 * v11 <= v12 * v12 then
				return target
			end
		end

		return nil
	end

	function targetQueries.findTouchingBody(_, p: number, p2: number, p3: number, p4: number, p5)
		for _, target in targets do
			if
				not p5[target]
				and PixelBody.touches(target.x, target.y, target.radius, target.typeId, p, p2, p3, p4)
			then
				return target
			end
		end

		return nil
	end

	return targetQueries
end

function Range:makeDummy(p)
	local players = self.view.layers.Players
	local v10 = math.floor(p.y / 4) + 1000
	local pixel = self.lobby.plaza.pixel

	if pixel then
		local v11 = "camp_TrainingDummy"
		local v12 = not pixel:get(v11) and "camp_Dummy" or v11

		local v13 = pixel:get(v12)

		if v13 then
			local place = pixel:place(players, v12, p.x, p.y, v10)
			local count = #v13.frames
			local _, top = pixel:at(v12, 0, 0)
			local hit = v13.points and v13.points.hit
			local hitY

			if hit then
				hitY = select(2, pixel:at(v12, hit[1], hit[2]))
			else
				hitY = top * 0.55
			end

			local v14 = "rest"
			return {
				top = top,
				hitY = hitY,
				pose = function(p2: string)
					if p2 == v14 then
						return
					end

					v14 = p2

					if not (count >= 3) then
						pixel.sprites:apply(place, v13, 1, false, 1, v4[p2], 0)

						return
					end

					local v15 = v3[p2]
					local v16 = count < v15 and (p2 == "backSmall" and 2 or 3) or v15

					pixel.sprites:apply(place, v13, v16, false, 1, 0, 0)
				end
			}
		end
	end

	local group = Shapes.group(players, p.x, p.y, v10)
	CampArt.dummy(group, 80)
	return {
		top = -80,
		hitY = -44,
		pose = function(p2: string)
			group.Rotation = v5[p2]
		end
	}
end

function Range:createTargets()
	local text = self.view.layers.Text

	for k, target in Plaza.range.targets do
		local def = Enemies[target.typeId] or v6
		local dummy = self:makeDummy(target)

		local v10 = Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(target.x, target.y + dummy.top - 6),
			Size = UDim2.fromOffset(120, 20),
			BackgroundTransparency = 1,
			FontFace = Style.font.display,
			Text = "",
			TextSize = 17,
			TextColor3 = Color3.fromRGB(255, 220, 90),
			TextTransparency = 1,
			ZIndex = 7,
			Parent = text
		})

		local dpsStroke = Create("UIStroke", {
			Color = Color3.fromRGB(34, 24, 30),
			Thickness = 1.5,
			Transparency = 1,
			Parent = v10
		})

		local v11 = {
			id = k,
			typeId = target.typeId,
			def = def,
			radius = target.radius or def.radius,
			x = target.x,
			y = target.y,
			fromX = target.x,
			fromY = target.y,
			toX = target.x,
			toY = target.y,
			look = dummy,
			wobbling = false,
			wobbleAt = 0,
			wobbleUntil = 0,
			wobbleStep = 0,
			dpsLabel = v10,
			dpsStroke = dpsStroke,
			hits = {},
			streakAt = nil,
			lastHitAt = -1e999,
			dpsAt = -1e999,
			dpsShown = false,
			burnUntil = 0,
			burnDps = 0,
			burnTimer = 0
		}

		self.targets[k] = v11
		self.enemies.views[k] = v11
	end
end

function Range:damage(state, p: number, flag: boolean)
	if p <= 0 then
		return
	end

	local time = self.time

	if state.shrinkUntil and time < state.shrinkUntil then
		p *= 1 + state.shrinkBonus
	end

	if time - state.lastHitAt > 3 then
		state.streakAt = time
		table.clear(state.hits)
	end

	state.lastHitAt = time
	table.insert(state.hits, { time, p })

	if flag then
		self.effects:damageNumber(state.x, state.y + state.look.hitY, p)

		if self.crosshair then
			self.crosshair:hit(false)
		end

		state.wobbleUntil = time + 0.2

		if not state.wobbling then
			state.wobbling = true
			state.wobbleStep = 0
			state.wobbleAt = time
		end
	end
end

function Range:updateWobble(state, p: number)
	if not state.wobbling or p < state.wobbleAt then
		return
	end

	state.wobbleAt = p + 0.07
	state.wobbleStep += 1

	if p < state.wobbleUntil then
		state.look.pose(v[(state.wobbleStep - 1) % #v + 1])
		state.settleStep = 0
	else
		state.settleStep = (state.settleStep or 0) + 1
		local v10 = v2[state.settleStep]
		state.look.pose(v10)

		if v10 == "rest" then
			state.wobbling = false
		end
	end
end

function Range:ignite(state, p: number, p2: number)
	local v10 = self.time < state.burnUntil

	if not v10 then
		state.burnTimer = 0.25
	end

	state.burnUntil = math.max(state.burnUntil, self.time + p2)
	state.burnDps = math.max(not v10 and 0 or state.burnDps, p)
	self.burning[state] = true
end

function Range:updateTargets(p: number)
	local time = self.time

	for k in self.burning do
		if k.burnUntil <= time then
			self.burning[k] = nil
			k.burnDps = 0
		else
			k.burnTimer -= p

			if k.burnTimer <= 0 then
				k.burnTimer += 0.25
				self:damage(k, k.burnDps * 0.25, false)
			end
		end
	end

	for _, target in self.targets do
		self:updateWobble(target, time)
		self:updateDps(target, time)
	end
end

function Range:updateDps(state, dpsAt: number)
	local v10 = dpsAt - state.lastHitAt

	if v10 > 4.5 then
		if state.dpsShown then
			state.dpsShown = false
			state.dpsLabel.TextTransparency = 1
			state.dpsStroke.Transparency = 1
		end
	elseif v10 > 3 then
		local textTransparency = math.round((v10 - 3) / 1.5 * 4) / 4
		state.dpsLabel.TextTransparency = textTransparency
		state.dpsStroke.Transparency = textTransparency * 0.8 + 0.2
	else
		if dpsAt - state.dpsAt < 0.25 then
			return
		end

		state.dpsAt = dpsAt
		local hits = state.hits
		local v11 = 1
		local total = 0

		while v11 <= #hits do
			if dpsAt - hits[v11][1] > 3 then
				table.remove(hits, v11)
			else
				total += hits[v11][2]
				v11 += 1
			end
		end

		local v12 = math.clamp(dpsAt - (state.streakAt or dpsAt), 1, 3)
		state.dpsLabel.Text = `{math.round(total / v12)} DPS`
		state.dpsLabel.TextTransparency = 0
		state.dpsStroke.Transparency = 0.2
		state.dpsShown = true
	end
end

function Range:onHit(state, state2, p: number, p2: number)
	local gun = state.gun

	if gun.blastRadius then
		if not state.done then
			state.done = true
			self:explode(
				state,
				p,
				p2,
				gun.blastRadius,
				state.damage,
				gun.blastLook or "grenade",
				gun.blastSound or "Explosion"
			)
		end
	else
		if not state.mine then
			return
		end

		self:damage(state2, state.damage, true)

		if gun.shards and not state.done then
			state.done = true
			self:shatterAt(state, state2.x, state2.y, state2)
		end

		if gun.burnDps then
			self:ignite(state2, gun.burnDps, gun.burnTime)
		end

		if gun.skip and not state.skipped then
			state.skipped = true
			self:skipFrom(state, p, p2)
		end

		if gun.chains then
			self:chain(state, state2)
		end

		if gun.shrink then
			state2.shrinkUntil = self.time + gun.shrinkTime
			state2.shrinkBonus = gun.shrink.bonus
		end

		self:landNail(state, p, p2)
	end
end

function Range:landNail(state, p: number, p2: number)
	local spike = state.gun.spike

	if not spike or not state.mine or state.nailed then
		return
	end

	state.nailed = true

	if #self.nails >= 16 then
		table.remove(self.nails, 1)
	end

	table.insert(self.nails, {
		x = p,
		y = p2,
		untilTime = self.time + state.gun.spikeTime,
		damage = state.damage * spike.share,
		radius = spike.radius,
		gap = spike.gap
	})
end

function Range:updateNails(p: number)
	local nails = self.nails

	if #nails == 0 then
		return
	end

	local time = self.time
	local v10 = 1

	while v10 <= #nails do
		if nails[v10].untilTime <= time then
			table.remove(nails, v10)
		else
			v10 += 1
		end
	end

	self.nailTimer -= p

	if self.nailTimer > 0 then
		return
	end

	self.nailTimer += 0.1

	for _, nail in nails do
		for _, target in self.targets do
			local v11 = target.x - nail.x
			local v12 = target.y - nail.y
			local v13 = nail.radius + target.radius

			if not (v11 * v11 + v12 * v12 <= v13 * v13 and (target.nailAt or 0) <= time) then
				continue
			end

			target.nailAt = time + nail.gap
			self:damage(target, nail.damage, false)
		end
	end
end

function Range:onEnd(state, p: number, p2: number, p3: string?)
	local gun = state.gun

	if state.done or not (gun.blastRadius or gun.burstRadius) then
		if gun.shards and not state.done then
			state.done = true
			self:shatterAt(state, p, p2)
		else
			if p3 == "range" and state.edge then
				self.effects:sparks(p, p2 - state.lift, 0, color, 2)
			end

			self:landNail(state, p, p2)
		end
	else
		state.done = true

		if gun.blastRadius then
			self:explode(
				state,
				p,
				p2,
				gun.blastRadius,
				state.damage,
				gun.blastLook or "grenade",
				gun.blastSound or "Explosion"
			)
			return
		end

		local v10 = gun.burstDamage * state.damage / gun.damage
		self:explode(state, p, p2, gun.burstRadius, v10, gun.burstLook or "soul", gun.burstSound or "SkullBurst")
	end
end

function Range:skipFrom(data, p: number, p2: number)
	local skip = data.gun.skip
	local v10 = data.damage / data.gun.damage
	local v11 = math.cos(data.angle)
	local v12 = math.sin(data.angle)
	local v13 = 0

	for i = 1, skip.count do
		local v14 = p + v11 * skip.step * i
		local v15 = p2 + v12 * skip.step * i

		if distanceToEdge(v14, v15, data.angle) <= 0 then
			break
		end

		task.delay(skip.gap * i, function()
			for _, target in self.targets do
				local v16 = target.x - v14
				local v17 = target.y - v15
				local v18 = skip.radius + target.radius

				if v16 * v16 + v17 * v17 <= v18 * v18 then
					self:damage(target, skip.damage * v10, true)
				end
			end
		end)
		v13 = i
	end

	if v13 > 0 then
		self.winterGuns:onSkip({
			s = self.slot,
			x = p,
			y = p2,
			a = math.deg(data.angle),
			n = v13,
			step = skip.step,
			gap = skip.gap
		})
	end
end

function Range:shatterAt(data, p: number, p2: number, skipView)
	local gun = data.gun
	local v10 = math.floor(gun.shards + 0.5)
	local v11 = gun.shatterCone >= 360
	local v12 = data.damage / gun.damage
	local iceShard = Guns.iceShard
	self.winterGuns:shatterBurst(p, p2 - data.lift)

	for i = 1, v10 do
		local v13

		if v11 then
			v13 = (i - 1) / v10
		else
			v13 = not (v10 > 1) and 0 or (i - 1) / (v10 - 1) - 0.5
		end

		local angle = data.angle + math.rad(v13 * gun.shatterCone)
		local v14 = math.min(gun.shatterRange, distanceToEdge(p, p2, angle))
		local v15 = {
			gun = iceShard,
			damage = gun.shardDamage * v12,
			lift = data.lift,
			mine = data.mine,
			angle = angle,
			edge = v14 < gun.shatterRange,
			skipView = skipView
		}

		self.bullets:spawn(p, p2 - data.lift, angle, iceShard, nil, v14, nil, nil, data.lift, self.slot, v15)
	end
end

function Range:explode(p, p2: number, p3: number, radius: number, p4: number, look: string, sound: string)
	self.zoneId += 1
	local zoneId = self.zoneId
	self.hazards:onZone({
		id = zoneId,
		x = p2,
		y = p3,
		radius = radius,
		delay = 0,
		quick = true,
		color = p.gun.color,
		look = look,
		sound = sound
	})

	self.hazards:onZoneEnd({ id = zoneId, triggered = true })

	if not p.mine then
		return
	end

	for _, target in self.targets do
		local v10 = target.x - p2
		local v11 = target.y - p3
		local v12 = radius + target.radius

		if v10 * v10 + v11 * v11 <= v12 * v12 then
			self:damage(target, p4, true)
		end
	end
end

function Range:chain(p, p2)
	local gun = p.gun
	local v10 = { [p2] = true }
	local v11 = { p2.x, p2.y - 14 }
	local damage = p.damage
	local v12 = p2

	for _ = 1, gun.chains do
		damage *= gun.chainFalloff
		local v13 = gun.chainRange * gun.chainRange
		local v14 = nil

		for _, target in self.targets do
			if v10[target] then
				continue
			end

			local v15 = target.x - v12.x
			local v16 = target.y - v12.y
			local v17 = v15 * v15 + v16 * v16

			if not (v17 <= v13) then
				continue
			end

			v14 = target
			v13 = v17
		end

		if not v14 then
			break
		end

		v10[v14] = true
		table.insert(v11, v14.x)
		table.insert(v11, v14.y - 14)
		self:damage(v14, damage, true)
		v12 = v14
	end

	if #v11 >= 4 then
		self.effects:arc(v11)
		Sounds.play("Laser", self:volumeAt(p2.x, p2.y) * 0.5, 1.5)
	end
end

function Range:currentGun()
	local profile = self.lobby.profile
	local v10 = self.tryGun
	local v11

	if v10 then
		v11 = 0
	else
		v10 = profile.loadout and profile.loadout[self.gunSlot] or Guns.defaults[self.gunSlot]
		v11 = profile.levels and profile.levels[v10] or 0
	end

	local v12 = Guns.byId[v10] or Guns.byId[Guns.defaults[self.gunSlot]] or Guns.list[1]
	return v12, table.find(Guns.list, v12) or 1, v11
end

function Range:selectSlot(gunSlot: number)
	if self.tryGun or gunSlot == self.gunSlot then
		return
	end

	self.gunSlot = gunSlot
	self.fireTimer = math.max(self.fireTimer, 0)
	Sounds.play("UIClick", 0.8, 1.1)
	self:refreshHud()
end

function Range:nextSlot()
	self:selectSlot(self.gunSlot % 4 + 1)
end

function Range:onTry(p)
	local v10 = Guns.byId[p.gun or ""]

	if not v10 then
		return
	end

	self.tryGun = v10.id

	if not self.active then
		self.aim = Plaza.range.entry.aim
	end

	self:refreshHud()
end

function Range:apply(p: number, p2: number, value: number?, value2: number?)
	if p == self.slot then
		return
	end

	local v10 = self.others[p]

	if bit32.band(p2, Snapshot.LobbyFlag.Range) == 0 then
		if v10 then
			self.others[p] = nil
			self.lobby.avatars:setArmed(p, nil)
		end
	else
		if not v10 then
			v10 = { timer = 0, spin = 0, dualSide = false }
			self.others[p] = v10
		end

		v10.gun = Guns.list[value2 or 1] or Guns.list[1]
		v10.aim = value or 3.141592653589793
		v10.firing = bit32.band(p2, Snapshot.LobbyFlag.Firing) ~= 0
		v10.seenAt = self.time
		self.lobby.avatars:setArmed(p, value2 or 1, v10.aim)
	end
end

function Range:clientState()
	if not self.active then
		return nil, false, nil
	end

	local _, v10 = self:currentGun()
	return self.aim, self.firing, v10
end

function Range:enter()
	self.active = true
	self.aim = Plaza.range.entry.aim
	self.fireTimer = 0
	self.spin = 0
	local lobby = self.lobby
	lobby.emotes:close()
	lobby.hud.emote.Visible = false
	lobby.hud:setHintsHidden(true)
	lobby.firstSteps:setRangeHidden(true)
	lobby.controls:setCombat(true, lobby.hud.root)

	if not self.crosshair then
		self.crosshair = Crosshair.new()
	end

	self:buildHud()
	self.hud.Visible = true
	self:refreshHud()
	local _, v10 = self:currentGun()
	lobby.avatars:setArmed(self.slot, v10, self.aim)
	Sounds.play("UIOpen", 0.6, 1.2)
end

function Range:leave()
	self:stopFlameLoop(false)
	self.active = false
	self.firing = false
	self.tryGun = nil
	local lobby = self.lobby
	lobby.hud.emote.Visible = true
	lobby.hud:setHintsHidden(false)
	lobby.firstSteps:setRangeHidden(false)
	lobby.controls:setCombat(false, lobby.hud.root)

	if self.crosshair then
		self.crosshair:update(0, false)
	end

	if self.hud then
		self.hud.Visible = false
	end

	if self.reticle then
		self.reticle.Visible = false
	end

	lobby.avatars:setArmed(self.slot, nil)
	self.cast = Guns.newCast()
	self.winterGuns:castGlow(self.slot, nil, nil, 0, 0, 0)
end

function Range.cameraFocus(data)
	local cameraBlend = data.cameraBlend

	if cameraBlend <= 0 then
		return 0, 0, 0
	end

	local camera = Plaza.range.camera
	local me = data.lobby.me
	local view = data.lobby.view
	local visibleSize, v10 = view:getVisibleSize()
	local scale = data.hudScale and data.hudScale.Scale or 1
	local hudSize = data.hudSize or v7
	local v11 = (Kit.topBarBottom() + 6 * scale) / view.scale
	local v12 = (LobbyHud.BOTTOM_SPACE + hudSize.bottomGap + hudSize.tile + 16 + 6) * scale / view.scale
	local v13

	if camera.bottom - camera.top <= v10 - v11 - v12 then
		v13 = (camera.top + camera.bottom) / 2 + (v12 - v11) / 2
	else
		v13 = camera.top + v10 / 2
	end

	local v14 = keepInView(camera.x, me.x - 80, me.x + 80, visibleSize / 2, visibleSize / 2) -- inferred equivalent call
	local v15 = keepInView(v13, me.y - 110, me.y + 30, v10 / 2 - v11, v10 / 2 - v12) -- inferred equivalent call
	return cameraBlend * cameraBlend * (3 - 2 * cameraBlend), v14, v15
end

function Range:update(p: number)
	self.time = self.lobby.time

	if self.flameLoopOn and self.time > (self.flameLoopUntil or 0) then
		self:stopFlameLoop(true)
	end

	local cameraBlend = self.cameraBlend
	local v10

	if self.active then
		v10 = p
	else
		v10 = -p
	end

	self.cameraBlend = math.clamp(cameraBlend + v10 * 4, 0, 1)
	local me = self.lobby.me
	local v11 = not me.seated

	if v11 then
		local x = me.x
		local y = me.y
		local range = Plaza.range
		local area = range.area
		v11 = range.enabled

		if v11 then
			if area.minX <= x and x <= area.maxX and area.minY <= y then
				v11 = y <= area.maxY
			else
				v11 = false
			end
		end
	end

	if v11 and not self.active then
		self:enter()
	elseif not v11 and self.active then
		self:leave()
	end

	if self.active then
		self:updateMe(p, me)
	end

	self:updateOthers(p)
	self:updateFlames(p)
	local localPlayer = self.beamHost.localPlayer
	local aim = self.aim
	local spin = self.spin
	localPlayer.aim = aim
	localPlayer.spin = spin
	self.beams:update(p)
	self.winterGuns:update(p)
	self:updateTargets(p)
	self:updateNails(p)
	self.bullets:update(p)
	self.hazards:update(p)
	self.effects:update(p)

	if self.fx then
		self.fx:update(p)
	end

	if self.active then
		self.crosshair:update(p, self.crosshairShow, self.crosshairAt)
	end
end

function Range:updateMe(p: number, state)
	local lobby = self.lobby
	local controls = lobby.controls
	local currentGun, v10 = self:currentGun()
	local muzzleHeight = currentGun.muzzleHeight or Player.muzzleHeight
	local v11 = lobby:getOpenMenu() ~= nil
	local aim, v12, v13 = controls:getAim(self.view:worldToScreen(state.x, state.y + muzzleHeight))
	local firing = v12 and not v11
	local v14 = nil
	self.reach = nil

	if firing and controls:isAssisted() then
		if currentGun.aimBurst and not v13 then
			local cluster, v15 = AimAssist.cluster(self, state.x, state.y, currentGun.range, currentGun.burstRadius)

			if cluster then
				local v16 = cluster - state.x
				local v17 = v15 - state.y
				aim = math.atan2(v17, v16)
				self.reach = math.sqrt(v16 * v16 + v17 * v17)
			end
		elseif v13 and aim then
			v14 = AimAssist.snap(self, state.x, state.y, aim, currentGun)
		elseif not v13 then
			v14 = AimAssist.autoTarget(self.assist, self, state.x, state.y, currentGun)
		end

		if v14 then
			aim = AimAssist.angleTo(v14, state.x, state.y, currentGun)

			if currentGun.aimBurst then
				local v15 = v14.x - state.x
				local v16 = v14.y - state.y
				self.reach = math.sqrt(v15 * v15 + v16 * v16)
			end
		end
	elseif firing and currentGun.aimBurst then
		local mouseLocation = UserInputService:GetMouseLocation()
		local screenToWorld, v15 = self.view:screenToWorld(mouseLocation.X, mouseLocation.Y)
		local v16 = screenToWorld - state.x
		local v17 = v15 - (state.y + muzzleHeight)
		self.reach = math.sqrt(v16 * v16 + v17 * v17)
	end

	self:showReticle(v14)

	if aim then
		self.aim = aim
	end

	state.facing = math.cos(self.aim) >= 0 and 1 or -1
	self.firing = firing
	lobby.avatars:setArmed(self.slot, v10, self.aim)

	local crosshairAt = nil
	local crosshairShow = not (v11 or controls.usingTouch)

	if InputMode.isGamepad() then
		local screenStick = InputMode.screenStick(Enum.KeyCode.Thumbstick2)
		crosshairShow = crosshairShow and v13 and not Gamepad.isFocused()

		if crosshairShow then
			crosshairAt = self.view:worldToScreen(state.x, state.y + muzzleHeight) + screenStick.Unit * 170
		end
	end

	self.crosshairShow = crosshairShow
	self.crosshairAt = crosshairAt

	local v15 = Guns.at(currentGun, self.tryGun and 0 or (lobby.profile.levels or {})[currentGun.id] or 0)
	local spinGun = if currentGun.spinUp then v15 else currentGun

	if self.spinGun ~= spinGun then
		if not self.spinGun or self.spinGun.id ~= spinGun.id then
			self.spin = 0
		end

		self.spinGun = spinGun
	end

	self.spin = Guns.spinAfter(spinGun, self.spin, firing, p)

	local v16 = Guns.castStep(currentGun, self.cast, firing, p, currentGun.id)
	self.winterGuns:castGlow(self.slot, currentGun, self.cast, state.x, state.y, self.aim)
	self.fireTimer -= p

	if firing and v16 then
		while self.fireTimer <= 0 do
			self:shoot(currentGun, v15)
			self.fireTimer += Guns.fireInterval(spinGun, self.spin)
		end
	else
		self.fireTimer = math.max(self.fireTimer, 0)
	end
end

function Range:showReticle(data)
	local reticle = self.reticle

	if data then
		if not reticle then
			reticle = Kit.icon("uiFire", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(40, 40),
				ImageColor3 = Color3.fromRGB(255, 80, 70),
				ImageTransparency = 0.15,
				Parent = self.view.layers.Effects
			})

			self.reticle = reticle
		end

		reticle.Visible = true
		local v10 = self.pixel and PixelBodies[data.typeId]

		local x = data.x
		local v11

		if v10 then
			v11 = data.y + (v10.top + v10.bottom) / 2
		else
			v11 = data.y - data.radius * 0.5
		end

		reticle.Position = UDim2.fromScale(x, v11)
	elseif reticle and reticle.Visible then
		reticle.Visible = false
	end
end

function Range:shoot(data, gun)
	local me = self.lobby.me
	local slot = self.slot

	if data.returning and self.bullets:countReturning(slot) >= data.maxFlying then
		return
	end

	local v10 = self.tryGun and 0 or (self.lobby.profile.levels or {})[data.id] or 0
	local damageAt = Guns.damageAt(data, v10)

	if not data.upgrades then
		gun = data
	end

	if data.bigEvery then
		if self.swingGun ~= data.id then
			self.swingGun = data.id
			self.swings = 0
		end

		self.swings += 1

		if self.swings % data.bigEvery == 0 then
			gun = Guns.bigSwing(gun)
			damageAt *= data.bigDamage
			data = gun
		end
	end

	local v11 = GunFeel.of(data)
	self.crosshair:kick(v11.kick)
	local v12 = math.clamp((v11.kick - 7) / 13, 0, 1)

	if v12 > 0 then
		Haptics.play("shot", v12)
	end

	local aim = self.aim
	local muzzle = data.muzzle or Player.muzzleDistance
	local muzzleHeight = data.muzzleHeight or Player.muzzleHeight
	local v13 = me.x + math.cos(aim) * muzzle
	local v14 = me.y + muzzleHeight + math.sin(aim) * muzzle

	if data.dual then
		self.dualSide = not self.dualSide

		if self.dualSide then
			v13 -= (math.cos(aim) >= 0 and 1 or -1) * Guns.dualOffset
		end
	end

	local avatars = self.lobby.avatars

	if data.flame then
		self:sprayFlame(gun, me.x, me.y, v13, v14 - muzzleHeight, aim, damageAt, true)
		self:flameShot(slot, gun, v13, v14)
		avatars:kick(slot, v11.kick, data.interval)
	elseif data.beam then
		self:fireBeam(gun, me.x, me.y, aim, damageAt)
		self.beams:hold(slot, gun)
		avatars:kick(slot, v11.kick, data.interval)
	else
		local v15

		if data.aimBurst and self.reach then
			v15 = math.max(30, self.reach - muzzle)
		end

		local pellets = data.pellets

		for i = 1, pellets do
			local v16

			if pellets > 1 then
				v16 = aim + ((i - 1) / (pellets - 1) - 0.5) * math.rad(data.spread)
			else
				v16 = aim
			end

			local angle = v16 + (math.random() - 0.5) * math.rad(data.jitter)

			local v17 = distanceToEdge(v13, v14 - muzzleHeight, angle)
			local v18 = math.min(v15 or 1e999, v17)
			local v19 = {
				gun = gun,
				damage = damageAt,
				lift = -muzzleHeight,
				mine = true,
				angle = angle,
				edge = v18 < (v15 or gun.range)
			}

			local bullets = self.bullets

			if not (v18 < 1e999) then
				v18 = nil
			end

			bullets:spawn(v13, v14, angle, gun, nil, v18, me.x, me.y, -muzzleHeight, slot, v19)
		end

		avatars:kick(slot, v11.kick, data.interval, data.dual and (self.dualSide and "L" or "R") or nil, data.gesture)
		local v16

		if data.gesture then
			v16 = self.effects:release(v13, v14, aim, data.gesture)
		else
			v16 = self.effects:muzzleFlash(v13, v14, aim, v11.flash.size, false, v11.flash.color, data)
		end

		self.effects:followFlash(v16, slot, me.x, me.y)

		if v11.casing ~= false then
			self.effects:casing(me.x + math.cos(aim) * 8, v14, aim, data)
		end

		if data.gesture == nil and Recoil.isHeavy(v11.kick, data.interval or 1) then
			self.lobby:cameraKick(aim, data.interval)
		end

		local sound = v11.sound
		local v17

		if data.spinUp then
			v17 = sound.pitch * (0.82 + 0.3 * self.spin)
		else
			v17 = sound.pitch
		end

		local now = os.clock()
		local v18 = v17 * GunMotion.risePitch(self, sound.rise, now)
		Sounds.play(sound.shot, 1, v18)
		GunMotion.soundLayers(self, sound, now)
	end
end

function Range:sprayFlame(data, p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7)
	if not p7 then
		return
	end

	local v10 = math.rad(data.coneAngle / 2)

	for _, target in self.targets do
		local v11 = target.x - p3
		local v12 = target.y - p4
		local v13 = math.sqrt(v11 * v11 + v12 * v12)

		if data.range + target.radius < v13 then
			continue
		end

		local v14 = not (v13 > 1e-6) and 3.141592653589793 or math.atan2(target.radius, v13)
		local v15 = math.abs((math.atan2(v12, v11) - p5 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793)

		if not (pointBlank(target.x, target.y, target.radius, p, p2, p3, p4, Player.pointBlankPad) or v15 <= v10 + v14) then
			continue
		end

		self:damage(target, p6, false)
		self:ignite(target, data.burnDps, data.burnTime)
	end
end

function Range:fireBeam(data, p: number, p2: number, p3: number, p4: number)
	local beam = data.beam
	local v10 = math.clamp(self.spin or 0, 0, 1)
	local v11 = p4 * (beam.from + (1 - beam.from) * v10)
	local v12 = beam.width + (beam.widthMax - beam.width) * v10
	local v13 = math.cos(p3)
	local v14 = math.sin(p3)
	local v15 = math.min((data.muzzle or Player.muzzleDistance) + data.range, distanceToEdge(p, p2, p3))
	local v16 = {}

	for _, target in self.targets do
		local v17 = target.x - p
		local v18 = target.y - p2
		local along = v17 * v13 + v18 * v14
		local v19 = math.abs(v17 * v14 - v18 * v13)

		if -target.radius <= along and along <= v15 + target.radius and v19 <= v12 + target.radius then
			table.insert(v16, { view = target, along = along })
		end
	end

	table.sort(v16, function(a, b): boolean
		return a.along < b.along
	end)

	for k, v17 in v16 do
		if (beam.hits or #v16) < k then
			break
		end

		self:damage(v17.view, v11, k == 1)
	end
end

function Range:flameShot(p: number, p2, p3: number, p4: number)
	local v10 = self.flames[p]

	if v10 and v10.def ~= p2 then
		v10.jet.root:Destroy()
		v10 = nil
	end

	if not v10 then
		v10 = StructureViews.handJet(self, p2)
		self.flames[p] = v10
	end

	v10.untilTime = self.time + StructureViews.HAND_FLAME_HOLD

	local volumeAt = self:volumeAt(p3, p4)

	if Sounds.has("FlameLoop") then
		if not self.flameLoopOn then
			self.flameLoopOn = true
			Sounds.play("FlameIgnite", volumeAt)
		end

		self.flameLoopUntil = self.time + 0.18
		self.flameLoopVolume = volumeAt
		Sounds.loop("range", "FlameLoop", volumeAt)
	elseif (self.flameSoundAt or -1e999) + 0.9 <= self.time then
		self.flameSoundAt = self.time
		Sounds.play("FlameJet", volumeAt)
	end
end

function Range:updateFlames(p: number)
	local avatars = self.lobby.avatars

	for k, flame in self.flames do
		local v10 = k == self.slot
		local view = avatars.views[k]

		if v10 or view and view.ready then
			if v10 and not self.active then
				flame.untilTime = 0
			end

			if not (self.time >= flame.untilTime) or flame.jet.visible then
				local x = if v10 then self.lobby.me.x else view.x
				local y = if v10 then self.lobby.me.y else view.y
				local other = self.others[k]
				local v11

				if v10 then
					v11 = self.aim
				else
					v11 = view.aim or other and other.aim or 0
				end

				StructureViews.drawHandJet(flame, x, y, v11, self.time, p)
			end
		else
			flame.jet.root:Destroy()
			self.flames[k] = nil
		end
	end
end

function Range:stopFlameLoop(flag: boolean)
	if not self.flameLoopOn then
		return
	end

	self.flameLoopOn = false
	Sounds.stopLoop("range", 0.15)

	if flag then
		Sounds.play("FlameOut", self.flameLoopVolume or 1)
	end
end

function Range:updateOthers(p: number)
	local views = self.lobby.avatars.views

	for k, other in self.others do
		local view = views[k]

		if view and not (self.time - other.seenAt > 0.5) then
			local gun = other.gun
			other.spin = Guns.spinAfter(gun, other.spin, other.firing, p)

			if other.firing and view.ready then
				other.timer -= p

				if other.timer <= 0 then
					other.timer = math.max(Guns.fireInterval(gun, other.spin), 0.06)
					self:shootOther(k, view, gun, other)
				end
			else
				other.timer = math.max(other.timer, 0)
			end
		else
			self.others[k] = nil

			if view then
				self.lobby.avatars:setArmed(k, nil)
			end
		end
	end
end

function Range:shootOther(p: number, data, data2, state)
	local aim = data.aim or state.aim
	local muzzle = data2.muzzle or Player.muzzleDistance
	local muzzleHeight = data2.muzzleHeight or Player.muzzleHeight
	local v10 = data.x + math.cos(aim) * muzzle
	local v11 = data.y + muzzleHeight + math.sin(aim) * muzzle

	if data2.dual then
		state.dualSide = not state.dualSide

		if state.dualSide then
			v10 -= (math.cos(aim) >= 0 and 1 or -1) * Guns.dualOffset
		end
	end

	local volumeAt = self:volumeAt(data.x, data.y)
	local v12 = GunFeel.of(data2)

	if data2.flame then
		self:flameShot(p, data2, v10, v11)
		self.lobby.avatars:kick(p, v12.kick, data2.interval)
	elseif data2.beam then
		self.beams:hold(p, data2)
		self.lobby.avatars:kick(p, v12.kick, data2.interval)
	else
		for i = 1, data2.pellets do
			local v13

			if data2.pellets > 1 then
				v13 = aim + ((i - 1) / (data2.pellets - 1) - 0.5) * math.rad(data2.spread)
			else
				v13 = aim
			end

			local angle = v13 + (math.random() - 0.5) * math.rad(data2.jitter)
			local v14 = distanceToEdge(v10, v11 - muzzleHeight, angle)
			local v15 = {
				gun = data2,
				damage = 0,
				lift = -muzzleHeight,
				mine = false,
				angle = angle,
				edge = true
			}
			self.bullets:spawn(v10, v11, angle, data2, nil, v14, data.x, data.y, -muzzleHeight, p, v15)
		end

		self.lobby.avatars:kick(p, v12.kick, data2.interval, nil, data2.gesture)
		local v13

		if data2.gesture then
			v13 = self.effects:release(v10, v11, aim, data2.gesture)
		else
			v13 = self.effects:muzzleFlash(v10, v11, aim, v12.flash.size, false, v12.flash.color, data2)
		end

		self.effects:followFlash(v13, p, data.x, data.y)
		Sounds.play(v12.sound.shot, volumeAt * 0.7, v12.sound.pitch)
	end
end

function Range:buildHud()
	if self.hud then
		return
	end

	local root = self.lobby.hud.root
	self.hudScale = root:FindFirstChildOfClass("UIScale")
	local hudSize

	if Kit.isTouch() then
		hudSize = v8
	else
		hudSize = v7
	end

	self.hudSize = hudSize
	local panel = Kit.panel({
		Name = "RangeBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -(LobbyHud.BOTTOM_SPACE + hudSize.bottomGap)),
		Size = UDim2.fromOffset(0, hudSize.tile + 16),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = false,
		Parent = root
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		Parent = panel
	})

	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, hudSize.gap * 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = panel
	})

	local parent = Create("Frame", {
		Size = UDim2.fromOffset(0, hudSize.tile),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = panel
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, hudSize.hit and 0 or hudSize.gap),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local function holder(p: number, layoutOrder: number, callback)
		local parent2 = Create("Frame", {
			Size = UDim2.fromOffset(p + (not hudSize.hit and 0 or hudSize.gap), hudSize.tile),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			Parent = parent
		})

		if hudSize.hit and callback then
			Create("TextButton", {
				Name = "Hit",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1, 0, 0, hudSize.hit),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 0,
				Parent = parent2
			}).Activated:Connect(function()
				Sounds.play("UIClick")
				callback()
			end)
		end

		return parent2
	end

	self.tiles = {}

	for i = 1, 4 do
		local function select()
			self:selectSlot(i)
		end
		local v10 = holder(hudSize.tile, i, select)
		local button = Kit.button({
			Name = "Gun" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(hudSize.tile, hudSize.tile),
			Kind = "secondary",
			IconSize = hudSize.icon,
			Text = "",
			OnClick = select,
			Parent = v10
		})

		Kit.keyBadge(tostring(i), {
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.fromOffset(20, 20),
			TextSize = 13,
			ZIndex = 20,
			Parent = button.root
		})

		button.holder = v10
		self.tiles[i] = button
	end

	local v10 = hudSize.tile * 3 + hudSize.gap * 2
	local v11 = holder(v10, 5, nil)
	v11.Visible = false
	self.tryTile = Kit.button({
		Name = "TryGun",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v10, hudSize.tile),
		Kind = "info",
		IconSize = hudSize.icon,
		TextSize = 20,
		Text = "",
		Parent = v11
	})

	self.tryTile.holder = v11

	Kit.keyBadge(
		nil,
		{ Size = UDim2.fromOffset(28, 28), LayoutOrder = 6, Parent = parent },
		InputMode.PAD.nextGun,
		true
	)
	self.hud = panel
end

function Range:refreshHud()
	if not self.hud then
		return
	end

	local visible = self.tryGun ~= nil
	local profile = self.lobby.profile

	for k, tile in self.tiles do
		local v10 = profile.loadout and profile.loadout[k] or Guns.defaults[k]
		local v11 = Guns.byId[v10]
		tile.holder.Visible = not visible
		tile.setIcon(v11 and v11.icon)
		tile.setKind(k == self.gunSlot and "primary" or "secondary")
	end

	self.tryTile.holder.Visible = visible

	if visible then
		local v10 = Guns.byId[self.tryGun]
		self.tryTile.setIcon(v10.icon)
		self.tryTile.setText(`Try: {v10.name}`)
	end

	self:placeHud(visible)
end

function Range:placeHud(flag: boolean)
	local v10

	if Kit.isTouch() then
		local controls = self.lobby.controls
		local scale = self.hudScale and self.hudScale.Scale or 1
		local v11 = self.lobby.view.hudGui.AbsoluteSize.X / scale
		local hudSize = self.hudSize or v7
		local v12 = flag and 3 or 4
		local v13 = 16 + hudSize.tile * v12 + hudSize.gap * (v12 - 1) + (not hudSize.hit and 0 or hudSize.gap)
		local v14 = controls:fireSlot()
		local v15 = v14.right
		local liftAboveRow = self.lobby.hud:liftAboveRow(v14.right, v14.bottom, v14.size)
		local v16 = liftAboveRow ~= v14.bottom

		if v16 then
			v15 = math.clamp(v11 / 2 - v13 / 2 - 12 - v14.size, 16, v14.right)
		end

		controls:placeFire(v15, liftAboveRow, v16)
		local v17 = v11 - v15 - v14.size
		v10 = -math.max(0, v11 / 2 + v13 / 2 + 12 - v17)
	else
		v10 = 0
	end

	self.hud.Position = UDim2.new(0.5, v10, 1, -(LobbyHud.BOTTOM_SPACE + (self.hudSize or v7).bottomGap))
end

function Range:onPadPress(p): boolean
	if not self.active or self.lobby:getOpenMenu() or p ~= InputMode.PAD.nextGun then
		return false
	end

	self:nextSlot()
	return true
end

function Range:destroy()
	self:stopFlameLoop(false)

	for _, flame in self.flames do
		flame.jet.root:Destroy()
	end

	table.clear(self.flames)
	self.beams:destroy()

	if self.crosshair then
		self.crosshair:destroy()
		self.crosshair = nil
	end
end

return Range