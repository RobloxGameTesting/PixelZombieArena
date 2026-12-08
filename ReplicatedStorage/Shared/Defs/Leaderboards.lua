local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local shortNumber = require(ReplicatedStorage.Shared.Util.shortNumber)

local Leaderboards = {
	order = { "wave", "kills", "hard" },
	wave = {
		id = "wave",
		title = "Highest Wave",
		sign = "HIGHEST WAVE",
		icon = "trophy",
		column = "BEST WAVE",
		about = "Top 100 survivors by highest Normal wave reached"
	},
	kills = {
		id = "kills",
		title = "Zombie Kills",
		sign = "ZOMBIE KILLS",
		icon = "zombie",
		column = "KILLS",
		about = "Top 100 survivors by zombies killed"
	},
	hard = {
		id = "hard",
		title = "Hard Mode",
		sign = "HARD MODE",
		icon = "skull",
		column = "BEST WAVE",
		about = "Top 100 survivors by highest Hard Mode wave"
	},
	tower = {
		id = "tower",
		tower = true,
		title = "Gift Tower",
		sign = "GIFT TOWER",
		icon = "trophy",
		column = "STEPS",
		about = "Top 100 climbers by highest step on the Gift Tower"
	},
	towerHard = {
		id = "towerHard",
		tower = true,
		hard = true,
		title = "Gift Tower Hard",
		sign = "GIFT TOWER HARD",
		icon = "trophy",
		column = "STEPS",
		about = "Top 100 climbers by highest step on Hard"
	},
	squads = "season",
	squadsFrom = 2
}

Leaderboards.jointAllFrom = 3

function Leaderboards.jointIn(p: number, p2: string?): boolean
	if Leaderboards.squadsIn(p) then
		return p2 ~= nil or Leaderboards.jointAllFrom <= p
	end

	return false
end

function Leaderboards.squadsIn(p: number)
	if RunService:IsStudio() then
		if Workspace:GetAttribute("LeaderboardSquadsOff") == true then
			return false
		end

		if Workspace:GetAttribute("LeaderboardSquadsOn") == true then
			return true
		end
	end

	if Leaderboards.squads == true or Leaderboards.squads == false then
		return Leaderboards.squads
	end

	return Leaderboards.squadsFrom <= p
end

function Leaderboards.squadsOn()
	return Leaderboards.squadsIn(Leaderboards.seasonOf(Workspace:GetServerTimeNow()))
end

Leaderboards.mapBoardsSince = "Nov 15"

Leaderboards.mapBoards = { wave = true, hard = true }

Leaderboards.allMapsUntil = 2

function Leaderboards.allMapsIn(p: number): boolean
	return p <= Leaderboards.allMapsUntil
end

Leaderboards.mapMedals = true

Leaderboards.hallRotate = 15

local result = nil
function Leaderboards.maps()
	if result then
		return result
	end

	result = {}
	local Maps = require(script.Parent.Maps)

	for _, map in Maps do
		if not map.hidden then
			table.insert(result, {
				id = map.id,
				name = map.name or map.id
			})
		end
	end

	return result
end

function Leaderboards.mapIds()
	local ids = {}

	for k, v in Leaderboards.maps() do
		ids[k] = v.id
	end

	return ids
end

function Leaderboards.mapName(p)
	for _, v in Leaderboards.maps() do
		if v.id == p then
			return v.name
		end
	end

	return nil
end

function Leaderboards.isMap(value): boolean
	if typeof(value) ~= "string" then
		return false
	end

	for _, v in Leaderboards.maps() do
		if v.id == value then
			return true
		end
	end

	return false
end

Leaderboards.seasonStart = 1791504000
Leaderboards.seasonLength = 2419200

function Leaderboards.timeShift()
	if not RunService:IsStudio() then
		return 0
	end

	local leaderboardTimeShift = Workspace:GetAttribute("LeaderboardTimeShift")

	if typeof(leaderboardTimeShift) == "number" then
		return leaderboardTimeShift * 86400
	end

	return 0
end

function Leaderboards.seasonOf(p: number)
	return (math.max(
		1,
		math.floor((p + Leaderboards.timeShift() - Leaderboards.seasonStart) / Leaderboards.seasonLength) + 1
	))
end

function Leaderboards.seasonEnds(p: number)
	return Leaderboards.seasonStart + p * Leaderboards.seasonLength
end

function Leaderboards.secondsLeft(p: number, p2: number)
	return Leaderboards.seasonEnds(p) - (p2 + Leaderboards.timeShift())
