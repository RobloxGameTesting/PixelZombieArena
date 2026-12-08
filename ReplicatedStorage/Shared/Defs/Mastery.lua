local RunService = game:GetService("RunService")

local Mastery = {}
Mastery.enabled = true

function Mastery.isEnabled()
	if Mastery.enabled == true then
		return true
	elseif Mastery.enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

Mastery.maxLevel = 50
Mastery.campMaxLevel = 25

local v = {
	120,
	160,
	200,
	240,
	280,
	320,
	360,
	400,
	450
}
function Mastery.xpToNext(p: number)
	if p <= 9 then
		return v[math.max(1, p)]
	end

	if p <= 19 then
		return (p - 10) * 70 + 550
	end

	return if p <= 34 then 2400 else 3600
end

local v2 = { 0 }

for i = 2, Mastery.maxLevel do
	v2[i] = v2[i - 1] + Mastery.xpToNext(i - 1)
end

Mastery.curve = 2
local v3 = {
	35,
	40,
	60,
	80,
	110,
	140,
	170,
	260,
	380
}
local v4 = { 0 }

for i = 2, Mastery.maxLevel do
	local v5 = i - 1
	local v6

	if v5 <= 9 then
		v6 = v3[v5]
	elseif v5 <= 19 then
		v6 = (v5 - 10) * 100 + 400
	else
		v6 = Mastery.xpToNext(v5)
	end

	v4[i] = v4[i - 1] + v6
end

function Mastery.migrateXp(p: number, p2: number?)
	local v5 = p2 or Mastery.maxLevel
	local v6 = 1

	while v6 < v5 and v4[v6 + 1] <= p do
		v6 += 1
	end

	return (math.max(p, v2[v6]))
end

function Mastery.totalXp(p: number)
	return v2[math.clamp(math.floor(p), 1, Mastery.maxLevel)]
end

function Mastery.levelOf(p: number, p2: number?)
	local v5 = p2 or Mastery.maxLevel
	local v6 = 1

	while v6 < v5 and v2[v6 + 1] <= p do
		v6 += 1
	end

	return v6
end

function Mastery.progress(p: number, p2: number?)
	local v5 = p2 or Mastery.maxLevel
	local level = Mastery.levelOf(p, v5)

	if v5 <= level then
		return level, 0, 0
	end

	return level, p - v2[level], Mastery.xpToNext(level)
end

function Mastery.pointsOf(p: number)
	return p
end

Mastery.waveXp = 15
Mastery.matchXpCap = 1035
Mastery.hardScale = 1.5
function Mastery.runXp(p: number, p2: string?)
	local v5 = math.min(Mastery.matchXpCap, Mastery.waveXp * math.max(0, p - 1))

	if p2 == "Hard" then
		v5 *= Mastery.hardScale
	end

	return (math.floor(v5))
end

Mastery.backfill = { perMatch = 100, campMaxLevel = 25, survivorMaxLevel = 20 }

Mastery.rowGate = { 0, 2, 4, 6, 8, 10, 12, 13 }
Mastery.synergyPartnerMin = 4
Mastery.maxKeystones = 1

Mastery.devAttribute = "MasteryAllKeystones"
Mastery.normalRules = table.freeze({ keystones = Mastery.maxKeystones, extraPoints = 0 })
Mastery.devRules = table.freeze({ keystones = 3, extraPoints = 10 })

function Mastery.rulesOf(instance)
	if not instance and RunService:IsClient() then
		local Players = game:GetService("Players")
		instance = Players.LocalPlayer
	end

	if instance and instance:GetAttribute(Mastery.devAttribute) == true then
		return Mastery.devRules
	end

	return Mastery.normalRules
end

Mastery.newNodeRows = { [5] = true, [6] = true, [7] = true }

Mastery.barricadeHpCap = 2

Mastery.campPerks = {
	{ level = 5, id = "StartDiamonds", value = 50, label = "+50 starting diamonds" },
	{ level = 10, id = "SupplyHeal", value = 0.1, label = "Supply heals +10%" },
	{ level = 15, id = "Pickup", value = 0.1, label = "Pickup range +10%" },
	{ level = 20, id = "Dash", value = -0.05, label = "Dash cooldown -0.05s" },
	{ level = 25, id = "Combo", value = 0.25, label = "Combo time +0.25s" }
}

function Mastery.campBonus(value: number?, p: string)
	for _, campPerk in Mastery.campPerks do
		if campPerk.id == p then
			if (value or 0) >= campPerk.level then
				return campPerk.value
			end

			return 0
		end
	end

	return 0
end

local function tideNode(id, branch, row, cost, kind, name, short, text, mods, partner, weak) -- 144 equivalent calls inferred from this helper
	return {
		id = id,
		branch = branch,
		row = row,
		cost = cost,
		kind = kind,
		name = name,
		short = short,
		text = text,
		mods = mods,
		partner = partner,
		weak = weak
	}
end

local nodes2 = {
	tideNode("T1", "Q", 1, 1, "small", "Strong Current", "+6%", "Waves hit harder.", { -- inferred equivalent call
		{ stat = "damage", mult = 1.06 }
	}),
	tideNode("T2", "Q", 1, 1, "small", "Long Wave", "+10%", "Waves travel farther.", { -- inferred equivalent call
		{ stat = "length", mult = 1.1 }
	}),
	tideNode("T3", "Q", 2, 2, "big", "Big Wave", "Big Wave", "Wider waves.", { -- inferred equivalent call
		{ stat = "width", add = 60 }
	}),
	tideNode("T4", "Q", 3, 1, "small", "Hard Push", "+25%", "Pushes zombies farther.", { -- inferred equivalent call
		{ stat = "push", mult = 1.25 }
	}),
	tideNode("T5", "Q", 3, 1, "small", "Cheap Water", "-10%", "Costs less.", { -- inferred equivalent call
		{ stat = "price", mult = 0.9 }
	}),
	tideNode("T6", "Q", 4, 2, "big", "Double Wave", "Double Wave", "A second wave follows.", { -- inferred equivalent call
		{ flag = "doubleWave", share = 0.6, delay = 0.4 }
	}),
	tideNode("T7", "Q", 5, 1, "small", "Long Soak", "+2s", "Zombies stay soaked longer.", { -- inferred equivalent call
		{ stat = "soakTime", add = 2 }
	}),
	tideNode("T8", "Q", 5, 1, "small", "Swift Wave", "+25%", "Faster waves.", { -- inferred equivalent call
		{ stat = "speed", mult = 1.25 }
	}),
	tideNode("T9", "Q", 6, 2, "big", "Crashing Surf", "Crashing Surf", "Waves crash at the end.", { -- inferred equivalent call
		{ flag = "crashingSurf", radius = 100, share = 1 }
	}),
	tideNode("T10", "Q", 6, 2, "synergy", "Feed the Deep", "Feed the Deep", "Waves make your arms slam.", { -- inferred equivalent call
		{ flag = "feedTheDeep" }
	}, "E"),
	tideNode("T11", "Q", 7, 1, "small", "Heavy Water", "+12%", "Waves hit much harder.", { -- inferred equivalent call
		{ stat = "damage", mult = 1.12 }
	}),
	tideNode( -- inferred equivalent call
		"T12",
		"Q",
		8,
		5,
		"keystone",
		"Tsunami",
		"TSUNAMI",
		"A giant wave: twice as wide, over twice as long, 40% harder, and it pushes 50% farther.",
		{
			{ stat = "width", mult = 2 },
			{ stat = "length", mult = 2.15 },
			{ stat = "push", mult = 1.5 },
			{ stat = "damage", mult = 1.4 },
			{ stat = "price", mult = 1.3 },
			{ flag = "tsunami" }
		}
	),
	tideNode("K1", "E", 1, 1, "small", "Thick Arms", "+15%", "Arms are tougher.", { -- inferred equivalent call
		{ stat = "hp", mult = 1.15 }
	}),
	tideNode("K2", "E", 1, 1, "small", "Heavy Slam", "+6%", "Arms hit harder.", { -- inferred equivalent call
		{ stat = "slamDamage", mult = 1.06 }
	}),
	tideNode("K3", "E", 2, 2, "big", "Long Reach", "+25%", "Bigger slams.", { -- inferred equivalent call
		{ stat = "slamRadius", mult = 1.25 }
	}),
	tideNode("K4", "E", 3, 1, "small", "Quick Slam", "-0.15s", "Arms slam more often.", { -- inferred equivalent call
		{ stat = "slamEvery", add = -0.15 }
	}),
	tideNode("K5", "E", 3, 1, "small", "Cheap Arms", "-10%", "Costs less.", { -- inferred equivalent call
		{ stat = "price", mult = 0.9 },
		{ stat = "maxPrice", mult = 0.9 }
	}),
	tideNode("K6", "E", 4, 2, "big", "Twin Slam", "Twin Slam", "Arms also slam the other side.", { -- inferred equivalent call
		{ flag = "twinSlam", share = 0.5 }
	}),
	tideNode("K7", "E", 5, 1, "small", "Slam Shove", "Shove", "Slams push zombies away.", { -- inferred equivalent call
		{ flag = "slamShove", push = 60 }
	}),
	tideNode("K8", "E", 5, 1, "small", "Heavy Soak", "-25%", "Slams soak zombies even more.", { -- inferred equivalent call
		{ flag = "heavySoak", slow = 0.25 }
	}),
	tideNode("K9", "E", 6, 2, "big", "Big Slam", "Big Slam", "Slams hit big zombies and bosses harder.", { -- inferred equivalent call
		{ flag = "bigSlam", mult = 1.5 }
	}),
	tideNode("K10", "E", 6, 2, "synergy", "Whirl Arms", "Whirl Arms", "Arms slam faster in a Maelstrom.", { -- inferred equivalent call
		{ flag = "whirlArms", rate = 0.5 }
	}, "R"),
	tideNode("K11", "E", 7, 1, "small", "Crushing Slam", "+12%", "Arms hit much harder.", { -- inferred equivalent call
		{ stat = "slamDamage", mult = 1.12 }
	}),
	tideNode( -- inferred equivalent call
		"K12",
		"E",
		8,
		5,
		"keystone",
		"Elder Arm",
		"ELDER ARM",
		"Every kraken arm becomes an elder arm: 50% more health, 35% harder slams, 20% wider.",
		{
			{ stat = "slamRadius", mult = 1.2 },
			{ stat = "slamDamage", mult = 1.35 },
			{ stat = "hp", mult = 1.5 },
			{ stat = "price", mult = 1.3 },
			{ stat = "priceStep", mult = 1.3 },
			{ stat = "maxPrice", mult = 1.3 },
			{ flag = "elderArm" }
		}
	),
	tideNode("M1", "R", 1, 1, "small", "Deep Pull", "+15%", "Pulls harder.", { -- inferred equivalent call
		{ stat = "pull", mult = 1.15 }
	}),
	tideNode("M2", "R", 1, 1, "small", "Churn", "+6%", "Spins hit harder.", { -- inferred equivalent call
		{ stat = "tickDamage", mult = 1.06 }
	}),
	tideNode("M3", "R", 2, 2, "big", "Wide Whirl", "Wide Whirl", "Bigger whirlpool.", { -- inferred equivalent call
		{ stat = "radius", add = 50 }
	}),
	tideNode("M4", "R", 3, 1, "small", "Long Spin", "+1s", "Lasts longer.", { -- inferred equivalent call
		{ stat = "duration", add = 1 }
	}),
	tideNode("M5", "R", 3, 1, "small", "Cheap Storm", "-10%", "Costs less.", { -- inferred equivalent call
		{ stat = "price", mult = 0.9 }
	}),
	tideNode("M6", "R", 4, 2, "big", "Geyser Burst", "Geyser Burst", "A bigger geyser at the end.", { -- inferred equivalent call
		{ stat = "geyserDamage", mult = 1.4 },
		{ stat = "geyserRadius", mult = 1.2 }
	}),
	tideNode("M7", "R", 5, 1, "small", "Boss Drag", "50%", "Slows bosses inside.", { -- inferred equivalent call
		{ flag = "bossDrag", slow = 0.5 }
	}),
	tideNode("M8", "R", 5, 1, "small", "Lingering Soak", "+2s", "Zombies stay soaked after the whirlpool.", { -- inferred equivalent call
		{ flag = "lingeringSoak", add = 2 }
	}),
	tideNode("M9", "R", 6, 2, "big", "Twin Geyser", "Twin Geyser", "A geyser bursts midway too.", { -- inferred equivalent call
		{ flag = "twinGeyser", share = 0.6 }
	}),
	tideNode("M10", "R", 6, 2, "synergy", "Rip Current", "Rip Current", "Waves feed your Maelstrom.", { -- inferred equivalent call
		{ flag = "ripCurrent", time = 2, grow = 1.2 }
	}, "Q"),
	tideNode("M11", "R", 7, 1, "small", "Crushing Depths", "+12%", "Spins hit much harder.", { -- inferred equivalent call
		{ stat = "tickDamage", mult = 1.12 }
	}),
	tideNode( -- inferred equivalent call
		"M12",
		"R",
		8,
		5,
		"keystone",
		"Abyss",
		"ABYSS",
		"The Maelstrom wanders through the crowd, lasts 3s longer and pulls 40% harder.",
		{
			{ stat = "duration", add = 3 },
			{ stat = "pull", mult = 1.4 },
			{ stat = "price", mult = 1.4 },
			{ flag = "abyss", speed = 40, share = 1 }
		}
	)
}

local v5 = { T12 = "Costs 30% more", K12 = "Arms cost 30% more", M12 = "Costs 40% more" }
local nodes3 = {
	{
		id = "M1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Quick Lock",
		short = "-30%",
		text = "Locks on faster.",
		mods = {
			{ stat = "lockTime", mult = 0.7 }
		}
	},
	{
		id = "M2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Scope",
		short = "+10%",
		text = "Locks on in a wider circle.",
		mods = {
			{ stat = "radius", mult = 1.1 }
		}
	},
	{
		id = "M3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Double Tap",
		short = "Double Tap",
		text = "Two shots per target.",
		mods = {
			{ flag = "doubleTap", share = 0.55 }
		}
	},
	{
		id = "M4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Hollow Tips",
		short = "+6%",
		text = "Lock shots hit harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "M5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Extra Lock",
		short = "+1",
		text = "Locks one more zombie.",
		mods = {
			{ stat = "targets", add = 1 }
		}
	},
	{
		id = "M6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Paint Target",
		short = "Paint Target",
		text = "Locked zombies take more damage from you.",
		mods = {
			{ flag = "paint", time = 3, mult = 1.15 }
		}
	},
	{
		id = "M7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Big Game",
		short = "Big Game",
		text = "Locks the biggest zombies first.",
		mods = {
			{ flag = "bigGame", mult = 1.15 }
		}
	},
	{
		id = "M8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "No Waste",
		short = "No Waste",
		text = "Missed locks find a new target.",
		mods = {
			{ flag = "retarget" }
		}
	},
	{
		id = "M9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Patient Eye",
		short = "Patient Eye",
		text = "Stand still for a free Multi-Lock.",
		mods = {
			{ flag = "patient", still = 2, gap = 8 }
		}
	},
	{
		id = "M10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Steady Locks",
		short = "Steady Locks",
		text = "More locks during Steady Aim.",
		mods = {
			{ flag = "steadyLocks", targets = 4 }
		}
	},
	{
		id = "M11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Sharp Eye",
		short = "+12%",
		text = "Lock shots hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.12 }
		}
	},
	{
		id = "M12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Bullet Hail",
		short = "BULLET HAIL",
		text = "Multi-Lock locks twice as many zombies and fires twice as fast.",
		weak = "Each shot deals 70% damage",
		mods = {
			{ stat = "targets", mult = 2 },
			{ stat = "shotGap", mult = 0.5 },
			{ stat = "damage", mult = 0.7 },
			{ flag = "bulletHail" }
		}
	},
	{
		id = "S1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Focus",
		short = "+1s",
		text = "Steady Aim lasts longer.",
		mods = {
			{ stat = "duration", add = 1 }
		}
	},
	{
		id = "S2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Light Feet",
		short = "Faster",
		text = "You move a bit faster while aiming.",
		mods = {
			{ modifier = 3, mult = 0.75 }
		}
	},
	{
		id = "S3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Pierce Plus",
		short = "Pierce Plus",
		text = "Shots pierce one more zombie.",
		mods = {
			{ modifier = 2, add = 1 },
			{ flag = "piercePlus" }
		}
	},
	{
		id = "S4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Steady Hands",
		short = "+10%",
		text = "Steady Aim hits harder.",
		mods = {
			{ modifier = 1, add = 0.1 }
		}
	},
	{
		id = "S5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Quick Focus",
		short = "-10%",
		text = "Steady Aim costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "S6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Crit Focus",
		short = "Crit Focus",
		text = "Some shots hit for double damage.",
		mods = {
			{ flag = "critFocus", chance = 0.15 }
		}
	},
	{
		id = "S7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Bullseye",
		short = "Bullseye",
		text = "Kills make Steady Aim last longer.",
		mods = {
			{ flag = "bullseye", add = 0.3, max = 4 }
		}
	},
	{
		id = "S8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Calm Breath",
		short = "Calm Breath",
		text = "Stay healthy to hit even harder.",
		mods = {
			{ flag = "calmBreath", above = 0.7, add = 0.1 }
		}
	},
	{
		id = "S9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Long Shot",
		short = "Long Shot",
		text = "Far shots hit harder.",
		mods = {
			{
				flag = "longShot",
				range = 1.3,
				per = 40,
				step = 0.01,
				max = 0.25
			}
		}
	},
	{
		id = "S10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Charged Rail",
		short = "Charged Rail",
		text = "Rail Shot is stronger during Steady Aim.",
		mods = {
			{ flag = "chargedRail", mult = 1.25 }
		}
	},
	{
		id = "S11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Iron Focus",
		short = "+10%",
		text = "Steady Aim hits much harder.",
		mods = {
			{ modifier = 1, add = 0.1 }
		}
	},
	{
		id = "S12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Deadeye Stance",
		short = "DEADEYE",
		text = "Steady Aim no longer slows you, makes you shoot 25% faster and lasts 1s longer.",
		mods = {
			{ modifier = 3, mult = 0 },
			{
				addModifier = { stat = "fireRate", mult = 0.25 }
			},
			{ stat = "duration", add = 1 },
			{ flag = "deadeye" }
		}
	},
	{
		id = "R1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Beam",
		short = "+8%",
		text = "Wider beam.",
		mods = {
			{ stat = "width", mult = 1.08 }
		}
	},
	{
		id = "R2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Cheap Charge",
		short = "-10%",
		text = "Rail Shot costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "R3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Piercer",
		short = "Piercer",
		text = "Loses less power per zombie.",
		mods = {
			{ stat = "falloff", add = -0.05 },
			{ flag = "piercer" }
		}
	},
	{
		id = "R4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Hot Core",
		short = "+6%",
		text = "Rail Shot hits harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "R5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Heavy Push",
		short = "+30%",
		text = "Pushes zombies farther.",
		mods = {
			{ stat = "knockback", mult = 1.3 }
		}
	},
	{
		id = "R6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Twin Rail",
		short = "Twin Rail",
		text = "Fires a second beam right after.",
		mods = {
			{ flag = "twinRail", delay = 0.25, share = 0.25 }
		}
	},
	{
		id = "R7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Big Catch",
		short = "Big Catch",
		text = "Get diamonds back on big hits.",
		mods = {
			{ flag = "bigCatch", kills = 10, refund = 0.5 }
		}
	},
	{
		id = "R8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Boss Breaker",
		short = "+25% boss",
		text = "Hits bosses harder.",
		mods = {
			{ flag = "bossBreaker", mult = 1.25 }
		}
	},
	{
		id = "R9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Wall Piercer",
		short = "Wall Piercer",
		text = "The beam goes through walls.",
		mods = {
			{ flag = "wallPierce" }
		}
	},
	{
		id = "R10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Lock & Load",
		short = "Lock & Load",
		text = "Locked zombies take more Rail damage.",
		mods = {
			{ flag = "lockLoad", time = 3, mult = 1.3 }
		}
	},
	{
		id = "R11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Overcharge",
		short = "+8%",
		text = "Rail Shot hits much harder.",
		mods = {
			{ stat = "damage", mult = 1.08 }
		}
	},
	{
		id = "R12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Mega Rail",
		short = "MEGA RAIL",
		text = "A beam 60% wider. The first 6 zombies it hits take full damage.",
		weak = "Costs 25% more",
		mods = {
			{ stat = "width", mult = 1.6 },
			{ stat = "price", mult = 1.25 },
			{ flag = "megaRail", full = 6 }
		}
	}
}

