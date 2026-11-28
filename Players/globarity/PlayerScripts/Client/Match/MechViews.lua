local Create = require(script.Parent.Parent.UI.Create)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local Sounds = require(script.Parent.Parent.Sounds)

local color = Color3.fromRGB(255, 60, 50)

local color2 = Color3.fromRGB(255, 70, 60)

local color3 = Color3.fromRGB(92, 98, 114)
local color4 = Color3.fromRGB(240, 196, 40)

local color5 = Color3.fromRGB(255, 220, 120)

local v = {
	SentryBot = { share = 0.72, size = 10 },
	PatrolDrone = { share = 0.62, size = 9 }
}
local color6 = Color3.fromRGB(255, 60, 50)

local MechViews = {}
MechViews.__index = MechViews

local function bar(parent, color7: Color3, p: number, zIndex: number)
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(0, p),
		BackgroundColor3 = color7,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})
end

local function placeLine(p, p2: number, p3: number, p4: number, len: number) -- 2 equivalent calls inferred from this helper
	p.Position = UDim2.fromScale(p2 + math.cos(p4) * len / 2, p3 + math.sin(p4) * len / 2)
end

function MechViews.new(matchView)
	local object = setmetatable({}, MechViews)
	object.matchView = matchView
	local layers = matchView.view.layers
	object.front = layers.Effects
	object.back = layers.Structures
	object.aims = {}
	object.dashes = {}
	object.shields = {}
	object.hitSoundAt = 0
	object.eyes = {}
	object.eyeAt = 0
	return object
end

function MechViews:now()
	return self.matchView.time
end

function MechViews:viewOf(p: number)
	return self.matchView.enemies.views[p]
end

function MechViews:onSentryAim(data)
	local aim = self.aims[data.id]

	if aim then
		aim.line:Destroy()
	end

	local line = bar(self.front, color, 3, 5)
	line.Size = UDim2.fromScale(360, 3)
	line.Rotation = math.deg(data.a or 0)
	local now = self:now()
	self.aims[data.id] = {
		line = line,
		from = now,
		untilAt = now + (data.t or 0.6),
		angle = data.a or 0
	}
	local view = self:viewOf(data.id)

	if view then
		local volumeAt = self.matchView:volumeAt(view.x, view.y)
		local play = Sounds.play
		local v2 = Sounds.has("LabSentryAim") and "LabSentryAim" or "LockOn"
		local v3

		if Sounds.has("LabSentryAim") then
			v3 = volumeAt
		else
			v3 = volumeAt * 0.6
		end

		play(v2, v3, not Sounds.has("LabSentryAim") and 1.3 or nil)

		if Sounds.has("LabSentryFire") then
			task.delay(data.t or 0.6, function()
				Sounds.play("LabSentryFire", volumeAt)
			end)
		end
	end
end

function MechViews:onDroneDash(data)
	local band = bar(self.back, color2, 34, 30)
	placeLine(band, data.x or 0, data.y or 0, data.a or 0, data.len or 260) -- inferred equivalent call
	band.Size = UDim2.fromScale(data.len or 260, 34)
	band.Rotation = math.deg(data.a or 0)
	band.BackgroundTransparency = 0.75
	local now = self:now()
	table.insert(self.dashes, {
		band = band,
		from = now,
		untilAt = now + (data.t or 0.5)
	})
end

function MechViews.onShieldFace(p, p2)
	local v2 = p.shields[p2.id]

	if not v2 then
		v2 = {
			plate = Create(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = color3,
					BorderSizePixel = 0,
					ZIndex = 6
				},
				{ Create("Frame", {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.fromScale(0.3, 1),
						BackgroundColor3 = color4,
						BorderSizePixel = 0,
						ZIndex = 7
					}) }
			)
		}
		p.shields[p2.id] = v2
	end

	v2.angle = p2.a or 0
end

function MechViews:onShieldHit(p)
	local effects = self.matchView.effects

	if effects then
		effects:sparks(p.x or 0, p.y or 0, math.random() * 3.141592653589793 * 2, color5, 4)
	end

	local now = os.clock()

	if now - self.hitSoundAt > 0.1 then
		self.hitSoundAt = now
		Sounds.play("MetalClang", self.matchView:volumeAt(p.x or 0, p.y or 0) * 0.5, 1.2)
	end
end

function MechViews:updateEyes(p: number)
	if p < self.eyeAt then
		return
	end

	self.eyeAt = p + 0.2
	local views = self.matchView.enemies.views

	for k, eye in self.eyes do
		local view = views[k]

		if not (not view or view.figure ~= eye.figure or not (view.figure.root and view.figure.root.Parent)) then
			continue
		end

		Glow.off(eye)
		eye.glow:Destroy()
		self.eyes[k] = nil
	end

	for k, view in views do
		local v2 = view.def and v[view.typeId]
		local figure = view.figure

		if not (v2 and figure and figure.root and figure.sprites) then
			continue
		end

		if not figure.heightAt or self.eyes[k] then
			continue
		end

		local v3 = { glow = Glow.label(figure.root, 2), figure = figure }

		if Glow.take(v3, "labNeon") then
			local v4 = figure:heightAt(v2.share) / figure.sprites.unit
			Glow.round(v3, v2.size, color6, 0, -v4)
			self.eyes[k] = v3
		else
			v3.glow:Destroy()
		end
	end
end

function MechViews:update(_: number)
	local now = self:now()
	self:updateEyes(now)

	for k, aim in self.aims do
		local view = self:viewOf(k)

		if view and not (aim.untilAt <= now) then
			local v2 = math.clamp((now - aim.from) / math.max(0.05, aim.untilAt - aim.from), 0, 1)
			local v3 = math.floor(now * 12) % 2 == 0 and 0 or 0.15
			aim.line.BackgroundTransparency = 0.7 - v2 * 0.55 + v3
			local v4 = view.x + math.cos(aim.angle) * view.radius
			local v5 = view.y - view.radius * 0.55 + math.sin(aim.angle) * view.radius
			placeLine(aim.line, v4, v5, aim.angle, 360) -- inferred equivalent call
		else
			aim.line:Destroy()
			self.aims[k] = nil
		end
	end

	for i = #self.dashes, 1, -1 do
		local dash = self.dashes[i]

		if dash.untilAt <= now then
			dash.band:Destroy()
			table.remove(self.dashes, i)
		else
			local v2 = (now - dash.from) / math.max(0.05, dash.untilAt - dash.from)
			dash.band.BackgroundTransparency = 0.8 - v2 * 0.45
		end
	end

	for k, shield in self.shields do
		local view = self:viewOf(k)

		if view then
			local angle = shield.angle or 1.5707963267948966
			local v2 = math.cos(angle)
			local v3 = math.sin(angle)
			local plate = shield.plate
			local parent = if v3 < -0.3 then self.back else self.front

			if plate.Parent ~= parent then
				plate.Parent = parent
			end

			local v4 = view.radius + 4
			plate.Position = UDim2.fromScale(view.x + v2 * v4, view.y - view.radius * 0.5 + v3 * v4)
			plate.Size = UDim2.fromScale(8, view.radius * 1.8)
			plate.Rotation = math.deg(angle)
		else
			shield.plate:Destroy()
			self.shields[k] = nil
		end
	end
end

function MechViews.destroy(data)
	for _, eye in data.eyes do
		Glow.off(eye)
		eye.glow:Destroy()
	end

	for _, aim in data.aims do
		aim.line:Destroy()
	end

	for _, dash in data.dashes do
		dash.band:Destroy()
	end

	for _, shield in data.shields do
		shield.plate:Destroy()
	end
end

return MechViews