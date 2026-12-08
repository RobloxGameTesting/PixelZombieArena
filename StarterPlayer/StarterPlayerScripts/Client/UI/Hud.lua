local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")

local Cards = require(ReplicatedStorage.Shared.Defs.Cards)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Shop = require(ReplicatedStorage.Shared.Defs.Shop)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Store = require(ReplicatedStorage.Shared.Defs.Store)
local Rescue = require(ReplicatedStorage.Shared.Defs.Rescue)
local Waves = require(ReplicatedStorage.Shared.Defs.Waves)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Create = require(script.Parent.Create)
local Fx = require(script.Parent.Parent.Fx)
local Gamepad = require(script.Parent.Parent.Gamepad)
local GuideCard = require(script.Parent.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Juice = require(script.Parent.Parent.Pixel.Juice)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Purchases = require(script.Parent.Parent.Purchases)
local Settings = require(script.Parent.Parent.Settings)
local Sounds = require(script.Parent.Parent.Sounds)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)
local UltButton = require(script.Parent.UltButton)
local TopBar = require(script.Parent.TopBar)
local TouchTap = require(script.Parent.TouchTap)
local UltCutIn = require(script.Parent.Parent.Match.UltCutIn)
local formatTime = require(script.Parent.Parent.Util.formatTime)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)

local v = 240

local v2 = 50

local v3 = 104
local v4 = 118

local v5 = 320
local v6 = 94

local color3 = Color3.fromRGB(210, 20, 20)
local v7 = { 1, 0.55, 0.22 }

local color4 = Color3.fromRGB(240, 244, 255)

local color5 = Color3.fromRGB(255, 168, 56)

local v8 = { "RewardPop", 1, 1.35 }

local v9 = { 0.06, 0.14, 0.24 }

local v10 = { 0.08, 0.16, 0.24 }

local v11 = { 0.1, 0.18, 0.27 }

local v12 = {
	{ 0.05, 6 },
	{ 0.1, -6 },
	{ 0.15, 3 }
}
local v13 = { 0.15, 0.25, 0.35 }

local v14 = {
	Color3.fromRGB(246, 247, 251),
	Color3.fromRGB(255, 216, 90),
	Color3.fromRGB(255, 152, 88),
	Color3.fromRGB(255, 92, 80),
	Color3.fromRGB(255, 70, 150)
}

local v15 = { "Q", "E", "R" }

local PAD_FOR_KEY = InputMode.PAD_FOR_KEY

local v16 = 420
local v17 = 104

local color6 = Color3.fromRGB(255, 84, 24)

local color7 = Color3.fromRGB(60, 194, 42)

local at = Waves.bossCall and Waves.bossCall.at or 0.3
local color8 = Color3.fromRGB(255, 70, 60)
local vector2 = Vector2.new(420, 54)

local color9 = Color3.fromRGB(255, 220, 60)

local v18 = {
	Common = { edge = Color3.fromRGB(201, 208, 222), fill = Color3.fromRGB(59, 64, 76) },
	Rare = { edge = Color3.fromRGB(80, 160, 255), fill = Color3.fromRGB(29, 61, 120) },
	Epic = { edge = Color3.fromRGB(190, 92, 255), fill = Color3.fromRGB(74, 36, 121) },
	Legendary = { edge = Color3.fromRGB(255, 194, 46), fill = Color3.fromRGB(110, 74, 10) },
	Combo = { edge = Color3.new(1, 1, 1), fill = Color3.fromRGB(42, 40, 56), rainbow = true }
}

local v19 = {
	Legendary = 5,
	Combo = 4,
	Epic = 3,
	Rare = 2,
	Common = 1
}
local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 92, 92)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 166, 60)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 222, 80)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(96, 214, 110)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(86, 176, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 120, 255))
})

local vector2_2 = Vector2.new(520, 70)

local _ = { height = 2, transparency = 0.35 }
local color10 = Color3.fromRGB(230, 230, 230)
local color11 = Color3.fromRGB(14, 16, 24)

local v20 = false

local phone = false

local _ = {
	combo = 2,
	buffs = 2,
	boss = 1.4,
	difficulty = 1.5,
	spectate = 1.9,
	build = 1.6
}
local function hudText(p: number) -- 1 equivalent call inferred from this helper
	if v20 then
		return (math.max(p, 19))
	end

	return p
end

local Phase = Snapshot.Phase

local info = Style.color.info
local accent = Style.color.accent

local Hud = {}
Hud.__index = Hud

local function createTile(parent, layoutOrder: number, p: string, onActivated)
	local v21 = PixelUi.on()
	local v22 = Create("Frame", {
		Size = UDim2.fromOffset(v3, v4),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = parent
	})

	local v23 = Create("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color2,
		BackgroundTransparency = v21 and 1 or 0,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = v22
	}, not v21 and { Create("UICorner", { CornerRadius = Style.radius.medium }) } or nil)
	local scale = Create("UIScale", { Parent = v23 })
	local stroke = nil
	local v24 = nil
	local v25 = nil
	local edge = nil
	local parent2

	if v21 then
		v25 = PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color10,
			ZIndex = 0,
			Parent = v23
		})

		edge = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color.clear,
			ZIndex = 0,
			Visible = false,
			Parent = v23
		})

		parent2 = Create("Frame", {
			Position = UDim2.fromOffset(2 * PixelUi.ART_SCALE, 2 * PixelUi.ART_SCALE),
			Size = UDim2.new(1, -4 * PixelUi.ART_SCALE, 1, -4 * PixelUi.ART_SCALE),
			BackgroundTransparency = 1,
			ZIndex = 1,
			Parent = v23
		})
	else
		stroke = Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			Transparency = 0.1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v23
		})
		parent2 = v23
	end

	local activeFill = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color.clear,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 1,
		Visible = false,
		Parent = parent2
	})

	if not v21 then
		v24 = Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(color.panelTop, color.panel),
			Parent = v23
		})
	end

	local keyBadge = Kit.keyBadge
	local v26 = {
		Position = UDim2.fromOffset(6, 6),
		Size = 0,
		TextSize = 0,
		ZIndex = 3,
		Parent = 0
	}
	local size

	if v21 then
		size = UDim2.fromOffset(30, 30)
	else
		size = UDim2.fromOffset(24, 24)
	end

	v26.Size = size
	v26.TextSize = v20 and 19 or 15

	v26.Parent = v23
	keyBadge(p, v26, PAD_FOR_KEY[p], phone)
	local label = Kit.label
	local v27 = {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 6),
		Size = 0,
		FontFace = 0,
		TextSize = 0,
		TextColor3 = 0,
		TextXAlignment = 0,
		Text = "",
		ZIndex = 3,
		Parent = 0
	}
	local udim

	if phone then
		udim = UDim2.fromOffset(96, 44)
	elseif v21 then
		udim = UDim2.fromOffset(80, 28)
	else
		udim = UDim2.fromOffset(60, 22)
	end

	v27.Size = udim

	v27.FontFace = font.display
	v27.TextSize = phone and 40 or v20 and 19 or 16
	v27.TextColor3 = color.textDim
	v27.TextXAlignment = Enum.TextXAlignment.Right

	v27.Parent = v23
	local count = label(v27)
	local v28 = v21 and 52 or 44
	local icon = Kit.icon("diamond", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v28),
		Size = UDim2.fromOffset(58, 58),
		ZIndex = 2,
		Parent = v23
	})

	local label2 = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v21 and 82 or 72),
		Size = UDim2.new(1, -8, 0, v21 and 42 or 17),
		TextSize = v20 and 19 or 15,
		TextWrapped = v21 and true or nil,
		Fit = 11,
		ZIndex = 2,
		Parent = v23
	})

	local inset = Kit.inset({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -14, 0, v21 and 28 or 22),
		Radius = Style.radius.small,
		ZIndex = 2,
		Parent = v23
	})

	local icon2 = Kit.icon
	local v29 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = 0,
		ZIndex = 3,
		Parent = 0
	}
	local size2

	if v21 then
		size2 = UDim2.fromOffset(22, 22)
	else
		size2 = UDim2.fromOffset(18, 18)
	end

	v29.Size = size2

	v29.Parent = inset
	local priceIcon = icon2("diamond", v29)

	local label3 = Kit.label({
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -34, 1, 0),
		FontFace = font.display,
		TextSize = phone and 40 or v20 and 19 or 16,
		TextColor3 = color.buy,
		ZIndex = 3,
		Parent = inset
	})
	local dim

	if v21 then
		dim = PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color.overlay,
			ImageTransparency = 0.45,
			ZIndex = 5,
			Visible = false,
			Parent = v23
		})
	else
		dim = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color.overlay,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 5,
			Visible = false,
			Parent = v23
		}, { Create("UICorner", { CornerRadius = Style.radius.medium }) })
	end

	local icon3 = Kit.icon("lock", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v28),
		Size = UDim2.fromOffset(38, 38),
		ZIndex = 7,
		Visible = false,
		Parent = v23
	})

	local tile = {
		root = v22,
		scale = scale,
		button = v23,
		stroke = stroke,
		edge = edge,
		activeFill = activeFill,
		timer = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, v28),
			Size = UDim2.fromOffset(v3, 40),
			FontFace = font.display,
			TextSize = 32,
			Text = "",
			Outline = 2,
			ZIndex = 6,
			Parent = v23
		}),
		icon = icon,
		name = label2,
		count = count,
		price = label3,
		priceIcon = priceIcon,
		pricePill = inset,
		dim = dim,
		lock = icon3,
		usable = true
	}

	local function hover(flag: boolean) -- 1 equivalent call inferred from this helper
		if v21 then
			local v30 = v25
			local imageColor

			if flag and tile.usable then
				imageColor = color2
			else
				imageColor = color10
			end

			v30.ImageColor3 = imageColor
		else
			local v30

			if flag and tile.usable then
				v30 = color.panelTop:Lerp(color2, 0.12)
			else
				v30 = color.panelTop
			end

			v24.Color = ColorSequence.new(v30, color.panel)
		end
	end
	v23.MouseEnter:Connect(function()
		hover(true) -- inferred equivalent call
	end)
	v23.MouseLeave:Connect(function()
		if v21 then
			v25.ImageColor3 = color10
			return
		end

		local panelTop = color.panelTop
		v24.Color = ColorSequence.new(panelTop, color.panel)
	end)

	v23.Activated:Connect(onActivated)

	TouchTap.bind(v23, onActivated, p)
	return tile
end

local function setTile(state, value: number?, usable: boolean, p: string, diamonds: number)
	local shownAfford

	if value == nil then
		shownAfford = false
	else
		shownAfford = value <= diamonds
	end

	local offset = state.priceIcon.Size.X.Offset
	local shownPrice = value or -1

	if
		state.shownPrice == shownPrice
		and state.shownAfford == shownAfford
		and state.usable == usable
		and state.shownName == p
		and state.shownIconWidth == offset
	then
		return
	end

	state.shownPrice = shownPrice
	state.shownAfford = shownAfford
	state.shownName = p
	state.shownIconWidth = offset

	state.price.Text = not value and "MAX" or tostring(value)
	local price = state.price
	local textColor

	if value then
		textColor = if diamonds < value then color.deny else color.buy
	else
		textColor = color.textDim
	end

	price.TextColor3 = textColor
	local priceIcon = state.priceIcon
	priceIcon.Visible = value ~= nil and not phone
	local v21 = phone and 6 or state.priceIcon.Size.X.Offset + 10
	local v22 = value ~= nil
	state.price.Position = UDim2.fromOffset(not v22 and 0 or v21, 0)
	state.price.Size = UDim2.new(1, not v22 and 0 or -(v21 + 6), 1, 0)
	state.name.Text = p
	state.dim.Visible = not (usable or state.buffActive)
	state.usable = usable
end

local function setBoostTile(boostTile, usable: boolean)
	local crateDiamonds = Store.crateDiamonds
	local price = boostTile.price
	local text

	if phone and crateDiamonds % 1000 == 0 then
		text = `+{crateDiamonds // 1000}K`
	else
		text = `+{withCommas(crateDiamonds)}`
	end

	price.Text = text
	boostTile.price.TextColor3 = color.text
	boostTile.priceIcon.Visible = not phone
	local v21 = phone and 6 or boostTile.priceIcon.Size.X.Offset + 10
	boostTile.price.Position = UDim2.fromOffset(v21, 0)
	boostTile.price.Size = UDim2.new(1, -(v21 + 6), 1, 0)
	boostTile.name.Text = "Diamond Boost"
	boostTile.dim.Visible = not usable
	boostTile.usable = usable
end

local function styleBoostTile(boostTile, flag: boolean)
	local pricePill = boostTile.pricePill

	if flag then
		pricePill.ImageTransparency = 1
	else
		pricePill.BackgroundTransparency = 1
	end

	local boostPill

	if flag and PixelUi.sprite("ui_button_buy") then
		boostPill = PixelUi.image("ui_button_buy", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			Parent = pricePill
		})
	else
		local v21 = {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color7,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = pricePill
		}
		local cornerRadius

		if flag then
			cornerRadius = UDim.new(0, 0)
		else
			cornerRadius = Style.radius.small
		end

		boostPill = Create("Frame", v21, {
			Create("UICorner", { CornerRadius = cornerRadius }),
			Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})
	end

	boostPill.Name = "BoostPill"
	Create("UIStroke", {
		Color = color.panelEdge,
		Thickness = 2,
		Transparency = 0.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		Parent = boostTile.price
	})

	boostTile.count.TextColor3 = color.text

	if not phone then
		local count = boostTile.count
		count.TextSize = 22
	end

	local v21 = not flag and 2 or 2 * PixelUi.ART_SCALE
	local parent = Create("Frame", {
		Name = "BoostShine",
		Position = UDim2.fromOffset(v21, v21),
		Size = UDim2.new(1, -v21 * 2, 1, -v21 * 2),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = boostTile.button
	})

	local v22 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(-0.05, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = parent
	})

	for _, v23 in {
		{ 0, 18 },
		{ 26, 7 }
	} do
		Create("Frame", {
			Position = UDim2.new(1, -(v23[1] + v23[2]), 0, 0),
			Size = UDim2.new(0, v23[2], 1, 0),
			BackgroundColor3 = color2,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = v22
		})
	end

	boostTile.shine = v22
end

local function applyLock(state, visible: boolean) -- 3 equivalent calls inferred from this helper
	state.lock.Visible = visible

	if visible then
		state.dim.Visible = true
		state.usable = false
	end
end

local function setTileActive(gearTile, flag: boolean, color12: Color3?)
	local v21 = color12 or color.clear
	local edge = gearTile.edge

	if edge then
		if edge.Visible ~= flag then
			edge.Visible = flag
		end

		if flag and edge:IsA("ImageLabel") and edge.ImageColor3 ~= v21 then
			edge.ImageColor3 = v21
		end
	else
		if gearTile.strokeOn == flag and (not flag or gearTile.stroke.Color == v21) then
			return
		end

		gearTile.strokeOn = flag
		local stroke = gearTile.stroke

		if not flag then
			v21 = color.panelEdge
		end

		stroke.Color = v21
		gearTile.stroke.Thickness = flag and 3 or 2
	end
end

local function createColumn(parent, text: string, anchorPoint: Vector2, position: UDim2, p: number)
	local column = Create("Frame", {
		AnchorPoint = anchorPoint,
		Position = position,
		Size = UDim2.fromOffset(v3, (phone and 0 or v20 and 30 or 24) + (v4 + 10) * p),
		BackgroundTransparency = 1,
		Parent = parent
	}, { Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
			HorizontalAlignment = Enum.HorizontalAlignment.Center
		}) })

	Kit.label({
		Visible = not phone,
		Size = UDim2.new(1, 0, 0, v20 and 24 or 18),
		FontFace = font.heavy,
		Text = text,
		TextSize = v20 and 19 or 18,
		Outline = 2,
		LayoutOrder = 0,
		Parent = column
	})

	return column
end

local object = setmetatable({}, { __mode = "k" })
local function setFade(instance, textTransparency: number, bannerRibbon) -- 6 equivalent calls inferred from this helper
	if object[instance] == textTransparency then
		return
	end

	object[instance] = textTransparency
	instance.TextTransparency = textTransparency
	local uiStroke = instance:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Transparency = textTransparency * 0.75 + 0.25
	end

	if bannerRibbon then
		bannerRibbon.BackgroundTransparency = textTransparency * 0.65 + 0.35
	end
end

local function setComboText(object2, text: string?, textColor: Color3?)
	if typeof(object2) == "table" then
		object2:set(text or object2.text, textColor)
		return
	end

	if text then
		object2.Text = text
	end

	if textColor then
		object2.TextColor3 = textColor
	end
end

local function showComboText(bonus, visible: boolean) -- 2 equivalent calls inferred from this helper
	if typeof(bonus) == "table" then
		bonus.root.Visible = visible
	else
		bonus.Visible = visible
	end
end

local function hasPixelDigits(): boolean
	local sprite = PixelUi.sprite("font_digits")
	local keys = sprite and sprite.keys or {}
	return PixelUi.sprite("text_combo") ~= nil and table.find(keys, "x") ~= nil and table.find(keys, "%") ~= nil
end

