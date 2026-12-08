local RunService = game:GetService("RunService")

local Guns = require(script.Parent.Guns)

local Reforge = {}
Reforge.enabled = true
Reforge.version = 1
Reforge.slotLevels = { 3, 5, 7 }
Reforge.slots = #Reforge.slotLevels
Reforge.needLevel = Reforge.slotLevels[1]
Reforge.openText = {
	"+3! Power slot opened. Your first reforge is free!",
	"+5! Slot 2 opened. Your first one is free!",
	"+7! Slot 3 opened. This gun is fully upgraded!"
}

Reforge.tiers = 3
Reforge.tierNames = { "★", "★★", "★★★" }
Reforge.tierOdds = { 0.6, 0.3, 0.1 }

Reforge.freePerDay = 1

Reforge.prices = {
	Common = 2250,
	Uncommon = 3000,
	Rare = 4500,
	Epic = 7500,
	Legendary = 12000
}

local function sprays(p): boolean
	return p.flame == true or p.beam ~= nil
end

local function blasts(p): boolean -- 2 equivalent calls inferred from this helper
	return p.blastRadius ~= nil or p.burstRadius ~= nil
end

local v = {}
function Reforge.realPush(data)
	local selected = data.id and v[data.id]

	if selected then
		return selected
	end

	local v2 = data.blastRadius and 0 or data.knockback or 0
	local v3 = math.max(data.blastKnockback or 0, data.burstKnockback or 0)
	local v4 = math.max(1, (math.floor(data.pellets or 1)))
	local total = 0
	local v5 = 0
	local v6 = 0
	local v7 = 0
	local total2 = 0

	while total < 5 do
		if v5 <= 0 then
			for _ = 1, v4 do
				v6 = math.min(400, v6 + v2)
			end

			if v3 > 0 then
				v6 = math.min(400, v6 + v3)
			end

			v5 += Guns.fireInterval(data, v7)
		end

		total2 += v6 * (1 / 60)
		v6 *= 0.8187307530779818
		v7 = Guns.spinAfter(data, v7, true, 1 / 60)
		v5 -= 1 / 60
		total += 1 / 60
	end

	local v8 = total2 / 5

	if data.id then
		v[data.id] = v8
	end

	return v8
end

local function pieces(data): boolean
	return data.chains ~= nil or data.returning == true or data.shards ~= nil or data.skip ~= nil
end

