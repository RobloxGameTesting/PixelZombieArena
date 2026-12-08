local Settings = require(script.Parent.Parent.Settings)
local LowEnd = require(script.Parent.Parent.LowEnd)

local OtherFx = {}
OtherFx.__index = OtherFx

function OtherFx.new(slot: number?)
	return (setmetatable({ slot = slot, counts = {} }, OtherFx))
end

function OtherFx:setSlot(slot: number?)
	self.slot = slot
end

function OtherFx:mine(p: number?): boolean
	return p == nil or p == 0 or p == self.slot
end

function OtherFx.off(): boolean
	return Settings.get("teamFx") < 0.5
end

function OtherFx:keep(p: number?, value: string?): boolean
	if self:mine(p) then
		return true
	end

	if OtherFx.off() then
		return false
	end

	if value == "gun" or not LowEnd.low() then
		return true
	end

	local v = value or "gear"
	local v2 = (self.counts[v] or 0) + 1
	self.counts[v] = v2
	return v2 % 10 == 1
end

function OtherFx:share(p: number?, p2: string?): number
	if self:mine(p) then
		return 1
	end

	if OtherFx.off() then
		return 0
	end

	return if p2 == "gun" or not LowEnd.low() then 1 else 0.1
end

function OtherFx:keepId(p: number?, p2: number, p3: string?): boolean
	if self:mine(p) then
		return true
	end

	return not OtherFx.off() and (p3 == "gun" or not LowEnd.low() or p2 % 10 == 0)
end

function OtherFx:extras(p: number?): boolean
	if self:mine(p) then
		return true
	end

	return not (OtherFx.off() or LowEnd.low())
end

OtherFx.LOW_KEEP = 10
return OtherFx