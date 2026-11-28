local PixelSwitch = require(script.Parent.PixelSwitch)

local function perimeter()
	local result = {}

	for _, v in { -760, 760 } do
		table.insert(result, { x = -605, y = v, w = 1070, h = 40 })
		table.insert(result, { x = 605, y = v, w = 1070, h = 40 })
	end

	for _, v in { -1120, 1120 } do
		table.insert(result, { x = v, y = -405, w = 40, h = 670 })
		table.insert(result, { x = v, y = 405, w = 40, h = 670 })
	end

	return result
end

local v = {
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~......................~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................=====.................~~~",
	"~~......................=====.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~......................~~~~~.................~~~",
	"~~~~~~~~~~..............~~~~~.................~~~",
	"~~~~~~~~~~..............=====.................~~~",
	"~~~~~~~~~~..............=====.................~~~",
	"~~~~~~~~~~..............~~~~~.................~~~",
	"~~~~~~~~~~..............~~~~~.................~~~",
	"~~~~~~~~~~..............~~~~~.................~~~",
	"~~~~~~~~~~~==~~~~~~~~~~~~~~~~.................~~~",
	"~~~~~~~~~~~==~~~~~~~~~~~~~~~~.................~~~",
	"~~~............~~~~~~~~~~~~~~.................~~~",
	"~~~............~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~............~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~............~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~............~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
}

local minX = -#v[1] * 40 / 2
local minY = -#v * 40 / 2

local function area(p: number, p2: number, p3: number, p4: number, value: number?)
	local v2 = value or 0
	local v3 = minX + p * 40 + v2
	local v4 = minY + p2 * 40 + v2
	local v5 = minX + (p3 + 1) * 40 - v2
	local v6 = minY + (p4 + 1) * 40 - v2
	return {
		x = (v3 + v5) / 2,
		y = (v4 + v6) / 2,
		w = v5 - v3,
		h = v6 - v4
	}
end

local function spot(p: number, p2: number)
	return minX + (p + 0.5) * 40, minY + (p2 + 0.5) * 40
end

local function prop(kind: string, p, options) -- 12 equivalent calls inferred from this helper
	p.kind = kind

	for k, v2 in options or {} do
		p[k] = v2
	end

	return p
end

local v2 = {
	N = { 0, -1 },
	S = { 0, 1 },
	E = { 1, 0 },
	W = { -1, 0 }
}
local props = {}
local doors = {}
local function door(kind: string, data, facing: string)
	prop(kind, data, { facing = facing }) -- inferred equivalent call
	local v3 = v2[facing]
	table.insert(props, data)
	table.insert(doors, {
		x = data.x + v3[1] * (data.w / 2 + 30),
		y = data.y + v3[2] * (data.h / 2 + 30),
		dirX = v3[1],
		dirY = v3[2]
	})
end

local function tall(state, p: number, p2: number) -- 21 equivalent calls inferred from this helper
	state.y += p2 * (p - state.h) / 2
	state.h = p
	return state
end

local v3 = minX + 80 + 4
local v4 = minY + 440 + 4
local tiles = minX + 160 - 4
local v5 = minY + 520 - 4
local v6 = {
	x = (v3 + tiles) / 2,
	y = (v4 + v5) / 2,
	w = tiles - v3,
	h = v5 - v4
}

door("StairHut", tall(v6, 96, -1), "E") -- inferred equivalent call
v3 = minX + 520 + 4
v4 = minY + 80 + 4
tiles = minX + 600 - 4
local v7 = minY + 160 - 4
v6 = {
	x = (v3 + tiles) / 2,
	y = (v4 + v7) / 2,
	w = tiles - v3,
	h = v7 - v4
}

door("StairHut", tall(v6, 96, 1), "S") -- inferred equivalent call
v3 = minX + 1760 + 4
v4 = minY + 120 + 4
tiles = minX + 1840 - 4
local v8 = minY + 200 - 4
v6 = {
	x = (v3 + tiles) / 2,
	y = (v4 + v8) / 2,
	w = tiles - v3,
	h = v8 - v4
}

door("StairHut", tall(v6, 96, 1), "S") -- inferred equivalent call
v3 = minX + 1400 + 4
v4 = minY + 440 + 4
tiles = minX + 1600 - 4
local v9 = minY + 680 - 4
v6 = {
	x = (v3 + tiles) / 2,
	y = (v4 + v9) / 2,
	w = tiles - v3,
	h = v9 - v4
}

door("Penthouse", tall(v6, 254, -1), "S") -- inferred equivalent call
v3 = minX + 520 + 4
v4 = minY + 1160 + 4
tiles = minX + 600 - 4
local v10 = minY + 1240 - 4
v6 = {
	x = (v3 + tiles) / 2,
	y = (v4 + v10) / 2,
	w = tiles - v3,
	h = v10 - v4
}

door("StairHut", tall(v6, 96, -1), "W") -- inferred equivalent call
v3 = minX + 520
v4 = minY + 400
tiles = minX + 80 + 2
v6 = minY + 80 + 2
local v11 = minX + 160 - 2
local v12 = minY + 160 - 2
local v13 = {
	x = (tiles + v11) / 2,
	y = (v6 + v12) / 2,
	w = v11 - tiles,
	h = v12 - v6
}
tall(v13, 63, 1) -- inferred equivalent call
v13.kind = "AirCon"

tiles = {
	nil,
	nil,
	nil,
	nil,
	nil,
	nil,
	nil,
	nil,
	nil
}

for k, v14 in { model = "Low", mirror = true } or {} do
	v13[k] = v14
end

v6 = minX + 160 + 2
v11 = minY + 80 + 2
local v14 = minX + 240 - 2
local v15 = minY + 160 - 2
local v16 = {
	x = (v6 + v14) / 2,
	y = (v11 + v15) / 2,
	w = v14 - v6,
	h = v15 - v11
}
tall(v16, 89, 1) -- inferred equivalent call
v16.kind = "AirCon"

for k, v17 in { model = "Fan" } or {} do
	v16[k] = v17
end

local v17 = {
	x = v3 + 245,
	y = v4 - 180,
	w = 150,
	h = 26
}
v17.kind = "Sandbags"

for k, v18 in {} do
	v17[k] = v18
end

local v18 = {
	x = v3 + 260,
	y = v4 + 200,
	w = 170,
	h = 26
}
v18.kind = "Sandbags"

for k, v19 in {} do
	v18[k] = v19
end

v6 = minX + 880 + 2
v11 = minY + 880 + 2
v14 = minX + 960 - 2
local v19 = minY + 960 - 2
local v20 = {
	x = (v6 + v14) / 2,
	y = (v11 + v19) / 2,
	w = v14 - v6,
	h = v19 - v11
}
tall(v20, 70, -1) -- inferred equivalent call
v20.kind = "Crates"

for k, v21 in {} do
	v20[k] = v21
end

local v21 = {
	x = minX + 1500,
	y = minY + 300,
	w = 170,
	h = 26
}
v21.kind = "Sandbags"

for k, v22 in {} do
	v21[k] = v22
end

