local RunService = game:GetService("RunService")

local Guns = require(script.Parent.Guns)
local Raid = require(script.Parent.Raid)
local Season = require(script.Parent.Season)
local CampEvent = require(script.Parent.CampEvent)

local Pets = {}
Pets.enabled = true

local function switchOn(p) -- 4 equivalent calls inferred from this helper
	if p == true then
		return true
	elseif p == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

function Pets.on()
	return switchOn(Pets.enabled) -- inferred equivalent call
end

Pets.moon = true
Pets.book = true

Pets.dojoBuff = true

local function newSwitchOn(dojoBuff) -- 1 equivalent call inferred from this helper
	if dojoBuff == "studio" and RunService:IsStudio() and workspace:GetAttribute("MoonBookOff") == true then
		return false
	end

	return switchOn(dojoBuff) -- inferred equivalent call
end

function Pets.moonOn()
	local v = Pets.on()

	if not v then
		return v
	end

	local moon = Pets.moon

	if moon == "studio" and RunService:IsStudio() and workspace:GetAttribute("MoonBookOff") == true then
		return false
	end

	return switchOn(moon) -- inferred equivalent call
end

function Pets.bookOn()
	local v = Pets.on()

	if not v then
		return v
	end

	local book = Pets.book

	if book == "studio" and RunService:IsStudio() and workspace:GetAttribute("MoonBookOff") == true then
		return false
	end

	return switchOn(book) -- inferred equivalent call
end

local switchOn2 = newSwitchOn(Pets.dojoBuff) -- inferred equivalent call

Pets.version = 2
Pets.mergeCount = 3
Pets.maxGrade = 2
Pets.gradeScale = 1.5
Pets.goldScale = Pets.gradeScale

Pets.gradeKeys = { [0] = "n", [1] = "gold", [2] = "rainbow" }
Pets.gradeNames = { [0] = "Normal", [1] = "Gold", [2] = "Rainbow" }
Pets.dashFloor = 0.5
Pets.eggMoney = 6000
Pets.maxHatch = 10

Pets.tiers = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }
local v = {}

for k, tier in Pets.tiers do
	v[tier] = k
end

Pets.powers = {
	Health = { id = "Health", name = "Health", stat = "maxHp", text = "max health" },
	Regen = { id = "Regen", name = "Regen", stat = "regenRate", text = "health regen" },
	Speed = { id = "Speed", name = "Speed", stat = "moveSpeed", text = "move speed" },
	Dash = { id = "Dash", name = "Dash", text = "dash cooldown", seconds = true },
	Gun = { id = "Gun", name = "Damage", stat = "damage", text = "gun damage" },
	Skill = { id = "Skill", name = "Skills", stat = "skillDamage", text = "skill damage" },
	Boss = { id = "Boss", name = "Boss", stat = "bossDamage", text = "damage to bosses" },
	Tough = {
		id = "Tough",
		name = "Tough",
		stat = "damageTaken",
		text = "damage taken",
		minus = true
	},
	Supply = { id = "Supply", name = "Supply", supply = true },
	Range = { id = "Range", name = "Range", stat = "gunRange", text = "gun range" },
	Guard = { id = "Guard", name = "Guard", guard = true },
	Allround = {
		id = "Allround",
		name = "Allround",
		stats = {
			{ stat = "damage", value = 0.04, text = "gun damage" },
			{ stat = "skillDamage", value = 0.05, text = "skill damage" }
		}
	},
	JingleDash = {
		id = "JingleDash",
		name = "Jingle Dash",
		stats = {
			{ stat = "moveSpeed", value = 0.05, text = "move speed" }
		},
		dash = 0.08
	},
	FrostTouch = { id = "FrostTouch", name = "Frost Touch", frostTouch = true }
}

Pets.frostTouch = {
	freeze = { 0.6, 0.8, 1 },
	gap = 3,
	perSecond = 10
}

Pets.skillFromWave = 1
Pets.skillBudget = 40
Pets.skillBurst = 60
Pets.clusterRadius = 80
Pets.skillNote = "Skill damage grows with the gun in your hands."

