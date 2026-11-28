--!native
local SpatialHash = {}
SpatialHash.__index = SpatialHash

function SpatialHash.new(cellSize: number)
	local self = setmetatable({}, SpatialHash)
	self.cellSize = cellSize
	self.cells = {}
	self.cellCount = 0
	self.used = {}
	self.usedCount = 0
	return self
end

function SpatialHash:clear()
	if self.cellCount > 4096 then
		self.cells = {}
		self.cellCount = 0
		table.clear(self.used)
		self.usedCount = 0
	else
		local used = self.used

		for i = 1, self.usedCount do
			table.clear(used[i])
			used[i] = nil
		end

		self.usedCount = 0
	end
end

function SpatialHash:insert(p, p2: number, p3: number)
	local cellSize = self.cellSize
	local v = math.floor(p2 / cellSize) * 1000000 + math.floor(p3 / cellSize)
	local v2 = self.cells[v]

	if not v2 then
		v2 = {}
		self.cells[v] = v2
		self.cellCount += 1
	end

	if v2[1] == nil then
		self.usedCount += 1
		self.used[self.usedCount] = v2
	end

	table.insert(v2, p)
end

function SpatialHash.query(p, p2: number, p3: number, p4: number, list)
	table.clear(list)
	local cellSize = p.cellSize
	local cells = p.cells
	local count = 0

	for i = math.floor((p2 - p4) / cellSize), math.floor((p2 + p4) / cellSize) do
		for j = math.floor((p3 - p4) / cellSize), math.floor((p3 + p4) / cellSize) do
			local cell = cells[i * 1000000 + j]

			if not cell then
				continue
			end

			for _, v in cell do
				count += 1
				list[count] = v
			end
		end
	end

	return count
end

return SpatialHash