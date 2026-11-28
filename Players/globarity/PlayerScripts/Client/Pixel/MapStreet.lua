local UserInputService = game:GetService("UserInputService")

local Glow = require(script.Parent.Glow)
local MapCity = require(script.Parent.MapCity)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Pool = require(script.Parent.Parent.Util.Pool)
local MapSwitch = require(script.Parent.MapSwitch)
local Sprites = require(script.Parent.Sprites)

local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local color = Color3.fromRGB(110, 255, 140)

local color2 = Color3.fromRGB(255, 90, 170)

local v2 = { 2.5, 6 }
local v3 = { 0.08, 0.06, 0.12, 0.05, 0.4 }

local v4 = { 1, 4 }
local v5 = v and 2 or 4
local color3 = Color3.fromRGB(255, 236, 190)
local v6 = v and 3 or 6
local v7 = { 2.5, 5 }
local v8 = { 70, 110 }
local unit = Vector2.new(1, 0.18).Unit

local color4 = Color3.fromRGB(255, 70, 60)

local MapStreet = {}
MapStreet.__index = MapStreet

local function between(list) -- 8 equivalent calls inferred from this helper
	return list[1] + math.random() * (list[2] - list[1])
end

local function numbered(points, p: string)
	local result = {}

	while points and points[`{p}{#result + 1}`] do
		table.insert(result, points[`{p}{#result + 1}`])
	end

	return result
end

