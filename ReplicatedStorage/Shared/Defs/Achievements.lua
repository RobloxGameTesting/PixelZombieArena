local Classes = require(script.Parent.Classes)
local Costumes = require(script.Parent.Costumes)
local Guns = require(script.Parent.Guns)
local Mastery = require(script.Parent.Mastery)
local Pets = require(script.Parent.Pets)
local Raid = require(script.Parent.Raid)

local Achievements = {}
Achievements.version = 4
Achievements.goals = {
	{
		id = "G1_Gun",
		field = "Gun",
		text = "Buy the Dual Pistols",
		gun = "DualPistols",
		reward = 2000,
		target = "Guns",
		camp = true,
		guide = true,
		resultText = "Buy the Dual Pistols at camp"
	},
	{
		id = "G2_Wave5",
		field = "Wave5",
		text = "Reach wave 10",
		reward = 4000,
		wave = 10,
		after = "G1_Gun",
		target = "Pads",
		guide = true
	},
	{
		id = "G3_Class",
		field = "Class",
		text = "Buy the Marksman class",
		class = "Marksman",
		reward = Classes.Marksman.price,
		target = "Classes",
		camp = true,
		guide = true,
		resultText = "Buy the Marksman class at camp"
	},
	{
		id = "G4_Boss",
		field = "Boss",
		text = "Beat the wave 20 boss",
		reward = 5000,
		wave = 21,
		target = "Pads"
	}
}

Achievements.goalById = {}

for k, goal in Achievements.goals do
	goal.index = k
	Achievements.goalById[goal.id] = goal
end

Achievements.groups = {
	{ id = "Survive", name = "SURVIVE" },
	{ id = "Hunter", name = "HUNTER" },
	{ id = "Arsenal", name = "ARSENAL" },
	{ id = "Classes", name = "CLASSES" },
	{ id = "Squad", name = "SQUAD" },
	{ id = "Style", name = "STYLE" },
	{ id = "Raid", name = "RAID", when = "raid" }
}

