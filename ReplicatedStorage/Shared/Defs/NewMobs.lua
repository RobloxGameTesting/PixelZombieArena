local RunService = game:GetService("RunService")

local NewMobs = {}
NewMobs.splitter = true
NewMobs.pods = true

local function switchOn(p, attributeName: string): boolean -- 4 equivalent calls inferred from this helper
	if p == true then
		return true
	end

	if p == "studio" and RunService:IsStudio() then
		return workspace:GetAttribute(attributeName) ~= true
	end

	return false
end

function NewMobs.splitterOn()
	return switchOn(NewMobs.splitter, "SplitterOff") -- inferred equivalent call
end

function NewMobs.podsOn()
	return switchOn(NewMobs.pods, "PodsOff") -- inferred equivalent call
end

function NewMobs.splitterWeight(p: number)
	if p < 8 then
		return nil
	end

	return (math.min(0.12, (p - 8) * 0.004 + 0.04))
end

NewMobs.rotwing = true
NewMobs.rotwingRule = {
	fromNormal = 41,
	fromHard = 41,
	weightFrom = 0.03,
	weightTo = 0.12,
	ramp = 25,
	cap = 24,
	capFour = 32,
	reach = { 360, 520 }
}

function NewMobs.rotwingOn()
	return switchOn(NewMobs.rotwing, "RotwingOff") -- inferred equivalent call
end

function NewMobs.rotwingWeight(p: number, flag: boolean)
	local rotwingRule = NewMobs.rotwingRule
	local v

	if flag then
		v = rotwingRule.fromHard
	else
		v = rotwingRule.fromNormal
	end

	if p < v then
		return nil
	end

	local v2 = math.min(1, (p - v) / rotwingRule.ramp)
	return rotwingRule.weightFrom + (rotwingRule.weightTo - rotwingRule.weightFrom) * v2
end

function NewMobs.rotwingCap(p: number)
	local rotwingRule = NewMobs.rotwingRule
	return if p >= 4 then rotwingRule.capFour else rotwingRule.cap
end

NewMobs.burrower = true
NewMobs.burrowerSeason = 3
NewMobs.burrowerRule = {
	from = 100,
	weightFrom = 0.02,
	weightTo = 0.04,
	ramp = 25,
	caps = {
		{ 200, 3 },
		{ 150, 2 },
		{ 100, 1 }
	},
	capMax = 4,
	underFirst = { 0.5, 1.5 },
	underAgain = { 1.5, 2.5 },
	warn = 1,
	radius = 60,
	near = { 20, 50 },
	spots = 16,
	warnsPerTarget = 2,
	warnGap = 0.5,
	hitShare = 0.15,
	push = 80,
	pushTime = 0.2,
	stagger = 0.4,
	emerge = 0.3,
	ejectBlock = 2,
	digAfter = 4,
	dig = 0.6,
	leash = 260,
	leashTime = 3,
	noHitTime = 6
}

function NewMobs.burrowerOn()
	return switchOn(NewMobs.burrower, "BurrowerOff") -- inferred equivalent call
end

function NewMobs.burrowerWeight(p: number)
	local burrowerRule = NewMobs.burrowerRule

	if p < burrowerRule.from then
		return nil
	end

	local v = math.min(1, (p - burrowerRule.from) / burrowerRule.ramp)
	return burrowerRule.weightFrom + (burrowerRule.weightTo - burrowerRule.weightFrom) * v
end

function NewMobs.burrowerCap(p: number, p2: number)
	local burrowerRule = NewMobs.burrowerRule
	local v = 0

	for _, cap in burrowerRule.caps do
		if cap[1] <= p then
			v = cap[2]
			break
		end
	end

	local v2 = v == 0 and 1 or v

	return (math.min(burrowerRule.capMax, v2 + math.max(0, p2 - 1)))
end

NewMobs.pod = {
	fromNormal = 12,
	slots = 15,
	maxAlive = 194,
	first = 5,
	gap = 8,
	fastGap = 6,
	reach = { 140, 200, 260 },
	clearance = 45,
	playerGap = 100,
	structureGap = 45,
	warn = 1.8,
	radius = 70,
	hitShare = 0.1,
	hitMin = 8,
	push = 140,
	pushTime = 0.2,
	openDelay = 0.6,
	burst = 5,
	burstSpread = 40,
	drip = { every = 1.2, count = 5 },
	collapse = 8.4,
	crawlerAttackAfter = 0.3,
	popFrom = 8,
	popPush = 20,
	overflow = 10,
	maxActive = 4
}

function NewMobs.podsFor(p: number, p2: number, p3: number)
	if p < p3 then
		return 0
	end

	local v = p >= 35 and 3 or p >= 20 and 2 or 1

	if p2 >= 3 then
		return v + 1
	end

	return v
end

return NewMobs