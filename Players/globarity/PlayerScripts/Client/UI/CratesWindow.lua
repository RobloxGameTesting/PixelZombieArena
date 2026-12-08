local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Net = require(ReplicatedStorage.Shared.Net)
local Fx = require(script.Parent.Parent.Fx)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local CrateOpening = require(script.Parent.CrateOpening)
local CratePanel = require(script.Parent.CratePanel)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PetArt = require(script.Parent.PetArt)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local vector2 = Vector2.new(900, 560)

local vector2_2 = Vector2.new(196, 250)

local vector2_3 = Vector2.new(540, 440)

local vector2_4 = Vector2.new(76, 86)

local vector2_5 = Vector2.new(152, 60)

local color3 = Color3.fromRGB(216, 180, 104)

local v = {
	WINDOW = Vector2.new(1200, 440),
	TEXT = 30,
	GRID_TOP = 70,
	CELL = Vector2.new(260, 300),
	PROMPT = Vector2.new(1100, 380),
	PROMPT_CRATE = 200,
	LEFT_W = 380,
	RIGHT_X = 400,
	RIGHT_W = 680,
	MINI_TILE = Vector2.new(120, 130),
	MINI_TOP = 116,
	MINI_GAP = 12,
	OPEN_BUTTON = Vector2.new(220, 72),
	BUY_ROW = 78
}

local CratesWindow = {}
CratesWindow.__index = CratesWindow

function CratesWindow.owned(p)
	local total = 0
	local lootCrates = p.lootCrates

	if lootCrates then
		for _, v2 in lootCrates.owned do
			total += v2
		end
	end

	return total
end

function CratesWindow.canOpen(p)
	return p ~= nil and Crates.isOpen(p, workspace:GetServerTimeNow()) and Crates.ready(p)
end

local function openChoices(count: number)
	local choices = {
		{ count = 1, text = "Open 1" }
	}

	if count >= 10 then
		table.insert(choices, { count = 3, text = "Open 3" })
		table.insert(choices, { count = 10, text = "Open 10" })
	elseif count > 1 then
		if count > 3 then
			table.insert(choices, { count = 3, text = "Open 3" })
		end

		table.insert(choices, { count = count, text = `Open All {count}` })
	end

	return choices
end