function Hud.new(matchView, data)
	local object2 = setmetatable({}, Hud)
	object2.matchView = matchView
	object2.rows = {}
	object2.bannerStart = nil
	object2.toastStart = nil
	object2.myDowned = false
	object2.myShare = 1
	object2.hurt = 0
	object2.tint = 0
	object2.tintColor = color3
	object2.vignetteColor = color3
	object2.diamonds = 0
	object2.shownDiamonds = 0
	object2.popTimer = 0
	object2.spendTimer = 0
	object2.tileFx = {}
	object2.readySeen = {}
	object2.popping = false
	object2.time = 0
	local pixel = PixelUi.on()
	v20 = pixel
	phone = pixel and Kit.isTouch() and Kit.compact()
	object2.phone = phone
	object2.touchBuy = Kit.isTouch() and not phone
	v6 = phone and 118 or 94
	v3 = pixel and 144 or 104
	v4 = pixel and 150 or 118
	v5 = pixel and 380 or 320
	v = phone and 74 or pixel and 300 or 240
	v2 = pixel and 56 or 50
	v16 = pixel and 600 or 420
	v17 = pixel and 120 or 104
	object2.pixel = pixel
	local hudGui = matchView.view.hudGui

	local screenRoot = Kit.screenRoot(hudGui, matchView.connections, "HudRoot", 1440)
	object2.root = screenRoot

	local panel = Kit.panel({
		Name = "WaveCard",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(v5, v6),
		Parent = screenRoot
	})

	object2.wavePanel = panel
	object2.waveIcon = Kit.icon("zombie", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(14, 30),
		Size = UDim2.fromOffset(40, 40),
		Parent = panel
	})

	object2.waveLabel = Kit.label({
		Position = UDim2.fromOffset(58, 6),
		Size = UDim2.new(1, -72, 0, 46),
		FontFace = font.display,
		TextSize = 36,
		Fit = 26,
		TextColor3 = color.wave,
		Text = "",
		Outline = 2,
		Parent = panel
	})
	local v21 = phone and 50 or pixel and 48 or 50
	local v22 = phone and 44 or pixel and 24 or 20
	object2.subLabel = Kit.label({
		Position = UDim2.fromOffset(16, v21),
		Size = UDim2.new(1, -32, 0, v22),
		TextSize = phone and 40 or v20 and 19 or 17,
		Fit = 13,
		TextColor3 = color.text,
		Text = "",
		Parent = panel
	})

	object2.timeBar = Kit.bar({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -32, 0, 10),
		Color = info,
		Trail = false,
		Parent = panel
	})

	object2.skipMine = false
	object2.skipFast = false
	object2.phase = Phase.Waiting
	local button = Kit.button
	local skipButton = {
		Name = "SkipButton",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.5, v5 / 2 + 12, 0, (not phone and 34 or v6 / 2) + 16),
		Size = 0,
		Kind = "secondary",
		Icon = "skip",
		IconSize = 0,
		Text = 0,
		TextSize = 20,
		OnClick = 0,
		Parent = 0
	}
	local size

	if phone then
		size = UDim2.fromOffset(96, 96)
	else
		size = UDim2.fromOffset(136, 52)
	end

	skipButton.Size = size

	skipButton.IconSize = phone and 52 or 30
	skipButton.Text = phone and "" or "Skip"

	skipButton.OnClick = data.skipWave
	skipButton.Parent = screenRoot
	object2.skipButton = button(skipButton)

	object2.skipStroke = object2.skipButton.face:FindFirstChildOfClass("UIStroke")

	if pixel then
		object2.skipRing = PixelUi.image("ui_card_selected", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3,
			Visible = false,
			Parent = object2.skipButton.root
		})
	end

	local parent = Create("Frame", {
		Name = "SkipBonus",
		Visible = not phone,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 2),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = object2.skipButton.root
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon("diamond", {
		Size = UDim2.fromOffset(pixel and 24 or 20, pixel and 24 or 20),
		LayoutOrder = 1,
		Parent = parent
	})

	local label = Kit.label
	local v23 = {
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = 0,
		TextSize = 0,
		TextColor3 = 0,
		Outline = 1.5,
		LayoutOrder = 2,
		Parent = 0
	}
	local text

	if pixel then
		text = `+{math.round(Shop.skipBonusShare * 100)}%`
	else
		text = `+{math.round(Shop.skipBonusShare * 100)}% diamonds`
	end

	v23.Text = text

	v23.TextSize = v20 and 19 or 15
	v23.TextColor3 = color.diamond

	v23.Parent = parent
	label(v23)

	Kit.keyBadge(nil, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(26, 26),
		ZIndex = 4,
		Parent = object2.skipButton.root
	}, InputMode.PAD.skip, true)

	object2.kills = Kit.counter({
		Name = "Kills",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 16),
		Size = UDim2.fromOffset(150, 50),
		Icon = "skull",
		IconSize = 38,
		TextSize = 26,
		Parent = screenRoot
	})

	object2.killLabel = object2.kills.label

	object2.bossBar = Create("Frame", {
		Name = "BossBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v6 + 16 + 18),
		Size = UDim2.fromOffset(560, 32),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = screenRoot
	}, { Create("UIScale", {
			Scale = phone and 1.4 or 1
		}) })

	object2.bossHp = Kit.bar({
		Size = UDim2.fromScale(1, 1),
		Color = color.boss,
		TextSize = v20 and 19 or 18,
		Parent = object2.bossBar
	})

	object2.bossName = object2.bossHp.label
	object2.bossName.FontFace = font.heavy
	Kit.icon("skull", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(52, 52),
		ZIndex = 4,
		Parent = object2.bossBar
	})

	object2.bossMark = Create("Frame", {
		Name = "CallMark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(at, 0.5),
		Size = UDim2.new(0, 6, 1, 10),
		BackgroundColor3 = color.panelEdge,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = object2.bossBar
	}, { Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, 2, 1, -4),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 3
		}) })

	object2.bossFlash = Create("Frame", {
		Name = "CallFlash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color8,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = object2.bossBar
	})

	local v24 = Create("Frame", {
		Name = "BossSoon",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v6 + 16 + 8),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = screenRoot
	})

	object2.bossSoonScale = Create("UIScale", { Parent = v24 })
	object2.bossSoonText = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		TextSize = phone and 40 or 30,
		Fit = phone and 30 or 18,
		TextColor3 = color.boss,
		Outline = 3,
		Parent = v24
	})

	object2.bossSoon = v24

	local v25 = Create("Frame", {
		Name = "Left",
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(250, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = screenRoot
	}, { Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 14)
		}) })

	object2.leftColumn = v25
	object2.chatCheck = 0.5
	object2:placeLeft()
	local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")

	if chatWindowConfiguration then
		for _, propertyName in { "AbsolutePosition", "AbsoluteSize", "Enabled" } do
			table.insert(
				matchView.connections,
				chatWindowConfiguration:GetPropertyChangedSignal(propertyName):Connect(function()
					object2:placeLeft()
				end)
			)
		end
	end

	table.insert(matchView.connections, screenRoot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		object2:placeLeft()
	end))

	for _, v26 in TopBar.onRowMoved(function()
		object2:placeWave()
	end) do
		table.insert(matchView.connections, v26)
	end

	table.insert(matchView.connections, GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
		object2:placeWave()
	end))

	object2.party = Create("Frame", {
		Name = "Party",
		Visible = not (phone or object2.touchBuy),
		Size = UDim2.fromOffset(250, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = v25
	}, { Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6)
		}) })
	local v26

	if object2.touchBuy then
		v26 = Create("Frame", {
			Name = "BuyColumn",
			Size = UDim2.fromOffset(v3, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Parent = v25
		}, { Create("UIListLayout", {
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		object2.healthRow = v26
	else
		v26 = createColumn(v25, "BUY", Vector2.zero, UDim2.new(), 2)
		v26.LayoutOrder = 2
		object2.healthRow = Create(
			"Frame",
			{
				Size = UDim2.fromOffset(v3, v4),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Parent = v26
			},
			{ Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 10),
					SortOrder = Enum.SortOrder.LayoutOrder
				}) }
		)
	end

	object2.buyColumn = v26
	object2.healthTile = createTile(object2.healthRow, 1, "C", data.buyHealth)
	Kit.setIcon(object2.healthTile.icon, "health")
	object2.gunTile = createTile(v26, 2, "V", data.buyGun)
	object2.boostTile = createTile(v26, 3, "Z", data.useBoost)
	Kit.setIcon(object2.boostTile.icon, "diamondBoost")
	styleBoostTile(object2.boostTile, pixel)
	setBoostTile(object2.boostTile, true)
	object2.boostShineAt = 3.5
	object2.boostTile.root.Visible = false
	object2.boosts = 0

	local column = createColumn(screenRoot, "SKILLS", Vector2.new(1, 0), UDim2.new(1, -16, 0, 80), 3)
	object2.gearTiles = {}
	object2.gearIds = Classes[matchView.class].gears

	for k, gearId in object2.gearIds do
		local tile = createTile(column, k, v15[k], function()
			data.place(k)
		end)
		Kit.setIcon(tile.icon, Gear[gearId].icon)
		object2.gearTiles[k] = tile
	end

	object2.dashTile = object2:createDashTile(column, data.dash)
	column.Size = UDim2.fromOffset(v3, column.Size.Y.Offset + 70 + 10)

	object2.autoFireTile = object2:createAutoFireTile(column, data.toggleAutoFire)
	column.Size = UDim2.fromOffset(v3, column.Size.Y.Offset + 70 + 10)
	object2.skillColumn = column
	object2.skillScale = Create("UIScale", { Parent = column })
	object2:fitSkills()

	for _, v27 in {
		screenRoot:GetPropertyChangedSignal("AbsoluteSize"),
		screenRoot:FindFirstChildOfClass("UIScale"):GetPropertyChangedSignal("Scale")
	} do
		table.insert(matchView.connections, v27:Connect(function()
			object2:fitSkills()
		end))
	end

	local v27 = Create("Frame", {
		Name = "Combo",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16 - v3 - 60, 0, phone and 440 or Kit.isTouch() and 172 or 290),
		Size = UDim2.fromOffset(190, 120),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = screenRoot
	})
	local v28

	if pixel then
		v28 = Create("UIScale", {
			Scale = phone and 2 or 1,
			Parent = v27
		})
	end

	local icon = Kit.icon("diamond", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -66, 0, 88),
		Size = UDim2.fromOffset(22, 22),
		Parent = v27
	})
	local title, count, bonus

	if pixel and hasPixelDigits() then
		title = PixelUi.textLine({
			Word = "text_combo",
			Position = UDim2.fromOffset(0, -4),
			Size = UDim2.new(1, 0, 0, 22),
			Height = 14,
			MinHeight = 10,
			Parent = v27
		})

		count = PixelUi.textLine({
			Position = UDim2.fromOffset(0, 18),
			Size = UDim2.new(1, 0, 0, 58),
			Height = 42,
			MinHeight = 10,
			Parent = v27
		})

		bonus = PixelUi.textLine({
			Position = UDim2.fromOffset(0, 76),
			Size = UDim2.new(1, 0, 0, 24),
			Height = 21,
			MinHeight = 10,
			Color = color.diamond,
			Parent = v27
		})

		function bonus.changed(p: number)
			icon.Position = UDim2.new(1, -math.ceil(p) - 4, 0, 88)
		end
		bonus.changed(bonus.width)
	else
		title = Kit.label({
			Size = UDim2.new(1, 0, 0, 22),
			FontFace = font.heavy,
			Text = "COMBO",
			TextSize = v20 and 19 or 18,
			TextXAlignment = Enum.TextXAlignment.Right,
			Outline = 2,
			Parent = v27
		})

		count = Kit.label({
			Position = UDim2.fromOffset(0, 18),
			Size = UDim2.new(1, 0, 0, 58),
			FontFace = font.display,
			Text = "",
			TextSize = 54,
			TextXAlignment = Enum.TextXAlignment.Right,
			Outline = 3,
			Parent = v27
		})

		bonus = Kit.label({
			Position = UDim2.fromOffset(0, 76),
			Size = UDim2.new(1, 0, 0, 24),
			FontFace = font.display,
			Text = "",
			TextSize = 22,
			TextColor3 = color.diamond,
			TextXAlignment = Enum.TextXAlignment.Right,
			Outline = 2,
			Parent = v27
		})
	end

	local v29, fill

	if pixel then
		local bar = Kit.bar({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 104),
			Size = UDim2.fromOffset(120, 12),
			Color = v14[1],
			Trail = false,
			Parent = v27
		})

		v29 = bar.root
		fill = bar.fill
		fill.AnchorPoint = Vector2.new(1, 0)
		fill.Position = UDim2.fromScale(1, 0)
	else
		v29 = Create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 106),
			Size = UDim2.fromOffset(120, 7),
			BackgroundColor3 = color.inset,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			Parent = v27
		}, {
			Create("UICorner", { CornerRadius = Style.radius.bar }),
			Create("UIStroke", { Color = color.panelEdge, Thickness = 1.5, Transparency = 0.2 })
		})

		fill = Create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = v14[1],
			BorderSizePixel = 0,
			Parent = v29
		}, { Create("UICorner", { CornerRadius = Style.radius.bar }) })
	end

	object2.combo = {
		pixel = pixel,
		root = v27,
		scale = v28 or Create("UIScale", { Parent = v27 }),
		base = phone and 2 or 1,
		title = title,
		count = count,
		bonus = bonus,
		icon = icon,
		bar = v29,
		fill = fill,
		tier = -1,
		expire = nil,
		ending = nil,
		punchAmount = 0,
		punchTimer = 0
	}

	local currency = Kit.currency
	local wallet = {
		Name = "Wallet",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -16),
		Size = UDim2.fromOffset(280, 60),
		Icon = "diamond",
		IconSize = 56,
		TextSize = 42,
		Color = color.diamond,
		OnPlus = 0,
		Parent = 0
	}
	local onPlus

	if not Kit.isTouch() then
		onPlus = data.buyDiamonds
	end

	wallet.OnPlus = onPlus
	wallet.Parent = screenRoot
	object2.wallet = currency(wallet)

	object2.diamondLabel = object2.wallet.label
	object2.walletColor = object2.diamondLabel.TextColor3
	object2.walletIconScale = Create("UIScale", { Parent = object2.wallet.icon })
	object2:fitLeft()

	object2.hp = Kit.bar({
		Name = "HpBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 14, 1, -22),
		Size = UDim2.fromOffset(400, 30),
		Color = color.hp,
		TextSize = v20 and 19 or 18,
		Parent = screenRoot
	})

	object2.hpText = object2.hp.label
	object2.hpText.Text = ""
	object2.hpText.Visible = not phone
	object2.hpIcon = Kit.icon("health", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(56, 56),
		ZIndex = 4,
		Parent = object2.hp.root
	})

	object2.gunChip = Kit.panel({
		Name = "Gun",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -66),
		Size = UDim2.fromOffset(v, 40),
		Radius = Style.radius.small,
		Parent = screenRoot
	})

	object2.gunIcon = Kit.icon("pistol", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(48, 36),
		Parent = object2.gunChip
	})

	object2.gunLabel = Kit.label({
		Visible = not phone,
		Position = UDim2.fromOffset(62, 0),
		Size = UDim2.new(1, -74, 1, 0),
		FontFace = font.heavy,
		TextSize = 19,
		Fit = 14,
		TextColor3 = color.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Parent = object2.gunChip
	})

	local touch = Kit.isTouch()
	local buffs = {
		Name = "Buffs",
		AnchorPoint = Vector2.new(touch and 1 or 0, 1),
		Position = 0,
		Size = 0,
		AutomaticSize = 0,
		BackgroundTransparency = 1,
		Parent = 0
	}
	local v30

	if touch then
		v30 = -v / 2 - 10
	else
		v30 = v / 2 + 10
	end

	buffs.Position = UDim2.new(0.5, v30, 1, -66)

	buffs.Size = UDim2.fromOffset(0, 60)
	buffs.AutomaticSize = Enum.AutomaticSize.X

	buffs.Parent = screenRoot

	local create = Create("UIScale", {
		Scale = phone and 2 or 1
	})
	local v31 = {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = 0,
		VerticalAlignment = 0,
		Padding = 0,
		SortOrder = 0
	}
	local horizontalAlignment

	if touch then
		horizontalAlignment = Enum.HorizontalAlignment.Right
	else
		horizontalAlignment = Enum.HorizontalAlignment.Left
	end

	v31.HorizontalAlignment = horizontalAlignment
	v31.VerticalAlignment = Enum.VerticalAlignment.Bottom
	v31.Padding = UDim.new(0, 6)
	v31.SortOrder = Enum.SortOrder.LayoutOrder
	object2.buffRow = Create("Frame", buffs, { create, Create("UIListLayout", v31) })

	object2.buffs = {}
	object2.buffOrder = 0

	object2.buildRow = Create("Frame", {
		Name = "CardBuild",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -114),
		Size = UDim2.fromOffset(0, 38),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = screenRoot
	}, {
		Create("UIScale", {
			Scale = phone and 1.6 or 1
		}),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	object2.buildKey = nil

	object2.cardChip = Kit.label({
		Name = "NextCard",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v6 + 16 + 6),
		Size = UDim2.fromOffset(v5 - 60, 28),
		FontFace = font.heavy,
		TextSize = phone and 32 or v20 and 19 or 18,
		TextColor3 = color.textDim,
		Text = "",
		Visible = false,
		Outline = 2,
		Fit = 12,
		Parent = screenRoot
	})

	local button2 = Kit.button
	local bunkerPrompt = {
		Name = "BunkerPrompt",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -156),
		Size = 0,
		Kind = 0,
		Icon = 0,
		IconSize = 0,
		Text = "Enter Bunker",
		TextSize = 0,
		Visible = false,
		OnClick = 0,
		Parent = 0
	}
	local udim

	if phone then
		udim = UDim2.fromOffset(pixel and 560 or 440, pixel and 110 or 84)
	elseif pixel then
		udim = UDim2.fromOffset(380, 76)
	else
		udim = UDim2.fromOffset(240, 46)
	end

	bunkerPrompt.Size = udim

	bunkerPrompt.Kind = pixel and "primary" or "secondary"
	bunkerPrompt.Icon = pixel and "bunker" or nil
	bunkerPrompt.IconSize = pixel and (phone and 72 or 48) or nil

	bunkerPrompt.TextSize = phone and 40 or pixel and 30 or 20

	bunkerPrompt.OnClick = data.bunker
	bunkerPrompt.Parent = screenRoot
	object2.bunkerButton = button2(bunkerPrompt)

	if pixel then
		object2.bunkerGlow = GuideCard.highlight(object2.bunkerButton.root, nil, "none", nil, phone and 16 or 12)
	end

	object2.bunkerMode = nil
	object2.bunkerKeyHint = nil
	object2.toastLabel = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -116),
		Size = UDim2.fromOffset(phone and 1000 or 640, phone and 44 or 28),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		FontFace = font.heavy,
		TextSize = phone and 40 or 22,
		Text = "",
		Outline = 2,
		Parent = screenRoot
	})

	local toastLabel = object2.toastLabel

	if object[toastLabel] ~= 1 then
		object[toastLabel] = 1
		toastLabel.TextTransparency = 1
		local uiStroke = toastLabel:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Transparency = 1
		end
	end

	object2.ultLift = 0
	object2.mateCardY = (object2.waveTop or 16) + v6 + 40

	if UltButton.on() then
		object2.ult = UltButton.new(screenRoot, {
			touch = Kit.isTouch(),
			phone = phone,
			textSize = v20 and 19 or 15,
			onPress = function()
				local ult = data.ult

				if ult then
					ult()
				end
			end
		})

		object2.ult:setIcon(object2.matchView.class)

		object2.ultCutIn = UltCutIn.new(object2)
		screenRoot.Destroying:Connect(function()
			object2.ultCutIn:destroy()
		end)
		object2.gunChip.Visible = false

		if phone then
			object2.combo.root.Position -= UDim2.fromOffset(0, 70)
		end
	end

	if object2.ult and not Kit.isTouch() then
		object2.ultLift = 62

		for _, v32 in { object2.toastLabel, object2.bunkerButton.root, object2.buildRow } do
			v32.Position -= UDim2.fromOffset(0, 62)
		end
	end

	object2.bannerRibbon = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.new(1, 0, 0, 92),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = screenRoot
	})

	if not pixel then
		Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0),
				NumberSequenceKeypoint.new(0.75, 0),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Parent = object2.bannerRibbon
		})
	end

	object2.banner = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		FontFace = font.heavy,
		TextSize = Style.textSize.banner,
		Fit = math.floor(Style.textSize.banner * 0.6),
		Text = "",
		Outline = 3,
		Parent = object2.bannerRibbon
	})

	object2.bannerScale = Create("UIScale", { Parent = object2.banner })
	setFade(object2.banner, 1, object2.bannerRibbon) -- inferred equivalent call

	object2.bannerSub = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 2),
		Size = UDim2.new(1, 0, 0, 30),
		FontFace = font.heavy,
		TextSize = 24,
		Fit = 16,
		Text = "",
		Outline = 2,
		Parent = object2.bannerRibbon
	})

	local bannerSub = object2.bannerSub

	if object[bannerSub] ~= 1 then
		object[bannerSub] = 1
		bannerSub.TextTransparency = 1
		local uiStroke = bannerSub:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Transparency = 1
		end
	end

	local panel2 = Kit.panel({
		Name = "Spectate",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -152),
		Size = UDim2.fromOffset(v16, v17),
		Active = true,
		Visible = false,
		Parent = screenRoot
	})

	object2.spectatePanel = panel2
	object2.spectateScale = Create("UIScale", { Parent = panel2 })

	local scale = phone and 1.9 or Kit.isTouch() and 1 or 1.3

	if scale ~= 1 then
		object2.spectateScale.Scale = scale
		object2.spectateScale:SetAttribute("BaseScale", scale)
	end

	local function arrow(p: number)
		local button3 = Kit.button({
			AnchorPoint = Vector2.new(p < 0 and 0 or 1, 0),
			Position = UDim2.new(p < 0 and 0 or 1, p * -8, 0, 8),
			Size = UDim2.fromOffset(42, 42),
			Kind = "secondary",
			Icon = "play",
			IconSize = 20,
			Text = "",
			OnClick = function()
				data.spectate(p)
			end,
			Parent = panel2
		})

		if p < 0 then
			Kit.flipIcon(button3.icon)
		end

		local keyBadge = Kit.keyBadge
		local v32 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(p < 0 and 0 or 1, 0),
			Size = UDim2.fromOffset(22, 22),
			ZIndex = 4,
			Parent = button3.root
		}
		local v53

		if p < 0 then
			v53 = Enum.KeyCode.ButtonL1
		else
			v53 = Enum.KeyCode.ButtonR1
		end

		keyBadge(nil, v32, v53, true)

		return button3
	end

	object2.spectateArrows = { arrow(-1), arrow(1) }

	object2.respawnLabel = Kit.label({
		Position = UDim2.fromOffset(58, pixel and 5 or 4),
		Size = UDim2.new(1, -116, 0, pixel and 34 or 28),
		FontFace = font.display,
		TextSize = hudText(pixel and 28 or 24), -- inferred equivalent call
		TextColor3 = color.deny,
		Text = "",
		Outline = 2,
		Fit = 14,
		Parent = panel2
	})

	object2.spectateName = Kit.label({
		AutoLocalize = false,
		Position = UDim2.fromOffset(58, pixel and 40 or 32),
		Size = UDim2.new(1, -116, 0, pixel and 20 or 18),
		FontFace = font.heavy,
		TextSize = v20 and 19 or 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
		Parent = panel2
	})

	local v32 = v17 - 8 - 42
	local v53 = pixel and 200 or 114
	object2.deepLabel = Kit.label({
		Position = UDim2.fromOffset(12, v32 + 1),
		Size = UDim2.fromOffset(v53, 20),
		FontFace = font.heavy,
		TextSize = v20 and 19 or 15,
		TextColor3 = color.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Fit = 10,
		Visible = false,
		Parent = panel2
	})

	object2.spectateInfo = Kit.label({
		Position = UDim2.fromOffset(12, v32),
		Size = UDim2.fromOffset(v53, 42),
		FontFace = font.medium,
		TextSize = v20 and 19 or 13,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Fit = 9,
		Parent = panel2
	})

	object2.respawnRow = { y = v32, height = 42 }
	Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, v32),
		Size = UDim2.fromOffset(pixel and 120 or 88, 42),
		Kind = "secondary",
		Icon = "tent",
		IconSize = 22,
		Text = "Leave",
		TextSize = v20 and 19 or 16,
		OnClick = data.leave,
		Parent = panel2
	})

	object2.reviveButtons = { object2:createReviveButton(panel2, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, pixel and -136 or -104, 0, v32),
			Size = UDim2.fromOffset(pixel and 240 or 180, 42),
			TextSize = v20 and 19 or 17
		}, data.revive) }

	Gamepad.register(panel2, { priority = 5 })

	if pixel then
		local uiScale = screenRoot:FindFirstChildOfClass("UIScale")

		local touch2 = Kit.isTouch()
		local function refreshNames()
			local visible = touch2 or uiScale == nil or uiScale.Scale >= 0.95

			for _, v55 in {
				object2.healthTile,
				object2.gunTile,
				object2.boostTile,
				table.unpack(object2.gearTiles)
			} do
				v55.name.Visible = visible

				v55.pricePill.Size = UDim2.new(1, -14, 0, visible and 28 or 46)
				local priceIcon = v55.priceIcon
				local size2

				if visible then
					size2 = UDim2.fromOffset(22, 22)
				else
					size2 = UDim2.fromOffset(32, 32)
				end

				priceIcon.Size = size2
			end
		end
		refreshNames()

		if uiScale then
			table.insert(matchView.connections, uiScale:GetPropertyChangedSignal("Scale"):Connect(refreshNames))
		end
	end

	object2.vignette = {}
	object2.vignetteShares = nil

	if object2.pixel then
		object2.vignetteShares = {}

		local currentCamera = workspace.CurrentCamera
		local v54 = math.clamp((not currentCamera and 720 or currentCamera.ViewportSize.Y) / 720, 0.5, 1)
		local v55 = math.max(PixelUi.ART_SCALE, math.round(110 * v54 / #v7 / PixelUi.ART_SCALE) * PixelUi.ART_SCALE)

		for k, v56 in v7 do
			local v57 = (k - 1) * v55

			for _, v58 in {
				{ UDim2.fromOffset(v57, v57), UDim2.new(1, -v57 * 2, 0, v55) },
				{ UDim2.new(0, v57, 1, -v57 - v55), UDim2.new(1, -v57 * 2, 0, v55) },
				{ UDim2.fromOffset(v57, v57 + v55), UDim2.new(0, v55, 1, -(v57 + v55) * 2) },
				{ UDim2.new(1, -v57 - v55, 0, v57 + v55), UDim2.new(0, v55, 1, -(v57 + v55) * 2) }
			} do
				local create2 = Create("Frame", {
					Position = v58[1],
					Size = v58[2],
					BackgroundColor3 = color3,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 4,
					Parent = matchView.view.gameGui
				})

				table.insert(object2.vignette, create2)
				table.insert(object2.vignetteShares, v56)
			end
		end

		return object2
	end

	for _, v54 in {
		{ UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 110), 90 },
		{ UDim2.new(0, 0, 1, -110), UDim2.new(1, 0, 0, 110), 270 },
		{ UDim2.fromScale(0, 0), UDim2.new(0, 110, 1, 0), 0 },
		{ UDim2.new(1, -110, 0, 0), UDim2.new(0, 110, 1, 0), 180 }
	} do
		table.insert(object2.vignette, Create("Frame", {
			Position = v54[1],
			Size = v54[2],
			BackgroundColor3 = color3,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = -1,
			Parent = matchView.view.menuGui
		}, { Create("UIGradient", { Rotation = v54[3], Transparency = NumberSequence.new(0, 1) }) }))
	end

	return object2
end

function Hud:setComboFade(textTransparency: number)
	local combo = self.combo

	for _, v21 in { combo.title, combo.count, combo.bonus } do
		if typeof(v21) == "table" then
			v21:setTransparency(textTransparency)
		else
			setFade(v21, textTransparency) -- inferred equivalent call
		end
	end

	combo.icon.ImageTransparency = textTransparency

	if combo.pixel then
		combo.fill.ImageTransparency = textTransparency
		combo.bar.ImageTransparency = textTransparency * 0.8 + 0.2
	else
		combo.fill.BackgroundTransparency = textTransparency
		combo.bar.BackgroundTransparency = textTransparency * 0.8 + 0.2
	end
end

function Hud.holdCombo(p, p2: number)
	local combo = p.combo

	if combo.expire and not combo.ending then
		combo.expire += p2
	end
end

function Hud.refillCombo(p)
	local combo = p.combo

	if combo.expire and not combo.ending then
		combo.expire = p.matchView.time + p.matchView.comboWindow
	end
end

function Hud:setCombo(p: number, flag: boolean?)
	local combo = self.combo

	if p < 2 then
		return
	end

	local comboTier, v21 = Shop.comboTier(p)

	if combo.ending or not combo.root.Visible then
		combo.ending = nil
		combo.root.Visible = true
		combo.bar.Visible = true
		combo.tier = -1
		self:setComboFade(0)
	end

	combo.expire = self.matchView.time + self.matchView.comboWindow
	self:setMomentum(p)
	local count = combo.count
	local formatted = `x{p}`

	if typeof(count) == "table" then
		count:set(formatted or count.text, nil)
	elseif formatted then
		count.Text = formatted
	end

	if comboTier ~= combo.tier then
		local v22 = v14[comboTier + 1]
		local count2 = combo.count

		if typeof(count2) == "table" then
			count2:set(count2.text, v22)
		elseif v22 then
			count2.TextColor3 = v22
		end

		if combo.pixel then
			combo.fill.ImageColor3 = v22
		else
			combo.fill.BackgroundColor3 = v22
		end

		local bonus = combo.bonus
		local formatted2 = `+{math.round(v21 * 100)}%`

		if typeof(bonus) == "table" then
			bonus:set(formatted2 or bonus.text, nil)
		elseif formatted2 then
			bonus.Text = formatted2
		end

		showComboText(combo.bonus, comboTier > 0) -- inferred equivalent call
		combo.icon.Visible = comboTier > 0

		if comboTier > 0 and combo.tier >= 0 and combo.tier < comboTier then
			Sounds.play("ComboTier", 1, 1 + 0.12 * (comboTier - 1))
			flag = true

			if self.matchView.players then
				self.matchView.players:petHop(self.matchView.slot)
			end
		end

		combo.tier = comboTier
	end

	combo.punchAmount = flag and 0.55 or math.max(0.22, combo.punchAmount * 0.6)
	combo.punchTimer = 0.15
end

function Hud:endCombo(p: number, p2: number)
	self:setMomentum(0)
	local combo = self.combo

	if not combo.root.Visible or combo.ending then
		return
	end

	combo.expire = nil

	if not (p2 > 0) then
		combo.ending = 0.3

		return
	end

	local count = combo.count
	local formatted = `x{p}`

	if typeof(count) == "table" then
		count:set(formatted or count.text, nil)
	elseif formatted then
		count.Text = formatted
	end

	local bonus = combo.bonus
	local formatted2 = `+{p2}`

	if typeof(bonus) == "table" then
		bonus:set(formatted2 or bonus.text, nil)
	elseif formatted2 then
		bonus.Text = formatted2
	end

	showComboText(combo.bonus, true) -- inferred equivalent call
	combo.icon.Visible = true
	combo.bar.Visible = false
	combo.ending = 1.6
	combo.punchAmount = 0.22
	combo.punchTimer = 0.15
end

function Hud:updateCombo(p: number)
	local combo = self.combo

	if not combo.root.Visible then
		return
	end

	if combo.punchTimer > 0 then
		combo.punchTimer = math.max(0, combo.punchTimer - p)
		combo.scale.Scale = combo.base * (1 + combo.punchAmount * (combo.punchTimer / 0.15))
	end

	if combo.ending then
		combo.ending -= p

		if combo.ending <= 0 then
			combo.ending = nil
			combo.root.Visible = false
		elseif combo.ending < 0.3 then
			self:setComboFade(1 - combo.ending / 0.3)
		end
	elseif combo.expire then
		combo.fill.Size = UDim2.fromScale(
			math.clamp((combo.expire - self.matchView.time) / self.matchView.comboWindow, 0, 1),
			1
		)
	end
end

function Hud:setRoster(items, p: number)
	for _, row in self.rows do
		row.frame:Destroy()
	end

	table.clear(self.rows)

	for _, item in items do
		local v21 = item.slot == p
		local panel = Kit.panel({
			Size = UDim2.new(1, 0, 0, v2),
			Radius = Style.radius.medium,
			LayoutOrder = v21 and 0 or item.slot,
			Parent = self.party
		})

		if v21 then
			local position

			if self.pixel then
				position = UDim2.fromOffset(2 * PixelUi.ART_SCALE, 9)
			else
				position = UDim2.fromOffset(0, 8)
			end

			local size

			if self.pixel then
				size = UDim2.new(0, PixelUi.ART_SCALE, 1, -18)
			else
				size = UDim2.new(0, 4, 1, -16)
			end

			Create("Frame", {
				Position = position,
				Size = size,
				BackgroundColor3 = color.selected,
				BorderSizePixel = 0,
				Parent = panel
			})
		end

		local v22 = Classes[item.class or "Survivor"] or Classes.Survivor
		local v23 = self.pixel and 22 or 18
		local snapIcon = Kit.snapIcon
		local icon = Kit.icon
		local emblem = v22.emblem
		local _pixel = self.pixel
		snapIcon(icon(emblem, {
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.fromOffset(v23, v23),
			Parent = panel
		}))

		local v24 = v23 + 12 + 4
		local label = Kit.label
		local v25 = {
			AutoLocalize = false,
			Position = UDim2.fromOffset(v24, 5),
			Size = UDim2.new(1, -v24 - 14, 0, self.pixel and 24 or 20),
			TextSize = v20 and 19 or 17,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = 0,
			Parent = 0
		}
		local text

		if v21 then
			text = `{item.name} (You)`
		else
			text = item.name
		end

		v25.Text = text
		v25.Parent = panel
		local name = label(v25)

		local bar = Kit.bar({
			Position = UDim2.fromOffset(14, self.pixel and 34 or 30),
			Size = UDim2.new(1, -28, 0, 12),
			Color = color.hp,
			Parent = panel
		})

		local label2 = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 5),
			Size = UDim2.fromOffset(60, self.pixel and 24 or 20),
			FontFace = font.heavy,
			TextSize = v20 and 19 or 15,
			Fit = 10,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "",
			Visible = false,
			Parent = panel
		})

		self.rows[item.slot] = {
			frame = panel,
			name = name,
			bar = bar,
			baseName = name.Text,
			respawns = label2,
			downed = false
		}
	end

	self:placeLeft()
