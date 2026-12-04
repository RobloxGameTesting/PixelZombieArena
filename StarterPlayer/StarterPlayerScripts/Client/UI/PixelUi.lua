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
local v3 = 0
local count = 0
local v4 = 0

local function bakeReady(): boolean -- 3 equivalent calls inferred from this helper
	local now = os.clock()
	return v4 <= now
end

local function bakeMakeRoom(p: number, p2: number)
	while p2 < v3 + p do
		local v5 = nil
		local v6 = nil

		for k, v7 in v2 do
			if not (v7.refs <= 0 and (not v5 or v7.used < v5.used)) then
				continue
			end

			v6 = k
			v5 = v7
		end

		if not v5 then
			break
		end

		v2[v6] = nil
		v3 -= v5.count

		for _, image in v5.images do
			image:Destroy()
		end
	end
end

local function bakeStats(p: string?)
	if not RunService:IsStudio() then
		return
	end

	script:SetAttribute("Baked", v3)

	if p then
		script:SetAttribute("BakedTotal", (script:GetAttribute("BakedTotal") or 0) + 1)
	end
end

local function bakeOn() -- 3 equivalent calls inferred from this helper
	if RunService:IsStudio() then
		local shapeBake = workspace:GetAttribute("ShapeBake")

		if typeof(shapeBake) == "boolean" then
			return shapeBake
		end
	end

	return not Platform.psSafe("shapeBake") and PixelUi.BAKE_SHAPES
end

local function bakeMasks(p: string, p2: number, p3: number, cell)
	local v5 = v2[p]

	if v5 then
		v5.used = os.clock()
		return v5
	end

	if not bakeReady() then -- inferred equivalent call
		return nil
	end

	bakeMakeRoom(2, 120)

	if v3 + 2 > 160 then
		return nil
	end

	local vector2 = Vector2.new(p2, p3)
	local v6 = {
		fill = buffer.create(p2 * p3 * 4),
		outline = buffer.create(p2 * p3 * 4)
	}
	local v7 = { fill = false, outline = false }

	for i = 0, p3 - 1 do
		for j = 0, p2 - 1 do
			local v8 = cell(j, i)

			if not v8 then
				continue
			end

			buffer.writeu32(v6[v8], (i * p2 + j) * 4, 4294967295)
			v7[v8] = true
		end
	end

	local images = {}
	local count2 = 0

	for k, v8 in v6 do
		if not v7[k] then
			continue
		end

		local v9 = PixelArt.newEditable(vector2, "Bake")

		if not v9 then
			bakeMakeRoom(2, 0)
			v9 = PixelArt.newEditable(vector2, "Bake")
		end

		if v9 then
			v9:WritePixelsBuffer(Vector2.zero, vector2, v8)
			images[k] = v9
			count2 += 1
		else
			for _, v10 in images do
				v10:Destroy()
			end

			count += 1
			v4 = os.clock() + math.min(2 ^ (count - 1) * 15, 240)
			return nil
		end
	end

	count = 0
	v3 += count2
	local v8 = { images = images, count = count2, refs = 0, used = os.clock() }
	v2[p] = v8
	bakeStats(p)
	return v8
end

local function holdMasks(p, frame) -- 1 equivalent call inferred from this helper
	p.refs += 1
	frame.Destroying:Once(function()
		p.refs -= 1
		p.used = os.clock()
	end)
end

function PixelUi.bakes()
	return bakeOn() and bakeReady() -- inferred equivalent call
end

local count2 = 0
function PixelUi.noteFrames()
	count2 += 1
end

function PixelUi.frameBuilds()
	return count2
end