function CratesWindow.new(p, lobbyView)
	local object = setmetatable({}, CratesWindow)
	object.profile = lobbyView.profile
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.waiting = false
	object.time = 0
	object.cards = {}
	local compact = Kit.compact()
	object.compact = compact
	local v2 = not compact and 66 or v.GRID_TOP
	local window = ShopParts.window

	local size = if compact then v.WINDOW else vector2
	object.shop = window(p, {
		Name = "Crates",
		Title = "My Crates",
		Icon = "crate",
		Size = size,
		Compact = compact,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body
	local label = Kit.label
	local position

	if compact then
		position = UDim2.fromOffset(16, 10)
	else
		position = UDim2.fromOffset(24, 14)
	end

	local size2

	if compact then
		size2 = UDim2.fromOffset(600, 48)
	else
		size2 = UDim2.fromOffset(400, 40)
	end

	object.hint = label({
		Position = position,
		Size = size2,
		FontFace = font.heavy,
		Text = "Choose a crate to open",
		TextSize = not compact and 19 or v.TEXT,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = body
	})

	local v3 = not compact and 70 or v.BUY_ROW
	local button = Kit.button
	local v4 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, compact and -10 or -12),
		Size = 0,
		Kind = "primary",
		Icon = "shopBasket",
		IconSize = 0,
		Text = "Buy Crates",
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local size3

	if compact then
		size3 = UDim2.fromOffset(340, 60)
	else
		size3 = UDim2.fromOffset(230, 50)
	end

	v4.Size = size3

	v4.IconSize = compact and 36 or 32

	v4.TextSize = not compact and 19 or v.TEXT
	function v4.OnClick()
		lobbyView:openMenu("Store", "Crates")
	end
	v4.Parent = body
	object.getMore = button(v4)

	local v5 = {
		Position = UDim2.fromOffset(14, v2),
		Size = UDim2.new(1, -28, 1, -(v2 + 12 + v3)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = color.textDim,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = body
	}
	local cellSize

	if compact then
		cellSize = UDim2.fromOffset(v.CELL.X, v.CELL.Y)
	else
		cellSize = UDim2.fromOffset(vector2_2.X, vector2_2.Y)
	end

	object.grid = Create("ScrollingFrame", v5, {
		Create("UIGridLayout", {
			CellSize = cellSize,
			CellPadding = UDim2.fromOffset(16, 16),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6)
		})
	})

	for _, item in Crates.list do
		object.cards[item.id] = object:createCard(item)
	end

	object:createEmpty(body)
	object:createPrompt()
	object.opening = CrateOpening.new(p, lobbyView.connections)

	table.insert(lobbyView.connections, Purchases.onPolicy(function()
		object:refresh()
	end))

	object:refresh()
	return object
end

function CratesWindow:createCard(series)
	local tint = series.tint
	local v2 = PixelUi.on()
	local v3 = nil
	local v4 = nil
	local v5

	if v2 then
		v5 = Create("TextButton", {
			LayoutOrder = -series.order,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Visible = false,
			Parent = self.grid
		})

		PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color2:Lerp(tint, 0.3),
			ZIndex = 0,
			Parent = v5
		})

		v4 = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = tint,
			ZIndex = 0,
			Parent = v5
		})
	else
		v5 = Create("TextButton", {
			LayoutOrder = -series.order,
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Visible = false,
			Parent = self.grid
		}, {
			Create("UICorner", { CornerRadius = Style.radius.medium }),
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(color.header:Lerp(tint, 0.2), color.panel:Lerp(tint, 0.42))
			})
		})

		v3 = Create("UIStroke", {
			Color = tint:Lerp(color.panelEdge, 0.25),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v5
		})
	end

	Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 96),
		Size = UDim2.fromOffset(235.2, 235.2),
		BackgroundTransparency = 1,
		Image = PixelUi.on() and "" or Fx.GLOW,
		ImageColor3 = tint,
		ImageTransparency = 0.5,
		Parent = v5
	})

	local parent = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 96),
		Size = UDim2.fromOffset(168, 168),
		BackgroundTransparency = 1,
		Image = series.image,
		ZIndex = 2,
		Parent = v5
	})

	PixelUi.art(parent, Crates.artOf(series))
	local crateScale = Create("UIScale", { Parent = parent })
	Kit.label({
		Position = UDim2.fromOffset(6, 184),
		Size = UDim2.new(1, -12, 0, self.compact and 38 or 30),
		FontFace = font.display,
		Text = series.name,
		TextSize = not self.compact and 24 or v.TEXT,
		TextColor3 = tint:Lerp(color2, 0.6),
		Outline = 2,
		ZIndex = 3,
		Parent = v5
	})

	local label = Kit.label
	local v6 = {
		Position = UDim2.fromOffset(6, (self.compact and 58 or 46) + 168),
		Size = UDim2.new(1, -12, 0, self.compact and 38 or 22),
		FontFace = font.bold,
		Text = Kit.isTouch() and "Tap to open" or "Click to open",
		TextSize = 0,
		Fit = 12,
		TextColor3 = 0,
		ZIndex = 3,
		Parent = 0
	}
	local textSize

	if self.compact then
		textSize = v.TEXT
	else
		textSize = Kit.touchSize(15, 18)
	end

	v6.TextSize = textSize

	v6.TextColor3 = color.textDim

	v6.Parent = v5
	label(v6)
	local parent2

	if v2 then
		parent2 = PixelUi.image("ui_pill", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 10),
			Size = UDim2.fromOffset(0, self.compact and 44 or 34),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = tint:Lerp(color2, 0.3),
			ZIndex = 4,
			Parent = v5
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			Parent = parent2
		})
	else
		parent2 = Create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.fromOffset(0, 34),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color.panelEdge,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = v5
		}, {
			Create("UICorner", { CornerRadius = Style.radius.small }),
			Create("UIStroke", {
				Color = tint,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
		})
	end

	local card = {
		series = series,
		button = v5,
		crateScale = crateScale,
		count = Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			Text = "",
			TextSize = not self.compact and 24 or v.TEXT,
			TextColor3 = color.accent,
			Outline = 2,
			ZIndex = 5,
			Parent = parent2
		}),
		hover = false
	}
	local function setHover(hover: boolean)
		card.hover = hover

		if v4 then
			local v7 = v4
			local imageColor

			if hover then
				imageColor = tint:Lerp(color2, 0.5)
			else
				imageColor = tint
			end

			v7.ImageColor3 = imageColor
		else
			local v7 = v3
			local color4

			if hover then
				color4 = tint:Lerp(color2, 0.3)
			else
				color4 = tint:Lerp(color.panelEdge, 0.25)
			end

			v7.Color = color4
			v3.Thickness = hover and 3 or 2
		end
	end
	v5.MouseEnter:Connect(function()
		card.hover = true

		if v4 then
			v4.ImageColor3 = tint:Lerp(color2, 0.5)
			return
		end

		v3.Color = tint:Lerp(color2, 0.3)
		v3.Thickness = 3
	end)
	v5.MouseLeave:Connect(function()
		card.hover = false

		if v4 then
			v4.ImageColor3 = tint
			return
		end

		v3.Color = tint:Lerp(color.panelEdge, 0.25)
		v3.Thickness = 2
	end)
	v5.SelectionGained:Connect(function()
		card.hover = true

		if v4 then
			v4.ImageColor3 = tint:Lerp(color2, 0.5)
			return
		end

		v3.Color = tint:Lerp(color2, 0.3)
		v3.Thickness = 3
	end)
	v5.SelectionLost:Connect(function()
		card.hover = false

		if v4 then
			v4.ImageColor3 = tint
			return
		end

		v3.Color = tint:Lerp(color.panelEdge, 0.25)
		v3.Thickness = 2
	end)
	v5.Activated:Connect(function()
		Sounds.play("UIClick")
		self:showPrompt(series.id, 0)
	end)
	return card
