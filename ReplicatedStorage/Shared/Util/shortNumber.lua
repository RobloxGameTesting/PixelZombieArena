local v = {
	"K",
	"M",
	"B",
	"T",
	"Qa",
	"Qi",
	"Sx",
	"Sp",
	"Oc",
	"No",
	"Dc",
	"Ud",
	"Dd",
	"Td",
	"Qad",
	"Qid",
	"Sxd",
	"Spd",
	"Ocd",
	"Nod",
	"Vg"
}

local function trim(value: string)
	if string.find(value, ".", 1, true) then
		local v2 = string.gsub(value, "0+$", "")
		value = string.gsub(v2, "%.$", "")
	end

	return value
end

return function(value: number)
	if typeof(value) ~= "number" or value ~= value then
		return "0"
	end

	local v2 = value < 0 and "-" or ""
	local v3 = math.abs(value)

	if v3 < 1000 then
		return v2 .. tostring((math.floor(v3)))
	end

	if v3 == 1e999 then
		return `{v2}999{v[#v]}+`
	end

	local v4 = math.floor(math.log10(v3) / 3)

	if #v < v4 then
		return `{v2}999{v[#v]}+`
	end

	local v5 = v3 / 10 ^ (v4 * 3)

	if v5 >= 1000 then
		v4 += 1

		if #v < v4 then
			return `{v2}999{v[#v]}+`
		end

		v5 /= 1000
	elseif v5 < 1 then
		v4 -= 1
		v5 *= 1000

		if v4 < 1 then
			return v2 .. tostring((math.floor(v3)))
		end
	end

	local v6

	if v5 < 10 then
		v6 = string.format("%.2f", math.floor(v5 * 100 + 1e-6) / 100)

		if string.find(v6, ".", 1, true) then
			local v7 = string.gsub(v6, "0+$", "")
			v6 = string.gsub(v7, "%.$", "")
		end
	elseif v5 < 100 then
		v6 = string.format("%.1f", math.floor(v5 * 10 + 1e-6) / 10)

		if string.find(v6, ".", 1, true) then
			local v7 = string.gsub(v6, "0+$", "")
			v6 = string.gsub(v7, "%.$", "")
		end
	else
		local v7 = math.floor(v5 + 1e-6)

		if v7 >= 1000 then
			if #v <= v4 then
				return `{v2}999{v[#v]}+`
			end

			v4 += 1
			v7 = 1
		end

		v6 = tostring(v7)
	end

	return v2 .. v6 .. v[v4]
end