local nodes4 = {
	{
		id = "T1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Thick Steel",
		short = "+8%",
		text = "Steel walls are tougher.",
		mods = {
			{ stat = "hp", mult = 1.08 }
		}
	},
	{
		id = "T2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Quick Weld",
		short = "-20%",
		text = "Extra walls cost less.",
		mods = {
			{ stat = "priceStep", mult = 0.8 }
		}
	},
	{
		id = "T3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Shock Wall",
		short = "Shock Wall",
		text = "Hits on the wall turn into lightning.",
		mods = {
			{
				flag = "shockWall",
				share = 0.3,
				jumps = 2,
				range = 120,
				falloff = 0.8,
				gap = 0.3
			}
		}
	},
	{
		id = "T4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Blast Proof",
		short = "-30%",
		text = "Takes less damage from blasts.",
		mods = {
			{ flag = "blastProof", mult = 0.7 }
		}
	},
	{
		id = "T5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Spare Steel",
		short = "Every 4th",
		text = "Every 4th wall is free.",
		mods = {
			{ flag = "spareSteel", every = 4 }
		}
	},
	{
		id = "T6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Overload Wall",
		short = "Overload",
		text = "Breaks with a burst of lightning.",
		mods = {
			{ flag = "overload", radius = 100, share = 1 }
		}
	},
	{
		id = "T7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Charged Up",
		short = "Charged Up",
		text = "Tougher while overclocked.",
		mods = {
			{ flag = "chargedUp", mult = 1.15 }
		}
	},
	{
		id = "T8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Heavy Duty",
		short = "Heavy Duty",
		text = "Big zombies hurt it less.",
		mods = {
			{ flag = "bigHitShield", mult = 0.8 }
		}
	},
	{
		id = "T9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Lightning Rod",
		short = "Lightning Rod",
		text = "The wall catches spit aimed near it.",
		mods = {
			{ flag = "lightningRod", radius = 44 }
		}
	},
	{
		id = "T10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Grid",
		short = "Grid",
		text = "Walls near coils pass lightning along.",
		mods = {
			{ flag = "grid", chains = 1 }
		}
	},
	{
		id = "T11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Reinforce",
		short = "+15%",
		text = "Steel walls are much tougher.",
		mods = {
			{ stat = "hp", mult = 1.15 }
		}
	},
	{
		id = "T12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Fortress Plate",
		short = "FORTRESS",
		text = "Steel walls with 60% more health. Zombies that hit them get zapped by lightning that jumps up to 5 times.",
		weak = "Costs 25% more",
		mods = {
			{ stat = "hp", mult = 1.6 },
			{ stat = "price", mult = 1.25 },
			{
				flag = "shockWall",
				share = 0.6,
				jumps = 5,
				range = 120,
				falloff = 0.8,
				gap = 0.3
			},
			{ flag = "fortressPlate" }
		}
	},
	{
		id = "C1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hot Wire",
		short = "+5%",
		text = "Coils zap harder.",
		mods = {
			{ stat = "damage", mult = 1.05 }
		}
	},
	{
		id = "C2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Tall Coil",
		short = "+8% range",
		text = "Coils reach farther.",
		mods = {
			{ stat = "range", mult = 1.08 }
		}
	},
	{
		id = "C3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Long Chain",
		short = "Long Chain",
		text = "Lightning jumps to 2 more zombies.",
		mods = {
			{ stat = "chains", add = 2 },
			{ stat = "chainFalloff", add = -0.05 },
			{ flag = "longChain" }
		}
	},
	{
		id = "C4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Copper Core",
		short = "+5%",
		text = "Coils zap harder.",
		mods = {
			{ stat = "damage", mult = 1.05 }
		}
	},
	{
		id = "C5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Bulk Coils",
		short = "-20%",
		text = "Extra coils cost less.",
		mods = {
			{ stat = "priceStep", mult = 0.8 }
		}
	},
	{
		id = "C6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Thunder Burst",
		short = "Thunder Burst",
		text = "Every 4th zap hits all at full power.",
		mods = {
			{ flag = "thunderBurst", every = 4 }
		}
	},
	{
		id = "C7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Static",
		short = "Static",
		text = "Zapped zombies take more damage.",
		mods = {
			{ flag = "static", time = 2, mult = 1.1 }
		}
	},
	{
		id = "C8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Storm Hour",
		short = "Storm Hour",
		text = "Zaps faster in big hordes.",
		mods = {
			{ flag = "stormHour", alive = 100, mult = 1.3 }
		}
	},
	{
		id = "C9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Twin Arc",
		short = "Twin Arc",
		text = "Fires two arcs at once.",
		mods = {
			{ flag = "twinArc", share = 0.6 }
		}
	},
	{
		id = "C10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Supercharged",
		short = "Supercharged",
		text = "Overclocked coils jump farther.",
		mods = {
			{ flag = "supercharged", chains = 2 }
		}
	},
	{
		id = "C11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "High Voltage",
		short = "+10%",
		text = "Coils zap much harder.",
		mods = {
			{ stat = "damage", mult = 1.1 }
		}
	},
	{
		id = "C12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Tesla Tower",
		short = "TESLA TOWER",
		text = "A taller coil: 40% more range, and its lightning jumps twice as many times.",
		mods = {
			{ stat = "range", mult = 1.4 },
			{ stat = "chains", mult = 2 },
			{ flag = "teslaTower" }
		}
	},
	{
		id = "O1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Boost",
		short = "+10%",
		text = "Overclock lasts longer.",
		mods = {
			{ stat = "duration", mult = 1.1 }
		}
	},
	{
		id = "O2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Boost",
		short = "+8%",
		text = "Overclock reaches farther.",
		mods = {
			{ stat = "radius", mult = 1.08 }
		}
	},
	{
		id = "O3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Cooldown Glow",
		short = "Afterglow",
		text = "Machines stay fast a bit after.",
		mods = {
			{ flag = "afterglow", time = 3, rate = 1.5 }
		}
	},
	{
		id = "O4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Budget Boost",
		short = "-10%",
		text = "Overclock costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "O5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Hands On",
		short = "+10% gun",
		text = "Your gun fires faster too.",
		mods = {
			{ flag = "handsOn", fireRate = 0.1 }
		}
	},
	{
		id = "O6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Power Surge",
		short = "Power Surge",
		text = "Turning it on zaps zombies near your machines.",
		mods = {
			{ flag = "surge", share = 1 }
		}
	},
	{
		id = "O7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Hot Streak",
		short = "Hot Streak",
		text = "Kills make it last longer.",
		mods = {
			{ flag = "hotStreak", add = 0.2, max = 4 }
		}
	},
	{
		id = "O8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Team Boost",
		short = "Team Boost",
		text = "Teammates' machines get even faster.",
		mods = {
			{ flag = "teamBoost", add = 0.25 }
		}
	},
	{
		id = "O9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Rush Build",
		short = "Rush Build",
		text = "Build cheaper while it's on.",
		mods = {
			{ flag = "rushBuild", mult = 0.7 }
		}
	},
	{
		id = "O10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Hardened",
		short = "Hardened",
		text = "Overclocked walls take less damage.",
		mods = {
			{ flag = "hardened", mult = 0.75 }
		}
	},
	{
		id = "O11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Max Boost",
		short = "+15%",
		text = "Overclock lasts much longer.",
		mods = {
			{ stat = "duration", mult = 1.15 }
		}
	},
	{
		id = "O12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Overclock Max",
		short = "OVERCLOCK MAX",
		text = "Overclocked machines shoot 25% faster, and the boost ring follows you.",
		mods = {
			{ stat = "rate", mult = 1.25 },
			{ flag = "followRing" }
		}
	}
}

