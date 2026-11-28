local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Purchases = require(script.Parent.Parent.Purchases)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelText = require(script.Parent.PixelText)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(14, 12, 20)

local v = { 4, 7 }

local v2 = 2 * PixelUi.ART_SCALE

local StoreCards = {}
StoreCards.SUNBURST = "rbxassetid://85961691224062"
StoreCards.PATTERN = "rbxassetid://101860458343674"
StoreCards.MEDALS = "rbxassetid://70427690729002"
StoreCards.MEDAL_CELL = 340
StoreCards.MEDAL = { VIP = 0, DoubleMoney = 1, StarterPack = 2 }
StoreCards.PIXEL_BORDER = v2
local v3 = 32 * PixelUi.ART_SCALE

StoreCards.PIXEL_PATTERN = "rbxassetid://137095781180557"

local function eggCountText(p: string?, p2: number) -- 2 equivalent calls inferred from this helper
	local v4 = p and Pets.eggOf(p)
	local v5 = not v4 and "Egg" or v4.name

	if p2 == 1 then
		return `1 {v5}`
	end

	return `{p2} {v5}s`
end

local function passedText(data, p)
	local amount = data.amount

	if data.kind == "egg" then
		return eggCountText(data.key, amount) -- inferred equivalent call
	elseif data.kind == "crate" then
		local _, _, v4 = Season.premiumHighlights(p)
		local v5 = Crates.series[data.series or v4 or "Necro"]
		local v6 = not v5 and "Crate" or v5.name

		if amount == 1 then
			return `1 {v6}`
		end

		return `{amount} {v6}s`
	else
		if data.kind == "money" then
			return `{withCommas(amount)} Money`
		end

		if data.kind == "costume" then
			local v4 = data.ids

			if v4 then
				if amount == 1 then
					v4 = Costumes.itemOf(data.ids[1])
				else
					v4 = false
				end
			end

			if v4 then
				return v4.name
			end

			if amount == 1 then
				return "1 outfit item"
			end

			return `{amount} outfit items`
		elseif data.kind == "boost" then
			if amount == 1 then
				return "1 Boost"
			end

			return `{amount} Boosts`
		else
			if data.kind ~= "revives" then
				return nil
			end

			if amount == 1 then
				return "1 Ticket"
			end

			return `{amount} Tickets`
		end
	end
end

function StoreCards.premiumPerks(p, flag: boolean?)
	local premiumHighlights, _, v4, v5, v6 = Season.premiumHighlights(p)
	local v7 = Crates.series[v4 or "Necro"]

	if flag then
		return nil, `{withCommas((premiumHighlights + v5) * Season.crateSwapMoney)} bonus Money`, v7.id
	end

	local v8

	if v5 > 0 then
		v8 = eggCountText(v6, v5) -- inferred equivalent call
	end

	return v8, `{premiumHighlights} {v7.name}s`, v7.id
end

function StoreCards.unlockNowText(p, p2: number, flag: boolean?, value: number?)
	if p2 < 2 or not Season.passedPremium then
		return nil
	end

	local passedPremium = Season.passedPremium(p, p2, flag)
	local v4 = {}

	for _, v5 in passedPremium do
		local v6 = passedText(v5, p)

		if v6 then
			table.insert(v4, v6)
		end
	end

	if #v4 == 0 then
		return nil
	end

	local v5 = value or 2
	return `Unlock now: {table.concat(v4, ", ", 1, (math.min(#v4, v5)))}{v5 < #v4 and " and more" or ""}`
end

function StoreCards.pixelPattern(items)
	if StoreCards.PIXEL_PATTERN == "" or not PixelUi.on() then
		return nil
	end

	local result = Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = StoreCards.PIXEL_PATTERN,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(v3, v3),
		ResampleMode = Enum.ResamplerMode.Pixelated
	})
	local parent = nil

	for k, item in items do
		if k == "Parent" then
			parent = item
		else
			result[k] = item
		end
	end

	result.Parent = parent
	return result
end

