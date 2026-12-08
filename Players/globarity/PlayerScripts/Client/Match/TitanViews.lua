local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local PartsCharacter = require(script.Parent.Parent.PartsCharacter)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Style = require(script.Parent.Parent.UI.Style)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Pool = require(script.Parent.Parent.Util.Pool)
local PlayerViews = require(script.Parent.PlayerViews)

local TitanMech = Gear.TitanMech

local v = { 1008, 8, 4, 4 }

local v2 = { 0, 0, 480, 588 }
local vector2 = Vector2.new(250, 575)
local vector2_2 = Vector2.new(85, 200)
local vector2_3 = Vector2.new(412, 212)
local def2 = {
	rect = { 490, 401, 207, 299 },
	at = Vector2.new(24, 289),
	hip = Vector2.new(154, 303)
}
local def3 = {
	rect = { 705, 401, 206, 261 },
	at = Vector2.new(250, 303),
	hip = Vector2.new(342, 317)
}

local v3 = {
	rect = { 0, 596, 227, 125 },
	at = Vector2.new(134, 289)
}
local vector2_4 = Vector2.new(150, 60)

local vector2_5 = Vector2.new(272, 137)

local color = Color3.fromRGB(28, 44, 70)
local color2 = Color3.fromRGB(70, 140, 200)
local color3 = Color3.fromRGB(150, 214, 255)

local v4 = { 490, 170, 355, 223 }
local vector2_6 = Vector2.new(42, 82)
local vector2_7 = Vector2.new(346, 150)

local v5 = math.atan2(vector2_7.Y - vector2_6.Y, vector2_7.X - vector2_6.X)
local v6 = (vector2_7 - vector2_6).Magnitude * 0.26

local color4 = Color3.fromRGB(165, 165, 170)

local lift = (vector2.Y - vector2_5.Y) * 0.26 - 58.9

local color5 = Color3.fromRGB(255, 110, 110)
local color6 = Color3.fromRGB(165, 71, 75)
local vector2_8 = Vector2.new(118, 34)

local v7 = { Color3.fromRGB(255, 196, 90), Color3.fromRGB(255, 110, 50), Color3.fromRGB(70, 74, 78) }
local v8 = {
	Color3.fromRGB(96, 108, 64),
	Color3.fromRGB(120, 124, 130),
	Color3.fromRGB(240, 180, 40),
	Color3.fromRGB(60, 62, 66)
}

local color7 = Color3.fromRGB(196, 186, 160)
local v9 = { Color3.fromRGB(150, 146, 136), Color3.fromRGB(110, 106, 98), color7 }
local v10 = { Color3.fromRGB(255, 220, 120), Color3.fromRGB(255, 150, 60), Color3.fromRGB(255, 90, 40) }
local color8 = Color3.fromRGB(205, 205, 205)
local color9 = Color3.fromRGB(70, 70, 74)
local color10 = Color3.fromRGB(255, 160, 70)
local color11 = Color3.fromRGB(236, 226, 190)
local color12 = Color3.fromRGB(255, 64, 64)

local v11 = {
	speed = TitanMech.gun.speed,
	range = TitanMech.gun.range + 80,
	pierce = TitanMech.gun.pierce,
	bulletRadius = TitanMech.gun.bulletRadius,
	color = TitanMech.gun.color
}

local TitanViews = {}
TitanViews.__index = TitanViews

TitanViews.gun = {
	mech = true,
	interval = TitanMech.gun.interval,
	jitter = TitanMech.gun.jitter,
	muzzle = TitanMech.gun.muzzle,
	muzzleHeight = TitanMech.gun.muzzleHeight,
	speed = TitanMech.gun.speed,
	range = TitanMech.gun.range,
	bulletRadius = TitanMech.gun.bulletRadius,
	pellets = 1,
	spread = 0,
	shake = 1.4
}

function TitanViews.new(matchView)
	local object = setmetatable({}, TitanViews)
	object.matchView = matchView
	object.leaps = {}
	object.mechs = {}
	object.mechHp = {}
	object.ejects = {}
	object.missiles = {}
	object.puffs = 0
	object.mechImage = "rbxassetid://127974965072142"
	object.warmLabel = nil
	object.warmSince = 0
	object.artReady = false
	object.artCheckAt = 0
	local pixelArt

	if matchView.pixel then
		local Titan = require(script.Parent.Parent.Pixel.Titan)
		pixelArt = Titan.new(matchView.pixel.sprites, matchView, {
			feetOffset = 14,
			glassColor = color3,
			glassAlpha = 0.76
		})
	end

	object.pixelArt = pixelArt

	local layers = matchView.view.layers
	object.missilePool = Pool.new(function()
		return Kit.icon("missile", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(30, 30),
			ZIndex = 6,
			Parent = layers.Projectiles
		})
	end)

	return object
end

function TitanViews:puff(p: number, p2: number, p3: number, color13: Color3, p4: number)
	if self.puffs >= 3 then
		return
	end

	self.puffs += 1
	self.matchView.effects:puff(p, p2, p3, color13, p4)
end

function TitanViews:shakeAt(p: number, p2: number, p3: number, flag: boolean)
	if flag then
		self.matchView:shake(p3)
		Haptics.play("boom", (math.clamp(p3 / 16, 0.3, 1)))
	else
		local localPlayer = self.matchView.localPlayer
		local v12 = p - localPlayer.x
		local v13 = p2 - localPlayer.y
		local v14 = 1 - math.clamp(math.sqrt(v12 * v12 + v13 * v13) / 700, 0, 1)

		if v14 > 0 then
			self.matchView:shake(p3 * v14 * 0.6)

			if v14 > 0.4 then
				Haptics.play("boom", p3 / 16 * v14 * 0.6)
			end
		end
	end
end

