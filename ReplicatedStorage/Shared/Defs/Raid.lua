local RunService = game:GetService("RunService")

local Enemies = require(script.Parent.Enemies)
local Waves = require(script.Parent.Waves)

local Raid = {}
Raid.enabled = true

function Raid.on()
	if RunService:IsStudio() and workspace:GetAttribute("RaidOff") == true then
		return false
	end

	if Raid.enabled == true then
		return true
	elseif Raid.enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

Raid.mapId = "KrakenDeck"

Raid.crossServer = true
Raid.unlockWave = 30

Raid.devAlwaysOpen = false
function Raid.devOpen(flag: boolean?)
	return flag == true and Raid.devAlwaysOpen and workspace:GetAttribute("RaidLockPreview") ~= true
end

function Raid.announcesUnlock(flag: boolean): boolean
	if Raid.on() then
		return not Raid.devOpen(flag)
	end

	return false
end

Raid.mobWave = 25

Raid.mobs = { "Walker", "Runner", "Spitter", "Exploder", "Brute" }
Raid.startDiamonds = 2500

Raid.supply = {
	interval = { 15, 22 },
	diamondChance = 0.7,
	amountScale = 2,
	minAmount = 600
}

Raid.killDiamonds = 1.5
Raid.maxMobs = 38

Raid.B = Enemies.Giant.maxHp * Waves.bossHpScale(30, 1)

Raid.party = { hp = 0.75, mobHp = 0, gap = 0, count = 0 }
function Raid.partyScale(p, p2: string, p3: number)
	return 1 + (p and p[p2] or 0) * (math.max(1, p3) - 1)
end

function Raid.hpScale(p: number)
	return Raid.partyScale(Raid.party, "hp", p)
end

function Raid.mobScale(p: number)
	return (math.max(1, p) - 1) * 0.6 + 1
end

function Raid.mobCap(p: number, p2: number)
	return (math.min(Waves.maxAlive - 10, (math.floor(p * Raid.mobScale(p2) + 0.5))))
end

Raid.order = { "Land", "Board", "T1", "Lull", "T2", "Lull", "T3", "Head" }
Raid.landTime = 12
Raid.heliTime = 2
Raid.boardTime = 40
Raid.boardSpread = 28
Raid.lullTime = 8
Raid.lullMobs = 40

Raid.trickleEvery = 4
Raid.trickleSize = { 4, 5 }

Raid.tentacleTrickle = {
	every = 3,
	size = { 5, 6 },
	max = 55
}

Raid.tentaclePhases = {
	T1 = { kills = 4, cap = 2, hp = 0.24 },
	T2 = { kills = 6, cap = 3, hp = 0.21 },
	T3 = { kills = 8, cap = 4, hp = 0.18 }
}

Raid.respawnTime = 3
Raid.neighborRange = 330
Raid.headHp = 4.5

Raid.headLineBase = 200
function Raid.headLines(p: number)
	return (math.round(Raid.headLineBase * Raid.hpScale(p)))
end

Raid.headTentacleHp = 0.072
Raid.headRespawnTime = 4
Raid.headKillWeak = 1

