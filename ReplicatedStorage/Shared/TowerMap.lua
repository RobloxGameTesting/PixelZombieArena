local Platformer = require(script.Parent.Platformer)

local TowerMap = {}

TowerMap.THIN = {
	["="] = true,
	["~"] = true,
	_ = true,
	x = true,
	["^"] = true
}

TowerMap.SOLID = { ["#"] = true, ["<"] = true, [">"] = true }
TowerMap.PERCH = "o"
TowerMap.endless = {
	{
		reach = 0.9,
		width = 1,
		crumble = 0.1,
		crumbleTime = 0.8,
		elves = 1,
		hazard = 0.25
	},
	{
		reach = 0.91,
		width = 1,
		crumble = 0.2,
		crumbleTime = 0.7,
		elves = 1,
		hazard = 0.25
	},
	{
		reach = 0.92,
		width = 1,
		crumble = 0.3,
		crumbleTime = 0.6,
		elves = 2,
		hazard = 0.5
	},
	{
		reach = 0.93,
		width = 1,
		crumble = 0.4,
		crumbleTime = 0.55,
		elves = 2,
		hazard = 0.5
	},
	{
		reach = 0.95,
		width = 1,
		crumble = 0.5,
		crumbleTime = 0.5,
		elves = 3,
		hazard = 0.5,
		bigElf = true
	}
}

TowerMap.sections = {
	{
		reach = 0.55,
		width = 3,
		crumble = 0,
		crumbleTime = 0.8,
		elves = 0,
		hazard = 0
	},
	{
		reach = 0.65,
		width = 2.5,
		crumble = 0,
		crumbleTime = 0.8,
		elves = 0.4,
		hazard = 0,
		bounce = 0.12
	},
	{
		reach = 0.72,
		width = 2,
		crumble = 0.15,
		crumbleTime = 0.8,
		elves = 0.67,
		hazard = 0.3
	},
	{
		reach = 0.8,
		width = 2,
		crumble = 0.2,
		crumbleTime = 0.8,
		elves = 1,
		hazard = 0.4,
		bigElf = true
	}
}

local function nextRandom(p: number) -- 2 equivalent calls inferred from this helper
	return p * 48271 % 2147483647
end

local function rng(seed: number, p: number) -- 1 equivalent call inferred from this helper
	local random = nextRandom((seed + p * 7919 + 1) % 2147483647 * 48271 % 2147483647) -- inferred equivalent call
	local v = random == 0 and 1 or random

	return function()
		v = nextRandom(v) -- inferred equivalent call
		return (v - 1) / 2147483646
	end
end

function TowerMap.reach(p: number, p2, flag: boolean?)
	local v = p2 or Platformer.defaults
	local tile = Platformer.TILE
	local v2 = math.sqrt(2 * v.gravity * v.jumpHeight * (flag and (v.bounce or 1.6) or 1))
	local v3 = p * tile
	local v4 = v2 * v2 - 2 * v.gravity * v3

	if v4 < 0 then
		return 0
	end

	local v5 = (v2 + math.sqrt(v4)) / v.gravity
	return v.run * v5 / tile
end

local function isSurface(value: string, value2: string?): boolean
	for i = 2, #value - 1 do
		local v = string.sub(value, i, i)

		if TowerMap.THIN[v] then
			return true
		end

		if v ~= "#" then
			continue
		end

		local v2 = not value2 and "." or string.sub(value2, i, i)

		if not TowerMap.SOLID[v2] then
			return true
		end
	end

	return false
end

local function countSteps(list, p: string)
	local result = {}

	for i = #list, 1, -1 do
		if isSurface(list[i], list[i - 1]) then
			table.insert(result, i)
		end
	end

	if #result ~= 10 then
		error(`TowerMap: chunk {p} has {#result} step rows (needs {10})`)
	end

	return result
end

local v = { 4, 8 }

local v2 = {
	{ 1, 0.4 },
	{ 2, 0.6 }
}

