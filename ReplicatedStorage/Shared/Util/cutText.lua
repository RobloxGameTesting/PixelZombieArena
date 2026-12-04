return function(value: string, p: number)
	if #value <= p then
		return value
	end

	local v = string.sub(value, 1, p)

	while #v > 0 and not utf8.len(v) do
		v = string.sub(v, 1, -2)
	end

	return v
end