local nodes5 = {
	{
		id = "H1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Warm Hands",
		short = "+10%",
		text = "Heals a bit more.",
		mods = {
			{ stat = "healShare", mult = 1.1 }
		}
	},
	{
		id = "H2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Pulse",
		short = "+10%",
		text = "Reaches farther.",
		mods = {
			{ stat = "radius", mult = 1.1 }
		}
	},
	{
		id = "H3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Shove Wave",
		short = "Shove Wave",
		text = "Pushes zombies back much farther.",
		mods = {
			{ stat = "pushRadius", mult = 1.4 },
			{ stat = "pushTo", mult = 1.3 },
			{ flag = "shoveWave" }
		}
	},
	{
		id = "H4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Quick Pulse",
		short = "-0.4s",
		text = "Ready again sooner.",
		mods = {
			{ stat = "cooldown", add = -0.4 }
		}
	},
	{
		id = "H5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Kit",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "H6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Second Wind",
		short = "Second Wind",
		text = "Healed players run faster for a moment.",
		mods = {
			{ flag = "secondWind", time = 2, speed = 0.2 }
		}
	},
	{
		id = "H7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Triage",
		short = "Triage",
		text = "Heals hurt players even more.",
		mods = {
			{ flag = "triage", below = 0.3, mult = 1.5 }
		}
	},
	{
		id = "H8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Echo Pulse",
		short = "Echo Pulse",
		text = "Sometimes pulses twice.",
		mods = {
			{ flag = "echoPulse", chance = 0.25, delay = 0.5, share = 0.5 }
		}
	},
	{
		id = "H9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Big Heart",
		short = "Big Heart",
		text = "Healing raises max health for the wave.",
		mods = {
			{ flag = "bigHeart", step = 0.05, max = 0.2 }
		}
	},
	{
		id = "H10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Patch Pulse",
		short = "Patch Pulse",
		text = "Also repairs your stations.",
		mods = {
			{ flag = "patchPulse", share = 0.2 }
		}
	},
	{
		id = "H11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Strong Pulse",
		short = "+15%",
		text = "Heals much more.",
		mods = {
			{ stat = "healShare", mult = 1.15 }
		}
	},
	{
		id = "H12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Life Wave",
		short = "LIFE WAVE",
		text = "Heal Pulse reaches 60% farther, heals 60% more and pushes zombies 50% farther.",
		mods = {
			{ stat = "radius", mult = 1.6 },
			{ stat = "healShare", mult = 1.6 },
			{ stat = "pushTo", mult = 1.5 },
			{ flag = "lifeWave" }
		}
	},
	{
		id = "St1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Strong Beam",
		short = "+10%",
		text = "Heals faster.",
		mods = {
			{ stat = "healShare", mult = 1.1 }
		}
	},
	{
		id = "St2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Beam",
		short = "+10%",
		text = "Reaches farther.",
		mods = {
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "St3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Twin Beam",
		short = "Twin Beam",
		text = "Heals two players at once.",
		mods = {
			{ flag = "twinBeam", share = 0.5 }
		}
	},
	{
		id = "St4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Sturdy Frame",
		short = "+20%",
		text = "Stations are tougher.",
		mods = {
			{ stat = "hp", mult = 1.2 }
		}
	},
	{
		id = "St5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Bulk Supplies",
		short = "-20%",
		text = "Extra stations cost less.",
		mods = {
			{ stat = "priceStep", mult = 0.8 }
		}
	},
	{
		id = "St6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Overheal",
		short = "Overheal",
		text = "Extra healing becomes a shield (up to 20% health).",
		mods = {
			{ flag = "overheal", cap = 0.2, life = 5, lockout = 4 }
		}
	},
	{
		id = "St7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Repair Plus",
		short = "x2 repair",
		text = "Repairs machines twice as fast.",
		mods = {
			{ stat = "repairShare", mult = 2 }
		}
	},
	{
		id = "St8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Emergency",
		short = "Emergency",
		text = "Heals twice as fast in an emergency.",
		mods = {
			{ flag = "emergency", below = 0.3, mult = 2 }
		}
	},
	{
		id = "St9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Field Hospital",
		short = "+1 station",
		text = "One more station.",
		mods = {
			{ stat = "maxCount", add = 1 }
		}
	},
	{
		id = "St10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Lifeline",
		short = "Lifeline",
		text = "Stations revive downed teammates slowly.",
		mods = {
			{ flag = "lifeline", time = 6, perWave = 2 }
		}
	},
	{
		id = "St11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Wide Care",
		short = "+15%",
		text = "Reaches much farther.",
		mods = {
			{ stat = "range", mult = 1.15 }
		}
	},
	{
		id = "St12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Mega Station",
		short = "MEGA STATION",
		text = "Each station heals up to 3 players at full power, with 50% more range.",
		mods = {
			{ stat = "range", mult = 1.5 },
			{ flag = "megaStation", targets = 3 }
		}
	},
	{
		id = "D1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Cable",
		short = "+10%",
		text = "Reaches farther.",
		mods = {
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "D2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Fast Charge",
		short = "-1s",
		text = "Ready again sooner.",
		mods = {
			{ stat = "cooldown", add = -1 }
		}
	},
	{
		id = "D3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Jump Start",
		short = "Jump Start",
		text = "Revived players run fast for a moment.",
		mods = {
			{ flag = "jumpStart", time = 5, speed = 0.25 }
		}
	},
	{
		id = "D4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Thick Shield",
		short = "+0.5s",
		text = "A longer shield after a revive.",
		mods = {
			{ stat = "grace", add = 0.5 },
			{ stat = "selfShield", add = 0.5 }
		}
	},
	{
		id = "D5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Pads",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "D6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Clear!",
		short = "Clear!",
		text = "Pushes zombies away from the target.",
		mods = {
			{ flag = "clear" }
		}
	},
	{
		id = "D7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Second Chance",
		short = "Second Chance",
		text = "Get yourself back up (3 times a run).",
		mods = {
			{
				flag = "secondChance",
				delay = 3,
				hp = 0.3,
				perWave = 1,
				perRun = 3
			}
		}
	},
	{
		id = "D8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Steady Pulse",
		short = "Steady Pulse",
		text = "Charges faster with a big team.",
		mods = {
			{ flag = "steadyPulse", alive = 2, cut = 1.5 }
		}
	},
	{
		id = "D9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Chain Shock",
		short = "Chain Shock",
		text = "Shocks two players at once.",
		mods = {
			{ flag = "chainShock", share = 0.5 }
		}
	},
	{
		id = "D10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Pulse Pads",
		short = "Pulse Pads",
		text = "Also fires a free Heal Pulse.",
		mods = {
			{ flag = "pulsePads" }
		}
	},
	{
		id = "D11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Iron Shield",
		short = "+0.5s",
		text = "An even longer shield.",
		mods = {
			{ stat = "grace", add = 0.5 },
			{ stat = "selfShield", add = 0.5 }
		}
	},
	{
		id = "D12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Phoenix",
		short = "PHOENIX",
		text = "Defibrillator: double range, 1.5s shorter cooldown, full heal and a 4s shield (once per wave for each player).",
		mods = {
			{ stat = "range", mult = 2 },
			{ stat = "cooldown", add = -1.5 },
			{ flag = "phoenix", shield = 4, minCooldown = 7 }
		}
	}
}

local nodes6 = {
	{
		id = "G1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Bigger Bang",
		short = "+5%",
		text = "Grenades hit harder.",
		mods = {
			{ stat = "damage", mult = 1.05 }
		}
	},
	{
		id = "G2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Strong Arm",
		short = "+10%",
		text = "Throw farther.",
		mods = {
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "G3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "More Bomblets",
		short = "+2 bomblets",
		text = "Scatters more bomblets.",
		mods = {
			{ stat = "bomblets", add = 2 },
			{ stat = "bombletDamage", mult = 0.85 }
		}
	},
	{
		id = "G4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Wide Blast",
		short = "+5%",
		text = "Bigger blast.",
		mods = {
			{ stat = "blastRadius", mult = 1.05 }
		}
	},
	{
		id = "G5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Pins",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "G6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Impact Fuse",
		short = "Impact Fuse",
		text = "Blows up on the first zombie it hits.",
		mods = {
			{ stat = "flightTime", mult = 0.6 },
			{ flag = "impactFuse", reach = 24 }
		}
	},
	{
		id = "G7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Shrapnel Rain",
		short = "Shrapnel Rain",
		text = "Big hits scatter extra bomblets.",
		mods = {
			{ flag = "shrapnelRain", hits = 10, extra = 2 }
		}
	},
	{
		id = "G8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Combo Blast",
		short = "Combo Blast",
		text = "Hits harder on a combo.",
		mods = {
			{ flag = "comboBlast", combo = 25, mult = 1.15 }
		}
	},
	{
		id = "G9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Cluster Chain",
		short = "Cluster Chain",
		text = "Bomblets pop into more bomblets.",
		mods = {
			{ flag = "clusterChain", count = 2, share = 0.3 }
		}
	},
	{
		id = "G10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Hot Shrapnel",
		short = "Hot Shrapnel",
		text = "Bomblets leave little fires.",
		mods = {
			{ flag = "hotShrapnel", time = 2, radius = 34 }
		}
	},
	{
		id = "G11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Charge",
		short = "+10%",
		text = "Grenades hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.1 }
		}
	},
	{
		id = "G12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Skip Bomb",
		short = "SKIP BOMB",
		text = "The grenade skips 3 times along the ground, blasting for 35% damage each time it lands.",
		weak = "Costs 15% more",
		mods = {
			{ stat = "price", mult = 1.15 },
			{
				flag = "skipBomb",
				skips = 3,
				share = 0.35,
				bomblets = 2,
				step = 80,
				gap = 0.22
			}
		}
	},
	{
		id = "K1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Daze",
		short = "+0.2s",
		text = "Stuns a bit longer.",
		mods = {
			{ stat = "stunTime", add = 0.2 }
		}
	},
	{
		id = "K2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Shock",
		short = "+8%",
		text = "Bigger shockwave.",
		mods = {
			{ stat = "blastRadius", mult = 1.08 }
		}
	},
	{
		id = "K3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Wall Slam",
		short = "Wall Slam",
		text = "Zombies slammed into walls get hurt.",
		mods = {
			{ flag = "wallSlam", mult = 2 }
		}
	},
	{
		id = "K4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Hard Shock",
		short = "+20%",
		text = "Hits harder.",
		mods = {
			{ stat = "damage", mult = 1.2 }
		}
	},
	{
		id = "K5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Traps",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "K6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Trip Line",
		short = "Trip Line",
		text = "Goes off from farther away.",
		mods = {
			{ stat = "triggerRadius", mult = 1.8 },
			{ flag = "tripLine" }
		}
	},
	{
		id = "K7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Dazed Targets",
		short = "Dazed Targets",
		text = "Stunned zombies take more damage.",
		mods = {
			{ flag = "dazed", mult = 1.15 }
		}
	},
	{
		id = "K8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Quick Set",
		short = "-50%",
		text = "Ready faster.",
		mods = {
			{ stat = "armTime", mult = 0.5 }
		}
	},
	{
		id = "K9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Launch Pad",
		short = "Launch Pad",
		text = "Stunned zombies fly far when blasted again.",
		mods = {
			{ flag = "launchPad", knock = 2, land = 1.25 }
		}
	},
	{
		id = "K10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Softened Up",
		short = "Softened Up",
		text = "Stunned zombies take more grenade damage.",
		mods = {
			{ flag = "softenedUp", mult = 1.25 }
		}
	},
	{
		id = "K11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Deep Daze",
		short = "+0.3s",
		text = "Stuns even longer.",
		mods = {
			{ stat = "stunTime", add = 0.3 }
		}
	},
	{
		id = "K12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Shock Toss",
		short = "SHOCK TOSS",
		text = "Throw your Shockwave Bomb where you aim. It goes off when touched or after 2 seconds, with a 30% bigger blast.",
		weak = "Costs 20% more",
		mods = {
			{ stat = "blastRadius", mult = 1.3 },
			{ stat = "price", mult = 1.2 },
			{ flag = "shockToss", range = 340, fuse = 2, flight = 0.5 }
		}
	},
	{
		id = "F1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hot Fuel",
		short = "+8%",
		text = "Burns hotter.",
		mods = {
			{ stat = "burnDps", mult = 1.08 }
		}
	},
	{
		id = "F2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Spill",
		short = "+6%",
		text = "Bigger fire pool.",
		mods = {
			{ stat = "fireRadius", mult = 1.06 }
		}
	},
	{
		id = "F3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Long Burn",
		short = "+3s",
		text = "Fire lasts longer.",
		mods = {
			{ stat = "fireTime", add = 3 }
		}
	},
	{
		id = "F4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Sticky Fire",
		short = "+0.5s",
		text = "Zombies burn longer.",
		mods = {
			{ stat = "burnTime", add = 0.5 }
		}
	},
	{
		id = "F5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Bottles",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "F6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Fire Spread",
		short = "Fire Spread",
		text = "Burning zombies leave fire when they fall.",
		mods = {
			{ flag = "fireSpread", time = 2, radius = 40 }
		}
	},
	{
		id = "F7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Fuel Up",
		short = "Fuel Up",
		text = "Big crowds make the fire grow.",
		mods = {
			{ flag = "fuelUp", count = 10, mult = 1.2 }
		}
	},
	{
		id = "F8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Fire Bomb",
		short = "x3 blast",
		text = "The bottle blast hits harder.",
		mods = {
			{ stat = "damage", mult = 3 }
		}
	},
	{
		id = "F9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Firewall",
		short = "Firewall",
		text = "Makes a long wall of fire.",
		mods = {
			{ flag = "firewall", length = 220, width = 60 }
		}
	},
	{
		id = "F10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Lit Traps",
		short = "Lit Traps",
		text = "Shockwaves set zombies on fire.",
		mods = {
			{ flag = "litTraps" }
		}
	},
	{
		id = "F11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Blaze",
		short = "+15%",
		text = "Burns much hotter.",
		mods = {
			{ stat = "burnDps", mult = 1.15 }
		}
	},
	{
		id = "F12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Fire Link",
		short = "FIRE LINK",
		text = "Nearby fire pools link into walls of fire (up to 3), and fire burns 15% hotter.",
		mods = {
			{ stat = "burnDps", mult = 1.15 },
			{ flag = "fireLink", range = 220, width = 50, max = 3 }
		}
	}
}

local nodes7 = {
	{
		id = "F1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Cold Snap",
		short = "+6%",
		text = "Frost grenades hit harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "F2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Big Freeze",
		short = "+8%",
		text = "Bigger freeze.",
		mods = {
			{ stat = "blastRadius", mult = 1.08 }
		}
	},
	{
		id = "F3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Ice Shards",
		short = "Ice Shards",
		text = "Frozen zombies shatter into flying shards.",
		mods = {
			{ flag = "iceShards", count = 4, share = 0.4, range = 110 }
		}
	},
	{
		id = "F4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Long Freeze",
		short = "+0.2s",
		text = "Freezes a bit longer.",
		mods = {
			{ stat = "freezeTime", add = 0.2 }
		}
	},
	{
		id = "F5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Ice",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "F6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Frost Field",
		short = "Frost Field",
		text = "Leaves icy ground that slows zombies.",
		mods = {
			{ flag = "frostField", time = 3, slow = 0.4, radius = 0.8 }
		}
	},
	{
		id = "F7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Brittle",
		short = "+60%",
		text = "Frozen zombies take even more damage.",
		mods = {
			{ flag = "brittle", bonus = 0.6 }
		}
	},
	{
		id = "F8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Cold Combo",
		short = "+0.5s",
		text = "Freezes longer on a combo.",
		mods = {
			{ flag = "coldCombo", combo = 25, add = 0.5 }
		}
	},
	{
		id = "F9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Deep Freeze",
		short = "Deep Freeze",
		text = "Hit frozen zombies to keep them frozen.",
		mods = {
			{ flag = "deepFreeze", add = 1, gap = 5 }
		}
	},
	{
		id = "F10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Cold Front",
		short = "Cold Front",
		text = "Grenades near emitters trigger a freeze pulse.",
		mods = {
			{ flag = "coldFront", time = 0.8, gap = 8 }
		}
	},
	{
		id = "F11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Glacial",
		short = "+12%",
		text = "Frost grenades hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.12 }
		}
	},
	{
		id = "F12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Blizzard Bomb",
		short = "BLIZZARD BOMB",
		text = "Frost Grenade blasts 50% wider and leaves a 4s blizzard that freezes zombies inside every 1.5s.",
		weak = "Costs 20% more",
		mods = {
			{ stat = "blastRadius", mult = 1.5 },
			{ stat = "price", mult = 1.2 },
			{ flag = "blizzard", time = 4, every = 1.5 }
		}
	},
	{
		id = "E1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Frost Coil",
		short = "+6%",
		text = "Emitters freeze harder.",
		mods = {
			{ stat = "frostDps", mult = 1.06 }
		}
	},
	{
		id = "E2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Chill",
		short = "+8%",
		text = "Reaches farther.",
		mods = {
			{ stat = "range", mult = 1.08 }
		}
	},
	{
		id = "E3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Deep Chill",
		short = "60% slow",
		text = "Slows zombies even more.",
		mods = {
			{ stat = "slow", add = 0.1 },
			{ flag = "deepChill" }
		}
	},
	{
		id = "E4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Thick Ice",
		short = "+20%",
		text = "Emitters are tougher.",
		mods = {
			{ stat = "hp", mult = 1.2 }
		}
	},
	{
		id = "E5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Bulk Pylons",
		short = "-20%",
		text = "Extra emitters cost less.",
		mods = {
			{ stat = "priceStep", mult = 0.8 }
		}
	},
	{
		id = "E6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Freeze Pulse",
		short = "Freeze Pulse",
		text = "Pulses to freeze zombies close by.",
		mods = {
			{ flag = "freezePulse", every = 4, radius = 60, time = 0.8 }
		}
	},
	{
		id = "E7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Ice Armor",
		short = "-30%",
		text = "Takes less damage from chilled zombies.",
		mods = {
			{ flag = "iceArmor", mult = 0.7 }
		}
	},
	{
		id = "E8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Frostbite",
		short = "+10%",
		text = "Chilled zombies take more damage.",
		mods = {
			{ flag = "frostbite", mult = 1.1 }
		}
	},
	{
		id = "E9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Shatter Zone",
		short = "Shatter Zone",
		text = "Zombies near emitters shatter when they die.",
		mods = {
			{ flag = "shatterZone", share = 0.3 }
		}
	},
	{
		id = "E10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Recharge",
		short = "Recharge",
		text = "Absolute Zero supercharges your emitters.",
		mods = {
			{ flag = "recharge", mult = 1.5, time = 4 }
		}
	},
	{
		id = "E11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Permafrost",
		short = "+12%",
		text = "Emitters freeze much harder.",
		mods = {
			{ stat = "frostDps", mult = 1.12 }
		}
	},
	{
		id = "E12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Glacier Pylon",
		short = "GLACIER PYLON",
		text = "A huge pylon: 40% more range, slows 10% more and deals 50% more frost damage.",
		mods = {
			{ stat = "range", mult = 1.4 },
			{ stat = "slow", add = 0.1 },
			{ stat = "frostDps", mult = 1.5 },
			{ flag = "glacierPylon" }
		}
	},
	{
		id = "Z1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Zero",
		short = "+6%",
		text = "Bigger freeze.",
		mods = {
			{ stat = "radius", mult = 1.06 }
		}
	},
	{
		id = "Z2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Cheap Zero",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "Z3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Lingering Cold",
		short = "Lingering Cold",
		text = "Zombies stay slow after thawing.",
		mods = {
			{ flag = "lingeringCold", time = 2, slow = 0.4 }
		}
	},
	{
		id = "Z4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Long Zero",
		short = "+0.3s",
		text = "Freezes longer.",
		mods = {
			{ stat = "freezeTime", add = 0.3 }
		}
	},
	{
		id = "Z5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Sharp Cold",
		short = "+20%",
		text = "Hits harder.",
		mods = {
			{ stat = "damage", mult = 1.2 }
		}
	},
	{
		id = "Z6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Ice Nova",
		short = "Ice Nova",
		text = "Hits chilled zombies twice as hard.",
		mods = {
			{ flag = "iceNova", mult = 2 }
		}
	},
	{
		id = "Z7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Desperate Cold",
		short = "-50%",
		text = "Cheaper when you're in trouble.",
		mods = {
			{ flag = "desperateCold", below = 0.3, mult = 0.5 }
		}
	},
	{
		id = "Z8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Cold Heart",
		short = "-20%",
		text = "Take less damage right after.",
		mods = {
			{ flag = "coldHeart", time = 2, mult = 0.8 }
		}
	},
	{
		id = "Z9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Freeze Frame",
		short = "Freeze Frame",
		text = "Freezes spit and rocks out of the air.",
		mods = {
			{ flag = "freezeFrame" }
		}
	},
	{
		id = "Z10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Cold Combo Shot",
		short = "Cold Combo Shot",
		text = "Frost grenades hit harder right after.",
		mods = {
			{ flag = "coldShot", time = 3, mult = 1.3 }
		}
	},
	{
		id = "Z11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Wider Zero",
		short = "+10%",
		text = "Even bigger freeze.",
		mods = {
			{ stat = "radius", mult = 1.1 }
		}
	},
	{
		id = "Z12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Absolute Shatter",
		short = "ABSOLUTE SHATTER",
		text = "Absolute Zero freezes 1s longer and reaches 25% farther. Zombies that shatter freeze others nearby for 0.8s.",
		mods = {
			{ stat = "freezeTime", add = 1 },
			{ stat = "radius", mult = 1.25 },
			{ flag = "absoluteShatter", time = 0.8, radius = 70 }
		}
	}
}

local nodes8 = {
	{
		id = "P1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Strong Brew",
		short = "+6%",
		text = "Poison hurts more.",
		mods = {
			{ stat = "poisonDps", mult = 1.06 }
		}
	},
	{
		id = "P2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Cloud",
		short = "+8%",
		text = "Bigger gas cloud.",
		mods = {
			{ stat = "cloudRadius", mult = 1.08 }
		}
	},
	{
		id = "P3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Lingering Cloud",
		short = "+2s",
		text = "The cloud stays longer.",
		mods = {
			{ stat = "cloudTime", add = 2 }
		}
	},
	{
		id = "P4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Long Throw",
		short = "+10%",
		text = "Throw farther.",
		mods = {
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "P5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Flask",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "P6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Heavy Gas",
		short = "Heavy Gas",
		text = "Adds 2 poison stacks at once.",
		mods = {
			{ flag = "heavyGas", stacks = 2 }
		}
	},
	{
		id = "P7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Weak Spot",
		short = "+10%",
		text = "Fully poisoned zombies take more damage.",
		mods = {
			{ flag = "weakSpot", mult = 1.1 }
		}
	},
	{
		id = "P8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Toxic Combo",
		short = "+20%",
		text = "Bigger clouds on a combo.",
		mods = {
			{ flag = "toxicCombo", combo = 25, mult = 1.2 }
		}
	},
	{
		id = "P9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Drifting Cloud",
		short = "Drifting Cloud",
		text = "The cloud slowly drifts toward zombies.",
		mods = {
			{ flag = "driftCloud", speed = 30, range = 220 }
		}
	},
	{
		id = "P10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Gas Feed",
		short = "Gas Feed",
		text = "Lanterns in your cloud puff twice as fast.",
		mods = {
			{ flag = "gasFeed", rate = 2 }
		}
	},
	{
		id = "P11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Deadly Brew",
		short = "+12%",
		text = "Poison hurts much more.",
		mods = {
			{ stat = "poisonDps", mult = 1.12 }
		}
	},
	{
		id = "P12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Plague Cloud",
		short = "PLAGUE CLOUD",
		text = "Toxic clouds are 50% bigger and last 4s longer. Zombies that die inside leave a small cloud.",
		weak = "Costs 20% more",
		mods = {
			{ stat = "cloudRadius", mult = 1.5 },
			{ stat = "cloudTime", add = 4 },
			{ stat = "price", mult = 1.2 },
			{ flag = "plagueCloud", time = 1, share = 0.5 }
		}
	},
	{
		id = "L1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Bitter Oil",
		short = "+6%",
		text = "Poison hurts more.",
		mods = {
			{ stat = "poisonDps", mult = 1.06 }
		}
	},
	{
		id = "L2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Reach",
		short = "+8%",
		text = "Reaches farther.",
		mods = {
			{ stat = "range", mult = 1.08 }
		}
	},
	{
		id = "L3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Faster Puffs",
		short = "1.5s",
		text = "Puffs gas more often.",
		mods = {
			{ stat = "interval", mult = 0.75 },
			{ flag = "fasterPuffs" }
		}
	},
	{
		id = "L4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Iron Lantern",
		short = "+20%",
		text = "Lanterns are tougher.",
		mods = {
			{ stat = "hp", mult = 1.2 }
		}
	},
	{
		id = "L5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Bulk Oil",
		short = "-20%",
		text = "Extra lanterns cost less.",
		mods = {
			{ stat = "priceStep", mult = 0.8 }
		}
	},
	{
		id = "L6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Weakening Fog",
		short = "Weakening Fog",
		text = "Zombies near lanterns hit even softer.",
		mods = {
			{ flag = "weakeningFog", weaken = 0.35, boss = 0.15 }
		}
	},
	{
		id = "L7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Overflow",
		short = "x2 stacks",
		text = "Adds 2 stacks to big crowds.",
		mods = {
			{ flag = "overflow", count = 15, stacks = 2 }
		}
	},
	{
		id = "L8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Sturdy Glass",
		short = "-30%",
		text = "Takes less damage from poisoned zombies.",
		mods = {
			{ flag = "sturdyGlass", mult = 0.7 }
		}
	},
	{
		id = "L9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Twin Lantern",
		short = "Twin Lantern",
		text = "Puffs gas in two spots.",
		mods = {
			{ flag = "twinLantern", offset = 60 }
		}
	},
	{
		id = "L10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Burst Feed",
		short = "Burst Feed",
		text = "Plague Burst fills your lanterns' gas.",
		mods = {
			{ flag = "burstFeed", stacks = 3 }
		}
	},
	{
		id = "L11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Toxic Oil",
		short = "+12%",
		text = "Poison hurts much more.",
		mods = {
			{ stat = "poisonDps", mult = 1.12 }
		}
	},
	{
		id = "L12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Plague Lantern",
		short = "PLAGUE LANTERN",
		text = "A big lantern: 40% more range, puffs at least every 1.5s and adds 2 poison stacks each time.",
		mods = {
			{ stat = "range", mult = 1.4 },
			{ flag = "plagueLantern", stacks = 2, interval = 1.5 }
		}
	},
	{
		id = "B1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hot Pop",
		short = "+8%",
		text = "Bursts hit harder.",
		mods = {
			{ stat = "burstDamage", mult = 1.08 }
		}
	},
	{
		id = "B2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Call",
		short = "+6%",
		text = "Reaches farther.",
		mods = {
			{ stat = "radius", mult = 1.06 }
		}
	},
	{
		id = "B3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Bigger Pops",
		short = "+20",
		text = "Bigger bursts.",
		mods = {
			{ stat = "burstRadius", add = 20 },
			{ flag = "biggerPops" }
		}
	},
	{
		id = "B4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Plague",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "B5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "More Pops",
		short = "+10",
		text = "More zombies burst.",
		mods = {
			{ stat = "maxPops", add = 10 }
		}
	},
	{
		id = "B6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Gas Rings",
		short = "Gas Rings",
		text = "Each burst leaves a little cloud.",
		mods = {
			{ flag = "gasRings", time = 1.5, radius = 40 }
		}
	},
	{
		id = "B7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Plague Combo",
		short = "+20%",
		text = "Bursts hit harder on a combo.",
		mods = {
			{ flag = "plagueCombo", combo = 25, mult = 1.2 }
		}
	},
	{
		id = "B8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Quick Pop",
		short = "x2",
		text = "Bursts go off faster.",
		mods = {
			{ stat = "popGap", mult = 0.5 }
		}
	},
	{
		id = "B9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Infectious",
		short = "Infectious",
		text = "Poison spreads at full strength.",
		mods = {
			{ flag = "infectious" }
		}
	},
	{
		id = "B10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Primed",
		short = "Primed",
		text = "Zombies in your cloud burst at full power.",
		mods = {
			{ flag = "primed" }
		}
	},
	{
		id = "B11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Virulent",
		short = "+15%",
		text = "Bursts hit much harder.",
		mods = {
			{ stat = "burstDamage", mult = 1.15 }
		}
	},
	{
		id = "B12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Pandemic",
		short = "PANDEMIC",
		text = "Bursts are 30% bigger and 30% stronger, with up to 50% more of them rippling out one after another.",
		mods = {
			{ stat = "radius", mult = 1.3 },
			{ stat = "maxPops", mult = 1.5 },
			{ stat = "burstDamage", mult = 1.3 },
			{ flag = "pandemic", speed = 600 }
		}
	}
}

local nodes9 = {
	{
		id = "K1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Thick Walls",
		short = "+8%",
		text = "Bunkers are tougher.",
		mods = {
			{ stat = "hp", mult = 1.08 }
		}
	},
	{
		id = "K2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Cheap Concrete",
		short = "-15%",
		text = "Extra bunkers cost less.",
		mods = {
			{ stat = "priceStep", mult = 0.85 }
		}
	},
	{
		id = "K3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Big Drop",
		short = "x2",
		text = "Lands with a much bigger blast.",
		mods = {
			{ stat = "landDamage", mult = 2 },
			{ stat = "landRadius", mult = 1.3 },
			{ flag = "bigDrop" }
		}
	},
	{
		id = "K4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Warm Inside",
		short = "+2/s",
		text = "Heal faster inside.",
		mods = {
			{ modifier = 1, add = 2 }
		}
	},
	{
		id = "K5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Quick Drop",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "K6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Firing Ports",
		short = "+15%",
		text = "Shoot faster from inside.",
		mods = {
			{
				addModifier = { stat = "fireRate", mult = 0.15 }
			},
			{ flag = "firingPorts" }
		}
	},
	{
		id = "K7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Hold Out",
		short = "-30%",
		text = "Takes less damage when almost broken.",
		mods = {
			{ flag = "holdOut", below = 0.3, mult = 0.7 }
		}
	},
	{
		id = "K8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Full House",
		short = "+5%",
		text = "Stronger with more people inside.",
		mods = {
			{ flag = "fullHouse", per = 0.05 }
		}
	},
	{
		id = "K9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Escape Hatch",
		short = "Escape Hatch",
		text = "A safe exit when it breaks.",
		mods = {
			{ flag = "escapeHatch", grace = 2, radius = 160, pushTo = 260 }
		}
	},
	{
		id = "K10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Flame Vent",
		short = "Flame Vent",
		text = "While you're in a bunker, it blasts fire every 2s, as hot as your Flame Turret.",
		lines = { "Fire burst every 2s" },
		mods = {
			{ flag = "flameVent", every = 2, spray = 0.6 }
		}
	},
	{
		id = "K11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Reinforced",
		short = "+15%",
		text = "Bunkers are much tougher.",
		mods = {
			{ stat = "hp", mult = 1.15 }
		}
	},
	{
		id = "K12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Fortress Bunker",
		short = "FORTRESS BUNKER",
		text = "A huge fort with 60% more health. Inside, you deal 40% more damage and heal 10 health per second.",
		mods = {
			{ stat = "hp", mult = 1.6 },
			{ modifier = 2, add = 0.15 },
			{ modifier = 1, add = 4 },
			{ flag = "fortressBunker" }
		}
	},
	{
		id = "L1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hot Nozzle",
		short = "+5%",
		text = "Burns harder.",
		mods = {
			{ stat = "damage", mult = 1.05 }
		}
	},
	{
		id = "L2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Nozzle",
		short = "+8%",
		text = "Reaches farther.",
		mods = {
			{ stat = "range", mult = 1.08 }
		}
	},
	{
		id = "L3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Far Flame",
		short = "+15%",
		text = "Your fire reaches much farther.",
		mods = {
			{ stat = "range", mult = 1.15 }
		}
	},
	{
		id = "L4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Sticky Fuel",
		short = "+10%",
		text = "Burns hotter.",
		mods = {
			{ stat = "burnDps", mult = 1.1 }
		}
	},
	{
		id = "L5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Bulk Tanks",
		short = "-20%",
		text = "Extra turrets cost less.",
		mods = {
			{ stat = "priceStep", mult = 0.8 }
		}
	},
	{
		id = "L6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Long Burn",
		short = "3s",
		text = "Zombies burn longer.",
		mods = {
			{ stat = "burnTime", add = 1.5 }
		}
	},
	{
		id = "L7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Heat Up",
		short = "+20%",
		text = "Gets hotter the longer it fires.",
		mods = {
			{ flag = "heatUp", after = 3, mult = 1.2 }
		}
	},
	{
		id = "L8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Fire Wall",
		short = "-30%",
		text = "Takes less damage from burning zombies.",
		mods = {
			{ flag = "fireWall", mult = 0.7 }
		}
	},
	{
		id = "L9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Inferno",
		short = "Inferno",
		text = "Hotter, longer fire that hits harder.",
		mods = {
			{ stat = "damage", mult = 1.2 },
			{ stat = "range", mult = 1.2 },
			{ flag = "inferno" }
		}
	},
	{
		id = "L10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Fire Rounds",
		short = "Fire Rounds",
		text = "Drones near flame turrets set zombies on fire.",
		mods = {
			{ flag = "fireRounds", burnTime = 1.5 }
		}
	},
	{
		id = "L11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Blaze",
		short = "+10%",
		text = "Burns much harder.",
		mods = {
			{ stat = "damage", mult = 1.1 }
		}
	},
	{
		id = "L12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Dragon Turret",
		short = "DRAGON TURRET",
		text = "A dragon-head turret: flames reach 60% farther, hit 20% harder and burn 60% more.",
		mods = {
			{ stat = "range", mult = 1.6 },
			{ stat = "damage", mult = 1.2 },
			{ stat = "burnDps", mult = 1.6 },
			{ flag = "dragonTurret" }
		}
	},
	{
		id = "D1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Sharp Rounds",
		short = "+6%",
		text = "Drones hit harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "D2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Scan",
		short = "+8%",
		text = "Drones reach farther.",
		mods = {
			{ stat = "range", mult = 1.08 }
		}
	},
	{
		id = "D3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Twin Guns",
		short = "x2 shots",
		text = "Each drone fires two shots.",
		mods = {
			{ flag = "twinGuns", share = 0.55 }
		}
	},
	{
		id = "D4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Fast Guns",
		short = "+8%",
		text = "Drones shoot faster.",
		mods = {
			{ stat = "fireRate", mult = 1.08 }
		}
	},
	{
		id = "D5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Drones",
		short = "-50",
		text = "Extra drones cost less.",
		mods = {
			{ stat = "priceStep", add = -50 }
		}
	},
	{
		id = "D6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Homing Shots",
		short = "Homing Shots",
		text = "Drone shots curve to hit.",
		mods = {
			{ flag = "homingShots", range = 200, turn = 540 }
		}
	},
	{
		id = "D7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Combat Link",
		short = "+25%",
		text = "Drones shoot faster on a combo.",
		mods = {
			{ flag = "combatLink", combo = 25, rate = 1.25 }
		}
	},
	{
		id = "D8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Full Squad",
		short = "+10%",
		text = "Stronger with a full squad.",
		mods = {
			{ flag = "fullSquad", count = 4, mult = 1.1 }
		}
	},
	{
		id = "D9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Fifth Drone",
		short = "+1 drone",
		text = "One more drone.",
		mods = {
			{ stat = "maxCount", add = 1 }
		}
	},
	{
		id = "D10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Bunker Guard",
		short = "Bunker Guard",
		text = "Drones fire 30% faster while you're in a bunker.",
		lines = { "Drone fire rate +30%" },
		mods = {
			{ flag = "bunkerGuard", rate = 1.3 }
		}
	},
	{
		id = "D11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Rounds",
		short = "+10%",
		text = "Drones hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.1 }
		}
	},
	{
		id = "D12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Drone Swarm",
		short = "DRONE SWARM",
		text = "Fly 2 more drones, and extra drones cost half as much.",
		weak = "Each drone deals 85% damage",
		mods = {
			{ stat = "maxCount", add = 2 },
			{ stat = "priceStep", mult = 0.5 },
			{ stat = "damage", mult = 0.85 },
			{ flag = "droneSwarm" }
		}
	}
}

local nodes10 = {
	{
		id = "J1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hard Landing",
		short = "+6%",
		text = "Landings hit harder.",
		mods = {
			{ stat = "landDamage", mult = 1.06 }
		}
	},
	{
		id = "J2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Jump",
		short = "+10%",
		text = "Jump farther.",
		mods = {
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "J3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Shock Landing",
		short = "+30%",
		text = "A bigger landing blast.",
		mods = {
			{ stat = "landRadius", mult = 1.3 },
			{ flag = "shockLanding" }
		}
	},
	{
		id = "J4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Quick Air",
		short = "-15%",
		text = "Land sooner.",
		mods = {
			{ stat = "airTime", mult = 0.85 }
		}
	},
	{
		id = "J5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Fuel",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "J6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Double Jump",
		short = "Double Jump",
		text = "A free second jump right after landing.",
		mods = {
			{ flag = "doubleJump", window = 1.5, gap = 6 }
		}
	},
	{
		id = "J7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Combo Slam",
		short = "+15%",
		text = "Hits harder on a combo.",
		mods = {
			{ flag = "comboSlam", combo = 25, mult = 1.15 }
		}
	},
	{
		id = "J8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Soft Landing",
		short = "-40%",
		text = "Take less damage right after landing.",
		mods = {
			{ flag = "softLanding", time = 1, mult = 0.6 }
		}
	},
	{
		id = "J9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Meteor Drop",
		short = "Meteor Drop",
		text = "Long jumps hit much harder.",
		mods = {
			{ flag = "meteorDrop", share = 0.9, mult = 1.5 }
		}
	},
	{
		id = "J10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Mech Leap",
		short = "Mech Leap",
		text = "Jumping in the mech shakes the ground.",
		mods = {
			{ flag = "mechLeap", radius = 1.5, stomps = 3, gap = 0.25 }
		}
	},
	{
		id = "J11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Boots",
		short = "+12%",
		text = "Landings hit much harder.",
		mods = {
			{ stat = "landDamage", mult = 1.12 }
		}
	},
	{
		id = "J12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Titan Slam",
		short = "TITAN SLAM",
		text = "Jump Jet lands 50% wider and 60% harder, pushes zombies 30% farther, and you can jump again sooner.",
		mods = {
			{ stat = "landRadius", mult = 1.5 },
			{ stat = "landDamage", mult = 1.6 },
			{ stat = "landKnockback", mult = 1.3 },
			{ stat = "useInterval", mult = 0.78 },
			{ flag = "titanSlam" }
		}
	},
	{
		id = "R1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hot Warheads",
		short = "+5%",
		text = "Rockets hit harder.",
		mods = {
			{ stat = "damage", mult = 1.05 }
		}
	},
	{
		id = "R2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Lock",
		short = "+8%",
		text = "Targets a wider area.",
		mods = {
			{ stat = "radius", mult = 1.08 }
		}
	},
	{
		id = "R3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "More Rockets",
		short = "+2",
		text = "Fires more rockets.",
		mods = {
			{ stat = "rockets", add = 2 },
			{ stat = "damage", mult = 0.9 }
		}
	},
	{
		id = "R4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Big Boom",
		short = "+8%",
		text = "Bigger rocket blasts.",
		mods = {
			{ stat = "blastRadius", mult = 1.08 }
		}
	},
	{
		id = "R5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Rockets",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "R6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Seeker Heads",
		short = "Seeker Heads",
		text = "Rockets find a new target.",
		mods = {
			{ flag = "seekerHeads", range = 180 }
		}
	},
	{
		id = "R7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Boss Hunter",
		short = "+25%",
		text = "Hits bosses harder.",
		mods = {
			{ flag = "bossHunter", mult = 1.25 }
		}
	},
	{
		id = "R8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Combo Salvo",
		short = "+2",
		text = "More rockets on a combo.",
		mods = {
			{ flag = "comboSalvo", combo = 25, add = 2 }
		}
	},
	{
		id = "R9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Fast Rockets",
		short = "Fast Rockets",
		text = "Faster rockets.",
		mods = {
			{ stat = "speed", mult = 1.5 },
			{ stat = "launchGap", mult = 0.5 },
			{ flag = "fastRockets" }
		}
	},
	{
		id = "R10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Jump Salvo",
		short = "Jump Salvo",
		text = "More rockets right after a jump.",
		mods = {
			{ flag = "jumpSalvo", window = 1, add = 4 }
		}
	},
	{
		id = "R11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Warheads",
		short = "+10%",
		text = "Rockets hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.1 }
		}
	},
	{
		id = "R12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Rocket Barrage",
		short = "ROCKET BARRAGE",
		text = "Twice the rockets, fired from both shoulders at once. 40% more damage in total.",
		weak = "Each rocket deals 70% damage",
		mods = {
			{ stat = "rockets", mult = 2 },
			{ stat = "damage", mult = 0.7 },
			{ flag = "rocketBarrage" }
		}
	},
	{
		id = "M1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hot Barrels",
		short = "+5%",
		text = "Mech guns hit harder.",
		mods = {
			{ stat = "gunDamage", mult = 1.05 }
		}
	},
	{
		id = "M2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Hard Drop",
		short = "+15%",
		text = "The mech lands harder.",
		mods = {
			{ stat = "landDamage", mult = 1.15 },
			{ stat = "landRadius", mult = 1.15 }
		}
	},
	{
		id = "M3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Heavy Stomp",
		short = "x2",
		text = "Stomps hit much harder.",
		mods = {
			{ stat = "stompDamage", mult = 2 },
			{ stat = "stompRadius", mult = 1.3 },
			{ flag = "heavyStomp" }
		}
	},
	{
		id = "M4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Light Frame",
		short = "-10%",
		text = "The mech walks faster.",
		mods = {
			{ stat = "moveSpeed", add = 0.1 }
		}
	},
	{
		id = "M5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Mech",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "M6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Mech Charge",
		short = "Mech Charge",
		text = "The mech dashes farther and stomps when it stops.",
		mods = {
			{ flag = "mechCharge", dash = 1.1, mult = 2, radius = 1.4 }
		}
	},
	{
		id = "M7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Overdrive",
		short = "+30%",
		text = "Guns go wild near the end.",
		mods = {
			{ flag = "overdrive", time = 4, rate = 1.3 }
		}
	},
	{
		id = "M8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Big Exit",
		short = "x1.5",
		text = "A bigger blast when it leaves.",
		mods = {
			{ stat = "blastDamage", mult = 1.5 }
		}
	},
	{
		id = "M9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Gatling Spin",
		short = "Gatling Spin",
		text = "Faster guns that pierce more.",
		mods = {
			{ flag = "gatlingSpin", rate = 1.2, pierce = 1 }
		}
	},
	{
		id = "M10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Mech Rockets",
		short = "Mech Rockets",
		text = "Your Titan fires 2 rockets by itself every 3s. Rocket Swarm (E) still costs diamonds.",
		lines = { "2 free rockets every 3s" },
		mods = {
			{ flag = "mechRockets", every = 3, count = 2 }
		}
	},
	{
		id = "M11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Rounds",
		short = "+10%",
		text = "Mech guns hit much harder.",
		mods = {
			{ stat = "gunDamage", mult = 1.1 }
		}
	},
	{
		id = "M12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Mega Mech",
		short = "MEGA MECH",
		text = "A heavier mech: 25% more gun damage that pierces 2 zombies, 25% more mech health, bigger stomps and a 2× exit blast 50% wider.",
		mods = {
			{ stat = "gunDamage", mult = 1.25 },
			{ stat = "hpShare", mult = 1.25 },
			{ stat = "blastDamage", mult = 2 },
			{ stat = "blastRadius", mult = 1.5 },
			{
				flag = "megaMech",
				pierce = 2,
				stompEvery = 0.15,
				stomp = 1.5,
				pushTo = 380
			}
		}
	}
}

local nodes11 = {
	{
		id = "G1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Sharp Claws",
		short = "+6%",
		text = "Ghouls hit harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "G2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Call",
		short = "+10%",
		text = "Raise from farther away.",
		mods = {
			{ stat = "radius", mult = 1.1 }
		}
	},
	{
		id = "G3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Bigger Grave",
		short = "+2",
		text = "Raise more ghouls at once.",
		mods = {
			{ stat = "count", add = 2 }
		}
	},
	{
		id = "G4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Long Unlife",
		short = "+3s",
		text = "Ghouls last longer.",
		mods = {
			{ stat = "duration", add = 3 }
		}
	},
	{
		id = "G5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Bones",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "G6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Pack Frenzy",
		short = "Pack Frenzy",
		text = "A big pack attacks faster.",
		mods = {
			{ flag = "packFrenzy", count = 8, interval = 0.45 }
		}
	},
	{
		id = "G7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Fresh Graves",
		short = "+3s",
		text = "Bodies stay longer to raise.",
		mods = {
			{ stat = "corpseTime", add = 3 }
		}
	},
	{
		id = "G8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Swift Dead",
		short = "+15%",
		text = "Ghouls run faster.",
		mods = {
			{ stat = "speed", mult = 1.15 }
		}
	},
	{
		id = "G9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Bone Burst",
		short = "Bone Burst",
		text = "Ghouls burst when they fade or get replaced.",
		mods = {
			{ flag = "boneBurst", radius = 60, mult = 2 }
		}
	},
	{
		id = "G10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Marching Dead",
		short = "Marching Dead",
		text = "Ghouls charge after Mind Control.",
		mods = {
			{ flag = "marchingDead", time = 4, speed = 1.3, mult = 1.25 }
		}
	},
	{
		id = "G11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Strong Claws",
		short = "+12%",
		text = "Ghouls hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.12 }
		}
	},
	{
		id = "G12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Grave Lords",
		short = "GRAVE LORDS",
		text = "Ghouls hit 50% harder, Raise Dead reaches 50% farther, and every claw also sweeps nearby zombies (40% damage).",
		mods = {
			{ stat = "damage", mult = 1.5 },
			{ stat = "radius", mult = 1.5 },
			{ flag = "graveLords", sweep = 40, share = 0.4, size = 1 }
		}
	},
	{
		id = "A1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Thick Hide",
		short = "+8%",
		text = "Tougher brutes.",
		mods = {
			{ stat = "hp", mult = 1.08 }
		}
	},
	{
		id = "A2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Heavy Fist",
		short = "+6%",
		text = "Smashes hit harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "A3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Ground Pound",
		short = "+30%",
		text = "Bigger smashes.",
		mods = {
			{ stat = "smashRadius", mult = 1.3 },
			{ flag = "groundPound" }
		}
	},
	{
		id = "A4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Quick Smash",
		short = "-10%",
		text = "Smashes more often.",
		mods = {
			{ stat = "interval", mult = 0.9 }
		}
	},
	{
		id = "A5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Flesh",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 },
			{ stat = "priceStep", mult = 0.9 },
			{ stat = "maxPrice", mult = 0.9 }
		}
	},
	{
		id = "A6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Loud Roar",
		short = "+80",
		text = "Pulls zombies from farther away.",
		mods = {
			{ stat = "tauntRadius", add = 80 },
			{ flag = "loudRoar", every = 4 }
		}
	},
	{
		id = "A7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Iron Gut",
		short = "-10%",
		text = "Takes less damage.",
		mods = {
			{ flag = "ironGut", mult = 0.9 }
		}
	},
	{
		id = "A8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Stitch Up",
		short = "Stitch Up",
		text = "Heals itself on kills.",
		mods = {
			{ flag = "stitchUp", share = 0.02, cap = 0.04 }
		}
	},
	{
		id = "A9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Bone Armor",
		short = "Bone Armor",
		text = "Tougher when hurt.",
		mods = {
			{ flag = "boneArmor", below = 0.5, mult = 0.75 }
		}
	},
	{
		id = "A10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Ghoul Feast",
		short = "Ghoul Feast",
		text = "Smashed zombies rise as ghouls.",
		mods = {
			{ flag = "ghoulFeast", gap = 3 }
		}
	},
	{
		id = "A11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Brutal Smash",
		short = "+12%",
		text = "Smashes hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.12 }
		}
	},
	{
		id = "A12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Behemoth",
		short = "BEHEMOTH",
		text = "A giant Abomination: 60% more health, 50% harder smashes, 30% wider.",
		mods = {
			{ stat = "hp", mult = 1.6 },
			{ stat = "damage", mult = 1.5 },
			{ stat = "smashRadius", mult = 1.3 },
			{ flag = "behemoth", size = 1.15 }
		}
	},
	{
		id = "W1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Sharp Mind",
		short = "+6%",
		text = "Pulses hit harder.",
		mods = {
			{ stat = "burstDamage", mult = 1.06, label = "Pulse damage" }
		}
	},
	{
		id = "W2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Far Reach",
		short = "+10%",
		text = "Reach farther.",
		mods = {
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "W3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Crowd Control",
		short = "+2",
		text = "Control more zombies.",
		mods = {
			{ stat = "wraiths", add = 2 }
		}
	},
	{
		id = "W4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Big Pulse",
		short = "+8%",
		text = "Bigger pulse.",
		mods = {
			{ stat = "burstRadius", mult = 1.08, label = "Pulse size" }
		}
	},
	{
		id = "W5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Tricks",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "W6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Long Trance",
		short = "+1s",
		text = "Controlled zombies stay on your side 1 second longer.",
		mods = {
			{ stat = "charmTime", add = 1 }
		}
	},
	{
		id = "W7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Boss Headache",
		short = "+25%",
		text = "Hits bosses harder.",
		mods = {
			{ flag = "bossHaunt", mult = 1.25 }
		}
	},
	{
		id = "W8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Quick Claws",
		short = "+25%",
		text = "Controlled zombies attack faster.",
		mods = {
			{ stat = "clawGap", mult = 0.8 }
		}
	},
	{
		id = "W9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Mind Hop",
		short = "Mind Hop",
		text = "When control ends, it can jump to another zombie.",
		mods = {
			{ flag = "charmJump", share = 0.3, range = 120 }
		}
	},
	{
		id = "W10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Brute Control",
		short = "Brute Control",
		text = "Controlled big zombies smash up to 4 zombies at once.",
		mods = {
			{ flag = "bruteSmash", radius = 60, count = 4 }
		}
	},
	{
		id = "W11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Mind Crush",
		short = "+12%",
		text = "Pulses hit much harder.",
		mods = {
			{ stat = "burstDamage", mult = 1.12, label = "Pulse damage" }
		}
	},
	{
		id = "W12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Mind Chain",
		short = "MIND CHAIN",
		text = "When a controlled zombie falls or breaks free, 2 nearby join you.",
		mods = {
			{
				flag = "mindChain",
				count = 2,
				hopCount = 3,
				radius = 70,
				timeShare = 0.5,
				rate = 12,
				burst = 18
			}
		}
	}
}

