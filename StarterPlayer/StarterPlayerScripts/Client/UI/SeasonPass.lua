local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Weekend

if ReplicatedStorage.Shared.Defs:FindFirstChild("Weekend") then
	Weekend = require(ReplicatedStorage.Shared.Defs.Weekend)
else
	Weekend = nil
end

local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Weekly = require(ReplicatedStorage.Shared.Defs.Weekly)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Net = require(ReplicatedStorage.Shared.Net)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Haptics = require(script.Parent.Parent.Haptics)
local Look = require(script.Parent.Parent.Look)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PetArt = require(script.Parent.PetArt)
local PixelUi = require(script.Parent.PixelUi)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(14, 12, 20)
local color4 = Color3.fromRGB(255, 208, 84)
local color5 = Color3.fromRGB(150, 255, 72)
local color6 = Color3.fromRGB(172, 92, 255)
local color7 = Color3.fromRGB(255, 120, 214)
local color8 = Color3.new(0, 0, 0)

local v = {
	cards = "purple",
	edge = Color3.fromRGB(214, 172, 255),
	title = Color3.fromRGB(220, 182, 255),
	barFrom = color6,
	barTo = color7,
	medal = Color3.fromRGB(150, 92, 232),
	medalTop = Color3.fromRGB(186, 120, 255),
	medalBottom = Color3.fromRGB(78, 30, 170),
	current = Color3.fromRGB(214, 110, 244),
	currentTop = Color3.fromRGB(255, 150, 230),
	currentBottom = Color3.fromRGB(150, 60, 255),
	soft = Color3.fromRGB(170, 150, 255),
	scroll = Color3.fromRGB(200, 170, 255)
}

local v2 = { ice = Color3.fromRGB(226, 216, 255) }

local function themeOf(season)
	if not season.cards then
		return v
	end

	local tint = season.tint
	return {
		cards = season.cards,
		edge = tint:Lerp(color2, 0.45),
		title = tint:Lerp(color2, 0.65),
		barFrom = tint,
		barTo = tint:Lerp(v2[season.cards] or color4, 0.45),
		medal = tint:Lerp(color8, 0.1),
		medalTop = tint:Lerp(color2, 0.25),
		medalBottom = tint:Lerp(color8, 0.4),
		current = tint:Lerp(color2, 0.25),
		currentTop = tint:Lerp(color2, 0.45),
		currentBottom = tint:Lerp(color8, 0.2),
		soft = tint:Lerp(color2, 0.55),
		scroll = tint:Lerp(color2, 0.6)
	}
end

local vector2 = Vector2.new(1100, 508)
local v3 = 20

local vector2_2 = Vector2.new(300, vector2.Y - v3)

local v4 = {
	{ 0, 72, 0.15 },
	{ 72, 69, 0.45 },
	{ 141, 69, 0.78 }
}
local v5 = {
	{ 0, 93, 0.12 },
	{ 93, 93, 0.42 },
	{ 186, 93, 0.78 }
}
local v6 = v3 + vector2_2.X + 16
local v7 = vector2.X - v6 - v3
local v8 = 92
local v9 = 360
local v10 = 100
local v11 = 318
local v12 = 92
local v13 = 108
local vector2_3 = Vector2.new(96, 118)

local v14 = 14
local v15 = 156
local v16 = 180

local v17 = {
	outfit = { height = 84, feet = 80 },
	boots = { height = 300, feet = 82 }
}

local function bonusWidth() -- 3 equivalent calls inferred from this helper
	return v13 * 2 - 12
end
local v18 = 12 + Season.maxTier * v13 + 12 + bonusWidth() + 22 -- inferred equivalent call
local color9 = Color3.fromRGB(255, 236, 150)
local color10 = Color3.fromRGB(255, 246, 210)
local v19 = v10 + v11 + 8
local v20 = 30
local v21 = 38
local color11 = Color3.fromRGB(255, 214, 80)

local v22 = Kit.touchSize(62, 72)
local v23 = Kit.touchSize(20, 22)
local v24 = Kit.touchSize(13, 16)

local v25 = 8
local v26 = 230

local v27 = false
local function useCompactLayout()
	v27 = true
	vector2 = Vector2.new(1176, 292)
	v3 = 12
	v6 = v3 + 300 + 12
	v7 = vector2.X - v6
	v8 = 84
	v9 = 330
	v10 = 88
	v11 = vector2.Y - v10
	v12 = 150
	v13 = 136
	vector2_3 = Vector2.new(128, 86)
	v14 = 2
	v15 = 96
	v16 = 104
	v18 = 12 + Season.maxTier * v13 + 12 + bonusWidth() + 22 -- inferred equivalent call
	v20 = 40
	v21 = 46
	v22 = 120
	v23 = 34
	v24 = 30
	v25 = 6
	v26 = 420
end

local SeasonPass = {}
SeasonPass.__index = SeasonPass

local function rewardIcon(data)
	if data.kind == "money" then
		return if data.amount >= 8000 then "moneyStack" else "money"
	elseif data.kind == "revives" then
		if data.amount >= 3 then
			return "reviveTickets5"
		end

		return "reviveTicket"
	else
		if data.kind == "boost" then
			return "diamondBoost"
		end

		if data.kind == "crate" then
			local v28 = Crates.series[data.series]
			return if v28 then v28.icon else "crate"
		else
			if data.kind ~= "egg" then
				return "wardrobe"
			end

			local egg = Pets.eggOf(data.key)
			return if egg then egg.icon else "egg_Camp"
		end
	end
end

local function rewardName(data)
	local amount = data.amount or 1

	if data.kind == "money" then
		return `{withCommas(amount)} Money`
	end

	if data.kind == "revives" then
		if amount == 1 then
			return "Revive Ticket"
		end

		return `{amount} Revive Tickets`
	elseif data.kind == "boost" then
		if amount == 1 then
			return "Diamond Boost"
		end

		return `{amount} Diamond Boosts`
	elseif data.kind == "crate" then
		local v28 = Crates.series[data.series]
		local selected = not v28 and "Crate" or v28.name

		if amount > 1 then
			return `{amount} {selected}s`
		end

		return selected
	elseif data.kind == "egg" then
		local egg = Pets.eggOf(data.key)
		local selected = not egg and "Egg" or egg.name

		if amount > 1 then
			return `{amount} {selected}s`
		end

		return selected
	else
		local item = Costumes.itemOf(data.id)
		return if item then item.name else "Costume"
	end
end

local function rewardDescription(reward)
	if reward.kind == "money" then
		if not reward.swapped then
			return "Spend it on guns, upgrades and classes at camp."
		end

		if reward.egg then
			return "Given as Money instead of an egg."
		end

		return "Given as Money instead of a crate."
	else
		if reward.kind == "revives" then
			return "Get back up instantly when you're down."
		end

		if reward.kind == "boost" then
			return "+1,000 diamonds. Use it anytime in a match."
		end

		if reward.kind == "crate" then
			return "Open it at camp with the Crates button."
		end

		if reward.kind == "egg" then
			return "Hatch it at the Egg Nest in camp."
		end

		local price = Costumes.priceOf(reward.id)

		if price then
			return `Wear it in Outfits. Already have it? You get {withCommas(price)} Money instead.`
		end

		return "A season costume. Wear it in Outfits."
	end
end

local function rewardLabel(p)
	if p.kind == "money" then
		return withCommas(p.amount)
	end

	if p.kind == "revives" or p.kind == "boost" or (p.kind == "crate" or p.kind == "egg") and p.amount > 1 then
		return `x{p.amount}`
	end

	return rewardName(p)
end

local function timeText(p: number) -- 2 equivalent calls inferred from this helper
	local v28 = math.max(0, (math.floor(p)))
	local v29 = v28 // 86400
	local v30 = v28 % 86400 // 3600
	local v31 = v28 % 3600 // 60

	if v29 > 0 then
		return `{v29}d {v30}h`
	end

	if v30 > 0 then
		return `{v30}h {v31}m`
	end

	return `{v31}m {v28 % 60}s`
end

local function now()
	return workspace:GetServerTimeNow()
end

function SeasonPass.new(page, windowScale, lobbyView)
	local object = setmetatable({}, SeasonPass)
	object.page = page
	object.windowScale = windowScale
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.time = 0
	object.columns = {}
	object.optimistic = {}
	object.season = Season.current(now())

	object.builtSeason = object.season
	object.theme = themeOf(object.season)
	object.view = nil
	object.swap = nil
	object.lastPremium = nil
	object.shownXp = nil
	object.nextClock = 0
	object.pixel = PixelUi.on()
	object.compact = Kit.compact()

	if object.compact and not v27 then
		useCompactLayout()
	end

	if object.compact then
		object:buildCompactSide()
	else
		object:buildPoster()
	end

	object:buildHeader()
	object:buildTrack()

	if not object.compact then
		object:buildFooter()
	end

	object:buildTooltip()
	object.priceConnection = Purchases.onPrice(function()
		object:refreshPrices()
	end)
	table.insert(lobbyView.connections, object.priceConnection)

	object.policyConnection = Purchases.onPolicy(function()
		if not object.destroyed and object.profile then
			object:refresh(object.profile)
		end
	end)
	table.insert(lobbyView.connections, object.policyConnection)
	Purchases.loadPrices()
	object:refreshPrices()
	return object
end

function SeasonPass:destroy()
	self.destroyed = true
	self.priceConnection:Disconnect()
	self.policyConnection:Disconnect()
end

