local Haptics = require(script.Parent.Parent.Haptics)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Sounds = require(script.Parent.Parent.Sounds)
local Shapes = require(script.Parent.Parent.Shapes)
local Create = require(script.Parent.Parent.UI.Create)

local BrawlerViews = {}
BrawlerViews.__index = BrawlerViews

local color = Color3.fromRGB(255, 214, 120)
local color2 = Color3.fromRGB(220, 240, 255)
local color3 = Color3.fromRGB(255, 255, 255)
local color4 = Color3.fromRGB(120, 220, 255)
local color5 = Color3.fromRGB(255, 190, 110)
local color6 = Color3.fromRGB(255, 230, 90)

local v = {
	{ "fx_brawler_fist_jab" },
	{ "fx_brawler_fist_hook" },
	{ "fx_brawler_tiger" }
}
local v2 = {
	{ "fx_brawler_jab_hit" },
	{ "fx_brawler_hook_hit" },
	{ "fx_brawler_tiger_hit" }
}

local v3 = { "fx_brawler_burst_jab", "fx_brawler_burst_hook", "fx_brawler_burst_tiger" }

local vector2 = Vector2.new(14, 14)

local v4 = { fx_brawler_tiger = true }

local v5 = { "jab", "hook", "upper" }

local v6 = {
	{
		art = "BrawlJab",
		sound = "PetSlap",
		fallback = "Impact",
		volume = 0.75,
		pitch = 1.15,
		swing = "Dash",
		swingPitch = 1.6,
		hitch = 0.05,
		shake = 2.8,
		haptic = 0.35
	},
	{
		art = "BrawlHook",
		sound = "Impact",
		volume = 0.75,
		pitch = 0.95,
		swing = "Dash",
		swingPitch = 1.15,
		hitch = 0.06,
		shake = 3.4,
		haptic = 0.45
	},
	{
		art = "BrawlTigerBoom",
		roar = "BrawlTigerRoar",
		sound = "AbomSmash",
		volume = 0.7,
		pitch = 1.25,
		layer = "Shockwave",
		layerPitch = 1.5,
		swing = "Dash",
		swingPitch = 0.85,
		hitch = 0.1,
		shake = 6,
		haptic = 0.7
	}
}

