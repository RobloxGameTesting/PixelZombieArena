game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fx = require(script.Parent.Parent.Fx)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Create = require(script.Parent.Create)
local PixelUi = require(script.Parent.PixelUi)
local PixelArt = require(script.Parent.Parent.PixelArt)

local WardrobeStage = {}
WardrobeStage.__index = WardrobeStage

local vector2 = Vector2.new(480, 220)
local vector2_2 = Vector2.new(240, 162)

local color = Color3.fromRGB(26, 36, 70)
local color2 = Color3.fromRGB(8, 10, 24)

local v = {
	0,
	8,
	2,
	10,
	12,
	4,
	14,
	6,
	3,
	11,
	1,
	9,
	15,
	7,
	13,
	5
}

local _ = { size = 2.5, transparency = 0.72 }
local function style(attributeName: string, p: string)
	if RunService:IsStudio() then
		local attribute = workspace:GetAttribute(attributeName)

		if typeof(attribute) == "string" then
			return attribute
		end
	end

	return p
end

local color3 = Color3.fromRGB(150, 210, 255)
local v2 = {
	{ 0.59, 0.951 },
	{ 0.45, 0.93 },
	{ 0.3, 0.909 }
}

local v3 = {
	{ "fx_stage_sparkle_a", 0.5 },
	{ "fx_stage_sparkle_b", 0.35 },
	{ "fx_stage_sparkle_c", 0.15 }
}
local vector2_3 = Vector2.new(58, 112)
local v4 = { 18, 9, 0 }
local v5 = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 230, 255), Color3.fromRGB(150, 205, 255) }

local v6 = {
	stage = {
		top = Color3.fromRGB(10, 16, 40),
		bottom = Color3.fromRGB(28, 56, 104),
		floor = Color3.fromRGB(20, 34, 70),
		light = Color3.fromRGB(150, 210, 255)
	}
}

function WardrobeStage.new(parent, zIndex: number)
	local self = setmetatable({}, WardrobeStage)
	self.parent = parent
	self.zIndex = zIndex
	self.id = "stage"
	self.time = 0

	self.back = Create("Frame", {
		Name = "StageBack",
		Position = UDim2.fromOffset(-400, -400),
		Size = UDim2.new(1, 800, 1, 800),
		BackgroundColor3 = v6.stage.top,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	})

	self.gradient = Create("UIGradient", { Rotation = 90, Parent = self.back })

	self.scene = Create("Frame", {
		Name = "StageScene",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = parent
	})

	self.art = Create("ImageLabel", {
		Name = "StageArt",
		BackgroundTransparency = 1,
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ScaleType = Enum.ScaleType.Stretch,
		Visible = false,
		ZIndex = zIndex,
		Parent = parent
	})

	self.glow = Create("ImageLabel", {
		Name = "FeetGlow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageTransparency = 0.8,
		ZIndex = zIndex,
		Parent = parent
	})

	self.sparkles = {}
	self.feet = Vector2.zero
	self.unit = 3
	return self
end

function WardrobeStage.artName(_: string): nil
	return nil
end

local function artFeet(artName: string)
	local sprite = PixelUi.sprite(artName)
	local points = sprite and sprite.points
	local v7 = points and points.feet

	if typeof(v7) == "table" and typeof(v7[1]) == "table" then
		v7 = v7[1]
	end

	if typeof(v7) == "table" and typeof(v7[1]) == "number" and typeof(v7[2]) == "number" then
		return Vector2.new(v7[1], v7[2])
	end

	return vector2_2
end

function WardrobeStage:set(id: string)
	self.id = id
	self.drawnKey = nil
	self:redraw()
end

