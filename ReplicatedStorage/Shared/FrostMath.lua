local FrostMath = {}

function FrostMath.orbAt(data, p: number)
	local v = math.clamp((p - data.at) * data.speed, 0, data.reach)

	if data.endAt then
		v = math.min(v, (math.max(0, (data.endAt - data.at) * data.speed)))
	end

	return data.x + math.cos(data.angle) * v, data.y + math.sin(data.angle) * v
end

function FrostMath.orbEnd(data)
	return data.endAt or data.at + data.reach / math.max(data.speed, 1)
end

function FrostMath.tickAt(p, p2: number)
	return p.at + p2 * p.gap
end

function FrostMath.shardAngle(data, p: number, p2: number)
	return data.angle + p * data.spin + (p2 - 1) * (6.283185307179586 / data.per)
end

function FrostMath.burstAngle(p, p2: number, p3: number)
	return p.angle + (p2 - 1) * (6.283185307179586 / math.max(p3, 1))
end

return FrostMath