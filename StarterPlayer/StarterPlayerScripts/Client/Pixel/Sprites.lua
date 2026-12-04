local PixelArt = require(script.Parent.Parent.PixelArt)
local Pool = require(script.Parent.Parent.Util.Pool)

local udim = UDim2.fromOffset(-100000, -100000)

local Sprites = {}
Sprites.__index = Sprites

local v = {
	"charLayers",
	"charItems",
	"charBase",
	"charPoses",
	"charFps",
	"charAim",
	"charArmAim",
	"charAnchor"
}

local v2 = {
	gun_syringePistol = "gun_rivetPistol",
	icon_syringePistol = "icon_rivetPistol",
	fx_proj_syringe = "fx_proj_rivet",
	gun_shrinkRay = "gun_scanRifle",
	icon_shrinkRay = "icon_scanRifle",
	fx_proj_shrink = "fx_proj_scan",
	gun_xmasCaneSniper = "gun_sniperRifle",
	icon_xmasCaneSniper = "icon_sniperRifle",
	gun_xmasSnowLauncher = "gun_grenadeLauncher",
	icon_xmasSnowLauncher = "icon_grenadeLauncher",
	gun_xmasTreeSmg = "gun_smg",
	icon_xmasTreeSmg = "icon_smg"
}

local function covered(module)
	local v3 = module.charPoses ~= nil
	local result = {}

	for k, sprite in module.sprites do
		local sheet = module.sheets[sprite.sheet]
		local v4

		if sheet == nil then
			v4 = false
		elseif sheet.editable == nil then
			if sheet.image == nil then
				v4 = false
			else
				v4 = sheet.image ~= ""
			end
		else
			v4 = true
		end

		if not (v4 and (v3 or string.sub(k, 1, 5) ~= "char_")) then
			continue
		end

		result[k] = true

		if not string.match(k, "^zombie_%w+$") or module.sprites[`{k}_flash`] then
			continue
		end

		result[`{k}_flash`] = true
	end

	return result
end

local function merge(module, data)
	local v3 = module.charPoses ~= nil
	local v4 = if v3 then module else data
	local result = { sheets = {}, sprites = {}, palettes = {} }

	for _, v5 in v do
		result[v5] = v4[v5]
	end

	for k, sheet in data.sheets do
		result.sheets[k] = sheet
	end

	for k, sheet in module.sheets do
		result.sheets[k] = sheet
	end

	for k, sprite in data.sprites do
		result.sprites[k] = sprite
	end

	for k, sprite in module.sprites do
		local sheet = module.sheets[sprite.sheet]
		local v5

		if sheet == nil then
			v5 = false
		elseif sheet.editable == nil then
			if sheet.image == nil then
				v5 = false
			else
				v5 = sheet.image ~= ""
			end
		else
			v5 = true
		end

		if not (v5 and (v3 or string.sub(k, 1, 5) ~= "char_")) then
			continue
		end

		result.sprites[k] = sprite

		local formatted = `{k}_flash`

		if not string.match(k, "^zombie_%w+$") or module.sprites[formatted] then
			continue
		end

		result.sprites[formatted] = nil
	end

	local v5, v6

	if v3 then
		v5 = module
		v6 = data
	else
		v5 = data
		v6 = module
	end

	for k, v7 in v6.palettes or {} do
		result.palettes[k] = v7
	end

	for k, v7 in v5.palettes or {} do
		result.palettes[k] = v7
	end

	result.zoom = module.zoom or data.zoom

	local RunService = game:GetService("RunService")

	if RunService:IsStudio() then
		local v7 = {}

		for k, sheet in module.sheets do
			if sheet.editable == nil and (sheet.image == nil or sheet.image == "") then
				table.insert(v7, k)
			end
		end

		if #v7 > 0 then
			table.sort(v7)
			warn(`[Pixel] art sheets without an image id (drawn with placeholder art until uploaded): {table.concat(v7, ", ")}`)
		end
	end

	for k, v7 in v2 do
		if result.sprites[k] or not result.sprites[v7] then
			continue
		end

		result.sprites[k] = result.sprites[v7]
	end

	return result
end

local function buildPlaceholder(Placeholder, p: number?, p2)
	local success, result = pcall(Placeholder.build, p, p2)

	if success then
		return result
	end

	PixelArt.reportFailure("Sheets", tostring(result), true)
	return { sheets = {}, sprites = {}, palettes = {} }
end

function Sprites.load()
	local self = setmetatable({}, Sprites)

	local parent = script.Parent.Parent
	local v3

	if workspace:GetAttribute("PixelSheet") == "old" then
		v3 = parent:FindFirstChild("PixelSprites")
	else
		v3 = parent:FindFirstChild("PixelSpritesB") or parent:FindFirstChild("PixelSprites")
	end

	local Placeholder = require(script.Parent.Placeholder)

	if v3 and workspace:GetAttribute("PixelPlaceholder") ~= true then
		local module = require(v3)
		local unit = nil

		for _, sheet in module.sheets do
			unit = sheet.unit
			break
		end

		self.data = merge(module, buildPlaceholder(Placeholder, unit, covered(module)))
	else
		self.data = buildPlaceholder(Placeholder)
	end

	self.unit = 2

	for _, sheet in self.data.sheets do
		if not sheet.editable or sheet.content then
			continue
		end

		sheet.content = Content.fromObject(sheet.editable)
	end

	for _, sheet in self.data.sheets do
		self.unit = sheet.unit or self.unit

		if not sheet.editable then
			break
		end
	end

	return self
