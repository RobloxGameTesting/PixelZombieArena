local Cards = {}
Cards.enabled = false
Cards.every = 5
Cards.limit = 12
Cards.firstLimit = 18
Cards.firstMatches = 3
Cards.legendaryExtra = 1
Cards.legendaryCap = 4
Cards.barHold = 2
Cards.tapGuard = 0.5
Cards.goTime = 1
Cards.readyTime = 1.4
Cards.size = 3
Cards.branchBoost = 2
Cards.bossShare = 0.5
Cards.skillHealGap = 1
Cards.rarityOrder = { "Common", "Rare", "Epic", "Legendary" }
Cards.rarities = {
	Common = { order = 1, color = Color3.fromRGB(200, 200, 200) },
	Rare = { order = 2, color = Color3.fromRGB(80, 160, 255) },
	Epic = { order = 3, color = Color3.fromRGB(190, 90, 255) },
	Legendary = { order = 4, color = Color3.fromRGB(255, 190, 40) },
	Combo = { order = 5, color = Color3.fromRGB(255, 110, 210) }
}

Cards.rarityLetters = {
	Common = "C",
	Rare = "R",
	Epic = "E",
	Legendary = "L",
	Combo = "X"
}

Cards.odds = {
	{
		from = 60,
		weights = { 35, 32, 22, 11 }
	},
	{
		from = 40,
		weights = { 45, 30, 18, 7 }
	},
	{
		from = 20,
		weights = { 55, 28, 13, 4 }
	},
	{
		from = 0,
		weights = { 65, 25, 8, 2 }
	}
}

Cards.bossOdds = {
	{
		from = 40,
		weights = { 0, 0, 70, 30 }
	},
	{
		from = 20,
		weights = { 0, 0, 80, 20 }
	},
	{
		from = 0,
		weights = { 0, 0, 85, 15 }
	}
}

Cards.branches = {
	Gun = { felt = true },
	Body = { felt = true },
	Skill = { felt = true },
	Fire = {},
	Blast = {},
	Bolt = {},
	Bounce = {},
	Gravity = {},
	Time = {}
}

Cards.caps = {
	fireRate = { max = 0.6 },
	gunRange = { max = 0.45 },
	moveSpeed = { max = 0.25 },
	damageTaken = { min = -0.4 },
	regenDelay = { min = -2 }
}

