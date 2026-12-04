local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapGeometry = require(ReplicatedStorage.Shared.MapGeometry)
local PixelBody = require(ReplicatedStorage.Shared.Util.PixelBody)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Create = require(script.Parent.Parent.UI.Create)
local EscapeViews = require(script.Parent.EscapeViews)
local LabFireViews = require(script.Parent.LabFireViews)
local Fx = require(script.Parent.Parent.Fx)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local LabPatternViews = require(script.Parent.LabPatternViews)
local MechViews = require(script.Parent.MechViews)
local OverseerViews = require(script.Parent.OverseerViews)
local LowEnd = require(script.Parent.Parent.LowEnd)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Shapes = require(script.Parent.Parent.Shapes)
local Music = require(script.Parent.Parent.Music)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sounds = require(script.Parent.Parent.Sounds)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Style = require(script.Parent.Parent.UI.Style)

local overseer = Raid.overseer

local _ = { closed = 1, half = 2, open = 3 }

local color = Color3.fromRGB(150, 230, 210)
local color2 = Color3.fromRGB(255, 120, 100)
local color3 = Color3.fromRGB(255, 220, 90)
local color4 = Color3.fromRGB(70, 78, 92)
local color5 = Color3.fromRGB(24, 20, 37)
local color6 = Color3.fromRGB(240, 196, 40)
local color7 = Color3.fromRGB(255, 50, 40)
local color8 = Color3.fromRGB(190, 230, 255)
local color9 = Color3.fromRGB(255, 70, 60)

local _ = {
	gap = 74,
	firstGap = 92,
	cells = 2,
	firstCells = 3,
	edge = 50,
	max = 14,
	flow = 1.1,
	head = 0.22,
	dim = 0.25,
	blink = 0.38,
	text = 40,
	firstText = 56,
	arrowLift = 24
}

local color10 = Color3.fromRGB(255, 230, 60)

local color11 = Color3.fromRGB(255, 40, 30)

local v = { 0.18, 0.42 }

local color12 = Color3.fromRGB(255, 236, 200)

local v2 = {
	tank = {
		size = { 16, 24 },
		color = Color3.fromRGB(90, 210, 255)
	},
	console = {
		size = { 12, 10 },
		color = Color3.fromRGB(80, 235, 190)
	},
	door = {
		size = { 10, 10 },
		color = Color3.fromRGB(255, 150, 40)
	},
	emergency = {
		size = { 12, 12 },
		color = Color3.fromRGB(255, 50, 40)
	},
	boss = {
		size = { 150, 40 },
		color = Color3.fromRGB(170, 90, 255)
	}
}

local color13 = Color3.fromRGB(255, 50, 40)
local color14 = Color3.fromRGB(60, 255, 120)

local v3 = {
	{ 14, -6 },
	{ 31, -6 },
	{ 48, -6 }
}

local v4 = {
	Ready = { "THE ZOMBIE LAB", "Get ready...", color },
	Cell1 = { "BREAK OUT!", "Clear the cell block", color },
	Hall = { "KEEP MOVING!", "Watch the vents", color },
	Cell2 = { "THE SECOND CELL BLOCK", "Clear it to open the lab", color },
	Arms = { "TAKE DOWN THE ARMS!", "Shoot the arms when they come down", color2 },
	Eye = { "THE OVERSEER!", "Hit the eye!", color2 },
	Escape = { "EVACUATE!", "The lab is going to blow! Hold on for the heli", color2 }
}

local v5 = {
	Ready = "THE LAB",
	Cell1 = "CELL BLOCK 1",
	Hall = "THE HALL",
	Cell2 = "CELL BLOCK 2",
	Arms = "THE ARMS",
	Eye = "THE OVERSEER",
	Escape = "EVACUATE"
}

local LabViews = {}
LabViews.__index = LabViews

local function play(p: string, p2: string, p3: number, p4: number?) -- 3 equivalent calls inferred from this helper
	if Sounds.has(p) then
		Sounds.play(p, p3, p4)
	else
		Sounds.play(p2, p3, p4)
	end
end

local function lab(p: string, p2: string, p3: number, p4: number?) -- 4 equivalent calls inferred from this helper
	if Sounds.has(p) then
		Sounds.play(p)
	else
		Sounds.play(p2, p3, p4)
	end
end

local function holder(parent, zIndex: number) -- 2 equivalent calls inferred from this helper
	return Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = parent
	})
end

local function block(parent, p: number, p2: number, p3: number, p4: number, color15: Color3, backgroundTransparency: number, value: number?)
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		BackgroundColor3 = color15,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		ZIndex = value or 4,
		Parent = parent
	})
end

