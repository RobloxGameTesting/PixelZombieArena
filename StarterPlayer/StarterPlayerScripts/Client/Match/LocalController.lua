local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local PixelBodies = require(ReplicatedStorage.Shared.Defs.PixelBodies)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local GunMotion = require(script.Parent.Parent.Pixel.GunMotion)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Haptics = require(script.Parent.Parent.Haptics)
local Pool = require(script.Parent.Parent.Util.Pool)
local Recoil = require(script.Parent.Parent.Pixel.Recoil)
local Settings = require(script.Parent.Parent.Settings)
local Sounds = require(script.Parent.Parent.Sounds)
local Kit = require(script.Parent.Parent.UI.Kit)
local AimAssist = require(script.Parent.AimAssist)

local color = Color3.fromRGB(255, 80, 70)

local color2 = Color3.new(1, 1, 1)
local _ = { from = 0.82, to = 1.12 }

local LocalController = {}
LocalController.__index = LocalController

function LocalController.new(matchView, p: number, p2: number)
	local self = setmetatable({}, LocalController)
	self.matchView = matchView
	self.remote = Net.get("ClientState")
	self.x = p
	self.y = p2
	self.radius = Player.radius
	self.speedScale = 1
	self.speedScaleUntil = 0
	self.aim = 0
	self.firing = false
	self.moving = false
	self.fireTimer = 0
	self.spin = 0
	self.spinGun = nil
	self.cast = Guns.newCast()
	self.dualSide = false
	self.swings = 0
	self.swingGun = nil
	self.bigSwingAt = -1e999
	self.assist = { id = nil, skip = {} }
	self.reticle = nil
	self.sendTimer = 0
	self.leap = nil
	self.dash = nil
	self.dashEnd = nil
	self.settledAt = -1e999
	return self
end

function LocalController:startLeap(toX: number, toY: number, duration: number)
	self.dash = nil
	self.leap = {
		fromX = self.x,
		fromY = self.y,
		toX = toX,
		toY = toY,
		start = self.matchView.time,
		duration = duration
	}
end

function LocalController:startDash(p: number, p2: number, value)
	local dash = Player.dash
	local matchView = self.matchView

	local distance = dash.distance

	if typeof(value) ~= "number" then
		value = not value and 1 or dash.mechScale
	end

	local v = distance * value
	local toX, toY = matchView.geometry:walkLine(self.x, self.y, p, p2, v, self.radius, 8, true)
	self.dash = {
		fromX = self.x,
		fromY = self.y,
		toX = toX,
		toY = toY,
		start = matchView.time,
		duration = dash.time
	}
	self.dashEnd = {
		x = toX,
		y = toY,
		at = matchView.time + dash.time
	}
	return self.dash.fromX, self.dash.fromY, toX, toY
end

function LocalController.isDashing(p): boolean
	return p.dash ~= nil
end

function LocalController:confirmDash(fromX: number, fromY: number, toX: number, toY: number)
	local matchView = self.matchView
	local dash = self.dash

	if dash then
		if math.abs(dash.toX - toX) + math.abs(dash.toY - toY) > 4 then
			dash.fromX = fromX
			dash.fromY = fromY
			dash.toX = toX
			dash.toY = toY
		end
	else
		local dashEnd = self.dashEnd

		if not (dashEnd and matchView.time - dashEnd.at < 1) then
			self.dash = {
				fromX = self.x,
				fromY = self.y,
				toX = toX,
				toY = toY,
				start = matchView.time,
				duration = Player.dash.time
			}
			return
		end

		local v = toX - dashEnd.x
		local v2 = toY - dashEnd.y

		if math.abs(v) + math.abs(v2) > 4 then
			local player, v3 = matchView.geometry:resolvePlayer(self.x + v, self.y + v2, self.radius)
			self.x = player
			self.y = v3
			self.settledAt = matchView.time
		end

		self.dashEnd = nil
	end