Reforge.list = {
	{
		id = "Heavy",
		name = "Mighty",
		icon = "traitHeavy",
		uiColor = Color3.fromRGB(255, 95, 95),
		values = { 0.05, 0.1, 0.15 },
		percent = true,
		text = "+%s damage",
		detail = "+5 / 10 / 15% damage"
	},
	{
		id = "Rapid",
		name = "Rapid",
		icon = "traitRapid",
		uiColor = Color3.fromRGB(160, 228, 74),
		values = { 0.05, 0.1, 0.15 },
		percent = true,
		text = "Shoots %s faster",
		detail = "Shoots 5 / 10 / 15% faster"
	},
	{
		id = "Longshot",
		name = "Longshot",
		icon = "traitLongshot",
		uiColor = Color3.fromRGB(255, 242, 90),
		values = { 0.1, 0.2, 0.3 },
		percent = true,
		text = "Bullets fly %s farther and faster",
		detail = "Bullets fly 10 / 20 / 30% farther and faster",
		sprayText = "Reaches %s farther",
		sprayDetail = "Reaches 10 / 20 / 30% farther",
		rolls = function(p): boolean
			return not p.aimBurst and Guns.at(p, Reforge.needLevel).range < 700
		end
	},
	{
		id = "Steady",
		name = "Steady",
		icon = "traitSteady",
		uiColor = Color3.fromRGB(70, 220, 180),
		values = { 0.2, 0.35, 0.5 },
		multiply = true,
		percent = true,
		text = "Bullets spread %s less",
		detail = "Bullets spread 20 / 35 / 50% less",
		fits = function(data): boolean
			return data.flame ~= true
				and data.beam == nil
				and (data.pellets > 1 and data.spread > 0 or data.jitter >= 3)
		end,
		rolls = function(p): boolean
			return p.homing == nil
		end
	},
	{
		id = "Punchy",
		name = "Punchy",
		icon = "traitPunchy",
		uiColor = Color3.fromRGB(222, 165, 110),
		values = { 0.3, 0.6, 0.9 },
		percent = true,
		text = "Pushes zombies %s harder",
		detail = "Pushes zombies 30 / 60 / 90% harder",
		fits = function(data): boolean
			return data.flame ~= true
				and data.beam == nil
				and ((data.knockback or 0) > 0 or (data.blastKnockback or 0) > 0)
		end,
		rolls = function(p): boolean
			return Reforge.realPush(p) >= 35
		end,
		retire = true
	},
	{
		id = "Lucky",
		name = "Lucky",
		icon = "traitLucky",
		uiColor = Color3.fromRGB(255, 200, 50),
		values = { 0.05, 0.1, 0.15 },
		percent = true,
		text = "%s chance for double damage",
		detail = "5 / 10 / 15% chance for double damage",
		critCap = 0.6,
		fits = function(p): boolean
			return p.beam == nil and not blasts(p) -- inferred equivalent call
		end
	},
	{
		id = "Burning",
		name = "Fire",
		icon = "traitBurning",
		uiColor = Color3.fromRGB(255, 142, 50),
		values = { 0.1, 0.2, 0.3 },
		percent = true,
		text = "%s chance to burn zombies",
		detail = "10 / 20 / 30% chance to burn zombies (half of the hit's damage over 3s)",
		note = "Half the hit's damage over 3s",
		color = Color3.fromRGB(255, 140, 50),
		share = 0.5,
		time = 3,
		fits = function(data): boolean
			return not data.flame and data.blastRadius == nil and data.burstRadius == nil and data.burnDps == nil
		end
	},
	{
		id = "Piercing",
		name = "Piercing",
		icon = "traitPiercing",
		uiColor = Color3.fromRGB(180, 140, 255),
		values = { 1, 2, 3 },
		texts = { "Goes through 1 more zombie", "Goes through 2 more zombies", "Goes through 3 more zombies" },
		detail = "Goes through 1 / 2 / 3 more zombies. They take less damage.",
		note = "Extra zombies take less damage",
		shares = { 0.1, 0.2, 0.35, 0.55 },
		stackShares = { 1, 0.75, 0.6 },
		fits = function(data)
			local v2 = data.flame ~= true
				and data.beam == nil
				and data.blastRadius == nil
				and data.burstRadius == nil
				and data.chains == nil
				and data.returning ~= true
				and data.shards == nil
				and data.skip == nil

			if v2 then
				if data.pierce >= 1 then
					return data.pierce < 5
				end

				return false
			end

			return v2
		end
	},
	{
		id = "Slayer",
		name = "Slayer",
		icon = "traitSlayer",
		uiColor = Color3.fromRGB(255, 120, 184),
		values = { 0.1, 0.2, 0.3 },
		percent = true,
		text = "+%s damage to bosses",
		detail = "+10 / 20 / 30% damage to bosses"
	},
	{
		id = "Shock",
		name = "Shock",
		icon = "traitShock",
		uiColor = Color3.fromRGB(74, 134, 255),
		values = { 1, 2, 3 },
		texts = {
			"15% chance to zap 1 more zombie",
			"15% chance to zap 2 more zombies",
			"15% chance to zap 3 more zombies"
		},
		detail = "15% chance to zap 1 / 2 / 3 more zombies for a third of the damage",
		note = "A third of the hit's damage",
		chance = 0.15,
		range = 110,
		share = 0.33,
		color = Color3.fromRGB(74, 134, 255),
		fits = function(data): boolean
			return not data.flame and data.blastRadius == nil and data.burstRadius == nil and data.chains == nil
		end
	},
	{
		id = "Frost",
		name = "Frost",
		icon = "traitFrost",
		uiColor = Color3.fromRGB(201, 242, 255),
		values = { 0.6, 0.45, 0.3 },
		percent = true,
		texts = { "Freezes zombies", "Freezes zombies sooner", "Freezes zombies much sooner" },
		detail = "Freezes a zombie for 0.8s after it loses 60 / 45 / 30% health to Frost shots. Bosses only slow down.",
		note = "0.8s. Bosses only slow down",
		time = 0.8,
		gap = 4,
		bossSlow = 0.15,
		bossTime = 1.5,
		color = Color3.fromRGB(201, 242, 255),
		fits = function(p): boolean
			return not p.flame and not blasts(p) -- inferred equivalent call
		end
	}
}

