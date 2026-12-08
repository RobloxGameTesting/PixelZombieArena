local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local MechanistMath = require(ReplicatedStorage.Shared.MechanistMath)

local Create = require(script.Parent.Parent.UI.Create)
local Shapes = require(script.Parent.Parent.Shapes)
local Sounds = require(script.Parent.Parent.Sounds)
local Fx = require(script.Parent.Parent.Fx)
local Haptics = require(script.Parent.Parent.Haptics)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local Pool = require(script.Parent.Parent.Util.Pool)
local Effects = require(script.Parent.Parent.Effects)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local LowEnd = require(script.Parent.Parent.LowEnd)
local TileStrip = require(script.Parent.Parent.Pixel.TileStrip)

local MechanistViews = {}
MechanistViews.__index = MechanistViews

local SparkBot = Gear.SparkBot
local SkyMech = Gear.SkyMech

local color = Color3.fromRGB(255, 214, 72)
local color2 = Color3.fromRGB(255, 60, 50)

local color3 = Color3.fromRGB(44, 36, 30)
local color4 = Color3.fromRGB(255, 255, 240)
local color5 = Color3.fromRGB(255, 120, 100)

local color6 = Color3.fromRGB(245, 244, 236)
local color7 = Color3.fromRGB(255, 150, 50)
local color8 = Color3.fromRGB(32, 40, 56)
local color9 = Color3.fromRGB(110, 240, 255)
local color10 = Color3.fromRGB(255, 70, 60)
local color11 = Color3.fromRGB(255, 190, 80)
local color12 = Color3.fromRGB(255, 70, 60)

local v = { 3, 13 }

local color13 = Color3.new(1, 1, 1)

local v2 = {
	{ 60, 11 },
	{ 63, 11 },
	{ 60, 14 },
	{ 63, 14 }
}

local color14 = Color3.fromRGB(255, 45, 45)

local color15 = Color3.fromRGB(255, 120, 60)

local v3 = { 0, -1, -1, 0 }
local v4 = { back = 90, down = 0 }

local v5 = { 1.4, 2.4 }

local color16 = Color3.fromRGB(70, 64, 62)

local v6 = { "legL", "legR", "armR", "body", "armL" }
local v7 = { armL = "shoulderL", armR = "shoulderR", legL = "hipL", legR = "hipR" }

local color17 = Color3.fromRGB(255, 150, 60)

local function frame(parent, p: number, p2: number, p3: number, p4: number, color18: Color3, zIndex: number, p5: number?)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p4),
		BackgroundColor3 = color18,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})

	if p5 then
		Create("UICorner", { CornerRadius = UDim.new(p5, 0), Parent = parent2 })
	end

	return parent2
end

local function outline(parent, thickness: number) -- 4 equivalent calls inferred from this helper
	Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = thickness, Parent = parent })
end

function MechanistViews.new(matchView)
	local object = setmetatable({}, MechanistViews)
	object.matchView = matchView
	object.classes = {}
	object.counts = {}
	object.bots = {}
	object.mechs = {}
	object.zapSoundAt = {}
	object.boltSoundAt = {}
	object.boomSoundAt = 0
	object.bolts = {}
	object.missiles = {}
	object.wrecks = {}
	object.linkAt = {}
	object.links = {}
	local layers = matchView.view.layers
	local sprites = matchView.pixel and matchView.pixel.sprites
	local fxSparkBot = sprites and sprites:get("fx_spark_bot")
	local skyMech = sprites and sprites:get("sky_mech")

	if fxSparkBot then
		object.sprites = sprites
		object.botSprite = fxSparkBot
	end

	if skyMech then
		object.sprites = sprites
		object.mechSprite = skyMech
		object.thrustSprite = sprites:get("fx_skymech_thrust")
	end

	if sprites then
		object.linkSprite = sprites:get("fx_spark_link")
		object.auraSprite = sprites:get("fx_skymech_aura")
		object.thrustLong = sprites:get("fx_skymech_thrust_long")
		local mechParts = {}

		for _, v8 in v6 do
			mechParts[v8] = sprites:get("sky_mech_" .. v8)
		end

		if mechParts.body and mechParts.armL and mechParts.armR and mechParts.legL and mechParts.legR then
			object.sprites = sprites
			object.mechParts = mechParts
			object.thrustSprite = sprites:get("fx_skymech_thrust")
		end
	end

	object.pool = Pool.new(function()
		if fxSparkBot then
			local unit = sprites.unit
			local color18 = Color3.new(0, 0, 0)
			local ellipse = PixelUi.ellipse(
				layers.Marks,
				math.max(4, (math.round(15.399999999999999 / unit))),
				math.max(2, (math.round(5.720000000000001 / unit))),
				color18,
				color18,
				unit,
				1,
				0.7,
				0.7
			)

			ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
			local holder = sprites:holder(layers.Players)
			Glow.attach(holder, "orbLight", 12, color2)
			return { root = holder, shadow = ellipse, slot = Sprites.slot(holder, 1) }
		else
			local root = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(22, 22),
				BackgroundTransparency = 1,
				Parent = layers.Players
			})

			outline(frame(root, 11, 11, 22, 22, color, 2, 0.5), 2) -- inferred equivalent call

			frame(root, 11, 13, 13.64, 7.92, color3, 3, 0.4)
			frame(root, 7, 13, 4, 4, color4, 4, 0.5)
			frame(root, 15, 13, 4, 4, color4, 4, 0.5)
			frame(root, 11, -2, 3, 6, color3, 2)
			frame(root, 11, -5, 5, 5, color5, 3, 0.5)
			Glow.attach(root, "orbLight", 34, color2)
			return {
				root = root,
				shadow = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(15.399999999999999, 5.720000000000001),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0.7,
					BorderSizePixel = 0,
					Parent = layers.Marks
				}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
			}
		end
	end, function(p, visible)
		p.root.Visible = visible
		p.shadow.Visible = visible
	end, function(p)
		p.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		p.shadow.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)
	return object
end

function MechanistViews.setRoster(p, options)
	table.clear(p.classes)

	for _, v8 in options or {} do
		if v8.slot then
			p.classes[v8.slot] = v8.class
		end
	end
end

function MechanistViews.isMechanist(p, p2: number): boolean
	local class = Classes[p.classes[p2] or ""]
	return class ~= nil and table.find(class.gears, "SparkBot") ~= nil
end

function MechanistViews.setSparks(p, p2: number, p3: number)
	p.counts[p2] = p3
end

function MechanistViews:serverNow()
	local matchView = self.matchView
	return matchView.serverTime + (matchView.time - matchView.serverTimeAt)
end

function MechanistViews:redArc(p, p2: number)
	Effects.arc(self.matchView.effects, p, nil, color2, p2)
end

function MechanistViews.onLaserLock(p, data)
	local list = data.list
	local structures = p.matchView.structures

	if typeof(list) ~= "table" or not structures then
		return
	end

	local time = p.matchView.time
	local enemies = p.matchView.enemies
	local viewSet = {}
	local viewSet2 = {}

	for i = 1, #list - 1, 2 do
		local view = structures.views[list[i]]
		local item = list[i + 1]

		if not view then
			continue
		end

		viewSet[view] = true

		if item == 0 then
			item = nil
		end

		if view.laserTarget == item then
			continue
		end

		local laserTarget = view.laserTarget
		local v8 = laserTarget and enemies and enemies.views[laserTarget]

		if v8 and item == nil then
			view.laserZap = {
				x = v8.x,
				y = v8.y - (v8.radius or 14) * 0.9,
				footY = v8.y,
				untilTime = time + 0.2
			}

			viewSet2[view] = true
		end

		view.laserTarget = item
		view.laserSince = time
	end

	local zaps = data.zaps

	if typeof(zaps) == "table" then
		for i = 1, #zaps - 3, 4 do
			local view = structures.views[zaps[i]]
			local zap = zaps[i + 1]
			local zap2 = zaps[i + 2]
			local zap3 = zaps[i + 3]

			if not view or viewSet2[view] or typeof(zap) ~= "number" or typeof(zap2) ~= "number" then
				continue
			end

			view.laserZap = {
				x = zap,
				y = zap2 - (tonumber(zap3) or 14) * 0.9,
				footY = zap2,
				untilTime = time + 0.2
			}
		end
	end

	if data.full then
		for _, view in structures.views do
			if view.kind ~= "Laser" or viewSet[view] then
				continue
			end

			view.laserTarget = nil
		end
	end

	local bounce = data.bounce
	local viewSet3 = {}

	if typeof(bounce) == "table" then
		for i = 1, #bounce - 1, 2 do
			local view = structures.views[bounce[i]]

			if not view then
				continue
			end

			viewSet3[view] = true
			local bounceTarget

			if bounce[i + 1] ~= 0 then
				bounceTarget = bounce[i + 1]
			end

			if view.bounceTarget == bounceTarget then
				continue
			end

			view.bounceTarget = bounceTarget
			view.bounceSince = time
		end
	end

	if data.full then
		for _, view in structures.views do
			if view.kind ~= "Laser" or viewSet3[view] then
				continue
			end

			view.bounceTarget = nil
		end
	end
end

function MechanistViews.onSparkUp(p, p2)
	local matchView = p.matchView
	local view = matchView.players:getView(p2.slot)

	if not view then
		return
	end

	matchView.effects:ring(view.x, view.y, (matchView:gearDefFor(p2.slot, "SparkBot") or SparkBot).orbit, color)
	Sounds.play("MechPowerUp", matchView:volumeAt(view.x, view.y) * 0.5, 1.7)
end

