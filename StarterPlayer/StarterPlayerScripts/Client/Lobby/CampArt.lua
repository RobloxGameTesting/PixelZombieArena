local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)

local Create = require(script.Parent.Parent.UI.Create)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Flames = require(script.Parent.Parent.Flames)
local Fx = require(script.Parent.Parent.Fx)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local Kit = require(script.Parent.Parent.UI.Kit)
local Nature = require(script.Parent.Parent.Nature)
local Shapes = require(script.Parent.Parent.Shapes)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Style = require(script.Parent.Parent.UI.Style)

local box = Shapes.box
local circle = Shapes.circle

local function rgb(p: number, p2: number, p3: number) -- 115 equivalent calls inferred from this helper
	return Color3.fromRGB(p, p2, p3)
end

local outline = Shapes.OUTLINE
local line = Shapes.LINE

local v = {
	litGlow = rgb(255, 210, 132), -- inferred equivalent call
	sandbag = rgb(176, 156, 114), -- inferred equivalent call
	sandbagLight = rgb(198, 180, 140), -- inferred equivalent call
	sandbagDark = rgb(146, 128, 92), -- inferred equivalent call
	grass = rgb(98, 134, 68), -- inferred equivalent call
	grassDark = rgb(76, 108, 52), -- inferred equivalent call
	grassLight = rgb(124, 160, 82), -- inferred equivalent call
	flowers = { rgb(240, 122, 150), rgb(250, 214, 92), rgb(244, 240, 228), rgb(172, 132, 230) }, -- inferred equivalent call
	asphalt = rgb(88, 90, 94), -- inferred equivalent call
	asphaltPatch = rgb(78, 80, 84), -- inferred equivalent call
	asphaltCrack = rgb(68, 70, 74), -- inferred equivalent call
	stoneFloor = rgb(168, 166, 160), -- inferred equivalent call
	stoneTiles = { rgb(176, 174, 168), rgb(160, 158, 152), rgb(172, 168, 158) }, -- inferred equivalent call
	stoneJoint = rgb(136, 134, 128), -- inferred equivalent call
	curb = rgb(188, 186, 178), -- inferred equivalent call
	lampLight = rgb(255, 238, 184), -- inferred equivalent call
	dirt = rgb(184, 158, 116), -- inferred equivalent call
	dirtDark = rgb(150, 124, 88), -- inferred equivalent call
	railPost = rgb(118, 86, 54), -- inferred equivalent call
	carpet = rgb(172, 44, 50), -- inferred equivalent call
	carpetDark = rgb(132, 30, 38), -- inferred equivalent call
	carpetTrim = rgb(236, 190, 78) -- inferred equivalent call
}

local vector2 = Vector2.new(440, 324)

local v2 = {
	Armory = {
		cell = Vector2.new(0, 0),
		sign = {
			text = "GUNS",
			icon = "pistol",
			plate = rgb(48, 58, 40), -- inferred equivalent call
			trim = rgb(214, 182, 84), -- inferred equivalent call
			color = rgb(244, 214, 112) -- inferred equivalent call
		},
		spills = {
			{ 0, 90 }
		}
	},
	Workshop = {
		cell = Vector2.new(448, 0),
		sign = {
			text = "UPGRADES",
			icon = "upgrade",
			plate = rgb(40, 52, 70), -- inferred equivalent call
			trim = rgb(232, 196, 70), -- inferred equivalent call
			color = rgb(255, 255, 255) -- inferred equivalent call
		},
		spills = {
			{ -4, 150 },
			{ 77, 50 }
		}
	},
	ClassHall = {
		cell = Vector2.new(0, 332),
		sign = {
			text = "CLASSES",
			icon = "crown",
			plate = rgb(198, 154, 66), -- inferred equivalent call
			trim = rgb(112, 78, 34), -- inferred equivalent call
			color = rgb(58, 40, 22) -- inferred equivalent call
		},
		spills = {
			{ 0, 80 }
		}
	},
	Tailor = {
		cell = Vector2.new(448, 332),
		sign = {
			text = "OUTFITS",
			icon = "wardrobe",
			plate = rgb(96, 62, 102), -- inferred equivalent call
			trim = rgb(236, 220, 190), -- inferred equivalent call
			color = rgb(250, 238, 214) -- inferred equivalent call
		},
		spills = {
			{ -42, 100 },
			{ 49, 60 }
		}
	}
}

local function spriteSize(data) -- 6 equivalent calls inferred from this helper
	if data.height then
		return data.height * data.w / data.h, data.height
	end

	return data.width, data.width * data.h / data.w
end

local CampArt = {}
CampArt.GROUND = {}
CampArt.PROPS = {}
CampArt.DECOR = {}

local function obox(p, p2: number, p3: number, p4: number, p5: number, color: Color3, p6: number) -- 40 equivalent calls inferred from this helper
	return box(p, p2, p3, p4, p5, color, { z = p6, stroke = outline, strokeThickness = line })
end

local function object(p, x: number, p2: number) -- 20 equivalent calls inferred from this helper
	return Shapes.group(p.layers.Players, x, p2, Shapes.depth(p2))
end

local function underObject(p, x: number, p2: number) -- 1 equivalent call inferred from this helper
	return Shapes.group(p.layers.Structures, x, p2, 4)
end

local function groundShadow(p, x: number, y: number, w: number, h: number, p2: number) -- 6 equivalent calls inferred from this helper
	Fx.shadow(p.layers.Structures, x, y, w, h, {
		dx = p2 * 3 + 2,
		dy = p2 * 2 + 1,
		alpha = 0.3,
		z = 1
	})
end

local function campSprite(parent, data, p: number, p2: number, zIndex: number, flag: boolean?)
	local v3

	if flag then
		v3 = 1 - data.base[1]
	else
		v3 = data.base[1]
	end

	local v4 = {
		AnchorPoint = Vector2.new(v3, data.base[2]),
		Size = UDim2.fromOffset(p, p2),
		BackgroundTransparency = 1,
		Image = "rbxassetid://139715213892700",
		ImageRectOffset = 0,
		ImageRectSize = 0,
		ZIndex = 0,
		Parent = 0
	}
	local v5

	if flag then
		v5 = data.x + data.w
	else
		v5 = data.x
	end

	v4.ImageRectOffset = Vector2.new(v5, data.y)
	local v6

	if flag then
		v6 = -data.w
	else
		v6 = data.w
	end

	v4.ImageRectSize = Vector2.new(v6, data.h)
	v4.ZIndex = zIndex
	v4.Parent = parent
	return Create("ImageLabel", v4)
end

local function text(parent, p: number, p2: number, p3: number, p4: number, text2: string, textSize: number, color: Color3)
	Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(p3, p4),
		FontFace = Style.font.display,
		Text = text2,
		TextSize = textSize,
		TextColor3 = color,
		ZIndex = 12,
		Parent = parent
	})
end

function CampArt.GROUND.Asphalt(p, data)
	local decals = p.layers.Decals
	local random = Random.new(611)
	Shapes.rect(decals, data.x, data.y, data.w, data.h, v.asphalt, { z = 5 })
	local v3 = data.x - data.w / 2
	local v4 = data.y - data.h / 2

	for _ = 1, 10 do
		Shapes.rect(
			decals,
			v3 + random:NextNumber(60, data.w - 60),
			v4 + random:NextNumber(40, data.h - 40),
			random:NextInteger(40, 120),
			random:NextInteger(24, 60),
			v.asphaltPatch,
			{ z = 6, transparency = 0.35 }
		)
	end

	for _ = 1, 8 do
		local v5 = v3 + random:NextNumber(40, data.w - 40)
		local v6 = v4 + random:NextNumber(30, data.h - 30)
		local integer = random:NextInteger(24, 60)

		if random:NextNumber() < 0.5 then
			Shapes.rect(decals, v5, v6, integer, 2, v.asphaltCrack, { z = 7 })
		else
			Shapes.rect(decals, v5, v6, 2, integer, v.asphaltCrack, { z = 7 })
		end
	end
