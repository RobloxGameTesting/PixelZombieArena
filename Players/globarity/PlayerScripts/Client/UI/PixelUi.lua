local RunService = game:GetService("RunService")

local PixelArt = require(script.Parent.Parent.PixelArt)
local Platform = require(script.Parent.Parent.Platform)

local PixelUi = {}
PixelUi.ART_SCALE = 3
local v = nil
local function sheetOf() -- 13 equivalent calls inferred from this helper
	if not v then
		local Sprites = require(script.Parent.Parent.Pixel.Sprites)
		v = Sprites.shared()
	end

	return v
end

function PixelUi.on()
	return PixelArt.enabled() and sheetOf():get("ui_window") ~= nil -- inferred equivalent call
end

function PixelUi.sprite(p: string)
	return sheetOf():get(p) -- inferred equivalent call
end

function PixelUi.size(p: string)
	local v2 = sheetOf():get(p) -- inferred equivalent call

	if not v2 then
		return 0, 0
	end

	local frame = v2.frames[1]
	return frame[3], frame[4]
end

function PixelUi.lip(p: string)
	local v2 = sheetOf():get(p) -- inferred equivalent call
	return v2 and v2.lip or 0
end

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local object3 = setmetatable({}, { __mode = "k" })
local object4 = setmetatable({}, { __mode = "k" })

local function applyScale(p)
	local v2 = 1

	for _, v3 in object[p] or {} do
		v2 *= v3.Scale
	end

	if v2 > 0 then
		local v3 = object4[p]

		if v3 then
			v3(v2)
			return
		end

		local sliceScale = math.max(1, (math.round(v2 * 3))) / v2

		if p.SliceScale ~= sliceScale then
			p.SliceScale = sliceScale
		end
	end
end

local function watch(uiScale)
	if object3[uiScale] then
		return
	end

	object3[uiScale] = true
	object2[uiScale] = setmetatable({}, { __mode = "k" })
	uiScale:GetPropertyChangedSignal("Scale"):Connect(function()
		for k in object2[uiScale] do
			if k.Parent then
				applyScale(k)
			end
		end
	end)
end

local function track(p)
	local v2 = object[p]

	if v2 then
		for _, v3 in v2 do
			if object2[v3] then
				object2[v3][p] = nil
			end
		end
	end

	local v3 = p
	local uiScales = {}

	while v3 do
		local uiScale = v3:FindFirstChildOfClass("UIScale")

		if uiScale then
			table.insert(uiScales, uiScale)
			watch(uiScale)
			object2[uiScale][p] = true
		end

		v3 = v3.Parent
	end

	object[p] = uiScales
	applyScale(p)
end

function PixelUi.follow(instance, callback)
	local v2 = object4[instance] == nil
	object4[instance] = callback

	if v2 then
		instance.AncestryChanged:Connect(function()
			if instance.Parent then
				track(instance)
			end
		end)
	end

	if instance.Parent then
		track(instance)
	end
end

function PixelUi:paint(p: string, value: number?)
	local v2 = sheetOf():get(p) -- inferred equivalent call

	if not v2 then
		return
	end

	local sheet = sheetOf().data.sheets[v2.sheet] -- inferred equivalent call
	local v3 = v2.frames[value or 1] or v2.frames[1]

	if sheet.content then
		self.ImageContent = sheet.content
	else
		self.Image = sheet.image
	end

	self.ImageRectOffset = Vector2.new(v3[1], v3[2])
	self.ImageRectSize = Vector2.new(v3[3], v3[4])

	if not v2.slice then
		self.ScaleType = Enum.ScaleType.Stretch

		return
	end

	local slice = v2.slice
	self.ScaleType = Enum.ScaleType.Slice
	self.SliceCenter = Rect.new(slice[1], slice[2], v3[3] - slice[3], v3[4] - slice[4])
end

function PixelUi:art(p: string, p2, p3: number?): boolean
	if not PixelUi.on() then
		return false
	end

	if not sheetOf():get(p) then -- inferred equivalent call
		return false
	end

	PixelUi.paint(self, p, p3)
	self.ScaleType = p2 or Enum.ScaleType.Fit
	self.ResampleMode = Enum.ResamplerMode.Pixelated
	return true