function TitanViews:leap(data)
	local matchView = self.matchView
	local v12 = data.slot == matchView.slot
	self.ejects[data.slot] = nil
	local mech = self.mechs[data.slot]

	if mech and mech.boardStart then
		self:board(mech, matchView.players:getView(data.slot))
	end

	local mech2 = not (mech == nil) and mech.boarded
	self.leaps[data.slot] = {
		start = matchView.time,
		duration = data.time,
		height = data.height,
		toX = data.toX,
		toY = data.toY,
		radius = data.radius,
		jetAt = 0,
		mech = mech2,
		look = data.look,
		slam = data.slam
	}

	if v12 then
		matchView.localPlayer:startLeap(data.toX, data.toY, data.time)
	end

	local fx = matchView.pixel and matchView.pixel.fx

	if fx and data.look == "double" then
		fx:play("fx_jet_double", data.fromX, data.fromY + 14, { z = 4, life = 0.4 })
	end

	local effects = matchView.effects
	local v13 = data.fromY + 14
	effects:dust(data.fromX, v13, mech2 and 130 or 70, color7)

	for i = 1, 8 do
		effects:particle({
			x = data.fromX + (math.random() - 0.5) * 20,
			y = v13,
			vx = (math.random() - 0.5) * 160,
			vy = 30 + math.random() * 60,
			w = 5,
			h = 5,
			color = v10[(i - 1) % #v10 + 1],
			drag = 5,
			life = 0.25 + math.random() * 0.1
		})
	end

	Sounds.play("JetJump", v12 and 1 or matchView:volumeAt(data.fromX, data.fromY))
end

function TitanViews:updateLeaps(p: number)
	local matchView = self.matchView
	local players = matchView.players

	for k, leap in self.leaps do
		local view = players:getView(k)
		local v12 = (p - leap.start) / leap.duration

		if v12 >= 1 or not view then
			if view then
				view.lift = 0
			end

			self.leaps[k] = nil
			self:land(k, leap)
		else
			view.lift = leap.height * 4 * v12 * (1 - v12)

			if leap.jetAt <= p then
				leap.jetAt = p + 0.03
				local v13

				if leap.look == "meteor" then
					v13 = matchView.pixel and matchView.pixel.fx
				else
					v13 = false
				end

				if v13 then
					v13:play("fx_meteor_trail", view.x, view.y + 14 - view.lift, {
						z = 4,
						life = 0.25
					})
				end

				local x = view.x
				local v14 = view.y + 14 - view.lift
				local v15 = leap.mech and 26 or 7
				local v16 = leap.mech and 15 or 9

				for i = -1, 1, 2 do
					matchView.effects:particle({
						x = x + i * v15,
						y = v14,
						vx = i * 20 + (math.random() - 0.5) * 30,
						vy = 160 + math.random() * 80,
						w = v16,
						h = v16,
						color = v10[math.random(1, #v10)],
						drag = 6,
						life = 0.14 + math.random() * 0.06
					})
				end

				self:puff(x, v14 + 6, leap.mech and 16 or 9, color8, 0.35)
			end
		end
	end
end

function TitanViews:land(p: number, data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v12 = p == matchView.slot
	local toX = data.toX
	local toY = data.toY
	effects:dust(toX, toY + 14, data.mech and 170 or 120, color7)
	effects:ring(toX, toY, data.radius, color10)
	effects:ring(toX, toY, data.radius * 0.6, Color3.new(1, 1, 1))
	effects:gibs(toX, toY + 14, v9, data.mech and 16 or 10, 1)
	self:shakeAt(toX, toY, data.mech and 14 or 8, v12)
	local fx = data.slam and matchView.pixel and matchView.pixel.fx

	if fx then
		fx:play("fx_slam_crack", toX, toY + 14, { layer = "Aura", z = 2, life = 1.6 })
	end

	local v13 = v12 and 1 or matchView:volumeAt(toX, toY)
	Sounds.play("BunkerLand", v13 * 0.8, data.mech and 1 or 1.35)
	Sounds.play("Shockwave", v13 * 0.6, 1.1)
end

function TitanViews.dash(p, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, mine: boolean, visible: boolean)
	local mech = p.mechs[p2]

	if not mech then
		return
	end

	local matchView = p.matchView
	local time = matchView.time
	local v12 = p5 - p3
	local v13 = p6 - p4
	local v14 = math.max(0.001, (math.sqrt(v12 * v12 + v13 * v13)))
	mech.dash = {
		start = time,
		finish = time + p7,
		dirX = v12 / v14,
		dirY = v13 / v14,
		jetAt = 0,
		visible = visible,
		mine = mine,
		ended = false
	}

	if visible then
		local v15 = p4 + 14
		matchView.effects:dust(p3, v15, 90, color7)

		for i = 1, 6 do
			matchView.effects:particle({
				x = p3 + (math.random() - 0.5) * 26 * 2,
				y = v15 - math.random() * 6,
				vx = -v12 / v14 * 240 + (math.random() - 0.5) * 80,
				vy = -v13 / v14 * 240 * 0.5 + (math.random() - 0.5) * 40,
				w = 6,
				h = 6,
				color = v10[(i - 1) % #v10 + 1],
				drag = 6,
				life = 0.2 + math.random() * 0.1
			})
		end
	end

	local v15 = mine and 1 or matchView:volumeAt(p3, p4) * 0.5
	Sounds.play("JetJump", v15 * 0.6, 1.25)

	if mine then
		Haptics.play("stomp", 0.5)
	end
end

function TitanViews:updateDash(state, p: number, p2: number, p3: number)
	local dash = state.dash
	local matchView = self.matchView

	if p3 < dash.finish then
		state.lean = math.round(2 * dash.dirX)
		state.crouch = 1

		if dash.visible and dash.jetAt <= p3 then
			dash.jetAt = p3 + 0.03
			local v12 = p2 + 14
			local v13 = -dash.dirX * 240
			local vy = -dash.dirY * 240 * 0.5

			for i = -1, 1, 2 do
				matchView.effects:particle({
					x = p + i * 26,
					y = v12 - 4,
					vx = v13 + (math.random() - 0.5) * 40,
					vy = vy + 20 + (math.random() - 0.5) * 30,
					w = 12,
					h = 12,
					color = v10[math.random(1, #v10)],
					drag = 7,
					life = 0.12 + math.random() * 0.05
				})
			end

			local v14 = state.facing < 0 and -1 or 1
			matchView.effects:particle({
				x = p - v14 * 26,
				y = v12 - 62,
				vx = v13 - v14 * 60,
				vy = vy,
				w = 10,
				h = 10,
				color = v10[math.random(1, #v10)],
				drag = 7,
				life = 0.1 + math.random() * 0.05
			})

			self:puff(p - dash.dirX * 30, v12 + 2, 14, color8, 0.3)
		end
	else
		if not dash.ended then
			dash.ended = true

			if dash.visible then
				matchView.effects:dust(p, p2 + 14, 60, color7)
			end

			Sounds.play("MechStep", dash.mine and 0.8 or matchView:volumeAt(p, p2) * 0.5, 0.85 + math.random() * 0.1)

			if dash.mine then
				matchView:shake(3)
			end
		end

		local v12 = 1 - (p3 - dash.finish) / 0.16

		if v12 <= 0 then
			state.dash = nil
			state.lean = 0
			state.crouch = 0
		else
			state.lean = math.round(2 * dash.dirX * v12)
			state.crouch = v12 > 0.5 and 1 or 0
		end
	end
end

function TitanViews.ghostSource(p, p2: number)
	local mech = p.mechs[p2]

	if mech and mech.shown and mech.lift == 0 then
		return mech.root
	end

	return nil
end

function TitanViews:launchPoint(p: number)
	local mech = self.mechs[p]

	if mech and mech.landed and mech.body.IsLoaded then
		if mech.pixel then
			local time = self.matchView.time

			if not mech.podLastAt or time - mech.podLastAt > 1.5 then
				mech.podShots = 0
			end

			mech.podShots += 1
			mech.podSide = mech.podShots % 2 == 1 and 1 or 2
			mech.podLastAt = time
			mech.podKickAt = time
			return self.pixelArt:podAt(mech, mech.podShots)
		else
			local x = mech.x
			local v12 = mech.y + 14 - mech.bob - mech.lift
			return x + (vector2_4.X - vector2.X) * 0.26 * mech.facing, v12 + (vector2_4.Y - vector2.Y) * 0.26
		end
	else
		local view = self.matchView.players:getView(p)

		if not view then
			return nil, nil
		end

		local v12 = math.cos(view.aim) >= 0 and 1 or -1
		return view.x - v12 * 10, view.y + 14 - 56 - view.lift
	end
end

function TitanViews.overdrive(p, p2: number)
	local mech = p.mechs[p2]

	if mech then
		mech.hot = true
	end
end

function TitanViews:stomp(data)
	local matchView = self.matchView
	matchView.effects:dust(data.x, data.y + 14, data.radius * 1.4, color7)
	matchView.effects:ring(data.x, data.y, data.radius, color7)
	self:shakeAt(data.x, data.y, 8, data.slot == matchView.slot)
	Sounds.play("MechStep", matchView:volumeAt(data.x, data.y), 0.8)
end

function TitanViews:dropOldestMissile(flag: boolean)
	local missiles = self.missiles
	local slot = self.matchView.slot
	local v12 = 1e999
	local v13 = nil

	for k, missile in missiles do
		if not ((missile.slot == slot) == flag and missile.launchAt < v12) then
			continue
		end

		v12 = missile.launchAt
		v13 = k
	end

	if v13 then
		local missile = missiles[v13]

		if missile.visual then
			self.missilePool:release(missile.visual)
		end

		missiles[v13] = missiles[#missiles]
		missiles[#missiles] = nil
	end
end

function TitanViews:rockets(data)
	local matchView = self.matchView
	local time = matchView.time
	local v12 = data.slot == matchView.slot
	local count = 0
	local v13 = v12 and 64 or 48

	for _, missile in self.missiles do
		if (missile.slot == matchView.slot) == v12 then
			count += 1
		end
	end

	local shooterPosition, v14 = matchView:shooterPosition(data.slot)
	Sounds.play(
		"RocketLaunch",
		v12 and 0.9 or not (shooterPosition and v14) and 0.3 or matchView:volumeAt(shooterPosition, v14) * 0.6,
		0.9 + math.random() * 0.2
	)

	for k, id in data.ids do
		if v13 <= count then
			self:dropOldestMissile(v12)
		else
			count += 1
		end

		local missiles = self.missiles
		local v15 = {
			slot = data.slot,
			id = id,
			launchAt = 0,
			arriveAt = 0,
			side = 0,
			launched = false,
			sounded = 0,
			smokeAt = 0
		}
		local v16

		if data.pair then
			v16 = (k - 1) // 2
		else
			v16 = k - 1
		end

		v15.launchAt = time + v16 * data.gap
		v15.arriveAt = time + data.times[k]
		v15.side = k % 2 == 0 and 1 or -1

		v15.sounded = k == 1
		table.insert(missiles, v15)
	end
end

function TitanViews:updateMissiles(p: number)
	local matchView = self.matchView
	local views = matchView.enemies.views
	local missiles = self.missiles

	for i = #missiles, 1, -1 do
		local missile = missiles[i]

		if p < missile.launchAt then
			continue
		end

		if not missile.launched then
			local launchPoint, fromY, v12, v13 = self:launchPoint(missile.slot)

			if launchPoint then
				missile.launched = true
				missile.fromX = launchPoint
				missile.fromY = fromY
				missile.dirX = v12 or 0
				missile.dirY = v13 or -1
				missile.visual = self.missilePool:acquire()

				if not missile.sounded then
					local v14 = missile.slot == matchView.slot
					Sounds.play(
						"RocketLaunch",
						v14 and 0.9 or matchView:volumeAt(launchPoint, fromY) * 0.6,
						0.9 + math.random() * 0.2
					)
				end

				if v12 then
					self:puff(launchPoint - v12 * 50, fromY - v13 * 50, 12, color8, 0.4)
				else
					self:puff(launchPoint, fromY, 12, color8, 0.4)
				end

				matchView.effects:particle({
					x = launchPoint,
					y = fromY,
					vx = (math.random() - 0.5) * 40,
					vy = -140 - math.random() * 60,
					w = 6,
					h = 6,
					color = v10[math.random(1, 2)],
					drag = 8,
					life = 0.1
				})
			else
				missiles[i] = missiles[#missiles]
				missiles[#missiles] = nil
				continue
			end
		end

		local view = views[missile.id]

		if view then
			local x = view.x
			local toY = view.y - view.radius * 0.6
			missile.toX = x
			missile.toY = toY
		end

		local v12 = math.clamp((p - missile.launchAt) / math.max(0.05, missile.arriveAt - missile.launchAt), 0, 1)

		if v12 >= 1 or not missile.toX then
			self.missilePool:release(missile.visual)
			missiles[i] = missiles[#missiles]
			missiles[#missiles] = nil
		else
			local fromX = missile.fromX
			local fromY = missile.fromY
			local dirX = missile.dirX
			local dirY = missile.dirY
			local v13 = fromX + dirX * 150 - dirY * missile.side * 70
			local v14 = fromY + dirY * 150 + dirX * missile.side * 70
			local toX = missile.toX
			local toY = missile.toY
			local v15 = 1 - v12
			local v16 = v15 * v15 * fromX + v15 * 2 * v12 * v13 + v12 * v12 * toX
			local v17 = v15 * v15 * fromY + v15 * 2 * v12 * v14 + v12 * v12 * toY
			local v18 = v15 * 2 * (v13 - fromX) + v12 * 2 * (toX - v13)
			local v19 = v15 * 2 * (v14 - fromY) + v12 * 2 * (toY - v14)
			local visual = missile.visual
			visual.Position = UDim2.fromScale(v16, v17)
			visual.Rotation = math.deg((math.atan2(v19, v18)))

			if missile.smokeAt <= p then
				missile.smokeAt = p + 0.03
				local v20 = math.max(0.001, (math.sqrt(v18 * v18 + v19 * v19)))
				self:puff(v16 - v18 / v20 * 30 * 0.45, v17 - v19 / v20 * 30 * 0.45, 6, color8, 0.35)
			end
		end
	end
end

local function placeSprite(p, list, vector2_9: Vector2, facing: number, bob: number)
	local item = list[3]
	local item2 = list[4]
	p.Size = UDim2.fromOffset(item * 0.26, item2 * 0.26)
	local v12 = (vector2_9.Y - vector2.Y) * 0.26 - bob

	if facing > 0 then
		p.ImageRectOffset = Vector2.new(list[1], list[2])
		p.ImageRectSize = Vector2.new(item, item2)
		p.Position = UDim2.fromOffset((vector2_9.X - vector2.X) * 0.26, v12)
	else
		p.ImageRectOffset = Vector2.new(list[1] + item, list[2])
		p.ImageRectSize = Vector2.new(-item, item2)
		p.Position = UDim2.fromOffset(-(vector2_9.X + item - vector2.X) * 0.26, v12)
	end
end

local function placeLeg(leg, facing: number, p: number)
	local def = leg.def
	local v12 = def.rect[3]
	local v13 = def.rect[4]
	local image = leg.image
	image.Size = UDim2.fromOffset(v12 * 0.26, v13 * 0.26 * p)
	local v14 = -(def.hip.Y - def.at.Y) * 0.26 * p

	if facing > 0 then
		image.ImageRectOffset = Vector2.new(def.rect[1], def.rect[2])
		image.ImageRectSize = Vector2.new(v12, v13)
		image.Position = UDim2.fromOffset(-(def.hip.X - def.at.X) * 0.26, v14)
	else
		image.ImageRectOffset = Vector2.new(def.rect[1] + v12, def.rect[2])
		image.ImageRectSize = Vector2.new(-v12, v13)
		image.Position = UDim2.fromOffset(-(def.at.X + v12 - def.hip.X) * 0.26, v14)
	end
end

local function placeArm(image, facing: number, p: number)
	local v12 = v4[3]
	local v13 = v4[4]

	if facing > 0 then
		image.ImageRectOffset = Vector2.new(v4[1], v4[2])
		image.ImageRectSize = Vector2.new(v12, v13)
		image.Position = UDim2.fromOffset(-vector2_6.X * 0.26 - p, -vector2_6.Y * 0.26)
	else
		image.ImageRectOffset = Vector2.new(v4[1] + v12, v4[2])
		image.ImageRectSize = Vector2.new(-v12, v13)
		image.Position = UDim2.fromOffset(-(v12 - vector2_6.X) * 0.26 + p, -vector2_6.Y * 0.26)
	end
end

local function socketOffset(vector2_9: Vector2, p: number) -- 4 equivalent calls inferred from this helper
	return (vector2_9.X - vector2.X) * 0.26 * p, (vector2_9.Y - vector2.Y) * 0.26
end

local function mechImages(mech)
	return {
		mech.body,
		mech.underlay,
		mech.near.image,
		mech.far.image,
		mech.legs[1].image,
		mech.legs[2].image
	}
end

function TitanViews:setRoster(items)
	for _, item in items do
		local class = Classes[item.class]

		if class and table.find(class.gears, "TitanMech") then
			self:warm()
			break
		end
	end
end

function TitanViews:warm()
	if self.warmLabel then
		return
	end

	self.warmSince = self.matchView.time

	local image = self.mechImage
	local v12 = v

	if self.pixelArt then
		image = self.pixelArt.image
		v12 = self.pixelArt.warmRect
	end

	self.warmLabel = Create("ImageLabel", {
		Name = "TitanArt",
		Size = UDim2.fromOffset(2, 2),
		BackgroundTransparency = 1,
		Image = image,
		ImageRectOffset = Vector2.new(v12[1], v12[2]),
		ImageRectSize = Vector2.new(v12[3], v12[4]),
		Parent = self.matchView.view.gameGui
	})
end

function TitanViews:checkArt(warmSince: number)
	if warmSince < self.artCheckAt then
		return
	end

	self.artCheckAt = warmSince + 0.5
	local warmLabel = self.warmLabel

	if warmLabel.IsLoaded then
		self.artReady = true
		return
	end

	if self.pixelArt or self.mechImage == "rbxassetid://127966369596095" then
		return
	end

	local assetFetchStatus = ContentProvider:GetAssetFetchStatus(self.mechImage)

	if
		assetFetchStatus ~= Enum.AssetFetchStatus.Failure
		and assetFetchStatus ~= Enum.AssetFetchStatus.TimedOut
		and warmSince - self.warmSince < 20
	then
		return
	end

	warn(`[Titan] mech art failed to load ({assetFetchStatus.Name}), switching to the backup copy`)
	self.mechImage = "rbxassetid://127966369596095"
	self.warmSince = warmSince
	warmLabel.Image = "rbxassetid://127966369596095"

	for _, mech in self.mechs do
		for _, v12 in mechImages(mech) do
			v12.Image = "rbxassetid://127966369596095"
		end
	end
end

function TitanViews:createCockpit(parent, options)
	local v12 = Create("CanvasGroup", {
		Name = "Cockpit",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(23.92, 23.92),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 6,
		Visible = false,
		Parent = parent
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })

	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.06),
		Size = UDim2.fromScale(0.7, 0.18),
		BackgroundColor3 = color2,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = v12
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })

	local pilot = PartsCharacter.new(v12, options or {}, 34)
	pilot:setWeapon(nil)
	pilot.root.Position = UDim2.new(0.5, 0, 0.5, 24.48)
	pilot.root.ZIndex = 2
	pilot.shadow.Visible = false
	local glass = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color3,
		BackgroundTransparency = 0.76,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = v12
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })

	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.3, 0.26),
		Size = UDim2.fromScale(0.26, 0.15),
		Rotation = -35,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = v12
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })

	return { group = v12, pilot = pilot, glass = glass, flashAt = nil }
end

function TitanViews:createMech(slot: number)
	self:warm()
	local matchView = self.matchView
	local layers = matchView.view.layers
	local view = matchView.players:getView(slot)
	local mechImage = self.mechImage
	local v12 = Create("Frame", {
		Name = "Titan",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = layers.Players
	})
	local shadow

	if matchView.pixel then
		shadow = PixelUi.flatGlow(matchView.pixel.unit, {
			Size = UDim2.fromOffset(vector2_8.X, vector2_8.Y),
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = 0.68,
			ZIndex = 0,
			Parent = layers.Aura
		}, false, 2)
	else
		shadow = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(vector2_8.X, vector2_8.Y),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.68,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = layers.Aura
		}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	end

	local v13 = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = v12
	})

	local function image(zIndex: number, parent, color13: Color3?)
		return Create("ImageLabel", {
			BackgroundTransparency = 1,
			Image = mechImage,
			ImageColor3 = color13 or Color3.new(1, 1, 1),
			ZIndex = zIndex,
			Parent = parent
		})
	end

	local function pivot(zIndex: number) -- 2 equivalent calls inferred from this helper
		return Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = zIndex,
			Parent = v13
		})
	end

	local function arm(zIndex: number, color13: Color3)
		local pivot2 = pivot(zIndex) -- inferred equivalent call
		local image2 = image(zIndex, pivot2, color13)
		image2.Size = UDim2.fromOffset(v4[3] * 0.26, v4[4] * 0.26)
		return { pivot = pivot2, image = image2, kick = 0 }
	end

	local function leg(zIndex: number, def) -- 2 equivalent calls inferred from this helper
		local pivot2 = pivot(zIndex) -- inferred equivalent call
		return { pivot = pivot2, image = image(zIndex, pivot2), def = def }
	end

	local v14 = nil
	local far, underlay, body, cockpit, near, v15, v16

	if self.pixelArt then
		local gearDefFor = matchView:gearDefFor(slot, "TitanMech")
		local v17 = gearDefFor and gearDefFor.mastery and gearDefFor.mastery.megaMech ~= nil
		v14 = self.pixelArt:build(v13, view and view.character.look, v17)

		far = v14.far
		underlay = v14.underlay
		body = v14.body
		cockpit = v14.cockpit
		near = v14.near
		v15 = v14.legs[1]
		v16 = v14.legs[2]
	else
		far = arm(1, color4)
		underlay = image(2, v13)
		v16 = leg(3, def3) -- inferred equivalent call
		v15 = leg(4, def2) -- inferred equivalent call

		body = image(5, v13)
		cockpit = self:createCockpit(v13, view and view.character.look)
		near = arm(7, Color3.new(1, 1, 1))
	end

	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(80, 40),
		FontFace = Style.font.display,
		TextSize = 34,
		TextColor3 = color5,
		Outline = 3,
		ZIndex = 8,
		Visible = false,
		Parent = v13
	})

	local unit = matchView.pixel and matchView.pixel.unit
	local bar, hpFill, hpPixel = PlayerViews.createBar(layers.Players, 64, 8, Style.color.hp, unit)
	local mech = {
		hpBar = bar,
		hpFill = hpFill,
		hpPixel = hpPixel,
		hpShare = self.mechHp[slot] or 1,
		lowShare = TitanMech.lowShare or 0.3,
		hitAt = -1e999,
		slot = slot,
		root = v12,
		art = v13,
		shadow = shadow,
		body = body,
		underlay = underlay,
		cockpit = cockpit,
		near = near,
		far = far,
		legs = { v15, v16 },
		countdown = label,
		facing = 0,
		placedFacing = 0,
		placedBob = nil,
		x = 0,
		y = 0,
		lastX = nil,
		lastY = nil,
		bob = 0,
		lift = 0,
		walkPhase = 0,
		walkBlend = 0,
		lastStep = 0,
		shots = 0,
		landed = false,
		boardStart = nil,
		boarded = false,
		shown = false,
		alarmOn = false,
		pixel = v14 and v14.pixel
	}

	self.mechs[slot] = mech
	return mech
