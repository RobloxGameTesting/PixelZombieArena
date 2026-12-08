local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Shop = require(ReplicatedStorage.Shared.Defs.Shop)
local Poison = require(ReplicatedStorage.Shared.Defs.Poison)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Flames = require(script.Parent.Parent.Flames)
local Fx = require(script.Parent.Parent.Fx)
local Shapes = require(script.Parent.Parent.Shapes)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Haptics = require(script.Parent.Parent.Haptics)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)

local v = {
	shadow = Color3.new(0, 0, 0),
	plank = Color3.fromRGB(150, 108, 64),
	plankLight = Color3.fromRGB(176, 132, 84),
	plankDark = Color3.fromRGB(112, 78, 46),
	plankEdge = Color3.fromRGB(92, 64, 38),
	post = Color3.fromRGB(104, 72, 44),
	wire = Color3.fromRGB(180, 182, 188),
	mine = Color3.fromRGB(62, 64, 70),
	mineTop = Color3.fromRGB(88, 92, 100),
	mineRim = Color3.fromRGB(34, 36, 40),
	lightOn = Color3.fromRGB(255, 70, 60),
	lightOff = Color3.fromRGB(96, 40, 40),
	steel = Color3.fromRGB(78, 88, 104),
	steelLight = Color3.fromRGB(116, 128, 146),
	steelDark = Color3.fromRGB(38, 42, 52),
	hp = Color3.fromRGB(240, 200, 80),
	plate = Color3.fromRGB(128, 136, 148),
	plateLight = Color3.fromRGB(168, 176, 186),
	plateSeam = Color3.fromRGB(86, 92, 102),
	hazard = Color3.fromRGB(236, 188, 52),
	tank = Color3.fromRGB(206, 62, 50),
	trapPlate = Color3.fromRGB(58, 66, 80),
	bunkerTop = Color3.fromRGB(140, 144, 110),
	bunkerTopLight = Color3.fromRGB(172, 176, 138),
	bunkerCupola = Color3.fromRGB(154, 158, 122),
	bunkerLeft = Color3.fromRGB(118, 122, 92),
	bunkerFront = Color3.fromRGB(98, 102, 76),
	bunkerRight = Color3.fromRGB(78, 82, 60),
	bunkerSeam = Color3.fromRGB(70, 74, 54),
	bunkerLip = Color3.fromRGB(150, 154, 118),
	bunkerSlit = Color3.fromRGB(18, 20, 16),
	seatOff = Color3.fromRGB(40, 54, 40),
	seatOn = Color3.fromRGB(120, 240, 140),
	seatText = Color3.fromRGB(236, 236, 228),
	coil = Color3.fromRGB(196, 112, 60),
	coilLight = Color3.fromRGB(232, 152, 92),
	orb = Color3.fromRGB(120, 200, 255),
	orbOn = Color3.fromRGB(235, 250, 255),
	overclock = Color3.fromRGB(44, 232, 245),
	trapCoil = Color3.fromRGB(86, 150, 204),
	trapOn = Color3.fromRGB(160, 236, 255),
	trapOff = Color3.fromRGB(40, 72, 104),
	tankLight = Color3.fromRGB(240, 110, 92),
	medFront = Color3.fromRGB(226, 230, 234),
	medTop = Color3.fromRGB(246, 248, 250),
	medCross = Color3.fromRGB(222, 56, 52),
	medLight = Color3.fromRGB(70, 150, 90),
	medLightOn = Color3.fromRGB(150, 255, 170),
	heal = Color3.fromRGB(110, 232, 140),
	healCore = Color3.fromRGB(226, 255, 230),
	ice = Color3.fromRGB(170, 228, 255),
	iceLight = Color3.fromRGB(236, 250, 255),
	frost = Color3.fromRGB(150, 222, 255),
	ventDrum = Color3.fromRGB(64, 66, 72),
	ventStripe = Color3.fromRGB(235, 200, 50),
	ventLight = Poison.colors.dim,
	ventLightOn = Poison.colors.core,
	gas = Poison.colors.gas
}

local v2 = { 0.45, 0.9 }

local v3 = { v.plank, v.post, v.plankEdge }
local color = Color3.fromRGB(196, 186, 160)
local v4 = { color, v.bunkerFront, v.bunkerSeam }
local v5 = { v.steel, v.steelLight, v.steelDark }

local udim = UDim.new(0, 2)

local landDelay = Gear.Bunker.landDelay

local color2 = Color3.fromRGB(236, 226, 190)
local color3 = Color3.fromRGB(255, 226, 120)

local color4 = Color3.fromRGB(170, 230, 255)

local color5 = Color3.fromRGB(25, 25, 25)
local color6 = Color3.new(1, 1, 1)

local Firing = Snapshot.StructureFlag.Firing
local Overclocked = Snapshot.StructureFlag.Overclocked

local v6 = { "fx_flame_puff", "fx_flameball" }

local v7 = { fx_flame_puff = true }

local v8 = { fx_flame_puff = 3 }

local v9 = { 0.92, 1.06 }

local v10 = {
	{ 0.5, 0 },
	{ 0.667, 0.2 },
	{ 0.833, 0.5 },
	{ 1, 0.75 }
}

local stops2 = {
	{ 0, Color3.fromRGB(255, 246, 196) },
	{ 0.22, Color3.fromRGB(255, 204, 84) },
	{ 0.5, Color3.fromRGB(255, 128, 44) },
	{ 0.78, Color3.fromRGB(220, 70, 36) },
	{ 1, Color3.fromRGB(74, 58, 52) }
}

local StructureViews = {}
StructureViews.__index = StructureViews
StructureViews.TESLA_ORB_HEIGHT = 30

local function part(parent, p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, options)
	local v11 = options or {}
	local parent2 = Create("Frame", {
		AnchorPoint = v11.anchor or Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p4),
		Rotation = v11.rotation or 0,
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = v11.transparency or 0,
		BorderSizePixel = 0,
		ZIndex = v11.z or 1,
		Parent = parent
	})

	if v11.round then
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	elseif v11.corner then
		Create("UICorner", { CornerRadius = v11.corner, Parent = parent2 })
	end

	local color7 = v11.stroke

	if not color7 then
		color7 = if v11.outline then Shapes.OUTLINE else nil
	end

	if color7 then
		Create("UIStroke", {
			Color = color7,
			Thickness = v11.strokeThickness or Shapes.LINE,
			Parent = parent2
		})
	end

	return parent2
end

local function shadow(p, size: number, size2: number, p2: number) -- 1 equivalent call inferred from this helper
	return Fx.shadow(p, 0, 0, size, size2, {
		offset = true,
		dx = p2 * 3 + 2,
		dy = p2 * 2 + 1,
		alpha = 0.32,
		z = 1
	})
end

local function lookOf(p: number) -- 1 equivalent call inferred from this helper
	if p < 0.8 then
		return p / 0.8 * 0.5
	end

	return (p - 0.8) / 0.19999999999999996 * 0.5 + 0.5
end

local function jetColor(p: number, stops)
	for i = 2, #stops do
		local item = stops[i]

		if p <= item[1] then
			local item2 = stops[i - 1]
			return item2[2]:Lerp(item[2], (p - item2[1]) / (item[1] - item2[1]))
		end
	end

	return stops[#stops][2]
end

local v11 = {
	normal = {
		stops = stops2,
		glow = Flames.COLORS.glow,
		ember = Flames.COLORS.ember,
		pilot = Flames.COLORS.mid
	},
	inferno = {
		puff = "fx_flame_puff_inferno",
		tint = Color3.fromRGB(255, 92, 104),
		stops = {
			{ 0, Color3.fromRGB(255, 214, 196) },
			{ 0.22, Color3.fromRGB(255, 112, 104) },
			{ 0.5, Color3.fromRGB(226, 40, 56) },
			{ 0.78, Color3.fromRGB(170, 18, 44) },
			{ 1, Color3.fromRGB(44, 32, 40) }
		},
		glow = Color3.fromRGB(226, 40, 56),
		ember = Color3.fromRGB(255, 112, 104),
		pilot = Color3.fromRGB(255, 112, 104)
	}
}

local function fireLookOf(p) -- 2 equivalent calls inferred from this helper
	local mastery = p.mastery

	if mastery and mastery.inferno then
		return v11.inferno
	end

	return v11.normal
end

local function debrisOf(view) -- 2 equivalent calls inferred from this helper
	if view.kind == "Wall" and view.def.look ~= "steel" then
		return v3
	end

	return v5
end

local v12 = {}

local function drawSteelWall(parent, p, p2)
	local size = p.size
	local halfSize = size / 2
	Fx.shadow(parent, 0, 0, size, size, {
		offset = true,
		dx = 5.6,
		dy = 3.4,
		alpha = 0.32,
		z = 1
	})

	local v13 = size - 12
	local v14 = -halfSize + v13 / 2
	part(parent, 0, halfSize - 6, size, 12, v.steelDark, { z = 2, outline = true })

	for i = 0, 4 do
		part(parent, -halfSize + 6 + i * (size - 12) / 4, halfSize - 6, 5, 9, v.hazard, { z = 3 })
	end

	p2.body = part(parent, 0, v14, size, v13, v.plate, { z = 2, outline = true })
	part(parent, 0, v14, 2, v13 - 2, v.plateSeam, { z = 3 })
	part(parent, -halfSize * 0.45, -halfSize + 4, size * 0.34, 2, v.plateLight, { z = 3 })

	for _, v15 in {
		{ -1, -1 },
		{ 1, -1 },
		{ -1, 1 },
		{ 1, 1 }
	} do
		part(parent, v15[1] * (halfSize - 5), v14 + v15[2] * (v13 / 2 - 5), 3, 3, v.steelDark, {
			z = 3
		})
	end
end

function v12.Wall(parent, p, p2)
	if p.look == "steel" then
		drawSteelWall(parent, p, p2)
		return
	end

	local size = p.size
	local halfSize = size / 2
	Fx.shadow(parent, 0, 0, size, size, {
		offset = true,
		dx = 5,
		dy = 3,
		alpha = 0.32,
		z = 1
	})

	local v13 = size - 12
	local v14 = -halfSize + v13 / 2

	part(parent, 0, halfSize - 6, size, 12, v.plankDark, { z = 2, outline = true })

	for _, v15 in { -1, 1 } do
		part(parent, v15 * (halfSize - 4), halfSize - 6, 5, 12, v.post, { z = 3 })
	end

	part(parent, 0, halfSize - 6, size - 14, 1.5, v.plankEdge, { z = 3 })

	p2.body = part(parent, 0, v14, size, v13, v.plank, { z = 2, outline = true })
	local v15 = v13 / 3

	for i = 0, 2 do
		local v16 = -halfSize + v15 * (i + 0.5)

		if i > 0 then
			part(parent, 0, v16 - v15 / 2, size - 2, 1.5, v.plankEdge, { z = 3 })
		end

		part(parent, -size * 0.14, v16 - v15 * 0.2, size * 0.4, 1.5, v.plankLight, { z = 3 })

		for _, v17 in { -1, 1 } do
			part(parent, v17 * (halfSize - 5), v16, 2, 2, v.steelDark, { z = 3 })
		end
	end

	for _, v16 in { -halfSize + 4, halfSize - 12 - 4 } do
		part(parent, 0, v16, size + 2, 1.5, v.wire, { z = 4 })

		for i = -halfSize + 4, halfSize - 4, 8 do
			part(parent, i, v16, 2, 4, v.wire, { z = 4 })
		end
	end
end

local color7 = Color3.fromRGB(110, 214, 212)
local color8 = Color3.fromRGB(30, 120, 136)
local color9 = Color3.fromRGB(204, 182, 232)
local color10 = Color3.fromRGB(60, 150, 220)
function v12.Arm(parent, p, p2)
	local v13 = p.mastery and p.mastery.elderArm and 1.2 or 1
	local v14 = (p.radius or 22) * v13
	part(parent, 0, 0, v14 * 2.4, v14 * 1.1, color10, { z = 1, round = true, transparency = 0.45 })
	part(parent, 0, 0, v14 * 1.6, v14 * 0.7, color8, { z = 2, round = true, outline = true })
	p2.body = part(parent, 0, -v14 * 0.9, v14 * 0.9, v14 * 1.6, color7, { z = 3, outline = true })
	part(parent, v14 * 0.15, -v14 * 2, v14 * 0.65, v14 * 1.1, color7, { z = 3, outline = true })
	part(parent, v14 * 0.35, -v14 * 2.75, v14 * 0.4, v14 * 0.7, color8, { z = 3, outline = true })

	for k, v15 in { -0.6, -1.2, -1.9 } do
		part(parent, -v14 * 0.18 + k * 0.06 * v14, v15 * v14, v14 * 0.22, v14 * 0.22, color9, {
			z = 4,
			round = true
		})
	end
end

function v12.Mine(parent, p, p2)
	local v13 = p.radius * 2
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 3.2,
		dy = 1.8,
		alpha = 0.32,
		z = 1
	})

	part(parent, 0, 0, v13, v13, v.mine, { z = 2, round = true, outline = true })
	part(parent, 0, 0, v13 * 0.66, v13 * 0.66, v.mineTop, {
		z = 3,
		round = true,
		stroke = v.mineRim,
		strokeThickness = 1
	})

	p2.light = part(parent, 0, 0, v13 * 0.3, v13 * 0.3, v.lightOff, {
		z = 4,
		round = true,
		outline = true
	})
end

function v12.Trap(parent, p, p2)
	local v13 = p.radius * 2
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 3.2,
		dy = 1.8,
		alpha = 0.32,
		z = 1
	})

	part(parent, 0, 0, v13, v13, v.trapPlate, { z = 2, outline = true })

	for _, v14 in {
		{ -1, -1 },
		{ 1, -1 },
		{ -1, 1 },
		{ 1, 1 }
	} do
		part(parent, v14[1] * (v13 / 2 - 3), v14[2] * (v13 / 2 - 3), 3, 3, v.steelLight, { z = 3 })
	end

	part(parent, 0, 0, v13 * 0.72, v13 * 0.72, v.trapCoil, { z = 3, round = true, outline = true })
	p2.light = part(parent, 0, 0, v13 * 0.34, v13 * 0.34, v.trapOff, {
		z = 4,
		round = true,
		outline = true
	})
	p2.lightColors = { v.trapOn, v.trapOff }
end

local udim2 = UDim2.fromOffset(-100000, -100000)

local function bunkerPort(def, p: number, p2: number)
	local halfSize = def.size / 2
	local v13 = halfSize - 6
	local v14 = halfSize - 6 - 24
	local v15 = (v14 - halfSize) / 2
	local midpoint = (v14 + halfSize) / 2
	local v16 = math.cos(p)
	local v17 = math.sin(p)
	local v18 = math.min(v13 / math.max(math.abs(v16), 0.001), midpoint / math.max(math.abs(v17), 0.001))
	return v16 * v18 - v17 * p2, v15 + v17 * v18 + v16 * p2
end

local function pixelBunkerPort(p, p2: number, p3: number, p4: number?)
	local pixelPorts = p.pixelPorts
	local v13 = math.cos(p2)
	local v14 = math.sin(p2)
	local v15 = p4 and pixelPorts.ports[p4]

	if v15 and v14 >= 0 then
		return v15[1], v15[2]
	end

	local midpoint = (pixelPorts.slitY + pixelPorts.topY) / 2
	local v16 = (pixelPorts.slitY - pixelPorts.topY) / 2
	local v17 = math.min(pixelPorts.halfX / math.max(math.abs(v13), 0.001), v16 / math.max(math.abs(v14), 0.001))
	return v13 * v17 - v14 * p3, midpoint + v14 * v17 + v13 * p3
