local Create = require(script.Parent.UI.Create)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.UI.Kit)
local LowEnd = require(script.Parent.LowEnd)
local Style = require(script.Parent.UI.Style)
local Pool = require(script.Parent.Util.Pool)
local Shapes = require(script.Parent.Shapes)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poison = require(ReplicatedStorage.Shared.Defs.Poison)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local shortNumber = require(ReplicatedStorage2.Shared.Util.shortNumber)

local color = Color3.fromRGB(255, 74, 62)
local color2 = Color3.fromRGB(255, 132, 96)

local vector2 = Vector2.new(1.5, 0.5)
local vector2_2 = Vector2.new(1.9, 0.85)
local vector2_3 = Vector2.new(1.05, 0.42)

local color3 = Color3.new(1, 1, 1)
local color4 = Color3.fromRGB(255, 250, 222)
local color5 = Color3.fromRGB(255, 168, 48)
local color6 = Color3.fromRGB(255, 216, 120)
local color7 = Color3.fromRGB(255, 200, 90)
local color8 = Color3.fromRGB(226, 186, 86)
local color9 = Color3.fromRGB(255, 205, 196)
local color10 = Color3.fromRGB(255, 70, 56)
local color11 = Color3.fromRGB(255, 132, 112)
local color12 = Color3.fromRGB(255, 52, 44)
local v = { Color3.fromRGB(78, 72, 68), Color3.fromRGB(120, 114, 106), Color3.fromRGB(58, 52, 48) }

local color13 = Color3.fromRGB(255, 160, 56)

local color14 = Color3.fromRGB(240, 255, 255)

local color15 = Color3.fromRGB(110, 190, 255)
local color16 = Color3.fromRGB(235, 250, 255)
local color17 = Color3.fromRGB(255, 240, 255)

local color18 = Color3.fromRGB(125, 175, 95)
local color19 = Color3.fromRGB(100, 145, 80)
local color20 = Color3.fromRGB(220, 40, 40)
local v2 = { Color3.fromRGB(160, 156, 146), Color3.fromRGB(118, 116, 108) }
local vector2_4 = Vector2.new(14, 10)

local color21 = Color3.fromRGB(190, 132, 255)
local color22 = Color3.fromRGB(226, 198, 255)

local color23 = Color3.fromRGB(255, 252, 240)
local v3 = { Color3.fromRGB(252, 246, 230), Color3.fromRGB(226, 212, 180), Color3.fromRGB(200, 186, 156) }

local color24 = Color3.fromRGB(120, 240, 150)
local color25 = Color3.fromRGB(205, 255, 214)
local color26 = Color3.fromRGB(222, 246, 255)
local color27 = Color3.fromRGB(150, 214, 255)

local color28 = Color3.fromRGB(34, 24, 30)

local Effects = {}
Effects.__index = Effects

function Effects.new(run)
	local object = setmetatable({}, Effects)
	object.run = run
	local RunService = game:GetService("RunService")
	object.isStudio = RunService:IsStudio()
	object.numbers = {}
	object.diamonds = {}
	object.shapes = {}
	object.particles = {}
	object:refreshTier()
	object.splats = {}

	local layers = run.view.layers
	object.numberPool = Pool.new(function()
		return Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(90, 30),
			BackgroundTransparency = 1,
			FontFace = Style.font.display,
			TextSize = 18,
			Parent = layers.Text
		})
	end)

	object.diamondPool = Pool.new(function()
		local v4 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(80, 24),
			BackgroundTransparency = 1,
			Parent = layers.Text
		})

		return {
			root = v4,
			scale = Create("UIScale", { Parent = v4 }),
			icon = Kit.icon("diamond", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(0.5, -6, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				Parent = v4
			}),
			label = Create("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0.5, -6, 0.5, 0),
				Size = UDim2.fromOffset(46, 24),
				BackgroundTransparency = 1,
				FontFace = Style.font.display,
				TextSize = 17,
				TextColor3 = Style.color.diamond,
				TextStrokeTransparency = 0.3,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = v4
			})
		}
	end, function(p, visible: boolean)
		p.root.Visible = visible
	end, function(p)
		p.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)

	object.circlePool = Pool.new(function()
		return Create("Frame", { BorderSizePixel = 0, Parent = layers.Effects }, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) })
		})
	end)

	object.flashes = {}
	object.flashPool = Pool.new(function()
		local v4 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Parent = layers.Effects
		})

		local function spike(zIndex: number) -- 4 equivalent calls inferred from this helper
			return Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = Shapes.TRIANGLE,
				ZIndex = zIndex,
				Parent = v4
			})
		end

		return {
			root = v4,
			scale = Create("UIScale", { Parent = v4 }),
			glow = Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = Fx.GLOW,
				ZIndex = 1,
				Parent = v4
			}),
			outer = spike(2), -- inferred equivalent call
			main = spike(3), -- inferred equivalent call
			sideA = spike(3), -- inferred equivalent call
			sideB = spike(3), -- inferred equivalent call
			core = Create(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BorderSizePixel = 0,
					ZIndex = 4,
					Parent = v4
				},
				{ Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) }
			)
		}
	end, function() end, function(p)
		p.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)

	object.rectPool = Pool.new(function()
		return Create("Frame", { BorderSizePixel = 0, Parent = layers.Effects })
	end)

	object.arcs = {}
	object.arcPool = Pool.new(function()
		return Create(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = color15,
				BorderSizePixel = 0,
				Parent = layers.Effects
			},
			{
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Create("Frame", {
					Name = "Core",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, -4, 0, 2.5),
					BackgroundColor3 = color16,
					BorderSizePixel = 0
				}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
			}
		)
	end)

	object.ringPool = Pool.new(function()
		return Create("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = layers.Effects
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIStroke", { Thickness = 4 })
		})
	end)

	object.particlePool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = layers.Effects
		})
	end)

	object.roundParticlePool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = layers.Effects
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) })
		})
	end)

	object.splatPool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = layers.Marks
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) })
		})
	end)

	object.climbs = {}
	object.climbPool = Pool.new(function()
		return Create(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = layers.Aura
			},
			{
				Create("UICorner", { CornerRadius = UDim.new(0, 3) }),
				Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = Shapes.LINE })
			}
		)
	end)

	object.climbHeadPool = Pool.new(function()
		local v4 = {}

		for _, v5 in { -1, 1 } do
			table.insert(v4, Create("Frame", {
				Name = "Eye",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, v5 * 4, 0.45, 0),
				Size = UDim2.fromOffset(5, 4),
				BackgroundColor3 = color20,
				BorderSizePixel = 0
			}))
		end

		return (Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = color18,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = layers.Aura
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIStroke", { Color = Shapes.OUTLINE, Thickness = Shapes.LINE }),
			v4[1],
			v4[2]
		}))
	end)

	object.glyphs = {}
	object.driftCount = 0
	object.glyphPool = Pool.new(function()
		return Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,
			Parent = layers.Effects
		})
	end)

	object.words = {}
	object.wordPool = Pool.new(function()
		local create = Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(160, 50),
			BackgroundTransparency = 1,
			FontFace = Style.font.display,
			TextSize = 20
		}, { Create("UIStroke", {
				Color = color28,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
			}) })

		create:SetAttribute("PixelTextSkip", true)
		create.Parent = layers.Text
		return create
	end)

	object.thrown = {}
	object.throwPool = Pool.new(function()
		return Kit.icon("grenade", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(26, 26),
			ZIndex = 5,
			Parent = layers.Projectiles
		})
	end)

	return object
