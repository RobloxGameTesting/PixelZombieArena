local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Create = require(script.Parent.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local IconAtlas = require(script.Parent.IconAtlas)
local InputMode = require(script.Parent.Parent.InputMode)
local PixelText = require(script.Parent.PixelText)
local PixelUi = require(script.Parent.PixelUi)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local color2 = Color3.new(1, 1, 1)

local color3 = Color3.fromRGB(248, 248, 248)

local Kit = {}
Kit.WINDOW_HEADER = 56
local v = {
	primary = { face = color.primary, lip = color.primaryLip, text = color.text },
	secondary = { face = color.secondary, lip = color.secondaryLip, text = color.text },
	accent = { face = color.accent, lip = color.accentLip, text = color.textDark },
	danger = { face = color.danger, lip = color.dangerLip, text = color.text },
	info = { face = color.info, lip = color.infoLip, text = color.text },
	disabled = {
		face = Color3.fromRGB(58, 62, 74),
		lip = Color3.fromRGB(36, 38, 46),
		text = color.textDim
	},
	buy = {
		top = Color3.fromRGB(196, 255, 72),
		face = Color3.fromRGB(60, 194, 42),
		lip = Color3.fromRGB(30, 108, 22),
		text = color.text
	},
	gold = {
		top = Color3.fromRGB(255, 232, 110),
		face = Color3.fromRGB(240, 156, 28),
		lip = Color3.fromRGB(150, 84, 12),
		text = color.text
	},
	purple = {
		top = Color3.fromRGB(170, 120, 240),
		face = Color3.fromRGB(122, 72, 214),
		lip = Color3.fromRGB(62, 36, 150),
		text = color.text,
		pixelSprite = "info",
		pixelTint = Color3.fromRGB(255, 92, 196)
	},
	teal = {
		top = Color3.fromRGB(110, 236, 230),
		face = Color3.fromRGB(28, 170, 180),
		lip = Color3.fromRGB(14, 96, 110),
		text = color.text,
		pixelSprite = "info",
		pixelTint = Color3.fromRGB(40, 255, 150)
	}
}

Kit.BUTTON_STYLES = v

local function lighten(header: Color3, p: number) -- 3 equivalent calls inferred from this helper
	return header:Lerp(color2, p)
end

local function take(p, p2: string) -- 45 equivalent calls inferred from this helper
	local v2 = p[p2]
	p[p2] = nil
	return v2
end

function Kit.tween(instance, duration: number, goal, p, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, p or Enum.EasingStyle.Quad, p2 or Enum.EasingDirection.Out),
		goal
	)

	tween:Play()
	return tween
end

function Kit:label()
	local outline = take(self, "Outline") -- inferred equivalent call
	local fit = take(self, "Fit") -- inferred equivalent call
	self.BackgroundTransparency = 1
	self.FontFace = self.FontFace or Style.font.bold
	self.TextColor3 = self.TextColor3 or color.text
	self.TextSize = self.TextSize or Style.textSize.body
	local parent = Create("TextLabel", self)

	if outline then
		Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = type(outline) ~= "number" and 2 or outline,
			Transparency = 0.25,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Parent = parent
		})
	end

	if not fit then
		return parent
	end

	local fitText = Kit.fitText

	if type(fit) ~= "number" then
		fit = nil
	end

	fitText(parent, fit)

	return parent
end

local function watchFit(instance, instance2, callback, fn)
	local flag = false
	local v2 = instance2.AbsoluteSize.X > 0

	local v3 = nil
	local v4 = nil
	local v5 = nil
	local function fit() -- 1 equivalent call inferred from this helper
		local absoluteSize = instance2.AbsoluteSize
		local text = instance.Text
		local fontFace = instance.FontFace

		if absoluteSize == v3 and text == v4 and fontFace == v5 then
			return
		end

		callback()
		local absoluteSize2 = instance2.AbsoluteSize
		local text2 = instance.Text
		local fontFace2 = instance.FontFace
		v3 = absoluteSize2
		v4 = text2
		v5 = fontFace2
	end
	instance:GetPropertyChangedSignal("Text"):Connect(fit)
	instance:GetPropertyChangedSignal("FontFace"):Connect(fit)
	local v6 = false
	instance:GetPropertyChangedSignal("TextBounds"):Connect(function()
		if v6 or instance.Text == "" or not fn() then
			return
		end

		v6 = true
		task.defer(function()
			v6 = false

			if instance.Parent and fn() then
				callback()
				local absoluteSize = instance2.AbsoluteSize
				local text = instance.Text
				local fontFace = instance.FontFace
				v3 = absoluteSize
				v4 = text
				v5 = fontFace
			end
		end)
	end)
	instance2:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if flag then
			return
		end

		flag = true
		local v7 = not v2
		v2 = true
		local function run()
			flag = false

			if instance.Parent then
				fit() -- inferred equivalent call
			end
		end

		if v7 then
			task.defer(run)
		else
			task.delay(0.15, run)
		end
	end)
	local absoluteSize = instance2.AbsoluteSize
	local text = instance.Text
	local fontFace = instance.FontFace

	if absoluteSize ~= v3 or text ~= v4 or fontFace ~= v5 then
		callback()
		v3 = instance2.AbsoluteSize
		v4 = instance.Text
		v5 = instance.FontFace
	end
end

function Kit:fitText(p: number?)
	local textSize = self.TextSize
	local v2 = p or math.max(9, (math.floor(textSize * 0.7)))

	if PixelText.isPixel(self) then
		PixelText.fit(self, textSize, v2)
		return self
	end

	watchFit(self, self, function()
		if self.TextSize ~= textSize then
			self.TextSize = textSize
		end

		if self.Text == "" or self.AbsoluteSize.X <= 0 then
			return
		end

		while not self.TextFits do
			if v2 < self.TextSize then
				self.TextSize -= 1
			else
				break
			end
		end
	end, function(): boolean
		return not self.TextFits and v2 < self.TextSize and self.AbsoluteSize.X > 0
	end)

	return self
end

local function pixelPanel(p, p2: string)
	local top = take(p, "Top") -- inferred equivalent call
	local bottom = take(p, "Bottom") -- inferred equivalent call
	take(p, "Radius") -- inferred equivalent call
	take(p, "Edge") -- inferred equivalent call
	p.ImageTransparency = p.BackgroundTransparency or Style.panelTransparency
	p.BackgroundTransparency = 1
	p.BackgroundColor3 = nil
	p.BorderSizePixel = 0

	if top or bottom then
		p.ImageColor3 = (bottom or top):Lerp(top or bottom, 0.5)
		p2 = "ui_card_tint"
	end

	return PixelUi.image(p2, p)
end

