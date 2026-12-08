local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ultimates = require(ReplicatedStorage.Shared.Defs.Ultimates)

local Shapes = require(script.Parent.Parent.Shapes)
local Sounds = require(script.Parent.Parent.Sounds)
local Haptics = require(script.Parent.Parent.Haptics)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Figure = require(script.Parent.Parent.Pixel.Figure)
local Pool = require(script.Parent.Parent.Util.Pool)
local UltArt = require(script.Parent.UltArt)
local OtherFx = require(script.Parent.OtherFx)

local UltViews = {}
UltViews.__index = UltViews

UltViews.handlers = {
	Ult = "onUlt",
	UltMove = "onMove",
	UltBolt = "onBolt",
	UltMech = "onMech",
	UltMissiles = "onMissiles",
	UltStage = "onStage",
	UltEnd = "onEnd"
}

local color = Color3.fromRGB(30, 26, 40)
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.new(0, 0, 0)
local color4 = Color3.fromRGB(255, 150, 60)
local color5 = Color3.fromRGB(255, 210, 70)
local color6 = Color3.fromRGB(255, 236, 90)
local color7 = Color3.fromRGB(110, 255, 140)
local color8 = Color3.fromRGB(170, 230, 255)
local color9 = Color3.fromRGB(170, 90, 255)
local color10 = Color3.fromRGB(150, 210, 60)
local color11 = Color3.fromRGB(60, 150, 200)
local color12 = Color3.fromRGB(90, 70, 140)
local color13 = Color3.fromRGB(120, 150, 190)
local color14 = Color3.fromRGB(80, 86, 100)
local color15 = Color3.fromRGB(255, 70, 60)
local color16 = Color3.fromRGB(255, 70, 80)

local v = {
	SatelliteStrike = {
		color = Color3.fromRGB(255, 220, 120),
		alpha = 0.1,
		spans = {
			{ 0.8, 3.5 }
		}
	},
	Thunderhead = {
		color = Color3.fromRGB(40, 50, 70),
		alpha = 0.2,
		spans = {
			{ 0, 1 }
		}
	},
	Miracle = {
		color = Color3.fromRGB(255, 230, 170),
		alpha = 0.12,
		spans = {
			{ 0, 1.5 }
		}
	},
	BlastBarrage = {
		color = Color3.fromRGB(255, 140, 60),
		alpha = 0.08,
		spans = {
			{ 0, 3 }
		}
	},
	Whiteout = {
		color = Color3.fromRGB(170, 220, 255),
		alpha = 0.15,
		spans = {
			{ 0, 1 }
		}
	},
	PlagueFog = {
		color = Color3.fromRGB(90, 170, 80),
		alpha = 0.15,
		spans = {
			{ 0, 1 }
		}
	},
	SkyStomp = {
		color = Color3.fromRGB(20, 20, 30),
		alpha = 0.1,
		spans = {
			{ 0, 0.7 }
		}
	},
	IronBulwark = {
		color = color3,
		alpha = 0.1,
		spans = {
			{ 0, 1 }
		},
		edge = Color3.fromRGB(255, 140, 50),
		edgeAlpha = 0.15
	},
	TitanSquad = {
		color = color3,
		alpha = 0.2,
		spans = {
			{ 0, 1 }
		},
		top = Color3.fromRGB(255, 50, 40),
		pulse = true
	},
	ReapersSweep = {
		color = Color3.fromRGB(40, 15, 55),
		alpha = 0.4,
		spans = {
			{ 0, 2 }
		},
		edge = color3,
		edgeAlpha = 0.45
	},
	Issen = {
		color = Color3.fromRGB(20, 25, 60),
		alpha = 0.22,
		spans = {
			{ 0, 2.7 }
		},
		edge = color3,
		edgeAlpha = 0.4,
		grey = 0.25
	},
	BotRain = {
		color = color3,
		alpha = 0.35,
		spans = {
			{ 0, 1 },
			{ 1, 3.4, 0.15 },
			{ 3.4, 3.9 }
		},
		top = Color3.fromRGB(255, 60, 40),
		stripes = true
	},
	WinterSweep = {
		color = Color3.fromRGB(200, 235, 255),
		alpha = 0.18,
		spans = {
			{ 0.5, 2.2 },
			{ 2.2, 2.6, 0.26 }
		}
	}
}

local function sound(p: string, p2: number?, p3: number?) -- 42 equivalent calls inferred from this helper
	if Sounds.has(p) then
		Sounds.play(p, p2, p3)
	end
end

function UltViews:ultSound(p, p2: string, p3: number, p4: number): boolean
	if not Sounds.has(p2) then
		return false
	end

	local v2 = p.mine and 1 or 0.7
	local v3 = p3 - p4
	local v4 = p.T(0)
	local v5 = math.max(0, v4 - v3)
	self:later(p, math.max(v3, v4), function()
		Sounds.play(p2, v2, nil, v5)
	end)
	return true
end

local function boomCap() -- 1 equivalent call inferred from this helper
	return LowEnd.pick(24, 12, 8)
end

local function frame(parent, data)
	local frame2 = Instance.new("Frame")
	frame2.BorderSizePixel = 0
	frame2.AnchorPoint = data.anchor or Vector2.new(0.5, 0.5)
	frame2.Position = UDim2.fromScale(data.x or 0, data.y or 0)
	frame2.Size = UDim2.fromOffset(data.w or 0, data.h or 0)
	frame2.BackgroundColor3 = data.color or color2
	frame2.BackgroundTransparency = data.transparency or 0
	frame2.ZIndex = data.z or 1
	frame2.Rotation = data.rotation or 0

	if data.round then
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(1, 0)
		uiCorner.Parent = frame2
	end

	if data.stroke then
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = data.strokeColor or color
		uiStroke.Thickness = data.stroke
		uiStroke.Transparency = data.strokeTransparency or 0
		local lineJoinMode

		if data.round then
			lineJoinMode = Enum.LineJoinMode.Round
		else
			lineJoinMode = Enum.LineJoinMode.Miter
		end

		uiStroke.LineJoinMode = lineJoinMode
		uiStroke.Parent = frame2
	end

	frame2.Parent = parent
	return frame2
end

local function points(list)
	local result = {}

	if typeof(list) ~= "table" then
		return result
	end

	for i = 1, #list - 1, 2 do
		table.insert(result, { list[i], list[i + 1] })
	end

	return result
end

local function edgeStrip(parent, p: string, zIndex: number)
	local frame2 = Instance.new("Frame")
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = color3
	frame2.BackgroundTransparency = 1
	frame2.ZIndex = zIndex
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })

	if p == "top" then
		frame2.Size = UDim2.fromScale(1, 0.22)
		uiGradient.Rotation = 90
	elseif p == "bottom" then
		frame2.Size = UDim2.fromScale(1, 0.22)
		frame2.Position = UDim2.fromScale(0, 0.78)
		uiGradient.Rotation = -90
	elseif p == "left" then
		frame2.Size = UDim2.fromScale(0.16, 1)
	else
		frame2.Size = UDim2.fromScale(0.16, 1)
		frame2.Position = UDim2.fromScale(0.84, 0)
		uiGradient.Rotation = 180
	end

	uiGradient.Parent = frame2
	frame2.Parent = parent
	return frame2
end

function UltViews.new(matchView)
	local self = setmetatable({}, UltViews)
	self.matchView = matchView
	self.clock = 0
	self.timers = {}
	self.runs = {}
	self.booms = {}
	self.filters = {}
	self.flashAt = -1e999
	self.zoneId = 0
	self.lingers = {}
	return self
end

function UltViews:layer(p: string)
	return self.matchView.view.layers[p]
end

function UltViews:later(run, p: number, fn)
	table.insert(self.timers, {
		at = run.startClock + math.max(0, p),
		fn = fn,
		run = run
	})
end

function UltViews.track(_, p, p2)
	table.insert(p.objects, p2)
	return p2
end

function UltViews:step(p, callback)
	table.insert(p.steps, callback)
end

function UltViews:posOf(p: number)
	local matchView = self.matchView

	if p == matchView.slot and matchView.localPlayer then
		return matchView.localPlayer.x, matchView.localPlayer.y
	end

	local view = matchView.players:getView(p)

	if view then
		return view.x, view.y
	end

	return nil, nil
end

function UltViews:fx()
	local pixel = self.matchView.pixel
	return pixel and pixel.fx
end

function UltViews.linger(p, fn, stop)
	table.insert(p.lingers, { fn = fn, stop = stop })
end

function UltViews:facingOf(p: number): number
	local view = self.matchView.players:getView(p)
	local character = view and view.character

	if character and character.facing and character.facing < 0 then
		return -1
	end

	return 1
end

function UltViews:artPhases(state, p: string, callback, items, data): boolean
	local v2 = self:fx()

	if not (v2 and v2.sprites:get(p)) then
		return false
	end

	local unit = v2.sprites.unit
	local v3 = (data.dy or 0) * unit
	local v4 = nil
	state.fxLoops = state.fxLoops or {}
	local function place() -- 2 equivalent calls inferred from this helper
		local v5, v6 = callback()

		if v5 then
			return v5, v6 + v3 + (not data.bob and 0 or math.round((math.sin(self.clock * 4))) * unit)
		end

		return nil, nil
	end

	for _, item in items do
		self:later(state, item.at, function()
			if v4 then
				v2:stop(v4)
				v4 = nil
			end

			local v5, v6 = place() -- inferred equivalent call

			if not v5 then
				return
			end

			local name = item.name or p
			local v7 = v2:play(name, v5, v6, {
				first = item.first,
				count = item.count,
				fps = item.fps,
				loop = item.loop,
				layer = data.layer,
				z = data.z,
				see = data.see,
				flipped = data.flip ~= nil and data.flip(),
				scale = data.scale,
				always = true
			})

			if v7 and item.loop then
				v4 = UltArt.track(state, v7)
			end
		end)
	end

	self:step(state, function()
		if not v4 then
			return state.ended
		end

		local v5, v6 = place() -- inferred equivalent call

		if v5 then
			v2:move(v4, v5, v6)
		end

		if data.flip then
			v4.flipped = data.flip()
		end

		return state.ended
	end)

	return true
end

function UltViews:has(p: string): boolean
	local v2 = self:fx()
	return v2 ~= nil and v2.sprites:get(p) ~= nil
end

function UltViews:boom(p: number, p2: number, radius: number, look: string?, color17: Color3?, sound2: string?)
	local matchView = self.matchView
	local booms = self.booms

	while #booms > 0 and self.clock - booms[1] > 0.5 do
		table.remove(booms, 1)
	end

	if #booms >= boomCap() then -- inferred equivalent call
		matchView.effects:ring(p, p2, radius, color17 or color4)
		return
	end

	table.insert(booms, self.clock)
	self.zoneId += 1
	local id = "ult" .. self.zoneId
	local hazards = matchView.hazards
	hazards:onZone({
		id = id,
		x = p,
		y = p2,
		radius = radius,
		delay = 0,
		quick = true,
		look = look,
		color = color17 or color4,
		sound = sound2
	})

	hazards:onZoneEnd({ id = id, triggered = true })
end

function UltViews:impact(p, p2: number)
	if p.mine then
		self.matchView:shake(p2)
		Haptics.play("boom", 0.7)
	end
end

function UltViews:flash(p, p2: number)
	if not p.mine and OtherFx.off() or self.clock - self.flashAt < 0.34 then
		return
	end

	self.flashAt = self.clock
	self.flashAlpha = p2 * (p.mine and 1 or 0.5)
	self.flashFrom = self.clock
end

function UltViews:addFilter(data, p: string)
	local v2 = v[p]

	if not v2 or not data.mine and OtherFx.off() then
		return
	end

	local v3 = data.mine and 1 or 0.5

	for _, span in v2.spans do
		table.insert(self.filters, {
			color = v2.color,
			alpha = (span[3] or v2.alpha) * v3,
			from = data.startClock + data.T(span[1]),
			to = data.startClock + data.T(span[2]),
			edge = v2.edge,
			edgeAlpha = (v2.edgeAlpha or 0) * v3,
			top = v2.top,
			pulse = v2.pulse,
			stripes = v2.stripes,
			grey = (v2.grey or 0) * v3
		})
	end
end

function UltViews:cover()
	if self.coverRoot and self.coverRoot.Parent then
		return self.coverRoot
	end

	local coverRoot = frame(self:layer("Effects"), { w = 0, h = 0, transparency = 1, z = 5000 })
	coverRoot.ClipsDescendants = false
	self.coverRoot = coverRoot
	self.coverBase = frame(coverRoot, { anchor = Vector2.zero, transparency = 1, z = 5000 })
	self.coverBase.Size = UDim2.fromScale(1, 1)
	self.coverGrey = frame(coverRoot, {
		anchor = Vector2.zero,
		color = Color3.fromRGB(150, 150, 160),
		transparency = 1,
		z = 5001
	})
	self.coverGrey.Size = UDim2.fromScale(1, 1)
	self.coverEdges = {}

	for _, v2 in { "top", "bottom", "left", "right" } do
		table.insert(self.coverEdges, edgeStrip(coverRoot, v2, 5002))
	end

	self.coverTop = frame(coverRoot, { anchor = Vector2.zero, transparency = 1, z = 5003 })
	self.coverTop.Size = UDim2.fromScale(1, 0.06)
	self.coverFlash = frame(coverRoot, {
		anchor = Vector2.zero,
		color = color2,
		transparency = 1,
		z = 5004
	})
	self.coverFlash.Size = UDim2.fromScale(1, 1)
	return coverRoot
end