function LabViews.new(matchView, options)
	local object = setmetatable({}, LabViews)
	object.matchView = matchView
	object.baseMap = matchView.map
	local layers = matchView.view.layers
	object.ground = holder(layers.Night, 3) -- inferred equivalent call
	object.props = holder(layers.Structures, 5) -- inferred equivalent call
	object.phase = nil
	object.eyeState = "ceiling"
	object.arms = {}
	object.gateOpen = {}
	object.gateViews = {}
	object.arrows = nil
	object.first = options and options.first == true
	local v6 = Raid.byBoss[options and options.boss or "Overseer"] or Raid.overseerBoss
	object.medalIcon = v6 and v6.medalIcon or "labMedal"
	object.medals = 0
	object.feet = {}
	object.lamps = {}
	object.artHolders = {}
	object.tankGlows = {}

	local overseerScale = Raid.overseerScale()

	for k, v7 in overseer.hitBodies or {} do
		PixelBody.setBody(k, {
			top = v7.top * overseerScale,
			bottom = v7.bottom * overseerScale
		})
	end

	object.lit = object.baseMap.dark ~= nil or object.baseMap.floorLights == true
	object:buildGates()
	object:buildLamps()
	object:buildGlows()
	local v7 = options or {}
	object.shutters = {}

	for _, v8 in v7.shutters or {} do
		if v8.id then
			object.shutters[v8.id] = v8
		end
	end

	for _, v8 in v7.gates or {} do
		object.gateOpen[v8] = true
		object:slideGate(v8, true, true)
	end

	object:applyGates()
	object:setCameraTop(v7.cameraTop)
	object:setPhase(v7.phase, true)

	if typeof(v7.clearLeft) == "number" then
		object:onCellClear({ phase = v7.phase, left = v7.clearLeft })
	end

	for _, v8 in v7.arms or {} do
		object.arms[v8.id] = { index = v8.index, state = v8.state }
	end

	if v7.eye then
		object.eyeState = v7.eye.state
		object:setEyeLines(v7.eye.lines)
	end

	for k in v7.tanks or {} do
		object:breakTank(tonumber(k) or 0, true)
	end

	if v7.waiting then
		object:showArrows(v7.waiting)
	end

	object.overseer = OverseerViews.new(object)
	object.mech = MechViews.new(matchView)
	object.patterns = LabPatternViews.new(object)
	object.patterns:start(v7.shutters, v7.jails)
	object.escape = EscapeViews.new(object)
	object.escape:start(v7.phase, v7.heli)
	object.fire = LabFireViews.new(object)

	if object.fire then
		object.fire:start(v7.fire)
	end

	if object.overseer then
		object.overseer:start(v7)
	end

	return object
end

function LabViews:now()
	return self.matchView.time
end

function LabViews:sprites()
	local pixel = self.matchView.pixel
	return pixel and pixel.sprites
end

function LabViews:placeArt(p, p2: string, p3: number, p4: number, value: number?)
	local sprites = self:sprites()
	local sprite = sprites and sprites:get(p2)

	if not sprite then
		return nil
	end

	local holder2 = sprites:holder(p, 4)
	holder2.Position = UDim2.fromScale(sprites:snap(p3), sprites:snap(p4))
	local slot = Sprites.slot(holder2, 1)
	sprites:apply(slot, sprite, value or 1, false, 1, 0, 0)
	table.insert(self.artHolders, holder2)
	return { slot = slot, sprite = sprite }
end

function LabViews:buildGates()
	for k, def in self.baseMap.labGates or {} do
		local placeArt = self:placeArt(self.props, "map_ZombieLab_gate", def.x - def.w / 2, def.y - def.h / 2, 1)

		if placeArt then
			self.gateViews[k] = { art = placeArt, lights = {}, def = def }
		else
			local lights = {}

			for _, v6 in { -1, 1 } do
				table.insert(lights, block(self.props, def.x + v6 * (def.w / 2 + 14), def.y, 12, 18, color7, 0.7, 6))
			end

			local v6 = block(self.props, def.x, def.y, def.w, def.h, color4, 0, 4)
			Create("UIStroke", {
				Color = color5,
				Thickness = 2,
				LineJoinMode = Enum.LineJoinMode.Miter,
				Parent = v6
			})

			for i = 1, 4 do
				Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale((i - 0.5) / 4, 0.5),
					Size = UDim2.fromScale(0.125, 0.7),
					BackgroundColor3 = color6,
					BorderSizePixel = 0,
					ZIndex = 5,
					Parent = v6
				})
			end

			self.gateViews[k] = { root = v6, lights = lights, def = def }
		end
	end
end

function LabViews:glowAt(p: string, p2: number, p3: number, list, color15: Color3)
	local sprites = self:sprites()

	if not sprites then
		return nil
	end

	local holder2 = sprites:holder(self.matchView.view.layers.Night, 2)
	holder2.Position = UDim2.fromScale(sprites:snap(p2), sprites:snap(p3))
	local v6 = if typeof(list) == "table" then list[1] else list

	if typeof(list) == "table" then
		list = list[2]
	end

	local v7 = Glow.attach(holder2, p, math.max(v6, list), color15)

	if not v7 then
		holder2:Destroy()
		return nil
	end

	v7.Size = UDim2.fromOffset(v6, list)
	table.insert(self.artHolders, holder2)
	return holder2
