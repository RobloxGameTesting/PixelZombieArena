local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Net = require(ReplicatedStorage.Shared.Net)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Fx = require(script.Parent.Parent.Fx)
local Look = require(script.Parent.Parent.Look)
local MerchantClock = require(script.Parent.Parent.MerchantClock)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PetArt = require(script.Parent.PetArt)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.fromRGB(255, 205, 70)
local color3 = Color3.fromRGB(150, 96, 24)
local color4 = Color3.fromRGB(58, 30, 92)
local color5 = Color3.fromRGB(18, 20, 52)
local color6 = Color3.fromRGB(255, 168, 70)
local color7 = Color3.fromRGB(14, 12, 20)

local vector2 = Vector2.new(414, 40)
local v = { 140, 300 }
local v2 = { 104, 352 }

local function codeSparkle(inner, p: number)
	local color8 = Color3.fromRGB(255, 226, 122)
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(p * 5, p * 5),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = inner
	})

	Create("Frame", {
		Position = UDim2.fromOffset(p * 2, 0),
		Size = UDim2.fromOffset(p, p * 5),
		BackgroundColor3 = color8,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent
	})

	Create("Frame", {
		Position = UDim2.fromOffset(0, p * 2),
		Size = UDim2.fromOffset(p * 5, p),
		BackgroundColor3 = color8,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent
	})

	return parent
end

local v3 = { "Hehe... rare goods, Money only!", "Fresh from far away." }

local v4 = {
	costume = "purple",
	revives = "red",
	boosts = "cyan",
	crate = "gold",
	egg = "emerald"
}

local v5 = {
	revives = "reviveTicket",
	boosts = "diamondBoost",
	crate = "crate",
	egg = "crate",
	costume = "money"
}

local v6 = {
	PAD = 26,
	BANNER = 92,
	FACE = 68,
	SAY = 22,
	CHIP = Vector2.new(250, 50),
	CHIP_TEXT = 24,
	CARDS_Y = 112,
	CARD = Vector2.new(214, 318),
	BIG = Vector2.new(262, 352),
	GAP = 18,
	ART = 108,
	BIG_ART = 138,
	NAME = 24,
	LINE = 18,
	BUTTON_H = 50,
	BUTTON_TEXT = 24,
	ODDS = Vector2.new(80, 32),
	ODDS_TEXT = 17,
	TAG = 18,
	AWAY_ICON = 130,
	AWAY_TEXT = 24
}

local v7 = {
	PAD = 26,
	BANNER = 104,
	FACE = 78,
	SAY = 27,
	CHIP = Vector2.new(300, 60),
	CHIP_TEXT = 30,
	CARDS_Y = 126,
	CARD = Vector2.new(236, 368),
	BIG = Vector2.new(286, 404),
	GAP = 18,
	ART = 124,
	BIG_ART = 156,
	NAME = 29,
	LINE = 23,
	BUTTON_H = 62,
	BUTTON_TEXT = 29,
	ODDS = Vector2.new(98, 40),
	ODDS_TEXT = 22,
	TAG = 22,
	AWAY_ICON = 150,
	AWAY_TEXT = 30
}

local MerchantWindow = {}
MerchantWindow.__index = MerchantWindow

function MerchantWindow:icon()
	if Kit.hasIcon("merchant") then
		return Kit.snapIcon(Kit.icon("merchant", self))
	end

	self.Size = self.Size or UDim2.fromOffset(32, 32)
	self.BackgroundColor3 = Color3.fromRGB(34, 26, 46)
	self.BorderSizePixel = 0
	local parent = Create("Frame", self, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", {
			Color = color2,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "?",
		TextScaled = true,
		TextColor3 = color2,
		ZIndex = (self.ZIndex or 1) + 1,
		Parent = parent
	})

	return parent
end

local v8 = {
	hat = "hatColor",
	top = "topColor",
	bottom = "bottomColor",
	boots = "bootsColor",
	cape = "capeColor",
	trail = "trailColor",
	faceGear = "faceGearColor"
}

