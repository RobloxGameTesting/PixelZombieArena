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

local function push(data) -- 1 equivalent call inferred from this helper
	return math.max(data.knockback or 0, data.blastKnockback or 0) * data.pellets / data.interval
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
		rolls = function(data): boolean
			return push(data) >= 110 -- inferred equivalent call
		end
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
			local v = data.flame ~= true
				and data.beam == nil
				and data.blastRadius == nil
				and data.burstRadius == nil
				and data.chains == nil
				and data.returning ~= true
				and data.shards == nil
				and data.skip == nil

			if v then
				if data.pierce >= 1 then
					return data.pierce < 5
				end

				return false
			end

			return v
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
	local v = Reforge.byId[p2]

	if v and p then
		return v.fits == nil or v.fits(p)
	end

	return false
end

local v = {}
function Reforge.pool(p)
	local v2 = v[p.id]

	if v2 then
		return v2
	end

	local noElement = Reforge.noElements[p.id]
	local result = {}

	for _, v3 in { false, true } do
		for _, item in Reforge.list do
			if
				(item.color ~= nil) ~= v3
				or item.held
				or not (not v3 or not noElement or noElement ~= true and noElement[item.id])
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

	v[p.id] = result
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
	local v2 = Reforge.byId[p]
	return v2 ~= nil and v2.color ~= nil
end

