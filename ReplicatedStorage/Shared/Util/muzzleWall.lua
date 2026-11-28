return function(object, p: number, p2: number, p3: number, p4: number)
	if object:segmentClear(p, p2, p3, p4) then
		return nil, nil
	end

	local v = p3 - p
	local v2 = p4 - p2
	local v3 = math.max(1, (math.ceil(math.sqrt(v * v + v2 * v2) / 2)))
	local v4 = p2
	local v5 = p

	for i = 1, v3 do
		local v6 = p + v * i / v3
		local v7 = p2 + v2 * i / v3

		if object:isSolid(v6, v7) then
			return v5, v4
		end

		v4 = v7
		v5 = v6
	end

	return nil, nil
end