end

local function pixelPortIndex(bunker, k: number, count: number) -- 1 equivalent call inferred from this helper
	local count2 = #bunker.pixelPorts.ports

	if count2 == 0 then
		return nil
	end

	return (math.clamp(math.round((k - 0.5) / count * count2 + 0.5), 1, count2))
end

local function seatLabel(badge, p: number)
	return Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(0, -p - 12),
		Size = UDim2.fromOffset(60, 18),
		BackgroundTransparency = 1,
		FontFace = Style.font.display,
		TextSize = 16,
		TextColor3 = v.seatText,
		TextStrokeColor3 = Shapes.OUTLINE,
		TextStrokeTransparency = 0.15,
		Text = `0/{4}`,
		ZIndex = 10,
		Parent = badge
	})
end

function v12.Bunker(parent, p, state)
	local size = p.size
	local halfSize = size / 2
	local v13 = halfSize - 9
	local v14 = v13 - 36
	local v15 = -halfSize + 36 - 9
	state.shadow = shadow(parent, size, size, 2) -- inferred equivalent call

	local art = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = parent
	})

	state.art = art

	Shapes.polygon(art, {
		Vector2.new(-v13, -halfSize),
		Vector2.new(-v13, v14),
		Vector2.new(-halfSize, halfSize),
		Vector2.new(-halfSize, v15)
	}, v.bunkerLeft, { z = 3 })
	Shapes.polygon(art, {
		Vector2.new(v13, -halfSize),
		Vector2.new(halfSize, v15),
		Vector2.new(halfSize, halfSize),
		Vector2.new(v13, v14)
	}, v.bunkerRight, { z = 3 })
	Shapes.polygon(art, {
		Vector2.new(-v13, v14),
		Vector2.new(v13, v14),
		Vector2.new(halfSize, halfSize),
		Vector2.new(-halfSize, halfSize)
	}, v.bunkerFront, { z = 3 })

	local v16 = halfSize - 6 - 24
	local v17 = (halfSize - 6 - 5) * 2
	local v18 = v16 - 4.5 - 1.5
	state.seatLamps = {}

	for i = 1, 4 do
		state.seatLamps[i] = part(art, (i - 2.5) * 16, (v14 + v18 - 1.5) / 2, 7, 3.5, v.seatOff, {
			z = 5,
			stroke = v.bunkerSeam,
			strokeThickness = 1
		})
	end

	state.seatLabel = seatLabel(state.badge or art, halfSize)
	part(art, 0, v18, v17 + 6, 3, v.bunkerLip, { z = 5, outline = true })
	part(art, 0, v16, v17, 9, v.bunkerSlit, { z = 4, outline = true })
	part(art, 0, v16 + 4.5 + 1, v17, 2, v.bunkerLip, { z = 5 })

	for _, v19 in { -1, 1 } do
		part(art, v19 * 16, 29, 1.5, 16, v.bunkerSeam, { z = 4 })

		for _, v20 in { 24, 34 } do
			part(art, v19 * 30, v20, 2.5, 2.5, v.bunkerLip, { z = 4 })
		end
	end

	part(art, 0, halfSize - 3, size - 2, 6, v.steelDark, { z = 4 })

	for i = -40, 40, 10 do
		part(art, i, halfSize - 3, 5, 4, v.hazard, { z = 5 })
	end

	local v19 = (v14 - halfSize) / 2
	local v20 = v14 + halfSize
	state.body = part(art, 0, v19, v13 * 2, v20, v.bunkerTop, { z = 4, outline = true })
	part(art, 0, -halfSize + 2, v13 * 2 - 4, 1.5, v.bunkerTopLight, { z = 5 })

	for _, v21 in { -1, 1 } do
		part(art, v21 * 23, v19, 1.5, v20 - 4, v.bunkerSeam, { z = 5 })

		for _, v22 in { -halfSize + 5, v14 - 4 } do
			part(art, v21 * (v13 - 5), v22, 2.5, 2.5, v.bunkerSeam, { z = 5 })
		end
	end

	local v21 = v19 + 2
	part(art, 3, v21 - 5.5 + 2, 30, 11, v.shadow, { z = 5, transparency = 0.7 })
	part(art, 0, v21 - 4, 30, 8, v.bunkerFront, { z = 6, outline = true })
	part(art, 0, v21 - 4, 22, 2.5, v.bunkerSlit, { z = 7 })
	local v22 = v21 - 8 - 5.5
	part(art, 0, v22, 30, 11, v.bunkerCupola, { z = 6, outline = true })
	part(art, 0, v22, 10, 7, v.bunkerTop, { z = 7, round = true, stroke = v.bunkerSeam })

	for _, v23 in {
		{
			-v13,
			-halfSize,
			-halfSize,
			v15
		},
		{
			-halfSize,
			v15,
			-halfSize,
			halfSize
		},
		{
			v13,
			-halfSize,
			halfSize,
			v15
		},
		{ halfSize, v15, halfSize, halfSize },
		{
			-v13,
			v14,
			-halfSize,
			halfSize
		},
		{ v13, v14, halfSize, halfSize },
		{
			-halfSize,
			halfSize,
			halfSize,
			halfSize
		}
	} do
		Shapes.line(art, v23[1], v23[2], v23[3], v23[4], Shapes.LINE, Shapes.OUTLINE, { z = 8 })
	end
end

function v12.Tesla(parent, p, p2)
	local v13 = p.radius * 1.8
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 6.800000000000001,
		dy = 4.2,
		alpha = 0.32,
		z = 1
	})

	part(parent, 0, 0, v13, v13, v.steelDark, { z = 2, outline = true })

	for _, v14 in {
		{ -1, -1 },
		{ 1, -1 },
		{ -1, 1 },
		{ 1, 1 }
	} do
		part(parent, v14[1] * (v13 / 2 - 3), v14[2] * (v13 / 2 - 3), 3, 3, v.steelLight, { z = 3 })
	end

	local v14 = v13 * 0.42
	part(parent, 0, -13, v14, 30, v.steel, { z = 3, outline = true })

	for i = 0, 3 do
		local v15 = -5 - i * 6
		part(parent, 0, v15, v14 + 8, 4, v.coil, { z = 4, outline = true })
		part(parent, -v14 * 0.2, v15 - 1, v14 * 0.5, 1.5, v.coilLight, { z = 5 })
	end

	p2.orb = part(parent, 0, -30, v13 * 0.52, v13 * 0.52, v.orb, {
		z = 6,
		round = true,
		outline = true
	})
	part(parent, -v13 * 0.08, -30 - v13 * 0.08, v13 * 0.14, v13 * 0.14, Color3.new(1, 1, 1), {
		z = 7,
		round = true,
		transparency = 0.15
	})
end

local function basePlate(parent, p: number)
	part(parent, 0, 0, p, p, v.steelDark, { z = 2, outline = true })

	for _, v13 in {
		{ -1, -1 },
		{ 1, -1 },
		{ -1, 1 },
		{ 1, 1 }
	} do
		part(parent, v13[1] * (p / 2 - 3), v13[2] * (p / 2 - 3), 3, 3, v.steelLight, { z = 3 })
	end
end

function v12.Medic(parent, p, p2)
	local v13 = p.radius * 1.8
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 6.199999999999999,
		dy = 3.8,
		alpha = 0.32,
		z = 1
	})

	basePlate(parent, v13)
	local v14 = v13 * 0.82
	part(parent, 0, -6, v14, 18, v.medFront, { z = 4, outline = true })
	part(parent, 0, -19, v14, 9, v.medTop, { z = 5, outline = true })
	part(parent, 0, -6, 4, 12, v.medCross, { z = 6 })
	part(parent, 0, -6, 12, 4, v.medCross, { z = 6 })
	p2.light = part(parent, 0, -25, 9, 5, v.medLight, { z = 6, outline = true })
end

function v12.Cryo(parent, p, p2)
	local v13 = p.radius * 1.8
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 6.800000000000001,
		dy = 4.2,
		alpha = 0.32,
		z = 1
	})

	basePlate(parent, v13)
	part(parent, 0, -6, v13 * 0.4, 16, v.steel, { z = 3, outline = true })
	part(parent, 0, -14, v13 * 0.56, 4, v.steelLight, { z = 4, outline = true })
	local crystal = Create("Frame", {
		Position = UDim2.fromOffset(0, -30),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = parent
	})

	local vector2 = Vector2.new(0, -12)
	local vector2_2 = Vector2.new(7, 0)
	local vector2_3 = Vector2.new(0, 12)
	local vector2_4 = Vector2.new(-7, 0)
	Shapes.polygon(crystal, { vector2, vector2_2, vector2_3, vector2_4 }, v.ice, { z = 5 })
	Shapes.triangle(crystal, vector2, Vector2.new(3, -1), Vector2.new(-3, -1), v.iceLight, { z = 6 })

	for _, v14 in {
		{ vector2, vector2_2 },
		{ vector2_2, vector2_3 },
		{ vector2_3, vector2_4 },
		{ vector2_4, vector2 }
	} do
		Shapes.line(crystal, v14[1].X, v14[1].Y, v14[2].X, v14[2].Y, Shapes.LINE, Shapes.OUTLINE, {
			z = 7
		})
	end

	p2.crystal = crystal
end

function v12.Vent(parent, p, p2)
	local v13 = p.radius * 1.8
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 6.199999999999999,
		dy = 3.8,
		alpha = 0.32,
		z = 1
	})

	basePlate(parent, v13)
	local v14 = v13 * 0.7
	part(parent, 0, -6, v14, 16, v.ventDrum, { z = 4, outline = true })

	for i = -1, 1 do
		part(parent, i * v14 / 3, -6, 4, 16, v.ventStripe, { z = 5 })
	end

	part(parent, 0, -16, v14, 5, v.steel, { z = 5, outline = true })
	part(parent, 0, -21, 8, 8, v.steel, { z = 6, outline = true })
	p2.light = part(parent, v14 / 2 - 3, -16, 5, 4, v.ventLight, { z = 7, outline = true })
	p2.lightX = v14 / 2 - 3
	p2.lightY = -16
	p2.ventY = -26
end

function v12.Turret(parent, p, p2)
	local v13 = p.radius * 1.8
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 5,
		dy = 3,
		alpha = 0.32,
		z = 1
	})

	part(parent, 0, 0, v13, v13, v.steelDark, { z = 2, outline = true })

	for _, v14 in {
		{ -1, -1 },
		{ 1, -1 },
		{ -1, 1 },
		{ 1, 1 }
	} do
		part(parent, v14[1] * (v13 / 2 - 3), v14[2] * (v13 / 2 - 3), 3, 3, v.steelLight, { z = 3 })
	end

	part(parent, 0, 0, v13 * 0.74, v13 * 0.74, v.steel, { z = 3, round = true, outline = true })

	local head = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = parent
	})
	p2.barrel = part(head, 0, 0, 24, 8, v.steelDark, {
		anchor = Vector2.new(0, 0.5),
		z = 4,
		outline = true
	})

	part(head, 0, 0, v13 * 0.48, v13 * 0.48, v.steelLight, { z = 5, round = true, outline = true })
	part(head, -v13 * 0.06, 0, v13 * 0.18, v13 * 0.18, v.steelDark, { z = 6, round = true })
	p2.head = head
end

local color11 = Color3.fromRGB(58, 62, 70)
local color12 = Color3.fromRGB(205, 210, 216)
local color13 = Color3.fromRGB(255, 150, 60)
function v12.Laser(parent, p, p2)
	local radius = p.radius or 20
	local v13 = radius * 1.8
	local v14 = radius * 1.2
	Fx.shadow(parent, 0, 0, v13, v14, {
		offset = true,
		dx = 5,
		dy = 3,
		alpha = 0.32,
		z = 1
	})

	for _, v15 in {
		{ -1, 0.55 },
		{ 1, 0.55 },
		{ 0, -0.35 }
	} do
		part(parent, v15[1] * radius * 0.75, v15[2] * radius, 5, radius * 0.9, color11, {
			z = 2,
			outline = true
		})
	end

	part(parent, 0, -4.800000000000001, radius * 1.1, radius * 0.9, color12, {
		z = 3,
		round = true,
		outline = true
	})
	local head = Create("Frame", {
		Position = UDim2.fromOffset(0, -12),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = parent
	})

	part(head, 0, 0, 24, 7, color11, { anchor = Vector2.new(0, 0.5), z = 4, outline = true })
	part(head, 24, 0, 7, 7, color13, { z = 6, round = true, outline = true })
	part(head, 0, 0, radius * 0.7, radius * 0.7, color12, { z = 5, round = true, outline = true })
	p2.head = head
end

function v12.Flame(parent, p, p2)
	local v13 = p.radius * 1.8
	Fx.shadow(parent, 0, 0, v13, v13, {
		offset = true,
		dx = 5,
		dy = 3,
		alpha = 0.32,
		z = 1
	})

	part(parent, 0, 0, v13, v13, v.steelDark, { z = 2, outline = true })

	for _, v14 in {
		{ -1, -1 },
		{ 1, -1 },
		{ -1, 1 },
		{ 1, 1 }
	} do
		part(parent, v14[1] * (v13 / 2 - 3), v14[2] * (v13 / 2 - 3), 3, 3, v.steelLight, { z = 3 })
	end

	part(parent, 0, 0, v13 * 0.78, v13 * 0.78, v.tank, { z = 3, round = true, outline = true })
	part(parent, -v13 * 0.14, -v13 * 0.14, v13 * 0.22, v13 * 0.22, v.tankLight, {
		z = 4,
		round = true
	})

	local head = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = parent
	})
	part(head, 0, 0, 22, 10, v.steel, { anchor = Vector2.new(0, 0.5), z = 5, outline = true })
	part(head, 22, 0, 6, 12, v.steelDark, { z = 6, outline = true })
	p2.pilot = part(head, 26, 0, 6, 6, fireLookOf(p).pilot, { z = 7, round = true }) -- inferred equivalent call
	part(head, 0, 0, v13 * 0.36, v13 * 0.36, v.steelLight, { z = 6, round = true, outline = true })
	p2.head = head
end

function StructureViews.new(matchView)
	local object = setmetatable({}, StructureViews)
	object.matchView = matchView
	object.layer = matchView.view.layers.Structures
	object.views = {}
	object.bornAt = os.clock()
	object.animated = {}
	object.shaking = {}
	object.barTimers = {}
	object.byCell = {}
	object.bunkers = {}
	object.dropping = {}
	object.quietLands = {}
	object.handFlames = {}
	object.ventFlames = {}
	object.gearLevels = {}
	object.masteryOf = {}
	object.flameSoundPicks = {}
	object.beaming = {}
	object.snapshotIndex = 0
	object.cullDirty = true
	object.cullX = 0
	object.cullY = 0

	StructureViews.TESLA_ORB_HEIGHT = 30

	if matchView.pixel then
		object.sprites = matchView.pixel.sprites
		object:wrapPixelTurretShots()
	end

	return object
end

local function pixelRing(sprites, parent, p: number, color14: Color3, flag: boolean)
	local unit = sprites.unit
	local v13 = math.max(4, (math.round(p / unit)))

	if not PixelUi.canBake() then
		unit *= math.max(1, (math.ceil(v13 / LowEnd.pick(100, 100, 40))))
	end

	local v14 = math.max(4, (math.round(p / unit)))
	local ellipse = PixelUi.ellipse(nil, v14, v14, color14, color14, unit, 1, 0.9, 0.45)
	ellipse.AnchorPoint = Vector2.new(0.5, 0.5)

	if not flag then
		ellipse.Size = UDim2.fromScale(v14 * unit, v14 * unit)
	end

	local children = {}
	local children2 = {}

	for _, child in ellipse:GetChildren() do
		if child.Name == "Fill" then
			table.insert(children2, child)
		elseif child.Name == "Outline" then
			table.insert(children, child)
		end
	end

	ellipse.Parent = parent
	return ellipse, children2, children