end

function PixelUi.frames(p: string)
	local v2 = sheetOf():get(p) -- inferred equivalent call

	if v2 then
		return #v2.frames, v2.fps or 0
	end

	return 1, 0
end

function PixelUi.gradient(color: Color3, color2: Color3)
	if PixelUi.on() then
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, color),
			ColorSequenceKeypoint.new(0.501, color2),
			ColorSequenceKeypoint.new(1, color2)
		})
	end

	return ColorSequence.new(color, color2)
end

function PixelUi.worldUnit()
	return sheetOf().unit -- inferred equivalent call
end

PixelUi.BAKE_SHAPES = true

local v2 = {}
local count = 0
local v3 = false

local function bakeOn() -- 2 equivalent calls inferred from this helper
	if RunService:IsStudio() then
		local shapeBake = workspace:GetAttribute("ShapeBake")

		if typeof(shapeBake) == "boolean" then
			return shapeBake
		end
	end

	return not Platform.psSafe("shapeBake") and PixelUi.BAKE_SHAPES
end

local function bakeMasks(p: string, p2: number, p3: number, cell)
	local v4 = v2[p]

	if v4 ~= nil then
		return v4 or nil
	end

	if count >= 120 then
		return nil
	end

	local vector2 = Vector2.new(p2, p3)
	local v5 = {
		fill = buffer.create(p2 * p3 * 4),
		outline = buffer.create(p2 * p3 * 4)
	}
	local v6 = { fill = false, outline = false }

	for i = 0, p3 - 1 do
		for j = 0, p2 - 1 do
			local v7 = cell(j, i)

			if not v7 then
				continue
			end

			buffer.writeu32(v5[v7], (i * p2 + j) * 4, 4294967295)
			v6[v7] = true
		end
	end

	local result = {}

	for k, v7 in v5 do
		if not v6[k] then
			continue
		end

		local editable = PixelArt.newEditable(vector2, "Bake")

		if editable then
			editable:WritePixelsBuffer(Vector2.zero, vector2, v7)
			result[k] = editable
			count += 1
		else
			v2[p] = false
			v3 = true
			return nil
		end
	end

	v2[p] = result
	return result
end

function PixelUi.canBake(value: number?)
	return bakeOn() and not v3 and count + (value or 2) <= 120 -- inferred equivalent call
end

function PixelUi:paintRun(color: Color3?, p: number?)
	if self:IsA("ImageLabel") then
		if color then
			self.ImageColor3 = color
		end

		if p then
			self.ImageTransparency = p
		end
	elseif self:IsA("GuiObject") then
		if color then
			self.BackgroundColor3 = color
		end

		if p then
			self.BackgroundTransparency = p
		end
	end
end