end

function TitanViews:removeMech(p: number)
	local mech = self.mechs[p]

	if not mech then
		return
	end

	mech.root:Destroy()
	mech.shadow:Destroy()
	mech.hpBar:Destroy()

	if mech.beacon then
		mech.beacon:Destroy()
	end

	self.mechs[p] = nil
	local view = self.matchView.players:getView(p)

	if view then
		view.mech = false

		if mech.boardStart then
			view.lift = 0
		end
	end
end

function TitanViews:mech(data)
	local matchView = self.matchView
	local time = matchView.time
	self.ejects[data.slot] = nil
	self:removeMech(data.slot)
	local mech = self:createMech(data.slot)
	mech.dropStart = time
	mech.dropTime = data.drop
	self.mechHp[data.slot] = 1
	mech.hpShare = 1
	mech.lowShare = data.low or mech.lowShare
	mech.untilTime = time + data.drop + data.duration
	local untilGear

	if matchView.gearNow then
		untilGear = matchView:gearNow() + data.drop + data.duration
	end

	mech.untilGear = untilGear
	mech.art.Parent = matchView.view.layers.Effects
	mech.art.ZIndex = 900000

	if matchView.pixel then
		mech.pixelBeacon = true
	else
		mech.beacon = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(vector2_8.X * 1.4, vector2_8.Y * 1.4),
			BackgroundColor3 = color12,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = matchView.view.layers.Aura
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIStroke", { Color = color12, Thickness = 3 })
		})
	end

	local v12 = data.slot == matchView.slot

	if v12 then
		matchView.localPlayer:setSpeedScale(1 + TitanMech.moveSpeed, mech.untilTime)
	end

	local view = matchView.players:getView(data.slot)
	Sounds.play("MechAlarm", v12 and 0.8 or not view and 0 or matchView:volumeAt(view.x, view.y) * 0.6, 0.7)
