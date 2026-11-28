local Stats = {}
Stats.__index = Stats

function Stats.new(p)
	local self = setmetatable({}, Stats)
	self.base = table.clone(p)
	self.sources = {}
	self.cache = {}
	return self
end

function Stats.setSource(p, p2: string, p3)
	p.sources[p2] = p3
	table.clear(p.cache)
end

function Stats.removeSource(p, p2: string)
	p.sources[p2] = nil
	table.clear(p.cache)
end

function Stats.get(data, p: string)
	local v = data.cache[p]

	if v then
		return v
	end

	local total = 0
	local total2 = 0

	for _, source in data.sources do
		for _, v2 in source do
			if v2.stat ~= p then
				continue
			end

			total += v2.add or 0
			total2 += v2.mult or 0
		end
	end

	local v2 = ((data.base[p] or 0) + total) * (total2 + 1)
	data.cache[p] = v2
	return v2
end

return Stats