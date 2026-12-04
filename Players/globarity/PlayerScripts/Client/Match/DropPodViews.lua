local Fx = require(script.Parent.Parent.Fx)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)

local v = { Color3.fromRGB(176, 140, 92), Color3.fromRGB(140, 106, 66), Color3.fromRGB(208, 176, 122) }

local color = Color3.fromRGB(235, 64, 52)
local color2 = Color3.fromRGB(122, 84, 52)
local color3 = Color3.fromRGB(46, 30, 20)
local color4 = Color3.fromRGB(176, 238, 96)
local color5 = Color3.fromRGB(156, 222, 92)
local color6 = Color3.fromRGB(104, 168, 70)
local color7 = Color3.fromRGB(172, 142, 106)
local v2 = { Color3.fromRGB(150, 120, 88), Color3.fromRGB(116, 92, 66), Color3.fromRGB(190, 164, 126) }
local v3 = { Color3.fromRGB(122, 84, 52), Color3.fromRGB(152, 110, 72), Color3.fromRGB(90, 62, 40) }
local v4 = { Color3.fromRGB(214, 170, 96), Color3.fromRGB(176, 128, 70), Color3.fromRGB(240, 204, 134) }
local color8 = Color3.fromRGB(255, 190, 80)

local DropPodViews = {}
DropPodViews.__index = DropPodViews

function DropPodViews.new(matchView)
	local object = setmetatable({}, DropPodViews)
	object.matchView = matchView
	object.view = matchView.view
	object.list = {}
	object.splits = {}
	object.collapses = {}
	object.splitHandled = {}
	return object
end

local function zoneIdOf(id: number) -- 2 equivalent calls inferred from this helper
	return `pod{id}`
end

function DropPodViews:art(p: string)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx
	return if fx and fx.sprites:get(p) then fx else nil
end

local v5 = {
	SandUrn = { kind = "ScrapPod", art = "zombie_SandUrn" }
}
function DropPodViews:podKind(value)
	if typeof(value) ~= "string" then
		return "SporePod"
	end

	local v6 = v5[value]
	return if v6 and not self:art(v6.art) then v6.kind else value
end

local v6 = {
	ScrapPod = {
		{ "fx_sporepod_", "fx_scrappod_" },
		{ "zombie_SporePod_", "zombie_ScrapPod_" }
	},
	SandUrn = {
		{ "fx_sporepod_", "fx_sandurn_" },
		{ "zombie_SporePod_", "zombie_SandUrn_" }
	}
}

local v7 = {
	ScrapPod = { fx_sporepod_spore = "fx_scrappod_smoke" },
	SandUrn = { fx_sporepod_spore = "fx_sandurn_dust" }
}

local v8 = { ScrapPod = "fx_scrappod_lid", SandUrn = "fx_sandurn_lid" }

local v9 = { ScrapPod = 0.88 }
local function podPitch(p) -- 5 equivalent calls inferred from this helper
	return p and v9[p.kind] or 1
end

function DropPodViews:podName(p, value: string)
	local v10 = p and v7[p.kind]
	local selected = v10 and v10[value]

	if selected and self:art(selected) then
		return selected
	end

	local v11 = p and v6[p.kind]

	if not v11 then
		return value
	end

	for _, v12 in v11 do
		local v13 = v12[1]
		local v14 = v12[2]

		if string.sub(value, 1, #v13) == v13 then
			local v15 = v14 .. string.sub(value, #v13 + 1)

			if self:art(v15) then
				return v15
			end

			break
		end
	end

	return value
end

local function buildPod(effects)
	local pod = Create("Frame", {
		Name = "SporePodFall",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(46, 58),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		ZIndex = 60,
		Parent = effects
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		Create("UIStroke", { Color = color3, Thickness = 3 })
	})

	for k, v10 in { -0.22, 0, 0.22 } do
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + v10, 0.5),
			Size = UDim2.new(0, 4, k == 2 and 0.62 or 0.42, 0),
			BackgroundColor3 = color4,
			BorderSizePixel = 0,
			ZIndex = 61,
			Parent = pod
		}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	end

	return pod
end