local v7 = { Color3.fromRGB(255, 246, 160), Color3.fromRGB(255, 214, 80), Color3.fromRGB(255, 255, 230) }
local v8 = { Color3.fromRGB(255, 200, 70), Color3.fromRGB(255, 140, 40), Color3.fromRGB(255, 236, 140) }
local v9 = { Color3.fromRGB(150, 230, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(90, 180, 255) }

local v10 = {
	{
		count = 8,
		size = 1,
		spread = 0.7,
		speed = 280,
		life = 0.28
	},
	{
		count = 12,
		size = 2,
		spread = 1.1,
		speed = 330,
		life = 0.32
	},
	{
		count = 20,
		size = 3,
		spread = 1.7,
		speed = 420,
		life = 0.42
	}
}

local color7 = Color3.fromRGB(255, 236, 160)

local v11 = { "fx_brawler_kick_ring", "fx_brawler_tiger_ring" }

local v12 = { "fx_brawler_spark_jab", "fx_brawler_spark_hook", "fx_brawler_spark_tiger" }

local v13 = { "fx_brawler_ki_trail", "fx_brawler_ki" }

local function facing(p: number) -- 3 equivalent calls inferred from this helper
	local v14 = math.cos(p) < 0
	return v14, (math.deg(p) - (v14 and 180 or 0) + 180) % 360 - 180
end

local function snap(value: number) -- 1 equivalent call inferred from this helper
	local v14 = 1 - math.clamp(value, 0, 1)
	return 1 - v14 * v14 * v14 * v14
end

function BrawlerViews.new(matchView)
	local object = setmetatable({}, BrawlerViews)
	object.matchView = matchView
	local layers = matchView.view.layers
	object.ground = layers.Aura
	object.effects = layers.Effects
	object.items = {}
	object.balls = {}
	object.ballCount = 0
	return object
end

function BrawlerViews:now()
	return self.matchView.time
end

function BrawlerViews:mine(p: number?): boolean
	return p ~= nil and p == self.matchView.slot
end

function BrawlerViews:volume(p: number?, p2: number, p3: number)
	if self:mine(p) then
		return 1
	end

	return 0.45 * (self.matchView.volumeAt and self.matchView:volumeAt(p2, p3) or 1)
end

function BrawlerViews:keep(root, life: number, update, finish)
	table.insert(self.items, {
		root = root,
		start = self:now(),
		life = life,
		update = update,
		finish = finish
	})
end

function BrawlerViews:art(p: string)
	local pixel = self.matchView.pixel

	if pixel and pixel.fx and pixel.sprites and pixel.sprites:get(p) then
		return pixel.fx
	end

	return nil
end

function BrawlerViews:fpsOf(p: string, p2: number)
	local pixel = self.matchView.pixel
	local v14 = pixel and pixel.sprites and pixel.sprites:get(p)
	local fps = v14 and v14.fps
	return if typeof(fps) == "number" and fps > 1 then fps else p2
end

function BrawlerViews:lifeOf(p: string, p2: number)
	local pixel = self.matchView.pixel
	local v14 = pixel and pixel.sprites and pixel.sprites:get(p)
	local v15 = v14 and v14.frames and #v14.frames or 0

	if v15 <= 0 then
		return 0.18
	end

	return (math.max(0.05, v15 / self:fpsOf(p, p2) - 0.01))
end

function BrawlerViews:artUnit(p: string)
	local pixel = self.matchView.pixel
	local sprites = pixel and pixel.sprites
	local v14 = sprites and sprites:get(p)
	local v15 = v14 and sprites.sheets and sprites.sheets[v14.sheet]
	return v15 and v15.unit or sprites and sprites.unit or 2.2222
end

function BrawlerViews:tigerScale(): number
	local pixel = self.matchView.pixel
	local fxBrawlerTiger = pixel and pixel.sprites and pixel.sprites:get("fx_brawler_tiger")
	local v14 = fxBrawlerTiger and fxBrawlerTiger.frames and fxBrawlerTiger.frames[1]
	local v15 = v14 and v14[3] or 0
	return if v15 > 0 and v15 < 75 then 2 else 1
end

function BrawlerViews:pick(items)
	for _, item in items do
		if self:art(item) then
			return item
		end
	end

	return nil
end

function BrawlerViews:artFor(p: string, p2: number, p3: number, p4: number, options, callback)
	local art = self:art(p)

	if not art then
		return nil
	end

	local clone = table.clone(options or {})
	clone.loop = true
	local v14 = art:play(p, p2, p3, clone)

	if not v14 then
		return nil
	end

	self:keep(nil, p4, callback and function(p5: number)
		callback(v14, p5)
	end or nil, function()
		art:stop(v14)
	end)

	return v14, art
end

function BrawlerViews:hitFx(p: string?, options, p2: number, flag: boolean?)
	local v14 = p and self:art(p)
	local flipped, rotation = facing(p2) -- inferred equivalent call
	local views = self.matchView.enemies and self.matchView.enemies.views

	if not (v14 and views) then
		return
	end

	local count = 0

	for _, v15 in options or {} do
		local view = views[v15]

		if not view then
			continue
		end

		local v16

		if flag then
			v16 = view.y + (view.radius or 14) * 0.6
		else
			v16 = view.y - (view.radius or 14) * 0.6
		end

		v14:play(p, view.x, v16, {
			flipped = flipped,
			rotation = rotation,
			fps = self:fpsOf(p, 24),
			z = 32
		})

		count += 1

		if count >= 6 then
			break
		end
	end
end

local function circle(parent, x: number, y: number, p: number, color8: Color3, backgroundTransparency: number, zIndex: number)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(p, p),
		BackgroundColor3 = color8,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})

	Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	return parent2
end

function BrawlerViews:flashHits(options, p: number, p2: number, flag: boolean)
	local enemies = self.matchView.enemies

	if enemies and enemies.petHit then
		for _, v14 in options or {} do
			enemies:petHit(v14, p, p2, flag, nil)
		end
	end
end

function BrawlerViews:sparkBurst(p: number, p2: number, p3: number, data, p4, value: number?)
	local effects = self.matchView.effects

	if not (effects and effects.particle) then
		return
	end

	local v14 = p4 or v7

	for _ = 1, math.max(1, (math.round(data.count * (value or 1) * LowEnd.pick(1, 0.7, 0.4)))) do
		local v15 = p3 + (math.random() * 2 - 1) * data.spread
		local v16 = data.speed * (0.5 + math.random() * 0.7)
		local v17

		if math.random() < 0.35 then
			v17 = math.max(1, data.size - 1)
		else
			v17 = data.size
		end

		local v18 = v17 * 2.25
		effects:particle({
			x = p + (math.random() - 0.5) * 8,
			y = p2 + (math.random() - 0.5) * 8,
			vx = math.cos(v15) * v16,
			vy = math.sin(v15) * v16,
			vz = 50 + math.random() * 140,
			gravity = 700,
			w = v18,
			h = v18,
			color = v14[math.random(#v14)],
			drag = 4,
			life = data.life * (0.7 + math.random() * 0.5)
		})
	end
end

function BrawlerViews:hitSparks(options, p: number, p2, p3)
	local views = self.matchView.enemies and self.matchView.enemies.views

	if not views then
		return
	end

	local count = 0

	for _, v14 in options or {} do
		local view = views[v14]

		if not view then
			continue
		end

		self:sparkBurst(view.x, view.y - (view.radius or 14) * 0.6, p, p2, p3, 0.35)
		count += 1

		if count >= 3 then
			break
		end
	end
end

function BrawlerViews:feel(p: number?, p2: number, p3: number, p4: number, p5: string, p6: number)
	if not self:mine(p) then
		return
	end

	if p2 > 0 then
		self.matchView:hitch(p3)
		self.matchView:shake(p4)
	end

	Haptics.play(p5, p6)
end

function BrawlerViews:fan(p: number, p2: number, p3: number, p4: number, p5: number, transparency: number)
	local create = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = self.effects
	})
	local v14 = math.rad(p5) / 2
	local vector2s = { Vector2.new(p, p2) }

	for i = 0, 8 do
		local v15 = p3 - v14 + v14 * 2 * i / 8
		table.insert(vector2s, Vector2.new(p + math.cos(v15) * p4, p2 + math.sin(v15) * p4))
	end

	Shapes.polygon(create, vector2s, color, { z = 30, transparency = transparency })
	local children = create:GetChildren()
	self:keep(create, 0.18, function(p6: number)
		local imageTransparency = not (p6 < 0.72) and 1 or transparency

		for _, image in children do
			if image:IsA("ImageLabel") then
				image.ImageTransparency = imageTransparency
			end
		end
	end)