end

function TitanViews:placePixelBeacon(state, p: number, p2: number, p3: number, p4: number)
	local unit = self.matchView.pixel.unit
	local beaconCols = math.max(4, math.round(vector2_8.X * p3 / unit / 2) * 2)
	local beaconRows = math.max(4, math.round(vector2_8.Y * p3 / unit / 2) * 2)

	if not state.beacon or beaconCols ~= state.beaconCols or beaconRows ~= state.beaconRows then
		if state.beacon then
			state.beacon:Destroy()
		end

		local ellipse = PixelUi.ellipse(
			self.matchView.view.layers.Aura,
			beaconCols,
			beaconRows,
			color12,
			color12,
			unit,
			1,
			1,
			0
		)
		ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
		ellipse.Size = UDim2.fromScale(beaconCols * unit, beaconRows * unit)
		state.beacon = ellipse
		state.beaconCols = beaconCols
		state.beaconRows = beaconRows
		state.beaconFill = nil
	end

	state.beacon.Position = UDim2.fromScale(math.round(p / unit) * unit, math.round(p2 / unit) * unit)
	local beaconFill = math.round(p4 / 0.05) * 0.05

	if beaconFill ~= state.beaconFill then
		state.beaconFill = beaconFill

		for _, child in state.beacon:GetChildren() do
			if child.Name == "Fill" then
				PixelUi.paintRun(child, nil, beaconFill)
			end
		end
	end
