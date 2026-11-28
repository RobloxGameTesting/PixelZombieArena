local shortNumber = require(script.Parent.shortNumber)

return function(value: number)
	if typeof(value) ~= "number" or value ~= value then
		return "0"
	end

	if math.abs(value) >= 1000000000000000 then
		return shortNumber(value)
	end

	return (value < 0 and "-" or "") .. string.format("%d", (math.floor((math.abs(value))))):reverse():gsub(
		"(%d%d%d)",
		"%1,"
	):reverse():gsub(
		"^,",
		""
	)
end