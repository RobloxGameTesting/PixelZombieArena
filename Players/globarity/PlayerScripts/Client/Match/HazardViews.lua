local Flames = require(script.Parent.Parent.Flames)
local Fx = require(script.Parent.Parent.Fx)
local Shapes = require(script.Parent.Parent.Shapes)
local Create = require(script.Parent.Parent.UI.Create)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poison = require(ReplicatedStorage.Shared.Defs.Poison)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Cards = require(ReplicatedStorage2.Shared.Defs.Cards)

local v = { Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 120, 50), Color3.fromRGB(90, 80, 70) }

local color = Color3.fromRGB(255, 60, 60)

local color2 = Color3.fromRGB(214, 244, 255)

local color3 = Color3.fromRGB(236, 222, 255)
local v2 = { Color3.fromRGB(238, 228, 204), Color3.fromRGB(206, 192, 164), Color3.fromRGB(150, 98, 222) }
local color4 = Color3.fromRGB(200, 186, 160)
local v3 = { Color3.fromRGB(150, 140, 125), Color3.fromRGB(110, 102, 92), Color3.fromRGB(190, 180, 160) }

local color5 = Color3.fromRGB(255, 214, 246)

local color6 = Color3.fromRGB(30, 22, 18)

local v4 = {
	{ -0.5, -0.18, 0.7 },
	{ 0.52, -0.12, 0.72 },
	{ 0, 0, 1 },
	{ -0.28, 0.34, 0.62 },
	{ 0.3, 0.38, 0.6 }
}

local v5 = 4 * Cards.maxFire

local color7 = Color3.fromRGB(190, 225, 255)
local color8 = Color3.fromRGB(255, 214, 90)

local v6 = 4 * Cards.maxPulls
local color9 = Color3.fromRGB(170, 90, 255)
local color10 = Color3.fromRGB(12, 6, 24)

local vector2 = Vector2.new(260, -560)

local v7 = { 0.72, 0.48, 0.26 }

local color11 = Color3.fromRGB(255, 160, 60)
local color12 = Color3.fromRGB(70, 46, 36)
local color13 = Color3.fromRGB(30, 27, 25)
local color14 = Color3.fromRGB(170, 90, 255)
local color15 = Color3.fromRGB(20, 8, 36)

local color16 = Color3.fromRGB(214, 82, 30)

local gas = Poison.colors.gas
local core = Poison.colors.core
local rim = Poison.colors.rim

local color17 = Color3.new(1, 1, 1)

local v8 = { 2.3, 1.8 }

local HazardViews = {}
HazardViews.__index = HazardViews

function HazardViews.new(matchView)
	local object = setmetatable({}, HazardViews)
	object.matchView = matchView
	object.projectiles = {}
	object.zones = {}
	object.zoneParked = {}
	object.telegraphs = {}
	object.pools = {}
	object.trails = {}
	object.pullViews = {}
	object.meteors = {}
	object.poolFlames = 0
	object.bombletChain = 0
	object.bombletAt = -1e999
	object.wraithChain = 0
	object.wraithAt = -1e999
	object.clouds = {}
	object.cloudViews = 0
	object.gasPopChain = 0
	object.gasPopAt = -1e999

	local layers = matchView.view.layers
	object.projectilePool = Pool.new(function()
		return Create(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				Parent = layers.Projectiles
			},
			{
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Create("UIStroke", {
					Color = Color3.fromRGB(40, 30, 20),
					Thickness = 2,
					Transparency = 0.3
				})
			}
		)
	end)

	object.zonePool = Pool.new(function()
		return Create(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 0.85,
				BorderSizePixel = 0,
				Parent = layers.Aura
			},
			{
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Create("UIStroke", { Thickness = 3, Transparency = 0.2 }),
				Create("Frame", {
					Name = "Fill",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					BackgroundTransparency = 0.55,
					BorderSizePixel = 0
				}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
			}
		)
	end)

	object.telegraphLayer = layers.Aura
	return object
end

function HazardViews:onProjectileArt(data): boolean
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx
	local v9 = data.look and pixel and pixel.sprites:get(data.look)

	if not (fx and v9) then
		return false
	end

	local frame = v9.frames[1]
	local v10 = frame[3] > frame[4] * 1.5
	local art = fx:play(data.look, data.x, data.y, {
		layer = "Projectiles",
		loop = true,
		always = true,
		rotation = not v10 and 0 or math.deg(data.angle)
	})

	if not art then
		return false
	end

	self.projectiles[data.id] = {
		x = data.x,
		y = data.y,
		velocityX = math.cos(data.angle) * data.speed,
		velocityY = math.sin(data.angle) * data.speed,
		life = data.life,
		art = art
	}

	return true
end

function HazardViews:onProjectile(data)
	if data.look and self:onProjectileArt(data) then
		return
	end

	local visual = self.projectilePool:acquire()
	visual.Size = UDim2.fromOffset(data.radius * 2, data.radius * 2)
	visual.BackgroundColor3 = data.color
	visual.Position = UDim2.fromScale(data.x, data.y)
	self.projectiles[data.id] = {
		x = data.x,
		y = data.y,
		velocityX = math.cos(data.angle) * data.speed,
		velocityY = math.sin(data.angle) * data.speed,
		life = data.life,
		visual = visual
	}
end

function HazardViews:releaseProjectile(p)
	if p.art then
		local pixel = self.matchView.pixel

		if pixel and pixel.fx then
			pixel.fx:stop(p.art)
		end
	elseif p.visual then
		self.projectilePool:release(p.visual)
	end
end

function HazardViews:onProjectileEnd(p)
	local projectile = self.projectiles[p.id]

	if projectile then
		self:releaseProjectile(projectile)
		self.projectiles[p.id] = nil
	end
end

local udim = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
local udim2 = UDim2.fromScale(0.5, 0.5)

function HazardViews:pixelZone(data)
	local unit = self.matchView.pixel.unit
	local v9 = math.max(4, (math.round(data.radius * 2 / unit)))
	local v10

	if PixelUi.canBake(10) then
		v10 = unit
	else
		v10 = unit * math.max(1, (math.ceil(v9 / 48)))
	end

	local v11 = math.max(4, (math.round(data.radius * 2 / v10)))
	local formatted = `{v11}|{v10}|{data.color:ToHex()}`
	local v12 = math.round(data.x / unit) * unit
	local v13 = math.round(data.y / unit) * unit
	local v14 = self.zoneParked[formatted]

	if v14 and #v14 > 0 then
		local v15 = table.remove(v14)
		Pool.show(v15.holder)
		v15.holder.Position = UDim2.fromScale(v12, v13)

		for _, fill in v15.fills do
			fill.Position = udim
		end

		return v15.holder, v15.fills, formatted
	else
		local create = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v12, v13),
			Size = UDim2.fromScale(v11 * v10, v11 * v10),
			BackgroundTransparency = 1,
			Parent = self.telegraphLayer
		})

		local ellipse = PixelUi.ellipse(create, v11, v11, data.color, data.color, v10, 1, 0.85, 0.2)
		ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
		ellipse.Position = UDim2.fromScale(0.5, 0.5)
		ellipse.Size = UDim2.fromScale(1, 1)

		local result = {}

		for i = 1, 4 do
			local v15 = v11 - math.round((v11 - v11 * i / 4) / 2) * 2
			local v16 = math.max(v11 % 2 == 0 and 2 or 3, v15)
			local ellipse2 = PixelUi.ellipse(create, v16, v16, data.color, data.color, v10, 2, 0.55, 0.55)

			ellipse2.AnchorPoint = Vector2.new(0.5, 0.5)
			ellipse2.Position = udim
			ellipse2.Size = UDim2.fromScale(v16 / v11, v16 / v11)
			result[i] = ellipse2
		end

		return create, result, formatted
	end