StoreCards.THEMES = {
	gold = {
		top = Color3.fromRGB(255, 214, 66),
		bottom = Color3.fromRGB(238, 136, 26),
		edge = Color3.fromRGB(255, 244, 160),
		rays = Color3.fromRGB(255, 252, 214)
	},
	orange = {
		top = Color3.fromRGB(255, 160, 66),
		bottom = Color3.fromRGB(222, 70, 40),
		edge = Color3.fromRGB(255, 214, 140),
		rays = Color3.fromRGB(255, 236, 196)
	},
	green = {
		top = Color3.fromRGB(122, 226, 86),
		bottom = Color3.fromRGB(32, 148, 64),
		edge = Color3.fromRGB(206, 255, 160),
		rays = Color3.fromRGB(232, 255, 214)
	},
	emerald = {
		top = Color3.fromRGB(84, 214, 156),
		bottom = Color3.fromRGB(16, 124, 98),
		edge = Color3.fromRGB(170, 255, 214),
		rays = Color3.fromRGB(220, 255, 238)
	},
	cyan = {
		top = Color3.fromRGB(90, 212, 255),
		bottom = Color3.fromRGB(26, 110, 222),
		edge = Color3.fromRGB(184, 238, 255),
		rays = Color3.fromRGB(224, 246, 255)
	},
	red = {
		top = Color3.fromRGB(255, 112, 112),
		bottom = Color3.fromRGB(190, 38, 62),
		edge = Color3.fromRGB(255, 196, 196),
		rays = Color3.fromRGB(255, 228, 228)
	},
	purple = {
		top = Color3.fromRGB(184, 116, 255),
		bottom = Color3.fromRGB(92, 42, 196),
		edge = Color3.fromRGB(226, 196, 255),
		rays = Color3.fromRGB(238, 224, 255)
	},
	ice = {
		top = Color3.fromRGB(204, 240, 255),
		bottom = Color3.fromRGB(88, 150, 218),
		edge = Color3.fromRGB(240, 252, 255),
		rays = Color3.fromRGB(246, 252, 255)
	},
	slate = {
		top = Color3.fromRGB(104, 124, 168),
		bottom = Color3.fromRGB(46, 56, 88),
		edge = Color3.fromRGB(184, 204, 244),
		rays = Color3.fromRGB(226, 236, 255)
	}
}

function StoreCards.pixelColor(p)
	return p.top:Lerp(p.bottom, 0.4)
end

function StoreCards.pixelTab(parent, p)
	local pixelColor = StoreCards.pixelColor(p)
	local lerped = pixelColor:Lerp(color.panel, 0.55)
	local image = PixelUi.image("ui_card_tint", {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Parent = parent
	})

	local image2 = PixelUi.image("ui_card_edge", {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Visible = false,
		Parent = parent
	})
	return function(visible: boolean, flag: boolean)
		local imageColor = if visible then pixelColor else lerped

		if flag then
			imageColor = imageColor:Lerp(color2, 0.18)
		end

		image.ImageColor3 = imageColor
		image2.Visible = visible
	end
end

function StoreCards.fitTabText(instance, p, instance2, textSize: number)
	local function room() -- 1 equivalent call inferred from this helper
		local x = instance.AbsoluteSize.X
		local offset = instance.Size.X.Offset

		if x <= 0 or offset <= 0 then
			return 0
		end

		return x - (not p.Visible and 0 or p.AbsoluteSize.X) - 36 * x / offset
	end

	if PixelText.isPixel(instance2) then
		PixelText.fit(instance2, textSize, 14, room, instance)
		return
	end

	local function fit()
		local v4 = room() -- inferred equivalent call

		if v4 <= 0 then
			return
		end

		instance2.AutomaticSize = Enum.AutomaticSize.X
		instance2.TextSize = textSize

		while instance2.TextSize > 14 and v4 < instance2.TextBounds.X do
			instance2.TextSize -= 1
		end

		local v5 = instance.AbsoluteSize.X / math.max(instance.Size.X.Offset, 1)

		if v5 > 0 then
			instance2.AutomaticSize = Enum.AutomaticSize.None
			local uiStroke = instance2:FindFirstChildOfClass("UIStroke")
			local v6 = not uiStroke and 0 or uiStroke.Thickness * 2
			instance2.Size = UDim2.new(
				0,
				math.ceil((instance2.TextBounds.X + v6 + 4) / v5) + v6 + 4,
				instance2.Size.Y.Scale,
				instance2.Size.Y.Offset
			)
		end
	end
	instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	instance2:GetPropertyChangedSignal("Text"):Connect(fit)
	task.defer(fit)
end

function StoreCards:text(textSize: number, p: number?)
	self.FontFace = self.FontFace or font.heavy
	self.TextSize = textSize
	self.TextColor3 = self.TextColor3 or color2
	self.Outline = p or math.max(2, textSize / 12)

	if self.Fit == nil and (self.AutomaticSize == nil or self.AutomaticSize == Enum.AutomaticSize.None) then
		self.Fit = true
	end

	local label = Kit.label(self)
	local uiStroke = label:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Color = color3
		uiStroke.Transparency = 0
	end

	return label
