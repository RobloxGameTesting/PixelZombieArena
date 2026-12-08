local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Aura = require(script.Parent.Aura)
local CharacterBake = require(script.Parent.CharacterBake)
local Glow = require(script.Parent.Glow)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Recoil = require(script.Parent.Recoil)
local Sprites = require(script.Parent.Sprites)
local Pool = require(script.Parent.Parent.Util.Pool)
local udim = UDim2.fromOffset(-100000, -100000)

local color = Color3.new(1, 1, 1)

local v = {
	body = 0,
	feet = {
		{ 0, 0 },
		{ 0, 0 }
	},
	hands = { 0, 0 }
}

local v2 = {
	wings_angel = Color3.fromRGB(110, 175, 255),
	wings_bat = Color3.fromRGB(255, 70, 90),
	wings_ice_crystal = Color3.fromRGB(150, 220, 255)
}

local v3 = {
	fx_gold_stars = Color3.fromRGB(255, 214, 90),
	fx_sparkles = Color3.fromRGB(255, 240, 180),
	fx_hearts = Color3.fromRGB(255, 110, 170),
	fx_snow = Color3.fromRGB(180, 225, 255),
	fx_blizzard = Color3.fromRGB(190, 230, 255),
	fx_buddy_sparks = Color3.fromRGB(140, 230, 220),
	fx_moonlight = Color3.fromRGB(200, 214, 255),
	fx_star_halo = Color3.fromRGB(255, 220, 120)
}

local isStudio = RunService:IsStudio()

local v4 = {
	skin = Looks.SKIN_TONES,
	hair = Looks.HAIR_COLORS,
	eye = Looks.EYE_COLORS,
	hat = Looks.HAT_COLORS,
	fur = Looks.HAIR_COLORS,
	top = Looks.TOP_COLORS,
	bottom = Looks.TOP_COLORS,
	boots = Looks.TOP_COLORS,
	cape = Looks.TOP_COLORS,
	fgcolor = Looks.TOP_COLORS,
	fglens = Looks.LENS_COLORS,
	fgtint = Looks.TINT_COLORS,
	fgneon = Looks.NEON_COLORS
}

local function nearestName(data, items)
	if typeof(data) ~= "Color3" or not items then
		return nil
	end

	local v5 = 1e999
	local name = nil

	for _, item in items do
		local color2 = item.color
		local v6 = (color2.R - data.R) ^ 2 + (color2.G - data.G) ^ 2 + (color2.B - data.B) ^ 2

		if not (v6 < v5) then
			continue
		end

		name = item.name
		v5 = v6
	end

	return name
end

local function listOf(data, p: string)
	return data[p]
		or p == "hat" and data.hair
		or p == "fur" and (data.hat or data.hair)
		or p == "bottom" and data.top
		or p == "boots" and data.top
		or p == "cape" and data.top
		or nil
end

local function stepsOf(palettes, p: string, p2) -- 2 equivalent calls inferred from this helper
	if p ~= "fur" then
		return p2 and p2.steps
	end

	local fur = palettes.fur
	return fur and fur.steps or palettes.hat and palettes.hat.steps
end

local function byte(value: number) -- 9 equivalent calls inferred from this helper
	return (math.round(math.clamp(value, 0, 1) * 255))
end

local function exactName(data: Color3, options)
	local v5 = byte(data.R) -- inferred equivalent call
	local v6 = byte(data.G) -- inferred equivalent call
	local v7 = byte(data.B) -- inferred equivalent call

	for _, v8 in options or {} do
		local color2 = v8.color

		if
			math.abs(byte(color2.R) - v5) <= 1 -- inferred equivalent call
			and math.abs(byte(color2.G) - v6) <= 1 -- inferred equivalent call
			and math.abs(byte(color2.B) - v7) <= 1 -- inferred equivalent call
		then
			return v8.name
		end
	end

	return nil
end

local object = setmetatable({}, { __mode = "k" })

local function freeRow(palettes, p: string, p2, items, data: Color3)
	local v5 = object[palettes]

	if not v5 then
		v5 = { count = 0, rows = {} }
		object[palettes] = v5
	end

	local formatted = `{p}|{data:ToHex()}`
	local row = v5.rows[formatted]

	if row then
		return row
	end

	local result = {}
	local v6 = Looks.NEON_HEX[p]
	local v7 = p == "fgneon"
	local sat

	if typeof(p2.sat) == "table" then
		sat = p2.sat
	end

	local clampRange = Looks.clampRange(data, Looks.FREE_RANGE[1], Looks.FREE_RANGE[2])
	local clampRange2 = Looks.clampRange(data, Looks.NEON_RANGE[1], Looks.NEON_RANGE[2])

	local clampRange3 = Looks.clampRange(data, Looks.LENS_RANGE[1], Looks.LENS_RANGE[2])
	local clampRange4 = Looks.clampRange(data, Looks.TINT_RANGE[1], Looks.TINT_RANGE[2])

	for k, item in items do
		local v8

		if v7 or v6 and v6[k] then
			v8 = clampRange2
		elseif p == "fglens" then
			v8 = clampRange3
		else
			v8 = if p == "fgtint" then clampRange4 else clampRange
		end

		local v9 = v8 and Looks.ramp(v8, item, sat and sat[k])

		if typeof(k) == "string" and v9 then
			result[k] = { byte(v9.R), byte(v9.G), byte(v9.B) } -- inferred equivalent call
		end
	end

	local v8 = p2[nearestName(data, v4[p]) or ""]

	if typeof(v8) == "table" then
		for k, v9 in v8 do
			if result[k] == nil then
				result[k] = v9
			end
		end
	end

	if v5.count >= 256 then
		v5.count = 0
		v5.rows = {}
	end

	v5.count += 1
	v5.rows[formatted] = result
	return result
end

local function baseRows(p, p2: string, data)
	local palettes = p and p.data and p.data.palettes or {}
	local v5 = palettes[p2]
		or p2 == "hat" and palettes.hair
		or p2 == "fur" and (palettes.hat or palettes.hair)
		or p2 == "bottom" and palettes.top
		or p2 == "boots" and palettes.top

	if not v5 then
		if p2 == "cape" then
			v5 = palettes.top or nil
		else
			v5 = nil
		end
	end

	local v6 = v4[p2]

	if not v5 or typeof(data) ~= "Color3" then
		return nil
	end

	if Looks.freeColorsOn() and p2 ~= "skin" then
		local r = data.R
		local g = data.G
		local b = data.B

		if r ~= r or g ~= g or b ~= b then
			return nil
		end

		local v7 = exactName(data, v6)

		if v7 and v5[v7] then
			return v5[v7]
		end

		local v8 = stepsOf(palettes, p2, v5) -- inferred equivalent call

		if typeof(v8) == "table" and next(v8) ~= nil then
			return freeRow(palettes, p2, v5, v8, data)
		end

		local v9 = nearestName(data, v6)

		if v9 then
			return v5[v9]
		end

		return nil
	else
		local v7 = nearestName(data, v6)

		if v7 then
			return v5[v7]
		end

		return nil
	end
end

local colorsByName = {}
local v5 = {
	idle = { v },
	walk = { v },
	sit = {
		body = 2,
		legs = { 3, 1 }
	},
	lie = { lift = 9 }
}
local v6 = { idle = 4, walk = 7 }

local v7 = {
	near = {
		pivot = { 25, 34 },
		r = 6
	},
	far = {
		pivot = { 19, 34 },
		r = 4
	},
	upBehind = -35
}
local v8 = { 22, 42 }
local v9 = {
	"extra",
	"hairBack",
	"handFar",
	"bottomLegFar",
	"shoesFar",
	"bottomLegNear",
	"shoesNear",
	"bottomUpper",
	"top",
	"head",
	"expr",
	"hairFront",
	"ahoge",
	"hat",
	"handNear"
}

local v10 = {
	hair = "hair_wolf",
	face = "face_basic",
	top = "top_hoodie",
	bottom = "bottom_shorts",
	shoes = "shoes_boots"
}

local v11 = {
	wings = {
		walk = { 0, -1, 0, -1 }
	},
	tail = {
		walk = { 0, -1, 0, -1 },
		idle = { 0, -1, 0, -1 }
	},
	cape = {
		walk = { 0, -1, 0, -1 }
	}
}

local v12 = {
	skin = "skinColor",
	hair = "hairColor",
	eye = "eyeColor",
	hat = "hatColor",
	fur = "hairColor",
	top = "topColor",
	bottom = "bottomColor",
	boots = "bootsColor",
	cape = "capeColor",
	fgcolor = "faceGearColor",
	fglens = "faceGearColor",
	fgtint = "faceGearColor",
	fgneon = "faceGearColor"
}
local v13 = { 0, 1, 0, 1 }

local v14 = {
	extraOver = "extra",
	extra = "extra",
	cape = "cape",
	hairBack = "back",
	handFar = "handFar",
	bottomLegFar = "legFar",
	shoesFar = "legFar",
	bottomLegNear = "legNear",
	shoesNear = "legNear",
	ahoge = "ahoge",
	handNear = "handNear",
	gun = "gun",
	gunFar = "gun"
}

local v15 = {
	head = true,
	expr = true,
	hairFront = true,
	hairBack = true,
	ahoge = true,
	hat = true,
	faceOver = true,
	faceHat = true,
	faceGear = true
}
local v16 = { 0.3, 1.7, 2.4 }

local v17 = {
	hat_devilhorns = { value = 0.95, saturation = 0.85 }
}
local v18 = {
	fx_moonlight = { y = -1, w = 50, h = 16, fade = 0.12 },
	fx_star_halo = { y = -28, w = 44, h = 44, fade = 0.1 }
}

for _, v19 in {
	Looks.HAIR_COLORS,
	Looks.HAT_COLORS,
	Looks.TOP_COLORS,
	Looks.EYE_COLORS,
	Looks.NEON_COLORS,
	Looks.LENS_COLORS,
	Looks.TINT_COLORS
} do
	for _, v20 in v19 or {} do
		if colorsByName[v20.name] == nil then
			colorsByName[v20.name] = v20.color
		end
	end
end

local object2 = setmetatable({}, { __mode = "k" })

