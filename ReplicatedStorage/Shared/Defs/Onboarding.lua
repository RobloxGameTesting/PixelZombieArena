local Onboarding = {}
Onboarding.welcomeGift = 2000
Onboarding.steps = {
	{
		id = "Deploy",
		text = "Play a match",
		reward = 500,
		target = "Pads",
		guide = true
	},
	{
		id = "Wave5",
		text = "Reach wave 5",
		reward = 1000,
		target = "Pads",
		wave = 5
	},
	{
		id = "Boss",
		text = "Beat the first boss (wave 10)",
		short = "Beat the wave 10 boss",
		reward = 2000,
		target = "Pads",
		wave = 11
	},
	{
		id = "Wave20",
		text = "Reach wave 20",
		reward = 3500,
		target = "Pads",
		wave = 20
	},
	{
		id = "Wave35",
		text = "Reach wave 35",
		reward = 7000,
		target = "Pads",
		wave = 35
	},
	{
		id = "Wave50",
		text = "Reach wave 50",
		reward = 14000,
		target = "Pads",
		wave = 50
	}
}

Onboarding.retiredSteps = { BuyGun = true, Upgrade = true, Class = true }
Onboarding.stepById = {}
Onboarding.waveSteps = {}

for k, step in Onboarding.steps do
	step.index = k
	Onboarding.stepById[step.id] = step

	if step.wave then
		Onboarding.waveSteps[step.wave] = step.id
	end
end

Onboarding.trainingRun = { enabled = true, startWave = 3, delay = 8 }

Onboarding.firstRun = { mode = "on", salt = "1" }
Onboarding.firstRunModes = { off = true, on = true, half = true }

Onboarding.lookTiming = { mode = "half", salt = "1", log = false }
Onboarding.lookTimingModes = { after = true, first = true, half = true }

Onboarding.guidedFirstDelay = 1

Onboarding.firstRunNear = {
	{ share = 0.7, firstGroup = true, early = true },
	{ share = 0.5 },
	range = { 260, 460 },
	phoneVertical = 280,
	bunch = {
		range = { 260, 420 },
		vertical = 240,
		cone = 60,
		edges = 2
	}
}

Onboarding.guidedDrops = {
	list = {
		{ wave = 1, after = 10, amount = 150 },
		{ wave = 2, after = 6, amount = 150 }
	},
	gap = 25,
	normalGap = 25,
	distance = { 120, 200 },
	vertical = 160
}

Onboarding.guidedFinishWave = 3
Onboarding.guidedGoalWave = 2
Onboarding.guidedMove = 120

Onboarding.hintMatches = 2

Onboarding.vNudgeMatches = 4

Onboarding.firstRunSave = {
	enabled = true,
	upToWave = 3,
	perRun = 2,
	delay = 1,
	grace = 2,
	pushRadius = 220,
	pushTo = 300,
	stun = 1
}

Onboarding.bootCampGearSlot = 3
Onboarding.bootCampAllows = {
	Upgrade = { Gun = true },
	Gear = { [Onboarding.bootCampGearSlot] = true },
	Defend = true,
	Horde = true,
	Victory = true
}

Onboarding.bootCampDropProps = { Sandbags = true }
local clones = {}
function Onboarding.bootCampMap(p)
	local v = clones[p]

	if v then
		return v
	end

	local clone = table.clone(p)
	clone.bootCamp = true
	clone.props = {}

	for _, v2 in p.props do
		if not Onboarding.bootCampDropProps[v2.kind] then
			table.insert(clone.props, v2)
		end
	end

	clones[p] = clone
	return clone
end

function Onboarding.bootCampAllowed(p: string?, p2): boolean
	local v

	if p then
		v = Onboarding.bootCampAllows[p]
	end

	return v == true or typeof(v) == "table" and v[p2] == true
end

Onboarding.funnel = {
	"Joined",
	"TutorialStarted",
	"Moved",
	"FirstKill",
	"GunUpgraded",
	"GearUsed",
	"FinalWaveCleared",
	"TutorialCompleted",
	"CampReached",
	"FirstPurchase",
	"FirstDeploy"
}

Onboarding.funnelIndex = {}

for k, v in Onboarding.funnel do
	Onboarding.funnelIndex[v] = k
end

Onboarding.progressionName = "Progression"
Onboarding.progression = {
	"FirstMatchFinished",
	"ReachedWave5",
	"SecondMatchStarted",
	"FirstGunUpgrade",
	"BeatFirstBoss",
	"FiveMatchesPlayed",
	"FirstClassBought",
	"ReachedWave20",
	"TenMatchesPlayed",
	"ReachedWave30"
}

Onboarding.progressionIndex = {}

for k, v in Onboarding.progression do
	Onboarding.progressionIndex[v] = k
end

Onboarding.matchFunnelName = "MatchDepth"
Onboarding.matchFunnel = {
	"Deployed",
	"Wave1",
	"Wave5",
	"Wave10",
	"Wave11",
	"Wave15",
	"Wave20",
	"Wave25",
	"Wave30",
	"Wave40"
}
Onboarding.matchFunnelWaves = {
	[1] = 2,
	[5] = 3,
	[10] = 4,
	[11] = 5,
	[15] = 6,
	[20] = 7,
	[25] = 8,
	[30] = 9,
	[40] = 10
}

Onboarding.progressionWaves = {
	[5] = "ReachedWave5",
	[11] = "BeatFirstBoss",
	[20] = "ReachedWave20",
	[30] = "ReachedWave30"
}

Onboarding.favorite = {
	firstMatches = 2,
	minWave = 5,
	againMatches = 10,
	max = 2,
	delay = 3
}

function Onboarding.favoriteReady(p): boolean
	local onboarding = p and p.onboarding

	if not (onboarding and onboarding.tutorial) then
		return false
	end

	local favorite = Onboarding.favorite
	local favoriteAsked = onboarding.favoriteAsked or 0
	local matches = p.matches or 0

	if favorite.max <= favoriteAsked or (onboarding.lastWave or 0) < favorite.minWave then
		return false
	end

	if favoriteAsked == 0 then
		return favorite.firstMatches <= matches
	end

	return (onboarding.favoriteAt or 0) + favorite.againMatches <= matches
end

Onboarding.eventRsvp = {
	enabled = true,
	from = 1795618800,
	delay = 3,
	shownAfter = 0.5,
	maxSaved = 12,
	maxPerJoin = 4
}

function Onboarding.isEventId(value): boolean
	return typeof(value) == "string" and #value <= 40 and string.match(value, "^[%w%-]+$") ~= nil
end

return Onboarding