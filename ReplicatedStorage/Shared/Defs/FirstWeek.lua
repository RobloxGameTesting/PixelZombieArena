local RunService = game:GetService("RunService")

local withCommas = require(script.Parent.Parent.Util.withCommas)

local FirstWeek = {}
FirstWeek.enabled = true
FirstWeek.version = 1
FirstWeek.endDays = 21
FirstWeek.minWave = 5
FirstWeek.costume = "fg_scanner"
FirstWeek.costumeReady = true
FirstWeek.days = {
	{
		{
			id = "1-1",
			text = "Upgrade your guns 2 times",
			stat = "gunUpgrade",
			goal = 2,
			reward = { egg = "Camp" }
		},
		{
			id = "1-2",
			text = "Reach wave 15",
			stat = "wave",
			wave = 15,
			goal = 1,
			reward = { money = 2000 }
		}
	},
	{
		{
			id = "2-1",
			text = "Use your skills (Q · E · R) 30 times",
			stat = "skills",
			goal = 30,
			reward = { money = 1000 }
		},
		{
			id = "2-2",
			text = "Reach wave 20",
			stat = "wave",
			wave = 20,
			goal = 1,
			reward = { money = 3000 }
		}
	},
	{
		{
			id = "3-1",
			text = "Play 2 squad matches (wave 5)",
			stat = "squad",
			goal = 2,
			reward = { money = 1500 }
		},
		{
			id = "3-2",
			text = "Reach wave 35",
			stat = "wave",
			wave = 35,
			goal = 1,
			reward = { crate = 1 }
		}
	},
	{
		{
			id = "4-1",
			text = "Play a match as another class (wave 5)",
			stat = "otherClass",
			goal = 1,
			reward = { money = 1500 }
		},
		{
			id = "4-2",
			text = "Reach wave 25 in Hard Mode",
			stat = "hardWave",
			wave = 25,
			goal = 1,
			reward = { money = 8000 }
		}
	},
	{
		{
			id = "5-1",
			text = "Upgrade your skills 2 times",
			stat = "skillUpgrade",
			goal = 2,
			reward = { money = 1500 }
		},
		{
			id = "5-2",
			text = "Clear a raid",
			stat = "raid",
			goal = 1,
			reward = { crate = 1 }
		}
	},
	{
		{
			id = "6-1",
			text = "Finish 3 daily quests",
			stat = "dailyQuests",
			goal = 3,
			reward = { money = 2000 }
		},
		{
			id = "6-2",
			text = "Reach wave 35 in Hard Mode",
			stat = "hardWave",
			wave = 35,
			goal = 1,
			reward = { money = 15000 }
		}
	},
	{
		{
			id = "7-1",
			text = "Use your Ultimate 3 times",
			stat = "ult",
			goal = 3,
			reward = { costume = FirstWeek.costume }
		},
		{
			id = "7-2",
			text = "Reach wave 50",
			stat = "wave",
			wave = 50,
			goal = 1,
			reward = { crate = 1 }
		}
	}
}

FirstWeek.byId = {}
FirstWeek.list = {}

for k, day in FirstWeek.days do
	for k2, v in day do
		v.day = k
		v.index = k2
		FirstWeek.byId[v.id] = v
		table.insert(FirstWeek.list, v)
	end
end

function FirstWeek.on()
	local enabled = FirstWeek.enabled

	if enabled == "studio" then
		return RunService:IsStudio()
	end

	return enabled == true
end

function FirstWeek.newRecord()
	return {
		v = FirstWeek.version,
		days = 0,
		got = {},
		counts = {},
		base = {}
	}
end

function FirstWeek.rewardText(data)
	if data.egg then
		return "Camp Egg"
	end

	if data.boosts then
		if data.boosts == 1 then
			return "Diamond Boost"
		end

		return `{data.boosts} Diamond Boosts`
	elseif data.revives then
		if data.revives == 1 then
			return "Revive Ticket"
		end

		return `{data.revives} Revive Tickets`
	elseif data.crate then
		if data.crate == 1 then
			return "Season Crate"
		end

		return `{data.crate} Season Crates`
	else
		if data.costume then
			return "7-Day Quest reward"
		end

		if data.money then
			return `+{withCommas(data.money)} Money`
		end

		return ""
	end
end

return FirstWeek