end

function Hud:refreshHpText()
	if self.mechShare then
		self.hpText.RichText = false
		self.hpText.Text = `MECH {math.ceil(self.mechShare * 100)}%`
	else
		local myHp = self.myHp or 0
		local myMaxHp = self.myMaxHp or 1
		local v21 = math.ceil(myMaxHp)
		local text = `{math.min(math.ceil(myHp), v21)} / {v21}`
		local shieldShare = self.shieldShare or 0

		if shieldShare > 0 then
			text ..= `  <font color="#{color4:ToHex()}">+{math.ceil(shieldShare * myMaxHp)}</font>`
		end

		self.hpText.RichText = true
		self.hpText.Text = text
	end
end

function Hud:renderMyHp()
	if self.mechShare then
		local mechShare = self.mechShare
		local set = self.hp.set
		local v21 = if mechShare < 0.3 then color.hpLow else color5
		set(mechShare, v21)

		if self.shieldFill then
			self.shieldFill.Visible = false
		end

		self:refreshHpText()
	else
		local v21 = math.max(1, self.myMaxHp or 1)
		local v22 = math.clamp((self.myHp or 0) / v21, 0, 1)

		local v23 = math.min(self.shieldShare or 0, 1)
		local v24 = if v22 < 0.3 then color.hpLow else color.hp
		self.hp.set(v22, v24)

		if not self.shieldFill then
			self.shieldFill = Create("Frame", {
				Name = "ShieldFill",
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = color4,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = self.hp.fill.ZIndex + 1,
				Parent = self.hp.fill.Parent
			}, { Create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(196, 204, 222))
				}) })
		end

		local visible = v23 > 0.001
		self.shieldFill.Visible = visible

		if visible then
			local v25 = math.min(v22, 1 - v23)
			self.shieldFill.Position = UDim2.fromScale(v25, 0)
			self.shieldFill.Size = UDim2.fromScale(v23, 1)
		end

		self:refreshHpText()
	end
end

function Hud:setShield(p: number, _: string?, p2: number?)
	local v21 = math.clamp(tonumber(p) or 0, 0, 1)
	self.shieldShare = not (v21 > 0.001) and 0 or v21
	local shieldEndAt

	if self.shieldShare > 0 and tonumber(p2) then
		shieldEndAt = self.matchView.time + p2
	end

	self.shieldEndAt = shieldEndAt
	self:renderMyHp()
end

function Hud:setMechHp(p: number?)
	local v21 = tonumber(p)
	local v22 = self.mechShare ~= nil
	local mechShare

	if v21 then
		mechShare = math.clamp(v21, 0, 1)
	end

	self.mechShare = mechShare

	if (self.mechShare ~= nil) ~= v22 then
		Kit.setIcon(self.hpIcon, self.mechShare and "titanMech" or "health")

		if self.mechShare then
			self.gunLabel.Text = "Mech Gatling"
			Kit.setIcon(self.gunIcon, "minigun")
		end

		self.gunIndex = nil
	end

	self:renderMyHp()
end

function Hud:setPlayer(p: number, myHp: number, myMaxHp: number, flag: boolean, gunIndex: number, flag2: boolean)
	local v21 = math.clamp(myHp / math.max(1, myMaxHp), 0, 1)
	local v22 = if v21 < 0.3 then color.hpLow else color.hp
	local row = self.rows[p]

	if row then
		row.bar.set(v21, v22)
		row.downed = flag
		self:refreshPartyRow(p)
	end

	if flag2 then
		self.myHp = myHp
		self.myMaxHp = myMaxHp
		self:renderMyHp()
		local item = Guns.list[gunIndex]

		if item and self.gunIndex ~= gunIndex and not self.mechShare then
			self.gunIndex = gunIndex
			local v23 = self.matchView.levels[self:tierOf(gunIndex)] or 0
			local gunLabel = self.gunLabel
			local text

			if v23 > 0 then
				text = `{item.name} +{v23}`
			else
				text = item.name
			end

			gunLabel.Text = text
			Kit.setIcon(self.gunIcon, item.icon)
		end

		self.myDowned = flag
		self.myShare = flag and 1 or v21
	end
end

function Hud:tierOf(p: number)
	return table.find(self.matchView.loadout, p) or 1
end

local function secondsText(p: number) -- 3 equivalent calls inferred from this helper
	if p >= 1 then
		return (tostring((math.ceil(p))))
	end

	return (string.format("%.1f", p))
end

local function secondsKey(p: number) -- 3 equivalent calls inferred from this helper
	if p >= 1 then
		return (math.ceil(p))
	end

	return -1 - math.round(p * 10)
end

function Hud:setShop(data, p)
	local diamonds = data.diamonds

	if self.diamonds < diamonds then
		self.popTimer = 0.18
	elseif diamonds < self.diamonds then
		self.spendTimer = 0.3
	end

	self.diamonds = diamonds

	if diamonds < self.shownDiamonds then
		self.shownDiamonds = diamonds
		self.diamondLabel.Text = tostring(diamonds)
	end

	local v21 = not data.downed

	if data.healthLevel >= Shop.maxHealthLevel then
		setTile(self.healthTile, nil, false, "HP maxed", diamonds)
	else
		local healthPrice = Shop.healthPrice(data.healthLevel)
		setTile(self.healthTile, healthPrice, v21 and healthPrice <= diamonds, `HP +{Shop.healthStep}`, diamonds)
	end

	self.healthTile.count.Text = not (data.healthLevel > 0) and "" or `Lv.{data.healthLevel}`
	local loadout = self.matchView.loadout
	local tier = self:tierOf(data.gun)
	local item = Guns.list[loadout[tier + 1]]
	local v22 = nil
	local v23 = false

	if item then
		local price = Guns.slots[tier + 1].price
		setTile(self.gunTile, price, v21 and price <= diamonds, item.name, diamonds)
		Kit.setIcon(self.gunTile.icon, item.icon)
		self.gunTile.count.Text = `{tier}/{#loadout}`
		v22 = `gun{tier + 1}`
		v23 = v21 and price <= diamonds
	else
		local powerLevel = data.powerLevel or 0

		if powerLevel < Shop.gunPowerMax then
			local gunPowerPrice = Shop.gunPowerPrice(powerLevel)
			local v24 = math.round(Shop.gunPowerStep * 100)
			setTile(self.gunTile, gunPowerPrice, v21 and gunPowerPrice <= diamonds, `Damage +{v24}%`, diamonds)
			v22 = `power{powerLevel}`
			v23 = v21 and gunPowerPrice <= diamonds
		else
			setTile(self.gunTile, nil, false, "Damage maxed", diamonds)
		end

		Kit.setIcon(self.gunTile.icon, Guns.list[data.gun].icon)
		self.gunTile.count.Text = `Lv.{powerLevel}/{Shop.gunPowerMax}`
	end

	if v22 then
		local readySeen = self.readySeen

		if readySeen[v22] == nil then
			readySeen[v22] = v23
		elseif v23 and not readySeen[v22] then
			readySeen[v22] = true
			self:popReadyTile(self.gunTile)
		end
	end

	setBoostTile(self.boostTile, v21 and not self.matchView.lastStand)

	for k, gearId in self.gearIds do
		local v24 = Gear[gearId]
		local v25 = p[k] or {}
		local gearTile = self.gearTiles[k]
		local price = v25.price or v24.price

		if v25.count then
			local v26

			if v25.maxCount == nil then
				v26 = false
			else
				v26 = v25.count >= v25.maxCount
			end

			local v27

			if v21 then
				if price <= diamonds then
					v27 = not (v26 or v25.blocked)
				else
					v27 = false
				end
			else
				v27 = v21
			end

			setTile(gearTile, price, v27, v24.name, diamonds)
			local count = gearTile.count
			local text

			if v25.maxCount then
				text = `{v25.count}/{v25.maxCount}`
			elseif v25.cap then
				text = `{v25.count}/{v25.cap}`
			else
				text = not (v25.count > 0) and "" or `×{v25.count}`
			end

			count.Text = text

			local count2 = gearTile.count
			local textColor = if v26 then color.deny else color.textDim
			count2.TextColor3 = textColor
		else
			local cooldown = v25.cooldown or 0
			local v26

			if v21 then
				if price <= diamonds then
					v26 = cooldown <= 0
				else
					v26 = false
				end
			else
				v26 = v21
			end

			setTile(gearTile, price, v26, v24.name, diamonds)

			gearTile.count.Text = ""
		end
	end

	if self.locks then
		self:setLocks(self.locks)
	end
end