local nodes12 = {
	{
		id = "S1",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Sharp Stars",
		short = "+6%",
		text = "Stars hit harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "S2",
		branch = "Q",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Spin",
		short = "+10%",
		text = "A wider spin.",
		mods = {
			{ stat = "spinRadius", mult = 1.1 }
		}
	},
	{
		id = "S3",
		branch = "Q",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Extra Bounce",
		short = "+1",
		text = "Stars bounce one more time.",
		mods = {
			{ stat = "bounces", add = 1 },
			{ stat = "falloff", add = 0.03 }
		}
	},
	{
		id = "S4",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Fast Throw",
		short = "+15%",
		text = "Stars fly faster and farther.",
		mods = {
			{ stat = "speed", mult = 1.15 },
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "S5",
		branch = "Q",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Stars",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "S6",
		branch = "Q",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Long Spin",
		short = "+0.4s",
		text = "Stars spin longer around you.",
		mods = {
			{ stat = "spinTime", add = 0.4 },
			{ stat = "spinDamage", mult = 1.3 }
		}
	},
	{
		id = "S7",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Boss Cutter",
		short = "+25%",
		text = "Hits bosses harder.",
		mods = {
			{ flag = "bossCutter", mult = 1.25 }
		}
	},
	{
		id = "S8",
		branch = "Q",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Combo Stars",
		short = "+2",
		text = "More stars on a combo.",
		mods = {
			{ flag = "comboStars", combo = 25, add = 2 }
		}
	},
	{
		id = "S9",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Big Stars",
		short = "Big Stars",
		text = "Bigger stars.",
		mods = {
			{ stat = "bulletRadius", mult = 1.4 },
			{ stat = "knockback", mult = 1.3 },
			{ flag = "bigStars" }
		}
	},
	{
		id = "S10",
		branch = "Q",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "R",
		name = "Finishing Stars",
		short = "Finishing Stars",
		text = "Throws free stars after Thousand Cuts.",
		mods = {
			{ flag = "finishingStars", share = 0.5 }
		}
	},
	{
		id = "S11",
		branch = "Q",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Stars",
		short = "+12%",
		text = "Stars hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.12 }
		}
	},
	{
		id = "S12",
		branch = "Q",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Star Tempest",
		short = "STAR TEMPEST",
		text = "50% more stars that bounce once more and spin out wide for 2 turns (up to 18 stars).",
		mods = {
			{ stat = "stars", mult = 1.5 },
			{ stat = "bounces", add = 1 },
			{ flag = "starTempest", grow = 1.8, turns = 2, max = 18 }
		}
	},
	{
		id = "X1",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Long Blink",
		short = "+10%",
		text = "Blink farther.",
		mods = {
			{ stat = "range", mult = 1.1 }
		}
	},
	{
		id = "X2",
		branch = "E",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Thick Log",
		short = "+0.5s",
		text = "The decoy holds them longer.",
		mods = {
			{ stat = "tauntTime", add = 0.5 }
		}
	},
	{
		id = "X3",
		branch = "E",
		row = 2,
		cost = 2,
		kind = "big",
		name = "Big Smoke",
		short = "+30%",
		text = "A bigger smoke blast.",
		mods = {
			{ stat = "blastRadius", mult = 1.3 },
			{ stat = "blastDamage", mult = 1.2 },
			{ flag = "bigSmoke" }
		}
	},
	{
		id = "X4",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Quick Swap",
		short = "-1s",
		text = "Ready again sooner.",
		mods = {
			{ stat = "cooldown", add = -1 }
		}
	},
	{
		id = "X5",
		branch = "E",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Swap",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "X6",
		branch = "E",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Shadow Step",
		short = "+25%",
		text = "Move faster while hidden.",
		mods = {
			{ flag = "shadowStep", speed = 0.25 }
		}
	},
	{
		id = "X7",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Ambush",
		short = "+25%",
		text = "Hit harder right after hiding.",
		mods = {
			{ flag = "ambush", time = 2, mult = 0.25 }
		}
	},
	{
		id = "X8",
		branch = "E",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Sticky Log",
		short = "+15%",
		text = "The decoy pulls from farther away.",
		mods = {
			{ stat = "tauntRadius", mult = 1.15 }
		}
	},
	{
		id = "X9",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Twin Logs",
		short = "Twin Logs",
		text = "Leave two decoys.",
		mods = {
			{ flag = "twinLogs", offset = 80, share = 0.6 }
		}
	},
	{
		id = "X10",
		branch = "E",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "Q",
		name = "Star Log",
		short = "Star Log",
		text = "The decoy bursts into stars.",
		mods = {
			{ flag = "starLog", count = 4 }
		}
	},
	{
		id = "X11",
		branch = "E",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Smoke",
		short = "+12%",
		text = "The blast hits much harder.",
		mods = {
			{ stat = "blastDamage", mult = 1.12 }
		}
	},
	{
		id = "X12",
		branch = "E",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Shadow Swap",
		short = "SHADOW SWAP",
		text = "Use Decoy again within 3s to swap back to your log and blow it up for 1.5× damage.",
		mods = {
			{ flag = "shadowSwap", window = 3, mult = 1.5 }
		}
	},
	{
		id = "C1",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Keen Blade",
		short = "+6%",
		text = "Cuts hit harder.",
		mods = {
			{ stat = "damage", mult = 1.06 }
		}
	},
	{
		id = "C2",
		branch = "R",
		row = 1,
		cost = 1,
		kind = "small",
		name = "Wide Reach",
		short = "+8%",
		text = "Reach farther.",
		mods = {
			{ stat = "radius", mult = 1.08 }
		}
	},
	{
		id = "C3",
		branch = "R",
		row = 2,
		cost = 2,
		kind = "big",
		name = "More Cuts",
		short = "+3",
		text = "Cut 3 more zombies.",
		mods = {
			{ stat = "targets", add = 3 }
		}
	},
	{
		id = "C4",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Deep Splash",
		short = "+10%",
		text = "Bigger cut bursts.",
		mods = {
			{ stat = "splashRadius", mult = 1.1 }
		}
	},
	{
		id = "C5",
		branch = "R",
		row = 3,
		cost = 1,
		kind = "small",
		name = "Cheap Cuts",
		short = "-10%",
		text = "Costs less.",
		mods = {
			{ stat = "price", mult = 0.9 }
		}
	},
	{
		id = "C6",
		branch = "R",
		row = 4,
		cost = 2,
		kind = "big",
		name = "Clone Army",
		short = "+2",
		text = "Two more shadow clones.",
		mods = {
			{ stat = "cloneTargets", add = 4 },
			{ flag = "cloneArmy", clones = 6 }
		}
	},
	{
		id = "C7",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Boss Slayer",
		short = "+30%",
		text = "Hits bosses harder.",
		mods = {
			{ flag = "bossSlayer", mult = 1.3 }
		}
	},
	{
		id = "C8",
		branch = "R",
		row = 5,
		cost = 1,
		kind = "small",
		name = "Combo Blade",
		short = "+2",
		text = "More cuts on a combo.",
		mods = {
			{ flag = "comboBlade", combo = 25, add = 2 }
		}
	},
	{
		id = "C9",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "big",
		name = "Execution",
		short = "Execution",
		text = "Finish off hurt zombies.",
		mods = {
			{ flag = "execution", below = 0.25 }
		}
	},
	{
		id = "C10",
		branch = "R",
		row = 6,
		cost = 2,
		kind = "synergy",
		partner = "E",
		name = "Swap Strike",
		short = "Swap Strike",
		text = "Hits harder from hiding.",
		mods = {
			{ flag = "swapStrike", mult = 1.3 }
		}
	},
	{
		id = "C11",
		branch = "R",
		row = 7,
		cost = 1,
		kind = "small",
		name = "Heavy Blade",
		short = "+12%",
		text = "Cuts hit much harder.",
		mods = {
			{ stat = "damage", mult = 1.12 }
		}
	},
	{
		id = "C12",
		branch = "R",
		row = 8,
		cost = 5,
		kind = "keystone",
		name = "Shadow Dance",
		short = "SHADOW DANCE",
		text = "Thousand Cuts hits 60% more zombies, and each cut splashes 50% wider.",
		mods = {
			{ stat = "targets", mult = 1.6 },
			{ stat = "cloneTargets", mult = 1.6 },
			{ stat = "splashRadius", mult = 1.5 },
			{ flag = "shadowDance" }
		}
	}
}

