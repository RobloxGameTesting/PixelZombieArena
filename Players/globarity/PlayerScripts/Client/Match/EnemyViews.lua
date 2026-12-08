local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Elites = require(ReplicatedStorage.Shared.Defs.Elites)
local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Waves = require(ReplicatedStorage.Shared.Defs.Waves)
local ZombieReact = require(ReplicatedStorage.Shared.ZombieReact)
local Poison = require(ReplicatedStorage.Shared.Defs.Poison)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local PixelBody = require(ReplicatedStorage.Shared.Util.PixelBody)
local SpatialHash = require(ReplicatedStorage.Shared.Util.SpatialHash)
local Figure = require(script.Parent.Parent.Figure)
local Figures = require(script.Parent.Parent.Figures)
local Flames = require(script.Parent.Parent.Flames)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Pool = require(script.Parent.Parent.Util.Pool)
local SnapLerp = require(script.Parent.Parent.Util.SnapLerp)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local Recoil = require(script.Parent.Parent.Pixel.Recoil)

local color = Color3.fromRGB(255, 210, 90)
local color2 = Color3.fromRGB(58, 58, 66)

local color3 = Color3.fromRGB(236, 234, 228)
local v = { Color3.fromRGB(226, 222, 214), Color3.fromRGB(186, 182, 174), Color3.fromRGB(150, 146, 140) }

local color4 = Color3.new(1, 1, 1)

local color5 = Color3.fromRGB(255, 50, 40)

local color6 = Color3.fromRGB(255, 90, 60)

local Stunned = Snapshot.EnemyFlag.Stunned

local Burning = Snapshot.EnemyFlag.Burning
local Frozen = Snapshot.EnemyFlag.Frozen
local Chilled = Snapshot.EnemyFlag.Chilled
local color7 = Color3.fromRGB(128, 200, 255)

local color8 = Color3.fromRGB(150, 214, 255)

local color9 = Color3.fromRGB(40, 92, 178)

local color10 = Color3.fromRGB(255, 90, 30)

local color11 = Color3.fromRGB(255, 70, 45)

local color12 = Color3.fromRGB(196, 160, 255)

local gas = Poison.colors.gas

local v2 = { Poison.colors.gas, Poison.colors.rim }

local gas2 = Poison.colors.gas

local color13 = Color3.fromRGB(150, 255, 110)

local Blood = Snapshot.EnemyFlag.Blood

local color14 = Color3.fromRGB(206, 242, 255)
local color15 = Color3.fromRGB(160, 214, 240)

local color16 = Color3.fromRGB(255, 140, 50)

local v3 = { Color3.fromRGB(56, 148, 255), Color3.fromRGB(110, 236, 255), Color3.fromRGB(236, 255, 255) }

local color17 = Color3.fromRGB(46, 40, 36)

local color18 = Color3.fromRGB(30, 27, 25)

local color19 = Color3.fromRGB(255, 250, 220)

local color20 = Color3.fromRGB(255, 220, 120)

local color21 = Color3.fromRGB(190, 232, 255)

local function turnFigure(figure, rotation: number) -- 3 equivalent calls inferred from this helper
	local body = figure.body
	local flash = figure.flash

	if body and body.label then
		body.label.Rotation = rotation
	end

	if flash and flash.label then
		flash.label.Rotation = rotation
	end
end

local color22 = Color3.fromRGB(255, 224, 130)

local color23 = Color3.fromRGB(255, 214, 24)

local color24 = Color3.fromRGB(255, 170, 60)
local v4 = { Color3.fromRGB(120, 114, 106), Color3.fromRGB(86, 80, 74), Color3.fromRGB(60, 56, 52) }
local color25 = Color3.fromRGB(70, 66, 62)
local isStudio = RunService:IsStudio()

local color26 = Color3.fromRGB(28, 20, 22)
local color27 = Color3.fromRGB(16, 10, 12)
local color28 = Color3.fromRGB(255, 232, 196)
local udim = UDim.new(0, 2)

local color29 = Color3.fromRGB(96, 214, 84)
local color30 = Color3.fromRGB(240, 200, 60)
local color31 = Color3.fromRGB(226, 52, 46)

local color32 = Color3.fromRGB(44, 34, 36)

local function barColors(color33: Color3, flag: boolean)
	if not flag then
		return ColorSequence.new(color33:Lerp(Color3.new(1, 1, 1), 0.35), color33)
	end

	local lerped = color33:Lerp(Color3.new(1, 1, 1), 0.5)
	local lerped2 = color33:Lerp(Color3.new(0, 0, 0), 0.18)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, lerped),
		ColorSequenceKeypoint.new(0.499, lerped),
		ColorSequenceKeypoint.new(0.5, lerped2),
		ColorSequenceKeypoint.new(1, lerped2)
	})
end

local Attack = Snapshot.EnemyFlag.Attack
local Fuse = Snapshot.EnemyFlag.Fuse

local intoSet = {}
local v5 = {
	{ -9, -4, 15, 26, 1, 1 },
	{ 10, -2, 14, 22, 1, 1 },
	{ 0, -8, 22, 40, 10, 3 }
}

local v6 = { Crawler = true, ScrapCrawler = true }

local v7 = { Spitter = 0.6, Giant = 0, FrostGiant = 0 }
local v8 = { skyBolt = true, boltBig = true }

local v9 = { 20, 34 }

local v10 = { 0.25, 0.75 }
local v11 = { 0.85, 1.25 }

local v12 = { 0.05, 0.16 }

local v13 = { 3, 6 }
local v14 = { 0.5, 0.5, 0.25, 0.25, 0 }

local v15 = { "ZombieDeath1", "ZombieDeath2", "ZombieDeath3", "ZombieDeath4" }
local v16 = { 0.2, 0.3 }
local v17 = { 0.85, 1.15 }

for _, enemy in Enemies do
	if not (typeof(enemy) == "table" and typeof(enemy.split) == "table" and enemy.split.into) then
		continue
	end

	intoSet[enemy.split.into] = true
end

local color33 = Color3.fromRGB(172, 142, 106)

local HIT_DIRECT = Snapshot.HIT_DIRECT
local HIT_CRIT = Snapshot.HIT_CRIT
local color34 = Color3.fromRGB(255, 220, 40)
local HIT_SLOT_MASK = Snapshot.HIT_SLOT_MASK
local Hurt = Snapshot.EnemyFlag.Hurt
local maxValue = 0

for _, enemy in Enemies do
	local radius = enemy.radius
	maxValue = math.max(maxValue, radius)
end

local EnemyViews = {}
EnemyViews.__index = EnemyViews
EnemyViews.HEAT_BODY = true
EnemyViews.barColors = barColors
EnemyViews.PIXEL_BAR_ROWS = 2

function EnemyViews.new(matchView)
	local object = setmetatable({}, EnemyViews)
	object.matchView = matchView
	object.layer = matchView.view.layers.Enemies
	object.views = {}
	object.heated = {}
	object.charmed = {}

	object.climbing = {}
	object.pools = {}
	object.dying = {}
	object.flying = 0
	object.reacting = 0
	object.shockMarks = {}
	object.blastMarks = {}
	object.snapshotIndex = 0
	object.time = 0
	object.fireTotal = 0
	object.auraTotal = 0
	object.badgeTotal = 0
	object.gasDeathAt = -1e999
	object.gasDeaths = 0
	object.dizzyTotal = 0
	object.shatterChain = 0
	object.shatterAt = -1e999
	object.hash = SpatialHash.new(64)
	object.candidates = {}
	local text = matchView.view.layers.Text
	object.dizzyPool = Pool.new(function()
		return Kit.icon("dizzy", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(24, 19.200000000000003),
			ZIndex = 900000,
			Parent = text
		})
	end)

	local layer = object.layer

	object.firePool = Pool.new(function()
		local v18 = Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Parent = layer
		})

		local scale = Create("UIScale", { Parent = v18 })
		local tongues = {}

		for _, v19 in v5 do
			table.insert(tongues, Flames.tongue(v18, v19[1], v19[2], v19[3], v19[4], v19[5], v19[6]))
		end

		local label = Glow.label(v18, 0)
		label.ImageColor3 = color16
		label.Size = UDim2.fromOffset(64, 64)
		label.Position = UDim2.fromOffset(0, -18)
		return {
			root = v18,
			scale = scale,
			tongues = tongues,
			emberTimer = 0,
			glow = label
		}
	end, function(p, visible)
		p.root.Visible = visible
	end, function(p)
		p.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)
	local unit

	if matchView.pixel then
		unit = matchView.pixel.unit
	else
		unit = nil
	end

	object.pixelUnit = unit
	object.barLimit = LowEnd.pick(nil, 12, 6)
	object.tierVersion = LowEnd.version
	object.barViews = {}
	object.eliteIds = {}
	object.onEliteView = nil
	object.barCount = 0
	object.barPool = Pool.new(function()
		local function corner() -- 3 equivalent calls inferred from this helper
			if unit then
				return nil
			end

			return (Create("UICorner", { CornerRadius = udim }))
		end

		local v18 = {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = color26,
			BackgroundTransparency = unit and 0 or 0.1,
			BorderSizePixel = 0,
			ZIndex = 950000,
			Parent = layer
		}
		local v19 = corner() -- inferred equivalent call
		local v20 = Create("Frame", v18, {
			v19,
			Create("UIStroke", {
				Color = color27,
				Thickness = unit or 1,
				Transparency = unit and 0 or 0.15
			})
		})

		if unit then
			Create("Frame", {
				Name = "BackTop",
				Size = UDim2.fromScale(1, 0.5),
				BackgroundColor3 = color32,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = v20
			})
		end

		local v21 = {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color28,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v20
		}
		local v22 = corner() -- inferred equivalent call
		local v23

		if unit then
			v23 = Create("Frame", {
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(1, 0.5),
				BackgroundColor3 = color28:Lerp(Color3.new(0, 0, 0), 0.18),
				BorderSizePixel = 0,
				ZIndex = 2
			})
		end

		local trail = Create("Frame", v21, { v22, v23 })

		local v24 = {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = v20
		}
		local v25 = corner() -- inferred equivalent call
		local v26 = Create("Frame", v24, { v25 })

		return {
			root = v20,
			trail = trail,
			fill = v26,
			gradient = Create("UIGradient", {
				Rotation = 90,
				Color = barColors(color29, unit ~= nil),
				Parent = v26
			}),
			colorShare = 1
		}
	end, function(p, visible)
		p.root.Visible = visible
	end, function(p)
		p.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)
	return object
end

function EnemyViews:getPool(p: string)
	local pool = self.pools[p]

	if pool then
		return pool
	end

	local layer = self.layer
	local v18 = Figures.get(p)

	local pixel = self.matchView.pixel
	local v19 = pixel and pixel:figureFactory(p) or Figure.new
	pool = Pool.new(function()
		return v19(layer, v18)
	end, function(object, p2)
		object:setVisible(p2)
	end, function(object)
		object:setPosition(Pool.PARKED, Pool.PARKED)
	end)

	self.pools[p] = pool

	return pool