end

local function setRingFill(p, p2: string, items, p3: number)
	local v13 = math.round(p3 / 0.03) * 0.03

	if p[p2] == v13 then
		return
	end

	p[p2] = v13

	for _, item in items do
		PixelUi.paintRun(item, nil, v13)
	end
end

function StructureViews:setRangeRing(state, ringRange: number)
	if state.ring then
		state.ring:Destroy()
	end

	state.ringRange = ringRange
	state.ringAlpha = nil
	state.ringEdge = nil
	state.ringDone = nil
	local v13

	if state.kind == "Medic" then
		v13 = v.heal
	else
		v13 = if state.kind == "Vent" then v.gas else v.frost
	end

	if self.sprites then
		local ring, ringFills, ringEdges = pixelRing(
			self.sprites,
			self.matchView.view.layers.Aura,
			ringRange * 2,
			v13,
			false
		)
		state.ring = ring
		state.ringFills = ringFills
		state.ringEdges = ringEdges

		state.ring.Position = UDim2.fromScale(self.sprites:snap(state.x), self.sprites:snap(state.y))
	else
		state.ring = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(state.x, state.y),
			Size = UDim2.fromOffset(ringRange * 2, ringRange * 2),
			BackgroundColor3 = v13,
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
			Parent = self.matchView.view.layers.Aura
		}, {
			Create("UICorner", { CornerRadius = Style.radius.round }),
			Create("UIStroke", { Color = v13, Thickness = 2, Transparency = 0.45 })
		})

		state.ringStroke = state.ring:FindFirstChildOfClass("UIStroke")
	end

	state.ring.Visible = state.shown ~= false
end

function StructureViews:updateMedicRing(state, p: number): boolean
	if not state.ring or state.ringDone then
		return false
	end

	local v13 = p - (state.ringBorn or -1e999)

	if v13 < 2 then
		return true
	end

	local v14 = state.owner == self.matchView.slot
	local v15 = math.clamp((v13 - 2) / 1, 0, 1)
	local backgroundTransparency = v15 * 0.09999999999999998 + 0.9
	local transparency = ((v14 and 0.8 or 1) - 0.45) * v15 + 0.45

	if state.ringFills then
		setRingFill(state, "ringAlpha", state.ringFills, backgroundTransparency)
		setRingFill(state, "ringEdge", state.ringEdges, transparency)
	else
		state.ring.BackgroundTransparency = backgroundTransparency

		if state.ringStroke then
			state.ringStroke.Transparency = transparency
		end
	end

	if v15 >= 1 then
		state.ringDone = true

		if state.ringFills then
			for _, ringFill in state.ringFills do
				PixelUi.paintRun(ringFill, nil, 1)
			end
		end

		if not v14 then
			state.ring:Destroy()
			state.ring = nil
		end
	end

	return false
end

local function cellKey(p: number, p2: number) -- 10 equivalent calls inferred from this helper
	local placeCell = Shop.placeCell
	return (math.round(p / placeCell) + 4096) * 8192 + math.round(p2 / placeCell) + 4096
end

local Snap = Snapshot.StructureLook.Snap
local v13 = {
	{ 0, 0 },
	{ -1, 0 },
	{ 1, 0 },
	{ 0, 1 }
}
local function snapWall(p): boolean -- 5 equivalent calls inferred from this helper
	return p ~= nil and p.kind == "Wall" and bit32.band(p.look or 0, Snap) ~= 0
end

function StructureViews:beginSnapshot()
	self.snapshotIndex += 1
end

function StructureViews.setRoster(p, items)
	table.clear(p.gearLevels)
	table.clear(p.masteryOf)

	for _, item in items do
		p.gearLevels[item.slot] = item.gear
		p.masteryOf[item.slot] = { class = item.class, picks = item.mastery }
	end
end

function StructureViews:defOf(p: string, p2: number)
	local gearLevel = self.gearLevels[p2]
	local v14 = GearLevels.at(p, gearLevel and gearLevel[p]) or Gear[p]
	local v15 = self.masteryOf[p2]

	if v15 and v15.picks then
		return (Mastery.applyGear(v14, p, v15.class, v15.picks))
	end

	return v14
end

function StructureViews:devLineup(items)
	self.devDefs = self.devDefs or {}

	for _, item in items do
		local v14 = GearLevels.at(item.gear, 0) or Gear[item.gear]

		if item.picks then
			v14 = Mastery.applyGear(v14, item.gear, item.class, item.picks)
		end

		self.devDefs[`{item.gear}:{item.x}:{item.y}`] = v14
	end
end

function StructureViews:createView(id: number, gearId: string, owner: number, p: number, p2: number, p3: number)
	local def = self.devDefs and self.devDefs[`{gearId}:{math.round(p)}:{math.round(p2)}`] or self:defOf(gearId, owner)
	local v14 = {
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 0,
		Parent = 0
	}
	local zIndex

	if def.kind == "Arm" then
		zIndex = math.floor(p2 / 4) + 905000
	else
		zIndex = math.floor(p2 / 4) + 100
	end

	v14.ZIndex = zIndex
	local parent

	if def.kind == "Arm" then
		parent = self.matchView.view.layers.Enemies
	else
		parent = self.layer
	end

	v14.Parent = parent
	local root = Create("Frame", v14)

	local view = {
		id = id,
		gearId = gearId,
		def = def,
		kind = def.kind,
		owner = owner,
		x = p,
		y = p2,
		angle = p3,
		shownAngle = p3,
		hpShare = 1,
		flags = 0,
		hurtTimer = 0,
		recoilTimer = 0,
		offsetX = 0,
		offsetY = 0,
		root = root
	}

	if def.kind == "Bunker" then
		view.badge = Create("Frame", {
			Position = root.Position,
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 1,
			Visible = false,
			Parent = self.matchView.view.layers.Text
		})
	end

	local pixel = self.matchView.pixel
	local v15 = pixel and pixel:structureDrawer(def)

	if v15 then
		local snapped = self.sprites:snap(p)
		local snapped2 = self.sprites:snap(p2)
		view.pixelX = snapped
		view.pixelY = snapped2
		root.Position = UDim2.fromScale(view.pixelX, view.pixelY)

		if view.badge then
			view.badge.Position = root.Position
		end

		v15(root, def, view, self.matchView.view.layers.Marks)

		if view.orbHeight then
			StructureViews.TESLA_ORB_HEIGHT = view.orbHeight
		end

		if view.art and not view.seatLabel then
			view.seatLabel = seatLabel(view.badge or view.art, def.size / 2)
		end
	else
		v12[def.kind](root, def, view)
	end

	if view.head then
		view.head.Rotation = math.deg(p3)
	end

	if def.kind == "Flame" then
		view.jet = self:createJet(def)
	end

	if def.kind == "Medic" or def.kind == "Cryo" or def.kind == "Vent" then
		self:setRangeRing(view, def.range)

		if def.kind == "Medic" then
			view.ringBorn = os.clock() - self.bornAt < 1.5 and -1e999 or self.matchView.time
		end
	end

	if def.kind ~= "Wall" and def.kind ~= "Bunker" then
		self.animated[id] = view
	end

	if def.kind == "Bunker" then
		view.guns = {}
		view.occupants = {}
		view.seated = 0
		self.bunkers[id] = view
		self:showHp(view)
		self:startDrop(view)
	end

	if Shop.onGrid(def) then
		for _, v16 in Shop.coveredCells(def, p, p2) do
			local byCell = self.byCell
			byCell[cellKey(v16.X, v16.Y)] = view -- inferred equivalent call
		end
	end

	self.cullDirty = true
	return view
end

function StructureViews:showHp(state)
	local v14 = state.hpShare < 0.999
	local v15 = state.kind == "Bunker"

	local visible = v15
		or v14 and (self.optOff or state.hpShare <= 0.35 or (state.hpShownUntil or 0) > (self.fxNow or 0))

	if visible and not state.hpBar then
		local hpWidth = v15 and 64 or 44
		local v16 = not state.def.size and -30 or -state.def.size / 2 - 8

		if state.hpY then
			v16 = state.hpY
		end

		state.hpWidth = hpWidth
		local unit = self.sprites and self.sprites.unit

		if unit then
			local v17 = math.max(1, (math.round(hpWidth / unit))) * unit
			local v18 = 2 * unit
			state.hpBar = part(state.badge or state.art or state.root, 0, v16, v17, v18, color5, {
				z = 10
			})
			Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = unit, Parent = state.hpBar })
			state.hpFill = Create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = color6,
				BorderSizePixel = 0,
				ZIndex = 11,
				Parent = state.hpBar
			})

			state.hpGradient = Create("UIGradient", { Rotation = 90, Parent = state.hpFill })
			state.hpColor = nil
		else
			state.hpBar = part(state.badge or state.art or state.root, 0, v16, hpWidth, 5, Color3.fromRGB(25, 25, 25), {
				z = 10,
				corner = udim
			})

			state.hpFill = part(state.hpBar, 0, 0, hpWidth, 5, v.hp, {
				anchor = Vector2.zero,
				z = 11,
				corner = udim
			})
		end
	end

	if state.hpBar then
		if visible ~= state.hpBar.Visible then
			if visible then
				Pool.unpark(state.hpBar)
			end

			state.hpBar.Visible = visible

			if not visible then
				Pool.park(state.hpBar)
			end
		end

		if state.hpGradient then
			state.hpFill.Size = UDim2.fromScale(state.hpShare, 1)
			local hpColor

			if state.hpShare > 0.5 then
				hpColor = Style.color.hp
			elseif state.hpShare > 0.25 then
				hpColor = Style.color.wave
			else
				hpColor = Style.color.hpLow
			end

			if hpColor ~= state.hpColor then
				state.hpColor = hpColor
				local lerped = hpColor:Lerp(color6, 0.35)
				state.hpGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, lerped),
					ColorSequenceKeypoint.new(0.499, lerped),
					ColorSequenceKeypoint.new(0.5, hpColor),
					ColorSequenceKeypoint.new(1, hpColor)
				})
			end
		else
			state.hpFill.Size = UDim2.fromOffset(state.hpWidth * state.hpShare, 5)
		end
	end
end

StructureViews.JET_STASH = true
local function jetStashOn() -- 1 equivalent call inferred from this helper
	if RunService:IsStudio() then
		local jetStash = workspace:GetAttribute("JetStash")

		if typeof(jetStash) == "boolean" then
			return jetStash
		end
	end

	return StructureViews.JET_STASH
end

local function parkJet(p): boolean -- 2 equivalent calls inferred from this helper
	if not jetStashOn() then -- inferred equivalent call
		return false
	end

	Pool.park(p)
	return true
end

function StructureViews:createJet(p, flag: boolean?)
	local v14 = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 920000,
		Parent = self.matchView.view.layers.Enemies
	})
	local fire = fireLookOf(p) -- inferred equivalent call
	local halfWidth = math.tan((math.rad(p.coneAngle / 2)))
	local glow = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p.range * 0.55, 0),
		Size = UDim2.fromOffset(p.range * 1.25 * 0.6, p.range * halfWidth * 2 * 0.6),
		BackgroundTransparency = 1,
		Image = self.matchView.pixel and "" or Fx.GLOW,
		ImageColor3 = fire.glow,
		ImageTransparency = 0.7,
		ZIndex = 1,
		Parent = v14
	})
	local neon

	if self.matchView.pixel == nil then
		neon = nil
	else
		glow.Image = Fx.GLOW
		glow.ImageTransparency = 1
		neon = { glow = glow }
		v14.Destroying:Connect(function()
			Glow.off(neon)
		end)
	end

	local ballSprite = nil
	local puffGrown = false
	local puffFirst = 1
	local tint = nil

	if self.sprites then
		local v15 = fire.puff and self.sprites:get(fire.puff)

		if v15 then
			puffGrown = v7[v6[1]] == true
			puffFirst = math.min(v8[v6[1]] or 1, #v15.frames)
			ballSprite = v15
		elseif fire.puff then
			tint = fire.tint
		end

		for _, v16 in v6 do
			if ballSprite or not self.sprites:get(v16) then
				continue
			end

			ballSprite = self.sprites:get(v16)
			puffGrown = v7[v16] == true
			puffFirst = math.min(v8[v16] or 1, #ballSprite.frames)
		end
	end

	local v15

	if ballSprite then
		v15 = Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Parent = v14
		})
		glow.Parent = v15
	else
		v15 = v14
	end

	local v16

	if flag then
		v16 = 22 + p.range
	else
		v16 = p.range
	end

	local reach = 22 + (v16 - 22) / 0.8550440672644609

	local speed = flag and 3.4 or math.min(1, 168 / (v16 - 22)) * 3.4

	local maxPuffs = math.clamp(math.round((reach - 22) / 9), 18, 48)
	return {
		root = v14,
		glow = glow,
		neon = neon,
		glowRoot = v15,
		fire = fire,
		ballSprite = ballSprite,
		puffGrown = puffGrown,
		puffFirst = puffFirst,
		sideTurn = math.random(),
		puffs = {},
		puffTint = tint,
		maxPuffs = maxPuffs,
		overSince = nil,
		halfWidth = halfWidth,
		reach = reach,
		speed = speed,
		on = false,
		start = 0,
		stop = -1000000000,
		emberTimer = 0,
		visible = false,
		puffsShown = 0,
		parked = parkJet(v14) -- inferred equivalent call
	}
end

local frozen = table.freeze({})

function StructureViews:newPuff(state)
	local puff = {
		side = math.random() * 2 - 1,
		size = 1,
		last = 1,
		shown = true
	}

	if state.ballSprite then
		puff.frame = self.sprites:holder(state.root, 2)
		puff.scale = puff.frame:FindFirstChildOfClass("UIScale")
		puff.grow = 1
		local Sprites2 = require(script.Parent.Parent.Pixel.Sprites)
		puff.slot = Sprites2.slot(puff.frame, 1)

		if state.puffTint then
			puff.slot.label.ImageColor3 = state.puffTint
		end

		puff.alpha = 1
		puff.slot.label.ImageTransparency = 1
	else
		puff.frame = part(state.root, 0, 0, 1, 1, state.fire.stops[1][2], { round = true, z = 2 })
	end

	state.puffsShown += 1
	table.insert(state.puffs, puff)
	return puff
end

