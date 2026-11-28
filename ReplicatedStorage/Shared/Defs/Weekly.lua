local Daily = require(script.Parent.Daily)

local Weekly = {}
Weekly.WEEK_DAYS = 7

function Weekly.weekOf(p: number?)
	return ((p or Daily.now()) // Daily.DAY_SECONDS - 1) // Weekly.WEEK_DAYS
end

function Weekly.weekEnds(p: number)
	return ((p + 1) * Weekly.WEEK_DAYS + 1) * Daily.DAY_SECONDS
end

Weekly.xpPerStar = 40

Weekly.tierStars = { 3, 4, 6 }
Weekly.perTier = 2
Weekly.tiers = {
	{
		{ id = "W_Play5", text = "Play 8 matches", stat = "matches", goal = 8 },
		{ id = "W_Kill1000", text = "Defeat 4,500 zombies", stat = "kills", goal = 4500 },
		{ id = "W_Waves40", text = "Survive 80 waves in total", stat = "waves", goal = 80 },
		{ id = "W_Gear100", text = "Use class skills 150 times", stat = "gear", goal = 150 }
	},
	{
		{
			id = "W_Runs10",
			text = "Reach wave 10 eight times",
			stat = "runs",
			minWave = 10,
			group = "matches",
			goal = 8
		},
		{ id = "W_Bosses3", text = "Survive 6 boss waves", stat = "bosses", goal = 6 },
		{
			id = "W_Maps2",
			text = "Play on 3 different maps",
			stat = "maps",
			goal = 3,
			needs = "maps"
		},
		{ id = "W_Drops8", text = "Grab 30 supply drops", stat = "drops", goal = 30 },
		{
			id = "W_RaidHead",
			text = "Reach the Kraken's head 6 times",
			stat = "raidHead",
			goal = 6,
			needs = "raid",
			group = "raid"
		}
	},
	{
		{
			id = "W_Wave25",
			text = "Reach wave 20 three times",
			stat = "runs",
			minWave = 20,
			group = "matches",
			goal = 3
		},
		{ id = "W_Kill6000", text = "Defeat 15,000 zombies", stat = "kills", goal = 15000 },
		{
			id = "W_Squad3",
			text = "Finish 4 squad matches (2+ players)",
			stat = "squad",
			goal = 4,
			needs = "squad"
		},
		{ id = "W_Waves200", text = "Survive 200 waves in total", stat = "waves", goal = 200 },
		{
			id = "W_Hard15",
			text = "Reach wave 20 on Hard",
			stat = "hardWave",
			goal = 20,
			needs = "hard"
		},
		{
			id = "W_RaidClear",
			text = "Clear the Kraken Raid 10 times",
			stat = "raidClears",
			goal = 10,
			needs = "raid",
			group = "raid"
		}
	}
}

Weekly.goalVersion = 2
Weekly.oldGoals = { W_Kill1000 = 3000, W_Kill6000 = 10000 }

Weekly.questById = {}

for k, tier in Weekly.tiers do
	for _, v in tier do
		v.tier = k
		v.stars = Weekly.tierStars[k]
		Weekly.questById[v.id] = v
	end
end

Weekly.bestStats = { wave = true, combo = true, hardWave = true }

return Weekly