function Kit:panel()
	if PixelUi.on() then
		return (pixelPanel(self, "ui_panel"))
	end

	local v2 = take(self, "Top") or color.panelTop -- inferred equivalent call
	local v3 = take(self, "Bottom") or color.panel -- inferred equivalent call
	local cornerRadius = take(self, "Radius") or Style.radius.large -- inferred equivalent call
	local edge = take(self, "Edge") -- inferred equivalent call
	self.BackgroundColor3 = color2
	self.BackgroundTransparency = self.BackgroundTransparency or Style.panelTransparency
	self.BorderSizePixel = 0
	local parent = Create("Frame", self, {
		Create("UICorner", { CornerRadius = cornerRadius }),
		Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(v2, v3) })
	})

	if edge ~= false then
		Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = type(edge) ~= "number" and 2 or edge,
			Transparency = 0.15,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent
		})
	end

	return parent
end

function Kit:inset()
	if PixelUi.on() then
		take(self, "Radius") -- inferred equivalent call
		self.ImageTransparency = self.BackgroundTransparency or 0.2
		self.BackgroundTransparency = 1
		self.BackgroundColor3 = nil
		self.BorderSizePixel = 0
		return (PixelUi.image("ui_inset", self))
	end

	self.BackgroundColor3 = self.BackgroundColor3 or color.inset
	self.BackgroundTransparency = self.BackgroundTransparency or 0.2
	self.BorderSizePixel = 0
	return Create("Frame", self, { Create("UICorner", {
			CornerRadius = take(self, "Radius") or Style.radius.medium -- inferred equivalent call
		}) })
end

function Kit.icon(p: string, p2)
	p2.BackgroundTransparency = 1
	p2.ScaleType = Enum.ScaleType.Fit
	local create = Create("ImageLabel", p2)
	Kit.setIcon(create, p)
	return create
end

local object = setmetatable({}, { __mode = "k" })

local function pixelIconName(p: string, state)
	local v2 = state and object[state]
	local v3

	if v2 then
		v3 = v2.size.Y.Offset
	else
		v3 = not state and 0 or state.Size.Y.Offset
	end

	if v3 > 0 and v3 <= 24 then
		local formatted = `icon_{p}Small`

		if PixelUi.sprite(formatted) then
			return formatted
		end
	end

	local formatted = `icon_{p}`
	return if PixelUi.sprite(formatted) then formatted else nil
end

local function applySnap(state, state2)
	if state2.busy then
		return
	end

	state2.busy = true
	local size = state2.size
	local scale2 = 1
	local flag = false
	local imageRectSize = state.ImageRectSize
	local x = math.abs(imageRectSize.X)
	local y = math.abs(imageRectSize.Y)
	local scale = state2.scale.Scale
	local v2 = not (size.X.Offset > 0 and scale > 0) and 0 or state.AbsoluteSize.X / (size.X.Offset * scale)

	if state2.pixel and v2 > 0 and x > 0 and y > 0 then
		local v3 = math.min(size.X.Offset * v2 / x, size.Y.Offset * v2 / y)

		if v3 >= 0.75 then
			scale2 = math.max(1, (math.floor(v3 + 0.5))) / v3
		else
			flag = true
		end
	end

	if math.abs(scale - scale2) > 0.0001 then
		state2.scale.Scale = scale2
	end

	if state2.pixel then
		local resampleMode

		if flag then
			resampleMode = Enum.ResamplerMode.Default
		else
			resampleMode = Enum.ResamplerMode.Pixelated
		end

		if state.ResampleMode ~= resampleMode then
			state.ResampleMode = resampleMode
		end
	end

	state2.busy = false
end

function Kit:snapIcon()
	local size = self.Size
	local anchorPoint = self.AnchorPoint
	local position = self.Position

	if size.X.Scale ~= 0 or size.Y.Scale ~= 0 or object[self] then
		return self
	end

	local v2 = {
		size = size,
		scale = Create("UIScale", { Name = "PixelSnap", Parent = self }),
		pixel = self.ResampleMode == Enum.ResamplerMode.Pixelated,
		busy = false
	}

	object[self] = v2

	if not (self.Parent and self.Parent:FindFirstChildWhichIsA("UIGridStyleLayout")) then
		self.AnchorPoint = Vector2.new(0.5, 0.5)
		self.Position = UDim2.new(
			position.X.Scale,
			position.X.Offset + size.X.Offset * (0.5 - anchorPoint.X),
			position.Y.Scale,
			position.Y.Offset + size.Y.Offset * (0.5 - anchorPoint.Y)
		)
	end

	self:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		applySnap(self, v2)
	end)
	applySnap(self, v2)
	return self
end

local object2 = setmetatable({}, { __mode = "k" })
local function rememberIcon(data, name: string?, pixel: boolean) -- 2 equivalent calls inferred from this helper
	object2[data] = {
		name = name,
		pixel = pixel,
		image = data.Image,
		offset = data.ImageRectOffset,
		size = data.ImageRectSize
	}
end

function Kit.iconOf(p)
	local v2 = object2[p]

	if v2 then
		return v2.name, v2.pixel
	end

	return nil, false
end

function Kit:setIcon(name: string?)
	local v2

	if name == nil then
		v2 = false
	else
		v2 = PixelUi.on()
	end

	local v3 = object2[self]

	if
		v3
		and v3.name == name
		and v3.pixel == v2
		and self.Image == v3.image
		and self.ImageRectOffset == v3.offset
		and self.ImageRectSize == v3.size
	then
		return
	end

	local v4 = object[self]

	if name and v2 then
		local v5 = pixelIconName(name, self)

		if v5 then
			PixelUi.paint(self, v5)
			self.ScaleType = Enum.ScaleType.Fit
			self.ResampleMode = Enum.ResamplerMode.Pixelated

			if v4 then
				v4.pixel = true
				applySnap(self, v4)
			end

			rememberIcon(self, name, v2) -- inferred equivalent call
			return
		end

		self.ResampleMode = Enum.ResamplerMode.Default
	end

	if v4 then
		v4.pixel = false
		v4.scale.Scale = 1
	end

	local v5 = IconAtlas and name and IconAtlas.icons[name]

	if v5 then
		self.Image = IconAtlas.atlases[v5.atlas]
		self.ImageRectOffset = Vector2.new(v5.rect[1], v5.rect[2])
		self.ImageRectSize = Vector2.new(v5.rect[3], v5.rect[4])
	else
		self.Image = ""
	end

	rememberIcon(self, name, v2) -- inferred equivalent call
end

local color4 = Color3.fromRGB(255, 120, 110)
function Kit:setTrophy(flag: boolean)
	local v2 = flag and Kit.hasIcon("trophyHard")
	Kit.setIcon(self, v2 and "trophyHard" or "trophy")
	local imageColor

	if flag and not v2 then
		imageColor = color4
	else
		imageColor = Color3.new(1, 1, 1)
	end

	self.ImageColor3 = imageColor
end

