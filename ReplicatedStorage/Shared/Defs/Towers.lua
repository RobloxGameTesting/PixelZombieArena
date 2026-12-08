local RunService = game:GetService("RunService")

local Towers = {}
Towers.enabled = "studio"
Towers.hardEnabled = true
Towers.HARD_UNLOCK = 200
local TowerChunks = require(script.Parent.TowerChunks)
Towers.list = {
	{
		id = "Playground",
		name = "Jump Playground",
		rows = {
			"#..........................#",
			"#..........................#",
			"#..........................#",
			"#..........................#",
			"#..........G...............#",
			"#.......========...........#",
			"#..........................#",
			"#..........................#",
			"#====......................#",
			"#..........................#",
			"#..........................#",
			"#..........................#",
			"#..........................#",
			"#..........................#",
			"#................##........#",
			"#..........C.....##........#",
			"#.........====.............#",
			"#..........................#",
			"#..........................#",
			"#...====...................#",
			"#..........................#",
			"#..........................#",
			"#.........~~~~~~~~.........#",
			"#..........................#",
			"#..........................#",
			"#..................=====...#",
			"#..........................#",
			"#..........................#",
			"#...........=====..........#",
			"#..........................#",
			"#..........................#",
			"#....=====.................#",
			"#..........................#",
			"#..S.......................#",
			"############################",
			"############################"
		},
		movers = {
			{
				row = 12,
				from = 6,
				to = 13,
				width = 3,
				period = 5
			}
		}
	},
	{
		id = "gift2026",
		name = "Gift Tower",
		event = "Xmas2026",
		medalTitle = "Holiday 2026",
		cols = 20,
		seed = 20261204,
		order = TowerChunks.order,
		starChunk = 40,
		topStep = 400,
		checkpoints = { 50, 100, 150, 200, 250, 300, 350, 400 },
		milestones = {
			{
				step = 50,
				tokens = 30,
				costume = "hat_santa",
				name = "Santa Hat + 30 Gingerbread",
				next = "Santa Hat",
				icon = "wardrobe"
			},
			{
				step = 100,
				crate = "Frost",
				tokens = 50,
				name = "Frost Crate + 50 Gingerbread",
				next = "Frost Crate",
				icon = "frostCrate"
			},
			{ step = 150, tokens = 60, name = "60 Gingerbread", icon = "gingerbread" },
			{ step = 200, egg = "Star:3", name = "Frost Star Egg", icon = "icon_egg_Star3" },
			{ step = 250, tokens = 80, name = "80 Gingerbread", icon = "gingerbread" },
			{
				step = 300,
				crate = "Holiday",
				crateCount = 2,
				name = "2 Holiday Crates",
				icon = "holidayCrate"
			},
			{
				step = 350,
				crate = "Frost",
				tokens = 100,
				name = "Frost Crate + 100 Gingerbread",
				next = "Frost Crate",
				icon = "frostCrate"
			},
			{
				step = 400,
				costume = "hat_reindeer",
				tokens = 200,
				name = "Reindeer Antlers + 200 Gingerbread",
				next = "Reindeer Antlers",
				short = "Antlers",
				icon = "wardrobe"
			}
		}
	},
	{
		id = "gift2026_hard",
		name = "Gift Tower Hard",
		event = "Xmas2026",
		hard = true,
		hardOf = "gift2026",
		cols = 20,
		seed = 20261218,
		starChunk = 1e999,
		medalTitle = "Holiday 2026 Hard",
		checkpoints = { 50, 100, 150, 200, 250, 300, 350, 400 },
		milestones = {
			{ step = 50, tokens = 40, name = "40 Gingerbread", icon = "gingerbread" },
			{
				step = 100,
				crate = "Holiday",
				crateCount = 1,
				tokens = 60,
				name = "Holiday Crate + 60 Gingerbread",
				next = "Holiday Crate",
				icon = "holidayCrate"
			},
			{ step = 150, tokens = 80, name = "80 Gingerbread", icon = "gingerbread" },
			{
				step = 200,
				costume = "wings_ice_crystal",
				name = "Ice Crystal Wings",
				next = "Ice Crystal Wings",
				short = "Wings",
				icon = "wardrobe"
			},
			{
				step = 300,
				crate = "Holiday",
				crateCount = 2,
				name = "2 Holiday Crates",
				icon = "holidayCrate"
			},
			{
				step = 400,
				costume = "fx_blizzard",
				name = "Blizzard",
				next = "Blizzard",
				icon = "wardrobe"
			}
		}
	}
}

function Towers.rewardText(p)
	if typeof(p) == "table" and typeof(p.name) == "string" then
		return p.name
	end

	return "Tower Gift"
end

function Towers.nextText(p)
	if typeof(p) == "table" and typeof(p.next) == "string" then
		return p.next
	end

	return (Towers.rewardText(p))
end

Towers.crown = {
	{ costume = "hat_towercrown_gold", rank = 3, money = 15000, name = "Gold Tower Crown" },
	{ costume = "hat_towercrown", rank = 10, money = 15000, name = "Tower Crown" }
}

function Towers.crownState(p, p2: string)
	local crown

	if typeof(p) == "table" then
		crown = p.crown
	end

	if typeof(crown) == "string" then
		if p2 == "hat_towercrown" and (crown == "hat" or crown == "money") then
			return crown
		end

		return nil
	else
		if typeof(crown) ~= "table" then
			return nil
		end

		local v = crown[p2]
		return if v == "hat" or v == "money" then v else nil
	end
end

function Towers:applyCrowns(value: number, p)
	local result = {}

	if typeof(self) ~= "table" or typeof(value) ~= "number" or value < 1 then
		return result
	end

	for _, crown2 in Towers.crown do
		if not (value <= crown2.rank and Towers.crownState(self, crown2.costume) == nil) then
			continue
		end

		local crown = self.crown
		local crown3 = typeof(crown) == "string" and { hat_towercrown = crown }
			or typeof(crown) ~= "table" and {}
			or crown

		self.crown = crown3
		local kind = p[crown2.costume] and "money" or "hat"

		if kind == "hat" then
			p[crown2.costume] = true
		end

		crown3[crown2.costume] = kind
		table.insert(result, { crown = crown2, kind = kind })
	end

	return result
end

Towers.byId = {}

for _, item in Towers.list do
	Towers.byId[item.id] = item
end

function Towers.medals(p)
	local result = {}

	if typeof(p) ~= "table" then
		return result
	end

	for _, item in Towers.list do
		local v = p[item.id]
		local medal

		if typeof(v) == "table" then
			medal = v.medal
		end

		if item.medalTitle and typeof(medal) == "number" and medal >= 1 and medal <= 100 then
			table.insert(result, {
				id = item.id,
				title = item.medalTitle,
				name = item.name,
				rank = math.floor(medal)
			})
		end
	end

	return result
end

function Towers.on()
	local enabled = Towers.enabled

	if enabled == true then
		return true
	elseif enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

function Towers.hardOn()
	local hardEnabled = Towers.hardEnabled

	if hardEnabled == true then
		return true
	elseif hardEnabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

function Towers.hardOf(p: string?)
	for _, item in Towers.list do
		if item.hard and item.hardOf == p then
			return item.id
		end
	end

	return nil
end

function Towers.hasReward(data): boolean
	return typeof(data) == "table"
		and (data.tokens ~= nil or data.crate ~= nil or data.egg ~= nil or data.costume ~= nil)
end

return Towers