function PixelUi.shape(parent, p: number, p2: number, callback, color: Color3, color2: Color3, p3: number, value: number?, p4: number?, p5: number?, p6: string?)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(p * p3, p2 * p3)
	frame.ZIndex = value or 1
	local function filled(p7: number, p8: number) -- 5 equivalent calls inferred from this helper
		return p7 >= 0 and p7 < p and p8 >= 0 and p8 < p2 and callback(p7, p8)
	end

	local function cell(i: number, i2: number): nil | string
		if filled(i, i2) then -- inferred equivalent call
			return "fill"
		end

		if filled(i - 1, i2) then -- inferred equivalent call
			return "outline"
		end

		if not filled(i + 1, i2) and not filled(i, i2 - 1) and not filled(i, i2 + 1) then -- inferred equivalent call
			return nil
		end

		return "outline"
	end

	local v4

	if p6 and bakeOn() then -- inferred equivalent call
		v4 = bakeMasks(p6, p, p2, cell)
	end

	if v4 then
		for k, v5 in v4 do
			local v6 = k == "fill"
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = v6 and "Fill" or "Outline"
			imageLabel.BackgroundTransparency = 1
			imageLabel.BorderSizePixel = 0
			imageLabel.Size = UDim2.fromScale(1, 1)
			imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
			imageLabel.ImageContent = Content.fromObject(v5)
			local imageColor = if v6 then color else color2
			imageLabel.ImageColor3 = imageColor
			local v7 = if v6 then p4 else p5
			imageLabel.ImageTransparency = v7 or 0
			imageLabel.ZIndex = (value or 1) + (v6 and 1 or 0)
			imageLabel.Parent = frame
		end
	else
		for i = 0, p2 - 1 do
			local v5 = nil
			local v6 = 0

			for j = 0, p do
				local v7

				if j < p then
					v7 = cell(j, i)
				end

				if v7 == v5 then
					continue
				end

				if v5 then
					local v8 = v5 == "fill"
					local frame2 = Instance.new("Frame")
					frame2.Name = v8 and "Fill" or "Outline"
					frame2.BorderSizePixel = 0
					local backgroundColor = if v8 then color else color2
					frame2.BackgroundColor3 = backgroundColor
					local v9 = if v8 then p4 else p5
					frame2.BackgroundTransparency = v9 or 0

					frame2.Position = UDim2.fromScale(v6 / p, i / p2)
					frame2.Size = UDim2.fromScale((j - v6) / p, 1 / p2)
					frame2.ZIndex = (value or 1) + (v8 and 1 or 0)
					frame2.Parent = frame
				end

				v6 = j
				v5 = v7
			end
		end
	end

	frame.Parent = parent
	return frame
end

function PixelUi.arrowDown(p, color: Color3, color2: Color3, p2: number, p3: number?, value: number?)
	local v4 = value or 5
	return PixelUi.shape(p, 2 * v4 + 3, v4 + 3, function(p4, p5): boolean
		return p5 >= 1 and p5 <= v4 + 1 and p5 <= p4 and p4 <= 2 * v4 + 2 - p5
	end, color, color2, p2, p3)
end

function PixelUi.flatGlow(p: number, options, flag: boolean?, value: number?)
	local frame = Instance.new("Frame")
	frame.Name = "FlatGlow"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	local v4 = value or 1
	local v5 = {
		color = Color3.new(1, 1, 1),
		transparency = 0,
		cols = 0,
		rows = 0,
		shape = nil
	}
	local function paint()
		local shape = v5.shape

		if not shape then
			return
		end

		local backgroundTransparency = math.clamp(math.round(v5.transparency / 0.1) * 0.1, 0, 1)

		if flag then
			shape.BackgroundColor3 = v5.color
			shape.BackgroundTransparency = backgroundTransparency
		else
			for _, child in shape:GetChildren() do
				PixelUi.paintRun(child, v5.color, backgroundTransparency)
			end
		end
	end
	local function rebuild()
		local size = frame.Size
		local cols = math.max(2, math.round(size.X.Offset / p / v4) * v4)
		local rows = math.max(2, math.round(size.Y.Offset / p / v4) * v4)

		if v5.shape and cols == v5.cols and rows == v5.rows then
			return
		end

		v5.cols = cols
		v5.rows = rows

		if v5.shape then
			v5.shape:Destroy()
		end

		local shape

		if flag then
			shape = Instance.new("Frame")
			shape.BorderSizePixel = 0
			shape.Size = UDim2.fromOffset(cols * p, rows * p)
		else
			shape = PixelUi.ellipse(nil, cols, rows, v5.color, v5.color, p)
		end

		shape.AnchorPoint = Vector2.new(0.5, 0.5)
		shape.Position = UDim2.fromScale(0.5, 0.5)
		shape.Parent = frame
		v5.shape = shape
		paint()
	end
	local self = setmetatable({}, {
		__index = function(_, p2)
			if p2 == "ImageColor3" then
				return v5.color
			elseif p2 == "ImageTransparency" then
				return v5.transparency
			elseif p2 == "holder" then
				return frame
			end

			local v6 = frame[p2]

			if typeof(v6) == "function" then
				return function(_, ...)
					return v6(frame, ...)
				end
			end

			return v6
		end,
		__newindex = function(_, p2, p3)
			if p2 == "ImageColor3" then
				v5.color = p3
				paint()
			elseif p2 == "ImageTransparency" then
				v5.transparency = p3
				paint()
			elseif p2 ~= "Image" and p2 ~= "ScaleType" and p2 ~= "ResampleMode" then
				frame[p2] = p3

				if p2 == "Size" then
					rebuild()
				end
			end
		end
	})
	local parent = nil

	for k, v6 in options or {} do
		if k == "Parent" then
			parent = v6
		else
			self[k] = v6
		end
	end

	rebuild()
	frame.Parent = parent
	return self