end

function EnemyViews:beginSnapshot()
	self.snapshotIndex += 1
end

local v18 = { "t1", "t2", "t3", "t4" }
local v19 = { "lap2", "lap3" }
local v20 = { Color3.fromRGB(230, 220, 90), Color3.fromRGB(255, 175, 80), Color3.fromRGB(205, 200, 190) }
local v21 = { Color3.fromRGB(170, 185, 215), Color3.fromRGB(110, 225, 180) }

local v22 = { Color3.fromRGB(130, 185, 120), Color3.fromRGB(110, 160, 200), Color3.fromRGB(140, 130, 160) }
local v23 = {
	Wrecker = { [2] = Color3.fromRGB(255, 215, 110) }
}
local function variantOf(p: string, p2, p3: number)
	if p3 <= 0 then
		return nil, nil
	end

	if p2.boss then
		local v24 = v23[p]
		return v19[p3], v24 and v24[p3] or v21[p3]
	end

	if p2.set == 3 then
		return v18[p3], nil
	end

	local v24 = v18[p3]

	if p2.set then
		return v24, v22[p3]
	end

	return v24, v20[p3]
end

function EnemyViews:tierOf(p, p2: number, p3: string?)
	if p2 ~= 3 or p.set ~= 3 or (self.matchView.wave or 0) < Waves.mummyTier4From then
		return p2
	end

	local pixel = self.matchView.pixel

	if p3 and pixel and pixel.sprites:get(`{p3}_t4`) then
		return 4
	end

	return p2
end

function EnemyViews:climbLook(p: string?, value: number?)
	local v24 = p and Enemies[p]

	if v24 then
		return variantOf(p, v24, self:tierOf(v24, value or 0, `zombie_{p}`))
	end

	return nil, nil
end

function EnemyViews:apply(id: number, p: number, flags: number, hangX: number, hangY: number, value: number?)
	local v24 = self.views[id]

	if v24 then
		local climbPin = v24.climbPin

		if climbPin then
			if
				self.time <= climbPin.untilAt
				and math.abs(hangX - climbPin.hangX) + math.abs(hangY - climbPin.hangY) <= 2
			then
				hangX = climbPin.x
				hangY = climbPin.y
			else
				v24.climbPin = nil
			end
		end

		SnapLerp.target(v24, hangX, hangY, self.matchView.serverTime)
	else
		local enemyType = Snapshot.enemyTypes[p]
		local enemy = Enemies[enemyType]

		if not enemy then
			return
		end

		local figure = self:getPool(enemyType):acquire()
		figure:setTint(nil)

		if figure.setBaseScale and (figure.baseScale or 1) ~= 1 then
			figure:setBaseScale(1)
		end

		if figure.setElite then
			figure:setElite(nil, nil)
		end

		if figure.setVariant then
			local map = self.matchView.map
			local raidSkin = map and map.raid and (map.raidSkin or "pirate")
			local action

			if raidSkin and figure.hasAction and figure:hasAction(raidSkin) then
				action = raidSkin
			end

			figure.action = action
			figure:setSquash(0)
			local v25

			if raidSkin == nil then
				v25 = false
			else
				v25 = figure.action == raidSkin
			end

			if not v25 and enemy.action and figure.hasAction and figure:hasAction(enemy.action) then
				figure.action = enemy.action
			end

			local names = figure.names
			figure:setVariant(variantOf(
				enemyType,
				enemy,
				(v25 or map and map.raid) and 0 or self:tierOf(enemy, value or 0, names and names.normal)
			))
		end

		local v25

		if bit32.band(flags, Blood) ~= 0 then
			v25 = Figures.blood(enemyType)
		end

		figure:setPalette(v25)
		figure:setScale(1)
		figure.fullSpeed = enemy.boss == true

		if enemy.hover then
			figure.idleAnimate = true
		end

		figure:setPosition(hangX, hangY)
		v24 = {
			id = id,
			typeId = enemyType,
			def = enemy,
			radius = enemy.radius,
			figure = figure,
			x = hangX,
			y = hangY,
			fromX = hangX,
			fromY = hangY,
			toX = hangX,
			toY = hangY,
			t = 1,
			serverX = hangX,
			serverY = hangY,
			serverT = self.matchView.serverTime,
			flash = 0,
			punch = 0,
			roar = 0,
			lunge = 0,
			hpShare = 1,
			lastMyHit = -1e999,
			lastHitSlot = 0,
			lastHitAt = -1e999,
			wobblePhase = math.random() * 3.141592653589793 * 2,
			facing = figure.facing,
			onScreen = nil,
			poison = 0,
			bubbleTimer = math.random() * 0.75,
			bornAt = self.snapshotIndex
		}

		self.views[id] = v24
		local dropPods = self.matchView.dropPods

		if dropPods and intoSet[enemyType] then
			dropPods:claimChild(v24)
		end

		if v6[enemyType] then
			Sounds.play("CrawlerChirp", self.matchView:volumeAt(hangX, hangY) * 0.8)
		end

		local eliteId = self.eliteIds[id]

		if eliteId then
			self:markElite(v24, eliteId)
		end

		local climb = self.climbing[id]

		if climb then
			v24.climb = climb
			climb.hangX = hangX
			climb.hangY = hangY
			figure:setVisible(false)
		end
	end

	local figure = v24.figure

	if
		bit32.band(flags, Attack) ~= 0
		and bit32.band(v24.flags or 0, Attack) == 0
		and not (figure.playAttack and figure:playAttack())
	then
		v24.lunge = 0.22
	end

	if bit32.band(flags, Fuse) ~= 0 and bit32.band(v24.flags or 0, Fuse) == 0 and figure.playAttack then
		figure:playAttack(false, true)
	end

	v24.flags = flags
	v24.seenAt = self.snapshotIndex

	v24.hurtFx = bit32.band(flags, Hurt) ~= 0 and self:armHurtFx(v24)
end

function EnemyViews.onSpit(p, p2: number, p3: number)
	if not p.matchView.pixel then
		return
	end

	local v24 = 576
	local v25 = nil

	for _, view in p.views do
		local v26 = v7[view.typeId]

		if not v26 then
			continue
		end

		local v27 = view.x - p2
		local v28 = view.y - view.radius * v26 - p3
		local v29 = v27 * v27 + v28 * v28

		if not (v29 <= v24) then
			continue
		end

		v25 = view
		v24 = v29
	end

	local figure = v25 and v25.figure

	if figure and figure.playAttack and not figure:isAttacking() then
		figure:playAttack(true)
	end
end

local color35 = Color3.fromRGB(120, 180, 255)
local function startFlash(p, time: number, flash: number, flashMix: number?) -- 6 equivalent calls inferred from this helper
	if time < (p.flashReadyAt or -1e999) then
		return
	end

	p.flash = flash
	p.flashMix = flashMix
	p.flashReadyAt = time + flash + 0.12
end

function EnemyViews:armHurtFx(p): boolean
	if self.time - (p.fxAt or -1e999) < 0.2 then
		return false
	end

	p.fxAt = self.time

	if self.matchView.pixel then
		startFlash(p, self.time, 0.04, 0.5) -- inferred equivalent call
	else
		startFlash(p, self.time, 0.08) -- inferred equivalent call
	end

	p.punch = 0.1
	return true
end

function EnemyViews:petHit(p: number, p2: number, p3: number, flag: boolean, p4: number?)
	local view = self.views[p]

	if not view then
		return
	end

	if p4 and p4 > 0 and not view.def.boss then
		view.holdUntil = self.time + p4
		local x = view.x
		local y = view.y
		view.holdX = x
		view.holdY = y
	end

	view.fxAt = self.time

	if flag or not self.matchView.pixel then
		startFlash(view, self.time, 0.08) -- inferred equivalent call
	else
		startFlash(view, self.time, 0.04, 0.5) -- inferred equivalent call
	end

	view.punch = 0.1

	if view.def.boss or view.react == "stagger" or not (self.matchView.juice and self.matchView:juice()) then
		return
	end

	local v24 = view.x - p2
	local v25 = view.y - p3
	local v26 = math.sqrt(v24 * v24 + v25 * v25)
	local nudgePx = math.round((flag and 2 or 1) * ZombieReact.weightOf(view.def))

	if v26 > 0.001 and nudgePx > 0 then
		self:startReact(view, "flinch")
		local nudgeX = v24 / v26
		local nudgeY = v25 / v26
		view.nudgeX = nudgeX
		view.nudgeY = nudgeY
		view.nudge = 0.1
		view.nudgeTime = 0.1
		view.nudgePx = nudgePx
	end
end

function EnemyViews.blueBurn(p, p2: number, p3: number)
	local view = p.views[p2]

	if view then
		view.blueBurnUntil = math.max(view.blueBurnUntil or 0, p.time + p3 + 0.6)
	end
end

function EnemyViews.perkIce(p, items, p2: number)
	for _, item in items do
		local view = p.views[item]

		if view then
			view.perkIceUntil = p.time + p2
		end
	end
end

function EnemyViews.zapAt(data, p: number, p2: number)
	local candidates = data.candidates
	local v24 = 1936
	local v25 = nil

	for i = 1, data.hash:query(p, p2, 44, candidates) do
		local candidate = candidates[i]
		local v26 = (candidate.x - p) ^ 2 + (candidate.y - p2) ^ 2

		if not (v26 < v24) then
			continue
		end

		v25 = candidate
		v24 = v26
	end

	if v25 and data.time >= (v25.zapReady or 0) then
		local zapUntil = data.time + 0.1
		local zapReady = data.time + 0.55
		v25.zapUntil = zapUntil
		v25.zapReady = zapReady
	end
end

function EnemyViews.positionOf(p, p2: number)
	local view = p.views[p2]

	if view then
		return view.x, view.y
	end

	return nil, nil
end

function EnemyViews:setElite(p: number, p2: string)
	self.eliteIds[p] = p2
	local view = self.views[p]

	if view then
		self:markElite(view, p2)
	end
end

local function rgb(p: number, p2: number, p3: number) -- 6 equivalent calls inferred from this helper
	return Color3.fromRGB(p, p2, p3)
end

local v24 = {
	Armored = { glow = rgb(236, 242, 255) }, -- inferred equivalent call
	Swift = { glow = rgb(255, 222, 70), trail = true }, -- inferred equivalent call
	Splitter = {
		glow = rgb(255, 150, 50), -- inferred equivalent call
		parts = {
			{ name = "fx_elite_crack", x = "torso", y = "torso" }
		}
	},
	Vampire = { glow = rgb(190, 110, 255) }, -- inferred equivalent call
	Shielder = { glow = rgb(90, 170, 255), ring = true } -- inferred equivalent call
}

local v25 = {
	Armored = { "shield", rgb(200, 200, 212) },
	Swift = { "skip", rgb(255, 220, 70) },
	Splitter = { "clusterGrenade", rgb(255, 150, 50) },
	Vampire = { "health", rgb(196, 96, 236) },
	Shielder = { "sonar", rgb(90, 165, 255) }
}
local v26 = rgb(90, 170, 255) -- inferred equivalent call

