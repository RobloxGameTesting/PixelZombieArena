local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)

local color = Color3.fromRGB(235, 64, 52)
local color2 = Color3.fromRGB(150, 136, 118)
local v = { Color3.fromRGB(130, 120, 108), Color3.fromRGB(96, 88, 80), Color3.fromRGB(176, 166, 150) }

local BurrowViews = {}
BurrowViews.__index = BurrowViews

function BurrowViews.new(matchView)
	local self = setmetatable({}, BurrowViews)
	self.matchView = matchView
	self.warns = {}
	self.emerging = {}
	self.digging = {}
	return self
end

local function zoneIdOf(p: number) -- 3 equivalent calls inferred from this helper
	return `burrow{p}`
end

function BurrowViews:art(p: string)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx
	return if fx and fx.sprites:get(p) then fx else nil
end

function BurrowViews:warn(data)
	if
		typeof(data) ~= "table"
		or typeof(data.id) ~= "number"
		or typeof(data.x) ~= "number"
		or typeof(data.y) ~= "number"
	then
		return
	end

	if self.warns[data.id] then
		return
	end

	local matchView = self.matchView
	local delay = math.max(0.05, tonumber(data.time) or 1)
	local r = tonumber(data.r) or 60
	self.warns[data.id] = { x = data.x, y = data.y }
	matchView.hazards:onZone({
		id = zoneIdOf(data.id), -- inferred equivalent call
		x = data.x,
		y = data.y,
		radius = r,
		delay = delay,
		color = color,
		look = "pod",
		enemy = true
	})

	local art = self:art("fx_burrow_heave")

	if art then
		art:play("fx_burrow_heave", data.x, data.y, { layer = "Marks", always = true })
	else
		matchView.effects:summon(data.x, data.y, delay)
	end

	Sounds.play("BurrowRumble", matchView:volumeAt(data.x, data.y))

	if data.slot == matchView.slot then
		Haptics.play("hit", 0.25)
	end
end

function BurrowViews:endWarn(value)
	if typeof(value) ~= "number" then
		return
	end

	self.warns[value] = nil
	self.matchView.hazards:onZoneEnd({ id = zoneIdOf(value) }) -- inferred equivalent call
end

function BurrowViews:up(data)
	if typeof(data) ~= "table" then
		return
	end

	self:endWarn(data.id)
	local matchView = self.matchView
	local x = tonumber(data.x)
	local y = tonumber(data.y)

	if not (x and y) then
		return
	end

	local art = self:art("fx_burrow_burst")

	if art then
		art:play("fx_burrow_burst", x, y, { z = 4, always = true })

		if art.sprites:get("fx_burrow_hole") then
			art:play("fx_burrow_hole", x, y, { layer = "Marks", life = 3, fade = 1 })
		end
	else
		local effects = matchView.effects
		effects:dust(x, y + 4, 110, color2)
		effects:ring(x, y, 60, color2)
		effects:gibs(x, y, v, 6, 0.8)
	end

	local volumeAt = matchView:volumeAt(x, y)
	Sounds.play("BurrowBurst", volumeAt)
	local flag = false

	if typeof(data.hit) == "table" then
		for _, v2 in data.hit do
			if v2 == matchView.slot then
				flag = true
			end
		end
	end

	if flag then
		matchView.staggerUntil = matchView.time + (tonumber(data.stagger) or 0.4)
		Haptics.play("boom", 0.6)
	elseif volumeAt > 0.3 then
		Haptics.play("boom", 0.3 * volumeAt * volumeAt)
	end

	if typeof(data.enemyId) == "number" then
		self.emerging[data.enemyId] = os.clock()
	end
end

function BurrowViews:down(data)
	if typeof(data) ~= "table" or typeof(data.enemyId) ~= "number" then
		return
	end

	local matchView = self.matchView
	local v2 = math.max(0.05, tonumber(data.time) or 0.6)
	self.digging[data.enemyId] = os.clock() + v2 * 0.75
	self.emerging[data.enemyId] = nil
	local enemies = matchView.enemies
	local v3 = enemies and enemies.views[data.enemyId]
	local figure = v3 and v3.figure

	if figure and figure.playClip then
		figure:playClip("dig", true, v2)
	end

	local x = tonumber(data.x)
	local y = tonumber(data.y)

	if x and y then
		local art = self:art("fx_burrow_dig")

		if art then
			art:play("fx_burrow_dig", x, y, { z = 4, always = true })
		else
			matchView.effects:dust(x, y + 4, 70, color2)
		end

		Sounds.play("BurrowDig", matchView:volumeAt(x, y))
	end
end

function BurrowViews.shiftClock(p, p2: number)
	for k, v2 in p.emerging do
		p.emerging[k] = v2 + p2
	end

	for k, v2 in p.digging do
		p.digging[k] = v2 + p2
	end
end

function BurrowViews.goneUnder(p, p2: number): boolean
	local v2 = p.digging[p2]

	if not v2 then
		return false
	end

	p.digging[p2] = nil
	return v2 <= os.clock()
end

function BurrowViews:restore(items)
	if typeof(items) ~= "table" then
		return
	end

	for _, item in items do
		self:warn(item)
	end
end

function BurrowViews.update(data)
	local now = os.clock()
	local enemies = data.matchView.enemies

	for k, v2 in data.emerging do
		local v3 = enemies and enemies.views[k]

		if v3 then
			local figure = v3.figure

			if figure and figure.playClip then
				figure:playClip("emerge", false)
			end

			data.emerging[k] = nil
		elseif now - v2 > 1 then
			data.emerging[k] = nil
		end
	end

	for k, v2 in data.digging do
		if now - v2 > 3 then
			data.digging[k] = nil
		end
	end
end

function BurrowViews.destroy(p)
	for k in p.warns do
		p.matchView.hazards:onZoneEnd({ id = zoneIdOf(k) }) -- inferred equivalent call
	end

	table.clear(p.warns)
end

return BurrowViews