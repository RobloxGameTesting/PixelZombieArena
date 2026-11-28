local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Create = require(script.Parent.Parent.UI.Create)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Sounds = require(script.Parent.Parent.Sounds)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Shapes = require(script.Parent.Parent.Shapes)

local color = Color3.fromRGB(255, 50, 40)
local color2 = Color3.fromRGB(120, 10, 10)

local v = { 0.12, 0.5 }

local color3 = Color3.fromRGB(255, 60, 70)
local color4 = Color3.fromRGB(255, 235, 235)

local color5 = Color3.fromRGB(64, 70, 84)
local color6 = Color3.fromRGB(24, 20, 37)
local color7 = Color3.fromRGB(240, 196, 40)

local color8 = Color3.fromRGB(46, 52, 66)
local color9 = Color3.fromRGB(120, 200, 255)
local color10 = Color3.fromRGB(190, 230, 255)
local color11 = Color3.fromRGB(255, 255, 255)
local v2 = {
	{ 0.35, 0.3, 35, 0.55 },
	{ 0.62, 0.55, -50, 0.6 },
	{ 0.45, 0.75, 15, 0.5 }
}

local color12 = Color3.fromRGB(120, 200, 255)

local color13 = Color3.fromRGB(16, 12, 24)
local color14 = Color3.fromRGB(150, 34, 30)
local color15 = Color3.fromRGB(110, 116, 130)

local color16 = Color3.fromRGB(255, 150, 60)

local LabPatternViews = {}
LabPatternViews.__index = LabPatternViews

local function play(p: string, p2: string, p3: number, p4: number?) -- 7 equivalent calls inferred from this helper
	if Sounds.has(p) then
		Sounds.play(p, p3, p4)
	else
		Sounds.play(p2, p3, p4)
	end
end

local function lab(p: string, p2: string, p3: number, p4: number?) -- 12 equivalent calls inferred from this helper
	if Sounds.has(p) then
		Sounds.play(p)
	else
		Sounds.play(p2, p3, p4)
	end
end

local function line(parent, color17: Color3, p: number, zIndex: number)
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(0, p),
		BackgroundColor3 = color17,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})
end

local function placeLine(p, x: number, y: number, p2: number, length: number) -- 2 equivalent calls inferred from this helper
	p.Position = UDim2.fromScale(x + math.cos(p2) * length / 2, y + math.sin(p2) * length / 2)
	p.Rotation = math.deg(p2)
end

function LabPatternViews.new(lab2)
	local object = setmetatable({}, LabPatternViews)
	object.lab = lab2
	object.matchView = lab2.matchView
	local layers = object.matchView.view.layers
	object.ground = lab2.ground
	object.top = layers.Effects
	object.props = lab2.props
	object.marks = {}
	object.armMarks = {}
	object.lasers = {}
	object.blasts = {}
	object.debris = {}
	object.shutters = {}
	object.jails = {}

	for k, v3 in object.lab.baseMap.labJails or {} do
		object.jails[k] = object:buildJail(v3)
	end

	return object
end