end

function TitanViews:landMech(state)
	local matchView = self.matchView
	local effects = matchView.effects
	state.landed = true
	state.boardStart = matchView.time
	state.art.Parent = state.root
	state.art.ZIndex = 1
	state.art.Position = UDim2.new()

	if state.beacon then
		state.beacon:Destroy()
		state.beacon = nil
	end

	local v12 = state.slot == matchView.slot
	local x = state.x
	local v13 = state.y + 14
	effects:dust(x, v13, 170, color7)
	effects:gibs(x, v13, v9, 14, 1.3)
	effects:gibs(x, v13, v8, 4, 1)
	effects:ring(state.x, state.y, TitanMech.landRadius, color11)
	effects:ring(state.x, state.y, TitanMech.landRadius * 0.6, color11)
	effects:burst(x, v13 - 20, 50, Color3.new(1, 1, 1))
	self:shakeAt(state.x, state.y, 14, v12)
	local v14 = v12 and 1 or matchView:volumeAt(state.x, state.y)
	Sounds.play("BunkerLand", v14)
	Sounds.play("JetJump", v14 * 0.45, 1.4)
end

function TitanViews:board(state, p)
	local matchView = self.matchView
	state.boardStart = nil
	state.boarded = true

	if p then
		p.lift = 0
	end

	state.cockpit.flashAt = matchView.time
	state.root.ZIndex = math.floor(state.y / 4) + 1000
	local v12 = state.slot == matchView.slot and 1 or matchView:volumeAt(state.x, state.y)
	Sounds.play("MetalClang", v12 * 0.7, 0.8)
	Sounds.play("MechPowerUp", v12 * 0.9)
	local cockpitAt, v13 = self:cockpitAt(state)
	matchView.effects:burst(cockpitAt, v13, 16, color3)
end

function TitanViews:mechEnd(data)
	local matchView = self.matchView
	local mech = self.mechs[data.slot]
	local x = data.x
	local y = data.y
	local v12

	if mech then
		x = mech.x
		y = mech.y
		v12 = mech.shown
	else
		v12 = false
	end

	self:removeMech(data.slot)
	local v13 = data.slot == matchView.slot

	if v13 then
		matchView.localPlayer:setSpeedScale(1, 0)
	end

	local effects = matchView.effects

	if v12 and not self.leaps[data.slot] then
		self.ejects[data.slot] = matchView.time
		local view = matchView.players:getView(data.slot)

		if view then
			view.lift = lift
		end
	end

	if not data.blast then
		effects:dust(x, y + 14, 100, color7)
		return
	end

	local radius = data.radius or TitanMech.blastRadius

	if data.mega then
		effects:ring(x, y, radius * 1.15, v7[1])
	end

	effects:burst(x, y - 40, radius * 0.45, v7[1])
	effects:burst(x, y - 20, radius * 0.7, v7[2])
	effects:ring(x, y, radius, v7[2])
	effects:ring(x, y, radius * 0.6, Color3.new(1, 1, 1))
	effects:dust(x, y + 14, radius * 1.1, color7)
	effects:gibs(x, y, v8, 16, 1.7)
	effects:gibs(x, y, v7, 10, 1.2)

	for i = 1, 6 do
		local v14 = i / 6 * 3.141592653589793 * 2
		effects:puff(x + math.cos(v14) * 40, y - 40 + math.sin(v14) * 24, 26, color9, 0.9)
	end

	self:shakeAt(x, y, 16, v13)
	local v14 = v13 and 1 or matchView:volumeAt(x, y)
	Sounds.play("Explosion", v14)
	Sounds.play("BunkerLand", v14 * 0.8, 0.8)
end

function TitanViews:updateEjects(p: number)
	local matchView = self.matchView

	for k, eject in self.ejects do
		local view = matchView.players:getView(k)
		local v12 = (p - eject) / 0.6

		if view and not (v12 >= 1) then
			view.lift = lift * (1 - v12 * v12) + 280 * v12 * (1 - v12)
		else
			self.ejects[k] = nil

			if view then
				view.lift = 0
				matchView.effects:dust(view.x, view.y + 14, 50, color7)
			end
		end
	end
end

function TitanViews:setFlag(p: number, flag: boolean)
	local mech = self.mechs[p]

	if flag and not mech then
		local mech2 = self:createMech(p)
		mech2.untilTime = 1e999
		mech2.fromFlag = true
		local view = self.matchView.players:getView(p)

		if view then
			local x = view.x
			local y = view.y
			mech2.x = x
			mech2.y = y
		end

		mech2.landed = true
		mech2.boarded = true
	elseif not flag and mech and mech.landed and (mech.fromFlag or self.matchView.time > mech.untilTime + 1) then
		self:removeMech(p)
	end
end

function TitanViews.hasMech(p, p2: number): boolean
	return p.mechs[p2] ~= nil
end

function TitanViews.isPiloting(p, p2: number)
	local mech = p.mechs[p2]
	return mech ~= nil and mech.landed
end

function TitanViews:socketAt(data, p)
	if data.pixel then
		return self.pixelArt:socketAt(data, p)
	end

	local v12 = if p == data.near then vector2_2 else vector2_3
	local v13, v14 = socketOffset(v12, data.facing) -- inferred equivalent call
	return data.x + v13, data.y + 14 - data.bob - data.lift + v14
end

function TitanViews:cockpitAt(data)
	if data.pixel then
		return self.pixelArt:cockpitAt(data)
	end

	local v12, v13 = socketOffset(vector2_5, data.facing == 0 and 1 or data.facing) -- inferred equivalent call
	return data.x + v12, data.y + 14 - data.bob - data.lift + v13
end

local function armAngle(p: number, p2: number, p3: number, p4: number, facing: number) -- 5 equivalent calls inferred from this helper
	local v12 = math.atan2(p4 - p2, p3 - p)

	if not (facing > 0) then
		v12 = 3.141592653589793 - v12
	end

	local v13 = math.clamp(math.atan2(math.sin(v12), (math.cos(v12))), -1.0821041362364843, 1.2566370614359172)

	if facing > 0 then
		return v13
	end

	return 3.141592653589793 - v13
