--!native
local v = { ["~"] = true, ["#"] = true }
local v2 = { ["="] = true }

local v3 = {
	Sandbags = true,
	Hatch = true,
	Bench = true,
	Stairwell = true,
	RangeTarget = true,
	RangeSmall = true,
	EggNest = true
}

local MapGeometry = {}
MapGeometry.__index = MapGeometry

function MapGeometry.toBox(data)
	return {
		minX = data.x - data.w / 2,
		minY = data.y - data.h / 2,
		maxX = data.x + data.w / 2,
		maxY = data.y + data.h / 2
	}
end

local toBox = MapGeometry.toBox

local function buildBuckets(all, world)
	local cols = math.max(1, (math.ceil((world.maxX - world.minX) / 160)))
	local rows = math.max(1, (math.ceil((world.maxY - world.minY) / 160)))
	local cells = table.create(cols * rows)

	for i = 1, cols * rows do
		cells[i] = {}
	end

	for _, item in all do
		local v4 = math.max(0, (math.floor((item.minX - 128 - world.minX) / 160)))
		local v5 = math.min(cols - 1, (math.floor((item.maxX + 128 - world.minX) / 160)))

		for i = math.max(0, (math.floor((item.minY - 128 - world.minY) / 160))), math.min(
			rows - 1,
			(math.floor((item.maxY + 128 - world.minY) / 160))
		) do
			for j = v4, v5 do
				table.insert(cells[i * cols + j + 1], item)
			end
		end
	end

	return {
		cols = cols,
		rows = rows,
		originX = world.minX,
		originY = world.minY,
		cells = cells,
		all = all
	}
end

local frozen = table.freeze({})
local function boxesNear(data, p: number, p2: number, p3: number)
	if p ~= p or p2 ~= p2 then
		return frozen
	end

	if p3 > 64 then
		return data.all
	end

	local v4 = math.floor((p - data.originX) / 160)
	local v5 = math.floor((p2 - data.originY) / 160)

	if v4 < 0 or v5 < 0 or data.cols <= v4 or data.rows <= v5 then
		return data.all
	end

	return data.cells[v5 * data.cols + v4 + 1]
end

local v4 = { minX = 0, minY = 0, maxX = 0, maxY = 0 }

function MapGeometry.pushOutOfBox(data, value: number, value2: number, p: number)
	local v5 = math.clamp(value, data.minX, data.maxX)
	local v6 = math.clamp(value2, data.minY, data.maxY)
	local v7 = value - v5
	local v8 = value2 - v6
	local v9 = v7 * v7 + v8 * v8

	if p * p <= v9 then
		return value, value2, false
	end

	if v9 > 1e-6 then
		local v10 = math.sqrt(v9)
		local v11 = p - v10
		return value + v7 / v10 * v11, value2 + v8 / v10 * v11, true
	else
		local v10 = value - data.minX
		local v11 = data.maxX - value
		local v12 = value2 - data.minY
		local v13 = math.min(v10, v11, v12, data.maxY - value2)

		if v13 == v10 then
			return data.minX - p, value2, true
		end

		if v13 == v11 then
			return data.maxX + p, value2, true
		end

		if v13 == v12 then
			return value, data.minY - p, true
		end

		return value, data.maxY + p, true
	end
end

function MapGeometry.segmentHitsBox(data, p: number, p2: number, p3: number, p4: number): boolean
	local v5 = p3 - p
	local v6 = p4 - p2
	local maxValue = 0
	local minValue = 1

	if math.abs(v5) < 1e-9 then
		if p < data.minX or data.maxX < p then
			return false
		end
	else
		local v7 = (data.minX - p) / v5
		local v8 = (data.maxX - p) / v5

		if v8 < v7 then
			v8, v7 = v7, v8
		end

		maxValue = math.max(maxValue, v7)
		minValue = math.min(minValue, v8)

		if minValue < maxValue then
			return false
		end
	end

	if math.abs(v6) < 1e-9 then
		return data.minY <= p2 and p2 <= data.maxY
	else
		local v7 = (data.minY - p2) / v6
		local v8 = (data.maxY - p2) / v6

		if v8 < v7 then
			v8, v7 = v7, v8
		end

		return math.max(maxValue, v7) <= math.min(minValue, v8)
	end
