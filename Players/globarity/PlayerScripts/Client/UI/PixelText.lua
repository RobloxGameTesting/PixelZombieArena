local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local PixelUi = require(script.Parent.PixelUi)
local InputMode = require(script.Parent.Parent.InputMode)
local Style = require(script.Parent.Style)

local v = { title = 20, body = 20 }
local v2 = { title = 30, body = 28 }

local v3 = {
	10,
	20,
	30,
	40,
	50,
	60,
	70,
	80,
	90,
	100
}
local v4 = { 12, 16, 20, 28, 44, 56, 72, 88 }

local PixelText = {}
PixelText.GRID = 10
local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })

local function sameFont(data, data2): boolean -- 3 equivalent calls inferred from this helper
	return data.Family == data2.Family and data.Weight == data2.Weight and data.Style == data2.Style
end

local function allPixel(): boolean -- 2 equivalent calls inferred from this helper
	return Style.bodyFont() ~= nil
end

local function isBody(p): boolean -- 3 equivalent calls inferred from this helper
	return p.Family == Style.BODY_FONT.Family
end

local function cellOf(pixelFont): number -- 1 equivalent call inferred from this helper
	if isBody(pixelFont) then -- inferred equivalent call
		return 0.06875
	end

	return 0.1
end

local function sizesOf(pixelFont) -- 1 equivalent call inferred from this helper
	if isBody(pixelFont) then -- inferred equivalent call
		return v4
	end

	return v3
end

local function isTouch()
	if RunService:IsStudio() and (Players.LocalPlayer:GetAttribute("DevTouch") or UserInputService.TouchEnabled) then
		return true
	end

	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function PixelText.smoothText(): boolean
	return true
end

local function upsizeSmall() -- 1 equivalent call inferred from this helper
	return allPixel() and not PixelText.smoothText() -- inferred equivalent call
end

local function minPixel(pixelFont) -- 1 equivalent call inferred from this helper
	if allPixel() then -- inferred equivalent call
		local v5 = if InputMode.tenFoot() then v2 else v

		if isBody(pixelFont) then -- inferred equivalent call
			return v5.body
		end

		return v5.title
	else
		return if PixelText.smoothText() then 10 else 20
	end
end

function PixelText.isPixel(p): boolean
	local family = p.FontFace.Family
	local bodyFont = Style.bodyFont()

	if family == Style.PIXEL_FONT.Family then
		return true
	elseif bodyFont == nil then
		return false
	else
		return family == bodyFont.Family
	end
end

local function setFont(instance, p, data) -- 2 equivalent calls inferred from this helper
	p.font = data

	if not sameFont(instance.FontFace, data) then -- inferred equivalent call
		instance.FontFace = data
	end
end

local function setSize(instance, p, p2: number) -- 4 equivalent calls inferred from this helper
	local v5 = math.clamp(math.round(p2), 1, 100)
	p.written = v5

	if instance.TextSize ~= v5 then
		instance.TextSize = v5
	end
end