function LabPatternViews:buildJail(data)
	local pixel = self.matchView.pixel
	local sprites = pixel and pixel.sprites
	local mapZombieLabTrap = sprites and sprites:get("map_ZombieLab_trap")
	local mapZombieLabTrapGlass = sprites and sprites:get("map_ZombieLab_trap_glass")

	if mapZombieLabTrap and mapZombieLabTrapGlass then
		local layers = self.matchView.view.layers
		local footY

		if data.base then
			footY = data.base - 3 * sprites.unit
		else
			footY = data.y + 4
		end

		local function place(p, sprite, p2: number)
			local holder = sprites:holder(p, p2)
			holder.Position = UDim2.fromScale(sprites:snap(data.x), sprites:snap(footY))
			local slot = Sprites.slot(holder, 1)
			sprites:apply(slot, sprite, 1, false, 1, 0, 0)
			return { box = holder, slot = slot, sprite = sprite, frame = 1 }
		end

		local inFloor = data.base ~= nil
		local frame = mapZombieLabTrap.frames[1]
		local anchor = mapZombieLabTrap.anchor or { frame[3] / 2, frame[4] }
		local v3 = {
			spot = data,
			art = true,
			sprites = sprites,
			footY = footY,
			back = 0,
			glass = 0,
			inFloor = 0,
			halfW = 0,
			top = 0,
			fade = 0,
			stage = 0,
			broken = false
		}
		local back

		if inFloor then
			back = place(layers.Players, mapZombieLabTrap, Shapes.depth(data.y - 12))
		else
			back = place(layers.Structures, mapZombieLabTrap, 4)
		end

		v3.back = back
		local glass

		if inFloor then
			glass = place(layers.Players, mapZombieLabTrapGlass, Shapes.depth(data.base))
		else
			glass = place(layers.Effects, mapZombieLabTrapGlass, 2)
		end

		v3.glass = glass

		v3.inFloor = inFloor
		v3.halfW = anchor[1] * sprites.unit
		v3.top = footY - anchor[2] * sprites.unit
		return v3
	else
		local x = data.x
		local v3 = data.y - 12
		local v4 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, v3),
			Size = UDim2.fromScale(40, 52),
			BackgroundColor3 = color8,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = self.props
		}, { Create("UIStroke", { Color = color6, Thickness = 2 }) })

		local light = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.85),
			BackgroundColor3 = color9,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 7,
			Parent = v4
		})

		local v5 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(x, v3 - 26),
			Size = UDim2.fromScale(40, 52),
			BackgroundColor3 = color10,
			BackgroundTransparency = 0.72,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 30,
			Parent = self.top
		}, { Create("UIStroke", { Color = color10, Thickness = 2, Transparency = 0.2 }) })

		local cracks = {}

		for k, v6 in v2 do
			cracks[k] = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v6[1], v6[2]),
				Size = UDim2.new(v6[4], 0, 0, 2),
				Rotation = v6[3],
				BackgroundColor3 = color11,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 31,
				Parent = v5
			})
		end

		return {
			spot = data,
			back = v4,
			light = light,
			glass = v5,
			cracks = cracks
		}
	end
end

local function setFrame(state, frame: number, sprites) -- 3 equivalent calls inferred from this helper
	if state.frame ~= frame then
		state.frame = frame
		sprites:apply(state.slot, state.sprite, frame, false, 1, 0, 0)
	end
end

local function setShown(glass, flag: boolean, fade: number?) -- 1 equivalent call inferred from this helper
	glass.slot.label.ImageTransparency = flag and (fade or 0) or 1
end

function LabPatternViews:setCracks(state, stage: number)
	if state.art then
		state.stage = stage
		setFrame(state.glass, math.clamp(stage, 0, 3) + 1, state.sprites) -- inferred equivalent call
	else
		for k, crack in state.cracks do
			crack.Visible = k <= stage
		end
	end
end

function LabPatternViews:setBroken(state, broken: boolean)
	state.broken = broken

	if state.art then
		local glass = state.glass
		local fade = state.fade
		glass.slot.label.ImageTransparency = broken and 1 or fade or 0

		if broken then
			setFrame(state.back, 3, state.sprites) -- inferred equivalent call
		end
	else
		state.glass.Visible = not broken
		state.glass.Size = UDim2.fromScale(40, 52)
		state.light.BackgroundTransparency = broken and 0.9 or 0.45
	end
end

function LabPatternViews:playTrapFx(data, p: string, p2: number?): boolean
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local v3 = data.sprites and data.sprites:get(p)

	if not (fx and v3) then
		return false
	end

	local x = data.spot.x
	local footY = data.footY or data.spot.y + 4
	local fps

	if p2 then
		fps = #v3.frames / p2
	end

	fx:play(p, x, footY, { layer = "Effects", z = 3, always = true, fps = fps })

	return true
end

