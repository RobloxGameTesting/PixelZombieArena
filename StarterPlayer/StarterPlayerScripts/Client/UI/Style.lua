local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

local Style = {}

local v = {
	ko = true,
	ja = true,
	zh = true,
	th = true,
	ar = true,
	hi = true,
	ru = true,
	uk = true,
	el = true,
	he = true,
	bn = true,
	km = true,
	my = true,
	ka = true,
	kk = true,
	sr = true,
	si = true
}

local function nonLatin(): boolean
	local result

	if RunService:IsStudio() then
		result = workspace:GetAttribute("FontLocale")

		if typeof(result) ~= "string" then
			result = nil
		end
	end

	if not result then
		local success
		success, result = pcall(function()
			return LocalizationService.RobloxLocaleId
		end)

		if not success then
			result = nil
		end
	end

	local v2

	if typeof(result) == "string" then
		v2 = string.match(string.lower(result), "^(%a+)")
	else
		v2 = false
	end

	return v2 ~= nil and v[v2] == true
end

Style.nonLatin = nonLatin()
local display

if Style.nonLatin then
	display = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
else
	display = Font.new("rbxasset://fonts/families/FredokaOne.json")
end

Style.font = {
	display = display,
	heavy = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold),
	bold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
	medium = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
}

Style.PIXEL_FONT = Font.fromId(12187371840, Enum.FontWeight.Regular)
Style.BODY_FONT = Font.new("rbxasset://fonts/families/PressStart2P.json")

Style.normalFont = {
	display = Style.font.display,
	heavy = Style.font.heavy,
	bold = Style.font.bold,
	medium = Style.font.medium
}

local v2 = false

function Style.bodyFont()
	return if v2 then Style.BODY_FONT else nil
end

function Style.setPixelFont(flag: boolean)
	v2 = flag
	local font = Style.font
	local display2

	if flag then
		display2 = Style.PIXEL_FONT
	else
		display2 = Style.normalFont.display
	end

	font.display = display2
	local font2 = Style.font
	local heavy

	if flag then
		heavy = Style.PIXEL_FONT
	else
		heavy = Style.normalFont.heavy
	end

	font2.heavy = heavy
	local font3 = Style.font
	local bold = if flag then Style.BODY_FONT else Style.normalFont.bold
	font3.bold = bold
	local font4 = Style.font
	local medium

	if flag then
		medium = Style.BODY_FONT
	else
		medium = Style.normalFont.medium
	end

	font4.medium = medium
end

Style.color = {
	panel = Color3.fromRGB(26, 30, 41),
	panelTop = Color3.fromRGB(38, 44, 60),
	panelEdge = Color3.fromRGB(10, 12, 18),
	header = Color3.fromRGB(44, 52, 72),
	inset = Color3.fromRGB(16, 19, 27),
	overlay = Color3.fromRGB(6, 8, 12),
	text = Color3.fromRGB(246, 247, 251),
	textDim = Color3.fromRGB(166, 175, 196),
	textDark = Color3.fromRGB(34, 28, 12),
	primary = Color3.fromRGB(86, 198, 102),
	primaryLip = Color3.fromRGB(44, 124, 58),
	secondary = Color3.fromRGB(74, 84, 108),
	secondaryLip = Color3.fromRGB(42, 48, 66),
	accent = Color3.fromRGB(255, 202, 72),
	accentLip = Color3.fromRGB(190, 132, 26),
	guide = Color3.fromRGB(0, 255, 110),
	danger = Color3.fromRGB(236, 84, 74),
	dangerLip = Color3.fromRGB(148, 40, 36),
	info = Color3.fromRGB(84, 158, 240),
	infoLip = Color3.fromRGB(40, 92, 170),
	diamond = Color3.fromRGB(56, 206, 255),
	money = Color3.fromRGB(84, 255, 64),
	hp = Color3.fromRGB(98, 222, 104),
	hpLow = Color3.fromRGB(240, 88, 76),
	hpTrail = Color3.fromRGB(255, 236, 200),
	boss = Color3.fromRGB(226, 62, 72),
	selected = Color3.fromRGB(255, 208, 84),
	wave = Color3.fromRGB(255, 214, 24),
	clear = Color3.fromRGB(48, 245, 100),
	alert = Color3.fromRGB(255, 128, 24),
	revive = Color3.fromRGB(60, 182, 255),
	buy = Color3.fromRGB(64, 212, 255),
	deny = Color3.fromRGB(255, 52, 40)
}

Style.radius = {
	bar = UDim.new(0, 3),
	small = UDim.new(0, 0),
	medium = UDim.new(0, 0),
	large = UDim.new(0, 0),
	round = UDim.new(0.5, 0)
}

Style.textSize = {
	hint = 14,
	small = 16,
	body = 18,
	button = 22,
	title = 26,
	big = 34,
	banner = 46
}

Style.buttonLip = 5
Style.panelTransparency = 0.12

return Style