local function wearLook(data)
	local clone = table.clone(Look.get() or {})

	for _, v9 in data.pieces or {} do
		local slot = Looks.slotOf(v9)

		if not slot then
			continue
		end

		clone[slot] = v9
		local v10 = v8[slot]

		if v10 then
			clone[v10] = nil
		end

		if Looks.covers(v9) == "bottom" then
			clone.bottomColor = nil
		end

		if not (slot == "bottom" and Looks.covers(clone.top) == "bottom") then
			continue
		end

		clone.top = Looks.DEFAULT.top
		clone.topColor = nil
	end

	return clone
end

local function drawArt(parent, data, p: number)
	if data.kind == "costume" then
		local create = Create("Frame", {
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Parent = parent
		})

		if pcall(function()
			CharacterArt.ui(create, wearLook(data), (math.floor(p * 1.05))):setPose(CharacterArt.class().idlePose(0))
		end) then
			return
		end

		create:Destroy()
	end

	local v9 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(p, p),
		Parent = parent
	}

	if data.kind == "egg" then
		PetArt.egg(data.egg, v9)
	elseif data.kind == "crate" then
		local v10 = Crates.series[data.series]
		local create = Create("ImageLabel", {
			AnchorPoint = v9.AnchorPoint,
			Position = v9.Position,
			Size = v9.Size,
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Parent = parent
		})

		if not (v10 and PixelUi.art(create, Crates.artOf(v10))) then
			Kit.setIcon(create, "crate")
		end
	elseif data.kind == "revives" then
		Kit.snapIcon(Kit.icon("reviveTicket", v9))
	elseif data.kind == "boosts" then
		Kit.snapIcon(Kit.icon("diamondBoost", v9))
	end
end