end

local loaded = nil
local v3 = nil
function Sprites.shared()
	local formatted = `{workspace:GetAttribute("PixelSheet")}|{workspace:GetAttribute("PixelPlaceholder")}`

	if not loaded or formatted ~= v3 then
		loaded = Sprites.load()
		v3 = formatted
	end

	local MapSwitch = require(script.Parent.MapSwitch)
	MapSwitch.apply(loaded)
	return loaded
end

function Sprites:comboPrefixes()
	local result = self.comboSet

	if result then
		return result
	end

	result = {}

	for k in self.data.sprites do
		local v4 = string.find(k, "@", 1, true)

		while v4 do
			result[string.sub(k, 1, v4 - 1)] = true
			v4 = string.find(k, "@", v4 + 1, true)
		end
	end

	self.comboSet = result

	return result
end

function Sprites.get(p, p2: string)
	local swap = p.swap

	return swap and swap[p2] or p.data.sprites[p2]
end

local v4 = { "camp_", "map_Camp", "hall_" }
function Sprites:setTheme(theme: string?)
	if theme == self.theme then
		return
	end

	self.theme = theme
	self.swap = nil

	if not theme then
		return
	end

	local v5 = "_" .. theme
	local sprites = nil

	for k, sprite in self.data.sprites do
		if not (#k > #v5 and string.sub(k, -#v5) == v5) then
			continue
		end

		local v6 = string.sub(k, 1, #k - #v5)

		for _, v7 in v4 do
			if string.sub(v6, 1, #v7) == v7 then
				sprites = sprites or {}
				sprites[v6] = sprite
				break
			end
		end
	end

	self.swap = sprites
end

function Sprites.palette(p, p2: string, p3: string?)
	local v5 = p.data.palettes and p.data.palettes[p2]

	if not v5 then
		return nil
	end

	local v6 = p3 and v5[p3] or v5.Default

	if not v6 then
		local _
		_, v6 = next(v5)
	end

	return v6
end

function Sprites.fps(p, p2: string?, p3: number)
	local fps = p and p.fps

	if typeof(fps) == "number" then
		return fps
	end

	if typeof(fps) == "table" and p2 and typeof(fps[p2]) == "number" then
		return fps[p2]
	end

	return p3
end

function Sprites.holder(p, parent, value: number?)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(0, 0)
	frame.BackgroundTransparency = 1
	frame.ZIndex = value or 1
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = p.unit
	uiScale.Parent = frame
	frame.Parent = parent
	return frame
end

function Sprites.px(p, p2: number)
	return (math.round(p2 / p.unit))
end

function Sprites.slot(parent, value: number?)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	imageLabel.ZIndex = value or 1
	imageLabel.Size = UDim2.fromOffset(0, 0)
	imageLabel.Parent = parent
	return {
		label = imageLabel,
		sheet = nil,
		sprite = nil,
		frame = 0,
		flipped = false,
		scale = 1,
		ox = 0,
		oy = 0
	}
end

local function anchorOf(sprite) -- 1 equivalent call inferred from this helper
	return math.round(sprite.anchor[1]), (math.round(sprite.anchor[2]))
end

function Sprites.apply(p, state, sprite, frame: number, flag: boolean?, value: number?, value2: number?, value3: number?)
	local flipped = flag == true
	local scale = value or 1
	local ox = value2 or 0
	local oy = value3 or 0

	if
		state.sprite == sprite
		and state.frame == frame
		and state.flipped == flipped
		and state.scale == scale
		and state.ox == ox
		and state.oy == oy
	then
		return
	end

	local label = state.label

	if sprite then
		local v5 = #sprite.frames
		local v6 = (frame - 1) % v5 + 1
		local frame2 = sprite.frames[v6]
		local sheet = sprite.sheet

		if state.sheet ~= sheet then
			state.sheet = sheet
			local sheet2 = p.data.sheets[sheet]

			if sheet2.content then
				label.ImageContent = sheet2.content
			else
				label.Image = sheet2.image
			end
		end

		local v7 = frame2[3]
		local v8 = frame2[4]

		local v9 = frame2[5] or 0
		local v10 = frame2[6] or 0
		local v11, v12 = anchorOf(sprite) -- inferred equivalent call
		label.Size = UDim2.fromOffset(v7 * scale, v8 * scale)

		if flipped then
			label.Position = UDim2.fromOffset(ox + (v11 - v9 - v7) * scale, oy + (v10 - v12) * scale)
			label.ImageRectOffset = Vector2.new(frame2[1] + v7, frame2[2])
			label.ImageRectSize = Vector2.new(-v7, v8)
		else
			label.Position = UDim2.fromOffset(ox + (v9 - v11) * scale, oy + (v10 - v12) * scale)
			label.ImageRectOffset = Vector2.new(frame2[1], frame2[2])
			label.ImageRectSize = Vector2.new(v7, v8)
		end

		label.Visible = true
		state.sprite = sprite
		state.frame = frame
		state.flipped = flipped
		state.scale = scale
		state.ox = ox
		state.oy = oy
	else
		state.sprite = nil

		if label.Visible then
			Pool.hide(label, udim)
		end
	end
end

function Sprites:reset()
	self.sprite = nil
end

function Sprites.park(_, p)
	p.sprite = nil
	local label = p.label

	if not label.Visible then
		return
	end

	Pool.hide(label, udim)
end

function Sprites.snap(p, p2: number)
	return math.round(p2 / p.unit) * p.unit
end

return Sprites