function LabPatternViews:onJail(data)
	local jail = self.jails[data.index]

	if not jail then
		return
	end

	local matchView = self.matchView
	local v3

	if data.slot == nil then
		v3 = false
	else
		v3 = data.slot == matchView.slot
	end

	local state = data.state

	if state == "in" then
		jail.slot = data.slot
		jail.sealFrom = nil
		self:setBroken(jail, false)
		self:setCracks(jail, 0)
		lab("LabJailLock", "MechPowerUp", 0.5, 0.6) -- inferred equivalent call

		if v3 then
			local x = data.x or jail.spot.x
			local y = data.y or jail.spot.y
			matchView.jailedAt = { x = x, y = y }
			matchView.localPlayer:setPosition(x, y)
			matchView.hud:showBanner("SHOOT TO BREAK FREE!", color12, 2)
		end
	elseif state == "crack" then
		self:setCracks(jail, data.stage or 0)
		lab("LabGlassCrack", "Impact", 0.4, 1.4 + (data.stage or 0) * 0.15) -- inferred equivalent call
	elseif state == "break" then
		jail.slot = nil
		self:setCracks(jail, 0)
		self:setBroken(jail, true)
		local effects = not (jail.art and self:playTrapFx(jail, "map_ZombieLab_trap_break")) and matchView.effects

		if effects then
			effects:puff(jail.spot.x, jail.spot.y - 12, 60, color10, 0.45)
		end

		lab("LabGlassBreak", "IceShatter", 0.6, 1.1) -- inferred equivalent call

		if v3 then
			matchView.jailedAt = nil

			if data.x and data.y then
				matchView.localPlayer:setPosition(data.x, data.y)
			end
		end
	elseif state == "seal" then
		jail.sealFrom = self:now()
		jail.sealTime = data.time or 0.5
		self:setCracks(jail, 0)

		if jail.art then
			self:playTrapFx(jail, "map_ZombieLab_trap_close", jail.sealTime)
		else
			jail.glass.Visible = true
			jail.glass.Size = UDim2.fromScale(40, 0)
		end

		lab("LabJailLock", "MechPowerUp", 0.3, 0.8) -- inferred equivalent call
	end
end

function LabPatternViews:now()
	return self.matchView.time
end

function LabPatternViews:onArmAim(data)
	self:clearArmMark(data.index)
	local worldUnit = PixelUi.worldUnit()
	local v3 = math.max(4, (math.round((data.r or 50) * 2 / worldUnit)))
	local ellipse = PixelUi.ellipse(self.ground, v3, v3, color, color2, worldUnit, 4, 0.88, 0)
	ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
	ellipse.Position = UDim2.fromScale(data.x or 0, data.y or 0)
	local now = self:now()
	self.armMarks[data.index or 0] = {
		gui = ellipse,
		slot = data.slot,
		x = data.x or 0,
		y = data.y or 0,
		locked = false,
		untilAt = now + (data.aim or 1.2) + 0.6
	}
	lab("LabArmWarn", "LabArmGrab", 0.5, 0.75) -- inferred equivalent call
end

function LabPatternViews.onArmLock(p, data)
	local armMark = p.armMarks[data.index or 0]

	if not armMark then
		return
	end

	armMark.locked = true
	local x = data.x or armMark.x
	local y = data.y or armMark.y
	armMark.x = x
	armMark.y = y
	armMark.gui.Position = UDim2.fromScale(armMark.x, armMark.y)
	play("LockOn", "Ping", 0.35, 1.5) -- inferred equivalent call
end

function LabPatternViews:onArmSlam(p)
	local armMark = self.armMarks[p.index or 0]

	if armMark then
		armMark.untilAt = self:now() + (p.time or 0.3) + 0.05
	end
end

function LabPatternViews:clearArmMark(value: number?)
	local armMark = self.armMarks[value or 0]

	if armMark then
		armMark.gui:Destroy()
		self.armMarks[value or 0] = nil
	end
end

function LabPatternViews:updateArmMarks(p: number)
	for k, armMark in self.armMarks do
		if armMark.untilAt <= p then
			self:clearArmMark(k)
		else
			if not armMark.locked then
				local players = self.matchView.players
				local v3 = armMark.slot and players and players.views and players.views[armMark.slot]

				if v3 then
					local x = math.round(v3.x)
					local y = math.round(v3.y)

					if x ~= armMark.x or y ~= armMark.y then
						armMark.x = x
						armMark.y = y
						armMark.gui.Position = UDim2.fromScale(x, y)
					end
				end
			end

			local fill = not armMark.locked and 0.88 or v[math.floor(p / 0.08) % 2 + 1]

			if fill ~= armMark.fill then
				armMark.fill = fill

				for _, child in armMark.gui:GetChildren() do
					if child.Name == "Fill" then
						PixelUi.paintRun(child, nil, fill)
					end
				end
			end
		end
	end
end

function LabPatternViews:onDebris(data)
	local worldUnit = PixelUi.worldUnit()
	local v3 = math.max(4, (math.round((data.r or 70) * 2 / worldUnit)))
	local now = self:now()
	local Warn = data.warn or 1

	for _, v4 in data.pieces or {} do
		local ellipse = PixelUi.ellipse(self.ground, v3, v3, color13, color14, worldUnit, 3, 0.55, 0.35)
		ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
		ellipse.Position = UDim2.fromScale(v4.x or 0, v4.y or 0)
		table.insert(self.debris, {
			x = v4.x or 0,
			y = v4.y or 0,
			shadow = ellipse,
			from = now,
			at = now + Warn,
			pair = math.random() < 0.5 and 1 or 3
		})
	end