end

function CratesWindow:createEmpty(parent)
	local v2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, (not self.compact and 66 or v.GRID_TOP) / 2),
		Size = UDim2.fromOffset(self.compact and 1000 or 520, 320),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	})

	Kit.icon("crate", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(140, 140),
		ImageTransparency = 0.35,
		Parent = v2
	})

	Kit.label({
		Position = UDim2.fromOffset(0, 150),
		Size = UDim2.new(1, 0, 0, 40),
		FontFace = font.display,
		Text = "No crates yet",
		TextSize = 32,
		Outline = 2.5,
		Parent = v2
	})

	self.emptyNote = Kit.label({
		Position = UDim2.fromOffset(0, 192),
		Size = UDim2.new(1, 0, 0, self.compact and 40 or 26),
		FontFace = font.bold,
		Text = "",
		TextSize = not self.compact and 18 or v.TEXT,
		TextColor3 = color.textDim,
		Parent = v2
	})

	local button = Kit.button
	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 236),
		Size = 0,
		Kind = "primary",
		Icon = "shopBasket",
		IconSize = 34,
		Text = "Go to Shop",
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local size

	if self.compact then
		size = UDim2.fromOffset(280, 64)
	else
		size = UDim2.fromOffset(220, 58)
	end

	v3.Size = size

	v3.TextSize = not self.compact and 22 or v.TEXT
	function v3.OnClick()
		self.lobbyView:openMenu("Store", "Crates")
	end
	v3.Parent = v2
	self.emptyShop = button(v3)

	self.empty = v2
end