function EnemyViews:markElite(state, elite: string)
	if state.elite == elite then
		return
	end

	state.elite = elite
	local v27 = v24[elite]

	if v27 and state.figure.setElite then
		state.figure:setElite(v27.glow, v27.parts, state.radius > 23 and 2 or 1)
	end

	if state.bar then
		self:eliteMark(state)
	else
		self:showHp(state, state.hpShare, false)
	end

	if self.onEliteView then
		self.onEliteView(state, elite)
	end
end

function EnemyViews:eliteMark(p)
	local bar = p.bar

	if not bar then
		return
	end

	local sprites = self.matchView.pixel and self.matchView.pixel.sprites
	local v27 = sprites and p.elite and sprites:get(`icon_elite_{p.elite}`)

	if v27 then
		if not bar.markSlot then
			local holder = sprites:holder(bar.root, 6)
			holder.Position = UDim2.fromScale(0.5, 0)
			bar.markSlot = sprites.slot(holder, 1)
			bar.markSprites = sprites
		end

		sprites:apply(bar.markSlot, v27, 1, false, 1, 0, -1)
	elseif bar.markSlot then
		bar.markSprites:park(bar.markSlot)
	end

	local v28

	if not v27 then
		v28 = v25[p.elite or ""]
	end

	if v28 and not bar.mark then
		bar.mark = Kit.icon(v28[1], {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0, -1),
			Size = UDim2.fromScale(0.42, 4),
			ZIndex = 5,
			Parent = bar.root
		})

		Create("UIAspectRatioConstraint", {
			AspectRatio = 1,
			DominantAxis = Enum.DominantAxis.Height,
			Parent = bar.mark
		})
	end

	if bar.mark then
		bar.mark.Visible = v28 ~= nil

		if v28 then
			Kit.setIcon(bar.mark, v28[1])
			bar.mark.ImageColor3 = v28[2]
		end
	end
end

function EnemyViews:updateElite(state, trailX: number, trailY: number, p: number)
	local v27 = v24[state.elite]

	if not v27 then
		return
	end

	if v27.ring then
		local shieldRing = state.shieldRing or self:shieldRing()
		state.shieldRing = shieldRing

		if shieldRing then
			local pixelUnit = self.pixelUnit or 1
			local v28 = math.round(trailX / pixelUnit) * pixelUnit
			local v29 = math.round(trailY / pixelUnit) * pixelUnit

			if shieldRing.Position.X.Scale ~= v28 or shieldRing.Position.Y.Scale ~= v29 then
				shieldRing.Position = UDim2.fromScale(v28, v29)
			end
		end
	end

	local figure = state.figure

	if v27.trail and figure.setTrail then
		local trailX2 = state.trailX or trailX
		local trailY2 = state.trailY or trailY
		state.trailX = trailX
		state.trailY = trailY
		local v28 = 1 - math.exp(p * -10)
		local v29 = math.max(p, 1 / 240)
		local trailVX = (state.trailVX or 0) + ((trailX - trailX2) / v29 - (state.trailVX or 0)) * v28
		local trailVY = (state.trailVY or 0) + ((trailY - trailY2) / v29 - (state.trailVY or 0)) * v28
		state.trailVX = trailVX
		state.trailVY = trailVY
		local pixelUnit = self.pixelUnit

		if pixelUnit and trailVX * trailVX + trailVY * trailVY >= 900 then
			local function at(p2: number) -- 2 equivalent calls inferred from this helper
				return { math.round(-trailVX * p2 / pixelUnit), (math.round(-trailVY * p2 / pixelUnit)) }
			end

			figure:setTrail({ at(0.06), at(0.12) }) -- inferred equivalent call
		else
			figure:setTrail(nil)
		end
	end
end

function EnemyViews:shieldRing()
	local pixelUnit = self.pixelUnit

	if not pixelUnit then
		return nil
	end

	if not PixelUi.canBake() then
		pixelUnit *= 2
	end

	local v27 = math.max(8, (math.round(Elites.list.Shielder.radius * 2 / pixelUnit)))
	local v28 = v27 / 2
	local shape = PixelUi.shape(nil, v27, v27, function(p: number, p2: number): boolean
		local v29 = p + 0.5 - v28
		local v30 = p2 + 0.5 - v28
		local v31 = math.sqrt(v29 * v29 + v30 * v30)

		if v28 - 0.5 < v31 or v31 < v28 - 1.5 then
			return false
		end

		return math.floor((math.atan2(v30, v29) + 3.141592653589793) / 6.283185307179586 * 28 * 2) % 2 == 0
	end, v26, v26, pixelUnit, 2, 0.3, 0.3, `eliteRing{v27}`)
	shape.AnchorPoint = Vector2.new(0.5, 0.5)
	shape.Size = UDim2.fromScale(v27 * pixelUnit, v27 * pixelUnit)
	shape.Parent = self.matchView.view.layers.Aura
	return shape
end

function EnemyViews:setHp(p: number, p2: number)
	local view = self.views[p]

	if view then
		self:showHp(view, p2, view.hurtFx == true)
	end
end

function EnemyViews.setPoison(p, p2: number, poison: number)
	local view = p.views[p2]

	if view then
		view.poison = poison
	end
end

function EnemyViews.clearPoison(p)
	for _, view in p.views do
		view.poison = 0
	end
end

function EnemyViews.countPoisoned(p, p2: number, p3: number, p4: number)
	local v27 = p4 * p4
	local count = 0

	for _, view in p.views do
		if not (view.poison > 0) then
			continue
		end

		local v28 = view.toX - p2
		local v29 = view.toY - p3

		if v28 * v28 + v29 * v29 <= v27 then
			count += 1
		end
	end

	return count
end

function EnemyViews.startClimb(data, p: number, p2: number, p3: number, p4: number, entry)
	for k, v27 in data.climbing do
		if data.time > v27.untilAt + 2 then
			data.climbing[k] = nil
		end
	end

	local climb = {
		untilAt = data.time + p2,
		x = p3,
		y = p4,
		entry = entry
	}
	data.climbing[p] = climb
	local view = data.views[p]

	if view then
		view.climb = climb
		local toX = view.toX
		local toY = view.toY
		climb.hangX = toX
		climb.hangY = toY
		view.figure:setVisible(false)
	end
end

local function setGuiShown(p, flag: boolean) -- 3 equivalent calls inferred from this helper
	if flag then
		Pool.show(p)
	else
		Pool.hide(p)
	end
end

function EnemyViews:setShown(data, flag: boolean)
	data.figure:setVisible(flag and not data.climb)

	if data.bar then
		local root = data.bar.root

		if flag then
			Pool.show(root)
		else
			setGuiShown(root, false) -- inferred equivalent call
		end
	end

	if data.dizzy then
		local dizzy = data.dizzy

		if flag then
			Pool.show(dizzy)
		else
			setGuiShown(dizzy, false) -- inferred equivalent call
		end
	end

	if data.fire then
		local root = data.fire.root

		if flag then
			Pool.show(root)
		else
			setGuiShown(root, false) -- inferred equivalent call
		end
	end

	if data.aura and not flag then
		self:releaseAura(data)
	end

	if data.badge and not flag then
		self:releaseBadge(data)
	end
end

function EnemyViews:releaseBadge(p)
	self.badgeTotal -= 1
	p.badge.pool:release(p.badge.entry)
	p.badge = nil
end

function EnemyViews:releaseAura(p)
	self.auraTotal -= 1
	Glow.off(p.aura.entry)
	p.aura.pool:release(p.aura.entry)
	p.aura = nil
end

function EnemyViews:releaseExtras(state)
	if state.elite then
		self.eliteIds[state.id] = nil

		if state.figure.setElite then
			state.figure:setElite(nil, nil)
		end

		if state.shieldRing then
			state.shieldRing:Destroy()
			state.shieldRing = nil
		end
	end

	if state.aura then
		self:releaseAura(state)
	end

	if state.badge then
		self:releaseBadge(state)
	end

	if state.dizzy then
		self.dizzyTotal -= 1
		self.dizzyPool:release(state.dizzy)
		state.dizzy = nil
	end

	if state.fire then
		self.fireTotal -= 1
		Glow.off(state.fire)
		self.firePool:release(state.fire)
		state.fire = nil
	end

	if state.bar then
		self:releaseBar(state)
	end
end

function EnemyViews:releaseBar(p)
	p.bar.fill.Visible = true

	if p.bar.mark then
		p.bar.mark.Visible = false
	end

	if p.bar.markSlot then
		p.bar.markSprites:park(p.bar.markSlot)
	end

	self.barPool:release(p.bar)
	p.bar = nil

	if self.barViews[p] then
		self.barViews[p] = nil
		self.barCount -= 1
	end
end

function EnemyViews:splitterDeath(p)
	local matchView = self.matchView
	local dropPods = matchView.dropPods

	if dropPods and (matchView.airStrikes == nil or not matchView.airStrikes:struck(p.x)) then
		return dropPods:splitterDeath(p)
	end

	return false
end

