local RunService = game:GetService("RunService")

local Classes = require(script.Parent.Classes)

local Missions = {}

function Missions.on(p)
	local enabled = p and p.enabled

	if enabled == nil then
		return true
	end

	if enabled == true then
		return true
	elseif enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

function Missions.isMission(p): boolean
	return p ~= nil and typeof(p.unlock) == "table"
end

local function number(value) -- 3 equivalent calls inferred from this helper
	if typeof(value) == "number" and value == value then
		return value
	end

	return 0
end

function Missions.progress(data, p)
	local unlock = p.unlock
	local kills2 = number(data.totalKills) -- inferred equivalent call
	local wave2 = number(data.bestWave) -- inferred equivalent call
	local hard = number(data.bestWaveHard) -- inferred equivalent call
	local kills = unlock.kills or 0
	local wave = unlock.wave or 0
	local hardWave = unlock.hardWave
	local killsDone = kills <= kills2
	local waveDone

	if wave <= wave2 then
		waveDone = true
	elseif hardWave == nil then
		waveDone = false
	else
		waveDone = hardWave <= hard
	end

	return {
		kills = kills2,
		killsNeed = kills,
		wave = wave2,
		waveNeed = wave,
		hard = hard,
		hardNeed = hardWave,
		killsDone = killsDone,
		waveDone = waveDone,
		done = killsDone and waveDone
	}
end

function Missions.met(p, p2: string)
	local class = Classes[p2]
	return Missions.isMission(class) and Missions.progress(p, class).done
end

local withCommas = require(script.Parent.Parent.Util.withCommas)

function Missions.lines(p, p2)
	local progress = Missions.progress(p, p2)
	local formatted = `Zombies {withCommas((math.min(progress.kills, progress.killsNeed)))} / {withCommas(progress.killsNeed)}`
	local v = `Best wave {math.min(progress.wave, progress.waveNeed)} / {progress.waveNeed}`

	if progress.hardNeed then
		v ..= ` · or Hard {math.min(progress.hard, progress.hardNeed)} / {progress.hardNeed}`
	end

	return formatted, v
end

Missions.ids = {}

for k, class in Classes do
	if Missions.isMission(class) then
		table.insert(Missions.ids, k)
	end
end

table.sort(Missions.ids, function(a, b): boolean
	return Classes[a].order < Classes[b].order
end)

return Missions