function Kit.hasIcon(p: string)
	local v2

	if IconAtlas == nil or IconAtlas.icons[p] == nil then
		v2 = PixelUi.on()

		if v2 then
			local formatted = `icon_{p}`

			if not PixelUi.sprite(formatted) then
				formatted = nil
			end

			return formatted ~= nil
		end
	else
		return true
	end

	return v2
end

function Kit:flipIcon()
	self.ImageRectOffset += Vector2.new(self.ImageRectSize.X, 0)
	self.ImageRectSize *= Vector2.new(-1, 1)
end

local v2 = {}

local function paintBadge(instance, value: string?, p, flag: boolean?)
	if flag then
		instance.Visible = InputMode.isGamepad()
	end

	local padGlyph = instance:FindFirstChild("PadGlyph")
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")
	local v3

	if p == nil then
		v3 = false
	else
		v3 = value == nil or InputMode.isGamepad()
	end

	local image = not (v3 and p) and "" or InputMode.image(p)

	if padGlyph then
		padGlyph.Image = image
		padGlyph.Visible = image ~= ""
	end

	local keyText = instance:FindFirstChild("KeyText")

	if keyText then
		keyText.Text = image ~= "" and "" or not (v3 and p) and (value or "") or InputMode.shortName(p)
		local keyPiece = instance:FindFirstChild("KeyPiece")

		if keyPiece then
			keyPiece.Visible = image == ""
		end
	else
		instance.Text = image ~= "" and "" or not (v3 and p) and (value or "") or InputMode.shortName(p)
		instance.BackgroundTransparency = image == "" and 0.1 or 1

		if uiStroke then
			uiStroke.Transparency = image == "" and 0.75 or 1
		end
	end
end

InputMode.onChanged(function()
	for k, v3 in v2 do
		if k.Parent then
			paintBadge(k, v3.key, v3.padKey, v3.padOnly)
		else
			v2[k] = nil
		end
	end
end)

function Kit.keyBadge(value: string?, p, padKey, padOnly: boolean?)
	local v3 = PixelUi.on()
	p.BackgroundColor3 = color.inset
	p.BackgroundTransparency = v3 and 1 or 0.1
	p.FontFace = Style.font.heavy
	p.Text = v3 and "" or value or ""
	p.TextSize = p.TextSize or 13
	p.TextColor3 = color.text
	local parent

	if v3 then
		parent = Create("TextLabel", p)
		PixelUi.image("ui_key", {
			Name = "KeyPiece",
			Size = UDim2.fromScale(1, 1),
			ZIndex = parent.ZIndex,
			Parent = parent
		})

		Create("TextLabel", {
			Name = "KeyText",
			Size = UDim2.new(1, 0, 1, -PixelUi.ART_SCALE),
			BackgroundTransparency = 1,
			FontFace = Style.font.heavy,
			Text = value or "",
			TextSize = parent.TextSize,
			TextColor3 = color.textDark,
			ZIndex = parent.ZIndex + 1,
			Parent = parent
		})
	else
		parent = Create("TextLabel", p, {
			Create("UICorner", { CornerRadius = Style.radius.small }),
			Create("UIStroke", {
				Color = color2,
				Transparency = 0.75,
				Thickness = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})
	end

	if not padKey then
		return parent
	end

	local padGlyph = {
		Name = "PadGlyph",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.35, 1.35),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 0,
		Visible = false,
		Parent = 0
	}
	local zIndex

	if v3 then
		zIndex = parent.ZIndex + 2
	else
		zIndex = parent.ZIndex
	end

	padGlyph.ZIndex = zIndex

	padGlyph.Parent = parent
	Create("ImageLabel", padGlyph)

	v2[parent] = { key = value, padKey = padKey, padOnly = padOnly }
	parent.Destroying:Connect(function()
		v2[parent] = nil
	end)
	paintBadge(parent, value, padKey, padOnly)

	return parent
end

function Kit:button()
	local text2 = take(self, "Text") or "" -- inferred equivalent call
	local icon = take(self, "Icon") -- inferred equivalent call
	local kind2 = take(self, "Kind") or "primary" -- inferred equivalent call

	local textSize = take(self, "TextSize") or Style.textSize.button -- inferred equivalent call
	local onClick = take(self, "OnClick") -- inferred equivalent call
	local v3 = take(self, "IconSize") or math.floor(textSize * 1.35) -- inferred equivalent call
	self.BackgroundTransparency = 1
	local v4 = Create("Frame", self)

	local v5 = PixelUi.on()
	local v6 = not v5 and 0 or PixelUi.lip("ui_button_primary") * PixelUi.ART_SCALE
	local v7 = nil
	local v8 = nil
	local v9 = nil
	local v10

	if v5 then
		v10 = Create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 2,
			Parent = v4
		})

		v9 = PixelUi.image("ui_button_secondary", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			Parent = v10
		})
	else
		v7 = Create("Frame", {
			Position = UDim2.fromOffset(0, Style.buttonLip),
			Size = UDim2.new(1, 0, 1, -Style.buttonLip),
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = v4
		}, { Create("UICorner", { CornerRadius = Style.radius.medium }) })

		v10 = Create("TextButton", {
			Size = UDim2.new(1, 0, 1, -Style.buttonLip),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 2,
			Parent = v4
		}, {
			Create("UICorner", { CornerRadius = Style.radius.medium }),
			Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				Transparency = 0.35,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		v8 = Create("UIGradient", { Rotation = 90, Parent = v10 })
	end

	local size

	if v5 then
		size = UDim2.new(1, 0, 1, -v6)
	else
		size = UDim2.fromScale(1, 1)
	end

	local parent = Create("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		ZIndex = v5 and 2 or 1,
		Parent = v10
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local icon2 = Create("ImageLabel", {
		Size = UDim2.fromOffset(v3, v3),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		LayoutOrder = 1,
		Visible = false,
		Parent = parent
	})

	local label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.heavy,
		Text = text2,
		TextSize = textSize,
		LayoutOrder = 2,
		Outline = math.max(1.5, textSize / 13),
		Parent = parent
	})

	local uiStroke = label:FindFirstChildOfClass("UIStroke")

	local v11 = {
		root = v4,
		face = v10,
		label = label,
		icon = icon2,
		enabled = true,
		kind = kind2
	}
	local v12 = false
	local v13 = false
	local function paint()
		local v14 = v[not v11.enabled and "disabled" or v11.kind]
		local enabled = v12 and v11.enabled

		if v5 then
			local v15 = not v11.enabled and "disabled" or v11.kind
			local pixelTint = nil

			if not PixelUi.sprite("ui_button_" .. v15) then
				if v14.pixelSprite and PixelUi.sprite("ui_button_" .. v14.pixelSprite) then
					v15 = v14.pixelSprite
					pixelTint = v14.pixelTint
				else
					v15 = "secondary"
				end
			end

			PixelUi.paint(v9, "ui_button_" .. v15 .. (v13 and "_pressed" or ""))
			local v16 = v9
			local imageColor

			if enabled then
				imageColor = pixelTint or color2
			elseif pixelTint then
				imageColor = pixelTint:Lerp(Color3.new(), 1 - color3.R)
			else
				imageColor = color3
			end

			v16.ImageColor3 = imageColor
		else
			local v15

			if v14.top then
				if enabled then
					v15 = lighten(v14.top, 0.18) -- inferred equivalent call
				else
					v15 = v14.top
				end
			else
				v15 = lighten(v14.face, enabled and 0.28 or 0.16) -- inferred equivalent call
			end

			v8.Color = ColorSequence.new(v15, v14.face)
			v7.BackgroundColor3 = v14.lip
		end

		label.TextColor3 = v14.text
		uiStroke.Transparency = v14.text == color.textDark and 1 or 0.3
		icon2.ImageTransparency = v11.enabled and 0 or 0.45
	end
	local function press(flag: boolean)
		v13 = flag and v11.enabled

		if not v5 then
			Kit.tween(v10, 0.06, {
				Position = UDim2.fromOffset(0, not v13 and 0 or Style.buttonLip - 1)
			})

			return
		end

		parent.Position = UDim2.fromOffset(0, not v13 and 0 or PixelUi.ART_SCALE)
		paint()
	end

	function v11.setText(text: string)
		label.Text = text
		label.Visible = text ~= ""
	end
	function v11.setKind(kind: string)
		v11.kind = kind
		paint()
	end
	function v11.setEnabled(flag: boolean)
		if v11.enabled == flag and v10.Active == flag then
			return
		end

		v11.enabled = flag
		v10.Active = flag
		paint()
	end
	function v11.setIcon(p: string?)
		Kit.setIcon(icon2, p)
		icon2.Visible = p ~= nil and Kit.hasIcon(p)
	end

	local v14 = math.max(10, (math.floor(textSize * 0.7)))
	local function fitLabel()
		if label.TextSize ~= textSize then
			label.TextSize = textSize
		end

		local x = v10.AbsoluteSize.X

		if x <= 0 or label.Text == "" then
			return
		end

		local v15 = x - 12 - (not icon2.Visible and 0 or icon2.AbsoluteSize.X + 8)

		while v15 < label.TextBounds.X do
			if v14 < label.TextSize then
				label.TextSize -= 1
			else
				break
			end
		end
	end

	if PixelText.isPixel(label) then
		PixelText.fit(label, textSize, v14, function()
			return v10.AbsoluteSize.X - 12 - (not icon2.Visible and 0 or icon2.AbsoluteSize.X + 8)
		end, v10)

		icon2:GetPropertyChangedSignal("Visible"):Connect(function()
			PixelText.refit(label)
		end)
	else
		watchFit(label, v10, fitLabel, function(): boolean
			local x = v10.AbsoluteSize.X
			local v15 = x - 12 - (not icon2.Visible and 0 or icon2.AbsoluteSize.X + 8)
			return x > 0 and v15 < label.TextBounds.X and v14 < label.TextSize
		end)

		icon2:GetPropertyChangedSignal("Visible"):Connect(fitLabel)
	end

	v10.MouseEnter:Connect(function()
		v12 = true
		paint()
	end)

	v10.SelectionGained:Connect(function()
		v12 = true
		paint()
	end)
	v10.SelectionLost:Connect(function()
		v12 = false
		paint()
	end)
	v10.MouseLeave:Connect(function()
		v12 = false
		paint()

		if v13 then
			press(false)
		end
	end)
	v10.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			press(true)
		end
	end)
	v10.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			press(false)
		end
	end)
	v10.Activated:Connect(function()
		if not v11.enabled then
			return
		end

		Sounds.play("UIClick")

		if onClick then
			onClick()
		end
	end)

	v11.setText(text2)
	v11.setIcon(icon)
	paint()
	return v11
