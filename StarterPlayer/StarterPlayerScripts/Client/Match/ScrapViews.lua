local LowEnd = require(script.Parent.Parent.LowEnd)
local Sounds = require(script.Parent.Parent.Sounds)

local color = Color3.fromRGB(170, 170, 178)
local color2 = Color3.fromRGB(255, 220, 90)
local color3 = Color3.fromRGB(150, 150, 150)
local color4 = Color3.fromRGB(214, 190, 140)

local v = { 32, 20, 12 }

local ScrapViews = {}
ScrapViews.__index = ScrapViews

function ScrapViews.new(matchView)
	local self = setmetatable({}, ScrapViews)
	self.matchView = matchView
	self.lunges = {}
	self.lobs = {}
	self.flying = {}
	self.soundAt = -1e999
	return self
end

local function play(p: string, p2: string, p3: number, p4: number?) -- 3 equivalent calls inferred from this helper
	if p3 <= 0.02 then
		return
	end

	if Sounds.has(p) then
		Sounds.play(p, p3)
	else
		Sounds.play(p2, p3, p4)
	end
end

function ScrapViews:figureOf(p: number)
	local view = self.matchView.enemies.views[p]
	return view and view.figure, view
end

function ScrapViews:onLunge(p)
	local figure = self:figureOf(p.id)

	if figure and figure.setAction then
		figure:setAction("dash")
		self.lunges[p.id] = self.matchView.time + p.time
	end
end

function ScrapViews:onLob(data)
	local matchView = self.matchView
	local hazards = matchView.hazards

	if not (hazards:nearScreen(data.x, data.y, 60) or hazards:nearScreen(data.toX, data.toY, 60)) then
		return
	end

	local figure, v2 = self:figureOf(data.id)
	local v3 = 0

	if v2 then
		local v4 = data.toX - v2.x

		if math.abs(v4) > 1 then
			v2.facing = v4 > 0 and 1 or -1

			if figure then
				figure:setFacing(v2.facing)
			end
		end

		if figure and figure.hitDelay and not figure:isAttacking() and figure:playAttack() then
			v3 = math.min(figure:hitDelay(), data.time * 0.5)
		end
	end

	if v3 > 0 then
		table.insert(self.lobs, {
			data = data,
			at = matchView.time + v3,
			flight = data.time - v3
		})
	else
		self:releaseLob(data, data.time)
	end
end

function ScrapViews:releaseLob(data, p: number)
	local matchView = self.matchView
	local figure, v2 = self:figureOf(data.id)
	local v3 = data.x
	local v4 = data.y

	if v2 then
		local v5, v6

		if figure and figure.attackPoint then
			v5, v6 = figure:attackPoint("hand")
		end

		if not v5 then
			v5 = v2.facing * v2.radius * 0.7
			v6 = -v2.radius * 0.8
		end

		v3 = v2.x + v5
		v4 = v2.y + v6
	end

	local flying = self.flying

	for i = #flying, 1, -1 do
		if matchView.time >= flying[i] then
			table.remove(flying, i)
		end
	end

	if #flying >= LowEnd.pick(v[1], v[2], v[3]) and not matchView.hazards:nearMe(data.toX, data.toY, 320) then
		return
	end

	table.insert(flying, matchView.time + p)
	local pixel = matchView.pixel

	if data.skin == "sand" and pixel and pixel.sprites:get("fx_sand_clump") then
		matchView.effects:throw(v3, v4, data.toX, data.toY, p, "sandClump")
	elseif pixel and pixel.sprites:get("fx_bolt_clump") then
		matchView.effects:throw(v3, v4, data.toX, data.toY, p, "boltClump")
	else
		matchView.effects:throw(v3, v4, data.toX, data.toY, p, "grenadeShell", 14)
	end

	local now = os.clock()

	if now - self.soundAt >= 0.08 then
		self.soundAt = now
		play("BoltToss", "Throw", matchView:volumeAt(v3, v4) * 0.5, 1.2) -- inferred equivalent call
	end
end

function ScrapViews:onPlateDrop(data)
	local matchView = self.matchView
	local figure, v2 = self:figureOf(data.id)

	if figure and figure.setAction then
		figure:setAction("bare")
	end

	local pixel = matchView.pixel

	if pixel and pixel.fx then
		local flipped

		if v2 == nil then
			flipped = false
		else
			flipped = v2.facing == -1
		end

		local v3 = data.skin == "sand" and pixel.sprites:get("fx_slab_drop") and "fx_slab_drop" or "fx_plate_drop"

		pixel.fx:play(v3, data.x, data.y + 20, {
			layer = "Marks",
			flipped = flipped,
			life = 6,
			fade = 1
		})
	end

	matchView.effects:sparks(data.x, data.y - 20, -1.5707963267948966, color2, 4)
	matchView.effects:dust(data.x, data.y + 16, 60, color)
	play("PlateDrop", "MetalClang", matchView:volumeAt(data.x, data.y), 0.75) -- inferred equivalent call
end

function ScrapViews.onDumpsterBreak(p, data)
	local matchView = p.matchView
	local pixel = matchView.pixel

	if data.skin == "sand" then
		if not (pixel and pixel.fx and pixel.fx:sandPoof(data.x, data.y, 40)) then
			matchView.effects:burst(data.x, data.y, 50, color4)
		end

		if pixel and pixel.fx then
			pixel.fx:bandageBits(data.x, data.y, 40)
		end
	else
		matchView.effects:burst(data.x, data.y, 50, color3)
		matchView.effects:sparks(data.x, data.y, -1.5707963267948966, color2, 5)
	end

	local volumeAt = matchView:volumeAt(data.x, data.y)
	matchView:shake(4 * volumeAt)
	play("DumpsterBreak", "Break", volumeAt, 0.8) -- inferred equivalent call
end

function ScrapViews:update()
	local time = self.matchView.time
	local lobs = self.lobs

	for i = #lobs, 1, -1 do
		local lob = lobs[i]

		if not (lob.at <= time) then
			continue
		end

		table.remove(lobs, i)
		self:releaseLob(lob.data, lob.flight)
	end

	if not next(self.lunges) then
		return
	end

	for k, lunge in self.lunges do
		if not (lunge <= time) then
			continue
		end

		self.lunges[k] = nil
		local figure = self:figureOf(k)

		if figure and figure.setAction then
			figure:setAction(nil)
		end
	end
end

return ScrapViews