end

function LabPatternViews:dropPiece(state, p: number, p2: number)
	local sprites = self:sprites()
	local fxOverseerDebris = sprites and sprites:get("fx_overseer_debris")

	if fxOverseerDebris then
		if not state.box then
			state.box = sprites:holder(self.top, 30)
			state.slot = Sprites.slot(state.box, 1)
		end

		state.box.Position = UDim2.fromScale(sprites:snap(state.x), sprites:snap(state.y - p))
		local frame = math.min(state.pair + math.floor(p2 * 8) % 2, #fxOverseerDebris.frames)

		if frame ~= state.frame then
			state.frame = frame
			sprites:apply(state.slot, fxOverseerDebris, frame, false, 1, 0, 0)
		end
	else
		if not state.block then
			state.block = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(26, 20),
				BackgroundColor3 = color15,
				BorderSizePixel = 0,
				ZIndex = 30,
				Parent = self.top
			})
		end

		state.block.Position = UDim2.fromScale(state.x, state.y - p)
	end
end

function LabPatternViews:debrisImpact(data)
	data.shadow:Destroy()

	if data.box then
		data.box:Destroy()
	end

	if data.block then
		data.block:Destroy()
	end

	local sprites = self:sprites()

	if sprites and sprites:get("fx_overseer_debris_hit") then
		self:oneFx("fx_overseer_debris_hit", data.x, data.y, 8)
		return
	end

	local effects = self.matchView.effects

	if effects then
		effects:puff(data.x, data.y, 50, Color3.fromRGB(130, 130, 140), 0.5)
		effects:shards(data.x, data.y, 40, color15)
	end
end

function LabPatternViews:onBlast(data)
	local worldUnit = PixelUi.worldUnit()
	local v3 = math.max(4, (math.round((data.r or 90) * 2 / worldUnit)))
	local now = self:now()
	local Warn = data.warn or 0.8

	for _, v4 in data.pieces or {} do
		local ellipse = PixelUi.ellipse(self.ground, v3, v3, color, color2, worldUnit, 4, 0.6, 0.2)
		ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
		ellipse.Position = UDim2.fromScale(v4.x or 0, v4.y or 0)
		table.insert(self.marks, {
			gui = ellipse,
			from = now,
			untilAt = now + Warn
		})
		table.insert(self.blasts, {
			x = v4.x or 0,
			y = v4.y or 0,
			at = now + Warn,
			r = data.r or 90
		})
	end

	play("MechAlarm", "Ping", 0.3, 1.3) -- inferred equivalent call
end

function LabPatternViews:blastImpact(data)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	local v3 = fx and fx:play("fx_lab_blast", data.x, data.y, {
			layer = "Effects",
			z = 8,
			always = true,
			scale = 2
		})
		or fx and fx:play("fx_boom_m", data.x, data.y, { layer = "Effects", z = 8, always = true })

	local effects = self.matchView.effects

	if effects then
		if not v3 then
			effects:burst(data.x, data.y, data.r * 0.7, color16)
		end

		effects:puff(data.x, data.y, data.r, Color3.fromRGB(90, 84, 90), 0.5)
	end

	if fx then
		fx:play("mark_lab_scorch", data.x, data.y, {
			layer = "Marks",
			life = 8,
			fade = 2,
			always = true,
			scale = 2
		})
	end
end

function LabPatternViews.onCarry(_, _)
	play("MechPowerUp", "Place", 0.45, 1.3) -- inferred equivalent call
end

function LabPatternViews.onGrabEnd(p, p2)
	if p2.why ~= "drop" then
		return
	end

	local players = p.matchView.players
	local v3 = players and players.views and players.views[p2.slot]
	local effects = p.matchView.effects

	if v3 and effects then
		effects:puff(v3.x, v3.y, 70, Color3.fromRGB(120, 120, 130), 0.5)
	end

	play("AbomSmash", "Impact", 0.45, 1.2) -- inferred equivalent call
end

function LabPatternViews:sprites()
	local pixel = self.matchView.pixel
	return pixel and pixel.sprites
end

function LabPatternViews:loopFx(p: string, p2: number, p3: number, p4: number, rotation: number?)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx then
		return fx:play(p, p2, p3, {
			layer = "Effects",
			z = p4,
			loop = true,
			always = true,
			rotation = rotation
		})
	end

	return nil
