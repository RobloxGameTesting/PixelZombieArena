local MechanistMath = {}
MechanistMath.SQUASH = 0.6
MechanistMath.heat = { bonus = 0.2, time = 2 }

function MechanistMath.sparkAt(p: number, p2: number, p3: number, p4: number, p5: number, p6)
	local v = p3 * (6.283185307179586 / p6.lap) + (p - 1) / math.max(1, p2) * 2 * 3.141592653589793
	return p4 + math.cos(v) * p6.orbit, p5 + math.sin(v) * p6.orbit * MechanistMath.SQUASH
end

function MechanistMath.sweepAngle(p: number, p2, p3: number, p4: number)
	local v = 1 - math.abs((p3 / p2.sweepTime + p4 % 7 / 7) % 1 - 0.5) * 4
	return p + math.rad(p2.sweep / 2) * v
end

return MechanistMath