local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local PixelBody = require(ReplicatedStorage.Shared.Util.PixelBody)
local muzzleWall = require(ReplicatedStorage.Shared.Util.muzzleWall)
local LowEnd = require(script.Parent.Parent.LowEnd)
local pointBlank = require(ReplicatedStorage.Shared.Util.pointBlank)
local Create = require(script.Parent.Parent.UI.Create)
local IconAtlas = require(script.Parent.Parent.UI.IconAtlas)
local Kit = require(script.Parent.Parent.UI.Kit)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sounds = require(script.Parent.Parent.Sounds)

local color = Color3.fromRGB(255, 224, 130)
local color2 = Color3.fromRGB(200, 196, 180)
local color3 = Color3.fromRGB(255, 64, 56)
local color4 = Color3.fromRGB(255, 248, 222)

local color5 = Color3.fromRGB(196, 192, 184)

local color6 = Color3.fromRGB(255, 150, 50)
local color7 = Color3.fromRGB(255, 190, 90)

local color8 = Color3.fromRGB(206, 156, 255)

local color9 = Color3.fromRGB(150, 98, 222)

local color10 = Color3.fromRGB(236, 224, 196)

local color11 = Color3.fromRGB(226, 244, 255)
local color12 = Color3.fromRGB(150, 215, 255)
local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.6),
	NumberSequenceKeypoint.new(0.35, 0.12),
	NumberSequenceKeypoint.new(1, 0)
})

local numberSequence2 = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.6, 0.35),
	NumberSequenceKeypoint.new(1, 0)
})

local Bullets = {}
Bullets.__index = Bullets

local function placeVisual(p, p2: number, p3: number, p4: number, p5: number, p6: number) -- 2 equivalent calls inferred from this helper
	p.Position = UDim2.fromScale(p2 - p4 * 0.30000000000000004 * p6, p3 - p5 * 0.30000000000000004 * p6)
end

function Bullets.new(matchView)
	local object = setmetatable({}, Bullets)
	object.matchView = matchView
	object.list = {}
	local projectiles = matchView.view.layers.Projectiles
	object.pool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = projectiles
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIGradient", { Transparency = numberSequence2 })
		})
	end)

	object.boltPool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = projectiles
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIGradient", { Transparency = numberSequence }),
			Create("Frame", {
				Name = "Core",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.56, 0.5),
				Size = UDim2.fromScale(0.8, 0.42),
				BackgroundColor3 = color11,
				BorderSizePixel = 0
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Create("UIGradient", { Transparency = numberSequence })
			})
		})
	end)

	object.spritePools = {}
	object.returning = 0
	object.onHit = nil
	object.onEnd = nil
	return object
end

function Bullets.countReturning(p, p2: number)
	if p.returning == 0 then
		return 0
	end

	local count = 0

	for _, item in p.list do
		if item.owner == p2 then
			count += 1
		end
	end

	return count
end

function Bullets:spritePool(p: string)
	local v = self.spritePools[p]

	if not v then
		local projectiles = self.matchView.view.layers.Projectiles
		v = Pool.new(function()
			return Kit.icon(p, { AnchorPoint = Vector2.new(0.5, 0.5), Parent = projectiles })
		end)

		self.spritePools[p] = v
	end

	return v
end

local v = {}
local function byAlong(p, p2): boolean
	return p.t < p2.t
end

function Bullets:pointBlank(p: number, p2: number, p3: number, p4: number, data, p5: number, p6, p7, p8: number?, p9)
	local matchView = self.matchView
	local v2 = p3 - p
	local v3 = p4 - p2
	local v4 = data.bulletRadius + Player.pointBlankPad
	local v5 = nil

	for i = 1, matchView.enemies:findNear(
		p + v2 / 2,
		p2 + v3 / 2,
		math.sqrt(v2 * v2 + v3 * v3) / 2 + v4 + (not p8 and 0 or math.max(PixelBody.MAX_UP, PixelBody.MAX_DOWN)),
		v
	) do
		local view = v[i]
		local v6

		if not p6[view] then
			if p8 then
				v6 = PixelBody.segment(view.x, view.y, view.radius, view.typeId, p, p2 - p8, p3, p4 - p8, p8, v4, true)
			else
				v6 = pointBlank(view.x, view.y, view.radius, p, p2, p3, p4, v4)
			end
		end

		if not v6 then
			continue
		end

		v5 = v5 or {}
		table.insert(v5, { view = view, t = v6 })
	end

	if not v5 then
		return true, p5, 0
	end

	table.sort(v5, byAlong)
	local v6 = math.atan2(v3, v2)
	local count = 0

	for _, v7 in v5 do
		local view = v7.view
		p6[view] = true
		count += 1
		matchView.effects:sparks(view.x, view.y - view.radius * 0.6, v6, p7, 3)
		self:hitPop(data, view.x, view.y - view.radius * 0.6)
		Sounds.play("Hit", matchView:volumeAt(view.x, view.y))

		if data.popRadius and data.projectile and data.popLook == nil then
			matchView.dojo:kunaiHit(view, view.x, view.y - view.radius * 0.6, v6, data)
		end

		if p9 ~= nil and self.onHit then
			self.onHit(p9, view, view.x, view.y)
		end

		p5 -= 1

		if p5 < 0 or data.burstRadius ~= nil and view.def.boss then
			return false, p5, count
		end
	end

	return true, p5, count
