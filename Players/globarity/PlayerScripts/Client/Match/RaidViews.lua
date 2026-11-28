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

local color14 = Color3.fromRGB(96, 62, 120)
local color15 = Color3.fromRGB(28, 22, 30)

local color16 = Color3.fromRGB(70, 150, 196)

local down = Raid.patterns.Slam.down

local v10 = {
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

local v11 = {
	Board = 1,
	T1 = 2,
	T2 = 3,
	T3 = 4,
	Head = 5
}

local RaidViews = {}
RaidViews.__index = RaidViews

local function play(p: string, p2: string, p3: number, p4: number?) -- 26 equivalent calls inferred from this helper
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

	for _, v12 in data.breaks or {} do
		object:applyBreak(v12.side, v12.x, true)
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

local function outline(parent, color17: Color3) -- 1 equivalent call inferred from this helper
	Create("UIStroke", {
		Color = color17,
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
	local v12 = phase and v10[phase]

	if not v12 then
		return
	end

	self.phase = phase
	local matchView = self.matchView

	if matchView.hud.setRaid then
		matchView.hud:setRaid(v12.title, v12.sub)
	end

	local currentStep = v11[phase]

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

	local v13

	if phase == "Head" then
		v13 = v4
	end

	local hud = matchView.hud
	local banner = v12.banner
	local v14

	if phase == "Head" or phase == "T3" then
		v14 = color7
	else
		v14 = color6
	end

	hud:showBanner(banner, v14, 3, v12.sub, v13)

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
	local v12 = data.y + 90
	self:stopHeadSwell()

	local entry = fx and fx:play("fx_kraken_head_swell", x, v12, {
		loop = true,
		layer = "Marks",
		z = 3,
		always = true
	})

	if entry then
		self.headSwell = { fx = fx, entry = entry }

		local v13 = 0
		local v14 = false
		self:keep(holder(self.effects), delay, function(p) -- inferred equivalent call
			local v15 = p * delay

			if not v14 and delay - 1 <= v15 and self.headSwell and self.headSwell.entry == entry then
				v14 = true
				local entry2 = fx:play("fx_kraken_head_swell_big", x, v12, {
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

			if v13 <= v15 and self.headSwell then
				v13 = v15 + 0.35 + -0.27999999999999997 * p
				local v16 = 70 + 60 * p
				local v17 = x + (math.random() * 2 - 1) * v16
				local v18 = v12 - 6 - math.random() * 18

				if not fx:play(math.random() < 0.65 and "fx_bubble" or "fx_kraken_splash_s", v17, v18, {
					layer = "Effects",
					z = 2,
					always = true
				}) then
					fx:play("fx_kraken_splash_s", v17, v18, {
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
	local v12 = math.cos(p3)
	local v13 = math.sin(p3)
	local parent = holder(self.ground) -- inferred equivalent call

	if math.abs(v12) < 0.999 and math.abs(v13) < 0.999 then
		local parent2 = block(parent, p + v12 * p4 / 2, p2 + v13 * p4 / 2, p4, p5, backgroundColor, 0.6, 4)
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
		local v14 = math.round(v12)
		local v15 = math.round(v13)
		local v16 = p + v14 * p4 / 2
		local v17 = p2 + v15 * p4 / 2
		local v18 = if v14 == 0 then p5 else p4
		local v19 = if v15 == 0 then p5 else p4
		block(parent, v16, v17, v18, v19, backgroundColor, 0.6, 4)
		local v20 = block(parent, p, p2, 0, 0, backgroundColor, 0.3, 5)
		v20.AnchorPoint = Vector2.new(v14 < 0 and 1 or v14 > 0 and 0 or 0.5, v15 < 0 and 1 or v15 > 0 and 0 or 0.5)
		self:keep(parent, p6 + 0.15, function(p7)
			local v21 = math.min(1, p7 * (p6 + 0.15) / p6)
			local v22

			if v14 == 0 then
				v22 = p5
			else
				v22 = p4 * v21
			end

			local v23

			if v15 == 0 then
				v23 = p5
			else
				v23 = p4 * v21
			end

			v20.Size = UDim2.fromScale(v22, v23)
		end)
	end
end

local function bead(parent, p: number, p2: number, p3: number, color17: Color3, backgroundTransparency: number, p4: number?)
	local parent2 = block(parent, p, p2, p3, p3, color17, backgroundTransparency, p4)
	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	return parent2
end

function RaidViews:onTentacleAttack(data)
	local matchView = self.matchView
	local delay = data.delay or 1
	local v12

	if data.kind == "Slam" then
		v12 = self:figureOf(data.id)
	else
		v12 = false
	end

	local v13 = v12 and v12.playSequence and v12:playSequence("windup", "up", "tremble")

	if v13 then
		local v14 = {}
		self.windups = self.windups or {}
		self.windups[data.id] = v14
		task.delay(delay, function()
			if not self.dead and self.windups[data.id] == v14 then
				self:strike(data.id, data.rest, data.down)
			end
		end)

		local slamTime = self:slamTime()

		if slamTime > 0 and slamTime + 0.1 < delay then
			task.delay(delay - slamTime, function()
				if not self.dead and self.windups[data.id] == v14 then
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

	if data.kind == "Slam" and data.rest and data.id and not v13 then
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
			local v14 = {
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

			v14.rootX = rootX
			local rootY

			if view then
				rootY = view.y
			end

			v14.rootY = rootY
			slams[id] = v14
		end

		self:band(data.x, data.y, data.angle, data.length, data.width, delay, color)
		local v14 = math.cos(data.angle)
		local v15 = math.sin(data.angle)

		task.delay(delay, function()
			if self.dead then
				return
			end

			play("KrakenSlam", "AbomSmash", matchView:volumeAt(data.x, data.y), 0.8 + 0.06 * (data.order or 0)) -- inferred equivalent call
			self:impact(data.x, data.y, v14, v15, data.length, data.width or 80)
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
	local v12 = pixel and pixel.sprites:get("zombie_KrakenTentacle_sweep_lie_1") ~= nil
	local parent = holder(self.ground) -- inferred equivalent call
	local v13

	if v12 then
		v13 = nil
	else
		v13 = block(parent, p, p2, p6, drag.width * 0.8, color14, 0.05, 6)
		outline(v13, color5) -- inferred equivalent call
	end

	local v14 = { index = nil, entry = nil, dust = 0 }

	local function show(p7: number)
		if v13 then
			v13.Position = UDim2.fromScale(p + math.cos(p7) * p6 / 2, p2 + math.sin(p7) * p6 / 2)
			v13.Rotation = math.deg(p7)
		else
			local v15 = math.round(p7 / 0.39269908169872414) % 16 + 1

			if v15 ~= v14.index and fx then
				if v14.entry then
					fx:stop(v14.entry)
				end

				v14.entry = fx:play(`zombie_KrakenTentacle_sweep_lie_{v15}`, p, p2, {
					loop = true,
					layer = "Enemies",
					z = value or 100000,
					always = true
				})

				v14.index = v15
			end
		end
	end
	show(p3)
	local v15 = duration + p5
	self:keep(parent, v15, function(p7)
		local v16 = math.min(1, p7 * v15 / duration)
		show(p3 + (p4 - p3) * v16)
		local v17 = math.floor(v16 * 4)

		while v14.dust < v17 and fx do
			v14.dust += 1
			local v18 = p3 + (p4 - p3) * (v14.dust / 4)

			for _, v19 in { 0.5, 0.9 } do
				fx:play("fx_kraken_slam_dust", p + math.cos(v18) * p6 * v19, p2 + math.sin(v18) * p6 * v19, {
					layer = "Effects",
					z = 2
				})
			end
		end
	end)
	task.delay(v15, function()
		if v14.entry and fx then
			fx:stop(v14.entry)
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
	local v12 = fx and fx:play("fx_kraken_tip_glow", p, p2, {
		loop = true,
		layer = "Effects",
		z = 3,
		always = true
	})
	local v13 = false
	local function stop()
		if v12 and not v13 then
			v13 = true
			fx:stop(v12)
		end
	end

	if v12 then
		task.delay(duration, stop)
	end

	return stop
end

function RaidViews:onTentacleDown(p)
	local time = p.time or 2.5

	if self.windups and self.windups[p.id] then
		self:strike(p.id)
	end

	local v12 = self.lyingUntil and self.lyingUntil[p.id]

	if not (v12 and os.clock() < v12) then
		self:pinRoot(p.id, time)
		self:lie(p, time)
	end
end

function RaidViews:strike(id: number, flag: boolean?, p: number?)
	self.windups[id] = nil
	local v12 = flag and 0.32 or p or down
	self.lyingUntil = self.lyingUntil or {}
	self.lyingUntil[id] = os.clock() + v12
	self:pinRoot(id, v12)
	self:lie({ id = id }, v12)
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
	local v12 = self.slams and self.slams[p]
	local view = self.matchView.enemies.views[p]

	if view and v12 and v12.rootX then
		view.drawPin = {
			x = v12.rootX,
			y = v12.rootY,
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

	local v12 = math.round(data.angle / 0.39269908169872414) % 16 + 1
	local figure = self:figureOf(p)

	if fx:play(`zombie_KrakenTentacle_sweep_lie_{v12}`, rootX, rootY, {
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
	local v12 = p + p3 * p5
	local v13 = p2 + p4 * p5

	if not fx then
		self:splash(v12, v13, 0.8)
		return
	end

	local v14 = -p4

	if self.matchView.pixel.sprites:get("fx_kraken_slam_dust") then
		for i = 1, 4 do
			local v15 = (i - 0.5) / 4
			fx:play("fx_kraken_slam_dust", p + p3 * p5 * v15, p2 + p4 * p5 * v15, {
				layer = "Effects",
				z = 2,
				delay = (i - 1) * 0.03
			})
		end

		fx:play("fx_kraken_splash_l", v12, v13, { layer = "Effects", z = 3 })
	else
		for i = 1, 4 do
			local v15 = (i - 0.5) / 4
			local v16 = (i % 2 == 0 and 1 or -1) * p6 * 0.4
			local v17 = p + p3 * p5 * v15
			local v18 = p2 + p4 * p5 * v15
			fx:play("fx_dust", v17 + v14 * v16, v18 + p3 * v16, { layer = "Effects", z = 2 })
			fx:play("fx_dust", v17 - v14 * v16 * 0.6, v18 - p3 * v16 * 0.6, {
				layer = "Effects",
				z = 2,
				delay = 0.06
			})

			if i % 2 == 1 then
				fx:play("fx_kraken_splash_s", v17 - v14 * v16, v18 - p3 * v16, {
					layer = "Effects",
					z = 3,
					delay = 0.03
				})
			end
		end

		fx:play("fx_kraken_splash_l", v12, v13, { layer = "Effects", z = 3 })
	end
end

function RaidViews:lie(p, p2: number)
	local v12 = self.slams and self.slams[p.id]

	if v12 and math.abs((math.cos(v12.angle))) < 0.999 and math.abs((math.sin(v12.angle))) < 0.999 then
		self:lieDiagonal(p.id, v12, p2)
		return
	end

	local v13 = self.sides and self.sides[p.id]
	local v14

	if v13 == "W" or v13 == "E" then
		local pixel = self.matchView.pixel
		v14 = pixel and pixel.sprites:get("zombie_KrakenTentacle_down_h") and "down_h" or nil

		if v14 then
			self:faceFor(p.id, v13 == "E" and -1 or 1, p2)
		end
	else
		v14 = "down"
	end

	if v14 then
		self:clip(p.id, v14, true)
		self:alignLying(p.id, v13 == "E")
	end

	self:clipAfter(p.id, p2, nil)
	self:lyingBody(p, v14 == "down_h", p2)
end

function RaidViews:alignLying(p: number, flag: boolean)
	local view = self.matchView.enemies.views[p]
	local v12 = self.slams and self.slams[p]
	local figure = self:figureOf(p)
	local drawPin = view and view.drawPin

	if not (drawPin and v12 and figure) then
		return
	end

	local v13 = math.abs((math.sin(v12.angle))) > 0.7
	local attackPoint, v14 = figure:attackPoint("tip", not v13 and (flag and -1 or 1) or nil)

	if not attackPoint then
		return
	end

	if v13 then
		drawPin.x = v12.x - attackPoint
	else
		drawPin.y = v12.y - v14
	end

	local x = drawPin.x
	local y = drawPin.y
	v12.rootX = x
	v12.rootY = y
end

function RaidViews:onTentacleDead(p)
	self.tentaclesDead += 1
	self:stopBreachFx(p.id)
	self:clearLying(p.id)
	local v12, v13 = self:enemyAt(p.id)
	local v14 = self.tentacleAt and self.tentacleAt[p.id]

	if not v12 and v14 then
		v12 = v14[1]
		v13 = v14[2]
	end

	if self.tentacleAt then
		self.tentacleAt[p.id] = nil
	end

	if v12 then
		local parent = holder(self.effects) -- inferred equivalent call
		local parent2 = bead(parent, v12, v13, 40, color4, 0.2, 20)
		self:keep(parent, 0.6, function(p2)
			parent2.Size = UDim2.fromScale(40 + 120 * p2, 40 + 120 * p2)
			parent2.BackgroundTransparency = 0.2 + 0.8 * p2
		end)
		play("KrakenSink", "Explosion", self.matchView:volumeAt(v12, v13) * 0.7, 0.6) -- inferred equivalent call
		self:screech("KrakenScreechHurt", self.matchView:volumeAt(v12, v13) * 0.9)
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
	local v12 = {
		untilTime = self:now() + untilTime,
		id = data.id,
		slot = data.slot
	}

	if fx then
		v12.target = fx:play("fx_kraken_wrist_glow", 0, 0, {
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

	self.helps[data.slot] = v12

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
			local v12, v13

			if k == matchView.slot then
				v12 = matchView.localPlayer.x
				v13 = matchView.localPlayer.y
			else
				v12, v13 = matchView:shooterPosition(k)
			end

			if v12 then
				if help.help and fx then
					fx:move(help.help, v12, v13 - 88)
				elseif help.text then
					help.text.Position = UDim2.fromScale(v12, v13 - 80)
				end
			end

			local enemyAt, v14 = self:enemyAt(help.id)

			if enemyAt and help.target and fx then
				fx:move(help.target, enemyAt, v14 - 10)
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
	local v12 = self.grabTentacle and self.grabTentacle[p.slot]

	if v12 then
		self.grabTentacle[p.slot] = nil
		self:clip(v12, nil)
	end
end

function RaidViews:updateGrabs()
	local matchView = self.matchView

	for k, grab in self.grabs do
		local enemyAt, v12 = self:enemyAt(grab.id)
		local v13, v14

		if k == matchView.slot then
			v13 = matchView.localPlayer.x
			v14 = matchView.localPlayer.y
		else
			v13, v14 = matchView:shooterPosition(k)
		end

		if enemyAt and v13 then
			local fx = grab.struggle and matchView.pixel and matchView.pixel.fx

			if fx then
				fx:move(grab.struggle, v13, v14)
			end

			local v15 = v13 - enemyAt
			local v16 = v14 - v12
			local v17 = math.clamp(math.floor(math.sqrt(v15 * v15 + v16 * v16) / 12), 1, 40)

			for k2, bead2 in grab.beads do
				if k2 <= v17 then
					local v18 = k2 / v17
					bead2.Position = UDim2.fromScale(enemyAt + v15 * v18, v12 + v16 * v18)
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

	local enemyAt, v12 = self:enemyAt(self.headId)

	if not enemyAt then
		rage.glow.Visible = false
		return
	end

	local v13 = math.sin(os.clock() * 7) * 0.5 + 0.5
	rage.glow.Visible = true
	rage.glow.Position = UDim2.fromScale(enemyAt, v12 + 40)
	rage.glow.Size = UDim2.fromScale(v13 * 40 + 240, (v13 * 40 + 240) * 0.6)
	rage.glow.BackgroundTransparency = (1 - v13) * 0.3 + 0.55
end

function RaidViews:onHeadFlinch(p)
	local figure = self:figureOf(p.id)
	self:clip(p.id, figure and figure:hasAction("shudder") and "shudder" or "hit")
end

function RaidViews:updateHeadIdle()
	local headId = self.headId
	local v12

	if headId and not self.headDying then
		v12 = self:figureOf(headId)
	else
		v12 = nil
	end

	if not v12 then
		return
	end

	local v13 = self.enraged and "rage" or v12:hasAction("breathe") and "breathe" or nil

	if v12.action ~= v13 then
		v12:setAction(v13)
	end

	if v12.clip then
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

		if v12:hasAction("inhale") and v12:playClip("inhale", true) then
			task.delay(0.5, function()
				if self.dead or self.headDying then
					return
				end

				local fx = self.matchView.pixel and self.matchView.pixel.fx
				local enemyAt, v14 = self:enemyAt(headId)
				local attackPoint, v15 = v12:attackPoint("top")

				if fx and enemyAt then
					fx:play("fx_kraken_geyser", enemyAt + (attackPoint or 0), v14 + (v15 or -150), {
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

		if v12:hasAction("shudder") then
			v12:playClip("shudder")
		end
	elseif headIdle.look <= now then
		headIdle.look = now + randomIn(v7) -- inferred equivalent call

		if v12:hasAction("look") then
			v12:playClip("look")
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

	for k, v12 in self.sides or {} do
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

		local flipped = v12 == "E"
		local v13 = fx and fx:play("zombie_KrakenTentacle", x, y, {
			loop = true,
			layer = "Enemies",
			z = 1,
			always = true,
			flipped = flipped
		})

		for i = 1, 5 do
			local v14 = x
			local v15 = y
			local v16 = i
			task.delay(((i - 0.5) / 5) ^ (20 / 11) * 3, function()
				if self.dead then
					return
				end

				local v17 = v14 + (math.random() * 2 - 1) * 26
				local v18 = v15 - 20 - math.random() * 110
				local v19 = v16 == 5 and "fx_boom_m" or "fx_boom_s"

				if not (fx and fx:play(v19, v17, v18, { layer = "Effects", z = 6, always = true })) then
					matchView.effects:burst(v17, v18, 30, color8)
				end

				if Sounds.has("KrakenDeathBoom") then
					Sounds.play("KrakenDeathBoom", 0.5, v16 * 0.08 + 1)
				end
			end)
		end

		task.delay(3, function()
			if self.dead then
				return
			end

			if v13 and fx then
				fx:stop(v13)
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
	local v12 = y + 90
	figure:setScale(1)
	local count = 0

	local v13 = 3
	local v14 = -1
	local v15 = false
	self:keep(holder(self.effects), 5.3, function(p) -- inferred equivalent call
		figure:setPosition(x, y)
		local v16 = p * 5.3

		if v16 >= 3 then
			if fx and v13 <= v16 and v16 < 5 then
				v13 = v16 + 0.1
				local v17 = 150 - 60 * ((v16 - 3) / 2)
				local v18 = x + (math.random() * 2 - 1) * v17
				local v19 = v12 - 6 - math.random() * 24

				if not fx:play(math.random() < 0.55 and "fx_bubble" or "fx_kraken_splash_s", v18, v19, {
					layer = "Effects",
					z = 7,
					always = true
				}) then
					fx:play("fx_kraken_splash_s", v18, v19, {
						layer = "Effects",
						z = 7,
						always = true
					})
				end
			end
		else
			local v17 = math.min(30, math.floor(30 * (v16 / 3) ^ (20 / 11)) + 1)

			while count < v17 do
				count += 1
				local v18 = (count - 1) / 29
				local v19 = count > 27
				local v20

				if v19 then
					v20 = v19
				elseif count % 3 == 0 then
					v20 = true
				elseif v18 > 0.6 then
					v20 = count % 2 == 0
				else
					v20 = false
				end

				local v21 = v12 - 30 - math.random() * 290
				local v22 = 160 - 70 * (v12 - 30 - v21) / 290
				local v23 = x + (math.random() * 2 - 1) * v22
				local v24

				if v19 then
					v24 = "fx_boss_boom"
				elseif v20 then
					v24 = "fx_boom_m"
				elseif count % 2 == 0 then
					v24 = "fx_boom_s"
				else
					v24 = "fx_burst_chain"
				end

				local v25 = fx and fx:play(v24, v23, v21, {
					layer = "Effects",
					z = 6,
					always = true
				})

				if not v25 and v19 and fx then
					v25 = fx:play("fx_boom_m", v23, v21, { layer = "Effects", z = 6, always = true })
				end

				if not v25 then
					matchView.effects:burst(v23, v21, v20 and 50 or 30, color8)
				end

				if v20 then
					v14 = v16 + 0.05
				end

				if Sounds.has("KrakenDeathBoom") then
					Sounds.play("KrakenDeathBoom", v18 * 0.3 + 0.7, v18 * 0.45 + 0.8)
				elseif Sounds.has("BossPopChain") then
					Sounds.play("BossPopChain", v18 * 0.4 + 0.8, v18 * 0.4 + 0.85)
				else
					Sounds.play("SmallExplosion", v18 * 0.4 + 0.8, v18 * 0.4 + 0.85)
				end
			end

			local v18 = v16 < v14

			if v18 ~= v15 then
				v15 = v18
				local v19

				if v18 then
					v19 = Color3.new(1, 1, 1)
				end

				figure:setTint(v19)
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
			fx:play("fx_kraken_splash_l", x, v12, { layer = "Effects", z = 7, always = true })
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

		if not (fx and fx:play("fx_kraken_break_burst", x, v12, {
			layer = "Effects",
			z = 8,
			always = true
		})) then
			self:splash(x, v12, 3)
		end

		play("KrakenSink", "Explosion", 1, 0.6) -- inferred equivalent call
	end)
	task.delay(5.3, function()
		matchView.enemies:getPool(data.typeId):release(figure)
	end)
	return true
end

local v12 = {
	"zombie_KrakenHead_rise",
	"zombie_KrakenHead_rise_drip",
	"fx_kraken_head_swell",
	"fx_kraken_head_splash"
}

function RaidViews:warmFloors()
	local matchView = self.matchView
	local sprites = matchView.pixel and matchView.pixel.sprites

	if not (sprites and matchView.view and matchView.view.gameGui) then
		return
	end

	local art = matchView.map.art or matchView.map.id
	self.warmLabels = {}
	local v13 = {}

	for _, v14 in v2 do
		v13[v14] = `map_{art}_floor_{v14}`
	end

	for _, v14 in v12 do
		local v15 = sprites:get(v14)

		if not v15 or v13["sheet:" .. v15.sheet] then
			continue
		end

		v13["sheet:" .. v15.sheet] = v14
	end

	for k, v14 in v13 do
		local v15 = sprites:get(v14)
		local v16 = v15 and sprites.data.sheets[v15.sheet]

		if not v16 then
			continue
		end

		local frame = v15.frames[1]
		local create = Create("ImageLabel", {
			Name = "RaidFloorWarm",
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 1,
			ImageTransparency = 0.98,
			ImageRectOffset = Vector2.new(frame[1], frame[2]),
			ImageRectSize = Vector2.new(2, 2),
			Parent = matchView.view.gameGui
		})

		if v16.content then
			create.ImageContent = v16.content
		else
			create.Image = v16.image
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
		local v13 = math.min(self.tentaclesDead, kills)
		local v14 = {}

		for _ = 1, v13 do
			table.insert(v14, -1)
		end

		for _, boss in bosses do
			if #v14 < kills then
				table.insert(v14, boss)
			end
		end

		while #v14 < kills do
			table.insert(v14, -2)
		end

		if hud.setRaidKills then
			hud:setRaidKills(v13, kills)
		else
			hud:setRaidBars(v14, `TENTACLES {v13}/{kills}`)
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
	local v13 = data.share

	if not v13 then
		v13 = data.hp and data.max

		if v13 then
			if data.max > 0 then
				v13 = data.hp / data.max
			else
				v13 = false
			end
		end
	end

	if typeof(v13) == "number" and hud.setRaidHeadShare then
		hud.raidHeadPrecise = true
		hud:setRaidHeadShare(v13)
	end
end

function RaidViews:figureOf(p: number?)
	local v13 = p and self.matchView.enemies.views[p]
	local figure = v13 and v13.figure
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
	local v13 = self.sides and self.sides[p]

	if not v13 then
		return
	end

	local view = self.matchView.enemies.views[p]

	if view then
		view.facing = v13 == "E" and -1 or 1
		view.faceLock = true
	end
end

function RaidViews:lyingBody(p, flag: boolean?, p2: number?)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx
	local v13 = self.slams and self.slams[p.id]
	local figure = self:figureOf(p.id)

	if not (fx and v13 and figure) then
		return
	end

	local v14 = math.cos(v13.angle)
	local v15 = math.sin(v13.angle)
	local v16 = math.abs(v15) > 0.7

	local v17 = v13.x
	local v18 = v13.y

	if v16 or flag then
		local attackPoint, v19 = figure:attackPoint("tip", not v16 and (v14 < 0 and -1 or 1) or nil)
		local v20 = v13.rootX
		local v21 = v13.rootY

		if not v20 then
			v20, v21 = self:enemyAt(p.id)
		end

		if attackPoint and v20 then
			v17 = v20 + attackPoint
			v18 = v21 + v19
		else
			return
		end
	end

	local sprites = pixel.sprites
	local v19 = v16 and "fx_kraken_slam_seg_v" or "fx_kraken_slam_seg_h"
	local v20 = sprites:get(v19)

	if not v20 then
		return
	end

	local v21 = (v20.period or 35) * sprites.unit
	local v22 = v13.x + v14 * v13.length
	local v23 = v13.y + v15 * v13.length
	local v24 = math.max(0, (v22 - v17) * v14 + (v23 - v18) * v15)

	local v25 = math.clamp(math.ceil(v24 / v21), 0, 12)
	local flipped

	if v16 then
		flipped = figure.facing == -1
	else
		flipped = v14 < 0
	end

	local life = p2 or p.time or 2.5
	local v26 = {
		life = life,
		flipped = flipped,
		layer = "Enemies",
		z = (figure.depth or 0) + 1,
		always = true
	}

	self:clearLying(p.id)
	local entries = {}

	for i = 0, v25 - 1 do
		local v27 = math.max(0, (math.min(v21 * i, v24 - v21)))
		table.insert(entries, fx:play(v19, v17 + v14 * v27, v18 + v15 * v27, v26))
	end

	local v27 = math.min(v24, v21 * v25)
	table.insert(
		entries,
		fx:play(v16 and "fx_kraken_slam_tip_v" or "fx_kraken_slam_tip_h", v17 + v14 * v27, v18 + v15 * v27, v26)
	)
	local tipGlow = self:tipGlow(v22 - v14 * 26, v23 - v15 * 26, life)
	self.lyingFx[p.id] = {
		entries = entries,
		stopGlow = tipGlow,
		untilTime = self:now() + life
	}
end

function RaidViews:clearLying(p: number)
	local v13 = self.lyingFx[p]

	if not v13 then
		return
	end

	self.lyingFx[p] = nil
	v13.stopGlow()
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx and self:now() < v13.untilTime - 0.1 then
		for _, entry in v13.entries do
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
	local v13 = data.spot and self.riseSpots[data.spot]
	local x = data.x or v13 and v13.x
	local y = data.y or v13 and v13.y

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
	local parent = block(root, p, p2, 84, 40, color16, 0.45, 2)
	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent })
	table.insert(self.holes, { root = root })
end

function RaidViews:updateBreachFx()
	for k, v13 in self.breachFx do
		local figure = self:figureOf(k)
		local rim = v13.rim

		if rim and figure and figure.depth and rim.holder.ZIndex ~= figure.depth + 1 then
			rim.holder.ZIndex = figure.depth + 1
		end
	end
end

function RaidViews:stopBreachFx(p: number)
	local v13 = self.breachFx[p]

	if not v13 then
		return
	end

	self.breachFx[p] = nil
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx and v13.rim then
		fx:stop(v13.rim)
	end
end

function RaidViews:onTentacleSink(data)
	self:stopBreachFx(data.id)
	self:clearLying(data.id)
	local v13 = data.x
	local v14 = data.y

	if not v13 then
		v13, v14 = self:enemyAt(data.id)
	end

	if v13 then
		self:splash(v13, v14, 1)
		play("KrakenSink", "Explosion", self.matchView:volumeAt(v13, v14) * 0.6, 0.65) -- inferred equivalent call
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

	local v13 = fx
		and fx:play("fx_kraken_breach_crack", data.x, data.y, {
			loop = true,
			layer = "Effects",
			z = 1,
			always = true
		})
	local v14

	if v13 then
		v14 = nil
	else
		v14 = block(parent, data.x, data.y, 60, 12, color15, 0.2, 6)
	end

	self:keep(parent, delay, function(p)
		parent2.BackgroundTransparency = 0.6 - math.min(1, p * 1.1) * 0.3

		if v14 then
			v14.Position = UDim2.fromScale(data.x + math.sin(p * 60) * 3, data.y + math.cos(p * 47) * 2)
		end
	end)
	task.delay(delay, function()
		if v13 and fx then
			fx:stop(v13)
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
	local v13 = dir == "Down"
	local flipped = dir == "Left"
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local parent = holder(self.ground) -- inferred equivalent call
	local v14 = {}

	for _, v15 in data.lanes or {} do
		local v16 = v15[1]
		local v17 = v15[2]
		local plate, fill

		if v13 then
			plate = block(parent, (v16 + v17) / 2, raidDeck.top, v17 - v16, 0, color, 0.6, 4)
			plate.AnchorPoint = Vector2.new(0.5, 0)
			fill = block(parent, (v16 + v17) / 2, raidDeck.top, v17 - v16, 0, color, 0.3, 5)
			fill.AnchorPoint = Vector2.new(0.5, 0)
		else
			local v18

			if flipped then
				v18 = raidDeck.right
			else
				v18 = raidDeck.left
			end

			local vector2 = Vector2.new(flipped and 1 or 0, 0.5)
			plate = block(parent, v18, (v16 + v17) / 2, 0, v17 - v16, color, 0.6, 4)
			plate.AnchorPoint = vector2
			fill = block(parent, v18, (v16 + v17) / 2, 0, v17 - v16, color, 0.3, 5)
			fill.AnchorPoint = vector2
		end

		table.insert(v14, {
			a = v16,
			b = v17,
			plate = plate,
			fill = fill,
			crest = nil,
			wake = 0
		})
		local v18, v19

		if v13 then
			v18 = (v16 + v17) / 2
			v19 = raidDeck.top - 46
		else
			if flipped then
				v18 = raidDeck.right + 46
			else
				v18 = raidDeck.left - 46
			end

			v19 = (v16 + v17) / 2
		end

		self:seaSlam(v18, v19, delay, flipped)
	end

	local v15

	if v13 then
		v15 = raidDeck.bottom - raidDeck.top
	else
		v15 = raidDeck.right - raidDeck.left
	end

	local v16 = (v15 + 60) / speed
	local v17 = v13 and "fx_kraken_lane_crest_v" or "fx_kraken_lane_crest_h"
	local v18 = v13 and "fx_kraken_lane_wake_v" or "fx_kraken_lane_wake_h"
	local v19 = pixel and pixel.sprites:get(v17) ~= nil
	local v20 = delay + v16 + 0.3
	local v21 = false
	self:keep(parent, v20, function(p)
		if self.cleared then
			if not v21 then
				v21 = true

				for _, v22 in v14 do
					v22.plate.Visible = false
					v22.fill.Visible = false

					if typeof(v22.crest) == "Instance" then
						v22.crest.Visible = false
					elseif v22.crest and fx then
						fx:stop(v22.crest)
					end

					v22.crest = false
				end
			end
		else
			local v22 = p * v20

			if v22 < delay then
				local v23 = v22 / delay

				for _, v24 in v14 do
					local v25 = v24.b - v24.a
					local plate = v24.plate
					local size

					if v13 then
						size = UDim2.fromScale(v25, v15)
					else
						size = UDim2.fromScale(v15, v25)
					end

					plate.Size = size
					local fill = v24.fill
					local size2

					if v13 then
						size2 = UDim2.fromScale(v25, v15 * v23)
					else
						size2 = UDim2.fromScale(v15 * v23, v25)
					end

					fill.Size = size2
				end
			else
				local v23 = speed * (v22 - delay)
				local v24 = math.max(0, v15 - v23)

				for _, v25 in v14 do
					local v26 = v25.b - v25.a
					local midpoint = (v25.a + v25.b) / 2
					local v27, v28

					if v13 then
						v27 = raidDeck.top + v23
						v25.plate.Position = UDim2.fromScale(midpoint, (math.min(raidDeck.bottom, v27)))
						v25.plate.Size = UDim2.fromScale(v26, v24)
						v28 = midpoint
					else
						if flipped then
							v28 = raidDeck.right - v23
						else
							v28 = raidDeck.left + v23
						end

						v25.plate.Position = UDim2.fromScale(math.clamp(v28, raidDeck.left, raidDeck.right), midpoint)
						v25.plate.Size = UDim2.fromScale(v24, v26)
						v27 = midpoint
					end

					v25.fill.Visible = false

					if fx and v19 then
						if not v25.crest then
							v25.crest = fx:play(v17, v28, v27, {
								loop = true,
								layer = "Effects",
								z = 4,
								always = true,
								flipped = flipped
							})

							play("KrakenSlam", "Explosion", matchView:volumeAt(v28, v27) * 0.6, 0.7) -- inferred equivalent call
						end

						fx:move(v25.crest, v28, v27)

						if v25.wake * 90 + 90 <= v23 and v23 < v15 then
							v25.wake += 1
							fx:play(v18, v28, v27, { layer = "Marks", z = 2, flipped = flipped })
						end

						if v15 + 40 < v23 and v25.crest then
							fx:stop(v25.crest)
							v25.crest = false
						end
					elseif not v25.crest then
						v25.crest = block(parent, v28, v27, not v13 and 26 or v26, v13 and 26 or v26, color4, 0.15, 7)
						play("KrakenSlam", "Explosion", matchView:volumeAt(v28, v27) * 0.6, 0.7) -- inferred equivalent call
					end

					if typeof(v25.crest) == "Instance" then
						v25.crest.Position = UDim2.fromScale(v28, v27)
					end
				end
			end
		end
	end)
	task.delay(v20, function()
		for _, v22 in v14 do
			if v22.crest and typeof(v22.crest) ~= "Instance" and fx then
				fx:stop(v22.crest)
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
	local v13 = duration + 0.2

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

		local v14 = Kit.isTouch() and 1.3 or 1
		local create = Create("UIScale", {
			Scale = v14 * 0.6,
			Parent = parent
		})
		self:keep(parent, v13, function(p5)
			local v15 = p5 * v13
			create.Scale = v14 * (not (v15 < 0.15) and 1 or 0.6 + 0.4 * (v15 / 0.15) * 1.1)
			local v16 = math.floor(v15 * 5 * 2) % 2 == 0
			parent.BackgroundTransparency = v16 and 0 or 0.55
			title.TextTransparency = v16 and 0 or 0.35
		end)
	end

	local parent = holder(self.ground) -- inferred equivalent call

	local v14 = fx and pixel.sprites:get("fx_raid_warn_mark") and "fx_raid_warn_mark" or nil
	local v15 = {}

	for k, v16 in v5 do
		local v17 = p2 + (p3 - p2) * v16[1]
		local v18 = p4.top + (p4.bottom - p4.top) * v16[2]

		if v14 then
			local v19 = fx:play(v14, v17, v18, {
				loop = true,
				layer = "Effects",
				z = 2,
				always = true
			})

			if v19 then
				task.delay(v13, function()
					fx:stop(v19)
				end)
			end
		else
			v15[k] = Kit.icon("warning", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v17, v18),
				Size = UDim2.fromScale(58, 58),
				ZIndex = 8,
				Parent = parent
			})
		end
	end

	self:keep(parent, v13, function(p5)
		local v16 = p5 * v13

		for k, v17 in v15 do
			local v18 = math.sin(v16 * 9 + k * 1.3) * 0.5 + 0.5
			local v19 = (v18 * 0.3 + 0.85) * 58
			v17.Size = UDim2.fromScale(v19, v19)
			v17.ImageTransparency = (1 - v18) * 0.25
		end
	end)

	for i = 1, 16 do
		task.delay(duration * math.sqrt(i / 16) - 0.05, function()
			if self.dead or self.cleared then
				return
			end

			local v16 = p2 + 30 + (p3 - p2 - 60) * math.random()
			local v17 = p4.top + 30 + (p4.bottom - p4.top - 60) * math.random()

			if not (fx and fx:play("fx_kraken_deck_pop", v16, v17, {
				layer = "Effects",
				z = 5,
				always = true
			})) then
				local v18 = i % 3 == 0 and "fx_boom_m" or i % 2 == 0 and "fx_boom_s" or "fx_burst_chain"

				if not (fx and fx:play(v18, v16, v17, { layer = "Effects", z = 5, always = true })) then
					matchView.effects:burst(v16, v17, 26, color)
				end

				if fx and i % 2 == 1 then
					fx:play("fx_kraken_breach_debris", v16, v17, {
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
	local v13

	if side == "Left" then
		v13 = raidDeck.left
	else
		v13 = x
	end

	local v14

	if side == "Left" then
		v14 = x
	else
		v14 = raidDeck.right
	end

	local parent = holder(self.ground) -- inferred equivalent call
	local v15 = block(
		parent,
		(v13 + v14) / 2,
		(raidDeck.top + raidDeck.bottom) / 2,
		v14 - v13,
		raidDeck.bottom - raidDeck.top,
		color,
		1,
		4
	)

	local pixel = matchView.pixel
	local sprites = pixel and pixel.sprites
	local fxKrakenBreakCrack = sprites and sprites:get("fx_kraken_break_crack")
	local v16

	if fxKrakenBreakCrack then
		local unit = sprites.unit
		local frame = fxKrakenBreakCrack.frames[1]
		local v17 = x - (not fxKrakenBreakCrack.anchor and 7 or fxKrakenBreakCrack.anchor[1]) * unit
		local _
		_, v16 = self:tileArea(
			parent,
			"fx_kraken_break_crack",
			v17,
			raidDeck.top,
			v17 + frame[3] * unit,
			raidDeck.top + frame[4] * unit,
			6,
			0,
			true
		)
	else
		v16 = nil
	end

	if v16 then
		v16.Visible = false
	end

	self:keep(parent, delay + 0.4, function(p)
		local v17 = p * (delay + 0.4)
		local v18 = math.min(1, v17 / delay)
		v15.BackgroundTransparency = not (v17 < delay) and 1 or 0.6 - v18 * 0.3
	end)
	local v17

	if side == "Left" then
		v17 = raidDeck.left - 30
	else
		v17 = raidDeck.right + 30
	end

	local v18

	if side == "Left" then
		v18 = raidDeck.left
	else
		v18 = raidDeck.right
	end

	local clone = table.clone(breakTiming.slamAt)
	table.insert(clone, delay)

	for k, v19 in v do
		local v20 = clone[math.min(k, #clone)]
		task.delay(0.12 * (k - 1), function()
			if not self.dead then
				self:seaSlam(v17, v19, v20 - 0.12 * (k - 1), side == "Right")
			end
		end)
	end

	for k, duration in clone do
		task.delay(duration, function()
			if self.dead then
				return
			end

			if v16 and fxKrakenBreakCrack then
				local frame = fxKrakenBreakCrack.frames[math.min(k, #fxKrakenBreakCrack.frames)]
				v16.ImageRectOffset = Vector2.new(frame[1], frame[2])
				v16.Visible = true
			end

			local fx = pixel and pixel.fx
			local v19 = v[math.min(k, #v)]

			if fx then
				fx:play("fx_kraken_slam_dust", v18, v19, { layer = "Effects", z = 3, always = true })
				fx:play("fx_kraken_breach_debris", v18, v19, {
					layer = "Effects",
					z = 4,
					always = true
				})
				fx:play("fx_kraken_burst_ring", v18, v19, {
					layer = "Effects",
					z = 2,
					always = true
				})
			else
				self:splash(v18, v19, 1)
			end

			play("KrakenSlam", "AbomSmash", 1, 0.75 + 0.08 * k) -- inferred equivalent call
		end)
	end

	play("KrakenRoar", "Abomination", 1, 0.55) -- inferred equivalent call
	self:breakWarning(side, v13, v14, raidDeck, delay)
	task.delay(delay, function()
		if self.dead then
			return
		end

		local fx = pixel and pixel.fx
		local midpoint = (v13 + v14) / 2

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
					v13 + (v14 - v13) * math.random(),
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
	local v13 = self.brokenSides.Left and self.brokenSides.Right and "breakLR"
		or self.brokenSides.Left and "breakL"
		or "breakR"

	local function swap() -- 1 equivalent call inferred from this helper
		local mapView = matchView.mapView

		if mapView and mapView.swapFloor then
			mapView:swapFloor(v13)
		end
	end

	local function swapWhenLoaded(now: number)
		local v14 = self.warmLabels and self.warmLabels[v13]

		if self.dead then
			return
		end

		if v14 and not v14.IsLoaded and os.clock() - now < 4 then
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
		local v14

		if p == "Left" then
			v14 = p2 - raidDeck.left
		else
			v14 = p2 - raidDeck.right
		end

		local v15 = p == "Left" and "minX" or "maxX"
		local to = clone2[v15] + v14
		self.cameraShifts = self.cameraShifts or {}

		for _, cameraShift in self.cameraShifts do
			cameraShift.camera = clone2
		end

		if flag then
			clone2[v15] = to
		else
			table.insert(self.cameraShifts, {
				camera = clone2,
				key = v15,
				from = clone2[v15],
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
		local v13 = math.min(1, (now - cameraShift.startAt) / 1.5)
		local v14 = 1 - (1 - v13) ^ 2
		cameraShift.camera[cameraShift.key] = cameraShift.from + (cameraShift.to - cameraShift.from) * v14

		if v13 >= 1 then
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
	local v13 = data.dir == "Right" and 1 or -1
	local v14

	if v13 > 0 then
		v14 = raidDeck.left
	else
		v14 = raidDeck.right
	end

	local delay = data.delay or lanes.warn
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local v15 = pixel and pixel.sprites:get("fx_kraken_wave_clump") and "fx_kraken_wave_clump" or nil

	local v16 = not v15 and pixel and pixel.sprites:get("fx_kraken_lane_crest_h") and "fx_kraken_lane_crest_h" or nil

	for _, v17 in data.lanes or {} do
		self:seaSlam(v14 - v13 * 46, (v17[1] + v17[2]) / 2, delay, v13 < 0)
	end

	local parent = holder(self.ground) -- inferred equivalent call
	local v17 = {}
	local maxValue = 0

	for _, chunk2 in data.chunks do
		local lane = data.lanes[chunk2[1]]

		if not lane then
			continue
		end

		local patch = block(parent, 0, (lane[1] + lane[2]) / 2, 0, lane[2] - lane[1], color, 1, 4)
		table.insert(v17, {
			row = lane,
			at = chunk2[2],
			patch = patch,
			entry = nil,
			wake = 0,
			splashed = false
		})
		maxValue = math.max(maxValue, chunk2[2])
	end

	local v18 = raidDeck.right - raidDeck.left
	local v19 = maxValue + (v18 + length) / speed + 0.3
	local function clamp(value: number) -- 2 equivalent calls inferred from this helper
		return (math.clamp(value, raidDeck.left, raidDeck.right))
	end

	local v20 = false
	self:keep(parent, v19, function(p)
		if self.cleared then
			if not v20 then
				v20 = true

				for _, v21 in v17 do
					v21.patch.BackgroundTransparency = 1

					if v21.entry and fx then
						fx:stop(v21.entry)
					end

					v21.entry = false
				end
			end
		else
			local v21 = p * v19

			for _, v22 in v17 do
				local v23 = v21 - v22.at
				local v24 = v14 + v13 * speed * v23
				local v25 = v24 - v13 * length
				local v26

				if v13 > 0 and raidDeck.right < v25 then
					v26 = true
				elseif v13 < 0 then
					v26 = v25 < raidDeck.left
				else
					v26 = false
				end

				if -chunk.lead <= v23 and not v26 then
					local v27 = clamp(v24) -- inferred equivalent call
					local v28 = clamp(v24 + v13 * speed * chunk.lead) -- inferred equivalent call
					local v29 = math.abs(v28 - v27)
					v22.patch.Position = UDim2.fromScale((v27 + v28) / 2, v22.patch.Position.Y.Scale)
					v22.patch.Size = UDim2.fromScale(v29, v22.row[2] - v22.row[1])
					v22.patch.BackgroundTransparency = v29 > 1 and 0.3 or 1
				else
					v22.patch.BackgroundTransparency = 1
				end

				if v23 < 0 or not fx then
					continue
				end

				local midpoint = (v22.row[1] + v22.row[2]) / 2

				if v26 then
					if v22.entry then
						fx:stop(v22.entry)
						v22.entry = false
					end
				else
					if v22.entry == nil then
						if v15 then
							v22.entry = fx:play(v15, v24 - v13 * length / 2, (v22.row[1] + v22.row[2]) / 2 + 37, {
								loop = true,
								layer = "Effects",
								z = 4,
								always = true,
								flipped = v13 < 0
							}) or false
						elseif v16 then
							v22.entry = fx:play(v16, v24, midpoint, {
								loop = true,
								layer = "Effects",
								z = 4,
								always = true,
								flipped = v13 < 0
							}) or false
						else
							v22.entry = false
						end

						if not v22.splashed then
							v22.splashed = true
							play("KrakenSlam", "Explosion", matchView:volumeAt(v24, midpoint) * 0.35, 0.9) -- inferred equivalent call
						end
					end

					if v22.entry then
						if v15 then
							fx:move(v22.entry, v24 - v13 * length / 2, (v22.row[1] + v22.row[2]) / 2 + 37)
						else
							fx:move(v22.entry, v24, midpoint)
						end
					end

					if speed * v23 >= (v22.wake + 1) * 90 and math.abs(v25 - v14) < v18 then
						v22.wake += 1
						fx:play("fx_kraken_lane_wake_h", v25, midpoint, {
							layer = "Marks",
							z = 2,
							flipped = v13 < 0
						})
					end
				end
			end
		end
	end)
	task.delay(v19, function()
		for _, v21 in v17 do
			if v21.entry and fx then
				fx:stop(v21.entry)
			end
		end
	end)
end

function RaidViews:seaSlam(p: number, p2: number, duration: number, flipped: boolean, options)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if not fx then
		return
	end

	local v13 = { layer = "Enemies", z = 1, always = true, flipped = flipped }
	local v14 = nil

	if fx:play("zombie_KrakenTentacle_rise", p, p2, v13) then
		task.delay(0.36, function()
			if not self.dead then
				v14 = fx:play("zombie_KrakenTentacle", p, p2, {
					loop = true,
					layer = "Enemies",
					z = 1,
					always = true,
					flipped = flipped
				})
			end
		end)
	end

	for _, v15 in options or {} do
		task.delay(math.max(0.4, v15 - 0.25), function()
			if self.dead then
				return
			end

			if v14 then
				fx:stop(v14)
				v14 = nil
			end

			fx:play("zombie_KrakenTentacle_slam", p, p2, v13)
			play("KrakenSlam", "AbomSmash", self.matchView:volumeAt(p, p2) * 0.7, 0.85) -- inferred equivalent call
			task.delay(0.4, function()
				if not (self.dead or v14) then
					v14 = fx:play("zombie_KrakenTentacle", p, p2, {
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
		if v14 then
			fx:stop(v14)
			v14 = nil
		end

		if not self.dead then
			fx:play("zombie_KrakenTentacle_slam", p, p2, v13)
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
			fx:play("zombie_KrakenTentacle_sink", p, p2, v13)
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
		local v13 = self.slams and self.slams[data.id]
		local v14 = data.x
		local v15 = data.y

		if v13 and v13.rootX then
			v14 = v13.rootX
			v15 = v13.rootY
		elseif view and view.drawPin then
			v14 = view.drawPin.x
			v15 = view.drawPin.y
		end

		self:clearLying(data.id)

		if view then
			local time2 = matchView.enemies.time
			view.hideUntil = time2 + time + lie
			view.drawPin = {
				x = v14,
				y = v15,
				untilAt = time2 + time + lie + 0.4
			}
		end

		play("KrakenSweep", "Shockwave", matchView:volumeAt(v14, v15), 0.7) -- inferred equivalent call
		local v16

		if figure then
			v16 = figure.depth
		end

		self:sweepBody(v14, v15, from, to, time, lie, radius, v16)
		local fx = matchView.pixel and matchView.pixel.fx

		if fx then
			local count = 0
			self:keep(holder(self.effects), time, function(p) -- inferred equivalent call
				local v17 = math.floor(p * 8)

				while count < v17 do
					count += 1
					local v18 = from + (to - from) * (count / 8)
					local v19 = 0.45 + 0.45 * math.random()
					local v20 = v14 + math.cos(v18) * radius * v19
					local v21 = v15 + math.sin(v18) * radius * v19
					fx:play("fx_kraken_drag_spark", v20, v21, { layer = "Effects", z = 3 })
					fx:play("fx_kraken_drag_mark", v20, v21, { layer = "Marks", z = 2, life = 1.2 })
				end
			end)
		end
	end)
end

function RaidViews:wiper(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number, p9: number)
	local parent = holder(self.ground) -- inferred equivalent call
	local pixel = self.matchView.pixel
	local v13 = not pixel and 8 or pixel.sprites.unit * 3
	local v14 = math.min(p3, p4)
	local v15 = math.max(p3, p4)
	local v16 = math.max(v15 - v14, 0.001)
	local v17 = {}

	for i = 1, 6 do
		v17[i] = {}
	end

	local v18 = p2 - p5

	while v18 < p2 + p5 do
		local v19 = v18 + v13 / 2

		local v20 = p - p5
		local v21 = nil
		local v22 = nil

		while true do
			local v23 = nil

			if v20 <= p + p5 then
				local v24 = v20 + v13 / 2 - p
				local v25 = v19 - p2
				local v26 = math.sqrt(v24 * v24 + v25 * v25)

				if p6 <= v26 and v26 <= p5 then
					local v27 = v14 + (math.atan2(v25, v24) - v14) % 6.283185307179586

					if v27 <= v15 then
						v23 = math.clamp(math.floor((v27 - v14) / v16 * 6) + 1, 1, 6)
					end
				end
			end

			if v23 ~= v21 then
				if v21 then
					table.insert(v17[v21], block(parent, (v22 + v20) / 2, v19, v20 - v22, v13, color, 1, 4))
				end

				v22 = v20
				v21 = v23
			end

			if p + p5 < v20 then
				break
			end

			v20 += v13
		end

		v18 += v13
	end

	local v19 = p3 <= p4
	local v20 = p7 + p9 + p8 + 0.3
	self:keep(parent, v20, function(p10)
		local v21 = p10 * v20 - p7

		for i = 1, 6 do
			local v22

			if v19 then
				v22 = i
			else
				v22 = 7 - i
			end

			local v23 = (v22 - 1) / 6 * p8
			local v24 = p9 + v22 / 6 * p8 + 0.05

			local backgroundTransparency = not (v23 <= v21 and v21 < v24) and 1
				or 0.6 - math.min(1, (v21 - v23) / p9) * 0.3

			for _, v25 in v17[i] do
				v25.BackgroundTransparency = backgroundTransparency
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

	local v13, v14

	if p.slot == matchView.slot then
		v13 = matchView.localPlayer.x
		v14 = matchView.localPlayer.y
	else
		v13, v14 = matchView:shooterPosition(p.slot)
	end

	local fx = matchView.pixel and matchView.pixel.fx

	if v13 and fx and not fx:play("fx_kraken_drenched", v13, v14, {
		layer = "Effects",
		z = 5,
		always = true
	}) then
		self:splash(v13, v14, 0.8)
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

		local enemyAt, v13 = self:enemyAt(p.id)
		local figure = self:figureOf(p.id)

		if figure then
			figure:setOverlay("drip", false)
		end

		if not enemyAt then
			return
		end

		local v14 = v13 + 90
		local fx = self.matchView.pixel and self.matchView.pixel.fx

		if not (fx and fx:play("fx_kraken_head_splash", enemyAt, v14, {
			layer = "Effects",
			z = 6,
			always = true
		})) then
			self:splash(enemyAt, v14, 2)
		end

		if fx then
			fx:play("zombie_KrakenHead_drip", enemyAt, v14, {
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

function RaidViews:splash(p: number, p2: number, p3: number)
	local parent = holder(self.effects) -- inferred equivalent call
	local v13 = {}

	for i = 1, 5 do
		local v14 = i / 5 * 3.141592653589793 * 2
		table.insert(v13, {
			frame = bead(parent, p, p2, p3 * 16, color4, 0.15, 20),
			dx = math.cos(v14),
			dy = math.sin(v14)
		})
	end

	self:keep(parent, 0.45, function(p4)
		for _, v14 in v13 do
			v14.frame.Position = UDim2.fromScale(
				p + v14.dx * 50 * p3 * p4,
				p2 + v14.dy * 26 * p3 * p4 - p3 * 30 * math.sin(p4 * 3.141592653589793)
			)

			v14.frame.BackgroundTransparency = 0.15 + 0.85 * p4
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
	local v13 = math.max(1, (math.round((p5 - p3) / unit)))
	local v14 = math.max(1, (math.round((p6 - p4) / unit)))

	if v13 == frame[3] and v14 == frame[4] then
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
		imageLabel.Size = UDim2.fromOffset(v13, v14)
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
		local area = TileStrip.area(holder2, sprites, sprite, v13, v14, 1, imageTransparency)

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
		local v13 = if tile.area then tile.area.frame else tile.label

		if v13.Parent then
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
	local v13

	if side > 0 then
		v13 = raidDeck.right + 150
	else
		v13 = raidDeck.left - 150
	end

	local v14 = fx and (fx:play("fx_kraken_whirl_big", v13, 0, {
		loop = true,
		layer = "Effects",
		z = 2,
		always = true,
		flipped = side < 0
	}) or fx:play("fx_kraken_whirl", v13, 0, {
		loop = true,
		layer = "Effects",
		z = 2,
		always = true,
		scale = 2,
		flipped = side < 0
	}))

	if v14 then
		table.insert(whirl.entries, v14)
	end

	local x2 = (raidDeck.left + raidDeck.right) / 2
	local x1 = if side > 0 then x2 else raidDeck.left

	if side > 0 then
		x2 = raidDeck.right
	end

	whirl.root = holder(self.ground) -- inferred equivalent call
	local _, v15 = self:tileArea(whirl.root, "fx_kraken_current", x1, raidDeck.top, x2, raidDeck.bottom, 3, 0.25)

	if v15 then
		if side < 0 then
			v15.Rotation = 180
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

	local v13 = whirl.x2 - whirl.x1

	for _, streak in whirl.streaks do
		local v14 = (now * 0.8 + streak.phase) % 1
		local v15

		if whirl.side > 0 then
			v15 = v14
		else
			v15 = 1 - v14
		end

		streak.frame.Position = UDim2.fromScale(whirl.x1 + v13 * v15, streak.y)
		streak.frame.BackgroundTransparency = math.abs(v14 - 0.5) * 0.6 * 2 + 0.35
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

function RaidViews:update(_: number)
	local now = self:now()

	for i = #self.items, 1, -1 do
		local item = self.items[i]
		local v13 = (now - item.start) / item.life

		if v13 >= 1 then
			item.root:Destroy()
			table.remove(self.items, i)
		elseif item.update then
			item.update(v13)
		end
	end

	self:updateGrabs()
	self:updateHelps()
	self:updateTiles()
	self:updateBreachFx()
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
	local v13 = 0
	local v14 = self.phase == "Head" and self.matchView.map.krakenHead

	if v14 then
		local controls = self.matchView.controls
		local v15 = controls and controls.usingTouch and 0.24 or 0.15
		local v16 = (v14.eyesY or v14.y + 10) - p3 * v15 - 30
		v13 = math.clamp(p2 - p3 / 2 - v16, 0, p3 * 0.32)
	end

	local pull = self.pull or 0
	local pull2 = pull + (v13 - pull) * math.min(1, p * 4)
	self.pull = pull2
	return pull2
end

function RaidViews:cameraLead(p: number, p2: number, p3: number)
	local v13 = 0
	local tentacles = self.matchView.map.tentacles
	local views = self.matchView.enemies.views

	if tentacles and self.sides and self.phase ~= "Head" then
		local controls = self.matchView.controls
		local v14 = controls and controls.usingTouch and 0.16 or 0.1

		for k, side in self.sides do
			local v15 = side == "E" and 1 or side == "W" and -1 or 0

			if not (v15 ~= 0 and views[k] and p2 * v15 > 0) then
				continue
			end

			local v16 = 0

			for _, tentacle in tentacles do
				if tentacle.side == side then
					v16 = math.abs(tentacle.x)
					break
				end
			end

			local v17 = v16 + 70 - p3 * (0.5 - v14) - math.abs(p2)

			if v17 > 0 then
				v13 = v15 * v17 * math.clamp(math.abs(p2) / 150, 0, 1)
			end
		end
	end

	local lead = self.lead or 0
	local lead2 = lead + (v13 - lead) * math.min(1, p * 4)
	self.lead = lead2
	return lead2
end

function RaidViews:destroy()
	self.dead = true
	self:stopHeadSwell()

	for _, v13 in self.warmLabels or {} do
		v13:Destroy()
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