function Hud:popReadyTile(state)
	if not Juice.on() then
		return
	end

	state.scale.Scale = 1.18
	Kit.tween(state.scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	local readyFlash = state.readyFlash

	if not readyFlash then
		readyFlash = Create("Frame", {
			Name = "ReadyFlash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color2,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = state.button
		})

		state.readyFlash = readyFlash
	end

	readyFlash.BackgroundTransparency = 0.2
	Kit.tween(readyFlash, 0.35, { BackgroundTransparency = 1 })
	self.popTimer = 0.18

	if Sounds.has("Affordable") then
		Sounds.play("Affordable")
	else
		Sounds.play(v8[1], v8[2], v8[3])
	end
end

function Hud:tileOf(p)
	if p == "Health" then
		return self.healthTile
	end

	if p == "Gun" or p == "Power" then
		return self.gunTile
	end

	if p == "Boost" then
		return self.boostTile
	end

	return self.gearTiles[p]
end

function Hud:pressTile(p)
	local tile = self:tileOf(p)

	if not tile then
		return
	end

	tile.scale.Scale = 0.9
	Kit.tween(tile.scale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function tileFxParts(state, pixel: boolean)
	if state.fx then
		return state.fx
	end

	local function outline(p)
		p.BackgroundTransparency = 1
		p.Visible = false
		p.Parent = state.button

		if pixel then
			p.ImageColor3 = color2
			return PixelUi.image("ui_card_edge", p)
		end

		local parent = Create("Frame", p)
		Create("UIStroke", { Color = color2, Thickness = 3, Parent = parent })
		Create("UICorner", { CornerRadius = Style.radius.medium, Parent = parent })
		return parent
	end

	local flash

	if pixel then
		flash = Create("Frame", {
			Position = UDim2.fromOffset(PixelUi.ART_SCALE, PixelUi.ART_SCALE),
			Size = UDim2.new(1, -2 * PixelUi.ART_SCALE, 1, -2 * PixelUi.ART_SCALE),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = 8,
			Visible = false,
			Parent = state.button
		})
	else
		flash = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = 8,
			Visible = false,
			Parent = state.button
		}, { Create("UICorner", { CornerRadius = Style.radius.medium }) })
	end

	state.fx = {
		edge = outline({ Size = UDim2.fromScale(1, 1), ZIndex = 9 }),
		ring = outline({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, PixelUi.ART_SCALE * 2, 1, PixelUi.ART_SCALE * 2),
			ZIndex = 9
		}),
		flash = flash,
		glint = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ImageTransparency = 1,
			ZIndex = state.icon.ZIndex + 1,
			Parent = state.icon
		}),
		text = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, pixel and 52 or 44),
			Size = UDim2.new(1, 0, 0, 44),
			FontFace = font.display,
			TextSize = phone and 40 or 26,
			TextColor3 = color.diamond,
			Outline = 3,
			Text = "",
			ZIndex = 10,
			Visible = false,
			Parent = state.root
		})
	}

	return state.fx
end

local color12 = Color3.fromRGB(0, 255, 110)
local color13 = Color3.fromRGB(255, 70, 70)
local function holdParts(state)
	if state.hold then
		return state.hold
	end

	local edge = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 9,
		Visible = false,
		Parent = state.button
	}, { Create("UIStroke", {
			Color = color12,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local binEdge = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 9,
		Visible = false,
		Parent = state.button
	}, { Create("UIStroke", {
			Color = color13,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local fill = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = color13,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 1,
		Visible = false,
		Parent = state.button
	})

	local pricePill = state.pricePill
	local label = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		TextSize = state.price.TextSize,
		TextColor3 = color2,
		Text = "Hold",
		Outline = 1.5,
		ZIndex = (state.price.ZIndex or 3) + 1,
		Visible = false,
		Parent = pricePill
	})

	state.hold = {
		edge = edge,
		stroke = edge:FindFirstChildOfClass("UIStroke"),
		binEdge = binEdge,
		fill = fill,
		holdText = label,
		iconName = nil,
		mode = nil,
		step = -1
	}

	return state.hold
end

local color14 = Color3.fromRGB(255, 96, 96)
local function showTrash(data, state, visible: boolean)
	if visible == (state.iconName ~= nil) then
		return
	end

	if visible then
		state.iconName = Kit.iconOf(data.icon) or "diamond"

		if Kit.hasIcon("trash") then
			Kit.setIcon(data.icon, "trash")
		else
			Kit.setIcon(data.icon, "trashWhite")
			data.icon.ImageColor3 = color14
		end

		data.price.TextTransparency = 1
		data.priceIcon.ImageTransparency = 1
	else
		Kit.setIcon(data.icon, state.iconName)
		data.icon.ImageColor3 = color2
		state.iconName = nil
		data.price.TextTransparency = 0
		data.priceIcon.ImageTransparency = 0
	end

	state.binEdge.Visible = visible
	state.holdText.Visible = visible
end

function Hud:setTileHold(p, mode: string?, value: number?)
	local tile = self:tileOf(p)

	if not tile or not tile.hold and mode == nil then
		return
	end

	local v21 = holdParts(tile)
	local step = math.floor((value or 0) * 20)

	if v21.mode == mode and v21.step == step then
		return
	end

	v21.mode = mode
	v21.step = step
	v21.edge.Visible = mode == "repeat"

	if mode == "repeat" then
		v21.stroke.Transparency = 0.5 - 0.5 * (value or 0)
	end

	showTrash(tile, v21, mode == "bin" or mode == "remove")
	v21.fill.Visible = mode == "remove"

	if mode == "remove" then
		v21.fill.Size = UDim2.fromScale(1, (math.clamp(value or 0, 0, 1)))
	end
end

local function setOutline(image, color15: Color3, p: number) -- 3 equivalent calls inferred from this helper
	if image:IsA("ImageLabel") then
		image.ImageColor3 = color15
		image.ImageTransparency = p
	else
		local uiStroke = image:FindFirstChildOfClass("UIStroke")
		uiStroke.Color = color15
		uiStroke.Transparency = p
	end

	image.Visible = true
end

function Hud:tileResult(p, ok: boolean, p2: number?)
	local tile = self:tileOf(p)

	if not tile then
		return
	end

	local v21 = tileFxParts(tile, self.pixel)
	v21.start = self.time
	v21.ok = ok
	local edge = v21.edge
	local ring = v21.ring
	local flash = v21.flash
	local text = v21.text
	edge.Visible = false
	ring.Visible = false
	flash.Visible = false
	text.Visible = false
	v21.glint.ImageTransparency = 1
	tile.button.Position = UDim2.fromScale(0.5, 0.5)

	if ok then
		local icon, v22 = Kit.iconOf(tile.icon)
		local v23

		if icon and v22 then
			v23 = `icon_{icon}_white`
		end

		v21.glinted = v23 ~= nil and PixelUi.sprite(v23) ~= nil

		if v21.glinted then
			PixelUi.paint(v21.glint, v23)
		end

		tile.scale.Scale = 1.12
		Kit.tween(tile.scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		v21.text.Text = not (p2 and p2 > 0) and "" or `-{p2}`
	end

	self.tileFx[tile] = true
end

function Hud:updateTileFx()
	for k in self.tileFx do
		local fx = k.fx
		local v21 = self.time - fx.start
		local v22

		if fx.ok then
			local v23

			if v21 < v9[1] then
				v23 = 0
			elseif v21 < v9[2] then
				v23 = 0.34
			else
				v23 = if v21 < v9[3] then 0.67 else nil
			end

			if v23 then
				setOutline(fx.edge, color.diamond, v23) -- inferred equivalent call
			else
				fx.edge.Visible = false
			end

			local v24 = math.floor(v21 / 0.075)

			if v24 < 4 then
				local v25 = PixelUi.ART_SCALE * (v24 + 1) * 2
				fx.ring.Size = UDim2.new(1, v25, 1, v25)
				setOutline(fx.ring, color.diamond, v24 * 0.25) -- inferred equivalent call
			else
				fx.ring.Visible = false
			end

			if fx.glinted then
				fx.glint.ImageTransparency = v21 < v11[1] and 0 or v21 < v11[2] and 0.35 or v21 < v11[3] and 0.7 or 1
			end

			local v25

			if not fx.glinted then
				if v21 < v10[1] then
					v25 = 0.25
				elseif v21 < v10[2] then
					v25 = 0.5
				else
					v25 = if v21 < v10[3] then 0.75 else nil
				end
			end

			fx.flash.Visible = v25 ~= nil

			if v25 then
				if fx.flash:IsA("ImageLabel") then
					fx.flash.ImageTransparency = v25
				else
					fx.flash.BackgroundTransparency = v25
				end
			end

			if fx.text.Text == "" or not (v21 < 0.6) then
				fx.text.Visible = false
			else
				local v26 = math.floor(30 * v21 / 0.6 / PixelUi.ART_SCALE) * PixelUi.ART_SCALE
				fx.text.Position = UDim2.new(0.5, 0, 0, (self.pixel and 52 or 44) - v26)
				local v27 = 0.6 - v21
				fx.text.TextTransparency = v27 > 0.25 and 0 or v27 > 0.12 and 0.4 or 0.7
				fx.text.Visible = true
			end

			v22 = v21 >= 0.6
		else
			local v23 = 0

			for _, v24 in v12 do
				if v21 < v24[1] then
					v23 = v24[2]
					break
				end
			end

			k.button.Position = UDim2.new(0.5, v23, 0.5, 0)
			local v24

			if v21 < v13[1] then
				v24 = 0
			elseif v21 < v13[2] then
				v24 = 0.34
			else
				v24 = if v21 < v13[3] then 0.67 else nil
			end

			if v24 then
				setOutline(fx.edge, color.danger, v24) -- inferred equivalent call
			else
				fx.edge.Visible = false
			end

			v22 = v13[3] <= v21
		end

		if not v22 then
			continue
		end

		self.tileFx[k] = nil
		fx.ring.Size = UDim2.new(1, PixelUi.ART_SCALE * 2, 1, PixelUi.ART_SCALE * 2)
		fx.text.Position = UDim2.new(0.5, 0, 0, self.pixel and 52 or 44)
		local edge = fx.edge
		local ring = fx.ring
		local flash = fx.flash
		local text = fx.text
		edge.Visible = false
		ring.Visible = false
		flash.Visible = false
		text.Visible = false
		fx.glint.ImageTransparency = 1
		k.button.Position = UDim2.fromScale(0.5, 0.5)
	end
end

function Hud:createDashTile(parent, onActivated)
	local pixel = self.pixel
	local v21 = Create("Frame", {
		Name = "DashTile",
		Size = UDim2.fromOffset(v3, 70),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		Parent = parent
	})

	local scale = Create("UIScale", { Parent = v21 })
	local panel = Kit.panel({
		Size = UDim2.fromScale(1, 1),
		Radius = Style.radius.medium,
		Parent = v21
	})
	local keyBadge = Kit.keyBadge
	local v22 = {
		Position = UDim2.fromOffset(6, 6),
		Size = 0,
		TextSize = 0,
		ZIndex = 3,
		Parent = 0
	}
	local size

	if pixel then
		size = UDim2.fromOffset(62, 30)
	else
		size = UDim2.fromOffset(48, 24)
	end

	v22.Size = size
	v22.TextSize = v20 and 19 or 15

	v22.Parent = panel
	keyBadge("Shift", v22, PAD_FOR_KEY.Shift)
	local icon = Kit.icon(Kit.hasIcon("uiDash") and "uiDash" or "skip", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(40, 40),
		ZIndex = 2,
		Parent = panel
	})

	Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -6),
		Size = UDim2.new(1, -60, 0, pixel and 26 or 22),
		FontFace = font.heavy,
		Text = "DASH",
		TextSize = v20 and 19 or 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 11,
		ZIndex = 2,
		Parent = panel
	})

	local function sheet(color15: Color3, p: number, zIndex: number, parent2)
		if pixel then
			return PixelUi.image("ui_card", {
				Size = UDim2.fromOffset(v3, 70),
				ImageColor3 = color15,
				ImageTransparency = p,
				ZIndex = zIndex,
				Parent = parent2
			})
		end

		return Create("Frame", {
			Size = UDim2.fromOffset(v3, 70),
			BackgroundColor3 = color15,
			BackgroundTransparency = p,
			BorderSizePixel = 0,
			ZIndex = zIndex,
			Parent = parent2
		}, { Create("UICorner", { CornerRadius = Style.radius.medium }) })
	end

	local v23 = Create("Frame", {
		Name = "Cooldown",
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
		Visible = false,
		Parent = v21
	})

	sheet(color.overlay, 0.4, 5, v23)
	local edge = Create("Frame", {
		Name = "Edge",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = color2,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = v23
	})

	local pop = sheet(color2, 1, 6, v21)

	if onActivated then
		local create = Create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 7,
			Parent = v21
		})

		create.Activated:Connect(onActivated)
		TouchTap.bind(create, onActivated, "Dash")
	end

	return {
		root = v21,
		scale = scale,
		icon = icon,
		cover = v23,
		edge = edge,
		pop = pop,
		shown = 1,
		usable = true,
		popUntil = nil
	}
end

local color15 = Color3.fromRGB(90, 235, 100)
local color16 = Color3.fromRGB(165, 170, 186)
function Hud:createAutoFireTile(parent, onActivated)
	local pixel = self.pixel
	local touch = Kit.isTouch()
	local v21 = Create("Frame", {
		Name = "AutoFireTile",
		Size = UDim2.fromOffset(v3, 70),
		BackgroundTransparency = 1,
		LayoutOrder = 5,
		Parent = parent
	})

	local scale = Create("UIScale", { Parent = v21 })
	local panel = Kit.panel({
		Size = UDim2.fromScale(1, 1),
		Radius = Style.radius.medium,
		Parent = v21
	})
	local rim = Create("UIStroke", {
		Color = color15,
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = v21
	})
	local v22

	if touch then
		v22 = 0
	else
		local keyBadge = Kit.keyBadge
		local v23 = {
			Position = UDim2.fromOffset(6, 6),
			Size = 0,
			TextSize = 0,
			ZIndex = 3,
			Parent = 0
		}
		local size

		if pixel then
			size = UDim2.fromOffset(30, 30)
		else
			size = UDim2.fromOffset(24, 24)
		end

		v23.Size = size
		v23.TextSize = v20 and 19 or 15

		v23.Parent = panel
		keyBadge("X", v23, Enum.KeyCode.ButtonR3)
		v22 = pixel and 44 or 36
	end

	local icon = Kit.icon("uiFire", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(40, 40),
		ZIndex = 2,
		Parent = panel
	})

	local state = Kit.label({
		Position = UDim2.fromOffset(v22 + 8, 6),
		Size = UDim2.new(1, -(v22 + 60), 0, pixel and 30 or 24),
		FontFace = font.display,
		Text = "OFF",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 12,
		Outline = 2,
		ZIndex = 2,
		Parent = panel
	})

	Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -6),
		Size = UDim2.new(1, -60, 0, pixel and 26 or 22),
		FontFace = font.heavy,
		Text = "AUTO FIRE",
		TextSize = v20 and 19 or 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 11,
		ZIndex = 2,
		Parent = panel
	})

	if onActivated then
		local create = Create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 7,
			Parent = v21
		})

		create.Activated:Connect(onActivated)
		TouchTap.bind(create, onActivated, "Auto")
	end

	local autoFireTile = {
		root = v21,
		scale = scale,
		rim = rim,
		icon = icon,
		state = state,
		on = nil
	}
	local function refresh()
		local v23 = Settings.get("autoFire") >= 0.5

		if v23 == autoFireTile.on then
			return
		end

		local v24 = autoFireTile.on == nil
		autoFireTile.on = v23
		state.Text = v23 and "ON" or "OFF"
		local textColor = if v23 then color15 else color16
		state.TextColor3 = textColor
		rim.Enabled = v23
		local imageColor = if v23 then color15 else color16
		icon.ImageColor3 = imageColor

		if not v24 then
			scale.Scale = 1.1
			Kit.tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
	refresh()
	local changedConnection = Settings.changed:Connect(refresh)
	v21.Destroying:Connect(function()
		changedConnection:Disconnect()
	end)
	return autoFireTile
end

function Hud:fitSkills()
	local skillColumn = self.skillColumn
	local uiScale = self.root:FindFirstChildOfClass("UIScale")

	if not (Kit.isTouch() and skillColumn and uiScale and uiScale.Scale > 0 and self.root.AbsoluteSize.Y > 0) then
		return
	end

	local textLabel = skillColumn:FindFirstChildWhichIsA("TextLabel")
	local v21 = (not textLabel or phone) and 0 or textLabel.Size.Y.Offset + 10
	local v22 = #self.gearTiles * (v4 + 10) + 70
	local v23 = self.root.AbsoluteSize.Y / uiScale.Scale - 6 - skillColumn.Position.Y.Offset
	local v24 = v23 < v21 + v22

	if textLabel and not phone then
		textLabel.Visible = not v24
	end

	local scale = not v24 and 1 or math.clamp(v23 / v22, 0.8, 1)

	if math.abs(self.skillScale.Scale - scale) > 0.001 then
		self.skillScale.Scale = scale
		Kit.unstickText(skillColumn)
	end
end

function Hud.setAutoFireShown(p, visible: boolean)
	local autoFireTile = p.autoFireTile

	if autoFireTile and autoFireTile.root.Visible ~= visible then
		autoFireTile.root.Visible = visible
	end
end

