local Fx = require(script.Parent.Parent.Fx)
local MapArt = require(script.Parent.MapArt)
local Shapes = require(script.Parent.Parent.Shapes)

local place = MapArt.place
local shadow = MapArt.shadow
local darken = MapArt.darken

local outline = Shapes.OUTLINE
local v = {
	{ 1, 0 },
	{ -1, 0 },
	{ 0, 1 },
	{ 0, -1 }
}
local v2 = {
	N = { 0, -1 },
	S = { 0, 1 },
	E = { 1, 0 },
	W = { -1, 0 }
}

local vector2 = Vector2.new(-10, 0)
local v3 = { 2.5, 5 }

local v4 = {
	Bridge = {
		x = 0,
		y = 0,
		w = 356,
		h = 440,
		top = 74,
		bottom = 437,
		lamp = { 0.4994, 0.7549 }
	},
	Fishing = {
		x = 364,
		y = 0,
		w = 264,
		h = 260,
		top = 69,
		bottom = 257,
		lamp = { 0.4996, 0.7028 }
	},
	Yacht = {
		x = 636,
		y = 0,
		w = 371,
		h = 230,
		top = 33,
		bottom = 227,
		lamp = { 0.4994, 0.5992 }
	},
	red = {
		x = 0,
		y = 448,
		w = 348,
		h = 240,
		top = 2,
		bottom = 237
	},
	blue = {
		x = 356,
		y = 448,
		w = 348,
		h = 240,
		top = 2,
		bottom = 237
	},
	Hatch = {
		x = 712,
		y = 448,
		w = 292,
		h = 300,
		top = 2,
		bottom = 297,
		lamp = { 0.5003, 0.914 }
	}
}

local v5 = {
	hulls = {
		Cargo = {
			deck = "Steel",
			floor = Color3.fromRGB(122, 136, 130),
			line = Color3.fromRGB(92, 104, 100),
			hull = Color3.fromRGB(168, 62, 46),
			water = Color3.fromRGB(46, 48, 58),
			band = Color3.fromRGB(214, 216, 210),
			rail = Color3.fromRGB(226, 228, 222),
			railFace = Color3.fromRGB(150, 154, 150)
		},
		Fishing = {
			deck = "Planks",
			plank = 16,
			floor = Color3.fromRGB(178, 136, 88),
			line = Color3.fromRGB(134, 98, 60),
			hull = Color3.fromRGB(48, 96, 156),
			water = Color3.fromRGB(30, 40, 58),
			band = Color3.fromRGB(238, 238, 232),
			rail = Color3.fromRGB(238, 238, 230),
			railFace = Color3.fromRGB(168, 170, 164)
		},
		Yacht = {
			deck = "Planks",
			plank = 12,
			floor = Color3.fromRGB(220, 186, 130),
			line = Color3.fromRGB(160, 124, 80),
			hull = Color3.fromRGB(242, 244, 246),
			water = Color3.fromRGB(36, 60, 104),
			band = Color3.fromRGB(36, 60, 104),
			rail = Color3.fromRGB(244, 246, 248),
			railFace = Color3.fromRGB(176, 182, 190)
		}
	},
	foam = Color3.fromRGB(244, 250, 255),
	glint = Color3.fromRGB(236, 248, 255),
	plank = Color3.fromRGB(150, 112, 70),
	plankAlt = Color3.fromRGB(136, 100, 62),
	plankJoint = Color3.fromRGB(94, 68, 42),
	rope = Color3.fromRGB(216, 192, 140),
	post = Color3.fromRGB(116, 86, 54),
	alarm = Color3.fromRGB(240, 70, 50),
	stripeYellow = Color3.fromRGB(222, 182, 52),
	stripeDark = Color3.fromRGB(40, 40, 42)
}

local ShipView = {}
ShipView.__index = ShipView