function CratesWindow:createPrompt()
	local compact = self.compact
	local root

	if compact then
		root = self.shop.root
	else
		root = self.shop.window.root
	end

	local v2 = PixelUi.on()
	local v3 = if compact then v.PROMPT else vector2_3
	local v4 = not compact and 172 or v.PROMPT_CRATE
	local v5 = Create("TextButton", {
		Name = "OpenPrompt",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		Visible = false,
		ZIndex = 20,
		Parent = root
	})

	if not v2 then
		Create("UICorner", { CornerRadius = Style.radius.large, Parent = v5 })
	end

	v5.Activated:Connect(function()
		self:hidePrompt()
	end)
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v3.X, v3.Y),
		BackgroundTransparency = 0,
		Edge = 3,
		Active = true,
		ZIndex = 21,
		Parent = v5
	})

	local scale = Create("UIScale", { Parent = panel })

	if compact then
		Kit.fit(scale, root, v3, 8, 1.2, self.lobbyView.connections)
	end

	local prompt = { cover = v5, panel = panel, scale = scale }
	local crateBase

	if compact then
		crateBase = UDim2.fromOffset(v.LEFT_W / 2, 70 + v4 / 2)
	else
		crateBase = UDim2.new(0.5, 0, 0, 144)
	end

	prompt.crateBase = crateBase

	prompt.stroke = panel:FindFirstChildOfClass("UIStroke")

	if v2 then
		prompt.ring = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			Parent = panel
		})
	end

	prompt.title = Kit.label({
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.new(1, 0, 0, compact and 48 or 40),
		FontFace = font.display,
		Text = "",
		TextSize = compact and 40 or 32,
		Outline = 2.5,
		ZIndex = 22,
		Parent = panel
	})

	local button = Kit.button
	local v6 = {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = 0,
		Kind = "danger",
		Text = "X",
		TextSize = 0,
		ZIndex = 23,
		OnClick = 0,
		Parent = 0
	}
	local size

	if compact then
		size = UDim2.fromOffset(56, 56)
	else
		size = UDim2.fromOffset(40, 40)
	end

	v6.Size = size

	v6.TextSize = compact and 40 or 28

	function v6.OnClick()
		self:hidePrompt()
	end
	v6.Parent = panel
	local button_2 = button(v6)

	button_2.face.SelectionOrder = 100
	prompt.glow = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = prompt.crateBase,
		Size = UDim2.fromOffset(v4 * 1.6, v4 * 1.6),
		BackgroundTransparency = 1,
		Image = PixelUi.on() and "" or Fx.GLOW,
		ImageTransparency = 0.45,
		ZIndex = 22,
		Parent = panel
	})

	prompt.crate = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = prompt.crateBase,
		Size = UDim2.fromOffset(v4, v4),
		BackgroundTransparency = 1,
		ZIndex = 23,
		Parent = panel
	})

	if v2 then
		local v7 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = 0,
			Size = 0,
			AutomaticSize = 0,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 25,
			Parent = 0
		}
		local position

		if compact then
			position = UDim2.fromOffset(v.LEFT_W / 2 - 80, 90)
		else
			position = UDim2.new(0.5, -110, 0, 82)
		end

		v7.Position = position
		v7.Size = UDim2.fromOffset(0, compact and 44 or 30)
		v7.AutomaticSize = Enum.AutomaticSize.X

		v7.Parent = panel
		prompt.ribbon = Create("Frame", v7, {
			Create("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) })
		})

		prompt.ribbonScale = Create("UIScale", { Parent = prompt.ribbon })
		PixelUi.image("ui_ribbon", {
			Size = UDim2.new(1, 32, 1, 0),
			Position = UDim2.fromOffset(-16, 0),
			ImageColor3 = color.guide,
			ZIndex = 0,
			Parent = prompt.ribbon
		})
	else
		prompt.ribbon = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, -110, 0, 82),
			Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color.guide,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 25,
			Parent = panel
		}, {
			Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
		})

		prompt.ribbonScale = Create("UIScale", { Parent = prompt.ribbon })
	end

	prompt.ribbonLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "",
		TextSize = not compact and 17 or v.TEXT,
		TextColor3 = color.textDark,
		ZIndex = 26,
		Parent = prompt.ribbon
	})

	local label = Kit.label
	local position

	if compact then
		position = UDim2.fromOffset(0, 300)
	else
		position = UDim2.fromOffset(0, 236)
	end

	local size2

	if compact then
		size2 = UDim2.fromOffset(v.LEFT_W, 44)
	else
		size2 = UDim2.new(1, 0, 0, 28)
	end

	prompt.owned = label({
		Position = position,
		Size = size2,
		FontFace = font.heavy,
		RichText = true,
		Text = "",
		TextSize = not compact and 21 or v.TEXT,
		Outline = 2,
		ZIndex = 22,
		Parent = panel
	})

	local label2 = Kit.label
	local v7 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = 0,
		Size = 0,
		TextWrapped = true,
		FontFace = 0,
		RichText = true,
		Text = "",
		TextSize = 0,
		TextColor3 = 0,
		ZIndex = 22,
		Parent = 0
	}
	local position2

	if compact then
		position2 = UDim2.new(0, v.RIGHT_X + v.RIGHT_W / 2, 1, -16)
	else
		position2 = UDim2.new(0.5, 0, 1, -16)
	end

	v7.Position = position2
	local size3

	if compact then
		size3 = UDim2.fromOffset(v.RIGHT_W, v.OPEN_BUTTON.Y)
	else
		size3 = UDim2.new(1, -20, 0, vector2_5.Y)
	end

	v7.Size = size3

	v7.FontFace = font.bold

	v7.TextSize = not compact and 15 or v.TEXT
	v7.TextColor3 = color.textDim

	v7.Parent = panel
	prompt.note = label2(v7)

	prompt.tiles = {}
	local v8 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = 0,
		Size = 0,
		AutomaticSize = 0,
		BackgroundTransparency = 1,
		ZIndex = 22,
		Parent = 0
	}
	local position3

	if compact then
		position3 = UDim2.fromOffset(v.RIGHT_X + v.RIGHT_W / 2, v.MINI_TOP)
	else
		position3 = UDim2.new(0.5, 0, 0, 266)
	end

	v8.Position = position3

	local v9 = if compact then v.MINI_TILE.Y else vector2_4.Y
	v8.Size = UDim2.fromOffset(0, v9)
	v8.AutomaticSize = Enum.AutomaticSize.X

	v8.Parent = panel
	prompt.tileRow = Create("Frame", v8, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, not compact and 8 or v.MINI_GAP),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local v10 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = 0,
		Size = 0,
		AutomaticSize = 0,
		BackgroundTransparency = 1,
		ZIndex = 22,
		Parent = 0
	}
	local position4

	if compact then
		position4 = UDim2.new(0, v.RIGHT_X + v.RIGHT_W / 2, 1, -16)
	else
		position4 = UDim2.new(0.5, 0, 1, -16)
	end

	v10.Position = position4
	local v11 = if compact then v.OPEN_BUTTON.Y else vector2_5.Y
	v10.Size = UDim2.fromOffset(0, v11)
	v10.AutomaticSize = Enum.AutomaticSize.X

	v10.Parent = panel
	prompt.buttonRow = Create("Frame", v10, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	local label3 = Kit.label
	local v12 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = 0,
		Size = 0,
		FontFace = 0,
		Text = "",
		TextSize = 0,
		Fit = 0,
		Outline = 0,
		TextColor3 = 0,
		Visible = false,
		ZIndex = 22,
		Parent = 0
	}
	local position5

	if compact then
		position5 = UDim2.fromOffset(v.RIGHT_X + v.RIGHT_W / 2, v.MINI_TOP + v.MINI_TILE.Y + 6)
	else
		position5 = UDim2.new(0.5, 0, 0, 266 + vector2_4.Y + 6)
	end

	v12.Position = position5
	local size4

	if compact then
		size4 = UDim2.fromOffset(v.RIGHT_W, 34)
	else
		size4 = UDim2.new(1, -40, 0, 22)
	end

	v12.Size = size4
	v12.FontFace = font.medium

	v12.TextSize = compact and 26 or Kit.isTouch() and 24 or 18
	v12.Fit = compact and 18 or 12
	v12.Outline = Kit.isTouch() and 2 or nil
	v12.TextColor3 = color3

	v12.Parent = panel
	prompt.pityLine = label3(v12)

	prompt.buttons = {}
	prompt.tooltip = CratePanel.createTooltip(panel, 30, compact)
	self.prompt = prompt
	local disconnect = Gamepad.register(panel, {
		priority = 15,
		back = function()
			self:hidePrompt()
		end
	})

	table.insert(self.lobbyView.connections, { Disconnect = disconnect })