function Hud.setDash(data, p: number, flag: boolean, flag2: boolean)
	local dashTile = data.dashTile
	local visible = not flag2

	if dashTile.root.Visible ~= visible then
		dashTile.root.Visible = visible
	end

	if not visible then
		return
	end

	local shown = not flag and 0 or math.floor(p * 40) / 40

	if shown ~= dashTile.shown then
		if shown >= 1 then
			dashTile.popUntil = data.time + 0.25
			dashTile.scale.Scale = 1.1
			Kit.tween(dashTile.scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end

		dashTile.shown = shown
		dashTile.cover.Size = UDim2.fromScale(1, 1 - shown)
		dashTile.cover.Visible = shown < 1
	end

	if flag ~= dashTile.usable then
		dashTile.usable = flag
		dashTile.edge.Visible = flag
	end

	if dashTile.popUntil then
		local v21 = dashTile.popUntil - data.time
		local v22 = not (v21 > 0) and 1 or 0.35 + 0.65 * (1 - v21 / 0.25)

		if data.pixel then
			dashTile.pop.ImageTransparency = v22
		else
			dashTile.pop.BackgroundTransparency = v22
		end

		if v21 <= 0 then
			dashTile.popUntil = nil
		end
	end
end

function Hud:setBoosts(boosts: number)
	local boostTile = self.boostTile
	local v21 = boosts ~= self.boosts
	self.boosts = boosts
	boostTile.count.Text = `×{boosts}`
	local visible

	if boosts > 0 then
		visible = not (self.tutorial or self.rescue)
	else
		visible = false
	end

	if boostTile.root.Visible ~= visible then
		boostTile.root.Visible = visible
		self:fitLeft()
	end

	if v21 and visible then
		boostTile.scale.Scale = 1.12
		Kit.tween(boostTile.scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

function Hud:noteBoostUse()
	local button = self.boostTile.button

	if self.boostTile.root.Visible then
		self.boostFrom = button.AbsolutePosition + button.AbsoluteSize / 2
	end
end

function Hud:flyBoost(p: number)
	local button = self.boostTile.button
	local boostFrom = self.boostFrom or button.AbsolutePosition + button.AbsoluteSize / 2
	self.boostFrom = nil
	self:flyDiamonds(p, boostFrom)
end

function Hud:flyDiamonds(p: number, vector2_3: Vector2)
	local root = self.root
	local uiScale = root:FindFirstChildOfClass("UIScale")
	local v21 = not (uiScale and uiScale.Scale > 0) and 1 or uiScale.Scale
	local icon = self.wallet.icon
	local v22 = icon.AbsolutePosition + icon.AbsoluteSize / 2
	local absolutePosition = root.AbsolutePosition
	local v23 = (vector2_3 - absolutePosition) / v21
	local v24 = (v22 - absolutePosition) / v21
	local textSize = phone and 40 or 30
	local parent = Create("Frame", {
		Name = "BoostFly",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v23.X, v23.Y),
		Size = UDim2.fromOffset(textSize * 6, textSize + 10),
		BackgroundTransparency = 1,
		ZIndex = 30,
		Parent = root
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local create = Create("UIScale", { Scale = 0.6, Parent = parent })
	Kit.icon("diamond", {
		Size = UDim2.fromOffset(textSize, textSize),
		LayoutOrder = 1,
		ZIndex = 30,
		Parent = parent
	})

	Kit.label({
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, textSize + 6),
		FontFace = font.display,
		Text = `+{withCommas(p)}`,
		TextSize = textSize,
		TextColor3 = color.diamond,
		Outline = 2.5,
		LayoutOrder = 2,
		ZIndex = 30,
		Parent = parent
	})

	Kit.tween(create, 0.3, { Scale = 1.15 }, Enum.EasingStyle.Back)
	Kit.tween(parent, 0.35, {
		Position = UDim2.fromOffset(v23.X, v23.Y - 70)
	}, Enum.EasingStyle.Back)
	task.delay(0.55, function()
		if not parent.Parent then
			return
		end

		Kit.tween(create, 0.4, { Scale = 0.5 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Kit.tween(
			parent,
			0.4,
			{ Position = UDim2.fromOffset(v24.X, v24.Y) },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.In
		)

		task.delay(0.4, function()
			parent:Destroy()
			self.popTimer = 0.18
			self.popping = true
		end)
	end)
end

function Hud:glowBoostTile()
	if not self.boostTile.root.Visible then
		return
	end

	if self.boostGlow then
		self.boostGlow.destroy()
	end

	self.boostGlow = GuideCard.highlight(self.boostTile.root, nil, "right", nil, nil, self.phone)
	self.boostGlowUntil = self.time + 3
end

function Hud:leftSpan(p: number)
	local uiScale = self.root:FindFirstChildOfClass("UIScale")
	local v21 = not (uiScale and uiScale.Scale > 0) and 0 or self.root.AbsoluteSize.Y / uiScale.Scale
	local count = 0

	for _ in self.rows do
		count += 1
	end

	local v22 = (not (count > 0) and 0 or count * v2 + (count - 1) * 6 + 14) + 24 + (v4 + 10) * p

	if v21 > 0 then
		return v22, v21 - 16 - 60 - 8
	end

	return v22, 0
end

function Hud:fitLeft()
	local boostTile = self.boostTile

	if not boostTile then
		return
	end

	if self.touchBuy then
		local v21 = self.leftColumn.Position.Y.Offset + v4 * 3 + 20
		local _, v22 = self:leftSpan(3)
		local v23

		if v22 > 0 then
			v23 = v22 < v21
		else
			v23 = false
		end

		self.wallet.root.Position = UDim2.new(0, not v23 and 16 or v3 + 16 + 16, 1, -16)
	else
		local v21

		if boostTile.root.Visible then
			local leftSpan, v22 = self:leftSpan(3)

			if v22 > 0 then
				v21 = v22 < self.leftColumn.Position.Y.Offset + leftSpan
			else
				v21 = false
			end
		else
			v21 = false
		end

		local root = boostTile.root
		local parent = if v21 then self.healthRow else self.buyColumn
		root.Parent = parent
		boostTile.root.LayoutOrder = v21 and 2 or 3
		local v22 = boostTile.root.Visible and not v21 and 3 or 2
		self.buyColumn.Size = UDim2.fromOffset(v3, (v4 + 10) * v22 + 24)
	end
end

function Hud:setLocks(locks)
	self.locks = locks
	applyLock(self.healthTile, locks ~= nil and locks.Health == true) -- inferred equivalent call
	applyLock(self.gunTile, locks ~= nil and locks.Gun == true) -- inferred equivalent call

	for k, gearTile in self.gearTiles do
		applyLock(gearTile, locks ~= nil and locks[k] == true) -- inferred equivalent call
	end
end

function Hud:addBuff(p: string, p2: number, flag: boolean?, p3: string?)
	local v21 = Gear[p3 or p]

	if v21 then
		p3 = v21.icon
	elseif not (p3 and Kit.hasIcon(p3)) then
		p3 = nil
	end

	if not p3 then
		return
	end

	local v22 = self.buffs[p]

	if not v22 then
		local v23 = Create("Frame", {
			Size = UDim2.fromOffset(40, 60),
			BackgroundTransparency = 1,
			Parent = self.buffRow
		})

		local panel = Kit.panel({
			Size = UDim2.fromOffset(40, 40),
			Radius = Style.radius.small,
			Parent = v23
		})

		if self.pixel then
			PixelUi.image("ui_card_edge", {
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = color.clear,
				ZIndex = 0,
				Parent = panel
			})
		else
			local uiStroke = panel:FindFirstChildOfClass("UIStroke")
			uiStroke.Color = color.clear
		end

		Kit.icon(p3, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(32, 32),
			Parent = panel
		})

		v22 = {
			chip = v23,
			label = Kit.label({
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1, 16, 0, 20),
				FontFace = font.display,
				TextSize = v20 and 19 or 18,
				TextColor3 = color.clear,
				Text = "",
				Outline = 2,
				Parent = v23
			})
		}
		self.buffs[p] = v22
	end

	self.buffOrder += 1
	v22.chip.LayoutOrder = self.buffOrder
	v22.chip.Visible = true
	v22.zone = flag == true
	v22.untilTime = flag and 1e999 or self.matchView.time + p2

	if flag then
		v22.label.Text = ""
	end
end

function Hud.removeBuff(p, p2: string)
	local buff = p.buffs[p2]

	if buff then
		buff.chip.Visible = false
	end
end

function Hud:updateBuffs()
	local time = self.matchView.time

	for _, buff in self.buffs do
		if not buff.chip.Visible or buff.zone then
			continue
		end

		local v21 = buff.untilTime - time

		if v21 <= 0 then
			buff.chip.Visible = false
		else
			local labelKey = secondsKey(v21) -- inferred equivalent call

			if buff.labelKey ~= labelKey then
				buff.labelKey = labelKey
				local label = buff.label
				label.Text = `{secondsText(v21)}s` -- inferred equivalent call
			end
		end
	end
end

local color17 = Color3.fromRGB(255, 214, 92)

local color18 = Color3.fromRGB(255, 214, 92)
local color19 = Color3.fromRGB(46, 42, 62)
function Hud:chargeWidgets(state, max: number)
	if state.charge and state.charge.max == max then
		return state.charge
	end

	if state.charge then
		state.charge.pips:Destroy()
		state.charge.bar:Destroy()
	end

	local v21 = Create("Frame", {
		Name = "ChargePips",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -9, 0, 10),
		Size = UDim2.fromOffset(max * 12 + (max - 1) * 5, 12),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = state.button
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local list = {}

	for i = 1, max do
		list[i] = Create("Frame", {
			LayoutOrder = i,
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = color18,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = v21
		}, { Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })
	end

	local v22 = Create("Frame", {
		Name = "ChargeBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, state.icon.Position.Y.Offset + math.floor(state.icon.Size.Y.Offset / 2) + 2),
		Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = color19,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = state.button
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	state.charge = {
		max = max,
		pips = v21,
		list = list,
		bar = v22,
		fill = Create("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = color18,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = v22
		}),
		count = -1
	}
	return state.charge
end

function Hud:updateGearTimers()
	local matchView = self.matchView
	local time = matchView.time

	for k, gearId in self.gearIds do
		local v21 = Gear[gearId]

		if Shop.isPlaced(v21) then
			continue
		end

		local gearTile = self.gearTiles[k]

		if v21.kind == "Drone" or v21.kind == "Raise" or v21.kind == "Abomination" then
			local v22 = matchView:summonCount(v21.kind) > 0

			if gearTile.timerKey ~= 0 then
				gearTile.timerKey = 0
				gearTile.timer.Text = ""
			end

			setTileActive(gearTile, v22)
		elseif v21.followFree then
			local v22 = matchView:gearDefFor(matchView.slot, gearId) or v21
			local count = #(v22.steps or v21.steps)
			local v23 = (v22.comboWindow or v21.comboWindow) - 0.15
			local brawlStep = matchView.brawlStep or 0
			local v24 = not matchView.brawlAt and 0 or v23 - (time - matchView.brawlAt)
			local visible

			if v24 > 0 and brawlStep > 0 then
				visible = brawlStep < count
			else
				visible = false
			end

			local chargeWidgets = self:chargeWidgets(gearTile, (math.max(1, count)))
			local count2 = not visible and 0 or brawlStep

			if chargeWidgets.count ~= count2 then
				chargeWidgets.count = count2

				for k2, item in chargeWidgets.list do
					local backgroundColor

					if k2 <= count2 then
						backgroundColor = color18
					else
						backgroundColor = color19
					end

					item.BackgroundColor3 = backgroundColor
				end
			end

			if chargeWidgets.pips.Visible ~= visible then
				chargeWidgets.pips.Visible = visible
			end

			if chargeWidgets.bar.Visible ~= visible then
				chargeWidgets.bar.Visible = visible
			end

			local v25

			if visible then
				if v24 < 0.5 then
					v25 = math.floor(time * 10) % 2 == 1
				else
					v25 = false
				end
			else
				v25 = visible
			end

			if visible then
				chargeWidgets.fill.Size = UDim2.fromScale(math.clamp(v24 / v23, 0, 1), 1)
				chargeWidgets.fill.BackgroundTransparency = v25 and 0.7 or 0
			end

			setTileActive(gearTile, visible and not v25, color17)

			if gearTile.activeFill.Visible then
				gearTile.activeFill.Visible = false
			end

			if gearTile.timerKey ~= 0 then
				gearTile.timerKey = 0
				gearTile.timer.Text = ""
			end
		elseif v21.charges then
			local chargeState, v22, v23 = matchView:chargeState(gearId)
			local chargeWidgets = self:chargeWidgets(gearTile, (math.max(1, v23)))

			if chargeWidgets.count ~= chargeState then
				chargeWidgets.count = chargeState

				for k2, item in chargeWidgets.list do
					local backgroundColor

					if k2 <= chargeState then
						backgroundColor = color18
					else
						backgroundColor = color19
					end

					item.BackgroundColor3 = backgroundColor
				end
			end

			local v24 = matchView.gearCharges and matchView.gearCharges[gearId]
			local chargeTime = v24 and v24.chargeTime or v21.chargeTime or 3
			local visible = v22 ~= nil

			if chargeWidgets.bar.Visible ~= visible then
				chargeWidgets.bar.Visible = visible
			end

			if visible then
				chargeWidgets.fill.Size = UDim2.fromScale(math.clamp(1 - v22 / chargeTime, 0, 1), 1)
			end

			local v25 = chargeState <= 0
			local timerKey

			if v25 and v22 then
				timerKey = secondsKey(v22) -- inferred equivalent call
			else
				timerKey = 0
			end

			if gearTile.timerKey ~= timerKey or gearTile.timerShowsActive ~= false then
				gearTile.timerKey = timerKey
				gearTile.timerShowsActive = false
				local timer = gearTile.timer
				local text

				if v25 and v22 then
					text = secondsText(v22) -- inferred equivalent call
				else
					text = ""
				end

				timer.Text = text
				gearTile.timer.TextColor3 = color.text
			end

			if gearTile.activeFill.Visible then
				gearTile.activeFill.Visible = false
			end

			local _clear = color.clear
			local edge = gearTile.edge

			if edge then
				if edge.Visible ~= false then
					edge.Visible = false
				end
			elseif gearTile.strokeOn ~= false then
				gearTile.strokeOn = false
				gearTile.stroke.Color = color.panelEdge
				gearTile.stroke.Thickness = 2
			end
		else
			local gearTimer = matchView.gearTimers[gearId]
			local v22

			if matchView.gearNow then
				v22 = matchView:gearNow()
			else
				v22 = time
			end

			local v23 = not gearTimer and 0 or math.max(0, gearTimer.activeUntil - v22)
			local v24 = not gearTimer and 0 or math.max(0, gearTimer.readyAt - v22)
			local v25 = not (gearTimer and gearTimer.duration > 0) and 0 or math.clamp(v23 / gearTimer.duration, 0, 1)
			local visible = v23 > 0
			local v26 = v21.kind == "Buff" or v21.kind == "Mech"
			local v27 = v24 > 0.05
			local timerShowsActive = visible and (v26 or not v27)

			if gearTile.activeFill.Visible ~= visible then
				gearTile.activeFill.Visible = visible
			end

			if visible then
				gearTile.activeFill.Size = UDim2.fromScale(1, v25)
			end

			local buffActive = visible and v26

			if gearTile.buffActive ~= buffActive then
				gearTile.buffActive = buffActive
				gearTile.dim.Visible = not (gearTile.usable or buffActive)
			end

			setTileActive(gearTile, visible)

			if timerShowsActive then
				v24 = v23
			elseif not v27 then
				v24 = nil
			end

			local timerKey

			if v24 then
				timerKey = secondsKey(v24) -- inferred equivalent call
			else
				timerKey = 0
			end

			if gearTile.timerKey ~= timerKey or gearTile.timerShowsActive ~= timerShowsActive then
				gearTile.timerKey = timerKey
				gearTile.timerShowsActive = timerShowsActive
				local timer = gearTile.timer
				local text

				if v24 then
					text = secondsText(v24) -- inferred equivalent call
				else
					text = ""
				end

				timer.Text = text
				local timer2 = gearTile.timer
				local textColor

				if timerShowsActive then
					textColor = color.clear
				else
					textColor = color.text
				end

				timer2.TextColor3 = textColor
			end
		end
	end
end

function Hud:setBunkerPrompt(bunkerMode: string?, bunkerKeyHint: string?)
	if bunkerMode == self.bunkerMode and bunkerKeyHint == self.bunkerKeyHint then
		return
	end

	self.bunkerMode = bunkerMode
	self.bunkerKeyHint = bunkerKeyHint
	local bunkerButton = self.bunkerButton
	bunkerButton.root.Visible = bunkerMode ~= nil

	if bunkerMode then
		local v21 = bunkerMode == "exit" and "Exit Bunker" or "Enter Bunker"
		local setText = bunkerButton.setText

		if bunkerKeyHint == "key" then
			v21 = `[F]  {v21}`
		end

		setText(v21)

		local image = bunkerKeyHint ~= "pad" and "" or InputMode.image(InputMode.PAD.bunker)

		if image == "" and self.bunkerGlow then
			bunkerButton.setIcon("bunker")
		else
			bunkerButton.icon.Image = image
			bunkerButton.icon.ImageRectSize = Vector2.zero
			bunkerButton.icon.ImageRectOffset = Vector2.zero
			bunkerButton.icon.Visible = image ~= ""
		end

		if self.bunkerGlow then
			bunkerButton.setKind(bunkerMode == "exit" and "danger" or "primary")
			self.bunkerGlow.setVisible(bunkerMode ~= "exit")
		else
			bunkerButton.setKind(bunkerMode == "exit" and "accent" or "secondary")
		end
	end
end

function Hud:setCardWindow(cardWave: number?, cardLimit: number?)
	self.cardWave = cardWave
	self.cardLimit = cardLimit
	self.headPhase = nil

	if cardWave then
		self.bannerStart = nil
	end

	if not self.cardZ then
		self.cardZ = { self.wavePanel.ZIndex, self.skipButton.root.ZIndex, self.buildRow.ZIndex }
	end

	self.wavePanel.ZIndex = cardWave and 64 or self.cardZ[1]
	self.skipButton.root.ZIndex = cardWave and 64 or self.cardZ[2]

	self.buildRow.ZIndex = cardWave and not Kit.isTouch() and 64 or self.cardZ[3]
	self:updateCardChip()
end

function Hud:setCardBuild(options)
	self.cardsOn = Cards.isEnabled(RunService:IsStudio())
	local v21 = {}

	for k, level in options or {} do
		local card = Cards.byId[k]

		if card and level > 0 then
			table.insert(v21, { card = card, level = level })
		end
	end

	table.sort(v21, function(a, b): boolean
		local v22 = v19[a.card.rarity] or 0
		local v23 = v19[b.card.rarity] or 0

		if v22 == v23 then
			return a.card.id < b.card.id
		end

		return v23 < v22
	end)

	local v22 = {}

	for _, v23 in v21 do
		table.insert(v22, `{v23.card.id}{v23.level}`)
	end

	local joined = table.concat(v22, ",")

	if joined == self.buildKey then
		return
	end

	self.buildKey = joined
	self.buildTiles = {}

	for _, guiObject in self.buildRow:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	for k, v23 in v21 do
		if (#v21 > 12 and 11 or 12) < k then
			Kit.label({
				LayoutOrder = k,
				Size = UDim2.fromOffset(38, 38),
				FontFace = font.display,
				TextSize = v20 and 19 or 18,
				Text = `+{#v21 - k + 1}`,
				Outline = 2,
				Parent = self.buildRow
			})
			break
		end

		local colors = v18[v23.card.rarity] or v18.Common
		local image = PixelUi.image("ui_card_tint", {
			Name = v23.card.id,
			LayoutOrder = k,
			Size = UDim2.fromOffset(38, 38),
			ImageColor3 = colors.fill,
			Parent = self.buildRow
		})

		local image2 = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = colors.edge,
			ZIndex = 2,
			Parent = image
		})

		local icon = Kit.icon
		local v24

		if Kit.hasIcon(v23.card.icon) then
			v24 = v23.card.icon
		else
			v24 = v23.card.fallback
		end

		icon(v24, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(32, 32),
			ZIndex = 3,
			Parent = image
		})

		if colors.rainbow then
			Create("UIGradient", { Color = colorSequence, Rotation = 45, Parent = image2 })
		end

		local v25 = { tile = image, edge = image2, colors = colors }

		if v23.card.id == "Momentum" then
			v25.bonus = Kit.label({
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 0, -2),
				Size = UDim2.fromOffset(62, 20),
				FontFace = font.display,
				TextSize = v20 and 19 or 17,
				TextColor3 = color.wave,
				Text = "",
				Outline = 2,
				ZIndex = 5,
				Parent = image
			})
		end

		self.buildTiles[v23.card.id] = v25

		if v23.card.max > 1 then
			Kit.label({
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, 2, 1, 4),
				Size = UDim2.fromOffset(20, 20),
				FontFace = font.display,
				TextSize = v20 and 19 or 16,
				Text = tostring(v23.level),
				Outline = 2,
				ZIndex = 4,
				Parent = image
			})
		end
	end

	local buildRow = self.buildRow
	buildRow.Visible = #v21 > 0 and not (self.tutorial or self.rescue)
	self.liveShown = nil
	self:setMomentum(self.momentumCombo or 0)
end

function Hud:setMomentum(momentumCombo: number)
	self.momentumCombo = momentumCombo
	local momentum = self.buildTiles and self.buildTiles.Momentum
	local momentum2 = self.matchView.cardLevels and self.matchView.cardLevels.Momentum

	if not (momentum and momentum.bonus and momentum2) then
		return
	end

	local effect = Cards.byId.Momentum.effect
	local v21 = math.min(Cards.value(effect.max, momentum2), math.floor(momentumCombo / effect.per) * effect.step)
	local text = not (v21 > 0) and "" or `+{math.floor(v21 * 100 + 0.5)}%`

	if momentum.bonus.Text ~= text then
		momentum.bonus.Text = text
	end
end

local v21 = {
	{ id = "Adrenaline", flag = "adrenalineOn", color = color.deny },
	{ id = "Overdrive", flag = "overdriveOn", color = color.wave }
}

function Hud:updateAdrenaline()
	if not self.buildTiles then
		return
	end

	self.liveShown = self.liveShown or {}

	for _, v22 in v21 do
		local buildTile = self.buildTiles[v22.id]

		if not buildTile then
			continue
		end

		local v23 = self.matchView[v22.flag] == true

		if v23 then
			local v24 = math.sin(self.time * 9) * 0.5 + 0.5
			buildTile.edge.ImageColor3 = buildTile.colors.edge:Lerp(v22.color, v24);
			(buildTile.tile:FindFirstChild("Pop") or Create("UIScale", {
				Name = "Pop",
				Parent = buildTile.tile
			})).Scale = v24 * 0.12 + 1
		elseif self.liveShown[v22.id] then
			buildTile.edge.ImageColor3 = buildTile.colors.edge
			local pop = buildTile.tile:FindFirstChild("Pop")

			if pop then
				pop.Scale = 1
			end
		end

		self.liveShown[v22.id] = v23
	end
end

function Hud.buildTileCenter(p, childName: string)
	local buildRow = p.buildRow

	if not buildRow.Visible then
		return nil, nil
	end

	local v22 = buildRow:FindFirstChild(childName) or buildRow
	local uiScale = p.root:FindFirstChildOfClass("UIScale")
	local v23 = not uiScale and 1 or uiScale.Scale
	local v24 = v22.AbsolutePosition + v22.AbsoluteSize / 2 - p.root.AbsolutePosition
	return v24.X / v23, v24.Y / v23
end

