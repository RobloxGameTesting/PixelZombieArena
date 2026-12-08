local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local CampArt = require(script.Parent.CampArt)
local Create = require(script.Parent.Parent.UI.Create)
local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.UI.Kit)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local LowEnd = require(script.Parent.Parent.LowEnd)
local MapSwitch = require(script.Parent.Parent.Pixel.MapSwitch)
local Nature = require(script.Parent.Parent.Nature)
local Camp = require(script.Parent.Parent.Pixel.Camp)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Pool = require(script.Parent.Parent.Util.Pool)
local Shapes = require(script.Parent.Parent.Shapes)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)

local v = {
	idle = { 1.6, 2.8 },
	open = { 0.9, 1.5 },
	starting = { 0.3, 0.4 }
}

local v2 = { 4, 7 }
local v3 = { 0.12, 0.1, 0.12 }

local v4 = { 2, 3, 2, 3, 1 }

local outline = Shapes.OUTLINE

local v5 = {
	waste = Color3.fromRGB(128, 112, 92),
	rubble = { Color3.fromRGB(140, 128, 112), Color3.fromRGB(156, 144, 126), Color3.fromRGB(122, 112, 98) },
	road = Color3.fromRGB(80, 80, 84),
	roadLine = Color3.fromRGB(206, 184, 100),
	concrete = Color3.fromRGB(150, 148, 140),
	concreteTop = Color3.fromRGB(178, 176, 168),
	concreteEdge = Color3.fromRGB(110, 108, 102),
	stripeYellow = Color3.fromRGB(222, 182, 52),
	stripeDark = Color3.fromRGB(40, 40, 42),
	fence = Color3.fromRGB(128, 94, 62),
	fenceLight = Color3.fromRGB(154, 118, 80),
	fenceDark = Color3.fromRGB(92, 66, 44),
	shadow = Color3.new(0, 0, 0),
	smoke = Color3.fromRGB(116, 112, 106),
	ember = Color3.fromRGB(255, 170, 70),
	exhaust = Color3.fromRGB(158, 156, 152),
	lampGlow = Color3.fromRGB(255, 226, 150),
	padText = Color3.fromRGB(250, 248, 240),
	padIdle = Color3.fromRGB(236, 236, 228),
	padActive = Color3.fromRGB(96, 220, 112),
	padHard = Color3.fromRGB(236, 74, 62)
}

local vector2 = Vector2.new(248, 470)

local v6 = { 0.6, 0.75, 0.88 }

local PlazaView = {}
PlazaView.__index = PlazaView

local function pick(random, rubble) -- 1 equivalent call inferred from this helper
	return rubble[random:NextInteger(1, #rubble)]
end

local function between(list) -- 3 equivalent calls inferred from this helper
	return list[1] + math.random() * (list[2] - list[1])
end

local function place(p, p2: number, p3: number, p4: number, p5: number, color: Color3, p6) -- 19 equivalent calls inferred from this helper
	return Shapes.rect(p, p2, p3, p4, p5, color, p6)
end

local function part(p, p2: number, p3: number, p4: number, p5: number, lampGlow: Color3, p6) -- 5 equivalent calls inferred from this helper
	return Shapes.rect(p, p2, p3, p4, p5, lampGlow, p6)
end

local function outlined(p: number, items) -- 8 equivalent calls inferred from this helper
	local result = { z = p, stroke = outline, strokeThickness = 1.5 }

	if items then
		for k, item in items do
			result[k] = item
		end
	end

	return result
end

local function label(aura, x: number, p: number, text: string, textSize: number, textColor: Color3, zIndex: number)
	return Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, p),
		Size = UDim2.fromOffset(300, textSize * 2.6),
		BackgroundTransparency = 1,
		FontFace = Style.font.display,
		Text = text,
		TextSize = textSize,
		TextColor3 = textColor,
		TextStrokeTransparency = 0.35,
		LineHeight = 1.1,
		ZIndex = zIndex,
		Parent = aura
	})
end

function PlazaView:drawOutside()
	local shade = self.layers.Shade
	local bounds = Plaza.bounds
	local border = Plaza.border
	local v7 = bounds.minX - 30
	local v8 = bounds.minY - 30
	local v9 = bounds.maxX + 30
	local v10 = bounds.maxY + 30
	local function fill(p: number, p2: number, p3: number, p4: number) -- 5 equivalent calls inferred from this helper
		place(shade, (p + p3) / 2, (p2 + p4) / 2, p3 - p, p4 - p2, v5.waste) -- inferred equivalent call
	end
	fill(v7 - 1600, v8 - 1600, v9 + 1600, v8) -- inferred equivalent call
	fill(v7 - 1600, v10, v9 + 1600, v10 + 1600) -- inferred equivalent call
	fill(v7 - 1600, v8, v7, v10) -- inferred equivalent call
	fill(v9, v8, v9 + 1600, v10) -- inferred equivalent call

	for _, v11 in border.outside do
		fill(v11.minX, v11.minY, v11.maxX, v11.maxY) -- inferred equivalent call
	end

	for _, gate in Plaza.gates do
		place(shade, gate.x, bounds.minY - 600, gate.w - 24, 1200, v5.road, { z = 2 }) -- inferred equivalent call

		for i = 1, 15 do
			place(shade, gate.x, bounds.minY - i * 80, 5, 34, v5.roadLine, { -- inferred equivalent call
				z = 3,
				transparency = 0.45
			})
		end
	end

	local random = Random.new(930)
	local function inCamp(number: number, number2: number): boolean
		for _, area in border.areas do
			if
				area.minX - 60 < number
				and number < area.maxX + 60
				and area.minY - 60 < number2
				and number2 < area.maxY + 60
			then
				return true
			end
		end

		return false
	end

	local count = 0

	for _ = 1, 200 do
		if count >= 60 then
			break
		end

		local number = random:NextNumber(v7 - 300, v9 + 300)
		local number2 = random:NextNumber(v8, v10 + 300)
		local integer = random:NextInteger(14, 44)
		local v11 = integer * random:NextNumber(0.5, 1)

		if inCamp(number, number2) then
			continue
		end

		count += 1
		place(shade, number, number2, integer, v11, pick(random, v5.rubble), outlined(4, { -- inferred equivalent call
			corner = math.floor(v11 * 0.35)
		}))
	end
end

function PlazaView:drawWalls()
	local structures = self.layers.Structures
	local border = Plaza.border

	local minY = Plaza.bounds.minY
	local v7 = minY - 44

	local v8 = { border.topWall.minX }

	for _, gate in Plaza.gates do
		table.insert(v8, gate.x - gate.w / 2)
		table.insert(v8, gate.x + gate.w / 2)
	end

	table.insert(v8, border.topWall.maxX)

	for i = 1, #v8 - 1, 2 do
		local v9 = v8[i]
		local v10 = v8[i + 1]
		local midpoint = (v9 + v10) / 2
		local v11 = v10 - v9
		place(structures, midpoint, v7 - 13.5, v11, 27, v5.concreteTop, outlined(2)) -- inferred equivalent call
		place(structures, midpoint, v7 + 22, v11, 44, v5.concrete, outlined(2)) -- inferred equivalent call
		place(structures, midpoint, minY - 5, v11, 10, v5.concreteEdge, { -- inferred equivalent call
			z = 3,
			transparency = 0.55
		})
		local v12 = math.max(1, (math.floor(v11 / 90)))

		for j = 1, v12 - 1 do
			place(structures, v9 + j * v11 / v12, v7 + 22, 3, 40, v5.concreteEdge, { -- inferred equivalent call
				z = 3,
				transparency = 0.35
			})
		end

		place(structures, midpoint, v7 - 13.5, v11 - 8, 2, v5.stripeDark, { z = 4 }) -- inferred equivalent call

		for j = v9 + 20, v10 - 20, 40 do
			place(structures, j, v7 - 13.5, 4, 12, v5.stripeDark, { z = 4 }) -- inferred equivalent call
		end
	end

	for _, gate in Plaza.gates do
		for _, v9 in { -1, 1 } do
			local v10 = gate.x + v9 * (gate.w / 2 + 6)
			local v11 = v7 - 18
			place(structures, v10, v11 - 8, 18, 16, v5.stripeYellow, outlined(6)) -- inferred equivalent call
			place(structures, v10, (v11 + minY) / 2, 18, minY - v11, v5.stripeDark, outlined(6)) -- inferred equivalent call

			for i = 0, 3 do
				place(structures, v10, v11 + 8 + i * 16, 18, 8, v5.stripeYellow, { z = 7 }) -- inferred equivalent call
			end
		end
	end

	for _, postRow in border.postRows do
		place( -- inferred equivalent call
			structures,
			postRow.x,
			(postRow.fromY + postRow.toY) / 2,
			30,
			postRow.toY - postRow.fromY,
			v5.fenceDark,
			outlined(2) -- inferred equivalent call
		)

		for i = postRow.fromY + 13, postRow.toY - 13, 26 do
			place(structures, postRow.x, i, 24, 22, v5.fence, { z = 3 }) -- inferred equivalent call
			place(structures, postRow.x, i - 11 + 2, 24, 3, v5.fenceLight, { z = 4 }) -- inferred equivalent call
		end
	end

	for _, frontFence in border.frontFences do
		self:frontFence(frontFence.x1, frontFence.x2, frontFence.y)
	end