function PixelUi.canBake(value: number?): boolean
	if not bakeOn() then -- inferred equivalent call
		return false
	end

	if not bakeReady() then -- inferred equivalent call
		return false
	end

	local v5 = 160 - v3

	if (value or 2) <= v5 then
		return true
	end

	for _, v6 in v2 do
		if v6.refs <= 0 then
			v5 += v6.count
		end
	end

	return (value or 2) <= v5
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

	local v5

	if p6 and bakeOn() then -- inferred equivalent call
		v5 = bakeMasks(p6, p, p2, cell)
	end

	if v5 then
		holdMasks(v5, frame) -- inferred equivalent call

		for k, image in v5.images do
			local v6 = k == "fill"
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = v6 and "Fill" or "Outline"
			imageLabel.BackgroundTransparency = 1
			imageLabel.BorderSizePixel = 0
			imageLabel.Size = UDim2.fromScale(1, 1)
			imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
			imageLabel.ImageContent = Content.fromObject(image)
			local imageColor = if v6 then color else color2
			imageLabel.ImageColor3 = imageColor
			local v7 = if v6 then p4 else p5
			imageLabel.ImageTransparency = v7 or 0
			imageLabel.ZIndex = (value or 1) + (v6 and 1 or 0)
			imageLabel.Parent = frame
		end
	else
		if p6 then
			PixelUi.noteFrames()
		end

		for i = 0, p2 - 1 do
			local v6 = nil
			local v7 = 0

			for j = 0, p do
				local v8

				if j < p then
					v8 = cell(j, i)
				end

				if v8 == v6 then
					continue
				end

				if v6 then
					local v9 = v6 == "fill"
					local frame2 = Instance.new("Frame")
					frame2.Name = v9 and "Fill" or "Outline"
					frame2.BorderSizePixel = 0
					local backgroundColor = if v9 then color else color2
					frame2.BackgroundColor3 = backgroundColor
					local v10 = if v9 then p4 else p5
					frame2.BackgroundTransparency = v10 or 0

					frame2.Position = UDim2.fromScale(v7 / p, i / p2)
					frame2.Size = UDim2.fromScale((j - v7) / p, 1 / p2)
					frame2.ZIndex = (value or 1) + (v9 and 1 or 0)
					frame2.Parent = frame
				end

				v7 = j
				v6 = v8
			end
		end
	end

	frame.Parent = parent
	return frame
end

function PixelUi.arrowDown(p, color: Color3, color2: Color3, p2: number, p3: number?, value: number?)
	local v5 = value or 5
	return PixelUi.shape(p, 2 * v5 + 3, v5 + 3, function(p4, p5): boolean
		return p5 >= 1 and p5 <= v5 + 1 and p5 <= p4 and p4 <= 2 * v5 + 2 - p5
	end, color, color2, p2, p3)
end