function MerchantWindow.new(p, lobbyView)
	local object = setmetatable({}, MerchantWindow)
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.compact = Kit.compact()
	local v9 = if object.compact or Kit.isTouch() then v7 else v6
	object.g = v9
	object.profile = lobbyView.profile
	local v10 = object.g
	local v11 = v10.PAD * 2 + 4 * v10.CARD.X + v10.BIG.X + 4 * v10.GAP

	local v12 = PixelUi.on() and PixelUi.sprite("banner_merchant") ~= nil
	local banner = v10.BANNER

	if v12 then
		banner = math.round(v11 * vector2.Y / vector2.X)
		local clone = table.clone(v10)
		clone.CARDS_Y = v10.CARDS_Y + (banner - v10.BANNER)
		clone.BANNER = banner

		object.g = clone
		v10 = clone
	end

	local function bannerX(p2: number) -- 4 equivalent calls inferred from this helper
		return (math.round(v11 * p2 / vector2.X))
	end

	local v13

	if v12 then
		v13 = math.round(banner * 21 / vector2.Y)
	else
		v13 = v10.BANNER / 2
	end

	local vector2_2 = Vector2.new(v11, Kit.WINDOW_HEADER + v10.CARDS_Y + v10.BIG.Y + v10.PAD)
	object.shop = ShopParts.window(p, {
		Name = "Merchant",
		Title = "MYSTERY MERCHANT",
		Icon = Kit.hasIcon("merchant") and "merchant" or "money",
		Size = vector2_2,
		Compact = object.compact,
		Connections = lobbyView.connections,
		OnClose = function()
			object:close()
		end
	})

	StoreCards.styleWindow(object.shop, vector2_2)
	local body = object.shop.body

	local parent = Create("Frame", {
		Name = "Cloth",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = body
	}, {
		Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(color4, color5)
		}),
		Create("UIStroke", {
			Color = color3,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	StoreCards.pixelPattern({
		ImageColor3 = color2,
		ImageTransparency = 0.93,
		ZIndex = 0,
		Parent = parent
	})

	object.lanterns = {}

	for k, v14 in { 0.04, 0.96 } do
		local v15 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = 0,
			Size = 0,
			BackgroundTransparency = 1,
			Image = 0,
			ImageColor3 = 0,
			ImageTransparency = 0.72,
			ZIndex = 0,
			Parent = 0
		}
		local udim

		if v12 then
			local v16 = if k == 1 then v2[1] else v2[2]
			udim = UDim2.fromOffset(bannerX(v16), v13) -- inferred equivalent call
		else
			udim = UDim2.new(v14, 0, 0, v10.BANNER * 0.5)
		end

		v15.Position = udim

		v15.Size = UDim2.fromOffset(v10.BANNER * 3.2, v10.BANNER * 3.2)

		v15.Image = Fx.GLOW
		v15.ImageColor3 = color6

		v15.Parent = parent
		local glow = Create("ImageLabel", v15)

		table.insert(object.lanterns, {
			glow = glow,
			phase = k * 1.7
		})
	end

	if v12 then
		PixelUi.image("banner_merchant", {
			Size = UDim2.fromOffset(v11, banner),
			ZIndex = 1,
			Parent = body
		})
	end

	Create("Frame", {
		Visible = not v12,
		Position = UDim2.fromOffset(v10.PAD, v10.BANNER),
		Size = UDim2.new(1, -v10.PAD * 2, 0, 3),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = body
	})

	local parent2 = Create("Frame", {
		Visible = not v12,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(v10.PAD, v10.BANNER / 2),
		Size = UDim2.fromOffset(v10.FACE, v10.FACE),
		BackgroundColor3 = Color3.fromRGB(26, 18, 40),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = body
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", {
			Color = color2,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	MerchantWindow.icon({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.floor(v10.FACE * 0.78), (math.floor(v10.FACE * 0.78))),
		ZIndex = 3,
		Parent = parent2
	})

	local text = StoreCards.text
	local v14 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = 0,
		Size = 0,
		FontFace = 0,
		Text = 0,
		TextColor3 = 0,
		TextXAlignment = 0,
		ZIndex = 2,
		Parent = 0
	}
	local position

	if v12 then
		position = UDim2.fromOffset(bannerX(v[1]), v13) -- inferred equivalent call
	else
		position = UDim2.fromOffset(v10.PAD + v10.FACE + 16, v10.BANNER / 2)
	end

	v14.Position = position
	local size

	if v12 then
		size = UDim2.fromOffset(bannerX(v[2]) - bannerX(v[1]), v10.SAY + 10) -- inferred equivalent call
	else
		size = UDim2.new(1, -(v10.PAD * 2 + v10.FACE + 16 + v10.CHIP.X + 16), 0, v10.SAY + 10)
	end

	v14.Size = size

	v14.FontFace = font.bold
	v14.Text = v3[1]
	v14.TextColor3 = Color3.fromRGB(236, 222, 255)
	v14.TextXAlignment = Enum.TextXAlignment.Left

	v14.Parent = body
	object.say = text(v14, v10.SAY, 2)

	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -v10.PAD, 0, v13),
		Size = UDim2.fromOffset(v10.CHIP.X, v10.CHIP.Y),
		BackgroundColor3 = Color3.fromRGB(30, 20, 46),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = body
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", {
			Color = color2,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	local icon = Kit.icon
	local v15 = Kit.hasIcon("hourglass") and "hourglass" or "clock"
	local v16 = {
		Size = UDim2.fromOffset(math.floor(v10.CHIP.Y * 0.62), (math.floor(v10.CHIP.Y * 0.62))),
		ImageColor3 = 0,
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = 0
	}
	local imageColor

	if not Kit.hasIcon("hourglass") then
		imageColor = color2
	end

	v16.ImageColor3 = imageColor

	v16.Parent = parent3
	object.hourglass = icon(v15, v16)

	object.timeText = StoreCards.text({
		Size = UDim2.fromOffset(v10.CHIP.X - math.floor(v10.CHIP.Y * 0.62) - 40, v10.CHIP.Y),
		FontFace = font.display,
		Text = "",
		TextColor3 = color2,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = parent3
	}, v10.CHIP_TEXT, 2.5)

	object.cards = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v10.CARDS_Y + v10.BIG.Y / 2),
		Size = UDim2.new(1, 0, 0, v10.BIG.Y),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = body
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, v10.GAP),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.away = Create("Frame", {
		Position = UDim2.fromOffset(0, v10.CARDS_Y),
		Size = UDim2.new(1, 0, 0, v10.BIG.Y),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
		Parent = body
	})

	MerchantWindow.icon({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 20),
		Size = UDim2.fromOffset(v10.AWAY_ICON, v10.AWAY_ICON),
		ZIndex = 3,
		Parent = object.away
	})

	StoreCards.text({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v10.AWAY_ICON + 44),
		Size = UDim2.new(0.72, 0, 0, v10.BIG.Y - v10.AWAY_ICON - 60),
		FontFace = font.bold,
		Text = "He's not here right now.",
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 3,
		Parent = object.away
	}, v10.AWAY_TEXT, 2)
	object.cardsScale = Create("UIScale", { Parent = object.cards })
	object.cardsRoom = vector2_2.X - v10.PAD * 2
	object.views = {}
	object.storeCards = {}
	object.signature = nil
	return object