function MechanistViews:onSparkZap(p)
	local matchView = self.matchView
	local points = p.points

	if typeof(points) ~= "table" then
		return
	end

	local effects = matchView.effects
	local bot = self.bots[p.slot]
	local fx = matchView.pixel and matchView.pixel.fx

	local v8 = matchView.otherFx == nil or matchView.otherFx:keep(p.slot, "gear")

	for i = 1, #points - 3, 4 do
		local point = points[i]
		local point2 = points[i + 1]
		local point3 = points[i + 2]
		local point4 = points[i + 3]
		local v9 = point2 - 14
		local v10 = math.atan2(point4 - 14 - v9, point3 - point)

		if v8 then
			if fx and fx:play("fx_spark_zap", point, v9, {
				rotation = math.deg(v10),
				life = 0.25,
				z = 8
			}) then
				fx:play("fx_spark_hit", point3, point4 - 14, { z = 8 })
			else
				self:redArc({
					point,
					v9,
					point3,
					point4 - 14
				}, 5)
			end

			effects:sparks(point, v9, v10 + 3.141592653589793, color5, 2)
			effects:sparks(point3, point4 - 14, v10, color2, 3)
		end

		if not (bot and self.botSprite) then
			continue
		end

		local v11 = 1e999
		local v12 = nil

		for _, v13 in bot do
			local v14 = ((v13.x or 0) - point) ^ 2 + ((v13.y or 0) - point2) ^ 2

			if not (v14 < v11) then
				continue
			end

			v12 = v13
			v11 = v14
		end

		if v12 then
			v12.ramUntil = matchView.time + 0.16
		end
	end

	local time = matchView.time

	if time - (self.zapSoundAt[p.slot] or -1e999) >= 0.12 and #points >= 2 then
		self.zapSoundAt[p.slot] = time
		Sounds.play("MechSparkZap", matchView:volumeAt(points[1], points[2]), 1 + math.random() * 0.13)
	end
end

function MechanistViews:onSparkPop(p)
	local links = p.links

	if typeof(links) ~= "table" then
		return
	end

	local matchView = self.matchView

	if matchView.otherFx and not matchView.otherFx:keep(p.slot, "gear") then
		return
	end

	local effects = matchView.effects
	local time = matchView.time

	if self.splashFrameAt ~= time then
		self.splashFrameAt = time
		self.splashFrameCount = 0
	end

	local v8 = LowEnd.low() and 12 or 24
	local view = matchView.view
	local visibleSize, v9 = view:getVisibleSize()
	local v10 = view.cameraX - visibleSize / 2 - 60
	local v11 = view.cameraX + visibleSize / 2 + 60
	local v12 = view.cameraY - v9 / 2 - 60
	local v13 = view.cameraY + v9 / 2 + 60
	local v14 = nil
	local v15 = nil

	for i = 1, #links - 3, 4 do
		if v8 <= self.splashFrameCount then
			break
		end

		local link = links[i]
		local v16 = links[i + 1] - 14
		local link2 = links[i + 2]
		local v17 = links[i + 3] - 14

		if
			math.max(link, link2) < v10
			or v11 < math.min(link, link2)
			or math.max(v16, v17) < v12
			or v13 < math.min(v16, v17)
		then
			continue
		end

		self.splashFrameCount += 1

		if link ~= v14 or v16 ~= v15 then
			local vector2 = Vector2.new(20, 20)
			effects:shape(effects.ringPool, link, v16, vector2, vector2 * 2.2, {
				color = color2,
				duration = 0.2,
				ring = true,
				transparency = 0.5
			})
			v15 = v16
			v14 = link
		end

		local v18 = link2 - link
		local v19 = v17 - v16
		local v20 = math.sqrt(v18 * v18 + v19 * v19)

		if not (v20 >= 1) then
			continue
		end

		local v21 = -v19 / v20
		local v22 = v18 / v20
		local v23 = v16
		local v24 = link

		for j = 1, 3 do
			local v25 = j / 3
			local v26 = link + v18 * v25
			local v27 = v16 + v19 * v25

			if j < 3 then
				local v28 = (math.random() * 2 - 1) * v20 * 0.22
				v26 += v21 * v28
				v27 += v22 * v28
			end

			effects:arcPiece(v24, v23, v26, v27, color2, 3, 0.18)
			v23 = v27
			v24 = v26
		end
	end
end

function MechanistViews:createPixelMech(slot3: number, drawX: number, drawY: number)
	local layers = self.matchView.view.layers
	local sprites = self.sprites
	local mechSprite = self.mechSprite
	local unit = sprites.unit
	local holder = sprites:holder(layers.Players)
	local slot = Sprites.slot(holder, 2)
	sprites:apply(slot, mechSprite, 1)
	local v8 = math.round(mechSprite.anchor[1])
	local v9 = math.round(mechSprite.anchor[2])
	local points = mechSprite.points or {}
	local thrusters = {}
	local thrustSprite = self.thrustSprite

	if thrustSprite then
		for k, v10 in points.thrusters or {} do
			local v11 = (points.thrusterDir or {})[k] or "down"
			local frame2 = Instance.new("Frame")
			frame2.Size = UDim2.fromOffset(0, 0)
			frame2.BackgroundTransparency = 1
			frame2.Position = UDim2.fromOffset(v10[1] - v8, v10[2] - v9)
			frame2.Rotation = v4[v11] or 0
			frame2.ZIndex = 1
			frame2.Parent = holder
			local slot2 = Sprites.slot(frame2, 1)
			sprites:apply(slot2, thrustSprite, 1)
			Glow.attach(frame2, "mechThrust", 12, color15, 0, 4)
			table.insert(thrusters, {
				axis = frame2,
				slot = slot2,
				x = v10[1] - v8,
				y = v10[2] - v9,
				phase = k,
				rotation = frame2.Rotation
			})
		end
	end

	local glow = Glow.attach(holder, "orbLight", 44, color7)
	local color18 = Color3.new(0, 0, 0)
	local ellipse = PixelUi.ellipse(
		layers.Marks,
		math.max(6, (math.round(43.2 / unit))),
		math.max(2, (math.round(14 / unit))),
		color18,
		color18,
		unit,
		1,
		0.72,
		0.72
	)

	ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
	local function muzzle(p: string, p2: number) -- 2 equivalent calls inferred from this helper
		local point = points[p]

		if point then
			return (point[1] - v8) * unit, (point[2] - v9) * unit
		end

		return p2 * unit, -v9 * 0.6 * unit
	end

	local v10, v11 = muzzle("muzzleL", -v8 * 0.5) -- inferred equivalent call
	local v12, v13 = muzzle("muzzleR", v8 * 0.5) -- inferred equivalent call
	local pods = {}

	for _, v14 in points.pods or v2 do
		table.insert(pods, { (v14[1] - v8) * unit, (v14[2] - v9) * unit })
	end

	return {
		slot = slot3,
		pixel = true,
		glow = glow,
		root = holder,
		bodySlot = slot,
		thrusters = thrusters,
		shadow = ellipse,
		muzzles = {
			{ v10, v11 },
			{ v12, v13 }
		},
		pods = pods,
		x = drawX,
		y = drawY,
		drawX = drawX,
		drawY = drawY
	}
end

local function anchorPx(p) -- 3 equivalent calls inferred from this helper
	return math.round(p.anchor[1]), (math.round(p.anchor[2]))
end

