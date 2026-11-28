local TeleportService = game:GetService("TeleportService")

local v = nil
local PendingMenu = {}

function PendingMenu.set(p: string, p2: string?)
	if p2 then
		p = `{p}:{p2}`
	end

	v = p
	pcall(function()
		TeleportService:SetTeleportSetting("PendingMenu", v)
	end)
end

function PendingMenu.take()
	local v2 = v

	if not v2 then
		pcall(function()
			local teleportSetting = TeleportService:GetTeleportSetting("PendingMenu")

			if typeof(teleportSetting) ~= "string" or teleportSetting == "" then
				teleportSetting = nil
			end

			v2 = teleportSetting
		end)
	end

	v = nil
	pcall(function()
		TeleportService:SetTeleportSetting("PendingMenu", "")
	end)

	if not v2 then
		return nil, nil
	end

	local v3, v4 = string.match(v2, "^([^:]+):?(.*)$")

	if v4 == "" then
		v4 = nil
	end

	return v3, v4
end

return PendingMenu