end

function PixelUi.ellipse(p, p2: number, p3: number, color: Color3, color2: Color3, p4: number, p5: number?, p6: number?, p7: number?)
	local v4 = p2 / 2 - 1
	local v5 = p3 / 2 - 1
	return PixelUi.shape(p, p2, p3, function(p8, p9): boolean
		local v6 = (p8 + 0.5 - p2 / 2) / v4
		local v7 = (p9 + 0.5 - p3 / 2) / v5
		return v6 * v6 + v7 * v7 <= 1
	end, color, color2, p4, p5, p6, p7, `e{p2}x{p3}`)
end

function PixelUi.chevron(parent, color: Color3, color2: Color3, p: number, value: number?)
	local pixelChevron = Instance.new("Frame")
	pixelChevron.Name = "PixelChevron"
	pixelChevron.BackgroundTransparency = 1
	pixelChevron.Size = UDim2.fromOffset(0, 0)
	pixelChevron.ZIndex = value or 1
	local straight = PixelUi.shape(pixelChevron, 9, 11, function(p2, p3): boolean
		if p3 < 1 or p3 > 9 then
			return false
		end

		local v4 = 4 - math.abs(p3 - 5)
		return v4 + 1 <= p2 and p2 <= v4 + 3
	end, color, color2, p, value)

	straight.Name = "Straight"
	straight.AnchorPoint = Vector2.new(0.5, 0.5)
	local diagonal = PixelUi.shape(pixelChevron, 9, 9, function(p2, p3): boolean
		if p2 >= 5 and p2 <= 7 and p3 >= 1 and p3 <= 7 then
			return true
		elseif p3 >= 5 and p3 <= 7 and p2 >= 1 then
			return p2 <= 7
		else
			return false
		end
	end, color, color2, p, value)

	diagonal.Name = "Diagonal"
	diagonal.AnchorPoint = Vector2.new(0.5, 0.5)
	diagonal.Visible = false
	pixelChevron.Parent = parent
	return pixelChevron
end

function PixelUi:pointChevron(p: number)
	local v4 = math.round(p / 45) % 8
	local visible = v4 % 2 == 1

	if visible then
		v4 -= 1
	end

	self.Rotation = v4 * 45
	local straight = self:FindFirstChild("Straight")
	local diagonal = self:FindFirstChild("Diagonal")

	if straight and diagonal then
		straight.Visible = not visible
		diagonal.Visible = visible
	end
end

function PixelUi.image(p: string, options)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.BorderSizePixel = 0
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	PixelUi.paint(imageLabel, p)
	local v4 = sheetOf():get(p) -- inferred equivalent call

	if v4 and not v4.slice then
		local frame = v4.frames[1]
		imageLabel.Size = UDim2.fromOffset(frame[3] * 3, frame[4] * 3)
	end

	local parent = nil

	for k, v5 in options or {} do
		if k == "Parent" then
			parent = v5
		else
			imageLabel[k] = v5
		end
	end

	if v4 and v4.slice then
		imageLabel.AncestryChanged:Connect(function()
			if imageLabel.Parent then
				track(imageLabel)
			end
		end)
		imageLabel.ChildAdded:Connect(function(uiScale)
			if uiScale:IsA("UIScale") and imageLabel.Parent then
				track(imageLabel)
			end
		end)
	end

	imageLabel.Parent = parent

	if parent and v4 and v4.slice then
		track(imageLabel)
	end

	return imageLabel
end

