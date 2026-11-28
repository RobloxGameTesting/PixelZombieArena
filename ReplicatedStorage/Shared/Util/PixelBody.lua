local PixelBodies = require(script.Parent.Parent.Defs.PixelBodies)
local pointBlank = require(script.Parent.pointBlank)

local PixelBody = {}
PixelBody.bodies = PixelBodies
PixelBody.MAX_UP = 0
PixelBody.MAX_DOWN = 0

for _, pixelBody in PixelBodies do
	PixelBody.MAX_UP = math.max(PixelBody.MAX_UP, -pixelBody.top)
	PixelBody.MAX_DOWN = math.max(PixelBody.MAX_DOWN, pixelBody.bottom)
end

function PixelBody.setBody(p: string, p2)
	PixelBodies[p] = p2
	PixelBody.MAX_UP = math.max(PixelBody.MAX_UP, -p2.top)
	PixelBody.MAX_DOWN = math.max(PixelBody.MAX_DOWN, p2.bottom)
end

local function core(p: number, p2: number, p3)
	local v = p + p3.top + p2
	local v2 = p + p3.bottom - p2

	if v2 < v then
		local midpoint = (v + v2) / 2
		return midpoint, midpoint
	end

	return v, v2
end

function PixelBody.touches(p: number, p2: number, p3: number, p4: string, p5: number, value: number, p6: number, p7: number): boolean
	local pixelBody = PixelBodies[p4]
	local v = p5 - p
	local v2

	if pixelBody then
		local v3 = p2 + pixelBody.top + p3
		local v4 = p2 + pixelBody.bottom - p3

		if v4 < v3 then
			v3 = (v3 + v4) / 2
			v4 = v3
		end

		v2 = value - math.clamp(value, v3, v4)
	else
		v2 = value + p6 - p2
	end

	local v3 = p3 + p7
	return v * v + v2 * v2 <= v3 * v3
end

local function nearestOnSegment(p: number, p2: number, p3: number, value: number, p4: number, p5: number, p6: number) -- 2 equivalent calls inferred from this helper
	local v = math.clamp(((p - p3) * p4 + (p2 - value) * p5) / p6, 0, 1)
	local v2 = p - (p3 + p4 * v)
	local v3 = p2 - (value + p5 * v)
	return v, v2 * v2 + v3 * v3
end

function PixelBody.segment(p: number, p2: number, p3: number, p4: string, p5: number, value: number, p6: number, value2: number, p7: number, p8: number, flag: boolean)
	local pixelBody = PixelBodies[p4]

	if not pixelBody then
		return pointBlank(p, p2, p3, p5, value + p7, p6, value2 + p7, p8)
	end

	local v = p6 - p5
	local v2 = value2 - value
	local v3 = v * v + v2 * v2

	if v3 < 1e-6 then
		return nil
	end

	local v4 = p2 + pixelBody.top + p3
	local v5 = p2 + pixelBody.bottom - p3

	if v5 < v4 then
		v4 = (v4 + v5) / 2
		v5 = v4
	end

	if flag and (p - p5) * v + ((v4 + v5) / 2 - value) * v2 <= 0 then
		return nil
	end

	if math.abs(v) > 1e-6 then
		local v6 = (p - p5) / v

		if v6 >= 0 and v6 <= 1 then
			local v7 = value + v2 * v6

			if v4 <= v7 and v7 <= v5 then
				return v6
			end
		end
	end

	local v6 = p3 + p8
	local v7 = nil
	local v8 = v6 * v6
	local function consider(p9: number, p10: number) -- 4 equivalent calls inferred from this helper
		if p10 <= v8 then
			v7 = p9
			v8 = p10
		end
	end
	local v9 = value - math.clamp(value, v4, v5)
	consider(0, (p5 - p) ^ 2 + v9 * v9) -- inferred equivalent call
	local v10 = value2 - math.clamp(value2, v4, v5)
	consider(1, (p6 - p) ^ 2 + v10 * v10) -- inferred equivalent call
	local v11, v12 = nearestOnSegment(p, v4, p5, value, v, v2, v3) -- inferred equivalent call
	consider(v11, v12) -- inferred equivalent call
	local v13, v14 = nearestOnSegment(p, v5, p5, value, v, v2, v3) -- inferred equivalent call
	consider(v13, v14) -- inferred equivalent call
	return v7
end

return PixelBody