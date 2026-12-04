local CampEvent = {}

CampEvent.list = {
	{
		id = "Xmas2026",
		title = "Christmas Gift Tower",
		endTitle = "Gift Tower",
		endLine = "The Gift Tower is closed. See you next event!",
		sign = "GIFT TOWER",
		skin = "xmas",
		opensAt = 1796342400,
		endsAt = 1798761600,
		released = true
	}
}
CampEvent.soonSign = "COMING SOON"
CampEvent.idleSign = "EVENTS"

local function studioOpen() -- 1 equivalent call inferred from this helper
	local RunService = game:GetService("RunService")
	return RunService:IsStudio() and workspace:GetAttribute("HolidayOpen") == true
end

CampEvent.studioOpen = studioOpen

local function studioShift()
	local RunService = game:GetService("RunService")

	if not RunService:IsStudio() then
		return 0
	end

	local questTimeShift = workspace:GetAttribute("QuestTimeShift")

	if typeof(questTimeShift) == "number" and questTimeShift == questTimeShift then
		return (math.floor(questTimeShift * 86400))
	end

	return 0
end

CampEvent.studioShift = studioShift

function CampEvent.state(p: number)
	local v = p + studioShift()
	local v2 = studioOpen() -- inferred equivalent call
	local v3 = nil

	for _, item in CampEvent.list do
		if not (v < item.endsAt) then
			continue
		end

		if item.released and item.opensAt <= v or v2 then
			return "live", item
		end

		if not v3 or item.opensAt < v3.opensAt then
			v3 = item
		end
	end

	if v3 then
		return "soon", v3
	end

	return nil, nil
end

function CampEvent.lastEnded(p: number)
	local v = p + studioShift()
	local v2 = nil

	for _, item in CampEvent.list do
		if item.released and item.endsAt <= v and (not v2 or item.endsAt > v2.endsAt) then
			v2 = item
		end
	end

	return v2
end

function CampEvent.skinOf(p: number)
	local state, v = CampEvent.state(p)

	if state == "live" then
		return v.skin
	elseif state == "soon" then
		return "soon"
	end

	return nil
end

function CampEvent.signOf(p: number)
	local state, v = CampEvent.state(p)

	if state == "live" then
		return v.sign
	elseif state == "soon" then
		return CampEvent.soonSign
	end

	return CampEvent.idleSign
end

function CampEvent.leftText(p: number)
	if p <= 0 then
		return nil
	end

	local v = p // 86400
	local v2 = p % 86400 // 3600
	local v3 = p % 3600 // 60

	if v > 0 then
		return `{v}d {v2}h`
	end

	if v2 > 0 then
		return `{v2}h {v3}m`
	end

	return `{v3}m {math.floor(p % 60)}s`
end

return CampEvent