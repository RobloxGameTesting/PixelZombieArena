local RunService = game:GetService("RunService")

local PixelArt = require(script.Parent.Parent.PixelArt)
local Platform = require(script.Parent.Parent.Platform)

local PixelUi = {}
PixelUi.ART_SCALE = 3
local v = nil
local function sheetOf() -- 15 equivalent calls inferred from this helper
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

local AssetService = game:GetService("AssetService")
local v2 = {}
local v3 = {}
local object5 = setmetatable({}, { __mode = "k" })
local flag = false

local count = 0
local total = 0
local function sliceBakeOn(): boolean -- 1 equivalent call inferred from this helper
	return (not RunService:IsStudio() or workspace:GetAttribute("PixelSliceBake") ~= false)
		and not Platform.psSafe("characterBake")
end

local function sliceSheet(sheet: string)
	local v4 = v2[sheet]

	if v4 then
		local v5
		return if v4.state == "ready" then v4.image else v5
	else
		local sheet2 = sheetOf().data.sheets[sheet] -- inferred equivalent call

		if not (sheet2 and sheet2.image) then
			v2[sheet] = { state = "failed" }
			return nil
		end

		local v5 = { state = "loading" }
		v2[sheet] = v5
		task.spawn(function()
			local success = false
			local result = nil

			for i = 1, 3 do
				success, result = pcall(function()
					return AssetService:CreateEditableImageAsync(Content.fromUri(sheet2.image))
				end)

				if success and result then
					break
				end

				if i < 3 then
					task.wait(i * 4)
				end
			end

			if success and result then
				v5.image = result
				v5.state = "ready"
			else
				v5.state = "failed"
				warn(`[PixelUi] slice sheet {sheet} failed: {tostring(result)}`)
			end
		end)
		return nil
	end
end

local function bakeSlice(p, list, p2: string)
	local v4 = v3[p2]

	if v4 ~= nil then
		return v4 or nil
	end

	local v5 = sliceSheet(p.sheet)

	if v5 then
		if count >= 80 then
			v3[p2] = false
			return nil
		end

		local vector2 = Vector2.new(list[3], list[4])
		local editable = PixelArt.newEditable(vector2, "UiSlice")
		local v6

		if editable == nil then
			v6 = false
		else
			v6 = pcall(function()
				local pixelsBuffer = v5:ReadPixelsBuffer(Vector2.new(list[1], list[2]), vector2)
				editable:WritePixelsBuffer(Vector2.zero, vector2, pixelsBuffer)
			end)
		end

		if editable and not v6 then
			editable:Destroy()
		end

		local v7

		if v6 then
			v7 = Content.fromObject(editable)
		else
			v7 = false
		end

		v3[p2] = v7

		if not v6 then
			return v7 or nil
		end

		count += 1
		total += vector2.X * vector2.Y * 4

		if RunService:IsStudio() then
			script:SetAttribute("SliceBakes", count)
			script:SetAttribute("SliceBakeKb", math.round(total / 102.4) / 10)
		end

		return v7 or nil
	else
		local v6 = v2[p.sheet]

		if v6 and v6.state == "failed" then
			v3[p2] = false
		end

		return nil
	end
end

local function pollSlices() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true
	task.spawn(function()
		local lastTime = os.clock()

		while next(object5) ~= nil and os.clock() - lastTime < 60 do
			task.wait(0.5)

			for k, v4 in object5 do
				local v5 = sheetOf():get(v4[1]) -- inferred equivalent call
				local v6 = v5 and (v5.frames[v4[2]] or v5.frames[1])

				if v5 and v6 and k.Parent then
					if v3[v4[3]] == false then
						object5[k] = nil
					elseif bakeSlice(v5, v6, v4[3]) then
						object5[k] = nil
						PixelUi.paint(k, v4[1], v4[2])
					end
				else
					object5[k] = nil
				end
			end
		end

		table.clear(object5)
		flag = false
	end)
end

