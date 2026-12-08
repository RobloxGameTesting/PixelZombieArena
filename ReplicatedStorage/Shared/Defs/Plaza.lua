local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)

local camp = true

if game then
	local RunService = game:GetService("RunService")

	if RunService:IsStudio() then
		camp = workspace:GetAttribute("CampV2Off") ~= true
	end
end

local v

if game then
	local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
	v = Pets.on()
else
	v = true
end

local v2 = v and 180 or 0
local v3

if game then
	local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
	v3 = Raid.on()
else
	v3 = false
end

local v4 = v3 and 535 or 520
local v5 = v3 and 60 or 70
local v6 = v3 and -70 or -25
local band

if game then
	local RunService = game:GetService("RunService")
	band = not RunService:IsStudio() or workspace:GetAttribute("CampBandOff") ~= true
else
	band = false
end

local v7 = band and 220 or 0
local front2 = math.round(v7 * 0.633) + 340

local v8 = -720 - v2
local v9 = v3 and 114 or 0
local v10 = v9 + 786

local v11 = v7 + 340

local minX = -1400 - v2

local v12 = -1000 - v2

local function decideSquadsLayout()
	if not game or typeof(Leaderboards.squadsOn) ~= "function" then
		return false
	end

	local RunService = game:GetService("RunService")
	local Workspace = game:GetService("Workspace")

	if typeof(RunService.IsServer) ~= "function" or not RunService:IsRunning() then
		return Leaderboards.squadsOn()
	end

	if RunService:IsServer() then
		local squadsOn = Leaderboards.squadsOn()
		Workspace:SetAttribute("HallSquadsLayout", squadsOn)
		return squadsOn
	else
		local hallSquadsLayout = Workspace:GetAttribute("HallSquadsLayout")
		local v13 = os.clock() + 5

		while hallSquadsLayout == nil and os.clock() < v13 do
			task.wait(0.1)
			hallSquadsLayout = Workspace:GetAttribute("HallSquadsLayout")
		end

		if typeof(hallSquadsLayout) == "boolean" then
			return hallSquadsLayout
		end

		return Leaderboards.squadsOn()
	end
end

local squadsLayout = decideSquadsLayout()
local maxX = squadsLayout and 480 or 460
local v13 = v7 + 880

local v14 = v11 + 20
local v15 = squadsLayout and 330 or 260
local v16 = v7 + 760

local v17 = v16 + 8

local v18 = v16 + 80
local v19 = squadsLayout and 455 or 425
local v20 = { wave = true, hard = true }
local v21 = v16 - 254 + 40
local v22 = v7 + 290
local v23 = v7 + 310

local v24 = {
	minX = minX,
	minY = v3 and -680 or -600,
	maxX = v3 and 1616 or 786,
	maxY = v13
}

local walls = {}
local function wall(p: number, p2: number, p3: number, p4: number) -- 3 equivalent calls inferred from this helper
	table.insert(walls, {
		x = (p + p3) / 2,
		y = (p2 + p4) / 2,
		w = p3 - p,
		h = p4 - p2
	})
end

wall(v8 - 30, v11, -70, v11 + 24) -- inferred equivalent call
local v25 = v10 + 30
local v26 = v11 + 24
table.insert(walls, {
	x = (v25 + 70) / 2,
	y = (v11 + v26) / 2,
	w = v25 - 70,
	h = v26 - v11
})

wall(-maxX - 30, v11, -maxX, v13 + 30) -- inferred equivalent call
wall(maxX, v11, maxX + 30, v13 + 30) -- inferred equivalent call

local v27 = minX - 30
table.insert(walls, {
	x = (v27 + -475) / 2,
	y = -427,
	w = -475 - v27,
	h = 406
})

if v3 then
	table.insert(walls, { x = 560.5, y = -467, w = 171, h = 486 })
	table.insert(walls, { x = 668, y = -236, w = 44, h = 24 })
	table.insert(walls, { x = 1198, y = -236, w = 836, h = 24 })
	table.insert(walls, {
		x = (v10 + 1616) / 2,
		y = (v13 + -224) / 2,
		w = 1616 - v10,
		h = v13 - -224
	})
	table.insert(walls, { x = 1601, y = -479, w = 30, h = 462 })

	local v28 = minX - 30
	table.insert(walls, {
		x = (v28 + 475) / 2,
		y = -655,
		w = 475 - v28,
		h = 110
	})
else
	table.insert(walls, { x = 645.5, y = -427, w = 341, h = 406 })
end

local v28 = minX - 30
local v29 = v8 - 30
table.insert(walls, {
	x = (v28 + v29) / 2,
	y = -179,
	w = v29 - v28,
	h = 90
})

local v30 = minX - 30
local v31 = v8 - 30
local v32 = v13 + 30
table.insert(walls, {
	x = (v30 + v31) / 2,
	y = (v32 + 400) / 2,
	w = v31 - v30,
	h = v32 - 400
})

local v43 = v8 - 30
table.insert(walls, {
	x = (v43 + v8) / 2,
	y = -67,
	w = v8 - v43,
	h = 314
})