end

function BrawlerViews:onCombo(data)
	local matchView = self.matchView
	local step = data.step or 1
	local x = data.x
	local y = data.y
	local angle = data.angle or 0
	local radius = data.radius or 120
	local mine = self:mine(data.slot)

	local v14 = data.charge and step == 3
	local v15

	if v14 then
		v15 = (data.length or 360) / 0.8
	else
		v15 = radius
	end

	if mine then
		local time = matchView.time
		matchView.brawlStep = step
		matchView.brawlAt = time
	end

	if matchView.players and matchView.players.brawlMove then
		matchView.players:brawlMove(data.slot, v5[step] or "jab", angle, self:now())
	end

	local count = 0

	for _ in self.items do
		count += 1
	end

	local flipped, rotation = facing(angle) -- inferred equivalent call
	local count2 = #(data.ids or {})
	local v16 = step ~= 3 and 1 or self:tigerScale()
	local scale = data.charge and step == 3 and self:art("fx_brawler_tiger_charge") and 2 or v16

	local v17 = math.cos(angle)
	local v18 = math.sin(angle)
	local v19 = -v17
	local v20 = math.cos(angle) >= 0 and 1 or -1

	local function path(p: number, p2: number)
		local v21 = snap(p / 0.3) -- inferred equivalent call
		local v22 = 0
		local v23

		if step == 1 then
			v23 = p2 * (v21 * 0.55 + 0.1)
		elseif step == 2 then
			v23 = p2 * (v21 * 0.2 + 0.3)
			v22 = v20 * p2 * 0.2 * (v21 * 2 - 1)
		else
			v23 = p2 * (v21 * 0.75 + 0.05)
		end

		return x + v17 * v23 - v18 * v22, y - 12 + v18 * v23 - v19 * v22
	end

	if count < 16 then
		local v21 = self:pick(v[step] or v[1])
		local v22 = v14 and self:art("fx_brawler_tiger_charge") and "fx_brawler_tiger_charge" or v21

		if not v22 or step ~= 3 then
			self:fan(x, y, angle, radius, data.cone or 140, v22 and 0.92 or step == 3 and 0.55 or 0.68)
		end

		if step == 3 then
			local v23, v24 = path(0, v15)
			local art = self:art("fx_brawler_tiger_ring")

			if art then
				art:play("fx_brawler_tiger_ring", v23, v24, {
					fps = self:fpsOf("fx_brawler_tiger_ring", 24),
					z = 30,
					scale = scale
				})
			elseif matchView.effects then
				matchView.effects:pulse(v23, v24, radius * 0.3, color, 0.22)
			end
		end

		if step == 2 and self:art("fx_brawler_hook_arc") then
			local art = self:art("fx_brawler_hook_arc")
			local artUnit = self:artUnit("fx_brawler_hook_arc")
			local v23, v24 = path(1, v15)

			local v25 = vector2.X * artUnit
			local v26 = vector2.Y * artUnit * v20
			art:play("fx_brawler_hook_arc", v23 - v17 * v25 + v18 * v26, v24 - v18 * v25 - v17 * v26, {
				flipped = flipped,
				rotation = rotation,
				fps = self:fpsOf("fx_brawler_hook_arc", 24),
				z = 29
			})
		end

		if v22 then
			local life = self:lifeOf(v22, 28)
			local v23, v24 = path(0, v15)
			local v25

			if v14 then
				v25 = nil
			else
				v25 = v3[step]
			end

			if v25 and self:art(v25) then
				local life2 = self:lifeOf(v25, 24)
				self:artFor(v25, v23, v24, life2, {
					flipped = flipped,
					rotation = rotation,
					fps = self:fpsOf(v25, 24),
					z = 30,
					scale = scale
				}, function(p, p2: number)
					local art = self:art(v25)

					if art then
						art:move(p, path(math.min(1, p2 * life2 / life), v15))
					end
				end)
			end

			local v26 = 0
			self:artFor(v22, v23, v24, life, {
				flipped = flipped,
				rotation = v4[v22] and 0 or rotation,
				fps = self:fpsOf(v22, 28),
				z = 31,
				scale = scale
			}, function(p, p2: number)
				local art = self:art(v22)

				if art then
					local v27, v28 = path(p2, v15)
					art:move(p, v27, v28)

					if v14 and v26 <= p2 and p2 <= 0.3 then
						v26 = p2 + 0.12
						self:glowPulse(v27, v28, 150, color, 0.35)
					end
				end
			end)
		else
			local v23 = radius * (step == 3 and 0.75 or 0.6)
			local parent = circle(self.effects, x, y, v23, color, 0.35, 31)
			self:keep(parent, 0.18, function(p: number)
				local v24, v25 = path(p, v15)
				parent.Position = UDim2.fromOffset(v24, v25 + 12)
				parent.BackgroundTransparency = p < 0.72 and 0.35 or p < 0.86 and 0.7 or 1
			end)
		end
	end

	self:hitFx(self:pick(v2[step] or v2[1]), data.ids, angle)
	self:flashHits(data.ids, x, y, mine)

	local v21 = self:pick(v[step] or v[1])
	local v22 = v14 and self:art("fx_brawler_tiger_charge") and "fx_brawler_tiger_charge" or v21

	local v23 = not v22 and 0.18 or self:lifeOf(v22, 28)
	local v24, v25 = path(1, v15)
	local v26 = v10[step] or v10[1]
	local v27 = v12[step]
	local v28 = v27 and self:art(v27)
	local v29 = v28 and 0.5 or 1
	self:keep(nil, v23 * 0.3, nil, function()
		if v28 then
			v28:play(v27, v24, v25, {
				flipped = flipped,
				rotation = rotation,
				fps = self:fpsOf(v27, 24),
				z = 32
			})
		end

		self:sparkBurst(v24, v25, angle, v26, nil, v29 * (count2 > 0 and 1 or 0.6))
	end)

	if v28 then
		local views = matchView.enemies and matchView.enemies.views
		local count3 = 0

		for _, v30 in data.ids or {} do
			local v31 = views and views[v30]

			if not (v31 and count3 < 3) then
				continue
			end

			count3 += 1
			v28:play(v27, v31.x, v31.y - (v31.radius or 14) * 0.6, {
				flipped = flipped,
				rotation = rotation,
				fps = self:fpsOf(v27, 24),
				z = 32
			})
		end
	else
		self:hitSparks(data.ids, angle, v26)
	end

	if step == 3 then
		self:keep(nil, v23 * 0.72, nil, function()
			self:tigerPop(v24, v25, data.slot, count2, scale)
		end)
	end

	local v30 = v6[step] or v6[1]
	local volume = self:volume(data.slot, x, y)
	Sounds.play(v30.swing, 0.35 * volume, v30.swingPitch)

	if v30.roar and Sounds.has(v30.roar) then
		Sounds.play(v30.roar, volume)
	end

	if count2 > 0 then
		if v30.art and Sounds.has(v30.art) then
			Sounds.play(v30.art, volume)
		else
			local v31

			if v30.fallback and not Sounds.has(v30.sound) then
				v31 = v30.fallback
			else
				v31 = v30.sound
			end

			Sounds.play(v31, v30.volume * volume, v30.pitch)

			if v30.layer then
				Sounds.play(v30.layer, 0.35 * volume, v30.layerPitch)
			end
		end
	end

	self:feel(data.slot, count2, v30.hitch, v30.shake, "hit", v30.haptic)