function MechanistViews:createRigMech(slot2: number, drawX: number, drawY: number)
	local layers = self.matchView.view.layers
	local sprites = self.sprites
	local mechParts = self.mechParts
	local unit = sprites.unit
	local holder = sprites:holder(layers.Players)
	local body = mechParts.body
	local v8, v9 = anchorPx(body) -- inferred equivalent call
	local points = body.points or {}
	local function rel(list) -- 2 equivalent calls inferred from this helper
		if list then
			return list[1] - v8, list[2] - v9
		end

		return 0, 0
	end

	local rig = {}

	for k, v10 in v6 do
		local mechPart = mechParts[v10]
		local frame2 = Instance.new("Frame")
		frame2.Size = UDim2.fromOffset(0, 0)
		frame2.BackgroundTransparency = 1
		frame2.ZIndex = k * 2
		local v11, v12

		if v10 == "body" then
			v11 = 0
			v12 = 0
		else
			local point = points[v7[v10]]

			if point then
				v11 = point[1] - v8
				v12 = point[2] - v9
			else
				v11 = 0
				v12 = 0
			end
		end

		frame2.Position = UDim2.fromOffset(v11, v12)
		frame2.Parent = holder
		local slot = Sprites.slot(frame2, 2)
		sprites:apply(slot, mechPart, 1)
		local v13, v14 = anchorPx(mechPart) -- inferred equivalent call
		local points2 = mechPart.points or {}
		local v15 = {
			axis = frame2,
			slot = slot,
			sprite = mechPart,
			x = v11,
			y = v12,
			angle = 0
		}

		if points2.muzzle then
			local muzzleX = points2.muzzle[1] - v13
			local muzzleY = points2.muzzle[2] - v14
			v15.muzzleX = muzzleX
			v15.muzzleY = muzzleY
			v15.rest = math.atan2(muzzleY, muzzleX)
		end

		rig[v10] = v15
	end

	local thrusters = {}
	local thrustSprite = self.thrustSprite
	local function addThruster(p, p2: number, p3: number, rotation: number, phase: number)
		if not thrustSprite then
			return
		end

		local frame2 = Instance.new("Frame")
		frame2.Size = UDim2.fromOffset(0, 0)
		frame2.BackgroundTransparency = 1
		frame2.Position = UDim2.fromOffset(p2, p3)
		frame2.Rotation = rotation
		frame2.ZIndex = 1
		frame2.Parent = p.axis
		local slot = Sprites.slot(frame2, 1)
		sprites:apply(slot, thrustSprite, 1)
		Glow.attach(frame2, "mechThrust", 12, color15, 0, 4)
		table.insert(thrusters, {
			axis = frame2,
			slot = slot,
			x = p2,
			y = p3,
			phase = phase,
			rotation = rotation
		})
	end

	if points.thrusterBack then
		local v10, v11 = rel(points.thrusterBack) -- inferred equivalent call
		addThruster(rig.body, v10, v11, 90, 1)
	end

	for k, v10 in { "legL", "legR" } do
		local v11 = rig[v10]
		local points2 = v11.sprite.points or {}

		if not points2.thruster then
			continue
		end

		local v12, v13 = anchorPx(v11.sprite) -- inferred equivalent call
		addThruster(v11, points2.thruster[1] - v12, points2.thruster[2] - v13, 0, k + 1)
	end

	local pods = {}
	local v10 = points.pods

	if not v10 then
		local v11 = {}

		if points["pod" .. 1] then
			table.insert(v11, points["pod" .. 1])
		end

		if points["pod" .. 2] then
			table.insert(v11, points["pod" .. 2])
		end

		if points["pod" .. 3] then
			table.insert(v11, points["pod" .. 3])
		end

		if points["pod" .. 4] then
			table.insert(v11, points["pod" .. 4])
		end

		v10 = #v11 == 0 and points.pod and { points.pod } or v11
	end

	for _, v11 in v10 do
		local v12, v13 = rel(v11) -- inferred equivalent call
		table.insert(pods, { v12 * unit, v13 * unit })
	end

	local glow = Glow.attach(holder, "orbLight", 44, color7)
	local color18 = Color3.new(0, 0, 0)
	local v11 = body.frames[1][3] or 40
	local ellipse = PixelUi.ellipse(
		layers.Marks,
		math.max(6, (math.round(v11 * 0.7))),
		math.max(2, (math.round(14 / unit))),
		color18,
		color18,
		unit,
		1,
		0.72,
		0.72
	)

	ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
	return {
		slot = slot2,
		pixel = true,
		glow = glow,
		rig = rig,
		root = holder,
		thrusters = thrusters,
		shadow = ellipse,
		pods = pods,
		armKick = { 0, 0 },
		aimUntil = 0,
		x = drawX,
		y = drawY,
		drawX = drawX,
		drawY = drawY
	}
end

function MechanistViews:rigAim(data, data2, p: number, p2: number)
	local unit = self.sprites.unit
	local drawX = data.drawX
	local v8

	if data.faceLeft then
		v8 = -data2.x
	else
		v8 = data2.x
	end

	local v9 = drawX + v8 * unit
	local v10 = data.drawY + data2.y * unit
	local v11 = p - v9
	local v12 = p2 - v10

	if data.faceLeft then
		v11 = -v11
	end

	return (math.clamp(
		math.deg((math.atan2(v12, v11) - data2.rest + 3.141592653589793) % 6.283185307179586 - 3.141592653589793),
		-55,
		55
	))
end

function MechanistViews:rigMuzzle(data, p: number)
	local unit = self.sprites.unit
	local v8 = data.rig[p == 2 and "armR" or "armL"]
	local drawAngle = math.rad(v8.drawAngle or v8.angle)
	local muzzleX = v8.muzzleX or 0
	local muzzleY = v8.muzzleY or 0
	local v9 = muzzleX * math.cos(drawAngle) - muzzleY * math.sin(drawAngle)
	local v10 = muzzleX * math.sin(drawAngle) + muzzleY * math.cos(drawAngle)
	local drawX = v8.drawX or v8.x
	local drawY = v8.drawY or v8.y
	local v11 = drawX + v9
	local v12 = drawY + v10
	local drawX2 = data.drawX

	if data.faceLeft then
		v11 = -v11
	end

	return drawX2 + v11 * unit, data.drawY + v12 * unit
end

function MechanistViews:paintRigMech(state, paintAt: number, p: number, flag: boolean, flag2: boolean?)
	local sprites = self.sprites
	local unit = sprites.unit
	local v8 = math.clamp(paintAt - (state.paintAt or paintAt), 0, 0.1)
	state.paintAt = paintAt
	local faceLeft = state.faceLeft == true
	local v9 = faceLeft and -1 or 1
	local v10 = paintAt - (state.startAt or paintAt)

	local v11 = 1 - math.clamp((paintAt - (state.pushAt or -1e999)) / 0.08, 0, 1)
	local v12, v13

	if v11 > 0 then
		v12 = (state.pushDX or 0) * v11
		v13 = (state.pushDY or 0) * v11
	else
		v12 = 0
		v13 = 0
	end

	local v14 = 1 - math.clamp((paintAt - (state.salvoAt or -1e999)) / 0.45, 0, 1)
	local v15 = math.sin(v14 * 3.141592653589793) * 3 * unit
	local snapped = sprites:snap(state.x + v12 * unit)
	local snapped2 = sprites:snap(state.y - p + v13 * unit - v15)
	state.drawX = snapped
	state.drawY = snapped2
	state.root.Position = UDim2.fromScale(snapped, snapped2)
	local v16 = math.clamp((state.vx or 0) * v9 / 140, -1, 1)
	local v17 = (state.rotation or 0) + v16 * 6 * v9 + v14 * 6 * v9
	state.root.Rotation = math.round(v17 / 2) * 2
	state.root.ZIndex = Shapes.depth(state.y)
	state.shadow.Position = UDim2.fromScale(sprites:snap(state.x), sprites:snap(state.y))
	local v18 = math.clamp(p / math.max(1, state.hover), 0, 1.3)
	local shadowScaler = state.shadowScaler

	if not shadowScaler then
		shadowScaler = Instance.new("UIScale")
		shadowScaler.Parent = state.shadow
		state.shadowScaler = shadowScaler
	end

	shadowScaler.Scale = math.round((1.15 - v18 * 0.45) * 10) / 10

	local v19 = not flag2 and 0
		or math.clamp((paintAt - (state.fallAt or paintAt)) / math.max(0.05, state.fallTime or 0.6), 0, 1)

	local function frameOf(p2: string): number
		if flag2 then
			return if v19 < 0.5 then 6 else 7
		elseif flag then
			if math.floor(paintAt * 14) % 2 == 0 then
				return 4
			end

			return 5
		else
			if state.preOn then
				return 5
			end

			if p2 == "armL" or p2 == "armR" then
				local v20 = p2 == "armR" and 2 or 1

				if paintAt - (state.armKick[v20] or 0) < 0.1 then
					return 3
				end

				return 1
			else
				if p2 ~= "body" then
					return 1
				end

				local fireUntil = state.fireUntil or 0

				if paintAt < fireUntil then
					return 3
				end

				return if v10 % 2.2 < 0.14 then 2 else 1
			end
		end
	end

	for _, v20 in v6 do
		local v21 = state.rig[v20]
		local drawAngle = 0
		local x = v21.x
		local y = v21.y

		if v20 == "armL" or v20 == "armR" then
			local v22 = v20 == "armR" and 2 or 1
			local v23

			if state.diving then
				v23 = math.sin(paintAt * 26 * 0.9 + v22 * 1.7) * 22 * 0.35
			elseif flag2 then
				v23 = math.sin(paintAt * 26 * 0.9 + v22 * 1.7) * 22
			elseif paintAt < state.aimUntil and state.aimX then
				v23 = self:rigAim(state, v21, state.aimX, state.aimY)
			else
				v23 = math.sin(v10 * 2.4 + v22) * 3
			end

			v21.angle += (v23 - v21.angle) * math.min(1, v8 * 14)
			drawAngle = v21.angle
			local v24 = 1 - math.clamp((paintAt - (state.armKick[v22] or -1e999)) / 0.1, 0, 1)

			if v24 > 0 then
				drawAngle -= v24 * 12
				local v25 = (v21.rest or 0) + math.rad(v21.angle)
				x -= math.round(math.cos(v25) * 2 * v24)
				y -= math.round(math.sin(v25) * 2 * v24)
			end
		elseif v20 == "legL" or v20 == "legR" then
			local v22 = v20 == "legR" and 2 or 1

			if state.diving then
				drawAngle = math.sin(paintAt * 26 + v22 * 2.1) * 6 + 20.8
			elseif flag2 then
				drawAngle = math.sin(paintAt * 26 + v22 * 2.1) * 26
			else
				drawAngle = math.sin(v10 * 2.4 + v22 * 0.8) * 4 + v16 * 16

				if v14 > 0 then
					drawAngle += math.sin(v14 * 18 + v22) * 10 * v14
				end
			end
		end

		v21.drawAngle = drawAngle
		v21.drawX = x
		v21.drawY = y
		local axis = v21.axis

		if faceLeft then
			x = -x
		end

		axis.Position = UDim2.fromOffset(x, y)
		v21.axis.Rotation = math.round(drawAngle * v9)
		sprites:apply(v21.slot, v21.sprite, frameOf(v20), faceLeft)
	end

	local v20

	if state.overdrive and self.thrustLong then
		v20 = self.thrustLong
	else
		v20 = self.thrustSprite
	end

	if v20 then
		local fps = Sprites.fps(v20, nil, 14)

		for _, thruster in state.thrusters do
			local v21

			if state.diving then
				v21 = false
			else
				v21 = flag2 or flag and math.random() < 0.35
			end

			if v21 then
				sprites:apply(thruster.slot, nil, 0)
			else
				local axis = thruster.axis
				local v22

				if faceLeft then
					v22 = -thruster.x
				else
					v22 = thruster.x
				end

				axis.Position = UDim2.fromOffset(v22, thruster.y)
				local axis2 = thruster.axis
				local rotation

				if faceLeft then
					rotation = -thruster.rotation
				else
					rotation = thruster.rotation
				end

				axis2.Rotation = rotation
				sprites:apply(thruster.slot, v20, math.floor(v10 * fps + thruster.phase) % #v20.frames + 1)
			end
		end
	end
end

function MechanistViews:createMech(slot: number, p: number, p2: number)
	if self.mechParts then
		return self:createRigMech(slot, p, p2)
	end

	if self.mechSprite then
		return self:createPixelMech(slot, p, p2)
	end

	local layers = self.matchView.view.layers
	local root = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(54, 46),
		BackgroundTransparency = 1,
		Parent = layers.Players
	})

	local body = frame(root, 27, 22.08, 54, 36.800000000000004, color6, 2, 0.3)
	outline(body, 2) -- inferred equivalent call
	frame(root, 27, 39.56, 32.4, 5, color7, 3)
	outline(frame(root, 27, 19.32, 38.879999999999995, 18.400000000000002, color8, 3, 0.35), 1.5) -- inferred equivalent call

	local eyes = { frame(root, 18, 19.32, 8, 9, color9, 4, 0.5), frame(root, 36, 19.32, 8, 9, color9, 4, 0.5) }

	for _, v8 in { frame(root, -3, 25.3, 8, 16, color7, 1, 0.4), frame(root, 57, 25.3, 8, 16, color7, 1, 0.4) } do
		outline(v8, 1.5) -- inferred equivalent call
	end

	local thrusters = { frame(root, 16.2, 50, 8, 10, color11, 1, 0.5), frame(root, 37.8, 50, 8, 10, color11, 1, 0.5) }

	return {
		slot = slot,
		glow = Glow.attach(root, "orbLight", 70, color7),
		root = root,
		body = body,
		eyes = eyes,
		thrusters = thrusters,
		shadow = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(43.2, 14),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.72,
			BorderSizePixel = 0,
			Parent = layers.Marks
		}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) }),
		x = p,
		y = p2
	}
