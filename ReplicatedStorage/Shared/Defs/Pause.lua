local RunService = game:GetService("RunService")

local Pause = {}
Pause.enabled = true
Pause.gap = 5
Pause.countdown = 3
Pause.away = 1050
Pause.awaySlack = 3
Pause.requestGap = 0.3
Pause.cardMax = { wave = 100000, money = 100000000, xp = 100000 }

function Pause.limit()
	if RunService:IsStudio() then
		local afkMoveSeconds = workspace:GetAttribute("AfkMoveSeconds")

		if typeof(afkMoveSeconds) == "number" and afkMoveSeconds > 0 then
			return afkMoveSeconds
		end
	end

	return Pause.away
end

local function whole(value, p: number, p2: number) -- 4 equivalent calls inferred from this helper
	if typeof(value) == "number" and value == value and not (value < p or p2 < value) then
		return (math.floor(value))
	end

	return nil
end

function Pause.cleanCard(data)
	if typeof(data) ~= "table" then
		return {}
	end

	local cardMax = Pause.cardMax
	local wave = whole(data.wave, 1, cardMax.wave) -- inferred equivalent call
	local money = whole(data.money or 0, 0, cardMax.money) -- inferred equivalent call
	local season = whole(data.season or 0, 0, cardMax.xp) -- inferred equivalent call
	local mastery = whole(data.mastery or 0, 0, cardMax.xp) -- inferred equivalent call

	if wave and money and season and mastery then
		return {
			wave = wave,
			hard = data.hard == true or nil,
			money = money,
			season = season,
			mastery = mastery
		}
	end

	return {}
end

return Pause