Pets.skillFloorBase = 7.5
Pets.skills = {
	IaiSlash = {
		id = "IaiSlash",
		name = "Iai Wave",
		k = 0.025,
		floor = 0.67,
		windup = 0.25,
		cooldown = { 5, 4, 3.2 },
		count = { 6, 7, 8 },
		length = { 160, 180, 200 },
		cone = 100,
		push = 50
	},
	BigShuriken = {
		id = "BigShuriken",
		name = "Boomerang Shuriken",
		k = 0.0125,
		floor = 0.335,
		windup = 0.25,
		cooldown = { 5, 4, 3.2 },
		count = { 6, 7, 8 },
		length = { 340, 380, 420 },
		width = 30,
		reach = 300,
		speed = 900,
		hang = 0.15,
		bounce = 20
	},
	Foxfire = {
		id = "Foxfire",
		name = "Foxfire Burst",
		k = 0,
		touchK = 0.002,
		touchFloor = 0.05,
		touchBurn = 1,
		touchMax = 2,
		burstK = 0.012,
		burstFloor = 1,
		burnK = 0.002,
		burnFloor = 0.05,
		burnTick = 0.5,
		burnTime = 2,
		push = 80,
		whirl = 0.4,
		fires = { 2, 3, 4 },
		orbit = 80,
		spinTime = 1.6,
		fireRadius = 22,
		touchGap = 0.5,
		blockGap = 1,
		cooldown = { 11, 8.8, 7.2 },
		count = { 14, 16, 18 },
		radius = { 130, 145, 160 },
		reach = 300
	},
	TongueLash = {
		id = "TongueLash",
		name = "Tongue Lash",
		k = 0.024,
		endMult = 3,
		floor = 1,
		windup = 0.25,
		cooldown = { 7, 5.6, 4.5 },
		count = { 8, 10, 12 },
		length = { 360, 400, 440 },
		width = 32,
		pull = 60,
		bigRadius = 23,
		bigPull = 30,
		stun = 0.4,
		pullRange = 500,
		pullDelay = 0.5
	},
	TentacleSnare = {
		id = "TentacleSnare",
		name = "Tentacle Snare",
		k = 0.018,
		floor = 1,
		windup = 0.3,
		hold = 1.2,
		immune = 1,
		cooldown = { 9, 7.2, 5.8 },
		count = { 10, 12, 14 },
		radius = { 120, 135, 150 },
		reach = 300
	},
	ShadowStrike = {
		id = "ShadowStrike",
		name = "Shadow Strike",
		k = 0.02,
		floor = { 1, 0.5 },
		spins = 2,
		windup = 0.3,
		spinGap = 0.2,
		cooldown = { 9, 7.2, 5.8 },
		count = { 12, 14, 16 },
		radius = { 160, 180, 200 },
		reach = 300,
		stun = 0.8,
		push = 60
	},
	Swoop = {
		id = "Swoop",
		name = "Swoop",
		k = 0.02,
		floor = 0.54,
		windup = 0.25,
		cooldown = { 5, 4, 3.2 },
		count = { 6, 7, 8 },
		length = { 300, 300, 300 },
		width = 30,
		reach = 300,
		push = 30
	},
	StarQuills = {
		id = "StarQuills",
		name = "Star Quills",
		k = 0.02,
		floor = 0.54,
		windup = 0.25,
		cooldown = { 5, 4, 3.2 },
		count = { 6, 7, 8 },
		radius = { 100, 100, 100 },
		push = 60
	},
	EyeOrb = {
		id = "EyeOrb",
		name = "Eye Orb",
		k = 0.022,
		floor = 1,
		windup = 0.25,
		cooldown = { 7, 5.6, 4.5 },
		count = { 10, 12, 14 },
		radius = { 115, 115, 115 },
		reach = 320,
		speed = 600,
		push = 40
	},
	EchoScreech = {
		id = "EchoScreech",
		name = "Echo Screech",
		k = 0.01,
		floor = 0.8,
		windup = 0.25,
		cooldown = { 8, 6.4, 5.2 },
		count = { 10, 12, 14 },
		length = { 170, 170, 170 },
		cone = 90
	},
	CometRoll = {
		id = "CometRoll",
		name = "Comet Roll",
		k = 0.019,
		floor = 0.8,
		windup = 0.25,
		cooldown = { 7, 5.6, 4.5 },
		count = { 8, 10, 12 },
		length = { 360, 360, 360 },
		width = 34,
		reach = 300,
		speed = 720,
		push = 60
	},
	MoonHowl = {
		id = "MoonHowl",
		name = "Moon Howl",
		k = 0.035,
		floor = 1,
		windup = 0.3,
		cooldown = { 9, 7.2, 5.8 },
		count = { 8, 10, 12 },
		radius = { 140, 140, 140 },
		pillars = 1,
		gap = 0.15,
		reach = 320
	},
	GiftDrop = {
		id = "GiftDrop",
		name = "Gift Drop",
		k = 0.012,
		floor = 0.8,
		windup = 0.25,
		fall = 0.5,
		cooldown = { 8, 6.4, 5.2 },
		count = { 8, 10, 12 },
		radius = { 110, 110, 110 },
		reach = 320,
		stun = 0.5
	},
	SnowballLob = {
		id = "SnowballLob",
		name = "Snowball Lob",
		k = 0.025,
		floor = 0.67,
		windup = 0.25,
		cooldown = { 5, 4, 3.2 },
		count = { 6, 7, 8 },
		radius = { 50, 50, 50 },
		balls = 3,
		apart = 100,
		flight = 0.5,
		gap = 0.2,
		reach = 300
	},
	IceLane = {
		id = "IceLane",
		name = "Ice Lane",
		k = 0.025,
		floor = 0.67,
		windup = 0.25,
		cooldown = { 5, 4, 3.2 },
		count = { 6, 7, 8 },
		length = { 300, 330, 360 },
		width = 30,
		reach = 300,
		speed = 300,
		trail = 1.5
	},
	FrostBark = {
		id = "FrostBark",
		name = "Frost Bark",
		k = 0.024,
		floor = 1,
		windup = 0.3,
		cooldown = { 7, 5.6, 4.5 },
		count = { 10, 12, 14 },
		radius = { 170, 170, 170 },
		grow = 0.35,
		reach = 300,
		push = 60
	},
	BlizzardRoar = {
		id = "BlizzardRoar",
		name = "Blizzard Roar",
		k = 0.006,
		floor = 0.33,
		windup = 0.3,
		cooldown = { 9, 7.2, 5.8 },
		count = { 10, 12, 14 },
		radius = { 170, 180, 190 },
		times = { 0, 0.8, 1.6 },
		last = 2,
		reach = 300,
		stun = 1
	},
	FrostBreath = {
		id = "FrostBreath",
		name = "Frost Breath",
		k = 0.02,
		floor = { 1, 0.5 },
		windup = 0.3,
		cooldown = { 9, 7.2, 5.8 },
		count = { 12, 14, 16 },
		length = { 260, 260, 260 },
		cone = 55,
		times = { 0.2, 0.6 },
		last = 0.8,
		reach = 260,
		push = 40
	}
}