end

function MechanistViews:removeMech(p: number)
	local mech = self.mechs[p]

	if mech then
		mech.root:Destroy()
		mech.shadow:Destroy()
		self.mechs[p] = nil
	end
end

function MechanistViews:onSkyMech(data)
	local matchView = self.matchView
	self:removeMech(data.slot)
	local mech = self:createMech(data.slot, data.x or 0, data.y or 0)
	local time = matchView.time
	mech.startAt = time
	mech.untilTime = time + (data.duration or SkyMech.duration)
	mech.land = data.land or SkyMech.landTime
	mech.hover = data.hover or SkyMech.hover

	mech.destructAt = os.clock() + (mech.untilTime - time) - mech.land - ((Sounds.length("VoiceSkyDestruct") or 1.3) + 0.1)
	mech.preAt = mech.untilTime - mech.land - ((Sounds.length("VoiceSkyDestruct") or 1.3) + 0.1)
	mech.blinkPhase = 0
	local x = mech.x
	local y = mech.y
	mech.baseX = x
	mech.baseY = y
	mech.roamX = 0
	mech.roamY = 0
	mech.roamTX = 0
	mech.roamTY = 0
	mech.roamAt = time + 0.6
	mech.faceLeft = false
	mech.faceUntil = 0
	mech.smokeAt = 0

	if data.overdrive then
		self:setOverdrive(mech)
	end

	self.mechs[data.slot] = mech
	matchView.effects:pulse(mech.x, mech.y, 60, color7, 0.4)
	Sounds.play("SkyMechSummon", matchView:volumeAt(mech.x, mech.y))
	self:voice(data.slot, "VoiceSkyOnline")

	if data.slot == matchView.slot then
		Haptics.play("notify", 0.5)
	end
end

function MechanistViews.onSkyDive(p, data)
	local mech = p.mechs[data.slot]
	local x = data.x
	local y = data.y

	if not mech or typeof(x) ~= "number" or typeof(y) ~= "number" then
		return
	end

	mech.diveTX = x
	mech.diveTY = y

	local time = p.matchView.time
	mech.diveAt = time
	mech.diveWarn = math.clamp(tonumber(data.warn) or 0.35, 0.05, 1)
	mech.diveTime = math.clamp(tonumber(data.dive) or 0.65, 0.1, 3)
	mech.untilTime = time + mech.diveWarn + mech.diveTime

	if math.abs(x - mech.x) > 6 then
		mech.faceLeft = x < mech.x
	end

	mech.faceUntil = 1e999
end

function MechanistViews:pixelFx(p: string)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx

	if fx and pixel.sprites and pixel.sprites:get(p) then
		return fx
	end

	return nil
end

function MechanistViews:mechMuzzle(data, p: number)
	if data.rig and data.drawX then
		return self:rigMuzzle(data, p)
	end

	if not (data.muzzles and data.drawX) then
		return
			data.x + (p == 1 and -29.700000000000003 or 29.700000000000003),
			data.y - (data.lift or data.hover) - 20.7
	end

	local v8 = data.muzzles[p] or data.muzzles[1]
	local drawX = data.drawX
	local v9

	if data.faceLeft then
		v9 = -v8[1]
	else
		v9 = v8[1]
	end

	return drawX + v9, data.drawY + v8[2]
end

function MechanistViews:mechPod(data, p: number)
	if not (data.pods and #data.pods > 0 and data.drawX) then
		return data.x + 16.2, data.y - (data.lift or data.hover) - 46
	end

	local pod = data.pods[(p - 1) % #data.pods + 1]
	local drawX = data.drawX
	local v8

	if data.faceLeft then
		v8 = -pod[1]
	else
		v8 = pod[1]
	end

	return drawX + v8, data.drawY + pod[2]
end

function MechanistViews:onSkyBolt(data)
	local matchView = self.matchView
	local mech = self.mechs[data.slot]
	local x = data.x
	local y = data.y

	if not mech or typeof(x) ~= "number" or typeof(y) ~= "number" then
		return
	end

	local time = matchView.time

	if
		(not mech.lastBoltAt or time - mech.lastBoltAt >= 1.5)
		and time - (mech.voiceTargetAt or -1e999) >= 5
		and self:voiceFits(mech, "VoiceSkyTarget", os.clock())
		and self:voice(data.slot, "VoiceSkyTarget")
	then
		mech.voiceTargetAt = time
	end

	mech.lastBoltAt = time
	mech.fireUntil = time + 0.2
	mech.aimX = x
	mech.aimY = y
	mech.aimUntil = time + 0.5
	local v8 = data.side == 2 and 2 or 1

	if mech.armKick then
		mech.armKick[v8] = time
	end

	local v9 = x - mech.x
	local v10 = y - mech.y
	local v11 = math.max(1, (math.sqrt(v9 * v9 + v10 * v10)))
	mech.pushAt = time
	local pushDX = -v9 / v11 * 2
	local pushDY = -v10 / v11 * 2
	mech.pushDX = pushDX
	mech.pushDY = pushDY

	local faceLeft = x < mech.x
	mech.faceUntil = time + 0.6

	if faceLeft ~= mech.faceLeft then
		mech.faceLeft = faceLeft

		if mech.pixel then
			self:paintPixelMech(mech, time, mech.lift or mech.hover, false)
		end
	end

	if mech.rig then
		local v12 = mech.rig[v8 == 2 and "armR" or "armL"]
		v12.angle = self:rigAim(mech, v12, x, y)
		local angle = v12.angle
		local x2 = v12.x
		local y2 = v12.y
		v12.drawAngle = angle
		v12.drawX = x2
		v12.drawY = y2
	end

	local mechMuzzle, fromY = self:mechMuzzle(mech, v8)
	local rotation = math.deg((math.atan2(y - fromY, x - mechMuzzle)))
	local time2 = math.clamp(tonumber(data.time) or 0.15, 0.03, 0.3)
	local pixelFx = self:pixelFx("fx_proj_skylaser")

	local v12 = matchView.otherFx == nil or matchView.otherFx:keep(data.slot, "gear")

	if not v12 then
		pixelFx = nil
	end

	if pixelFx then
		pixelFx:play("fx_skymech_flash", mechMuzzle, fromY, {
			layer = "Effects",
			rotation = rotation,
			fps = 24,
			life = 0.125,
			z = 6
		})

		local entry = #self.bolts < 40 and pixelFx:play("fx_proj_skylaser", mechMuzzle, fromY, {
			layer = "Projectiles",
			loop = true,
			fps = 16,
			rotation = rotation,
			glow = "bullet",
			glowColor = color12
		})

		if entry then
			table.insert(self.bolts, {
				entry = entry,
				fromX = mechMuzzle,
				fromY = fromY,
				toX = x,
				toY = y,
				start = time,
				time = time2
			})
		end
	elseif v12 then
		matchView.beams:line(`skyBolt{data.slot}:{data.side}`, mechMuzzle, fromY, x, y, 4, 0.06, color12)
	end

	if time - (self.boltSoundAt[data.slot] or -1e999) >= 0.09 then
		self.boltSoundAt[data.slot] = time
		Sounds.play("SkyMechBolt", matchView:volumeAt(mechMuzzle, fromY), 1 + math.random() * 0.1)
	end
end

