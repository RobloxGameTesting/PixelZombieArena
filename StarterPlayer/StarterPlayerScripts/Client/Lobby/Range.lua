local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local PixelBodies = require(ReplicatedStorage.Shared.Defs.PixelBodies)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local Waves = require(ReplicatedStorage.Shared.Defs.Waves)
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
local SheetWarm = require(script.Parent.Parent.Pixel.SheetWarm)
local AimAssist = require(script.Parent.Parent.Match.AimAssist)
local Bullets = require(script.Parent.Parent.Match.Bullets)
local Crosshair = require(script.Parent.Parent.Match.Crosshair)
local FrostViews = require(script.Parent.Parent.Match.FrostViews)
local HazardViews = require(script.Parent.Parent.Match.HazardViews)
local StructureViews = require(script.Parent.Parent.Match.StructureViews)
local BeamViews = require(script.Parent.Parent.Match.BeamViews)
local WinterGunViews = require(script.Parent.Parent.Match.WinterGunViews)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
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

local v7 = { "camp_SmallDummy", "camp_Dummy" }
local v8 = { "camp_TrainingDummy", "camp_Dummy" }
local v9 = { w = 16, h = 5, dx = 2, top = -3 }
local color = Color3.fromRGB(18, 15, 28)

local v10 = Enemies.Walker.maxHp * Waves.hpScale(30)

local color2 = Color3.fromRGB(120, 180, 255)
local color3 = Color3.fromRGB(176, 220, 255)
local v11 = { "frostbreaker", "mastery_cryo" }
local color4 = Color3.fromRGB(200, 196, 180)

local ButtonL1 = Enum.KeyCode.ButtonL1

local v12 = {
	tile = 64,
	gap = 6,
	icon = 48,
	bottomGap = 10,
	hit = nil
}
local v13 = {
	tile = 84,
	gap = 24,
	icon = 62,
	bottomGap = 20,
	hit = 108
}
local v14 = {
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
	local v15 = p2 - p4
	local v16 = p + p3

	if v16 < v15 then
		return (v15 + v16) / 2
	end

	return (math.clamp(value, v15, v16))
end

local function distanceToEdge(p: number, p2: number, p3: number)
	local area = Plaza.range.area
	local v15 = math.cos(p3)
	local v16 = math.sin(p3)
	local minValue = 1e999

	if v15 > 1e-6 then
		minValue = math.min(minValue, (area.maxX - p) / v15)
	elseif v15 < -1e-6 then
		minValue = math.min(minValue, (area.minX - p) / v15)
	end

	if v16 > 1e-6 then
		minValue = math.min(minValue, (area.maxY - p2) / v16)
	elseif v16 < -1e-6 then
		minValue = math.min(minValue, (area.minY - p2) / v16)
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
	object.tryOwned = false
	object.returnTo = nil
	object.waiting = nil
	object.perkLeft = Reforge.budget.personBurst
	object.perkAt = 0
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
	object.fires = {}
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

	object.frost = FrostViews.new(object)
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

		local v15 = v14[input.KeyCode]

		if v15 then
			object:selectSlot(v15)
		end
	end))

	return object
end

function Range:volumeAt(p: number, p2: number)
	local v15 = p - self.view.cameraX
	local v16 = p2 - self.view.cameraY
	return (math.clamp(1 - math.sqrt(v15 * v15 + v16 * v16) / 900, 0, 1))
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
	function targetQueries.isCharmed(): boolean
		return false
	end

	function targetQueries.findNear(_, p: number, p2: number, p3: number, list)
		table.clear(list)
		local count = 0

		for _, target in targets do
			local v15 = target.x - p
			local v16 = target.y - p2
			local v17 = p3 + target.radius

			if not (v15 * v15 + v16 * v16 <= v17 * v17) then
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

			local v15 = target.x - p
			local v16 = target.y - p2
			local v17 = p3 + target.radius

			if v15 * v15 + v16 * v16 <= v17 * v17 then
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

function Range:makeDummy(data)
	local players = self.view.layers.Players
	local v15 = math.floor(data.y / 4) + 1000
	local pixel = self.lobby.plaza.pixel

	if pixel then
		local v16 = if data.small then v7 else v8
		local v17 = if pixel:get(v16[1]) then v16[1] else v16[2]
		local v18 = pixel:get(v17)

		if v18 then
			if data.small then
				self:smallShadow(pixel, data)
			end

			local place = pixel:place(players, v17, data.x, data.y, v15)
			local v19 = pixel:get(v17 .. "_flash")
			local v20

			if v19 then
				v20 = pixel:place(players, v17 .. "_flash", data.x, data.y, v15)
			else
				v20 = nil
			end

			if v20 then
				v20.label.ImageTransparency = 1
			end

			local function draw(p: number, p2: number) -- 2 equivalent calls inferred from this helper
				pixel.sprites:apply(place, v18, p, false, 1, p2, 0)

				if v20 then
					pixel.sprites:apply(v20, v19, p, false, 1, p2, 0)
				end
			end
			local count = #v18.frames
			local _, top = pixel:at(v17, 0, 0)
			local hit = v18.points and v18.points.hit
			local hitY

			if hit then
				hitY = select(2, pixel:at(v17, hit[1], hit[2]))
			else
				hitY = top * 0.55
			end

			local v21 = "rest"
			return {
				top = top,
				hitY = hitY,
				tint = function(color5: Color3?, value: number?)
					if v20 then
						v20.label.ImageTransparency = not color5 and 1 or 1 - (value or 1)
						v20.label.ImageColor3 = color5 or Color3.new(1, 1, 1)
					end
				end,
				pose = function(p: string)
					if p == v21 then
						return
					end

					v21 = p

					if count >= 3 then
						local v22 = v3[p]
						draw(count < v22 and (p == "backSmall" and 2 or 3) or v22, 0) -- inferred equivalent call
					else
						draw(1, v4[p]) -- inferred equivalent call
					end
				end
			}
		end
	end

	local group = Shapes.group(players, data.x, data.y, v15)
	local v16 = data.small and 64 or 80
	CampArt.dummy(group, v16)
	return {
		top = -v16,
		hitY = -v16 * 0.55,
		tint = function() end,
		pose = function(p: string)
			group.Rotation = v5[p]
		end
	}
