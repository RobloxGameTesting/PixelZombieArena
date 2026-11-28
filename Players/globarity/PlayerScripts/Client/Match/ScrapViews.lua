local Sounds = require(script.Parent.Parent.Sounds)

local color = Color3.fromRGB(170, 170, 178)
local color2 = Color3.fromRGB(255, 220, 90)
local color3 = Color3.fromRGB(150, 150, 150)

local ScrapViews = {}
ScrapViews.__index = ScrapViews

function ScrapViews.new(matchView)
	local self = setmetatable({}, ScrapViews)
	self.matchView = matchView
	self.lunges = {}
	self.lobs = {}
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
	local figure, v = self:figureOf(data.id)
	local v2 = 0

	if v then
		local v3 = data.toX - v.x

		if math.abs(v3) > 1 then
			v.facing = v3 > 0 and 1 or -1

			if figure then
				figure:setFacing(v.facing)
			end
		end

		if figure and figure.hitDelay and not figure:isAttacking() and figure:playAttack() then
			v2 = math.min(figure:hitDelay(), data.time * 0.5)
		end
	end

	if v2 > 0 then
		table.insert(self.lobs, {
			data = data,
			at = matchView.time + v2,
			flight = data.time - v2
		})
	else
		self:releaseLob(data, data.time)
	end
end

function ScrapViews:releaseLob(data, p: number)
	local matchView = self.matchView
	local figure, v = self:figureOf(data.id)
	local v2 = data.x
	local v3 = data.y

	if v then
		local v4, v5

		if figure and figure.attackPoint then
			v4, v5 = figure:attackPoint("hand")
		end

		if not v4 then
			v4 = v.facing * v.radius * 0.7
			v5 = -v.radius * 0.8
		end

		v2 = v.x + v4
		v3 = v.y + v5
	end

	local pixel = matchView.pixel

	if pixel and pixel.sprites:get("fx_bolt_clump") then
		matchView.effects:throw(v2, v3, data.toX, data.toY, p, "boltClump")
	else
		matchView.effects:throw(v2, v3, data.toX, data.toY, p, "grenadeShell", 14)
	end

	play("BoltToss", "Throw", matchView:volumeAt(v2, v3) * 0.5, 1.2) -- inferred equivalent call
end

function ScrapViews:onPlateDrop(data)
	local matchView = self.matchView
	local figure, v = self:figureOf(data.id)

	if figure and figure.setAction then
		figure:setAction("bare")
	end

	local pixel = matchView.pixel

	if pixel and pixel.fx then
		local flipped = v ~= nil and v.facing == -1
		pixel.fx:play("fx_plate_drop", data.x, data.y + 20, {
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

function ScrapViews.onDumpsterBreak(p, p2)
	local matchView = p.matchView
	matchView.effects:burst(p2.x, p2.y, 50, color3)
	matchView.effects:sparks(p2.x, p2.y, -1.5707963267948966, color2, 5)
	local volumeAt = matchView:volumeAt(p2.x, p2.y)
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