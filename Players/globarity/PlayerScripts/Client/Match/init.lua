local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Weekend

if ReplicatedStorage.Shared.Defs:FindFirstChild("Weekend") then
	Weekend = require(ReplicatedStorage.Shared.Defs.Weekend)
else
	Weekend = nil
end

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local isStudio = RunService:IsStudio()

local Achievements = require(ReplicatedStorage.Shared.Defs.Achievements)
local Cards = require(ReplicatedStorage.Shared.Defs.Cards)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Difficulty = require(ReplicatedStorage.Shared.Defs.Difficulty)
local Emotes = require(ReplicatedStorage.Shared.Defs.Emotes)
local Poison = require(ReplicatedStorage.Shared.Defs.Poison)
local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local MapGeometry = require(ReplicatedStorage.Shared.MapGeometry)
local Maps = require(ReplicatedStorage.Shared.Defs.Maps)
local Net = require(ReplicatedStorage.Shared.Net)
local Onboarding = require(ReplicatedStorage.Shared.Defs.Onboarding)
local Waves = require(ReplicatedStorage.Shared.Defs.Waves)
local PixelBodies = require(ReplicatedStorage.Shared.Defs.PixelBodies)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Shop = require(ReplicatedStorage.Shared.Defs.Shop)
local Rescue = require(ReplicatedStorage.Shared.Defs.Rescue)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Ultimates = require(ReplicatedStorage.Shared.Defs.Ultimates)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Store = require(ReplicatedStorage.Shared.Defs.Store)
local Stats = require(ReplicatedStorage.Shared.Stats)

local Create = require(script.Parent.UI.Create)
local HolidayDeco = require(script.Parent.UI.HolidayDeco)
local Kit = require(script.Parent.UI.Kit)
local Effects = require(script.Parent.Effects)
local Gamepad = require(script.Parent.Gamepad)
local Haptics = require(script.Parent.Haptics)
local InputMode = require(script.Parent.InputMode)
local Ground = require(script.Parent.Ground)
local Look = require(script.Parent.Look)
local LowEnd = require(script.Parent.LowEnd)
local Glow = require(script.Parent.Pixel.Glow)
local PixelUi = require(script.Parent.UI.PixelUi)
local Hud = require(script.Parent.UI.Hud)
local TouchTap = require(script.Parent.UI.TouchTap)
local Music = require(script.Parent.Music)
local PixelArt = require(script.Parent.PixelArt)
local PlayerList = require(script.Parent.UI.PlayerList)
local Pool = require(script.Parent.Util.Pool)
local SnapLerp = require(script.Parent.Util.SnapLerp)
local Purchases = require(script.Parent.Purchases)
local Profiler = require(ReplicatedStorage.Shared.Util.Profiler)
local PixelBody = require(ReplicatedStorage.Shared.Util.PixelBody)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local FirstWeekWindow = require(script.Parent.UI.FirstWeekWindow)
local ResultScreen = require(script.Parent.UI.ResultScreen)
local Recoil = require(script.Parent.Pixel.Recoil)
local Juice = require(script.Parent.Pixel.Juice)
local Settings = require(script.Parent.Settings)
local SettingsWindow = require(script.Parent.UI.SettingsWindow)
local Sounds = require(script.Parent.Sounds)
local Style = require(script.Parent.UI.Style)
local Themes = require(script.Parent.Themes)
local TopBar = require(script.Parent.UI.TopBar)
local Wardrobe = require(script.Parent.UI.Wardrobe)
local View = require(script.Parent.View)

local Bullets = require(script.Bullets)
local OtherFx = require(script.OtherFx)
local HoldSkills = require(script.HoldSkills)
local AirStrikeViews = require(script.AirStrikeViews)
local AimAssist = require(script.AimAssist)
local CardPicker = require(script.CardPicker)
local Controls = require(script.Controls)
local Crosshair = require(script.Crosshair)
local DashViews = require(script.DashViews)
local DojoViews = require(script.DojoViews)
local BeamViews = require(script.BeamViews)
local GunLoops = require(script.GunLoops)
local SoloPause = require(script.SoloPause)
local DroneViews = require(script.DroneViews)
local PetSkillViews = require(script.PetSkillViews)
local DropViews = require(script.DropViews)
local DropPodViews = require(script.DropPodViews)
local BurrowViews = require(script.BurrowViews)
local TitanViews = require(script.TitanViews)
local Rescue2 = require(script.Rescue)
local LabViews = require(script.LabViews)
local MechViews = require(script.MechViews)
local RaidViews = require(script.RaidViews)
local TideViews = require(script.TideViews)
local LabGunViews = require(script.LabGunViews)
local BrawlerViews = require(script.BrawlerViews)
local FrostViews = require(script.FrostViews)
local WinterGunViews = require(script.WinterGunViews)
local MechanistViews = require(script.MechanistViews)
local UltViews = require(script.UltViews)
local Storm = require(script.Storm)
local Tutorial = require(script.Tutorial)
local Hints = require(script.Hints)
local ShootHint = require(script.ShootHint)
local EnemyViews = require(script.EnemyViews)
local HazardViews = require(script.HazardViews)
local BossViews = require(script.BossViews)
local ScrapViews = require(script.ScrapViews)
local LocalController = require(script.LocalController)
local MapView = require(script.MapView)
local NecroViews = require(script.NecroViews)
local NinjaViews = require(script.NinjaViews)
local Night = require(script.Night)
local PlayerViews = require(script.PlayerViews)
local RooftopView = require(script.RooftopView)
local ShipView = require(script.ShipView)
local SubwayView = require(script.SubwayView)
local StructureViews = require(script.StructureViews)

local v = {}
v.WAVE_COLOR = Style.color.wave

local function themeColor(p) -- 2 equivalent calls inferred from this helper
	local color = p.color

	if color then
		return (Color3.fromRGB(color[1], color[2], color[3]))
	end

	return v.WAVE_COLOR
end

v.BOSS_COLOR = Style.color.deny
v.CLEAR_COLOR = Style.color.clear
v.WAVE_CLEAR_COLOR = Color3.fromRGB(255, 220, 60)
v.SURVIVED_COLOR = Style.color.clear

v.ALERT_COLOR = Style.color.alert
v.REVIVE_COLOR = Style.color.revive
v.BUY_COLOR = Style.color.buy
v.DENY_COLOR = Style.color.deny
v.BLOOD_MOON_COLOR = Color3.fromRGB(255, 70, 70)
v.UNLOCK_COLOR = Style.color.selected
v.PLACE_DUST = Color3.fromRGB(180, 170, 150)

v.LAST_KILL_FLASH = Color3.new(1, 1, 1)

v.MARKER_COLOR = Color3.new(1, 1, 1)

v.LOCK_TRACER = Color3.fromRGB(255, 120, 110)

v.RAIL_CORE = Color3.fromRGB(255, 252, 236)

v.STORE_COLOR = Style.color.selected
v.REVIVE_RING = Color3.fromRGB(255, 214, 96)

v.HEAL_COLOR = Color3.fromRGB(120, 240, 150)

v.SHIELD_WHITE = Color3.fromRGB(255, 255, 255)

v.CARD_BOUNCE_SPARK = Color3.fromRGB(255, 230, 140)
v.PERK_ARC = Reforge.byId.Shock.color

v.CARD_LINK_COLOR = Color3.fromRGB(255, 150, 60)
v.DRILL_SPARK = Color3.fromRGB(255, 200, 90)
v.TIME_COLOR = Color3.fromRGB(220, 220, 235)

v.WARP_WASH = Color3.fromRGB(150, 150, 160)

v.MASTERY_GOLD = Color3.fromRGB(255, 214, 90)

v.MASTERY_UP_COLOR = Color3.fromRGB(120, 210, 255)

v.HEAL_TINT = Color3.fromRGB(90, 230, 130)

v.FROST_TINT = Color3.fromRGB(150, 222, 255)

v.OUTBREAK_TINT = Poison.colors.gas

v.ICE_COLOR = Color3.fromRGB(170, 230, 255)

local v2 = {
	color = Color3.fromRGB(190, 235, 255),
	edgeColor = Color3.fromRGB(120, 200, 245),
	fill = 0.22,
	edge = 0,
	z = 2,
	ratio = 0.75,
	highlight = Color3.fromRGB(222, 245, 255)
}

local v3 = {
	color = Color3.fromRGB(236, 248, 255),
	edgeColor = Color3.fromRGB(236, 248, 255),
	fill = 0.5,
	edge = 1,
	z = 2,
	ratio = 0.75
}

v.SNOW_GLOW_COLOR = Color3.fromRGB(180, 235, 255)

v.FREEZE_GLOW = Color3.fromRGB(150, 222, 255)

v.MARKER_BLOCKED = Color3.fromRGB(255, 96, 84)

local PlayerFlag = Snapshot.PlayerFlag
local AutoTurret = Gear.AutoTurret
local Drone = Gear.Drone

local v4 = {
	speed = Gear.ShurikenStorm.speed,
	range = Gear.ShurikenStorm.range,
	pierce = 0,
	bulletRadius = Gear.ShurikenStorm.bulletRadius,
	knockback = 0,
	projectile = { icon = "stormStar", size = 26, spin = 1080 },
	trail = "none",
	casing = false,
	color = Color3.fromRGB(236, 240, 248),
	sparkColor = Color3.fromRGB(255, 170, 200)
}

local v5 = {
	speed = Drone.bulletSpeed,
	range = Drone.range * 1.25 + 40,
	pierce = 0,
	bulletRadius = Drone.bulletRadius,
	color = Drone.color,
	machine = true
}

local v6 = {
	speed = 2600,
	range = 2000,
	pierce = 0,
	bulletRadius = 4,
	slot = 3,
	casing = false,
	color = v.LOCK_TRACER
}

local v7 = { pierce = 0, ding = false }
local clone = table.clone(v6)
clone.bulletSprite = "fx_bullet_hail"

v.WALL_SLAM_DUST = Color3.fromRGB(206, 190, 160)

v.OVERLOAD_COLOR = Color3.fromRGB(120, 200, 255)

v.FOLLOW_RING_COLOR = Color3.fromRGB(44, 232, 245)

local v8 = {
	color = Color3.fromRGB(70, 140, 255),
	edgeColor = v.FOLLOW_RING_COLOR,
	fill = 0.84,
	edge = 0.3,
	z = 1
}

local v9 = {
	speed = AutoTurret.bulletSpeed,
	range = GearLevels.at("AutoTurret", GearLevels.maxLevel).range + 40,
	pierce = AutoTurret.pierce,
	bulletRadius = AutoTurret.bulletRadius,
	color = AutoTurret.color,
	machine = true
}

local clone2 = table.clone(v9)
clone2.range = (Ultimates.of("Sentinel").gunRange or 420) + 40

local clone3 = table.clone(v9)
clone3.range = (Ultimates.of("Survivor").fireRange or 500) + 60
clone3.bulletScale = 2
clone3.machineSprite = "fx_ult_sentry_bullet"
local clone4 = table.clone(v9)
clone4.machine = nil
clone4.bulletSprite = "fx_bullet_pierce"
clone4.pierce = (AutoTurret.pierce or 0) + 1

local v10 = { [Enum.KeyCode.C] = "Health", [Enum.KeyCode.V] = "Gun" }

local z = Enum.KeyCode.Z
local x = Enum.KeyCode.X
local t = Enum.KeyCode.T

local set = { [Enum.KeyCode.LeftShift] = true, [Enum.KeyCode.RightShift] = true }

local v11 = { Mech = true, Leap = true, Cuts = true, Decoy = true }

local v12 = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.KeypadOne] = 1,
	[Enum.KeyCode.KeypadTwo] = 2,
	[Enum.KeyCode.KeypadThree] = 3,
	[Enum.KeyCode.KeypadFour] = 4,
	[Enum.KeyCode.KeypadFive] = 5,
	[Enum.KeyCode.KeypadSix] = 6,
	[Enum.KeyCode.KeypadSeven] = 7,
	[Enum.KeyCode.KeypadEight] = 8
}

local v13 = { [Enum.KeyCode.Q] = 1, [Enum.KeyCode.E] = 2, [Enum.KeyCode.R] = 3 }

local pad = InputMode.PAD
local v14 = { [pad.nextGun] = "Gun", [pad.health] = "Health" }
local v15 = { [pad.gear[1]] = 1, [pad.gear[2]] = 2, [pad.gear[3]] = 3 }
local v16 = { [Enum.KeyCode.ButtonL1] = -1, [Enum.KeyCode.ButtonR1] = 1 }

local v17 = {
	[Enum.KeyCode.A] = -1,
	[Enum.KeyCode.Left] = -1,
	[Enum.KeyCode.D] = 1,
	[Enum.KeyCode.Right] = 1
}

local function pierceOf(p)
	local total = 0

	for _, v18 in p.modifiers or {} do
		if v18.stat == "pierce" then
			total += v18.add or 0
		end
	end

	return total
end

local function findMap(map: string) -- 1 equivalent call inferred from this helper
	for _, map2 in Maps do
		if map2.id == map then
			return map2
		end
	end

	return Maps[1]
end

local function clampCamera(value: number, p: number, p2: number, p3: number, p4: number) -- 2 equivalent calls inferred from this helper
	local v18 = p - p4 + p3 / 2
	local v19 = p2 + p4 - p3 / 2

	if v19 < v18 then
		return (p + p2) / 2
	end

	return (math.clamp(value, v18, v19))
end

local Match = {}
Match.__index = Match

function Match.new(data, handlers)
	local object = setmetatable({}, Match)
	object.handlers = handlers
	object.spectateSlot = nil
	local x2 = data.x
	local y = data.y
	object.focusX = x2
	object.focusY = y
	object.map = findMap(data.map) -- inferred equivalent call

	if data.tutorial then
		object.map = Onboarding.bootCampMap(object.map)
	end

	object.slot = data.slot
	object.otherFx = OtherFx.new(data.slot)
	object.thumbs = tonumber(data.thumbs) or 0
	object.loadout = data.loadout
	object.levels = data.levels
	object.class = not Classes[data.class] and "Survivor" or data.class

	object.masteryPicks = data.mastery and data.mastery.picks
	object.campLevel = data.mastery and data.mastery.camp or 0

	object.petEquip = data.pet
	object.dashCooldown = Pets.dashCooldown(
		Player.dash.cooldown,
		Mastery.campBonus(object.campLevel, "Dash"),
		object.petEquip
	)

	object.comboWindow = Shop.comboWindow + (data.comboExtra or Mastery.campBonus(object.campLevel, "Combo"))

	for _, gear in Classes[object.class].gears do
		if Gear[gear] and Gear[gear].kind == "Outbreak" then
			object.outbreakRadius = Gear[gear].radius
		end
	end

	object.difficulty = Difficulty.get(data.difficulty)
	object.geometry = MapGeometry.new(object.map)
	object.shotBox = { minX = 0, minY = 0, maxX = 0, maxY = 0 }
	object.request = Net.get("Request")
	object.connections = {}
	object.time = 0
	object.over = false
	object.fast = false

	object.me = {
		downed = false,
		gun = object.loadout[1],
		diamonds = 0,
		healthLevel = 0,
		powerLevel = 0,
		hp = 0,
		maxHp = 1,
		sheltered = false
	}

	object.bossCount = 0
	object.shakeAmount = 0
	object.lastRequest = {}
	object.gearTimers = {}
	object.gearCharges = {}
	object.combo = 0
	object.myKills = 0
	object.goldShots = {}
	object.recentKills = {}
	object.locks = {}
	object.paints = {}
	object.paintCount = 0
	object.buffStats = {}
	object.followRings = {}
	object.followFx = {}
	object.fields = {}
	object.launches = {}
	object.launchLength = {}
	object.launchCount = 0
	object.overheals = {}
	object.railMarks = {}
	object.lastBigHit = -1e999

	object.storeState = { revives = 0, free = 0, boosts = 0 }
	object.serverBoosts = 0
	object.boostReadyAt = 0
	object.dashReadyAt = 0
	object.dashHoldUntil = 0
	object.lastStand = false

	object.lookAfter = data.lookAfter == true
	object.lookAfterAt = nil
	object.lookAfterShown = false
	object.lookWardrobe = nil
	object.lookWardrobeOpen = false

	object.lookBefore = data.lookBefore == true
	object.dressing = false
	object.dressShift = 0
	object.dressTarget = 0
	object.dressMeasureAt = nil

	local v18 = object.map.theme

	if object.difficulty.night and Themes[v18 .. "Night"] then
		v18 ..= "Night"
	end

	local theme = Themes[v18]

	object.view = View.new(PixelArt.forMap(object.map.id) and { vignette = 1 } or nil)
	object.view:setBackgroundColor(theme.background)

	if PixelArt.forMap(object.map.id) then
		local Pixel = require(script.Parent.Pixel)
		object.pixel = Pixel.new(object)
	end

	object.parallax = theme.parallax or 0
	object.groundDrift = theme.drift
	local parent = object.view.layers.Ground

	if object.parallax > 0 or object.groundDrift then
		object.farGround = Create("Frame", {
			Name = "Far",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 1,
			Parent = parent
		})

		parent = object.farGround
	end

	object.ground = Ground.new(parent, theme)

	local mapView = object.pixel and object.pixel:mapView()

	if not mapView then
		if object.map.view == "Ships" then
			mapView = ShipView.new(object)
		elseif object.map.view == "Subway" then
			mapView = SubwayView.new(object)
		elseif object.map.tiles then
			mapView = RooftopView.new(object)
		else
			mapView = MapView.new(object)
		end
	end

	object.mapView = mapView

	object.effects = Effects.new(object)
	object.lockReticles = Pool.new(function()
		return Kit.icon("lockReticle", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(28, 28),
			ZIndex = 900001,
			Parent = object.view.layers.Text
		})
	end)

	object.enemies = EnemyViews.new(object)
	object.necro = NecroViews.new(object)
	object.players = PlayerViews.new(object)
	object.drones = DroneViews.new(object)
	object.useReady = {}
	object.queuedUses = {}
	object.tilePending = {}
	object.serverTime = 0
	object.serverTimeAt = 0

	object.paused = false
	object.cardWindow = nil
	object.cardStats = Stats.new(Player.baseStats)
	object.cardStats:setSource("pet", Pets.modifiers(object.petEquip))
	object.cardLevels = {}
	object.builds = {}
	object.rangeScales = {}
	object.perks = {}
	object.warpStart = 0
	object.warpUntil = 0
	object.warpScaleValue = 1
	object.warpLag = 0
	object.warpMusic = false
	object.bounceChain = 0
	object.bounceAt = -1e999
	object.cardPops = {}
	object.comboHold = false
	object.overdriveOn = false
	object.fireHops = {}
	object.warpWash = nil
	object.structures = StructureViews.new(object)
	object.bullets = Bullets.new(object)
	object.dojo = DojoViews.new(object)
	object.beams = BeamViews.new(object)
	object.gunLoops = GunLoops.new()
	object.soloPause = SoloPause.new(object, data.pause)
	object.ninja = NinjaViews.new(object)
	object.titan = TitanViews.new(object)
	object.dashViews = DashViews.new(object)
	object.hazards = HazardViews.new(object)
	object.bossViews = BossViews.new(object)
	object.scrapViews = ScrapViews.new(object)
	object.dropViews = DropViews.new(object)
	object.dropPods = DropPodViews.new(object)
	object.dropPods:restore(data.pods)
	object.burrows = BurrowViews.new(object)
	object.burrows:restore(data.burrows)
	object:restoreCharm(data.charm)
	object.petSkillViews = PetSkillViews.new(object)
	object.airStrikes = AirStrikeViews.new(object)
	object.cardPicker = CardPicker.new(object)

	for _, v19 in data.drops or {} do
		object.dropViews:spawn(v19, object.time)
	end

	object.controls = Controls.new(object.view.hudGui, object.connections)
	function object.controls.onDash()
		object:dash()
	end
	object.crosshair = Crosshair.new()
	object.localPlayer = LocalController.new(object, data.x, data.y)
	object.placeMarker = object:createPlaceMarker()
	object.playerList = PlayerList.new(object.connections)

	local set2 = {}
	local function tapLog(p: string, value: string?, p2: string)
		local formatted = `{p}:{value or "?"}`

		if not (set2[formatted] or object.destroyed) then
			set2[formatted] = true
			object:sendRequest("GuideLog", `Tap{p}:{value or "?"}:{p2}`)
		end
	end
	TouchTap.setOnFill(function(value, p)
		local formatted = `Fill:{value or "?"}`

		if not (set2[formatted] or object.destroyed) then
			set2[formatted] = true
			object:sendRequest("GuideLog", `TapFill:{value or "?"}:{p}`)
		end
	end)
	TouchTap.setOnSkip(function(value, p)
		local formatted = `Skip:{value or "?"}`

		if not (set2[formatted] or object.destroyed) then
			set2[formatted] = true
			object:sendRequest("GuideLog", `TapSkip:{value or "?"}:{p}`)
		end
	end)
	object.hud = Hud.new(object, {
		buyHealth = function()
			object:buy("Health")
		end,
		buyGun = function()
			object:buy("Gun")
		end,
		useBoost = function()
			object:useBoost()
		end,
		place = function(p: number)
			if object.holdSkills and object.holdSkills:swallowTap(p) then
				return
			end

			object:useGear(p)
		end,
		skipWave = function()
			if not object.over then
				object.request:FireServer("SkipWave")
			end
		end,
		spectate = function(p: number)
			object:cycleSpectate(p)
		end,
		bunker = function()
			object:toggleBunker()
		end,
		leave = function()
			if not object.over then
				object:leaveMatch()
			end
		end,
		revive = function()
			object:revive()
		end,
		buyDiamonds = function()
			Purchases.prompt("DiamondCrate", "MatchPlus")
		end,
		dash = function()
			object:dash()
		end,
		toggleAutoFire = function()
			object:toggleAutoFire()
		end,
		ult = function()
			object:useUlt(true)
		end
	})

	object.holdSkills = HoldSkills.new(object, v13, v15)

	table.insert(object.connections, Purchases.onPrice(function(p: string)
		if p == "Revive" then
			object:refreshReviveOffer()
		end
	end))

	Purchases.loadPrices()
	object:refreshReviveOffer()
	object.controls:createFireButton(object.hud.root)
	object.controls:createDashButton(object.hud.root)
	local night

	if object.difficulty.night then
		night = Night.new(object, theme.night)
	elseif object.map.storm or object.map.dark then
		night = Night.new(object, object.map.storm or object.map.dark)
	end

	object.night = night
	local stormNight

	if object.map.storm and object.night then
		stormNight = Storm.new(object, object.night, object.map.storm)
	end

	object.stormNight = stormNight
	object.hud:setDifficulty(object.difficulty)
	object:setRespawnWait(data.respawnWait)
	object.hud.firstDelay = data.firstDelay
	local tutorial

	if data.tutorial then
		tutorial = Tutorial.new(object)
	end

	object.tutorial = tutorial
	local rescue

	if data.rescue or data.trial then
		rescue = Rescue2.new(object, data.trial)
	end

	object.rescue = rescue
	object.trialMode = data.trial ~= nil
	local raidViews

	if data.raid then
		local v19

		if data.raid.engine == "Lab" then
			v19 = LabViews
		else
			v19 = RaidViews
		end

		raidViews = v19.new(object, data.raid)
	end

	object.raidViews = raidViews

	local v19 = Weekend and Weekend.active(workspace:GetServerTimeNow())
	local v20

	if v19 == nil or data.tutorial or data.rescue or data.trial or v19.kind == "RaidMedals" and not data.raid then
		v20 = nil
	elseif typeof(v19.banner) == "string" then
		v20 = v19.banner
	elseif v19.kind == "SeasonXp" then
		v20 = "2x SEASON XP WEEKEND!"
	elseif v19.kind == "MasteryXp" then
		v20 = "2x MASTERY XP WEEKEND!"
	elseif v19.kind == "RaidMedals" and data.raid then
		v20 = "2x RAID MEDALS WEEKEND!"
	else
		v20 = nil
	end

	if v20 then
		object:queueLateBanner(function()
			object.hud:showBanner(v20, Color3.fromRGB(255, 214, 92), 4)
			object.hud:toast(
				v19.kind == "SeasonXp" and "Every match gives double Season XP this weekend!" or v19.kind == "MasteryXp" and "Every match gives double Mastery XP this weekend!" or "Raids give double Medals this weekend!",
				Color3.fromRGB(255, 214, 92)
			)

			Sounds.play("LevelUp", 0.7)
			Haptics.play("notify", 0.6)
		end)
	end

	if data.raid and typeof(data.raid.boss) == "string" then
		LowEnd.setScene("Raid:" .. data.raid.boss)
	end

	object.tideViews = TideViews.new(object)
	object.labGunViews = LabGunViews.new(object)
	object.brawlerViews = BrawlerViews.new(object)
	object.frostViews = FrostViews.new(object)
	object.winterGuns = WinterGunViews.new(object)
	object.mechanistViews = MechanistViews.new(object)
	object.ultViews = UltViews.new(object)
	object:setUltStart(data.ult)
	object.grabbedMe = false
	local shootHint

	if data.rescue and not data.trial then
		shootHint = ShootHint.new(object)
	elseif data.firstRun then
		shootHint = ShootHint.new(object, data.firstRun)
	end

	object.shootHint = shootHint
	local vNudge

	if typeof(data.vNudge) == "number" then
		vNudge = data.vNudge
	end

	local vNudgeTouchOnly

	if vNudge == nil then
		vNudgeTouchOnly = false
	else
		vNudgeTouchOnly = Onboarding.vNudgeMatches < vNudge
	end

	local vNudge2 = vNudge ~= nil and (not vNudgeTouchOnly or Kit.isTouch()) or data.vNudge == "R"
	local v21 = (data.hints or data.boostTip or data.guided or vNudge2) and {
		full = data.hints == true or data.guided == true,
		boostTip = data.boostTip == true,
		guided = data.guided == true,
		rescue = data.rescue == true,
		vNudge = vNudge2,
		vNudgeTouchOnly = vNudgeTouchOnly
	} or nil

	object.lobbyOnly = data.lobbyOnly == true

	object.guidedRun = data.guided == true
	object.hud:setAutoFireShown(object:autoFireAllowed())

	object.prevBest = typeof(data.best) ~= "number" and 0 or data.best
	object.newBestShown = false
	local deferredHints

	if object.lookBefore then
		deferredHints = v21
	end

	object.deferredHints = deferredHints
	local hints

	if v21 and not object.lookBefore then
		hints = Hints.new(object, v21)
	end

	object.hints = hints

	object.results = ResultScreen.new(object, {
		onLobby = handlers.onLobby,
		onReady = handlers.onReady,
		onRevive = function()
			object:revive()
		end
	})

	object.settingsWindow = SettingsWindow.new(object.view.menuGui, object, {
		backToCamp = function()
			if not object.over then
				object:leaveMatch()
			end
		end,
		canLeave = function()
			return object:canLeave()
		end,
		squad = function(): boolean
			local count = 0

			for _ in object.players.views do
				count += 1
			end

			return count > 1
		end
	})

	TopBar.bind(object, {
		settings = function()
			object:toggleSettings()
		end,
		leave = function()
			object.controls:release()
			object.settingsWindow:askBackToCamp(true)
		end,
		pause = function()
			object.soloPause:toggle()
		end
	})

	object.leaveShown = false

	local sounds = {}

	for _, v22 in object.loadout or {} do
		local item = Guns.list[v22]

		if item and item.sound then
			table.insert(sounds, item.sound)
		end
	end

	local preload = Sounds.preload
	local raid

	if data.raid then
		raid = data.raid.boss
	end

	preload({
		raid = raid,
		classes = { object.class },
		sounds = sounds
	})

	GunLoops.warm(sounds)
	Music.play(object.map.music or "BattleMusic")
	Music.preload({ object.map.bossMusic, "VictorySting" })
	Music.warm({ object.map.bossMusic, object.map.escapeMusic })

	object.profiler = Profiler.new(script.Parent)

	for k, v22 in {
		me = object.localPlayer,
		map = object.mapView,
		enemies = object.enemies,
		necro = object.necro,
		players = object.players,
		structures = object.structures,
		bullets = object.bullets,
		hazards = object.hazards,
		titan = object.titan,
		effects = object.effects,
		hud = object.hud,
		dash = object.dashViews,
		drones = object.drones,
		dojo = object.dojo,
		ninja = object.ninja,
		drops = object.dropViews,
		pixel = object.pixel,
		night = object.night,
		crosshair = object.crosshair,
		results = object.results,
		hints = object.hints
	} do
		object.profiler:wrap(k, v22, "update")
	end

	object.profiler:wrap("locks", object, "updateLocks")
	object.profiler:wrap("ground", object.ground, "update")
	object.profiler:wrap("snapshot", object, "onSnapshot")
	object.profiler:wrap("camera", object, "updateCamera")
	object.profiler:wrap("placeMarker", object, "updatePlaceMarker")

	table.insert(object.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.P and not (gameProcessed or SoloPause.keyBlocked()) then
			object.soloPause:toggle()
			return
		end

		if gameProcessed or object.dressing or object.paused then
			return
		end

		local v22 = v17[input.KeyCode]

		if v22 and object.me.downed and not object.over then
			object:cycleSpectate(v22)
			return
		end

		local v23 = v10[input.KeyCode]

		if v23 then
			object:buy(v23)
		end

		local v24 = v13[input.KeyCode]

		if v24 then
			object:useGear(v24)
		end

		if input.KeyCode == Enum.KeyCode.F then
			object:toggleBunker()
		elseif input.KeyCode == z then
			object:useBoost()
		elseif input.KeyCode == t then
			object:useUlt()
		elseif input.KeyCode == x then
			object:toggleAutoFire()
		elseif set[input.KeyCode] then
			object:dash()
		elseif v12[input.KeyCode] then
			object:emote(v12[input.KeyCode])
		end
	end))

	local disconnect = InputMode.onPress(function(p, flag: boolean, flag2: boolean)
		if flag and not flag2 then
			object:onPadPress(p)
		end
	end)
	table.insert(object.connections, { Disconnect = disconnect })

	if object.pixel then
		object.pixel:install()
	end

	if object.lookBefore then
		object:openLookAfter()
	end

	object:setWaveTheme(data.theme)

	for _, v22 in typeof(data.elites) ~= "table" and {} or data.elites do
		if not (typeof(v22) == "table" and typeof(v22.id) == "number" and typeof(v22.affix) == "string") then
			continue
		end

		object.enemies:setElite(v22.id, v22.affix)
	end

	local cards = data.cards

	if typeof(cards) == "table" then
		object:setCardBuilds(cards.builds)

		if typeof(cards.window) == "table" then
			object:openCardWindow(cards.window)
		end
	end

	object.request:FireServer("MatchShown")
	object:updateCamera()
	return object