function PixelUi:paint(p: string, value: number?)
	local v4 = sheetOf():get(p) -- inferred equivalent call

	if not v4 then
		return
	end

	local sheet = sheetOf().data.sheets[v4.sheet] -- inferred equivalent call
	local v5 = v4.frames[value or 1] or v4.frames[1]
	object5[self] = nil
	local imageContent

	if v4.slice and not sheet.content and sliceBakeOn() then -- inferred equivalent call
		local formatted = `{p}#{value or 1}`
		imageContent = bakeSlice(v4, v5, formatted)

		if not imageContent and v3[formatted] == nil then
			object5[self] = { p, value or 1, formatted }
			pollSlices() -- inferred equivalent call
		end
	end

	if imageContent then
		self.ImageContent = imageContent
		self.ImageRectOffset = Vector2.zero
		self.ImageRectSize = Vector2.new(v5[3], v5[4])
	else
		if sheet.content then
			self.ImageContent = sheet.content
		else
			self.Image = sheet.image
		end

		self.ImageRectOffset = Vector2.new(v5[1], v5[2])
		self.ImageRectSize = Vector2.new(v5[3], v5[4])

		if not v4.slice then
			self.ScaleType = Enum.ScaleType.Stretch

			return
		end
	end

	local slice = v4.slice
	self.ScaleType = Enum.ScaleType.Slice
	self.SliceCenter = Rect.new(slice[1], slice[2], v5[3] - slice[3], v5[4] - slice[4])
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
	local v4 = sheetOf():get(p) -- inferred equivalent call

	if v4 then
		return #v4.frames, v4.fps or 0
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

local v4 = {}
local v5 = 0
local count2 = 0
local v6 = 0

local function bakeReady(): boolean -- 3 equivalent calls inferred from this helper
	local now = os.clock()
	return v6 <= now
end

local function bakeMakeRoom(p: number, p2: number)
	while p2 < v5 + p do
		local v7 = nil
		local v8 = nil

		for k, v9 in v4 do
			if not (v9.refs <= 0 and (not v7 or v9.used < v7.used)) then
				continue
			end

			v8 = k
			v7 = v9
		end

		if not v7 then
			break
		end

		v4[v8] = nil
		v5 -= v7.count

		for _, image in v7.images do
			image:Destroy()
		end
	end
end

local function bakeStats(p: string?)
	if not RunService:IsStudio() then
		return
	end

	script:SetAttribute("Baked", v5)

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
	local v7 = v4[p]

	if v7 then
		v7.used = os.clock()
		return v7
	end

	if not bakeReady() then -- inferred equivalent call
		return nil
	end

	bakeMakeRoom(2, 120)

	if v5 + 2 > 160 then
		return nil
	end

	local vector2 = Vector2.new(p2, p3)
	local v8 = {
		fill = buffer.create(p2 * p3 * 4),
		outline = buffer.create(p2 * p3 * 4)
	}
	local v9 = { fill = false, outline = false }

	for i = 0, p3 - 1 do
		for j = 0, p2 - 1 do
			local v10 = cell(j, i)

			if not v10 then
				continue
			end

			buffer.writeu32(v8[v10], (i * p2 + j) * 4, 4294967295)
			v9[v10] = true
		end
	end

	local images = {}
	local count3 = 0

	for k, v10 in v8 do
		if not v9[k] then
			continue
		end

		local v11 = PixelArt.newEditable(vector2, "Bake")

		if not v11 then
			bakeMakeRoom(2, 0)
			v11 = PixelArt.newEditable(vector2, "Bake")
		end

		if v11 then
			v11:WritePixelsBuffer(Vector2.zero, vector2, v10)
			images[k] = v11
			count3 += 1
		else
			for _, v12 in images do
				v12:Destroy()
			end

			count2 += 1
			v6 = os.clock() + math.min(2 ^ (count2 - 1) * 15, 240)
			return nil
		end
	end

	count2 = 0
	v5 += count3
	local v10 = { images = images, count = count3, refs = 0, used = os.clock() }
	v4[p] = v10
	bakeStats(p)
	return v10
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

local count3 = 0
function PixelUi.noteFrames()
	count3 += 1
end

function PixelUi.frameBuilds()
	return count3
end