local function generate(data, p: number, data2, p2)
	local cols = data.cols
	local v3 = rng(data.seed, p) -- inferred equivalent call
	local v4 = cols - 1

	local v5 = v3() < 0.5 and -1 or 1
	local v6 = p2
	local v7 = false
	local v8 = {}
	local v9 = 2

	for _, v10 in data.tower.milestones or {} do
		if v10.step == (p - 1) * 10 then
			v7 = true
		end
	end

	for i = 1, 10 do
		local v10 = v6.ch == "^"
		local v11 = 2

		if i == 1 and v7 and not v10 then
			v11 = 2
		elseif v10 then
			v11 = if v3() < 0.5 then 3 else 4
		else
			local v12 = v3()

			for _, v13 in v2 do
				v12 -= v13[2]

				if v12 < 0 then
					v11 = v13[1]
					break
				end
			end
		end

		local width = data2.width
		local v12 = math.floor(width) + (v3() < width - math.floor(width) and 1 or 0)

		local v13 = v6.c2 - v6.c1
		local c1

		if cols - 3 <= v13 then
			c1 = math.floor(v3() * (v4 - 2 - v12 + 2)) + 2
		else
			local v14 = math.max(
				1,
				math.max(1, (math.floor(TowerMap.reach(v11, data.params, v10) * data2.reach + 0.72))) - (v3() < 0.5 and 1 or 0)
			)
			local count = 0

			repeat
				if v5 > 0 then
					c1 = v6.c2 + 1 + v14
				else
					c1 = v6.c1 - 1 - v14 - v12 + 1
				end

				if c1 < v9 or v4 < c1 + v12 - 1 then
					v5 = -v5
					c1 = nil
				end

				count += 1
			until c1 or count >= 2

			if not c1 then
				local v15

				if v5 > 0 then
					v15 = v6.c2 + 1
				else
					v15 = v6.c1 - v12
				end

				c1 = math.clamp(v15, v9, v4 - v12 + 1)
			end
		end

		local ch = i ~= 10 and i ~= 1 and v3() < data2.crumble and "x"
			or i ~= 10 and data2.bounce and v3() < data2.bounce and "^"
			or "="

		v6 = {
			row = v6.row - v11,
			c1 = c1,
			c2 = c1 + v12 - 1,
			ch = ch
		}
		v5 = -v5

		table.insert(v8, v6)
	end

	if data.starAt == p then
		local v10 = v8[10]
		local c1 = math.floor(cols / 2) - 4 + 1
		local c2 = c1 + 8 - 1
		v10.c1 = c1
		v10.c2 = c2
		v10.ch = "="
	end

	local row = v8[10].row
	local v10 = p2.row - 1
	local v11 = {}

	for i = row, v10 do
		local v12 = table.create(cols, ".")
		v12[1] = "#"
		v12[cols] = "#"
		v11[i] = v12
	end

	for _, v12 in v8 do
		for i = v12.c1, v12.c2 do
			v11[v12.row][i] = v12.ch
		end
	end

	local elves = data2.elves
	local v12 = math.floor(elves) + (v3() < elves - math.floor(elves) and 1 or 0)
	local tile = Platformer.TILE
	local v13 = {}

	for _, elve in data.elves do
		table.insert(v13, {
			row = math.floor(elve.y / tile + 0.5) + 1,
			c = math.floor(elve.x / tile + 0.5)
		})
	end

	local function clear(row2: number, c: number): boolean
		for _, v14 in v13 do
			if v14.c == c and math.abs(v14.row - row2) <= 3 then
				return false
			end
		end

		return true
	end

	local function cellAt(i: number, p3: number) -- 1 equivalent call inferred from this helper
		if row <= i and i <= v10 then
			return v11[i][p3]
		end

		return data.lookup(p3, i)
	end

	local function elfRoom(row2: number, p3: number): boolean
		if row2 - 3 < row then
			return false
		end

		local v14

		if p3 == 2 then
			v14 = 2 + 1
		else
			v14 = p3 - 1
		end

		for i = row2 - 3, row2 + 2 do
			for _, v15 in { p3, v14 } do
				local v16 = cellAt(i, v15) -- inferred equivalent call

				if TowerMap.THIN[v16] or v16 == "#" then
					return false
				end
			end
		end

		return true
	end

	local v14 = {}

	for i = 3, 9 do
		local v15 = v8[i]

		if not (row <= v15.row - 1) then
			continue
		end

		for _, v16 in { 2, v4 } do
			local v17

			if v16 == 2 then
				v17 = v15.c1 - 2 - 1
			else
				v17 = v16 - v15.c2 - 1
			end

			if not (v[1] <= v17 and v17 <= v[2] and v11[v15.row][v16] == "." and v11[v15.row - 1][v16] == ".") then
				continue
			end

			if not elfRoom(v15.row, v16) then
				continue
			end

			table.insert(v14, { row = v15.row, c = v16 })
		end
	end

	local count = 0

	while count < v12 and #v14 > 0 do
		local v15 = table.remove(v14, math.floor(v3() * #v14) + 1)

		if not clear(v15.row, v15.c) then
			continue
		end

		v11[v15.row][v15.c] = TowerMap.PERCH
		v11[v15.row - 1][v15.c] = v3() < data2.hazard and "B" or "E"
		table.insert(v13, { row = v15.row, c = v15.c })
		count += 1
	end

	local result = {}

	for i = row, v10 do
		table.insert(result, table.concat(v11[i]))
	end

	local rows = {}

	for k, v15 in v8 do
		rows[k] = v15.row
	end

	return result, rows, {}
end

function TowerMap.build(tower, chunkDefs, p)
	local tile = Platformer.TILE
	local cols = tower.cols or 28
	local v3 = {
		tower = tower,
		seed = tower.seed or 1,
		cols = cols,
		params = p or Platformer.defaults,
		width = cols * tile,
		startX = cols / 2 * tile,
		startY = 0,
		chunks = {},
		rowChunk = {},
		stepRow = {},
		rowStep = {},
		movers = {},
		wind = {},
		crumble = {},
		runStart = {},
		elves = {},
		cannons = {},
		handChunks = tower.order and #tower.order or 0,
		starAt = tower.starChunk or 40,
		chunkDefs = chunkDefs,
		lookup = nil,
		isGone = nil,
		touchCrumble = nil,
		onChunk = nil
	}

	v3.stepRow[0] = 1
	v3.rowStep[1] = 0
	function v3.lookup(p2: number, p3: number)
		if p2 < 1 or cols < p2 then
			return "."
		end

		if p3 >= 1 then
			return "#"
		end

		local v4 = v3.rowChunk[p3]

		if not v4 then
			TowerMap.ensure(v3, p3)
			v4 = v3.rowChunk[p3]

			if not v4 then
				return "."
			end
		end

		local chunk = v3.chunks[v4]
		local v5 = string.sub(chunk.rows[p3 - chunk.top + 1], p2, p2)
		return if v5 == "E" or v5 == "B" or v5 == "o" then "." else v5
	end

	function v3.isGone(p2: number, p3: number, p4: number): boolean
		local v4 = TowerMap.runKey(v3, p2, p3)
		local v5 = v3.crumble[v4]

		if not v5 then
			return false
		end

		local chunk = v3.chunks[v3.rowChunk[p3]]
		local crumbleTime = chunk and chunk.crumbleTime or 0.8

		if v5 + crumbleTime + 3 <= p4 then
			v3.crumble[v4] = nil
			return false
		end

		return v5 + crumbleTime <= p4
	end

	function v3.touchCrumble(p2: number, p3: number, p4: number)
		local v4 = TowerMap.runKey(v3, p2, p3)

		if not v3.crumble[v4] then
			v3.crumble[v4] = p4
		end
	end
	TowerMap.ensure(v3, -1)
	return v3
end

function TowerMap.runKey(p, p2: number, p3: number)
	local v3 = p3 * 64 + p2
	local v4 = p.runStart[v3]

	if v4 then
		return p3 * 64 + v4
	end

	local lookup = p.lookup(p2, p3)

	while p2 > 1 and p.lookup(p2 - 1, p3) == lookup do
		p2 -= 1
	end

	p.runStart[v3] = p2
	return p3 * 64 + p2
end

local function knobsOf(data, p: number) -- 1 equivalent call inferred from this helper
	if data.starAt < p then
		local v3 = math.min(4, (p - data.starAt - 1) // 10)
		return TowerMap.endless[v3 + 1], 5, v3
	end

	local v3 = math.min(4, (p - 1) // 10 + 1)
	return TowerMap.sections[v3], v3, nil
end

local function addChunk(data)
	local chunk2 = #data.chunks + 1
	local chunk = data.chunks[chunk2 - 1]
	local v3

	if chunk then
		local stepRow = chunk.stepRows[10]
		local row = chunk.rows[stepRow - chunk.top + 1]
		local v4 = nil
		local ch = nil
		local v5 = nil

		for i = 2, data.cols - 1 do
			local v6 = string.sub(row, i, i)

			if not (TowerMap.THIN[v6] or v6 == "#") then
				continue
			end

			v5 = i
			v4 = v4 or i
			ch = ch or v6
		end

		v3 = {
			row = stepRow,
			c1 = v4 or 2,
			c2 = v5 or data.cols - 1,
			ch = ch
		}
	else
		v3 = {
			row = 1,
			c1 = 2,
			c2 = data.cols - 1
		}
	end

	local bottom = v3.row - 1
	local id = data.tower.order and data.tower.order[chunk2]
	local v4 = id and data.chunkDefs and data.chunkDefs.chunks[id]
	local v5, section, tier = knobsOf(data, chunk2) -- inferred equivalent call
	local crumbleTime = v5.crumbleTime
	local bigElf = v5.bigElf == true
	local rows, stepRows, wind, movers

	if v4 then
		rows = v4.rows
		local v6 = countSteps(rows, id)
		local v7 = bottom - #rows + 1
		stepRows = {}

		for k, v8 in v6 do
			stepRows[k] = v7 + v8 - 1
		end

		section = v4.section or section
		wind = {}
		movers = {}

		for _, v8 in v4.wind or {} do
			local v9 = v8.dir == "left" and -1 or v8.dir == "right" and 1 or tonumber(v8.dir) or 0
			table.insert(wind, {
				top = v7 + v8.top - 1,
				bottom = v7 + v8.bottom - 1,
				dir = math.sign(v9),
				every = math.max(0.5, tonumber(v8.every) or 4),
				push = tonumber(v8.push) or 1.5
			})
		end

		for _, v8 in v4.movers or {} do
			table.insert(movers, {
				row = v7 + v8.row - 1,
				from = v8.from,
				to = v8.to,
				width = v8.width,
				period = v8.period
			})
		end

		crumbleTime = v4.crumbleTime or crumbleTime
		bigElf = v4.bigElf == true or bigElf
	else
		rows, stepRows, wind = generate(data, chunk2, v5, v3)
		movers = {}

		if #rows + stepRows[10] - 1 ~= bottom then
			error(`TowerMap: generated chunk {chunk2} does not sit on the last one`)
		end
	end

	local top = bottom - #rows + 1

	if not v4 then
		id = nil
	end

	local v6 = {
		index = chunk2,
		id = id,
		section = section,
		tier = tier,
		top = top,
		bottom = bottom,
		rows = rows,
		stepRows = stepRows,
		movers = movers,
		wind = wind,
		crumbleTime = crumbleTime,
		bigElf = bigElf,
		shortcut = v4 ~= nil and v4.shortcut == true
	}

	data.chunks[chunk2] = v6

	for i = top, bottom do
		data.rowChunk[i] = chunk2
	end

	for k, v7 in stepRows do
		local v8 = (chunk2 - 1) * 10 + k
		data.stepRow[v8] = v7
		data.rowStep[v7] = v8
	end

	local tile = Platformer.TILE

	for k, v7 in rows do
		local v8 = top + k - 1

		for i = 1, #v7 do
			local v9 = string.sub(v7, i, i)

			if v9 == "E" or v9 == "B" then
				table.insert(data.elves, {
					x = (i - 0.5) * tile,
					y = v8 * tile,
					chunk = chunk2,
					big = v9 == "B" or bigElf and #data.elves % 2 == 1
				})
			elseif v9 == ">" or v9 == "<" then
				table.insert(data.cannons, {
					x = (i - 0.5) * tile,
					y = (v8 - 0.5) * tile,
					dir = v9 == ">" and 1 or -1,
					chunk = chunk2
				})
			end
		end
	end

	for _, v7 in movers do
		table.insert(data.movers, v7)
	end

	if data.onChunk then
		data.onChunk(v6)
	end

	return v6
end

function TowerMap.ensure(p, p2: number, value: number?)
	local v3 = value or 400

	while v3 > 0 do
		local chunk = p.chunks[#p.chunks]

		if chunk and chunk.top <= p2 then
			break
		end

		addChunk(p)
		v3 -= 1
	end
end

function TowerMap.ensureStep(p, p2: number)
	while #p.chunks * 10 < p2 do
		addChunk(p)
	end
end

function TowerMap.stepOf(p, p2: number)
	return p.rowStep[p2]
end

function TowerMap.stepSpot(data, p: number)
	TowerMap.ensureStep(data, p)
	local v3 = data.stepRow[p]

	if not v3 then
		return nil, nil
	end

	local tile = Platformer.TILE

	if v3 == 1 then
		return data.startX, 0
	end

	local v4 = 2
	local v5 = 0
	local v6 = nil
	local v7 = nil

	while v4 <= data.cols - 1 do
		local lookup = data.lookup(v4, v3)

		if TowerMap.THIN[lookup] or lookup == "#" then
			local v8 = v4

			while v4 + 1 <= data.cols - 1 and data.lookup(v4 + 1, v3) == lookup do
				v4 += 1
			end

			if v5 < v4 - v8 + 1 then
				v5 = v4 - v8 + 1
				v7 = v4
				v6 = v8
			end
		end

		v4 += 1
	end

	if v6 then
		return (v6 - 1 + v7) / 2 * tile, (v3 - 1) * tile
	end

	return nil, (v3 - 1) * tile
end

function TowerMap.sectionOf(p, p2: number)
	if p2 <= 0 then
		return 1
	end

	TowerMap.ensureStep(p, p2)
	local chunk = p.chunks[(p2 - 1) // 10 + 1]
	return if chunk then chunk.section else 1
end

TowerMap.STEPS = 10
TowerMap.MAX_RISE = 2
TowerMap.BOUNCE_RISE = 4
TowerMap.PERCH_GAP = v
TowerMap.PERCH_ROWS = 3

return TowerMap