Reforge.noElements = {
	FlareGun = true,
	DragonsBreath = true,
	Flamethrower = true,
	ArcGun = true,
	IceSkipper = { Frost = true },
	Shatterblast = { Frost = true },
	IcicleCrossbow = { Frost = true },
	FrostStaff = { Frost = true },
	GrenadeLauncher = true,
	SkullCannon = true,
	RayGun = true,
	AnchorCannon = true,
	SnowmanLauncher = true
}

Reforge.beamEvery = 0.3

Reforge.budget = { person = 15, personBurst = 20, match = 45, matchBurst = 60 }

Reforge.byId = {}

for _, item in Reforge.list do
	Reforge.byId[item.id] = item
end

function Reforge.on()
	if Reforge.enabled == "studio" then
		return RunService:IsStudio() and workspace:GetAttribute("ReforgeOff") ~= true
	end

	return Reforge.enabled == true
end

function Reforge.gunMax()
	return if Reforge.on() then Guns.maxLevel else Guns.saveMax
end

function Reforge.fits(p, p2: string)
	local v2 = Reforge.byId[p2]

	if v2 and p then
		return v2.fits == nil or v2.fits(p)
	end

	return false
end

function Reforge.retired(p, p2: string)
	local v2 = Reforge.byId[p2]
	local v3

	if v2 == nil or v2.retire ~= true or p == nil then
		return false
	end

	v3 = Reforge.fits(p, p2)

	if v3 then
		if v2.rolls == nil then
			return false
		end

		return not v2.rolls(p)
	end

	return v3
end

local v2 = {}
function Reforge.pool(p)
	local v3 = v2[p.id]

	if v3 then
		return v3
	end

	local noElement = Reforge.noElements[p.id]
	local result = {}

	for _, v4 in { false, true } do
		for _, item in Reforge.list do
			if
				(item.color ~= nil) ~= v4
				or item.held
				or not (not v4 or not noElement or noElement ~= true and noElement[item.id])
				or not Reforge.fits(p, item.id)
			then
				continue
			end

			if not (item.rolls == nil or item.rolls(p)) then
				continue
			end

			table.insert(result, item)
		end
	end

	v2[p.id] = result
	return result
end

function Reforge.openSlots(p: number)
	local count = 0

	for _, slotLevel in Reforge.slotLevels do
		if slotLevel <= p then
			count += 1
		end
	end

	return count
end

function Reforge.isElement(p: string): boolean
	local v3 = Reforge.byId[p]
	return v3 ~= nil and v3.color ~= nil
end

function Reforge.others(options, p: number)
	local result = nil

	for _, v3 in options or {} do
		if not (v3.slot ~= p and Reforge.isElement(v3.id)) then
			continue
		end

		result = result or {}
		result[v3.id] = true
	end

	return result
end

local function taken(id: string, items): boolean
	if not (items and Reforge.isElement(id)) then
		return false
	end

	for k in items do
		if Reforge.isElement(k) then
			return true
		end
	end

	return false
end

function Reforge.odds(p, p2)
	local pool = Reforge.pool(p)
	local count = 0

	for _, v3 in pool do
		if not taken(v3.id, p2) then
			count += 1
		end
	end

	local result = {}

	for _, v3 in pool do
		if taken(v3.id, p2) then
			continue
		end

		for i = 1, Reforge.tiers do
			table.insert(result, {
				id = v3.id,
				tier = i,
				share = Reforge.tierOdds[i] / count
			})
		end
	end

	return result
end

function Reforge.pick(p, object, p2)
	local odds = Reforge.odds(p, p2)

	if #odds == 0 then
		return nil, 1
	end

	local number = object:NextNumber()

	for _, odd in odds do
		number -= odd.share

		if number < 0 then
			return odd.id, odd.tier
		end
	end

	local odd = odds[1]
	return odd.id, odd.tier
end

function Reforge.price(p)
	return Reforge.prices[p.rarity] or Reforge.prices.Legendary
end

function Reforge.isTier(value): boolean
	return typeof(value) == "number" and value == value and value % 1 == 0 and value >= 1 and value <= Reforge.tiers
end