end

function LabViews:buildGlows()
	if not self.lit then
		return
	end

	local sprites = self:sprites()

	if not sprites then
		return
	end

	local baseMap = self.baseMap
	local reduced = LowEnd.reduced()
	local count = 0
	local function keep(): boolean -- 6 equivalent calls inferred from this helper
		count += 1
		return not reduced or count % 2 == 1
	end

	local minX = baseMap.bounds.minX
	local minY = baseMap.bounds.minY
	local art = baseMap.art or baseMap.id

	local v6 = minY - (baseMap.floorAbove or 0)
	local v7 = 1
	local v8 = false

	while true do
		local v9 = sprites:get(`map_{art}_floor_{v7}`)

		if not v9 then
			break
		end

		local glow = v9.points and v9.points.glow

		if typeof(glow) == "table" then
			for _, v10 in glow do
				v8 = true

				if not keep() then -- inferred equivalent call
					continue
				end

				local color15 = v10.color or { 255, 255, 255 }
				self:glowAt(
					"labNeon",
					minX + (v10.x + 0.5) * sprites.unit,
					v6 + (v10.y + 0.5) * sprites.unit,
					(v10.r or 8) * 2,
					Color3.fromRGB(color15[1], color15[2], color15[3])
				)
			end
		end

		v6 += v9.frames[1][4] * sprites.unit
		v7 += 1
	end

	for _, v9 in baseMap.props do
		local kind = v9.kind

		if kind == "SpecimenTank" then
			if keep() then -- inferred equivalent call
				self.tankGlows[v9.tank] = self:glowAt("labNeon", v9.x, v9.y - v9.h / 2, v2.tank.size, v2.tank.color)
			end
		elseif not v8 then
			if kind == "LabTank" then
				if keep() then -- inferred equivalent call
					self:glowAt("labNeon", v9.x, v9.y - v9.h / 2, v2.tank.size, v2.tank.color)
				end
			elseif kind == "LabConsole" then
				if keep() then -- inferred equivalent call
					self:glowAt("labNeon", v9.x, v9.y - v9.h * 0.25, v2.console.size, v2.console.color)
				end
			elseif kind == "LabDoor" and keep() then -- inferred equivalent call
				self:glowAt("labNeon", v9.x, v9.y - v9.h / 2 + v9.h * 0.12, v2.door.size, v2.door.color)
			end
		end
	end

	if not v8 then
		for _, lamp in self.lamps do
			if not keep() then -- inferred equivalent call
				continue
			end

			local position = lamp.glow.Position
			self:glowAt("labNeon", position.X.Scale, position.Y.Scale, v2.emergency.size, v2.emergency.color)
		end
	end

	local eye = baseMap.overseer and baseMap.overseer.eye

	if eye and not v8 then
		self:glowAt("labBoss", eye.x, minY - (baseMap.floorAbove or 0) / 2, v2.boss.size, v2.boss.color)
	end

	local mapZombieLabGate = sprites:get("map_ZombieLab_gate")
	local v9 = v3

	if mapZombieLabGate and mapZombieLabGate.points and typeof(mapZombieLabGate.points.lamps) == "table" then
		local anchor = mapZombieLabGate.anchor or { 0, 0 }
		v9 = {}

		for _, lamp in mapZombieLabGate.points.lamps do
			table.insert(v9, { (lamp[1] or lamp.x) - anchor[1], (lamp[2] or lamp.y) - anchor[2] })
		end
	end

	for k, gateView in self.gateViews do
		local def = gateView.def
		gateView.lampGlows = {}

		for _, v10 in v9 do
			local v11 = def.x - def.w / 2 + v10[1] * sprites.unit
			local v12 = def.y - def.h / 2 + v10[2] * sprites.unit

			local v13 = if self.gateOpen[k] then color14 else color13
			local glowAt = self:glowAt("labGate", v11, v12, 12, v13)

			local glow = glowAt and glowAt:FindFirstChild("Glow")

			if glow then
				table.insert(gateView.lampGlows, glow)
			end
		end
	end
end

function LabViews:setGateLamps(p: number, flag: boolean)
	local gateView = self.gateViews[p]

	for _, v6 in gateView and gateView.lampGlows or {} do
		local imageColor = if flag then color14 else color13
		v6.ImageColor3 = imageColor
	end
end

