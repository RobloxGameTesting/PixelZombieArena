local RunService = game:GetService("RunService")

local Rejoin = {}
Rejoin.enabled = true
Rejoin.seatTime = 300
Rejoin.arriveGrace = 45
Rejoin.perMatch = 2
Rejoin.breaks = { "2026-12-04T04:13:13Z", "2026-12-05T12:11:14Z" }

function Rejoin.gen()
	return #Rejoin.breaks
end

function Rejoin.breaksBetween(p: string, p2: string): boolean
	if p2 <= p then
		return false
	end

	for _, v in Rejoin.breaks do
		if p < v and v <= p2 then
			return true
		end
	end

	return false
end

Rejoin.probeTtl = 600

function Rejoin.on(flag: boolean?): boolean
	local enabled = Rejoin.enabled

	if enabled == true then
		return true
	end

	if RunService:IsStudio() then
		return enabled == "studio" or enabled == "admins"
	end

	return enabled == "admins" and flag == true
end

return Rejoin