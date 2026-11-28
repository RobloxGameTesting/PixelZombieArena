local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Pool = require(script.Parent.Parent.Util.Pool)
local Music = require(script.Parent.Parent.Music)
local Fx = require(script.Parent.Parent.Fx)

local color = Color3.fromRGB(255, 170, 200)

local color2 = Color3.fromRGB(196, 192, 204)

local color3 = Color3.fromRGB(60, 52, 120)

local color4 = Color3.fromRGB(14, 10, 40)

local color5 = Color3.fromRGB(255, 160, 190)

local color6 = Color3.fromRGB(16, 14, 50)

local color7 = Color3.fromRGB(255, 90, 110)

local color8 = Color3.fromRGB(255, 186, 214)

local v = { size = 9, color = Color3.fromRGB(220, 224, 236) }

local NinjaViews = {}
NinjaViews.__index = NinjaViews

local function poofSound(): string -- 4 equivalent calls inferred from this helper
	if Sounds.has("NinjaPoof") then
		return "NinjaPoof"
	end

	return "Substitution"
end

function NinjaViews.new(matchView)
	local object = setmetatable({}, NinjaViews)
	object.matchView = matchView
	object.storms = {}
	object.hops = {}
	object.decoys = {}
	object.cutList = {}
	object.cutting = {}
	object.reveals = {}
	object.actors = {}
	object.ropes = {}
	object.shadowSteps = {}
	object.hideMood = 0
	object.hideOn = false
	object.shapePool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(v.size, v.size),
			Rotation = 45,
			BackgroundColor3 = v.color,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = matchView.view.layers.Projectiles
		}, { Create("UIStroke", { Color = Color3.fromRGB(24, 20, 37), Thickness = 1 }) })
	end)

	return object
end

function NinjaViews:visual(p: string, p2: string, value: number?)
	local pixel = self.matchView.pixel
	local sprite

	if pixel and pixel.fx then
		sprite = pixel.sprites:get(p)
	else
		sprite = nil
	end

	if not sprite then
		local v2 = self.shapePool:acquire()
		return {
			set = function(p3: number, p4: number)
				v2.Position = UDim2.fromScale(p3, p4)
			end,
			frame = function(_: number) end,
			release = function()
				self.shapePool:release(v2)
			end
		}
	end

	local sprites = pixel.sprites
	local poolFor = pixel.fx:poolFor(p2, `ninja{p2}`)
	local v2 = poolFor:acquire()
	v2.holder.ZIndex = value or 3
	v2.holder.Rotation = 0
	v2.slot.label.ImageColor3 = Color3.new(1, 1, 1)
	v2.slot.label.ImageTransparency = 0
	Sprites.reset(v2.slot)
	sprites:apply(v2.slot, sprite, 1)
	return {
		sprite = sprite,
		set = function(p3: number, p4: number)
			v2.holder.Position = UDim2.fromScale(sprites:snap(p3), sprites:snap(p4))
		end,
		frame = function(p3: number)
			sprites:apply(v2.slot, sprite, p3)
		end,
		release = function()
			poolFor:release(v2)
		end
	}
end

function NinjaViews:puff(p: string, p2: number, p3: number, value: number?, color9: Color3?, value2: number?)
	local pixel = self.matchView.pixel

	if pixel and pixel.fx and pixel.fx:play(p, p2, p3, {
		scale = value or 1
	}) then
		return
	end

	self.matchView.effects:puff(p2, p3, 26 * (value or 1) * (value2 or 1), color9 or color2, 0.4)
end

function NinjaViews:positionOf(p: number)
	return self.matchView:shooterPosition(p)
end