end

function Match:onPadPress(p)
	if self.soloPause.frozen then
		if p == pad.players then
			self.soloPause:resume()
		elseif p == pad.settings then
			self:toggleSettings()
		end
	else
		if self.over or self.dressing or self.paused then
			return
		end

		if self.me.downed then
			local v18 = v16[p]

			if v18 then
				self:cycleSpectate(v18)
			end
		elseif p == pad.players then
			if self:inTraining() then
				self.tutorial:skipFromPad()
			elseif self.soloPause:usable() then
				self.soloPause:toggle()
			else
				self.playerList:toggle()
			end
		else
			if Gamepad.isFocused() then
				return
			end

			local v18 = v14[p]

			if v18 then
				self:buy(v18)
				return
			end

			local v19 = v15[p]

			if v19 then
				self:useGear(v19)
			elseif p == pad.bunker then
				self:toggleBunker()
			elseif p == pad.dash then
				self:dash()
			elseif p == pad.boost then
				self:useBoost()
			elseif p == pad.ult then
				self:useUlt()
			elseif p == pad.autoFire then
				self:toggleAutoFire()
			elseif p == pad.skip and not self:inTraining() then
				self.request:FireServer("SkipWave")
			elseif p == pad.settings then
				self:toggleSettings()
			end
		end
	end
end

function Match:sendRequest(p: string, p2, p3: string?)
	if self.over or self.me.downed or self.paused then
		return
	end

	local v18 = p3 or `{p}:{p2}`
	local now = os.clock()

	if now - (self.lastRequest[v18] or 0) < 0.15 then
		return
	end

	self.lastRequest[v18] = now
	self.request:FireServer(p, p2)
end

function Match:emoteLocked(p): boolean
	return p.thumbs ~= nil and self.thumbs < p.thumbs
end

function Match:emote(p: number)
	local item = Emotes.list[p]

	if not item or self.me.downed or self.over or self.paused or self:emoteLocked(item) then
		return
	end

	local now = os.clock()

	if now - (self.emoteAt or -1e999) < Emotes.gap then
		return
	end

	self.emoteAt = now
	self.players:playEmote(self.slot, item.id)
	self.request:FireServer("Emote", item.id)
end

function Match:autoFireAllowed(): boolean
	return self.rescue == nil and not (self.guidedRun or self:inTraining())
end

function Match:inTraining(): boolean
	return self.tutorial ~= nil and not self.tutorial.released
end

function Match:pressTile(p, price: number?)
	self.tilePending[p] = { at = os.clock(), price = price }
	self.hud:pressTile(p)
end

function Match:tileResult(p, flag: boolean, p2: number?)
	self.tilePending[p] = nil
	self.hud:tileResult(p, flag, p2)
end

function Match:serverTileResult(p, flag: boolean)
	local v18 = self.tilePending[p]

	if v18 and os.clock() - v18.at <= 2 then
		local v19

		if flag then
			v19 = v18.price
		end

		self:tileResult(p, flag, v19)
	end
end

function Match:denyShort(p)
	Sounds.play("Denied")
	self.hud:toast("Not enough diamonds", v.DENY_COLOR)
	self:tileResult(p, false)
end

function Match:buyPrice(p: string)
	local me = self.me

	if p == "Health" then
		if me.healthLevel < Shop.maxHealthLevel then
			return (Shop.healthPrice(me.healthLevel))
		end

		return nil
	else
		local index = table.find(self.loadout, me.gun) or 1

		if self.loadout[index + 1] then
			return Guns.slots[index + 1].price
		end

		if (me.powerLevel or 0) < Shop.gunPowerMax then
			return (Shop.gunPowerPrice(me.powerLevel or 0))
		end

		return nil
	end
end

function Match:buy(p: string)
	if self.paused then
		return
	end

	local buyPrice = self:buyPrice(p)
	self:pressTile(p, buyPrice)

	if self.jailedAt or self.boardedAt then
		self:tileResult(p, false)
	elseif self.tutorial and self.tutorial:blocks(p) then
		self:tileResult(p, false)
	elseif buyPrice and self.me.diamonds < buyPrice and not self.me.downed then
		self:denyShort(p)
	else
		self:sendRequest("Buy", p)
	end
end

function Match:useBoost()
	local storeState = self.storeState
	local now = os.clock()

	if self.over or self.paused or self:inTraining() or storeState.boosts <= 0 then
		return
	end

	self:pressTile("Boost")

	if now < self.boostReadyAt then
		Sounds.play("Denied")
		self:tileResult("Boost", false)
	elseif self.me.downed or self.lastStand then
		Sounds.play("Denied")
		self.hud:toast("You can't use a boost while down", v.DENY_COLOR)
		self.boostReadyAt = now + Store.boostGap
		self:tileResult("Boost", false)
	else
		self.boostReadyAt = now + Store.boostGap
		self.hud:noteBoostUse()
		storeState.boosts -= 1
		self.hud:setBoosts(storeState.boosts)

		if self.hints then
			self.hints.boostUsed = true
		end

		self.request:FireServer("UseBoost")
	end
end

function Match:canDash()
	local localPlayer = self.localPlayer
	local v18 = not (self.over or self.paused or self.lastStand or self.me.downed or self.me.sheltered)

	if not v18 then
		return v18
	end

	if self.shelterExpect == nil then
		v18 = not self.titan:hasMech(self.slot) or self.titan:isPiloting(self.slot)

		if v18 then
			if localPlayer.leap == nil then
				v18 = (not localPlayer:isDashing() or self.grabbedMe)
					and not (self.ninja:isCutting(self.slot) or self.jailedAt or self.boardedAt)

				if v18 then
					if self.time - localPlayer.settledAt >= 0.3 and self.time >= self.dashHoldUntil then
						return not Gamepad.isFocused()
					end

					return false
				end
			else
				return false
			end
		end
	else
		return false
	end

	return v18
end

function Match:dash()
	if not self:canDash() or self.time < self.dashReadyAt then
		return
	end

	local localPlayer = self.localPlayer
	local move, v18 = self.controls:getMove()
	local v19 = math.sqrt(move * move + v18 * v18)
	local dx, dy

	if v19 < 0.001 then
		dx = math.cos(localPlayer.aim)
		dy = math.sin(localPlayer.aim)
	else
		dx = move / v19
		dy = v18 / v19
	end

	local v20 = self.titan:isPiloting(self.slot)

	if v20 then
		local gearDefFor = self:gearDefFor(self.slot, "TitanMech")
		local mechCharge = gearDefFor and gearDefFor.mastery and gearDefFor.mastery.mechCharge

		if mechCharge then
			v20 = mechCharge.dash
		end
	end

	self.grabbedMe = false
	local v21, v22, v23, v24 = localPlayer:startDash(dx, dy, v20)
	self.dashReadyAt = self.time + self.dashCooldown
	self.request:FireServer("Dash", { x = v21, y = v22, dx = dx, dy = dy })
	self.dashViews:play(self.slot, v21, v22, v23, v24, true)

	if self.hints then
		self.hints.dashed = true
	end
end

local function ultLockText(p) -- 2 equivalent calls inferred from this helper
	local need = p.need or Ultimates.unlockLevel
	local level = p.level

	if typeof(level) == "number" and level >= 1 then
		return `Lv {level}/{need}`
	end

	return `Lv {need}`
end

function Match:setUltStart(ult)
	local ult2 = self.hud.ult

	if typeof(ult) ~= "table" then
		ult = nil
	end

	self.ult = ult

	if not ult2 then
		return
	end

	local ult3 = self.ult

	if not ult3 then
		ult2:setVisible(false)
		return
	end

	ult2:setIcon(ult3.class)
	ult2:setVisible(true)
	ult2:setState(ult3.unlocked and "ready" or "locked", ultLockText(ult3)) -- inferred equivalent call
	ult2:setValue(ult3.value or 0)
end

function Match:setUltCharge(data)
	local ult2 = self.ult

	if not ult2 then
		ult2 = { class = data.class, need = Ultimates.unlockLevel }
		self.ult = ult2
	end

	ult2.value = tonumber(data.value) or 0
	ult2.unlocked = data.locked ~= true

	if typeof(data.level) == "number" then
		ult2.level = data.level
	end

	if typeof(data.class) == "string" then
		ult2.class = data.class
	end

	local ult = self.hud.ult

	if ult then
		ult:setIcon(ult2.class)
		ult:setVisible(true)
		self.ultState = nil
		local v18 = self.ultQueuedUntil ~= nil and os.clock() < self.ultQueuedUntil
		ult:setState(ult2.unlocked and (v18 and "queued" or "ready") or "locked", ultLockText(ult2)) -- inferred equivalent call
		ult:setValue(ult2.value)
	end
end

function Match:ultBlocked()
	local me = self.me
	return me.downed
		or me.sheltered
		or self.over
		or self.paused
		or self.jailedAt ~= nil
		or self.boardedAt ~= nil
		or self.localPlayer and self.localPlayer.leap ~= nil
end

function Match:updateUltState()
	local ult = self.ult
	local ult2 = self.hud.ult

	if not (ult and ult2 and ult.unlocked) then
		return
	end

	local ultState = self.ultQueuedUntil ~= nil and os.clock() < self.ultQueuedUntil and "queued"
		or self:ultBlocked() and "blocked"
		or "ready"

	if ultState ~= self.ultState then
		self.ultState = ultState
		ult2:setState(ultState)
	end
end

function Match:toggleAutoFire()
	if not self:autoFireAllowed() then
		return
	end

	local v18 = Settings.get("autoFire") < 0.5
	Settings.set("autoFire", v18 and 1 or 0)
	Sounds.play("UIClick")
end

function Match:useUlt(flag: boolean?)
	local ult = self.ult
	local ult2 = self.hud.ult

	if not (ult and ult2) then
		return
	end

	if ult.unlocked and not ((ult.value or 0) < Ultimates.max or self:ultBlocked()) then
		local localPlayer = self.localPlayer
		local v18

		if InputMode.isGamepad() then
			v18 = InputMode.screenStick(Enum.KeyCode.Thumbstick2)
		else
			v18 = Vector2.zero
		end

		local v19, v20

		if v18.Magnitude > 0.35 then
			v19 = localPlayer.x + v18.Unit.X * 300
			v20 = localPlayer.y + v18.Unit.Y * 300
		elseif flag or self.controls:isAssisted() or InputMode.isGamepad() then
			v19, v20 = AimAssist.cluster(self, localPlayer.x, localPlayer.y, 500, 150)

			if not v19 then
				v19 = localPlayer.x + math.cos(localPlayer.aim) * 250
				v20 = localPlayer.y + math.sin(localPlayer.aim) * 250
			end
		else
			local mouseLocation = UserInputService:GetMouseLocation()
			v19, v20 = self.view:screenToWorld(mouseLocation.X, mouseLocation.Y)
		end

		self:sendRequest("Ult", { x = v19, y = v20 }, "Ult")
	else
		ult2:pressFx(false)
		Sounds.play("Denied")

		if not ult.unlocked and os.clock() - (self.ultLockToastAt or -1e999) >= 4 then
			self.ultLockToastAt = os.clock()
			local class = Classes[ult.class]
			self.hud:toast(
				`{not class and "This class" or class.name} Mastery Lv {ult.need or Ultimates.unlockLevel} unlocks your Ultimate (now Lv {math.max(ult.level or 1, 1)})`,
				v.UNLOCK_COLOR
			)
		end
	end
end

function Match:toggleBunker()
	local me = self.me
	local localPlayer = self.localPlayer
	local now = os.clock()

	if self.over or self.paused or me.downed or now - (self.lastRequest.Bunker or 0) < 0.15 then
		return
	end

	if me.sheltered then
		local nearestBunker = self.structures:nearestBunker(localPlayer.x, localPlayer.y, 76)

		if nearestBunker then
			local radius = localPlayer.radius
			localPlayer:setPosition(self.geometry:resolvePlayer(
				nearestBunker.x,
				nearestBunker.y + nearestBunker.def.size / 2 + radius + 4,
				radius
			))
		end

		me.sheltered = false
		local shelterExpectUntil = now + 0.8
		self.shelterExpect = false
		self.shelterExpectUntil = shelterExpectUntil
	else
		if not self.structures:nearestBunker(localPlayer.x, localPlayer.y, 76) then
			return
		end

		self.shelterExpect = nil
		self.dashHoldUntil = self.time + 0.5
	end

	self.lastRequest.Bunker = now
	self.request:FireServer("Bunker")
end

function Match:updateShelter(p: number, p2: number, p3: number)
	local me = self.me
	local sheltered = bit32.band(p, PlayerFlag.Sheltered) ~= 0

	if self.shelterExpect ~= nil then
		if sheltered == self.shelterExpect or os.clock() > self.shelterExpectUntil then
			self.shelterExpect = nil
		else
			sheltered = self.shelterExpect
		end
	end

	if sheltered and not me.sheltered then
		self.localPlayer:setPosition(p2, p3)
	end

	me.sheltered = sheltered

	if sheltered then
		return (bit32.bor(p, PlayerFlag.Sheltered))
	end

	return (bit32.band(p, (bit32.bnot(PlayerFlag.Sheltered))))
end

function Match:aimHasTarget(p: number, p2: number, p3, flag: boolean): boolean
	local localPlayer = self.localPlayer

	if not (localPlayer and p3.range and p3.radius) then
		return true
	end

	local v18 = p - localPlayer.x
	local v19 = p2 - localPlayer.y
	local v20 = math.sqrt(v18 * v18 + v19 * v19)

	if p3.range < v20 then
		p = localPlayer.x + v18 / v20 * p3.range
		p2 = localPlayer.y + v19 / v20 * p3.range
	end

	local enemies = self.enemies

	for _, view in enemies.views do
		local v21 = p3.radius + (view.radius or 0)
		local v22 = view.x - p
		local v23 = view.y - p2

		if
			v22 * v22 + v23 * v23 <= v21 * v21
			and not enemies:isCharmed(view.id)
			and (not flag or self.geometry:segmentClear(localPlayer.x, localPlayer.y, view.x, view.y))
		then
			return true
		end
	end

	return false
end

function Match:useGear(p: number, flag: boolean?, flag2: boolean?)
	if self.paused or self.jailedAt or self.boardedAt then
		return
	end

	if not flag and self.holdSkills then
		self.holdSkills:notePress(p)
	end

	local gear = Classes[self.class].gears[p]
	local v18 = gear and Gear[gear]

	if not v18 or self.ninja:isCutting(self.slot) then
		return
	end

	local price = (self:gearStatus()[p] or {}).price or v18.price

	if not flag then
		self:pressTile(p, price)
	end

	if self.tutorial and self.tutorial:blocks(p) then
		if not flag2 then
			self:tileResult(p, false)
		end
	else
		local gearTimer = self.gearTimers[gear]
		local v19

		if v18.kind == "Decoy" and self.swapBackUntil ~= nil then
			v19 = self.time < self.swapBackUntil
		else
			v19 = false
		end

		if gearTimer and self:gearNow() < gearTimer.readyAt and not v19 then
			if not (gearTimer.quiet or flag2) then
				Sounds.play("Denied")
				self:tileResult(p, false)
			end
		elseif v18.charges and self:chargeState(gear) <= 0 then
			if flag2 then
				return
			end

			Sounds.play("Denied")
			self:tileResult(p, false)
		elseif price and self.me.diamonds < price and not (self.me.downed or self:mayBeFree(gear) or v19) then
			self.queuedUses[p] = nil

			if not flag2 then
				self:denyShort(p)
			end
		else
			local useInterval = v18.useInterval
				and ((self:gearDefFor(self.slot, gear) or v18).useInterval or v18.useInterval)

			if useInterval then
				if v18.kind == "Leap" or not (self.time < (self.useReady[gear] or 0)) then
					self.useReady[gear] = self.time + useInterval

					if v18.kind == "Leap" then
						local gearNow = self:gearNow()
						local v20 = self.gearTimers[gear]

						if not v20 then
							v20 = {
								readyAt = gearNow,
								activeUntil = gearNow,
								cooldown = useInterval,
								duration = 0
							}
							self.gearTimers[gear] = v20
						end

						if gearNow + useInterval >= v20.readyAt then
							v20.readyAt = gearNow + useInterval
							v20.cooldown = useInterval
						end

						v20.quiet = true
					end
				else
					if v18.kind ~= "Leap" and not flag2 then
						self.queuedUses[p] = true
					end

					return
				end
			end

			local v20 = nil
			local v21 = nil
			local kind = v18.kind
			local v22

			if kind == "Trap" then
				v22 = self:gearDefFor(self.slot, gear)
			end

			local shockToss = v22 and v22.mastery and v22.mastery.shockToss
			local v23 = v18.range or v18.length or shockToss and shockToss.range or kind == "Combo" and 200 or nil

			if
				shockToss
				or kind == "Throw"
				or kind == "Lock"
				or kind == "Rail"
				or kind == "Leap"
				or kind == "Rockets"
				or kind == "Charm"
				or kind == "Decoy"
				or kind == "Wave"
				or kind == "Whirl"
				or kind == "Combo"
				or kind == "Ki"
				or kind == "Orb"
				or kind == "Wyrm"
				or kind == "Glacier"
			then
				local localPlayer = self.localPlayer
				local move, v24 = self.controls:getMove()
				local assisted = self.controls:isAssisted()
				local v25

				if InputMode.isGamepad() then
					v25 = InputMode.screenStick(Enum.KeyCode.Thumbstick2)
				else
					v25 = Vector2.zero
				end

				if kind == "Wyrm" and (assisted or InputMode.isGamepad()) and v25.Magnitude <= 0.35 then
					v21 = localPlayer.y
					local aimRise = v18.aimRise

					if aimRise then
						local _, v26 = AimAssist.cluster(
							self,
							localPlayer.x,
							localPlayer.y,
							aimRise + (v18.half or 55),
							v18.half or 55
						)

						if v26 then
							v21 = math.clamp(v26, localPlayer.y - aimRise, localPlayer.y + aimRise)
						end
					end

					local v26 = (v18.half or 55) + 20
					local range = v18.range or 640
					local count = 0
					local count2 = 0

					for _, view in self.enemies.views do
						local v27 = view.x - localPlayer.x

						if not (math.abs(view.y - v21) <= v26 and math.abs(v27) <= range) then
							continue
						end

						if v27 < 0 then
							count += 1
						else
							count2 += 1
						end
					end

					local v27

					if count2 < count then
						v27 = -1
					elseif count < count2 then
						v27 = 1
					elseif math.cos(localPlayer.aim) < 0 then
						v27 = -1
					else
						v27 = 1
					end

					v20 = localPlayer.x + v27 * 100
				elseif assisted and (kind == "Leap" or kind == "Decoy") and (move ~= 0 or v24 ~= 0) then
					v20 = localPlayer.x + move * v18.range
					v21 = localPlayer.y + v24 * v18.range
				elseif assisted and kind == "Decoy" and v25.Magnitude <= 0.35 then
					v20 = localPlayer.x + math.cos(localPlayer.aim) * v18.range
					v21 = localPlayer.y + math.sin(localPlayer.aim) * v18.range
				elseif v25.Magnitude > 0.35 then
					local v26 = (v23 or 400) * 0.6
					v20 = localPlayer.x + v25.Unit.X * v26
					v21 = localPlayer.y + v25.Unit.Y * v26

					if kind == "Ki" then
						local snapped = AimAssist.snap(
							self,
							localPlayer.x,
							localPlayer.y,
							math.atan2(v25.Unit.Y, v25.Unit.X),
							{ range = v18.range }
						)

						if snapped then
							v20 = snapped.x
							v21 = snapped.y
						end
					end
				elseif assisted then
					if kind == "Rail" then
						v23 = v18.range * 0.4
					end

					local v26

					if kind == "Rail" then
						v26 = v18.width * 4
					elseif kind == "Lock" or kind == "Rockets" then
						v26 = v18.radius
					elseif kind == "Leap" then
						v26 = v18.landRadius
					elseif kind == "Charm" then
						v26 = v18.burstRadius
					elseif kind == "Wave" then
						v26 = v18.width * 0.5
					elseif kind == "Whirl" then
						v26 = v18.radius
					elseif kind == "Combo" then
						v26 = 120
					elseif kind == "Ki" then
						v26 = v18.burstRadius
					elseif kind == "Orb" then
						v26 = 120
					elseif kind == "Wyrm" then
						v26 = v18.half
					elseif kind == "Glacier" then
						v26 = v18.radius
					else
						v26 = v18.fireRadius or v18.blastRadius
					end

					v20, v21 = AimAssist.cluster(self, localPlayer.x, localPlayer.y, v23, v26)

					if kind == "Rail" and v21 then
						v21 += Player.muzzleHeight
					end
				else
					local mouseLocation = UserInputService:GetMouseLocation()
					local screenToWorld, v26 = self.view:screenToWorld(mouseLocation.X, mouseLocation.Y)

					if
						(kind == "Rockets" or kind == "Lock")
						and not self:aimHasTarget(screenToWorld, v26, v18, kind == "Lock")
					then
						v20, v21 = AimAssist.cluster(self, localPlayer.x, localPlayer.y, v18.range, v18.radius)

						if not v20 then
							v21 = v26
							v20 = screenToWorld
						end
					else
						v21 = v26
						v20 = screenToWorld
					end
				end
			end

			if v20 then
				self:sendRequest("Place", {
					index = p,
					x = v20,
					y = v21,
					hold = flag2 or nil
				}, `Place:{p}`)
			elseif flag2 then
				self:sendRequest("Place", { index = p, hold = true }, `Place:{p}`)
			else
				self:sendRequest("Place", p)
			end

			if v11[kind] then
				self.dashHoldUntil = self.time + 0.5
			end

			if self.holdSkills then
				self.holdSkills:noteSent(p)
			end

			return true
		end
	end