function Reforge.others(options, p: number)
	local result = nil

	for _, v2 in options or {} do
		if not (v2.slot ~= p and Reforge.isElement(v2.id)) then
			continue
		end

		result = result or {}
		result[v2.id] = true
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

	for _, v2 in pool do
		if not taken(v2.id, p2) then
			count += 1
		end
	end

	local result = {}

	for _, v2 in pool do
		if taken(v2.id, p2) then
			continue
		end

		for i = 1, Reforge.tiers do
			table.insert(result, {
				id = v2.id,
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

	local v2 = math.max(p.blastKnockback or 0, p.burstKnockback or 0)
	local v3 = not (v2 > 0) and 1e999 or 400 / v2 - 1

	if p3 <= v3 then
		return p3, false
	end

	return math.round(v3 * 100) / 100, true
end

function Reforge.text(p, p2: string, p3: number)
	local v2 = Reforge.byId[p2]

	if not (v2 and Reforge.isTier(p3)) then
		return ""
	end

	if v2.texts then
		return v2.texts[p3]
	end

	local shown, v3 = Reforge.shown(p, p2, v2.values[p3])
	local v4

	if v2.percent then
		v4 = `{math.round(shown * 1000) / 10}%`
	else
		v4 = tostring(shown)
	end

	local v5

	if v2.sprayText and typeof(p) == "table" and (p.flame == true or p.beam ~= nil) then
		v5 = v2.sprayText
	else
		v5 = v2.text
	end

	return string.gsub(v5 or "", "%%s", (string.gsub(v4, "%%", "%%%%"))) .. (v3 and " (max)" or "")
end

function Reforge.detail(p: string, p2)
	local v2 = Reforge.byId[p]

	if not v2 then
		return ""
	end

	if p == "Punchy" then
		local v3 = {}

		for i = 1, Reforge.tiers do
			table.insert(v3, (tostring((math.round(Reforge.shown(p2, p, v2.values[i]) * 100)))))
		end

		return `Pushes zombies {table.concat(v3, " / ")}% harder`
	elseif v2.sprayDetail and typeof(p2) == "table" and (p2.flame == true or p2.beam ~= nil) then
		return v2.sprayDetail
	else
		return v2.detail
	end
end

function Reforge.label(p: string, p2: number)
	local v2 = Reforge.byId[p]

	if v2 then
		return `{v2.name} {Reforge.tierNames[p2] or ""}`
	end

	return ""
end

function Reforge.lead(options)
	local v2 = nil

	for _, v3 in options or {} do
		if Reforge.byId[v3.id] and (not v2 or v3.tier > v2.tier) then
			v2 = v3
		end
	end

	return v2
end

function Reforge.gunName(p, p2)
	if typeof(p2) == "table" then
		local lead = Reforge.lead(p2)
		p2 = lead and lead.id
	end

	local v2

	if p2 then
		v2 = Reforge.byId[p2]
	end

	if v2 and v2.name ~= string.match(p.name, "^%S+") then
		return `{v2.name} {p.name}`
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

	local v2 = Reforge.byId[id]

	if not (v2 and Reforge.fits(p, id)) then
		return nil
	end

	local formatted = `{p.id}:{id}:{tier}`
	local v3 = values[formatted]

	if v3 then
		return v3
	end

	local v4 = {
		id = id,
		tier = tier,
		key = formatted,
		traits = {
			{ id = id, tier = tier }
		}
	}
	fill(v4, p, v2, v2.values[tier], 1)
	v4.color = v2.color
	values[formatted] = table.freeze(v4)
	return v4
end

local function live(p, list)
	local v2 = false
	local result = {}

	for i = 1, Reforge.slots do
		local item = list[i]
		local v3

		if typeof(item) == "table" then
			v3 = Reforge.perk(p, item.id, item.tier)
		end

		if not v3 then
			continue
		end

		if Reforge.isElement(v3.id) then
			if not v2 then
				table.insert(result, v3)
				v2 = true
			end
		else
			table.insert(result, v3)
		end
	end

	return result
end

local function sumOf(items, p: string)
	local v2 = Reforge.byId[p]
	local v3 = 0
	local v4 = 1
	local count = 0

	for _, item in items do
		if item.id ~= p then
			continue
		end

		local value = v2.values[item.tier]
		v3 += value
		v4 *= 1 - value
		count += 1
	end

	if v2.multiply then
		v3 = 1 - v4
	end

	return math.round(v3 * 1000000) / 1000000, count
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

	local v2 = live(p, p2)

	if #v2 <= 1 then
		return v2[1]
	end

	local v3 = {}

	for _, v4 in v2 do
		table.insert(v3, v4.key)
	end

	local joined = table.concat(v3, "+")
	local v4 = values[joined]

	if v4 then
		return v4
	end

	local result = { id = v2[1].id, tier = v2[1].tier }
	local traits = {}

	for _, v5 in v2 do
		result.color = result.color or v5.color
		table.insert(traits, { id = v5.id, tier = v5.tier })
		local v6, v7 = sumOf(v2, v5.id)
		fill(result, p, Reforge.byId[v5.id], v6, v7)
	end

	result.key = joined
	result.traits = traits
	values[joined] = table.freeze(result)
	return result
end

function Reforge.encode(items)
	local v2 = {}

	for k, item in items do
		local v3 = tostring(k)

		for _, trait in item.traits do
			v3 ..= `:{trait.id}:{trait.tier}`
		end

		table.insert(v2, v3)
	end

	if #v2 == 0 then
		return nil
	end

	table.sort(v2)
	return table.concat(v2, ",")
end

function Reforge.decode(value)
	local result = {}

	if typeof(value) ~= "string" then
		return result
	end

	for _, v2 in string.split(value, ",") do
		local v3 = string.split(v2, ":")
		local v4 = tonumber(v3[1])
		local v5

		if v4 then
			v5 = Guns.list[v4]
		end

		if not (v5 and v4) then
			continue
		end

		local v6 = {}

		for i = 2, #v3 - 1, 2 do
			table.insert(v6, {
				id = v3[i],
				tier = tonumber(v3[i + 1])
			})
		end

		local combined = Reforge.combine(v5, v6)

		if combined then
			result[v4] = combined
		end
	end

	return result
end

local object = setmetatable({}, { __mode = "k" })
function Reforge.drawn(p, data)
	if not (data and (data.speed or data.pierce or data.color)) then
		return p
	end

	local v2 = object[p]

	if not v2 then
		v2 = {}
		object[p] = v2
	end

	local v3 = v2[data.key]

	if v3 then
		return v3
	end

	v3 = table.clone(p)

	if data.speed then
		v3.speed = p.speed * data.speed
	end

	if data.pierce then
		v3.pierce = p.pierce + data.pierce
	end

	if data.color then
		v3.bulletTint = true
		v3.bulletColor = data.color
		v3.sparkColor = data.color
		v3.glowColor = data.color
		v3.beamColor = data.color
		v3.element = data.chill and "Frost" or data.shock and "Shock" or "Burning"
	end

	v2[data.key] = v3

	return v3
end

return Reforge