end

function HazardViews:onZone(state)
	if state.look == "meteor" then
		self:meteorFall(state)
	end

	local enemies = self.matchView.enemies

	if not state.enemy and enemies and enemies.noteBlast then
		enemies:noteBlast(state.x, state.y, state.radius, state.delay or 0, state.look)
	end

	state.color = state.color or color11

	if self.matchView.pixel then
		local pixelVisual, pixelFills, pixelKey

		if not state.quick then
			pixelVisual, pixelFills, pixelKey = self:pixelZone(state)
		end

		self.zones[state.id] = {
			x = state.x,
			y = state.y,
			radius = state.radius,
			color = state.color,
			sound = state.sound,
			look = state.look,
			big = state.big,
			enemy = state.enemy,
			delay = math.max(state.delay, 0.001),
			timer = state.delay,
			pixelVisual = pixelVisual,
			pixelFills = pixelFills,
			pixelKey = pixelKey,
			pixelStage = 0
		}
	else
		local visual = self.zonePool:acquire()
		visual.Visible = not state.quick
		visual.Position = UDim2.fromScale(state.x, state.y)
		visual.Size = UDim2.fromOffset(state.radius * 2, state.radius * 2)
		visual.BackgroundColor3 = state.color
		visual.UIStroke.Color = state.color
		visual.Fill.BackgroundColor3 = state.color
		visual.Fill.Size = UDim2.fromScale(0, 0)
		self.zones[state.id] = {
			x = state.x,
			y = state.y,
			radius = state.radius,
			color = state.color,
			sound = state.sound,
			look = state.look,
			big = state.big,
			enemy = state.enemy,
			delay = math.max(state.delay, 0.001),
			timer = state.delay,
			visual = visual
		}
	end
end

local v9 = {
	meteor = 0.9,
	void = 0.6,
	boltBig = 0.3,
	shockwave = 0.7,
	grenade = 0.5,
	anchor = 0.5,
	frost = 0.6,
	small = 0.25,
	soul = 0.7,
	wraith = 0.3,
	plasma = 0.2,
	gas = 0.3,
	gasPop = 0.15,
	gasPopBig = 0.15
}

