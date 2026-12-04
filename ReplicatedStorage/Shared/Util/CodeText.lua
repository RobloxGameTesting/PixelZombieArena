local CodeText = {}
CodeText.MAX_LENGTH = 24

function CodeText.normalize(value)
	if typeof(value) ~= "string" or #value > 200 then
		return nil
	end

	local v = {}

	if not pcall(function()
		for _, v2 in utf8.codes(value) do
			if v2 >= 65281 and v2 <= 65374 then
				v2 -= 65248
			end

			if not (v2 < 128) then
				continue
			end

			local v3 = string.char(v2)

			if string.match(v3, "%w") then
				table.insert(v, v3)
			end
		end
	end) then
		table.clear(v)

		for k in string.gmatch(value, "%w") do
			table.insert(v, k)
		end
	end

	local joined = string.upper(table.concat(v))

	if joined == "" or #joined > CodeText.MAX_LENGTH then
		return nil
	end

	return joined
end

function CodeText.distance(value: string, value2: string, value3: number?)
	local v = value3 or 1e999

	if v < math.abs(#value - #value2) then
		return v + 1
	end

	local v2 = {}

	for i = 0, #value2 do
		v2[i] = i
	end

	for i = 1, #value do
		local v3 = string.byte(value, i)
		local v4 = i
		local v5 = { [0] = i }

		for j = 1, #value2 do
			local v6 = v3 == string.byte(value2, j) and 0 or 1
			local v7 = math.min(v2[j] + 1, v5[j - 1] + 1, v2[j - 1] + v6)
			v5[j] = v7

			if v7 < v4 then
				v4 = v7
			end
		end

		if v < v4 then
			return v + 1
		end

		v2 = v5
	end

	return v2[#value2]
end

function CodeText.near(p: string?, items, value: number?): boolean
	if not p then
		return false
	end

	local v = value or 2

	for _, item in items do
		if CodeText.distance(p, item, v) <= v then
			return true
		end
	end

	return false
end

return CodeText