end

function Bullets:hitPop(p, p2: number, p3: number)
	local hitPops = p and p.hitPops
	local matchView = self.matchView
	local pixel = matchView.pixel

	if not (hitPops and pixel and pixel.fx) or matchView.shotOnScreen and not matchView:shotOnScreen(p2, p3, 0, 0) then
		return
	end

	pixel.fx:play(hitPops[math.random(#hitPops)], p2, p3)
end

local v2 = false
function Bullets:spawn(p: number, p2: number, angle: number, gun, p3, p4: number?, p5: number?, p6: number?, value: number?, p7: number?, tag)
	if
		p == p
		and p2 == p2
		and angle == angle
		and math.abs(p) < 1e999
		and math.abs(p2) < 1e999
		and math.abs(angle) < 1e999
	then
		local bolt = gun.bolt == true
		local orb = gun.orb == true
		local v3 = GunFeel.of(gun)
		local hitColor

		if p3 then
			hitColor = color4
		elseif v3.impact.color then
			hitColor = v3.impact.color
		elseif gun.burnDps then
			hitColor = color6
		else
			hitColor = if bolt then color12 else color
		end

		local pierce = gun.pierce + (not p3 and 0 or p3.pierce)
		local set = {}
		local hits = 0
		local bodyLift

		if value and self.matchView.pixel then
			bodyLift = value
		end

		if typeof(tag) == "table" and tag.skipView ~= nil then
			set[tag.skipView] = true
		elseif tag == nil and gun.skipOrigin then
			local enemies = self.matchView.enemies
			local v4

			if bodyLift then
				v4 = enemies:findTouchingBody(p, p2, bodyLift, gun.bulletRadius, set)
			else
				v4 = enemies:findTouching(p, p2 + (value or 0), gun.bulletRadius, set)
			end

			if v4 then
				set[v4] = true
			end
		end

		if p5 and p6 then
			local v4

			if not gun.ghost then
				local v5
				v4, v5 = muzzleWall(self.matchView.geometry, p5, p6, p, p2 + (value or 0))

				if v4 then
					p2 = v5 - (value or 0)
					p = v4
				end
			end

			local v5
			v5, pierce, hits = self:pointBlank(p5, p6, p, p2 + (value or 0), gun, pierce, set, hitColor, bodyLift, tag)

			if v5 then
				if v4 then
					self.matchView.effects:sparks(p, p2, angle + 3.141592653589793, color2, 2)
					local v6

					if self.matchView.juice then
						v6 = self.matchView:juice()
					end

					if v6 then
						v6:wallHit(p, p2, angle, p7 ~= nil and p7 == self.matchView.slot)
					end

					if tag ~= nil and self.onEnd then
						self.onEnd(tag, p, p2 + (value or 0), "wall")
					end

					return
				end
			else
				if tag ~= nil and self.onEnd then
					self.onEnd(tag, p, p2 + (value or 0), nil)
				end

				return
			end
		end

		local projectile = gun.projectile
		local flag

		if projectile and not IconAtlas.icons[projectile.icon] then
			projectile = nil
			flag = true
		else
			flag = false
		end

		local pool

		if projectile then
			pool = self:spritePool(projectile.icon)
		else
			pool = if bolt or orb then self.boltPool else self.pool
		end

		local visual = pool:acquire()
		local thickness = gun.bulletRadius * ((bolt or orb) and 2 or 1.3) * (p3 and 1.35 or 1)

		if flag then
			thickness = math.min(thickness, 10)
		end

		if projectile then
			visual.Size = UDim2.fromOffset(projectile.size, projectile.size)
		else
			visual.Size = UDim2.fromOffset(2, thickness)
			local backgroundColor = if p3 then color3 else gun.color
			visual.BackgroundColor3 = backgroundColor
		end

		visual.Rotation = math.deg(angle)
		placeVisual(visual, p, p2, math.cos(angle), math.sin(angle), projectile and 0 or 2) -- inferred equivalent call

		local v4 = gun.trail == "soul"
		local trailEvery = nil
		local trailColor = nil
		local trailPuff = false

		if v3.tracer.kind == "flare" then
			trailColor = color7
			trailEvery = 45
		elseif gun.trail ~= "none" then
			if gun.trail == "plasma" then
				trailColor = v3.impact.color or gun.color
				trailEvery = 26
			elseif projectile and v4 then
				trailColor = color9
				trailEvery = 34
				trailPuff = true
			elseif projectile then
				trailColor = color5
				trailEvery = 26
			elseif v4 then
				trailColor = color8
				trailEvery = 34
			elseif gun.trail == "bone" then
				trailColor = color10
				trailEvery = 22
			end
		end

		if gun.element and trailEvery then
			trailColor = gun.bulletColor
		end

		local v5

		if gun.returning == true then
			v5 = p7 ~= nil
		else
			v5 = false
		end

		if v5 then
			self.returning += 1
		end

		local list = self.list
		local v6 = {}
		v6.x = p
		v6.y = p2
		v6.angle = angle
		v6.directionX = math.cos(angle)
		v6.directionY = math.sin(angle)
		local speed

		if value then
			speed = Guns.bulletSpeed(gun)
		else
			speed = gun.speed
		end

		v6.speed = speed
		v6.lift = value or 0
		v6.bodyLift = bodyLift
		local travel

		if p4 then
			travel = math.min(gun.range, p4)
		else
			travel = gun.range
		end

		v6.travel = travel
		v6.pierce = pierce
		v6.radius = gun.bulletRadius
		v6.gold = p3 ~= nil
		v6.ding = p3 ~= nil and p3.ding == true
		v6.hits = hits
		v6.hit = set
		v6.visual = visual
		v6.pool = pool

		v6.fullLength = projectile and 0 or v3.tracer.length or math.clamp(gun.speed * 0.034, 34, 60)
		v6.length = projectile and 0 or 2
		v6.traveled = 0
		v6.thickness = thickness
		v6.hitColor = hitColor
		v6.ghost = gun.ghost == true
		v6.stopAtBoss = gun.burstRadius ~= nil
		v6.turnOnBoss = gun.turnOnBoss == true
		v6.trailEvery = trailEvery
		v6.trailColor = trailColor
		v6.trailPuff = trailPuff
		local trailLeft

		if trailEvery then
			trailLeft = trailEvery * 0.5
		end

		v6.trailLeft = trailLeft
		local spin

		if projectile and projectile.spin then
			spin = projectile.spin
		end

		v6.spin = spin
		v6.rotation = math.deg(angle)

		v6.homing = gun.homing and {
			range = gun.homingRange or 200,
			cone = math.cos((math.rad(gun.homing.cone / 2))),
			turn = math.rad(gun.homing.turn)
		} or nil

		v6.target = nil
		v6.seekTimer = 0

		v6.gun = gun
		local stick

		if (gun.stick or gun.popRadius) and gun.projectile then
			stick = gun.projectile.icon
		end

		v6.stick = stick
		v6.pop = gun.popRadius ~= nil and gun.projectile ~= nil and gun.popLook == nil
		local owner

		if v5 then
			owner = p7
		end

		v6.owner = owner
		local chainOwner

		if gun.chained then
			chainOwner = p7
		end

		v6.chainOwner = chainOwner
		v6.back = false
		v6.life = 0
		v6.pierceStart = gun.pierce + (not p3 and 0 or p3.pierce)
		v6.tag = tag

		v6.mine = p7 ~= nil and p7 == self.matchView.slot and value ~= nil
		table.insert(list, v6)
	else
		if not v2 then
			v2 = true
			warn(`[Bullets] skipped a shot with a bad number: gun {gun.id or gun.name or "?"} x {p} y {p2} angle {angle} | ` .. debug.traceback(nil, 2))
		end

		return nil
	end
end

function Bullets:turnBack(state, p: number, p2: number)
	state.x = p
	state.y = p2
	local gun = state.gun
	self.matchView.dojo:whirl(p, p2 + state.lift, gun.spinRadius, state.angle)
	state.back = true
	state.ghost = true
	state.travel = 1e999
	state.pierce = state.pierceStart
	table.clear(state.hit)
end

local v3 = {}
function Bullets:seekTarget(data)
	local homing = data.homing
	local v4 = data.y + data.lift
	local v5 = 1e999
	local v6 = nil

	for i = 1, self.matchView.enemies:findNear(data.x, v4, homing.range, v3) do
		local v7 = v3[i]

		if data.hit[v7] then
			continue
		end

		local v8 = v7.x - data.x
		local v9 = v7.y - v4
		local v10 = math.sqrt(v8 * v8 + v9 * v9)
		local v11 = not (v10 > 0.001) and 1 or (v8 * data.directionX + v9 * data.directionY) / v10

		if not (homing.cone <= v11) then
			continue
		end

		local v12 = v10 * (2 - v11)

		if not (v12 < v5) then
			continue
		end

		v6 = v7
		v5 = v12
	end

	return v6
end

function Bullets:steer(state, p: number)
	local homing = state.homing
	local target = state.target

	if target then
		local v4 = target.x - state.x
		local v5 = target.y - (state.y + state.lift)

		if
			self.matchView.enemies.views[target.id] ~= target
			or state.hit[target]
			or v4 * v4 + v5 * v5 > (homing.range * 1.3) ^ 2
		then
			state.target = nil
			target = nil
		end
	end

	if not target then
		state.seekTimer -= p

		if state.seekTimer > 0 then
			return
		end

		state.seekTimer = 0.1
		target = self:seekTarget(state)
		state.target = target

		if not target then
			return
		end
	end

	local v4 = math.atan2(state.directionY, state.directionX)
	local v5 = math.clamp(
		(math.atan2(target.y - (state.y + state.lift), target.x - state.x) - v4 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793,
		-homing.turn * p,
		homing.turn * p
	)

	if math.abs(v5) < 0.0001 then
		return
	end

	local angle = v4 + v5
	state.angle = angle
	local directionX = math.cos(angle)
	local directionY = math.sin(angle)
	state.directionX = directionX
	state.directionY = directionY
	state.visual.Rotation = math.deg(angle)
end

function Bullets.endNear(p, p2: number, p3: number, p4: number)
	local list = p.list
	local v4 = p4 * p4
	local v5 = nil

	for k, item in list do
		if not item.stopAtBoss then
			continue
		end

		local v6 = item.x - p2
		local v7 = item.y + item.lift - p3
		local v8 = v6 * v6 + v7 * v7

		if not (v8 <= v4) then
			continue
		end

		v5 = k
		v4 = v8
	end

	if v5 then
		local item = list[v5]
		item.pool:release(item.visual)
		list[v5] = list[#list]
		list[#list] = nil
	end
end

function Bullets:update(p: number)
	local matchView = self.matchView
	local enemies = matchView.enemies
	local geometry = matchView.geometry
	local effects = matchView.effects
	local v4

	if matchView.juice then
		v4 = matchView:juice()
	end

	local deep = LowEnd.deep()
	local view = matchView.view
	local visibleSize, v5 = view:getVisibleSize()
	local cameraX = view.cameraX
	local cameraY = view.cameraY
	local v6 = visibleSize / 2 + 120
	local v7 = v5 / 2 + 120
	local list = self.list
	local v8 = 1

	while v8 <= #list do
		local item = list[v8]

		if item.homing then
			self:steer(item, p)
		end

		local v9 = false

		if item.owner then
			item.life += p

			if item.back then
				local shooterPosition, v10 = matchView:shooterPosition(item.owner)

				if shooterPosition then
					local v11 = shooterPosition - item.x
					local v12 = v10 - item.lift - item.y
					local v13 = math.sqrt(v11 * v11 + v12 * v12)

					if item.life >= 1.5 or v13 <= 20 + item.speed * p then
						v9 = true
					elseif v13 > 0.001 then
						local directionX = v11 / v13
						local directionY = v12 / v13
						item.directionX = directionX
						item.directionY = directionY
						item.angle = math.atan2(v12, v11)
					end
				else
					v9 = true
				end
			end
		end

		local v10 = v9 and 0 or math.min(item.speed * p, item.travel)
		item.travel -= v10
		local v11 = v9 and 0 or math.max(1, (math.ceil(v10 / 12)))
		local v12 = not (v11 > 0) and 0 or v10 / v11
		local v13 = not v9
		local v14 = nil

		local v15 = item.x - cameraX
		local v16 = item.y - cameraY

		if
			not item.owner
			and (v6 < math.abs(v15) or v7 < math.abs(v16))
			and v15 * item.directionX + v16 * item.directionY > 0
		then
			v11 = 0
			v13 = false
		end

		for _ = 1, v11 do
			item.x += item.directionX * v12
			item.y += item.directionY * v12

			if item.ghost or not geometry:isSolid(item.x, item.y + item.lift) then
				local v17

				if item.bodyLift then
					v17 = enemies:findTouchingBody(item.x, item.y, item.bodyLift, item.radius, item.hit)
				else
					v17 = enemies:findTouching(item.x, item.y + item.lift, item.radius, item.hit)
				end

				if v17 then
					item.hit[v17] = true
					item.hits += 1

					if v4 and item.mine then
						effects:sparks(item.x, item.y, item.angle, item.hitColor, 6)
						v4:hitSparks(item.x, item.y, item.angle, item.hitColor, item.gun.element ~= nil)
					else
						effects:sparks(item.x, item.y, item.angle, item.hitColor, deep and not item.mine and 1 or 3)
					end

					self:hitPop(item.gun, item.x, item.y)

					if
						item.gun.element == "Frost"
						and self.matchView.frostFlake
						and self.matchView.time >= (self.flakeAt or 0)
					then
						self.flakeAt = self.matchView.time + 0.05
						self.matchView:frostFlake(item.x, item.y, 60)
					end

					Sounds.play("Hit", matchView:volumeAt(item.x, item.y))

					if item.ding and item.hits >= 2 then
						Sounds.play("PierceDing", 1, 1 + 0.12 * (item.hits - 2))
					end

					if item.pop then
						matchView.dojo:kunaiHit(v17, item.x, item.y, item.angle, item.gun)
					end

					if item.tag ~= nil and self.onHit then
						self.onHit(item.tag, v17, item.x, item.y + item.lift)
					end

					item.pierce -= 1

					if item.turnOnBoss and v17.def.boss and item.owner and not item.back then
						self:turnBack(item, item.x, item.y)
						break
					end

					if item.pierce < 0 or item.stopAtBoss and v17.def.boss then
						v13 = false
						break
					end
				end
			else
				effects:sparks(
					item.x,
					item.y,
					item.angle + 3.141592653589793,
					color2,
					v4 and item.mine and 6 or deep and not item.mine and 1 or 2
				)

				if v4 then
					v4:wallHit(item.x, item.y, item.angle, item.mine)
				end

				if item.owner then
					self:turnBack(item, item.x - item.directionX * v12, item.y - item.directionY * v12)
					break
				end

				v13 = false
				v14 = "wall"
				break
			end
		end

		if v13 and item.travel <= 0 then
			if item.owner and not item.back then
				self:turnBack(item, item.x, item.y)
			else
				v13 = false
				v14 = "range"
			end
		end

		if v13 then
			local visual = item.visual
			item.traveled += v10

			if item.length < item.fullLength then
				item.length = math.min(item.fullLength, (math.max(2, item.traveled / 0.8)))
				visual.Size = UDim2.fromOffset(item.length, item.thickness)
			end

			placeVisual(visual, item.x, item.y, item.directionX, item.directionY, item.length) -- inferred equivalent call

			if item.spin then
				item.rotation = (item.rotation + item.spin * p) % 360
				visual.Rotation = item.rotation
			end

			if item.trailEvery then
				item.trailLeft -= v10

				if item.trailLeft <= 0 then
					item.trailLeft += item.trailEvery

					if item.trailPuff then
						effects:puff(item.x, item.y, 13, item.trailColor, 0.35)
					else
						effects:sparks(item.x, item.y, item.angle + 3.141592653589793, item.trailColor, 1)
					end
				end
			end

			v8 += 1
		else
			local v17 = v14 == "range"

			if v14 and item.stick and (not v17 or geometry:isWalkable(item.x, item.y + item.lift)) then
				local dojo = matchView.dojo
				local x = item.x
				local v18

				if v17 then
					v18 = item.y + item.lift
				else
					v18 = item.y
				end

				dojo:stick(x, v18, item.angle, item.stick, v17)
			end

			if item.owner then
				self.returning -= 1
			end

			if item.tag ~= nil and self.onEnd then
				self.onEnd(item.tag, item.x, item.y + item.lift, v14)
			end

			item.pool:release(item.visual)
			list[v8] = list[#list]
			list[#list] = nil
		end
	end
end

return Bullets