function HazardViews:onZoneEnd(p)
	local zone = self.zones[p.id]

	if not zone then
		return
	end

	if zone.visual then
		self.zonePool:release(zone.visual)
	elseif zone.pixelVisual then
		local v10 = self.zoneParked[zone.pixelKey]

		if not v10 then
			v10 = {}
			self.zoneParked[zone.pixelKey] = v10
		end

		if #v10 < 12 then
			Pool.hide(zone.pixelVisual)
			table.insert(v10, { holder = zone.pixelVisual, fills = zone.pixelFills })
		else
			zone.pixelVisual:Destroy()
		end
	end

	self.zones[p.id] = nil

	if not p.triggered then
		return
	end

	local matchView = self.matchView

	if not zone.enemy and matchView.enemies and matchView.enemies.noteBlast then
		matchView.enemies:noteBlast(zone.x, zone.y, zone.radius, 0, zone.look)
	end

	local effects = matchView.effects

	local volumeAt = matchView:volumeAt(zone.x, zone.y)
	local v10 = v9[zone.look] or zone.sound == "Explosion" and 1 or zone.sound and 0.4 or 0

	if volumeAt > 0.3 and v10 > 0 then
		Haptics.play("boom", v10 * volumeAt * volumeAt)
	end

	if zone.look == "slam" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:ring(zone.x, zone.y, zone.radius, color4)
		effects:ring(zone.x, zone.y, zone.radius * 0.55, color4)
		effects:dust(zone.x, zone.y + 10, zone.radius * 1.8, color4)
		effects:gibs(zone.x, zone.y, v3, 6, 1)

		if Sounds.has("LeaperLand") then
			Sounds.play("LeaperLand", volumeAt2)
		else
			Sounds.play("MechStep", volumeAt2, 0.7)
		end

		matchView:shake(8.399999999999999 * volumeAt2)
	elseif zone.look == "anchor" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		local fx = matchView.pixel and matchView.pixel.fx
		effects:ring(zone.x, zone.y, zone.radius, zone.color)

		if not (fx and fx.sprites:get("fx_anchor_drop") and fx:play("fx_anchor_drop", zone.x, zone.y, {
			z = 4
		})) then
			effects:ring(zone.x, zone.y, zone.radius * 0.55, color4)
			effects:dust(zone.x, zone.y + 8, zone.radius * 1.4, color4)
			effects:gibs(zone.x, zone.y, v3, 4, 0.8)
		end

		matchView.bullets:endNear(zone.x, zone.y, 170)
		Sounds.play(zone.sound or "AbomSmash", volumeAt2 * 0.7, 1.1)
		matchView:shake(4.199999999999999 * volumeAt2)
	elseif zone.look == "shockwave" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:ring(zone.x, zone.y, zone.radius, zone.color)
		effects:ring(zone.x, zone.y, zone.radius * 0.6, zone.color)
		effects:burst(zone.x, zone.y, zone.radius * 0.35, zone.color)
		Sounds.play(zone.sound or "Shockwave", volumeAt2)
		matchView:shake(7 * volumeAt2)
	elseif zone.look == "grenade" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, zone.color)
		effects:ring(zone.x, zone.y, zone.radius, zone.color)
		effects:gibs(zone.x, zone.y, v, 5, 0.8)
		Sounds.play(zone.sound or "Explosion", volumeAt2 * 0.8)
		matchView:shake(6 * volumeAt2)
	elseif zone.look == "soul" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, zone.color)
		effects:ring(zone.x, zone.y, zone.radius, zone.color)
		effects:ring(zone.x, zone.y, zone.radius * 0.55, color3)
		effects:gibs(zone.x, zone.y, v2, 6, 0.9)
		effects:soulBurst(zone.x, zone.y - 10, zone.radius, 5)
		matchView.bullets:endNear(zone.x, zone.y, 170)
		Sounds.play(zone.sound or "Explosion", volumeAt2 * 0.9)
		matchView:shake(7.199999999999999 * volumeAt2)
	elseif zone.look == "wraith" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)

		local now = os.clock()
		self.wraithChain = not (now - self.wraithAt <= 0.3) and 0 or self.wraithChain + 1
		self.wraithAt = now

		local v11 = self.wraithChain < 4
		effects:burst(zone.x, zone.y, zone.radius * 0.7, zone.color)
		effects:ring(zone.x, zone.y, zone.radius, zone.color)

		if v11 then
			effects:ring(zone.x, zone.y, zone.radius * 0.5, color3)
			effects:gibs(zone.x, zone.y, v2, 3, 0.7)
			effects:soul(zone.x, zone.y - 10, 22)
		end

		matchView.necro:endWraithNear(zone.x, zone.y, 120)
		local v12 = math.min(self.wraithChain, 10) * 0.035 + 1
		Sounds.play(zone.sound or "WraithBurst", volumeAt2, v12)
		matchView:shake(3 * volumeAt2)
	elseif zone.look == "frost" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, zone.color)
		effects:ring(zone.x, zone.y, zone.radius, zone.color)
		effects:ring(zone.x, zone.y, zone.radius * 0.55, Color3.new(1, 1, 1))
		effects:shards(zone.x, zone.y, zone.radius * 0.3, color2)
		effects:snowBurst(zone.x, zone.y - 10, zone.radius, 8)
		Sounds.play("FrostBurst", volumeAt2)
		matchView:shake(5 * volumeAt2)
	elseif zone.look == "snowball" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, Color3.new(1, 1, 1))
		effects:ring(zone.x, zone.y, zone.radius, Color3.fromRGB(220, 240, 255))
		effects:snowBurst(zone.x, zone.y - 10, zone.radius, 6)
		Sounds.play(zone.sound or "FrostBurst", volumeAt2 * 0.8)
		matchView:shake(3.5999999999999996 * volumeAt2)
	elseif zone.look == "plasma" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, zone.color)
		effects:ring(zone.x, zone.y, zone.radius, zone.color)
		effects:ring(zone.x, zone.y, zone.radius * 0.5, Color3.new(1, 1, 1))
		effects:shards(zone.x, zone.y, zone.radius * 0.35, color5)
		Sounds.play(zone.sound or "PlasmaPop", volumeAt2)
		matchView:shake(2.16 * volumeAt2)
	elseif zone.look == "gas" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:gasPop(zone.x, zone.y, zone.radius)
		effects:ring(zone.x, zone.y, zone.radius, rim)
		Sounds.play("FlaskShatter", volumeAt2)
		matchView:shake(2.5 * volumeAt2)
	elseif zone.look == "gasPop" or zone.look == "gasPopBig" then
		local fx = zone.look == "gasPopBig" and matchView.pixel and matchView.pixel.fx

		if fx then
			fx:play("fx_gas_pop_big", zone.x, zone.y - 10, { z = 4 })
		end

		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		local big = zone.big == true
		effects:gasPop(zone.x, zone.y - 10, zone.radius * (big and 1.5 or 1))

		if big then
			effects:ring(zone.x, zone.y, zone.radius * 1.3, rim)
		end

		local now = os.clock()
		self.gasPopChain = not (now - self.gasPopAt <= 0.25) and 0 or self.gasPopChain + 1
		self.gasPopAt = now
		local v11 = math.min(self.gasPopChain, 10) * 0.04 + 1
		Sounds.play("GasPop", volumeAt2 * (big and 1.4 or 1), v11 * (big and 0.85 or 1))

		matchView:shake((big and 0.4 or 0.15) * 12 * volumeAt2)
	elseif zone.look == "skyBolt" or zone.look == "luckyBolt" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		local v11

		if zone.look == "luckyBolt" then
			v11 = color8
		else
			v11 = color7
		end

		local x = zone.x
		local y = zone.y
		local v12

		if zone.look == "luckyBolt" then
			v12 = color8
		end

		self:skyBolt(x, y, 1, v12)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, Color3.new(1, 1, 1))
		effects:ring(zone.x, zone.y, zone.radius, v11)

		if Sounds.has("ThunderStrike") then
			Sounds.play("ThunderStrike", volumeAt2 * 0.7, 1.25)
		else
			Sounds.play("Shockwave", volumeAt2 * 0.7, 1.6)
		end

		matchView:shake(3.5999999999999996 * volumeAt2)
	elseif zone.look == "boltBig" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		self:skyBolt(zone.x, zone.y, 2)
		effects:burst(zone.x, zone.y, zone.radius * 1.2, Color3.new(1, 1, 1))
		effects:ring(zone.x, zone.y, zone.radius * 1.4, color7)

		if Sounds.has("ThunderStrike") then
			Sounds.play("ThunderStrike", volumeAt2)
		else
			Sounds.play("Shockwave", volumeAt2, 1.2)
		end

		matchView:shake(4.800000000000001 * volumeAt2)
	elseif zone.look == "void" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.7, color15)
		effects:ring(zone.x, zone.y, zone.radius, color14)
		effects:ring(zone.x, zone.y, zone.radius * 0.6, color14)
		effects:gibs(zone.x, zone.y, { color14, color15 }, 6, 1)

		if Sounds.has("VoidBurst") then
			Sounds.play("VoidBurst", volumeAt2)
		else
			Sounds.play("SkullBurst", volumeAt2, 0.8)
		end

		matchView:shake(7.199999999999999 * volumeAt2)
	elseif zone.look == "meteor" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, Color3.fromRGB(255, 150, 50))
		effects:ring(zone.x, zone.y, zone.radius, Color3.fromRGB(255, 190, 90))
		effects:gibs(zone.x, zone.y, v, 8, 1.2)
		effects:splat(zone.x, zone.y + 6, zone.radius * 0.8, color13)
		Sounds.play("Explosion", volumeAt2, 0.75)
		matchView:shake(9.600000000000001 * volumeAt2)
	elseif zone.look == "small" or zone.look == "implosion" then
		local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
		effects:burst(zone.x, zone.y, zone.radius * 0.8, zone.color)
		effects:gibs(zone.x, zone.y, v, 3, 0.7)

		local now = os.clock()
		self.bombletChain = not (now - self.bombletAt <= 0.5) and 0 or self.bombletChain + 1
		self.bombletAt = now
		local v11 = math.min(self.bombletChain, 8) * 0.05 + 1

		Sounds.play(zone.sound or Sounds.has("ChainBlast") and "ChainBlast" or "SmallExplosion", volumeAt2, v11)

		matchView:shake(3.5999999999999996 * volumeAt2)
	else
		effects:burst(zone.x, zone.y, zone.radius * 0.8, zone.color)

		if zone.sound then
			local volumeAt2 = matchView:volumeAt(zone.x, zone.y)
			Sounds.play(zone.sound, volumeAt2)

			if zone.sound == "Explosion" then
				effects:ring(zone.x, zone.y, zone.radius, zone.color)
				effects:gibs(zone.x, zone.y, v, 8, 1)
				matchView:shake(12 * volumeAt2)
			else
				matchView:shake(5 * volumeAt2)
			end
		end
	end