end

function Match:chargeState(p: string)
	local v18 = Gear[p]
	local charges = v18 and v18.charges or 0
	local gearCharge = self.gearCharges[p]

	if not gearCharge then
		return charges, nil, charges
	end

	if gearCharge.refillAll and gearCharge.nextAt and self.time >= gearCharge.nextAt then
		gearCharge.count = gearCharge.max
		gearCharge.nextAt = nil
	end

	while gearCharge.nextAt and self.time >= gearCharge.nextAt do
		gearCharge.count += 1
		local nextAt

		if gearCharge.count < gearCharge.max then
			nextAt = gearCharge.nextAt + gearCharge.chargeTime
		end

		gearCharge.nextAt = nextAt
	end

	if gearCharge.count >= gearCharge.max then
		gearCharge.count = gearCharge.max
		gearCharge.nextAt = nil
	end

	local count = gearCharge.count
	local v19

	if gearCharge.nextAt then
		v19 = gearCharge.nextAt - self.time
	end

	return count, v19, gearCharge.max
end

function Match:gearStatus()
	local gearNow = self:gearNow()
	local result = {}

	for k, gear in Classes[self.class].gears do
		local v18 = Mastery.applyGear(Gear[gear], gear, self.class, self.masteryPicks)

		if Shop.isPlaced(v18) then
			local count = self.structures:countOf(self.slot, gear)
			result[k] = {
				count = count,
				price = Shop.gearPrice(v18, count),
				maxCount = v18.maxCount
			}
		elseif v18.kind == "Drone" or v18.kind == "Spark" then
			local drones = self.me.drones or 0
			result[k] = {
				count = drones,
				price = Shop.gearPrice(v18, drones),
				maxCount = v18.maxCount,
				drone = true
			}
		elseif v18.kind == "Whirl" then
			local whirlCount = self.tideViews:whirlCount(self.slot)

			result[k] = {
				count = whirlCount,
				price = Shop.gearPrice(v18, whirlCount),
				holdCap = v18.maxActive
			}
		elseif v18.kind == "Abomination" then
			local aboms = self.necro.mine.aboms
			result[k] = {
				count = aboms,
				price = Shop.gearPrice(v18, aboms),
				maxCount = v18.maxCount
			}
		elseif v18.kind == "Outbreak" then
			local poisonedNear = self.poisonedNear or 0
			result[k] = {
				count = poisonedNear,
				price = v18.price,
				blocked = poisonedNear == 0
			}
		elseif v18.kind == "Raise" then
			result[k] = {
				count = self.necro.mine.ghouls,
				cap = self.necro:ghoulCap(v18),
				price = v18.price
			}
		elseif v18.charges then
			local chargeState, nextCharge, chargeMax = self:chargeState(gear)
			result[k] = {
				price = v18.price,
				active = 0,
				cooldown = chargeState <= 0 and nextCharge or 0,
				charges = chargeState,
				chargeMax = chargeMax,
				nextCharge = nextCharge
			}
		elseif v18.followFree then
			local v19

			if self.brawlAt == nil or not (self.time - self.brawlAt <= v18.comboWindow - 0.15) then
				v19 = false
			else
				v19 = (self.brawlStep or 0) < #v18.steps
			end

			result[k] = {
				price = v19 and 0 or v18.price,
				active = 0,
				cooldown = 0,
				step = not v19 and 1 or self.brawlStep + 1
			}
		else
			local gearTimer = self.gearTimers[gear]
			local price = v18.price
			local kiKick = self.kiKick

			if v18.kind == "Ki" and kiKick and self.time < kiKick.untilTime then
				price = math.max(0, price - kiKick.amount)
			end

			result[k] = {
				price = price,
				active = not gearTimer and 0 or math.max(0, gearTimer.activeUntil - gearNow),
				cooldown = not gearTimer and 0 or math.max(0, gearTimer.readyAt - gearNow)
			}
		end
	end

	return result
end

function Match:gearNow()
	if (self.serverTimeAt or 0) <= 0 and (self.serverTime or 0) <= 0 then
		return self.time
	end

	local gearClock = self.serverTime + math.clamp(self.time - self.serverTimeAt, 0, 0.1)

	if self.gearClock and gearClock < self.gearClock then
		return self.gearClock
	end

	self.gearClock = gearClock
	return gearClock
end

function Match.summonCount(p, p2: string)
	if p2 == "Drone" or p2 == "Spark" then
		return p.me.drones or 0
	end

	if p2 == "Raise" then
		return p.necro.mine.ghouls
	elseif p2 == "Abomination" then
		return p.necro.mine.aboms
	end

	return 0
end

function Match:juice()
	local pixel = self.pixel
	local juice = pixel and pixel.juice
	return if juice and Juice.on() then juice else nil
end

function Match:hitch(p: number)
	self.hitchUntil = math.max(self.hitchUntil or 0, os.clock() + p)
end

function Match:lastKillSlowOn()
	return Juice.on() and (not RunService:IsStudio() or workspace:GetAttribute("LastKillSlowOff") ~= true)
end

function Match:cameraKick(angle: number, gap: number)
	self.cameraKickState = { at = os.clock(), angle = angle, gap = gap }
end

function Match:shake(p: number)
	local v18 = p * Settings.get("shake")

	if v18 <= 0 then
		return
	end

	self.shakeAmount = math.min(14, (math.max(self.shakeAmount, v18)))
end

function Match:volumeAt(p: number, p2: number)
	local v18 = p - self.focusX
	local v19 = p2 - self.focusY
	return (math.clamp(1 - math.sqrt(v18 * v18 + v19 * v19) / 900, 0, 1))
end

function Match:livingSlots()
	local result = {}

	for k, view in self.players.views do
		if k == self.slot or not view.ready or view.downed then
			continue
		end

		table.insert(result, k)
	end

	table.sort(result)
	return result
end

function Match:revive()
	if not self.me.downed or self.over then
		return
	end

	local storeState = self.storeState

	if storeState.free > 0 or storeState.revives > 0 then
		self.request:FireServer("Revive")
	else
		self:buyRevive()
	end
end

function Match:buyRevive()
	if self.lastStand then
		self.request:FireServer("ReviveIntent")
	end

	Purchases.prompt("Revive", self.lastStand and "Wipe" or "Spectate")
end

function Match:refreshReviveOffer()
	local storeState = self.storeState
	self.hud:setReviveOffer({
		free = storeState.free,
		revives = storeState.revives,
		price = Purchases.price("Revive")
	})
end

function Match:updateSpectate()
	if self.me.downed and not self.over then
		local livingSlots = self:livingSlots()

		if not (self.spectateSlot and table.find(livingSlots, self.spectateSlot)) then
			self.spectateSlot = livingSlots[1]
		end

		local count = 0

		for _ in self.players.views do
			count += 1
		end

		if count <= 1 then
			self.hud:setSpectate(nil)
			return
		end

		local hud = self.hud
		local name

		if self.spectateSlot then
			name = self.players:getName(self.spectateSlot)
		end

		hud:setSpectate({
			name = name,
			alive = #livingSlots,
			teammates = count - 1
		})
	else
		self.spectateSlot = nil
		self.hud:setSpectate(nil)
	end
end

