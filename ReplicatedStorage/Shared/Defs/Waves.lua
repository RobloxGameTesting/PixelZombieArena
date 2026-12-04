local Waves = {}
Waves.firstDelay = 5
Waves.duration = 30
Waves.clearDelay = 3
Waves.fastDuration = 20
Waves.maxAlive = 200
Waves.maxAliveLate = 170
Waves.capLock = {
	enabled = "studio",
	margin = 10,
	radius = 500,
	idle = 15,
	cull = 20,
	gap = 5
}
Waves.bossEvery = 10
Waves.bosses = { "Giant", "FrostGiant", "Leaper", "Wrecker" }

Waves.mummyBosses = { Leaper = "SandPharaoh" }

function Waves.bossOf(p: number)
	local boss = Waves.bosses[(p // Waves.bossEvery - 1) % #Waves.bosses + 1]

	if Waves.mummyFrom <= p and Waves.mummyBosses[boss] then
		return Waves.mummyBosses[boss]
	end

	return boss
end

Waves.airStrike = {
	bossDeath = 1.5,
	delay = 1.2,
	speed = 700,
	lead = 320,
	fall = 0.55,
	cheer = { "Yay", "Haha", "Hi" },
	rest = 5,
	killDiamonds = 0.5,
	drops = { "heal" },
	dropRange = { 140, 320 },
	dropVertical = 200
}

Waves.bossLapMax = 2
function Waves.bossLap(p: number)
	return (math.clamp((p // Waves.bossEvery - 1) // #Waves.bosses, 0, Waves.bossLapMax))
end

Waves.scrapFrom = 41

Waves.colorTierMax = 3
Waves.mummyTier4From = 141
function Waves.colorTier(p: number)
	if Waves.mummyFrom <= p then
		return (math.clamp((p - Waves.mummyFrom) // 10, 0, Waves.colorTierMax))
	end

	if Waves.scrapFrom <= p then
		return (math.clamp((p - Waves.scrapFrom) // 10, 0, Waves.colorTierMax))
	end

	return (math.clamp(p // 10, 0, Waves.colorTierMax))
end

Waves.gasCan = { weight = 0.12, perWave = 8, perPlayer = 3, alive = 6 }

Waves.groupSize = { 3, 5 }

Waves.activeDoors = 3
Waves.doorSafeRadius = 150

Waves.climbRange = { 220, 520 }
Waves.climbSafeRadius = 200
Waves.climbDelay = 0.7

function Waves.climbShare(p: number)
	return (math.min(0.4, p * 0.025))
end

Waves.earlyNear = {
	{ share = 0.6, firstGroup = true },
	{ share = 0.55 },
	{ share = 0.5 },
	{ share = 0.45 },
	{
		share = 0.45,
		range = { 300, 520 }
	},
	{
		share = 0.4,
		range = { 300, 520 }
	},
	{
		share = 0.4,
		range = { 300, 520 }
	},
	{
		share = 0.35,
		range = { 300, 520 }
	},
	range = { 260, 460 },
	vertical = 300,
	phoneVertical = 280,
	hardUntil = 8
}

function Waves.count(p: number, p2: number, p3: number?)
	local v

	if p <= 20 then
		v = p * 2.5 + 10 + p * p * 0.2
	else
		v = (p - 20) * 8 + 140
	end

	return (math.floor(v * (p3 or Waves.swarm(p)) * Waves.partyScale(p2)))
end

Waves.swarmPeak = 1.6
Waves.swarmRamp = { [4] = 1.2, [5] = 1.4 }
Waves.swarmPeakUntil = 15
Waves.swarmEnd = 25
function Waves.swarm(p: number)
	if p <= 3 then
		return 1
	end

	local v = Waves.swarmRamp[p]

	if v then
		return (math.min(v, Waves.swarmPeak))
	end

	if p <= Waves.swarmPeakUntil then
		return Waves.swarmPeak
	end

	local v2 = (p - Waves.swarmPeakUntil) / (Waves.swarmEnd - Waves.swarmPeakUntil)
	return (math.max(1, Waves.swarmPeak + (1 - Waves.swarmPeak) * v2))
end

Waves.bossHorde = {
	waves = { 10, 20 },
	scale = 1.5,
	maxCount = 170,
	window = 15
}

Waves.extraPeak = 1.35
Waves.extraShape = {
	[5] = 0.15,
	[6] = 0.3,
	[7] = 0.6,
	[8] = 0.85,
	[9] = 1,
	[10] = 1,
	[11] = 1,
	[12] = 1,
	[13] = 0.8,
	[14] = 0.6,
	[15] = 0.4,
	[16] = 0.27,
	[17] = 0.16,
	[18] = 0.08,
	[19] = 0.04
}

function Waves.extra(p: number, p2: number?)
	return 1 + ((p2 or Waves.extraPeak) - 1) * (Waves.extraShape[p] or 0)
end

Waves.bossCall = {
	at = 0.3,
	share = 0.15,
	min = 10,
	max = 30,
	lateFrom = 30,
	lateShare = 0.1,
	lateMax = 20,
	roar = 0.6,
	stagger = 0.15,
	range = { 300, 520 },
	vertical = 300,
	phoneVertical = 280
}

function Waves.partyScale(p: number)
	return (math.max(1, p) - 1) * 0.4 + 1
end

function Waves.crowd(p: number, p2: number, flag: boolean?, p3: number?)
	local count = Waves.count(p, p2, 1)

	if flag then
		return count, 1, 1, 1, nil
	end

	local swarm = Waves.swarm(p)
	local extra = Waves.extra(p, p3)
	local selected = Waves.count(p, p2, swarm * extra)

	local bossHorde = Waves.bossHorde
	local v, window

	if table.find(bossHorde.waves, p) then
		local v2 = math.min(math.floor(selected * bossHorde.scale), (math.max(selected, bossHorde.maxCount)))
		v = v2 / math.max(1, selected)

		window = bossHorde.window
		selected = v2
	else
		v = 1
	end

	return selected, swarm * v, selected / math.max(1, count), swarm * extra, window
end

function Waves.spawnWindow(p: number, p2: number)
	return (math.min(p2 * 0.85, p * 0.1 + 5))
end

Waves.hpLateFrom = 100
Waves.hpLateGrowth = 1.015
local function hpCurve(p: number) -- 2 equivalent calls inferred from this helper
	if p <= 7 then
		return (p - 1) * 0.06 + 1
	end

	if p <= 20 then
		return 1.15 ^ (p - 7) * 1.3599999999999999
	end

	if p <= 35 then
		return 1.085 ^ (p - 20) * 8.367791164960876
	end

	return 1.055 ^ (p - 35) * 28.44833842453795
end

Waves.capHpFrom = 21
Waves.capHpTo = 25
Waves.capHpBonus = 0.1

function Waves.hpScale(p: number, flag: boolean?)
	local v

	if flag and Waves.hpLateFrom < p then
		v = hpCurve(Waves.hpLateFrom) * Waves.hpLateGrowth ^ (p - Waves.hpLateFrom) -- inferred equivalent call
	else
		v = hpCurve(p) -- inferred equivalent call
	end

	if flag then
		local v2 = math.clamp((p - Waves.capHpFrom + 1) / (Waves.capHpTo - Waves.capHpFrom + 1), 0, 1)
		return v * (1 + Waves.capHpBonus * v2)
	end

	return v
end

Waves.pressureHp = 1.25
Waves.pressureDamage = 1.15
Waves.pressureFrom = 12
Waves.pressurePeakFrom = 16
Waves.pressurePeakUntil = 22
Waves.pressureEnd = 27
function Waves.pressure(p: number, p2: number)
	if p <= Waves.pressureFrom or Waves.pressureEnd <= p then
		return 1
	end

	if p < Waves.pressurePeakFrom then
		return 1 + (p2 - 1) * (p - Waves.pressureFrom) / (Waves.pressurePeakFrom - Waves.pressureFrom)
	end

	if p <= Waves.pressurePeakUntil then
		return p2
	end

	return 1 + (p2 - 1) * (Waves.pressureEnd - p) / (Waves.pressureEnd - Waves.pressurePeakUntil)
end

function Waves.damageScale(p: number)
	return (p - 1) * 0.07 + 1
end

Waves.playerDamageCap = 2
Waves.playerDamageCapFrom = 30
Waves.playerDamageCapStep = 0.035
Waves.playerDamageCapLateFrom = 50
Waves.playerDamageCapLateStep = 0.07

Waves.playerDamageCapSiegeFrom = 80
Waves.playerDamageCapSiegeStep = 0.1

Waves.siegeLateFrom = 100
Waves.siegeLateStep = 0.06
Waves.playerDamageCapSiegeLateStep = 0.15
Waves.playerDamageLateStep = 0.035
Waves.siegeLateSeason = 3

function Waves.playerDamageCapAt(value: number, flag: boolean?, flag2: boolean?)
	local v = math.clamp(value, Waves.playerDamageCapFrom, Waves.playerDamageCapLateFrom) - Waves.playerDamageCapFrom
	local v2 = math.clamp(value, Waves.playerDamageCapLateFrom, Waves.playerDamageCapSiegeFrom) - Waves.playerDamageCapLateFrom

	if not flag then
		v2 = math.max(0, value - Waves.playerDamageCapLateFrom)
	end

	local v3 = not flag and 0 or math.max(0, value - Waves.playerDamageCapSiegeFrom)
	local v4 = not (flag and flag2) and 0 or math.max(0, value - Waves.siegeLateFrom)
	return Waves.playerDamageCap + Waves.playerDamageCapStep * v + Waves.playerDamageCapLateStep * v2 + Waves.playerDamageCapSiegeStep * v3 + (Waves.playerDamageCapSiegeLateStep - Waves.playerDamageCapSiegeStep) * v4
end

Waves.siegeFrom = 80
Waves.siegeStep = 0.03

Waves.siegeOn = nil

function Waves.siege(p: number, flag: boolean?)
	local v = 1 + Waves.siegeStep * math.max(0, p - (Waves.siegeFrom - 1))

	if flag then
		return v + (Waves.siegeLateStep - Waves.siegeStep) * math.max(0, p - (Waves.siegeLateFrom - 1))
	end

	return v
end

Waves.respawnDelayCap = 4

function Waves.playerDamageFactor(p: number, flag: boolean?, flag2: boolean?)
	local v = math.max(1, p)
	local damageScale = Waves.damageScale(v)
	local v2

	if flag and flag2 then
		v2 = damageScale + Waves.playerDamageLateStep * math.max(0, v - Waves.siegeLateFrom)
	else
		v2 = damageScale
	end

	return math.min(v2, Waves.playerDamageCapAt(v, flag, flag2)) / damageScale
end

function Waves.speedScale(p: number)
	if p <= 20 then
		return (math.min(1.5, (p - 1) * 0.014 + 1))
	end

	return (math.min(1.5, (p - 20) * 0.007 + 1.266))
end

function Waves.gearScale(p: number)
	return (p - 1) * 0.08 + 1
end

Waves.structureHpFrom = 25
Waves.structureHpLateStep = 0.02

Waves.structureHpVeryLateFrom = 35
Waves.structureHpVeryLateStep = 0.01
function Waves.structureHpScale(p: number)
	if p <= Waves.structureHpFrom then
		return Waves.gearScale(p)
	end

	local gearScale = Waves.gearScale(Waves.structureHpFrom)

	if p <= Waves.structureHpVeryLateFrom then
		return gearScale + Waves.structureHpLateStep * (p - Waves.structureHpFrom)
	end

	return gearScale + Waves.structureHpLateStep * (Waves.structureHpVeryLateFrom - Waves.structureHpFrom) + Waves.structureHpVeryLateStep * (p - Waves.structureHpVeryLateFrom)
end

Waves.soloBossHp = 1

Waves.bossLateFrom = 50
Waves.bossLateGrowth = 1.015
function Waves.bossHpScale(p: number, p2: number, flag: boolean?)
	local v

	if flag and Waves.bossLateFrom < p then
		v = 1.12 ^ (Waves.bossLateFrom - Waves.bossEvery) * Waves.bossLateGrowth ^ (p - Waves.bossLateFrom)
	else
		v = 1.12 ^ (p - Waves.bossEvery)
	end

	local v2 = v * ((p2 - 1) * 0.5 + 1)

	if p2 <= 1 then
		return v2 * Waves.soloBossHp
	end

	return v2
end

local scrapOf = {
	Walker = "Junker",
	Runner = "ScrapRat",
	Spitter = "BoltTosser",
	Exploder = "GasCan",
	Brute = "PlatedBrute",
	EliteBrute = "DumpsterHauler",
	Splitter = "ScrapSplitter",
	Splitling = "ScrapSplitling",
	Crawler = "ScrapCrawler",
	SporePod = "ScrapPod",
	Rotwing = "ScrapRotwing",
	Burrower = "ScrapBurrower"
}

Waves.scrapOf = scrapOf

Waves.mummyFrom = 101
local mummyOf = {
	Walker = "Mummy",
	Runner = "SandRunner",
	Spitter = "SandSpitter",
	Exploder = "DustJar",
	Brute = "TombBrute",
	EliteBrute = "CoffinHauler",
	Splitter = "BasketSplitter",
	Splitling = "LittleMummy",
	Crawler = "Scarab",
	SporePod = "SandUrn",
	Rotwing = "DustWing",
	Burrower = "SandBurrower"
}

Waves.mummyOf = mummyOf

Waves.gasCanIds = { GasCan = true, DustJar = true }

local function setTable(p: number, _: boolean?) -- 3 equivalent calls inferred from this helper
	if Waves.mummyFrom <= p then
		return mummyOf
	end

	return if Waves.scrapFrom <= p then scrapOf else nil
end

function Waves.setId(p: string, p2: number, _: boolean?)
	local v = setTable(p2) -- inferred equivalent call

	if v then
		return v[p] or p
	end

	return p
end

function Waves.weights(p: number, p2: number?, _: boolean?)
	local v = Waves.setWeights(p)
	local v2 = setTable(p2 or p) -- inferred equivalent call

	if not v2 then
		return v
	end

	local weights = {}

	for k, weight in v do
		local v3 = v2[k] or k

		if Waves.gasCanIds[v3] then
			weight = Waves.gasCan.weight
		end

		weights[v3] = weight
	end

	return weights
end

function Waves.setWeights(p: number)
	local v = { Walker = 1 }

	if p >= 3 then
		v.Runner = math.min(0.8, p * 0.025 + 0.2)
	end

	if p >= 5 then
		v.Spitter = math.min(0.3, p * 0.006 + 0.1)
	end

	if p >= 7 then
		v.Exploder = math.min(0.3, p * 0.006 + 0.1)
	end

	if p >= 11 then
		v.Brute = math.min(0.35, (p - 11) * 0.01 + 0.08)
	end

	if p >= 24 then
		v.EliteBrute = math.min(0.2, (p - 23) * 0.004)
	end

	return v
end

function Waves.moneyPerWave(p: number)
	local v = math.min(p, 200)
	local v2 = math.min(v, 50)
	return (math.floor(v * 10 + 25 + v2 * 0.05 * v2))
end

Waves.themeFrom = 12
Waves.themeOrder = { "RunnerRush", "HeavyWave", "SpitterStorm" }
Waves.themes = {
	RunnerRush = {
		weights = { Runner = 1 },
		count = 1.5,
		hp = 0.5,
		banner = "RUNNER RUSH!",
		sub = "Fast zombies everywhere!",
		color = { 255, 214, 64 },
		sound = { "Boss", 1.25 }
	},
	HeavyWave = {
		weights = { Brute = 1, EliteBrute = 0.3, Walker = 0.3 },
		from = { EliteBrute = 24 },
		matchHp = 1.1,
		minPerPlayer = 4,
		banner = "HEAVY WAVE!",
		sub = "Big zombies incoming!",
		color = { 255, 140, 50 },
		sound = { "AbomSmash", 0.9 }
	},
	SpitterStorm = {
		weights = { Spitter = 1, Walker = 0.5 },
		count = 0.8,
		banner = "SPITTER STORM!",
		sub = "Watch out for spit!",
		color = { 140, 220, 80 },
		sound = { "GasPuff", 0.85 }
	}
}

local function nextRandom(p: number) -- 3 equivalent calls inferred from this helper
	return p * 48271 % 2147483647
end

function Waves.themeOf(p: number, p2: number)
	local bossEvery = Waves.bossEvery

	if p < Waves.themeFrom or p % bossEvery < 2 then
		return nil
	end

	local v = p // bossEvery
	local v2 = 2 + nextRandom((p2 + v * 7919 + 1) * 48271 % 2147483647) % (bossEvery - 2) -- inferred equivalent call

	if p % bossEvery ~= v2 then
		return nil
	end

	local clone = table.clone(Waves.themeOrder)
	local random = nextRandom(p2 + 17) -- inferred equivalent call

	for i = #clone, 2, -1 do
		random = nextRandom(random) -- inferred equivalent call

		local v3 = random % i + 1
		local v4 = clone[v3]
		local v5 = clone[i]
		clone[i] = v4
		clone[v3] = v5
	end

	return clone[(v - 1) % #clone + 1]
end

function Waves.themeWeights(p: string, p2: number, p3: number?, _: boolean?)
	local theme = Waves.themes[p]
	local v = setTable(p3 or p2) -- inferred equivalent call
	local weights = {}

	for k, weight in theme.weights do
		local v2 = theme.from and theme.from[k]

		if v2 and p2 < v2 then
			continue
		end

		k = v and v[k] or k
		weights[k] = weight
	end

	return weights
end

return Waves