end

function HazardViews:skyBolt(p: number, p2: number, scale: number, color18: Color3?)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if fx and fx:play("fx_bolt_sky", p, p2, { scale = scale, z = 8, color = color18 }) then
		return
	end

	local v10 = {}

	for i = 0, 6 do
		table.insert(v10, p + ((i == 0 or i == 6) and 0 or (math.random() - 0.5) * 2 * scale * 16))
		table.insert(v10, p2 - (scale * 0.5 + 0.5) * 230 * (1 - i / 6))
	end

	local effects = self.matchView.effects

	for i = 1, #v10 - 3, 2 do
		local v11 = v10[i]
		local v12 = v10[i + 1]
		local v13 = v10[i + 2]
		local v14 = v10[i + 3]

		if scale > 1 then
			effects:arcPiece(v11, v12, v13, v14, Color3.new(1, 1, 1), 8, 0.22)
		end

		effects:arcPiece(v11, v12, v13, v14, color18 or color7, scale > 1 and 4 or 5, scale > 1 and 0.3 or 0.18)
	end
end

function HazardViews:artScale(p: number, p2: number)
	return (math.max(1, (math.round(p2 / (p * self.matchView.pixel.unit)))))
end

function HazardViews:meteorFall(data)
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	local sprite = fx
		and fx:play("fx_meteor", data.x + vector2.X, data.y + vector2.Y, {
			loop = true,
			scale = 2,
			z = 9
		})

	if sprite then
		local unit = self.matchView.pixel.unit
		local flatGlow = PixelUi.flatGlow(unit, {
			Position = UDim2.fromScale(math.round(data.x / unit) * unit, math.round(data.y / unit) * unit),
			Size = UDim2.fromOffset(0, 0),
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = 0.55,
			ZIndex = 3,
			Parent = self.telegraphLayer
		}, false, 3)

		table.insert(self.meteors, {
			shadow = flatGlow,
			shadowRadius = data.radius * 0.55,
			sprite = sprite,
			toX = data.x,
			toY = data.y,
			timeLeft = data.delay,
			duration = math.max(data.delay, 0.001)
		})

		self:meteorSound(data)
	else
		local v10 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(data.x + vector2.X, data.y + vector2.Y),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 8,
			Parent = self.matchView.view.layers.Effects
		})

		local tongue = Flames.tongue(v10, -17, -20.4, 37.400000000000006, 61.2, 1, 3)
		local parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = color12,
			ZIndex = 9,
			Parent = v10
		})

		Create("UICorner", { CornerRadius = UDim.new(0.35, 0), Parent = parent })
		Create("UIStroke", { Color = Color3.fromRGB(255, 140, 40), Thickness = 3, Parent = parent })
		table.insert(self.meteors, {
			group = v10,
			tongue = tongue,
			toX = data.x,
			toY = data.y,
			timeLeft = data.delay,
			duration = math.max(data.delay, 0.001)
		})

		self:meteorSound(data)
	end
end

function HazardViews:meteorSound(p)
	local volumeAt = self.matchView:volumeAt(p.x, p.y)

	if Sounds.has("MeteorFall") then
		Sounds.play("MeteorFall", volumeAt)
	else
		Sounds.play("JetJump", volumeAt, 0.6)
	end
end

function HazardViews:onPull(data)
	local count = 0
	local v10 = nil

	for _, pullView in self.pullViews do
		if not (pullView.slot == data.slot and pullView.timeLeft > 0) then
			continue
		end

		count += 1

		if not v10 or pullView.age > v10.age then
			v10 = pullView
		end
	end

	if v10 and Cards.maxPulls <= count then
		v10.timeLeft = 0
	end

	if v6 <= #self.pullViews then
		return
	end

	local r = data.r
	local v11 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(data.x, data.y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = self.telegraphLayer
	})

	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local v12 = {
		slot = data.slot,
		group = v11,
		timeLeft = data.time,
		age = 0,
		x = data.x,
		y = data.y,
		loops = -1
	}

	if fx and data.kind ~= "blackhole" and self.matchView.pixel.sprites:get("fx_pull_ring") then
		v12.ringScale = self:artScale(25, r * 2)
		table.insert(self.pullViews, v12)
	else
		if data.kind == "blackhole" and Sounds.has("BlackHole") then
			Sounds.play("BlackHole", self.matchView:volumeAt(data.x, data.y))
		end

		if data.kind == "blackhole" and fx and self.matchView.pixel.sprites:get("fx_suck_streak") then
			v12.streaks = {}

			for i = 0, 7 do
				local v13 = i * 360 / 8
				local rotation = (v13 + 180) % 360
				local v14 = i % 2 == 1
				local x = data.x
				local y = data.y

				if v14 then
					rotation -= 45
				end

				local entry = fx:play(v14 and "fx_suck_streak_diag" or "fx_suck_streak", x, y, {
					loop = true,
					z = 6,
					rotation = rotation
				})

				if entry then
					table.insert(v12.streaks, {
						entry = entry,
						dx = math.cos((math.rad(v13))) * r,
						dy = math.sin((math.rad(v13))) * r * 0.7,
						offset = i / 8
					})
				end
			end
		end

		if data.kind == "blackhole" then
			v12.sprite = fx and fx:play("fx_blackhole", data.x, data.y, {
				loop = true,
				layer = "Aura",
				z = 6,
				scale = self:artScale(36, r * 0.45 * 2)
			})
		end

		if data.kind == "blackhole" and not v12.sprite then
			local parent = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(r * 0.45, r * 0.45 * 0.7),
				BackgroundColor3 = color10,
				BackgroundTransparency = 0.1,
				ZIndex = 6,
				Parent = v11
			})

			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = parent })
			Create("UIStroke", { Color = color9, Thickness = 4, Parent = parent })
		end

		if data.kind == "blackhole" and self.matchView.pixel then
			local unit = self.matchView.pixel.unit
			local v13 = unit * math.max(1, (math.ceil(r * 2 / unit / 48)))
			local v14 = math.max(4, (math.round(r * 2 / v13)))
			local v15 = math.max(4, (math.round(r * 2 * 0.7 / v13)))
			v11.Position = UDim2.fromScale(math.round(data.x / unit) * unit, math.round(data.y / unit) * unit)
			v11.Size = UDim2.fromScale(v14 * v13, v15 * v13)
			local function ellipse(p: number, p2: number, p3: number)
				local v16 = math.max(4, v14 - math.round(v14 * (1 - p) / 2) * 2)
				local v17 = math.max(4, v15 - math.round(v15 * (1 - p) / 2) * 2)
				local ellipse2 = PixelUi.ellipse(v11, v16, v17, color9, color9, v13, p3, 1, p2)
				ellipse2.AnchorPoint = Vector2.new(0.5, 0.5)
				ellipse2.Position = UDim2.fromScale(0.5, 0.5)
				ellipse2.Size = UDim2.fromScale(v16 / v14, v17 / v15)
				return ellipse2
			end

			ellipse(1, 0.2, 5)
			v12.pulses = {}

			for _, v16 in v7 do
				local v17 = ellipse(v16, 0.45, 5)
				v17.Position = udim
				table.insert(v12.pulses, v17)
			end

			v12.pulse = 0
			table.insert(self.pullViews, v12)
		else
			local parent = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(r * 2, r * 2 * 0.7),
				BackgroundTransparency = 1,
				ZIndex = 5,
				Parent = v11
			})

			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = parent })
			v12.stroke = Create("UIStroke", {
				Color = color9,
				Thickness = 3,
				Transparency = 0.2,
				Parent = parent
			})
			v12.scale = Create("UIScale", { Parent = parent })
			table.insert(self.pullViews, v12)
		end
	end
