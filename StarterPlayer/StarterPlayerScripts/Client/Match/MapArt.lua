local Create = require(script.Parent.Parent.UI.Create)
local Fx = require(script.Parent.Parent.Fx)
local Shapes = require(script.Parent.Parent.Shapes)

local outline = Shapes.OUTLINE
local line = Shapes.LINE

local v = {}

local color = Color3.fromRGB(146, 108, 66)
local color2 = Color3.fromRGB(176, 134, 86)
local color3 = Color3.fromRGB(98, 70, 42)
local color4 = Color3.fromRGB(178, 158, 114)
local color5 = Color3.fromRGB(148, 128, 90)
local color6 = Color3.fromRGB(204, 186, 142)

local MapArt = {}

function MapArt.place(parent, p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, p5)
	local v2 = p5 or v
	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromOffset(p3, p4),
		Rotation = v2.rotation or 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = 0
	}

	if v2.colors then
		backgroundColor = Color3.new(1, 1, 1)
	end

	v3.BackgroundColor3 = backgroundColor
	v3.BackgroundTransparency = v2.transparency or 0

	v3.ZIndex = v2.z or 1
	v3.Parent = parent
	local parent2 = Create("Frame", v3)

	if v2.round then
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	elseif v2.corner then
		Create("UICorner", { CornerRadius = UDim.new(0, v2.corner), Parent = parent2 })
	end

	local color7 = v2.stroke

	if not color7 then
		color7 = if v2.outline then outline else nil
	end

	if color7 then
		Create("UIStroke", {
			Color = color7,
			Thickness = v2.strokeThickness or line,
			Transparency = v2.strokeTransparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent2
		})
	end

	if v2.colors or v2.fade then
		Create("UIGradient", {
			Color = v2.colors,
			Transparency = v2.fade,
			Rotation = v2.gradientRotation or 90,
			Parent = parent2
		})
	end

	return parent2
end

local place = MapArt.place

function MapArt.group(p, p2: number, p3: number, p4: number)
	local v2 = math.rad(p4)
	local v3 = math.round((math.cos(v2)))
	local v4 = math.round((math.sin(v2)))
	return function(p5: number, p6: number, p7: number, p8: number, color7: Color3, p9)
		local clone = table.clone(p9 or v)
		clone.rotation = p4 + (clone.rotation or 0)
		return place(p, p2 + p5 * v3 - p6 * v4, p3 + p5 * v4 + p6 * v3, p7, p8, color7, clone)
	end
end

function MapArt.shadow(p, p2: number, p3: number, p4: number, p5: number, p6: number, p7)
	local clone = table.clone(p7 or v)
	clone.dx = p6 * 3 + 2
	clone.dy = p6 * 2 + 1
	clone.alpha = clone.alpha or 0.32
	return Fx.shadow(p, p2, p3, p4, p5, clone)
end

function MapArt.lighten(color7: Color3, p: number)
	return color7:Lerp(Color3.new(1, 1, 1), p)
end

function MapArt.darken(color7: Color3, p: number)
	return color7:Lerp(Color3.new(0, 0, 0), p)
end

function MapArt.blob(p, p2: number, p3: number, p4: number, p5: number, color7: Color3, p6, value: number?)
	local clone = table.clone(p6 or v)
	clone.round = true
	place(p, p2, p3, p4, p5, color7, clone)
	place(p, p2 + p4 * (0.32 + (value or 0.08)), p3 + p5 * 0.18, p4 * 0.5, p5 * 0.62, color7, clone)
end

function MapArt.crack(p, total: number, total2: number, object, color7: Color3, p2: number, p3: number)
	local v2 = object:NextNumber() < 0.5 and -1 or 1
	local v3 = object:NextNumber() < 0.5 and -1 or 1
	local v4 = object:NextNumber() < 0.5

	for _ = 1, p3 do
		local integer = object:NextInteger(6, 18)

		if v4 then
			place(p, total + v2 * integer / 2, total2, integer + 2, 2, color7, { z = p2 })
			total += v2 * integer
		else
			place(p, total, total2 + v3 * integer / 2, 2, integer + 2, color7, { z = p2 })
			total2 += v3 * integer
		end

		v4 = not v4
	end
