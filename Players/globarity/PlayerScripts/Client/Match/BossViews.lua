local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Pool = require(script.Parent.Parent.Util.Pool)

local color = Color3.fromRGB(200, 186, 160)
local v = {
	{ 0.08, 2 },
	{ 0.14, 1 }
}
local color2 = Color3.fromRGB(0, 0, 0)

local color3 = Color3.fromRGB(96, 92, 88)
local color4 = Color3.fromRGB(70, 66, 62)

local color5 = Color3.fromRGB(255, 220, 120)

local udim = UDim2.fromScale(Pool.PARKED, Pool.PARKED)

local BossViews = {}
BossViews.__index = BossViews

function BossViews.new(matchView)
	local self = setmetatable({}, BossViews)
	self.matchView = matchView
	self.leaps = {}
	self.balls = {}
	self.ballPools = {}
	self.staggers = {}
	return self
end

local function play(p: string, p2: string, p3: number, p4: number?) -- 5 equivalent calls inferred from this helper
	if p3 <= 0.02 then
		return
	end

	if Sounds.has(p) then
		Sounds.play(p, p3)
	else
		Sounds.play(p2, p3, p4)
	end
end

function BossViews:figureOf(p: number)
	local view = self.matchView.enemies.views[p]
	return view and view.figure, view
end

local function setAction(object, p: string?) -- 6 equivalent calls inferred from this helper
	if object and object.setAction then
		object:setAction(p)
	end
end

