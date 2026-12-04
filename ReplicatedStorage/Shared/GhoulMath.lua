local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GhoulMath = {}

function GhoulMath.isRaiser(p): boolean
	for _, v in not p and {} or p.gears do
		local v2 = Gear[v]

		if v2 and v2.kind == "Raise" then
			return true
		end
	end

	return false
end

function GhoulMath.cap(p, p2: number)
	local v = not p.matchGhouls and 1e999 or math.floor(p.matchGhouls / math.max(1, p2))
	return (math.max(1, (math.min(p.maxGhouls, v))))
end

return GhoulMath