end

function Range:smallShadow(object, p)
	local v15 = v9
	local unit = object.unit
	local smallDummyShadow = PixelUi.ellipse(self.view.layers.Marks, v15.w, v15.h, color, color, unit, 1, 0.6, 0.6)

	smallDummyShadow.Name = "SmallDummyShadow"
	smallDummyShadow.Position = UDim2.fromScale(
		object:gridX(p.x) + (v15.dx - v15.w / 2) * unit,
		object:gridY(p.y) + v15.top * unit
	)
end

function Range:createTargets()
	local text = self.view.layers.Text

	for k, target in Plaza.range.targets do
		local def = Enemies[target.typeId] or v6
		local dummy = self:makeDummy(target)

		local v15 = Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(target.x, target.y + dummy.top - 6),
			Size = UDim2.fromOffset(120, 20),
			BackgroundTransparency = 1,
			FontFace = Style.font.display,
			Text = "",
			TextSize = target.small and 14 or 17,
			TextColor3 = Color3.fromRGB(255, 220, 90),
			TextTransparency = 1,
			ZIndex = 7,
			Parent = text
		})

		local dpsStroke = Create("UIStroke", {
			Color = Color3.fromRGB(34, 24, 30),
			Thickness = 1.5,
			Transparency = 1,
			Parent = v15
		})

		local v16 = {
			id = k,
			typeId = target.typeId,
			small = target.small == true,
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
			dpsLabel = v15,
			dpsStroke = dpsStroke,
			hits = {},
			streakAt = nil,
			lastHitAt = -1e999,
			directAt = -1e999,
			dpsAt = -1e999,
			dpsShown = false,
			burnUntil = 0,
			burnDps = 0,
			burnTimer = 0,
			chill = 0,
			chillReady = 0,
			iceUntil = 0,
			zapUntil = 0,
			zapReady = 0,
			tinted = nil
		}

		self.targets[k] = v16
		self.enemies.views[k] = v16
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

	if flag then
		state.directAt = time
	elseif state.small and time - state.directAt > 3 then
		return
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

		self:wobble(state)
	end
end

function Range:wobble(p)
	local time = self.time
	p.wobbleUntil = time + 0.2

	if not p.wobbling then
		p.wobbling = true
		p.wobbleStep = 0
		p.settleStep = 0
		p.wobbleAt = time
	end
end