end

function LocalController:startPush(toX: number, toY: number, duration: number)
	self.dash = {
		fromX = self.x,
		fromY = self.y,
		toX = toX,
		toY = toY,
		start = self.matchView.time,
		duration = duration
	}
	self.dashEnd = nil
end

function LocalController:setSpeedScale(speedScale: number, speedScaleUntil: number)
	self.speedScale = speedScale
	self.speedScaleUntil = speedScaleUntil
end

function LocalController:setPosition(p: number, p2: number)
	self.x = p
	self.y = p2
	self.dash = nil
	self.dashEnd = nil
	self.settledAt = self.matchView.time
end

function LocalController:update(p: number, data)
	local matchView = self.matchView
	local controls = matchView.controls

	local firing = not (matchView.over or matchView.dressing or matchView.paused or data and data.downed or matchView.ninja:isCutting(matchView.slot))
	local v

	if data == nil then
		v = false
	else
		v = data.sheltered == true
	end

	local jailedAt = matchView.jailedAt or matchView.boardedAt

	local leap = self.leap

	if leap then
		local v2 = math.clamp((matchView.time - leap.start) / leap.duration, 0, 1)
		self.x = leap.fromX + (leap.toX - leap.fromX) * v2
		self.y = leap.fromY + (leap.toY - leap.fromY) * v2

		if v2 >= 1 then
			self.leap = nil
			self.settledAt = matchView.time

			local unstick, v3 = matchView.geometry:unstick(self.x, self.y, self.radius)

			if unstick then
				self.x = unstick
				self.y = v3
			end
		end
	end

	local dash = self.dash

	if dash and (leap or not firing) then
		self.dash = nil
		dash = nil
	end

	if dash then
		local v2 = math.clamp((matchView.time - dash.start) / dash.duration, 0, 1)
		self.x = dash.fromX + (dash.toX - dash.fromX) * v2
		self.y = dash.fromY + (dash.toY - dash.fromY) * v2

		if v2 >= 1 then
			self.dash = nil
		end
	end

	local v2, v3

	if firing and not (v or leap or dash or jailedAt) then
		v2, v3 = controls:getMove()
	else
		v2 = 0
		v3 = 0
	end

	self.moving = v2 ~= 0 or v3 ~= 0 or dash ~= nil

	local moveSpeed = matchView.cardStats:get("moveSpeed")

	if matchView.time < self.speedScaleUntil then
		moveSpeed *= self.speedScale
	end

	if (v2 ~= 0 or v3 ~= 0) and not (data and data.mech) and matchView.hazards:oilSlowAt(self.x, self.y) then
		moveSpeed *= 1 - matchView.hazards.OIL_SLOW
	end

	local raidViews = matchView.raidViews

	if raidViews and not (data and data.mech) then
		moveSpeed *= raidViews:slowAt(self.x, self.y)
	end

	self.x += v2 * moveSpeed * p
	self.y += v3 * moveSpeed * p

	if raidViews and firing and not (v or leap or dash or matchView.grabbedMe or data and data.mech) then
		self.x += raidViews:pullX() * p
	end

	if firing and not (v or leap or dash) then
		local v4, v5 = matchView.enemies:pushOut(self.x, self.y, self.radius)
		local v6 = 1 - 0.65 ^ (p * 60)
		local v7 = v4 * v6
		local v8 = v5 * v6
		local v9 = math.sqrt(v7 * v7 + v8 * v8)
		local v10 = p * 3 * 60

		if v10 < v9 then
			v7 = v7 / v9 * v10
			v8 = v8 / v9 * v10
		end

		self.x += v7
		self.y += v8
	end

	if not (leap or dash) then
		local player, v4 = matchView.geometry:resolvePlayer(self.x, self.y, self.radius)
		self.x = player
		self.y = v4
	end

	if jailedAt then
		local x = jailedAt.x
		local y = jailedAt.y
		self.x = x
		self.y = y
	end

	local aim, v4, v5 = controls:getAim(matchView.view:worldToScreen(self.x, self.y + self:gunHeight()))
	local v6

	if v4 or not (firing and self:autoFireWanted(matchView, data)) then
		v6 = false
	else
		v4 = true
		v6 = true
	end

	if v4 then
		if firing then
			firing = not (matchView.staggerUntil and matchView.time < matchView.staggerUntil)
		end
	else
		firing = v4
	end

	local v7 = nil
	local reach = nil

	if firing and controls:isAssisted() then
		local v8

		if matchView.titan:isPiloting(matchView.slot) then
			v8 = matchView.titan.gun
		else
			v8 = matchView:leveledGun(Guns.list[not data and 1 or data.gun] or Guns.list[1])
		end

		if v8.aimBurst and not v5 then
			local cluster, v9 = AimAssist.cluster(matchView, self.x, self.y, v8.range, v8.burstRadius)

			if cluster then
				local v10 = cluster - self.x
				local v11 = v9 - self.y
				aim = math.atan2(v11, v10)
				reach = math.sqrt(v10 * v10 + v11 * v11)
			end
		elseif v5 and aim then
			v7 = AimAssist.snap(matchView, self.x, self.y, aim, v8)
		elseif not v5 then
			v7 = AimAssist.autoTarget(self.assist, matchView, self.x, self.y, v8)
		end

		if v7 then
			aim = AimAssist.angleTo(v7, self.x, self.y, v8)

			if v8.aimBurst then
				local v9 = v7.x - self.x
				local v10 = v7.y - self.y
				reach = math.sqrt(v9 * v9 + v10 * v10)
			end
		end
	elseif firing and not matchView.titan:isPiloting(matchView.slot) then
		local item = Guns.list[not data and 1 or data.gun]

		if item and item.aimBurst then
			local mouseLocation = UserInputService:GetMouseLocation()
			local screenToWorld, v8 = matchView.view:screenToWorld(mouseLocation.X, mouseLocation.Y)
			local v9 = screenToWorld - self.x
			local v10 = v8 - (self.y + (item.muzzleHeight or Player.muzzleHeight))
			reach = math.sqrt(v9 * v9 + v10 * v10)
		end
	end

	if v6 and controls:isAssisted() and not (v7 or reach) then
		firing = false
	end

	self.reach = reach
	self:showReticle(v7)

	if aim then
		self.aim = aim
	elseif v2 ~= 0 or v3 ~= 0 then
		self.aim = math.atan2(v3, v2)
	end

	local v8 = firing ~= self.firing
	self.firing = firing

	self.fireTimer -= p
	local piloting = matchView.titan:isPiloting(matchView.slot)
	local v9

	if piloting then
		v9 = matchView.titan.gun
	else
		v9 = Guns.list[not data and 1 or data.gun] or Guns.list[1]
	end

	local spinGun

	if piloting or not v9.spinUp then
		spinGun = v9
	else
		spinGun = matchView:leveledGun(v9)
	end

	if self.spinGun ~= spinGun then
		local v10

		if self.spinGun == nil or self.spinGun.id == nil then
			v10 = false
		else
			v10 = self.spinGun.id == spinGun.id
		end

		if not v10 then
			self.spin = 0
		end

		self.spinGun = spinGun
	end

	self.spin = Guns.spinAfter(spinGun, self.spin, firing, p)
	local v10 = piloting and 1 or matchView.cardStats:get("fireRate")
	local v11

	if piloting then
		v11 = v9
	elseif matchView.me and matchView.me.sheltered then
		v11 = v9.cast
	else
		v11 = v9.id
	end

	local castStep = Guns.castStep
	local cast = self.cast
	local v12 = firing and not jailedAt

	if v12 then
		local downed = matchView.me and matchView.me.downed
		v12 = not downed
	end

	local v13 = castStep(v9, cast, v12, p, v11)

	if firing and not jailedAt and v13 then
		while self.fireTimer <= 0 do
			self:shoot(v9)
			self.fireTimer += Guns.fireInterval(spinGun, self.spin) / v10
		end
	else
		self.fireTimer = math.max(self.fireTimer, 0)
	end

	self.sendTimer -= p

	if self.sendTimer <= 0 or v8 then
		self.sendTimer = 0.05
		self.remote:FireServer(self.x, self.y, self.aim, self.firing, self.reach)
	end