function DropPodViews:warn(data, p: number)
	if typeof(data.id) ~= "number" or typeof(data.x) ~= "number" or typeof(data.y) ~= "number" then
		return
	end

	if self.list[data.id] then
		return
	end

	local matchView = self.matchView
	local layers = self.view.layers
	local delay = math.max(0.05, tonumber(data.land) or 1.8)
	local r = tonumber(data.r) or 70
	self.sideFlip = not self.sideFlip
	local v10 = self.sideFlip and 1 or -1
	local v11 = math.rad(30 + math.random() * 10)
	local v12 = {
		x = data.x,
		y = data.y,
		startAt = p,
		landAt = p + delay,
		landed = false,
		trailAt = p,
		zoneId = zoneIdOf(data.id), -- inferred equivalent call
		fromX = v10 * 460 * math.tan(v11),
		tilt = v10 * math.deg(v11),
		kind = self:podKind(data.kind)
	}

	matchView.hazards:onZone({
		id = v12.zoneId,
		x = data.x,
		y = data.y,
		radius = r,
		delay = delay,
		color = color,
		look = "pod",
		enemy = true
	})

	local podName = self:podName(v12, "fx_sporepod_fall")
	local art = self:art(podName)

	if art then
		v12.fallFx = art:play(podName, data.x + v12.fromX, data.y - 460, {
			loop = true,
			z = 60,
			always = true,
			rotation = v12.tilt
		})
	end

	if not v12.fallFx then
		v12.pod = buildPod(layers.Effects)
	end

	local podName2 = self:podName(v12, "fx_sporepod_shadow")

	if self:art(podName2) then
		v12.shadowArt = podName2
	elseif matchView.pixel then
		v12.shadow = PixelUi.flatGlow(PixelUi.worldUnit(), {
			Position = UDim2.fromScale(data.x, data.y),
			Size = UDim2.fromOffset(19.2, 6.6),
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = 0.85,
			Parent = layers.Marks
		})

		v12.pixelShadow = true
	else
		v12.shadow = Fx.shadow(layers.Marks, data.x, data.y, 19.2, 6.6, {
			round = true,
			alpha = 0.15
		})
	end

	self.list[data.id] = v12
	self:draw(v12, p)
	Sounds.play("PodFall", matchView:volumeAt(data.x, data.y), podPitch(v12)) -- inferred equivalent call
end

local function setShadowAlpha(state, p: number) -- 1 equivalent call inferred from this helper
	if not state.shadow then
		return
	end

	if state.pixelShadow then
		state.shadow.ImageTransparency = p
	else
		state.shadow.BackgroundTransparency = p
	end
end

function DropPodViews:clearFall(state)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx

	if state.fallFx then
		if fx then
			fx:stop(state.fallFx)
		end

		state.fallFx = nil
	end

	if state.shadowFx then
		if fx then
			fx:stop(state.shadowFx)
		end

		state.shadowFx = nil
	end

	state.shadowArt = nil

	if state.shadow then
		state.shadow:Destroy()
		state.shadow = nil
	end

	if state.pod then
		state.pod:Destroy()
		state.pod = nil
	end
end

local function falling(item): boolean -- 1 equivalent call inferred from this helper
	return item.fallFx ~= nil or item.pod ~= nil
end

