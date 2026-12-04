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
	self.sand = {}
	self.sandTrails = {}
	return self
end

local function play(p: string, p2: string, p3: number, p4: number?) -- 7 equivalent calls inferred from this helper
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

local function setAction(object, p: string?) -- 9 equivalent calls inferred from this helper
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

local color6 = Color3.fromRGB(214, 182, 122)
local color7 = Color3.fromRGB(246, 222, 164)
local color8 = Color3.fromRGB(122, 90, 52)
local color9 = Color3.fromRGB(255, 36, 36)
local color10 = Color3.fromRGB(190, 12, 12)
local v2 = { 0.72, 0.52 }

local _ = { x = 150, top = 130, bottom = 150 }

local function laneGrid(data, width: number, unit: number)
	local dirX = data.dirX
	local dirY = data.dirY
	local v3 = math.abs(dirX) * data.length + math.abs(dirY) * width
	local v4 = math.abs(dirY) * data.length + math.abs(dirX) * width
	local px = unit * math.max(1, (math.ceil(math.max(v3, v4) / unit / 100)))
	local cols = math.max(2, (math.round(v3 / px)))
	local rows = math.max(2, (math.round(v4 / px)))
	local v5 = data.x0 + dirX * data.length / 2
	local v6 = data.y0 + dirY * data.length / 2
	return {
		px = px,
		cols = cols,
		rows = rows,
		cx = math.round(v5 / unit) * unit,
		cy = math.round(v6 / unit) * unit,
		at = function(p: number, p2: number)
			local v7 = (p + 0.5 - cols / 2) * px
			local v8 = (p2 + 0.5 - rows / 2) * px
			return v7 * dirX + v8 * dirY + data.length / 2, v8 * dirX - v7 * dirY
		end
	}
end

local function fillRuns(root, grid, width: number, p: number, p2: number, zIndex: number)
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(grid.cx, grid.cy),
		Size = UDim2.fromScale(grid.cols * grid.px, grid.rows * grid.px),
		BackgroundTransparency = 1,
		ZIndex = zIndex
	})

	local halfWidth = width / 2

	for i = 0, grid.rows - 1 do
		local v3 = nil

		for j = 0, grid.cols do
			local v4

			if j < grid.cols then
				local v5, v6 = grid.at(j, i)

				if p <= v5 and v5 < p2 then
					v4 = math.abs(v6) <= halfWidth
				else
					v4 = false
				end
			else
				v4 = false
			end

			if v4 and not v3 then
				v3 = j
			elseif not v4 and v3 then
				Create("Frame", {
					Name = "Fill",
					Position = UDim2.fromScale(v3 / grid.cols, i / grid.rows),
					Size = UDim2.fromScale((j - v3) / grid.cols, 1 / grid.rows),
					BackgroundColor3 = color9,
					BackgroundTransparency = 0.28,
					BorderSizePixel = 0,
					ZIndex = zIndex,
					Parent = parent
				})
				v3 = nil
			end
		end
	end

	parent.Parent = root
	return parent
end

local function unpackLanes(lanes)
	local result = {}

	for i = 1, #(lanes or {}) - 3, 4 do
		local option = lanes[i]
		local option2 = lanes[i + 1]
		local option3 = lanes[i + 2]
		local option4 = lanes[i + 3]
		local v3 = option3 - option
		local v4 = option4 - option2
		local length = math.sqrt(v3 * v3 + v4 * v4)

		if length >= 1 then
			table.insert(result, {
				x0 = option,
				y0 = option2,
				dirX = v3 / length,
				dirY = v4 / length,
				length = length
			})
		end
	end

	return result
end

function BossViews:sandGround()
	local layers = self.matchView.view.layers
	return layers.Night or layers.Aura
end

local function sandRoot(parent, name: string) -- 2 equivalent calls inferred from this helper
	return Create("Frame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent
	})
end