end

function LocalController:syncSwing()
	if self.matchView.time - self.bigSwingAt < 0.6 then
		return
	end

	self.swings = 1
end

function LocalController:gunHeight()
	local matchView = self.matchView
	local v

	if matchView.titan:isPiloting(matchView.slot) then
		v = matchView.titan.gun
	else
		v = Guns.list[not matchView.me and 1 or matchView.me.gun] or Guns.list[1]
	end

	return v.muzzleHeight or Player.muzzleHeight
end

function LocalController:flashReticle()
	self.reticleFlashUntil = os.clock() + 0.08
end

function LocalController:autoFireWanted(object, p)
	if Settings.get("autoFire") < 0.5 or Gamepad.isFocused() or not object:autoFireAllowed() then
		return false
	end

	local settingsWindow = object.settingsWindow

	if settingsWindow and settingsWindow:isOpen() then
		return false
	end

	local time = object.time

	if self.autoFireAt and time - self.autoFireAt < 0.1 then
		return self.autoFireNear == true
	end

	self.autoFireAt = time
	local v

	if object.titan:isPiloting(object.slot) then
		v = object.titan.gun
	else
		v = object:leveledGun(Guns.list[not p and 1 or p.gun] or Guns.list[1])
	end

	local v2 = (v.range or 0) * 1.05
	local v3 = v2 * v2
	local autoFireNear = false

	for _, view in object.enemies.views do
		local v4 = view.x - self.x
		local v5 = view.y - self.y

		if v4 * v4 + v5 * v5 <= v3 then
			autoFireNear = true
			break
		end
	end

	self.autoFireNear = autoFireNear
	return autoFireNear
