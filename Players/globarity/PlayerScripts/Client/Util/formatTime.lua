return function(p: number)
	local v = math.floor(p)
	return string.format("%02d:%02d", v // 60, v % 60)
end