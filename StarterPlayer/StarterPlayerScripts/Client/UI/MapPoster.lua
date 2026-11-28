local Create = require(script.Parent.Create)
local Fx = require(script.Parent.Parent.Fx)
local Figure = require(script.Parent.Parent.Figure)
local Figures = require(script.Parent.Parent.Figures)
local Ground = require(script.Parent.Parent.Ground)
local Themes = require(script.Parent.Parent.Themes)

local color = Color3.fromRGB(10, 14, 40)

local vector2 = Vector2.new(150, 10)
local v = {
	Vector2.new(-190, -30),
	Vector2.new(-120, 40),
	Vector2.new(-60, -40),
	Vector2.new(-230, 60),
	Vector2.new(-20, 60)
}

local MapPoster = {}
MapPoster.__index = MapPoster

function MapPoster.new(parent, data, vector2_2: Vector2)
	local object = setmetatable({}, MapPoster)
	local theme = Themes[data.posterTheme or data.theme]

	object.canvas = Create("Frame", {
		Name = data.id,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = theme.background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = parent
	})

	local poster = theme.poster
	local parent2 = Create("Frame", {
		Position = UDim2.new(0.5, -poster.x * 0.9, 0.5, -poster.y * 0.9),
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		Parent = object.canvas
	}, { Create("UIScale", { Scale = 0.9 }) })

	local create = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = parent2
	})

	object.night = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(poster.x, poster.y),
		Size = UDim2.fromOffset(vector2_2.X / 0.9 + 40, vector2_2.Y / 0.9 + 40),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 2,
		Visible = false,
		Parent = parent2
	})

	local create2 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent2
	})

	Ground.new(create, theme):update(poster.x, poster.y, vector2_2.X / 0.9, vector2_2.Y / 0.9)

	if theme.posterArt then
		theme.posterArt(create)
	end

	object.figures = {}
	local function addFigure(p: string, vector2_3: Vector2, p2: number)
		local v2 = Figure.new(create2, Figures.get(p))
		local v3 = poster.x + vector2_3.X
		local v4 = poster.y + vector2_3.Y
		v2:setPosition(v3, v4)
		v2:setFacing(p2)
		v2:setDepth(math.floor(v4) + 1000)
		table.insert(object.figures, v2)
	end
	local poster2 = data.poster
	addFigure(poster2.boss, vector2, -1)

	for k, v2 in v do
		addFigure(poster2.crowd[(k - 1) % #poster2.crowd + 1], v2, 1)
	end

	Create("Frame", {
		Position = UDim2.fromScale(0, 0.4),
		Size = UDim2.fromScale(1, 0.6),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = object.canvas
	}, { Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.2) }) })

	object.moon = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.6, 0, 0, 30),
		Size = UDim2.fromOffset(102, 102),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Visible = false,
		Parent = object.canvas
	})

	local glow = Fx.glow(object.moon, 0, 0, 102, 102, Color3.fromRGB(255, 40, 40), 0.5, 4)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = Color3.fromRGB(226, 52, 44),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = object.moon
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		Create("UIStroke", { Color = Color3.fromRGB(60, 6, 8), Thickness = 2 })
	})

	for _, v2 in {
		{ 0.34, 0.36, 9 },
		{ 0.64, 0.64, 7 }
	} do
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v2[1], v2[2]),
			Size = UDim2.fromOffset(v2[3], v2[3]),
			BackgroundColor3 = Color3.fromRGB(176, 30, 30),
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = parent3
		}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	end

	return object
end

function MapPoster.setVisible(p, visible: boolean)
	p.canvas.Visible = visible
end

function MapPoster.setNight(p, visible: boolean)
	p.night.Visible = visible
	p.moon.Visible = visible
end

function MapPoster.animate(p, p2: number)
	for k, figure in p.figures do
		local recipe = figure.recipe
		figure:setTilt(recipe.lean * figure.facing + math.sin(p2 * 3 + k * 1.7) * recipe.wobble)
	end
end

return MapPoster