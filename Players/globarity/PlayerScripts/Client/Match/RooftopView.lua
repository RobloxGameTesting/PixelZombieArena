local Fx = require(script.Parent.Parent.Fx)
local MapArt = require(script.Parent.MapArt)
local Shapes = require(script.Parent.Parent.Shapes)

local place = MapArt.place
local shadow = MapArt.shadow
local blob = MapArt.blob
local crack = MapArt.crack
local lighten = MapArt.lighten
local darken = MapArt.darken

local outline = Shapes.OUTLINE

local v = { 30, 82 }

local color = Color3.fromRGB(255, 210, 130)

local v2 = {
	Penthouse = {
		x = 0,
		y = 0,
		w = 394,
		h = 520,
		lamp = { 0.4654, 0.7541 },
		hazard = { 0.4693, 0.8508 }
	},
	HutFront = {
		x = 402,
		y = 0,
		w = 145,
		h = 192,
		lamp = { 0.4987, 0.5745 },
		hazard = { 0.4993, 0.7524 }
	},
	HutSide = {
		x = 555,
		y = 0,
		w = 183,
		h = 192,
		lamp = { 0.8681, 0.3244 },
		hazard = { 0.9433, 0.3498 },
		body = 0.7914
	}
}

local v3 = {
	AcFan = {
		x = 0,
		y = 0,
		w = 174,
		h = 176,
		body = 0.868,
		hole = { 0.437, 0.4048, 0.4807 }
	},
	Rotor = { x = 182, y = 0, w = 109, h = 112 },
	AcLow = {
		x = 581,
		y = 0,
		w = 172,
		h = 124,
		body = 0.866
	},
	Crates = { x = 0, y = 400, w = 157, h = 144 }
}

local v4 = {
	{ 1, 0 },
	{ -1, 0 },
	{ 0, 1 },
	{ 0, -1 }
}
local v5 = {
	N = { 0, -1 },
	S = { 0, 1 },
	E = { 1, 0 },
	W = { -1, 0 }
}
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.3, 0.15),
	NumberSequenceKeypoint.new(1, 1)
})

local v6 = {
	haze = Color3.fromRGB(14, 18, 28),
	roofs = {
		{
			pattern = "Pavers",
			floor = Color3.fromRGB(134, 132, 124),
			alt = Color3.fromRGB(124, 122, 115),
			joint = Color3.fromRGB(106, 104, 98),
			lip = Color3.fromRGB(176, 172, 160),
			lipFace = Color3.fromRGB(112, 108, 100),
			facade = Color3.fromRGB(128, 78, 62)
		},
		{
			pattern = "Membrane",
			floor = Color3.fromRGB(150, 140, 118),
			alt = Color3.fromRGB(140, 130, 108),
			joint = Color3.fromRGB(122, 112, 92),
			lip = Color3.fromRGB(188, 180, 158),
			lipFace = Color3.fromRGB(122, 114, 96),
			facade = Color3.fromRGB(88, 98, 112)
		},
		{
			pattern = "Gravel",
			floor = Color3.fromRGB(100, 108, 100),
			alt = Color3.fromRGB(88, 96, 88),
			joint = Color3.fromRGB(80, 86, 80),
			lip = Color3.fromRGB(156, 160, 148),
			lipFace = Color3.fromRGB(100, 104, 96),
			facade = Color3.fromRGB(104, 76, 66)
		}
	},
	window = Color3.fromRGB(34, 40, 52),
	windowLit = Color3.fromRGB(226, 190, 120),
	gravel = { Color3.fromRGB(132, 136, 128), Color3.fromRGB(76, 82, 76), Color3.fromRGB(114, 118, 108) },
	stain = Color3.fromRGB(72, 72, 68),
	tar = Color3.fromRGB(46, 46, 48),
	puddle = Color3.fromRGB(64, 78, 92),
	puddleShine = Color3.fromRGB(150, 172, 188),
	drain = Color3.fromRGB(36, 36, 38),
	drainFrame = Color3.fromRGB(104, 106, 108),
	plank = Color3.fromRGB(132, 100, 66),
	plankAlt = Color3.fromRGB(118, 88, 58),
	plankJoint = Color3.fromRGB(86, 62, 40),
	rail = Color3.fromRGB(104, 108, 114),
	railDark = Color3.fromRGB(56, 58, 64),
	alarm = Color3.fromRGB(240, 70, 50),
	stripeYellow = Color3.fromRGB(222, 182, 52),
	stripeDark = Color3.fromRGB(40, 40, 42),
	pad = Color3.fromRGB(78, 80, 84),
	padLine = Color3.fromRGB(232, 232, 224),
	padLight = Color3.fromRGB(170, 236, 120)
}