function Hud.popBuildTile(p, childName: string, flag: boolean)
	local child = p.buildRow:FindFirstChild(childName)

	if not child then
		return
	end

	local pop = child:FindFirstChild("Pop") or Create("UIScale", { Name = "Pop", Parent = child })
	pop.Scale = 1.5
	Kit.tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	local v22 = Cards.byId[childName]
	local v23 = v22 and v18[v22.rarity] or v18.Common
	local image = PixelUi.image("ui_card_edge", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ImageColor3 = v23.edge,
		ZIndex = 5,
		Parent = child
	})

	if v23.rainbow then
		Create("UIGradient", { Color = colorSequence, Rotation = 45, Parent = image })
	end

	local create = Create("UIScale", { Parent = image })
	Kit.tween(create, 0.4, { Scale = 2 })
	Kit.tween(image, 0.4, { ImageTransparency = 1 })
	task.delay(0.45, function()
		image:Destroy()
	end)

	local textLabel = flag and child:FindFirstChildWhichIsA("TextLabel")

	if textLabel then
		local create2 = Create("UIScale", { Scale = 2, Parent = textLabel })
		Kit.tween(create2, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		textLabel.TextColor3 = color.accent
		task.delay(0.6, function()
			if textLabel.Parent then
				textLabel.TextColor3 = color.text
			end
		end)
	end
end

function Hud:teamLegendary(p: number, p2: string)
	local v22 = Cards.byId[p2]

	if not v22 then
		return
	end

	local richText = v22.rarity == "Combo" or v22.combo ~= nil
	local v23 = if richText then v18.Combo else v18.Legendary
	self.teamLegends = (self.teamLegends or 0) + 1
	local v24 = self.teamLegends - 1
	local v25 = (self.waveTop or 16) + v6 + 10 + v24 * (vector2_2.Y + 8)
	local image = PixelUi.image("ui_card_tint", {
		Name = "TeamLegendary",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v25 - 40),
		Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
		ImageColor3 = v23.fill,
		ZIndex = 66,
		Parent = self.root
	})

	local image2 = PixelUi.image("ui_card_edge", {
		Size = UDim2.fromScale(1, 1),
		ImageColor3 = v23.edge,
		ZIndex = 2,
		Parent = image
	})

	if richText then
		Create("UIGradient", { Color = colorSequence, Parent = image2 })
	end

	local create = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(44, vector2_2.Y / 2),
		Size = UDim2.fromOffset(130, 130),
		BackgroundTransparency = 1,
		Image = StoreCards.SUNBURST,
		ImageColor3 = v23.edge,
		ImageTransparency = 0.45,
		ZIndex = 3,
		Parent = image
	})

	Kit.tween(create, 2.2, { Rotation = 120 })
	local icon = Kit.icon
	local v26 = if Kit.hasIcon(v22.icon) then v22.icon else v22.fallback
	icon(v26, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(44, vector2_2.Y / 2),
		Size = UDim2.fromOffset(52, 52),
		ZIndex = 4,
		Parent = image
	})

	local label = Kit.label
	local v27 = {
		Position = UDim2.fromOffset(84, 0),
		Size = UDim2.new(1, -96, 1, 0),
		FontFace = font.display,
		TextSize = 26,
		TextColor3 = 0,
		TextXAlignment = 0,
		RichText = 0,
		Text = 0,
		Outline = 2,
		Fit = 16,
		ZIndex = 4,
		Parent = 0
	}
	local textColor

	if richText then
		textColor = color.text
	else
		textColor = Color3.fromRGB(255, 226, 122)
	end

	v27.TextColor3 = textColor
	v27.TextXAlignment = Enum.TextXAlignment.Left
	v27.RichText = richText
	local text

	if richText then
		text = `{self.matchView.players:getName(p)} found a <font color="#FF6ED2">COMBO</font>: {string.upper(v22.name)}!`
	else
		text = `{self.matchView.players:getName(p)} got {string.upper(v22.name)}!`
	end

	v27.Text = text

	v27.Parent = image
	label(v27)

	local create2 = Create("UIScale", { Scale = 0.6, Parent = image })
	Kit.tween(create2, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	Kit.tween(image, 0.3, { Position = UDim2.new(0.5, 0, 0, v25) }, Enum.EasingStyle.Back)

	if Sounds.has("TeamLegendary") then
		Sounds.play("TeamLegendary", 1, 1)
	else
		Sounds.play("Buff", 1, 1.3)
	end

	task.delay(2.2, function()
		Kit.tween(image, 0.25, {
			Position = UDim2.new(0.5, 0, 0, v25 - 40),
			ImageTransparency = 1
		})
		Kit.tween(create2, 0.25, { Scale = 0.8 })
		task.delay(0.26, function()
			image:Destroy()
			self.teamLegends = math.max(0, (self.teamLegends or 1) - 1)
		end)
	end)
end

function Hud:updateCardChip()
	local phase = self.phase
	local statusWave = self.statusWave
	local visible

	if self.cardsOn == true and statusWave ~= nil and (phase == Phase.Active or phase == Phase.Intermission) then
		visible = not (self.tutorial or self.rescue or self.bossBar.Visible or self.bossSoon.Visible)
	else
		visible = false
	end

	self.cardChip.Visible = visible

	if visible then
		local v22 = (math.floor(statusWave / Cards.every) + 1) * Cards.every
		local text = v22 == statusWave + 1 and "Card next wave!" or `Next card: wave {v22}`

		if self.cardChip.Text ~= text then
			self.cardChip.Text = text
			local cardChip = self.cardChip
			local textColor

			if v22 == statusWave + 1 then
				textColor = color.wave
			else
				textColor = color.textDim
			end

			cardChip.TextColor3 = textColor
		end
	end
end

function Hud:setSquadWait(shown: number?, total: number?)
	self.squadWait = shown and total and { shown = shown, total = total } or nil
end

function Hud:setRest(restWave: number, restLength: number)
	self.restWave = restWave
	self.restLength = restLength
end

function Hud:phaseLength(p: number, p2: number, p3: number?)
	if p == Phase.Waiting then
		return self.firstDelay or Waves.firstDelay
	end

	if p == Phase.Intermission then
		if self.restWave ~= nil and self.restWave == p3 then
			return self.restLength
		end

		if self.rescue and p3 then
			return (Rescue.clearDelayOf(p3, Waves.clearDelay))
		end

		return Waves.clearDelay
	end

	if p ~= Phase.Active then
		return (math.max(p2, 1))
	end

	return if self.skipFast then Waves.fastDuration else Waves.duration
end

function Hud:setStatus(p: number, p2: number, timeLeft: number, p3: number, killsShown: number)
	if self.killsShown ~= killsShown then
		self.killsShown = killsShown
		self.killLabel.Text = tostring(killsShown)
	end

	if p ~= self.bossSoonWave or p2 ~= self.bossSoonPhase then
		self.bossSoonWave = p
		self.bossSoonPhase = p2
		self:setBossSoon(p, p2)
	end

	self.phase = p2
	self.statusWave = p
	self:updateCardChip()
	self.timeLeft = timeLeft
	local root = self.skipButton.root
	root.Visible = p2 ~= Phase.Over and not (self.tutorial or self.rescue or self.raid)

	if p2 == Phase.Cards then
		local cardLimit = self.cardLimit or Cards.limit
		self.timeBar.set(timeLeft / math.max(cardLimit - Cards.barHold, 0.01), accent)
	else
		local phaseLength = self:phaseLength(p2, timeLeft, p)
		self.timeBar.set(timeLeft / math.max(phaseLength, 0.01), info)
	end

	local raid = self.raid

	if raid then
		self:setRaidAlarmTime(timeLeft)

		if timeLeft > 0 then
			self:setRaidText(`{raid.title}  {formatTime(timeLeft)}`)
		else
			self:hideRaidTime()

			self:setRaidText(raid.title)
		end
	end

	local v22

	if raid then
		if p2 == Phase.Waiting then
			v22 = `Landing in {math.ceil(timeLeft)}s`
		elseif timeLeft > 0 then
			v22 = `{raid.sub}  ·  {formatTime(timeLeft)}`
		else
			v22 = raid.sub
		end
	elseif p2 == Phase.Cards then
		v22 = "Pick a card!"
	elseif self.rescue and p2 == Phase.Waiting then
		v22 = self.phone and "Go to the marker!" or "Walk to the glowing marker!"
	elseif self.rescue and p2 == Phase.Active then
		if self.phone then
			v22 = `{p3} left`
		else
			v22 = `{p3} zombies left`
		end
	elseif p2 == Phase.Waiting and self.squadWait then
		local squadWait = self.squadWait

		if self.phone then
			v22 = `Squad {squadWait.shown}/{squadWait.total} ready`
		else
			v22 = `Waiting for squad {squadWait.shown}/{squadWait.total}`
		end
	elseif p2 == Phase.Waiting then
		if self.phone then
			v22 = `Start in {math.ceil(timeLeft)}s`
		else
			v22 = `First wave in {math.ceil(timeLeft)}s`
		end
	elseif p2 == Phase.Intermission then
		if self.phone then
			v22 = `Next in {math.ceil(timeLeft)}s`
		else
			v22 = `Next wave in {math.ceil(timeLeft)}s`
		end
	elseif p2 == Phase.Active then
		if self.phone then
			v22 = `{p3} left  {formatTime(timeLeft)}`
		else
			v22 = `{p3} zombies left  ·  {formatTime(timeLeft)}`
		end
	else
		v22 = self.rescue and "You survived!" or "Wiped out"
	end

	if self.subShown ~= v22 then
		self.subShown = v22
		self.subLabel.Text = v22
	end

	if p2 == self.headPhase and p == self.headWave then
		return
	end

	self.headPhase = p2
	self.headWave = p

	if raid then
		self.waveLabel.Text = raid.title
		self.waveLabel.FontFace = font.display
		self.waveLabel.TextColor3 = color.wave
		Kit.setIcon(self.waveIcon, p2 == Phase.Waiting and "clock" or "skull")
	elseif p2 == Phase.Cards then
		self.waveLabel.Text = `WAVE {self.cardWave or p}`
		self.waveLabel.FontFace = font.display
		self.waveLabel.TextColor3 = color.wave
		Kit.setIcon(self.waveIcon, "star")
	elseif p2 == Phase.Waiting then
		self.waveLabel.Text = "Get ready"
		self.waveLabel.FontFace = font.heavy
		self.waveLabel.TextColor3 = color.text
		Kit.setIcon(self.waveIcon, "clock")
	elseif p2 == Phase.Intermission or self.rescue and p2 == Phase.Over then
		self.waveLabel.Text = `WAVE {p} CLEAR`
		self.waveLabel.FontFace = font.heavy
		self.waveLabel.TextColor3 = color.clear
		Kit.setIcon(self.waveIcon, "check")
	elseif p2 == Phase.Active then
		self.waveLabel.Text = self.trial and "CLASS TRIAL"
			or self.rescue and p == Rescue.finalWave and "FINAL WAVE"
			or `WAVE {p}`
		self.waveLabel.FontFace = font.display

		local waveTheme = self.waveTheme
		local v23 = waveTheme and `theme_{waveTheme}`
		local waveLabel = self.waveLabel
		local textColor

		if waveTheme then
			textColor = self.waveThemeColor or color.wave
		else
			textColor = color.wave
		end

		waveLabel.TextColor3 = textColor
		Kit.setIcon(self.waveIcon, not (v23 and Kit.hasIcon(v23)) and "zombie" or v23)
	else
		self.waveLabel.Text = `WAVE {p}`
		self.waveLabel.FontFace = font.display
		self.waveLabel.TextColor3 = color.deny
		Kit.setIcon(self.waveIcon, "skull")
	end
end

function Hud:setWaveTheme(waveTheme: string?, waveThemeColor: Color3?)
	if waveTheme == self.waveTheme and waveThemeColor == self.waveThemeColor then
		return
	end

	self.waveTheme = waveTheme
	self.waveThemeColor = waveThemeColor
	self.headPhase = nil
end

function Hud:setTutorial(flag: boolean)
	self.tutorial = flag
	self.wavePanel.Visible = not flag
	self.skipButton.root.Visible = not flag

	if self.wallet.plus then
		self.wallet.plus.root.Visible = not flag
	end

	self:setBoosts(self.boosts)

	if flag then
		self.bossSoon.Visible = false
	end

	self.tutorialBoss = flag
	self.bossBar.Position = UDim2.new(0.5, 0, 0, flag and 184 or (self.waveTop or 16) + v6 + 18)
end

local v22 = nil
function Hud:setRaid(title: string, sub: string)
	self.raid = { title = title, sub = sub }

	if self.raidTime then
		self.raidTime.total = 0
	end

	self.skipButton.root.Visible = false
	self.bossSoon.Visible = false
	self.wavePanel.Visible = false
	self.bossBar.Visible = false
	self.headPhase = nil
	self.subShown = nil

	if not self.raidHead then
		self:createRaidWidgets()
	end

	self:setRaidAlarm(v22[title])
end

local color20 = Color3.fromRGB(70, 170, 240)

local v23 = {
	Color3.fromRGB(132, 50, 214),
	Color3.fromRGB(32, 104, 230),
	Color3.fromRGB(28, 168, 66),
	Color3.fromRGB(226, 172, 18),
	Color3.fromRGB(230, 106, 20)
}

local color21 = Color3.fromRGB(208, 26, 40)

local color22 = Color3.fromRGB(240, 40, 52)
local color23 = Color3.fromRGB(34, 30, 46)

local color24 = Color3.fromRGB(255, 230, 128)

local color25 = Color3.fromRGB(255, 122, 122)
local color26 = Color3.fromRGB(110, 235, 245)

local function raidLineColor(lines: number, p: number) -- 2 equivalent calls inferred from this helper
	if p <= 0 then
		return color23
	end

	if p <= 3 then
		return color21
	end

	return v23[(lines - p) % #v23 + 1]
end

function Hud:createRaidWidgets()
	local create = Create("UIScale", { Scale = 1 })
	local parent = Create("Frame", {
		Name = "RaidTop",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.fromOffset(630, 40),
		BackgroundTransparency = 1,
		Parent = self.root
	}, { create })

	local function place()
		local uiScale = self.root:FindFirstChildOfClass("UIScale")
		local v24 = not (uiScale and uiScale.Scale > 0) and 1 or uiScale.Scale
		local v25 = self.root.AbsoluteSize.X / v24

		if v25 <= 0 then
			return
		end

		local scale = math.clamp(v25 * 0.56, 620, 1250) / 630
		create.Scale = scale
		parent.Position = UDim2.new(0.5, scale * 65, 0, 6)
	end
	place()
	self.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

	local raidText = Kit.label({
		Name = "RaidText",
		Size = UDim2.fromOffset(500, 46),
		Position = UDim2.fromOffset(0, -3),
		FontFace = font.display,
		TextSize = 32,
		Fit = 20,
		Text = "",
		TextColor3 = color.text,
		Outline = 2,
		Parent = parent
	})

	local raidTextPlate = Create("Frame", {
		Name = "RaidTextPlate",
		Size = UDim2.fromOffset(500, 40),
		BackgroundColor3 = color23,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 0,
		Parent = parent
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	self.raidTextPlate = raidTextPlate
	raidText:GetPropertyChangedSignal("Visible"):Connect(function()
		raidTextPlate.Visible = self.raidTextPlateOn == true and raidText.Visible
	end)
	self:createRaidKills(parent)
	self:createRaidTime(parent)

	local v24 = Create("Frame", {
		Name = "KrakenBar",
		Size = UDim2.fromOffset(500, 40),
		BackgroundColor3 = color23,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		Parent = parent
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local function piece(name: string, backgroundColor: Color3, zIndex: number) -- 4 equivalent calls inferred from this helper
		return Create("Frame", {
			Name = name,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = zIndex,
			Parent = v24
		})
	end

	local nextNode = piece("Next", color23, 1) -- inferred equivalent call
	local trail = piece("Trail", color22, 2) -- inferred equivalent call
	local v25 = piece("Fill", v23[1], 3) -- inferred equivalent call
	local shine = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = v25
	})

	local flash = piece("Flash", Color3.new(1, 1, 1), 5) -- inferred equivalent call
	flash.BackgroundTransparency = 1

	local name = Kit.label({
		Name = "BossName",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -134, 1, 0),
		FontFace = font.heavy,
		TextSize = 26,
		Fit = 14,
		Text = "THE KRAKEN",
		TextColor3 = color.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		ZIndex = 6,
		Parent = v24
	})

	local v26 = Kit.label({
		Name = "Lines",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(110, 40),
		FontFace = font.display,
		TextSize = 36,
		Fit = 20,
		Text = "",
		TextColor3 = color24,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = 3,
		ZIndex = 7,
		Visible = false,
		Parent = v24
	})

	local countScale = Create("UIScale", { Parent = v26 })
	self.raidText = raidText
	self.raidHead = {
		frame = v24,
		name = name,
		next = nextNode,
		trail = trail,
		fill = v25,
		shine = shine,
		flash = flash,
		count = v26,
		countScale = countScale,
		lines = 0,
		left = nil,
		share = 1,
		trailShare = 1,
		holdUntil = 0,
		flashLeft = 0,
		shown = false
	}

	self:createRaidMedals()
end

function Hud:setRaidBossName(text: string)
	local raidHead = self.raidHead

	if raidHead and raidHead.name and typeof(text) == "string" and text ~= "" then
		raidHead.name.Text = text
	end

	self.raidTextPlateOn = true

	if self.raidTextPlate and self.raidText then
		self.raidTextPlate.Visible = self.raidText.Visible
	end
end

function Hud:createRaidMedals()
	local root = self.wallet.root

	if not root:FindFirstChildOfClass("UIListLayout") then
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = root
		})

		self.wallet.icon.LayoutOrder = 1
		self.wallet.label.LayoutOrder = 2
		self.wallet.label.Size = UDim2.fromScale(0, 1)
		self.wallet.label.AutomaticSize = Enum.AutomaticSize.X
	end

	local v24 = Create("Frame", {
		Name = "RaidMedals",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = 10,
		Parent = root
	}, {
		Create("UIPadding", { PaddingLeft = UDim.new(0, 14) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	local icon = Kit.hasIcon("krakenMedal")
	local parent = Create("Frame", {
		Size = UDim2.fromOffset(56, 56),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = v24
	})

	local icon2 = Kit.icon
	local v25 = { Size = UDim2.fromScale(1, 1), ImageColor3 = 0, Parent = 0 }
	local imageColor

	if icon then
		imageColor = Color3.new(1, 1, 1)
	else
		imageColor = color26
	end

	v25.ImageColor3 = imageColor
	v25.Parent = parent
	local icon3 = icon2(icon and "krakenMedal" or "medalSilver", v25)

	if icon then
		icon3.Size = UDim2.fromOffset(56, 56)
		Kit.snapIcon(icon3)
	end

	local label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = 42,
		TextColor3 = color26,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0",
		Outline = 3,
		LayoutOrder = 2,
		Parent = v24
	})

	local label2 = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -4),
		Size = UDim2.fromOffset(120, 40),
		FontFace = font.display,
		TextSize = 34,
		TextColor3 = Color3.fromRGB(125, 255, 138),
		Text = "",
		Outline = 2.5,
		TextTransparency = 1,
		ZIndex = 3,
		Parent = parent
	})

	local uiStroke = label2:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Transparency = 1
	end

	self.raidMedals = {
		root = v24,
		icon = icon3,
		iconName = icon and "krakenMedal" or nil,
		label = label,
		gain = label2,
		scale = Create("UIScale", { Parent = parent }),
		shown = nil
	}
end

function Hud.setRaidMedalIcon(p, iconName: string?)
	local raidMedals = p.raidMedals

	if not raidMedals or not iconName or raidMedals.iconName == iconName or not Kit.hasIcon(iconName) then
		return
	end

	raidMedals.iconName = iconName
	Kit.setIcon(raidMedals.icon, iconName)
	raidMedals.icon.ImageColor3 = Color3.new(1, 1, 1)
	raidMedals.icon.Size = UDim2.fromOffset(56, 56)
	Kit.snapIcon(raidMedals.icon)
end

function Hud:setRaidText(text: string)
	local raidText = self.raidText

	if not raidText then
		return
	end

	if raidText.Text ~= text then
		raidText.Text = text
	end

	local visible = not (self.raidHead.shown or self.raidKills and self.raidKills.shown)

	if visible then
		local shown = self.raidAlarm and self.raidAlarm.shown
		visible = not shown
	end

	if raidText.Visible ~= visible then
		raidText.Visible = visible
	end
end

function Hud.setRaidHeadLines(p, p2: number)
	local raidHead = p.raidHead

	if raidHead then
		raidHead.lines = math.max(1, (math.floor(p2)))
	end
end