end

function MerchantWindow:rebuild(items)
	for _, view in self.views do
		view.root:Destroy()
	end

	table.clear(self.views)
	table.clear(self.storeCards)
	self:closeOdds()

	local g = self.g
	local total = 0

	for _, item in items do
		local v9 = if item.box then g.BIG.X else g.CARD.X
		total += v9 + g.GAP
	end

	self.cardsScale.Scale = math.min(1, self.cardsRoom / math.max(1, total - g.GAP))

	for k, item in items do
		local card = self:createCard(item, k)
		table.insert(self.views, card)
		table.insert(self.storeCards, card.card)
	end
end

function MerchantWindow:createCard(data, p: number)
	local g = self.g
	local box = data.box == true
	local size = if box then g.BIG else g.CARD
	local card = StoreCards.card({
		Name = data.id,
		LayoutOrder = box and 100 or p,
		Size = size,
		Theme = v4[data.kind] or "purple",
		TagSize = g.TAG,
		Parent = self.cards
	})

	local innerSize = card.innerSize
	local size2

	if box then
		size2 = g.BIG_ART
	else
		size2 = g.ART
	end

	local v9 = math.floor(size2 * 0.62) + (box and 26 or 14)
	local art = StoreCards.art(card, {
		Center = Vector2.new(innerSize.X / 2, v9),
		Size = size2,
		Icon = v5[data.kind] or "money"
	})

	if data.kind == "crate" then
		local v10 = Crates.series[data.series]

		if v10 then
			PixelUi.art(art, Crates.artOf(v10))
		end
	elseif data.kind == "egg" then
		PetArt.paintEgg(art, data.egg)
	elseif data.kind == "costume" then
		art.ImageTransparency = 1
		local create = Create("Frame", {
			Position = UDim2.fromScale(0.5, 0.98),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = art
		})

		pcall(function()
			CharacterArt.ui(create, wearLook(data), (math.floor(size2 * 1.05))):setPose(CharacterArt.class().idlePose(0))
		end)
	end

	local v10 = v9 + math.floor(size2 * 0.62) + 8
	local text = StoreCards.text
	local v11 = {
		Position = UDim2.fromOffset(8, v10),
		Size = UDim2.fromOffset(innerSize.X - 16, g.NAME + 8),
		Text = data.name,
		ZIndex = 5,
		Parent = card.inner
	}
	local v12

	if box then
		v12 = g.NAME + 2
	else
		v12 = g.NAME
	end

	text(v11, v12)

	local v13 = v10 + (g.NAME + 8)
	local text2 = StoreCards.text({
		Position = UDim2.fromOffset(8, v13),
		Size = UDim2.fromOffset(innerSize.X - 16, g.LINE + 6),
		FontFace = font.bold,
		Text = "",
		ZIndex = 5,
		Parent = card.inner
	}, g.LINE, 2)

	local button = Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -20, 0, g.BUTTON_H),
		Text = withCommas(data.price),
		Icon = "money",
		IconSize = math.floor(g.BUTTON_TEXT * 1.3),
		TextSize = g.BUTTON_TEXT,
		Kind = "buy",
		ZIndex = 6,
		OnClick = function()
			self:buy(data)
		end,
		Parent = card.inner
	})

	button.label.FontFace = font.display

	local text3 = StoreCards.text({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -20, 0, g.BUTTON_H),
		FontFace = font.heavy,
		Text = "",
		Visible = false,
		ZIndex = 6,
		Parent = card.inner
	}, g.LINE + 2, 2)

	local dim = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color7,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
		Parent = card.inner
	})

	local card2 = {
		root = card.root,
		card = card,
		item = data,
		line = text2,
		button = button,
		done = text3,
		dim = dim
	}

	if typeof(data.was) == "number" and data.was > data.price then
		local v14 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -(10 + g.BUTTON_H + 2)),
			Size = UDim2.fromOffset(0, g.LINE + 6),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = card.inner
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		Kit.icon("money", {
			Size = UDim2.fromOffset(g.LINE, g.LINE),
			LayoutOrder = 1,
			ZIndex = 6,
			Parent = v14
		})
		local text4 = StoreCards.text({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			Text = withCommas(data.was),
			TextColor3 = Color3.fromRGB(214, 214, 226),
			LayoutOrder = 2,
			ZIndex = 6,
			Parent = v14
		}, g.LINE + 2, 2)
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.55),
			Size = UDim2.new(1, 6, 0, 3),
			BackgroundColor3 = Color3.fromRGB(240, 50, 60),
			BorderSizePixel = 0,
			Rotation = -8,
			ZIndex = 7,
			Parent = text4
		})

		StoreCards.tag(card, "ON SALE", "right", Color3.fromRGB(232, 48, 58), Color3.new(1, 1, 1))
		card2.wasRow = v14
	end

	card.root.Activated:Connect(function()
		if button.root.Visible then
			self:buy(data)
		end
	end)

	if data.kind == "crate" or data.kind == "egg" then
		local button2 = Kit.button
		local v14 = {
			AnchorPoint = Vector2.new(data.was and 0 or 1, 0),
			Position = 0,
			Size = 0,
			Text = "Odds",
			TextSize = 0,
			Kind = "secondary",
			ZIndex = 7,
			OnClick = 0,
			Parent = 0
		}
		local position

		if data.was then
			position = UDim2.fromOffset(8, 14)
		else
			position = UDim2.new(1, -8, 0, 14)
		end

		v14.Position = position
		v14.Size = UDim2.fromOffset(g.ODDS.X, g.ODDS.Y)

		v14.TextSize = g.ODDS_TEXT

		function v14.OnClick()
			self:openOdds(data)
		end
		v14.Parent = card.inner
		card2.odds = button2(v14)
	end

	if not box then
		return card2
	end

	StoreCards.tag(card, "RARE FIND", "left", color2)

	card2.sparkles = {}

	local frames = PixelUi.frames("fx_deal_sparkle")

	for k, v14 in {
		{ 0.14, 0.12 },
		{ 0.86, 0.36 },
		{ 0.12, 0.5 },
		{ 0.8, 0.08 }
	} do
		local gui

		if frames > 0 then
			local sprite = PixelUi.sprite("fx_deal_sparkle")
			local v15 = sprite and sprite.frames[1] or { 0, 0, 9, 9 }
			gui = PixelUi.image("fx_deal_sparkle", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v14[1], v14[2]),
				Size = UDim2.fromOffset(v15[3] * 3, v15[4] * 3),
				ImageTransparency = 1,
				ZIndex = 4,
				Parent = card.inner
			})
		else
			gui = codeSparkle(card.inner, 6)
			gui.Position = UDim2.fromScale(v14[1], v14[2])
		end

		table.insert(card2.sparkles, {
			gui = gui,
			phase = k * 0.83,
			frames = frames
		})
	end

	return card2
