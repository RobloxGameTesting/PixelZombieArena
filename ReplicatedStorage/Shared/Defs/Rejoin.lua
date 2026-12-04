local RunService = game:GetService("RunService")

local Rejoin = {}
Rejoin.enabled = "studio"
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