function NinjaViews:storm(data)
	local matchView = self.matchView
	local total = 0

	for _, storm in self.storms do
		total += #storm.entries
	end

	local v2 = data.big and "fx_proj_star_big" or "fx_storm_star"
	local entries = {}

	for _ = 1, math.min(data.stars, 48 - total) do
		table.insert(entries, self:visual(v2, "Projectiles", 4))
	end

	table.insert(self.storms, {
		slot = data.slot,
		start = matchView.time,
		time = data.time,
		radius = data.radius,
		stars = data.stars,
		phase = data.phase,
		entries = entries,
		grow = data.grow or 1,
		turns = data.turns or 1
	})

	local position, v3 = self:positionOf(data.slot)
	Sounds.play("ShurikenStorm", not position and 0.5 or matchView:volumeAt(position, v3))
end

function NinjaViews:starHop(p)
	if #self.hops >= 24 or #p.points < 4 then
		return
	end

	local gearDefFor = self.matchView:gearDefFor(p.slot, "ShurikenStorm")
	local bigStars = gearDefFor and gearDefFor.mastery and gearDefFor.mastery.bigStars
	table.insert(self.hops, {
		points = p.points,
		start = self.matchView.time,
		entry = self:visual(bigStars and "fx_proj_star_big" or "fx_storm_star", "Projectiles", 4),
		reached = 1
	})
end

function NinjaViews:decoy(data)
	local matchView = self.matchView

	if data.toX ~= data.x or data.toY ~= data.y then
		if data.slot == matchView.slot then
			matchView.localPlayer:setPosition(data.toX, data.toY)
		else
			local view = matchView.players:getView(data.slot)

			if view and view.ready then
				local toX = data.toX
				local toY = data.toY
				view.x = toX
				view.y = toY
				local toX2 = data.toX
				local toY2 = data.toY
				local toX3 = data.toX
				local toY3 = data.toY
				view.fromX = toX2
				view.fromY = toY2
				view.toX = toX3
				view.toY = toY3
			end
		end
	end

	self:puff("fx_blink", data.toX, data.toY - 18)
	self:puff("fx_decoy_poof", data.x, data.y)

	if data.slot == matchView.slot then
		matchView:shake(3)
	end

	self.reveals[data.slot] = matchView.time + data.hide

	if #self.decoys >= 8 then
		table.remove(self.decoys, 1).entry.release()
	end

	local visual = self:visual("fx_decoy", "Structures", 6)
	visual.set(data.x, data.y)
	table.insert(self.decoys, {
		entry = visual,
		untilTime = matchView.time + data.life,
		x = data.x,
		y = data.y,
		radius = data.radius
	})

	if data.twinX then
		if #self.decoys >= 8 then
			table.remove(self.decoys, 1).entry.release()
		end

		local visual2 = self:visual("fx_decoy", "Structures", 6)
		visual2.set(data.twinX, data.twinY)
		table.insert(self.decoys, {
			entry = visual2,
			untilTime = matchView.time + data.life,
			x = data.twinX,
			y = data.twinY,
			radius = data.radius
		})

		self:puff("fx_decoy_poof", data.twinX, data.twinY)
	end

	if data.swap then
		self:dropRope(data.slot)
		self.ropes[data.slot] = {
			untilTime = matchView.time + data.swap,
			x = data.x,
			y = data.y,
			pieces = {}
		}

		if data.slot == matchView.slot then
			matchView.swapBackUntil = matchView.time + data.swap
		end
	end

	Sounds.play(poofSound(), matchView:volumeAt(data.x, data.y)) -- inferred equivalent call
end

function NinjaViews:dropRope(p: number)
	local rope = self.ropes[p]

	if rope then
		for _, piece in rope.pieces do
			piece.release()
		end

		self.ropes[p] = nil
	end
end

function NinjaViews:updateRope(p: number, data, p2: number)
	local position, v2 = self:positionOf(p)

	if not position then
		return
	end

	local x = data.x
	local v3 = data.y - 9
	local v4 = position - x
	local v5 = v2 - 9 - v3
	local v6 = math.clamp(math.floor(math.sqrt(v4 * v4 + v5 * v5) / 14), 1, 24)
	local pieces = data.pieces

	while #pieces < v6 do
		table.insert(pieces, self:visual("fx_shadow_rope", "Aura", 5))
	end

	while v6 < #pieces do
		table.remove(pieces).release()
	end

	local v7 = math.floor(p2 * 8) % 2 + 1

	for k, piece in pieces do
		local v8 = (k - 0.5) / v6
		piece.set(x + v4 * v8, v3 + v5 * v8)
		piece.frame(v7)
	end