function StructureViews:pixelBall(data, state, p, p2: number, p3: number, p4: number)
	local sprites = self.sprites
	local v14 = math.rad(p2)
	local v15 = math.cos(v14)
	local v16 = math.sin(v14)
	local v17 = p3 * data.halfWidth
	local v18 = state.side * v17 * 0.62
	local snapped = sprites:snap(v15 * p3 - v16 * v18)
	local snapped2 = sprites:snap(v16 * p3 + v15 * v18)

	if state.atX ~= snapped or state.atY ~= snapped2 then
		state.atX = snapped
		state.atY = snapped2
		state.frame.Position = UDim2.fromOffset(snapped, snapped2)
	end

	local v19 = (14 + v17 * 0.9 * p4) * state.size
	local v20 = data.puffGrown and 1 or math.clamp(math.round(v19 / (p.frames[1][4] * sprites.unit)), 1, 2)
	local puffFirst = data.puffFirst
	local count = #p.frames
	local v21 = math.clamp(puffFirst + math.floor(p4 * (count - puffFirst + 1)), puffFirst, count)
	sprites:apply(state.slot, p, v21, false, v20, 0, 0)

	if data.puffGrown and state.scale then
		local grow = math.round((p4 * 0.3 + 1) * state.size / 0.05) * 0.05

		if state.grow ~= grow then
			state.grow = grow
			state.scale.Scale = sprites.unit * grow
		end
	end

	local v22 = 0

	for _, v23 in v10 do
		if p4 < v23[1] then
			v22 = v23[2]
			break
		end
	end

	if p4 >= 1 then
		v22 = v10[#v10][2]
	end

	if state.alpha ~= v22 then
		state.alpha = v22
		state.slot.label.ImageTransparency = v22
	end

	local zIndex = 30 - math.floor(p4 * 25)

	if state.z ~= zIndex then
		state.z = zIndex
		state.frame.ZIndex = zIndex
	end
end

local function setJetVisible(jet, visible: boolean) -- 4 equivalent calls inferred from this helper
	if jet.visible ~= visible then
		jet.visible = visible

		if visible then
			Pool.unpark(jet.root)
		end

		jet.root.Visible = visible

		if not visible then
			parkJet(jet.root) -- inferred equivalent call
		end
	end
end

local function setPuffShown(jet, state, flag: boolean) -- 3 equivalent calls inferred from this helper
	state.shown = flag
	jet.puffsShown += flag and 1 or -1

	if not jet.ballSprite then
		state.frame.Visible = flag
		return
	end

	if flag then
		state.fresh = true

		return
	end

	state.alpha = 1
	state.slot.label.ImageTransparency = 1
end

function StructureViews:updateJet(data, flag: boolean, p: number, atOffsetX: number, atOffsetY: number, p2: number, p3: number, p4: number, flag2: boolean)
	local jet = data.jet

	if flag and not jet.on then
		jet.on = true
		jet.start = p2
	elseif not flag and jet.on then
		jet.on = false
		jet.stop = p2
	end

	local speed = jet.speed
	local v14 = not jet.on and 1 or math.min(1, (p2 - jet.start) * speed)
	local v15 = jet.on and 0 or (p2 - jet.stop) * speed

	if v15 >= 1 then
		if jet.neon and jet.neon.glowOn then
			Glow.off(jet.neon)
		end

		if jet.visible then
			for _, puff in jet.puffs do
				if puff.shown then
					setPuffShown(jet, puff, false) -- inferred equivalent call
				end
			end

			if jet.hideNext then
				jet.hideNext = false
				setJetVisible(jet, false) -- inferred equivalent call
			else
				jet.hideNext = true
			end
		end
	else
		jet.hideNext = false
		setJetVisible(jet, true) -- inferred equivalent call

		if data.headX then
			local sprites = self.sprites
			local atX = sprites:snap(data.x + atOffsetX) + data.headX
			local atY = sprites:snap(data.y + atOffsetY) + data.headY

			if jet.atX ~= atX or jet.atY ~= atY then
				jet.atX = atX
				jet.atY = atY
				jet.root.Position = UDim2.fromScale(atX, atY)
			end
		elseif jet.atX ~= data.x or jet.atY ~= data.y or jet.atOffsetX ~= atOffsetX or jet.atOffsetY ~= atOffsetY then
			local x = data.x
			local y = data.y
			jet.atX = x
			jet.atY = y
			jet.atOffsetX = atOffsetX
			jet.atOffsetY = atOffsetY
			jet.root.Position = UDim2.new(data.x, atOffsetX, data.y, atOffsetY)
		end

		if jet.atDegrees ~= p then
			jet.atDegrees = p
			jet.glowRoot.Rotation = p
		end

		local ballSprite = jet.ballSprite
		local range = data.def.range
		local nozzle = data.nozzle or 22
		local reach = jet.reach
		local v16 = math.min(p4, jet.maxPuffs)

		while true do
			local v17 = #jet.puffs
			local v18 = if self.optOff then jet.maxPuffs else v16

			if v17 < v18 then
				self:newPuff(jet)
			else
				break
			end
		end

		if v16 < #jet.puffs and not self.optOff then
			jet.overSince = jet.overSince or p2

			if p2 - jet.overSince >= 3 then
				for i = #jet.puffs, v16 + 1, -1 do
					local v17 = table.remove(jet.puffs, i)

					if v17.shown then
						jet.puffsShown -= 1
					end

					v17.frame:Destroy()
				end

				jet.overSince = nil
			end
		else
			jet.overSince = nil
		end

		local v17 = jet.puffs

		if v16 == 0 and jet.puffsShown == 0 then
			v17 = frozen
		end

		for k, v18 in v17 do
			if v16 < k then
				if v18.shown then
					setPuffShown(jet, v18, false) -- inferred equivalent call
				end
			else
				local last = (p2 * speed + (k - 1) / v16) % 1

				if last < v18.last then
					jet.sideTurn = (jet.sideTurn + 0.6180339887) % 1
					v18.side = math.clamp((jet.sideTurn + (math.random() - 0.5) * 0.12) * 2 - 1, -1, 1)
					local size

					if jet.puffGrown then
						size = v9[1] + math.random() * (v9[2] - v9[1])
					else
						size = 0.85 + math.random() * 0.3
					end

					v18.size = size

					v18.fresh = true
				end

				v18.last = last
				local frame = v18.frame
				local v19

				if last <= v14 then
					v19 = v15 <= last
				else
					v19 = false
				end

				if v18.shown ~= v19 then
					setPuffShown(jet, v18, v19) -- inferred equivalent call
				end

				local v20 = 1 - (1 - last) ^ 1.2
				local v21 = lookOf(last) -- inferred equivalent call

				if v19 and ballSprite then
					self:pixelBall(jet, v18, ballSprite, p, nozzle + (reach - nozzle) * v20, v21)

					if v18.fresh then
						v18.fresh = false
						v18.alpha = 1
						v18.slot.label.ImageTransparency = 1
					end
				elseif v19 then
					local v22 = nozzle + (reach - nozzle) * v20
					local v23 = v22 * jet.halfWidth
					local v24 = (14 + v23 * 0.9 * v21) * v18.size
					frame.Position = UDim2.fromOffset(v22, v18.side * v23 * 0.62)
					frame.Size = UDim2.fromOffset(v24 * (1.7 - v21 * 0.6), v24)
					frame.BackgroundColor3 = jetColor(v21, jet.fire.stops)
					frame.BackgroundTransparency = v21 * 0.75 * v21 + 0.05
					frame.ZIndex = 30 - math.floor(v21 * 25)
				end
			end
		end

		local v18

		if jet.neon then
			if jet.neon.glowOn or Glow.take(jet.neon, "flameJet") then
				local alpha = Glow.KINDS.flameJet.alpha
				local v19 = math.min(1, (math.sqrt(3 / math.max(1, Glow.count("flameJet")))))
				v18 = 1 - (1 - alpha) * v19
			else
				v18 = 1
			end
		else
			v18 = 0.7
		end

		local glow = jet.glow
		local imageTransparency

		if v18 >= 1 then
			imageTransparency = 1
		elseif jet.on then
			imageTransparency = v18 + math.sin(p2 * 23) * 0.08
		else
			imageTransparency = v18 + (1 - v18) * v15
		end

		glow.ImageTransparency = imageTransparency

		if jet.on and flag2 then
			jet.emberTimer -= p3

			if jet.emberTimer <= 0 then
				jet.emberTimer = 0.16
				local v19 = math.rad(p)
				local v20 = range * (0.45 + math.random() * 0.4)
				local v21 = data.x + math.cos(v19) * v20
				local v22 = data.y + math.sin(v19) * v20
				self.matchView.effects:sparks(v21, v22, v19, jet.fire.ember, 1)
			end
		end
	end
end

local function inCone(p: number, p2: number, p3: number, p4: number, coneAngle: number, p5: number, p6: number): boolean -- 2 equivalent calls inferred from this helper
	local v14 = p5 - p
	local v15 = p6 - p2
	local v16 = v14 * v14 + v15 * v15

	if p4 * p4 < v16 then
		return false
	end

	return math.abs((math.atan2(v15, v14) - p3 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793) <= math.rad(coneAngle / 2) + 0.17453292519943295
end

function StructureViews.inFlame(p, p2: number, p3: number, p4: number): boolean
	for _, handFlame in p.handFlames do
		local jet = handFlame.jet

		if jet.visible and handFlame.aim then
			local v14 = p2 - handFlame.groundX
			local v15 = p3 - handFlame.groundY
			local v16 = p4 + 30

			if
				not (v14 * v14 + v15 * v15 <= v16 * v16)
				and not inCone( -- inferred equivalent call
					handFlame.groundX,
					handFlame.groundY,
					handFlame.aim,
					jet.reach + p4,
					handFlame.def.coneAngle,
					p2,
					p3
				)
			then
				continue
			end

			return true
		end
	end

	for _, v14 in p.animated do
		local jet = v14.jet

		if
			jet
			and jet.visible
			and jet.atDegrees
			and inCone(v14.x, v14.y, math.rad(jet.atDegrees), v14.def.range + p4, v14.def.coneAngle, p2, p3) -- inferred equivalent call
		then
			return true
		end
	end

	return false
end

function StructureViews:updateFlameSounds(p: number)
	if not Sounds.has("FlameLoop") then
		return
	end

	local matchView = self.matchView
	local flameSoundPicks = self.flameSoundPicks
	table.clear(flameSoundPicks)

	for k, handFlame in self.handFlames do
		local view = matchView.players:getView(k)
		handFlame.soundVolume = (not (p < handFlame.untilTime) or view == nil or not not view.downed) and 0
			or k == matchView.slot and 1
			or matchView:volumeAt(view.x, view.y)
		handFlame.soundPick = false

		if handFlame.soundVolume > 0.05 then
			table.insert(flameSoundPicks, k)
		end
	end

	if #flameSoundPicks > 3 then
		table.sort(flameSoundPicks, function(a, b): boolean
			return self.handFlames[a].soundVolume > self.handFlames[b].soundVolume
		end)
	end

	for i = 1, math.min(#flameSoundPicks, 3) do
		self.handFlames[flameSoundPicks[i]].soundPick = true
	end

	for k, handFlame in self.handFlames do
		if handFlame.soundPick then
			if not handFlame.soundOn then
				handFlame.soundOn = true
				Sounds.play("FlameIgnite", handFlame.soundVolume)
			end

			Sounds.loop(k, "FlameLoop", handFlame.soundVolume)
		elseif handFlame.soundOn then
			handFlame.soundOn = false
			Sounds.stopLoop(k, 0.15)

			if handFlame.soundVolume <= 0 then
				local view = matchView.players:getView(k)
				Sounds.play(
					"FlameOut",
					k == matchView.slot and 1 or not view and 0 or matchView:volumeAt(view.x, view.y)
				)
			end
		end
	end
end

function StructureViews:stopSounds()
	for k, handFlame in self.handFlames do
		if not handFlame.soundOn then
			continue
		end

		handFlame.soundOn = false
		Sounds.stopLoop(k, 0.15)
	end

	if self.turretLoopOn then
		self.turretLoopOn = false
		Sounds.stopLoop("turret", 0.15)
	end

	if self.laserLoopOn then
		self.laserLoopOn = false
		Sounds.stopLoop("mechLaser", 0.2)
	end
end

function StructureViews:flameShot(p: number, def)
	local v14 = self.handFlames[p]
	local soundOn = v14 and v14.soundOn

	if v14 and v14.def ~= def then
		v14.jet.root:Destroy()
		v14 = nil
	end

	if not v14 then
		v14 = {
			def = def,
			jet = self:createJet(def, true),
			x = 0,
			y = 0,
			untilTime = 0,
			soundAt = -1e999
		}
		v14.soundOn = soundOn
		self.handFlames[p] = v14
	end

	local matchView = self.matchView
	local time = matchView.time
	v14.untilTime = time + 0.18

	if Sounds.has("FlameLoop") then
		return
	end

	if time - v14.soundAt >= 0.9 then
		v14.soundAt = time
		local view = matchView.players:getView(p)
		Sounds.play("FlameJet", not view and 1 or matchView:volumeAt(view.x, view.y))
	end
end

function StructureViews:flameVent(p: number, aim: number, value: number?): boolean
	local view = self.views[p]

	if not view or view.shown == false then
		return false
	end

	local def = self.matchView:gearDefFor(view.owner, "FlameTurret") or Gear.FlameTurret
	local v14 = self.ventFlames[p]

	if v14 and v14.def ~= def then
		v14.jet.root:Destroy()
		v14 = nil
	end

	if not v14 then
		v14 = {
			def = def,
			jet = self:createJet(def, true),
			x = 0,
			y = 0,
			untilTime = 0
		}
		self.ventFlames[p] = v14
	end

	local v15 = math.cos(aim)
	local v16 = math.sin(aim)
	local v17, v18

	if view.pixelPorts then
		local pixelPorts = view.pixelPorts
		local v19 = math.cos(aim)
		local v20 = math.sin(aim)

		local midpoint = (pixelPorts.slitY + pixelPorts.topY) / 2
		local v21 = (pixelPorts.slitY - pixelPorts.topY) / 2
		local v22 = math.min(pixelPorts.halfX / math.max(math.abs(v19), 0.001), v21 / math.max(math.abs(v20), 0.001))
		local v23 = v19 * v22 - v20 * 0
		local v24 = midpoint + v20 * v22 + v19 * 0

		v17 = (view.pixelX or view.x) + v23
		v18 = (view.pixelY or view.y) + v24
	else
		local v19, v20 = bunkerPort(view.def, aim, 0)
		v17 = view.x + v19
		v18 = view.y + v20
	end

	v14.x = v17 + v15 * -4
	v14.y = v18 + v16 * -4
	v14.aim = aim
	v14.untilTime = self.matchView.time + math.max(0.4, value or 0)
	return true
end

function StructureViews:jetDistance(p)
	local matchView = self.matchView
	local focusX = matchView.focusX or p.x
	local focusY = matchView.focusY or p.y
	return (p.x - focusX) ^ 2 + (p.y - focusY) ^ 2
end

function StructureViews:nearJetCut(jetCutAt: number, jetCutKeep: number)
	if self.jetCutAt and jetCutAt - self.jetCutAt < 0.25 and self.jetCutKeep == jetCutKeep then
		return self.jetCut
	end

	local v14 = {}

	for _, v15 in self.animated do
		if not (v15.jet and v15.shown and (v15.jet.visible or bit32.band(v15.flags, Firing) ~= 0)) then
			continue
		end

		table.insert(v14, self:jetDistance(v15))
	end

	table.sort(v14)
	local jetCut = jetCutKeep <= 0 and -1 or v14[jetCutKeep] or 1e999
	self.jetCutAt = jetCutAt
	self.jetCutKeep = jetCutKeep
	self.jetCut = jetCut
	return jetCut
end

function StructureViews:updateVentFlames(p: number, p2: number, p3: number, p4: number, flag: boolean)
	for k, ventFlame in self.ventFlames do
		local v14 = p < ventFlame.untilTime

		if not (v14 or ventFlame.jet.visible) then
			continue
		end

		local view = self.views[k]

		if not view or view.shown == false or not self:fxKeep(view) then
			v14 = false
		end

		local v15 = not (p4 > 0) and 0 or p3
		p4 -= 1
		self:updateJet(ventFlame, v14, math.deg(ventFlame.aim), 0, 0, p, p2, v15, flag)
	end

	return p4
end

function StructureViews.handJet(matchView, def)
	local object = setmetatable({ sprites = matchView.sprites, matchView = matchView }, StructureViews)
	return {
		drawer = object,
		def = def,
		jet = object:createJet(def, true),
		x = 0,
		y = 0,
		untilTime = 0
	}
end

StructureViews.HAND_FLAME_HOLD = 0.18

function StructureViews:drawHandJet(p: number, p2: number, aim: number, p3: number, p4: number)
	local def = self.def
	local v14 = math.cos(aim)
	local v15 = math.sin(aim)
	local muzzle = def.muzzle or Player.muzzleDistance
	self.x = p + v14 * (muzzle - 22)
	self.y = p2 + (def.muzzleHeight or Player.muzzleHeight) + v15 * (muzzle - 22)
	self.aim = aim
	local v16 = math.min(48, LowEnd.deep() and 40 or 96)
	self.drawer:updateJet(self, p3 < self.untilTime, math.deg(aim), 0, 0, p3, p4, v16, true)
end

function StructureViews:updateHandFlames(p: number, p2: number, p3: number, p4: number, flag: boolean)
	local matchView = self.matchView
	self:updateFlameSounds(p)

	for k, handFlame in self.handFlames do
		local v14 = p < handFlame.untilTime

		if not (v14 or handFlame.jet.visible) then
			continue
		end

		local view = matchView.players:getView(k)

		if view then
			if view.downed then
				v14 = false
			end

			local aim

			if k == matchView.slot then
				aim = matchView.localPlayer.aim
			else
				aim = view.aim
			end

			local v15 = math.cos(aim)
			local v16 = math.sin(aim)
			local muzzle = handFlame.def.muzzle or Player.muzzleDistance
			local v17 = view.x + v15 * (muzzle - 22)
			local v18 = view.y + (handFlame.def.muzzleHeight or Player.muzzleHeight) + v16 * (muzzle - 22)

			if view.sheltered then
				local bunkerShot, v19 = self:bunkerShot(k, view.x, view.y, aim)

				if bunkerShot then
					v17 = bunkerShot - v15 * 22
					v18 = v19 - v16 * 22
				end
			end

			handFlame.x = v17
			handFlame.y = v18
			handFlame.aim = aim
			local groundX = view.x + v15 * (muzzle - 22)
			local groundY = view.y + v16 * (muzzle - 22)
			handFlame.groundX = groundX
			handFlame.groundY = groundY
			local v19 = not (p4 > 0) and 0 or p3
			p4 -= 1
			self:updateJet(handFlame, v14, math.deg(aim), 0, 0, p, p2, v19, flag)
		else
			handFlame.untilTime = 0
			setJetVisible(handFlame.jet, false) -- inferred equivalent call
		end
	end

	return p4
end

function StructureViews:apply(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number, p8: number, p9: number?)
	local v14 = self.views[p]

	if not v14 then
		local gearType = Snapshot.gearTypes[p2]

		if not Gear[gearType] then
			return
		end

		v14 = self:createView(p, gearType, p3, p4, p5, p6)
		self.views[p] = v14
	end

	self:setState(p, p6, p7, p8, p9)
	v14.seenAt = self.snapshotIndex
end

function StructureViews.viewAt(p, p2: number, p3: number)
	return p.byCell[cellKey(p2, p3)] -- inferred equivalent call
end

function StructureViews:setState(p: number, angle: number, hpShare: number, flags: number, value: number?)
	local view = self.views[p]

	if not view then
		return
	end

	local look2 = value or 0

	if look2 ~= view.look then
		local look = view.look
		view.look = look2

		if view.setLook then
			view.setLook(look2, look)
		end

		if view.setSeams and bit32.band(look2, Snap) ~= bit32.band(look or 0, Snap) then
			self:refreshSeamsAround(view.x, view.y)
		end
	end

	local fxNow = self.fxNow or 0

	if hpShare < view.hpShare - 0.001 and (self.optOff or fxNow - (view.hurtFxAt or -1e999) >= 0.3) then
		view.hurtFxAt = fxNow
		view.hurtTimer = 0.15
		self.shaking[p] = view
		view.hpShownUntil = fxNow + 4
		self.barTimers[p] = view

		if view.shown and (self.optOff or (self.hurtFxLeft or 0) > 0) then
			self.hurtFxLeft -= 1
			local effects = self.matchView.effects
			effects:gibs(view.x, view.y, debrisOf(view), 2, 0.8) -- inferred equivalent call

			if view.def.look == "steel" then
				effects:sparks(view.x, view.y - view.def.size * 0.3, -1.5707963267948966, color3, 4)
				Sounds.play("MetalClang", self.matchView:volumeAt(view.x, view.y))
			end

			if view.onHurt then
				view.onHurt()
			end
		end
	end

	if hpShare ~= view.hpShare then
		view.hpShare = hpShare
		self:showHp(view)
	end

	view.angle = angle

	if flags ~= view.flags and view.setFlags then
		view.setFlags(flags)
	end

	view.flags = flags
end

function StructureViews:remove(p: number)
	local ventFlame = self.ventFlames[p]

	if ventFlame then
		ventFlame.jet.root:Destroy()
		self.ventFlames[p] = nil
	end

	local view = self.views[p]

	if not view then
		return
	end

	local matchView = self.matchView

	if view.shown then
		matchView.effects:gibs(view.x, view.y, debrisOf(view), view.kind == "Wall" and 10 or 6, 1.2) -- inferred equivalent call
	end

	if view.kind ~= "Mine" then
		Sounds.play("Break", matchView:volumeAt(view.x, view.y))
	end

	view.root:Destroy()

	if view.jet then
		view.jet.root:Destroy()
	end

	if view.ring then
		view.ring:Destroy()
	end

	if view.groundShadow then
		view.groundShadow:Destroy()
	end

	if view.beam then
		if view.beam.tiles then
			view.beam.tiles.holder:Destroy()
		else
			view.beam.glow:Destroy()
		end

		for _, rider in view.beam.riders do
			rider:Destroy()
		end

		self.beaming[p] = nil
	end

	if self.dropping[p] then
		view.art:Destroy()
		self.dropping[p] = nil
	end

	if view.bounceArt then
		Glow.off(view.bounceArt.glowOwner)
		view.bounceArt.holder:Destroy()
		view.bounceArt = nil
	end

	if view.laserArt then
		Glow.off(view.laserArt.glowOwner)

		if view.laserArt.lensOwner then
			Glow.off(view.laserArt.lensOwner)
		end

		Glow.off(view.laserArt.beamOwner)
		view.laserArt.holder:Destroy()
		view.laserArt.hit:Destroy()
		view.laserArt = nil
	end

	self.views[p] = nil
	self.animated[p] = nil
	self.shaking[p] = nil
	self.barTimers[p] = nil

	if view.hpBar then
		view.hpBar:Destroy()
	end

	if view.badge then
		view.badge:Destroy()
	end

	self.bunkers[p] = nil

	if Shop.onGrid(view.def) then
		for _, v14 in Shop.coveredCells(view.def, view.x, view.y) do
			local v15 = cellKey(v14.X, v14.Y) -- inferred equivalent call

			if self.byCell[v15] == view then
				self.byCell[v15] = nil
			end
		end
	end

	if snapWall(view) then -- inferred equivalent call
		self:refreshSeamsAround(view.x, view.y)
	end
end

function StructureViews:refreshSeamsAround(p: number, p2: number)
	local placeCell = Shop.placeCell

	for _, v14 in v13 do
		local v15 = self.byCell[cellKey(p + v14[1] * placeCell, p2 + v14[2] * placeCell)] -- inferred equivalent call

		if not (v15 and v15.setSeams) then
			continue
		end

		local v16 = snapWall(v15) -- inferred equivalent call
		local setSeams = v15.setSeams
		local v17

		if v16 then
			v17 = snapWall(self.byCell[cellKey(v15.x - placeCell, v15.y)]) -- inferred equivalent call
		else
			v17 = v16
		end

		local v18

		if v16 then
			v18 = snapWall(self.byCell[cellKey(v15.x + placeCell, v15.y)]) -- inferred equivalent call
		else
			v18 = v16
		end

		if v16 then
			v16 = snapWall(self.byCell[cellKey(v15.x, v15.y - placeCell)]) -- inferred equivalent call
		end

		setSeams(v17, v18, v16)
	end
end

function StructureViews:endSnapshot()
	for k, view in self.views do
		if view.seenAt ~= self.snapshotIndex then
			self:remove(k)
		end
	end
end

function StructureViews:turretShot(p: number, p2: number, p3: number)
	local v14 = p - math.cos(p3) * 18
	local v15 = p2 - math.sin(p3) * 18
	local selected = self.byCell[cellKey(v14, v15)] -- inferred equivalent call

	if self.turretOverride then
		selected = self.turretOverride
		self.turretOverride = nil
	end

	if not selected or selected.kind ~= "Turret" then
		return nil
	end

	selected.angle = p3
	selected.shownAngle = p3
	selected.head.Rotation = math.deg(p3)
	selected.recoilTimer = 0.07
	return selected
end

function StructureViews:wrapPixelTurretShots()
	local matchView = self.matchView
	local shot = matchView.shot

	function matchView.shot(p, p2: number, p3: number, p4: number, p5: number, p6: number)
		if p3 == Snapshot.TURRET_GUN then
			local v14 = p4 - math.cos(p6) * 18
			local v15 = p5 - math.sin(p6) * 18
			local turretOverride = self.byCell[cellKey(v14, v15)] -- inferred equivalent call

			if turretOverride and turretOverride.kind == "Turret" and turretOverride.muzzleAt then
				local muzzleAt, v16 = turretOverride.muzzleAt(p6)
				self.turretOverride = turretOverride
				return shot(p, p2, p3, muzzleAt, v16, p6)
			end
		end

		return shot(p, p2, p3, p4, p5, p6)
	end
end

function StructureViews.occupiedCell(p, p2: number, p3: number): boolean
	return p.byCell[cellKey(p2, p3)] ~= nil -- inferred equivalent call
end

function StructureViews:nearestBunker(p: number, p2: number, p3: number)
	local v14 = p3 * p3
	local v15 = nil

	for _, bunker in self.bunkers do
		local v16 = bunker.x - p
		local v17 = bunker.y - p2
		local v18 = v16 * v16 + v17 * v17

		if not (v18 <= v14) then
			continue
		end

		v15 = bunker
		v14 = v18
	end

	return v15
end

local color14 = Color3.fromRGB(60, 66, 80)
local color15 = Color3.fromRGB(18, 15, 28)

local function pixelBarrelShape(unit: number, p: number)
	local v14 = 18 / unit
	local v15 = 6 / unit
	local v16 = math.ceil((math.max(v14, v15))) + 2
	local v17 = v16 * 2
	local v18 = math.rad(p * 360 / 16)
	local v19 = math.cos(v18)
	local v20 = math.sin(v18)
	local shape = PixelUi.shape(nil, v17, v17, function(p2, p3): boolean
		local v21 = p2 + 0.5 - v16
		local v22 = p3 + 0.5 - v16
		local v23 = v21 * v19 + v22 * v20
		return -v15 <= v23 and v23 <= v14 and math.abs(v22 * v19 - v21 * v20) <= 1
	end, color14, color15, 1)

	shape.Position = udim2
	return shape, v16
end

function StructureViews:pixelBarrel(state, p: number, p2: number)
	local v14 = math.round(math.deg(p) / 22.5) % 16
	local shown = state.shapes[v14]

	if not shown then
		local reach
		shown, reach = pixelBarrelShape(self.sprites.unit, v14)
		state.reach = reach
		shown.Parent = state.pivot
		state.shapes[v14] = shown
	end

	local direction = math.rad(v14 * 360 / 16)
	state.direction = direction
	local v15 = self.sprites:px(p2)
	local shownX = state.portX - state.reach - math.round(math.cos(direction) * v15)
	local shownY = state.portY - state.reach - math.round(math.sin(direction) * v15)

	if state.shown ~= shown or state.shownX ~= shownX or state.shownY ~= shownY then
		if state.shown ~= shown then
			if state.shown then
				state.shown.Position = udim2
			end

			state.shown = shown
		end

		state.shownX = shownX
		state.shownY = shownY
		shown.Position = UDim2.fromOffset(shownX, shownY)
	end
end

function StructureViews:createBarrel(data, p: number)
	if data.pixelPorts then
		local holder = self.sprites:holder(data.art, 9)
		local v14 = {
			pivot = holder,
			home = holder.Position,
			shapes = {},
			kick = 0,
			lateral = 0,
			angle = nil,
			used = false
		}

		data.guns[p] = v14
		return v14
	else
		local pivot = Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 9,
			Parent = data.art
		})

		local v14 = {
			pivot = pivot,
			barrel = part(pivot, -6, 0, 24, 5, v.steelDark, {
				anchor = Vector2.new(0, 0.5),
				z = 1,
				outline = true
			}),
			tip = part(pivot, 17, 0, 5, 7, v.steel, { z = 2, outline = true }),
			kick = 0,
			lateral = 0,
			angle = nil,
			used = false
		}
		data.guns[p] = v14
		return v14
	end
end

function StructureViews:updateBunkers(p: number)
	if next(self.bunkers) == nil then
		return
	end

	for _, bunker in self.bunkers do
		table.clear(bunker.occupants)
	end

	local views = self.matchView.players.views

	for k, view in views do
		if not view.sheltered or view.downed then
			continue
		end

		local nearestBunker = self:nearestBunker(view.x, view.y, 12)

		if nearestBunker then
			table.insert(nearestBunker.occupants, k)
		end
	end

	local localPlayer = self.matchView.localPlayer

	for _, bunker in self.bunkers do
		if not bunker.shown then
			continue
		end

		local occupants = bunker.occupants
		local count = #occupants

		local mineShown = table.find(occupants, self.matchView.slot) ~= nil

		if mineShown ~= (bunker.mineShown == true) and bunker.setOutline and bunker.setOutline(mineShown) then
			bunker.mineShown = mineShown
		end

		if count ~= bunker.seated then
			bunker.seated = count

			for k, seatLamp in bunker.seatLamps do
				if typeof(seatLamp) == "table" then
					seatLamp.setOn(k <= count)
				else
					local backgroundColor

					if k <= count then
						backgroundColor = v.seatOn
					else
						backgroundColor = v.seatOff
					end

					seatLamp.BackgroundColor3 = backgroundColor
				end
			end

			bunker.seatLabel.Text = `{count}/{4}`
			local seatLabel2 = bunker.seatLabel
			local textColor = if count > 0 then v.seatOn else v.seatText
			seatLabel2.TextColor3 = textColor
		end

		for _, gun in bunker.guns do
			gun.used = false
		end

		table.sort(occupants)

		for k, occupant in occupants do
			local view = views[occupant]
			local aim

			if view.isLocal then
				aim = localPlayer.aim
			else
				aim = view.aim
			end

			local v14 = bunker.guns[occupant] or self:createBarrel(bunker, occupant)
			v14.used = true
			local lateral = (k - (count + 1) / 2) * 7
			local port

			if bunker.pixelPorts then
				port = pixelPortIndex(bunker, k, count) -- inferred equivalent call
			end

			if aim ~= v14.angle or lateral ~= v14.lateral or port ~= v14.port then
				v14.angle = aim
				v14.lateral = lateral
				v14.port = port

				if bunker.pixelPorts then
					local v15, v16 = pixelBunkerPort(bunker, aim, lateral, port)
					local portX = self.sprites:px(v15)
					local portY = self.sprites:px(v16)
					v14.portX = portX
					v14.portY = portY
					self:pixelBarrel(v14, aim, 0)
				else
					local v15, v16 = bunkerPort(bunker.def, aim, lateral)
					v14.pivot.Position = UDim2.fromOffset(v15, v16)
					v14.pivot.Rotation = math.deg(aim)
				end

				v14.pivot.ZIndex = math.sin(aim) < 0 and 2 or 9
			end

			if not v14.pivotShown then
				v14.pivotShown = true
				Pool.show(v14.pivot, v14.home)
			end

			if not (v14.kick > 0) then
				continue
			end

			v14.kick = math.max(0, v14.kick - p)
			local v15 = 4 * v14.kick / 0.07

			if v14.shapes then
				self:pixelBarrel(v14, v14.angle, v15)
			else
				v14.barrel.Position = UDim2.fromOffset(-6 - v15, 0)
				v14.tip.Position = UDim2.fromOffset(17 - v15, 0)
			end
		end

		for _, gun in bunker.guns do
			if gun.used or gun.pivotShown == false then
				continue
			end

			gun.pivotShown = false
			gun.angle = nil
			Pool.hide(gun.pivot, udim2)
		end
	end
end

function StructureViews:bunkerShot(p: number, p2: number, p3: number, p4: number)
	local nearestBunker = self:nearestBunker(p2, p3, 12)

	if not nearestBunker then
		return nil, nil
	end

	local gun = nearestBunker.guns[p]

	if gun then
		gun.kick = 0.07
	end

	if gun and gun.direction then
		local unit = self.sprites.unit
		return
			nearestBunker.pixelX + gun.portX * unit + math.cos(gun.direction) * 18,
			nearestBunker.pixelY + gun.portY * unit + math.sin(gun.direction) * 18
	end

	if nearestBunker.pixelPorts then
		local v14, v15 = pixelBunkerPort(nearestBunker, p4, not gun and 0 or gun.lateral, gun and gun.port)
		return nearestBunker.pixelX + v14 + math.cos(p4) * 18, nearestBunker.pixelY + v15 + math.sin(p4) * 18
	end

	local v14, v15 = bunkerPort(nearestBunker.def, p4, not gun and 0 or gun.lateral)
	return nearestBunker.x + v14 + math.cos(p4) * 18, nearestBunker.y + v15 + math.sin(p4) * 18
end

local function setDropShadow(data, p: number) -- 1 equivalent call inferred from this helper
	if data.dropShadow then
		data.dropShadow(p * 0.65 + 0.35, (p * 0.8 + 0.2) * 0.32)
		return
	end

	local v14 = data.def.size * (p * 0.65 + 0.35)
	data.shadow.Size = UDim2.fromOffset(v14, v14)
	data.shadow.BackgroundTransparency = 1 - (p * 0.8 + 0.2) * 0.32
end

function StructureViews:startDrop(state)
	local art = state.art
	art.Parent = self.matchView.view.layers.Effects
	art.ZIndex = 900000

	if state.pixelX then
		art.Position = UDim2.fromScale(state.pixelX, self.sprites:snap(state.pixelY - 480))
	else
		art.Position = UDim2.new(state.x, 0, state.y, -480)
	end

	state.dropTimer = 0
	state.landed = false
	setDropShadow(state, 0) -- inferred equivalent call
	self.dropping[state.id] = state
end

function StructureViews:updatePixelDrop(p: number, state)
	local art = state.art
	local sprites = self.sprites

	if state.landed then
		local v14 = (state.dropTimer - landDelay) / 0.16

		if v14 >= 1 then
			art.Parent = state.root
			art.ZIndex = 2
			art.Position = UDim2.fromOffset(0, 0)
			self.dropping[p] = nil
		else
			art.Position = UDim2.fromScale(
				state.pixelX,
				sprites:snap(state.pixelY - math.sin(v14 * 3.141592653589793) * 5)
			)
		end
	else
		local v14 = math.min(1, state.dropTimer / landDelay)
		art.Position = UDim2.fromScale(state.pixelX, sprites:snap(state.pixelY - (1 - v14 * v14) * 480))
		setDropShadow(state, v14)

		if v14 >= 1 then
			state.landed = true
			art.Parent = self.layer
			art.ZIndex = state.root.ZIndex
			art.Position = UDim2.fromScale(state.pixelX, state.pixelY)
			self:landBunker(state)
		end
	end
end

function StructureViews:updateDrops(p: number)
	for k, v14 in self.dropping do
		v14.dropTimer += p
		local art = v14.art

		if v14.pixelX then
			self:updatePixelDrop(k, v14)
		elseif v14.landed then
			local v15 = (v14.dropTimer - landDelay) / 0.16

			if v15 >= 1 then
				art.Position = UDim2.fromOffset(0, 0)
				self.dropping[k] = nil
			else
				art.Position = UDim2.fromOffset(0, math.sin(v15 * 3.141592653589793) * -5)
			end
		else
			local v15 = math.min(1, v14.dropTimer / landDelay)
			art.Position = UDim2.new(v14.x, 0, v14.y, (1 - v15 * v15) * -480)
			setDropShadow(v14, v15)

			if v15 >= 1 then
				v14.landed = true
				art.Parent = v14.root
				art.ZIndex = 2
				art.Position = UDim2.fromOffset(0, 0)
				self:landBunker(v14)
			end
		end
	end
end

function StructureViews:setBadge(data)
	local badge = data.badge

	if badge then
		badge.Visible = data.shown ~= false and data.landed ~= false
	end
end

function StructureViews.markQuietLand(p, p2: number, p3: number)
	local now = os.clock()

	for k, quietLand in p.quietLands do
		if now - quietLand > 3 then
			p.quietLands[k] = nil
		end
	end

	p.quietLands[`{math.round(p2)},{math.round(p3)}`] = now
end

function StructureViews:landBunker(data)
	local matchView = self.matchView
	self:setBadge(data)
	local halfSize = data.def.size / 2
	matchView.effects:dust(data.x, data.y + halfSize * 0.4, data.def.size * 1.15, color)
	local formatted = `{math.round(data.x)},{math.round(data.y)}`

	if self.quietLands[formatted] then
		self.quietLands[formatted] = nil
		Sounds.play("BunkerLand", matchView:volumeAt(data.x, data.y) * 0.4)
	else
		matchView.effects:gibs(data.x, data.y + halfSize * 0.5, v4, 10, 1.1)

		local landRadius = data.def.landRadius or halfSize
		matchView.effects:ring(data.x, data.y, landRadius, color2)
		matchView.effects:ring(data.x, data.y, landRadius * 0.65, color2)
		local volumeAt = matchView:volumeAt(data.x, data.y)
		Sounds.play("BunkerLand", volumeAt)
		local localPlayer = matchView.localPlayer
		local v14 = data.x - localPlayer.x
		local v15 = data.y - localPlayer.y
		local v16 = 1 - math.clamp(math.sqrt(v14 * v14 + v15 * v15) / 650, 0, 1)

		if v16 > 0 then
			matchView:shake(v16 * 10)
			Haptics.play("boom", v16 * 0.8)
		end
	end
end

function StructureViews.countOf(p, p2: number, p3: string)
	local count = 0

	for _, view in p.views do
		if view.owner == p2 and view.gearId == p3 then
			count += 1
		end
	end

	return count
end

function StructureViews:updateOverclock(state, p: number)
	local v14 = bit32.band(state.flags, Overclocked) ~= 0
	local overclockRing = state.overclockRing

	if v14 and not overclockRing then
		local v15 = (state.def.radius or 20) * 2.6

		if self.sprites then
			local overclockFills
			overclockRing, overclockFills = pixelRing(self.sprites, state.root, v15, v.overclock, true)
			state.overclockFills = overclockFills

			for _, child in overclockRing:GetChildren() do
				PixelUi.paintRun(child, nil, child.Name == "Fill" and 0.82 or 0.1)
			end
		else
			overclockRing = part(state.root, 0, 0, v15, v15, v.overclock, {
				z = 1,
				round = true,
				transparency = 0.82,
				stroke = v.overclock,
				strokeThickness = 2
			})
		end

		state.overclockRing = overclockRing
	end

	if overclockRing then
		if state.overclockShown ~= v14 then
			state.overclockShown = v14
			overclockRing.Visible = v14
		end

		if v14 then
			local backgroundTransparency = math.sin(p * 7 + state.id) * 0.12 + 0.8

			if state.overclockFills then
				setRingFill(state, "overclockAlpha", state.overclockFills, backgroundTransparency)
			else
				overclockRing.BackgroundTransparency = backgroundTransparency
			end
		end
	end
end

function StructureViews:createMedBeam(p)
	local effects = self.matchView.view.layers.Effects
	local fxRailBeam = self.sprites and self.sprites:get("fx_rail_beam")
	local tiles

	if fxRailBeam then
		tiles = {
			holder = self.sprites:holder(effects, 1),
			slots = {},
			sprite = fxRailBeam,
			fps = 0
		}

		local Sprites2 = require(script.Parent.Parent.Pixel.Sprites)
		tiles.fps = Sprites2.fps(fxRailBeam, nil, 20)

		tiles.holder.Visible = false

		tiles.glow = Glow.attach(tiles.holder, "beam", 1, v.heal)
	end

	local glow

	if not tiles then
		glow = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = v.heal,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Visible = false,
			Parent = effects
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("Frame", {
				Name = "Core",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -4, 0, 3),
				BackgroundColor3 = v.healCore,
				BorderSizePixel = 0
			}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		})
	end

	local fxHeal = self.sprites and self.sprites:get("fx_heal")
	local riders = {}
	local labels = nil

	for i = 1, 2 do
		if fxHeal then
			local holder = self.sprites:holder(effects, 2)
			local Sprites2 = require(script.Parent.Parent.Pixel.Sprites)
			local slot = Sprites2.slot(holder, 1)
			self.sprites:apply(slot, fxHeal, 5, false, 1, 0, 12)
			holder.Visible = false
			riders[i] = holder
			labels = labels or {}
			labels[i] = slot.label
		else
			riders[i] = Kit.icon("fxPlus", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(12, 12),
				ImageColor3 = v.healCore,
				ZIndex = 2,
				Visible = false,
				Parent = effects
			})
		end
	end

	p.beam = { glow = glow, tiles = tiles, riders = riders, riderLabels = labels }
