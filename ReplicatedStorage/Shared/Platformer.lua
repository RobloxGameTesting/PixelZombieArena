local Platformer = {}
Platformer.STEP = 1 / 120
Platformer.TILE = 100 / 3
Platformer.SOLID = { ["#"] = true, ["<"] = true, [">"] = true }
Platformer.THIN = {
	["="] = true,
	["~"] = true,
	_ = true,
	x = true,
	["^"] = true
}
local solid = Platformer.SOLID
local thin = Platformer.THIN
local v = { _ = true }

Platformer.defaults = {
	gravity = 1700,
	jumpHeight = 100,
	run = 200,
	groundAccel = 12000,
	pushDecel = 2600,
	airAccel = 2600,
	airControl = 0.75,
	airStop = 0.6,
	iceAccel = 360,
	coyote = 0.1,
	buffer = 0.12,
	maxFall = 780,
	jumpCut = 1,
	width = 24,
	height = 66,
	dropTime = 0.25,
	bounce = 1.6,
	corner = 9
}

function Platformer.towerParams()
	local clone = table.clone(Platformer.defaults)
	local success, result = pcall(function()
		local RunService = game:GetService("RunService")
		return RunService:IsStudio()
	end)

	if success and result then
		local towerJumpHeight = workspace:GetAttribute("TowerJumpHeight")

		if typeof(towerJumpHeight) == "number" and towerJumpHeight == towerJumpHeight and towerJumpHeight > 0 then
			clone.jumpHeight = towerJumpHeight
		end
	end

	return clone
end