function Match:cycleSpectate(p: number)
	local livingSlots = self:livingSlots()

	if not self.me.downed or #livingSlots == 0 then
		return
	end

	self.spectateSlot = livingSlots[((table.find(livingSlots, self.spectateSlot) or 1) - 1 + p) % #livingSlots + 1]
	self:updateSpectate()
end

function Match:onSnapshot(buf: buffer)
	self.bossCount = 0
	self.snapEnemies = 0
	self.lastShotSlot = nil
	self.enemies:beginSnapshot()
	self.necro:beginSnapshot()
	self.structures:beginSnapshot()
	Snapshot.decode(buf, self)
	self.soloPause:onSnapshot(self.serverTime)
	self.enemies:endSnapshot()
	self.necro:endSnapshot()

	if self.fullStructures then
		self.structures:endSnapshot()
	end

	if self.bossCount == 0 or self.raidViews and not self.raidHead then
		self.hud:hideBoss()
	end

	if self.raidViews then
		self.raidViews:flushBosses()
		self.raidHead = false
	end

	if self.bossMusicOn and not self.raidBossMusic then
		if self.bossCount > 0 then
			self.bossMusicSeen = true
			self.bossMusicGoneAt = nil
		elseif self.bossMusicSeen then
			self.bossMusicGoneAt = self.bossMusicGoneAt or self.time

			if self.time - self.bossMusicGoneAt >= 3 then
				self:bossMusic(false)
			end
		end
	end

	if self.outbreakRadius then
		local localPlayer = self.localPlayer
		self.poisonedNear = self.enemies:countPoisoned(localPlayer.x, localPlayer.y, self.outbreakRadius)
	end

	self.hud:setShop(self.me, self:gearStatus())
	self:updateSpectate()
end

function Match:header(serverTime: number, wave: number, p: number, p2: number, remaining: number, p3: number, p4: number)
	self.fullStructures = bit32.band(p4, Snapshot.Section.Structures) ~= 0
	local time = self.time
	self.serverTime = serverTime
	self.serverTimeAt = time
	SnapLerp.arrive(serverTime)
	self.hud:setStatus(wave, p, p2, remaining, p3)
	self.remaining = remaining
	self.wave = wave
end

function Match:player(p: number, p2: number, p3: number, p4: number, hp: number, maxHp: number, p5: number, gun: number, diamonds: number, healthLevel: number, drones: number)
	local downed = bit32.band(p5, PlayerFlag.Downed) ~= 0
	local v18 = p == self.slot

	if v18 then
		p5 = self:updateShelter(p5, p2, p3)
	end

	self.players:apply(p, p2, p3, p4, hp, maxHp, p5, gun)
	self.titan:setFlag(p, bit32.band(p5, PlayerFlag.Mech) ~= 0)

	local mechanist = self.mechanistViews:isMechanist(p)
	self.drones:setCount(p, mechanist and 0 or drones)
	self.mechanistViews:setSparks(p, not mechanist and 0 or drones)
	self.hud:setPlayer(p, hp, maxHp, downed, gun, v18)

	if v18 then
		local me = self.me

		if hp < me.hp and not (downed or self.jailedAt) then
			local v19 = (me.hp - hp) / math.max(1, maxHp)
			self.hud:flashHurt(v19)
			self:shake(7)
			Sounds.play("Hurt")
			Haptics.play("hit", 0.35 + v19 * 2)

			if self.hints then
				self.hints:onHurt()
			end
		end

		me.downed = downed
		me.mech = bit32.band(p5, PlayerFlag.Mech) ~= 0
		me.gun = gun
		me.hp = hp
		me.maxHp = maxHp
		me.diamonds = diamonds
		me.healthLevel = healthLevel
		me.drones = drones
	end
end

function Match:enemy(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	self.snapEnemies += 1
	self.enemies:apply(p, p2, p3, p4, p5, p6)
end

function Match.enemyHp(p, p2: number, p3: number)
	p.enemies:setHp(p2, p3)
end

function Match.poison(p, p2: number, p3: number)
	p.enemies:setPoison(p2, p3)
end

function Match.poisonFull(p)
	p.enemies:clearPoison()
end

function Match.minion(p, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number)
	p.necro:apply(p2, p3, p4, p5, p6, p7, p8)
end

function Match.structureRemoved(p, p2: number)
	p.structures:remove(p2)
end

function Match.structureUpdate(p, p2: number, p3: number, p4: number, p5: number, p6: number)
	p.structures:setState(p2, p3, p4, p5, p6)
end

function Match:boss(p: number, p2: number)
	self.bossCount += 1
	local view = self.enemies.views[p]

	if self.raidViews then
		if self.raidViews:noteBoss(p, p2, view) then
			return
		end

		self.raidHead = true
	end

	self.hud:setBoss(not view and "Boss" or view.def.name, p2)
end

function Match.structure(p, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number, p9: number, p10: number)
	p.structures:apply(p2, p3, p4, p5, p6, p7, p8, p9, p10)
end

function Match:leveledGun(p)
	local index = table.find(self.loadout, p.index)
	local perk = self:perkOf(self.slot, p)

	local v18 = self.cardStats:get("gunRange") * (1 + (not (perk and perk.gunRange) and 0 or perk.gunRange))
	return Reforge.drawn(Guns.withRange(Guns.at(p, not index and 0 or self.levels[index]), v18), perk)
end

function Match:perkOf(p: number, p2)
	local perk = self.perks[p]

	if perk and p2 and p2.index then
		return perk[p2.index]
	end

	return nil
end

function Match.warpScale(data)
	local worldFreezeUntil = data.worldFreezeUntil

	if worldFreezeUntil and data.time < worldFreezeUntil and data.time >= (data.worldFreezeFrom or 0) then
		return 0
	end

	return if data.time < data.warpUntil then data.warpScaleValue else 1
end

function Match:updateWarp()
	local v18 = self.time - self.warpLag
	local v19 = self.warpUntil - v18
	local warpMusic

	if v19 > 0 then
		warpMusic = self.warpStart <= v18
	else
		warpMusic = false
	end

	if warpMusic ~= self.warpMusic then
		self.warpMusic = warpMusic
		Music.setSpeed(warpMusic and 0.85 or 1)

		if not warpMusic and Sounds.has("TimeWarpEnd") then
			Sounds.play("TimeWarpEnd", 0.6)
		end
	end

	local warpWash = self.warpWash

	if v19 <= -0.3 then
		if warpWash and warpWash.Visible then
			warpWash.Visible = false
		end
	else
		if not warpWash then
			warpWash = Create("Frame", {
				Name = "TimeWarpWash",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = v.WARP_WASH,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = self.view.gameGui
			})

			self.warpWash = warpWash
		end

		local v20 = math.clamp(math.min(v19 + 0.3, v18 - self.warpStart) / 0.3, 0, 1)
		warpWash.Visible = true
		warpWash.BackgroundTransparency = 1 - v20 * 0.28
	end
end

function Match:rangedGunOf(p: number, p2)
	local perk = self:perkOf(p, p2)
	local v18 = (self.rangeScales[p] or 1) * (1 + (not (perk and perk.gunRange) and 0 or perk.gunRange))
	return Reforge.drawn(Guns.withRange(p2, v18), perk)
end

function Match:setCardBuilds(p)
	self.builds = typeof(p) ~= "table" and {} or p
	self.rangeScales = {}

	for k, build in self.builds do
		local v18 = tonumber(k)

		if not (v18 and typeof(build) == "table") then
			continue
		end

		local v19

		if v18 == self.slot then
			v19 = self.cardStats
		else
			v19 = Stats.new(Player.baseStats)
		end

		if v18 == self.slot then
			self.cardLevels = build
			self.adrenalineOn = Cards.adrenalineOn(build, self.me.hp / math.max(self.me.maxHp, 1))
			Cards.applyTo(v19, build, {
				adrenaline = self.adrenalineOn,
				overdrive = self.overdriveOn
			})
		else
			Cards.applyTo(v19, build)
		end

		local gunRange = v19:get("gunRange")

		if math.abs(gunRange - 1) > 1e-6 then
			self.rangeScales[v18] = gunRange
		end
	end

	if self.hud.setCardBuild then
		self.hud:setCardBuild(self.cardLevels)
	end
end

function Match:openCardWindow(cardWindow)
	self.paused = true
	self.cardWindow = cardWindow
	table.clear(self.queuedUses)
	self.hud:setCardWindow(cardWindow.wave, cardWindow.limit)
	self.cardPicker:open(cardWindow)
end

function Match:closeCardWindow()
	self.paused = self.soloPause.frozen
	self.cardWindow = nil
	self.hud:setCardWindow(nil)
	self.cardPicker:close()
end

function Match:shooterPosition(p: number)
	local view = self.players:getView(p)

	if view and view.ready then
		return view.x, view.y
	end

	return nil, nil
end

function Match:shotOnScreen(p: number, p2: number, p3: number, p4: number)
	local view = self.view
	local visibleSize, v18 = view:getVisibleSize()
	local v19 = visibleSize / 2 + 60
	local v20 = v18 / 2 + 60
	local cameraX = view.cameraX
	local cameraY = view.cameraY

	if math.abs(p - cameraX) <= v19 and math.abs(p2 - cameraY) <= v20 then
		return true
	end

	local shotBox = self.shotBox
	local minX = cameraX - v19
	local maxX = cameraX + v19
	shotBox.minX = minX
	shotBox.maxX = maxX
	local minY = cameraY - v20
	local maxY = cameraY + v20
	shotBox.minY = minY
	shotBox.maxY = maxY
	return MapGeometry.segmentHitsBox(shotBox, p, p2, p + math.cos(p3) * p4, p2 + math.sin(p3) * p4)
end

function Match:shot(lastShotSlot: number, p: number, p2: number, p3: number, p4: number)
	if p == Snapshot.NPC_GUN then
		if self.rescue then
			self.rescue:onShot(p2, p3, p4)
		elseif self.raidViews and self.raidViews.onNpcShot then
			self.raidViews:onNpcShot(p2, p3, p4)
		end
	else
		local volumeAt = self:volumeAt(p2, p3)
		local otherFx = self.otherFx

		if p == Snapshot.DRONE_GUN then
			if self:shotOnScreen(p2, p3, p4, v5.range) and otherFx:keep(lastShotSlot, "gear") then
				self.bullets:spawn(p2, p3, p4, v5)
				self.effects:muzzleFlash(p2, p3, p4, 7)
			end

			Sounds.play("Drone", volumeAt)
		elseif p == Snapshot.ULT_TURRET_GUN then
			local turretShot, v18, v19 = self.ultViews:turretShot(p2, p3, p4)

			if turretShot then
				p3 = v18
				p2 = turretShot
			end

			if v19 == "sentry" then
				if self:shotOnScreen(p2, p3, p4, clone3.range) and otherFx:keep(lastShotSlot, "gear") then
					self.bullets:spawn(p2, p3, p4, clone3)
					self.effects:muzzleFlash(p2, p3, p4, 18)
					self.effects:casing(p2 - math.cos(p4) * 20, p3 - math.sin(p4) * 20, p4)
				end

				Sounds.play("Minigun", volumeAt * 0.8)
				Sounds.play("MinigunRattle", volumeAt)
			else
				if self:shotOnScreen(p2, p3, p4, clone2.range) and otherFx:keep(lastShotSlot, "gear") then
					self.bullets:spawn(p2, p3, p4, clone2)
					self.effects:muzzleFlash(p2, p3, p4, 12)
				end

				Sounds.play("Turret", volumeAt)
			end
		elseif p == Snapshot.MECH_GUN then
			if lastShotSlot ~= self.slot then
				self.titan:fireArm(lastShotSlot, p2, p3, p4, false)
			end
		elseif p == Snapshot.TURRET_GUN then
			local turretShot = self.structures:turretShot(p2, p3, p4)

			if self:shotOnScreen(p2, p3, p4, v9.range) and otherFx:keep(lastShotSlot, "gear") then
				local v18 = turretShot and bit32.band(turretShot.look or 0, Snapshot.StructureLook.Piercing) ~= 0
				local bullets = self.bullets
				local v19 = if v18 then clone4 else v9
				bullets:spawn(p2, p3, p4, v19)
				self.effects:muzzleFlash(p2, p3, p4, 12)
			end

			Sounds.play("Turret", volumeAt)
		elseif p == Snapshot.SPLINTER_GUN then
			local v18 = self.lastSplinterX ~= p2 or self.lastSplinterY ~= p3
			self.lastSplinterX = p2
			self.lastSplinterY = p3

			if self:shotOnScreen(p2, p3, p4, Guns.boneSplinter.range) and otherFx:keep(lastShotSlot, "gun") then
				if v18 then
					self.effects:boneCrack(p2, p3)
					Sounds.play("Break", volumeAt * 0.55, 1.75)
				end

				self.bullets:spawn(p2, p3, p4, Guns.boneSplinter)
			end
		else
			local iceShardLevel = Snapshot.iceShardLevel(p)

			if iceShardLevel then
				local v18 = -(Guns.byId.Shatterblast.muzzleHeight or Player.muzzleHeight)
				local v19 = self.lastShatterX ~= p2 or self.lastShatterY ~= p3
				self.lastShatterX = p2
				self.lastShatterY = p3
				local shardReach = Guns.shardReach(iceShardLevel)

				if self:shotOnScreen(p2, p3, p4, shardReach) and otherFx:keep(lastShotSlot, "gun") then
					if v19 then
						self.winterGuns:shatterBurst(p2, p3 - v18)
					end

					self.bullets:spawn(p2, p3 - v18, p4, Guns.iceShard, nil, shardReach, nil, nil, v18)
				end
			elseif p == Snapshot.SHURIKEN_GUN then
				local stormStar = self:stormStarOf(lastShotSlot)

				if self:shotOnScreen(p2, p3, p4, stormStar.range) and otherFx:keep(lastShotSlot, "gun") then
					self.bullets:spawn(p2, p3, p4, stormStar, nil, nil, nil, nil, 20)
				end
			else
				local v18 = Guns.list[p]

				if p == Snapshot.BIG_SWING_GUN then
					if lastShotSlot == self.slot then
						self.localPlayer:syncSwing()
						return
					end

					local gunOfSlot = self:gunOfSlot(lastShotSlot)

					if gunOfSlot and gunOfSlot.bigEvery then
						v18 = Guns.bigSwing(gunOfSlot)
					else
						v18 = nil
					end
				end

				if lastShotSlot == self.slot or not v18 then
					return
				end

				local rangedGun = self:rangedGunOf(lastShotSlot, v18)
				local v19 = GunFeel.of(rangedGun)
				local v20

				if self.lastShotSlot == lastShotSlot and self.lastShotX == p2 then
					v20 = self.lastShotY == p3
				else
					v20 = false
				end

				self.lastShotSlot = lastShotSlot
				self.lastShotX = p2
				self.lastShotY = p3

				if rangedGun.flame then
					if not OtherFx.off() then
						self.structures:flameShot(lastShotSlot, rangedGun)
					end

					self.players:kick(lastShotSlot, v19.kick, rangedGun.interval)
				elseif rangedGun.beam then
					if not OtherFx.off() then
						self.beams:hold(lastShotSlot, rangedGun)
					end

					self.players:kick(lastShotSlot, v19.kick, rangedGun.interval)
				else
					local view = self.players:getView(lastShotSlot)
					local v21

					if view == nil then
						v21 = false
					else
						v21 = view.sheltered == true
					end

					if v21 then
						local bunkerShot, v22 = self.structures:bunkerShot(lastShotSlot, view.x, view.y, p4)

						if bunkerShot then
							p3 = v22
							p2 = bunkerShot
						end
					end

					if not v20 then
						self.players:kick(lastShotSlot, v19.kick, rangedGun.interval, nil, rangedGun.gesture)
					end

					if self:shotOnScreen(p2, p3, p4, rangedGun.range) and otherFx:keep(lastShotSlot, "gun") then
						local goldShot = self:goldShot(lastShotSlot, false)
						local v22

						if view and not v21 then
							v22 = view
						end

						local v23 = -(rangedGun.muzzleHeight or Player.muzzleHeight)
						self.bullets:spawn(
							p2,
							p3,
							p4,
							rangedGun,
							goldShot,
							nil,
							v22 and v22.x,
							v22 and v22.y,
							v23,
							lastShotSlot
						)

						if not v20 then
							local v24

							if rangedGun.gesture then
								v24 = self.effects:release(p2, p3, p4, rangedGun.gesture)
							else
								local effects = self.effects

								local size = v19.flash.size
								local v25 = goldShot ~= nil
								local v26

								if rangedGun.element then
									v26 = rangedGun.bulletColor
								else
									v26 = v19.flash.color
								end

								v24 = effects:muzzleFlash(p2, p3, p4, size, v25, v26, rangedGun)
							end

							if view and not v21 then
								self.effects:followFlash(v24, lastShotSlot, view.x, view.y)

								if v19.casing ~= false and otherFx:extras(lastShotSlot) then
									self.effects:casing(view.x + math.cos(p4) * 8, p3, p4, rangedGun)
								end
							end
						end
					end

					local perk = self:perkOf(lastShotSlot, rangedGun)
					local v22 = not (perk and perk.fireRate) and 1 or 1 + perk.fireRate

					if not (v20 or self.gunLoops:remoteShot(lastShotSlot, rangedGun, v19.sound, volumeAt * 0.7, v22)) then
						Sounds.play(v19.sound.shot, volumeAt * 0.7, v19.sound.pitch)
					end
				end
			end
		end
	end
end

function Match:hit(p: number, p2: number, p3: number, p4: number)
	self.enemies:hit(p, p2, p3, p4)
end

function Match:noteKills(p: number): boolean
	local time = self.time
	local recentKills = self.recentKills
	table.insert(recentKills, { time, p })
	local total = 0

	for i = #recentKills, 1, -1 do
		if time - recentKills[i][1] > 0.25 then
			table.remove(recentKills, i)
		else
			total += recentKills[i][2]
		end
	end

	if total < 6 or time - self.lastBigHit < 1 then
		return false
	end

	self.lastBigHit = time
	table.clear(recentKills)
	self:shake((math.min(10, total * 0.35 + 4)))
	Sounds.play("MultiKill", 1, (math.clamp(1.1 - total * 0.01, 0.85, 1.05)))
	Haptics.play("boom", 0.5)

	if self:juice() then
		self:hitch(0.07)
	end

	return true
end

function Match:restoreCharm(list)
	if not list then
		return
	end

	local time = self.time or 0

	for i = 1, #list - 2, 3 do
		self.enemies:charm(list[i], time + (tonumber(list[i + 1]) or 0))
	end
end

function Match:gunOfSlot(p: number)
	local gun

	if p == self.slot then
		gun = self.me.gun
	else
		local view = self.players:getView(p)
		gun = view and view.gun
	end

	if gun then
		return Guns.list[gun]
	end

	return nil
end

function Match.isRailTarget(p, p2: number): boolean
	local railMark = p.railMarks[p2]
	return railMark ~= nil and p.time - railMark <= 0.6
end

function Match:updateLocks()
	local locks = self.locks
	local v18 = 1

	while v18 <= #locks do
		local lock = locks[v18]
		local view = self.enemies.views[lock.id]

		if view then
			local v19 = math.clamp((self.time - lock.start) / math.max(0.05, lock.at - lock.start), 0, 1)
			local v20 = (v19 * -0.8 + 1.8) * 28
			lock.reticle.Position = UDim2.fromScale(view.x, view.y - view.radius * 0.7)
			lock.reticle.Size = UDim2.fromOffset(v20, v20)
			lock.reticle.Rotation = (1 - v19) * 90
		end

		if self.time < lock.at and view then
			v18 += 1
		else
			local view2 = self.players:getView(lock.slot)

			if view and view2 and not view2.downed then
				local v19 = view2.gun and Guns.list[view2.gun]
				local muzzle = v19 and v19.muzzle or Player.muzzleDistance
				local x2 = view2.x
				local v20 = view2.y + (v19 and v19.muzzleHeight or Player.muzzleHeight)
				local x3 = view.x
				local v21 = view.y - view.radius * 0.6
				local v22 = math.atan2(v21 - v20, x3 - x2)
				local v23 = x2 + math.cos(v22) * muzzle
				local v24 = v20 + math.sin(v22) * muzzle

				if self.pixel then
					local v25 = math.sqrt((x3 - v23) ^ 2 + (v21 - v24) ^ 2)
					local v26 = if lock.hail then clone else v6

					if lock.double then
						for _, v27 in { -0.035, 0.035 } do
							self.bullets:spawn(v23, v24, v22 + v27, v26, v7, v25 + 8, nil, nil, nil, lock.slot)
						end
					else
						self.bullets:spawn(v23, v24, v22, v26, v7, v25 + 8, nil, nil, nil, lock.slot)
					end
				else
					self.effects:arcPiece(v23, v24, x3, v21, v.LOCK_TRACER, 3, 0.12)
				end

				local muzzleFlash = self.effects:muzzleFlash(v23, v24, v22, 16)
				self.effects:followFlash(muzzleFlash, lock.slot, view2.x, view2.y)
				self.players:kick(lock.slot, 7, 0.08)
				Sounds.play("SniperRifle", self:volumeAt(v23, v24) * 0.55, 1.3)
			end

			self.lockReticles:release(lock.reticle)
			locks[v18] = locks[#locks]
			locks[#locks] = nil
		end
	end

	if self.paintCount > 0 then
		local fx = self.pixel and self.pixel.fx

		for k, paint in self.paints do
			local view = self.enemies.views[k]

			if view and not (self.time >= paint.untilTime) then
				if fx then
					fx:move(paint.entry, view.x, view.y - view.radius * 2.1)
				end
			else
				if fx then
					fx:stop(paint.entry)
				end

				self.paints[k] = nil
				self.paintCount -= 1
			end
		end
	end
end

function Match:mayBeFree(p: string): boolean
	local gearDefFor = self:gearDefFor(self.slot, p)
	local mastery = gearDefFor and gearDefFor.mastery

	if mastery and mastery.desperateCold then
		local me = self.me

		if me and me.hp < me.maxHp * mastery.desperateCold.below then
			return true
		end
	end

	return mastery ~= nil and (mastery.patient ~= nil or mastery.spareSteel ~= nil)
end

function Match:updatePatientEye()
	local patient = self.patient

	if patient == nil then
		local gearDefFor = self:gearDefFor(self.slot, "MultiLock")
		patient = gearDefFor and gearDefFor.mastery and gearDefFor.mastery.patient or false
		self.patient = patient
	end

	local fx = self.pixel and self.pixel.fx

	if not (patient and fx) then
		return
	end

	local localPlayer = self.localPlayer

	if localPlayer.x ~= self.patientX or localPlayer.y ~= self.patientY then
		local x2 = localPlayer.x
		local y = localPlayer.y
		self.patientX = x2
		self.patientY = y
		self.patientMovedAt = self.time
	end

	local v18 = not self.me.downed

	if v18 then
		if self.time - (self.patientMovedAt or 0) >= patient.still then
			v18 = self.time >= (self.patientReadyAt or 0)
		else
			v18 = false
		end
	end

	if v18 and not self.patientEye then
		self.patientEye = fx:play("fx_patient_eye", localPlayer.x, localPlayer.y, {
			loop = true,
			first = 2,
			count = 1,
			z = 2
		})
	elseif v18 or not self.patientEye then
		if self.patientEye then
			fx:move(self.patientEye, localPlayer.x, localPlayer.y)
		end
	else
		fx:stop(self.patientEye)
		self.patientEye = nil
	end
end

function Match:setBuffStats(p: string, p2, p3: number)
	local v18 = {}

	for _, v19 in p2.modifiers or {} do
		if v19.stat == "fireRate" then
			table.insert(v18, v19)
		end
	end

	local longShot = p2.mastery and p2.mastery.longShot

	if longShot then
		table.insert(v18, {
			stat = "gunRange",
			mult = longShot.range - 1
		})
	end

	if #v18 == 0 then
		return
	end

	self.cardStats:setSource(`mastery:{p}`, v18)
	self.buffStats[p] = p3
end

function Match:floorRing(p: number, p2: number, p3: number, data)
	local sprites = self.pixel and self.pixel.sprites

	if not sprites then
		return nil
	end

	local unit = sprites.unit
	local v18 = math.max(4, (math.round(p3 * 2 / unit)))
	local v19

	if PixelUi.canBake() then
		v19 = unit
	else
		v19 = unit * math.max(1, (math.ceil(v18 / LowEnd.pick(100, 100, 40))))
	end

	local v20 = math.max(4, (math.round(p3 * 2 / v19)))
	local v21 = math.max(4, (math.round(v20 * (data.ratio or 1))))
	local parts = {}
	table.insert(parts, PixelUi.ellipse(nil, v20, v21, data.color, data.edgeColor, v19, data.z, data.fill, data.edge))

	if data.highlight then
		local v22 = v20 / 2 - 1
		local v23 = v21 / 2 - 1
		local function inside(p4: number, p5: number): boolean -- 4 equivalent calls inferred from this helper
			if p4 < 0 or p5 < 0 or v20 <= p4 or v21 <= p5 then
				return false
			end

			local v24 = (p4 + 0.5 - v20 / 2) / v22
			local v25 = (p5 + 0.5 - v21 / 2) / v23
			return v24 * v24 + v25 * v25 <= 1
		end

		table.insert(parts, PixelUi.shape(nil, v20, v21, function(p4, p5)
			local v24 = inside(p4, p5) -- inferred equivalent call

			if not v24 then
				return v24
			end

			local v25 = inside(p4, p5 - 1) -- inferred equivalent call

			if v25 then
				v25 = inside(p4 - 1, p5) and inside(p4 + 1, p5) -- inferred equivalent call
			end

			return not v25
		end, data.highlight, data.highlight, v19, data.z + 1, data.highlightAlpha or 0, 1, `hl{v20}x{v21}`))
	end

	for _, v22 in parts do
		v22.AnchorPoint = Vector2.new(0.5, 0.5)
		v22.Size = UDim2.fromScale(v20 * v19, v21 * v19)
		v22.Parent = self.view.layers.Aura
	end

	local v22 = {
		holder = parts[1],
		parts = parts,
		unit = unit,
		radius = v20 * v19 / 2,
		ratio = v21 / v20
	}
	self:moveFloorRing(v22, p, p2)
	return v22
end

function Match:moveFloorRing(state, p: number, p2: number)
	local unit = state.unit
	local v18 = math.round(p / unit) * unit
	local v19 = math.round(p2 / unit) * unit

	if state.x ~= v18 or state.y ~= v19 then
		state.x = v18
		state.y = v19

		for _, part in state.parts do
			part.Position = UDim2.fromScale(v18, v19)
		end
	end
end

function Match:setFloorRingVisible(p, visible: boolean)
	if p.holder.Visible ~= visible then
		for _, part in p.parts do
			part.Visible = visible
		end
	end
end

function Match:dropFloorRing(p)
	for _, part in p.parts do
		part:Destroy()
	end
end

function Match:updateFollowRings()
	for k, followRing in self.followRings do
		local view = self.players:getView(k)

		if self.time >= followRing.untilTime or not view then
			if followRing.floor then
				self:dropFloorRing(followRing.floor)
			end

			self.followRings[k] = nil
		elseif followRing.floor then
			self:setFloorRingVisible(followRing.floor, not view.downed)
			self:moveFloorRing(followRing.floor, view.x, view.y)
		end
	end
end

function Match:updateBuffStats()
	for k, buffStat in self.buffStats do
		if not (buffStat <= self.time) then
			continue
		end

		self.buffStats[k] = nil
		self.cardStats:removeSource(`mastery:{k}`)
	end
end

function Match:goldShot(p: number, ding: boolean)
	local goldShot = self.goldShots[p]

	if not goldShot then
		return nil
	end

	if self.time >= goldShot.untilTime then
		self.goldShots[p] = nil
		return nil
	end

	return { pierce = goldShot.pierce, ding = ding }
end

function Match.comboPitch(p)
	return math.min(p.combo, 50) / 50 * 0.25 + 1
end

local v18 = {}
local v19 = { 0.55, 0.55 }

local v20 = {
	long = "fx_arc_long",
	thick = "fx_arc_thick",
	tower = "fx_arc_thick",
	fortress = "fx_arc_thick"
}
local v21 = { 18, 12, 6 }

for _, v22 in { RaidViews, LabViews } do
	for k in v22.handlers do
		local v23 = k

		v18[k] = function(p, p2)
			local raidViews = p.raidViews
			local v24 = raidViews and raidViews.handlers[v23]

			if v24 and typeof(p2) == "table" then
				raidViews[v24](raidViews, p2)
			end
		end
	end
end

local droneDash = v18.DroneDash
function v18:DroneDash(data)
	if typeof(data) ~= "table" then
		return
	end

	local view = self.enemies.views[data.id]
	local def = view and view.def

	if def and def.hover then
		view.dashFrom = self.time + (tonumber(data.t) or 0)
		view.dashUntil = view.dashFrom + (tonumber(data.len) or 0) / (not def.dash and 520 or def.dash.speed)
	end

	if self.raidViews then
		if droneDash then
			droneDash(self, data)
		end
	else
		if not self.skyMech then
			self.skyMech = MechViews.new(self)
		end

		self.skyMech:onDroneDash(data)
	end
end

for k, handler in MechanistViews.handlers do
	v18[k] = function(p, p2)
		if typeof(p2) == "table" then
			p.mechanistViews[handler](p.mechanistViews, p2)
		end
	end
end

for k, handler in BrawlerViews.handlers do
	v18[k] = function(p, p2)
		if typeof(p2) == "table" then
			p.brawlerViews[handler](p.brawlerViews, p2)
		end
	end
end

for k, handler in WinterGunViews.handlers do
	v18[k] = function(p, p2)
		if typeof(p2) == "table" then
			p.winterGuns[handler](p.winterGuns, p2)
		end
	end
end

for k, handler in UltViews.handlers do
	v18[k] = function(p, p2)
		if typeof(p2) == "table" then
			p.ultViews[handler](p.ultViews, p2)
		end
	end
end

function v18.UltCharge(object, p)
	if typeof(p) == "table" then
		object:setUltCharge(p)
	end
end

for k, handler in FrostViews.handlers do
	v18[k] = function(p, p2)
		if typeof(p2) == "table" then
			p.frostViews[handler](p.frostViews, p2)
		end
	end
end

for k, handler in TideViews.handlers do
	v18[k] = function(p, p2)
		if typeof(p2) == "table" then
			p.tideViews[handler](p.tideViews, p2)
		end
	end
end

for k, handler in LabGunViews.handlers do
	v18[k] = function(p, p2)
		if typeof(p2) == "table" then
			p.labGunViews[handler](p.labGunViews, p2)
		end
	end
end

function v18.Emote(data, data2)
	if typeof(data2) == "table" and data2.cheer then
		data.players:playEmote(data2.slot, data2.id, data2.delay, true)
	elseif typeof(data2) == "table" and data2.slot ~= data.slot then
		data.players:playEmote(data2.slot, data2.id)

		if data.results.playEmote then
			data.results:playEmote(data2.slot, data2.id)
		end
	end
end

function v18:Roster(options)
	self.players:setRoster(options)
	self.hud:setRoster(options, self.slot)
	self.playerList:setEntries(options)
	self.titan:setRoster(options)
	self.necro:setRoster(options)
	self.mechanistViews:setRoster(options)
	local classes = {}

	for _, v22 in options or {} do
		if not (typeof(v22) == "table" and typeof(v22.class) == "string") then
			continue
		end

		table.insert(classes, v22.class)
	end

	Sounds.warmClasses(classes)

	if self.hud.ultCutIn then
		self.hud.ultCutIn:warm(classes)
	end

	self.structures:setRoster(options)
	self.perks = {}

	for _, v22 in options or {} do
		if not (typeof(v22) == "table" and typeof(v22.slot) == "number" and v22.reforge) then
			continue
		end

		self.perks[v22.slot] = Reforge.decode(v22.reforge)
	end

	self:warmElements()
	self.patient = nil
end

function Match:warmElements()
	local shots = self.pixel and self.pixel.fx and self.pixel.fx.shots

	if not shots then
		return
	end

	for _, perk in self.perks do
		for k, v22 in perk do
			local item = Guns.list[k]

			if not (item and v22.color) then
				continue
			end

			local drawn = Reforge.drawn(item, v22)

			if item.beam then
				self.beams:warmTint(v22.color)
			else
				shots:warmElement(drawn)

				if item.bigEvery then
					shots:warmElement(Guns.bigSwing(drawn))
				end
			end
		end
	end
end

local function waveBonusText(bonus: number, p: number?) -- 2 equivalent calls inferred from this helper
	if p and p > 0 then
		return `Wave bonus +{bonus} diamonds · Skip bonus +{p}`
	end

	return `Wave bonus +{bonus} diamonds`
end

function v18:Wave(data)
	if typeof(data.wave) == "number" and not self.raidViews then
		LowEnd.setScene(LowEnd.waveScene(data.wave))
	end

	local bloodMoon = data.bloodMoon == true

	if self.night then
		self.night:setBloodMoon(bloodMoon)
	end

	self.hud:setBloodMoon(bloodMoon)
	local v22 = self:setWaveTheme(data.theme)

	if self.rescue then
		self.rescue:onWave(data)
	end

	local leftover = data.leftover or 0
	local v23

	if leftover <= 0 then
		v23 = nil
	else
		v23 = leftover == 1 and "1 zombie still out there!" or `{leftover} zombies still out there!`
	end

	if data.bossTell and data.boss then
		self.pendingBoss = { boss = data.boss, wave = data.wave, bloodMoon = bloodMoon }
	end

	local extra = self.mapView and self.mapView.extra

	if extra and extra.onWave then
		extra:onWave(data)
	end

	local function announce()
		if self.rescue and data.wave == Rescue.finalWave then
			self.hud:showBanner("FINAL WAVE!", v.WAVE_COLOR, 3)
			Sounds.play("Boss")
			Haptics.play("alarm", 0.8)
		else
			if data.bossTell and data.boss then
				return
			end

			if data.boss then
				self:bossBanner(data.boss, data.wave, bloodMoon, v23)
			elseif v22 then
				local hud = self.hud
				local formatted = `WAVE {data.wave} · {v22.banner}`
				local v24 = themeColor(v22) -- inferred equivalent call
				local v25

				if v23 then
					v25 = `{v22.sub} · {v23}`
				else
					v25 = v22.sub
				end

				hud:showBanner(formatted, v24, 3, v25)

				Sounds.play(v22.sound[1], 1, v22.sound[2])
				Haptics.play("notify", 0.4)
			else
				self.hud:showBanner(`WAVE {data.wave}`, v.WAVE_COLOR, nil, v23)
				Sounds.play("WaveStart")
			end
		end
	end

	if leftover > 0 and data.wave > 1 and not self.rescue then
		self.hud:showBanner(`WAVE {data.wave - 1} SURVIVED!`, v.SURVIVED_COLOR, 1.5)
		Sounds.play("WaveClear", 0.7, 1.15)
		Haptics.play("notify", 0.3)
		local waveBannerToken = {}
		self.waveBannerToken = waveBannerToken
		task.delay(1.2, function()
			if self.waveBannerToken == waveBannerToken and not self.over then
				announce()
			end
		end)
	else
		self.waveBannerToken = nil
		announce()
	end

	if data.bonus then
		self.hud:toast(waveBonusText(data.bonus, data.skips and data.skips[tostring(self.slot)]), v.BUY_COLOR) -- inferred equivalent call
	end

	if self.hints then
		self.hints:onWave(data)
	end

	if self.shootHint then
		self.shootHint:onWave(data.wave)
	end

	if self.prevBest > 0 and data.wave > self.prevBest and not self.newBestShown then
		self.newBestShown = true
		task.delay(1.4, function()
			if self.over then
				return
			end

			self.hud:showBanner(`NEW BEST! WAVE {data.wave}`, v.UNLOCK_COLOR, 2.5)
			Sounds.play("LevelUp")
			Haptics.play("notify", 0.8)
		end)
	end
end

function v18.HardUnlocked(object)
	object:queueLateBanner(function()
		object.hud:showBanner("HARD MODE UNLOCKED!", v.UNLOCK_COLOR, 3)
		object.hud:toast("Pick Hard at the squad pads for bigger rewards", v.UNLOCK_COLOR)
		Sounds.play("LevelUp")
		Haptics.play("notify", 1)
	end)
end

function v18.RaidUnlocked(object, p)
	local boss = typeof(p) == "table" and p.boss or Raid.defaultBoss
	local boss2 = Raid.bossOf(boss)
	local v22 = boss == Raid.defaultBoss
	object:queueLateBanner(function()
		if v22 or not boss2 then
			object.hud:showBanner("RAID UNLOCKED!", v.UNLOCK_COLOR, 3, "Find the helicopter in camp")
			object.hud:toast("Raids are open! Press Play in camp and pick Kraken Raid", v.UNLOCK_COLOR)
		else
			local name = boss2.name or boss2.id
			object.hud:showBanner("NEW RAID UNLOCKED!", v.UNLOCK_COLOR, 3, name)
			object.hud:toast(`{name} is open! Pick it at the heliport in camp`, v.UNLOCK_COLOR)
		end

		Sounds.play("LevelUp")
		Haptics.play("notify", 1)
	end)
end

function v18.RespawnWait(object, p)
	object:setRespawnWait(p)
end

function Match:setRespawnWait(p)
	local hud = self.hud
	local v22 = typeof(p) == "table" and p.wait
	local v23

	if typeof(v22) == "table" then
		v23 = {}

		for k, v24 in v22 do
			local v25 = tonumber(k)

			if v25 and typeof(v24) == "number" then
				v23[v25] = v24
			end
		end
	end

	local v24 = v23 and v23[self.slot]

	if hud.setRespawnWait then
		hud:setRespawnWait(v24)
	end

	if v24 and v24 >= 2 and not self.respawnRuleShown then
		self.respawnRuleShown = true
		hud:toast("Each fall adds one wave (up to 4)", v.ALERT_COLOR)
	end

	if hud.setPartyRespawnWaits then
		hud:setPartyRespawnWaits(v23)
	end
end

function v18:WaveCleared(data)
	self.players:petHop()
	local function announce()
		if self.lobbyOnly and (data.wave == 1 or self.rescue and data.wave == Rescue.finalWave) then
			self.hud:celebrateClear(data.wave, data.bonus)
			Sounds.play("LevelUp")
		elseif data.rest then
			self.hud:setRest(data.wave, data.rest)
			self.hud:bigBanner(`WAVE {data.wave} CLEAR!`, v.WAVE_CLEAR_COLOR, 3, "Take a breather!")
		else
			self.hud:bigBanner(`WAVE {data.wave} CLEAR!`, v.WAVE_CLEAR_COLOR)
		end

		Sounds.play("WaveClear")
	end

	if data.rest or not self:lastKillSlowOn() then
		announce()
	else
		self.slowUntil = os.clock() + 0.3
		self:screenFlash(v.LAST_KILL_FLASH, 0.8, 0.2)
		Sounds.play("Explosion", v19[1], v19[2])
		task.delay(0.3, function()
			if self.hud.banner.Parent then
				announce()
			end
		end)
	end

	Haptics.play("notify", 0.5)

	if data.bonus and data.bonus > 0 then
		self.hud:toast(waveBonusText(data.bonus, data.skips and data.skips[tostring(self.slot)]), v.BUY_COLOR) -- inferred equivalent call
	end

	if self.hints then
		self.hints:onWaveCleared(data)
	end
end

function v18.AirStrike(object, p)
	LowEnd.setScene("Strike")
	object.airStrikes:start(p)
	object:bossMusic(false)
end

v.BOSS_CALL_COLOR = Color3.fromRGB(255, 60, 50)

function Match:setWaveTheme(waveTheme: string?)
	local v22

	if typeof(waveTheme) == "string" then
		v22 = Waves.themes[waveTheme]
	end

	if not v22 then
		waveTheme = nil
	end

	self.waveTheme = waveTheme

	if not self.hud.setWaveTheme then
		return v22
	end

	local hud = self.hud
	local waveTheme2 = self.waveTheme
	local v23

	if v22 then
		v23 = themeColor(v22) -- inferred equivalent call
	end

	hud:setWaveTheme(waveTheme2, v23)

	return v22
end

function v18:Elite(p)
	if typeof(p.id) ~= "number" or typeof(p.affix) ~= "string" then
		return
	end

	self.enemies:setElite(p.id, p.affix)

	if self.time - (self.eliteSoundAt or -1e999) >= 1.5 then
		self.eliteSoundAt = self.time
		Sounds.play("Boss", 0.45, 1.6)
	end
end

v.ELITE_GOLD = Color3.fromRGB(255, 214, 64)
function v18.EliteKill(p, data)
	if data.slot ~= p.slot or typeof(data.x) ~= "number" or typeof(data.y) ~= "number" then
		return
	end

	local x2 = data.x
	local y = data.y
	p.effects:ring(x2, y, 46, v.ELITE_GOLD)
	p.effects:pulse(x2, y, 72, v.ELITE_GOLD, 0.35)

	p.effects:sparks(x2, y - 20, -2.4707963267948965, v.ELITE_GOLD, 5)
	p.effects:sparks(x2, y - 20, -1.5707963267948966, v.ELITE_GOLD, 5)
	p.effects:sparks(x2, y - 20, -0.6707963267948965, v.ELITE_GOLD, 5)

	p.effects:word({
		text = `+{data.amount or 0}`,
		x = x2,
		y = y - 70,
		size = 30,
		color = v.ELITE_GOLD,
		vy = -36,
		drag = 1.4,
		life = 1.3
	})

	Sounds.play("RewardPop", 0.9, 1.05)
	Haptics.play("notify", 0.5)
end

function v18.PodWarn(p, p2)
	p.dropPods:warn(p2, p.time)
end

function v18.PodLand(p, p2)
	p.dropPods:land(p2)
end

function v18.PodOpen(p, p2)
	p.dropPods:open(p2)
end

function v18.PodEnd(p, p2)
	p.dropPods:finish(p2)
end

function v18.Split(p, p2)
	p.dropPods:split(p2)
end

function v18.BurrowWarn(p, p2)
	p.burrows:warn(p2)
end

function v18.BurrowUp(p, p2)
	p.burrows:up(p2)
end

function v18.BurrowDown(p, p2)
	p.burrows:down(p2)
end

function v18.BurrowGone(p, p2)
	p.burrows:endWarn(p2.id)
end

function v18.EliteSplit(p, p2)
	if typeof(p2.x) == "number" and typeof(p2.y) == "number" then
		p.effects:ring(p2.x, p2.y, 40, Color3.fromRGB(255, 150, 50))
	end
end

function Match:bossBanner(p: string, p2: number, flag: boolean, p3: string?)
	local enemy = Enemies[p]

	if flag then
		self.hud:showBanner(`BLOOD MOON · {not enemy and "Boss" or enemy.name} appears!`, v.BLOOD_MOON_COLOR, 3.5, p3)

		self.hud:toast("Zombies run faster. Kills drop 2x diamonds!", v.BLOOD_MOON_COLOR)
	else
		self.hud:showBanner(`WAVE {p2} · {not enemy and "Boss" or enemy.name} appears!`, v.BOSS_COLOR, 3, p3)
	end

	Sounds.play("Boss")
	Haptics.play("alarm", 1)
	self:bossMusic(true)
end

function Match:bossMusic(flag: boolean)
	local bossMusic = self.map.bossMusic

	if flag then
		if not self.over and Music.has(bossMusic) then
			self.bossMusicOn = true
			self.bossMusicSeen = false
			self.bossMusicGoneAt = nil
			Music.play(bossMusic)
		end
	elseif self.bossMusicOn then
		self.bossMusicOn = false

		if not self.over then
			Music.play(self.map.music or "BattleMusic")
		end
	end
end

function Match:runEndSting()
	if not (self.runEndStung or self.rescue) then
		self.runEndStung = true
		Music.sting("VictorySting")
	end
end

function v18.DoorOpen(p, p2)
	local extra = p.mapView and p.mapView.extra

	if extra and extra.onDoorOpen then
		extra:onDoorOpen(p2)
	end
end

function v18:BossDoor(p)
	local pendingBoss = self.pendingBoss
	self.pendingBoss = nil

	if not self.over then
		local boss = p.boss or pendingBoss and pendingBoss.boss
		self:bossBanner(boss, not pendingBoss and 0 or pendingBoss.wave, pendingBoss ~= nil and pendingBoss.bloodMoon)
	end

	local extra = self.mapView and self.mapView.extra

	if extra and extra.onBossDoor then
		extra:onBossDoor(p)
	end
end

function v18.BossCall(object, data)
	if typeof(data) ~= "table" or typeof(data.x) ~= "number" or typeof(data.y) ~= "number" then
		return
	end

	if data.id then
		object.enemies:roar(data.id, Waves.bossCall.roar)
	end

	object.effects:pulse(data.x, data.y, 400, v.BOSS_CALL_COLOR, Waves.bossCall.roar)
	object:shake(10)
	Haptics.play("alarm", 0.6)
	object:screenFlash(v.BOSS_CALL_COLOR, 0.82, 0.25)

	if object.hud.bossCall then
		object.hud:bossCall()
	end

	Sounds.play("Abomination", 0.4, 0.75)
	Sounds.play("Boss", nil, 0.9)
	task.delay(0.1, function()
		if object.hud.banner.Parent then
			object.hud:showBanner("THE HORDE IS COMING!", v.BOSS_COLOR, 1.6, "The boss called for help. Finish it!")
		end
	end)
end

function Match:screenFlash(backgroundColor: Color3, alpha: number, length: number)
	self.callFlashAt = os.clock()
	self.callFlashSpec = { color = backgroundColor, alpha = alpha, length = length }

	if self.callFlash then
		self.callFlash.BackgroundColor3 = backgroundColor
	end
end

function Match:updateCallFlash()
	local callFlashAt = self.callFlashAt

	if not callFlashAt then
		return
	end

	local callFlashSpec = self.callFlashSpec
	local callFlash = self.callFlash

	if not callFlash then
		callFlash = Create("Frame", {
			Name = "BossCallFlash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = callFlashSpec.color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = self.view.gameGui
		})

		self.callFlash = callFlash
	end

	local v22 = (os.clock() - callFlashAt) / callFlashSpec.length

	if v22 >= 1 then
		self.callFlashAt = nil
		callFlash.BackgroundTransparency = 1
	else
		callFlash.BackgroundTransparency = callFlashSpec.alpha + (1 - callFlashSpec.alpha) * v22
	end
end

function v18.Tutorial(p, p2)
	if p.tutorial then
		p.tutorial:onEvent(p2)
	end
end

function Match:startRunHints()
	if not self.hints then
		self.hints = Hints.new(self, { full = true })
	end
end

local function showAchievement(p)
	local v22 = p.achievementQueue[1]

	if not v22 then
		return
	end

	p.hud:toast(`Achievement: {v22}`, v.CLEAR_COLOR)
	Sounds.play("LevelUp", 0.6)
	Haptics.play("notify", 0.5)
	task.delay(1.6, function()
		table.remove(p.achievementQueue, 1)
		showAchievement(p)
	end)
end
function v18:Achievement(data)
	if typeof(data) ~= "table" or typeof(data.text) ~= "string" then
		return
	end

	self.achievementQueue = self.achievementQueue or {}
	local v22

	if typeof(data.id) == "string" then
		v22 = Achievements.byId[data.id] or nil
	end

	local v23

	if v22 and typeof(data.tier) == "number" then
		v23 = v22.tiers[data.tier] or nil
	end

	local v24 = (not v23 or typeof(v23.stars) ~= "number") and 1 or v23.stars
	table.insert(self.achievementQueue, `{data.text}!  +{v24} {v24 == 1 and "star" or "stars"}`)

	if #self.achievementQueue == 1 then
		showAchievement(self)
	end
end

function v18.Goal(p, p2)
	if typeof(p2) ~= "table" or typeof(p2.text) ~= "string" then
		return
	end

	task.delay(1.6, function()
		if not p.hud.banner.Parent then
			return
		end

		p.hud:showBanner("GOAL COMPLETE!", v.CLEAR_COLOR, 2.5)
		local hud = p.hud
		local v22

		if p2.money then
			v22 = `{p2.text}  ·  +{withCommas(p2.money)} money`
		else
			v22 = p2.text
		end

		hud:toast(v22, v.CLEAR_COLOR)

		Sounds.play("LevelUp", 0.9)
		Haptics.play("notify", 0.8)
	end)
end

function v18.Invite(p, p2)
	if typeof(p2) ~= "table" or typeof(p2.money) ~= "number" then
		return
	end

	task.delay(1.6, function()
		if not p.hud.banner.Parent then
			return
		end

		p.hud:showBanner("FRIEND BONUS!", v.CLEAR_COLOR, 2.5)
		local v22 = `You and your friend both get +{withCommas(p2.money)} money`

		if typeof(p2.costume) == "string" then
			v22 ..= `  ·  New look: {p2.costume}`
		end

		p.hud:toast(v22, v.CLEAR_COLOR)
		Sounds.play("LevelUp", 0.9)
		Haptics.play("notify", 0.8)
	end)
end

function v18.HolidayTokens(object, data)
	if typeof(data) ~= "table" or typeof(data.amount) ~= "number" then
		return
	end

	task.delay(1.6, function()
		if not object.hud.banner.Parent then
			return
		end

		if data.amount <= 0 then
			if data.capped then
				object.hud:toast("Today's Gingerbread from matches is full! More tomorrow", HolidayDeco.TOKEN_COLOR)
			end
		else
			local v22 = `+{withCommas(data.amount)} Gingerbread`

			if data.capped then
				v22 ..= "  ·  Today's max reached"
			elseif typeof(data.total) == "number" and data.total > data.amount then
				v22 ..= `  ·  {withCommas(data.total)} this match`
			end

			object.hud:toast(v22, HolidayDeco.TOKEN_COLOR)
			local shooterPosition, v23 = object:shooterPosition(object.slot)

			if shooterPosition and v23 then
				local effects = object.effects
				local v24 = {
					icon = not Kit.hasIcon(HolidayDeco.TOKEN_ICON) and "star" or HolidayDeco.TOKEN_ICON,
					color = 0,
					x = 0,
					y = 0,
					size = 44,
					vy = -30,
					drag = 1.2,
					life = 1.3
				}
				local color

				if Kit.hasIcon(HolidayDeco.TOKEN_ICON) then
					color = Color3.new(1, 1, 1)
				else
					color = HolidayDeco.TOKEN_COLOR
				end

				v24.color = color
				v24.x = shooterPosition
				v24.y = v23 - 84
				effects:glyph(v24)

				object.effects:word({
					text = `+{data.amount}`,
					x = shooterPosition + 38,
					y = v23 - 86,
					size = 34,
					color = HolidayDeco.TOKEN_COLOR,
					vy = -30,
					drag = 1.2,
					life = 1.3
				})
			end

			Sounds.play("Buy", 0.8, 1.15)
		end
	end)
end

function v18:SkipVotes(p)
	if p.fast ~= self.fast then
		if p.fast then
			self.hud:showBanner("Skip on! Waves keep coming nonstop", v.ALERT_COLOR, 2)
		else
			self.hud:toast("Skip off")
		end

		self.fast = p.fast
	end

	self.hud:setSkipVotes(p, self.slot)
end

function v18.Projectile(p, p2)
	p.hazards:onProjectile(p2)
	p.enemies:onSpit(p2.x, p2.y)
end

function v18.ProjectileEnd(p, p2)
	p.hazards:onProjectileEnd(p2)
end

function v18.Arc(object, data)
	object.enemies:noteShock(data.points)
	local clone5 = table.clone(data.points)

	for i = 2, #clone5, 2 do
		clone5[i] -= 14
	end

	local look = data.look

	if data.tesla then
		local viewAt = object.structures:viewAt(data.points[1], data.points[2])
		local v22

		if viewAt and viewAt.orbHeight then
			v22 = viewAt.orbHeight
		else
			v22 = (look == "shock" or look == "fortress" or look == "surge") and 20 or StructureViews.TESLA_ORB_HEIGHT
		end

		clone5[2] -= v22 - 14
	end

	local keep = object.otherFx:keep(data.slot, (data.tesla or data.fork) and "gear" or "gun")

	if keep then
		object.effects:arc(clone5, look and v20[look])
	end

	if data.fork then
		return
	end

	local fx = object.pixel and object.pixel.fx

	if data.static and fx and keep then
		for i = 3, #clone5 - 1, 2 do
			fx:play("fx_static", clone5[i], clone5[i + 1], { z = 6 })
		end
	end

	local volumeAt = object:volumeAt(clone5[1], clone5[2])

	if data.tesla then
		Sounds.play("TeslaZap", volumeAt)
	else
		Sounds.play("Laser", volumeAt * 0.5, 1.5)
	end
end

function v18.Zone(p, p2)
	p.hazards:onZone(p2)
end

function v18.ZoneEnd(p, p2)
	p.hazards:onZoneEnd(p2)
end

function v18.Pool(p, p2)
	p.hazards:onPool(p2)
end

function v18.Cloud(p, p2)
	p.hazards:onCloud(p2)
end

function v18.CloudEnd(p, p2)
	p.hazards:onCloudEnd(p2)
end

function v18.Telegraph(p, p2)
	p.hazards:onTelegraph(p2)
end

function v18.BossLeap(p, p2)
	p.bossViews:onLeap(p2)
end

function v18.WreckerPoke(p, p2)
	p.bossViews:onPoke(p2)
end

function v18.WreckerSlam(p, p2)
	p.bossViews:onSlam(p2)
end

function v18.WreckerHit(p, p2)
	p.bossViews:onWreckerHit(p2)
end

function v18.WreckerStagger(p, p2)
	p.bossViews:onStagger(p2)
end

function v18.Pushed(p, p2)
	p.bossViews:onPushed(p2)
end

function v18.SandCast(p, p2)
	p.bossViews:onSandCast(p2)
end

function v18.SandWave(p, p2)
	p.bossViews:onSandWave(p2)
end

function v18.SandHit(p, p2)
	p.bossViews:onSandHit(p2)
end

function v18.SandWaveEnd(p, p2)
	p.bossViews:onSandWaveEnd(p2)
end

function v18.Lunge(p, p2)
	p.scrapViews:onLunge(p2)
end

function v18.Lob(p, p2)
	p.scrapViews:onLob(p2)
end

function v18.PlateDrop(p, p2)
	p.scrapViews:onPlateDrop(p2)
end

function v18.DumpsterBreak(p, p2)
	p.scrapViews:onDumpsterBreak(p2)
end

function v18.Oil(p, p2)
	p.hazards:onOil(p2)
end

function v18.OilEnd(p, p2)
	p.hazards:onOilEnd(p2)
end

function v18.NewHorde(p, p2)
	local v22

	if typeof(p2) == "table" then
		v22 = p2.set == 3
	else
		v22 = false
	end

	if v22 and not (p.pixel and p.pixel:isArt("zombie_Mummy")) then
		return
	end

	local color

	if v22 then
		color = Color3.fromRGB(240, 205, 130)
	else
		color = Color3.fromRGB(127, 220, 190)
	end

	task.delay(1.2, function()
		if p.hud then
			p.hud:showBanner("NEW HORDE!", color, 1.6)
		end
	end)
end

function v18.Burst(p, data)
	p.effects:burst(data.x, data.y, data.radius, data.color)
end

function v18.Downed(data, p)
	Sounds.play("Downed", p.slot == data.slot and 1 or 0.6)

	if p.slot == data.slot then
		Haptics.play("down", 1)
	end

	if p.slot ~= data.slot then
		data.hud:showBanner(`{data.players:getName(p.slot)} is down! Back next wave`, v.ALERT_COLOR)
	end
end

function v18.CardOpen(object, p)
	object:openCardWindow(p)
end

function v18.CardStatus(p, p2)
	p.cardPicker:setStatus(p2)
end

function v18.CardGo(object, p)
	object:setCardBuilds(p.builds)
	object.cardPicker:go(p)
	local fx = object.pixel and object.pixel.fx
	local v22

	if fx then
		v22 = p.picks
	end

	for k, v23 in v22 or {} do
		local slot = tonumber(k)
		local v24 = slot and object.players.views[slot]

		if not (v24 and v24.x) then
			continue
		end

		local entry = fx:play(`icon_pcard_{v23}`, v24.x, v24.y - 100, { loop = true, z = 9 })

		if entry then
			table.insert(object.cardPops, { entry = entry, slot = slot, age = 0 })
		end
	end
end

function v18:Overdrive(p)
	if p.on == nil then
		self.titan:overdrive(p.slot)
		return
	end

	if p.slot ~= self.slot then
		return
	end

	self.overdriveOn = p.on == true
	Cards.applyTo(self.cardStats, self.cardLevels, {
		adrenaline = self.adrenalineOn,
		overdrive = self.overdriveOn
	})
end

function v18.Pause(p, p2)
	p.soloPause:onPause(p2)
end

function v18.PauseCount(p, p2)
	p.soloPause:onCount(p2)
end

function v18.PauseEnd(p)
	p.soloPause:onEnd()
end

function v18.PauseDenied(p, p2)
	p.soloPause:onDenied(p2)
end

function v18.PauseOff(p)
	p.soloPause:onOff()
end

function v18:ComboHold(p)
	local comboHold = self.comboHold
	self.comboHold = p.on == true

	if comboHold and not self.comboHold then
		self.hud:refillCombo()
	end
end

function Match:updateFireHops(p: number)
	local fireHops = self.fireHops

	if #fireHops == 0 then
		return
	end

	local fx = self.pixel.fx

	for i = #fireHops, 1, -1 do
		local fireHop = fireHops[i]
		fireHop.age += p
		local v22 = fireHop.age / 0.22

		if v22 >= 1 then
			fx:stop(fireHop.entry)
			fireHops[i] = fireHops[#fireHops]
			fireHops[#fireHops] = nil
		else
			local v23 = math.sin(v22 * 3.141592653589793) * 18
			fx:move(
				fireHop.entry,
				fireHop.x1 + (fireHop.x2 - fireHop.x1) * v22,
				fireHop.y1 + (fireHop.y2 - fireHop.y1) * v22 - 26 - v23
			)
		end
	end
end

function v18.Thorns(p, p2)
	local fx = p.pixel and p.pixel.fx

	if fx then
		fx:play("fx_thorns", p2.x, p2.y - 26, { z = 7 })
	end
end

function Match:gearDefFor(p: number, p2: string)
	return self.structures:defOf(p2, p)
end

local object = setmetatable({}, { __mode = "k" })
function Match:stormStarOf(p: number)
	local gearDefFor = self:gearDefFor(p, "ShurikenStorm")

	if not gearDefFor or gearDefFor == Gear.ShurikenStorm then
		return v4
	end

	local v22 = object[gearDefFor]

	if v22 then
		return v22
	end

	v22 = table.clone(v4)
	local speed = gearDefFor.speed
	local range = gearDefFor.range
	v22.speed = speed
	v22.range = range

	if gearDefFor.mastery and gearDefFor.mastery.bigStars then
		v22.projectile = { icon = "stormStar", pixel = "stormStarBig", size = 36, spin = 1080 }
	end

	object[gearDefFor] = v22

	return v22
end

local function masterySparkle(object2, x2: number, p: number)
	local fx = object2.pixel and object2.pixel.fx

	if not (fx and fx:play("fx_mastery_sparkle", x2, p, { z = 7 })) then
		object2.effects:sparks(x2, p, 0, v.MASTERY_GOLD, 6)
	end
end

function v18.DevLineup(p, p2)
	p.structures:devLineup(p2.list)

	for _, item in p2.list do
		local tree = Mastery.treeOf(item.class)
		local v22 = item.picks and next(item.picks)
		local v23 = tree and v22 and tree.byId[v22]
		local v24 = Gear[item.gear]
		local v25 = {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(item.x, item.y + 34),
			Size = UDim2.fromOffset(170, 20),
			BackgroundTransparency = 1,
			Text = 0,
			TextColor3 = 0,
			TextStrokeTransparency = 0.2,
			TextSize = 15,
			FontFace = 0,
			ZIndex = 50,
			Parent = 0
		}
		local text

		if v23 then
			text = v23.name
		else
			text = `{v24 and v24.name or item.gear} (normal)`
		end

		v25.Text = text
		local textColor

		if v23 then
			textColor = v.MASTERY_GOLD
		else
			textColor = Color3.new(1, 1, 1)
		end

		v25.TextColor3 = textColor

		v25.FontFace = Style.font.heavy

		v25.Parent = p.view.layers.Text
		Create("TextLabel", v25)
	end
end

function v18.Tripwire(object2, data)
	if not object2:shotOnScreen(data.x, data.y, 0, 0) then
		return
	end

	for _, v22 in data.ids or {} do
		local view = object2.structures.views[v22]

		if not (view and view.x) then
			continue
		end

		local v23 = view.y - 14
		object2.effects:arcPiece(data.x, data.y, view.x, v23, v.MASTERY_GOLD, 3, 0.3)
		masterySparkle(object2, view.x, v23)
	end
end

function v18.Famous(object2, p)
	local view = object2.structures.views[p.id]

	if view and view.x and object2:shotOnScreen(view.x, view.y, 0, 0) then
		masterySparkle(object2, view.x, view.y - 14)
	end
end

function v18.Refund(p, data)
	if data.slot == p.slot and (data.amount or 0) > 0 then
		p.effects:diamondPopup(data.x, data.y, data.amount)
	end
end

function v18.Rebuilt(p, p2)
	v18.Famous(p, p2)
end

function Match:updateCardPops(p: number)
	local cardPops = self.cardPops

	if #cardPops == 0 then
		return
	end

	local fx = self.pixel.fx

	for i = #cardPops, 1, -1 do
		local cardPop = cardPops[i]
		cardPop.age += p
		local view = self.players.views[cardPop.slot]

		if cardPop.age >= 1.4 or not (view and view.x) then
			fx:stop(cardPop.entry)
			cardPops[i] = cardPops[#cardPops]
			cardPops[#cardPops] = nil
		else
			local v22 = math.min(cardPop.age / 0.15, 1) * 26 + math.sin(cardPop.age * 6) * 4
			fx:move(cardPop.entry, view.x, view.y - 100 - v22)
		end
	end
end

function v18.CardEnd(object2, p)
	if object2.cardWindow == nil or p.id == nil or object2.cardWindow.id == nil or object2.cardWindow.id == p.id then
		object2:closeCardWindow()
	end
end

function v18.CardJoin(p, p2)
	local names = {}

	for _, name in p2.cards or {} do
		local v22 = Cards.byId[name]

		if v22 then
			name = v22.name
		end

		table.insert(names, name)
	end

	if #names > 0 then
		local v22 = #names == 1 and "card" or "cards"
		p.hud:toast(`You got {#names} {v22}: {table.concat(names, ", ")}`)
	end
end

function v18.CardBuilds(object2, p)
	object2:setCardBuilds(p.builds)
end

function v18.CardAirStrike(p, p2)
	p.airStrikes:support(p2)
end

function v18:TimeWarp(data)
	self.warpStart = self.time
	self.warpUntil = self.time + (data.time or 0)
	self.warpScaleValue = data.scale or 1
	self.warpLag = SnapLerp.delay()
	local v22 = data.slot and self.players.views[data.slot]
	local fx = self.pixel and self.pixel.fx

	if fx and v22 and v22.x then
		fx:play("fx_time_burst", v22.x, v22.y - 26, { z = 8, scale = 2 })
	end

	Sounds.play(Sounds.has("TimeWarpStart") and "TimeWarpStart" or "Ping", 0.6, 0.5)
	Haptics.play("notify", 0.5)

	if data.slot and data.slot ~= self.slot then
		self.hud:toast(`{self.players:getName(data.slot)} slowed time!`, Cards.rarities.Legendary.color)
	end
end

function v18:TimeWarpEnd()
	self.warpUntil = self.time
	self.warpScaleValue = 1
end

function v18:CardBounce(data)
	local gunOfSlot = self:gunOfSlot(data.s)

	if not gunOfSlot or gunOfSlot.flame or gunOfSlot.beam then
		return
	end

	local v22 = -(gunOfSlot.muzzleHeight or Player.muzzleHeight)
	local x2 = data.x
	local v23 = data.y - v22

	if self:shotOnScreen(x2, v23, data.a, 220) then
		self.bullets:spawn(x2, v23, data.a, gunOfSlot, nil, 220, nil, nil, v22, data.s)

		if data.s == self.slot then
			local now = os.clock()
			self.bounceChain = not (now - self.bounceAt <= 0.4) and 0 or self.bounceChain + 1
			self.bounceAt = now
			Sounds.play(
				Sounds.has("PinballBounce") and "PinballBounce" or "PierceDing",
				0.7,
				math.min(self.bounceChain, 8) * 0.07 + 1
			)
		end

		local fx = self.pixel and self.pixel.fx

		if not (fx and fx:play("fx_ricochet_spark", x2, v23, { z = 7 })) then
			self.effects:sparks(x2, v23, data.a, v.CARD_BOUNCE_SPARK, 4)
		end
	end
end

function v18.PerkIce(object2, p)
	if typeof(p.ids) == "table" and typeof(p.time) == "number" then
		object2.enemies:perkIce(p.ids, p.time)

		for i = 1, math.min(#p.ids, 10) do
			local position, v22 = object2.enemies:positionOf(p.ids[i])

			if not (position and v22 and object2:shotOnScreen(position, v22, 0, 60)) then
				continue
			end

			object2:frostFlake(position, v22 - 24, 46)
			object2:frostFlake(position, v22 - 10, 46)
		end
	end
end

function Match:frostFlake(p: number, p2: number, p3: number)
	local v22 = math.random() * 3.141592653589793 * 2
	self.frostViews:snowFlake(p, p2, math.cos(v22) * p3, math.sin(v22) * p3 * 0.6 - 18, 0.45 + math.random() * 0.3)
end

function v18.PerkArc(object2, p)
	if typeof(p.list) ~= "table" then
		return
	end

	local v22 = LowEnd.pick(v21[1], v21[2], v21[3])
	local maxValue = 0

	for _, item in p.list do
		if not object2:shotOnScreen(item[1], item[2], 0, 180) then
			continue
		end

		object2.enemies:noteShock(item)

		for i = 3, #item - 1, 2 do
			object2.enemies:zapAt(item[i], item[i + 1])

			if not (v22 > 0) then
				continue
			end

			v22 -= 1
			object2.effects:arc({
				item[1],
				item[2] - 14,
				item[i],
				item[i + 1] - 14
			}, "fx_arc", v.PERK_ARC, 4, 30, true)
		end

		maxValue = math.max(maxValue, object2:volumeAt(item[1], item[2]))
	end

	if maxValue > 0 then
		Sounds.play("TeslaZap", maxValue * 0.5)
	end
end

function v18.CardDrill(object2, data)
	local gunOfSlot = object2:gunOfSlot(data.s)
	local muzzleHeight

	if gunOfSlot then
		muzzleHeight = gunOfSlot.muzzleHeight or Player.muzzleHeight
	else
		muzzleHeight = Player.muzzleHeight
	end

	local x2 = data.x
	local v22 = data.y + muzzleHeight

	if not object2:shotOnScreen(x2, v22, 0, 0) then
		return
	end

	local fx = object2.pixel and object2.pixel.fx

	if not (fx and fx:play("fx_drill_spark_" .. math.clamp(data.n or 1, 1, 3), x2, v22, { z = 7 })) then
		object2.effects:sparks(x2, v22, 0, v.DRILL_SPARK, 2 + (data.n or 1))
	end
end

function v18.CardLink(data, data2)
	local muzzleHeight = Player.muzzleHeight
	local fx = data.pixel and data.pixel.fx
	local entry = data2.fire and fx and #data.fireHops < 16 and fx:play("fx_fire_hop", data2.x1, data2.y1 - 26, {
		loop = true,
		z = 7,
		flipped = data2.x2 < data2.x1
	})

	if entry then
		table.insert(data.fireHops, {
			entry = entry,
			x1 = data2.x1,
			y1 = data2.y1,
			x2 = data2.x2,
			y2 = data2.y2,
			age = 0
		})

		return
	end

	local v22 = fx and fx:traceLine(data2.x1, data2.y1 + muzzleHeight, v.CARD_LINK_COLOR)

	if not v22 then
		data.effects:arcPiece(
			data2.x1,
			data2.y1 + muzzleHeight,
			data2.x2,
			data2.y2 + muzzleHeight,
			v.CARD_LINK_COLOR,
			3,
			0.15
		)
		return
	end

	fx:traceTo(v22, data2.x2, data2.y2 + muzzleHeight)
	fx:traceEnd(v22, 0.2)
	fx:play("fx_overkill_hit", data2.x2, data2.y2 + muzzleHeight, { z = 7 })
end

function v18.Pull(p, p2)
	p.hazards:onPull(p2)
end

function v18.TimeSlow(object2, data)
	local fx = object2.pixel and object2.pixel.fx

	if fx then
		fx:play("fx_time_burst", data.x, data.y - 26, { z = 8, scale = 2 })
	end

	object2.effects:ring(data.x, data.y, data.r, v.TIME_COLOR)
	object2.effects:ring(data.x, data.y, data.r * 0.6, v.TIME_COLOR)
	Sounds.play("Ping", object2:volumeAt(data.x, data.y), 0.6)
end

function v18.SkillHeal(p, p2)
	local view = p.players.views[p2.slot]

	if view and view.x then
		p.effects:healPlus(view.x, view.y, 2)
	end
end
v18.CardHeal = v18.SkillHeal

function v18.SquadWait(p, data)
	if data.done then
		p.hud:setSquadWait(nil)
	else
		p.hud:setSquadWait(data.shown, data.total)
	end
end

function v18.Shield(p, p2)
	p.players:setShield(p2.slot, p.time + (p2.grace or 0))
end

function v18.Revived(object2, data)
	local grace = data.grace or 0
	object2.players:setShield(data.slot, object2.time + grace)

	if data.instant then
		local view = object2.players.views[data.slot]

		if view then
			local radius = data.radius or 260
			object2.effects:ring(view.x, view.y, radius, v.REVIVE_RING)
			object2.effects:ring(view.x, view.y, radius * 0.6, Color3.new(1, 1, 1))
		end

		Sounds.play(
			"Shockwave",
			data.slot == object2.slot and 1 or object2:volumeAt(view and view.x or 0, view and view.y or 0)
		)
	end

	if data.slot == object2.slot then
		Haptics.play("notify", 0.8)

		if data.instant then
			local v22

			if data.by == nil then
				v22 = false
			else
				v22 = data.by ~= object2.slot
			end

			local v23 = not v22 and "" or ` by {object2.players:getName(data.by)}`

			if data.npc then
				object2.hud:showBanner("Back on your feet!", v.REVIVE_COLOR, 1.8)
			elseif data.saved then
				object2.hud:showBanner("Back up! Keep shooting!", v.REVIVE_COLOR, 2)

				if object2.shootHint then
					object2.shootHint:rearm()
				end
			else
				object2.hud:showBanner(`Revived{v23}! Invincible for {math.floor(grace + 0.5)}s`, v.REVIVE_COLOR, 1.8)
			end

			object2.hud:addBuff("ReviveShield", grace, false, "shield")

			if v22 then
				object2.hud:flashTint(v.HEAL_TINT, 0.55)
			end

			Sounds.play("Buff")
			object2:shake(6)
		else
			object2.hud:showBanner("Revived!", v.REVIVE_COLOR, 1.5)
		end
	end
end

function v18.VentPuff(p, data)
	p.structures:ventPuff(data.id, data.range, data.interval, data.side)
end

function v18.Field(object2, data)
	local v22 = {
		x = data.x,
		y = data.y,
		radius = data.radius,
		look = data.look,
		untilTime = object2.time + data.duration,
		snowAt = 0
	}

	if data.look == "frost" then
		v22.floor = object2:floorRing(data.x, data.y, data.radius, v2)
		local fx = object2.pixel and object2.pixel.fx

		if v22.floor and fx then
			local floor = v22.floor
			local v23 = math.clamp(
				math.round(3.141592653589793 * (floor.radius / floor.unit) ^ 2 * floor.ratio / 300),
				2,
				12
			)
			local v24 = math.random() * 3.141592653589793 * 2
			v22.cracks = {}

			for i = 1, v23 do
				local v25 = floor.radius * 0.8 * math.sqrt((i - 0.5) / v23)
				local v26 = v24 + i * 2.39996
				local v27 = fx:play(
					"fx_frost_crack",
					data.x + math.cos(v26) * v25,
					data.y + math.sin(v26) * v25 * floor.ratio,
					{
						loop = true,
						first = math.random(1, 3),
						count = 1,
						layer = "Aura",
						z = 4
					}
				)

				if not v27 then
					break
				end

				table.insert(v22.cracks, v27)
			end

			v22.glintAt = 0
		end
	end

	if data.look == "snow" then
		v22.fade = data.fade or 0
		local fx = object2.pixel and object2.pixel.fx

		local fieldName = data.radius < 100
			and fx
			and object2.pixel.sprites:get("fx_frost_flake_field_s")
			and "fx_frost_flake_field_s"
			or "fx_frost_flake_field"

		local v23 = fx and object2.pixel.sprites:get(fieldName)

		if v23 then
			local v24 = v23.frames and v23.frames[1]
			local v25 = (v24 and v24[3] or 32) * object2.pixel.sprites.unit
			local scale = math.max(1, (math.round(data.radius * 2 / math.max(1, v25))))
			local v26 = object2.pixel.sprites:get(fieldName .. "_in")

			if v26 then
				v22.fieldName = fieldName
				v22.scale = scale
				v22.entry = fx:play(fieldName .. "_in", data.x, data.y, {
					layer = "Marks",
					z = 2,
					scale = scale,
					always = true
				})

				v22.loopAt = object2.time + #v26.frames / (v26.fps or 12)
				v22.outAt = v22.untilTime - 0.3
				local glowHolder = Create("Frame", {
					Position = UDim2.fromScale(data.x, data.y),
					Size = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
					ZIndex = 1,
					Parent = object2.view.layers.Marks
				})

				local glow = Glow.attach(glowHolder, "frostField", 1, v.SNOW_GLOW_COLOR)

				if glow then
					local v27 = data.radius * 2 * 1.1
					glow.Size = UDim2.fromOffset(v27, v27 * 0.55)
					v22.glow = glow
				end

				v22.glowHolder = glowHolder
			else
				v22.entry = fx:play(fieldName, data.x, data.y, {
					layer = "Marks",
					z = 2,
					scale = scale,
					life = data.duration,
					fade = v22.fade,
					always = true
				})
			end
		end

		if not v22.entry then
			v22.floor = object2:floorRing(data.x, data.y, data.radius, v3)
			v22.snowFall = true
		end

		object2.fields[data.id] = v22
	else
		object2.effects:ring(data.x, data.y, data.radius, v.ICE_COLOR)
		object2.fields[data.id] = v22
	end
end

function v18.FieldEnd(p, p2)
	local field = p.fields[p2.id]

	if field then
		field.untilTime = 0
	end
end

function Match:updateFields()
	local fx = self.pixel and self.pixel.fx

	for k, field in self.fields do
		if self.time >= field.untilTime then
			if field.entry and fx then
				fx:stop(field.entry)
			end

			if field.glowHolder then
				field.glowHolder:Destroy()
				field.glowHolder = nil
			end

			if field.floor then
				self:dropFloorRing(field.floor)
			end

			for _, v22 in field.cracks or {} do
				fx:stop(v22)
			end

			self.fields[k] = nil
		elseif field.fieldName and fx then
			if field.outAt and self.time >= field.outAt then
				field.outAt = nil
				field.loopAt = nil
				fx:stop(field.entry)
				field.entry = fx:play(field.fieldName .. "_out", field.x, field.y, {
					layer = "Marks",
					z = 2,
					scale = field.scale,
					always = true
				})

				if field.glowHolder then
					field.glowHolder:Destroy()
					field.glowHolder = nil
					field.glow = nil
				end
			elseif field.loopAt and self.time >= field.loopAt then
				field.loopAt = nil
				fx:stop(field.entry)
				field.entry = fx:play(field.fieldName, field.x, field.y, {
					layer = "Marks",
					z = 2,
					scale = field.scale,
					loop = true,
					always = true
				})
			end

			if field.outAt then
				self.frostViews:fieldSnow(field)
			end

			if field.glow then
				local alpha = Glow.KINDS.frostField.alpha
				field.glow.ImageTransparency = not Glow.enabled() and 1
					or alpha + math.sin(self.time * 3.141592653589793 * 2 / 0.67) * 0.08
			end
		elseif field.glintAt and fx and self.time >= field.glintAt then
			field.glintAt = self.time + 0.16
			local floor = field.floor
			local v22 = math.random() * 3.141592653589793 * 2
			local v23 = floor.radius * 0.85 * math.sqrt((math.random()))
			fx:play("fx_frost_glint", field.x + math.cos(v22) * v23, field.y + math.sin(v22) * v23 * floor.ratio, {
				layer = "Aura",
				z = 5
			})
		elseif field.snowFall then
			local v22 = field.untilTime - self.time

			if field.fade > 0 and v22 < field.fade and field.floor then
				local fadeStep = math.ceil((1 - v22 / field.fade) * 3)

				if fadeStep ~= field.fadeStep then
					field.fadeStep = fadeStep
					local v23 = fadeStep / 4

					for _, folder in field.floor.parts do
						for _, image in folder:GetDescendants() do
							if image:IsA("ImageLabel") then
								image.ImageTransparency = v3.fill + (1 - v3.fill) * v23
							end
						end

						if folder:IsA("ImageLabel") then
							folder.ImageTransparency = v3.fill + (1 - v3.fill) * v23
						end
					end
				end
			end

			if self.time >= field.snowAt then
				field.snowAt = self.time + 0.35
				local v23 = math.random() * 3.141592653589793 * 2
				local v24 = field.radius * math.sqrt((math.random()))
				self.effects:snowDrift(field.x + math.cos(v23) * v24, field.y + math.sin(v23) * v24 * 0.75)
			end
		elseif field.look == "blizzard" and self.time >= field.snowAt then
			field.snowAt = self.time + 0.2
			local v22 = math.random() * 3.141592653589793 * 2
			local v23 = field.radius * math.sqrt((math.random()))
			self.effects:snowDrift(field.x + math.cos(v22) * v23, field.y + math.sin(v22) * v23 * 0.7)
		end
	end
end

function v18.IceShards(p, data)
	local fx = p.pixel and p.pixel.fx

	if not (fx and fx:play("fx_ice_shards", data.x, data.y, { z = 4 })) then
		p.effects:shards(data.x, data.y, 30, v.ICE_COLOR)
	end

	local to = data.to or {}

	for i = 1, #to - 1, 2 do
		p.effects:arcPiece(data.x, data.y - 10, to[i], to[i + 1] - 10, v.ICE_COLOR, 2, 0.12)
	end
end

function v18.IceFlower(p, p2)
	local fx = p.pixel and p.pixel.fx

	if not (fx and fx:play("fx_ice_flower", p2.x, p2.y, { z = 4 })) then
		p.effects:ring(p2.x, p2.y, 60, v.ICE_COLOR)
	end
end

function v18.IceShell(p, p2)
	local fx = p.pixel and p.pixel.fx

	if not fx then
		return
	end

	for _, v22 in p2.ids or {} do
		local view = p.enemies.views[v22]

		if view and view.shown ~= false then
			fx:play("fx_ice_shell", view.x, view.y, { life = 1.2, z = 3 })
		end
	end
end

function v18.FreezePulse(p, p2)
	local view = p.structures.views[p2.id]

	if view then
		p.effects:ring(view.x, view.y, p2.radius, v.ICE_COLOR)
		p.effects:snowBurst(view.x, view.y - 20, p2.radius * 0.6, 6)
	end
end

local v22 = {
	{ name = "fx_coldheart_back", layer = "Aura", z = 4 },
	{ name = "fx_coldheart_front", layer = "Effects", z = 2 }
}

function v18.ColdHeart(data, p)
	local view = data.players:getView(p.slot)
	local fx = data.pixel and data.pixel.fx

	if not (view and fx) then
		return
	end

	local untilTime = data.time + p.time

	for _, v23 in v22 do
		local entry = fx:play(v23.name, view.x, view.y, {
			loop = true,
			layer = v23.layer,
			z = v23.z
		})

		if entry then
			table.insert(data.followFx, {
				entry = entry,
				slot = p.slot,
				untilTime = untilTime,
				lift = 0,
				ending = { name = `{v23.name}_end`, layer = v23.layer, z = v23.z }
			})
		end
	end
end

function v18.CloudMove(p, p2)
	p.hazards:onCloudMove(p2)
end

function v18.MedBeam(object2, data)
	local medBeam, v23, v24 = object2.structures:medBeam(data.id, data.slot, data.structure)

	if not medBeam then
		return
	end

	object2.effects:healPlus(medBeam, v23, 1)

	local view = object2.structures.views[data.id]

	if view and (data.slots or data.revive) then
		local v25 = view.y - (view.beamY and -view.beamY or 30)

		for k, v26 in data.slots or { data.slot } do
			if not (k > 1 or data.revive) then
				continue
			end

			local view2 = object2.players:getView(v26)

			if view2 then
				object2.effects:arcPiece(view.x, v25, view2.x, view2.y - 34, v.HEAL_COLOR, data.revive and 8 or 4, 0.35)
			end
		end
	end

	if v24 then
		Sounds.play("MedBeam", object2:volumeAt(medBeam, v23))
	end
end

function v18.Heal(object2, data)
	local v23 = Gear[data.gear]
	local v24 = if v23 then v23.color else v.HEAL_COLOR
	local v25 = data.look == "echo"

	if v25 then
		object2.effects:ring(data.x, data.y, data.radius * 0.6, v24)
		object2.effects:plusBurst(data.x, data.y - 34, data.radius * 0.6, 4)
	else
		object2.effects:ring(data.x, data.y, data.radius, v24)
		object2.effects:ring(data.x, data.y, data.radius * 0.5, Color3.new(1, 1, 1))

		if data.look == "wave" then
			object2.effects:ring(data.x, data.y, data.radius * 1.15, v24)
			object2.effects:ring(data.x, data.y, data.radius * 0.8, v24)
		end

		object2.effects:plusBurst(data.x, data.y - 34, data.radius, 10)
	end

	local healed = data.healed or {}

	for i = 1, #healed - 1, 2 do
		local view = object2.players:getView(healed[i])
		local v26 = healed[i + 1]

		if not (view and v26 > 0) then
			continue
		end

		object2.effects:damageNumber(view.x, view.y - 66, v26, v.HEAL_COLOR, "+")
		object2.effects:healPlus(view.x, view.y - 34, 3)

		if healed[i] ~= object2.slot or v25 then
			continue
		end

		object2.hud:flashTint(v.HEAL_TINT, 0.4)
	end

	Sounds.play("Buff", object2:volumeAt(data.x, data.y) * (v25 and 0.45 or 1), v25 and 1.6 or 1.35)
end

function v18.Defib(object2, data)
	local v23 = Gear[data.gear]
	local v24 = if v23 then v23.color else v.REVIVE_RING
	local volumeAt = object2:volumeAt(data.x1, data.y1)
	local target = data.target or data.heal or data.slot
	local x2 = data.x2 or data.x1
	local y2 = data.y2 or data.y1

	if target == data.slot then
		object2.effects:ring(x2, y2, 80, v24)
		object2.effects:ring(x2, y2, 50, Color3.new(1, 1, 1))
	else
		object2.effects:arc({
			data.x1,
			data.y1 - 30,
			x2,
			y2 - 30
		})
		object2.effects:ring(x2, y2, 70, v24)
	end

	object2.effects:bigPlus(x2, y2 - 34 - 18, 44)
	object2.effects:healPlus(x2, y2 - 34, 4)

	if data.phoenix then
		local fx = object2.pixel and object2.pixel.fx

		if not (fx and fx:play("fx_phoenix", x2, y2 - 34 - 30, { z = 6 })) then
			object2.effects:ring(x2, y2, 110, v.REVIVE_RING)
		end
	end

	if data.heal then
		local shield = data.shield or 0

		if shield > 0 then
			object2.players:setShield(data.heal, object2.time + shield)
		end

		if (data.amount or 0) > 0 then
			object2.effects:damageNumber(x2, y2 - 66, data.amount, v.HEAL_COLOR, "+")
		end

		if data.heal == object2.slot then
			if shield > 0 then
				object2.hud:addBuff("ReviveShield", shield, false, "shield")
			end

			local v25 = data.slot == object2.slot and "Full health!"
				or `Healed by {object2.players:getName(data.slot)}!`
			local hud = object2.hud

			if shield > 0 then
				v25 ..= " Shielded"
			end

			hud:showBanner(v25, v.HEAL_COLOR, 1.2)
			object2.hud:flashTint(v.HEAL_TINT, 0.55)
		end
	end

	Sounds.play("Defib", volumeAt)
end

function v18.SpeedBoost(data, data2)
	if data2.slot == data.slot then
		data.localPlayer:setSpeedScale(1 + data2.speed, data.time + data2.duration)
	end

	if data2.look == "none" then
		return
	end

	if data2.look == "shadow" then
		data.ninja:shadowStep(data2.slot, data2.duration)
		return
	end

	local view = data.players:getView(data2.slot)
	local fx = data.pixel and data.pixel.fx

	local entry = view and fx and fx:play("fx_heal_wind", view.x, view.y, { loop = true, z = 1 })

	if entry then
		table.insert(data.followFx, {
			entry = entry,
			slot = data2.slot,
			untilTime = data.time + data2.duration,
			lift = 0
		})
	end
end

function v18.Overheal(data, data2)
	data.players:setShieldStrip(data2.slot, data2.share or 0, data.time + (data2.life or 0), v.SHIELD_WHITE)
	local fx = data.pixel and data.pixel.fx

	if not fx then
		return
	end

	local overheal = data.overheals[data2.slot]

	if overheal then
		overheal.untilTime = data.time + data2.life
		return
	end

	local view = data.players:getView(data2.slot)

	local entry = view and fx:play("fx_overheal", view.x, view.y, {
		loop = true,
		first = 1,
		count = 2,
		z = 5
	})

	if entry then
		local v23 = {
			entry = entry,
			slot = data2.slot,
			untilTime = data.time + data2.life,
			lift = 0
		}
		data.overheals[data2.slot] = v23
		table.insert(data.followFx, v23)
	end
end

function v18.ShieldBreak(data, p)
	if not p.partial then
		data.players:setShieldStrip(p.slot, 0)
	end

	local overheal = data.overheals[p.slot]

	if overheal then
		overheal.untilTime = 0
	end

	local view = data.players:getView(p.slot)
	local fx = data.pixel and data.pixel.fx

	if view and fx then
		fx:play("fx_overheal", view.x, view.y, { first = 3, count = 1, z = 5 })
	end
end

function v18.SecondChance(data, p)
	if p.slot == data.slot then
		data.hud:showBanner(`SECOND CHANCE! Getting up in {p.delay}s`, v.HEAL_COLOR, 1.6)
	end

	local view = data.players:getView(p.slot)

	if view then
		data.effects:ring(view.x, view.y, 60, v.HEAL_COLOR)
	end
end

function v18:Launch(p)
	local v23

	if typeof(p.time) == "number" and p.time > 0 then
		v23 = math.min(p.time, 3)
	end

	for _, v24 in p.ids or {} do
		if self.launches[v24] or not (self.launchCount < 24) then
			continue
		end

		self.launches[v24] = self.time
		self.launchLength[v24] = v23
		self.launchCount += 1
	end
end

function Match:updateLaunches()
	if self.launchCount == 0 then
		return
	end

	local views = self.enemies.views

	for k, launch in self.launches do
		local view = views[k]
		local v23 = self.launchLength[k] or 0.55
		local v24 = (self.time - launch) / v23

		if view and not (v24 >= 1) then
			view.lift = math.sqrt(v23 / 0.55) * 46 * 4 * v24 * (1 - v24)
		else
			if view then
				view.lift = nil
				self.effects:dust(view.x, view.y + view.radius * 0.6, view.radius * 1.4, v.WALL_SLAM_DUST)
			end

			self.launches[k] = nil
			self.launchLength[k] = nil
			self.launchCount -= 1
		end
	end
end

function v18.WallSlam(object2, p)
	object2.effects:dust(p.x, p.y, 34, v.WALL_SLAM_DUST)
	Sounds.play("Impact", object2:volumeAt(p.x, p.y) * 0.8, 0.85)
end

function Match:updateFollowFx()
	local followFx = self.followFx

	if #followFx == 0 then
		return
	end

	local fx = self.pixel and self.pixel.fx
	local v23 = 1

	while v23 <= #followFx do
		local v24 = followFx[v23]
		local view = self.players:getView(v24.slot)

		if view and not (self.time >= v24.untilTime) then
			if fx then
				fx:move(v24.entry, view.x, view.y - v24.lift)
			end

			v23 += 1
		else
			if fx then
				fx:stop(v24.entry)
				local ending = v24.ending

				if ending and view then
					fx:play(ending.name, view.x, view.y - v24.lift, {
						layer = ending.layer,
						z = ending.z
					})
				end
			end

			if self.overheals[v24.slot] == v24 then
				self.overheals[v24.slot] = nil
			end

			followFx[v23] = followFx[#followFx]
			followFx[#followFx] = nil
		end
	end
end

function v18.Freeze(object2, data)
	local v23 = Gear[data.gear]
	local color

	if v23 then
		color = v23.color
	else
		color = Color3.fromRGB(190, 236, 255)
	end

	object2.effects:ring(data.x, data.y, data.radius, color)

	if data.look then
		object2.effects:ring(data.x, data.y, data.radius * 1.1, v.ICE_COLOR)
	end

	local spit = data.spit

	if spit then
		local fx = object2.pixel and object2.pixel.fx

		for i = 1, #spit - 1, 2 do
			if fx and fx:play("fx_proj_spit_frozen", spit[i], spit[i + 1], { z = 4, life = 0.6 }) then
				continue
			end

			object2.effects:shards(spit[i], spit[i + 1], 12, v.ICE_COLOR)
		end
	end

	object2.effects:ring(data.x, data.y, data.radius * 0.6, Color3.new(1, 1, 1))
	object2.effects:burst(data.x, data.y, 70, color)
	object2.effects:shards(data.x, data.y, 50, color)
	object2.effects:snowBurst(data.x, data.y - 20, data.radius * 0.8, 14)
	local fx = object2.pixel and object2.pixel.fx

	if fx then
		fx:glowPulse(data.x, data.y, data.radius * 1.1, v.FREEZE_GLOW, 0.45)
	end

	local v24 = data.radius * data.radius
	local count = 0

	for _, view in object2.enemies.views do
		if count >= 24 then
			break
		end

		if not view.onScreen then
			continue
		end

		local v25 = view.x - data.x
		local v26 = view.y - data.y
		local v27 = v25 * v25 + v26 * v26

		if not (v27 <= v24) then
			continue
		end

		count += 1
		local v28 = math.sqrt(v27) / data.radius * 0.3
		object2.effects:snowPop(view.x, view.y - view.radius * 2 - 6, v28)
	end

	Sounds.play("AbsoluteZero", object2:volumeAt(data.x, data.y))

	if data.slot == object2.slot then
		object2:shake(7)
		object2.hud:flashTint(v.FROST_TINT, 0.6)
	end
end

function v18.Outbreak(object2, data)
	local v23 = Gear[data.gear]
	local v24 = if v23 then v23.color else v.OUTBREAK_TINT
	object2.effects:ring(data.x, data.y, math.min(data.radius, 260), v24)
	object2.effects:ring(data.x, data.y, math.min(data.radius, 260) * 0.6, v.OUTBREAK_TINT)

	if data.look == "pandemic" and data.speed then
		object2.effects:pulse(data.x, data.y, data.radius, v.OUTBREAK_TINT, data.radius / data.speed)
		object2.effects:pulse(data.x, data.y, data.radius * 0.7, v24, data.radius * 0.7 / data.speed)
	end

	Sounds.play("Shockwave", object2:volumeAt(data.x, data.y), 0.75)

	if data.slot == object2.slot then
		object2:shake(5)
		object2.hud:flashTint(v.OUTBREAK_TINT, 0.5)
	end
end

function v18.Leap(p, p2)
	p.titan:leap(p2)
end

function v18.Rockets(p, p2)
	p.titan:rockets(p2)
end

function v18.Mech(data, p)
	data.titan:mech(p)

	if p.slot == data.slot then
		data.hud:showBanner("TITAN INCOMING!", Gear.TitanMech.color, 1.2)

		if data.hud.setMechHp then
			data.hud:setMechHp(1)
		end
	end
end

function v18.MechHp(data, p)
	data.titan:setMechHp(p.slot, p.share or 1)

	if p.slot == data.slot and data.hud.setMechHp then
		data.hud:setMechHp(p.share or 1)
	end
end

function v18.MechStomp(p, p2)
	p.titan:stomp(p2)
end

function v18.Hatch(p, data)
	local fx = p.pixel and p.pixel.fx

	if not (fx and fx:play("fx_hatch_dust", data.x, data.y, { z = 4 })) then
		p.effects:dust(data.x, data.y, data.radius, Color3.fromRGB(200, 190, 170))
	end

	p.effects:ring(data.x, data.y, data.radius, Color3.fromRGB(220, 210, 190))
end

function v18.FlameVent(object2, data)
	local view = object2.structures.views[data.id]

	if not view or view.shown == false then
		return
	end

	if object2.structures:flameVent(data.id, data.angle, data.spray) then
		Sounds.play("FlameJet", object2:volumeAt(view.x, view.y) * 0.8)
		return
	end

	local v23 = math.cos(data.angle)
	local v24 = math.sin(data.angle)

	for i = 1, 10 do
		local v25 = data.range * (i / 10) * 0.9
		local v26 = (math.random() - 0.5) * v25 * 0.5
		local effects = object2.effects
		local v27 = {
			x = view.x + v23 * 30 - v24 * v26 * 0.2,
			y = view.y - 20 + v24 * 30 + v23 * v26 * 0.2,
			vx = v23 * v25 * 3 - v24 * v26,
			vy = v24 * v25 * 3 + v23 * v26,
			w = i + 10,
			h = i + 10,
			color = 0,
			drag = 3,
			life = 0.3
		}
		local color

		if i % 2 == 0 then
			color = Color3.fromRGB(255, 200, 80)
		else
			color = Color3.fromRGB(255, 120, 40)
		end

		v27.color = color
		effects:particle(v27)
	end

	Sounds.play("FlameJet", object2:volumeAt(view.x, view.y) * 0.8)
end

function v18.MechEnd(data, p)
	data.titan:mechEnd(p)

	if p.slot == data.slot and data.hud.setMechHp then
		data.hud:setMechHp(nil)
	end
end

function v18.Corpses(p, p2)
	p.necro:addCorpses(p2.list)
end

function v18.Raise(p, p2)
	p.necro:raise(p2)
end

function v18.Abomination(p, p2)
	p.necro:summon(p2)
end

function v18.March(p, p2)
	p.necro:march(p2)
end

function v18.Charm(p, p2)
	p.necro:charm(p2)
end

function v18.Charmed(data, p)
	local list = p.list or {}
	local time = data.time or 0

	for i = 1, #list - 2, 3 do
		local item = list[i]
		local v23 = tonumber(list[i + 1]) or 0
		data.enemies:charm(item, time + v23)
	end

	data.necro:charmed(p)
end

function v18.CharmEnd(p, p2)
	for _, v23 in p2.ids or {} do
		p.enemies:charm(v23, nil)
		p.necro:charmSnap(v23)
	end
end

function v18.CharmClaw(p, p2)
	p.necro:charmClaws(p2.list or {}, p2.smash)
end

function v18.WraithBack(p, p2)
	p.necro:wraithBack(p2)
end

function v18.BoneBurst(p, p2)
	p.necro:boneBurst(p2)
end

function v18.AbomRoar(p, p2)
	p.necro:roar(p2)
end

function v18.AbomSlam(p, p2)
	p.necro:abomSlam(p2)
end

function v18.ShadowSwap(p, p2)
	p.ninja:shadowSwap(p2)
end

function v18.CutsExec(p, p2)
	p.ninja:execution(p2)
end

function v18.Storm(p, p2)
	p.ninja:storm(p2)
end

function v18.StarHop(p, p2)
	p.ninja:starHop(p2)
end

function v18.Dash(data, data2)
	if data2.slot == data.slot then
		data.localPlayer:confirmDash(data2.x, data2.y, data2.toX, data2.toY)
	else
		data.dashViews:play(data2.slot, data2.x, data2.y, data2.toX, data2.toY, false)
	end
end

function v18.Decoy(p, p2)
	p.ninja:decoy(p2)
end

function v18.Unhide(p, p2)
	p.ninja:unhide(p2.slot)
end

function v18.Cuts(data, p)
	data.ninja:cuts(p)

	if p.slot == data.slot then
		data.hud:showBanner("THOUSAND CUTS!", Gear.ThousandCuts.color, 1.2)
	end
end

function v18:StoreState(data)
	local boosts = data.boosts or 0

	local v23 = self.storeStateSeen and self.serverBoosts < boosts
	self.serverBoosts = boosts
	self.storeStateSeen = true
	self.storeState = {
		revives = data.revives or 0,
		free = data.free or 0,
		boosts = boosts
	}
	self:refreshReviveOffer()
	self.hud:setBoosts(boosts)

	if v23 and not self.over then
		self.hud:glowBoostTile()
	end
end

function v18.StoreGift(p, p2)
	Sounds.play("Purchase")
	p.hud:toast(p2.message, v.STORE_COLOR)
end

function v18.Crate(object2, p)
	object2:serverTileResult("Boost", true)
	Sounds.play("Buy")
	Sounds.play("ComboTier", 0.7)
	Haptics.play("notify", 0.6)
	object2.hud:showBanner(`+{p.diamonds} diamonds!`, Style.color.diamond, 1.6)
	object2.hud:flyBoost(p.diamonds)
end

function v18.ReviveOffer(object2)
	if object2.me.downed and not object2.over then
		object2:buyRevive()
	end
end

function v18:LastStand(p)
	LowEnd.setScene(nil)
	LowEnd.setPaused(true, "stand")
	local v23 = not self.lastStand
	self.lastStand = true
	local count = 0

	for _ in self.players.views do
		count += 1
	end

	self.results:showWipe(p, self.slot, count <= 1)

	if v23 then
		Sounds.play("Downed")
		Haptics.play("alarm", 0.8)
		self.controls:release()
		self:queueLookAfter()
		self:runEndSting()
	end
end

function v18:LookClose()
	self.lookAfterAt = nil

	if self.lookWardrobe and self.lookWardrobe:isOpen() then
		self.lookWardrobe:close()
	end

	self:lookAfterClosed()
end

function v18:LastStandEnd()
	self.lastStand = false
	LowEnd.setPaused(false, "stand")
	self.results:hideWipe()
	self.lookAfterAt = nil

	if self.lookWardrobe and self.lookWardrobe:isOpen() then
		self.lookWardrobe:close()
		self:lookAfterClosed()
	end
end

function v18.ReadyVotes(p, p2)
	p.results:setReadyVotes(p2)
end

function v18.Bought(object2, data)
	object2:serverTileResult(data.item == "Health" and "Health" or "Gun", true)
	Sounds.play("Buy")
	Haptics.play("notify", 0.4)
	local x2 = object2.localPlayer.x
	local y = object2.localPlayer.y

	if data.item == "Gun" then
		local item = Guns.list[data.gun]
		object2.hud:toast(`Got the {item.name}!`, v.BUY_COLOR)

		if Juice.on() then
			object2:newGunMoment(item, data.gun)
		else
			object2.effects:ring(x2, y + Player.muzzleHeight, 40, item.color)
		end
	elseif data.item == "Power" then
		object2.me.powerLevel = data.level
		local item = Guns.list[object2.me.gun]
		local v23 = math.round(Shop.gunPowerStep * 100)
		object2.hud:toast(`Gun damage +{v23}%! ({data.level}/{Shop.gunPowerMax})`, v.BUY_COLOR)
		local effects = object2.effects
		local v24 = y + Player.muzzleHeight
		local v25 = if item then item.color else v.BUY_COLOR
		effects:ring(x2, v24, 40, v25)
	else
		object2.hud:toast(`Max HP +{Shop.healthStep}`, v.BUY_COLOR)
		object2.effects:ring(x2, y, 40, Color3.fromRGB(110, 230, 120))
	end
end

function v18.Restored(p, p2)
	if typeof(p2) == "table" then
		p.me.powerLevel = math.max(0, (math.floor(tonumber(p2.power) or 0)))
	end
end

v.NEW_GUN_GOLD = Color3.fromRGB(255, 214, 64)

local v23 = { "Equip1", "Equip2", "Equip3", "Equip4" }
local v24 = { "PlaceMetal", 0.9, 1.45 }

function Match:newGunMoment(p, p2: number)
	local x2 = self.localPlayer.x
	local y = self.localPlayer.y
	self.newGunUntil = os.clock() + 2
	self.players:kick(self.slot, 22, 0.32)
	self.effects:ring(x2, y, 70, v.NEW_GUN_GOLD)
	self.effects:pulse(x2, y, 110, v.NEW_GUN_GOLD, 0.45)
	local effects = self.effects
	local v25 = {
		text = `{string.upper(p.name)}!`,
		x = x2,
		y = y - 90,
		size = 30,
		color = v.NEW_GUN_GOLD,
		vy = -10,
		drag = 1.4,
		life = 1.1,
		pixel = 0
	}
	local pixel

	if self.pixel == nil then
		pixel = false
	else
		pixel = not RunService:IsStudio() or workspace:GetAttribute("PixelNameOff") ~= true
	end

	v25.pixel = pixel
	effects:word(v25)

	local v26 = v23[table.find(self.loadout, p2) or 1]
	task.delay(0.12, function()
		if v26 and Sounds.has(v26) then
			Sounds.play(v26)
		else
			Sounds.play(v24[1], v24[2], v24[3])
		end
	end)
	Haptics.play("notify", 0.7)
end

function Match.freshGun(p): boolean
	return p.newGunUntil ~= nil and os.clock() < p.newGunUntil
end

function v18.Drop(data, p)
	data.dropViews:spawn(p, data.time)

	if data.hints then
		data.hints:onDrop(p)
	end
end

function v18.DropTaken(p, p2)
	p.dropViews:taken(p2)

	if p.hints then
		p.hints:dropEnded(p2.id)
	end
end

function v18.DropMoved(p, p2)
	p.dropViews:moved(p2)
end

function v18.PetSkill(p, p2)
	p.petSkillViews:onSkill(p2)
end

function v18.PetGuard(object2, p)
	local view = object2.players:getView(p.slot)

	if not view then
		return
	end

	object2.effects:ring(view.x, view.y, 46, v.SHIELD_WHITE)
	local v25 = p.slot == object2.slot and 0.35 or 0.15
	Sounds.play("Buff", object2:volumeAt(view.x, view.y) * v25, 1.3)
end

function v18.PetCharge(p, p2)
	p.petSkillViews:onCharge(p2)
end

function v18.PetBlock(p, p2)
	p.petSkillViews:onBlock(p2)
end

function v18.PetFrost(p, p2)
	p.petSkillViews:onFrost(p2)
end

function v18.DropGone(p, p2)
	p.dropViews:gone(p2.id)

	if p.hints then
		p.hints:dropEnded(p2.id)
	end
end

function v18.Denied(object2, p)
	local v25

	if object2.holdSkills == nil then
		v25 = false
	else
		v25 = object2.holdSkills:muted(p.item, p.reason)
	end

	if not v25 then
		Sounds.play("Denied")
		object2.hud:toast(p.reason, v.DENY_COLOR)
	end

	if p.item ~= nil then
		if not v25 then
			object2:serverTileResult(p.item, false)
		end

		local v26

		if typeof(p.item) == "number" then
			v26 = object2.class and Classes[object2.class] and Classes[object2.class].gears[p.item]
		else
			v26 = false
		end

		local v27 = v26 and Gear[v26]

		if v27 and v27.kind == "Leap" then
			local gearTimer = object2.gearTimers[v26]

			if gearTimer and gearTimer.quiet then
				gearTimer.readyAt = object2:gearNow()
			end

			object2.useReady[v26] = nil
		end
	end
end

function v18.Removed(object2, p)
	if typeof(p.x) ~= "number" or typeof(p.y) ~= "number" then
		return
	end

	Sounds.play("Place", object2:volumeAt(p.x, p.y), 0.8)
	object2.effects:gibs(p.x, p.y, { v.PLACE_DUST }, 6, 0.8)
end

function v18.Placed(object2, data)
	local v25 = Gear[data.gear]

	if v25 and v25.kind == "Bunker" then
		if data.quiet and typeof(data.x) == "number" and typeof(data.y) == "number" then
			object2.structures:markQuietLand(data.x, data.y)
		end
	else
		local volumeAt = object2:volumeAt(data.x, data.y)
		Sounds.play(v25 and v25.kind == "Wall" and "Place" or "PlaceMetal", volumeAt)
		object2.effects:gibs(data.x, data.y, { v.PLACE_DUST }, 5, 0.8)
	end
end

function v18.GearUsed(object2, data)
	local index = table.find(Classes[object2.class].gears, data.gear)

	if index then
		object2:serverTileResult(index, true)

		if object2.holdSkills then
			object2.holdSkills:onUsed(index)
		end
	end

	if data.charges then
		local gearCharges = object2.gearCharges
		local gear = data.gear
		local v25 = {
			count = data.charges,
			max = data.chargeMax or data.charges,
			chargeTime = data.chargeTime or 3,
			refillAll = 0,
			nextAt = 0
		}
		local refillAll = data.refillAll

		if not refillAll then
			if Gear[data.gear] then
				refillAll = Gear[data.gear].refillAll or false
			else
				refillAll = false
			end
		end

		v25.refillAll = refillAll
		local nextAt

		if data.nextCharge then
			nextAt = object2.time + data.nextCharge
		end

		v25.nextAt = nextAt
		gearCharges[gear] = v25
	end

	if data.cooldown or data.duration then
		local gearNow = object2:gearNow()
		object2.gearTimers[data.gear] = {
			readyAt = gearNow + (data.cooldown or 0),
			activeUntil = gearNow + (data.duration or 0),
			cooldown = data.cooldown or 0,
			duration = data.duration or 0
		}
	end
end

function v18.GearReady(object2, data)
	local v25 = object2.gearTimers[data.gear]
	local gearNow = object2:gearNow()

	if v25 or not data.cooldown then
		if v25 and data.cooldown then
			v25.cooldown = data.cooldown
		end
	else
		v25 = { readyAt = gearNow, activeUntil = gearNow, cooldown = data.cooldown, duration = 0 }
		object2.gearTimers[data.gear] = v25
	end

	if v25 then
		v25.readyAt = gearNow + (data.readyIn or 0)
		v25.quiet = data.quiet == true

		if data.ended then
			v25.activeUntil = math.min(v25.activeUntil, gearNow)
		end
	end
end

function v18:KiKick(p)
	if (p.amount or 0) > 0 then
		self.kiKick = {
			amount = p.amount,
			untilTime = self.time + (p.time or 5)
		}
	else
		self.kiKick = nil
	end
end

function v18:ShieldLeft(data)
	local slot = data.slot or self.slot
	local share = data.share or 0

	if slot == self.slot then
		self.shieldLeft = { share = share, source = data.source }

		if self.hud.setShield then
			self.hud:setShield(share, data.source, data.life)
		end
	end

	if slot then
		local players = self.players
		local v25

		if data.life then
			v25 = self.time + data.life + 0.5
		end

		local SHIELD_WHITE = v.SHIELD_WHITE
		local v26

		if data.life then
			v26 = self.time + data.life
		end

		players:setShieldStrip(slot, share, v25, SHIELD_WHITE, v26)
	end
end

function v18.Thrown(object2, data)
	local v25 = Gear[data.gear]
	local v26 = not v25 and "grenade" or v25.icon

	v26 = (data.look == "skip" or data.look == "fuse")
		and object2.pixel
		and object2.pixel.sprites:get("fx_proj_grenade_spin")
		and "clusterGrenadeSpin"
		or v26

	if data.small then
		object2.effects:throw(data.fromX, data.fromY, data.toX, data.toY, data.time, v26, 15)
		return
	end

	object2.effects:throw(data.fromX, data.fromY, data.toX, data.toY, data.time, v26)
	Sounds.play("Throw", object2:volumeAt(data.fromX, data.fromY))
end

function v18.Buff(object2, data)
	local v25 = Gear[data.gear]

	if v25 then
		if data.zone then
			if data.slot == object2.slot then
				object2.hud:addBuff(data.gear, 0, true)
			end
		else
			object2.players:setBuff(data.slot, v25.color, object2.time + data.duration)

			if v25.kind == "Buff" then
				local v26 = object2:gearDefFor(data.slot, data.gear) or v25
				object2.goldShots[data.slot] = {
					untilTime = object2.time + data.duration,
					pierce = pierceOf(v26)
				}

				if data.slot == object2.slot then
					for _, v27 in v26.modifiers or {} do
						if v27.stat == "moveSpeed" and v27.mult then
							object2.localPlayer:setSpeedScale(1 + v27.mult, object2.time + data.duration)
						end
					end

					object2:setBuffStats(data.gear, v26, object2.time + data.duration)
				end
			end

			if data.extend then
				if data.slot == object2.slot then
					object2.hud:addBuff(data.gear, data.duration)
				end
			elseif data.slot == object2.slot then
				object2.hud:addBuff(data.gear, data.duration)
				object2.hud:toast(`{v25.name}! Powered up for {math.round(data.duration)}s`, v25.color)
				Sounds.play("Buff")
			end
		end
	elseif data.icon and data.slot == object2.slot then
		object2.hud:addBuff(data.gear, data.duration, nil, data.icon)
	end
end

function v18.BuffEnd(p, p2)
	if p2.slot == p.slot then
		p.hud:removeBuff(p2.gear)
	end
end

function v18.DroneUp(_)
	Sounds.play("DroneUp")
end

function v18:Lock(data)
	local fx = self.pixel and self.pixel.fx

	for k, id in data.ids do
		local at = self.time + data.delay + (k - 1) * data.gap
		table.insert(self.locks, {
			at = at,
			start = self.time,
			slot = data.slot,
			id = id,
			reticle = self.lockReticles:acquire(),
			double = data.double,
			hail = data.hail
		})

		local v25 = data.paint and fx and self.enemies.views[id]

		if not v25 then
			continue
		end

		local paint = self.paints[id]

		if paint then
			paint.untilTime = at + data.paint
		elseif self.paintCount < 24 then
			local entry = fx:play("fx_paint_target", v25.x, v25.y - v25.radius * 2.1, {
				loop = true,
				z = 6
			})

			if entry then
				self.paints[id] = {
					entry = entry,
					untilTime = at + data.paint
				}
				self.paintCount += 1
			end
		end
	end

	if data.slot == self.slot then
		Sounds.play("LockOn")
	end
end

local v25 = { scan = Color3.fromRGB(255, 255, 255), heat = Color3.fromRGB(255, 170, 70) }
function v18:Marked(data)
	local fx = self.pixel and self.pixel.fx

	if typeof(data.ids) ~= "table" then
		return
	end

	local untilTime = self.time + (tonumber(data.time) or 2)

	if data.kind == "heat" and EnemyViews.HEAT_BODY then
		for _, id in data.ids do
			self.enemies:heat(id, untilTime)
		end
	else
		if not fx then
			return
		end

		local color = v25[data.kind] or v25.scan

		for _, id in data.ids do
			local view = self.enemies.views[id]

			if not view then
				continue
			end

			local paint = self.paints[id]

			if paint then
				paint.untilTime = math.max(paint.untilTime, untilTime)
			elseif self.paintCount < 24 then
				local entry = fx:play("fx_paint_target", view.x, view.y - view.radius * 2.1, {
					loop = true,
					z = 6,
					color = color
				})

				if entry then
					self.paints[id] = { entry = entry, untilTime = untilTime }
					self.paintCount += 1
				end
			end
		end
	end
end

function v18:MasteryFree(data)
	if data.slot == self.slot and data.why == "patient" then
		local gearDefFor = self:gearDefFor(self.slot, data.gear)
		local patient = gearDefFor and gearDefFor.mastery and gearDefFor.mastery.patient
		self.patientReadyAt = self.time + (not patient and 0 or patient.gap)
	end
end

function v18.LockRetarget(data, p)
	local view = data.enemies.views[p.id]
	local view2 = data.players:getView(p.slot)

	if view and view2 then
		data.effects:arcPiece(
			view2.x,
			view2.y + Player.muzzleHeight,
			view.x,
			view.y - view.radius * 0.6,
			v.LOCK_TRACER,
			2,
			0.1
		)
	end
end

function v18.Rail(object2, data)
	local v26 = Gear[data.gear]
	local v27 = if v26 then v26.color else v.RAIL_CORE
	local x1 = data.x1
	local y1 = data.y1
	local x2 = data.x2
	local y2 = data.y2
	local look = data.look
	local v28 = look == "thin"
	local fx = object2.pixel and object2.pixel.fx
	local v29

	if look then
		v29 = `fx_rail_beam_{look}`
	end

	if not (fx and fx:railBeam(x1, y1, x2, y2, nil, 2, 0.32, v29)) then
		local v30 = data.width * (v28 and 0.45 or 1)
		object2.effects:arcPiece(x1, y1, x2, y2, v27, v30 * 2.4, 0.32)
		object2.effects:arcPiece(x1, y1, x2, y2, v.RAIL_CORE, v30 * 0.7, 0.256)
	end

	local v30 = math.atan2(y2 - y1, x2 - x1)

	if not v28 then
		object2.effects:muzzleFlash(x1, y1, v30, 30, false, v27)
	end

	local v31 = look == "mega" and "fx_rail_burst_mega" or "fx_rail_burst"

	if not (fx and fx:play(v31, x2, y2)) then
		object2.effects:sparks(x2, y2, v30 + 3.141592653589793, v27, 4)
	end

	if data.walls then
		for i = 1, #data.walls - 1, 2 do
			local wall = data.walls[i]
			local wall2 = data.walls[i + 1]

			if not (fx and fx:play("fx_wall_spark", wall, wall2)) then
				object2.effects:sparks(wall, wall2, v30 + 3.141592653589793, v27, 3)
			end
		end
	end

	if not v28 then
		object2.players:kick(data.slot, 24)

		if data.slot == object2.slot then
			object2:shake(look == "mega" and 12 or 9)
		end
	end

	Sounds.play("RailShot", object2:volumeAt(x1, y1) * (v28 and 0.5 or 1), v28 and 1.25 or 1)

	for k, railMark in object2.railMarks do
		if object2.time - railMark > 0.6 then
			object2.railMarks[k] = nil
		end
	end

	local v32 = x2 - x1
	local v33 = y2 - y1
	local v34 = math.max(0.001, (math.sqrt(v32 * v32 + v33 * v33)))
	local v35 = v32 / v34
	local v36 = v33 / v34
	local v37 = y1 - Player.muzzleHeight
	local v38 = -Player.muzzleHeight
	local v39 = x1 - v35 * Player.muzzleDistance
	local v40 = y1 - v36 * Player.muzzleDistance

	for k, view in object2.enemies.views do
		if object2.pixel and PixelBodies[view.typeId] then
			if PixelBody.segment(view.x, view.y, view.radius, view.typeId, v39, v40, x2, y2, v38, data.width, false) then
				object2.railMarks[k] = object2.time
			end
		else
			local v41 = view.x - x1
			local v42 = view.y - v37
			local v43 = v41 * v35 + v42 * v36

			if
				-view.radius <= v43
				and v43 <= v34 + view.radius
				and math.abs(v41 * v36 - v42 * v35) <= data.width + view.radius
			then
				object2.railMarks[k] = object2.time
			end
		end
	end
end

function v18.Overclock(object2, data)
	local v26 = Gear[data.gear]
	local v27 = if v26 then v26.color else v.ALERT_COLOR
	local effects = object2.effects
	local x2 = data.x
	local y = data.y
	local radius = data.radius
	local v28 = if data.follow then v.FOLLOW_RING_COLOR else v27
	effects:pulse(x2, y, radius, v28)
	Sounds.play("Overclock", object2:volumeAt(data.x, data.y))

	if data.follow then
		local followRing = object2.followRings[data.slot]

		if followRing then
			followRing.untilTime = object2.time + data.follow
		else
			object2.followRings[data.slot] = {
				untilTime = object2.time + data.follow,
				floor = object2:floorRing(data.x, data.y, data.radius, v8)
			}
		end
	end

	if data.slot == object2.slot then
		object2.hud:toast("Overclock! Machines nearby fire twice as fast", v27)

		if data.handsOn then
			object2.cardStats:setSource("mastery:Overclock", {
				{ stat = "fireRate", mult = data.handsOn }
			})
			object2.buffStats.Overclock = object2.time + data.duration
		end
	end
end

function v18.GearExtend(object2, data)
	if data.slot == object2.slot then
		local gearTimer = object2.gearTimers[data.gear]

		if gearTimer then
			gearTimer.activeUntil = object2:gearNow() + data.duration
			gearTimer.duration = math.max(gearTimer.duration, data.duration)
		end

		if object2.buffStats[data.gear] then
			object2.buffStats[data.gear] = object2.time + data.duration
		end
	end

	local followRing = object2.followRings[data.slot]

	if followRing then
		followRing.untilTime = object2.time + data.duration
	end
end

function v18.Overload(object2, data)
	local fx = object2.pixel and object2.pixel.fx
	local scale = data.radius / (9 * (not fx and 1 or fx.sprites.unit))

	if not (fx and fx:play("fx_boom_s_tint", data.x, data.y, {
		color = v.OVERLOAD_COLOR,
		scale = scale,
		z = 5
	})) then
		object2.effects:pulse(data.x, data.y, data.radius, v.OVERLOAD_COLOR)
	end

	Sounds.play("TeslaZap", object2:volumeAt(data.x, data.y), 0.8)
end

function v18.Summon(p, p2)
	local points = p2.points

	for i = 1, #points, 2 do
		p.effects:summon(points[i], points[i + 1], p2.delay)
	end

	Sounds.play("Place", 0.8, 0.5)
end

function v18.Climb(object2, data)
	local climbLook, v26 = object2.enemies:climbLook(data.kind, data.tier)
	local climb = object2.effects:climb(
		data.edgeX,
		data.edgeY,
		data.dirX,
		data.dirY,
		data.x,
		data.y,
		data.delay,
		data.kind,
		data.blood,
		climbLook,
		v26
	)

	if data.id then
		object2.enemies:startClimb(data.id, data.delay, data.x, data.y, climb)
	end

	Sounds.play("Place", object2:volumeAt(data.x, data.y) * 0.7, 0.6)
end

function v18.Correct(p, p2)
	p.localPlayer:setPosition(p2.x, p2.y)
end

function v18:Rewards(p)
	local list = p.list
	local view = self.view
	local visibleSize, v26 = view:getVisibleSize()
	local v27 = visibleSize / 2 + 60
	local v28 = v26 / 2 + 60
	local v29

	if #list >= 3 then
		v29 = not self.firstKillShown

		if v29 then
			if self.rescue == nil then
				v29 = false
			else
				v29 = not self.rescue.trial and Juice.on()
			end
		end
	else
		v29 = false
	end

	for i = 1, #list, 3 do
		local item = list[i]
		local item2 = list[i + 1]

		if v29 and i == 1 then
			self.firstKillShown = true
			self:firstKillStage(item, item2, list[1 + 2])
		elseif math.abs(item - view.cameraX) <= v27 and math.abs(item2 - view.cameraY) <= v28 then
			self.effects:diamondPopup(item, item2, list[i + 2])
		end
	end

	self.combo = p.combo
	self.myKills += #list // 3
	local noteKills = self:noteKills(#list // 3)
	self.hud:setCombo(p.combo, noteKills)
end

v.FIRST_KILL_GOLD = Color3.fromRGB(255, 214, 64)

function Match:firstKillStage(p: number, p2: number, p3: number)
	self:hitch(0.1)
	self.effects:ring(p, p2, 60, v.FIRST_KILL_GOLD)
	self.effects:pulse(p, p2, 90, v.FIRST_KILL_GOLD, 0.4)
	self.effects:diamondPopup(p, p2, p3, true)
	self.effects:word({
		text = "NICE SHOT!",
		x = p,
		y = p2 - 64,
		size = 24,
		color = v.FIRST_KILL_GOLD,
		vy = -30,
		drag = 1.4,
		rotation = -6,
		life = 1.1
	})

	Sounds.play("ComboTier", 0.8, 1.15)
	Haptics.play("notify", 0.6)
end

function v18:ComboEnd(p)
	self.combo = 0
	self.hud:endCombo(p.count, p.bonus)
end

function v18.SeasonXp(p, p2)
	p.results:setSeason(p2)
end

function v18.ThumbsState(p, p2)
	local results = p.results

	if results.setThumbs then
		results:setThumbs(p2)
	end
end

function v18.ThumbsUp(p, p2)
	local results = p.results

	if results.onThumbsUp then
		results:onThumbsUp(p2)
	end
end

function v18.MasteryXp(p, p2)
	local results = p.results

	if results.setMastery then
		results:setMastery(p2)
	end
end

function v18.MasteryUp(object2, data)
	object2:queueLateBanner(function()
		local class = Classes[data.class]
		local points = data.points or 0
		local v26 = `{not class and "Class" or class.name} Lv {data.level}` .. (not (points > 0) and "" or ` · {points} {points == 1 and "point" or "points"} to spend in camp`)
		object2.hud:bigBanner("MASTERY UP!", v.MASTERY_UP_COLOR, 2.6, v26)
		Sounds.play("LevelUp", 0.8)
		Haptics.play("notify", 0.6)
	end)
end

function Match:queueLateBanner(callback)
	self.lateBanners = self.lateBanners or {}
	table.insert(self.lateBanners, callback)

	if self.lateBannerRunning then
		return
	end

	self.lateBannerRunning = true
	task.spawn(function()
		task.wait(0.3)

		while #self.lateBanners > 0 do
			local total = 0

			while self.hud:isBannerUp() and total < 6 do
				local v26 = task.wait(0.1)

				if not self.soloPause.frozen then
					total += v26
				end
			end

			task.wait(0.5)

			while self.soloPause.frozen and not self.gone do
				task.wait(0.1)
			end

			if self.over or self.gone then
				table.clear(self.lateBanners)
				break
			end

			local success, result = pcall((table.remove(self.lateBanners, 1)))

			if not success then
				warn("[Match] late banner failed: " .. tostring(result))
			end
		end

		self.lateBannerRunning = false
	end)
end

function v18:GameOver(p)
	LowEnd.setPaused(false, "stand")
	self.soloPause:release()
	LowEnd.setScene(nil)
	self.over = true
	self.lastStand = false
	self.controls:release()
	self:updateSpectate()

	if self.rescue then
		self.rescue:onGameOver(p)
		return
	end

	self.results:show(p, self.slot)
	self:resultShown(p)
	self:queueLookAfter()
	self:runEndSting()
end

function v18:LeftResults(data)
	if typeof(data) ~= "table" or typeof(data.players) ~= "table" then
		return
	end

	self.soloPause:release()
	LowEnd.setScene(nil)
	local squad = false

	for k in self.players.views do
		if k ~= self.slot then
			squad = true
		end
	end

	self.over = true
	self.lastStand = false
	self.controls:release()
	self.settingsWindow:close()
	self:updateSpectate()
	self.results:showLeft(data, self.slot, {
		squad = squad,
		lobbyOnly = data.lobbyOnly == true or data.raid ~= nil or self.rescue ~= nil or self.lobbyOnly
	})

	self:resultShown(data)
end

function Match:resultShown(p)
	if RunService:IsStudio() and workspace:GetAttribute("DevNoResultShown") == true then
		return
	end

	if typeof(p.card) == "string" then
		pcall(self.request.FireServer, self.request, "ResultShown", p.card)
	end
end

function v18.TeammateLeft(p, p2)
	if typeof(p2) == "table" and p2.slot ~= p.slot and typeof(p2.name) == "string" then
		p.hud:toast(`{p2.name} left the match.`)
	end
end

function v18.FirstWeekGoal(p, _)
	p.hud:toast(`{FirstWeekWindow.titleCase()} goal done! Claim it in camp.`)
end

function v18.Rescue(p, p2)
	if p.rescue then
		p.rescue:onEvent(p2)
	end
end

function v18.Gunsmith(p, p2)
	if p.rescue then
		p.rescue:onGunsmith(p2)
	end
end

function Match:queueLookAfter()
	if self.lookAfter and not (self.lookAfterShown or self.lookAfterAt) then
		self.lookAfterAt = self.time + 1.2
	end
end

function Match:openLookAfter()
	self.lookAfterShown = true
	local lookWardrobe = self.lookWardrobe

	if not lookWardrobe then
		lookWardrobe = Wardrobe.new(self.view.menuGui, self.connections, nil)
		function lookWardrobe.onGo()
			self:lookAfterClosed()

			if self.lobbyOnly and not self.lookBefore then
				self.handlers.onLobby()
			elseif not self.lookBefore then
				self.handlers.onReady()
			end
		end
		self.unregisterLookPad = Gamepad.register(lookWardrobe.window.root, {
			priority = 16,
			back = function()
				lookWardrobe:close()
			end,
			when = function()
				return lookWardrobe:isOpen()
			end
		})

		self.lookWardrobe = lookWardrobe

		if self.lookBefore then
			lookWardrobe:setWorldBehind()
		end
	end

	lookWardrobe:open("intro")
	self.lookWardrobeOpen = true
	self.request:FireServer("IntroWardrobe", "shown")

	if not self.stopLookWatch then
		self.stopLookWatch = Look.onChanged(function(p)
			local view = self.players:getView(self.slot)

			if view then
				view.character:setLook(p)
			end
		end)
	end

	if self.lookBefore then
		self.dressing = true
		self.view.hudGui.Enabled = false
		self.controls:release()
		self.dressMeasureAt = self.time + 0.5
	end
end

function Match:measureDressRoom()
	local lookWardrobe = self.lookWardrobe

	if not lookWardrobe then
		return
	end

	local root = lookWardrobe.window.root
	local x2 = self.view:getScreenSize().X
	local x3 = root.AbsolutePosition.X
	local v26 = x2 - (x3 + root.AbsoluteSize.X)
	local v27 = math.max(x3, v26)

	if v27 < 90 then
		self.dressTarget = 0
		return
	end

	local dressTarget = x2 / 2 - v27 / 2

	if not (v26 <= x3) then
		dressTarget = -dressTarget
	end

	self.dressTarget = dressTarget
end

function Match:lookAfterClosed(flag: boolean?)
	if self.lookWardrobeOpen then
		self.lookWardrobeOpen = false
		self.request:FireServer("IntroWardrobe", "closed")
	end

	if self.stopLookWatch then
		self.stopLookWatch()
		self.stopLookWatch = nil
	end

	if self.dressing then
		self.dressing = false
		self.dressTarget = 0
		self.dressMeasureAt = nil
		self.view.hudGui.Enabled = true
		local deferredHints = self.deferredHints
		self.deferredHints = nil

		if deferredHints and not (self.hints or flag) then
			self.hints = Hints.new(self, deferredHints)
		end
	end
end

function Match:onEvent(p: string, p2)
	local v26 = v18[p]

	if v26 then
		local success, result = pcall(v26, self, p2)

		if not success then
			warn(`[Match] {p} event failed: {result}`)
		end
	end
end

function Match:createPlaceMarker()
	for _, gear in Classes[self.class].gears do
		local v26 = Gear[gear]

		if v26 and Shop.onGrid(v26) and self.pixel then
			local sprites = self.pixel.sprites
			local placeMarker = sprites:holder(self.view.layers.Aura, 1)
			placeMarker.Name = "PlaceMarker"
			local v27 = sprites:px(Shop.placeCell)
			local v28 = v27 // 2
			local fill = Create("Frame", {
				Name = "Fill",
				Position = UDim2.fromOffset(-v28, -v28),
				Size = UDim2.fromOffset(v27, v27),
				BackgroundColor3 = v.MARKER_COLOR,
				BackgroundTransparency = 0.93,
				BorderSizePixel = 0,
				Parent = placeMarker
			})

			local edges = {}

			for _, v29 in {
				{ 0, 0, v27, 1 },
				{
					0,
					v27 - 1,
					v27,
					1
				},
				{
					0,
					1,
					1,
					v27 - 2
				},
				{
					v27 - 1,
					1,
					1,
					v27 - 2
				}
			} do
				table.insert(edges, Create("Frame", {
					Position = UDim2.fromOffset(v29[1] - v28, v29[2] - v28),
					Size = UDim2.fromOffset(v29[3], v29[4]),
					BackgroundColor3 = v.MARKER_COLOR,
					BackgroundTransparency = 0.55,
					BorderSizePixel = 0,
					Parent = placeMarker
				}))
			end

			self.placeMarkerPixel = { fill = fill, edges = edges }
			return placeMarker
		elseif v26 and Shop.onGrid(v26) then
			return Create("Frame", {
				Name = "PlaceMarker",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(Shop.placeCell, Shop.placeCell),
				BackgroundColor3 = v.MARKER_COLOR,
				BackgroundTransparency = 0.93,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = self.view.layers.Aura
			}, { Create("UIStroke", {
					Color = v.MARKER_COLOR,
					Thickness = 1.5,
					Transparency = 0.55
				}) })
		end
	end

	return nil
end

function Match:updatePlaceMarker()
	local placeMarker = self.placeMarker

	if not placeMarker then
		return
	end

	if self.me.downed or self.over or self.me.sheltered then
		Pool.hide(placeMarker)
		return
	end

	Pool.show(placeMarker)
	local placeCell, v26 = Shop.placeCellOf(self.localPlayer.x, self.localPlayer.y)
	local blocked = not self.geometry:isWalkable(placeCell, v26) or self.structures:occupiedCell(placeCell, v26)
	local v27 = if blocked then v.MARKER_BLOCKED else v.MARKER_COLOR
	local placeMarkerPixel = self.placeMarkerPixel

	if placeMarkerPixel then
		local sprites = self.pixel.sprites
		local udim = UDim2.fromScale(sprites:snap(placeCell), sprites:snap(v26))

		if udim ~= placeMarker.Position then
			placeMarker.Position = udim
		end

		if placeMarkerPixel.blocked ~= blocked then
			placeMarkerPixel.blocked = blocked
			placeMarkerPixel.fill.BackgroundColor3 = v27
			placeMarkerPixel.fill.BackgroundTransparency = blocked and 0.88 or 0.93

			for _, edge in placeMarkerPixel.edges do
				edge.BackgroundColor3 = v27
				edge.BackgroundTransparency = blocked and 0.4 or 0.55
			end
		end
	else
		placeMarker.Position = UDim2.fromScale(placeCell, v26)
		placeMarker.BackgroundColor3 = v27
		placeMarker.BackgroundTransparency = blocked and 0.88 or 0.93
		placeMarker.UIStroke.Color = v27
		placeMarker.UIStroke.Transparency = blocked and 0.4 or 0.55
	end
end

function Match:updateBunkerPrompt()
	local me = self.me

	local v26 = me.sheltered and "exit"
		or not me.downed
		and not self.over
		and self.structures:nearestBunker(self.localPlayer.x, self.localPlayer.y, 76)
		and "enter"
		or nil

	self.hud:setBunkerPrompt(v26, InputMode.isGamepad() and "pad" or not self.controls.usingTouch and "key" or nil)
end

function Match:update(p: number)
	if self.soloPause.frozen then
		self.soloPause:frozenUpdate()
		return
	end

	self.soloPause:update()
	local v26 = math.min(p, 0.1)

	local v27 = self.paused and 0 or v26
	local v28

	if self.hitchUntil == nil then
		v28 = false
	else
		v28 = os.clock() < self.hitchUntil
	end

	local v29

	if v28 then
		v27 = 0
		v29 = 0
	else
		v29 = v26
	end

	if isStudio then
		local devClockDrag = workspace:GetAttribute("DevClockDrag")

		if typeof(devClockDrag) == "number" and devClockDrag >= 0 and devClockDrag < 1 then
			v27 *= devClockDrag
		end
	end

	local v30

	if self.slowUntil and os.clock() < self.slowUntil then
		v30 = v27 * 0.3
		v29 *= 0.3
	else
		v30 = v27
	end

	self.time += v30
	SnapLerp.frame()

	local leaveShown = self:canLeave() and not self.leaving and not (self.rescue or self.me.downed)

	if leaveShown ~= self.leaveShown then
		self.leaveShown = leaveShown
		TopBar.setButtonVisible(self, "leave", leaveShown)

		if not leaveShown and self.settingsWindow.confirm and not self.settingsWindow:isOpen() then
			self.settingsWindow.confirm:Destroy()
			self.settingsWindow.confirm = nil
		end
	end

	if self.lookAfterAt and self.time >= self.lookAfterAt then
		self.lookAfterAt = nil
		self:openLookAfter()
	end

	if self.lookWardrobeOpen then
		if self.lookWardrobe:isOpen() then
			self.lookWardrobe:update(v30)
		else
			self:lookAfterClosed()
		end
	end

	if self.dressMeasureAt and self.time >= self.dressMeasureAt then
		self.dressMeasureAt = nil
		self:measureDressRoom()
	end

	if self.dressShift ~= self.dressTarget then
		local dressShift = self.dressShift + (self.dressTarget - self.dressShift) * (1 - math.exp(v30 * -6))

		if math.abs(self.dressTarget - dressShift) < 0.5 then
			dressShift = self.dressTarget
		end

		self.dressShift = dressShift
	end

	self.localPlayer:update(v27, self.me)
	self.holdSkills:update()

	for k in self.queuedUses do
		local gear = Classes[self.class].gears[k]

		if not (self.time >= (self.useReady[gear] or 0)) then
			continue
		end

		self.queuedUses[k] = nil
		self:useGear(k, true)
	end

	self:updatePlaceMarker()
	self:updateBunkerPrompt()
	self.controls:setFireVisible(not (self.me.downed or self.over or self.paused))

	if self.cardLevels.Adrenaline then
		local adrenalineOn = Cards.adrenalineOn(self.cardLevels, self.me.hp / math.max(self.me.maxHp, 1))

		if adrenalineOn ~= self.adrenalineOn then
			self.adrenalineOn = adrenalineOn
			Cards.applyTo(self.cardStats, self.cardLevels, {
				adrenaline = adrenalineOn,
				overdrive = self.overdriveOn
			})
		end
	end

	local v31 = 1 - math.clamp((self.dashReadyAt - self.time) / self.dashCooldown, 0, 1)
	local v32 = self:canDash() or self.localPlayer:isDashing()
	self.hud:setDash(v31, v32, self.controls.usingTouch)
	self.controls:setDash(v31, v32)
	self.mapView:update(v30, self.localPlayer.x, self.localPlayer.y)

	if self.night then
		self.night:update(v30)
	end

	if self.stormNight then
		self.stormNight:update(v30)
	end

	self.enemies:update(v30, self.time)
	self.necro:update(v30, self.time)
	self:updateLocks()
	self:updateBuffStats()
	self:updateFollowRings()
	self:updateFollowFx()
	self:updateFields()
	self:updateLaunches()
	self:updatePatientEye()
	self.players:update(v30, self.time)
	self.titan:update(v30, self.time)
	self.dashViews:update()
	self.structures:update(v30, self.time)
	self.drones:update(self.serverTime + (self.time - self.serverTimeAt))
	self.petSkillViews:update(v30, self.serverTime + (self.time - self.serverTimeAt))
	self.bullets:update(v30)
	self.dojo:update(v30)
	self.beams:update(v30)
	self.ninja:update(v30)
	self.hazards:update(v30)
	self.bossViews:update(v30)

	if self.raidViews then
		self.raidViews:update(v30)
	end

	self.tideViews:update(v30)
	self.labGunViews:update(v30)
	self.brawlerViews:update(v30)
	self.frostViews:update(v30)
	self.winterGuns:update(v30)
	self.mechanistViews:update(v30)
	self.ultViews:update(v30)
	self:updateUltState()

	if self.skyMech then
		self.skyMech:update(v30)
	end

	self.scrapViews:update()
	self.dropViews:update(self.time)
	self.dropPods:update(self.time)
	self.burrows:update()

	self.effects:update(v29)

	if self.pixel then
		self.pixel:update(v29)
	end

	self:updateCamera(v30)
	self:updateWarp()
	self:updateCallFlash()
	self.airStrikes:update()

	if self.comboHold then
		self.hud:holdCombo(v30)
	end

	self.hud:update(v26)
	self.cardPicker:update(v26)
	self:updateCardPops(v26)
	self:updateFireHops(v30)

	if self.tutorial then
		self.tutorial:update(v30)
	end

	if self.rescue then
		self.rescue:update(v30)
	end

	if self.hints then
		self.hints:update(v30)
	end

	if self.shootHint then
		self.shootHint:update(v30)
	end

	self.results:update(v30)

	local v34 = not self.over
		and not (self.dressing or self.me.downed)
		and not self.settingsWindow:isOpen()
		and (not self.tutorial or self.tutorial.step ~= "Victory")

	if v34 then
		local won = self.rescue and self.rescue.won
		v34 = not won
	end

	local v35 = nil

	if InputMode.isGamepad() then
		local screenStick = InputMode.screenStick(Enum.KeyCode.Thumbstick2)

		if v34 then
			if screenStick.Magnitude > 0.35 then
				v34 = not Gamepad.isFocused()
			else
				v34 = false
			end
		end

		if v34 then
			local localPlayer = self.localPlayer
			v35 = self.view:worldToScreen(localPlayer.x, localPlayer.y + localPlayer:gunHeight()) + screenStick.Unit * 170
		end
	else
		v34 = v34 and not self.controls.usingTouch
	end

	self.crosshair:update(v30, v34, v35)
	self.profiler:frame(v30)
end

function Match:devCameraFocus(devCameraX: number, devCameraY: number, p: number)
	local devCameraSlot = workspace:GetAttribute("DevCameraSlot")

	if typeof(devCameraSlot) == "number" then
		local view = self.players:getView(devCameraSlot)

		if view and view.ready then
			devCameraX = view.x
			devCameraY = view.y
		end
	end

	local devCameraFixed = workspace:GetAttribute("DevCameraFixed")

	if typeof(devCameraFixed) == "string" then
		local v26, v27 = string.match(devCameraFixed, "^%s*(-?[%d%.]+)%s*,%s*(-?[%d%.]+)%s*$")

		if v26 and v27 then
			devCameraX = tonumber(v26)
			devCameraY = tonumber(v27)
		end
	end

	local devCameraEase = workspace:GetAttribute("DevCameraEase")

	if typeof(devCameraEase) == "number" and devCameraEase > 0 and self.devCameraX and p > 0 then
		local v26 = 1 - math.exp(-p / devCameraEase)
		devCameraX = self.devCameraX + (devCameraX - self.devCameraX) * v26
		devCameraY = self.devCameraY + (devCameraY - self.devCameraY) * v26
	end

	self.devCameraX = devCameraX
	self.devCameraY = devCameraY
	return devCameraX, devCameraY
end

function Match:updateCamera(value: number?)
	local x2 = self.localPlayer.x
	local focusY = self.localPlayer.y
	local v26 = self.spectateSlot and self.players:getView(self.spectateSlot)

	if v26 and v26.ready then
		x2 = v26.x
		focusY = v26.y
	end

	if isStudio then
		x2, focusY = self:devCameraFocus(x2, focusY, value or 0)
	end

	self.focusX = x2
	self.focusY = focusY
	local visibleSize, v27 = self.view:getVisibleSize()

	if self.raidViews then
		focusY -= self.raidViews:cameraPull(value or 0, focusY, v27)

		x2 += self.raidViews:cameraLead(value or 0, x2, visibleSize)
	end

	if self.dressShift ~= 0 then
		x2 += self.dressShift / self.view.scale
	end

	if (self.cameraLift or 0) > 0 and not self.spectateSlot then
		focusY -= self.cameraLift
	end

	local camera = self.map.camera or self.map.bounds
	local v28 = self.map.camera and 0 or self.pixel and 0 or 260
	local v29 = clampCamera(x2, camera.minX, camera.maxX, visibleSize, v28) -- inferred equivalent call
	local v30 = clampCamera(focusY, camera.minY, camera.maxY, v27, v28) -- inferred equivalent call

	if self.farGround then
		local v31 = v29 * self.parallax
		local v32 = v30 * self.parallax
		local groundDrift = self.groundDrift

		if groundDrift then
			v31 += groundDrift.X * self.time
			v32 += groundDrift.Y * self.time
		end

		if self.underFar then
			local pixelUnit = self.view.pixelUnit or 1
			v31 = math.round(v31 / pixelUnit) * pixelUnit
			v32 = math.round(v32 / pixelUnit) * pixelUnit
		end

		local udim = UDim2.fromScale(v31, v32)

		if udim ~= self.farPosition then
			self.farPosition = udim
			self.farGround.Position = udim

			if self.underFar then
				self.underFar.Position = udim
			end
		end

		self.ground:update(v29 - v31, v30 - v32, visibleSize, v27)
	else
		self.ground:update(v29, v30, visibleSize, v27)
	end

	if self.cameraKickState and self.pixel then
		local cameraOffset, v31 = Recoil.cameraOffset(
			self.cameraKickState,
			self.pixel.sprites.unit,
			Settings.get("shake")
		)
		v29 += cameraOffset
		v30 += v31
	end

	if value and self.shakeAmount > 0.05 then
		local v31 = self.shakeAmount / self.view.scale
		v29 += (math.random() * 2 - 1) * v31
		v30 += (math.random() * 2 - 1) * v31
		self.shakeAmount *= math.exp(-12 * value)
	end

	self.view:setCamera(v29, v30)
end

function Match:leaveMatch()
	if self.leaving or self.over then
		return
	end

	self.leaving = true
	self.request:FireServer("Leave", "Results")
	task.delay(5, function()
		if not (self.gone or self.over) then
			self.leaving = false
		end
	end)
end

function Match:canLeave()
	local v26 = not (self.over or self.lastStand or self.tutorial or self.trialMode or self.boardedAt)

	if v26 then
		local cleared = self.raidViews and self.raidViews.cleared
		return not cleared
	end

	return v26
end

function Match:toggleSettings()
	local settingsWindow = self.settingsWindow

	if settingsWindow:isOpen() then
		settingsWindow:close()
		return
	end

	self.controls:release()
	settingsWindow:open()
end

function Match:destroy()
	LowEnd.setPaused(false, "stand")
	self.gone = true
	self.gunLoops:destroy()
	self.soloPause:destroy()
	self.holdSkills:destroy()
	LowEnd.setScene(nil)

	if self.warpMusic then
		Music.setSpeed(1, 0)
	end

	self:lookAfterClosed(true)

	if self.rescue then
		self.rescue:destroy()
	end

	if self.shootHint then
		self.shootHint:destroy()
		self.shootHint = nil
	end

	if self.unregisterLookPad then
		self.unregisterLookPad()
	end

	for _, connection in self.connections do
		connection:Disconnect()
	end

	TopBar.unbind(self)
	self.structures:stopSounds()
	self.crosshair:destroy()
	self.playerList:destroy()
	self.dropViews:destroy()
	self.dropPods:destroy()
	self.burrows:destroy()
	self.petSkillViews:destroy()
	self.beams:destroy()
	self.bossViews:destroy()

	if self.raidViews then
		self.raidViews:destroy()
	end

	self.tideViews:destroy()

	if self.skyMech then
		self.skyMech:destroy()
		self.skyMech = nil
	end

	self.labGunViews:destroy()
	self.brawlerViews:destroy()
	self.frostViews:destroy()
	self.winterGuns:destroy()
	self.mechanistViews:destroy()
	self.ultViews:destroy()

	if self.stormNight then
		self.stormNight:destroy()
	end

	self.airStrikes:destroy()
	self.cardPicker:destroy()

	if self.pixel then
		self.pixel:destroy()
	end

	self.view:destroy()
end

return Match