end

function HazardViews:onTrail(data)
	if v5 <= #self.trails then
		return
	end

	if Sounds.has("FireStep") then
		Sounds.play("FireStep", self.matchView:volumeAt(data.x, data.y))
	end

	local radius = data.radius
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local v10 = self.matchView.pixel and self.matchView.pixel.sprites:get("fx_fire_trail") and "fx_fire_trail"
		or "fx_fire"

	if fx and self.matchView.pixel.sprites:get(v10) then
		if #self.trails >= 24 then
			return
		end

		local sprite = fx:play(v10, data.x, data.y + radius * 0.3, {
			loop = true,
			layer = "Aura",
			z = 5,
			scale = self:artScale(v10 == "fx_fire_trail" and 14 or 15, radius * 1.4)
		})

		if sprite then
			table.insert(self.trails, { sprite = sprite, timeLeft = data.duration })
		end
	else
		local v11 = Create("Frame", {
			Position = UDim2.fromScale(data.x, data.y),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = self.telegraphLayer
		})

		local scale = Create("UIScale", { Parent = v11 })
		local tongue = Flames.tongue(v11, 0, 0, radius * 0.9, radius * 0.9 * 1.3, 8, 2)
		table.insert(self.trails, {
			group = v11,
			scale = scale,
			tongue = tongue,
			timeLeft = data.duration
		})
	end
end

local color18 = Color3.fromRGB(255, 140, 50)
local v10 = { 2.6, 2 }

function HazardViews:onPool(data)
	if data.look == "trail" then
		self:onTrail(data)
		return
	end

	local telegraphLayer = self.telegraphLayer
	local radius = data.radius
	local pixel = self.matchView.pixel
	local position

	if pixel then
		position = UDim2.fromScale(
			math.round(data.x / pixel.unit) * pixel.unit,
			math.round(data.y / pixel.unit) * pixel.unit
		)
	else
		position = UDim2.fromScale(data.x, data.y)
	end

	local v11 = Create("Frame", {
		Position = position,
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = telegraphLayer
	})

	local scale = nil
	local glow = nil
	local scorch = nil
	local ember = nil
	local neon = nil

	if pixel then
		scorch = PixelUi.flatGlow(pixel.unit, {
			Size = UDim2.fromOffset(radius * 2, radius * 1.5),
			ImageColor3 = color6,
			ImageTransparency = 0.45,
			ZIndex = 1,
			Parent = v11
		}, false, 4)

		ember = PixelUi.flatGlow(pixel.unit, {
			Size = UDim2.fromOffset(radius * 2 * 0.6, radius * 1.5 * 0.6),
			ImageColor3 = color16,
			ImageTransparency = 0.55,
			ZIndex = 2,
			Parent = v11
		}, false, 4)

		neon = Glow.attach(v11, "firePool", 1, color18)

		if neon then
			neon.Size = UDim2.fromOffset(radius * v10[1], radius * v10[2])
			neon.ZIndex = 2
		end
	else
		scale = Create("UIScale", { Parent = v11 })
		Shapes.circle(v11, 0, 0, radius * 2, radius * 1.5, color6, { transparency = 0.45, z = 1 })
		glow = Fx.glow(telegraphLayer, data.x, data.y, radius * 3, radius * 2.4, Flames.COLORS.glow, 0.4, 3)
	end

	local tongues = {}

	if self.poolFlames < 10 then
		self.poolFlames += 1

		for k, v12 in v4 do
			local v13 = v12[3]
			table.insert(
				tongues,
				Flames.tongue(
					v11,
					v12[1] * radius,
					v12[2] * radius,
					radius * 0.44 * v13,
					radius * 0.6 * v13,
					k * 8,
					v13 >= 0.9 and 3 or 2
				)
			)
		end
	end

	table.insert(self.pools, {
		group = v11,
		scale = scale,
		glow = glow,
		scorch = scorch,
		ember = ember,
		neon = neon,
		radius = radius,
		phase = math.random() * 10,
		tongues = tongues,
		timeLeft = data.duration
	})
end

local color19 = Color3.fromRGB(58, 64, 80)
local v11 = { Color3.fromRGB(240, 220, 90), Color3.fromRGB(150, 230, 120), Color3.fromRGB(140, 190, 255) }

HazardViews.OIL_SLOW = 0.25

function HazardViews:onOil(data)
	self.oils = self.oils or {}
	local oil = self.oils[data.id]

	if oil then
		oil.timeLeft = data.duration
		return
	end

	local pixel = self.matchView.pixel
	local v12 = not pixel and 1 or pixel.unit
	local radius = data.radius
	local v13 = Create("Frame", {
		Position = UDim2.fromScale(math.round(data.x / v12) * v12, math.round(data.y / v12) * v12),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = self.telegraphLayer
	})

	local fxOilPool = pixel and pixel.sprites:get("fx_oil_pool")

	if fxOilPool then
		local slot = Sprites.slot(pixel.sprites:holder(v13), 1)
		pixel.sprites:apply(slot, fxOilPool, 1, false, 1, 0, 0)
	elseif pixel then
		PixelUi.flatGlow(pixel.unit, {
			Size = UDim2.fromOffset(radius * 2, radius * 1.3),
			ImageColor3 = color19,
			ImageTransparency = 0.15,
			ZIndex = 1,
			Parent = v13
		}, false, 4)
	else
		Shapes.circle(v13, 0, 0, radius * 2, radius * 1.3, color19, { transparency = 0.15, z = 1 })
	end

	if not fxOilPool then
		for k, backgroundColor in v11 do
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset((k - 2) * radius * 0.28, -radius * 0.12 + k * v12),
				Size = UDim2.fromOffset(radius * 0.5, v12),
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = v13
			})
		end
	end

	self.oils[data.id] = {
		group = v13,
		x = data.x,
		y = data.y,
		radius = radius,
		timeLeft = data.duration
	}