Pets.guard = {
	every = 12,
	share = { 0.08, 0.12, 0.18 },
	life = 4
}

Pets.supply = {
	every = { 40, 34, 28 },
	heal = { 0.15, 0.2, 0.25 },
	first = 20,
	life = 20,
	range = { 60, 120 },
	fly = 0.8
}

Pets.all = {
	{
		id = "Puppy",
		name = "Puppy",
		tier = "Common",
		power = "Health",
		value = 0.035
	},
	{
		id = "Kitty",
		name = "Kitty",
		tier = "Common",
		power = "Regen",
		value = 0.2
	},
	{ id = "Chick", name = "Chick", tier = "Common", held = true },
	{
		id = "Bunny",
		name = "Bunny",
		tier = "Uncommon",
		power = "Speed",
		value = 0.04
	},
	{
		id = "FoxCub",
		name = "Fox Cub",
		tier = "Uncommon",
		power = "Dash",
		value = 0.06
	},
	{
		id = "LeafTanuki",
		name = "Leaf Tanuki",
		tier = "Rare",
		power = "Gun",
		value = 0.04
	},
	{
		id = "BabyDragon",
		name = "Baby Dragon",
		tier = "Epic",
		power = "Skill",
		value = 0.07
	},
	{ id = "StarPup", name = "Star Pup", tier = "Legendary", held = true },
	{
		id = "NightOwl",
		name = "Night Owl",
		tier = "Rare",
		moon = true,
		power = "Gun",
		value = 0.05,
		skill = "Swoop",
		flier = { height = 12, rest = 0, bob = 1, bobTime = 0.8 },
		held = not Pets.moonOn()
	},
	{
		id = "StarHedgehog",
		name = "Star Hedgehog",
		tier = "Rare",
		moon = true,
		power = "Skill",
		value = 0.06,
		skill = "StarQuills",
		held = not Pets.moonOn()
	},
	{
		id = "MoonBat",
		name = "Moon Bat",
		tier = "Epic",
		moon = true,
		power = "Supply",
		skill = "EchoScreech",
		flier = { height = 13, rest = 6, bob = 2, bobTime = 0.5 },
		iconFrame = 3,
		iconBox = { -15, -22, 15, 1 },
		held = not Pets.moonOn()
	},
	{
		id = "CometTurtle",
		name = "Comet Turtle",
		tier = "Epic",
		moon = true,
		power = "Tough",
		value = 0.06,
		skill = "CometRoll",
		held = not Pets.moonOn()
	},
	{
		id = "MoonWolf",
		name = "Moon Wolf",
		tier = "Legendary",
		moon = true,
		power = "Gun",
		value = 0.08,
		skill = "MoonHowl",
		held = not Pets.moonOn()
	},
	{
		id = "Shiba",
		name = "Samurai Shiba",
		tier = "Rare",
		season = 2,
		power = "Health",
		value = switchOn2 and 0.06 or 0.045,
		skill = "IaiSlash"
	},
	{
		id = "NinjaCat",
		name = "Ninja Cat",
		tier = "Rare",
		season = 2,
		power = "Dash",
		value = switchOn2 and 0.09 or 0.07,
		skill = "BigShuriken"
	},
	{
		id = "Kitsune",
		name = "Kitsune",
		tier = "Epic",
		season = 2,
		power = "Speed",
		value = switchOn2 and 0.08 or 0.05,
		skill = "Foxfire"
	},
	{
		id = "NinjaFrog",
		name = "Ninja Frog",
		tier = "Epic",
		season = 2,
		power = "Skill",
		value = switchOn2 and 0.1 or 0.07,
		skill = "TongueLash"
	},
	{
		id = "Shadow",
		name = "Shadow",
		tier = "Legendary",
		season = 2,
		power = "Gun",
		value = switchOn2 and 0.1 or 0.075,
		skill = "ShadowStrike"
	},
	{
		id = "Snowman",
		name = "Snowman",
		tier = "Rare",
		season = 3,
		power = "Health",
		value = 0.06,
		skill = "SnowballLob"
	},
	{
		id = "Penguin",
		name = "Penguin",
		tier = "Rare",
		season = 3,
		power = "Dash",
		value = 0.09,
		skill = "IceLane"
	},
	{
		id = "YetiCub",
		name = "Yeti Cub",
		tier = "Epic",
		season = 3,
		power = "Skill",
		value = 0.1,
		skill = "BlizzardRoar"
	},
	{
		id = "HuskyPup",
		name = "Husky Pup",
		tier = "Epic",
		season = 3,
		power = "Allround",
		skill = "FrostBark"
	},
	{
		id = "GlacierDrake",
		name = "Glacier Drake",
		tier = "Legendary",
		season = 3,
		power = "FrostTouch",
		skill = "FrostBreath"
	},
	{
		id = "DojoMonkey",
		name = "Dojo Monkey",
		tier = "Uncommon",
		season = 2,
		held = true
	},
	{
		id = "NeonKoi",
		name = "Neon Koi",
		tier = "Uncommon",
		season = 2,
		held = true
	},
	{
		id = "RedPanda",
		name = "Red Panda",
		tier = "Rare",
		season = 2,
		held = true
	},
	{
		id = "NeonTanuki",
		name = "Neon Tanuki",
		tier = "Legendary",
		season = 2,
		held = true
	},
	{
		id = "BabyKraken",
		name = "Baby Kraken",
		tier = "Epic",
		raid = true,
		power = "Boss",
		value = 0.06,
		skill = "TentacleSnare",
		release = 250,
		held = not Raid.on()
	},
	{
		id = "Watcher",
		name = "Watcher",
		tier = "Epic",
		raid = true,
		power = "Guard",
		skill = "EyeOrb",
		flier = { height = 16, rest = 10, bob = 2, bobTime = 1.2 },
		release = 500,
		held = not Raid.overseerOn()
	},
	{
		id = "JingleFawn",
		name = "Jingle Fawn",
		tier = "Epic",
		power = "JingleDash",
		skill = "GiftDrop",
		event = "Xmas2026",
		release = 500
	}
}