function BossViews:buildSandBand(p, state)
	local matchView = self.matchView
	local root = p.root

	if matchView.pixel then
		local unit = matchView.pixel.unit
		local grid = laneGrid(state, p.width, unit)
		local halfWidth = p.width / 2
		local shape = PixelUi.shape(nil, grid.cols, grid.rows, function(p2, p3): boolean
			local v3, v4 = grid.at(p2, p3)
			return v3 >= 0 and v3 <= state.length and math.abs(v4) <= halfWidth
		end, color9, color10, grid.px, 1, v2[1], 0.05)
		shape.AnchorPoint = Vector2.new(0.5, 0.5)
		shape.Position = UDim2.fromScale(grid.cx, grid.cy)
		shape.Size = UDim2.fromScale(grid.cols * grid.px, grid.rows * grid.px)
		local children = {}

		for _, child in shape:GetChildren() do
			if child.Name == "Fill" then
				table.insert(children, child)
			end
		end

		shape.Parent = root
		state.band = shape
		state.baseFills = children
		state.grid = grid
	else
		state.band = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(
				state.x0 + state.dirX * state.length / 2,
				state.y0 + state.dirY * state.length / 2
			),
			Size = UDim2.fromScale(state.length, p.width),
			Rotation = math.deg((math.atan2(state.dirY, state.dirX))),
			BackgroundColor3 = color9,
			BackgroundTransparency = v2[1],
			BorderSizePixel = 0,
			Parent = root
		}, { Create("UIStroke", { Color = color10, Thickness = 3 }) })

		state.fillBar = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = color9,
			BackgroundTransparency = 0.28,
			BorderSizePixel = 0,
			Parent = state.band
		})
	end

	state.stage = 0
end

function BossViews:clearSand(p: number)
	local v3 = self.sand[p]

	if not v3 then
		return
	end

	self.sand[p] = nil
	local fx = self.matchView.pixel and self.matchView.pixel.fx

	for _, lane in v3.lanes do
		if lane.arrow then
			lane.arrow.root:Destroy()
		end

		if lane.crest and fx then
			fx:stop(lane.crest)
		end
	end

	v3.root:Destroy()

	if v3.crestRoot then
		v3.crestRoot:Destroy()
	end

	if v3.cast then
		local figure = self:figureOf(p)

		if figure and figure.hasAction and figure:hasAction("cast") then
			setAction(figure) -- inferred equivalent call
		end
	end
end

function BossViews:onSandCast(data)
	local matchView = self.matchView
	self:clearSand(data.id)
	local lanes = unpackLanes(data.lanes)
	local v3 = {
		id = data.id,
		lanes = lanes,
		width = data.width or 90,
		dir = data.dir,
		castStart = matchView.time,
		castTime = math.max(0.1, data.time or 1),
		cast = true,
		root = sandRoot(self:sandGround(), "SandWarn") -- inferred equivalent call
	}

	self.sand[data.id] = v3

	for _, v4 in lanes do
		self:buildSandBand(v3, v4)
	end

	local figure, v4 = self:figureOf(data.id)

	if figure and figure.hasAction and figure:hasAction("cast") then
		setAction(figure, "cast") -- inferred equivalent call
	end

	local v5

	if v4 then
		v5 = v4.x
	else
		v5 = lanes[1] and lanes[1].x0 or 0
	end

	local v6

	if v4 then
		v6 = v4.y
	else
		v6 = lanes[1] and lanes[1].y0 or 0
	end

	local volumeAt = matchView:volumeAt(v5, v6)

	if volumeAt > 0.02 then
		Sounds.play(Sounds.has("SandRumble") and "SandRumble" or "BurrowRumble", volumeAt)
	end
end

function BossViews:fillSandStages(state, p, p2: number)
	local stage = math.min(10, p2)

	if stage <= (state.stage or 0) then
		return
	end

	if state.grid then
		local v3 = state.length / 10

		for i = state.stage + 1, stage do
			fillRuns(p.root, state.grid, p.width, (i - 1) * v3, i * v3 + (i == 10 and 1 or 0), 2)
		end
	elseif state.fillBar then
		state.fillBar.Size = UDim2.fromScale(stage / 10, 1)
	end

	state.stage = stage
end