end

function NinjaViews:unhide(p: number)
	if not self.reveals[p] then
		return
	end

	self.reveals[p] = nil
	local matchView = self.matchView
	local position, v2 = self:positionOf(p)

	if position then
		self:puff("fx_blink", position, v2 - 18)
		Sounds.play(poofSound(), matchView:volumeAt(position, v2) * 0.7, 1.1) -- inferred equivalent call
	end
end

function NinjaViews:shadowSwap(data)
	local matchView = self.matchView

	if data.slot == matchView.slot then
		matchView.localPlayer:setPosition(data.toX, data.toY)
		matchView.swapBackUntil = nil
	else
		local view = matchView.players:getView(data.slot)

		if view and view.ready then
			local toX = data.toX
			local toY = data.toY
			view.x = toX
			view.y = toY
			local toX2 = data.toX
			local toY2 = data.toY
			local toX3 = data.toX
			local toY3 = data.toY
			view.fromX = toX2
			view.fromY = toY2
			view.toX = toX3
			view.toY = toY3
		end
	end

	self:dropRope(data.slot)
	self:puff("fx_blink", data.x, data.y - 18)
	self:puff("fx_blink", data.toX, data.toY - 18)
	local v2 = 1600
	local v3 = nil

	for k, decoy in self.decoys do
		local v4 = (decoy.x - data.toX) ^ 2 + (decoy.y - data.toY) ^ 2

		if not (v4 <= v2) then
			continue
		end

		v3 = k
		v2 = v4
	end

	if v3 then
		table.remove(self.decoys, v3).entry.release()
	end

	self:puff("fx_decoy_poof", data.toX, data.toY)
	matchView.effects:ring(data.toX, data.toY, data.radius * 1.2, color2)
	matchView.effects:burst(data.toX, data.toY - 18, data.radius * 0.4, Color3.fromRGB(120, 90, 200))

	if data.slot == matchView.slot then
		matchView:shake(6)
	end

	Sounds.play(poofSound(), matchView:volumeAt(data.toX, data.toY), 0.85) -- inferred equivalent call
end

function NinjaViews.shadowStep(p, p2: number, p3: number)
	p.shadowSteps[p2] = p.matchView.time + p3
end

function NinjaViews.execution(p, p2)
	local matchView = p.matchView
	local fx = matchView.pixel and matchView.pixel.fx
	local points = p2.points or {}

	for i = 1, #points - 1, 2 do
		local point = points[i]
		local v2 = points[i + 1] - 18

		if not (fx and fx:play("fx_slash_heavy", point, v2, {
			z = 7,
			flipped = math.random() < 0.5
		})) then
			matchView.effects:sparks(point, v2, math.random() * 3.141592653589793 * 2, color7, 5)
		end

		matchView.effects:burst(point, v2, 14, color7)
	end
end

function NinjaViews:isCutting(p: number): boolean
	local v2 = self.cutting[p]
	return v2 ~= nil and self.matchView.time < v2
end

