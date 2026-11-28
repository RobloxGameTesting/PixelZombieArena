local RunService = game:GetService("RunService")

local isStudio = RunService:IsStudio()

local Profiler = {}
Profiler.__index = Profiler

function Profiler.new(target)
	local self = setmetatable({}, Profiler)
	self.target = target
	self.totals = {}
	self.frameTotals = {}
	self.peaks = {}
	self.frames = 0
	self.elapsed = 0
	return self
end

function Profiler.wrap(data, p: string, p2, p3: string)
	if not isStudio then
		return
	end

	local v = p2[p3]
	local totals = data.totals
	local frameTotals = data.frameTotals
	totals[p] = 0
	frameTotals[p] = 0
	data.peaks[p] = 0
	p2[p3] = function(...)
		local lastTime = os.clock()
		local v2, v3, v4, v5 = v(...)
		local v6 = os.clock() - lastTime
		totals[p] += v6
		frameTotals[p] += v6
		return v2, v3, v4, v5
	end
end

function Profiler:frame(p: number)
	if not isStudio then
		return
	end

	self.frames += 1
	self.elapsed += p
	local peaks = self.peaks

	for k, frameTotal in self.frameTotals do
		if peaks[k] < frameTotal then
			peaks[k] = frameTotal
		end

		self.frameTotals[k] = 0
	end

	if self.elapsed < 1 then
		return
	end

	for k, total in self.totals do
		self.target:SetAttribute(`Prof_{k}`, math.round(total / self.frames * 1000 * 100) / 100)
		self.target:SetAttribute(`Peak_{k}`, math.round(peaks[k] * 1000 * 100) / 100)
		self.totals[k] = 0
		peaks[k] = 0
	end

	self.frames = 0
	self.elapsed = 0
end

return Profiler