end

function StoreCards:buyButton(onClick)
	local textSize = self.TextSize or 28
	self.Kind = self.Kind or "buy"
	self.Text = ""
	self.OnClick = onClick
	self.TextSize = textSize
	self.IconSize = self.IconSize or 30
	local button = Kit.button(self)
	button.label.FontFace = font.display

	local uiStroke = button.face:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Color = color3
		uiStroke.Thickness = 3
		uiStroke.Transparency = 0
	end

	local uiStroke2 = button.label:FindFirstChildOfClass("UIStroke")

	if uiStroke2 then
		uiStroke2.Color = color3
		uiStroke2.Thickness = math.max(2, textSize / 11)
	end

	Purchases.paintRobux(button.icon)
	button.icon.Visible = true
	return button
end

function StoreCards.card(instance)
	local theme = StoreCards.THEMES[instance.Theme] or StoreCards.THEMES.gold
	local size = instance.Size
	local pixel = PixelUi.on()
	local border = not pixel and 4 or v2
	local v4 = {
		Name = instance.Name,
		LayoutOrder = instance.LayoutOrder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = 0,
		Size = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = 0
	}
	local position

	if instance.Position then
		position = instance.Position + UDim2.fromOffset(size.X / 2, size.Y / 2)
	end

	v4.Position = position
	v4.Size = UDim2.fromOffset(size.X, size.Y)
	v4.BackgroundColor3 = color3
	v4.BackgroundTransparency = pixel and 1 or 0

	v4.Parent = instance.Parent
	local v5 = Create("TextButton", v4)

	local create = Create("UIScale", { Parent = v5 })
	local v6 = nil
	local shine = nil
	local v7 = nil
	local v8 = nil
	local v9

	if pixel then
		v7 = PixelUi.image("ui_card_tint", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = StoreCards.pixelColor(theme),
			ZIndex = 0,
			Parent = v5
		})

		v8 = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color2,
			Visible = false,
			ZIndex = 0,
			Parent = v5
		})

		v9 = Create("Frame", {
			Name = "Inner",
			Position = UDim2.fromOffset(border, border),
			Size = UDim2.new(1, -border * 2, 1, -border * 2),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = v5
		})

		StoreCards.pixelPattern({ ImageColor3 = color2, ImageTransparency = 0.88, Parent = v9 })
	else
		v9 = Create("Frame", {
			Name = "Inner",
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = v5
		}, { Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(theme.top, theme.bottom)
			}) })

		v6 = Create("UIStroke", {
			Color = theme.edge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v9
		})

		Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = StoreCards.PATTERN,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(64, 64),
			ImageColor3 = color2,
			ImageTransparency = 0.88,
			Parent = v9
		})

		shine = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(-0.3, 0.5),
			Size = UDim2.new(0, 90, 1, 0),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v9
		}, { Create("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.62),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) })
	end

	local v10 = {
		root = v5,
		inner = v9,
		theme = theme,
		arts = {},
		shine = shine,
		shineAt = math.random() * v[2],
		shineStart = nil,
		hover = false,
		pixel = pixel,
		border = border,
		innerSize = Vector2.new(size.X - border * 2, size.Y - border * 2),
		tagSize = instance.TagSize or 16
	}

	function v10.setTheme(p: string)
		local theme2 = StoreCards.THEMES[p]

		if not theme2 or theme2 == theme then
			return
		end

		theme = theme2
		v10.theme = theme2

		if pixel then
			local v11 = v7
			local imageColor

			if v10.hover then
				imageColor = StoreCards.pixelColor(theme):Lerp(color2, 0.18)
			else
				imageColor = StoreCards.pixelColor(theme)
			end

			v11.ImageColor3 = imageColor
		else
			local uiGradient = v9:FindFirstChildOfClass("UIGradient")
			uiGradient.Color = ColorSequence.new(theme.top, theme.bottom)
			local v11 = v6
			local color4 = if v10.hover then color2 else theme.edge
			v11.Color = color4
		end

		for _, art in v10.arts do
			art.rays.ImageColor3 = theme.rays
		end
	end
	local function setHover(flag: boolean)
		v10.hover = flag

		if pixel then
			v8.Visible = flag
			local v11 = v7
			local imageColor

			if flag then
				imageColor = StoreCards.pixelColor(theme):Lerp(color2, 0.18)
			else
				imageColor = StoreCards.pixelColor(theme)
			end

			v11.ImageColor3 = imageColor
		else
			local v11 = v6
			local color4 = if flag then color2 else theme.edge
			v11.Color = color4
			v6.Thickness = flag and 3 or 2
		end

		Kit.tween(create, 0.12, {
			Scale = flag and 1.03 or 1
		})
	end
	v5.MouseEnter:Connect(function()
		setHover(true)
	end)
	v5.MouseLeave:Connect(function()
		setHover(false)
	end)
	v5.SelectionGained:Connect(function()
		setHover(true)
	end)
	v5.SelectionLost:Connect(function()
		setHover(false)
	end)

	if instance.OnPress then
		v5.Activated:Connect(function()
			instance.OnPress()
		end)
	end

	return v10
end

function StoreCards.art(data, data2)
	local center = data2.Center
	local size = data2.Size
	local rays = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(center.X, center.Y),
		Size = UDim2.fromOffset(size * 1.9, size * 1.9),
		BackgroundTransparency = 1,
		Image = StoreCards.SUNBURST,
		ImageColor3 = data.theme.rays,
		ImageTransparency = 0.45,
		ZIndex = 2,
		Parent = data.inner
	})
	local frames, fps

	if data.pixel and PixelUi.art(rays, "store_sunburst") then
		frames, fps = PixelUi.frames("store_sunburst")
	end

	local image

	if data2.Medal then
		local MEDAL_CELL = StoreCards.MEDAL_CELL
		image = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(center.X, center.Y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = StoreCards.MEDALS,
			ImageRectOffset = Vector2.new(StoreCards.MEDAL[data2.Medal] * MEDAL_CELL, 0),
			ImageRectSize = Vector2.new(MEDAL_CELL, MEDAL_CELL),
			ZIndex = 3,
			Parent = data.inner
		})

		if data.pixel then
			PixelUi.art(image, `store_medal_{data2.Medal}`)
		end
	else
		image = Kit.icon(data2.Icon, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(center.X, center.Y),
			Size = UDim2.fromOffset(size, size),
			ZIndex = 3,
			Parent = data.inner
		})
	end

	table.insert(data.arts, {
		rays = rays,
		image = image,
		center = center,
		size = size,
		phase = math.random() * 6,
		frames = frames,
		fps = fps
	})

	return image
