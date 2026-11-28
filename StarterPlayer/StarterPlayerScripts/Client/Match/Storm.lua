local Create = require(script.Parent.Parent.UI.Create)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Sounds = require(script.Parent.Parent.Sounds)

local v = { 0.25, 0.8 }

local Storm = {}
Storm.__index = Storm

function Storm.new(matchView, night, p)
	local object = setmetatable({}, Storm)
	object.matchView = matchView
	object.night = night
	local lightning = p.lightning or {}
	object.every = lightning.every or { 6, 11 }
	object.coverShare = lightning.cover or 0.55
	object.flashPeak = lightning.flash or 0.18
	object.boltY = lightning.boltY or -480
	object.baseTransparency = night.settings.transparency
	object.flash = Create("Frame", {
		Name = "StormFlash",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromOffset(16000, 16000),
		BackgroundColor3 = Color3.fromRGB(200, 220, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = matchView.view.layers.Effects
	})

	object.time = 0
	object.nextAt = 3 + math.random() * 3
	object.startAt = nil
	object.thunderAt = nil
	object.shown = 0
	return object
end

local function brightness(p: number) -- 1 equivalent call inferred from this helper
	if p < 0.05 then
		return p / 0.05
	end

	if p < 0.13 then
		return 1
	end

	if p < 0.68 then
		return 1 - (p - 0.05 - 0.08) / 0.55
	end

	return 0
end

function Storm:strike()
	self.startAt = self.time
	self.thunderAt = self.time + v[1] + math.random() * (v[2] - v[1])
	local pixel = self.matchView.pixel

	if pixel and pixel.fx and not LowEnd.low() then
		local v2 = (self.matchView.focusX or 0) + (math.random() * 2 - 1) * 320
		pixel.fx:play("fx_bolt_sky", v2, self.boltY, { z = 1 })
	end
end

function Storm:update(p: number)
	self.time += p

	if self.time >= self.nextAt then
		self.nextAt = self.time + self.every[1] + math.random() * (self.every[2] - self.every[1])
		self:strike()
	end

	if self.thunderAt and self.time >= self.thunderAt then
		self.thunderAt = nil
		Sounds.play("ThunderStrike", 0.55, 0.5 + math.random() * 0.12)
	end

	local startAt = self.startAt

	if not startAt then
		return
	end

	local v2 = self.time - startAt
	local v3 = brightness(v2) -- inferred equivalent call

	if v2 >= 0.68 then
		self.startAt = nil
		v3 = 0
	end

	local baseTransparency = self.baseTransparency
	self.night.cover.BackgroundTransparency = baseTransparency + (1 - baseTransparency) * self.coverShare * v3
	local v4 = LowEnd.low() and 0 or self.flashPeak
	self.flash.BackgroundTransparency = 1 - v4 * v3
end

function Storm.destroy(p)
	p.flash:Destroy()
end

return Storm