function MapStreet.new(pixelMap)
	local sprites = pixelMap.sprites
	local map = pixelMap.map
	local v9 = sprites:get(`map_{map.id}_street`)

	if MapSwitch.off(map.id) or not v9 then
		return MapCity.new(pixelMap)
	end

	local object = setmetatable({}, MapStreet)
	object.pixelMap = pixelMap
	object.sprites = sprites
	object.matchView = pixelMap.matchView
	object.time = 0
	local view = object.matchView.view

	local streetFar = Instance.new("Frame")
	streetFar.Name = "StreetFar"
	streetFar.Size = UDim2.fromScale(1, 1)
	streetFar.BackgroundTransparency = 1
	streetFar.Position = object.matchView.farPosition or UDim2.new()
	streetFar.Parent = view:underWorld()
	object.far = streetFar
	object.matchView.underFar = streetFar
	pixelMap:place(streetFar, `map_{map.id}_street`, pixelMap.left, pixelMap.top, 1)
	object.city = MapCity.new(pixelMap, streetFar)

	if pixelMap.night and sprites:get(`map_{map.id}_street_lights`) then
		pixelMap:place(streetFar, `map_{map.id}_street_lights`, pixelMap.left, pixelMap.top, 3)
	end

	local unit2 = sprites.unit
	local points = v9.points or {}

	local mapSignHotel = sprites:get("map_sign_hotel")

	if mapSignHotel and points.hotel then
		local place = pixelMap:place(
			streetFar,
			"map_sign_hotel",
			pixelMap.left + points.hotel[1] * unit2,
			pixelMap.top + points.hotel[2] * unit2,
			2
		)
		local frame = mapSignHotel.frames[1]
		Glow.attach(
			place.label.Parent,
			"roofNeon",
			30,
			color2,
			frame[3] / 2 - mapSignHotel.anchor[1],
			frame[4] / 2 - mapSignHotel.anchor[2]
		)

		object.sign = {
			slot = place,
			sprite = mapSignHotel,
			step = 0,
			at = between(v2), -- inferred equivalent call
			frame = 1
		}
	end

	local mapCar = sprites:get("map_car")
	object.cars = {}

	if mapCar then
		for k, path in numbered(points, "car") do
			if v5 < k or #path < 2 then
				break
			end

			local holder = sprites:holder(streetFar, 2)
			local slot = Sprites.slot(holder, 1)
			local owner = { glow = Glow.label(holder, 0) }
			local cars = object.cars
			local v10 = {
				holder = holder,
				slot = slot,
				owner = owner,
				path = path,
				leg = 1,
				along = 0,
				restUntil = between(v4) * (k - 1), -- inferred equivalent call
				hidden = true
			}
			table.insert(cars, v10)

			Pool.hide(holder)
		end
	end

	object.car = mapCar

	object.beacons = {}
	local beaconTile = points.beaconTile

	if points.beacons and beaconTile then
		local frame = v9.frames[1]
		local v10 = frame[3]
		local v11 = frame[4]
		local beacons = sprites:holder(streetFar, 2)
		beacons.Name = "Beacons"
		beacons.Position = UDim2.fromScale(sprites:snap(pixelMap.left), sprites:snap(pixelMap.top))

		for i = math.floor(-240 / beaconTile), math.floor((v10 + 240) / beaconTile) do
			for j = math.floor(-240 / beaconTile), math.floor((v11 + 240) / beaconTile) do
				for k, beacon in points.beacons do
					local ax = i * beaconTile + beacon[1] + 0.5
					local ay = j * beaconTile + beacon[2] + 0.5

					if not (ax < -240 or v10 + 240 < ax or ay < -240 or v11 + 240 < ay) then
						table.insert(object.beacons, {
							owner = { glow = Glow.label(beacons, 0) },
							ax = ax,
							ay = ay,
							x = pixelMap.left + ax * unit2,
							y = pixelMap.top + ay * unit2,
							phase = ((k - 1) / #points.beacons + (i * 0.37 + j * 0.61) % 1) * 1.7999999999999998
						})
					end
				end
			end
		end
	end

	local mapHeliLamp = sprites:get("map_heli_lamp")
	local decorHelipad = sprites:get("decor_Helipad")
	object.pads = {}

	if mapHeliLamp and decorHelipad and decorHelipad.points and decorHelipad.points.lights then
		for _, v10 in map.decor or {} do
			if v10.kind ~= "Helipad" then
				continue
			end

			local holder = sprites:holder(pixelMap.layers.Aura, 2)
			holder.Position = UDim2.fromScale(sprites:snap(v10.x), sprites:snap(v10.y))
			local lamps = {}

			for k, light in decorHelipad.points.lights do
				local slot = Sprites.slot(holder, 1)
				sprites:apply(
					slot,
					mapHeliLamp,
					1,
					false,
					1,
					light[1] - decorHelipad.anchor[1],
					light[2] - decorHelipad.anchor[2]
				)
				lamps[k] = { slot = slot, point = light, frame = 1 }
			end

			local owner = { glow = Glow.label(holder, 0) }
			table.insert(object.pads, {
				holder = holder,
				lamps = lamps,
				owner = owner,
				head = 0,
				anchor = decorHelipad.anchor
			})
		end
	end

	object.lamp = mapHeliLamp

	local mapWindsock = sprites:get("map_windsock")
	local v10 = sprites:get(`map_{map.id}_floor`)
	local windsock = v10 and v10.points and v10.points.windsock

	if mapWindsock and windsock then
		local v11 = pixelMap.left + windsock[1] * unit2
		local v12 = pixelMap.top + windsock[2] * unit2
		local v13 = math.floor(v12 / 4) + 100
		local v14 = 1e999

		for _, v15 in map.props do
			if v15.kind ~= "AirCon" then
				continue
			end

			local v16 = v15.x - v11
			local v17 = v15.y - v12
			local v18 = v16 * v16 + v17 * v17

			if not (v18 < v14) then
				continue
			end

			v13 = math.floor((v15.y + v15.h / 2) / 4) + 100 + 1
			v14 = v18
		end

		object.sock = {
			slot = pixelMap:place(pixelMap.layers.Structures, "map_windsock", v11, v12, v13),
			sprite = mapWindsock
		}
	end

	object.paperSprite = sprites:get("map_paper")
	object.papers = {}
	object.paperAt = between(v7) -- inferred equivalent call
	return object
end

function MapStreet:updateSign(p: number)
	local sign = self.sign
	sign.at -= p

	if sign.at > 0 then
		return
	end

	sign.step += 1
	local frame

	if sign.step > #v3 then
		sign.step = 0
		sign.at = between(v2) -- inferred equivalent call
		frame = 1
	else
		sign.at = v3[sign.step]
		frame = sign.step % 2 == 1 and 2 or 1
	end

	if frame ~= sign.frame then
		sign.frame = frame
		self.sprites:apply(sign.slot, sign.sprite, frame)
	end
end

function MapStreet:updateCar(state, p: number)
	local sprites = self.sprites

	if state.restUntil > 0 then
		state.restUntil -= p

		if state.restUntil > 0 then
			return
		end

		state.leg = 1
		state.along = 0
	end

	local path = state.path
	local v9 = path[state.leg]
	local v10 = path[state.leg + 1]
	local v11 = v10[1] - v9[1]
	local v12 = v10[2] - v9[2]
	local v13 = math.max(0.001, (math.sqrt(v11 * v11 + v12 * v12)))
	state.along += p * 46

	while v13 <= state.along do
		state.along -= v13
		state.leg += 1

		if state.leg >= #path then
			state.restUntil = between(v4) -- inferred equivalent call
			state.hidden = true
			state.frame = nil
			Pool.hide(state.holder)
			Glow.off(state.owner)
			return
		else
			v9 = path[state.leg]
			local v14 = path[state.leg + 1]
			v11 = v14[1] - v9[1]
			v12 = v14[2] - v9[2]
			v13 = math.max(0.001, (math.sqrt(v11 * v11 + v12 * v12)))
		end
	end

	local v14 = state.along / v13
	local v15 = v9[1] + v11 * v14
	local v16 = v9[2] + v12 * v14
	local pixelMap = self.pixelMap
	state.holder.Position = UDim2.fromScale(
		sprites:snap(pixelMap.left + v15 * sprites.unit),
		sprites:snap(pixelMap.top + v16 * sprites.unit)
	)
	local count = #self.car.frames
	local frame

	if math.abs(v12) >= math.abs(v11) or count < 4 then
		frame = v12 < 0 and 1 or 2
	else
		frame = v11 < 0 and 3 or 4
	end

	if frame ~= state.frame then
		state.frame = frame
		sprites:apply(state.slot, self.car, (math.min(frame, count)))

		if Glow.take(state.owner, "roofCar") then
			local v17 = self.car.points and self.car.points[`lights{frame}`]
			local v18 = v11 / v13 * 4
			local v19 = v12 / v13 * 4

			if v17 and #v17 > 0 then
				local total = 0
				local total2 = 0

				for _, v20 in v17 do
					total += v20[1] + 0.5 - self.car.anchor[1]
					total2 += v20[2] + 0.5 - self.car.anchor[2]
				end

				v18 = total / #v17
				v19 = total2 / #v17
			end

			Glow.round(state.owner, 11, color3, v18, v19)
		end
	end

	if state.hidden then
		state.hidden = false
		Pool.show(state.holder)
	end
end

function MapStreet:updatePads()
	local v9 = math.floor(self.time / 0.09)

	for _, pad in self.pads do
		local count = #pad.lamps
		local head = v9 % count + 1

		if head == pad.head then
			continue
		end

		pad.head = head

		for k, lamp in pad.lamps do
			local v10 = (head - k) % count
			local frame = v10 == 0 and 3 or v10 <= 2 and 2 or 1

			if frame == lamp.frame then
				continue
			end

			lamp.frame = frame
			local point = lamp.point
			self.sprites:apply(
				lamp.slot,
				self.lamp,
				math.min(frame, #self.lamp.frames),
				false,
				1,
				point[1] - pad.anchor[1],
				point[2] - pad.anchor[2]
			)
		end

		if not Glow.take(pad.owner, "roofLamp") then
			continue
		end

		local point = pad.lamps[head].point
		Glow.round(pad.owner, 12, color, point[1] + 0.5 - pad.anchor[1], point[2] + 0.5 - pad.anchor[2])
	end
end

function MapStreet:updateBeacons()
	local view = self.matchView.view
	local visibleSize, v9 = view:getVisibleSize()
	local v10 = visibleSize / 2 + 20
	local v11 = v9 / 2 + 20
	local position = self.far.Position
	local v12 = view.cameraX - position.X.Scale - v10
	local v13 = view.cameraY - position.Y.Scale - v11
	local v14 = v12 + v10 * 2
	local v15 = v13 + v11 * 2

	local pixelMap = self.pixelMap

	for _, beacon in self.beacons do
		local on = v12 <= beacon.x
			and beacon.x <= v14
			and v13 <= beacon.y
			and beacon.y <= v15
			and (self.time + beacon.phase) % 1.7999999999999998 < 0.6
			and pixelMap:at(
				math.floor((beacon.x + position.X.Scale - pixelMap.left) / pixelMap.size),
				(math.floor((beacon.y + position.Y.Scale - pixelMap.top) / pixelMap.size))
			) == "~"

		if on == beacon.on then
			continue
		end

		beacon.on = on

		if on and Glow.take(beacon.owner, "roofBeacon") then
			Glow.round(beacon.owner, 9, color4, beacon.ax, beacon.ay)
		else
			beacon.on = false
			Glow.off(beacon.owner)
		end
	end
end

function MapStreet:updatePapers(p: number)
	local paperSprite = self.paperSprite
	local sprites = self.sprites
	local view = self.matchView.view
	local visibleSize, v9 = view:getVisibleSize()
	self.paperAt -= p

	if self.paperAt <= 0 and #self.papers < v6 then
		self.paperAt = between(v7) -- inferred equivalent call
		local holder = sprites:holder(self.pixelMap.layers.Projectiles, 1)
		local slot = Sprites.slot(holder, 1)
		local v10 = view.cameraX - visibleSize / 2 - 20
		local v11 = view.cameraY + (math.random() - 0.5) * v9 * 0.8
		local papers = self.papers
		local v12 = {
			holder = holder,
			slot = slot,
			x = v10,
			y = v11,
			speed = between(v8), -- inferred equivalent call
			phase = math.random() * 3.141592653589793 * 2,
			age = 0
		}
		table.insert(papers, v12)
	end

	for i = #self.papers, 1, -1 do
		local paper = self.papers[i]
		paper.age += p
		paper.x += unit.X * paper.speed * p
		paper.y += unit.Y * paper.speed * p

		if paper.x > view.cameraX + visibleSize / 2 + 40 or paper.age > 20 then
			paper.holder:Destroy()
			table.remove(self.papers, i)
		else
			local v10 = math.sin(paper.age * 2.4 + paper.phase) * 10
			paper.holder.Position = UDim2.fromScale(sprites:snap(paper.x), sprites:snap(paper.y + v10))
			local frame = math.floor(paper.age * Sprites.fps(paperSprite, nil, 8)) % #paperSprite.frames + 1

			if frame ~= paper.frame then
				paper.frame = frame
				sprites:apply(paper.slot, paperSprite, frame)
			end
		end
	end
end

function MapStreet:freeze()
	self.still = true

	for _, car in self.cars do
		if not car.hidden then
			car.hidden = true
			car.frame = nil
			Pool.hide(car.holder)
		end

		Glow.off(car.owner)
		car.restUntil = 1e999
	end

	for _, paper in self.papers do
		paper.holder:Destroy()
	end

	table.clear(self.papers)

	for _, beacon in self.beacons do
		beacon.on = false
		Glow.off(beacon.owner)
	end

	for _, pad in self.pads do
		Glow.off(pad.owner)
	end
end

function MapStreet:update(p: number, _: number, _: number)
	if LowEnd.low() then
		if not self.still then
			self:freeze()
		end
	else
		if self.still then
			self.still = false

			for k, car in self.cars do
				car.restUntil = between(v4) * k -- inferred equivalent call
			end
		end

		self.time += p

		if self.sign then
			self:updateSign(p)
		end

		for _, car in self.cars do
			self:updateCar(car, p)
		end

		if #self.beacons > 0 then
			self:updateBeacons()
		end

		if #self.pads > 0 then
			self:updatePads()
		end

		local sock = self.sock

		if sock then
			local frame = math.floor(self.time * Sprites.fps(sock.sprite, nil, 6)) % #sock.sprite.frames + 1

			if frame ~= sock.frame then
				sock.frame = frame
				self.sprites:apply(sock.slot, sock.sprite, frame)
			end
		end

		if self.paperSprite then
			self:updatePapers(p)
		end
	end
end

return MapStreet