function BossViews:landingShadow(p: number, p2: number, p3: number)
	local matchView = self.matchView
	local aura = matchView.view.layers.Aura
	local pixel = matchView.pixel
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = aura
	})

	local result = {}

	for i = 1, 4 do
		local v2 = p3 * 2.2 * i / 4
		local v3 = v2 * 0.45
		local v4

		if pixel then
			local unit = pixel.unit
			local v5 = math.max(3, (math.round(v2 / unit)))
			local v6 = math.max(2, (math.round(v3 / unit)))
			v4 = PixelUi.ellipse(parent, v5, v6, color2, color2, unit, 1, 0.55, 0.55)

			v4.Size = UDim2.fromScale(v5 * unit, v6 * unit)
		else
			v4 = Create("Frame", {
				Size = UDim2.fromScale(v2, v3),
				BackgroundColor3 = color2,
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				Parent = parent
			}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		end

		v4.AnchorPoint = Vector2.new(0.5, 0.5)
		v4.Position = UDim2.fromScale(0, 0)
		v4.Visible = false
		result[i] = v4
	end

	return parent, result
end

function BossViews:onLeap(data)
	local matchView = self.matchView
	local figure, v2 = self:figureOf(data.id)
	self:clearLeap(data.id)
	local v3 = not v2 and 54 or v2.radius
	local landingShadow, stages = self:landingShadow(data.toX, data.toY, v3)
	self.leaps[data.id] = {
		start = matchView.time,
		jumpAt = matchView.time + data.crouch,
		landAt = matchView.time + data.crouch + data.air,
		phase = "crouch",
		shadow = landingShadow,
		stages = stages,
		stage = 0
	}
	setAction(figure, "crouch") -- inferred equivalent call
	play("LeaperCrouch", "Buff", matchView:volumeAt(data.x, data.y), 0.5) -- inferred equivalent call
end

function BossViews:clearLeap(p: number)
	local leap = self.leaps[p]

	if not leap then
		return
	end

	if leap.shadow then
		leap.shadow:Destroy()
	end

	self.leaps[p] = nil
	local view = self.matchView.enemies.views[p]

	if view then
		view.lift = nil
	end
end

function BossViews:updateLeaps()
	local matchView = self.matchView
	local time = matchView.time
	local views = matchView.enemies.views

	for k, leap in self.leaps do
		local view = views[k]

		if view then
			local figure = view.figure

			if leap.phase == "crouch" and leap.jumpAt <= time then
				leap.phase = "air"
				setAction(figure, "air") -- inferred equivalent call
				matchView.effects:dust(view.x, view.y + view.radius * 0.6, view.radius * 1.6, color)
				play("LeaperJump", "JetJump", matchView:volumeAt(view.x, view.y), 0.7) -- inferred equivalent call
			end

			if leap.phase == "air" then
				if leap.landAt <= time then
					leap.phase = "stuck"
					leap.stuckUntil = leap.landAt + 1.2
					view.lift = nil
					setAction(figure, "stuck") -- inferred equivalent call

					if leap.shadow then
						leap.shadow:Destroy()
						leap.shadow = nil
					end
				else
					local v2 = math.clamp((time - leap.jumpAt) / (leap.landAt - leap.jumpAt), 0, 1)
					view.lift = v2 * 360 * (1 - v2)

					if v2 >= 0.5 and not leap.falling then
						leap.falling = true

						if figure and figure.hasAction and figure:hasAction("fall") then
							setAction(figure, "fall") -- inferred equivalent call
						end
					end
				end
			end

			if figure and figure.setSquash then
				local v2 = 0

				if leap.phase == "air" then
					local v3 = time - leap.jumpAt

					for _, v4 in v do
						if v3 < v4[1] then
							v2 = v4[2]
							break
						end
					end
				end

				figure:setSquash(v2)
			end

			if leap.shadow then
				local stage = math.clamp(
					math.ceil(math.clamp((time - leap.start) / (leap.landAt - leap.start), 0, 1) * 4),
					1,
					4
				)

				if stage ~= leap.stage then
					if leap.stages[leap.stage] then
						leap.stages[leap.stage].Visible = false
					end

					leap.stages[stage].Visible = true
					leap.stage = stage
				end
			end

			if leap.phase == "stuck" and leap.stuckUntil <= time then
				setAction(figure) -- inferred equivalent call
				self:clearLeap(k)
			end
		else
			self:clearLeap(k)
		end
	end
end

local function faceTo(p, object, p2: number) -- 2 equivalent calls inferred from this helper
	if math.abs(p2) < 1 then
		return
	end

	local facing = p2 > 0 and 1 or -1
	p.faceLock = true
	p.facing = facing

	if object then
		object:setFacing(facing)
	end
end

function BossViews:onPoke(data)
	local matchView = self.matchView
	local figure, v2 = self:figureOf(data.id)

	if not v2 then
		return
	end

	self:clearBall(data.id)
	local dirX = math.cos(data.angle)
	local dirY = math.sin(data.angle)
	faceTo(v2, figure, dirX) -- inferred equivalent call

	if figure and figure.playClip and not figure:playClip("attack", true) then
		figure:playClip("spin", true)
	end

	local ball = self:makeBall(figure and figure.variant)
	ball.phase = "poke"
	ball.dirX = dirX
	ball.dirY = dirY
	ball.hitAt = matchView.time + data.time
	ball.finish = ball.hitAt + 0.25
	self.balls[data.id] = ball
	play("WreckerSwing", "Throw", matchView:volumeAt(v2.x, v2.y) * 0.5, 0.8) -- inferred equivalent call
end

function BossViews:onSlam(p)
	local matchView = self.matchView
	local figure, v2 = self:figureOf(p.id)

	if not v2 then
		return
	end

	self:clearBall(p.id)
	faceTo(v2, figure, p.x - v2.x) -- inferred equivalent call

	if figure and figure.playClip then
		figure:playClip("lift", true)
	end

	local ball = self:makeBall(figure and figure.variant)
	ball.phase = "lift"
	self.balls[p.id] = ball
	play("WreckerSwing", "Throw", matchView:volumeAt(v2.x, v2.y) * 0.6, 0.55) -- inferred equivalent call
end

function BossViews:onStagger(data)
	local matchView = self.matchView
	local figure, v2 = self:figureOf(data.id)

	if figure and figure.playClip and figure:hasAction("slam") then
		figure:playClip("slam", true)
	end

	local v3 = self.balls[data.id]

	if not v3 and v2 then
		v3 = self:makeBall(figure and figure.variant)
		self.balls[data.id] = v3
	end

	if v3 then
		local lastX = v3.lastX
		local lastY = v3.lastY
		v3.fromX = lastX
		v3.fromY = lastY
		v3.phase = "down"
		v3.downAt = matchView.time
		local x = data.x
		local y = data.y
		v3.x = x
		v3.y = y
		v3.finish = matchView.time + data.time
	end

	self.staggers[data.id] = matchView.time + data.time
end

local function parkBall(state)
	state.ball.Position = udim

	if state.chain then
		state.chain.Position = udim
	end

	for _, v2 in state.links or {} do
		v2.Position = udim
	end

	state.linksShown = 0
end

local function setBallVisible(data, visible: boolean)
	data.ball.Visible = visible

	if data.chain then
		data.chain.Visible = visible
	end

	for _, v2 in data.links or {} do
		v2.Visible = visible
	end
end

function BossViews:createBall(p: string?)
	local matchView = self.matchView
	local enemies = matchView.view.layers.Enemies
	local pixel = matchView.pixel

	local v2 = pixel and (p and pixel.sprites:get(`fx_wrecker_ball_{p}`) or pixel.sprites:get("fx_wrecker_ball"))
	local fxWreckerChain = pixel and pixel.sprites:get("fx_wrecker_chain")
	local Sprites

	if pixel then
		Sprites = require(script.Parent.Parent.Pixel.Sprites)
	end

	local ball = { linksShown = 0 }

	if v2 and Sprites then
		ball.ball = pixel.sprites:holder(enemies)
		ball.ball.Position = udim
		pixel.sprites:apply(Sprites.slot(ball.ball, 1), v2, 1, false, 1, 0, 0)
	else
		ball.ball = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = udim,
			Size = UDim2.fromScale(46, 46),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			Parent = enemies
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIStroke", { Color = Color3.fromRGB(40, 36, 34), Thickness = 2 })
		})
	end

	if not (fxWreckerChain and Sprites) then
		ball.chain = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = udim,
			Size = UDim2.fromScale(1, 6),
			BackgroundColor3 = color4,
			BorderSizePixel = 0,
			Parent = enemies
		})

		return ball
	end

	ball.links = {}

	for i = 1, 14 do
		local holder = pixel.sprites:holder(enemies)
		holder.Position = udim
		pixel.sprites:apply(Sprites.slot(holder, 1), fxWreckerChain, 1, false, 1, 0, 0)
		ball.links[i] = holder
	end

	return ball