function WardrobeStage:drawDither(p: number, p2: number, p3: number, p4: number): boolean
	local unit = self.unit
	local v7 = math.max(1, (math.ceil(p3 / unit)))
	local v8 = math.max(2, (math.ceil(p4 / unit)))
	local formatted = `{v7}x{v8}`

	if self.ditherKey ~= formatted then
		if self.ditherImage then
			self.ditherImage:Destroy()
			self.ditherImage = nil
		end

		local editable = PixelArt.newEditable(Vector2.new(v7, v8), "Bake")

		if not editable then
			self.ditherKey = nil
			return false
		end

		local buf = buffer.create(v7 * v8 * 4)
		local v9 = {}

		for i = 0, 7 do
			local lerped = color:Lerp(color2, i / 7)
			v9[i] = math.round(lerped.R * 255) + math.round(lerped.G * 255) * 256 + math.round(lerped.B * 255) * 65536 + 4278190080
		end

		for i = 0, v8 - 1 do
			local v10 = i / (v8 - 1) * 7
			local v11 = math.min(6, (math.floor(v10)))
			local v12 = math.clamp((v10 - v11 - 0.35) / 0.30000000000000004, 0, 1)

			for j = 0, v7 - 1 do
				local v13 = (v[i % 4 * 4 + j % 4 + 1] + 0.5) / 16
				local v14 = (i * v7 + j) * 4
				local v15

				if v13 < v12 then
					v15 = v11 + 1
				else
					v15 = v11
				end

				buffer.writeu32(buf, v14, v9[v15])
			end
		end

		editable:WritePixelsBuffer(Vector2.zero, Vector2.new(v7, v8), buf)
		self.ditherImage = editable
		self.ditherKey = formatted
	end

	if self.ditherLabel then
		if self.ditherLabel.ImageContent ~= Content.fromObject(self.ditherImage) then
			self.ditherLabel.ImageContent = Content.fromObject(self.ditherImage)
		end
	else
		self.ditherLabel = Create("ImageLabel", {
			Name = "StageDither",
			BackgroundTransparency = 1,
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = self.zIndex,
			Parent = self.back
		})

		self.ditherLabel.ImageContent = Content.fromObject(self.ditherImage)
	end

	self.ditherLabel.Position = UDim2.fromOffset(math.round(p) + 400, math.round(p2) + 400)
	self.ditherLabel.Size = UDim2.fromOffset(v7 * unit, v8 * unit)
	return true
end

function WardrobeStage:drawPlaceholder(vector2_4: Vector2)
	self.scene:ClearAllChildren()
	self.back.BackgroundColor3 = color2
	self.gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	local unit = self.unit
	local function fill(p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, value: number?)
		Create("Frame", {
			Position = UDim2.fromOffset(math.round(p), (math.round(p2))),
			Size = UDim2.fromOffset(math.round(p3), (math.round(p4))),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = value or 0,
			BorderSizePixel = 0,
			ZIndex = self.zIndex,
			Parent = self.scene
		})
	end

	local layerCollector = self.parent:FindFirstAncestorWhichIsA("LayerCollector")
	local v7

	if layerCollector then
		v7 = self.parent.AbsolutePosition - layerCollector.AbsolutePosition
	else
		v7 = Vector2.zero
	end

	if layerCollector then
		vector2_4 = layerCollector.AbsoluteSize
	end

	local v8 = -v7.Y
	local v9 = vector2_4.Y - v7.Y
	local v10 = -v7.X
	local v11 = vector2_4.X - v7.X
	local v12

	if RunService:IsStudio() then
		local wardrobeBg = workspace:GetAttribute("WardrobeBg")
		v12 = typeof(wardrobeBg) ~= "string" and "smooth" or wardrobeBg
	else
		v12 = "smooth"
	end

	local v13 = v12 == "smooth"

	if self.ditherLabel then
		self.ditherLabel.Visible = not v13
	end

	if v13 then
		local parent = Create("Frame", {
			Position = UDim2.fromOffset(math.round(v10), (math.round(v8))),
			Size = UDim2.fromOffset(math.round(v11 - v10), (math.round(v9 - v8))),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = self.scene
		})

		Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(color, color2),
			Parent = parent
		})
	elseif not self:drawDither(v10, v8, v11 - v10, v9 - v8) then
		local v14 = math.ceil((v9 - v8) / 8 / unit) * unit

		for i = 0, 7 do
			fill(v10, v8 + i * v14, v11 - v10, v14 + 1, color:Lerp(color2, i / 7))
		end
	end

	local bodyHeight = self.bodyHeight or 0

	if bodyHeight > 0 then
		local v14

		if RunService:IsStudio() then
			local wardrobeLight = workspace:GetAttribute("WardrobeLight")
			v14 = typeof(wardrobeLight) ~= "string" and "steps" or wardrobeLight
		else
			v14 = "steps"
		end

		if v14 == "soft" then
			local v15 = math.round(bodyHeight * 2.5)
			Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(self.feet.X, (math.round(self.feet.Y - bodyHeight * 0.46))),
				Size = UDim2.fromOffset(v15, v15),
				BackgroundTransparency = 1,
				Image = Fx.GLOW,
				ImageColor3 = color3,
				ImageTransparency = 0.72,
				ZIndex = self.zIndex,
				Parent = self.scene
			})
			return
		end
	end

	if bodyHeight > 0 then
		local x = self.feet.X
		local v14 = self.feet.Y - bodyHeight * 0.46
		local v15 = unit * 2

		for _, v16 in v2 do
			local v17 = math.floor(bodyHeight * v16[1] / v15) * v15

			for i = -v17, v17 - v15, v15 do
				local v18 = i + v15 / 2
				local v19 = math.floor(math.sqrt((math.max(0, v17 * v17 - v18 * v18))) / unit) * unit

				if v19 > 0 then
					fill(x - v19, v14 + i, v19 * 2, v15, color3, v16[2])
				end
			end
		end
	end
