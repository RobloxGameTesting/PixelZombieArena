local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)

local TideViews = {}

local function play(p: string, p2: number, p3: string, p4: number, p5: number) -- 2 equivalent calls inferred from this helper
	if Sounds.has(p) then
		Sounds.play(p, p2)
	else
		Sounds.play(p3, p4, p5)
	end
end
TideViews.__index = TideViews

local color = Color3.fromRGB(90, 200, 255)
local color2 = Color3.fromRGB(40, 130, 210)
local color3 = Color3.fromRGB(235, 250, 255)
local color4 = Color3.fromRGB(28, 40, 90)
local color5 = Color3.fromRGB(110, 214, 212)

local function circle(parent, p: number, p2: number, p3: number, backgroundColor: Color3, backgroundTransparency: number, zIndex: number)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p3),
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})

	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	return parent2
end

local function ring(parent, x: number, y: number, p: number, color6: Color3, thickness: number, zIndex: number) -- 3 equivalent calls inferred from this helper
	local parent2 = circle(parent, x, y, p, color6, 1, zIndex)
	Create("UIStroke", { Color = color6, Thickness = thickness, Parent = parent2 })
	return parent2
end

function TideViews.new(matchView)
	local object = setmetatable({}, TideViews)
	object.matchView = matchView
	local layers = matchView.view.layers
	object.ground = layers.Aura
	object.effects = layers.Effects
	object.waves = {}
	object.whirls = {}
	object.soaked = {}
	object.soakCount = 0
	object.soakUntil = {}
	object.pins = {}
	object.pinCount = 0
	object.items = {}
	return object
end

function TideViews:now()
	return self.matchView.time
end

function TideViews:keep(root, life: number, update)
	table.insert(self.items, { root = root, start = self:now(), life = life, update = update })
end

function TideViews:enemyAt(p: number)
	local view = self.matchView.enemies.views[p]

	if view then
		return view.x, view.y
	end

	return nil, nil
end

function TideViews:fxFor(p: string)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx
	return if fx and fx.sprites:get(p) then fx else nil
end

local function dirIndex(angle: number, p: number) -- 1 equivalent call inferred from this helper
	return math.round(angle / (6.283185307179586 / p)) % p + 1
end

function TideViews:onWave(data)
	if #self.waves >= 12 then
		return
	end

	local root = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = self.effects
	})
	local dirX = math.cos(data.angle)
	local dirY = math.sin(data.angle)
	local v = data.look == "tsunami"

	local formatted = `fx_tide_crest_{v and "big_" or ""}`
	local v2 = self:fxFor(`{formatted}16`) and 16 or 8
	local formatted2 = `{formatted}{dirIndex(data.angle, v2)}` -- inferred equivalent call
	local fxFor = self:fxFor(formatted2)

	local crest = fxFor and fxFor:play(formatted2, data.x, data.y, { loop = true, always = true })
	local v3 = v and "fx_tide_wave_tsunami" or "fx_tide_wave"
	local fx

	if not crest then
		fx = self:fxFor(v3)
	end

	local v4 = crest and 0 or v and 13 or 9
	local beads = {}

	for i = 1, v4 do
		local v5 = (i - 1) / (v4 - 1) - 0.5
		local side = v5 * data.width
		local v6 = { side = side }

		if fx then
			v6.entry = fx:play(v3, data.x - dirY * side, data.y + dirX * side, {
				loop = true,
				always = true
			})
		end

		if not v6.entry then
			local v7 = (v and 46 or 30) * (1 - math.abs(v5) * 0.5)
			local v8 = if i % 2 == 0 then color3 else color
			v6.frame = circle(root, 0, 0, v7, v8, 0.15, 30)
		end

		beads[i] = v6
	end

	table.insert(self.waves, {
		root = root,
		fx = fx,
		crest = crest,
		crestFx = fxFor,
		beads = beads,
		x = data.x,
		y = data.y,
		dirX = dirX,
		dirY = dirY,
		speed = data.speed,
		length = data.length,
		start = self:now()
	})
	play("TidalWave", v and 1 or 0.75, v and "SkullBurst" or "Shockwave", 0.6, v and 0.7 or 1.15) -- inferred equivalent call
end