end

function MerchantWindow:paintCards()
	local profile = self.profile
	local money = profile and profile.money or 0

	for _, view in self.views do
		local item = view.item
		local bought = MerchantClock.bought(profile, item.id)
		local v9

		if item.kind == "costume" then
			v9 = self:ownsAll(item)
		else
			v9 = false
		end

		local v10 = item.max <= bought
		local visible = not (v9 or v10)
		view.line.Text = v9 and ""
			or v10 and "Sold out this visit"
			or item.box and "Only 1 per visit"
			or `{bought}/{item.max} this visit`
		view.button.root.Visible = visible
		view.done.Visible = not visible
		view.dim.Visible = not visible
		view.done.Text = v9 and "Already Owned" or "Come back next visit!"
		local done = view.done
		local textColor

		if v9 then
			textColor = Color3.fromRGB(140, 255, 150)
		else
			textColor = Color3.fromRGB(220, 220, 236)
		end

		done.TextColor3 = textColor

		if visible then
			view.button.setKind(item.price <= money and "buy" or "secondary")
		end

		if view.odds then
			view.odds.root.Visible = visible
		end
	end
end

function MerchantWindow:ownsAll(p): boolean
	local costumes = self.profile and self.profile.costumes

	if typeof(costumes) ~= "table" then
		return false
	end

	for _, v9 in p.pieces or {} do
		if not Costumes.owns(costumes, v9) then
			return false
		end
	end

	return true