function Platformer.compile(p)
	local tile = Platformer.TILE
	local rows = p.rows
	local result = {
		cols = #rows[1],
		rows = #rows,
		cells = {},
		startX = tile * 1.5,
		startY = tile * (#rows - 1),
		markers = {},
		movers = p.movers or {},
		width = #rows[1] * tile,
		height = #rows * tile
	}

	for k, row in rows do
		local v2 = {}

		for i = 1, #row do
			local kind = string.sub(row, i, i)

			if kind == "S" then
				local startX = (i - 0.5) * tile
				local startY = k * tile
				result.startX = startX
				result.startY = startY
			elseif kind == "C" or kind == "G" then
				table.insert(result.markers, {
					kind = kind,
					x = (i - 0.5) * tile,
					y = k * tile
				})
			end

			v2[i] = not (solid[kind] or thin[kind]) and "." or kind
		end

		result.cells[k] = v2
	end

	return result
end

function Platformer.cell(data, p: number, p2: number, p3: number?)
	local lookup = data.lookup

	if lookup then
		local v2 = lookup(p, p2)

		if v2 == "x" and p3 and data.isGone and data.isGone(p, p2, p3) then
			return "."
		end

		return v2
	end

	if p < 1 or data.cols < p or data.rows < p2 then
		return "#"
	end

	if p2 < 1 then
		return "."
	end

	return data.cells[p2][p]
end

function Platformer.moverAt(data, p: number)
	local tile = Platformer.TILE
	local v2 = 0.5 - math.cos(p / data.period * 3.141592653589793 * 2) * 0.5
	return (data.from - 1 + (data.to - data.from) * v2) * tile, (data.row - 1) * tile, data.width * tile
end

function Platformer.newBody(p, time: number)
	return {
		x = p.startX,
		y = p.startY,
		vx = 0,
		vy = 0,
		time = time,
		grounded = true,
		surface = "#",
		surfaceRow = nil,
		mover = nil,
		coyoteLeft = 0,
		bufferLeft = 0,
		jumping = false,
		dropRow = nil,
		dropMover = nil,
		dropUntil = 0,
		landedAt = -1,
		landSpeed = 0,
		jumpedAt = -1,
		bouncedAt = -1,
		stunUntil = 0,
		pushed = false,
		windX = 0
	}
end

function Platformer:push(vx: number, p: number)
	self.vx = vx
	self.pushed = true
	self.stunUntil = math.max(self.stunUntil, self.time + p)
	self.jumping = false
end

local function approach(vx: number, p: number, p2: number) -- 3 equivalent calls inferred from this helper
	if vx < p then
		return (math.min(vx + p2, p))
	end

	return (math.max(vx - p2, p))
end

local function dropping(data, p: number?, p2: number?): boolean
	if data.time >= data.dropUntil then
		return false
	end

	if p == nil or data.dropRow ~= p then
		if p2 == nil then
			return false
		end

		return data.dropMover == p2
	end

	return true
end

local function better(p: string?, cell: string) -- 2 equivalent calls inferred from this helper
	if not p then
		return cell
	end

	if cell == "^" or p == "^" then
		return "^"
	end

	if cell == "x" or p == "x" then
		return "x"
	end

	return if p == "~" then cell else p
end

local function support(data, p, data2)
	local tile = Platformer.TILE
	local v2 = data.x - data2.width / 2
	local v3 = data.x + data2.width / 2 - 0.01
	local v4 = math.floor(v2 / tile) + 1
	local v5 = math.floor(v3 / tile) + 1
	local v6 = math.floor(data.y / tile + 0.5) + 1

	if math.abs(data.y - (v6 - 1) * tile) < 0.05 then
		local v7 = nil

		for i = v4, v5 do
			local cell = Platformer.cell(p, i, v6, data.time)

			if solid[cell] then
				return cell, v6, nil
			end

			if not thin[cell] then
				continue
			end

			local v8

			if data.time >= data.dropUntil then
				v8 = false
			else
				v8 = v6 ~= nil and data.dropRow == v6
			end

			if not v8 then
				v7 = better(v7, cell) -- inferred equivalent call
			end
		end

		if v7 then
			return v7, v6, nil
		end
	end

	for k, mover in p.movers do
		local moverAt, v7, v8 = Platformer.moverAt(mover, data.time)

		if not (math.abs(data.y - v7) < 0.5 and moverAt < v3 and v2 < moverAt + v8) then
			continue
		end

		local v9

		if data.time >= data.dropUntil or k == nil then
			v9 = false
		else
			v9 = data.dropMover == k
		end

		if not v9 then
			return "m", nil, k
		end
	end

	return nil, nil, nil
end

local function land(state, surface: string, surfaceRow: number?, mover: number?) -- 3 equivalent calls inferred from this helper
	state.landSpeed = state.vy
	state.landedAt = state.time
	state.grounded = true
	state.vy = 0
	state.surface = surface
	state.surfaceRow = surfaceRow
	state.mover = mover
	state.jumping = false
end

local function touchCrumble(data, p, data2)
	if data.surface ~= "x" or not (p.touchCrumble and data.surfaceRow) then
		return
	end

	local tile = Platformer.TILE
	local v2 = data.x - data2.width / 2
	local v3 = data.x + data2.width / 2 - 0.01

	for i = math.floor(v2 / tile) + 1, math.floor(v3 / tile) + 1 do
		if Platformer.cell(p, i, data.surfaceRow) == "x" then
			p.touchCrumble(i, data.surfaceRow, data.time)
		end
	end
end

function Platformer:step(data, p, data2, p2: number)
	local tile = Platformer.TILE
	local time = self.time
	self.time += p2
	local time2 = self.time
	local halfWidth = data2.width / 2
	local v2 = time2 < self.stunUntil
	local v3 = v2 and 0 or data.x
	local v4 = data.jumpPressed and not v2
	local v5

	if self.grounded and self.mover then
		local mover = p.movers[self.mover]
		local moverAt = Platformer.moverAt(mover, time)
		local moverAt2, v6 = Platformer.moverAt(mover, time2)
		v5 = moverAt2 - moverAt
		self.y = v6
	else
		v5 = 0
	end

	local v6 = v3 * data2.run

	if self.grounded then
		self.pushed = false
		local v7

		if self.surface == "~" then
			v7 = data2.iceAccel
		elseif v2 then
			v7 = data2.pushDecel or data2.groundAccel
		else
			v7 = data2.groundAccel
		end

		self.vx = approach(self.vx, v6, v7 * p2) -- inferred equivalent call
	elseif v3 == 0 then
		if not v2 and not self.pushed and (data2.airStop or 0) > 0 then
			self.vx = approach( -- inferred equivalent call
				self.vx,
				0,
				(data2.airAccel or data2.groundAccel) * data2.airControl * data2.airStop * p2
			)
		end
	else
		self.vx = approach(self.vx, v6, (data2.airAccel or data2.groundAccel) * data2.airControl * p2) -- inferred equivalent call
	end

	if v4 then
		self.bufferLeft = data2.buffer
	end

	if self.grounded then
		self.coyoteLeft = data2.coyote
	end

	if self.bufferLeft > 0 and self.coyoteLeft > 0 and not v2 then
		if data.down and self.grounded and not (solid[self.surface] or v[self.surface]) then
			local surfaceRow = self.surfaceRow
			local mover = self.mover
			local dropUntil = time2 + data2.dropTime
			self.dropRow = surfaceRow
			self.dropMover = mover
			self.dropUntil = dropUntil
			self.grounded = false
			self.mover = nil
			self.vy = 0
		else
			local v7 = self.surface == "^"
			self.vy = -math.sqrt(2 * data2.gravity * data2.jumpHeight * (not v7 and 1 or data2.bounce))
			self.jumping = true
			self.jumpedAt = time2

			if v7 then
				self.bouncedAt = time2
			end

			self.grounded = false
			self.mover = nil
		end

		self.bufferLeft = 0
		self.coyoteLeft = 0
	end

	self.bufferLeft = math.max(0, self.bufferLeft - p2)

	if not self.grounded then
		self.coyoteLeft = math.max(0, self.coyoteLeft - p2)
	end

	if self.jumping and not data.jumpHeld and self.vy < 0 then
		self.vy *= data2.jumpCut
		self.jumping = false
	end

	if not self.grounded then
		self.vy = math.min(self.vy + data2.gravity * p2, data2.maxFall)

		if self.vy >= 0 then
			self.jumping = false
		end
	end

	local v7 = self.vx * p2 + v5 + self.windX * p2

	if v7 ~= 0 then
		local v8 = self.x + v7
		local v9 = math.floor((self.y - data2.height) / tile) + 1
		local v10 = math.floor((self.y - 0.01) / tile) + 1
		local v11

		if v7 > 0 then
			v11 = v8 + halfWidth - 0.01
		else
			v11 = v8 - halfWidth
		end

		local v12 = math.floor(v11 / tile) + 1

		for i = v9, v10 do
			if solid[Platformer.cell(p, v12, i, time2)] then
				local v13 = (i - 1) * tile
				local v14 = self.y - v13
				local v15

				if i == v10 and v14 > 0 then
					v15 = v14 <= data2.corner
				else
					v15 = false
				end

				if v15 then
					for j = math.floor((v13 - data2.height) / tile) + 1, i - 1 do
						if solid[Platformer.cell(p, v12, j, time2)] then
							v15 = false
							break
						end
					end
				end

				if v15 then
					self.y = v13

					if self.grounded or not (self.vy > 0) then
						break
					end

					land(self, Platformer.cell(p, v12, i, time2), i) -- inferred equivalent call
				else
					if v7 > 0 then
						v8 = (v12 - 1) * tile - halfWidth
					else
						v8 = v12 * tile + halfWidth
					end

					self.vx = 0
				end

				break
			end
		end

		self.x = v8
	end

	if self.grounded then
		local surface, surfaceRow, mover = support(self, p, data2)

		if surface then
			self.surface = surface
			self.surfaceRow = surfaceRow
			self.mover = mover
			touchCrumble(self, p, data2)
		else
			self.grounded = false
			self.mover = nil
		end
	else
		local y = self.y
		local v8 = self.y + self.vy * p2
		local v9 = self.x - halfWidth
		local v10 = self.x + halfWidth - 0.01
		local v11 = math.floor(v9 / tile) + 1
		local v12 = math.floor(v10 / tile) + 1

		if self.vy > 0 then
			local v13 = math.floor(v8 / tile) + 1
			local v14 = (v13 - 1) * tile

			if y <= v14 + 0.001 and v14 <= v8 then
				local v15 = nil

				for i = v11, v12 do
					local cell = Platformer.cell(p, i, v13, time2)

					if solid[cell] then
						v15 = cell
						break
					end

					if not thin[cell] then
						continue
					end

					local v16

					if self.time >= self.dropUntil then
						v16 = false
					else
						v16 = v13 ~= nil and self.dropRow == v13
					end

					if not v16 then
						v15 = better(v15, cell) -- inferred equivalent call
					end
				end

				if v15 then
					self.y = v14
					land(self, v15, v13) -- inferred equivalent call
					touchCrumble(self, p, data2)
					return
				end
			end

			for k, mover in p.movers do
				local _, v15 = Platformer.moverAt(mover, time)
				local moverAt, v16, v17 = Platformer.moverAt(mover, time2)

				if not (y <= v15 + 0.001 and v16 <= v8 and moverAt < v10 and v9 < moverAt + v17) then
					continue
				end

				local v18

				if self.time >= self.dropUntil or k == nil then
					v18 = false
				else
					v18 = self.dropMover == k
				end

				if not v18 then
					self.y = v16
					land(self, "m", nil, k) -- inferred equivalent call
					return
				end
			end
		elseif self.vy < 0 then
			local v13 = math.floor((v8 - data2.height) / tile) + 1
			local v14 = false
			local v15 = false
			local v16 = false

			for i = v11, v12 do
				if not solid[Platformer.cell(p, i, v13, time2)] then
					continue
				end

				if i == v11 then
					v14 = true
				elseif i == v12 then
					v15 = true
				else
					v16 = true
				end
			end

			if v14 or v15 or v16 then
				local v17 = false

				if not v16 and v14 ~= v15 then
					if v14 and v11 * tile - v9 <= data2.corner then
						self.x = v11 * tile + halfWidth
						v17 = true
					elseif v15 and v10 - (v12 - 1) * tile <= data2.corner then
						self.x = (v12 - 1) * tile - halfWidth
						v17 = true
					end
				end

				if not v17 then
					v8 = v13 * tile + data2.height
					self.vy = 0
					self.jumping = false
				end
			end
		end

		self.y = v8
	end
end

return Platformer