v6 = minX + 1160 + 2
v11 = minY + 120 + 2
v14 = minX + 1240 - 2
local v22 = minY + 200 - 2
local v23 = {
	x = (v6 + v14) / 2,
	y = (v11 + v22) / 2,
	w = v14 - v6,
	h = v22 - v11
}
tall(v23, 70, 1) -- inferred equivalent call
v23.kind = "Crates"

for k, v24 in {} do
	v23[k] = v24
end

v6 = minX + 1640 + 4
v11 = minY + 880 + 4
v14 = minX + 1720 - 4
local v24 = minY + 960 - 4
local v25 = {
	x = (v6 + v14) / 2,
	y = (v11 + v24) / 2,
	w = v14 - v6,
	h = v24 - v11
}
tall(v25, 66, 1) -- inferred equivalent call
v25.kind = "Crates"

for k, v26 in {} do
	v25[k] = v26
end

v6 = minX + 120 + 2
v11 = minY + 1040 + 2
v14 = minX + 200 - 2
local v26 = minY + 1120 - 2
local v27 = {
	x = (v6 + v14) / 2,
	y = (v11 + v26) / 2,
	w = v14 - v6,
	h = v26 - v11
}
tall(v27, 70, 1) -- inferred equivalent call
v27.kind = "Crates"

for k, v28 in {} do
	v27[k] = v28
end

tiles[1], tiles[2], tiles[3], tiles[4], tiles[5], tiles[6], tiles[7], tiles[8], tiles[9] = v13, v16, v17, v18, v20, v21, v23, v25, v27

for _, v28 in tiles do
	table.insert(props, v28)
end

local v28 = {
	minX = minX,
	minY = minY,
	maxX = -minX,
	maxY = -minY
}

tiles = {
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~....................~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~.....................~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~.....................~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~.....................~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~.....................~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~....................~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~==~~~~~~~~==~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~==~~~~~~~~==~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~....................................~~~~~~~~~~",
	"~~~.....................................~~~~~~~~~",
	"~~~......................................~~~~~~~~",
	"~~~.......................................~~~~~~~",
	"~~~.......................................~~~~~~~",
	"~~~.......................................~~~~~~~",
	"~~~.......................................~~~~~~~",
	"~~~.......................................~~~~~~~",
	"~~~.......................................~~~~~~~",
	"~~~......................................~~~~~~~~",
	"~~~.....................................~~~~~~~~~",
	"~~~....................................~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~==~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~==~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~==~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~......................~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~.......................~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~.......................~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~.......................~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~.......................~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~......................~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
}

local minX2 = -#tiles[1] * 40 / 2
local minY2 = -#tiles * 40 / 2

local function shipArea(p: number, p2: number, p3: number, p4: number)
	local v29 = minX2 + p * 40
	local v30 = minY2 + p2 * 40
	local v31 = minX2 + (p3 + 1) * 40
	local v32 = minY2 + (p4 + 1) * 40
	return {
		x = (v29 + v31) / 2,
		y = (v30 + v32) / 2,
		w = v31 - v29,
		h = v32 - v30
	}
end

local props2 = {}
local doors2 = {}
local function shipDoor(kind: string, state, facing: string, options)
	prop(kind, state, options) -- inferred equivalent call
	state.facing = facing
	local v29 = v2[facing]
	table.insert(props2, state)
	table.insert(doors2, {
		x = state.x + v29[1] * (state.w / 2 + 30),
		y = state.y + v29[2] * (state.h / 2 + 30),
		dirX = v29[1],
		dirY = v29[2]
	})
end

v6 = minX2 + 120
v11 = minY2 + 400
v14 = minX2 + 360
local v29 = minY2 + 680
local v30 = {
	x = (v6 + v14) / 2,
	y = (v11 + v29) / 2,
	w = v14 - v6,
	h = v29 - v11
}

shipDoor("BridgeTower", tall(v30, 260, 1), "S") -- inferred equivalent call
v6 = minX2 + 560
v11 = minY2 + 560
v14 = minX2 + 680
local v31 = minY2 + 680
v30 = {
	x = (v6 + v14) / 2,
	y = (v11 + v31) / 2,
	w = v14 - v6,
	h = v31 - v11
}

shipDoor("Hatch", tall(v30, 124, -1), "W") -- inferred equivalent call
v6 = minX2 + 1360
v11 = minY2 + 640
v14 = minX2 + 1480
local v32 = minY2 + 760
v30 = {
	x = (v6 + v14) / 2,
	y = (v11 + v32) / 2,
	w = v14 - v6,
	h = v32 - v11
}

shipDoor("Hatch", tall(v30, 124, -1), "E") -- inferred equivalent call
v6 = minX2 + 1240
v11 = minY2 + 400
v14 = minX2 + 1440
local v42 = minY2 + 520
local v43 = {
	x = (v6 + v14) / 2,
	y = (v11 + v42) / 2,
	w = v14 - v6,
	h = v42 - v11
}
tall(v43, 138, 1) -- inferred equivalent call
v43.kind = "Containers"

for k, v44 in { color = "red" } or {} do
	v43[k] = v44
end

table.insert(props2, v43)
local v44 = {
	x = minX2 + 680,
	y = minY2 + 780,
	w = 160,
	h = 26
}
v44.kind = "Sandbags"

for k, v45 in {} do
	v44[k] = v45
end

table.insert(props2, v44)
v6 = minX2 + 200
v11 = minY2 + 80
v14 = minX2 + 360
local v45 = minY2 + 200
shipDoor("Cabin", {
	x = (v6 + v14) / 2,
	y = (v11 + v45) / 2,
	w = v14 - v6,
	h = v45 - v11
}, "S", { model = "Fishing" })
v6 = minX2 + 880
v11 = minY2 + 1000
v14 = minX2 + 1080
local v46 = minY2 + 1120
v30 = {
	x = (v6 + v14) / 2,
	y = (v11 + v46) / 2,
	w = v14 - v6,
	h = v46 - v11
}

shipDoor("Cabin", tall(v30, 111, 1), "S", { model = "Yacht" }) -- inferred equivalent call
v6 = minX2 + 860
v11 = minY2 + 620
local v47 = {
	minX = minX2,
	minY = minY2,
	maxX = -minX2,
	maxY = -minY2
}

local v48 = {}

local function add(p: string, p2: number)
	for _ = 1, p2 do
		table.insert(v48, p)
	end
end
v14 = string.rep
v30 = v14("#", 49)
table.insert(v48, v30)
table.insert(v48, v30)

add(v14("#", 3) .. v14(".", 43) .. v14("#", 3), 6)
v30 = v14("~", 11) .. "==" .. v14("~", 23) .. "==" .. v14("~", 11)
table.insert(v48, v30)
table.insert(v48, v30)
table.insert(v48, v30)

add(v14("#", 5) .. v14(".", 39) .. v14("#", 5), 9)
v30 = v14("~", 24) .. "==" .. v14("~", 23)
table.insert(v48, v30)
table.insert(v48, v30)
table.insert(v48, v30)

add(v14("#", 14) .. v14(".", 23) .. v14("#", 12), 6)
v30 = v14("#", 49)
table.insert(v48, v30)
table.insert(v48, v30)
table.insert(v48, v30)
table.insert(v48, v30)

