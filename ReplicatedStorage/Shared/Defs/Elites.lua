local Waves = require(script.Parent.Waves)

local Elites = {
	enabled = false,
	order = { "Armored", "Swift", "Splitter", "Vampire", "Shielder" },
	list = {
		Armored = { taken = 0.6 },
		Swift = { speed = 1.6 },
		Splitter = { split = 3, splitHp = 0.25, spread = 22 },
		Vampire = { lifesteal = 0.5 },
		Shielder = { radius = 120, taken = 0.7 }
	},
	hp = 4,
	damage = 1.3,
	fromWave = 15,
	maxPerWave = 4,
	partyDouble = 3,
	cap = 5,
	shieldRefresh = 0.25,
	never = {
		Exploder = true,
		GasCan = true,
		FrostWalker = true,
		Splitling = true,
		Crawler = true,
		ScrapSplitling = true,
		ScrapCrawler = true,
		Burrower = true,
		ScrapBurrower = true,
		DustJar = true,
		LittleMummy = true,
		Scarab = true,
		SandBurrower = true
	}
}

function Elites.countFor(p: number, p2: number)
	if p < Elites.fromWave or p % Waves.bossEvery == 0 then
		return 0
	end

	local v = math.min(Elites.maxPerWave, 1 + (p - Elites.fromWave) // 10)

	if Elites.partyDouble <= p2 then
		v *= 2
	end

	return (math.min(Elites.cap, v))
end

function Elites.reward(p: number)
	return p * 8 + 40
end

function Elites.allowed(p: string, p2): boolean
	return p2 ~= nil and not (p2.boss or p2.anchored or Elites.never[p])
end

return Elites