end

function TitanViews.squadMech(p, p2: number, p3: number, tint: Color3)
	local pixelArt = p.pixelArt

	if not pixelArt then
		return nil
	end

	local matchView = p.matchView
	local layers = matchView.view.layers
	local v12 = Create("Frame", {
		Name = "TitanSquad",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = layers.Players
	})

	local art = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = v12
	})
	local flatGlow = PixelUi.flatGlow(matchView.pixel.unit, {
		Size = UDim2.fromOffset(vector2_8.X, vector2_8.Y),
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.68,
		ZIndex = 0,
		Parent = layers.Aura
	}, false, 2)

	local v13 = pixelArt:build(art, nil, false, { noPilot = true, squad = true, tint = tint })
	v13.cockpit.group.Visible = true
	return {
		root = v12,
		art = art,
		shadow = flatGlow,
		body = v13.body,
		underlay = v13.underlay,
		cockpit = v13.cockpit,
		near = v13.near,
		far = v13.far,
		legs = { v13.legs[1], v13.legs[2] },
		facing = 1,
		x = p2,
		y = p3,
		lastX = nil,
		lastY = nil,
		bob = 0,
		lift = 0,
		shadowLift = nil,
		walkPhase = 0,
		walkBlend = 0,
		lastStep = 0,
		seed = math.random() * 10,
		pixel = v13.pixel
	}
end

function TitanViews.updateSquadMech(p, state, p2: number, p3: number, lastX: number, lastY: number, p4: number, p5: number)
	local matchView = p.matchView
	state.x = lastX
	state.y = lastY
	state.facing = math.cos(p4) >= 0 and 1 or -1
	local v12

	if state.lastX then
		local v13 = lastX - state.lastX
		local v14 = lastY - state.lastY
		v12 = math.sqrt(v13 * v13 + v14 * v14)
	else
		v12 = 0
	end

	state.lastX = lastX
	state.lastY = lastY
	local v13

	if p5 <= 0 and p2 > 0 then
		v13 = p2 * 25 < v12
	else
		v13 = false
	end

	if v13 then
		state.walkPhase += p2 * 8
		local lastStep = math.sin(state.walkPhase) >= 0 and 1 or -1

		if lastStep ~= state.lastStep then
			state.lastStep = lastStep
			matchView.effects:dust(lastX + lastStep * 26 * state.facing, lastY + 14, 46, color7)
			Sounds.play("MechStep", matchView:volumeAt(lastX, lastY) * 0.45, 0.9 + math.random() * 0.15)
		end
	end

	local v14 = state.walkBlend + ((v13 and 1 or 0) - state.walkBlend) * math.min(1, p2 * 8)
	state.walkBlend = v14 < 0.01 and 0 or v14
	local v15 = -math.max(0, (math.sin(p3 * 2.2 + state.seed))) * 1.2
	state.bob = v15 + ((1 - math.abs((math.sin(state.walkPhase)))) * -3 - v15) * state.walkBlend

	if state.stompAt then
		local v16 = p3 - state.stompAt

		if v16 < 0.28 then
			state.bob -= math.sin(v16 / 0.28 * 3.141592653589793) * 7
		else
			state.stompAt = nil
		end
	end

	state.lean = not (state.firedAt and p3 - state.firedAt < 0.06) and 0 or -state.facing

	if state.podKickAt then
		local v16 = p3 - state.podKickAt
		state.podKick = v16 < 0.035 and 2 or v16 < 0.09 and 1 or 0

		if v16 >= 0.09 then
			state.podKickAt = nil
		end
	end

	state.podEmpty = state.podLastAt and p3 - state.podLastAt <= 1.5 and state.podShots or 0
	state.lift = p5
	state.root.Position = UDim2.fromScale(p.pixelArt:origin(state))
	state.root.ZIndex = math.floor(lastY / 4) + 1000
	state.shadow.Position = UDim2.fromScale(lastX, lastY + 14)

	if p5 ~= state.shadowLift then
		state.shadowLift = p5
		local v16 = math.round(math.clamp(p5 / 400, 0, 0.6) / 0.6 * 3) / 3 * 0.6
		state.shadow.Size = UDim2.fromOffset(vector2_8.X * (1 - v16), vector2_8.Y * (1 - v16))
	end

	p.pixelArt:pose(state)
	local v16 = lastX + math.cos(p4) * 320
	local v17 = lastY - 30 + math.sin(p4) * 320

	for _, v18 in { state.far, state.near } do
		local socketAt, v19 = p.pixelArt:socketAt(state, v18)
		v18.kick *= math.exp(p2 * -22)
		p.pixelArt:placeArm(
			state,
			v18,
			armAngle(socketAt, v19, v16, v17, state.facing), -- inferred equivalent call
			not (v18.kick > 0.2) and 0 or v18.kick
		)
	end
end

function TitanViews.fireSquadMech(p, state, p2: number, flag: boolean, firedAt: number, value: number?, value2: number?)
	local matchView = p.matchView
	local v12, v13

	if state then
		state.kickSide = not state.kickSide
		local v14 = if state.kickSide then state.near else state.far
		local v15 = state.x + math.cos(p2) * 320
		local v16 = state.y - 30 + math.sin(p2) * 320
		local socketAt, v17 = p.pixelArt:socketAt(state, v14)
		local v18 = armAngle(socketAt, v17, v15, v16, state.facing) -- inferred equivalent call
		v12, v13 = p.pixelArt:muzzleAt(state, v14, v18)
		p2 = math.atan2(v16 - v13, v15 - v12)
		v14.kick = 7
		state.firedAt = firedAt

		if v14 == state.near then
			matchView.effects:casing(socketAt, v17 + 8, v18)
		end
	else
		v13 = (value2 or 0) - 60
		v12 = value or 0
	end

	matchView.bullets:spawn(v12, v13, p2, v11, nil, nil, nil, nil, -TitanMech.gun.muzzleHeight)
	local shots = matchView.pixel and matchView.pixel.fx and matchView.pixel.fx.shots

	if shots and shots.claimMuzzle then
		shots:claimMuzzle(nil, nil)
	end

	matchView.effects:muzzleFlash(v12, v13, p2, 16)
	Sounds.play("Minigun", flag and 0.6 or matchView:volumeAt(v12, v13) * 0.45, 0.74)
end

function TitanViews.stompSquadMech(p, state, stompAt: number, p2: number)
	local matchView = p.matchView
	state.stompAt = stompAt
	local x = state.x
	local v12 = state.y + 14
	matchView.effects:dust(x - 26, v12, 60, color7)
	matchView.effects:dust(x + 26, v12, 60, color7)
	matchView.effects:pulse(x, v12, p2, color7, 0.3)
	Sounds.play("MechStep", matchView:volumeAt(x, v12) * 0.8, 0.7)
end

function TitanViews.squadLaunch(p, state, p2: number)
	if not state.podLastAt or p2 - state.podLastAt > 1.5 then
		state.podShots = 0
	end

	state.podShots = (state.podShots or 0) + 1
	state.podSide = state.podShots % 2 == 1 and 1 or 2
	state.podLastAt = p2
	state.podKickAt = p2
	local podAt, v12 = p.pixelArt:podAt(state, state.podShots)
	return podAt, v12
end

function TitanViews.removeSquadMech(_, p)
	p.root:Destroy()
	p.shadow:Destroy()
end