function EnemyViews:endSnapshot()
	local matchView = self.matchView
	local effects = matchView.effects
	local count = 0
	local maxValue2 = 0

	for k, view in self.views do
		view.lastShare = view.hpShare
		local flag

		if view.seenAt == self.snapshotIndex or not view.climb then
			flag = false
		else
			flag = true

			if view.climb.entry then
				effects:endClimb(view.climb.entry)
			end

			self.climbing[k] = nil
			view.climb = nil
			local body = PixelBody.bodies[view.typeId]

			if body then
				view.y += (body.top + body.bottom) / 2
			end
		end

		local raid = self.matchView.map and self.matchView.map.raid

		if view.seenAt == self.snapshotIndex or not (view.def.boss and raid) then
			if view.seenAt == self.snapshotIndex or not view.def.boss then
				if
					view.seenAt == self.snapshotIndex
					or not view.def.split
					or not view.onScreen
					or flag
					or not self:splitterDeath(view)
				then
					if
						view.seenAt == self.snapshotIndex
						or view.onScreen
						and not view.def.quietDeath
						and (not view.def.burrow or matchView.burrows == nil or not matchView.burrows:goneUnder(k))
					then
						if view.seenAt ~= self.snapshotIndex then
							local v27 = view.radius / 20
							local v28 = self.time - view.lastMyHit < 0.35
							local railTarget = matchView:isRailTarget(k)
							local v29 = not railTarget and bit32.band(view.flags, Frozen) ~= 0

							local v30 = not (railTarget or v29)

							if v30 then
								if matchView.airStrikes == nil then
									v30 = false
								else
									v30 = matchView.airStrikes:struck(view.x)
								end
							end

							local v31 = not (railTarget or v29)

							if v31 then
								if v30 then
									v31 = v30
								elseif bit32.band(view.flags, Burning) == 0 then
									if matchView.structures == nil then
										v31 = false
									else
										v31 = matchView.structures:inFlame(view.x, view.y, view.radius)
									end
								else
									v31 = true
								end
							end

							local v32 = { figure = view.figure, typeId = view.typeId, timer = 0.07 }
							local v33 = v28 and self:heavyGun(view.lastHitSlot)

							if v29 then
								effects:shards(view.x, view.y - view.radius * 0.6, view.radius, color14)
								effects:snowBurst(view.x, view.y - view.radius * 0.8, view.radius * 2, 2)

								if not flag then
									effects:splat(view.x, view.y + view.radius * 0.5, view.radius * 1.2, color15)
								end

								count += 1
								maxValue2 = math.max(maxValue2, matchView:volumeAt(view.x, view.y))
								view.figure:setTint(color7, 0.8)
								v32.timer = 0.18
								v32.duration = 0.18
								v32.fromScale = 1.08
								v32.toScale = 0.1
							elseif railTarget then
								effects:shards(view.x, view.y - view.radius * 0.6, view.radius, color20)
								Sounds.play("Disintegrate", matchView:volumeAt(view.x, view.y))
								view.figure:setTint(color19)
								v32.timer = 0.22
								v32.duration = 0.22
								v32.fromScale = 1.18
								v32.toScale = 0.05
							elseif v31 then
								effects:ash(view.x, view.y - view.radius * 0.5, view.radius)

								if not (flag or v30 or self:ashPile(view)) then
									effects:splat(view.x, view.y + view.radius * 0.5, view.radius * 1.4, color18)
								end

								view.figure:setTint(color17)
								v32.timer = 0.4
								v32.duration = 0.4
								v32.fromScale = 1
								v32.toScale = 0.3
								v32.atFeet = true
							elseif view.poison > 0 then
								if self.time - self.gasDeathAt > 0.15 then
									self.gasDeathAt = self.time
									self.gasDeaths = 0
								end

								if self.gasDeaths < 6 then
									self.gasDeaths += 1
									effects:gasPop(view.x, view.y - view.radius * 0.6, view.radius * 0.8)
								end

								view.figure:setTint(gas2, 0.6)
							else
								local mech = view.def.mech == true
								local radius = view.radius
								local flags = view.flags
								local v34 = view.def.set == 2 or mech
								local v35 = view.def.skin == "sand"
								local recipe = view.figure.recipe
								local v36

								if recipe and recipe.pivotY then
									v36 = recipe.pivotY
								else
									v36 = radius * 0.5
								end

								local function pop(x: number, y: number)
									local fx = matchView.pixel and matchView.pixel.fx

									if not (v35 and fx and fx:sandPoof(x, y, radius)) then
										effects:burst(x, y, radius * (v33 and 1.3 or 1), color3)
									end

									if v35 and fx and fx:bandageBits(x, y, radius) then
										v34 = false
									elseif v35 then
										v34 = true
									end

									local v38

									if not flag then
										v38 = self:pixelFx()
									end

									if v38 then
										v38:dustPile(x, y + v36, radius)
									end

									if v34 and matchView.pixel and matchView.pixel.fx then
										matchView.pixel.fx:scrapBits(x, y, radius)
									end

									if mech then
										effects:sparks(
											x,
											y - radius * 0.4,
											math.random() * 3.141592653589793 * 2,
											color,
											8
										)

										effects:puff(x, y - radius * 0.6, radius * 1.6, color2, 0.6)
									end

									effects:gibs(x, y, v, math.ceil(math.min(v27, 2) * 6 * (v28 and 1.4 or 1)), v27)

									if v28 then
										effects:gibs(x, y - radius * 0.6, v, 2, math.max(1, v27), true)
									end

									if bit32.band(flags, Chilled) ~= 0 then
										effects:snowBurst(x, y - radius * 0.8, radius * 1.5, 1)
									end
								end

								local v38

								if matchView.juice then
									v38 = matchView:juice()
								end

								local v39

								if v38 == nil then
									v39 = false
								else
									v39 = not flag and (not isStudio or Workspace:GetAttribute("KillKnockOff") ~= true)

									if v39 then
										if view.hitDirAt == nil then
											v39 = false
										else
											v39 = self.time - view.hitDirAt < 0.35
										end
									end
								end

								local wait = not (v38 and v28) and 0 or self:killStop(view.lastHitSlot)
								local v41 = LowEnd.pick(24, 14, 0)
								local v42

								if v39 or wait > 0 then
									v42 = self.flying < v41
								else
									v42 = false
								end

								local v43 = not flag and self:canReactDeath(view)

								if v42 or v43 then
									v32.pop = pop
									local x = view.x
									local y = view.y
									v32.x = x
									v32.y = y
									v32.age = 0

									if v42 then
										self.flying += 1
										v32.counted = true
										v32.stage = wait > 0 and "hold" or "fly"
										v32.wait = wait

										if v39 then
											if isStudio then
												self.layer:SetAttribute(
													"Kill_fly",
													(self.layer:GetAttribute("Kill_fly") or 0) + 1
												)
											end

											local v45

											if ZombieReact.stage() >= 1 then
												v45 = math.clamp(ZombieReact.weightOf(view.def), 0.5, 1)
											else
												v45 = math.clamp(20 / radius, 0.5, 1)
											end

											local v46 = (v33 and 51 or 34) * v45

											local flyX = view.hitDirX * v46
											local flyY = view.hitDirY * v46
											v32.flyX = flyX
											v32.flyY = flyY
										end

										view.figure:setTint(color4)
									else
										v32.stage = "pop"
									end

									if v43 then
										self.reacting += 1
										v32.reacting = true
										v32.checkKind = true
										v32.radius = radius
										v32.weight = ZombieReact.weightOf(view.def)
										local v44

										if self.time - view.lastHitAt < 0.35 then
											v44 = matchView:gunOfSlot(view.lastHitSlot)
										else
											v44 = false
										end

										v32.chain = v44 and v44.chains ~= nil
									end
								else
									pop(view.x, view.y)

									view.figure:setTint(color4)
								end
							end

							if self.time - view.lastHitAt < 0.35 then
								local gunOfSlot = matchView:gunOfSlot(view.lastHitSlot)

								if gunOfSlot and gunOfSlot.killFx == "soul" then
									effects:soul(view.x, view.y - view.radius * 0.8, view.radius)
								end
							end

							view.figure:setScale(v32.stage and 1 or v32.fromScale or 1.28, v32.atFeet)

							if v28 then
								matchView:shake(math.min(4, 1 + v27 * 0.9) + (v33 and 0.75 or 0))
								Sounds.play("Kill", 1, matchView:comboPitch())
							else
								Sounds.play("Kill", matchView:volumeAt(view.x, view.y) * 0.7)
							end

							self:deathGroan(view, v28 and 1 or matchView:volumeAt(view.x, view.y) * 0.7)
							table.insert(self.dying, v32)
							self:releaseExtras(view)
							self.views[k] = nil
						end
					else
						self:releaseExtras(view)
						self:getPool(view.typeId):release(view.figure)
						self.views[k] = nil
					end
				else
					self:releaseExtras(view)
					self.views[k] = nil
				end
			else
				self:releaseExtras(view)

				if view.onScreen then
					self:startBossDeath(view)
				else
					self:getPool(view.typeId):release(view.figure)
					self:bossBanner()
				end

				self.views[k] = nil
			end
		else
			self:releaseExtras(view)
			local raidViews = self.matchView.raidViews

			if view.typeId ~= "KrakenHead" or not (raidViews and raidViews:headDeath(view)) then
				self:getPool(view.typeId):release(view.figure)
			end

			self.views[k] = nil
		end
	end

	if count > 0 then
		local time = self.time
		self.shatterChain = not (time - self.shatterAt <= 0.45) and 0 or math.min(8, self.shatterChain + 1)

		self.shatterAt = time
		Sounds.play("IceShatter", maxValue2 * math.min(1, count * 0.08 + 0.55), 1 + self.shatterChain * 0.06)
	end
end

function EnemyViews:hit(p: number, p2: number, p3: number, p4: number)
	local view = self.views[p]

	if not view then
		return
	end

	local matchView = self.matchView
	local lastHitSlot = bit32.band(p4, HIT_SLOT_MASK)
	local v27 = bit32.band(p4, HIT_DIRECT) ~= 0
	local v28 = v27 and lastHitSlot == matchView.slot

	if v27 then
		view.lastHitSlot = lastHitSlot
		view.lastHitAt = self.time
	end

	local v29

	if v27 and matchView.juice then
		v29 = matchView:juice()
	end

	if v29 then
		local v30

		if v28 then
			v30 = matchView.localPlayer
		else
			v30 = matchView.players:getView(lastHitSlot)
		end

		local v31 = view.x - (v30 and v30.x or view.x)
		local v32 = view.y - (v30 and v30.y or view.y)
		local v34 = math.sqrt(v31 * v31 + v32 * v32)

		if v34 > 0.001 then
			local hitDirX2 = v31 / v34
			local hitDirY2 = v32 / v34
			local time = self.time
			view.hitDirX = hitDirX2
			view.hitDirY = hitDirY2
			view.hitDirAt = time

			local v37 = v28 and (self:heavyKill(lastHitSlot) and 3 or 2) or 1

			local gunOfSlot = matchView:gunOfSlot(lastHitSlot)
			local nudgePx = math.round(v37 * (gunOfSlot and GunFeel.of(gunOfSlot).push or 1) * ZombieReact.weightOf(view.def))

			if not view.def.boss and nudgePx > 0 and view.react ~= "stagger" then
				self:startReact(view, "flinch")
				local hitDirX = view.hitDirX
				local hitDirY = view.hitDirY
				view.nudgeX = hitDirX
				view.nudgeY = hitDirY
				view.nudge = 0.1
				view.nudgeTime = 0.1
				view.nudgePx = nudgePx
			end
		end

		if v28 and matchView.localPlayer and matchView.localPlayer.flashReticle then
			matchView.localPlayer:flashReticle()
		end

		self:checkStagger(view, lastHitSlot, p3)
	end

	local v30 = true

	if v28 then
		view.fxAt = self.time
		startFlash(view, self.time, 0.08) -- inferred equivalent call
		view.punch = 0.1
	else
		v30 = self:armHurtFx(view)
	end

	if v28 then
		view.lastMyHit = self.time
		local v31 = bit32.band(p4, HIT_CRIT) ~= 0
		local effects = matchView.effects
		local x = view.x
		local v32 = view.y - view.radius * 1.6
		local v34

		if v31 then
			v34 = color34
		end

		effects:damageNumber(x, v32, p2, v34, nil, v31)

		if v31 then
			Sounds.play("PierceDing", 0.7, 1.35)
			local fx = matchView.pixel and matchView.pixel.fx

			if fx then
				fx:play("fx_crit_star", view.x, view.y - view.radius, { z = 8 })
			end
		end

		if matchView.crosshair then
			matchView.crosshair:hit(p3 <= 0)
		end

		local localPlayer = matchView.localPlayer
		local v35 = view.x - (localPlayer and localPlayer.x or view.x)
		local v36 = view.y - (localPlayer and localPlayer.y or view.y)
		local v37 = math.sqrt(v35 * v35 + v36 * v36)

		if not v29 and v37 > 0.001 and not view.def.boss then
			local nudgeX = v35 / v37
			local nudgeY = v36 / v37
			view.nudgeX = nudgeX
			view.nudgeY = nudgeY
			view.nudge = 0.06
			view.nudgeTime = nil
			view.nudgePx = nil
		end

		if self:heavyGun(lastHitSlot) then
			matchView.effects:sparks(view.x, view.y - view.radius * 0.9, 0, color22, 4)
			Sounds.play("Hit", 1, 0.85)
		else
			Sounds.play("Hit", 0.7)
		end
	end

	self:showHp(view, p3, v30)