function DropPodViews:draw(state, p: number)
	local v10 = math.max(0.05, state.landAt - state.startAt)
	local v11 = math.clamp((p - state.startAt) / v10, 0, 1)
	local v12 = state.landed and 0 or 1 - v11 * v11
	local v13 = v12 * 460
	local v14 = state.x + (state.fromX or 0) * v12
	local rotation = state.landed and 0 or state.tilt or 0

	if state.fallFx then
		local fx = self.matchView.pixel.fx
		fx:move(state.fallFx, v14, state.y - v13)
		state.fallFx.holder.Rotation = rotation
		local podName = self:podName(state, "fx_sporepod_spore")

		if not state.landed and state.trailAt <= p and v13 > 30 and fx.sprites:get(podName) then
			state.trailAt = p + 0.07
			local v15 = math.rad(rotation)

			fx:play(podName, v14 + math.sin(v15) * 34 + (math.random() - 0.5) * 8, state.y - v13 - math.cos(v15) * 34, {
				z = 59
			})
		end
	elseif state.pod then
		local v15 = state.y - 29
		state.pod.Position = UDim2.fromScale(v14, v15 - v13)
		state.pod.Rotation = rotation + math.sin(os.clock() * 12) * 10 * (1 - v11)

		if not state.landed and state.trailAt <= p and v13 > 20 then
			state.trailAt = p + 0.05
			local v16 = math.rad(rotation)
			self.matchView.effects:puff(
				v14 + math.sin(v16) * 58 * 0.6 + (math.random() - 0.5) * 14,
				v15 - v13 - math.cos(v16) * 58 * 0.6,
				14 + math.random() * 8,
				color5,
				0.5
			)
		end
	end

	if state.shadowArt then
		local v15 = math.clamp(math.floor(v11 * 4) + 1, 1, 4)

		if v15 ~= state.shadowFrame then
			local fx = self.matchView.pixel.fx

			if state.shadowFx then
				fx:stop(state.shadowFx)
			end

			state.shadowFx = fx:play(state.shadowArt, v14, state.y, {
				first = v15,
				count = 1,
				loop = true,
				layer = "Marks",
				always = true
			})

			state.shadowFrame = v15
		end
	elseif state.shadow then
		local v15 = v11 * 0.7 + 0.3
		state.shadow.Size = UDim2.fromOffset(v15 * 64, v15 * 22)
		setShadowAlpha(state, 1 - (v11 * 0.4 + 0.15)) -- inferred equivalent call
	end

	if not state.landed and state.landAt <= p then
		state.landed = true

		if state.pod then
			state.pod.Rotation = 0
		end

		if state.fallFx then
			state.fallFx.holder.Rotation = 0
			self.matchView.pixel.fx:move(state.fallFx, state.x, state.y)
		end
	end
end

function DropPodViews:podView(p)
	local enemies = self.matchView.enemies
	return p.enemyId and enemies and enemies.views[p.enemyId]
end

function DropPodViews:land(p)
	local item = self.list[p.id]

	if not item then
		return
	end

	local matchView = self.matchView
	matchView.hazards:onZoneEnd({ id = item.zoneId })
	item.landed = true
	item.landedAt = os.clock()
	item.endFall = os.clock() + 0.15
	item.enemyId = p.enemyId
	local x = item.x
	local y = item.y
	local effects = matchView.effects
	local podName = self:podName(item, "fx_sporepod_dust")
	local art = self:art(podName)

	if art then
		art:play(podName, x, y, { z = 4 })
		local podName2 = self:podName(item, "fx_sporepod_mark")

		if art.sprites:get(podName2) then
			art:play(podName2, x, y, { layer = "Marks", life = 6, fade = 1.5 })
		end
	else
		effects:dust(x, y + 6, 120, color7)
		effects:ring(x, y, 70, color7)
		effects:gibs(x, y, v2, 6, 0.9)
	end

	local volumeAt = matchView:volumeAt(x, y)
	Sounds.play("PodLand", volumeAt, podPitch(item)) -- inferred equivalent call

	if volumeAt > 0.3 then
		Haptics.play("boom", 0.35 * volumeAt * volumeAt)
	end
end

function DropPodViews:dressPod(p, p2)
	p.dressed = true
	local figure = p2.figure
	figure.idleAnimate = true
	self.matchView.enemies:showHp(p2, p2.hpShare, false)

	if self.matchView.night and figure.setOverlay and figure.sprites then
		figure:setOverlay("glow", true)

		local formatted = `{figure.names and figure.names.normal or "zombie_SporePod"}_release`
		local v10 = figure.sprites:get(formatted)

		if v10 and figure.bodyNames then
			figure.bodyNames[v10] = formatted
		end
	end
end