function NinjaViews:actorsOf(p: number, p2: number)
	local players = self.matchView.players
	local view = players:getView(p)

	if not view then
		return nil
	end

	local actor = self.actors[p]
	local look = view.character.look

	if actor and not (#actor < p2 + 1) then
		for _, v2 in actor do
			if v2.look ~= look then
				v2:setLook(look)
			end
		end

		return actor
	else
		local characters = actor or {}

		for i = #characters + 1, p2 + 1 do
			local character = players.Character.new(players.layer, look, 76)
			character.root.Visible = false

			if i > 1 then
				character:setTint(color3)
			end

			characters[i] = character
		end

		self.actors[p] = characters
		return characters
	end
end

function NinjaViews:cuts(data)
	local matchView = self.matchView
	local time = matchView.time
	self.cutting[data.slot] = time + data.time

	if #self.cutList >= 4 then
		return
	end

	local clones = data.clones or 4
	local v2 = #data.ids - data.mine
	local v3 = math.max(data.gap, data.time - 0.1)
	local schedule = {}

	for k, id in data.ids do
		if k <= data.mine then
			table.insert(schedule, {
				at = time + (k - 1) * data.gap,
				id = id,
				actor = 1
			})
		else
			local v4 = k - data.mine - 1
			table.insert(schedule, {
				at = time + (v4 + 0.5) / math.max(1, v2) * v3,
				id = id,
				actor = v4 % clones + 2
			})
		end
	end

	table.sort(schedule, function(a, b): boolean
		return a.at < b.at
	end)

	local dark = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(6000, 6000),
		BackgroundColor3 = color4,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = matchView.view.layers.Night or matchView.view.layers.Structures
	})

	table.insert(self.cutList, {
		slot = data.slot,
		start = time,
		time = data.time,
		ids = data.ids,
		schedule = schedule,
		actors = self:actorsOf(data.slot, clones),
		last = {},
		dark = dark,
		radius = data.radius,
		dance = data.dance == true
	})

	local position, v4 = self:positionOf(data.slot)

	if position then
		self:puff("fx_blink", position, v4 - 18)
	end

	Sounds.play("ThousandCuts", not position and 0.6 or matchView:volumeAt(position, v4))
end

function NinjaViews:slash(data, p)
	local view = self.matchView.enemies.views[p.id]

	if not view then
		return
	end

	local v2

	if p.actor > 1 then
		v2 = p.actor % 2 == 0 and -1 or 1
	else
		v2 = math.random() < 0.5 and -1 or 1
	end

	local v3 = view.x + v2 * 26
	local v4 = view.y + 2
	data.last[p.actor] = {
		x = v3,
		y = v4,
		facing = -v2,
		enemy = view
	}
	local v5 = data.actors and data.actors[p.actor]

	if v5 then
		Pool.show(v5.root)
		v5.position = nil
		v5:setFacing(-v2)
		v5:setPosition(UDim2.fromScale(v3, v4 + 14))
		v5:setDepth(math.floor(v4 / 4) + 10)
		v5:setPose(self.matchView.players.Character.idlePose(0))
	end

	local matchView = self.matchView
	local effects = matchView.effects
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local v6 = view.y - 18

	if not (fx and fx:play("fx_slash", view.x, v6, {
		flipped = v2 < 0
	})) then
		effects:sparks(view.x, v6, math.random() * 3.141592653589793 * 2, color7, 3)
	end

	if data.dance and fx then
		fx:play("fx_slash", view.x, v6 - 6, {
			flipped = v2 > 0
		})
	end

	effects:burst(view.x, v6, 12, Color3.new(1, 1, 1))
	effects:sparks(view.x, v6, -1.5707963267948966 + v2 * 0.6, color8, 2)

	if fx then
		fx:play("fx_kanji_zan", view.x + v2 * 10, v6 - 34, { z = 6 })

		if Sounds.has("NinjaZan") then
			Sounds.play("NinjaZan", matchView:volumeAt(view.x, view.y))
		end
	end

	if data.slot == matchView.slot then
		matchView:shake(1.5)
	end

	if p.actor == 1 or math.random() < 0.5 then
		Sounds.play("CrescentKatana", matchView:volumeAt(view.x, view.y) * 0.6, 1.15 + math.random() * 0.2)
	end
end