end

function Kit:bar()
	local imageColor = take(self, "Color") or color.hp -- inferred equivalent call
	local visible = take(self, "Trail") ~= false -- inferred equivalent call
	local textSize = take(self, "TextSize") -- inferred equivalent call
	local v3 = PixelUi.on()
	local v4 = nil
	local v5, v6, v7

	if v3 then
		self.BackgroundTransparency = 1
		self.BorderSizePixel = 0
		v5 = PixelUi.image("ui_bar_frame", self)
		local parent = Create("Frame", {
			Position = UDim2.fromOffset(PixelUi.ART_SCALE, PixelUi.ART_SCALE),
			Size = UDim2.new(1, -PixelUi.ART_SCALE * 2, 1, -PixelUi.ART_SCALE * 2),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = v5
		})

		v6 = PixelUi.image("ui_bar_fill", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color.hpTrail,
			Visible = visible,
			ZIndex = 1,
			Parent = parent
		})

		v7 = PixelUi.image("ui_bar_fill", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			Parent = parent
		})
	else
		self.BackgroundColor3 = color.inset
		self.BorderSizePixel = 0
		v5 = Create("Frame", self, {
			Create("UICorner", { CornerRadius = Style.radius.bar }),
			Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				Transparency = 0.2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		v6 = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color.hpTrail,
			BorderSizePixel = 0,
			Visible = visible,
			Parent = v5
		}, { Create("UICorner", { CornerRadius = Style.radius.bar }) })

		v7 = Create(
			"Frame",
			{
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				Parent = v5
			},
			{ Create("UICorner", { CornerRadius = Style.radius.bar }) }
		)

		v4 = Create("UIGradient", { Rotation = 90, Parent = v7 })
	end

	local label

	if textSize then
		label = Kit.label({
			Size = UDim2.fromScale(1, 1),
			FontFace = Style.font.display,
			TextSize = textSize,
			ZIndex = 3,
			Outline = 1.5,
			Parent = v5
		})
	end

	local v8 = { root = v5, fill = v7, label = label, share = 1 }
	local v9 = nil
	local v10 = nil
	function v8.set(value: number, color5: Color3?)
		local share = math.clamp(value, 0, 1)

		if color5 then
			imageColor = color5
		end

		if share == v8.share and imageColor == v10 then
			return
		end

		if imageColor ~= v10 then
			v10 = imageColor

			if v3 then
				v7.ImageColor3 = imageColor
			else
				v4.Color = ColorSequence.new(lighten(imageColor, 0.3), imageColor) -- inferred equivalent call
			end
		end

		v7.Size = UDim2.fromScale(share, 1)
		v7.Visible = share > 0.001

		if visible then
			if v9 then
				v9:Cancel()
			end

			if share < v8.share then
				v6.Size = UDim2.fromScale(v8.share, 1)
				v9 = TweenService:Create(
					v6,
					TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25),
					{ Size = UDim2.fromScale(share, 1) }
				)

				v9:Play()
			else
				v6.Size = UDim2.fromScale(share, 1)
			end
		end

		v8.share = share
	end
	v8.set(1)
	return v8