for _, v6 in nodes2 do
	v6.weak = v5[v6.id] or v6.weak
end

Mastery.trees = {
	Survivor = {
		class = "Survivor",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "FORTRESS", E = "BOOM", R = "GUNNER" },
		branchNames = { Q = "Fortress", E = "Boom", R = "Gunner" },
		gear = { Q = "Barricade", E = "Landmine", R = "AutoTurret" },
		nodes = {
			{
				id = "G1",
				branch = "R",
				row = 1,
				cost = 1,
				kind = "small",
				name = "Oiled Gears",
				short = "+5%",
				text = "Turrets shoot faster.",
				mods = {
					{ stat = "fireRate", mult = 1.05 }
				}
			},
			{
				id = "G2",
				branch = "R",
				row = 1,
				cost = 1,
				kind = "small",
				name = "Long Barrel",
				short = "+8% range",
				text = "Turrets reach farther.",
				mods = {
					{ stat = "range", mult = 1.08 }
				}
			},
			{
				id = "G3",
				branch = "R",
				row = 2,
				cost = 2,
				kind = "big",
				name = "Twin Barrel",
				short = "Twin Barrel",
				text = "Two shots at once, each a bit weaker.",
				mods = {
					{ flag = "twin", share = 0.5 }
				}
			},
			{
				id = "G4",
				branch = "R",
				row = 3,
				cost = 1,
				kind = "small",
				name = "Hollow Points",
				short = "+5%",
				text = "Turret shots hit harder.",
				mods = {
					{ stat = "damage", mult = 1.05 }
				}
			},
			{
				id = "G5",
				branch = "R",
				row = 3,
				cost = 1,
				kind = "small",
				name = "Quick Deploy",
				short = "-20%",
				text = "Extra turrets cost less.",
				mods = {
					{ stat = "priceStep", mult = 0.8 }
				}
			},
			{
				id = "G6",
				branch = "R",
				row = 4,
				cost = 2,
				kind = "big",
				name = "Swivel Mount",
				short = "Swivel Mount",
				text = "Turrets turn faster and aim ahead of zombies.",
				mods = {
					{ flag = "swivel", turn = 2, firstShots = 3, bonus = 1.1 }
				}
			},
			{
				id = "G7",
				branch = "R",
				row = 5,
				cost = 1,
				kind = "small",
				name = "Golden Hour",
				short = "Golden",
				text = "Combo over 100: turrets turn gold and hit harder.",
				mods = {
					{ flag = "goldenCombo", combo = 100, mult = 1.2 }
				}
			},
			{
				id = "G8",
				branch = "R",
				row = 5,
				cost = 1,
				kind = "small",
				name = "Hold the Line",
				short = "Hold",
				text = "Hurt turrets shoot much faster.",
				mods = {
					{ flag = "lowHpRate", below = 0.3, mult = 1.3 }
				}
			},
			{
				id = "G9",
				branch = "R",
				row = 6,
				cost = 2,
				kind = "big",
				name = "Piercing Rounds",
				short = "Piercing",
				text = "Turret shots go through a zombie.",
				mods = {
					{ stat = "pierce", add = 1 },
					{ stat = "fireRate", mult = 0.7 },
					{ flag = "piercing" }
				}
			},
			{
				id = "G10",
				branch = "R",
				row = 6,
				cost = 2,
				kind = "synergy",
				partner = "Q",
				name = "Watchtower",
				short = "Watchtower",
				text = "Turrets next to a barricade shoot farther and take less damage.",
				mods = {
					{ flag = "watchtower", range = 1.2, taken = 0.8 }
				}
			},
			{
				id = "G11",
				branch = "R",
				row = 7,
				cost = 1,
				kind = "small",
				name = "Veteran",
				short = "Veteran",
				text = "Turrets get stronger with every 10 kills.",
				mods = {
					{
						flag = "veteran",
						every = 10,
						step = 0.02,
						max = 0.2,
						starEvery = 2
					}
				}
			},
			{
				id = "G12",
				branch = "R",
				row = 8,
				cost = 5,
				kind = "keystone",
				name = "Rotary Turret",
				short = "ROTARY TURRET",
				text = "Four spinning barrels: the longer it fires, the faster it shoots, up to 2× in 1 second.",
				weak = "Each shot deals 60% damage",
				mods = {
					{
						flag = "spinUp",
						time = 1,
						max = 2,
						cool = 1,
						damage = 0.6
					}
				}
			},
			{
				id = "B1",
				branch = "E",
				row = 1,
				cost = 1,
				kind = "small",
				name = "Bigger Boom",
				short = "+4%",
				text = "Bigger mine blasts.",
				mods = {
					{ stat = "blastRadius", mult = 1.04 }
				}
			},
			{
				id = "B2",
				branch = "E",
				row = 1,
				cost = 1,
				kind = "small",
				name = "Bulk Order",
				short = "-10%",
				text = "Mines cost less.",
				mods = {
					{ stat = "price", mult = 0.9 }
				}
			},
			{
				id = "B3",
				branch = "E",
				row = 2,
				cost = 2,
				kind = "big",
				name = "Bouncing Mine",
				short = "Bouncing Mine",
				text = "Mines jump up and blast a bigger area.",
				mods = {
					{ stat = "blastRadius", mult = 1.06 },
					{ flag = "bounce", boss = 0.8 }
				}
			},
			{
				id = "B4",
				branch = "E",
				row = 3,
				cost = 1,
				kind = "small",
				name = "Hot Powder",
				short = "+3%",
				text = "Mines hit harder.",
				mods = {
					{ stat = "damage", mult = 1.03 }
				}
			},
			{
				id = "B5",
				branch = "E",
				row = 3,
				cost = 1,
				kind = "small",
				name = "Quick Arm",
				short = "2x arm",
				text = "Mines are ready twice as fast.",
				mods = {
					{ stat = "armTime", mult = 0.5 }
				}
			},
			{
				id = "B6",
				branch = "E",
				row = 4,
				cost = 2,
				kind = "big",
				name = "Camouflage",
				short = "Camouflage",
				text = "Mines hide in the dirt and hit harder.",
				mods = {
					{ flag = "camo", damage = 1.04 }
				}
			},
			{
				id = "B7",
				branch = "E",
				row = 5,
				cost = 1,
				kind = "small",
				name = "Dash Drop",
				short = "Dash Drop",
				text = "Dashing drops a tiny mine behind you.",
				mods = {
					{ flag = "dashMine", gap = 3, damage = 0.4, radius = 0.7 }
				}
			},
			{
				id = "B8",
				branch = "E",
				row = 5,
				cost = 1,
				kind = "small",
				name = "Panic Button",
				short = "Panic!",
				text = "Low on health? 2 mines drop at your feet.",
				mods = {
					{ flag = "panicMines", below = 0.3, count = 2, gap = 20 }
				}
			},
			{
				id = "B9",
				branch = "E",
				row = 6,
				cost = 2,
				kind = "big",
				name = "Mega Mine",
				short = "Mega Mine",
				text = "Every 5th mine is a big gold mine.",
				mods = {
					{ flag = "megaEvery", every = 5, damage = 1.25, radius = 1.2 }
				}
			},
			{
				id = "B10",
				branch = "E",
				row = 6,
				cost = 2,
				kind = "synergy",
				partner = "R",
				name = "Tripwire",
				short = "Tripwire",
				text = "When a mine blows, nearby turrets shoot faster.",
				mods = {
					{ flag = "tripwire", radius = 300, rate = 1.2, time = 3 }
				}
			},
			{
				id = "B11",
				branch = "E",
				row = 7,
				cost = 1,
				kind = "small",
				name = "Stockpile",
				short = "+3%",
				text = "Mines hit much harder.",
				mods = {
					{ stat = "damage", mult = 1.03 }
				}
			},
			{
				id = "B12",
				branch = "E",
				row = 8,
				cost = 5,
				kind = "keystone",
				name = "Double Blast",
				short = "DOUBLE BLAST",
				text = "Every mine blows up a second time 0.6s later for 30% damage.",
				weak = "Mines cost 20% more",
				mods = {
					{ flag = "doubleBlast", delay = 0.6, damage = 0.3 },
					{ stat = "price", mult = 1.2 }
				}
			},
			{
				id = "F1",
				branch = "Q",
				row = 1,
				cost = 1,
				kind = "small",
				name = "Thick Planks",
				short = "+8% HP",
				text = "Barricades are tougher.",
				mods = {
					{ stat = "hp", mult = 1.08 }
				}
			},
			{
				id = "F2",
				branch = "Q",
				row = 1,
				cost = 1,
				kind = "small",
				name = "Quick Build",
				short = "-20%",
				text = "Extra barricades cost less.",
				mods = {
					{ stat = "priceStep", mult = 0.8 }
				}
			},
			{
				id = "F3",
				branch = "Q",
				row = 2,
				cost = 2,
				kind = "big",
				name = "Spikes",
				short = "Spikes",
				text = "Zombies that hit it get hurt back.",
				mods = {
					{ flag = "thorns", share = 0.25 },
					{ stat = "hp", mult = 0.9 }
				}
			},
			{
				id = "F4",
				branch = "Q",
				row = 3,
				cost = 1,
				kind = "small",
				name = "Recycle",
				short = "30% back",
				text = "Get diamonds back when one breaks.",
				mods = {
					{ flag = "recycle", share = 0.3 }
				}
			},
			{
				id = "F5",
				branch = "Q",
				row = 3,
				cost = 1,
				kind = "small",
				name = "Snap Together",
				short = "Snap",
				text = "Barricades side by side share the damage.",
				mods = {
					{ flag = "share", keep = 0.5 }
				}
			},
			{
				id = "F6",
				branch = "Q",
				row = 4,
				cost = 2,
				kind = "big",
				name = "Iron Plating",
				short = "Iron Plating",
				text = "Iron plates make barricades much tougher.",
				mods = {
					{ stat = "hp", mult = 1.3 },
					{ stat = "price", mult = 1.15 },
					{ flag = "iron" }
				}
			},
			{
				id = "F7",
				branch = "Q",
				row = 5,
				cost = 1,
				kind = "small",
				name = "Rebuild",
				short = "Rebuild",
				text = "Broken barricades stand back up once.",
				mods = {
					{ flag = "rebuild", delay = 5, hp = 0.4 }
				}
			},
			{
				id = "F8",
				branch = "Q",
				row = 5,
				cost = 1,
				kind = "small",
				name = "Hold Fast",
				short = "Hold Fast",
				text = "Big zombies hurt barricades less.",
				mods = {
					{ flag = "bigHitShield", mult = 0.8 }
				}
			},
			{
				id = "F9",
				branch = "Q",
				row = 6,
				cost = 2,
				kind = "big",
				name = "Wall of Fame",
				short = "Wall of Fame",
				text = "A barricade that holds 100 hits turns gold.",
				mods = {
					{ flag = "fame", hits = 100, mult = 1.3 }
				}
			},
			{
				id = "F10",
				branch = "Q",
				row = 6,
				cost = 2,
				kind = "synergy",
				partner = "E",
				name = "Mined Walls",
				short = "Mined Walls",
				text = "Broken barricades leave a mine.",
				mods = {
					{ flag = "minedWalls" }
				}
			},
			{
				id = "F11",
				branch = "Q",
				row = 7,
				cost = 1,
				kind = "small",
				name = "Fortify",
				short = "+15% HP",
				text = "Barricades are even tougher.",
				mods = {
					{ stat = "hp", mult = 1.15 }
				}
			},
			{
				id = "F12",
				branch = "Q",
				row = 8,
				cost = 5,
				kind = "keystone",
				name = "Thorn Wall",
				short = "THORN WALL",
				text = "Huge spikes: zombies that hit the wall take 60% of their hit back and flinch. Walls get 15% more health.",
				note = "Spikes only hurt zombies that hit it",
				mods = {
					{ flag = "thorns", share = 0.6 },
					{ flag = "flinch", delay = 0.2 },
					{ stat = "hp", mult = 1.15 }
				}
			}
		},
		auto = {
			"G1",
			"G2",
			"G3",
			"G4",
			"G5",
			"G6",
			"G7",
			"G8",
			"G9",
			"G11",
			"G12",
			"F1",
			"F2",
			"F3",
			"F4",
			"G10",
			"F5",
			"F6",
			"F7",
			"F8",
			"F9",
			"F11",
			"B1",
			"B2",
			"B3",
			"B4",
			"B5",
			"B6",
			"B7",
			"B8",
			"B9",
			"B10",
			"B11"
		}
	},
	Marksman = {
		class = "Marksman",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "LOCKON", E = "FOCUS", R = "RAIL" },
		branchNames = { Q = "Lockon", E = "Focus", R = "Rail" },
		gear = { Q = "MultiLock", E = "SteadyAim", R = "RailShot" },
		nodes = nodes3,
		auto = {
			"S1",
			"S2",
			"S3",
			"S4",
			"S5",
			"S6",
			"S7",
			"S8",
			"S9",
			"S11",
			"S12",
			"M1",
			"M2",
			"M3",
			"M4",
			"M5",
			"M6",
			"M7",
			"M8",
			"M9",
			"M10",
			"M11",
			"R1",
			"R2",
			"R3",
			"R4",
			"R5",
			"R6",
			"R7",
			"R8",
			"R9",
			"R10",
			"R11",
			"S10"
		}
	},
	Engineer = {
		class = "Engineer",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "STEEL", E = "TESLA", R = "OVERCLOCK" },
		branchNames = { Q = "Steel", E = "Tesla", R = "Overclock" },
		gear = { Q = "SteelBarricade", E = "TeslaCoil", R = "Overclock" },
		hpCap = 2.2,
		nodes = nodes4,
		auto = {
			"C1",
			"C2",
			"C3",
			"C4",
			"C5",
			"C6",
			"C7",
			"C8",
			"C9",
			"C11",
			"C12",
			"O1",
			"O2",
			"O3",
			"O4",
			"O5",
			"O6",
			"O7",
			"O8",
			"O9",
			"O11",
			"C10",
			"T1",
			"T2",
			"T3",
			"T4",
			"T5",
			"T6",
			"T7",
			"T8",
			"T9",
			"T10",
			"T11",
			"O10"
		}
	},
	Medic = {
		class = "Medic",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "PULSE", E = "STATION", R = "DEFIB" },
		branchNames = { Q = "Pulse", E = "Station", R = "Defib" },
		gear = { Q = "HealPulse", E = "MedStation", R = "Defibrillator" },
		nodes = nodes5,
		auto = {
			"D1",
			"D2",
			"D3",
			"D4",
			"D5",
			"D6",
			"D7",
			"D8",
			"D9",
			"D11",
			"D12",
			"H1",
			"H2",
			"H3",
			"H4",
			"H5",
			"H6",
			"H7",
			"H8",
			"H9",
			"H11",
			"D10",
			"St1",
			"St2",
			"St3",
			"St4",
			"St5",
			"St6",
			"St7",
			"St8",
			"St9",
			"St11",
			"H10",
			"St10"
		}
	},
	Demolitionist = {
		class = "Demolitionist",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "GRENADE", E = "TRAP", R = "FIRE" },
		branchNames = { Q = "Grenade", E = "Trap", R = "Fire" },
		gear = { Q = "ClusterGrenade", E = "ShockwaveBomb", R = "Molotov" },
		nodes = nodes6,
		auto = {
			"G1",
			"G2",
			"G3",
			"G4",
			"G5",
			"G6",
			"G7",
			"G8",
			"G9",
			"G11",
			"G12",
			"F1",
			"F2",
			"F3",
			"F4",
			"F5",
			"F6",
			"F7",
			"F8",
			"F9",
			"F11",
			"G10",
			"K1",
			"K2",
			"K3",
			"K4",
			"K5",
			"K6",
			"K7",
			"K8",
			"K9",
			"K11",
			"F10",
			"K10"
		}
	},
	Cryo = {
		class = "Cryo",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "FROST", E = "EMITTER", R = "ZERO" },
		branchNames = { Q = "Frost", E = "Emitter", R = "Zero" },
		gear = { Q = "FrostGrenade", E = "CryoEmitter", R = "AbsoluteZero" },
		nodes = nodes7,
		auto = {
			"E1",
			"E2",
			"E3",
			"E4",
			"E5",
			"E6",
			"E7",
			"E8",
			"E9",
			"E11",
			"E12",
			"F1",
			"F2",
			"F3",
			"F4",
			"F5",
			"F6",
			"F7",
			"F8",
			"F9",
			"F11",
			"F10",
			"Z1",
			"Z2",
			"Z3",
			"Z4",
			"Z5",
			"Z6",
			"Z7",
			"Z8",
			"Z9",
			"Z11",
			"E10",
			"Z10"
		}
	},
	Chemist = {
		class = "Chemist",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "FLASK", E = "LANTERN", R = "BURST" },
		branchNames = { Q = "Flask", E = "Lantern", R = "Burst" },
		gear = { Q = "ToxicFlask", E = "GasVent", R = "Outbreak" },
		nodes = nodes8,
		auto = {
			"B1",
			"B2",
			"B3",
			"B4",
			"B5",
			"B6",
			"B7",
			"B8",
			"B9",
			"B11",
			"B12",
			"P1",
			"P2",
			"P3",
			"P4",
			"P5",
			"P6",
			"P7",
			"P8",
			"P9",
			"P11",
			"B10",
			"L1",
			"L2",
			"L3",
			"L4",
			"L5",
			"L6",
			"L7",
			"L8",
			"L9",
			"L11",
			"P10",
			"L10"
		}
	},
	Sentinel = {
		class = "Sentinel",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "BUNKER", E = "FLAME", R = "DRONE" },
		branchNames = { Q = "Bunker", E = "Flame", R = "Drone" },
		gear = { Q = "Bunker", E = "FlameTurret", R = "Drone" },
		statCaps = {
			FlameTurret = { range = 2 }
		},
		nodes = nodes9,
		auto = {
			"D1",
			"D2",
			"D3",
			"D4",
			"D5",
			"D6",
			"D7",
			"D8",
			"D9",
			"D11",
			"D12",
			"L1",
			"L2",
			"L3",
			"L4",
			"L5",
			"L6",
			"L7",
			"L8",
			"L9",
			"L11",
			"L10",
			"K1",
			"K2",
			"K3",
			"K4",
			"K5",
			"K6",
			"K7",
			"K8",
			"K9",
			"K11",
			"D10",
			"K10"
		}
	},
	Titan = {
		class = "Titan",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "JUMP", E = "ROCKETS", R = "MECH" },
		branchNames = { Q = "Jump", E = "Rockets", R = "Mech" },
		gear = { Q = "JumpJet", E = "RocketSwarm", R = "TitanMech" },
		nodes = nodes10,
		auto = {
			"M1",
			"M2",
			"M3",
			"M4",
			"M5",
			"M6",
			"M7",
			"M8",
			"M9",
			"M11",
			"M12",
			"R1",
			"R2",
			"R3",
			"R4",
			"R5",
			"R6",
			"R7",
			"R8",
			"R9",
			"R11",
			"M10",
			"J1",
			"J2",
			"J3",
			"J4",
			"J5",
			"J6",
			"J7",
			"J8",
			"J9",
			"J11",
			"R10",
			"J10"
		}
	},
	Necromancer = {
		class = "Necromancer",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "RAISE", E = "ABOM", R = "MIND" },
		branchNames = { Q = "Raise", E = "Abom", R = "Mind" },
		gear = { Q = "RaiseDead", E = "Abomination", R = "DeathMarch" },
		nodes = nodes11,
		auto = {
			"W1",
			"W2",
			"W3",
			"W4",
			"W5",
			"W6",
			"W7",
			"W8",
			"W9",
			"W11",
			"W12",
			"A1",
			"A2",
			"A3",
			"A4",
			"A5",
			"A6",
			"A7",
			"A8",
			"A9",
			"A11",
			"W10",
			"G1",
			"G2",
			"G3",
			"G4",
			"G5",
			"G6",
			"G7",
			"G8",
			"G9",
			"G11",
			"A10",
			"G10"
		}
	},
	Ninja = {
		class = "Ninja",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "STARS", E = "SWAP", R = "CUTS" },
		branchNames = { Q = "Stars", E = "Swap", R = "Cuts" },
		gear = { Q = "ShurikenStorm", E = "Substitution", R = "ThousandCuts" },
		nodes = nodes12,
		auto = {
			"S1",
			"S2",
			"S3",
			"S4",
			"S5",
			"S6",
			"S7",
			"S8",
			"S9",
			"S11",
			"S12",
			"C1",
			"C2",
			"C3",
			"C4",
			"C5",
			"C6",
			"C7",
			"C8",
			"C9",
			"C11",
			"S10",
			"X1",
			"X2",
			"X3",
			"X4",
			"X5",
			"X6",
			"X7",
			"X8",
			"X9",
			"X11",
			"C10",
			"X10"
		}
	},
	Tidecaller = {
		class = "Tidecaller",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "TIDE", E = "KRAKEN", R = "MAELSTROM" },
		branchNames = { Q = "Tide", E = "Kraken", R = "Maelstrom" },
		gear = { Q = "TidalWave", E = "KrakenArm", R = "Maelstrom" },
		nodes = nodes2,
		auto = {
			"K1",
			"K2",
			"K3",
			"K4",
			"K5",
			"K6",
			"K7",
			"K8",
			"K9",
			"K11",
			"K12",
			"M1",
			"M2",
			"M3",
			"M4",
			"M5",
			"M6",
			"M7",
			"M8",
			"M9",
			"M11",
			"T1",
			"T2",
			"T3",
			"T4",
			"T5",
			"T6",
			"T7",
			"T8",
			"T9",
			"T11",
			"K10",
			"M10",
			"T10"
		}
	},
	Brawler = {
		class = "Brawler",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "COMBO", E = "WHIRL", R = "KI" },
		branchNames = { Q = "Combo", E = "Whirl", R = "Ki" },
		gear = { Q = "ComboStrike", E = "WhirlwindKick", R = "KiBlast" },
		nodes = {
			tideNode("BC1", "Q", 1, 1, "small", "Quick Hands", "+3%", "Punches hit harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.03 }
			}),
			tideNode("BC2", "Q", 1, 1, "small", "Long Reach", "+5%", "Punches reach farther.", { -- inferred equivalent call
				{ stat = "radius", mult = 1.05 }
			}),
			tideNode("BC3", "Q", 2, 2, "big", "Iron Knuckles", "+6%", "Punches hit much harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.06 }
			}),
			tideNode("BC4", "Q", 3, 1, "small", "Footwork", "+0.5s", "More time to keep the combo going.", { -- inferred equivalent call
				{ stat = "comboWindow", add = 0.5 }
			}),
			tideNode("BC5", "Q", 3, 1, "small", "Wide Hook", "Wide hook", "The hook sweeps a wider arc.", { -- inferred equivalent call
				{ flag = "wideHook", cone = 170 }
			}),
			tideNode("BC6", "Q", 4, 2, "big", "Big Launch", "Longer launch", "The tiger launches zombies longer.", { -- inferred equivalent call
				{ flag = "bigLaunch", time = 1.6 }
			}),
			tideNode("BC7", "Q", 5, 1, "small", "Heavy Jab", "More push", "Jab and hook push zombies farther.", { -- inferred equivalent call
				{ flag = "heavyJab", push = 15 }
			}),
			tideNode("BC8", "Q", 5, 1, "small", "Boss Breaker", "Boss +15%", "Punches hit bosses harder.", { -- inferred equivalent call
				{ flag = "bossBreaker", mult = 1.15 }
			}),
			tideNode("BC9", "Q", 6, 2, "big", "Tiger Power", "Tiger +8%", "The tiger hits harder.", { -- inferred equivalent call
				{ stat = "tigerDamage", mult = 1.08 }
			}),
			tideNode( -- inferred equivalent call
				"BC10",
				"Q",
				6,
				2,
				"synergy",
				"Combo Kick",
				"Kick sooner",
				"Landing the tiger makes your kick ready sooner.",
				{
					{ flag = "comboKick", cut = 0.5 }
				},
				"E"
			),
			tideNode("BC11", "Q", 7, 1, "small", "Light Steps", "Move +8%", "Move faster while your combo is going.", { -- inferred equivalent call
				{ flag = "lightSteps", speed = 0.08 }
			}),
			tideNode( -- inferred equivalent call
				"BC12",
				"Q",
				8,
				5,
				"keystone",
				"Tiger Charge",
				"TIGER CHARGE",
				"The tiger charges in a long line and launches everything it hits. Jab and hook deal 15% less.",
				{
					{ flag = "tigerCharge", length = 360, halfWidth = 50, weak = 0.85 }
				}
			),
			tideNode("BW1", "E", 1, 1, "small", "Strong Legs", "+4%", "Kicks hit harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.04 }
			}),
			tideNode("BW2", "E", 1, 1, "small", "Wide Spin", "+5%", "Kicks reach farther.", { -- inferred equivalent call
				{ stat = "radius", mult = 1.05 }
			}),
			tideNode("BW3", "E", 2, 2, "big", "Far Push", "Push +20%", "Kicks push zombies farther.", { -- inferred equivalent call
				{ stat = "pushTo", mult = 1.2 }
			}),
			tideNode("BW4", "E", 3, 1, "small", "Long Fall", "+0.2s", "Zombies stay down longer.", { -- inferred equivalent call
				{ stat = "down", add = 0.2 }
			}),
			tideNode("BW5", "E", 3, 1, "small", "Quick Spin", "-0.2s", "Kick again sooner.", { -- inferred equivalent call
				{ stat = "cooldown", add = -0.2 }
			}),
			tideNode("BW6", "E", 4, 2, "big", "Heavy Kick", "+8%", "Kicks hit much harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.08 }
			}),
			tideNode("BW7", "E", 5, 1, "small", "Cheap Kick", "-15%", "Kicks cost less.", { -- inferred equivalent call
				{ stat = "price", mult = 0.85 }
			}),
			tideNode( -- inferred equivalent call
				"BW8",
				"E",
				5,
				1,
				"small",
				"Big Ones Too",
				"Push big ones",
				"Big zombies get pushed as far as small ones.",
				{
					{ flag = "bigPush" }
				}
			),
			tideNode( -- inferred equivalent call
				"BW9",
				"E",
				6,
				2,
				"big",
				"Thick Guard",
				"Shield +5%",
				"Your kick shield is bigger and lasts longer.",
				{
					{ stat = "shieldShare", add = 0.05 },
					{ stat = "shieldTime", add = 0.5 }
				}
			),
			tideNode( -- inferred equivalent call
				"BW10",
				"E",
				6,
				2,
				"synergy",
				"Ki Kick",
				"Ki -50",
				"Knock down 3 zombies with a kick: your next Ki Blast costs 50 less.",
				{
					{ flag = "kiKick", downed = 3, time = 5, discount = 50 }
				},
				"R"
			),
			tideNode("BW11", "E", 7, 1, "small", "Boss Kick", "Boss x1.5", "Kicks hit bosses much harder.", { -- inferred equivalent call
				{ flag = "bossKick", mult = 1.5 }
			}),
			tideNode( -- inferred equivalent call
				"BW12",
				"E",
				8,
				5,
				"keystone",
				"Cyclone Kick",
				"CYCLONE KICK",
				"Spin for 1.5s while you walk, kicking 3 times. Cooldown 6s.",
				{
					{ stat = "cooldown", add = 2 },
					{
						flag = "cycloneKick",
						time = 1.5,
						hits = 3,
						gap = 0.5,
						share = 0.6,
						push = 0.35,
						speed = -0.3
					}
				}
			),
			tideNode("BK1", "R", 1, 1, "small", "Focus", "+3%", "The burst hits harder.", { -- inferred equivalent call
				{ stat = "burstDamage", mult = 1.03 }
			}),
			tideNode("BK2", "R", 1, 1, "small", "Bigger Ball", "Bigger", "A bigger ball that carries more zombies.", { -- inferred equivalent call
				{ stat = "ballRadius", add = 5 },
				{ stat = "carryMax", add = 3 }
			}),
			tideNode("BK3", "R", 2, 2, "big", "Big Burst", "+8%", "A wider burst.", { -- inferred equivalent call
				{ stat = "burstRadius", mult = 1.08 }
			}),
			tideNode("BK4", "R", 3, 1, "small", "Fast Ki", "+20%", "The ball flies faster.", { -- inferred equivalent call
				{ stat = "speed", mult = 1.2 }
			}),
			tideNode("BK5", "R", 3, 1, "small", "Hit Harder", "+6%", "The ball hits harder on the way.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.06 }
			}),
			tideNode("BK6", "R", 4, 2, "big", "Ki Echo", "Echo", "A small second pop where it burst.", { -- inferred equivalent call
				{ flag = "kiEcho", delay = 0.8, radius = 0.6, share = 0.25 }
			}),
			tideNode("BK7", "R", 5, 1, "small", "Long Down", "+0.4s", "Zombies stay down longer after the burst.", { -- inferred equivalent call
				{ stat = "down", add = 0.4 }
			}),
			tideNode("BK8", "R", 5, 1, "small", "Boss Ki", "Boss +15%", "Ki hits bosses harder.", { -- inferred equivalent call
				{ flag = "bossKi", mult = 1.15 }
			}),
			tideNode("BK9", "R", 6, 2, "big", "Heavy Carry", "Carry 18", "The ball carries more zombies.", { -- inferred equivalent call
				{ stat = "carryMax", add = 6 }
			}),
			tideNode( -- inferred equivalent call
				"BK10",
				"R",
				6,
				2,
				"synergy",
				"Charged Fists",
				"Fists +10%",
				"After a Ki Blast, your punches hit harder for 3s.",
				{
					{ flag = "chargedFists", time = 3, mult = 1.1 }
				},
				"Q"
			),
			tideNode("BK11", "R", 7, 1, "small", "Long Ki", "+20%", "The ball flies farther.", { -- inferred equivalent call
				{ stat = "range", mult = 1.2 }
			}),
			tideNode( -- inferred equivalent call
				"BK12",
				"R",
				8,
				5,
				"keystone",
				"Twin Ki",
				"TWIN KI",
				"Two balls fly side by side and burst together. Costs 500.",
				{
					{ stat = "price", add = 100 },
					{
						flag = "twinKi",
						spread = 80,
						middle = 32,
						burst = 1.1,
						radius = 1.1
					}
				}
			)
		},
		auto = {
			"BC1",
			"BC2",
			"BC3",
			"BC4",
			"BC5",
			"BC6",
			"BC7",
			"BC8",
			"BC9",
			"BC11",
			"BC12",
			"BW1",
			"BW2",
			"BW3",
			"BW4",
			"BW5",
			"BW6",
			"BW7",
			"BW8",
			"BW9",
			"BW11",
			"BK1",
			"BK2",
			"BK3",
			"BK4",
			"BK5",
			"BK6",
			"BK7",
			"BK8",
			"BK9",
			"BK11",
			"BC10",
			"BW10",
			"BK10"
		}
	},
	Mechanist = {
		class = "Mechanist",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "SPARK", E = "LASER", R = "SKY" },
		branchNames = { Q = "Spark", E = "Laser", R = "Sky" },
		gear = { Q = "SparkBot", E = "LaserTurret", R = "SkyMech" },
		nodes = {
			tideNode("MS1", "Q", 1, 1, "small", "Hot Wires", "+3%", "Spark bots zap harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.03 }
			}),
			tideNode("MS2", "Q", 1, 1, "small", "Wide Orbit", "+10%", "Spark bots circle wider.", { -- inferred equivalent call
				{ stat = "orbit", mult = 1.1 }
			}),
			tideNode("MS3", "Q", 2, 2, "big", "Overcharge", "+6%", "Spark bots zap much harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.06 }
			}),
			tideNode("MS4", "Q", 3, 1, "small", "Fast Spin", "Faster", "Spark bots circle faster.", { -- inferred equivalent call
				{ stat = "lap", mult = 0.875 }
			}),
			tideNode("MS5", "Q", 3, 1, "small", "Cheap Bots", "-20", "Each extra spark bot costs 20 less.", { -- inferred equivalent call
				{ stat = "priceStep", add = -20 }
			}),
			tideNode( -- inferred equivalent call
				"MS6",
				"Q",
				4,
				2,
				"big",
				"Extra Zap",
				"4 targets",
				"Each spark bot zaps up to 4 zombies at a time.",
				{
					{ stat = "maxHits", add = 1 }
				}
			),
			tideNode("MS7", "Q", 5, 1, "small", "Big Shove", "More push", "Spark bots push zombies farther.", { -- inferred equivalent call
				{ stat = "knockback", add = 20 }
			}),
			tideNode("MS8", "Q", 5, 1, "small", "Boss Zap", "Boss +15%", "Spark bots zap bosses harder.", { -- inferred equivalent call
				{ flag = "bossZap", mult = 1.15 }
			}),
			tideNode("MS9", "Q", 6, 2, "big", "Full Charge", "+8%", "With five spark bots out, they zap harder.", { -- inferred equivalent call
				{ flag = "fullCharge", mult = 1.08 }
			}),
			tideNode( -- inferred equivalent call
				"MS10",
				"Q",
				6,
				2,
				"synergy",
				"Charged Target",
				"Laser +10%",
				"Zombies zapped by your bots take more from your laser turrets for 1s.",
				{
					{ flag = "chargedTarget", mult = 1.1, time = 1 }
				},
				"E"
			),
			tideNode("MS11", "Q", 7, 1, "small", "Spark Step", "Move +6%", "Move faster with five spark bots out.", { -- inferred equivalent call
				{ flag = "sparkStep", speed = 1.06 }
			}),
			tideNode( -- inferred equivalent call
				"MS12",
				"Q",
				8,
				5,
				"keystone",
				"Spark Link",
				"SPARK LINK",
				"Your spark bots link up with red lightning that zaps every zombie crossing it. Bot hits deal 15% less.",
				{
					{
						flag = "sparkLink",
						share = 0.4,
						every = 0.35,
						maxHits = 4,
						width = 14,
						weak = 0.85
					}
				}
			),
			tideNode("ML1", "E", 1, 1, "small", "Hot Lens", "+3%", "Laser turrets burn harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.03 }
			}),
			tideNode("ML2", "E", 1, 1, "small", "Long Beam", "+5%", "Laser turrets reach farther.", { -- inferred equivalent call
				{ stat = "range", mult = 1.05 }
			}),
			tideNode("ML3", "E", 2, 2, "big", "Focus Lens", "+6%", "Laser turrets burn much harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.06 }
			}),
			tideNode("ML4", "E", 3, 1, "small", "Quick Heat", "Faster", "The beam reaches full power sooner.", { -- inferred equivalent call
				{ stat = "rampTime", mult = 0.8 }
			}),
			tideNode( -- inferred equivalent call
				"ML5",
				"E",
				3,
				1,
				"small",
				"Warm Start",
				"Start x0.2",
				"The beam starts stronger on a new target.",
				{
					{ stat = "rampStart", add = 0.1 }
				}
			),
			tideNode("ML6", "E", 4, 2, "big", "Tough Frame", "HP +25%", "Laser turrets are tougher.", { -- inferred equivalent call
				{ stat = "hp", mult = 1.25 }
			}),
			tideNode("ML7", "E", 5, 1, "small", "Cheap Turret", "-15", "Laser turrets cost 15 less.", { -- inferred equivalent call
				{ stat = "price", add = -15 }
			}),
			tideNode("ML8", "E", 5, 1, "small", "Boss Burn", "Boss +15%", "Laser turrets burn bosses harder.", { -- inferred equivalent call
				{ flag = "bossBurn", mult = 1.15 }
			}),
			tideNode("ML9", "E", 6, 2, "big", "Hot Core", "Max x1.65", "The beam grows even stronger at full power.", { -- inferred equivalent call
				{ stat = "rampMax", mult = 1.1 }
			}),
			tideNode( -- inferred equivalent call
				"ML10",
				"E",
				6,
				2,
				"synergy",
				"Target Lock",
				"Mech +10%",
				"Your Sky Mech shoots the zombies your turrets are burning first, and hits them harder.",
				{
					{ flag = "targetLock", mult = 1.1 }
				},
				"R"
			),
			tideNode("ML11", "E", 7, 1, "small", "Big Game", "Big +10%", "Laser turrets burn big zombies harder.", { -- inferred equivalent call
				{ flag = "bigGame", mult = 1.1 }
			}),
			tideNode( -- inferred equivalent call
				"ML12",
				"E",
				8,
				5,
				"keystone",
				"Bounce Beam",
				"BOUNCE BEAM",
				"The beam bounces once to a second zombie nearby. Turrets cost 220.",
				{
					{ stat = "price", add = 40 },
					{ flag = "bounceBeam", radius = 140, share = 0.6 }
				}
			),
			tideNode("MK1", "R", 1, 1, "small", "Hot Bolts", "+4%", "Mech bolts hit harder.", { -- inferred equivalent call
				{ stat = "boltDamage", mult = 1.04 }
			}),
			tideNode("MK2", "R", 1, 1, "small", "Wide Blast", "+5%", "Mech missiles blast wider.", { -- inferred equivalent call
				{ stat = "missileRadius", mult = 1.05 }
			}),
			tideNode( -- inferred equivalent call
				"MK3",
				"R",
				2,
				2,
				"big",
				"More Missiles",
				"10 per volley",
				"Each missile volley fires 10 missiles.",
				{
					{ stat = "missiles", add = 2 }
				}
			),
			tideNode("MK4", "R", 3, 1, "small", "Quick Volley", "Faster", "Missile volleys come faster.", { -- inferred equivalent call
				{ stat = "missileEvery", add = -0.2 }
			}),
			tideNode("MK5", "R", 3, 1, "small", "Long Hover", "+2s", "The Sky Mech stays 2s longer.", { -- inferred equivalent call
				{ stat = "duration", add = 2 }
			}),
			tideNode("MK6", "R", 4, 2, "big", "Big Boom", "+10%", "The self-destruct hits harder and wider.", { -- inferred equivalent call
				{ stat = "blastDamage", mult = 1.1 },
				{ stat = "blastRadius", mult = 1.1 }
			}),
			tideNode("MK7", "R", 5, 1, "small", "Cheap Mech", "-10%", "The Sky Mech costs less.", { -- inferred equivalent call
				{ stat = "price", mult = 0.9 }
			}),
			tideNode("MK8", "R", 5, 1, "small", "Boss Bolts", "Boss +15%", "Bolts and missiles hit bosses harder.", { -- inferred equivalent call
				{ flag = "bossBolts", mult = 1.15 }
			}),
			tideNode("MK9", "R", 6, 2, "big", "Rapid Bolts", "Faster", "The mech fires bolts faster.", { -- inferred equivalent call
				{ stat = "boltEvery", add = -0.01 }
			}),
			tideNode( -- inferred equivalent call
				"MK10",
				"R",
				6,
				2,
				"synergy",
				"Spark Drop",
				"Spark burst",
				"When the mech blows up, each spark bot zaps 4 zombies around it for triple damage.",
				{
					{ flag = "sparkDrop", radius = 100, maxHits = 4, mult = 3 }
				},
				"Q"
			),
			tideNode("MK11", "R", 7, 1, "small", "Quick Return", "-2s", "Call the Sky Mech again 2s sooner.", { -- inferred equivalent call
				{ stat = "readyGap", add = -2 }
			}),
			tideNode( -- inferred equivalent call
				"MK12",
				"R",
				8,
				5,
				"keystone",
				"Sky Overdrive",
				"SKY OVERDRIVE",
				"The Sky Mech stays 8s longer and is ready again 1.5s after it blows up.",
				{
					{ stat = "price", add = 200 },
					{ stat = "duration", add = 8 },
					{ flag = "overdrive", readyGap = 1.5 }
				},
				nil,
				"Costs 200 more"
			)
		},
		auto = {
			"MS1",
			"MS2",
			"MS3",
			"MS4",
			"MS5",
			"MS6",
			"MS7",
			"MS8",
			"MS9",
			"MS11",
			"MS12",
			"ML1",
			"ML2",
			"ML3",
			"ML4",
			"ML5",
			"ML6",
			"ML7",
			"ML8",
			"ML9",
			"ML11",
			"MK1",
			"MK2",
			"MK3",
			"MK4",
			"MK5",
			"MK6",
			"MK7",
			"MK8",
			"MK9",
			"MK11",
			"MS10",
			"ML10",
			"MK10"
		}
	},
	Frostbreaker = {
		class = "Frostbreaker",
		branchOrder = { "Q", "E", "R" },
		branches = { Q = "ORB", E = "WYRM", R = "GLACIER" },
		branchNames = { Q = "Orb", E = "Wyrm", R = "Glacier" },
		gear = { Q = "FrozenOrb", E = "FrostWyrm", R = "GlacierFall" },
		nodes = {
			tideNode("FO1", "Q", 1, 1, "small", "Sharp Shards", "+3%", "Frozen Orb hits harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.03 }
			}),
			tideNode("FO2", "Q", 1, 1, "small", "Long Flight", "+10%", "The orb flies farther.", { -- inferred equivalent call
				{ stat = "range", mult = 1.1 }
			}),
			tideNode("FO3", "Q", 2, 2, "big", "Ice Heart", "+6%", "Frozen Orb hits much harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.06 }
			}),
			tideNode("FO4", "Q", 3, 1, "small", "Thick Spray", "+1 shard", "The orb throws 4 shards at a time.", { -- inferred equivalent call
				{ stat = "shardsPerTick", add = 1 }
			}),
			tideNode("FO5", "Q", 3, 1, "small", "Cheap Orb", "-10%", "Frozen Orb costs less.", { -- inferred equivalent call
				{ stat = "price", mult = 0.9 }
			}),
			tideNode("FO6", "Q", 4, 2, "big", "Big Burst", "+6 shards", "The orb bursts into 18 shards.", { -- inferred equivalent call
				{ stat = "burstShards", add = 6 }
			}),
			tideNode( -- inferred equivalent call
				"FO7",
				"Q",
				5,
				1,
				"small",
				"Slow Drift",
				"Longer flight",
				"The orb drifts slower and sprays longer.",
				{
					{ stat = "speed", mult = 0.85 }
				}
			),
			tideNode("FO8", "Q", 5, 1, "small", "Boss Breaker", "Boss +15%", "Frozen Orb hits bosses harder.", { -- inferred equivalent call
				{ flag = "bossOrb", mult = 1.15 }
			}),
			tideNode("FO9", "Q", 6, 2, "big", "Heavy Shards", "+15%", "Orb shards hit much harder.", { -- inferred equivalent call
				{ stat = "shardScale", mult = 1.15 }
			}),
			tideNode("FO10", "Q", 6, 2, "big", "Wide Burst", "+20%", "The orb bursts over a wider area.", { -- inferred equivalent call
				{ stat = "burstRadius", mult = 1.2 }
			}),
			tideNode("FO11", "Q", 7, 1, "small", "Fast Spin", "Faster", "The orb sprays shards faster.", { -- inferred equivalent call
				{ stat = "shardGap", mult = 0.85 }
			}),
			tideNode( -- inferred equivalent call
				"FO12",
				"Q",
				8,
				5,
				"keystone",
				"Orb Cascade",
				"ORB CASCADE",
				"Partway out, the orb splits into 3 small orbs that spray shards too.",
				{
					{
						flag = "cascade",
						count = 3,
						spread = 25,
						at = 1 / 3,
						size = 0.6,
						share = 0.8
					}
				}
			),
			tideNode("FW1", "E", 1, 1, "small", "Cold Breath", "+4%", "The wyrm's breath hits harder.", { -- inferred equivalent call
				{ stat = "breathDamage", mult = 1.04 }
			}),
			tideNode("FW2", "E", 1, 1, "small", "Wide Wings", "+10%", "The wyrm's line reaches farther.", { -- inferred equivalent call
				{ stat = "length", mult = 1.1 }
			}),
			tideNode("FW3", "E", 2, 2, "big", "Frost Fang", "+8%", "The wyrm's breath hits much harder.", { -- inferred equivalent call
				{ stat = "breathDamage", mult = 1.08 }
			}),
			tideNode("FW4", "E", 3, 1, "small", "Thick Breath", "+15%", "The frost line is taller.", { -- inferred equivalent call
				{ stat = "half", mult = 1.15 }
			}),
			tideNode("FW5", "E", 3, 1, "small", "Cheap Wyrm", "-10%", "Frost Wyrm costs less.", { -- inferred equivalent call
				{ stat = "price", mult = 0.9 }
			}),
			tideNode("FW6", "E", 4, 2, "big", "Hard Ice", "+20%", "The ice line shatters harder.", { -- inferred equivalent call
				{ stat = "shatterDamage", mult = 1.2 }
			}),
			tideNode("FW7", "E", 5, 1, "small", "Long Freeze", "+0.3s", "The breath freezes zombies longer.", { -- inferred equivalent call
				{ stat = "freeze", add = 0.3 }
			}),
			tideNode("FW8", "E", 5, 1, "small", "Boss Chill", "Boss +15%", "The wyrm hits bosses harder.", { -- inferred equivalent call
				{ flag = "bossWyrm", mult = 1.15 }
			}),
			tideNode( -- inferred equivalent call
				"FW9",
				"E",
				6,
				2,
				"big",
				"Shard Line",
				"Shards",
				"When the ice line shatters, it throws 6 ice shards up and down.",
				{
					{ flag = "shardLine", shards = 6, share = 0.5, range = 160 }
				}
			),
			tideNode("FW10", "E", 6, 2, "big", "Wide Shatter", "+40%", "The ice line shatters over a taller area.", { -- inferred equivalent call
				{ stat = "shatterHalf", mult = 1.4 }
			}),
			tideNode("FW11", "E", 7, 1, "small", "Quick Call", "-0.5s", "Call the frost wyrm again 0.5s sooner.", { -- inferred equivalent call
				{ stat = "cooldown", add = -0.5 }
			}),
			tideNode( -- inferred equivalent call
				"FW12",
				"E",
				8,
				5,
				"keystone",
				"Double Pass",
				"DOUBLE PASS",
				"The wyrm turns and flies back on a second line, just above or below the first. Costs 60 more.",
				{
					{ stat = "price", add = 60 },
					{ flag = "doublePass", delay = 0.5, share = 0.7 }
				}
			),
			tideNode("IG1", "R", 1, 1, "small", "Dense Ice", "+4%", "The glacier lands harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.04 }
			}),
			tideNode("IG2", "R", 1, 1, "small", "Wide Fall", "+10%", "The glacier lands wider.", { -- inferred equivalent call
				{ stat = "radius", mult = 1.1 }
			}),
			tideNode("IG3", "R", 2, 2, "big", "Crushing Fall", "+8%", "The glacier lands much harder.", { -- inferred equivalent call
				{ stat = "damage", mult = 1.08 }
			}),
			tideNode("IG4", "R", 3, 1, "small", "More Shards", "+2", "The glacier breaks into 2 more shards.", { -- inferred equivalent call
				{ stat = "shards", add = 2 }
			}),
			tideNode("IG5", "R", 3, 1, "small", "Cheap Glacier", "-10%", "Glacier Fall costs less.", { -- inferred equivalent call
				{ stat = "price", mult = 0.9 }
			}),
			tideNode("IG6", "R", 4, 2, "big", "Sharp Shards", "+20%", "Glacier shards hit harder.", { -- inferred equivalent call
				{ stat = "shardDamage", mult = 1.2 }
			}),
			tideNode("IG7", "R", 5, 1, "small", "Deep Snow", "+1.5s", "The snowflake field lasts longer.", { -- inferred equivalent call
				{ stat = "fieldTime", add = 1.5 }
			}),
			tideNode("IG8", "R", 5, 1, "small", "Boss Smash", "Boss +20%", "The glacier hits bosses harder.", { -- inferred equivalent call
				{ flag = "bossGlacier", mult = 1.2 }
			}),
			tideNode( -- inferred equivalent call
				"IG9",
				"R",
				6,
				2,
				"big",
				"Second Impact",
				"Shatter",
				"The crystal bursts again 0.4s after it shatters.",
				{
					{ flag = "secondImpact", delay = 0.4, radius = 100, share = 0.5 }
				}
			),
			tideNode("IG10", "R", 6, 2, "big", "Wide Snow", "+20%", "The snowflake field is wider.", { -- inferred equivalent call
				{ stat = "fieldScale", mult = 1.2 }
			}),
			tideNode("IG11", "R", 7, 1, "small", "Fast Fall", "-0.1s", "Glacier Fall lands 0.1s faster.", { -- inferred equivalent call
				{ stat = "warn", add = -0.1, label = "Drop time" }
			}),
			tideNode( -- inferred equivalent call
				"IG12",
				"R",
				8,
				5,
				"keystone",
				"Avalanche",
				"AVALANCHE",
				"Drop three glaciers in a line toward your aim. Each deals 65%. Costs 120 more.",
				{
					{ stat = "price", add = 120 },
					{
						flag = "avalanche",
						count = 3,
						gap = 0.25,
						radius = 130,
						share = 0.65,
						spacing = 160
					}
				}
			)
		},
		auto = {
			"FO1",
			"FO2",
			"FO3",
			"FO4",
			"FO5",
			"FO6",
			"FO7",
			"FO8",
			"FO9",
			"FO10",
			"FO11",
			"FO12",
			"FW1",
			"FW2",
			"FW3",
			"FW4",
			"FW5",
			"FW6",
			"FW7",
			"FW8",
			"FW9",
			"FW10",
			"FW11",
			"IG1",
			"IG2",
			"IG3",
			"IG4",
			"IG5",
			"IG6",
			"IG7",
			"IG8",
			"IG9",
			"IG10",
			"IG11"
		}
	}
}

