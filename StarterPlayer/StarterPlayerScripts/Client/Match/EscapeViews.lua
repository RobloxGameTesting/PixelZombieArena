local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Create = require(script.Parent.Parent.UI.Create)
local Fx = require(script.Parent.Parent.Fx)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Pool = require(script.Parent.Parent.Util.Pool)
local Shapes = require(script.Parent.Parent.Shapes)
local Sounds = require(script.Parent.Parent.Sounds)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local SheetWarm = require(script.Parent.Parent.Pixel.SheetWarm)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Tutorial = require(script.Parent.Tutorial)

local overseer = Raid.overseer

local _ = {
	count = 30,
	time = 2.6,
	curve = 0.65,
	spreadX = 640,
	spreadY = 360,
	finale = 0.25
}
local color = Color3.fromRGB(255, 160, 70)
local _ = { landed = 12, fly = 24 }
local v = { 0.85, 0.6, 0.35 }

local _ = { faint = 0.85, bright = 0.7 }

local color2 = Color3.fromRGB(255, 60, 40)
local v2 = { 300, 150 }

local v3 = { 3, 0.8 }
local v4 = { 0.35, 0.9 }

local v5 = { 0.6, 0.95 }

local v6 = {
	color = Color3.fromRGB(255, 40, 30),
	length = 760,
	width = 90,
	alpha = 0.5,
	turn = 1.1,
	inset = 60,
	core = 46
}

local v7 = {
	color = Color3.fromRGB(255, 25, 20),
	alpha = { 0.04, 0.16 },
	period = 0.9,
	step = 0.02
}
local color3 = Color3.fromRGB(60, 255, 120)
local color4 = Color3.fromRGB(70, 82, 70)
local color5 = Color3.fromRGB(24, 20, 37)

local v8 = { 300, 150 }

local clone = table.clone(Guns.byId.AK47)
clone.range = overseer.escape.npc.range + 60

local hang = overseer.escape.npc.hang
local revolver = Guns.byId.Revolver
local emote = { near = -90 }

local EscapeViews = {}
EscapeViews.__index = EscapeViews

local function easeOut(p: number)
	return 1 - (1 - p) ^ 3
end

local function easeIn(p: number)
	return p * p
end

function EscapeViews.new(lab)
	local object = setmetatable({}, EscapeViews)
	object.lab = lab
	object.matchView = lab.matchView
	local overseer2 = lab.baseMap.overseer or {}
	object.landing = overseer2.landing
	object.hatchSpot = overseer2.hatch
	object.core = overseer2.core
	object.boarded = {}
	object.state = nil
	object.holders = {}
	return object
end

function EscapeViews:sprites()
	return self.lab:sprites()
end

function EscapeViews:holder(p, p2: number, p3: number, p4: number)
	local sprites = self:sprites()

	if not sprites then
		return nil
	end

	local holder = sprites:holder(p, p4)
	holder.Position = UDim2.fromScale(sprites:snap(p2), sprites:snap(p3))
	table.insert(self.holders, holder)
	return holder
end

function EscapeViews.isBoarded(data, p: number): boolean
	if data.boarded[p] == true then
		return true
	elseif data.predicted == nil then
		return false
	else
		return p == data.matchView.slot
	end
end

function EscapeViews:predictBoard(predicted: number)
	local matchView = self.matchView

	if self.predicted then
		if self.boarded[matchView.slot] then
			self.predicted = nil
		elseif predicted - self.predicted > 1.5 or matchView.me.downed then
			self.predicted = nil
			matchView.boardedAt = nil
		end
	else
		local landing = self.landing
		local localPlayer = matchView.localPlayer

		if
			self.state ~= "landed"
			or not landing
			or not localPlayer
			or matchView.boardedAt
			or matchView.jailedAt
			or matchView.me.downed
			or self.boarded[matchView.slot]
		then
			return
		end

		local radius = overseer.escape.radius
		local v9 = (localPlayer.x - landing.x) ^ 2 + (localPlayer.y - landing.y) ^ 2

		if radius * radius < v9 then
			return
		end

		self.predicted = predicted
		matchView.boardedAt = { x = landing.x, y = landing.y }
		localPlayer:setPosition(landing.x, landing.y)
		Sounds.play("Place", 0.6, 1.2)
	end
end

