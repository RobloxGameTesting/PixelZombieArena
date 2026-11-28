local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local isStudio = RunService:IsStudio()

local MapSwitch = {}

local maps = {
	Rooftops = { live = true, attribute = "RoofV2Off", old = require(script.Parent.RoofV1) },
	CargoShip = { live = true, attribute = "ShipV2Off", old = require(script.Parent.ShipV1) },
	Camp = 0
}

local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
maps.Camp = { live = Plaza.camp2Live, attribute = "CampV2Off", old = require(script.Parent.CampV1) }
MapSwitch.maps = maps

function MapSwitch.off(p: string): boolean
	local map = MapSwitch.maps[p]

	if not map then
		return false
	end

	if isStudio then
		return Workspace:GetAttribute(map.attribute) == true
	end

	return not map.live
end

local function useOld(p, k: string, old, flag: boolean)
	local data = p.data
	data.mapV1Saved = data.mapV1Saved or {}
	local v = data.mapV1Saved[k]

	if flag and not v then
		local v2 = {}

		for k2, sprite in old.sprites do
			v2[k2] = data.sprites[k2] or false
			data.sprites[k2] = sprite
		end

		for k2, sheet in old.sheets do
			data.sheets[k2] = sheet
		end

		data.mapV1Saved[k] = v2
	elseif not flag and v then
		for k2, v2 in v do
			data.sprites[k2] = v2 or nil
		end

		data.mapV1Saved[k] = nil
	end
end

function MapSwitch.apply(p)
	for k, map in MapSwitch.maps do
		useOld(p, k, map.old, MapSwitch.off(k))
	end
end

return MapSwitch