end

function Effects.damageNumber(data, p: number, p2: number, p3: number, textColor: Color3?, value: string?, flag: boolean?)
	if #data.numbers >= data.maxNumbers then
		return
	end

	local devDamageNumbers

	if data.isStudio then
		devDamageNumbers = workspace:GetAttribute("DevDamageNumbers")
	end

	if typeof(devDamageNumbers) == "number" and devDamageNumbers <= #data.numbers then
		return
	end

	local v4

	if flag == true then
		v4 = true
	elseif textColor == nil then
		v4 = p3 >= 15
	else
		v4 = false
	end

	local label = data.numberPool:acquire()
	local v5 = math.max(1, (math.round(p3)))
	local v6

	if v5 >= 1000000 then
		v6 = shortNumber(v5)
	else
		v6 = tostring(v5)
	end

	label.Text = (value or "") .. v6

	if not textColor then
		textColor = if v4 then color2 else color
	end

	label.TextColor3 = textColor
	label.TextTransparency = 0
	label.TextStrokeTransparency = 0.3
	local size = v4 and 24 or 18
	local pop = v4 and 2.1 or 1.7
	label.TextSize = size * pop

	local v7 = {
		label = label,
		x = p + (math.random() - 0.5) * 20,
		y = p2,
		age = 0,
		size = size,
		pop = pop
	}
	label.Position = UDim2.fromScale(v7.x, v7.y)
	table.insert(data.numbers, v7)
end