function MechanistViews:onSkyMissiles(data)
	local matchView = self.matchView
	local mech = self.mechs[data.slot]
	local list = data.list

	if not mech or typeof(list) ~= "table" then
		return
	end

	local time = matchView.time
	local gap = tonumber(data.gap) or SkyMech.missileGap
	local time2 = tonumber(data.time) or SkyMech.missileTime
	local v8 = math.max(1, tonumber(data.pods) or 1)
	local count = 0

	for i = 1, #list - 1, 2 do
		count += 1
		local mechPod, fromY = self:mechPod(mech, count)

		if #self.missiles < 48 then
			table.insert(self.missiles, {
				fromX = mechPod,
				fromY = fromY,
				toX = list[i],
				toY = list[i + 1],
				start = time + math.floor((count - 1) / v8) * gap,
				time = time2,
				smokeAt = 0
			})
		end
	end

	Sounds.play("SkyMechMissile", matchView:volumeAt(mech.x, mech.y))

	if
		time - (mech.voiceMissileAt or -1e999) >= 7.5
		and self:voiceFits(mech, "VoiceSkyMissiles", os.clock())
		and self:voice(data.slot, "VoiceSkyMissiles")
	then
		mech.voiceMissileAt = time
	end

	mech.salvoAt = time

	if data.slot == matchView.slot then
		matchView:shake(1.5)
	end
end

function MechanistViews:updateShots()
	local matchView = self.matchView
	local time = matchView.time
	local fx = matchView.pixel and matchView.pixel.fx
	local pixelFx = self:pixelFx("fx_proj_minimissile")

	for i = #self.bolts, 1, -1 do
		local bolt = self.bolts[i]
		local v8 = (time - bolt.start) / bolt.time

		if v8 >= 1 then
			if bolt.entry then
				fx:stop(bolt.entry)
			end

			if fx then
				fx:play("fx_laser_hit", bolt.toX, bolt.toY, {
					layer = "Effects",
					fps = 24,
					life = 1 / 6,
					z = 5
				})
			end

			table.remove(self.bolts, i)
		elseif bolt.entry then
			fx:move(bolt.entry, bolt.fromX + (bolt.toX - bolt.fromX) * v8, bolt.fromY + (bolt.toY - bolt.fromY) * v8)
		end
	end

	for i = #self.missiles, 1, -1 do
		local missile = self.missiles[i]
		local v8 = (time - missile.start) / missile.time

		if v8 < 0 then
			continue
		end

		if v8 >= 1 then
			if missile.entry then
				fx:stop(missile.entry)
			end

			self:missileBoom(missile.toX, missile.toY)
			table.remove(self.missiles, i)
		else
			local v9 = missile.toX - missile.fromX
			local v10 = missile.toY - missile.fromY
			local v11 = missile.fromX + v9 * v8
			local v12 = missile.fromY + v10 * v8 - math.sin(3.141592653589793 * v8) * 46
			local rotation = math.deg((math.atan2(v10 - 144.51326206513048 * math.cos(3.141592653589793 * v8), v9)))

			if pixelFx then
				if missile.entry then
					if missile.entry then
						fx:move(missile.entry, v11, v12)
						missile.entry.holder.Rotation = rotation
					end
				else
					missile.entry = pixelFx:play("fx_proj_minimissile", v11, v12, {
						layer = "Projectiles",
						loop = true,
						always = true,
						fps = 16,
						rotation = rotation
					})
				end

				if missile.smokeAt <= time then
					missile.smokeAt = time + 0.05
					local v13 = math.rad(rotation)
					fx:play("fx_minimissile_smoke", v11 - math.cos(v13) * 10, v12 - math.sin(v13) * 10, {
						layer = "Effects",
						fps = 10,
						life = 0.4,
						z = 2
					})
				end
			end
		end
	end
end

function MechanistViews:missileBoom(p: number, p2: number)
	local matchView = self.matchView
	local pixelFx = self:pixelFx("fx_minimissile_boom")

	if not (pixelFx and pixelFx:play("fx_minimissile_boom", p, p2, {
		layer = "Effects",
		fps = 16,
		life = 0.3125,
		z = 7
	})) then
		matchView.effects:burst(p, p2, SkyMech.missileRadius * 0.6, color7)
	end

	local time = matchView.time

	if time - self.boomSoundAt >= 0.1 then
		self.boomSoundAt = time
		Sounds.play("SmallExplosion", matchView:volumeAt(p, p2) * 0.4, 1.15 + math.random() * 0.15)
	end
end