function BossViews:sandCrestPlaceholder(p, data)
	local matchView = self.matchView

	if not matchView.pixel then
		return nil
	end

	local unit = matchView.pixel.unit
	local v3 = laneGrid({
		x0 = data.x0,
		y0 = data.y0,
		dirX = data.dirX,
		dirY = data.dirY,
		length = 40
	}, p.width, unit)
	local halfWidth = p.width / 2
	local shape = PixelUi.shape(nil, v3.cols, v3.rows, function(p2, p3): boolean
		local v4, v5 = v3.at(p2, p3)
		return v4 >= 0 and v4 <= 40 and math.abs(v5) <= halfWidth
	end, color6, color8, v3.px, 1, 0, 0)
	shape.AnchorPoint = Vector2.new(0.5, 0.5)
	shape.Size = UDim2.fromScale(v3.cols * v3.px, v3.rows * v3.px)
	shape.Parent = p.crestRoot
	return shape
end

function BossViews:onSandWave(data)
	local matchView = self.matchView
	local v3 = self.sand[data.id]

	if not v3 then
		self:onSandCast({
			id = data.id,
			time = 0.1,
			lanes = data.lanes,
			width = data.width,
			dir = data.dir
		})
		v3 = self.sand[data.id]

		if not v3 then
			return
		end
	end

	for _, lane in v3.lanes do
		self:fillSandStages(lane, v3, 10)

		if lane.arrow then
			Pool.hide(lane.arrow.root)
		end
	end

	if v3.cast then
		local figure = self:figureOf(data.id)

		if figure and figure.hasAction and figure:hasAction("cast") then
			setAction(figure) -- inferred equivalent call
		end
	end

	v3.cast = false
	v3.rolling = true
	v3.rollStart = matchView.time
	v3.speed = data.speed or 760
	v3.dir = data.dir or v3.dir
	local fx = matchView.pixel and matchView.pixel.fx
	local v4

	if v3.dir then
		v4 = `fx_sand_crest_{v3.dir}`
	end

	local v5 = fx and v4 and fx.sprites:get(v4) ~= nil

	if not v5 then
		v3.crestRoot = sandRoot(matchView.view.layers.Effects, "SandCrests") -- inferred equivalent call
	end

	for _, lane in v3.lanes do
		if v5 then
			lane.crest = fx:play(v4, lane.x0, lane.y0, { loop = true, z = 3, always = true })
		else
			lane.crestShape = self:sandCrestPlaceholder(v3, lane)
		end

		lane.trailAt = 20
		lane.dustAt = 0
	end

	local lane = v3.lanes[1]
	play("SandRoll", "Shockwave", matchView:volumeAt(lane and lane.x0 or 0, lane and lane.y0 or 0), 0.6) -- inferred equivalent call
end

function BossViews:onSandWaveEnd(p)
	self:clearSand(p.id)
end

function BossViews.onSandHit(p, p2)
	local matchView = p.matchView
	local fx = matchView.pixel and matchView.pixel.fx

	if not (fx and fx.sprites:get("fx_sand_hit") and fx:play("fx_sand_hit", p2.x, p2.y, { z = 4 })) then
		matchView.effects:dust(p2.x, p2.y + 8, 80, color6)
		matchView.effects:dust(p2.x, p2.y - 10, 60, color7)
	end

	play("SandHit", "Impact", matchView:volumeAt(p2.x, p2.y), 0.7) -- inferred equivalent call
end

function BossViews:sandArrow(state, p: number, p2: number, vector2: Vector2)
	local matchView = self.matchView
	local dropViews = matchView.dropViews

	if not dropViews then
		return
	end

	local v3 = vector2.Y / 1000
	local v4 = 150 * v3
	local v5 = vector2.X - 150 * v3
	local v6 = 130 * v3
	local v7 = vector2.Y - 150 * v3
	local worldToScreen = matchView.view:worldToScreen(p, p2)
	local worldToScreen2 = matchView.view:worldToScreen(
		state.x0 + state.dirX * state.length,
		state.y0 + state.dirY * state.length
	)
	local v8 = nil

	if worldToScreen.X < v4 or v5 < worldToScreen.X or worldToScreen.Y < v6 or v7 < worldToScreen.Y then
		local v9 = worldToScreen2 - worldToScreen
		local maxValue = 0
		local minValue = 1
		local v10 = true

		for _, v11 in {
			{ -v9.X, worldToScreen.X - v4 },
			{ v9.X, v5 - worldToScreen.X },
			{ -v9.Y, worldToScreen.Y - v6 },
			{ v9.Y, v7 - worldToScreen.Y }
		} do
			local v12 = v11[1]
			local v13 = v11[2]

			if v12 == 0 then
				if v13 < 0 then
					v10 = false
				end
			else
				local v14 = v13 / v12

				if v12 < 0 then
					maxValue = math.max(maxValue, v14)
				else
					minValue = math.min(minValue, v14)
				end
			end
		end

		if v10 and maxValue <= minValue then
			v8 = worldToScreen + v9 * maxValue
		end
	end

	if v8 then
		if not state.arrow then
			state.arrow = dropViews:createArrow({ icon = "warning", color = color9 })
		end

		local arrow = state.arrow
		Pool.show(arrow.root)
		arrow.root.Position = UDim2.fromOffset(v8.X, v8.Y)
		arrow.pivot.Rotation = math.deg((math.atan2(worldToScreen.Y - v8.Y, worldToScreen.X - v8.X)))
		arrow.scale.Scale = v3 * (math.abs((math.sin(os.clock() * 8))) * 0.12 + 1.05)
	elseif state.arrow then
		Pool.hide(state.arrow.root)
	end