end

function MapGeometry.new(map)
	local object = setmetatable({}, MapGeometry)
	object.map = map
	object.bounds = map.bounds
	object.world = map.world
	object.solids = {}
	object.blockers = {}

	for _, wall in map.walls do
		local v5 = toBox(wall)
		table.insert(object.solids, v5)
		table.insert(object.blockers, v5)
	end

	for _, v5 in map.props do
		local v6 = toBox(v5)
		table.insert(object.solids, v6)

		if not v3[v5.kind] then
			table.insert(object.blockers, v6)
		end
	end

	object.solidBuckets = buildBuckets(object.solids, map.world)
	object.blockerBuckets = buildBuckets(object.blockers, map.world)

	if not map.tiles then
		return object
	end

	object.tileSize = map.tileSize
	object.tileRows = #map.tiles
	object.tileCols = #map.tiles[1]
	local minX = map.bounds.minX
	local minY = map.bounds.minY
	object.tileOriginX = minX
	object.tileOriginY = minY
	object.tileBlocked = {}
	object.tileBridge = {}

	for k, tile in map.tiles do
		for i = 1, #tile do
			local v5 = string.sub(tile, i, i)
			object.tileBlocked[(k - 1) * object.tileCols + i] = v[v5] == true
			object.tileBridge[(k - 1) * object.tileCols + i] = v2[v5] == true

			if v5 ~= "#" then
				continue
			end

			object.tileWall = object.tileWall or {}
			object.tileWall[(k - 1) * object.tileCols + i] = true
		end
	end

	object.tileNearBridge = {}

	for i = 0, object.tileRows - 1 do
		for j = 0, object.tileCols - 1 do
			if not object.tileBridge[i * object.tileCols + j + 1] then
				continue
			end

			for k = math.max(0, i - 2), math.min(object.tileRows - 1, i + 2) do
				for i2 = math.max(0, j - 2), math.min(object.tileCols - 1, j + 2) do
					object.tileNearBridge[k * object.tileCols + i2 + 1] = true
				end
			end
		end
	end

	return object
end

