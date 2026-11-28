local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Sounds = require(script.Parent.Parent.Sounds)

local color = Color3.fromRGB(200, 240, 255)

local color2 = Color3.fromRGB(210, 244, 255)

local WinterGunViews = {}
WinterGunViews.__index = WinterGunViews

WinterGunViews.handlers = { Skip = "onSkip" }

function WinterGunViews.new(host)
	local self = setmetatable({}, WinterGunViews)
	self.host = host
	self.skips = {}
	self.glows = {}
	return self
end

function WinterGunViews:fx()
	local pixel = self.host.pixel
	return pixel and pixel.fx
end

function WinterGunViews:volumeAt(p: number, p2: number)
	local host = self.host

	if host.volumeAt then
		return (host:volumeAt(p, p2))
	end

	return 1
end

function WinterGunViews:update(p: number)
	local host = self.host
	local players = host.players

	if players and players.views then
		local localPlayer = host.localPlayer

		for k, view in players.views do
			local gunOfSlot = host:gunOfSlot(k)
			local v = self.glows[k]

			if gunOfSlot and gunOfSlot.cast then
				local cast

				if view.isLocal and localPlayer then
					cast = localPlayer.cast
				else
					if not v then
						v = {}
						self.glows[k] = v
					end

					v.cast = v.cast or Guns.newCast()
					cast = v.cast
					local v2

					if view.firing == true then
						v2 = not view.downed
					else
						v2 = false
					end

					local castStep = Guns.castStep
					local v3

					if view.sheltered then
						v3 = gunOfSlot.cast
					else
						v3 = gunOfSlot.id
					end

					castStep(gunOfSlot, cast, v2, p, v3)
				end

				if view.downed == true or view.hidden == true then
					gunOfSlot = nil
				end

				self:castGlow(k, gunOfSlot, cast, view.x or 0, view.y or 0, view.aim or 0, view.character)
			elseif v then
				self:castGlow(k, nil, nil, 0, 0, 0)
			end
		end

		for k in self.glows do
			if players.views[k] then
				continue
			end

			self:castGlow(k, nil, nil, 0, 0, 0)
			self.glows[k] = nil
		end
	end

	self:updateSkips()
end

function WinterGunViews:castGlow(p: number, data, p2, p3: number, p4: number, p5: number, object)
	local v = self.glows[p]
	local cast = data and data.cast
	local v2

	if cast == nil or p2 == nil or not (p2.charge > 0) then
		v2 = false
	else
		v2 = p2.charge < cast.time
	end

	local v3 = self:fx()

	if v2 then
		if not v then
			v = {}
			self.glows[p] = v
		end

		local v4, v5

		if object and object.muzzleWorld then
			v4, v5 = object:muzzleWorld()
		end

		if not v4 then
			local muzzle = data.muzzle or Player.muzzleDistance
			v4 = p3 + math.cos(p5) * muzzle
			v5 = p4 + (data.muzzleHeight or Player.muzzleHeight) + math.sin(p5) * muzzle
		end

		if v.entry then
			if v3 then
				v3:move(v.entry, v4, v5)
			end
		else
			local entry

			if v3 then
				entry = v3:play("fx_staff_charge", v4, v5, { z = 40, loop = true, always = true })
			end

			v.entry = entry
		end
	else
		if v and v.entry and v3 then
			v3:stop(v.entry)
		end

		if v then
			v.entry = nil
		end
	end
end

function WinterGunViews.onSkip(p, data)
	local n = tonumber(data.n) or 0
	local x = tonumber(data.x)
	local y = tonumber(data.y)
	local a = math.rad(tonumber(data.a) or 0)
	local step = tonumber(data.step) or 120
	local gap = tonumber(data.gap) or 0.09

	if not x or not y or n <= 0 then
		return
	end

	local time = p.host.time

	for i = 1, math.min(n, 4) do
		table.insert(p.skips, {
			at = time + gap * i,
			x = x + math.cos(a) * step * i,
			y = y + math.sin(a) * step * i,
			index = i
		})
	end
end

function WinterGunViews:updateSkips()
	local skips = self.skips

	if #skips == 0 then
		return
	end

	local host = self.host
	local time = host.time
	local v = self:fx()
	local v2 = 1

	while v2 <= #skips do
		local skip = skips[v2]

		if skip.at <= time then
			table.remove(skips, v2)

			if v and v.sprites:get("fx_ice_skip_splash") then
				v:play("fx_ice_skip_splash", skip.x, skip.y, { z = 2 })
			elseif v then
				v:ring(skip.x, skip.y, 30, color, 0.25)
			end

			host.effects:shards(skip.x, skip.y, 16, color)
			Sounds.play("IceShatter", self:volumeAt(skip.x, skip.y) * 0.3, 1.35 + 0.15 * skip.index)
		else
			v2 += 1
		end
	end
end

function WinterGunViews:shatterBurst(p: number, p2: number)
	local host = self.host
	local v = self:fx()

	if v and v.sprites:get("fx_shatterblast_burst") then
		v:play("fx_shatterblast_burst", p, p2, { z = 3 })
	elseif v and v.sprites:get("fx_ice_chunk_break") then
		v:play("fx_ice_chunk_break", p, p2, { z = 3 })
	elseif v then
		v:ring(p, p2, 26, color2, 0.2)
	end

	host.effects:shards(p, p2, 10, color2)
	Sounds.play("IceShatter", self:volumeAt(p, p2) * 0.5, 1.1)
end

function WinterGunViews:destroy()
	local v = self:fx()

	for _, glow in self.glows do
		if glow.entry and v then
			v:stop(glow.entry)
		end
	end

	table.clear(self.glows)
	table.clear(self.skips)
end

return WinterGunViews