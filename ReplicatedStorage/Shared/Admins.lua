local RunService = game:GetService("RunService")

local Admins = {}

Admins.userIds = {
	[4115467648] = true,
	[3895689118] = true,
	[1246539285] = true,
	[11388493983] = true,
	[1483559310] = true
}

function Admins.canCheat(p)
	return RunService:IsStudio() or Admins.userIds[p.UserId] == true
end

Admins.freshStart = false

function Admins.isFresh(p)
	return Admins.freshStart and Admins.canCheat(p)
end

return Admins