end

function Kit.isTouch()
	if
		RunService:IsStudio() and Players.LocalPlayer and Players.LocalPlayer:GetAttribute("DevTouch") == true
		or RunService:IsStudio() and UserInputService.TouchEnabled
	then
		return true
	end

	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end

Kit.smoothText = PixelText.smoothText

function Kit.touchSize(p: number, p2: number)
	if Kit.isTouch() and (not RunService:IsStudio() or workspace:GetAttribute("TouchTextOff") ~= true) then
		return (math.max(p, p2))
	end

	return p
end

function Kit:fixAutoWidth()
	local function fit()
		if self.AbsoluteSize.X <= 0 or self.Text == "" then
			return
		end

		local y = self.Size.Y
		self.AutomaticSize = Enum.AutomaticSize.None
		self.Size = UDim2.new(UDim.new(0, 1000), y)
		local v3 = self.AbsoluteSize.X / 1000

		if v3 <= 0 then
			self.AutomaticSize = Enum.AutomaticSize.X
			return
		end

		local uiStroke = self:FindFirstChildOfClass("UIStroke")
		local v4 = not uiStroke and 0 or uiStroke.Thickness * 2
		self.Size = UDim2.new(UDim.new(0, math.ceil(self.TextBounds.X / v3 + v4) + 2), y)
	end
	local v3 = false
	self:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not v3 and self.AbsoluteSize.X > 0 then
			v3 = true
			fit()
		end
	end)
	self:GetPropertyChangedSignal("Text"):Connect(function()
		task.defer(fit)
	end)

	local v4 = false
	self:GetPropertyChangedSignal("TextBounds"):Connect(function()
		if not v3 or v4 or self.AutomaticSize ~= Enum.AutomaticSize.None then
			return
		end

		local uiStroke = self:FindFirstChildOfClass("UIStroke")
		local v5 = not uiStroke and 0 or uiStroke.Thickness * 2
		local offset = self.Size.X.Offset

		if offset <= 0 or self.AbsoluteSize.X <= 0 then
			return
		end

		local v6 = self.AbsoluteSize.X / offset

		if math.abs(self.TextBounds.X / v6 + v5 + 2 - offset) <= 3 then
			return
		end

		v4 = true
		task.defer(function()
			v4 = false
			fit()
		end)
	end)
	task.defer(fit)
end

function Kit.compact(): boolean
	if not PixelUi.on() then
		return false
	end

	if RunService:IsStudio() and Players.LocalPlayer and Players.LocalPlayer:GetAttribute("DevCompact") == true then
		return true
	end

	return false
end

local v3 = { 0.5, 2, 5 }
local object3 = setmetatable({}, { __mode = "k" })
local function unstickText(guiObject)
	if not guiObject.Parent or guiObject:IsA("GuiObject") and not guiObject.Visible then
		return
	end

	for _, guiObject2 in guiObject:GetDescendants() do
		if not ((guiObject2:IsA("TextLabel") or guiObject2:IsA("TextButton")) and guiObject2.AutomaticSize ~= Enum.AutomaticSize.None and guiObject2.Text ~= "") then
			continue
		end

		local absoluteSize = guiObject2.AbsoluteSize
		local textBounds = guiObject2.TextBounds
		local automaticSize = guiObject2.AutomaticSize

		if not (automaticSize ~= Enum.AutomaticSize.Y and absoluteSize.X + 1 < textBounds.X or automaticSize ~= Enum.AutomaticSize.X and absoluteSize.Y + 1 < textBounds.Y) then
			continue
		end

		local text = guiObject2.Text
		local text2 = text .. " "

		if RunService:IsStudio() then
			guiObject2:SetAttribute("Unstuck", (guiObject2:GetAttribute("Unstuck") or 0) + 1)
		end

		guiObject2.Text = text2
		task.defer(function()
			if guiObject2.Text == text2 then
				guiObject2.Text = text
			end
		end)
	end
end
function Kit.unstickText(p)
	local v4 = {}
	object3[p] = v4

	for _, duration in v3 do
		task.delay(duration, function()
			if object3[p] == v4 then
				unstickText(p)
			end
		end)
	end
end

function Kit.screenRoot(instance, connections, name: string, p: number?)
	local parent = Create("Frame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = instance
	})

	local create = Create("UIScale", { Parent = parent })
	local function fit()
		local y = instance.AbsoluteSize.Y

		if y <= 0 then
			return
		end

		local v4 = y / (Kit.isTouch() and 720 or InputMode.tenFoot() and 860 or 1000)

		if p and Kit.isTouch() then
			v4 = math.min(v4, instance.AbsoluteSize.X / p)
		end

		local scale = math.clamp(v4, 0.45, 1.3)

		if scale ~= create.Scale then
			Kit.unstickText(parent)
		end

		create.Scale = scale
		parent.Size = UDim2.fromScale(1 / create.Scale, 1 / create.Scale)
	end
	fit()
	Kit.unstickText(parent)
	table.insert(connections, instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	return parent
end

function Kit.topBarBottom()
	local success, result = pcall(function()
		return GuiService.TopbarInset
	end)

	if success and result and result.Max.Y > 0 then
		return result.Max.Y
	end

	return GuiService:GetGuiInset().Y
end

local function ignoresInset(screenGui)
	if not screenGui:IsA("ScreenGui") then
		screenGui = screenGui:FindFirstAncestorWhichIsA("ScreenGui")
	end

	return screenGui ~= nil and screenGui.IgnoreGuiInset
end

function Kit:fit(screenGui, callback, p: number, p2: number, connections, callback2)
	local parent = self.Parent
	local v4

	if parent == nil then
		v4 = false
	else
		v4 = parent:IsA("GuiObject")

		if v4 then
			if parent.AnchorPoint.Y == 0.5 and parent.Position.Y.Scale == 0.5 then
				local v5

				if screenGui:IsA("ScreenGui") then
					v5 = screenGui
				else
					v5 = screenGui:FindFirstAncestorWhichIsA("ScreenGui")
				end

				v4 = not (v5 == nil) and v5.IgnoreGuiInset
			else
				v4 = false
			end
		end
	end

	local function fit()
		local absoluteSize = screenGui.AbsoluteSize
		local v5

		if typeof(callback) == "function" then
			v5 = callback()
		else
			v5 = callback
		end

		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			local v6

			if v4 then
				v6 = Kit.topBarBottom()
				local position = parent.Position
				parent.Position = UDim2.new(position.X.Scale, position.X.Offset, 0.5, v6 / 2)
			else
				v6 = 0
			end

			local v7

			if callback2 then
				v7 = math.max(p, callback2())
			else
				v7 = p
			end

			local scale = math.min(p2, (absoluteSize.X - v7 * 2) / v5.X, (absoluteSize.Y - v6 - p * 2) / v5.Y)

			if scale ~= self:GetAttribute("BaseScale") and parent then
				Kit.unstickText(parent)
			end

			self.Scale = scale
			self:SetAttribute("BaseScale", self.Scale)
		end
	end
	fit()
	table.insert(connections, screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))

	if v4 then
		pcall(function()
			table.insert(connections, GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit))
		end)
	end

	return fit