function TitanViews:fireArm(p: number, p2: number, p3: number, p4: number, flag: boolean)
	local matchView = self.matchView
	local mech = self.mechs[p]
	local v12 = p2 + math.cos(p4) * 320
	local v13 = p3 + math.sin(p4) * 320

	if mech and mech.landed and mech.facing ~= 0 and mech.body.IsLoaded then
		local v14 = if mech.shots % 2 == 0 then mech.near else mech.far
		mech.shots += 1
		local socketAt, v15 = self:socketAt(mech, v14)
		local v16 = armAngle(socketAt, v15, v12, v13, mech.facing) -- inferred equivalent call

		if mech.pixel then
			p2, p3 = self.pixelArt:muzzleAt(mech, v14, v16)
		else
			p2 = socketAt + math.cos(v16) * v6
			p3 = v15 + math.sin(v16) * v6
		end

		p4 = math.atan2(v13 - p3, v12 - p2)
		v14.kick = 7

		if v14 == mech.near then
			matchView.effects:casing(socketAt, v15 + 8, v16)
		end
	end

	matchView.bullets:spawn(p2, p3, p4, v11, nil, nil, nil, nil, -TitanMech.gun.muzzleHeight)

	local shots = matchView.pixel and matchView.pixel.fx and matchView.pixel.fx.shots

	if shots and shots.claimMuzzle then
		shots:claimMuzzle(nil, nil)
	end

	matchView.effects:muzzleFlash(p2, p3, p4, 16)
	Sounds.play("Minigun", flag and 0.9 or matchView:volumeAt(p2, p3) * 0.55, 0.78)
end

function TitanViews:updateCockpit(data, p: number)
	local cockpit = data.cockpit

	if not cockpit.group.Visible then
		return
	end

	if data.pixel then
		self.pixelArt:updatePilot(data, p)
	else
		local v12, v13 = socketOffset(vector2_5, data.facing) -- inferred equivalent call
		cockpit.group.Position = UDim2.fromOffset(v12, v13 - data.bob)
		local pilot = cockpit.pilot
		pilot:setFacing(data.facing)
		pilot:setPose(PartsCharacter.idlePose(p))
	end

	if cockpit.flashAt then
		local v12 = (p - cockpit.flashAt) / 0.35

		if v12 >= 1 then
			cockpit.flashAt = nil
			cockpit.glass.BackgroundTransparency = 0.76
		else
			cockpit.glass.BackgroundTransparency = 0.15 + 0.61 * v12
		end
	end
end

function TitanViews:updateMechs(p: number, p2: number)
	local matchView = self.matchView
	local players = matchView.players
	local localPlayer = matchView.localPlayer

	for k, mech in self.mechs do
		local view = players:getView(k)

		if view then
			local v12 = k == matchView.slot
			local x = view.x
			local y = view.y
			local aim = if v12 then localPlayer.aim else view.aim
			mech.x = x
			mech.y = y
			local facing = math.cos(aim) >= 0 and 1 or -1
			mech.facing = facing

			if mech.landed then
				if mech.boardStart then
					local v13 = (p2 - mech.boardStart) / 0.34

					if v13 >= 1 then
						self:board(mech, view)
					else
						view.lift = lift * v13 + 160 * v13 * (1 - v13)
					end
				end

				local isLoaded = mech.boarded and mech.body.IsLoaded

				if isLoaded ~= mech.shown then
					mech.shown = isLoaded
					mech.cockpit.group.Visible = isLoaded
					view.mech = isLoaded
				end

				local v13

				if mech.lastX then
					local v14 = x - mech.lastX
					local v15 = y - mech.lastY
					v13 = math.sqrt(v14 * v14 + v15 * v15)
				else
					v13 = 0
				end

				mech.lastX = x
				mech.lastY = y

				local v14 = not (self.leaps[k] == nil) and mech.boarded
				mech.lift = not v14 and 0 or view.lift
				local v15

				if mech.dash == nil then
					v15 = false
				else
					v15 = p2 < mech.dash.finish
				end

				if mech.dash then
					self:updateDash(mech, x, y, p2)
				end

				if mech.podKickAt then
					local v16 = p2 - mech.podKickAt
					mech.podKick = v16 < 0.035 and 2 or v16 < 0.09 and 1 or 0

					if v16 >= 0.09 then
						mech.podKickAt = nil
					end
				end

				mech.podEmpty = not (mech.podLastAt and p2 - mech.podLastAt <= 1.5) and 0 or mech.podShots
				local v16 = not (v14 or v15)

				if v16 then
					if p > 0 then
						v16 = p * 25 < v13
					else
						v16 = false
					end
				end

				if v16 then
					mech.walkPhase += p * 8
					local lastStep = math.sin(mech.walkPhase) >= 0 and 1 or -1

					if lastStep ~= mech.lastStep then
						mech.lastStep = lastStep
						local v17 = x + lastStep * 26 * facing
						matchView.effects:dust(v17, y + 14, 46, color7)
						Sounds.play(
							"MechStep",
							v12 and 0.75 or matchView:volumeAt(x, y) * 0.5,
							0.9 + math.random() * 0.15
						)

						if v12 then
							matchView:shake(2.5)
							Haptics.play("stomp", 0.55)
						end
					end
				end

				local v17 = mech.walkBlend + ((v16 and 1 or 0) - mech.walkBlend) * math.min(1, p * 8)
				mech.walkBlend = v17 < 0.01 and 0 or v17
				local v18 = -math.max(0, (math.sin(p2 * 2.2 + k))) * 1.2
				mech.bob = v18 + ((1 - math.abs((math.sin(mech.walkPhase)))) * -3 - v18) * mech.walkBlend
				local zIndex = math.floor(y / 4) + 1000

				if mech.pixel then
					mech.root.Position = UDim2.fromScale(self.pixelArt:origin(mech))
				else
					mech.root.Position = UDim2.new(x, 0, y + 14, -mech.lift)
				end

				local root = mech.root

				if not mech.boarded then
					zIndex -= 1
				end

				root.ZIndex = zIndex
				mech.shadow.Position = UDim2.fromScale(x, y + 14)

				if mech.lift ~= mech.shadowLift then
					mech.shadowLift = mech.lift
					local v19 = math.clamp(mech.lift / 220, 0, 0.45)

					if self.matchView.pixel then
						v19 = math.round(v19 / 0.45 * 3) / 3 * 0.45
					end

					local v20 = 1 - v19
					mech.shadow.Size = UDim2.fromOffset(vector2_8.X * v20, vector2_8.Y * v20)
				end

				self:poseMech(mech)
				self:aimArms(mech, view, aim, p)
				self:updateCockpit(mech, p2)
				self:updateMechBar(mech, x, y, p, p2)
				local v19

				if mech.untilGear then
					v19 = mech.untilGear - self.matchView:gearNow()
				else
					v19 = mech.untilTime - p2
				end

				local v20 = mech.hpShare < mech.lowShare

				if v19 <= 3 or v20 then
					v20 = v19 > 0
				end

				if v20 then
					local alarmOn = math.floor(p2 / ((v19 > 1 and mech.hpShare > mech.lowShare * 0.5 and 0.5 or 0.25) / 2)) % 2 == 0

					if alarmOn ~= mech.alarmOn then
						mech.alarmOn = alarmOn

						if mech.pixel then
							self.pixelArt:setAlarm(mech, alarmOn, color5)
						else
							local imageColor

							if alarmOn then
								imageColor = color5
							else
								imageColor = Color3.new(1, 1, 1)
							end

							for _, v21 in {
								mech.body,
								mech.near.image,
								mech.legs[1].image,
								mech.legs[2].image
							} do
								v21.ImageColor3 = imageColor
							end

							local image = mech.far.image
							local imageColor2

							if alarmOn then
								imageColor2 = color6
							else
								imageColor2 = color4
							end

							image.ImageColor3 = imageColor2
						end

						if alarmOn then
							Sounds.play(
								"MechAlarm",
								v12 and 0.8 or matchView:volumeAt(x, y) * 0.4,
								math.max(0, 3 - v19) * 0.12 + 1
							)
						end
					end

					local v21 = math.ceil(v19)
					mech.countdown.Visible = v19 <= 3

					if mech.countdown.Text ~= tostring(v21) then
						mech.countdown.Text = tostring(v21)
					end

					local v22 = v19 - math.floor(v19)
					mech.countdown.TextSize = 30 + 14 * v22
				elseif mech.countdown.Visible then
					mech.countdown.Visible = false
				end
			else
				local v13 = math.clamp((p2 - mech.dropStart) / mech.dropTime, 0, 1)

				if mech.pixel then
					mech.art.Position = self.pixelArt:snapped(x, y + 14 - (1 - v13 * v13) * 520)
				else
					mech.art.Position = UDim2.new(x, 0, y + 14, (1 - v13 * v13) * -520)
				end

				mech.shadow.Position = UDim2.fromScale(x, y + 14)
				local v14

				if self.matchView.pixel then
					v14 = math.floor(v13 * 3) / 3
				else
					v14 = v13
				end

				local v15 = v14 * 0.65 + 0.35
				mech.shadow.Size = UDim2.fromOffset(vector2_8.X * v15, vector2_8.Y * v15)

				if mech.pixelBeacon then
					local v16 = math.sin(p2 * 18) * 0.5 + 0.5
					self:placePixelBeacon(mech, x, y + 14, 1.6 - v13 * 0.5, v16 * 0.15 + 0.75)
				elseif mech.beacon then
					local v16 = math.sin(p2 * 18) * 0.5 + 0.5
					local v17 = 1.6 - v13 * 0.5
					mech.beacon.Position = UDim2.fromScale(x, y + 14)
					mech.beacon.Size = UDim2.fromOffset(vector2_8.X * v17, vector2_8.Y * v17)
					mech.beacon.BackgroundTransparency = v16 * 0.15 + 0.75
				end

				self:poseMech(mech)
				self:aimArms(mech, view, aim, p)

				if v13 >= 1 then
					self:landMech(mech)
				end
			end
		else
			self:removeMech(k)
		end
	end