end

function PlazaView:frontFence(p: number, p2: number, p3: number)
	local group = Shapes.group(self.layers.Players, (p + p2) / 2, p3, Shapes.depth(p3))
	local v7 = p2 - p
	part(group, 0, -17, v7, 34, v5.fenceDark, outlined(1)) -- inferred equivalent call

	for i = -v7 / 2 + 13, v7 / 2 - 13, 26 do
		part(group, i, -19, 22, 32, v5.fence, { z = 2 }) -- inferred equivalent call
		part(group, i, -32, 22, 4, v5.fenceLight, { z = 3 }) -- inferred equivalent call
	end

	part(group, 0, -21.08, v7, 5, v5.fenceDark, outlined(4)) -- inferred equivalent call
end

function PlazaView:drawTruck(data)
	local w = data.w
	local h = data.h
	local pixel = self.pixel
	local v7 = data.x
	local v8 = data.y
	local gate = nil
	local beams = {}

	local lit = nil
	local pipeDx = nil
	local pipeDy = nil
	local v9, exhaustX, exhaustY

	if pixel then
		v7 = pixel:gridX(data.x)
		v8 = pixel:gridY(data.y)
		v9 = Shapes.group(self.layers.Structures, v7, v8, 10)
		local points = pixel:get("camp_Truck").points

		local unit = pixel.sprites.unit
		local v10 = math.round(40 / unit) * unit
		local v11 = math.round(140 / 3 / unit) * unit

		for _, headlight in points.headlights do
			local v12, v13 = pixel:at("camp_Truck", headlight[1], headlight[2])
			local group = Shapes.group(v9, 0, 0, 1)
			group.Position = UDim2.fromOffset(v12, v13)
			group.Size = UDim2.fromOffset(1, 1)

			for k, backgroundTransparency in v6 do
				Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0, -v11 * (k - 1)),
					Size = UDim2.fromScale(v10, v11),
					BackgroundColor3 = v5.lampGlow,
					BackgroundTransparency = backgroundTransparency,
					BorderSizePixel = 0,
					Parent = group
				})
			end

			Glow.attach(group, "campLight", 34, v5.lampGlow)
			table.insert(beams, group)
		end

		local v12 = pixel.sprites:px(6)
		local sprite = pixel:sprite(v9, "camp_Truck_shadow", 1, false, v12, v12)
		sprite.label.ImageColor3 = v5.shadow
		sprite.label.ImageTransparency = 0.55
		pixel:sprite(v9, "camp_Truck", 3)

		if self.life then
			if pixel:get("camp_Truck_lit") then
				lit = pixel:sprite(v9, "camp_Truck_lit", 4)
				lit.label.ImageTransparency = 1
			end

			if points.pipe then
				pipeDx, pipeDy = pixel:at("camp_Truck", points.pipe[1], points.pipe[2])
			end
		end

		if pixel:get("camp_Truck_gate") then
			gate = Shapes.group(self.layers.Players, v7, v8, Shapes.depth(v8 + h / 2))
			pixel:sprite(gate, "camp_Truck_gate", 1)
		end

		local v13, v14 = pixel:at("camp_Truck", points.exhaust[1], points.exhaust[2])
		exhaustX = v7 + v13
		exhaustY = v8 + v14
	else
		v9 = Shapes.group(self.layers.Structures, data.x, data.y, 10)

		for _, v10 in { -1, 1 } do
			table.insert(
				beams,
				part(v9, v10 * w * 0.25, h * -0.474 - 70, 40, 140, v5.lampGlow, {
					transparency = 0.55,
					fade = NumberSequence.new(1, 0.1),
					gradientRotation = 90
				})
			)
		end

		part(v9, 6, 6, w * 0.86, h - 8, v5.shadow, { z = 1, transparency = 0.55 }) -- inferred equivalent call
		Create("ImageLabel", {
			Name = "Truck",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(w, h),
			BackgroundTransparency = 1,
			Image = "rbxassetid://94413931423383",
			ImageRectOffset = Vector2.new(0, 0),
			ImageRectSize = vector2,
			ZIndex = 3,
			Parent = v9
		})

		exhaustX = data.x + w * 0.33
		exhaustY = data.y + h * 0.48
	end

	local v10 = {
		group = v9,
		gate = gate,
		beams = beams,
		x = v7,
		y = v8,
		exhaustX = exhaustX,
		exhaustY = exhaustY,
		state = "Parked",
		timer = 0,
		exhaustTimer = 0,
		zoneState = "Empty",
		passengers = {},
		lit = lit,
		pipeDx = pipeDx,
		pipeDy = pipeDy,
		puffs = { count = 0 },
		puffTimer = math.random() * v.idle[2],
		blinkAt = between(v2), -- inferred equivalent call
		jitterTimer = 0,
		jitterY = 0
	}

	table.insert(self.trucks, v10)
	self.trucksByZone[data.zone] = v10
end

function PlazaView.addFire(p, p2)
	p2.phase = math.random() * 10
	p2.emberTimer = 0
	p2.smokeTimer = 0
	p2.embers = { count = 0 }
	p2.smokes = { count = 0 }
	table.insert(p.fires, p2)
end

local v7 = {
	Truck = function(object, p)
		object:drawTruck(p)
	end
}

local function glowFade(p: number, p2: number)
	local function alphaAt(p3: number)
		local v8 = 0.42 - p3 * 0.38 / 7
		return 1 - math.min(p2, v8 + p)
	end
	local numberSequenceKeypoints = { NumberSequenceKeypoint.new(0, 1 - (math.min)(p2, p + 0.03999999999999998)) }

	for i = 1, 7 do
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(i / 8 - 0.0005, 1 - math.min(p2, 0.42 - (8 - i) * 0.38 / 7 + p))
		)
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(i / 8, 1 - math.min(p2, 0.42 - (8 - i - 1) * 0.38 / 7 + p))
		)
	end

	table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(1, 1 - (math.min)(p2, p + 0.42)))
	return NumberSequence.new(numberSequenceKeypoints)
end

local fade = glowFade(0, 1)
local fade2 = glowFade(0.12, 0.6)

function PlazaView:drawPadGlow(p, p2)
	local pixel = self.pixel
	local unit = pixel.unit
	local frame = p2.frames[1]
	local anchor = p2.anchor or { 0, 0 }
	local v8 = frame[3]
	local v9 = frame[4]
	local v10 = pixel:gridX(p.x) - anchor[1] * unit
	local v11 = pixel:gridY(p.y) - anchor[2] * unit
	local group = Shapes.group(self.layers.Structures, v10, v11, 12)
	local v12 = v9 - 1
	local group2 = Shapes.group(self.layers.Players, v10, v11, Shapes.depth(v11 + v12 * unit))

	local v13 = {}

	local function wall(p3, p4: number, p5: number, p6: number, fade3)
		table.insert(
			v13,
			Shapes.box(p3, p4 * unit, (p5 - 16) * unit, (p4 + p6) * unit, p5 * unit, v5.padIdle, {
				z = 1,
				fade = fade3
			})
		)
	end
	local v14 = v8 - 2
	table.insert(
		v13,
		Shapes.box(group, 1 * unit, -15 * unit, (v14 + 1) * unit, 1 * unit, v5.padIdle, {
			z = 1,
			fade = fade
		})
	)
	table.insert(v13, Shapes.box(group, 1 * unit, -15 * unit, 3 * unit, 1 * unit, v5.padIdle, {
		z = 1,
		fade = fade2
	}))

	local v15 = v8 - 3
	table.insert(
		v13,
		Shapes.box(group, v15 * unit, -15 * unit, (v15 + 2) * unit, 1 * unit, v5.padIdle, {
			z = 1,
			fade = fade2
		})
	)

	local v16 = v8 - 2
	table.insert(
		v13,
		Shapes.box(group2, 1 * unit, (v12 - 16) * unit, (v16 + 1) * unit, v12 * unit, v5.padIdle, {
			z = 1,
			fade = fade
		})
	)

	return v13