function TideViews:updateWaves()
	local now = self:now()

	for i = #self.waves, 1, -1 do
		local wave = self.waves[i]
		local trailed2 = math.min(wave.length, (now - wave.start) * wave.speed)
		local v = math.clamp((trailed2 / wave.length - 0.8) / 0.2, 0, 1)
		local v2 = nil
		local trailed = wave.trailed or 0

		if wave.crest then
			wave.crestFx:move(wave.crest, wave.x + wave.dirX * trailed2, wave.y + wave.dirY * trailed2)
		elseif trailed2 - trailed >= 60 then
			wave.trailed = trailed2
			v2 = self:fxFor("fx_tide_trail")
		end

		local fx = wave.fx

		for k, bead in wave.beads do
			local v3 = wave.x + wave.dirX * trailed2 - wave.dirY * bead.side
			local v4 = wave.y + wave.dirY * trailed2 + wave.dirX * bead.side

			if bead.entry and fx then
				fx:move(bead.entry, v3, v4)
			elseif bead.frame then
				bead.frame.Position = UDim2.fromOffset(v3, v4)
				bead.frame.BackgroundTransparency = v * 0.85 + 0.15
			end

			if v2 and k % 2 == 1 then
				v2:play("fx_tide_trail", v3, v4, { layer = "Marks" })
			end
		end

		if not (wave.length <= trailed2) then
			continue
		end

		for _, bead in wave.beads do
			if bead.entry and fx then
				fx:stop(bead.entry)
			end
		end

		if wave.crest then
			wave.crestFx:stop(wave.crest)
		end

		wave.root:Destroy()
		table.remove(self.waves, i)
	end
end

function TideViews:isSoaked(p: number): boolean
	local v = self.soakUntil[p]
	return v ~= nil and self:now() < v
end

function TideViews:onSoak(p)
	local untilTime = self:now() + (p.time or 3)
	local count = 0

	for _, v in p.ids or {} do
		local v2 = not self:isSoaked(v)
		self.soakUntil[v] = math.max(self.soakUntil[v] or 0, untilTime)

		if v2 and count < 8 then
			local fxFor = self:fxFor("fx_soak_splash")
			local enemyAt, v3 = self:enemyAt(v)

			if fxFor and enemyAt then
				count += 1
				fxFor:play("fx_soak_splash", enemyAt, v3, { layer = "Enemies", z = 906000 })
			end
		end

		local v3 = self.soaked[v]

		if v3 then
			v3.untilTime = math.max(v3.untilTime, untilTime)
		elseif self.soakCount < 40 then
			local root = Create("Frame", {
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				Parent = self.effects
			})
			local v4 = self:fxFor("fx_soak_drip") and "fx_soak_drip"
				or self:fxFor("fx_soak_drops_big") and "fx_soak_drops_big"
				or "fx_soak_drops"

			local fxFor = self:fxFor(v4)
			local enemyAt, v5 = self:enemyAt(v)
			local entry = fxFor and enemyAt and fxFor:play(v4, enemyAt, v5 - 46, { loop = true })

			if not entry then
				circle(root, -5, 0, 7, color, 0.1, 31)
				circle(root, 4, -4, 5, color3, 0.1, 31)
			end

			local fxFor2 = self:fxFor("fx_soak_puddle")

			local puddle = fxFor2
				and enemyAt
				and fxFor2:play("fx_soak_puddle", enemyAt, v5, {
					loop = true,
					layer = "Marks",
					z = 2
				})
			self.soaked[v] = {
				root = root,
				untilTime = untilTime,
				fx = fxFor,
				entry = entry,
				puddleFx = fxFor2,
				puddle = puddle
			}
			self.soakCount += 1
		end
	end
end

function TideViews:onPinned(p)
	local untilTime = self:now() + (p.time or 0.6)
	local pin = self.pins[p.id]

	if pin then
		pin.untilTime = untilTime
		return
	end

	if self.pinCount >= 40 then
		return
	end

	local root = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = self.ground
	})
	local fxFor = self:fxFor("fx_harpoon_pin")
	local enemyAt, v = self:enemyAt(p.id)
	local entry = fxFor
		and enemyAt
		and fxFor:play("fx_harpoon_pin", enemyAt, v, { loop = true, layer = "Marks", z = 3 })

	if not entry then
		ring(root, 0, 0, 34, color, 2, 6) -- inferred equivalent call
		circle(root, 0, 0, 6, color3, 0, 7)
	end

	self.pins[p.id] = { root = root, untilTime = untilTime, fx = fxFor, entry = entry }
	self.pinCount += 1
end