function MechanistViews:breakApart(p, p2: number, p3: number): boolean
	local sprites = self.sprites

	if not (p.rig and sprites) then
		return false
	end

	local layers = self.matchView.view.layers
	local unit = sprites.unit
	local time = self.matchView.time
	local faceLeft = p.faceLeft == true

	local random = Random.new()
	local function add(p4, p5: number, p6: number, p7: number, p8: number, vx: number, vy: number, vh: number, spin: number, big: boolean)
		local holder = sprites:holder(layers.Players)
		local slot = Sprites.slot(holder, 1)
		sprites:apply(slot, p4, p5, faceLeft)
		table.insert(self.wrecks, {
			holder = holder,
			slot = slot,
			x = p6,
			y = p7,
			h = math.max(0, p8),
			vx = vx,
			vy = vy,
			vh = vh,
			rotation = 0,
			spin = spin,
			big = big,
			bornAt = time,
			smokeAt = 0
		})
	end

	local v8 = faceLeft and -1 or 1

	for _, v9 in v6 do
		local v10 = p.rig[v9]
		local sprite = v10.sprite
		local v11 = #sprite.frames >= 8 and 8 or 1
		local v12 = (v10.drawX or v10.x) * unit * v8
		local v13 = (v10.drawY or v10.y) * unit
		local v14

		if v9 == "body" then
			v14 = random:NextNumber() - 0.5
		elseif v12 == 0 then
			v14 = random:NextNumber() - 0.5
		else
			v14 = math.sign(v12)
		end

		local v15

		if v9 == "body" then
			v15 = random:NextNumber(30, 70)
		else
			v15 = random:NextNumber(140, 260)
		end

		local v16 = p2 + v12
		local v17 = p3 + random:NextNumber(-4, 4)
		local v18 = -v13
		local vx = v14 * v15
		local number = random:NextNumber(-70, 70)
		local v19

		if v9 == "body" then
			v19 = random:NextNumber(200, 260)
		else
			v19 = random:NextNumber(260, 400)
		end

		local v20

		if v9 == "body" then
			v20 = random:NextNumber(-120, 120)
		else
			v20 = random:NextNumber(-620, 620)
		end

		add(sprite, v11, v16, v17, v18, vx, number, v19, v20, true)
	end

	local fxSkymechDebris = sprites:get("fx_skymech_debris")

	if not fxSkymechDebris then
		return true
	end

	for _ = 1, LowEnd.low() and 4 or 8 do
		local v9 = random:NextNumber() * 3.141592653589793 * 2
		local number = random:NextNumber(140, 330)
		add(
			fxSkymechDebris,
			random:NextInteger(1, #fxSkymechDebris.frames),
			p2 + math.cos(v9) * 8,
			p3 + math.sin(v9) * 5,
			random:NextNumber(10, 40),
			math.cos(v9) * number,
			math.sin(v9) * number * 0.6,
			random:NextNumber(220, 460),
			random:NextNumber(-900, 900),
			false
		)
	end

	return true
end

function MechanistViews:updateWrecks(p: number)
	local wrecks = self.wrecks

	if #wrecks == 0 then
		return
	end

	local matchView = self.matchView
	local sprites = self.sprites
	local time = matchView.time
	local pixelFx = self:pixelFx("fx_minimissile_smoke")

	for i = #wrecks, 1, -1 do
		local wreck = wrecks[i]

		if not wreck.landedAt then
			wreck.vh -= p * 950
			wreck.h += wreck.vh * p
			wreck.x += wreck.vx * p
			wreck.y += wreck.vy * p
			wreck.rotation += wreck.spin * p

			if wreck.h <= 0 and wreck.vh < 0 then
				wreck.h = 0

				if wreck.vh < -140 then
					wreck.vh = -wreck.vh * 0.32
					wreck.vx *= 0.5
					wreck.vy *= 0.5
					wreck.spin *= 0.4

					if wreck.big then
						matchView.effects:puff(wreck.x, wreck.y, 10, color16, 0.35)
					end
				else
					wreck.vh = 0
					wreck.vx = 0
					wreck.vy = 0
					wreck.spin = 0
					wreck.landedAt = time
				end
			end

			if wreck.big and wreck.smokeAt <= time and wreck.h > 4 then
				wreck.smokeAt = time + 0.09

				if not (pixelFx and pixelFx:play("fx_minimissile_smoke", wreck.x, wreck.y - wreck.h, {
					layer = "Effects",
					fps = 8,
					life = 0.45,
					z = 2
				})) then
					matchView.effects:puff(wreck.x, wreck.y - wreck.h, 8, color16, 0.45)
				end
			end
		end

		if wreck.landedAt and time - wreck.landedAt > 1.8499999999999999 or time - wreck.bornAt > 5 then
			wreck.holder:Destroy()
			table.remove(wrecks, i)
		else
			local holder = wreck.holder
			holder.Position = UDim2.fromScale(sprites:snap(wreck.x), sprites:snap(wreck.y - wreck.h))
			holder.Rotation = math.round(wreck.rotation / 5) * 5
			holder.ZIndex = Shapes.depth(wreck.y)
			local v8

			if wreck.landedAt and time - wreck.landedAt > 1.4 then
				v8 = math.floor((time - wreck.landedAt) * 16) % 2 == 0
			else
				v8 = false
			end

			wreck.slot.label.ImageTransparency = v8 and 1 or 0
		end
	end
end

function MechanistViews:onSkyMechBoom(pendingBoom)
	local matchView = self.matchView
	local mech = self.mechs[pendingBoom.slot]

	if mech and mech.diveAt and not mech.boomNow and matchView.time < mech.untilTime - 0.02 then
		mech.pendingBoom = pendingBoom
		return
	end

	local v8 = pendingBoom.x
	local v9 = pendingBoom.y

	if typeof(v8) ~= "number" or typeof(v9) ~= "number" then
		v8 = not mech and 0 or mech.x
		v9 = if mech then mech.y else 0
	end

	local v10

	if mech == nil then
		v10 = false
	else
		v10 = self:breakApart(mech, v8, v9)
	end

	if v10 then
		Sounds.play("SkyMechBreak", matchView:volumeAt(v8, v9))
	end

	self:removeMech(pendingBoom.slot)
	local radius = pendingBoom.radius or SkyMech.blastRadius
	local fx = matchView.pixel and matchView.pixel.fx

	local v11 = fx and (fx:play("fx_skymech_crash", v8, v9, {
		layer = "Effects",
		z = 9,
		always = true,
		fps = 14,
		life = 0.5
	}) or fx:play("fx_boom_l", v8, v9, { layer = "Effects", z = 9, always = true, scale = 2 }))

	local effects = matchView.effects

	if not v11 then
		effects:burst(v8, v9, radius * 0.6, color7)
	end

	effects:ring(v8, v9, radius, color7)
	effects:puff(v8, v9, radius * 0.6, Color3.fromRGB(80, 74, 70), 0.7)
	effects:gibs(v8, v9, { color6, color7, color8 }, v10 and 4 or 10, 1.4)
	Sounds.play("Explosion", matchView:volumeAt(v8, v9), 0.9)

	if pendingBoom.slot == matchView.slot then
		matchView:shake(9)
		Haptics.play("boom", 1)
	else
		local localPlayer = matchView.localPlayer
		local v12 = 1 - math.clamp(math.sqrt((v8 - localPlayer.x) ^ 2 + (v9 - localPlayer.y) ^ 2) / 700, 0, 1)

		if v12 > 0 then
			matchView:shake(v12 * 9 * 0.6)
		end
	end
end

function MechanistViews:updateBots(p: number)
	local players = self.matchView.players

	for k, count in self.counts do
		local v8 = self.bots[k]

		if not v8 then
			v8 = {}
			self.bots[k] = v8
		end

		while #v8 < count do
			table.insert(v8, self.pool:acquire())
		end

		while count < #v8 do
			self.pool:release(table.remove(v8))
		end

		local view = players:getView(k)

		if count == 0 or not (view and view.ready) then
			self:hideLinks(k, 0)
		else
			local time = self.matchView.time
			local v9 = self.matchView:gearDefFor(k, "SparkBot") or SparkBot
			self:drawLinks(k, v9, count, p, time, view.x, view.y)

			for k2, v10 in v8 do
				local sparkAt, v11 = MechanistMath.sparkAt(k2, count, p, view.x, view.y, v9)
				local v12 = math.sin(p * 6 + k2 * 1.3) * 2
				v10.x = sparkAt
				v10.y = v11

				if not v10.slot and (v10.crackleAt or 0) <= time then
					v10.crackleAt = time + 0.13 * (0.8 + math.random() * 0.4)
					local v13 = v11 - 14 + v12
					local v14 = math.random() * 3.141592653589793 * 2
					local v15 = v14 + 3.141592653589793 * (0.5 + math.random() * 0.6)
					self:redArc({
						sparkAt + math.cos(v14) * 11,
						v13 + math.sin(v14) * 11,
						sparkAt + math.cos(v15) * 11,
						v13 + math.sin(v15) * 11
					}, 3)
				end

				if v10.slot then
					local sprites = self.sprites
					local botSprite = self.botSprite
					v10.root.Position = UDim2.fromScale(sprites:snap(sparkAt), sprites:snap(v11 - 14 + v12))
					v10.root.ZIndex = Shapes.depth(v11)
					v10.shadow.Position = UDim2.fromScale(sprites:snap(sparkAt), sprites:snap(v11))
					local anims = botSprite.anims or {}
					local v13

					if time < (v10.ramUntil or 0) and anims.ram then
						local ram = botSprite.animFps and botSprite.animFps.ram or 12
						v13 = anims.ram[math.floor(time * ram) % #anims.ram + 1]
					else
						local idle = anims.idle or { 1 }
						v13 = idle[math.floor(p * (botSprite.animFps and botSprite.animFps.idle or 10) + k2) % #idle + 1]
					end

					sprites:apply(v10.slot, botSprite, v13, false, 1, 0, 5)
				else
					v10.root.Position = UDim2.fromScale(sparkAt, v11 - 14 + v12)
					v10.root.ZIndex = Shapes.depth(v11)
					v10.shadow.Position = UDim2.fromScale(sparkAt, v11)
				end
			end
		end
	end
end

function MechanistViews:drawLinks(p: number, p2, p3: number, p4: number, p5: number, p6: number, p7: number)
	local sparkLink = p2.mastery and p2.mastery.sparkLink
	local otherFx = self.matchView.otherFx

	if not sparkLink or p3 < 2 or otherFx and not otherFx:keepId(p, p, "gear") then
		self:hideLinks(p, 0)
		return
	end

	local v8

	if p2.maxCount <= p3 then
		v8 = p3
	else
		v8 = p3 - 1
	end

	local v9 = {}

	for i = 1, p3 do
		local sparkAt, v10 = MechanistMath.sparkAt(i, p3, p4, p6, p7, p2)
		v9[i] = { sparkAt, v10 - 14 + math.sin(p4 * 6 + i * 1.3) * 2 }
	end

	local sprites = self.sprites
	local linkSprite = self.linkSprite

	if linkSprite then
		local v10 = self.links[p]

		if not v10 then
			v10 = {}
			self.links[p] = v10
		end

		local unit = sprites.unit
		local v11 = math.floor(p5 * Sprites.fps(linkSprite, nil, 16)) % #linkSprite.frames + 1

		for i = 1, v8 do
			local v12 = v10[i]

			if not v12 then
				local holder = sprites:holder(self.matchView.view.layers.Effects, 7)
				v12 = { holder = holder, line = TileStrip.new(holder, 1) }
				v12.glow = Glow.attach(holder, "mechLink", 1, color2)
				v10[i] = v12
			end

			local v13 = v9[i]
			local v14 = v9[i % p3 + 1]
			local v15 = v14[1] - v13[1]
			local v16 = v14[2] - v13[2]
			local v17 = math.atan2(v16, v15)
			local v18 = math.cos(v17)
			local v19 = math.sin(v17)
			local v20 = math.max(1, math.round(math.sqrt(v15 * v15 + v16 * v16) / unit) - 6)
			local snapped = sprites:snap(v13[1] + v18 * 3 * unit)
			local snapped2 = sprites:snap(v13[2] + v19 * 3 * unit)
			v12.holder.Position = UDim2.fromScale(snapped, snapped2)
			v12.line:draw(sprites, linkSprite, v11, v20, (math.deg(v17)))
			local glow = v12.glow

			if glow and glow.Parent then
				glow.Size = UDim2.fromOffset(v20 + 6, 6)
				glow.Position = UDim2.fromOffset(v18 * v20 / 2, v19 * v20 / 2)
				glow.Rotation = math.deg(v17)
			end

			v12.hidden = false
		end

		self:hideLinks(p, v8)
	elseif (self.linkAt[p] or 0) <= p5 then
		self.linkAt[p] = p5 + 0.09

		for i = 1, v8 do
			local v10 = v9[i]
			local v11 = v9[i % p3 + 1]
			self:redArc({ v10[1], v10[2], v11[1], v11[2] }, 2)
		end
	end
end

function MechanistViews:hideLinks(p: number, p2: number)
	local link = self.links[p]

	if not link then
		return
	end

	for i = p2 + 1, #link do
		local v8 = link[i]

		if v8.hidden then
			continue
		end

		v8.hidden = true
		v8.line:hide()
		v8.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end
end

function MechanistViews:setOverdrive(state)
	state.overdrive = true
	state.trim = color14
	state.sparkAt = 0
	local glow = state.glow

	if glow then
		glow.ImageColor3 = color14
		glow.Size = UDim2.fromOffset(glow.Size.X.Offset * 1.6, glow.Size.Y.Offset * 1.6)
	end

	if state.pixel and self.auraSprite then
		state.auraSlot = Sprites.slot(state.root, -1)
		self.sprites:apply(state.auraSlot, self.auraSprite, 1)
	else
		state.aura = Glow.attach(state.root, "orbLight", state.pixel and 90 or 160, color14)
	end

	if state.pixel and state.pods then
		local unit = self.sprites.unit
		state.podGlows = {}

		for k, pod in state.pods do
			if k > 2 then
				break
			end

			local v8 = math.round(pod[1] / unit)
			local v9 = math.round(pod[2] / unit)
			local label = Glow.attach(state.root, "orbLight", 9, color14, v8, v9)

			if label then
				table.insert(state.podGlows, { label = label, x = v8, y = v9 })
			end
		end
	end
end

function MechanistViews:paintOverdrive(state, p: number, p2: number)
	local faceLeft = state.faceLeft == true

	if state.auraSlot then
		local auraSprite = self.auraSprite
		local v8 = math.floor(p2 * Sprites.fps(auraSprite, nil, 6)) % #auraSprite.frames + 1
		self.sprites:apply(state.auraSlot, auraSprite, v8, faceLeft)
	end

	local aura = state.aura

	if aura and aura.Parent and aura.ImageTransparency < 1 then
		aura.ImageTransparency = math.sin(p2 * 7) * 0.2 + 0.25
	end

	if state.auraSlot and (state.pulseAt or 0) <= p then
		state.pulseAt = p + 0.5
		local fx = self.matchView.pixel and self.matchView.pixel.fx

		if fx then
			fx:glowPulse(state.drawX or state.x, state.y - state.hover, 150, color14, 0.55)
		end
	end

	for k, v8 in state.podGlows or {} do
		local label = v8.label

		if not (label.Parent and label.ImageTransparency < 1) then
			continue
		end

		local v9

		if faceLeft then
			v9 = -v8.x
		else
			v9 = v8.x
		end

		label.Position = UDim2.fromOffset(v9, v8.y)
		label.ImageTransparency = math.sin(p2 * 9 + k * 1.7) * 0.25 + 0.3
	end

	if (state.sparkAt or 0) <= p then
		state.sparkAt = p + 0.14
		local v8 = math.random() * 3.141592653589793 * 2
		self.matchView.effects:sparks(
			state.x + math.cos(v8) * 24,
			state.y - state.hover + math.sin(v8) * 16,
			v8,
			color14,
			2
		)
	end
end

function MechanistViews:updateMechs(p: number)
	local matchView = self.matchView
	local time = matchView.time
	local players = matchView.players
	local maxValue = 0

	for k, mech in self.mechs do
		if mech.pendingBoom and mech.untilTime <= time then
			local pendingBoom = mech.pendingBoom
			mech.pendingBoom = nil
			mech.boomNow = true
			self:onSkyMechBoom(pendingBoom)
		elseif mech.untilTime + 1.5 < time then
			self:removeMech(k)
		else
			if not mech.destructSaid and mech.destructAt and os.clock() >= mech.destructAt then
				mech.destructSaid = true
				self:voice(k, "VoiceSkyDestruct", true)
			end

			local v8 = mech.untilTime - mech.land
			local v9 = math.min(0.35, mech.land * 0.45)

			if mech.diveAt then
				v8 = mech.diveAt
				v9 = mech.diveWarn
			end

			local fallAt = v8 + v9
			local view = players:getView(k)

			if view and time < v8 then
				local v10 = math.min(1, p * SkyMech.follow)
				mech.baseX += (view.x - 46 - mech.baseX) * v10
				mech.baseY += (view.y - mech.baseY) * v10
			end

			if time < v8 then
				if mech.roamAt <= time then
					mech.roamAt = time + v5[1] + math.random() * (v5[2] - v5[1])
					local roamTX = (math.random() * 2 - 1) * 46
					local roamTY = (math.random() * 2 - 1) * 22

					if mech.aimX then
						local v10 = mech.aimX - mech.baseX
						local v11 = mech.aimY - mech.baseY
						local v12 = math.sqrt(v10 * v10 + v11 * v11)

						if v12 > 1 then
							roamTX += v10 / v12 * 28
							roamTY += v11 / v12 * 28 * 0.5
						end
					end

					mech.roamTX = roamTX
					mech.roamTY = roamTY
				end
			else
				mech.roamTX = 0
				mech.roamTY = 0
			end

			local v10 = math.min(1, p * (time < v8 and 2.2 or 5))
			mech.roamX += (mech.roamTX - mech.roamX) * v10
			mech.roamY += (mech.roamTY - mech.roamY) * v10
			local v11 = time - mech.startAt
			local x = mech.x
			local hover = mech.hover
			local v12 = false
			local v13 = false

			mech.preOn = false

			if time < v8 and mech.preAt and mech.preAt <= time then
				local v14 = math.max(0.1, v8 - mech.preAt)
				local v15 = math.clamp((time - mech.preAt) / v14, 0, 1)
				mech.blinkPhase += p * (v[1] + (v[2] - v[1]) * v15 * v15)
				mech.preOn = mech.blinkPhase % 1 < 0.5

				if not mech.warnSaid then
					mech.warnSaid = true
					Sounds.play("SkyMechWarn", matchView:volumeAt(mech.x, mech.y))

					if k == matchView.slot then
						Haptics.play("alarm", 0.35)
					end
				end
			end

			if mech.overdrive and time < v8 then
				self:paintOverdrive(mech, time, v11)
			end

			local lift, rotation

			if time < v8 then
				maxValue = math.max(maxValue, matchView:volumeAt(mech.x, mech.y) * (k == matchView.slot and 1 or 0.6))

				lift = hover + math.sin(v11 * 2.4) * 6
				mech.x = mech.baseX + mech.roamX + math.sin(v11 * 2.4 * 0.5 + 1.3) * 3
				mech.y = mech.baseY + mech.roamY
				rotation = math.sin(v11 * 2.4 * 0.5) * 3
			elseif time < fallAt then
				local v14 = math.clamp((time - v8) / math.max(0.05, v9), 0, 1)
				lift = hover + math.sin(v14 * 3.141592653589793) * 10
				v13 = true

				if not mech.warnSaid then
					mech.warnSaid = true
					Sounds.play("SkyMechWarn", matchView:volumeAt(mech.x, mech.y))
				end

				if (mech.tickAt or 0) <= time then
					mech.tickAt = time + 0.085
					Sounds.play("MechAlarm", matchView:volumeAt(mech.x, mech.y) * 0.8, v14 * 0.35 + 1)
				end

				rotation = math.sin(time * 55) * 4

				if mech.diveTX then
					rotation -= (mech.faceLeft and -1 or 1) * 10 * v14
				end

				mech.x = mech.baseX + mech.roamX + math.sin(time * 70) * 1.5
				mech.y = mech.baseY + mech.roamY
			elseif mech.diveTX then
				local v14 = math.clamp((time - fallAt) / math.max(0.05, mech.untilTime - fallAt), 0, 1)

				if not mech.diveFromX then
					local x2 = mech.x
					local y = mech.y
					mech.diveFromX = x2
					mech.diveFromY = y
					Sounds.play("SkyMechDive", matchView:volumeAt(mech.x, mech.y))
				end

				local diveFromX = mech.diveFromX
				local diveFromY = mech.diveFromY

				mech.x = diveFromX + (mech.diveTX - diveFromX) * v14
				mech.y = diveFromY + (mech.diveTY - diveFromY) * v14
				lift = mech.hover * (1 - v14)
				v12 = true
				v13 = true
				mech.diving = true

				local v15 = mech.diveTX - diveFromX
				local v16 = mech.diveTY - diveFromY + mech.hover
				local v17 = mech.faceLeft and -1 or 1
				local v18 = math.max(
					math.deg((math.atan2(v16, (math.max(math.abs(v15), 1))))),
					math.min(1, math.abs(v15) / 120) * 22
				)
				local v19 = math.min(1, v14 / 0.15)
				rotation = v17 * math.clamp(v18, 0, 70) * v19 + math.sin(time * 30) * 3 * v14

				if mech.smokeAt <= time then
					mech.smokeAt = time + 0.035
					local v20 = math.max(1, (math.sqrt(v15 * v15 + v16 * v16)))
					local v21 = -v15 / v20
					local v22 = -v16 / v20
					local v23 = mech.x + v21 * 16
					local v24 = mech.y - lift - 20.7 + v22 * 16

					local pixelFx = self:pixelFx("fx_skymech_dive_trail")

					if not (pixelFx and pixelFx:play("fx_skymech_dive_trail", v23, v24, {
						layer = "Effects",
						fps = 12,
						life = 1 / 3,
						z = 2
					})) then
						local pixelFx2 = self:pixelFx("fx_minimissile_smoke")

						if not (pixelFx2 and pixelFx2:play("fx_minimissile_smoke", v23, v24, {
							layer = "Effects",
							fps = 8,
							life = 0.55,
							z = 2
						})) then
							matchView.effects:puff(v23, v24, 12, color16, 0.55)
						end

						matchView.effects:puff(v23 - v21 * 6, v24 - v22 * 6, 9, color17, 0.18)
					end
				end
			else
				local v14 = math.clamp((time - fallAt) / math.max(0.05, mech.untilTime - fallAt), 0, 1)
				lift = mech.hover * (1 - v14 * v14)
				v12 = true
				v13 = true
				local v15 = mech.faceLeft and -1 or 1
				rotation = v15 * (v14 * 38) + math.sin(time * 28) * 9 * v14
				local v16 = v15 * 26 * v14
				mech.x = mech.baseX + mech.roamX + v16
				mech.y = mech.baseY + mech.roamY

				if mech.smokeAt <= time then
					mech.smokeAt = time + 0.045
					local pixelFx = self:pixelFx("fx_minimissile_smoke")
					local v17 = mech.x - v15 * 10
					local v18 = mech.y - lift - 23

					if not (pixelFx and pixelFx:play("fx_minimissile_smoke", v17, v18, {
						layer = "Effects",
						fps = 8,
						life = 0.5,
						z = 2
					})) then
						matchView.effects:puff(v17, v18, 10, color16, 0.5)
					end
				end
			end

			if p > 0 then
				mech.vx = (mech.x - x) / p
			end

			local fallTime = mech.untilTime - fallAt
			mech.fallAt = fallAt
			mech.fallTime = fallTime

			if mech.faceUntil <= time and time < v8 and p > 0 and math.abs(mech.vx) > 25 then
				mech.faceLeft = mech.vx < 0
			end

			mech.lift = lift
			mech.rotation = rotation
			self:paintWarn(mech, time, v13 or mech.preOn, fallAt)

			if mech.pixel then
				self:paintPixelMech(mech, time, lift, v13, v12)
			else
				mech.root.Position = UDim2.fromScale(mech.x, mech.y - lift)
				mech.root.Rotation = rotation
				mech.root.ZIndex = Shapes.depth(mech.y)
				mech.shadow.Position = UDim2.fromScale(mech.x, mech.y)
				local v14 = 1 - math.clamp(lift / math.max(1, mech.hover), 0, 1.3) * 0.5
				mech.shadow.Size = UDim2.fromOffset(v14 * 43.2, v14 * 14)
				local Warn = v13 and math.floor(time * 14) % 2 == 0 and true or mech.preOn == true

				if Warn ~= mech.warn then
					mech.warn = Warn
					local body = mech.body
					local backgroundColor

					if Warn then
						backgroundColor = color10
					else
						backgroundColor = color6
					end

					body.BackgroundColor3 = backgroundColor

					for _, eye in mech.eyes do
						local backgroundColor2

						if Warn then
							backgroundColor2 = color10
						else
							backgroundColor2 = color9
						end

						eye.BackgroundColor3 = backgroundColor2
					end
				end

				local v15 = 0.8 + math.random() * 0.4

				for _, thruster in mech.thrusters do
					thruster.Visible = not v12
					thruster.Size = UDim2.fromOffset(8, 10 * v15)
				end
			end
		end
	end

	if maxValue > 0.02 then
		self.hoverOn = true
		Sounds.loop("skyMechHover", "SkyMechHover", maxValue)
	elseif self.hoverOn then
		self.hoverOn = false
		Sounds.stopLoop("skyMechHover", 0.25)
	end
end

function MechanistViews:voiceFits(p, p2: string, p3: number): boolean
	return not p.destructSaid and (not p.destructAt or p3 + (Sounds.length(p2) or 1.3) + 0.1 <= p.destructAt)
end

function MechanistViews:voice(p: number, voiceQueued: string, flag: boolean?): boolean
	if p ~= self.matchView.slot then
		return false
	end

	local now = os.clock()

	if flag then
		self.voiceQueued = nil
	elseif now < (self.voiceUntil or 0) then
		local mech = self.mechs[p]

		if self.voiceQueued or mech and not self:voiceFits(mech, voiceQueued, self.voiceUntil) then
			return false
		end

		self.voiceQueued = voiceQueued
		return true
	end

	Sounds.play(voiceQueued, 1)
	self.voiceUntil = now + (Sounds.length(voiceQueued) or 1.3) + 0.08
	return true
end

function MechanistViews:updateVoice()
	local voiceQueued = self.voiceQueued
	local now = os.clock()

	if not voiceQueued or now < (self.voiceUntil or 0) then
		return
	end

	self.voiceQueued = nil
	local mech = self.mechs[self.matchView.slot]

	if mech and self:voiceFits(mech, voiceQueued, now) then
		Sounds.play(voiceQueued, 1)
		self.voiceUntil = now + (Sounds.length(voiceQueued) or 1.3) + 0.08
	end
end

function MechanistViews:paintWarn(state, p: number, glowRed: boolean, p2: number)
	local glow = state.glow

	if glow and glow.Parent then
		if not state.glowSize then
			state.glowSize = glow.Size
		end

		if glowRed ~= state.glowRed then
			state.glowRed = glowRed
			local size = state.glowSize
			local imageColor

			if glowRed then
				imageColor = color10
			else
				imageColor = state.trim or color7
			end

			glow.ImageColor3 = imageColor

			if glowRed then
				size = UDim2.fromOffset(size.X.Offset * 1.7, size.Y.Offset * 1.7)
			end

			glow.Size = size
		end
	end

	local v8 = p2 - 0.07

	if p < v8 or v8 + 0.14 < p then
		if state.white then
			state.white:Destroy()
			state.white = nil
		end
	else
		local white = state.white

		if not white then
			local v9 = not (state.pixel and self.sprites) and 1 or self.sprites.unit
			local v10 = 172.8 / v9
			local v11 = 23 / v9
			local sprite = state.rig and state.rig.body and state.rig.body.sprite

			if sprite and sprite.anchor and sprite.frames and sprite.frames[1] then
				v11 = sprite.anchor[2] - sprite.frames[1][4] * 0.5
			end

			local v12 = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = 0,
				Size = 0,
				BackgroundTransparency = 1,
				Image = 0,
				ImageColor3 = 0,
				ZIndex = 50,
				Parent = 0
			}
			local position

			if state.pixel then
				position = UDim2.fromOffset(0, -v11)
			else
				position = UDim2.fromOffset(27, 23)
			end

			v12.Position = position
			v12.Size = UDim2.fromOffset(v10, v10)

			v12.Image = Fx.GLOW
			v12.ImageColor3 = color13

			v12.Parent = state.root
			white = Create("ImageLabel", v12)

			state.white = white

			if not state.whiteSaid then
				state.whiteSaid = true
				self.matchView.effects:pulse(state.x, state.y - state.lift, 34, color13, 0.2)
			end
		end

		local v9 = math.clamp((math.clamp((p - v8) / 0.14, 0, 1) - 0.4) / 0.6, 0, 1)
		white.ImageTransparency = v9 * v9
	end
end

function MechanistViews:paintPixelMech(state, p: number, p2: number, flag: boolean, flag2: boolean?)
	if state.rig then
		self:paintRigMech(state, p, p2, flag, flag2)
		return
	end

	local sprites = self.sprites
	local mechSprite = self.mechSprite
	local snapped = sprites:snap(state.x)
	local snapped2 = sprites:snap(state.y - p2)
	state.drawX = snapped
	state.drawY = snapped2
	state.root.Position = UDim2.fromScale(snapped, snapped2)
	state.root.Rotation = math.round((state.rotation or 0) / 3) * 3
	state.root.ZIndex = Shapes.depth(state.y)
	state.shadow.Position = UDim2.fromScale(sprites:snap(state.x), sprites:snap(state.y))
	local v8 = 1.15 - math.clamp(p2 / math.max(1, state.hover), 0, 1.3) * 0.45
	local shadowScaler = state.shadowScaler

	if not shadowScaler then
		shadowScaler = Instance.new("UIScale")
		shadowScaler.Parent = state.shadow
		state.shadowScaler = shadowScaler
	end

	shadowScaler.Scale = math.round(v8 * 10) / 10
	local anims = mechSprite.anims or {}
	local animFps = mechSprite.animFps or {}
	local v9 = p - (state.startAt or p)
	local v10

	if flag2 and anims.fall then
		v10 = "fall"
	elseif flag or state.preOn then
		v10 = "warn"
	else
		v10 = if p < (state.fireUntil or 0) then "fire" else "fly"
	end

	local v11 = anims[v10] or v10 == "fly" and anims.idle or anims.fly or { 1 }
	local v12 = math.floor(v9 * (animFps[v10] or 8)) % #v11 + 1
	local faceLeft = state.faceLeft == true
	sprites:apply(state.bodySlot, mechSprite, v11[v12], faceLeft)
	local v13 = v10 == "fly" and v3[v12] or 0
	local v14

	if state.overdrive and self.thrustLong then
		v14 = self.thrustLong
	else
		v14 = self.thrustSprite
	end

	if v14 then
		local fps = Sprites.fps(v14, nil, 14)

		for _, thruster in state.thrusters do
			local v15

			if state.diving then
				v15 = false
			else
				v15 = flag2 or flag and math.random() < 0.35
			end

			if v15 then
				sprites:apply(thruster.slot, nil, 0)
			else
				local axis = thruster.axis
				local v16

				if faceLeft then
					v16 = -thruster.x
				else
					v16 = thruster.x
				end

				axis.Position = UDim2.fromOffset(v16, thruster.y + v13)
				local axis2 = thruster.axis
				local rotation

				if faceLeft then
					rotation = -thruster.rotation
				else
					rotation = thruster.rotation
				end

				axis2.Rotation = rotation
				sprites:apply(thruster.slot, v14, math.floor(v9 * fps + thruster.phase) % #v14.frames + 1)
			end
		end
	end
end

function MechanistViews:update(p: number)
	self:updateBots(self:serverNow())
	self:updateMechs(p)
	self:updateVoice()
	self:updateShots()
	self:updateWrecks(p)
end

function MechanistViews:destroy()
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	for _, bolt in self.bolts do
		if bolt.entry and fx then
			fx:stop(bolt.entry)
		end
	end

	for _, missile in self.missiles do
		if missile.entry and fx then
			fx:stop(missile.entry)
		end
	end

	table.clear(self.bolts)
	table.clear(self.missiles)

	for _, wreck in self.wrecks do
		wreck.holder:Destroy()
	end

	table.clear(self.wrecks)

	for k in self.mechs do
		self:removeMech(k)
	end

	if self.hoverOn then
		self.hoverOn = false
		Sounds.stopLoop("skyMechHover", 0.1)
	end

	for _, bot in self.bots do
		for _, v8 in bot do
			self.pool:release(v8)
		end
	end

	table.clear(self.bots)

	for _, link in self.links do
		for _, v8 in link do
			v8.holder:Destroy()
		end
	end

	table.clear(self.links)
end

MechanistViews.handlers = {
	SparkUp = "onSparkUp",
	SparkZap = "onSparkZap",
	SparkPop = "onSparkPop",
	SkyMech = "onSkyMech",
	SkyBolt = "onSkyBolt",
	SkyMissiles = "onSkyMissiles",
	SkyMechBoom = "onSkyMechBoom",
	SkyDive = "onSkyDive",
	LaserLock = "onLaserLock"
}

return MechanistViews