end

local function miniTile(tileRow, item, k: number, compact: boolean?)
	local v2 = if compact then v.MINI_TILE else vector2_4
	local color4 = Crates.rarityOf(item).color
	local v3 = PixelUi.on()
	local stroke = nil
	local edge = nil
	local v4

	if v3 then
		v4 = Create("TextButton", {
			LayoutOrder = k,
			Size = UDim2.fromOffset(v2.X, v2.Y),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 23,
			Parent = tileRow
		})

		PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color2:Lerp(color4, 0.3),
			ZIndex = 0,
			Parent = v4
		})

		edge = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color4,
			ZIndex = 0,
			Parent = v4
		})
	else
		v4 = Create("TextButton", {
			LayoutOrder = k,
			Size = UDim2.fromOffset(vector2_4.X, vector2_4.Y),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 23,
			Parent = tileRow
		}, {
			Create("UICorner", { CornerRadius = Style.radius.small }),
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(color.header:Lerp(color4, 0.18), color.panel:Lerp(color4, 0.42))
			})
		})

		stroke = Create("UIStroke", {
			Color = color4:Lerp(color.panelEdge, 0.15),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v4
		})
	end

	local icon = Kit.icon
	local icon2 = Crates.iconOf(item)
	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v3 and (compact and 10 or 7) or 4),
		Size = 0,
		ZIndex = 24,
		Parent = 0
	}
	local size

	if compact then
		size = UDim2.fromOffset(66, 66)
	else
		size = UDim2.fromOffset(v3 and 46 or 52, v3 and 46 or 52)
	end

	v5.Size = size

	v5.Parent = v4
	local icon3 = icon(icon2, v5)

	if item.kind == "pet" and not Kit.hasIcon(Crates.iconOf(item)) then
		PetArt.drawPet(icon3, item.id)
	end

	return {
		tile = v4,
		stroke = stroke,
		edge = edge,
		icon = icon3,
		chance = Kit.label({
			Position = UDim2.fromOffset(0, compact and 80 or v3 and 52 or 56),
			Size = UDim2.new(1, 0, 0, compact and 40 or 26),
			FontFace = font.display,
			Text = "",
			TextSize = not compact and 20 or v.TEXT,
			Outline = 2,
			ZIndex = 24,
			Parent = v4
		}),
		tint = color4
	}
