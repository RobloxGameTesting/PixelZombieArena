local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Admins = require(script.Parent.Admins)
local CharacterParts = require(script.Parent.Defs.CharacterParts)

local Looks = {}

Looks.SLOTS = {
	"hair",
	"face",
	"outfit",
	"boots",
	"hat",
	"extra",
	"cape",
	"effect",
	"trail",
	"faceGear"
}
Looks.OPTIONAL = {
	outfit = true,
	boots = true,
	hat = true,
	extra = true,
	cape = true,
	effect = true,
	trail = true,
	faceGear = true
}

Looks.HAIR_COLORS = {
	{ name = "Brown", color = Color3.fromRGB(125, 84, 58) },
	{ name = "Black", color = Color3.fromRGB(62, 58, 66) },
	{ name = "Blonde", color = Color3.fromRGB(250, 214, 120) },
	{ name = "Pink", color = Color3.fromRGB(255, 168, 200) },
	{ name = "Blue", color = Color3.fromRGB(96, 124, 226) },
	{ name = "Silver", color = Color3.fromRGB(236, 238, 246) },
	{ name = "Red", color = Color3.fromRGB(222, 86, 74) },
	{ name = "Green", color = Color3.fromRGB(112, 190, 124) },
	{ name = "Teal", color = Color3.fromRGB(64, 200, 196) }
}
Looks.FREE_COLORS = true

function Looks.freeColorsOn(): boolean
	local FREE_COLORS = Looks.FREE_COLORS

	if not RunService:IsStudio() then
		return FREE_COLORS == true
	end

	return (FREE_COLORS == true or FREE_COLORS == "studio") and Workspace:GetAttribute("FreeColorsOff") ~= true
end

function Looks.freeOn(_)
	return Looks.freeColorsOn()
end

local v = {
	{ name = "Ivory", color = Color3.fromRGB(250, 240, 242), free = true },
	{ name = "Porcelain", color = Color3.fromRGB(255, 232, 216) },
	{ name = "Sand", color = Color3.fromRGB(242, 200, 162) },
	{ name = "Tan", color = Color3.fromRGB(216, 162, 120) },
	{ name = "Olive", color = Color3.fromRGB(194, 154, 108), free = true },
	{ name = "Caramel", color = Color3.fromRGB(188, 130, 90) },
	{ name = "Brown", color = Color3.fromRGB(148, 98, 68) },
	{ name = "Cocoa", color = Color3.fromRGB(114, 74, 52) },
	{ name = "Deep", color = Color3.fromRGB(88, 56, 40) },
	{ name = "Espresso", color = Color3.fromRGB(66, 42, 32), free = true }
}

Looks.SKIN_TONES_BASE = {}
Looks.SKIN_TONES = {}

for _, v2 in v do
	local v3 = { name = v2.name, color = v2.color }

	if not v2.free then
		table.insert(Looks.SKIN_TONES_BASE, v3)
	end

	if not v2.free or Looks.freeColorsOn() then
		table.insert(Looks.SKIN_TONES, v3)
	end
end

Looks.EYE_COLORS = {
	{ name = "Brown", color = Color3.fromRGB(190, 124, 82) },
	{ name = "Amber", color = Color3.fromRGB(242, 172, 64) },
	{ name = "Green", color = Color3.fromRGB(112, 204, 104) },
	{ name = "Teal", color = Color3.fromRGB(70, 200, 196) },
	{ name = "Blue", color = Color3.fromRGB(104, 160, 255) },
	{ name = "Grey", color = Color3.fromRGB(176, 186, 198) },
	{ name = "Red", color = Color3.fromRGB(240, 82, 82) },
	{ name = "Purple", color = Color3.fromRGB(176, 112, 240) },
	{ name = "Black", color = Color3.fromRGB(64, 64, 74) }
}

Looks.NEON_COLORS = {
	{ name = "Cyan", color = Color3.fromRGB(0, 232, 255) },
	{ name = "Lime", color = Color3.fromRGB(110, 255, 70) },
	{ name = "Yellow", color = Color3.fromRGB(255, 232, 50) },
	{ name = "Orange", color = Color3.fromRGB(255, 150, 40) },
	{ name = "Red", color = Color3.fromRGB(255, 60, 70) },
	{ name = "Purple", color = Color3.fromRGB(176, 96, 255) },
	{ name = "Blue", color = Color3.fromRGB(70, 130, 255) }
}

Looks.HAT_PALETTES = { hair = Looks.HAIR_COLORS, neon = Looks.NEON_COLORS }
local clone = table.clone(Looks.HAIR_COLORS)

for _, v2 in Looks.NEON_COLORS do
	table.insert(clone, v2)
end

Looks.TOP_COLORS = {
	{ name = "Mustard", color = Color3.fromRGB(232, 162, 52) },
	{ name = "Red", color = Color3.fromRGB(222, 56, 68) },
	{ name = "Sky", color = Color3.fromRGB(86, 162, 236) },
	{ name = "Green", color = Color3.fromRGB(70, 170, 82) },
	{ name = "Pink", color = Color3.fromRGB(240, 112, 168) },
	{ name = "Purple", color = Color3.fromRGB(148, 96, 228) },
	{ name = "Black", color = Color3.fromRGB(64, 62, 78) },
	{ name = "White", color = Color3.fromRGB(216, 220, 230) }
}

Looks.TOP_PALETTES = { hoodie = Looks.TOP_COLORS, trim = Looks.TOP_COLORS }

Looks.BOTTOM_PALETTES = { trim = Looks.TOP_COLORS, joggers = Looks.TOP_COLORS }

Looks.TOP_PALETTES.set = Looks.TOP_COLORS
Looks.BOTTOM_PALETTES.set = Looks.TOP_COLORS
Looks.HAT_PALETTES.cloth = Looks.TOP_COLORS

for _, v2 in Looks.TOP_COLORS do
	table.insert(clone, v2)
end

Looks.HAT_COLORS = clone

Looks.FACE_GEAR_SWITCH = true
function Looks.faceGearOn(): boolean
	local FACE_GEAR_SWITCH = Looks.FACE_GEAR_SWITCH

	if not RunService:IsStudio() then
		return FACE_GEAR_SWITCH == true
	end

	return (FACE_GEAR_SWITCH == true or FACE_GEAR_SWITCH == "studio") and Workspace:GetAttribute("FaceGearOff") ~= true
