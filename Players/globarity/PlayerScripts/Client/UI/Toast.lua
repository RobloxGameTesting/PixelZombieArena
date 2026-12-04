local ReplicatedStorage = game:GetService("ReplicatedStorage")

local noticeSeconds = require(ReplicatedStorage.Shared.Util.noticeSeconds)

local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local vector2 = Vector2.new(20, 7)

local Toast = {}
Toast.__index = Toast

function Toast.new(p, connections, isMenuOpen, bottomOf)
	local object = setmetatable({}, Toast)
	local screenRoot = Kit.screenRoot(p, connections, "ToastRoot")
	screenRoot.ZIndex = 200
	object.root = screenRoot
	object.isMenuOpen = isMenuOpen
	object.bottomOf = bottomOf
	object.label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -66),
		Size = UDim2.fromOffset(820, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		FontFace = Style.font.heavy,
		TextSize = 25,
		Text = "",
		Outline = 2.5,
		Visible = false,
		ZIndex = 2,
		Parent = screenRoot
	})

	object.stroke = object.label:FindFirstChildOfClass("UIStroke")

	object.box = nil
	object.boxShown = false

	table.insert(connections, object.label:GetPropertyChangedSignal("TextBounds"):Connect(function()
		if object.boxShown then
			object:fitBox()
		end
	end))

	return object
end

function Toast:ensureBox()
	if self.box then
		return self.box
	end

	local box

	if PixelUi.on() then
		box = PixelUi.image("ui_pill", {
			AnchorPoint = Vector2.new(0.5, 1),
			ImageTransparency = 0.2,
			ZIndex = 1,
			Visible = false,
			Parent = self.root
		})

		self.boxProperty = "ImageTransparency"
	else
		box = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Style.color.panel,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			ZIndex = 1,
			Visible = false,
			Parent = self.root
		}, { Create("UICorner", { CornerRadius = Style.radius.small }) })

		self.boxProperty = "BackgroundTransparency"
	end

	self.box = box
	return box
end

local function textSize(label) -- 1 equivalent call inferred from this helper
	local v = label.AbsoluteSize.X / math.max(1, label.Size.X.Offset)
	return label.TextBounds / math.max(v, 0.001)
end

function Toast:fitBox()
	local v = textSize(self.label) -- inferred equivalent call
	self.box.Size = UDim2.fromOffset(math.ceil(v.X + vector2.X * 2), (math.ceil(v.Y + vector2.Y * 2)))
end

function Toast:place(flag: boolean)
	local v = flag and 10 or math.max(66, not self.bottomOf and 0 or self.bottomOf())
	self.label.Position = UDim2.new(0.5, 0, 1, -v)
	local v2

	if flag then
		v2 = self:ensureBox()
	else
		v2 = self.box
	end

	self.boxShown = flag

	if v2 then
		v2.Visible = flag

		if flag then
			self:fitBox()
			v2.Position = UDim2.new(0.5, 0, 1, -10 + vector2.Y)
			v2[self.boxProperty] = 0.2
		end
	end
end

function Toast:show(text: string, color: Color3?)
	local label = self.label
	local stroke = self.stroke
	local isMenuOpen = self.isMenuOpen
	label.Text = text
	label.TextColor3 = color or Style.color.text

	Kit.tween(label, 0, { TextTransparency = 0 })
	Kit.tween(stroke, 0, { Transparency = 0.25 })
	label.TextTransparency = 0
	stroke.Transparency = 0.25
	label.Visible = true
	self:place(isMenuOpen ~= nil and isMenuOpen())
	local token = {}
	self.token = token
	local v = noticeSeconds(text)

	if isMenuOpen and noticeSeconds("") < v then
		task.spawn(function()
			local v2 = os.clock() + v - 0.2

			while os.clock() < v2 do
				task.wait(0.2)

				if self.token ~= token or not label.Parent then
					break
				end

				local menuOpen = isMenuOpen()

				if menuOpen ~= self.boxShown then
					self:place(menuOpen)
				end
			end
		end)
	end

	task.delay(v, function()
		if self.token == token and label.Parent then
			Kit.tween(label, 0.4, { TextTransparency = 1 })
			Kit.tween(stroke, 0.4, { Transparency = 1 })

			if self.box and self.boxShown then
				Kit.tween(self.box, 0.4, { [self.boxProperty] = 1 })
			end
		end
	end)
end

return Toast