end

function PlazaView:drawPad(data, text: string, value: number?)
	local layers = self.layers
	local pixel = self.pixel
	local padSlot = nil
	local glow = nil
	local pad

	if pixel then
		local campPad = pixel:get("camp_pad")
		local v8 = data.w
		local v9 = data.h

		if campPad then
			local frame = campPad.frames[1]
			v8 = (frame[3] - 4) * pixel.unit
			v9 = (frame[4] - 4) * pixel.unit
		end

		pad = place(layers.Aura, data.x, data.y, v8, v9, v5.padIdle, { z = 4, transparency = 0.8 }) -- inferred equivalent call
		padSlot = pixel:place(layers.Aura, "camp_pad", data.x, data.y, 5)
		padSlot.label.ImageColor3 = v5.padIdle

		if campPad then
			glow = self:drawPadGlow(data, campPad)
		end
	else
		pad = place(layers.Aura, data.x, data.y, data.w, data.h, v5.padIdle, { -- inferred equivalent call
			z = 4,
			transparency = 0.8,
			stroke = v5.padIdle,
			strokeThickness = 3
		})
	end

	if not (pixel and pixel.layoutFloor) then
		local v8 = (data.w - 12) / 12

		for i = 0, 11 do
			local aura = layers.Aura
			local v9 = data.x - data.w / 2 + 6 + (i + 0.5) * v8
			local v10 = data.y - data.h / 2 + 9
			local v11

			if i % 2 == 0 then
				v11 = v5.stripeYellow
			else
				v11 = v5.stripeDark
			end

			place(aura, v9, v10, v8, 10, v11, { z = 5, transparency = 0.25 }) -- inferred equivalent call
		end
	end

	return {
		pad = pad,
		status = label(layers.Aura, data.x, data.y + 10, text, value or 34, v5.padText, 6),
		state = "Empty",
		padSlot = padSlot,
		glow = glow
	}
end

function PlazaView:paintPad(state, colorKey: string, color: Color3)
	if state.colorKey == colorKey then
		return
	end

	state.colorKey = colorKey
	state.pad.BackgroundColor3 = color
	local uiStroke = state.pad:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Color = color
	end

	if state.padSlot then
		state.padSlot.label.ImageColor3 = color
	end

	for _, v8 in state.glow or {} do
		v8.BackgroundColor3 = color
	end
end

function PlazaView:drawZones()
	local layers = self.layers

	for k, zone in Plaza.zones do
		local v8 = self:drawPad(zone, "0/4")

		v8.today = Kit.icon("money", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(zone.x, 0, zone.y, -28),
			Size = UDim2.fromOffset(30, 30),
			ImageTransparency = 1,
			ZIndex = 6,
			Parent = layers.Aura
		})
		self.zoneViews[k] = v8
	end
end

local color = Color3.fromRGB(140, 222, 234)
local color2 = Color3.fromRGB(40, 214, 236)

local color3 = Color3.fromRGB(150, 236, 250)

local color4 = Color3.fromRGB(238, 196, 64)

local function fadeGroup(folder)
	local v8 = {}

	for _, descendant in folder:GetDescendants() do
		table.insert(v8, descendant)
	end

	table.insert(v8, folder)
	local v9 = {}

	for _, instance in v8 do
		if instance:IsA("TextLabel") then
			v9[instance] = {
				"TextTransparency",
				instance.TextTransparency,
				"TextStrokeTransparency",
				instance.TextStrokeTransparency
			}
		elseif instance:IsA("ImageLabel") then
			v9[instance] = {
				"ImageTransparency",
				instance.ImageTransparency,
				"BackgroundTransparency",
				instance.BackgroundTransparency
			}
		elseif instance:IsA("Frame") then
			v9[instance] = { "BackgroundTransparency", instance.BackgroundTransparency }
		elseif instance:IsA("UIStroke") then
			v9[instance] = { "Transparency", instance.Transparency }
		end
	end

	local v10 = true
	return function(flag: boolean)
		if flag == v10 then
			return
		end

		v10 = flag

		for k, v11 in v9 do
			for i = 1, #v11, 2 do
				k[v11[i]] = not flag and 1 or v11[i + 1]
			end
		end
	end
end

function PlazaView:drawRaidPad()
	local raid = Plaza.raid

	if not raid then
		return
	end

	self.raidPadViews = {}
	self.allPads = table.clone(self.zoneViews)

	for _, pad in raid.pads do
		local v8 = self:drawRaidPadAt(pad.pad)
		self.raidPadViews[pad.id] = v8
		table.insert(self.allPads, v8)
	end
end

function PlazaView:drawRaidPadAt(p)
	local aura = self.layers.Aura
	local v8 = self:drawPad(p, "0/4")
	v8.tag = label(aura, p.x, p.y + 10 - 34 - 4, "RAID", 22, color3, 6)

	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(p.x, p.y + 4),
		Size = UDim2.fromOffset(178, 92),
		BackgroundColor3 = Color3.fromRGB(22, 20, 32),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = aura
	}, { Create("UIStroke", { Color = color4, Thickness = 3 }) })

	Kit.icon("lock", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(28, 46),
		Size = UDim2.fromOffset(36, 36),
		ZIndex = 8,
		Parent = parent
	})

	local function line(p2: number, p3: number, text: string, textSize: number, textColor: Color3, fontFace)
		return Create("TextLabel", {
			Position = UDim2.fromOffset(52, p2),
			Size = UDim2.fromOffset(120, p3),
			BackgroundTransparency = 1,
			FontFace = fontFace,
			Text = text,
			TextSize = textSize,
			TextColor3 = textColor,
			TextStrokeTransparency = 0.35,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextScaled = false,
			ZIndex = 8,
			Parent = parent
		})
	end

	line(8, 20, "Unlocks at Normal", 15, Color3.fromRGB(220, 214, 238), Style.font.heavy)
	line(28, 34, `WAVE {Raid.unlockWave}`, 30, color4, Style.font.display)
	v8.best = line(64, 20, "Normal best: wave 0", 13, Color3.fromRGB(200, 192, 222), Style.font.heavy)
	v8.showNote = fadeGroup(parent)
	v8.showNote(false)
	v8.showCount = fadeGroup(v8.status)
	v8.showTag = fadeGroup(v8.tag)
	v8.count = 0
	v8.max = 4
	self:paintPad(v8, "idle", color)
	return v8
end

function PlazaView:setRaidPad(data)
	if typeof(data) ~= "table" or not self.raidPadViews then
		return
	end

	local raidPadView = self.raidPadViews[tonumber(data.pad) or 1]

	if not raidPadView then
		return
	end

	local count = math.max(0, (math.floor(tonumber(data.count) or 0)))
	local max = math.max(1, (math.floor(tonumber(data.max) or 4)))
	raidPadView.count = count
	raidPadView.max = max
	local slots

	if typeof(data.slots) == "table" then
		slots = data.slots
	end

	raidPadView.slots = slots
	local seats

	if typeof(data.seats) == "table" then
		seats = data.seats
	end

	raidPadView.seats = seats
	raidPadView.status.Text = `{count}/{max}`
	local visible

	if data.solo == true then
		visible = true
	elseif max == 1 then
		visible = count > 0
	else
		visible = false
	end

	raidPadView.tag.Text = visible and "SOLO"
		or data.selecting and "CHOOSING..."
		or data.campOnly and "RAID · SERVER ONLY"
		or "RAID"

	raidPadView.tag.TextSize = #raidPadView.tag.Text > 12 and 16 or 22

	if visible and not raidPadView.soloLock then
		raidPadView.soloLock = Kit.icon("lock", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(raidPadView.status.Position.X.Scale, 70, raidPadView.status.Position.Y.Scale, 0),
			Size = UDim2.fromOffset(30, 30),
			ZIndex = 8,
			Parent = raidPadView.status.Parent
		})
	end

	if raidPadView.soloLock then
		raidPadView.soloLock.Visible = visible
	end

	self:setHeliFaces(tonumber(data.pad) or 1)
	raidPadView.state = count > 0 and "Open" or "Empty"
	local state = raidPadView.state
	local v8 = if count > 0 then color2 else color
	self:paintPad(raidPadView, state, v8)