function SeasonPass:buildPoster()
	local season = self.season
	local pixel = self.pixel
	local v28 = not pixel and 4 or StoreCards.PIXEL_BORDER
	local parent = Create("Frame", {
		Name = "Poster",
		Position = UDim2.fromOffset(v3, 0),
		Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
		BackgroundColor3 = color3,
		BackgroundTransparency = pixel and 1 or 0,
		BorderSizePixel = 0,
		Parent = self.page
	})

	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(v28, v28),
		Size = UDim2.new(1, -v28 * 2, 1, -v28 * 2),
		BackgroundColor3 = Color3.fromRGB(20, 12, 36),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = parent
	})

	local edge = self.theme.edge

	if pixel then
		PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = edge,
			ZIndex = 2,
			Parent = parent
		})
	else
		Create("UIStroke", {
			Color = edge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent2
		})
	end

	local create = Create("ImageLabel", {
		Name = "Art",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = season.poster,
		ScaleType = Enum.ScaleType.Crop,
		Parent = parent2
	})

	PixelUi.art(create, season.pixelPoster or "poster_Season", Enum.ScaleType.Crop)

	if pixel then
		for _, v29 in v4 do
			Create("Frame", {
				Position = UDim2.fromOffset(0, v29[1]),
				Size = UDim2.new(1, 0, 0, v29[2]),
				BackgroundColor3 = Color3.fromRGB(14, 6, 30),
				BackgroundTransparency = v29[3],
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = parent2
			})
		end

		for _, v29 in v5 do
			Create("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, -v29[1]),
				Size = UDim2.new(1, 0, 0, v29[2]),
				BackgroundColor3 = Color3.fromRGB(10, 4, 22),
				BackgroundTransparency = v29[3],
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = parent2
			})
		end
	else
		Create("Frame", {
			Size = UDim2.new(1, 0, 0, 210),
			BackgroundColor3 = Color3.fromRGB(14, 6, 30),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = parent2
		}, { Create("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.05),
					NumberSequenceKeypoint.new(0.55, 0.45),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) })

		Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 280),
			BackgroundColor3 = Color3.fromRGB(10, 4, 22),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = parent2
		}, { Create("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.4, 0.3),
					NumberSequenceKeypoint.new(1, 0.04)
				})
			}) })
	end

	local parent3

	if pixel then
		parent3 = PixelUi.image("ui_ribbon", {
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(0, 28),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = season.tint,
			ZIndex = 4,
			Parent = parent2
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
			Parent = parent3
		})
	else
		parent3 = Create("Frame", {
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(0, 28),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = season.tint,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = parent2
		}, {
			Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
		})
	end

	StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = string.upper(season.name),
		ZIndex = 5,
		Parent = parent3
	}, Kit.touchSize(16, 20), 2)
	local text = StoreCards.text({
		Position = UDim2.fromOffset(12, 46),
		Size = UDim2.new(1, -24, 0, 88),
		FontFace = font.display,
		Text = string.upper(season.title),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LineHeight = 0.92,
		ZIndex = 5,
		Parent = parent2
	}, 40, 3.5)

	Create("UIGradient", {
		Rotation = 90,
		Color = PixelUi.gradient(color2, self.theme.title),
		Parent = text
	})
	local parent4

	if pixel then
		parent4 = PixelUi.image("ui_pill", {
			Position = UDim2.fromOffset(12, 134),
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageTransparency = 0.2,
			ZIndex = 4,
			Parent = parent2
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 14),
			Parent = parent4
		})
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = parent4
		})
	else
		parent4 = Create("Frame", {
			Position = UDim2.fromOffset(12, 136),
			Size = UDim2.fromOffset(0, 26),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(16, 8, 30),
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = parent2
		}, {
			Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 10) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})
	end

	Kit.icon("clock", {
		Size = UDim2.fromOffset(20, 20),
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = parent4
	})
	self.timeLabel = StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = parent4
	}, Kit.touchSize(16, 20), 2)

	local v29 = Create("Frame", {
		Name = "PremiumBuy",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -8),
		Size = UDim2.new(1, 0, 0, 186),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent2
	})

	self.premiumBuy = v29

	self.swapNote = StoreCards.text({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -198),
		Size = UDim2.new(1, -24, 0, 44),
		FontFace = font.bold,
		Text = "On your account, Premium crates and eggs become 6,000 Money each.",
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		Visible = false,
		ZIndex = 5,
		Parent = parent2
	}, Kit.touchSize(15, 19), 2)
	local text2 = StoreCards.text({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 0, 30),
		FontFace = font.display,
		Text = "PREMIUM PASS",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
		Parent = v29
	}, 26, 3)

	Create("UIGradient", {
		Rotation = 90,
		Color = PixelUi.gradient(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 176, 40)),
		Parent = text2
	})

	self.perkLabels = {}
	self.perkRows = {}
	local function perkRow(flag: boolean)
		local parent5 = Create("Frame", {
			Position = UDim2.fromOffset(12, 34),
			Size = UDim2.new(1, -24, 0, 22),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = v29
		})

		Kit.icon("check", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(18, 18),
			ZIndex = 5,
			Parent = parent5
		})

		return parent5, (StoreCards.text({
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -24 - (not flag and 0 or v22 + 6), 1, 0),
			FontFace = font.bold,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
			Parent = parent5
		}, Kit.touchSize(15, 19), 2))
	end

	for i = 1, 3 do
		local v30, v31 = perkRow(i == 1)
		self.perkRows[i] = v30
		self.perkLabels[i] = v31

		if i == 1 then
			self.oddsChip = self:createOddsChip(v30)
		end
	end

	local eggRow, eggLabel = perkRow(true)
	eggRow.Visible = false
	self.eggRow = eggRow
	self.eggLabel = eggLabel
	self.eggOddsChip = self:createOddsChip(eggRow, true)
	self.premiumButton = StoreCards.buyButton({
		Position = UDim2.fromOffset(12, 116),
		Size = UDim2.new(1, -24, 0, 62),
		TextSize = 30,
		IconSize = 32,
		ZIndex = 4,
		Parent = v29
	}, function()
		Purchases.prompt("SeasonPremium", self.unlockText and "SeasonLine" or "SeasonTab")
	end)
	self.premiumButton.face.SelectionOrder = -5
	local v30

	if pixel then
		v30 = Create("Frame", {
			Name = "PremiumOwned",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -16),
			Size = UDim2.new(1, -24, 0, 112),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 4,
			Parent = parent2
		})

		self.premiumOwned = v30
		self.premiumOwnedScale = Create("UIScale", { Parent = v30 })
		PixelUi.image("ui_card_tint", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = Color3.fromRGB(255, 196, 56),
			ZIndex = 0,
			Parent = v30
		})
	else
		v30 = Create("Frame", {
			Name = "PremiumOwned",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -16),
			Size = UDim2.new(1, -24, 0, 112),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 4,
			Parent = parent2
		}, {
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(Color3.fromRGB(255, 214, 66), Color3.fromRGB(226, 120, 22))
			}),
			Create("UIStroke", {
				Color = color3,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		self.premiumOwned = v30
		self.premiumOwnedScale = Create("UIScale", { Parent = v30 })
	end

	Kit.icon("vip", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.fromOffset(46, 46),
		ZIndex = 5,
		Parent = v30
	})

	StoreCards.text({
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 0, 28),
		FontFace = font.display,
		Text = "PREMIUM UNLOCKED",
		ZIndex = 5,
		Parent = v30
	}, 22, 3)

	StoreCards.text({
		Position = UDim2.fromOffset(8, 80),
		Size = UDim2.new(1, -16, 0, 22),
		FontFace = font.bold,
		Text = "Every premium reward is yours to claim!",
		TextScaled = true,
		ZIndex = 5,
		Parent = v30
	}, 14, 2)

	self.closedLabel = StoreCards.text({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -20),
		Size = UDim2.new(1, -24, 0, 60),
		Text = "",
		TextWrapped = true,
		Visible = false,
		ZIndex = 5,
		Parent = parent2
	}, 18, 2)
end

