local RunService = game:GetService("RunService")

local Ultimates = {}
Ultimates.enabled = true

function Ultimates.on()
	if Ultimates.enabled == true then
		return true
	elseif Ultimates.enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

Ultimates.unlockLevel = 10
Ultimates.max = 100
Ultimates.killGain = 0.2
Ultimates.killCap = 6
Ultimates.healGain = 10
Ultimates.healCap = 6
Ultimates.sendGap = 0.5

Ultimates.fastLength = 1.5
Ultimates.bossCap = 0.05
Ultimates.bossCapMap = 0.08

Ultimates.raidBosses = { KrakenHead = true, OverseerArm = true, OverseerEye = true }
Ultimates.raidCap = 0.01
Ultimates.raidCapMap = 0.02
Ultimates.bigRadius = 23
Ultimates.takenFloor = 0.3

Ultimates.budget = { perSlot = 400, perMatch = 800 }

Ultimates.tiers = {
	Common = { rate = 0.7, floor = 1.6, deep = 0.4 },
	Uncommon = { rate = 0.7, floor = 1.6, deep = 0.45 },
	Rare = { rate = 0.6, floor = 1.6, deep = 0.5 },
	Epic = { rate = 0.5, floor = 1.6, deep = 0.55 },
	Legendary = { rate = 0.4, floor = 3.3, deep = 0.6 }
}

Ultimates.floorBase = 7.5

Ultimates.startValue = 50