end

Kit.ACTION_SIZE = 190
Kit.ACTION_RIGHT = 150
Kit.ACTION_BOTTOM = 70
function Kit.actionCircle(p: string, p2)
	p2.AnchorPoint = Vector2.new(1, 1)
	p2.Position = UDim2.new(1, -Kit.ACTION_RIGHT, 1, -Kit.ACTION_BOTTOM)
	p2.Size = UDim2.fromOffset(Kit.ACTION_SIZE, Kit.ACTION_SIZE)
	p2.BackgroundColor3 = Color3.new(0, 0, 0)
	p2.BackgroundTransparency = p2.BackgroundTransparency or 0.62

	if p == "TextButton" then
		p2.Text = ""
		p2.AutoButtonColor = false
	end

	return Create(p, p2, {
		Create("UICorner", { CornerRadius = Style.radius.round }),
		Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 3, Transparency = 0.6 })
	})
end

function Kit:popIn()
	local baseScale = self:GetAttribute("BaseScale") or self.Scale
	self.Scale = baseScale * 0.9
	Kit.tween(self, 0.22, { Scale = baseScale }, Enum.EasingStyle.Back)

	if self.Parent then
		Kit.unstickText(self.Parent)
	end
end

function Kit:window()
	local text = take(self, "Title") or "" -- inferred equivalent call
	local icon = take(self, "Icon") -- inferred equivalent call
	local v4 = take(self, "OnClose") -- inferred equivalent call
	local size = take(self, "Size") -- inferred equivalent call
	self.Size = UDim2.fromOffset(size.X, size.Y)
	self.Active = true

	self.BackgroundTransparency = self.BackgroundTransparency or Style.panelTransparency / 2
	local v5 = PixelUi.on()
	local v6

	if v5 then
		v6 = pixelPanel(self, "ui_window")
	else
		v6 = Kit.panel(self)
	end

	if not v5 then
		local v7 = 56 / size.Y
		local uiGradient = v6:FindFirstChildOfClass("UIGradient")
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, lighten(color.header, 0.1)),
			ColorSequenceKeypoint.new(v7 - 0.001, color.header),
			ColorSequenceKeypoint.new(v7, color.panelTop),
			ColorSequenceKeypoint.new(1, color.panel)
		})
	end

	local scale = Create("UIScale", { Parent = v6 })
	local v7 = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		Parent = v6
	})

	if v5 then
		PixelUi.image("ui_window_header", { Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = v7 })
	else
		Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = color.panelEdge,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v7
		})
	end

	local icon2, v8

	if icon and Kit.hasIcon(icon) then
		icon2 = Kit.icon(icon, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 16, 0.5, 0),
			Size = UDim2.fromOffset(36, 36),
			ZIndex = 3,
			Parent = v7
		})
		v8 = 60
	else
		v8 = 22
	end

	local label = Kit.label({
		Position = UDim2.fromOffset(v8, 0),
		Size = UDim2.new(1, -v8 - 70, 1, 0),
		FontFace = Style.font.heavy,
		Text = text,
		TextSize = Style.textSize.title,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = v7
	})

	local v9 = {
		root = v6,
		header = v7,
		body = Create("Frame", {
			Position = UDim2.fromOffset(0, 56),
			Size = UDim2.new(1, 0, 1, -56),
			BackgroundTransparency = 1,
			Parent = v6
		}),
		title = label,
		icon = icon2,
		scale = scale
	}

	if v4 then
		local button = Kit.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, -1),
			Size = UDim2.fromOffset(42, 42),
			Kind = "danger",
			Text = "X",
			TextSize = 30,
			ZIndex = 5,
			OnClick = v4,
			Parent = v7
		})

		button.face.SelectionOrder = 100
		v9.closeButton = button

		if Kit.isTouch() then
			Create("TextButton", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, 96, 1, 14),
				BackgroundTransparency = 1,
				Text = "",
				Selectable = false,
				ZIndex = 3,
				Parent = v7
			}).Activated:Connect(function()
				Sounds.play("UIClick")
				v4()
			end)
		end
	end

	Gamepad.register(v6, { back = v4 })
	function v9.open()
		v6.Visible = true
		Sounds.play("UIOpen")
		Kit.popIn(scale)
	end
	function v9.close()
		v6.Visible = false
	end
	function v9.isOpen()
		return v6.Visible
	end

	return v9
end

local color5 = Color3.fromRGB(255, 32, 32)
function Kit.redDot(instance, visible: boolean, value: number?)
	local v4 = instance:FindFirstChild("RedDot")

	if not v4 then
		if not visible then
			return
		end

		if PixelUi.on() then
			local v5 = value or 7 * PixelUi.ART_SCALE
			local image = PixelUi.image("ui_dot", {
				Name = "RedDot",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -v5 * 0.25, 0, v5 * 0.25),
				Size = UDim2.fromOffset(v5, v5),
				ZIndex = 20,
				Parent = instance
			})

			image.Visible = visible
			return
		end

		value = value or 18
		v4 = Create("Frame", {
			Name = "RedDot",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -value * 0.25, 0, value * 0.25),
			Size = UDim2.fromOffset(value, value),
			BackgroundColor3 = color5,
			BorderSizePixel = 0,
			ZIndex = 20,
			Parent = instance
		}, { Create("UICorner", { CornerRadius = Style.radius.round }) })
	end

	v4.Visible = visible
end

function Kit.stand(parent, udim: UDim, udim2: UDim, p: number, backgroundColor: Color3)
	if not PixelUi.on() then
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(udim, udim2),
			Size = UDim2.fromOffset(p, (math.floor(p * 0.26))),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			Parent = parent
		}, { Create("UICorner", { CornerRadius = Style.radius.round }) })
	end

	local v4 = PixelUi.ART_SCALE * 2
	local v5 = math.max(3, (math.floor(p * 0.26 / v4)))
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(udim, udim2),
		Size = UDim2.fromOffset(p, v5 * v4),
		BackgroundTransparency = 1,
		Parent = parent
	})

	for i = 1, v5 do
		local v6 = (i - 0.5) / v5 * 2 - 1
		local v7 = math.max(v4, math.floor(p * math.sqrt(1 - v6 * v6) / v4 + 0.5) * v4)
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, (i - 1) * v4),
			Size = UDim2.fromOffset(v7, v4),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			Parent = parent2
		})
	end

	return parent2
