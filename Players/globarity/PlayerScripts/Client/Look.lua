local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Looks = require(ReplicatedStorage.Shared.Looks)

local Look = {}

Look.HAIR_COLORS = Looks.HAIR_COLORS
Look.SKIN_TONES = Looks.SKIN_TONES
Look.EYE_COLORS = Looks.EYE_COLORS
Look.hatPalette = Looks.hatPalette

local clone = table.clone(Looks.DEFAULT)
local v = false
local v2 = {}

function Look.get()
	return table.clone(clone)
end

function Look.set(p)
	for k, v3 in p do
		local v4 = clone

		if v3 == false then
			v3 = nil
		end

		v4[k] = v3
	end

	if p.outfit ~= nil and p.top == nil and p.bottom == nil then
		Looks.wear(clone, "outfit", clone.outfit)
	end

	for _, v3 in v2 do
		v3(Look.get())
	end
end

function Look.load(p)
	if typeof(p) == "table" then
		clone = table.clone(p)
		v = true
	end
end

function Look.isLoaded()
	return v
end

function Look.onChanged(callback)
	table.insert(v2, callback)
	return function()
		local index = table.find(v2, callback)

		if index then
			table.remove(v2, index)
		end
	end
end

return Look