function SeasonPass:buildCompactSide()
	local season = self.season
	local parent = Create("Frame", {
		Name = "Side",
		Position = UDim2.fromOffset(v3, 0),
		Size = UDim2.fromOffset(300, vector2.Y),
		BackgroundTransparency = 1,
		Parent = self.page
	})

	local image = PixelUi.image("ui_ribbon", {
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		ImageColor3 = season.tint,
		Parent = parent
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
		Parent = image
	})
	StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = string.upper(season.name),
		Parent = image
	}, 30, 2)

	local parent2 = Create(
		"Frame",
		{
			Position = UDim2.fromOffset(0, 44),
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 1,
			Parent = parent
		},
		{ Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)

	Kit.icon("clock", { Size = UDim2.fromOffset(30, 30), LayoutOrder = 1, Parent = parent2 })
	self.timeLabel = StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		LayoutOrder = 2,
		Parent = parent2
	}, 30, 2)

	local v28 = Create("Frame", {
		Name = "PremiumBuy",
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 0, 128),
		BackgroundTransparency = 1,
		Parent = parent
	})

	self.premiumBuy = v28
	local parent3 = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Parent = v28
	})

	local text = StoreCards.text({
		Size = UDim2.new(1, -(v22 + 8), 1, 0),
		FontFace = font.display,
		Text = "PREMIUM",
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent3
	}, 30, 3)

	Create("UIGradient", {
		Rotation = 90,
		Color = PixelUi.gradient(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 176, 40)),
		Parent = text
	})

	self.perkLabels = {}

	for i = 1, 3 do
		self.perkLabels[i] = Kit.label({ Visible = false, Parent = v28 })
	end

	self.oddsChip = self:createOddsChip(parent3)
	self.premiumButton = StoreCards.buyButton({
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 72),
		TextSize = 40,
		IconSize = 40,
		Parent = v28
	}, function()
		Purchases.prompt("SeasonPremium", self.unlockText and "SeasonLine" or "SeasonTab")
	end)
	self.premiumButton.face.SelectionOrder = -5

	local v29 = Create("Frame", {
		Name = "PremiumOwned",
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 0, 128),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Parent = parent
	})

	self.premiumOwned = v29
	self.premiumOwnedScale = Create("UIScale", { Parent = v29 })
	PixelUi.image("ui_card_tint", {
		Size = UDim2.fromScale(1, 1),
		ImageColor3 = Color3.fromRGB(255, 196, 56),
		ZIndex = 0,
		Parent = v29
	})

	Kit.icon("vip", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(48, 48),
		Parent = v29
	})

	StoreCards.text({
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(1, 0, 0, 34),
		FontFace = font.display,
		Text = "PREMIUM",
		Parent = v29
	}, 30, 3)

	StoreCards.text({
		Position = UDim2.fromOffset(0, 92),
		Size = UDim2.new(1, 0, 0, 34),
		FontFace = font.display,
		Text = "UNLOCKED",
		Parent = v29
	}, 30, 3)

	self.closedLabel = StoreCards.text({
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 0, 128),
		Text = "",
		TextWrapped = true,
		Visible = false,
		Parent = parent
	}, 30, 2)

	self.footerHint = Kit.label({ Visible = false, Parent = parent })
	self.claimAll = Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 72),
		Kind = "primary",
		Text = "Claim All",
		Icon = "check",
		TextSize = 30,
		OnClick = function()
			self:claimEverything()
		end,
		Parent = parent
	})

	self.claimAll.face.SelectionOrder = -6
end

function SeasonPass:buildHeader()
	local parent = Create("Frame", {
		Name = "Header",
		Position = UDim2.fromOffset(v6, 0),
		Size = UDim2.fromOffset(v7, v8),
		BackgroundTransparency = 1,
		Parent = self.page
	})

	local pixel = self.pixel
	local parent2

	if pixel then
		local v28 = self.compact and 72 or 86
		parent2 = Create("Frame", {
			Position = UDim2.fromOffset(0, self.compact and 6 or 2),
			Size = UDim2.fromOffset(v28, v28),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = parent
		})

		self.medalScale = Create("UIScale", { Parent = parent2 })
		PixelUi.image("ui_card_tint", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = self.theme.medal,
			ZIndex = 0,
			Parent = parent2
		})

		PixelUi.image("ui_card_selected", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			Parent = parent2
		})
	else
		parent2 = Create("Frame", {
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.fromOffset(86, 86),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			Parent = parent
		}, {
			Create("UICorner", { CornerRadius = Style.radius.round }),
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(self.theme.medalTop, self.theme.medalBottom)
			}),
			Create("UIStroke", {
				Color = color4,
				Thickness = 4,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		self.medalScale = Create("UIScale", { Parent = parent2 })
	end

	if not self.compact then
		StoreCards.text(
			{
				Position = UDim2.fromOffset(0, 10),
				Size = UDim2.new(1, 0, 0, Kit.touchSize(16, 19)),
				Text = "TIER",
				Parent = parent2
			},
			Kit.touchSize(14, 17),
			2
		)
	end

	self.tierNumber = StoreCards.text({
		Position = UDim2.fromOffset(0, self.compact and 10 or 24),
		Size = UDim2.new(1, 0, 0, 50),
		FontFace = font.display,
		Text = "1",
		Parent = parent2
	}, self.compact and 44 or 42, 3)

	local v28 = self.compact and 86 or 100
	self.tierTitle = StoreCards.text({
		Position = UDim2.fromOffset(v28, self.compact and 2 or 0),
		Size = UDim2.fromOffset(v9, self.compact and 36 or 34),
		FontFace = font.display,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	}, self.compact and 30 or 26, 3)

	self.weekendTag = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(v28 + v9, self.compact and 2 or 0),
		Size = UDim2.fromOffset(self.compact and 260 or 214, self.compact and 36 or 32),
		BackgroundColor3 = Color3.fromRGB(226, 60, 160),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 4,
		Parent = parent
	}, { Create("UIStroke", {
			Color = color4,
			Thickness = 2.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	StoreCards.text({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "2x XP this weekend!",
		TextColor3 = Color3.fromRGB(255, 236, 140),
		ZIndex = 5,
		Parent = self.weekendTag
	}, self.compact and 24 or 19, 2)
	local v29 = self.compact and 42 or 36
	local v30 = self.compact and 34 or 24
	local parent3

	if pixel then
		local bar = Kit.bar({
			Position = UDim2.fromOffset(v28, v29),
			Size = UDim2.fromOffset(v9, v30),
			Color = self.theme.barFrom:Lerp(self.theme.barTo, 0.5),
			Trail = false,
			Parent = parent
		})

		parent3 = bar.root
		self.barFill = bar.fill
		self.barFill.Size = UDim2.fromScale(0, 1)
		self.barFill.Visible = false
	else
		parent3 = Create("Frame", {
			Position = UDim2.fromOffset(v28, v29),
			Size = UDim2.fromOffset(v9, v30),
			BackgroundColor3 = Color3.fromRGB(16, 12, 28),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = parent
		}, { Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })

		self.barFill = Create(
			"Frame",
			{
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				Parent = parent3
			},
			{ Create("UIGradient", {
					Color = ColorSequence.new(self.theme.barFrom, self.theme.barTo)
				}) }
		)

		Create("Frame", {
			Size = UDim2.fromScale(1, 0.42),
			BackgroundColor3 = color2,
			BackgroundTransparency = 0.72,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = self.barFill
		})
	end

	self.barLabel = StoreCards.text({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "",
		ZIndex = 3,
		Parent = parent3
	}, self.compact and 30 or Kit.touchSize(16, 20), 2)
	local label = Kit.label
	local v31 = {
		Visible = not self.compact,
		Position = UDim2.fromOffset(100, 64),
		Size = UDim2.fromOffset(v9 + 40, 22),
		FontFace = font.medium,
		Text = 0,
		TextSize = 0,
		Fit = 12,
		TextColor3 = 0,
		TextXAlignment = 0,
		Parent = 0
	}
	local text

	if PixelUi.on() then
		text = `XP: {Season.waveXp} per wave, {Weekly.xpPerStar} per quest star`
	else
		text = `Earn XP: {Season.waveXp} per wave (max {Season.matchXpCap} per match), {Weekly.xpPerStar} per quest star`
	end

	v31.Text = text

	v31.TextSize = Kit.touchSize(14, 18)

	v31.TextColor3 = color.textDim
	v31.TextXAlignment = Enum.TextXAlignment.Left
	v31.Parent = parent
	label(v31)

	self.tierButtons = {}

	for k, v32 in { "SeasonTier1", "SeasonTier10" } do
		local v37 = self.compact and 196 or 118
		local v38 = Create("Frame", {
			Position = UDim2.fromOffset(v7 - (3 - k) * (v37 + 4) + 4, 0),
			Size = UDim2.fromOffset(v37, v8),
			BackgroundTransparency = 1,
			Parent = parent
		})

		StoreCards.text({
			Position = UDim2.fromOffset(0, self.compact and 0 or 4),
			Size = UDim2.new(1, 0, 0, self.compact and 32 or 22),
			Text = k == 1 and "+1 TIER" or "+10 TIERS",
			Parent = v38
		}, self.compact and 30 or Kit.touchSize(16, 20), 2)
		local buyButton = StoreCards.buyButton({
			Position = UDim2.fromOffset(0, self.compact and 34 or 28),
			Size = UDim2.fromOffset(v37, 48),
			TextSize = self.compact and 30 or 24,
			IconSize = self.compact and 30 or 24,
			Parent = v38
		}, function()
			Purchases.prompt(v32, "SeasonTab")
		end)
		self.tierButtons[k] = { column = v38, button = buyButton, key = v32 }
	end

	local v32 = self.compact and 396 or 240
	self.tierBlocked = StoreCards.text({
		Position = UDim2.fromOffset(v7 - v32, 0),
		Size = UDim2.fromOffset(v32, v8),
		Text = "Tier skips can't be bought on your account.",
		TextWrapped = true,
		Visible = false,
		Parent = parent
	}, self.compact and 30 or Kit.touchSize(16, 20), 2)
end

function SeasonPass:buildTrack()
	local pixel = self.pixel
	local parent

	if pixel then
		parent = Kit.inset({
			Name = "Track",
			Position = UDim2.fromOffset(v6, v10),
			Size = UDim2.fromOffset(v7, v11),
			BackgroundTransparency = 0.05,
			Parent = self.page
		})

		StoreCards.pixelPattern({
			ImageColor3 = self.theme.soft,
			ImageTransparency = 0.93,
			Parent = parent
		})
	else
		parent = Create("Frame", {
			Name = "Track",
			Position = UDim2.fromOffset(v6, v10),
			Size = UDim2.fromOffset(v7, v11),
			BackgroundColor3 = Color3.fromRGB(16, 18, 30),
			BorderSizePixel = 0,
			Parent = self.page
		}, { Create("UIStroke", {
				Color = color3,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })

		Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = StoreCards.PATTERN,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(84, 84),
			ImageColor3 = self.theme.soft,
			ImageTransparency = 0.93,
			Parent = parent
		})
	end

	local function laneLabel(p: number, p2: string, p3: string, text: string, color12: Color3)
		local v28 = StoreCards.THEMES[p2]
		local parent2

		if pixel then
			parent2 = PixelUi.image("ui_card_tint", {
				Position = UDim2.fromOffset(8, p),
				Size = UDim2.fromOffset(v12 - 14, vector2_3.Y),
				ImageColor3 = StoreCards.pixelColor(v28):Lerp(color.panel, 0.38),
				Parent = parent
			})
		else
			parent2 = Create("Frame", {
				Position = UDim2.fromOffset(8, p),
				Size = UDim2.fromOffset(v12 - 14, vector2_3.Y),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				Parent = parent
			}, {
				Create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new(v28.top:Lerp(color.panel, 0.35), v28.bottom:Lerp(color.panel, 0.4))
				}),
				Create("UIStroke", {
					Color = color3,
					Thickness = 3,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				})
			})
		end

		local icon = Kit.icon
		local v29 = {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, self.compact and 4 or 14),
			Size = 0,
			Parent = 0
		}
		local size

		if self.compact then
			size = UDim2.fromOffset(42, 42)
		else
			size = UDim2.fromOffset(54, 54)
		end

		v29.Size = size
		v29.Parent = parent2
		icon(p3, v29)

		return parent2, (StoreCards.text({
			Position = UDim2.fromOffset(0, self.compact and 48 or 74),
			Size = UDim2.new(1, 0, 0, self.compact and 32 or 24),
			FontFace = font.display,
			Text = text,
			TextColor3 = color12,
			Parent = parent2
		}, self.compact and 30 or Kit.touchSize(16, 20), 2))
	end

	local parent2 = laneLabel(v16, self.theme.cards, "seasonPass", "PREMIUM", color4)
	laneLabel(v14, "slate", "seasonTier", "FREE", color2)
	local icon = Kit.icon
	local anchorPoint

	if self.compact then
		anchorPoint = Vector2.new(1, 0)
	else
		anchorPoint = Vector2.new(0.5, 0)
	end

	local position

	if self.compact then
		position = UDim2.new(1, -4, 0, 4)
	else
		position = UDim2.new(0.5, 0, 0, 92)
	end

	local size

	if self.compact then
		size = UDim2.fromOffset(28, 28)
	else
		size = UDim2.fromOffset(20, 20)
	end

	self.laneLock = icon("lock", {
		AnchorPoint = anchorPoint,
		Position = position,
		Size = size,
		Parent = parent2
	})

	local v28 = Create("ScrollingFrame", {
		Name = "Tiers",
		Position = UDim2.fromOffset(v12, 0),
		Size = UDim2.new(1, -v12, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(v18, 0),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = self.theme.scroll,
		HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Selectable = false,
		Parent = parent
	})

	self.scroll = v28

	local columnCenter = self:columnCenter(1)
	local columnCenter2 = self:columnCenter(Season.maxTier)

	if pixel then
		self.stripFill = Kit.bar({
			Position = UDim2.fromOffset(columnCenter, v15 - 9),
			Size = UDim2.fromOffset(columnCenter2 - columnCenter, 18),
			Color = self.theme.barFrom:Lerp(self.theme.barTo, 0.5),
			Trail = false,
			Parent = v28
		}).fill
		self.stripFill.Size = UDim2.fromScale(0, 1)
		self.stripFill.Visible = false
	else
		local parent3 = Create("Frame", {
			Position = UDim2.fromOffset(columnCenter, v15 - 6),
			Size = UDim2.fromOffset(columnCenter2 - columnCenter, 12),
			BackgroundColor3 = Color3.fromRGB(8, 8, 16),
			BorderSizePixel = 0,
			Parent = v28
		}, { Create("UIStroke", {
				Color = color3,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })

		self.stripFill = Create(
			"Frame",
			{
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				Parent = parent3
			},
			{ Create("UIGradient", {
					Color = ColorSequence.new(self.theme.barFrom, self.theme.barTo)
				}) }
		)
	end

	for i = 1, Season.maxTier do
		local columnCenter3 = self:columnCenter(i)
		local gradient = nil
		local stroke = nil
		local ring = nil
		local v29

		if pixel then
			v29 = PixelUi.image("ui_card_tint", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(columnCenter3, v15),
				Size = UDim2.fromOffset(v20, v20),
				ZIndex = 3,
				Parent = v28
			})

			ring = PixelUi.image("ui_card_selected", {
				Size = UDim2.fromScale(1, 1),
				Visible = false,
				ZIndex = 0,
				Parent = v29
			})
		else
			v29 = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(columnCenter3, v15),
				Size = UDim2.fromOffset(v20, v20),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = v28
			}, { Create("UICorner", { CornerRadius = Style.radius.round }) })

			gradient = Create("UIGradient", { Rotation = 90, Parent = v29 })
			stroke = Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Parent = v29
			})
		end

		local v30 = {
			badge = v29,
			gradient = gradient,
			stroke = stroke,
			ring = ring,
			label = StoreCards.text({
				Size = UDim2.fromScale(1, 1),
				FontFace = font.display,
				Text = tostring(i),
				ZIndex = 4,
				Parent = v29
			}, self.compact and 30 or Kit.touchSize(15, 19), 2)
		}
		v30.premium = self:createCard(i, "premium", columnCenter3, v16)
		v30.free = self:createCard(i, "free", columnCenter3, v14)
		self.columns[i] = v30
	end

	self:createBonusCard()