local function paletteRows(sprites, p: string, data)
	local base = baseRows(sprites, p, data)

	if p == "skin" or typeof(data) ~= "Color3" or data.R ~= data.R then
		return base
	end

	local palettes = sprites and sprites.data and sprites.data.palettes or {}
	local v19 = palettes[p]
		or p == "hat" and palettes.hair
		or p == "fur" and (palettes.hat or palettes.hair)
		or p == "bottom" and palettes.top
		or p == "boots" and palettes.top

	if not v19 then
		if p == "cape" then
			v19 = palettes.top or nil
		else
			v19 = nil
		end
	end

	if not v19 then
		return base
	end

	local v20 = stepsOf(palettes, p, v19) -- inferred equivalent call
	local v21 = typeof(v20) ~= "table" and {} or v20

	local v22 = object2[palettes]

	if not v22 then
		v22 = { count = 0, rows = {} }
		object2[palettes] = v22
	end

	local formatted = `{p}|{data:ToHex()}`
	local row = v22.rows[formatted]

	if row and row.base == base then
		return row.row
	end

	local v23 = {}

	for k, hand in v19 do
		local v24 = colorsByName[k]

		if typeof(hand) == "table" and hand ~= base and v24 then
			table.insert(v23, {
				hand = hand,
				distance = (v24.R - data.R) ^ 2 + (v24.G - data.G) ^ 2 + (v24.B - data.B) ^ 2
			})
		end
	end

	table.sort(v23, function(a, b): boolean
		return a.distance < b.distance
	end)
	local v24 = nil

	for _, v25 in v23 do
		for k, v26 in v25.hand do
			if not (typeof(k) == "string" and v21[k] == nil and (base == nil or base[k] == nil) and (v24 == nil or v24[k] == nil)) then
				continue
			end

			v24 = v24 or table.clone(base or {})

			v24[k] = v26
		end
	end

	local row2 = v24 or base

	if v22.count >= 256 then
		v22.count = 0
		v22.rows = {}
	end

	v22.count += 1
	v22.rows[formatted] = { base = base, row = row2 }
	return row2
end

local function spriteName(p: string, p2: string)
	return `char_{p}_{p2}`
end

local function armIndex(data, p: number) -- 6 equivalent calls inferred from this helper
	return (math.clamp(math.round((math.clamp(math.deg(p), -90, 90) - data.from) / data.step), 0, data.count - 1))
end

local v19 = { [2] = true, [4] = true }

local v20 = {
	"hat",
	"faceGear",
	"hair",
	"top",
	"bottom",
	"shoes",
	"cape",
	"extra",
	"face"
}

local Character = {}
Character.__index = Character
Character.paletteRows = paletteRows
Character.baseRows = baseRows

Character.ARM_STYLES = { "outerGun", "inner", "outerHead" }
Character.armStyle = "outerGun"

Character.OUTER_SHOULDER = { x = 6, y = 3 }
Character.outerShoulder = table.clone(Character.OUTER_SHOULDER)

if RunService:IsStudio() and Players.LocalPlayer then
	local localPlayer = Players.LocalPlayer
	local function readShoulder()
		local outerShoulderX = localPlayer:GetAttribute("OuterShoulderX")
		local outerShoulderY = localPlayer:GetAttribute("OuterShoulderY")
		local v21

		if typeof(outerShoulderX) == "number" then
			v21 = math.round(outerShoulderX)
		else
			v21 = Character.OUTER_SHOULDER.x
		end

		local v22

		if typeof(outerShoulderY) == "number" then
			v22 = math.round(outerShoulderY)
		else
			v22 = Character.OUTER_SHOULDER.y
		end

		Character.outerShoulder = { x = v21, y = v22 }
	end
	readShoulder()
	localPlayer:GetAttributeChangedSignal("OuterShoulderX"):Connect(readShoulder)
	localPlayer:GetAttributeChangedSignal("OuterShoulderY"):Connect(readShoulder)
end

function Character.bind(p)
	return {
		new = function(p2, p3, _: number)
			return Character.create(p, p2, p3, true)
		end,
		newUi = function(p2, p3, p4: number, flag: boolean?)
			local ui = Character.create(p, p2, p3, true, true)
			ui:fitUi(p4, flag)
			return ui
		end,
		["walkPose"] = Character.walkPose,
		idlePose = Character.idlePose,
		sitPose = Character.sitPose,
		height = 40 * p.unit
	}
end

function Character.hasItem(object3, p: string, p2: string)
	local charItems = object3.data.charItems or {}

	if p == "top" then
		return object3:get(`char_top_{p2}`) ~= nil
	elseif p == "bottom" then
		return object3:get(`char_bottom_{p2}` .. "_upper") ~= nil
	elseif p == "hair" then
		return object3:get(`char_hair_{p2}` .. "_front") ~= nil
	elseif p == "face" then
		return object3:get(`char_face_{p2}`) ~= nil
	elseif p == "hat" then
		return object3:get(`char_hat_{p2}`) ~= nil
	end

	if p == "outfit" then
		local charItem = charItems[p2]

		return charItem ~= nil
			and (Character.hasItem(object3, "top", charItem.top or "") or Character.hasItem(object3, "bottom", charItem.bottom or ""))
	end

	if p == "boots" then
		return object3:get(`char_shoes_{p2}` .. "_near") ~= nil
	end

	if p == "extra" or p == "cape" then
		return object3:get(`char_extra_{p2}`) ~= nil
	end

	return p == "faceGear" and object3:get(`char_facegear_{p2}`) ~= nil
end