function EscapeViews:meltdown(flag: boolean?)
	if self.state then
		return
	end

	self.state = "meltdown"
	self.meltAt = self:now()
	SheetWarm.keep("labnpc")
	self.pulse = 0
	self.beepAt = self:now() + 3.5 + v3[1]
	self:buildBeacons()
	self.alarmOn = Sounds.loop("labEscapeSiren", Sounds.has("LabCoreAlarm") and "LabCoreAlarm" or "RaidSiren", v5[1])
	local overseer2 = self.lab.overseer

	if overseer2 then
		overseer2:setOverload(4)
	end

	local sprites = self:sprites()
	local layers = self.matchView.view.layers

	local hatchSpot = self.hatchSpot
	local mapZombieLabHatch = sprites and sprites:get("map_ZombieLab_hatch")

	local v9 = hatchSpot and mapZombieLabHatch and self:holder(layers.Structures, hatchSpot.x, hatchSpot.y, 4)

	if v9 then
		self.hatch = {
			slot = Sprites.slot(v9, 1),
			sprite = mapZombieLabHatch,
			at = self:now(),
			frame = 0
		}

		if flag then
			self.hatch.at = -1e999
		end
	end

	if self.core and sprites then
		local holder = self:holder(layers.Night, self.core.x, self.core.y - 30, 2)

		local coreGlow = holder and Glow.attach(holder, "labBoss", math.max(v2[1], v2[2]), color2)

		if coreGlow then
			coreGlow.Size = UDim2.fromOffset(v2[1], v2[2])
			self.coreGlow = coreGlow
		end
	end

	if flag then
		return
	end

	if not self.alarmOn then
		Sounds.play("MechAlarm", 0.5, 0.9)
	end

	Sounds.play("KrakenHeadRoar", 0.6, 0.7)
end

function EscapeViews:buildBeacons()
	local lab = self.lab.baseMap.labRooms and self.lab.baseMap.labRooms.Lab

	if self.beacons or not lab then
		return
	end

	local v9 = Create("Frame", {
		Name = "LabBeacons",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = self.matchView.view.layers.Night
	})

	local wash = Create("Frame", {
		Position = UDim2.fromScale(lab.left, lab.top),
		Size = UDim2.fromScale(lab.right - lab.left, lab.bottom - lab.top),
		BackgroundColor3 = v7.color,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = v9
	})

	local inset = v6.inset
	local v10 = {
		{ lab.left + inset, lab.top + inset },
		{ lab.right - inset, lab.top + inset },
		{ lab.left + inset, lab.bottom - inset },
		{ lab.right - inset, lab.bottom - inset }
	}

	if not LowEnd.reduced() then
		local midpoint = (lab.top + lab.bottom) / 2
		table.insert(v10, { lab.left + inset, midpoint })
		table.insert(v10, { lab.right - inset, midpoint })
	end

	local list = {}

	if not LowEnd.low() then
		for k, v11 in v10 do
			local v12 = Create("Frame", {
				Position = UDim2.fromScale(v11[1], v11[2]),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				ZIndex = 2,
				Parent = v9
			})

			Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(v6.length, v6.width),
				BackgroundTransparency = 1,
				Image = Fx.GLOW,
				ImageColor3 = v6.color,
				ImageTransparency = 1 - v6.alpha,
				ZIndex = 2,
				Parent = v12
			})

			Fx.glow(v9, v11[1], v11[2], v6.core, v6.core, v6.color, 0.85, 3)
			table.insert(list, {
				axis = v12,
				phase = (k - 1) * 37
			})
		end
	end

	self.beacons = {
		holder = v9,
		wash = wash,
		list = list,
		at = self:now(),
		alpha = nil
	}
end

function EscapeViews:updateBeacons(p: number)
	local beacons = self.beacons

	if not beacons then
		return
	end

	local v9 = p - beacons.at
	local v10 = v9 / v6.turn * 360

	for _, item in beacons.list do
		item.axis.Rotation = (v10 + item.phase) % 360
	end

	local v11 = math.sin(v9 / v7.period * 3.141592653589793 * 2) * 0.5 + 0.5
	local alpha = math.round((v7.alpha[1] + (v7.alpha[2] - v7.alpha[1]) * v11) / v7.step) * v7.step

	if alpha ~= beacons.alpha then
		beacons.alpha = alpha
		beacons.wash.BackgroundTransparency = 1 - alpha
	end
end

function EscapeViews:meltShare(p: number)
	if not self.meltAt then
		return 0
	end

	local time = Raid.overseer and Raid.overseer.escape and Raid.overseer.escape.time or 45
	return (math.clamp((p - self.meltAt) / time, 0, 1))
end

function EscapeViews:buildMark()
	if self.mark or self.markFrame or not self.landing then
		return
	end

	local landing = self.landing
	local sprites = self:sprites()
	self.markScale = overseer.escape.radius / 120
	local mapZombieLabLanding = sprites and sprites:get("map_ZombieLab_landing")
	local holder = self:holder(self.lab.ground, landing.x, landing.y, 3)

	if holder and mapZombieLabLanding then
		self.mark = { slot = Sprites.slot(holder, 1), sprite = mapZombieLabLanding, frame = 0 }
		sprites:apply(self.mark.slot, mapZombieLabLanding, 1, false, self.markScale, 0, 0)
		self.mark.frame = 1
		self.mark.slot.label.ImageTransparency = 0.55
	else
		self.markFrame = Shapes.circle(
			self.lab.ground,
			landing.x,
			landing.y,
			overseer.escape.radius * 2,
			overseer.escape.radius,
			color3,
			{ z = 3, transparency = 0.85 }
		)
	end

	local fxLandingRing = sprites and sprites:get("fx_landing_ring")
	local v9 = fxLandingRing and self:holder(self.lab.ground, landing.x, landing.y, 2)

	if v9 then
		self.ring = { slot = Sprites.slot(v9, 1), sprite = fxLandingRing, frame = 1 }
		sprites:apply(self.ring.slot, fxLandingRing, 1, false, self.markScale, 0, 0)
		self.ring.slot.label.ImageTransparency = 0.55
	end

	local dropViews = self.matchView.dropViews

	if dropViews and not self.arrow then
		self.arrow = dropViews:createArrow({ icon = "pin", color = color3 })
	end