function TideViews:updatePins()
	local now = self:now()

	for k, pin in self.pins do
		local enemyAt, v = self:enemyAt(k)

		if enemyAt and not (pin.untilTime <= now) then
			if pin.entry then
				pin.fx:move(pin.entry, enemyAt, v)
			else
				pin.root.Position = UDim2.fromOffset(enemyAt, v)
			end
		else
			if pin.entry then
				pin.fx:stop(pin.entry)
			end

			pin.root:Destroy()
			self.pins[k] = nil
			self.pinCount -= 1
		end
	end
end

function TideViews:updateSoak()
	local now = self:now()

	for k, v in self.soakUntil do
		if v <= now then
			self.soakUntil[k] = nil
		end
	end

	for k, v in self.soaked do
		local enemyAt, stepY = self:enemyAt(k)

		if enemyAt and not (v.untilTime <= now) then
			if v.puddle then
				v.puddleFx:move(v.puddle, enemyAt, stepY)
			end

			if (v.stepAt or 0) <= now then
				v.stepAt = now + 0.4
				local v2 = v.stepX and (enemyAt - v.stepX) ^ 2 + (stepY - v.stepY) ^ 2 > 36
				v.stepX = enemyAt
				v.stepY = stepY
				local v3 = v2 and self:fxFor("fx_soak_step")

				if v3 then
					v3:play("fx_soak_step", enemyAt, stepY, { layer = "Marks", z = 3 })
				end
			end

			local v2 = math.abs((math.sin(now * 5 + k))) * 3 + 46

			if v.entry then
				v.fx:move(v.entry, enemyAt, stepY - v2)
			else
				v.root.Position = UDim2.fromOffset(enemyAt, stepY - v2)
			end
		else
			local v2 = enemyAt and v.entry and self:fxFor("fx_soak_shake")

			if v2 then
				v2:play("fx_soak_shake", enemyAt, stepY - 20, { layer = "Enemies", z = 906000 })
			end

			if v.entry then
				v.fx:stop(v.entry)
			end

			if v.puddle then
				v.puddleFx:stop(v.puddle)
			end

			v.root:Destroy()
			self.soaked[k] = nil
			self.soakCount -= 1
		end
	end
end

