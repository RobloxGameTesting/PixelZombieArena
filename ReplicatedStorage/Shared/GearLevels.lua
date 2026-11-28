local Classes = require(script.Parent.Defs.Classes)
local Gear = require(script.Parent.Defs.Gear)
local Guns = require(script.Parent.Defs.Guns)

local v = {}
local GearLevels = {}
GearLevels.maxLevel = 5
GearLevels.order = {}

for k in Classes do
	table.insert(v, k)
end

table.sort(v, function(a, b): boolean
	return Classes[a].order < Classes[b].order
end)

local gearSet = {}

for _, v2 in v do
	for _, gear in Classes[v2].gears do
		if gearSet[gear] or not Gear[gear] or not Gear[gear].upgrades then
			continue
		end

		gearSet[gear] = true
		table.insert(GearLevels.order, gear)
	end
end

function GearLevels.valueOf(p, p2)
	if not p2.modifier then
		return p[p2.stat]
	end

	local modifier = p.modifiers[p2.modifier]
	return modifier.mult or modifier.add
end

local v2 = {}

function GearLevels.at(p: string, value: number?)
	local v3 = Gear[p]
	local v4 = math.clamp(math.floor(value or 0), 0, GearLevels.maxLevel)

	if not v3 or v4 == 0 or not v3.upgrades then
		return v3
	end

	local clones = v2[p]

	if not clones then
		clones = {}
		v2[p] = clones
	end

	if clones[v4] then
		return clones[v4]
	end

	local clone = table.clone(v3)

	if v3.modifiers then
		clone.modifiers = {}

		for k, modifier in v3.modifiers do
			clone.modifiers[k] = table.clone(modifier)
		end
	end

	for _, upgrade in v3.upgrades do
		local v5 = 1 + upgrade.step * v4

		if upgrade.modifier then
			local modifier = clone.modifiers[upgrade.modifier]

			if modifier.mult then
				modifier.mult *= v5
			else
				modifier.add *= v5
			end
		else
			local stat = upgrade.stat
			clone[stat] *= v5

			for _, v6 in upgrade.also or {} do
				clone[v6] *= v5
			end
		end
	end

	clones[v4] = clone
	return clone
end

function GearLevels.upgradePrice(p, p2: number)
	return Guns.rarities[p.rarity].upgradeBase * (Guns.upgradeLevelScale[p2 + 1] or p2 + 1)
end

function GearLevels.classOf(p: string, p2)
	local v3 = nil

	for k, class in Classes do
		if not table.find(class.gears, p) then
			continue
		end

		if p2 and p2[k] then
			return k
		end

		if not v3 or class.order < Classes[v3].order then
			v3 = k
		end
	end

	return v3
end

function GearLevels.usable(p: string, items): boolean
	for k, item in items do
		local class = Classes[k]

		if item and class and table.find(class.gears, p) then
			return true
		end
	end

	return false
end

return GearLevels