end

function WardrobeStage:redraw()
	local absoluteSize = self.parent.AbsoluteSize

	if absoluteSize.X <= 0 then
		return
	end

	local formatted = `{self.id}|{absoluteSize.X}x{absoluteSize.Y}|{self.feet.X},{self.feet.Y}|{self.unit}|{self.bodyHeight}`

	if formatted == self.drawnKey then
		return
	end

	self.drawnKey = formatted
	local v7 = v6[self.id] or v6.stage
	local artName = WardrobeStage.artName(self.id)

	if artName then
		self.scene:ClearAllChildren()
		self.back.BackgroundColor3 = v7.top
		self.gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
		PixelUi.art(self.art, artName, Enum.ScaleType.Stretch)
		local size, v8 = PixelUi.size(artName)
		local v9

		if size > 0 then
			v9 = Vector2.new(size, v8)
		else
			v9 = vector2
		end

		local v10 = artFeet(artName)

		local layerCollector = self.parent:FindFirstAncestorWhichIsA("LayerCollector")
		local v11

		if layerCollector then
			v11 = self.parent.AbsolutePosition - layerCollector.AbsolutePosition
		else
			v11 = Vector2.zero
		end

		local v12

		if layerCollector then
			v12 = layerCollector.AbsoluteSize
		else
			v12 = absoluteSize
		end

		local v13 = -v11.X
		local v14 = -v11.Y
		local v15 = v12.X - v11.X
		local v16 = v12.Y - v11.Y
		local artK = 1

		while artK < 40 do
			local v17 = self.feet.X - v10.X * artK
			local v18 = self.feet.Y - v10.Y * artK

			if v17 <= v13 and v18 <= v14 and v15 <= v17 + v9.X * artK and v16 <= v18 + v9.Y * artK then
				break
			end

			artK += 1
		end

		self.art.Position = UDim2.fromOffset(
			math.round(self.feet.X - v10.X * artK),
			(math.round(self.feet.Y - v10.Y * artK))
		)
		self.art.Size = UDim2.fromOffset(v9.X * artK, v9.Y * artK)
		self.art.Visible = true
		self.artK = artK
		self.glow.Visible = false
	else
		self.art.Visible = false
		self.artK = nil
		self.glow.Visible = true
		self:drawPlaceholder(absoluteSize)
	end

	self.glow.ImageColor3 = v7.light
	self:makeSparkles(absoluteSize)
end

