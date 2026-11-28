local Create = require(script.Parent.UI.Create)

local Fx = {}
Fx.GLOW = "rbxassetid://118262863980014"
Fx.VIGNETTE = "rbxassetid://140629735685848"
Fx.GRAIN = "rbxassetid://79603789214113"
local v = {}

function Fx.glow(parent, p: number, p2: number, p3: number, p4: number, imageColor: Color3, p5: number, value: number?)
	return Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromOffset(p3, p4),
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageColor3 = imageColor,
		ImageTransparency = 1 - p5,
		ZIndex = value or 1,
		Parent = parent
	})
end

function Fx.shadow(parent, p: number, p2: number, p3: number, p4: number, p5)
	local v2 = p5 or v
	local v3 = p + (v2.dx or 0)
	local v4 = p2 + (v2.dy or 0)
	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = 0,
		Size = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = 0
	}
	local position

	if v2.offset then
		position = UDim2.fromOffset(v3, v4)
	else
		position = UDim2.fromScale(v3, v4)
	end

	v5.Position = position
	v5.Size = UDim2.fromOffset(p3, p4)
	v5.BackgroundColor3 = Color3.new(0, 0, 0)
	v5.BackgroundTransparency = 1 - (v2.alpha or 0.3)

	v5.ZIndex = v2.z or 1
	v5.Parent = parent
	local parent2 = Create("Frame", v5)

	if v2.round then
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent2 })
	end

	return parent2
end

function Fx.grain(parent, data, p: number, imageTransparency: number, value: number?)
	return Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale((data.minX + data.maxX) / 2, (data.minY + data.maxY) / 2),
		Size = UDim2.fromOffset(data.maxX - data.minX, data.maxY - data.minY),
		BackgroundTransparency = 1,
		Image = Fx.GRAIN,
		ImageTransparency = imageTransparency,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(p, p),
		ZIndex = value or 0,
		Parent = parent
	})
end

function Fx.vignette(parent, imageTransparency: number, value: number?)
	return Create("ImageLabel", {
		Name = "Vignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = Fx.VIGNETTE,
		ImageTransparency = imageTransparency,
		ZIndex = value or 1,
		Parent = parent
	})
end

return Fx