end

function MapArt.block(p, data, p2: number, color7: Color3, color8: Color3, p3: number, value: number?)
	local v2 = data.y - data.h / 2 - (value or 0)
	local v3 = data.y + data.h / 2

	if p3 > 0 then
		place(p, data.x, v3 - p3 / 2, data.w, p3, color8, { z = p2, outline = true })
	end

	local v4 = v3 - p3
	place(p, data.x, (v2 + v4) / 2, data.w, v4 - v2, color7, {
		z = p2 + 1,
		outline = true
	})
	return v2, v4
end

local function crate(p, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number)
	place(p, p2, p3 - p5 / 2, p4, p5, color, { z = p7, outline = true })
	place(p, p2, p3 - p5 - p6 / 2, p4, p6, color2, { z = p7, outline = true })

	for _, v2 in { 1 / 3, 2 / 3 } do
		place(p, p2, p3 - p5 * v2, p4 - 4, 1.5, color3, {
			z = p7 + 1,
			transparency = 0.25
		})
	end

	for _, v2 in { -1, 1 } do
		place(p, p2 + v2 * (p4 / 2 - 3), p3 - p5 / 2, 3, p5 - 2, color3, {
			z = p7 + 1,
			transparency = 0.15
		})
	end

	place(p, p2, p3 - p5 - p6 / 2, p4 - 6, 1.5, color3, {
		z = p7 + 1,
		transparency = 0.4
	})
end

function MapArt.crates(p, data)
	local v2 = data.y + data.h / 2
	local v3 = data.w / 2
	MapArt.shadow(p, data.x, v2 - 12, data.w, 24, 1.5, { z = 1 })
	crate(p, data.x - v3 / 2, v2, v3 - 1, 30, 16, 3)
	crate(p, data.x + v3 / 2, v2, v3 - 1, 30, 16, 3)
	crate(p, data.x + 4, v2 - 34, data.w * 0.56, 24, 14, 5)
end

function MapArt.sandbags(p, data)
	local v2 = data.x - data.w / 2
	local v3 = data.y - data.h / 2

	if data.vertical then
		MapArt.shadow(p, data.x, data.y, data.w, data.h, 0.9, { z = 1 })
		local v4 = math.max(1, (math.floor((data.h - 10) / 30)))
		local v5 = (data.h - 10) / v4

		for i = 0, v4 - 1 do
			local v6 = v3 + (i + 0.5) * v5
			local v7 = i % 2 == 0 and -1.5 or 1.5
			place(p, data.x + v7, v6, data.w - 3, v5 + 2, color4, {
				z = i % 2 + 2,
				corner = 6,
				outline = true
			})

			place(p, data.x + v7 - 4, v6 - v5 * 0.18, 5, v5 * 0.34, color6, { z = 4 })
		end

		place(p, data.x, data.y + data.h / 2 - 6, data.w - 2, 12, color5, {
			z = 5,
			corner = 5,
			outline = true
		})
	else
		local v4 = math.max(2, (math.floor(data.w / 40)))
		local v5 = data.w / v4
		local v6 = data.h * 0.55
		local v7 = data.y + data.h / 2 - v6 / 2

		MapArt.shadow(p, data.x, v7, data.w, v6, 0.9, { z = 1 })

		for i = 0, v4 - 1 do
			place(p, v2 + (i + 0.5) * v5, v7, v5 - 1, v6, color5, {
				z = 2,
				corner = 5,
				outline = true
			})
		end

		for i = 0, v4 - 2 do
			local v8 = v2 + (i + 1) * v5
			local v9 = v3 + v6 / 2
			place(p, v8, v9, v5 - 1, v6, color4, { z = 3, corner = 5, outline = true })
			place(p, v8 - v5 * 0.18, v9 - v6 * 0.2, v5 * 0.3, 2.5, color6, { z = 4 })
		end
	end
end

return MapArt