end

function LabPatternViews:stopFx(p)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx and p then
		fx:stop(p)
	end
end

function LabPatternViews:oneFx(p: string, p2: number, p3: number, p4: number)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx then
		fx:play(p, p2, p3, { layer = "Effects", z = p4, always = true })
	end
end

function LabPatternViews:drawArtBeam(data, state, p: number, p2: number)
	state.holder.Rotation = math.deg(p)
	local v3 = math.cos(p)
	local v4 = math.sin(p)
	local geometry = self.matchView.geometry
	local v5 = data.length

	if geometry then
		local total = 20

		while total < data.length do
			if geometry:isSolid(data.x + v3 * total, data.y + v4 * total) then
				v5 = total
				break
			end

			total += 20
		end
	end

	local sprites = self:sprites()
	local frame = math.floor(p2 * 16) % 3 + 1
	local shown = math.ceil(v5 / (state.step * sprites.unit))

	if frame ~= state.frame or shown ~= state.shown then
		state.frame = frame
		state.shown = shown
		local fxOverseerLaser = sprites:get("fx_overseer_laser")

		for k, slot in state.slots do
			if k <= shown then
				sprites:apply(
					slot,
					fxOverseerLaser,
					math.min(frame, #fxOverseerLaser.frames),
					false,
					1,
					(k - 1) * state.step,
					0
				)
				slot.label.ImageTransparency = 0
			else
				slot.label.ImageTransparency = 1
			end
		end
	end

	local v6 = data.x + v3 * v5
	local v7 = data.y + v4 * v5

	if state.endFx then
		self.matchView.pixel.fx:move(state.endFx, v6, v7)
	else
		state.endFx = self:loopFx("fx_overseer_laser_end", v6, v7, 42)
	end
end

function LabPatternViews:clearLasers()
	for _, laser in self.lasers do
		for _, beam in laser.beams do
			if beam.warn and beam.warn.Parent then
				beam.warn:Destroy()
			end
		end

		self:endLaser(laser)
	end

	table.clear(self.lasers)
end

function LabPatternViews:endLaser(state)
	self:stopFx(state.startFx)
	state.startFx = nil

	for _, beam in state.beams do
		if beam.holder then
			beam.holder:Destroy()
			self:stopFx(beam.endFx)
			beam.endFx = nil
		elseif beam.beam then
			beam.beam:Destroy()
		end
	end
end

function LabPatternViews:onShotWarn(data)
	local v3 = self:loopFx("fx_overseer_warn", data.x or 0, data.y or 0, 6)

	if v3 then
		task.delay(data.warn or 0.6, function()
			self:stopFx(v3)
		end)
	end

	play("LockOn", "Ping", 0.35, 1.3) -- inferred equivalent call
end

function LabPatternViews:onShots(data)
	self:oneFx("fx_overseer_muzzle", data.x or 0, data.y or 0, 7)
	lab("LabShot", "PlasmaPop", 0.45, data.kind == "ring" and 0.8 or 1.1) -- inferred equivalent call
end

function LabPatternViews:onLaser(data)
	local now = self:now()
	local v3 = {
		x = data.x or 0,
		y = data.y or 0,
		start = now + (data.warn or 1),
		sweep = data.sweep or 2.5,
		length = data.length or 1800,
		width = data.width or 40,
		beams = {},
		fired = false
	}

	local sprites = self:sprites()
	local fxOverseerLaser = sprites and sprites:get("fx_overseer_laser")

	for _, v4 in data.beams or {} do
		local from = v4[1] or 0
		local to = v4[2] or 0
		local Warn = line(self.ground, color, 6, 5)
		Warn.Size = UDim2.fromScale(v3.length, 6)
		placeLine(Warn, v3.x, v3.y, from, v3.length) -- inferred equivalent call

		if fxOverseerLaser then
			local holder = sprites:holder(self.top, 40)
			holder.Position = UDim2.fromScale(v3.x, v3.y)
			holder.Visible = false
			local step = fxOverseerLaser.frames[1][3]
			local slots = {}

			for i = 1, math.ceil(v3.length / (step * sprites.unit)) do
				local slot = Sprites.slot(holder, i)
				sprites:apply(slot, fxOverseerLaser, 1, false, 1, (i - 1) * step, 0)
				slots[i] = slot
			end

			table.insert(v3.beams, {
				from = from,
				to = to,
				warn = Warn,
				holder = holder,
				slots = slots,
				step = step
			})
		else
			local v5 = line(self.top, color3, v3.width, 40)
			v5.Size = UDim2.fromScale(v3.length, v3.width)
			v5.BackgroundTransparency = 0.2
			v5.Visible = false
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 0.35),
				BackgroundColor3 = color4,
				BorderSizePixel = 0,
				ZIndex = 41,
				Parent = v5
			})

			table.insert(v3.beams, { from = from, to = to, warn = Warn, beam = v5 })
		end
	end

	table.insert(self.lasers, v3)
	lab("LabLaserCharge", "LockOn", 0.6, 0.6) -- inferred equivalent call