end

local v8 = {}

local v9 = { idle = 5, busy = 12, fly = 24 }
local v10 = { 0.85, 0.6, 0.35 }
function PlazaView.heliBoardDelay(_): number
	return 0.9
end

function PlazaView:drawHeli()
	local raid = Plaza.raid

	if not raid or self.helis then
		return
	end

	self.helis = {}

	for _, pad in raid.pads do
		local v11 = self:drawHeliAt(pad.heli)
		v11.pad = pad.id
		self.helis[pad.id] = v11
		self:placeHeli(v11, 0, 1)
	end
end

function PlazaView:drawHeliAt(data)
	local pixel = self.pixel
	local campHeli = pixel and pixel:get("camp_Heli")
	local v11 = {
		x = data.x,
		bottom = data.y,
		w = data.w,
		h = data.h,
		rotorFrame = 0,
		rotorClock = 0
	}
	v11.group = Shapes.group(self.layers.Players, data.x, data.y, Shapes.depth(data.y))

	if campHeli then
		pixel:sprite(v11.group, "camp_Heli", 1)
		local campHeliRotor = pixel:get("camp_Heli_rotor")
		local rotor = campHeli.points and campHeli.points.rotor

		if campHeliRotor and rotor then
			local ox = math.round(rotor[1]) - math.round(campHeli.anchor[1])
			local oy = math.round(rotor[2]) - math.round(campHeli.anchor[2])
			v11.rotorGroup = Shapes.group(self.layers.Effects, data.x, data.y, 60)
			v11.rotor = {
				slot = pixel:sprite(v11.rotorGroup, "camp_Heli_rotor", 2, false, ox, oy),
				sprite = campHeliRotor,
				ox = ox,
				oy = oy
			}
		end
	else
		CampArt.heli(v11.group, data.w, data.h)
	end

	local campHeliShadow = pixel and pixel:get("camp_Heli_shadow")

	if campHeliShadow then
		local object = pixel:object(self.layers.Structures, data.x, data.y, 3)
		local sprite = pixel:sprite(object, "camp_Heli_shadow", 1)
		sprite.label.ImageColor3 = outline
		local label2 = sprite.label
		v11.shadow = object
		v11.shadowImage = label2
		v11.shadowSlot = sprite
		v11.shadowSprite = campHeliShadow
		v11.shadowFrame = 1
	else
		v11.shadow = Shapes.circle(self.layers.Structures, data.x, data.y, data.w * 0.8, data.h * 0.12, outline, {
			z = 3,
			transparency = 0.6
		})
	end

	self:createHeliFaces(v11)
	return v11
end

local _ = { top = 7, bottom = 31 }

function PlazaView:createHeliFaces(state)
	local pixel = self.pixel
	local campHeli = pixel and pixel:get("camp_Heli")
	local rotor = campHeli and campHeli.points and campHeli.points.rotor
	local v11, v12

	if rotor then
		v11 = (math.round(rotor[1]) - math.round(campHeli.anchor[1])) * pixel.unit
		v12 = (math.round(rotor[2]) - math.round(campHeli.anchor[2])) * pixel.unit - 2
	else
		v11 = -(state.w or 120) * 0.1
		v12 = -(state.h or 64) - 2
	end

	local group = Shapes.group(self.layers.Effects, state.x, state.bottom, 62)
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v11, v12),
		Size = UDim2.fromOffset(250, 58),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = group
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local cells = {}

	for i = 1, 4 do
		local v13 = Create("Frame", {
			Size = UDim2.fromOffset(58, 58),
			BackgroundTransparency = 1,
			LayoutOrder = i,
			ZIndex = 1,
			Parent = parent
		})
		local ring

		if PixelUi.on() then
			ring = PixelUi.image("ui_circle", {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1,
				Parent = v13
			})
		else
			ring = Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Style.color.panelEdge,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = v13
			}, {
				Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				Create("UIStroke", { Color = outline, Thickness = 2 })
			})
		end

		cells[i] = {
			cell = v13,
			ring = ring,
			box = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(47, 47),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = 2,
				Parent = v13
			}),
			unknown = Kit.label({
				Size = UDim2.fromScale(1, 1),
				FontFace = Style.font.display,
				Text = "?",
				TextSize = 29,
				TextColor3 = Color3.fromRGB(220, 214, 238),
				Outline = 1.5,
				Visible = false,
				ZIndex = 3,
				Parent = v13
			}),
			inner = 47,
			key = nil,
			character = nil
		}
	end

	group.Visible = false
	state.faces = { group = group, cells = cells, shown = false }
end

function PlazaView:setRosterLooks(options)
	local looksBySlot = {}

	for _, v11 in options or {} do
		looksBySlot[v11.slot] = v11.look
	end

	self.rosterLooks = looksBySlot

	for k in self.helis or {} do
		self:setHeliFaces(k)
	end
end

local function lookText(p) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONEncode, HttpService, p)
	return if success then result else ""
end

function PlazaView:setHeliFaces(p: number)
	local v11 = self.helis and self.helis[p]
	local v12 = self.raidPadViews and self.raidPadViews[p]

	if not (v11 and v11.faces and v12) then
		return
	end

	v11.faces.shown = v12.slots ~= nil or v12.seats ~= nil
	v11.faces.group.Visible = v11.faces.shown and not v11.departAt

	if not v11.faces.shown then
		return
	end

	local count = v12.count or 0
	local rosterLooks = self.rosterLooks or {}

	local v13 = {}

	if v12.seats then
		for k, seat in v12.seats do
			local v14

			if typeof(seat) == "table" then
				v14 = seat.look

				if not v14 then
					if seat.slot then
						v14 = rosterLooks[seat.slot] or nil
					else
						v14 = nil
					end
				end
			end

			v13[k] = v14
		end
	else
		for k, slot in v12.slots do
			v13[k] = rosterLooks[slot]
		end
	end

	for k, cell in v11.faces.cells do
		local v14 = v13[k]
		local v15 = v14 and "face" or k <= count and "unknown" or "empty"
		local v16

		if v14 then
			v16 = `face:{lookText(v14)}` -- inferred equivalent call
		else
			v16 = v15
		end

		if v16 ~= cell.key then
			cell.key = v16

			if cell.character then
				cell.character:destroy()
				cell.character = nil
			end

			if v14 then
				local stand = Create("Frame", {
					Size = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
					Parent = cell.box
				})
				local v17 = not self.pixel and 2 or self.pixel.unit

				stand.Position = UDim2.fromOffset(cell.inner / 2, cell.inner / 2 + 23 * v17)
				local class = CharacterArt.class()
				local character = class.new(stand, v14, 76)
				character:setPose(class.idlePose(0))
				cell.character = character
				cell.stand = stand
			elseif cell.stand then
				cell.stand:Destroy()
				cell.stand = nil
			end
		end

		cell.unknown.Visible = v15 == "unknown"
		local v17 = v15 == "empty" and 0.65 or 0

		if cell.ring:IsA("ImageLabel") then
			cell.ring.ImageTransparency = v17
		else
			cell.ring.BackgroundTransparency = v17
		end
	end
end

function PlazaView:placeHeli(state, p: number, p2: number)
	local pixel = self.pixel
	local v11 = state.bottom - p
	local udim

	if pixel then
		udim = UDim2.fromScale(pixel:gridX(state.x), pixel:gridY(v11))
	else
		udim = UDim2.fromScale(state.x, v11)
	end

	if udim ~= state.position then
		state.position = udim
		state.group.Position = udim

		if state.rotorGroup then
			state.rotorGroup.Position = udim
		end

		if state.faces then
			state.faces.group.Position = udim
		end
	end

	local shadowShare = math.round(p2 * 20) / 20

	if shadowShare ~= state.shadowShare then
		state.shadowShare = shadowShare

		if state.shadowImage then
			local v12 = #v10 + 1

			for k, v13 in v10 do
				if v13 < shadowShare then
					v12 = k
					break
				end
			end

			local shadowFrame = math.min(v12, state.shadowSprite.frames and #state.shadowSprite.frames or 1)

			if shadowFrame ~= state.shadowFrame then
				state.shadowFrame = shadowFrame
				self.pixel.sprites:apply(state.shadowSlot, state.shadowSprite, shadowFrame, false, 1)
			end

			state.shadowImage.ImageTransparency = 1 - shadowShare * 0.45
		else
			state.shadow.Size = UDim2.fromOffset(state.w * 0.8 * shadowShare, state.h * 0.12 * shadowShare)
			state.shadow.BackgroundTransparency = 1 - shadowShare * 0.4
		end
	end
end

function PlazaView:heliDust(p)
	for i = 1, 10 do
		local v11 = i / 10 * 3.141592653589793 * 2
		self:emit(
			p.x + -32 + math.cos(v11) * 70,
			p.bottom - 4 + math.sin(v11) * 14,
			math.cos(v11) * 90,
			math.sin(v11) * 30 - 10,
			0.7,
			18,
			46,
			Color3.fromRGB(196, 176, 140),
			0.35,
			true
		)
	end

	Sounds.play("MechStep", 0.6, 0.8)
end

function PlazaView:heliDeparture(p)
	if not Plaza.raid then
		return
	end

	self:drawHeli()
	local v11

	if typeof(p) == "table" then
		v11 = tonumber(p.pad)
	end

	local v12 = self.helis[v11 or 1]

	if not v12 or v12.departAt then
		return
	end

	v12.departAt = self.time

	if v12.faces then
		v12.faces.group.Visible = false
	end

	if not Sounds.has("HeliRotor") then
		Sounds.play("JetJump", 0.7, 0.55)
	end
end

local v11 = { Color3.fromRGB(255, 226, 110), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 160, 160) }
local color5 = Color3.fromRGB(226, 232, 240)

