local Enemies = {
	Walker = {
		name = "Zombie",
		maxHp = 7.5,
		speed = 66,
		damage = 6,
		radius = 20,
		diamonds = 2,
		color = Color3.fromRGB(125, 175, 95)
	},
	Runner = {
		name = "Runner",
		maxHp = 6,
		speed = 110,
		damage = 5,
		radius = 16,
		diamonds = 2,
		color = Color3.fromRGB(190, 200, 105)
	},
	Brute = {
		name = "Brute",
		maxHp = 42.5,
		speed = 47,
		damage = 14,
		radius = 32,
		react = "heavy",
		knockbackResist = 0.7,
		diamonds = 6,
		structureDamage = 3,
		color = Color3.fromRGB(95, 135, 80)
	},
	EliteBrute = {
		name = "Elite Brute",
		maxHp = 190,
		speed = 46,
		damage = 16,
		radius = 40,
		react = "heavy",
		knockbackResist = 0.9,
		diamonds = 12,
		structureDamage = 4,
		color = Color3.fromRGB(150, 100, 175)
	},
	Exploder = {
		name = "Bloater",
		maxHp = 15,
		speed = 66,
		damage = 4,
		radius = 23,
		react = "medium",
		diamonds = 3,
		behavior = "Exploder",
		color = Color3.fromRGB(200, 150, 90)
	},
	Spitter = {
		name = "Spitter",
		maxHp = 10,
		speed = 55,
		damage = 4,
		radius = 19,
		react = "medium",
		diamonds = 3,
		behavior = "Spitter",
		color = Color3.fromRGB(170, 190, 85)
	},
	FrostWalker = {
		name = "Frost Zombie",
		noTier = true,
		maxHp = 7.5,
		speed = 64,
		damage = 7,
		radius = 20,
		diamonds = 1,
		color = Color3.fromRGB(150, 190, 185)
	},
	Giant = {
		name = "Giant",
		maxHp = 1000,
		speed = 48,
		damage = 20,
		radius = 54,
		knockbackResist = 1,
		diamonds = 150,
		structureDamage = 5,
		boss = true,
		behavior = "Giant",
		color = Color3.fromRGB(110, 80, 130)
	},
	FrostGiant = {
		name = "Ice Giant",
		maxHp = 1600,
		speed = 42,
		damage = 24,
		radius = 58,
		knockbackResist = 1,
		diamonds = 150,
		structureDamage = 5,
		boss = true,
		behavior = "FrostGiant",
		color = Color3.fromRGB(170, 200, 215)
	},
	Leaper = {
		name = "Leaper",
		maxHp = 1000,
		speed = 52,
		damage = 22,
		radius = 54,
		knockbackResist = 1,
		diamonds = 150,
		structureDamage = 3,
		boss = true,
		behavior = "Leaper",
		look = "Giant",
		color = Color3.fromRGB(120, 110, 100)
	},
	SandPharaoh = {
		name = "Sand Pharaoh",
		maxHp = 1000,
		speed = 52,
		damage = 22,
		radius = 54,
		knockbackResist = 1,
		diamonds = 150,
		structureDamage = 3,
		boss = true,
		behavior = "SandPharaoh",
		noLap = true,
		look = "Leaper",
		color = Color3.fromRGB(205, 175, 120)
	},
	Wrecker = {
		name = "Wrecker",
		maxHp = 1400,
		speed = 46,
		damage = 22,
		radius = 56,
		knockbackResist = 1,
		diamonds = 150,
		structureDamage = 5,
		boss = true,
		behavior = "Wrecker",
		look = "Giant",
		color = Color3.fromRGB(127, 191, 164),
		escort = { Junker = 4, ScrapRat = 2 }
	},
	Junker = {
		name = "Junker",
		melee = true,
		maxHp = 7.5,
		speed = 64,
		damage = 6,
		radius = 20,
		diamonds = 2,
		behavior = "Junker",
		set = 2,
		role = "Walker",
		look = "Walker",
		color = Color3.fromRGB(127, 191, 164)
	},
	ScrapRat = {
		name = "Scrap Rat",
		maxHp = 6,
		speed = 110,
		damage = 5,
		radius = 16,
		diamonds = 2,
		climbOnly = true,
		set = 2,
		role = "Runner",
		look = "Runner",
		color = Color3.fromRGB(127, 191, 164)
	},
	BoltTosser = {
		name = "Bolt Tosser",
		maxHp = 10,
		speed = 55,
		damage = 4,
		radius = 19,
		react = "medium",
		diamonds = 3,
		behavior = "BoltTosser",
		set = 2,
		role = "Spitter",
		look = "Spitter",
		color = Color3.fromRGB(127, 191, 164)
	},
	GasCan = {
		name = "Gas Can",
		maxHp = 15,
		speed = 66,
		damage = 4,
		radius = 23,
		react = "medium",
		diamonds = 3,
		behavior = "GasCan",
		set = 2,
		role = "Exploder",
		look = "Exploder",
		color = Color3.fromRGB(127, 191, 164)
	},
	PlatedBrute = {
		name = "Plated Brute",
		melee = true,
		maxHp = 42.5,
		speed = 47,
		damage = 14,
		radius = 32,
		react = "heavy",
		knockbackResist = 0.7,
		diamonds = 6,
		structureDamage = 3,
		behavior = "PlatedBrute",
		set = 2,
		role = "Brute",
		look = "Brute",
		color = Color3.fromRGB(127, 191, 164)
	},
	DumpsterHauler = {
		name = "Dumpster Hauler",
		melee = true,
		maxHp = 190,
		speed = 46,
		damage = 16,
		radius = 40,
		react = "heavy",
		knockbackResist = 0.9,
		diamonds = 12,
		structureDamage = 4,
		behavior = "DumpsterHauler",
		set = 2,
		role = "EliteBrute",
		look = "EliteBrute",
		color = Color3.fromRGB(127, 191, 164)
	},
	Splitter = {
		name = "Splitter",
		maxHp = 16,
		speed = 50,
		damage = 9,
		radius = 26,
		react = "medium",
		diamonds = 6,
		structureDamage = 1,
		slots = 3,
		split = {
			into = "Splitling",
			count = 3,
			hpShare = 0.25,
			spread = 22,
			attackAfter = 0.35
		},
		crackAt = 0.5,
		mobLog = "Splitter",
		look = "Brute",
		color = Color3.fromRGB(196, 150, 70)
	},
	Splitling = {
		name = "Splitling",
		maxHp = 4,
		speed = 100,
		damage = 3,
		radius = 12,
		diamonds = 0,
		structureDamage = 0.5,
		mobLog = "Splitter",
		look = "Runner",
		lookScale = 0.6,
		color = Color3.fromRGB(205, 165, 90)
	},
	Crawler = {
		name = "Crawler",
		maxHp = 3.5,
		speed = 125,
		damage = 3,
		radius = 12,
		diamonds = 1,
		structureDamage = 0.4,
		mobLog = "Pod",
		action = "run",
		look = "Runner",
		lookScale = 0.5,
		color = Color3.fromRGB(150, 130, 165)
	},
	SporePod = {
		name = "Spore Pod",
		hpBar = true,
		maxHp = 60,
		speed = 0,
		damage = 0,
		radius = 30,
		knockbackResist = 1,
		diamonds = 14,
		slots = 15,
		anchored = true,
		noCorpse = true,
		quietDeath = true,
		noTier = true,
		color = Color3.fromRGB(110, 92, 64)
	},
	KrakenTentacle = {
		name = "Kraken Tentacle",
		hpBar = true,
		maxHp = 1000,
		speed = 0,
		damage = 20,
		radius = 60,
		knockbackResist = 1,
		diamonds = 150,
		structureDamage = 5,
		boss = true,
		anchored = true,
		noTier = true,
		color = Color3.fromRGB(120, 92, 140)
	},
	KrakenHead = {
		name = "Zombie Kraken",
		maxHp = 1000,
		speed = 0,
		damage = 24,
		radius = 90,
		knockbackResist = 1,
		diamonds = 400,
		structureDamage = 5,
		boss = true,
		anchored = true,
		noTier = true,
		noShadow = true,
		color = Color3.fromRGB(110, 86, 132)
	},
	Rotwing = {
		name = "Rotwing",
		maxHp = 9,
		speed = 120,
		damage = 7,
		radius = 15,
		diamonds = 3,
		structureDamage = 0,
		behavior = "PatrolDrone",
		flying = true,
		sky = true,
		flyMargin = 0,
		flyBlockers = true,
		flyerOnlyPush = true,
		skipBunker = true,
		noCorpse = true,
		mobLog = "Rotwing",
		hover = 18,
		dash = {
			orbit = { 150, 210 },
			every = { 3, 4.5 },
			warn = 0.5,
			speed = 520,
			length = 280,
			rest = 0.6
		},
		color = Color3.fromRGB(120, 92, 140)
	},
	Burrower = {
		name = "Burrower",
		maxHp = 15,
		speed = 75,
		damage = 7,
		radius = 18,
		knockbackResist = 0.3,
		diamonds = 4,
		structureDamage = 1.2,
		burrow = true,
		mobLog = "Burrower",
		look = "Brute",
		art = "ScrapBurrower",
		color = Color3.fromRGB(170, 140, 70)
	},
	SentryBot = {
		name = "Sentry Bot",
		maxHp = 30,
		speed = 40,
		damage = 6,
		radius = 22,
		react = "heavy",
		knockbackResist = 0.6,
		diamonds = 5,
		behavior = "SentryBot",
		mech = true,
		noCorpse = true,
		noTier = true,
		shot = {
			range = 360,
			aim = 0.6,
			count = 3,
			gap = 0.12,
			damage = 4,
			speed = 500,
			radius = 6,
			cooldown = 2.8
		},
		color = Color3.fromRGB(96, 102, 118)
	},
	PatrolDrone = {
		name = "Patrol Drone",
		maxHp = 6,
		speed = 120,
		damage = 5,
		radius = 14,
		diamonds = 2,
		structureDamage = 0,
		behavior = "PatrolDrone",
		mech = true,
		flying = true,
		noCorpse = true,
		noTier = true,
		dash = {
			orbit = { 140, 200 },
			every = { 2.5, 4 },
			warn = 0.5,
			speed = 600,
			length = 260,
			rest = 0.6
		},
		color = Color3.fromRGB(110, 116, 132)
	},
	ShieldBot = {
		name = "Shield Bot",
		maxHp = 28,
		speed = 50,
		damage = 10,
		radius = 26,
		react = "heavy",
		knockbackResist = 0.8,
		diamonds = 5,
		structureDamage = 2,
		behavior = "ShieldBot",
		mech = true,
		noCorpse = true,
		noTier = true,
		shield = {
			arc = 120,
			cover = 60,
			turn = 150,
			bashEvery = 1.5,
			bashPush = 60
		},
		color = Color3.fromRGB(104, 110, 126)
	},
	OverseerArm = {
		name = "Overseer Arm",
		hpBar = true,
		maxHp = 1000,
		speed = 0,
		damage = 22,
		radius = 56,
		knockbackResist = 1,
		diamonds = 200,
		structureDamage = 5,
		boss = true,
		anchored = true,
		noTier = true,
		color = Color3.fromRGB(150, 156, 170)
	},
	OverseerEye = {
		name = "The Overseer",
		maxHp = 1000,
		speed = 0,
		damage = 26,
		radius = 84,
		knockbackResist = 1,
		diamonds = 400,
		structureDamage = 5,
		boss = true,
		anchored = true,
		noTier = true,
		noShadow = true,
		color = Color3.fromRGB(200, 60, 70)
	}
}