local v44 = v8 - 30
local v45 = math.max(v11 + 24, 430)
table.insert(walls, {
	x = (v44 + v8) / 2,
	y = (v45 + 230) / 2,
	w = v8 - v44,
	h = v45 - 230
})

local border = {
	topWall = { minX = -520, maxX = 520 },
	postRows = {
		{ x = -490, fromY = -600, toY = -230 },
		{ x = 490, fromY = -600, toY = -230 },
		{
			x = v8 - 15,
			fromY = -230,
			toY = 90
		},
		{
			x = v8 - 15,
			fromY = 230,
			toY = math.max(v11, 400) + 18
		},
		{
			x = v10 + 15,
			fromY = -230,
			toY = v11 + 18
		},
		{
			x = minX - 15,
			fromY = -140,
			toY = 418
		},
		{
			x = -maxX - 15,
			fromY = v11 + 18,
			toY = v13 + 18
		},
		{
			x = maxX + 15,
			fromY = v11 + 18,
			toY = v13 + 18
		}
	},
	frontFences = {
		{
			name = "yardLeft",
			x1 = v8 - 30,
			x2 = -490,
			y = -230
		},
		{ name = "yardRight", x1 = 490, x2 = 816, y = -230 },
		{
			name = "rangeTop",
			x1 = minX - 30,
			x2 = v8 - 30,
			y = -140
		},
		{
			name = "rangeBottom",
			x1 = minX - 30,
			x2 = v8 - 30,
			y = 418
		},
		{
			name = "plazaLeft",
			x1 = v8 - 30,
			x2 = -92,
			y = v11 + 18
		},
		{
			name = "plazaRight",
			x1 = 92,
			x2 = v10 + 30,
			y = v11 + 18
		},
		{
			name = "hall",
			x1 = -maxX - 30,
			x2 = maxX + 30,
			y = v13 + 18
		}
	},
	outside = {
		{
			minX = minX - 30,
			minY = -630,
			maxX = -505,
			maxY = -248
		},
		{ minX = 505, minY = -630, maxX = 816, maxY = -248 },
		{
			minX = minX - 30,
			minY = -248,
			maxX = v8 - 30,
			maxY = -158
		},
		{
			minX = minX - 30,
			minY = 430,
			maxX = v8 - 30,
			maxY = v13 + 30
		},
		{
			minX = v8 - 30,
			minY = v11 + 30,
			maxX = -maxX - 30,
			maxY = v13 + 30
		},
		{
			minX = maxX + 30,
			minY = v11 + 30,
			maxX = v10 + 30,
			maxY = v13 + 30
		}
	},
	areas = {
		{ minX = -490, minY = -600, maxX = 490, maxY = -230 },
		{ minX = v8, minY = -230, maxX = v10, maxY = v11 },
		{ minX = minX, minY = -140, maxX = v8, maxY = 400 },
		{
			minX = -maxX,
			minY = v11,
			maxX = maxX,
			maxY = v13
		}
	}
}

local yard = { minX = 646, minY = -680, maxX = 1586, maxY = -248 }

if v3 then
	for _, frontFence in border.frontFences do
		if frontFence.name == "yardRight" then
			frontFence.x2 = 690
		end
	end

	table.insert(border.frontFences, { name = "heliport", x1 = 780, x2 = 1616, y = -230 })

	table.insert(border.frontFences, { name = "heliportTop", x1 = 616, x2 = 1616, y = -680 })

	for _, v48 in border.outside do
		if v48.minX == 505 and v48.minY == -630 then
			v48.maxX = 631
		end
	end

	table.insert(border.outside, {
		minX = v10 + 30,
		minY = -248,
		maxX = 1616,
		maxY = v13 + 30
	})

	table.insert(border.postRows, { x = 631, fromY = -680, toY = -230 })
	table.insert(border.postRows, { x = 1601, fromY = -680, toY = -230 })
	table.insert(border.areas, yard)
end