for _, tree in Mastery.trees do
	tree.byId = {}
	tree.branchOfGear = {}

	for k, v6 in tree.gear do
		tree.branchOfGear[v6] = k
	end

	for k, node in tree.nodes do
		node.index = k
		tree.byId[node.id] = node
	end
end

function Mastery.treeOf(p: string?)
	return p and Mastery.trees[p] or nil
end

function Mastery.spentOf(p, items)
	local result = {}
	local total = 0
	local count = 0

	for k in p.branches do
		result[k] = 0
	end

	for k in items do
		local v6 = p.byId[k]

		if not v6 then
			continue
		end

		local branch = v6.branch
		result[branch] += v6.cost
		total += v6.cost

		if v6.kind == "keystone" then
			count += 1
		end
	end

	return result, total, count
end

function Mastery.isRevealed(p, data, items, p2): boolean
	if data.row <= 1 or data.kind == "keystone" or p2[data.id] or items[data.id] then
		return true
	end

	for k in items do
		local v6 = p.byId[k]

		if v6 and v6.branch == data.branch and v6.row == data.row - 1 then
			return true
		end
	end

	return false
end

function Mastery.canLearn(p, p2, p3, data, p4: number, p5)
	local v6 = p5 or Mastery.rulesOf()

	if p2[data.id] then
		return false, "Learned", "Learned"
	end

	if not Mastery.isRevealed(p, data, p2, p3) then
		return false, "Learn a node in the row before it first", "Hidden"
	end

	local spent, v7, v8 = Mastery.spentOf(p, p2)
	local v9 = Mastery.rowGate[data.row]

	if spent[data.branch] < v9 then
		return false, string.format("Spend %d points in %s first", v9, p.branchNames[data.branch]), "Row"
	end

	if data.partner and spent[data.partner] < Mastery.synergyPartnerMin then
		return
			false,
			string.format("Needs %d points in %s too", Mastery.synergyPartnerMin, p.branchNames[data.partner]),
			"Partner"
	end

	if data.kind == "keystone" and v6.keystones <= v8 then
		return false, "Only one Keystone at a time", "Keystone"
	end

	local v10 = Mastery.pointsOf(p4) + v6.extraPoints - v7

	if not (v10 < data.cost) then
		return true
	end

	local v11 = v7 + data.cost - v6.extraPoints

	if Mastery.pointsOf(Mastery.maxLevel) < v11 then
		return false, "Not enough points", "Points"
	end

	return
		false,
		string.format("Reach Mastery Lv %d for %s", v11, data.cost - v10 == 1 and "another point" or "more points"),
		"Points"