function UltViews:updateCover()
	local filters = self.filters
	local clock = self.clock
	local v2 = 0
	local v3 = nil

	for i = #filters, 1, -1 do
		local filter = filters[i]

		if filter.to + 0.3 <= clock then
			table.remove(filters, i)
		elseif filter.from <= clock then
			local v4 = math.min(1, (clock - filter.from) / 0.2)

			if filter.to < clock then
				v4 = math.min(v4, 1 - (clock - filter.to) / 0.3)
			end

			local v5 = filter.alpha * v4

			if v2 < v5 then
				v3 = filter
				v2 = v5
			end
		end
	end

	local v4 = self.flashFrom and clock - self.flashFrom < 0.08

	if v3 or v4 then
		local cover = self:cover()
		cover.Visible = true
		local view = self.matchView.view
		local visibleSize, v5 = view:getVisibleSize()
		cover.Position = UDim2.fromScale(view.cameraX - visibleSize * 0.55, view.cameraY - v5 * 0.55)
		cover.Size = UDim2.fromOffset(visibleSize * 1.1, v5 * 1.1)
		cover.AnchorPoint = Vector2.zero
		local v6 = not v3 and 0 or v2 / v3.alpha

		if v3 then
			self.coverBase.BackgroundColor3 = v3.color
			self.coverBase.BackgroundTransparency = 1 - math.min(0.4, v2)
			self.coverGrey.BackgroundTransparency = 1 - (v3.grey or 0) * v6

			for _, coverEdge in self.coverEdges do
				coverEdge.BackgroundColor3 = v3.edge or color3
				coverEdge.BackgroundTransparency = 1 - (not v3.edge and 0 or v3.edgeAlpha * v6)
			end

			local top = v3.top

			if top then
				local v7 = not v3.pulse and 1 or math.sin(clock * 8) * 0.4 + 0.6
				local v8 = v3.stripes and math.floor(clock * 4) % 2 == 0 and 0.6 or 1
				self.coverTop.BackgroundColor3 = top
				self.coverTop.BackgroundTransparency = 1 - 0.45 * v6 * v7 * v8
			else
				self.coverTop.BackgroundTransparency = 1
			end
		else
			self.coverBase.BackgroundTransparency = 1
			self.coverGrey.BackgroundTransparency = 1
			self.coverTop.BackgroundTransparency = 1

			for _, coverEdge in self.coverEdges do
				coverEdge.BackgroundTransparency = 1
			end
		end

		self.coverFlash.BackgroundTransparency = not v4 and 1 or 1 - (self.flashAlpha or 0.5)
	elseif self.coverRoot and self.coverRoot.Visible then
		self.coverRoot.Visible = false
	end
end

function UltViews:finish(state)
	if state.ended then
		return
	end

	state.ended = true
	local v2 = self:fx()

	if v2 and state.fxLoops then
		local fxSerials = state.fxSerials or {}

		for _, fxLoop in state.fxLoops do
			if fxLoop.serial ~= fxSerials[fxLoop] or fxLoop.released then
				continue
			end

			v2:stop(fxLoop)
		end

		table.clear(state.fxLoops)
	end

	for _, object in state.objects do
		if typeof(object) == "Instance" then
			object:Destroy()
		end
	end

	table.clear(state.objects)

	if state.cleanups then
		for _, callback in state.cleanups do
			pcall(callback)
		end

		state.cleanups = nil
	end

	table.clear(state.steps)
	self.runs[state.id] = nil
end

local v2 = {}

function UltViews:onUlt(data)
	local matchView = self.matchView
	local def = Ultimates.byId(data.id) or Ultimates.of(data.class)
	local hud = matchView.hud
	local ultCutIn = hud and hud.ultCutIn
	local mine = data.slot == matchView.slot
	local delay = tonumber(data.delay) or 0
	local fast = data.fast == true

	local v3 = "Squadmate"

	if not mine then
		local view = matchView.players:getView(data.slot)

		if view and view.name then
			v3 = view.name
		end
	end

	local function showCutIn() -- 2 equivalent calls inferred from this helper
		if not ultCutIn then
			return
		end

		if mine then
			ultCutIn:mine(data.class, def and def.name)
		else
			ultCutIn:mate(v3, data.class, def and def.name)
		end
	end

	if mine and hud and hud.ult then
		hud.ult:pressFx(true)

		if delay > 0 and data.stage then
			matchView.ultQueuedUntil = os.clock() + delay
			matchView.ultState = nil
		end
	end

	local v4 = v2[data.id]

	if v4 and typeof(data.run) == "number" and def then
		local run = self.runs[data.run]

		if run then
			self:finish(run)
		end

		local v5 = {
			id = data.run,
			slot = data.slot,
			mine = mine,
			def = def,
			fast = fast,
			objects = {},
			steps = {},
			startClock = self.clock,
			untilClock = self.clock + delay + 30,
			ended = false
		}

		function v5.T(p: number)
			return delay + Ultimates.timeOf(def, p, fast)
		end

		self.runs[v5.id] = v5

		if delay > 0 then
			self:later(v5, delay, showCutIn)
		else
			showCutIn() -- inferred equivalent call
		end

		self:addFilter(v5, data.id)
		local success, result = pcall(v4, self, v5, data)

		if not success then
			warn("[UltViews] " .. tostring(data.id) .. " failed: " .. tostring(result))
		end
	else
		showCutIn() -- inferred equivalent call
	end
end

function UltViews:onEnd(p)
	local run = self.runs[p.run]

	if run then
		self:finish(run)
	end
end

function UltViews.onStage(_, _) end

function UltViews.onMove(p, p2)
	local run = p.runs[p2.run]
	local v3 = points(p2.list)

	if not run or #v3 == 0 then
		return
	end

	if run.moves then
		for k, v4 in v3 do
			local move = run.moves[k]

			if not move then
				continue
			end

			local tx = v4[1]
			local ty = v4[2]
			move.tx = tx
			move.ty = ty
		end
	end

	run.at = v3[1]
end

local color17 = Color3.fromRGB(110, 190, 255)
local color18 = Color3.fromRGB(150, 215, 255)

function UltViews:onBolt(data)
	local run = self.runs[data.run]

	if data.big then
		if run then
			self:thunderFinale(run, data)
		end
	else
		local v3 = points(data.list)

		if #v3 == 0 then
			return
		end

		local effects = self.matchView.effects
		local v4 = v3[1]
		local v5 = v4[1] + 30
		local v6 = v4[2] - 420
		local cloudAt = run and run.cloudAt

		if cloudAt then
			v5 = cloudAt[1] + (math.random() - 0.5) * 120
			v6 = cloudAt[2] + 20
			UltArt.thunderStrike(self, run)
		end

		local v7 = v4[1]
		local v8 = v4[2]

		if not (run and UltArt.thunderBolt(self, run, v5, v6, v7, v8)) then
			effects:arc({
				v5,
				v6,
				v7,
				v8 - 10
			}, nil, color17, 5)
			effects:arc({
				v5,
				v6,
				v7,
				v8 - 10
			}, nil, color2, 2)
			effects:pulse(v7, v8, run and run.def.groundRadius or 50, color17, 0.25)
		end

		effects:sparks(v7, v8 - 10, math.random() * 6.283185307179586, color2, 3)
		effects:sparks(v7, v8 - 10, math.random() * 6.283185307179586, color17, 3)

		for i = 2, #v3 do
			local v9 = v3[i - 1]
			local v10 = v3[i]
			effects:arc({
				v9[1],
				v9[2] - 14,
				v10[1],
				v10[2] - 14
			}, nil, color18, 3)
		end

		if self.clock - (self.boltSoundAt or -1e999) >= 0.3 then
			self.boltSoundAt = self.clock
			sound("TeslaZap", self.matchView:volumeAt(v7, v8) * 0.5, 0.9 + math.random() * 0.3) -- inferred equivalent call
		end

		if run and run.mine and math.random() < 0.3 then
			self.matchView:shake(1.5)
		end
	end
end

local color19 = Color3.fromRGB(170, 190, 220)
function UltViews:thunderFinale(data, data2)
	local effects = self.matchView.effects
	local x = tonumber(data2.x) or 0
	local y = tonumber(data2.y) or 0
	local radius = tonumber(data2.radius) or 350
	local cloudAt = data.cloudAt
	local v3 = y - 420
	local v4

	if cloudAt then
		v4 = cloudAt[1]
		v3 = cloudAt[2] + 20
	else
		v4 = x
	end

	local thunderFinale, v5 = UltArt.thunderFinale(self, data, v4, v3, x, y)

	if not thunderFinale then
		effects:arc({
			v4,
			v3,
			x,
			y - 10
		}, nil, color17, 12)
		effects:arc({
			v4,
			v3,
			x,
			y - 10
		}, nil, color2, 5)
	end

	if not v5 then
		effects:pulse(x, y, radius, color17, 0.4)
		effects:pulse(x, y, radius * 0.7, color2, 0.3)
	end

	effects:dust(x, y, 160, color19)

	for i = 1, LowEnd.pick(10, 6, 3) do
		local v6 = i / 10 * 6.283185307179586
		effects:sparks(x + math.cos(v6) * radius * 0.8, y + math.sin(v6) * radius * 0.45, v6, color17, 2)
	end

	effects:sparks(x, y - 10, math.random() * 6.283185307179586, color2, 6)
	self:flash(data, 0.3)

	if not data.finaleSting then
		sound("Explosion", self.matchView:volumeAt(x, y) * 0.9, 0.8) -- inferred equivalent call
		sound("TeslaZap", self.matchView:volumeAt(x, y) * 0.8, 0.7) -- inferred equivalent call
	end

	if data.mine then
		Haptics.play("boom", 0.9)
	end
end

function UltViews.onMech(data, p)
	local run = data.runs[p.run]
	local list = p.list

	if not run or not run.mechs or typeof(list) ~= "table" then
		return
	end

	local titan = data.matchView.titan

	for k, mech in run.mechs do
		local v3 = (k - 1) * 5

		if not list[v3 + 1] then
			continue
		end

		local item = list[v3 + 1]
		local item2 = list[v3 + 2]
		mech.tx = item
		mech.ty = item2
		local v4 = tonumber(list[v3 + 4]) or 0

		if v4 > 0 then
			mech.aim = list[v3 + 3] or mech.aim
			mech.pendingShots = math.min(4, (mech.pendingShots or 0) + v4)
			mech.shotClock = data.clock
		end

		if (tonumber(list[v3 + 5]) or 0) > 0 and mech.rig and titan then
			titan:stompSquadMech(mech.rig, data.clock, run.def.stompRadius or 110)
		end
	end
end

function UltViews:onMissiles(data)
	local run = self.runs[data.run]

	if not run then
		return
	end

	local effects = self.matchView.effects
	local v3 = math.max(0.1, tonumber(data.time) or 0.6)
	local gap = tonumber(data.gap) or 0
	local radius = tonumber(data.radius) or 60
	local v4 = data.kind == "mortar"
	local x = data.x or 0
	local y = data.y or 0

	local v5 = run.mechs and data.mech and run.mechs[data.mech]
	local rig = v5 and v5.rig
	local titan = self.matchView.titan

	for k, v6 in points(data.spots) do
		local v7 = v3 + gap * (k - 1)
		local v8 = not rig and 0 or (k - 1) * 0.05
		local function fly()
			local v9 = x
			local v10 = y

			if rig and v5.rig then
				v9, v10 = titan:squadLaunch(rig, self.clock)
			end

			effects:throw(
				v9,
				v10,
				v6[1],
				v6[2],
				math.max(0.1, v7 - v8),
				v4 and "grenadeShell" or "missile",
				v4 and 30 or 22
			)
		end

		if v8 > 0 then
			table.insert(self.timers, {
				at = self.clock + v8,
				fn = fly,
				run = run
			})
		else
			local v9, v10

			if rig and v5.rig then
				v9, v10 = titan:squadLaunch(rig, self.clock)
			else
				v10 = y
				v9 = x
			end

			effects:throw(
				v9,
				v10,
				v6[1],
				v6[2],
				math.max(0.1, v7 - v8),
				v4 and "grenadeShell" or "missile",
				v4 and 30 or 22
			)
		end

		table.insert(self.timers, {
			at = self.clock + v7,
			fn = function()
				self:boom(v6[1], v6[2], radius, "grenade", color4, k <= 2 and "Explosion" or "SmallExplosion")

				if k == 1 then
					self:impact(run, v4 and 5 or 4)
				end
			end,
			run = run
		})
	end

	sound(v4 and "GrenadeLauncher" or "RocketLaunch", self.matchView:volumeAt(x, y) * 0.7) -- inferred equivalent call
end

local color20 = Color3.fromRGB(150, 132, 108)
local v3 = {
	Color3.fromRGB(92, 104, 60),
	Color3.fromRGB(70, 74, 82),
	Color3.fromRGB(130, 136, 144),
	Color3.fromRGB(230, 190, 60)
}