local zones = {}
local gates = {}
local props = {
	{
		kind = "ClassHall",
		x = 230,
		y = -90,
		w = 260,
		h = 180
	},
	{
		kind = "ClassHallStep",
		x = 168,
		y = 13,
		w = 18,
		h = 26
	},
	{
		kind = "ClassHallStep",
		x = 292,
		y = 13,
		w = 18,
		h = 26
	},
	{
		kind = "ClassHallFlag",
		x = 78,
		y = -35,
		w = 16,
		h = 10
	},
	{
		kind = "ClassHallFlag",
		x = 382,
		y = -35,
		w = 16,
		h = 10,
		mirror = true
	},
	{
		kind = "ClassHallTurret",
		x = 120,
		y = 18,
		w = 32,
		h = 16,
		mirror = true
	},
	{
		kind = "ClassHallDummy",
		x = 340,
		y = 18,
		w = 32,
		h = 16
	},
	{
		kind = "GunContainer",
		x = -330,
		y = -130,
		w = 200,
		h = 130
	},
	{
		kind = "Workbench",
		x = -520,
		y = 40,
		w = 160,
		h = 80
	},
	{
		kind = "QuestBoard",
		x = v4,
		y = v6 - v5 / 2,
		w = v3 and 98 or 120,
		h = v5,
		sprite = v3 and "camp_QuestBoard_A10" or nil
	},
	{
		kind = "TailorTent",
		x = v9 + 680,
		y = 55,
		w = 180,
		h = 130
	},
	{
		kind = "Crates",
		x = 80,
		y = -160,
		w = 40,
		h = 44
	},
	{
		kind = "Crates",
		x = 80,
		y = -115,
		w = 40,
		h = 44
	},
	{
		kind = "Planter",
		x = 400,
		y = -70,
		w = 70,
		h = 20
	},
	{
		kind = "Crates",
		x = -455,
		y = -150,
		w = 40,
		h = 44
	},
	{
		kind = "Campfire",
		x = -340,
		y = 232,
		w = 56,
		h = 44
	},
	{
		kind = "Table",
		x = 360,
		y = 232,
		w = 46,
		h = 124
	},
	{
		kind = "Tower",
		x = -490,
		y = -250,
		w = 110,
		h = 46
	},
	{
		kind = "Tower",
		x = 490,
		y = -250,
		w = 110,
		h = 46
	},
	{
		kind = "Tree",
		x = -600,
		y = -120,
		w = 26,
		h = 20
	},
	{
		kind = "Tree",
		x = -666,
		y = 268,
		w = 26,
		h = 20
	},
	{
		kind = "Tree",
		x = 700,
		y = -110,
		w = 26,
		h = 20,
		mirror = true
	},
	{
		kind = "Tree",
		x = v9 + 750,
		y = 326,
		w = 26,
		h = 20,
		mirror = true
	}
}

if v3 then
	for k, v52 in props do
		if v52.kind == "Tree" and v52.x == 700 and v52.y == -110 then
			table.remove(props, k)
			break
		end
	end
end

local v51 = { 5, 1, 80, 63 }

local team2 = {
	sideDx = 115,
	sideDy = 8,
	frontDy = 100,
	front = {
		{ 0 },
		{ -75, 75 },
		{ 0 },
		{ -70, 70 }
	},
	plinthW = 52,
	frontDepth = 60,
	plinthFoot = 6,
	cameraZone = { minX = 1270, maxX = 1586, minY = -640, maxY = -280 },
	cameraFit = {
		topMargin = 16,
		feetFromBottom = { pc = 0.22, touch = 0.16 }
	}
}

local v53 = {
	{
		heliX = 800,
		heliY = -460,
		padX = 800,
		padY = -395,
		frontX = 922,
		frontY = -402
	},
	{
		heliX = 1120,
		heliY = -460,
		padX = 1120,
		padY = -395,
		frontX = 998,
		frontY = -402
	}
}
local raid

if v3 then
	local pads = {}

	for k, v56 in v53 do
		local heliX = v56.heliX
		local heliY = v56.heliY
		local minX2 = heliX + (v51[1] - 61) * (20 / 9)
		local maxX2 = heliX + (v51[3] - 61) * (20 / 9)
		local minY = heliY + (v51[2] - 63) * (20 / 9)
		pads[k] = {
			id = k,
			pad = { x = v56.padX, y = v56.padY, w = 150, h = 110 },
			front = { x = v56.frontX, y = v56.frontY },
			landing = { x = heliX, y = heliY },
			heli = {
				x = heliX,
				y = heliY,
				w = 271.11111111111114,
				h = 1280 / 9,
				block = { minX = minX2, maxX = maxX2, minY = minY, maxY = heliY },
				inside = {
					x = heliX - 20,
					y = heliY - 60
				}
			}
		}
	end

	raid = {
		pads = pads,
		pad = pads[1].pad,
		front = pads[1].front,
		landing = pads[1].landing,
		heli = pads[1].heli,
		board = {
			x = 960,
			y = -348,
			w = 92,
			h = 40,
			artH = 117
		},
		ranks = {
			x = 1420,
			y = -547,
			w = 166,
			h = 254,
			artH = 254
		},
		team = team2,
		gate = { x = 735, y = -224, w = 90 },
		yard = yard
	}

	for _, v56 in pads do
		local block = v56.heli.block
		table.insert(props, {
			kind = "Heli",
			pad = v56.id,
			x = (block.minX + block.maxX) / 2,
			y = (block.minY + block.maxY) / 2,
			w = block.maxX - block.minX,
			h = block.maxY - block.minY
		})
	end

	table.insert(props, {
		kind = "RaidBoard",
		x = raid.board.x,
		y = raid.board.y,
		w = raid.board.w,
		h = raid.board.h
	})
	table.insert(props, {
		kind = "RaidRanks",
		x = raid.ranks.x,
		y = raid.ranks.y,
		w = raid.ranks.w,
		h = raid.ranks.h
	})
	table.insert(props, {
		kind = "Barrel",
		x = 960,
		y = -650,
		w = 30,
		h = 18,
		color = "red"
	})
	table.insert(props, {
		kind = "WindSock",
		x = 1560,
		y = -290,
		w = 16,
		h = 10
	})
	table.insert(props, {
		kind = "Searchlight",
		x = 680,
		y = -655,
		w = 28,
		h = 18
	})