function Effects.diamondPopup(p, p2: number, p3: number, amount: number)
	local diamonds = p.diamonds
	local v4 = p3 - 34
	local v5 = nil

	for _, diamond in diamonds do
		if not (diamond.age < 0.2) then
			continue
		end

		local v6 = diamond.x - p2
		local v7 = diamond.y - v4

		if v6 * v6 + v7 * v7 <= 14400 then
			v5 = diamond
			break
		end
	end

	if not v5 and #diamonds >= 8 then
		v5 = diamonds[#diamonds]
	end

	if v5 then
		v5.amount += amount
		v5.visual.label.Text = `+{v5.amount}`
		v5.age = math.min(v5.age, 0.12)
		v5.pop = 0
	else
		local visual = p.diamondPool:acquire()
		visual.label.Text = `+{amount}`
		visual.label.TextTransparency = 0
		visual.label.TextStrokeTransparency = 0.3
		visual.icon.ImageTransparency = 0
		visual.scale.Scale = 1.5
		visual.root.Position = UDim2.fromScale(p2, v4)
		table.insert(diamonds, {
			visual = visual,
			x = p2,
			y = v4,
			amount = amount,
			age = 0,
			pop = 0
		})
	end
end

function Effects:shape(pool, p: number, p2: number, fromSize: Vector2, toSize: Vector2, data)
	local visual = pool:acquire()
	visual.AnchorPoint = data.anchor or Vector2.new(0.5, 0.5)
	visual.Position = UDim2.fromScale(p, p2)
	visual.Size = UDim2.fromOffset(fromSize.X, fromSize.Y)
	visual.Rotation = data.rotation or 0

	if data.ring then
		visual.UIStroke.Color = data.color
		visual.UIStroke.Transparency = data.transparency or 0
	else
		visual.BackgroundColor3 = data.color
		visual.BackgroundTransparency = data.transparency or 0
	end

	table.insert(self.shapes, {
		visual = visual,
		pool = pool,
		age = 0,
		duration = data.duration,
		fromSize = fromSize,
		toSize = toSize,
		transparency = data.transparency or 0,
		ring = data.ring
	})
end

function Effects:burst(p: number, p2: number, p3: number, color29: Color3)
	local vector2_5 = Vector2.new(p3 * 2, p3 * 2)
	self:shape(self.circlePool, p, p2, vector2_5, vector2_5 * 1.8, {
		color = color29,
		duration = 0.25,
		transparency = 0.3
	})
end

function Effects:puff(p: number, p2: number, p3: number, color29: Color3, duration: number)
	local vector2_5 = Vector2.new(p3, p3)
	self:shape(self.circlePool, p, p2, vector2_5, vector2_5 * 2.2, {
		color = color29,
		duration = duration,
		transparency = 0.35
	})
end

function Effects:bubble(p: number, p2: number, color29: Color3)
	self:particle({
		x = p,
		y = p2,
		vx = (math.random() - 0.5) * 16,
		vy = -28 - math.random() * 18,
		w = 4,
		h = 4,
		color = color29,
		drag = 1.2,
		life = 0.55 + math.random() * 0.25
	})
end

local gas = Poison.colors.gas
local rim = Poison.colors.rim
function Effects:gasPop(p: number, p2: number, p3: number)
	self:burst(p, p2, p3 * 0.6, gas)
	self:ring(p, p2, p3 * 0.8, rim)

	for _ = 1, 3 do
		self:bubble(p + (math.random() - 0.5) * p3, p2 + (math.random() - 0.5) * p3 * 0.5, gas)
	end
end

function Effects:ring(p: number, p2: number, p3: number, color29: Color3)
	local vector2_5 = Vector2.new(p3 * 0.6, p3 * 0.6)
	self:shape(self.ringPool, p, p2, vector2_5, vector2_5 * 3.6, {
		color = color29,
		duration = 0.3,
		ring = true,
		transparency = 0.1
	})
end

function Effects:dust(p: number, p2: number, p3: number, color29: Color3)
	local vector2_5 = Vector2.new(p3 * 0.7, p3 * 0.42)
	self:shape(self.ringPool, p, p2, vector2_5, vector2_5 * 2.2, {
		color = color29,
		duration = 0.4,
		ring = true,
		transparency = 0.2
	})

	self:shape(self.circlePool, p, p2, vector2_5, vector2_5 * 1.7, {
		color = color29,
		duration = 0.5,
		transparency = 0.55
	})
end

local color29 = Color3.fromRGB(88, 72, 56)
local color30 = Color3.fromRGB(120, 110, 96)
function Effects:summon(p: number, p2: number, duration: number)
	self:splat(p, p2 + 6, 34, color29)
	self:pulse(p, p2 + 6, 26, color29)
	task.delay(duration, function()
		self:dust(p, p2 + 8, 46, color30)
		self:burst(p, p2, 16, color29)
	end)
end

function Effects:pulse(p: number, p2: number, p3: number, color31: Color3, value: number?)
	local vector2_5 = Vector2.new(30, 30)
	local vector2_6 = Vector2.new(p3 * 2, p3 * 2)
	local duration = value or 0.7
	self:shape(self.ringPool, p, p2, vector2_5, vector2_6, {
		color = color31,
		duration = duration,
		ring = true,
		transparency = 0.05
	})
	self:shape(self.circlePool, p, p2, vector2_5, vector2_6, {
		color = color31,
		duration = duration,
		transparency = 0.82
	})
end

function Effects.throw(p, fromX: number, fromY: number, toX: number, toY: number, p2: number, p3: string, value: number?)
	local visual = p.throwPool:acquire()
	Kit.setIcon(visual, p3)
	visual.Size = UDim2.fromOffset(value or 26, value or 26)
	visual.Position = UDim2.fromScale(fromX, fromY)
	table.insert(p.thrown, {
		visual = visual,
		fromX = fromX,
		fromY = fromY,
		toX = toX,
		toY = toY,
		duration = math.max(p2, 0.05),
		age = 0,
		spin = fromX <= toX and 1 or -1
	})
end

function Effects:climb(edgeX: number, edgeY: number, dirX: number, dirY: number, p: number, p2: number, p3: number, kind: string?, flag: boolean?, variant: string?, placeholder: Color3?)
	local v4 = -dirY
	local v5 = {
		age = 0,
		life = math.max(p3, 0.2),
		x = p,
		y = p2,
		edgeX = edgeX,
		edgeY = edgeY,
		dirX = dirX,
		dirY = dirY,
		kind = kind,
		blood = flag == true,
		variant = variant,
		placeholder = placeholder,
		hands = {}
	}

	local head = self.climbHeadPool:acquire()
	head.BackgroundTransparency = 1
	head.UIStroke.Transparency = 1
	v5.head = head
	v5.eyes = {}

	for _, child in head:GetChildren() do
		if child.Name == "Eye" then
			table.insert(v5.eyes, child)
		end
	end

	local v6 = dirX ~= 0

	for _, v7 in { -1, 1 } do
		local visual = self.climbPool:acquire()
		visual.UICorner.CornerRadius = UDim.new(0, 3)
		visual.BackgroundColor3 = color19
		visual.BackgroundTransparency = 0
		visual.UIStroke.Transparency = 0
		visual.ZIndex = 4
		local hands = v5.hands
		local v8 = {
			visual = visual,
			x = edgeX - dirX * 2 + v4 * v7 * 12,
			y = edgeY - dirY * 2 + dirX * v7 * 12,
			w = 0,
			h = 0
		}
		local v9 = if v6 then vector2_4.Y else vector2_4.X
		v8.w = v9
		local v10 = if v6 then vector2_4.X else vector2_4.Y
		v8.h = v10
		table.insert(hands, v8)
	end

	table.insert(self.climbs, v5)

	self:gibs(edgeX, edgeY, v2, 4, 0.7)
	return v5
end

function Effects.endClimb(_, p)
	p.ended = true
end

function Effects.climbTint(_, _, _: Color3?, _: number?) end

local function placeSpike(p, p2: number, p3: number, p4: number, imageColor: Color3)
	local v4 = math.rad(p4)
	p.Position = UDim2.fromOffset(math.cos(v4) * p2 / 2, math.sin(v4) * p2 / 2)
	p.Size = UDim2.fromOffset(p3, p2)
	p.Rotation = p4 + 90
	p.ImageColor3 = imageColor
	p.ImageTransparency = 0
end

function Effects.muzzleFlash(p, p2: number, p3: number, p4: number, p5: number, flag: boolean?, imageColor: Color3?, _)
	if flag then
		p5 *= 1.3
	end

	local simple = p5 < 14
	local flashes = p.flashes

	if (simple and 24 or 48) <= #flashes then
		return nil
	end

	local imageColor2, imageColor3, v4

	if flag then
		imageColor2 = color9
		imageColor3 = color10
		v4 = color11
		imageColor = color12
	elseif imageColor then
		imageColor2 = imageColor:Lerp(color3, 0.7)
		v4 = imageColor:Lerp(color3, 0.4)
		imageColor3 = imageColor
	else
		imageColor2 = color4
		imageColor3 = color5
		v4 = color6
		imageColor = color7
	end

	local rig = p.flashPool:acquire()
	rig.root.Position = UDim2.fromScale(p2, p3)
	rig.root.Rotation = math.deg(p4) + (math.random() - 0.5) * 6
	rig.scale.Scale = 1
	local v5 = 0.9 + math.random() * 0.25
	local main = rig.main
	local v6 = vector2.X * p5 * v5
	local v7 = vector2.Y * p5
	main.Position = UDim2.fromOffset(v6 * 1 / 2, v6 * 0 / 2)
	main.Size = UDim2.fromOffset(v7, v6)
	main.Rotation = 90
	main.ImageColor3 = imageColor2
	main.ImageTransparency = 0

	local v8 = p5 * 3.8 * (simple and 0.6 or 1)
	rig.glow.Position = UDim2.fromOffset(p5 * 0.4, 0)
	rig.glow.Size = UDim2.fromOffset(v8, v8)
	rig.glow.ImageColor3 = imageColor
	rig.glow.ImageTransparency = 0.38

	if simple then
		rig.outer.ImageTransparency = 1
		rig.sideA.ImageTransparency = 1
		rig.sideB.ImageTransparency = 1
		rig.core.BackgroundTransparency = 1
	else
		local outer = rig.outer
		local v9 = vector2_2.X * p5 * v5
		local v10 = vector2_2.Y * p5
		outer.Position = UDim2.fromOffset(v9 * 1 / 2, v9 * 0 / 2)
		outer.Size = UDim2.fromOffset(v10, v9)
		outer.Rotation = 90
		outer.ImageColor3 = imageColor3
		outer.ImageTransparency = 0

		local v11 = 48 + (math.random() - 0.5) * 2 * 10
		placeSpike(rig.sideA, vector2_3.X * p5, vector2_3.Y * p5, -v11, v4)
		local v12 = 48 + (math.random() - 0.5) * 2 * 10
		placeSpike(rig.sideB, vector2_3.X * p5, vector2_3.Y * p5, v12, v4)
		local v13 = p5 * 0.5
		rig.core.Position = UDim2.fromOffset(v13 * 0.25, 0)
		rig.core.Size = UDim2.fromOffset(v13, v13)
		rig.core.BackgroundColor3 = imageColor2:Lerp(color3, 0.5)
		rig.core.BackgroundTransparency = 0
	end

	local v9 = {
		rig = rig,
		age = 0,
		simple = simple,
		fresh = true,
		x = p2,
		y = p3
	}
	table.insert(flashes, v9)
	return v9
end

function Effects.followFlash(_, state, slot: number, p: number, p2: number)
	if state then
		state.slot = slot
		local offsetX = state.x - p
		local offsetY = state.y - p2
		state.offsetX = offsetX
		state.offsetY = offsetY
	end
end

local color31 = Color3.fromRGB(240, 244, 255)
function Effects:release(p: number, p2: number, p3: number, p4: string?): nil
	if #self.particles >= self.maxParticles then
		return nil
	end

	local v4 = p4 == "swing"
	local v5 = v4 and 3 or 2

	for i = 1, v5 do
		local v6 = (i - (v5 + 1) / 2) * (v4 and 9 or 6)
		local v7 = p3 + (math.random() - 0.5) * 0.25
		local v8 = (v4 and 300 or 240) + math.random() * 60
		self:particle({
			x = p - math.sin(p3) * v6,
			y = p2 + math.cos(p3) * v6,
			vx = math.cos(v7) * v8,
			vy = math.sin(v7) * v8,
			w = v4 and 14 or 9,
			h = 2,
			color = color31,
			drag = 9,
			life = v4 and 0.16 or 0.12,
			faceVelocity = true
		})
	end

	return nil
end

function Effects:ash(p: number, p2: number, p3: number)
	if #self.particles >= self.maxParticles then
		return
	end

	for i = 1, 5 do
		local v4 = 3 + math.random() * 3
		self:particle({
			x = p + (math.random() - 0.5) * p3,
			y = p2 + (math.random() - 0.5) * p3 * 0.6,
			vx = (math.random() - 0.5) * 40,
			vy = -26 - math.random() * 36,
			w = v4,
			h = v4,
			color = v[(i - 1) % #v + 1],
			drag = 1.5,
			spin = (math.random() * 2 - 1) * 120,
			rotation = math.random() * 90,
			life = 0.55 + math.random() * 0.3
		})
	end

	for _ = 1, 2 do
		self:particle({
			x = p + (math.random() - 0.5) * p3 * 0.6,
			y = p2,
			vx = (math.random() - 0.5) * 60,
			vy = -70 - math.random() * 50,
			w = 3,
			h = 3,
			color = color13,
			drag = 1.5,
			life = 0.4 + math.random() * 0.2
		})
	end
end

function Effects:shards(p: number, p2: number, p3: number, color32: Color3)
	if #self.particles >= self.maxParticles then
		return
	end

	for i = 1, 6 do
		local v4 = (i / 6 + math.random() * 0.15) * 3.141592653589793 * 2
		local v5 = 70 + math.random() * 110
		local v6 = 3 + math.random() * 3
		local v7 = {
			x = p,
			y = p2,
			vx = math.cos(v4) * v5,
			vy = math.sin(v4) * v5 * 0.7 - 40,
			w = v6,
			h = v6,
			color = 0,
			drag = 4,
			spin = 0,
			life = 0
		}

		local color33 = if i % 2 == 0 then color14 else color32
		v7.color = color33

		v7.spin = (math.random() * 2 - 1) * 360
		v7.life = 0.32 + math.random() * 0.15
		self:particle(v7)
	end

	self:burst(p, p2, p3 * 0.8, color32)
end

function Effects:particle(data)
	if #self.particles >= self.maxParticles then
		return
	end

	local pixelUnit = self.pixelUnit
	local pool

	if data.round and not pixelUnit then
		pool = self.roundParticlePool
	else
		pool = self.particlePool
	end

	local visual = pool:acquire()

	if pixelUnit then
		visual.Size = UDim2.fromScale(
			math.max(1, (math.round(data.w / pixelUnit))) * pixelUnit,
			math.max(1, (math.round(data.h / pixelUnit))) * pixelUnit
		)

		visual.Rotation = 0
		visual.Position = UDim2.fromScale(
			math.round(data.x / pixelUnit) * pixelUnit,
			math.round(data.y / pixelUnit) * pixelUnit
		)
	else
		visual.Size = UDim2.fromOffset(data.w, data.h)
		visual.Rotation = data.rotation or 0
		visual.Position = UDim2.fromScale(data.x, data.y)
	end

	visual.BackgroundColor3 = data.color
	visual.BackgroundTransparency = 0
	table.insert(self.particles, {
		visual = visual,
		pool = pool,
		x = data.x,
		y = data.y,
		z = data.z or 0,
		vx = data.vx,
		vy = data.vy,
		vz = data.vz or 0,
		gravity = data.gravity or 0,
		drag = data.drag or 0,
		bounce = data.bounce or 0,
		spin = data.spin or 0,
		rotation = data.rotation or 0,
		faceVelocity = data.faceVelocity,
		age = 0,
		life = data.life
	})
end

function Effects:glyph(data)
	if #self.glyphs >= 90 or data.drift and self.driftCount >= 36 then
		return
	end

	local visual = self.glyphPool:acquire()
	Kit.setIcon(visual, data.icon)
	visual.ImageColor3 = data.color
	visual.ImageTransparency = 1
	visual.Size = UDim2.fromOffset(0, 0)

	if data.drift then
		self.driftCount += 1
	end

	table.insert(self.glyphs, {
		visual = visual,
		x = data.x,
		y = data.y,
		vx = data.vx or 0,
		vy = data.vy or 0,
		drag = data.drag or 0,
		rise = data.rise or 0,
		spin = data.spin or 0,
		rotation = data.rotation or 0,
		size = data.size,
		age = -(data.delay or 0),
		life = data.life,
		pop = data.pop ~= false,
		fadeIn = data.fadeIn or 0,
		alpha = data.alpha or 0,
		drift = data.drift == true,
		sway = data.sway or 0,
		faceVelocity = data.faceVelocity == true,
		swayPhase = math.random() * 3.141592653589793 * 2
	})
end

function Effects.word(p, data)
	if #p.words >= 16 then
		return
	end

	local v4 = p.wordPool:acquire()
	local pixel = data.pixel == true
	v4.Text = data.text
	v4.TextColor3 = data.color
	v4.TextTransparency = 1
	local uiStroke = v4.UIStroke
	uiStroke.Transparency = 1
	local fontFace

	if pixel then
		fontFace = Style.PIXEL_FONT
	else
		fontFace = Style.font.display
	end

	v4.FontFace = fontFace
	local lineJoinMode

	if pixel then
		lineJoinMode = Enum.LineJoinMode.Miter
	else
		lineJoinMode = Enum.LineJoinMode.Round
	end

	uiStroke.LineJoinMode = lineJoinMode
	uiStroke.Thickness = 2
	local v5 = v4:FindFirstChildOfClass("UIScale")

	if pixel and not v5 then
		v5 = Instance.new("UIScale")
		v5.Parent = v4
	end

	if v5 then
		v5.Scale = 1
	end

	table.insert(p.words, {
		pixel = pixel,
		screen = nil,
		label = v4,
		x = data.x,
		y = data.y,
		vx = data.vx or 0,
		vy = data.vy or 0,
		drag = data.drag or 0,
		rise = data.rise or 0,
		rotation = data.rotation or 0,
		spin = data.spin or 0,
		size = data.size or 20,
		age = -(data.delay or 0),
		life = data.life or 0.9
	})
end

function Effects:soul(p: number, p2: number, p3: number, delay: number?)
	local v4 = {
		icon = "fxSoul",
		x = p + (math.random() - 0.5) * p3 * 0.4,
		y = p2,
		size = math.clamp(p3 * 1.25, 20, 40),
		color = 0,
		vx = 0,
		vy = 0,
		drag = 0.8,
		rise = 22,
		rotation = 0,
		sway = 0,
		life = 0,
		fadeIn = 0.15,
		alpha = 0.12,
		delay = 0
	}
	local color32 = if math.random() < 0.3 then color22 else color21
	v4.color = color32
	v4.vx = (math.random() - 0.5) * 14
	v4.vy = -36 - math.random() * 14

	v4.rotation = (math.random() - 0.5) * 12
	v4.sway = 5 + math.random() * 3
	v4.life = 0.95 + math.random() * 0.2

	v4.delay = delay
	self:glyph(v4)

	if (delay or 0) > 0 or #self.particles >= self.maxParticles then
		return
	end

	for _ = 1, 2 do
		self:particle({
			x = p + (math.random() - 0.5) * p3,
			y = p2 + (math.random() - 0.5) * p3 * 0.4,
			vx = (math.random() - 0.5) * 30,
			vy = -60 - math.random() * 40,
			w = 3,
			h = 3,
			color = color22,
			drag = 1.6,
			life = 0.45 + math.random() * 0.2
		})
	end
end

function Effects:boneCrack(p: number, p2: number)
	self:burst(p, p2, 16, color23)
	self:gibs(p, p2 - 6, v3, 5, 0.75)
end

function Effects:claw(p: number, p2: number, p3: number, color32: Color3)
	local rotation = p3 * -55
	local v4 = math.rad(rotation + 90)
	local v5 = math.cos(v4) * 5
	local v6 = math.sin(v4) * 5

	for i = -1, 1 do
		self:shape(self.rectPool, p + v5 * i, p2 + v6 * i, Vector2.new(14, 3), Vector2.new(26, 1.5), {
			color = color32,
			duration = 0.16,
			rotation = rotation
		})
	end
end

function Effects:soulBurst(p: number, p2: number, p3: number, p4: number)
	for i = 1, p4 do
		local v4 = i / p4 * 3.141592653589793 * 2 + math.random() * 0.6
		local v5 = p3 * (0.25 + math.random() * 0.35)
		self:soul(p + math.cos(v4) * v5, p2 + math.sin(v4) * v5 * 0.6, 22, (i - 1) * 0.05)
	end
end

function Effects:healPlus(p: number, p2: number, p3: number)
	for i = 1, p3 do
		local v4 = {
			icon = "fxPlus",
			x = p + (math.random() - 0.5) * 34,
			y = p2 + (math.random() - 0.5) * 20,
			size = 13 + math.random() * 7,
			color = 0,
			vx = 0,
			vy = 0,
			drag = 1.5,
			rise = 30,
			rotation = 0,
			life = 0,
			delay = 0
		}
		local color32 = if i % 3 == 0 then color25 else color24
		v4.color = color32
		v4.vx = (math.random() - 0.5) * 24
		v4.vy = -42 - math.random() * 30

		v4.rotation = (math.random() - 0.5) * 16
		v4.life = 0.7 + math.random() * 0.25
		v4.delay = (i - 1) * 0.06
		self:glyph(v4)
	end
end

function Effects:plusBurst(p: number, p2: number, p3: number, p4: number)
	local v4 = math.random() * 3.141592653589793 * 2

	for i = 1, p4 do
		local v5 = v4 + i / p4 * 3.141592653589793 * 2
		local v6 = p3 * (0.5 + math.random() * 0.15) * 4
		local v7 = {
			icon = "fxPlus",
			x = p,
			y = p2,
			size = 17 + math.random() * 6,
			color = 0,
			vx = 0,
			vy = 0,
			drag = 4,
			rise = 20,
			life = 0
		}
		local color32 = if i % 2 == 0 then color25 else color24
		v7.color = color32
		v7.vx = math.cos(v5) * v6
		v7.vy = math.sin(v5) * v6 * 0.7

		v7.life = 0.6 + math.random() * 0.12
		self:glyph(v7)
	end
end

function Effects:bigPlus(p: number, p2: number, size: number)
	self:glyph({
		icon = "fxPlus",
		x = p,
		y = p2,
		size = size,
		color = color24,
		vy = -30,
		drag = 1,
		life = 0.65
	})
end

function Effects:snowBurst(p: number, p2: number, p3: number, p4: number)
	local v4 = math.random() * 3.141592653589793 * 2

	for i = 1, p4 do
		local v5 = v4 + (i + math.random() * 0.5) / p4 * 3.141592653589793 * 2
		local v6 = p3 * (0.45 + math.random() * 0.35) * 4
		local v7 = {
			icon = "fxSnowflake",
			x = p,
			y = p2,
			size = 12 + math.random() * 10,
			color = 0,
			vx = 0,
			vy = 0,
			drag = 4,
			spin = 0,
			rotation = 0,
			life = 0
		}
		local color32 = if i % 2 == 0 then color27 else color26
		v7.color = color32
		v7.vx = math.cos(v5) * v6
		v7.vy = math.sin(v5) * v6 * 0.7

		v7.spin = (math.random() * 2 - 1) * 240
		v7.rotation = math.random() * 60
		v7.life = 0.6 + math.random() * 0.3
		self:glyph(v7)
	end
end

function Effects:snowPop(p: number, p2: number, delay: number)
	self:glyph({
		icon = "fxSnowflake",
		x = p,
		y = p2,
		size = 17 + math.random() * 4,
		color = color26,
		vy = -16,
		drag = 1,
		spin = (math.random() < 0.5 and -1 or 1) * 90,
		rotation = math.random() * 60,
		life = 0.75,
		delay = delay
	})
end

function Effects:snowDrift(p: number, p2: number)
	self:glyph({
		icon = "fxSnowflake",
		x = p,
		y = p2,
		size = 13 + math.random() * 7,
		color = color26,
		vx = (math.random() - 0.5) * 16,
		vy = 14 + math.random() * 10,
		spin = (math.random() * 2 - 1) * 50,
		rotation = math.random() * 60,
		life = 1.3 + math.random() * 0.4,
		pop = false,
		fadeIn = 0.25,
		alpha = 0.12,
		drift = true
	})
end

function Effects:sparks(p: number, p2: number, p3: number, color32: Color3, p4: number)
	if #self.particles >= self.maxParticles then
		return
	end

	for _ = 1, p4 do
		local v4 = p3 + (math.random() * 2 - 1) * 0.9
		local v5 = 140 + math.random() * 160
		self:particle({
			x = p,
			y = p2,
			vx = math.cos(v4) * v5,
			vy = math.sin(v4) * v5,
			w = 6,
			h = 2,
			color = color32,
			drag = 8,
			life = 0.16,
			faceVelocity = true
		})
	end
end

function Effects:gibs(p: number, p2: number, list, p3: number, p4: number)
	if #self.particles >= self.maxParticles then
		return
	end

	for i = 1, p3 do
		local v4 = math.random() * 3.141592653589793 * 2
		local v5 = 60 + math.random() * 150
		local v6 = (3 + math.random() * 3) * p4
		self:particle({
			x = p,
			y = p2,
			z = p4 * 6,
			vx = math.cos(v4) * v5,
			vy = math.sin(v4) * v5 * 0.6,
			vz = 150 + math.random() * 170,
			w = v6,
			h = v6,
			color = list[(i - 1) % #list + 1],
			gravity = 900,
			drag = 2,
			bounce = 0.3,
			spin = (math.random() * 2 - 1) * 720,
			rotation = math.random() * 90,
			life = 0.65 + math.random() * 0.2
		})
	end
end

function Effects:casing(p: number, p2: number, p3: number)
	if #self.particles >= self.maxParticles then
		return
	end

	local v4 = p3 + (math.cos(p3) >= 0 and -1 or 1) * 3.141592653589793 / 2 + (math.random() - 0.5) * 0.6
	local v5 = 50 + math.random() * 60
	self:particle({
		x = p,
		y = p2,
		z = 4,
		vx = math.cos(v4) * v5 - math.cos(p3) * 30,
		vy = math.sin(v4) * v5 * 0.5,
		vz = 170 + math.random() * 90,
		w = 5,
		h = 2,
		color = color8,
		gravity = 900,
		drag = 3,
		bounce = 0.35,
		spin = (math.random() * 2 - 1) * 1200,
		life = 0.55
	})
end

function Effects:splat(p: number, p2: number, p3: number, backgroundColor: Color3, p4)
	if #self.splats >= 70 then
		local v4 = table.remove(self.splats, 1)
		self.splatPool:release(v4.visual)
	end

	local visual = self.splatPool:acquire()
	visual.ZIndex = not p4 and 1 or p4.z
	visual.Position = UDim2.fromScale(p, p2)

	if p4 then
		visual.Size = UDim2.fromOffset(p3 * 1.7, p3 * 0.6)
		visual.Rotation = 0
	else
		visual.Size = UDim2.fromOffset(p3 * (1 + math.random() * 0.6), p3 * (0.55 + math.random() * 0.3))
		visual.Rotation = math.random() * 180
	end

	visual.BackgroundColor3 = backgroundColor
	visual.BackgroundTransparency = 0.45
	table.insert(self.splats, {
		visual = visual,
		age = 0,
		life = not p4 and 8 or p4.life
	})
end

function Effects:arc(list, _: string?, color32: Color3?, p: number?)
	for i = 1, #list - 3, 2 do
		local item = list[i]
		local item2 = list[i + 1]
		local item3 = list[i + 2]
		local item4 = list[i + 3]
		local v4 = item3 - item
		local v5 = item4 - item2
		local v6 = math.sqrt(v4 * v4 + v5 * v5)

		if v6 < 1 then
			continue
		end

		local v7 = -v5 / v6
		local v8 = v4 / v6
		local v9 = item2
		local v10 = item

		for j = 1, 3 do
			local v11 = j / 3
			local v12 = item + v4 * v11
			local v13 = item2 + v5 * v11

			if j < 3 then
				local v14 = (math.random() * 2 - 1) * v6 * 0.18
				v12 += v7 * v14
				v13 += v8 * v14
			end

			self:arcPiece(v10, v9, v12, v13, color32, p)
			v9 = v13
			v10 = v12
		end
	end
end

function Effects:arcPiece(p: number, p2: number, p3: number, p4: number, color32: Color3?, value: number?, value2: number?)
	if #self.arcs >= 120 then
		return
	end

	local v4 = p3 - p
	local v5 = p4 - p2
	local visual = self.arcPool:acquire()
	visual.Position = UDim2.fromScale((p + p3) / 2, (p2 + p4) / 2)
	visual.Size = UDim2.fromOffset(math.sqrt(v4 * v4 + v5 * v5) + 4, value or 8)
	visual.Rotation = math.deg((math.atan2(v5, v4)))
	visual.BackgroundColor3 = color32 or color15
	visual.BackgroundTransparency = 0.35
	local core = visual.Core
	local backgroundColor = if color32 then color17 else color16
	core.BackgroundColor3 = backgroundColor
	visual.Core.BackgroundTransparency = 0
	table.insert(self.arcs, {
		visual = visual,
		age = 0,
		life = value2 or 0.14
	})
end

function Effects:refreshTier()
	self.tierVersion = LowEnd.version
	self.deepWas = LowEnd.deep()
	self.maxParticles = self.deepWas and 40 or LowEnd.pick(240, 140, 70)
	self.maxNumbers = LowEnd.pick(60, 30, 12)
end

function Effects:update(p: number)
	if self.tierVersion ~= LowEnd.version or self.deepWas ~= LowEnd.deep() then
		self:refreshTier()
	end

	self:updateClimbs(p)

	local flashes = self.flashes

	for i = #flashes, 1, -1 do
		local flash = flashes[i]

		if flash.fresh then
			flash.fresh = false
		else
			flash.age += p
		end

		if flash.age >= 0.08 then
			self.flashPool:release(flash.rig)
			flashes[i] = flashes[#flashes]
			flashes[#flashes] = nil
		else
			if flash.slot then
				local shooterPosition, v4 = self.run:shooterPosition(flash.slot)

				if shooterPosition then
					flash.rig.root.Position = UDim2.fromScale(shooterPosition + flash.offsetX, v4 + flash.offsetY)
				end
			end

			if flash.age > 0.035 then
				local v4 = (flash.age - 0.035) / 0.045
				local rig = flash.rig
				rig.scale.Scale = 1 - 0.45 * v4
				rig.main.ImageTransparency = v4
				rig.glow.ImageTransparency = 1 - 0.62 * (1 - v4)

				if not flash.simple then
					rig.outer.ImageTransparency = v4
					rig.sideA.ImageTransparency = v4
					rig.sideB.ImageTransparency = v4
					rig.core.BackgroundTransparency = v4
				end
			end
		end
	end

	local arcs = self.arcs

	for i = #arcs, 1, -1 do
		local arc = arcs[i]
		arc.age += p
		local backgroundTransparency = arc.age / arc.life

		if backgroundTransparency >= 1 then
			self.arcPool:release(arc.visual)
			arcs[i] = arcs[#arcs]
			arcs[#arcs] = nil
		else
			arc.visual.BackgroundTransparency = 0.35 + 0.65 * backgroundTransparency
			arc.visual.Core.BackgroundTransparency = backgroundTransparency
		end
	end

	local thrown = self.thrown

	for i = #thrown, 1, -1 do
		local v4 = thrown[i]
		v4.age += p
		local v5 = v4.age / v4.duration

		if v5 >= 1 then
			self.throwPool:release(v4.visual)
			thrown[i] = thrown[#thrown]
			thrown[#thrown] = nil
		else
			local v6 = v4.fromX + (v4.toX - v4.fromX) * v5
			local v7 = v4.fromY + (v4.toY - v4.fromY) * v5 - 280 * v5 * (1 - v5)
			v4.visual.Position = UDim2.fromScale(v6, v7)
			v4.visual.Rotation = v4.spin * v5 * 540
		end
	end

	local numbers = self.numbers

	for i = #numbers, 1, -1 do
		local number = numbers[i]
		number.age += p

		if number.age >= 0.6 then
			self.numberPool:release(number.label)
			numbers[i] = numbers[#numbers]
			numbers[#numbers] = nil
		else
			local v4 = math.clamp(number.age / 0.1, 0, 1)

			if not number.popped then
				number.popped = v4 >= 1
				number.label.TextSize = number.size * (number.pop + (1 - number.pop) * v4)
			end

			if v4 >= 1 then
				number.y -= p * 40
			end

			number.label.Position = UDim2.fromScale(number.x, number.y)
			local textTransparency = math.clamp((number.age / 0.6 - 0.5) * 2, 0, 1)

			if textTransparency > 0 then
				number.label.TextTransparency = textTransparency
				number.label.TextStrokeTransparency = textTransparency * 0.7 + 0.3
			end
		end
	end

	local diamonds = self.diamonds

	for i = #diamonds, 1, -1 do
		local diamond = diamonds[i]
		diamond.age += p

		if diamond.age >= 0.8 then
			self.diamondPool:release(diamond.visual)
			table.remove(diamonds, i)
		else
			local visual = diamond.visual
			diamond.pop = math.min(1, diamond.pop + p / 0.12)
			visual.scale.Scale = 1.5 + -0.5 * diamond.pop

			if diamond.pop >= 1 then
				diamond.y -= p * 34
				visual.root.Position = UDim2.fromScale(diamond.x, diamond.y)
			end

			local v4 = math.clamp((diamond.age / 0.8 - 0.6) / 0.4, 0, 1)
			visual.label.TextTransparency = v4
			visual.label.TextStrokeTransparency = v4 * 0.7 + 0.3
			visual.icon.ImageTransparency = v4
		end
	end

	local shapes = self.shapes

	for i = #shapes, 1, -1 do
		local shape = shapes[i]
		shape.age += p
		local v4 = shape.age / shape.duration

		if v4 >= 1 then
			shape.pool:release(shape.visual)
			shapes[i] = shapes[#shapes]
			shapes[#shapes] = nil
		else
			local lerped = shape.fromSize:Lerp(shape.toSize, v4)
			shape.visual.Size = UDim2.fromOffset(lerped.X, lerped.Y)
			local v5 = shape.transparency + (1 - shape.transparency) * v4

			if shape.ring then
				shape.visual.UIStroke.Transparency = v5
			else
				shape.visual.BackgroundTransparency = v5
			end
		end
	end

	local particles = self.particles
	local pixelUnit = self.pixelUnit

	for i = #particles, 1, -1 do
		local particle = particles[i]
		particle.age += p

		if particle.age >= particle.life then
			(particle.pool or self.particlePool):release(particle.visual)
			particles[i] = particles[#particles]
			particles[#particles] = nil
		else
			local v4 = math.exp(-particle.drag * p)
			particle.vx *= v4
			particle.vy *= v4
			particle.x += particle.vx * p
			particle.y += particle.vy * p

			if particle.gravity > 0 then
				particle.vz -= particle.gravity * p
				particle.z += particle.vz * p

				if particle.z <= 0 then
					particle.z = 0
					particle.vz = -particle.vz * particle.bounce
					particle.vx *= 0.5
					particle.vy *= 0.5
					particle.spin *= 0.5
				end
			end

			if particle.faceVelocity then
				particle.rotation = math.deg((math.atan2(particle.vy, particle.vx)))
			else
				particle.rotation += particle.spin * p
			end

			local visual = particle.visual
			local v5 = (particle.age / particle.life - 0.7) / 0.3

			if pixelUnit then
				local udim = UDim2.fromScale(
					math.round(particle.x / pixelUnit) * pixelUnit,
					math.round((particle.y - particle.z) / pixelUnit) * pixelUnit
				)

				if udim ~= visual.Position then
					visual.Position = udim
				end

				if v5 > 0 then
					local backgroundTransparency = math.round(math.min(v5, 1) * 4) / 4

					if backgroundTransparency ~= visual.BackgroundTransparency then
						visual.BackgroundTransparency = backgroundTransparency
					end
				end
			else
				visual.Position = UDim2.fromScale(particle.x, particle.y - particle.z)
				visual.Rotation = particle.rotation

				if v5 > 0 then
					visual.BackgroundTransparency = math.min(v5, 1)
				end
			end
		end
	end

	local glyphs = self.glyphs

	for i = #glyphs, 1, -1 do
		local glyph = glyphs[i]
		glyph.age += p
		local visual = glyph.visual

		if glyph.age >= glyph.life then
			self.glyphPool:release(visual)

			if glyph.drift then
				self.driftCount -= 1
			end

			glyphs[i] = glyphs[#glyphs]
			glyphs[#glyphs] = nil
		elseif not (glyph.age < 0) then
			local v4 = math.exp(-glyph.drag * p)
			glyph.vx *= v4
			glyph.vy = glyph.vy * v4 - glyph.rise * p
			glyph.x += glyph.vx * p
			glyph.y += glyph.vy * p
			local rotation

			if glyph.faceVelocity then
				rotation = math.deg((math.atan2(glyph.vy, glyph.vx))) - 90
			else
				rotation = glyph.rotation + glyph.spin * p
			end

			glyph.rotation = rotation

			local age = glyph.age
			local v5 = glyph.age / glyph.life
			local v6 = 1

			if glyph.pop then
				if age < 0.12 then
					v6 = 0.35 + 0.9 * age / 0.12
				elseif age < 0.22 then
					v6 = 1.25 - 0.25 * (age - 0.12) / 0.1
				end
			end

			local v7 = math.clamp((v5 - 0.6) / 0.4, 0, 1)
			local v8 = not (glyph.fadeIn > 0) and 0 or 1 - math.clamp(v5 / glyph.fadeIn, 0, 1)
			local v9 = glyph.size * v6 * (1 - v7 * 0.35)
			visual.Size = UDim2.fromOffset(v9, v9)
			local v10 = glyph.sway == 0 and 0 or math.sin(age * 7 + glyph.swayPhase) * glyph.sway
			visual.Position = UDim2.fromScale(glyph.x + v10, glyph.y)
			visual.Rotation = glyph.rotation
			visual.ImageTransparency = math.max(v7, v8, glyph.alpha)
		end
	end

	local words = self.words

	for i = #words, 1, -1 do
		local word = words[i]
		word.age += p
		local label = word.label

		if word.age >= word.life then
			self.wordPool:release(label)
			words[i] = words[#words]
			words[#words] = nil
		elseif not (word.age < 0) then
			local age = word.age

			if not word.settled then
				local v4

				if age < 0.12 then
					v4 = 0.4 + 0.9500000000000001 * age / 0.12
				else
					v4 = math.max(1, 1.35 - 0.3500000000000001 * (age - 0.12) / 0.12)
				end

				word.settled = v4 == 1 and age >= 0.12

				if word.pixel then
					local scale = self.run.view.uiScale.Scale
					local screen = math.max(10, math.round(word.size * v4 * scale / 10) * 10)

					if screen ~= word.screen then
						word.screen = screen
						local textSize = math.max(1, (math.round(screen / scale)))
						label.TextSize = textSize
						label.UIScale.Scale = screen / (textSize * scale)
						label.UIStroke.Thickness = textSize / 10
					end
				else
					label.TextSize = math.round(word.size * v4)
				end
			end

			local v4 = math.exp(-word.drag * p)
			word.vx *= v4
			word.vy = word.vy * v4 - word.rise * p
			word.x += word.vx * p
			word.y += word.vy * p
			word.rotation += word.spin * p
			label.Position = UDim2.fromScale(word.x, word.y)
			label.Rotation = word.rotation
			local v5 = math.clamp((age / word.life - 0.65) / 0.35, 0, 1)
			label.TextTransparency = v5
			label.UIStroke.Transparency = v5
		end
	end

	local splats = self.splats

	for i = #splats, 1, -1 do
		local splat = splats[i]
		splat.age += p

		if splat.age >= splat.life + 2 then
			self.splatPool:release(splat.visual)
			table.remove(splats, i)
		elseif splat.age > splat.life then
			splat.visual.BackgroundTransparency = 0.45 + 0.55 * (splat.age - splat.life) / 2
		end
	end
end

function Effects:updateClimbs(p: number)
	local climbs = self.climbs

	for i = #climbs, 1, -1 do
		local climb = climbs[i]
		climb.age += p
		local v4 = climb.age / climb.life

		if v4 >= 1 or climb.ended then
			if climb.head then
				self.climbHeadPool:release(climb.head)
			end

			for _, hand in climb.hands do
				self.climbPool:release(hand.visual)
			end

			if not climb.ended then
				self:gibs(climb.x, climb.y, v2, 6, 0.9)
			end

			climbs[i] = climbs[#climbs]
			climbs[#climbs] = nil
		else
			local v5 = climb.age / 0.12
			local v6

			if v5 < 0.5 then
				v6 = v5 * 2.6
			else
				v6 = not (v5 < 1) and 1 or 1.3 - (v5 - 0.5) * 0.6
			end

			for _, hand in climb.hands do
				local v7 = not (v5 >= 1) and 0 or (math.random() * 2 - 1) * 1.2
				local v8 = not (v5 >= 1) and 0 or (math.random() * 2 - 1) * 1.2
				hand.visual.Size = UDim2.fromOffset(hand.w * v6, hand.h * v6)
				hand.visual.Position = UDim2.fromScale(hand.x + v7, hand.y + v8)
			end

			local head = climb.head

			if head then
				local v7 = math.clamp(v4 / 0.9, 0, 1)
				local v8 = (1.1 - v7 * 0.6) * 22
				head.Position = UDim2.fromScale(climb.edgeX + climb.dirX * v8, climb.edgeY + climb.dirY * v8)
				local v9 = (1 - v7) * 0.65
				head.BackgroundTransparency = v9
				head.UIStroke.Transparency = v9

				for _, eye in climb.eyes do
					eye.BackgroundTransparency = v9
				end
			end
		end
	end
end

return Effects