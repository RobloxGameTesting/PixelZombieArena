return function(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number)
	local v = p6 - p4
	local v2 = p7 - p5
	local v3 = v * v + v2 * v2

	if v3 < 1e-6 then
		return nil
	end

	local v4 = ((p - p4) * v + (p2 - p5) * v2) / v3

	if v4 <= 0 then
		return nil
	end

	local v5 = math.min(v4, 1)
	local v6 = p - (p4 + v * v5)
	local v7 = p2 - (p5 + v2 * v5)
	local v8 = p3 + p8
	local v9 = v6 * v6 + v7 * v7
	return if not (v8 * v8 < v9) then v5 else nil
end