function Character.create(sprites, p, p2, flag: boolean?, flag2: boolean?)
	local object3 = setmetatable({}, Character)
	local data = sprites.data
	object3.sprites = sprites
	object3.unit = sprites.unit
	object3.poses = data.charPoses or v5
	object3.fps = data.charFps or v6
	object3.aimRings = data.charAim or v7
	object3.anchor = data.charAnchor or v8
	object3.facing = 1
	object3.pose = (object3.poses.idle or v5.idle)[1]
	object3.aimAngle = 0
	object3.kick = 0
	object3.kickHeavy = 1
	object3.recoilSquash = 0
	object3.lying = false
	object3.seated = false
	object3.hurt = false
	object3.lift = 0
	object3.tint = nil
	object3.expression = nil
	object3.nextBlink = os.clock() + 2.5
	object3.blinkUntil = 0
	object3.weaponKey = nil
	object3.bakeWanted = flag == true
	object3.bakeRetry = flag2 == true

	object3.twinkleOn = flag == true and flag2 ~= true
	object3.twinkleSeed = math.random() * 3
	object3.bakes = {}
	object3.bakeMembers = {}

	object3.root = sprites:holder(p)
	object3.root.Name = "PixelCharacter"
	object3.rootScale = object3.root:FindFirstChildOfClass("UIScale")
	object3.connections = {}

	table.insert(object3.connections, object3.root.Destroying:Connect(function()
		object3:release()
	end))

	object3.shadow = Sprites.slot(object3.root, 0)
	object3.shadow.label.ImageTransparency = 0.6

	object3.bodyFrame = Instance.new("Frame")
	object3.bodyFrame.Size = UDim2.fromOffset(0, 0)
	object3.bodyFrame.BackgroundTransparency = 1
	object3.bodyFrame.ZIndex = 2
	object3.bodyFrame.Parent = object3.root
	local clone = table.clone(data.charLayers or v9)

	if not table.find(clone, "extra") then
		table.insert(clone, 1, "extra")
	end

	if not table.find(clone, "cape") then
		local index = table.find(clone, "hairBack") or table.find(clone, "extra")
		table.insert(clone, not index and 1 or index + 1, "cape")
	end

	if not table.find(clone, "extraOver") then
		local index = table.find(clone, "hairBack") or table.find(clone, "extra")
		table.insert(clone, not index and 1 or index + 1, "extraOver")
	end

	if not table.find(clone, "faceHat") then
		local index = table.find(clone, "expr") or table.find(clone, "head")
		local v21

		if index then
			v21 = index + 1
		else
			v21 = #clone + 1
		end

		table.insert(clone, v21, "faceHat")
	end

	if not table.find(clone, "faceOver") then
		local index = table.find(clone, "hairFront") or table.find(clone, "faceHat")
		local v21

		if index then
			v21 = index + 1
		else
			v21 = #clone + 1
		end

		table.insert(clone, v21, "faceOver")
	end

	if not table.find(clone, "faceGear") then
		local index = table.find(clone, "faceOver") or table.find(clone, "hairFront")
		local v21

		if index then
			v21 = index + 1
		else
			v21 = #clone + 1
		end

		table.insert(clone, v21, "faceGear")
	end

	if not table.find(clone, "armNear") then
		table.insert(clone, table.find(clone, "handFar") or 1, "armNear")
	end

	if not table.find(clone, "armFar") then
		local index = table.find(clone, "top")
		local v21

		if index then
			v21 = index + 1
		else
			v21 = #clone + 1
		end

		table.insert(clone, v21, "armFar")
	end

	table.insert(clone, table.find(clone, "handNear") or #clone + 1, "gun")
	table.insert(clone, table.find(clone, "handFar") or 1, "gunFar")
	object3.layers = {}
	object3.layerOf = {}

	for k, v21 in clone do
		local v22 = {
			key = v21,
			z = k * 40,
			baseZ = k * 40,
			masks = {},
			groups = {}
		}
		local v23 = object3.bodyFrame

		if v21 == "gun" or v21 == "gunFar" then
			v23 = Instance.new("Frame")
			v23.Name = v21 == "gun" and "Gun" or "GunFar"
			v23.Size = UDim2.fromOffset(0, 0)
			v23.BackgroundTransparency = 1
			v23.ZIndex = v22.z
			v23.Parent = object3.bodyFrame
			v22.pivot = v23

			if v21 == "gun" then
				object3.gunPivot = v23
			end
		end

		v22.parent = v23
		v22.base = Sprites.slot(v23, v22.z)
		table.insert(object3.layers, v22)
		object3.layerOf[v21] = v22
	end

	sprites:apply(object3.shadow, sprites:get("char_shadow"), 1)
	object3:setLook(p2)
	return object3
end

function Character:setLook(p)
	self.look = p or Looks.DEFAULT
	local sprites = self.sprites
	local data = sprites.data
	local charItems = data.charItems or {}
	local charBase = data.charBase or v10
	local function pick(p2: string, value, p3: string) -- 7 equivalent calls inferred from this helper
		if typeof(value) == "string" and Character.hasItem(sprites, p2, value) then
			return value
		end

		return p3
	end

	local hair2 = pick("hair", self.look.hair, charBase.hair) -- inferred equivalent call
	local face = pick("face", self.look.face, charBase.face) -- inferred equivalent call

	local v21 = charItems[self.look.outfit] or {}
	local top = pick("top", self.look.top, pick("top", v21.top, charBase.top)) -- inferred equivalent call
	local bottom = pick("bottom", self.look.bottom, pick("bottom", v21.bottom, charBase.bottom)) -- inferred equivalent call

	if Looks.covers(top) == "bottom" and Character.hasItem(sprites, "bottom", top) then
		bottom = top
	end

	local shoes = pick("boots", self.look.boots, charBase.shoes) -- inferred equivalent call
	local v22

	if typeof(self.look.hat) == "string" and Looks.shownItem(self.look.hat) then
		v22 = sprites:get(`char_hat_{self.look.hat}`) or nil
	end

	local extra = self.look.extra
	local extrasOn = Looks.extrasOn(Players.LocalPlayer)
	local extraOver

	if typeof(extra) == "string" and extrasOn then
		extraOver = `char_extra_{extra}`
	end

	local v23

	if extraOver then
		v23 = Looks.EXTRAS[extra]
	end

	local v24

	if v23 == nil then
		v24 = false
	else
		v24 = v23.overHair == true
	end

	local v25 = v22 and Looks.PIXEL_ITEMS[self.look.hat]
	self.halo = v25 ~= nil and v25.float == true
	self.haloDrop = (not self.halo or typeof(v25.floatDrop) ~= "number") and 0 or v25.floatDrop
	local extraBob

	if extraOver and string.find(extra, "^wings_") then
		extraBob = v11.wings
	elseif extraOver and string.find(extra, "^tail_") then
		extraBob = v11.tail
	end

	self.extraBob = extraBob

	local cape = self.look.cape
	local cape2

	if typeof(cape) == "string" and extrasOn then
		cape2 = `char_extra_{cape}`
	end

	local capeBob

	if cape2 then
		capeBob = v11.cape
	end

	self.capeBob = capeBob

	local v26 = extraOver and sprites:get(extraOver)
	local star = v26 and v26.twinkle and sprites:get(`fx_wing_twinkle_{extra}`)
	self.twinkle = star and #v26.twinkle > 0 and {
		star = star,
		spots = v26.twinkle,
		anchor = v26.anchor
	} or nil

	self.twinkleEvent = nil

	local effect = self.look.effect

	if typeof(effect) ~= "string" or not (extrasOn and Looks.shownItem(effect) and Aura.supports(sprites, effect)) then
		effect = nil
	end

	self.auraEffect = effect

	if self.aura and self.aura.effect ~= self.auraEffect then
		self.aura:destroy()
		self.aura = nil
	end

	self.haloSprite = Aura.haloSprite(sprites, self.auraEffect)

	local trail = self.look.trail

	if typeof(trail) ~= "string" or not (extrasOn and Looks.trailOn() and Aura.supports(sprites, trail)) then
		trail = nil
	end

	self.trailEffect = trail

	if self.trailAura and self.trailAura.effect ~= self.trailEffect then
		self.trailAura:destroy()
		self.trailAura = nil
	end

	local faceGear = self.look.faceGear
	local faceGear2

	if typeof(faceGear) == "string" and Looks.FACE_GEAR[faceGear] and Looks.shownItem(faceGear) then
		faceGear2 = `char_facegear_{faceGear}`
	end

	local v27

	if v22 == nil then
		v27 = false
	else
		v27 = v22.layer == "face"
	end

	local cover = v22 and v22.cover
	local function hairPart(p2: string) -- 2 equivalent calls inferred from this helper
		local v28 = `char_hair_{hair2}` .. p2

		if cover and sprites:get(`{v28}@{cover}`) then
			return `{v28}@{cover}`
		end

		return v28
	end

	local formatted = `char_hair_{hair2}`

	local v28 = {
		hat = 0,
		faceGear = 0,
		extra = 0,
		cape = 0,
		hair = 0,
		top = 0,
		bottom = 0,
		shoes = 0,
		face = 0
	}
	local hat

	if v22 then
		hat = self.look.hat
	end

	v28.hat = hat

	if not faceGear2 then
		faceGear = nil
	end

	v28.faceGear = faceGear

	if not extraOver then
		extra = nil
	end

	v28.extra = extra

	if not cape2 then
		cape = nil
	end

	v28.cape = cape
	v28.hair = hair2
	v28.top = top
	v28.bottom = bottom
	v28.shoes = shoes
	v28.face = face

	local v29 = isStudio and workspace:GetAttribute("CharComboOff") == true
	local v30

	if sprites.comboPrefixes then
		v30 = sprites:comboPrefixes()
	else
		v30 = nil
	end

	local function combo(value: string?)
		if value == nil or v29 or v30 and not v30[value] then
			return value
		end

		local v31 = string.find(value, "@", 1, true) ~= nil
		local v32 = {}

		for _, v46 in v20 do
			local v47 = v28[v46]

			if not v47 or v31 and string.find(value .. "@", "@" .. v47 .. "@", 1, true) then
				continue
			end

			table.insert(v32, v47)
		end

		local count = #v32
		local function pickCombo(i: number, p2: number, value2: string, p3: number)
			if p3 == i then
				if sprites:get(value2) then
					return value2
				end
			else
				if v30 and not v30[value2] then
					return nil
				end

				for j = p2, count do
					local v46 = pickCombo(i, j + 1, `{value2}@{v32[j]}`, p3 + 1)

					if v46 then
						return v46
					end
				end
			end

			return nil
		end

		for i = v31 and 2 or 3, 1, -1 do
			local v46 = pickCombo(i, 1, value, 0)

			if v46 then
				return v46
			end
		end

		return value
	end

	local charArmAim = data.charArmAim
	local formatted2 = `char_top_{top}`

	local body = charArmAim and charArmAim.tops and charArmAim.tops[top] and sprites:get(combo(formatted2 .. "_body"))
	local armTop

	if body then
		armTop = formatted2
	end

	local armAim

	if armTop then
		armAim = charArmAim
	end

	self.armAim = armAim
	self.armTop = armTop
	self.armSprites = nil

	if armTop then
		local near = {}
		local far = {}

		for i = 0, charArmAim.count - 1 do
			near[i] = sprites:get(combo(`{formatted2}_armNear_{i}`))
			far[i] = sprites:get(combo(`{formatted2}_armFar_{i}`))
		end

		self.armSprites = {
			near = near,
			far = far,
			body = body,
			swayBody = sprites:get(combo(formatted2 .. "_sway_body")) or body,
			original = sprites:get(combo(formatted2)),
			sway = sprites:get(combo(formatted2 .. "_sway"))
		}
	end

	local names = {
		hairBack = hairPart("_back"), -- inferred equivalent call
		hairFront = hairPart("_front"), -- inferred equivalent call
		ahoge = 0,
		head = 0,
		faceOver = 0,
		top = 0,
		bottomUpper = 0,
		bottomLegFar = 0,
		bottomLegNear = 0,
		shoesFar = 0,
		shoesNear = 0,
		hat = 0,
		faceHat = 0,
		faceGear = 0,
		extra = 0,
		extraOver = 0,
		cape = 0,
		handFar = "char_hand_far",
		handNear = "char_hand_near"
	}
	local ahoge

	if not cover then
		ahoge = formatted .. "_ahoge"
	end

	names.ahoge = ahoge
	names.head = `char_face_{face}`
	names.faceOver = `char_face_{face}` .. "_over"
	names.top = formatted2
	names.bottomUpper = `char_bottom_{bottom}` .. "_upper"
	names.bottomLegFar = `char_bottom_{bottom}` .. "_legFar"
	names.bottomLegNear = `char_bottom_{bottom}` .. "_legNear"
	names.shoesFar = `char_shoes_{shoes}` .. "_far"
	names.shoesNear = `char_shoes_{shoes}` .. "_near"
	local hat2

	if v22 and not v27 then
		hat2 = `char_hat_{self.look.hat}`
	end

	names.hat = hat2
	local faceHat

	if v27 then
		faceHat = `char_hat_{self.look.hat}`
	end

	names.faceHat = faceHat
	names.faceGear = faceGear2
	local extra2

	if not v24 then
		extra2 = extraOver
	end

	names.extra = extra2

	if not v24 then
		extraOver = nil
	end

	names.extraOver = extraOver
	names.cape = cape2
	self.names = names

	local v31 = v22 and Looks.hiddenHair(self.look.hat, hair2)

	if v31 then
		for k in v31 do
			if k == "hairBack" or k == "hairFront" or k == "ahoge" then
				self.names[k] = nil
			end
		end
	end

	self.headBase = self.names.head

	for k, name in self.names do
		if k == "extraOver" then
			local hair = v28.hair
			v28.hair = nil
			self.names.extraOver = combo(name)
			v28.hair = hair
		elseif k ~= "handFar" and k ~= "handNear" then
			self.names[k] = combo(name)
		end
	end

	self.topSway = sprites:get(combo(formatted2 .. "_sway"))
	self.bakeReady = false

	for _, layer in self.layers do
		if layer.key ~= "gun" and layer.key ~= "gunFar" and layer.key ~= "expr" then
			self:setLayerSprite(layer, self.names[layer.key] and sprites:get(self.names[layer.key]))
		end
	end

	self:applySway()
	local expr = self.layerOf.expr

	if expr and expr.sprite then
		self:setLayerSprite(expr, expr.sprite)
	end

	self:refreshExpression()
	self.order = nil
	self:layout()
end

function Character:setLayerSprite(state, sprite)
	if state.sprite == sprite and state.groups.colorKey == self:colorKey() then
		return
	end

	state.sprite = sprite
	state.spriteKey = not sprite and "-" or tostring(sprite)
	local sprites = self.sprites
	local groups = { colorKey = self:colorKey() }
	local faceGear

	if state.key == "faceGear" then
		faceGear = (self.look or {}).faceGear
	end

	for _, v21 in sprite and sprite.masks or {} do
		local paletteFor = self:paletteFor(v21.palette)
		local maskTransparency = Looks.maskTransparency(faceGear, v21.palette)

		for k, v22 in v21.shades or {} do
			local v23 = paletteFor and paletteFor[k]
			local sprite2 = sprites:get(v22)

			if not (v23 and sprite2) then
				continue
			end

			local v24 = {
				sprite = sprite2,
				color = Color3.fromRGB(v23[1], v23[2], v23[3]),
				transparency = 0
			}
			local transparency

			if maskTransparency > 0 then
				transparency = maskTransparency
			end

			v24.transparency = transparency
			table.insert(groups, v24)
		end
	end

	state.groups = groups

	for i = #state.masks + 1, #groups do
		state.masks[i] = Sprites.slot(state.parent, state.z + math.min(i, 19))
	end

	self:applyLayerColors(state)
	state.placed = nil
	state.baked = false