end

function SeasonPass:createBonusCard()
	local compact = self.compact
	local v28 = self:columnCenter(Season.maxTier) + v13 / 2 + 12
	local v29 = v14
	local v30 = v16 + vector2_3.Y - v14
	local card = StoreCards.card({
		Name = "Bonus",
		Position = UDim2.fromOffset(v28, v29),
		Size = Vector2.new(bonusWidth(), v30), -- inferred equivalent call
		Theme = "gold",
		Parent = self.scroll
	})

	card.root.SelectionOrder = Season.maxTier + 1
	local innerSize = card.innerSize
	local v31 = compact and 30 or Kit.touchSize(24, 28)
	local v32 = compact and 26 or Kit.touchSize(15, 19)
	card.title = StoreCards.text({
		Position = UDim2.fromOffset(0, compact and 2 or 6),
		Size = UDim2.new(1, 0, 0, compact and 34 or 30),
		FontFace = font.display,
		Text = "BONUS",
		TextColor3 = color9,
		ZIndex = 5,
		Parent = card.inner
	}, v31, 2)

	local touch = compact or Kit.isTouch()
	card.touch = touch

	if not touch then
		card.every = StoreCards.text({
			Position = UDim2.fromOffset(0, 36),
			Size = UDim2.new(1, 0, 0, 20),
			FontFace = font.heavy,
			Text = `Every {withCommas(Season.bonusEvery)} XP`,
			TextColor3 = color10,
			ZIndex = 5,
			Parent = card.inner
		}, v32, 2)
	end

	card.artY = compact and 70 or 104
	card.artSize = compact and 56 or 70
	card.label = StoreCards.text({
		Position = UDim2.fromOffset(0, card.artY + card.artSize / 2 + 4),
		Size = UDim2.new(1, 0, 0, compact and 32 or 28),
		FontFace = font.display,
		Text = "",
		ZIndex = 5,
		Parent = card.inner
	}, compact and 30 or Kit.touchSize(22, 26), 2)
	card.complete = StoreCards.text({
		Position = UDim2.fromOffset(0, card.artY + card.artSize / 2 + 2),
		Size = UDim2.new(1, 0, 0, 40),
		FontFace = font.display,
		Text = "COMPLETE",
		TextColor3 = color9,
		Visible = false,
		ZIndex = 6,
		Parent = card.inner
	}, compact and 34 or 30, 2)

	card.completeNote = StoreCards.text({
		Position = UDim2.fromOffset(8, card.artY + card.artSize / 2 + 46),
		Size = UDim2.new(1, -16, 0, compact and 70 or 48),
		FontFace = font.heavy,
		Text = "All bonus rewards claimed",
		TextColor3 = color10,
		TextWrapped = true,
		Visible = false,
		ZIndex = 6,
		Parent = card.inner
	}, v32, 2)

	card.badge = PixelUi.image("ui_chip", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -10, 0, 4),
		Size = UDim2.fromOffset(compact and 58 or 46, compact and 40 or 30),
		ImageColor3 = Color3.fromRGB(255, 60, 60),
		Visible = false,
		ZIndex = 10,
		Parent = card.root
	})

	card.badgeText = StoreCards.text({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "",
		ZIndex = 9,
		Parent = card.badge
	}, compact and 28 or 20, 2)
	local v34 = compact and 52 or 40
	local v35 = innerSize.Y - v34 - 8 - (touch and 22 or 44)
	card.bar = Kit.bar({
		Position = UDim2.fromOffset(12, v35),
		Size = UDim2.fromOffset(innerSize.X - 24, compact and 14 or 16),
		Color = Color3.fromRGB(255, 210, 70),
		Trail = false,
		Parent = card.inner
	})
	card.barText = StoreCards.text({
		Position = UDim2.fromOffset(0, v35 + 18),
		Size = UDim2.new(1, 0, 0, 22),
		FontFace = font.heavy,
		Text = "",
		TextColor3 = color10,
		Visible = not touch,
		ZIndex = 6,
		Parent = card.inner
	}, v32, 2)

	card.button = Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.fromOffset(innerSize.X - 24, v34),
		Kind = "secondary",
		Text = "",
		TextSize = compact and 30 or Kit.touchSize(20, 24),
		ZIndex = 7,
		OnClick = function()
			self:claimBonus()
		end,
		Parent = card.inner
	})

	card.pulse = PixelUi.image("ui_card_selected", {
		Size = UDim2.fromScale(1, 1),
		ImageColor3 = color5,
		Visible = false,
		ZIndex = 0,
		Parent = card.root
	})

	card.lock = Kit.icon("lock", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, 2),
		Size = UDim2.fromOffset(26, 26),
		Visible = false,
		ZIndex = 9,
		Parent = card.root
	})

	self.bonus = card