function Hud:setRaidHeadShare(value: number)
	local raidHead = self.raidHead

	if not raidHead then
		return
	end

	if raidHead.lines <= 0 then
		raidHead.lines = 200
	end

	local lines = raidHead.lines
	local v24 = math.clamp(value, 0, 1) * lines
	local left = math.max(1, (math.ceil(v24 - 1e-6)))
	local v25 = v24 <= 0 and 0 or v24 - (left - 1)

	if not raidHead.shown then
		raidHead.shown = true
		raidHead.frame.Visible = true
		raidHead.count.Visible = true
		self.raidText.Visible = false
		raidHead.left = nil
	end

	if raidHead.left == left then
		if v25 < raidHead.share and raidHead.trailShare <= raidHead.share + 0.001 then
			raidHead.holdUntil = self.time + 0.12
		end
	else
		local v26

		if raidHead.left == nil then
			v26 = false
		else
			v26 = left < raidHead.left
		end

		raidHead.left = left
		local fill = raidHead.fill
		fill.BackgroundColor3 = raidLineColor(lines, left) -- inferred equivalent call
		local nextNode = raidHead.next
		nextNode.BackgroundColor3 = raidLineColor(lines, left - 1) -- inferred equivalent call

		local trail = raidHead.trail
		local backgroundColor

		if left <= 3 then
			backgroundColor = Color3.new(1, 1, 1)
		else
			backgroundColor = color22
		end

		trail.BackgroundColor3 = backgroundColor
		raidHead.trailShare = v25
		raidHead.count.Text = `×{left}`
		local count = raidHead.count
		local textColor = if left <= 3 then color25 else color24
		count.TextColor3 = textColor

		if v26 then
			raidHead.flashLeft = 0.6
			raidHead.countScale.Scale = 1.35
			Kit.tween(raidHead.countScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end

	raidHead.share = v25
	raidHead.trailShare = math.max(raidHead.trailShare, v25)
	raidHead.fill.Size = UDim2.fromScale(v25, 1)
	raidHead.trail.Size = UDim2.fromScale(raidHead.trailShare, 1)
end

function Hud:updateRaidHead(p: number)
	local raidHead = self.raidHead

	if not (raidHead and raidHead.shown) then
		return
	end

	if raidHead.trailShare > raidHead.share and self.time >= raidHead.holdUntil then
		local v24 = raidHead.trailShare - raidHead.share
		raidHead.trailShare = math.max(raidHead.share, raidHead.trailShare - math.max(v24 * 6, 0.6) * p)
		raidHead.trail.Size = UDim2.fromScale(raidHead.trailShare, 1)
	end

	if raidHead.flashLeft > 0 then
		raidHead.flashLeft = math.max(0, raidHead.flashLeft - p * 3)
		raidHead.flash.BackgroundTransparency = 1 - raidHead.flashLeft
	end
end

function Hud:hideRaidHead()
	local raidHead = self.raidHead

	if raidHead and raidHead.shown then
		raidHead.shown = false
		raidHead.frame.Visible = false
		raidHead.count.Visible = false
		self.raidText.Visible = true
	end
end

v22 = {
	EVACUATE = {
		title = "SURVIVE!",
		color = Color3.fromRGB(255, 56, 56),
		plate = Color3.fromRGB(64, 8, 12),
		edge = Color3.fromRGB(200, 30, 36),
		count = true
	},
	["MOVE UP!"] = {
		title = "MOVE UP!",
		sub = "The door is open. Head up!",
		color = Style.color.guide,
		plate = Color3.fromRGB(8, 46, 26),
		edge = Color3.fromRGB(0, 190, 84),
		arrows = true
	},
	["BOARD THE HELI!"] = {
		title = "GET TO THE HELICOPTER!",
		sub = "Run to the green circle!",
		color = Style.color.guide,
		plate = Color3.fromRGB(8, 46, 26),
		edge = Color3.fromRGB(0, 190, 84),
		width = 500
	}
}

function Hud:createRaidAlarm()
	local parent = self.raidHead and self.raidHead.frame and self.raidHead.frame.Parent

	if not parent then
		return nil
	end

	local v24 = Create("Frame", {
		Name = "RaidAlarm",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(250, -4),
		Size = UDim2.fromOffset(330, 98),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 20,
		Parent = parent
	})

	local scale = Create("UIScale", { Parent = v24 })
	local outer = Create("UIStroke", {
		Color = color.panelEdge,
		Thickness = 4,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = v24
	})

	local create = Create("Frame", {
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 21,
		Parent = v24
	}, { Create("UIStroke", { Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })

	local label = Kit.label({
		Name = "Title",
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(1, 0, 0, 50),
		FontFace = font.display,
		TextSize = 46,
		Fit = 22,
		Outline = 3,
		ZIndex = 22,
		Parent = v24
	})

	local label2 = Kit.label({
		Name = "Count",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -20, 0, 34),
		FontFace = font.display,
		TextSize = 30,
		Fit = 18,
		Outline = 3,
		ZIndex = 22,
		Parent = v24
	})

	local countScale = Create("UIScale", { Parent = label2 })
	local label3 = Kit.label({
		Name = "Sub",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -20, 0, 28),
		FontFace = font.heavy,
		TextSize = 22,
		Fit = 16,
		TextColor3 = color.text,
		Outline = 2,
		ZIndex = 22,
		Parent = v24
	})

	local arrows = {}

	for _, v25 in { -1, 1 } do
		table.insert(arrows, (Kit.icon("play", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5 + v25 * 0.41, 0, 0, 30),
			Size = UDim2.fromOffset(32, 32),
			Rotation = -90,
			ZIndex = 22,
			Parent = v24
		})))
	end

	self.raidAlarm = {
		frame = v24,
		scale = scale,
		outer = outer,
		edge = create:FindFirstChildOfClass("UIStroke"),
		title = label,
		count = label2,
		countScale = countScale,
		sub = label3,
		arrows = arrows,
		kind = nil,
		shown = false,
		left = 0,
		second = nil,
		pop = 0
	}

	return self.raidAlarm
end

function Hud:setRaidAlarm(kind)
	local raidAlarm = self.raidAlarm or kind and self:createRaidAlarm()

	if not raidAlarm then
		return
	end

	raidAlarm.kind = kind
	raidAlarm.second = nil

	if kind then
		raidAlarm.frame.BackgroundColor3 = kind.plate
		raidAlarm.edge.Color = kind.edge
		raidAlarm.title.Text = kind.title
		raidAlarm.title.TextColor3 = kind.color
		raidAlarm.count.Visible = kind.count == true
		raidAlarm.count.TextColor3 = color2
		raidAlarm.sub.Visible = kind.sub ~= nil
		raidAlarm.sub.Text = kind.sub or ""
		raidAlarm.frame.Size = UDim2.fromOffset(kind.width or 330, 98)
		raidAlarm.title.Position = UDim2.fromOffset(kind.arrows and 45 or 10, 6)
		raidAlarm.title.Size = UDim2.new(1, kind.arrows and -90 or -20, 0, 50)

		for _, arrow in raidAlarm.arrows do
			arrow.Visible = kind.arrows == true
			arrow.ImageColor3 = kind.color
		end
	end

	self:showRaidAlarm(kind ~= nil)
end

function Hud:showRaidAlarm(flag: boolean)
	local raidAlarm = self.raidAlarm

	if not raidAlarm or raidAlarm.shown == flag then
		return
	end

	raidAlarm.shown = flag
	raidAlarm.frame.Visible = flag

	if flag then
		Kit.popIn(raidAlarm.scale)
	end

	if self.raidText then
		self:setRaidText(self.raidText.Text)
	end
end

function Hud:setRaidAlarmTime(p: number)
	local raidAlarm = self.raidAlarm

	if not raidAlarm then
		return
	end

	raidAlarm.left = math.max(0, p)
end

function Hud:updateRaidAlarm(p: number)
	local raidAlarm = self.raidAlarm

	if not (raidAlarm and raidAlarm.shown and raidAlarm.kind) then
		return
	end

	local time = self.time

	if raidAlarm.kind.count then
		raidAlarm.left = math.max(0, raidAlarm.left - p)
		local left = math.ceil(raidAlarm.left)

		if raidAlarm.second ~= left then
			raidAlarm.second = left
			raidAlarm.count.Text = not (left > 0) and "Helicopter landing!"
				or string.format("Helicopter in %d:%02d", left // 60, left % 60)

			if left <= 10 and left > 0 then
				raidAlarm.pop = 1
				Sounds.play("CardTick", 1.4)
			end
		end

		raidAlarm.pop = math.max(0, raidAlarm.pop - p * 3.2)
		local v24

		if raidAlarm.second == nil then
			v24 = false
		else
			v24 = raidAlarm.second <= 10
		end

		raidAlarm.countScale.Scale = not v24 and 1 or 1 + 0.2 * raidAlarm.pop
		local count = raidAlarm.count
		local textColor

		if v24 and raidAlarm.pop > 0.55 then
			textColor = raidAlarm.kind.color
		else
			textColor = color2
		end

		count.TextColor3 = textColor

		local v25 = v24 and math.floor(time * 4) % 2 == 0
		local edge = raidAlarm.edge
		local color27

		if v25 then
			color27 = Color3.fromRGB(255, 200, 200)
		else
			color27 = raidAlarm.kind.edge
		end

		edge.Color = color27
	else
		raidAlarm.scale.Scale = math.sin(time * 5) * 0.035 + 1
		local v24 = math.abs((math.sin(time * 6))) * 6

		for _, arrow in raidAlarm.arrows do
			arrow.Position = UDim2.new(arrow.Position.X.Scale, 0, 0, 30 - v24)
		end
	end
end

function Hud:createRaidTime(parent)
	local v24 = Create("Frame", {
		Name = "RaidTime",
		Size = UDim2.fromOffset(500, 40),
		BackgroundColor3 = color23,
		BorderSizePixel = 0,
		Visible = false,
		Parent = parent
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local v25 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color20,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v24
	})

	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = v25
	})

	self.raidTime = {
		frame = v24,
		fill = v25,
		label = Kit.label({
			Size = UDim2.fromScale(1, 1),
			FontFace = font.display,
			TextSize = 28,
			Fit = 18,
			Text = "",
			TextColor3 = color.text,
			Outline = 2,
			ZIndex = 4,
			Parent = v24
		}),
		total = 0,
		shown = false
	}
end

function Hud.setRaidTime(p, text: string, p2: number)
	local raidTime = p.raidTime

	if not raidTime then
		return
	end

	raidTime.total = math.max(raidTime.total, p2)

	if not raidTime.shown then
		raidTime.shown = true
		raidTime.frame.Visible = true
		p.raidText.Visible = false
	end

	raidTime.fill.Size = UDim2.fromScale(not (raidTime.total > 0) and 0 or math.clamp(p2 / raidTime.total, 0, 1), 1)

	if raidTime.label.Text ~= text then
		raidTime.label.Text = text
	end
end

function Hud:hideRaidTime()
	local raidTime = self.raidTime

	if raidTime and raidTime.shown then
		raidTime.shown = false
		raidTime.frame.Visible = false
		raidTime.total = 0
	end
end

local v24 = { "raidTentacle", "krakenTentacle", "krakenArm" }
function Hud:createRaidKills(parent)
	local v25 = Create("Frame", {
		Name = "RaidKills",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 250, 0.5, 0),
		Size = UDim2.fromOffset(0, 56),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(14, 12, 24),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Visible = false,
		Parent = parent
	}, {
		Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 16) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	local scale = Create("UIScale", { Parent = v25 })
	local v26 = nil

	for _, v27 in v24 do
		if Kit.hasIcon(v27) then
			v26 = v27
			break
		end
	end

	local v27 = v26 == "raidTentacle" or v26 == "krakenTentacle"
	local icon = Kit.icon
	local v28 = { Size = UDim2.fromOffset(52, 52), ImageColor3 = 0, LayoutOrder = 1, Parent = 0 }
	local imageColor

	if v27 then
		imageColor = Color3.new(1, 1, 1)
	else
		imageColor = Color3.fromRGB(196, 130, 255)
	end

	v28.ImageColor3 = imageColor

	v28.Parent = v25
	local icon2 = icon(v26 or "zombie", v28)

	if v27 then
		Kit.snapIcon(icon2)
	end

	self.raidKills = {
		root = v25,
		icon = icon2,
		count = Kit.label({
			Size = UDim2.fromOffset(0, 56),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			TextSize = 44,
			Text = "",
			TextColor3 = color24,
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 3,
			LayoutOrder = 2,
			Parent = v25
		}),
		scale = scale,
		goal = 0,
		left = -1,
		shown = false
	}
end

function Hud.setRaidKills(p, p2: number, p3: number)
	local raidKills = p.raidKills

	if not raidKills then
		return
	end

	local goal = math.max(1, (math.floor(p3)))
	local left = math.clamp(goal - math.floor(p2), 0, goal)

	if not raidKills.shown then
		raidKills.shown = true
		raidKills.root.Visible = true
		p.raidText.Visible = false
	end

	local v25 = raidKills.goal ~= goal
	raidKills.goal = goal

	if raidKills.left == left and not v25 then
		return
	end

	local v26 = not v25

	if v26 then
		if raidKills.left >= 0 then
			v26 = left < raidKills.left
		else
			v26 = false
		end
	end

	raidKills.left = left
	raidKills.count.Text = `×{left}`

	if v26 then
		raidKills.count.TextColor3 = Color3.new(1, 1, 1)
		Kit.tween(raidKills.count, 0.35, { TextColor3 = color24 })
		raidKills.scale.Scale = 1.35
		Kit.tween(raidKills.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	else
		raidKills.count.TextColor3 = color24
		raidKills.scale.Scale = 1
	end
end

function Hud.hideRaidKills(data)
	local raidKills = data.raidKills

	if raidKills and raidKills.shown then
		raidKills.shown = false
		raidKills.root.Visible = false
		raidKills.goal = 0
		raidKills.left = -1
		data.raidText.Visible = not (data.raidHead and data.raidHead.shown)
	end
end

function Hud.setRaidStage(p, _: number?, _: number, shown: number)
	local raidMedals = p.raidMedals

	if not raidMedals then
		return
	end

	if raidMedals.shown ~= shown then
		local shown2 = raidMedals.shown
		raidMedals.shown = shown
		raidMedals.label.Text = tostring(shown)

		if shown2 ~= nil and shown2 < shown then
			Kit.popIn(raidMedals.scale)
			local gain = raidMedals.gain
			gain.Text = `+{shown - shown2}`
			gain.Position = UDim2.new(0.5, 0, 0, -4)
			gain.TextTransparency = 0
			Kit.tween(gain, 1.1, { Position = UDim2.new(0.5, 0, 0, -40), TextTransparency = 1 })
			local uiStroke = gain:FindFirstChildOfClass("UIStroke")

			if uiStroke then
				uiStroke.Transparency = 0
				Kit.tween(uiStroke, 1.1, { Transparency = 1 })
			end
		end
	end
end

function Hud:setRaidBars(list, p: string?)
	if #list > 0 and p then
		self:setRaidText(p)
	end
end

function Hud:setRescue(rescue: boolean, flag: boolean?)
	self.rescue = rescue
	self.trial = rescue and flag == true
	self.timeBar.root.Visible = not rescue
	self.skipButton.root.Visible = not rescue

	if self.wallet.plus then
		self.wallet.plus.root.Visible = not rescue
	end

	self:setBoosts(self.boosts)

	if rescue then
		self.bossSoon.Visible = false
	end

	self.headPhase = nil
	self.subShown = nil
end

function Hud:setDifficulty(p)
	if p.id == "Normal" or self.difficultyChip then
		return
	end

	local panel = Kit.panel({
		Name = "Difficulty",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0.5, -v5 / 2 - 12, 0, (self.waveTop or 16) + (not phone and 34 or v6 / 2)),
		Size = UDim2.fromOffset(136, 52),
		Top = Color3.fromRGB(132, 30, 32),
		Bottom = Color3.fromRGB(74, 14, 18),
		Parent = self.root
	})

	self.difficultyChip = panel
	self.difficultyScale = Create("UIScale", { Parent = panel })

	if phone then
		self.difficultyScale.Scale = 1.5
		self.difficultyScale:SetAttribute("BaseScale", 1.5)
	end

	self.difficultyIcon = Kit.icon("skull", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		Parent = panel
	})
	local v25

	if self.pixel then
		v25 = PixelUi.image("ui_dot", {
			Name = "Moon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 27, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			ZIndex = 3,
			Visible = false,
			Parent = panel
		})
	else
		v25 = Create("Frame", {
			Name = "Moon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 27, 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = Color3.fromRGB(226, 52, 44),
			BorderSizePixel = 0,
			ZIndex = 3,
			Visible = false,
			Parent = panel
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIStroke", { Color = Color3.fromRGB(60, 6, 8), Thickness = 2 })
		})

		for _, v26 in {
			{ 0.34, 0.36, 8 },
			{ 0.64, 0.62, 6 }
		} do
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v26[1], v26[2]),
				Size = UDim2.fromOffset(v26[3], v26[3]),
				BackgroundColor3 = Color3.fromRGB(176, 30, 30),
				BorderSizePixel = 0,
				ZIndex = 4,
				Parent = v25
			}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		end
	end

	self.difficultyMoonGlow = Fx.glow(panel, 0, 0, 74, 74, Color3.fromRGB(255, 40, 40), 0.55, 2)
	self.difficultyMoonGlow.Position = UDim2.new(0, 27, 0.5, 0)
	self.difficultyMoonGlow.Visible = false

	if PixelUi.on() then
		self.difficultyMoonGlow.Image = ""
	end

	self.difficultyMoon = v25
	self.difficultyLabel = Kit.label({
		Position = UDim2.fromOffset(50, 0),
		Size = UDim2.new(1, -56, 1, 0),
		FontFace = font.display,
		Text = string.upper(p.name),
		TextSize = 24,
		TextColor3 = Color3.fromRGB(255, 226, 220),
		TextScaled = true,
		Outline = 2,
		Parent = panel
	})

	Create("UITextSizeConstraint", { MaxTextSize = 24, Parent = self.difficultyLabel })

	self.difficultyNote = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 2),
		Size = UDim2.fromOffset(136, phone and 30 or 22),
		FontFace = font.display,
		Text = "2x diamonds",
		TextSize = v20 and 19 or 15,
		TextColor3 = Color3.fromRGB(255, 110, 100),
		Outline = 1.5,
		Visible = false,
		Parent = panel
	})
end

function Hud.setBloodMoon(data, visible: boolean)
	if not data.difficultyChip then
		return
	end

	data.difficultyIcon.Visible = not visible
	data.difficultyMoon.Visible = visible
	data.difficultyMoonGlow.Visible = visible
	data.difficultyNote.Visible = visible
	data.difficultyLabel.Text = visible and "BLOOD MOON" or "HARD"

	if visible then
		Kit.popIn(data.difficultyScale)
	end
end

function Hud:setSkipVotes(data, p: number)
	local skipMine = table.find(data.slots, p) ~= nil
	self.skipMine = skipMine
	self.skipFast = data.fast
	local v25 = not (data.needed > 1) and "" or ` {#data.slots}/{data.needed}`

	if self.phone then
		self.skipButton.setText("")
	else
		local setText = self.skipButton.setText
		local v26

		if data.fast then
			v26 = "Skipping"
		elseif skipMine then
			v26 = `Waiting{v25}`
		else
			v26 = `Skip{v25}`
		end

		setText(v26)
	end

	self.skipButton.setKind((data.fast or skipMine) and "accent" or "secondary")
end

function Hud:setRespawnWait(value: number?)
	local respawnWait

	if typeof(value) == "number" and value >= 1 then
		respawnWait = math.floor(value)
	end

	if self.respawnWait == respawnWait then
		return
	end

	self.respawnWait = respawnWait
	local respawnLabel = self.respawnLabel
	self.deepLabel.Visible = respawnWait ~= nil
	self.respawnShown = nil
	self:placeSpectateInfo()

	if respawnWait == nil then
		respawnLabel.TextColor3 = color.deny
		return
	end

	respawnLabel.Text = respawnWait == 1 and "Back next wave" or `Back in {respawnWait} waves`
	local textColor = if respawnWait == 1 then color.alert else color6
	respawnLabel.TextColor3 = textColor
end

function Hud:placeSpectateInfo()
	local respawnRow = self.respawnRow
	local spectateInfo = self.spectateInfo

	if self.respawnWait then
		spectateInfo.Position = UDim2.fromOffset(12, respawnRow.y + 21)
		spectateInfo.Size = UDim2.fromOffset(spectateInfo.Size.X.Offset, 18)
	else
		spectateInfo.Position = UDim2.fromOffset(12, respawnRow.y)
		spectateInfo.Size = UDim2.fromOffset(spectateInfo.Size.X.Offset, respawnRow.height)
	end
end

function Hud:setPartyRespawnWaits(partyRespawnWaits)
	self.partyRespawnWaits = partyRespawnWaits

	for k in self.rows do
		self:refreshPartyRow(k)
	end
end