end

function CampArt.GROUND.Stone(p, data)
	local decals = p.layers.Decals
	local random = Random.new((math.floor(data.x * 7 + data.y * 13)))
	local v3 = data.x - data.w / 2
	local v4 = data.y - data.h / 2
	Shapes.rect(decals, data.x, data.y, data.w, data.h, v.stoneFloor, { z = 1 })
	local v5 = math.floor(data.w / 40)
	local v6 = math.floor(data.h / 40)

	for _ = 1, math.floor(v5 * v6 / 6) do
		local integer = random:NextInteger(0, v5 - 1)
		local integer2 = random:NextInteger(0, v6 - 1)
		Shapes.rect(
			decals,
			v3 + (integer + 0.5) * 40,
			v4 + (integer2 + 0.5) * 40,
			38,
			38,
			v.stoneTiles[random:NextInteger(1, #v.stoneTiles)],
			{ z = 2 }
		)
	end

	for i = 1, v5 - 1 do
		Shapes.rect(decals, v3 + i * 40, data.y, 1.5, data.h, v.stoneJoint, {
			z = 3,
			transparency = 0.45
		})
	end

	for i = 1, v6 - 1 do
		Shapes.rect(decals, data.x, v4 + i * 40, data.w, 1.5, v.stoneJoint, {
			z = 3,
			transparency = 0.45
		})
	end

	Shapes.rect(decals, data.x, data.y, data.w, data.h, v.curb, {
		z = 4,
		transparency = 1,
		stroke = v.curb,
		strokeThickness = 4
	})
end

function CampArt.GROUND.Dirt(p, data)
	local decals = p.layers.Decals
	local random = Random.new((math.floor(data.x * 7 + data.y * 3)))
	Shapes.rect(decals, data.x, data.y, data.w, data.h, v.dirt, {
		z = 1,
		stroke = v.dirtDark,
		strokeThickness = 4
	})
	local v3 = data.x - data.w / 2
	local v4 = data.y - data.h / 2

	for _ = 1, math.floor(data.w * data.h / 9000) do
		circle(
			decals,
			v3 + random:NextNumber(30, data.w - 30),
			v4 + random:NextNumber(20, data.h - 20),
			random:NextNumber(24, 48),
			random:NextNumber(12, 22),
			v.dirtDark,
			{ z = 2, transparency = 0.75 }
		)
	end

	for _ = 1, math.floor(data.w * data.h / 4500) do
		local v5 = v3 + random:NextNumber(10, data.w - 10)
		local v6 = v4 + random:NextNumber(10, data.h - 10)
		Shapes.rect(decals, v5, v6, random:NextInteger(3, 5), 3, v.dirtDark, {
			z = 2,
			transparency = 0.35
		})
	end
end

function CampArt.GROUND.Carpet(p, data)
	local decals = p.layers.Decals
	Shapes.rect(decals, data.x, data.y, data.w, data.h, v.carpet, {
		z = 12,
		stroke = outline,
		strokeThickness = line
	})

	for _, v3 in { -1, 1 } do
		Shapes.rect(decals, data.x + v3 * (data.w / 2 - 10), data.y, 4, data.h - 8, v.carpetTrim, {
			z = 13
		})
	end

	local v3 = data.y - data.h / 2

	for i = v3 + 24, v3 + data.h - 12, 36 do
		Shapes.rect(decals, data.x, i, data.w - 32, 2, v.carpetDark, { z = 13, transparency = 0.35 })
	end
end

function CampArt.GROUND.Grass(p, data)
	local decals = p.layers.Decals
	local random = Random.new((math.floor(data.x * 3 + data.y * 5)))
	Shapes.rect(decals, data.x, data.y, data.w, data.h, v.grass, {
		z = 8,
		corner = 8,
		stroke = v.grassDark,
		strokeThickness = 4
	})

	local v3 = data.x - data.w / 2
	local v4 = data.y - data.h / 2

	for _ = 1, math.max(3, (math.floor(data.w * data.h / 5000))) do
		local v5 = v3 + random:NextNumber(14, data.w - 14)
		local v6 = v4 + random:NextNumber(14, data.h - 14)

		for i = -1, 1 do
			Shapes.rect(decals, v5 + i * 4, v6 - 3, 3, random:NextInteger(6, 10), v.grassLight, {
				z = 10
			})
		end
	end

	for _ = 1, math.floor(data.w * data.h / 9000) do
		circle(
			decals,
			v3 + random:NextNumber(12, data.w - 12),
			v4 + random:NextNumber(12, data.h - 12),
			5,
			5,
			v.flowers[random:NextInteger(1, #v.flowers)],
			{ z = 10 }
		)
	end
end

local function sign(parent, p, data)
	local sign2 = p.sign
	local v3 = #sign2.text * 12 + 48
	local v4, v5

	if data then
		v3 = math.max(v3, data.width)
		v4 = data.top
		v5 = data.height
	else
		v4 = -122
		v5 = 30
	end

	obox(parent, -v3 / 2 - 2, v4 - 2, v3 / 2 + 2, v4 + v5 + 2, sign2.trim, 10) -- inferred equivalent call
	box(parent, -v3 / 2, v4, v3 / 2, v4 + v5, sign2.plate, { z = 11 })
	Kit.icon(sign2.icon, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(-v3 / 2 + 6, v4 + v5 / 2),
		Size = UDim2.fromOffset(24, 24),
		ZIndex = 12,
		Parent = parent
	})

	text(parent, 14, v4 + v5 / 2, v3 - 36, v5, sign2.text, 16, sign2.color)
end

local function noGlow(p) -- 1 equivalent call inferred from this helper
	p.Image = ""
	return p
end

local function spill(p, data, p2: number, p3: number) -- 1 equivalent call inferred from this helper
	Fx.glow(p.layers.Aura, data.x + p2, data.y + data.h / 2 + 10, p3, 46, v.litGlow, 0.16, 2)
end

local function shop(p, data, p2)
	local pixel = p.pixel

	if pixel then
		local formatted = `camp_{data.kind}`
		local v3 = data.y + data.h / 2
		local object2 = pixel:object(p.layers.Players, data.x, v3, Shapes.depth(v3))
		pixel:sprite(object2, formatted, 1)
		local rect, top, v4, v5 = pixel:rect(formatted, pixel:get(formatted).points.sign)
		sign(object2, p2, {
			top = top,
			height = v5 - top,
			width = v4 - rect
		})
	else
		local x = data.x
		local y = data.y
		local w = data.w
		local h = data.h
		groundShadow(p, x, y + h * 0.15, w, h * 0.7, 2.4) -- inferred equivalent call
		local parent = object(p, x, y + h / 2) -- inferred equivalent call
		Create("ImageLabel", {
			Name = "Building",
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(w, w * vector2.Y / vector2.X),
			BackgroundTransparency = 1,
			Image = "rbxassetid://86342760918723",
			ImageRectOffset = p2.cell,
			ImageRectSize = vector2,
			ZIndex = 1,
			Parent = parent
		})

		sign(parent, p2)

		for _, spill2 in p2.spills do
			spill(p, data, spill2[1], spill2[2]) -- inferred equivalent call
		end
	end
end

local v3 = {
	Tree = {
		x = 0,
		y = 0,
		w = 275,
		h = 340,
		base = { 0.516, 0.95 },
		canopy = { 0.021, 0.706 },
		height = 165
	},
	Tower = {
		x = 283,
		y = 0,
		w = 237,
		h = 400,
		base = { 0.5, 1 },
		height = 200
	},
	Lamp = {
		x = 528,
		y = 0,
		w = 97,
		h = 220,
		base = { 0.211, 1 },
		bulb = { 0.772, 0.198 },
		height = 92
	},
	Table = {
		x = 633,
		y = 0,
		w = 88,
		h = 280,
		base = { 0.5, 1 }
	},
	Bench = {
		x = 729,
		y = 0,
		w = 66,
		h = 280,
		base = { 0.5, 1 }
	},
	Campfire = {
		x = 803,
		y = 0,
		w = 213,
		h = 180,
		base = { 0.5, 0.47 },
		width = 72
	},
	AmmoCrate = {
		x = 0,
		y = 408,
		w = 121,
		h = 90,
		base = { 0.5, 1 },
		width = 38
	},
	ToolChest = {
		x = 129,
		y = 408,
		w = 106,
		h = 110,
		base = { 0.5, 1 },
		width = 36
	},
	Dummy = {
		x = 243,
		y = 408,
		w = 125,
		h = 220,
		base = { 0.49, 0.99 },
		height = 80
	},
	BarrelRed = {
		x = 376,
		y = 408,
		w = 79,
		h = 140,
		base = { 0.5, 0.97 },
		width = 28
	},
	BarrelBlue = {
		x = 463,
		y = 408,
		w = 79,
		h = 140,
		base = { 0.5, 0.97 },
		width = 28
	},
	Planter = {
		x = 550,
		y = 408,
		w = 186,
		h = 100,
		base = { 0.5, 1 },
		width = 72
	},
	Crates = {
		x = 744,
		y = 408,
		w = 157,
		h = 144,
		base = { 0.5, 1 },
		width = 44
	}
}

for k, v4 in v2 do
	CampArt.PROPS[k] = function(p, p2)
		shop(p, p2, v4)
	end
end

local v4 = {
	ClassHall = v2.ClassHall.sign,
	GunContainer = v2.Armory.sign,
	Workbench = v2.Workshop.sign,
	TailorTent = v2.Tailor.sign,
	QuestBoard = {
		text = "QUESTS",
		icon = "missions",
		plate = rgb(70, 48, 30), -- inferred equivalent call
		trim = rgb(214, 182, 84), -- inferred equivalent call
		color = rgb(250, 238, 214) -- inferred equivalent call
	},
	RaidBoard = {
		text = "SHOP",
		icon = "trophy",
		plate = rgb(36, 52, 92), -- inferred equivalent call
		trim = rgb(255, 196, 64), -- inferred equivalent call
		color = rgb(240, 248, 255) -- inferred equivalent call
	},
	ClanHall = {
		text = "CLAN",
		icon = "shield",
		plate = rgb(36, 52, 92), -- inferred equivalent call
		trim = rgb(150, 196, 255), -- inferred equivalent call
		color = rgb(240, 248, 255), -- inferred equivalent call
		band = {
			text = "COMING SOON",
			rect = { 12, 59, 55, 68 }
		}
	},
	PetDen = {
		text = "PETS",
		icon = "emoteLove",
		plate = rgb(92, 58, 40), -- inferred equivalent call
		trim = rgb(255, 196, 120), -- inferred equivalent call
		color = rgb(255, 240, 222) -- inferred equivalent call
	}
}

local v5 = {
	ClassHall = {
		wall = rgb(150, 112, 86), -- inferred equivalent call
		roof = rgb(62, 92, 146), -- inferred equivalent call
		door = rgb(86, 58, 40), -- inferred equivalent call
		roofShare = 0.42
	},
	GunContainer = {
		wall = rgb(92, 108, 70), -- inferred equivalent call
		roof = rgb(70, 82, 54), -- inferred equivalent call
		door = rgb(48, 52, 46), -- inferred equivalent call
		roofShare = 0.2
	},
	Workbench = { wall = rgb(132, 96, 62), roof = rgb(98, 70, 46), roofShare = 0.35, signY = -32 }, -- inferred equivalent call
	TailorTent = {
		wall = rgb(236, 220, 190), -- inferred equivalent call
		roof = rgb(124, 82, 140), -- inferred equivalent call
		door = rgb(96, 62, 102), -- inferred equivalent call
		roofShare = 0.4,
		signY = 8
	},
	QuestBoard = { wall = rgb(150, 112, 70), roof = rgb(108, 78, 48), roofShare = 0.18 }, -- inferred equivalent call
	PetDen = {
		wall = rgb(176, 128, 86), -- inferred equivalent call
		roof = rgb(214, 98, 82), -- inferred equivalent call
		door = rgb(96, 62, 40), -- inferred equivalent call
		roofShare = 0.38
	},
	RaidBoard = { wall = rgb(74, 96, 134), roof = rgb(36, 52, 92), roofShare = 0.25, signY = -34 }, -- inferred equivalent call
	ClanHall = {
		wall = rgb(118, 124, 136), -- inferred equivalent call
		roof = rgb(58, 92, 158), -- inferred equivalent call
		door = rgb(70, 74, 86), -- inferred equivalent call
		roofShare = 0.3
	}
}
local textColor = rgb(255, 32, 32) -- inferred equivalent call

local function fitsSprite(pixel, sprite: string, data): boolean -- 1 equivalent call inferred from this helper
	local v6 = pixel:get(sprite)
	return v6 ~= nil and math.abs((v6.frames[1][3] - 2) * pixel.unit - data.w) <= 12
end

local font = Font.fromEnum(Enum.Font.Arcade)
local textColor2 = rgb(255, 236, 150) -- inferred equivalent call
local color2 = rgb(40, 28, 22) -- inferred equivalent call
local flag = false
local v6 = {}
local function refitWhenFontLoads(label) -- 2 equivalent calls inferred from this helper
	if flag then
		return
	end

	table.insert(v6, label)

	if #v6 > 1 then
		return
	end

	task.spawn(function()
		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Text = "A"
		getTextBoundsParams.Font = font
		getTextBoundsParams.Size = 20
		pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)
		flag = true
		task.wait()

		for _, v7 in v6 do
			while v7.Parent and not v7.TextFits and v7.TextSize > 10 do
				v7.TextSize -= 1
			end
		end

		table.clear(v6)
	end)
end
local function signText(parent, text2: string, p: number, p2: number, p3: number, p4: number)
	local v7 = p4 - p2
	local textSize2 = (math.floor)(v7 * 1.05)
	local midpoint = (p + p3) / 2
	local midpoint2 = (p2 + p4) / 2
	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(p3 - p - 10, (math.max(v7, textSize2 + 2))),
		FontFace = font,
		Text = text2,
		TextSize = textSize2,
		TextColor3 = textColor2,
		Outline = 2,
		Fit = 10,
		ZIndex = 12,
		Parent = parent
	})

	local uiStroke = label:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Color = color2
		uiStroke.Transparency = 0
	end

	local function place() -- 1 equivalent call inferred from this helper
		local textSize = label.TextSize
		label.Position = UDim2.fromOffset(midpoint + textSize * 0.05, midpoint2 + textSize * -0.095)
	end

	place() -- inferred equivalent call
	label:GetPropertyChangedSignal("TextSize"):Connect(place)
	refitWhenFontLoads(label) -- inferred equivalent call