end

function BrawlerViews:glowPulse(p: number, p2: number, p3: number, color8: Color3, p4: number)
	local pixel = self.matchView.pixel

	if pixel and pixel.fx and pixel.fx.glowPulse then
		pixel.fx:glowPulse(p, p2, p3, color8, p4)
	end
end

function BrawlerViews:kickWave(p: number, p2: number, p3: number): boolean
	local v14 = self:pick(v11)
	local v15 = v14 and self:art(v14)

	if v14 and v15 then
		v15:play(v14, p, p2, {
			scale = math.clamp(
				math.round(p3 / math.max(self.matchView.pixel.sprites:get(v14).frames[1][3] / 2 * self:artUnit(v14), 1)),
				1,
				6
			),
			fps = self:fpsOf(v14, 24),
			z = 27
		})
		return true
	end

	local effects = self.matchView.effects

	if not effects then
		return false
	end

	effects:ring(p, p2, p3 / 1.08, color7)
	return true
end

function BrawlerViews:tigerPop(p: number, p2: number, p3: number?, p4: number, value: number?)
	local art = self:art("fx_brawler_tiger_pop")

	if art then
		art:play("fx_brawler_tiger_pop", p, p2, {
			fps = self:fpsOf("fx_brawler_tiger_pop", 20),
			z = 33
		})
	else
		local effects = self.matchView.effects

		if effects then
			effects:burst(p, p2, 64, color)
			effects:pulse(p, p2, 104, color, 0.25)
		end
	end

	self:glowPulse(p, p2, 150 * (value or 1) * (art and 1 or 2), color, 0.3)
	self:sparkBurst(p, p2, 0, {
		count = 18,
		size = 3,
		spread = 3.141592653589793,
		speed = 380,
		life = 0.42
	})
	Sounds.play("PlasmaPop", 0.5 * self:volume(p3, p, p2), 0.75)

	if self:mine(p3) then
		self.matchView:shake(p4 > 0 and 4 or 2)
	end