local minX3 = -#v48[1] * 40 / 2
local minY3 = -#v48 * 40 / 2

local function subwayArea(p: number, p2: number, p3: number, p4: number)
	local v51 = minX3 + p * 40
	local v52 = minY3 + p2 * 40
	local v53 = minX3 + (p3 + 1) * 40
	local v54 = minY3 + (p4 + 1) * 40
	return {
		x = (v51 + v53) / 2,
		y = (v52 + v54) / 2,
		w = v53 - v51,
		h = v54 - v52
	}
end

local v51 = {}
local v52 = {}
local function subwayDoor(kind: string, data, facing: string)
	prop(kind, data, { facing = facing }) -- inferred equivalent call
	local v53 = v2[facing]
	table.insert(v51, data)
	table.insert(v52, {
		x = data.x + v53[1] * (data.w / 2 + 30),
		y = data.y + v53[2] * (data.h / 2 + 30),
		dirX = v53[1],
		dirY = v53[2]
	})
end

v14 = minX3 + 240
v30 = minY3 + 80
local world = minX3 + 360
local v54 = minY3 + 160
local v55 = {
	x = (v14 + world) / 2,
	y = (v30 + v54) / 2,
	w = world - v14,
	h = v54 - v30
}

subwayDoor("Stairs", tall(v55, 111, 1), "S") -- inferred equivalent call
v14 = minX3 + 1520
v30 = minY3 + 80
world = minX3 + 1640
local v56 = minY3 + 160
v55 = {
	x = (v14 + world) / 2,
	y = (v30 + v56) / 2,
	w = world - v14,
	h = v56 - v30
}

subwayDoor("Stairs", tall(v55, 111, 1), "S") -- inferred equivalent call
v14 = minX3 + 200
v30 = minY3 + 560
world = minX3 + 280
local v57 = minY3 + 640
v55 = {
	x = (v14 + world) / 2,
	y = (v30 + v57) / 2,
	w = world - v14,
	h = v57 - v30
}

subwayDoor("Elevator", tall(v55, 102, 1), "S") -- inferred equivalent call
v14 = minX3 + 1640
v30 = minY3 + 560
world = minX3 + 1760
local v58 = minY3 + 680
v55 = {
	x = (v14 + world) / 2,
	y = (v30 + v58) / 2,
	w = world - v14,
	h = v58 - v30
}

subwayDoor("Stairwell", tall(v55, 134, 1), "W") -- inferred equivalent call
v14 = minX3 + 560
v30 = minY3 + 1040
world = minX3 + 680
local v59 = minY3 + 1160
v55 = {
	x = (v14 + world) / 2,
	y = (v30 + v59) / 2,
	w = world - v14,
	h = v59 - v30
}

subwayDoor("Booth", tall(v55, 141, -1), "E") -- inferred equivalent call
v14 = minX3 + 440
v30 = minY3 + 600
world = minX3 + 480
local v60 = minY3 + 640
local v61 = {
	x = (v14 + world) / 2,
	y = (v30 + v60) / 2,
	w = world - v14,
	h = v60 - v30
}
v61.kind = "Pillar"

v14 = { nil, nil, nil, nil, nil, nil, nil, nil }

for k, v62 in {} do
	v61[k] = v62
end

v30 = minX3 + 1480
world = minY3 + 600
v55 = minX3 + 1520
local v62 = minY3 + 640
local v63 = {
	x = (v30 + v55) / 2,
	y = (world + v62) / 2,
	w = v55 - v30,
	h = v62 - world
}
v63.kind = "Pillar"

for k, v64 in {} do
	v63[k] = v64
end

local v64 = {
	x = minX3 + 800,
	y = minY3 + 700,
	w = 160,
	h = 26
}
v64.kind = "Sandbags"

for k, v65 in {} do
	v64[k] = v65
end

local v65 = {
	x = minX3 + 780,
	y = minY3 + 80 + 29.5,
	w = 120,
	h = 59
}
v65.kind = "Bench"

for k, v66 in {} do
	v65[k] = v66
end

local v66 = {
	x = minX3 + 1200,
	y = minY3 + 80 + 59.5 - 20 / 3,
	w = 72,
	h = 119
}
v66.kind = "Vending"

for k, v67 in {} do
	v66[k] = v67
end

local v67 = {
	x = minX3 + 1180,
	y = minY3 + 1160 - 29.5,
	w = 120,
	h = 59
}
v67.kind = "Bench"

for k, v68 in {} do
	v67[k] = v68
end

local v68 = {
	x = minX3 + 280,
	y = minY3 + 860,
	w = 560,
	h = 104
}
v68.kind = "Train"

for k, v69 in {} do
	v68[k] = v69
end

local v69 = {
	x = (minX3 + 1520 + 12 - minX3) / 2,
	y = minY3 + 380,
	w = -minX3 - (minX3 + 1520 + 12),
	h = 104,
	facing = "W"
}
v69.kind = "Train"

for k, v70 in {} do
	v69[k] = v70
end

v14[1], v14[2], v14[3], v14[4], v14[5], v14[6], v14[7], v14[8] = v61, v63, v64, v65, v66, v67, v68, v69

for _, v70 in v14 do
	table.insert(v51, v70)
end

for _, v70 in {
	{ 0, 0, 48, 1 },
	{ 0, 2, 2, 7 },
	{ 46, 2, 48, 7 },
	{ 0, 11, 4, 19 },
	{ 44, 11, 48, 19 },
	{ 0, 23, 13, 28 },
	{ 37, 23, 48, 28 },
	{ 0, 29, 48, 32 }
} do
	local v71 = subwayArea(v70[1], v70[2], v70[3], v70[4])
	v71.kind = "Wall"

	for k, v72 in {} do
		v71[k] = v72
	end

	table.insert(v51, v71)
end

v14 = minX3 + 980
v30 = minY3 + 620
world = {
	minX = minX3,
	minY = minY3,
	maxX = -minX3,
	maxY = -minY3
}