function LabViews:buildLamps()
	if not self.lit then
		return
	end

	for _, v6 in self.baseMap.labRooms or {} do
		local v7

		if v6.right - v6.left < 200 then
			v7 = {
				{ (v6.left + v6.right) / 2, v6.top + 20 },
				{ (v6.left + v6.right) / 2, v6.bottom - 20 }
			}
		else
			v7 = {
				{ v6.left + 20, v6.top + 20 },
				{ v6.right - 20, v6.top + 20 },
				{ v6.left + 20, v6.bottom - 20 },
				{ v6.right - 20, v6.bottom - 20 }
			}
		end

		for _, v8 in v7 do
			local glow = Fx.glow(self.ground, v8[1], v8[2], 110, 110, color11, v[1], 2)

			table.insert(self.lamps, {
				glow = glow,
				phase = math.random() * 2.4
			})
		end
	end
end

function LabViews:slideGate(p: number, open: boolean, flag: boolean?)
	local gateView = self.gateViews[p]

	if not gateView then
		return
	end

	gateView.open = open
	self:setGateLamps(p, open)

	if gateView.art then
		local v6 = open and 3 or 1

		if flag then
			self:sprites():apply(gateView.art.slot, gateView.art.sprite, v6, false, 1, 0, 0)
			gateView.halfUntil = nil
		else
			self:sprites():apply(gateView.art.slot, gateView.art.sprite, 2, false, 1, 0, 0)
			gateView.halfUntil = self:now() + 0.15
		end
	else
		local slideStart

		if flag then
			slideStart = self:now() - 0.5
		else
			slideStart = self:now()
		end

		gateView.slideStart = slideStart
		gateView.root.Visible = true
	end
end

function LabViews:applyGates()
	local matchView = self.matchView
	local baseMap = self.baseMap
	local clone = table.clone(baseMap)
	local tiles = baseMap.tiles

	for k, v6 in baseMap.labGates or {} do
		if self.gateOpen[k] then
			tiles = Raid.labGateTiles(tiles, v6, true)
		end
	end

	local props = {}

	for _, v6 in baseMap.props do
		if v6.kind ~= "SecurityDoor" or not self.gateOpen[v6.gate] then
			table.insert(props, v6)
		end
	end

	for _, v6 in self.shutters or {} do
		tiles = Raid.labShutterTiles(tiles, v6)
		local labShutterRect, v7, v8, v9 = Raid.labShutterRect(baseMap, v6)
		table.insert(props, {
			kind = "Shutter",
			x = labShutterRect,
			y = v7,
			w = v8,
			h = v9
		})
	end

	clone.tiles = tiles
	clone.props = props
	clone.camera = matchView.map and matchView.map.camera or baseMap.camera
	matchView.map = clone
	matchView.geometry = MapGeometry.new(clone)
end

function LabViews:setShutter(p: number, data)
	self.shutters[p] = data and {
		col = data.col,
		row = data.row,
		cols = data.cols,
		rows = data.rows
	} or nil
	self:applyGates()
end

function LabViews:setCameraTop(p: number?)
	local matchView = self.matchView
	local camera = self.baseMap.camera or self.baseMap.bounds

	if matchView.map == self.baseMap then
		matchView.map = table.clone(self.baseMap)
	end

	matchView.map.camera = {
		minX = camera.minX,
		maxX = camera.maxX,
		minY = p or camera.minY,
		maxY = camera.maxY
	}
end

local function fillsOf(folder)
	local descendants = {}

	for _, descendant in folder:GetDescendants() do
		if descendant.Name == "Fill" then
			table.insert(descendants, descendant)
		end
	end

	return descendants
end

function LabViews:showArrows(gate: number)
	self:clearArrows()
	local baseMap = self.baseMap
	local v6 = baseMap.labGates and baseMap.labGates[gate]

	if not v6 then
		return
	end

	local first = self.first
	local v7 = PixelUi.worldUnit() * (first and 3 or 2)
	local v8 = first and 92 or 74
	local v9 = baseMap.labOrder and baseMap.labOrder[gate]
	local v10 = v9 and baseMap.labRooms and baseMap.labRooms[v9]
	local v11 = v6.y + v6.h / 2 + v8 * 0.6
	local v12

	if v10 then
		v12 = v10.bottom - 50
	else
		v12 = v11 + v8 * 2
	end

	local list = {}

	while v11 <= v12 and #list < 14 do
		local chevron = PixelUi.chevron(self.ground, Style.color.guide, Shapes.OUTLINE, v7, 6)
		PixelUi.pointChevron(chevron, -90)
		chevron.Position = UDim2.fromScale(v6.x, v11)
		table.insert(list, { root = chevron, fills = fillsOf(chevron), lit = nil })
		v11 += v8
	end

	local textSize = first and 56 or 40
	local v13 = Create("Frame", {
		Name = "LabGoSign",
		Position = UDim2.fromScale(v6.x, v6.y - 6),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = self.matchView.view.layers.Text
	})

	local label = Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(textSize * 3, textSize * 1.2),
		BackgroundTransparency = 1,
		Text = "GO",
		FontFace = Style.font.display,
		TextSize = textSize,
		TextColor3 = color10,
		TextStrokeColor3 = Shapes.OUTLINE,
		TextStrokeTransparency = 0,
		ZIndex = 52,
		Parent = v13
	})

	local chevron = PixelUi.chevron(v13, Style.color.guide, Shapes.OUTLINE, v7, 51)
	PixelUi.pointChevron(chevron, -90)
	chevron.Position = UDim2.fromOffset(0, -textSize * 1.15)
	local matchView = self.matchView

	if not self.routeArrow and matchView.dropViews then
		self.routeArrow = matchView.dropViews:createArrow({
			icon = "pin",
			color = Style.color.guide
		})
	end

	self.arrows = {
		gate = gate,
		at = self:now(),
		list = list,
		sign = { root = v13, label = label, fills = fillsOf(chevron), on = nil },
		x = v6.x,
		y = v6.y
	}