function Reforge.shown(p, p2: string, p3: number)
	if p2 ~= "Punchy" or typeof(p) ~= "table" then
		return p3, false
	end

	local v3 = math.max(p.blastKnockback or 0, p.burstKnockback or 0)
	local v4 = not (v3 > 0) and 1e999 or 400 / v3 - 1

	if p3 <= v4 then
		return p3, false
	end

	return math.round(v4 * 100) / 100, true
end

function Reforge.text(p, p2: string, p3: number)
	local v3 = Reforge.byId[p2]

	if not (v3 and Reforge.isTier(p3)) then
		return ""
	end

	if v3.texts then
		return v3.texts[p3]
	end

	local shown, v4 = Reforge.shown(p, p2, v3.values[p3])
	local v5

	if v3.percent then
		v5 = `{math.round(shown * 1000) / 10}%`
	else
		v5 = tostring(shown)
	end

	local v6

	if v3.sprayText and typeof(p) == "table" and (p.flame == true or p.beam ~= nil) then
		v6 = v3.sprayText
	else
		v6 = v3.text
	end

	return string.gsub(v6 or "", "%%s", (string.gsub(v5, "%%", "%%%%"))) .. (v4 and " (max)" or "")
end

function Reforge.detail(p: string, p2)
	local v3 = Reforge.byId[p]

	if not v3 then
		return ""
	end

	if p == "Punchy" then
		local v4 = {}

		for i = 1, Reforge.tiers do
			table.insert(v4, (tostring((math.round(Reforge.shown(p2, p, v3.values[i]) * 100)))))
		end

		return `Pushes zombies {table.concat(v4, " / ")}% harder`
	elseif v3.sprayDetail and typeof(p2) == "table" and (p2.flame == true or p2.beam ~= nil) then
		return v3.sprayDetail
	else
		return v3.detail
	end
end

function Reforge.label(p: string, p2: number)
	local v3 = Reforge.byId[p]

	if v3 then
		return `{v3.name} {Reforge.tierNames[p2] or ""}`
	end

	return ""
end

function Reforge.lead(options)
	local v3 = nil

	for _, v4 in options or {} do
		if Reforge.byId[v4.id] and (not v3 or v4.tier > v3.tier) then
			v3 = v4
		end
	end

	return v3
end

function Reforge.gunName(p, p2)
	if typeof(p2) == "table" then
		local lead = Reforge.lead(p2)
		p2 = lead and lead.id
	end

	local v3

	if p2 then
		v3 = Reforge.byId[p2]
	end

	if v3 and v3.name ~= string.match(p.name, "^%S+") then
		return `{v3.name} {p.name}`
	end

	return p.name
end

local values = {}