local function sleighReady(p) -- 2 equivalent calls inferred from this helper
	local eventSleigh = p.eventSleigh

	if eventSleigh and eventSleigh.root.Parent then
		eventSleigh.base = eventSleigh.base or eventSleigh.root.Position
		eventSleigh.baseZ = eventSleigh.baseZ or eventSleigh.root.ZIndex
		return eventSleigh
	end

	return nil
end

function PlazaView.sleighFly(p, effects)
	local eventSleigh = sleighReady(p) -- inferred equivalent call

	if not eventSleigh or eventSleigh.mode then
		return
	end

	local time = p.time
	eventSleigh.mode = "fly"
	eventSleigh.at = time
	eventSleigh.effects = effects
	eventSleigh.trail = 0
	eventSleigh.launched = false
	eventSleigh.root.ZIndex = 990000

	task.delay(0, Sounds.play, "Ping", 0.9, 1.5)
	task.delay(0.1, Sounds.play, "Ping", 0.9, 1.62)
	task.delay(0.2, Sounds.play, "Ping", 0.9, 1.74)
end

function PlazaView.sleighReturn(p, effects, callback)
	local eventSleigh = sleighReady(p) -- inferred equivalent call

	if eventSleigh then
		eventSleigh.effects = effects
		eventSleigh.waiting = eventSleigh.waiting or {}

		if callback then
			table.insert(eventSleigh.waiting, callback)
		end

		if eventSleigh.mode == "fly" then
			eventSleigh.returnNow = true
		elseif eventSleigh.mode ~= "down" then
			local time = p.time
			eventSleigh.mode = "down"
			eventSleigh.at = time
			eventSleigh.root.ZIndex = 990000
		end
	elseif callback then
		callback()
	end
end

local function placeSleigh(data, eventSleigh, p: number, p2: number)
	local unit = data.pixel and data.pixel.unit or 1
	local v12 = math.round(p / unit) * unit
	local v13 = math.round(p2 / unit) * unit
	eventSleigh.root.Position = UDim2.fromScale(eventSleigh.base.X.Scale + v12, eventSleigh.base.Y.Scale + v13)
	return v12, v13
end

function PlazaView:updateSleigh(p: number)
	local eventSleigh = self.eventSleigh

	if not (eventSleigh and eventSleigh.mode) then
		return
	end

	local v12 = self.time - eventSleigh.at
	local effects = eventSleigh.effects

	if eventSleigh.mode == "fly" then
		if v12 < 0.35 then
			placeSleigh(self, eventSleigh, 0, -(math.floor(v12 * 22) % 2) * (self.pixel and self.pixel.unit or 1))
			return
		end

		if not eventSleigh.launched then
			eventSleigh.launched = true
			Sounds.play("JetJump", 0.6, 1.25)

			if effects then
				effects:dust(eventSleigh.x, eventSleigh.bottom, eventSleigh.w * 0.9, color5)
			end
		end

		local v13 = math.min(1, (v12 - 0.35) / 1.15)
		local v14, v15 = placeSleigh(self, eventSleigh, v13 ^ 1.6 * 560, v13 * -420 * v13)
		eventSleigh.trail -= p

		if effects and eventSleigh.trail <= 0 then
			eventSleigh.trail = 0.04
			effects:particle({
				x = eventSleigh.x - eventSleigh.w / 2 + v14 + math.random() * 12,
				y = eventSleigh.bottom - 18 + v15 + (math.random() - 0.5) * 16,
				vx = -20 - math.random() * 30,
				vy = 10 + math.random() * 20,
				w = 4,
				h = 4,
				color = v11[math.random(#v11)],
				drag = 1.5,
				life = 0.5 + math.random() * 0.3
			})
		end

		if v13 >= 1 then
			local time = self.time
			eventSleigh.mode = "away"
			eventSleigh.at = time

			if eventSleigh.returnNow then
				eventSleigh.returnNow = nil
				eventSleigh.mode = "down"
			end
		end
	elseif eventSleigh.mode == "away" then
		if v12 >= 2.5 then
			local time = self.time
			eventSleigh.mode = "down"
			eventSleigh.at = time
		end
	elseif eventSleigh.mode == "down" then
		local v13 = math.min(1, v12 / 0.9)
		local v14 = 1 - (1 - v13) ^ 2
		placeSleigh(self, eventSleigh, (1 - v14) * -360, (1 - v14) * -320)

		if v13 >= 1 then
			eventSleigh.mode = nil
			eventSleigh.root.Position = eventSleigh.base
			eventSleigh.root.ZIndex = eventSleigh.baseZ

			if effects then
				effects:dust(eventSleigh.x, eventSleigh.bottom, eventSleigh.w * 0.9, color5)
			end

			Sounds.play("Ping", 0.7, 1.3)
			local waiting = eventSleigh.waiting
			eventSleigh.waiting = nil

			for _, v15 in waiting or {} do
				v15()
			end
		end
	end
end

function PlazaView.stopSounds(_)
	Sounds.stopLoop(v8, 0.3)
end

function PlazaView:updateHeli()
	local helis = self.helis

	if not helis then
		return
	end

	local v12 = self.time - (self.heliTime or self.time)
	self.heliTime = self.time
	local maxValue = 0

	for k, v13 in helis do
		maxValue = math.max(maxValue, self:updateOneHeli(v13, v12, self.raidPadViews and self.raidPadViews[k]))
	end

	if maxValue > 0 and Sounds.loop(v8, "HeliRotor", maxValue) then
		self.heliRotorSound = true
	elseif self.heliRotorSound then
		self.heliRotorSound = false
		Sounds.stopLoop(v8, 0.6)
	end
end

function PlazaView:updateOneHeli(state, p: number, p2)
	local v12 = p2 and (p2.count or 0) > 0 and "busy" or "idle"
	local v13 = 0
	local v14 = 1
	local v15 = 0

	if state.departAt then
		v12 = "fly"
		local v16 = self.time - state.departAt

		if v16 < 0.9 then
			v13 = math.abs((math.sin(v16 * 18))) * 1.5
			v15 = 1
		elseif v16 < 2.5 then
			local v17 = (v16 - 0.9) / 1.6
			v13 = 760 * v17 * v17
			v14 = 1 - v17
			v15 = 1 - 0.85 * v17
		elseif v16 < 8.5 then
			v13 = 760
			v14 = 0
		elseif v16 < 10.1 then
			local v17 = (v16 - 0.9 - 1.6 - 6) / 1.6
			v14 = 1 - (1 - v17) * (1 - v17)
			v13 = 760 * (1 - v14)

			v15 = 0.15 + 0.85 * v14
		else
			state.departAt = nil
			self:heliDust(state)

			if state.faces then
				state.faces.group.Visible = state.faces.shown
			end
		end
	end

	self:placeHeli(state, v13, v14)
	local rotor = state.rotor

	if not rotor then
		return v15
	end

	state.rotorClock += p * v9[v12]
	local rotorFrame = math.floor(state.rotorClock) % #rotor.sprite.frames + 1

	if rotorFrame ~= state.rotorFrame then
		state.rotorFrame = rotorFrame
		self.pixel.sprites:apply(rotor.slot, rotor.sprite, rotorFrame, false, 1, rotor.ox, rotor.oy)
	end

	return v15
end

function PlazaView.new(p)
	local object = setmetatable({}, PlazaView)
	local layers = p.view.layers
	object.layers = layers
	object.time = 0
	object.zoneViews = {}
	object.trucks = {}
	object.trucksByZone = {}
	object.departures = {}
	object.fires = {}
	object.nests = {}
	object.windSocks = {}
	object.canopies = {}
	object.particles = {}
	object.particlePool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = layers.Effects
		})
	end)

	object.pixel = Camp.new(p.view)

	object.smokeSprite = object.pixel and object.pixel:get("fx_smoke")

	if object.smokeSprite then
		local sprites = object.pixel.sprites
		object.smokePool = Pool.new(function()
			local holder = sprites:holder(layers.Effects)
			return { holder = holder, slot = Sprites.slot(holder, 1) }
		end, function(p2, visible: boolean)
			p2.holder.Visible = visible
		end, function(p2)
			p2.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		end)
	end

	object.life = object.pixel ~= nil and not MapSwitch.off("Camp") and object.pixel:get("camp_puff") ~= nil

	if object.life then
		local sprites = object.pixel.sprites

		object.puffMax = LowEnd.pick(2, 1, 0)
		object.fireSmokeMax = LowEnd.pick(6, 3, 0)
		object.fireEmberMax = LowEnd.pick(4, 2, 0)
		object.lifePool = Pool.new(function()
			local holder = sprites:holder(layers.Effects)
			return { holder = holder, slot = Sprites.slot(holder, 1) }
		end, function(p2, visible: boolean)
			p2.holder.Visible = visible
		end, function(p2)
			p2.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		end)
	end

	if object.pixel and object.pixel.layoutFloor then
		object.pixel:drawGround()
	else
		object:drawOutside()

		for _, v12 in Plaza.ground do
			CampArt.GROUND[v12.kind](object, v12)
		end

		object:drawWalls()

		local bounds = Plaza.bounds
		Fx.grain(layers.Decals, {
			minX = bounds.minX - 1600,
			minY = bounds.minY - 1600,
			maxX = bounds.maxX + 1600,
			maxY = bounds.maxY + 1600
		}, 640, 0.9, 20)
	end

	for _, v12 in Plaza.props do
		local v13 = v7[v12.kind] or CampArt.PROPS[v12.kind]

		if v13 then
			v13(object, v12)
		end
	end

	for _, v12 in Plaza.decor do
		local v13 = CampArt.DECOR[v12.kind]

		if v13 then
			v13(object, v12)
		end
	end

	object:drawClanHall()
	object:drawZones()
	object:drawRaidPad()
	object:drawHeli()

	if p.campTheme == "winter" and object.pixel then
		object:drawWinter(p.view)
	end

	object:setZones({})
	return object
