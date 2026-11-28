local RunService = game:GetService("RunService")

local Weekend = {}
Weekend.enabled = true
Weekend.kinds = {
	SeasonXp = { name = "2x Season XP", banner = "2x SEASON XP WEEKEND!", scale = 2 },
	MasteryXp = { name = "2x Mastery XP", banner = "2x MASTERY XP WEEKEND!", scale = 2 },
	RaidMedals = { name = "2x Raid Medals", banner = "2x RAID MEDALS WEEKEND!", scale = 2 }
}

local function dayStart(p: number) -- 3 equivalent calls inferred from this helper
	return p * 86400
end

Weekend.FIRST_SATURDAY = 20785
Weekend.ORDER = { "SeasonXp", "MasteryXp", "RaidMedals" }

Weekend.overrides = {
	W20261128 = { title = "Season 2 Final Weekend" },
	W20261219 = { kind = "MasteryXp" },
	W20261226 = { kind = "SeasonXp", title = "Season 3 Final Weekend" }
}

local function idOf(p: number) -- 1 equivalent call inferred from this helper
	local v = os.date("!*t", dayStart(p)) -- inferred equivalent call
	return string.format("W%04d%02d%02d", v.year, v.month, v.day)
end

local function eventOf(p: number)
	if p < 0 then
		return nil
	end

	local v = Weekend.FIRST_SATURDAY + p * 7
	local id = idOf(v) -- inferred equivalent call
	local override = Weekend.overrides[id]

	if override and override.skip then
		return nil
	end

	local kind = override and override.kind or Weekend.ORDER[p % #Weekend.ORDER + 1]

	if Weekend.kinds[kind] then
		return {
			id = id,
			kind = kind,
			from = dayStart(v), -- inferred equivalent call
			to = dayStart(v + 2) + 28800, -- inferred equivalent call
			title = override and override.title
		}
	end

	return nil
end

Weekend.eventOf = eventOf

local function weekOf(p: number) -- 5 equivalent calls inferred from this helper
	return (math.floor(p / 86400) - Weekend.FIRST_SATURDAY) // 7
end

function Weekend.find(value)
	if typeof(value) ~= "string" then
		return nil
	end

	local v, v2, v3 = string.match(value, "^W(%d%d%d%d)(%d%d)(%d%d)$")

	if not v then
		return nil
	end

	local success, result = pcall(os.time, {
		year = tonumber(v),
		month = tonumber(v2),
		day = tonumber(v3),
		hour = 12
	})

	if not success or typeof(result) ~= "number" then
		return nil
	end

	local v4 = weekOf(result) -- inferred equivalent call

	for i = v4 - 1, v4 + 1 do
		local v5 = eventOf(i)

		if v5 and v5.id == value then
			return v5
		end
	end

	return nil
end

function Weekend.on()
	local enabled = Weekend.enabled

	if enabled == "studio" then
		return RunService:IsStudio()
	end

	return enabled == true
end

local function studioShift() -- 6 equivalent calls inferred from this helper
	if not RunService:IsStudio() then
		return 0
	end

	local questTimeShift = workspace:GetAttribute("QuestTimeShift")

	if typeof(questTimeShift) == "number" and questTimeShift == questTimeShift then
		return (math.floor(questTimeShift * 86400))
	end

	return 0
end

local function clock(p: number?) -- 5 equivalent calls inferred from this helper
	if p then
		return p
	end

	if RunService:IsServer() then
		return (os.time())
	end

	return (math.floor((workspace:GetServerTimeNow())))
end

function Weekend.active(p: number?)
	if not Weekend.on() then
		return nil
	end

	p = clock(p) -- inferred equivalent call
	local v = p + studioShift() -- inferred equivalent call

	local v2 = eventOf(weekOf(v)) -- inferred equivalent call

	if not (v2 and v2.from <= v and v < v2.to) then
		return nil
	end

	local kind = Weekend.kinds[v2.kind]
	return {
		id = v2.id,
		kind = v2.kind,
		name = kind.name,
		banner = kind.banner,
		title = v2.title,
		scale = kind.scale,
		from = v2.from - studioShift(), -- inferred equivalent call
		to = v2.to - studioShift() -- inferred equivalent call
	}
end

function Weekend.scale(p: string, p2: number?)
	local active = Weekend.active(p2)
	return if active and active.kind == p then active.scale else 1
end

function Weekend.next(p: number?)
	if not Weekend.on() then
		return nil
	end

	p = clock(p) -- inferred equivalent call
	local v = p + studioShift() -- inferred equivalent call

	local v2 = math.max(0, weekOf(v)) -- inferred equivalent call

	for i = v2, v2 + 60 do
		local v3 = eventOf(i)

		if v3 and v < v3.from then
			return v3
		end
	end

	return nil
end

Weekend.PREVIEW = 86400

local function row(data, p: number, p2: number)
	local kind = Weekend.kinds[data.kind]

	if kind then
		return {
			id = data.id,
			kind = data.kind,
			name = kind.name,
			banner = kind.banner,
			title = data.title,
			scale = kind.scale,
			from = data.from - p2,
			to = data.to - p2,
			previewFrom = data.from - Weekend.PREVIEW - p2,
			active = data.from <= p and p < data.to or nil
		}
	end

	return nil
end

function Weekend.schedule(p: number?, value: number?)
	local result = {}

	if not Weekend.on() then
		return result
	end

	local v = studioShift() -- inferred equivalent call
	p = clock(p) -- inferred equivalent call
	local v2 = p + v

	local v3 = math.max(0, weekOf(v2)) -- inferred equivalent call

	for i = v3, v3 + (value or 4) + 60 do
		local v4 = eventOf(i)

		if not (v4 and v2 < v4.to) then
			continue
		end

		local v5 = row(v4, v2, v)

		if not v5 then
			continue
		end

		table.insert(result, v5)

		if (value or 4) <= #result then
			break
		end
	end

	return result
end

function Weekend.notice(p: number?)
	local v = Weekend.schedule(p, 1)[1]

	if not v then
		return nil
	end

	p = clock(p) -- inferred equivalent call
	return if v.previewFrom <= p and p < v.to then v else nil
end

function Weekend.view(p: number?)
	if not Weekend.on() then
		return nil
	end

	local v = studioShift() -- inferred equivalent call
	local v2 = clock(p) + v -- inferred equivalent call

	local v3 = eventOf(weekOf(v2)) -- inferred equivalent call
	local now

	if v3 and v3.from <= v2 and v2 < v3.to then
		now = row(v3, v2, v)
	end

	local nextNode = Weekend.next(p)
	local nextNode2

	if nextNode then
		nextNode2 = row(nextNode, v2, v)
	end

	return { now = now, next = nextNode2, schedule = Weekend.schedule(p) }
end

return Weekend