end

Looks.LENS_COLORS = {
	{ name = "Black", color = Color3.fromRGB(46, 46, 58) },
	{ name = "Smoke", color = Color3.fromRGB(62, 82, 128) },
	{ name = "Wine", color = Color3.fromRGB(120, 44, 72) },
	{ name = "Forest", color = Color3.fromRGB(46, 96, 70) }
}

Looks.TINT_COLORS = {
	{ name = "Pink", color = Color3.fromRGB(255, 150, 200) },
	{ name = "Sky", color = Color3.fromRGB(130, 200, 255) },
	{ name = "Yellow", color = Color3.fromRGB(255, 222, 100) },
	{ name = "Lime", color = Color3.fromRGB(170, 235, 110) },
	{ name = "Purple", color = Color3.fromRGB(190, 150, 255) },
	{ name = "Orange", color = Color3.fromRGB(255, 170, 90) }
}

Looks.FACE_GEAR_PALETTES = {
	color = Looks.TOP_COLORS,
	lens = Looks.LENS_COLORS,
	tint = Looks.TINT_COLORS,
	neon = Looks.NEON_COLORS
}

Looks.LENS_RANGE = { 0.2, 0.6 }

Looks.TINT_RANGE = { 0.6, 1 }

local clone2 = table.clone(Looks.TOP_COLORS)

for _, v2 in { Looks.LENS_COLORS, Looks.TINT_COLORS, Looks.NEON_COLORS } do
	for _, v3 in v2 do
		table.insert(clone2, v3)
	end
end

Looks.FACE_GEAR_COLORS = clone2

Looks.BOOTS_PALETTES = { set = Looks.TOP_COLORS }

Looks.TRAIL_PALETTES = { paw = Looks.TOP_COLORS }
Looks.PAW_COLOR = Color3.fromHex("f478a0")

Looks.CAPE_PALETTES = { set = Looks.TOP_COLORS }

Looks.PRESET_SLOTS = 5

Looks.COLOR_SLOTS = {
	"hairColor",
	"skinColor",
	"eyeColor",
	"hatColor",
	"topColor",
	"bottomColor",
	"bootsColor",
	"trailColor",
	"faceGearColor",
	"capeColor"
}

local v2 = {
	hairColor = Looks.HAIR_COLORS,
	skinColor = Looks.SKIN_TONES,
	eyeColor = Looks.EYE_COLORS,
	hatColor = clone,
	topColor = Looks.TOP_COLORS,
	bottomColor = Looks.TOP_COLORS,
	bootsColor = Looks.TOP_COLORS,
	trailColor = Looks.TOP_COLORS,
	faceGearColor = clone2,
	capeColor = Looks.TOP_COLORS
}

local clone3 = table.clone(v2)
clone3.skinColor = Looks.SKIN_TONES_BASE

Looks.FREE_SLOTS = {
	hairColor = true,
	eyeColor = true,
	hatColor = true,
	topColor = true,
	bottomColor = true,
	bootsColor = true,
	trailColor = true,
	faceGearColor = true,
	capeColor = true
}

Looks.FREE_RANGE = { 0.2, 0.95 }
Looks.NEON_RANGE = { 0.6, 1 }

Looks.NEON_HEX = {
	hat = { ["9ef2d2"] = true }
}

local _ = {
	lightV = 0.16,
	lightS = 0.2,
	lightH = 4,
	darkV = 0.73,
	darkS = 0.08,
	darkH = 2,
	floor = 0.2,
	grayS = 0.08,
	grayDarkS = 0.04,
	yellow = 60,
	blue = 230
}

local function bytesOf(data)
	if typeof(data) ~= "Color3" then
		return nil
	end

	local r = data.R
	local g = data.G
	local b = data.B

	if r == r and g == g and b == b and math.abs(r) ~= 1e999 and math.abs(g) ~= 1e999 and math.abs(b) ~= 1e999 then
		return
			math.round(math.clamp(r, 0, 1) * 255),
			math.round(math.clamp(g, 0, 1) * 255),
			(math.round(math.clamp(b, 0, 1) * 255))
	end

	return nil
end

local function toHsv(p: number, p2: number, p3: number)
	p /= 255
	p2 /= 255
	p3 /= 255
	local v3 = math.max(p, p2, p3)
	local v4 = v3 - math.min(p, p2, p3)
	local v5

	if v4 > 0 then
		local v6

		if v3 == p then
			v6 = (p2 - p3) / v4 % 6
		elseif v3 == p2 then
			v6 = (p3 - p) / v4 + 2
		else
			v6 = (p - p2) / v4 + 4
		end

		v5 = v6 * 60

		if v5 < 0 then
			v5 += 360
		end
	else
		v5 = 0
	end

	return v5, not (v3 > 0) and 0 or v4 / v3, v3
end

local function fromHsv(p: number, p2: number, p3: number)
	local v3 = p3 * p2
	local v4 = v3 * (1 - math.abs(p / 60 % 2 - 1))
	local v5 = p3 - v3
	local v6

	if p < 60 then
		v6 = v4
		v4 = 0
	elseif p < 120 then
		v6 = v3
		v3 = v4
		v4 = 0
	elseif p < 180 then
		v6 = v3
		v3 = 0
	elseif p < 240 then
		v6 = v4
		v4 = v3
		v3 = 0
	else
		if p < 300 then
			v4, v3 = v3, v4
		end

		v6 = 0
	end

	local function byte(p4: number) -- 3 equivalent calls inferred from this helper
		return (math.round(math.clamp(p4 + v5, 0, 1) * 255))
	end

	return Color3.fromRGB(byte(v3), byte(v6), byte(v4)) -- inferred equivalent call
end

