local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local Create = require(script.Parent.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Kit = require(script.Parent.Kit)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.new(0, 0, 0)
local color4 = Color3.fromRGB(14, 12, 20)

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
	ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
	ColorSequenceKeypoint.new(1 / 3, Color3.fromHSV(1 / 3, 1, 1)),
	ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
	ColorSequenceKeypoint.new(2 / 3, Color3.fromHSV(2 / 3, 1, 1)),
	ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
	ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1))
})

ColorPicker.RAINBOW = colorSequence

local function handle(parent, zIndex: number)
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		ZIndex = zIndex,
		Parent = parent
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", {
			Color = color4,
			Thickness = 4,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})
end

function ColorPicker.new(options)
	local object = setmetatable({}, ColorPicker)
	object.options = options
	object.h = 0
	object.s = 1
	object.v = 1
	object.vMin = 0.28
	object.vMax = 0.95
	local width = options.width
	local touch = Kit.isTouch()
	local v = touch and 52 or 44
	local v2 = touch and 170 or 150
	local v3 = touch and 230 or 210
	local v4

	if touch then
		v4 = v
	else
		v4 = v - 8
	end

	local v5 = v + 10 + v4 + 10
	local v6 = touch and 40 or 32
	object.height = v6 + v5 + v2 + 8
	local v7 = Create("Frame", {
		Name = "ColorPicker",
		Size = UDim2.fromOffset(width, object.height),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = options.parent
	})

	object.root = v7
	object.targetLabel = Kit.label({
		Size = UDim2.new(1, 0, 0, v6 - 6),
		FontFace = font.heavy,
		RichText = true,
		Text = "",
		TextSize = touch and 30 or 24,
		Fit = 14,
		TextColor3 = color2,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = v7
	})

	local parent = Create("Frame", {
		Position = UDim2.fromOffset(0, v6),
		Size = UDim2.new(1, 0, 1, -v6),
		BackgroundTransparency = 1,
		Parent = v7
	})

	local bar = Create("TextButton", {
		Size = UDim2.fromOffset(width, v),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		Parent = parent
	}, {
		Create("UIGradient", { Color = colorSequence }),
		Create("UIStroke", {
			Color = color4,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	object.bar = bar
	object.barHandle = handle(bar, 3)
	object.barHandle.Position = UDim2.fromScale(0, 0.5)

	local v8 = Create("TextButton", {
		Name = "Brightness",
		Position = UDim2.fromOffset(0, v + 10),
		Size = UDim2.fromOffset(width, v4),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		Parent = parent
	}, { Create("UIStroke", {
			Color = color4,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	object.valueBar = v8
	object.valueGradient = Create("UIGradient", {
		Parent = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v8
		})
	})
	object.valueHandle = handle(v8, 3)
	object.valueHandle.Position = UDim2.fromScale(1, 0.5)

	local v9 = width - v3 - 10
	local v10 = Create("TextButton", {
		Position = UDim2.fromOffset(0, v5),
		Size = UDim2.fromOffset(v9, v2),
		BackgroundColor3 = Color3.fromHSV(0, 1, 1),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = true,
		Parent = parent
	})

	object.squareStroke = Create("UIStroke", {
		Color = color4,
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = v10
	})

	object.square = v10
	Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v10
	}, { Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })

	object.shade = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = v10
	})

	object.shadeGradient = Create("UIGradient", { Rotation = 90, Parent = object.shade })
	object.squareHandle = handle(v10, 5)

	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(v9 + 10, v5),
		Size = UDim2.fromOffset(v3, v2),
		BackgroundTransparency = 1,
		Parent = parent
	})

	object.title = Kit.label({
		Size = UDim2.new(1, 0, 0, touch and 30 or 24),
		FontFace = font.heavy,
		Text = "My colors",
		TextSize = touch and 26 or 18,
		Fit = 14,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent2
	})

	local v11 = math.floor((v3 - 18) / 4)

	object.recentButtons = {}
	local v12 = touch and 32 or 26

	for i = 1, 8 do
		local v13 = (i - 1) % 4
		local v14 = (i - 1) // 4
		local create = Create("TextButton", {
			Position = UDim2.fromOffset(v13 * (v11 + 6), v12 + v14 * (math.min(v11, 40) + 6)),
			Size = UDim2.fromOffset(v11, (math.min(v11, 40))),
			BackgroundColor3 = Color3.fromRGB(40, 38, 52),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Parent = parent2
		}, { Create("UIStroke", {
				Color = color4,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })

		create.Activated:Connect(function()
			local v15 = object.recent and object.recent[i]

			if v15 and object:shown() then
				Sounds.play("UIClick")
				object:setColor(v15)

				if object.options.onRecent then
					object.options.onRecent(v15)
				end
			end
		end)
		object.recentButtons[i] = create
	end

	object.sameButton = Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, touch and 52 or 44),
		Kind = "secondary",
		Text = "Same color for all",
		TextSize = touch and 24 or 18,
		OnClick = function()
			if object.options.onSameForAll and object:shown() then
				object.options.onSameForAll(object:color())
			end
		end,
		Parent = parent2
	})

	object:bindDrag(bar, function(value)
		object.h = math.clamp(value, 0, 0.999)
	end)
	object:bindDrag(v8, function(value)
		object.v = object.vMin + math.clamp(value, 0, 1) * (object.vMax - object.vMin)
	end)
	object:bindDrag(v10, function(value, value2)
		object.s = math.clamp(value, 0, 1)
		object.v = object.vMax - math.clamp(value2, 0, 1) * (object.vMax - object.vMin)
	end)
	object:bindPad()
	object:refresh()
	return object
