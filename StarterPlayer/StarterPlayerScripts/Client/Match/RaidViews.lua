local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapGeometry = require(ReplicatedStorage.Shared.MapGeometry)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local Style = require(script.Parent.Parent.UI.Style)
local GuideCard = require(script.Parent.Parent.UI.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Music = require(script.Parent.Parent.Music)
local Sounds = require(script.Parent.Parent.Sounds)
local TileStrip = require(script.Parent.Parent.Pixel.TileStrip)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local LowEnd = require(script.Parent.Parent.LowEnd)

local color = Color3.fromRGB(255, 40, 40)

local color2 = Color3.fromRGB(190, 90, 255)
local color3 = Color3.fromRGB(122, 92, 142)
local color4 = Color3.fromRGB(130, 215, 255)
local color5 = Color3.fromRGB(10, 20, 40)
local color6 = Color3.fromRGB(150, 225, 255)
local color7 = Color3.fromRGB(255, 120, 100)
local color8 = Color3.fromRGB(255, 220, 90)

local color9 = Color3.fromRGB(255, 60, 50)
local color10 = Color3.fromRGB(60, 230, 230)

local drag = Raid.patterns.Drag
local lanes = Raid.patterns.Lanes

local breakTiming = Raid.breakTiming

local v = { -165, -55, 55, 165 }
local v2 = { "breakL", "breakR", "breakLR" }

local v3 = { 3, 5 }

local v4 = { y = 0.66, width = 0.6 }

local color11 = Color3.fromRGB(214, 30, 30)
local color12 = Color3.fromRGB(70, 6, 6)
local color13 = Color3.fromRGB(255, 230, 128)

local v5 = {
	{ 0.22, 0.2 },
	{ 0.62, 0.32 },
	{ 0.38, 0.68 },
	{ 0.8, 0.8 }
}

local v6 = {}

local v7 = { 4, 8 }
local v8 = { 9, 12 }
local v9 = { 8, 12 }

local function randomIn(list) -- 7 equivalent calls inferred from this helper
	return list[1] + (list[2] - list[1]) * math.random()
end

local color14 = Color3.fromRGB(18, 15, 28)
local v10 = {
	{ 8, 4 },
	{ 12, 4 },
	{ 16, 4 },
	{ 20, 6 },
	{ 24, 8 }
}

local v11 = { 0.15, 0.5 }

local color15 = Color3.fromRGB(96, 62, 120)
local color16 = Color3.fromRGB(28, 22, 30)

local color17 = Color3.fromRGB(70, 150, 196)

local down = Raid.patterns.Slam.down

local v12 = {
	Land = { title = "RAID", banner = "RAID · THE KRAKEN", sub = "Gear up! They're coming aboard" },
	Board = { title = "BOARDING", banner = "THEY'RE CLIMBING ABOARD!", sub = "Clear the deck" },
	T1 = {
		title = "TENTACLES",
		banner = "TENTACLES!",
		sub = "Shoot the tentacles. Hit them when they slam down!"
	},
	Lull = { title = "IT DIVES", banner = "THE KRAKEN DIVES...", sub = "Hold the deck!" },
	T2 = {
		title = "TENTACLES II",
		banner = "MORE TENTACLES!",
		sub = "Dash to break free if one grabs you"
	},
	T3 = { title = "TENTACLES III", banner = "IT'S ANGRY!", sub = "Two at a time. Keep moving!" },
	Head = { title = "THE KRAKEN", banner = "THE KRAKEN RISES!", sub = "Hit its glowing eyes!" }
}

local v13 = {
	Board = 1,
	T1 = 2,
	T2 = 3,
	T3 = 4,
	Head = 5
}

local RaidViews = {}
RaidViews.__index = RaidViews

local function play(p: string, p2: string, p3: number, p4: number?) -- 29 equivalent calls inferred from this helper
	if Sounds.has(p) then
		Sounds.play(p, p3)
	else
		Sounds.play(p2, p3, p4)
	end
end

function RaidViews.new(matchView, data)
	local object = setmetatable({}, RaidViews)
	object.matchView = matchView
	local layers = matchView.view.layers
	object.ground = layers.Night
	object.effects = layers.Effects
	object.text = layers.Text
	object.items = {}
	object.grabs = {}
	object.phase = nil
	object.step = 0
	object.medals = 0
	object.tentaclesDead = 0
	object.bosses = {}
	object.riseSpots = {}
	object.holes = {}
	object.lyingFx = {}
	object.breachFx = {}
	object.whirl = nil
	object.helps = {}
	object.tiles = {}
	object.shells = {}
	object:warmFloors()

	if not data then
		return object
	end

	object.tentaclesDead = math.max(0, data.dead or 0)
	object:setPhase(data.phase, true)
	object:setHeadLines(data.headLines)

	if data.enraged then
		object:setEnraged(true)
	end

	if data.head then
		object:headMusic()
	end

	for _, v14 in data.breaks or {} do
		object:applyBreak(v14.side, v14.x, true)
	end

	return object
end

function RaidViews:now()
	return self.matchView.time
end

local function block(parent, p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, backgroundTransparency: number, value: number?)
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		ZIndex = value or 4,
		Parent = parent
	})
end

local function holder(parent) -- 20 equivalent calls inferred from this helper
	return Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent
	})
end

local function outline(parent, color18: Color3) -- 1 equivalent call inferred from this helper
	Create("UIStroke", {
		Color = color18,
		Thickness = 3,
		Transparency = 0.05,
		LineJoinMode = Enum.LineJoinMode.Miter,
		Parent = parent
	})
end

function RaidViews:keep(root, life: number, update)
	table.insert(self.items, { root = root, start = self:now(), life = life, update = update })
end

function RaidViews:label(p: number, p2: number, text: string, textColor: Color3, p3: number)
	local create = Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(200, 30),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = textColor,
		TextStrokeTransparency = 0.2,
		TextSize = 24,
		Font = Enum.Font.FredokaOne,
		ZIndex = 50,
		Parent = self.text
	})

	self:keep(create, p3, function(p4)
		create.Position = UDim2.fromScale(p, p2 - math.abs((math.sin(p4 * p3 * 6))) * 6)
	end)
	return create
end

function RaidViews:setPhase(phase: string?, flag: boolean?)
	local v14 = phase and v12[phase]

	if not v14 then
		return
	end

	self.phase = phase
	local matchView = self.matchView

	if matchView.hud.setRaid then
		matchView.hud:setRaid(v14.title, v14.sub)
	end

	local currentStep = v13[phase]

	if currentStep then
		if not flag and currentStep ~= self.currentStep then
			self.tentaclesDead = 0
		end

		self.currentStep = currentStep
		self.step = currentStep - 1
	elseif phase == "Lull" then
		self.step = math.max(self.step, self.currentStep or 0)
		self.currentStep = nil
	end

	local reward = Raid.rewards[phase]

	if reward then
		self.medals = math.max(self.medals, reward.medals or 0)
	end

	if matchView.hud.setRaidStage then
		matchView.hud:setRaidStage(self.currentStep, self.step, self.medals)
	end

	if flag then
		return
	end

	local v15

	if phase == "Head" then
		v15 = v4
	end

	local hud = matchView.hud
	local banner = v14.banner
	local v16

	if phase == "Head" or phase == "T3" then
		v16 = color7
	else
		v16 = color6
	end

	hud:showBanner(banner, v16, 3, v14.sub, v15)

	if phase == "Lull" or phase == "Head" then
		play("KrakenDive", "Boss", 0.6, 0.7) -- inferred equivalent call
	elseif phase ~= "Land" and phase ~= "Board" then
		play("KrakenRoar", "Abomination", 0.6, 0.8) -- inferred equivalent call
	end
end

function RaidViews:onPhase(p)
	self:setPhase(p.phase, false)
end

function RaidViews:onRise(data)
	if data.spot then
		self.riseSpots[data.spot] = { x = data.x, y = data.y }
	end

	local parent = holder(self.ground) -- inferred equivalent call
	local parent2 = block(parent, data.x, data.y, 30, 16, color5, 0.4, 3)
	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	self:keep(parent, data.delay or 1.5, function(p)
		parent2.Size = UDim2.fromScale(30 + 70 * p, 16 + 30 * p)
		parent2.BackgroundTransparency = 0.6 - 0.3 * p
	end)
	play("KrakenRise", "Shockwave", self.matchView:volumeAt(data.x, data.y) * 0.6, 0.6) -- inferred equivalent call
end

function RaidViews:setHeadLines(value: number?)
	local hud = self.matchView.hud

	if typeof(value) == "number" and value > 0 and hud.setRaidHeadLines then
		hud:setRaidHeadLines(value)
	end
end

function RaidViews:onHeadRise(data)
	self:setHeadLines(data.lines)
	local delay = data.delay or 3
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local x = data.x
	local v14 = data.y + 90
	self:stopHeadSwell()

	local entry = fx and fx:play("fx_kraken_head_swell", x, v14, {
		loop = true,
		layer = "Marks",
		z = 3,
		always = true
	})

	if entry then
		self.headSwell = { fx = fx, entry = entry }

		local v15 = 0
		local v16 = false
		self:keep(holder(self.effects), delay, function(p) -- inferred equivalent call
			local v17 = p * delay

			if not v16 and delay - 1 <= v17 and self.headSwell and self.headSwell.entry == entry then
				v16 = true
				local entry2 = fx:play("fx_kraken_head_swell_big", x, v14, {
					loop = true,
					layer = "Marks",
					z = 3,
					always = true
				})

				if entry2 then
					fx:stop(entry)
					self.headSwell.entry = entry2
				end
			end

			if v15 <= v17 and self.headSwell then
				v15 = v17 + 0.35 + -0.27999999999999997 * p
				local v18 = 70 + 60 * p
				local v19 = x + (math.random() * 2 - 1) * v18
				local v20 = v14 - 6 - math.random() * 18

				if not fx:play(math.random() < 0.65 and "fx_bubble" or "fx_kraken_splash_s", v19, v20, {
					layer = "Effects",
					z = 2,
					always = true
				}) then
					fx:play("fx_kraken_splash_s", v19, v20, {
						layer = "Effects",
						z = 2,
						always = true
					})
				end
			end
		end)
	else
		local parent = holder(self.ground) -- inferred equivalent call
		local parent2 = block(parent, data.x, data.y, 60, 40, color5, 0.4, 3)
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
		self:keep(parent, delay, function(p)
			parent2.Size = UDim2.fromScale(60 + 160 * p, 40 + 90 * p)
			parent2.Rotation = 0
		end)
	end

	play("KrakenRise", "Boss", 0.8, 0.55) -- inferred equivalent call
	self:headMusic()
end

function RaidViews:stopHeadSwell()
	local headSwell = self.headSwell

	if headSwell then
		self.headSwell = nil
		headSwell.fx:stop(headSwell.entry)
	end
end

function RaidViews:headMusic()
	local matchView = self.matchView

	if self.headMusicOn then
		return
	end

	self.headMusicOn = true
	matchView:bossMusic(true)
	matchView.bossMusicSeen = false
	matchView.raidBossMusic = true
end

function RaidViews:enemyAt(p: number)
	local view = self.matchView.enemies.views[p]

	if view then
		return view.x, view.y, view
	end

	return nil, nil, nil
end

function RaidViews:band(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, backgroundColor: Color3)
	local v14 = math.cos(p3)
	local v15 = math.sin(p3)
	local parent = holder(self.ground) -- inferred equivalent call

	if math.abs(v14) < 0.999 and math.abs(v15) < 0.999 then
		local parent2 = block(parent, p + v14 * p4 / 2, p2 + v15 * p4 / 2, p4, p5, backgroundColor, 0.6, 4)
		parent2.Rotation = math.deg(p3)
		local create = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = parent2
		})

		self:keep(parent, p6 + 0.15, function(p7)
			create.Size = UDim2.fromScale(math.min(1, p7 * (p6 + 0.15) / p6), 1)
		end)
	else
		local v16 = math.round(v14)
		local v17 = math.round(v15)
		local v18 = p + v16 * p4 / 2
		local v19 = p2 + v17 * p4 / 2
		local v20 = if v16 == 0 then p5 else p4
		local v21 = if v17 == 0 then p5 else p4
		block(parent, v18, v19, v20, v21, backgroundColor, 0.6, 4)
		local v22 = block(parent, p, p2, 0, 0, backgroundColor, 0.3, 5)
		v22.AnchorPoint = Vector2.new(v16 < 0 and 1 or v16 > 0 and 0 or 0.5, v17 < 0 and 1 or v17 > 0 and 0 or 0.5)
		self:keep(parent, p6 + 0.15, function(p7)
			local v23 = math.min(1, p7 * (p6 + 0.15) / p6)
			local v24

			if v16 == 0 then
				v24 = p5
			else
				v24 = p4 * v23
			end

			local v25

			if v17 == 0 then
				v25 = p5
			else
				v25 = p4 * v23
			end

			v22.Size = UDim2.fromScale(v24, v25)
		end)
	end
end

local function bead(parent, p: number, p2: number, p3: number, color18: Color3, backgroundTransparency: number, p4: number?)
	local parent2 = block(parent, p, p2, p3, p3, color18, backgroundTransparency, p4)
	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	return parent2
end