end

local v7 = rgb(255, 200, 40) -- inferred equivalent call
local textColor3 = rgb(28, 24, 34) -- inferred equivalent call

local function bandText(parent, text2: string, p: number, p2: number, p3: number, p4: number, p5: number)
	box(parent, p, p2, p3, p4, textColor3, { z = 13 })
	box(parent, p + p5, p2 + p5, p3 - p5, p4 - p5, v7, { z = 14 })
	local v8 = p4 - p2 - p5 * 2
	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(p3 - p - p5 * 4, (math.max(v8, (math.floor)(v8 * 1.05) + 2))),
		FontFace = font,
		Text = text2,
		TextSize = (math.floor)(v8 * 1.05),
		TextColor3 = textColor3,
		Fit = 6,
		ZIndex = 15,
		Parent = parent
	})

	local midpoint = (p + p3) / 2
	local midpoint2 = (p2 + p4) / 2
	local function place() -- 1 equivalent call inferred from this helper
		local textSize = label.TextSize
		label.Position = UDim2.fromOffset(midpoint + textSize * 0.05, midpoint2 + textSize * -0.095)
	end

	place() -- inferred equivalent call
	label:GetPropertyChangedSignal("TextSize"):Connect(place)
	refitWhenFontLoads(label) -- inferred equivalent call