end

function BossViews:makeBall(value: string?)
	local v2 = value or ""
	local pool = self.ballPools[v2]

	if not pool then
		pool = Pool.new(function()
			return self:createBall(value)
		end, setBallVisible, parkBall)

		self.ballPools[v2] = pool
	end

	return { gfx = pool:acquire(), pool = pool }
end

function BossViews:clearBall(p: number)
	local ball = self.balls[p]

	if not ball then
		return
	end

	ball.pool:release(ball.gfx)
	self.balls[p] = nil
	local figure, v2 = self:figureOf(p)

	if v2 then
		v2.faceLock = nil
	end

	if figure and figure.stopClip then
		figure:stopClip()
	end
end

function BossViews:updateBalls()
	local matchView = self.matchView
	local time = matchView.time
	local views = matchView.enemies.views
	local pixel = matchView.pixel

	for k, ball in self.balls do
		local view = views[k]

		if view and not (ball.finish and ball.finish <= time) then
			local figure = view.figure
			local v2, v3

			if figure and figure.attackPoint then
				v2, v3 = figure:attackPoint("hand")
			end

			local v4 = view.x + (v2 or view.facing * view.radius * 0.8)
			local v5 = view.y + (v3 or -view.radius * 0.6)
			local lastX, lastY, v6

			if ball.phase == "poke" then
				local v7 = not (ball.hitAt <= time) and 16 or math.min(1, (time - ball.hitAt) / 0.06) * 54 + 16

				lastX = v4 + ball.dirX * v7
				lastY = v5 + ball.dirY * v7
				v6 = view.y + ball.dirY * v7
			elseif ball.phase == "lift" then
				lastY = v5 - 60
				v6 = view.y + 1
				lastX = v4
			else
				local v7 = math.min(1, (time - ball.downAt) / 0.08)
				local fromX = ball.fromX or ball.x
				local fromY = ball.fromY or ball.y
				lastX = fromX + (ball.x - fromX) * v7
				lastY = fromY + (ball.y + 6 - fromY) * v7
				v6 = ball.y
			end

			ball.lastX = lastX
			ball.lastY = lastY
			local zIndex = math.floor(v6 / 4) + 100000

			if pixel then
				lastX = pixel.sprites:snap(lastX)
				lastY = pixel.sprites:snap(lastY)
			end

			local gfx = ball.gfx
			gfx.ball.Position = UDim2.fromScale(lastX, lastY)
			gfx.ball.ZIndex = zIndex + 1
			local v7 = lastX - v4
			local v8 = lastY - v5
			local v9 = math.sqrt(v7 * v7 + v8 * v8)

			if gfx.links then
				local linksShown = math.clamp(math.ceil(v9 / 17) - 1, 0, 14)

				for i = linksShown + 1, gfx.linksShown do
					gfx.links[i].Position = udim
				end

				gfx.linksShown = linksShown

				for i = 1, linksShown do
					local link = gfx.links[i]
					local v10 = i / (linksShown + 1)
					link.Position = UDim2.fromScale(
						pixel.sprites:snap(v4 + v7 * v10),
						pixel.sprites:snap(v5 + v8 * v10)
					)
					link.ZIndex = zIndex
				end
			elseif gfx.chain then
				gfx.chain.Position = UDim2.fromScale((v4 + lastX) / 2, (v5 + lastY) / 2)
				gfx.chain.Size = UDim2.fromScale(v9, 6)
				gfx.chain.Rotation = math.deg((math.atan2(v8, v7)))
				gfx.chain.ZIndex = zIndex
			end
		else
			self:clearBall(k)
		end
	end