function Raid.headTentacleCount(value: number, flag: boolean, value2: number?)
	local stage = Raid.stages[math.clamp(value2 or 1, 1, #Raid.stages)]

	if flag then
		return stage.rage[math.clamp(value, 1, #stage.rage)]
	end

	return stage.tentacles
end

Raid.breaks = {
	{ at = 0.7, side = "Left", x = -320 },
	{ at = 0.3, side = "Right", x = 320 }
}

Raid.breakTiming = {
	warn = 3.5,
	sink = 1,
	share = 0.15,
	shield = 1,
	inset = 60,
	slamAt = { 0.9, 1.9, 2.75 }
}

Raid.stages = {
	{
		tentacles = 5,
		rage = { 5, 5, 5, 5 },
		laneCount = { 3, 4, 4, 5 },
		laneGap = { 240, 180, 160, 130 }
	},
	{
		tentacles = 4,
		rage = { 4, 4, 4, 4 },
		laneCount = { 3, 3, 4, 4 },
		laneGap = { 240, 240, 130, 130 }
	},
	{
		tentacles = 3,
		rage = { 3, 3, 4, 4 },
		laneCount = { 2, 2, 3, 3 },
		laneGap = { 240, 240, 130, 130 }
	}
}

function Raid.breakTiles(data, p: string, p2: number)
	local tileSize = data.tileSize
	local minX = data.bounds.minX
	local result = {}

	for k, tile in data.tiles do
		local v = string.split(tile, "")

		for i = 1, #v do
			local v2 = minX + (i - 1) * tileSize

			if v[i] == "." and (p == "Left" and v2 + tileSize <= p2 or p == "Right" and p2 <= v2) then
				v[i] = "~"
			end
		end

		result[k] = table.concat(v)
	end

	return result
end

function Raid.breakDeck(p, p2: string, p3: number)
	local clone = table.clone(p)

	if p2 == "Left" then
		clone.left = p3
		return clone
	end

	clone.right = p3

	return clone
end

Raid.headAttackEvery = { 2.5, 2.2, 1.9, 1.6 }
Raid.rageAttackRate = 0.8
Raid.headTentacleAttacks = {
	{ "Slam", 3 },
	{ "Drag", 3 }
}

Raid.riseTime = 0.8
Raid.riseCalm = 1
Raid.headRiseTime = 3

Raid.headBands = { 0.7, 0.4, 0.2 }
Raid.bandPause = 1.5
Raid.enrageRate = 0.7
Raid.warnFloor = 0.7

Raid.patterns = {
	Slam = {
		warn = 1.2,
		width = 82,
		length = 300,
		share = 0.3,
		push = 120,
		down = 2.5,
		weak = 1.5
	},
	Double = { gap = 0.6 },
	Chain = {
		warn = 1.2,
		gap = 0.45,
		share = 0.25,
		solo = 2,
		squad = 3
	},
	Grab = {
		warn = 1,
		range = 320,
		mark = 44,
		pull = 220,
		pullTime = 2,
		dps = 0.06,
		squeeze = 1.5,
		breakShare = 0.06,
		timeout = 4,
		release = 0.2,
		every = 10
	},
	Drag = {
		warn = 1.2,
		slamShare = 0.3,
		gap = 0.4,
		time = 0.6,
		arc = 90,
		width = 70,
		rootSafe = 60,
		share = 0.2,
		push = 160,
		lie = 0.8,
		lead = 0.5
	},
	Crossfire = { warn = 1.2 },
	Breach = {
		warn = 1.2,
		near = { 200, 400 },
		burst = 90,
		burstShare = 0.25,
		push = 120,
		slamWarn = 1,
		slamLength = 240,
		slamEvery = 3,
		share = 0.25,
		hp = 0.5,
		every = 12,
		everySolo = 16
	},
	Surge = {
		warn = 1,
		rageWarn = 0.8,
		rows = 4,
		hits = {
			{ 1, 2 },
			{ 1, 2 },
			{ 1, 2 },
			{ 2, 2 }
		},
		rageHits = {
			{ 2, 2 },
			{ 2, 2 },
			{ 2, 3 },
			{ 2, 3 }
		},
		both = 0.35,
		rageBoth = 0.6,
		time = 2.5,
		share = 0.35,
		push = 120,
		stagger = 0.5,
		weakTime = 3,
		weak = 1.5
	},
	Tidal = {},
	Whirl = {
		warn = 1.5,
		time = 6,
		pull = 120,
		pullSolo = 80,
		slamEvery = 2.2
	},
	Call = { warn = 1.2, mobs = 10, every = 20 },
	Lanes = {
		warn = 1.5,
		rageWarn = 1.2,
		speed = 700,
		share = 0.35,
		push = 120,
		stagger = 0.5,
		width = 120,
		chunk = { length = 100, gap = 220, speed = 430, lead = 0.45 }
	}
}

Raid.warnMax = { 2, 2, 3, 3 }

Raid.safeGround = { share = 0.2, perPlayer = 5 }

Raid.bunkerHit = { perShare = 667, scale = 3, gap = 1.5 }

Raid.schedule = {
	T1 = {
		rest = { 1.2, 2 },
		list = {
			{ "Slam", 3 },
			{ "Double", 2 }
		},
		surge = 8
	},
	T2 = {
		rest = { 1, 1.8 },
		list = {
			{ "Chain", 3 },
			{ "Drag", 3 },
			{ "Slam", 2 }
		},
		surge = 7,
		wave = 13
	},
	T3 = {
		rest = { 1, 1.6 },
		list = {
			{ "Crossfire", 3 },
			{ "Breach", 2 },
			{ "Slam", 1.5 },
			{ "Drag", 1.5 }
		},
		surge = 6.5,
		wave = 11
	},
	Head1 = {
		rest = { 2, 3 },
		list = {},
		surge = 5.5,
		wave = 11
	},
	Head2 = {
		rest = { 2, 3 },
		list = {
			{ "Whirl", 1 }
		},
		call = true,
		surge = 5.5,
		wave = 11
	},
	Head3 = {
		rest = { 2, 3 },
		list = {},
		surge = 5,
		wave = 9
	},
	Rage = {
		rest = { 1, 1.5 },
		list = {},
		surge = 4.5,
		wave = 8
	}
}

Raid.rewards = {
	Clear = { medals = 2, crate = 1.35 },
	Head = { medals = 1, crate = 0.5 },
	HeadHalf = { medals = 1, crate = 0.5 },
	T3 = { medals = 1, crate = 0 },
	T2 = { medals = 1, crate = 0 }
}

Raid.crateSeries = "Kraken"

Raid.seasonXpScale = 0.5

Raid.shop = { crate = 10 }

Raid.overseer = {
	enabled = true,
	hardHp = 1.6,
	hardDamage = 1.4,
	hardGap = 0.8,
	hardMobs = 1.3,
	party = {
		hp = 0.75,
		mobHp = 0,
		gap = 0,
		count = 0,
		extraFrom = 3
	},
	order = { "Cell1", "Hall", "Cell2", "Arms", "Eye", "Escape" },
	cellHp = 1.4,
	cell1 = {
		kills = 80,
		time = 90,
		every = 2.6,
		count = { 5, 7 },
		cap = 47,
		tanks = 2,
		tankAt = { 18, 45 },
		tankMobs = 6
	},
	cellClear = { stuckLeft = 3, stuckTime = 20 },
	hall = { rest = 2, maxTime = 12 },
	cell2 = {
		kills = 105,
		time = 100,
		every = 2.4,
		count = { 5, 8 },
		cap = 52
	},
	mechFrom = { Cell2 = true, Arms = true, Eye = true, Escape = true },
	mechShare = 0.4,
	mechWeights = { SentryBot = 0.5, PatrolDrone = 0.5 },
	shieldMax = 0,
	flyMargin = 60,
	gate = { close = 8 },
	bossScale = 1.5,
	hitBodies = {
		OverseerArm = { top = -148, bottom = 2 },
		OverseerEye = { top = -116, bottom = 98 }
	},
	arms = {
		hp = 2.2,
		aim = 1.2,
		lock = 0.4,
		slam = 0.3,
		carry = 1,
		crush = 1,
		stuck = 2.5,
		rise = 0.6,
		mark = 50,
		hover = 170,
		follow = 900,
		structureShare = 0.5,
		twinFrom = 3,
		upTaken = 0.25,
		bonus = 800,
		trickleEvery = 3.2,
		trickleCount = { 3, 4 },
		cap = 30
	},
	eye = {
		hp = 34,
		lineBase = 200,
		rest = 3,
		rage = 0.3,
		rageGap = 0.8,
		trickleEvery = 3.6,
		trickleCount = { 3, 4 },
		cap = 30
	},
	structures = {
		sentry = 1.2,
		drone = 6,
		shot = 4,
		laser = 25,
		armDrop = 60,
		armRadius = 80,
		bunker = 6,
		grabOccupied = 100,
		grab = 300,
		repair = 0.5,
		mechRange = 260
	},
	escape = {
		time = 75,
		descend = 2.5,
		boardWait = 5,
		radius = 180,
		trickleEvery = 1,
		trickleCount = { 8, 12 },
		cap = 46,
		caps = { 150, 170, 180, 190 },
		mechShare = 0.25,
		mechMax = 30,
		mechWeights = { PatrolDrone = 0.6, SentryBot = 0.4 },
		debris = {
			first = 3,
			every = 4,
			count = 4,
			warn = 1,
			radius = 70,
			structure = 35,
			share = 0.1,
			nearStructure = 0.5,
			spread = 220,
			structureSpread = 90
		},
		blast = {
			first = 2,
			everyFrom = 4,
			everyTo = 1.5,
			countFrom = 1,
			countTo = 2,
			warn = 0.8,
			radius = 90,
			share = 0.12,
			structure = 40,
			spread = 260
		},
		fire = {
			deco = {
				start = 6,
				every = 3,
				max = 24,
				gap = 80,
				keep = 220,
				tankShare = 0.3,
				debrisShare = 0.25
			},
			pool = {
				radius = 60,
				max = 6,
				keep = 220,
				lane = 40,
				tick = 0.5,
				share = 0.04,
				structure = 8,
				nearCells = 3
			}
		},
		npc = {
			every = 0.15,
			gun = "AK47",
			range = 460,
			offset = { 0, 70 },
			hang = {
				x = -30,
				y = 8,
				feet = 12,
				from = 0.4,
				every = 0.3
			}
		}
	},
	patterns = {
		Grab = { carry = 1, share = 0.14, release = 0.15 },
		Jail = {
			carry = 1,
			tick = 0.03,
			floor = 0.1,
			breakAt = 0.8,
			stages = { 0.27, 0.53, 0.8 },
			hitMin = 0.1,
			hitMax = 0.35,
			hitFirst = 0.3,
			inside = 0.8,
			auto = { 2.5, 4 },
			glass = 50,
			grace = 1,
			refill = 6,
			close = 0.5
		},
		Laser = {
			warn = 1,
			sweep = 2.5,
			arc = 120,
			width = 40,
			length = 1800,
			share = 0.2,
			every = 7,
			eyeEvery = 5,
			eyeBeams = 2,
			twinFrom = 3,
			first = 3
		},
		Drones = {
			count = 3,
			max = 6,
			every = 12,
			first = 7,
			countPer = 1,
			maxPer = 2
		},
		Shutter = {
			warn = 0.8,
			time = 6,
			every = 18,
			first = 10,
			thick = 2,
			long = 10,
			count = 2
		},
		Shots = {
			every = 6,
			first = 4,
			warn = 0.6,
			radius = 12,
			share = 0.06,
			life = 5,
			cap = 140,
			capPer = 20,
			quiet = 1,
			fan = { count = 7, arc = 70, speed = 220 },
			ring = { count = 12, speed = 180 },
			stream = { count = 5, gap = 0.15, speed = 260 },
			eyeEvery = 6,
			rageEvery = 4.5,
			rageRing = 16
		},
		Hell = {
			first = 4,
			rest = 3,
			rageRest = 2.4,
			share = 0.05,
			life = 7,
			order = { "Spiral", "Fan", "DoubleRing", "Aimed", "Flower" },
			Spiral = {
				from = 1,
				lines = 2,
				turn = 100,
				gap = 0.12,
				time = 4,
				speed = 170
			},
			Fan = {
				from = 1,
				count = 9,
				arc = 80,
				times = 3,
				gap = 0.4,
				speed = 190,
				fans = 3
			},
			DoubleRing = { from = 0.7, count = 16, gap = 0.5, speed = 160 },
			Aimed = { from = 0.4, count = 8, gap = 0.1, speed = 200 },
			Flower = {
				from = 0.2,
				lines = 2,
				turn = 100,
				gap = 0.12,
				time = 4,
				speed = 150,
				ringEvery = 2,
				ringCount = 16,
				ringSpeed = 160
			}
		}
	},
	phaseWave = {
		Cell1 = 3,
		Hall = 4,
		Cell2 = 6,
		Arms = 9,
		Eye = 13,
		Escape = 15,
		Clear = 16
	},
	rewards = {
		Clear = { medals = 3, crate = 1.35 },
		Escape = { medals = 2, crate = 0.5 },
		EyeHalf = { medals = 1, crate = 0 },
		Eye = { medals = 1, crate = 0 },
		Arms = { medals = 1, crate = 0 }
	}
}

Raid.late = {
	on = true,
	kraken = {
		headHp = { 1, 2.2, 4.5, 7 },
		surgeShare = { 0.35, 0.4, 0.45, 0.45 },
		surgeHits = {
			[3] = { 2, 2 }
		},
		shell = {
			on = true,
			first = 6,
			every = { 16, 12, 12, 12 },
			rageEvery = { 16, 10, 10, 10 },
			radius = 60,
			follow = 0.7,
			lock = 0.8,
			share = { 0.2, 0.25, 0.25, 0.25 },
			retry = 0.5,
			giveUp = 4
		}
	},
	overseer = {
		hp = { 1, 2, 3, 4 },
		laserShare = { 0.2, 0.22, 0.23, 0.23 },
		rageLaserShare = { 0.2, 0.22, 0.22, 0.22 },
		armAims = { 1, 1, 2, 3 },
		extraFrom = 2,
		fans = 4,
		rageOverlap = 3,
		floor = {
			on = true,
			cell = 120,
			double = { 0, 0.35, 0.5, 0.5 },
			rageDouble = { 0, 1, 1, 1 },
			share = { 0.15, 0.18, 0.18, 0.18 },
			between = { 3, 2, 2, 2 },
			warnFirst = 1.4,
			warn = 1.3,
			zap = 0.2,
			inset = 8,
			insetDouble = 0,
			hide = 0.3,
			corner = 3,
			maxShots = 20,
			wait = 3,
			structure = 15,
			bunker = 40
		}
	}
}

function Raid.lateOn(p)
	return Raid.late.on and p.siegeLate == true
end

function Raid.shellOn(p)
	return Raid.lateOn(p) and Raid.late.kraken.shell.on
end

function Raid.floorOn(p)
	return Raid.lateOn(p) and Raid.late.overseer.floor.on
end

function Raid.lateValue(p, value: number)
	return p[math.clamp(value, 1, 4)]
end

function Raid.overseerEyeLines(p: number, flag: boolean?)
	return (math.max(1, (math.round(Raid.overseer.eye.lineBase * Raid.overseerHpScale(p, flag)))))
end

function Raid.overseerHpScale(p: number, flag: boolean?)
	if flag then
		return Raid.lateValue(Raid.late.overseer.hp, p)
	end

	return Raid.partyScale(Raid.overseer.party, "hp", p)
end

function Raid.overseerScale()
	return Raid.overseer.bossScale or 1
end

function Raid.overseerEyeCeiling(p)
	local eye = p.eye
	local core = p.core
	local ceilingY = eye.ceilingY or eye.y

	if core then
		return core.y - (core.y - ceilingY) * Raid.overseerScale()
	end

	return ceilingY
end

function Raid.overseerOn()
	local enabled = Raid.overseer.enabled

	if enabled == true then
		return true
	elseif enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

Raid.overseerBoss = {
	id = "Overseer",
	name = "The Overseer",
	medalName = "Lab Medals",
	medalIcon = "labMedal",
	art = "zombie_OverseerEye",
	mapId = "ZombieLab",
	engine = "Lab",
	unlockWave = 45,
	phaseWave = Raid.overseer.phaseWave,
	firstPhase = "Cell1",
	crateSeries = "Overseer",
	shop = { crate = 12 },
	locked = not Raid.overseerOn()
}

Raid.bosses = {
	{
		id = "Kraken",
		name = "The Kraken",
		medalName = "Kraken Medals",
		medalIcon = "krakenMedal",
		art = "zombie_KrakenHead",
		mapId = Raid.mapId,
		crateSeries = Raid.crateSeries,
		shop = Raid.shop,
		unlockWave = Raid.unlockWave,
		firstPhase = "Board"
	},
	Raid.overseerBoss,
	{ id = "Soon2", locked = true }
}

Raid.defaultBoss = "Kraken"
Raid.byBoss = {}

for _, boss in Raid.bosses do
	Raid.byBoss[boss.id] = boss
end

function Raid.noReward(value, p): boolean
	if p == "Land" then
		return true
	end

	local v

	if typeof(value) == "string" then
		v = Raid.byBoss[value]
	end

	local v2 = v or Raid.byBoss[Raid.defaultBoss]
	return v2 ~= nil and v2.firstPhase ~= nil and p == v2.firstPhase
end

function Raid.bossOf(value)
	local selected

	if typeof(value) == "string" then
		selected = Raid.byBoss[value]
	end

	return if selected and not selected.locked then selected else nil
end

function Raid.bossUnlockWave(value)
	local v

	if typeof(value) == "string" then
		v = Raid.byBoss[value]
	end

	local unlockWave = v and v.unlockWave

	if typeof(unlockWave) == "number" then
		return unlockWave
	end

	return Raid.unlockWave
end

function Raid.bossUnlocked(p, value, flag: boolean?): boolean
	if not Raid.bossOf(p) then
		return false
	end

	if Raid.devOpen(flag) then
		return true
	end

	if typeof(value) == "table" then
		value = value.bestWave
	end

	return typeof(value) == "number" and Raid.bossUnlockWave(p) <= value
end

function Raid.highestUnlockWave()
	local unlockWave = Raid.unlockWave

	for _, boss in Raid.bosses do
		if Raid.bossOf(boss.id) then
			unlockWave = math.max(unlockWave, Raid.bossUnlockWave(boss.id))
		end
	end

	return unlockWave
end

function Raid.bossLockedText(p)
	return `Unlocks at Normal wave {Raid.bossUnlockWave(p)}`
end

function Raid.bossesUnlockingAt(p: number)
	local ids = {}

	for _, boss in Raid.bosses do
		if not (Raid.bossOf(boss.id) and Raid.bossUnlockWave(boss.id) == p) then
			continue
		end

		table.insert(ids, boss.id)
	end

	return ids
end

function Raid.unlockCelebrateId(p: string)
	if p == Raid.defaultBoss then
		return "RaidUnlocked"
	end

	return `RaidUnlocked:{p}`
end

function Raid.labShutterTiles(p, data)
	local clone = table.clone(p)

	for i = data.row, data.row + data.rows - 1 do
		local v = clone[i + 1]

		if v then
			clone[i + 1] = string.sub(v, 1, data.col) .. string.rep("#", data.cols) .. string.sub(v, data.col + data.cols + 1)
		end
	end

	return clone
end

function Raid.labShutterRect(p, data)
	local tileSize = p.tileSize or 40
	local v = data.cols * tileSize
	local v2 = data.rows * tileSize
	return p.bounds.minX + data.col * tileSize + v / 2, p.bounds.minY + data.row * tileSize + v2 / 2, v, v2
end

function Raid.labGateTiles(p, data, flag: boolean)
	local clone = table.clone(p)
	local v = clone[data.row + 1]

	clone[data.row + 1] = string.sub(v, 1, data.colFrom) .. string.rep(
		flag and "." or "#",
		data.colTo - data.colFrom + 1
	) .. string.sub(v, data.colTo + 2)
	return clone
end

function Raid.bossOfCrate(p)
	for _, boss in Raid.bosses do
		if not boss.locked and boss.crateSeries == p then
			return boss.id
		end
	end

	return Raid.defaultBoss
end

function Raid.medalsOf(data, p: string?)
	if typeof(data) == "table" and typeof(data.raid) == "table" then
		data = data.raid
	end

	if typeof(data) ~= "table" then
		return 0
	end

	local v = p or Raid.defaultBoss
	local medals = nil

	if typeof(data.bosses) == "table" then
		local boss = data.bosses[v]

		if typeof(boss) == "table" then
			medals = boss.medals
		end
	elseif v == Raid.defaultBoss then
		medals = data.medals
	end

	if typeof(medals) == "number" and medals == medals then
		return (math.max(0, (math.floor(medals))))
	end

	return 0
end

Raid.phaseWave = {
	Land = 1,
	Board = 3,
	T1 = 6,
	Lull = 6,
	T2 = 9,
	T3 = 11,
	Head = 13,
	Clear = 16
}

function Raid.moneyAt(p: string)
	return Raid.moneyAtWave(Raid.phaseWave[p] or 1)
end

function Raid.moneyAtWave(p: number)
	local total = 0

	for i = 1, p - 1 do
		total += Waves.moneyPerWave(i)
	end

	return total
end

return Raid