function PixelUi.textLine(instance)
	local fontDigits = sheetOf():get("font_digits") -- inferred equivalent call
	local v4 = instance.Word and sheetOf():get(instance.Word) -- inferred equivalent call
	local frame = Instance.new("Frame")
	frame.Name = instance.Name or "PixelText"
	frame.BackgroundTransparency = 1
	frame.Size = instance.Size or UDim2.fromScale(1, 1)
	frame.Position = instance.Position or UDim2.new()
	frame.AnchorPoint = instance.AnchorPoint or Vector2.zero
	frame.ZIndex = instance.ZIndex or 1
	local v5 = instance.Align ~= "left"
	local v6 = {}

	for k, v7 in fontDigits and fontDigits.keys or {} do
		v6[v7] = k
	end

	local v7 = {
		root = frame,
		width = 0,
		text = "",
		color = instance.Color or Color3.new(1, 1, 1),
		alpha = 0,
		px = 1
	}
	local v8 = {}

	local function layout()
		local v9 = {}

		if v4 then
			table.insert(v9, v4.frames[1])
		elseif fontDigits then
			for i = 1, #v7.text do
				local v10 = v6[string.sub(v7.text, i, i)]

				if v10 then
					table.insert(v9, fontDigits.frames[v10])
				end
			end
		end

		local v10, Sprites

		if v4 then
			v10 = sheetOf().data.sheets[v4.sheet] -- inferred equivalent call

			if not v10 then
				v10 = fontDigits

				if v10 then
					if not v then
						Sprites = require(script.Parent.Parent.Pixel.Sprites)
						v = Sprites.shared()
					end

					v10 = v.data.sheets[fontDigits.sheet]
				end
			end
		else
			v10 = fontDigits

			if v10 then
				if not v then
					Sprites = require(script.Parent.Parent.Pixel.Sprites)
					v = Sprites.shared()
				end

				v10 = v.data.sheets[fontDigits.sheet]
			end
		end

		local v11 = v4 and 0 or fontDigits.advance or fontDigits.frames[1][3]
		local px = v7.px
		local v12

		if v4 then
			v12 = v4.frames[1][3]
		else
			v12 = #v9 * v11
		end

		for i = 1, math.max(#v9, #v8) do
			local v13 = v8[i]
			local v14 = v9[i]

			if v14 then
				if not v13 then
					v13 = Instance.new("ImageLabel")
					v13.BackgroundTransparency = 1
					v13.ResampleMode = Enum.ResamplerMode.Pixelated
					v13.AnchorPoint = Vector2.new(0, 0.5)
					v13.ZIndex = frame.ZIndex

					if v10.content then
						v13.ImageContent = v10.content
					else
						v13.Image = v10.image
					end

					v13.Parent = frame
					v8[i] = v13
				end

				v13.ImageRectOffset = Vector2.new(v14[1], v14[2])
				v13.ImageRectSize = Vector2.new(v14[3], v14[4])
				v13.Size = UDim2.fromOffset(v14[3] * px, v14[4] * px)
				local v15 = (i - 1) * v11 * px
				local position

				if v5 then
					position = UDim2.new(1, v15 - v12 * px, 0.5, 0)
				else
					position = UDim2.new(0, v15, 0.5, 0)
				end

				v13.Position = position
				v13.ImageColor3 = v7.color
				v13.ImageTransparency = v7.alpha
				v13.Visible = true
			elseif v13 then
				v13.Visible = false
			end
		end

		local width = v12 * px

		if width ~= v7.width then
			v7.width = width

			if v7.changed then
				v7.changed(width)
			end
		end
	end

	function v7.set(_, text: string, color: Color3?)
		if text == v7.text and (color == nil or color == v7.color) then
			return
		end

		v7.text = text
		v7.color = color or v7.color
		layout()
	end
	function v7.setTransparency(_, p: number)
		if p == v7.alpha then
			return
		end

		v7.alpha = p

		for _, v9 in v8 do
			v9.ImageTransparency = p
		end
	end

	frame.Parent = instance.Parent
	local height = instance.Height or 21
	local v9 = math.ceil((instance.MinHeight or 0) / 7 - 0.001)
	PixelUi.follow(frame, function(p: number)
		local px = math.max(1, v9, (math.round(height / 7 * p))) / p

		if px ~= v7.px then
			v7.px = px
			layout()
		end
	end)
	layout()
	return v7
end

return PixelUi