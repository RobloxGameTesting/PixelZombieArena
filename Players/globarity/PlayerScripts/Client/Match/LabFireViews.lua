local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Raid = require(ReplicatedStorage.Shared.Defs.Raid)

local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Sounds = require(script.Parent.Parent.Sounds)

local LabFireViews = {}
LabFireViews.__index = LabFireViews

local v = { 14, 7 }

local color = Color3.fromRGB(255, 96, 36)
local v2 = { deco = 60, pool = 110 }
local v3 = { 1.1, 0.35 }
local v4 = { 0.7, 0.2 }

local color2 = Color3.fromRGB(255, 170, 60)

function LabFireViews.new(lab)
	local pixel = lab.matchView.pixel
	local sprites = pixel and pixel.sprites

	if not (sprites and (sprites:get("fx_lab_flames") or sprites:get("fx_lab_fire"))) then
		return nil
	end

	local object = setmetatable({}, LabFireViews)
	object.lab = lab
	object.matchView = lab.matchView
	object.sprites = sprites
	object.spots = {}
	object.startAt = nil
	object.pulse = 0
	object.smokeAt = 0
	object.emberAt = 0
	object.holder = sprites:holder(object.matchView.view.layers.Aura, 2)
	return object
end

function LabFireViews:now()
	return self.matchView.time
end

function LabFireViews:start(data)
	if not data then
		return
	end

	self:onDeco(data.deco)

	for _, v5 in data.pools or {} do
		self:onPool(v5)
	end

	local scorches = data.scorches or {}

	for i = 1, #scorches - 1, 2 do
		self:onScorch({
			x = scorches[i],
			y = scorches[i + 1]
		})
	end
end

function LabFireViews:flame(p, p2: number, p3: number, value: string?)
	local sprites = self.sprites
	table.insert(p.flames, {
		sprite = sprites:get(value or "fx_lab_fire") or sprites:get("fx_lab_fire"),
		slot = Sprites.slot(self.holder, (math.clamp(math.floor(p3 / 4) + 10000, 2, 30000))),
		ox = sprites:px(p2),
		oy = sprites:px(p3),
		phase = math.random() * 4,
		flip = math.random() < 0.5
	})
end

function LabFireViews:addSpot(kind: string, p: number, p2: number, value: number?)
	if not self.startAt then
		self.startAt = self:now()
	end

	local v5 = {
		x = p,
		y = p2,
		kind = kind,
		r = value,
		flames = {}
	}
	local sprites = self.sprites

	if kind == "pool" then
		local markLabScorch = sprites:get("mark_lab_scorch")

		if markLabScorch then
			local slot = Sprites.slot(self.holder, 1)
			sprites:apply(slot, markLabScorch, 1, false, 2, sprites:px(p), sprites:px(p2))
			v5.scorch = slot
		end

		local v6 = (value or 60) * 0.7

		if sprites:get("fx_lab_flames") then
			self:flame(v5, p, p2, "fx_lab_flames")

			for i = 1, 3 do
				local v7 = i / 3 * 3.141592653589793 * 2 + math.random() * 0.8
				self:flame(v5, p + math.cos(v7) * v6, p2 + math.sin(v7) * v6 * 0.6, "fx_lab_flames_s")
			end

			self:flame(v5, p + 6, p2 - 6, "fx_lab_embers")
		else
			for i = 1, 7 do
				local v7 = i / 7 * 3.141592653589793 * 2 + math.random() * 0.6
				local v8 = i == 1 and 0 or v6 * (0.45 + math.random() * 0.55)
				self:flame(v5, p + math.cos(v7) * v8, p2 + math.sin(v7) * v8 * 0.6)
			end
		end
	elseif sprites:get("fx_lab_flames") then
		self:flame(v5, p, p2, math.random() < 0.4 and "fx_lab_flames_s" or "fx_lab_flames")

		if math.random() < 0.35 then
			self:flame(v5, p + (math.random() - 0.5) * 10, p2 - 4, "fx_lab_embers")
		end
	else
		for _ = 1, 3 do
			self:flame(v5, p + (math.random() * 2 - 1) * v[1], p2 + (math.random() * 2 - 1) * v[2])
		end
	end

	local holder = sprites:holder(self.matchView.view.layers.Aura, 1)
	holder.Position = UDim2.fromScale(sprites:snap(p), sprites:snap(p2 - 10))
	v5.box = holder
	v5.glow = Glow.attach(holder, "firePool", v2[kind] or 60, color)
	v5.phaseGlow = math.random() * 3.141592653589793 * 2
	table.insert(self.spots, v5)