Pets.list = {}
Pets.byId = {}

for _, v2 in Pets.all do
	v2.tierIndex = v[v2.tier]
	v2.icon = `pet_{v2.id}`

	if typeof(v2.skill) == "string" then
		v2.skill = Pets.skills[v2.skill]
	end

	if v2.held then
		continue
	end

	table.insert(Pets.list, v2)
	v2.order = #Pets.list
	Pets.byId[v2.id] = v2
end

Pets.starEnabled = true

function Pets.starOpen()
	return Pets.starEnabled == true and Pets.on()
end

Pets.eggs = {
	Camp = {
		kind = "Camp",
		name = "Camp Egg",
		price = 6000,
		icon = "egg_Camp",
		items = {
			{ id = "Puppy", weight = 28 },
			{ id = "Kitty", weight = 27 },
			{ id = "Bunny", weight = 14 },
			{ id = "FoxCub", weight = 14 },
			{ id = "LeafTanuki", weight = 12 },
			{ id = "BabyDragon", weight = 5 }
		}
	},
	Moon = {
		kind = "Moon",
		name = "Moon Egg",
		price = 25000,
		icon = "egg_Moon",
		items = {
			{ id = "NightOwl", weight = 38.5 },
			{ id = "StarHedgehog", weight = 38.5 },
			{ id = "MoonBat", weight = 10 },
			{ id = "CometTurtle", weight = 10 },
			{ id = "MoonWolf", weight = 3 }
		}
	},
	Star = {
		kind = "Star",
		name = "Star Egg",
		products = { "StarEgg1", "StarEgg3", "StarEgg10" },
		seasons = {
			[2] = {
				name = "Dojo Star Egg",
				icon = "egg_Star",
				items = {
					{ id = "Shiba", weight = 37.5 },
					{ id = "NinjaCat", weight = 37.5 },
					{ id = "Kitsune", weight = 11 },
					{ id = "NinjaFrog", weight = 11 },
					{ id = "Shadow", weight = 3 }
				}
			},
			[3] = {
				name = "Frost Star Egg",
				icon = "egg_Star3",
				line = "Winter pets from the frozen north!",
				items = {
					{ id = "Snowman", weight = 37.5 },
					{ id = "Penguin", weight = 37.5 },
					{ id = "HuskyPup", weight = 11 },
					{ id = "YetiCub", weight = 11 },
					{ id = "GlacierDrake", weight = 3 }
				}
			}
		}
	}
}

local v2 = {}
function Pets.eggOf(kind)
	if typeof(kind) ~= "string" then
		return nil
	end

	if v2[kind] then
		return v2[kind]
	end

	local v3 = nil

	if kind == "Camp" or kind == "Moon" and Pets.moonOn() then
		local egg = Pets.eggs[kind]
		v3 = {
			key = kind,
			kind = kind,
			name = egg.name,
			icon = egg.icon,
			items = egg.items,
			price = egg.price
		}
	elseif kind ~= "Moon" then
		local season = Pets.starOpen() and tonumber(string.match(kind, "^Star:(%d+)$"))
		local v4 = season and Pets.eggs.Star.seasons[season]

		v3 = v4 and {
			key = kind,
			kind = "Star",
			name = v4.name,
			icon = v4.icon,
			items = v4.items,
			season = season,
			line = v4.line
		} or v3
	end

	v2[kind] = v3
	return v3
end

function Pets.starEggKeys(p: number)
	local result = {}

	if not Pets.starOpen() then
		return result
	end

	local clock = Season.clock(p)
	local ids = {}

	for _, item in Season.list do
		if item.startsAt <= clock and Pets.eggs.Star.seasons[item.id] then
			table.insert(ids, item.id)
		end
	end

	table.sort(ids, function(a, b): boolean
		return b < a
	end)

	for _, v3 in ids do
		table.insert(result, `Star:{v3}`)
	end

	return result
end

function Pets.starEggKey(p: number)
	return Pets.starEggKeys(p)[1]
end

function Pets.bookEggKey(p: string, p2: number)
	if p == "Star" then
		return Pets.starEggKey(p2)
	end

	return p
end

function Pets.sellsStarEgg(value, p: number): boolean
	return typeof(value) == "string" and table.find(Pets.starEggKeys(p), value) ~= nil
end

function Pets.receiptEggKey(p: number, p2: string?)
	if p2 and Pets.sellsStarEgg(p2, p) then
		return p2
	end

	return Pets.starEggKey(p)