end

function HazardViews.onOilEnd(p, p2)
	local v12 = p.oils and p.oils[p2.id]

	if not v12 then
		return
	end

	if not p2.burned then
		v12.timeLeft = math.min(v12.timeLeft, 0.4)

		return
	end

	v12.group:Destroy()
	p.oils[p2.id] = nil
end

function HazardViews.oilSlowAt(p, p2: number, p3: number): boolean
	if not p.oils then
		return false
	end

	for _, oil in p.oils do
		if oil.timeLeft > 0 and (oil.x - p2) ^ 2 + ((oil.y - p3) / 0.65) ^ 2 <= oil.radius * oil.radius then
			return true
		end
	end

	return false
end

function HazardViews:updateOils(p: number)
	if not self.oils then
		return
	end

	for k, oil in self.oils do
		oil.timeLeft -= p

		if oil.timeLeft <= 0 then
			oil.group:Destroy()
			self.oils[k] = nil
		elseif oil.timeLeft < 0.4 then
			local v12 = 1 - oil.timeLeft / 0.4

			for _, guiObject in oil.group:GetDescendants() do
				if guiObject:IsA("ImageLabel") then
					guiObject.ImageTransparency = math.max(guiObject.ImageTransparency, v12)
				elseif guiObject:IsA("Frame") and guiObject.BackgroundTransparency < 1 then
					guiObject.BackgroundTransparency = math.max(guiObject.BackgroundTransparency, v12)
				end
			end
		end
	end
end

function HazardViews:onCloud(data)
	local pixel = self.matchView.pixel
	local v12 = {
		x = data.x,
		y = data.y,
		radius = data.radius,
		timeLeft = data.duration,
		phase = math.random() * 10,
		bubbleTimer = 0,
		puffTimer = 0
	}

	if self.cloudViews < 10 then
		self.cloudViews += 1
		local radius = data.radius
		local telegraphLayer = self.telegraphLayer

		if pixel then
			local unit = pixel.unit
			local v13 = math.round(data.x / unit) * unit
			local v14 = math.round(data.y / unit) * unit
			local fx = pixel.fx

			local fxGasCloudDark = fx
				and (data.look == "dark" and fx.sprites:get("fx_gas_cloud_dark") or fx.sprites:get("fx_gas_cloud"))
			v12.fillAlpha = fxGasCloudDark and 0.8 or 0.7
			v12.gas = PixelUi.flatGlow(unit, {
				Position = UDim2.fromScale(v13, v14),
				Size = UDim2.fromOffset(radius * 2, radius * 1.5),
				ImageColor3 = gas,
				ImageTransparency = v12.fillAlpha,
				ZIndex = 4,
				Parent = telegraphLayer
			}, false, 4)

			local neon = { glow = Glow.label(telegraphLayer, 3) }

			if Glow.take(neon, "gas") then
				neon.glow.ImageColor3 = gas
				neon.glow.Position = UDim2.fromScale(v13, v14)
				neon.glow.Size = UDim2.fromOffset(radius * v8[1], radius * v8[2])
				neon.glow.ImageTransparency = neon.glowSpec.alpha
			end

			v12.neon = neon

			if fxGasCloudDark then
				local poolFor = fx:poolFor("Aura", "gasCloud")
				local entry = poolFor:acquire()
				entry.holder.ZIndex = 5
				entry.holder.Rotation = 0
				entry.holder.Position = UDim2.fromScale(v13, v14)
				entry.slot.label.ImageColor3 = color17
				entry.slot.label.ImageTransparency = 0
				Sprites.reset(entry.slot)
				v12.ring = {
					pool = poolFor,
					entry = entry,
					sprite = fxGasCloudDark,
					fps = Sprites.fps(fxGasCloudDark, nil, 6),
					scale = math.max(1, (math.round(radius * 2 / (44 * unit)))),
					alpha = -1
				}
			else
				v12.core = PixelUi.flatGlow(unit, {
					Position = UDim2.fromScale(v13, v14),
					Size = UDim2.fromOffset(radius * 1.1, radius * 0.8),
					ImageColor3 = core,
					ImageTransparency = 0.78,
					ZIndex = 5,
					Parent = telegraphLayer
				}, false, 4)
			end
		else
			v12.glow = Fx.glow(telegraphLayer, data.x, data.y, radius * 2.4, radius * 1.9, gas, 0.7, 4)
		end
	end

	self.clouds[data.id] = v12
	Sounds.play("GasCloud", self.matchView:volumeAt(data.x, data.y))
end

function HazardViews.onCloudMove(p, data)
	local cloud = p.clouds[data.id]

	if cloud then
		local x = cloud.x
		local y = cloud.y
		cloud.fromX = x
		cloud.fromY = y
		local x2 = data.x
		local y2 = data.y
		cloud.toX = x2
		cloud.toY = y2
		local moveTime = math.max(0.05, data.time or 0.5)
		cloud.moveAge = 0
		cloud.moveTime = moveTime
	end
end

function HazardViews:placeCloud(data)
	local pixel = self.matchView.pixel
	local v12 = data.x
	local v13 = data.y

	if pixel then
		local unit = pixel.unit
		v12 = math.round(v12 / unit) * unit
		v13 = math.round(v13 / unit) * unit
	end

	local udim3 = UDim2.fromScale(v12, v13)

	for _, v14 in { data.gas, data.core, data.glow } do
		v14.Position = udim3
	end

	if data.neon and data.neon.glow then
		data.neon.glow.Position = udim3
	end

	if data.ring then
		data.ring.entry.holder.Position = udim3
	end
end

function HazardViews.onCloudEnd(p, p2)
	local cloud = p.clouds[p2.id]

	if cloud then
		cloud.timeLeft = math.min(cloud.timeLeft, p2.fade)
	end
end

