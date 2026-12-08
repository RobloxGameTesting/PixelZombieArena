local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")

local Onboarding = require(ReplicatedStorage.Shared.Defs.Onboarding)

local EventRsvp = {}

local isStudio = RunService:IsStudio()

local set = {}

local function fakeMode() -- 4 equivalent calls inferred from this helper
	if not isStudio then
		return nil
	end

	local eventRsvpFake = workspace:GetAttribute("EventRsvpFake")

	if typeof(eventRsvpFake) == "string" then
		return eventRsvpFake
	end

	return nil
end

local function upcoming()
	local eventRsvpFake = fakeMode() -- inferred equivalent call

	if eventRsvpFake == "Error" then
		error("fake event list error")
	else
		if eventRsvpFake == "Empty" then
			return {}
		end

		if eventRsvpFake then
			return {
				{
					Id = workspace:GetAttribute("EventRsvpFakeId") or "9000000000000000001",
					HasStarted = eventRsvpFake == "Started",
					HasEnded = false
				}
			}
		end
	end

	return SocialService:GetUpcomingExperienceEventsAsync()
end

local function statusOf(p: string)
	local eventRsvpFake = fakeMode() -- inferred equivalent call

	if eventRsvpFake == "StatusError" then
		error("fake status error")
	else
		if eventRsvpFake == "Going" then
			return Enum.RsvpStatus.Going
		end

		if eventRsvpFake then
			return Enum.RsvpStatus.None
		end
	end

	return SocialService:GetEventRsvpStatusAsync(p)
end

local function promptFor(p: string)
	if not fakeMode() then -- inferred equivalent call
		return SocialService:PromptRsvpToEventAsync(p)
	end

	workspace:SetAttribute("EventRsvpFakeCalls", (workspace:GetAttribute("EventRsvpFakeCalls") or 0) + 1)
	local eventRsvpFakeResult = workspace:GetAttribute("EventRsvpFakeResult")

	if eventRsvpFakeResult == "Error" then
		error("fake prompt error")
	end

	task.wait(1.2)

	if eventRsvpFakeResult == "Going" then
		return Enum.RsvpStatus.Going
	elseif eventRsvpFakeResult == "NotGoing" then
		return Enum.RsvpStatus.NotGoing
	end

	return Enum.RsvpStatus.None
end

local function askable(data): boolean -- 2 equivalent calls inferred from this helper
	if typeof(data) ~= "table" or not Onboarding.isEventId(data.Id) or data.HasStarted or data.HasEnded then
		return false
	end

	local status = data.Status

	if typeof(status) == "EnumItem" then
		return status.Name == "Active"
	end

	return typeof(status) ~= "string" or status == "Active"
end

function EventRsvp.open()
	local eventRsvp = Onboarding.eventRsvp
	local v = eventRsvp.enabled

	if v then
		v = true

		if fakeMode() == nil then -- inferred equivalent call
			return workspace:GetServerTimeNow() >= eventRsvp.from
		end
	end

	return v
end

function EventRsvp.find(p, callback)
	local success, result = pcall(upcoming)

	if not success or typeof(result) ~= "table" then
		return nil
	end

	for _, v in result do
		local id = askable(v) and v.Id -- inferred equivalent call

		if not id or (p[id] or set[id]) then
			continue
		end

		local success2, result2 = pcall(statusOf, id)

		if success2 and result2 == Enum.RsvpStatus.None then
			return id
		end

		if not success2 then
			continue
		end

		set[id] = true
		callback(id)
	end

	return nil
end

function EventRsvp.current()
	if not EventRsvp.open() then
		return nil, nil
	end

	local success, result = pcall(upcoming)

	if not success or typeof(result) ~= "table" then
		return nil, nil
	end

	for _, v in result do
		local id = askable(v) and v.Id -- inferred equivalent call

		if not id then
			continue
		end

		local success2, result2 = pcall(statusOf, id)

		if success2 then
			if result2 == Enum.RsvpStatus.Going then
				return id, "Going"
			end

			return id, "None"
		end
	end

	return nil, nil
end

function EventRsvp.prompt(p: string, callback): nil | boolean | string
	local v = false
	local v2 = false
	local function markShown() -- 1 equivalent call inferred from this helper
		if not v2 then
			v2 = true
			set[p] = true
			callback()
		end
	end
	task.delay(Onboarding.eventRsvp.shownAfter, function()
		if not (v or v2) then
			v2 = true
			set[p] = true
			callback()
		end
	end)
	local success, result = pcall(promptFor, p)
	v = true

	if not success then
		return nil
	end

	markShown() -- inferred equivalent call
	return result == Enum.RsvpStatus.Going and "Going" or "Closed"
end

return EventRsvp