local RooftopView = {}
RooftopView.__index = RooftopView

local function eachRun(p: number, fn, fn2)
	local count = 0

	while count < p do
		if fn(count) then
			local v7 = count

			while count + 1 < p and fn(count + 1) do
				count += 1
			end

			fn2(v7, count)
		end

		count += 1
	end
end

function RooftopView:at(p: number, p2: number)
	local tile = self.tiles[p2 + 1]

	if tile and not (p < 0 or #tile <= p) then
		return (string.sub(tile, p + 1, p + 1))
	end

	return "~"
end

function RooftopView:tileBox(p: number, p2: number, p3: number, p4: number)
	local size = self.size
	return self.left + p * size, self.top + p2 * size, self.left + (p3 + 1) * size, self.top + (p4 + 1) * size
end

function RooftopView:tileCenter(p: number, p2: number)
	return self.left + (p + 0.5) * self.size, self.top + (p2 + 0.5) * self.size
end

function RooftopView:findGroups(p: string)
	local set = {}
	local groups = {}

	for i = 0, self.rows - 1 do
		for j = 0, self.cols - 1 do
			if set[i * self.cols + j] or self:at(j, i) ~= p then
				continue
			end

			set[i * self.cols + j] = true
			local v7 = {
				{ j, i }
			}
			local v8 = {
				tiles = {},
				minCol = j,
				maxCol = j,
				minRow = i,
				maxRow = i
			}

			while #v7 > 0 do
				local v9 = table.remove(v7)
				table.insert(v8.tiles, v9)
				local minCol = math.min(v8.minCol, v9[1])
				local maxCol = math.max(v8.maxCol, v9[1])
				v8.minCol = minCol
				v8.maxCol = maxCol
				local minRow = math.min(v8.minRow, v9[2])
				local maxRow = math.max(v8.maxRow, v9[2])
				v8.minRow = minRow
				v8.maxRow = maxRow

				for _, v10 in v4 do
					local v11 = v9[1] + v10[1]
					local v12 = v9[2] + v10[2]
					local v13 = v12 * self.cols + v11

					if set[v13] or self:at(v11, v12) ~= p then
						continue
					end

					set[v13] = true
					table.insert(v7, { v11, v12 })
				end
			end

			table.insert(groups, v8)
		end
	end

	return groups
end

function RooftopView:inRoof(p: number, p2: number, p3: number): boolean
	if p2 < 0 or p3 < 0 or self.cols <= p2 or self.rows <= p3 then
		return false
	end

	return self.roofOf[p3 * self.cols + p2] == p
end

function RooftopView:interiorTile(p, object, p2: number)
	for _ = 1, 24 do
		local tile = p.tiles[object:NextInteger(1, #p.tiles)]
		local flag = true

		for i = -p2, p2 do
			for j = -p2, p2 do
				if not self:inRoof(p.index, tile[1] + i, tile[2] + j) then
					flag = false
				end
			end
		end

		if flag then
			return self:tileCenter(tile[1], tile[2])
		end
	end

	return nil, nil
end

function RooftopView:drawFloor(data, p)
	local v7 = {}

	for i = data.minRow, data.maxRow + 1 do
		local v8 = {}

		if i <= data.maxRow then
			eachRun(self.cols, function(p2)
				return self:inRoof(data.index, p2, i)
			end, function(c1, c2)
				local v9 = c1 * 1000 + c2
				local v10 = v7[v9] or { c1 = c1, c2 = c2, r1 = i }
				v10.r2 = i
				v8[v9] = v10
			end)
		end

		for k, v9 in v7 do
			if v8[k] then
				continue
			end

			local tileBox, v10, v11, v12 = self:tileBox(v9.c1, v9.r1, v9.c2, v9.r2)
			place(self.layers.Ground, (tileBox + v11) / 2, (v10 + v12) / 2, v11 - tileBox, v12 - v10, p.floor, {
				z = 10
			})
		end

		v7 = v8
	end
end

local v7 = {
	Pavers = function(object, p, p2, object2)
		local ground = object.layers.Ground
		local v7 = math.max(1, (math.round(80 / object.size)))

		for i = 0, object.rows - 1, v7 do
			for j = 0, object.cols - 1, v7 do
				if not (object2:NextNumber() < 0.22) then
					continue
				end

				local flag = true

				for k = 0, v7 - 1 do
					for i2 = 0, v7 - 1 do
						if not object:inRoof(p.index, j + k, i + i2) then
							flag = false
						end
					end
				end

				if not flag then
					continue
				end

				local tileBox, v8, v9, v10 = object:tileBox(j, i, j + v7 - 1, i + v7 - 1)
				place(ground, (tileBox + v9) / 2, (v8 + v10) / 2, v9 - tileBox - 2, v10 - v8 - 2, p2.alt, {
					z = 11
				})
			end
		end

		for i = v7, object.cols - 1, v7 do
			eachRun(object.rows, function(p3)
				return object:inRoof(p.index, i - 1, p3) and object:inRoof(p.index, i, p3)
			end, function(p3, p4)
				local tileBox, v8, _, v9 = object:tileBox(i, p3, i, p4)
				place(ground, tileBox, (v8 + v9) / 2, 2, v9 - v8, p2.joint, { z = 12 })
			end)
		end

		for i = v7, object.rows - 1, v7 do
			eachRun(object.cols, function(p3)
				return object:inRoof(p.index, p3, i - 1) and object:inRoof(p.index, p3, i)
			end, function(p3, p4)
				local tileBox, v8, v9 = object:tileBox(p3, i, p4, i)
				place(ground, (tileBox + v9) / 2, v8, v9 - tileBox, 2, p2.joint, { z = 12 })
			end)
		end
	end,
	Membrane = function(object, data, data2, object2)
		local ground = object.layers.Ground
		local v7 = lighten(data2.floor, 0.12)
		local v8 = object.top + data.minRow * object.size + 60
		local v9 = object.top + (data.maxRow + 1) * object.size

		while v8 < v9 do
			local v10 = math.floor((v8 - object.top) / object.size)
			eachRun(object.cols, function(p)
				return object:inRoof(data.index, p, v10)
			end, function(p, p2)
				local tileBox, _, v11 = object:tileBox(p, v10, p2, v10)
				place(ground, (tileBox + v11) / 2, v8, v11 - tileBox, 2, data2.joint, { z = 12 })
				place(ground, (tileBox + v11) / 2, v8 + 2, v11 - tileBox, 1.5, v7, { z = 12 })
			end)
			v8 += 60
		end

		for _ = 1, 8 do
			local interiorTile, v10 = object:interiorTile(data, object2, 1)

			if interiorTile then
				place(ground, interiorTile, v10, object2:NextInteger(44, 96), object2:NextInteger(30, 56), data2.alt, {
					z = 11
				})
			end
		end
	end,
	Gravel = function(object, p, p2, object2)
		local ground = object.layers.Ground

		for _ = 1, 6 do
			local interiorTile, v7 = object:interiorTile(p, object2, 1)

			if interiorTile then
				blob(
					ground,
					interiorTile,
					v7,
					object2:NextInteger(50, 96),
					object2:NextInteger(34, 60),
					p2.alt,
					{ z = 11, transparency = 0.3 },
					object2:NextNumber(-0.12, 0.12)
				)
			end
		end

		for _ = 1, math.floor(#p.tiles * 0.8) do
			local tile = p.tiles[object2:NextInteger(1, #p.tiles)]
			local tileCenter, v7 = object:tileCenter(tile[1], tile[2])
			local integer = object2:NextInteger(3, 5)
			place(
				ground,
				tileCenter + object2:NextNumber(-16, 16),
				v7 + object2:NextNumber(-16, 16),
				integer,
				integer,
				v6.gravel[object2:NextInteger(1, #v6.gravel)],
				{ z = 12, round = true, transparency = 0.15 }
			)
		end
	end
}

function RooftopView:roofDetails(p, object)
	local ground = self.layers.Ground
	local count = #p.tiles

	for _ = 1, math.max(2, (math.floor(count / 120))) do
		local interiorTile, v8 = self:interiorTile(p, object, 1)

		if interiorTile then
			blob(
				ground,
				interiorTile,
				v8,
				object:NextInteger(40, 90),
				object:NextInteger(24, 50),
				v6.stain,
				{ z = 13, transparency = 0.65 },
				object:NextNumber(-0.12, 0.12)
			)
		end
	end

	for _ = 1, math.max(1, (math.floor(count / 250))) do
		local interiorTile, v8 = self:interiorTile(p, object, 1)

		if not interiorTile then
			continue
		end

		local integer = object:NextInteger(44, 80)
		local integer2 = object:NextInteger(24, 40)
		blob(
			ground,
			interiorTile,
			v8,
			integer,
			integer2,
			v6.puddle,
			{ z = 13, transparency = 0.25 },
			object:NextNumber(-0.12, 0.12)
		)
		place(ground, interiorTile - integer * 0.14, v8 - integer2 * 0.18, integer * 0.3, 3, v6.puddleShine, {
			z = 13,
			round = true,
			transparency = 0.45
		})
	end

	for _ = 1, math.max(2, (math.floor(count / 140))) do
		local interiorTile, v8 = self:interiorTile(p, object, 2)

		if interiorTile then
			crack(ground, interiorTile, v8, object, darken(v6.stain, 0.2), 13, 6)
		end
	end

	for _ = 1, 2 do
		local edge = p.edges[object:NextInteger(1, #p.edges)]
		local tileCenter, v8 = self:tileCenter(edge[1], edge[2])
		local v9 = tileCenter + edge[3] * 4
		local v10 = v8 + edge[4] * 4
		place(ground, v9, v10, 14, 14, v6.drainFrame, { z = 13, outline = true })
		place(ground, v9, v10, 9, 9, v6.drain, { z = 13 })

		for _, v11 in { -2, 2 } do
			place(ground, v9 + v11, v10, 1.5, 9, v6.drainFrame, { z = 13 })
		end
	end
end

function RooftopView:horizontalLip(p: number, p2: number, p3: number, p4: number, p5)
	local ground = self.layers.Ground
	local tileBox, v8, v9, v10 = self:tileBox(p2, p, p3, p)

	if not (p4 < 0) then
		v8 = v10
	end

	place(ground, (tileBox + v9) / 2, v8 - p4 * 8 / 2, v9 - tileBox, 8, p5.lip, {
		z = 15,
		outline = true
	})

	if p4 < 0 then
		place(ground, (tileBox + v9) / 2, v8 + 8 + 2.5, v9 - tileBox, 5, p5.lipFace, {
			z = 14,
			outline = true
		})
	end
end

function RooftopView:verticalLip(p: number, p2: number, p3: number, p4: number, p5)
	local ground = self.layers.Ground
	local tileBox, v8, v9, v10 = self:tileBox(p, p2, p, p3)
	local v11

	if p4 < 0 then
		v11 = tileBox + 4
	else
		v11 = v9 - 4
	end

	if self:at(p, p2 - 1) == "~" then
		v8 += 8
	elseif self:at(p, p2 - 1) == "." and self:at(p + p4, p2 - 1) == "." then
		v8 -= 8
	end

	local flag = true

	if self:at(p, p3 + 1) == "~" then
		v10 -= 8
		flag = false
	elseif self:at(p, p3 + 1) == "." and self:at(p + p4, p3 + 1) == "." then
		v10 += 8
	end

	place(ground, v11, (v8 + v10) / 2, 8, v10 - v8, p5.lip, { z = 16, outline = true })

	if flag then
		place(ground, v11, v10 + 2.5, 8, 5, p5.lipFace, { z = 16, outline = true })
	end
end

function RooftopView:facade(p: number, p2: number, p3: number, p4, object)
	local ground = self.layers.Ground
	local tileBox, _, v8, v9 = self:tileBox(p2, p, p3, p)
	local midpoint = (tileBox + v8) / 2
	local v10 = v8 - tileBox
	place(ground, midpoint, v9 + 65, v10, 130, p4.facade, { z = 3, fade = numberSequence })
	place(ground, midpoint, v9 + 3, v10, 6, lighten(p4.facade, 0.25), { z = 4, outline = true })

	for _, v11 in { tileBox + 1, v8 - 1 } do
		place(ground, v11, v9 + 65, 2, 130, outline, { z = 4, fade = numberSequence })
	end

	for i = p2, p3 do
		local v11 = self.left + (i + 0.5) * self.size

		for k, v12 in v do
			local number = object:NextNumber()

			if self.night and number < 0.55 then
				local v13 = k > 1
				place(self.layers.Night, v11, v9 + v12, 16, 24, color, {
					z = 3,
					transparency = v13 and 0.5 or 0.05
				})

				Fx.glow(self.layers.Night, v11, v9 + v12, 44, 50, color, v13 and 0.12 or 0.22, 2)
			else
				local v13 = not self.night and number < 0.14
				local v14 = v9 + v12
				local v15 = if v13 then v6.windowLit else v6.window
				place(ground, v11, v14, 16, 24, v15, {
					z = 4,
					transparency = k == 1 and 0.05 or 0.5
				})
			end
		end
	end
end

function RooftopView:drawEdges(p)
	local function styleAt(p2: number, p3: number) -- 3 equivalent calls inferred from this helper
		local v8 = self.roofOf[p3 * self.cols + p2]
		return v6.roofs[(v8 - 1) % #v6.roofs + 1]
	end

	for i = 0, self.rows - 1 do
		for _, v8 in { -1, 1 } do
			local v9 = v8
			local v10 = v8
			eachRun(self.cols, function(p2): boolean
				return self:at(p2, i) == "." and self:at(p2, i + v9) == "~"
			end, function(p2, p3)
				self:horizontalLip(i, p2, p3, v10, styleAt(p2, i)) -- inferred equivalent call
			end)
		end

		eachRun(self.cols, function(p2): boolean
			local v8 = self:at(p2, i + 1)
			return self:at(p2, i) == "." and (v8 == "~" or v8 == "=")
		end, function(p2, p3)
			self:facade(i, p2, p3, styleAt(p2, i), p) -- inferred equivalent call
		end)
	end

	for i = 0, self.cols - 1 do
		for _, v8 in { -1, 1 } do
			local v9 = v8
			local v10 = v8
			eachRun(self.rows, function(p2): boolean
				return self:at(i, p2) == "." and self:at(i + v9, p2) == "~"
			end, function(p2, p3)
				self:verticalLip(i, p2, p3, v10, styleAt(i, p2)) -- inferred equivalent call
			end)
		end
	end
end

function RooftopView:drawBridge(data, object)
	local ground = self.layers.Ground
	local tileBox, v8, v9, v10 = self:tileBox(data.minCol, data.minRow, data.maxCol, data.maxRow)
	local midpoint = (tileBox + v9) / 2
	local midpoint2 = (v8 + v10) / 2
	local v11 = v9 - tileBox
	local v12 = v10 - v8
	local v13 = self:at(data.minCol - 1, data.minRow) == "."

	if v13 then
		place(ground, midpoint, v10 + 5, v11, 10, v6.railDark, { z = 18, outline = true })
	end

	place(ground, midpoint, midpoint2, v11, v12, v6.plank, { z = 18, outline = true })
	local v14 = if v13 then v11 else v12
	local v15 = math.max(1, (math.floor(v14 / 14)))
	local v16 = v14 / v15

	for i = 0, v15 - 1 do
		local v17 = -v14 / 2 + (i + 0.5) * v16

		if object:NextNumber() < 0.25 then
			if v13 then
				place(ground, midpoint + v17, midpoint2, v16 - 1.5, v12 - 4, v6.plankAlt, { z = 19 })
			else
				place(ground, midpoint, midpoint2 + v17, v11 - 4, v16 - 1.5, v6.plankAlt, { z = 19 })
			end
		end

		if not (i > 0) then
			continue
		end

		local v18 = v17 - v16 / 2

		if v13 then
			place(ground, midpoint + v18, midpoint2, 1.5, v12 - 4, v6.plankJoint, { z = 20 })
		else
			place(ground, midpoint, midpoint2 + v18, v11 - 4, 1.5, v6.plankJoint, { z = 20 })
		end
	end

	for _, v17 in { -1, 1 } do
		if v13 then
			local v18 = midpoint2 + v17 * (v12 / 2 - 3)
			place(ground, midpoint, v18, v11, 5, v6.rail, { z = 21, outline = true })

			for i = tileBox + 20, v9, 40 do
				place(ground, i, v18, 7, 7, v6.railDark, { z = 22, outline = true })
			end
		else
			local v18 = midpoint + v17 * (v11 / 2 - 3)
			place(ground, v18, midpoint2, 5, v12, v6.rail, { z = 21, outline = true })

			for i = v8 + 20, v10, 40 do
				place(ground, v18, i, 7, 7, v6.railDark, { z = 22, outline = true })
			end
		end
	end
end

local v8 = {}

function RooftopView:hazardMat(p: number, p2: number, list): number
	local decals = self.layers.Decals

	local v9 = list[2] ~= 0

	for i = 0, 5 do
		local v10 = (i + 0.5) * (26 / 3) + -26
		local v11

		if i % 2 == 0 then
			v11 = v6.stripeYellow
		else
			v11 = v6.stripeDark
		end

		if v9 then
			place(decals, p + v10, p2, 26 / 3, 18, v11, { z = 1, transparency = 0.15 })
		else
			place(decals, p, p2 + v10, 18, 26 / 3, v11, { z = 1, transparency = 0.15 })
		end
	end

	return 18
end

function RooftopView:sprite(data, p: number, p2: number, p3: number, p4: number, zIndex: number, flag: boolean, value: string?)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(p, p2)
	imageLabel.Size = UDim2.fromOffset(p3, p4)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = value or "rbxassetid://115333155413710"
	local v9

	if flag then
		v9 = data.x + data.w
	else
		v9 = data.x
	end

	imageLabel.ImageRectOffset = Vector2.new(v9, data.y)
	local v10

	if flag then
		v10 = -data.w
	else
		v10 = data.w
	end

	imageLabel.ImageRectSize = Vector2.new(v10, data.h)
	imageLabel.ZIndex = zIndex
	imageLabel.Parent = self.layers.Structures
	return imageLabel
end

function RooftopView:doorMarks(p, p2: string, p3, p4: number, p5: number, p6: number, p7: number, flag: boolean)
	local v9 = v5[p2]
	local function at(list) -- 2 equivalent calls inferred from this helper
		local v10

		if flag then
			v10 = 1 - list[1]
		else
			v10 = list[1]
		end

		return p4 + v10 * p6, p5 + list[2] * p7
	end

	local v10, v11 = at(p3.lamp) -- inferred equivalent call
	local v12

	if self.night then
		v12 = self.layers.Night
	else
		v12 = self.layers.Aura
	end

	Fx.glow(v12, v10 + v9[1] * 34, v11 + v9[2] * 34, 170, 170, v6.alarm, 0.2, 2)

	local v13, v14 = at(p3.hazard) -- inferred equivalent call

	if v9[2] ~= 0 then
		self:hazardMat(v13, p.y + v9[2] * (p.h / 2 + 11), v9)
		return
	end

	local v15

	if v9[1] > 0 then
		v15 = p4 + p6
	else
		v15 = p4
	end

	self:hazardMat(v15 + v9[1] * 11, v14, v9)
end

function v8.StairHut(object, data)
	local structures = object.layers.Structures
	local facing = data.facing or "S"
	shadow(structures, data.x, data.y, data.w, data.h, 2.4, { z = 1, alpha = 0.36 })
	local v9

	if facing == "E" or facing == "W" then
		v9 = v2.HutSide
	else
		v9 = v2.HutFront
	end

	local v10 = facing == "W"
	local v11 = data.w / (v9.body or 1)
	local v12

	if v10 then
		v12 = data.x + data.w / 2 - v11
	else
		v12 = data.x - data.w / 2
	end

	local v13 = data.y - data.h / 2
	object:sprite(v9, v12 + v11 / 2, data.y, v11, data.h, 2, v10)
	object:doorMarks(data, facing, v9, v12, v13, v11, data.h, v10)
end

function v8.Penthouse(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 3.4, { z = 1, alpha = 0.36 })
	local penthouse = v2.Penthouse
	object:sprite(penthouse, data.x, data.y, data.w, data.h, 2, false)
	object:doorMarks(
		data,
		data.facing or "S",
		penthouse,
		data.x - data.w / 2,
		data.y - data.h / 2,
		data.w,
		data.h,
		false
	)
end

function v8.AirCon(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 1.4, { z = 1 })
	local v9 = if data.model == "Low" then v3.AcLow else v3.AcFan
	local mirror = data.mirror == true
	local v10 = data.w / v9.body
	local v11

	if mirror then
		v11 = data.x + data.w / 2 - v10
	else
		v11 = data.x - data.w / 2
	end

	object:sprite(v9, v11 + v10 / 2, data.y, v10, data.h, 2, mirror, "rbxassetid://91614585168081")
	local hole = v9.hole

	if hole then
		local v12

		if mirror then
			v12 = 1 - hole[1]
		else
			v12 = hole[1]
		end

		local v13 = hole[3] * v10
		local v14 = data.y - data.h / 2 + hole[2] * data.h
		table.insert(
			object.fans,
			object:sprite(v3.Rotor, v11 + v12 * v10, v14, v13, v13, 3, false, "rbxassetid://91614585168081")
		)
	end
end

function v8.Sandbags(p, p2)
	MapArt.sandbags(p.layers.Structures, p2)
end

function v8.Crates(object, data)
	object:sprite(v3.Crates, data.x, data.y, data.w, data.h, 2, false, "rbxassetid://91614585168081")
end

local v9 = {
	Helipad = function(p, data)
		local decals = p.layers.Decals
		local v9 = data.radius * 2
		place(decals, data.x, data.y, v9, v9, v6.pad, { z = 2, round = true, outline = true })
		place(decals, data.x, data.y, v9 - 30, v9 - 30, v6.pad, {
			z = 3,
			round = true,
			transparency = 1,
			stroke = v6.padLine,
			strokeThickness = 6,
			strokeTransparency = 0.1
		})

		local v10 = data.radius * 0.62

		for _, v11 in { -1, 1 } do
			place(decals, data.x + v11 * data.radius * 0.2, data.y, 22, v10, v6.padLine, {
				z = 4,
				transparency = 0.08
			})
		end

		place(decals, data.x, data.y, data.radius * 0.4, 22, v6.padLine, {
			z = 4,
			transparency = 0.08
		})

		for i = 0, 7 do
			local v11 = i * 3.141592653589793 / 4
			local v12 = data.x + math.cos(v11) * (data.radius - 6)
			local v13 = data.y + math.sin(v11) * (data.radius - 6)
			place(decals, v12, v13, 8, 8, v6.padLight, { z = 5, round = true, outline = true })
			Fx.glow(p.layers.Aura, v12, v13, 46, 46, v6.padLight, 0.22, 1)
		end
	end
}

function RooftopView.new(data)
	local object = setmetatable({}, RooftopView)
	local map = data.map
	object.map = map
	object.layers = data.view.layers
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
	object.fans = {}
	object.fanAngle = 0
	object.night = data.difficulty ~= nil and data.difficulty.night == true
	local random = Random.new(map.seed or 7)

	local bounds = map.bounds
	place(
		object.layers.Ground,
		(bounds.minX + bounds.maxX) / 2,
		(bounds.minY + bounds.maxY) / 2,
		bounds.maxX - bounds.minX + 4800,
		bounds.maxY - bounds.minY + 4800,
		v6.haze,
		{ z = 2, transparency = 0.42 }
	)

	local groups = object:findGroups(".")
	object.roofOf = {}

	for k, group in groups do
		group.index = k
		group.edges = {}

		for _, tile in group.tiles do
			object.roofOf[tile[2] * object.cols + tile[1]] = k

			for _, v10 in v4 do
				if object:at(tile[1] + v10[1], tile[2] + v10[2]) == "~" then
					table.insert(group.edges, { tile[1], tile[2], v10[1], v10[2] })
					break
				end
			end
		end
	end

	for k, group in groups do
		local roof = v6.roofs[(k - 1) % #v6.roofs + 1]
		object:drawFloor(group, roof)
		v7[roof.pattern](object, group, roof, random)

		if #group.edges > 0 then
			object:roofDetails(group, random)
		end
	end

	object:drawEdges(random)

	for _, v10 in object:findGroups("=") do
		object:drawBridge(v10, random)
	end

	for k, v10 in map.props do
		local v11 = v8[v10.kind]

		if v11 then
			v11(object, v10, k)
		end
	end

	for _, v10 in map.decor or {} do
		local v11 = v9[v10.kind]

		if v11 then
			v11(object, v10)
		end
	end

	return object
end

function RooftopView:update(p: number, _: number, _: number)
	self.fanAngle = (self.fanAngle + p * 300) % 360

	for _, fan in self.fans do
		fan.Rotation = self.fanAngle
	end
end

return RooftopView