end

function BossViews:updateSand()
	local matchView = self.matchView
	local time = matchView.time
	local screenSize = matchView.view:getScreenSize()
	local fx = matchView.pixel and matchView.pixel.fx
	local v3 = fx and fx.sprites:get("fx_sand_trail") ~= nil
	local v4 = math.round((v2[1] + (v2[2] - v2[1]) * math.abs((math.sin(time * 9)))) / 0.05) * 0.05

	for k, v5 in self.sand do
		if v5.pulse ~= v4 then
			v5.pulse = v4

			for _, lane in v5.lanes do
				if lane.baseFills then
					for _, baseFill in lane.baseFills do
						PixelUi.paintRun(baseFill, nil, v4)
					end
				elseif lane.band and not lane.grid then
					lane.band.BackgroundTransparency = v4
				end
			end
		end

		if v5.cast then
			local v6 = (time - v5.castStart) / v5.castTime

			for _, lane in v5.lanes do
				self:fillSandStages(lane, v5, (math.floor(v6 * 10 + 1e-6)))
				self:sandArrow(lane, lane.x0, lane.y0, screenSize)
			end

			if v6 >= 1.6 then
				self:clearSand(k)
			end
		elseif v5.rolling then
			local v6 = (time - v5.rollStart) * v5.speed
			local v7 = false

			for _, lane in v5.lanes do
				if lane.done then
					continue
				end

				local v8 = math.min(v6, lane.length)
				local v9 = lane.x0 + lane.dirX * v8
				local v10 = lane.y0 + lane.dirY * v8

				while lane.trailAt <= v8 do
					local v11 = lane.x0 + lane.dirX * lane.trailAt
					local v12 = lane.y0 + lane.dirY * lane.trailAt

					if not (v3 and fx:play("fx_sand_trail", v11, v12, { z = 2 })) then
						self:sandTrail(v11, v12)
					end

					lane.trailAt += 40
				end

				while lane.dustAt <= v8 do
					matchView.effects:dust(
						lane.x0 + lane.dirX * lane.dustAt,
						lane.y0 + lane.dirY * lane.dustAt + 8,
						60,
						color6
					)

					lane.dustAt += 70
				end

				if lane.length <= v6 then
					lane.done = true

					if lane.crest and fx then
						fx:stop(lane.crest)
						lane.crest = nil
					end

					if lane.crestShape then
						lane.crestShape:Destroy()
						lane.crestShape = nil
					end

					matchView.effects:dust(v9, v10 + 8, 110, color6)
					matchView.effects:dust(v9, v10 - 10, 80, color7)
				else
					v7 = true

					if lane.crest and fx then
						fx:move(lane.crest, v9, v10)
					elseif lane.crestShape and matchView.pixel then
						local unit = matchView.pixel.unit
						local v11 = v9 - lane.dirX * 40 / 2
						local v12 = v10 - lane.dirY * 40 / 2
						lane.crestShape.Position = UDim2.fromScale(
							math.round(v11 / unit) * unit,
							math.round(v12 / unit) * unit
						)
					end
				end
			end

			if not v7 then
				self:clearSand(k)
			end
		end
	end

	self:updateSandTrails(time)
end