function NinjaViews:finishCut(data)
	local matchView = self.matchView
	local views = matchView.enemies.views
	local effects = matchView.effects
	local pixel = matchView.pixel
	local fx = pixel and pixel.fx
	local count = 0

	for _, id in data.ids do
		local view = views[id]

		if view and data.dance and fx and count < 16 then
			count += 1
			fx:play("fx_cuts_x", view.x, view.y - 16, { z = 7 })
		end

		if not view then
			continue
		end

		if not (fx and fx:play("fx_cuts_burst", view.x, view.y - 16, { scale = 3 })) then
			effects:burst(view.x, view.y - 16, 34, color5)
		end

		effects:burst(view.x, view.y - 16, 22, Color3.new(1, 1, 1))
		effects:sparks(view.x, view.y - 16, -1.5707963267948966, color8, 4)
	end

	local position, v2 = self:positionOf(data.slot)

	if position then
		Sounds.play("KatanaBig", matchView:volumeAt(position, v2))
		effects:ring(position, v2, data.radius * 3, color5)

		if fx then
			fx:play("fx_kanji_senzan", position, v2 - 90, { scale = 2, z = 8 })

			if Sounds.has("NinjaKanji") then
				Sounds.play("NinjaKanji", matchView:volumeAt(position, v2))
			end
		end
	end

	for _, v3 in data.actors or {} do
		Pool.hide(v3.root)
	end

	data.dark:Destroy()
	matchView:shake(data.slot == matchView.slot and 9 or 3.6)
end

function NinjaViews:updateHideMood(p: number)
	local matchView = self.matchView
	local me = matchView.me
	local hideOn

	if self.reveals[matchView.slot] == nil then
		hideOn = false
	else
		hideOn = not (me and me.downed or matchView.over)
	end

	if hideOn ~= self.hideOn then
		self.hideOn = hideOn
		Music.setDuck(hideOn and 0.4 or 1, hideOn and 0.2 or 0.3)
	end

	local hideMood = self.hideMood
	local hideMood2

	if hideOn then
		hideMood2 = math.min(1, hideMood + p / 0.2)
	else
		hideMood2 = math.max(0, hideMood - p / 0.3)
	end

	if hideMood2 == self.hideMood and self.hideCover then
		return
	end

	self.hideMood = hideMood2

	if hideMood2 <= 0 and not self.hideCover then
		return
	end

	if not self.hideCover then
		local gameGui = matchView.view.gameGui
		self.hideCover = Create("Frame", {
			Name = "NinjaHideCover",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color6,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = gameGui
		})

		self.hideEdge = Fx.vignette(gameGui, 1, 4)
		self.hideEdge.Name = "NinjaHideEdge"
		self.hideEdge.ImageColor3 = color6
	end

	local v2 = hideMood2 * hideMood2 * (3 - 2 * hideMood2)
	self.hideCover.BackgroundTransparency = 1 - 0.22 * v2
	self.hideEdge.ImageTransparency = 1 - 0.6 * v2
end

