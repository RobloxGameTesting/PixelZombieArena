local Sounds = require(script.Parent.Parent.Sounds)
local Sprites = require(script.Parent.Sprites)

local v = { "fx_boom_s", "fx_boom_m", "fx_boom_l" }
local small = { "fx_boom_s", "fx_boom_m" }
local v2 = {
	grenade = v,
	small = small,
	frost = { "fx_boom_frost" },
	soul = { "fx_boom_soul" },
	wraith = { "fx_boom_soul" },
	plasma = { "fx_boom_plasma" },
	snowball = { "fx_snowball_pop" },
	shockwave = { "fx_shock" },
	bolt = { "fx_bolt_land" },
	gascan = { "fx_gas_burst" },
	sandLand = { "fx_sand_land" },
	sandBurst = { "fx_sand_burst" },
	meteor = { "fx_meteor_impact" },
	void = { "fx_void_burst" },
	implosion = { "fx_implosion_burst" },
	bounce = v,
	double = v,
	mega = v
}

local v3 = {
	{ -0.5, -0.18, 0.7 },
	{ 0.52, -0.12, 0.72 },
	{ 0, 0, 1 },
	{ -0.28, 0.34, 0.62 },
	{ 0.3, 0.38, 0.6 }
}

local v4 = { [7] = "fx_proj_spit", [9] = "fx_proj_spit_l", [10] = "fx_proj_ice" }

local color = Color3.new(1, 1, 1)

local v5 = { "fx_debris_metal", "fx_debris_plate" }
local color2 = Color3.fromRGB(120, 116, 112)

local FxBlasts = {}
FxBlasts.__index = FxBlasts

function FxBlasts.new(fx)
	local object = setmetatable({}, FxBlasts)
	object.fx = fx
	object.sprites = fx.sprites
	object.matchView = fx.matchView
	object.zone = nil
	object.firePools = {}
	object.poolFlames = 0
	return object
end

function FxBlasts:pick(items, p: number)
	local sprites = self.sprites
	local v6 = 1e999
	local v7 = nil
	local v8 = 1

	for _, item in items do
		local v9 = sprites:get(item)

		if not v9 then
			continue
		end

		local v10 = (v9.radius or v9.frames[1][3] / 2) * sprites.unit

		local v11 = math.abs((math.log(v10 * 1 / p))) + 0

		if v11 < v6 then
			v7 = item
			v6 = v11
			v8 = 1
		end

		local v12 = math.abs((math.log(v10 * 2 / p))) + 0.25

		if not (v12 < v6) then
			continue
		end

		v7 = item
		v6 = v12
		v8 = 2
	end

	return v7, v8
end

local v6 = { sandLand = "bolt", sandBurst = "gascan" }

local function boomsOf(zone, sprites)
	if zone.look then
		local v7 = v2[zone.look]
		local v8 = v6[zone.look]

		if not (v7 and v8) then
			return v7
		end

		for _, v9 in v7 do
			if sprites:get(v9) then
				return v7
			end
		end

		return v2[v8]
	end

	if zone.sound == "Explosion" then
		return v
	end

	return if zone.sound == "Molotov" then small else nil
end

function FxBlasts.covering(p): boolean
	return p.zone ~= nil
end

function FxBlasts:installSpit(state)
	local sprites = self.sprites
	local matchView = self.matchView
	local poolFor = self.fx:poolFor("Projectiles", "spit")
	local projectilePool = state.projectilePool
	local v7 = {}
	state.projectilePool = {
		acquire = function()
			return projectilePool:acquire()
		end,
		release = function(self, p)
			local v8 = v7[p]

			if not v8 then
				projectilePool:release(p)

				return
			end

			v7[p] = nil
			poolFor:release(v8)
		end
	}

	local onProjectile = state.onProjectile
	function state.onProjectile(p, data)
		onProjectile(p, data)
		local v8 = v4[data.radius]
		local v9

		if v8 then
			v9 = sprites:get(v8)
		else
			v9 = nil
		end

		local projectile = p.projectiles[data.id]

		if not v9 or not projectile or projectile.art then
			return
		end

		projectilePool:release(projectile.visual)
		local v10 = poolFor:acquire()
		Sprites.reset(v10.slot)
		v10.slot.label.ImageColor3 = color
		v10.slot.label.ImageTransparency = 0
		local fps = Sprites.fps(v9, nil, 6)
		local v11 = math.random() * #v9.frames
		local v12 = 0
		local v13

		if (v9.directions or 0) >= 16 then
			v13 = math.round(math.deg(data.angle) / 22.5) % 16 + 1
		else
			v13 = nil
		end

		local object = setmetatable({}, {
			__newindex = function(_, p2, p3)
				if p2 ~= "Position" then
					return
				end

				v10.holder.Position = UDim2.fromScale(sprites:snap(p3.X.Scale), sprites:snap(p3.Y.Scale))
				local v14 = v13 or math.floor(matchView.time * fps + v11) % #v9.frames + 1

				if v14 ~= v12 then
					v12 = v14
					sprites:apply(v10.slot, v9, v14)
				end
			end
		})

		v7[object] = v10
		projectile.visual = object
		object.Position = UDim2.fromScale(data.x, data.y)
	end
end