local function eachRun(p: number, callback, fn)
	local count = 0

	while count < p do
		if callback(count) then
			local v6 = count

			while count + 1 < p and callback(count + 1) do
				count += 1
			end

			fn(v6, count)
		end

		count += 1
	end
end

local function dropCollinear(clone)
	local result = {}

	for k, item in clone do
		local item2 = clone[(k - 2) % #clone + 1]
		local item3 = clone[k % #clone + 1]
		local v6 = item - item2
		local v7 = item3 - item

		if not (math.abs(v6.X * v7.Y - v6.Y * v7.X) > 0.001) then
			continue
		end

		table.insert(result, item)
	end

	return result
end

local function simplifyLine(list)
	local result = { list[1] }

	for i = 2, #list - 1 do
		local v6 = list[i] - list[i - 1]
		local v7 = list[i + 1] - list[i]

		if not (math.abs(v6.X * v7.Y - v6.Y * v7.X) > 0.001) then
			continue
		end

		table.insert(result, list[i])
	end

	table.insert(result, list[#list])
	return result
end

local function crossSpan(outline2, flag: boolean, p: number)
	local minValue = 1e999
	local maxValue = -1e999

	for k, item in outline2 do
		local item2 = outline2[k % #outline2 + 1]
		local v6 = if flag then item.X else item.Y
		local v7 = if flag then item2.X else item2.Y

		if not (v6 ~= v7 and (v6 - p) * (v7 - p) <= 0) then
			continue
		end

		local v8 = (p - v6) / (v7 - v6)
		local v9

		if flag then
			v9 = item.Y + (item2.Y - item.Y) * v8
		else
			v9 = item.X + (item2.X - item.X) * v8
		end

		minValue = math.min(minValue, v9)
		maxValue = math.max(maxValue, v9)
	end

	if minValue < maxValue then
		return minValue, maxValue
	end

	return nil, nil
end

function ShipView:at(p: number, p2: number)
	local tile = self.tiles[p2 + 1]

	if tile and not (p < 0 or #tile <= p) then
		return (string.sub(tile, p + 1, p + 1))
	end

	return "~"
end

function ShipView:tileBox(p: number, p2: number, p3: number, p4: number)
	local size = self.size
	return self.left + p * size, self.top + p2 * size, self.left + (p3 + 1) * size, self.top + (p4 + 1) * size
end

function ShipView:point(p: number, p2: number)
	return Vector2.new(self.left + p * self.size, self.top + p2 * self.size)
end

function ShipView:findGroups(p: string)
	local set = {}
	local groups = {}

	for i = 0, self.rows - 1 do
		for j = 0, self.cols - 1 do
			if set[i * self.cols + j] or self:at(j, i) ~= p then
				continue
			end

			set[i * self.cols + j] = true
			local v6 = {
				{ j, i }
			}
			local v7 = {
				tiles = {},
				minCol = j,
				maxCol = j,
				minRow = i,
				maxRow = i
			}

			while #v6 > 0 do
				local v8 = table.remove(v6)
				table.insert(v7.tiles, v8)
				local minCol = math.min(v7.minCol, v8[1])
				local maxCol = math.max(v7.maxCol, v8[1])
				v7.minCol = minCol
				v7.maxCol = maxCol
				local minRow = math.min(v7.minRow, v8[2])
				local maxRow = math.max(v7.maxRow, v8[2])
				v7.minRow = minRow
				v7.maxRow = maxRow

				for _, v9 in v do
					local v10 = v8[1] + v9[1]
					local v11 = v8[2] + v9[2]
					local v12 = v11 * self.cols + v10

					if set[v12] or self:at(v10, v11) ~= p then
						continue
					end

					set[v12] = true
					table.insert(v6, { v10, v11 })
				end
			end

			table.insert(groups, v7)
		end
	end

	return groups
end

function ShipView:inShip(p: number, p2: number, p3: number): boolean
	if p2 < 0 or p3 < 0 or self.cols <= p2 or self.rows <= p3 then
		return false
	end

	return self.shipOf[p3 * self.cols + p2] == p
end

function ShipView:shipAt(p: number, p2: number)
	return self.ships[self.shipOf[p2 * self.cols + p]]
end

function ShipView:styleAt(p: number, p2: number)
	local shipAt = self:shipAt(p, p2)
	return if shipAt then shipAt.style else v5.hulls.Cargo
end

function ShipView:inBow(p: number, p2: number, value: number?): boolean
	local shipAt = self:shipAt(p, p2)
	return shipAt ~= nil and shipAt.bowFrom ~= nil and shipAt.bowFrom - (value or 0) <= p
end

function ShipView:seamLine(data, flag: boolean, p: number, p2: number, color: Color3, transparency: number)
	local size = self.size
	local v6 = if flag then self.left else self.top
	local v7 = (p - v6) / size
	local v8 = math.floor(v7 + 1e-6)
	local v9 = math.abs(v7 - v8) < 1e-6

	local function covered(p3: number)
		if flag then
			return self:inShip(data.index, v8, p3) and (not v9 or self:inShip(data.index, v8 - 1, p3))
		end

		return self:inShip(data.index, p3, v8) and (not v9 or self:inShip(data.index, p3, v8 - 1))
	end

	local v10

	if flag then
		v10 = self.top
	else
		v10 = self.left
	end

	local v11 = if flag then self.rows else self.cols
	eachRun(v11, covered, function(p3, p4)
		local v12 = v10 + p3 * size
		local v13 = v10 + (p4 + 1) * size
		local bow = data.bow

		if bow then
			local v14, v15 = crossSpan(bow.outline, flag, p)

			if v14 and v15 then
				if flag and v8 >= data.bowFrom then
					v12 = math.min(v12, v14)
					v13 = math.max(v13, v15)
				elseif not flag and p4 + 1 >= data.bowFrom then
					v13 = math.max(v13, v15)
				end
			end
		end

		local midpoint = (v12 + v13) / 2
		local v14 = v13 - v12
		local v15 = { z = 11, transparency = transparency }

		if flag then
			place(self.layers.Ground, p, midpoint, p2, v14, color, v15)
		else
			place(self.layers.Ground, midpoint, p, v14, p2, color, v15)
		end
	end)
end

function ShipView:drawDeck(data)
	local style = data.style
	local v6 = {}

	for i = data.minRow, data.maxRow + 1 do
		local v7 = {}

		if i <= data.maxRow then
			eachRun(self.cols, function(p)
				return self:inShip(data.index, p, i)
			end, function(c1, c2)
				local v8 = c1 * 1000 + c2
				local v9 = v6[v8] or { c1 = c1, c2 = c2, r1 = i }
				v9.r2 = i
				v7[v8] = v9
			end)
		end

		for k, v8 in v6 do
			if v7[k] then
				continue
			end

			local tileBox, v9, v10, v11 = self:tileBox(v8.c1, v8.r1, v8.c2, v8.r2)
			place(self.layers.Ground, (tileBox + v10) / 2, (v9 + v11) / 2, v10 - tileBox, v11 - v9, style.floor, {
				z = 10
			})
		end

		v6 = v7
	end

	local function each(p: number, p2: number, p3: number, plank: number, fn) -- 3 equivalent calls inferred from this helper
		local v7 = p3 + math.ceil((p - p3 + 1) / plank) * plank

		while v7 < p2 do
			fn(v7)
			v7 += plank
		end
	end
	local tileBox, v7, v8, v9 = self:tileBox(data.minCol, data.minRow, data.maxCol, data.maxRow)

	local function fn(p)
		self:seamLine(data, true, p, 2, style.line, 0.35)
	end

	local function fn2(p)
		self:seamLine(data, false, p, 1.5, style.line, 0.3)
	end

	local function fn3(p)
		self:seamLine(data, false, p, 2, style.line, 0.35)
	end

	if style.deck == "Steel" then
		each(tileBox, v8, self.left, 80, fn) -- inferred equivalent call

		each(v7, v9, self.top, 80, fn3) -- inferred equivalent call
	else
		each(v7, v9, self.top, style.plank, fn2) -- inferred equivalent call
	end
end

function ShipView:hullWall(p: number, p2: number, p3: number, data)
	local ground = self.layers.Ground
	local tileBox, _, v6, v7 = self:tileBox(p2, p, p3, p)
	local midpoint = (tileBox + v6) / 2
	local v8 = v6 - tileBox
	place(ground, midpoint, v7 + 23, v8, 46, data.hull, { z = 3, outline = true })
	place(ground, midpoint, v7 + 3.5, v8, 7, data.band, { z = 4 })
	place(ground, midpoint, v7 + 46 - 6, v8, 12, data.water, { z = 4 })
	place(ground, midpoint, v7 + 46, v8 + 6, 8, v5.foam, { z = 5, corner = 4, transparency = 0.3 })
end

function ShipView:horizontalRail(p: number, p2: number, p3: number, p4: number, p5)
	local ground = self.layers.Ground
	local tileBox, v6, v7, v8 = self:tileBox(p2, p, p3, p)

	if not (p4 < 0) then
		v6 = v8
	end

	place(ground, (tileBox + v7) / 2, v6 - p4 * 6 / 2, v7 - tileBox, 6, p5.rail, {
		z = 15,
		outline = true
	})

	if p4 < 0 then
		place(ground, (tileBox + v7) / 2, v6 + 6 + 2, v7 - tileBox, 4, p5.railFace, {
			z = 14,
			outline = true
		})
	end

	for i = tileBox + 20, v7, 40 do
		place(ground, i, v6 - p4 * 6 / 2, 4, 8, darken(p5.rail, 0.3), { z = 16 })
	end
end

function ShipView:verticalRail(p: number, p2: number, p3: number, p4: number, p5)
	local ground = self.layers.Ground
	local tileBox, v6, v7, v8 = self:tileBox(p, p2, p, p3)
	local v9

	if p4 < 0 then
		v9 = tileBox + 3
	else
		v9 = v7 - 3
	end

	if self:at(p, p2 - 1) == "~" then
		v6 += 6
	elseif self:at(p, p2 - 1) == "." and self:at(p + p4, p2 - 1) == "." then
		v6 -= 6
	end

	local flag = true

	if self:at(p, p3 + 1) == "~" then
		v8 -= 6
		flag = false
	elseif self:at(p, p3 + 1) == "." and self:at(p + p4, p3 + 1) == "." then
		v8 += 6
	end

	place(ground, v9, (v6 + v8) / 2, 6, v8 - v6, p5.rail, { z = 16, outline = true })

	if flag then
		place(ground, v9, v8 + 2, 6, 4, p5.railFace, { z = 16, outline = true })
	end
end

function ShipView:drawEdges()
	for i = 0, self.rows - 1 do
		eachRun(self.cols, function(p): boolean
			local v6 = self:at(p, i + 1)
			return self:at(p, i) == "." and (v6 == "~" or v6 == "=") and not self:inBow(p, i)
		end, function(p, p2)
			self:hullWall(i, p, p2, self:styleAt(p, i))
		end)

		for _, v6 in { -1, 1 } do
			local v7 = v6
			local v8 = v6
			eachRun(self.cols, function(p): boolean
				return self:at(p, i) == "." and self:at(p, i + v7) == "~" and not self:inBow(p, i)
			end, function(p, p2)
				self:horizontalRail(i, p, p2, v8, self:styleAt(p, i))
			end)
		end
	end

	for i = 0, self.cols - 1 do
		for _, v6 in { -1, 1 } do
			local v7 = v6
			local v8 = v6
			eachRun(self.rows, function(p): boolean
				local v9 = v7 > 0 and self:inBow(i, p, 1)

				if not v9 then
					if v7 < 0 then
						v9 = self:inBow(i, p)
					else
						v9 = false
					end
				end

				return self:at(i, p) == "." and self:at(i + v7, p) == "~" and not v9
			end, function(p, p2)
				self:verticalRail(i, p, p2, v8, self:styleAt(i, p))
			end)
		end
	end
end

function ShipView:findBow(state)
	local v6 = {}
	local v7 = {}

	for _, tile in state.tiles do
		local v8 = tile[1]
		local v9 = tile[2]
		v6[v8] = math.min(v6[v8] or 1e999, v9)
		v7[v8] = math.max(v7[v8] or -1e999, v9)
	end

	local maxCol = state.maxCol

	while state.minCol < maxCol and (v6[maxCol] ~= state.minRow or v7[maxCol] ~= state.maxRow) do
		maxCol -= 1
	end

	if maxCol == state.maxCol then
		return nil, nil
	end

	state.bowFrom = maxCol + 1
	local vector2s = { Vector2.new(maxCol + 1, state.minRow) }

	for i = maxCol + 1, state.maxCol do
		table.insert(vector2s, Vector2.new(i + 1, v6[i]))
	end

	local vector2s2 = { Vector2.new(state.maxCol + 1, v7[state.maxCol] + 1) }

	for i = state.maxCol - 1, maxCol + 1, -1 do
		table.insert(vector2s2, Vector2.new(i + 1, v7[i] + 1))
	end

	table.insert(vector2s2, Vector2.new(maxCol + 1, state.maxRow + 1))
	return vector2s, vector2s2
end

local function railAlong(group, vector2_2: Vector2, vector2_3: Vector2, vector2_4: Vector2, p: number, color: Color3, p2: number)
	local v6 = vector2_4 * (p / 2)
	Shapes.line(group, vector2_2.X + v6.X, vector2_2.Y + v6.Y, vector2_3.X + v6.X, vector2_3.Y + v6.Y, p, color, {
		z = p2,
		stroke = outline
	})
end

function ShipView:bowShape(p, p2)
	local function world(items)
		local result = {}

		for k, item in items do
			result[k] = self:point(item.X, item.Y)
		end

		return result
	end

	local upper = world(p)
	local lower = world(p2)
	local clone = table.clone(upper)
	table.move(lower, 1, #lower, #clone + 1, clone)
	local outline2 = dropCollinear(clone)
	local total = Vector2.zero

	for _, v6 in outline2 do
		total += v6
	end

	return {
		upper = upper,
		lower = lower,
		outline = outline2,
		center = total / #outline2
	}
end

function ShipView:drawBow(p)
	local style = p.style
	local bow = p.bow
	local upper = bow.upper
	local lower = bow.lower
	local outline2 = bow.outline
	local center = bow.center

	local group = Shapes.group(self.layers.Ground, 0, 0, 10)
	Shapes.polygon(group, outline2, style.floor, { z = 1 })

	local group2 = Shapes.group(self.layers.Ground, 0, 0, 16)
	local v6 = simplifyLine(upper)
	local v7 = simplifyLine(lower)
	local function inwardOf(vector2_2: Vector2, vector2_3: Vector2)
		local unit = (vector2_3 - vector2_2).Unit
		local vector2_4 = Vector2.new(-unit.Y, unit.X)

		if vector2_4:Dot(center - (vector2_2 + vector2_3) / 2) >= 0 then
			return vector2_4
		end

		return -vector2_4
	end

	for i = 1, #v6 - 1 do
		local v8 = v6[i]
		local v9 = v6[i + 1]
		local unit = (v9 - v8).Unit
		local vector2_2 = Vector2.new(-unit.Y, unit.X)

		if not (vector2_2:Dot(center - (v8 + v9) / 2) >= 0) then
			vector2_2 = -vector2_2
		end

		railAlong(group2, v8, v9, vector2_2, 6, style.rail, 2)

		if vector2_2.Y > 0 then
			railAlong(group2, v8 + vector2_2 * 6, v9 + vector2_2 * 6, vector2_2, 4, style.railFace, 1)
		end
	end

	local v8 = v6[#v6]
	local v9 = v7[1]
	local unit = (v9 - v8).Unit
	local vector2_2 = Vector2.new(-unit.Y, unit.X)

	if not (vector2_2:Dot(center - (v8 + v9) / 2) >= 0) then
		vector2_2 = -vector2_2
	end

	railAlong(group2, v8, v9, vector2_2, 6, style.rail, 2)

	for i = 1, #v7 - 1 do
		local v10 = v7[i]
		local v11 = v7[i + 1]
		local unit2 = (v11 - v10).Unit
		local vector2_3 = Vector2.new(-unit2.Y, unit2.X)

		if not (vector2_3:Dot(center - (v10 + v11) / 2) >= 0) then
			vector2_3 = -vector2_3
		end

		railAlong(group2, v10, v11, vector2_3, 6, style.rail, 2)
	end

	local group3 = Shapes.group(self.layers.Ground, 0, 0, 3)

	for i = 1, #v7 - 1 do
		local v10 = v7[i]
		local v11 = v7[i + 1]
		local function band(p2: number, p3: number, color: Color3, p4: number)
			Shapes.polygon(group3, {
				v10 + Vector2.new(0, p2),
				v11 + Vector2.new(0, p2),
				v11 + Vector2.new(0, p3),
				v10 + Vector2.new(0, p3)
			}, color, { z = p4 })
		end
		band(0, 46, style.hull, 1)
		band(0, 7, style.band, 2)
		band(34, 46, style.water, 2)

		Shapes.line(group3, v10.X, v10.Y + 46, v11.X, v11.Y + 46, 1.5, outline, { z = 3 })
		Shapes.line(group3, v10.X, v10.Y + 46, v11.X, v11.Y + 46, 8, v5.foam, {
			z = 4,
			transparency = 0.3
		})
	end

	Shapes.line(group3, v9.X, v9.Y, v9.X, v9.Y + 46, 1.5, outline, { z = 3 })
end

function ShipView:drawPlank(data, object)
	local ground = self.layers.Ground
	local tileBox, v6, v7, v8 = self:tileBox(data.minCol, data.minRow, data.maxCol, data.maxRow)
	local midpoint = (tileBox + v7) / 2
	local midpoint2 = (v6 + v8) / 2
	local v9 = v7 - tileBox
	local v10 = v8 - v6
	local v11 = self:at(data.minCol - 1, data.minRow) == "."
	place(ground, midpoint, midpoint2, v9, v10, v5.plank, { z = 18, outline = true })
	local v12 = if v11 then v9 else v10
	local v13 = math.max(1, (math.floor(v12 / 14)))
	local v14 = v12 / v13

	for i = 0, v13 - 1 do
		local v15 = -v12 / 2 + (i + 0.5) * v14

		if object:NextNumber() < 0.25 then
			if v11 then
				place(ground, midpoint + v15, midpoint2, v14 - 1.5, v10 - 4, v5.plankAlt, { z = 19 })
			else
				place(ground, midpoint, midpoint2 + v15, v9 - 4, v14 - 1.5, v5.plankAlt, { z = 19 })
			end
		end

		if not (i > 0) then
			continue
		end

		local v16 = v15 - v14 / 2

		if v11 then
			place(ground, midpoint + v16, midpoint2, 1.5, v10 - 4, v5.plankJoint, { z = 20 })
		else
			place(ground, midpoint, midpoint2 + v16, v9 - 4, 1.5, v5.plankJoint, { z = 20 })
		end
	end

	for _, v15 in { -1, 1 } do
		if v11 then
			local v16 = midpoint2 + v15 * (v10 / 2 - 3)
			place(ground, midpoint, v16, v9, 3, v5.rope, { z = 21, outline = true })

			for i = tileBox + 6, v7 - 5, (v9 - 12) / math.max(1, (math.round(v9 / 60))) do
				place(ground, i, v16, 7, 7, v5.post, { z = 22, outline = true })
			end
		else
			local v16 = midpoint + v15 * (v9 / 2 - 3)
			place(ground, v16, midpoint2, 3, v10, v5.rope, { z = 21, outline = true })

			for i = v6 + 6, v8 - 5, (v10 - 12) / math.max(1, (math.round(v10 / 60))) do
				place(ground, v16, i, 7, 7, v5.post, { z = 22, outline = true })
			end
		end
	end
end

local v6 = {}

function ShipView:sprite(data, data2)
	local v7 = data2.h / (data.bottom - data.top)
	local v8 = data.w * v7
	local v9 = data.h * v7
	local v10 = data2.x - v8 / 2
	local v11 = data2.y + data2.h / 2 - data.bottom * v7
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.AnchorPoint = Vector2.new(0, 0)
	imageLabel.Position = UDim2.fromScale(v10, v11)
	imageLabel.Size = UDim2.fromOffset(v8, v9)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://85594886724877"
	imageLabel.ImageRectOffset = Vector2.new(data.x, data.y)
	imageLabel.ImageRectSize = Vector2.new(data.w, data.h)
	imageLabel.ZIndex = 2
	imageLabel.Parent = self.layers.Structures
	return v10, v11, v8, v9
end

function ShipView:hazardMat(p: number, p2: number, list)
	local decals = self.layers.Decals

	local v7 = list[2] ~= 0

	for i = 0, 5 do
		local v8 = (i + 0.5) * (26 / 3) + -26
		local v9 = if i % 2 == 0 then v5.stripeYellow else v5.stripeDark

		if v7 then
			place(decals, p + v8, p2, 26 / 3, 18, v9, { z = 1, transparency = 0.15 })
		else
			place(decals, p, p2 + v8, 18, 26 / 3, v9, { z = 1, transparency = 0.15 })
		end
	end
end

function ShipView:doorMarks(data, p, p2: number, p3: number, p4: number, p5: number)
	local v7 = v2[data.facing or "S"]
	local v8 = p2 + p.lamp[1] * p4
	local v9 = p3 + p.lamp[2] * p5
	local v10

	if self.night then
		v10 = self.layers.Night
	else
		v10 = self.layers.Aura
	end

	Fx.glow(v10, v8 + v7[1] * 30, v9 + v7[2] * 30, 150, 150, v5.alarm, 0.2, 2)

	if v7[2] == 0 then
		self:hazardMat(data.x + v7[1] * (data.w / 2 + 11), data.y, v7)
	else
		self:hazardMat(v8, data.y + v7[2] * (data.h / 2 + 11), v7)
	end
end

function v6.BridgeTower(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 3, { z = 1, alpha = 0.32 })
	local bridge = v4.Bridge
	local sprite, v7, v8, v9 = object:sprite(bridge, data)
	object:doorMarks(data, bridge, sprite, v7, v8, v9)
end

function v6.Cabin(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 2, { z = 1, alpha = 0.32 })
	local v7 = if data.model == "Yacht" then v4.Yacht else v4.Fishing
	local sprite, v8, v9, v10 = object:sprite(v7, data)
	object:doorMarks(data, v7, sprite, v8, v9, v10)
end

function v6.Containers(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 2.6, { z = 1, alpha = 0.32 })
	object:sprite(v4[data.color or "red"] or v4.red, data)
end

function v6.Sandbags(p, p2)
	MapArt.sandbags(p.layers.Structures, p2)
end

function v6.Hatch(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 0.8, { z = 1, alpha = 0.3 })
	local hatch = v4.Hatch
	local sprite, v7, v8, v9 = object:sprite(hatch, data)
	object:doorMarks(data, hatch, sprite, v7, v8, v9)
end

function ShipView:resetGlint(p, p2: number, p3: number, p4: number, p5: number, flag: boolean)
	local v7 = p4 / 2 + 80
	local v8 = p5 / 2 + 80

	if flag then
		v7 = (math.random() * 2 - 1) * v7
	end

	p.x = p2 + v7
	p.y = p3 + (math.random() * 2 - 1) * v8
	p.life = v3[1] + math.random() * (v3[2] - v3[1])
	p.age = not flag and 0 or math.random() * p.life
end

function ShipView.new(data)
	local object = setmetatable({}, ShipView)
	local map = data.map
	object.map = map
	object.view = data.view
	object.layers = data.view.layers
	object.night = data.difficulty ~= nil and data.difficulty.night == true
	object.tiles = map.tiles
	object.size = map.tileSize
	local cols = #map.tiles[1]
	local rows = #map.tiles
	object.cols = cols
	object.rows = rows
	local minX = map.bounds.minX
	local minY = map.bounds.minY
	object.left = minX
	object.top = minY
	local random = Random.new(map.seed or 7)

	local groups = object:findGroups(".")
	object.ships = groups
	object.shipOf = {}

	for k, group in groups do
		group.index = k
		group.style = v5.hulls.Cargo

		for _, tile in group.tiles do
			object.shipOf[tile[2] * object.cols + tile[1]] = k
		end
	end

	for _, v7 in map.ships or {} do
		local group = groups[object.shipOf[v7.row * object.cols + v7.col]]

		if group then
			group.style = v5.hulls[v7.hull] or v5.hulls.Cargo
		end
	end

	for _, group in groups do
		local bow, v7 = object:findBow(group)

		if bow then
			group.bow = object:bowShape(bow, v7)
		end

		object:drawDeck(group)

		if group.bow then
			object:drawBow(group)
		end
	end

	object:drawEdges()

	for _, v7 in object:findGroups("=") do
		object:drawPlank(v7, random)
	end

	for k, v7 in map.props do
		local v8 = v6[v7.kind]

		if v8 then
			v8(object, v7, k)
		end
	end

	object.drift = data.groundDrift or vector2
	object.glints = {}

	for _ = 1, 36 do
		local frame = place(object.layers.Ground, 0, 0, 12, 2, v5.glint, {
			z = 2,
			corner = 1,
			transparency = 1
		})
		table.insert(object.glints, {
			frame = frame,
			x = 0,
			y = 0,
			age = 0,
			life = 1,
			placed = false
		})
	end

	return object
end

function ShipView:update(p: number, p2: number, p3: number)
	local visibleSize, v7 = self.view:getVisibleSize()
	local v8 = self.drift.X * p
	local v9 = self.drift.Y * p

	for _, glint in self.glints do
		if not glint.placed then
			glint.placed = true
			self:resetGlint(glint, p2, p3, visibleSize, v7, true)
		end

		glint.age += p
		glint.x += v8
		glint.y += v9

		if glint.age >= glint.life then
			self:resetGlint(glint, p2, p3, visibleSize, v7, true)
		else
			local v10 = math.abs(glint.y - p3)

			if v7 / 2 + 80 < v10 then
				self:resetGlint(glint, p2, p3, visibleSize, v7, true)
			elseif glint.x < p2 - visibleSize / 2 - 80 then
				self:resetGlint(glint, p2, p3, visibleSize, v7, false)
			end
		end

		local v10 = glint.age / glint.life
		glint.frame.Position = UDim2.fromScale(glint.x, glint.y)
		glint.frame.BackgroundTransparency = 1 - math.sin(v10 * 3.141592653589793) * 0.75
	end
end

return ShipView