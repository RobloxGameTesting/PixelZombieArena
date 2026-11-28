local Fx = require(script.Parent.Parent.Fx)
local MapArt = require(script.Parent.MapArt)
local Shapes = require(script.Parent.Parent.Shapes)
local Subway = require(script.Parent.Parent.Themes.Subway)

local place = MapArt.place
local shadow = MapArt.shadow
local darken = MapArt.darken
local lighten = MapArt.lighten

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

local v3 = { 30, 10 }

local v4 = { 58, 94 }
local v5 = { 46, 106 }

local v6 = { 0.05, 0.18 }
local v7 = { 0.6, 4 }

local image = Subway.image
local sprites = Subway.sprites

local v8 = {
	floor = Color3.fromRGB(120, 124, 130),
	joint = Color3.fromRGB(98, 102, 110),
	edgeLine = Color3.fromRGB(172, 176, 182),
	safety = Color3.fromRGB(196, 164, 66),
	edgeFace = Color3.fromRGB(116, 110, 100),
	edgeFaceDark = Color3.fromRGB(70, 66, 62),
	ballast = Color3.fromRGB(60, 56, 52),
	sleeper = Color3.fromRGB(94, 76, 58),
	rail = Color3.fromRGB(184, 190, 198),
	railDark = Color3.fromRGB(84, 88, 96),
	tunnel = Color3.fromRGB(8, 9, 12),
	wallTop = Color3.fromRGB(38, 40, 46),
	wallFace = Color3.fromRGB(218, 210, 190),
	wallTile = Color3.fromRGB(196, 188, 168),
	wallStripe = Color3.fromRGB(36, 132, 142),
	wallBase = Color3.fromRGB(64, 66, 72),
	tunnelFace = Color3.fromRGB(76, 78, 84),
	tunnelLamp = Color3.fromRGB(255, 196, 110),
	posters = {
		Color3.fromRGB(232, 96, 72),
		Color3.fromRGB(72, 150, 214),
		Color3.fromRGB(246, 192, 64),
		Color3.fromRGB(120, 196, 108),
		Color3.fromRGB(196, 110, 200)
	},
	sign = Color3.fromRGB(34, 52, 92),
	white = Color3.fromRGB(244, 244, 240),
	deck = Color3.fromRGB(104, 118, 130),
	deckRib = Color3.fromRGB(82, 94, 106),
	handrail = Color3.fromRGB(236, 190, 52),
	handrailPost = Color3.fromRGB(58, 62, 70),
	headlight = Color3.fromRGB(255, 236, 170),
	signalPost = Color3.fromRGB(44, 46, 52),
	signal = Color3.fromRGB(255, 60, 48),
	tubeOn = Color3.fromRGB(240, 248, 255),
	tubeOff = Color3.fromRGB(150, 156, 164),
	emergency = Color3.fromRGB(255, 150, 50),
	alarm = Color3.fromRGB(240, 70, 50),
	stripeYellow = Color3.fromRGB(222, 182, 52),
	stripeDark = Color3.fromRGB(40, 40, 42)
}

local SubwayView = {}
SubwayView.__index = SubwayView

local function eachRun(p: number, callback, fn)
	local count = 0

	while count < p do
		if callback(count) then
			local v9 = count

			while count + 1 < p and callback(count + 1) do
				count += 1
			end

			fn(v9, count)
		end

		count += 1
	end
end