end

function StoreCards.tag(data, text: string, p: string, color4: Color3?, color5: Color3?)
	local v4 = p == "right"
	local parent

	if data.pixel then
		local image = PixelUi.image
		local v5 = {
			AnchorPoint = Vector2.new(v4 and 1 or 0, 0.5),
			Position = 0,
			Size = 0,
			AutomaticSize = 0,
			ImageColor3 = 0,
			ZIndex = 8,
			Parent = 0
		}
		local position

		if v4 then
			position = UDim2.new(1, -12, 0, data.border / 2)
		else
			position = UDim2.fromOffset(12, data.border / 2)
		end

		v5.Position = position
		v5.Size = UDim2.fromOffset(0, data.tagSize + 12)
		v5.AutomaticSize = Enum.AutomaticSize.X
		v5.ImageColor3 = color4 or color.accent

		v5.Parent = data.root
		parent = image("ui_ribbon", v5)

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
			Parent = parent
		})
	else
		local v5 = {
			AnchorPoint = Vector2.new(v4 and 1 or 0, 0.5),
			Position = 0,
			Size = 0,
			AutomaticSize = 0,
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = 0
		}
		local position

		if v4 then
			position = UDim2.new(1, -12, 0, 2)
		else
			position = UDim2.fromOffset(12, 2)
		end

		v5.Position = position
		v5.Size = UDim2.fromOffset(0, 28)
		v5.AutomaticSize = Enum.AutomaticSize.X
		v5.BackgroundColor3 = color4 or color.accent

		v5.Parent = data.root
		parent = Create("Frame", v5, {
			Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
		})
	end

	local label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = text,
		TextSize = data.tagSize,
		TextColor3 = color5 or color.textDark,
		Outline = color5 and 2 or nil,
		ZIndex = 9,
		Parent = parent
	})

	local uiStroke = label:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Color = color3
		uiStroke.Transparency = 0
	end

	return parent, label
end

function StoreCards.price(parent, position: UDim2, p: number)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(0, p + 8),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Purchases.paintRobux(Create("ImageLabel", {
		Size = UDim2.fromOffset(p * 0.92, p * 0.92),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = parent2
	}))

	return parent2, (StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = "",
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = parent2
	}, p, 3))
end

function StoreCards.priceText(p: string)
	return withCommas(Purchases.price(p))
end