end

Leaderboards.medals = {
	{
		id = "gold",
		upTo = 3,
		icon = "medalGold",
		name = "Gold",
		color = Color3.fromRGB(255, 208, 64)
	},
	{
		id = "silver",
		upTo = 10,
		icon = "medalSilver",
		name = "Silver",
		color = Color3.fromRGB(214, 226, 240)
	},
	{
		id = "bronze",
		upTo = 100,
		icon = "medalBronze",
		name = "Bronze",
		color = Color3.fromRGB(232, 150, 92)
	}
}

Leaderboards.medalById = {}

for _, medal in Leaderboards.medals do
	Leaderboards.medalById[medal.id] = medal
end

function Leaderboards.medalOf(p: number?)
	if not p or p < 1 then
		return nil
	end

	for _, medal in Leaderboards.medals do
		if p <= medal.upTo then
			return medal.id
		end
	end

	return nil
end

function Leaderboards.bestRank(options)
	local v = nil

	for _, v2 in options or {} do
		local v3 = typeof(v2) == "table" and v2.rank

		if typeof(v3) == "number" and v3 >= 1 and (not v or v3 < v) then
			v = v3
		end
	end

	return v
end

function Leaderboards.timeLeft(p: number)
	local v = math.max(0, (math.floor(p)))
	local v2 = v // 86400
	local v3 = v % 86400 // 3600
	local v4 = v % 3600 // 60

	if v2 > 0 then
		return `{v2}d {v3}h`
	end

	if v3 > 0 then
		return `{v3}h {v4}m`
	end

	return `{math.max(1, v4)}m`
end

function Leaderboards.format(p: string, p2: number, flag: boolean?)
	if p ~= "kills" then
		return (tostring(p2))
	end

	if flag and p2 >= 1000000000 then
		return shortNumber(p2)
	end

	if flag and p2 >= 1000000 then
		return string.format("%.1fM", math.floor(p2 / 100000) / 10)
	end

	if flag and p2 >= 100000 then
		return `{math.floor(p2 / 1000)}K`
	end

	return withCommas(p2)
end

Leaderboards.RAID_PREFIX = "raid:"

function Leaderboards.isRaid(value): boolean
	return typeof(value) == "string" and string.sub(value, 1, #Leaderboards.RAID_PREFIX) == Leaderboards.RAID_PREFIX
end

function Leaderboards.raidBoss(value)
	if Leaderboards.isRaid(value) then
		return (string.sub(value, #Leaderboards.RAID_PREFIX + 1))
	end

	return nil
end

function Leaderboards.raidBoard(p: string)
	return Leaderboards.RAID_PREFIX .. p
end

function Leaderboards.raidTime(value: number?)
	if typeof(value) ~= "number" or value ~= value or value < 0 then
		return "-"
	end

	local v = math.floor(value / 100)
	local v2 = v // 10
	local v3 = v2 // 60
	local v4 = string.format("%02d.%d", v2 % 60, v % 10)

	if v3 >= 60 then
		return string.format("%d:%02d:%s", v3 // 60, v3 % 60, v4)
	end

	return `{v3}:{v4}`
end

local v = {}
function Leaderboards.spec(id)
	if typeof(id) ~= "string" then
		return nil
	end

	if Leaderboards.isRaid(id) then
		if v[id] then
			return v[id]
		end

		local Raid = require(script.Parent.Raid)
		local boss = Raid.bossOf(Leaderboards.raidBoss(id))

		if not boss then
			return nil
		end

		local name = boss.name or boss.id
		local short = string.gsub(name, "^The ", "")
		local v2 = {
			id = id,
			raid = true,
			boss = boss.id,
			bossName = name,
			short = short,
			title = `{short} Raid`,
			sign = string.upper(name),
			icon = "skull",
			column = "TIME",
			about = `Top 100 teams by fastest {short} clear`
		}

		v[id] = v2
		return v2
	else
		local v2 = Leaderboards[id]

		if typeof(v2) == "table" and v2.hard and v2.tower then
			local Towers = require(script.Parent.Towers)

			if not Towers.hardOn() then
				return nil
			end
		end

		return if typeof(v2) == "table" and v2.id == id then v2 else nil
	end
end

function Leaderboards.valueText(p: string, p2: number, flag: boolean?)
	if Leaderboards.isRaid(p) then
		return Leaderboards.raidTime(p2)
	end

	return Leaderboards.format(p, p2, flag)
end

return Leaderboards