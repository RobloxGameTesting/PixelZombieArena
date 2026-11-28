local Holiday = {
	id = 2026,
	event = "Xmas2026",
	currency = "Gingerbread",
	icon = "gingerbread",
	match = {
		perWave = 1,
		matchCap = 30,
		hard = 1.5,
		squad = 1.25,
		dayCap = 120,
		giftEvery = 5
	},
	double = { from = 1797984000, to = 1798272000, scale = 2 },
	raid = { clear = 20, perDay = 3 },
	crate = { series = "Holiday", price = 160, dupTokens = 65 },
	shop = {},
	shopById = {}
}

for _, v in Holiday.shop do
	Holiday.shopById[v.id] = v
end

Holiday.missions = {
	daily = {
		{
			tokens = 10,
			xp = 100,
			first = "H_Play1",
			list = {
				{ id = "H_Play1", stat = "matches", goal = 1, text = "Reach wave 5" },
				{
					id = "H_Tower50",
					stat = "towerStep",
					goal = 50,
					text = "Climb 50 steps in the Gift Tower"
				},
				{ id = "H_Wave10", stat = "wave", goal = 10, text = "Reach wave 10" }
			}
		},
		{
			tokens = 20,
			xp = 150,
			first = "H_Play3",
			list = {
				{ id = "H_Play3", stat = "matches", goal = 3, text = "Reach wave 5 three times" },
				{
					id = "H_Squad2",
					stat = "squad",
					goal = 2,
					text = "Reach wave 5 in a squad twice (2+ players)"
				},
				{ id = "H_Wave20", stat = "wave", goal = 20, text = "Reach wave 20" }
			}
		},
		{
			tokens = 30,
			xp = 200,
			list = {
				{ id = "H_Wave35", stat = "wave", goal = 35, text = "Reach wave 35" },
				{
					id = "H_Raid1",
					stat = "raidClear",
					goal = 1,
					text = "Clear a raid",
					needsRaid = true
				},
				{ id = "H_Kills1500", stat = "kills", goal = 1500, text = "Defeat 1,500 zombies" }
			}
		}
	},
	once = {
		{
			id = "FirstMatch",
			stat = "wave",
			goal = 10,
			text = "Reach wave 10",
			crate = 1
		},
		{
			ladder = {
				{
					id = "E_Squad5",
					stat = "squad",
					goal = 5,
					text = "Reach wave 5 in a squad 5 times (2+ players)",
					tokens = 50,
					xp = 500
				},
				{
					id = "E_Squad15",
					stat = "squad",
					goal = 15,
					text = "Reach wave 5 in a squad 15 times (2+ players)",
					tokens = 100
				},
				{
					id = "E_Squad30",
					stat = "squad",
					goal = 30,
					text = "Reach wave 5 in a squad 30 times (2+ players)",
					crateSeries = "Frost",
					crateCount = 1
				}
			}
		},
		{
			ladder = {
				{
					id = "E_Wave30",
					stat = "wave",
					goal = 30,
					text = "Reach wave 30",
					tokens = 50,
					xp = 500,
					alt = "H_RaidPlay"
				},
				{
					id = "E_Wave40",
					stat = "wave",
					goal = 40,
					text = "Reach wave 40",
					tokens = 100
				},
				{
					id = "E_Wave50",
					stat = "wave",
					goal = 50,
					text = "Reach wave 50",
					crateSeries = "Frost",
					crateCount = 1
				}
			}
		},
		{
			ladder = {
				{
					id = "E_Daily15",
					stat = "dailyDone",
					goal = 15,
					text = "Finish 15 Gingerbread Missions",
					tokens = 50,
					xp = 500
				},
				{
					id = "E_Daily30",
					stat = "dailyDone",
					goal = 30,
					text = "Finish 30 Gingerbread Missions",
					tokens = 100
				},
				{
					id = "E_Daily50",
					stat = "dailyDone",
					goal = 50,
					text = "Finish 50 Gingerbread Missions",
					crateSeries = "Frost",
					crateCount = 1
				}
			}
		},
		{
			id = "H_Tower100",
			stat = "towerStep",
			goal = 100,
			text = "Reach step 100 in the Gift Tower",
			tokens = 100,
			xp = 500
		}
	},
	alt = {
		H_RaidPlay = {
			id = "H_RaidPlay",
			stat = "raidPlay",
			goal = 1,
			text = "Play a raid",
			tokens = 50,
			xp = 500
		}
	},
	rerolls = 1
}

Holiday.endMoney = 20

function Holiday.matchTokens(p: number, flag: boolean, p2: number, p3: number)
	local match = Holiday.match
	local v = math.max(0, (math.floor(p)))

	local v2 = (math.min(v, match.matchCap) + math.max(0, v - match.matchCap) // 2) * match.perWave

	if flag then
		v2 *= match.hard
	end

	if p2 >= 2 then
		v2 *= match.squad
	end

	return (math.floor(v2 * Holiday.doubleScale(p3) + 0.5))
end

function Holiday.doubleScale(p: number)
	local double = Holiday.double

	if double.from <= p and p < double.to then
		return double.scale
	end

	return 1
end

function Holiday.dayCap(p: number)
	return Holiday.match.dayCap * Holiday.doubleScale(p)
end

return Holiday