end

function Character:eyeName()
	local look = self.look or {}
	local v21 = nearestName(look.eyeColor, v4.eye)

	if v21 then
		return v21
	end

	local headBase = self.headBase or self.names and self.names.head
	local v22 = headBase and self.sprites:get(headBase)
	local eye = v22 and v22.eye

	if typeof(eye) == "string" and eye ~= "Original" then
		return eye
	end

	return nil
end

function Character:colorKey()
	local look = self.look or {}

	if not Looks.freeColorsOn() then
		return `{nearestName(look.skinColor, v4.skin) or ""}|{nearestName(look.hairColor, v4.hair) or ""}|{self:eyeName() or ""}|{nearestName(look.hatColor, v4.hat) or ""}|{nearestName(look.topColor, v4.top) or ""}|{nearestName(look.bottomColor, v4.bottom) or ""}|{nearestName(look.bootsColor, v4.boots) or ""}|{nearestName(look.faceGearColor, Looks.FACE_GEAR_COLORS) or ""}`
	end

	local v21 = {}

	for _, v22 in Looks.COLOR_SLOTS do
		local v23 = look[v22]

		if v22 == "trailColor" then
			continue
		end

		if typeof(v23) == "Color3" and v23.R == v23.R and v23.G == v23.G and v23.B == v23.B then
			table.insert(v21, v23:ToHex())
		elseif v22 == "eyeColor" then
			table.insert(v21, self:eyeName() or "")
		else
			table.insert(v21, "")
		end
	end

	return table.concat(v21, "|")
end

function Character:paletteFor(p: string?)
	if not p then
		return nil
	end

	local v21 = (self.look or {})[v12[p] or ""]

	if p == "hat" and not Looks.hatPalette((self.look or {}).hat) then
		return nil
	end

	if p == "cape" and not Looks.capePalette((self.look or {}).cape) then
		return nil
	end

	if v12[p] == "faceGearColor" and not Looks.faceGearPalette((self.look or {}).faceGear) then
		return nil
	end

	if p ~= "eye" or typeof(v21) == "Color3" then
		local v22 = paletteRows(self.sprites, p, v21)

		if not v22 and v12[p] == "faceGearColor" and Looks.maskTransparency((self.look or {}).faceGear, p) > 0 then
			local palettes = self.sprites.data.palettes or {}
			local v23 = palettes[p]
				or p == "hat" and palettes.hair
				or p == "fur" and (palettes.hat or palettes.hair)
				or p == "bottom" and palettes.top
				or p == "boots" and palettes.top
				or p == "cape" and palettes.top
				or nil

			v22 = v23 and v23.Original
		end

		if v22 or p ~= "eye" then
			return v22
		end
	end

	local eyeName = self:eyeName()
	local palettes = self.sprites.data.palettes or {}
	local v22 = palettes[p]
		or p == "hat" and palettes.hair
		or p == "fur" and (palettes.hat or palettes.hair)
		or p == "bottom" and palettes.top
		or p == "boots" and palettes.top
		or p == "cape" and palettes.top
		or nil

	if eyeName and v22 then
		return v22[eyeName]
	end

	return nil
end

function Character:applyLayerColors(data)
	local tint = self.tint or color
	data.base.label.ImageColor3 = tint

	for _, bake in self.bakes do
		bake.label.ImageColor3 = tint
	end

	for k, mask in data.masks do
		local group = data.groups[k]

		if not group then
			continue
		end

		local color2 = group.color
		mask.label.ImageColor3 = Color3.new(color2.R * tint.R, color2.G * tint.G, color2.B * tint.B)
		mask.label.ImageTransparency = group.transparency or 0
	end
end

function Character:refreshExpression()
	local expr = self.layerOf.expr

	if not expr then
		return
	end

	local v21 = nil
	local v22

	if self.lying or self.hurt then
		v22 = "hurt"
	elseif self.expression then
		v22 = self.expression
	else
		v22 = os.clock() < self.blinkUntil and "blink" or v21
	end

	local v23 = v22 and self.sprites:get("char_expr_" .. v22)

	if v23 ~= expr.sprite then
		self:setLayerSprite(expr, v23)
	end
end

function Character:setWeapon(p, flag: boolean?)
	local weaponKey = p ~= nil and "pistol" or nil
	local twoHanded

	if typeof(p) == "table" then
		if p.hold == nil then
			twoHanded = false
		else
			twoHanded = p.hold.support ~= nil
		end

		if p.icon and self.sprites:get(`gun_{p.icon}`) then
			weaponKey = p.icon
		elseif twoHanded then
			weaponKey = "shotgun"
		end
	else
		twoHanded = false
	end

	local v21

	if weaponKey then
		v21 = self.sprites:get(`gun_{weaponKey}`)
	end

	if v21 and v21.hands then
		twoHanded = v21.hands >= 2
	end

	self.twoHanded = twoHanded
	local farGunSprite

	if flag == true and not self.twoHanded then
		farGunSprite = v21
	end

	if weaponKey ~= self.weaponKey or farGunSprite ~= self.farGunSprite then
		self.weaponKey = weaponKey
		self.farGunSprite = farGunSprite
		self.gunVariant = nil
		self.gunHeat = nil
		self:setLayerSprite(self.layerOf.gun, v21)
		self:setLayerSprite(self.layerOf.gunFar, farGunSprite)
		self:layout()
	end
end

function Character:setGunVariant(gunVariant: string?)
	local weaponKey = self.weaponKey

	if not weaponKey or gunVariant == self.gunVariant then
		return
	end

	self.gunVariant = gunVariant
	local sprites = self.sprites
	local v21 = gunVariant and sprites:get(`gun_{weaponKey}_{gunVariant}`) or sprites:get(`gun_{weaponKey}`)

	if v21 and v21 ~= self.layerOf.gun.sprite then
		self:setLayerSprite(self.layerOf.gun, v21)
	end
end

function Character:setGunHeat(gunHeat: number?)
	if gunHeat == self.gunHeat then
		return
	end

	self.gunHeat = gunHeat
	local gun = self.layerOf.gun

	if gunHeat and not gun.heat then
		gun.heat = Sprites.slot(gun.parent, gun.z + 20 - 1)
	end
end