end

function LabViews:clearArrows()
	if self.arrows then
		for _, item in self.arrows.list do
			item.root:Destroy()
		end

		self.arrows.sign.root:Destroy()
		self.arrows = nil
	end

	if self.routeArrow then
		Pool.hide(self.routeArrow.root)
	end
end

function LabViews:updateArrows(p: number)
	local arrows = self.arrows

	if not arrows then
		return
	end

	local count = #arrows.list
	local v6 = (p - arrows.at) / 1.1 % 1

	for k, item in arrows.list do
		local lit = (v6 - (not (count > 1) and 1 or (count - k) / (count - 1))) % 1 < 0.22

		if lit == item.lit then
			continue
		end

		item.lit = lit

		for _, fill in item.fills do
			local paintRun = PixelUi.paintRun
			local v7 = if lit then color10 else Style.color.guide
			paintRun(fill, v7, lit and 0 or 0.25)
		end
	end

	local sign = arrows.sign
	local on = math.floor((p - arrows.at) / 0.38) % 2 == 0

	if on ~= sign.on then
		sign.on = on
		sign.label.TextTransparency = on and 0 or 0.6
		sign.label.TextStrokeTransparency = on and 0 or 0.6

		for _, fill in sign.fills do
			local paintRun = PixelUi.paintRun
			local v7 = if on then color10 else Style.color.guide
			paintRun(fill, v7, on and 0 or 0.5)
		end
	end

	local matchView = self.matchView

	if self.routeArrow and matchView.dropViews then
		matchView.dropViews:drawArrow({
			x = arrows.x,
			y = arrows.y + 24,
			arrow = self.routeArrow
		}, matchView.view:getScreenSize())
	end
end

function LabViews:breakTank(p: number, flag: boolean?)
	for _, v6 in self.baseMap.props do
		if v6.kind == "SpecimenTank" and v6.tank == p then
			local dark = self.baseMap.dark
			local layers = self.matchView.view.layers
			local tankGlow = self.tankGlows[p]

			if tankGlow then
				tankGlow:Destroy()
				self.tankGlows[p] = nil
			end

			local v7 = if self.lit then layers.Night else layers.Ground
			local placeArt = self:placeArt(v7, "map_ZombieLab_tank_broken", v6.x - v6.w / 2, v6.y - v6.h / 2)

			if placeArt then
				local v8 = not dark and 1 or math.clamp(dark.transparency or 0.65, 0, 1)

				if v8 < 1 and placeArt.slot:IsA("ImageLabel") then
					placeArt.slot.ImageColor3 = Color3.new(v8, v8, v8)
				end
			else
				block(self.props, v6.x, v6.y, v6.w, v6.h, color5, 0.45, 6)

				for i = 1, 4 do
					block(
						self.props,
						v6.x + (math.random() - 0.5) * v6.w * 1.4,
						v6.y + (math.random() - 0.5) * v6.h * 1.4,
						i + 6,
						4,
						color8,
						0.1,
						7
					)
				end
			end

			break
		end
	end

	if not flag then
		play("Break", "Impact", 0.8, 0.9) -- inferred equivalent call
	end
end

function LabViews:setPhase(phase: string?, flag: boolean)
	if not phase or phase == self.phase then
		return
	end

	self.phase = phase
	self.clearShown = nil
	local matchView = self.matchView

	if matchView.hud.setRaid then
		local v6 = v4[phase]
		matchView.hud:setRaid(v5[phase] or "RAID", not v6 and "" or v6[2])
	end

	if matchView.hud.setRaidBossName then
		matchView.hud:setRaidBossName("THE OVERSEER")
	end

	self:setMedals(Raid.overseer.rewards[phase])

	if phase ~= "Ready" then
		self:clearArrows()
	end

	self:phaseMusic(phase)
	local v6 = v4[phase]

	if flag or not v6 then
		return
	end

	matchView.hud:showBanner(v6[1], v6[3], 3, v6[2])

	if phase == "Arms" or phase == "Eye" then
		if Sounds.has("Boss") then
		end

		Sounds.play("Boss", 0.7, 0.9)
	end

	if phase == "Escape" and self.escape then
		self.escape:meltdown(false)
	end