function PixelUi.canBake(value: number?): boolean
	if not bakeOn() then -- inferred equivalent call
		return false
	end

	if not bakeReady() then -- inferred equivalent call
		return false
	end

	local v7 = 160 - v5

	if (value or 2) <= v7 then
		return true
	end

	for _, v8 in v4 do
		if v8.refs <= 0 then
			v7 += v8.count
		end
	end

	return (value or 2) <= v7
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

	local v7

	if p6 and bakeOn() then -- inferred equivalent call
		v7 = bakeMasks(p6, p, p2, cell)
	end

	if v7 then
		holdMasks(v7, frame) -- inferred equivalent call

		for k, image in v7.images do
			local v8 = k == "fill"
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = v8 and "Fill" or "Outline"
			imageLabel.BackgroundTransparency = 1
			imageLabel.BorderSizePixel = 0
			imageLabel.Size = UDim2.fromScale(1, 1)
			imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
			imageLabel.ImageContent = Content.fromObject(image)
			local imageColor = if v8 then color else color2
			imageLabel.ImageColor3 = imageColor
			local v9 = if v8 then p4 else p5
			imageLabel.ImageTransparency = v9 or 0
			imageLabel.ZIndex = (value or 1) + (v8 and 1 or 0)
			imageLabel.Parent = frame
		end
	else
		if p6 then
			PixelUi.noteFrames()
		end

		for i = 0, p2 - 1 do
			local v8 = nil
			local v9 = 0

			for j = 0, p do
				local v10

				if j < p then
					v10 = cell(j, i)
				end

				if v10 == v8 then
					continue
				end

				if v8 then
					local v11 = v8 == "fill"
					local frame2 = Instance.new("Frame")
					frame2.Name = v11 and "Fill" or "Outline"
					frame2.BorderSizePixel = 0
					local backgroundColor

					if v11 then
						backgroundColor = color
					else
						backgroundColor = color2
					end

					frame2.BackgroundColor3 = backgroundColor
					local v12 = if v11 then p4 else p5
					frame2.BackgroundTransparency = v12 or 0

					frame2.Position = UDim2.fromScale(v9 / p, i / p2)
					frame2.Size = UDim2.fromScale((j - v9) / p, 1 / p2)
					frame2.ZIndex = (value or 1) + (v11 and 1 or 0)
					frame2.Parent = frame
				end

				v9 = j
				v8 = v10
			end
		end
	end

	frame.Parent = parent
	return frame
end

function PixelUi.arrowDown(p, color: Color3, color2: Color3, p2: number, p3: number?, value: number?)
	local v7 = value or 5
	return PixelUi.shape(p, 2 * v7 + 3, v7 + 3, function(p4, p5): boolean
		return p5 >= 1 and p5 <= v7 + 1 and p5 <= p4 and p4 <= 2 * v7 + 2 - p5
	end, color, color2, p2, p3)
end