function DropPodViews:open(p)
	local item = self.list[p.id]

	if not item then
		return
	end

	local x = item.x
	local y = item.y
	local matchView = self.matchView
	local podView = self:podView(item)

	if podView and podView.figure.playClip and podView.figure:playClip("open", true) then
		item.releaseAt = os.clock() + 0.5
	end

	local v10 = v8[item.kind]
	local v11 = v10 and self:art(v10)

	if v11 then
		v11:debris(x, y - 22, 1, { v10 })
	end

	local podName = self:podName(item, "fx_sporepod_spore")
	local art = self:art(podName)

	if art then
		for i = 1, 4 do
			local v12 = i / 4 * 3.141592653589793 * 2 + math.random() * 0.5
			art:play(podName, x + math.cos(v12) * 22, y - 18 + math.sin(v12) * 10, {
				z = 5,
				delay = (i - 1) * 0.06
			})
		end
	else
		local effects = matchView.effects

		for i = 1, 6 do
			local v12 = i / 6 * 3.141592653589793 * 2 + math.random() * 0.4

			local v13 = x + math.cos(v12) * 22
			local v14 = y - 14 + math.sin(v12) * 12
			local v15 = 20 + math.random() * 10
			local v16 = if i % 2 == 0 then color5 else color6
			effects:puff(v13, v14, v15, v16, 0.8)
		end

		effects:ring(x, y - 10, 46, color5)
	end

	local volumeAt = matchView:volumeAt(x, y)
	Sounds.play("PodOpen", volumeAt, podPitch(item)) -- inferred equivalent call
end

function DropPodViews:finish(p)
	local item = self.list[p.id]

	if not item then
		return
	end

	self.list[p.id] = nil
	local matchView = self.matchView
	matchView.hazards:onZoneEnd({ id = item.zoneId })
	self:clearFall(item)

	if not item.landedAt then
		return
	end

	local x = item.x
	local y = item.y
	local effects = matchView.effects
	local volumeAt = matchView:volumeAt(x, y)
	local podName = self:podName(item, "zombie_SporePod_broken")
	local art = self:art(podName)

	if art then
		art:play(podName, x, y, { layer = "Marks", life = 2.4, fade = 0.8 })
	end

	if p.broken then
		local podName2 = self:podName(item, "fx_sporepod_shard")
		local podName3 = self:podName(item, "fx_sporepod_spore")
		local art2 = self:art(podName2)

		if art2 and art2:debris(x, y - 16, 6, { podName2 }) then
			if art2.sprites:get(podName3) then
				for i = 1, 2 do
					art2:play(podName3, x + (i - 1.5) * 20, y - 16, { z = 5 })
				end
			end
		else
			effects:gibs(x, y - 16, v3, 8, 1)
			effects:puff(x, y - 16, 30, color5, 0.7)
			effects:puff(x + 14, y - 8, 22, color6, 0.6)
			effects:ring(x, y - 10, 44, color5)
		end

		Sounds.play("PodBreak", volumeAt, podPitch(item)) -- inferred equivalent call
	else
		effects:dust(x, y + 4, 60, color7)

		if not art then
			effects:puff(x, y - 10, 18, color6, 0.5)
		end

		Sounds.play("PodCrumble", volumeAt, podPitch(item)) -- inferred equivalent call
	end
end

function DropPodViews:split(data)
	if typeof(data.x) ~= "number" or typeof(data.y) ~= "number" then
		return
	end

	local matchView = self.matchView
	local x = data.x
	local y = data.y

	if typeof(data.id) == "number" and self.splitHandled[data.id] then
		self.splitHandled[data.id] = nil
		return
	end

	local art = self:art("fx_splitter_burst")

	if art then
		art:play("fx_splitter_burst", x, y - 18, { z = 4 })
		art:debris(x, y - 18, 7, { "fx_splitter_shard", "fx_splitter_shard2" })

		if art.sprites:get("fx_splitter_spark") then
			for i = 1, 3 do
				local v10 = i / 3 * 3.141592653589793 * 2 + math.random() * 0.6
				art:play("fx_splitter_spark", x + math.cos(v10) * 14, y - 18 + math.sin(v10) * 10, {
					z = 5
				})
			end
		end
	else
		local effects = matchView.effects
		effects:gibs(x, y - 18, v4, 7, 1)
		effects:dust(x, y + 4, 70, color7)
		local v10 = math.random() * 3.141592653589793 * 2

		effects:sparks(x, y - 18, v10 + 2.0943951023931953, color8, 3)
		effects:sparks(x, y - 18, v10 + 4.1887902047863905, color8, 3)
		effects:sparks(x, y - 18, v10 + 6.283185307179586, color8, 3)
	end

	Sounds.play("SplitterShatter", matchView:volumeAt(x, y))