end

function SeasonPass:claimBonus()
	local view = self.view

	if not view or self.bonusPending or Season.bonusReady(view) <= 0 then
		return
	end

	self.bonusPending = os.clock() + 4
	Sounds.play("RewardPop")
	Haptics.play("notify", 0.6)
	self.request:FireServer("SeasonClaim", "bonus")
	self:refresh(self.profile)
end

function SeasonPass:refreshBonus(p, p2: number)
	local bonus = self.bonus

	if not bonus then
		return
	end

	local bonusGot = typeof(p.overGot) ~= "number" and 0 or p.overGot

	if self.bonusGot ~= bonusGot then
		self.bonusGot = bonusGot
		self.bonusPending = nil
	end

	if self.bonusPending and os.clock() >= self.bonusPending then
		self.bonusPending = nil
	end

	local bonusReached = Season.bonusReached(p)
	local v28 = self.bonusPending and 0 or Season.bonusReady(p)
	local visible = Season.bonusMax <= bonusGot
	local v29 = Season.maxTier <= p2
	local title = bonus.title
	local text

	if visible then
		text = `BONUS {Season.bonusMax}/{Season.bonusMax}`
	else
		text = `BONUS {bonusReached}/{Season.bonusMax}`
	end

	title.Text = text

	if bonus.every then
		bonus.every.Visible = not visible
	end

	local v30

	if v28 > 0 then
		v30 = bonusGot + 1
	else
		v30 = math.min(bonusReached + 1, Season.bonusMax)
	end

	local v31 = typeof(p.overCrates) ~= "number" and 0 or p.overCrates
	local bonusReward = Season.bonusReward(self.season, v30, v31)
	local icon = visible and "check" or rewardIcon(bonusReward)

	if bonus.icon ~= icon then
		bonus.icon = icon

		for _, art in bonus.arts do
			art.rays:Destroy()
			art.image:Destroy()
		end

		table.clear(bonus.arts)
		StoreCards.art(bonus, {
			Center = Vector2.new(bonus.innerSize.X / 2, bonus.artY),
			Size = bonus.artSize,
			Icon = icon
		})
	end

	bonus.label.Visible = not visible
	local label = bonus.label
	local text2

	if bonusReward.kind == "money" then
		text2 = `+{withCommas(bonusReward.amount)}`
	else
		text2 = rewardLabel(bonusReward)
	end

	label.Text = text2
	bonus.complete.Visible = visible
	bonus.completeNote.Visible = visible
	local badge = bonus.badge
	badge.Visible = v28 > 0 and not visible
	bonus.badgeText.Text = `x{v28}`
	local bonusProgress, v32 = Season.bonusProgress(p)
	local visible2 = v29 and not visible
	bonus.bar.root.Visible = visible2
	bonus.barText.Visible = visible2 and not bonus.touch

	if visible2 then
		local v40 = not (v32 > 0) and 1 or bonusProgress / v32
		bonus.bar.fill.Size = UDim2.fromScale(v40, 1)
		bonus.bar.fill.Visible = v40 > 0.001
		bonus.barText.Text = `{withCommas(bonusProgress)} / {withCommas(v32)} XP`
	end

	bonus.button.root.Visible = not visible

	if v29 then
		if v28 > 0 then
			bonus.button.setText(`Claim {v28}`)
			bonus.button.setKind("primary")
		else
			bonus.button.setText("Keep playing")
			bonus.button.setKind("disabled")
		end
	else
		bonus.button.setText(`Tier {Season.maxTier}`)
		bonus.button.setKind("disabled")
	end

	bonus.button.face.SelectionOrder = v28 > 0 and -5 or 60
	bonus.lock.Visible = not v29

	bonus.pulse.Visible = v28 > 0
	bonus.state = v28 > 0 and "claimable" or "bonus"
	return v28
end

function SeasonPass:columnCenter(p: number)
	return (p - 1) * v13 + 6 + v13 / 2
end

function SeasonPass:createCard(p: number, lane: string, p2: number, p3: number)
	local tier = self.season.tiers[p]
	local signature = lane == "premium" and tier.signature
	local theme = signature and "gold" or lane ~= "premium" and "slate" or self.theme.cards
	local card = StoreCards.card({
		Name = `{lane}{p}`,
		Position = UDim2.fromOffset(p2 - vector2_3.X / 2, p3),
		Size = vector2_3,
		Theme = theme,
		Parent = self.scroll
	})

	card.tier = p
	card.lane = lane
	card.signature = signature
	card.root.SelectionOrder = p

	if card.pixel then
		card.pulse = PixelUi.image("ui_card_selected", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color5,
			Visible = false,
			ZIndex = 0,
			Parent = card.root
		})
	else
		card.pulse = Create("UIStroke", {
			Color = color5,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Enabled = false,
			Parent = card.root
		})
	end

	card.veil = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = card.inner
	})

	card.flash = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = card.inner
	})

	local icon = Kit.icon
	local v28 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, self.compact and 30 or 44),
		Size = 0,
		Visible = false,
		ZIndex = 8,
		Parent = 0
	}
	local size

	if self.compact then
		size = UDim2.fromOffset(42, 42)
	else
		size = UDim2.fromOffset(50, 50)
	end

	v28.Size = size

	v28.Parent = card.inner
	card.check = icon("check", v28)

	card.lock = Kit.icon("lock", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, 2),
		Size = UDim2.fromOffset(26, 26),
		Visible = false,
		ZIndex = 9,
		Parent = card.root
	})
	local tagBottom = lane == "premium"

	if card.pixel then
		local image = PixelUi.image
		local anchorPoint

		if self.compact then
			anchorPoint = Vector2.new(0.5, tagBottom and 1 or 0)
		else
			anchorPoint = Vector2.new(0.5, 0.5)
		end

		card.tag = image("ui_ribbon", {
			AnchorPoint = anchorPoint,
			Position = UDim2.fromScale(0.5, tagBottom and 1 or 0),
			Size = UDim2.fromOffset(0, self.compact and 34 or 26),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = Color3.fromRGB(120, 230, 60),
			Visible = false,
			ZIndex = 10,
			Parent = card.root
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			Parent = card.tag
		})
	else
		card.tag = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, tagBottom and 1 or 0),
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(96, 214, 46),
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 10,
			Parent = card.root
		}, {
			Create("UIStroke", {
				Color = color3,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }),
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(Color3.fromRGB(200, 255, 90), Color3.fromRGB(60, 190, 40))
			})
		})
	end

	card.tagBottom = tagBottom

	local v29 = self.compact and 30 or Kit.touchSize(14, 18)
	StoreCards.text({
		Size = UDim2.new(0, math.ceil(v29 * 3.9), 1, 0),
		Text = "CLAIM!",
		Fit = 10,
		ZIndex = 11,
		Parent = card.tag
	}, v29, 2)

	card.root.Activated:Connect(function()
		self:onCardPress(card)
	end)
	card.root.MouseEnter:Connect(function()
		if not Kit.isTouch() then
			self:showTooltip(card)
		end
	end)
	card.root.MouseLeave:Connect(function()
		self:hideTooltip(card)
	end)
	card.root.SelectionGained:Connect(function()
		self:showTooltip(card)
	end)
	card.root.SelectionLost:Connect(function()
		self:hideTooltip(card)
	end)
	return card
end