function RaidViews:onTentacleAttack(data)
	local matchView = self.matchView
	local delay = data.delay or 1
	local v14

	if data.kind == "Slam" then
		v14 = self:figureOf(data.id)
	else
		v14 = false
	end

	local v15 = v14 and v14.playSequence and v14:playSequence("windup", "up", "tremble")

	if v15 then
		local v16 = {}
		self.windups = self.windups or {}
		self.windups[data.id] = v16
		task.delay(delay, function()
			if not self.dead and self.windups[data.id] == v16 then
				self:strike(data.id, data.rest, data.down)
			end
		end)

		local slamTime = self:slamTime()

		if slamTime > 0 and slamTime + 0.1 < delay then
			task.delay(delay - slamTime, function()
				if not self.dead and self.windups[data.id] == v16 then
					self:clip(data.id, "slam", true)
				end
			end)
		end
	else
		self:clip(
			data.id,
			data.kind == "Slam" and "slam" or data.kind == "Grab" and "grab" or "sweep",
			data.kind ~= "Sweep"
		)
	end

	if data.id then
		self.attackSerials = self.attackSerials or {}
		self.attackSerials[data.id] = (self.attackSerials[data.id] or 0) + 1
	end

	if data.kind == "Slam" and data.rest and data.id and not v15 then
		local attackSerial = self.attackSerials[data.id]
		task.delay(delay + 0.32, function()
			if not self.dead and self.attackSerials[data.id] == attackSerial then
				if self.struckAt then
					self.struckAt[data.id] = nil
				end

				self:clip(data.id, nil)
			end
		end)
	end

	if data.kind == "Grab" then
		self:clipAfter(data.id, delay + 0.4, nil)
	end

	if data.kind == "Slam" then
		if data.id and not data.ink then
			self.slams = self.slams or {}

			local view = self.matchView.enemies.views[data.id]
			local slams = self.slams
			local id = data.id
			local v16 = {
				angle = data.angle,
				length = data.length,
				x = data.x,
				y = data.y,
				rootX = 0,
				rootY = 0
			}
			local rootX

			if view then
				rootX = view.x
			end

			v16.rootX = rootX
			local rootY

			if view then
				rootY = view.y
			end

			v16.rootY = rootY
			slams[id] = v16
		end

		self:band(data.x, data.y, data.angle, data.length, data.width, delay, color)
		local v16 = math.cos(data.angle)
		local v17 = math.sin(data.angle)

		task.delay(delay, function()
			if self.dead then
				return
			end

			play("KrakenSlam", "AbomSmash", matchView:volumeAt(data.x, data.y), 0.8 + 0.06 * (data.order or 0)) -- inferred equivalent call
			self:impact(data.x, data.y, v16, v17, data.length, data.width or 80)
		end)
	elseif data.kind == "Grab" then
		local parent = holder(self.ground) -- inferred equivalent call
		local parent2 = block(parent, data.x, data.y, data.radius * 2, data.radius * 2, color2, 0.6, 4)
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
		self:keep(parent, delay + 0.1, function(p)
			parent2.BackgroundTransparency = 0.6 - math.min(1, p) * 0.3
		end)

		if data.target == matchView.slot then
			matchView.hud:showBanner("A TENTACLE IS REACHING FOR YOU!", color2, 1.2, "Move out of the circle!")
		end
	end
end

function RaidViews:sweepBody(p: number, p2: number, p3: number, p4: number, duration: number, p5: number, p6: number, value: number?)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx
	local v14 = pixel and pixel.sprites:get("zombie_KrakenTentacle_sweep_lie_1") ~= nil
	local parent = holder(self.ground) -- inferred equivalent call
	local v15

	if v14 then
		v15 = nil
	else
		v15 = block(parent, p, p2, p6, drag.width * 0.8, color15, 0.05, 6)
		outline(v15, color5) -- inferred equivalent call
	end

	local v16 = { index = nil, entry = nil, dust = 0 }

	local function show(p7: number)
		if v15 then
			v15.Position = UDim2.fromScale(p + math.cos(p7) * p6 / 2, p2 + math.sin(p7) * p6 / 2)
			v15.Rotation = math.deg(p7)
		else
			local v17 = math.round(p7 / 0.39269908169872414) % 16 + 1

			if v17 ~= v16.index and fx then
				if v16.entry then
					fx:stop(v16.entry)
				end

				v16.entry = fx:play(`zombie_KrakenTentacle_sweep_lie_{v17}`, p, p2, {
					loop = true,
					layer = "Enemies",
					z = value or 100000,
					always = true
				})

				v16.index = v17
			end
		end
	end
	show(p3)
	local v17 = duration + p5
	self:keep(parent, v17, function(p7)
		local v18 = math.min(1, p7 * v17 / duration)
		show(p3 + (p4 - p3) * v18)
		local v19 = math.floor(v18 * 4)

		while v16.dust < v19 and fx do
			v16.dust += 1
			local v20 = p3 + (p4 - p3) * (v16.dust / 4)

			for _, v21 in { 0.5, 0.9 } do
				fx:play("fx_kraken_slam_dust", p + math.cos(v20) * p6 * v21, p2 + math.sin(v20) * p6 * v21, {
					layer = "Effects",
					z = 2
				})
			end
		end
	end)
	task.delay(v17, function()
		if v16.entry and fx then
			fx:stop(v16.entry)
		end
	end)
	task.delay(duration, function()
		if not self.dead then
			self:tipGlow(p + math.cos(p4) * (p6 - 26), p2 + math.sin(p4) * (p6 - 26), p5)
		end
	end)
end

function RaidViews:tipGlow(p: number, p2: number, duration: number)
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local v14 = fx and fx:play("fx_kraken_tip_glow", p, p2, {
		loop = true,
		layer = "Effects",
		z = 3,
		always = true
	})
	local v15 = false
	local function stop()
		if v14 and not v15 then
			v15 = true
			fx:stop(v14)
		end
	end

	if v14 then
		task.delay(duration, stop)
	end

	return stop
end

function RaidViews:onTentacleDown(p)
	local time = p.time or 2.5

	if self.windups and self.windups[p.id] then
		self:strike(p.id)
	end

	local v14 = self.lyingUntil and self.lyingUntil[p.id]

	if not (v14 and os.clock() < v14) then
		self:pinRoot(p.id, time)
		self:lie(p, time)
	end
end

function RaidViews:strike(id: number, flag: boolean?, p: number?)
	self.windups[id] = nil
	local v14 = flag and 0.32 or p or down
	self.lyingUntil = self.lyingUntil or {}
	self.lyingUntil[id] = os.clock() + v14
	self:pinRoot(id, v14)
	self:lie({ id = id }, v14)
end

function RaidViews:slamTime()
	local pixel = self.matchView.pixel
	local zombieKrakenTentacleSlam = pixel and pixel.sprites:get("zombie_KrakenTentacle_slam")

	if
		zombieKrakenTentacleSlam
		and typeof(zombieKrakenTentacleSlam.fps) == "number"
		and zombieKrakenTentacleSlam.fps > 0
	then
		return #zombieKrakenTentacleSlam.frames / zombieKrakenTentacleSlam.fps
	end

	return 0
end

function RaidViews:pinRoot(p: number, p2: number)
	local v14 = self.slams and self.slams[p]
	local view = self.matchView.enemies.views[p]

	if view and v14 and v14.rootX then
		view.drawPin = {
			x = v14.rootX,
			y = v14.rootY,
			untilAt = self.matchView.enemies.time + p2 + 0.4
		}
	end
end

function RaidViews:lieDiagonal(p: number, data, life: number)
	local matchView = self.matchView
	local fx = matchView.pixel and matchView.pixel.fx
	local view = matchView.enemies.views[p]
	local rootX = data.rootX or view and view.x
	local rootY = data.rootY or view and view.y

	if not (fx and rootX) then
		return
	end

	local v14 = math.round(data.angle / 0.39269908169872414) % 16 + 1
	local figure = self:figureOf(p)

	if fx:play(`zombie_KrakenTentacle_sweep_lie_{v14}`, rootX, rootY, {
		life = life,
		layer = "Enemies",
		z = figure and figure.depth or 100000,
		always = true
	}) and view then
		local time = matchView.enemies.time
		view.hideUntil = time + life
		view.drawPin = {
			x = rootX,
			y = rootY,
			untilAt = time + life + 0.4
		}
	end

	self:clipAfter(p, life, nil)
end

