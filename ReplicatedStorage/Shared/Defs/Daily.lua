local RunService = game:GetService("RunService")

local Pets = require(script.Parent.Pets)

local Daily = {}
Daily.DAY_SECONDS = 86400

function Daily.now()
	local questTimeShift

	if RunService:IsStudio() then
		questTimeShift = workspace:GetAttribute("QuestTimeShift")
	end

	local v

	if RunService:IsServer() then
		v = os.time()
	else
		v = math.floor((workspace:GetServerTimeNow()))
	end

	return v + (typeof(questTimeShift) ~= "number" and 0 or math.floor(questTimeShift * Daily.DAY_SECONDS))
end

function Daily.today()
	return Daily.now() // Daily.DAY_SECONDS
end

Daily.firstWeek = {
	{ money = 1000 },
	{ class = "Engineer", fallbackMoney = 10000 },
	{ money = 2000 },
	{ crates = 1 },
	{ money = 3000 },
	{ revives = 2 },
	{
		class = "Demolitionist",
		alternatives = { "Demolitionist", "Cryo" }
	}
}

Daily.classFallbackMoney = 30000

function Daily.classOf(p, p2, p3)
	if not p.class then
		return nil
	end

	if not p2[p.class] then
		return p.class
	end

	for _, v in p.alternatives or {} do
		if not p2[v] and p3[v] then
			return v
		end
	end

	return nil
end

function Daily.classMoney(p)
	return p.fallbackMoney or Daily.classFallbackMoney
end

Daily.week = {
	{ money = 1000 },
	{ revives = 1 },
	{ money = 1500 },
	{ crates = 1 },
	{ money = 2500 },
	{ revives = 2 },
	{ money = 6000, revives = 3 }
}

Daily.repeatSlots = {
	[2] = { seasonCrates = 1 },
	[7] = { seasonCrates = 1 }
}

function Daily.loginSlot(p: number)
	return (p - 1) % #Daily.firstWeek + 1
end

function Daily.loginRound(p: number)
	return (p - 1) // #Daily.firstWeek + 1
end

function Daily.loginReward(p: number)
	local loginSlot = Daily.loginSlot(p)

	if Daily.loginRound(p) >= 2 and Daily.repeatSlots[loginSlot] then
		return Daily.repeatSlots[loginSlot]
	end

	return Daily.firstWeek[loginSlot]
end

Daily.tiers = {
	{
		{ id = "Play1", text = "Play a match", stat = "matches", goal = 1 },
		{ id = "Kill100", text = "Defeat 150 zombies", stat = "kills", goal = 150 },
		{ id = "Gear15", text = "Use class skills 15 times", stat = "gear", goal = 15 },
		{ id = "Wave5", text = "Reach wave 5", stat = "wave", goal = 5 }
	},
	{
		{
			id = "Runs5",
			text = "Reach wave 5 twice",
			stat = "runs",
			minWave = 5,
			group = "matches",
			goal = 2
		},
		{ id = "Kill300", text = "Defeat 450 zombies", stat = "kills", goal = 450 },
		{ id = "Waves15", text = "Survive 15 waves in total", stat = "waves", goal = 15 },
		{ id = "Combo25", text = "Get a 35 kill combo", stat = "combo", goal = 35 }
	},
	{
		{ id = "Boss", text = "Beat a boss (wave 10)", stat = "bosses", goal = 1 },
		{
			id = "Squad",
			text = "Finish a squad match (2+ players)",
			stat = "squad",
			goal = 1,
			needs = "squad"
		},
		{ id = "Gear60", text = "Use class skills 60 times", stat = "gear", goal = 60 },
		{ id = "Combo50", text = "Get a 70 kill combo", stat = "combo", goal = 70 }
	},
	{
		{
			id = "Runs10",
			text = "Reach wave 10 three times",
			stat = "runs",
			minWave = 10,
			group = "matches",
			goal = 3
		},
		{ id = "Kill1500", text = "Defeat 2,250 zombies", stat = "kills", goal = 2250 },
		{ id = "Waves50", text = "Survive 50 waves in total", stat = "waves", goal = 50 },
		{ id = "Gear200", text = "Use class skills 200 times", stat = "gear", goal = 200 }
	},
	{
		{ id = "Wave20", text = "Reach wave 20", stat = "wave", goal = 20 },
		{ id = "Kill3000", text = "Defeat 4,500 zombies", stat = "kills", goal = 4500 },
		{ id = "Bosses3", text = "Beat 3 bosses", stat = "bosses", goal = 3 },
		{ id = "Combo100", text = "Get a 140 kill combo", stat = "combo", goal = 140 }
	}
}

Daily.tierStars = { 1, 1, 2, 3, 4 }

Daily.goalVersion = 2
Daily.oldGoals = {
	Kill100 = 100,
	Kill300 = 300,
	Kill1500 = 1500,
	Kill3000 = 3000,
	Combo25 = 25,
	Combo50 = 50,
	Combo100 = 100
}

function Daily.rescaleGoals(items, p, p2)
	local v = false

	for _, item in items do
		local v2 = p[item.id]
		local v3 = p2[item.id]

		if not v2 or not v3 or v3 == v2.goal or item.claimed then
			continue
		end

		if not (item.progress > 0) then
			continue
		end

		item.progress = math.min(v2.goal, (math.ceil(item.progress * v2.goal / v3)))
		v = true
	end

	return v
end

Daily.questById = {}

for k, tier in Daily.tiers do
	for _, v in tier do
		v.tier = k
		v.stars = Daily.tierStars[k]
		Daily.questById[v.id] = v
	end
end

function Daily.groupOf(p)
	return p.group or p.stat
end

function Daily.playedSquad(p): boolean
	local counts = p.achievements and p.achievements.counts
	return counts ~= nil and (counts.squad or 0) >= 1
end

function Daily.freshChoices(items, p, p2)
	local v = {}
	local v2 = {}

	for _, item in items do
		if p2 and p2[item] then
			continue
		end

		local v3 = if p[Daily.groupOf(item)] then v else v2
		table.insert(v3, item)
	end

	return if #v2 > 0 then v2 else v
end

Daily.playGifts = {
	{ minutes = 2, money = 300 },
	{ minutes = 5, boosts = 1 },
	{ minutes = 10, money = 700, revives = 1 },
	{ minutes = 20, money = 1000 },
	{ minutes = 30, money = 1500, boosts = 1 },
	{ minutes = 45, crates = 1 },
	{ minutes = 60, money = 1500 },
	{
		minutes = 90,
		eggs = { Star = 1 }
	}
}

if Pets.on() then
	Daily.playGifts[4] = {
		minutes = 20,
		eggs = { Camp = 1 }
	}
	Daily.playGifts[7] = {
		minutes = 60,
		eggs = { Camp = 1 }
	}
end

return Daily