Ultimates.list = {
	Survivor = {
		id = "SentryDrop",
		charge = 0.9,
		name = "Sentry Drop",
		short = "Drop a giant twin-gun sentry right where you stand.",
		tier = "Common",
		windup = 0.4,
		duration = 15,
		size = 88,
		landRadius = 240,
		landPush = 120,
		fireGap = 0.07,
		fireRange = 500,
		blastRadius = 260,
		hpShare = 1,
		split = { land = 1, blast = 1 },
		walk = { shot = 0.22 },
		deep = 0.25,
		shotFloor = 0.5
	},
	Marksman = {
		id = "SatelliteStrike",
		charge = 1.2,
		name = "Satellite Strike",
		short = "Lock four satellite beams onto the biggest hordes.",
		tier = "Uncommon",
		windup = 0.8,
		range = 800,
		beams = 4,
		beamGap = 0.3,
		beamTime = 1.6,
		radius = 180,
		tick = 0.2,
		follow = 120,
		spotGap = 260,
		hpShare = 1,
		split = { tick = 0.25 }
	},
	Engineer = {
		id = "Thunderhead",
		charge = 0.9,
		name = "Thunderhead",
		short = "Launch a storm drone that brews a thundercloud over you.",
		tier = "Rare",
		windup = 0.5,
		duration = 11.5,
		deep = 0.4,
		stormFill = 0.6,
		finaleWarn = 0.5,
		finaleRadius = 350,
		finaleShare = 1,
		finalePush = 80,
		finaleDown = 0.5,
		finaleFade = 0.5,
		radius = 450,
		strikeGap = 0.15,
		chains = 3,
		chainRange = 160,
		hpShare = 1,
		groundRadius = 50,
		walk = { bolt = 0.55, chain = 0.25, ground = 0.25 }
	},
	Medic = {
		id = "Miracle",
		charge = 1,
		name = "Miracle",
		short = "Revive every downed squadmate and heal the whole squad.",
		tier = "Rare",
		windup = 0.3,
		reviveShare = 0.5,
		reviveGrace = 1,
		healShare = 0.6,
		hotShare = 0.05,
		hotTime = 4
	},
	Demolitionist = {
		id = "BlastBarrage",
		charge = 1.3,
		name = "Blast Barrage",
		short = "Hurl a storm of bombs in every direction.",
		tier = "Epic",
		windup = 0.4,
		bombs = 48,
		gap = 0.0625,
		inner = 80,
		outer = 450,
		spin = 2.4,
		radius = 125,
		big = 4,
		bigAt = 2.5,
		bigGap = 0.1,
		bigDistance = 380,
		bigRadius = 150,
		push = 60,
		hpShare = 1,
		split = { hit = 1, big = 1 }
	},
	Cryo = {
		id = "Whiteout",
		charge = 0.9,
		name = "Whiteout",
		short = "Flash-freeze everything around you, then summon a blizzard.",
		tier = "Epic",
		windup = 0.4,
		radius = 450,
		freeze = 2.5,
		duration = 10,
		deep = 0.55,
		tick = 0.5,
		hpShare = 1,
		walk = { tick = 0.2 },
		slow = 0.6,
		bossSlow = 0.3
	},
	Chemist = {
		id = "PlagueFog",
		charge = 1,
		name = "Plague Fog",
		short = "A plague fog blankets the whole map and poisons every zombie.",
		tier = "Epic",
		mapWide = true,
		windup = 0.3,
		spread = 1.5,
		duration = 12,
		check = 0.25,
		stacks = 3,
		deep = 0.4,
		weakBonus = 0.2,
		weakTime = 6
	},
	Brawler = {
		id = "SkyStomp",
		charge = 1.5,
		name = "Sky Stomp",
		short = "Leap into the sky and stomp the ground into pieces.",
		tier = "Epic",
		windup = 0.8,
		invincible = 0.8,
		radius = 680,
		down = 1.5,
		opening = 0.3,
		life = 1.3,
		hpShare = 1,
		split = { slam = 1 }
	},
	Sentinel = {
		id = "IronBulwark",
		charge = 0.75,
		stage = 1.4,
		name = "Iron Bulwark",
		short = "Raise an armored wall around you, lined with turrets.",
		tier = "Legendary",
		mapWide = true,
		windup = 0.4,
		startRadius = 30,
		expand = 0.35,
		radius = 220,
		segments = 8,
		wallHalf = 24,
		pushTo = 280,
		down = 0.5,
		duration = 10,
		taken = 0.7,
		turrets = 8,
		flameRange = 200,
		flameCone = 60,
		flameGap = 0.2,
		flameHits = 8,
		burnShare = 0.17,
		burnTime = 3,
		gunRange = 600,
		gunGap = 0.08,
		ringRadius = 900,
		ringTime = 0.4,
		filterTime = 1,
		hpShare = 1,
		split = { land = 0.3, flame = 0.3, gun = 0.5, ring = 1 },
		uncapped = true,
		bigShare = 0.5
	},
	Titan = {
		id = "TitanSquad",
		charge = 0.85,
		stage = 3,
		name = "Titan Squad",
		short = "Call two titan mechs to fight beside you.",
		tier = "Legendary",
		mapWide = true,
		windup = 0.6,
		mechs = 2,
		landRadius = 240,
		duration = 10,
		speed = 157,
		orbit = 250,
		nearHorde = 90,
		gunGap = 0.1,
		gunRange = 420,
		missileGap = 1.5,
		missiles = 8,
		missileRadius = 80,
		missileTime = 0.6,
		stompGap = 1.5,
		stompRadius = 110,
		salvoAt = 1.5,
		salvoLand = 3,
		salvoChain = 0.03,
		liftRadius = 200,
		liftBurnShare = 0.17,
		liftTime = 1,
		hpShare = 1,
		split = {
			land = 1,
			gun = 0.5,
			missile = 1,
			stomp = 0.5,
			lift = 1
		},
		uncapped = true,
		bigShare = 0.5
	},
	Necromancer = {
		id = "ReapersSweep",
		charge = 1,
		stage = 2,
		name = "Reaper's Sweep",
		short = "The reaper rises and rakes the whole screen.",
		tier = "Legendary",
		mapWide = true,
		windup = 1,
		rise = 0.8,
		life = 2,
		instant = true,
		push = 40,
		hpShare = 1,
		split = { rake = 1 }
	},
	Ninja = {
		id = "Issen",
		charge = 1.2,
		stage = 3,
		name = "Issen",
		short = "Time stops. Your shadows strike, and one flash cuts them all.",
		tier = "Legendary",
		mapWide = true,
		windup = 0,
		invincible = 0.6,
		pause = 2.7,
		cloneFrom = 0.2,
		cloneTo = 2.6,
		slashAt = 1.7,
		slashTime = 0.2,
		kanji = { 2.2, 2.6 },
		hitAt = 2.7,
		life = 3,
		instant = true,
		hpShare = 1,
		split = { hit = 1 }
	},
	Tidecaller = {
		id = "KrakenRising",
		charge = 1.1,
		name = "Kraken Rising",
		short = "Giant tentacles rise all over the map and slam down.",
		tier = "Legendary",
		mapWide = true,
		windup = 0.1,
		tentacles = 10,
		gap = 0.2,
		ofLimit = true,
		slams = { 0.3, 0.8, 1.3, 1.8 },
		finalAt = 4.2,
		sinkAt = 4.4,
		life = 5,
		radius = 180,
		hpShare = 1,
		split = { slam = 0.175, final = 0.45 },
		soakTime = 3,
		spotGap = 200
	},
	Mechanist = {
		id = "BotRain",
		charge = 1,
		stage = 3.4,
		ofLimit = true,
		name = "Bot Rain",
		short = "Giant self-destructing bots rain down across the map.",
		tier = "Legendary",
		mapWide = true,
		windup = 0.4,
		instant = true,
		passes = { 0.65, 1.4, 2.15, 2.9 },
		pulses = {
			{ 0.4, 0.9 },
			{ 1.15, 1.65 },
			{ 1.9, 2.4 },
			{ 2.65, 3.15 }
		},
		finalAt = 3.4,
		life = 4,
		hpShare = 1,
		split = { rain = 0.15, final = 0.4 },
		heatBonus = 0.2,
		heatTime = 2
	},
	Frostbreaker = {
		id = "WinterSweep",
		charge = 1,
		stage = 2.2,
		name = "Winter Sweep",
		short = "A blizzard freezes every zombie on the map, then shatters them.",
		tier = "Legendary",
		mapWide = true,
		windup = 0.5,
		freeze = 2,
		ofLimit = true,
		ticks = { 0.9, 1.5, 2, 2.2 },
		tickShares = { 0.2, 0.2, 0.25, 0.35 },
		life = 2.6,
		instant = true,
		hpShare = 1,
		split = { freeze = 0 }
	}
}