function RaidViews:impact(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local v14 = p + p3 * p5
	local v15 = p2 + p4 * p5

	if not fx then
		self:splash(v14, v15, 0.8)
		return
	end

	local v16 = -p4

	if self.matchView.pixel.sprites:get("fx_kraken_slam_dust") then
		for i = 1, 4 do
			local v17 = (i - 0.5) / 4
			fx:play("fx_kraken_slam_dust", p + p3 * p5 * v17, p2 + p4 * p5 * v17, {
				layer = "Effects",
				z = 2,
				delay = (i - 1) * 0.03
			})
		end

		fx:play("fx_kraken_splash_l", v14, v15, { layer = "Effects", z = 3 })
	else
		for i = 1, 4 do
			local v17 = (i - 0.5) / 4
			local v18 = (i % 2 == 0 and 1 or -1) * p6 * 0.4
			local v19 = p + p3 * p5 * v17
			local v20 = p2 + p4 * p5 * v17
			fx:play("fx_dust", v19 + v16 * v18, v20 + p3 * v18, { layer = "Effects", z = 2 })
			fx:play("fx_dust", v19 - v16 * v18 * 0.6, v20 - p3 * v18 * 0.6, {
				layer = "Effects",
				z = 2,
				delay = 0.06
			})

			if i % 2 == 1 then
				fx:play("fx_kraken_splash_s", v19 - v16 * v18, v20 - p3 * v18, {
					layer = "Effects",
					z = 3,
					delay = 0.03
				})
			end
		end

		fx:play("fx_kraken_splash_l", v14, v15, { layer = "Effects", z = 3 })
	end
end

function RaidViews:lie(p, p2: number)
	local v14 = self.slams and self.slams[p.id]

	if v14 and math.abs((math.cos(v14.angle))) < 0.999 and math.abs((math.sin(v14.angle))) < 0.999 then
		self:lieDiagonal(p.id, v14, p2)
		return
	end

	local v15 = self.sides and self.sides[p.id]
	local v16

	if v15 == "W" or v15 == "E" then
		local pixel = self.matchView.pixel
		v16 = pixel and pixel.sprites:get("zombie_KrakenTentacle_down_h") and "down_h" or nil

		if v16 then
			self:faceFor(p.id, v15 == "E" and -1 or 1, p2)
		end
	else
		v16 = "down"
	end

	if v16 then
		self:clip(p.id, v16, true)
		self:alignLying(p.id, v15 == "E")
	end

	self:clipAfter(p.id, p2, nil)
	self:lyingBody(p, v16 == "down_h", p2)
end

function RaidViews:alignLying(p: number, flag: boolean)
	local view = self.matchView.enemies.views[p]
	local v14 = self.slams and self.slams[p]
	local figure = self:figureOf(p)
	local drawPin = view and view.drawPin

	if not (drawPin and v14 and figure) then
		return
	end

	local v15 = math.abs((math.sin(v14.angle))) > 0.7
	local attackPoint, v16 = figure:attackPoint("tip", not v15 and (flag and -1 or 1) or nil)

	if not attackPoint then
		return
	end

	if v15 then
		drawPin.x = v14.x - attackPoint
	else
		drawPin.y = v14.y - v16
	end

	local x = drawPin.x
	local y = drawPin.y
	v14.rootX = x
	v14.rootY = y
end

function RaidViews:onTentacleDead(p)
	self.tentaclesDead += 1
	self:stopBreachFx(p.id)
	self:clearLying(p.id)
	local v14, v15 = self:enemyAt(p.id)
	local v16 = self.tentacleAt and self.tentacleAt[p.id]

	if not v14 and v16 then
		v14 = v16[1]
		v15 = v16[2]
	end

	if self.tentacleAt then
		self.tentacleAt[p.id] = nil
	end

	if v14 then
		local parent = holder(self.effects) -- inferred equivalent call
		local parent2 = bead(parent, v14, v15, 40, color4, 0.2, 20)
		self:keep(parent, 0.6, function(p2)
			parent2.Size = UDim2.fromScale(40 + 120 * p2, 40 + 120 * p2)
			parent2.BackgroundTransparency = 0.2 + 0.8 * p2
		end)
		play("KrakenSink", "Explosion", self.matchView:volumeAt(v14, v15) * 0.7, 0.6) -- inferred equivalent call
		self:screech("KrakenScreechHurt", self.matchView:volumeAt(v14, v15) * 0.9)
	end
end

function RaidViews:onGrabbed(data)
	self:freeGrab(data.slot)
	self:clip(data.id, "grab", true)
	self.grabTentacle = self.grabTentacle or {}
	self.grabTentacle[data.slot] = data.id
	local root = holder(self.effects) -- inferred equivalent call
	local beads = {}

	for _ = 1, 40 do
		local parent = bead(root, 0, 0, 14, color3, 0, 18)
		parent.Visible = false
		table.insert(beads, parent)
	end

	local matchView = self.matchView
	local fx = matchView.pixel and matchView.pixel.fx

	local struggle = fx
		and fx:play("fx_kraken_grab_struggle", 0, 0, {
			loop = true,
			layer = "Effects",
			z = 6,
			always = true
		})
	self.grabs[data.slot] = { id = data.id, root = root, beads = beads, struggle = struggle }

	if data.slot == matchView.slot then
		matchView.grabbedMe = true
		local squeeze = data.squeeze or 0

		if squeeze > 0 then
			matchView.hud:showBanner("IT'S SQUEEZING YOU!", color2, squeeze, "Your squad can shoot it to free you")
			task.delay(squeeze, function()
				if not self.dead and self.grabs[data.slot] then
					matchView.hud:showBanner("DASH TO BREAK FREE!", color2, 2)
					self:glowDash(true)
				end
			end)
		else
			matchView.hud:showBanner("DASH TO BREAK FREE!", color2, data.time or 2)
			self:glowDash(true)
		end
	end

	play("KrakenGrab", "Abomination", 0.7, 1.2) -- inferred equivalent call
end

function RaidViews:onGrabHelp(data)
	self:clearHelp(data.slot)
	local matchView = self.matchView
	local fx = matchView.pixel and matchView.pixel.fx
	local untilTime = data.untilTime or 1.5
	local v14 = {
		untilTime = self:now() + untilTime,
		id = data.id,
		slot = data.slot
	}

	if fx then
		v14.target = fx:play("fx_kraken_wrist_glow", 0, 0, {
				loop = true,
				layer = "Effects",
				z = 40,
				always = true
			})
			or fx:play("fx_raid_free_target", 0, 0, {
				loop = true,
				layer = "Effects",
				z = 40,
				always = true
			})
	end

	self.helps[data.slot] = v14

	if data.slot ~= matchView.slot then
		matchView.hud:showBanner(
			"A TENTACLE GRABBED A TEAMMATE!",
			color10,
			untilTime,
			"Shoot that tentacle to free them!"
		)
	end
end

function RaidViews:clearHelp(p: number)
	local help = self.helps[p]

	if not help then
		return
	end

	self.helps[p] = nil
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx then
		if help.help then
			fx:stop(help.help)
		end

		if help.target then
			fx:stop(help.target)
		end
	end

	if help.text then
		help.text:Destroy()
	end
end

function RaidViews:updateHelps()
	local matchView = self.matchView
	local now = self:now()
	local fx = matchView.pixel and matchView.pixel.fx

	for k, help in self.helps do
		if help.untilTime <= now or not self.grabs[k] then
			self:clearHelp(k)
		else
			local v14, v15

			if k == matchView.slot then
				v14 = matchView.localPlayer.x
				v15 = matchView.localPlayer.y
			else
				v14, v15 = matchView:shooterPosition(k)
			end

			if v14 then
				if help.help and fx then
					fx:move(help.help, v14, v15 - 88)
				elseif help.text then
					help.text.Position = UDim2.fromScale(v14, v15 - 80)
				end
			end

			local enemyAt, v16 = self:enemyAt(help.id)

			if enemyAt and help.target and fx then
				fx:move(help.target, enemyAt, v16 - 10)
			end
		end
	end
end

function RaidViews:freeGrab(p: number)
	local grab = self.grabs[p]

	if grab then
		grab.root:Destroy()
		local fx = self.matchView.pixel and self.matchView.pixel.fx

		if grab.struggle and fx then
			fx:stop(grab.struggle)
		end

		self.grabs[p] = nil
	end

	if p == self.matchView.slot then
		self.matchView.grabbedMe = false
		self:glowDash(false)
	end
end

function RaidViews:glowDash(flag: boolean)
	if self.dashGlow then
		self.dashGlow.destroy()
		self.dashGlow = nil
	end

	if not flag then
		return
	end

	local matchView = self.matchView
	local dash = matchView.controls and matchView.controls.dash

	if dash and not InputMode.isGamepad() then
		self.dashGlow = GuideCard.highlight(dash.base, nil, "none", nil, nil, nil, true)
	elseif matchView.hud.dashTile then
		self.dashGlow = GuideCard.highlight(matchView.hud.dashTile.root, nil, "left")
	end
end

function RaidViews:onGrabFree(p)
	self:freeGrab(p.slot)
	self:clearHelp(p.slot)
	local v14 = self.grabTentacle and self.grabTentacle[p.slot]

	if v14 then
		self.grabTentacle[p.slot] = nil
		self:clip(v14, nil)
	end
end

function RaidViews:updateGrabs()
	local matchView = self.matchView

	for k, grab in self.grabs do
		local enemyAt, v14 = self:enemyAt(grab.id)
		local v15, v16

		if k == matchView.slot then
			v15 = matchView.localPlayer.x
			v16 = matchView.localPlayer.y
		else
			v15, v16 = matchView:shooterPosition(k)
		end

		if enemyAt and v15 then
			local fx = grab.struggle and matchView.pixel and matchView.pixel.fx

			if fx then
				fx:move(grab.struggle, v15, v16)
			end

			local v17 = v15 - enemyAt
			local v18 = v16 - v14
			local v19 = math.clamp(math.floor(math.sqrt(v17 * v17 + v18 * v18) / 12), 1, 40)

			for k2, bead2 in grab.beads do
				if k2 <= v19 then
					local v20 = k2 / v19
					bead2.Position = UDim2.fromScale(enemyAt + v17 * v20, v14 + v18 * v20)
					bead2.Visible = true
				else
					bead2.Visible = false
				end
			end
		else
			for _, bead2 in grab.beads do
				bead2.Visible = false
			end
		end
	end
end

function RaidViews:onHeadAttack(p)
	self:clip(p.id, "roar")

	if p.kind == "Call" then
		play("KrakenRoar", "Abomination", 0.9, 0.6) -- inferred equivalent call
		self:screech("KrakenHeadRoar", 0.9)
	end
end

function RaidViews:onHeadWeak(p)
	self:clip(p.id, "weak", true)
	self:clipAfter(p.id, p.time or 3, nil)
end

function RaidViews:onHeadLow(p)
	self:onEnrage(p)
end

function RaidViews:onBand(p)
	self:clip(p.id, "roar")
	play("KrakenRoar", "Abomination", 0.8, 0.7) -- inferred equivalent call
	self:screech("KrakenHeadRoar", 1)
end

function RaidViews:onEnrage(p)
	local matchView = self.matchView
	self:clip(p.id, "roar")

	if matchView.hud.bossCall then
		matchView.hud:bossCall()
	end

	play("KrakenRoar", "Abomination", 1, 0.55) -- inferred equivalent call
	self:screech("KrakenHeadRoar", 1, 0.9)
	self:setEnraged(true, p.id)
end

function RaidViews:setEnraged(enraged: boolean, p: number?)
	self.enraged = enraged
	self.headId = p or self.headId
	local figure = self:figureOf(self.headId)

	if figure and figure.setAction then
		figure:setAction(enraged and "rage" or figure:hasAction("breathe") and "breathe" or nil)
	end

	Music.setSpeed(enraged and 1.08 or 1, 1)

	if enraged and not self.rage then
		local root = holder(self.ground) -- inferred equivalent call
		self.rage = {
			root = root,
			glow = bead(root, 0, 0, 260, color9, 0.8, 2)
		}
	elseif not enraged and self.rage then
		self.rage.root:Destroy()
		self.rage = nil
	end
end

function RaidViews:updateRage()
	local rage = self.rage

	if not rage then
		return
	end

	local enemyAt, v14 = self:enemyAt(self.headId)

	if not enemyAt then
		rage.glow.Visible = false
		return
	end

	local v15 = math.sin(os.clock() * 7) * 0.5 + 0.5
	rage.glow.Visible = true
	rage.glow.Position = UDim2.fromScale(enemyAt, v14 + 40)
	rage.glow.Size = UDim2.fromScale(v15 * 40 + 240, (v15 * 40 + 240) * 0.6)
	rage.glow.BackgroundTransparency = (1 - v15) * 0.3 + 0.55
end

function RaidViews:onHeadFlinch(p)
	local figure = self:figureOf(p.id)
	self:clip(p.id, figure and figure:hasAction("shudder") and "shudder" or "hit")
end

function RaidViews:updateHeadIdle()
	local headId = self.headId
	local v14

	if headId and not self.headDying then
		v14 = self:figureOf(headId)
	else
		v14 = nil
	end

	if not v14 then
		return
	end

	local v15 = self.enraged and "rage" or v14:hasAction("breathe") and "breathe" or nil

	if v14.action ~= v15 then
		v14:setAction(v15)
	end

	if v14.clip then
		return
	end

	local now = self:now()
	local headIdle = self.headIdle

	if not headIdle then
		headIdle = { look = 0, shudder = 0, spout = 0 }
		headIdle.look = now + randomIn(v7) -- inferred equivalent call
		headIdle.shudder = now + randomIn(v8) -- inferred equivalent call
		headIdle.spout = now + randomIn(v9) -- inferred equivalent call

		self.headIdle = headIdle
	end

	if headIdle.spout <= now then
		headIdle.spout = now + randomIn(v9) -- inferred equivalent call
		headIdle.look = math.max(headIdle.look, now + 1.5)

		if v14:hasAction("inhale") and v14:playClip("inhale", true) then
			task.delay(0.5, function()
				if self.dead or self.headDying then
					return
				end

				local fx = self.matchView.pixel and self.matchView.pixel.fx
				local enemyAt, v16 = self:enemyAt(headId)
				local attackPoint, v17 = v14:attackPoint("top")

				if fx and enemyAt then
					fx:play("fx_kraken_geyser", enemyAt + (attackPoint or 0), v16 + (v17 or -150), {
						layer = "Effects",
						z = 4,
						always = true
					})
				end

				play("KrakenSink", "Shockwave", 0.5, 1.2) -- inferred equivalent call
				self:clipAfter(headId, 0.4, nil)
			end)
		end
	elseif headIdle.shudder <= now then
		headIdle.shudder = now + randomIn(v8) -- inferred equivalent call

		if v14:hasAction("shudder") then
			v14:playClip("shudder")
		end
	elseif headIdle.look <= now then
		headIdle.look = now + randomIn(v7) -- inferred equivalent call

		if v14:hasAction("look") then
			v14:playClip("look")
		end
	end
end

function RaidViews:onClear(_)
	local matchView = self.matchView
	local fx = matchView.pixel and matchView.pixel.fx
	self.cleared = true
	self.medals = math.max(self.medals, Raid.rewards.Clear.medals)

	if matchView.hud.setRaidStage then
		matchView.hud:setRaidStage(self.currentStep, self.step, self.medals)
	end

	if matchView.hud.setRaidText then
		matchView.hud:setRaidText("THE KRAKEN IS DOWN!")
	end

	for k, v14 in self.sides or {} do
		local view = matchView.enemies.views[k]

		if not view then
			continue
		end

		local drawPin = view.drawPin
		local x

		if drawPin then
			x = drawPin.x
		else
			x = view.x
		end

		local y

		if drawPin then
			y = drawPin.y
		else
			y = view.y
		end

		local flipped = v14 == "E"
		local v15 = fx and fx:play("zombie_KrakenTentacle", x, y, {
			loop = true,
			layer = "Enemies",
			z = 1,
			always = true,
			flipped = flipped
		})

		for i = 1, 5 do
			local v16 = x
			local v17 = y
			local v18 = i
			task.delay(((i - 0.5) / 5) ^ (20 / 11) * 3, function()
				if self.dead then
					return
				end

				local v19 = v16 + (math.random() * 2 - 1) * 26
				local v20 = v17 - 20 - math.random() * 110
				local v21 = v18 == 5 and "fx_boom_m" or "fx_boom_s"

				if not (fx and fx:play(v21, v19, v20, { layer = "Effects", z = 6, always = true })) then
					matchView.effects:burst(v19, v20, 30, color8)
				end

				if Sounds.has("KrakenDeathBoom") then
					Sounds.play("KrakenDeathBoom", 0.5, v18 * 0.08 + 1)
				end
			end)
		end

		task.delay(3, function()
			if self.dead then
				return
			end

			if v15 and fx then
				fx:stop(v15)
			end

			if fx then
				fx:play("zombie_KrakenTentacle_sink", x, y, {
					layer = "Enemies",
					z = 1,
					always = true,
					flipped = flipped
				})
			end

			self:splash(x, y, 0.8)
		end)
	end

	task.delay(5.8, function()
		if not self.dead then
			matchView.hud:showBanner("RAID CLEAR!", color8, 3, "The Kraken sinks into the deep!")
			play("KrakenSink", "WaveClear", 0.6, 0.8) -- inferred equivalent call
		end
	end)
end

function RaidViews:headDeath(data): boolean
	local matchView = self.matchView
	local figure = data.figure
	local fx = matchView.pixel and matchView.pixel.fx

	if not figure then
		return false
	end

	self.headDying = true
	self:screech("KrakenHeadDeath", 1)
	local x = data.x
	local y = data.y
	local v14 = y + 90
	figure:setScale(1)
	local count = 0

	local v15 = 3
	local v16 = -1
	local v17 = false
	self:keep(holder(self.effects), 5.3, function(p) -- inferred equivalent call
		figure:setPosition(x, y)
		local v18 = p * 5.3

		if v18 >= 3 then
			if fx and v15 <= v18 and v18 < 5 then
				v15 = v18 + 0.1
				local v19 = 150 - 60 * ((v18 - 3) / 2)
				local v20 = x + (math.random() * 2 - 1) * v19
				local v21 = v14 - 6 - math.random() * 24

				if not fx:play(math.random() < 0.55 and "fx_bubble" or "fx_kraken_splash_s", v20, v21, {
					layer = "Effects",
					z = 7,
					always = true
				}) then
					fx:play("fx_kraken_splash_s", v20, v21, {
						layer = "Effects",
						z = 7,
						always = true
					})
				end
			end
		else
			local v19 = math.min(30, math.floor(30 * (v18 / 3) ^ (20 / 11)) + 1)

			while count < v19 do
				count += 1
				local v20 = (count - 1) / 29
				local v21 = count > 27
				local v22

				if v21 then
					v22 = v21
				elseif count % 3 == 0 then
					v22 = true
				elseif v20 > 0.6 then
					v22 = count % 2 == 0
				else
					v22 = false
				end

				local v23 = v14 - 30 - math.random() * 290
				local v24 = 160 - 70 * (v14 - 30 - v23) / 290
				local v25 = x + (math.random() * 2 - 1) * v24
				local v26

				if v21 then
					v26 = "fx_boss_boom"
				elseif v22 then
					v26 = "fx_boom_m"
				elseif count % 2 == 0 then
					v26 = "fx_boom_s"
				else
					v26 = "fx_burst_chain"
				end

				local v27 = fx and fx:play(v26, v25, v23, {
					layer = "Effects",
					z = 6,
					always = true
				})

				if not v27 and v21 and fx then
					v27 = fx:play("fx_boom_m", v25, v23, { layer = "Effects", z = 6, always = true })
				end

				if not v27 then
					matchView.effects:burst(v25, v23, v22 and 50 or 30, color8)
				end

				if v22 then
					v16 = v18 + 0.05
				end

				if Sounds.has("KrakenDeathBoom") then
					Sounds.play("KrakenDeathBoom", v20 * 0.3 + 0.7, v20 * 0.45 + 0.8)
				elseif Sounds.has("BossPopChain") then
					Sounds.play("BossPopChain", v20 * 0.4 + 0.8, v20 * 0.4 + 0.85)
				else
					Sounds.play("SmallExplosion", v20 * 0.4 + 0.8, v20 * 0.4 + 0.85)
				end
			end

			local v20 = v18 < v16

			if v20 ~= v17 then
				v17 = v20
				local v21

				if v20 then
					v21 = Color3.new(1, 1, 1)
				end

				figure:setTint(v21)
			end
		end
	end)
	task.delay(3, function()
		if self.dead then
			return
		end

		figure:setTint(nil)

		if not (figure:hasAction("die") and figure:playClip("die", true, 2)) then
			figure:playClip("sink", true, 2)
		end

		if fx then
			fx:play("fx_kraken_splash_l", x, v14, { layer = "Effects", z = 7, always = true })
		end

		if Sounds.has("KrakenHeadFall") then
			Sounds.play("KrakenHeadFall", 1)
			return
		end

		play("KrakenSink", "Explosion", 0.7, 0.6) -- inferred equivalent call
	end)
	task.delay(5, function()
		if self.dead then
			return
		end

		if not (fx and fx:play("fx_kraken_break_burst", x, v14, {
			layer = "Effects",
			z = 8,
			always = true
		})) then
			self:splash(x, v14, 3)
		end

		play("KrakenSink", "Explosion", 1, 0.6) -- inferred equivalent call
	end)
	task.delay(5.3, function()
		matchView.enemies:getPool(data.typeId):release(figure)
	end)
	return true
end

local v14 = {
	"zombie_KrakenHead_rise",
	"zombie_KrakenHead_rise_drip",
	"fx_kraken_head_swell",
	"fx_kraken_head_splash",
	"fx_kraken_shell"
}

function RaidViews:warmFloors()
	local matchView = self.matchView
	local sprites = matchView.pixel and matchView.pixel.sprites

	if not (sprites and matchView.view and matchView.view.gameGui) then
		return
	end

	local art = matchView.map.art or matchView.map.id
	self.warmLabels = {}
	local v15 = {}

	for _, v16 in v2 do
		v15[v16] = `map_{art}_floor_{v16}`
	end

	for _, v16 in v14 do
		local v17 = sprites:get(v16)

		if not v17 or v15["sheet:" .. v17.sheet] then
			continue
		end

		v15["sheet:" .. v17.sheet] = v16
	end

	for k, v16 in v15 do
		local v17 = sprites:get(v16)
		local v18 = v17 and sprites.data.sheets[v17.sheet]

		if not v18 then
			continue
		end

		local frame = v17.frames[1]
		local create = Create("ImageLabel", {
			Name = "RaidFloorWarm",
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 1,
			ImageTransparency = 0.98,
			ImageRectOffset = Vector2.new(frame[1], frame[2]),
			ImageRectSize = Vector2.new(2, 2),
			Parent = matchView.view.gameGui
		})

		if v18.content then
			create.ImageContent = v18.content
		else
			create.Image = v18.image
		end

		self.warmLabels[k] = create
	end
end

function RaidViews:noteBoss(p: number, headShare: number, data): boolean
	local def = data and data.def

	if def and def.name ~= "Kraken Tentacle" then
		local headShare2 = self.headShare
		self.headShare = headShare

		if headShare2 and headShare < headShare2 - 0.0005 and headShare > 0 then
			local now = os.clock()

			if (self.headCryAt or 0) <= now then
				self.headCryAt = now + randomIn(v3) -- inferred equivalent call
				self:screech("KrakenHeadHurt", 0.7)
			end
		end

		return false
	end

	table.insert(self.bosses, headShare)
	self.matchView.enemies:setHp(p, headShare)

	if data then
		self.tentacleAt = self.tentacleAt or {}
		self.tentacleAt[p] = { data.x, data.y }
	end

	return true
end

function RaidViews:flushBosses()
	local hud = self.matchView.hud
	local bosses = self.bosses
	self.bosses = {}

	if not hud.setRaidBars then
		return
	end

	local tentaclePhas = Raid.tentaclePhases[self.phase or ""]

	if tentaclePhas then
		table.sort(bosses, function(a, b): boolean
			return b < a
		end)

		local kills = tentaclePhas.kills or tentaclePhas.count
		local v15 = math.min(self.tentaclesDead, kills)
		local v16 = {}

		for _ = 1, v15 do
			table.insert(v16, -1)
		end

		for _, boss in bosses do
			if #v16 < kills then
				table.insert(v16, boss)
			end
		end

		while #v16 < kills do
			table.insert(v16, -2)
		end

		if hud.setRaidKills then
			hud:setRaidKills(v15, kills)
		else
			hud:setRaidBars(v16, `TENTACLES {v15}/{kills}`)
		end
	else
		if hud.hideRaidKills then
			hud:hideRaidKills()
		end

		hud:setRaidBars({})
	end
end

function RaidViews.onHeadHp(p, data)
	local hud = p.matchView.hud
	local v15 = data.share

	if not v15 then
		v15 = data.hp and data.max

		if v15 then
			if data.max > 0 then
				v15 = data.hp / data.max
			else
				v15 = false
			end
		end
	end

	if typeof(v15) == "number" and hud.setRaidHeadShare then
		hud.raidHeadPrecise = true
		hud:setRaidHeadShare(v15)
	end
end

function RaidViews:figureOf(p: number?)
	local v15 = p and self.matchView.enemies.views[p]
	local figure = v15 and v15.figure
	return if figure and figure.playClip then figure else nil
end

function RaidViews:clip(p: number?, clip: string?, hold: boolean?, idle: boolean?, duration: number?)
	if not p then
		return false
	end

	local figure = self:figureOf(p)

	if figure then
		if idle then
			figure.idleAnimate = true
		end

		self:faceHome(p)

		if clip then
			return figure:playClip(clip, hold, duration)
		end

		figure:stopClip()
		return true
	end

	self.pendingClips = self.pendingClips or {}
	self.pendingClips[p] = {
		clip = clip,
		hold = hold,
		idle = idle,
		duration = duration,
		at = self:now()
	}
	return nil
end

function RaidViews:clipAfter(p: number?, duration: number, p2: string?, flag: boolean?)
	task.delay(duration, function()
		if not self.dead then
			self:clip(p, p2, flag)
		end
	end)
end

function RaidViews:faceFor(p: number, facing: number, duration: number)
	local view = self.matchView.enemies.views[p]

	if not view then
		return
	end

	view.facing = facing
	view.faceLock = true
	task.delay(duration, function()
		if self.matchView.enemies.views[p] == view then
			view.faceLock = nil
			view.facing = 1
			self:faceHome(p)
		end
	end)
end

function RaidViews:faceHome(p: number)
	local v15 = self.sides and self.sides[p]

	if not v15 then
		return
	end

	local view = self.matchView.enemies.views[p]

	if view then
		view.facing = v15 == "E" and -1 or 1
		view.faceLock = true
	end
end

function RaidViews:lyingBody(p, flag: boolean?, p2: number?)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx
	local v15 = self.slams and self.slams[p.id]
	local figure = self:figureOf(p.id)

	if not (fx and v15 and figure) then
		return
	end

	local v16 = math.cos(v15.angle)
	local v17 = math.sin(v15.angle)
	local v18 = math.abs(v17) > 0.7

	local v19 = v15.x
	local v20 = v15.y

	if v18 or flag then
		local attackPoint, v21 = figure:attackPoint("tip", not v18 and (v16 < 0 and -1 or 1) or nil)
		local v22 = v15.rootX
		local v23 = v15.rootY

		if not v22 then
			v22, v23 = self:enemyAt(p.id)
		end

		if attackPoint and v22 then
			v19 = v22 + attackPoint
			v20 = v23 + v21
		else
			return
		end
	end

	local sprites = pixel.sprites
	local v21 = v18 and "fx_kraken_slam_seg_v" or "fx_kraken_slam_seg_h"
	local v22 = sprites:get(v21)

	if not v22 then
		return
	end

	local v23 = (v22.period or 35) * sprites.unit
	local v24 = v15.x + v16 * v15.length
	local v25 = v15.y + v17 * v15.length
	local v26 = math.max(0, (v24 - v19) * v16 + (v25 - v20) * v17)

	local v27 = math.clamp(math.ceil(v26 / v23), 0, 12)
	local flipped

	if v18 then
		flipped = figure.facing == -1
	else
		flipped = v16 < 0
	end

	local life = p2 or p.time or 2.5
	local v28 = {
		life = life,
		flipped = flipped,
		layer = "Enemies",
		z = (figure.depth or 0) + 1,
		always = true
	}

	self:clearLying(p.id)
	local entries = {}

	for i = 0, v27 - 1 do
		local v29 = math.max(0, (math.min(v23 * i, v26 - v23)))
		table.insert(entries, fx:play(v21, v19 + v16 * v29, v20 + v17 * v29, v28))
	end

	local v29 = math.min(v26, v23 * v27)
	table.insert(
		entries,
		fx:play(v18 and "fx_kraken_slam_tip_v" or "fx_kraken_slam_tip_h", v19 + v16 * v29, v20 + v17 * v29, v28)
	)
	local tipGlow = self:tipGlow(v24 - v16 * 26, v25 - v17 * 26, life)
	self.lyingFx[p.id] = {
		entries = entries,
		stopGlow = tipGlow,
		untilTime = self:now() + life
	}
end

function RaidViews:clearLying(p: number)
	local v15 = self.lyingFx[p]

	if not v15 then
		return
	end

	self.lyingFx[p] = nil
	v15.stopGlow()
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx and self:now() < v15.untilTime - 0.1 then
		for _, entry in v15.entries do
			if entry then
				fx:stop(entry)
			end
		end
	end
end

function RaidViews:updatePendingClips()
	local pendingClips = self.pendingClips

	if not pendingClips or next(pendingClips) == nil then
		return
	end

	local now = self:now()

	for k, pendingClip in pendingClips do
		if self:figureOf(k) then
			pendingClips[k] = nil
			self:clip(k, pendingClip.clip, pendingClip.hold, pendingClip.idle, pendingClip.duration)
		elseif now - pendingClip.at > 1 then
			pendingClips[k] = nil
		end
	end
end

function RaidViews:onTentacleUp(data)
	self.sides = self.sides or {}
	self.sides[data.id] = data.side
	self:clip(data.id, "rise", false, true)
	local v15 = data.spot and self.riseSpots[data.spot]
	local x = data.x or v15 and v15.x
	local y = data.y or v15 and v15.y

	task.delay(1 / 7, function()
		if self.dead or not x then
			return
		end

		local fx = self.matchView.pixel and self.matchView.pixel.fx

		if data.breach then
			self:breachUp(data)
		elseif not (fx and fx:play("fx_kraken_rise_burst", x, y, {
			layer = "Effects",
			z = 3,
			always = true
		})) then
			self:splash(x, y, 1.5)
		end

		if fx then
			fx:play("fx_kraken_burst_ring", x, y, { layer = "Effects", z = 2, always = true })
		end
	end)
end

function RaidViews:breachUp(p)
	local matchView = self.matchView
	local x = p.x
	local y = p.y
	play("KrakenRise", "Explosion", matchView:volumeAt(x, y), 0.8) -- inferred equivalent call
	self:screech("KrakenScreechRise", matchView:volumeAt(x, y) * 0.8)
	self:addHole(x, y)
	self:splash(x, y, 1)
end

function RaidViews:addHole(p: number, p2: number)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	local entry = fx
		and fx.sprites:get("fx_kraken_puddle")
		and fx:play("fx_kraken_puddle", p, p2, {
			loop = true,
			layer = "Marks",
			z = 1,
			always = true
		})

	if entry then
		table.insert(self.holes, { entry = entry })
		return
	end

	local root = holder(self.ground) -- inferred equivalent call
	local parent = block(root, p, p2, 84, 40, color17, 0.45, 2)
	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent })
	table.insert(self.holes, { root = root })