function Range:updateWobble(state, p: number)
	if not state.wobbling or p < state.wobbleAt or p < state.iceUntil then
		return
	end

	state.wobbleAt = p + 0.07
	state.wobbleStep += 1

	if p < state.wobbleUntil then
		state.look.pose(v[(state.wobbleStep - 1) % #v + 1])
		state.settleStep = 0
	else
		state.settleStep = (state.settleStep or 0) + 1
		local v15 = v2[state.settleStep] or "rest"
		state.look.pose(v15)

		if v15 == "rest" then
			state.wobbling = false
		end
	end
end

function Range:ignite(state, p: number, p2: number)
	local v15 = self.time < state.burnUntil

	if not v15 then
		state.burnTimer = 0.25
	end

	state.burnUntil = math.max(state.burnUntil, self.time + p2)
	state.burnDps = math.max(not v15 and 0 or state.burnDps, p)
	self.burning[state] = true
end

function Range:perkFire(p, p2: number, p3: number)
	if not p.fire then
		p.fire = 0
		p.fireTimer = 0.25
		self.fires[p] = true
	end

	p.fire += p2
	p.fireUntil = self.time + p3
end

function Range:perkHit(data, p, p2: number)
	if data.burn and math.random() < data.burn.chance then
		self:perkFire(p, p2 * data.burn.share, data.burn.time)
	end

	if data.chill then
		self:perkChill(data.chill, p, p2)
	end

	if data.shock and math.random() < data.shock.chance then
		self:perkShock(data.shock, p, p2)
	end
end

function Range:perkChill(data, state, p: number)
	local time = self.time
	local v15 = state.chill + p / v10

	if v15 < data.need or time < state.chillReady then
		state.chill = math.min(v15, 1)
		return
	end

	state.chill = 0
	state.chillReady = time + data.gap
	state.iceUntil = time + data.time

	if self.fx then
		self.fx:play("fx_ice_shell", state.x, state.y, { life = data.time, z = 3, see = 0.25 })
	end

	self:frostFlake(state.x, state.y - 24, 46)
	self:frostFlake(state.x, state.y - 10, 46)
end

function Range:frostFlake(p: number, p2: number, p3: number)
	local v15 = math.random() * 3.141592653589793 * 2
	self.frost:snowFlake(p, p2, math.cos(v15) * p3, math.sin(v15) * p3 * 0.6 - 18, 0.45 + math.random() * 0.3)
end

function Range:perkShock(data, data2, p: number)
	local v15 = {}

	for _, target in self.targets do
		if target == data2 then
			continue
		end

		local v16 = target.x - data2.x
		local v17 = target.y - data2.y
		local distance = v16 * v16 + v17 * v17

		if distance <= (data.range + target.radius) ^ 2 then
			table.insert(v15, { view = target, distance = distance })
		end
	end

	if #v15 == 0 then
		return
	end

	local time = self.time
	local budget = Reforge.budget
	self.perkLeft = math.min(budget.personBurst, self.perkLeft + math.max(0, time - self.perkAt) * budget.person)
	self.perkAt = time

	if self.perkLeft < 1 then
		return
	end

	self.perkLeft -= 1
	table.sort(v15, function(a, b): boolean
		return a.distance < b.distance
	end)

	for i = 1, math.min(data.targets, #v15) do
		local view = v15[i].view
		self:damage(view, p * data.share, false)
		self:wobble(view)

		if view.zapReady <= time then
			local zapUntil = time + 0.1
			local zapReady = time + 0.55
			view.zapUntil = zapUntil
			view.zapReady = zapReady
		end

		self.effects:arc({
			data2.x,
			data2.y + data2.look.hitY,
			view.x,
			view.y + view.look.hitY
		}, "fx_arc", Reforge.byId.Shock.color, 4, 30, true)
	end

	Sounds.play("TeslaZap", self:volumeAt(data2.x, data2.y) * 0.5)
end

function Range:updateTint(state, p: number)
	local tinted = nil
	local v15 = nil

	if p < state.zapUntil then
		tinted = color2
		v15 = 0.75
	elseif p < state.iceUntil then
		tinted = color3
		v15 = 0.6
	end

	if tinted ~= state.tinted then
		state.tinted = tinted
		state.look.tint(tinted, v15)
	end
end

function Range:updateTargets(p: number)
	local time = self.time

	for k in self.fires do
		local v15 = k.fireUntil - time

		if v15 <= 0 then
			k.fire = nil
			self.fires[k] = nil
		else
			k.fireTimer -= p

			if k.fireTimer <= 0 then
				k.fireTimer += 0.25
				local v16 = k.fire * math.min(1, 0.25 / v15)
				k.fire -= v16
				self:damage(k, v16, false)
			end
		end
	end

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
		self:updateTint(target, time)
		self:updateDps(target, time)
	end
end

function Range:updateDps(state, dpsAt: number)
	local v15 = dpsAt - state.lastHitAt

	if v15 > 4.5 then
		if state.dpsShown then
			state.dpsShown = false
			state.dpsLabel.TextTransparency = 1
			state.dpsStroke.Transparency = 1
		end
	elseif v15 > 3 then
		local textTransparency = math.round((v15 - 3) / 1.5 * 4) / 4
		state.dpsLabel.TextTransparency = textTransparency
		state.dpsStroke.Transparency = textTransparency * 0.8 + 0.2
	else
		if dpsAt - state.dpsAt < 0.25 then
			return
		end

		state.dpsAt = dpsAt
		local hits = state.hits
		local v16 = 1
		local total = 0

		while v16 <= #hits do
			if dpsAt - hits[v16][1] > 3 then
				table.remove(hits, v16)
			else
				total += hits[v16][2]
				v16 += 1
			end
		end

		local v17 = math.clamp(dpsAt - (state.streakAt or dpsAt), 1, 3)
		state.dpsLabel.Text = `{math.round(total / v17)} DPS`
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

		local perk = state.perk
		local damage = state.damage

		if perk and perk.pierce then
			state.hits = (state.hits or 0) + 1

			if state.hits > gun.pierce + 1 - perk.pierce then
				damage *= perk.pierceShare
			end
		end

		if perk and perk.crit and math.random() < perk.crit then
			damage *= 2
		end

		self:damage(state2, damage, true)

		if perk and perk.hits then
			self:perkHit(perk, state2, damage)
		end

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
	local v15 = 1

	while v15 <= #nails do
		if nails[v15].untilTime <= time then
			table.remove(nails, v15)
		else
			v15 += 1
		end
	end

	self.nailTimer -= p

	if self.nailTimer > 0 then
		return
	end

	self.nailTimer += 0.1

	for _, nail in nails do
		for _, target in self.targets do
			local v16 = target.x - nail.x
			local v17 = target.y - nail.y
			local v18 = nail.radius + target.radius

			if not (v16 * v16 + v17 * v17 <= v18 * v18 and (target.nailAt or 0) <= time) then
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
				self.effects:sparks(p, p2 - state.lift, 0, color4, 2)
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

		local v15 = gun.burstDamage * state.damage / gun.damage
		self:explode(state, p, p2, gun.burstRadius, v15, gun.burstLook or "soul", gun.burstSound or "SkullBurst")
	end
end

function Range:skipFrom(data, p: number, p2: number)
	local skip = data.gun.skip
	local v15 = data.damage / data.gun.damage
	local v16 = math.cos(data.angle)
	local v17 = math.sin(data.angle)
	local v18 = 0

	for i = 1, skip.count do
		local v19 = p + v16 * skip.step * i
		local v20 = p2 + v17 * skip.step * i

		if distanceToEdge(v19, v20, data.angle) <= 0 then
			break
		end

		task.delay(skip.gap * i, function()
			for _, target in self.targets do
				local v21 = target.x - v19
				local v22 = target.y - v20
				local v23 = skip.radius + target.radius

				if not (v21 * v21 + v22 * v22 <= v23 * v23) then
					continue
				end

				self:damage(target, skip.damage * v15, true)

				if data.perk and data.perk.chill then
					self:perkChill(data.perk.chill, target, skip.damage * v15)
				end
			end
		end)
		v18 = i
	end

	if v18 > 0 then
		self.winterGuns:onSkip({
			s = self.slot,
			x = p,
			y = p2,
			a = math.deg(data.angle),
			n = v18,
			step = skip.step,
			gap = skip.gap
		})
	end
end

function Range:shatterAt(data, p: number, p2: number, skipView)
	local gun = data.gun
	local v15 = math.floor(gun.shards + 0.5)
	local v16 = gun.shatterCone >= 360
	local v17 = data.damage / gun.damage
	local iceShard = Guns.iceShard
	self.winterGuns:shatterBurst(p, p2 - data.lift)

	for i = 1, v15 do
		local v18

		if v16 then
			v18 = (i - 1) / v15
		else
			v18 = not (v15 > 1) and 0 or (i - 1) / (v15 - 1) - 0.5
		end

		local angle = data.angle + math.rad(v18 * gun.shatterCone)
		local v19 = math.min(gun.shatterRange, distanceToEdge(p, p2, angle))
		local v20 = {
			gun = iceShard,
			damage = gun.shardDamage * v17,
			lift = data.lift,
			mine = data.mine,
			angle = angle,
			edge = v19 < gun.shatterRange,
			skipView = skipView,
			perk = data.perk and data.perk.chill and { chill = data.perk.chill, hits = true } or nil
		}

		self.bullets:spawn(p, p2 - data.lift, angle, iceShard, nil, v19, nil, nil, data.lift, self.slot, v20)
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
		local v15 = target.x - p2
		local v16 = target.y - p3
		local v17 = radius + target.radius

		if v15 * v15 + v16 * v16 <= v17 * v17 then
			self:damage(target, p4, true)
		end
	end
end

function Range:chain(p, p2)
	local gun = p.gun
	local v15 = { [p2] = true }
	local v16 = { p2.x, p2.y - 14 }
	local damage = p.damage
	local v17 = p2

	for _ = 1, gun.chains do
		damage *= gun.chainFalloff
		local v18 = gun.chainRange * gun.chainRange
		local v19 = nil

		for _, target in self.targets do
			if v15[target] then
				continue
			end

			local v20 = target.x - v17.x
			local v21 = target.y - v17.y
			local v22 = v20 * v20 + v21 * v21

			if not (v22 <= v18) then
				continue
			end

			v19 = target
			v18 = v22
		end

		if not v19 then
			break
		end

		v15[v19] = true
		table.insert(v16, v19.x)
		table.insert(v16, v19.y - 14)
		self:damage(v19, damage, true)
		v17 = v19
	end

	if #v16 >= 4 then
		self.effects:arc(v16)
		Sounds.play("Laser", self:volumeAt(p2.x, p2.y) * 0.5, 1.5)
	end
end

function Range:levelOf(p)
	if self.tryGun and not self.tryOwned then
		return 0
	end

	return (self.lobby.profile.levels or {})[p.id] or 0
end

function Range:currentGun()
	local profile = self.lobby.profile
	local tryGun = self.tryGun or profile.loadout and profile.loadout[self.gunSlot] or Guns.defaults[self.gunSlot]
	local v15 = Guns.byId[tryGun] or Guns.byId[Guns.defaults[self.gunSlot]] or Guns.list[1]
	return v15, table.find(Guns.list, v15) or 1, self:levelOf(v15)
end

function Range:perkOf(p)
	local reforge = self.lobby.profile.reforge

	if not (reforge and reforge.guns) then
		return nil
	end

	local gun = reforge.guns[p.id]

	if gun and not (self:levelOf(p) < Reforge.needLevel) then
		return Reforge.combine(p, gun.traits)
	end

	return nil
end

function Range:selectSlot(gunSlot: number)
	if self.tryGun or gunSlot == self.gunSlot then
		return
	end

	self.gunSlot = gunSlot
	self.fireTimer = math.max(self.fireTimer, 0)
	Sounds.play("UIClick", 0.8, 1.1)
	self:warmIce()
	self:refreshHud()
end

function Range:nextSlot()
	self:selectSlot(self.gunSlot % 4 + 1)
end

function Range:expectTry(gun: string, back)
	self.waiting = { gun = gun, back = back }
end

function Range:onTry(p)
	local v15 = Guns.byId[p.gun or ""]

	if not v15 then
		return
	end

	local profile = self.lobby.profile
	local waiting = self.waiting
	self.waiting = nil
	local tryOwned

	if waiting == nil then
		tryOwned = false
	else
		tryOwned = waiting.gun == v15.id
	end

	local returnTo

	if tryOwned then
		returnTo = waiting.back
	end

	self.returnTo = returnTo

	if tryOwned then
		if profile.weapons == nil then
			tryOwned = false
		else
			tryOwned = profile.weapons[v15.id] == true
		end
	end

	self.tryOwned = tryOwned
	local index

	if self.tryOwned and profile.loadout then
		index = table.find(profile.loadout, v15.id)
	end

	if index then
		self.tryGun = nil
		self.gunSlot = index
	else
		self.tryGun = v15.id
	end

	if not self.active then
		self.aim = Plaza.range.entry.aim
	end

	self:warmIce()
	self:refreshHud()
end

function Range:onProfile()
	if self.active then
		self:warmIce()
		self:refreshHud()
	end
end

function Range:goBack()
	local returnTo = self.returnTo

	if returnTo then
		self.lobby:openMenu(returnTo.menu, returnTo.id)
	end
end

function Range:warmIce()
	local perk = self:perkOf((self:currentGun()))

	if perk and perk.chill then
		for _, v15 in v11 do
			SheetWarm.keep(v15)
		end
	end
end

function Range:apply(p: number, p2: number, value: number?, value2: number?)
	if p == self.slot then
		return
	end

	local v15 = self.others[p]

	if bit32.band(p2, Snapshot.LobbyFlag.Range) == 0 then
		if v15 then
			self.others[p] = nil
			self.lobby.avatars:setArmed(p, nil)
		end
	else
		if not v15 then
			v15 = { timer = 0, spin = 0, dualSide = false }
			self.others[p] = v15
		end

		v15.gun = Guns.list[value2 or 1] or Guns.list[1]
		v15.aim = value or 3.141592653589793
		v15.firing = bit32.band(p2, Snapshot.LobbyFlag.Firing) ~= 0
		v15.seenAt = self.time
		self.lobby.avatars:setArmed(p, value2 or 1, v15.aim)
	end
end

function Range:clientState()
	if not self.active then
		return nil, false, nil
	end

	local _, v15 = self:currentGun()
	return self.aim, self.firing, v15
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
	self:warmIce()
	self:refreshHud()
	local _, v15 = self:currentGun()
	lobby.avatars:setArmed(self.slot, v15, self.aim)
	Sounds.play("UIOpen", 0.6, 1.2)
end

function Range:leave()
	self:stopFlameLoop(false)
	self.active = false
	self.firing = false
	self.tryGun = nil
	self.tryOwned = false
	self.returnTo = nil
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
		self.backButton.root.Visible = false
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
	local visibleSize, v15 = view:getVisibleSize()
	local scale = data.hudScale and data.hudScale.Scale or 1
	local hudSize = data.hudSize or v12
	local v16 = (Kit.topBarBottom() + 6 * scale) / view.scale
	local v17 = (LobbyHud.BOTTOM_SPACE + hudSize.bottomGap + hudSize.tile + 16 + 6) * scale / view.scale
	local v18

	if camera.bottom - camera.top <= v15 - v16 - v17 then
		v18 = (camera.top + camera.bottom) / 2 + (v17 - v16) / 2
	else
		v18 = camera.top + v15 / 2
	end

	local v19 = keepInView(camera.x, me.x - 80, me.x + 80, visibleSize / 2, visibleSize / 2) -- inferred equivalent call
	local v20 = keepInView(v18, me.y - 110, me.y + 30, v15 / 2 - v16, v15 / 2 - v17) -- inferred equivalent call
	return cameraBlend * cameraBlend * (3 - 2 * cameraBlend), v19, v20
end

function Range:update(p: number)
	self.time = self.lobby.time

	if self.flameLoopOn and self.time > (self.flameLoopUntil or 0) then
		self:stopFlameLoop(true)
	end

	local cameraBlend = self.cameraBlend
	local v15

	if self.active then
		v15 = p
	else
		v15 = -p
	end

	self.cameraBlend = math.clamp(cameraBlend + v15 * 4, 0, 1)
	local me = self.lobby.me
	local v16 = not me.seated

	if v16 then
		local x = me.x
		local y = me.y
		local range = Plaza.range
		local area = range.area
		v16 = range.enabled

		if v16 then
			if area.minX <= x and x <= area.maxX and area.minY <= y then
				v16 = y <= area.maxY
			else
				v16 = false
			end
		end
	end

	if v16 and not self.active then
		self:enter()
	elseif not v16 and self.active then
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

	if #self.frost.snow > 0 then
		self.frost:updateSnow(self.time, p)
	end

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
	local currentGun, v15 = self:currentGun()
	local muzzleHeight = currentGun.muzzleHeight or Player.muzzleHeight
	local v16 = lobby:getOpenMenu() ~= nil
	local aim, v17, v18 = controls:getAim(self.view:worldToScreen(state.x, state.y + muzzleHeight))
	local firing = v17 and not v16
	local v19 = nil
	self.reach = nil

	if firing and controls:isAssisted() then
		if currentGun.aimBurst and not v18 then
			local cluster, v20 = AimAssist.cluster(self, state.x, state.y, currentGun.range, currentGun.burstRadius)

			if cluster then
				local v21 = cluster - state.x
				local v22 = v20 - state.y
				aim = math.atan2(v22, v21)
				self.reach = math.sqrt(v21 * v21 + v22 * v22)
			end
		elseif v18 and aim then
			v19 = AimAssist.snap(self, state.x, state.y, aim, currentGun)
		elseif not v18 then
			v19 = AimAssist.autoTarget(self.assist, self, state.x, state.y, currentGun)
		end

		if v19 then
			aim = AimAssist.angleTo(v19, state.x, state.y, currentGun)

			if currentGun.aimBurst then
				local v20 = v19.x - state.x
				local v21 = v19.y - state.y
				self.reach = math.sqrt(v20 * v20 + v21 * v21)
			end
		end
	elseif firing and currentGun.aimBurst then
		local mouseLocation = UserInputService:GetMouseLocation()
		local screenToWorld, v20 = self.view:screenToWorld(mouseLocation.X, mouseLocation.Y)
		local v21 = screenToWorld - state.x
		local v22 = v20 - (state.y + muzzleHeight)
		self.reach = math.sqrt(v21 * v21 + v22 * v22)
	end

	self:showReticle(v19)

	if aim then
		self.aim = aim
	end

	state.facing = math.cos(self.aim) >= 0 and 1 or -1
	self.firing = firing
	lobby.avatars:setArmed(self.slot, v15, self.aim)

	local crosshairAt = nil
	local crosshairShow = not (v16 or controls.usingTouch)

	if InputMode.isGamepad() then
		local screenStick = InputMode.screenStick(Enum.KeyCode.Thumbstick2)
		crosshairShow = crosshairShow and v18 and not Gamepad.isFocused()

		if crosshairShow then
			crosshairAt = self.view:worldToScreen(state.x, state.y + muzzleHeight) + screenStick.Unit * 170
		end
	end

	self.crosshairShow = crosshairShow
	self.crosshairAt = crosshairAt

	local v20 = Guns.at(currentGun, self:levelOf(currentGun))
	local perk = self:perkOf(currentGun)

	if perk then
		v20 = Reforge.drawn(Guns.withRange(v20, 1 + (perk.gunRange or 0)), perk)
	end

	local spinGun = if currentGun.spinUp then v20 else currentGun

	if self.spinGun ~= spinGun then
		if not self.spinGun or self.spinGun.id ~= spinGun.id then
			self.spin = 0
		end

		self.spinGun = spinGun
	end

	self.spin = Guns.spinAfter(spinGun, self.spin, firing, p)

	local v21 = Guns.castStep(currentGun, self.cast, firing, p, currentGun.id)
	self.winterGuns:castGlow(self.slot, currentGun, self.cast, state.x, state.y, self.aim)
	self.fireTimer -= p

	if firing and v21 then
		while self.fireTimer <= 0 do
			self:shoot(currentGun, v20, perk)
			self.fireTimer += Guns.fireInterval(spinGun, self.spin) / (1 + (not (perk and perk.fireRate) and 0 or perk.fireRate))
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
		local v15 = self.pixel and PixelBodies[data.typeId]

		local x = data.x
		local v16

		if v15 then
			v16 = data.y + (v15.top + v15.bottom) / 2
		else
			v16 = data.y - data.radius * 0.5
		end

		reticle.Position = UDim2.fromScale(x, v16)
	elseif reticle and reticle.Visible then
		reticle.Visible = false
	end
end

function Range:shoot(data, data2, perk)
	local me = self.lobby.me
	local slot = self.slot

	if data.returning and self.bullets:countReturning(slot) >= data.maxFlying then
		return
	end

	local damageAt = Guns.damageAt(data, self:levelOf(data))

	if not (data.upgrades or perk) then
		data2 = data
	end

	local v15 = not (perk and perk.spread) and 1 or perk.spread

	if perk and perk.damage then
		damageAt *= perk.damage
	end

	if data.bigEvery then
		if self.swingGun ~= data.id then
			self.swingGun = data.id
			self.swings = 0
		end

		self.swings += 1

		if self.swings % data.bigEvery == 0 then
			data2 = Guns.bigSwing(data2)
			damageAt *= data.bigDamage
			data = data2
		end
	end

	local v16 = GunFeel.of(data)
	self.crosshair:kick(v16.kick)
	local v17 = math.clamp((v16.kick - 7) / 13, 0, 1)

	if v17 > 0 then
		Haptics.play("shot", v17)
	end

	local aim = self.aim
	local muzzle = data.muzzle or Player.muzzleDistance
	local muzzleHeight = data.muzzleHeight or Player.muzzleHeight
	local v18 = me.x + math.cos(aim) * muzzle
	local v19 = me.y + muzzleHeight + math.sin(aim) * muzzle

	if data.dual then
		self.dualSide = not self.dualSide

		if self.dualSide then
			v18 -= (math.cos(aim) >= 0 and 1 or -1) * Guns.dualOffset
		end
	end

	local avatars = self.lobby.avatars

	if data.flame then
		self:sprayFlame(data2, me.x, me.y, v18, v19 - muzzleHeight, aim, damageAt, true)
		self:flameShot(slot, data2, v18, v19)
		avatars:kick(slot, v16.kick, data.interval)
	elseif data.beam then
		self:fireBeam(data2, me.x, me.y, aim, damageAt)
		self.beams:hold(slot, data2)
		avatars:kick(slot, v16.kick, data.interval)
	else
		local v20

		if data.aimBurst and self.reach then
			v20 = math.max(30, self.reach - muzzle)
		end

		local pellets = data.pellets

		for i = 1, pellets do
			local v21

			if pellets > 1 then
				v21 = aim + ((i - 1) / (pellets - 1) - 0.5) * math.rad(data.spread) * v15
			else
				v21 = aim
			end

			local angle = v21 + (math.random() - 0.5) * math.rad(data.jitter) * v15

			local v22 = distanceToEdge(v18, v19 - muzzleHeight, angle)
			local v23 = math.min(v20 or 1e999, v22)
			local v24 = {
				gun = data2,
				damage = damageAt,
				lift = -muzzleHeight,
				mine = true,
				angle = angle,
				perk = perk,
				edge = v23 < (v20 or data2.range)
			}

			local bullets = self.bullets

			if not (v23 < 1e999) then
				v23 = nil
			end

			bullets:spawn(v18, v19, angle, data2, nil, v23, me.x, me.y, -muzzleHeight, slot, v24)
		end

		avatars:kick(slot, v16.kick, data.interval, data.dual and (self.dualSide and "L" or "R") or nil, data.gesture)
		local v21

		if data.gesture then
			v21 = self.effects:release(v18, v19, aim, data.gesture)
		else
			local effects = self.effects

			local size = v16.flash.size
			local v22

			if data2.element then
				v22 = data2.bulletColor
			else
				v22 = v16.flash.color
			end

			if not data2.element then
				data2 = data
			end

			v21 = effects:muzzleFlash(v18, v19, aim, size, false, v22, data2)
		end

		self.effects:followFlash(v21, slot, me.x, me.y)

		if v16.casing ~= false then
			self.effects:casing(me.x + math.cos(aim) * 8, v19, aim, data)
		end

		if data.gesture == nil and Recoil.isHeavy(v16.kick, data.interval or 1) then
			self.lobby:cameraKick(aim, data.interval)
		end

		local sound = v16.sound
		local v22

		if data.spinUp then
			v22 = sound.pitch * (0.82 + 0.3 * self.spin)
		else
			v22 = sound.pitch
		end

		local now = os.clock()
		local v23 = v22 * GunMotion.risePitch(self, sound.rise, now)
		Sounds.play(sound.shot, 1, v23)
		GunMotion.soundLayers(self, sound, now)
	end
end

function Range:sprayFlame(data, p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7)
	if not p7 then
		return
	end

	local v15 = math.rad(data.coneAngle / 2)

	for _, target in self.targets do
		local v16 = target.x - p3
		local v17 = target.y - p4
		local v18 = math.sqrt(v16 * v16 + v17 * v17)

		if data.range + target.radius < v18 then
			continue
		end

		local v19 = not (v18 > 1e-6) and 3.141592653589793 or math.atan2(target.radius, v18)
		local v20 = math.abs((math.atan2(v17, v16) - p5 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793)

		if not (pointBlank(target.x, target.y, target.radius, p, p2, p3, p4, Player.pointBlankPad) or v20 <= v15 + v19) then
			continue
		end

		local perk = self:perkOf(Guns.byId[data.id])
		local v21

		if perk and perk.crit and math.random() < perk.crit then
			v21 = p6 * 2
		else
			v21 = p6
		end

		self:damage(target, v21, false)
		self:ignite(target, data.burnDps, data.burnTime)
	end
end

function Range:fireBeam(data, p: number, p2: number, p3: number, p4: number)
	local beam = data.beam
	local v15 = math.clamp(self.spin or 0, 0, 1)
	local v16 = p4 * (beam.from + (1 - beam.from) * v15)
	local v17 = beam.width + (beam.widthMax - beam.width) * v15
	local v18 = math.cos(p3)
	local v19 = math.sin(p3)
	local v20 = math.min((data.muzzle or Player.muzzleDistance) + data.range, distanceToEdge(p, p2, p3))
	local v21 = {}

	for _, target in self.targets do
		local v22 = target.x - p
		local v23 = target.y - p2
		local along = v22 * v18 + v23 * v19
		local v24 = math.abs(v22 * v19 - v23 * v18)

		if -target.radius <= along and along <= v20 + target.radius and v24 <= v17 + target.radius then
			table.insert(v21, { view = target, along = along })
		end
	end

	table.sort(v21, function(a, b): boolean
		return a.along < b.along
	end)

	for k, v22 in v21 do
		if (beam.hits or #v21) < k then
			break
		end

		self:damage(v22.view, v16, k == 1)
		local perk = self:perkOf(Guns.byId[data.id])

		if perk and perk.chill then
			self:perkChill(perk.chill, v22.view, v16)
		elseif perk and perk.hits then
			local view = v22.view

			if not view.perkBeamAt then
				local time = self.time
				view.perkBeam = 0
				view.perkBeamAt = time
			end

			view.perkBeam += v16

			if self.time - view.perkBeamAt >= Reforge.beamEvery then
				local perkBeam = view.perkBeam
				local time = self.time
				view.perkBeam = 0
				view.perkBeamAt = time
				self:perkHit(perk, view, perkBeam)
			end
		end
	end
end

function Range:flameShot(p: number, p2, p3: number, p4: number)
	local v15 = self.flames[p]

	if v15 and v15.def ~= p2 then
		v15.jet.root:Destroy()
		v15 = nil
	end

	if not v15 then
		v15 = StructureViews.handJet(self, p2)
		self.flames[p] = v15
	end

	v15.untilTime = self.time + StructureViews.HAND_FLAME_HOLD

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
		local v15 = k == self.slot
		local view = avatars.views[k]

		if v15 or view and view.ready then
			if v15 and not self.active then
				flame.untilTime = 0
			end

			if not (self.time >= flame.untilTime) or flame.jet.visible then
				local x = if v15 then self.lobby.me.x else view.x
				local y = if v15 then self.lobby.me.y else view.y
				local other = self.others[k]
				local v16

				if v15 then
					v16 = self.aim
				else
					v16 = view.aim or other and other.aim or 0
				end

				StructureViews.drawHandJet(flame, x, y, v16, self.time, p)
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
	local v15 = data.x + math.cos(aim) * muzzle
	local v16 = data.y + muzzleHeight + math.sin(aim) * muzzle

	if data2.dual then
		state.dualSide = not state.dualSide

		if state.dualSide then
			v15 -= (math.cos(aim) >= 0 and 1 or -1) * Guns.dualOffset
		end
	end

	local volumeAt = self:volumeAt(data.x, data.y)
	local v17 = GunFeel.of(data2)

	if data2.flame then
		self:flameShot(p, data2, v15, v16)
		self.lobby.avatars:kick(p, v17.kick, data2.interval)
	elseif data2.beam then
		self.beams:hold(p, data2)
		self.lobby.avatars:kick(p, v17.kick, data2.interval)
	else
		for i = 1, data2.pellets do
			local v18

			if data2.pellets > 1 then
				v18 = aim + ((i - 1) / (data2.pellets - 1) - 0.5) * math.rad(data2.spread)
			else
				v18 = aim
			end

			local angle = v18 + (math.random() - 0.5) * math.rad(data2.jitter)
			local v19 = distanceToEdge(v15, v16 - muzzleHeight, angle)
			local v20 = {
				gun = data2,
				damage = 0,
				lift = -muzzleHeight,
				mine = false,
				angle = angle,
				edge = true
			}
			self.bullets:spawn(v15, v16, angle, data2, nil, v19, data.x, data.y, -muzzleHeight, p, v20)
		end

		self.lobby.avatars:kick(p, v17.kick, data2.interval, nil, data2.gesture)
		local v18

		if data2.gesture then
			v18 = self.effects:release(v15, v16, aim, data2.gesture)
		else
			local effects = self.effects

			local size = v17.flash.size
			local v19

			if data2.element then
				v19 = data2.bulletColor
			else
				v19 = v17.flash.color
			end

			v18 = effects:muzzleFlash(v15, v16, aim, size, false, v19, data2)
		end

		self.effects:followFlash(v18, p, data.x, data.y)
		Sounds.play(v17.sound.shot, volumeAt * 0.7, v17.sound.pitch)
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
		hudSize = v13
	else
		hudSize = v12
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
		local v15 = holder(hudSize.tile, i, select)
		local button = Kit.button({
			Name = "Gun" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(hudSize.tile, hudSize.tile),
			Kind = "secondary",
			IconSize = hudSize.icon,
			Text = "",
			OnClick = select,
			Parent = v15
		})

		Kit.keyBadge(tostring(i), {
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.fromOffset(20, 20),
			TextSize = 13,
			ZIndex = 20,
			Parent = button.root
		})

		button.holder = v15
		self.tiles[i] = button
	end

	local v15 = hudSize.tile * 3 + hudSize.gap * 2
	local v16 = holder(v15, 5, nil)
	v16.Visible = false
	self.tryTile = Kit.button({
		Name = "TryGun",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v15, hudSize.tile),
		Kind = "info",
		IconSize = hudSize.icon,
		TextSize = 20,
		Text = "",
		Parent = v16
	})

	self.tryTile.holder = v16

	Kit.keyBadge(
		nil,
		{ Size = UDim2.fromOffset(28, 28), LayoutOrder = 6, Parent = parent },
		InputMode.PAD.nextGun,
		true
	)

	self.backButton = Kit.button({
		Name = "RangeBack",
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(hudSize.hit and 172 or 230, hudSize.tile),
		Kind = "secondary",
		Text = hudSize.hit and "Back to\nUpgrades" or "Back to Upgrades",
		TextSize = hudSize.hit and 28 or 20,
		Visible = false,
		OnClick = function()
			self:goBack()
		end,
		Parent = root
	})

	Kit.keyBadge(nil, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -3, 0, 3),
		Size = UDim2.fromOffset(26, 26),
		ZIndex = 20,
		Parent = self.backButton.root
	}, ButtonL1, true)

	self.hud = panel
end

function Range:refreshHud()
	if not self.hud then
		return
	end

	local visible = self.tryGun ~= nil
	local profile = self.lobby.profile

	for k, tile in self.tiles do
		local v15 = profile.loadout and profile.loadout[k] or Guns.defaults[k]
		local v16 = Guns.byId[v15]
		tile.holder.Visible = not visible
		tile.setIcon(v16 and v16.icon)
		tile.setKind(k == self.gunSlot and "primary" or "secondary")
	end

	self.tryTile.holder.Visible = visible

	if visible then
		local v15 = Guns.byId[self.tryGun]
		self.tryTile.setIcon(v15.icon)
		local level = self:levelOf(v15)
		local setText = self.tryTile.setText
		local v16

		if self.tryOwned then
			if level > 0 then
				v16 = `{v15.name} +{level}`
			else
				v16 = v15.name
			end
		else
			v16 = `Try: {v15.name}`
		end

		setText(v16)
	end

	self.backButton.root.Visible = self.active and self.returnTo ~= nil
	self:placeHud(visible)
end

function Range:placeHud(flag: boolean)
	local hudSize = self.hudSize or v12
	local v15 = flag and 3 or 4
	local v16 = 16 + hudSize.tile * v15 + hudSize.gap * (v15 - 1) + (not hudSize.hit and 0 or hudSize.gap)
	local v17

	if Kit.isTouch() then
		local controls = self.lobby.controls
		local scale = self.hudScale and self.hudScale.Scale or 1
		local v18 = self.lobby.view.hudGui.AbsoluteSize.X / scale
		local v19 = controls:fireSlot()
		local v20 = v19.right
		local liftAboveRow = self.lobby.hud:liftAboveRow(v19.right, v19.bottom, v19.size)
		local v21 = liftAboveRow ~= v19.bottom

		if v21 then
			v20 = math.clamp(v18 / 2 - v16 / 2 - 12 - v19.size, 16, v19.right)
		end

		controls:placeFire(v20, liftAboveRow, v21)
		local v22 = v18 - v20 - v19.size
		v17 = -math.max(0, v18 / 2 + v16 / 2 + 12 - v22)
	else
		v17 = 0
	end

	local v18 = -(LobbyHud.BOTTOM_SPACE + hudSize.bottomGap)
	self.hud.Position = UDim2.new(0.5, v17, 1, v18)
	self.backButton.root.Position = UDim2.new(0.5, v17 - v16 / 2 - 10, 1, v18 - 8)
end

function Range:onPadPress(p): boolean
	if not self.active or self.lobby:getOpenMenu() then
		return false
	end

	if p == InputMode.PAD.nextGun then
		self:nextSlot()
		return true
	end

	if p ~= ButtonL1 or not self.returnTo then
		return false
	end

	self:goBack()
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