end

function CratesWindow:showPrompt(p: string, p2: number)
	local series = Crates.series[p]
	local prompt = self.prompt
	prompt.series = series
	prompt.title.Text = string.upper(series.name)
	prompt.title.TextColor3 = series.tint:Lerp(color2, 0.55)

	if prompt.stroke then
		prompt.stroke.Color = series.tint
	end

	if prompt.ring then
		prompt.ring.ImageColor3 = series.tint
	end

	if not PixelUi.art(prompt.crate, Crates.artOf(series)) then
		prompt.crate.Image = series.image
		prompt.crate.ImageRectSize = Vector2.zero
		prompt.crate.ResampleMode = Enum.ResamplerMode.Default
	end

	prompt.glow.ImageColor3 = series.tint
	prompt.ribbon.Visible = p2 > 0
	prompt.ribbonLabel.Text = `+{p2} NEW!`

	for _, tile in prompt.tiles do
		tile.tile:Destroy()
	end

	table.clear(prompt.tiles)
	prompt.tooltip.hide()
	local v2 = #series.items

	for k, item in series.items do
		local v3 = miniTile(prompt.tileRow, item, k, self.compact)
		prompt.tiles[item.id] = v3

		local compact = self.compact
		local v4

		if compact then
			v4 = v.RIGHT_X + v.RIGHT_W / 2
		else
			v4 = vector2_3.X / 2
		end

		local v5

		if compact then
			v5 = v.MINI_TILE.X + v.MINI_GAP
		else
			v5 = vector2_4.X + 8
		end

		local v6 = v4 + (k - (v2 + 1) / 2) * v5
		local x

		if compact then
			x = v.PROMPT.X
		else
			x = vector2_3.X
		end

		local v7 = compact and 300 or 135
		CratePanel.bindTooltip(v3.tile, prompt.tooltip, item, function()
			return math.clamp(v6, v7, x - v7), (not compact and 266 or v.MINI_TOP) - 6, true
		end, function()
			return self.profile
		end)
	end

	prompt.cover.Visible = true
	Kit.popIn(prompt.scale)
	self:refreshPrompt()