end

function Mastery.revealsOf(p, p2)
	local v6 = p2.row + 1
	local nodes = {}

	for _, node in p.nodes do
		if node.branch == p2.branch and node.row == v6 and node.kind ~= "keystone" then
			table.insert(nodes, node)
		end
	end

	return nodes
end

function Mastery.picksValid(p, p2, p3: number)
	local _, v6, v7 = Mastery.spentOf(p, p2)
	return not (Mastery.pointsOf(p3) < v6 or Mastery.maxKeystones < v7) and Mastery.picksHold(p, p2)
end

function Mastery.picksHold(p, items)
	local spent = Mastery.spentOf(p, items)

	for k in items do
		local v6 = p.byId[k]

		if not v6 then
			return false, nil
		end

		local total = 0

		for k2 in items do
			local v7 = p.byId[k2]

			if v7 and v7.branch == v6.branch and v7.row < v6.row then
				total += v7.cost
			end
		end

		if total < Mastery.rowGate[v6.row] or v6.partner and spent[v6.partner] < Mastery.synergyPartnerMin then
			return false, v6
		end
	end

	return true, nil
end

function Mastery.canRemove(p, p2, p3)
	if not p2[p3.id] then
		return false, "Not learned"
	end

	local clone = table.clone(p2)
	clone[p3.id] = nil
	local picksHold, v6 = Mastery.picksHold(p, clone)

	if picksHold then
		return true, nil
	end

	local v7 = false

	if v6 then
		return false, (string.format("Remove %s first", v6.name))
	end

	return v7, "Can't remove this one"
