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

local function expected(): boolean
	if RunService:IsStudio() then
		return workspace:GetAttribute("PixelPreview") ~= false
	end

	local config = PixelSwitch.config
	return typeof(config) == "table" and config.mode == "on"
end

function PixelArt.enabled(): boolean
	local v5 = Players.LocalPlayer:GetAttribute("PixelArt")

	if v5 == nil and v4 then
		if RunService:IsStudio() then
			v5 = workspace:GetAttribute("PixelPreview") ~= false
		else
			local config = PixelSwitch.config

			if typeof(config) == "table" then
				v5 = config.mode == "on"
			else
				v5 = false
			end
		end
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

local object = setmetatable({}, { __mode = "k" })
local flag = false
local function watchEditable(result, vector2: Vector2)
	local v5 = debug.info(3, "s") or "?"
	object[result] = {
		by = string.match(v5, "([%w_]+)$") or v5,
		bytes = vector2.X * vector2.Y * 4
	}

	if flag then
		return
	end

	flag = true
	local script = script
	task.spawn(function()
		while true do
			task.wait(1)
			local count = 0
			local total = 0
			local v6 = {}

			for k, v7 in object do
				local v8 = k

				if not pcall(function()
					return v8.Size
				end) then
					continue
				end

				count += 1
				total += v7.bytes
				local v9 = v6[v7.by] or { 0, 0 }
				v9[1] += 1
				v9[2] += v7.bytes
				v6[v7.by] = v9
			end

			local v7 = {}

			for k, v8 in v6 do
				table.insert(v7, { k, v8[1], v8[2] })
			end

			table.sort(v7, function(a, b): boolean
				return a[3] > b[3]
			end)

			local v8 = {}

			for _, v9 in v7 do
				table.insert(v8, string.format("%s:%d/%.1f", v9[1], v9[2], v9[3] / 1048576))
			end

			script:SetAttribute("EditableLive", count)
			script:SetAttribute("EditableMb", math.round(total / 1048576 * 10) / 10)
			script:SetAttribute("EditableBy", table.concat(v8, " "))
		end
	end)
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

	if RunService:IsStudio() then
		watchEditable(result, size)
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

function PixelArt.reportFailure(p: string, value: string?, flag2: boolean, p2: string?)
	if flag2 then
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
	warn(`[Pixel] {v6} ({v5}: {value or "?"}), {flag2 and "using old art" or "drawing tiles and parts one by one"}`)

	local v7 = reasonOf(value)
	local v8 = count
	task.spawn(function()
		Net.get("Request"):FireServer("PixelUnavailable", p, p2, v7, v8)
	end)
end

return PixelArt