end

function TitanViews:aimArms(data, p, p2: number, p3: number)
	local gun = TitanMech.gun
	local v12 = p.x + math.cos(p2) * gun.muzzle
	local v13 = p.y + gun.muzzleHeight + math.sin(p2) * gun.muzzle
	local v14 = v12 + math.cos(p2) * 320
	local v15 = v13 + math.sin(p2) * 320
	local facing = data.facing

	if data.pixel then
		for _, v16 in { data.far, data.near } do
			local socketAt, v17 = self:socketAt(data, v16)
			local v18 = armAngle(socketAt, v17, v14, v15, facing) -- inferred equivalent call
			v16.kick *= math.exp(p3 * -22)
			self.pixelArt:placeArm(data, v16, v18, not (v16.kick > 0.2) and 0 or v16.kick)
		end
	else
		for _, v16 in { data.far, data.near } do
			local v17

			if v16 == data.near then
				v17 = vector2_2
			else
				v17 = vector2_3
			end

			local v18, v19 = socketOffset(v17, facing) -- inferred equivalent call
			local v20 = armAngle(data.x + v18, data.y + 14 - data.bob - data.lift + v19, v14, v15, facing) -- inferred equivalent call

			v16.kick *= math.exp(p3 * -22)
			v16.pivot.Position = UDim2.fromOffset(v18, v19 - data.bob)
			local pivot = v16.pivot
			local v21

			if facing > 0 then
				v21 = v20 - v5
			else
				v21 = v20 - 3.141592653589793 + v5
			end

			pivot.Rotation = math.deg(v21)
			placeArm(v16.image, facing, not (v16.kick > 0.2) and 0 or v16.kick)
		end
	end
end

function TitanViews:poseMech(state)
	if state.pixel then
		self.pixelArt:pose(state)
		return
	end

	local facing = state.facing
	local bob = state.bob

	if facing ~= state.placedFacing or bob ~= state.placedBob then
		state.placedFacing = facing
		state.placedBob = bob
		placeSprite(state.body, v2, Vector2.zero, facing, bob)
		placeSprite(state.underlay, v3.rect, v3.at, facing, bob)
		state.countdown.Position = UDim2.fromOffset(0, (vector2_5.Y - vector2.Y) * 0.26 - 30 - bob)
	end

	local walkBlend = state.walkBlend

	for k, leg in state.legs do
		local v12, v13

		if walkBlend > 0 then
			local v14 = state.walkPhase + (k - 1) * 3.141592653589793
			v12 = -math.cos(v14) * walkBlend
			v13 = math.max(0, (math.sin(v14))) * walkBlend
		else
			v12 = 0
			v13 = 0
		end

		local angle = v12 * 6
		local v14 = math.sin((math.rad((math.abs(angle))))) * 120
		local squash = 1 - (v13 * 26 + v14) / 270

		if not (angle ~= leg.angle or squash ~= leg.squash or facing ~= leg.facing) then
			continue
		end

		leg.angle = angle
		leg.squash = squash
		leg.facing = facing
		local def = leg.def
		leg.pivot.Position = UDim2.fromOffset((def.hip.X - vector2.X) * 0.26 * facing, (def.hip.Y - vector2.Y) * 0.26)
		leg.pivot.Rotation = -angle * facing
		placeLeg(leg, facing, squash)
	end
end

function TitanViews:updateMechBar(data, p: number, p2: number, p3: number, p4: number)
	local hpBar = data.hpBar

	if not data.shown then
		Pool.hide(hpBar)
		return
	end

	Pool.show(hpBar)
	local v12 = p2 + 14 + 4 - data.lift
	local pixel = self.matchView.pixel

	if pixel and pixel.sprites and pixel.sprites.snap then
		p = pixel.sprites:snap(p)
		v12 = pixel.sprites:snap(v12)
	end

	hpBar.Position = UDim2.fromScale(p, v12)
	local v13 = math.clamp(data.hpShare, 0, 1)

	if data.hpPixel then
		self.matchView.players:updatePixelBar(data, v13, p3, p4)
		return
	end

	data.hpFill.Size = UDim2.fromScale(v13, 1)
	local hpFill = data.hpFill
	local backgroundColor

	if v13 < data.lowShare then
		backgroundColor = Style.color.hpLow
	else
		backgroundColor = Style.color.hp
	end

	hpFill.BackgroundColor3 = backgroundColor
end

function TitanViews.setMechHp(data, p: number, hpShare: number)
	local v12 = data.mechHp[p] or 1
	data.mechHp[p] = hpShare
	local mech = data.mechs[p]

	if not mech then
		return
	end

	mech.hpShare = hpShare
	local matchView = data.matchView

	if v12 <= hpShare or not mech.shown or matchView.time - mech.hitAt < 0.12 then
		return
	end

	mech.hitAt = matchView.time
	local fx = matchView.pixel and matchView.pixel.fx
	local x = mech.x
	local v13 = mech.y - 50 - mech.lift

	if fx and fx.glowPulse then
		fx:glowPulse(x, v13, 150, Color3.new(1, 1, 1), 0.12)
	else
		matchView.effects:burst(x, v13, 40, Color3.new(1, 1, 1))
	end

	local v14 = p == matchView.slot
	Sounds.play("MetalClang", v14 and 0.45 or matchView:volumeAt(mech.x, mech.y) * 0.3, 0.85 + math.random() * 0.2)
end

function TitanViews:update(p: number, p2: number)
	self.puffs = 0

	if self.warmLabel and not self.artReady then
		self:checkArt(p2)
	end

	if next(self.leaps) then
		self:updateLeaps(p2)
	end

	if next(self.ejects) then
		self:updateEjects(p2)
	end

	if #self.missiles > 0 then
		self:updateMissiles(p2)
	end

	if next(self.mechs) then
		self:updateMechs(p, p2)
	end
end

function TitanViews:destroy()
	for k in self.mechs do
		self:removeMech(k)
	end

	if self.warmLabel then
		self.warmLabel:Destroy()
		self.warmLabel = nil
	end
end

return TitanViews