local function fits(instance, data, flag: boolean)
	local textBounds = instance.TextBounds
	local v5 = not flag and 0 or textBounds.Y * cellOf(data.pixelFont) -- inferred equivalent call

	if data.room then
		local room = data.room()
		return room <= 0 or textBounds.X <= room + v5
	end

	local absoluteSize = instance.AbsoluteSize

	if instance.AutomaticSize ~= Enum.AutomaticSize.None or absoluteSize.X <= 0 then
		return true
	end

	if instance.TextTruncate ~= Enum.TextTruncate.None then
		return instance.TextFits
	end

	if instance.TextWrapped and flag and sameFont(data.pixelFont, Style.BODY_FONT) and data.product then -- inferred equivalent call
		local maxValue = 0
		local v6

		if instance.RichText then
			v6 = string.gsub(instance.Text, "<[^>]*>", "")
		else
			v6 = instance.Text
		end

		for k in string.gmatch(v6, "%S+") do
			maxValue = math.max(maxValue, utf8.len(k) or #k)
		end

		if maxValue * 0.56 * instance.TextSize * data.product > absoluteSize.X + v5 then
			return false
		end
	end

	if instance.TextWrapped or not flag then
		return instance.TextFits
	end

	return textBounds.X <= absoluteSize.X + v5 and textBounds.Y <= absoluteSize.Y + 2 * v5
end

local function snap(instance)
	local v5 = object[instance]

	if not v5 or instance.Text == "" then
		return
	end

	local product = v5.product

	if not product or product <= 0 then
		return
	end

	local v6 = sizesOf(v5.pixelFont) -- inferred equivalent call
	local v7 = minPixel(v5.pixelFont) -- inferred equivalent call
	local v8

	if v5.scaled then
		local uiTextSizeConstraint = instance:FindFirstChildOfClass("UITextSizeConstraint")
		v8 = math.min(instance.AbsoluteSize.Y, not uiTextSizeConstraint and 100 or uiTextSizeConstraint.MaxTextSize) + 0.1
	else
		v8 = v5.design * product
	end

	local v9 = 0

	for k, v10 in v6 do
		if v5.scaled then
			if v10 <= v8 then
				v9 = k
			end
		elseif v9 == 0 or math.abs(v10 - v8) <= math.abs(v6[v9] - v8) then
			v9 = k
		end
	end

	if upsizeSmall() then -- inferred equivalent call
		while v9 < #v6 and (v9 == 0 or v6[v9] < v7) do
			v9 += 1
		end
	end

	if v9 > 0 and v7 <= v6[v9] then
		setFont(instance, v5, v5.pixelFont) -- inferred equivalent call

		if v5.scaled then
			instance.TextScaled = false
		end

		for i = v9, 1, -1 do
			if v6[i] < v7 then
				break
			end

			setSize(instance, v5, v6[i] / product) -- inferred equivalent call

			if fits(instance, v5, true) then
				return
			end
		end

		if instance.TextTruncate ~= Enum.TextTruncate.None and not v5.scaled then
			for i = 1, #v6 do
				if v7 <= v6[i] then
					setSize(instance, v5, v6[i] / product) -- inferred equivalent call
					return
				end
			end
		end
	end

	setFont(instance, v5, Style.normalFont.heavy) -- inferred equivalent call

	if v5.scaled then
		instance.TextScaled = true
		return
	end

	setSize(instance, v5, v5.design) -- inferred equivalent call
	local floor = v5.floor

	if floor then
		while floor < instance.TextSize and not fits(instance, v5, false) do
			setSize(instance, v5, instance.TextSize - 1) -- inferred equivalent call
		end
	end
end

local function register(instance)
	local v5 = object[instance]

	if v5 then
		return v5
	end

	local v6 = {
		design = instance.TextSize,
		pixelFont = instance.FontFace,
		scaled = instance.TextScaled or nil
	}

	object[instance] = v6
	instance:GetPropertyChangedSignal("TextSize"):Connect(function()
		local v7 = object[instance]

		if v7 and instance.TextSize ~= v7.written then
			v7.design = instance.TextSize
			snap(instance)
		end
	end)
	instance:GetPropertyChangedSignal("Text"):Connect(function()
		snap(instance)
	end)
	PixelUi.follow(instance, function(product)
		local v7 = object[instance]

		if v7 then
			v7.product = product
			snap(instance)
		end
	end)
	return v6
end

local function watch(instance)
	if
		not (instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox"))
		or object2[instance]
		or instance:GetAttribute("PixelTextSkip") == true
	then
		return
	end

	object2[instance] = true

	if PixelText.isPixel(instance) then
		register(instance)
	end

	instance:GetPropertyChangedSignal("FontFace"):Connect(function()
		local v5 = object[instance]

		if v5 and v5.font and sameFont(instance.FontFace, v5.font) then -- inferred equivalent call
			return
		end

		if PixelText.isPixel(instance) then
			local register_2 = register(instance)
			register_2.pixelFont = instance.FontFace
			snap(instance)
		elseif v5 then
			object[instance] = nil
			instance.TextSize = v5.design
		end
	end)
end

function PixelText.fit(p, design: number, floor: number, room, p2)
	watch(p)
	local v5 = register(p)
	v5.design = design
	v5.floor = floor
	v5.room = room
	local flag = false

	(p2 or p):GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if flag then
			return
		end

		flag = true
		task.delay(0.15, function()
			flag = false

			if p.Parent then
				snap(p)
			end
		end)
	end)
	snap(p)
end

function PixelText.refit(p)
	snap(p)
end

local flag = false

function PixelText.start(folder)
	if flag then
		return
	end

	flag = true

	for _, descendant in folder:GetDescendants() do
		watch(descendant)
	end

	folder.DescendantAdded:Connect(watch)
	task.spawn(function()
		for _, font in { Style.PIXEL_FONT, Style.normalFont.heavy, Style.bodyFont() or Style.PIXEL_FONT } do
			local getTextBoundsParams = Instance.new("GetTextBoundsParams")
			getTextBoundsParams.Text = "0"
			getTextBoundsParams.Font = font
			getTextBoundsParams.Size = 10
			pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)
		end

		for k in object do
			snap(k)
		end
	end)
end

return PixelText