end

function BrawlerViews:onKick(data)
	local matchView = self.matchView
	local x = data.x
	local y = data.y
	local radius = data.radius or 170
	local mine = self:mine(data.slot)

	if matchView.players and matchView.players.brawlMove then
		matchView.players:brawlMove(data.slot, "spin", 0, self:now())
	end

	local artFor = self:artFor("fx_brawler_kick_trail", x, y, 0.3, { z = 28 })

	self:artFor("fx_brawler_kick_foot", x, y + 10, 0.3, { first = 1, count = 1, z = 30 }, function(p, p2: number)
		local art = self:art("fx_brawler_kick_foot")
		local v14 = p2 * 3.141592653589793 * 2
		p.first = math.floor(v14 / 0.7853981633974483 + 0.5) % 8 + 1

		if art then
			art:move(p, x + math.cos(v14) * 0, y + 10 + math.sin(v14) * 0 * 0.55)
		end
	end)

	local parent = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = self.effects
	})
	parent.Visible = artFor == nil
	local v14 = {}

	for i = 1, 3 do
		local dots = {}

		for j = 1, 6 do
			dots[j] = circle(parent, x, y, 10 - j, color2, 0.2, 30)
		end

		v14[i] = {
			dots = dots,
			base = (i - 1) * 3.141592653589793 * 2 / 3
		}
	end

	self:keep(parent, 0.3, function(p: number)
		local v15 = radius * (p * 0.6 + 0.45)

		for _, v16 in v14 do
			for k, dot in v16.dots do
				local v17 = v16.base + p * 3.141592653589793 * 1.2 - k * 0.13
				dot.Position = UDim2.fromOffset(x + math.cos(v17) * v15, y + 10 + math.sin(v17) * v15 * 0.55)
				dot.BackgroundTransparency = p * 0.8 + 0.2
			end
		end
	end)
	local effects = matchView.effects

	self:kickWave(x, y, data.push or radius * 1.125)

	local v15 = radius * 0.95
	local v16 = radius * 0.6

	if artFor then
		local artUnit = self:artUnit("fx_brawler_kick_trail")
		v15 = 103 * artUnit
		v16 = 64 * artUnit
	end

	local v17 = 1 / self:fpsOf("fx_brawler_kick_trail", 20)
	local v18 = math.max(1, (math.round(0.3 / v17)))
	local art = self:art("fx_brawler_kick_burst")
	local art2 = self:art("fx_brawler_spark_hook")
	local has = Sounds.has("BrawlKickBurst")
	local volume = self:volume(data.slot, x, y)

	for i = 0, v18 - 1, LowEnd.pick(1, 1, 2) do
		local v19 = math.rad(i * 60 + 43)
		local v20 = x + math.cos(v19) * v15
		local v21 = y + math.sin(v19) * v16
		local v22 = math.atan2(math.cos(v19) * v16, -math.sin(v19) * v15)
		local delay = i * v17

		if art then
			art:play("fx_brawler_kick_burst", v20, v21, {
				fps = self:fpsOf("fx_brawler_kick_burst", 20),
				z = 29,
				delay = delay
			})
		end

		if art2 then
			local flipped = math.cos(v22) < 0
			art2:play("fx_brawler_spark_hook", v20, v21, {
				flipped = flipped,
				rotation = (math.deg(v22) - (flipped and 180 or 0) + 180) % 360 - 180,
				fps = self:fpsOf("fx_brawler_spark_hook", 24),
				z = 30,
				delay = delay
			})
		end

		self:keep(nil, delay, nil, function()
			if not art and effects then
				effects:burst(v20, v21, 22, v8[2])
			end

			if has then
				Sounds.play("BrawlKickBurst", volume)
			end

			self:sparkBurst(v20, v21, v22, {
				count = art2 and 3 or 5,
				size = 2,
				spread = 0.8,
				speed = 320,
				life = 0.32
			}, v8)

			self:glowPulse(v20, v21, 80, v8[2], 0.18)
		end)
	end

	self:hitSparks(data.ids, 0, {
		count = 10,
		size = 2,
		spread = 3.141592653589793,
		speed = 300,
		life = 0.3
	}, v8)
	self:flashHits(data.ids, x, y, mine)
	local v19 = #(data.ids or {})

	if Sounds.has("BrawlKickSwing") then
		Sounds.play("BrawlKickSwing", volume)
	else
		Sounds.play("Shockwave", 0.6 * volume, 1.2)
		Sounds.play("Dash", 0.5 * volume, 0.8)
	end

	self:feel(data.slot, v19, 0.05, 3.5, "boom", 0.5)