end

function LocalController:showReticle(data)
	local reticle = self.reticle

	if data then
		if not reticle then
			reticle = Kit.icon("uiFire", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(40, 40),
				ImageColor3 = color,
				ImageTransparency = 0.15,
				Parent = self.matchView.view.layers.Effects
			})

			self.reticle = reticle
		end

		Pool.show(reticle)
		local reticleFlashing = os.clock() < (self.reticleFlashUntil or 0)

		if reticleFlashing ~= self.reticleFlashing then
			self.reticleFlashing = reticleFlashing
			local v = reticleFlashing and 54 or 40
			reticle.Size = UDim2.fromOffset(v, v)
			local imageColor = if reticleFlashing then color2 else color
			reticle.ImageColor3 = imageColor
		end

		local v = self.matchView.pixel and PixelBodies[data.typeId]

		local x = data.x
		local v2

		if v then
			v2 = data.y + (v.top + v.bottom) / 2
		else
			v2 = data.y - data.radius * 0.5
		end

		reticle.Position = UDim2.fromScale(x, v2)
	elseif reticle then
		Pool.hide(reticle)
	end
end

function LocalController:shoot(data)
	local matchView = self.matchView

	if data.returning and matchView.bullets:countReturning(matchView.slot) >= data.maxFlying then
		return
	end

	local v = matchView:leveledGun(data)

	if data.bigEvery then
		if self.swingGun ~= data.id then
			self.swingGun = data.id
			self.swings = 0
		end

		self.swings += 1

		if self.swings % data.bigEvery == 0 then
			data = Guns.bigSwing(v)

			self.bigSwingAt = matchView.time
			v = data
		end
	end

	local v2 = GunFeel.of(data)
	matchView.crosshair:kick(v2.kick)

	local v3 = data.mech and 0.35 or math.clamp((v2.kick - 7) / 13, 0, 1)

	if v3 > 0 then
		Haptics.play("shot", v3)
	end

	local muzzle = data.muzzle or Player.muzzleDistance
	local v4 = self.x + math.cos(self.aim) * muzzle
	local v5 = self.y + (data.muzzleHeight or Player.muzzleHeight) + math.sin(self.aim) * muzzle

	if data.dual then
		self.dualSide = not self.dualSide

		if self.dualSide then
			v4 -= (math.cos(self.aim) >= 0 and 1 or -1) * Guns.dualOffset
		end
	end

	if data.mech then
		local v6 = self.aim + (math.random() - 0.5) * math.rad(data.jitter)
		matchView.titan:fireArm(matchView.slot, v4, v5, v6, true)
		matchView:shake(v2.shake)
	else
		local sheltered = matchView.me.sheltered

		if sheltered then
			local bunkerShot, v6 = matchView.structures:bunkerShot(matchView.slot, self.x, self.y, self.aim)

			if bunkerShot then
				v5 = v6
				v4 = bunkerShot
			end
		end

		if data.flame then
			matchView.structures:flameShot(matchView.slot, matchView:leveledGun(data))
			matchView.players:kick(matchView.slot, v2.kick, data.interval)
			matchView:shake(v2.shake)
		elseif data.beam then
			matchView.beams:hold(matchView.slot, matchView:leveledGun(data))
			matchView.players:kick(matchView.slot, v2.kick, data.interval)
			matchView:shake(v2.shake)
		else
			local goldShot = matchView:goldShot(matchView.slot, true)
			local v6

			if data.aimBurst and self.reach then
				v6 = math.max(data.burstMinTravel or 30, self.reach - muzzle)
			end

			local x

			if not sheltered then
				x = self.x
			end

			local y

			if not sheltered then
				y = self.y
			end

			local pellets = data.pellets

			for i = 1, pellets do
				local aim = self.aim

				if pellets > 1 then
					aim += ((i - 1) / (pellets - 1) - 0.5) * math.rad(data.spread)
				end

				local v7 = aim + (math.random() - 0.5) * math.rad(data.jitter)
				matchView.bullets:spawn(
					v4,
					v5,
					v7,
					v,
					goldShot,
					v6,
					x,
					y,
					-(data.muzzleHeight or Player.muzzleHeight),
					matchView.slot
				)
			end

			matchView.players:kick(
				matchView.slot,
				v2.kick,
				data.interval,
				data.dual and (self.dualSide and "L" or "R") or nil,
				data.gesture
			)
			local v7

			if data.gesture then
				v7 = matchView.effects:release(v4, v5, self.aim, data.gesture)
			else
				v7 = matchView.effects:muzzleFlash(
					v4,
					v5,
					self.aim,
					v2.flash.size,
					goldShot ~= nil,
					v2.flash.color,
					data
				)
			end

			if not sheltered then
				matchView.effects:followFlash(v7, matchView.slot, self.x, self.y)

				if v2.casing ~= false then
					matchView.effects:casing(self.x + math.cos(self.aim) * 8, v5, self.aim, data)
				end
			end

			matchView:shake(v2.shake)

			if data.gesture == nil and Recoil.isHeavy(v2.kick, data.interval or 1) then
				matchView:cameraKick(self.aim, data.interval)
			end

			local sound = v2.sound
			local now = os.clock()
			local v8

			if data.spinUp then
				v8 = sound.pitch * (0.82 + 0.30000000000000016 * self.spin)
			else
				v8 = sound.pitch
			end

			local v9 = v8 * GunMotion.risePitch(self, sound.rise, now)
			Sounds.play(sound.shot, 1, v9)
			GunMotion.soundLayers(self, sound, now)
		end
	end
end

return LocalController