end

function StructureViews:beamEnd(p)
	if p.beamSlot then
		local view = self.matchView.players:getView(p.beamSlot)

		if view then
			return view.x, view.y - (self.matchView.pixel and 12 or 24)
		end
	else
		local v14 = p.beamStructure and self.views[p.beamStructure]

		if v14 then
			return v14.x, v14.y - 12
		end
	end

	return nil, nil
end

function StructureViews:ventMotes(data)
	local effects = self.matchView.effects
	local v14 = data.x + (data.lightX or 0)
	local v15 = data.y + (data.lightY or data.ventY or -26)

	for i = 1, 6 do
		local v16 = (i / 6 + math.random() * 0.1) * 3.141592653589793 * 2
		local v17 = math.cos(v16)
		local v18 = math.sin(v16)
		local v19 = {
			x = v14 + v17 * 34,
			y = v15 + v18 * 34,
			vx = -v17 * 113.33333333333334,
			vy = -v18 * 113.33333333333334,
			w = 3,
			h = 3,
			color = 0,
			life = 0.285
		}
		local color16

		if i % 2 == 0 then
			color16 = Poison.colors.core
		else
			color16 = Poison.colors.gas
		end

		v19.color = color16
		effects:particle(v19)
	end
end

function StructureViews:ventPuff(p: number, p2: number, puffEvery: number, value: number?)
	local view = self.views[p]

	if not view or view.kind ~= "Vent" then
		return
	end

	local matchView = self.matchView
	local time = matchView.time
	view.puffAt = time
	view.puffEvery = puffEvery
	view.glowPuffAt = time

	if p2 ~= view.ringRange then
		self:setRangeRing(view, p2)
	end

	if view.shown == false then
		return
	end

	local effects = matchView.effects
	local v14 = view.x + (value or 0) * 60
	local y = view.y
	effects:burst(view.x + (view.lightX or 0), y + (view.lightY or view.ventY or -26), 12, Poison.colors.core)

	effects:gasPop(v14, y + (view.ventY or -26), 16)
	effects:pulse(v14, y, p2, v.gas, 0.45)
	Sounds.play("GasPuff", matchView:volumeAt(v14, y))

	if time - (self.ventFxAt or -1e999) > 0.5 then
		self.ventFxAt = time
		self.ventFxCount = 0
	end

	if self.ventFxCount >= 4 then
		return
	end

	self.ventFxCount += 1
	local fx = matchView.pixel and matchView.pixel.fx

	if fx then
		fx:glowPulse(v14, y, p2 * 1.3, v.gas, 0.5, "Aura")
	end

	local sprites = self.sprites

	local v15 = math.random() * 3.141592653589793 * 2

	for i = 1, 6 do
		local v16 = v15 + i / 6 * 3.141592653589793 * 2

		for _, v17 in v2 do
			local v18 = v14 + math.cos(v16) * p2 * v17
			local v19 = y + math.sin(v16) * p2 * v17

			if fx and sprites:get("fx_gas_puff") then
				fx:play("fx_gas_puff", v18, v19, {
					delay = 0.45 * v17 * 0.8,
					layer = "Aura",
					z = 6
				})
			else
				effects:puff(v18, v19, 14, v.gas, 0.45)
			end
		end
	end

	local ventFound = self.ventFound or {}
	self.ventFound = ventFound
	local near = matchView.enemies:findNear(v14, y, p2, ventFound)
	local v16 = sprites and sprites:get("fx_poison_sparkle") and "fx_poison_sparkle" or "fx_extra_sparkle"
	local count = 0

	for i = 1, near do
		local v17 = ventFound[i]

		if not v17.onScreen then
			continue
		end

		local v18 = v17.x - v14
		local v19 = v17.y - y
		local v20 = math.clamp(math.sqrt(v18 * v18 + v19 * v19) / p2, 0, 1)
		local v21 = v17.y - v17.radius * 1.6

		if fx and sprites:get(v16) then
			local x = v17.x
			local v22 = {
				delay = v20 * 0.45,
				color = 0
			}
			local color16

			if v16 ~= "fx_poison_sparkle" then
				color16 = v.gas
			end

			v22.color = color16
			fx:play(v16, x, v21, v22)
		else
			effects:bubble(v17.x, v21, v.gas)
		end

		count += 1

		if count >= 10 then
			break
		end
	end

	table.clear(ventFound)