end

function BrawlerViews:onKi(data)
	local matchView = self.matchView

	if matchView.players and matchView.players.brawlMove then
		matchView.players:brawlMove(data.slot, "ki", data.angle or 0, self:now())
	end

	local volume = self:volume(data.slot, data.x, data.y)

	if Sounds.has("KiCharge") and Sounds.has("KiFly") then
		Sounds.play("KiCharge", volume)
		self:keep(nil, 0.15, nil, function()
			Sounds.play("KiFly", volume)
		end)
	else
		Sounds.play("PlasmaPop", 0.55 * volume, 0.7)
	end

	if self:mine(data.slot) then
		Haptics.play("hit", 0.3)
	end

	if self.ballCount >= 16 or self.balls[data.id] then
		return
	end

	local radius = data.radius or 35
	local root = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = self.effects
	})
	local edge = circle(root, data.x, data.y, radius * 2, color4, 0.35, 32)
	local core = circle(root, data.x, data.y, radius * 1.1, color3, 0.05, 33)

	local artName = self:pick(v13)
	local v14 = artName and self:art(artName)
	local flipped, rotation = facing(data.angle or 0) -- inferred equivalent call

	local art = v14 and v14:play(artName, data.x, data.y, {
		loop = true,
		flipped = flipped,
		rotation = rotation,
		z = 32,
		glow = "orb",
		glowColor = color4
	})

	root.Visible = art == nil
	local v15, edge2, core2, art2

	if data.twin then
		v15 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(1, 64),
			Position = UDim2.fromOffset(data.x, data.y),
			BackgroundColor3 = color4,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 31,
			Parent = self.effects
		})

		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = v15 })
		edge2 = circle(root, data.x, data.y, radius * 2, color4, 0.35, 32)
		core2 = circle(root, data.x, data.y, radius * 1.1, color3, 0.05, 33)

		art2 = v14 and v14:play(artName, data.x, data.y, {
			loop = true,
			flipped = flipped,
			rotation = rotation,
			z = 32,
			glow = "orb",
			glowColor = color4
		})
	end

	self.balls[data.id] = {
		art = art,
		art2 = art2,
		band = v15,
		edge2 = edge2,
		core2 = core2,
		twin = data.twin,
		artName = artName,
		root = root,
		edge = edge,
		core = core,
		x = data.x,
		y = data.y,
		dirX = math.cos(data.angle or 0),
		dirY = math.sin(data.angle or 0),
		speed = data.speed or 520,
		range = data.range or 600,
		radius = radius,
		slot = data.slot,
		start = self:now(),
		trailAt = 0
	}

	self.ballCount += 1
end

function BrawlerViews:endBall(p)
	local ball = self.balls[p]

	if ball then
		local art = self:art(ball.artName or "fx_brawler_ki")

		if art then
			if ball.art then
				art:stop(ball.art)
			end

			if ball.art2 then
				art:stop(ball.art2)
			end
		end

		ball.root:Destroy()

		if ball.band then
			ball.band:Destroy()
		end

		self.balls[p] = nil
		self.ballCount -= 1
	end
end

function BrawlerViews:kiEcho(data)
	local x = data.x
	local y = data.y
	local radius = data.radius or 96
	local art = self:art("fx_brawler_ki_echo")

	if art then
		art:play("fx_brawler_ki_echo", x, y, {
			fps = self:fpsOf("fx_brawler_ki_echo", 20),
			z = 33
		})
	elseif self.matchView.effects then
		self.matchView.effects:burst(x, y, radius * 0.5, color4)
		self.matchView.effects:pulse(x, y, radius, color4, 0.25)
	end

	self:glowPulse(x, y, radius * 2, color4, 0.25)
	self:sparkBurst(x, y, 0, {
		count = 10,
		size = 2,
		spread = 3.141592653589793,
		speed = 320,
		life = 0.35
	}, v9)
	self:flashHits(data.ids, x, y, false)
	local v14 = self.matchView.volumeAt and self.matchView:volumeAt(x, y) or 1

	if Sounds.has("KiBurst") then
		Sounds.play("KiBurst", 0.45 * v14, 1.3)
	else
		Sounds.play("PlasmaPop", 0.4 * v14, 1.1)
	end