Ultimates.byClass = Ultimates.list

local v = {}

for k, item in Ultimates.list do
	item.class = k
	item.icon = item.icon or `ult_{k}`
	item.rate = Ultimates.tiers[item.tier].rate
	item.windup = item.windup or 0
	local bossCap = item.bossCap

	if not bossCap then
		if item.tier == "Legendary" and item.mapWide then
			bossCap = Ultimates.bossCapMap
		else
			bossCap = Ultimates.bossCap
		end
	end

	item.bossCap = bossCap

	local raidCap = item.raidCap

	if not raidCap then
		if item.tier == "Legendary" and item.mapWide then
			raidCap = Ultimates.raidCapMap
		else
			raidCap = Ultimates.raidCap
		end
	end

	item.raidCap = raidCap

	v[item.id] = item
end

function Ultimates.of(p: string?)
	if p then
		return Ultimates.list[p]
	end

	return nil
end

function Ultimates.byId(p: string?)
	if p then
		return v[p]
	end

	return nil
end

function Ultimates.piece(p, p2: string)
	return p.split and p.split[p2] or 1
end

function Ultimates.timeOf(p, p2: number, flag: boolean?)
	local stage = p.stage

	if flag and stage then
		if p2 <= stage then
			return p2 * Ultimates.fastLength / stage
		end

		return p2 - stage + Ultimates.fastLength
	end

	return p2
end

function Ultimates.bulwarkRadius(data, p: number)
	local expand = data.expand or 0
	local startRadius = data.startRadius or data.radius

	if expand <= 0 or expand <= p then
		return data.radius
	end

	local v2 = math.max(0, p / expand)
	return startRadius + (data.radius - startRadius) * (1 - (1 - v2) * (1 - v2))
end

function Ultimates.legendary(p): boolean
	return p ~= nil and p.tier == "Legendary"
end

return Ultimates