function TideViews:onWhirl(data)
	local whirl = self.whirls[data.id]

	if whirl then
		whirl.root:Destroy()
	end

	local abyss = data.look == "abyss"
	local root = Create("Frame", {
		Position = UDim2.fromOffset(data.x, data.y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = self.ground
	})

	local radius = Gear.Maelstrom and Gear.Maelstrom.radius or data.radius
	local big = not abyss

	if big then
		local radius2 = data.radius

		if radius * 1.15 < radius2 then
			big = self:fxFor("fx_maelstrom_big") ~= nil
		else
			big = false
		end
	end

	local v = abyss and "fx_maelstrom_abyss" or big and "fx_maelstrom_big" or "fx_maelstrom"
	local fxFor = self:fxFor(v)
	local entry = fxFor and fxFor:play(v, data.x, data.y, {
		loop = true,
		layer = "Marks",
		always = true
	})

	local dots = {}
	local fill, v2

	if not entry then
		local v3 = data.radius * 2
		local v4 = if abyss then color4 else color2
		fill = circle(root, 0, 0, v3, v4, 0.55, 2)
		local v5 = data.radius * 2
		local color6 = if abyss then color2 else color
		v2 = circle(root, 0, 0, v5, color6, 1, 3)
		Create("UIStroke", { Color = color6, Thickness = 3, Parent = v2 })

		for i = 1, 8 do
			dots[i] = circle(root, 0, 0, 10, color3, 0.2, 4)
		end
	end

	self.whirls[data.id] = {
		slot = data.slot,
		root = root,
		fx = fxFor,
		entry = entry,
		fill = fill,
		edge = v2,
		dots = dots,
		radius = data.radius,
		baseRadius = radius,
		abyss = abyss,
		big = big,
		start = self:now()
	}
	play("Maelstrom", 0.9, "Shockwave", 0.5, 0.7) -- inferred equivalent call
end

function TideViews:onWhirlMove(data)
	local whirl = self.whirls[data.id]

	if not whirl then
		return
	end

	whirl.root.Position = UDim2.fromOffset(data.x, data.y)

	if whirl.entry then
		whirl.fx:move(whirl.entry, data.x, data.y)
	end

	if data.radius and data.radius ~= whirl.radius and whirl.fill then
		whirl.radius = data.radius
		whirl.fill.Size = UDim2.fromOffset(data.radius * 2, data.radius * 2)
		whirl.edge.Size = UDim2.fromOffset(data.radius * 2, data.radius * 2)
	elseif data.radius and whirl.entry then
		whirl.radius = data.radius
		local v = not whirl.abyss

		if v then
			if data.radius > whirl.baseRadius * 1.15 then
				v = self:fxFor("fx_maelstrom_big") ~= nil
			else
				v = false
			end
		end

		if v and not whirl.big then
			whirl.fx:stop(whirl.entry)
			whirl.fx = self:fxFor("fx_maelstrom_big")
			whirl.entry = whirl.fx:play("fx_maelstrom_big", data.x, data.y, {
				loop = true,
				layer = "Marks",
				always = true
			})
			whirl.big = true
		end
	end
end

function TideViews.onWhirlEnd(p, p2)
	local whirl = p.whirls[p2.id]

	if whirl then
		if whirl.entry then
			whirl.fx:stop(whirl.entry)
		end

		whirl.root:Destroy()
		p.whirls[p2.id] = nil
	end
end

function TideViews.whirlCount(p, p2: number)
	local count = 0

	for _, whirl in p.whirls do
		if whirl.slot == p2 then
			count += 1
		end
	end

	return count
end

function TideViews:updateWhirls()
	local now = self:now()

	for _, whirl in self.whirls do
		local v = (now - whirl.start) * 2.4

		for k, dot in whirl.dots do
			local v2 = v + k / #whirl.dots * 3.141592653589793 * 2
			local v3 = whirl.radius * (0.35 + 0.55 * (k % 3 / 2))
			dot.Position = UDim2.fromOffset(math.cos(v2) * v3, math.sin(v2) * v3 * 0.6)
		end
	end
end

function TideViews:onGeyser(data)
	local parent = Create("Frame", {
		Position = UDim2.fromOffset(data.x, data.y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = self.effects
	})

	local v = data.look == "small" or data.look == "surf"
	local radius = data.radius

	local v2 = data.look == "surf" and "fx_tide_splash" or "fx_geyser"
	local fxFor = self:fxFor(v2)

	if fxFor and fxFor:play(v2, data.x, data.y, { z = 6, always = true }) then
		parent:Destroy()

		if not v then
			self.matchView:shake(4)
		end

		Sounds.play("Explosion", v and 0.35 or 0.55, 1.3)
	else
		local parent2 = ring(parent, 0, 0, radius * 0.4, color3, 4, 20) -- inferred equivalent call
		local create = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(radius * 0.5, 0),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			ZIndex = 21,
			Parent = parent
		})
		local v3

		if v then
			v3 = radius * 0.8
		else
			v3 = radius * 1.8
		end

		self:keep(parent, 0.7, function(transparency)
			local v4 = radius * 2 * (0.2 + 0.8 * transparency)
			parent2.Size = UDim2.fromOffset(v4, v4)
			local uiStroke = parent2:FindFirstChildOfClass("UIStroke")

			if uiStroke then
				uiStroke.Transparency = transparency
			end

			create.Size = UDim2.fromOffset(
				radius * 0.5 * (1 - 0.5 * transparency),
				v3 * math.sin(math.min(1, transparency * 1.6) * 3.141592653589793 * 0.5)
			)
			create.BackgroundTransparency = 0.2 + 0.8 * transparency
		end)

		if not v then
			self.matchView:shake(4)
		end

		Sounds.play("Explosion", v and 0.35 or 0.55, 1.3)
	end
end

local color6 = Color3.fromRGB(70, 150, 196)
function TideViews:armHole(p: number, p2)
	if not p2.x then
		return
	end

	self.armHoles = self.armHoles or {}
	local fxFor = self:fxFor("fx_kraken_puddle")

	if fxFor then
		local hole = fxFor:play("fx_kraken_puddle", p2.x, p2.y, {
			loop = true,
			layer = "Marks",
			z = 1,
			always = true
		})
		self.armHoles[p] = { fx = fxFor, hole = hole }
	else
		local v = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(p2.x, p2.y),
			Size = UDim2.fromScale(76, 36),
			BackgroundColor3 = color6,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = self.ground
		})

		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = v })
		self.armHoles[p] = { frame = v }
	end
end