end

function LabFireViews:onDeco(list)
	if not list then
		return
	end

	for i = 1, #list - 1, 2 do
		self:addSpot("deco", list[i], list[i + 1])
	end
end

function LabFireViews:onPool(data)
	if data and data.x then
		self:addSpot("pool", data.x, data.y, data.r)
	end
end

function LabFireViews:onScorch(p)
	local sprites = self.sprites
	local markLabScorch = p and p.x and sprites:get("mark_lab_scorch")

	if markLabScorch then
		sprites:apply(
			Sprites.slot(self.holder, 1),
			markLabScorch,
			1,
			math.random() < 0.5,
			2,
			sprites:px(p.x),
			sprites:px(p.y)
		)
	end
end

function LabFireViews:share(p: number)
	if not self.startAt then
		return 0
	end

	local time = Raid.overseer and Raid.overseer.escape and Raid.overseer.escape.time or 45
	return (math.clamp((p - self.startAt) / time, 0, 1))
end

function LabFireViews:update(p: number)
	local spots = self.spots

	if #spots == 0 then
		return
	end

	local now = self:now()
	local share = self:share(now)
	local low = LowEnd.low()
	local sprites = self.sprites
	local v5 = v3[1] + (v3[2] - v3[1]) * share
	self.pulse += p / v5

	for _, spot in spots do
		for _, flame in spot.flames do
			local sprite = flame.sprite
			local count = #sprite.frames
			local fps = sprite.fps or 10
			local frame

			if low then
				frame = math.floor(flame.phase) % count + 1
			else
				frame = math.floor(now * fps + flame.phase) % count + 1
			end

			if frame == flame.frame then
				continue
			end

			flame.frame = frame
			sprites:apply(flame.slot, sprite, frame, flame.flip, 1, flame.ox, flame.oy)
		end

		if not spot.glow then
			continue
		end

		local v6 = math.sin(self.pulse * 3.141592653589793 * 2 + spot.phaseGlow) * 0.5 + 0.5
		local size = math.round((v2[spot.kind] or 60) * (v6 * 0.3 + 0.85))

		if size == spot.size then
			continue
		end

		spot.size = size
		spot.glow.Size = UDim2.fromOffset(size, size * 0.75)
	end

	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if self.smokeAt <= now then
		self.smokeAt = now + (v4[1] + (v4[2] - v4[1]) * share) * LowEnd.pick(1, 1.4, 2) * (0.7 + math.random() * 0.6)
		local spot = spots[math.random(1, #spots)]

		if fx then
			fx:play("fx_lab_smoke", spot.x + (math.random() - 0.5) * 20, spot.y - 6, {
				layer = "Effects",
				z = 3
			})
		end
	end

	if not low and self.emberAt <= now then
		self.emberAt = now + 0.12
		local spot = spots[math.random(1, #spots)]
		local effects = self.matchView.effects

		if effects then
			effects:sparks(spot.x, spot.y - 14, -1.5707963267948966 + (math.random() - 0.5) * 0.9, color2, 2)
		end
	end

	self:updateSound()
end

function LabFireViews:updateSound()
	local localPlayer = self.matchView.localPlayer
	local v5 = nil

	if localPlayer and localPlayer.x then
		for _, spot in self.spots do
			local v6 = math.sqrt((spot.x - localPlayer.x) ^ 2 + (spot.y - localPlayer.y) ^ 2)

			if not (v6 < 160) then
				continue
			end

			local v7 = (1 - v6 / 160) * (spot.kind == "pool" and 1 or 0.6)

			if not v5 or v5 < v7 then
				v5 = v7
			end
		end
	end

	if v5 and v5 > 0.05 then
		if Sounds.loop("labFire", Sounds.has("LabFire") and "LabFire" or "FlameJet", 0.3 + 0.7 * v5) then
			self.loop = true
		end
	elseif self.loop then
		self.loop = false
		Sounds.stopLoop("labFire", 0.4)
	end
end

function LabFireViews.destroy(data)
	if data.loop then
		Sounds.stopLoop("labFire", 0.2)
	end

	for _, spot in data.spots do
		spot.box:Destroy()
	end

	table.clear(data.spots)
	data.holder:Destroy()
end

return LabFireViews