end

function BrawlerViews:onKiBurst(data)
	if data.echo then
		self:kiEcho(data)
		return
	end

	local ball = self.balls[data.id]
	local slot = ball and ball.slot
	self:endBall(data.id)
	local matchView = self.matchView
	local x = data.x
	local y = data.y
	local radius = data.radius or 160
	local effects = matchView.effects

	local art = self:art("fx_brawler_ki_burst")
	local art2 = self:art("fx_brawler_pop")

	if art then
		art:play("fx_brawler_ki_burst", x, y, {
			fps = self:fpsOf("fx_brawler_ki_burst", 20),
			z = 33
		})
	elseif art2 then
		art2:play("fx_brawler_pop", x, y, { z = 33 })
	elseif effects then
		effects:burst(x, y, radius * 0.6, color4)

		for i = 1, 5 do
			local v14 = i / 5 * 3.141592653589793 * 2
			effects:puff(x + math.cos(v14) * radius * 0.4, y + math.sin(v14) * radius * 0.3, 26, color5, 0.45)
		end
	end

	if effects then
		effects:burst(x, y, radius * 0.3, color3)
		effects:pulse(x, y, radius * 1.05, color4, 0.3)
	end

	self:glowPulse(x, y, radius * 2.4, color4, 0.35)
	self:sparkBurst(x, y, 0, {
		count = 22,
		size = 3,
		spread = 3.141592653589793,
		speed = 460,
		life = 0.45
	}, v9)
	local count = #(data.ids or {})
	self:flashHits(data.ids, x, y, self:mine(slot))
	local volume = self:volume(slot, x, y)

	if Sounds.has("KiBurst") then
		Sounds.play("KiBurst", volume)
	else
		Sounds.play("SkullBurst", 0.65 * volume, 1.2)
		Sounds.play("Shockwave", 0.35 * volume, 1.35)
	end

	if count > 0 then
		self:feel(slot, count, 0.08, 7, "boom", 0.75)
	elseif self:mine(slot) then
		self.matchView:shake(2.5)
		Haptics.play("boom", 0.4)
	end
end