StoreCards.HEADER_TOP = Color3.fromRGB(132, 100, 255)
StoreCards.HEADER_BOTTOM = Color3.fromRGB(78, 46, 200)
function StoreCards.styleWindow(p, vector2: Vector2)
	local window = p.window
	local root = window.root

	if PixelUi.on() then
		window.title.FontFace = font.display
		window.title.TextSize = 32
		Create("UIStroke", {
			Color = color3,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Parent = window.title
		})

		local money = p.money

		if money then
			money.label.TextSize = 27
			Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Parent = money.label
			})
		end
	else
		local v4 = Kit.WINDOW_HEADER / vector2.Y
		local uiGradient = root:FindFirstChildOfClass("UIGradient")

		if uiGradient then
			uiGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, StoreCards.HEADER_TOP:Lerp(color2, 0.2)),
				ColorSequenceKeypoint.new(v4 * 0.45, StoreCards.HEADER_TOP),
				ColorSequenceKeypoint.new(v4 - 0.001, StoreCards.HEADER_BOTTOM),
				ColorSequenceKeypoint.new(v4, color.panelTop),
				ColorSequenceKeypoint.new(1, color.panel)
			})
		end

		local uiStroke = root:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Color = color3
			uiStroke.Thickness = 4
			uiStroke.Transparency = 0
		end

		local parent = window.title.Parent

		for _, frame in parent:GetChildren() do
			if not (frame:IsA("Frame") and frame.Size.Y.Offset == 2) then
				continue
			end

			frame.BackgroundColor3 = color3
			frame.BackgroundTransparency = 0
			frame.Size = UDim2.new(1, 0, 0, 3)
		end

		Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = StoreCards.PATTERN,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(64, 64),
			ImageColor3 = color2,
			ImageTransparency = 0.9,
			Parent = parent
		})

		Create("Frame", {
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = StoreCards.HEADER_TOP:Lerp(color2, 0.6),
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = parent
		})

		Create("Frame", {
			Position = UDim2.fromOffset(0, Kit.WINDOW_HEADER),
			Size = UDim2.new(1, 0, 0, 12),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = root
		}, { Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.55, 1) }) })

		window.title.FontFace = font.display
		window.title.TextSize = 32
		Create("UIStroke", {
			Color = color3,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Parent = window.title
		})

		local money = p.money

		if money then
			money.root.BackgroundTransparency = 0
			local uiGradient2 = money.root:FindFirstChildOfClass("UIGradient")

			if uiGradient2 then
				uiGradient2.Color = ColorSequence.new(Color3.fromRGB(44, 32, 84), Color3.fromRGB(20, 14, 42))
			end

			local uiStroke2 = money.root:FindFirstChildOfClass("UIStroke")

			if uiStroke2 then
				uiStroke2.Color = color3
				uiStroke2.Thickness = 3
				uiStroke2.Transparency = 0
			end

			money.label.TextSize = 27
			Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Parent = money.label
			})
		end

		local closeButton = window.closeButton

		local uiStroke2 = closeButton and closeButton.face:FindFirstChildOfClass("UIStroke")

		if uiStroke2 then
			uiStroke2.Color = color3
			uiStroke2.Thickness = 3
			uiStroke2.Transparency = 0
		end
	end
end

function StoreCards.update(items, shineStart: number)
	for _, item in items do
		for _, art in item.arts do
			if art.frames then
				local frame = math.floor(shineStart * art.fps + art.phase * 4) % art.frames + 1

				if frame ~= art.frame then
					art.frame = frame
					PixelUi.paint(art.rays, "store_sunburst", frame)
				end
			else
				art.rays.Rotation = (shineStart * 14 + art.phase * 30) % 360
			end

			local v4 = math.sin(shineStart * 1.7 + art.phase) * 4
			local grow = item.hover and 1.06 or 1
			art.image.Position = UDim2.fromOffset(art.center.X, art.center.Y - v4)

			if art.grow == grow then
				continue
			end

			art.grow = grow
			art.image.Size = UDim2.fromOffset(art.size * grow, art.size * grow)
		end

		local shine = item.shine

		if not shine then
			continue
		end

		if item.shineStart then
			local v4 = (shineStart - item.shineStart) / 0.75

			if v4 >= 1 then
				item.shineStart = nil
				item.shineAt = shineStart + v[1] + math.random() * (v[2] - v[1])
				shine.Position = UDim2.fromScale(-0.3, 0.5)
			else
				shine.Position = UDim2.fromScale(-0.3 + 1.6 * v4, 0.5)
			end
		elseif item.shineAt <= shineStart then
			item.shineStart = shineStart
		end
	end
end

return StoreCards