end

function BossViews:onWreckerHit(data)
	local matchView = self.matchView
	local _, v2 = self:figureOf(data.id)
	local v3 = not v2 and 0 or math.atan2(data.y - v2.y, data.x - v2.x)
	matchView.effects:sparks(data.x, data.y, v3, color5, 6)
	local v4 = matchView:volumeAt(data.x, data.y)

	if data.slot == matchView.slot then
		matchView:shake(12)
		v4 = 1
	end

	play("WreckerClang", "MetalClang", v4, 0.6) -- inferred equivalent call
end

function BossViews.onPushed(p, data)
	p.matchView.localPlayer:startPush(data.toX, data.toY, data.time)
end

function BossViews.aimPriority(p, p2, _: number, _: number): nil | string
	local stagger = p.staggers[p2.id]

	if stagger and p.matchView.time < stagger then
		return "first"
	end

	return nil
end

function BossViews:update(_: number)
	if next(self.leaps) then
		self:updateLeaps()
	end

	if next(self.balls) then
		self:updateBalls()
	end

	if next(self.staggers) then
		local time = self.matchView.time

		for k, stagger in self.staggers do
			if not (stagger <= time) then
				continue
			end

			self.staggers[k] = nil
			setAction(self:figureOf(k), nil) -- inferred equivalent call
		end
	end
end

function BossViews:destroy()
	for k in self.leaps do
		self:clearLeap(k)
	end

	for k in self.balls do
		self:clearBall(k)
	end

	table.clear(self.staggers)
end

return BossViews