local function fill(p, p2, data, p3: number, value: number)
	local id = data.id

	if id == "Heavy" then
		p.damage = p3 + 1
	elseif id == "Rapid" then
		p.fireRate = p3
	elseif id == "Longshot" then
		p.gunRange = p3
		p.speed = p3 + 1
	elseif id == "Steady" then
		p.spread = 1 - p3
	elseif id == "Punchy" then
		p.knockback = p3 + 1
	elseif id == "Lucky" then
		p.crit = p3
		p.critCap = data.critCap
	elseif id == "Burning" then
		p.burn = { chance = p3, share = data.share, time = data.time }
		p.hits = true
	elseif id == "Piercing" then
		p.pierce = p3
		p.pierceShare = data.shares[math.clamp(p2.pierce, 0, #data.shares - 1) + 1] * data.stackShares[math.clamp(value, 1, #data.stackShares)]
	elseif id == "Slayer" then
		p.boss = p3 + 1
	elseif id == "Shock" then
		p.shock = { chance = data.chance, targets = p3, range = data.range, share = data.share }
		p.hits = true
	elseif id == "Frost" then
		p.chill = {
			need = p3,
			time = data.time,
			gap = data.gap,
			bossSlow = data.bossSlow,
			bossTime = data.bossTime
		}

		p.hits = true
	end
end

function Reforge.perk(p, id, tier)
	if typeof(p) ~= "table" or typeof(id) ~= "string" or not Reforge.isTier(tier) then
		return nil
	end

	local v3 = Reforge.byId[id]

	if not (v3 and Reforge.fits(p, id)) then
		return nil
	end

	local formatted = `{p.id}:{id}:{tier}`
	local v4 = values[formatted]

	if v4 then
		return v4
	end

	local v5 = {
		id = id,
		tier = tier,
		key = formatted,
		traits = {
			{ id = id, tier = tier }
		}
	}
	fill(v5, p, v3, v3.values[tier], 1)
	v5.color = v3.color
	values[formatted] = table.freeze(v5)
	return v5
end

local function live(p, list)
	local v3 = false
	local result = {}

	for i = 1, Reforge.slots do
		local item = list[i]
		local v4

		if typeof(item) == "table" then
			v4 = Reforge.perk(p, item.id, item.tier)
		end

		if not v4 then
			continue
		end

		if Reforge.isElement(v4.id) then
			if not v3 then
				table.insert(result, v4)
				v3 = true
			end
		else
			table.insert(result, v4)
		end
	end

	return result
end

local function sumOf(items, p: string)
	local v3 = Reforge.byId[p]
	local v4 = 0
	local v5 = 1
	local count = 0

	for _, item in items do
		if item.id ~= p then
			continue
		end

		local value = v3.values[item.tier]
		v4 += value
		v5 *= 1 - value
		count += 1
	end

	if v3.multiply then
		v4 = 1 - v5
	end

	return math.round(v4 * 1000000) / 1000000, count
end

function Reforge.total(p, p2, p3: string)
	if typeof(p2) == "table" and Reforge.byId[p3] then
		return (sumOf(live(p, p2), p3))
	end

	return 0
end

function Reforge.combine(p, p2)
	if typeof(p2) ~= "table" then
		return nil
	end

	local v3 = live(p, p2)

	if #v3 <= 1 then
		return v3[1]
	end

	local v4 = {}

	for _, v5 in v3 do
		table.insert(v4, v5.key)
	end

	local joined = table.concat(v4, "+")
	local v5 = values[joined]

	if v5 then
		return v5
	end

	local result = { id = v3[1].id, tier = v3[1].tier }
	local traits = {}

	for _, v6 in v3 do
		result.color = result.color or v6.color
		table.insert(traits, { id = v6.id, tier = v6.tier })
		local v7, v8 = sumOf(v3, v6.id)
		fill(result, p, Reforge.byId[v6.id], v7, v8)
	end

	result.key = joined
	result.traits = traits
	values[joined] = table.freeze(result)
	return result
end

function Reforge.encode(items)
	local v3 = {}

	for k, item in items do
		local v4 = tostring(k)

		for _, trait in item.traits do
			v4 ..= `:{trait.id}:{trait.tier}`
		end

		table.insert(v3, v4)
	end

	if #v3 == 0 then
		return nil
	end

	table.sort(v3)
	return table.concat(v3, ",")
end

function Reforge.decode(value)
	local result = {}

	if typeof(value) ~= "string" then
		return result
	end

	for _, v3 in string.split(value, ",") do
		local v4 = string.split(v3, ":")
		local v5 = tonumber(v4[1])
		local v6

		if v5 then
			v6 = Guns.list[v5]
		end

		if not (v6 and v5) then
			continue
		end

		local v7 = {}

		for i = 2, #v4 - 1, 2 do
			table.insert(v7, {
				id = v4[i],
				tier = tonumber(v4[i + 1])
			})
		end

		local combined = Reforge.combine(v6, v7)

		if combined then
			result[v5] = combined
		end
	end

	return result
end

local object = setmetatable({}, { __mode = "k" })
function Reforge.drawn(p, data)
	if not (data and (data.speed or data.pierce or data.color)) then
		return p
	end

	local v3 = object[p]

	if not v3 then
		v3 = {}
		object[p] = v3
	end

	local v4 = v3[data.key]

	if v4 then
		return v4
	end

	v4 = table.clone(p)

	if data.speed then
		v4.speed = p.speed * data.speed
	end

	if data.pierce then
		v4.pierce = p.pierce + data.pierce
	end

	if data.color then
		v4.bulletTint = true
		v4.bulletColor = data.color
		v4.sparkColor = data.color
		v4.glowColor = data.color
		v4.beamColor = data.color
		v4.element = data.chill and "Frost" or data.shock and "Shock" or "Burning"
	end

	v3[data.key] = v4

	return v4
end

return Reforge