end

function Pets.odds(p: string, _: number?)
	local egg = Pets.eggOf(p)

	if not egg then
		return {}
	end

	local total = 0

	for _, item in egg.items do
		total += item.weight
	end

	local result = {}

	for _, item in egg.items do
		table.insert(result, {
			id = item.id,
			chance = item.weight / total
		})
	end

	return result
end

function Pets.pick(items, p: number)
	local total = 0
	local id = nil

	for _, item in items do
		if not (item.chance > 0) then
			continue
		end

		total += item.chance
		id = item.id

		if p < total then
			return item.id
		end
	end

	return id
end

function Pets.gradeOf(value)
	if typeof(value) == "table" then
		local v3 = value.grade

		if v3 == nil and typeof(value.tier) == "number" then
			v3 = value.tier
		end

		if v3 == nil then
			value = value.gold == true
		else
			value = v3
		end
	end

	if value == true then
		return 1
	end

	if typeof(value) == "number" and value == value then
		return (math.clamp(math.floor(value), 0, Pets.maxGrade))
	end

	return 0
end

function Pets.countOf(p, p2: number)
	local selected = p and p[Pets.gradeKeys[p2]]
	return if typeof(selected) == "number" then selected else 0
end

function Pets.value(p: string?, p2)
	local v3 = p and Pets.byId[p]

	if v3 and v3.value then
		return math.floor(v3.value * Pets.gradeScale ^ Pets.gradeOf(p2) * 100000 + 0.5) / 100000
	end

	return 0
end

function Pets.statValue(p: number, p2: number)
	return math.floor(p * Pets.gradeScale ^ p2 * 100000 + 0.5) / 100000
end

function Pets.frostTouchOf(p)
	local v3 = p and Pets.byId[p.id]
	local v4 = v3 and v3.power and Pets.powers[v3.power]

	if v4 and v4.frostTouch then
		local frostTouch = Pets.frostTouch
		return {
			freeze = frostTouch.freeze[Pets.gradeOf(p) + 1],
			gap = frostTouch.gap,
			perSecond = frostTouch.perSecond
		}
	end

	return nil
end

function Pets.modifiers(p)
	local v3 = p and Pets.byId[p.id]
	local v4 = v3 and v3.power and Pets.powers[v3.power]

	if v4 and v4.stats then
		local result = {}

		for _, stat in v4.stats do
			table.insert(result, {
				stat = stat.stat,
				mult = Pets.statValue(stat.value, Pets.gradeOf(p))
			})
		end

		return result
	else
		if not (v4 and v4.stat) then
			return {}
		end

		local mult = Pets.value(v3.id, Pets.gradeOf(p))
		local v5 = { stat = v4.stat, mult = 0 }

		if v4.minus then
			mult = -mult
		end

		v5.mult = mult
		return { v5 }
	end
end

function Pets.guardOf(p)
	local v3 = p and Pets.byId[p.id]
	local v4 = v3 and v3.power and Pets.powers[v3.power]

	if v4 and v4.guard then
		local guard = Pets.guard
		return {
			every = guard.every,
			share = guard.share[Pets.gradeOf(p) + 1],
			life = guard.life
		}
	end

	return nil
end

function Pets.supplyOf(p)
	local v3 = p and Pets.byId[p.id]

	if not v3 or v3.power ~= "Supply" then
		return nil
	end

	local v4 = Pets.gradeOf(p) + 1
	local supply = Pets.supply
	return {
		every = supply.every[v4],
		heal = supply.heal[v4],
		first = supply.first,
		life = supply.life,
		range = supply.range,
		fly = supply.fly
	}
end

function Pets.gunShare(p)
	local v3 = p and Pets.byId[p.id]

	if v3 and v3.power == "Allround" then
		for _, stat in Pets.powers.Allround.stats do
			if stat.stat == "damage" then
				return Pets.statValue(stat.value, Pets.gradeOf(p))
			end
		end
	end

	if v3 and v3.power == "Gun" then
		return (Pets.value(v3.id, Pets.gradeOf(p)))
	end

	return 0
end

function Pets.dashCooldown(p: number, p2: number, p3)
	local v3 = p3 and Pets.byId[p3.id]
	local v4 = (not v3 or v3.power ~= "Dash") and 0 or Pets.value(v3.id, Pets.gradeOf(p3))
	local v5 = v3 and v3.power and Pets.powers[v3.power]

	if v5 and v5.dash then
		v4 += Pets.statValue(v5.dash, Pets.gradeOf(p3))
	end

	return (math.max(Pets.dashFloor, p + p2 - v4))
end

function Pets.mergeAllPlan(options)
	local clones = {}

	for k, v3 in options or {} do
		clones[k] = table.clone(v3)
	end

	local result = {}

	for _, item in Pets.list do
		local v3 = clones[item.id]

		if not v3 then
			continue
		end

		for i = 0, Pets.maxGrade - 1 do
			local count = Pets.countOf(v3, i)
			local count2 = count // Pets.mergeCount

			if not (count2 > 0) then
				continue
			end

			local gradeKey = Pets.gradeKeys[i + 1]
			v3[Pets.gradeKeys[i]] = count - count2 * Pets.mergeCount
			v3[gradeKey] = (v3[gradeKey] or 0) + count2
			table.insert(result, {
				id = item.id,
				grade = i + 1,
				count = count2
			})
		end
	end

	return result, clones
end

