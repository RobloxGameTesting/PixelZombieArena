local PartsCharacter = require(script.Parent.PartsCharacter)
local PixelArt = require(script.Parent.PixelArt)

local v = {
	head = { top = 6, bottom = 30 },
	face = { top = 13, bottom = 29 },
	hat = { top = 0, bottom = 30 },
	body = { top = 6, bottom = 42 },
	feet = { top = 28, bottom = 42 },
	top = { top = 24, bottom = 40 },
	bottom = { top = 32, bottom = 43 },
	legs = { top = 28, bottom = 43 },
	shoes = { top = 36, bottom = 43 },
	aura = { top = -4, bottom = 42 }
}

local v2 = nil

local function pixel() -- 4 equivalent calls inferred from this helper
	if not v2 then
		local Character = require(script.Parent.Pixel.Character)
		local Sprites = require(script.Parent.Pixel.Sprites)
		v2 = Character.bind(Sprites.shared())
	end

	return v2
end

local CharacterArt = {}

function CharacterArt.pixel()
	return PixelArt.enabled()
end

function CharacterArt.class(flag: boolean?)
	if flag == nil then
		flag = PixelArt.enabled()
	end

	if not flag then
		return PartsCharacter
	end

	return pixel() -- inferred equivalent call
end

function CharacterArt.ui(p, p2, p3: number, flag: boolean?)
	if not PixelArt.enabled() then
		return PartsCharacter.new(p, p2, p3)
	end

	return pixel().newUi(p, p2, p3, flag) -- inferred equivalent call
end

function CharacterArt.pixelCard(parent, p, p2: string, vector2: Vector2, value: number?, value2: number?, flag: boolean?)
	local v3 = v[p2] or v.body

	local v4 = v3.bottom - v3.top
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(0, 0)
	frame.BackgroundTransparency = 1
	frame.ZIndex = value2 or 1
	frame.Parent = parent
	local ui = pixel().newUi(frame, p, (vector2.Y - (value or 4) * 2) / v4 * 44, flag) -- inferred equivalent call
	local function place(scale: number) -- 1 equivalent call inferred from this helper
		local v5 = (vector2.Y - v4 * scale) / 2
		frame.Position = UDim2.fromOffset(vector2.X / 2, v5 + (42 - v3.top) * scale)
	end
	ui.onFit = place
	place(ui.rootScale.Scale) -- inferred equivalent call
	ui:setPose(pixel().idlePose(0)) -- inferred equivalent call
	return ui
end

return CharacterArt