end

function StructureViews:medBeam(p: number, beamSlot: number?, beamStructure: number?)
	local view = self.views[p]

	if not view or view.kind ~= "Medic" then
		return nil, nil, false
	end

	local time = self.matchView.time
	local v14 = self.beaming[p] == nil or view.beamSlot ~= beamSlot or view.beamStructure ~= beamStructure
	view.beamSlot = beamSlot
	view.beamStructure = beamStructure
	view.beamUntil = time + 0.65
	view.beamAt = time

	if not view.beam then
		self:createMedBeam(view)
	end

	self.beaming[p] = view
	local beamEnd, v15 = self:beamEnd(view)
	return beamEnd, v15, v14
end

function StructureViews:updateMedBeamTiles(data, p: number, p2: number, p3: number, p4: number, p5: number, flag: boolean)
	local sprites = self.sprites
	local holder = data.holder
	holder.Position = UDim2.fromScale(sprites:snap(p), sprites:snap(p2))
	holder.Rotation = math.deg((math.atan2(p4, p3)))
	local v14 = math.clamp(math.ceil(math.sqrt(p3 * p3 + p4 * p4) / (8 * sprites.unit)), 1, 40)
	local sprite = data.sprite
	local v15 = math.floor(p5 * data.fps) % #sprite.frames + 1
	local imageTransparency = flag and 0 or 0.25

	if data.glow then
		local v16 = v14 * 8
		local v17 = sprite.frames[1][4] * Glow.KINDS.beam.thick
		data.glow.Size = UDim2.fromOffset(v16 + v17, v17)
		data.glow.Position = UDim2.fromOffset(v16 / 2, 0)
	end

	for i = 1, math.max(v14, #data.slots) do
		local v16 = data.slots[i]

		if i <= v14 then
			if not v16 then
				local Sprites2 = require(script.Parent.Parent.Pixel.Sprites)
				v16 = Sprites2.slot(holder, 1)
				v16.label.ImageColor3 = v.heal
				data.slots[i] = v16
			end

			sprites:apply(v16, sprite, v15, false, 1, (i - 1) * 8, 0)
			v16.label.ImageTransparency = imageTransparency
		elseif v16 then
			sprites:park(v16)
		end
	end

	Pool.show(holder)
end

function StructureViews:updateMedBeams(p: number)
	for k, v14 in self.beaming do
		local beam = v14.beam
		local v15, v16

		if p <= v14.beamUntil then
			v15, v16 = self:beamEnd(v14)
		end

		if v15 then
			local v17 = v14.x
			local v18 = v14.y - 25

			if v14.beamX then
				v17 = v14.pixelX + v14.beamX
				v18 = v14.pixelY + v14.beamY
			end

			local v19 = v15 - v17
			local v20 = v16 - v18
			local v21 = math.max(0, 1 - (p - v14.beamAt) / 0.18)

			if beam.tiles then
				self:updateMedBeamTiles(beam.tiles, v17, v18, v19, v20, p, v21 > 0.5)
			else
				local glow = beam.glow
				glow.Position = UDim2.fromScale((v17 + v15) / 2, (v18 + v16) / 2)
				glow.Size = UDim2.fromOffset(
					math.sqrt(v19 * v19 + v20 * v20) + 4,
					(math.sin(p * 14 + k) * 0.15 + 0.85 + v21 * 0.6) * 9
				)

				glow.Rotation = math.deg((math.atan2(v20, v19)))
				glow.BackgroundTransparency = 0.5 - v21 * 0.25
				Pool.show(glow)
			end

			for k2, rider in beam.riders do
				local v22 = (p * 1.6 + (k2 - 1) / #beam.riders) % 1
				local imageTransparency = math.clamp(1 - math.min(v22, 1 - v22) * 6, 0, 1)

				if beam.riderLabels then
					local sprites = self.sprites
					rider.Position = UDim2.fromScale(sprites:snap(v17 + v19 * v22), sprites:snap(v18 + v20 * v22))
					beam.riderLabels[k2].ImageTransparency = math.round(imageTransparency * 4) / 4
				else
					rider.Position = UDim2.fromScale(v17 + v19 * v22, v18 + v20 * v22)
					rider.ImageTransparency = imageTransparency
				end

				Pool.show(rider)
			end
		else
			if beam.tiles then
				Pool.hide(beam.tiles.holder)
			else
				Pool.hide(beam.glow)
			end

			for _, rider in beam.riders do
				Pool.hide(rider)
			end

			self.beaming[k] = nil
		end
	end
end

local function sheetRect(sprites, p, p2: number) -- 7 equivalent calls inferred from this helper
	return p.frames[p2] or p.frames[1], sprites.data.sheets[p.sheet]
end

function StructureViews:laserArt(p)
	local laserArt = p.laserArt

	if laserArt ~= nil then
		return laserArt or nil
	end

	local sprites = self.sprites
	local fxLaserBeam = sprites and sprites:get("fx_laser_beam")

	if not fxLaserBeam then
		p.laserArt = false
		return nil
	end

	local effects = self.matchView.view.layers.Effects
	local holder = sprites:holder(effects, 31)
	local _, v14 = sheetRect(sprites, fxLaserBeam, 1) -- inferred equivalent call
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)

	if v14.content then
		imageLabel.ImageContent = v14.content
	else
		imageLabel.Image = v14.image
	end

	imageLabel.ScaleType = Enum.ScaleType.Tile
	imageLabel.ImageTransparency = 1
	imageLabel.Parent = holder
	local fxLaserEnd = sprites:get("fx_laser_end")
	local imageLabel2

	if fxLaserEnd then
		local _, v15 = sheetRect(sprites, fxLaserEnd, 1) -- inferred equivalent call
		imageLabel2 = Instance.new("ImageLabel")
		imageLabel2.BackgroundTransparency = 1
		imageLabel2.ResampleMode = Enum.ResamplerMode.Pixelated
		imageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)

		if v15.content then
			imageLabel2.ImageContent = v15.content
		else
			imageLabel2.Image = v15.image
		end

		imageLabel2.ImageTransparency = 1
		imageLabel2.Parent = holder
	end

	local fxLaserMuzzle = sprites:get("fx_laser_muzzle")
	local muzzleSlot = fxLaserMuzzle and Sprites.slot(holder, 3)

	if muzzleSlot then
		muzzleSlot.label.ImageTransparency = 1
	end

	local fxLaserHit = sprites:get("fx_laser_hit")
	local holder2 = sprites:holder(effects, 32)
	local slot = Sprites.slot(holder2, 1)
	slot.label.ImageTransparency = 1
	local laserArt2 = {
		holder = holder,
		body = imageLabel,
		beam = fxLaserBeam,
		cap = imageLabel2,
		endSprite = fxLaserEnd,
		muzzleSlot = muzzleSlot,
		muzzleSprite = fxLaserMuzzle,
		hit = holder2,
		hitSlot = slot,
		hitSprite = fxLaserHit,
		glowOwner = { glow = Glow.label(holder2, 0) },
		lensOwner = muzzleSlot and { glow = Glow.label(holder, 0) } or nil,
		beamOwner = { glow = Glow.label(holder, 0) },
		frame = 0
	}

	p.laserArt = laserArt2
	return laserArt2