local v = {
	Splitter = { id = "ScrapSplitter", name = "Scrap Splitter" },
	Splitling = { id = "ScrapSplitling", name = "Scrap Splitling" },
	Crawler = { id = "ScrapCrawler", name = "Scrap Crawler" },
	SporePod = { id = "ScrapPod", name = "Scrap Pod" },
	Rotwing = { id = "ScrapRotwing", name = "Scrap Rotwing" },
	Burrower = { id = "ScrapBurrower", name = "Burrower" }
}

for k, v2 in v do
	local clone = table.clone(Enemies[k])
	clone.name = v2.name
	clone.set = 2
	clone.role = k
	clone.look = k
	clone.lookScale = nil

	if clone.split then
		clone.split = table.clone(clone.split)
		clone.split.into = v[clone.split.into].id
	end

	Enemies[v2.id] = clone
end

for _, v2 in {
	{ id = "Mummy", from = "Junker", name = "Mummy" },
	{ id = "SandRunner", from = "ScrapRat", name = "Sand Runner" },
	{ id = "SandSpitter", from = "BoltTosser", name = "Sand Spitter" },
	{ id = "DustJar", from = "GasCan", name = "Dust Jar" },
	{ id = "TombBrute", from = "PlatedBrute", name = "Tomb Brute" },
	{ id = "CoffinHauler", from = "DumpsterHauler", name = "Coffin Hauler", spill = "Mummy" },
	{
		id = "BasketSplitter",
		from = "ScrapSplitter",
		name = "Basket Splitter",
		into = "LittleMummy"
	},
	{ id = "LittleMummy", from = "ScrapSplitling", name = "Little Mummy" },
	{ id = "Scarab", from = "ScrapCrawler", name = "Scarab" },
	{ id = "SandUrn", from = "ScrapPod", name = "Sand Urn" },
	{ id = "DustWing", from = "ScrapRotwing", name = "Dust Wing", art = "Rotwing" },
	{ id = "SandBurrower", from = "ScrapBurrower", name = "Sand Burrower" }
} do
	local clone = table.clone(Enemies[v2.from])
	clone.name = v2.name
	clone.set = 3
	clone.base = v2.from
	clone.art = v2.art or v2.from
	clone.artFirst = v2.art ~= nil or nil
	clone.look = v2.from
	clone.lookScale = nil
	clone.spill = v2.spill
	clone.skin = "sand"

	if clone.split then
		clone.split = table.clone(clone.split)
		clone.split.into = v2.into or clone.split.into
	end

	Enemies[v2.id] = clone
end

return Enemies