function SeasonPass:fillCard(state, rewards)
	if state.content then
		state.content:Destroy()
	end

	for _, art in state.arts do
		art.rays:Destroy()
		art.image:Destroy()
	end

	table.clear(state.arts)
	state.rewards = rewards
	local v28 = Create("Frame", {
		Name = "Content",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = state.inner
	})

	state.content = v28
	state.popScale = Create("UIScale", { Parent = v28 })
	state.special = false
	local reward = rewards[1]

	if not reward then
		return
	end

	local innerSize = state.innerSize
	local vector2_4 = Vector2.new(innerSize.X / 2, self.compact and 22 or 42)
	local size = self.compact and 36 or 58

	if reward.kind == "costume" then
		state.special = true
		local art = StoreCards.art(state, { Center = vector2_4, Size = size, Icon = "wardrobe" })
		art.ImageTransparency = 1
		local item = Costumes.itemOf(reward.id)

		local function dressed()
			local clone = table.clone(Look.get())

			for _, reward2 in rewards do
				local v29

				if reward2.kind == "costume" then
					v29 = Costumes.itemOf(reward2.id)
				else
					v29 = false
				end

				if v29 then
					Looks.wear(clone, v29.category, reward2.id)
				end
			end

			return clone
		end

		if item and CharacterArt.pixel() then
			local v29 = dressed()
			local v30 = item.category == "boots" and "feet" or item.category == "hat" and "head" or "body"
			CharacterArt.pixelCard(
				v28,
				v29,
				v30,
				Vector2.new(innerSize.X, not self.compact and 82 or innerSize.Y),
				2,
				5
			)
		elseif item then
			local create = Create("Frame", {
				Position = UDim2.fromOffset(innerSize.X / 2, (v17[item.category] or v17.outfit).feet),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				ZIndex = 5,
				Parent = v28
			})

			local v29 = dressed()
			local v30 = v17[item.category] or v17.outfit
			CharacterArt.ui(create, v29, v30.height):setPose(CharacterArt.class().idlePose(0))
		end

		if self.compact or PixelUi.on() then
			return
		end

		local text = StoreCards.text
		local v29 = {
			Position = UDim2.fromOffset(2, 84),
			Size = UDim2.new(1, -4, 0, 22),
			Text = state.signature and "EXCLUSIVE" or rewardName(reward),
			TextScaled = true,
			TextColor3 = 0,
			ZIndex = 6,
			Parent = 0
		}
		local textColor

		if state.signature then
			textColor = Color3.fromRGB(255, 244, 170)
		else
			textColor = color2
		end

		v29.TextColor3 = textColor

		v29.Parent = v28
		text(v29, state.signature and 15 or 13, 2)
	else
		state.special = reward.kind == "crate" or reward.kind == "egg"
		local art = StoreCards.art(state, {
			Center = vector2_4,
			Size = size,
			Icon = rewardIcon(reward)
		})

		if reward.kind == "egg" and art then
			PetArt.paintEgg(art, reward.key, false)
		end

		local v29 = reward.kind == "money" or reward.kind == "revives" or reward.kind == "boost"

		if self.compact or PixelUi.on() and not v29 then
			local text = StoreCards.text
			local v30 = {
				Position = UDim2.fromOffset(2, self.compact and 40 or 78),
				Size = UDim2.new(1, -4, 0, self.compact and 28 or 26),
				FontFace = font.display,
				Text = 0,
				ZIndex = 5,
				Parent = 0
			}
			local text2

			if reward.kind == "crate" or reward.kind == "egg" then
				text2 = `x{reward.amount or 1}`
			else
				text2 = rewardLabel(reward)
			end

			v30.Text = text2

			v30.Parent = v28
			text(v30, self.compact and 30 or Kit.touchSize(20, 24), 2)
		else
			local text = StoreCards.text
			local v30 = {
				Position = UDim2.fromOffset(2, v29 and 78 or 74),
				Size = UDim2.new(1, -4, 0, v29 and 26 or 32),
				FontFace = 0,
				Text = 0,
				TextWrapped = 0,
				ZIndex = 5,
				Parent = 0
			}
			local fontFace = if v29 then font.display else font.heavy
			v30.FontFace = fontFace
			v30.Text = rewardLabel(reward)
			v30.TextWrapped = not v29

			v30.Parent = v28
			text(v30, v29 and 20 or 12, 2)
		end
	end
end

function SeasonPass:buildFooter()
	local parent = Create("Frame", {
		Name = "Footer",
		Position = UDim2.fromOffset(v6, v19),
		Size = UDim2.fromOffset(v7, vector2.Y - v19 - 6),
		BackgroundTransparency = 1,
		Parent = self.page
	})

	self.footerHint = Kit.label({
		Size = UDim2.new(1, -270, 1, 0),
		FontFace = font.medium,
		Text = "",
		TextSize = Kit.touchSize(15, 19),
		TextColor3 = color.textDim,
		TextWrapped = true,
		Fit = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	self.claimAll = Kit.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(250, 54),
		Kind = "primary",
		Text = "Claim All",
		Icon = "check",
		TextSize = 22,
		OnClick = function()
			self:claimEverything()
		end,
		Parent = parent
	})

	self.claimAll.face.SelectionOrder = -6
end