function HazardViews:updateClouds(p: number, p2: number)
	local effects = self.matchView.effects
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local fxGasPuff = fx and fx.sprites:get("fx_gas_puff")

	for k, cloud in self.clouds do
		cloud.timeLeft -= p

		if cloud.timeLeft <= 0 then
			if cloud.gas or cloud.glow then
				self.cloudViews -= 1
			end

			for _, v12 in { cloud.gas, cloud.core, cloud.glow } do
				v12:Destroy()
			end

			if cloud.ring then
				cloud.ring.pool:release(cloud.ring.entry)
			end

			if cloud.neon then
				Glow.off(cloud.neon)
				cloud.neon.glow:Destroy()
			end

			self.clouds[k] = nil
		else
			if cloud.toX then
				cloud.moveAge += p
				local v12 = math.min(1, cloud.moveAge / cloud.moveTime)
				cloud.x = cloud.fromX + (cloud.toX - cloud.fromX) * v12
				cloud.y = cloud.fromY + (cloud.toY - cloud.fromY) * v12
				self:placeCloud(cloud)

				if v12 >= 1 then
					cloud.toX = nil
				end
			end

			local v12 = math.clamp(cloud.timeLeft / 1, 0, 1)
			local radius = cloud.radius

			if cloud.gas then
				if not cloud.sized then
					cloud.sized = true
					cloud.gas.Size = UDim2.fromOffset(radius * 2, radius * 1.5)

					if cloud.core then
						cloud.core.Size = UDim2.fromOffset(radius * 1.1, radius * 0.8)
					end
				end

				local v13 = math.round((1 - (1 - cloud.fillAlpha) * v12) / 0.1) * 0.1

				if cloud.alpha ~= v13 then
					cloud.alpha = v13
					cloud.gas.ImageTransparency = v13
					local neon = cloud.neon

					if neon and neon.glowOn then
						neon.glow.ImageTransparency = not Glow.enabled() and 1
							or neon.glowSpec.alpha + (1 - neon.glowSpec.alpha) * (1 - v12)
					end

					if cloud.core then
						cloud.core.ImageTransparency = math.max(v13, 0.78)
					end
				end

				local ring = cloud.ring

				if ring then
					local v14 = math.floor(p2 * ring.fps + cloud.phase) % #ring.sprite.frames + 1
					fx.sprites:apply(ring.entry.slot, ring.sprite, v14, false, ring.scale)
					local v15 = math.round((1 - v12 * 0.75) * 4) / 4

					if ring.alpha ~= v15 then
						ring.alpha = v15
						ring.entry.slot.label.ImageTransparency = v15
					end
				end
			elseif cloud.glow then
				cloud.glow.ImageTransparency = 1 - v12 * 0.30000000000000004
			end

			if fxGasPuff and cloud.gas and v12 >= 1 then
				cloud.puffTimer -= p

				if cloud.puffTimer <= 0 then
					cloud.puffTimer = 0.35 * (0.7 + math.random() * 0.6)
					local v13 = math.random() * 3.141592653589793 * 2
					local v14 = radius * 0.55 * math.sqrt((math.random()))
					fx:play("fx_gas_puff", cloud.x + math.cos(v13) * v14, cloud.y + math.sin(v13) * v14 * 0.7, {
						layer = "Aura",
						z = 6
					})
				end
			end

			cloud.bubbleTimer -= p

			if cloud.bubbleTimer <= 0 and v12 > 0.3 then
				cloud.bubbleTimer = 0.3 * (0.7 + math.random() * 0.6)
				local v13 = math.random() * 3.141592653589793 * 2
				local v14 = radius * 0.7 * math.sqrt((math.random()))

				local v15 = cloud.x + math.cos(v13) * v14
				local v16 = cloud.y + math.sin(v13) * v14 * 0.7
				local v17 = if math.random() < 0.3 then rim else gas
				effects:bubble(v15, v16, v17)
			end
		end
	end
end

function HazardViews:updatePixelPool(state, p: number, p2: number)
	local v12 = math.sin(p2 * 7 + state.phase) * 0.5 + math.sin(p2 * 3.1 + state.phase * 2) * 0.5
	local v13 = math.round((v12 * 0.1 + 0.55 + (1 - p) * 0.44999999999999996) / 0.1) * 0.1

	if state.emberAlpha ~= v13 then
		state.emberAlpha = v13
		state.ember.ImageTransparency = v13

		if state.neon then
			local alpha = Glow.KINDS.firePool.alpha
			state.neon.ImageTransparency = not Glow.enabled() and 1
				or math.min(1, alpha + v12 * 0.06 + (1 - alpha) * (1 - p))
		end
	end

	if p >= 1 then
		return
	end

	local v14 = math.round((1 - p * 0.55) / 0.1) * 0.1

	if state.scorchAlpha ~= v14 then
		state.scorchAlpha = v14
		state.scorch.ImageTransparency = v14
	end
end

function HazardViews:pixelTelegraph(data)
	local unit = self.matchView.pixel.unit
	local length = data.length
	local width = data.width
	local v12 = math.cos(data.angle)
	local v13 = math.sin(data.angle)
	local v14 = math.abs(v12) * length + math.abs(v13) * width
	local v15 = math.abs(v13) * length + math.abs(v12) * width
	local v16 = unit * math.max(1, (math.ceil(math.max(v14, v15) / unit / 100)))
	local v17 = math.max(2, (math.round(v14 / v16)))
	local v18 = math.max(2, (math.round(v15 / v16)))
	local shape = PixelUi.shape(nil, v17, v18, function(p, p2): boolean
		local v19 = (p + 0.5 - v17 / 2) * v16
		local v20 = (p2 + 0.5 - v18 / 2) * v16
		return math.abs(v19 * v12 + v20 * v13) <= length / 2 and math.abs(v20 * v12 - v19 * v13) <= width / 2
	end, color, color, v16, 1, 0.7, 0.35)

	shape.AnchorPoint = Vector2.new(0.5, 0.5)
	shape.Position = UDim2.fromScale(math.round(data.x / unit) * unit, math.round(data.y / unit) * unit)
	shape.Size = UDim2.fromScale(v17 * v16, v18 * v16)
	local children = {}

	for _, child in shape:GetChildren() do
		if child.Name == "Fill" then
			table.insert(children, child)
		end
	end

	shape.Parent = self.telegraphLayer
	return shape, children
end

function HazardViews:onTelegraph(data)
	if self.matchView.pixel then
		local pixelTelegraph, fills = self:pixelTelegraph(data)
		table.insert(self.telegraphs, {
			visual = pixelTelegraph,
			fills = fills,
			timer = data.duration
		})
	else
		local v12 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(data.x, data.y),
			Size = UDim2.fromOffset(data.length, data.width),
			Rotation = math.deg(data.angle),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
			Parent = self.telegraphLayer
		}
		local v13

		if not self.matchView.pixel then
			v13 = Create("UICorner", { CornerRadius = UDim.new(0, 12) })
		end

		local visual = Create("Frame", v12, { v13 })

		table.insert(self.telegraphs, { visual = visual, timer = data.duration })
	end
end

