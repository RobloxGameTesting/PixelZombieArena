local LowEnd = require(script.Parent.Parent.LowEnd)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)

local HolidayDeco = {}

HolidayDeco.RED = Color3.fromRGB(206, 40, 52)
HolidayDeco.GOLD = Color3.fromRGB(255, 206, 84)
HolidayDeco.SNOW = Color3.fromRGB(246, 250, 255)
HolidayDeco.OUTLINE = Color3.fromRGB(14, 12, 20)
HolidayDeco.TOKEN_ICON = "gingerbread"
HolidayDeco.TOKEN_COLOR = Color3.fromRGB(240, 176, 112)

function HolidayDeco:tokenIcon()
	if Kit.hasIcon(HolidayDeco.TOKEN_ICON) then
		Kit.setIcon(self, HolidayDeco.TOKEN_ICON)
		self.ImageColor3 = Color3.new(1, 1, 1)
	else
		Kit.setIcon(self, "star")
		self.ImageColor3 = HolidayDeco.TOKEN_COLOR
	end

	Kit.snapIcon(self)
end

function HolidayDeco.tokenParts(text: string)
	local icon = Kit.hasIcon(HolidayDeco.TOKEN_ICON)

	local v = {
		icon = not icon and "star" or HolidayDeco.TOKEN_ICON,
		tint = 0
	}
	local tint

	if not icon then
		tint = HolidayDeco.TOKEN_COLOR
	end

	v.tint = tint
	return {
		v,
		{ text = text, display = true, color = HolidayDeco.TOKEN_COLOR }
	}
end

local function noise(i: number, p: number) -- 8 equivalent calls inferred from this helper
	local v = math.sin(i * 12.9898 + p * 78.233) * 43758.5453
	return v - math.floor(v)
end

function HolidayDeco.snowfall(parent, p: number?, value: number?)
	local v = p or LowEnd.pick(26, 16, 10)
	local v2 = Create("Frame", {
		Name = "Snowfall",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = value or 0,
		Parent = parent
	})

	local flakes = {}

	for i = 1, v do
		local v3 = math.floor(noise(i, 8) * 10 + 8) -- inferred equivalent call
		local label = Kit.icon("fxSnowflake", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(noise(i, 9), noise(i, 10)), -- inferred equivalent call
			Size = UDim2.fromOffset(v3, v3),
			ZIndex = value or 0,
			Parent = v2
		})
		label.ImageTransparency = noise(i, 11) * 0.4 + 0.25 -- inferred equivalent call
		local v4 = {
			label = label,
			x = noise(i, 9), -- inferred equivalent call
			y = noise(i, 10), -- inferred equivalent call
			speed = noise(i, 12) * 0.05 + 0.04, -- inferred equivalent call
			sway = noise(i, 13) * 6 -- inferred equivalent call
		}
		table.insert(flakes, v4)
	end

	return { layer = v2, flakes = flakes }
end

function HolidayDeco.updateSnow(p, p2: number, p3: number)
	if not p or LowEnd.low() then
		return
	end

	for _, flake in p.flakes do
		flake.y += flake.speed * p2

		if flake.y > 1.05 then
			flake.y -= 1.1
		end

		local v = flake.x + math.sin(p3 * 0.8 + flake.sway) * 0.012
		flake.label.Position = UDim2.fromScale(v, flake.y)
	end
end

return HolidayDeco