function BossViews:sandTrail(p: number, p2: number)
	local matchView = self.matchView

	if not matchView.pixel then
		return
	end

	local unit = matchView.pixel.unit
	local v3 = math.round(56 / unit)
	local v4 = math.round(24 / unit)

	if not self.sandTrailRoot then
		self.sandTrailRoot = Create("Frame", {
			Name = "SandTrails",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = self:sandGround()
		})
	end

	local ellipse = PixelUi.ellipse(self.sandTrailRoot, v3, v4, color6, color8, unit, 1, 0.2, 0.35)
	ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
	ellipse.Position = UDim2.fromScale(math.round(p / unit) * unit, math.round((p2 + 10) / unit) * unit)
	ellipse.Size = UDim2.fromScale(v3 * unit, v4 * unit)
	table.insert(self.sandTrails, { shape = ellipse, born = matchView.time })
end

function BossViews:updateSandTrails(p: number)
	local sandTrails = self.sandTrails

	for i = #sandTrails, 1, -1 do
		local sandTrail = sandTrails[i]
		local v3 = p - sandTrail.born

		if v3 >= 1.6 then
			sandTrail.shape:Destroy()
			sandTrails[i] = sandTrails[#sandTrails]
			sandTrails[#sandTrails] = nil
		elseif v3 >= 0.8 then
			local fade = math.floor((v3 / 1.6 - 0.5) * 2 * 4) / 4

			if sandTrail.fade ~= fade then
				sandTrail.fade = fade

				for _, child in sandTrail.shape:GetChildren() do
					PixelUi.paintRun(child, nil, fade * 0.8 + 0.2)
				end
			end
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
	local figure, v3 = self:figureOf(data.id)

	if not v3 then
		return
	end

	self:clearBall(data.id)
	local dirX = math.cos(data.angle)
	local dirY = math.sin(data.angle)
	faceTo(v3, figure, dirX) -- inferred equivalent call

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
	play("WreckerSwing", "Throw", matchView:volumeAt(v3.x, v3.y) * 0.5, 0.8) -- inferred equivalent call
end

function BossViews:onSlam(p)
	local matchView = self.matchView
	local figure, v3 = self:figureOf(p.id)

	if not v3 then
		return
	end

	self:clearBall(p.id)
	faceTo(v3, figure, p.x - v3.x) -- inferred equivalent call

	if figure and figure.playClip then
		figure:playClip("lift", true)
	end

	local ball = self:makeBall(figure and figure.variant)
	ball.phase = "lift"
	self.balls[p.id] = ball
	play("WreckerSwing", "Throw", matchView:volumeAt(v3.x, v3.y) * 0.6, 0.55) -- inferred equivalent call
end

function BossViews:onStagger(data)
	local matchView = self.matchView
	local figure, v3 = self:figureOf(data.id)

	if figure and figure.playClip and figure:hasAction("slam") then
		figure:playClip("slam", true)
	end

	local v4 = self.balls[data.id]

	if not v4 and v3 then
		v4 = self:makeBall(figure and figure.variant)
		self.balls[data.id] = v4
	end

	if v4 then
		local lastX = v4.lastX
		local lastY = v4.lastY
		v4.fromX = lastX
		v4.fromY = lastY
		v4.phase = "down"
		v4.downAt = matchView.time
		local x = data.x
		local y = data.y
		v4.x = x
		v4.y = y
		v4.finish = matchView.time + data.time
	end

	self.staggers[data.id] = matchView.time + data.time
end

local function parkBall(state)
	state.ball.Position = udim

	if state.chain then
		state.chain.Position = udim
	end

	for _, v3 in state.links or {} do
		v3.Position = udim
	end

	state.linksShown = 0
end

local function setBallVisible(data, visible: boolean)
	data.ball.Visible = visible

	if data.chain then
		data.chain.Visible = visible
	end

	for _, v3 in data.links or {} do
		v3.Visible = visible
	end
end

function BossViews:createBall(p: string?)
	local matchView = self.matchView
	local enemies = matchView.view.layers.Enemies
	local pixel = matchView.pixel

	local v3 = pixel and (p and pixel.sprites:get(`fx_wrecker_ball_{p}`) or pixel.sprites:get("fx_wrecker_ball"))
	local fxWreckerChain = pixel and pixel.sprites:get("fx_wrecker_chain")
	local Sprites

	if pixel then
		Sprites = require(script.Parent.Parent.Pixel.Sprites)
	end

	local ball = { linksShown = 0 }

	if v3 and Sprites then
		ball.ball = pixel.sprites:holder(enemies)
		ball.ball.Position = udim
		pixel.sprites:apply(Sprites.slot(ball.ball, 1), v3, 1, false, 1, 0, 0)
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
	local v3 = value or ""
	local pool = self.ballPools[v3]

	if not pool then
		pool = Pool.new(function()
			return self:createBall(value)
		end, setBallVisible, parkBall)

		self.ballPools[v3] = pool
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
	local figure, v3 = self:figureOf(p)

	if v3 then
		v3.faceLock = nil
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
			local v3, v4

			if figure and figure.attackPoint then
				v3, v4 = figure:attackPoint("hand")
			end

			local v5 = view.x + (v3 or view.facing * view.radius * 0.8)
			local v6 = view.y + (v4 or -view.radius * 0.6)
			local lastX, lastY, v7

			if ball.phase == "poke" then
				local v8 = not (ball.hitAt <= time) and 16 or math.min(1, (time - ball.hitAt) / 0.06) * 54 + 16

				lastX = v5 + ball.dirX * v8
				lastY = v6 + ball.dirY * v8
				v7 = view.y + ball.dirY * v8
			elseif ball.phase == "lift" then
				lastY = v6 - 60
				v7 = view.y + 1
				lastX = v5
			else
				local v8 = math.min(1, (time - ball.downAt) / 0.08)
				local fromX = ball.fromX or ball.x
				local fromY = ball.fromY or ball.y
				lastX = fromX + (ball.x - fromX) * v8
				lastY = fromY + (ball.y + 6 - fromY) * v8
				v7 = ball.y
			end

			ball.lastX = lastX
			ball.lastY = lastY
			local zIndex = math.floor(v7 / 4) + 100000

			if pixel then
				lastX = pixel.sprites:snap(lastX)
				lastY = pixel.sprites:snap(lastY)
			end

			local gfx = ball.gfx
			gfx.ball.Position = UDim2.fromScale(lastX, lastY)
			gfx.ball.ZIndex = zIndex + 1
			local v8 = lastX - v5
			local v9 = lastY - v6
			local v10 = math.sqrt(v8 * v8 + v9 * v9)

			if gfx.links then
				local linksShown = math.clamp(math.ceil(v10 / 17) - 1, 0, 14)

				for i = linksShown + 1, gfx.linksShown do
					gfx.links[i].Position = udim
				end

				gfx.linksShown = linksShown

				for i = 1, linksShown do
					local link = gfx.links[i]
					local v11 = i / (linksShown + 1)
					link.Position = UDim2.fromScale(
						pixel.sprites:snap(v5 + v8 * v11),
						pixel.sprites:snap(v6 + v9 * v11)
					)
					link.ZIndex = zIndex
				end
			elseif gfx.chain then
				gfx.chain.Position = UDim2.fromScale((v5 + lastX) / 2, (v6 + lastY) / 2)
				gfx.chain.Size = UDim2.fromScale(v10, 6)
				gfx.chain.Rotation = math.deg((math.atan2(v9, v8)))
				gfx.chain.ZIndex = zIndex
			end
		else
			self:clearBall(k)
		end
	end
end

function BossViews:onWreckerHit(data)
	local matchView = self.matchView
	local _, v3 = self:figureOf(data.id)
	local v4 = not v3 and 0 or math.atan2(data.y - v3.y, data.x - v3.x)
	matchView.effects:sparks(data.x, data.y, v4, color5, 6)
	local v5 = matchView:volumeAt(data.x, data.y)

	if data.slot == matchView.slot then
		matchView:shake(12)
		v5 = 1
	end

	play("WreckerClang", "MetalClang", v5, 0.6) -- inferred equivalent call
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

	if next(self.sand) or #self.sandTrails > 0 then
		self:updateSand()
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

	for k in self.sand do
		self:clearSand(k)
	end

	for _, sandTrail in self.sandTrails do
		sandTrail.shape:Destroy()
	end

	table.clear(self.sandTrails)

	if self.sandTrailRoot then
		self.sandTrailRoot:Destroy()
		self.sandTrailRoot = nil
	end
end

return BossViews