Cards.list = {
	{
		id = "SharpShots",
		rarity = "Common",
		branch = "Gun",
		max = 5,
		name = "Sharp Shots",
		text = "+10% gun damage",
		fallback = "pistol",
		modifiers = {
			{ stat = "damage", mult = 0.1 }
		}
	},
	{
		id = "QuickTrigger",
		rarity = "Common",
		branch = "Gun",
		max = 5,
		name = "Quick Trigger",
		text = "Shoot 8% faster",
		fallback = "minigun",
		modifiers = {
			{ stat = "fireRate", mult = 0.08 }
		}
	},
	{
		id = "LongShot",
		rarity = "Common",
		branch = "Gun",
		max = 3,
		name = "Long Shot",
		text = "+15% range",
		fallback = "sniperRifle",
		modifiers = {
			{ stat = "gunRange", mult = 0.15 }
		}
	},
	{
		id = "SkillPower",
		rarity = "Common",
		branch = "Skill",
		max = 5,
		name = "Skill Power",
		text = "+6% skill damage",
		fallback = "star",
		notFor = { Medic = true },
		modifiers = {
			{ stat = "skillDamage", mult = 0.06 }
		}
	},
	{
		id = "BigHeart",
		rarity = "Common",
		branch = "Body",
		max = 5,
		name = "Big Heart",
		text = "+10% max health",
		fallback = "health",
		modifiers = {
			{ stat = "maxHp", mult = 0.1 }
		}
	},
	{
		id = "QuickFeet",
		rarity = "Common",
		branch = "Body",
		max = 4,
		name = "Quick Feet",
		text = "Move 5% faster",
		fallback = "upgrade",
		modifiers = {
			{ stat = "moveSpeed", mult = 0.05 }
		}
	},
	{
		id = "FastHeal",
		rarity = "Common",
		branch = "Body",
		max = 3,
		name = "Fast Heal",
		text = "Heal sooner",
		fallback = "fxPlus",
		modifiers = {
			{ stat = "regenDelay", add = -0.5 },
			{ stat = "regenRate", mult = 0.25 }
		}
	},
	{
		id = "CrateMagnet",
		rarity = "Common",
		branch = "Body",
		max = 2,
		name = "Crate Magnet",
		text = "Grab crates from afar",
		fallback = "crate",
		modifiers = {
			{ stat = "pickupRange", add = 40 }
		}
	},
	{
		id = "BossHunter",
		rarity = "Rare",
		branch = "Gun",
		max = 3,
		name = "Boss Hunter",
		text = "+25% vs bosses",
		fallback = "skull",
		modifiers = {
			{ stat = "bossDamage", mult = 0.25 }
		}
	},
	{
		id = "Pierce",
		rarity = "Rare",
		branch = "Bounce",
		max = 2,
		name = "Pierce",
		text = "Bullets go through +1",
		fallback = "rifle",
		modifiers = {
			{ stat = "pierce", add = 1 }
		}
	},
	{
		id = "LuckyHit",
		rarity = "Rare",
		branch = "Gun",
		max = 3,
		name = "Lucky Hit",
		text = "10% double damage",
		fallback = "target",
		modifiers = {
			{ stat = "critChance", add = 0.1 }
		}
	},
	{
		id = "ToughSkin",
		rarity = "Rare",
		branch = "Body",
		max = 3,
		name = "Tough Skin",
		text = "Take 8% less damage",
		fallback = "shield",
		modifiers = {
			{ stat = "damageTaken", mult = -0.08 }
		}
	},
	{
		id = "SkillHeal",
		rarity = "Rare",
		branch = "Body",
		max = 2,
		name = "Skill Heal",
		text = "Skills heal you",
		fallback = "healPulse",
		modifiers = {
			{ stat = "skillHeal", add = 0.02 }
		}
	},
	{
		id = "SnackKills",
		rarity = "Rare",
		branch = "Body",
		max = 2,
		name = "Snack Kills",
		text = "Kills heal you",
		fallback = "fxPlus",
		effect = {
			heal = { 0.005, 0.01 },
			perSecond = { 0.03, 0.06 }
		}
	},
	{
		id = "FireDash",
		rarity = "Rare",
		branch = "Fire",
		max = 2,
		name = "Fire Dash",
		text = "Dash leaves fire",
		fallback = "fire",
		effect = {
			time = { 1.6, 2.4 },
			burnDps = 4,
			burnTime = 2,
			step = 30,
			radius = 30
		}
	},
	{
		id = "BurningRounds",
		rarity = "Rare",
		branch = "Fire",
		max = 3,
		name = "Burning Rounds",
		text = "Bullets can burn",
		fallback = "flareGun",
		effect = {
			chance = { 0.15, 0.3, 0.45 },
			burnDps = 3,
			burnTime = 3
		}
	},
	{
		id = "Popper",
		rarity = "Rare",
		branch = "Blast",
		max = 3,
		name = "Popper",
		text = "Kills can explode",
		fallback = "grenade",
		effect = {
			chance = { 0.1, 0.2, 0.3 },
			radius = 60,
			damage = 15
		}
	},
	{
		id = "StaticShots",
		rarity = "Rare",
		branch = "Bolt",
		max = 3,
		name = "Static Shots",
		text = "Lightning every 12 shots",
		fallback = "arcGun",
		effect = {
			every = { 12, 10, 8 },
			radius = 40,
			damage = 25
		}
	},
	{
		id = "Knockback",
		rarity = "Rare",
		branch = "Gun",
		max = 2,
		name = "Knockback",
		text = "Bullets push harder",
		fallback = "shotgun",
		modifiers = {
			{ stat = "knockback", mult = 0.6 }
		}
	},
	{
		id = "Ricochet",
		rarity = "Epic",
		branch = "Bounce",
		max = 2,
		name = "Ricochet",
		text = "Bullets bounce once",
		fallback = "sawBlade",
		effect = {
			bounces = { 1, 2 },
			range = 180,
			share = 0.6
		}
	},
	{
		id = "ExplosiveRounds",
		rarity = "Epic",
		branch = "Blast",
		max = 2,
		name = "Explosive Rounds",
		text = "Every 8th shot explodes",
		fallback = "grenadeShell",
		effect = {
			every = { 8, 6 },
			radius = 70,
			share = 1.5
		}
	},
	{
		id = "Pyromaniac",
		rarity = "Epic",
		branch = "Fire",
		max = 2,
		name = "Pyromaniac",
		text = "+30% vs burning",
		fallback = "flameTurret",
		modifiers = {
			{ stat = "burningDamage", mult = 0.3 }
		}
	},
	{
		id = "Overkill",
		rarity = "Epic",
		branch = "Bounce",
		max = 2,
		name = "Overkill",
		text = "Extra damage carries on",
		fallback = "railShot",
		effect = {
			carries = { 1, 2 },
			range = 120
		}
	},
	{
		id = "Adrenaline",
		rarity = "Epic",
		branch = "Body",
		max = 2,
		name = "Adrenaline",
		text = "Low health: shoot faster",
		fallback = "syringe",
		effect = {
			below = { 0.35, 0.5 },
			fireRate = 0.4,
			moveSpeed = 0.2
		}
	},
	{
		id = "Momentum",
		rarity = "Epic",
		branch = "Gun",
		max = 2,
		name = "Momentum",
		text = "Combos boost damage",
		fallback = "steadyAim",
		effect = {
			per = 5,
			step = 0.01,
			max = { 0.2, 0.4 }
		}
	},
	{
		id = "Thorns",
		rarity = "Epic",
		branch = "Body",
		max = 2,
		name = "Thorns",
		text = "Hurt zombies that hit you",
		fallback = "shockwave",
		effect = {
			reflect = { 2.5, 5 },
			knockback = 120
		}
	},
	{
		id = "GravityShots",
		rarity = "Epic",
		branch = "Gravity",
		max = 2,
		name = "Gravity Shots",
		text = "Bullets pull zombies",
		fallback = "plasmaOrb",
		effect = {
			chance = { 0.1, 0.2 },
			radius = 90,
			time = 1,
			strength = 0.4
		}
	},
	{
		id = "BulletTime",
		rarity = "Epic",
		branch = "Time",
		max = 1,
		name = "Bullet Time",
		text = "Combos slow zombies",
		fallback = "clock",
		effect = { per = 25, radius = 300, time = 2, scale = 0.6 }
	},
	{
		id = "AirSupport",
		rarity = "Legendary",
		branch = "Blast",
		max = 1,
		name = "Air Support",
		text = "Air strike every 5s",
		fallback = "rocketSwarm",
		effect = {
			every = 5,
			search = 400,
			bombs = 6,
			line = 360,
			radius = 75,
			damage = 45
		}
	},
	{
		id = "ThunderSky",
		rarity = "Legendary",
		branch = "Bolt",
		max = 1,
		name = "Thunder Sky",
		text = "Lightning every 3s",
		fallback = "teslaCoil",
		effect = {
			every = 3,
			search = 380,
			count = 4,
			radius = 45,
			damage = 35
		}
	},
	{
		id = "ChainReaction",
		rarity = "Legendary",
		branch = "Blast",
		max = 1,
		name = "Chain Reaction",
		text = "Kills explode in chains",
		fallback = "clusterGrenade",
		effect = { radius = 60, damage = 12, depth = 3 }
	},
	{
		id = "Pinball",
		rarity = "Legendary",
		branch = "Bounce",
		max = 1,
		name = "Pinball",
		text = "Bullets bounce 3 times",
		fallback = "buzzsaw",
		effect = { bounces = 3, share = 0.8, range = 220 }
	},
	{
		id = "BlackHole",
		rarity = "Legendary",
		branch = "Gravity",
		max = 1,
		name = "Black Hole",
		text = "Black hole every 8s",
		fallback = "skullShell",
		effect = {
			every = 8,
			search = 400,
			radius = 260,
			time = 2,
			blastRadius = 140,
			damage = 60
		}
	},
	{
		id = "TimeWarp",
		rarity = "Legendary",
		branch = "Time",
		max = 1,
		name = "Time Warp",
		text = "Slow time every 15s",
		fallback = "clock",
		effect = {
			every = 15,
			time = 3,
			scale = 0.4,
			bossScale = 0.7,
			gap = 6
		}
	},
	{
		id = "FireWalker",
		rarity = "Legendary",
		branch = "Fire",
		max = 1,
		name = "Fire Walker",
		text = "Leave a fire trail",
		fallback = "molotov",
		effect = {
			step = 30,
			radius = 34,
			time = 2,
			burnDps = 5,
			burnTime = 2,
			max = 14
		}
	},
	{
		id = "Meteor",
		rarity = "Legendary",
		branch = "Blast",
		max = 1,
		name = "Meteor",
		text = "Meteor every 10s",
		fallback = "missile",
		effect = {
			every = 10,
			search = 450,
			warn = 0.8,
			radius = 120,
			damage = 80,
			knockback = 160
		}
	}
}
Cards.comboChance = 0.35
Cards.partnerBoost = 6
Cards.combos = {
	{
		id = "Wildfire",
		rarity = "Combo",
		branch = "Fire",
		max = 1,
		combo = { "BurningRounds", "FireDash" },
		name = "Wildfire",
		text = "Fire jumps to zombies",
		fallback = "flameTurret",
		effect = {
			radius = 90,
			count = 2,
			burnDps = 4,
			burnTime = 3,
			depth = 3
		}
	},
	{
		id = "DrillShots",
		rarity = "Combo",
		branch = "Gun",
		max = 1,
		combo = { "SharpShots", "Pierce" },
		name = "Drill Shots",
		text = "Each pierce hits harder",
		fallback = "sniper",
		effect = { step = 0.25, max = 0.75 }
	},
	{
		id = "LuckyStrike",
		rarity = "Combo",
		branch = "Bolt",
		max = 1,
		combo = { "LuckyHit", "StaticShots" },
		name = "Lucky Strike",
		text = "Lucky hits call lightning",
		fallback = "arcGun",
		effect = { radius = 45, damage = 30, gap = 0.25, delay = 0.1 }
	},
	{
		id = "Overdrive",
		rarity = "Combo",
		branch = "Gun",
		max = 1,
		combo = { "QuickTrigger", "Momentum" },
		name = "Overdrive",
		text = "Big combos: shoot faster",
		fallback = "minigun",
		effect = { combo = 30, fireRate = 0.3, total = 0.9 }
	},
	{
		id = "Implosion",
		rarity = "Combo",
		branch = "Blast",
		max = 1,
		combo = { "Popper", "GravityShots" },
		name = "Implosion",
		text = "Pops pull zombies in",
		fallback = "grenade",
		effect = { delay = 0.4, pullRadius = 130, strength = 1, radius = 90 }
	},
	{
		id = "Comeback",
		rarity = "Combo",
		branch = "Body",
		max = 1,
		combo = { "BigHeart", "SnackKills" },
		name = "Comeback",
		text = "Low health: kills heal more",
		fallback = "health",
		effect = { below = 0.4, heal = 3, perSecond = 2 }
	}
}
Cards.effectBudget = 40
Cards.effectBurst = 60
Cards.matchBudget = 120
Cards.maxPulls = 4
Cards.maxFire = 14
Cards.byId = {}