end

function LabPatternViews:shutterRect(p)
	return Raid.labShutterRect(self.lab.baseMap, p)
end

function LabPatternViews:clearShutter(p: number)
	local shutter = self.shutters[p]

	if not shutter then
		return
	end

	if shutter.warn then
		shutter.warn:Destroy()
	end

	if shutter.wall then
		if shutter.wall.holder then
			shutter.wall.holder:Destroy()
		else
			shutter.wall:Destroy()
		end
	end

	self.shutters[p] = nil
end

function LabPatternViews:buildArtWall(p)
	local sprites = self:sprites()

	if not (sprites and sprites:get("map_ZombieLab_shutter_h") and sprites:get("map_ZombieLab_shutter_v")) then
		return nil
	end

	local shutterRect, v3, v4, v5 = self:shutterRect(p)
	local v6 = shutterRect - v4 / 2
	local top = v3 - v5 / 2
	local unit = sprites.unit
	local holder = sprites:holder(self.props, 8)
	holder.Position = UDim2.fromScale(sprites:snap(v6), sprites:snap(top))
	local parts = {}
	local count = 0
	local function add(p2: string, p3: number, p4: number)
		local sprite = sprites:get(p2)

		if not sprite then
			return
		end

		count += 1
		local slot = Sprites.slot(holder, count)

		sprites:apply(slot, sprite, 1, false, 1, math.round(p3 / unit), (math.round(p4 / unit)))
		table.insert(parts, {
			slot = slot,
			sprite = sprite,
			ox = math.round(p3 / unit),
			oy = math.round(p4 / unit)
		})
	end
	local v7 = v4 / math.max(1, p.cols)

	if p.rows > p.cols then
		add("map_ZombieLab_shutter_v_capT", 0, 0)

		for i = 1, p.rows do
			add("map_ZombieLab_shutter_v", 0, i * (v5 / p.rows))
		end

		add("map_ZombieLab_shutter_v_capB", 0, v5)
	else
		local v8 = v5 + 26 * unit
		add("map_ZombieLab_shutter_h_capL", 0, v8)

		for i = 1, p.cols do
			add("map_ZombieLab_shutter_h", (i - 1) * v7, v8)
		end

		add("map_ZombieLab_shutter_h_capR", v4, v8)
	end

	return { holder = holder, parts = parts, top = top, born = self:now() }
end

function LabPatternViews:buildWall(p)
	local artWall = self:buildArtWall(p)

	if artWall then
		return artWall
	end

	local shutterRect, v3, v4, v5 = self:shutterRect(p)
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(shutterRect, v3),
		Size = UDim2.fromScale(v4, v5),
		BackgroundColor3 = color5,
		BorderSizePixel = 0,
		ZIndex = 8,
		Parent = self.props
	}, { Create("UIStroke", { Color = color6, Thickness = 3 }) })

	local v6 = v4 < v5

	for i = 1, 5 do
		local v7 = (i - 0.5) / 5
		local v8 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = 0,
			Size = 0,
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 9,
			Parent = 0
		}
		local position

		if v6 then
			position = UDim2.fromScale(0.5, v7)
		else
			position = UDim2.fromScale(v7, 0.5)
		end

		v8.Position = position
		local size

		if v6 then
			size = UDim2.fromScale(0.8, 0.06)
		else
			size = UDim2.fromScale(0.06, 0.8)
		end

		v8.Size = size
		v8.BackgroundColor3 = color7

		v8.Parent = parent
		Create("Frame", v8)
	end

	return parent
end