end

function EnemyViews.roar(p, p2: number, p3: number)
	local view = p.views[p2]

	if view then
		view.roar = p3
		view.roarLength = p3
	end
end

function EnemyViews:updateKillStage(state, p: number)
	local figure = state.figure

	if state.checkKind then
		state.checkKind = nil
		local deathKind, v27 = self:deathKind(state)

		if deathKind then
			self:startReactDeath(state, deathKind, v27)
		else
			self:endReactDeath(state)
		end
	end

	if state.stage == "shock" or state.stage == "blast" then
		local v27, v28, v29 = self:updateReactDeath(state, p)

		if not v29 then
			return
		end

		state.x = v27
		state.y = v28
		state.stage = "pop"
	end

	if state.stage == "hold" then
		state.wait -= p

		if state.wait > 0 then
			return
		end

		state.stage = state.flyX and "fly" or "pop"
		state.age = 0
	end

	local v27 = state.x
	local v28 = state.y

	if state.stage == "fly" then
		state.age += p
		local v29 = math.min(1, state.age / 0.12)
		local v30 = 1 - (1 - v29) * (1 - v29)
		v27 = state.x + state.flyX * v30
		v28 = state.y + state.flyY * v30

		if state.age >= 0.035 and not state.colored then
			state.colored = true
			figure:setTint(nil)
		end

		figure:setPosition(v27, v28 - math.sin(v29 * 3.141592653589793) * 10)
		figure:setDepth(math.floor(v28 / 4) + 100000)

		if v29 < 1 then
			return
		end

		if Workspace:GetAttribute("KillBounceOn") == true then
			if isStudio then
				self.layer:SetAttribute("Kill_bounce", (self.layer:GetAttribute("Kill_bounce") or 0) + 1)
			end

			state.stage = "bounce"
			state.age = 0
			state.x = v27
			state.y = v28
			return
		end
	end

	if state.stage == "bounce" then
		state.age += p
		local v29 = math.min(1, state.age / 0.1)
		v27 = state.x + state.flyX * 0.25 * v29
		v28 = state.y + state.flyY * 0.25 * v29
		figure:setPosition(v27, v28 - math.sin(v29 * 3.141592653589793) * 4)
		figure:setDepth(math.floor(v28 / 4) + 100000)

		if v29 < 1 then
			return
		end
	end

	state.stage = nil

	if state.counted then
		state.counted = nil
		self.flying = math.max(0, self.flying - 1)
	end

	self:endReactDeath(state)
	figure:setPosition(v27, v28)
	state.pop(v27, v28)
	figure:setTint(color4)
	figure:setScale(1.28)
	state.timer = 0.07
end

function EnemyViews:canReactDeath(p): boolean
	if self.matchView.pixel and not (ZombieReact.stage() < 1 or ZombieReact.weightOf(p.def) <= 0) then
		return self.reacting < LowEnd.pick(40, 20, 10)
	end

	return false
end

local function pushMark(list, p) -- 2 equivalent calls inferred from this helper
	if #list >= 48 then
		table.remove(list, 1)
	end

	table.insert(list, p)
end
function EnemyViews.noteShock(p, list)
	if ZombieReact.stage() < 1 then
		return
	end

	local now = os.clock()

	for i = 1, #list - 1, 2 do
		pushMark(p.shockMarks, { -- inferred equivalent call
			x = list[i],
			y = list[i + 1],
			radius = 14,
			at = now
		})
	end
end
function EnemyViews.noteBlast(p, p2: number, p3: number, radius: number, p4: number, p5: string?)
	if ZombieReact.stage() < 1 then
		return
	end

	local v27 = {
		x = p2,
		y = p3,
		radius = radius,
		at = os.clock() + p4
	}
	local v28 = if p5 and v8[p5] then p.shockMarks else p.blastMarks
	pushMark(v28, v27) -- inferred equivalent call
end

function EnemyViews:deathKind(data)
	if data.chain then
		return "shock", nil
	end

	local now = os.clock()
	local function near(list)
		for i = #list, 1, -1 do
			local item = list[i]

			if not (now - item.at <= 0.4 and item.at - now <= 0.05) then
				continue
			end

			local v27 = data.x - item.x
			local v28 = data.y - item.y
			local v29 = item.radius + data.radius

			if v27 * v27 + v28 * v28 <= v29 * v29 then
				return item
			end
		end

		return nil
	end

	local v27 = near(self.shockMarks)

	if v27 then
		return "shock", v27
	end

	local v28 = near(self.blastMarks)

	if v28 then
		return "blast", v28
	end

	return nil, nil
end

function EnemyViews:startReactDeath(state, stage: string, p)
	local figure = state.figure
	state.stage = stage
	state.age = 0

	if isStudio then
		local formatted = `React_{stage}`
		self.layer:SetAttribute(formatted, (self.layer:GetAttribute(formatted) or 0) + 1)
	end

	figure:setTint(nil)

	if state.counted then
		state.counted = nil
		self.flying = math.max(0, self.flying - 1)
	end

	local effects = self.matchView.effects

	if stage == "shock" then
		effects:sparks(state.x, state.y - state.radius, 0, color21, 4)
		state.lit = nil
	else
		local x = state.x
		local v27 = if p then p.x else state.x
		local v28 = x - v27
		local y = state.y
		local v29 = if p then p.y else state.y
		local v30 = y - v29
		local v31 = math.sqrt(v28 * v28 + v30 * v30)
		local weight = state.weight or 1

		if v31 > 0.001 then
			local driftX = v28 / v31 * 16 * weight
			local driftY = v30 / v31 * 16 * weight
			state.driftX = driftX
			state.driftY = driftY
		else
			state.driftX = 0
			state.driftY = 0
		end

		state.hop = (v9[1] + math.random() * (v9[2] - v9[1])) * weight
		state.side = state.driftX < 0 and -1 or 1
		state.turned = false
	end
end

function EnemyViews:updateReactDeath(state, p: number)
	local figure = state.figure
	state.age += p

	if state.stage == "shock" then
		local lit = math.floor(state.age / (1 / 24)) % 2 == 0

		if lit == state.lit then
			return state.x, state.y, state.age >= 0.25
		end

		state.lit = lit
		local v27

		if lit then
			v27 = color4
		end

		figure:setTint(v27)

		return state.x, state.y, state.age >= 0.25
	else
		local v27 = math.min(1, state.age / 0.32)
		local v28 = state.x + state.driftX * v27
		local v29 = state.y + state.driftY * v27
		figure:setPosition(v28, v29)
		figure:setDepth(math.floor(v29 / 4) + 100000)
		figure:setLift(math.sin(v27 * 3.141592653589793) * state.hop)
		local turned = v27 >= 0.5

		if turned ~= state.turned then
			state.turned = turned
			turnFigure(figure, not turned and 0 or 90 * state.side) -- inferred equivalent call
		end

		if v27 < 1 then
			return v28, v29, false
		end

		turnFigure(figure, 0) -- inferred equivalent call
		figure:setLift(0)
		return v28, v29, true
	end
end

function EnemyViews:endReactDeath(state)
	if state.reacting then
		state.reacting = nil
		self.reacting = math.max(0, self.reacting - 1)
	end

	if state.turned then
		state.turned = false
		turnFigure(state.figure, 0) -- inferred equivalent call
	end
end

function EnemyViews:heavyKill(p: number?)
	local v27 = p and self.matchView:gunOfSlot(p)
	return v27 ~= nil and Recoil.isHeavy(GunFeel.of(v27).kick, v27.interval or 1)
end

function EnemyViews:killStop(p: number?)
	local v27 = p and self.matchView:gunOfSlot(p)

	if not v27 then
		return 0
	end

	local stop = GunFeel.of(v27).stop

	if stop then
		return stop
	end

	return if self:heavyKill(p) then 0.05 else 0
end

function EnemyViews:heavyGun(p: number?): boolean
	local v27 = p and self.matchView:gunOfSlot(p)
	return v27 ~= nil and GunFeel.of(v27).kick >= 15
end

function EnemyViews:startReact(p, react: string)
	if p.react and p.react ~= react then
		self:endReact(p)
	end

	p.react = react
end

function EnemyViews:endReact(state)
	if state.react == "flinch" then
		state.nudge = 0
	elseif state.react == "stagger" then
		state.stagger = nil
		state.nudge = 0

		if state.figure.setSquash then
			state.figure:setSquash(0)
		end
	end

	state.react = nil
end

function EnemyViews:checkStagger(state, burstSlot: number, hitShare: number)
	if hitShare <= 0 or not self.matchView.pixel or ZombieReact.stage() < 2 then
		return
	end

	local weight = ZombieReact.weightOf(state.def)

	if weight <= 0 then
		return
	end

	local gunOfSlot = self.matchView:gunOfSlot(burstSlot)

	if gunOfSlot and (gunOfSlot.pellets or 1) > 1 then
		if state.burstSnap ~= self.snapshotIndex or state.burstSlot ~= burstSlot then
			state.burstSnap = self.snapshotIndex
			state.burstSlot = burstSlot
			state.burstCount = 0
		end

		state.burstCount += 1
	else
		state.burstCount = 0
	end

	local v27

	if state.hitShareSnap == self.snapshotIndex then
		v27 = state.hitShare
	else
		v27 = state.lastShare or state.hpShare
	end

	local snapshotIndex = self.snapshotIndex
	state.hitShare = hitShare
	state.hitShareSnap = snapshotIndex

	if
		v27 - hitShare < 0.35 and state.burstCount < 3
		or (state.react == "stagger" or self.time < (state.staggerReady or 0))
	then
		return
	end

	state.staggerReady = self.time + 0.6

	if isStudio then
		self.layer:SetAttribute("React_stagger", (self.layer:GetAttribute("React_stagger") or 0) + 1)
	end

	self:startReact(state, "stagger")
	state.stagger = 0.2
	local figure = state.figure

	if figure.setSquash then
		figure:setSquash((math.max(1, (math.round(1 * weight)))))
	end

	if state.hitDirX then
		local hitDirX = state.hitDirX
		local hitDirY = state.hitDirY
		state.nudgeX = hitDirX
		state.nudgeY = hitDirY
		state.nudge = 0.2
		state.nudgeTime = 0.2
		state.nudgePx = math.max(1, (math.round(2 * weight)))
	end

	startFlash(state, self.time, 0.08) -- inferred equivalent call
	local pixelFx = self:pixelFx()

	if pixelFx then
		local y = state.y
		local v28

		if figure.top then
			v28 = -figure:top()
		else
			v28 = -state.radius * 1.6
		end

		local v29 = y + v28

		for i = -1, 1, 2 do
			pixelFx:play("fx_crit_star", state.x + i * 10, v29, { z = 8 })
		end
	end