for _, item in Cards.list do
	assert(Cards.rarities[item.rarity], `Defs/Cards: {item.id} has no rarity`)
	assert(Cards.branches[item.branch], `Defs/Cards: {item.id} has no branch`)
	item.icon = `pcard_{item.id}`
	Cards.byId[item.id] = item
end

Cards.comboOfMaterial = {}
Cards.partnerOf = {}

for _, combo in Cards.combos do
	combo.icon = `pcard_{combo.id}`
	Cards.byId[combo.id] = combo
	table.insert(Cards.list, combo)
	local v = combo.combo[1]
	local v2 = combo.combo[2]
	assert(Cards.byId[v] and Cards.byId[v2], `Defs/Cards: combo {combo.id} has unknown materials`)
	assert(not (Cards.comboOfMaterial[v] or Cards.comboOfMaterial[v2]), `Defs/Cards: {combo.id} reuses a material`)
	local comboOfMaterial = Cards.comboOfMaterial
	local comboOfMaterial2 = Cards.comboOfMaterial
	comboOfMaterial[v] = combo
	comboOfMaterial2[v2] = combo
	local partnerOf = Cards.partnerOf
	local partnerOf2 = Cards.partnerOf
	partnerOf[v] = v2
	partnerOf2[v2] = v
end

function Cards.comboOf(p: string, p2: string)
	local v = Cards.comboOfMaterial[p]
	return if v and Cards.partnerOf[p] == p2 then v else nil