local function subwayTrainStation()
	local tiles2 = {}
	local function add2(p: string, p2: number)
		for _ = 1, p2 do
			table.insert(tiles2, p)
		end
	end
	local rep = string.rep
	local v71 = rep("#", 49)
	table.insert(tiles2, v71)
	table.insert(tiles2, v71)

	local v72 = rep("#", 49)
	table.insert(tiles2, v72)
	table.insert(tiles2, v72)
	table.insert(tiles2, v72)
	table.insert(tiles2, v72)
	table.insert(tiles2, v72)

	add2("##" .. rep(".", 45) .. "##", 9)
	local v73 = rep("~", 8) .. "==" .. rep("~", 8) .. "==" .. rep("~", 15) .. "==" .. rep("~", 12)
	table.insert(tiles2, v73)
	table.insert(tiles2, v73)
	table.insert(tiles2, v73)

	add2("##" .. rep(".", 21) .. rep("#", 7) .. rep(".", 15) .. rep("#", 4), 7)
	local v74 = "##" .. rep(".", 21) .. rep("#", 26)
	table.insert(tiles2, v74)
	table.insert(tiles2, v74)

	local v75 = rep("#", 49)
	table.insert(tiles2, v75)
	table.insert(tiles2, v75)
	table.insert(tiles2, v75)
	table.insert(tiles2, v75)
	table.insert(tiles2, v75)

	local minX4 = -#tiles2[1] * 40 / 2
	local minY4 = -#tiles2 * 40 / 2
	local function trainArea(p: number, p2: number, p3: number, p4: number)
		local v78 = minX4 + p * 40
		local v79 = minY4 + p2 * 40
		local v80 = minX4 + (p3 + 1) * 40
		local v81 = minY4 + (p4 + 1) * 40
		return {
			x = (v78 + v80) / 2,
			y = (v79 + v81) / 2,
			w = v80 - v78,
			h = v81 - v79
		}
	end

	local props3 = {}
	local doors3 = {}

	local function doorSpot(prop2)
		local v80 = v2[prop2.facing]
		return {
			x = prop2.x + v80[1] * (prop2.w / 2 + 30),
			y = prop2.y + v80[2] * (prop2.h / 2 + 30),
			dirX = v80[1],
			dirY = v80[2],
			prop = prop2
		}
	end

	local function trainDoor(kind: string, prop2, facing: string) -- 6 equivalent calls inferred from this helper
		table.insert(props3, prop(kind, prop2, { facing = facing })) -- inferred equivalent call
		table.insert(doors3, doorSpot(prop2))
	end

	local v80 = minX4 + 40
	local v81 = minY4 + 80
	local v82 = minX4 + 1920
	local v83 = minY4 + 280
	local v84 = {
		x = (v80 + v82) / 2,
		y = (v81 + v83) / 2,
		w = v82 - v80,
		h = v83 - v81
	}

	table.insert(props3, prop("Train", v84)) -- inferred equivalent call
	local v85 = minX4 + 240
	local v86 = minY4 + 200
	local v87 = minX4 + 320
	local v88 = minY4 + 280
	trainDoor("TrainDoor", { -- inferred equivalent call
		x = (v85 + v87) / 2,
		y = (v86 + v88) / 2,
		w = v87 - v85,
		h = v88 - v86
	}, "S")
	local v90 = minX4 + 480
	local v91 = minY4 + 200
	local v92 = minX4 + 560
	local v93 = minY4 + 280
	trainDoor("TrainDoor", { -- inferred equivalent call
		x = (v90 + v92) / 2,
		y = (v91 + v93) / 2,
		w = v92 - v90,
		h = v93 - v91
	}, "S")
	local v95 = minX4 + 1400
	local v96 = minY4 + 200
	local v97 = minX4 + 1480
	local v98 = minY4 + 280
	trainDoor("TrainDoor", { -- inferred equivalent call
		x = (v95 + v97) / 2,
		y = (v96 + v98) / 2,
		w = v97 - v95,
		h = v98 - v96
	}, "S")
	local v100 = minX4 + 1640
	local v101 = minY4 + 200
	local v102 = minX4 + 1720
	local v103 = minY4 + 280
	trainDoor("TrainDoor", { -- inferred equivalent call
		x = (v100 + v102) / 2,
		y = (v101 + v103) / 2,
		w = v102 - v100,
		h = v103 - v101
	}, "S")
	local v105 = minX4 + 80
	local v106 = minY4 + 1040
	local v107 = minX4 + 200
	local v108 = minY4 + 1120
	trainDoor("Stairs", { -- inferred equivalent call
		x = (v105 + v107) / 2,
		y = (v106 + v108) / 2,
		w = v107 - v105,
		h = v108 - v106
	}, "N")
	local v110 = minX4 + 1640
	local v111 = minY4 + 960
	local v112 = minX4 + 1720
	local v113 = minY4 + 1040
	trainDoor("Elevator", { -- inferred equivalent call
		x = (v110 + v112) / 2,
		y = (v111 + v113) / 2,
		w = v112 - v110,
		h = v113 - v111
	}, "N")
	local v115 = minX4 + 920
	local v116 = minY4 + 200
	local v117 = minX4 + 1040
	local v118 = minY4 + 280
	local prop2 = {
		x = (v115 + v117) / 2,
		y = (v116 + v118) / 2,
		w = v117 - v115,
		h = v118 - v116
	}

	table.insert(props3, prop("TrainDoor", prop2, { facing = "S", boss = true })) -- inferred equivalent call
	local v120 = minX4 + 560
	local v121 = minY4 + 440
	local v122 = minX4 + 600
	local v123 = minY4 + 480
	local v124 = {
		x = (v120 + v122) / 2,
		y = (v121 + v123) / 2,
		w = v122 - v120,
		h = v123 - v121
	}
	v124.kind = "Pillar"

	local v125 = { nil, nil, nil, nil }

	for k, v126 in {} do
		v124[k] = v126
	end

	local v126 = minX4 + 1360
	local v127 = minY4 + 440
	local v128 = minX4 + 1400
	local v129 = minY4 + 480
	local v130 = {
		x = (v126 + v128) / 2,
		y = (v127 + v129) / 2,
		w = v128 - v126,
		h = v129 - v127
	}
	prop("Pillar", v130) -- inferred equivalent call
	local v131 = {
		x = minX4 + 520,
		y = minY4 + 1120 - 29.5,
		w = 120,
		h = 59
	}
	prop("Bench", v131) -- inferred equivalent call
	local v132 = {
		x = minX4 + 1200 + 36,
		y = minY4 + 900 + 59.5 - 10,
		w = 72,
		h = 20
	}
	prop("Vending", v132) -- inferred equivalent call
	v125[1], v125[2], v125[3], v125[4] = v124, v130, v131, v132

	for _, v133 in v125 do
		table.insert(props3, v133)
	end

	for _, v133 in {
		{ x = -664, y = 452, w = 96, h = 16 },
		{ x = -264, y = 452, w = 96, h = 16 },
		{ x = 414, y = 372, w = 98, h = 16 }
	} do
		table.insert(props3, prop("AdStand", v133)) -- inferred equivalent call
	end

	for _, v133 in {
		{ 0, 0, 48, 1 },
		{ 0, 7, 1, 15 },
		{ 47, 7, 48, 15 },
		{ 0, 19, 1, 27 },
		{ 23, 19, 29, 25 },
		{ 45, 19, 48, 25 },
		{ 23, 26, 48, 27 },
		{ 0, 28, 48, 32 }
	} do
		table.insert(props3, prop("Wall", trainArea(v133[1], v133[2], v133[3], v133[4]))) -- inferred equivalent call
	end

	local startX = minX4 + 980
	local startY = minY4 + 500
	return {
		tiles = tiles2,
		props = props3,
		doors = doors3,
		bossDoor = doorSpot(prop2),
		bounds = {
			minX = minX4,
			minY = minY4,
			maxX = -minX4,
			maxY = -minY4
		},
		startX = startX,
		startY = startY
	}
end

v55 = true

v55 = subwayTrainStation()

