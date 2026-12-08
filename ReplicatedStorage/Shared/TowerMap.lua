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

TowerMap.hard = {
	{
		reach = 0.85,
		crumble = 0.4,
		crumbleTime = 0.6,
		crumbleRun = 2,
		elves = 2,
		hazard = 0.4,
		lineRun = 2,
		throwGap = { 2.4, 3.6 }
	},
	{
		reach = 0.9,
		crumble = 0.5,
		crumbleTime = 0.5,
		crumbleRun = 3,
		elves = 3,
		hazard = 0.4,
		lineRun = 3,
		throwGap = { 2.4, 3.6 }
	},
	{
		reach = 0.9,
		crumble = 0.55,
		crumbleTime = 0.5,
		crumbleRun = 4,
		elves = 3.3,
		hazard = 14 / 33,
		lineRun = 3,
		throwGap = { 2.3, 3.4 }
	},
	{
		reach = 0.9,
		crumble = 0.6,
		crumbleTime = 0.45,
		crumbleRun = 4,
		elves = 3.6,
		hazard = 4 / 9,
		lineRun = 3,
		throwGap = { 2.2, 3.1 }
	},
	{
		reach = 0.9,
		crumble = 0.65,
		crumbleTime = 0.45,
		crumbleRun = 4,
		elves = 4,
		hazard = 0.5,
		lineRun = 3,
		throwGap = { 2.2, 3.1 }
	}
}

local v = { 1.3, 1.35, 1.5, 1.35, 1.55 }

local v2 = {
	["gift2026_hard:20261218"] = {
		14,
		27,
		28,
		35,
		57,
		59,
		62,
		68,
		73,
		107,
		116
	}
}

local v3 = { 1.2, 1.1, 1.2, 1.5, 2 }

local v4 = {
	{ 2, 0.3 },
	{ 3, 0.45 },
	{ 4, 0.25 }
}

local v5 = { 2, 3 }

local v6 = { 4, 17 }

local v7 = { 6, 14 }

TowerMap.HARD_REST = 50
TowerMap.HARD_REST_WIDTH = 4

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

local function rng(p: number, p2: number) -- 3 equivalent calls inferred from this helper
	local random = nextRandom((p + p2 * 7919 + 1) % 2147483647 * 48271 % 2147483647) -- inferred equivalent call
	local v8 = random == 0 and 1 or random

	return function()
		v8 = nextRandom(v8) -- inferred equivalent call
		return (v8 - 1) / 2147483646
	end
end

function TowerMap.reach(p: number, p2, flag: boolean?)
	local v8 = p2 or Platformer.defaults
	local tile = Platformer.TILE
	local v9 = math.sqrt(2 * v8.gravity * v8.jumpHeight * (flag and (v8.bounce or 1.6) or 1))
	local v10 = p * tile
	local v11 = v9 * v9 - 2 * v8.gravity * v10

	if v11 < 0 then
		return 0
	end

	local v12 = (v9 + math.sqrt(v11)) / v8.gravity
	return v8.run * v12 / tile
end

local function isSurface(value: string, value2: string?): boolean
	for i = 2, #value - 1 do
		local v8 = string.sub(value, i, i)

		if TowerMap.THIN[v8] then
			return true
		end

		if v8 ~= "#" then
			continue
		end

		local v9 = not value2 and "." or string.sub(value2, i, i)

		if not TowerMap.SOLID[v9] then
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

local v8 = { 4, 8 }

local v9 = {
	{ 1, 0.4 },
	{ 2, 0.6 }
}