function LabPatternViews:onShutter(data)
	local id = data.id

	if not id then
		return
	end

	if data.state == "warn" then
		self:clearShutter(id)
		local shutterRect, v3, v4, v5 = self:shutterRect(data)
		local Warn = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(shutterRect, v3),
			Size = UDim2.fromScale(v4, v5),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = self.ground
		})

		self.shutters[id] = {
			warn = Warn,
			from = self:now(),
			untilAt = self:now() + (data.time or 0.8)
		}
		play("MechAlarm", "Ping", 0.35, 1.1) -- inferred equivalent call
	elseif data.state == "down" then
		self:clearShutter(id)
		self.shutters[id] = { wall = self:buildWall(data) }
		self.lab:setShutter(id, data)
		lab("LabShutter", "AbomSmash", 0.55, 0.8) -- inferred equivalent call
	elseif data.state == "up" then
		self:clearShutter(id)
		self.lab:setShutter(id, nil)
		play("MechPowerUp", "Place", 0.35, 0.7) -- inferred equivalent call
	end
end

function LabPatternViews:start(options, options2)
	for _, v3 in options or {} do
		if v3.id then
			self.shutters[v3.id] = { wall = self:buildWall(v3) }
		end
	end

	for _, v3 in options2 or {} do
		local jail = self.jails[v3.index]

		if jail and v3.broken then
			self:setBroken(jail, true)
		elseif jail and v3.slot then
			jail.slot = v3.slot
			self:setCracks(jail, v3.stage or 0)
		end
	end
end

function LabPatternViews.onDrones(_, _)
	lab("LabDrone", "MechPowerUp", 0.5, 1.5) -- inferred equivalent call
end

function LabPatternViews:update(p: number)
	local now = self:now()
	local count = 0

	for i = #self.blasts, 1, -1 do
		local blast = self.blasts[i]

		if not (blast.at <= now) then
			continue
		end

		table.remove(self.blasts, i)
		self:blastImpact(blast)
		count += 1
	end

	if count > 0 then
		lab("LabBlast", "Explosion", 0.5, 0.95 + math.random() * 0.15) -- inferred equivalent call
	end

	local count2 = 0

	for i = #self.debris, 1, -1 do
		local v3 = self.debris[i]

		if v3.at <= now then
			self:debrisImpact(v3)
			table.remove(self.debris, i)
			count2 += 1
		else
			local fade = math.round((0.55 - math.clamp((now - v3.from) / math.max(0.05, v3.at - v3.from), 0, 1) * 0.45) * 20) / 20

			if fade ~= v3.fade then
				v3.fade = fade

				for _, child in v3.shadow:GetChildren() do
					if child.Name == "Fill" then
						PixelUi.paintRun(child, nil, fade)
					end
				end
			end

			local v4 = v3.at - 0.4

			if v4 <= now then
				local v5 = (now - v4) / 0.4
				self:dropPiece(v3, 320 * (1 - v5 * v5), now)
			end
		end
	end

	if count2 > 0 then
		lab("LabDebris", "AbomSmash", 0.35, 1.05 + math.random() * 0.15) -- inferred equivalent call
	end

	self:updateArmMarks(now)

	for i = #self.marks, 1, -1 do
		local mark = self.marks[i]

		if mark.untilAt <= now then
			mark.gui:Destroy()
			table.remove(self.marks, i)
		else
			local fade = math.round((0.6 - math.clamp(
				(now - mark.from) / math.max(0.05, mark.untilAt - mark.from),
				0,
				1
			) * 0.35) * 20) / 20

			if fade ~= mark.fade then
				mark.fade = fade

				for _, child in mark.gui:GetChildren() do
					if child.Name == "Fill" then
						PixelUi.paintRun(child, nil, fade)
					end
				end
			end
		end
	end

	for i = #self.lasers, 1, -1 do
		local laser = self.lasers[i]

		if now < laser.start then
			local backgroundTransparency = math.floor(now * 10) % 2 == 0 and 0.1 or 0.55

			for _, beam in laser.beams do
				beam.warn.BackgroundTransparency = backgroundTransparency
			end
		else
			if not laser.fired then
				laser.fired = true

				for _, beam in laser.beams do
					beam.warn:Destroy()

					if beam.holder then
						beam.holder.Visible = true
					else
						beam.beam.Visible = true
					end
				end

				laser.startFx = self:loopFx("fx_overseer_laser_start", laser.x, laser.y, 42)
				lab("LabLaserFire", "RailShot", 0.6, 0.6) -- inferred equivalent call
			end

			local v3 = math.clamp((now - laser.start) / laser.sweep, 0, 1)

			for _, beam in laser.beams do
				local v4 = beam.from + (beam.to - beam.from) * v3

				if beam.holder then
					self:drawArtBeam(laser, beam, v4, now)
				else
					placeLine(beam.beam, laser.x, laser.y, v4, laser.length) -- inferred equivalent call
				end
			end

			if v3 >= 1 then
				self:endLaser(laser)
				table.remove(self.lasers, i)
			end
		end
	end

	local sprites = self:sprites()

	for _, shutter in self.shutters do
		local wall = shutter.wall

		if wall and wall.holder and sprites then
			if not wall.landed then
				local v3 = math.clamp((now - wall.born) / 0.18, 0, 1)
				local v4 = (1 - v3 * v3) * 70
				wall.holder.Position = UDim2.fromScale(wall.holder.Position.X.Scale, sprites:snap(wall.top - v4))
				wall.landed = v3 >= 1
			end

			local frame = math.floor(now * 3) % 2 + 1

			if frame ~= wall.frame then
				wall.frame = frame

				for _, part in wall.parts do
					if frame <= #part.sprite.frames then
						sprites:apply(part.slot, part.sprite, frame, false, 1, part.ox, part.oy)
					end
				end
			end
		end

		if not (shutter.warn and shutter.untilAt) then
			continue
		end

		local v3 = math.clamp((now - shutter.from) / math.max(0.05, shutter.untilAt - shutter.from), 0, 1)
		shutter.warn.BackgroundTransparency = 0.6 - v3 * 0.3
	end

	for _, jail in self.jails do
		if jail.sealFrom then
			local v3 = math.clamp((now - jail.sealFrom) / math.max(0.05, jail.sealTime), 0, 1)

			if not jail.art then
				jail.glass.Size = UDim2.fromScale(40, v3 * 52)
				jail.light.BackgroundTransparency = 0.9 - v3 * 0.45
			end

			if v3 >= 1 then
				jail.sealFrom = nil
				self:setBroken(jail, false)
			end
		end

		if jail.art and not jail.broken then
			setFrame(jail.back, math.floor(now * 2) % 2 + 1, jail.sprites) -- inferred equivalent call
		end

		if not jail.inFloor then
			continue
		end

		local v3 = self:trapCovers(jail) and 0.55 or 0

		if jail.fade == v3 then
			continue
		end

		jail.fade += math.clamp(v3 - jail.fade, p * -4, p * 4)
		jail.back.slot.label.ImageTransparency = jail.fade
		setShown(jail.glass, not jail.broken, jail.fade) -- inferred equivalent call
	end