end

local v4 = {}

function Kit.addOverlayHole(p)
	table.insert(v4, p)
end

function Kit.removeOverlayHole(p)
	local index = table.find(v4, p)

	if index then
		table.remove(v4, index)
	end
end

local function subtractRect(items, list)
	local result = {}

	for _, item in items do
		if list[3] <= item[1] or list[1] >= item[3] or list[4] <= item[2] or list[2] >= item[4] then
			table.insert(result, item)
		else
			if list[2] > item[2] then
				table.insert(result, { item[1], item[2], item[3], list[2] })
			end

			if list[4] < item[4] then
				table.insert(result, { item[1], list[4], item[3], item[4] })
			end

			local v5 = math.max(item[2], list[2])
			local v6 = math.min(item[4], list[4])

			if list[1] > item[1] then
				table.insert(result, { item[1], v5, list[1], v6 })
			end

			if list[3] < item[3] then
				table.insert(result, { list[3], v5, item[3], v6 })
			end
		end
	end

	return result
end

local function layoutHoles(parent, list)
	local absolutePosition = parent.AbsolutePosition
	local absoluteSize = parent.AbsoluteSize
	local v5 = {
		{ 0, 0, absoluteSize.X, absoluteSize.Y }
	}

	for _, v6 in v4 do
		if not (v6.Parent and v6.Visible) then
			continue
		end

		local v7 = v6.AbsolutePosition - absolutePosition
		local absoluteSize2 = v6.AbsoluteSize
		v5 = subtractRect(v5, {
			v7.X,
			v7.Y,
			v7.X + absoluteSize2.X,
			v7.Y + absoluteSize2.Y
		})
	end

	for k, v6 in v5 do
		local v7 = list[k]

		if not v7 then
			v7 = Create("Frame", {
				Name = "Blocker",
				BackgroundTransparency = 1,
				Active = true,
				ZIndex = 0,
				Parent = parent
			})

			list[k] = v7
		end

		v7.Position = UDim2.fromOffset(v6[1], v6[2])
		v7.Size = UDim2.fromOffset(v6[3] - v6[1], v6[4] - v6[2])
		v7.Visible = true
	end

	for i = #v5 + 1, #list do
		list[i].Visible = false
	end
end

function Kit:overlay()
	local holes = take(self, "Holes") -- inferred equivalent call
	self.Size = UDim2.fromScale(1, 1)
	self.BackgroundColor3 = color.overlay
	self.BackgroundTransparency = self.BackgroundTransparency or 0.35
	self.BorderSizePixel = 0
	self.Active = not holes
	local parent = Create("Frame", self)

	if not holes then
		return parent
	end

	local v5 = {}
	local function relayout() -- 1 equivalent call inferred from this helper
		if parent.Visible then
			layoutHoles(parent, v5)
		end
	end
	parent:GetPropertyChangedSignal("Visible"):Connect(relayout)
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
	relayout() -- inferred equivalent call
	return parent
end

function Kit:slider()
	local v5 = math.clamp(take(self, "Value") or 1, 0, 1) -- inferred equivalent call
	local onChange = take(self, "OnChange") -- inferred equivalent call
	local onRelease = take(self, "OnRelease") -- inferred equivalent call
	local connections = take(self, "Connections") -- inferred equivalent call
	self.BackgroundTransparency = 1
	local v6 = Create("Frame", self)
	local v7 = PixelUi.on()
	local v8 = Create("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, not v7 and 12 or 6 * PixelUi.ART_SCALE),
		BackgroundColor3 = color.inset,
		BackgroundTransparency = v7 and 1 or 0,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = v6
	})
	local v9, v10

	if v7 then
		PixelUi.image("ui_slider_track", { Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = v8 })
		local parent = Create("Frame", {
			Position = UDim2.fromOffset(PixelUi.ART_SCALE, PixelUi.ART_SCALE),
			Size = UDim2.new(1, -PixelUi.ART_SCALE * 2, 1, -PixelUi.ART_SCALE * 2),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = v8
		})

		v9 = PixelUi.image("ui_bar_fill", {
			Size = UDim2.fromScale(v5, 1),
			ImageColor3 = color.accent,
			ZIndex = 2,
			Parent = parent
		})

		v10 = PixelUi.image("ui_slider_knob", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v5, 0.5),
			ZIndex = 3,
			Parent = v8
		})
	else
		Create("UIStroke", { Color = color.panelEdge, Thickness = 2, Parent = v8 })
		v9 = Create("Frame", {
			Size = UDim2.fromScale(v5, 1),
			BackgroundColor3 = color.accent,
			BorderSizePixel = 0,
			Parent = v8
		})

		v10 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v5, 0.5),
			Size = UDim2.fromOffset(16, 28),
			BackgroundColor3 = color.text,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = v8
		}, { Create("UIStroke", { Color = color.panelEdge, Thickness = 2 }) })
	end

	local v11 = { root = v6 }
	function v11.set(value: number)
		v5 = math.clamp(value, 0, 1)
		v9.Size = UDim2.fromScale(v5, 1)
		v10.Position = UDim2.fromScale(v5, 0.5)
	end
	local v12 = false
	local function follow(input) -- 2 equivalent calls inferred from this helper
		local v13 = (input.Position.X - v8.AbsolutePosition.X) / math.max(1, v8.AbsoluteSize.X)
		v11.set(math.round(v13 * 20) / 20)

		if onChange then
			onChange(v5)
		end
	end
	local function isPress(input): boolean -- 1 equivalent call inferred from this helper
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end

	v8.InputBegan:Connect(function(input)
		if isPress(input) then -- inferred equivalent call
			v12 = true
			follow(input) -- inferred equivalent call
		end
	end)
	local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
		if
			v12
			and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
		then
			follow(input) -- inferred equivalent call
		end
	end)
	local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
		if
			v12
			and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
		then
			v12 = false

			if onRelease then
				onRelease(v5)
			end
		end
	end)

	v8.NextSelectionLeft = v8
	v8.NextSelectionRight = v8
	local disconnect = InputMode.onPress(function(p, flag: boolean)
		if not flag or GuiService.SelectedObject ~= v8 then
			return
		end

		local v13 = p == Enum.KeyCode.DPadLeft and -0.05 or p == Enum.KeyCode.DPadRight and 0.05 or 0

		if v13 ~= 0 then
			v11.set(math.round((v5 + v13) * 20) / 20)

			if onChange then
				onChange(v5)
			end

			if onRelease then
				onRelease(v5)
			end
		end
	end)

	if connections then
		table.insert(connections, inputChangedConnection)
		table.insert(connections, inputEndedConnection)
		table.insert(connections, { Disconnect = disconnect })
	end

	return v11
end

