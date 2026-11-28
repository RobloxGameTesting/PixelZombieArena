local RunService = game:GetService("RunService")

local Towers = {}
Towers.enabled = "studio"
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

return Towers