local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Platform = require(script.Parent.Platform)

local CrashBits = {
	enabled = true,
	fixed = { [0] = true, [1] = false, [2] = true },
	LOOP = 0,
	TIGHT = 1,
	SOFT = 2
}

local isStudio = RunService:IsStudio()

local v = { [0] = false, [1] = false, [2] = false }
local v2 = v
local v3 = -1e999

local function applies() -- 1 equivalent call inferred from this helper
	return Platform.isPlayStation() or UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function digits(value: string) -- 2 equivalent calls inferred from this helper
	local v4, v5, v6 = string.match(value, "([01])([01])([01])$")

	if v4 then
		return {
			[0] = v4 == "1",
			[1] = v5 == "1",
			[2] = v6 == "1"
		}
	end

	return nil
end

function CrashBits.at(p: number)
	local v4 = p // 24
	local v5 = {}

	v5[0] = (p // 1 + v4) % 2 == 1
	v5[1] = (p // 2 + v4) % 2 == 1
	v5[2] = (p // 4 + v4) % 2 == 1

	return v5
end

local function compute()
	if isStudio then
		local crashBitsTest = Workspace:GetAttribute("CrashBitsTest")

		if typeof(crashBitsTest) == "string" then
			return digits(crashBitsTest) or v -- inferred equivalent call
		end
	end

	if not (CrashBits.enabled and applies()) then -- inferred equivalent call
		return v
	end

	local crashBits = ReplicatedStorage:GetAttribute("CrashBits")

	if typeof(crashBits) == "string" then
		if crashBits == "off" then
			return v
		end

		local v4

		if string.sub(crashBits, 1, 3) == "fix" then
			v4 = digits(crashBits) -- inferred equivalent call
		end

		if v4 then
			return v4
		end
	end

	if CrashBits.fixed then
		return CrashBits.fixed
	end

	local v4 = Workspace:GetServerTimeNow() // 3600

	if isStudio then
		local crashBitsHours = Workspace:GetAttribute("CrashBitsHours")

		if typeof(crashBitsHours) == "number" then
			v4 += crashBitsHours
		end
	end

	return CrashBits.at(v4)
end

function CrashBits.on(p: number): boolean
	local now = os.clock()

	if now - v3 >= 1 then
		v3 = now
		local success, result = pcall(compute)
		v2 = success and result or v
	end

	return v2[p] == true
end

return CrashBits