end

function ColorPicker:shown()
	local instance = self.root

	while instance and instance:IsA("GuiObject") do
		if not instance.Visible then
			return false
		end

		instance = instance.Parent
	end

	if instance and instance:IsA("LayerCollector") and not instance.Enabled then
		return false
	end

	return instance ~= nil and self.root:IsDescendantOf(game)
end

function ColorPicker:begin()
	self.startColor = self:color()
	self.changed = false
end

function ColorPicker:preview()
	self:refresh()
	self.changed = self.startColor == nil or self:color() ~= self.startColor

	if self.options.onPreview then
		self.options.onPreview(self:color())
	end
end

function ColorPicker:bindDrag(data, callback)
	local v = nil
	local function at(vector3: Vector3)
		local absolutePosition = data.AbsolutePosition
		local absoluteSize = data.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		callback((vector3.X - absolutePosition.X) / absoluteSize.X, (vector3.Y - absolutePosition.Y) / absoluteSize.Y)
		self:preview()
	end
	data.InputBegan:Connect(function(input)
		if
			(input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
			and self:shown()
		then
			self:stopPad(false)
			v = input
			self:begin()
			local position = input.Position
			local absolutePosition = data.AbsolutePosition
			local absoluteSize = data.AbsoluteSize

			if not (absoluteSize.X <= 0) then
				if absoluteSize.Y <= 0 then
					return
				end

				callback(
					(position.X - absolutePosition.X) / absoluteSize.X,
					(position.Y - absolutePosition.Y) / absoluteSize.Y
				)
				self:preview()
			end
		end
	end)
	self:track(UserInputService.InputChanged:Connect(function(input)
		if not v then
			return
		end

		if self:shown() then
			if
				v.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
				or input == v
			then
				local position = input.Position
				local absolutePosition = data.AbsolutePosition
				local absoluteSize = data.AbsoluteSize

				if not (absoluteSize.X <= 0) then
					if absoluteSize.Y <= 0 then
						return
					end

					callback(
						(position.X - absolutePosition.X) / absoluteSize.X,
						(position.Y - absolutePosition.Y) / absoluteSize.Y
					)
					self:preview()
				end
			end
		else
			v = nil
			self:finish(false)
		end
	end))
	self:track(UserInputService.InputEnded:Connect(function(input)
		if v and (input == v or input.UserInputType == v.UserInputType) then
			v = nil
			self:finish(self:shown())
		end
	end))
end

function ColorPicker:track(p)
	table.insert(self.options.connections or {}, p)
end

function ColorPicker:finish(flag: boolean)
	local changed = self.changed
	self.changed = false

	if flag and changed then
		self.startColor = nil

		if self.options.onCommit then
			self.options.onCommit(self:color())
		end
	else
		if changed and self.startColor then
			self:setColor(self.startColor)
		end

		self.startColor = nil

		if self.options.onCancel then
			self.options.onCancel()
		end
	end
end

function ColorPicker:bindPad()
	local function handler(_, p, p2)
		if not (self.padActive and self:shown()) then
			self:stopPad(false)
			return Enum.ContextActionResult.Pass
		end

		if p ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Sink
		end

		local keyCode = p2.KeyCode

		if keyCode == Enum.KeyCode.ButtonA then
			self:stopPad(true)
			return Enum.ContextActionResult.Sink
		end

		if keyCode == Enum.KeyCode.ButtonB then
			Gamepad.markBack()
			self:stopPad(false)
		else
			if keyCode == Enum.KeyCode.DPadLeft then
				self.h = (self.h - 1 / 36) % 1
			elseif keyCode == Enum.KeyCode.DPadRight then
				self.h = (self.h + 1 / 36) % 1
			elseif keyCode == Enum.KeyCode.DPadUp then
				self.v = math.clamp(self.v + 0.05, self.vMin, self.vMax)
			elseif keyCode == Enum.KeyCode.DPadDown then
				self.v = math.clamp(self.v - 0.05, self.vMin, self.vMax)
			elseif keyCode == Enum.KeyCode.ButtonL1 then
				self.s = math.clamp(self.s - 0.05, 0, 1)
			elseif keyCode == Enum.KeyCode.ButtonR1 then
				self.s = math.clamp(self.s + 0.05, 0, 1)
			end

			self:preview()
		end

		return Enum.ContextActionResult.Sink
	end

	self.square.Activated:Connect(function(p)
		local userInputType = p and p.UserInputType
		local v

		if userInputType == nil then
			v = false
		else
			v = string.sub(userInputType.Name, 1, 7) == "Gamepad"
		end

		if not v or self.padActive or not self:shown() then
			return
		end

		self.padActive = true
		self.squareStroke.Color = color.guide
		self.squareStroke.Thickness = 5
		self:begin()
		task.defer(function()
			if not self.padActive then
				return
			end

			ContextActionService:BindActionAtPriority(
				"ColorPickerPad",
				handler,
				false,
				Enum.ContextActionPriority.High.Value + 60,
				Enum.KeyCode.DPadLeft,
				Enum.KeyCode.DPadRight,
				Enum.KeyCode.DPadUp,
				Enum.KeyCode.DPadDown,
				Enum.KeyCode.ButtonL1,
				Enum.KeyCode.ButtonR1,
				Enum.KeyCode.ButtonA,
				Enum.KeyCode.ButtonB
			)
		end)
	end)
	self.square.SelectionLost:Connect(function()
		self:stopPad(false)
	end)
end

function ColorPicker:stopPad(flag: boolean)
	ContextActionService:UnbindAction("ColorPickerPad")

	if not self.padActive then
		return
	end

	self.padActive = false
	self.squareStroke.Color = color4
	self.squareStroke.Thickness = 3
	self:finish(flag and self:shown())
end

function ColorPicker:color()
	return Color3.fromHSV(self.h, self.s, (math.clamp(self.v, self.vMin, self.vMax)))
end

function ColorPicker:setRange(vMin: number, vMax: number)
	self.vMin = vMin
	self.vMax = vMax
	self.v = math.clamp(self.v, vMin, vMax)
	self:refresh()
end

function ColorPicker:setColor(color5: Color3)
	local hsv, v, v2 = color5:ToHSV()
	local v3 = math.clamp(v2, self.vMin, self.vMax)
	self.h = hsv
	self.s = v
	self.v = v3
	self:refresh()
end

function ColorPicker:setRecent(recent)
	self.recent = recent

	for k, recentButton in self.recentButtons do
		local v = recent[k]
		recentButton.BackgroundColor3 = v or Color3.fromRGB(40, 38, 52)
		recentButton.BackgroundTransparency = v and 0 or 0.5
		recentButton.Active = v ~= nil
	end
end

function ColorPicker:refresh()
	self.square.BackgroundColor3 = Color3.fromHSV(self.h, 1, 1)

	self.shadeGradient.Transparency = NumberSequence.new(self.vMax, self.vMin)
	self.barHandle.Position = UDim2.fromScale(self.h, 0.5)
	self.barHandle.BackgroundColor3 = Color3.fromHSV(self.h, 1, 1)
	local v = not (self.vMax > self.vMin) and 0 or (self.vMax - self.v) / (self.vMax - self.vMin)
	self.squareHandle.Position = UDim2.fromScale(self.s, v)
	self.squareHandle.BackgroundColor3 = self:color()

	self.valueBar.BackgroundColor3 = Color3.fromHSV(self.h, self.s, self.vMax)
	self.valueGradient.Transparency = NumberSequence.new(
		not (self.vMax > 0) and 1 or math.clamp(self.vMin / self.vMax, 0, 1),
		1
	)
	self.valueHandle.Position = UDim2.fromScale(1 - v, 0.5)
	self.valueHandle.BackgroundColor3 = self:color()
end

function ColorPicker:note(text: string)
	self.noteToken = (self.noteToken or 0) + 1
	local noteToken = self.noteToken
	self.title.Text = text
	self.title.TextColor3 = color.deny
	task.delay(2.5, function()
		if self.noteToken == noteToken then
			self.title.Text = "My colors"
			self.title.TextColor3 = color.textDim
		end
	end)
end

function ColorPicker.setTarget(p, p2: string, p3: string?)
	local text = `<font color="#FFD640">{p2}</font>`

	if p3 and p3 ~= "" then
		text ..= `  ·  {p3}`
	end

	p.targetLabel.Text = text
end

function ColorPicker:setVisible(visible: boolean)
	self.root.Visible = visible

	if not visible then
		self:stopPad(false)
	end
end

return ColorPicker