local RunService = game:GetService("RunService")

local isStudio = RunService:IsStudio()

local ZombieReact = {}
ZombieReact.stageLive = 2
ZombieReact.stageStudio = 2
ZombieReact.weights = { light = 1, medium = 0.75, heavy = 0.5, boss = 0 }

local v = 0
local v2 = -1e999

function ZombieReact.stage()
	local now = os.clock()

	if now - v2 <= 0.25 then
		return v
	end

	v2 = now
	local v3

	if isStudio then
		v3 = workspace:GetAttribute("ReactOff") == true and 0 or ZombieReact.stageStudio
	else
		v3 = ZombieReact.stageLive
	end

	v = v3

	return v
end

function ZombieReact.kindOf(p)
	local react = p.react

	if react then
		return react
	end

	return if p.boss then "boss" else "light"
end

function ZombieReact.weightOf(p)
	if ZombieReact.stage() <= 0 then
		return 1
	end

	return ZombieReact.weights[ZombieReact.kindOf(p)] or 1
end

return ZombieReact