end

function StructureViews:updateBounce(state, p: number, p2: number?, p3: number?)
	local bounceTarget = state.bounceTarget
	local enemies = self.matchView.enemies
	local v14 = bounceTarget and p2 and enemies and enemies.views[bounceTarget]
	local bounceArt = state.bounceArt

	if v14 and not v14.dead then
		local x = v14.x
		local v15 = v14.y - (v14.radius or 14) * 0.9
		local v16 = math.clamp((p - (state.bounceSince or p)) / math.max(0.05, state.def.rampTime or 1), 0, 1)
		local sprites = self.sprites
		local fxLaserBeamBounce = sprites and (sprites:get("fx_laser_beam_bounce") or sprites:get("fx_laser_beam"))

		if fxLaserBeamBounce then
			if not bounceArt then
				local holder = sprites:holder(self.matchView.view.layers.Effects, 31)
				local _, v17 = sheetRect(sprites, fxLaserBeamBounce, 1) -- inferred equivalent call
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.BackgroundTransparency = 1
				imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
				imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)

				if v17.content then
					imageLabel.ImageContent = v17.content
				else
					imageLabel.Image = v17.image
				end

				imageLabel.ScaleType = Enum.ScaleType.Tile
				imageLabel.ImageTransparency = 1
				imageLabel.Parent = holder
				bounceArt = {
					holder = holder,
					body = imageLabel,
					frame = 0,
					glowOwner = { glow = Glow.label(holder, 0) }
				}
				state.bounceArt = bounceArt
			end

			local unit = sprites.unit
			local snapped = sprites:snap(p2)
			local snapped2 = sprites:snap(p3)
			local v17 = x - snapped
			local v18 = v15 - snapped2
			local v19 = math.max(1, (math.round(math.sqrt(v17 * v17 + v18 * v18) / unit)))
			local v20 = math.atan2(v18, v17)
			local frame = math.min(#fxLaserBeamBounce.frames, math.floor(v16 * #fxLaserBeamBounce.frames) + 1)

			if frame ~= bounceArt.frame then
				bounceArt.frame = frame
				local v21 = sheetRect(sprites, fxLaserBeamBounce, frame) -- inferred equivalent call
				bounceArt.body.ImageRectOffset = Vector2.new(v21[1], v21[2])
				bounceArt.body.ImageRectSize = Vector2.new(v21[3], v21[4])
				bounceArt.body.TileSize = UDim2.fromOffset(v21[3], v21[4])
				bounceArt.rows = v21[4]
			end

			bounceArt.holder.Position = UDim2.fromScale(snapped, snapped2)
			bounceArt.body.Size = UDim2.fromOffset(v19, bounceArt.rows)
			bounceArt.body.Position = UDim2.fromOffset(math.cos(v20) * v19 / 2, math.sin(v20) * v19 / 2)
			bounceArt.body.Rotation = math.deg(v20)
			local glowOwner = bounceArt.glowOwner

			if glowOwner.glowOn or Glow.take(glowOwner, "laserBeam") then
				local v21 = (bounceArt.rows or 3) * Glow.KINDS.laserBeam.thick
				glowOwner.glow.Size = UDim2.fromOffset(v19 + v21, v21)
				glowOwner.glow.Position = bounceArt.body.Position
				glowOwner.glow.Rotation = bounceArt.body.Rotation
				glowOwner.glow.ImageColor3 = state.def.color
				glowOwner.glow.ImageTransparency = Glow.KINDS.laserBeam.alpha - v16 * 0.18
			end

			if not bounceArt.shown then
				bounceArt.shown = true
				bounceArt.body.ImageTransparency = 0
			end
		else
			local beams = self.matchView.beams

			if beams then
				local lerped = state.def.color:Lerp(Color3.new(1, 1, 1), v16 * 0.45)
				beams:line(`bounce{state.id}`, p2, p3, x, v15, state.def.beamWidth * 0.9 * 0.6, 0.1, lerped)
			end
		end
	elseif bounceArt and bounceArt.shown then
		bounceArt.shown = false
		bounceArt.body.ImageTransparency = 1
		Glow.off(bounceArt.glowOwner)
		bounceArt.holder.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end
end

function StructureViews:hideLaser(p)
	local laserArt = p.laserArt

	if laserArt and laserArt.shown then
		laserArt.shown = false
		laserArt.body.ImageTransparency = 1
		laserArt.hitSlot.label.ImageTransparency = 1

		if laserArt.cap then
			laserArt.cap.ImageTransparency = 1
		end

		if laserArt.muzzleSlot then
			laserArt.muzzleSlot.label.ImageTransparency = 1
		end

		Glow.off(laserArt.glowOwner)

		if laserArt.lensOwner then
			Glow.off(laserArt.lensOwner)
		end

		Glow.off(laserArt.beamOwner)
		laserArt.hitShown = false
		laserArt.hit.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end
end

function StructureViews:fxKeep(p)
	local otherFx = self.matchView.otherFx
	return otherFx == nil or otherFx:keepId(p.owner, p.id, "gear")
end

function StructureViews:updateLaser(state, p: number)
	local def = state.def
	local matchView = self.matchView
	local laserSoundKey = state.laserTarget
	local v14 = laserSoundKey and matchView.enemies and matchView.enemies.views[laserSoundKey]
	local x, v15, v16

	if v14 and not v14.dead then
		local radius = v14.radius or 14
		x = v14.x
		v15 = v14.y - radius * 0.9
		v16 = math.atan2(v14.y - state.y, v14.x - state.x)
	else
		local laserZap = state.laserZap

		if laserZap and not (laserZap.untilTime <= p) then
			x = laserZap.x
			v15 = laserZap.y
			v16 = math.atan2(laserZap.footY - state.y, x - state.x)
		else
			state.laserZap = nil
			state.laserSoundKey = nil
			self:hideLaser(state)
			self:updateBounce(state, p)
			return
		end
	end

	state.angle = v16
	state.shownAngle = v16

	if state.head then
		state.head.Rotation = math.deg(v16)
	end

	local v17 = state.x + math.cos(v16) * 24
	local v18 = state.y - 12 + math.sin(v16) * 24

	if state.lensAt then
		v17, v18 = state.lensAt(v16)
	end

	local v19 = math.clamp((p - (state.laserSince or p)) / math.max(0.05, def.rampTime or 1), 0, 1)
	local fxKeep = self:fxKeep(state)
	local v20

	if fxKeep then
		v20 = x
	end

	local v21

	if fxKeep then
		v21 = v15
	end

	self:updateBounce(state, p, v20, v21)
	local volumeAt = matchView:volumeAt(state.x, state.y)

	if volumeAt > 0.02 then
		if not v14 or v14.dead then
			laserSoundKey = state.laserZap
		end

		if state.laserSoundKey ~= laserSoundKey then
			state.laserSoundKey = laserSoundKey
			Sounds.play("MechLaserOn", volumeAt)
		end

		if v19 >= 1 and v14 and not v14.dead and state.laserHeatAt ~= state.laserSince then
			state.laserHeatAt = state.laserSince
			Sounds.play("MechLaserHeat", volumeAt)
		end

		self.laserLoud = math.max(self.laserLoud or 0, volumeAt)
	end

	if not fxKeep then
		self:hideLaser(state)
		return
	end

	local laserArt = self:laserArt(state)

	if laserArt then
		local sprites = self.sprites
		local unit = sprites.unit
		local snapped = sprites:snap(v17)
		local snapped2 = sprites:snap(v18)
		local v22 = x - snapped
		local v23 = v15 - snapped2
		local v24 = math.max(1, (math.round(math.sqrt(v22 * v22 + v23 * v23) / unit)))
		local v25 = math.atan2(v23, v22)
		local v26 = math.cos(v25)
		local v27 = math.sin(v25)
		local frame = math.min(#laserArt.beam.frames, math.floor(v19 * #laserArt.beam.frames) + 1)
		local v28

		if laserArt.cap and laserArt.endSprite then
			v28 = math.min(
				sheetRect(sprites, laserArt.endSprite, math.min(frame, #laserArt.endSprite.frames))[3], -- inferred equivalent call
				(math.max(0, v24 - 2))
			)
		else
			v28 = 0
		end

		if frame ~= laserArt.frame then
			laserArt.frame = frame
			local v29 = sheetRect(sprites, laserArt.beam, frame) -- inferred equivalent call
			laserArt.body.ImageRectOffset = Vector2.new(v29[1], v29[2])
			laserArt.body.ImageRectSize = Vector2.new(v29[3], v29[4])
			laserArt.body.TileSize = UDim2.fromOffset(v29[3], v29[4])
			laserArt.rows = v29[4]

			if laserArt.cap then
				local v30 = sheetRect(sprites, laserArt.endSprite, math.min(frame, #laserArt.endSprite.frames)) -- inferred equivalent call
				laserArt.cap.ImageRectOffset = Vector2.new(v30[1], v30[2])
				laserArt.cap.ImageRectSize = Vector2.new(v30[3], v30[4])
				laserArt.capRows = v30[4]
			end
		end

		local v29 = math.max(1, v24 - v28)

		local barrelBehind = state.barrelBehind == true

		if barrelBehind ~= laserArt.behind then
			laserArt.behind = barrelBehind

			if barrelBehind then
				laserArt.holder.Parent = state.root.Parent
				laserArt.holder.ZIndex = state.root.ZIndex - 1
			else
				laserArt.holder.Parent = self.matchView.view.layers.Effects
				laserArt.holder.ZIndex = 31
			end
		end

		laserArt.holder.Position = UDim2.fromScale(snapped, snapped2)
		laserArt.body.Size = UDim2.fromOffset(v29, laserArt.rows)
		laserArt.body.Position = UDim2.fromOffset(v26 * v29 / 2, v27 * v29 / 2)
		laserArt.body.Rotation = math.deg(v25)

		if laserArt.cap then
			local v30 = v29 + v28 / 2
			laserArt.cap.Size = UDim2.fromOffset(v28, laserArt.capRows or laserArt.rows)
			laserArt.cap.Position = UDim2.fromOffset(v26 * v30, v27 * v30)
			laserArt.cap.Rotation = math.deg(v25)
		end

		if laserArt.muzzleSlot then
			local v30 = #laserArt.muzzleSprite.frames
			sprites:apply(laserArt.muzzleSlot, laserArt.muzzleSprite, math.floor(p * 12) % v30 + 1)
		end

		self.laserHits = (self.laserHits or 0) + 1
		local hitShown = self.laserHits <= 6

		if hitShown then
			laserArt.hit.Position = UDim2.fromScale(sprites:snap(x), sprites:snap(v15))

			if laserArt.hitSprite then
				local v30 = #laserArt.hitSprite.frames
				sprites:apply(
					laserArt.hitSlot,
					laserArt.hitSprite,
					math.floor(p * Sprites.fps(laserArt.hitSprite, nil, 14)) % v30 + 1
				)
			end

			if not laserArt.glowOwner.glowOn and Glow.take(laserArt.glowOwner, "laserHit") then
				Glow.round(laserArt.glowOwner, 14, def.color)
			end

			local lensOwner = laserArt.lensOwner

			if lensOwner and not lensOwner.glowOn and Glow.take(lensOwner, "laserLens") then
				Glow.round(lensOwner, 12, def.color)
			end

			local beamOwner = laserArt.beamOwner

			if beamOwner.glowOn or Glow.take(beamOwner, "laserBeam") then
				local glow = beamOwner.glow
				local v30 = (laserArt.rows or 3) * Glow.KINDS.laserBeam.thick
				glow.Size = UDim2.fromOffset(v24 + v30, v30)
				glow.Position = UDim2.fromOffset(v26 * v24 / 2, v27 * v24 / 2)
				glow.Rotation = math.deg(v25)
				glow.ImageColor3 = def.color
				glow.ImageTransparency = Glow.KINDS.laserBeam.alpha - v19 * 0.18
			end
		elseif laserArt.hitShown then
			Glow.off(laserArt.glowOwner)

			if laserArt.lensOwner then
				Glow.off(laserArt.lensOwner)
			end

			Glow.off(laserArt.beamOwner)
			laserArt.hit.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		end

		if hitShown ~= laserArt.hitShown then
			laserArt.hitShown = hitShown
			laserArt.hitSlot.label.ImageTransparency = hitShown and 0 or 1
		end

		if not laserArt.shown then
			laserArt.shown = true
			laserArt.body.ImageTransparency = 0

			if laserArt.cap then
				laserArt.cap.ImageTransparency = 0
			end

			if laserArt.muzzleSlot then
				laserArt.muzzleSlot.label.ImageTransparency = 0
			end
		end
	else
		local beams = matchView.beams

		if not beams then
			return
		end

		local lerped = def.color:Lerp(Color3.new(1, 1, 1), v19 * 0.45)
		beams:line(`laser{state.id}`, v17, v18, x, v15, def.beamWidth * 0.9 * (v19 * 0.7 + 1), 0.1, lerped)

		if (state.laserSparkAt or 0) <= p then
			state.laserSparkAt = p + 0.12
			matchView.effects:sparks(x, v15, v16 + 3.141592653589793, lerped, v19 >= 1 and 3 or 2)
		end
	end
end

function StructureViews:update(p: number, p2: number)
	self.fxNow = p2

	self.optOff = RunService:IsStudio() and workspace:GetAttribute("StructOptOff") == true
	self.hurtFxLeft = LowEnd.pick(8, 8, 3)

	local view = self.matchView.view
	local cameraX = view.cameraX
	local cameraY = view.cameraY

	if self.cullDirty or math.abs(cameraX - self.cullX) > 24 or math.abs(cameraY - self.cullY) > 24 then
		self.cullDirty = false
		self.cullX = cameraX
		self.cullY = cameraY
		local visibleSize, v14 = view:getVisibleSize()
		local v15 = visibleSize / 2 + 80 + 24
		local v16 = v14 / 2 + 80 + 24

		for _, view2 in self.views do
			local v17

			if math.abs(view2.x - cameraX) <= v15 then
				v17 = math.abs(view2.y - cameraY) <= v16
			else
				v17 = false
			end

			if v17 == view2.shown then
				continue
			end

			view2.shown = v17

			for _, v18 in { view2.root, view2.ring, view2.groundShadow } do
				if v17 then
					Pool.unpark(v18)
				end

				v18.Visible = v17

				if not (v17 or self.optOff) then
					Pool.park(v18)
				end
			end

			if view2.badge then
				self:setBadge(view2)
			end

			if not view2.jet or v17 then
				continue
			end

			setJetVisible(view2.jet, false) -- inferred equivalent call
			view2.jet.on = false
		end
	end

	for k, barTimer in self.barTimers do
		if not ((barTimer.hpShownUntil or 0) <= p2) then
			continue
		end

		self.barTimers[k] = nil

		if self.views[k] == barTimer then
			self:showHp(barTimer)
		end
	end

	for k, v14 in self.shaking do
		v14.hurtTimer -= p

		if v14.hurtTimer > 0 then
			v14.offsetX = (math.random() * 2 - 1) * 2.5
			v14.offsetY = (math.random() * 2 - 1) * 2.5
		else
			v14.offsetX = 0
			v14.offsetY = 0
			self.shaking[k] = nil
		end

		if v14.pixelX then
			local sprites = self.sprites
			v14.root.Position = UDim2.fromScale(sprites:snap(v14.x + v14.offsetX), sprites:snap(v14.y + v14.offsetY))
		else
			v14.root.Position = UDim2.new(v14.x, v14.offsetX, v14.y, v14.offsetY)
		end
	end

	local count = 0
	local count2 = 0

	for _, v14 in self.animated do
		if not (v14.jet and v14.shown and (v14.jet.visible or bit32.band(v14.flags, Firing) ~= 0 and self:fxKeep(v14))) then
			continue
		end

		count += 1
	end

	for _, handFlame in self.handFlames do
		if p2 < handFlame.untilTime or handFlame.jet.visible then
			count2 += 1
		end
	end

	for _, ventFlame in self.ventFlames do
		if p2 < ventFlame.untilTime or ventFlame.jet.visible then
			count2 += 1
		end
	end

	local v14 = count + count2
	local v15 = LowEnd.deep() and 40 or 96
	local v16 = LowEnd.deep() and 2 or 3

	local v17 = v15 * 2
	local v18 = math.clamp(math.floor(v15 / math.max(1, v14)), v16, 48)

	if v17 < v18 * v14 then
		v18 = math.max(1, (math.floor(v17 / v14)))
	end

	local v19 = math.min(v14, v17)
	local v20

	if v17 < v14 then
		v20 = self:nearJetCut(p2, (math.max(0, v17 - count2)))
	end

	local v21 = v14 <= 6
	local v22 = self:updateVentFlames(p2, p, v18, self:updateHandFlames(p2, p, v18, v19, v21), v21)

	local has = Sounds.has("FlameLoop")

	self.laserHits = 0
	self.laserLoud = 0
	local turretLoopVolume = 0

	for _, v23 in self.animated do
		if not v23.shown then
			continue
		end

		if v23.tick then
			v23.tick(p2)
		end

		if v23.kind == "Laser" then
			self:updateLaser(v23, self.matchView.time)
		end

		if v23.kind == "Mine" or v23.kind == "Trap" then
			local lightOn = bit32.band(v23.flags, Snapshot.StructureFlag.Armed) ~= 0
				and math.floor(p2 * (v23.blinkRate or 4)) % 2 == 0

			if lightOn ~= v23.lightOn then
				v23.lightOn = lightOn

				if v23.setLight then
					v23.setLight(lightOn)
				else
					local lightColors = v23.lightColors or { v.lightOn, v.lightOff }
					local light = v23.light
					local backgroundColor

					if lightOn then
						backgroundColor = lightColors[1]
					else
						backgroundColor = lightColors[2]
					end

					light.BackgroundColor3 = backgroundColor
				end
			end
		else
			self:updateOverclock(v23, p2)

			if v23.kind == "Tesla" then
				local orbOn = bit32.band(v23.flags, Firing) ~= 0

				if orbOn ~= v23.orbOn then
					v23.orbOn = orbOn

					if v23.setFiring then
						v23.setFiring(orbOn)
					else
						local orb = v23.orb
						local backgroundColor

						if orbOn then
							backgroundColor = v.orbOn
						else
							backgroundColor = v.orb
						end

						orb.BackgroundColor3 = backgroundColor
					end
				end
			elseif v23.kind == "Medic" then
				local lightOn = bit32.band(v23.flags, Firing) ~= 0
				local v24 = self:updateMedicRing(v23, p2)

				if lightOn ~= v23.lightOn then
					v23.lightOn = lightOn

					if v23.setFiring then
						v23.setFiring(lightOn)
					else
						local light = v23.light
						local backgroundColor

						if lightOn then
							backgroundColor = v.medLightOn
						else
							backgroundColor = v.medLight
						end

						light.BackgroundColor3 = backgroundColor
					end

					if not lightOn and v24 then
						if v23.ringFills then
							local ringFills = v23.ringFills

							if v23.ringAlpha ~= 0.8999999999999999 then
								v23.ringAlpha = 0.8999999999999999

								for _, ringFill in ringFills do
									PixelUi.paintRun(ringFill, nil, 0.8999999999999999)
								end
							end
						else
							v23.ring.BackgroundTransparency = 0.9
						end
					end
				end

				if lightOn and v24 then
					local backgroundTransparency = 0.8400000000000001 - math.sin(p2 * 6 + v23.id) * 0.05

					if v23.ringFills then
						setRingFill(v23, "ringAlpha", v23.ringFills, backgroundTransparency)
					else
						v23.ring.BackgroundTransparency = backgroundTransparency
					end
				end
			elseif v23.kind == "Vent" then
				local ventState = "idle"

				if bit32.band(v23.flags, Firing) == 0 then
					if v23.puffAt then
						local v24 = v23.puffAt + v23.puffEvery
						ventState = v24 - 0.3 <= p2 and p2 < v24 + 0.25 and "charge" or ventState
					end
				else
					ventState = "firing"
				end

				if ventState ~= v23.ventState then
					v23.ventState = ventState

					if ventState == "charge" and v23.setCharge then
						v23.setCharge()
					elseif v23.setFiring then
						v23.setFiring(ventState ~= "idle")
					else
						local light = v23.light
						local backgroundColor

						if ventState == "idle" then
							backgroundColor = v.ventLight
						else
							backgroundColor = v.ventLightOn
						end

						light.BackgroundColor3 = backgroundColor
					end

					if ventState == "charge" and v23.shown ~= false then
						self:ventMotes(v23)
					end
				end

				if v23.ventGlow and Glow.enabled() then
					local v24 = not v23.glowPuffAt and 0 or math.max(0, 1 - (p2 - v23.glowPuffAt) / 0.6)

					if ventState == "charge" then
						v24 = math.max(v24, 0.35)
					end

					local ventGlowStep = math.round(v24 * 20)

					if ventGlowStep ~= v23.ventGlowStep then
						v23.ventGlowStep = ventGlowStep
						local v25 = ventGlowStep / 20
						local v26 = v23.ventGlowSize * (v25 * 0.35 + 1)
						v23.ventGlow.ImageTransparency = Glow.KINDS.lantern.alpha - v25 * 0.3
						v23.ventGlow.Size = UDim2.fromOffset(v26, v26)

						if v23.ventGlass then
							v23.ventGlass.ImageTransparency = Glow.KINDS.lanternGlass.alpha - v25 * 0.35
						end
					end
				end
			elseif v23.kind == "Cryo" then
				if bit32.band(v23.flags, Firing) ~= 0 and p2 - (v23.hissAt or -1e999) >= 1.3 then
					v23.hissAt = p2
					Sounds.play("CryoHiss", self.matchView:volumeAt(v23.x, v23.y))

					if v23.shown and v23.def.mastery and v23.def.mastery.glacierPylon then
						self.matchView.effects:ring(v23.x, v23.y, v23.def.range * 0.6, color4)
					end
				end

				local v24 = math.sin(p2 * 2.4 + v23.id) * 2.5

				if v23.setBob then
					v23.setBob(v24, p2, bit32.band(v23.flags, Firing) ~= 0 and p2 - (v23.hissAt or -1e999) < 0.22)
				else
					v23.crystal.Position = UDim2.fromOffset(0, v24 + -30)
				end

				if (v23.snowAt or 0) <= p2 then
					v23.snowAt = p2 + 0.22 * (0.7 + math.random() * 0.6)
					local v25 = math.random() * 3.141592653589793 * 2
					local v26 = math.sqrt((math.random())) * v23.def.range * 0.9
					self.matchView.effects:snowDrift(v23.x + math.cos(v25) * v26, v23.y + math.sin(v25) * v26 - 24)
				end
			end

			local v24 = (v23.angle - v23.shownAngle + 3.141592653589793) % 6.283185307179586 - 3.141592653589793

			if v23.head and math.abs(v24) > 0.001 then
				v23.shownAngle += v24 * math.min(1, p * 16)
				v23.head.Rotation = math.deg(v23.shownAngle)
			end

			if v23.kind == "Turret" then
				if v23.recoilTimer > 0 then
					v23.recoilTimer -= p
					local v25 = math.max(0, v23.recoilTimer / 0.07) * 5
					v23.barrel.Position = UDim2.fromOffset(-v25, 0)
				end
			elseif v23.kind == "Flame" then
				local pilotOn = bit32.band(v23.flags, Firing) ~= 0

				if pilotOn ~= v23.pilotOn then
					v23.pilotOn = pilotOn
					v23.pilot.BackgroundTransparency = pilotOn and 0 or 0.45
				end

				if has then
					if pilotOn or v23.jet.visible then
						local volumeAt = self.matchView:volumeAt(v23.x, v23.y)

						if turretLoopVolume < volumeAt then
							turretLoopVolume = volumeAt
						end
					end
				elseif pilotOn and p2 - (v23.flameSoundAt or -1e999) >= 1 then
					v23.flameSoundAt = p2
					Sounds.play("FlameJet", self.matchView:volumeAt(v23.x, v23.y))
				end

				local v25 = pilotOn and self:fxKeep(v23)

				if v25 or v23.jet.visible then
					local jetDegrees = v23.jetDegrees or math.deg(v23.shownAngle)
					local v26

					if v22 > 0 and (not v20 or self:jetDistance(v23) <= v20) then
						v22 -= 1
						v26 = v18
					else
						v26 = 0
					end

					self:updateJet(v23, v25, jetDegrees, v23.offsetX, v23.offsetY, p2, p, v26, v21)
				end
			end
		end
	end

	if has then
		if turretLoopVolume > 0.05 then
			if not self.turretLoopOn then
				self.turretLoopOn = true
				Sounds.play("FlameIgnite", turretLoopVolume * 0.5)
			end

			self.turretLoopVolume = turretLoopVolume
			Sounds.loop("turret", "FlameLoop", turretLoopVolume * 0.5)
		elseif self.turretLoopOn then
			self.turretLoopOn = false
			Sounds.stopLoop("turret", 0.15)
			Sounds.play("FlameOut", (self.turretLoopVolume or 0) * 0.5)
		end
	end

	local time = self.matchView.time

	if self.laserLoud > 0.02 then
		self.laserLoopUntil = time + 0.3
		self.laserLoopOn = true
		Sounds.loop("mechLaser", "MechLaserLoop", self.laserLoud)
	elseif self.laserLoopOn and (self.laserLoopUntil or 0) <= time then
		self.laserLoopOn = false
		Sounds.stopLoop("mechLaser", 0.2)
	end

	if next(self.dropping) then
		self:updateDrops(p)
	end

	if next(self.beaming) then
		self:updateMedBeams(p2)
	end

	self:updateBunkers(p)
end

return StructureViews