local function formatNumber(p: number, p2: number)
	local v3 = 10 ^ p2
	local v4 = string.format(`%.{p2}f`, math.floor(p * v3 + 0.5 + 1e-7) / v3)
	local v5 = string.gsub(v4, "0+$", "")
	return (string.gsub(v5, "%.$", ""))
end

function Pets.powerText(id: string, p)
	local v3 = Pets.byId[id]
	local v4 = v3 and v3.power and Pets.powers[v3.power]

	if not v4 then
		return ""
	end

	if v4.guard then
		local guard = Pets.guardOf({ id = id, grade = Pets.gradeOf(p) })

		if guard then
			return `{v4.name}: shield {formatNumber(guard.share * 100, 2)}% of max health every {formatNumber(guard.every, 1)}s`
		end

		return ""
	elseif v4.frostTouch then
		local frostTouch = Pets.frostTouchOf({ id = id, grade = Pets.gradeOf(p) })

		if frostTouch then
			return `{v4.name}: zombies that hit you freeze for {formatNumber(frostTouch.freeze, 2)}s`
		end

		return ""
	elseif v4.stats then
		local v5 = {}

		for _, stat in v4.stats do
			table.insert(v5, `+{formatNumber(Pets.statValue(stat.value, Pets.gradeOf(p)) * 100, 2)}% {stat.text}`)
		end

		if v4.dash then
			table.insert(v5, `-{formatNumber(Pets.statValue(v4.dash, Pets.gradeOf(p)), 3)}s dash cooldown`)
		end

		return `{v4.name}: {table.concat(v5, " and ")}`
	elseif v4.supply then
		local supply = Pets.supplyOf({ id = id, grade = Pets.gradeOf(p) })

		if supply then
			return `{v4.name}: brings a heal pack every {formatNumber(supply.every, 1)}s`
		end

		return ""
	else
		local value = Pets.value(id, p)

		if v4.seconds then
			return `{v4.name}: -{formatNumber(value, 3)}s {v4.text}`
		end

		if v4.minus then
			return `{v4.name}: -{formatNumber(value * 100, 2)}% {v4.text}`
		end

		return `{v4.name}: +{formatNumber(value * 100, 2)}% {v4.text}`
	end
end

function Pets.skillOf(p: string?)
	local v3 = p and Pets.byId[p]
	return v3 and v3.skill
end

function Pets.skillParams(p: string?, p2)
	local skill = Pets.skillOf(p)

	if not skill then
		return nil
	end

	local v3 = Pets.gradeOf(p2) + 1
	return {
		def = skill,
		cooldown = skill.cooldown[v3],
		count = skill.count[v3],
		radius = skill.radius and skill.radius[v3],
		length = skill.length and skill.length[v3],
		fires = skill.fires and skill.fires[v3]
	}
end

function Pets.foxfireAt(p: number, p2: number, p3: number)
	local foxfire = Pets.skills.Foxfire
	local v3 = p3 / foxfire.spinTime * 3.141592653589793 * 2 + (p - 1) / math.max(p2, 1) * 3.141592653589793 * 2
	return math.cos(v3) * foxfire.orbit, math.sin(v3) * foxfire.orbit
end

function Pets.skillText(p: string, p2)
	local skillParams = Pets.skillParams(p, p2)

	if not skillParams then
		return ""
	end

	local v3 = formatNumber(skillParams.cooldown, 1)
	local def = skillParams.def

	if def.id == "IaiSlash" then
		return `Iai Wave: sends a sword wave through up to {skillParams.count} zombies every {v3}s.`
	end

	if def.id == "BigShuriken" then
		return `Boomerang Shuriken: a giant shuriken flies out and back through zombies every {v3}s.`
	end

	if def.id == "Foxfire" then
		return `Foxfire Burst: blue foxfire circles you, burning zombies it touches and blocking spit. Every {v3}s it bursts into a blue whirl that knocks back and burns up to {skillParams.count} zombies.`
	end

	if def.id == "TongueLash" then
		return `Tongue Lash: lashes up to {skillParams.count} zombies every {v3}s and pulls them in. Grabs supply crates too.`
	end

	if def.id == "ShadowStrike" then
		return `Shadow Strike: vanishes and strikes up to {skillParams.count} zombies with a huge sword spin every {v3}s.`
	end

	if def.id == "TentacleSnare" then
		return `Tentacle Snare: tentacles burst from the ground and hold up to {skillParams.count} zombies every {v3}s.`
	end

	if def.id == "Swoop" then
		return `Swoop: dives through up to {skillParams.count} zombies in a line every {v3}s.`
	end

	if def.id == "StarQuills" then
		return `Star Quills: puffs up and shoots star quills at up to {skillParams.count} zombies around you every {v3}s, pushing them away.`
	end

	if def.id == "EyeOrb" then
		return `Eye Orb: fires a red orb that bursts on up to {skillParams.count} zombies every {v3}s.`
	end

	if def.id == "EchoScreech" then
		return `Echo Screech: screeches at up to {skillParams.count} zombies in front every {v3}s.`
	end

	if def.id == "CometRoll" then
		return `Comet Roll: rolls through up to {skillParams.count} zombies in a line every {v3}s, knocking them back.`
	end

	if def.id == "SnowballLob" then
		return `Snowball Lob: throws 3 big snowballs that splat up to {skillParams.count} zombies every {v3}s.`
	end

	if def.id == "IceLane" then
		return `Ice Lane: slides on its belly through up to {skillParams.count} zombies in a line every {v3}s, leaving an icy trail.`
	end

	if def.id == "FrostBark" then
		return `Frost Bark: barks a frosty shockwave that hits up to {skillParams.count} zombies around it every {v3}s, pushing them back.`
	end

	if def.id == "BlizzardRoar" then
		return `Blizzard Roar: roars up a blizzard that hits up to {skillParams.count} zombies around it 3 times every {v3}s, then stuns them.`
	end

	if def.id == "FrostBreath" then
		return `Frost Breath: breathes a wide blast of ice at up to {skillParams.count} zombies in front every {v3}s.`
	end

	if def.id == "MoonHowl" then
		local pillars = def.pillars or 1

		if pillars == 1 then
			return `Moon Howl: howls and calls a moonbeam on the biggest crowd of zombies every {v3}s.`
		end

		return `Moon Howl: howls and calls {pillars} moonbeams on crowds of zombies every {v3}s.`
	elseif def.id == "GiftDrop" then
		return `Gift Drop: drops a present on the biggest crowd every {v3}s. It bursts into confetti, hitting and stunning up to {skillParams.count} zombies.`
	else
		return `{def.name}: every {v3}s.`
	end