local function toward(p: number, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	local v3 = p2 - p

	if v3 > 180 then
		v3 -= 360
	elseif v3 < -180 then
		v3 += 360
	end

	return (p + (v3 > 0 and 1 or v3 < 0 and -1 or 0) * math.min(math.abs(v3), p3) + 360) % 360
end

function Looks.freeRange(p: string, p2)
	if p == "hatColor" and typeof(p2) == "table" and Looks.hatPalette(p2.hat) == Looks.NEON_COLORS then
		return Looks.NEON_RANGE[1], Looks.NEON_RANGE[2]
	end

	if p ~= "faceGearColor" or typeof(p2) ~= "table" then
		return Looks.FREE_RANGE[1], Looks.FREE_RANGE[2]
	end

	local faceGearPalette = Looks.faceGearPalette(p2.faceGear)

	if faceGearPalette == Looks.NEON_COLORS then
		return Looks.NEON_RANGE[1], Looks.NEON_RANGE[2]
	end

	if faceGearPalette == Looks.LENS_COLORS then
		return Looks.LENS_RANGE[1], Looks.LENS_RANGE[2]
	end

	if faceGearPalette == Looks.TINT_COLORS then
		return Looks.TINT_RANGE[1], Looks.TINT_RANGE[2]
	end

	return Looks.FREE_RANGE[1], Looks.FREE_RANGE[2]
end

function Looks.clampRange(p, min: number, max: number)
	local v3, v4, v5 = bytesOf(p)

	if not v3 then
		return nil
	end

	local v6, v7, v8 = toHsv(v3, v4, v5)
	return fromHsv(v6, v7, math.clamp(v8, min, max))
end

function Looks.clampFree(p, value: string?, p2)
	local freeRange, v3 = Looks.freeRange(value or "", p2)
	return Looks.clampRange(p, freeRange, v3)
end

function Looks.ramp(p, value: number, value2: number?)
	local v3, v4, v5 = bytesOf(p)

	if not v3 then
		return nil
	end

	local v6, v7, v8 = toHsv(v3, v4, v5)
	local v9 = (typeof(value) ~= "number" or value ~= value) and 0 or value

	if v9 > 0 then
		v8 = math.min(1, v8 + 0.16 * v9)
		v7 = math.max(0, v7 * (1 - 0.2 * v9))

		if v7 >= 0.08 then
			v6 = toward(v6, 60, 4 * v9) -- inferred equivalent call
		end
	elseif v9 < 0 then
		local v10 = -v9
		local v11 = v7 < 0.08
		v8 = math.max(math.min(v8, 0.2), v8 * 0.73 ^ v10)

		if v11 then
			v7 = math.min(1, v7 + 0.04 * v10)
			v6 = 230
		else
			v7 = math.min(1, v7 + 0.08 * v10)
			v6 = toward(v6, 230, 2 * v10) -- inferred equivalent call
		end
	end

	return fromHsv(v6, math.clamp(v7 * ((typeof(value2) ~= "number" or value2 ~= value2) and 1 or value2), 0, 1), v8)
end

function Looks.swatchOf(p: string, p2, flag: boolean?)
	local v3, v4, v5 = bytesOf(p2)
	local v6 = if flag then clone3 else v2
	local v7 = v6[p]

	if not (v3 and v7) then
		return nil
	end

	for _, v8 in v7 do
		local v9, v10, v11 = bytesOf(v8.color)

		if math.abs(v9 - v3) <= 1 and math.abs(v10 - v4) <= 1 and math.abs(v11 - v5) <= 1 then
			return v8
		end
	end

	return nil
end

function Looks.nearestSwatch(p: string, p2, flag: boolean?)
	local v3, v4, v5 = bytesOf(p2)
	local v6 = if flag then clone3 else v2
	local v7 = v6[p]

	if not (v3 and v7) then
		return nil
	end

	local v8 = 1e999
	local v9 = nil

	for _, v10 in v7 do
		local v11, v12, v13 = bytesOf(v10.color)
		local v14 = (v11 - v3) ^ 2 + (v12 - v4) ^ 2 + (v13 - v5) ^ 2

		if not (v14 < v8) then
			continue
		end

		v9 = v10
		v8 = v14
	end

	return v9
end

function Looks.colorFor(p: string, p2, p3)
	if not (Looks.freeColorsOn() and Looks.FREE_SLOTS[p]) then
		local nearestSwatch = Looks.nearestSwatch(p, p2)
		return nearestSwatch and nearestSwatch.color
	end

	local swatch = Looks.swatchOf(p, p2)

	if swatch then
		return swatch.color
	end

	return Looks.clampFree(p2, p, p3)
end

Looks.OUTFIT_PARTS = {
	{ outfit = "outfit_jacket", top = "Field Jacket", bottom = "Cargo Pants" },
	{
		outfit = "outfit_tactical",
		top = "Tactical Vest",
		bottom = "Tactical Pants",
		topPalette = "trim"
	},
	{ outfit = "outfit_biker", top = "Biker Jacket", bottom = "Biker Jeans", topPalette = "trim" },
	{ outfit = "outfit_police", top = "Police Shirt", bottom = "Police Pants" },
	{ outfit = "outfit_sailor", top = "Sailor Blouse", bottom = "Pleated Skirt" },
	{
		outfit = "outfit_techwear",
		top = "Neon Techwear",
		bottom = "Neon Pants",
		topPalette = "trim",
		bottomPalette = "trim"
	},
	{ outfit = "outfit_ranger", top = "Ranger Coat", bottom = "Ranger Pants" },
	{ outfit = "outfit_puffer", top = "Winter Puffer", bottom = "Winter Jeans" },
	{ outfit = "outfit_skeleton", top = "Skeleton Hoodie", bottom = "Skeleton Joggers" },
	{ outfit = "outfit_necrolord", top = "Necro Lord Coat", bottom = "Necro Lord Pants" }
}

Looks.PARTS = {}
Looks.TOPS = {}
Looks.BOTTOMS = {}
local v3 = {}

for k, v4 in Looks.OUTFIT_PARTS do
	local v5 = string.gsub(v4.outfit, "^outfit_", "")
	local formatted = `top_{v5}`
	local formatted2 = `bottom_{v5}`
	Looks.PARTS[formatted] = {
		category = "top",
		name = v4.top,
		outfit = v4.outfit,
		key = v5,
		order = k,
		palette = v4.topPalette
	}

	Looks.PARTS[formatted2] = {
		category = "bottom",
		name = v4.bottom,
		outfit = v4.outfit,
		key = v5,
		order = k,
		palette = v4.bottomPalette
	}

	table.insert(Looks.TOPS, formatted)
	table.insert(Looks.BOTTOMS, formatted2)
	v3[v4.outfit] = { top = formatted, bottom = formatted2 }
end

Looks.PIXEL_SETS = {
	{ key = "shinobi", top = "Indigo Shinobi", bottom = "Shinobi Pants" },
	{ key = "shadowninja", top = "Shadow Ninja Garb", bottom = "Shadow Ninja Pants" },
	{
		key = "everyday",
		top = "Everyday Hoodie",
		bottom = "Joggers",
		order = 4.1,
		topPalette = "hoodie",
		bottomPalette = "joggers"
	},
	{ key = "track", top = "Track Jacket", bottom = "Track Pants", order = 4.2 },
	{
		key = "racer",
		top = "Racer Jacket",
		bottom = "Racer Pants",
		order = 8.1,
		topPalette = "set",
		bottomPalette = "set",
		topColorTitle = "Jacket color",
		bottomColorTitle = "Pants color"
	},
	{
		key = "idol",
		top = "Idol Top",
		bottom = "Idol Skirt",
		order = 8.2,
		topPalette = "set",
		bottomPalette = "set",
		topColorTitle = "Top color",
		bottomColorTitle = "Skirt color"
	}
}

local v4 = {}

for k, v5 in Looks.PIXEL_SETS do
	local formatted = `top_{v5.key}`
	local formatted2 = `bottom_{v5.key}`
	local order = v5.order or #Looks.OUTFIT_PARTS + k
	Looks.PARTS[formatted] = {
		category = "top",
		name = v5.top,
		key = v5.key,
		order = order,
		pixelOnly = true,
		palette = v5.topPalette,
		colorTitle = v5.topColorTitle
	}

	Looks.PARTS[formatted2] = {
		category = "bottom",
		name = v5.bottom,
		key = v5.key,
		order = order,
		pixelOnly = true,
		palette = v5.bottomPalette,
		colorTitle = v5.bottomColorTitle
	}

	table.insert(Looks.TOPS, formatted)
	table.insert(Looks.BOTTOMS, formatted2)
	v4[v5.key] = { top = formatted, bottom = formatted2 }
end

Looks.PIXEL_PARTS = {
	{
		id = "top_crescent",
		category = "top",
		name = "Crescent Blazer",
		order = 8.3,
		palette = "set",
		colorTitle = "Trim color",
		colorGroup = "crescent"
	},
	{
		id = "bottom_crescentskirt",
		category = "bottom",
		name = "Crescent Skirt",
		order = 8.3,
		palette = "set",
		colorTitle = "Trim color",
		colorGroup = "crescent"
	},
	{
		id = "bottom_crescentpants",
		category = "bottom",
		name = "Crescent Pants",
		order = 8.4,
		palette = "set",
		colorTitle = "Trim color",
		colorGroup = "crescent"
	},
	{
		id = "top_knit",
		category = "top",
		name = "Knit Sweater",
		order = 8.5,
		palette = "set",
		colorTitle = "Sweater color"
	},
	{ id = "bottom_snowpants", category = "bottom", name = "Snow Pants", order = 8.5 },
	{ id = "top_frostmage", category = "top", name = "Frost Mage Robe", order = 8.6 },
	{ id = "bottom_frostmage", category = "bottom", name = "Frost Mage Pants", order = 8.6 },
	{ id = "top_santa", category = "top", name = "Santa Coat", order = 8.7 },
	{ id = "bottom_santapants", category = "bottom", name = "Santa Pants", order = 8.7 },
	{ id = "bottom_santaskirt", category = "bottom", name = "Santa Skirt", order = 8.8 },
	{
		id = "dress_maid",
		category = "top",
		covers = "bottom",
		name = "Maid Dress",
		order = 8.9,
		palette = "set",
		colorTitle = "Trim color",
		colorGroup = "maid"
	}
}

for _, v5 in Looks.PIXEL_PARTS do
	Looks.PARTS[v5.id] = {
		category = v5.category,
		name = v5.name,
		key = string.gsub(v5.id, "^[a-z]+_", ""),
		order = v5.order,
		pixelOnly = true,
		palette = v5.palette,
		colorTitle = v5.colorTitle,
		colorGroup = v5.colorGroup,
		covers = v5.covers,
		soon = v5.soon
	}
	local v6

	if v5.category == "top" then
		v6 = Looks.TOPS
	else
		v6 = Looks.BOTTOMS
	end

	table.insert(v6, v5.id)
end

for _, list in { Looks.TOPS, Looks.BOTTOMS } do
	table.sort(list, function(a, b): boolean
		return Looks.PARTS[a].order < Looks.PARTS[b].order
	end)
end

Looks.DEFAULT = {
	hair = "hair_ponytail",
	hairColor = Looks.HAIR_COLORS[1].color,
	face = "face_basic",
	outfit = "outfit_jacket",
	top = "top_jacket",
	bottom = "bottom_jacket",
	boots = "boots_combat"
}

Looks.HAIRS = {
	hair_fluffy = {
		category = "hair",
		name = "Fluffy Curls",
		order = 6.1,
		tint = true,
		oldHair = "hair_short"
	},
	hair_shaggy = {
		category = "hair",
		name = "Shaggy",
		order = 6.2,
		tint = true,
		oldHair = "hair_wolf"
	},
	hair_messy = {
		category = "hair",
		name = "Messy Short",
		order = 6.3,
		tint = true,
		oldHair = "hair_spiky"
	},
	hair_swept = {
		category = "hair",
		name = "Swept Spikes",
		order = 8.1,
		tint = true,
		oldHair = "hair_spiky",
		description = "Spiky hair swept back like a hero."
	},
	hair_waves = {
		category = "hair",
		name = "Long Waves",
		order = 8.2,
		tint = true,
		oldHair = "hair_long",
		description = "Big wavy hair down to your waist."
	},
	hair_shadowbangs = {
		category = "hair",
		name = "Shadow Bangs",
		order = 8.3,
		tint = true,
		oldHair = "hair_short",
		description = "Long bangs with a mysterious shadow. Sold by the Mystery Merchant."
	}
}

Looks.PIXEL_ITEMS = {
	shoes_everyday = {
		category = "boots",
		name = "White Sneakers",
		order = 4.1,
		oldItem = "shoes_hightop"
	},
	shoes_track = { category = "boots", name = "Runners", order = 4.2, oldItem = "shoes_hightop" },
	shoes_tabi = { category = "boots", name = "Tabi Boots", order = 100, oldItem = "boots_combat" },
	boots_shinobi = {
		category = "boots",
		name = "Shadow Tabi",
		order = 101,
		oldItem = "boots_combat"
	},
	hat_ninjamask = { category = "hat", name = "Ninja Mask", order = 100 },
	hat_cat = { category = "hat", name = "Napping Cat", order = 102, nameLift = 4 },
	hat_paw_beanie = {
		category = "hat",
		name = "Paw Beanie",
		order = 103,
		nameLift = 3,
		description = "A cozy beanie with paw ears. From the Pet Book."
	},
	hat_night_cap = {
		category = "hat",
		name = "Night Cap",
		order = 104,
		nameLift = 1,
		description = "A sleepy moon night cap. From the Pet Book."
	},
	hat_dojo_band = {
		category = "hat",
		name = "Dojo Headband",
		order = 105,
		description = "A thick dojo headband. From the Pet Book."
	},
	hat_earmuffs = {
		category = "hat",
		name = "Earmuffs",
		order = 105.5,
		description = "Fluffy winter earmuffs. From the Pet Book."
	},
	boots_racer = {
		category = "boots",
		name = "Racer Boots",
		order = 9.1,
		oldItem = "boots_combat",
		palette = "set",
		colorTitle = "Boots color"
	},
	boots_idol = {
		category = "boots",
		name = "Idol Boots",
		order = 9.2,
		oldItem = "boots_long",
		palette = "set",
		colorTitle = "Boots color"
	},
	shoes_crescentboots = {
		category = "boots",
		name = "Crescent Boots",
		order = 9.3,
		oldItem = "boots_combat",
		palette = "set",
		colorTitle = "Laces color",
		colorGroup = "crescent",
		description = "Shiny black boots with white laces."
	},
	hat_crescentberet = {
		category = "hat",
		name = "Crescent Beret",
		order = 106,
		nameLift = 3,
		palette = "cloth",
		colorTitle = "Trim color",
		colorGroup = "crescent",
		description = "A big black beret with a crescent moon badge."
	},
	hat_devilhorns = {
		category = "hat",
		name = "Little Devil Horns",
		order = 107,
		nameLift = 0,
		palette = "cloth",
		colorTitle = "Horns color",
		description = "Small, chunky devil horns that glow."
	},
	hat_bunnyears = {
		category = "hat",
		name = "Bunny Ears",
		order = 107.5,
		nameLift = 3,
		palette = "hair",
		colorTitle = "Ears color",
		description = "Fluffy bunny ears. A thank-you gift for your first Robux purchase."
	},
	hat_frostmage = {
		category = "hat",
		name = "Frost Mage Hat",
		order = 108,
		nameLift = 2,
		palette = "cloth",
		colorTitle = "Hat color",
		description = "A tall wizard hat with frosty trim."
	},
	hat_trapper = {
		category = "hat",
		name = "Trapper Hat",
		order = 109,
		nameLift = 0,
		palette = "cloth",
		colorTitle = "Hat color",
		description = "A cozy fur hat with warm ear flaps."
	},
	hat_santa = {
		category = "hat",
		name = "Santa Hat",
		order = 110,
		nameLift = 0,
		description = "A red Santa hat with a fluffy white pom-pom."
	},
	hat_reindeer = {
		category = "hat",
		name = "Reindeer Antlers",
		order = 111,
		nameLift = 3,
		description = "Fuzzy reindeer antlers for the holidays. Reach step 400 in the Gift Tower."
	},
	hat_travelerhat = {
		category = "hat",
		name = "Traveler's Hat",
		order = 112,
		nameLift = 0,
		colorGroup = "traveler",
		description = "A wide straw hat from far away. Sold by the Mystery Merchant."
	},
	hat_maidband = {
		category = "hat",
		name = "Maid Ribbon",
		order = 113,
		nameLift = 0,
		palette = "cloth",
		colorTitle = "Lace color",
		colorGroup = "maid",
		description = "A maid ribbon with white lace. Sold by the Mystery Merchant."
	},
	hat_towercrown = {
		category = "hat",
		name = "Tower Crown",
		order = 114,
		nameLift = 0,
		description = "A tiny crown for the Gift Tower Top 10."
	},
	hat_towercrown_gold = {
		category = "hat",
		name = "Gold Tower Crown",
		order = 113.9,
		nameLift = 0,
		description = "A tiny gold crown for the Gift Tower Top 3."
	},
	boots_santa = {
		category = "boots",
		name = "Santa Boots",
		order = 9.5,
		oldItem = "boots_long",
		description = "Shiny black boots with white fur trim."
	},
	boots_snow = {
		category = "boots",
		name = "Snow Boots",
		order = 9.4,
		oldItem = "boots_combat",
		palette = "set",
		colorTitle = "Boots color",
		description = "Puffy boots for deep snow."
	},
	hat_bandana = {
		category = "hat",
		name = "Bandana",
		order = 3.1,
		palette = "cloth",
		colorTitle = "Bandana color",
		description = "A thick headband with a big knot."
	},
	hat_police = {
		category = "hat",
		name = "Police Cap",
		order = 3.2,
		oldItem = "hat_cap",
		description = "On duty! Goes great with the Police Shirt."
	},
	face_wink = {
		category = "face",
		name = "Eyepatch",
		order = 11,
		oldItem = "face_cocky",
		description = "A tough eyepatch for a brave survivor."
	},
	face_dreamy = {
		category = "face",
		name = "Sleepy",
		order = 12,
		oldItem = "face_gentle",
		description = "Sleepy eyes that can barely stay open."
	}
}

Looks.ITEM_COLORS = {
	shoes_hightop = { palette = "set", colorTitle = "Shoes color", late = true },
	boots_rain = { palette = "set", colorTitle = "Boots color", late = true }
}

for k, v5 in Looks.ITEM_COLORS do
	local item = CharacterParts.items[k]

	if not item then
		continue
	end

	item.palette = item.palette or v5.palette
	item.colorTitle = item.colorTitle or v5.colorTitle
end

Looks.HAT_RECOLOR = {
	hat_paw_beanie = { palette = "cloth", colorTitle = "Beanie color" },
	hat_night_cap = { palette = "cloth", colorTitle = "Cap color" },
	hat_dojo_band = { palette = "cloth", colorTitle = "Headband color" },
	hat_cap = { palette = "cloth", colorTitle = "Cap color", late = true },
	hat_beanie = { palette = "cloth", colorTitle = "Beanie color", late = true },
	hat_trapper = { palette = "cloth", colorTitle = "Hat color" },
	hat_frostmage = { palette = "cloth", colorTitle = "Hat color" },
	hat_earmuffs = { palette = "cloth", colorTitle = "Earmuffs color" },
	hat_bunnyears = { palette = "hair", colorTitle = "Ears color" },
	hat_travelerhat = { palette = "cloth", colorTitle = "Hat color", late = true }
}

for k, v5 in Looks.HAT_RECOLOR do
	local v6 = CharacterParts.items[k] or Looks.PIXEL_ITEMS[k]

	if v6 then
		v6.colorTitle = v6.colorTitle or v5.colorTitle
	end
end

Looks.HAT_HIDE_HAIR = {
	hat_towercrown = {
		["*"] = { "ahoge" },
		hair_spiky = {},
		hair_halfup = {},
		hair_twintails = {}
	},
	hat_towercrown_gold = {
		["*"] = { "ahoge" },
		hair_spiky = {},
		hair_halfup = {},
		hair_twintails = {}
	}
}

function Looks.hiddenHair(value, value2)
	local v5

	if typeof(value) == "string" then
		v5 = Looks.HAT_HIDE_HAIR[value]
	else
		v5 = false
	end

	if not v5 then
		return nil
	end

	local v6 = typeof(value2) == "string" and v5[value2] or v5["*"]

	if not v6 then
		return nil
	end

	local result = {}

	for _, v7 in v6 do
		result[v7] = true
	end

	return result
end

local v5 = nil
function Looks.bookOn()
	if v5 then
		return v5.bookOn()
	end

	local success, pets = pcall(require, script.Parent.Defs.Pets)

	if not success then
		return false
	end

	v5 = pets

	return v5.bookOn()
end

local v6 = nil

function Looks.faceGearGated(value: string?): boolean
	return typeof(value) == "string" and not Looks.faceGearOn() and Looks.FACE_GEAR[value] ~= nil
end

function Looks.shownItem(value: string?)
	if typeof(value) ~= "string" then
		return true
	end

	if Looks.FACE_GEAR[value] and not Looks.faceGearOn() then
		return false
	end

	if not v6 then
		local success, costumes = pcall(require, script.Parent.Defs.Costumes)

		if not success then
			return true
		end

		v6 = costumes
	end

	local item = v6.items[value]
	return not (item and item.book) or Looks.bookOn()
end

function Looks.nameLift(p, flag: boolean?)
	local v7 = p and Looks.shownItem(p.hat) and Looks.PIXEL_ITEMS[p.hat]
	local v8 = flag and p and p.effect and Looks.EXTRAS[p.effect]
	return (math.max(v7 and v7.nameLift or 0, v8 and v8.nameLift or 0))
end

Looks.EXTRAS = {
	tail_fox = {
		category = "extra",
		name = "Fox Tail",
		order = 2,
		description = "A fluffy tail in your hair color."
	},
	wings_bat = {
		category = "extra",
		name = "Demon Wings",
		order = 3,
		description = "Dark demon wings that flap as you walk."
	},
	wings_angel = {
		category = "extra",
		name = "Angel Wings",
		order = 4,
		description = "Soft white feathers with sky-blue tips."
	},
	wings_butterfly = {
		category = "extra",
		name = "Butterfly Wings",
		order = 5,
		description = "Bright wings that gently flutter."
	},
	wings_mini_angel = {
		category = "extra",
		overHair = true,
		name = "Maid Wings",
		order = 5.5,
		description = "Little white wings. Sold by the Mystery Merchant."
	},
	wings_ice_crystal = {
		category = "extra",
		name = "Ice Crystal Wings",
		order = 5.7,
		description = "Glittering wings of ice. Reach step 200 in the Gift Tower (Hard)."
	},
	cape_crescent = {
		category = "cape",
		palette = "set",
		colorTitle = "Trim color",
		colorGroup = "crescent",
		name = "Crescent Cape",
		order = 6,
		description = "A long black academy cape with a white trim."
	},
	cape_holiday = {
		category = "cape",
		name = "Holiday Cape",
		order = 7,
		description = "A cozy holiday cape with snowy trim. From the Holiday Crate."
	},
	fx_sparkles = {
		category = "effect",
		name = "Sparkles",
		order = 1,
		description = "Tiny stars twinkle around you."
	},
	fx_blizzard = {
		category = "effect",
		name = "Blizzard",
		order = 9,
		description = "Snowflakes drift softly around you. Reach step 400 in the Gift Tower (Hard)."
	},
	fx_hearts = {
		category = "effect",
		name = "Hearts",
		order = 2,
		description = "Little hearts float up beside you."
	},
	fx_snow = {
		category = "effect",
		name = "Snow Flurry",
		order = 3,
		description = "Snowflakes drift down over your head."
	},
	fx_gold_stars = {
		category = "effect",
		name = "Gold Stars",
		order = 4,
		description = "Gold stars twinkle around you as shooting stars zip by."
	},
	fx_buddy_sparks = {
		category = "effect",
		name = "Buddy Sparks",
		order = 5,
		description = "Friendship sparks pop around you. Earned by playing with a friend you invited."
	},
	fx_paw_prints = {
		category = "trail",
		name = "Paw Prints",
		order = 1,
		palette = "paw",
		colorTitle = "Paw color",
		description = "Little paw prints follow your steps. From the Pet Book."
	},
	fx_neon_steps = {
		category = "trail",
		name = "Neon Steps",
		order = 2,
		description = "Leave glowing neon footprints as you walk."
	},
	fx_snow_steps = {
		category = "trail",
		name = "Snow Steps",
		order = 3,
		description = "Leave snowy footprints as you walk. From the Pet Book."
	},
	fx_moonlight = {
		category = "effect",
		name = "Moonlight",
		order = 7,
		description = "Silver stars and a crescent moon glow around you. From the Pet Book."
	},
	fx_flower_steps = {
		category = "trail",
		name = "Flower Steps",
		order = 4,
		description = "Little flowers bloom where you walk."
	},
	fx_star_halo = {
		category = "effect",
		name = "Star Halo",
		order = 8,
		description = "A ring of stars spins behind your head.",
		nameLift = 12
	}
}

Looks.FACE_GEAR = {
	fg_round = {
		category = "faceGear",
		name = "Round Glasses",
		order = 1,
		palette = "color",
		colorTitle = "Frame color",
		description = "Round glasses for a smart survivor."
	},
	fg_sun = {
		category = "faceGear",
		name = "Sunglasses",
		order = 2,
		palette = "lens",
		colorTitle = "Lens color",
		description = "Too cool for the zombie apocalypse."
	},
	fg_sqtint = {
		category = "faceGear",
		name = "Tinted Shades",
		order = 3,
		palette = "tint",
		colorTitle = "Lens color",
		lensTransparency = 0.5,
		description = "Square shades with see-through colored lenses."
	},
	fg_visor = {
		category = "faceGear",
		name = "Neon Visor",
		order = 4,
		palette = "neon",
		colorTitle = "Light color",
		description = "A glowing neon visor across the eyes."
	},
	fg_santaspecs = {
		category = "faceGear",
		name = "Santa Specs",
		order = 5,
		description = "Gold half-moon reading glasses, just like Santa's. From the Holiday Crate."
	},
	fg_scanner = {
		category = "faceGear",
		name = "Survivor Scanner",
		order = 6,
		palette = "neon",
		colorTitle = "Lens color",
		lensTransparency = 0.5,
		description = "A survivor's eye scanner. Earned in the 7-Day Quest."
	}
}

Looks.FACE_GEAR_LATER = {
	fg_square = {
		category = "faceGear",
		name = "Square Frames",
		order = 4,
		palette = "color",
		colorTitle = "Frame color",
		description = "Bold square frames for a sharp survivor."
	},
	fg_cateye = {
		category = "faceGear",
		name = "Cat-Eye Glasses",
		order = 5,
		palette = "color",
		colorTitle = "Frame color",
		description = "Glasses with cute pointy corners."
	},
	fg_star = {
		category = "faceGear",
		name = "Star Glasses",
		order = 6,
		palette = "color",
		colorTitle = "Frame color",
		description = "Star-shaped glasses for a party survivor."
	},
	fg_heart = {
		category = "faceGear",
		name = "Heart Glasses",
		order = 7,
		palette = "color",
		colorTitle = "Frame color",
		description = "Heart-shaped glasses full of love."
	},
	fg_tinted = {
		category = "faceGear",
		name = "Tinted Round",
		order = 8,
		palette = "tint",
		colorTitle = "Lens color",
		description = "Round glasses with bright colored lenses."
	},
	fg_bandaid = {
		category = "faceGear",
		name = "Cheek Bandage",
		order = 9,
		description = "A bandage on the cheek. Tough day out there."
	},
	fg_goggles = {
		category = "faceGear",
		name = "Pilot Goggles",
		order = 10,
		palette = "color",
		colorTitle = "Strap color",
		description = "Round pilot goggles with a sturdy strap."
	},
	fg_monocle = {
		category = "faceGear",
		name = "Gold Monocle",
		order = 11,
		description = "A fancy gold monocle on a chain."
	}
}

Looks.extrasReleased = true

function Looks.extrasOn(p)
	if RunService:IsStudio() and Workspace:GetAttribute("ExtrasOff") == true then
		return false
	end

	local extrasReleased = Looks.extrasReleased

	if not extrasReleased then
		if p == nil then
			return false
		end

		return (Admins.canCheat(p))
	end

	return extrasReleased
end

function Looks.item(p: string?)
	local v7

	if not p then
		return v7
	end

	v7 = CharacterParts.items[p] or Looks.HAIRS[p] or Looks.PIXEL_ITEMS[p] or Looks.EXTRAS[p]
	return v7 or Looks.FACE_GEAR[p]
end

local function eyeColorNamed(p: string) -- 1 equivalent call inferred from this helper
	for _, v7 in Looks.EYE_COLORS do
		if v7.name == p then
			return v7.color
		end
	end

	return nil
end

Looks.STARTER = {
	hair = "hair_spiky",
	hairColor = Looks.HAIR_COLORS[1].color,
	face = "face_sassy",
	eyeColor = eyeColorNamed("Black"), -- inferred equivalent call
	outfit = "outfit_tactical",
	top = "top_tactical",
	bottom = "bottom_tactical",
	boots = "boots_combat"
}

function Looks.splitOutfit(p: string?)
	local v7 = p and v3[p]

	if v7 then
		return v7.top, v7.bottom
	end

	return Looks.DEFAULT.top, Looks.DEFAULT.bottom
end

function Looks:wear(p: string, p2)
	self[p] = p2

	if p == "outfit" then
		local splitOutfit, bottom = Looks.splitOutfit(p2)
		self.top = splitOutfit
		self.bottom = bottom
	end

	return self
end

function Looks.setParts(value: string?)
	local v7

	if typeof(value) == "string" then
		v7 = v3[`outfit_{value}`] or v4[value]
	else
		v7 = false
	end

	if v7 then
		return v7.top, v7.bottom
	end

	return nil, nil
end

local function nearestColor(data, items)
	if typeof(data) ~= "Color3" then
		return nil
	end

	local r = data.R
	local g = data.G
	local b = data.B

	if r ~= r or g ~= g or b ~= b then
		return nil
	end

	local v7 = 1e999
	local v8 = nil

	for _, item in items do
		local color = item.color
		local v9 = (color.R - r) ^ 2 + (color.G - g) ^ 2 + (color.B - b) ^ 2

		if not (v9 < v7) then
			continue
		end

		v8 = color
		v7 = v9
	end

	return v8
end

function Looks.sanitize(data)
	if typeof(data) ~= "table" then
		return table.clone(Looks.DEFAULT)
	end

	local result = {}

	for _, v7 in Looks.SLOTS do
		local v8 = data[v7]
		local v9

		if typeof(v8) == "string" then
			v9 = Looks.item(v8)
		end

		if
			v9
			and v9.category == v7
			and not v9.reaction
			and (v7 ~= "trail" or Looks.trailOn())
			and (v7 ~= "faceGear" or Looks.faceGearOn())
		then
			result[v7] = v8
		elseif v8 ~= nil or not Looks.OPTIONAL[v7] then
			result[v7] = Looks.DEFAULT[v7]
		end
	end

	local splitOutfit, v7 = Looks.splitOutfit(result.outfit)

	for _, v8 in { "top", "bottom" } do
		local v9 = data[v8]
		local v10

		if typeof(v9) == "string" then
			v10 = Looks.PARTS[v9]
		end

		if v10 and v10.category == v8 then
			result[v8] = v9
		else
			local v11 = if v8 == "top" then splitOutfit else v7
			result[v8] = v11
		end
	end

	result.hairColor = nearestColor(data.hairColor, Looks.HAIR_COLORS) or Looks.DEFAULT.hairColor

	result.skinColor = nearestColor(data.skinColor, Looks.SKIN_TONES)
	result.eyeColor = nearestColor(data.eyeColor, Looks.EYE_COLORS)

	result.hatColor = nearestColor(data.hatColor, clone)

	result.topColor = nearestColor(data.topColor, Looks.TOP_COLORS)

	result.bottomColor = nearestColor(data.bottomColor, Looks.TOP_COLORS)

	result.bootsColor = nearestColor(data.bootsColor, Looks.TOP_COLORS)

	result.trailColor = nearestColor(data.trailColor, Looks.TOP_COLORS)

	result.faceGearColor = nearestColor(data.faceGearColor, Looks.faceGearPalette(result.faceGear) or clone2)

	if Looks.freeColorsOn() then
		for k in Looks.FREE_SLOTS do
			result[k] = Looks.colorFor(k, data[k], result)
		end

		result.hairColor = result.hairColor or Looks.DEFAULT.hairColor
	end

	if not Looks.faceGearPalette(result.faceGear) then
		result.faceGearColor = nil
	end

	if not Looks.capePalette(result.cape) then
		result.capeColor = nil
		return result
	end

	if not Looks.freeColorsOn() then
		result.capeColor = nearestColor(data.capeColor, Looks.TOP_COLORS)
	end

	return result
end

function Looks:syncParts(p, flag: boolean)
	local v7 = p or Looks.DEFAULT

	if flag then
		if self.top == v7.top then
			self.outfit = v7.outfit
			return self
		end

		local v8 = Looks.PARTS[self.top]
		self.outfit = v8 and v8.outfit or v7.outfit
		return self
	elseif self.outfit == v7.outfit then
		local top = v7.top or self.top
		local bottom = v7.bottom or self.bottom
		self.top = top
		self.bottom = bottom

		return self
	else
		local splitOutfit, bottom = Looks.splitOutfit(self.outfit)
		self.top = splitOutfit
		self.bottom = bottom
		return self
	end
end

function Looks.hatPalette(p: string?)
	local item = Looks.item(p)

	if not item or item.category ~= "hat" then
		return nil
	end

	if item.palette then
		return Looks.HAT_PALETTES[item.palette]
	end

	local v7 = p and Looks.HAT_RECOLOR[p]

	if v7 and Looks.bookOn() then
		return Looks.HAT_PALETTES[v7.palette]
	end

	return nil
end

function Looks.trailOn()
	return Looks.bookOn()
end

function Looks.trailPalette(p: string?)
	local v7 = p and Looks.EXTRAS[p]

	if not v7 or v7.category ~= "trail" or not v7.palette then
		return nil
	end

	if Looks.trailOn() then
		return Looks.TRAIL_PALETTES[v7.palette]
	end

	return nil
end

function Looks.faceGearPalette(p: string?)
	local v7 = p and Looks.FACE_GEAR[p]

	if v7 and v7.palette and Looks.faceGearOn() then
		return Looks.FACE_GEAR_PALETTES[v7.palette]
	end

	return nil
end

function Looks.maskTransparency(p: string?, p2: string?)
	local v7 = p and Looks.FACE_GEAR[p]

	if v7 and v7.lensTransparency and v7.palette and p2 == "fg" .. v7.palette then
		return v7.lensTransparency
	end

	return 0
end

local v7 = {
	hat = "hatColor",
	top = "topColor",
	bottom = "bottomColor",
	boots = "bootsColor",
	cape = "capeColor"
}
function Looks.freshColor(p: string, value, value2)
	local v8 = v7[p]

	if not v8 or value == value2 then
		return nil
	end

	local function group(value3) -- 2 equivalent calls inferred from this helper
		local v9

		if typeof(value3) == "string" then
			v9 = Looks.item(value3) or Looks.PARTS[value3]
		end

		return v9 and v9.colorGroup or nil
	end

	local v9 = group(value) -- inferred equivalent call

	if v9 and v9 ~= group(value2) then -- inferred equivalent call
		return v8
	end

	return nil
end

function Looks.capePalette(p: string?)
	local v8 = p and Looks.EXTRAS[p]
	return v8 and v8.category == "cape" and v8.palette and Looks.CAPE_PALETTES[v8.palette] or nil
end

function Looks.bootsPalette(p: string?)
	local item = Looks.item(p)
	return item and item.category == "boots" and item.palette and Looks.BOOTS_PALETTES[item.palette] or nil
end

function Looks.topPalette(p: string?)
	local v8 = p and Looks.PARTS[p]
	return v8 and v8.category == "top" and v8.palette and Looks.TOP_PALETTES[v8.palette] or nil
end

function Looks.covers(value)
	local v8 = typeof(value) == "string" and Looks.PARTS[value] or nil
	return v8 and v8.covers or nil
end

function Looks.wornBottom(p)
	if typeof(p) ~= "table" then
		return nil
	end

	return if Looks.covers(p.top) == "bottom" then p.top else p.bottom
end

function Looks.slotOf(value)
	if typeof(value) ~= "string" then
		return nil
	end

	local v8 = Looks.item(value) or Looks.PARTS[value]
	return v8 and v8.category or nil
end

function Looks.bottomPalette(p: string?)
	local v8 = p and Looks.PARTS[p]
	return v8 and v8.category == "bottom" and v8.palette and Looks.BOTTOM_PALETTES[v8.palette] or nil
end

return Looks