end

local function placeholder(parent, data)
	local v8 = v5[data.kind]
	local w = data.w
	local h = data.h
	local v9 = h * v8.roofShare
	obox(parent, -w / 2, -h, w / 2, 0, v8.wall, 1) -- inferred equivalent call
	obox(parent, -w / 2, -h, w / 2, -h + v9, v8.roof, 2) -- inferred equivalent call

	if v8.door then
		local v10 = math.min(44, w * 0.24)
		local v11 = math.min(58, h * 0.4)
		obox(parent, -v10 / 2, -v11, v10 / 2, 0, v8.door, 3) -- inferred equivalent call
	end

	local top = -h + (v8.signY or v9 + 4)
	sign(parent, { sign = v4[data.kind] }, { top = top, height = 26, width = 0 })
	local band = v4[data.kind].band

	if band then
		bandText(parent, band.text, -50, -42, 50, -22, 2)
	end
end

local function a7Shop(p, data)
	local pixel = p.pixel
	local v8 = data.y + data.h / 2
	local v9

	if pixel then
		v9 = pixel:object(p.layers.Players, data.x, v8, Shapes.depth(v8))
	else
		v9 = object(p, data.x, v8) -- inferred equivalent call
	end

	local sprite = data.sprite or `camp_{data.kind}`

	if pixel and fitsSprite(pixel, sprite, data) then -- inferred equivalent call
		local v10 = pixel:get(sprite)
		pixel:sprite(v9, sprite, 1)
		local points = v10.points or {}

		if points.sign then
			local rect, v11, v12, v13 = pixel:rect(sprite, points.sign)
			signText(v9, v4[data.kind].text, rect, v11, v12, v13)
		end

		local band = v4[data.kind].band

		if band then
			local rect, v11, v12, v13 = pixel:rect(sprite, band.rect)
			bandText(v9, band.text, rect, v11, v12, v13, pixel.unit)
		end

		local _, v11 = pixel:at(sprite, 0, 0)
		local v12

		if points.mark then
			local v13
			v13, v12 = pixel:at(sprite, points.mark[1], points.mark[2])
		else
			v12 = v11 - 8
		end

		return v9, v12
	end

	placeholder(v9, data)
	return v9, -data.h - 8
end

local function hallSteps(p, data)
	local x = data.x
	local v8 = data.y + data.h / 2
	local pixel = p.pixel

	if pixel and pixel:get("camp_HallSteps") then
		pixel:place(p.layers.Decals, "camp_HallSteps", x, v8, 30)
		return
	end

	local decals = p.layers.Decals
	local v9 = { z = 30, stroke = outline, strokeThickness = line }
	Shapes.rect(decals, x, v8 + 15.5, 106, 31, v.stoneFloor, v9)

	for i = 1, 2 do
		Shapes.rect(decals, x, v8 + i * 31 / 3, 102, 2, v.stoneJoint, { z = 31 })
	end

	for _, v10 in { -1, 1 } do
		Shapes.rect(decals, x + v10 * 62, v8 + 15.5 - 2, 18, 27, v.stoneJoint, v9)
	end
end

for k in v5 do
	CampArt.PROPS[k] = function(p, p2)
		local parent, v8 = a7Shop(p, p2)

		if k == "ClassHall" then
			hallSteps(p, p2)
		end

		if k == "QuestBoard" then
			p.questMark = Kit.label({
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromOffset(0, v8),
				Size = UDim2.fromOffset(36, 48),
				FontFace = Style.font.display,
				TextSize = 46,
				TextColor3 = textColor,
				Text = "!",
				Outline = 4,
				ZIndex = 20,
				Visible = false,
				Parent = parent
			})
		end
	end
end

function CampArt:animateFire(p: number)
	if self.pixel then
		self.pixel:animateFire(self, p)
		return
	end

	for _, tongue in self.tongues do
		Flames.animate(tongue, p, 2.2 * self.scale)
	end

	self.glow.ImageTransparency = 1 - (math.sin(p * 3.1 + self.tongues[1].phase) * 0.12 + 1) * 0.2
end

function CampArt.PROPS.Campfire(object2, data)
	local pixel = object2.pixel

	if pixel then
		local v8 = data.y + data.h / 2
		local object3 = pixel:object(object2.layers.Players, data.x, data.y, Shapes.depth(v8))
		pixel:sprite(object3, "camp_Campfire", 1)
		local flame = pixel:fire(object3, "camp_Campfire")

		Glow.attach(flame.slot.label.Parent, "campFire", 46, Flames.COLORS.glow, flame.ox, flame.oy - 8)

		object2:addFire({
			x = data.x,
			y = data.y,
			scale = 0.9,
			pixel = pixel,
			flame = flame,
			glow = noGlow(Fx.glow(object2.layers.Aura, data.x, data.y + 4, 380, 300, Flames.COLORS.glow, 0.2, 1)) -- inferred equivalent call
		})
	else
		local x = data.x
		local y = data.y
		local v8 = object(object2, x, y + data.h / 2) -- inferred equivalent call
		local v9 = -data.h / 2
		local campfire = v3.Campfire
		local v10, v11 = spriteSize(campfire) -- inferred equivalent call
		local campSprite_2 = campSprite(v8, campfire, v10, v11, 1)
		campSprite_2.Position = UDim2.fromOffset(0, v9)
		local tongues = {}

		for _, v12 in {
			{
				0,
				v9 - 2,
				26,
				44
			},
			{
				-10,
				v9 + 1,
				18,
				28
			},
			{
				10,
				v9 + 2,
				18,
				30
			}
		} do
			table.insert(tongues, Flames.tongue(v8, v12[1], v12[2], v12[3], v12[4], 8))
		end

		object2:addFire({
			x = x,
			y = y,
			scale = 0.9,
			tongues = tongues,
			glow = Fx.glow(object2.layers.Aura, x, y + 4, 380, 300, Flames.COLORS.glow, 0.2, 1)
		})
	end
end

function CampArt.PROPS.Bench(p, data)
	if p.pixel then
		local pixel = p.pixel
		local layer

		if data.under then
			layer = p.layers.Structures
		end

		pixel:standing(data, "camp_Bench", {
			dy = 4,
			layer = layer,
			z = data.under and 4 or nil
		})
	else
		local w = data.w
		local h = data.h
		groundShadow(p, data.x, data.y, w, h, 0.6) -- inferred equivalent call
		local v8

		if data.under then
			v8 = underObject(p, data.x, data.y + h / 2) -- inferred equivalent call
		else
			v8 = object(p, data.x, data.y + h / 2) -- inferred equivalent call
		end

		local campSprite_2 = campSprite(v8, v3.Bench, w, h + 9, 1)
		campSprite_2.Position = UDim2.fromOffset(0, 4)
	end
end

function CampArt.PROPS.Table(p, data)
	if p.pixel then
		p.pixel:standing(data, "camp_Table", { dy = 2 })
		return
	end

	local w = data.w
	local h = data.h
	groundShadow(p, data.x, data.y, w, h, 0.8) -- inferred equivalent call
	local campSprite_2 = campSprite(object(p, data.x, data.y + h / 2), v3.Table, w, h + 12, 1) -- inferred equivalent call
	campSprite_2.Position = UDim2.fromOffset(0, 2)
end

function CampArt.PROPS.Tower(p, data)
	if p.pixel then
		p.pixel:standing(data, "camp_Tower")
		return
	end

	local tower = v3.Tower
	local x = data.x
	local y = data.y
	local w = data.w
	local h = data.h
	groundShadow(p, x, y, w, h, 2) -- inferred equivalent call
	campSprite(object(p, x, y + h / 2), tower, tower.height * tower.w / tower.h, tower.height, 1) -- inferred equivalent call