end

function RaidViews:updateBreachFx()
	for k, v15 in self.breachFx do
		local figure = self:figureOf(k)
		local rim = v15.rim

		if rim and figure and figure.depth and rim.holder.ZIndex ~= figure.depth + 1 then
			rim.holder.ZIndex = figure.depth + 1
		end
	end
end

function RaidViews:stopBreachFx(p: number)
	local v15 = self.breachFx[p]

	if not v15 then
		return
	end

	self.breachFx[p] = nil
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx and v15.rim then
		fx:stop(v15.rim)
	end
end

function RaidViews:onTentacleSink(data)
	self:stopBreachFx(data.id)
	self:clearLying(data.id)
	local v15 = data.x
	local v16 = data.y

	if not v15 then
		v15, v16 = self:enemyAt(data.id)
	end

	if v15 then
		self:splash(v15, v16, 1)
		play("KrakenSink", "Explosion", self.matchView:volumeAt(v15, v16) * 0.6, 0.65) -- inferred equivalent call
	end
end

function RaidViews:onBreach(data)
	local matchView = self.matchView
	local delay = data.delay or 1.5
	local radius = data.radius or 90
	local parent = holder(self.ground) -- inferred equivalent call
	local parent2 = block(parent, data.x, data.y, radius * 2, radius * 2, color, 0.6, 4)
	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	local fx = matchView.pixel and matchView.pixel.fx

	local v15 = fx
		and fx:play("fx_kraken_breach_crack", data.x, data.y, {
			loop = true,
			layer = "Effects",
			z = 1,
			always = true
		})
	local v16

	if v15 then
		v16 = nil
	else
		v16 = block(parent, data.x, data.y, 60, 12, color16, 0.2, 6)
	end

	self:keep(parent, delay, function(p)
		parent2.BackgroundTransparency = 0.6 - math.min(1, p * 1.1) * 0.3

		if v16 then
			v16.Position = UDim2.fromScale(data.x + math.sin(p * 60) * 3, data.y + math.cos(p * 47) * 2)
		end
	end)
	task.delay(delay, function()
		if v15 and fx then
			fx:stop(v15)
		end
	end)
	play("KrakenRise", "Shockwave", matchView:volumeAt(data.x, data.y) * 0.7, 0.75) -- inferred equivalent call