end

function EnemyViews:bossBanner()
	local hud = self.matchView.hud

	if hud and hud.showBanner then
		hud:showBanner("BOSS DOWN!", color23, 1.8)
	end
end

function EnemyViews:startBossDeath(data)
	local figure = data.figure
	figure:setTint(color4)
	figure:setScale(1)
	table.insert(self.dying, {
		figure = figure,
		typeId = data.typeId,
		boss = true,
		age = 0,
		fired = 0,
		timer = Waves.airStrike.bossDeath,
		chainTime = Waves.airStrike.bossDeath - 0.1 - 0.1,
		x = data.x,
		y = data.y,
		radius = data.radius,
		frost = data.typeId == "FrostGiant"
	})

	self.matchView:shake(3)
	Sounds.play("Hit", 1, 0.7)
	self:bossBanner()
end

function EnemyViews:ashPile(data): boolean
	local pixelFx = self:pixelFx()
	local figure = data.figure
	local v27 = data.y + (figure.recipe and figure.recipe.pivotY or data.radius * 0.5)

	return pixelFx ~= nil and pixelFx:play("fx_ash_pile", data.x, v27, {
		layer = "Marks",
		scale = math.clamp(math.round(data.radius / 20), 1, 3),
		flipped = math.random() < 0.5,
		delay = 0.15,
		life = 1.5,
		fade = 0.5
	}) ~= nil
end

function EnemyViews:pixelFx()
	local pixel = self.matchView.pixel
	return pixel and pixel.fx
end

function EnemyViews:bossBlast(data, p: number, p2: number)
	local radius = data.radius
	local v27 = data.x + (math.random() * 2 - 1) * radius * 0.8
	local v28 = data.y - radius * (0.3 + math.random() * 1.4)
	local pixelFx = self:pixelFx()
	local v29

	if p % 3 == 0 then
		v29 = true
	elseif p2 >= 0.65 then
		v29 = p % 2 == 0
	else
		v29 = false
	end

	local v30

	if v29 and p2 >= 0.65 then
		v30 = "fx_boom_m"
	elseif not v29 and p % 2 == 0 then
		v30 = "fx_boom_s"
	else
		v30 = if v29 then "fx_boom_slug_s" else "fx_burst_chain"
	end

	local scale

	if pixelFx and pixelFx.sprites:get(v30) then
		scale = 1
	else
		v30 = v29 and "fx_boom_m" or "fx_boom_s"
		scale = if v29 then 1 else 2
	end

	if not (pixelFx and pixelFx:play(v30, v27, v28, { scale = scale })) then
		self.matchView.effects:burst(v27, v28, radius * (v29 and 0.6 or 0.4), color24)
	end

	self.matchView:shake(p2 * 4 + 3)
	Haptics.play("boom", v10[1] + (v10[2] - v10[1]) * p2)
	local v31 = v11[1] + (v11[2] - v11[1]) * p2

	if Sounds.has("BossPopChain") then
		Sounds.play("BossPopChain", p2 * 0.4 + 0.8, v31)
	else
		Sounds.play("SmallExplosion", p2 * 0.4 + 0.8, v31)
	end
end