end

function CampArt.PROPS.Crates(p, data)
	if p.pixel then
		p.pixel:standing(data, "camp_Crates")
		return
	end

	local crates = v3.Crates
	local v8, v9 = spriteSize(crates) -- inferred equivalent call
	campSprite(object(p, data.x, data.y + data.h / 2), crates, v8, v9, 1) -- inferred equivalent call
end

local v8 = rgb(62, 92, 146) -- inferred equivalent call

function CampArt.PROPS.ClassHallFlag(p, data)
	local pixel = p.pixel

	if pixel and pixel:get("camp_HallFlag") then
		pixel:standing(data, "camp_HallFlag", { flipped = data.mirror })
		return
	end

	local v9 = object(p, data.x, data.y + data.h / 2) -- inferred equivalent call
	obox(v9, -3, -116, 3, 0, v.railPost, 1) -- inferred equivalent call
	local v10 = data.mirror and -1 or 1
	obox(v9, v10 > 0 and 3 or -27, -110, v10 > 0 and 27 or -3, -54, v8, 2) -- inferred equivalent call
end

local v9 = rgb(98, 104, 110) -- inferred equivalent call
local v10 = rgb(60, 64, 70) -- inferred equivalent call

function CampArt.PROPS.ClassHallTurret(p, data)
	local pixel = p.pixel
	local v11 = data.y + data.h / 2

	if pixel and pixel:get("camp_HallTurret") then
		pixel:standing(data, "camp_HallTurret", { flipped = data.mirror })
		return
	end

	local structTurretHead = pixel and pixel:get("struct_Turret_head")

	if structTurretHead and pixel:get("struct_Turret_base") then
		local object2 = pixel:object(p.layers.Players, data.x, v11, Shapes.depth(v11))
		pixel:sprite(object2, "struct_Turret_base", 1)
		local directions = structTurretHead.directions or #structTurretHead.frames
		local sprite = pixel:sprite(object2, "struct_Turret_head", 2, false, 0, -10)
		local v12 = math.round(0.375 * directions) % directions + 1
		pixel.sprites:apply(sprite, structTurretHead, v12, false, 1, 0, -10)
	else
		local v12 = object(p, data.x, v11) -- inferred equivalent call
		obox(v12, -14, -12, 14, 0, v10, 1) -- inferred equivalent call
		obox(v12, -22, -26, -6, -20, v10, 2) -- inferred equivalent call
		circle(v12, 0, -24, 22, 18, v9, { z = 3, stroke = outline, strokeThickness = line })
	end
end

local v11 = rgb(70, 48, 30) -- inferred equivalent call

function CampArt.DECOR.RangeSign(p, p2)
	local pixel = p.pixel
	local v12

	if pixel then
		v12 = pixel:object(p.layers.Players, p2.x, p2.y, Shapes.depth(p2.y))
	else
		v12 = object(p, p2.x, p2.y) -- inferred equivalent call
	end

	local campRangeSign = pixel and pixel:get("camp_RangeSign")
	local sign2 = campRangeSign and campRangeSign.points and campRangeSign.points.sign

	if sign2 then
		local frame = campRangeSign.frames[1]
		local v13 = sign2[4] + 3
		local v14 = {
			sheet = campRangeSign.sheet,
			frames = {
				{ frame[1], frame[2], frame[3], v13 }
			},
			anchor = { campRangeSign.anchor[1], v13 - 1 }
		}

		local slot = Sprites.slot(pixel.sprites:holder(v12, 1), 1)
		pixel.sprites:apply(slot, v14, 1, false, 1, 0, 0)
		local unit = pixel.unit
		local v15 = math.round(v14.anchor[1])
		local v16 = math.round(v14.anchor[2])
		signText(
			v12,
			"SHOOTING RANGE",
			(sign2[1] - v15) * unit,
			(sign2[2] - v16) * unit,
			(sign2[3] + 1 - v15) * unit,
			(sign2[4] + 1 - v16) * unit
		)
	else
		obox(v12, -120, -31, 120, 0, v11, 2) -- inferred equivalent call
		signText(v12, "SHOOTING RANGE", -110, -26, 110, -5)
	end
end

local v12 = rgb(92, 104, 72) -- inferred equivalent call
local v13 = rgb(52, 58, 46) -- inferred equivalent call
local v14 = rgb(150, 206, 226) -- inferred equivalent call
local v15 = rgb(36, 38, 44) -- inferred equivalent call

function CampArt.heli(p, p2: number, p3: number)
	obox(p, p2 * 0.08, -p3 * 0.68, p2 * 0.44, -p3 * 0.5, v13, 1) -- inferred equivalent call
	obox(p, p2 * 0.38, -p3 * 0.9, p2 * 0.47, -p3 * 0.5, v13, 1) -- inferred equivalent call
	obox(p, -p2 * 0.46, -p3 * 0.8, p2 * 0.16, -p3 * 0.18, v12, 2) -- inferred equivalent call
	obox(p, -p2 * 0.44, -p3 * 0.72, -p2 * 0.3, -p3 * 0.4, v14, 3) -- inferred equivalent call
	box(p, -p2 * 0.38, -p3 * 0.07, p2 * 0.15, 0, v13, { z = 1 })
	box(p, -p2 * 0.13, -p3 * 0.97, -p2 * 0.11, -p3 * 0.8, v13, { z = 2 })
	box(p, -p2 * 0.5, -p3 * 0.98, p2 * 0.26, -p3 * 0.95, v15, { z = 4 })
end

local v16 = rgb(92, 74, 58) -- inferred equivalent call
local v17 = rgb(150, 34, 34) -- inferred equivalent call

function CampArt.DECOR:RaidArch(data)
	local pixel = self.pixel
	local parent

	if pixel then
		parent = pixel:object(self.layers.Players, data.x, data.y, Shapes.depth(data.y))
	else
		parent = object(self, data.x, data.y) -- inferred equivalent call
	end

	local v18 = (data.w or 90) / 2 + 8
	local campRaidArch = pixel and pixel:get("camp_RaidArch")
	local v19 = -148
	local v20 = -118

	if campRaidArch then
		pixel:sprite(parent, "camp_RaidArch", 1)
		local points = campRaidArch.points or {}

		if points.sign then
			local v21, v22
			v21, v19, v22, v20 = pixel:rect("camp_RaidArch", points.sign)
			signText(parent, "RAID", v21, v19, v22, v20)
		end
	else
		for _, v21 in { -1, 1 } do
			obox(parent, v21 * v18 - 7, -118, v21 * v18 + 7, 0, v16, 1) -- inferred equivalent call
		end

		obox(parent, -v18 - 10, v19, v18 + 10, -118, v17, 2) -- inferred equivalent call
		signText(parent, "RAID", -v18, v19 + 4, v18, -122)
	end

	self.raidGateNote = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(0, v20 + 3),
		Size = UDim2.fromOffset(v18 * 2 + 36, 20),
		BackgroundColor3 = rgb(24, 20, 34), -- inferred equivalent call
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 19,
		Visible = false,
		Parent = parent
	}, { Create("UIStroke", {
			Color = outline,
			Thickness = line,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = Style.font.heavy,
		Text = `Unlocks at Normal wave {Raid.unlockWave}`,
		TextSize = 13,
		Fit = 9,
		TextColor3 = rgb(255, 214, 96), -- inferred equivalent call
		Outline = 1.2,
		ZIndex = 20,
		Parent = self.raidGateNote
	})

	self.raidSignLock = Kit.icon("lock", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v18 + 22, v19 + 15),
		Size = UDim2.fromOffset(26, 26),
		ZIndex = 20,
		Visible = false,
		Parent = parent
	})
end