local function generate(data, p: number, data2, p2)
	local cols = data.cols
	local v10 = rng(data.seed, p) -- inferred equivalent call
	local v11 = cols - 1

	local v12 = v10() < 0.5 and -1 or 1
	local v13 = p2
	local v14 = false
	local v15 = {}
	local v16 = 2

	for _, v17 in data.tower.milestones or {} do
		if v17.step == (p - 1) * 10 then
			v14 = true
		end
	end

	for i = 1, 10 do
		local v17 = v13.ch == "^"
		local v18 = 2

		if i == 1 and v14 and not v17 then
			v18 = 2
		elseif v17 then
			v18 = if v10() < 0.5 then 3 else 4
		else
			local v19 = v10()

			for _, v20 in v9 do
				v19 -= v20[2]

				if v19 < 0 then
					v18 = v20[1]
					break
				end
			end
		end

		local width = data2.width
		local v19 = math.floor(width) + (v10() < width - math.floor(width) and 1 or 0)

		local v20 = v13.c2 - v13.c1
		local c1

		if cols - 3 <= v20 then
			c1 = math.floor(v10() * (v11 - 2 - v19 + 2)) + 2
		else
			local v21 = math.max(
				1,
				math.max(1, (math.floor(TowerMap.reach(v18, data.params, v17) * data2.reach + 0.72))) - (v10() < 0.5 and 1 or 0)
			)
			local count = 0

			repeat
				if v12 > 0 then
					c1 = v13.c2 + 1 + v21
				else
					c1 = v13.c1 - 1 - v21 - v19 + 1
				end

				if c1 < v16 or v11 < c1 + v19 - 1 then
					v12 = -v12
					c1 = nil
				end

				count += 1
			until c1 or count >= 2

			if not c1 then
				local v22

				if v12 > 0 then
					v22 = v13.c2 + 1
				else
					v22 = v13.c1 - v19
				end

				c1 = math.clamp(v22, v16, v11 - v19 + 1)
			end
		end

		local ch = i ~= 10 and i ~= 1 and v10() < data2.crumble and "x"
			or i ~= 10 and data2.bounce and v10() < data2.bounce and "^"
			or "="

		v13 = {
			row = v13.row - v18,
			c1 = c1,
			c2 = c1 + v19 - 1,
			ch = ch
		}
		v12 = -v12

		table.insert(v15, v13)
	end

	if data.starAt == p then
		local v17 = v15[10]
		local c1 = math.floor(cols / 2) - 4 + 1
		local c2 = c1 + 8 - 1
		v17.c1 = c1
		v17.c2 = c2
		v17.ch = "="
	end

	local row = v15[10].row
	local v17 = p2.row - 1
	local v18 = {}

	for i = row, v17 do
		local v19 = table.create(cols, ".")
		v19[1] = "#"
		v19[cols] = "#"
		v18[i] = v19
	end

	for _, v19 in v15 do
		for i = v19.c1, v19.c2 do
			v18[v19.row][i] = v19.ch
		end
	end

	local elves = data2.elves
	local v19 = math.floor(elves) + (v10() < elves - math.floor(elves) and 1 or 0)
	local tile = Platformer.TILE
	local v20 = {}

	for i = #data.elves, 1, -1 do
		local elve = data.elves[i]

		if elve.chunk < p - 2 then
			break
		end

		table.insert(v20, {
			row = math.floor(elve.y / tile + 0.5) + 1,
			c = math.floor(elve.x / tile + 0.5)
		})
	end

	local function clear(row2: number, c: number): boolean
		for _, v21 in v20 do
			if v21.c == c and math.abs(v21.row - row2) <= 3 then
				return false
			end
		end

		return true
	end

	local function cellAt(i: number, p3: number) -- 1 equivalent call inferred from this helper
		if row <= i and i <= v17 then
			return v18[i][p3]
		end

		return data.lookup(p3, i)
	end

	local function elfRoom(row2: number, p3: number): boolean
		if row2 - 3 < row then
			return false
		end

		local v21

		if p3 == 2 then
			v21 = 2 + 1
		else
			v21 = p3 - 1
		end

		for i = row2 - 3, row2 + 2 do
			for _, v22 in { p3, v21 } do
				local v23 = cellAt(i, v22) -- inferred equivalent call

				if TowerMap.THIN[v23] or v23 == "#" then
					return false
				end
			end
		end

		return true
	end

	local v21 = {}

	for i = 3, 9 do
		local v22 = v15[i]

		if not (row <= v22.row - 1) then
			continue
		end

		for _, v23 in { 2, v11 } do
			local v24

			if v23 == 2 then
				v24 = v22.c1 - 2 - 1
			else
				v24 = v23 - v22.c2 - 1
			end

			if not (v8[1] <= v24 and v24 <= v8[2] and v18[v22.row][v23] == "." and v18[v22.row - 1][v23] == ".") then
				continue
			end

			if not elfRoom(v22.row, v23) then
				continue
			end

			table.insert(v21, { row = v22.row, c = v23 })
		end
	end

	local count = 0

	while count < v19 and #v21 > 0 do
		local v22 = table.remove(v21, math.floor(v10() * #v21) + 1)

		if not clear(v22.row, v22.c) then
			continue
		end

		v18[v22.row][v22.c] = TowerMap.PERCH
		v18[v22.row - 1][v22.c] = v10() < data2.hazard and "B" or "E"
		table.insert(v20, { row = v22.row, c = v22.c })
		count += 1
	end

	local result = {}

	for i = row, v17 do
		table.insert(result, table.concat(v18[i]))
	end

	local rows = {}

	for k, v22 in v15 do
		rows[k] = v22.row
	end

	return result, rows, {}
end

local function planHard(state, p: number, p2, p3)
	local cols = state.cols
	local v10 = rng(state.seed, p) -- inferred equivalent call
	local v11 = 2
	local v12 = cols - 1
	local v13 = p * 10 % TowerMap.HARD_REST == 0 and 10 or nil
	local result = {}
	local hardDrift = state.hardDrift

	if not hardDrift then
		hardDrift = {
			dir = v10() < 0.5 and -1 or 1,
			left = 0,
			kind = "leg",
			cells = 0,
			changes = 0,
			history = {}
		}
		state.hardDrift = hardDrift
	end

	local v14 = p3
	local v15

	if p > 1 then
		v15 = p3.c2 - p3.c1 + 1 == TowerMap.HARD_REST_WIDTH
	else
		v15 = false
	end

	local v16 = math.max(v11, v6[1])
	local v17 = math.min(v12, v6[2] + (cols - 20))

	local function newLeg()
		local kind = nil
		local left = nil

		for _ = 1, 6 do
			if v10() < 0.06 then
				left = v5[1] + math.floor(v10() * (v5[2] - v5[1] + 1))
				kind = "ladder"
			else
				left = v4[#v4][1]
				local v18 = v10()
				kind = "leg"

				for _, v19 in v4 do
					v18 -= v19[2]

					if v18 < 0 then
						left = v19[1]
						break
					end
				end
			end

			local v18 = kind .. left
			local history = hardDrift.history

			if history[1] ~= v18 or history[2] ~= v18 then
				break
			end
		end

		table.insert(hardDrift.history, 1, kind .. left)
		hardDrift.history[3] = nil
		local v18 = hardDrift
		local v19 = hardDrift
		hardDrift.kind = kind
		v18.left = left
		v19.cells = 0

		local dir = -(hardDrift.lastDir or hardDrift.dir)
		local v20

		if dir > 0 then
			v20 = v17 - v14.c2
		else
			v20 = v14.c1 - v16
		end

		local v21 = hardDrift

		if not (v20 >= 4) then
			dir = -dir
		end

		v21.dir = dir
	end

	for i = 1, 10 do
		local v18 = v10()
		local v19 = 2

		for _, v20 in v9 do
			v18 -= v20[2]

			if v18 < 0 then
				v19 = v20[1]
				break
			end
		end

		local rise = i == 1 and v15 and 2 or v19

		local v20 = i ~= v13 and 1 or TowerMap.HARD_REST_WIDTH

		local v21 = v14.c2 - v14.c1
		local c1

		if cols - 3 <= v21 then
			c1 = math.floor(v10() * (v12 - 2 - v20 + 2)) + 2
		else
			local v22 = math.max(1, (math.floor(TowerMap.reach(rise, state.params, false) * p2.reach + 0.72)))
			local lastGap = math.max(1, v22 - (v10() < 0.5 and 1 or 0))
			local function at(p4: number) -- 3 equivalent calls inferred from this helper
				if p4 > 0 then
					return v14.c2 + 1 + lastGap
				end

				return v14.c1 - 1 - lastGap - v20 + 1
			end

			if hardDrift.left <= 0 then
				newLeg()
			end

			local v23 = hardDrift.dir

			if hardDrift.kind == "ladder" and hardDrift.cells > 0 then
				v23 = -hardDrift.lastDir
			end

			if hardDrift.lastDir and v23 ~= hardDrift.lastDir and hardDrift.changes >= 3 then
				v23 = hardDrift.lastDir
			end

			if
				hardDrift.lastDir
				and v23 ~= hardDrift.lastDir
				and hardDrift.lastGap
				and hardDrift.lastGap < lastGap
				and v22 - 1 >= 1
			then
				lastGap = v22 - 1
			end

			c1 = at(v23) -- inferred equivalent call
			local v24 = math.abs(c1 - v14.c1)

			if c1 < v16 or v17 < c1 + v20 - 1 or hardDrift.kind == "leg" and hardDrift.cells + v24 > 14 then
				hardDrift.left = 0
				newLeg()
				v23 = hardDrift.dir

				if hardDrift.lastDir and v23 ~= hardDrift.lastDir and hardDrift.changes >= 3 then
					v23 = hardDrift.lastDir
				end

				c1 = at(v23) -- inferred equivalent call
			end

			if not (v11 <= c1 and c1 + v20 - 1 <= v12) then
				v23 = -v23
				c1 = math.clamp(at(v23), v11, v12 - v20 + 1) -- inferred equivalent call
			end

			if hardDrift.lastDir and v23 ~= hardDrift.lastDir then
				hardDrift.changes += 1
			else
				hardDrift.changes = 0
			end

			hardDrift.lastDir = v23

			if hardDrift.kind ~= "leg" then
				v23 = hardDrift.dir
			end

			hardDrift.dir = v23
			hardDrift.cells += math.abs(c1 - v14.c1)
			hardDrift.left -= 1
			hardDrift.lastGap = lastGap
		end

		local v22 = {
			row = v14.row - rise,
			c1 = c1,
			c2 = c1 + v20 - 1,
			ch = "=",
			rise = rise
		}
		table.insert(result, v22)
		v14 = v22
	end

	return result
end

local function generateHard(state, chunk: number, data, data2, p)
	local cols = state.cols
	local v10 = rng(state.seed + 104729, chunk) -- inferred equivalent call
	local v11 = cols - 1
	local v12 = chunk == 1
	local v13 = chunk * 10 % TowerMap.HARD_REST == 0 and 10 or nil
	state.hardPlans = state.hardPlans or {}
	local hardPlan = state.hardPlans[chunk]
	state.hardPlans[chunk] = nil
	local v14

	if hardPlan and hardPlan.row == data2.row and hardPlan.c1 == data2.c1 and hardPlan.c2 == data2.c2 then
		v14 = hardPlan.platforms
	else
		v14 = planHard(state, chunk, data, data2)
	end

	local platforms

	if p then
		local v15 = v14[10]
		platforms = planHard(state, chunk + 1, p, { row = v15.row, c1 = v15.c1, c2 = v15.c2 })
		state.hardPlans[chunk + 1] = {
			platforms = platforms,
			row = v15.row,
			c1 = v15.c1,
			c2 = v15.c2
		}
	end

	local clone = table.clone(v14)

	for _, v15 in platforms or {} do
		table.insert(clone, v15)
	end

	local row = v14[10].row
	local v15 = data2.row - 1
	local v16 = {}

	for i = row, v15 do
		local v17 = table.create(cols, ".")
		v17[1] = "#"
		v17[cols] = "#"
		v16[i] = v17
	end

	for _, v17 in v14 do
		for i = v17.c1, v17.c2 do
			v16[v17.row][i] = "="
		end
	end

	local tile = Platformer.TILE
	local halfWidth = state.params.width / 2
	local v17 = (chunk - 1) * 10

	state.hardLedges = state.hardLedges or {}
	local v18 = {}
	local v19 = {}

	for i = #state.hardLedges, 1, -1 do
		local hardLedge = state.hardLedges[i]

		if hardLedge.chunk < chunk - 3 then
			break
		end

		for j = hardLedge.c1, hardLedge.c2 do
			v18[hardLedge.row * 64 + j] = hardLedge.backStep
		end
	end

	local v20 = {}

	for k, v21 in clone do
		v20[v21.row] = k
	end

	local function cellOf(i: number, i2: number)
		if row <= i and i <= v15 then
			return v16[i][i2]
		end

		if not (i < row) then
			return state.lookup(i2, i)
		end

		if i2 <= 1 or cols <= i2 then
			return "#"
		end

		local v21 = v20[i]
		local v22 = v21 and clone[v21]

		if v22 and v22.c1 <= i2 and i2 <= v22.c2 then
			return "="
		end

		return "."
	end

	local function landStep(p2: number, row2: number)
		local v21 = math.floor((p2 - halfWidth) / tile) + 1
		local v22 = math.floor((p2 + halfWidth) / tile) + 1

		for i = row2 + 1, row2 + 600 do
			if i >= 1 then
				return 0
			end

			for j = v21, v22 do
				local v23 = cellOf(i, j)

				if TowerMap.THIN[v23] or v23 == "#" and j > 1 and j < cols then
					local v24 = v18[i * 64 + j]

					if v24 then
						return v24
					end

					if v20[i] then
						return v17 + v20[i]
					end

					return state.rowStep[i] or 0
				end
			end
		end

		return 0
	end

	local v21 = {}

	for i = math.max(1, v17 - 6), v17 do
		local row2 = state.stepRow[i]

		if not row2 then
			continue
		end

		for j = 2, cols - 1 do
			if TowerMap.THIN[state.lookup(j, row2)] then
				local c2 = j

				while c2 + 1 <= cols - 1 and TowerMap.THIN[state.lookup(c2 + 1, row2)] do
					c2 += 1
				end

				table.insert(v21, { step = i, row = row2, c1 = j, c2 = c2 })
				break
			end
		end
	end

	for k, v22 in clone do
		table.insert(v21, {
			step = v17 + k,
			row = v22.row,
			c1 = v22.c1,
			c2 = v22.c2
		})
	end

	local function canJump(p2: number, p3: number, p4: number, row2: number, c1: number, c2: number): boolean -- 1 equivalent call inferred from this helper
		local v22 = p2 - row2

		if v22 < 1 or v22 > 2 then
			return false
		end

		return math.max(0, c1 - p4 - 1, p3 - c2 - 1) <= math.floor(TowerMap.reach(v22, state.params, false) * 0.85 + 0.72)
	end

	local function canReach(p2: number, p3: number, p4: number, p5: number, p6: number, p7: number): boolean -- 4 equivalent calls inferred from this helper
		local v22 = p2 - p5

		if v22 < 1 or v22 > 3 then
			return false
		end

		return math.max(0, p6 - p4 - 1, p3 - p7 - 1) <= math.floor(TowerMap.reach(v22, state.params, false) + 0.72)
	end

	local function dropSpots(p2, p3)
		local v22 = p3.c1 > p2.c2 and 1 or -1
		local v23

		if v22 > 0 then
			v23 = p2.c2 * tile + halfWidth + 1
		else
			v23 = (p2.c1 - 1) * tile - halfWidth - 1
		end

		local v24

		if v22 > 0 then
			v24 = (p3.c1 - 1) * tile - halfWidth - 1
		else
			v24 = p3.c2 * tile + halfWidth + 1
		end

		if (v24 - v23) * v22 <= 0 then
			return nil
		end

		return { v23, (v23 + v24) / 2, v24 }
	end

	local function ledgeFair(p2: number, p3: number, p4: number, maxValue: number): boolean
		local v22 = {}

		for i = 1, #clone - 1 do
			local v23 = clone[i]

			if not (v23.row < p2) then
				continue
			end

			local v24 = dropSpots(v23, clone[i + 1])

			if not v24 then
				continue
			end

			v22[i] = {}

			for k, v25 in v24 do
				v22[i][k] = landStep(v25, v23.row)
			end
		end

		local v23 = v16[p2]
		local v24 = v16[p2]
		v23[p3] = "="
		v24[p4] = "="
		local v25 = p2 * 64 + p3
		local v26 = p2 * 64 + p4
		v18[v25] = maxValue
		v18[v26] = maxValue
		local count = 0
		local count2 = 0
		local v27 = false

		for k, v28 in v22 do
			local v29 = clone[k]
			local v30 = dropSpots(v29, clone[k + 1])

			for k2, v31 in v30 do
				local v32 = landStep(v31, v29.row)

				if v32 == v28[k2] then
					continue
				end

				local v35 = v17 + k - v32
				local v36 = v17 + k - v28[k2]

				if v35 < 0 then
					v27 = true
				elseif v35 < 3 and v36 >= 3 then
					count += 1
				elseif v36 > 20 and v35 <= 20 then
					count2 += 1
				end
			end
		end

		local v28 = v16[p2]
		local v29 = v16[p2]
		v28[p3] = "."
		v29[p4] = "."
		local v30 = p2 * 64 + p3
		local v31 = p2 * 64 + p4
		v18[v30] = nil
		v18[v31] = nil
		return not v27 and count * 1 < count2
	end

	local function placeLedge(p2: number, p3, p4: number): boolean
		local v22 = {}

		for i = p3.row + v7[1], p3.row + v7[2] do
			if i <= v15 - 1 then
				table.insert(v22, i)
			end
		end

		for i = #v22, 2, -1 do
			local v23 = math.floor(v10() * i) + 1
			local v24 = v22[v23]
			local v25 = v22[i]
			v22[i] = v24
			v22[v23] = v25
		end

		for _, row2 in v22 do
			for _, c1 in { p4 - 1, p4 } do
				local c2 = c1 + 1

				if not (c1 >= 4) or not (c2 <= cols - 3) or v20[row2] then
					continue
				end

				local flag = true

				for i = row2 - 2, row2 + 1 do
					for j = c1 - 1, c2 + 1 do
						if i < row or v15 < i or v16[i][j] ~= "." then
							flag = false
						end
					end
				end

				if not flag then
					continue
				end

				local maxStep = 0
				local maxValue = 0
				local minStep = 1e999

				for _, v23 in v21 do
					if canJump(row2, c1, c2, v23.row, v23.c1, v23.c2) then -- inferred equivalent call
						maxStep = math.max(maxStep, v23.step)
					end

					if canReach(row2, c1, c2, v23.row, v23.c1, v23.c2) then -- inferred equivalent call
						maxValue = math.max(maxValue, v23.step)
					end

					if canReach(v23.row, v23.c1, v23.c2, row2, c1, c2) then -- inferred equivalent call
						minStep = math.min(minStep, v23.step)
					end
				end

				local v23 = false

				for _, hardLedge in state.hardLedges do
					if not (math.abs(hardLedge.row - row2) <= 3 and canReach( -- inferred equivalent call
						row2,
						c1,
						c2,
						hardLedge.row,
						hardLedge.c1,
						hardLedge.c2
					)) then
						continue
					end

					maxValue = math.max(maxValue, hardLedge.backStep)
				end

				for _, hardLedge in state.hardLedges do
					if not (math.abs(hardLedge.row - row2) <= 3 and canReach( -- inferred equivalent call
						hardLedge.row,
						hardLedge.c1,
						hardLedge.c2,
						row2,
						c1,
						c2
					)) then
						continue
					end

					if not (hardLedge.backStep < maxValue) then
						continue
					end

					v23 = true
				end

				if
					not v23
					and maxStep > 0
					and v17 + p2 - 20 <= maxStep
					and maxValue <= v17 + p2 - 4
					and maxValue <= minStep + 3
					and ledgeFair(row2, c1, c2, maxValue)
				then
					local v24 = v16[row2]
					local v25 = v16[row2]
					v24[c1] = "="
					v25[c2] = "="
					local v26 = {
						row = row2,
						c1 = c1,
						c2 = c2,
						backStep = maxValue,
						under = minStep,
						chunk = chunk
					}
					table.insert(v19, v26)
					table.insert(state.hardLedges, v26)
					local v27 = row2 * 64 + c1
					local v28 = row2 * 64 + c2
					v18[v27] = maxValue
					v18[v28] = maxValue
					return true
				end
			end
		end

		return false
	end

	local function tryLedge(i: number, p2, p3)
		local v22 = dropSpots(p2, p3)

		if not v22 then
			return
		end

		for _ = 1, 3 do
			local v23 = {}

			for _, v24 in v22 do
				local loss = v17 + i - landStep(v24, p2.row)

				if loss > 20 then
					table.insert(v23, { x = v24, loss = loss })
				end
			end

			if #v23 == 0 then
				break
			end

			table.sort(v23, function(a, b): boolean
				return a.loss > b.loss
			end)
			local v24 = false

			for _, v25 in v23 do
				if placeLedge(i, p2, math.floor(v25.x / tile) + 1) then
					v24 = true
					break
				end
			end

			if not v24 then
				break
			end
		end
	end

	if not v12 then
		for i = 1, #clone - 1 do
			local v22 = clone[i]
			local v23 = clone[i + 1]

			if v23.c1 > v22.c2 or v23.c2 < v22.c1 then
				tryLedge(i, v22, v23)
			end
		end
	end

	local tile2 = Platformer.TILE
	local v22 = {}

	for i = #state.elves, 1, -1 do
		local elve = state.elves[i]

		if elve.chunk < chunk - 2 then
			break
		end

		table.insert(v22, {
			row = math.floor(elve.y / tile2 + 0.5) + 1,
			c = math.floor(elve.x / tile2 + 0.5)
		})
	end

	local function clear(row2: number, c: number): boolean
		for _, v23 in v22 do
			if v23.c == c and math.abs(v23.row - row2) <= 3 then
				return false
			end
		end

		return true
	end

	local function cellAt(i: number, p2: number) -- 1 equivalent call inferred from this helper
		if row <= i and i <= v15 then
			return v16[i][p2]
		end

		return state.lookup(p2, i)
	end

	local function elfRoom(row2: number, p2: number): boolean
		if row2 - 3 < row then
			return false
		end

		local v23

		if p2 == 2 then
			v23 = 2 + 1
		else
			v23 = p2 - 1
		end

		for i = row2 - 3, row2 + 2 do
			for _, v24 in { p2, v23 } do
				local v25 = cellAt(i, v24) -- inferred equivalent call

				if TowerMap.THIN[v25] or v25 == "#" then
					return false
				end
			end
		end

		return true
	end

	state.hardLane = state.hardLane or {}
	local hardLane = state.hardLane
	local v23 = (chunk - 1) * 10
	local v24 = math.min(#TowerMap.hard, (chunk - 1) // 10 + 1)
	local height = state.params.height
	local function laneOf(p2: number, flag: boolean)
		local v25 = p2 * tile2 - tile2 * 0.9
		local v26 = flag and 12 or 7
		local v27 = {}
		local function test(p3: number, p4: number) -- 2 equivalent calls inferred from this helper
			local v28 = (p4 - 1) * tile2

			if v28 - height < v25 + v26 and v25 - v26 < v28 then
				table.insert(v27, p3)
			end
		end

		for k, v28 in v14 do
			test(v23 + k, v28.row) -- inferred equivalent call
		end

		for i = math.max(1, v23 - 3), v23 do
			local v28 = state.stepRow[i]

			if v28 then
				test(i, v28) -- inferred equivalent call
			end
		end

		return v27
	end

	state.hardCrumble = state.hardCrumble or {}
	local hardCrumble = state.hardCrumble

	local function runOf(item: number, set)
		local v25 = item

		while item - 1 >= 1 and (hardLane[item - 1] or set and set[item - 1]) do
			item -= 1
		end

		while hardLane[v25 + 1] or set and set[v25 + 1] do
			v25 += 1
		end

		return item, v25
	end

	local function laneOk(items): boolean
		local set = {}

		for _, item in items do
			set[item] = true
		end

		for _, item in items do
			local v25, v26 = runOf(item, set)

			if v26 - v25 + 1 > data.lineRun then
				return false
			end

			local count = 0

			for i = v25, v26 do
				if not hardCrumble[i] then
					continue
				end

				count += 1

				if hardCrumble[i - 1] then
					return false
				end
			end

			if count > 1 then
				return false
			end
		end

		return true
	end

	local v25

	if v12 then
		v25 = 0
	else
		local v26 = data.elves * v3[v24]
		v25 = math.floor(v26) + (v10() < v26 - math.floor(v26) and 1 or 0)
	end

	local v26 = {}

	for i = 1, 9 do
		local v27 = v14[i]

		if not (i ~= v13 and row <= v27.row - 1) then
			continue
		end

		for _, v28 in { 2, v11 } do
			local v29

			if v28 == 2 then
				v29 = v27.c1 - 2 - 1
			else
				v29 = v28 - v27.c2 - 1
			end

			if not (v8[1] <= v29 and v29 <= v8[2] and v16[v27.row][v28] == "." and v16[v27.row - 1][v28] == ".") then
				continue
			end

			if not elfRoom(v27.row, v28) then
				continue
			end

			table.insert(v26, { row = v27.row, c = v28, n = i })
		end
	end

	local count = 0

	while count < v25 and #v26 > 0 do
		local v27 = table.remove(v26, math.floor(v10() * #v26) + 1)
		local v28 = v10() < data.hazard
		local v29 = laneOf(v27.row - 1, v28)

		local v30 = (v27.row - 1) * tile2 - tile2 * 0.9
		local v31 = v28 and 12 or 7
		local v32 = false

		for _, v35 in v19 do
			local v36 = (v35.row - 1) * tile2

			if v36 - height < v30 + v31 and v30 - v31 < v36 then
				v32 = true
			end
		end

		if v32 or not clear(v27.row, v27.c) or not laneOk(v29) then
			continue
		end

		v16[v27.row][v27.c] = TowerMap.PERCH
		v16[v27.row - 1][v27.c] = v28 and "B" or "E"
		table.insert(v22, { row = v27.row, c = v27.c })

		for _, v35 in v29 do
			hardLane[v35] = true
		end

		count += 1
	end

	local set = {}

	if not v12 then
		if v13 ~= 1 then
			set[1] = true
		end

		if v13 ~= 2 then
			set[2] = true
		end

		if v13 ~= 3 then
			set[3] = true
		end

		if v13 ~= 4 then
			set[4] = true
		end

		if v13 ~= 5 then
			set[5] = true
		end

		if v13 ~= 6 then
			set[6] = true
		end

		if v13 ~= 7 then
			set[7] = true
		end

		if v13 ~= 8 then
			set[8] = true
		end

		if v13 ~= 9 then
			set[9] = true
		end
	end

	local count2 = 0

	for _ in set do
		count2 += 1
	end

	local v27 = not (count2 > 0) and 0 or math.min(1, data.crumble * 10 / count2 * v[v24])
	local count3 = 0

	for i = 1, 10 do
		local v28 = v14[i]
		local v29 = v23 + i
		local v30

		if set[i] == true then
			v30 = count3 < data.crumbleRun
		else
			v30 = false
		end

		if v30 and hardLane[v29] then
			if hardCrumble[v29 - 1] then
				v30 = false
			else
				local v31 = v29
				local v32 = v31

				while v32 - 1 >= 1 and hardLane[v32 - 1] do
					v32 -= 1
				end

				while hardLane[v31 + 1] do
					v31 += 1
				end

				for j = v32, v31 do
					if hardCrumble[j] then
						v30 = false
						break
					end
				end
			end
		end

		if v30 and v10() < v27 then
			v28.ch = "x"
			v16[v28.row][v28.c1] = "x"
			hardCrumble[v29] = true
			count3 += 1
		else
			count3 = 0
		end
	end

	local result = {}

	for i = row, v15 do
		table.insert(result, table.concat(v16[i]))
	end

	local rows = {}

	for k, v28 in v14 do
		rows[k] = v28.row
	end

	return result, rows, {}
end

function TowerMap.build(tower, chunkDefs, p)
	local tile = Platformer.TILE
	local cols = tower.cols or 28
	local set = {}

	for _, v10 in v2[tostring(tower.id) .. ":" .. tostring(tower.seed or 1)] or {} do
		set[v10] = true
	end

	local v10 = {
		tower = tower,
		calm = set,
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

	v10.stepRow[0] = 1
	v10.rowStep[1] = 0
	function v10.lookup(p2: number, p3: number)
		if p2 < 1 or cols < p2 then
			return "."
		end

		if p3 >= 1 then
			return "#"
		end

		local v11 = v10.rowChunk[p3]

		if not v11 then
			TowerMap.ensure(v10, p3)
			v11 = v10.rowChunk[p3]

			if not v11 then
				return "."
			end
		end

		local chunk = v10.chunks[v11]
		local v12 = string.sub(chunk.rows[p3 - chunk.top + 1], p2, p2)

		if v12 == "E" or v12 == "B" or v12 == "o" then
			return "."
		end

		return v12
	end

	function v10.isGone(p2: number, p3: number, p4: number): boolean
		local v11 = TowerMap.runKey(v10, p2, p3)
		local v12 = v10.crumble[v11]

		if not v12 then
			return false
		end

		local chunk = v10.chunks[v10.rowChunk[p3]]
		local crumbleTime = chunk and chunk.crumbleTime or 0.8

		if v12 + crumbleTime + 3 <= p4 then
			v10.crumble[v11] = nil
			return false
		end

		return v12 + crumbleTime <= p4
	end

	function v10.touchCrumble(p2: number, p3: number, p4: number)
		local v11 = TowerMap.runKey(v10, p2, p3)

		if not v10.crumble[v11] then
			v10.crumble[v11] = p4
		end
	end
	TowerMap.ensure(v10, -1)
	return v10
end

function TowerMap.runKey(p, p2: number, p3: number)
	local v10 = p3 * 64 + p2
	local v11 = p.runStart[v10]

	if v11 then
		return p3 * 64 + v11
	end

	local lookup = p.lookup(p2, p3)

	while p2 > 1 and p.lookup(p2 - 1, p3) == lookup do
		p2 -= 1
	end

	p.runStart[v10] = p2
	return p3 * 64 + p2
end

local function knobsOf(data, p: number)
	if data.tower.hard then
		local v10 = math.min(#TowerMap.hard - 1, (p - 1) // 10)
		return TowerMap.hard[v10 + 1], 5, v10
	end

	if data.starAt < p then
		local v10 = math.min(4, (p - data.starAt - 1) // 10)
		return TowerMap.endless[v10 + 1], 5, v10
	end

	local v10 = math.min(4, (p - 1) // 10 + 1)
	return TowerMap.sections[v10], v10, nil
end

local function addChunk(data)
	local chunk2 = #data.chunks + 1
	local chunk = data.chunks[chunk2 - 1]
	local v10

	if chunk then
		local stepRow = chunk.stepRows[10]
		local row = chunk.rows[stepRow - chunk.top + 1]
		local v11 = nil
		local ch = nil
		local v12 = nil

		for i = 2, data.cols - 1 do
			local v13 = string.sub(row, i, i)

			if not (TowerMap.THIN[v13] or v13 == "#") then
				continue
			end

			v12 = i
			v11 = v11 or i
			ch = ch or v13
		end

		v10 = {
			row = stepRow,
			c1 = v11 or 2,
			c2 = v12 or data.cols - 1,
			ch = ch
		}
	else
		v10 = {
			row = 1,
			c1 = 2,
			c2 = data.cols - 1
		}
	end

	local bottom = v10.row - 1
	local id = data.tower.order and data.tower.order[chunk2]
	local v11 = id and data.chunkDefs and data.chunkDefs.chunks[id]
	local v12, section, tier = knobsOf(data, chunk2)

	local crumbleTime = v12.crumbleTime
	local bigElf = v12.bigElf == true
	local rows, stepRows, wind, movers

	if v11 then
		rows = v11.rows
		local v13 = countSteps(rows, id)
		local v14 = bottom - #rows + 1
		stepRows = {}

		for k, v15 in v13 do
			stepRows[k] = v14 + v15 - 1
		end

		section = v11.section or section
		wind = {}
		movers = {}

		for _, v15 in v11.wind or {} do
			local v16 = v15.dir == "left" and -1 or v15.dir == "right" and 1 or tonumber(v15.dir) or 0
			table.insert(wind, {
				top = v14 + v15.top - 1,
				bottom = v14 + v15.bottom - 1,
				dir = math.sign(v16),
				every = math.max(0.5, tonumber(v15.every) or 4),
				push = tonumber(v15.push) or 1.5
			})
		end

		for _, v15 in v11.movers or {} do
			table.insert(movers, {
				row = v14 + v15.row - 1,
				from = v15.from,
				to = v15.to,
				width = v15.width,
				period = v15.period
			})
		end

		crumbleTime = v11.crumbleTime or crumbleTime
		bigElf = v11.bigElf == true or bigElf
	else
		if data.tower.hard then
			rows, stepRows, wind = generateHard(data, chunk2, v12, v10, knobsOf(data, chunk2 + 1))
		else
			rows, stepRows, wind = generate(data, chunk2, v12, v10)
		end

		movers = {}

		if #rows + stepRows[10] - 1 ~= bottom then
			error(`TowerMap: generated chunk {chunk2} does not sit on the last one`)
		end
	end

	local top = bottom - #rows + 1

	if not v11 then
		id = nil
	end

	local v13 = {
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
		shortcut = v11 ~= nil and v11.shortcut == true
	}

	data.chunks[chunk2] = v13

	for i = top, bottom do
		data.rowChunk[i] = chunk2
	end

	for k, v14 in stepRows do
		local v15 = (chunk2 - 1) * 10 + k
		data.stepRow[v15] = v14
		data.rowStep[v14] = v15
	end

	local tile = Platformer.TILE
	v13.elfFrom = #data.elves + 1

	for k, v14 in rows do
		local v15 = top + k - 1

		for i = 1, #v14 do
			local v16 = string.sub(v14, i, i)

			if v16 == "E" or v16 == "B" then
				local throwGap

				if data.tower.hard then
					throwGap = v12.throwGap
				end

				local every

				if throwGap then
					every = throwGap[1] + (throwGap[2] - throwGap[1]) * (#data.elves * 0.6180339887 % 1)
				end

				if every and chunk2 <= 40 and data.calm[#data.elves + 1] then
					every *= 1.5
				end

				table.insert(data.elves, {
					x = (i - 0.5) * tile,
					y = v15 * tile,
					chunk = chunk2,
					big = v16 == "B" or bigElf and #data.elves % 2 == 1,
					every = every
				})
			elseif v16 == ">" or v16 == "<" then
				table.insert(data.cannons, {
					x = (i - 0.5) * tile,
					y = (v15 - 0.5) * tile,
					dir = v16 == ">" and 1 or -1,
					chunk = chunk2
				})
			end
		end
	end

	v13.elfTo = #data.elves

	for _, v14 in movers do
		table.insert(data.movers, v14)
	end

	if data.onChunk then
		data.onChunk(v13)
	end

	return v13
end

function TowerMap.ensure(p, p2: number, value: number?)
	local v10 = value or 400

	while v10 > 0 do
		local chunk = p.chunks[#p.chunks]

		if chunk and chunk.top <= p2 then
			break
		end

		addChunk(p)
		v10 -= 1
	end
end

function TowerMap.ensureStep(p, p2: number)
	while #p.chunks * 10 < p2 do
		addChunk(p)
	end
end

function TowerMap.chunkRange(p, p2: number, p3: number)
	local tile = Platformer.TILE
	local count = #p.chunks

	if count == 0 then
		return 1, 0
	end

	local function near(p4: number): boolean
		local chunk = p.chunks[p4]
		return p2 <= chunk.bottom * tile and (chunk.top - 1) * tile <= p3
	end

	local v10 = math.floor((p2 + p3) / 2 / tile) + 1
	local v11 = p.rowChunk[v10] or v10 >= 1 and 1 or count
	local v12 = v11 - 1

	while v11 >= 1 do
		local chunk = p.chunks[v11]
		local v13

		if p2 <= chunk.bottom * tile then
			v13 = (chunk.top - 1) * tile <= p3
		else
			v13 = false
		end

		if not v13 then
			break
		end

		v11 -= 1
	end

	local v13 = v11 + 1

	while v12 + 1 <= count do
		local v14 = v12 + 1
		local chunk = p.chunks[v14]
		local v15

		if p2 <= chunk.bottom * tile then
			v15 = (chunk.top - 1) * tile <= p3
		else
			v15 = false
		end

		if not v15 then
			break
		end

		v12 += 1
	end

	return v13, v12
end

function TowerMap.stepOf(p, p2: number)
	return p.rowStep[p2]
end

function TowerMap.stepSpot(data, p: number)
	TowerMap.ensureStep(data, p)
	local v10 = data.stepRow[p]

	if not v10 then
		return nil, nil
	end

	local tile = Platformer.TILE

	if v10 == 1 then
		return data.startX, 0
	end

	local v11 = 2
	local v12 = 0
	local v13 = nil
	local v14 = nil

	while v11 <= data.cols - 1 do
		local lookup = data.lookup(v11, v10)

		if TowerMap.THIN[lookup] or lookup == "#" then
			local v15 = v11

			while v11 + 1 <= data.cols - 1 and data.lookup(v11 + 1, v10) == lookup do
				v11 += 1
			end

			if v12 < v11 - v15 + 1 then
				v12 = v11 - v15 + 1
				v14 = v11
				v13 = v15
			end
		end

		v11 += 1
	end

	if v13 then
		return (v13 - 1 + v14) / 2 * tile, (v10 - 1) * tile
	end

	return nil, (v10 - 1) * tile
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
TowerMap.PERCH_GAP = v8
TowerMap.PERCH_ROWS = 3

return TowerMap