function WardrobeStage:makeSparkles(vector2_4: Vector2)
	for _, sparkle in self.sparkles do
		sparkle.frame:Destroy()
	end

	self.sparkles = {}

	if self.id ~= "stage" then
		return
	end

	local v7 = LowEnd.pick(v4[1], v4[2], v4[3])
	local random = Random.new(5)
	self.sparkleHeight = vector2_4.Y
	self.sparkleWidth = vector2_4.X
	local artK = self.artK or self.unit
	self.artK = self.artK or artK

	if PixelUi.sprite(v3[1][1]) then
		self.sparkleArt = true
		self.sparkleRandom = random

		for i = 1, v7 do
			local number = random:NextNumber()
			local name = v3[1][1]

			for _, v8 in v3 do
				number -= v8[2]

				if number <= 0 then
					name = v8[1]
					break
				end
			end

			if not PixelUi.sprite(name) then
				name = v3[1][1]
			end

			local size, v8 = PixelUi.size(name)
			local frames, v9 = PixelUi.frames(name)
			local frame = Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(size * artK, v8 * artK),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = self.zIndex,
				Parent = self.parent
			})

			PixelUi.art(frame, name, Enum.ScaleType.Stretch)
			local v10 = {
				frame = frame,
				name = name,
				frames = frames,
				fps = not (v9 > 0) and 8 or v9,
				cell = v8 * artK,
				wait = random:NextNumber(0, 2.5) + i * 0.12,
				life = 0,
				age = 0,
				shown = -1
			}

			table.insert(self.sparkles, v10)
		end
	else
		self.sparkleArt = false

		for i = 1, v7 do
			local cell = self.unit * (i % 4 == 0 and 2 or 1)
			local frame = Create("Frame", {
				Size = UDim2.fromOffset(cell, cell),
				BackgroundColor3 = v5[i % #v5 + 1],
				BorderSizePixel = 0,
				ZIndex = self.zIndex,
				Parent = self.parent
			})

			table.insert(self.sparkles, {
				frame = frame,
				x = random:NextNumber(0, 1) * vector2_4.X,
				y = random:NextNumber(0, 1) * vector2_4.Y,
				speed = random:NextNumber(8, 20) * self.unit / 3,
				phase = random:NextNumber(0, 6.283185307179586),
				blink = random:NextNumber(1.4, 3.2),
				cell = cell
			})
		end
	end
end

function WardrobeStage:placeArtSparkle(p)
	local artK = self.artK or 1
	local sparkleRandom = self.sparkleRandom
	local sparkleWidth = self.sparkleWidth or 0
	local sparkleHeight = self.sparkleHeight or 0
	local v7 = 0
	local v8 = 0

	for _ = 1, 12 do
		local v9 = 0.03 * sparkleWidth
		local v10 = 0.97 * sparkleWidth

		if self.openX then
			v9 = self.openX[1]
			v10 = self.openX[2]
		end

		v7 = sparkleRandom:NextNumber(v9, v10)
		v8 = sparkleRandom:NextNumber(0.04, 0.9) * sparkleHeight
		local v11 = math.abs(v7 - self.feet.X) / artK
		local v12 = (self.feet.Y - v8) / artK

		if not (v11 < vector2_3.X and v12 > -8 and v12 < vector2_3.Y) then
			break
		end
	end

	p.x = math.floor(v7 / artK) * artK
	p.y = math.floor(v8 / artK) * artK
	p.age = 0
	p.life = sparkleRandom:NextNumber(1.2, 2.6)
	p.rise = sparkleRandom:NextNumber(1.5, 4) * artK
	p.shown = -1
	p.frame.Visible = true
end

function WardrobeStage:layout(vector2_4: Vector2, p: number, bodyHeight: number?, openX)
	self.bodyHeight = bodyHeight
	self.openX = openX
	self.feet = Vector2.new(math.round(vector2_4.X), (math.round(vector2_4.Y)))
	self.unit = math.max(2, (math.round(p * 3)))
	local v7 = math.round(p * 300)
	self.glow.Position = UDim2.fromOffset(self.feet.X, self.feet.Y)
	self.glow.Size = UDim2.fromOffset(v7, (math.round(v7 * 0.28)))
	self:redraw()
end

function WardrobeStage:update(p: number)
	self.time += p

	if self.sparkleArt then
		local artK = self.artK or 1

		for _, sparkle in self.sparkles do
			if sparkle.wait > 0 then
				sparkle.wait -= p

				if sparkle.wait <= 0 then
					self:placeArtSparkle(sparkle)
				end
			else
				sparkle.age += p

				if sparkle.age >= sparkle.life then
					sparkle.frame.Visible = false
					sparkle.wait = self.sparkleRandom:NextNumber(0.4, 2.2)
				else
					local shown = math.floor(sparkle.age * sparkle.fps) % sparkle.frames + 1

					if shown ~= sparkle.shown then
						sparkle.shown = shown
						PixelUi.paint(sparkle.frame, sparkle.name, shown)
					end

					local v7 = sparkle.y - sparkle.age * sparkle.rise
					sparkle.frame.Position = UDim2.fromOffset(sparkle.x, math.floor(v7 / artK) * artK)
				end
			end
		end
	else
		local sparkleHeight = self.sparkleHeight or 0
		local unit = self.unit

		for _, sparkle in self.sparkles do
			sparkle.y -= sparkle.speed * p

			if sparkle.y < -sparkle.cell then
				sparkle.y = sparkleHeight
			end

			local v7 = sparkle.x + math.sin(self.time * 0.7 + sparkle.phase) * 3 * unit
			sparkle.frame.Position = UDim2.fromOffset(math.floor(v7 / unit) * unit, math.floor(sparkle.y / unit) * unit)

			local midpoint = (math.sin(self.time * 3.141592653589793 * 2 / sparkle.blink + sparkle.phase) + 1) / 2
			sparkle.frame.BackgroundTransparency = midpoint > 0.7 and 0.4 or midpoint > 0.35 and 0.65 or 0.88
		end
	end
end

return WardrobeStage