local v18 = rgb(224, 64, 48) -- inferred equivalent call
local v19 = rgb(240, 236, 228) -- inferred equivalent call
local v20 = rgb(70, 66, 62) -- inferred equivalent call
local v21 = rgb(84, 88, 96) -- inferred equivalent call
local v22 = rgb(255, 238, 170) -- inferred equivalent call

local function smallRaidProp(p, data, fn)
	local pixel = p.pixel
	local formatted = `camp_{data.kind}`

	if pixel and pixel:get(formatted) then
		return pixel:standing(data, formatted)
	end

	fn(object(p, data.x, data.y + data.h / 2))
	return nil
end

function CampArt.PROPS.WindSock(p, p2)
	local slot = smallRaidProp(p, p2, function(p3)
		obox(p3, -2, -78, 2, 0, v20, 1) -- inferred equivalent call
		obox(p3, 2, -78, 11, -66, v18, 2) -- inferred equivalent call
		obox(p3, 11, -78, 20, -66, v19, 2) -- inferred equivalent call
		obox(p3, 20, -78, 29, -66, v18, 2) -- inferred equivalent call
		obox(p3, 29, -78, 38, -66, v19, 2) -- inferred equivalent call
	end)
	local campWindSock = p.pixel and p.pixel:get("camp_WindSock")

	if slot and campWindSock and #campWindSock.frames >= 3 and p.windSocks then
		table.insert(p.windSocks, {
			pixel = p.pixel,
			slot = slot,
			sprite = campWindSock,
			frame = 1,
			timer = 0
		})
	end
end

local v23 = rgb(70, 48, 30) -- inferred equivalent call
local v24 = rgb(28, 34, 70) -- inferred equivalent call

function CampArt.PROPS:RaidRanks(prop)
	self.raidRanks = {
		slot = smallRaidProp(self, prop, function(p)
			obox(p, -24, -60, -18, 0, v20, 1) -- inferred equivalent call
			obox(p, 18, -60, 24, 0, v20, 1) -- inferred equivalent call
			obox(p, -48, -170, 48, -60, v23, 2) -- inferred equivalent call
			obox(p, -42, -150, 42, -66, v24, 3) -- inferred equivalent call
		end),
		prop = prop
	}
end

function CampArt.PROPS.Searchlight(p, p2)
	smallRaidProp(p, p2, function(p3)
		obox(p3, -12, -14, 12, 0, v20, 1) -- inferred equivalent call
		obox(p3, -10, -34, 10, -14, v21, 2) -- inferred equivalent call
		obox(p3, -7, -31, 7, -19, v22, 3) -- inferred equivalent call
	end)
end

local function boxProp(p, data, data2, p2: number)
	if p.pixel then
		p.pixel:standing(data, `camp_{data.kind}`)
		return
	end

	groundShadow(p, data.x, data.y, data.w, data.h, p2)
	local v25, v26 = spriteSize(data2) -- inferred equivalent call
	campSprite(object(p, data.x, data.y + data.h / 2), data2, v25, v26, 1) -- inferred equivalent call
end

function CampArt.PROPS.AmmoCrate(p, p2)
	boxProp(p, p2, v3.AmmoCrate, 0.8)
end

function CampArt.PROPS.Sandbags(p, data)
	if p.pixel then
		p.pixel:standing(data, "camp_Sandbags")
		return
	end

	local w = data.w
	local h = data.h
	groundShadow(p, data.x, data.y + h / 2 - 6, w, 12, 0.8) -- inferred equivalent call
	local v25 = object(p, data.x, data.y + h / 2) -- inferred equivalent call
	local v26 = w / 3

	for i = 0, 2 do
		local v27 = -w / 2 + v26 / 2 + i * v26
		box(v25, v27 - v26 / 2, -12, v27 + v26 / 2, 0, v.sandbagDark, {
			z = 1,
			corner = 5,
			stroke = outline,
			strokeThickness = line
		})
	end

	for i = 0, 1 do
		local v27 = (i - 0.5) * v26
		box(v25, v27 - v26 / 2, -22, v27 + v26 / 2, -10, v.sandbag, {
			z = 3,
			corner = 5,
			stroke = outline,
			strokeThickness = line
		})

		box(v25, v27 - v26 / 2 + 2, -20, v27 + 2, -18, v.sandbagLight, { z = 4 })
	end
end

function CampArt.PROPS.ToolChest(p, p2)
	boxProp(p, p2, v3.ToolChest, 0.8)
end

function CampArt.PROPS.Dummy(p, data)
	if p.pixel then
		p.pixel:standing(data, "camp_Dummy")
		return
	end

	local dummy = v3.Dummy
	local v25 = data.y + data.h / 2
	groundShadow(p, data.x, v25 - 5, 22, 10, 0.8) -- inferred equivalent call
	local v26, v27 = spriteSize(dummy) -- inferred equivalent call
	campSprite(object(p, data.x, v25), dummy, v26, v27, 1) -- inferred equivalent call
end

function CampArt.PROPS.ClassHallDummy(p, data)
	local pixel = p.pixel

	if pixel then
		pixel:standing(data, pixel:get("camp_HallDummy") and "camp_HallDummy" or "camp_Dummy")
		return
	end

	CampArt.dummy(object(p, data.x, data.y + data.h / 2), 84) -- inferred equivalent call
end

local v25 = {
	tarp = rgb(92, 118, 150), -- inferred equivalent call
	rope = rgb(222, 196, 132), -- inferred equivalent call
	sleigh = rgb(196, 54, 52), -- inferred equivalent call
	runner = rgb(214, 178, 92), -- inferred equivalent call
	pine = rgb(46, 120, 74), -- inferred equivalent call
	pineDark = rgb(34, 92, 58), -- inferred equivalent call
	trunk = rgb(112, 76, 48), -- inferred equivalent call
	gifts = { rgb(226, 72, 72), rgb(72, 160, 226), rgb(250, 206, 70), rgb(120, 200, 96) }, -- inferred equivalent call
	star = rgb(255, 220, 90) -- inferred equivalent call
}

local function eventSprite(pixel, p: string)
	if not pixel then
		return nil
	end

	local formatted = `camp_{p}`
	local skin = CampEvent.skinOf(workspace:GetServerTimeNow())

	if skin and pixel:get(`{formatted}_{skin}`) then
		return `{formatted}_{skin}`
	end

	if pixel:get(formatted) then
		return formatted
	end

	if pixel:get(`{formatted}_soon`) then
		return `{formatted}_soon`
	end

	return nil
end

local function bandGroup(p, data) -- 4 equivalent calls inferred from this helper
	local v26 = data.y + data.h / 2

	if p.pixel then
		return (p.pixel:object(p.layers.Players, data.x, v26, Shapes.depth(v26)))
	end

	return (object(p, data.x, v26)) -- inferred equivalent call
end

local v26 = {
	color = Color3.fromRGB(236, 242, 250),
	edge = Color3.fromRGB(206, 220, 238),
	see = 0.2
}

local v27 = { color = Color3.fromRGB(18, 15, 28), see = 0.6, z = 2 }
local v28 = { EventSleigh = 1, EventGifts = 0.6 }
local v29 = { w = 34, h = 8, dx = 3, dy = 1 }
local function drawEventShadows(p, marks)
	local pixel = p.pixel
	local unit = pixel.unit
	local function rect(p2: number, p3: number, w: number, p4: number)
		local v30 = math.max(1, (math.round(w / unit)))
		local v31 = math.max(1, (math.round(p4 / unit)))
		local eventShadow = PixelUi.shape(marks, v30, v31, function(): boolean
			return true
		end, v27.color, v27.color, unit, v27.z, v27.see, v27.see, `r{v30}x{v31}`)

		eventShadow.Name = "EventShadow"
		eventShadow.Position = UDim2.fromScale(pixel:gridX(p2) - v30 / 2 * unit, pixel:gridY(p3) - v31 / 2 * unit)
	end
	local clone = table.clone(Plaza.props)

	if Plaza.eventHall.gifts then
		table.insert(clone, Plaza.eventHall.gifts)
	end

	for _, v30 in clone do
		local v31 = v28[v30.kind]

		if v31 then
			rect(v30.x + 2 + 3 * v31, v30.y + v30.h * 0.15 + 1 + 2 * v31, v30.w, v30.h * 0.7)
		elseif v30.kind == "EventTree" then
			local v32 = v29
			local eventShadow = PixelUi.ellipse(
				marks,
				v32.w,
				v32.h,
				v27.color,
				v27.color,
				unit,
				v27.z,
				v27.see,
				v27.see
			)

			eventShadow.Name = "EventShadow"
			eventShadow.Position = UDim2.fromScale(
				pixel:gridX(v30.x) + (v32.dx - v32.w / 2) * unit,
				pixel:gridY(v30.y + v30.h / 2) + (v32.dy - v32.h / 2) * unit
			)
		end
	end