function v2.SentryDrop(object, state, data)
	local x = data.x
	local y = data.y
	local v4 = state.T(state.def.windup)
	local v5 = state.T(data.life or 15)
	local effects = object.matchView.effects
	local size = data.size or 88
	state.sentrySpot = { x, y }
	object:ultSound(state, "UltSentry", v4, 0.67)
	local v6 = state.mine and 0 or 0.3

	local v7 = object:has("fx_ult_sentry_head") and UltArt.sentry(object, state, x, y, v4, v5, v6)

	if not v7 then
		effects:throw(x + 30, y - 420, x, y, v4, "turret", 70)
	end

	object:later(state, v4, function()
		object:boom(x, y, state.def.landRadius or 240, "slam", color13)
		object:impact(state, 5)

		effects:dust(x, y, 150, color20)
		effects:pulse(x, y, 120, color20, 0.35)

		if object:has("fx_ult_stomp_rock_m") then
			UltArt.stompRocks(object, state, x, y, v6)
		end

		if state.mine then
			Haptics.play("boom", 0.8)
		end

		if v7 then
			return
		end

		local layer = object:layer("Players")
		frame(object:track(state, frame(layer, {
			x = x,
			y = y,
			w = size * 0.8,
			h = size * 0.62,
			anchor = Vector2.new(0.5, 1),
			color = color14,
			stroke = 3,
			z = Shapes.depth(y)
		})), {
			x = 0.5,
			y = 0.3,
			w = size * 0.4,
			h = 10,
			color = color4
		})
		local v8 = {}

		for i = -1, 1, 2 do
			local parent = frame(layer, {
				x = x + i * 22,
				y = y - 46,
				w = 0,
				h = 0,
				z = Shapes.depth(y) + 1
			})
			object:track(state, parent)
			frame(parent, {
				x = 0,
				y = 0,
				w = 44,
				h = 9,
				anchor = Vector2.new(0, 0.5),
				color = color
			})
			table.insert(v8, parent)
		end

		local v9 = 0
		object:step(state, function(_, p): boolean
			if not (v9 <= p) then
				return false
			end

			v9 = p + 0.1
			local v10 = 202500
			local v11 = nil

			for _, view in object.matchView.enemies.views do
				local v12 = view.x - x
				local v13 = view.y - y
				local v14 = v12 * v12 + v13 * v13

				if not (v14 < v10) then
					continue
				end

				v11 = view
				v10 = v14
			end

			if v11 then
				local rotation = math.deg((math.atan2(v11.y - (y - 46), v11.x - x)))

				for _, v12 in v8 do
					v12.Rotation = rotation
				end
			end

			return false
		end)
	end)
	object:later(state, v5, function()
		object:boom(x, y, state.def.blastRadius or 260, "grenade", color4, "Explosion")
		object:impact(state, 6)

		for i = 1, UltArt.sentryParts(object, x, y, state.mine and 0 or 0.3) and 0 or LowEnd.pick(14, 8, 4) do
			local v8 = i / 14 * 3.141592653589793 * 2 + math.random() * 0.4
			local v9 = 90 + math.random() * 120
			effects:particle({
				x = x,
				y = y - 30,
				vx = math.cos(v8) * v9,
				vy = math.sin(v8) * v9 * 0.6,
				vz = 140 + math.random() * 160,
				gravity = 600,
				w = i % 3 == 0 and 10 or 6,
				h = i % 3 == 0 and 8 or 6,
				color = v3[i % #v3 + 1],
				drag = 1,
				life = 0.8 + math.random() * 0.3
			})
		end

		object:finish(state)
	end)
	state.untilClock = state.startClock + v5 + 0.5
end

function v2.SatelliteStrike(object, state, data)
	local radius = data.radius or 180
	local beamTime = data.beamTime or 1.6
	local starts = data.starts or { 0.8, 1.2, 1.6 }
	local effects = object.matchView.effects
	local layer = object:layer("Effects")
	local has = object:has("fx_ult_sat_beam")
	state.moves = {}

	local ultSound = object:ultSound(state, "UltSatellite", state.T(starts[1] or 0.8), 0.85)
	local maxValue = 0

	for k, v4 in points(data.spots) do
		local v5 = { x = v4[1], y = v4[2], tx = v4[1], ty = v4[2] }
		state.moves[k] = v5
		local v6 = state.T(starts[k] or 0.8)
		maxValue = math.max(maxValue, v6 + beamTime)

		if has then
			UltArt.satReticle(object, state, v5, v6)
			UltArt.satBeam(object, state, v5, v6, beamTime)
			object:later(state, v6, function()
				object:impact(state, 4)

				if not ultSound or k ~= 1 then
					sound("RailShot", object.matchView:volumeAt(v5.x, v5.y) * 0.8, 0.8) -- inferred equivalent call
				end

				object:step(state, function(p, p2): boolean
					if v6 + beamTime <= p2 then
						return true
					end

					local v7 = math.min(1, p * 6)
					v5.x += (v5.tx - v5.x) * v7
					v5.y += (v5.ty - v5.y) * v7
					return false
				end)
			end)
		else
			object:later(state, state.T(0), function()
				effects:pulse(v5.x, v5.y, radius, color5, (math.max(0.2, v6 - state.T(0))))
				effects:arcPiece(v5.x - 160, v5.y - 700, v5.x, v5.y, color5, 2, (math.max(0.2, v6 - state.T(0))))
				effects:arcPiece(v5.x + 160, v5.y - 700, v5.x, v5.y, color5, 2, (math.max(0.2, v6 - state.T(0))))
			end)
			object:later(state, v6, function()
				local track = object:track(state, frame(layer, {
					x = v5.x,
					y = v5.y,
					w = radius * 0.8,
					h = 1400,
					anchor = Vector2.new(0.5, 1),
					color = color5,
					transparency = 0.25,
					z = 30
				}))

				local frame_2 = frame(track, {
					x = 0.5,
					y = 0.5,
					w = 0,
					h = 0,
					color = color2
				})
				frame_2.Size = UDim2.fromScale(0.3, 1)
				object:impact(state, 4)

				if not ultSound or k ~= 1 then
					sound("RailShot", object.matchView:volumeAt(v5.x, v5.y) * 0.8, 0.8) -- inferred equivalent call
				end

				local v7 = 0
				object:step(state, function(p, p2): boolean
					if v6 + beamTime <= p2 then
						track:Destroy()
						return true
					end

					local v8 = math.min(1, p * 6)
					v5.x += (v5.tx - v5.x) * v8
					v5.y += (v5.ty - v5.y) * v8
					track.Position = UDim2.fromScale(v5.x, v5.y)
					local v9 = (p2 - v6) / beamTime
					track.BackgroundTransparency = math.max(0, v9 - 0.75) * 0.6 / 0.25 + 0.25

					if v7 <= p2 then
						v7 = p2 + 0.2
						effects:ring(v5.x, v5.y, radius, color5)
					end

					return false
				end)
			end)
		end
	end

	state.untilClock = state.startClock + maxValue + 0.5
end

function v2.Thunderhead(object, state, data)
	local radius = data.radius or 420
	local v4 = state.T(state.def.windup)
	local v5 = state.T(data.life or 13)

	state.finaleAt = state.T(data.finaleAt or 12.5)
	state.finaleWarn = state.def.finaleWarn or 0.5
	state.finaleFade = state.def.finaleFade or 0.5
	sound("MechPowerUp", 0.7, 1.2) -- inferred equivalent call
	state.finaleSting = object:ultSound(state, "UltThunderhead", state.finaleAt, 0.84)

	if object:has("fx_ult_thunder_cloud") then
		UltArt.thunderhead(object, state, v4, v5)
		object:later(state, v5, function()
			object:finish(state)
		end)
		state.untilClock = state.startClock + v5 + 0.5
	else
		local layer = object:layer("Effects")
		local track = object:track(state, frame(layer, {
			x = data.x,
			y = data.y - 260,
			w = radius * 1.4,
			h = 120,
			round = true,
			color = Color3.fromRGB(46, 52, 70),
			transparency = 1,
			z = 40
		}))

		local track2 = object:track(state, frame(layer, {
			x = data.x,
			y = data.y - 40,
			w = 18,
			h = 10,
			color = color6,
			stroke = 2,
			z = 41
		}))

		state.cloudAt = { data.x, data.y - 240 }
		object:step(state, function(_, p): boolean
			local pos, v6 = object:posOf(state.slot)

			if not pos then
				return false
			end

			local v7 = math.clamp(p / math.max(0.1, v4), 0, 1)
			track2.Position = UDim2.fromScale(pos, v6 - 40 - v7 * 200)
			track2.BackgroundTransparency = math.floor(p * 6) % 2 == 0 and 0 or 0.4
			track.Position = UDim2.fromScale(pos, v6 - 260)
			local cloudAt = state.cloudAt
			local cloudAt2 = state.cloudAt
			local v8 = v6 - 240
			cloudAt[1] = pos
			cloudAt2[2] = v8
			local v9 = math.clamp((v5 - p) / 0.6, 0, 1)
			track.BackgroundTransparency = 1 - math.clamp((p - v4 * 0.5) / 0.4, 0, 1) * 0.55 * v9

			if v5 <= p then
				object:finish(state)
				return true
			end

			return false
		end)

		state.untilClock = state.startClock + v5 + 0.5
	end
end

function v2.Miracle(object, state, data)
	local effects = object.matchView.effects
	local at = state.T(state.def.windup)
	local hotTime = state.def.hotTime or 4
	local at2 = state.T(state.def.windup + hotTime)
	local ultSound = object:ultSound(state, "UltMiracle", at, 0)
	local see = state.mine and 0 or 0.3
	local v4 = typeof(data.healed) ~= "table" and {} or data.healed
	local function medicPos()
		return object:posOf(state.slot)
	end

	local has = object:has("fx_ult_miracle_wings")

	if has then
		object:artPhases(state, "fx_ult_miracle_wings", medicPos, {
			{ at = 0, first = 1, count = 2, fps = 10 },
			{
				at = 0.2,
				first = 3,
				count = 3,
				fps = 8,
				loop = true
			},
			{
				at = at2 - 0.2,
				first = 6,
				count = 2,
				fps = 10
			}
		}, {
			layer = "Aura",
			dy = -10,
			see = see,
			flip = function(): boolean
				return object:facingOf(state.slot) < 0
			end
		})

		object:artPhases(state, "fx_ult_miracle_halo", medicPos, {
			{
				at = 0,
				first = 1,
				count = 2,
				fps = 6,
				loop = true
			},
			{ at = at2, first = 1, count = 1, fps = 30 }
		}, { z = 30, dy = -46, see = see, bob = true })

		object:artPhases(state, "fx_ult_miracle_pillar", medicPos, {
			{ at = at, first = 1, count = 2, fps = 12 },
			{
				at = at + 0.16,
				first = 3,
				count = 3,
				fps = 10,
				loop = true
			},
			{
				at = at2 - 0.6,
				first = 6,
				count = 2,
				fps = 7
			}
		}, { z = 20, dy = 3, see = see })
		local count = 0

		for _, v5 in v4 do
			if v5 == state.slot then
				continue
			end

			local at3 = at + 0.15 + count * 0.12
			count += 1
			local function matePos()
				return object:posOf(v5)
			end

			object:artPhases(state, "fx_ult_miracle_beam", matePos, {
				{ at = at3, first = 1, count = 2, fps = 8 },
				{
					at = at3 + 0.24,
					first = 3,
					count = 3,
					fps = 10,
					loop = true
				},
				{
					at = at3 + 3.6,
					first = 6,
					count = 2,
					fps = 10
				}
			}, { z = 20, dy = 2, see = see })
			object:artPhases(state, "fx_ult_miracle_aura", matePos, {
				{
					at = at3 + 0.25,
					first = 1,
					count = 4,
					fps = 8,
					loop = true
				},
				{ at = at2, first = 4, count = 1, fps = 30 }
			}, { layer = "Aura", see = see })
			object:later(state, at3 + 0.2, function()
				object:mateHearts(state, v5, see)
			end)
		end

		object:later(state, at, function()
			object:heartRain(state, hotTime - 0.7, see)
			object:feathers(state, see)
		end)
	end

	object:later(state, at, function()
		effects:pulse(data.x, data.y, 700, Color3.fromRGB(255, 214, 110), 1.2)
		effects:pulse(data.x, data.y, 640, Color3.fromRGB(255, 240, 182), 1.1)

		if not has then
			for _, v5 in v4 do
				local pos, v6 = object:posOf(v5)

				if pos then
					effects:pulse(pos, v6, 90, color7, 0.4)
				end
			end
		end

		if not ultSound then
			sound("Buff", 0.8, 1.1) -- inferred equivalent call
		end

		sound("Defib", 0.6, 1.2) -- inferred equivalent call

		if state.mine then
			Haptics.play("notify", 0.8)
		end
	end)
	state.untilClock = state.startClock + state.T(data.life or 4.3) + 0.6
end

function UltViews:heartRain(p, p2: number, see: number)
	local v4 = self:fx()

	if not v4 then
		return
	end

	local view = self.matchView.view
	local unit = v4.sprites.unit
	local visibleSize, v5 = view:getVisibleSize()
	local v6 = math.min(
		math.floor(0.0008506944444444444 * (visibleSize / unit) * (v5 / unit) * LowEnd.pick(1, 0.7, 0.4) + 0.5),
		140
	)
	local v7 = self.clock - p.startClock

	for _ = 1, v6 do
		local v8 = v7 + math.random() * p2
		local v9 = 0.9 + math.random() * 0.6
		local v10 = math.random() - 0.5
		local v11 = 0.1 + math.random() * 0.85
		local v12 = math.random() * 6.283185307179586
		self:later(p, v8, function()
			local v13 = v4:play("fx_ult_miracle_heart", 0, 0, {
				loop = true,
				z = 6000,
				see = see,
				always = true
			})

			if not v13 then
				return
			end

			UltArt.track(p, v13)
			local clock = self.clock
			self:step(p, function(): boolean
				local v14 = self.clock - clock
				local visibleSize2, v15 = view:getVisibleSize()
				local v16 = view.cameraX + v10 * visibleSize2
				local v17 = view.cameraY - v15 / 2 + v11 * v15
				local v18 = view.cameraY - v15 / 2 - 10 * unit

				if v9 <= v14 then
					v4:stop(v13)
					v4:play("fx_ult_miracle_twinkle", v16, v17, {
						z = 6000,
						see = see,
						always = true
					})
					return true
				else
					local v19 = v14 / v9
					v4:move(v13, v16 + math.sin(v14 * 4 + v12) * 3 * unit, v18 + (v17 - v18) * v19)
					return false
				end
			end)
		end)
	end
end

function UltViews:mateHearts(p, p2: number, see: number)
	local v4 = self:fx()

	if not v4 then
		return
	end

	local unit = v4.sprites.unit

	for i = 0, 1 do
		local v5 = v4:play("fx_ult_miracle_heart", 0, 0, {
			loop = true,
			z = 40,
			see = see,
			always = true
		})

		if not v5 then
			continue
		end

		UltArt.track(p, v5)
		local clock = self.clock
		self:step(p, function(): boolean
			local v6 = self.clock - clock
			local pos, v7 = self:posOf(p2)

			if v6 >= 0.7 or not pos then
				v4:stop(v5)
				return true
			end

			v4:move(v5, pos + (i * 10 + -10 + math.sin(v6 * 8 + i) * 2) * unit, v7 + (-30 - v6 * 40 - i * 6) * unit)

			return false
		end)
	end
end

function UltViews:feathers(p, see: number)
	local v4 = self:fx()

	if not v4 then
		return
	end

	local unit = v4.sprites.unit
	local pos, v5 = self:posOf(p.slot)

	if not pos then
		return
	end

	local v6 = self.clock - p.startClock

	for _ = 1, LowEnd.pick(10, 7, 4) do
		local v7 = pos + (math.random() - 0.5) * 80 * unit
		local v8 = v5 + (-10 + math.random() * 30) * unit
		local v9 = v5 - 80 * unit
		local v10 = 2.2 + math.random()
		local v11 = math.random() * 6.283185307179586
		self:later(p, v6 + math.random() * 1.6, function()
			local v12 = v4:play("fx_ult_miracle_feather", v7, v9, {
				loop = true,
				z = 35,
				see = see,
				always = true
			})

			if not v12 then
				return
			end

			UltArt.track(p, v12)
			local clock = self.clock
			self:step(p, function(): boolean
				local v13 = self.clock - clock

				if v10 <= v13 then
					v4:stop(v12)
					return true
				end

				v4:move(v12, v7 + math.sin(v13 * 3 + v11) * 6 * unit, v9 + (v8 - v9) * v13 / v10)
				return false
			end)
		end)
	end
end

function v2.BlastBarrage(object, state, data)
	local effects = object.matchView.effects
	local players = object.matchView.players
	local flight = data.flight or 0.3
	local radius = data.radius or 120
	local x = data.x
	local y = data.y
	local times = data.times or {}

	local v4 = -1e999
	local function throwFrom() -- 2 equivalent calls inferred from this helper
		local pos, v5 = object:posOf(state.slot)

		if object.clock - v4 >= 0.14 then
			v4 = object.clock
			players:kick(state.slot, 1.4, 0.14, nil, "throw")
		end

		return pos or x, (v5 or y) - 20
	end

	local has = object:has("fx_ult_barrage_round")

	for k, v5 in points(data.spots) do
		local v6 = state.T(times[k] or 0.5)
		object:later(state, v6 - flight, function()
			local v7, v8 = throwFrom() -- inferred equivalent call

			if has then
				UltArt.bomb(object, state, k, v7, v8, v5[1], v5[2], flight)
			else
				effects:throw(v7, v8, v5[1], v5[2], flight, "grenade", 22)
			end
		end)
		object:later(state, v6, function()
			object:boom(v5[1], v5[2], radius, "grenade", color4, k % 3 == 1 and "Explosion" or nil)

			if k == 1 then
				object:impact(state, 3)
			end
		end)
	end

	local bigTimes = data.bigTimes or {}
	local maxValue = 0

	for k, v5 in points(data.big) do
		local v6 = state.T(bigTimes[k] or 3)
		maxValue = math.max(maxValue, v6)
		local v7

		if has then
			v7 = UltArt.BIG_FLIGHT
		else
			v7 = flight
		end

		object:later(state, v6 - v7, function()
			local v8, v9 = throwFrom() -- inferred equivalent call

			if has then
				UltArt.bomb(object, state, k, v8, v9, v5[1], v5[2], v7, true)
			else
				effects:throw(v8, v9, v5[1], v5[2], flight, "grenade", 40)
			end
		end)
		object:later(state, v6, function()
			object:boom(v5[1], v5[2], data.bigRadius or 180, "grenade", color4, "Explosion")
			object:impact(state, 7)
		end)
	end

	local minValue = 1e999

	for _, time in times do
		minValue = math.min(minValue, state.T(time))
	end

	if minValue == 1e999 or not object:ultSound(state, "UltBarrage", minValue, 0.17) then
		sound("Throw", 0.8, 0.8) -- inferred equivalent call
	end

	state.untilClock = state.startClock + maxValue + 0.8
end

function v2.Whiteout(object, state, data)
	local radius = data.radius or 450
	local v4 = state.T(state.def.windup)
	local v5 = state.T(data.life or 10.4)
	local ultSound = object:ultSound(state, "UltWhiteout", v4, 0.01)
	local effects = object.matchView.effects

	local has = object:has("fx_ult_whiteout_spike")
	local v6

	if has and UltArt.whiteoutBlizzard(object, state, radius, v4, v5) then
		v6 = nil
	else
		v6 = object:track(state, frame(object:layer("Aura"), {
			x = data.x,
			y = data.y,
			w = radius * 2,
			h = radius * 2,
			round = true,
			color = color2,
			transparency = 1,
			stroke = 3,
			strokeColor = color8,
			strokeTransparency = 1,
			z = 2
		}))
	end

	object:later(state, v4, function()
		local pos, v7 = object:posOf(state.slot)
		local v8 = pos or data.x
		local v9 = v7 or data.y
		effects:pulse(v8, v9, radius, color8, 0.35)
		effects:snowBurst(v8, v9 - 10, radius * 0.5, LowEnd.reduced() and 10 or 20)

		if has then
			UltArt.whiteoutSpikes(object, state, v8, v9, radius)
		end

		if not ultSound then
			sound("AbsoluteZero", 0.9) -- inferred equivalent call
		end

		object:impact(state, 4)
	end)
	local v7 = 0
	local v8 = LowEnd.pick(0.06, 0.12, 0.3)
	object:step(state, function(_, p): boolean
		if p < v4 then
			return false
		end

		local pos, v9 = object:posOf(state.slot)

		if not pos then
			return false
		end

		if v6 then
			v6.Position = UDim2.fromScale(pos, v9)
			local v10 = math.clamp((p - v4) / 0.25, 0, 1)
			local v11 = math.clamp((v5 - p) / 0.5, 0, 1)
			v6.BackgroundTransparency = 1 - v10 * 0.18 * v11
			v6.UIStroke.Transparency = 1 - v10 * 0.6 * v11
		end

		if v7 <= p then
			v7 = p + v8
			local v10 = math.random() * 6.283185307179586
			local v11 = math.sqrt((math.random())) * radius
			effects:snowDrift(pos + math.cos(v10) * v11, v9 + math.sin(v10) * v11 * 0.7)
		end

		if v5 <= p then
			object:finish(state)
			return true
		end

		return false
	end)

	state.untilClock = state.startClock + v5 + 0.5
end

function v2.PlagueFog(object, state, data)
	local v4 = math.max(200, data.reach or 1500)
	local spread = data.spread or 1.5
	local v5 = state.T(state.def.windup)
	local v6 = state.T(data.life or 12.3)
	local ultSound = object:ultSound(state, "UltPlagueFog", v5, 0.08)
	local effects = object.matchView.effects
	local v7 = state.mine and 0 or 0.3

	if object:has("fx_ult_plague_fog") then
		object:later(state, v5, function()
			if not ultSound then
				sound("GasPop", 0.9, 0.7) -- inferred equivalent call
			end
		end)
		UltArt.plagueFog(object, state, data, v5, v6, v7)
		state.untilClock = state.startClock + v6 + 0.5
	else
		local track = object:track(state, frame(object:layer("Marks"), {
			x = data.x,
			y = data.y,
			w = 0,
			h = 0,
			round = true,
			color = color10,
			transparency = 1,
			z = 40
		}))

		local v8 = 0
		local v9 = LowEnd.pick(0.1, 0.2, 0.45)
		object:later(state, v5, function()
			if not ultSound then
				sound("GasPop", 0.9, 0.7) -- inferred equivalent call
			end
		end)
		object:step(state, function(_, p): boolean
			if p < v5 then
				return false
			end

			local v10 = math.clamp((p - v5) / spread, 0, 1)
			local v11 = v4 * 2 * v10
			track.Size = UDim2.fromOffset(v11, v11)
			local v12 = math.clamp((v6 - p) / 1, 0, 1)
			track.BackgroundTransparency = 1 - (0.28 - v7 * 0.28) * v12

			if v8 <= p then
				v8 = p + v9
				local v13 = math.random() * 6.283185307179586
				local v14 = v4 * v10 * math.sqrt((math.random()))
				effects:gasPop(data.x + math.cos(v13) * v14, data.y + math.sin(v13) * v14, 50)
			end

			if v6 <= p then
				object:finish(state)
				return true
			end

			return false
		end)

		state.untilClock = state.startClock + v6 + 0.5
	end
end

local color21 = Color3.fromRGB(150, 130, 105)

local v4 = { Color3.fromRGB(255, 244, 170), Color3.fromRGB(255, 214, 70), Color3.fromRGB(255, 168, 40) }
local v5 = {
	count = 5,
	spread = 0.25,
	speed = 40,
	size = 2,
	life = 0.45
}
function v2.SkyStomp(object, state, data)
	local radius = data.radius or 580
	local v6 = state.T(state.def.windup)
	local effects = object.matchView.effects
	local track = object:track(state, frame(object:layer("Marks"), {
		x = data.x,
		y = data.y,
		w = 0,
		h = 0,
		round = true,
		color = color3,
		transparency = 0.6,
		z = 30
	}))
	sound("JetJump", 0.8, 0.9) -- inferred equivalent call
	object:ultSound(state, "UltSkyStomp", v6, 0.14)
	object:later(state, 0, function()
		object.matchView.players:brawlMove(
			state.slot,
			"stomp",
			0,
			object.matchView.time,
			(math.max(0.1, v6 - state.T(0)))
		)
	end)

	local v7 = state.T(0)
	local v8 = math.max(0.1, v6 - v7)
	local v9 = v7 + v8 * 0.15
	local v10 = v7 + v8 * 0.5
	local v11 = v7 + v8 * 0.6875
	local matchView = object.matchView
	local brawlerViews = matchView.brawlerViews
	object:later(state, v7, function()
		local pos, v12 = object:posOf(state.slot)

		if pos then
			effects:dust(pos, v12, 70, color21)
			effects:pulse(pos, v12, 80, color5, 0.3)
		end
	end)

	for i = 1, 4 do
		object:later(state, v9 + (v10 - v9) * (i - 0.5) / 4, function()
			if matchView.dashViews then
				matchView.dashViews:ghost(state.slot)
			end
		end)
	end

	local v12 = v9
	object:step(state, function(_, p): boolean
		if v6 <= p then
			track.Visible = false
			return true
		end

		local pos, v13 = object:posOf(state.slot)

		if not pos then
			return false
		end

		local v14 = 0

		if v9 <= p and p < v10 then
			local v15 = (p - v9) / (v10 - v9)
			v14 = 1 - (1 - v15) * (1 - v15)
		elseif v10 <= p and p < v11 then
			v14 = 1
		elseif v11 <= p then
			local v15 = (p - v11) / math.max(0.01, v6 - v11)
			v14 = 1 - v15 * v15
		end

		local v15 = v11 <= p
		track.Position = UDim2.fromScale(pos, v13)
		track.Size = UDim2.fromOffset((1 - v14) * 130 + 70, (1 - v14) * 52 + 28)
		local backgroundTransparency

		if v15 then
			backgroundTransparency = 0.75 - (1 - v14) * 0.4
		else
			backgroundTransparency = v14 * 0.2 + 0.6
		end

		track.BackgroundTransparency = backgroundTransparency

		if not (brawlerViews and v12 <= p) then
			return false
		end

		if p < v10 then
			v12 = p + LowEnd.pick(0.04, 0.06, 0.1)
			brawlerViews:sparkBurst(pos, v13, -1.5707963267948966, v5, v4)
		elseif p < v11 then
			v12 = p + LowEnd.pick(0.05, 0.08, 0.12)
			local v16 = v13 - 300 - 30
			brawlerViews:glowPulse(pos, v16, 46, color5, 0.12)

			for _ = 1, LowEnd.pick(3, 2, 1) do
				local v17 = math.random() * 3.141592653589793 * 2
				effects:particle({
					x = pos + math.cos(v17) * 18,
					y = v16 + math.sin(v17) * 18,
					vx = math.cos(v17) * 60,
					vy = math.sin(v17) * 60,
					gravity = 0,
					w = 4,
					h = 4,
					color = v4[math.random(#v4)],
					drag = 3,
					life = 0.25
				})
			end
		else
			v12 = p + LowEnd.pick(0.025, 0.04, 0.07)
			effects:particle({
				x = pos + (math.random() - 0.5) * 14,
				y = v13 - v14 * 300 - 50,
				vx = 0,
				vy = -40,
				gravity = 0,
				w = 6,
				h = 10,
				color = v4[math.random(#v4)],
				drag = 2,
				life = 0.22
			})
		end

		return false
	end)

	local function slamAt()
		local at = state.at

		if at then
			return at[1], at[2]
		end

		local pos, v13 = object:posOf(state.slot)
		return pos or data.x, v13 or data.y
	end

	object:later(state, v6, function()
		local at = state.at
		local v13, v14

		if at then
			v13 = at[1]
			v14 = at[2]
		else
			local v15
			v15, v14 = object:posOf(state.slot)
			v13 = v15 or data.x

			if not v14 then
				v14 = data.y
			end
		end

		object:boom(v13, v14, radius, "shockwave", color5, "AbomSmash")
		effects:pulse(v13, v14, radius, color5, 0.4)
		object:flash(state, 0.5)
		object:impact(state, 9)
		local v15 = state.mine and 0 or 0.3

		if object:has("fx_ult_stomp_rock_m") then
			UltArt.stompRocks(object, state, v13, v14, v15)
		end

		if object:has("fx_ult_stomp_crack") then
			UltArt.stompCrack(object, state, v13, v14, v15)
			return
		end

		local layer = object:layer("Marks")

		for i = 1, 8 do
			local v16 = i * 6.283185307179586 / 8 + math.random() * 0.3
			object:track(state, frame(layer, {
				x = v13 + math.cos(v16) * radius * 0.35,
				y = v14 + math.sin(v16) * radius * 0.25,
				w = radius * 0.6,
				h = 6,
				color = Color3.fromRGB(60, 40, 30),
				rotation = math.deg(v16),
				z = 31
			}))
		end
	end)
	state.untilClock = state.startClock + math.max(state.T(data.life or 2), v6 + 2) + 0.1
end

function v2.IronBulwark(object, state, data)
	local color22 = Color3.fromRGB(96, 110, 128)
	local color23 = Color3.fromRGB(150, 166, 186)
	local color24 = Color3.fromRGB(70, 56, 44)

	local def = state.def
	local radius = data.radius or def.radius or 220
	local shape = {
		radius = radius,
		startRadius = data.startRadius or def.startRadius or 30,
		expand = data.expand or def.expand or 0.35
	}

	local wallHalf = data.wallHalf or def.wallHalf or 24
	local segments = data.segments or def.segments or 8
	local turrets = data.turrets or def.turrets or 8
	local flameRange = data.flameRange or def.flameRange or 200
	local flameCone = data.flameCone or def.flameCone or 60
	local start = state.T(def.windup)
	local stop = start + shape.expand
	local endAt = stop + def.duration
	local life = state.T(def.windup) + shape.expand + def.duration + 0.5
	local effects = object.matchView.effects
	local v6 = points(data.walls)[1] or { data.x, data.y }
	local cx = v6[1]
	local cy = v6[2]
	local layer = object:layer("Players")
	local layer2 = object:layer("Marks")
	local v7 = radius + wallHalf
	local v8 = LowEnd.low() and 0.12 or LowEnd.reduced() and 0.07 or 0.045
	local has = object:has("fx_ult_bulwark_mg_long")
	local v9 = {}

	for i = 1, segments do
		local v10 = (i - 1) * 6.283185307179586 / segments
		local ux = math.cos(v10)
		local uy = math.sin(v10)
		local v11 = cx + ux * shape.startRadius
		local v12 = cy + uy * shape.startRadius
		local gui = frame(layer, {
			x = v11,
			y = v12,
			w = 0,
			h = 0,
			anchor = Vector2.new(0.5, 1),
			color = color22,
			stroke = 3,
			rotation = math.deg(v10) + 90,
			z = Shapes.depth(v12 + wallHalf)
		})

		gui.Visible = false
		local frame_2 = frame(gui, {
			x = 0.5,
			y = 0,
			w = 0,
			h = wallHalf * 2,
			anchor = Vector2.new(0.5, 0),
			color = color23,
			stroke = 2,
			z = 2
		})

		frame_2.Size = UDim2.new(1, 0, 0, wallHalf * 2)

		local scrape = frame(layer2, {
			x = v11,
			y = v12,
			w = 0,
			h = 10,
			color = color24,
			transparency = 0.55,
			rotation = math.deg(v10),
			z = 30
		})

		scrape.Visible = false
		object:track(state, gui)
		object:track(state, scrape)
		v9[i] = {
			gui = gui,
			scrape = scrape,
			ux = ux,
			uy = uy,
			x = v11,
			y = v12,
			nextDust = 0
		}
	end

	local structures = object.matchView.structures

	local v10 = LowEnd.pick(24, 16, 10)
	local v11 = {}
	local def2 = { range = flameRange, coneAngle = flameCone }

	for i = 1, turrets do
		local angle = (i - 1) * 6.283185307179586 / turrets
		local v12 = cx + math.cos(angle) * v7
		local v13 = cy + math.sin(angle) * v7
		local flame = i % 2 == 0
		local jet

		if flame and structures and not has then
			jet = { jet = structures:createJet(def2), x = v12, y = v13, def = def2 }
			object:track(state, jet.jet.root)
		end

		local v14 = {
			x = v12,
			y = v13,
			w = 0,
			h = 0,
			anchor = Vector2.new(0.5, 1),
			color = 0,
			stroke = 3,
			z = 0
		}
		local color25 = if flame then color4 else color14
		v14.color = color25

		v14.z = Shapes.depth(v13 + 1)
		local gui = frame(layer, v14)

		gui.Visible = not has
		object:track(state, gui)
		v11[i] = {
			gui = gui,
			x = v12,
			y = v13,
			angle = angle,
			flame = flame,
			jet = jet
		}
	end

	if has then
		UltArt.ironBulwark(object, state, {
			cx = cx,
			cy = cy,
			shape = shape,
			wallHalf = wallHalf,
			start = start,
			stop = stop,
			endAt = endAt,
			life = life,
			flameRange = flameRange,
			flameCone = flameCone,
			see = state.mine and 0 or 0.3
		})
	end

	sound("MechAlarm", 0.6, 0.8) -- inferred equivalent call
	local ultSound = object:ultSound(state, "UltBulwark", stop, 0.86)
	object:later(state, start, function()
		effects:dust(cx, cy, 90, color13)

		if not ultSound then
			sound("Dash", 0.7, 0.55) -- inferred equivalent call
		end
	end)
	object:later(state, stop, function()
		object:boom(cx, cy, v7, "slam", color13, "AbomSmash")
		effects:pulse(cx, cy, def.pushTo or 280, color13, 0.35)

		for _, v12 in v9 do
			effects:dust(v12.x + v12.ux * wallHalf, v12.y + v12.uy * wallHalf, 80, color13)
		end

		object:impact(state, 7)
	end)
	local v12 = stop + 0.15
	local v13 = false
	local v14 = false
	object:step(state, function(p, p2): boolean
		if life <= p2 then
			object:finish(state)
			return true
		end

		if p2 < start then
			return false
		end

		local bulwarkRadius = Ultimates.bulwarkRadius(shape, p2 - start)
		local v15 = 2 * bulwarkRadius * math.sin(3.141592653589793 / segments) + 6
		local v16 = math.clamp((p2 - start) / 0.08, 0, 1)
		local v17 = math.clamp((p2 - endAt) / 0.4, 0, 1)
		local v18 = v16 * 46 * (1 - v17)
		local v19 = p2 < stop
		local v20 = math.clamp((p2 - stop) / 1.6, 0, 1)

		for _, v21 in v9 do
			local v22 = cx + v21.ux * bulwarkRadius
			local v23 = cy + v21.uy * bulwarkRadius
			v21.x = v22
			v21.y = v23
			local gui = v21.gui

			if not v14 then
				gui.Visible = not has
				v21.scrape.Visible = true
			end

			gui.Position = UDim2.fromScale(v22, v23)
			gui.Size = UDim2.fromOffset(v15, v18 + wallHalf * 2)
			gui.ZIndex = Shapes.depth(v23 + wallHalf)

			if v19 then
				local midpoint = (bulwarkRadius + shape.startRadius) / 2
				v21.scrape.Position = UDim2.fromScale(cx + v21.ux * midpoint, cy + v21.uy * midpoint)
				v21.scrape.Size = UDim2.fromOffset(bulwarkRadius - shape.startRadius, 8 + 10 * (bulwarkRadius / radius))

				if v21.nextDust <= p2 then
					v21.nextDust = p2 + v8
					effects:dust(v22 + v21.ux * wallHalf, v23 + v21.uy * wallHalf, 34, color24)
				end
			elseif v20 < 1 then
				local midpoint = (radius + shape.startRadius) / 2
				v21.scrape.Position = UDim2.fromScale(cx + v21.ux * midpoint, cy + v21.uy * midpoint)
				v21.scrape.Size = UDim2.fromOffset(radius - shape.startRadius, 18)
				v21.scrape.BackgroundTransparency = v20 * 0.45 + 0.55
			elseif v21.scrape.Visible then
				v21.scrape.Visible = false
			end
		end

		v14 = true
		local v21 = math.clamp((p2 - stop) / 0.15, 0, 1)

		for _, v22 in v11 do
			local v23 = v21 * 26 * (1 - v17)
			v22.gui.Size = UDim2.fromOffset(v23, v23)
		end

		if endAt <= p2 and not v13 then
			v13 = true
			object:boom(cx, cy, data.ringRadius or def.ringRadius or 320, "shockwave", color13, "Shockwave")
			effects:pulse(cx, cy, data.ringRadius or def.ringRadius or 320, color2, 0.4)
			object:impact(state, 5)
		end

		local v22

		if v21 >= 1 then
			v22 = p2 < endAt
		else
			v22 = false
		end

		if has then
			return false
		end

		for _, v23 in v11 do
			if v23.jet then
				structures:updateJet(v23.jet, v22, math.deg(v23.angle), 0, -12, object.clock, p, v10, not LowEnd.low())
			end
		end

		if v22 and v12 <= p2 then
			v12 = p2 + 1
			sound("FlameJet", object.matchView:volumeAt(cx, cy) * 0.6) -- inferred equivalent call
		end

		return false
	end)

	state.untilClock = state.startClock + life + 0.5
end

function v2.TitanSquad(object, state, data)
	local color22 = Color3.fromRGB(150, 196, 255)
	local v6 = state.T(state.def.windup)
	local v7 = state.T(data.life or 11.6)
	local liftTime = data.liftTime or 1
	local layer = object:layer("Players")
	local titan = object.matchView.titan
	state.mechs = {}

	for _, v8 in points(data.mechs) do
		local v9 = {
			x = v8[1],
			y = v8[2],
			tx = v8[1],
			ty = v8[2],
			aim = data.angle or 0
		}
		local rig

		if titan then
			rig = titan:squadMech(v8[1], v8[2], color22)
		end

		v9.rig = rig

		if not v9.rig then
			local root = frame(layer, {
				x = v8[1],
				y = v8[2] - 400,
				w = 54,
				h = 66,
				anchor = Vector2.new(0.5, 1),
				color = color14,
				stroke = 3,
				z = Shapes.depth(v8[2])
			})

			frame(root, {
				x = 0.5,
				y = 0.25,
				w = 30,
				h = 10,
				color = color4
			})
			local axis = frame(root, {
				x = 0.5,
				y = 0.4,
				w = 0,
				h = 0,
				z = 2
			})
			frame(axis, {
				x = 0,
				y = 0,
				w = 40,
				h = 10,
				anchor = Vector2.new(0, 0.5),
				color = color
			})
			object:track(state, root)
			v9.root = root
			v9.axis = axis
		end

		table.insert(state.mechs, v9)
	end

	state.cleanups = state.cleanups or {}
	table.insert(state.cleanups, function()
		for _, mech in state.mechs do
			if not mech.rig then
				continue
			end

			titan:removeSquadMech(mech.rig)
			mech.rig = nil
		end
	end)
	sound("JetJump", 0.8, 0.6) -- inferred equivalent call
	local ultSound = object:ultSound(state, "UltTitanSquad", v6, 0.75)
	object:later(state, v6, function()
		for _, mech in state.mechs do
			object:boom(mech.x, mech.y, 240, "slam", color14)
		end

		object:impact(state, 7)

		if not ultSound then
			sound("MechStep", 1, 0.8) -- inferred equivalent call
		end
	end)
	local v8 = v7 - liftTime
	object:later(state, v8, function()
		for _, mech in state.mechs do
			object:boom(mech.x, mech.y, data.liftRadius or 200, "grenade", color4, "JetJump")
		end
	end)
	object:step(state, function(p, p2): boolean
		local v9 = math.clamp(p2 / math.max(0.1, v6), 0, 1)
		local v10 = math.clamp((p2 - v8) / liftTime, 0, 1)
		local v11 = (1 - v9 * v9) * 400 + v10 * 700 * v10

		for _, mech in state.mechs do
			local v12 = math.min(1, p * 8)
			local v13 = (mech.tx - mech.x) * v12
			local v14 = (mech.ty - mech.y) * v12
			mech.x += v13
			mech.y += v14

			if object.clock - (mech.shotClock or -9) > 0.5 and v13 * v13 + v14 * v14 > 0.25 then
				mech.aim = math.atan2(v14, v13)
			end

			if (mech.pendingShots or 0) > 0 and v11 <= 0 and object.clock >= (mech.nextShot or 0) then
				mech.pendingShots -= 1
				mech.nextShot = object.clock + (state.def.gunGap or 0.1)

				if titan then
					titan:fireSquadMech(mech.rig, mech.aim, state.mine, object.clock, mech.x, mech.y)
				end
			end

			if mech.rig then
				titan:updateSquadMech(mech.rig, p, object.clock, mech.x, mech.y, mech.aim, v11)
			else
				mech.root.Position = UDim2.fromScale(mech.x, mech.y - v11)
				mech.root.ZIndex = Shapes.depth(mech.y)
				mech.axis.Rotation = math.deg(mech.aim)
			end
		end

		if v7 <= p2 then
			object:finish(state)
			return true
		end

		return false
	end)

	state.untilClock = state.startClock + v7 + 0.5
end

function UltViews:screenSlash(p, color22: Color3, p2: number, rotation: number, p3: number, p4: number)
	local view = self.matchView.view
	local transparency = p.mine and 0 or 0.3
	local visibleSize = view:getVisibleSize()
	local track = self:track(p, frame(self:layer("Effects"), {
		w = 0,
		h = p2,
		color = color22,
		transparency = transparency,
		rotation = rotation,
		z = 6000
	}))

	local v6 = frame(track, {
		x = 0.5,
		y = 0.5,
		w = 0,
		h = math.max(2, p2 * 0.35),
		color = color2,
		transparency = transparency
	})
	v6.Size = UDim2.new(1, 0, 0, (math.max(2, p2 * 0.35)))
	local clock = self.clock
	self:step(p, function(): boolean
		local v7 = (self.clock - clock) / p4

		if v7 >= 1 then
			track:Destroy()
			return true
		end

		local v8 = visibleSize * 1.5 * math.min(1, v7 / 0.25)
		track.Size = UDim2.fromOffset(v8, p2)
		track.Position = UDim2.fromScale(view.cameraX, view.cameraY + p3)
		local backgroundTransparency = transparency + (1 - transparency) * math.max(0, (v7 - 0.6) / 0.4)
		track.BackgroundTransparency = backgroundTransparency
		v6.BackgroundTransparency = backgroundTransparency
		return false
	end)
end

function v2.ReapersSweep(object, state, data)
	local def = state.def
	local v6 = state.T(data.rise or def.rise or 0.8)
	local v7 = state.T(def.windup)
	local v8 = state.T(data.life or def.life or 2)
	local layer = object:layer("Effects")
	local v9 = state.mine and 0 or 0.3
	local effects = object.matchView.effects
	local view = object.matchView.view

	if object:has("fx_ult_reaper_ready") then
		UltArt.reaperFigure(object, state, v7, v9)
		UltArt.reaperSouls(object, state, v7, v9)
		local reaperTear = UltArt.reaperTear(object, state, v7, v9)
		UltArt.reaperSkull(object, state, v7 + 0.25, v9)
		local ultSound = object:ultSound(state, "UltReaper", v7, 0.07)
		sound("DeathMarch", 0.9, 0.7) -- inferred equivalent call
		object:later(state, v7, function()
			if not reaperTear then
				object:screenSlash(state, color9, 64, -34, 0, 0.6)
				object:screenSlash(state, color2, 10, -34, 0, 0.35)
			end

			object:flash(state, 0.45)

			if not ultSound then
				sound("KatanaBig", 0.9, 0.55) -- inferred equivalent call
			end

			object:impact(state, 9)
		end)
		state.untilClock = state.startClock + math.max(v8, v7 + 1.1) + 0.5
	else
		local track = object:track(state, frame(layer, {
			x = data.x,
			y = data.y,
			w = 140,
			h = 0,
			anchor = Vector2.new(0.5, 1),
			color = Color3.fromRGB(40, 15, 55),
			transparency = v9 + 0.2,
			stroke = 3,
			strokeColor = color9,
			z = 5020
		}))

		local v10 = frame(track, {
			x = 0.5,
			y = 0.15,
			w = 50,
			h = 8,
			color = color9
		})
		local ultSound = object:ultSound(state, "UltReaper", v7, 0.07)
		sound("DeathMarch", 0.9, 0.7) -- inferred equivalent call
		object:step(state, function(_, p): boolean
			local pos, v11 = object:posOf(state.slot)

			if pos then
				track.Position = UDim2.fromScale(pos, v11 + 20)
			end

			local v12 = math.clamp(p / math.max(0.1, v6), 0, 1)
			track.Size = UDim2.fromOffset(v12 * 80 + 140, v12 * 420)
			v10.BackgroundTransparency = v12 >= 1 and 0 or 1

			if v8 <= p then
				track.Visible = false
				return true
			end

			return false
		end)

		object:later(state, v7, function()
			object:screenSlash(state, color9, 64, -34, 0, 0.6)
			object:screenSlash(state, color2, 10, -34, 0, 0.35)
			object:flash(state, 0.45)

			if not ultSound then
				sound("KatanaBig", 0.9, 0.55) -- inferred equivalent call
			end

			object:impact(state, 9)
			local cameraX = view.cameraX
			local cameraY = view.cameraY
			effects:soulBurst(cameraX, cameraY, 420, LowEnd.low() and 6 or 14)
			effects:pulse(cameraX, cameraY, 520, color9, 0.5)
			effects:glyph({
				icon = "skull",
				x = cameraX,
				y = cameraY - 40,
				size = 110,
				color = color9,
				life = 0.6,
				rise = -20
			})
		end)
		state.untilClock = state.startClock + v8 + 0.5
	end
end

local v6 = { 20, 35, 50, 65 }
local v7 = { 56, 80 }

function UltViews:issenKanji(p, p2: string, text: string, p3: number, p4: number)
	local matchView = self.matchView
	local view = matchView.view
	local v8 = self:fx()
	local see = p.mine and 0 or 0.3

	if v8 and v8.sprites:get(p2) then
		local unit = v8.sprites.unit
		local _, v9 = view:getVisibleSize()
		local scale = math.max(1, (math.floor(v9 * 0.4 / (104 * unit) + 0.5)))
		local v10 = view.cameraX + p3 * unit * scale
		local v11 = view.cameraY - 10 * unit
		local v12 = v8:play(p2, v10, v11, {
			first = 1,
			count = 3,
			fps = 14,
			scale = scale,
			z = 6010,
			see = see,
			always = true
		})

		local clock = self.clock

		if v12 then
			self:step(p, function(): boolean
				local v13 = self.clock - clock

				if v13 > 0.07 and v13 < 0.22 then
					v8:move(v12, v10 + (math.floor(v13 * 40) % 2 == 0 and 2 or -2) * unit, v11)
				end

				return v13 >= 0.25
			end)
		end

		self:later(p, self.clock - p.startClock + 0.21, function()
			local track = UltArt.track(p, v8:play(p2, v10, v11, {
				first = 4,
				count = 1,
				loop = true,
				scale = scale,
				z = 6010,
				see = see,
				always = true
			}))

			self:later(p, p4, function()
				if track then
					v8:stop(track)
				end

				v8:play(p2, v10, v11, {
					first = 5,
					count = 2,
					fps = 7,
					scale = scale,
					z = 6010,
					see = see,
					always = true
				})
			end)
		end)
	else
		matchView.effects:word({
			text = text,
			x = view.cameraX + p3,
			y = view.cameraY - 40,
			size = 150,
			color = color2,
			life = math.max(0.4, p4 - (self.clock - p.startClock) + 0.3)
		})
	end

	sound("AbomSmash", 0.9, 0.7) -- inferred equivalent call
	self:flash(p, 0.35)
	self:impact(p, 7)
end

function UltViews:issenSlash(p, p2: number, p3: number)
	local v8 = self:fx()
	local view = self.matchView.view
	local see = p.mine and 0 or 0.3

	if not (v8 and v8.sprites:get("fx_ult_issen_cut_s27_1")) then
		self:screenSlash(p, color16, 40, -27, 0, (math.max(0.5, p3 - (self.clock - p.startClock))))
		return
	end

	local unit = v8.sprites.unit
	local v9 = math.ceil(view:getVisibleSize() / (16 * unit)) + 2
	local v10 = view.cameraX - v9 * 16 * unit / 2
	local v11 = view.cameraY - v9 * 8 * unit / 2
	local v12 = self.clock - p.startClock

	for i = 0, v9 - 1 do
		local v13 = "fx_ult_issen_cut_s27_" .. math.round(math.sin(3.141592653589793 * (i + 0.5) / v9) ^ 0.6 * 5) + 1
		local v14 = v10 + i * 16 * unit
		local v15 = v11 + i * 8 * unit
		self:later(p, v12 + p2 * i / v9, function()
			v8:play(v13, v14, v15, {
				first = 4,
				count = 1,
				life = 0.06,
				z = 6005,
				see = see,
				always = true
			})
			local track = UltArt.track(p, v8:play(v13, v14, v15, {
				first = 1,
				count = 1,
				loop = true,
				delay = 0.05,
				z = 6004,
				see = see,
				always = true
			}))

			self:later(p, v12 + p2 + 0.2, function()
				if track then
					v8:stop(track)
				end

				local track2 = UltArt.track(p, v8:play(v13, v14, v15, {
					first = 2,
					count = 1,
					loop = true,
					z = 6004,
					see = see,
					always = true
				}))

				self:later(p, p3, function()
					if track2 then
						v8:stop(track2)
					end

					v8:play(v13, v14, v15, {
						first = 3,
						count = 1,
						life = 0.25,
						fade = 0.25,
						z = 6004,
						see = see,
						always = true
					})
				end)
			end)
		end)
	end
end

local color22 = Color3.fromRGB(125, 110, 240)
local color23 = Color3.fromRGB(150, 130, 255)
local color24 = Color3.fromRGB(215, 205, 255)
local v8 = { 0.08, 0.15 }

function UltViews:issenActors(p: number, p2: number)
	local players = self.matchView.players
	local view = players:getView(p)

	if not (view and view.character and players.Character) then
		return nil
	end

	self.issenCast = self.issenCast or {}
	local characters = self.issenCast[p] or {}
	self.issenCast[p] = characters
	local look = view.character.look

	for i = 1, p2 do
		local v9 = characters[i]

		if v9 then
			if v9.look ~= look then
				v9:setLook(look)
			end
		else
			local character = players.Character.new(self:layer("Effects"), look, 76)
			character.root.Visible = false
			character:setTint(color22)

			if character.setGunHidden then
				character:setGunHidden(true)
			end

			characters[i] = character
		end
	end

	return characters
end

function UltViews:issenRect()
	local view = self.matchView.view
	local visibleSize, v9 = view:getVisibleSize()
	local cameraX = view.cameraX
	local cameraY = view.cameraY
	return cameraX, cameraX - visibleSize * 0.45, cameraX + visibleSize * 0.45, cameraY - v9 * 0.36, cameraY + v9 * 0.4
end

function UltViews:issenPick(p, p2, p3: number)
	local issenRect, v9, v10, v11, v12 = self:issenRect()
	local side = p2.side
	local v13 = nil
	local v14 = nil
	local v15 = nil
	local v16 = nil

	for k, view in self.matchView.enemies.views do
		local x = view.x
		local y = view.y

		if view.climb or not (v9 <= x) or not (x <= v10) or not (v11 <= y) then
			continue
		end

		if not (y <= v12 and (x - issenRect) * side > 0 and p3 - (p.cutAt[k] or -1e999) > 0.35) then
			continue
		end

		local v17 = math.random() + math.min(1, math.abs(x - p2.x) / (v10 - v9)) * 0.6

		if not (not v13 or v13 < v17) then
			continue
		end

		v16 = y
		v15 = x
		v14 = k
		v13 = v17
	end

	if not v14 then
		return
			nil,
			issenRect + side * ((v10 - v9) / 2) * (0.2 + math.random() * 0.75),
			v11 + (v12 - v11) * math.random()
	end

	p.cutAt[v14] = p3
	return v14, v15, v16
end

function UltViews:issenClones(state, p, p2: number)
	local matchView = self.matchView
	local effects = matchView.effects
	local v9 = self:fx()
	local v10

	if v9 == nil then
		v10 = false
	else
		v10 = v9.sprites:get("fx_ult_issen_clone_dash") ~= nil
	end

	local v11

	if v9 == nil then
		v11 = false
	else
		v11 = v9.sprites:get("fx_ult_issen_clone_spark") ~= nil
	end

	local v12

	if v9 == nil then
		v12 = false
	else
		v12 = v9.sprites:get("fx_ult_issen_clone_slash") ~= nil
	end

	local v13

	if v9 == nil then
		v13 = false
	else
		v13 = v9.sprites:get("fx_ult_issen_clone_ghost") ~= nil
	end

	local layer = self:layer("Effects")
	local v14 = LowEnd.pick(6, 5, 4)
	local v15 = state.T(p.cloneFrom or 0.2)
	local v16 = state.T(p.cloneTo or 1.8)
	local v17 = v10 and 0.12 or 0.07
	local v18

	if not v10 then
		v18 = self:issenActors(state.slot, v14)
	end

	local v19 = {
		cutAt = {},
		ghosts = {},
		ghostLive = 0,
		ghostEnds = {},
		trails = {},
		marks = 0,
		soundAt = -1e999,
		whooshAt = -1e999
	}

	local v20 = LowEnd.pick(40, 24, 10)
	local v21 = LowEnd.pick(0.03, 0.05, 0.08)
	local v22 = LowEnd.pick(24, 16, 8)
	local v23, v24 = self:posOf(state.slot)
	local issenRect, v25, v26, v27, v28 = self:issenRect()

	if not v23 or v23 < v25 or v26 < v23 or v24 < v27 or v28 < v24 then
		v24 = (v27 + v28) / 2
		v23 = issenRect
	end

	local v29 = {}

	for i = 1, v14 do
		v29[i] = {
			index = i,
			side = i % 2 == 0 and -1 or 1,
			startAt = v15 + (i - 1) * 0.04,
			x = v23,
			y = v24,
			facing = 1,
			character = v18 and v18[i]
		}
	end

	local function place(state2, p3: number, p4: number) -- 2 equivalent calls inferred from this helper
		state2.x = p3
		state2.y = p4

		if state2.entry then
			v9:move(state2.entry, p3, p4 + 14)
		elseif state2.character then
			state2.character:setPosition(UDim2.fromScale(p3, p4 + 14))
		end
	end

	local function puff(x: number, y: number)
		if not (v9 and v9:play("fx_blink", x, y - 18, { layer = "Effects", z = 5998, always = true })) then
			effects:burst(x, y - 18, 16, color23)
		end
	end

	local function hide(state2) -- 2 equivalent calls inferred from this helper
		if state2.entry then
			v9:stop(state2.entry)
			state2.entry = nil
		end

		if state2.character then
			Pool.hide(state2.character.root)
		end
	end

	local function ghost(data)
		if v13 then
			if v20 <= v19.ghostLive then
				return
			end

			if v9:play("fx_ult_issen_clone_ghost", data.x, data.y + 14, {
				first = 1,
				count = 3,
				flipped = data.facing < 0,
				layer = "Effects",
				z = 5996,
				always = true
			}) then
				v19.ghostLive += 1
				table.insert(v19.ghostEnds, self.clock + 0.2)
			end
		else
			local character = data.character

			if character and not (v20 <= #v19.ghosts) then
				local issenGhost = character.root:Clone()
				local guiObjects = {}

				for _, guiObject in issenGhost:GetDescendants() do
					if guiObject:IsA("ImageLabel") and guiObject.Visible and guiObject.ImageTransparency < 1 then
						local imageColor3 = guiObject.ImageColor3
						guiObject.ImageColor3 = Color3.new(
							imageColor3.R * color23.R,
							imageColor3.G * color23.G,
							imageColor3.B * color23.B
						)
						guiObject.ImageTransparency = 0.45
						table.insert(guiObjects, guiObject)
					elseif guiObject:IsA("GuiObject") and not guiObject:IsA("ImageLabel") then
						guiObject.BackgroundTransparency = 1
					end
				end

				issenGhost.Name = "IssenGhost"
				issenGhost.ZIndex = 5996
				issenGhost.Parent = character.root.Parent
				table.insert(v19.ghosts, { root = issenGhost, labels = guiObjects, age = 0 })
			end
		end
	end

	local function trail(fromX: number, p3: number, toX: number, p4: number)
		local v30 = toX - fromX
		local v31 = p4 - p3
		local gui = frame(layer, {
			x = (fromX + toX) / 2,
			y = (p3 + p4) / 2,
			w = math.sqrt(v30 * v30 + v31 * v31),
			h = 3,
			color = color24,
			transparency = 0.15,
			rotation = math.deg((math.atan2(v31, v30))),
			z = 5995
		})

		self:track(state, gui)
		table.insert(v19.trails, { gui = gui, age = 0 })
	end

	local function strike(state2)
		local target = state2.target
		local x = target.x
		local v30 = target.y - 18
		local flipped = state2.facing < 0

		if target.id then
			matchView.enemies:petHit(target.id, state2.fromX, state2.fromY, state.mine)
		end

		if v10 and v12 then
			if state2.entry then
				v9:stop(state2.entry)
				state2.entry = nil
			end

			state2.slashEntry = v9:play("fx_ult_issen_clone_slash", state2.x, state2.y + 14, {
				first = 1,
				count = 3,
				fps = 3 / v17,
				flipped = flipped,
				layer = "Effects",
				z = 5997,
				always = true
			})
		end

		if v11 then
			v9:play("fx_ult_issen_clone_spark", x, v30, {
				flipped = flipped,
				layer = "Effects",
				z = 5998,
				always = true
			})
		elseif not (v9 and v9:play("fx_slash", x, v30, {
			flipped = flipped,
			layer = "Effects",
			z = 5998
		})) then
			effects:sparks(x, v30, math.random() * 6.283185307179586, color2, 3)
		end

		effects:burst(x, v30, 12, color2)

		if target.id and v19.marks < v22 then
			v19.marks += 1
			local formatted = `fx_ult_issen_mark_{v6[math.random(#v6)]}_{v7[math.random(#v7)]}`
			local flipped2 = math.random() < 0.5

			if v9 and v9.sprites:get(formatted) then
				v9:play(formatted, target.x, target.y - 16, {
					first = 1,
					count = 2,
					fps = 20,
					flipped = flipped2,
					z = 6001,
					always = true
				})

				local track = UltArt.track(state, v9:play(formatted, target.x, target.y - 16, {
					first = 3,
					count = 1,
					loop = true,
					delay = 0.1,
					flipped = flipped2,
					z = 6001,
					always = true
				}))

				self:later(state, p2, function()
					if track then
						v9:stop(track)
					end

					v9:play(formatted, target.x, target.y - 16, {
						first = 4,
						count = 2,
						fps = 10,
						flipped = flipped2,
						z = 6001,
						always = true
					})
				end)
			end
		end

		if self.clock - v19.soundAt >= 0.06 then
			v19.soundAt = self.clock
			local v31 = matchView:volumeAt(x, v30) * (state.mine and 0.45 or 0.3)

			if v19.marks % 4 == 1 and Sounds.has("NinjaZan") then
				Sounds.play("NinjaZan", v31, 1 + math.random() * 0.25)
				return
			end

			sound("CrescentKatana", v31, 1.2 + math.random() * 0.3) -- inferred equivalent call
		end
	end

	local function dash(state2, p3: number)
		local issenPick, v30, toY = self:issenPick(v19, state2, p3)
		state2.side = -state2.side
		local facing = state2.x <= v30 and 1 or -1
		state2.target = { id = issenPick, x = v30, y = toY }
		local x = state2.x
		local y = state2.y
		state2.fromX = x
		state2.fromY = y
		state2.toX = v30 + facing * 30
		state2.toY = toY
		state2.t0 = p3
		state2.t1 = p3 + v8[1] + (v8[2] - v8[1]) * math.random()
		state2.ghostAt = p3
		state2.dashing = true
		state2.facing = facing

		if state2.character then
			state2.character:setFacing(facing)
		end

		if v10 then
			if state2.entry then
				v9:stop(state2.entry)
			end

			state2.entry = v9:play("fx_ult_issen_clone_dash", state2.x, state2.y + 14, {
				loop = true,
				fps = 12,
				flipped = facing < 0,
				layer = "Effects",
				z = 5997,
				always = true
			})
		end

		trail(state2.fromX, state2.fromY - 18, state2.toX, state2.toY - 18)

		if self.clock - v19.whooshAt >= 0.12 then
			v19.whooshAt = self.clock
			sound("Dash", matchView:volumeAt(state2.x, state2.y) * 0.3, 1.4 + math.random() * 0.3) -- inferred equivalent call
		end
	end

	local function start(state2, ghostAt: number)
		state2.started = true
		local character = state2.character

		if character then
			Pool.show(character.root)
			character.position = nil
			character:setFacing(state2.side)
			character:setDepth(5997)
			character:setPose(matchView.players.Character.idlePose(0))
		end

		place(state2, state2.x, state2.y) -- inferred equivalent call
		puff(state2.x, state2.y)
		dash(state2, ghostAt)
	end

	state.cleanups = state.cleanups or {}
	table.insert(state.cleanups, function()
		for _, v30 in v29 do
			hide(v30) -- inferred equivalent call
		end

		for _, ghost2 in v19.ghosts do
			ghost2.root:Destroy()
		end

		table.clear(v19.ghosts)
	end)

	self:step(state, function(p3, ghostAt)
		local v30 = false

		for _, v31 in v29 do
			if v31.done then
				continue
			end

			v30 = true

			if v31.started then
				if v16 <= ghostAt then
					v31.done = true
					puff(v31.x, v31.y)
					hide(v31) -- inferred equivalent call
				elseif v31.dashing then
					local v32 = math.clamp((ghostAt - v31.t0) / (v31.t1 - v31.t0), 0, 1)
					local v33 = 1 - (1 - v32) ^ 3
					place(v31, v31.fromX + (v31.toX - v31.fromX) * v33, v31.fromY + (v31.toY - v31.fromY) * v33) -- inferred equivalent call

					if v21 <= ghostAt - v31.ghostAt then
						v31.ghostAt = ghostAt
						ghost(v31)
					end

					if v32 >= 1 then
						v31.dashing = false
						v31.t1 = ghostAt + v17
						strike(v31)
					end
				elseif v31.t1 <= ghostAt then
					dash(v31, ghostAt)
				end
			elseif v31.startAt <= ghostAt then
				start(v31, ghostAt)
			end
		end

		for i = #v19.ghosts, 1, -1 do
			local ghost2 = v19.ghosts[i]
			ghost2.age += p3
			local v31 = ghost2.age / 0.2

			if v31 >= 1 then
				ghost2.root:Destroy()
				table.remove(v19.ghosts, i)
			else
				local imageTransparency = 0.45 + 0.55 * v31

				for _, label in ghost2.labels do
					label.ImageTransparency = imageTransparency
				end
			end
		end

		for i = #v19.ghostEnds, 1, -1 do
			if not (self.clock >= v19.ghostEnds[i]) then
				continue
			end

			table.remove(v19.ghostEnds, i)
			v19.ghostLive -= 1
		end

		for i = #v19.trails, 1, -1 do
			local trail2 = v19.trails[i]
			trail2.age += p3
			local v31 = trail2.age / 0.14

			if v31 >= 1 then
				trail2.gui:Destroy()
				table.remove(v19.trails, i)
			else
				trail2.gui.BackgroundTransparency = 0.15 + 0.85 * v31
				trail2.gui.Size = UDim2.fromOffset(trail2.gui.Size.X.Offset, (math.max(1, 3 * (1 - v31))))
			end
		end

		local v31 = not v30

		if v31 then
			if #v19.ghosts == 0 then
				return #v19.trails == 0
			end

			return false
		end

		return v31
	end)
end

function v2.Issen(object, state, data)
	local matchView = object.matchView
	local v9 = state.T(data.hitAt or 1.9)
	local v10 = state.T(0)
	local v11 = state.T(data.freeze or 1.9)
	local ultSound = object:ultSound(state, "UltIssen", v9, 1)
	matchView.worldFreezeFrom = matchView.time + v10
	matchView.worldFreezeUntil = math.max(matchView.worldFreezeUntil or 0, matchView.time + v11)

	local charmed = matchView.enemies.charmed

	if charmed and v10 < v11 then
		for k, v12 in charmed do
			if matchView.time < v12 then
				charmed[k] = v12 + (v11 - v10)
			end
		end
	end

	object:later(state, v10, function()
		sound("TimeWarpStart", 0.9, 1.2) -- inferred equivalent call

		if state.mine then
			Haptics.play("notify", 0.6)
		end
	end)
	object:issenClones(state, data, v9)
	object:later(state, state.T(data.slashAt or 1), function()
		object:issenSlash(state, data.slashTime or 0.2, v9)

		if not ultSound then
			sound("KatanaBig", 1, 0.8) -- inferred equivalent call
		end

		object:impact(state, 5)
	end)
	local kanji = data.kanji or { 1.4, 1.8 }
	object:later(state, state.T(kanji[1]), function()
		object:issenKanji(state, "fx_ult_issen_ichi", "一", -62, v9)
	end)
	object:later(state, state.T(kanji[2]), function()
		object:issenKanji(state, "fx_ult_issen_sen", "閃", 62, v9)
	end)
	object:later(state, v9, function()
		if not ultSound then
			sound("TimeWarpEnd", 1, 0.9) -- inferred equivalent call
		end

		sound("Explosion", 0.7, 1.2) -- inferred equivalent call
		object:impact(state, 9)
	end)
	state.untilClock = state.startClock + state.T(data.life or 2.2) + 0.6
end

local function krakenPlaceholder(object, state, data)
	local effects = object.matchView.effects
	local radius = data.radius or 140
	local rises = data.rises or {}
	local slams = data.slams or { 0.3, 0.8 }
	local v9 = state.T(data.finalAt or 3.2)
	local v10 = state.T(data.life or 4)
	local slams2 = {}

	for _, slam in slams do
		table.insert(slams2, slam)
	end

	for k, v11 in points(data.spots) do
		local v12 = v11[1]
		local v13 = v11[2]
		local v14 = state.T(rises[k] or 0.5)
		object:later(state, v14, function()
			local track = object:track(state, frame(object:layer("Players"), {
				x = v12,
				y = v13,
				w = 40,
				h = 0,
				anchor = Vector2.new(0.5, 1),
				color = color12,
				stroke = 3,
				z = Shapes.depth(v13)
			}))

			effects:ring(v12, v13, 70, color11)
			effects:dust(v12, v13, 80, color11)
			object:step(state, function(_, p): boolean
				local v15 = math.clamp((p - v14) / 0.15, 0, 1) * 190

				if v10 - 0.3 < p then
					v15 = math.clamp((v10 - p) / 0.3, 0, 1) * 190
				end

				local rotation = 0

				for _, v16 in slams2 do
					local v17 = p - (v14 + state.T(v16) - state.T(0))

					if not (v17 >= -0.12 and v17 < 0.25) then
						continue
					end

					if v17 < 0 then
						rotation = -25 * (1 + v17 / 0.12)
					else
						rotation = 70 * (1 - v17 / 0.25)
					end
				end

				local v16 = p - v9

				if v16 >= -0.2 and v16 < 0.3 then
					if v16 < 0 then
						rotation = -35 * (1 + v16 / 0.2)
					else
						rotation = 85 * (1 - v16 / 0.3)
					end
				end

				track.Size = UDim2.fromOffset(40, v15)
				track.Rotation = rotation
				return v10 <= p
			end)

			if k == 1 then
				object:impact(state, 4)
				sound("KrakenScreechRise", object.matchView:volumeAt(v12, v13) * 0.8) -- inferred equivalent call
			end
		end)

		for _, slam in slams do
			object:later(state, v14 + state.T(slam) - state.T(0), function()
				object:boom(v12, v13, radius, "shockwave", color11, k % 3 == 1 and "KrakenSlam" or nil)
			end)
		end

		object:later(state, v9, function()
			object:boom(v12, v13, radius, "shockwave", color11, k == 1 and "KrakenSlam" or nil)
		end)
	end

	object:later(state, v9, function()
		object:impact(state, 9)
	end)
	state.untilClock = state.startClock + v10 + 0.5
end

local v9 = { 0.45, 0.75 }

local function krakenArtReady(object)
	return object:has("fx_ult_kraken_portal")
		and object:has("zombie_KrakenTentacle_rise")
		and object:has("zombie_KrakenTentacle_windup")
		and object:has("zombie_KrakenTentacle_slam")
		and object:has("zombie_KrakenTentacle_sweep_lie_1")
end

local function krakenTimeline(p: number, list, p2: number, p3: number, flag: boolean)
	local v10 = {}
	local function add(p4: number, p5: number, p6: string, i: number, p7: number, p8: number, value: number?) -- 12 equivalent calls inferred from this helper
		if p4 + 0.001 < p5 then
			table.insert(v10, {
				p4,
				p5,
				p6,
				i,
				p7,
				p8,
				value or 0
			})
		end
	end
	local v11 = list[1] - 0.12000000000000001

	if v11 - p >= 0.6071428571428572 then
		add(p, p + 5 / 14, "zombie_KrakenTentacle_rise", 1, 5, 14) -- inferred equivalent call
		add(p + 5 / 14, v11 - 0.25, "zombie_KrakenTentacle", 1, 4, 6) -- inferred equivalent call
		add(v11 - 0.25, v11, "zombie_KrakenTentacle_windup", 1, 3, 12) -- inferred equivalent call
	else
		add(p, v11, "zombie_KrakenTentacle_rise", 1, 5, 5 / math.max(0.05, v11 - p)) -- inferred equivalent call
	end

	for k, item in list do
		local v12 = item - 0.12000000000000001
		add(v12, v12 + 0.07, "zombie_KrakenTentacle_slam", 1, 1, 12) -- inferred equivalent call
		add(v12 + 0.07, item, "zombie_KrakenTentacle_slam", 2, 1, 12) -- inferred equivalent call
		local item2 = list[k + 1]

		if item2 then
			local v13 = item2 - 0.12000000000000001
			local v14 = v13 - item
			local v15, v16

			if v14 < 0.55 then
				v15 = math.min(0.25, v14 / 2)
				v16 = v14 - v15
			else
				v16 = 0.3
				v15 = 0.25
			end

			add(item, item + v16, "zombie_KrakenTentacle_sweep_lie_1", 1, 1, 12) -- inferred equivalent call
			add(item + v16, v13 - v15, "zombie_KrakenTentacle", 1, 4, 6) -- inferred equivalent call
			add(v13 - v15, v13, "zombie_KrakenTentacle_windup", 1, 3, 3 / math.max(0.05, v15)) -- inferred equivalent call
		else
			local v13 = math.max(p2, item + 0.05)
			add(item, v13, "zombie_KrakenTentacle_sweep_lie_1", 1, 1, 12) -- inferred equivalent call

			for i = 1, 2 do
				local v14 = v13 + p3 * (i - 1)

				if flag then
					add(v14, v14 + p3, "fx_ult_kraken_lie_fade", i, 1, 12) -- inferred equivalent call
				else
					add(v14, v14 + p3, "zombie_KrakenTentacle_sweep_lie_1", 1, 1, 12, v9[i]) -- inferred equivalent call
				end
			end
		end
	end

	return v10
end

local function krakenBody(items, p: number)
	for _, item in items do
		if item[1] <= p and p < item[2] then
			return item[3], item[4], item[5], item[6], item[7]
		end
	end

	return nil
end

function UltViews:krakenArt(state, data)
	local v10 = self:fx()
	local unit = v10.sprites.unit

	local rises = data.rises or {}
	local slams = data.slams or { 0.3, 0.8 }
	local finalAt = data.finalAt or 3.2
	local sinkAt = data.sinkAt or finalAt + 0.7
	local life = data.life or sinkAt + 0.3 + 0.3
	local v11 = v10.sprites:get("fx_ult_kraken_lie_fade") ~= nil

	local v12 = state.T(finalAt)
	local v13 = state.T(sinkAt)

	local v14 = math.max(0.05, (state.T(life) - v13 - 0.3) / 2)
	local at = v13 + v14 * 2

	for k, v15 in points(data.spots) do
		local v16 = v15[1]
		local v17 = v15[2]
		local flipped = k % 2 == 0

		local v18 = v16 - (flipped and -1 or 1) * 76 * 1 * unit

		local v19 = rises[k] or 0.5
		local at2 = state.T(v19)
		local v20 = {}

		for _, slam in slams do
			if slam > 0 then
				table.insert(v20, state.T(v19 + slam))
			end
		end

		table.insert(v20, v12)
		local v21 = krakenTimeline(at2, v20, v13, v14, v11)
		local depth = Shapes.depth(v17)

		self:later(state, at2 - 0.25, function()
			v10:play("fx_ult_kraken_portal", v18, v17, {
				first = 1,
				count = 3,
				fps = 12,
				layer = "Marks",
				scale = 1,
				flipped = flipped,
				always = true
			})
		end)
		self:artPhases(state, "fx_ult_kraken_portal", function()
			return v18, v17
		end, {
			{
				at = at2,
				first = 4,
				count = 4,
				fps = 8,
				loop = true
			},
			{ at = at, first = 8, count = 3, fps = 10 }
		}, {
			layer = "Marks",
			scale = 1,
			flip = function()
				return flipped
			end
		})

		self:later(state, at2 - 0.05, function()
			v10:play("fx_ult_kraken_pillar", v18, v17 + 4 * unit, {
				layer = "Players",
				z = depth + 2,
				scale = 1,
				flipped = flipped,
				always = true
			})

			if k == 1 then
				sound("KrakenScreechRise", self.matchView:volumeAt(v16, v17) * 0.8) -- inferred equivalent call
				self:impact(state, 4)
			elseif k % 3 == 1 then
				sound("KrakenRise", self.matchView:volumeAt(v16, v17) * 0.7) -- inferred equivalent call
			end
		end)

		for _, v22 in v20 do
			local v23 = v22 == v12
			self:later(state, v22 - 0.12000000000000001 + 0.1, function()
				v10:play("fx_kraken_burst_ring", v16, v17, {
					layer = "Marks",
					scale = 1,
					always = true
				})
				v10:play("fx_kraken_splash_l", v16, v17, { z = 20, scale = 1, flipped = flipped })

				if v23 then
					v10:play("fx_ult_kraken_crown", v16, v17, {
						z = 22,
						scale = 1,
						flipped = flipped,
						always = true
					})
				end

				if v23 and k == 1 or not v23 and k % 3 == 1 then
					local volumeAt, v24 = self.matchView:volumeAt(v16, v17)
					sound("KrakenSlam", volumeAt, v24) -- inferred equivalent call
				end
			end)
		end

		local v22 = nil
		local v23 = nil
		state.fxLoops = state.fxLoops or {}
		self:step(state, function(_, p): boolean
			local v24, first, count, fps, see = krakenBody(v21, p)
			local v25

			if v24 then
				v25 = `{v24}:{first}:{count}:{see}`
			end

			if v25 == v23 then
				return at + 1 < p and v22 == nil
			end

			if v22 then
				v10:stop(v22)
				local index = table.find(state.fxLoops, v22)

				if index then
					table.remove(state.fxLoops, index)
				end

				v22 = nil
			end

			v23 = v25

			if v24 then
				local v26

				if v24 == "zombie_KrakenTentacle_sweep_lie_1" or v24 == "fx_ult_kraken_lie_fade" then
					v26 = v17 + -4 * unit
				else
					v26 = v17
				end

				v22 = v10:play(v24, v18, v26, {
					first = first,
					count = count,
					fps = fps,
					loop = true,
					layer = "Players",
					z = depth,
					scale = 1,
					flipped = flipped,
					see = see,
					always = true
				})

				UltArt.track(state, v22)
			end

			return at + 1 < p and v22 == nil
		end)
	end

	self:later(state, v12, function()
		self:impact(state, 9)
	end)
	state.untilClock = state.startClock + at + 0.3 + 0.3
end

function v2.KrakenRising(object, p, p2)
	if krakenArtReady(object) then
		object:krakenArt(p, p2)
	else
		krakenPlaceholder(object, p, p2)
	end
end

function UltViews:botRect()
	local view = self.matchView.view
	local visibleSize, v10 = view:getVisibleSize()
	return
		view.cameraX - visibleSize / 2 + visibleSize * 0.04,
		view.cameraY - v10 / 2 + v10 * 0.14,
		visibleSize * 0.92,
		v10 * 0.74
end

function v2.BotRain(object, state, data)
	local matchView = object.matchView
	local effects = matchView.effects
	local has = object:has("fx_ult_botrain_fall")
	local v10 = not has and 0.4 or UltArt.BOT_FALL
	local v11 = not has and 0 or UltArt.BOT_POP
	local pulses = data.pulses or state.def.pulses
	local v12 = state.T(data.finalAt or state.def.finalAt)
	local v13 = state.T(data.life or state.def.life)
	local count = 0

	local function drop(p: number, p2: number, p3: number, flag: boolean)
		if has then
			UltArt.bot(object, state, p, p2, p3, flag)
		else
			local v14 = math.min(v10, p3)
			object:later(state, p3 - v14, function()
				effects:throw(p - 200, p2 - 360, p, p2, v14, "drone", flag and 44 or 34)
			end)

			if not flag then
				object:later(state, p3, function()
					object:boom(p, p2, 140, "grenade", color15, nil)
				end)
			end
		end

		if not flag then
			count += 1

			if count % 4 == 1 then
				object:later(state, p3 + v11, function()
					sound("SmallExplosion", 0.8) -- inferred equivalent call
				end)
			end
		end
	end

	for k, puls in pulses do
		local v14 = state.T(puls[1])
		local v15 = state.T(puls[2])
		local v16 = k % 2 == 1
		object:later(state, v14 - v10, function()
			local botRect, v17, v18, v19 = object:botRect()
			local v20 = math.clamp(math.round(v18 / 280), 4, 7)
			local v21 = math.clamp(math.round(v19 / 280), 2, 4)
			local v22 = v18 / v20
			local v23 = v19 / v21
			local low = LowEnd.low()

			for i = 1, v20 do
				local v24

				if v16 then
					v24 = i
				else
					v24 = v20 - i + 1
				end

				local v25 = v14 + (v15 - v14) * (v24 - 1) / math.max(1, v20 - 1)

				for j = 1, v21 do
					if not low or (i + j) % 2 ~= 1 then
						drop(
							botRect + (i - 0.5 + (math.random() * 2 - 1) * 0.3) * v22,
							v17 + (j - 0.5 + (math.random() * 2 - 1) * 0.3) * v23,
							math.max(object.clock - state.startClock, v25 + (math.random() * 2 - 1) * 0.04),
							false
						)
					end
				end
			end
		end)
	end

	object:later(state, v12 - v10, function()
		local botRect, v14, v15, v16 = object:botRect()
		local v17 = v15 / 3
		local v18 = v16 / 2
		local v19 = {}

		for i = 1, 2 do
			for j = 1, 3 do
				local v20 = botRect + (j - 0.5 + (math.random() * 2 - 1) * 0.25) * v17
				local v21 = v14 + (i - 0.5 + (math.random() * 2 - 1) * 0.25) * v18
				table.insert(v19, { v20, v21 })
				local v22 = v12

				if has then
					UltArt.bot(object, state, v20, v21, v22, true)
				else
					local v23 = math.min(v10, v22)
					local v24 = true
					object:later(state, v22 - v23, function()
						effects:throw(v20 - 200, v21 - 360, v20, v21, v23, "drone", v24 and 44 or 34)
					end)
				end
			end
		end

		object:later(state, v12 + 0.05, function()
			local view = matchView.view
			local v20 = object:fx()

			if not (has and v20 and v20:play("fx_boss_boom", view.cameraX, view.cameraY, {
				z = 35,
				always = true
			})) then
				object:boom(view.cameraX, view.cameraY, 280, "grenade", color15, nil)
			end

			for _, v21 in v19 do
				effects:pulse(v21[1], v21[2], 140, color15, 0.3)
			end

			object:impact(state, 9)
			sound("Explosion", 1, 0.8) -- inferred equivalent call
		end)
	end)

	object:ultSound(state, "UltBotRain", state.T(pulses[1][1]) + v11, 0.63)

	if pulses[3] then
		object:ultSound(state, "UltBotRain", state.T(pulses[3][1]) + v11, 0.63)
	end

	if has then
		object:later(state, state.T(0), function()
			UltArt.botRainSky(object, state, state.T(0), v12 + 0.6, { state.T(0), state.T(1.7) })
		end)
	end

	sound("MechAlarm", 0.7, 1.1) -- inferred equivalent call
	state.untilClock = state.startClock + math.max(v13, v12 + 0.8) + 0.3
end

function UltViews:winterSounds(state, p: number, p2: number): boolean
	if not (Sounds.has("UltWinterWind") and Sounds.has("UltWinterBreak")) then
		return false
	end

	local v10 = state.mine and 1 or 0.7
	local flag = false
	local function stopWind() -- 1 equivalent call inferred from this helper
		if flag then
			flag = false
			Sounds.stopLoop("ultWinterWind", 0.1)
		end
	end
	state.cleanups = state.cleanups or {}
	table.insert(state.cleanups, stopWind)
	self:step(state, function(_, p3): boolean
		if p3 < p then
			return false
		end

		if p2 - 0.015 <= p3 then
			stopWind() -- inferred equivalent call
			return true
		end

		flag = true
		Sounds.loop("ultWinterWind", "UltWinterWind", v10 * math.min(1, (p3 - p) / 0.2))
		return false
	end)

	self:ultSound(state, "UltWinterBreak", p2, 0.015)
	return true
end

function v2.WinterSweep(object, state, p)
	local def = state.def
	local effects = object.matchView.effects
	local view = object.matchView.view
	local v10 = state.T(def.windup)
	local ticks = p.ticks or def.ticks
	local v11 = state.T(ticks[#ticks])
	local v12 = state.T(ticks[#ticks - 1])
	local v13 = state.T(p.life or def.life or 2.6)
	local v14 = LowEnd.low() and 0.12 or LowEnd.reduced() and 0.06 or 0.03
	sound("FrostBurst", 0.9, 0.7) -- inferred equivalent call
	local winterSounds = object:winterSounds(state, v10, v11)
	local v15 = winterSounds or object:ultSound(state, "UltWinterShatter", v11, 0.19)

	local function tickSound(k: number)
		if winterSounds then
			return
		end

		if k == #ticks then
			if not v15 and Sounds.has("IceShatter") then
				Sounds.play("IceShatter", 0.8, 0.7)
			end
		elseif k == #ticks - 1 then
			sound("IceShatter", 0.8, 1.15) -- inferred equivalent call
		else
			sound("FrostBurst", 0.8, 1) -- inferred equivalent call
		end
	end

	if object:has("fx_ult_winter_edge") then
		local v16 = state.mine and 0 or 0.3
		UltArt.winterFrost(object, state, v11, v16)
		UltArt.winterSnow(object, state, v10 - 0.05, v11 + 0.5, v16)
		UltArt.winterCrack(object, state, v12, v11, v16)
		object:later(state, v10, function()
			object:flash(state, 0.35)
			sound("AbsoluteZero", 0.9, 0.85) -- inferred equivalent call
			object:impact(state, 6)
		end)

		for k, tick in ticks do
			object:later(state, state.T(tick), function()
				tickSound(k)

				if k == #ticks then
					object:flash(state, 0.4)
					object:impact(state, 8)
				end
			end)
		end

		state.untilClock = state.startClock + math.max(v13, v11 + 0.6) + 0.5
	else
		object:later(state, v10, function()
			object:flash(state, 0.35)
			effects:snowBurst(view.cameraX, view.cameraY, 700, LowEnd.low() and 14 or 28)
			effects:pulse(view.cameraX, view.cameraY, 700, color8, 0.5)
			sound("AbsoluteZero", 0.9, 0.85) -- inferred equivalent call
			object:impact(state, 6)
		end)
		local v16 = v10
		object:step(state, function(_, p2): boolean
			if v13 <= p2 then
				return true
			end

			if p2 < v10 or v11 < p2 then
				return false
			end

			if v16 <= p2 then
				v16 = p2 + v14
				local visibleSize, v17 = view:getVisibleSize()
				effects:snowDrift(
					view.cameraX + (math.random() - 0.5) * visibleSize,
					view.cameraY + (math.random() - 0.5) * v17
				)
			end

			return false
		end)

		for k, tick in ticks do
			object:later(state, state.T(tick), function()
				local v17 = k == #ticks
				effects:snowBurst(view.cameraX, view.cameraY, 600, v17 and 30 or 12)
				tickSound(k)

				if v17 then
					object:flash(state, 0.4)
					object:impact(state, 8)

					for i = 1, 5 do
						object:screenSlash(state, color8, 6, i * 36, (i - 3) * 40, 0.5)
					end
				end
			end)
		end

		state.untilClock = state.startClock + v13 + 0.5
	end
end

function UltViews.turretShot(p, p2: number, p3: number, p4: number)
	local bulwarkShot, v10 = UltArt.bulwarkShot(p, p2, p3, p4)

	if bulwarkShot then
		return bulwarkShot, v10, "bulwark"
	end

	local sentryShot, v11, v12 = UltArt.sentryShot(p, p2, p3, p4)

	if v12 then
		return sentryShot, v11, "sentry"
	end

	return sentryShot, v11, nil
end

function UltViews:update(p: number)
	self.clock += p
	local clock = self.clock
	local matchView = self.matchView

	local v10 = matchView.worldFreezeUntil ~= nil
		and matchView.time >= (matchView.worldFreezeFrom or 0)
		and matchView.time < matchView.worldFreezeUntil
	Figure.hold(v10)
	local timers = self.timers
	local v11 = 1

	while v11 <= #timers do
		local timer = timers[v11]

		if timer.at <= clock then
			table.remove(timers, v11)

			if not timer.run.ended then
				local success, result = pcall(timer.fn)

				if not success then
					warn("[UltViews] timer failed: " .. tostring(result))
				end
			end
		else
			v11 += 1
		end
	end

	local lingers = self.lingers

	for i = #lingers, 1, -1 do
		local linger = lingers[i]
		local success, result = pcall(linger.fn)

		if not success then
			warn("[UltViews] linger failed: " .. tostring(result))
			pcall(linger.stop)
		end

		if not success or result then
			table.remove(lingers, i)
		end
	end

	for _, run in self.runs do
		local v12 = clock - run.startClock
		local steps = run.steps

		for i = #steps, 1, -1 do
			local success, result = pcall(steps[i], p, v12)

			if run.ended then
				break
			end

			if success then
				if result then
					table.remove(steps, i)
				end
			else
				warn("[UltViews] step failed: " .. tostring(result))
				table.remove(steps, i)
			end
		end

		if run.ended or not (run.untilClock <= clock) then
			continue
		end

		self:finish(run)
	end

	self:updateCover()
end

function UltViews:destroy()
	for _, run in self.runs do
		self:finish(run)
	end

	for _, linger in self.lingers do
		pcall(linger.stop)
	end

	table.clear(self.lingers)
	table.clear(self.timers)
	table.clear(self.filters)
	Figure.hold(false)

	for _, v10 in self.issenCast or {} do
		for _, v11 in v10 do
			v11:destroy()
		end
	end

	self.issenCast = nil

	if self.coverRoot then
		self.coverRoot:Destroy()
		self.coverRoot = nil
	end
end

return UltViews