function FxBlasts:install(p, state)
	if self.sprites:get("fx_proj_spit") or self.sprites:get("fx_proj_ice") then
		self:installSpit(state)
	end

	local fxIceBoulder = self.sprites:get("fx_ice_boulder")

	if fxIceBoulder then
		local onZone = state.onZone
		function state.onZone(p2, data)
			onZone(p2, data)
			local zone = p2.zones[data.id]

			if not zone or data.sound ~= "Impact" or data.look or data.quick then
				return
			end

			local v7 = (fxIceBoulder.points and fxIceBoulder.points.impact or 0) / Sprites.fps(fxIceBoulder, nil, 16)
			local _, scale = self:pick({ "fx_ice_boulder" }, data.radius)

			if self.fx:play("fx_ice_boulder", data.x, data.y, {
				scale = scale,
				delay = math.max(0, data.delay - v7)
			}) then
				zone.iceBoulder = true
			end
		end
	end

	local onZoneEnd = state.onZoneEnd
	function state.onZoneEnd(object, p2)
		local zone = object.zones[p2.id]

		if zone and zone.iceBoulder and p2.triggered then
			self.zone = zone
			local success, result = pcall(onZoneEnd, object, p2)
			self.zone = nil

			if not success then
				error(result, 0)
			end
		else
			if zone and p2.triggered and object.quietLand and object:quietLand(zone) then
				return onZoneEnd(object, { id = p2.id })
			end

			local v7

			if zone and p2.triggered then
				v7 = boomsOf(zone, self.sprites)
			end

			if not v7 then
				return onZoneEnd(object, p2)
			end

			local v8, scale = self:pick(v7, zone.radius * (zone.look == "shockwave" and 1 or 0.8))

			if not (v8 and self.fx:play(v8, zone.x, zone.y, { scale = scale })) then
				return onZoneEnd(object, p2)
			end

			if zone.look == "bolt" then
				self:scrapLand(zone.x, zone.y)
			end

			self.zone = zone
			local success, result = pcall(onZoneEnd, object, p2)
			self.zone = nil

			if not success then
				error(result, 0)
			end
		end
	end

	local ring = p.ring
	function p.ring(p2, p3: number, p4: number, p5: number, color3: Color3)
		if self.zone then
			return
		end

		if self.fx:ring(p3, p4, p5 * 1.08, color3) then
			return
		end

		return ring(p2, p3, p4, p5, color3)
	end

	if self.sprites:get("fx_fire") and self.sprites:get("fx_fire_big") then
		local onPool = state.onPool
		function state.onPool(p2, p3)
			local poolFlames = p2.poolFlames
			p2.poolFlames = 1e999
			local success, result = pcall(onPool, p2, p3)
			p2.poolFlames = poolFlames

			if not success then
				error(result, 0)
			end

			self:firePool(p3)
		end
	end
end

function FxBlasts:scrapLand(p: number, p2: number)
	local fx = self.fx
	fx:debris(p, p2, 4, v5)
	fx:play("fx_dirt", p, p2 + 4, { color = color2, z = 1 })
	Sounds.play("MetalClang", self.matchView:volumeAt(p, p2), 0.85 + math.random() * 0.2)
end

function FxBlasts:firePool(data)
	if self.poolFlames >= 10 then
		return
	end

	self.poolFlames += 1
	local sprites = self.sprites
	local holder = sprites:holder(self.matchView.view.layers.Aura, 5)
	holder.Position = UDim2.fromScale(sprites:snap(data.x), sprites:snap(data.y))
	local radius = data.radius
	local fxFireBig = sprites:get("fx_fire_big")
	local fxFire = sprites:get("fx_fire")

	local v7 = {}

	for k in v3 do
		table.insert(v7, k)
	end

	table.sort(v7, function(a, b): boolean
		return v3[a][3] < v3[b][3]
	end)

	local v8 = {}

	for k, v9 in v7 do
		v8[v9] = (#v7 - k) / #v7 * 0.9
	end

	local tongues = {}

	for k, v9 in v3 do
		local v10 = v9[3]
		local sprite = if v10 >= 0.9 then fxFireBig else fxFire
		local v11 = sprite.frames[1][4] * sprites.unit
		table.insert(tongues, {
			slot = Sprites.slot(holder, k),
			sprite = sprite,
			big = sprite == fxFireBig,
			x = sprites:px(v9[1] * radius),
			y = sprites:px(v9[2] * radius),
			scale = math.max(1, (math.round(radius * 0.6 * v10 / v11))),
			phase = math.random() * 4,
			offAt = v8[k]
		})
	end

	table.insert(self.firePools, { holder = holder, tongues = tongues, timeLeft = data.duration })
end

function FxBlasts:update(p: number)
	local firePools = self.firePools

	if #firePools == 0 then
		return
	end

	local sprites = self.sprites
	local time = self.matchView.time
	local fxFire = sprites:get("fx_fire")

	for i = #firePools, 1, -1 do
		local firePool = firePools[i]
		firePool.timeLeft -= p

		if firePool.timeLeft <= 0 then
			firePool.holder:Destroy()
			self.poolFlames -= 1
			firePools[i] = firePools[#firePools]
			firePools[#firePools] = nil
		else
			local v7 = math.clamp(firePool.timeLeft / 0.6, 0, 1)

			for _, tongue in firePool.tongues do
				if v7 < tongue.offAt then
					sprites:apply(tongue.slot, nil, 1)
				else
					local v8

					if tongue.big and v7 < 0.4 then
						v8 = fxFire
					else
						v8 = tongue.sprite
					end

					local v9 = math.floor(time * Sprites.fps(v8, nil, 10) + tongue.phase) % #v8.frames + 1
					sprites:apply(tongue.slot, v8, v9, false, tongue.scale, tongue.x, tongue.y)
				end
			end
		end
	end
end

return FxBlasts