function SeasonPass:buildTooltip()
	local stroke = nil
	local v28

	if self.pixel then
		v28 = PixelUi.image("ui_tooltip", {
			Name = "SeasonTooltip",
			Size = UDim2.fromOffset(v26, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 40,
			Parent = self.page
		})

		Create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 13),
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			Parent = v28
		})

		Create("UIListLayout", {
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = v28
		})
	else
		v28 = Create("Frame", {
			Name = "SeasonTooltip",
			Size = UDim2.fromOffset(v26, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = color.panelEdge,
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 40,
			Parent = self.page
		}, {
			Create("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 9),
				PaddingLeft = UDim.new(0, 11),
				PaddingRight = UDim.new(0, 11)
			}),
			Create("UIListLayout", {
				Padding = UDim.new(0, 3),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})

		stroke = Create("UIStroke", {
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v28
		})
	end

	local function line(layoutOrder: number, fontFace, textSize: number, textWrapped: boolean)
		local label = Kit.label
		local v29 = {
			Size = UDim2.new(1, 0, 0, textWrapped and 0 or textSize + 4),
			AutomaticSize = 0,
			FontFace = 0,
			RichText = true,
			Text = "",
			TextSize = 0,
			TextWrapped = 0,
			TextXAlignment = 0,
			LayoutOrder = 0,
			ZIndex = 41,
			Parent = 0
		}
		local automaticSize

		if textWrapped then
			automaticSize = Enum.AutomaticSize.Y
		end

		v29.AutomaticSize = automaticSize
		v29.FontFace = fontFace

		v29.TextSize = textSize
		v29.TextWrapped = textWrapped
		v29.TextXAlignment = Enum.TextXAlignment.Left
		v29.LayoutOrder = layoutOrder

		v29.Parent = v28
		return label(v29)
	end

	self.tip = {
		frame = v28,
		stroke = stroke,
		name = line(1, font.heavy, self.compact and 30 or Kit.touchSize(17, 21), true),
		description = line(2, font.medium, self.compact and 30 or Kit.touchSize(14, 18), true),
		status = line(3, font.bold, self.compact and 30 or Kit.touchSize(14, 18), true),
		card = nil,
		hideAt = nil
	}
end

function SeasonPass:stateOf(data): string
	local view = self.view

	if not view or not data.rewards or #data.rewards == 0 then
		return "empty"
	end

	local v28 = if data.lane == "premium" then view.paid else view.free

	if Season.hasBit(v28, data.tier) or self:isOptimistic(data) then
		return "claimed"
	end

	if data.lane == "premium" and not view.premium then
		return "locked"
	end

	if data.tier > Season.tierOf(view.xp) or self.state == "upcoming" then
		return "future"
	end

	return "claimable"
end

function SeasonPass:isOptimistic(p): boolean
	local v28 = self.optimistic[`{p.lane}:{p.tier}`]
	return v28 ~= nil and os.clock() < v28
end

function SeasonPass:showTooltip(card)
	if not card.rewards or #card.rewards == 0 then
		return
	end

	local tip = self.tip
	tip.card = card
	tip.hideAt = nil
	local v28 = {}
	local v29 = {}

	for _, reward in card.rewards do
		table.insert(v28, rewardName(reward))
		local v30 = rewardDescription(reward)

		if not table.find(v29, v30) then
			table.insert(v29, v30)
		end
	end

	if card.signature then
		table.insert(v29, 1, "The season's exclusive reward.")
	end

	tip.name.Text = table.concat(v28, " + ")
	tip.description.Text = table.concat(v29, " ")
	tip.description.TextColor3 = color.textDim
	local state = self:stateOf(card)
	local color12

	if card.lane == "premium" then
		color12 = color4
	else
		color12 = Color3.fromRGB(184, 204, 244)
	end

	if state == "claimable" then
		tip.status.Text = "Ready to claim! Click to claim."
		tip.status.TextColor3 = color5
		color12 = color5
	elseif state == "claimed" then
		tip.status.Text = "Claimed"
		tip.status.TextColor3 = color.clear
	elseif state == "locked" then
		tip.status.Text = `Premium reward · tier {card.tier}`
		tip.status.TextColor3 = color4
	else
		tip.status.Text = `Reach tier {card.tier} to claim`
		tip.status.TextColor3 = color.textDim
	end

	local name = tip.name
	local textColor

	if card.lane == "premium" then
		textColor = Color3.fromRGB(255, 226, 120)
	else
		textColor = color.text
	end

	name.TextColor3 = textColor

	if tip.stroke then
		tip.stroke.Color = color12
	else
		tip.frame.ImageColor3 = color12:Lerp(color2, 0.3)
	end

	local scale = self.windowScale.Scale

	if scale <= 0 then
		return
	end

	local v30 = (card.root.AbsolutePosition - self.page.AbsolutePosition) / scale
	local v31 = card.root.AbsoluteSize / scale
	local v32 = math.clamp(v30.X + v31.X / 2 - v26 / 2, 4, vector2.X - v26 - 4)

	if card.lane == "free" then
		tip.frame.AnchorPoint = Vector2.new(0, 0)
		tip.frame.Position = UDim2.fromOffset(v32, v30.Y + v31.Y + 8)
	else
		tip.frame.AnchorPoint = Vector2.new(0, 1)
		tip.frame.Position = UDim2.fromOffset(v32, v30.Y - 8)
	end

	tip.frame.Visible = true
end

function SeasonPass:hideTooltip(p)
	if self.tip.card == p then
		self.tip.frame.Visible = false
		self.tip.card = nil
	end
end

function SeasonPass:onCardPress(p)
	local state = self:stateOf(p)

	if state == "claimable" then
		self:claim(p)
	elseif state == "locked" and self.state == "active" then
		Sounds.play("UIClick")
		Purchases.prompt("SeasonPremium", "SeasonTab")
	elseif Kit.isTouch() then
		Sounds.play("UIClick")
		self:showTooltip(p)
		self.tip.hideAt = os.clock() + 3
	end
end

function SeasonPass:popCard(data, value: number?)
	task.delay(value or 0, function()
		if not data.root.Parent then
			return
		end

		data.popScale.Scale = 1.18
		Kit.tween(data.popScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		data.flash.BackgroundTransparency = 0.15
		Kit.tween(data.flash, 0.4, { BackgroundTransparency = 1 })

		for i = 1, 6 do
			local v28 = i / 6 * 3.141592653589793 * 2 + math.random() * 0.5
			local icon = Kit.icon("star", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.4),
				Size = UDim2.fromOffset(18, 18),
				ZIndex = 12,
				Parent = data.root
			})

			Kit.tween(icon, 0.55, {
				Position = UDim2.new(0.5, math.cos(v28) * 58, 0.4, math.sin(v28) * 58),
				Size = UDim2.fromOffset(6, 6),
				ImageTransparency = 1
			}, Enum.EasingStyle.Quart)
			task.delay(0.6, function()
				icon:Destroy()
			end)
		end
	end)
end

function SeasonPass:claim(p)
	self.optimistic[`{p.lane}:{p.tier}`] = os.clock() + 4
	self:popCard(p)
	Sounds.play("RewardPop")
	Haptics.play("notify", 0.6)
	self.request:FireServer("SeasonClaim", { tier = p.tier, lane = p.lane })
	self:refresh(self.profile)
end

function SeasonPass:claimEverything()
	local v28 = {}

	for i = 1, Season.maxTier do
		for _, v29 in { "free", "premium" } do
			local v30 = self.columns[i][v29]

			if self:stateOf(v30) == "claimable" then
				table.insert(v28, v30)
			end
		end
	end

	if #v28 == 0 and not (self.view and Season.bonusReady(self.view) > 0) then
		return
	end

	local bonusPending = os.clock() + 4

	for k, v29 in v28 do
		self.optimistic[`{v29.lane}:{v29.tier}`] = bonusPending

		if k <= 16 then
			self:popCard(v29, (k - 1) * 0.04)
		end
	end

	Sounds.play("WaveClear")
	Sounds.play("RewardPop")
	Haptics.play("notify", 1)

	if self.view and Season.bonusReady(self.view) > 0 then
		self.bonusPending = bonusPending
	end

	self.request:FireServer("SeasonClaim", "all")
	self:refresh(self.profile)
end

function SeasonPass:refreshPrices()
	self.premiumButton.setText(withCommas(Purchases.price("SeasonPremium")))

	for _, tierButton in self.tierButtons do
		tierButton.button.setText(withCommas(Purchases.price(tierButton.key)))
	end
end

function SeasonPass.claimable(p)
	local season = p and p.season

	if not season then
		return 0
	end

	local current, v28 = Season.current(now())

	if season.id == current.id then
		return Season.claimableCount(season, v28)
	end

	return 0
end

function SeasonPass:refresh(profile)
	self.profile = profile
	local season = profile and profile.season

	if not season then
		return
	end

	local current, v28 = Season.current(now())
	local builtSeason = self.builtSeason
	local view = season.id ~= builtSeason.id and {
		id = builtSeason.id,
		xp = 0,
		premium = false,
		free = 0,
		paid = 0,
		swapCrates = season.swapCrates,
		freeCrateFrom = season.freeCrateFrom
	} or season

	self.view = view
	self.season = builtSeason
	self.state = builtSeason ~= current and "ended" or v28

	for k in self.optimistic do
		local v29, v30 = string.match(k, "^(%a+):(%d+)$")
		local v31 = tonumber(v30)
		local v32 = if v29 == "premium" then view.paid else view.free

		if v31 and Season.hasBit(v32, v31) then
			self.optimistic[k] = nil
		end
	end

	local swapCrates = view.swapCrates == true
	local freeCrateFrom

	if typeof(view.freeCrateFrom) == "number" then
		freeCrateFrom = view.freeCrateFrom
	end

	if swapCrates ~= self.swap or freeCrateFrom ~= self.freeFrom then
		self.swap = swapCrates
		self.freeFrom = freeCrateFrom

		for i = 1, Season.maxTier do
			for _, v29 in { "free", "premium" } do
				self:fillCard(self.columns[i][v29], Season.rewardsOf(self.season, i, v29, swapCrates, freeCrateFrom))
			end
		end

		self:refreshPerks()
	end

	local tier = Season.tierOf(view.xp)
	local progress, v29 = Season.progressOf(view.xp)
	self.tierNumber.Text = tostring(tier)
	self.tierTitle.Text = Season.maxTier <= tier and "MAX TIER!" or `TIER {tier} / {Season.maxTier}`
	self.barLabel.Text = not (v29 > 0) and "ALL TIERS UNLOCKED" or `{progress} / {v29} XP`
	local v30 = not (v29 > 0) and 1 or progress / v29

	if self.pixel then
		self.barFill.Visible = v30 > 0.001
	end

	if self.shownXp and view.xp > self.shownXp and self:isOpenNow() then
		Kit.tween(self.barFill, 0.6, { Size = UDim2.fromScale(v30, 1) }, Enum.EasingStyle.Quart)
		self.medalScale.Scale = 1.15
		Kit.tween(self.medalScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	else
		self.barFill.Size = UDim2.fromScale(v30, 1)
	end

	self.shownXp = view.xp

	local columnCenter = self:columnCenter(1)
	local columnCenter2 = self:columnCenter(Season.maxTier)
	local v31 = math.clamp(
		(self:columnCenter(tier) + (not (v29 > 0) and 0 or v30 * v13) - columnCenter) / (columnCenter2 - columnCenter),
		0,
		1
	)
	self.stripFill.Size = UDim2.fromScale(v31, 1)

	if self.pixel then
		self.stripFill.Visible = v31 > 0.001
	end

	for k, column in self.columns do
		local v32 = k <= tier
		local visible = k == tier
		local v35 = if visible then v21 else v20
		column.badge.Size = UDim2.fromOffset(v35, v35)

		if self.pixel then
			column.ring.Visible = visible
			local badge = column.badge
			local imageColor

			if visible then
				imageColor = self.theme.current
			elseif v32 then
				imageColor = Color3.fromRGB(255, 214, 80)
			else
				imageColor = Color3.fromRGB(70, 76, 100)
			end

			badge.ImageColor3 = imageColor

			local label = column.label
			local textColor

			if visible or v32 then
				textColor = color2
			else
				textColor = color.textDim
			end

			label.TextColor3 = textColor
		elseif visible then
			column.gradient.Color = ColorSequence.new(self.theme.currentTop, self.theme.currentBottom)
			column.stroke.Color = color2
			column.stroke.Thickness = 3
			column.label.TextColor3 = color2
		elseif v32 then
			column.gradient.Color = ColorSequence.new(Color3.fromRGB(255, 230, 100), Color3.fromRGB(236, 150, 24))
			column.stroke.Color = color3
			column.stroke.Thickness = 2.5
			column.label.TextColor3 = color2
		else
			column.gradient.Color = ColorSequence.new(Color3.fromRGB(70, 76, 100), Color3.fromRGB(40, 44, 62))
			column.stroke.Color = color3
			column.stroke.Thickness = 2.5
			column.label.TextColor3 = color.textDim
		end
	end

	local count = 0

	for i = 1, Season.maxTier do
		for _, v32 in { "free", "premium" } do
			local v34 = self.columns[i][v32]
			local state = self:stateOf(v34)
			v34.state = state

			if state == "claimable" then
				count += 1
			end

			if self.pixel then
				v34.pulse.Visible = state == "claimable"
			else
				v34.pulse.Enabled = state == "claimable"
			end

			v34.tag.Visible = state == "claimable"
			v34.check.Visible = state == "claimed"
			v34.lock.Visible = state == "locked"
			v34.veil.BackgroundTransparency = state == "claimed" and 0.45
				or state == "future" and 0.5
				or state == "locked" and (i <= tier and 0.3 or 0.5)
				or 1

			for _, art in v34.arts do
				art.rays.Visible = state == "claimable" or v34.special and state ~= "claimed"
				art.rays.ImageTransparency = state == "claimable" and 0.35 or 0.6
			end

			Kit.redDot(v34.root, state == "claimable", 16)
		end
	end

	local claimableCount = count + (self:refreshBonus(view, tier) or 0)
	self.claimableCount = claimableCount

	local premium = view.premium == true
	local v32 = self.state == "active"
	self.premiumBuy.Visible = not premium and v32
	self.premiumOwned.Visible = premium
	self.closedLabel.Visible = not (premium or v32)
	self.closedLabel.Text = self.state == "upcoming" and "Season starts soon!" or "This season has ended."
	self.laneLock.Visible = not premium

	if self.lastPremium == false and premium then
		self:playPremiumUnlock()
	end

	self.lastPremium = premium
	self:refreshUnlockNow(tier, premium, v32)
	local visible = Purchases.randomItemsRestricted()

	for _, tierButton in self.tierButtons do
		local v36 = tierButton.key == "SeasonTier10" and 10 or 1
		local column = tierButton.column
		local visible2

		if v32 then
			if tier + v36 <= Season.maxTier then
				visible2 = not visible
			else
				visible2 = false
			end
		else
			visible2 = v32
		end

		column.Visible = visible2
	end

	local tierBlocked = self.tierBlocked

	if v32 then
		if not (tier < Season.maxTier) then
			visible = false
		end
	else
		visible = v32
	end

	tierBlocked.Visible = visible

	Kit.redDot(self.claimAll.root, claimableCount > 0)
	self.claimAll.face.SelectionOrder = claimableCount > 0 and -6 or 50

	if claimableCount > 0 then
		self.claimAll.setText(`Claim All ({claimableCount})`)
		self.claimAll.setKind("primary")
		self.claimAll.setEnabled(true)
	else
		self.claimAll.setText("All caught up!")
		self.claimAll.setKind("secondary")
		self.claimAll.setEnabled(false)
	end

	local tip = self.tip

	if tip and tip.card and tip.frame.Visible then
		self:showTooltip(tip.card)
	end

	self.footerHint.Text = premium
		and "Claimed rewards go straight to your account. Crates open at camp, costumes go to Outfits."
		or "Free rewards are for everyone. Unlock Premium to claim the bottom track too, even tiers you already passed!"

	self:updateClock()
end

function SeasonPass:layoutPerks(visible: boolean)
	local perkRows = self.perkRows

	if not perkRows then
		return
	end

	local count = 0
	local function place(p) -- 2 equivalent calls inferred from this helper
		p.Position = UDim2.fromOffset(12, count * 24 + 34)
		count += 1
	end
	self.eggRow.Visible = visible

	if visible then
		place(self.eggRow) -- inferred equivalent call
	end

	for _, perkRow in perkRows do
		place(perkRow) -- inferred equivalent call
	end

	local v28 = count * 24 + 34 + 10
	self.premiumButton.root.Position = UDim2.fromOffset(12, v28)
	self.premiumBuy.Size = UDim2.new(1, 0, 0, v28 + 62 + 8)
end

function SeasonPass:refreshPerks()
	local _, v28 = Season.premiumHighlights(self.season)
	local premiumPerks, text, v29 = StoreCards.premiumPerks(self.season, self.swap)
	local v30 = Crates.series[v29]
	local v31 = v28 and Costumes.itemOf(v28)
	local perks = self.season.perks

	if self.eggLabel then
		self.eggLabel.Text = premiumPerks or ""
		self.eggOddsChip.Visible = premiumPerks ~= nil
	end

	self:layoutPerks(premiumPerks ~= nil)
	self.perkLabels[1].Text = text
	local perkLabel = self.perkLabels[2]
	local text2

	if perks and perks.signature then
		text2 = perks.signature
	elseif v31 then
		text2 = `{v31.name} costume set`
	else
		text2 = `{Season.maxTier} tiers of bonus rewards`
	end

	perkLabel.Text = text2

	self.oddsChip:SetAttribute("Series", v30.id)
	local perkDefault

	if perks and perks.more then
		perkDefault = perks.more
	else
		perkDefault = PixelUi.on() and "Money, tickets, boosts" or "Money, Revive Tickets & Boosts"
	end

	self.perkDefault = perkDefault

	self.perkLabels[3].Text = self.unlockText or self.perkDefault
	self.oddsChip.Visible = not self.swap

	if self.swapNote then
		self.swapNote.Visible = self.swap == true
	end
end

function SeasonPass:refreshUnlockNow(p: number, flag: boolean, flag2: boolean)
	local unlockText

	if not (flag or not flag2) then
		unlockText = StoreCards.unlockNowText(self.season, p, self.swap, Kit.isTouch() and 1 or nil)
	end

	self.unlockText = unlockText
	local perkLabel = self.perkLabels[3]
	perkLabel.Text = unlockText or self.perkDefault or perkLabel.Text
	local textColor = if unlockText then color11 else color2
	perkLabel.TextColor3 = textColor

	if unlockText and not self.unlockOffered then
		self.unlockOffered = true
		Purchases.log("Offer", "SeasonLine")
	end
end

function SeasonPass:createOddsChip(parent, flag: boolean?)
	local pixel = self.pixel
	local oddsChip = Create("TextButton", {
		Name = "CrateOdds",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(v22, v23),
		BackgroundColor3 = Color3.fromRGB(20, 16, 32),
		BackgroundTransparency = pixel and 1 or 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 6,
		Visible = false,
		Parent = parent
	})

	local v28 = nil
	local v29 = nil

	if pixel then
		PixelUi.image("ui_pill", { Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = oddsChip })
		v29 = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			ZIndex = 0,
			Parent = oddsChip
		})
	else
		v28 = Create("UIStroke", {
			Color = color3,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = oddsChip
		})
	end

	StoreCards.text({ Size = UDim2.fromScale(1, 1), Text = "Odds ›", ZIndex = 7, Parent = oddsChip }, v24, 2)

	local function setHover(visible: boolean)
		if v29 then
			v29.Visible = visible
			return
		end

		local v30 = v28
		local color12 = if visible then color2 else color3
		v30.Color = color12
	end
	oddsChip.MouseEnter:Connect(function()
		if v29 then
			v29.Visible = true
		else
			v28.Color = color2
		end
	end)
	oddsChip.MouseLeave:Connect(function()
		if v29 then
			v29.Visible = false
		else
			v28.Color = color3
		end
	end)
	oddsChip.SelectionGained:Connect(function()
		if v29 then
			v29.Visible = true
		else
			v28.Color = color2
		end
	end)
	oddsChip.SelectionLost:Connect(function()
		if v29 then
			v29.Visible = false
		else
			v28.Color = color3
		end
	end)
	oddsChip.Activated:Connect(function()
		Sounds.play("UIClick")

		if not flag then
			self.lobbyView:openMenu("Store", "Crates", oddsChip:GetAttribute("Series"))
		elseif self.lobbyView.menus.Eggs then
			self.lobbyView:openMenu("Eggs", "Star")
		end
	end)
	return oddsChip