end

function Cards.combosWith(p: string)
	local v = Cards.comboOfMaterial[p]

	if v then
		return { v }
	end

	return {}
end

function Cards.readyCombos(p)
	local ids = {}

	for _, combo in Cards.combos do
		if not ((p[combo.combo[1]] or 0) > 0 and (p[combo.combo[2]] or 0) > 0 and (p[combo.id] or 0) == 0) then
			continue
		end

		table.insert(ids, combo.id)
	end

	return ids
end

function Cards.value(list, value: number)
	if typeof(list) == "table" then
		return list[math.clamp(value, 1, #list)]
	end

	return list
end

function Cards.isCardWave(p: number): boolean
	return Cards.every <= p and p % Cards.every == 0
end

function Cards.isEnabled(flag: boolean)
	if Cards.enabled == true then
		flag = true
	elseif Cards.enabled ~= "studio" then
		flag = false
	end

	return flag
end

function Cards.statModifiers(p, p2)
	local v = {}
	local v2 = {}

	for k, v3 in p do
		local v4 = Cards.byId[k]

		if not (v4 and v4.modifiers and v3 > 0) then
			continue
		end

		for _, modifier in v4.modifiers do
			if modifier.add then
				v[modifier.stat] = (v[modifier.stat] or 0) + modifier.add * v3
			end

			if modifier.mult then
				v2[modifier.stat] = (v2[modifier.stat] or 0) + modifier.mult * v3
			end
		end
	end

	local adrenaline = p.Adrenaline

	if p2 and p2.adrenaline and adrenaline and adrenaline > 0 then
		local effect = Cards.byId.Adrenaline.effect
		v2.fireRate = (v2.fireRate or 0) + effect.fireRate
		v2.moveSpeed = (v2.moveSpeed or 0) + effect.moveSpeed
	end

	local mult

	if p2 and p2.overdrive and (p.Overdrive or 0) > 0 then
		local effect = Cards.byId.Overdrive.effect
		local v3 = math.min(v2.fireRate or 0, Cards.caps.fireRate.max)
		mult = math.max(0, (math.min(effect.fireRate, effect.total - v3)))
	else
		mult = 0
	end

	local result = {}

	for k, value in v do
		local cap = Cards.caps[k]

		if cap then
			value = math.clamp(value, cap.min or -1e999, cap.max or 1e999)
		end

		table.insert(result, { stat = k, add = value })
	end

	for k, value in v2 do
		local cap = Cards.caps[k]

		if cap then
			value = math.clamp(value, cap.min or -1e999, cap.max or 1e999)
		end

		if k == "fireRate" then
			value += mult
			mult = 0
		end

		table.insert(result, { stat = k, mult = value })
	end

	if mult > 0 then
		table.insert(result, { stat = "fireRate", mult = mult })
	end

	return result
end

function Cards.applyTo(object, p, p2)
	object:setSource("cards", Cards.statModifiers(p, p2))
end

function Cards.adrenalineOn(p, p2: number): boolean
	local adrenaline = p.Adrenaline
	return adrenaline ~= nil and adrenaline > 0 and p2 < Cards.value(Cards.byId.Adrenaline.effect.below, adrenaline)
end

function Cards.gunDamageShare(items)
	local total = 0

	for k, item in items do
		local v = Cards.byId[k]

		if not (v and v.modifiers and item > 0) then
			continue
		end

		for _, modifier in v.modifiers do
			if modifier.stat == "damage" then
				total += (modifier.mult or 0) * item
			end
		end
	end

	return total
end

local function oddsAt(list, wave: number) -- 1 equivalent call inferred from this helper
	for _, item in list do
		if item.from <= wave then
			return item.weights
		end
	end

	return list[#list].weights
end

local function roll(items, random)
	local total = 0

	for _, item in items do
		total += item
	end

	local v = random() * total

	for k, item in items do
		v -= item

		if v <= 0 and item > 0 then
			return k
		end
	end

	return 1
end

function Cards.offer(items, data)
	local random = data.random
	local wave = data.wave or 0
	local branchSet = {}

	for k, item in items do
		local v = Cards.byId[k]

		if v and item > 0 and v.rarity ~= "Combo" then
			branchSet[v.branch] = true
		end
	end

	local v = {}
	local function available(data2) -- 1 equivalent call inferred from this helper
		local v2 = not v[data2.id]

		if not v2 then
			return v2
		end

		if (items[data2.id] or 0) < data2.max then
			return not (data2.notFor and data.class and data2.notFor[data.class])
		end

		return false
	end

	local function pickIn(p: string, flag: boolean?)
		local ids = {}
		local v2 = {}
		local total = 0

		for _, item in Cards.list do
			if not (item.rarity == p and available(item) and (not flag or Cards.branches[item.branch].felt)) then -- inferred equivalent call
				continue
			end

			local v3 = not branchSet[item.branch] and 1 or Cards.branchBoost
			local v4 = Cards.partnerOf[item.id]

			if v4 and (items[v4] or 0) > 0 and (items[Cards.comboOfMaterial[item.id].id] or 0) == 0 then
				v3 = math.max(v3, Cards.partnerBoost)
			end

			table.insert(ids, item.id)
			table.insert(v2, v3)
			total += v3
		end

		if #ids == 0 then
			return nil
		end

		return ids[roll(v2, random)]
	end

	local count = 0
	local v2 = false

	for k, item in items do
		local v3 = Cards.byId[k]

		if v3 and v3.rarity == "Legendary" and item > 0 then
			count += 1
		end
	end

	local v3

	if Cards.legendaryCap <= count then
		v3 = not data.ignoreLegendaryCap
	else
		v3 = false
	end

	local result = {}
	local v4

	if data.boss then
		v4 = math.clamp(math.floor(random() * Cards.size) + 1, 1, Cards.size)
	end

	for i = 1, Cards.size do
		local v5 = if i == v4 then Cards.bossOdds else Cards.odds
		local v6 = roll(oddsAt(v5, wave), random) -- inferred equivalent call
		local v7 = v6 == 4 and (v2 or v3) and 3 or v6

		local v8 = { v7 }

		for j = v7 - 1, 1, -1 do
			table.insert(v8, j)
		end

		for j = v7 + 1, #Cards.rarityOrder do
			table.insert(v8, j)
		end

		local v9 = nil

		for _, v10 in v8 do
			if not (v10 ~= 4 or not (v2 or v3)) then
				continue
			end

			v9 = pickIn(Cards.rarityOrder[v10])

			if v9 then
				break
			end
		end

		if not v9 then
			continue
		end

		v[v9] = true
		table.insert(result, v9)

		if Cards.byId[v9].rarity == "Legendary" then
			v2 = true
		end
	end

	local v5 = false

	for _, v6 in result do
		if Cards.branches[Cards.byId[v6].branch].felt then
			v5 = true
		end
	end

	if not v5 and #result > 0 then
		local v6 = 1e999
		local v7 = nil

		for k, v8 in result do
			local order = Cards.rarities[Cards.byId[v8].rarity].order

			if not (k ~= v4 and order < v6) then
				continue
			end

			v7 = k
			v6 = order
		end

		if v7 then
			local v8 = pickIn("Common", true) or pickIn("Rare", true)

			if v8 then
				v[result[v7]] = nil
				v[v8] = true
				result[v7] = v8
			end
		end
	end

	local readyCombos = Cards.readyCombos(items)

	if #readyCombos > 0 then
		local v6 = nil

		if data.comboFirst and table.find(readyCombos, data.comboFirst) then
			v6 = data.comboFirst
		elseif random() < Cards.comboChance then
			v6 = readyCombos[math.clamp(math.floor(random() * #readyCombos) + 1, 1, #readyCombos)]
		end

		if v6 then
			local count2 = 0

			for _, v7 in result do
				if Cards.branches[Cards.byId[v7].branch].felt then
					count2 += 1
				end
			end

			local v7 = 1e999
			local v8 = nil

			for k, v9 in result do
				local v10 = Cards.byId[v9]
				local order = Cards.rarities[v10.rarity].order
				local v11

				if count2 <= 1 then
					v11 = Cards.branches[v10.branch].felt
				else
					v11 = false
				end

				if k == v4 or v10.rarity == "Legendary" or v11 or not (order < v7) then
					continue
				end

				v8 = k
				v7 = order
			end

			if #result < Cards.size then
				table.insert(result, v6)
			elseif v8 then
				result[v8] = v6
			end
		end
	end

	if #result < Cards.size and not table.find(result, "SharpShots") then
		table.insert(result, "SharpShots")
	end

	return result
end

function Cards.hasCombo(items): boolean
	for _, item in items do
		local v = Cards.byId[item]

		if v and v.rarity == "Combo" then
			return true
		end
	end

	return false
end

function Cards.hasLegendary(items): boolean
	for _, item in items do
		local v = Cards.byId[item]

		if v and v.rarity == "Legendary" then
			return true
		end
	end

	return false
end

function Cards.levelCap(p: string)
	local v = Cards.byId[p]

	if not v then
		return 0
	end

	return if p == "SharpShots" then 1e999 else v.max
end

function Cards.waveField(p: number)
	if p > 100 then
		return "W100+"
	end

	return `W{p}`
end

return Cards