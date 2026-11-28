local RunService = game:GetService("RunService")

local Daily = require(script.Parent.Daily)
local Maps = require(script.Parent.Maps)

local TodayMap = {}
TodayMap.enabled = true
TodayMap.bonus = 0.2

function TodayMap.on()
	if TodayMap.enabled == true then
		return true
	elseif TodayMap.enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

local function playable()
	local maps = {}

	for _, map in Maps do
		if not map.hidden then
			table.insert(maps, map)
		end
	end

	return maps
end

function TodayMap.of(p: number)
	if not TodayMap.on() then
		return nil
	end

	local v = playable()

	if #v == 0 then
		return nil
	end

	return v[p % #v + 1].id
end

function TodayMap.current()
	return TodayMap.of(Daily.today())
end

function TodayMap.isToday(p): boolean
	local current = TodayMap.current()
	return current ~= nil and p == current
end

return TodayMap