end

local v12 = { 40, 20, 0 }
local v13 = { 28, 56 }

local v14 = { 0.6, 1.5 }

local v15 = { w = 26, h = 7, top = -1, dx = -1 }
local color6 = Color3.fromRGB(18, 15, 28)

function PlazaView:drawWinter(snowView)
	local pixel = self.pixel
	local foot = Plaza.winter.foot

	if pixel:get("camp_Snowman") then
		local unit = pixel.unit

		for _, v16 in Plaza.winter.snowmen do
			local standing = pixel:standing({
				kind = "Snowman",
				x = v16.x,
				y = v16.y,
				w = foot.w,
				h = foot.h
			}, "camp_Snowman", { flipped = v16.flipped })

			local marks = self.layers.Marks

			if not (standing and marks) then
				continue
			end

			local v17 = v15
			local gridX = pixel:gridX(v16.x)
			local v18

			if v16.flipped then
				v18 = -v17.dx
			else
				v18 = v17.dx
			end

			local v19 = gridX + v18 * unit
			local v20 = pixel:gridY(v16.y + foot.h / 2) + v17.top * unit
			local snowmanShadow = PixelUi.ellipse(marks, v17.w, v17.h, color6, color6, unit, 1, 0.6, 0.6)

			snowmanShadow.Name = "SnowmanShadow"
			snowmanShadow.Position = UDim2.fromScale(v19 - v17.w / 2 * unit, v20)
		end
	end

	local v16 = LowEnd.pick(v12[1], v12[2], v12[3])
	local campSnow = pixel:get("camp_snow") or pixel:get("fx_snowflake")

	if v16 <= 0 or not campSnow then
		return
	end

	local sprites = pixel.sprites
	local visibleSize, v17 = snowView:getVisibleSize()
	local v18 = visibleSize + 120
	local v19 = v17 + 120
	self.snowView = snowView
	self.snow = {}

	for _ = 1, v16 do
		local holder = sprites:holder(self.layers.Effects, 200)
		sprites:apply(Sprites.slot(holder, 1), campSnow, math.random(1, #campSnow.frames))
		table.insert(self.snow, {
			holder = holder,
			x = snowView.cameraX + (math.random() - 0.5) * v18,
			y = snowView.cameraY + (math.random() - 0.5) * v19,
			fall = v13[1] + math.random() * (v13[2] - v13[1]),
			phase = math.random() * 3.141592653589793 * 2,
			speed = v14[1] + math.random() * (v14[2] - v14[1])
		})
	end
end

function PlazaView:updateSnow(p: number, p2: number)
	local snowView = self.snowView
	local sprites = self.pixel.sprites
	local visibleSize, v16 = snowView:getVisibleSize()
	local v17 = visibleSize + 120
	local v18 = v16 + 120
	local cameraX = snowView.cameraX
	local cameraY = snowView.cameraY

	for _, v19 in self.snow do
		v19.y += v19.fall * p
		v19.x += p * -6

		local v20 = v19.y - cameraY

		if v18 / 2 < v20 then
			v19.y -= v18
			v19.x = cameraX + (math.random() - 0.5) * v17
		elseif v20 < -v18 / 2 then
			v19.y += v18
		end

		local v21 = v19.x - cameraX

		if v17 / 2 < v21 then
			v19.x -= v17
		elseif v21 < -v17 / 2 then
			v19.x += v17
		end

		local v22 = v19.x + math.sin(p2 * v19.speed + v19.phase) * 14
		v19.holder.Position = UDim2.fromScale(sprites:snap(v22), sprites:snap(v19.y))
	end
end

function PlazaView.setRaidLocked(data, visible: boolean, value: number?)
	if data.raidSignLock then
		data.raidSignLock.Visible = visible
	end

	if data.raidGateNote then
		data.raidGateNote.Visible = visible
	end

	for _, v16 in data.raidPadViews or {} do
		if not v16.showNote then
			continue
		end

		v16.showNote(visible)
		v16.showCount(not visible)
		v16.showTag(not visible)

		if visible then
			v16.best.Text = `Normal best: wave {math.max(0, (math.floor(value or 0)))}`
		end
	end
end

function PlazaView:setQuestMark(questOn: boolean)
	self.questOn = questOn
	self:refreshQuestMark()
end

function PlazaView:setQuestNear(questNear: boolean)
	if self.questNear ~= questNear then
		self.questNear = questNear
		self:refreshQuestMark()
	end
end

function PlazaView:refreshQuestMark()
	if self.questMark then
		local questMark = self.questMark
		questMark.Visible = self.questOn == true and not self.questNear
	end
end

function PlazaView:setZones(p)
	for k, zoneView in self.zoneViews do
		local v16 = p[k]
		local v17 = not v16 and "Empty" or v16.state

		local v18 = v17 == "Empty" and "idle" or v16 and v16.difficulty == "Hard" and "hard" or "active"
		local v19

		if v18 == "idle" then
			v19 = v5.padIdle
		else
			v19 = if v18 == "hard" then v5.padHard else v5.padActive
		end

		self:paintPad(zoneView, v18, v19)

		zoneView.state = v17

		local v20 = (not v16 or v17 == "Empty") and 0
			or math.max(1, #v16.memberIds + (typeof(v16.remote) == "table" and #v16.remote or 0))

		local v21 = (not v16 or v17 == "Empty" or v17 == "Selecting") and 4 or v16.maxPlayers
		zoneView.status.Text = `{v20}/{v21}`
		local v22

		if v16 == nil or v16.today ~= true then
			v22 = false
		else
			v22 = v17 ~= "Empty"
		end

		if zoneView.today and (zoneView.today.ImageTransparency == 0) ~= v22 then
			zoneView.today.ImageTransparency = v22 and 0 or 1
		end

		local truck = self.trucksByZone[k]

		if not truck then
			continue
		end

		truck.zoneState = v17
		local departures

		if v16 then
			departures = v16.departures
		end

		local departure = self.departures[k]

		if departures and departure and departure < departures and truck.state == "Parked" then
			truck.state = "Leaving"
			truck.timer = 0
		end

		if departures then
			self.departures[k] = departures
		end
	end
end

function PlazaView:emit(p: number, p2: number, vx: number, vy: number, life: number, startSize: number, endSize: number, color7: Color3, backgroundTransparency: number, flag: boolean?)
	if #self.particles >= 120 then
		return
	end

	if flag and self.smokePool then
		local sprites = self.pixel.sprites
		local smokeSprite = self.smokeSprite
		local smoke = self.smokePool:acquire()
		local scale = math.clamp(math.round(endSize / (smokeSprite.frames[1][3] * sprites.unit)), 1, 3)
		smoke.slot.label.ImageColor3 = color7
		smoke.slot.label.ImageTransparency = math.round(backgroundTransparency * 4) / 4
		Sprites.reset(smoke.slot)
		sprites:apply(smoke.slot, smokeSprite, 1, false, scale)
		smoke.holder.Position = UDim2.fromScale(sprites:snap(p), sprites:snap(p2))
		table.insert(self.particles, {
			smoke = smoke,
			scale = scale,
			shown = 1,
			x = p,
			y = p2,
			vx = vx,
			vy = vy,
			age = 0,
			life = life
		})
	else
		local frame = self.particlePool:acquire()
		frame.BackgroundColor3 = color7
		frame.BackgroundTransparency = backgroundTransparency
		frame.Position = UDim2.fromScale(p, p2)
		frame.Size = UDim2.fromOffset(startSize, startSize)
		table.insert(self.particles, {
			frame = frame,
			x = p,
			y = p2,
			vx = vx,
			vy = vy,
			age = 0,
			life = life,
			startSize = startSize,
			endSize = endSize,
			transparency = backgroundTransparency
		})
	end
end

function PlazaView:emitLife(p: string, p2: number, p3: number, vx: number, vy: number, life: number, owner)
	if #self.particles >= 120 then
		return
	end

	local sprites = self.pixel.sprites
	local bitSprite = sprites:get(p)

	if not bitSprite then
		return
	end

	local bit = self.lifePool:acquire()
	Sprites.reset(bit.slot)
	sprites:apply(bit.slot, bitSprite, 1)
	bit.holder.Position = UDim2.fromScale(sprites:snap(p2), sprites:snap(p3))
	owner.count += 1
	table.insert(self.particles, {
		bit = bit,
		bitSprite = bitSprite,
		owner = owner,
		shown = 1,
		x = p2,
		y = p3,
		vx = vx,
		vy = vy,
		age = 0,
		life = life
	})
end

function PlazaView:updateParticles(p: number)
	local particles = self.particles
	local v16 = 1

	while v16 <= #particles do
		local particle = particles[v16]
		particle.age += p

		if particle.age >= particle.life then
			if particle.bit then
				self.lifePool:release(particle.bit)
				particle.owner.count -= 1
			elseif particle.smoke then
				self.smokePool:release(particle.smoke)
			else
				self.particlePool:release(particle.frame)
			end

			particles[v16] = particles[#particles]
			particles[#particles] = nil
		else
			if particle.bit then
				local sprites = self.pixel.sprites
				local bitSprite = particle.bitSprite
				particle.x += particle.vx * p
				particle.y += particle.vy * p
				local shown = math.min(
					#bitSprite.frames,
					math.floor(particle.age / particle.life * #bitSprite.frames) + 1
				)

				if shown ~= particle.shown then
					particle.shown = shown
					sprites:apply(particle.bit.slot, bitSprite, shown)
				end

				particle.bit.holder.Position = UDim2.fromScale(sprites:snap(particle.x), sprites:snap(particle.y))
			elseif particle.smoke then
				local v17 = particle.age / particle.life
				particle.x += particle.vx * p
				particle.y += particle.vy * p
				local sprites = self.pixel.sprites
				local smokeSprite = self.smokeSprite
				local shown = math.min(#smokeSprite.frames, math.floor(v17 * #smokeSprite.frames) + 1)

				if shown ~= particle.shown then
					particle.shown = shown
					sprites:apply(particle.smoke.slot, smokeSprite, shown, false, particle.scale)
				end

				particle.smoke.holder.Position = UDim2.fromScale(sprites:snap(particle.x), sprites:snap(particle.y))
			else
				local v17 = particle.age / particle.life
				particle.x += particle.vx * p
				particle.y += particle.vy * p
				local v18 = particle.startSize + (particle.endSize - particle.startSize) * v17
				local frame = particle.frame
				frame.Position = UDim2.fromScale(particle.x, particle.y)
				frame.Size = UDim2.fromOffset(v18, v18)
				frame.BackgroundTransparency = particle.transparency + (1 - particle.transparency) * v17
			end

			v16 += 1
		end
	end
end

function PlazaView:updateNests(p: number)
	for _, nest in self.nests do
		nest.timer -= p

		if nest.timer > 0 then
			continue
		end

		local frame = 1

		if nest.step == 0 then
			if math.random() < 0.3 then
				nest.step = -1
				nest.timer = 0.4
				frame = 4
			else
				nest.step = 1
				frame = v4[1]
				nest.timer = 0.12
			end
		elseif nest.step > 0 and nest.step < #v4 then
			nest.step += 1
			frame = v4[nest.step]
			nest.timer = 0.12
		else
			nest.step = 0
			nest.timer = 3 + math.random() * 3
		end

		if frame == nest.frame then
			continue
		end

		nest.frame = frame
		nest.pixel.sprites:apply(nest.slot, nest.sprite, frame, false, 1, 0, 0)
	end
end

function PlazaView:updateWindSocks(p: number)
	for _, windSock in self.windSocks do
		windSock.timer -= p

		if not (windSock.timer <= 0) then
			continue
		end

		windSock.timer = 0.18
		windSock.frame = windSock.frame % #windSock.sprite.frames + 1
		windSock.pixel.sprites:apply(windSock.slot, windSock.sprite, windSock.frame, false, 1, 0, 0)
	end
end

function PlazaView:updateFires(p: number, p2: number)
	for _, fire in self.fires do
		local scale = fire.scale
		CampArt.animateFire(fire, p2)

		if self.life then
			fire.emberTimer -= p

			if fire.emberTimer <= 0 then
				fire.emberTimer = 0.2

				if fire.embers.count < self.fireEmberMax then
					self:emitLife(
						"camp_ember",
						fire.x + (math.random() - 0.5) * 22 * scale,
						fire.y - 10 * scale,
						(math.random() - 0.5) * 34,
						-55 - math.random() * 45,
						0.75,
						fire.embers
					)
				end
			end

			fire.smokeTimer -= p

			if fire.smokeTimer <= 0 then
				fire.smokeTimer = 0.38

				if fire.smokes.count < self.fireSmokeMax then
					self:emitLife(
						"camp_smoke",
						fire.x + (math.random() - 0.5) * 10 * scale,
						fire.y - 20 * scale,
						4 + (math.random() - 0.5) * 12,
						-34,
						2.2,
						fire.smokes
					)
				end
			end
		else
			fire.emberTimer -= p

			if fire.emberTimer <= 0 then
				fire.emberTimer = 0.14 / scale
				self:emit(
					fire.x + (math.random() - 0.5) * 22 * scale,
					fire.y - 10 * scale,
					(math.random() - 0.5) * 34,
					-55 - math.random() * 45,
					0.8 + math.random() * 0.6,
					4,
					2,
					v5.ember,
					0.05
				)
			end

			fire.smokeTimer -= p

			if fire.smokeTimer <= 0 then
				fire.smokeTimer = 0.4 / scale
				self:emit(
					fire.x + (math.random() - 0.5) * 10 * scale,
					fire.y - 18 * scale,
					8 + (math.random() - 0.5) * 12,
					-32,
					2.2,
					12 * scale,
					40 * scale,
					v5.smoke,
					0.65,
					true
				)
			end
		end
	end
end

function PlazaView.boardPassenger(p, instance)
	local scale = instance.Position.X.Scale
	local scale2 = instance.Position.Y.Scale
	local v16 = 130
	local v17 = nil

	for _, truck in p.trucks do
		local v18 = math.max(math.abs(truck.x - scale), (math.abs(truck.y - scale2)))

		if not (v18 < v16) then
			continue
		end

		v17 = truck
		v16 = v18
	end

	if not v17 then
		return
	end

	local clone = instance:Clone()
	clone.Position = UDim2.fromOffset(scale - v17.x, scale2 - v17.y)
	clone.ZIndex = 20
	clone.Parent = v17.group
	table.insert(v17.passengers, { root = clone, boardedAt = p.time })
end

local function clearPassengers(truck, p: number?)
	for i = #truck.passengers, 1, -1 do
		local passenger = truck.passengers[i]

		if not (not p or passenger.boardedAt < p) then
			continue
		end

		passenger.root:Destroy()
		table.remove(truck.passengers, i)
	end
end

function PlazaView:updateTrucks(p: number)
	for _, truck in self.trucks do
		local v16 = 0

		if truck.state == "Parked" and #truck.passengers > 0 then
			clearPassengers(truck, self.time - 2)
		end

		local v17

		if truck.state == "Leaving" then
			truck.timer += p
			local v18 = math.min(1, truck.timer / 2.4)
			v16 = v18 * -1000 * v18
			v17 = true

			if v18 >= 1 then
				truck.state = "Away"
				truck.timer = 0
				truck.group.Visible = false

				if truck.gate then
					truck.gate.Visible = false
				end

				clearPassengers(truck)
			end
		elseif truck.state == "Away" then
			truck.timer += p
			v16 = -1000
			v17 = false

			if truck.timer >= 3 then
				truck.state = "Returning"
				truck.timer = 0
				truck.group.Visible = true

				if truck.gate then
					truck.gate.Visible = true
				end
			end
		elseif truck.state == "Returning" then
			truck.timer += p
			local v18 = math.min(1, truck.timer / 2.2)
			v16 = (1 - v18) * -1000 * (1 - v18)
			v17 = true

			if v18 >= 1 then
				truck.state = "Parked"
			end
		else
			v17 = truck.zoneState == "Open" or truck.zoneState == "Starting"
		end

		local v18 = truck.state ~= "Parked" or truck.zoneState == "Starting"
		local v19 = 0
		local v20 = 0

		if truck.state == "Parked" and truck.zoneState == "Starting" then
			if self.pixel then
				v20 = if math.random() < 0.5 then self.pixel.unit else 0
			else
				v19 = (math.random() * 2 - 1) * 1.2
				v20 = (math.random() * 2 - 1) * 1.2
			end
		elseif self.life and truck.state == "Parked" then
			truck.jitterTimer -= p

			if truck.jitterTimer <= 0 then
				truck.jitterTimer = 0.16
				truck.jitterY = not (math.random() < 0.3) and 0 or self.pixel.unit
			end

			v20 = truck.jitterY
		end

		local drawnX = truck.x + v19
		local drawnY = truck.y + v16 + v20

		if self.pixel then
			drawnX = self.pixel.sprites:snap(drawnX)
			drawnY = self.pixel.sprites:snap(drawnY)
		end

		if truck.drawnX ~= drawnX or truck.drawnY ~= drawnY then
			truck.drawnX = drawnX
			truck.drawnY = drawnY
			truck.group.Position = UDim2.fromScale(drawnX, drawnY)

			if truck.gate then
				truck.gate.Position = truck.group.Position
			end
		end

		local v21

		if self.life and truck.state == "Parked" and not v17 then
			v21 = self:blinkOn(truck)
		else
			v21 = v17
		end

		if truck.beamsOn ~= v21 then
			truck.beamsOn = v21

			for _, beam in truck.beams do
				beam.Visible = v21
			end

			if truck.lit then
				truck.lit.label.ImageTransparency = v21 and 0 or 1
			end
		end

		if self.life and truck.pipeDx and truck.state == "Parked" then
			truck.puffTimer -= p

			if truck.puffTimer <= 0 then
				local v22

				if truck.zoneState == "Starting" then
					v22 = v.starting
				else
					v22 = if v17 then v.open else v.idle
				end

				truck.puffTimer = between(v22) -- inferred equivalent call

				if truck.puffs.count < self.puffMax then
					self:emitLife("camp_puff", drawnX + truck.pipeDx, drawnY + truck.pipeDy, 10, -24, 0.5, truck.puffs)
				end
			end
		end

		if not (v17 and (v18 or not self.life)) then
			continue
		end

		truck.exhaustTimer -= p

		if not (truck.exhaustTimer <= 0) then
			continue
		end

		truck.exhaustTimer = v18 and 0.08 or 0.45
		self:emit(
			truck.exhaustX + v19,
			truck.exhaustY + v16,
			10 + (math.random() - 0.5) * 16,
			30 + math.random() * 20,
			v18 and 1 or 1.6,
			8,
			v18 and 30 or 22,
			v5.exhaust,
			0.45,
			true
		)
	end
end

function PlazaView:blinkOn(p): boolean
	local v16 = self.time - p.blinkAt

	if v16 < 0 then
		return false
	end

	local total = 0

	for k, v17 in v3 do
		total += v17

		if v16 < total then
			return k % 2 == 1
		end
	end

	p.blinkAt = self.time + between(v2) -- inferred equivalent call
	return false
end

function PlazaView:update(p: number, p2)
	self.time += p
	local time = self.time

	if p2 then
		Nature.fade(self.canopies, p, p2.x, p2.y)
	end

	for k, v16 in self.allPads or self.zoneViews do
		if v16.glow then
			local glowBreath = math.floor((1 - (math.sin(time * 1.6 + k * 1.3) * 0.5 + 0.5) * 0.3) / 0.02 + 0.5) * 0.02

			if v16.glowBreath ~= glowBreath then
				v16.glowBreath = glowBreath

				for _, v17 in v16.glow do
					v17.BackgroundTransparency = 1 - glowBreath
				end
			end
		end

		local v17

		if v16.state == "Empty" then
			v17 = 0.82
		elseif v16.state ~= "Starting" then
			v17 = 0.62
		else
			v17 = math.abs((math.sin(time * 6))) * 0.3 + 0.45
		end

		if v16.padAlpha == v17 then
			continue
		end

		v16.padAlpha = v17
		v16.pad.BackgroundTransparency = v17
	end

	self:updateFires(p, time)
	self:updateNests(p)
	self:updateWindSocks(p)
	self:updateSleigh(p)
	self:updateTrucks(p)
	self:updateParticles(p)
	self:updateHeli()

	if self.snow then
		self:updateSnow(p, time)
	end
end

local _ = { x = 828, bottom = 382 }

function PlazaView:drawClanHall()
	local pixel = self.pixel
	local v16 = nil

	for _, v17 in Plaza.props do
		if v17.kind == "ClanHall" then
			v16 = v17
		end
	end

	if not (pixel and v16 and pixel:get("camp_ClanHall")) then
		return
	end

	local unit = pixel.unit
	local layers = self.layers
	local v17 = v16.y + v16.h / 2
	local campClanPath = pixel:get("camp_ClanPath")

	if campClanPath and campClanPath.worldAt and layers.Marks then
		local v18 = v16.x - 828
		local v19 = v17 - 382
		pixel:place(layers.Marks, "camp_ClanPath", campClanPath.worldAt[1] + v18, campClanPath.worldAt[2] + v19, 1)
	end

	local campClanHall = pixel:get("camp_ClanHall")
	local v18 = math.round(campClanHall.anchor[1])
	local v19 = math.round(campClanHall.anchor[2])
	local campClanHallShadow = pixel:get("camp_ClanHall_shadow")

	if campClanHallShadow and campClanHallShadow.at and layers.Marks then
		local place = pixel:place(
			layers.Marks,
			"camp_ClanHall_shadow",
			v16.x + (campClanHallShadow.at[1] - v18) * unit,
			v17 + (campClanHallShadow.at[2] - v19) * unit,
			2
		)

		place.label.ImageTransparency = 0.6
	end

	local flag = campClanHall.points and campClanHall.points.flag

	if flag and pixel:get("camp_ClanHall_flag") and pixel:get("camp_ClanHall_flag_cloth") then
		local clanHallFlag = pixel:object(
			layers.Players,
			v16.x + (flag[1] - v18) * unit,
			v17 + (flag[2] - v19) * unit,
			Shapes.depth(v17) + 1
		)

		clanHallFlag.Name = "ClanHallFlag"
		pixel:sprite(clanHallFlag, "camp_ClanHall_flag_cloth", 1)
		pixel:sprite(clanHallFlag, "camp_ClanHall_flag", 2)
	end
end

return PlazaView