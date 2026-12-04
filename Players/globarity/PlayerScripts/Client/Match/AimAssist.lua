local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local PixelBodies = require(ReplicatedStorage.Shared.Defs.PixelBodies)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local SnapLerp = require(script.Parent.Parent.Util.SnapLerp)

local function isCharmed(enemies, p): boolean -- 4 equivalent calls inferred from this helper
	local isCharmed2 = enemies.isCharmed
	return isCharmed2 ~= nil and isCharmed2(enemies, p) == true
end

local function angleDifference(p: number, p2: number) -- 1 equivalent call inferred from this helper
	return (math.abs((p - p2 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793))
end

local function leadPoint(p, p2: number, p3: number, p4: number?)
	if not p4 or p4 <= 0 then
		return p.x, p.y
	end

	local v, v2, v3 = SnapLerp.lead(p)
	local v4 = math.sqrt(v * v + v2 * v2)

	if v4 > 200 then
		v = v / v4 * 200
		v2 = v2 / v4 * 200
	end

	local v5 = p.x - p2
	local v6 = p.y - p3
	local v7 = math.min(0.5, math.sqrt(v5 * v5 + v6 * v6) / p4 + v3)
	return p.x + v * v7, p.y + v2 * v7
end

local AimAssist = {}

function AimAssist.angleTo(p, p2: number, p3: number, p4)
	local v, v2 = leadPoint(p, p2, p3, Guns.bulletSpeed(p4))

	local def = p.def
	local v3 = def and def.hover and PixelBodies[p.typeId]

	if v3 then
		v2 += (v3.top + v3.bottom) / 2 - (p4.muzzleHeight or Player.muzzleHeight)
	end

	return (math.atan2(v2 - p3, v - p2))
end

local function canHit(geometry, p, p2: number, p3: number, x: number, y: number) -- 3 equivalent calls inferred from this helper
	return p.ghost == true or geometry:segmentClear(p2, p3, x, y)
end

function AimAssist:autoTarget(data, p: number, p2: number, p3)
	local enemies = data.enemies
	local views = enemies.views
	local geometry = data.geometry
	local range = p3.range
	local v = self.id and views[self.id]

	if v and isCharmed(enemies, self.id) then -- inferred equivalent call
		v = nil
	end

	local v2

	if v then
		local v3 = v.x - p
		local v4 = v.y - p2
		v2 = math.sqrt(v3 * v3 + v4 * v4)

		if range * 1.1 < v2 then
			v = nil
			v2 = 1e999
		else
			local x = v.x
			local y = v.y

			if p3.ghost ~= true and not geometry:segmentClear(p, p2, x, y) then
				v = nil
				v2 = 1e999
			end
		end
	else
		v2 = 1e999
	end

	local bossViews = data.bossViews

	if v and bossViews and bossViews:aimPriority(v, p, p2) == "later" then
		v = nil
		v2 = 1e999
	end

	local skip = self.skip
	table.clear(skip)
	local v3 = nil
	local v4 = nil
	local v5 = 1e999

	for _ = 1, 6 do
		v5 = range
		v4 = nil

		for k, view in views do
			if skip[k] or isCharmed(enemies, k) then -- inferred equivalent call
				continue
			end

			local v6 = view.x - p
			local v7 = view.y - p2
			local v8 = math.sqrt(v6 * v6 + v7 * v7)

			if v8 < range and bossViews then
				local aimPriority = bossViews:aimPriority(view, p, p2)

				if aimPriority == "later" then
					v3 = v3 or view
					continue
				end

				v8 = aimPriority == "first" and 0 or v8
			end

			if not (v8 < v5) then
				continue
			end

			v4 = view
			v5 = v8
		end

		if not v4 or canHit(geometry, p3, p, p2, v4.x, v4.y) then -- inferred equivalent call
			break
		end

		skip[v4.id] = true
		v4 = nil
	end

	if not v4 and v3 and canHit(geometry, p3, p, p2, v3.x, v3.y) then -- inferred equivalent call
		v4 = v3
	end

	if v then
		if v4 then
			if v5 > 0 and v2 * 0.7 <= v5 then
				v4 = v
			end
		else
			v4 = v
		end
	end

	local id

	if v4 then
		id = v4.id
	end

	self.id = id
	return v4
end

function AimAssist.snap(p, p2: number, p3: number, p4: number, p5)
	local range = p5.range

	local enemies = p.enemies
	local v = 1e999
	local v2 = nil

	for _, view in enemies.views do
		local v3 = view.x - p2
		local v4 = view.y - p3
		local v5 = math.sqrt(v3 * v3 + v4 * v4)

		if not (v5 > 1) or not (v5 <= range) or isCharmed(enemies, view.id) then -- inferred equivalent call
			continue
		end

		local v6 = angleDifference(math.atan2(v4, v3), p4) -- inferred equivalent call

		if not (v6 <= math.atan2(view.radius, v5) + 0.2617993877991494) then
			continue
		end

		local v7 = v6 + v5 * 0.2 / range

		if not (v7 < v) then
			continue
		end

		v2 = view
		v = v7
	end

	if v2 and canHit(p.geometry, p5, p2, p3, v2.x, v2.y) then -- inferred equivalent call
		return v2
	end

	return nil
end

function AimAssist.cluster(p, p2: number, p3: number, p4: number, p5: number)
	local enemies = p.enemies
	local v = {}

	for _, view in enemies.views do
		local v2 = view.x - p2
		local v3 = view.y - p3
		local distance = v2 * v2 + v3 * v3

		if not (distance <= p4 * p4) or isCharmed(enemies, view.id) then -- inferred equivalent call
			continue
		end

		table.insert(v, { view = view, distance = distance })
	end

	if #v == 0 then
		return nil, nil
	end

	table.sort(v, function(a, b): boolean
		return a.distance < b.distance
	end)

	local v2 = p5 * p5
	local v3 = -1
	local v4 = nil

	for i = 1, math.min(#v, 40) do
		local view = v[i].view
		local count = 0

		for _, v5 in v do
			local v6 = v5.view.x - view.x
			local v7 = v5.view.y - view.y

			if v6 * v6 + v7 * v7 <= v2 then
				count += 1
			end
		end

		if not (v3 < count) then
			continue
		end

		v4 = view
		v3 = count
	end

	return v4.x, v4.y
end

return AimAssist