end

function CratesWindow:hidePrompt()
	self.prompt.cover.Visible = false
	self.prompt.tooltip.hide()
end

function CratesWindow:refreshPrompt()
	local prompt = self.prompt
	local series = prompt.series

	if not (series and prompt.cover.Visible) then
		return
	end

	local profile = self.profile
	local lootCrates = profile.lootCrates or { owned = {} }
	local count = lootCrates.owned[series.id] or 0

	if count <= 0 then
		self:hidePrompt()
		return
	end

	local function owns(p)
		return Crates.owns(profile, p)
	end

	local pityText = CratePanel.pityText(series, profile)
	prompt.pityLine.Text = pityText or ""
	prompt.pityLine.Visible = pityText ~= nil

	if not self.compact then
		prompt.panel.Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y + (pityText and 30 or 0))
	end

	prompt.owned.Text = `You have <font color="#FFCA48">{count}</font> {count == 1 and "crate" or "crates"}`
	prompt.note.Text = ""

	for _, v2 in Crates.odds(series, owns, {}, lootCrates.opened and lootCrates.opened[series.id] or 0) do
		local tile = prompt.tiles[v2.item.id]
		local v3 = v2.chance == 0
		tile.chance.Text = CratePanel.percentText(v2.chance)
		tile.chance.TextColor3 = color2
		tile.icon.ImageTransparency = v3 and 0.6 or 0

		if tile.edge then
			tile.edge.ImageColor3 = tile.tint
		else
			tile.stroke.Color = tile.tint:Lerp(color.panelEdge, 0.15)
		end
	end

	for _, button in prompt.buttons do
		button.root:Destroy()
	end

	table.clear(prompt.buttons)

	if not CratesWindow.canOpen(series) then
		prompt.note.Text = `<font color="#FFCA48">{series.name}s can be opened soon. Your crates are safe!</font>`
		return
	end

	for k, v2 in openChoices(count) do
		local button = Kit.button
		local size

		if self.compact then
			size = UDim2.fromOffset(v.OPEN_BUTTON.X, v.OPEN_BUTTON.Y)
		else
			size = UDim2.fromOffset(vector2_5.X, vector2_5.Y)
		end

		local v3 = button({
			LayoutOrder = k,
			Size = size,
			Kind = "accent",
			Text = v2.text,
			TextSize = not self.compact and 24 or v.TEXT,
			ZIndex = 23,
			OnClick = function()
				self:openCrates(series.id, v2.count)
			end,
			Parent = prompt.buttonRow
		})

		v3.label.FontFace = font.display

		if k == 1 then
			v3.face.SelectionOrder = -1
		end

		table.insert(prompt.buttons, v3)
	end
end