end

function MerchantWindow:buy(data)
	local profile = self.profile or {}
	local description

	if data.kind == "costume" then
		description = "Sold only by the Mystery Merchant. Find it in Outfits."
	elseif data.kind == "revives" then
		description = "Get back up when you're down in a match."
	elseif data.kind == "boosts" then
		description = "+1,000 diamonds. Use it anytime in a match."
	elseif data.kind == "crate" then
		description = "A crate from a past season. Open it in My Crates."
	elseif data.kind == "egg" and data.box then
		description = "An egg from a past season. Hatch it in Eggs."
	elseif data.kind == "egg" then
		description = "On sale today! Hatch it in Eggs."
	else
		description = ""
	end

	ShopParts.confirm(self.shop.window.root, {
		Name = data.name,
		Description = description,
		Price = data.price,
		Money = profile.money or 0,
		Preview = function(parent)
			drawArt(parent, data, 150)
		end,
		OnConfirm = function()
			self.request:FireServer("MerchantBuy", data.id)
		end
	})
end

function MerchantWindow.onBought(p, p2): boolean
	local id = p2 and p2.id

	if typeof(id) ~= "string" then
		return false
	end

	local v9 = string.match(id, "^crate:(.+)$")

	if v9 and p.lobbyView.menus.Crates then
		p.lobbyView:openMenu("Crates", v9, 1)
		return true
	end

	return false
end

function MerchantWindow:openOdds(data)
	self:closeOdds()
	local g = self.g
	local v9 = {}

	if data.kind == "crate" then
		local v10 = Crates.series[data.series]

		if v10 then
			local profile = self.profile or {}
			local odds = Crates.odds(v10, function(p)
				return Crates.owns(profile, p)
			end, {})

			for _, odd in odds do
				local def = Crates.defOf(odd.item)
				local rarity = Crates.rarityOf(odd.item)
				table.insert(v9, {
					name = def and def.name or odd.item.name or odd.item.id,
					chance = odd.chance,
					color = rarity and rarity.color
				})
			end
		end
	elseif data.kind == "egg" then
		for _, v10 in Pets.odds(data.egg) do
			local v11 = Pets.byId[v10.id]
			local v12 = v11 and Guns.rarities[v11.tier]

			local name = if v11 then v11.name else v10.id
			local v13 = {
				name = name,
				chance = v10.chance,
				color = v12 and v12.color
			}
			table.insert(v9, v13)
		end
	end

	local v10 = g.LINE + 14
	local v11 = math.floor(g.CARD.X * 2.2)
	local v12 = 64 + #v9 * v10 + 20
	local v13 = Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		ZIndex = 20,
		Parent = self.shop.window.root
	})

	v13.Activated:Connect(function()
		self:closeOdds()
	end)
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v11, v12),
		BackgroundTransparency = 0,
		Active = true,
		ZIndex = 21,
		Parent = v13
	})

	Kit.label({
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -32, 0, 40),
		FontFace = font.heavy,
		Text = `{data.name} odds`,
		TextSize = g.NAME + 2,
		Fit = 14,
		Outline = 1.5,
		ZIndex = 22,
		Parent = panel
	})

	for k, v14 in v9 do
		local v15 = 56 + (k - 1) * v10
		Kit.label({
			Position = UDim2.fromOffset(20, v15),
			Size = UDim2.new(0.7, -20, 0, v10),
			FontFace = font.bold,
			Text = v14.name,
			TextSize = g.LINE + 2,
			Fit = 12,
			TextColor3 = v14.color or color.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 22,
			Parent = panel
		})

		local v16 = v14.chance * 100
		local label = Kit.label
		local v17 = {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -20, 0, v15),
			Size = UDim2.new(0.3, -10, 0, v10),
			FontFace = font.heavy,
			Text = 0,
			TextSize = 0,
			Fit = 12,
			TextXAlignment = 0,
			ZIndex = 22,
			Parent = 0
		}
		local text

		if v16 >= 10 or v16 == math.floor(v16) then
			text = `{math.floor(v16 * 10 + 0.5) / 10}%`
		else
			text = `{math.floor(v16 * 100 + 0.5) / 100}%`
		end

		v17.Text = text

		v17.TextSize = g.LINE + 2

		v17.TextXAlignment = Enum.TextXAlignment.Right

		v17.Parent = panel
		label(v17)
	end

	Sounds.play("UIOpen")
	self.oddsCover = v13
