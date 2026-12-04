return function(list: string)
	return (math.clamp(2.2 + ((utf8.len(list) or #list) - 65) * 0.026, 2.2, 7))
end