end

function Mastery.autoPlan(data, p, p2, p3: number, p4)
	local v6 = p4 or Mastery.rulesOf()
	local clone = table.clone(p)
	local clone2 = table.clone(p2)
	local ids = {}
	local function take(p5) -- 2 equivalent calls inferred from this helper
		clone[p5.id] = true
		table.insert(ids, p5.id)

		for _, v7 in Mastery.revealsOf(data, p5) do
			clone2[v7.id] = true
		end
	end

	local v7 = false

	for _, v8 in data.auto do
		local v9 = data.byId[v8]
		local canLearn, _, v10 = Mastery.canLearn(data, clone, clone2, v9, p3, v6)

		if canLearn then
			take(v9) -- inferred equivalent call
		elseif v10 == "Points" then
			v7 = true
			break
		end
	end

	if v7 or not (v6.keystones > Mastery.maxKeystones) then
		return ids
	end

	local clone3 = table.clone(data.nodes)
	table.sort(clone3, function(a, b): boolean
		return a.row < b.row
	end)
	local flag = true

	while flag do
		flag = false

		for _, v8 in clone3 do
			if clone[v8.id] or not Mastery.canLearn(data, clone, clone2, v8, p3, v6) then
				continue
			end

			take(v8) -- inferred equivalent call
			flag = true
		end
	end

	return ids
end

local object = setmetatable({}, { __mode = "k" })

function Mastery.applyGear(data, p: string, p2: string?, p3)
	local tree = Mastery.treeOf(p2)

	if not (data and tree and p3) then
		return data
	end

	local v6 = tree.branchOfGear[p]

	if not v6 then
		return data
	end

	local ids = {}

	for _, node in tree.nodes do
		if node.branch == v6 and p3[node.id] then
			table.insert(ids, node.id)
		end
	end

	if #ids == 0 then
		return data
	end

	local joined = table.concat(ids, ",")
	local clones = object[data]

	if not clones then
		clones = {}
		object[data] = clones
	end

	if clones[joined] then
		return clones[joined]
	end

	local clone = table.clone(data)

	if data.modifiers then
		clone.modifiers = {}

		for k, modifier in data.modifiers do
			clone.modifiers[k] = table.clone(modifier)
		end
	end

	local v7 = tree.statCaps and tree.statCaps[p]
	local v8 = {}
	local modsByFlag = {}
	local v9 = 1

	for k in v7 or {} do
		v8[k] = clone[k]
	end

	for _, v10 in ids do
		for _, mod in tree.byId[v10].mods do
			if mod.flag then
				local v11 = modsByFlag[mod.flag]

				if not v11 or (mod.share or 0) > (v11.share or 0) then
					modsByFlag[mod.flag] = mod
				end
			elseif mod.addModifier then
				clone.modifiers = clone.modifiers or {}
				table.insert(clone.modifiers, table.clone(mod.addModifier))
			elseif mod.modifier then
				local v11 = clone.modifiers and clone.modifiers[mod.modifier]

				if v11 then
					local v12 = v11.mult == nil and "add" or "mult"

					if mod.mult then
						v11[v12] *= mod.mult
					else
						v11[v12] += mod.add
					end
				end
			elseif mod.stat == "hp" then
				v9 *= mod.mult
			elseif mod.stat == "fireRate" then
				clone.interval /= mod.mult
			elseif mod.mult then
				clone[mod.stat] = (clone[mod.stat] or 0) * mod.mult
			else
				clone[mod.stat] = (clone[mod.stat] or 0) + mod.add
			end
		end
	end

	for k, v10 in v7 or {} do
		if v8[k] and clone[k] then
			clone[k] = math.min(clone[k], v8[k] * v10)
		end
	end

	if (data.cooldown or 0) > 0 and clone.cooldown then
		clone.cooldown = math.max(clone.cooldown, data.useInterval or 0)
	end

	if (data.readyGap or 0) > 0 and clone.readyGap then
		clone.readyGap = math.max(clone.readyGap, data.useInterval or 0)
	end

	if clone.hp then
		local hpCap = tree.hpCap or Mastery.barricadeHpCap
		local treeHp = math.min(v9, hpCap)
		clone.treeHp = treeHp
		clone.treeHpCap = hpCap
		clone.hp *= treeHp
	end

	clone.price = math.max(1, (math.round(clone.price)))

	if clone.priceStep then
		clone.priceStep = math.round(clone.priceStep)
	end

	if clone.maxPrice then
		clone.maxPrice = math.round(clone.maxPrice)
	end

	clone.mastery = modsByFlag
	clones[joined] = clone
	return clone
end

local v6 = { price = true, priceStep = true }
local v7 = {
	damage = { "Damage" },
	price = { "Cost" },
	range = { "Range" },
	hp = { "Health" },
	radius = { "Area" },
	priceStep = { "Cost per extra" },
	blastRadius = { "Blast size" },
	duration = { "Duration", "s" },
	cooldown = { "Cooldown", "s" },
	warn = { "Wind-up", "s" },
	burstDamage = { "Burst damage" },
	speed = { "Speed" },
	fireRate = { "Fire rate" },
	burnDps = { "Burn damage" },
	landDamage = { "Landing damage" },
	blastDamage = { "Blast damage" },
	targets = { "Targets", "+" },
	healShare = { "Healing", "%" },
	poisonDps = { "Poison damage" },
	landRadius = { "Landing area" },
	knockback = { "Push" },
	pushTo = { "Push distance" },
	maxCount = { "Max count", "+" },
	freezeTime = { "Freeze time", "s" },
	frostDps = { "Frost damage" },
	burstRadius = { "Burst size" },
	launchGap = { "Shot delay", "s" },
	gunDamage = { "Gun damage" },
	slow = { "Slow", "%" },
	stunTime = { "Stun time", "s" },
	burnTime = { "Burn time", "s" },
	cloudRadius = { "Cloud size" },
	cloudTime = { "Cloud time", "s" },
	chains = { "Lightning jumps", "+" },
	width = { "Width" },
	interval = { "Attack delay", "s" },
	readyGap = { "Wait time", "s" },
	wraiths = { "Controlled", "+" },
	charmTime = { "Control time", "s" },
	clawGap = { "Attack delay", "s" },
	stars = { "Stars", "+" },
	bounces = { "Bounces", "+" },
	pierce = { "Pierce", "+" },
	rockets = { "Rockets", "+" },
	moveSpeed = { "Move speed", "%" },
	hpShare = { "Mech health", "%" },
	shards = { "Shards", "+" },
	length = { "Length" },
	grace = { "Shield time", "s" },
	tauntTime = { "Taunt time", "s" },
	slamDamage = { "Slam damage" },
	smashRadius = { "Smash area" },
	splashRadius = { "Splash size" }
}

Mastery.EFFECT_LABELS = v7

local function signed(p: number, p2: string)
	local v8 = math.round(p * 10) / 10

	if v8 == 0 then
		return nil
	end

	local v9

	if v8 == math.floor(v8) then
		v9 = tostring((math.floor((math.abs(v8)))))
	else
		v9 = tostring((math.abs(v8)))
	end

	return `{v8 > 0 and "+" or "-"}{v9}{p2}`
end

function Mastery.effectLines(p)
	local result = {}

	for _, v8 in p and p.mods or {} do
		local v9 = v8.stat and v7[v8.stat]
		local v10 = v9 and v8.label and { v8.label, v9[2] } or v9

		if not v10 or v8.flag then
			continue
		end

		local v11 = nil

		if typeof(v8.mult) == "number" then
			local v12 = math.round((v8.mult - 1) * 100 * 10) / 10

			if v12 ~= 0 then
				local v13

				if v12 == math.floor(v12) then
					v13 = tostring((math.floor((math.abs(v12)))))
				else
					v13 = tostring((math.abs(v12)))
				end

				v11 = `{v12 > 0 and "+" or "-"}{v13}%`
			end
		elseif typeof(v8.add) == "number" then
			local v12 = v10[2]

			if v12 == "%" then
				local v13 = math.round(v8.add * 100 * 10) / 10

				if v13 ~= 0 then
					local v14

					if v13 == math.floor(v13) then
						v14 = tostring((math.floor((math.abs(v13)))))
					else
						v14 = tostring((math.abs(v13)))
					end

					v11 = `{v13 > 0 and "+" or "-"}{v14}%`
				end
			elseif v12 == "s" then
				local v13 = math.round(v8.add * 10) / 10

				if v13 ~= 0 then
					local v14

					if v13 == math.floor(v13) then
						v14 = tostring((math.floor((math.abs(v13)))))
					else
						v14 = tostring((math.abs(v13)))
					end

					v11 = `{v13 > 0 and "+" or "-"}{v14}s`
				end
			elseif v12 == "+" or v6[v8.stat] then
				local v13 = math.round(v8.add * 10) / 10

				if v13 ~= 0 then
					local v14

					if v13 == math.floor(v13) then
						v14 = tostring((math.floor((math.abs(v13)))))
					else
						v14 = tostring((math.abs(v13)))
					end

					v11 = `{v13 > 0 and "+" or "-"}{v14}`
				end
			end
		end

		if v11 then
			table.insert(result, `{v10[1]} {v11}`)
		end
	end

	for _, v8 in p and p.lines or {} do
		table.insert(result, v8)
	end

	return result
end

function Mastery.classSummary(p: string, data, p2)
	local v8 = p2 or Mastery.rulesOf()
	local v9 = not data and 0 or data.xp
	local progress, xpInLevel, xpNext = Mastery.progress(v9)
	local tree = Mastery.treeOf(p)
	local v10 = not data and {} or data.picks
	local v11 = not data and {} or data.seen

	local learnable = false
	local spent

	if tree then
		local v12
		v12, spent = Mastery.spentOf(tree, v10)

		for _, node in tree.nodes do
			if Mastery.canLearn(tree, v10, v11, node, progress, v8) then
				learnable = true
				break
			end
		end
	else
		spent = 0
	end

	return {
		level = progress,
		xpInLevel = xpInLevel,
		xpNext = xpNext,
		points = math.max(0, Mastery.pointsOf(progress) + v8.extraPoints - spent),
		spent = spent,
		learnable = learnable
	}
end

function Mastery.campPerksAt(p: number)
	local campPerks = {}

	for _, campPerk in Mastery.campPerks do
		if campPerk.level <= p then
			table.insert(campPerks, campPerk)
		end
	end

	return campPerks
end

return Mastery