end

function EscapeViews:brightenMark()
	if self.markBright then
		return
	end

	self.markBright = true

	if self.ring then
		self.ring.slot.label.ImageTransparency = 0
	end

	local landing = self.landing
	local sprites = self:sprites()
	local fxLandingBeam = sprites and sprites:get("fx_landing_beam")

	local v9 = landing
		and fxLandingBeam
		and self:holder(self.matchView.view.layers.Players, landing.x, landing.y, Shapes.depth(landing.y) - 1)

	if v9 then
		self.beam = { slot = Sprites.slot(v9, 1), sprite = fxLandingBeam, frame = 1 }
		sprites:apply(self.beam.slot, fxLandingBeam, 1, false, self.markScale or 1, 0, 0)
	end

	if landing and sprites then
		local holder = self:holder(self.lab.ground, landing.x, landing.y, 1)
		local markScale = self.markScale or 1
		local markGlow = holder and Glow.attach(holder, "labGate", math.max(v8[1], v8[2]) * markScale, color3)

		if markGlow then
			markGlow.Size = UDim2.fromOffset(v8[1] * markScale, v8[2] * markScale)
			self.markGlow = markGlow
		end
	end

	if self.mark then
		self.mark.slot.label.ImageTransparency = 0
	elseif self.markFrame then
		self.markFrame.BackgroundTransparency = 0.7
	end
end

function EscapeViews:now()
	return self.matchView.time
end

function EscapeViews:buildHeli()
	if self.heli or not self.landing then
		return
	end

	local layers = self.matchView.view.layers
	local landing = self.landing
	local sprites = self:sprites()
	local heli = { lift = 0, rotorClock = 0, rotorFrame = 0, shadowFrame = 0 }
	self.heli = heli
	self:buildMark()

	local campHeliShadow = sprites and sprites:get("camp_Heli_shadow")
	local holder = self:holder(self.lab.ground, landing.x, landing.y, 4)

	if holder and campHeliShadow then
		local slot = Sprites.slot(holder, 1)
		slot.label.ImageColor3 = color5
		heli.shadow = { slot = slot, sprite = campHeliShadow }
	end

	local campHeli = sprites and sprites:get("camp_Heli")

	if campHeli then
		local holder2 = sprites:holder(layers.Effects, 60)
		table.insert(self.holders, holder2)
		heli.body = { box = holder2, slot = Sprites.slot(holder2, 1) }
		sprites:apply(heli.body.slot, campHeli, 1, false, 1, 0, 0)
		local campHeliRotor = sprites:get("camp_Heli_rotor")
		local rotor = campHeli.points and campHeli.points.rotor

		if campHeliRotor and rotor then
			local holder3 = sprites:holder(layers.Effects, 61)
			table.insert(self.holders, holder3)
			heli.rotor = {
				box = holder3,
				slot = Sprites.slot(holder3, 1),
				sprite = campHeliRotor,
				ox = math.round(rotor[1]) - math.round(campHeli.anchor[1]),
				oy = math.round(rotor[2]) - math.round(campHeli.anchor[2])
			}
		end
	else
		local group = Shapes.group(layers.Effects, landing.x, landing.y, 60)
		Shapes.rect(group, 0, -36, 120, 50, color4, {})
		heli.group = group
	end

	self:placeHeli(0)
end