end

function LabViews:setMedals(p)
	if p then
		self.medals = math.max(self.medals, p.medals or 0)
	end

	local hud = self.matchView.hud

	if hud.setRaidMedalIcon then
		hud:setRaidMedalIcon(self.medalIcon)
	end

	if hud.setRaidStage then
		hud:setRaidStage(nil, 0, self.medals)
	end
end

function LabViews:phaseMusic(p: string)
	local matchView = self.matchView

	if matchView.over then
		return
	end

	if p == "Arms" or p == "Eye" then
		if not self.bossMusicOn then
			self.bossMusicOn = true
			matchView:bossMusic(true)
			matchView.bossMusicSeen = false
			matchView.raidBossMusic = true
		end
	elseif p == "Escape" then
		local escapeMusic = self.baseMap.escapeMusic

		if escapeMusic and Music.has(escapeMusic) then
			Music.play(escapeMusic)
		end
	end
end

function LabViews:onPhase(p)
	self:setCameraTop(p.cameraTop)
	self:setPhase(p.phase, false)
end

function LabViews:onCellClear(p)
	local left = tonumber(p.left)

	if not left or p.phase ~= self.phase or left <= 0 then
		return
	end

	local hud = self.matchView.hud

	if hud.setRaidClear then
		hud:setRaidClear(left)
	elseif hud.setRaid then
		local v6 = not self.clearShown
		hud:setRaid(`CLEAR THE CELL!  {left} LEFT`, "Take out the rest to open the door")

		if v6 then
			self.clearShown = true
			hud:showBanner("CLEAR THE CELL!", color, 2.5, "No more are coming. Take out the rest!")
		end
	end
end

function LabViews:onTank(p)
	self:breakTank(tonumber(p.tank) or 0, false)
end

function LabViews:onGate(data)
	local gate = tonumber(data.gate)

	if not gate then
		return
	end

	local v6 = data.state == "open"
	self.gateOpen[gate] = v6 and true or nil
	self:slideGate(gate, v6, false)
	self:applyGates()
	self:setCameraTop(data.cameraTop)

	if v6 then
		self:showArrows(gate)

		if self.matchView.hud.setRaid then
			self.matchView.hud:setRaid("MOVE UP!", "The door is open")
		else
			self.matchView.hud:showBanner("GO!", color, 3, "The door is open. Move up!")
		end

		lab("LabGate", "MechPowerUp", 0.7, 0.8) -- inferred equivalent call
	else
		if self.arrows and self.arrows.gate == gate then
			self:clearArrows()
		end

		play("AbomSmash", "Impact", 0.5, 0.7) -- inferred equivalent call
	end
end

function LabViews:onArm(data)
	if data.state ~= "up" and data.state ~= "down" then
		self.patterns:clearArmMark(data.index)
	end

	if self.overseer then
		self.overseer:onArm(data)
	end

	local id = data.id

	if data.state == "dead" then
		local arm = self.arms[id]

		if arm and arm.mark then
			arm.mark:Destroy()
		end

		self.arms[id] = nil
		lab("LabArmCollapse", "Explosion", 0.6, 1.1) -- inferred equivalent call
	else
		local v6 = self.arms[id] or { index = data.index }
		self.arms[id] = v6
		v6.state = data.state

		if v6.mark then
			v6.mark:Destroy()
			v6.mark = nil
		end

		if data.state == "down" then
			local overseer2 = self.baseMap.overseer
			local v7 = overseer2 and overseer2.arms[data.index or v6.index or 1]

			if v7 and not self.overseer then
				v6.mark = block(self.ground, v7.down.x, v7.down.y + 40, 120, 16, color9, 0.55, 4)
				v6.markUntil = self:now() + (data.time or 2.5)
			end

			if not data.x then
				lab("LabArmDown", "AbomSmash", 0.6, 1.1) -- inferred equivalent call
			end
		end
	end
end

function LabViews:setEyeLines(value: number?)
	local hud = self.matchView.hud

	if typeof(value) == "number" and value > 0 and hud.setRaidHeadLines then
		hud:setRaidHeadLines(value)
	end
end

function LabViews:onEye(p)
	self:setEyeLines(p.lines)

	if self.overseer then
		self.overseer:onEye(p)
	end

	self.eyeState = p.state or self.eyeState

	if p.state == "dead" then
		self.patterns:clearLasers()
		self.patterns:clearFloor()
	end

	if p.state == "rage" then
		self.matchView.hud:showBanner("THE OVERSEER IS ENRAGED!", color2, 2.5)
		play("Boss", "Boss", 0.8, 1.1) -- inferred equivalent call
	end