end

function SeasonPass:updateClock()
	local season = self.season

	if self.weekendTag then
		local v28 = Weekend and Weekend.active(workspace:GetServerTimeNow())
		local weekendTag = self.weekendTag
		weekendTag.Visible = v28 ~= nil and v28.kind == "SeasonXp" and self.state == "active"
	end

	local clock = Season.clock(now())

	if self.state == "upcoming" then
		local timeLabel = self.timeLabel
		timeLabel.Text = `Starts in {timeText(season.startsAt - clock)}` -- inferred equivalent call
	else
		if self.state ~= "active" then
			self.timeLabel.Text = "Season ended"

			return
		end

		local timeLabel = self.timeLabel
		timeLabel.Text = `Ends in {timeText(season.endsAt - clock)}` -- inferred equivalent call
	end
end

function SeasonPass:playPremiumUnlock()
	for i = 1, Season.maxTier do
		local premium = self.columns[i].premium
		local v28 = math.min(i, 12) * 0.05
		task.delay(v28, function()
			if premium.root.Parent then
				premium.flash.BackgroundColor3 = color4
				premium.flash.BackgroundTransparency = 0.2
				Kit.tween(premium.flash, 0.5, { BackgroundTransparency = 1 })
				premium.popScale.Scale = 1.1
				Kit.tween(premium.popScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
				task.delay(0.55, function()
					premium.flash.BackgroundColor3 = color2
				end)
			end
		end)
	end

	self.premiumOwnedScale.Scale = 0.3
	Kit.tween(self.premiumOwnedScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	Sounds.play("MultiKill", 0.7)
	Haptics.play("notify", 1)
end

function SeasonPass:onOpen()
	self.tip.frame.Visible = false
	self.unlockOffered = nil
	local v28 = nil

	if self.view then
		for i = 1, Season.maxTier do
			local column = self.columns[i]

			if self:stateOf(column.free) == "claimable" or self:stateOf(column.premium) == "claimable" then
				v28 = i
				break
			end
		end

		v28 = v28 or Season.tierOf(self.view.xp)
	end

	local v29 = math.max(0, (v28 or 1) - 2)
	local v30 = v18 - (v7 - v12)
	local v31 = math.clamp(v29 * v13, 0, (math.max(0, v30)))
	self.jump = {
		x = v31,
		untilTime = self.time + 0.4
	}
	self.scroll.CanvasPosition = Vector2.new(v31 * self.windowScale.Scale, 0)
end

function SeasonPass:setOpen(open: boolean)
	self.open = open
end

function SeasonPass:isOpenNow()
	return self.open == true and self.page.Visible
end

function SeasonPass:update(p: number)
	self.time += p
	local time = self.time
	local scale = self.windowScale.Scale
	local jump = self.jump

	if jump then
		self.scroll.CanvasPosition = Vector2.new(jump.x * scale, 0)

		if jump.untilTime <= time then
			self.jump = nil
		end
	end

	local v28 = math.max(1, math.floor(((not (scale > 0) and 0 or self.scroll.CanvasPosition.X / scale) - 6) / v13) + 1)
	local v29 = math.min(Season.maxTier, v28 + v25)

	local v30 = math.sin(time * 5) * 0.5 + 0.5
	local v31 = {}

	for i = v28, v29 do
		local column = self.columns[i]

		for _, v32 in { column.premium, column.free } do
			if v32.state == "claimable" or v32.special and v32.state ~= "claimed" then
				table.insert(v31, v32)
			end

			if v32.state ~= "claimable" then
				continue
			end

			if self.pixel then
				v32.pulse.ImageTransparency = (1 - v30) * 0.55
			else
				v32.pulse.Thickness = v30 * 3 + 2
			end

			local v33 = math.sin(time * 4 + i) * 2
			v32.tag.Position = UDim2.new(0.5, 0, v32.tagBottom and 1 or 0, v33)
		end
	end

	StoreCards.update(v31, time)

	if self.nextClock <= time then
		self.nextClock = time + 1
		self:updateClock()
		local v32 = false

		for k, v33 in self.optimistic do
			if not (v33 <= os.clock()) then
				continue
			end

			self.optimistic[k] = nil
			v32 = true
		end

		if v32 and self.profile then
			self:refresh(self.profile)
		end
	end

	local tip = self.tip

	if tip.hideAt and os.clock() >= tip.hideAt then
		tip.hideAt = nil
		tip.frame.Visible = false
		tip.card = nil
	end
end

return SeasonPass