end

function LabPatternViews:trapCovers(data): boolean
	local matchView = self.matchView
	local spot = data.spot
	local v3 = spot.y - 12
	local players = matchView.players

	if players then
		for k, view in players.views do
			if
				k ~= data.slot
				and view.ready
				and not view.hidden
				and math.abs(view.x - spot.x) < data.halfW + 14
				and view.y <= v3
				and view.y > data.top
			then
				return true
			end
		end
	end

	local enemies = matchView.enemies

	if enemies and enemies.hash then
		self.nearby = self.nearby or {}
		local midpoint = (data.top + data.footY) / 2

		for i = 1, enemies.hash:query(spot.x, midpoint, (data.footY - data.top) / 2 + 60, self.nearby) do
			local v4 = self.nearby[i]

			if
				math.abs(v4.x - spot.x) < data.halfW + v4.radius
				and v4.y > data.top
				and v4.y - v4.radius * 2.4 < data.footY
			then
				return true
			end
		end
	end

	return false
end

function LabPatternViews:destroy()
	for k in table.clone(self.armMarks) do
		self:clearArmMark(k)
	end

	for _, mark in self.marks do
		mark.gui:Destroy()
	end

	for _, v3 in self.debris do
		v3.shadow:Destroy()

		if v3.box then
			v3.box:Destroy()
		end

		if v3.block then
			v3.block:Destroy()
		end
	end

	for _, laser in self.lasers do
		for _, beam in laser.beams do
			if beam.warn.Parent then
				beam.warn:Destroy()
			end
		end

		self:endLaser(laser)
	end

	for k in table.clone(self.shutters) do
		self:clearShutter(k)
	end

	for _, jail in self.jails do
		if jail.art then
			jail.back.box:Destroy()
			jail.glass.box:Destroy()
		else
			jail.back:Destroy()
			jail.glass:Destroy()
		end
	end

	table.clear(self.jails)
	self.matchView.jailedAt = nil
end

return LabPatternViews