end

function DropPodViews:splitterDeath(data): boolean
	local split = data.def and data.def.split
	local enemies = self.matchView.enemies

	if not (split and enemies) then
		return false
	end

	local figure = data.figure
	local time = enemies.time
	local facing = data.facing or figure.facing or 1
	local v10

	if figure.names then
		v10 = `{figure.names.normal}_die`
	end

	local v11 = v10 and figure.sprites and figure.sprites:get(v10)
	local v12

	if v11 and typeof(v11.snap) == "number" then
		local v13 = typeof(v11.fps) ~= "number" and 10 or v11.fps
		v12 = math.clamp((v11.snap - 1) / v13, 0, 0.15)
	else
		v12 = 0
	end

	local riders = {}

	for i = 1, 3 do
		local formatted = `rider{i}`
		local v13 = nil
		local v14 = nil

		if figure.spritePoint then
			if v11 then
				v13, v14 = figure:spritePoint(formatted, v10, facing)
			end

			if not v13 then
				v13, v14 = figure:spritePoint(formatted, nil, facing)
			end
		end

		local head = v13 ~= nil

		if not v13 then
			local v15

			if figure.heightAt then
				v15 = figure:heightAt(0.72)
			else
				v15 = data.radius * 2.2
			end

			v13 = (-0.3 * facing + (i - 2) * 0.5) * data.radius
			v14 = -v15
		end

		riders[i] = {
			x = data.x + v13,
			lift = math.max(0, -v14),
			head = head
		}
	end

	local ropeX = nil
	local ropeLift = nil

	if figure.spritePoint then
		local spritePoint, v13 = figure:spritePoint("basket", nil, facing)

		if spritePoint then
			ropeX = data.x + spritePoint
			ropeLift = math.max(0, -v13)
		end
	end

	local maxLift = 0

	for _, v13 in riders do
		maxLift = math.max(maxLift, v13.lift)
	end

	local v13 = {
		x = data.x,
		y = data.y,
		into = split.into,
		riders = riders,
		backLift = maxLift,
		ropeX = ropeX,
		ropeLift = ropeLift,
		startAt = time + v12,
		untilAt = time + v12 + 0.4,
		ropeAt = time + v12
	}

	table.insert(self.splits, v13)
	self.splitHandled[data.id] = true

	for _, view in enemies.views do
		if #v13.riders == 0 then
			break
		end

		if
			view.typeId ~= split.into
			or view.leap
			or not view.bornAt
			or not (enemies.snapshotIndex - view.bornAt <= 1)
		then
			continue
		end

		self:leapFrom(v13, view)
	end

	if v11 and figure.playClip and figure:playClip("die", true) then
		local v14 = typeof(v11.fps) ~= "number" and 10 or v11.fps
		table.insert(self.collapses, {
			figure = figure,
			typeId = data.typeId,
			x = data.x,
			y = data.y,
			endAt = time + #v11.frames / v14 + 0.45
		})

		return true
	end

	return false
end

function DropPodViews:leapFrom(data, state): boolean
	local v10 = state.x - data.x
	local v11 = state.y - data.y

	if v10 * v10 + v11 * v11 > 6400 then
		return false
	end

	local v12 = 1e999
	local v13 = nil

	for k, rider in data.riders do
		local v14 = math.abs(rider.x - state.x)

		if not (v14 < v12) then
			continue
		end

		v13 = k
		v12 = v14
	end

	if not v13 then
		return false
	end

	local v14 = table.remove(data.riders, v13)
	local lift = v14.lift

	if v14.head then
		local figure = state.figure
		local v15

		if figure.heightAt then
			v15 = figure:heightAt(0.75)
		else
			v15 = state.radius * 1.4
		end

		lift -= v15
	end

	state.leap = {
		fromX = v14.x,
		fromY = data.y + 1,
		height = math.max(0, lift),
		startAt = data.startAt,
		time = 0.32
	}

	if self.matchView.enemies.time < data.startAt then
		state.hideUntil = data.startAt
	end

	return true
end

function DropPodViews:claimChild(p)
	local splits = self.splits

	if #splits == 0 then
		return
	end

	local time = self.matchView.enemies.time

	for _, split in splits do
		if split.into == p.typeId and time <= split.untilAt and #split.riders > 0 and self:leapFrom(split, p) then
			break
		end
	end