function NinjaViews:update(p: number)
	local matchView = self.matchView
	local time = matchView.time
	self:updateHideMood(p)

	for i = #self.storms, 1, -1 do
		local storm = self.storms[i]
		local v2 = (time - storm.start) / storm.time
		local position, v3 = self:positionOf(storm.slot)

		if v2 >= 1 or not position then
			for _, entry in storm.entries do
				entry.release()
			end

			table.remove(self.storms, i)
		else
			local v4 = v2 * 3.141592653589793 * 2 * storm.turns
			local v5 = storm.radius * (1 + (storm.grow - 1) * v2)
			local v6 = math.floor(time * 16) % 2 + 1

			for k, entry in storm.entries do
				local v7 = storm.phase + (k - 1) / storm.stars * 3.141592653589793 * 2 + v4
				entry.set(position + math.cos(v7) * v5, v3 + math.sin(v7) * v5 - 20)
				entry.frame(v6)
			end
		end
	end

	for i = #self.hops, 1, -1 do
		local hop = self.hops[i]
		local points = hop.points
		local v2 = #points / 2 - 1
		local v3 = (time - hop.start) / 0.07

		if v2 <= v3 then
			hop.entry.release()
			table.remove(self.hops, i)
		else
			local v4 = math.floor(v3)
			local v5 = v3 - v4
			local point = points[v4 * 2 + 1]
			local point2 = points[v4 * 2 + 2]
			local point3 = points[v4 * 2 + 3]
			local point4 = points[v4 * 2 + 4]
			hop.entry.set(point + (point3 - point) * v5, point2 + (point4 - point2) * v5 - 20)
			hop.entry.frame(math.floor(time * 16) % 2 + 1)

			if v4 + 1 > hop.reached then
				hop.reached = v4 + 1
				matchView.effects:sparks(point, point2 - 20, math.random() * 3.141592653589793 * 2, color, 3)
				Sounds.play("PierceDing", matchView:volumeAt(point, point2) * 0.5, v4 * 0.08 + 1.3)
			end
		end
	end

	for i = #self.decoys, 1, -1 do
		local decoy = self.decoys[i]

		if not (decoy.untilTime <= time) then
			continue
		end

		decoy.entry.release()
		table.remove(self.decoys, i)
		self:puff("fx_decoy_poof", decoy.x, decoy.y)
		matchView.effects:ring(decoy.x, decoy.y, decoy.radius, color2)
	end

	for k, rope in self.ropes do
		if rope.untilTime <= time then
			self:dropRope(k)

			if k == matchView.slot then
				matchView.swapBackUntil = nil
			end
		else
			self:updateRope(k, rope, time)
		end
	end

	for k, shadowStep in self.shadowSteps do
		if shadowStep <= time then
			self.shadowSteps[k] = nil
		else
			local position, v2 = self:positionOf(k)
			local v3 = self.stepLast and self.stepLast[k]
			self.stepLast = self.stepLast or {}

			if position and (not v3 or v3.at <= time) then
				if v3 and math.abs(v3.x - position) + math.abs(v3.y - v2) > 2 then
					matchView.dashViews:ghost(k)
				end

				self.stepLast[k] = {
					x = position,
					y = v2,
					at = time + 0.1
				}
			end
		end
	end

	for k, reveal in self.reveals do
		if not (reveal <= time) then
			continue
		end

		self.reveals[k] = nil
		local position, v2 = self:positionOf(k)

		if not position or self:isCutting(k) then
			continue
		end

		local fx = matchView.pixel and matchView.pixel.fx

		if not (fx and fx:play("fx_blink_small", position, v2 - 18)) then
			self:puff("fx_blink", position, v2 - 18, 1, nil, 0.7)
		end

		Sounds.play(poofSound(), matchView:volumeAt(position, v2) * 0.5, 1.25) -- inferred equivalent call
	end

	for i = #self.cutList, 1, -1 do
		local cut = self.cutList[i]
		local v2 = time - cut.start

		if cut.time <= v2 then
			self:finishCut(cut)
			table.remove(self.cutList, i)
		else
			local v3 = math.min(v2 / 0.2, (cut.time - v2) / 0.2, 1)
			cut.dark.BackgroundTransparency = 1 - v3 * 0.55
			local position, v4 = self:positionOf(cut.slot)

			if position then
				cut.dark.Position = UDim2.fromScale(position, v4)
			end

			local schedule = cut.schedule

			while #schedule > 0 and schedule[1].at <= time do
				self:slash(cut, table.remove(schedule, 1))
			end

			for k, v5 in cut.last do
				local v6 = cut.actors and cut.actors[k]
				local enemy = v5.enemy

				if v6 and enemy and matchView.enemies.views[enemy.id] == enemy then
					v6:setPosition(UDim2.fromScale(enemy.x - v5.facing * 26, enemy.y + 16))
				end
			end
		end
	end

	for k, v2 in self.cutting do
		if v2 + 0.5 <= time then
			self.cutting[k] = nil
		end
	end
end

function NinjaViews:destroy()
	if self.hideOn then
		Music.setDuck(1, 0.3)
	end

	if self.hideCover then
		self.hideCover:Destroy()
		self.hideEdge:Destroy()
	end

	for _, actor in self.actors do
		for _, v2 in actor do
			v2:destroy()
		end
	end
end

return NinjaViews