function SubwayView:at(p: number, p2: number)
	local tile = self.tiles[p2 + 1]

	if tile and not (p < 0 or #tile <= p) then
		return (string.sub(tile, p + 1, p + 1))
	end

	return "#"
end

function SubwayView:tileBox(p: number, p2: number, p3: number, p4: number)
	local size = self.size
	return self.left + p * size, self.top + p2 * size, self.left + (p3 + 1) * size, self.top + (p4 + 1) * size
end

function SubwayView:findGroups(p: string)
	local set = {}
	local groups = {}

	for i = 0, self.rows - 1 do
		for j = 0, self.cols - 1 do
			if set[i * self.cols + j] or self:at(j, i) ~= p then
				continue
			end

			set[i * self.cols + j] = true
			local v9 = {
				{ j, i }
			}
			local v10 = {
				tiles = {},
				minCol = j,
				maxCol = j,
				minRow = i,
				maxRow = i
			}

			while #v9 > 0 do
				local v11 = table.remove(v9)
				table.insert(v10.tiles, v11)
				local minCol = math.min(v10.minCol, v11[1])
				local maxCol = math.max(v10.maxCol, v11[1])
				v10.minCol = minCol
				v10.maxCol = maxCol
				local minRow = math.min(v10.minRow, v11[2])
				local maxRow = math.max(v10.maxRow, v11[2])
				v10.minRow = minRow
				v10.maxRow = maxRow

				for _, v12 in v do
					local v13 = v11[1] + v12[1]
					local v14 = v11[2] + v12[2]
					local v15 = v14 * self.cols + v13

					if set[v15] or self:at(v13, v14) ~= p then
						continue
					end

					set[v15] = true
					table.insert(v9, { v13, v14 })
				end
			end

			table.insert(groups, v10)
		end
	end

	return groups
end

function SubwayView:drawTracks()
	local ground = self.layers.Ground
	local function isTrack(p: number): boolean
		return string.find(self.tiles[p + 1], "~", 1, true) ~= nil
	end

	eachRun(self.rows, isTrack, function(p, p2)
		local cols = self.cols
		local maxValue = -1

		for i = p, p2 do
			for j = 0, self.cols - 1 do
				local v9 = self:at(j, i)

				if not (v9 == "~" or v9 == "=") then
					continue
				end

				cols = math.min(cols, j)
				maxValue = math.max(maxValue, j)
			end
		end

		local tileBox, y1, x2, y2 = self:tileBox(cols, p, maxValue, p2)
		local midpoint = (tileBox + x2) / 2
		local v9 = x2 - tileBox
		place(ground, midpoint, (y1 + y2) / 2, v9, y2 - y1, v8.ballast, { z = 1 })
		local v10 = y1 + v5[1]
		local v11 = y1 + v5[2]

		for i = tileBox + 11, x2, 22 do
			place(ground, i, (v10 + v11) / 2, 10, v11 - v10, v8.sleeper, { z = 2 })
		end

		for _, v12 in v4 do
			place(ground, midpoint, y1 + v12 + 2, v9, 3, v8.railDark, { z = 3 })
			place(ground, midpoint, y1 + v12, v9, 4, v8.rail, { z = 4 })
		end

		table.insert(self.trackBands, {
			x1 = tileBox,
			y1 = y1,
			x2 = x2,
			y2 = y2,
			westEnd = cols == 0,
			eastEnd = maxValue == self.cols - 1
		})
	end)
end

function SubwayView:trainAt(p: number, p2: number): boolean
	for _, v9 in self.map.props do
		if v9.kind == "Train" and math.abs(p - v9.x) <= v9.w / 2 and math.abs(p2 - v9.y) <= v9.h / 2 then
			return true
		end
	end

	return false
end

function SubwayView:drawTunnels()
	local structures = self.layers.Structures

	for _, trackBand in self.trackBands do
		local midpointY = (trackBand.y1 + trackBand.y2) / 2
		local v9 = trackBand.y2 - trackBand.y1

		for _, v10 in { -1, 1 } do
			if not (v10 < 0 and trackBand.westEnd or v10 > 0 and trackBand.eastEnd) then
				continue
			end

			local v11

			if v10 < 0 then
				v11 = self.left
			else
				v11 = -self.left
			end

			place(structures, v11 - v10 * 101, midpointY, 150, v9, v8.tunnel, {
				z = 8,
				fade = NumberSequence.new(0, 1),
				gradientRotation = v10 < 0 and 0 or 180
			})

			place(structures, v11 - v10 * 26 / 2, midpointY, 26, v9, v8.wallTop, {
				z = 9,
				outline = true
			})
			place(structures, v11 - v10 * 29, midpointY, 6, v9, v8.tunnel, { z = 8 })

			local v12 = v11 - v10 * 40
			local v13 = trackBand.y1 + 30 + 14

			if self:trainAt(v12, v13) then
				continue
			end

			place(structures, v12, v13, 14, 22, v8.signalPost, { z = 10, outline = true })
			place(structures, v12, v13 - 4, 8, 8, v8.signal, { z = 11 })
			local v14

			if self.night then
				v14 = self.layers.Night
			else
				v14 = self.layers.Aura
			end

			Fx.glow(v14, v12, v13 - 4, 70, 70, v8.signal, self.night and 0.3 or 0.12, 3)
		end
	end
end

function SubwayView:updateFlicker(p: number)
	for _, flicker in self.flickers do
		flicker.timer -= p

		if not (flicker.timer <= 0) then
			continue
		end

		flicker.on = not flicker.on
		local timer

		if flicker.on then
			timer = self.random:NextNumber(v6[1], v6[2])
		else
			timer = self.random:NextNumber(v7[1], v7[2])
		end

		flicker.timer = timer

		flicker.glow.ImageTransparency = flicker.on and 0.45 or 1
		local tube = flicker.tube
		local backgroundColor

		if flicker.on then
			backgroundColor = v8.tubeOn
		else
			backgroundColor = v8.tubeOff
		end

		tube.BackgroundColor3 = backgroundColor
	end
end

function SubwayView:drawPlatform(data)
	local ground = self.layers.Ground
	local set = {}

	for _, tile in data.tiles do
		set[tile[2] * self.cols + tile[1]] = true
	end

	local function flush(data2)
		local tileBox, v9, v10, v11 = self:tileBox(data2.c1, data2.r1, data2.c2, data2.r2)
		place(ground, (tileBox + v10) / 2, (v9 + v11) / 2, v10 - tileBox, v11 - v9, v8.floor, {
			z = 10
		})

		for i = data2.c1 + 1, data2.c2 do
			place(ground, self.left + i * self.size, (v9 + v11) / 2, 1.5, v11 - v9, v8.joint, {
				z = 11,
				transparency = 0.35
			})
		end

		for i = data2.r1 + 1, data2.r2 do
			local v12 = self.top + i * self.size
			place(ground, (tileBox + v10) / 2, v12, v10 - tileBox, 1.5, v8.joint, {
				z = 11,
				transparency = 0.35
			})
		end
	end

	local v9 = {}

	for i = data.minRow, data.maxRow + 1 do
		local v10 = {}

		if i <= data.maxRow then
			eachRun(self.cols, function(p): boolean
				return set[i * self.cols + p] == true
			end, function(c1, c2)
				local v11 = c1 * 1000 + c2
				local v12 = v9[v11] or { c1 = c1, c2 = c2, r1 = i }
				v12.r2 = i
				v10[v11] = v12
			end)
		end

		for k, v11 in v9 do
			if not v10[k] then
				flush(v11)
			end
		end

		v9 = v10
	end
end

function SubwayView:drawPlatformEdges()
	local ground = self.layers.Ground

	for i = 0, self.rows - 1 do
		eachRun(self.cols, function(p): boolean
			local v9 = self:at(p, i + 1)
			return self:at(p, i) == "." and (v9 == "~" or v9 == "=")
		end, function(p, p2)
			local tileBox, _, v9, v10 = self:tileBox(p, i, p2, i)
			local midpoint = (tileBox + v9) / 2
			local v11 = v9 - tileBox
			place(ground, midpoint, v10 + 15, v11, 30, v8.edgeFace, { z = 6, outline = true })
			place(ground, midpoint, v10 + 30 - 4, v11, 8, v8.edgeFaceDark, { z = 7 })
		end)

		for _, v9 in { -1, 1 } do
			local v10 = v9
			local v11 = v9
			eachRun(self.cols, function(p): boolean
				return self:at(p, i) == "." and self:at(p, i + v10) == "~"
			end, function(p, p2)
				local tileBox, v12, v13, v14 = self:tileBox(p, i, p2, i)
				local midpoint = (tileBox + v13) / 2
				local v15 = v13 - tileBox

				if not (v11 > 0) then
					v14 = v12
				end

				place(ground, midpoint, v14 - v11 * 2, v15, 4, v8.edgeLine, { z = 12 })
				place(ground, midpoint, v14 - v11 * 13.5, v15, 9, v8.safety, { z = 13 })
			end)
		end
	end
end

function SubwayView:stationFace(p: number, p2: number, p3: number)
	local ground = self.layers.Ground
	local midpoint = (p + p2) / 2
	local v9 = p2 - p
	place(ground, midpoint, p3 - 38, v9, 76, v8.wallFace, { z = 6, outline = true })

	for i = p3 - 76 + 16, p3 - 8, 16 do
		place(ground, midpoint, i, v9, 1.5, v8.wallTile, { z = 7 })
	end

	place(ground, midpoint, p3 - v3[1], v9, v3[2], v8.wallStripe, { z = 7 })
	place(ground, midpoint, p3 - 4, v9, 8, v8.wallBase, { z = 7 })
	local count = 0

	for i = p + 100, p2 - 20, 200 do
		count += 1
		local v10 = p3 - 76 + 8

		if self.night then
			if count % 2 == 0 then
				place(self.layers.Night, i, v10, 14, 9, v8.emergency, { z = 2, outline = true })
				Fx.glow(self.layers.Night, i, v10 + 30, 180, 130, v8.emergency, 0.42, 1)
			else
				local tube = place(self.layers.Night, i, v10, 40, 5, v8.tubeOff, {
					z = 2,
					outline = true
				})

				if count % 3 == 1 then
					local glow = Fx.glow(self.layers.Night, i, v10 + 30, 190, 120, v8.tubeOn, 1, 1)
					table.insert(self.flickers, {
						tube = tube,
						glow = glow,
						on = false,
						timer = self.random:NextNumber(0.5, 4)
					})
				end
			end
		else
			place(ground, i, v10, 40, 5, v8.tubeOn, { z = 8, outline = true })
		end
	end
end

function SubwayView:tunnelFace(p: number, p2: number, p3: number)
	local ground = self.layers.Ground
	local midpoint = (p + p2) / 2
	local v9 = p2 - p
	place(ground, midpoint, p3 - 38, v9, 76, v8.tunnelFace, { z = 6, outline = true })
	place(ground, midpoint, p3 - 4, v9, 8, darken(v8.tunnelFace, 0.35), { z = 7 })

	for i = p + 60, p2 - 30, 160 do
		place(ground, i, p3 - 76 + 22, 14, 8, v8.tunnelLamp, { z = 8, outline = true })
		local glow = Fx.glow
		local v10

		if self.night then
			v10 = self.layers.Night
		else
			v10 = self.layers.Aura
		end

		glow(v10, i, p3 - 76 + 30, 70, 50, v8.tunnelLamp, 0.18, 2)
	end
end

function SubwayView:wallDecor(p: number, p2: number, p3: number, object)
	local ground = self.layers.Ground
	local midpoint = (p + p2) / 2

	place(ground, midpoint, p3 - 52, 150, 30, v8.sign, { z = 8, outline = true })
	place(ground, midpoint, p3 - 52, 120, 6, v8.white, { z = 9 })

	for i = p + 85, p2 - 40, 170 do
		if not (math.abs(i - midpoint) > 130) then
			continue
		end

		local poster = v8.posters[object:NextInteger(1, #v8.posters)]
		place(ground, i, p3 - 50, 52, 34, v8.white, { z = 8, outline = true })
		place(ground, i, p3 - 50, 44, 26, poster, { z = 9 })
		place(ground, i - 6, p3 - 54, 22, 4, lighten(poster, 0.5), { z = 9 })
	end
end

function SubwayView:drawWalls(p)
	local ground = self.layers.Ground

	for i = 0, self.rows - 1 do
		for _, v9 in { ".", "~" } do
			local v10 = v9
			local v11 = v9
			eachRun(self.cols, function(p2): boolean
				return self:at(p2, i) == "#" and self:at(p2, i + 1) == v10
			end, function(p2, p3)
				local tileBox, _, v12, v13 = self:tileBox(p2, i, p3, i)

				if v11 == "." then
					self:stationFace(tileBox, v12, v13)

					if p3 - p2 >= 20 then
						self:wallDecor(tileBox, v12, v13, p)
					end
				else
					self:tunnelFace(tileBox, v12, v13)
				end
			end)
		end

		eachRun(self.cols, function(p2): boolean
			return self:at(p2, i) == "#" and self:at(p2, i - 1) ~= "#" and i > 0
		end, function(p2, p3)
			local tileBox, v9, v10 = self:tileBox(p2, i, p3, i)
			place(ground, (tileBox + v10) / 2, v9 + 1.5, v10 - tileBox, 3, outline, { z = 9 })
		end)
	end

	for i = 0, self.cols - 1 do
		for _, v9 in { -1, 1 } do
			local v10 = v9
			local v11 = v9
			eachRun(self.rows, function(p2): boolean
				local v12 = self:at(i + v10, p2)
				return self:at(i, p2) == "#" and v12 ~= "#" and i + v10 >= 0 and i + v10 < self.cols
			end, function(p2, p3)
				local tileBox, v12, v13, v14 = self:tileBox(i, p2, i, p3)
				local v15

				if v11 < 0 then
					v15 = tileBox + 1.5
				else
					v15 = v13 - 1.5
				end

				place(ground, v15, (v12 + v14) / 2, 3, v14 - v12, outline, { z = 9 })
			end)
		end
	end
end

function SubwayView:drawBridge(data)
	local ground = self.layers.Ground
	local tileBox, v9, v10, v11 = self:tileBox(data.minCol, data.minRow, data.maxCol, data.maxRow)
	local midpoint = (tileBox + v10) / 2
	local midpoint2 = (v9 + v11) / 2
	local v12 = v10 - tileBox
	local v13 = v11 - v9
	local v14 = self:at(data.minCol - 1, data.minRow) == "."
	place(ground, midpoint, midpoint2, v12, v13, v8.deck, { z = 18, outline = true })
	local v15 = if v14 then v12 else v13

	for i = -v15 / 2 + 14, v15 / 2 - 7, 14 do
		if v14 then
			place(ground, midpoint + i, midpoint2, 2, v13 - 8, v8.deckRib, { z = 19 })
		else
			place(ground, midpoint, midpoint2 + i, v12 - 8, 2, v8.deckRib, { z = 19 })
		end
	end

	for _, v16 in { -1, 1 } do
		if v14 then
			local v17 = midpoint2 + v16 * (v13 / 2 - 3)
			place(ground, midpoint, v17, v12, 5, v8.handrail, { z = 21, outline = true })

			for i = tileBox + 20, v10, 40 do
				place(ground, i, v17, 7, 7, v8.handrailPost, { z = 22, outline = true })
			end
		else
			local v17 = midpoint + v16 * (v12 / 2 - 3)
			place(ground, v17, midpoint2, 5, v13, v8.handrail, { z = 21, outline = true })

			for i = v9 + 20, v11, 40 do
				place(ground, v17, i, 7, 7, v8.handrailPost, { z = 22, outline = true })
			end
		end
	end
end

local v9 = {}

function SubwayView:sprite(data, parent, p: number, p2: number, p3: number, p4: number, zIndex: number)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Position = UDim2.fromScale(p, p2)
	imageLabel.Size = UDim2.fromOffset(p3, p4)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image
	imageLabel.ImageRectOffset = Vector2.new(data.x, data.y)
	imageLabel.ImageRectSize = Vector2.new(data.w, data.h)
	imageLabel.ZIndex = zIndex
	imageLabel.Parent = parent
	return imageLabel
end

function SubwayView:fill(p, data)
	local v10 = data.w / (p.body or 1)
	local v11 = data.x - data.w / 2
	local v12 = data.y - data.h / 2
	self:sprite(p, self.layers.Structures, v11, v12, v10, data.h, 2)
	return v11, v12, v10, data.h
end

function SubwayView:hazardMat(p: number, p2: number, list)
	local decals = self.layers.Decals

	local v10 = list[2] ~= 0

	for i = 0, 5 do
		local v11 = (i + 0.5) * (26 / 3) + -26
		local v12

		if i % 2 == 0 then
			v12 = v8.stripeYellow
		else
			v12 = v8.stripeDark
		end

		if v10 then
			place(decals, p + v11, p2, 26 / 3, 18, v12, { z = 1, transparency = 0.15 })
		else
			place(decals, p, p2 + v11, 18, 26 / 3, v12, { z = 1, transparency = 0.15 })
		end
	end
end

function SubwayView:doorMarks(data, p, total: number, p2: number, p3: number, p4: number)
	local v10 = v2[data.facing or "S"]
	local v11 = total + p.lamp[1] * p3
	local v12 = p2 + p.lamp[2] * p4
	local v13

	if self.night then
		v13 = self.layers.Night
	else
		v13 = self.layers.Aura
	end

	Fx.glow(v13, v11 + v10[1] * 30, v12 + v10[2] * 30, 150, 150, v8.alarm, 0.2, 2)

	if v10[2] ~= 0 then
		self:hazardMat(total + p.hazard[1] * p3, data.y + v10[2] * (data.h / 2 + 11), v10)
		return
	end

	if v10[1] > 0 then
		total += p3
	end

	self:hazardMat(total + v10[1] * 11, p2 + p.hazard[2] * p4, v10)
end

function v9.Stairs(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 2, { z = 1, alpha = 0.32 })
	local exit = sprites.Exit
	object:doorMarks(data, exit, object:fill(exit, data))
end

function v9.Elevator(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 2.5, { z = 1, alpha = 0.32 })
	local elevator = sprites.Elevator
	object:doorMarks(data, elevator, object:fill(elevator, data))
end

function v9.Booth(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 2, { z = 1, alpha = 0.32 })
	local booth = sprites.Booth
	object:doorMarks(data, booth, object:fill(booth, data))
end

function v9.Stairwell(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 0.6, { z = 1, alpha = 0.25 })
	local stairwell = sprites.Stairwell
	object:doorMarks(data, stairwell, object:fill(stairwell, data))
end

function v9.Pillar(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 2, { z = 1, alpha = 0.3 })
	local pillar = sprites.Pillar
	local bottom = data.y + data.h / 2
	local v10 = data.w * pillar.h / pillar.w
	local pillar2 = Instance.new("Frame")
	pillar2.Name = "Pillar"
	pillar2.Size = UDim2.fromScale(1, 1)
	pillar2.BackgroundTransparency = 1
	pillar2.ZIndex = Shapes.depth(bottom)
	pillar2.Parent = object.layers.Players
	local sprite = object:sprite(pillar, pillar2, data.x - data.w / 2, bottom - v10, data.w, v10, 1)
	table.insert(object.pillars, {
		x = data.x,
		halfW = data.w / 2,
		back = data.y - data.h / 2,
		bottom = bottom,
		visualTop = bottom - v10,
		fade = 0,
		image = sprite
	})
end

function v9.Sandbags(p, p2)
	MapArt.sandbags(p.layers.Structures, p2)
end

function v9.Bench(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 0.6, { z = 1, alpha = 0.28 })
	object:fill(sprites.Bench, data)
end

function v9.Vending(object, data)
	shadow(object.layers.Structures, data.x, data.y, data.w, data.h, 2, { z = 1, alpha = 0.3 })
	object:fill(sprites.Vending, data)
end

function v9.Train(object, data)
	local train = sprites.Train
	local v10 = 560 * train.h / train.w
	local v11 = train.w * (1 - math.min(1, data.w / 560))
	local v12 = data.facing == "W"
	local v13 = data.y + data.h / 2 + 4
	shadow(object.layers.Structures, data.x, v13 - 10, data.w, 20, 1, { z = 1, alpha = 0.35 })
	local sprite = object:sprite(train, object.layers.Structures, data.x - data.w / 2, v13 - v10, data.w, v10, 2)

	if v12 then
		sprite.ImageRectOffset = Vector2.new(train.x + train.w, train.y)
		sprite.ImageRectSize = Vector2.new(-(train.w - v11), train.h)
	else
		sprite.ImageRectOffset = Vector2.new(train.x + v11, train.y)
		sprite.ImageRectSize = Vector2.new(train.w - v11, train.h)
	end

	local v14

	if object.night then
		v14 = object.layers.Night
	else
		v14 = object.layers.Aura
	end

	local v15

	if v12 then
		v15 = data.x - data.w / 2 - 70
	else
		v15 = data.x + data.w / 2 + 70
	end

	Fx.glow(v14, v15, v13 - v10 * 0.2, 200, 110, v8.headlight, object.night and 0.35 or 0.18, 2)
end

function SubwayView.new(matchView)
	local object = setmetatable({}, SubwayView)
	local map = matchView.map
	object.map = map
	object.view = matchView.view
	object.layers = matchView.view.layers
	object.night = matchView.difficulty ~= nil and matchView.difficulty.night == true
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
	object.trackBands = {}
	object.matchView = matchView
	object.pillars = {}
	object.nearby = {}
	object.flickers = {}
	object.random = Random.new()
	local random = Random.new(map.seed or 7)

	object:drawTracks()

	for _, v10 in object:findGroups(".") do
		object:drawPlatform(v10)
	end

	object:drawPlatformEdges()
	object:drawWalls(random)

	for _, v10 in object:findGroups("=") do
		object:drawBridge(v10)
	end

	for k, v10 in map.props do
		local v11 = v9[v10.kind]

		if v11 then
			v11(object, v10, k)
		end
	end

	object:drawTunnels()
	return object
end

function SubwayView:pillarCovers(data): boolean
	local matchView = self.matchView
	local players = matchView.players

	if players then
		for _, view in players.views do
			if
				view.ready
				and not view.hidden
				and math.abs(view.x - data.x) < data.halfW + 22
				and view.y <= data.back
				and view.y > data.visualTop
			then
				return true
			end
		end
	end

	local enemies = matchView.enemies

	if not enemies then
		return false
	end

	local midpoint = (data.visualTop + data.bottom) / 2

	for i = 1, enemies.hash:query(data.x, midpoint, (data.bottom - data.visualTop) / 2 + 60, self.nearby) do
		local v10 = self.nearby[i]

		if
			math.abs(v10.x - data.x) < data.halfW + v10.radius
			and v10.y > data.visualTop
			and v10.y - v10.radius * 2.4 < data.bottom
		then
			return true
		end
	end

	return false
end

function SubwayView:update(p: number, _: number, _: number)
	self:updateFlicker(p)

	for _, pillar in self.pillars do
		local v10 = self:pillarCovers(pillar) and 0.6 or 0

		if pillar.fade == v10 then
			continue
		end

		pillar.fade += math.clamp(v10 - pillar.fade, p * -6, p * 6)
		pillar.image.ImageTransparency = pillar.fade
	end
end

return SubwayView