function Kit:counter()
	local icon2 = take(self, "Icon") -- inferred equivalent call
	local textColor = take(self, "Color") or color.text -- inferred equivalent call
	local textSize = take(self, "TextSize") or 26 -- inferred equivalent call

	local v5 = take(self, "IconSize") or math.floor(textSize * 1.4) -- inferred equivalent call
	self.Radius = Style.radius.medium
	local panel = Kit.panel(self)
	local icon = Kit.icon(icon2, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.fromOffset(v5, v5),
		Parent = panel
	})

	return {
		root = panel,
		label = Kit.label({
			AutoLocalize = false,
			Position = UDim2.fromOffset(v5 + 12, 0),
			Size = UDim2.new(1, -(v5 + 22), 1, 0),
			FontFace = Style.font.display,
			TextSize = textSize,
			TextColor3 = textColor,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "0",
			Parent = panel
		}),
		icon = icon
	}
end

function Kit:currency()
	local icon2 = take(self, "Icon") -- inferred equivalent call
	local textColor = take(self, "Color") or color.text -- inferred equivalent call
	local textSize = take(self, "TextSize") or 42 -- inferred equivalent call

	local v5 = take(self, "IconSize") or math.floor(textSize * 1.35) -- inferred equivalent call
	local onClick = take(self, "OnPlus") -- inferred equivalent call
	self.BackgroundTransparency = 1
	self.Size = self.Size or UDim2.fromOffset(v5 + 260, v5)
	local v6 = Create("Frame", self)
	local icon = Kit.icon(icon2, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(v5, v5),
		Parent = v6
	})

	local label = Kit.label({
		AutoLocalize = false,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, v5 + 8, 0.5, 0),
		Size = UDim2.new(1, -(v5 + 8), 1, 0),
		FontFace = Style.font.display,
		TextSize = textSize,
		TextColor3 = textColor,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0",
		Outline = 3,
		Parent = v6
	})
	local plus

	if onClick then
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = v6
		})

		icon.LayoutOrder = 1
		label.LayoutOrder = 2
		label.Size = UDim2.fromScale(0, 1)
		label.AutomaticSize = Enum.AutomaticSize.X
		local v7 = math.floor(v5 * 0.72)
		plus = Kit.button({
			Name = "Plus",
			Size = UDim2.fromOffset(v7, v7),
			Kind = "primary",
			Text = "+",
			TextSize = math.floor(v7 * 0.8),
			LayoutOrder = 3,
			OnClick = onClick,
			Parent = v6
		})

		plus.label.FontFace = Style.font.display
	end

	return { root = v6, label = label, icon = icon, plus = plus }
end

function Kit:inlineRow()
	local size2 = take(self, "TextSize") or 18 -- inferred equivalent call

	local v5 = take(self, "MinSize") or math.floor(size2 * 0.6) -- inferred equivalent call
	local v6 = take(self, "IconScale") or 1.3 -- inferred equivalent call
	local v7 = take(self, "Align") or "center" -- inferred equivalent call

	local v8 = take(self, "Color") or color.text -- inferred equivalent call
	local v9 = take(self, "FontFace") or Style.font.heavy -- inferred equivalent call
	local zIndex = self.ZIndex or 1
	self.BackgroundTransparency = 1
	local v10 = Create("Frame", self)
	local v11 = v7 == "left" and 0 or v7 == "right" and 1 or 0.5
	local v12 = {
		AnchorPoint = Vector2.new(v11, 0.5),
		Position = UDim2.fromScale(v11, 0.5),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = v10
	}

	local v13 = {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = 0,
		VerticalAlignment = 0,
		Padding = 0,
		SortOrder = 0
	}
	local horizontalAlignment

	if v7 == "left" then
		horizontalAlignment = Enum.HorizontalAlignment.Left
	elseif v7 == "right" then
		horizontalAlignment = Enum.HorizontalAlignment.Right
	else
		horizontalAlignment = Enum.HorizontalAlignment.Center
	end

	v13.HorizontalAlignment = horizontalAlignment

	v13.VerticalAlignment = Enum.VerticalAlignment.Center
	v13.Padding = UDim.new(0, 2)
	v13.SortOrder = Enum.SortOrder.LayoutOrder
	local parent = Create("Frame", v12, { Create("UIListLayout", v13) })

	local v14 = { root = v10, size = size2 }
	local v15 = {}
	local v16 = {}
	local function build()
		for _, v17 in v15 do
			v17:Destroy()
		end

		table.clear(v15)
		local size = v14.size

		for k, v17 in v16 do
			local parent2

			if type(v17) == "table" and v17.icon then
				local v18 = math.floor(size * v6 + 0.5)
				parent2 = Kit.icon(v17.icon, {
					Size = UDim2.fromOffset(v18, v18),
					LayoutOrder = k,
					ZIndex = zIndex,
					Parent = parent
				})

				if v17.tint then
					parent2.ImageColor3 = v17.tint
				end

				Kit.snapIcon(parent2)
			else
				local v18

				if type(v17) == "table" then
					v18 = v17.text
				else
					v18 = v17
				end

				local v19

				if type(v17) == "table" then
					v19 = v17.display == true
				else
					v19 = false
				end

				local label = Kit.label
				local v20 = {
					Size = UDim2.fromScale(0, 1),
					AutomaticSize = Enum.AutomaticSize.X,
					FontFace = 0,
					Text = 0,
					RichText = true,
					TextSize = 0,
					TextColor3 = 0,
					Outline = 0,
					LayoutOrder = 0,
					ZIndex = 0,
					Parent = 0
				}
				local fontFace = if v19 then Style.font.display else v9
				v20.FontFace = fontFace
				v20.Text = v18 or ""
				local textSize

				if v19 then
					textSize = size + 2
				else
					textSize = size
				end

				v20.TextSize = textSize
				local textColor

				if type(v17) == "table" and v17.color then
					textColor = v17.color
				else
					textColor = v8
				end

				v20.TextColor3 = textColor
				v20.Outline = v19 and 2.5 or 2
				v20.LayoutOrder = k
				v20.ZIndex = zIndex
				v20.Parent = parent
				parent2 = label(v20)

				Create("UIPadding", {
					PaddingLeft = UDim.new(0, 2),
					PaddingRight = UDim.new(0, 2),
					Parent = parent2
				})
			end

			table.insert(v15, parent2)
		end
	end

	local function refit() -- 1 equivalent call inferred from this helper
		local x = v10.AbsoluteSize.X

		if x > 0 then
			local x2 = parent.AbsoluteSize.X

			if x + 0.5 < x2 and v5 < v14.size then
				v14.size -= 1
				build()
			end
		end
	end
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	v10:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	function v14.set(options)
		v16 = options or {}
		v14.size = size2
		build()
		refit() -- inferred equivalent call
	end
	return v14
end

return Kit