function BrawlerViews:kiTrail(data, p: number, p2: number, p3: number)
	local v14 = p - data.dirX * data.radius * 0.8 * p3
	local v15 = p2 - data.dirY * data.radius * 0.8 * p3
	local effects = self.matchView.effects

	if not (effects and effects.particle) then
		return
	end

	local v16 = -data.dirY
	local dirX = data.dirX

	for _ = 1, LowEnd.pick(2, 2, 1) do
		local v17 = (math.random() * 2 - 1) * data.radius * 0.6 * p3
		local v18 = 60 + math.random() * 90
		local v19 = (math.random() - 0.5) * 70
		local v20 = math.random() < 0.5 and 2 or 1
		effects:particle({
			x = v14 + v16 * v17,
			y = v15 + dirX * v17,
			vx = -data.dirX * v18 + v16 * v19,
			vy = -data.dirY * v18 + dirX * v19,
			w = v20 * 2.25,
			h = v20 * 2.25,
			color = v9[math.random(#v9)],
			drag = 3,
			life = 0.22 + math.random() * 0.14
		})
	end
end

function BrawlerViews:onOpening(p)
	local effects = self.matchView.effects
	local views = self.matchView.enemies and self.matchView.enemies.views

	if not (effects and views) then
		return
	end

	local time = p.time or 1

	if self:art("fx_brawler_opening") then
		local count = 0

		for _, v14 in p.ids or {} do
			local view = views[v14]

			if not (view and count < 12) then
				continue
			end

			count += 1
			local function head()
				return view.x, view.y - (view.radius or 14) * 2.2
			end
			self:artFor("fx_brawler_opening", view.x, view.y - (view.radius or 14) * 2.2, time, {
				z = 34
			}, function(p2)
				local art = self:art("fx_brawler_opening")

				if art and views[v14] == view then
					art:move(p2, head())
				end
			end)
		end
	else
		for _, v14 in p.ids or {} do
			local view = views[v14]

			if view then
				effects:glyph({
					icon = "fxStar",
					x = view.x,
					y = view.y - (view.radius or 14) * 2.4,
					size = 14,
					color = color6,
					life = time,
					vy = -6,
					spin = 90
				})
			end
		end
	end
end

function BrawlerViews:update(_: number)
	local now = self:now()

	for i = #self.items, 1, -1 do
		local item = self.items[i]
		local v14 = (now - item.start) / item.life

		if v14 >= 1 then
			if item.root then
				item.root:Destroy()
			end

			if item.finish then
				item.finish()
			end

			table.remove(self.items, i)
		elseif item.update then
			item.update(v14)
		end
	end

	if self.ballCount > 0 then
		local effects = self.matchView.effects

		for k, ball in self.balls do
			local v14 = now - ball.start
			local v15 = math.min(ball.range, v14 * ball.speed)
			local v16 = ball.x + ball.dirX * v15
			local v17 = ball.y + ball.dirY * v15
			local v18 = math.clamp(v14 / 0.12, 0.35, 1)
			local v19 = math.sin(v14 * 30) * 0.06 + 1
			local v20, v21

			if ball.twin then
				local v22 = ball.twin * math.sin(3.141592653589793 * math.clamp(v15 / math.max(ball.range, 1), 0, 1))
				local v23 = -ball.dirY * v22
				local v24 = ball.dirX * v22
				local v25 = v16 + v23
				local v26 = v17 + v24
				v20 = v16 - v23
				v21 = v17 - v24
				v17 = v26
				v16 = v25
			else
				v21 = v17
				v20 = v16
			end

			local v22 = (ball.art or ball.art2) and self:art(ball.artName or "fx_brawler_ki")

			if v22 then
				if ball.art then
					v22:move(ball.art, v16, v17)
				end

				if ball.art2 then
					v22:move(ball.art2, v20, v21)
				end
			end

			if (ball.tailAt or 0) <= now then
				ball.tailAt = now + 0.03 * LowEnd.pick(1, 1.4, 2.5)
				self:kiTrail(ball, v16, v17, v18)

				if ball.twin then
					self:kiTrail(ball, v20, v21, v18)
				end
			end

			if ball.band then
				local v23 = v16 - v20
				local v24 = v17 - v21
				local v25 = math.sqrt(v23 * v23 + v24 * v24)
				ball.band.Position = UDim2.fromOffset((v16 + v20) / 2, (v17 + v21) / 2)
				ball.band.Size = UDim2.fromOffset(math.max(v25, 1), v18 * 64)
				ball.band.Rotation = math.deg((math.atan2(v24, v23)))
				ball.band.BackgroundTransparency = ball.radius < v25 and 0.72 or 1
			end

			if ball.edge2 then
				ball.edge2.Position = UDim2.fromOffset(v20, v21)
				ball.edge2.Size = UDim2.fromOffset(ball.radius * 2 * v18 * v19, ball.radius * 2 * v18 * v19)
				ball.core2.Position = UDim2.fromOffset(v20, v21)
				ball.core2.Size = UDim2.fromOffset(ball.radius * 1.1 * v18, ball.radius * 1.1 * v18)
			end

			ball.edge.Position = UDim2.fromOffset(v16, v17)
			ball.edge.Size = UDim2.fromOffset(ball.radius * 2 * v18 * v19, ball.radius * 2 * v18 * v19)
			ball.core.Position = UDim2.fromOffset(v16, v17)
			ball.core.Size = UDim2.fromOffset(ball.radius * 1.1 * v18, ball.radius * 1.1 * v18)

			if effects and not ball.art and ball.trailAt <= now then
				ball.trailAt = now + 0.06
				effects:puff(
					v16 - ball.dirX * ball.radius,
					v17 - ball.dirY * ball.radius,
					ball.radius * 0.6,
					color5,
					0.3
				)
			end

			if v14 * ball.speed >= ball.range + 120 then
				self:endBall(k)
			end
		end
	end
end

function BrawlerViews:destroy()
	for _, item in self.items do
		if item.root then
			item.root:Destroy()
		end

		if item.finish then
			item.finish()
		end
	end

	self.items = {}

	for k in self.balls do
		self:endBall(k)
	end
end

function BrawlerViews:onCyclone(p)
	local matchView = self.matchView
	local slot = p.slot
	local time = p.time or 1.5
	local v14 = 0
	local art = self:art("fx_brawler_kick_trail")

	local v15 = matchView.players and matchView.players:getView(slot)
	local v16

	if art and v15 then
		v16 = art:play("fx_brawler_kick_trail", v15.x, v15.y, {
			loop = true,
			fps = self:fpsOf("fx_brawler_kick_trail", 20),
			z = 28
		})
	else
		v16 = nil
	end

	self:keep(nil, time, function(p2: number)
		local v17 = p2 * time

		if v14 <= v17 and matchView.players and matchView.players.brawlMove then
			v14 = v17 + 0.25
			matchView.players:brawlMove(slot, "spin", 0, self:now())
		end

		local v18 = matchView.players and matchView.players:getView(slot)

		if v16 and v18 then
			art:move(v16, v18.x, v18.y)
		end
	end, function()
		if v16 and art then
			art:stop(v16)
		end
	end)
end

BrawlerViews.handlers = {
	BrawlCombo = "onCombo",
	BrawlCyclone = "onCyclone",
	BrawlKick = "onKick",
	KiBlast = "onKi",
	KiBurst = "onKiBurst",
	Opening = "onOpening"
}

return BrawlerViews