end

local function drawEventSnow(p)
	local snow = Plaza.eventHall and Plaza.eventHall.snow
	local pixel = p.pixel
	local marks = p.layers.Marks

	if not snow or not pixel or not marks or CampEvent.state(workspace:GetServerTimeNow()) ~= "live" then
		return
	end

	if pixel:get("camp_EventSnow") then
		pixel:place(marks, "camp_EventSnow", snow.x, snow.y, 1)
		drawEventShadows(p, marks)
	else
		local RunService = game:GetService("RunService")

		if not RunService:IsStudio() then
			return
		end

		drawEventShadows(p, marks)
		local unit = pixel.unit
		local v30 = math.round(snow.w / unit)
		local v31 = math.round(snow.h / unit)
		local eventSnowPlaceholder = PixelUi.ellipse(marks, v30, v31, v26.color, v26.edge, unit, 1, v26.see, v26.see)

		eventSnowPlaceholder.Name = "EventSnowPlaceholder"
		eventSnowPlaceholder.Position = UDim2.fromScale(
			pixel:gridX(snow.x) - v30 / 2 * unit,
			pixel:gridY(snow.y) - v31 * unit
		)
	end
end

function CampArt.PROPS:EventSleigh(data)
	drawEventSnow(self)
	local v30 = eventSprite(self.pixel, "EventSleigh")

	if v30 then
		self.eventSleigh = {
			root = self.pixel:standing(data, v30).label.Parent,
			x = data.x,
			bottom = data.y + data.h / 2,
			w = data.w
		}
		return
	end

	local root = bandGroup(self, data) -- inferred equivalent call
	self.eventSleigh = {
		root = root,
		x = data.x,
		bottom = data.y + data.h / 2,
		w = data.w
	}
	local w = data.w
	local h = data.h
	local v31 = CampEvent.state(workspace:GetServerTimeNow()) ~= "live"
	obox(root, -w / 2, -6, w / 2 - 6, 0, v25.runner, 1) -- inferred equivalent call
	obox(root, w / 2 - 14, -20, w / 2, -2, v25.runner, 1) -- inferred equivalent call
	obox(root, -w / 2 + 8, -h + 14, w / 2 - 16, -6, v25.sleigh, 2) -- inferred equivalent call

	if v31 then
		obox(root, -w / 2 + 4, -h + 4, w / 2 - 12, -h + 24, v25.tarp, 3) -- inferred equivalent call

		for i = 1, 3 do
			local v32 = -w / 2 + 4 + i * (w - 16) / 4
			box(root, v32 - 2, -h + 4, v32 + 2, -h + 24, v25.rope, { z = 4 })
		end
	else
		for k, gift in v25.gifts do
			local v32 = -w / 2 + 6 + (k - 1) * (w - 22) / 4
			obox(root, v32, -h - 4, v32 + (w - 22) / 4 - 4, -h + 16, gift, 3) -- inferred equivalent call
			box(root, v32 + (w - 22) / 8 - 4, -h - 4, v32 + (w - 22) / 8, -h + 16, Color3.new(1, 1, 1), {
				z = 4,
				transparency = 0.2
			})
		end
	end
end

function CampArt.PROPS.EventTree(p, data)
	local pixel = p.pixel
	local baseY = data.y + data.h / 2
	local v30 = eventSprite(pixel, "EventTree")

	if v30 then
		local standing = pixel:standing(data, v30)
		local v31 = pixel:get(v30)
		local canopy = v31.points and v31.points.canopy

		if canopy then
			local _, v32 = pixel:at(v30, 0, canopy[1])
			local _, v38 = pixel:at(v30, 0, canopy[2] + 1)
			table.insert(p.canopies, {
				images = { standing.label },
				x = data.x,
				y = baseY + (v32 + v38) / 2,
				radiusX = v31.frames[1][3] * pixel.unit * 0.46,
				radiusY = (v38 - v32) / 2,
				baseY = baseY,
				fade = 0
			})
		end
	else
		local v31 = bandGroup(p, data) -- inferred equivalent call
		local frames = {}
		local uiStrokes = {}
		local function part(p2: number, p3: number, p4: number, p5: number, color: Color3, p6: number, flag2: boolean?)
			local selected

			if flag2 then
				selected = obox(v31, p2, p3, p4, p5, color, p6) -- inferred equivalent call
			else
				selected = box(v31, p2, p3, p4, p5, color, { z = p6 })
			end

			table.insert(frames, selected)
			local uiStroke = selected:FindFirstChildOfClass("UIStroke")

			if uiStroke then
				table.insert(uiStrokes, uiStroke)
			end

			return selected
		end

		obox(v31, -6, -24, 6, 0, v25.trunk, 1) -- inferred equivalent call

		for k, v32 in {
			{ 46, 0.18, 0.42 },
			{ 36, 0.42, 0.66 },
			{ 24, 0.66, 0.9 }
		} do
			part(-v32[1], -150 * v32[3], v32[1], -150 * v32[2], v25.pine, 1 + k, true)
			part(-v32[1] + 4, -150 * v32[2] - 6, v32[1] - 4, -150 * v32[2], v25.pineDark, 1 + k)
		end

		if CampEvent.state(workspace:GetServerTimeNow()) == "live" then
			for k, gift in v25.gifts do
				local v32 = (k % 2 == 0 and 1 or -1) * (10 + k * 5)
				local v39 = -150 * (0.26 + k * 0.13)
				part(v32 - 4, v39 - 4, v32 + 4, v39 + 4, gift, 6, true)
			end

			part(-8, -160, 8, -131, v25.star, 6, true)
		end

		table.insert(p.canopies, {
			frames = frames,
			strokes = uiStrokes,
			x = data.x,
			y = baseY - 82.5,
			radiusX = 46,
			radiusY = 60,
			baseY = baseY,
			fade = 0
		})
	end
end

function CampArt.DECOR.EventGifts(p, p2)
	if CampEvent.state(workspace:GetServerTimeNow()) ~= "live" then
		return
	end

	if p.pixel and p.pixel:get("camp_EventGifts") then
		p.pixel:standing(p2, "camp_EventGifts")
	end
end

function CampArt.DECOR.EventSign(p, data)
	if CampEvent.state(workspace:GetServerTimeNow()) ~= "soon" then
		return
	end

	local pixel = p.pixel
	local parent = bandGroup(p, data) -- inferred equivalent call

	if pixel and pixel:get("camp_EventSign") then
		pixel:sprite(parent, "camp_EventSign", 1)
		local points = pixel:get("camp_EventSign").points or {}

		if points.sign then
			local rect, v30, v31, v32 = pixel:rect("camp_EventSign", points.sign)
			signText(parent, CampEvent.signOf(workspace:GetServerTimeNow()), rect, v30, v31, v32)
		end
	else
		local v30 = rgb(132, 94, 60) -- inferred equivalent call
		obox(parent, -12, -26, -8, 0, v30, 1) -- inferred equivalent call
		obox(parent, 8, -26, 12, 0, v30, 1) -- inferred equivalent call
		obox(parent, -20, -56, 20, -22, rgb(52, 40, 78), 2) -- inferred equivalent call
		Kit.icon("events", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, -39),
			Size = UDim2.fromOffset(26, 26),
			ZIndex = 4,
			Parent = parent
		})
	end
