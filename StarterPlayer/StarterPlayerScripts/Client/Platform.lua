local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Platform = {}

Platform.PS_SAFE = {
	shapeBake = true,
	poolStash = true,
	fixedMedium = true,
	characterBake = true,
	juice = true,
	haptics = true
}

local v = { PlayStation = true, Xbox = true }
local v2 = nil

local function devPlatform() -- 1 equivalent call inferred from this helper
	if not RunService:IsStudio() then
		return nil
	end

	local devPlatform2 = Workspace:GetAttribute("DevPlatform")

	if typeof(devPlatform2) == "string" and v[devPlatform2] then
		return devPlatform2
	end

	return nil
end

local function crossButton(): boolean
	local success, stringForKeyCode = pcall(
		UserInputService.GetStringForKeyCode,
		UserInputService,
		Enum.KeyCode.ButtonA
	)

	if success and stringForKeyCode == "ButtonCross" then
		return true
	end

	local success2, imageForKeyCode = pcall(UserInputService.GetImageForKeyCode, UserInputService, Enum.KeyCode.ButtonA)

	if not success2 or imageForKeyCode == nil then
		return false
	end

	local v3 = string.lower((tostring(imageForKeyCode)))
	return string.find(v3, "playstation", 1, true) ~= nil or string.find(v3, "cross", 1, true) ~= nil
end

function Platform.console()
	local devPlatform2 = devPlatform() -- inferred equivalent call

	if devPlatform2 then
		return devPlatform2
	end

	if v2 then
		return v2
	end

	local success, result = pcall(GuiService.IsTenFootInterface, GuiService)

	if not (success and result) then
		return nil
	end

	if crossButton() then
		v2 = "PlayStation"
		return v2
	end

	local success2, connectedGamepads = pcall(UserInputService.GetConnectedGamepads, UserInputService)

	if success2 and #connectedGamepads > 0 then
		v2 = "Xbox"
	end

	return "Xbox"
end

function Platform.isPlayStation(): boolean
	return Platform.console() == "PlayStation"
end

function Platform.psSafe(p: string)
	return Platform.PS_SAFE[p] == true and Platform.isPlayStation()
end

return Platform