end

function LabViews:onClear(_)
	self.cleared = true
	self:setMedals(Raid.overseer.rewards.Clear)

	if self.overseer then
		self.overseer:onClear()
	end

	local matchView = self.matchView

	if self.phase == "Escape" and matchView.hud.setRaid then
		matchView.hud:setRaid("ESCAPED!", "You made it out of the lab!")
	elseif matchView.hud.setRaidText then
		matchView.hud:setRaidText("THE OVERSEER IS DOWN!")
	end

	local function banner() -- 1 equivalent call inferred from this helper
		if matchView.hud.banner and matchView.hud.banner.Parent then
			matchView.hud:showBanner(
				"RAID CLEAR!",
				color3,
				3,
				self.phase == "Escape" and "You escaped the lab!" or "The Overseer is down!"
			)
		end
	end
	local blowEnd = self.escape and self.escape.blowEnd

	if blowEnd and self:now() < blowEnd then
		task.delay(blowEnd - self:now() + 0.2, banner)
		return
	end

	banner() -- inferred equivalent call
end

function LabViews:onSentryAim(p)
	self.mech:onSentryAim(p)
end

function LabViews:onDroneDash(p)
	self.mech:onDroneDash(p)
end

function LabViews:onShieldFace(p)
	self.mech:onShieldFace(p)
end

function LabViews:onShieldHit(p)
	self.mech:onShieldHit(p)
end

function LabViews:onArmAim(p)
	if self.overseer then
		self.overseer:onArmAim(p)
	end

	self.patterns:onArmAim(p)
end

function LabViews:onArmLock(p)
	if self.overseer then
		self.overseer:onArmLock(p)
	end

	self.patterns:onArmLock(p)
end

function LabViews:onArmSlam(p)
	if self.overseer then
		self.overseer:onArmSlam(p)
	end

	self.patterns:onArmSlam(p)

	if not self.overseer then
		task.delay(p.time or 0.3, function()
			lab("LabArmDown", "AbomSmash", 0.6, 1.1) -- inferred equivalent call
		end)
	end
end

function LabViews:onCarry(p)
	if self.overseer then
		self.overseer:onCarry(p)
	end

	self.patterns:onCarry(p)
end

function LabViews:onGrabEnd(p)
	self.patterns:onGrabEnd(p)
end

function LabViews:onLaser(p)
	self.patterns:onLaser(p)
end

function LabViews:onFloor(p)
	self.patterns:onFloor(p)
end

function LabViews:onShutter(p)
	self.patterns:onShutter(p)
end

function LabViews:onDrones(p)
	self.patterns:onDrones(p)
end

function LabViews:onJail(p)
	self.patterns:onJail(p)
end

function LabViews:onShotWarn(p)
	self.patterns:onShotWarn(p)
end

function LabViews:onShots(p)
	self.patterns:onShots(p)
end

function LabViews:onCrush(p)
	if self.overseer then
		self.overseer:onCrush(p)
	end
end

function LabViews:onDebris(p)
	self.patterns:onDebris(p)
end

function LabViews:onBlast(p)
	self.patterns:onBlast(p)
end

function LabViews.onDecoFire(p, p2)
	if p.fire then
		p.fire:onDeco(p2.spots)
	end
end

function LabViews.onFirePool(p, p2)
	if p.fire then
		p.fire:onPool(p2)
	end
end

function LabViews:onScorch(p)
	if self.fire then
		self.fire:onScorch(p)
	end
end

function LabViews:onNpcShot(p: number, p2: number, p3: number)
	if self.escape then
		self.escape:onNpcShot(p, p2, p3)
	end
end

function LabViews:onHeli(p)
	self.escape:onHeli(p)
end

function LabViews:onBoard(p)
	self.escape:onBoard(p)
end

function LabViews:onNpcHang(p)
	self.escape:onNpcHang(p)
end

function LabViews:isBoarded(p: number)
	return self.escape ~= nil and self.escape:isBoarded(p)
end

LabViews.handlers = {
	LabArmAim = "onArmAim",
	LabArmLock = "onArmLock",
	LabArmSlam = "onArmSlam",
	LabCarry = "onCarry",
	LabGrabEnd = "onGrabEnd",
	LabLaser = "onLaser",
	LabFloor = "onFloor",
	LabShutter = "onShutter",
	LabDrones = "onDrones",
	LabJail = "onJail",
	LabShotWarn = "onShotWarn",
	LabShots = "onShots",
	LabHeli = "onHeli",
	LabDebris = "onDebris",
	LabBlast = "onBlast",
	LabDecoFire = "onDecoFire",
	LabFirePool = "onFirePool",
	LabScorch = "onScorch",
	LabCrush = "onCrush",
	LabBoard = "onBoard",
	LabNpcHang = "onNpcHang",
	SentryAim = "onSentryAim",
	DroneDash = "onDroneDash",
	ShieldFace = "onShieldFace",
	ShieldHit = "onShieldHit",
	LabPhase = "onPhase",
	LabClear = "onCellClear",
	LabTank = "onTank",
	LabGate = "onGate",
	LabArm = "onArm",
	LabEye = "onEye",
	RaidClear = "onClear"
}