function EscapeViews:placeHeli(lift: number)
	local heli = self.heli
	local landing = self.landing
	local sprites = self:sprites()
	heli.lift = lift
	local v9 = landing.y - lift

	if heli.body then
		local udim = UDim2.fromScale(sprites:snap(landing.x), sprites:snap(v9))
		heli.body.box.Position = udim

		if heli.rotor then
			heli.rotor.box.Position = udim
		end

		local v10 = lift <= 0.5
		local layers = self.matchView.view.layers
		local parent = if v10 then layers.Players else layers.Effects

		if heli.body.box.Parent ~= parent then
			heli.body.box.Parent = parent
			heli.body.box.ZIndex = not v10 and 60 or Shapes.depth(landing.y)
		end
	elseif heli.group then
		heli.group.Position = UDim2.fromScale(landing.x, v9)
	end

	if heli.shadow then
		local v10 = math.clamp(1 - lift / 600, 0, 1)
		local v11 = #v + 1

		for k, v12 in v do
			if v12 < v10 then
				v11 = k
				break
			end
		end

		local shadowFrame = math.min(v11, #heli.shadow.sprite.frames)

		if shadowFrame ~= heli.shadowFrame then
			heli.shadowFrame = shadowFrame
			sprites:apply(heli.shadow.slot, heli.shadow.sprite, shadowFrame, false, 1)
		end

		heli.shadow.slot.label.ImageTransparency = 1 - v10 * 0.45
	end
end

function EscapeViews:startLift()
	local landing = self.landing
	local hatchSpot = self.hatchSpot

	if not landing then
		return 0
	end

	local v9

	if hatchSpot then
		v9 = hatchSpot.y - 140
	else
		v9 = landing.y - 500
	end

	return (math.max(0, landing.y - v9))
end

function EscapeViews:onHeli(data)
	self:meltdown(true)
	self:buildHeli()

	if not self.heli then
		return
	end

	local matchView = self.matchView
	local hud = matchView.hud

	if data.state == "descend" then
		self.state = "descend"
		self.move = {
			from = self:startLift(),
			to = 0,
			at = self:now(),
			time = data.time or overseer.escape.descend,
			ease = easeOut
		}
		self:placeHeli(self.move.from)
		Sounds.loop("labEscapeHeli", "HeliRotor", 0.3)
		self:brightenMark()

		if hud.setRaid then
			hud:setRaid("BOARD THE HELI!", "Get to the green circle")
		end

		if not hud.setRaid then
			hud:showBanner("THE HELI IS HERE!", color3, 3, "Get to the green circle!")
		end

		self:hangNpc()
	elseif data.state == "landed" then
		self.state = "landed"
		self:brightenMark()
		self.move = nil
		self:placeHeli(0)
		Sounds.loop("labEscapeHeli", "HeliRotor", 1)
		Sounds.play("AbomSmash", 0.4, 1.3)

		if not self:dropNpc() then
			self:spawnNpc(data.instant)
		end

		local effects = matchView.effects

		if effects and self.landing then
			for i = 1, 8 do
				local v9 = i / 8 * 3.141592653589793 * 2
				effects:puff(
					self.landing.x + math.cos(v9) * 70,
					self.landing.y + math.sin(v9) * 20,
					40,
					Color3.fromRGB(150, 150, 150),
					0.5
				)
			end
		end
	elseif data.state == "takeoff" then
		self.state = "takeoff"
		self:blowUp()
		self.move = {
			from = self.heli.lift,
			to = 900,
			at = self:now(),
			time = 2.4,
			ease = easeIn
		}
		Sounds.loop("labEscapeHeli", "HeliRotor", 1)
		local mark = self.mark

		if mark then
			self:sprites():park(mark.slot)
			self.mark = nil
		end

		if self.markFrame then
			self.markFrame.Visible = false
		end

		for _, v9 in { "ring", "beam" } do
			local v10 = self[v9]

			if not v10 then
				continue
			end

			self:sprites():park(v10.slot)
			self[v9] = nil
		end

		if self.markGlow then
			self.markGlow.Visible = false
			self.markGlow = nil
		end

		self:leaveNpc()
	end
end

function EscapeViews:onBoard(p)
	local slot = p.slot

	if not slot or self.boarded[slot] then
		return
	end

	self.boarded[slot] = true
	local matchView = self.matchView
	local v9

	if slot == matchView.slot then
		v9 = self.predicted ~= nil
	else
		v9 = false
	end

	if slot == matchView.slot then
		self.predicted = nil
	end

	if not v9 then
		Sounds.play("Place", 0.6, 1.2)
	end

	if slot == matchView.slot and self.landing then
		matchView.boardedAt = { x = self.landing.x, y = self.landing.y }
		matchView.localPlayer:setPosition(self.landing.x, self.landing.y)
	end

	local count = 0

	for _ in self.boarded do
		count += 1
	end

	if count == 1 then
		self:say("Go, go, go!")
	end

	if matchView.hud.setRaid then
		matchView.hud:setRaid("TAKING OFF!", count == 1 and "1 aboard. Get in now!" or `{count} aboard. Get in now!`)
	end
end

function EscapeViews:start(p: string?, data)
	if p ~= "Escape" then
		return
	end

	self:meltdown(true)

	if not data then
		return
	end

	if data.state == "descend" then
		self:onHeli({
			state = "descend",
			time = math.max(0.1, data.left or 0)
		})
	else
		self:onHeli({ state = "landed", instant = true })
	end

	for _, slot in data.boarded or {} do
		self:onBoard({ slot = slot })
	end
end

function EscapeViews:update(value: number)
	if not self.state then
		return
	end

	local now = self:now()
	self:predictBoard(now)
	local sprites = self:sprites()
	local hatch = self.hatch

	if hatch then
		local count = #hatch.sprite.frames
		local frame = math.clamp(math.floor((now - hatch.at) / 0.6 * count) + 1, 1, count)

		if frame ~= hatch.frame then
			hatch.frame = frame
			sprites:apply(hatch.slot, hatch.sprite, frame, false, 1, 0, 0)
		end
	end

	if self.coreGlow and self.state ~= "takeoff" then
		local meltShare = self:meltShare(now)
		self.pulse = (self.pulse or 0) + (value or 0) / (0.8 + -0.5 * meltShare)
		local v9 = math.sin(self.pulse * 3.141592653589793 * 2) * 0.5 + 0.5
		local imageTransparency = math.round((1 - (v4[1] + (v4[2] - v4[1]) * v9)) * 20) / 20

		if self.coreGlow.ImageTransparency ~= imageTransparency then
			self.coreGlow.ImageTransparency = imageTransparency
		end
	end

	if self.beepAt and self.beepAt <= now then
		if self.state == "meltdown" or self.state == "descend" then
			local meltShare = self:meltShare(now)
			self.beepAt = now + v3[1] + (v3[2] - v3[1]) * meltShare

			if not self.alarmOn or meltShare >= 0.7 then
				Sounds.play("MechAlarm", 0.3 + 0.25 * meltShare, 1 + 0.15 * meltShare)
			end
		else
			self.beepAt = nil
		end
	end

	if self.alarmOn then
		if self.state == "takeoff" then
			self.alarmOn = false
			Sounds.stopLoop("labEscapeSiren", 0.6)
		else
			local meltShare = self:meltShare(now)
			local alarmVolume = math.round((self.state == "landed" and 0.45 or v5[1] + (v5[2] - v5[1]) * meltShare) * 20) / 20

			if alarmVolume ~= self.alarmVolume then
				self.alarmVolume = alarmVolume
				Sounds.loop("labEscapeSiren", Sounds.has("LabCoreAlarm") and "LabCoreAlarm" or "RaidSiren", alarmVolume)
			end
		end
	end

	self:updateBeacons(now)
	self:updateArrow()
	self:updateNpc(value)
	self:updateBlows(now)

	for _, v9 in { self.ring, self.beam } do
		if not (v9 and self.markBright) then
			continue
		end

		local frame = math.floor(now * (v9 == self.beam and 10 or 8)) % #v9.sprite.frames + 1

		if frame == v9.frame then
			continue
		end

		v9.frame = frame
		sprites:apply(v9.slot, v9.sprite, frame, false, self.markScale or 1, 0, 0)
	end

	local mark = self.mark

	if mark and self.markBright then
		local frame = math.floor(now * 4) % #mark.sprite.frames + 1

		if frame ~= mark.frame then
			mark.frame = frame
			sprites:apply(mark.slot, mark.sprite, frame, false, self.markScale or 1, 0, 0)
		end
	end

	local heli = self.heli

	if not heli then
		return
	end

	local move = self.move

	if move then
		local v9 = math.clamp((now - move.at) / move.time, 0, 1)
		self:placeHeli(move.from + (move.to - move.from) * move.ease(v9))

		if v9 >= 1 then
			self.move = nil

			if self.state == "takeoff" then
				Sounds.stopLoop("labEscapeHeli", 1)
			end
		end
	end

	local rotor = heli.rotor

	if rotor then
		heli.rotorClock += value * (heli.lift > 0.5 and 24 or 12)
		local rotorFrame = math.floor(heli.rotorClock) % #rotor.sprite.frames + 1

		if rotorFrame ~= heli.rotorFrame then
			heli.rotorFrame = rotorFrame
			sprites:apply(rotor.slot, rotor.sprite, rotorFrame, false, 1, rotor.ox, rotor.oy)
		end
	end
end

function EscapeViews:blowUp()
	if self.blows then
		return
	end

	local now = self:now()
	local localPlayer = self.matchView.localPlayer

	local x = localPlayer and localPlayer.x or self.landing and self.landing.x or 0
	local y = localPlayer and localPlayer.y or self.landing and self.landing.y or 0
	local lab = self.lab.baseMap.labRooms and self.lab.baseMap.labRooms.Lab
	self.blows = {}

	for i = 1, 30 do
		local progress = i / 30
		local v9 = x + (math.random() * 2 - 1) * 640 * (1 - 0.4 * progress)
		local v10 = y + (math.random() * 2 - 1) * 360 * (1 - 0.4 * progress)

		if lab then
			v9 = math.clamp(v9, lab.left + 40, lab.right - 40)
			v10 = math.clamp(v10, lab.top + 40, lab.bottom - 40)
		end

		table.insert(self.blows, {
			at = now + 2.6 * progress ^ 0.65,
			x = v9,
			y = v10,
			progress = progress
		})
	end

	local core = self.core or self.landing

	if core then
		table.insert(self.blows, {
			at = now + 2.6 + 0.25,
			x = core.x,
			y = core.y + 40,
			finale = true,
			progress = 1
		})
	end

	self.blowEnd = now + 2.6 + 0.25
end

function EscapeViews:updateBlows(p: number)
	local blows = self.blows

	if not blows or #blows == 0 then
		return
	end

	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local effects = self.matchView.effects

	for i = #blows, 1, -1 do
		local blow = blows[i]

		if not (blow.at <= p) then
			continue
		end

		table.remove(blows, i)
		local v9

		if blow.finale then
			v9 = "fx_boss_boom"
		elseif blow.progress > 0.6 then
			v9 = i % 2 == 0 and "fx_boom_l" or "fx_boom_mech"
		else
			v9 = i % 3 == 0 and "fx_boom_mech" or "fx_boom_m"
		end

		local scale = blow.finale and 3 or blow.progress > 0.75 and 2 or 1

		local v10 = fx and fx:play(v9, blow.x, blow.y, {
			layer = "Effects",
			z = 9,
			always = true,
			scale = scale
		})

		if not v10 and fx then
			v10 = fx:play("fx_boom_m", blow.x, blow.y, {
				layer = "Effects",
				z = 9,
				always = true,
				scale = scale
			})
		end

		if effects then
			if not v10 then
				effects:burst(blow.x, blow.y, scale * 40, color)
			end

			if blow.finale or i % 3 == 0 then
				effects:puff(blow.x, blow.y, scale * 60, Color3.fromRGB(70, 64, 70), 0.6)
			end
		end

		if blow.finale then
			self.matchView:screenFlash(Color3.new(1, 1, 1), 0.02, 1.4)
			Sounds.play(Sounds.has("LabEyeDeath") and "LabEyeDeath" or "KrakenHeadDeath", 1)
			Sounds.play("Explosion", 1, 0.7)
		elseif i % 2 == 0 or blow.progress > 0.7 then
			local v11 = 0.45 + 0.5 * blow.progress
			local v12 = 1.15 - 0.3 * blow.progress

			if Sounds.has("LabBlast") then
				Sounds.play("LabBlast", v11, v12)
			else
				Sounds.play("SmallExplosion", v11, v12)
			end
		end
	end
end

function EscapeViews:spawnNpc(flag: boolean?)
	if self.npcHost or not self.landing then
		return
	end

	local landing = self.landing
	local offset = overseer.escape.npc.offset
	local object = setmetatable({ matchView = self.matchView, npcId = "Gunsmith" }, {
		__index = Tutorial
	})
	object:ensureNpc(landing.x, landing.y)
	local npc = object.npc

	if not npc then
		return
	end

	if self.matchView.pixel then
		npc.character:setWeapon(clone)
	end

	local toX = landing.x + offset[1]
	local toY = landing.y + offset[2]
	npc.toX = toX
	npc.toY = toY
	local x = landing.x
	local fromY = landing.y - 30
	npc.fromX = x
	npc.fromY = fromY
	npc.jumpAt = flag and -1e999 or self:now()
	npc.aim = 1.5707963267948966
	npc.kick = 0
	self.npcHost = object

	if not flag then
		Sounds.play("Dash", 0.5, 0.9)
	end

	self:say("Get in! Hurry!")
end

function EscapeViews:hangNpc()
	if self.npcHost or not (self.landing and hang) then
		return
	end

	local landing = self.landing
	local object = setmetatable({ matchView = self.matchView, npcId = "Gunsmith" }, {
		__index = Tutorial
	})
	object:ensureNpc(landing.x + hang.x, landing.y + hang.y)
	local npc = object.npc

	if not npc then
		return
	end

	npc.hang = true
	npc.character.root.Parent = self.matchView.view.layers.Effects
	npc.aim = 1.5707963267948966
	npc.kick = 0
	self.npcHost = object
	local sprites = self:sprites()
	local npcGunsmithHang = self.matchView.pixel and sprites and sprites:get("npc_gunsmith_hang")

	local box = npcGunsmithHang and self:holder(self.matchView.view.layers.Effects, landing.x + hang.x, landing.y, 62)

	if box then
		local frame = npcGunsmithHang.frames[1]
		local unit = sprites.unit

		local v9 = (frame[4] - npcGunsmithHang.anchor[2]) * unit
		npc.hangArt = {
			box = box,
			slot = Sprites.slot(box, 1),
			sprite = npcGunsmithHang,
			drop = v9 - 0 * unit - hang.y - 14
		}

		Pool.hide(npc.character.root)
	end
end

function EscapeViews:endHangArt(state)
	local hangArt = state.hangArt

	if not hangArt then
		return
	end

	state.hangArt = nil
	self:sprites():park(hangArt.slot)
	local character = state.character
	character.position = nil
	character:setPosition(UDim2.fromScale(state.x or 0, (state.y or 0) + 14 - (state.lift or 0)))
	Pool.show(character.root)
end

function EscapeViews:hangMuzzle(p)
	local hangArt = p.hangArt
	local muzzle = hangArt and hangArt.sprite.points and hangArt.sprite.points.muzzle

	if not hangArt or typeof(muzzle) ~= "table" or not hangArt.gx then
		return nil, nil
	end

	local v9 = muzzle[hangArt.frame or 1] or muzzle[1]

	if typeof(v9) ~= "table" then
		return nil, nil
	end

	local unit = self:sprites().unit
	local v10 = (v9[1] - hangArt.sprite.anchor[1]) * unit
	local gx = hangArt.gx

	if hangArt.flipped then
		v10 = -v10
	end

	return gx + v10, hangArt.gy + (v9[2] - hangArt.sprite.anchor[2]) * unit
end

function EscapeViews:dropNpc(): boolean
	local npc = self.npcHost and self.npcHost.npc

	if not (npc and npc.hang) then
		return false
	end

	local landing = self.landing
	local offset = overseer.escape.npc.offset
	npc.hang = false
	self:endHangArt(npc)
	npc.character.root.Parent = self.matchView.view.layers.Players

	if self.matchView.pixel then
		npc.character:setWeapon(clone)
	end

	local fromX = landing.x + hang.x
	local fromY = landing.y + hang.y
	npc.fromX = fromX
	npc.fromY = fromY
	npc.fromLift = npc.lift or 0
	local toX = landing.x + offset[1]
	local toY = landing.y + offset[2]
	npc.toX = toX
	npc.toY = toY
	npc.jumpAt = self:now()
	npc.aim = 1.5707963267948966
	Sounds.play("Dash", 0.5, 0.9)
	self:say("Get in! Hurry!")
	return true
end

function EscapeViews:onNpcHang(p)
	local npc = self.npcHost and self.npcHost.npc
	local x = tonumber(p.x)
	local y = tonumber(p.y)

	if not (npc and npc.hang and x and y) then
		return
	end

	local matchView = self.matchView
	local v9 = y - 20
	local character = npc.character
	local function muzzle()
		local v10, v11 = self:hangMuzzle(npc)

		if v10 and v11 then
			return v10, v11
		end

		if character.muzzleWorld then
			v10, v11 = character:muzzleWorld()
		end

		return v10 or npc.x, v11 or npc.y - (npc.lift or 0) - 40
	end

	local v10, v11 = self:hangMuzzle(npc)

	if not (v10 and v11) then
		if character.muzzleWorld then
			v10, v11 = character:muzzleWorld()
		end

		v10 = v10 or npc.x

		if not v11 then
			v11 = npc.y - (npc.lift or 0) - 40
		end
	end

	npc.aim = math.atan2(v9 - v11, x - v10)
	npc.kick = 6
	npc.shotAt = self:now()
	self:poseNpc(npc, 0)
	local v12, v13 = self:hangMuzzle(npc)

	if not (v12 and v13) then
		if character.muzzleWorld then
			v12, v13 = character:muzzleWorld()
		end

		v12 = v12 or npc.x

		if not v13 then
			v13 = npc.y - (npc.lift or 0) - 40
		end
	end

	local v14 = math.atan2(v9 - v13, x - v12)
	local v15 = math.sqrt((x - v12) ^ 2 + (v9 - v13) ^ 2)

	if matchView:shotOnScreen(v12, v13, v14, v15) then
		matchView.bullets:spawn(v12, v13, v14, revolver, nil, v15 + 6, nil, nil, 20)
		matchView.effects:muzzleFlash(v12, v13, v14, (revolver.flash or 1) * 0.8, false, nil, revolver)
	end

	Sounds.play(revolver.sound, matchView:volumeAt(v12, v13) * 0.35, 1.05)
end

function EscapeViews:say(p: string)
	local npc = self.npcHost and self.npcHost.npc

	if npc then
		npc.bubbles:show("npc", p)
	end
end

function EscapeViews:leaveNpc()
	local npc = self.npcHost and self.npcHost.npc

	if not npc or npc.leaving then
		return
	end

	npc.leaving = true
	npc.fromLift = nil
	local x = npc.x
	local y = npc.y
	npc.fromX = x
	npc.fromY = y
	local x2 = self.landing.x
	local toY = self.landing.y - 30
	npc.toX = x2
	npc.toY = toY
	npc.jumpAt = self:now()
end

function EscapeViews:removeNpc()
	local npcHost = self.npcHost

	if npcHost then
		self.npcHost = nil
		npcHost:removeNpc()
	end
end

function EscapeViews:onNpcShot(p: number, p2: number, aim: number)
	local npc = self.npcHost and self.npcHost.npc
	local matchView = self.matchView
	local v9, v10

	if npc then
		npc.aim = aim
		npc.kick = 6
		npc.shotAt = self:now()
		self:poseNpc(npc, 0)
		local character = npc.character

		if character.muzzleWorld then
			v9, v10 = character:muzzleWorld()

			if v9 then
				if not v10 then
					v10 = p2
					v9 = p
				end
			else
				v10 = p2
				v9 = p
			end
		else
			v10 = p2
			v9 = p
		end
	else
		v10 = p2
		v9 = p
	end

	if matchView:shotOnScreen(v9, v10, aim, clone.range) then
		matchView.bullets:spawn(v9, v10, aim, clone, nil, nil, nil, nil, -clone.muzzleHeight)
		matchView.effects:muzzleFlash(v9, v10, aim, clone.flash * 0.8, false, nil, clone)
	end

	Sounds.play(clone.sound, matchView:volumeAt(p, p2) * 0.35, 1.05)
end

function EscapeViews:poseNpc(state, p: number)
	local characterClass = self.npcHost:characterClass()
	local now = self:now()
	local gx = state.toX
	local v9 = state.toY
	local lift = 0
	local v10 = false

	if state.hang then
		gx = self.landing.x + hang.x
		v9 = self.landing.y + hang.y
		local v11 = not self.heli and 0 or self.heli.lift
		local hangArt = state.hangArt

		if hangArt then
			lift = v11 - hangArt.drop
		else
			lift = v11 + hang.feet - 66
		end

		if hangArt and lift > 0 then
			local sprites = self:sprites()
			local anims = hangArt.sprite.anims or {}
			local frame = 1

			if state.shotAt and now - state.shotAt < 0.12 and anims.fire then
				frame = anims.fire[1]
			elseif anims.hang then
				frame = anims.hang[math.floor(now * 4) % #anims.hang + 1]
			end

			hangArt.gx = gx
			hangArt.gy = self.landing.y - v11 - 0 * sprites.unit
			hangArt.frame = frame
			hangArt.flipped = math.cos(state.aim or 0) < -0.1
			hangArt.box.Position = UDim2.fromScale(sprites:snap(hangArt.gx), sprites:snap(hangArt.gy))
			sprites:apply(hangArt.slot, hangArt.sprite, frame, hangArt.flipped, 1, 0, 0)
			state.x = gx
			state.y = v9
			state.lift = lift
			state.kick = math.max(0, (state.kick or 0) - p * 60)

			if not state.shotAt or now - state.shotAt > 1 then
				state.aim = 1.5707963267948966
			end

			local v12 = hangArt.gy - 8
			state.nameLabel.Position = UDim2.fromScale(gx, v12)
			state.bubbles:place("npc", gx, v12 - 20)
			return
		elseif lift <= 0 then
			lift = 0
			state.lift = 0
			self:endHangArt(state)

			if not state.letGo then
				state.letGo = true
				local effects = self.matchView.effects

				if effects then
					effects:puff(gx, v9, 26, Color3.fromRGB(150, 150, 150), 0.35)
				end

				Sounds.play("Place", 0.4, 0.9)
			end
		end
	elseif state.jumpAt then
		local v11 = math.clamp((now - state.jumpAt) / 0.6, 0, 1)
		gx = state.fromX + (state.toX - state.fromX) * v11
		v9 = state.fromY + (state.toY - state.fromY) * v11
		lift = math.sin(v11 * 3.141592653589793) * 40 + (state.fromLift or 0) * (1 - v11)
		v10 = v11 < 1

		if v11 >= 1 and not state.leaving and state.jumpAt > -1e999 then
			state.jumpAt = nil
			local effects = self.matchView.effects

			if effects then
				effects:puff(gx, v9, 30, Color3.fromRGB(150, 150, 150), 0.4)
			end

			Sounds.play("Place", 0.4, 0.8)
		end
	end

	state.x = gx
	state.y = v9
	state.lift = lift
	state.kick = math.max(0, (state.kick or 0) - p * 60)

	if not state.shotAt or now - state.shotAt > 1 then
		state.aim = 1.5707963267948966
	end

	local v11

	if v10 then
		v11 = characterClass.walkPose(now * 12)
	else
		v11 = characterClass.idlePose(now)
	end

	if state.hang and not state.letGo and typeof(v11) == "table" then
		v11.emote = emote
	end

	local character = state.character
	character:setFacing(math.cos(state.aim) >= 0 and 1 or -1)
	character:setPoseAim(v11, state.aim, state.kick)
	character:setPosition(UDim2.fromScale(gx, v9 + 14 - lift))
	character:setDepth(state.hang and 62 or math.floor(v9 / 4) + 1000)

	if character.setLift then
		character:setLift(lift)
	end

	local v12 = v9 + 14 - 76 - 4 - lift
	state.nameLabel.Position = UDim2.fromScale(gx, v12)
	state.bubbles:place("npc", gx, v12 - 20)
end

function EscapeViews:updateNpc(p: number)
	local npcHost = self.npcHost
	local npc = npcHost and npcHost.npc

	if not npc then
		return
	end

	if npc.leaving and self:now() - npc.jumpAt >= 0.6 then
		self:removeNpc()
		return
	end

	self:poseNpc(npc, p)
	npc.bubbles:update(p)
end

function EscapeViews:updateArrow()
	local arrow = self.arrow

	if not arrow then
		return
	end

	local matchView = self.matchView
	local landing = self.landing
	local v9

	if self.state == "meltdown" or self.state == "descend" or self.state == "landed" then
		v9 = not self.boarded[matchView.slot]
	else
		v9 = false
	end

	if v9 and landing then
		matchView.dropViews:drawArrow({
			x = landing.x,
			y = landing.y + 24,
			arrow = arrow
		}, matchView.view:getScreenSize())
	else
		Pool.hide(arrow.root)
	end
end

function EscapeViews:destroy()
	self:removeNpc()

	if self.arrow then
		self.arrow.root:Destroy()
	end

	Sounds.stopLoop("labEscapeSiren", 0.2)
	Sounds.stopLoop("labEscapeHeli", 0.3)

	if self.beacons then
		self.beacons.holder:Destroy()
		self.beacons = nil
	end

	for _, holder in self.holders do
		holder:Destroy()
	end

	if self.heli and self.heli.group then
		self.heli.group:Destroy()
	end

	if self.markFrame then
		self.markFrame:Destroy()
	end

	self.matchView.boardedAt = nil
	self.predicted = nil
end

return EscapeViews