function EnemyViews:bossFinale(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local x = data.x
	local y = data.y
	local radius = data.radius
	local v27 = y - radius * 0.8
	local pixelFx = self:pixelFx()

	local v28 = "fx_boom_l"
	local scale = 2
	local v29

	if pixelFx == nil then
		v29 = false
	else
		v29 = pixelFx.sprites:get("fx_boss_boom") ~= nil
	end

	if v29 then
		v28 = "fx_boss_boom"
		scale = 1
	elseif data.frost then
		v28 = "fx_boom_frost"
	elseif pixelFx and pixelFx.sprites:get("fx_boom_slug_l") then
		v28 = "fx_boom_slug_l"
		scale = 1
	end

	local v30

	if pixelFx == nil then
		v30 = false
	else
		v30 = pixelFx:play(v28, x, v27, { scale = scale }) ~= nil
	end

	if pixelFx then
		pixelFx:play("fx_shock", x, y - radius * 0.3)
		pixelFx:play("fx_shock", x, y - radius * 0.3, { delay = 0.14 })

		if v30 and not v29 then
			for i = 1, 4 do
				local v31 = (i / 4 + math.random() * 0.15) * 3.141592653589793 * 2
				pixelFx:play(v28, x + math.cos(v31) * radius * 0.95, v27 + math.sin(v31) * radius * 0.7, {
					scale = scale,
					delay = v12[1] + math.random() * (v12[2] - v12[1])
				})
			end
		end
	end

	if not v30 then
		effects:burst(x, v27, radius * 2.2, color24)
		effects:ring(x, y, radius * 1.5, color4)
	end

	effects:gibs(x, v27, v4, 18, 2, true)

	if pixelFx then
		pixelFx:ash(x, y, radius * 0.7, radius * 1.6, 8)
	end

	for _ = 1, 5 do
		effects:puff(
			x + (math.random() * 2 - 1) * radius,
			v27 + (math.random() * 2 - 1) * radius * 0.6,
			radius * (0.5 + math.random() * 0.4),
			color25,
			0.9 + math.random() * 0.5
		)
	end

	effects:splat(x, y + radius * 0.3, radius * 2.6, color18)
	matchView:shake(14)

	Sounds.play("Explosion", 1.6, 0.75)
	Haptics.play("boom", 1)
end

function EnemyViews:updateBossDeath(state, p: number): boolean
	local bossDeathSlow

	if isStudio then
		bossDeathSlow = Workspace:GetAttribute("BossDeathSlow")
	end

	local age = state.age

	if typeof(bossDeathSlow) == "number" and bossDeathSlow > 0 then
		p *= bossDeathSlow
	end

	state.age = age + p
	local v27 = state.age - 0.1

	if v27 >= 0 then
		local v28 = math.clamp(v27 / state.chainTime, 0, 1)
		local v29 = math.min(18, math.floor(v28 ^ (5 / 3) * 18) + 1)

		while state.fired < v29 do
			state.fired += 1
			self:bossBlast(state, state.fired, (state.fired - 1) / 17)
		end

		state.figure:setScale(v28 >= 0.85 and 1.28 or v28 * 0.15 + 1)
		local v30 = math.floor(v27 / 0.05) % 2 == 0
		local figure = state.figure
		local v31

		if v30 then
			v31 = color4
		end

		figure:setTint(v31)
		state.figure:setPosition(state.x + (v30 and 1 or -1) * (self.pixelUnit or 2), state.y)
	end

	if state.age >= state.timer then
		self:bossFinale(state)
		return true
	end

	return false
end

function EnemyViews:showHp(state, p: number, flag: boolean)
	if state.def.boss and not state.def.hpBar then
		return
	end

	state.barHitAt = self.time

	if not state.bar then
		if self.barLimit and self.barCount >= self.barLimit then
			local v27 = 1e999
			local v28 = nil

			for k in self.barViews do
				if not (k.barHitAt < v27) or k.elite then
					continue
				end

				v27 = k.barHitAt
				v28 = k
			end

			if v28 then
				self:releaseBar(v28)
			end
		end

		self.barViews[state] = true
		self.barCount += 1
		state.bar = self.barPool:acquire()

		if state.bar.colorShare ~= 1 then
			state.bar.colorShare = 1
			state.bar.gradient.Color = barColors(color29, self.pixelUnit ~= nil)
		end

		state.barWidth = state.def.hpBar and 92 or math.clamp(state.radius * 1.8, 26, 64)
		state.trailShare = state.hpShare
		state.trailDelay = 0
		state.barPunch = 0
		state.barSized = false
		state.shownTrail = nil
		state.bar.trail.Size = UDim2.fromScale(state.hpShare, 1)
		state.bar.root.Visible = state.onScreen ~= false
		self:eliteMark(state)
	end

	if p < state.hpShare then
		state.trailShare = math.max(state.trailShare, state.hpShare)
		state.trailDelay = 0.25
		state.hpShare = p
	elseif state.elite == "Vampire" and state.hpShare + 0.005 < p then
		state.hpShare = p
		state.trailShare = p
	end

	if flag then
		state.barPunch = 0.14
		state.barSized = false
	end

	local crackAt = state.def.crackAt

	if crackAt and not state.cracked and state.hpShare < crackAt then
		state.cracked = true
		local figure = state.figure

		if figure.setAction and figure:hasAction("crack") then
			figure:setAction("crack")
		end
	end

	state.bar.fill.Size = UDim2.fromScale(state.hpShare, 1)
	state.bar.fill.Visible = state.hpShare > 0.001

	local bar = state.bar

	if math.abs(bar.colorShare - state.hpShare) >= 0.05 or state.hpShare < 1 and bar.colorShare >= 1 then
		bar.colorShare = state.hpShare
		local v27

		if state.hpShare > 0.5 then
			v27 = color30:Lerp(color29, (state.hpShare - 0.5) * 2)
		else
			v27 = color31:Lerp(color30, state.hpShare * 2)
		end

		bar.gradient.Color = barColors(v27, self.pixelUnit ~= nil)
	end
end

function EnemyViews:heat(p: number, p2: number)
	local heated = self.heated

	if heated[p] == nil then
		self.heatCount = (self.heatCount or 0) + 1

		if self.heatCount > 400 then
			local time = self.time or 0
			local count = 0

			for k, v27 in heated do
				if v27 <= time or not self.views[k] then
					heated[k] = nil
				else
					count += 1
				end
			end

			self.heatCount = count + 1
		end
	end

	heated[p] = math.max(heated[p] or 0, p2)
end

function EnemyViews.charm(p, p2: number, p3: number?)
	p.charmed[p2] = p3
end

function EnemyViews:isCharmed(p: number): boolean
	local v27 = self.charmed[p]
	return v27 ~= nil and (self.time or 0) < v27
end

function EnemyViews:update(p: number, time: number)
	self.time = time

	if self.tierVersion ~= LowEnd.version then
		self.tierVersion = LowEnd.version
		self.barLimit = LowEnd.pick(nil, 12, 6)
	end

	local dying = self.dying

	for i = #dying, 1, -1 do
		local v27 = dying[i]
		local v28

		if v27.boss then
			v28 = self:updateBossDeath(v27, p)
		elseif v27.stage then
			self:updateKillStage(v27, p)
			v28 = false
		else
			v27.timer -= p
			v28 = v27.timer <= 0
		end

		if v28 then
			v27.figure:setScale(1)
			self:getPool(v27.typeId):release(v27.figure)
			dying[i] = dying[#dying]
			dying[#dying] = nil
		elseif v27.toScale then
			local v29 = 1 - v27.timer / v27.duration
			v27.figure:setScale(v27.fromScale + (v27.toScale - v27.fromScale) * v29, v27.atFeet)
		end
	end

	local hash = self.hash
	hash:clear()

	local view = self.matchView.view
	local visibleSize, v27 = view:getVisibleSize()
	local v28 = visibleSize / 2 + 60
	local v29 = v27 / 2 + 60
	local cameraX = view.cameraX
	local cameraY = view.cameraY

	self.frameCount = (self.frameCount or 0) + 1
	local v30 = math.max(1, (math.ceil((self.fireCount or 0) / 30)))
	local v31 = (self.fireCount or 0) <= 24

	local pixelFx = self:pixelFx()
	local fxPoisonAura = pixelFx and pixelFx.sprites:get("fx_poison_aura")

	self.groanTimer = (self.groanTimer or v13[1]) - p
	local v32 = self.groanTimer <= 0

	local tideViews = self.matchView.tideViews
	local maxRadius = 0
	local count = 0
	local count2 = 0
	local count3 = 0
	local v34 = nil

	for k, view2 in self.views do
		local climb = view2.climb

		if climb and climb.untilAt - 0.03 <= time then
			SnapLerp.place(view2, climb.x, climb.y)

			if climb.hangX then
				view2.climbPin = {
					x = climb.x,
					y = climb.y,
					hangX = climb.hangX,
					hangY = climb.hangY,
					untilAt = time + 0.5
				}
			end

			view2.climb = nil
			self.climbing[view2.id] = nil

			if view2.onScreen then
				view2.figure:setVisible(true)
			end
		end

		local v35, v36 = SnapLerp.step(view2, p)

		if view2.holdUntil then
			if self.time < view2.holdUntil then
				v35 = view2.holdX
				v36 = view2.holdY
			else
				view2.holdUntil = nil
			end
		end

		local v37 = v35 - view2.x
		view2.x = v35
		view2.y = v36
		hash:insert(view2, v35, v36)

		if maxRadius < view2.radius then
			maxRadius = view2.radius
		end

		if math.abs(v37) > 0.15 and not view2.faceLock then
			view2.facing = v37 > 0 and 1 or -1
		end

		local v38 = view2.flash > 0

		if v38 then
			view2.flash -= p
		end

		if view2.punch > 0 then
			view2.punch = math.max(0, view2.punch - p)
		end

		if view2.roar > 0 then
			view2.roar = math.max(0, view2.roar - p)
		end

		if view2.lunge > 0 then
			view2.lunge = math.max(0, view2.lunge - p)
		end

		if view2.nudge and view2.nudge > 0 then
			view2.nudge = math.max(0, view2.nudge - p)

			if view2.nudge <= 0 and view2.react == "flinch" then
				view2.react = nil
			end
		end

		if view2.stagger then
			view2.stagger -= p

			if view2.stagger <= 0 then
				self:endReact(view2)
			end
		end

		if view2.bar then
			if view2.trailDelay > 0 then
				view2.trailDelay -= p
			elseif view2.trailShare > view2.hpShare then
				view2.trailShare = math.max(view2.hpShare, view2.trailShare - p * 1.8)
			end

			view2.barPunch = math.max(0, view2.barPunch - p)
		end

		local v39 = view2.radius * 3
		local onScreen

		if math.abs(v35 - cameraX) <= v28 + v39 then
			onScreen = math.abs(v36 - cameraY) <= v29 + v39
		else
			onScreen = false
		end

		if view2.hideUntil then
			if self.time < view2.hideUntil then
				onScreen = false
			else
				view2.hideUntil = nil
			end
		end

		if onScreen ~= view2.onScreen then
			view2.onScreen = onScreen
			self:setShown(view2, onScreen)
		end

		if view2.shieldRing then
			self:updateElite(view2, v35, v36, p)
		end

		if not onScreen then
			continue
		end

		if view2.elite and not view2.shieldRing then
			self:updateElite(view2, v35, v36, p)
		end

		if v32 then
			count += 1

			if math.random(count) == 1 then
				v34 = view2
			end
		end

		local figure = view2.figure
		figure:setFacing(view2.facing)
		local v41

		if bit32.band(view2.flags, Frozen) == 0 then
			if view2.perkIceUntil == nil then
				v41 = false
			else
				v41 = self.time < view2.perkIceUntil
			end
		else
			v41 = true
		end

		local tint = nil
		local mix = nil
		local v44

		if view2.roar > 0 then
			v44 = 1 - view2.roar / view2.roarLength
		end

		if v44 and math.floor(v44 * 2 * 2) % 2 == 0 then
			tint = color5
			mix = 0.6
		elseif view2.zapUntil == nil or not (self.time < view2.zapUntil) then
			if v38 then
				tint = color4
				mix = view2.flashMix
			elseif self.charmed[k] and time < self.charmed[k] then
				tint = color12
				mix = math.sin(time * 6 + k) * 0.12 + 0.55
			elseif bit32.band(view2.flags, Snapshot.EnemyFlag.Fuse) == 0 or math.floor(time * 12) % 2 ~= 0 then
				if v41 then
					tint = color7
					mix = 0.6
				elseif view2.poison > 0 and not fxPoisonAura then
					tint = gas
					mix = 0.2 + 0.06 * view2.poison
				elseif bit32.band(view2.flags, Chilled) == 0 then
					if tideViews and tideViews:isSoaked(k) then
						tint = color9
						mix = 0.32
					else
						local v45 = self.heated[k]

						if v45 then
							local v46 = v45 - time

							if v46 > 0 then
								local v47 = math.min(1, v46 / 0.2)

								if bit32.band(view2.flags, Blood) == 0 then
									tint = color10
									mix = v47 * 0.5
								else
									tint = color11
									mix = v47 * 0.6
								end
							else
								self.heated[k] = nil
							end
						end
					end
				else
					tint = color8
					mix = 0.3
				end
			else
				tint = color6
			end
		else
			tint = color35
			mix = 0.75
		end

		figure:setTint(tint, mix)

		if climb and view2.climb and (tint ~= climb.tint or mix ~= climb.mix) then
			climb.tint = tint
			climb.mix = mix
			self.matchView.effects:climbTint(climb.entry, tint, mix)
		end

		if view2.poison > 0 and fxPoisonAura and (view2.aura or self.auraTotal < 40) then
			local sprites = pixelFx.sprites
			local aura = view2.aura

			if not aura then
				self.auraTotal += 1
				local poolFor = pixelFx:poolFor("Enemies", "poisonAura")
				aura = { pool = poolFor, entry = poolFor:acquire(), alpha = -1 }
				aura.entry.glow = aura.entry.glow or Glow.label(aura.entry.holder, 0)
				aura.entry.slot.label.ImageColor3 = Color3.new(1, 1, 1)
				Sprites.reset(aura.entry.slot)
				view2.aura = aura
			end

			local v46 = math.floor(time * Sprites.fps(fxPoisonAura, nil, 8) + view2.wobblePhase) % #fxPoisonAura.frames + 1
			sprites:apply(aura.entry.slot, fxPoisonAura, v46, false, view2.radius > 34 and 2 or 1)
			aura.entry.holder.Position = UDim2.fromScale(sprites:snap(v35), sprites:snap(v36))
			aura.entry.holder.ZIndex = math.floor(v36 / 4) + 100000 + 1

			if not aura.entry.glowOn and Glow.take(aura.entry, "poisoned") then
				local unit = sprites.unit
				Glow.round(aura.entry, view2.radius * 3.4 / unit, color13, 0, -view2.radius * 0.9 / unit)
			end

			local v47 = v14[math.clamp(view2.poison, 1, #v14)]

			if v47 ~= aura.alpha then
				aura.alpha = v47
				aura.entry.slot.label.ImageTransparency = v47
			end
		elseif view2.aura and view2.poison == 0 then
			self:releaseAura(view2)
		end

		local v45

		if pixelFx then
			if view2.poison > 0 then
				v45 = pixelFx.sprites:get("fx_poison_stack" .. math.min(view2.poison, 9))
			else
				v45 = false
			end
		else
			v45 = pixelFx
		end

		if v45 and (view2.badge or self.badgeTotal < 40) then
			local sprites = pixelFx.sprites
			local unit = sprites.unit
			local badge = view2.badge

			if not badge then
				self.badgeTotal += 1
				local poolFor = pixelFx:poolFor("Enemies", "poisonBadge")
				badge = { pool = poolFor, entry = poolFor:acquire(), stacks = 0 }
				badge.entry.slot.label.ImageColor3 = Color3.new(1, 1, 1)
				badge.entry.slot.label.ImageTransparency = 0
				badge.entry.holder.ZIndex = 950001
				Sprites.reset(badge.entry.slot)
				view2.badge = badge
			end

			if badge.stacks ~= view2.poison then
				badge.stacks = view2.poison
				sprites:apply(badge.entry.slot, v45, 1, false, view2.radius > 34 and 2 or 1)
			end

			local v47

			if figure.top then
				v47 = figure:top() + 5
			else
				v47 = view2.radius * 2.05
			end

			local v48 = (not (view2.poison >= Poison.maxStacks) or math.floor(time * 4 * 2) % 2 ~= 0) and 0 or unit
			local v49 = v47 + 2 * unit / 2
			badge.entry.holder.Position = UDim2.fromScale(sprites:snap(v35), sprites:snap(v36 - v49 - 1 * unit) - v48)
		elseif view2.badge and (view2.poison == 0 or not v45) then
			self:releaseBadge(view2)
		end

		if view2.poison > 0 and count2 < 40 then
			count2 += 1
			view2.bubbleTimer -= p

			if view2.bubbleTimer <= 0 then
				view2.bubbleTimer = 0.75 / (view2.poison >= 5 and 3 or view2.poison >= 3 and 2 or 1) * (0.8 + math.random() * 0.4)
				local v46

				if figure.top then
					v46 = figure:top()
				else
					v46 = view2.radius * 1.6
				end

				self.matchView.effects:bubble(
					v35 + (math.random() - 0.5) * view2.radius,
					v36 - v46 * 0.85,
					v2[math.random(#v2)]
				)
			end
		end

		local v46

		if view2.drawPin == nil then
			v46 = false
		else
			v46 = self.time < view2.drawPin.untilAt
		end

		local v47 = v46 and 0 or math.min(1, 20 / view2.radius) * 0.16
		local v48 = not v44 and 0 or math.sin(v44 * 3.141592653589793) * 0.15
		figure:setScale(1 + v47 * view2.punch / 0.1 + v48)
		local recipe = figure.recipe

		local v49 = (not (view2.lunge > 0) or v46) and 0 or math.sin((1 - view2.lunge / 0.22) * 3.141592653589793)

		local v50 = v41 and 0 or math.sin(time * 7 + view2.wobblePhase) * recipe.wobble
		figure:setTilt(recipe.lean * figure.facing + v50 + figure.facing * v49 * 18)
		local v51

		if view2.nudge and view2.nudge > 0 and not v46 then
			if view2.nudgePx then
				v51 = (self.pixelUnit or 2) * math.ceil(view2.nudgePx * view2.nudge / (view2.nudgeTime or 0.1))
			else
				v51 = (self.pixelUnit or 2) * view2.nudge / 0.06
			end
		else
			v51 = 0
		end

		local v52 = nil
		local v53 = nil
		local v54 = 0
		local leap = view2.leap

		if leap then
			local v55 = (self.time - leap.startAt) / leap.time

			if v55 >= 1 then
				view2.leap = nil

				if leap.jumping then
					figure:setAction(view2.def.action)
				end

				self.matchView.effects:dust(v35, v36 + 2, view2.radius * 2.2, color33)
			elseif v55 >= 0 then
				if not leap.jumping and figure.hasAction and figure:hasAction("jump") then
					leap.jumping = true
					figure:setAction("jump")
				end

				v52 = leap.fromX + (v35 - leap.fromX) * v55
				v53 = leap.fromY + (v36 - leap.fromY) * v55
				v54 = leap.height * (1 - v55) + math.sin(v55 * 3.141592653589793) * 22
			end
		end

		local v55 = (view2.lift or 0) + v54
		local hover = view2.def.hover

		if hover then
			v55 += hover * (self.pixelUnit or 20 / 9)

			local v57 = view2.dashFrom ~= nil
				and self.time >= view2.dashFrom
				and self.time < view2.dashUntil
				and figure.hasAction
				and figure:hasAction("dash")
				and "dash"
				or view2.def.action

			if figure.setAction and figure.action ~= v57 then
				figure:setAction(v57)
			end
		end

		local v56 = not hover and 0 or v55

		if figure.setLift then
			figure:setLift(v55)
			v55 = 0
		end

		if not v52 then
			v53 = v36
			v52 = v35
		end

		local drawPin = view2.drawPin

		if drawPin then
			if self.time < drawPin.untilAt then
				v52 = drawPin.x
				v53 = drawPin.y
			else
				view2.drawPin = nil
			end
		end

		figure:setPosition(
			v52 + figure.facing * v49 * view2.radius * 0.5 + (view2.nudgeX or 0) * v51,
			v53 + (view2.nudgeY or 0) * v51 - v55
		)

		figure:setDepth(math.floor((v53 + v56) / 4) + 100000)
		local v57

		if bit32.band(view2.flags, Stunned) == 0 then
			if view2.dizzyUntil == nil then
				v57 = false
			else
				v57 = self.time < view2.dizzyUntil
			end
		else
			v57 = true
		end

		if v57 and not view2.dizzy and self.dizzyTotal < 60 then
			self.dizzyTotal += 1
			view2.dizzy = self.dizzyPool:acquire()
		elseif not v57 and view2.dizzy then
			self.dizzyTotal -= 1
			self.dizzyPool:release(view2.dizzy)
			view2.dizzy = nil
		end

		if view2.dizzy then
			view2.dizzy.Position = UDim2.fromScale(v35, v36 - view2.radius * 2.5)
			view2.dizzy.Rotation = math.sin(time * 6 + view2.wobblePhase) * 14
		end

		local v58 = bit32.band(view2.flags, Burning) ~= 0

		if v58 and not view2.fire and self.fireTotal < 40 then
			self.fireTotal += 1
			view2.fire = self.firePool:acquire()
			view2.fire.scale.Scale = view2.radius / 20

			if Glow.take(view2.fire, "burn") then
				view2.fire.glow.ImageTransparency = view2.fire.glowSpec.alpha
			end
		elseif not v58 and view2.fire then
			self.fireTotal -= 1
			Glow.off(view2.fire)
			self.firePool:release(view2.fire)
			view2.fire = nil
		end

		if view2.fire then
			local fire = view2.fire
			local blue

			if view2.blueBurnUntil == nil then
				blue = false
			else
				blue = time < view2.blueBurnUntil
			end

			if fire.blue ~= blue then
				fire.blue = blue

				if fire.tint then
					fire.tint(blue)
				else
					local v60 = if blue then v3 else Flames.LAYER_COLORS

					for _, tongue in fire.tongues do
						Flames.tint(tongue, v60)
					end

					if fire.glow then
						local glow = fire.glow
						local imageColor

						if blue then
							imageColor = v3[1]
						else
							imageColor = color16
						end

						glow.ImageColor3 = imageColor
					end
				end
			end

			fire.root.Position = UDim2.fromScale(v35, v36)
			fire.root.ZIndex = math.floor(v36 / 4) + 100000 + 1
			count3 += 1

			if (self.frameCount + view2.id) % v30 == 0 then
				for _, tongue in fire.tongues do
					Flames.animate(tongue, time, 1.6)
				end
			end

			fire.emberTimer -= p

			if v31 and fire.emberTimer <= 0 then
				fire.emberTimer = 0.4 * (0.7 + math.random() * 0.6)
				self.matchView.effects:particle({
					x = v35 + (math.random() - 0.5) * view2.radius,
					y = v36 - view2.radius * 1.6,
					vx = (math.random() - 0.5) * 36,
					vy = -70 - math.random() * 50,
					w = 3,
					h = 3,
					color = Flames.COLORS.ember,
					drag = 1.5,
					life = 0.45 + math.random() * 0.3
				})
			end
		end

		local bar = view2.bar

		if not bar then
			continue
		end

		local v59

		if figure.top then
			v59 = figure:top() + 5
		else
			v59 = view2.radius * 2.05
		end

		local pixelUnit = self.pixelUnit

		if pixelUnit then
			bar.root.Position = UDim2.fromScale(
				math.round(v35 / pixelUnit) * pixelUnit,
				math.round((v36 - v59) / pixelUnit) * pixelUnit
			)
		else
			bar.root.Position = UDim2.fromScale(v35, v36 - v59)
		end

		if view2.trailShare ~= view2.shownTrail then
			view2.shownTrail = view2.trailShare
			bar.trail.Size = UDim2.fromScale(view2.trailShare, 1)
		end

		local v60 = view2.barPunch / 0.14

		if not (v60 > 0 or not view2.barSized) then
			continue
		end

		view2.barSized = v60 <= 0

		if pixelUnit then
			bar.root.Size = UDim2.fromScale(
				math.max(2, (math.round(view2.barWidth / pixelUnit))) * pixelUnit,
				2 * pixelUnit
			)
		else
			bar.root.Size = UDim2.fromOffset(view2.barWidth * (1 + 0.14 * v60), 5 * (1 + 0.7 * v60))
		end

		bar.gradient.Enabled = v60 < 0.55
	end

	self.fireCount = count3
	self.maxRadius = maxRadius

	if v32 then
		if v34 then
			self.groanTimer = v13[1] + math.random() * (v13[2] - v13[1])
			local volumeAt = self.matchView:volumeAt(v34.x, v34.y)

			if v6[v34.typeId] then
				Sounds.play("CrawlerChirp", volumeAt * 0.8)
				return
			end

			local v35 = math.clamp(20 / v34.radius, 0.7, 1.15)
			Sounds.play("ZombieGroan", volumeAt * 0.8, v35)
		else
			self.groanTimer = 1
		end
	end
end

function EnemyViews.pushOut(data, p: number, p2: number, p3: number)
	local candidates = data.candidates
	local total = 0
	local total2 = 0

	for i = 1, data.hash:query(p, p2, p3 + (data.maxRadius or maxValue), candidates) do
		local candidate = candidates[i]
		local v27 = p - candidate.x
		local v28 = p2 - candidate.y
		local v29 = p3 + candidate.radius
		local v30 = v27 * v27 + v28 * v28

		if not (v30 < v29 * v29) or not (v30 > 1e-6) or candidate.def.flyerOnlyPush then
			continue
		end

		local v31 = math.sqrt(v30)
		local v32 = v29 - v31
		total += v27 / v31 * v32
		total2 += v28 / v31 * v32
	end

	return total, total2
end

function EnemyViews.countNear(p, p2: number, p3: number, p4: number)
	local candidates = p.candidates
	local count = 0

	for i = 1, p.hash:query(p2, p3, p4, candidates) do
		local candidate = candidates[i]
		local v27 = p2 - candidate.x
		local v28 = p3 - candidate.y

		if v27 * v27 + v28 * v28 <= p4 * p4 then
			count += 1
		end
	end

	return count
end

function EnemyViews:findNear(p: number, p2: number, p3: number, list)
	table.clear(list)
	local candidates = self.candidates
	local count = 0

	for i = 1, self.hash:query(p, p2, p3 + (self.maxRadius or maxValue), candidates) do
		local candidate = candidates[i]
		local v27 = candidate.x - p
		local v28 = candidate.y - p2
		local v29 = p3 + candidate.radius

		if not (v27 * v27 + v28 * v28 <= v29 * v29) or self:isCharmed(candidate.id) then
			continue
		end

		count += 1
		list[count] = candidate
	end

	return count
end

function EnemyViews:findTouching(p: number, p2: number, p3: number, p4)
	local candidates = self.candidates

	for i = 1, self.hash:query(p, p2, p3 + (self.maxRadius or maxValue), candidates) do
		local candidate = candidates[i]

		if p4[candidate] or self:isCharmed(candidate.id) then
			continue
		end

		local v27 = candidate.x - p
		local v28 = candidate.y - p2
		local v29 = p3 + candidate.radius

		if v27 * v27 + v28 * v28 <= v29 * v29 then
			return candidate
		end
	end

	return nil
end

function EnemyViews:findTouchingBody(p: number, p2: number, p3: number, p4: number, p5)
	local v27 = math.max(PixelBody.MAX_UP, p3)
	local v28 = math.max(PixelBody.MAX_DOWN, -p3)
	local candidates = self.candidates

	for i = 1, self.hash:query(p, p2 + (v27 - v28) / 2, (v27 + v28) / 2 + p4 + (self.maxRadius or maxValue), candidates) do
		local candidate = candidates[i]

		if
			not p5[candidate]
			and not self:isCharmed(candidate.id)
			and PixelBody.touches(candidate.x, candidate.y, candidate.radius, candidate.typeId, p, p2, p3, p4)
		then
			return candidate
		end
	end

	return nil
end

function EnemyViews:deathGroan(p, p2: number)
	if not p.onScreen then
		return
	end

	local now = os.clock()

	if now < (self.deathGroanAt or 0) then
		return
	end

	local v27 = {}

	for _, v28 in v15 do
		if Sounds.has(v28) then
			table.insert(v27, v28)
		end
	end

	if #v27 == 0 then
		return
	end

	self.deathGroanAt = now + v16[1] + math.random() * (v16[2] - v16[1])
	local v28 = math.clamp(20 / p.radius, 0.7, 1.15) * (v17[1] + math.random() * (v17[2] - v17[1]))
	Sounds.play(v27[math.random(#v27)], p2, v28)
end

return EnemyViews