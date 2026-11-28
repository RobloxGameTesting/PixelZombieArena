local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Waves = require(ReplicatedStorage.Shared.Defs.Waves)
local Create = require(script.Parent.Parent.UI.Create)
local Haptics = require(script.Parent.Parent.Haptics)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Sounds = require(script.Parent.Parent.Sounds)

local v = { 26, 50 }

local color = Color3.fromRGB(14, 16, 30)

local v2 = {
	{ name = "fx_boom_slug_l", share = 0.35, scale = 1, scorch = 54 },
	{ name = "fx_boom_l", share = 0.35, scale = 1, scorch = 46 },
	{ name = "fx_boom_m", share = 0.3, scale = 1, scorch = 34 }
}

local color2 = Color3.fromRGB(255, 170, 60)
local color3 = Color3.fromRGB(30, 27, 25)

local v3 = { Color3.fromRGB(120, 114, 106), Color3.fromRGB(86, 80, 74) }

local v4 = { 0.66, 1.1 }

local color4 = Color3.fromRGB(255, 120, 60)

local AirStrikeViews = {}
AirStrikeViews.__index = AirStrikeViews

local function makeSilhouette()
	local function covered(p: number, p2: number): boolean
		local v5 = math.abs(p2)

		local v6 = 6

		if p > 38 then
			v6 = math.sqrt((math.max(0, 1 - ((p - 38) / 22) ^ 2))) * 6
		elseif p < -30 then
			v6 = 6 - (-30 - p) * 3.5 / 30
		end

		if p >= -60 and p <= 60 and v5 <= v6 then
			return true
		end

		local v7 = 14 - v5 * 0.3

		if v5 <= 78 and p <= v7 and -14 - v5 * 0.1 <= p then
			return true
		end

		for _, v8 in v do
			if not (math.abs(v5 - v8) <= 3) then
				continue
			end

			local v9 = 14 - 0.3 * v8

			if p <= v9 + 13 and v9 + -6 <= p then
				return true
			end
		end

		return v5 <= 28 and p <= -42 - v5 * 0.25 and -56 - v5 * 0.1 <= p
	end

	local silhouette = {}
	local v5 = {}
	local function addRun(i: number, p: number, p2: number, p3)
		local formatted = `{p}:{p2}`
		p3[formatted] = true
		local v6 = v5[formatted]

		if v6 and v6[4] == i - 1 then
			v6[4] = i
			return
		end

		local v7 = { p, p2, i, i }
		v5[formatted] = v7
		table.insert(silhouette, v7)
	end

	for i = -78, 78 do
		local v6 = nil
		local v7 = {}

		for j = -62, 63 do
			local v8 = covered(j + 0.5, i + 0.5)

			if v8 and not v6 then
				v6 = j
			elseif not v8 and v6 then
				addRun(i, v6, j - 1, v7)
				v6 = nil
			end
		end

		for k in v5 do
			if not v7[k] then
				v5[k] = nil
			end
		end
	end

	return silhouette
end

local silhouette = makeSilhouette()

function AirStrikeViews.new(matchView)
	local self = setmetatable({}, AirStrikeViews)
	self.matchView = matchView
	self.strike = nil
	self.bomber = nil
	self.maxBooms = LowEnd.pick(140, 84, 42)
	self.supports = {}
	self.supportPlanes = {}
	return self
end

function AirStrikeViews.support(data, data2)
	if #data.supports >= 6 then
		return
	end

	if Sounds.has("AirSupportFly") then
		Sounds.play("AirSupportFly", data.matchView:volumeAt(data2.x + data2.dir * data2.length / 2, data2.y))
	end

	local plane = table.remove(data.supportPlanes) or {}
	table.insert(data.supports, {
		plane = plane,
		x = data2.x,
		y = data2.y,
		dir = data2.dir,
		speed = data2.speed,
		length = data2.length,
		startAt = data.matchView.time,
		whooshed = false
	})
end