else
	raid = nil
end

local benchSeats = {}
local function benchPair(p: number, p2: number, p3: number, p4: number)
	for _, v56 in { -1, 1 } do
		local v57 = p + v56 * p3

		table.insert(props, {
			kind = "Bench",
			x = v57,
			y = p2,
			w = 32,
			h = p4,
			vertical = true,
			under = true
		})

		for _, v58 in { -34, 34 } do
			table.insert(benchSeats, {
				x = v57,
				y = p2 + v58,
				facing = -v56,
				standX = v57 + v56 * 36
			})
		end
	end
end
benchPair(-340, 232, 98, 128)

benchPair(360, 232, 49, 124)

local hall = {
	minX = -maxX,
	maxX = maxX,
	top = v11,
	bottom = v13,
	gate = { x = 0, y = v14 },
	boards = {},
	plinthWidth = 58,
	bunting = {
		y = v11 - 14,
		from = 116,
		left = v8,
		right = v10
	}
}

local interactables = {}

for k, v58 in Leaderboards.order do
	local v59 = (k - (#Leaderboards.order + 1) / 2) * v15
	local leaderboard = Leaderboards[v58]
	local v60 = {
		id = v58,
		x = v59,
		y = v16,
		champion = {
			x = v59 + -95,
			y = v17
		}
	}
	table.insert(hall.boards, v60)
	table.insert(props, {
		kind = "HallBoard",
		x = v59,
		y = v16 - 127,
		w = 166,
		h = 254
	})

	local champions = {
		{
			x = v59 + -95,
			y = v17,
			w = 58,
			kind = "side"
		}
	}

	if squadsLayout and (Leaderboards.mapBoards or v20)[v58] then
		local v62 = v59 < 0 and -1 or v59 > 0 and 1 or -1
		local function side(p: number) -- 7 equivalent calls inferred from this helper
			return {
				x = v59 + p * v62 * 113,
				y = v17,
				w = 58,
				kind = "side"
			}
		end

		local function front(p: number) -- 3 equivalent calls inferred from this helper
			return {
				x = v59 + p * v62,
				y = v18,
				w = 58,
				kind = "front"
			}
		end

		v60.spotsByCount = {
			{ side(1) }, -- inferred equivalent call
			{ side(1), side(-1) }, -- inferred equivalent call
			{ side(1), side(-1), front(0) }, -- inferred equivalent call
			{ side(1), side(-1), front(36), front(-36) } -- inferred equivalent call
		}

		champions = v60.spotsByCount[4]
		v60.champions = champions
		v60.champion = { x = champions[1].x, y = champions[1].y }
	end

	local v62 = champions[1]
	table.insert(props, {
		kind = "HallPlinth",
		x = v62.x,
		y = v62.y - 55,
		w = v62.w,
		h = 110
	})

	if not leaderboard.locked then
		table.insert(interactables, {
			id = "HallBoard_" .. v58,
			opens = "Leaderboard",
			tab = v58,
			icon = leaderboard.icon,
			prompt = "View Top 100",
			x = v59,
			y = v16 + 30,
			range = 110,
			promptY = v16 - 254 - 6 - (squadsLayout and (Leaderboards.mapBoards or v20)[v58] and 38 or 0)
		})
	end
end

for _, v58 in { -1, 1 } do
	table.insert(props, {
		kind = "HallGatePost",
		x = v58 * 92,
		y = v14 - 8,
		w = 46,
		h = 16
	})
end

table.insert(interactables, {
	id = "QuestBoard",
	opens = "Quests",
	icon = "missions",
	prompt = "View Quests",
	x = v4,
	y = v6 + 24,
	range = 100,
	promptY = v6 - (v3 and 100 or 118) - 4
})

if raid then
	table.insert(interactables, {
		id = "RaidBoard",
		opens = "RaidShop",
		icon = "trophy",
		prompt = "Raid Shop",
		x = raid.board.x,
		y = raid.board.y + raid.board.h / 2 + 24,
		range = 80,
		promptY = raid.board.y + raid.board.h / 2 - raid.board.artH - 10
	})

	table.insert(interactables, {
		id = "RaidRanks",
		opens = "Leaderboard",
		tab = "raid:Kraken",
		icon = "trophy",
		prompt = "View Top 100",
		x = raid.ranks.x,
		y = -400,
		range = 110,
		promptOnBoard = true,
		promptY = -464
	})
end

local v58 = -1300 - v2
local v59 = { -60, 60, 180, 300 }

local v60 = {
	{
		x = v58 - 40,
		y = 0
	},
	{
		x = v58 - 80,
		y = 60
	},
	{
		x = v58 - 40,
		y = 120
	},
	{
		x = v58 - 80,
		y = 180
	},
	{
		x = v58 - 40,
		y = 240
	}
}

local range = {
	enabled = true,
	targets = {},
	area = {
		minX = minX,
		minY = -140,
		maxX = v8 - 30,
		maxY = 400
	},
	entry = {
		x = v8 - 30 - 40,
		y = 160,
		aim = 3.141592653589793
	},
	camera = {
		x = -1060 - v2,
		y = 130,
		top = -175,
		bottom = v59[#v59] + 12
	}
}

if range.enabled then
	for _, v62 in v59 do
		table.insert(range.targets, { typeId = "TrainingDummy", radius = 18, x = v58, y = v62 })

		table.insert(props, {
			kind = "RangeTarget",
			x = v58,
			y = v62 - 8,
			w = 36,
			h = 16
		})
	end

	for _, v62 in v60 do
		table.insert(range.targets, {
			typeId = "SmallDummy",
			radius = 12,
			x = v62.x,
			y = v62.y,
			small = true
		})

		table.insert(props, {
			kind = "RangeSmall",
			x = v62.x,
			y = v62.y - 6,
			w = 24,
			h = 12
		})
	end
end

local npcs = {
	{
		id = "Gunsmith",
		name = "Gunsmith",
		opens = "Armory",
		prompt = "View Guns",
		greeting = "Fresh guns just came in!",
		x = -330,
		y = -45,
		facing = 1,
		look = {
			hair = "hair_short",
			hairColor = Color3.fromRGB(62, 58, 66),
			face = "face_cocky",
			outfit = "outfit_tactical",
			boots = "boots_combat",
			hat = "hat_cap"
		}
	},
	{
		id = "Mechanic",
		name = "Mechanic",
		opens = "UpgradeShop",
		prompt = "Open Upgrades",
		greeting = "Want stronger guns and skills?",
		x = -520,
		y = 102,
		range = 64,
		facing = 1,
		look = {
			hair = "hair_spiky",
			hairColor = Color3.fromRGB(214, 120, 52),
			face = "face_grin",
			outfit = "outfit_jacket",
			boots = "boots_rain",
			hat = "hat_beanie"
		}
	},
	{
		id = "Instructor",
		name = "Instructor",
		opens = "ClassShop",
		prompt = "View Classes",
		greeting = "Ready to learn a new trade?",
		x = 230,
		y = 38,
		facing = -1,
		look = {
			hair = "hair_ponytail",
			hairColor = Color3.fromRGB(58, 44, 36),
			face = "face_calm",
			outfit = "outfit_police",
			boots = "boots_long",
			hat = "hat_helmet"
		}
	},
	{
		id = "Tailor",
		name = "Tailor",
		opens = "Wardrobe",
		prompt = "Change Outfit",
		greeting = "Fancy a new look?",
		x = v9 + 680,
		y = 170,
		facing = -1,
		look = {
			hair = "hair_long",
			hairColor = Color3.fromRGB(255, 168, 200),
			face = "face_gentle",
			outfit = "outfit_biker",
			boots = "boots_long"
		}
	}
}

if v then
	table.insert(props, {
		kind = "PetDen",
		x = -705,
		y = -120,
		w = 140,
		h = 110
	})
	table.insert(props, {
		kind = "EggNest",
		x = -815,
		y = -15,
		w = 90,
		h = 44
	})
	table.insert(interactables, {
		id = "EggNest",
		opens = "Eggs",
		icon = "emoteLove",
		prompt = "Hatch Eggs",
		x = -815,
		y = -15,
		range = 70,
		promptY = -77
	})

	if game then
		local Pets = require(ReplicatedStorage.Shared.Defs.Pets)

		if Pets.bookOn() then
			table.insert(interactables, {
				id = "PetBook",
				opens = "Pets",
				tab = "book",
				icon = "emoteLove",
				prompt = "Pet Book",
				x = -742,
				y = -55,
				range = 52,
				promptY = -190
			})
		end
	else
		table.insert(interactables, {
			id = "PetBook",
			opens = "Pets",
			tab = "book",
			icon = "emoteLove",
			prompt = "Pet Book",
			x = -742,
			y = -55,
			range = 52,
			promptY = -190
		})
	end

	table.insert(npcs, {
		id = "PetKeeper",
		name = "Pet Keeper",
		opens = "Pets",
		prompt = "My Pets",
		greeting = "Want a little buddy? Hatch an egg!",
		x = -665,
		y = -30,
		range = 80,
		facing = -1,
		look = {
			hair = "hair_swept",
			hairColor = Color3.fromRGB(250, 214, 120),
			face = "face_fierce",
			eyeColor = Color3.fromRGB(242, 172, 64),
			outfit = "outfit_jacket",
			top = "top_jacket",
			bottom = "bottom_ranger",
			boots = "boots_fur"
		},
		pet = { id = "Puppy", dx = 26, dy = 4, facing = -1 }
	})
end

local eventHall

if band then
	local v64 = front2 + 40

	table.insert(props, {
		kind = "EventSleigh",
		x = -350,
		y = front2 - 26,
		w = 147,
		h = 40
	})
	table.insert(props, {
		kind = "EventTree",
		x = -420,
		y = front2 - 42,
		w = 40,
		h = 16
	})

	eventHall = {
		x = -350,
		front = front2,
		host = { x = -350, y = v64 },
		snow = { x = -328, y = 535, w = 364, h = 124 }
	}

	eventHall.sign = {
		kind = "EventSign",
		x = -245,
		y = 494,
		w = 72,
		h = 12
	}
	eventHall.gifts = {
		kind = "EventGifts",
		x = -350,
		y = v64,
		w = 80,
		h = 20
	}
	table.insert(interactables, {
		id = "EventHall",
		opens = "EventHall",
		icon = "events",
		prompt = "Coming Soon",
		livePrompt = "Holiday Event",
		x = -245,
		y = 500,
		range = 100,
		promptY = 340
	})

	table.insert(npcs, {
		id = "EventHost",
		name = "Event Host",
		event = "Xmas2026",
		opens = "HolidayShop",
		icon = "shopBasket",
		prompt = "Gift Tower & Shop",
		greeting = "Merry Christmas! Want to climb the Gift Tower?",
		x = -230,
		y = front2 - 8,
		facing = -1,
		pet = { id = "JingleFawn", dx = 38, dy = 4, facing = -1 },
		look = {
			hair = "hair_long",
			hairColor = Color3.fromRGB(255, 236, 214),
			face = "face_gentle",
			top = "top_santa",
			bottom = "bottom_santaskirt",
			boots = "boots_santa",
			hat = "hat_santa",
			cape = "cape_holiday"
		}
	})

	table.insert(props, {
		kind = "CratePile",
		x = 380,
		y = front2 - 6 - 27,
		w = 104,
		h = 54
	})

	table.insert(props, {
		kind = "CratePileTop",
		x = 380,
		y = front2 - 60 - 18,
		w = 52,
		h = 36
	})
	table.insert(npcs, {
		id = "CrateKeeper",
		name = "Crate Keeper",
		opens = "Crates",
		tab = "CrateKeeper",
		icon = "crate",
		prompt = "Open Crates",
		greeting = "Got crates? Let's crack 'em open!",
		x = 290,
		y = front2 - 8,
		facing = 1,
		look = {
			hair = "hair_fluffy",
			hairColor = Color3.fromRGB(125, 84, 58),
			face = "face_basic",
			eyeColor = Color3.fromRGB(104, 160, 255),
			top = "top_everyday",
			topColor = Color3.fromRGB(64, 62, 78),
			bottom = "bottom_everyday",
			bottomColor = Color3.fromRGB(79, 86, 128),
			boots = "shoes_everyday"
		}
	})
end

for _, v64 in npcs do
	if not v64.event then
		table.insert(props, {
			kind = "Npc",
			x = v64.x,
			y = v64.y,
			w = 30,
			h = 20
		})
	end

	if not v64.pet or v64.event then
		continue
	end

	table.insert(props, {
		kind = "PetDog",
		x = v64.x + v64.pet.dx,
		y = v64.y + v64.pet.dy,
		w = 18,
		h = 10
	})
end

if camp then
	table.insert(props, {
		kind = "Mannequin",
		x = 740 + v9,
		y = 177,
		w = 32,
		h = 14
	})
end

local v64 = v10 - 72

table.insert(props, {
	kind = "ClanHall",
	x = v64,
	y = 366.5,
	w = 144,
	h = 171
})

for k, v65 in props do
	if v65.kind == "Tree" and v65.x == v9 + 750 and v65.y == 326 then
		table.remove(props, k)
		break
	end
end

table.insert(interactables, {
	id = "ClanHall",
	opens = "ClanHallSoon",
	icon = "shield",
	prompt = "Clan Hall",
	x = v64,
	y = 462,
	range = 70,
	promptY = 325
})

table.insert(npcs, {
	id = "ClanKeeper",
	name = "Clan Keeper",
	opens = "ClanKeeperSoon",
	icon = "shield",
	prompt = "Clans",
	greeting = "Clans are coming soon!",
	lines = { "The Clan Hall isn't open yet.", "Team up with your friends and get ready!" },
	x = v64 - 86,
	y = 461,
	range = 80,
	facing = -1,
	look = game and {
		hair = "hair_shadowbangs",
		hairColor = Color3.fromRGB(221, 237, 242),
		face = "face_sassy",
		eyeColor = Color3.fromRGB(240, 82, 82),
		skinColor = Color3.fromRGB(255, 232, 216),
		outfit = "outfit_tactical",
		top = "dress_maid",
		bottom = "bottom_tactical",
		boots = "shoes_everyday",
		hat = "hat_bunnyears",
		extra = "wings_mini_angel",
		effect = "fx_hearts"
	} or {}
})

for k, v65 in { -330, -110, 110, 330 } do
	zones[k] = {
		x = v65,
		y = -322,
		w = 150,
		h = 110,
		seats = {
			{
				x = v65 - 30,
				y = -507,
				facing = 1
			},
			{
				x = v65 + 30,
				y = -507,
				facing = -1
			},
			{
				x = v65 - 30,
				y = -441,
				facing = 1
			},
			{
				x = v65 + 30,
				y = -441,
				facing = -1
			}
		}
	}

	gates[k] = { x = v65, y = -600, w = 150 }
	table.insert(props, {
		kind = "Truck",
		zone = k,
		x = v65,
		y = -485,
		w = 119,
		h = 226
	})
end

local decor = {
	{ kind = "Lamp", x = -160, y = v23 },
	{ kind = "Lamp", x = 160, y = v23, mirror = true },
	{ kind = "Lamp", x = -470, y = -60 },
	{ kind = "Lamp", x = 560, y = 315, mirror = true },
	{ kind = "Lamp", x = 420, y = -120, mirror = true },
	{ kind = "Flowers", x = -660, y = -190 },
	{ kind = "Flowers", x = -680, y = 30 },
	{ kind = "Flowers", x = 650, y = -190 },
	{ kind = "Flowers", x = 660, y = 300 },
	{
		kind = "Lamp",
		x = -v19,
		y = v13 - 35
	},
	{
		kind = "Lamp",
		x = v19,
		y = v13 - 35,
		mirror = true
	},
	{
		kind = "Flowers",
		x = -425,
		y = 450 + v7
	},
	{
		kind = "Flowers",
		x = 425,
		y = 450 + v7
	},
	{
		kind = "Flowers",
		x = -425,
		y = 640 + v7
	},
	{
		kind = "Flowers",
		x = 425,
		y = 640 + v7
	}
}

if range.enabled then
	table.insert(decor, {
		kind = "RangeSign",
		x = (minX + v8 - 30) / 2,
		y = -136
	})
end

if eventHall then
	table.insert(decor, eventHall.sign)
	table.insert(decor, eventHall.gifts)
end

if raid then
	table.insert(decor, { kind = "RaidArch", x = raid.gate.x, y = raid.gate.y, w = raid.gate.w })
end

if v3 then
	for k, v67 in decor do
		if v67.kind == "Flowers" and v67.x == 650 and v67.y == -190 then
			table.remove(decor, k)
			break
		end
	end
end

for _, v66 in decor do
	if v66.kind == "Lamp" then
		table.insert(props, {
			kind = "Post",
			x = v66.x,
			y = v66.y - 5,
			w = 18,
			h = 10
		})
	end
end

local function zone(kind: string, p: number, p2: number, p3: number, p4: number) -- 4 equivalent calls inferred from this helper
	return {
		kind = kind,
		x = (p + p3) / 2,
		y = (p2 + p4) / 2,
		w = p3 - p,
		h = p4 - p2
	}
end

local Plaza = {
	name = "Survivor Camp",
	theme = "Plaza",
	camp2Live = true,
	camp2 = camp,
	layout = (band and "A11" or v3 and "A10" or v and "A9" or "A8") .. (squadsLayout and "S" or ""),
	squadsLayout = squadsLayout,
	layoutFallback = squadsLayout and (band and "A11" or v3 and "A10" or v and "A9" or "A8") or nil,
	band = band,
	eventHall = eventHall,
	raid = raid,
	campTop = -600,
	bounds = v24,
	world = v24,
	plazaBottom = v11,
	walls = walls,
	border = border,
	props = props,
	zones = zones,
	gates = gates,
	npcs = npcs,
	interactables = interactables,
	hall = hall,
	range = range,
	benchSeats = benchSeats,
	spawn = { x = -70, y = -115 },
	merchant = {
		x = -630,
		y = 300,
		facing = 1,
		range = 100,
		front = { x = -548, y = 306 }
	},
	pixelSpawn = { x = -70, y = -115 },
	padsFront = { x = 0, y = -212, jitter = 70 },
	spawnJitter = 90,
	ground = 0,
	decor = 0
}
local v66 = {
	kind = "Stone",
	x = (v8 + v10) / 2,
	y = (v11 + -230) / 2,
	w = v10 - v8,
	h = v11 - -230
}
local v67 = {
	kind = "Grass",
	x = (v8 + -454) / 2,
	y = -138,
	w = -454 - v8,
	h = 176
}
local v68 = {
	kind = "Grass",
	x = (v8 + -612) / 2,
	y = 20,
	w = -612 - v8,
	h = 140
}

local v69 = 336 + v7
local v70 = {
	kind = "Grass",
	x = (v8 + -612) / 2,
	y = (v69 + 230) / 2,
	w = -612 - v8,
	h = v69 - 230
}

local v71 = zone("Grass", 612, 210, v10, 336 + v7) -- inferred equivalent call
local v72 = {
	kind = "Stone",
	x = (v12 + v8) / 2,
	y = 130,
	w = v8 - v12,
	h = 540
}
local v73 = {
	kind = "Dirt",
	x = (minX + v12) / 2,
	y = 130,
	w = v12 - minX,
	h = 540
}
local v74 = {
	kind = "Stone",
	x = 0,
	y = (v11 + v13) / 2,
	w = 780,
	h = v13 - v11
}

local v75 = zone("Grass", -maxX, v11 + 24, -390, v13) -- inferred equivalent call
Plaza.ground = {
	v66,
	{
		kind = "Asphalt",
		x = 0,
		y = -415,
		w = 980,
		h = 370
	},
	{
		kind = "Asphalt",
		x = -314.5,
		y = -148.5,
		w = 279,
		h = 167
	},
	{
		kind = "Asphalt",
		x = 245.5,
		y = -116,
		w = 409,
		h = 232
	},
	v67,
	v68,
	v70,
	{
		kind = "Grass",
		x = 698,
		y = -125,
		w = 176,
		h = 202
	},
	v71,
	v72,
	v73,
	v74,
	v75,
	zone("Grass", 390, v11 + 24, maxX, v13), -- inferred equivalent call
	{
		kind = "Carpet",
		x = 0,
		y = (v22 + v21) / 2,
		w = 116,
		h = v21 - v22
	}
}

Plaza.decor = decor

if raid then
	for k, v77 in Plaza.ground do
		if v77.kind == "Grass" and v77.x == 698 and v77.y == -125 then
			table.remove(Plaza.ground, k)
			break
		end
	end

	local ground = Plaza.ground
	table.insert(ground, zone("Asphalt", yard.minX, yard.minY, yard.maxX, yard.maxY)) -- inferred equivalent call
	table.insert(Plaza.ground, {
		kind = "Grass",
		x = (790 + v10) / 2,
		y = -125,
		w = v10 - 790,
		h = 202
	})
end

function Plaza.hallSpots(p: string, p2: number)
	for _, board in hall.boards do
		if board.id == p then
			if board.spotsByCount then
				return board.spotsByCount[math.clamp(math.floor(p2), 1, 4)]
			end

			return {
				{ x = board.champion.x, y = board.champion.y, w = 58, kind = "side" }
			}
		end
	end

	return {}
end

function Plaza.hallSolids(p: string, p2: number)
	local result = {}

	for k, v77 in Plaza.hallSpots(p, p2) do
		if not (k > 1) then
			continue
		end

		local v78 = v77.kind == "front" and 70 or 110
		table.insert(result, {
			kind = "HallPlinth",
			x = v77.x,
			y = v77.y - v78 / 2,
			w = v77.w,
			h = v78
		})
	end

	return result
end

function Plaza.raidTeamSpots(value: number)
	local result = {}

	if not raid or value < 1 then
		return result
	end

	local team = raid.team
	local x = raid.ranks.x
	local v77 = raid.ranks.y + raid.ranks.h / 2
	local v78 = team.front[math.clamp(value, 1, 4)]
	local function side(p: number) -- 2 equivalent calls inferred from this helper
		table.insert(result, {
			x = x + p * team.sideDx,
			y = v77 + team.sideDy,
			face = -p,
			side = true
		})
	end

	if value >= 3 then
		side(-1) -- inferred equivalent call
	end

	for k, v79 in v78 do
		local face = #v78 == 1 and 1 or k == 1 and 1 or -1
		table.insert(result, {
			x = x + v79,
			y = v77 + team.frontDy,
			face = face,
			side = false
		})
	end

	if value >= 3 then
		side(1) -- inferred equivalent call
	end

	return result
end

function Plaza.raidTeamSolids(p: number)
	local result = {}

	if not raid then
		return result
	end

	local team = raid.team

	for _, v77 in Plaza.raidTeamSpots(p) do
		local v78 = v77.side and -680 or v77.y - team.frontDepth
		local v79 = v77.y + team.plinthFoot
		table.insert(result, {
			kind = "RaidPlinth",
			x = v77.x,
			y = (v78 + v79) / 2,
			w = team.plinthW,
			h = v79 - v78
		})
	end

	return result
end

Plaza.winter = {
	snowmen = {
		{ x = -760, y = 296 },
		{ x = 690, y = 292, flipped = true }
	},
	foot = { w = 44, h = 14 }
}

function Plaza.eventSolids()
	local gifts = Plaza.eventHall and Plaza.eventHall.gifts

	if gifts then
		return { gifts }
	end

	return {}
end

function Plaza.soonSolids()
	local sign = Plaza.eventHall and Plaza.eventHall.sign

	if sign then
		return { sign }
	end

	return {}
end

function Plaza.eventPhaseSolids(p: string?)
	if p == "live" then
		return Plaza.eventSolids()
	elseif p == "soon" then
		return Plaza.soonSolids()
	end

	return {}
end

function Plaza.winterSolids()
	local foot = Plaza.winter.foot
	local result = {}

	for _, v77 in Plaza.winter.snowmen do
		table.insert(result, {
			kind = "Snowman",
			x = v77.x,
			y = v77.y,
			w = foot.w,
			h = foot.h
		})
	end

	return result
end

return Plaza