end

function DropPodViews:ropeSnap(data)
	local matchView = self.matchView
	local ropeX = data.ropeX or data.x
	local v10 = data.y - (data.ropeLift or not (data.backLift > 0) and 40 or data.backLift)
	local art = self:art("fx_splitter_rope")

	if art then
		if art.sprites:get("fx_splitter_snap") then
			art:play("fx_splitter_snap", ropeX, v10, { z = 5 })
		end

		local v11 = { "fx_splitter_rope" }

		if art.sprites:get("fx_splitter_rope2") then
			table.insert(v11, "fx_splitter_rope2")
		end

		art:debris(ropeX, v10, 4, v11)
	else
		matchView.effects:gibs(ropeX, v10, v, 4, 0.7)
	end

	matchView.effects:dust(ropeX, data.y + 4, 56, color7)
	Sounds.play("SplitterShatter", matchView:volumeAt(ropeX, data.y))
end

function DropPodViews:updateSplits()
	local time = self.matchView.enemies.time
	local splits = self.splits

	for i = #splits, 1, -1 do
		local split = splits[i]

		if split.ropeAt and split.ropeAt <= time then
			split.ropeAt = nil
			self:ropeSnap(split)
		end

		if not (split.untilAt < time) or split.ropeAt then
			continue
		end

		splits[i] = splits[#splits]
		splits[#splits] = nil
	end

	local collapses = self.collapses

	for i = #collapses, 1, -1 do
		local collaps = collapses[i]
		local figure = collaps.figure

		if collaps.endAt <= time then
			self.matchView.effects:dust(collaps.x, collaps.y + 2, 60, color7)
			self:releaseCollapse(collaps)
			collapses[i] = collapses[#collapses]
			collapses[#collapses] = nil
		else
			figure:setPosition(collaps.x, collaps.y)
		end
	end
end

function DropPodViews:releaseCollapse(p)
	local figure = p.figure

	if figure.stopClip then
		figure:stopClip()
	end

	local enemies = self.matchView.enemies

	if enemies and enemies.getPool then
		enemies:getPool(p.typeId):release(figure)
	else
		figure:destroy()
	end
end

function DropPodViews:restore(items)
	if typeof(items) ~= "table" then
		return
	end

	for _, item in items do
		if not (typeof(item) == "table" and typeof(item.id) == "number" and typeof(item.x) == "number") then
			continue
		end

		if typeof(item.y) ~= "number" then
			continue
		end

		self.list[item.id] = {
			x = item.x,
			y = item.y,
			startAt = 0,
			landAt = 0,
			landed = true,
			landedAt = os.clock(),
			zoneId = zoneIdOf(item.id), -- inferred equivalent call
			enemyId = item.enemyId,
			kind = self:podKind(item.kind),
			release = item.open == true
		}
	end
end

function DropPodViews:update(p: number)
	local now = os.clock()

	if #self.splits > 0 or #self.collapses > 0 then
		self:updateSplits()
	end

	for _, item in self.list do
		if falling(item) then -- inferred equivalent call
			if item.endFall and item.endFall <= now then
				self:clearFall(item)
			elseif item.landed and not item.landedAt and p - item.landAt > 1.5 then
				self:clearFall(item)
				self.matchView.hazards:onZoneEnd({ id = item.zoneId })
			else
				self:draw(item, p)
			end
		end

		local v10 = item.enemyId and self:podView(item)

		if not v10 then
			continue
		end

		if not item.dressed then
			self:dressPod(item, v10)
		end

		if not (item.releaseAt and item.releaseAt <= now or item.release) then
			continue
		end

		item.releaseAt = nil
		item.release = nil
		local figure = v10.figure

		if figure.stopClip then
			figure:stopClip()
		end

		if figure.setAction and figure:hasAction("release") then
			figure:setAction("release")
		end
	end
end

function DropPodViews:destroy()
	for k, item in self.list do
		self:clearFall(item)
		self.list[k] = nil
	end

	for _, collaps in self.collapses do
		collaps.figure:destroy()
	end

	table.clear(self.collapses)
	table.clear(self.splits)
end

return DropPodViews