local function krakenDeck()
	local v70 = {
		[6] = 32,
		[7] = 33,
		[8] = 34,
		[14] = 34,
		[15] = 33,
		[16] = 32
	}
	local values = {}

	for i = 0, 17 do
		local v71 = table.create(40, i == 17 and "#" or "~")

		if i >= 6 and i <= 16 then
			for j = 4, v70[i] or 35 do
				v71[j + 1] = "."
			end
		end

		values[i + 1] = table.concat(v71)
	end

	local v71 = { x = 0, y = -207, w = 160, h = 26 }
	v71.kind = "Sandbags"

	local props3 = { nil, nil, nil }

	for k, v73 in { baked = true } or {} do
		v71[k] = v73
	end

	local v73 = { x = -320, y = 207, w = 160, h = 26 }
	v73.kind = "Sandbags"

	for k, v74 in { baked = true } or {} do
		v73[k] = v74
	end

	local v74 = { x = 320, y = 207, w = 160, h = 26 }
	v74.kind = "Sandbags"

	for k, v75 in { baked = true } or {} do
		v74[k] = v75
	end

	props3[1], props3[2], props3[3] = v71, v73, v74

	return {
		tiles = values,
		props = props3,
		tentacles = {
			{
				x = -440,
				y = -230,
				nx = 0,
				ny = 1,
				side = "N",
				slam = 300,
				outer = true,
				upTo = 1
			},
			{
				x = -150,
				y = -230,
				nx = 0,
				ny = 1,
				side = "N",
				slam = 300,
				upTo = 1
			},
			{
				x = 150,
				y = -230,
				nx = 0,
				ny = 1,
				side = "N",
				slam = 300,
				upTo = 1
			},
			{
				x = 440,
				y = -230,
				nx = 0,
				ny = 1,
				side = "N",
				slam = 300,
				outer = true,
				upTo = 2
			},
			{
				x = -650,
				y = 0,
				nx = 1,
				ny = 0,
				side = "W",
				slam = 340,
				upTo = 1
			},
			{
				x = 650,
				y = 0,
				nx = -1,
				ny = 0,
				side = "E",
				slam = 340,
				upTo = 2
			},
			{
				x = -250,
				y = -230,
				nx = 0,
				ny = 1,
				side = "N",
				slam = 300,
				outer = true,
				from = 2
			},
			{
				x = 250,
				y = -230,
				nx = 0,
				ny = 1,
				side = "N",
				slam = 300,
				outer = true,
				from = 3
			},
			{
				x = -330,
				y = 0,
				nx = 1,
				ny = 0,
				side = "W",
				slam = 340,
				from = 2
			},
			{
				x = 330,
				y = 0,
				nx = -1,
				ny = 0,
				side = "E",
				slam = 340,
				from = 3
			}
		},
		head = { x = 0, y = -300, eyesY = -254 },
		deck = { left = -640, right = 640, top = -220, bottom = 220 },
		climbSides = { N = true, E = true, W = true },
		camera = { minX = -960, maxX = 960, minY = -540, maxY = 260 },
		helipad = { x = -320, y = 0, radius = 95 },
		spawns = {
			{ x = -60, y = -100 },
			{ x = 360, y = -100 },
			{ x = 60, y = 120 },
			{ x = 420, y = 100 }
		},
		bounds = { minX = -800, minY = -460, maxX = 800, maxY = 260 },
		startX = -320,
		startY = 0
	}
end

local v70 = krakenDeck()