end

function MerchantWindow:closeOdds()
	if self.oddsCover then
		self.oddsCover:Destroy()
		self.oddsCover = nil
	end
end

function MerchantWindow:refresh()
	local state, v9 = MerchantClock.state()
	local visible = state == "here"
	local v10 = not visible and {} or MerchantClock.stock(self.profile)

	local boxAllowed = MerchantClock.boxAllowed(self.profile)
	local v11 = {}

	for _, v12 in v10 do
		if not v12.box or boxAllowed then
			table.insert(v11, v12)
		end
	end

	local v12 = MerchantClock.visit()
	local ids = {}

	for _, v13 in v11 do
		table.insert(ids, v13.id)
	end

	local formatted = `{visible}:{v12}:{table.concat(ids, ",")}`

	if formatted ~= self.signature then
		self.signature = formatted
		self:rebuild(v11)
	end

	self.cards.Visible = visible
	self.away.Visible = not visible

	if visible then
		self.timeText.Text = `Leaves in {MerchantClock.timeText(v9)}`
	else
		self.timeText.Text = ""
	end

	local parent = self.timeText.Parent

	if parent.Visible ~= visible then
		parent.Visible = visible
	end

	self.say.Text = not visible and "See you around!" or v3[1]
	self:paintCards()
	self.shop.setMoney(self.profile and self.profile.money or 0)
end

function MerchantWindow:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function MerchantWindow:animate(p: number)
	StoreCards.update(self.storeCards, p)

	for _, lantern in self.lanterns do
		local midpoint = (math.sin(p * 1.3 + lantern.phase) + 1) / 2
		lantern.glow.ImageTransparency = midpoint * 0.12 + 0.66
	end

	for _, view in self.views do
		for _, v9 in view.sparkles or {} do
			local v10 = (p + v9.phase) % 1.3
			local frame2 = math.floor(v10 * 7) + 1
			local v11

			if v9.frames > 0 then
				v11 = frame2 <= v9.frames
			else
				v11 = false
			end

			if v9.frames > 0 then
				if v11 and v9.frame ~= frame2 then
					PixelUi.paint(v9.gui, "fx_deal_sparkle", frame2)
				end

				if not v11 then
					frame2 = nil
				end

				v9.frame = frame2
				local imageTransparency = v11 and 0 or 1

				if v9.gui.ImageTransparency ~= imageTransparency then
					v9.gui.ImageTransparency = imageTransparency
				end
			else
				local v12 = v10 < 0.4

				for _, frame in v9.gui:GetChildren() do
					if frame:IsA("Frame") then
						frame.BackgroundTransparency = v12 and 0 or 1
					end
				end
			end
		end
	end
end

function MerchantWindow:open()
	self.profile = self.lobbyView.profile or self.profile
	self.signature = nil
	self:refresh()
	self.shop.open()

	if MerchantClock.state() == "here" then
		self.request:FireServer("MerchantOpen")
	end

	self.openToken = (self.openToken or 0) + 1
	local openToken = self.openToken
	local lastTime = os.clock()
	local v9 = 1
	local renderSteppedConnection = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		if self.openToken ~= openToken or not (self:isOpen() and self.shop.root.Parent) then
			renderSteppedConnection:Disconnect()
			return
		end

		self:animate(os.clock() - lastTime)
		v9 -= dt

		if v9 <= 0 then
			v9 = 1
			self:refresh()
		end
	end)
end

function MerchantWindow:close()
	self.openToken = (self.openToken or 0) + 1
	self:closeOdds()
	self.shop.close()
end

function MerchantWindow.isOpen(p)
	return p.shop.isOpen()
end

return MerchantWindow