end

Pets.releaseBase = {
	Common = 300,
	Uncommon = 600,
	Rare = 1200,
	Epic = 3000,
	Legendary = 6000
}

function Pets.releaseMoney(p: string?, p2)
	local v3 = p and Pets.byId[p]
	local release = v3 and (v3.release or Pets.releaseBase[v3.tier])

	if release then
		return release * Pets.mergeCount ^ Pets.gradeOf(p2)
	end

	return 0
end

function Pets.releasable(p, p2: string, p3: number)
	if not (p and Pets.byId[p2]) then
		return 0
	end

	local count = Pets.countOf(p.owned and p.owned[p2], p3)
	local equip = p.equip

	if equip and equip.id == p2 and Pets.gradeOf(equip) == p3 then
		count -= 1
	end

	return (math.max(0, count))
end

function Pets.extrasPlan(p)
	local result = {}
	local total = 0

	for _, item in Pets.list do
		local v3 = p and p.owned and p.owned[item.id]

		if not (Pets.countOf(v3, Pets.maxGrade) > 0) then
			continue
		end

		for i = 0, Pets.maxGrade - 1 do
			local releasable = Pets.releasable(p, item.id, i)

			if not (releasable > 0) then
				continue
			end

			local money = Pets.releaseMoney(item.id, i) * releasable
			table.insert(result, { id = item.id, grade = i, count = releasable, money = money })
			total += money
		end
	end

	return result, total
end

function Pets.rarityOf(p: string)
	local v3 = Pets.byId[p]
	return v3 and Guns.rarities[v3.tier]
end

function Pets.canEquip(p, p2): boolean
	if p and p2 and Pets.byId[p2.id] then
		local v3 = p.owned and p.owned[p2.id]
		return Pets.countOf(v3, Pets.gradeOf(p2)) > 0
	end

	return false
end

Pets.pages = {
	{
		id = "Camp",
		name = "Camp",
		from = "Camp Egg",
		icon = "egg_Camp",
		counted = true,
		pets = { "Puppy", "Kitty", "Bunny", "FoxCub", "LeafTanuki", "BabyDragon" },
		rewards = {
			[0] = {
				eggs = { Camp = 3 }
			},
			[1] = { costume = "hat_paw_beanie" },
			[2] = { costume = "fx_paw_prints" }
		}
	},
	{
		id = "Moon",
		name = "Moon",
		from = "Moon Egg",
		icon = "egg_Moon",
		counted = true,
		pets = { "NightOwl", "StarHedgehog", "MoonBat", "CometTurtle", "MoonWolf" },
		rewards = {
			[0] = {
				eggs = { Moon = 1 }
			},
			[1] = { costume = "hat_night_cap" },
			[2] = { costume = "fx_moonlight" }
		}
	},
	{
		id = "Dojo",
		name = "Dojo",
		from = "Dojo Star Egg",
		icon = "egg_Star",
		counted = true,
		pets = { "Shiba", "NinjaCat", "Kitsune", "NinjaFrog", "Shadow" },
		rewards = {
			[0] = {
				eggs = { Star = 2 }
			},
			[1] = { costume = "hat_dojo_band" },
			[2] = { costume = "fx_neon_steps" }
		}
	},
	{
		id = "Winter",
		name = "Winter",
		from = "Frost Star Egg",
		icon = "egg_Star3",
		counted = true,
		season = 3,
		pets = { "Snowman", "Penguin", "HuskyPup", "YetiCub", "GlacierDrake" },
		rewards = {
			[0] = {
				eggs = { Star = 2 }
			},
			[1] = { costume = "hat_earmuffs" },
			[2] = { costume = "fx_snow_steps" }
		}
	},
	{
		id = "Raid",
		name = "Raid",
		from = Raid.overseerOn() and "Raid Crates" or "Kraken Crate",
		title = Raid.overseerOn() and "RAID PETS" or nil,
		icon = "crate_Kraken",
		counted = true,
		pets = Raid.overseerOn() and { "BabyKraken", "Watcher" } or { "BabyKraken" },
		rewards = {
			[0] = { money = 5000 },
			[1] = { money = 10000 },
			[2] = { money = 20000 }
		}
	},
	{
		id = "Holiday",
		name = "Holiday",
		from = "Holiday Crate",
		icon = "pet_JingleFawn",
		counted = true,
		event = "Xmas2026",
		pets = { "JingleFawn" },
		rewards = {
			[0] = { money = 2000 },
			[1] = { money = 4000 },
			[2] = { money = 8000 }
		}
	}
}