function AirStrikeViews:updateSupports()
	local supports = self.supports

	if #supports == 0 then
		return
	end

	local matchView = self.matchView
	local view = matchView.view
	local pixelUnit = view.pixelUnit or 2.2222
	local pixelStep = view.pixelStep or view.scale * pixelUnit
	local time = matchView.time

	for i = #supports, 1, -1 do
		local support = supports[i]
		local v5 = (time - support.startAt) * support.speed
		local plane = support.plane

		if support.length <= v5 then
			if plane.root then
				plane.root.Position = UDim2.fromOffset(-10000, -10000)
			end

			table.insert(self.supportPlanes, plane)
			supports[i] = supports[#supports]
			supports[#supports] = nil
		else
			if plane.step ~= pixelStep or plane.dir ~= support.dir then
				self:buildPlane(plane, pixelStep, support.dir)
			end

			local v6 = support.x + support.dir * v5
			local worldToScreen = view:worldToScreen(
				math.round(v6 / pixelUnit) * pixelUnit,
				math.round(support.y / pixelUnit) * pixelUnit
			)
			plane.root.Position = UDim2.fromOffset(math.round(worldToScreen.X), (math.round(worldToScreen.Y)))

			if not support.whooshed and support.length * 0.3 <= v5 then
				support.whooshed = true
				Sounds.play("Dash", 1.2 * matchView:volumeAt(v6, support.y), 0.55)
			end
		end
	end
end

function AirStrikeViews:buildPlane(p, step: number, dir: number, value: number?)
	if p.root then
		p.root:Destroy()
	end

	local v5 = value or 1
	local v6 = Create("Frame", {
		Name = "PlaneShadow",
		Size = UDim2.fromOffset(0, 0),
		Position = UDim2.fromOffset(-10000, -10000),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = self.matchView.view.gameGui
	})

	local function edge(p2: number) -- 4 equivalent calls inferred from this helper
		return (math.round(p2 * v5 * step))
	end

	for _, v7 in silhouette do
		local v8 = v7[1]
		local v9 = v7[2]

		if dir < 0 then
			local v10 = -v9
			v9 = -v8
			v8 = v10
		end

		local v10 = edge(v7[3]) -- inferred equivalent call
		local v11 = edge(v7[4] + 1) -- inferred equivalent call
		local v12 = edge(v8) -- inferred equivalent call
		local v13 = edge(v9 + 1) -- inferred equivalent call

		if v10 < v11 and v12 < v13 then
			Create("Frame", {
				Size = UDim2.fromOffset(v13 - v12, v11 - v10),
				Position = UDim2.fromOffset(v12, v10),
				BackgroundColor3 = color,
				BackgroundTransparency = 0.52,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = v6
			})
		end
	end

	p.root = v6
	p.step = step
	p.dir = dir
	p.slot = nil
end

function AirStrikeViews:buildSprite(p, object, sprite, step: number, dir: number)
	if p.root then
		p.root:Destroy()
	end

	local root = Create("Frame", {
		Name = "BossBomberShadow",
		Size = UDim2.fromOffset(0, 0),
		Position = UDim2.fromOffset(-10000, -10000),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = self.matchView.view.gameGui
	})

	local slot = object.slot(root, 3)
	slot.label.ImageColor3 = color
	slot.label.ImageTransparency = 0.52
	p.root = root
	p.step = step
	p.dir = dir
	p.slot = slot
	p.sprite = sprite
	object:apply(slot, sprite, 1, dir < 0, step)
end

function AirStrikeViews:start(data)
	local matchView = self.matchView
	local airStrike = Waves.airStrike
	local startAt = matchView.time + (data.delay or airStrike.delay)
	self.strike = {
		startAt = startAt,
		endAt = startAt + data.length / airStrike.speed + airStrike.fall + 0.6,
		dir = data.dir,
		x = data.x,
		length = data.length,
		started = false,
		lane = 0,
		column = 0,
		bombX = nil,
		booms = 0,
		scorches = 0,
		whooshed = false,
		cells = {}
	}
end

function AirStrikeViews.struck(p, p2: number): boolean
	local strike = p.strike

	if strike and strike.bombX then
		return (p2 - strike.bombX) * strike.dir <= 150
	end

	return false
end

function AirStrikeViews:pickBoom()
	local v5 = math.random()

	for _, v6 in v2 do
		v5 -= v6.share

		if v5 <= 0 then
			return v6
		end
	end

	return v2[#v2]
end

function AirStrikeViews:boom(p: number, p2: number)
	local strike = self.strike
	strike.booms += 1
	local matchView = self.matchView
	local fx = matchView.pixel and matchView.pixel.fx
	local boom = self:pickBoom()
	local delay = math.random() * 0.08

	if fx then
		fx:play(boom.name, p, p2, { scale = boom.scale, delay = delay })
	else
		matchView.effects:burst(p, p2, boom.scorch, color2)
	end

	if strike.scorches < 18 and math.random() < 0.5 then
		strike.scorches += 1
		matchView.effects:splat(p, p2 + 6, boom.scorch, color3)
	end
end

function AirStrikeViews:column(p: number, p2: number, p3: number, p4: number, p5: number)
	local strike = self.strike
	local v5 = p3 + (p2 % 2 == 0 and 0 or 54) - math.random() * 108 * 0.3

	local matchView = self.matchView
	strike.columnYs = strike.columnYs or {}
	table.clear(strike.columnYs)
	local count = 0

	while v5 <= p4 and count < p5 and strike.booms < self.maxBooms do
		local v6 = p + (math.random() * 2 - 1) * 40
		local v7 = v5 + (math.random() * 2 - 1) * 40
		self:boom(v6, v7)
		table.insert(strike.columnYs, v7)
		count += 1
		v5 += 108
	end

	if count > 0 then
		matchView:shake(5)
		Haptics.play("boom", 0.7)
		local v6 = math.clamp((p - strike.x) * strike.dir / strike.length, 0, 1)
		Sounds.play("Explosion", 1.25, v4[1] + (v4[2] - v4[1]) * v6 + math.random() * 0.08)

		if math.random() < 0.5 then
			matchView.effects:gibs(p, (p3 + p4) / 2, v3, 3, 1.4)
		end
	end

	return count
end

function AirStrikeViews:targets(p: number, p2: number, p3: number?, p4: number)
	local strike = self.strike
	local dir = strike.dir
	local count = 0

	for _, view in self.matchView.enemies.views do
		if p4 <= count or strike.booms >= self.maxBooms then
			break
		end

		if not view.onScreen or view.def.boss then
			continue
		end

		local x = view.x

		if (x - p) * dir < 0 or (x - p2) * dir > 0 then
			continue
		end

		local v5 = math.floor(x / 90) * 4096 + math.floor(view.y / 90)

		if strike.cells[v5] then
			continue
		end

		strike.cells[v5] = true
		local v6 = false

		if p3 and math.abs(x - p3) < 70 then
			for _, v7 in strike.columnYs or {} do
				if math.abs(view.y - v7) < 70 then
					v6 = true
					break
				end
			end
		end

		if v6 then
			continue
		end

		self:boom(x + (math.random() * 2 - 1) * 10, view.y - view.radius * 0.4)
		count += 1
	end

	return count
end

function AirStrikeViews:update()
	self:updateSupports()
	local strike = self.strike

	if not strike then
		return
	end

	local matchView = self.matchView
	local view = matchView.view
	local time = matchView.time

	if strike.endAt <= time then
		self:park()
		self.strike = nil
	else
		local v5 = time - strike.startAt

		if v5 < 0 then
			return
		end

		local airStrike = Waves.airStrike
		local visibleSize, v6 = view:getVisibleSize()
		local cameraX = view.cameraX
		local cameraY = view.cameraY

		if not strike.started then
			strike.started = true
			local bounds = matchView.map.bounds
			local v7 = (bounds.maxY - bounds.minY) * 0.3
			strike.lane = math.clamp(cameraY, bounds.minY + v7, bounds.maxY - v7)

			if Sounds.has("BossBomberPass") then
				Sounds.play("BossBomberPass", 1)
				strike.whooshed = true
			else
				Sounds.play("JetJump", 1.6, 0.5)
			end

			Haptics.play("alarm", 0.6)
		end

		local v7 = strike.x + strike.dir * airStrike.speed * v5
		self:placeBomber(v7, strike.lane, strike.dir)

		if not strike.whooshed and (cameraX - v7) * strike.dir <= 0 then
			strike.whooshed = true
			Sounds.play("Dash", 1.2, 0.55)
		end

		local v8 = v5 - airStrike.fall

		if v8 < 0 then
			return
		end

		if not strike.bannered then
			strike.bannered = true
			matchView.hud:showBanner("AIR STRIKE!", color4, 2.4)
		end

		local bombX2 = strike.x + strike.dir * airStrike.speed * v8
		local bombX = strike.bombX or strike.x
		strike.bombX = bombX2
		local v9 = cameraX - visibleSize / 2 - 60
		local v10 = cameraX + visibleSize / 2 + 60
		local v11 = cameraY - v6 / 2 - 30
		local v12 = cameraY + v6 / 2 + 30
		local v13 = 14
		local v14 = nil

		while v13 > 0 do
			local v15 = strike.x + strike.dir * strike.column * 92

			if (v15 - bombX2) * strike.dir > 0 then
				break
			end

			strike.column += 1

			if not (v9 <= v15 and v15 <= v10 and strike.booms < self.maxBooms) then
				continue
			end

			v13 -= self:column(v15, strike.column, v11, v12, v13)
			v14 = v15
		end

		if v13 > 0 then
			self:targets(bombX, bombX2, v14, v13)
		end

		local v15 = cameraX + strike.dir * (visibleSize / 2 - 92)

		if not strike.finaled and strike.booms > 0 and (bombX2 - v15) * strike.dir >= 0 then
			strike.finaled = true
			local fx = matchView.pixel and matchView.pixel.fx

			for i = 1, 3 do
				local v16 = v11 + (v12 - v11) * (i - 0.5) / 3 + (math.random() * 2 - 1) * 40

				if fx and fx:play("fx_boom_slug_l", bombX2, v16, {
					delay = (i - 1) * 0.05
				}) then
					continue
				end

				matchView.effects:burst(bombX2, v16, 54, color2)
			end

			matchView:shake(14)
			Haptics.play("boom", 1)
			Sounds.play("Explosion", 1.6, 0.6)
		end
	end
end

function AirStrikeViews:placeBomber(p: number, p2: number, p3: number)
	local matchView = self.matchView
	local view = matchView.view
	local pixelUnit = view.pixelUnit or 2.2222
	local pixelStep = view.pixelStep or view.scale * pixelUnit
	local bomber = self.bomber or {}
	self.bomber = bomber
	local fx = matchView.pixel and matchView.pixel.fx
	local sprites = fx and fx.sprites
	local fxBossBomber = sprites and sprites:get("fx_boss_bomber")

	if fxBossBomber then
		if bomber.sprite ~= fxBossBomber or bomber.step ~= pixelStep or bomber.dir ~= p3 then
			self:buildSprite(bomber, sprites, fxBossBomber, pixelStep, p3)
		end

		if #fxBossBomber.frames > 1 then
			sprites:apply(bomber.slot, fxBossBomber, math.floor(matchView.time * 12) + 1, p3 < 0, pixelStep)
		end
	elseif bomber.slot ~= nil or bomber.step ~= pixelStep or bomber.dir ~= p3 then
		bomber.sprite = nil
		self:buildPlane(bomber, pixelStep, p3, 2)
	end

	local worldToScreen = view:worldToScreen(
		math.round(p / pixelUnit) * pixelUnit,
		math.round(p2 / pixelUnit) * pixelUnit
	)
	bomber.root.Position = UDim2.fromOffset(math.round(worldToScreen.X), (math.round(worldToScreen.Y)))
end

function AirStrikeViews:park()
	local bomber = self.bomber

	if bomber and bomber.root then
		bomber.root.Position = UDim2.fromOffset(-10000, -10000)
	end
end

function AirStrikeViews:destroy()
	if self.bomber and self.bomber.root then
		self.bomber.root:Destroy()
	end

	for _, support in self.supports do
		if support.plane.root then
			support.plane.root:Destroy()
		end
	end

	for _, supportPlane in self.supportPlanes do
		if supportPlane.root then
			supportPlane.root:Destroy()
		end
	end

	self.bomber = nil
end

return AirStrikeViews