function HazardViews:update(p: number)
	local v12

	if self.matchView.warpScale then
		v12 = p * self.matchView:warpScale()
	else
		v12 = p
	end

	for k, projectile in self.projectiles do
		projectile.x += projectile.velocityX * v12
		projectile.y += projectile.velocityY * v12
		projectile.life -= v12

		if projectile.life <= -0.5 then
			self:releaseProjectile(projectile)
			self.projectiles[k] = nil
		elseif projectile.art then
			self.matchView.pixel.fx:move(projectile.art, projectile.x, projectile.y)
		else
			projectile.visual.Position = UDim2.fromScale(projectile.x, projectile.y)
		end
	end

	for _, zone in self.zones do
		local timer = zone.timer
		local v13 = if zone.enemy then v12 else p
		zone.timer = math.max(0, timer - v13)
		local v14 = 1 - zone.timer / zone.delay

		if zone.visual then
			zone.visual.Fill.Size = UDim2.fromScale(v14, v14)
		elseif zone.pixelFills then
			local pixelStage = math.min(4, (math.floor(v14 * 4 + 1e-6)))

			if pixelStage ~= zone.pixelStage then
				local pixelFills = zone.pixelFills

				if pixelFills[zone.pixelStage] then
					pixelFills[zone.pixelStage].Position = udim
				end

				if pixelFills[pixelStage] then
					pixelFills[pixelStage].Position = udim2
				end

				zone.pixelStage = pixelStage
			end
		end
	end

	local time = self.matchView.time

	if next(self.clouds) then
		self:updateClouds(p, time)
	end

	self:updateOils(p)
	local meteors = self.meteors

	for i = #meteors, 1, -1 do
		local meteor = meteors[i]
		meteor.timeLeft -= p

		if meteor.sprite then
			local fx = self.matchView.pixel.fx

			if meteor.timeLeft <= 0 then
				fx:stop(meteor.sprite)
				meteor.shadow:Destroy()
				meteors[i] = meteors[#meteors]
				meteors[#meteors] = nil
			else
				local v13 = 1 - meteor.timeLeft / meteor.duration
				local v14 = meteor.shadowRadius * 2 * (0.25 + 0.75 * v13)
				meteor.shadow.Size = UDim2.fromOffset(v14, v14 * 0.7)
				fx:move(meteor.sprite, meteor.toX + vector2.X * (1 - v13), meteor.toY + vector2.Y * (1 - v13))
			end
		elseif meteor.timeLeft <= 0 then
			meteor.group:Destroy()
			meteors[i] = meteors[#meteors]
			meteors[#meteors] = nil
		else
			local v13 = 1 - meteor.timeLeft / meteor.duration
			meteor.group.Position = UDim2.fromScale(
				meteor.toX + vector2.X * (1 - v13),
				meteor.toY + vector2.Y * (1 - v13)
			)
			Flames.animate(meteor.tongue, time, 2)
		end
	end

	local pullViews = self.pullViews

	for i = #pullViews, 1, -1 do
		local pullView = pullViews[i]
		pullView.timeLeft -= p
		pullView.age += p

		if pullView.timeLeft <= 0 then
			pullView.group:Destroy()

			if pullView.sprite then
				self.matchView.pixel.fx:stop(pullView.sprite)
			end

			for _, v13 in pullView.streaks or {} do
				self.matchView.pixel.fx:stop(v13.entry)
			end

			pullViews[i] = pullViews[#pullViews]
			pullViews[#pullViews] = nil
		elseif pullView.pulses then
			local fx = self.matchView.pixel.fx

			for _, v13 in pullView.streaks or {} do
				local v14 = 0.85 - 0.6499999999999999 * ((pullView.age / 0.6 + v13.offset) % 1)
				fx:move(v13.entry, pullView.x + v13.dx * v14, pullView.y + v13.dy * v14)
			end

			local pulse = math.floor(pullView.age % 0.5 / 0.5 * #pullView.pulses) + 1

			if pulse ~= pullView.pulse then
				if pullView.pulse > 0 then
					pullView.pulses[pullView.pulse].Position = udim
				end

				pullView.pulse = pulse
				pullView.pulses[pulse].Position = UDim2.fromScale(0.5, 0.5)
			end
		elseif pullView.ringScale then
			local loops = math.floor(pullView.age / 0.5)

			if loops ~= pullView.loops then
				pullView.loops = loops
				local fx = self.matchView.pixel and self.matchView.pixel.fx

				if fx then
					fx:play("fx_pull_ring", pullView.x, pullView.y, {
						layer = "Aura",
						z = 5,
						scale = pullView.ringScale
					})
				end
			end
		else
			local v13 = pullView.age % 0.5 / 0.5
			pullView.scale.Scale = 1 - 0.7 * v13
			pullView.stroke.Transparency = 0.2 + 0.6 * v13
		end
	end

	local trails = self.trails

	for i = #trails, 1, -1 do
		local trail = trails[i]
		trail.timeLeft -= p

		if trail.sprite then
			if trail.timeLeft <= 0 then
				self.matchView.pixel.fx:stop(trail.sprite)
				trails[i] = trails[#trails]
				trails[#trails] = nil
			end
		elseif trail.timeLeft <= 0 then
			trail.group:Destroy()
			trails[i] = trails[#trails]
			trails[#trails] = nil
		else
			trail.scale.Scale = math.clamp(trail.timeLeft / 0.6, 0.2, 1)
			Flames.animate(trail.tongue, time, 1)
		end
	end

	local pools = self.pools

	for i = #pools, 1, -1 do
		local pool = pools[i]
		pool.timeLeft -= p

		if pool.timeLeft <= 0 then
			pool.group:Destroy()

			if pool.glow then
				pool.glow:Destroy()
			end

			if #pool.tongues > 0 then
				self.poolFlames -= 1
			end

			pools[i] = pools[#pools]
			pools[#pools] = nil
		else
			local v13 = math.clamp(pool.timeLeft / 0.6, 0, 1)

			if pool.scorch then
				self:updatePixelPool(pool, v13, time)
			else
				if v13 < 1 then
					pool.scale.Scale = v13 * 0.7 + 0.3
				end

				pool.glow.ImageTransparency = 1 - v13 * 0.4 * (math.sin(time * 9) * 0.1 + 0.9)
			end

			for _, tongue in pool.tongues do
				Flames.animate(tongue, time, 2)
			end
		end
	end

	local telegraphs = self.telegraphs

	for i = #telegraphs, 1, -1 do
		local telegraph = telegraphs[i]
		telegraph.timer -= p

		if telegraph.timer <= 0 then
			telegraph.visual:Destroy()
			table.remove(telegraphs, i)
		else
			local backgroundTransparency = 0.75 - math.abs((math.sin(telegraph.timer * 12))) * 0.2

			if telegraph.fills then
				local v13 = math.round(backgroundTransparency / 0.05) * 0.05

				if telegraph.shown ~= v13 then
					telegraph.shown = v13

					for _, fill in telegraph.fills do
						fill.BackgroundTransparency = v13
					end
				end
			else
				telegraph.visual.BackgroundTransparency = backgroundTransparency
			end
		end
	end
end

return HazardViews