end

function RaidViews:onLanes(data)
	if data.chunks then
		self:onLaneChunks(data)
		return
	end

	local matchView = self.matchView
	local raidDeck = matchView.map.raidDeck or {
		left = -640,
		right = 640,
		top = -220,
		bottom = 220
	}
	local dir = data.dir or "Down"
	local delay = data.delay or lanes.warn
	local speed = data.speed or lanes.speed
	local v15 = dir == "Down"
	local flipped = dir == "Left"
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local parent = holder(self.ground) -- inferred equivalent call
	local v16 = {}

	for _, v17 in data.lanes or {} do
		local v18 = v17[1]
		local v19 = v17[2]
		local plate, fill

		if v15 then
			plate = block(parent, (v18 + v19) / 2, raidDeck.top, v19 - v18, 0, color, 0.6, 4)
			plate.AnchorPoint = Vector2.new(0.5, 0)
			fill = block(parent, (v18 + v19) / 2, raidDeck.top, v19 - v18, 0, color, 0.3, 5)
			fill.AnchorPoint = Vector2.new(0.5, 0)
		else
			local v20

			if flipped then
				v20 = raidDeck.right
			else
				v20 = raidDeck.left
			end

			local vector2 = Vector2.new(flipped and 1 or 0, 0.5)
			plate = block(parent, v20, (v18 + v19) / 2, 0, v19 - v18, color, 0.6, 4)
			plate.AnchorPoint = vector2
			fill = block(parent, v20, (v18 + v19) / 2, 0, v19 - v18, color, 0.3, 5)
			fill.AnchorPoint = vector2
		end

		table.insert(v16, {
			a = v18,
			b = v19,
			plate = plate,
			fill = fill,
			crest = nil,
			wake = 0
		})
		local v20, v21

		if v15 then
			v20 = (v18 + v19) / 2
			v21 = raidDeck.top - 46
		else
			if flipped then
				v20 = raidDeck.right + 46
			else
				v20 = raidDeck.left - 46
			end

			v21 = (v18 + v19) / 2
		end

		self:seaSlam(v20, v21, delay, flipped)
	end

	local v17

	if v15 then
		v17 = raidDeck.bottom - raidDeck.top
	else
		v17 = raidDeck.right - raidDeck.left
	end

	local v18 = (v17 + 60) / speed
	local v19 = v15 and "fx_kraken_lane_crest_v" or "fx_kraken_lane_crest_h"
	local v20 = v15 and "fx_kraken_lane_wake_v" or "fx_kraken_lane_wake_h"
	local v21 = pixel and pixel.sprites:get(v19) ~= nil
	local v22 = delay + v18 + 0.3
	local v23 = false
	self:keep(parent, v22, function(p)
		if self.cleared then
			if not v23 then
				v23 = true

				for _, v24 in v16 do
					v24.plate.Visible = false
					v24.fill.Visible = false

					if typeof(v24.crest) == "Instance" then
						v24.crest.Visible = false
					elseif v24.crest and fx then
						fx:stop(v24.crest)
					end

					v24.crest = false
				end
			end
		else
			local v24 = p * v22

			if v24 < delay then
				local v25 = v24 / delay

				for _, v26 in v16 do
					local v27 = v26.b - v26.a
					local plate = v26.plate
					local size

					if v15 then
						size = UDim2.fromScale(v27, v17)
					else
						size = UDim2.fromScale(v17, v27)
					end

					plate.Size = size
					local fill = v26.fill
					local size2

					if v15 then
						size2 = UDim2.fromScale(v27, v17 * v25)
					else
						size2 = UDim2.fromScale(v17 * v25, v27)
					end

					fill.Size = size2
				end
			else
				local v25 = speed * (v24 - delay)
				local v26 = math.max(0, v17 - v25)

				for _, v27 in v16 do
					local v28 = v27.b - v27.a
					local midpoint = (v27.a + v27.b) / 2
					local v29, v30

					if v15 then
						v29 = raidDeck.top + v25
						v27.plate.Position = UDim2.fromScale(midpoint, (math.min(raidDeck.bottom, v29)))
						v27.plate.Size = UDim2.fromScale(v28, v26)
						v30 = midpoint
					else
						if flipped then
							v30 = raidDeck.right - v25
						else
							v30 = raidDeck.left + v25
						end

						v27.plate.Position = UDim2.fromScale(math.clamp(v30, raidDeck.left, raidDeck.right), midpoint)
						v27.plate.Size = UDim2.fromScale(v26, v28)
						v29 = midpoint
					end

					v27.fill.Visible = false

					if fx and v21 then
						if not v27.crest then
							v27.crest = fx:play(v19, v30, v29, {
								loop = true,
								layer = "Effects",
								z = 4,
								always = true,
								flipped = flipped
							})

							play("KrakenSlam", "Explosion", matchView:volumeAt(v30, v29) * 0.6, 0.7) -- inferred equivalent call
						end

						fx:move(v27.crest, v30, v29)

						if v27.wake * 90 + 90 <= v25 and v25 < v17 then
							v27.wake += 1
							fx:play(v20, v30, v29, { layer = "Marks", z = 2, flipped = flipped })
						end

						if v17 + 40 < v25 and v27.crest then
							fx:stop(v27.crest)
							v27.crest = false
						end
					elseif not v27.crest then
						v27.crest = block(parent, v30, v29, not v15 and 26 or v28, v15 and 26 or v28, color4, 0.15, 7)
						play("KrakenSlam", "Explosion", matchView:volumeAt(v30, v29) * 0.6, 0.7) -- inferred equivalent call
					end

					if typeof(v27.crest) == "Instance" then
						v27.crest.Position = UDim2.fromScale(v30, v29)
					end
				end
			end
		end
	end)
	task.delay(v22, function()
		for _, v24 in v16 do
			if v24.crest and typeof(v24.crest) ~= "Instance" and fx then
				fx:stop(v24.crest)
			end
		end
	end)
end

function RaidViews:screech(p: string, p2: number, value: number?)
	if not Sounds.has(p) then
		return
	end

	local now = os.clock()

	if p ~= "KrakenHeadDeath" and now < (self.screechAt or 0) then
		return
	end

	self.screechAt = now + 0.6
	Sounds.play(p, p2, (value or 1) * (0.95 + 0.1 * math.random()))
end

function RaidViews:breakWarning(p: string, p2: number, p3: number, p4, duration: number)
	local matchView = self.matchView
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local v15 = duration + 0.2

	local root = matchView.hud and matchView.hud.root

	if root then
		local parent = Create("Frame", {
			Name = "RaidWarning",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 82),
			Size = UDim2.fromOffset(440, 66),
			BackgroundColor3 = color11,
			BorderSizePixel = 0,
			ZIndex = 40,
			Parent = root
		}, {
			Create("UIStroke", {
				Color = color12,
				Thickness = 4,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("TextLabel", {
				Name = "Title",
				Position = UDim2.fromScale(0, 0.04),
				Size = UDim2.fromScale(1, 0.58),
				BackgroundTransparency = 1,
				FontFace = Style.font.display,
				Text = "WARNING!",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 36,
				ZIndex = 41
			}, { Create("UIStroke", { Color = color12, Thickness = 3 }) }),
			Create("TextLabel", {
				Name = "Sub",
				Position = UDim2.fromScale(0, 0.6),
				Size = UDim2.fromScale(1, 0.34),
				BackgroundTransparency = 1,
				FontFace = Style.font.heavy,
				Text = p == "Left" and "LEFT SIDE IS BREAKING!" or "RIGHT SIDE IS BREAKING!",
				TextColor3 = color13,
				TextSize = 20,
				ZIndex = 41
			}, { Create("UIStroke", { Color = color12, Thickness = 2 }) })
		})

		local title = parent:FindFirstChild("Title")

		local v16 = Kit.isTouch() and 1.3 or 1
		local create = Create("UIScale", {
			Scale = v16 * 0.6,
			Parent = parent
		})
		self:keep(parent, v15, function(p5)
			local v17 = p5 * v15
			create.Scale = v16 * (not (v17 < 0.15) and 1 or 0.6 + 0.4 * (v17 / 0.15) * 1.1)
			local v18 = math.floor(v17 * 5 * 2) % 2 == 0
			parent.BackgroundTransparency = v18 and 0 or 0.55
			title.TextTransparency = v18 and 0 or 0.35
		end)
	end

	local parent = holder(self.ground) -- inferred equivalent call

	local v16 = fx and pixel.sprites:get("fx_raid_warn_mark") and "fx_raid_warn_mark" or nil
	local v17 = {}

	for k, v18 in v5 do
		local v19 = p2 + (p3 - p2) * v18[1]
		local v20 = p4.top + (p4.bottom - p4.top) * v18[2]

		if v16 then
			local v21 = fx:play(v16, v19, v20, {
				loop = true,
				layer = "Effects",
				z = 2,
				always = true
			})

			if v21 then
				task.delay(v15, function()
					fx:stop(v21)
				end)
			end
		else
			v17[k] = Kit.icon("warning", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v19, v20),
				Size = UDim2.fromScale(58, 58),
				ZIndex = 8,
				Parent = parent
			})
		end
	end

	self:keep(parent, v15, function(p5)
		local v18 = p5 * v15

		for k, v19 in v17 do
			local v20 = math.sin(v18 * 9 + k * 1.3) * 0.5 + 0.5
			local v21 = (v20 * 0.3 + 0.85) * 58
			v19.Size = UDim2.fromScale(v21, v21)
			v19.ImageTransparency = (1 - v20) * 0.25
		end
	end)

	for i = 1, 16 do
		task.delay(duration * math.sqrt(i / 16) - 0.05, function()
			if self.dead or self.cleared then
				return
			end

			local v18 = p2 + 30 + (p3 - p2 - 60) * math.random()
			local v19 = p4.top + 30 + (p4.bottom - p4.top - 60) * math.random()

			if not (fx and fx:play("fx_kraken_deck_pop", v18, v19, {
				layer = "Effects",
				z = 5,
				always = true
			})) then
				local v20 = i % 3 == 0 and "fx_boom_m" or i % 2 == 0 and "fx_boom_s" or "fx_burst_chain"

				if not (fx and fx:play(v20, v18, v19, { layer = "Effects", z = 5, always = true })) then
					matchView.effects:burst(v18, v19, 26, color)
				end

				if fx and i % 2 == 1 then
					fx:play("fx_kraken_breach_debris", v18, v19, {
						layer = "Effects",
						z = 6,
						always = true
					})
				end
			end

			Sounds.play("SmallExplosion", i * 0.35 / 16 + 0.45, i * 0.3 / 16 + 0.8)
		end)
	end

	if Sounds.loop(v6, "RaidSiren", 0.9) then
		task.delay(duration, function()
			Sounds.stopLoop(v6, 0.4)
		end)
	else
		Sounds.play("MechAlarm", 0.9, 0.75)
	end

	self:screech("KrakenHeadRoar", 1, 0.95)