function Hud:refreshPartyRow(p: number)
	local row = self.rows[p]

	if not row then
		return
	end

	local partyRespawnWaits = self.partyRespawnWaits
	local v25

	if partyRespawnWaits then
		v25 = partyRespawnWaits[p] or partyRespawnWaits[tostring(p)]
	end

	local visible = row.downed

	if visible then
		if typeof(v25) == "number" then
			visible = v25 >= 1
		else
			visible = false
		end
	end

	local text

	if row.downed and not visible then
		text = `{row.baseName} · Down`
	else
		text = row.baseName
	end

	if row.name.Text ~= text then
		row.name.Text = text
	end

	local name = row.name
	local textColor = if row.downed then color.deny else color.text
	name.TextColor3 = textColor

	if row.respawns.Visible ~= visible then
		row.respawns.Visible = visible
		row.name.Size = UDim2.new(1, visible and -84 or -28, 0, row.name.Size.Y.Offset)
	end

	if visible then
		local v26 = math.floor(v25)
		local text2 = v26 == 1 and "1 wave" or `{v26} waves`

		if row.respawns.Text ~= text2 then
			row.respawns.Text = text2
		end

		local respawns = row.respawns
		local textColor2 = if v26 == 1 then color.alert else color6
		respawns.TextColor3 = textColor2
	end
end

function Hud:setSpectate(p)
	self.spectating = p ~= nil

	if not p then
		self.spectateOffered = nil
		return
	end

	if not self.spectateOffered and self.revivePaid and not self.matchView.lastStand then
		self.spectateOffered = true
		Purchases.log("Offer", "Spectate")
	end

	local v25 = p.alive > 1 and not (InputMode.isGamepad() or Kit.isTouch())
	self.spectateName.Text = (not p.name and "No one to spectate" or `Spectating {p.name}`) .. (v25 and " · A/D to switch" or "")

	self.spectateInfo.Text = p.alive <= 0 and "No teammates left!"
		or p.alive == 1 and "1 teammate still fighting!"
		or `{p.alive} teammates still fighting!`

	for _, spectateArrow in self.spectateArrows do
		spectateArrow.root.Visible = p.alive > 1
	end
end

function Hud:createReviveButton(parent, data, onClick)
	local textSize = data.TextSize or 18
	local button = Kit.button({
		AnchorPoint = data.AnchorPoint,
		Position = data.Position,
		Size = data.Size,
		Kind = "primary",
		Icon = "revive",
		IconSize = math.floor(textSize * 1.45),
		Text = "Revive",
		TextSize = textSize,
		OnClick = onClick,
		Parent = parent
	})

	button.face.SelectionOrder = -1
	local parent2

	if self.pixel then
		parent2 = PixelUi.image("ui_chip", {
			Size = UDim2.fromOffset(0, math.ceil(math.floor(textSize * 1.3) / PixelUi.ART_SCALE) * PixelUi.ART_SCALE),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = color11,
			ImageTransparency = 0.2,
			LayoutOrder = 3,
			Parent = button.label.Parent
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
			Parent = parent2
		})
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = parent2
		})
	else
		parent2 = Create("Frame", {
			Size = UDim2.fromOffset(0, (math.floor(textSize * 1.3))),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Parent = button.label.Parent
		}, {
			Create("UICorner", { CornerRadius = Style.radius.small }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 3),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})
	end

	local robux = math.floor(textSize * 0.85)
	local robux2 = Create("ImageLabel", {
		Size = UDim2.fromOffset(robux, robux),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Visible = false,
		Parent = parent2
	})

	Purchases.paintRobux(robux2)
	local label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "",
		TextSize = math.floor(textSize * 0.8),
		Outline = 1.5,
		LayoutOrder = 2,
		Parent = parent2
	})

	return {
		button = button,
		robux = robux2,
		text = label,
		big = data.BigPrice and {
			robux = robux,
			text = label.TextSize,
			bigRobux = textSize,
			bigText = textSize
		} or nil
	}
end

function Hud:setReviveOffer(data)
	self.revivePaid = data.free <= 0 and data.revives <= 0

	for _, reviveButton in self.reviveButtons do
		reviveButton.robux.Visible = false
		reviveButton.text.TextColor3 = color.text
		local big = reviveButton.big

		if big then
			local v25

			if data.free <= 0 then
				v25 = data.revives <= 0
			else
				v25 = false
			end

			local v26 = if v25 then big.bigRobux else big.robux
			reviveButton.robux.Size = UDim2.fromOffset(v26, v26)
			local text = reviveButton.text
			local textSize = if v25 then big.bigText else big.text
			text.TextSize = textSize
		end

		if data.free > 0 then
			reviveButton.text.Text = "VIP FREE"
			reviveButton.text.TextColor3 = color.selected
		elseif data.revives > 0 then
			reviveButton.text.Text = data.revives == 1 and "1 TICKET" or `{data.revives} TICKETS`
		else
			reviveButton.robux.Visible = true
			reviveButton.text.Text = tostring(data.price)
		end
	end
end

local function chatOpen(p)
	if not (p and p.Enabled) then
		return false
	end

	local success, core = pcall(StarterGui.GetCore, StarterGui, "ChatActive")

	if success and type(core) == "boolean" then
		return core
	end

	return p.AbsoluteSize.Y > 0
end

function Hud:placeLeft()
	local v25 = 16
	local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	local uiScale = self.root:FindFirstChildOfClass("UIScale")
	local core

	if chatWindowConfiguration and chatWindowConfiguration.Enabled then
		local success
		success, core = pcall(StarterGui.GetCore, StarterGui, "ChatActive")

		if not success or type(core) ~= "boolean" then
			core = chatWindowConfiguration.AbsoluteSize.Y > 0
		end
	else
		core = false
	end

	self.chatShown = core

	if chatWindowConfiguration and self.chatShown and uiScale and uiScale.Scale > 0 and not self.touchBuy then
		local v26 = chatWindowConfiguration.AbsolutePosition.Y + chatWindowConfiguration.AbsoluteSize.Y
		local v27 = math.max(16, (v26 + 12) / uiScale.Scale)
		local leftSpan, v28 = self:leftSpan(2)

		if v26 > 0 and v27 + leftSpan <= v28 then
			v25 = v27
		end
	end

	self.leftColumn.Position = UDim2.fromOffset(16, v25)
	self:fitLeft()
	self:placeWave()
end

function Hud:placeWave()
	local waveTop = 16
	local uiScale = self.root:FindFirstChildOfClass("UIScale")
	local screenGui = self.root:FindFirstAncestorWhichIsA("ScreenGui")

	if Kit.isTouch() and uiScale and uiScale.Scale > 0 and screenGui and not screenGui.IgnoreGuiInset then
		local success, result = pcall(function()
			return GuiService.TopbarInset
		end)

		local rowLeft = TopBar.rowLeft()

		if success and result and result.Height > 0 and rowLeft then
			local scale = uiScale.Scale
			local v25 = self.root.AbsolutePosition.X + self.root.AbsoluteSize.X / 2
			local v26 = (v5 / 2 + 150) * scale
			local v27

			if v25 - v26 >= result.Min.X + 6 then
				v27 = v25 + v26 <= rowLeft - 6
			else
				v27 = false
			end

			local v28 = v6 * scale

			if v27 and v28 <= result.Height then
				waveTop = math.floor((result.Min.Y + (result.Height - v28) / 2 - GuiService:GetGuiInset().Y) / scale)
			end
		end
	end

	if waveTop == self.waveTop then
		return
	end

	self.waveTop = waveTop
	self.wavePanel.Position = UDim2.new(0.5, 0, 0, waveTop)
	local v25 = waveTop + (not phone and 34 or v6 / 2)
	self.skipButton.root.Position = UDim2.new(0.5, v5 / 2 + 12, 0, v25)

	if self.difficultyChip then
		self.difficultyChip.Position = UDim2.new(0.5, -v5 / 2 - 12, 0, v25)
	end

	if not self.tutorialBoss then
		self.bossBar.Position = UDim2.new(0.5, 0, 0, waveTop + v6 + 18)
	end

	self.bossSoon.Position = UDim2.new(0.5, 0, 0, waveTop + v6 + 8)

	if self.cardChip then
		self.cardChip.Position = UDim2.new(0.5, 0, 0, waveTop + v6 + 6)
	end

	self.mateCardY = waveTop + v6 + 40
end

function Hud:setBoss(text: string, p: number)
	if self.raid then
		if not self.raidHeadPrecise then
			self:setRaidHeadShare(p)
		end
	else
		if text ~= self.bossName.Text then
			self.bossCalled = false
		end

		self.bossName.Text = text
		self.bossHp.set(p)
		self.bossBar.Visible = true
		local visible

		if at <= p then
			visible = not self.bossCalled
		else
			visible = false
		end

		if self.bossMark.Visible ~= visible then
			self.bossMark.Visible = visible
		end
	end
end

function Hud:hideBoss()
	if self.raid then
		self:hideRaidHead()
		return
	end

	self.bossBar.Visible = false
	self.bossCalled = false
end

function Hud:bossCall()
	local raidHead = self.raidHead

	if raidHead then
		raidHead.flashLeft = 0.6
		return
	end

	self.bossCalled = true
	self.bossMark.Visible = false
	self.bossFlash.BackgroundTransparency = 0.1
	Kit.tween(self.bossFlash, 0.45, { BackgroundTransparency = 1 })
end

function Hud:setBossSoon(bossBandWave: number, p: number)
	local bossEvery = Waves.bossEvery
	local v25 = bossEvery - bossBandWave % bossEvery
	local v26

	if
		bossEvery - 3 <= bossBandWave
		and bossBandWave % bossEvery ~= 0
		and v25 <= 3
		and p ~= Phase.Waiting
		and p ~= Phase.Over
	then
		v26 = not (self.tutorial or self.rescue)
	else
		v26 = false
	end

	local bossSoon = self.bossSoon

	if not v26 then
		bossSoon.Visible = false
		return
	end

	if p ~= Phase.Active or self.bossBandWave == bossBandWave then
		return
	end

	self.bossBandWave = bossBandWave
	self.bossSoonText.Text = v25 == 1 and "BOSS NEXT WAVE!" or `BOSS IN {v25} WAVES`
	self.bossSoonScale.Scale = 1.25
	Kit.tween(self.bossSoonScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	bossSoon.Visible = true
	local bossBandToken = {}
	self.bossBandToken = bossBandToken
	task.delay(2.5, function()
		if self.bossBandToken == bossBandToken then
			bossSoon.Visible = false
		end
	end)
end

function Hud:celebrateClear(p: number, p2: number?)
	self:showBanner(`WAVE {p} CLEAR!`, color9, 2.4)
	self.bannerScale.Scale = 2
	Kit.tween(self.bannerScale, 0.45, { Scale = 1.25 }, Enum.EasingStyle.Back)

	if p2 and p2 > 0 then
		local banner = self.banner
		local v25 = banner.AbsolutePosition + banner.AbsoluteSize / 2 + Vector2.new(0, banner.AbsoluteSize.Y)
		task.delay(0.35, function()
			self:flyDiamonds(p2, v25)
		end)
	end
end

function Hud:showBanner(text: string, textColor: Color3, value: number?, value2: string?, p)
	if self.cardWave then
		return
	end

	local y = p and p.y or 0.3
	local width = p and p.width or 1
	self.bannerRibbon.Position = UDim2.fromScale(0.5, y)
	self.bannerRibbon.Size = UDim2.new(width, 0, 0, 92)
	self.banner.Text = text
	self.banner.TextColor3 = textColor
	self.bannerSub.Text = value2 or ""
	self.bannerStart = os.clock()
	self.bannerDuration = value or 2.5
	self.bannerScale.Scale = 1.35
	Kit.tween(self.bannerScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
end

function Hud:bigBanner(p: string, color27: Color3, p2: number?, p3: string?)
	self:showBanner(p, color27, p2, p3)
	self.bannerScale.Scale = 1.9
	Kit.tween(self.bannerScale, 0.4, { Scale = 1.15 }, Enum.EasingStyle.Back)
end

function Hud.isBannerUp(p): boolean
	return p.bannerStart ~= nil
end

function Hud:toast(text: string, color27: Color3?, toastDuration: number?)
	self.toastLabel.Text = text
	self.toastLabel.TextColor3 = color27 or color.text
	self.toastStart = os.clock()
	self.toastDuration = toastDuration
end

function Hud:flashHurt(p: number)
	self.hurt = math.clamp(math.max(self.hurt, p * 2 + 0.35), 0, 0.85)
end

function Hud:flashTint(tintColor: Color3, p: number)
	if self.tint <= p then
		self.tintColor = tintColor
	end

	self.tint = math.max(self.tint, p)
end

local function fadeFor(p: number?, p2: number)
	if not p then
		return nil, 1
	end

	local v25 = os.clock() - p
	local v26 = math.clamp((v25 - (p2 - 0.6)) / 0.6, 0, 1)

	if p2 <= v25 then
		p = nil
	end

	return p, v26
end

function Hud:setPauseCover(flag: boolean)
	self.bannerRibbon.Visible = not flag

	if flag then
		self.pausedAt = os.clock()
		self.toastStart = nil
		local toastLabel = self.toastLabel

		if object[toastLabel] == 1 then
			return
		end

		object[toastLabel] = 1
		toastLabel.TextTransparency = 1
		local uiStroke = toastLabel:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Transparency = 1
		end
	elseif self.pausedAt then
		local now = os.clock()

		if self.bannerStart then
			self.bannerStart = math.min(now, self.bannerStart + (now - self.pausedAt))
		end

		self.pausedAt = nil
	end
end

function Hud:paintToast()
	local toastStart = self.toastStart
	local toastDuration = self.toastDuration or 1.8
	local v25

	if toastStart then
		local v26 = os.clock() - toastStart
		v25 = math.clamp((v26 - (toastDuration - 0.6)) / 0.6, 0, 1)

		if toastDuration <= v26 then
			toastStart = nil
		end
	else
		toastStart = nil
		v25 = 1
	end

	self.toastStart = toastStart
	setFade(self.toastLabel, v25) -- inferred equivalent call
end

function Hud:updateShieldBlink()
	local shieldFill = self.shieldFill

	if not shieldFill then
		return
	end

	local backgroundTransparency = (not self.shieldEndAt and 1e999 or self.shieldEndAt - self.matchView.time) < 1
		and math.floor(self.matchView.time * 8) % 2 == 1
		and 0.75
		or 0

	if shieldFill.BackgroundTransparency ~= backgroundTransparency then
		shieldFill.BackgroundTransparency = backgroundTransparency
	end
end

function Hud:update(p: number)
	self.time += p

	if self.ult then
		self.ult:update(p)
		self.ultCutIn:update(p)
	end

	self:updateShieldBlink()
	self:updateRaidHead(p)
	self:updateRaidAlarm(p)
	self:updateAdrenaline()
	self:updateGearTimers()
	self:updateTileFx()
	self:updateBuffs()

	self.chatCheck -= p

	if self.chatCheck <= 0 then
		self.chatCheck = 0.5
		local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		local core

		if chatWindowConfiguration and chatWindowConfiguration.Enabled then
			local success
			success, core = pcall(StarterGui.GetCore, StarterGui, "ChatActive")

			if not success or type(core) ~= "boolean" then
				core = chatWindowConfiguration.AbsoluteSize.Y > 0
			end
		else
			core = false
		end

		if core ~= self.chatShown then
			self:placeLeft()
		end
	end

	if self.bunkerGlow and self.bunkerButton.root.Visible and self.bunkerMode ~= "exit" then
		self.bunkerGlow.update(self.time)
	end

	local boostTile = self.boostTile

	if boostTile.shine and boostTile.root.Visible and boostTile.usable and self.time >= self.boostShineAt then
		self.boostShineAt = self.time + 3.5
		boostTile.shine.Position = UDim2.fromScale(-0.05, 0)
		Kit.tween(boostTile.shine, 0.55, { Position = UDim2.fromScale(1.35, 0) }, Enum.EasingStyle.Sine)
	end

	if self.boostGlow then
		if self.time >= self.boostGlowUntil or not self.boostTile.root.Visible then
			self.boostGlow.destroy()
			self.boostGlow = nil
		else
			self.boostGlow.update(self.time)
		end
	end

	local visible

	if self.spectating == true then
		visible = not (self.matchView.over or self.matchView.lastStand)
	else
		visible = false
	end

	if visible and not self.spectatePanel.Visible then
		Kit.popIn(self.spectateScale)
	end

	self.spectatePanel.Visible = visible

	if visible then
		self.timeLeft = math.max(0, (self.timeLeft or 0) - p)
		local timeLeft = math.ceil(self.timeLeft)

		if self.respawnShown ~= timeLeft then
			self.respawnShown = timeLeft

			if self.respawnWait then
				self.deepLabel.Text = `Next wave in {timeLeft}s`
			else
				self.respawnLabel.Text = `Respawn in {timeLeft}s`
			end
		end
	end

	local bannerStart = self.bannerStart
	local bannerDuration = self.bannerDuration or 2.5
	local v25

	if bannerStart then
		local v26 = os.clock() - bannerStart
		v25 = math.clamp((v26 - (bannerDuration - 0.6)) / 0.6, 0, 1)

		if bannerDuration <= v26 then
			bannerStart = nil
		end
	else
		bannerStart = nil
		v25 = 1
	end

	self.bannerStart = bannerStart
	setFade(self.banner, v25, self.bannerRibbon) -- inferred equivalent call
	setFade(self.bannerSub, v25) -- inferred equivalent call
	local toastStart = self.toastStart
	local toastDuration = self.toastDuration or 1.8
	local v26

	if toastStart then
		local v27 = os.clock() - toastStart
		v26 = math.clamp((v27 - (toastDuration - 0.6)) / 0.6, 0, 1)

		if toastDuration <= v27 then
			toastStart = nil
		end
	else
		toastStart = nil
		v26 = 1
	end

	self.toastStart = toastStart
	setFade(self.toastLabel, v26) -- inferred equivalent call

	if self.shownDiamonds < self.diamonds then
		local v27 = self.diamonds - self.shownDiamonds
		self.shownDiamonds += math.max(1, (math.ceil(v27 * (1 - math.exp(p * -9)))))
		self.diamondLabel.Text = tostring(self.shownDiamonds)
	end

	if self.popTimer > 0 or self.spendTimer > 0 or self.popping then
		self.popTimer = math.max(0, self.popTimer - p)
		self.spendTimer = math.max(0, self.spendTimer - p)
		local v27 = self.popTimer / 0.18

		local v28 = math.ceil(self.spendTimer / 0.3 * 3) / 3
		self.diamondLabel.TextSize = 42 + 10 * v27 + v28 * 8
		self.diamondLabel.TextColor3 = self.walletColor:Lerp(color.danger, v28)
		self.walletIconScale.Scale = 1 + 0.18 * v27
		self.popping = self.popTimer > 0 or self.spendTimer > 0
	end

	self:updateCombo(p)

	local skipRing = self.skipRing

	if skipRing then
		if self.skipFast and self.skipButton.root.Visible then
			skipRing.Visible = true
			skipRing.ImageTransparency = 0.5 - math.sin(self.time * 6) * 0.5
		elseif skipRing.Visible then
			skipRing.Visible = false
		end
	end

	if self.skipStroke and self.skipButton.root.Visible then
		local skipGlowShown = not self.skipFast and 0 or math.sin(self.time * 6) * 0.5 + 0.5

		if skipGlowShown ~= self.skipGlowShown then
			self.skipGlowShown = skipGlowShown
			self.skipStroke.Color = color.panelEdge:Lerp(color.selected, skipGlowShown)
			self.skipStroke.Thickness = skipGlowShown * 1.5 + 2
		end
	end

	self.hurt = math.max(0, self.hurt - p * 3 * self.hurt - p * 0.2)
	local v27 = self.hurt

	if self.myShare < 0.3 and not self.myDowned then
		v27 = math.max(v27, math.sin(self.time * 6) * 0.12 + 0.22)
	end

	self.tint = math.max(0, self.tint - p * 1.4)
	local v28 = color3

	if v27 < self.tint then
		v28 = self.tintColor
		v27 = self.tint
	end

	local v29 = v28 ~= self.vignetteColor
	self.vignetteColor = v28
	local vignetteShares = self.vignetteShares
	local vignetteShown = self.vignetteShown or {}
	self.vignetteShown = vignetteShown

	for k, v30 in self.vignette do
		local backgroundTransparency

		if vignetteShares then
			backgroundTransparency = 1 - math.round(v27 * vignetteShares[k] * 20) / 20
		else
			backgroundTransparency = 1 - v27
		end

		if vignetteShown[k] ~= backgroundTransparency then
			vignetteShown[k] = backgroundTransparency
			v30.BackgroundTransparency = backgroundTransparency
		end

		if v29 then
			v30.BackgroundColor3 = v28
		end
	end
end

return Hud