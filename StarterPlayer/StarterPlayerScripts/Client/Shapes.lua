local Create = require(script.Parent.UI.Create)

local Shapes = {}

Shapes.OUTLINE = Color3.fromRGB(42, 34, 30)
Shapes.LINE = 1.5
Shapes.TRIANGLE = "rbxassetid://120207813421838"
Shapes.RIGHT = "rbxassetid://124376386516449"
local v = {}

function Shapes.depth(p: number)
	return math.floor(p / 4) + 1000
end

function Shapes.group(parent, p: number, p2: number, zIndex: number)
	return Create("Frame", {
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = parent
	})
end

function Shapes.rect(parent, p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, p5)
	local v2 = p5 or v
	local v3 = {
		AnchorPoint = v2.anchor or Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(p, p2),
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

	if v2.stroke then
		Create("UIStroke", {
			Color = v2.stroke,
			Thickness = v2.strokeThickness or 1.5,
			Transparency = v2.strokeTransparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			LineJoinMode = Enum.LineJoinMode.Miter,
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

function Shapes.box(p, p2: number, p3: number, p4: number, p5: number, color: Color3, p6)
	return Shapes.rect(p, (p2 + p4) / 2, (p3 + p5) / 2, math.abs(p4 - p2), math.abs(p5 - p3), color, p6)
end

function Shapes.circle(p, p2: number, p3: number, p4: number, p5: number, color: Color3, p6)
	local clone = table.clone(p6 or v)
	clone.round = true
	return Shapes.rect(p, p2, p3, p4, p5, color, clone)
end

function Shapes.line(p, p2: number, p3: number, p4: number, p5: number, p6: number, color: Color3, p7)
	local v2 = p4 - p2
	local v3 = p5 - p3
	local clone = table.clone(p7 or v)
	clone.rotation = math.deg((math.atan2(v3, v2)))
	return Shapes.rect(p, (p2 + p4) / 2, (p3 + p5) / 2, math.sqrt(v2 * v2 + v3 * v3) + 0.5, p6, color, clone)
end

local function image(parent, image2: string, imageColor: Color3, zIndex: number, value: number?)
	return Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = image2,
		ImageColor3 = imageColor,
		ImageTransparency = value or 0,
		ZIndex = zIndex,
		Parent = parent
	})
end

function Shapes.isosceles(parent, p: number, p2: number, p3: number, p4: number, imageColor: Color3, p5)
	local v2 = p5 or v
	local v3 = image(parent, Shapes.TRIANGLE, imageColor, v2.z or 1, v2.transparency)
	v3.Position = UDim2.fromOffset(p, p2 - p4 / 2)
	v3.Size = UDim2.fromOffset(p3, (math.abs(p4)))
	v3.Rotation = (p4 < 0 and 180 or 0) + (v2.rotation or 0)
	return v3
end

local function rightTriangle(parent, vector2: Vector2, vector2_2: Vector2, vector2_3: Vector2, imageColor: Color3, z: number, transparency: number?)
	local v2 = vector2_3 - vector2
	local v3 = vector2_2 - vector2

	if v2.X * v3.Y - v2.Y * v3.X > 0 then
		v3, v2 = v2, v3
	end

	local magnitude = v2.Magnitude
	local magnitude2 = v3.Magnitude

	if magnitude < 0.01 or magnitude2 < 0.01 then
		return nil
	end

	local v4 = vector2 + v2 / 2 + v3 / 2
	local v5 = image(parent, Shapes.RIGHT, imageColor, z, transparency)
	v5.Position = UDim2.fromOffset(v4.X, v4.Y)
	v5.Size = UDim2.fromOffset(magnitude, magnitude2)
	v5.Rotation = math.deg((math.atan2(v2.Y, v2.X)))
	return v5
end

function Shapes.triangle(parent, vector2: Vector2, vector2_2: Vector2, vector2_3: Vector2, imageColor: Color3, p)
	local v2 = p or v
	local z = v2.z or 1
	local grow = v2.grow or 0

	if grow > 0 then
		local v3 = (vector2 + vector2_2 + vector2_3) / 3
		local function push(vector2_4: Vector2) -- 3 equivalent calls inferred from this helper
			local v4 = vector2_4 - v3

			if v4.Magnitude > 0 then
				return vector2_4 + v4.Unit * grow
			end

			return vector2_4
		end

		vector2 = push(vector2) -- inferred equivalent call
		vector2_2 = push(vector2_2) -- inferred equivalent call
		vector2_3 = push(vector2_3) -- inferred equivalent call
	end

	local magnitude = (vector2_2 - vector2).Magnitude
	local magnitude2 = (vector2_3 - vector2_2).Magnitude
	local magnitude3 = (vector2 - vector2_3).Magnitude

	if magnitude2 <= magnitude and magnitude3 <= magnitude then
		local v3 = vector2
		vector2 = vector2_3
		vector2_3 = vector2_2
		vector2_2 = v3
	elseif magnitude2 <= magnitude3 and magnitude <= magnitude3 then
		local v3 = vector2
		vector2 = vector2_2
		vector2_2 = vector2_3
		vector2_3 = v3
	end

	local v3 = vector2_3 - vector2_2
	local magnitude4 = v3.Magnitude

	if magnitude4 < 0.01 then
		return
	end

	local v4 = vector2_2 + v3 * math.clamp((vector2 - vector2_2):Dot(v3) / (magnitude4 * magnitude4), 0, 1)
	rightTriangle(parent, v4, vector2, vector2_2, imageColor, z, v2.transparency)
	rightTriangle(parent, v4, vector2, vector2_3, imageColor, z, v2.transparency)
end

function Shapes.chevron(parent, data)
	local arm = data.arm
	local thickness = data.thickness
	local edge = data.edge or 2
	local z = data.z or 1
	local create = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = z,
		Parent = parent
	})

	local v2 = arm * 0.7071067811865476 * 0.5

	for _, v3 in {
		{ thickness + edge * 2, Shapes.OUTLINE, z },
		{ thickness, data.color, z + 1 }
	} do
		local v4 = v3[1]
		local v5 = v3[2]
		local v6 = v3[3]
		local v7 = v4 / 2
		local v8 = (v4 - thickness) / 2

		for _, v9 in { -1, 1 } do
			local v10 = 0.7071067811865476
			local v11 = -v9 * 0.7071067811865476
			local v12 = v2 - v10 * arm
			local v13 = -v11 * arm
			Shapes.line(create, v12 - v10 * v8, v13 - v11 * v8, v2 + v10 * v7, v11 * v7, v4, v5, {
				z = v6
			})
		end
	end

	return create
end

function Shapes.polygon(p, list, color: Color3, p2)
	local clone = table.clone(p2 or v)
	clone.grow = clone.grow or #list > 3 and 0.6 or 0

	for i = 2, #list - 1 do
		Shapes.triangle(p, list[1], list[i], list[i + 1], color, clone)
	end
end

function Shapes.block(p, p2: number, p3: number, p4: number, p5: number, p6: number, data, p7)
	local v2 = p7 or v
	local z = v2.z or 1
	local box = Shapes.box(p, p2 - p4 / 2, p3 - p5, p2 + p4 / 2, p3, data.front, {
		z = z,
		corner = v2.corner,
		colors = v2.frontShade,
		gradientRotation = 90
	})

	local box2 = Shapes.box(p, p2 - p4 / 2, p3 - p5 - p6, p2 + p4 / 2, p3 - p5, data.top, {
		z = z,
		corner = v2.corner
	})

	if data.edge then
		Shapes.box(p, p2 - p4 / 2, p3 - p5 - 1.5, p2 + p4 / 2, p3 - p5 + 1.5, data.edge, {
			z = z + 1
		})
	end

	return box, box2
end

return Shapes