function Character:poseFor(p)
	local poses = self.poses
	self.walkFrame = nil
	self.idleFrame = nil
	self.idleTime = p and p.idle or 0

	if p and p.walk and poses.walk and #poses.walk > 0 then
		local count = #poses.walk
		local walkFrame = math.floor(p.walk / 6.283185307179586 * count) % count + 1
		self.walkFrame = walkFrame
		return poses.walk[walkFrame]
	else
		local idle = poses.idle or v5.idle
		local idle2 = self.fps.idle or v6.idle
		local pixelIdleFrame = isStudio and workspace:GetAttribute("PixelIdleFrame")

		if typeof(pixelIdleFrame) == "number" then
			return idle[math.clamp(math.floor(pixelIdleFrame), 1, #idle)]
		end

		self.idleFrame = math.floor((p and p.idle or 0) * idle2) % #idle + 1
		return idle[self.idleFrame]
	end
end

function Character:extraLift(p)
	if p.extra then
		return p.extra
	end

	local v21 = self.extraBob

	if v21 then
		v21 = if self.walkFrame then v21.walk else v21.idle
	end

	local walkFrame = self.walkFrame or self.idleFrame

	if v21 and walkFrame then
		return v21[(walkFrame - 1) % #v21 + 1]
	end

	return 0
end

function Character:capeLift()
	local v21 = self.capeBob

	if v21 then
		v21 = if self.walkFrame then v21.walk else v21.idle
	end

	local walkFrame = self.walkFrame or self.idleFrame

	if v21 and walkFrame then
		return v21[(walkFrame - 1) % #v21 + 1]
	end

	return 0
end

function Character:haloLift()
	if not self.halo then
		return 0
	end

	if self.walkFrame then
		return v13[(self.walkFrame - 1) % #v13 + 1]
	end

	return math.floor((self.idleTime or 0) / 0.5) % 2
end

function Character:localOf(p: number, p2: number)
	return p - self.anchor[1], p2 - self.anchor[2]
end

function Character:ringPoint(p, p2: number, p3: number)
	return math.round(p.pivot[1] + p.r * math.cos(p2)), math.round(p.pivot[2] + p.r * math.sin(p2)) + p3
end

function Character:layout()
	local facing = self.facing
	local v21 = facing == -1
	local v22 = self.pose or v
	local recoilFrame = self.recoilFrame

	if
		recoilFrame
		and recoilFrame.still
		and self.walkFrame == nil
		and not self.lying
		and not self.seated
		and self.layerOf.gun.sprite ~= nil
	then
		v22 = (self.poses.idle or v5.idle)[1] or v22
		self.idleFrame = 1
	end

	local dy = (v22.body or 0) + self.recoilSquash
	local feetOverride = self.feetOverride or v22.feet or v.feet
	local hands = v22.hands or v.hands
	local legFar = feetOverride[1]
	local legNear = feetOverride[2]

	if self.seated then
		local sit = self.poses.sit or v5.sit
		dy += sit.body
		legFar = sit.legs
		legNear = sit.legs
	end

	local aimAngle = self.aimAngle

	if v21 then
		aimAngle = 3.141592653589793 - aimAngle
	end

	local v23 = math.clamp(
		math.atan2(math.sin(aimAngle), (math.cos(aimAngle))),
		-1.5707963267948966,
		1.5707963267948966
	)
	local sprite = self.layerOf.gun.sprite
	local v24

	if sprite == nil then
		v24 = false
	else
		v24 = not (self.lying or self.seated or self.gunHidden)
	end

	local emote

	if not self.lying then
		emote = self.emote
	end

	local dx

	if emote then
		dy += emote.body or 0
		dx = emote.lean or 0
	else
		dx = 0
	end

	local recoilFrame2 = self.recoilFrame
	local v25, v26, v27

	if recoilFrame2 and v24 and math.cos(v23) > 0.5 then
		dx += recoilFrame2.lean or 0
		v25 = recoilFrame2.head or 0
		v26 = recoilFrame2.tilt or 0
		v27 = recoilFrame2.stoop or 0
		dy += v27
	else
		v27 = 0
		v25 = 0
		v26 = 0
	end

	local v28

	if recoilFrame2 then
		v28 = recoilFrame2.lift
	else
		local kick = self.kick
		local v29

		if self.kickHeavy > 0.5 then
			v29 = Recoil.KICK_LIFT_HEAVY
		else
			v29 = Recoil.KICK_LIFT_FAST
		end

		v28 = kick * v29
	end

	local v29

	if recoilFrame2 then
		v29 = recoilFrame2.push
	else
		v29 = math.min(Recoil.KICK_MAX, (math.round(self.kick * Recoil.KICK_PX)))
	end

	local dx2 = -math.round(math.cos(v23) * v29)
	local v30 = -math.round(math.sin(v23) * v29)
	local v31, v32, v38

	if self.farGunSprite == nil or self.kickHand ~= "L" then
		v31 = 0
		v32 = 0
		v38 = 0
	else
		v38 = v28
		v32 = v30
		v31 = dx2
		v28 = 0
		dx2 = 0
		v30 = 0
	end

	local kickGesture = self.kickGesture

	if kickGesture == "throw" then
		local v39 = math.min(4, (math.round(self.kick * (1 / 3))))
		dx2 = math.round(math.cos(v23) * v39)
		v30 = math.round(math.sin(v23) * v39)
		v28 = 0
	elseif kickGesture == "swing" then
		v28 = math.min(80, self.kick * 5)
		dx2 = 0
		v30 = 0

		if self.kickHand ~= "L" then
			v28 = -v28
		end
	end

	local v39 = math.deg(v23) - v28
	local aimRings = self.aimRings
	local v40 = {
		body = { dx, dy },
		hips = { 0, dy - v27 },
		back = { dx, dy + (v22.back or 0) },
		extra = { dx, dy + (v22.back or 0) + self:extraLift(v22) },
		cape = { dx, dy + (v22.back or 0) + self:capeLift() },
		ahoge = { dx, dy + (v22.ahoge or 0) },
		legFar = legFar,
		legNear = legNear,
		handFar = { (hands[1] or 0) + dx, dy },
		handNear = { (hands[2] or 0) + dx, dy }
	}

	local v41 = {}
	local v42 = false

	local armAim = self.armAim
	local v43

	if v24 and (not self.farGunSprite or Character.armStyle ~= "inner") then
		v43 = armAim
	end

	local v44

	if v24 then
		v44 = nil
	else
		v44 = armAim
	end

	local armSprites = self.armSprites
	local v45 = nil
	local v46 = nil
	local v47 = true

	if armSprites then
		local top = self.layerOf.top
		local v48

		if armSprites.sway == nil or self.walkFrame == nil then
			v48 = false
		else
			v48 = v19[self.walkFrame] == true
		end

		local v49

		if v43 or v44 then
			v49 = if v48 then armSprites.swayBody else armSprites.body
		else
			v49 = if v48 then armSprites.sway else armSprites.original
		end

		if v49 and top.sprite ~= v49 then
			self:setLayerSprite(top, v49)
		end
	end

	local function armSprite(p: string, p2: number) -- 9 equivalent calls inferred from this helper
		return armSprites and armSprites[p][p2]
	end

	local function armHand(data) -- 5 equivalent calls inferred from this helper
		local hand = data and data.sprite and data.sprite.points and data.sprite.points.hand

		if hand then
			return math.round(hand[1]) + data.dx, math.round(hand[2]) + data.dy
		end

		return nil, nil
	end

	local function emoteArm(p: string, p2: number)
		local v48 = armAim[p]
		local mirror = nil
		local v50

		if p2 > 90 then
			v50 = 180 - p2
			mirror = v48.pivot[1]
		elseif p2 < -90 then
			v50 = -180 - p2
			mirror = v48.pivot[1]
		else
			v50 = p2
		end

		local v51 = {
			sprite = armSprite(p, armIndex(armAim, math.rad(v50))), -- inferred equivalent call
			dx = dx,
			dy = dy,
			mirror = mirror
		}

		local hand = v51.sprite and v51.sprite.points and v51.sprite.points.hand
		local v52, v53

		if hand then
			local v54

			if mirror then
				v54 = 2 * mirror - hand[1]
			else
				v54 = hand[1]
			end

			local v55 = math.round(v54)
			local v56 = math.round(hand[2])
			v52 = v55 + v51.dx
			v53 = v56 + v51.dy
		else
			local v54
			v54, v53 = self:ringPoint(v48, math.rad(p2), v51.dy)
			v52 = v54 + v51.dx
		end

		v41[p == "near" and "handNear" or "handFar"] = { v52, v53 }
		return v51
	end

	if v44 then
		local function swingArm(p: string, p2: number)
			local v48 = {
				sprite = armSprite(p, v44.rest or v44.count - 1), -- inferred equivalent call
				dx = p2 * 1 + dx,
				dy = dy
			}
			local v49, v50 = armHand(v48) -- inferred equivalent call

			if not v49 then
				local v51
				v51, v50 = self:ringPoint(v44[p], 1.5707963267948966, v48.dy)
				v49 = v51 + v48.dx
			end

			v41[p == "near" and "handNear" or "handFar"] = { v49, v50 }
			return v48
		end

		if emote and emote.far then
			v46 = emoteArm("far", emote.far)
		else
			v46 = swingArm("far", hands[1] or 0)
		end

		if emote and emote.near then
			v45 = emoteArm("near", emote.near)
		else
			v45 = swingArm("near", hands[2] or 0)
		end
	end

	local v48 = not v43 and "inner" or Character.armStyle
	local v49 = v48 ~= "inner"
	local v50 = false
	local flag = false

	if v43 and not v49 then
		v45 = { sprite = 0, dx = 0, dy = 0 }
		v45.sprite = armSprite("near", armIndex(v43, v23)) -- inferred equivalent call
		v45.dx = dx2
		v45.dy = dy + v30
	end

	if v24 and v43 and v49 then
		local outerShoulder = Character.outerShoulder
		v46 = { sprite = 0, dx = 0, dy = 0 }
		v46.sprite = armSprite("far", armIndex(v43, v23)) -- inferred equivalent call
		v46.dx = dx2 + outerShoulder.x + dx
		v46.dy = dy + v30 + outerShoulder.y
		local v51, v52 = armHand(v46) -- inferred equivalent call

		if not v51 then
			local ringPoint, v53 = self:ringPoint(v43.far, v23, dy)
			v51 = ringPoint + dx2 + outerShoulder.x + dx
			v52 = v53 + v30 + outerShoulder.y
		end

		v41.handFar = { v51, v52 }
		local points = sprite.points or {}
		v42 = self.twoHanded

		if v42 then
			if points.support == nil then
				v42 = false
			else
				v42 = points.grip ~= nil
			end
		end

		if v42 then
			local v53 = points.support[1] - points.grip[1]
			local v54 = points.support[2] - points.grip[2]
			local v55 = math.rad(v39)
			local v56 = math.cos(v55)
			local v57 = math.sin(v55)
			local v58 = math.round(v51 + v53 * v56 - v54 * v57)
			local v59 = math.round(v52 + v53 * v57 + v54 * v56)
			local pivot = v43.near.pivot

			v45 = { sprite = 0, dx = 0, dy = 0 }
			v45.sprite = armSprite("near", armIndex(v43, math.atan2(v59 - (pivot[2] + dy), v58 - (pivot[1] + dx)))) -- inferred equivalent call
			v45.dx = dx
			v45.dy = dy

			v41.handNear = { v58, v59 }
			local hand = v45.sprite and v45.sprite.points and v45.sprite.points.hand

			if hand and math.sqrt((v58 - hand[1] - dx) ^ 2 + (v59 - hand[2] - dy) ^ 2) > 1.5 then
				v41.handNear = { armHand(v45) }
			end
		elseif self.farGunSprite then
			flag = true
			v45 = { sprite = 0, dx = 0, dy = 0 }
			v45.sprite = armSprite("near", armIndex(v43, v23)) -- inferred equivalent call
			v45.dx = v31 + dx
			v45.dy = dy + v32
			local v53, v54 = armHand(v45) -- inferred equivalent call

			if not v53 then
				local ringPoint, v55 = self:ringPoint(v43.near, v23, dy)
				v53 = ringPoint + v31 + dx
				v54 = v55 + v32
			end

			v41.handNear = { v53, v54 }
		else
			v50 = true

			if emote and emote.near then
				v45 = emoteArm("near", emote.near)
			else
				v45 = { sprite = 0, dx = 0, dy = 0 }
				v45.sprite = armSprite("near", v43.rest or v43.count - 1) -- inferred equivalent call
				v45.dx = (hands[2] or 0) + dx
				v45.dy = dy

				v41.handNear = { armHand(v45) }
			end
		end
	elseif v24 then
		local v51, v52 = armHand(v45) -- inferred equivalent call
		local v53, v54

		if v51 then
			v53 = v51 - dx2
			v54 = v52 - v30
		else
			local v55 = if v43 then v43.near else aimRings.near
			v53, v54 = self:ringPoint(v55, v23, dy)
		end

		v41.handNear = { v53 + dx2, v54 + v30 }
		local points = sprite.points or {}
		v42 = self.twoHanded

		if v42 then
			if points.support == nil then
				v42 = false
			else
				v42 = points.grip ~= nil
			end
		end

		if v42 then
			local v55 = points.support[1] - points.grip[1]
			local v56 = points.support[2] - points.grip[2]
			local v57 = math.rad(v39)
			local v58 = math.cos(v57)
			local v59 = math.sin(v57)
			v41.handFar = {
				math.round(v53 + dx2 + v55 * v58 - v56 * v59),
				(math.round(v54 + v30 + v55 * v59 + v56 * v58))
			}

			if v43 then
				local pivot = v43.far.pivot
				local v60 = v41.handFar[1]
				local v61 = v41.handFar[2]

				v46 = { sprite = 0, dx = 0, dy = 0 }
				v46.sprite = armSprite("far", armIndex(v43, math.atan2(v61 - (pivot[2] + dy), v60 - pivot[1]))) -- inferred equivalent call

				v46.dy = dy
				local v62, v63 = armHand(v46) -- inferred equivalent call
				local hand = v46.sprite and v46.sprite.points and v46.sprite.points.hand

				if v62 and hand and math.sqrt((v60 - hand[1]) ^ 2 + (v61 - hand[2] - dy) ^ 2) > 1.5 then
					v41.handFar = { v62, v63 }
					v47 = false
				end
			end
		elseif self.farGunSprite then
			local v55 = math.cos(v23)
			local v56 = math.sin(v23)
			v41.handFar = { v53 + v31 - math.round(v55 * 2 - v56 * 4), v54 + v32 - math.round(v56 * 2 + v55 * 4) }
		elseif v43 then
			v46 = { sprite = 0, dx = 0, dy = 0 }
			v46.sprite = armSprite("far", v43.rest or v43.count - 1) -- inferred equivalent call
			v46.dx = hands[1] or 0
			v46.dy = dy

			v41.handFar = { armHand(v46) }
		else
			local ringPoint, v55 = self:ringPoint(aimRings.far, v23, dy)
			v41.handFar = { ringPoint, v55 }
		end

		if dx ~= 0 then
			for _, v55 in { "handNear", "handFar" } do
				local v56 = v41[v55]

				if v56 then
					v56[1] += dx
				end
			end

			if v45 then
				v45.dx += dx
			end

			if v46 then
				v46.dx += dx
			end
		end
	end

	local v51 = v24 and math.deg(v23) < (aimRings.upBehind or -90)
	local v52 = v42 and v47
	local v53

	if v44 == nil or emote == nil then
		v53 = false
	else
		v53 = emote.over == true
	end

	local order = (v53 and "over" or v44 and "swing" or v24 and (v51 and "up" or "front") or "rest") .. (v52 and "2" or "1") .. (not v43 and "" or v48) .. (v50 and "r" or "") .. (flag and "d" or "")

	if order ~= self.order then
		self.order = order
		self:orderHands(v51, v52, v43 ~= nil, v48, v50, v44 ~= nil, flag, v53)
	end

	local v55

	if v44 or v50 or flag then
		v55 = true
	elseif v48 == "outerGun" then
		v55 = false
	else
		v55 = v48 == "outerHead" or (v51 or v43 ~= nil)
	end

	local v56

	if self:bakeOn() then
		v56 = self:membersFor(v55, self.halo)
	end

	local v57 = if v49 then v41.handFar else v41.handNear
	local v58 = if flag then v41.handNear else v41.handFar

	for _, layer in self.layers do
		local key = layer.key
		local sprite2 = layer.sprite

		if key == "gun" then
			local layoutGun, muzzleY = self:layoutGun(layer, v24, v57, v39)
			self.muzzleX = layoutGun
			self.muzzleY = muzzleY
		elseif key == "gunFar" then
			local layoutGun, farMuzzleY = self:layoutGun(layer, v24 and not v42, v58, math.deg(v23) - v38)
			self.farMuzzleX = layoutGun
			self.farMuzzleY = farMuzzleY
		elseif key == "armNear" or key == "armFar" then
			local v59 = if key == "armNear" then v45 else v46
			local sprite3 = v59 and v59.sprite

			if sprite3 ~= sprite2 then
				self:setLayerSprite(layer, sprite3)
			end

			if sprite3 or sprite2 then
				local mirror = v59 and v59.mirror
				local ox = ((not v59 and 0 or v59.dx) + (not mirror and 0 or 2 * (mirror - self.anchor[1]))) * facing
				local oy = not v59 and 0 or v59.dy
				layer.ox = ox
				layer.oy = oy
				local v62

				if mirror then
					v62 = not v21
				else
					v62 = v21
				end

				self:placeLayer(layer, v62)
			end
		else
			local v59 = v41[key]
			local grip = sprite2 and sprite2.points and sprite2.points.grip
			local v60, oy

			if v59 and grip then
				v60 = v59[1] - grip[1]
				oy = v59[2] - grip[2]
			else
				local v62 = v40[key == "bottomUpper" and "hips" or v14[key] or "body"] or v40.body
				v60 = v62[1]
				oy = v62[2]

				if v15[key] then
					v60 -= v25
					oy += v26
				end

				if key == "hat" and self.halo then
					oy += self:haloLift() + self.haloDrop
				end
			end

			layer.ox = v60 * facing
			layer.oy = oy

			if not (v56 and v56[key]) then
				self:placeLayer(layer, v21)
			end
		end
	end

	local v59 = false

	if v56 then
		v59 = self:bakeLayers(v56, v21)
	else
		for _, bake in self.bakes do
			bake:setShown(false)
		end
	end

	self:layoutTwinkle(v40.extra, v21)
	self:layoutWear(v21)
	self:placeHalo()

	if self.bakeRetry and not v59 and not self.retryConnection and self.bakeWanted and CharacterBake.enabled() then
		self.retryConnection = RunService.Heartbeat:Once(function()
			self.retryConnection = nil

			if self.root.Parent then
				self:layout()
			end
		end)
	end
end

function Character:setTwinkle(twinkleOn: boolean)
	self.twinkleOn = twinkleOn
	self:layout()
end

function Character:layoutTwinkle(list, flag: boolean)
	local twinkle

	if self.twinkleOn then
		twinkle = self.twinkle
	end

	local v21 = nil
	local v22 = nil

	if twinkle then
		local v23 = os.clock() + self.twinkleSeed
		local v24 = v23 % 3

		for k, v25 in v16 do
			local v26 = v24 - v25

			if v26 >= 0 and v26 < 0.4 then
				local twinkleEvent = math.floor(v23 / 3) * #v16 + k

				if twinkleEvent ~= self.twinkleEvent then
					self.twinkleEvent = twinkleEvent
					local count = #twinkle.spots
					local twinkleSpot = math.random(1, count)

					if count > 1 and twinkleSpot == self.twinkleSpot then
						twinkleSpot = twinkleSpot % count + 1
					end

					self.twinkleSpot = twinkleSpot
				end

				v21 = v26 >= 0.1 and v26 < 0.3 and 2 or 1
				v22 = twinkle.spots[self.twinkleSpot]
				break
			end
		end
	end

	local twinkleSlot = self.twinkleSlot

	if v21 and v22 then
		if not twinkleSlot then
			local hairBack = self.layerOf.hairBack or self.layerOf.extra
			twinkleSlot = Sprites.slot(self.bodyFrame, hairBack.baseZ + 20)
			self.twinkleSlot = twinkleSlot
		end

		local v23 = math.round(twinkle.anchor[1])
		local v24 = math.round(twinkle.anchor[2])
		local v25 = v22[1] - v23 + list[1]
		local v26 = v22[2] - v24 + list[2]
		self.sprites:apply(twinkleSlot, twinkle.star, v21, flag, 1, v25 * (flag and -1 or 1), v26)
	elseif twinkleSlot then
		self.sprites:park(twinkleSlot)
	end
end

local function brightSide(color2: Color3, p)
	local hsv, v21, v22 = color2:ToHSV()
	return Color3.fromHSV(hsv, v21 * p.saturation, (math.max(v22, p.value)))
end

local function hatGlowColor(hat, hat2: string?)
	local v21 = hat2 and v17[hat2]
	local group = hat.groups[1]

	if group then
		if not v21 then
			return group.color
		end

		local hsv, v22, v23 = group.color:ToHSV()
		return (Color3.fromHSV(hsv, v22 * v21.saturation, (math.max(v23, v21.value))))
	end

	for _, v22 in hat.sprite.masks or {} do
		for k in v22.shades or {} do
			local success, result = pcall(Color3.fromHex, k)

			if success then
				if not v21 then
					return result
				end

				local hsv, v23, v24 = result:ToHSV()
				return (Color3.fromHSV(hsv, v23 * v21.saturation, (math.max(v24, v21.value))))
			end
		end
	end

	return color
end

function Character:layoutWear(flag: boolean)
	local wearSpecs = self.wearSpecs or {}
	self.wearSpecs = wearSpecs
	table.clear(wearSpecs)

	if Glow.enabled() then
		local v21 = flag and -1 or 1
		local look = self.look or {}

		local extra = self.layerOf.extra
		local color2 = extra and extra.sprite and v2[look.extra]

		if color2 then
			local sprite = extra.sprite
			local frame = sprite.frames[1]
			table.insert(wearSpecs, {
				x = (frame[3] / 2 - sprite.anchor[1]) * v21 + extra.ox,
				y = frame[4] / 2 - sprite.anchor[2] + extra.oy,
				w = frame[3] * 1.6,
				h = frame[4] * 1.6,
				color = color2,
				z = 39,
				fade = -0.12
			})
		end

		local hat = self.layerOf.hat
		local lights = hat and hat.sprite and hat.sprite.lights

		if lights and #wearSpecs < 2 then
			local color3 = hatGlowColor(hat, look.hat)
			local anchor = hat.sprite.anchor
			local v22 = math.max(39, (self.layerOf.hairBack or hat).baseZ - 1)
			local clone = table.clone(lights)
			table.sort(clone, function(a, b): boolean
				return a[3] > b[3]
			end)

			for _, v23 in clone do
				if #wearSpecs >= 2 then
					break
				else
					local v24 = v23[3] * 2.2
					table.insert(wearSpecs, {
						x = (v23[1] + 0.5 - anchor[1]) * v21 + hat.ox,
						y = v23[2] + 0.5 - anchor[2] + hat.oy,
						w = v24,
						h = v24,
						color = color3,
						z = v22
					})
				end
			end
		end

		local color3

		if self.auraLive or self.haloLive and self.haloSprite then
			color3 = v3[self.auraEffect]
		end

		if color3 and #wearSpecs < 2 then
			local v22 = math.sin((os.clock() + self.twinkleSeed) / 1.8 * 3.141592653589793 * 2)
			local v23 = v18[self.auraEffect]
			table.insert(wearSpecs, {
				x = 0,
				y = (not v23 and -18 or v23.y) + (not (self.haloSprite and self.seated) and 0 or (self.poses.sit or v5.sit).body),
				w = not v23 and 46 or v23.w,
				h = not v23 and 46 or v23.h,
				color = color3,
				z = self.haloSprite and 38 or 39,
				fade = (v22 * 0.5 + 0.5) * 0.22 + (not v23 and 0 or v23.fade)
			})
		end
	end

	local wearGlows = self.wearGlows

	if not wearGlows then
		if #wearSpecs == 0 then
			return
		end

		wearGlows = {}
		self.wearGlows = wearGlows
	end

	for i = 1, math.max(#wearSpecs, #wearGlows) do
		local wearSpec = wearSpecs[i]
		local v21 = wearGlows[i]

		if wearSpec then
			if not v21 then
				v21 = {
					glow = Glow.label(self.bodyFrame, wearSpec.z)
				}
				wearGlows[i] = v21
			end

			if Glow.take(v21, "wear") then
				local glow = v21.glow
				glow.ZIndex = wearSpec.z
				glow.ImageColor3 = wearSpec.color
				glow.Size = UDim2.fromOffset(wearSpec.w, wearSpec.h)
				glow.Position = UDim2.fromOffset(wearSpec.x, wearSpec.y)
				glow.ImageTransparency = v21.glowSpec.alpha + (wearSpec.fade or 0)
			end
		elseif v21 then
			Glow.off(v21)
		end
	end
end

function Character:placeHalo()
	local haloSprite

	if (self.auraLive or self.haloLive) and not self.lying then
		haloSprite = self.haloSprite
	end

	local haloSlot = self.haloSlot

	if haloSprite then
		if not haloSlot then
			haloSlot = Sprites.slot(self.bodyFrame, 39)
			self.haloSlot = haloSlot
		end

		local sit

		if self.seated then
			sit = self.poses.sit or v5.sit
		end

		local v21 = math.floor((os.clock() + self.twinkleSeed) * (haloSprite.fps or 5)) % #haloSprite.frames + 1
		self.sprites:apply(haloSlot, haloSprite, v21, self.facing == -1, 1, 0, not sit and 0 or sit.body)
		local tint = self.tint or color

		if haloSlot.label.ImageColor3 ~= tint then
			haloSlot.label.ImageColor3 = tint
		end
	elseif haloSlot and haloSlot.sprite then
		self.sprites:park(haloSlot)
	end
end

function Character:placeLayer(state, flag: boolean)
	local sprites = self.sprites
	sprites:apply(state.base, state.sprite, 1, flag, 1, state.ox, state.oy)

	for k, mask in state.masks do
		local group = state.groups[k]
		sprites:apply(mask, group and group.sprite, 1, flag, 1, state.ox, state.oy)
	end

	state.baked = false
end

function Character:membersFor(flag: boolean, flag2: boolean?)
	local v21 = (flag and 1 or 0) + (flag2 and 2 or 0)
	local bakeMember = self.bakeMembers[v21]

	if bakeMember then
		return bakeMember
	end

	local v22 = "back"
	local result = {}

	for _, layer in self.layers do
		local key = layer.key

		if key == "handFar" then
			v22 = "body"
		elseif key == "gun" or key == "handNear" then
			v22 = nil
		elseif key ~= "gunFar" and key ~= "armFar" and key ~= "armNear" and v22 then
			if not flag2 or key ~= "hat" then
				result[key] = v22
			end

			if flag and key == "top" then
				v22 = "head"
			end
		end
	end

	self.bakeMembers[v21] = result
	return result
end

function Character:bakeOn(): boolean
	if not (self.bakeWanted and CharacterBake.enabled()) then
		return false
	end

	if self.bakeReady then
		return true
	end

	local v21 = {}

	for _, layer in self.layers do
		local key = layer.key

		if not (layer.sprite and key ~= "gun" and key ~= "gunFar" and key ~= "armNear") then
			continue
		end

		if key == "armFar" then
			continue
		end

		table.insert(v21, layer.sprite)

		for _, group in ipairs(layer.groups) do
			table.insert(v21, group.sprite)
		end
	end

	local charExprBlink = self.sprites:get("char_expr_blink")

	if charExprBlink then
		table.insert(v21, charExprBlink)
	end

	local armSprites = self.armSprites

	if armSprites then
		for _, v22 in { armSprites.body, armSprites.swayBody, armSprites.original } do
			table.insert(v21, v22)

			for _, v23 in v22.masks or {} do
				for _, shade in v23.shades do
					table.insert(v21, self.sprites:get(shade))
				end
			end
		end
	end

	if not CharacterBake.ready(self.sprites, v21) then
		return false
	end

	self.bakeReady = true

	return true
end

function Character:bakeFor(p: string, p2: number)
	local v21 = self.bakes[p]

	if v21 then
		return v21
	end

	v21 = CharacterBake.new(self.bodyFrame, p2)

	if v21 then
		v21.label.ImageColor3 = self.tint or color
		self.bakes[p] = v21
	else
		self.bakeWanted = false
		return nil
	end

	return v21
end

local v21 = { "back", "body", "head" }
function Character:bakeLayers(p, flag: boolean)
	local colorKey = self.layerOf.head and self.layerOf.head.groups.colorKey or ""
	local v22 = true

	for _, v23 in v21 do
		local v24 = nil
		local v25 = { colorKey, flag and "F" or "R" }

		for _, layer in self.layers do
			if p[layer.key] ~= v23 then
				continue
			end

			v24 = v24 or layer

			if layer.sprite then
				table.insert(v25, `{layer.spriteKey}:{layer.ox},{layer.oy}`)
			end
		end

		local v26 = self.bakes[v23]

		if v24 then
			v26 = v26 or self:bakeFor(v23, v24.baseZ)
			local v27

			if v26 then
				local joined = table.concat(v25, "|")
				local v28

				if joined ~= v26.key then
					v28 = {}

					for _, layer in self.layers do
						if not (p[layer.key] == v23 and layer.sprite) then
							continue
						end

						table.insert(v28, { layer.sprite, layer.ox, layer.oy, flag, nil })

						for _, group in ipairs(layer.groups) do
							table.insert(v28, {
								group.sprite,
								layer.ox,
								layer.oy,
								flag,
								group.color,
								group.transparency
							})
						end
					end
				end

				v27 = v26:show(self.sprites, joined, v28)
				v26:setShown(v27)
				v22 = v22 and v26.key == joined
			else
				v27 = false
				v22 = false
			end

			for _, layer in self.layers do
				if p[layer.key] ~= v23 then
					continue
				end

				if v27 and not layer.baked then
					self.sprites:apply(layer.base, nil, 1)

					for _, mask in layer.masks do
						self.sprites:apply(mask, nil, 1)
					end

					layer.baked = true
				elseif not v27 then
					self:placeLayer(layer, flag)
				end
			end
		elseif v26 then
			v26:setShown(false)
		end
	end

	return v22
end

local v22 = { armNear = 20, armFar = 32, handNear = 44, handFar = 52 }
function Character:orderHands(flag: boolean, flag2: boolean, flag3: boolean?, p: string?, flag4: boolean?, flag5: boolean?, flag6: boolean?, flag7: boolean?)
	local layerOf = self.layerOf
	local top = layerOf.top
	local armNear = layerOf.armNear
	local armFar = layerOf.armFar
	local handFar = layerOf.handFar
	local function home(p2) -- 5 equivalent calls inferred from this helper
		if p2 then
			self:setLayerZ(p2, p2.baseZ)
		end
	end
	local hat = layerOf.hat

	if flag7 and hat then
		for k, v23 in v22 do
			self:setLayerZ(layerOf[k], hat.baseZ + 20 + v23 / 4)
		end
	elseif flag5 and top then
		for k, v23 in v22 do
			self:setLayerZ(layerOf[k], top.baseZ + v23)
		end
	else
		local v23 = (layerOf[flag3 and p == "outerGun" and "hat" or (flag or flag3) and "top" or "hat"] or layerOf.gun).baseZ + 20
		self:setLayerZ(layerOf.gun, v23)

		if flag3 then
			if flag6 and top then
				self:setLayerZ(layerOf.gunFar, top.baseZ + v22.armFar)
			else
				home(layerOf.gunFar) -- inferred equivalent call
			end

			if (flag4 or flag6) and top then
				self:setLayerZ(armNear, top.baseZ + v22.armNear)
				self:setLayerZ(layerOf.handNear, top.baseZ + v22.handNear)
			else
				home(armNear) -- inferred equivalent call
				self:setLayerZ(layerOf.handNear, v23 + 4)
			end

			self:setLayerZ(armFar, v23 + 8)
			self:setLayerZ(handFar, v23 + 12)
		else
			home(armNear) -- inferred equivalent call
			home(armFar) -- inferred equivalent call
			home(layerOf.gunFar) -- inferred equivalent call
			local v24

			if flag2 then
				v24 = v23 + 5
			else
				v24 = handFar.baseZ
			end

			self:setLayerZ(handFar, v24)
			self:setLayerZ(layerOf.handNear, v23 + 10)
		end
	end
end

function Character:setLayerZ(state, zIndex: number)
	if not state or state.z == zIndex then
		return
	end

	state.z = zIndex

	if state.pivot then
		state.pivot.ZIndex = zIndex
		return
	end

	state.base.label.ZIndex = zIndex

	for k, mask in state.masks do
		mask.label.ZIndex = zIndex + math.min(k, 19)
	end
end

function Character:layoutGun(data, flag: boolean, list, p: number)
	local sprites = self.sprites
	local unit = self.unit
	local facing = self.facing
	local sprite = data.sprite
	local pivot = data.pivot
	local grip = sprite and sprite.points and sprite.points.grip

	if not (flag and list and grip) then
		Pool.hide(pivot, udim)
		return nil, nil
	end

	Pool.show(pivot)
	local v23, v24 = self:localOf(list[1], list[2])
	pivot.Position = UDim2.fromOffset(v23 * facing, v24)
	pivot.Rotation = p * facing
	local v25 = math.round(sprite.anchor[1])
	local v26 = math.round(sprite.anchor[2])
	local v27 = -(grip[1] - v25)
	local v28 = -(grip[2] - v26)
	local v29 = v27 * facing
	sprites:apply(data.base, sprite, 1, facing == -1, 1, v29, v28)

	for k, mask in data.masks do
		local group = data.groups[k]
		sprites:apply(mask, group and group.sprite, 1, facing == -1, 1, v29, v28)
	end

	if data.heat then
		local v30 = self.gunHeat

		if v30 then
			if data == self.layerOf.gun then
				v30 = sprites:get(`gun_{self.weaponKey}_hot`)
			else
				v30 = false
			end
		end

		sprites:apply(data.heat, v30 or nil, self.gunHeat or 1, facing == -1, 1, v29, v28)
	end

	local muzzle = sprite.points.muzzle

	if not muzzle then
		return nil, nil
	end

	local v30 = muzzle[1] - grip[1]
	local v31 = muzzle[2] - grip[2]
	local v32 = math.rad(p)
	local v33 = math.cos(v32)
	local v34 = math.sin(v32)
	return (v23 + v30 * v33 - v31 * v34) * unit * facing, (v24 + v30 * v34 + v31 * v33) * unit
end

function Character.muzzleWorld(data, p: string?)
	local v23 = data.muzzleX
	local v24 = data.muzzleY

	if p == "L" and data.farMuzzleX then
		v23 = data.farMuzzleX
		v24 = data.farMuzzleY
	end

	if v23 and data.position then
		return data.position.X.Scale + v23, data.position.Y.Scale + v24
	end

	return nil, nil
end

function Character:setSpin(p: number?, value: number?)
	if p == self.spinDegrees then
		return
	end

	self.spinDegrees = p

	if not p then
		self:applyLying()
		return
	end

	local v23 = value or 14
	local v24 = math.rad(p)
	local v25 = v23 * math.sin(v24)
	local v26 = -v23 * math.cos(v24)
	self.bodyFrame.Rotation = p
	self.bodyFrame.Position = UDim2.fromOffset(math.round(-v25), (math.round(-v23 - v26)))
end

function Character:applyLying()
	if self.spinDegrees then
		return
	end

	if self.lying then
		local lie = self.poses.lie or v5.lie
		self.bodyFrame.Rotation = -90 * self.facing
		self.bodyFrame.Position = UDim2.fromOffset(0, -(lie.lift or 0))
	else
		self.bodyFrame.Rotation = 0
		self.bodyFrame.Position = UDim2.fromOffset(0, 0)
	end
end

function Character:setFacing(facing: number)
	if facing ~= self.facing then
		self.facing = facing
		self:applyLying()
		self:layout()
	end
end

function Character:updateBlink()
	local now = os.clock()

	if self.nextBlink <= now then
		self.blinkUntil = now + 0.12
		self.nextBlink = now + 2.5 + math.random() * 2.5
	end

	self:refreshExpression()
end

function Character:setPoseAim(p, aimAngle: number, kick: number, value: number?, kickHand: string?, kickGesture: string?, recoilFrame)
	self.pose = self:poseFor(p)
	local emote

	if typeof(p) == "table" then
		emote = p.emote
	end

	self.emote = emote
	local feetOverride

	if typeof(p) == "table" then
		feetOverride = p.feetOverride
	end

	self.feetOverride = feetOverride
	self.aimAngle = aimAngle
	self.kick = kick
	self.kickHeavy = value or 1
	self.kickHand = kickHand
	self.kickGesture = kickGesture
	self.recoilFrame = recoilFrame
	self.recoilSquash = not recoilFrame and 0 or recoilFrame.squash
	self.bodyKick = not (recoilFrame and recoilFrame.body > 0) and 0
		or -math.round((math.cos(aimAngle))) * recoilFrame.body

	self:updateBlink()
	self:applySway()
	self:layout()
end

function Character:setPose(p)
	self.pose = self:poseFor(p)
	local emote

	if typeof(p) == "table" then
		emote = p.emote
	end

	self.emote = emote
	self:updateBlink()
	self:applySway()
	self:layout()
end

function Character:applySway()
	local top = self.layerOf.top

	if not top or not self.names or self.armTop then
		return
	end

	local v23

	if self.topSway and self.walkFrame and v19[self.walkFrame] then
		v23 = self.topSway
	else
		v23 = self.sprites:get(self.names.top)
	end

	if top.sprite ~= v23 then
		self:setLayerSprite(top, v23)
	end
end

function Character:setAim(aimAngle: number)
	self.aimAngle = aimAngle
	self:layout()
end

function Character:setFace(p: string?)
	local hurt = p == "face_hurt"

	if hurt ~= self.hurt then
		self.hurt = hurt
		self:refreshExpression()
		self:layout()
	end
end

function Character:setExpression(expression)
	if typeof(expression) == "table" then
		expression = expression.expression
	end

	if typeof(expression) ~= "string" or not self.sprites:get("char_expr_" .. expression) then
		expression = nil
	end

	if expression ~= self.expression then
		self.expression = expression
		self:refreshExpression()
		self:layout()
	end
end

function Character.setTilt(_, _: number) end

function Character:setSeated(seated: boolean)
	if seated ~= self.seated then
		self.seated = seated
		self:layout()
	end
end

function Character:setGunHidden(gunHidden: boolean)
	self.gunHidden = gunHidden
end

function Character:setTint(tint: Color3?)
	if tint ~= self.tint then
		self.tint = tint

		for _, layer in self.layers do
			self:applyLayerColors(layer)
		end
	end
end

function Character:setFlash(p: number)
	for _, bake in self.bakes do
		bake:setFlash(p)
	end
end

function Character:setOutline(color2: Color3?, p: number?, p2: number?)
	for _, bake in self.bakes do
		bake:setOutline(color2, p, p2)
	end
end

function Character:setLying(lying: boolean)
	if lying ~= self.lying then
		self.lying = lying
		self:applyLying()
		self.shadow.label.Visible = not lying
		self:refreshExpression()
		self:layout()
	end
end

function Character:setLift(lift: number)
	if lift ~= self.lift then
		self.lift = lift
		local sprites = self.sprites
		sprites:apply(self.shadow, sprites:get("char_shadow"), 1, false, 1, 0, sprites:px(lift))
	end
end

function Character:setPosition(udim2: UDim2)
	local sprites = self.sprites
	local udim3 = UDim2.new(
		sprites:snap(udim2.X.Scale) + (self.bodyKick or 0) * sprites.unit,
		udim2.X.Offset,
		sprites:snap(udim2.Y.Scale),
		udim2.Y.Offset
	)

	if udim3 ~= self.position then
		self.position = udim3
		self.root.Position = udim3
	end
end

function Character:setDepth(p: number)
	if p ~= self.depth then
		self.depth = p
		self.root.ZIndex = p
	end
end

function Character:fitUi(p: number, flag: boolean?)
	local parent = self.root.Parent
	local uiScales = {}

	while parent do
		local uiScale = parent:FindFirstChildOfClass("UIScale")

		if uiScale then
			table.insert(uiScales, uiScale)
		end

		parent = parent.Parent
	end

	local function refit()
		local v23 = 1

		for _, v24 in uiScales do
			v23 *= v24.Scale
		end

		if v23 > 0 then
			local v24 = p / 44 * v23
			local v25

			if flag then
				v25 = math.floor(v24 + 0.5)
			else
				v25 = math.floor(v24)
			end

			local v26 = math.max(1, v25)
			self.rootScale.Scale = v26 / v23

			if self.onFit then
				self.onFit(self.rootScale.Scale)
			end
		end
	end
	self.refit = refit

	for _, v23 in uiScales do
		table.insert(self.connections, v23:GetPropertyChangedSignal("Scale"):Connect(refit))
	end

	refit()
end

function Character.artBounds(p)
	local v23 = nil
	local v24 = nil

	for _, layer in p.layers do
		local sprite = layer.sprite

		if layer.pivot or not sprite or not sprite.frames then
			continue
		end

		local frame = sprite.frames[1]
		local v25 = (layer.oy or 0) + (frame[6] or 0) - math.round(sprite.anchor[2])

		if v23 then
			v23 = math.min(v23, v25)
		else
			v23 = v25
		end

		if v24 then
			v24 = math.max(v24, v25 + frame[4])
		else
			v24 = v25 + frame[4]
		end
	end

	return v23, v24
end

function Character.releaseBake(data)
	for _, v23 in data.wearGlows or {} do
		Glow.off(v23)
	end

	if next(data.bakes) == nil then
		return
	end

	for _, bake in data.bakes do
		bake:destroy()
	end

	table.clear(data.bakes)

	for _, layer in data.layers do
		layer.baked = false
	end
end

function Character:release()
	for _, connection in self.connections do
		connection:Disconnect()
	end

	table.clear(self.connections)

	if self.retryConnection then
		self.retryConnection:Disconnect()
		self.retryConnection = nil
	end

	for _, bake in self.bakes do
		bake:destroy()
	end

	table.clear(self.bakes)

	if self.aura then
		self.aura:destroy()
		self.aura = nil
	end

	if self.trailAura then
		self.trailAura:destroy()
		self.trailAura = nil
	end

	for _, v23 in self.wearGlows or {} do
		Glow.off(v23)
	end
end

function Character:destroy()
	self:release()
	self.root:Destroy()
end

function Character:setGround(groundLayer, glowLayer)
	if groundLayer ~= self.groundLayer or glowLayer ~= self.glowLayer then
		self.groundLayer = groundLayer
		self.glowLayer = glowLayer

		if self.aura then
			self.aura:destroy()
			self.aura = nil
		end

		if self.trailAura then
			self.trailAura:destroy()
			self.trailAura = nil
		end
	end
end

function Character:stepAura(p: number, p2: number, p3: number, p4: number?, p5: number?, flag: boolean?, p6: number?)
	self.auraLive = self.auraEffect ~= nil and p3 > 0
	self:placeHalo()

	if self.auraEffect and not (p3 <= 0) then
		if not self.aura then
			self.aura = Aura.new(self.sprites, self.root, self.auraEffect, self.groundLayer)
		end

		self.aura:update(p, p2, p3, p4, p5, flag, self.facing)
	elseif self.aura then
		self.aura:clear()
	end

	local v23 = p6 or p3

	if self.trailEffect and not (v23 <= 0) then
		if not self.trailAura then
			local v24

			if self.glowLayer and Aura.glows(self.trailEffect) then
				v24 = self.glowLayer
			else
				v24 = self.groundLayer
			end

			self.trailAura = Aura.new(self.sprites, self.root, self.trailEffect, v24)
		end

		local trailColor = self.look and self.look.trailColor
		local trailAura = self.trailAura

		if typeof(trailColor) ~= "Color3" or not Looks.trailPalette(self.trailEffect) then
			trailColor = nil
		end

		trailAura:setColor(trailColor)
		self.trailAura:update(p, p2, v23, p4, p5, flag, self.facing)
	elseif self.trailAura then
		self.trailAura:clear()
	end
end

function Character:setHaloLive(haloLive: boolean)
	if self.haloLive == haloLive then
		return
	end

	self.haloLive = haloLive
	self:placeHalo()
end

function Character:clearAura()
	self.auraLive = false
	self:placeHalo()

	if self.aura then
		self.aura:clear()
	end

	if self.trailAura then
		self.trailAura:clear()
	end
end

function Character.walkPose(walk: number)
	return { walk = walk }
end

function Character.idlePose(idle: number)
	return { idle = idle }
end

function Character.sitPose(idle: number)
	return { idle = idle }
end

return Character