function PixelUi.flatGlow(p: number, options, flag: boolean?, value: number?)
	local frame = Instance.new("Frame")
	frame.Name = "FlatGlow"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	local v5 = value or 1
	local v6 = {
		color = Color3.new(1, 1, 1),
		transparency = 0,
		cols = 0,
		rows = 0,
		shape = nil
	}
	local function paint()
		local shape = v6.shape

		if not shape then
			return
		end

		local backgroundTransparency = math.clamp(math.round(v6.transparency / 0.1) * 0.1, 0, 1)

		if flag then
			shape.BackgroundColor3 = v6.color
			shape.BackgroundTransparency = backgroundTransparency
		else
			for _, child in shape:GetChildren() do
				PixelUi.paintRun(child, v6.color, backgroundTransparency)
			end
		end
	end
	local function rebuild()
		local size = frame.Size
		local cols = math.max(2, math.round(size.X.Offset / p / v5) * v5)
		local rows = math.max(2, math.round(size.Y.Offset / p / v5) * v5)

		if v6.shape and cols == v6.cols and rows == v6.rows then
			return
		end

		v6.cols = cols
		v6.rows = rows

		if v6.shape then
			v6.shape:Destroy()
		end

		local shape

		if flag then
			shape = Instance.new("Frame")
			shape.BorderSizePixel = 0
			shape.Size = UDim2.fromOffset(cols * p, rows * p)
		else
			shape = PixelUi.ellipse(nil, cols, rows, v6.color, v6.color, p)
		end

		shape.AnchorPoint = Vector2.new(0.5, 0.5)
		shape.Position = UDim2.fromScale(0.5, 0.5)
		shape.Parent = frame
		v6.shape = shape
		paint()
	end
	local self = setmetatable({}, {
		__index = function(_, p2)
			if p2 == "ImageColor3" then
				return v6.color
			elseif p2 == "ImageTransparency" then
				return v6.transparency
			elseif p2 == "holder" then
				return frame
			end

			local v7 = frame[p2]

			if typeof(v7) == "function" then
				return function(_, ...)
					return v7(frame, ...)
				end
			end

			return v7
		end,
		__newindex = function(_, p2, p3)
			if p2 == "ImageColor3" then
				v6.color = p3
				paint()
			elseif p2 == "ImageTransparency" then
				v6.transparency = p3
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

	for k, v7 in options or {} do
		if k == "Parent" then
			parent = v7
		else
			self[k] = v7
		end
	end

	rebuild()
	frame.Parent = parent
	return self
end

function PixelUi.ellipse(p, p2: number, p3: number, color: Color3, color2: Color3, p4: number, p5: number?, p6: number?, p7: number?)
	local v5 = p2 / 2 - 1
	local v6 = p3 / 2 - 1
	return PixelUi.shape(p, p2, p3, function(p8, p9): boolean
		local v7 = (p8 + 0.5 - p2 / 2) / v5
		local v8 = (p9 + 0.5 - p3 / 2) / v6
		return v7 * v7 + v8 * v8 <= 1
	end, color, color2, p4, p5, p6, p7, `e{p2}x{p3}`)
end

function PixelUi.ringRuns(parent, p: number, backgroundColor: Color3, value: number?, value2: number?)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = value or 1
	local v5 = p / 2 - 1
	local function inside(p2: number, p3: number): boolean -- 5 equivalent calls inferred from this helper
		local v6 = (p2 + 0.5 - p / 2) / v5
		local v7 = (p3 + 0.5 - p / 2) / v5
		return v6 * v6 + v7 * v7 <= 1
	end

	local function edge(i: number, i2: number)
		local v6 = not inside(i, i2) -- inferred equivalent call

		if not v6 then
			return v6
		end

		v6 = inside(i - 1, i2) -- inferred equivalent call

		if not v6 then
			v6 = inside(i + 1, i2) -- inferred equivalent call

			if not v6 then
				return inside(i, i2 - 1) or inside(i, i2 + 1) -- inferred equivalent call
			end
		end

		return v6
	end

	for i = 0, p - 1 do
		local v6 = nil

		for j = 0, p do
			local v7

			if j < p then
				v7 = edge(j, i)
			else
				v7 = false
			end

			if v7 and not v6 then
				v6 = j
			elseif not v7 and v6 then
				local outline = Instance.new("Frame")
				outline.Name = "Outline"
				outline.BorderSizePixel = 0
				outline.BackgroundColor3 = backgroundColor
				outline.BackgroundTransparency = value2 or 0
				outline.Position = UDim2.fromScale(v6 / p, i / p)
				outline.Size = UDim2.fromScale((j - v6) / p, 1 / p)
				outline.ZIndex = value or 1
				outline.Parent = frame
				v6 = nil
			end
		end
	end

	frame.Parent = parent
	return frame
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

		local v5 = 4 - math.abs(p3 - 5)
		return v5 + 1 <= p2 and p2 <= v5 + 3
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
	local v5 = math.round(p / 45) % 8
	local visible = v5 % 2 == 1

	if visible then
		v5 -= 1
	end

	self.Rotation = v5 * 45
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
	local v5 = sheetOf():get(p) -- inferred equivalent call

	if v5 and not v5.slice then
		local frame = v5.frames[1]
		imageLabel.Size = UDim2.fromOffset(frame[3] * 3, frame[4] * 3)
	end

	local parent = nil

	for k, v6 in options or {} do
		if k == "Parent" then
			parent = v6
		else
			imageLabel[k] = v6
		end
	end

	if v5 and v5.slice then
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

	if parent and v5 and v5.slice then
		track(imageLabel)
	end

	return imageLabel
end

function PixelUi.textLine(instance)
	local fontDigits = sheetOf():get("font_digits") -- inferred equivalent call
	local v5 = instance.Word and sheetOf():get(instance.Word) -- inferred equivalent call
	local frame = Instance.new("Frame")
	frame.Name = instance.Name or "PixelText"
	frame.BackgroundTransparency = 1
	frame.Size = instance.Size or UDim2.fromScale(1, 1)
	frame.Position = instance.Position or UDim2.new()
	frame.AnchorPoint = instance.AnchorPoint or Vector2.zero
	frame.ZIndex = instance.ZIndex or 1
	local v6 = instance.Align ~= "left"
	local v7 = {}

	for k, v8 in fontDigits and fontDigits.keys or {} do
		v7[v8] = k
	end

	local v8 = {
		root = frame,
		width = 0,
		text = "",
		color = instance.Color or Color3.new(1, 1, 1),
		alpha = 0,
		px = 1
	}
	local v9 = {}

	local function layout()
		local v10 = {}

		if v5 then
			table.insert(v10, v5.frames[1])
		elseif fontDigits then
			for i = 1, #v8.text do
				local v11 = v7[string.sub(v8.text, i, i)]

				if v11 then
					table.insert(v10, fontDigits.frames[v11])
				end
			end
		end

		local v11, Sprites

		if v5 then
			v11 = sheetOf().data.sheets[v5.sheet] -- inferred equivalent call

			if not v11 then
				v11 = fontDigits

				if v11 then
					if not v then
						Sprites = require(script.Parent.Parent.Pixel.Sprites)
						v = Sprites.shared()
					end

					v11 = v.data.sheets[fontDigits.sheet]
				end
			end
		else
			v11 = fontDigits

			if v11 then
				if not v then
					Sprites = require(script.Parent.Parent.Pixel.Sprites)
					v = Sprites.shared()
				end

				v11 = v.data.sheets[fontDigits.sheet]
			end
		end

		local v12 = v5 and 0 or fontDigits.advance or fontDigits.frames[1][3]
		local px = v8.px
		local v13

		if v5 then
			v13 = v5.frames[1][3]
		else
			v13 = #v10 * v12
		end

		for i = 1, math.max(#v10, #v9) do
			local v14 = v9[i]
			local v15 = v10[i]

			if v15 then
				if not v14 then
					v14 = Instance.new("ImageLabel")
					v14.BackgroundTransparency = 1
					v14.ResampleMode = Enum.ResamplerMode.Pixelated
					v14.AnchorPoint = Vector2.new(0, 0.5)
					v14.ZIndex = frame.ZIndex

					if v11.content then
						v14.ImageContent = v11.content
					else
						v14.Image = v11.image
					end

					v14.Parent = frame
					v9[i] = v14
				end

				v14.ImageRectOffset = Vector2.new(v15[1], v15[2])
				v14.ImageRectSize = Vector2.new(v15[3], v15[4])
				v14.Size = UDim2.fromOffset(v15[3] * px, v15[4] * px)
				local v16 = (i - 1) * v12 * px
				local position

				if v6 then
					position = UDim2.new(1, v16 - v13 * px, 0.5, 0)
				else
					position = UDim2.new(0, v16, 0.5, 0)
				end

				v14.Position = position
				v14.ImageColor3 = v8.color
				v14.ImageTransparency = v8.alpha
				v14.Visible = true
			elseif v14 then
				v14.Visible = false
			end
		end

		local width = v13 * px

		if width ~= v8.width then
			v8.width = width

			if v8.changed then
				v8.changed(width)
			end
		end
	end

	function v8.set(_, text: string, color: Color3?)
		if text == v8.text and (color == nil or color == v8.color) then
			return
		end

		v8.text = text
		v8.color = color or v8.color
		layout()
	end
	function v8.setTransparency(_, p: number)
		if p == v8.alpha then
			return
		end

		v8.alpha = p

		for _, v10 in v9 do
			v10.ImageTransparency = p
		end
	end

	frame.Parent = instance.Parent
	local height = instance.Height or 21
	local v10 = math.ceil((instance.MinHeight or 0) / 7 - 0.001)
	PixelUi.follow(frame, function(p: number)
		local px = math.max(1, v10, (math.round(height / 7 * p))) / p

		if px ~= v8.px then
			v8.px = px
			layout()
		end
	end)
	layout()
	return v8
end

return PixelUi