end

function RaidViews:onBreak(data)
	local matchView = self.matchView
	local side = data.side
	local x = data.x
	local delay = data.delay or breakTiming.warn
	local raidDeck = matchView.map.raidDeck or {
		left = -640,
		right = 640,
		top = -220,
		bottom = 220
	}
	local v15

	if side == "Left" then
		v15 = raidDeck.left
	else
		v15 = x
	end

	local v16

	if side == "Left" then
		v16 = x
	else
		v16 = raidDeck.right
	end

	local parent = holder(self.ground) -- inferred equivalent call
	local v17 = block(
		parent,
		(v15 + v16) / 2,
		(raidDeck.top + raidDeck.bottom) / 2,
		v16 - v15,
		raidDeck.bottom - raidDeck.top,
		color,
		1,
		4
	)

	local pixel = matchView.pixel
	local sprites = pixel and pixel.sprites
	local fxKrakenBreakCrack = sprites and sprites:get("fx_kraken_break_crack")
	local v18

	if fxKrakenBreakCrack then
		local unit = sprites.unit
		local frame = fxKrakenBreakCrack.frames[1]
		local v19 = x - (not fxKrakenBreakCrack.anchor and 7 or fxKrakenBreakCrack.anchor[1]) * unit
		local _
		_, v18 = self:tileArea(
			parent,
			"fx_kraken_break_crack",
			v19,
			raidDeck.top,
			v19 + frame[3] * unit,
			raidDeck.top + frame[4] * unit,
			6,
			0,
			true
		)
	else
		v18 = nil
	end

	if v18 then
		v18.Visible = false
	end

	self:keep(parent, delay + 0.4, function(p)
		local v19 = p * (delay + 0.4)
		local v20 = math.min(1, v19 / delay)
		v17.BackgroundTransparency = not (v19 < delay) and 1 or 0.6 - v20 * 0.3
	end)
	local v19

	if side == "Left" then
		v19 = raidDeck.left - 30
	else
		v19 = raidDeck.right + 30
	end

	local v20

	if side == "Left" then
		v20 = raidDeck.left
	else
		v20 = raidDeck.right
	end

	local clone = table.clone(breakTiming.slamAt)
	table.insert(clone, delay)

	for k, v21 in v do
		local v22 = clone[math.min(k, #clone)]
		task.delay(0.12 * (k - 1), function()
			if not self.dead then
				self:seaSlam(v19, v21, v22 - 0.12 * (k - 1), side == "Right")
			end
		end)
	end

	for k, duration in clone do
		task.delay(duration, function()
			if self.dead then
				return
			end

			if v18 and fxKrakenBreakCrack then
				local frame = fxKrakenBreakCrack.frames[math.min(k, #fxKrakenBreakCrack.frames)]
				v18.ImageRectOffset = Vector2.new(frame[1], frame[2])
				v18.Visible = true
			end

			local fx = pixel and pixel.fx
			local v21 = v[math.min(k, #v)]

			if fx then
				fx:play("fx_kraken_slam_dust", v20, v21, { layer = "Effects", z = 3, always = true })
				fx:play("fx_kraken_breach_debris", v20, v21, {
					layer = "Effects",
					z = 4,
					always = true
				})
				fx:play("fx_kraken_burst_ring", v20, v21, {
					layer = "Effects",
					z = 2,
					always = true
				})
			else
				self:splash(v20, v21, 1)
			end

			play("KrakenSlam", "AbomSmash", 1, 0.75 + 0.08 * k) -- inferred equivalent call
		end)
	end

	play("KrakenRoar", "Abomination", 1, 0.55) -- inferred equivalent call
	self:breakWarning(side, v15, v16, raidDeck, delay)
	task.delay(delay, function()
		if self.dead or self.cleared then
			return
		end

		local fx = pixel and pixel.fx
		local midpoint = (v15 + v16) / 2

		if not (fx and fx:play("fx_kraken_break_burst", midpoint, raidDeck.bottom, {
			layer = "Effects",
			z = 8,
			always = true
		})) then
			self:splash(midpoint, 0, 3)
		end

		if fx then
			for _ = 1, 6 do
				fx:play(
					"fx_kraken_breach_debris",
					v15 + (v16 - v15) * math.random(),
					raidDeck.top + (raidDeck.bottom - raidDeck.top) * math.random(),
					{ layer = "Effects", z = 7 }
				)
			end
		end

		play("KrakenSlam", "Explosion", 1, 0.5) -- inferred equivalent call
		self:applyBreak(side, x, false)
	end)
end

function RaidViews:applyBreak(p: string, p2: number, flag: boolean)
	local matchView = self.matchView
	local map = matchView.map
	local clone = table.clone(map)
	clone.tiles = Raid.breakTiles(map, p, p2)
	local raidDeck = map.raidDeck or { left = -640, right = 640, top = -220, bottom = 220 }
	clone.raidDeck = Raid.breakDeck(raidDeck, p, p2)
	local clone2 = map.camera and table.clone(map.camera)
	clone.camera = clone2
	matchView.map = clone
	matchView.geometry = MapGeometry.new(clone)
	self.brokenSides = self.brokenSides or {}
	self.brokenSides[p] = true
	local v15 = self.brokenSides.Left and self.brokenSides.Right and "breakLR"
		or self.brokenSides.Left and "breakL"
		or "breakR"

	local function swap() -- 1 equivalent call inferred from this helper
		local mapView = matchView.mapView

		if mapView and mapView.swapFloor then
			mapView:swapFloor(v15)
		end
	end

	local function swapWhenLoaded(now: number)
		local v16 = self.warmLabels and self.warmLabels[v15]

		if self.dead then
			return
		end

		if v16 and not v16.IsLoaded and os.clock() - now < 4 then
			task.delay(0.1, swapWhenLoaded, now)
			return
		end

		swap() -- inferred equivalent call
	end

	if flag then
		swapWhenLoaded(os.clock())
	else
		task.delay(0.25, swapWhenLoaded, os.clock())
	end

	if clone2 then
		local v16

		if p == "Left" then
			v16 = p2 - raidDeck.left
		else
			v16 = p2 - raidDeck.right
		end

		local v17 = p == "Left" and "minX" or "maxX"
		local to = clone2[v17] + v16
		self.cameraShifts = self.cameraShifts or {}

		for _, cameraShift in self.cameraShifts do
			cameraShift.camera = clone2
		end

		if flag then
			clone2[v17] = to
		else
			table.insert(self.cameraShifts, {
				camera = clone2,
				key = v17,
				from = clone2[v17],
				to = to,
				startAt = self:now()
			})
		end
	end
end

function RaidViews:updateCameraShift()
	local cameraShifts = self.cameraShifts

	if not cameraShifts or #cameraShifts == 0 then
		return
	end

	local now = self:now()

	for i = #cameraShifts, 1, -1 do
		local cameraShift = cameraShifts[i]
		local v15 = math.min(1, (now - cameraShift.startAt) / 1.5)
		local v16 = 1 - (1 - v15) ^ 2
		cameraShift.camera[cameraShift.key] = cameraShift.from + (cameraShift.to - cameraShift.from) * v16

		if v15 >= 1 then
			table.remove(cameraShifts, i)
		end
	end
end

function RaidViews:onLaneChunks(data)
	local matchView = self.matchView
	local raidDeck = matchView.map.raidDeck or {
		left = -640,
		right = 640,
		top = -220,
		bottom = 220
	}
	local chunk = lanes.chunk
	local speed = data.speed or chunk.speed
	local length = data.length or chunk.length
	local v15 = data.dir == "Right" and 1 or -1
	local v16

	if v15 > 0 then
		v16 = raidDeck.left
	else
		v16 = raidDeck.right
	end

	local delay = data.delay or lanes.warn
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local v17 = pixel and pixel.sprites:get("fx_kraken_wave_clump") and "fx_kraken_wave_clump" or nil

	local v18 = not v17 and pixel and pixel.sprites:get("fx_kraken_lane_crest_h") and "fx_kraken_lane_crest_h" or nil

	for _, v19 in data.lanes or {} do
		self:seaSlam(v16 - v15 * 46, (v19[1] + v19[2]) / 2, delay, v15 < 0)
	end

	local parent = holder(self.ground) -- inferred equivalent call
	local v19 = {}
	local maxValue = 0

	for _, chunk2 in data.chunks do
		local lane = data.lanes[chunk2[1]]

		if not lane then
			continue
		end

		local patch = block(parent, 0, (lane[1] + lane[2]) / 2, 0, lane[2] - lane[1], color, 1, 4)
		table.insert(v19, {
			row = lane,
			at = chunk2[2],
			patch = patch,
			entry = nil,
			wake = 0,
			splashed = false
		})
		maxValue = math.max(maxValue, chunk2[2])
	end

	local v20 = raidDeck.right - raidDeck.left
	local v21 = maxValue + (v20 + length) / speed + 0.3
	local function clamp(value: number) -- 2 equivalent calls inferred from this helper
		return (math.clamp(value, raidDeck.left, raidDeck.right))
	end

	local v22 = false
	self:keep(parent, v21, function(p)
		if self.cleared then
			if not v22 then
				v22 = true

				for _, v23 in v19 do
					v23.patch.BackgroundTransparency = 1

					if v23.entry and fx then
						fx:stop(v23.entry)
					end

					v23.entry = false
				end
			end
		else
			local v23 = p * v21

			for _, v24 in v19 do
				local v25 = v23 - v24.at
				local v26 = v16 + v15 * speed * v25
				local v27 = v26 - v15 * length
				local v28

				if v15 > 0 and raidDeck.right < v27 then
					v28 = true
				elseif v15 < 0 then
					v28 = v27 < raidDeck.left
				else
					v28 = false
				end

				if -chunk.lead <= v25 and not v28 then
					local v29 = clamp(v26) -- inferred equivalent call
					local v30 = clamp(v26 + v15 * speed * chunk.lead) -- inferred equivalent call
					local v31 = math.abs(v30 - v29)
					v24.patch.Position = UDim2.fromScale((v29 + v30) / 2, v24.patch.Position.Y.Scale)
					v24.patch.Size = UDim2.fromScale(v31, v24.row[2] - v24.row[1])
					v24.patch.BackgroundTransparency = v31 > 1 and 0.3 or 1
				else
					v24.patch.BackgroundTransparency = 1
				end

				if v25 < 0 or not fx then
					continue
				end

				local midpoint = (v24.row[1] + v24.row[2]) / 2

				if v28 then
					if v24.entry then
						fx:stop(v24.entry)
						v24.entry = false
					end
				else
					if v24.entry == nil then
						if v17 then
							v24.entry = fx:play(v17, v26 - v15 * length / 2, (v24.row[1] + v24.row[2]) / 2 + 37, {
								loop = true,
								layer = "Effects",
								z = 4,
								always = true,
								flipped = v15 < 0
							}) or false
						elseif v18 then
							v24.entry = fx:play(v18, v26, midpoint, {
								loop = true,
								layer = "Effects",
								z = 4,
								always = true,
								flipped = v15 < 0
							}) or false
						else
							v24.entry = false
						end

						if not v24.splashed then
							v24.splashed = true
							play("KrakenSlam", "Explosion", matchView:volumeAt(v26, midpoint) * 0.35, 0.9) -- inferred equivalent call
						end
					end

					if v24.entry then
						if v17 then
							fx:move(v24.entry, v26 - v15 * length / 2, (v24.row[1] + v24.row[2]) / 2 + 37)
						else
							fx:move(v24.entry, v26, midpoint)
						end
					end

					if speed * v25 >= (v24.wake + 1) * 90 and math.abs(v27 - v16) < v20 then
						v24.wake += 1
						fx:play("fx_kraken_lane_wake_h", v27, midpoint, {
							layer = "Marks",
							z = 2,
							flipped = v15 < 0
						})
					end
				end
			end
		end
	end)
	task.delay(v21, function()
		for _, v23 in v19 do
			if v23.entry and fx then
				fx:stop(v23.entry)
			end
		end
	end)
end

function RaidViews:seaSlam(p: number, p2: number, duration: number, flipped: boolean, options)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if not fx then
		return
	end

	local v15 = { layer = "Enemies", z = 1, always = true, flipped = flipped }
	local v16 = nil

	if fx:play("zombie_KrakenTentacle_rise", p, p2, v15) then
		task.delay(0.36, function()
			if not self.dead then
				v16 = fx:play("zombie_KrakenTentacle", p, p2, {
					loop = true,
					layer = "Enemies",
					z = 1,
					always = true,
					flipped = flipped
				})
			end
		end)
	end

	for _, v17 in options or {} do
		task.delay(math.max(0.4, v17 - 0.25), function()
			if self.dead then
				return
			end

			if v16 then
				fx:stop(v16)
				v16 = nil
			end

			fx:play("zombie_KrakenTentacle_slam", p, p2, v15)
			play("KrakenSlam", "AbomSmash", self.matchView:volumeAt(p, p2) * 0.7, 0.85) -- inferred equivalent call
			task.delay(0.4, function()
				if not (self.dead or v16) then
					v16 = fx:play("zombie_KrakenTentacle", p, p2, {
						loop = true,
						layer = "Enemies",
						z = 1,
						always = true,
						flipped = flipped
					})
				end
			end)
		end)
	end

	task.delay(math.max(0.4, duration - 0.25), function()
		if v16 then
			fx:stop(v16)
			v16 = nil
		end

		if not self.dead then
			fx:play("zombie_KrakenTentacle_slam", p, p2, v15)
		end
	end)
	task.delay(duration, function()
		if self.dead then
			return
		end

		if not fx:play("fx_kraken_sea_slap", p, p2, { layer = "Effects", z = 3, always = true }) then
			self:splash(p, p2, 1.2)
		end
	end)
	task.delay(duration + 0.3, function()
		if not self.dead then
			fx:play("zombie_KrakenTentacle_sink", p, p2, v15)
		end
	end)
end

function RaidViews:onDrag(data)
	local matchView = self.matchView
	local delay = data.delay or drag.warn + drag.gap
	local time = data.time or drag.time
	local lie = data.lie or drag.lie
	local lead = data.lead or drag.lead
	local radius = data.radius or 300
	local from = data.from
	local to = data.to
	self:wiper(data.x, data.y, from, to, radius, drag.rootSafe, math.max(0, delay - lead), time, lead)
	task.delay(delay, function()
		if self.dead then
			return
		end

		local view = matchView.enemies.views[data.id]
		local figure = self:figureOf(data.id)
		local v15 = self.slams and self.slams[data.id]
		local v16 = data.x
		local v17 = data.y

		if v15 and v15.rootX then
			v16 = v15.rootX
			v17 = v15.rootY
		elseif view and view.drawPin then
			v16 = view.drawPin.x
			v17 = view.drawPin.y
		end

		self:clearLying(data.id)

		if view then
			local time2 = matchView.enemies.time
			view.hideUntil = time2 + time + lie
			view.drawPin = {
				x = v16,
				y = v17,
				untilAt = time2 + time + lie + 0.4
			}
		end

		play("KrakenSweep", "Shockwave", matchView:volumeAt(v16, v17), 0.7) -- inferred equivalent call
		local v18

		if figure then
			v18 = figure.depth
		end

		self:sweepBody(v16, v17, from, to, time, lie, radius, v18)
		local fx = matchView.pixel and matchView.pixel.fx

		if fx then
			local count = 0
			self:keep(holder(self.effects), time, function(p) -- inferred equivalent call
				local v19 = math.floor(p * 8)

				while count < v19 do
					count += 1
					local v20 = from + (to - from) * (count / 8)
					local v21 = 0.45 + 0.45 * math.random()
					local v22 = v16 + math.cos(v20) * radius * v21
					local v23 = v17 + math.sin(v20) * radius * v21
					fx:play("fx_kraken_drag_spark", v22, v23, { layer = "Effects", z = 3 })
					fx:play("fx_kraken_drag_mark", v22, v23, { layer = "Marks", z = 2, life = 1.2 })
				end
			end)
		end
	end)
end

function RaidViews:wiper(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number, p9: number)
	local parent = holder(self.ground) -- inferred equivalent call
	local pixel = self.matchView.pixel
	local v15 = not pixel and 8 or pixel.sprites.unit * 3
	local v16 = math.min(p3, p4)
	local v17 = math.max(p3, p4)
	local v18 = math.max(v17 - v16, 0.001)
	local v19 = {}

	for i = 1, 6 do
		v19[i] = {}
	end

	local v20 = p2 - p5

	while v20 < p2 + p5 do
		local v21 = v20 + v15 / 2

		local v22 = p - p5
		local v23 = nil
		local v24 = nil

		while true do
			local v25 = nil

			if v22 <= p + p5 then
				local v26 = v22 + v15 / 2 - p
				local v27 = v21 - p2
				local v28 = math.sqrt(v26 * v26 + v27 * v27)

				if p6 <= v28 and v28 <= p5 then
					local v29 = v16 + (math.atan2(v27, v26) - v16) % 6.283185307179586

					if v29 <= v17 then
						v25 = math.clamp(math.floor((v29 - v16) / v18 * 6) + 1, 1, 6)
					end
				end
			end

			if v25 ~= v23 then
				if v23 then
					table.insert(v19[v23], block(parent, (v24 + v22) / 2, v21, v22 - v24, v15, color, 1, 4))
				end

				v24 = v22
				v23 = v25
			end

			if p + p5 < v22 then
				break
			end

			v22 += v15
		end

		v20 += v15
	end

	local v21 = p3 <= p4
	local v22 = p7 + p9 + p8 + 0.3
	self:keep(parent, v22, function(p10)
		local v23 = p10 * v22 - p7

		for i = 1, 6 do
			local v24

			if v21 then
				v24 = i
			else
				v24 = 7 - i
			end

			local v25 = (v24 - 1) / 6 * p8
			local v26 = p9 + v24 / 6 * p8 + 0.05

			local backgroundTransparency = not (v25 <= v23 and v23 < v26) and 1
				or 0.6 - math.min(1, (v23 - v25) / p9) * 0.3

			for _, v27 in v19[i] do
				v27.BackgroundTransparency = backgroundTransparency
			end
		end
	end)
end

function RaidViews:onStagger(p)
	local matchView = self.matchView
	local time = p.time or lanes.stagger

	if p.slot == matchView.slot then
		matchView.staggerUntil = matchView.time + time
	end

	local v15, v16

	if p.slot == matchView.slot then
		v15 = matchView.localPlayer.x
		v16 = matchView.localPlayer.y
	else
		v15, v16 = matchView:shooterPosition(p.slot)
	end

	local fx = matchView.pixel and matchView.pixel.fx

	if v15 and fx and not fx:play("fx_kraken_drenched", v15, v16, {
		layer = "Effects",
		z = 5,
		always = true
	}) then
		self:splash(v15, v16, 0.8)
	end
end

function RaidViews:onHeadUp(p)
	self:setHeadLines(p.lines)
	self.headId = p.id
	self:stopHeadSwell()
	self:clip(p.id, "rise", false, true, 2 / 3)

	local now = self:now()
	local function dripOn()
		local figure = self:figureOf(p.id)

		if figure then
			figure:setOverlay("drip", true)
		elseif not self.dead and self:now() - now < 1 / 3 then
			task.delay(0.05, dripOn)
		end
	end
	dripOn()
	self:screech("KrakenHeadRoar", 1)
	task.delay(2 / 3, function()
		if self.dead then
			return
		end

		local enemyAt, v15 = self:enemyAt(p.id)
		local figure = self:figureOf(p.id)

		if figure then
			figure:setOverlay("drip", false)
		end

		if not enemyAt then
			return
		end

		local v16 = v15 + 90
		local fx = self.matchView.pixel and self.matchView.pixel.fx

		if not (fx and fx:play("fx_kraken_head_splash", enemyAt, v16, {
			layer = "Effects",
			z = 6,
			always = true
		})) then
			self:splash(enemyAt, v16, 2)
		end

		if fx then
			fx:play("zombie_KrakenHead_drip", enemyAt, v16, {
				layer = "Effects",
				z = 5,
				always = true
			})
		end

		if Sounds.has("KrakenSink") then
			Sounds.play("KrakenSink", 0.9, 0.7)
		else
			Sounds.play("Explosion", 0.7, 0.6)
		end
	end)
end

function RaidViews:onShells(data)
	local now = self:now()
	local worldUnit = PixelUi.worldUnit()
	local v15 = math.max(4, (math.round((data.radius or 60) * 2 / worldUnit)))
	local marks = {}

	for _, v16 in data.list or {} do
		local ellipse = PixelUi.ellipse(self.ground, v15, v15, color, color, worldUnit, 4, 0.6, 1)
		ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
		ellipse.Position = UDim2.fromScale(v16.x or 0, v16.y or 0)
		table.insert(marks, {
			gui = ellipse,
			slot = v16.slot,
			x = v16.x or 0,
			y = v16.y or 0
		})
	end

	local follow = data.follow or 0.7
	local lock = data.lock or 0.8
	table.insert(self.shells, {
		batch = data.batch,
		headId = data.id,
		marks = marks,
		lockAt = now + follow,
		landAt = now + follow + lock,
		lock = lock
	})

	local figure = self:figureOf(data.id)

	if figure and figure.clip ~= "weak" then
		self:clip(data.id, "inhale", true)
	end

	play("KrakenJetCharge", "Shockwave", 0.5, 1) -- inferred equivalent call
end

function RaidViews:endInhale(p: number?)
	local figure = self:figureOf(p)

	if figure and figure.clip == "inhale" then
		figure:stopClip()
	end
end

function RaidViews:onShellLock(p)
	for _, shell in self.shells do
		if shell.batch == p.batch then
			for k, mark in shell.marks do
				local v15 = (p.spots or {})[k]

				if not v15 then
					continue
				end

				local x = v15.x or mark.x
				local y = v15.y or mark.y
				mark.x = x
				mark.y = y
				mark.gui.Position = UDim2.fromScale(mark.x, mark.y)
			end

			self:lockShells(shell)
			break
		end
	end
end

function RaidViews:shellShadow(state, shadowStep: number)
	if state.shadowStep == shadowStep then
		return
	end

	state.shadowStep = shadowStep

	if state.shadow then
		state.shadow:Destroy()
	end

	local v15 = v10[shadowStep]
	state.shadow = v15
		and PixelUi.ellipse(self.ground, v15[1], v15[2], color14, color14, PixelUi.worldUnit(), 5, 0.6, 1)

	if state.shadow then
		state.shadow.AnchorPoint = Vector2.new(0.5, 0.5)
		state.shadow.Position = UDim2.fromScale(state.x, state.y)
	end
end

function RaidViews:lockShells(state)
	if state.locked then
		return
	end

	state.locked = true
	local now = self:now()
	state.from = now
	state.landAt = now + state.lock
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local enemyAt, v15 = self:enemyAt(state.headId)
	local figure = self:figureOf(state.headId)
	local v16, v17

	if figure then
		v16, v17 = figure:attackPoint("jet")

		if not v16 then
			v16, v17 = figure:spritePoint("jet")
		end
	end

	if enemyAt and v15 then
		local v18 = enemyAt + (v16 or 0)
		local v19 = v15 + (v17 or -150)
		state.x = v18
		state.y = v19
	end

	for _, mark in state.marks do
		mark.gui.Position = UDim2.fromScale(mark.x, mark.y)

		if not (fx and state.x) then
			continue
		end

		mark.blob = fx:play("fx_kraken_shell", state.x, state.y, {
			loop = true,
			layer = "Effects",
			z = 7,
			always = true
		})
		mark.trailAt = now
		local x = state.x
		local y = state.y
		mark.bx = x
		mark.by = y
	end

	if fx and state.x then
		fx:play("fx_kraken_splash_l", state.x, state.y, { layer = "Effects", z = 5, always = true })
	end

	play("KrakenJet", "Throw", 0.5, 1) -- inferred equivalent call
end

function RaidViews:dropShells(p, flag: boolean?)
	local matchView = self.matchView
	local fx = matchView.pixel and matchView.pixel.fx
	self:endInhale(p.headId)
	local maxValue = 0

	for _, mark in p.marks do
		mark.gui:Destroy()

		if mark.shadow then
			mark.shadow:Destroy()
			mark.shadow = nil
		end

		if mark.blob and fx then
			fx:stop(mark.blob)
		end

		if flag then
			continue
		end

		if fx then
			fx:play("fx_kraken_shell_foam", mark.x, mark.y, {
				layer = "Night",
				z = 3,
				always = true,
				life = 1.06,
				fade = 0.7
			})

			fx:play("fx_kraken_shell_burst", mark.x, mark.y, {
				layer = "Effects",
				z = 6,
				always = true
			})
		else
			self:splash(mark.x, mark.y, 1.2)
		end

		maxValue = math.max(maxValue, matchView:volumeAt(mark.x, mark.y))
	end

	if maxValue > 0 then
		play("TidalWave", "Explosion", maxValue * 0.5, 1) -- inferred equivalent call
	end
end

function RaidViews:updateShells(trailAt: number, p: number)
	local v15 = self.matchView:warpScale() == 0

	for i = #self.shells, 1, -1 do
		local shell = self.shells[i]

		if v15 and not self.cleared then
			shell.lockAt += p
			shell.landAt += p

			if shell.from then
				shell.from += p
			end
		elseif self.cleared then
			table.remove(self.shells, i)
			self:dropShells(shell, true)
		elseif shell.locked then
			if shell.landAt <= trailAt then
				table.remove(self.shells, i)
				self:dropShells(shell)
			else
				local blink = v11[math.floor((trailAt - shell.from) / 0.08) % 2 + 1]

				if blink ~= shell.blink then
					shell.blink = blink

					for _, mark in shell.marks do
						for _, child in mark.gui:GetChildren() do
							if child.Name == "Fill" then
								PixelUi.paintRun(child, nil, blink)
							end
						end
					end
				end

				if shell.x then
					local fx = self.matchView.pixel and self.matchView.pixel.fx
					local v16 = math.clamp((trailAt - shell.from) / math.max(shell.landAt - shell.from, 0.05), 0, 1)
					local v17 = LowEnd.low() and 0.1 or 0.05

					for _, mark in shell.marks do
						if mark.blob and fx then
							if mark.trailAt + v17 <= trailAt then
								mark.trailAt = trailAt
								fx:play("fx_kraken_shell_trail", mark.bx, mark.by, {
									layer = "Effects",
									z = 6
								})
							end

							mark.bx = shell.x + (mark.x - shell.x) * v16
							mark.by = shell.y + (mark.y - shell.y) * v16 - v16 * 600 * (1 - v16)
							fx:move(mark.blob, mark.bx, mark.by)
						end

						self:shellShadow(mark, (math.clamp(math.floor(v16 * #v10) + 1, 1, #v10)))
					end
				end
			end
		else
			for _, mark in shell.marks do
				local players = self.matchView.players
				local v16 = mark.slot and players and players.views and players.views[mark.slot]

				if not v16 then
					continue
				end

				local x = math.round(v16.x)
				local y = math.round(v16.y)

				if not (x ~= mark.x or y ~= mark.y) then
					continue
				end

				mark.x = x
				mark.y = y
				mark.gui.Position = UDim2.fromScale(x, y)
			end

			if shell.lockAt + 0.3 <= trailAt then
				self:lockShells(shell)
			end
		end
	end
end

function RaidViews:splash(p: number, p2: number, p3: number)
	local parent = holder(self.effects) -- inferred equivalent call
	local v15 = {}

	for i = 1, 5 do
		local v16 = i / 5 * 3.141592653589793 * 2
		table.insert(v15, {
			frame = bead(parent, p, p2, p3 * 16, color4, 0.15, 20),
			dx = math.cos(v16),
			dy = math.sin(v16)
		})
	end

	self:keep(parent, 0.45, function(p4)
		for _, v16 in v15 do
			v16.frame.Position = UDim2.fromScale(
				p + v16.dx * 50 * p3 * p4,
				p2 + v16.dy * 26 * p3 * p4 - p3 * 30 * math.sin(p4 * 3.141592653589793)
			)

			v16.frame.BackgroundTransparency = 0.15 + 0.85 * p4
		end
	end)
end

function RaidViews:tileArea(p, p2: string, p3: number, p4: number, p5: number, p6: number, p7: number, imageTransparency: number, flag: boolean?)
	local pixel = self.matchView.pixel
	local sprites = pixel and pixel.sprites
	local sprite = sprites and sprites:get(p2)

	if not sprite then
		return nil, nil
	end

	local sheet = sprites.data.sheets[sprite.sheet]
	local frame = sprite.frames[1]
	local unit = sprites.unit
	local holder2 = sprites:holder(p, p7)
	holder2.Position = UDim2.fromScale(sprites:snap(p3), sprites:snap(p4))
	local v15 = math.max(1, (math.round((p5 - p3) / unit)))
	local v16 = math.max(1, (math.round((p6 - p4) / unit)))

	if v15 == frame[3] and v16 == frame[4] then
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated

		if sheet.content then
			imageLabel.ImageContent = sheet.content
		else
			imageLabel.Image = sheet.image
		end

		imageLabel.ImageRectOffset = Vector2.new(frame[1], frame[2])
		imageLabel.ImageRectSize = Vector2.new(frame[3], frame[4])
		imageLabel.Size = UDim2.fromOffset(v15, v16)
		imageLabel.ImageTransparency = imageTransparency
		imageLabel.Parent = holder2

		if #sprite.frames > 1 and not flag then
			table.insert(self.tiles, {
				label = imageLabel,
				sprite = sprite,
				fps = typeof(sprite.fps) == "number" and sprite.fps or 4
			})
		end

		return holder2, imageLabel
	else
		local area = TileStrip.area(holder2, sprites, sprite, v15, v16, 1, imageTransparency)

		if #sprite.frames > 1 and not flag then
			table.insert(self.tiles, {
				area = area,
				sprite = sprite,
				fps = typeof(sprite.fps) == "number" and sprite.fps or 4
			})
		end

		return holder2, area.frame
	end
end

function RaidViews:updateTiles()
	local now = os.clock()

	for i = #self.tiles, 1, -1 do
		local tile = self.tiles[i]
		local v15 = if tile.area then tile.area.frame else tile.label

		if v15.Parent then
			local frames = tile.sprite.frames

			if tile.area then
				tile.area:setFrame(math.floor(now * tile.fps) % #frames + 1)
			else
				local frame = frames[math.floor(now * tile.fps) % #frames + 1]
				local vector2 = Vector2.new(frame[1], frame[2])

				if tile.label.ImageRectOffset ~= vector2 then
					tile.label.ImageRectOffset = vector2
				end
			end
		else
			table.remove(self.tiles, i)
		end
	end
end

function RaidViews.slowAt(_, _: number, _: number): number
	return 1
end

function RaidViews:onWhirl(data)
	self:clearWhirl()
	local now = self:now()
	local untilTime = data.untilTime or 6
	local side = data.side or 1
	local whirl = {
		side = side,
		startAt = now + (data.delay or 0),
		endAt = now + untilTime,
		pull = data.pull or 0,
		entries = {},
		streaks = {}
	}

	local matchView = self.matchView
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local raidDeck = matchView.map.raidDeck or {
		left = -640,
		right = 640,
		top = -220,
		bottom = 220
	}
	local v15

	if side > 0 then
		v15 = raidDeck.right + 150
	else
		v15 = raidDeck.left - 150
	end

	local v16 = fx and (fx:play("fx_kraken_whirl_big", v15, 0, {
		loop = true,
		layer = "Effects",
		z = 2,
		always = true,
		flipped = side < 0
	}) or fx:play("fx_kraken_whirl", v15, 0, {
		loop = true,
		layer = "Effects",
		z = 2,
		always = true,
		scale = 2,
		flipped = side < 0
	}))

	if v16 then
		table.insert(whirl.entries, v16)
	end

	local x2 = (raidDeck.left + raidDeck.right) / 2
	local x1 = if side > 0 then x2 else raidDeck.left

	if side > 0 then
		x2 = raidDeck.right
	end

	whirl.root = holder(self.ground) -- inferred equivalent call
	local _, v17 = self:tileArea(whirl.root, "fx_kraken_current", x1, raidDeck.top, x2, raidDeck.bottom, 3, 0.25)

	if v17 then
		if side < 0 then
			v17.Rotation = 180
		end
	else
		for i = 1, 10 do
			local frame = block(
				whirl.root,
				x1,
				raidDeck.top + (raidDeck.bottom - raidDeck.top) * (i - 0.5) / 10,
				46,
				4,
				color4,
				0.35,
				3
			)

			table.insert(whirl.streaks, {
				frame = frame,
				phase = math.random(),
				y = frame.Position.Y.Scale
			})
		end

		whirl.x1 = x1
		whirl.x2 = x2
	end

	self.whirl = whirl
	play("KrakenDive", "Boss", 0.6, 0.8) -- inferred equivalent call
end

function RaidViews:clearWhirl()
	local whirl = self.whirl

	if not whirl then
		return
	end

	self.whirl = nil
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx then
		for _, entry in whirl.entries do
			fx:stop(entry)
		end
	end

	if whirl.root then
		whirl.root:Destroy()
	end
end

function RaidViews:updateWhirlStreaks()
	local whirl = self.whirl

	if not whirl or #whirl.streaks == 0 then
		return
	end

	local now = self:now()

	if whirl.endAt <= now then
		self:clearWhirl()
		return
	end

	local v15 = whirl.x2 - whirl.x1

	for _, streak in whirl.streaks do
		local v16 = (now * 0.8 + streak.phase) % 1
		local v17

		if whirl.side > 0 then
			v17 = v16
		else
			v17 = 1 - v16
		end

		streak.frame.Position = UDim2.fromScale(whirl.x1 + v15 * v17, streak.y)
		streak.frame.BackgroundTransparency = math.abs(v16 - 0.5) * 0.6 * 2 + 0.35
	end
end

function RaidViews:pullX()
	local whirl = self.whirl

	if not whirl then
		return 0
	end

	local now = self:now()

	if whirl.endAt <= now then
		self:clearWhirl()
		return 0
	end

	if now < whirl.startAt then
		return 0
	end

	return whirl.side * whirl.pull
end

RaidViews.handlers = {
	GrabHelp = "onGrabHelp",
	RaidBand = "onBand",
	RaidEnrage = "onEnrage",
	RaidWhirl = "onWhirl",
	RaidBreach = "onBreach",
	RaidLanes = "onLanes",
	RaidShells = "onShells",
	RaidShellLock = "onShellLock",
	RaidBreak = "onBreak",
	TentacleDrag = "onDrag",
	RaidStagger = "onStagger",
	TentacleSink = "onTentacleSink",
	TentacleUp = "onTentacleUp",
	HeadUp = "onHeadUp",
	RaidPhase = "onPhase",
	TentacleRise = "onRise",
	TentacleAttack = "onTentacleAttack",
	TentacleDown = "onTentacleDown",
	TentacleDead = "onTentacleDead",
	Grabbed = "onGrabbed",
	GrabFree = "onGrabFree",
	HeadRise = "onHeadRise",
	HeadAttack = "onHeadAttack",
	HeadWeak = "onHeadWeak",
	HeadLow = "onHeadLow",
	HeadFlinch = "onHeadFlinch",
	RaidClear = "onClear",
	HeadHp = "onHeadHp"
}

function RaidViews:update(p: number)
	local now = self:now()

	for i = #self.items, 1, -1 do
		local item = self.items[i]
		local v15 = (now - item.start) / item.life

		if v15 >= 1 then
			item.root:Destroy()
			table.remove(self.items, i)
		elseif item.update then
			item.update(v15)
		end
	end

	self:updateGrabs()
	self:updateHelps()
	self:updateTiles()
	self:updateBreachFx()
	self:updateShells(now, p)
	self:updateCameraShift()
	self:updateWhirlStreaks()
	self:updateHeadIdle()
	self:updateRage()
	self:updatePendingClips()

	if self.dashGlow then
		self.dashGlow.update(now)
	end
end

function RaidViews:cameraPull(p: number, p2: number, p3: number)
	local v15 = 0
	local v16 = self.phase == "Head" and self.matchView.map.krakenHead

	if v16 then
		local controls = self.matchView.controls
		local v17 = controls and controls.usingTouch and 0.24 or 0.15
		local v18 = (v16.eyesY or v16.y + 10) - p3 * v17 - 30
		v15 = math.clamp(p2 - p3 / 2 - v18, 0, p3 * 0.32)
	end

	local pull = self.pull or 0
	local pull2 = pull + (v15 - pull) * math.min(1, p * 4)
	self.pull = pull2
	return pull2
end

function RaidViews:cameraLead(p: number, p2: number, p3: number)
	local v15 = 0
	local tentacles = self.matchView.map.tentacles
	local views = self.matchView.enemies.views

	if tentacles and self.sides and self.phase ~= "Head" then
		local controls = self.matchView.controls
		local v16 = controls and controls.usingTouch and 0.16 or 0.1

		for k, side in self.sides do
			local v17 = side == "E" and 1 or side == "W" and -1 or 0

			if not (v17 ~= 0 and views[k] and p2 * v17 > 0) then
				continue
			end

			local v18 = 0

			for _, tentacle in tentacles do
				if tentacle.side == side then
					v18 = math.abs(tentacle.x)
					break
				end
			end

			local v19 = v18 + 70 - p3 * (0.5 - v16) - math.abs(p2)

			if v19 > 0 then
				v15 = v17 * v19 * math.clamp(math.abs(p2) / 150, 0, 1)
			end
		end
	end

	local lead = self.lead or 0
	local lead2 = lead + (v15 - lead) * math.min(1, p * 4)
	self.lead = lead2
	return lead2
end

function RaidViews:destroy()
	self.dead = true
	self:stopHeadSwell()

	for _, v15 in self.warmLabels or {} do
		v15:Destroy()
	end

	for _, item in self.items do
		item.root:Destroy()
	end

	for k in self.grabs do
		self:freeGrab(k)
	end

	self.items = {}
	Sounds.stopLoop(v6, 0.2)
	self:glowDash(false)

	for k in self.helps do
		self:clearHelp(k)
	end

	self:clearWhirl()

	for _, shell in self.shells do
		self:dropShells(shell, true)
	end

	self.shells = {}
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	for _, hole in self.holes do
		if hole.entry and fx then
			fx:stop(hole.entry)
		end

		if hole.root then
			hole.root:Destroy()
		end
	end

	for k in self.breachFx do
		self:stopBreachFx(k)
	end

	self.holes = {}

	if self.enraged then
		Music.setSpeed(1, 0.5)
	end

	if self.rage then
		self.rage.root:Destroy()
		self.rage = nil
	end
end

return RaidViews