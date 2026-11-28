local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)
local PixelSwitch = require(ReplicatedStorage.Shared.Defs.PixelSwitch)

local PixelArt = {}

PixelArt.MAPS = PixelSwitch.maps

local v = false
local v2 = false
local v3 = false
local set = {}
local v4 = false

local function expected(): boolean -- 1 equivalent call inferred from this helper
	if RunService:IsStudio() then
		return workspace:GetAttribute("PixelPreview") ~= false
	end

	local config = PixelSwitch.config
	return typeof(config) == "table" and config.mode == "on"
end

function PixelArt.enabled(): boolean
	local v5 = Players.LocalPlayer:GetAttribute("PixelArt")

	if v5 == nil and v4 then
		v5 = expected() -- inferred equivalent call
	end

	if v or v5 ~= true then
		return false
	end

	if v2 or v3 then
		return not v
	end

	v3 = true
	local success, result = pcall(function()
		local Sprites = require(script.Parent.Pixel.Sprites)
		Sprites.shared()
	end)
	v3 = false
	v2 = true

	if not success then
		PixelArt.reportFailure("Load", tostring(result), true)
	end

	return not v
end

function PixelArt.expecting(callback)
	v4 = true
	local success, result = pcall(callback)
	v4 = false

	if not success then
		error(result, 0)
	end
end

function PixelArt.forMap(p: string?)
	local v5 = PixelArt.enabled()

	if v5 then
		if p == nil then
			return false
		end

		return PixelArt.MAPS[p] == true
	end

	return v5
end

function PixelArt.newEditable(size: Vector2, p: string)
	if RunService:IsStudio() then
		local pixelEditableFail = workspace:GetAttribute("PixelEditableFail")

		if pixelEditableFail == true or pixelEditableFail == p then
			return nil, "simulated by the PixelEditableFail attribute"
		end
	end

	local success, result = pcall(AssetService.CreateEditableImage, AssetService, { Size = size })

	if not success then
		return nil, (tostring(result))
	end

	if result == nil then
		return nil, "CreateEditableImage returned nil"
	end

	return result, nil
end

local count = 0
function PixelArt.noteMatch()
	count += 1
end

local function reasonOf(value: string?): string
	local v5 = string.lower(value or "")

	if string.find(v5, "simulated", 1, true) then
		return "Sim"
	end

	if string.find(v5, "returned nil", 1, true) then
		return "Nil"
	end

	if string.find(v5, "budget", 1, true) or string.find(v5, "memory", 1, true) then
		return "Budget"
	end

	if
		string.find(v5, "permission", 1, true)
		or string.find(v5, "not allowed", 1, true)
		or string.find(v5, "authoriz", 1, true)
		or string.find(v5, "enable", 1, true)
	then
		return "Denied"
	end

	if
		string.find(v5, "http", 1, true)
		or string.find(v5, "fetch", 1, true)
		or string.find(v5, "timeout", 1, true)
		or string.find(v5, "failed to load", 1, true)
	then
		return "Fetch"
	end

	return "Other"
end

function PixelArt.reportFailure(p: string, value: string?, flag: boolean, p2: string?)
	if flag then
		v = true
	end

	local v5

	if p2 then
		v5 = `{p}:{p2}`
	else
		v5 = p
	end

	if set[v5] then
		return
	end

	set[v5] = true
	local v6 = p == "Load" and "Pixel art failed to load" or "EditableImage unavailable"
	warn(`[Pixel] {v6} ({v5}: {value or "?"}), {flag and "using old art" or "drawing tiles and parts one by one"}`)

	local v7 = reasonOf(value)
	local v8 = count
	task.spawn(function()
		Net.get("Request"):FireServer("PixelUnavailable", p, p2, v7, v8)
	end)
end

return PixelArt