function CratesWindow:refresh()
	local profile = self.profile
	local lootCrates = profile.lootCrates or { owned = {} }
	local visible = false

	for k, card in self.cards do
		local v2 = lootCrates.owned[k] or 0
		card.button.Visible = v2 > 0
		card.count.Text = `x{v2}`
		visible = visible or v2 > 0
	end

	local randomItemsRestricted = Purchases.randomItemsRestricted()
	self.empty.Visible = not visible
	self.emptyShop.root.Visible = not randomItemsRestricted
	self.emptyNote.Text = randomItemsRestricted and "Crates you earn by playing show up here."
		or "Get crates in the Shop, then open them here."

	self.getMore.root.Visible = visible and not randomItemsRestricted
	self.hint.Visible = visible
	self.shop.setMoney(profile.money)
	self:refreshPrompt()
end

function CratesWindow:openCrates(series: string, count: number)
	if self.waiting then
		return
	end

	local lootCrates = self.profile.lootCrates

	if not lootCrates or (lootCrates.owned[series] or 0) < count or not CratesWindow.canOpen(Crates.series[series]) then
		return
	end

	self.waiting = true
	self:hidePrompt()
	self.request:FireServer("CrateOpen", { series = series, count = count })
	self.opening:begin(Crates.series[series], count, {
		OnAgain = function(p: number)
			self:openCrates(series, p)
		end,
		OnClosed = function()
			self.waiting = false
			self:refresh()
		end
	})

	self.opening:setCanAgain(false)
end

function CratesWindow:onFailed(_)
	if self.waiting and self.opening:isOpen() then
		self.opening:close()
	end

	self.waiting = false
end

function CratesWindow:onResults(p)
	local series = self.opening.series

	if p and p.series and series and p.series ~= series.id then
		return
	end

	self.waiting = false

	if self.opening:isOpen() then
		self.opening:setResults(p.results)
		self:refreshAgain()
	end
end

function CratesWindow:refreshAgain()
	local series = self.opening.series
	local v2 = series and self.profile.lootCrates.owned[series.id] or 0
	self.opening:setCanAgain((self.opening.count or 1) <= v2)
end

function CratesWindow:setProfile(profile)
	self.profile = profile

	if self.opening:isOpen() then
		if not self.waiting then
			self:refreshAgain()
		end
	elseif self.shop.isOpen() then
		self:refresh()
	end
end

function CratesWindow:open(p: string?, value: number?)
	if p == "CrateKeeper" then
		Purchases.log("Open", "CrateKeeper")
		p = nil
	elseif p == nil then
		Purchases.log("Open", "CratesButton")
	end

	self:hidePrompt()
	self:refresh()
	self.shop.open()

	if p and Crates.series[p] and (self.profile.lootCrates.owned[p] or 0) > 0 then
		self:showPrompt(p, value or 0)
	end
end

function CratesWindow:close()
	self.shop.close()
	self:hidePrompt()

	if self.opening:isOpen() then
		self.opening:close()
	end
end

function CratesWindow.isOpen(p)
	return p.shop.isOpen() or p.opening:isOpen()
end

function CratesWindow:update(p: number)
	self.time += p
	local time = self.time

	if self.shop.isOpen() then
		for _, card in self.cards do
			local v2 = card.hover and 1.07 or 1
			card.crateScale.Scale += (v2 - card.crateScale.Scale) * math.min(1, p * 12)
		end

		local prompt = self.prompt

		if prompt.cover.Visible then
			prompt.crate.Position = prompt.crateBase + UDim2.fromOffset(0, -math.sin(time * 1.8) * 5)
			prompt.crate.Rotation = math.sin(time * 0.9) * 2
			prompt.glow.ImageTransparency = math.sin(time * 2.2) * 0.12 + 0.45

			if prompt.ribbon.Visible then
				prompt.ribbonScale.Scale = math.sin(time * 7) * 0.05 + 1
			end

			CratePanel.updateTooltip(prompt.tooltip)
		end
	end

	self.opening:update(p)
end

return CratesWindow