function MapGeometry:setExtraSolids(p: string, options)
	if not self.baseSolids then
		self.baseSolids = self.solids
		self.extraSolids = {}
	end

	local v5 = {}

	for _, v6 in options or {} do
		table.insert(v5, toBox(v6))
	end

	local extraSolids = self.extraSolids

	if not (#v5 > 0) then
		v5 = nil
	end

	extraSolids[p] = v5
	local clone = table.clone(self.baseSolids)

	for _, extraSolid in self.extraSolids do
		table.move(extraSolid, 1, #extraSolid, #clone + 1, clone)
	end

	self.solids = clone
	self.solidBuckets = buildBuckets(clone, self.map.world)
end

function MapGeometry:tileBlockedAt(p: number, p2: number)
	if p < 0 or p2 < 0 or self.tileCols <= p or self.tileRows <= p2 then
		return true
	end

	return self.tileBlocked[p2 * self.tileCols + p + 1]
end

function MapGeometry:onBlockedTile(p: number, p2: number)
	if not self.tileBlocked then
		return false
	end

	local tileSize = self.tileSize
	return self:tileBlockedAt(
		math.floor((p - self.tileOriginX) / tileSize),
		(math.floor((p2 - self.tileOriginY) / tileSize))
	)
end

local function clampToTile(p: number, value: number, p2: number, tileSize: number) -- 2 equivalent calls inferred from this helper
	local v5 = p2 + math.floor((p - p2) / tileSize) * tileSize
	return (math.clamp(value, v5 + 0.5, v5 + tileSize - 0.5))
end

function MapGeometry:keepOnFloor(p: number, p2: number, p3: number, p4: number, flag: boolean?)
	if self:onBlockedTile(p3, p2) then
		p3 = clampToTile(p, p3, self.tileOriginX, self.tileSize) -- inferred equivalent call
	end

	if self:onBlockedTile(p3, p4) then
		p4 = clampToTile(p2, p4, self.tileOriginY, self.tileSize) -- inferred equivalent call
	end

	if flag then
		if self:onBlockedTile(p3, p4) then
			return p, p2
		end

		return p3, p4
	elseif self:isWalkable(p3, p4) then
		return p3, p4
	else
		return p, p2
	end
end

function MapGeometry:standRadius(p: number, p2: number, p3: number)
	if p3 > 30 and self.tileBlocked and self:touchesBridge(p, p2, p3) then
		return 30
	end

	return p3
end

function MapGeometry.onWallTile(data, p: number, p2: number): boolean
	if not data.tileWall then
		return false
	end

	local tileSize = data.tileSize
	local v5 = math.floor((p - data.tileOriginX) / tileSize)
	local v6 = math.floor((p2 - data.tileOriginY) / tileSize)

	if v5 < 0 or v6 < 0 or data.tileCols <= v5 or data.tileRows <= v6 then
		return false
	end

	return data.tileWall[v6 * data.tileCols + v5 + 1] == true
end

function MapGeometry:pushOutOfTiles(p: number, p2: number, p3: number)
	local tileSize = self.tileSize
	local tileOriginX = self.tileOriginX
	local tileOriginY = self.tileOriginY
	local v5 = math.floor((p - p3 - tileOriginX) / tileSize)
	local v6 = math.floor((p + p3 - tileOriginX) / tileSize)

	for i = math.floor((p2 - p3 - tileOriginY) / tileSize), math.floor((p2 + p3 - tileOriginY) / tileSize) do
		for j = v5, v6 do
			if not self:tileBlockedAt(j, i) then
				continue
			end

			local minX = tileOriginX + j * tileSize
			local minY = tileOriginY + i * tileSize
			local maxX = minX + tileSize
			local maxY = minY + tileSize
			v4.minX = minX
			v4.minY = minY
			v4.maxX = maxX
			v4.maxY = maxY
			p, p2 = MapGeometry.pushOutOfBox(v4, p, p2, p3)
		end
	end

	return p, p2
end

function MapGeometry:touchesBridge(p: number, p2: number, p3: number): boolean
	local tileSize = self.tileSize
	local tileOriginX = self.tileOriginX
	local tileOriginY = self.tileOriginY
	local tileCols = self.tileCols
	local tileRows = self.tileRows

	if p3 <= 2 * tileSize then
		local v5 = math.floor((p - tileOriginX) / tileSize)
		local v6 = math.floor((p2 - tileOriginY) / tileSize)

		if
			v5 >= 0
			and v6 >= 0
			and v5 < tileCols
			and v6 < tileRows
			and not self.tileNearBridge[v6 * tileCols + v5 + 1]
		then
			return false
		end
	end

	for i = math.max(0, (math.floor((p2 - p3 - tileOriginY) / tileSize))), math.min(
		tileRows - 1,
		(math.floor((p2 + p3 - tileOriginY) / tileSize))
	) do
		for j = math.max(0, (math.floor((p - p3 - tileOriginX) / tileSize))), math.min(
			tileCols - 1,
			(math.floor((p + p3 - tileOriginX) / tileSize))
		) do
			if self.tileBridge[i * tileCols + j + 1] then
				return true
			end
		end
	end

	return false
end

function MapGeometry:pushOut(p: number, p2: number, p3: number)
	for _, v5 in boxesNear(self.solidBuckets, p, p2, p3) do
		p, p2 = MapGeometry.pushOutOfBox(v5, p, p2, p3)
	end

	if self.tileBlocked then
		p, p2 = self:pushOutOfTiles(p, p2, p3)
	end

	return p, p2
end

function MapGeometry.pushOutBlockers(p, p2: number, p3: number, p4: number)
	local bounds = p.bounds

	for _, v5 in boxesNear(p.blockerBuckets, p2, p3, p4) do
		local v6

		if v5.minX <= p2 and p2 <= v5.maxX and v5.minY <= p3 then
			v6 = p3 <= v5.maxY
		else
			v6 = false
		end

		if v6 and bounds then
			local v7 = p3
			local v8 = p2
			local v9 = 1e999

			for _, v10 in {
				{ p2 - v5.minX, v5.minX - p4, p3 },
				{ v5.maxX - p2, v5.maxX + p4, p3 },
				{ p3 - v5.minY, p2, v5.minY - p4 },
				{ v5.maxY - p3, p2, v5.maxY + p4 }
			} do
				local v11 = v10[2]
				local v12 = v10[3]
				local v13

				if bounds.minX + p4 <= v11 and v11 <= bounds.maxX - p4 and bounds.minY + p4 <= v12 then
					v13 = v12 <= bounds.maxY - p4
				else
					v13 = false
				end

				if not (v13 and v10[1] < v9) then
					continue
				end

				v9 = v10[1]
				v7 = v12
				v8 = v11
			end

			if v9 < 1e999 then
				p3 = v7
				p2 = v8
				continue
			end
		end

		p2, p3 = MapGeometry.pushOutOfBox(v5, p2, p3, p4)
	end

	return p2, p3
end

local function insideAny(items, p: number, p2: number): boolean
	for _, item in items do
		if item.minX <= p and p <= item.maxX and item.minY <= p2 and p2 <= item.maxY then
			return true
		end
	end

	return false
end

local function segmentHitsAny(items, p: number, p2: number, p3: number, p4: number): boolean
	local v5 = math.min(p, p3)
	local v6 = math.max(p, p3)
	local v7 = math.min(p2, p4)
	local v8 = math.max(p2, p4)

	for _, item in items do
		if
			v5 <= item.maxX
			and item.minX <= v6
			and v7 <= item.maxY
			and item.minY <= v8
			and MapGeometry.segmentHitsBox(item, p, p2, p3, p4)
		then
			return true
		end
	end

	return false
end

function MapGeometry:isWalkable(p: number, p2: number): boolean
	return not (insideAny(boxesNear(self.solidBuckets, p, p2, 0), p, p2) or self:onBlockedTile(p, p2))
end

function MapGeometry:regionAt(p: number, p2: number)
	if not self.tileBlocked then
		return nil
	end

	local tileSize = self.tileSize
	local tileOriginX = self.tileOriginX
	local tileOriginY = self.tileOriginY
	local tileCols = self.tileCols
	local tileRows = self.tileRows
	local tileRegions = self.tileRegions

	if not tileRegions then
		tileRegions = {}
		self.tileRegions = tileRegions
		local v5 = {}

		for i = 0, tileRows - 1 do
			for j = 0, tileCols - 1 do
				v5[i * tileCols + j + 1] = self:isWalkable(
					tileOriginX + (j + 0.5) * tileSize,
					tileOriginY + (i + 0.5) * tileSize
				)
			end
		end

		local count = 0

		for i = 1, tileRows * tileCols do
			if not v5[i] or tileRegions[i] then
				continue
			end

			count += 1
			tileRegions[i] = count
			local v6 = { i }
			local v7 = 1

			while v7 <= #v6 do
				local v8 = v6[v7]
				v7 += 1
				local v9 = (v8 - 1) % tileCols
				local v10 = (v8 - 1) // tileCols

				for _, v11 in {
					{ 1, 0 },
					{ -1, 0 },
					{ 0, 1 },
					{ 0, -1 }
				} do
					local v12 = v9 + v11[1]
					local v13 = v10 + v11[2]
					local v14 = v13 * tileCols + v12 + 1

					if not (v12 >= 0 and v13 >= 0 and v12 < tileCols and v13 < tileRows) then
						continue
					end

					if not v5[v14] or tileRegions[v14] then
						continue
					end

					tileRegions[v14] = count
					table.insert(v6, v14)
				end
			end
		end
	end

	local v5 = math.floor((p - tileOriginX) / tileSize)
	local v6 = math.floor((p2 - tileOriginY) / tileSize)

	if v5 >= 0 and v6 >= 0 and v5 < tileCols and v6 < tileRows and tileRegions[v6 * tileCols + v5 + 1] then
		return tileRegions[v6 * tileCols + v5 + 1]
	end

	local v7 = 1e999
	local v8 = nil

	for i = v6 - 1, v6 + 1 do
		for j = v5 - 1, v5 + 1 do
			local v9

			if j >= 0 and i >= 0 and j < tileCols and i < tileRows then
				v9 = tileRegions[i * tileCols + j + 1]
			else
				v9 = false
			end

			if not v9 then
				continue
			end

			local v10 = tileOriginX + (j + 0.5) * tileSize - p
			local v11 = tileOriginY + (i + 0.5) * tileSize - p2
			local v12 = v10 * v10 + v11 * v11

			if not (v12 < v7) then
				continue
			end

			v8 = v9
			v7 = v12
		end
	end

	return v8
end

function MapGeometry:walkClear(p: number, p2: number, p3: number, p4: number)
	return not segmentHitsAny(self.solids, p, p2, p3, p4) and self:tilesClear(p, p2, p3, p4)
end

function MapGeometry:tilesClear(p: number, p2: number, p3: number, p4: number): boolean
	if not self.tileBlocked then
		return true
	end

	local v5 = p3 - p
	local v6 = p4 - p2
	local v7 = math.max(1, (math.ceil(math.sqrt(v5 * v5 + v6 * v6) / (self.tileSize / 2))))

	for i = 1, v7 do
		local v8 = i / v7

		if self:onBlockedTile(p + v5 * v8, p2 + v6 * v8) then
			return false
		end
	end

	return true
end

function MapGeometry:touchesHigh(p: number, p2: number, p3: number): boolean
	local v5 = p2
	local v6 = p

	for _, v7 in boxesNear(self.blockerBuckets, p, p2, p3) do
		v6, v5 = MapGeometry.pushOutOfBox(v7, v6, v5, p3)
	end

	if self.tileBlocked then
		v6, v5 = self:pushOutOfTiles(v6, v5, p3)
	end

	local bounds = self.bounds
	local v7 = math.clamp(v6, bounds.minX + p3, bounds.maxX - p3)
	local v8 = math.clamp(v5, bounds.minY + p3, bounds.maxY - p3)
	return (v7 - p) ^ 2 + (v8 - p2) ^ 2 > 4
end

function MapGeometry:walkLine(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, flag: boolean?)
	local v5 = p2
	local v6 = p

	for i = 1, math.ceil(p5 / p7) do
		local v7 = math.min(i * p7, p5)
		local v8 = p + p3 * v7
		local v9 = p2 + p4 * v7
		local v10

		if flag then
			v10 = not (self:onBlockedTile(v8, v9) or insideAny(boxesNear(self.blockerBuckets, v8, v9, 0), v8, v9))
				and self:segmentClear(p, p2, v8, v9)
				and self:tilesClear(p, p2, v8, v9)
		else
			v10 = self:isWalkable(v8, v9) and self:walkClear(p, p2, v8, v9)
		end

		if not v10 then
			break
		end

		local player, v11 = self:resolvePlayer(v8, v9, p6)

		if (player - v8) ^ 2 + (v11 - v9) ^ 2 <= 4 then
			v5 = v9
			v6 = v8
		elseif not flag or self:touchesHigh(v8, v9, p6) then
			break
		end
	end

	return v6, v5
end

function MapGeometry:canStand(p: number, p2: number, p3: number): boolean
	if not self:isWalkable(p, p2) then
		return false
	end

	local player, v5 = self:resolvePlayer(p, p2, p3)
	return (player - p) ^ 2 + (v5 - p2) ^ 2 <= 4
end

function MapGeometry:nearestStand(p: number, p2: number, p3: number, value: number?)
	local player, v5 = self:resolvePlayer(p, p2, p3)

	if self:canStand(player, v5, p3) then
		return player, v5
	end

	local total = 16
	local v6 = value or 1600

	while total <= v6 do
		local v7 = math.max(8, (math.ceil(6.283185307179586 * total / 16)))
		local v8 = 1e999
		local v9 = nil
		local v10 = nil

		for i = 0, v7 - 1 do
			local v11 = i / v7 * 2 * 3.141592653589793
			local player2, v12 = self:resolvePlayer(p + math.cos(v11) * total, p2 + math.sin(v11) * total, p3)

			if not self:canStand(player2, v12, p3) then
				continue
			end

			local v13 = (player2 - p) ^ 2 + (v12 - p2) ^ 2

			if not (v13 < v8) then
				continue
			end

			v10 = v12
			v9 = player2
			v8 = v13
		end

		if v9 then
			return v9, v10
		end

		total += 16
	end

	return nil, nil
end

function MapGeometry:unstick(p: number, p2: number, p3: number)
	local player, v5 = self:resolvePlayer(p, p2, p3)

	if self:isWalkable(player, v5) then
		return nil, nil
	end

	return self:nearestStand(p, p2, p3)
end

function MapGeometry:resolvePlayer(p: number, p2: number, p3: number)
	local v5, v6 = self:pushOut(p, p2, p3)
	local bounds = self.bounds
	return math.clamp(v5, bounds.minX + p3, bounds.maxX - p3), (math.clamp(v6, bounds.minY + p3, bounds.maxY - p3))
end

function MapGeometry:walkTo(p: number, p2: number, p3: number, p4: number, p5: number)
	if self:isWalkable(p, p2) then
		local v5 = p3 - p
		local v6 = p4 - p2
		local v7 = math.max(1, (math.ceil(math.sqrt(v5 * v5 + v6 * v6) / 8)))

		for i = 1, v7 do
			local player, v8 = self:resolvePlayer(p + v5 / v7, p2 + v6 / v7, p5)

			if self:isWalkable(player, v8) then
				p2 = v8
				p = player
			else
				if i ~= 1 then
					break
				end

				local player2, v9 = self:resolvePlayer(p, p2, p5)

				if self:isWalkable(player2, v9) then
					break
				end

				local nearestStand, v10 = self:nearestStand(p, p2, p5, 400)

				if nearestStand and v10 then
					return nearestStand, v10
				end

				break
			end
		end

		return p, p2
	else
		local player, v5 = self:resolvePlayer(p3, p4, p5)

		if self:isWalkable(player, v5) then
			return player, v5
		end

		local nearestStand, v6 = self:nearestStand(p, p2, p5, 400)

		if nearestStand and v6 then
			return nearestStand, v6
		end

		return player, v5
	end
end

function MapGeometry:resolveEnemy(p: number, p2: number, p3: number)
	local v5, v6

	if self.tileBlocked and p3 > 30 and self:touchesBridge(p, p2, p3) then
		for _, v7 in boxesNear(self.solidBuckets, p, p2, p3) do
			p, p2 = MapGeometry.pushOutOfBox(v7, p, p2, p3)
		end

		v5, v6 = self:pushOutOfTiles(p, p2, 30)
	else
		v5, v6 = self:pushOut(p, p2, p3)
	end

	local world = self.world
	return math.clamp(v5, world.minX + p3, world.maxX - p3), (math.clamp(v6, world.minY + p3, world.maxY - p3))
end

function MapGeometry.isSolid(p, p2: number, p3: number)
	return insideAny(boxesNear(p.blockerBuckets, p2, p3, 0), p2, p3)
end

function MapGeometry:segmentClear(p: number, p2: number, p3: number, p4: number): boolean
	return not segmentHitsAny(self.blockers, p, p2, p3, p4)
end

function MapGeometry:buildGrid(cellSize: number, p: number)
	local world = self.world
	local cols = math.ceil((world.maxX - world.minX) / cellSize)
	local rows = math.ceil((world.maxY - world.minY) / cellSize)
	local blocked = table.create(cols * rows, false)

	for _, solid in self.solids do
		local v5 = math.max(0, (math.floor((solid.minX - p - world.minX) / cellSize)))
		local v6 = math.min(cols - 1, math.ceil((solid.maxX + p - world.minX) / cellSize) - 1)

		for i = math.max(0, (math.floor((solid.minY - p - world.minY) / cellSize))), math.min(
			rows - 1,
			math.ceil((solid.maxY + p - world.minY) / cellSize) - 1
		) do
			for j = v5, v6 do
				blocked[i * cols + j + 1] = true
			end
		end
	end

	if self.tileBlocked then
		for i = 0, rows - 1 do
			for j = 0, cols - 1 do
				if not self:onBlockedTile(world.minX + (j + 0.5) * cellSize, world.minY + (i + 0.5) * cellSize) then
					continue
				end

				blocked[i * cols + j + 1] = true
			end
		end
	end

	return {
		cols = cols,
		rows = rows,
		cellSize = cellSize,
		originX = world.minX,
		originY = world.minY,
		blocked = blocked
	}
end

return MapGeometry