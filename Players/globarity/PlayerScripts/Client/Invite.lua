local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Invite = require(ReplicatedStorage.Shared.Defs.Invite)
local Net = require(ReplicatedStorage.Shared.Net)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)

local v = nil
local v2 = false
local v3 = {}
local v4 = nil

local function ask() -- 1 equivalent call inferred from this helper
	if v2 or v ~= nil then
		return
	end

	v2 = true
	task.spawn(function()
		local success, result = pcall(SocialService.CanSendGameInviteAsync, SocialService, Players.LocalPlayer)
		v = success and result == true
		v2 = false
		local v5 = v3
		v3 = {}

		for _, callback in v5 do
			task.spawn(callback, v)
		end
	end)
end

local Invite2 = {
	available = function(callback)
		if not Invite.on() then
			return false
		end

		if v ~= nil then
			return v
		end

		if callback then
			table.insert(v3, callback)
		end

		ask() -- inferred equivalent call
		return false
	end,
	prompt = function(where: string)
		if not (Invite.on() and Invite.places[where]) then
			return
		end

		v4 = where
		Net.get("Request"):FireServer("InviteLog", { step = "Prompt", where = where })
		local experienceInviteOptions = Instance.new("ExperienceInviteOptions")

		experienceInviteOptions.PromptMessage = `Invite a friend! You both get {withCommas(Invite.money)} Money, plus Buddy Sparks if you play together.`
		local success, result = pcall(
			SocialService.PromptGameInvite,
			SocialService,
			Players.LocalPlayer,
			experienceInviteOptions
		)

		if not success then
			warn(`[Invite] prompt failed: {result}`)
			v4 = nil
		end
	end
}

SocialService.GameInvitePromptClosed:Connect(function(p, list)
	if p ~= Players.LocalPlayer or not v4 then
		return
	end

	local where = v4
	v4 = nil

	if typeof(list) == "table" and #list > 0 then
		Net.get("Request"):FireServer("InviteLog", { step = "Sent", where = where })
	end
end)

return Invite2