function PixelUi.flatGlow(p: number, options, flag2: boolean?, value: number?)
	local frame = Instance.new("Frame")
	frame.Name = "FlatGlow"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	local v7 = value or 1
	local v8 = {
		color = Color3.new(1, 1, 1),
		transparency = 0,
		cols = 0,
		rows = 0,
		shape = nil
	}
	local function paint()
		local shape = v8.shape

		if not shape then
			return
		end

		local backgroundTransparency = math.clamp(math.round(v8.transparency / 0.1) * 0.1, 0, 1)

		if flag2 then
			shape.BackgroundColor3 = v8.color
			shape.BackgroundTransparency = backgroundTransparency
		else
			for _, child in shape:GetChildren() do
				PixelUi.paintRun(child, v8.color, backgroundTransparency)
			end
		end
	end
	local function rebuild()
		local size = frame.Size
		local cols = math.max(2, math.round(size.X.Offset / p / v7) * v7)
		local rows = math.max(2, math.round(size.Y.Offset / p / v7) * v7)

		if v8.shape and cols == v8.cols and rows == v8.rows then
			return
		end

		v8.cols = cols
		v8.rows = rows

		if v8.shape then
			v8.shape:Destroy()
		end

		local shape

		if flag2 then
			shape = Instance.new("Frame")
			shape.BorderSizePixel = 0
			shape.Size = UDim2.fromOffset(cols * p, rows * p)
		else
			shape = PixelUi.ellipse(nil, cols, rows, v8.color, v8.color, p)
		end

		shape.AnchorPoint = Vector2.new(0.5, 0.5)
		shape.Position = UDim2.fromScale(0.5, 0.5)
		shape.Parent = frame
		v8.shape = shape
		paint()
	end
	local self = setmetatable({}, {
		__index = function(_, p2)
			if p2 == "ImageColor3" then
				return v8.color
			elseif p2 == "ImageTransparency" then
				return v8.transparency
			elseif p2 == "holder" then
				return frame
			end

			local v9 = frame[p2]

			if typeof(v9) == "function" then
				return function(_, ...)
					return v9(frame, ...)
				end
			end

			return v9
		end,
		__newindex = function(_, p2, p3)
			if p2 == "ImageColor3" then
				v8.color = p3
				paint()
			elseif p2 == "ImageTransparency" then
				v8.transparency = p3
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

	for k, v9 in options or {} do
		if k == "Parent" then
			parent = v9
		else
			self[k] = v9
		end
	end

	rebuild()
	frame.Parent = parent
	return self
end

function PixelUi.ellipse(p, p2: number, p3: number, color: Color3, color2: Color3, p4: number, p5: number?, p6: number?, p7: number?)
	local v7 = p2 / 2 - 1
	local v8 = p3 / 2 - 1
	return PixelUi.shape(p, p2, p3, function(p8, p9): boolean
		local v9 = (p8 + 0.5 - p2 / 2) / v7
		local v10 = (p9 + 0.5 - p3 / 2) / v8
		return v9 * v9 + v10 * v10 <= 1
	end, color, color2, p4, p5, p6, p7, `e{p2}x{p3}`)
end

function PixelUi.ringRuns(parent, p: number, backgroundColor: Color3, value: number?, value2: number?)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = value or 1
	local v7 = p / 2 - 1
	local function inside(p2: number, p3: number): boolean -- 5 equivalent calls inferred from this helper
		local v8 = (p2 + 0.5 - p / 2) / v7
		local v9 = (p3 + 0.5 - p / 2) / v7
		return v8 * v8 + v9 * v9 <= 1
	end

	local function edge(i: number, i2: number)
		local v8 = not inside(i, i2) -- inferred equivalent call

		if not v8 then
			return v8
		end

		v8 = inside(i - 1, i2) -- inferred equivalent call

		if not v8 then
			v8 = inside(i + 1, i2) -- inferred equivalent call

			if not v8 then
				return inside(i, i2 - 1) or inside(i, i2 + 1) -- inferred equivalent call
			end
		end

		return v8
	end

	for i = 0, p - 1 do
		local v8 = nil

		for j = 0, p do
			local v9

			if j < p then
				v9 = edge(j, i)
			else
				v9 = false
			end

			if v9 and not v8 then
				v8 = j
			elseif not v9 and v8 then
				local outline = Instance.new("Frame")
				outline.Name = "Outline"
				outline.BorderSizePixel = 0
				outline.BackgroundColor3 = backgroundColor
				outline.BackgroundTransparency = value2 or 0
				outline.Position = UDim2.fromScale(v8 / p, i / p)
				outline.Size = UDim2.fromScale((j - v8) / p, 1 / p)
				outline.ZIndex = value or 1
				outline.Parent = frame
				v8 = nil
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

		local v7 = 4 - math.abs(p3 - 5)
		return v7 + 1 <= p2 and p2 <= v7 + 3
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
	local v7 = math.round(p / 45) % 8
	local visible = v7 % 2 == 1

	if visible then
		v7 -= 1
	end

	self.Rotation = v7 * 45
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
	local v7 = sheetOf():get(p) -- inferred equivalent call

	if v7 and not v7.slice then
		local frame = v7.frames[1]
		imageLabel.Size = UDim2.fromOffset(frame[3] * 3, frame[4] * 3)
	end

	local parent = nil

	for k, v8 in options or {} do
		if k == "Parent" then
			parent = v8
		else
			imageLabel[k] = v8
		end
	end

	if v7 and v7.slice then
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

	if parent and v7 and v7.slice then
		track(imageLabel)
	end

	return imageLabel
end

function PixelUi.textLine(instance)
	local fontDigits = sheetOf():get("font_digits") -- inferred equivalent call
	local v7 = instance.Word and sheetOf():get(instance.Word) -- inferred equivalent call
	local frame = Instance.new("Frame")
	frame.Name = instance.Name or "PixelText"
	frame.BackgroundTransparency = 1
	frame.Size = instance.Size or UDim2.fromScale(1, 1)
	frame.Position = instance.Position or UDim2.new()
	frame.AnchorPoint = instance.AnchorPoint or Vector2.zero
	frame.ZIndex = instance.ZIndex or 1
	local v8 = instance.Align ~= "left"
	local v9 = {}

	for k, v10 in fontDigits and fontDigits.keys or {} do
		v9[v10] = k
	end

	local v10 = {
		root = frame,
		width = 0,
		text = "",
		color = instance.Color or Color3.new(1, 1, 1),
		alpha = 0,
		px = 1
	}
	local v11 = {}

	local function layout()
		local v12 = {}

		if v7 then
			table.insert(v12, v7.frames[1])
		elseif fontDigits then
			for i = 1, #v10.text do
				local v13 = v9[string.sub(v10.text, i, i)]

				if v13 then
					table.insert(v12, fontDigits.frames[v13])
				end
			end
		end

		local v13, Sprites

		if v7 then
			v13 = sheetOf().data.sheets[v7.sheet] -- inferred equivalent call

			if not v13 then
				v13 = fontDigits

				if v13 then
					if not v then
						Sprites = require(script.Parent.Parent.Pixel.Sprites)
						v = Sprites.shared()
					end

					v13 = v.data.sheets[fontDigits.sheet]
				end
			end
		else
			v13 = fontDigits

			if v13 then
				if not v then
					Sprites = require(script.Parent.Parent.Pixel.Sprites)
					v = Sprites.shared()
				end

				v13 = v.data.sheets[fontDigits.sheet]
			end
		end

		local v14 = v7 and 0 or fontDigits.advance or fontDigits.frames[1][3]
		local px = v10.px
		local v15

		if v7 then
			v15 = v7.frames[1][3]
		else
			v15 = #v12 * v14
		end

		for i = 1, math.max(#v12, #v11) do
			local v16 = v11[i]
			local v17 = v12[i]

			if v17 then
				if not v16 then
					v16 = Instance.new("ImageLabel")
					v16.BackgroundTransparency = 1
					v16.ResampleMode = Enum.ResamplerMode.Pixelated
					v16.AnchorPoint = Vector2.new(0, 0.5)
					v16.ZIndex = frame.ZIndex

					if v13.content then
						v16.ImageContent = v13.content
					else
						v16.Image = v13.image
					end

					v16.Parent = frame
					v11[i] = v16
				end

				v16.ImageRectOffset = Vector2.new(v17[1], v17[2])
				v16.ImageRectSize = Vector2.new(v17[3], v17[4])
				v16.Size = UDim2.fromOffset(v17[3] * px, v17[4] * px)
				local v18 = (i - 1) * v14 * px
				local position

				if v8 then
					position = UDim2.new(1, v18 - v15 * px, 0.5, 0)
				else
					position = UDim2.new(0, v18, 0.5, 0)
				end

				v16.Position = position
				v16.ImageColor3 = v10.color
				v16.ImageTransparency = v10.alpha
				v16.Visible = true
			elseif v16 then
				v16.Visible = false
			end
		end

		local width = v15 * px

		if width ~= v10.width then
			v10.width = width

			if v10.changed then
				v10.changed(width)
			end
		end
	end

	function v10.set(_, text: string, color: Color3?)
		if text == v10.text and (color == nil or color == v10.color) then
			return
		end

		v10.text = text
		v10.color = color or v10.color
		layout()
	end
	function v10.setTransparency(_, p: number)
		if p == v10.alpha then
			return
		end

		v10.alpha = p

		for _, v12 in v11 do
			v12.ImageTransparency = p
		end
	end

	frame.Parent = instance.Parent
	local height = instance.Height or 21
	local v12 = math.ceil((instance.MinHeight or 0) / 7 - 0.001)
	PixelUi.follow(frame, function(p: number)
		local px = math.max(1, v12, (math.round(height / 7 * p))) / p

		if px ~= v10.px then
			v10.px = px
			layout()
		end
	end)
	layout()
	return v10
end

return PixelUi