function TideViews:closeArmHole(p: number)
	local v = self.armHoles and self.armHoles[p]

	if not v then
		return
	end

	self.armHoles[p] = nil

	if v.hole then
		v.fx:stop(v.hole)
	end

	if v.frame then
		v.frame:Destroy()
	end
end

function TideViews:armView(p: number?)
	local structures = self.matchView.structures
	local v = p and structures and structures.views[p]
	return if v and v.armPlay then v else nil
end

function TideViews:updateArms(p: number)
	local structures = self.matchView.structures

	if not structures then
		return
	end

	self.armSeen = self.armSeen or {}

	for k, view in structures.views do
		if not view.armTick then
			continue
		end

		local v = self.armSeen[k]

		if not v then
			self.armSeen[k] = p
			self:armHole(k, view)

			if Sounds.has("KrakenArmSummon") then
				local v2 = not (view.x and view.y) and 1 or self.matchView:volumeAt(view.x, view.y)
				Sounds.play("KrakenArmSummon", v2)
			end

			v = p
		end

		local duration = view.def and view.def.duration

		if duration and v + duration - 0.45 <= p and not view.armSinking then
			view.armSinking = true
			view.armPlay("sink")
		end

		view.armTick(p)
	end

	for k in self.armSeen do
		if structures.views[k] then
			continue
		end

		self.armSeen[k] = nil
		self:closeArmHole(k)
	end
end

function TideViews:onArmSlam(data)
	local armView = self:armView(data.id)

	local v = data.flip == true
	local dir = data.dir

	if dir == 3 or dir == 7 then
		if armView then
			v = not armView.slamFlip
		else
			v = false
		end
	end

	if armView then
		armView.slamFlip = v
		armView.armPlay("slam", v, dir)
	end

	local delay = data.delay or 0

	local v2 = armView
		and armView.def
		and armView.def.mastery
		and armView.def.mastery.elderArm
		and self:fxFor("fx_arm_slam_elder")
		and "fx_arm_slam_elder"
		or "fx_arm_slam"
	local fxFor = self:fxFor(v2)

	if fxFor then
		task.delay(delay, function()
			if self.dead then
				return
			end

			fxFor:play(v2, data.x, data.y, { layer = "Enemies", z = 906000, flipped = v })

			if data.twin then
				fxFor:play(v2, data.twin, data.twinY or data.y, {
					layer = "Enemies",
					z = 906000,
					flipped = not v
				})
			end

			Sounds.play("AbomSmash", 0.3, 1.3)
		end)
		return
	end

	local parent = ring(self.ground, data.x, data.y, 20, color5, 4, 5) -- inferred equivalent call
	local radius = data.radius
	self:keep(parent, 0.35 + delay, function(p)
		local transparency = math.max(0, p * (0.35 + delay) - delay) / 0.35
		local v3 = radius * 2 * (transparency * 0.7 + 0.3)
		parent.Size = UDim2.fromOffset(v3, v3)
		local uiStroke = parent:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Transparency = transparency
		end
	end)
	Sounds.play("AbomSmash", 0.3, 1.3)
end

function TideViews:update(_: number)
	local now = self:now()
	self:updateArms(now)

	for i = #self.items, 1, -1 do
		local item = self.items[i]
		local v = (now - item.start) / item.life

		if v >= 1 then
			item.root:Destroy()
			table.remove(self.items, i)
		elseif item.update then
			item.update(v)
		end
	end

	if #self.waves > 0 then
		self:updateWaves()
	end

	if next(self.whirls) then
		self:updateWhirls()
	end

	if self.soakCount > 0 then
		self:updateSoak()
	end

	if self.pinCount > 0 then
		self:updatePins()
	end
end

function TideViews:destroy()
	self.dead = true

	for k in self.armHoles or {} do
		self:closeArmHole(k)
	end

	for _, v in { self.items, self.waves } do
		for _, v2 in v do
			v2.root:Destroy()
		end
	end

	for _, v in { self.whirls, self.soaked, self.pins } do
		for _, v2 in v do
			v2.root:Destroy()
		end
	end
end

TideViews.handlers = {
	TidalWave = "onWave",
	Soak = "onSoak",
	Whirl = "onWhirl",
	WhirlMove = "onWhirlMove",
	WhirlEnd = "onWhirlEnd",
	Geyser = "onGeyser",
	ArmSlam = "onArmSlam",
	Pinned = "onPinned"
}

return TideViews