function LabViews:update(p: number)
	local now = self:now()

	if self.overseer then
		self.overseer:update(p)
	end

	self.mech:update(p)
	self.patterns:update(p)
	self.escape:update(p)

	if self.fire then
		self.fire:update(p)
	end

	if #self.lamps > 0 and (self.lampAt or 0) <= now then
		self.lampAt = now + 0.1
		local v6 = self.phase == "Escape" and 0.7 or 2.4

		for _, lamp in self.lamps do
			local v7 = math.sin((now + lamp.phase) / v6 * 3.141592653589793 * 2) * 0.5 + 0.5
			lamp.glow.ImageTransparency = 1 - (v[1] + (v[2] - v[1]) * v7)
		end
	end

	self:updateFeet()

	for k, gateView in self.gateViews do
		local v6 = self.gateOpen[k] and math.floor(now * 2 * 2) % 2 == 0

		for _, light in gateView.lights do
			local backgroundTransparency = v6 and 0 or 0.7

			if light.BackgroundTransparency ~= backgroundTransparency then
				light.BackgroundTransparency = backgroundTransparency
			end
		end

		if gateView.halfUntil and gateView.halfUntil <= now then
			gateView.halfUntil = nil
			local v7 = gateView.open and 3 or 1
			self:sprites():apply(gateView.art.slot, gateView.art.sprite, v7, false, 1, 0, 0)
		end

		if not gateView.slideStart then
			continue
		end

		local v7 = math.clamp((now - gateView.slideStart) / 0.5, 0, 1)
		local v8

		if gateView.open then
			v8 = 1 - v7
		else
			v8 = v7
		end

		local def = gateView.def
		gateView.root.Size = UDim2.fromScale(def.w, def.h * v8)
		gateView.root.Position = UDim2.fromScale(def.x, def.y - def.h / 2 * (1 - v8))

		if not (v7 >= 1) then
			continue
		end

		gateView.slideStart = nil
		gateView.root.Visible = not gateView.open
	end

	self:updateArrows(now)

	for _, arm in self.arms do
		if not (arm.mark and arm.markUntil and arm.markUntil <= now) then
			continue
		end

		arm.mark:Destroy()
		arm.mark = nil
	end
end

function LabViews:updateFeet()
	if not self.lit then
		return
	end

	local views = self.matchView.players and self.matchView.players.views or {}

	for k, view in views do
		local v6 = self.feet[k]

		if not v6 then
			v6 = Fx.glow(self.ground, view.x, view.y, 150, 80, color12, 0.32, 1)
			self.feet[k] = v6
		end

		local udim = UDim2.fromScale(view.x, view.y)

		if v6.Position ~= udim then
			v6.Position = udim
		end

		local visible = not self.escape:isBoarded(k)

		if v6.Visible ~= visible then
			v6.Visible = visible
		end
	end

	for k, foot in self.feet do
		if views[k] then
			continue
		end

		foot:Destroy()
		self.feet[k] = nil
	end
end

function LabViews.noteBoss(p, p2: number, p3: number, p4): boolean
	local def = p4 and p4.def

	if def and def.name == "The Overseer" then
		return p.eyeState == "ceiling"
	end

	p.matchView.enemies:setHp(p2, p3)
	return true
end

function LabViews.flushBosses(_) end

function LabViews:cameraPull(p: number, p2: number, p3: number)
	if self.overseer then
		return (self.overseer:cameraPull(p, p2, p3))
	end

	return 0
end

function LabViews.cameraLead(_, _: number, _: number, _: number): number
	return 0
end

function LabViews.headDeath(_, _): boolean
	return false
end

function LabViews.slowAt(_, _: number, _: number): number
	return 1
end

function LabViews.pullX(_): number
	return 0
end

function LabViews:destroy()
	self.dead = true

	if self.overseer then
		self.overseer:destroy()
	end

	self.mech:destroy()
	self.patterns:destroy()
	self.escape:destroy()

	if self.fire then
		self.fire:destroy()
	end

	self:clearArrows()

	if self.routeArrow then
		self.routeArrow.root:Destroy()
	end

	self.ground:Destroy()
	self.props:Destroy()

	for _, artHolder in self.artHolders do
		artHolder:Destroy()
	end
end

return LabViews