Achievements.list = {
	{
		id = "ReachWave",
		group = "Survive",
		name = "Reach wave",
		icon = "trophy",
		stat = "wave",
		match = true,
		tiers = {
			{ goal = 25, stars = 2, text = "Reach wave 25" }
		}
	},
	{
		id = "DeepWave",
		group = "Survive",
		name = "Reach a deep wave",
		icon = "crown",
		stat = "wave",
		match = true,
		tiers = {
			{ goal = 35, stars = 3, text = "Reach wave 35" },
			{ goal = 50, stars = 5, text = "Reach wave 50" }
		}
	},
	{
		id = "Matches",
		group = "Survive",
		name = "Play matches",
		icon = "retry",
		stat = "matches",
		match = true,
		tiers = {
			{ goal = 3, stars = 1, text = "Play 3 matches" },
			{ goal = 10, stars = 2, text = "Play 10 matches" },
			{ goal = 30, stars = 3, text = "Play 30 matches" },
			{ goal = 75, stars = 4, text = "Play 75 matches" },
			{ goal = 150, stars = 5, text = "Play 150 matches" }
		}
	},
	{
		id = "HardWave",
		group = "Survive",
		name = "Hard mode: reach wave",
		icon = "skull",
		stat = "hardWave",
		match = true,
		hard = true,
		tiers = {
			{ goal = 10, stars = 2, text = "Reach wave 10 on Hard" },
			{ goal = 20, stars = 3, text = "Reach wave 20 on Hard" }
		}
	},
	{
		id = "Kills",
		group = "Hunter",
		name = "Defeat zombies",
		icon = "zombie",
		stat = "kills",
		match = true,
		tiers = {
			{ goal = 500, stars = 1, text = "Defeat 500 zombies" },
			{ goal = 2500, stars = 2, text = "Defeat 2,500 zombies" },
			{ goal = 10000, stars = 3, text = "Defeat 10,000 zombies" },
			{ goal = 100000, stars = 4, text = "Defeat 100,000 zombies" },
			{ goal = 250000, stars = 5, text = "Defeat 250,000 zombies" }
		}
	},
	{
		id = "Bosses",
		group = "Hunter",
		name = "Survive boss waves",
		icon = "target",
		stat = "bosses",
		match = true,
		tiers = {
			{ goal = 3, stars = 1, text = "Survive 3 boss waves" },
			{ goal = 10, stars = 2, text = "Survive 10 boss waves" },
			{ goal = 30, stars = 3, text = "Survive 30 boss waves" },
			{ goal = 75, stars = 4, text = "Survive 75 boss waves" },
			{ goal = 200, stars = 5, text = "Survive 200 boss waves" }
		}
	},
	{
		id = "FourthGun",
		group = "Arsenal",
		name = "Get your 4th gun in a match",
		icon = "minigun",
		stat = "fourthGun",
		match = true,
		tiers = {
			{ goal = 1, stars = 1, text = "Get your 4th gun in a match" }
		}
	},
	{
		id = "GunLevel",
		group = "Arsenal",
		name = "Upgrade guns",
		icon = "upgrade",
		stat = "gunUpgrades",
		tiers = {
			{ goal = 5, stars = 1, text = "Upgrade guns 5 times" },
			{ goal = 20, stars = 2, text = "Upgrade guns 20 times" },
			{ goal = 50, stars = 3, text = "Upgrade guns 50 times" },
			{ goal = 90, stars = 4, text = "Upgrade guns 90 times" },
			{ goal = 130, stars = 5, text = "Upgrade guns 130 times" }
		}
	},
	{
		id = "Guns",
		group = "Arsenal",
		name = "Own guns you bought",
		icon = "assaultRifle",
		stat = "guns",
		tiers = {
			{ goal = 3, stars = 1, text = "Own 3 guns you bought" },
			{ goal = 6, stars = 2, text = "Own 6 guns you bought" },
			{ goal = 10, stars = 3, text = "Own 10 guns you bought" }
		}
	},
	{
		id = "Classes",
		group = "Classes",
		name = "Own classes",
		icon = "classSurvivor",
		stat = "classes",
		tiers = {
			{ goal = 5, stars = 1, text = "Own 5 classes" },
			{ goal = 7, stars = 2, text = "Own 7 classes" },
			{ goal = 9, stars = 3, text = "Own 9 classes" }
		}
	},
	{
		id = "SkillLevel",
		group = "Classes",
		name = "Upgrade skills",
		icon = "shield",
		stat = "skillUpgrades",
		tiers = {
			{ goal = 5, stars = 1, text = "Upgrade skills 5 times" },
			{ goal = 15, stars = 2, text = "Upgrade skills 15 times" },
			{ goal = 40, stars = 3, text = "Upgrade skills 40 times" },
			{ goal = 90, stars = 4, text = "Upgrade skills 90 times" },
			{ goal = 150, stars = 5, text = "Upgrade skills 150 times" }
		}
	},
	{
		id = "MasteryLevel",
		group = "Classes",
		name = "Reach mastery level",
		icon = "upgrade",
		stat = "masteryLevel",
		when = "mastery",
		tiers = {
			{ goal = 10, stars = 1, text = "Reach mastery level 10" },
			{ goal = 25, stars = 2, text = "Reach mastery level 25" },
			{ goal = 50, stars = 3, text = "Reach mastery level 50" }
		}
	},
	{
		id = "Keystone",
		group = "Classes",
		name = "Unlock a keystone",
		icon = "star",
		stat = "keystones",
		when = "mastery",
		tiers = {
			{ goal = 1, stars = 2, text = "Unlock a keystone" }
		}
	},
	{
		id = "CampLevel",
		group = "Classes",
		name = "Reach camp level",
		icon = "crown",
		stat = "campLevel",
		when = "mastery",
		tiers = {
			{ goal = 10, stars = 1, text = "Reach camp level 10" },
			{ goal = 25, stars = 2, text = "Reach camp level 25" }
		}
	},
	{
		id = "Squad",
		group = "Squad",
		name = "Play with another survivor",
		icon = "party",
		stat = "squad",
		match = true,
		tiers = {
			{ goal = 1, stars = 1, text = "Play with another survivor" },
			{ goal = 10, stars = 2, text = "Play 10 squad matches (2+ players)" },
			{ goal = 30, stars = 3, text = "Play 30 squad matches (2+ players)" },
			{ goal = 40, stars = 4, text = "Play 40 squad matches (2+ players)" },
			{ goal = 50, stars = 5, text = "Play 50 squad matches (2+ players)" }
		}
	},
	{
		id = "Maps",
		group = "Squad",
		name = "Play on different maps",
		icon = "pin",
		stat = "maps",
		match = true,
		tiers = {
			{ goal = 2, stars = 1, text = "Play on 2 maps" },
			{ goal = 3, stars = 2, text = "Play on 3 maps" }
		}
	},
	{
		id = "Outfits",
		group = "Style",
		name = "Unlock items in Outfits",
		icon = "wardrobe",
		stat = "outfits",
		tiers = {
			{ goal = 1, stars = 1, text = "Unlock an item in Outfits" },
			{ goal = 3, stars = 2, text = "Unlock 3 items in Outfits" },
			{ goal = 6, stars = 3, text = "Unlock 6 items in Outfits" }
		}
	},
	{
		id = "PetCollect",
		group = "Style",
		name = "Collect pets",
		icon = "pets",
		stat = "petsCollected",
		when = "pets",
		tiers = {
			{ goal = 3, stars = 1, text = "Collect 3 different pets" },
			{ goal = 6, stars = 2, text = "Collect 6 different pets" }
		}
	},
	{
		id = "PetGold",
		group = "Style",
		name = "Make a Gold pet",
		icon = "star",
		stat = "petGold",
		when = "pets",
		tiers = {
			{ goal = 1, stars = 2, text = "Make a Gold pet" }
		}
	},
	{
		id = "PetRainbow",
		group = "Style",
		name = "Make a Rainbow pet",
		icon = "star",
		stat = "petRainbow",
		when = "pets",
		tiers = {
			{ goal = 1, stars = 3, text = "Make a Rainbow pet" }
		}
	},
	{
		id = "KrakenClear",
		group = "Raid",
		name = "Clear the Kraken Raid",
		icon = "crate",
		stat = "raidClears",
		when = "raid",
		tiers = {
			{ goal = 1, stars = 1, text = "Clear the Kraken Raid" },
			{ goal = 10, stars = 2, text = "Clear the Kraken Raid 10 times" },
			{ goal = 50, stars = 3, text = "Clear the Kraken Raid 50 times" },
			{ goal = 200, stars = 4, text = "Clear the Kraken Raid 200 times" }
		}
	},
	{
		id = "KrakenSolo",
		group = "Raid",
		name = "Clear the Kraken Raid alone",
		icon = "skull",
		stat = "raidSolo",
		when = "raid",
		tiers = {
			{ goal = 1, stars = 3, text = "Clear the Kraken Raid alone" }
		}
	},
	{
		id = "KrakenFast",
		group = "Raid",
		name = "Clear the Kraken Raid fast",
		icon = "clock",
		stat = "raidFast",
		lowerBetter = true,
		when = "raid",
		tiers = {
			{ goal = 180, stars = 2, text = "Clear the Kraken Raid in under 3:00" },
			{ goal = 135, stars = 3, text = "Clear the Kraken Raid in under 2:15" },
			{ goal = 105, stars = 4, text = "Clear the Kraken Raid in under 1:45" }
		}
	},
	{
		id = "RaidMedals",
		group = "Raid",
		name = "Earn raid medals",
		icon = "trophy",
		stat = "raidMedals",
		when = "raid",
		tiers = {
			{ goal = 50, stars = 1, text = "Earn 50 raid medals" },
			{ goal = 300, stars = 2, text = "Earn 300 raid medals" },
			{ goal = 1000, stars = 3, text = "Earn 1,000 raid medals" }
		}
	}
}