local function zombieLab()
	local function up(p: number) -- 33 equivalent calls inferred from this helper
		return p - 10
	end

	local v71 = { 18, 20 }
	local v72 = {
		{
			id = "Cell1",
			c1 = 9,
			r1 = up(72), -- inferred equivalent call
			c2 = 28,
			r2 = up(87) -- inferred equivalent call
		},
		{
			id = "Hall",
			c1 = v71[1],
			r1 = up(61), -- inferred equivalent call
			c2 = v71[2],
			r2 = up(70) -- inferred equivalent call
		},
		{
			id = "Cell2",
			c1 = 8,
			r1 = 32,
			c2 = 29,
			r2 = up(59) -- inferred equivalent call
		},
		{
			id = "Lab",
			c1 = 1,
			r1 = 1,
			c2 = 36,
			r2 = 30
		}
	}

	local values = {}
	local v73 = { up(71), up(60), 31 } -- inferred equivalent call

	for i = 0, 78 do
		local v74 = table.create(38, "#")

		for j = 0, 37 do
			for _, v75 in v72 do
				if v75.c1 <= j and j <= v75.c2 and v75.r1 <= i and i <= v75.r2 then
					v74[j + 1] = "."
				end
			end
		end

		values[i + 1] = table.concat(v74)
	end

	local function labArea(p: number, p2: number, p3: number, p4: number)
		local v74 = p * 40 + -760
		local v75 = p2 * 40 + -1580
		local v76 = (p3 + 1) * 40 + -760
		local v77 = (p4 + 1) * 40 + -1580
		return {
			x = (v74 + v76) / 2,
			y = (v75 + v77) / 2,
			w = v76 - v74,
			h = v77 - v75
		}
	end

	local props3 = {}
	local doors3 = {}
	local function spawnDoor(kind: string, prop2, facing: string, room: string, model: string?)
		table.insert(props3, prop(kind, prop2, { facing = facing, model = model })) -- inferred equivalent call
		local v76 = v2[facing]
		table.insert(doors3, {
			x = prop2.x + v76[1] * (prop2.w / 2 + 30),
			y = prop2.y + v76[2] * (prop2.h / 2 + 30),
			dirX = v76[1],
			dirY = v76[2],
			prop = prop2,
			room = room
		})
	end

	local v76 = up(75) * 40 + -1580 -- inferred equivalent call
	local v77 = (up(76) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("LabDoor", {
		x = -420,
		y = (v76 + v77) / 2,
		w = 40,
		h = v77 - v76
	}, "E", "Cell1")
	local v78 = up(83) * 40 + -1580 -- inferred equivalent call
	local v79 = (up(84) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("LabDoor", {
		x = -420,
		y = (v78 + v79) / 2,
		w = 40,
		h = v79 - v78
	}, "E", "Cell1")
	local v80 = up(75) * 40 + -1580 -- inferred equivalent call
	local v81 = (up(76) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("LabDoor", {
		x = 420,
		y = (v80 + v81) / 2,
		w = 40,
		h = v81 - v80
	}, "W", "Cell1")
	local v82 = up(83) * 40 + -1580 -- inferred equivalent call
	local v83 = (up(84) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("LabDoor", {
		x = 420,
		y = (v82 + v83) / 2,
		w = 40,
		h = v83 - v82
	}, "W", "Cell1")
	local v84 = 78 * 40 + -1580
	local v85 = (78 + 1) * 40 + -1580
	spawnDoor("LabDoor", {
		x = -200,
		y = (v84 + v85) / 2,
		w = 80,
		h = v85 - v84
	}, "N", "Cell1")
	local v86 = 78 * 40 + -1580
	local v87 = (78 + 1) * 40 + -1580
	spawnDoor("LabDoor", {
		x = 200,
		y = (v86 + v87) / 2,
		w = 80,
		h = v87 - v86
	}, "N", "Cell1")
	local v88 = up(63) * 40 + -1580 -- inferred equivalent call
	local v89 = (up(63) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("Vent", {
		x = -60,
		y = (v88 + v89) / 2,
		w = 40,
		h = v89 - v88
	}, "E", "Hall")
	local v90 = up(67) * 40 + -1580 -- inferred equivalent call
	local v91 = (up(67) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("Vent", {
		x = 100,
		y = (v90 + v91) / 2,
		w = 40,
		h = v91 - v90
	}, "W", "Hall")
	local v92 = 36 * 40 + -1580
	local v93 = (37 + 1) * 40 + -1580
	spawnDoor("LabDoor", {
		x = -460,
		y = (v92 + v93) / 2,
		w = 40,
		h = v93 - v92
	}, "E", "Cell2")
	local v94 = up(54) * 40 + -1580 -- inferred equivalent call
	local v95 = (up(55) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("LabDoor", {
		x = -460,
		y = (v94 + v95) / 2,
		w = 40,
		h = v95 - v94
	}, "E", "Cell2")
	local v96 = 36 * 40 + -1580
	local v97 = (37 + 1) * 40 + -1580
	spawnDoor("LabDoor", {
		x = 460,
		y = (v96 + v97) / 2,
		w = 40,
		h = v97 - v96
	}, "W", "Cell2")
	local v98 = up(54) * 40 + -1580 -- inferred equivalent call
	local v99 = (up(55) + 1) * 40 + -1580 -- inferred equivalent call
	spawnDoor("LabDoor", {
		x = 460,
		y = (v98 + v99) / 2,
		w = 40,
		h = v99 - v98
	}, "W", "Cell2")

	for _, v100 in { 8, 20 } do
		local v101 = v100 + 1
		local v102 = v100 * 40 + -1580
		local v103 = (v101 + 1) * 40 + -1580
		spawnDoor("Vent", {
			x = -740,
			y = (v102 + v103) / 2,
			w = 40,
			h = v103 - v102
		}, "E", "Lab", "Tall")
		local v104 = v100 + 1
		local v105 = v100 * 40 + -1580
		local v106 = (v104 + 1) * 40 + -1580
		spawnDoor("Vent", {
			x = 740,
			y = (v105 + v106) / 2,
			w = 40,
			h = v106 - v105
		}, "W", "Lab", "Tall")
	end

	local gates = {}

	for k, row in v73 do
		local v102 = v71[1] - 1
		local v103 = row * 40 + -1580
		local v104 = (v102 + 1) * 40 + -760
		local v105 = (row + 1) * 40 + -1580
		local v106 = {
			x = (v104 + -760) / 2,
			y = (v103 + v105) / 2,
			w = v104 - -760,
			h = v105 - v103
		}
		v106.kind = "Wall"

		for k2, v107 in {} do
			v106[k2] = v107
		end

		table.insert(props3, v106)
		local v107 = (v71[2] + 1) * 40 + -760
		local v108 = row * 40 + -1580
		local v109 = (row + 1) * 40 + -1580
		local v110 = {
			x = (v107 + 760) / 2,
			y = (v108 + v109) / 2,
			w = 760 - v107,
			h = v109 - v108
		}
		v110.kind = "Wall"

		for k2, v111 in {} do
			v110[k2] = v111
		end

		table.insert(props3, v110)
		local v111 = labArea(v71[1], row, v71[2], row)
		local clone = table.clone(v111)
		clone.kind = "SecurityDoor"

		for k2, v112 in { facing = "N", gate = k } or {} do
			clone[k2] = v112
		end

		table.insert(props3, clone)
		table.insert(gates, {
			index = k,
			row = row,
			colFrom = v71[1],
			colTo = v71[2],
			x = v111.x,
			y = v111.y,
			w = v111.w,
			h = v111.h
		})
	end

	for k, v101 in {
		LabTank = {
			[1] = {
				2,
				3,
				5,
				6,
				10,
				11,
				26,
				27,
				31,
				32,
				34,
				35
			},
			[30] = { 3, 4, 33, 34 },
			[32] = { 9, 10, 27, 28 },
			[up(72)] = { 11, 26 } -- inferred equivalent call
		},
		LabConsole = {
			[1] = { 8, 12, 25, 29 },
			[30] = { 9, 28 },
			[32] = { 13, 24 },
			[up(72)] = { 15, 22 } -- inferred equivalent call
		}
	} do
		for k2, v102 in v101 do
			for _, v103 in v102 do
				local v104 = labArea(v103, k2, v103, k2)
				v104.kind = k

				for k3, v105 in { baked = true } or {} do
					v104[k3] = v105
				end

				table.insert(props3, v104)
			end
		end
	end

	local v101 = up(72) * 40 + -1580 -- inferred equivalent call
	local v102 = (up(72) + 1) * 40 + -1580 -- inferred equivalent call
	local v103 = {
		x = -340,
		y = (v101 + v102) / 2,
		w = 40,
		h = v102 - v101
	}
	v103.kind = "SpecimenTank"

	local tanks = { nil, nil, nil, nil }

	for k, v105 in { tank = 1, facing = "S", baked = true } or {} do
		v103[k] = v105
	end

	local v105 = up(72) * 40 + -1580 -- inferred equivalent call
	local v106 = (up(72) + 1) * 40 + -1580 -- inferred equivalent call
	local v107 = {
		x = -220,
		y = (v105 + v106) / 2,
		w = 40,
		h = v106 - v105
	}
	v107.kind = "SpecimenTank"

	for k, v108 in { tank = 2, facing = "S", baked = true } or {} do
		v107[k] = v108
	end

	local v108 = up(72) * 40 + -1580 -- inferred equivalent call
	local v109 = (up(72) + 1) * 40 + -1580 -- inferred equivalent call
	local v110 = {
		x = 220,
		y = (v108 + v109) / 2,
		w = 40,
		h = v109 - v108
	}
	v110.kind = "SpecimenTank"

	for k, v111 in { tank = 3, facing = "S", baked = true } or {} do
		v110[k] = v111
	end

	local v111 = up(72) * 40 + -1580 -- inferred equivalent call
	local v112 = (up(72) + 1) * 40 + -1580 -- inferred equivalent call
	local v113 = {
		x = 340,
		y = (v111 + v112) / 2,
		w = 40,
		h = v112 - v111
	}
	v113.kind = "SpecimenTank"

	for k, v114 in { tank = 4, facing = "S", baked = true } or {} do
		v113[k] = v114
	end

	tanks[1], tanks[2], tanks[3], tanks[4] = v103, v107, v110, v113

	for _, v114 in tanks do
		table.insert(props3, v114)
	end

	local jails = {}

	for _, v115 in {
		{ 7, 12, "E" },
		{ 30, 12, "W" },
		{ 11, 23, "E" },
		{ 26, 23, "W" }
	} do
		local col = v115[1]
		local row = v115[2]
		local side = v115[3]
		local v119 = labArea(col, row, col, row)
		local v120

		if side == "E" then
			v120 = col + 2
		elseif side == "W" then
			v120 = col - 2
		else
			v120 = col
		end

		local v121

		if side == "S" then
			v121 = row + 1
		elseif side == "N" then
			v121 = row - 1
		else
			v121 = row
		end

		local v122 = labArea(v120, v121, v120, v121)
		local v123 = labArea(col - 1, row, col + 1, row)
		local v124 = {
			jail = #jails + 1,
			baked = true
		}
		v123.kind = "LabTrap"

		for k, v125 in v124 or {} do
			v123[k] = v125
		end

		table.insert(props3, v123)
		table.insert(jails, {
			x = v119.x,
			y = v119.y - 4,
			base = v119.y + v119.h / 2,
			col = col,
			row = row,
			front = { x = v122.x, y = v122.y },
			side = side
		})
	end

	local rooms = {}

	for _, v116 in v72 do
		local v117 = labArea(v116.c1, v116.r1, v116.c2, v116.r2)
		rooms[v116.id] = {
			left = v117.x - v117.w / 2,
			right = v117.x + v117.w / 2,
			top = v117.y - v117.h / 2,
			bottom = v117.y + v117.h / 2
		}
	end

	local lab = rooms.Lab
	local cell1 = rooms.Cell1
	return {
		tiles = values,
		props = props3,
		doors = doors3,
		tanks = tanks,
		jails = jails,
		gates = gates,
		rooms = rooms,
		sectionOrder = { "Cell1", "Hall", "Cell2", "Lab" },
		overseer = {
			landing = { x = 0, y = -1340 },
			hatch = { x = 0, y = -1592 },
			eye = {
				x = 0,
				y = lab.top + 260,
				ceilingY = -1560
			},
			core = { x = 0, y = -1520 },
			ceilingY = -1593,
			arms = {
				{
					home = { x = -300, y = -1410 },
					down = {
						x = -300,
						y = lab.top + 520
					}
				},
				{
					home = { x = 0, y = -1310 },
					down = {
						x = 0,
						y = lab.top + 620
					}
				},
				{
					home = { x = 300, y = -1410 },
					down = {
						x = 300,
						y = lab.top + 520
					}
				}
			}
		},
		spawns = {
			{
				x = -300,
				y = cell1.top + 120
			},
			{
				x = 300,
				y = cell1.top + 120
			},
			{
				x = -300,
				y = cell1.bottom - 120
			},
			{
				x = 300,
				y = cell1.bottom - 120
			}
		},
		bounds = { minX = -760, minY = -1580, maxX = 760, maxY = 1580 },
		camera = { minX = -760, maxX = 760, minY = -1780, maxY = 1580 },
		startX = 20,
		startY = (cell1.top + cell1.bottom) / 2
	}
end

local v71 = zombieLab()

local Maps = { nil, nil, nil, nil, nil, nil }
local v72 = {
	id = "Rooftops",
	name = "Rooftops",
	description = "Three rooftops and their bridges. Zombies burst out of stairwells and climb the ledges",
	theme = "StreetBelow",
	posterTheme = "Rooftop",
	poster = {
		boss = "Giant",
		crowd = { "Walker", "Runner", "Spitter", "Exploder", "Brute" }
	},
	tileSize = 40,
	tiles = v,
	bounds = v28,
	world = v28,
	walls = {},
	props = props,
	doors = doors,
	climb = true,
	bossMusic = "BossRoofMusic",
	spawnJitter = 10,
	decor = {
		{ kind = "Helipad", x = v3, y = v4, radius = 170 }
	},
	playerSpawns = {
		{
			x = v3 - 40,
			y = v4 - 10
		},
		{
			x = v3 + 40,
			y = v4 - 10
		},
		{
			x = v3 - 40,
			y = v4 + 60
		},
		{
			x = v3 + 40,
			y = v4 + 60
		}
	}
}

local v73 = {
	id = "Crossroads",
	hidden = true,
	name = "Ruined Crossroads",
	description = "A barricaded fort in the middle of a four-way crossing",
	theme = "CityArena",
	posterTheme = "City",
	poster = {
		boss = "Giant",
		crowd = { "Walker", "Runner", "Spitter", "Exploder", "Brute" }
	},
	bounds = { minX = -1100, minY = -740, maxX = 1100, maxY = 740 },
	world = { minX = -1520, minY = -1160, maxX = 1520, maxY = 1160 },
	walls = perimeter(),
	gates = {
		{ x = 0, y = -760, w = 140, h = 40 },
		{ x = 0, y = 760, w = 140, h = 40 },
		{ x = -1120, y = 0, w = 40, h = 140 },
		{ x = 1120, y = 0, w = 40, h = 140 }
	},
	props = {
		{
			kind = "Car",
			x = -540,
			y = -360,
			w = 130,
			h = 64
		},
		{
			kind = "Car",
			x = 560,
			y = 370,
			w = 130,
			h = 64
		},
		{
			kind = "Car",
			x = 820,
			y = -560,
			w = 64,
			h = 130
		},
		{
			kind = "Crates",
			x = 530,
			y = -370,
			w = 90,
			h = 90
		},
		{
			kind = "Crates",
			x = -860,
			y = 560,
			w = 90,
			h = 90
		},
		{
			kind = "Barrels",
			x = -840,
			y = -560,
			w = 60,
			h = 44
		},
		{
			kind = "Lamp",
			x = -112,
			y = -112,
			w = 12,
			h = 12,
			facing = 1
		},
		{
			kind = "Lamp",
			x = 112,
			y = -112,
			w = 12,
			h = 12,
			facing = -1
		},
		{
			kind = "Lamp",
			x = -112,
			y = 112,
			w = 12,
			h = 12,
			facing = 1
		},
		{
			kind = "Lamp",
			x = 112,
			y = 112,
			w = 12,
			h = 12,
			facing = -1
		}
	},
	spawns = {
		{ x = 0, y = -890 },
		{ x = 0, y = 890 },
		{ x = -1250, y = 0 },
		{ x = 1250, y = 0 }
	},
	spawnJitter = 70,
	lots = { "Parking", "Forecourt", "Court", "Dirt" },
	decor = {
		{ kind = "Floodlight", x = -130, y = -746 },
		{ kind = "Floodlight", x = 130, y = 748 },
		{ kind = "Floodlight", x = -1108, y = 130 },
		{ kind = "Floodlight", x = 1108, y = -130 },
		{
			kind = "ParkingBank",
			x = -900,
			y = -660,
			count = 4,
			vertical = true
		},
		{
			kind = "Puddle",
			x = -38,
			y = -300,
			w = 70,
			h = 40
		},
		{
			kind = "Puddle",
			x = 420,
			y = 26,
			w = 90,
			h = 46
		},
		{
			kind = "Puddle",
			x = -700,
			y = -250,
			w = 60,
			h = 34
		},
		{
			kind = "Puddle",
			x = 700,
			y = 560,
			w = 110,
			h = 60
		},
		{
			kind = "Puddle",
			x = -360,
			y = 620,
			w = 64,
			h = 36
		},
		{
			kind = "Scorch",
			x = 330,
			y = -250,
			w = 120,
			h = 90
		},
		{
			kind = "Scorch",
			x = -620,
			y = 250,
			w = 100,
			h = 80
		},
		{ kind = "Leaves", x = -600, y = 520, radius = 150 },
		{ kind = "Leaves", x = -300, y = 300, radius = 110 },
		{ kind = "Leaves", x = 180, y = -200, radius = 90 },
		{ kind = "Leaves", x = 640, y = -640, radius = 120 }
	},
	buildings = { seed = 11 },
	playerSpawns = {
		{ x = -45, y = -40 },
		{ x = 45, y = -40 },
		{ x = -45, y = 40 },
		{ x = 45, y = 40 }
	}
}

local v74 = {
	id = "CargoShip",
	name = "Cargo Ship",
	description = "Three ships lashed together at sea. Zombies climb aboard and pour out of the holds",
	view = "Ships",
	music = "ShipMusic",
	bossMusic = "BossShipMusic",
	theme = "Sea",
	posterTheme = "ShipDeck",
	poster = {
		boss = "Giant",
		crowd = { "Walker", "Runner", "Spitter", "Exploder", "Brute" }
	},
	tileSize = 40,
	tiles = tiles,
	ships = {
		{ hull = "Cargo", col = 20, row = 15 },
		{ hull = "Fishing", col = 15, row = 5 },
		{ hull = "Yacht", col = 34, row = 28 }
	},
	bounds = v47,
	world = v47,
	walls = {},
	props = props2,
	doors = doors2,
	climb = true,
	spawnJitter = 10,
	seed = 21,
	playerSpawns = {
		{
			x = v6 - 40,
			y = v11 - 30
		},
		{
			x = v6 + 40,
			y = v11 - 30
		},
		{
			x = v6 - 40,
			y = v11 + 40
		},
		{
			x = v6 + 40,
			y = v11 + 40
		}
	}
}

local v75 = {
	id = "Subway",
	name = "Subway",
	description = v55 and "Zombies pour out of a wrecked train and climb up from the tracks" or "A dark subway station. Zombies climb up from the tracks and pour down the stairs",
	art = v55 and "SubwayTrain" or nil,
	view = "Subway",
	music = "SubwayMusic",
	bossMusic = "BossSubwayMusic",
	theme = "Subway",
	posterTheme = "SubwayPlatform",
	poster = {
		boss = "Giant",
		crowd = { "Walker", "Runner", "Spitter", "Exploder", "Brute" }
	},
	tileSize = 40,
	tiles = 0,
	bounds = 0,
	world = 0,
	walls = 0,
	props = 0,
	doors = 0,
	bossDoor = 0,
	doorTell = 0,
	climb = true,
	spawnJitter = 10,
	seed = 31,
	playerSpawns = 0
}

v = if v55 then v55.tiles else v48
v75.tiles = v
v = if v55 then v55.bounds else world
v75.bounds = v

if v55 then
	world = v55.bounds
end

v75.world = world
v75.walls = {}
v = if v55 then v55.props else v51
v75.props = v
v = if v55 then v55.doors else v52
v75.doors = v
v = if v55 then v55.bossDoor else nil
v75.bossDoor = v
v75.doorTell = v55 and true or nil

v = { nil, nil, nil, nil }

v3 = if v55 then v55.startX else v14
local v76 = {
	x = v3 - 40,
	y = 0
}
v3 = if v55 then v55.startY else v30
v76.y = v3 - 30

v3 = if v55 then v55.startX else v14
local v77 = {
	x = v3 + 40,
	y = 0
}
v3 = if v55 then v55.startY else v30
v77.y = v3 - 30

v3 = if v55 then v55.startX else v14
local v78 = {
	x = v3 - 40,
	y = 0
}
v3 = if v55 then v55.startY else v30
v78.y = v3 + 40

if v55 then
	v14 = v55.startX
end

local v79 = {
	x = v14 + 40,
	y = 0
}

if v55 then
	v30 = v55.startY
end

v79.y = v30 + 40
v[1], v[2], v[3], v[4] = v76, v77, v78, v79
v75.playerSpawns = v

Maps[1], Maps[2], Maps[3], Maps[4], Maps[5], Maps[6] = v72, v73, v74, v75, {
	id = "KrakenDeck",
	name = "Kraken Deck",
	description = "A lone ship in a storm. Team up to beat the Zombie Kraken",
	hidden = true,
	raid = true,
	art = "KrakenDeck",
	view = "Ships",
	music = "RaidTentacleMusic",
	bossMusic = "RaidHeadMusic",
	theme = "Sea",
	posterTheme = "ShipDeck",
	poster = {
		boss = "Giant",
		crowd = { "Walker", "Runner", "Spitter", "Exploder", "Brute" }
	},
	tileSize = 40,
	tiles = v70.tiles,
	ships = {
		{ hull = "Cargo", col = 20, row = 11 }
	},
	bounds = v70.bounds,
	world = v70.bounds,
	walls = {},
	props = v70.props,
	doors = {},
	spawns = v70.spawns,
	climb = true,
	spawnJitter = 10,
	seed = 41,
	tentacles = v70.tentacles,
	krakenHead = v70.head,
	raidDeck = v70.deck,
	storm = {
		color = Color3.fromRGB(6, 10, 28),
		transparency = 0.65,
		lightning = {
			every = { 6, 11 },
			cover = 0.55,
			flash = 0.18,
			boltY = -480
		}
	},
	climbSides = v70.climbSides,
	camera = v70.camera,
	helipad = v70.helipad,
	playerSpawns = {
		{
			x = v70.startX - 40,
			y = v70.startY - 40
		},
		{
			x = v70.startX + 40,
			y = v70.startY - 40
		},
		{
			x = v70.startX - 40,
			y = v70.startY + 40
		},
		{
			x = v70.startX + 40,
			y = v70.startY + 40
		}
	}
}, {
	id = "ZombieLab",
	name = "Zombie Lab",
	description = "An underground zombie lab. Team up to beat the Overseer",
	hidden = true,
	raid = true,
	art = "ZombieLab",
	view = "Lab",
	music = "LabCellMusic",
	bossMusic = "LabBossMusic",
	escapeMusic = "LabEscapeMusic",
	theme = "Subway",
	posterTheme = "SubwayPlatform",
	poster = {
		boss = "Giant",
		crowd = { "Walker", "Runner", "Spitter", "Exploder", "Brute" }
	},
	tileSize = 40,
	tiles = v71.tiles,
	bounds = v71.bounds,
	world = v71.bounds,
	walls = {},
	props = v71.props,
	doors = v71.doors,
	spawns = v71.spawns,
	climb = false,
	spawnJitter = 10,
	seed = 53,
	floorAbove = 200,
	raidSkin = "lab",
	labGates = v71.gates,
	labTanks = v71.tanks,
	labJails = v71.jails,
	labRooms = v71.rooms,
	labOrder = v71.sectionOrder,
	overseer = v71.overseer,
	floorLights = true,
	camera = v71.camera,
	playerSpawns = {
		{
			x = v71.startX - 40,
			y = v71.startY - 40
		},
		{
			x = v71.startX + 40,
			y = v71.startY - 40
		},
		{
			x = v71.startX - 40,
			y = v71.startY + 40
		},
		{
			x = v71.startX + 40,
			y = v71.startY + 40
		}
	}
}

if PixelSwitch.config.mode == "on" then
	for _, v80 in Maps do
		if not PixelSwitch.maps[v80.id] then
			v80.hidden = true
		end
	end
end

return Maps