Pets.pageById = {}

for _, page in Pets.pages do
	Pets.pageById[page.id] = page
end

Pets.bookCountSteps = {
	{
		need = 5,
		reward = { money = 5000 }
	},
	{
		need = 10,
		reward = {
			eggs = { Moon = 1 }
		}
	}
}

Pets.bookCountEvery = 5
Pets.bookCountAfter = {
	eggs = { Moon = 1 }
}

Pets.bookOwnedMoney = 15000

function Pets.pagePets(p: string)
	local v3 = Pets.pageById[p]
	local result = {}

	for _, v4 in not v3 and {} or v3.pets do
		local v5 = Pets.byId[v4]

		if v5 then
			table.insert(result, v5)
		end
	end

	return result
end

function Pets.eventShown(p, flag: boolean, p2: number?): boolean
	if not p.event or flag then
		return true
	end

	if not p2 then
		local RunService2 = game:GetService("RunService")

		if RunService2:IsServer() then
			p2 = os.time()
		else
			p2 = workspace:GetServerTimeNow()
		end
	end

	local state, v3 = CampEvent.state(p2)
	return state == "live" and v3 ~= nil and v3.id == p.event
end

function Pets.pageOpen(data, p: number?, p2): boolean
	if data and data.event then
		if not p then
			local RunService2 = game:GetService("RunService")

			if RunService2:IsServer() then
				p = os.time()
			else
				p = workspace:GetServerTimeNow()
			end
		end

		local state, v3 = CampEvent.state(p)

		if state == "live" and v3 and v3.id == data.event then
			return true
		end

		local v4 = false

		for _, item in CampEvent.list do
			if item.id == data.event and item.released and item.endsAt <= p then
				v4 = true
			end
		end

		if not (v4 and p2) then
			return false
		end

		for _, pet in data.pets do
			if Pets.dexGrade(p2, pet) >= 0 then
				return true
			end
		end

		return false
	else
		local v3 = data and data.season and Season.byId[data.season]

		if not v3 then
			return true
		end

		if not p then
			local RunService2 = game:GetService("RunService")

			if RunService2:IsServer() then
				p = os.time()
			else
				p = workspace:GetServerTimeNow()
			end
		end

		return Season.clock(p) >= v3.startsAt
	end
end

function Pets.bookPages()
	local pages = {}

	if not Pets.bookOn() then
		return pages
	end

	for _, page in Pets.pages do
		if not (#Pets.pagePets(page.id) > 0 and Pets.pageOpen(page)) then
			continue
		end

		table.insert(pages, page)
	end

	return pages
end

function Pets.dexGrade(p, p2: string)
	local v3 = p and p.dex and p.dex[p2]

	if typeof(v3) == "number" and not (v3 < 1) then
		return math.clamp(math.floor(v3), 1, Pets.maxGrade + 1) - 1
	end

	return -1
end

function Pets.pageProgress(p, p2: string, p3: number)
	local pagePets = Pets.pagePets(p2)
	local count = 0

	for _, pagePet in pagePets do
		if p3 <= Pets.dexGrade(p, pagePet.id) then
			count += 1
		end
	end

	return count, #pagePets
end

function Pets.pageState(p, p2: string, p3: number): nil | string
	local v3 = Pets.pageById[p2]

	if not (v3 and v3.rewards[p3]) then
		return nil
	end

	local v4 = p and p.dexGot and p.dexGot[p2]

	if typeof(v4) == "number" and bit32.btest(v4, 2 ^ p3) then
		return "claimed"
	end

	local pageProgress, v5 = Pets.pageProgress(p, p2, p3)
	return if v5 > 0 and v5 <= pageProgress then "ready" else "locked"
end

function Pets.bookCount(p)
	local total = 0
	local total2 = 0

	for _, page in Pets.pages do
		if not (page.counted and Pets.pageOpen(page, nil, p)) then
			continue
		end

		local pageProgress, v3 = Pets.pageProgress(p, page.id, 0)
		total += pageProgress
		total2 += v3
	end

	return total, total2
end

function Pets.bookSteps()
	local _, v3 = Pets.bookCount(nil)
	local result = {}

	for _, bookCountStep in Pets.bookCountSteps do
		if bookCountStep.need <= v3 then
			table.insert(result, bookCountStep)
		end
	end

	local need = Pets.bookCountSteps[#Pets.bookCountSteps].need + Pets.bookCountEvery

	while need <= v3 do
		table.insert(result, { need = need, reward = Pets.bookCountAfter })
		need += Pets.bookCountEvery
	end

	return result
end

function Pets.bookCountGot(p)
	local dexCount = p and p.dexCount

	if typeof(dexCount) == "number" and dexCount == dexCount and dexCount >= 0 then
		return (math.floor(dexCount))
	end

	return 0
end

function Pets.bookClaimable(p): boolean
	if not p then
		return false
	end

	for _, v3 in Pets.bookPages() do
		for i = 0, Pets.maxGrade do
			if Pets.pageState(p, v3.id, i) == "ready" then
				return true
			end
		end
	end

	local v3 = Pets.bookSteps()[Pets.bookCountGot(p) + 1]
	return v3 ~= nil and Pets.bookCount(p) >= v3.need
end

return Pets