end

local v30 = {
	rgb(150, 92, 230), -- inferred equivalent call
	rgb(226, 72, 72), -- inferred equivalent call
	rgb(110, 180, 240), -- inferred equivalent call
	rgb(90, 200, 160), -- inferred equivalent call
	rgb(250, 196, 70), -- inferred equivalent call
	rgb(150, 92, 230)
}
function CampArt.PROPS.CratePile(p, data)
	local pixel = p.pixel

	if pixel and pixel:get("camp_CratePile") then
		pixel:standing(data, "camp_CratePile")
		return
	end

	local v31 = bandGroup(p, data) -- inferred equivalent call
	local w = data.w
	local h = data.h
	local v32 = rgb(160, 116, 72) -- inferred equivalent call
	local v37 = h / 2.2
	local count = 0

	for k, v38 in { 3, 2, 1 } do
		local v39 = w / 3 - 4
		local v40 = -(k - 1) * v37

		for i = 1, v38 do
			count += 1
			local v41 = -v38 * (v39 + 4) / 2 + (i - 1) * (v39 + 4)
			obox(v31, v41, v40 - v37 + 2, v41 + v39, v40, v32, k) -- inferred equivalent call
			box(v31, v41 + 3, v40 - v37 * 0.6, v41 + v39 - 3, v40 - v37 * 0.4, v30[count], { z = k })
		end
	end
end

function CampArt.PROPS.Mannequin(p, p2)
	local pixel = p.pixel

	if pixel and pixel:get("camp_Mannequin") then
		pixel:standing(p2, "camp_Mannequin")
	end
end

function CampArt.PROPS.EggNest(data, data2)
	local pixel = data.pixel
	local campEggNest = pixel and pixel:get("camp_EggNest")

	if campEggNest then
		local standing = pixel:standing(data2, "camp_EggNest")

		if #campEggNest.frames >= 4 and data.nests then
			table.insert(data.nests, {
				pixel = pixel,
				slot = standing,
				sprite = campEggNest,
				frame = 1,
				step = 0,
				timer = 1 + math.random() * 3
			})
		end
	else
		local v31 = data2.y + data2.h / 2
		local v32

		if pixel then
			v32 = pixel:object(data.layers.Players, data2.x, v31, Shapes.depth(v31))
		else
			v32 = object(data, data2.x, v31) -- inferred equivalent call
		end

		local w = data2.w
		local h = data2.h
		local parent = obox(v32, -w / 2, -h * 0.7, w / 2, 0, rgb(196, 152, 82), 1) -- inferred equivalent call
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.45, 0)
		uiCorner.Parent = parent

		for k, v38 in { rgb(150, 214, 255), rgb(255, 214, 92) } do -- inferred equivalent call
			local v39 = (k - 1.5) * w * 0.34
			local parent2 = obox(v32, v39 - 13, -h * 0.7 - 30, v39 + 13, -h * 0.35, v38, 2) -- inferred equivalent call
			local uiCorner2 = Instance.new("UICorner")
			uiCorner2.CornerRadius = UDim.new(0.5, 0)
			uiCorner2.Parent = parent2
		end
	end
end

function CampArt.dummy(p, p2: number)
	local dummy = v3.Dummy
	Fx.shadow(p, 0, -2, p2 * 0.3, p2 * 0.12, { round = true, alpha = 0.26, z = 0, offset = true })
	return campSprite(p, dummy, p2 * dummy.w / dummy.h, p2, 1)
end

function CampArt.PROPS.Barrel(p, data)
	if p.pixel then
		p.pixel:standing(data, data.color == "red" and "camp_Barrel_red" or "camp_Barrel_blue")
		return
	end

	local v31

	if data.color == "red" then
		v31 = v3.BarrelRed
	else
		v31 = v3.BarrelBlue
	end

	local v32, v37 = spriteSize(v31) -- inferred equivalent call
	local v38 = data.y + data.h / 2
	Fx.shadow(p.layers.Structures, data.x + 4, v38 - 3, v32 * 0.9, v32 * 0.42, {
		round = true,
		alpha = 0.26,
		z = 1
	})
	campSprite(object(p, data.x, v38), v31, v32, v37, 1) -- inferred equivalent call
end

function CampArt.PROPS.Planter(p, p2)
	boxProp(p, p2, v3.Planter, 0.6)
end

function CampArt.PROPS.Tree(data, data2)
	local pixel = data.pixel

	if pixel then
		local standing = pixel:standing(data2, "camp_Tree", {
			flipped = data2.mirror == true
		})
		local campTree = pixel:get("camp_Tree")
		local baseY = data2.y + data2.h / 2
		local _, v31 = pixel:at("camp_Tree", 0, campTree.points.canopy[1])
		local _, v32 = pixel:at("camp_Tree", 0, campTree.points.canopy[2] + 1)
		table.insert(data.canopies, {
			images = { standing.label },
			x = data2.x,
			y = baseY + (v31 + v32) / 2,
			radiusX = campTree.frames[1][3] * pixel.unit * 0.46,
			radiusY = (v32 - v31) / 2,
			baseY = baseY,
			fade = 0
		})
	else
		local tree = v3.Tree
		local height = tree.height
		local v31 = height * tree.w / tree.h
		local baseY = data2.y + data2.h / 2
		Fx.shadow(data.layers.Structures, data2.x + 8, baseY - 2, v31 * 0.74, v31 * 0.26, {
			round = true,
			alpha = 0.24,
			z = 1
		})

		local v32 = campSprite(object(data, data2.x, baseY), tree, v31, height, 1, data2.mirror == true) -- inferred equivalent call
		local v38 = (tree.canopy[1] - tree.base[2]) * height
		local v39 = (tree.canopy[2] - tree.base[2]) * height
		table.insert(data.canopies, {
			images = { v32 },
			x = data2.x,
			y = baseY + (v38 + v39) / 2,
			radiusX = v31 * 0.46,
			radiusY = (v39 - v38) / 2,
			baseY = baseY,
			fade = 0
		})
	end
end

function CampArt.DECOR.Lamp(p, data)
	local pixel = p.pixel

	if pixel then
		pixel:place(p.layers.Players, "camp_Lamp", data.x, data.y, Shapes.depth(data.y), data.mirror == true)
		return
	end

	local lamp = v3.Lamp
	local x = data.x
	local y = data.y
	local v31, v32 = spriteSize(lamp) -- inferred equivalent call
	local v37 = (lamp.bulb[1] - lamp.base[1]) * v31 * (data.mirror and -1 or 1)
	Fx.glow(p.layers.Aura, x + v37, y + 4, 150, 84, v.lampLight, 0.15, 2)
	Fx.shadow(p.layers.Structures, x + 3, y, 22, 9, { round = true, alpha = 0.26, z = 1 })
	campSprite(object(p, x, y), lamp, v31, v32, 1, data.mirror == true) -- inferred equivalent call
end

function CampArt.DECOR.Grass(p, data)
	if p.pixel then
		return
	end

	Nature.grass(p.layers.Decals, data.x, data.y, data.radius)
end

function CampArt.DECOR.Flowers(p, p2)
	if p.pixel then
		return
	end

	local decals = p.layers.Decals
	local random = Random.new((math.floor(p2.x * 3 + p2.y)))

	for _ = 1, 7 do
		local v31 = p2.x + random:NextNumber(-16, 16)
		local v32 = p2.y + random:NextNumber(-8, 8)
		circle(decals, v31, v32 + 2, 6, 5, v.grassDark, { z = 11 })
		circle(decals, v31, v32, 5, 5, v.flowers[random:NextInteger(1, #v.flowers)], { z = 12 })
	end
end

return CampArt