local function enabled(p)
	local when = p.when

	if when == "raid" then
		return Raid.on()
	elseif when == "pets" then
		return Pets.on()
	elseif when == "mastery" then
		return Mastery.isEnabled()
	end

	return true
end

for i = #Achievements.list, 1, -1 do
	local when = Achievements.list[i].when
	local v

	if when == "raid" then
		v = Raid.on()
	elseif when == "pets" then
		v = Pets.on()
	else
		v = when ~= "mastery" or Mastery.isEnabled()
	end

	if not v then
		table.remove(Achievements.list, i)
	end
end

for i = #Achievements.groups, 1, -1 do
	local when = Achievements.groups[i].when
	local v

	if when == "raid" then
		v = Raid.on()
	elseif when == "pets" then
		v = Pets.on()
	else
		v = when ~= "mastery" or Mastery.isEnabled()
	end

	if not v then
		table.remove(Achievements.groups, i)
	end
end

Achievements.byId = {}
Achievements.total = 0

for k, item in Achievements.list do
	item.index = k
	Achievements.byId[item.id] = item

	for _, tier in item.tiers do
		Achievements.total += tier.stars
	end
end

function Achievements.starsUpTo(p, p2: number)
	local total = 0

	for i = 1, math.min(p2, #p.tiers) do
		total += p.tiers[i].stars
	end

	return total
end

Achievements.groupById = {}

for k, group in Achievements.groups do
	group.index = k
	Achievements.groupById[group.id] = group
end

local function count(maps) -- 1 equivalent call inferred from this helper
	local count2 = 0

	if typeof(maps) == "table" then
		for _, item in maps do
			if item then
				count2 += 1
			end
		end
	end

	return count2
end

local function sum(gearLevels)
	local total = 0

	if typeof(gearLevels) == "table" then
		for _, item in gearLevels do
			if typeof(item) == "number" and item > 0 then
				total += item
			end
		end
	end

	return total
end

function Achievements.boughtGuns(p)
	local count2 = 0

	if typeof(p.weapons) ~= "table" then
		return count2
	end

	for k, weapon in p.weapons do
		local v = Guns.byId[k]

		if weapon and v and (v.price or 0) > 0 then
			count2 += 1
		end
	end

	return count2
end

local function raidStats(data)
	local v = 0
	local v2 = 0
	local v3 = 0
	local total = 0
	local raid = data.raid
	local v4 = typeof(raid) == "table" and raid.bosses

	if typeof(v4) ~= "table" then
		return v, v2, v3, total
	end

	for k, v5 in v4 do
		if typeof(v5) ~= "table" then
			continue
		end

		local earned = v5.earned or v5.medals

		if typeof(earned) == "number" and earned == earned and earned > 0 then
			total += math.floor(earned)
		end

		if k ~= "Kraken" then
			continue
		end

		v = typeof(v5.clears) ~= "number" and 0 or math.max(0, (math.floor(v5.clears)))
		local best = v5.best

		if typeof(best) ~= "table" then
			continue
		end

		for k2, v6 in best do
			if not (typeof(v6) == "number" and v6 == v6 and v6 > 0) then
				continue
			end

			v2 = k2 == "solo" and 1 or v2

			if v3 == 0 then
				v3 = v6
			else
				v3 = math.min(v3, v6)
			end
		end
	end

	return v, v2, v3, total
end

local function petStats(data)
	local count2 = 0
	local v = 0
	local v2 = 0
	local pets = data.pets

	if typeof(pets) ~= "table" then
		return count2, v, v2
	end

	local v3 = {}

	if typeof(pets.owned) == "table" then
		for k, v4 in pets.owned do
			if typeof(v4) ~= "table" then
				continue
			end

			local v5 = typeof(v4.n) ~= "number" and 0 or v4.n
			local v6 = typeof(v4.gold) ~= "number" and 0 or v4.gold
			v3[k] = (typeof(v4.rainbow) ~= "number" and 0 or v4.rainbow) > 0 and 3 or v6 > 0 and 2 or v5 > 0 and 1 or 0
		end
	end

	if Pets.bookOn() and typeof(pets.dex) == "table" then
		for k, v4 in pets.dex do
			if typeof(v4) == "number" then
				v3[k] = math.max(v3[k] or 0, v4)
			end
		end
	end

	for k, v4 in v3 do
		if v4 >= 1 and Pets.byId[k] then
			count2 += 1
		end

		v = v4 >= 2 and 1 or v

		if v4 >= 3 then
			v2 = 1
		end
	end

	return count2, v, v2
end

local function masteryStats(data)
	local maxValue = 0
	local count2 = 0
	local v = 0
	local mastery = data.mastery

	if typeof(mastery) ~= "table" then
		return maxValue, count2, v
	end

	if typeof(mastery.classes) == "table" then
		for k, class in mastery.classes do
			if typeof(class) ~= "table" then
				continue
			end

			if typeof(class.xp) == "number" and class.xp == class.xp then
				maxValue = math.max(maxValue, Mastery.levelOf(class.xp))
			end

			local tree = Mastery.treeOf(k)

			if not (tree and typeof(class.picks) == "table") then
				continue
			end

			for k2 in class.picks do
				local v2 = tree.byId[k2]

				if v2 and v2.kind == "keystone" then
					count2 += 1
				end
			end
		end
	end

	if
		typeof(mastery.camp) == "table"
		and typeof(mastery.camp.xp) == "number"
		and mastery.camp.xp == mastery.camp.xp
	then
		v = Mastery.levelOf(mastery.camp.xp, Mastery.campMaxLevel)
	end

	return maxValue, count2, v
end

function Achievements.stats(data)
	local counts = data.achievements and data.achievements.counts or {}
	local count2 = 0

	if typeof(data.classes) == "table" then
		for k, class in data.classes do
			local class2 = Classes[k]

			if class and class2 then
				count2 += 1
			end
		end
	end

	local count3 = 0

	if typeof(data.costumes) == "table" then
		for k, costume in data.costumes do
			if costume and Costumes.priceOf(k) then
				count3 += 1
			end
		end
	end

	local total = 0

	if typeof(data.levels) == "table" then
		for k in data.levels do
			if typeof(k) == "string" then
				total += Guns.levelOf(data, k)
			end
		end
	end

	local raidClears, raidSolo, raidFast, raidMedals = raidStats(data)
	local petsCollected, petGold, petRainbow = petStats(data)
	local masteryLevel, keystones, campLevel = masteryStats(data)

	return {
		matches = counts.matches or data.matches or 0,
		wave = counts.wave or math.max(data.bestWave or 0, data.bestWaveHard or 0),
		hardWave = data.bestWaveHard or 0,
		kills = counts.kills or data.totalKills or 0,
		bosses = counts.bosses or 0,
		fourthGun = counts.fourthGun or 0,
		gunUpgrades = total,
		guns = Achievements.boughtGuns(data),
		classes = count2,
		skillUpgrades = sum(data.gearLevels),
		squad = counts.squad or 0,
		maps = count(counts.maps), -- inferred equivalent call
		outfits = count3,
		raidClears = raidClears,
		raidSolo = raidSolo,
		raidFast = raidFast,
		raidMedals = raidMedals,
		petsCollected = petsCollected,
		petGold = petGold,
		petRainbow = petRainbow,
		masteryLevel = masteryLevel,
		keystones = keystones,
		campLevel = campLevel
	}
end

function Achievements.goalDone(p, p2: string): boolean
	local goals = p.achievements and p.achievements.goals
	return typeof(goals) == "table" and goals[p2] == true
end

function Achievements.goalsDone(p)
	local count2 = 0

	for _, goal in Achievements.goals do
		if Achievements.goalDone(p, goal.id) then
			count2 += 1
		end
	end

	return count2
end

function Achievements.goalAvailable(p, p2)
	return p2.after == nil or Achievements.goalDone(p, p2.after)
end

function Achievements.currentGoal(p)
	for _, goal in Achievements.goals do
		if not Achievements.goalDone(p, goal.id) then
			return goal
		end
	end

	return nil
end

function Achievements.unlocked(_): boolean
	return true
end

function Achievements.gotOf(p, p2)
	local got = p.achievements and p.achievements.got
	local v = typeof(got) == "table" and got[p2.id] or 0
	return (math.clamp(typeof(v) ~= "number" and 0 or math.floor(v), 0, #p2.tiers))
end

function Achievements.reachedOf(data, p)
	local v = p[data.stat] or 0
	local v2 = 0

	for k, tier in data.tiers do
		local v3

		if data.lowerBetter then
			if v > 0 then
				v3 = v <= tier.goal
			else
				v3 = false
			end
		else
			v3 = tier.goal <= v
		end

		if v3 then
			v2 = k
		end
	end

	return v2
end

function Achievements.view(p)
	local stats = Achievements.stats(p)
	local result = {
		stars = 0,
		total = Achievements.total,
		stats = stats,
		ready = 0,
		readyMoney = 0,
		unlocked = Achievements.unlocked(p),
		goalsDone = Achievements.goalsDone(p),
		rows = {},
		groups = {}
	}

	for _, group in Achievements.groups do
		result.groups[group.id] = 0
	end

	for _, item in Achievements.list do
		local got = Achievements.gotOf(p, item)
		local reached = Achievements.reachedOf(item, stats)
		local ready = math.max(0, reached - got)
		local tier

		if got < #item.tiers then
			tier = got + 1
		end

		result.rows[item.id] = {
			got = got,
			reached = reached,
			count = stats[item.stat] or 0,
			goal = item.tiers[tier or #item.tiers].goal,
			tier = tier,
			ready = ready,
			stars = math.max(0, Achievements.starsUpTo(item, reached) - Achievements.starsUpTo(item, got)),
			money = 0,
			done = tier == nil
		}

		result.stars += Achievements.starsUpTo(item, got)
		result.ready += ready
		result.readyMoney += 0
		local groups = result.groups
		local group = item.group
		groups[group] += ready
	end

	return result
end

function Achievements.nearest(p, flag: boolean?)
	local stats = Achievements.stats(p)
	local v = -1
	local v2 = nil

	for _, item in Achievements.list do
		if not (item.match and (flag or not item.hard)) then
			continue
		end

		local reached = Achievements.reachedOf(item, stats)
		local tier = item.tiers[reached + 1]

		if not tier then
			continue
		end

		local count2 = stats[item.stat] or 0
		local v3 = count2 / tier.goal

		if not (v < v3) then
			continue
		end

		v2 = {
			id = item.id,
			tier = reached + 1,
			text = tier.text,
			count = count2,
			goal = tier.goal,
			stars = tier.stars
		}
		v = v3
	end

	return v2
end

Achievements.tierNames = { "I", "II", "III", "IV", "V" }

return Achievements