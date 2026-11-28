local RunService = game:GetService("RunService")

local Invite = {
	enabled = true,
	qualifyWave = 3,
	money = 2000,
	moneyFriends = 5,
	perDay = 2,
	togetherCostume = "fx_buddy_sparks",
	costumeNames = { fx_buddy_sparks = "Buddy Sparks" },
	xpBonus = 0.25,
	xpDays = 3,
	storeName = "Referrals_v1",
	pendingMax = 20,
	places = { Result = true, Camp = true, Party = true }
}

function Invite.on()
	if Invite.enabled == true then
		return true
	elseif Invite.enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

return Invite