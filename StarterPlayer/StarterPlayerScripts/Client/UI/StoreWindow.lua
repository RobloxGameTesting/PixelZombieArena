local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Net = require(ReplicatedStorage.Shared.Net)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local Costumes2 = require(ReplicatedStorage.Shared.Defs.Costumes)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Look = require(script.Parent.Parent.Look)
local Store = require(ReplicatedStorage.Shared.Defs.Store)
local Fx = require(script.Parent.Parent.Fx)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local CratePanel = require(script.Parent.CratePanel)
local EggPanel = require(script.Parent.EggPanel)
local Pager = require(script.Parent.Pager)
local PetArt = require(script.Parent.PetArt)
local Create = require(script.Parent.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Haptics = require(script.Parent.Parent.Haptics)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local StarterDeal = require(script.Parent.StarterDeal)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(14, 12, 20)
local withCommas = ShopParts.withCommas
local size2 = Vector2.new(1010, 650)
local v = Vector2.new(150, 48)
local margin = 20
local v2 = 14 + v.Y + 10
local v3 = 62

local width = size2.X - 8 - margin * 2

local v4 = (width - 16) / 2
local v5 = 210
local v6 = 150
local vector2 = Vector2.new(460, 440)
local v7 = 150
local v8 = 190

local vector2_2 = Vector2.new(width, 290)
local v9 = 148

local vector2_3 = Vector2.new(48, 96)

local vector2_4 = Vector2.new(156, 40)

local v10 = {
	WINDOW_SIZE = size2,
	TAB_SIZE = v,
	MARGIN = margin,
	SCROLL_TOP = v2,
	SECTION_HEAD = v3,
	PASS_HEIGHT = v5,
	ITEM_HEIGHT = v6,
	DEAL_HEIGHT = v9
}

local v11 = {
	WINDOW = Vector2.new(1200, 440),
	PAD = 12,
	TAB = Vector2.new(220, 54),
	TAB_GAP = 6,
	MARGIN = 8,
	SECTION_HEAD = 56,
	PASS_HEIGHT = 206,
	STARTER_HEIGHT = 230,
	ITEM_HEIGHT = 150,
	DEAL_HEIGHT = 180,
	RIGHT_W = 270,
	TEXT = 30,
	SCROLL_BAR = 12
}

local compact2 = false

local v12 = false
local v13 = {
	ITEM_HEIGHT = 176,
	PASS_HEIGHT = 240,
	TAB = Vector2.new(176, 56),
	TAB_TEXT = 26,
	OWNED = 26,
	TAG = 26,
	TITLE = 33,
	LINE = 26,
	PERK = 26,
	PERK_GAP = 30,
	ODDS = 24,
	STARTER_PERK = 26
}

local function tagSize() -- 7 equivalent calls inferred from this helper
	if compact2 then
		return v11.TEXT
	end

	return if v12 then v13.TAG else nil
end

local function useLayout(flag: boolean)
	compact2 = flag
	v12 = false

	if flag then
		size2 = v11.WINDOW
		v = v11.TAB
		margin = v11.MARGIN
		v2 = v11.PAD
		v3 = v11.SECTION_HEAD
		width = v11.WINDOW.X - v11.TAB.X - v11.PAD * 3 - v11.SCROLL_BAR - margin * 2
		v5 = v11.PASS_HEIGHT
		v6 = v11.ITEM_HEIGHT
		v9 = v11.DEAL_HEIGHT
	else
		v12 = Kit.isTouch()
		local v14

		if v12 then
			v14 = Vector2.new(v10.WINDOW_SIZE.X, 620)
		else
			v14 = v10.WINDOW_SIZE
		end

		size2 = v14
		local v15 = if v12 then v13.TAB else v10.TAB_SIZE
		v = v15
		margin = v10.MARGIN
		local v16

		if v12 then
			v16 = 14 + v13.TAB.Y + 10
		else
			v16 = v10.SCROLL_TOP
		end

		v2 = v16
		v3 = v10.SECTION_HEAD
		width = size2.X - 8 - margin * 2
		local v17 = if v12 then v13.PASS_HEIGHT else v10.PASS_HEIGHT
		v5 = v17
		local v18 = if v12 then v13.ITEM_HEIGHT else v10.ITEM_HEIGHT
		v6 = v18
		v9 = v10.DEAL_HEIGHT
	end

	v4 = (width - 16) / 2
	vector2_2 = Vector2.new(width, (math.round(width * 290 / 962)))
end

local function textSize(p: number) -- 9 equivalent calls inferred from this helper
	return if compact2 then v11.TEXT else p
end

local v14 = {
	Season = "rbxassetid://92791985438100",
	Crates = "rbxassetid://82075982432856",
	StarterPack = "rbxassetid://138967356944034",
	VIP = "rbxassetid://82983511857904"
}

local v15 = {
	id = "Deals",
	text = "Deals",
	title = "Deals",
	icon = "dailyDeal",
	theme = "orange",
	noHead = true
}
local v16 = {
	id = "Crates",
	text = "Crates",
	title = "Crates",
	icon = "crate",
	theme = "purple"
}

local v17 = {
	id = "Eggs",
	text = "Eggs",
	title = "Pet Eggs",
	icon = "egg_Star",
	theme = "orange"
}

local function starOpen(): boolean -- 1 equivalent call inferred from this helper
	local starOpen2 = Pets.starOpen
	return typeof(starOpen2) == "function" and starOpen2() == true
end

local v18 = {
	id = "Season",
	text = "Season",
	title = "Season Pass",
	icon = "seasonPass",
	theme = "cyan"
}
local v19 = {
	{
		id = "Passes",
		text = "Passes",
		title = "Gamepasses",
		icon = "vip",
		theme = "gold"
	},
	{
		id = "Money",
		text = "Money",
		title = "Money",
		icon = "money",
		theme = "green"
	},
	{
		id = "Boosts",
		text = "Boosts",
		title = "Boosts",
		icon = "reviveTicket",
		theme = "red"
	}
}

local v20 = { "MoneyPouch", "MoneyStack", "MoneyBag", "MoneyVault" }
local v21 = { "Revive", "Revive5", "Revive20", "DiamondCrate" }

local v22 = {
	StarterPack = "orange",
	StarEgg1 = "cyan",
	StarEgg3 = "cyan",
	StarEgg10 = "cyan",
	VIP = "gold",
	DoubleMoney = "green",
	DoubleXp = "cyan",
	MoneyPouch = "emerald",
	MoneyStack = "emerald",
	MoneyBag = "emerald",
	MoneyVault = "gold",
	Revive = "red",
	Revive5 = "red",
	Revive20 = "red",
	DiamondCrate = "cyan",
	SeasonTier1 = "purple",
	SeasonTier10 = "purple"
}

local v23 = {
	DoubleXp = "Mastery and Camp XP are now doubled",
	DoubleMoney = "Money from every match is now doubled"
}

local color4 = Color3.fromRGB(255, 104, 104)
local v24 = {
	StarterPack = Color3.fromRGB(255, 150, 64),
	DoubleMoney = color.money,
	DoubleXp = Color3.fromRGB(120, 220, 255),
	VIP = Color3.fromRGB(255, 208, 84),
	MoneyPouch = color.money,
	MoneyStack = color.money,
	MoneyBag = color.money,
	MoneyVault = Color3.fromRGB(255, 208, 84),
	Revive = color4,
	Revive5 = color4,
	Revive20 = color4,
	DiamondCrate = color.diamond,
	SeasonPremium = Color3.fromRGB(200, 140, 255),
	SeasonPremiumPlus = Color3.fromRGB(255, 208, 84),
	SeasonTier1 = Color3.fromRGB(200, 140, 255),
	SeasonTier10 = Color3.fromRGB(200, 140, 255),
	DailyDeal = Color3.fromRGB(255, 150, 64)
}

local color5 = Color3.fromRGB(255, 214, 80)
local color6 = Color3.fromRGB(255, 60, 60)

local StoreWindow = {}
StoreWindow.__index = StoreWindow

local function durationText(p: number) -- 3 equivalent calls inferred from this helper
	local v25 = math.max(0, (math.floor(p)))
	local v26 = v25 // 86400
	local v27 = v25 % 86400 // 3600
	local v28 = v25 % 3600 // 60

	if v26 > 0 then
		return `{v26}d {v27}h`
	end

	if v27 > 0 then
		return `{v27}h {v28}m`
	end

	return `{v28}m {v25 % 60}s`
end

local function crateSeriesCount()
	local serverTimeNow = workspace:GetServerTimeNow()
	local currentSeries = Crates.currentSeries(serverTimeNow)
	local v25 = currentSeries and 1 or 0
	local v26 = false

	for _, v27 in Crates.openList(serverTimeNow) do
		if v27 == currentSeries then
			continue
		end

		if v27.raid then
			v26 = true
		else
			v25 += 1
		end
	end

	return v25 + (v26 and 1 or 0)
end

local function serverNow() -- 4 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

function StoreWindow.new(p, lobbyView)
	local object = setmetatable({}, StoreWindow)
	useLayout(Kit.compact())
	object.compact = compact2
	object.profile = lobbyView.profile
	object.lobbyView = lobbyView
	local localPlayer = Players.LocalPlayer
	object.dealOn = Store.featuredOn == true and Store.dealAvailable(localPlayer)

	object.featuredOn = Store.featuredOn == true

	object.crateGap = object.compact and 6 or 22
	local cratesStacked

	if Store.cratesStacked == true then
		cratesStacked = true
	elseif Store.cratesStacked == "studio" then
		cratesStacked = RunService:IsStudio()
	else
		cratesStacked = false
	end

	object.cratesStacked = cratesStacked

	local tabList = {}

	if object.featuredOn then
		table.insert(tabList, v15)
	end

	if Crates.available(localPlayer) then
		object.crateNoHead = object.compact and #tabList == 0
		local v25 = v16

		if object.crateNoHead then
			v25 = table.clone(v16)
			v25.noHead = true
		end

		table.insert(tabList, v25)
	end

	if Pets.on() and starOpen() and Pets.starEggKey(serverNow()) ~= nil then -- inferred equivalent call
		local clone = table.clone(v17)

		if not Kit.hasIcon(clone.icon) then
			clone.icon = "emoteLove"
		end

		table.insert(tabList, clone)
	end

	if Season.available(localPlayer) then
		table.insert(tabList, v18)
	end

	for _, v25 in v19 do
		table.insert(tabList, v25)
	end

	object.tab = tabList[1].id
	object.time = 0
	object.cards = {}
	object.cardList = {}
	object.shop = ShopParts.window(p, {
		Name = "Store",
		Title = "Shop",
		Icon = "shopBasket",
		Size = size2,
		Compact = object.compact or v12,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	object:styleWindow()
	object.tabList = tabList
	object.built = false
	object.reward = object:createReward(p, lobbyView.connections)
	Purchases.loadPrices()
	return object
end

function StoreWindow:build()
	if self.built then
		return
	end

	self.built = true
	local lobbyView = self.lobbyView
	local tabList = self.tabList
	local body = self.shop.body

	if PixelUi.on() then
		StoreCards.pixelPattern({
			ImageColor3 = Color3.fromRGB(170, 150, 255),
			ImageTransparency = 0.94,
			Parent = body
		})
	else
		Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = StoreCards.PATTERN,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(84, 84),
			ImageColor3 = Color3.fromRGB(170, 150, 255),
			ImageTransparency = 0.94,
			Parent = body
		})
	end

	self.tabs = {}

	if not self.compact and #tabList > 0 then
		local v25 = math.floor((size2.X - margin * 2 - (#tabList - 1) * 10) / #tabList)
		local v26 = if v12 then v13.TAB else v10.TAB_SIZE
		v = Vector2.new(math.min(v26.X, v25), v26.Y)
	end

	for k, tab in tabList do
		self.tabs[tab.id] = self:createTab(body, tab, k)
	end

	Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -margin, 0, 14),
		Size = UDim2.fromOffset(230, v.Y),
		Visible = #tabList <= 4 and not self.compact,
		FontFace = font.medium,
		Text = "Thanks for supporting the camp!",
		TextSize = 15,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = body
	})

	local v25 = not self.compact and 0 or v11.TAB.X + v11.PAD * 2
	local v26 = not self.compact and 8 or v11.SCROLL_BAR
	self.scroll = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(v25, v2),
		Size = UDim2.new(1, -(v25 + (not self.compact and 0 or v11.PAD)), 1, -v2 * (self.compact and 2 or 1)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = color.textDim,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = body
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 22), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 18),
			PaddingLeft = UDim.new(0, v26 / 2),
			PaddingRight = UDim.new(0, v26 / 2)
		})
	})

	self.sections = {}
	local total = 4

	if Store.get("StarterDeal") then
		local v27 = if self.compact then v11.STARTER_HEIGHT else v5
		self.dealSection = Create("Frame", {
			Name = "StarterDeal",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, v27 + 14),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = self.scroll
		})

		self.dealHeight = v27 + 14
		self:createStarterDealCard(self.dealSection, Vector2.new(margin, 14))
	end

	self:createGiftChip()

	for k, tab in tabList do
		local v27

		if tab == v15 then
			v27 = (not self.featuredOn and 0 or vector2_2.Y) + (not self.dealOn and 0 or (self.featuredOn and 16 or 0) + v9)
		elseif tab.id == v16.id then
			local y = CratePanel.sizeOf(self.compact).Y
			local v28 = not self.cratesStacked and 1 or math.max(1, crateSeriesCount())
			v27 = y * v28 + self.crateGap * (v28 - 1)
		elseif tab == v18 then
			v27 = v5 + 16 + v6
		elseif tab.id == v17.id then
			v27 = EggPanel.HEIGHT
		elseif tab.id == "Passes" then
			local v28 = Store.passes.DoubleXp and 1 or 0

			if self.compact then
				v27 = v11.STARTER_HEIGHT + (v5 + 16) * (v28 + 2)
			else
				v27 = v5 * (v28 + 2) + (v28 + 1) * 16
			end
		else
			v27 = v6 * 2 + 16
		end

		local section = self:createSection(tab, k, v27)

		if tab == v15 then
			self:createDealsPage(section)
		elseif tab.id == v16.id then
			self:createCratePage(section)
		elseif tab == v18 then
			self:createSeasonPage(section)
		elseif tab.id == "Passes" then
			self:createPassesPage(section)
		elseif tab.id == v17.id then
			self:createEggsPage(section)
		else
			local v28

			if tab.id == "Money" then
				v28 = v20
			else
				v28 = v21
			end

			self:createItemsPage(section, v28)
		end

		table.insert(self.sections, { id = tab.id, offset = total })
		total += (tab.noHead and 0 or v3) + v27 + 22
	end

	local v27 = size2.Y - Kit.WINDOW_HEADER - v2 * (self.compact and 2 or 1)
	self.maxScroll = math.max(0, total - 22 + 18 - v27)

	table.insert(lobbyView.connections, self.scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if not self.scrollingTo then
			self:highlightTab(self:visibleSection())
		end
	end))

	table.insert(lobbyView.connections, Purchases.onPrice(function()
		self:refreshCards()
	end))

	table.insert(lobbyView.connections, Purchases.onPolicy(function()
		self:refreshCards()
	end))

	self:highlightTab(self.tab)
end

function StoreWindow.styleWindow(p)
	StoreCards.styleWindow(p.shop, size2)
end

function StoreWindow:createTab(parent, data, p: number)
	local v25 = StoreCards.THEMES[data.theme]
	local v26 = PixelUi.on()
	local v27 = {
		Name = data.id .. "Tab",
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

	if self.compact then
		position = UDim2.fromOffset(v11.PAD + v.X / 2, v11.PAD + (p - 1) * (v.Y + v11.TAB_GAP) + v.Y / 2)
	else
		position = UDim2.fromOffset(margin + (p - 1) * (v.X + 10) + v.X / 2, 14 + v.Y / 2)
	end

	v27.Position = position

	v27.Size = UDim2.fromOffset(v.X, v.Y)
	v27.BackgroundColor3 = color2
	v27.BackgroundTransparency = v26 and 1 or 0

	v27.Parent = parent
	local parent2 = Create("TextButton", v27)
	local v28, v29

	if v26 then
		v28 = nil
		v29 = nil
	else
		v28 = Create("UIGradient", { Rotation = 90, Parent = parent2 })
		v29 = Create("UIStroke", {
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent2
		})
	end

	local create = Create("UIScale", { Parent = parent2 })
	local v30

	if v26 then
		v30 = StoreCards.pixelTab(parent2, v25)
	else
		v30 = nil
	end

	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, v.Y),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = parent2
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local v31 = self.compact and 36 or 32

	local icon = Kit.icon(data.icon, {
		Size = UDim2.fromOffset(v31, v31),
		LayoutOrder = 1,
		Parent = parent3
	})
	local text = StoreCards.text
	local v32 = {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = data.text,
		LayoutOrder = 2,
		Parent = parent3
	}
	local v42

	if v12 then
		v42 = v13.TAB_TEXT
	else
		v42 = not compact2 and 22 or v11.TEXT
	end

	local v43 = text(v32, v42)

	local fitTabText = StoreCards.fitTabText
	local v44

	if v12 then
		v44 = v13.TAB_TEXT
	else
		v44 = not compact2 and 22 or v11.TEXT
	end

	fitTabText(parent2, icon, v43, v44)
	local tab = { active = false, hover = false }
	local function paint()
		if v30 then
			v30(tab.active, tab.hover)
		else
			local top = v25.top
			local bottom = v25.bottom

			if not tab.active then
				top = top:Lerp(color.panel, 0.55)
				bottom = bottom:Lerp(color.panel, 0.62)
			end

			if tab.hover then
				top = top:Lerp(color2, 0.15)
			end

			v28.Color = ColorSequence.new(top, bottom)
			local v45 = v29
			local color7 = if tab.active then color2 else color3
			v45.Color = color7
		end

		create.Scale = tab.active and not v30 and 1.05 or 1
		parent2.ZIndex = tab.active and 3 or tab.hover and 2 or 1
	end
	function tab.setActive(active: boolean)
		tab.active = active
		paint()
	end
	local function setHover(hover: boolean) -- 4 equivalent calls inferred from this helper
		tab.hover = hover
		paint()
	end
	parent2.MouseEnter:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	parent2.MouseLeave:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	parent2.SelectionGained:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	parent2.SelectionLost:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	parent2.Activated:Connect(function()
		Sounds.play("UIClick")
		self:selectTab(data.id)
	end)
	paint()
	return tab
end

function StoreWindow:createSection(data, layoutOrder: number, p: number)
	local section = Create("Frame", {
		Name = data.id,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, (data.noHead and 0 or v3) + p),
		BackgroundTransparency = 1,
		Parent = self.scroll
	})

	if data.noHead then
		return section
	end

	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 2),
		Size = UDim2.fromOffset(0, v3 - 12),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = section
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon(data.icon, { Size = UDim2.fromOffset(46, 46), LayoutOrder = 1, Parent = parent })
	StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = data.title,
		LayoutOrder = 2,
		Parent = parent
	}, 40, 3.5)

	if data.id == "Boosts" then
		self.ownedChip = self:createOwnedChip(parent)
	end

	return section
end

function StoreWindow:createOwnedChip(parent)
	local parent2

	if PixelUi.on() then
		parent2 = PixelUi.image("ui_pill", {
			Size = UDim2.fromOffset(0, self.compact and 46 or 40),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 3,
			Parent = parent
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 16),
			Parent = parent2
		})
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = parent2
		})
	else
		parent2 = Create("Frame", {
			Size = UDim2.fromOffset(0, 40),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color.panelEdge,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Parent = parent
		}, {
			Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 12) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})
	end

	local function text(layoutOrder: number, text3: string)
		local text2 = StoreCards.text
		local v25 = {
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			RichText = true,
			Text = text3,
			LayoutOrder = layoutOrder,
			Parent = parent2
		}
		local v26

		if v12 then
			v26 = v13.OWNED
		else
			v26 = not compact2 and 20 or v11.TEXT
		end

		return text2(v25, v26, 2)
	end

	text(1, "You own")
	Kit.icon("reviveTicket", { Size = UDim2.fromOffset(30, 30), LayoutOrder = 2, Parent = parent2 })
	local tickets = text(3, "")
	Create("Frame", {
		Size = UDim2.fromOffset(6, 1),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		Parent = parent2
	})
	Kit.icon("diamondBoost", { Size = UDim2.fromOffset(30, 30), LayoutOrder = 5, Parent = parent2 })
	return { tickets = tickets, boosts = text(6, "") }
end

function StoreWindow:createCratePage(parent)
	local size = CratePanel.sizeOf(self.compact)
	local v25 = self.crateNoHead and 0 or v3
	local v26 = not self.cratesStacked and 1 or math.max(1, crateSeriesCount())
	local cratePage = Create("Frame", {
		Position = UDim2.fromOffset(0, v25),
		Size = UDim2.new(1, 0, 0, size.Y * v26 + self.crateGap * (v26 - 1)),
		BackgroundTransparency = 1,
		Parent = parent
	})

	self.cratePage = cratePage
	self.cratePanels = {}
	self.crateTabRow = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -margin, 0, v3 / 2),
		Size = UDim2.fromOffset(0, vector2_4.Y),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 3,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.crateArrows = {}

	for _, v27 in { -1, 1 } do
		local parent2 = Create("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, v27 * (size.X / 2 - 1), 0, size.Y / 2),
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Image = "",
			Visible = false,
			ZIndex = 30,
			Parent = cratePage
		})

		local icon = Kit.icon("play", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(34, 34),
			ZIndex = 30,
			Parent = parent2
		})

		if v27 < 0 then
			Kit.flipIcon(icon)
		end

		local create = Create("UIScale", { Parent = icon })
		local function hover(flag: boolean) -- 4 equivalent calls inferred from this helper
			Kit.tween(create, 0.12, {
				Scale = flag and 1.12 or 1
			})
		end
		parent2.MouseEnter:Connect(function()
			hover(true) -- inferred equivalent call
		end)
		parent2.MouseLeave:Connect(function()
			hover(false) -- inferred equivalent call
		end)
		parent2.SelectionGained:Connect(function()
			hover(true) -- inferred equivalent call
		end)
		parent2.SelectionLost:Connect(function()
			hover(false) -- inferred equivalent call
		end)
		parent2.Activated:Connect(function()
			Sounds.play("UIClick")
			create.Scale = 0.88
			Kit.tween(create, 0.2, { Scale = 1.12 }, Enum.EasingStyle.Back)
			self:flipCrate(v27)
		end)
		table.insert(self.crateArrows, parent2)
	end

	local disconnect = InputMode.onPress(function(p, flag: boolean)
		if not flag or not self.shop.isOpen() or #self.cratePanels < 2 then
			return
		end

		if self.cratesStacked then
			local raidRing = self.raidRing
			local v27 = p == Enum.KeyCode.ButtonL1 and -1 or p == Enum.KeyCode.ButtonR1 and 1 or nil

			local selectedObject = GuiService.SelectedObject

			if raidRing and v27 and selectedObject then
				for _, index in raidRing.indices do
					if selectedObject:IsDescendantOf(self.cratePanels[index].root) then
						raidRing.manual = true
						self:showRaidCrate(raidRing.at + v27, v27)
						return
					end
				end
			end
		else
			local v27 = p == Enum.KeyCode.ButtonL1 and -1 or p == Enum.KeyCode.ButtonR1 and 1 or nil

			local selectedObject = GuiService.SelectedObject

			if v27 and selectedObject and selectedObject:IsDescendantOf(cratePage) then
				self:flipCrate(v27)
			end
		end
	end)
	table.insert(self.lobbyView.connections, { Disconnect = disconnect })
	self:refreshCrateSeries()
	return cratePage
end

local function crateSeriesNow()
	local v25 = serverNow() -- inferred equivalent call
	local currentSeries = Crates.currentSeries(v25)
	local result = {}

	for _, v26 in Crates.openList(v25) do
		if v26.event then
			table.insert(result, v26)
		end
	end

	if currentSeries then
		table.insert(result, currentSeries)
	end

	local v26 = {}
	local v27 = {}

	for _, v28 in Crates.openList(v25) do
		if v28 == currentSeries or v28.event then
			continue
		end

		local v29 = if v28.raid then v26 else v27
		table.insert(v29, v28)
	end

	table.sort(v27, function(a, b): boolean
		return (a.season or 0) < (b.season or 0)
	end)

	table.sort(v26, function(a, b): boolean
		return (a.order or 0) < (b.order or 0)
	end)

	for _, v28 in v27 do
		table.insert(result, v28)
	end

	for _, v28 in v26 do
		table.insert(result, v28)
	end

	return result, currentSeries
end

function StoreWindow:raidMedals(p)
	local bossOfCrate = Raid.bossOfCrate(p.id)
	local v25 = Raid.byBoss[bossOfCrate] or {}
	local shop = v25.shop or Raid.shop
	local price = (type(shop) ~= "table" or type(shop.crate) ~= "number") and 10 or shop.crate

	local medalIcon = v25.medalIcon or "krakenMedal"
	local icon = Kit.hasIcon(medalIcon)
	local v26 = {
		icon = not icon and "medalSilver" or medalIcon,
		tint = 0,
		name = 0,
		price = 0,
		hideEmpty = true,
		empty = 0,
		get = 0,
		onOpen = 0
	}
	local color7

	if not icon then
		if bossOfCrate == Raid.defaultBoss then
			color7 = Color3.fromRGB(110, 235, 245)
		else
			color7 = Color3.fromRGB(150, 240, 120)
		end
	end

	v26.tint = color7

	v26.name = v25.medalName or "Raid Medals"
	v26.price = price

	function v26.empty()
		local lobbyView = self.lobbyView

		if not (lobbyView and lobbyView.playRaid and lobbyView.isRaidLocked) then
			return nil
		end

		local medalName = v25.medalName or "Raid Medals"

		if lobbyView:isRaidLocked() then
			return {
				text = `Raid unlocks at Normal wave {Raid.unlockWave}`,
				line = `Earn {medalName} in Raids`,
				icon = "lock",
				enabled = false
			}
		end

		return {
			text = "Play Raid",
			line = `Earn {medalName} in Raids`,
			icon = "play",
			enabled = true,
			onPress = function()
				self:close()
				lobbyView:playRaid()
			end
		}
	end

	function v26.get()
		return Raid.medalsOf(self.profile, bossOfCrate)
	end

	function v26.onOpen(value)
		if Raid.medalsOf(self.profile, bossOfCrate) < price then
			Sounds.play("Denied")
		else
			Net.get("Request"):FireServer("RaidShop", {
				item = "Crate",
				boss = bossOfCrate,
				count = value or 1
			})
		end
	end

	return v26
end

function StoreWindow:refreshCrateSeries(): boolean
	if not self.cratePage then
		return false
	end

	local v25, v26 = crateSeriesNow()
	local ids = {}

	for _, v27 in v25 do
		table.insert(ids, v27.id)
	end

	local joined = table.concat(ids, ",")

	if joined == self.crateKey then
		return false
	end

	self.crateKey = joined

	for _, cratePanel in self.cratePanels do
		cratePanel.root:Destroy()
	end

	table.clear(self.cratePanels)

	for _, uiListLayout in self.crateTabRow:GetChildren() do
		if not uiListLayout:IsA("UIListLayout") then
			uiListLayout:Destroy()
		end
	end

	self.crateTabs = {}

	if self.raidRing then
		self.raidRing.root:Destroy()
		self.raidRing = nil
	end

	local v27 = nil
	local count = 0
	local v28 = {}

	for k, v29 in v25 do
		local new = CratePanel.new
		local cratePage = self.cratePage
		local id = v29.id
		local v30 = {
			OnBuy = function(p: string)
				Purchases.prompt(p, "StoreCrates")
			end,
			Compact = self.compact,
			Past = v29 ~= v26 and not (v29.raid or v29.event),
			New = v29 == v26 and Crates.isNew(v29, serverNow()),
			Medals = 0
		}
		local medals

		if v29.raid then
			medals = self:raidMedals(v29)
		end

		v30.Medals = medals
		local v31 = new(cratePage, id, v30)

		v31.root.AnchorPoint = Vector2.new(0.5, 0)

		if self.cratesStacked then
			local y = CratePanel.sizeOf(self.compact).Y
			local v32

			if v29.raid and v27 then
				v32 = v27
			else
				count += 1

				if v29.raid then
					v27 = count
					v32 = v27
				else
					v32 = count
				end
			end

			if v29.raid then
				table.insert(v28, k)
			end

			v31.root.Position = UDim2.new(0.5, 0, 0, (v32 - 1) * (y + self.crateGap))
			v31.root.Visible = not v29.raid or #v28 == 1
		else
			v31.root.Position = UDim2.fromScale(0.5, 0)
			v31.root.Visible = k == 1
		end

		if self.profile then
			v31:setProfile(self.profile)
		end

		table.insert(self.cratePanels, v31)
		self.crateTabs[k] = Kit.button({
			Size = UDim2.fromOffset(vector2_4.X, vector2_4.Y),
			Text = v29.name,
			Kind = k == 1 and "accent" or "secondary",
			TextSize = textSize(18), -- inferred equivalent call
			LayoutOrder = k,
			OnClick = function()
				self:showCrate(k)
			end,
			Parent = self.crateTabRow
		})
	end

	if self.cratesStacked and #v28 > 1 then
		self:createRaidRing(v28, v27)
	end

	local visible

	if #v25 > 1 then
		visible = not self.cratesStacked
	else
		visible = false
	end

	self.crateTabRow.Visible = visible and not self.crateNoHead

	for _, crateArrow in self.crateArrows do
		crateArrow.Visible = visible
	end

	self.crateIndex = 1
	self.cratePanel = self.cratePanels[1]
	return true
end

function StoreWindow:showCrate(p: number)
	local count = #self.cratePanels

	if count == 0 then
		return
	end

	local crateIndex = (p - 1) % count + 1
	self.crateIndex = crateIndex

	if self.cratesStacked then
		local raidRing = self.raidRing
		local index = raidRing and table.find(raidRing.indices, crateIndex)

		if raidRing and index then
			self:showRaidCrate(index, 0, true)
			return
		end

		self.cratePanel = self.cratePanels[crateIndex]
		self.cratePanel:refresh()
	else
		for k, cratePanel in self.cratePanels do
			cratePanel.root.Visible = k == crateIndex
			local crateTab = self.crateTabs[k]

			if crateTab then
				crateTab.setKind(k == crateIndex and "accent" or "secondary")
			end
		end

		self.cratePanel = self.cratePanels[crateIndex]
		self.cratePanel:refresh()
	end
end

function StoreWindow:createRaidRing(indices, p: number)
	local cratePage = self.cratePage
	local size = CratePanel.sizeOf(self.compact)
	local v25 = (p - 1) * (size.Y + self.crateGap)
	local touch = Kit.isTouch()
	local v26

	if touch then
		v26 = Vector2.new(112, 180)
	else
		v26 = vector2_3
	end

	local v27 = Create("Frame", {
		Name = "RaidRing",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 30,
		Parent = cratePage
	})

	local raidRing = {
		root = v27,
		indices = indices,
		at = 1,
		timer = 0,
		manual = false,
		hover = false,
		dots = {}
	}
	self.raidRing = raidRing
	local v28 = touch and 72 or 34
	local v29 = touch and 16 or 9

	for _, v30 in { -1, 1 } do
		local parent = Create("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, v30 * (size.X / 2 - 1), 0, v25 + size.Y / 2),
			Size = UDim2.fromOffset(v26.X, v26.Y),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Image = "",
			ZIndex = 30,
			Parent = v27
		})

		local icon = Kit.icon("play", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(v28, v28),
			ZIndex = 30,
			Parent = parent
		})

		if v30 < 0 then
			Kit.flipIcon(icon)
		end

		local create = Create("UIScale", { Parent = icon })
		local function hover(flag: boolean) -- 4 equivalent calls inferred from this helper
			Kit.tween(create, 0.12, {
				Scale = flag and 1.12 or 1
			})
		end
		parent.MouseEnter:Connect(function()
			hover(true) -- inferred equivalent call
		end)
		parent.MouseLeave:Connect(function()
			hover(false) -- inferred equivalent call
		end)
		parent.SelectionGained:Connect(function()
			hover(true) -- inferred equivalent call
		end)
		parent.SelectionLost:Connect(function()
			hover(false) -- inferred equivalent call
		end)
		parent.Activated:Connect(function()
			Sounds.play("UIClick")
			create.Scale = 0.88
			Kit.tween(create, 0.2, { Scale = 1.12 }, Enum.EasingStyle.Back)
			raidRing.manual = true
			self:showRaidCrate(raidRing.at + v30, v30)
		end)
	end

	local count = #indices
	local v30 = touch and 3 or 2
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v25 + 1),
		Size = UDim2.fromOffset(count * v29 + (count - 1) * 6 + v30 * 2, v29 + v30 * 2),
		BackgroundColor3 = color.panelEdge,
		BorderSizePixel = 0,
		ZIndex = 30,
		Parent = v27
	})

	for i = 1, count do
		raidRing.dots[i] = Create("Frame", {
			Position = UDim2.fromOffset(v30 + (i - 1) * (v29 + 6), v30),
			Size = UDim2.fromOffset(v29, v29),
			BackgroundColor3 = Color3.fromRGB(88, 96, 118),
			BorderSizePixel = 0,
			ZIndex = 31,
			Parent = parent
		})
	end

	for _, item in indices do
		local root = self.cratePanels[item].root
		root.MouseEnter:Connect(function()
			raidRing.hover = true
		end)
		root.MouseLeave:Connect(function()
			raidRing.hover = false
		end)
	end

	self:showRaidCrate(1, 0, true)
end

function StoreWindow:showRaidCrate(p: number, _: number, flag: boolean?)
	local raidRing = self.raidRing

	if not raidRing then
		return
	end

	local v25 = #raidRing.indices
	local at = (p - 1) % v25 + 1
	raidRing.at = at
	raidRing.timer = 0

	for k, index in raidRing.indices do
		self.cratePanels[index].root.Visible = k == at
	end

	for k, dot in raidRing.dots do
		local backgroundColor

		if k == at then
			backgroundColor = Color3.fromRGB(246, 247, 251)
		else
			backgroundColor = Color3.fromRGB(88, 96, 118)
		end

		dot.BackgroundColor3 = backgroundColor
	end

	local cratePanel = self.cratePanels[raidRing.indices[at]]
	cratePanel:refresh()

	if
		flag
		or self.cratePanel == nil
		or table.find(raidRing.indices, table.find(self.cratePanels, self.cratePanel) or 0)
	then
		self.cratePanel = cratePanel
		self.crateIndex = raidRing.indices[at]
	end
end

function StoreWindow:updateRaidRing(p: number)
	local raidRing = self.raidRing

	if not raidRing or raidRing.manual or raidRing.hover then
		return
	end

	local selectedObject = GuiService.SelectedObject

	if selectedObject and selectedObject:IsDescendantOf(self.cratePanels[raidRing.indices[raidRing.at]].root) then
		return
	end

	raidRing.timer += p

	if raidRing.timer >= 6 then
		self:showRaidCrate(raidRing.at + 1, 1)
	end
end

function StoreWindow:flipCrate(p: number)
	self:showCrate((self.crateIndex or 1) + p)
end

function StoreWindow:showCrateSeries(p: string?)
	for k, v25 in self.cratePanels or {} do
		if p == nil or v25.series.id == p then
			self:showCrate(k)
			break
		end
	end
end

local function passMedal(p: string) -- 4 equivalent calls inferred from this helper
	return if StoreCards.MEDAL[p] then p else nil
end

function StoreWindow:createPassesPage(p)
	if self.compact then
		self:createStarterCard(p, Vector2.new(margin, v3))
		local v25 = v3 + v11.STARTER_HEIGHT + 16
		self:createPassCard(p, "VIP", Vector2.new(margin, v25))
		self:createPassCard(p, "DoubleMoney", Vector2.new(margin, v25 + v5 + 16))

		if Store.passes.DoubleXp then
			self:createPassCard(p, "DoubleXp", Vector2.new(margin, v25 + (v5 + 16) * 2))
		end
	else
		self:createStarterCard(p, Vector2.new(margin, v3))
		local v25 = v3 + v5 + 16
		self:createPassCard(p, "VIP", Vector2.new(margin, v25))
		self:createPassCard(p, "DoubleMoney", Vector2.new(margin + v4 + 16, v25))

		if Store.passes.DoubleXp then
			self:createPassCard(p, "DoubleXp", Vector2.new(margin, v25 + v5 + 16))
		end
	end
end

function StoreWindow:buyPass(p: string, value: string?)
	if not self:owns(p) then
		Purchases.prompt(p, value or "StorePasses")
	end
end

local function ownedLabel(inner, udim: UDim2, p: number)
	return StoreCards.text({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = udim,
		Size = UDim2.fromOffset(260, p + 8),
		Text = "OWNED",
		TextColor3 = Color3.fromRGB(140, 255, 120),
		Visible = false,
		ZIndex = 5,
		Parent = inner
	}, p, 3)
end

function StoreWindow:createPassCard(parent, name: string, vector2_5: Vector2)
	local def = Store.get(name)

	if self.compact then
		self:createCompactPassCard(parent, name, vector2_5)
		return
	end

	local card = StoreCards.card({
		Name = name,
		Position = UDim2.fromOffset(vector2_5.X, vector2_5.Y),
		Size = Vector2.new(v4, v5),
		Theme = v22[name],
		TagSize = tagSize(), -- inferred equivalent call
		Parent = parent,
		OnPress = function()
			self:buyPass(name)
		end
	})

	table.insert(self.cardList, card)
	local inner = card.inner
	local innerSize = card.innerSize
	StoreCards.art(card, {
		Center = Vector2.new(98, innerSize.Y / 2),
		Size = 172,
		Medal = passMedal(name), -- inferred equivalent call
		Icon = Store.get(name).icon
	})

	local v25 = innerSize.X - 192 - 8
	StoreCards.text({
		Position = UDim2.fromOffset(192, 6),
		Size = UDim2.fromOffset(v25, 42),
		Text = def.name,
		ZIndex = 4,
		Parent = inner
	}, 34, 3)
	local v26

	if v12 then
		v26 = def.shortPerks or def.perks
	else
		v26 = def.perks
	end

	for k, text2 in v26 do
		local text = StoreCards.text
		local v27

		if v12 then
			v27 = 52 + (k - 1) * v13.PERK_GAP
		else
			v27 = 48 + (k - 1) * 24
		end

		text({
			Position = UDim2.fromOffset(192, v27),
			Size = UDim2.fromOffset(v25, not v12 and 22 or v13.PERK_GAP - 2),
			FontFace = font.bold,
			Text = text2,
			ZIndex = 4,
			Parent = inner
		}, not v12 and 17 or v13.PERK, 2)
	end

	local udim = UDim2.fromOffset(192 + v25 / 2, innerSize.Y - 30)
	local price, price2 = StoreCards.price(inner, udim, 40)
	self.cards[name] = {
		kind = "pass",
		key = name,
		def = def,
		card = card,
		priceRow = price,
		price = price2,
		owned = ownedLabel(inner, udim, 36)
	}
end

function StoreWindow:createCompactPassCard(parent, name: string, vector2_5: Vector2)
	local def = Store.get(name)
	local card = StoreCards.card({
		Name = name,
		Position = UDim2.fromOffset(vector2_5.X, vector2_5.Y),
		Size = Vector2.new(width, v5),
		Theme = v22[name],
		TagSize = v11.TEXT,
		Parent = parent,
		OnPress = function()
			self:buyPass(name)
		end
	})

	table.insert(self.cardList, card)
	local inner = card.inner
	local innerSize = card.innerSize
	StoreCards.art(card, {
		Center = Vector2.new(96, innerSize.Y / 2),
		Size = 160,
		Medal = passMedal(name), -- inferred equivalent call
		Icon = Store.get(name).icon
	})

	local v25 = innerSize.X - v11.RIGHT_W - 192 - 10
	StoreCards.text({
		Position = UDim2.fromOffset(192, 6),
		Size = UDim2.fromOffset(v25, 46),
		Text = def.name,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = inner
	}, 40, 3.5)

	for k, text in def.shortPerks or def.perks do
		StoreCards.text({
			Position = UDim2.fromOffset(192, 54 + (k - 1) * 34),
			Size = UDim2.fromOffset(v25, 32),
			FontFace = font.bold,
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
			Parent = inner
		}, v11.TEXT, 2)
	end

	local udim = UDim2.fromOffset(innerSize.X - v11.RIGHT_W / 2, innerSize.Y / 2)
	local price, price2 = StoreCards.price(inner, udim, 50)
	self.cards[name] = {
		kind = "pass",
		key = name,
		def = def,
		card = card,
		priceRow = price,
		price = price2,
		owned = ownedLabel(inner, udim, 40)
	}
end

function StoreWindow:createStarterCard(parent, vector2_5: Vector2)
	local starterPack = Store.get("StarterPack")
	local compact = self.compact
	local card = StoreCards.card
	local starterPack2 = {
		Name = "StarterPack",
		Position = UDim2.fromOffset(vector2_5.X, vector2_5.Y),
		Size = 0,
		Theme = "orange",
		TagSize = 0,
		Parent = 0,
		OnPress = 0
	}
	local v25 = width
	local v26 = if compact then v11.STARTER_HEIGHT else v5
	starterPack2.Size = Vector2.new(v25, v26)
	starterPack2.TagSize = tagSize() -- inferred equivalent call
	starterPack2.Parent = parent
	function starterPack2.OnPress()
		self:buyPass("StarterPack")
	end

	local card2 = card(starterPack2)

	table.insert(self.cardList, card2)
	local inner = card2.inner
	local innerSize = card2.innerSize
	StoreCards.art(card2, {
		Center = Vector2.new(compact and 104 or 118, innerSize.Y / 2),
		Size = compact and 170 or 182,
		Medal = passMedal("StarterPack"), -- inferred equivalent call
		Icon = Store.get("StarterPack").icon
	})

	if starterPack.tag then
		StoreCards.tag(card2, starterPack.tag, "left")
	end

	local v27 = compact and 206 or 232
	local v28 = not compact and 380 or innerSize.X - v11.RIGHT_W - v27 - 10
	local v29 = compact and 34 or v12 and 32 or 28
	local v30 = compact and 30 or 14
	StoreCards.text({
		Position = UDim2.fromOffset(v27, v30),
		Size = UDim2.fromOffset(v28, 46),
		Text = starterPack.name,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = inner
	}, 40, 3.5)

	for k, perk in starterPack.perks do
		local text = StoreCards.text
		local v31 = {
			Position = UDim2.fromOffset(v27, v30 + 50 + (k - 1) * v29),
			Size = UDim2.fromOffset(v28, v29 - 2),
			FontFace = font.bold,
			Text = `+ {perk}`,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
			Parent = inner
		}
		local v32

		if v12 then
			v32 = v13.STARTER_PERK
		else
			v32 = not compact2 and 21 or v11.TEXT
		end

		text(v31, v32, 2)
	end

	if starterPack.note then
		local text = StoreCards.text
		local v31 = {
			Position = UDim2.fromOffset(v27, v30 + 52 + #starterPack.perks * v29),
			Size = UDim2.fromOffset(v28, v29 - 4),
			FontFace = font.bold,
			Text = starterPack.note,
			TextColor3 = Color3.fromRGB(255, 232, 200),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
			Parent = inner
		}
		local v32

		if v12 then
			v32 = v13.PERK
		else
			v32 = not compact2 and 17 or v11.TEXT
		end

		text(v31, v32, 2)
	end

	local v31 = v27 + v28 + (innerSize.X - v27 - v28) / 2

	local worthRow, worth, save = self:createWorthRow(
		inner,
		UDim2.fromOffset(v31, not compact and 58 or innerSize.Y / 2 - 30)
	)
	local udim = UDim2.fromOffset(v31, not compact and 132 or innerSize.Y / 2 + 36)
	local price, price2 = StoreCards.price(inner, udim, 50)
	self.cards.StarterPack = {
		kind = "pass",
		key = "StarterPack",
		def = starterPack,
		card = card2,
		priceRow = price,
		price = price2,
		owned = ownedLabel(inner, udim, 42),
		worthRow = worthRow,
		worth = worth,
		save = save
	}
end

function StoreWindow:createWorthRow(parent, position: UDim2)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(0, self.compact and 44 or v12 and 40 or 34),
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

	StoreCards.text({
		Visible = not self.compact,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		Text = "Worth",
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = parent2
	}, v12 and 26 or 22, 2)

	Purchases.paintRobux(Create("ImageLabel", {
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = parent2
	}))

	local text = StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = "",
		LayoutOrder = 3,
		ZIndex = 5,
		Parent = parent2
	}, v12 and 30 or textSize(26), 2.5) -- inferred equivalent call

	local v25 = PixelUi.on()
	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 0, 3),
		BackgroundColor3 = color6,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = text
	})

	if v25 then
		parent3.BackgroundTransparency = 0.35
		local function place() -- 1 equivalent call inferred from this helper
			parent3.Position = UDim2.new(0.5, 0, 0.5, text.TextSize / 12)
			parent3.Size = UDim2.new(1, 6, 0, text.TextSize / 10)
		end

		place() -- inferred equivalent call
		text:GetPropertyChangedSignal("TextSize"):Connect(place)
	else
		Create("UIStroke", {
			Color = color3,
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent3
		})
	end

	local parent4

	if v25 then
		parent4 = PixelUi.image("ui_chip", {
			Size = UDim2.fromOffset(0, self.compact and 42 or 32),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = color6,
			LayoutOrder = 4,
			ZIndex = 5,
			Parent = parent2
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			Parent = parent4
		})
	else
		parent4 = Create("Frame", {
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color6,
			BorderSizePixel = 0,
			LayoutOrder = 4,
			ZIndex = 5,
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

	return parent2, text, (StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		ZIndex = 6,
		Parent = parent4
	}, v12 and 26 or textSize(21), 2)) -- inferred equivalent call
end

function StoreWindow:createDealsPage(p)
	if self.featuredOn then
		self:createFeatured(p)
	end

	if self.dealOn then
		self:createDealCard(p, not self.featuredOn and 0 or vector2_2.Y + 16)
	end
end

function StoreWindow:featuredSpecs()
	local localPlayer = Players.LocalPlayer
	local result = {}

	if Season.available(localPlayer) then
		local current = Season.current(serverNow())
		local premiumHighlights, v25, v26 = Season.premiumHighlights(current)
		local v27 = v25 and Costumes.itemOf(v25)
		local v28 = Crates.series[v26 or "Necro"]
		local v29 = {
			id = "Season",
			kicker = string.upper(current.name),
			title = string.upper(current.title),
			line = 0,
			jump = "Season",
			short = 0,
			pixelBanner = 0
		}
		local line

		if current.featured then
			line = current.featured
		elseif v27 then
			line = `{Season.maxTier} tiers of rewards · {v27.name} costume set`
		else
			line = `{Season.maxTier} tiers of rewards · {premiumHighlights} {v28.name}s in Premium`
		end

		v29.line = line

		v29.short = `{Season.maxTier} tiers of rewards`
		v29.pixelBanner = current.pixelBanner
		table.insert(result, v29)
	end

	local v25 = Crates.available(localPlayer) and Crates.currentSeries(serverNow())

	if v25 then
		table.insert(result, {
			id = "Crates",
			kicker = "LOOT CRATE",
			title = v25.feature.title,
			line = v25.feature.line,
			jump = "Crates",
			series = v25.id,
			short = v25.feature.short,
			pixelBanner = v25.feature.pixelBanner
		})
	end

	if Crates.available(localPlayer) then
		for _, v26 in Crates.openList(serverNow()) do
			if v26.raid and v26.feature and v26 ~= v25 then
				table.insert(result, {
					id = `Crates{v26.id}`,
					kicker = "RAID CRATE",
					title = v26.feature.title,
					line = v26.feature.line,
					jump = "Crates",
					series = v26.id,
					short = v26.feature.short,
					pixelBanner = v26.feature.pixelBanner,
					pixelBannerFallback = v26.feature.pixelBannerFallback
				})
			end
		end
	end

	table.insert(result, {
		id = "StarterPack",
		kicker = Store.passes.StarterPack.tag,
		title = "STARTER PACK",
		line = "15,000 Money · 3 Revive Tickets · Diamond Boost",
		pass = "StarterPack",
		short = "Money, tickets, a boost"
	})

	table.insert(result, {
		id = "VIP",
		kicker = "GAMEPASS",
		title = "VIP",
		line = "+25% Money and a free revive every match",
		pass = "VIP",
		short = "+25% Money, free revive"
	})

	return result
end

function StoreWindow:createFeatured(parent)
	local v25 = vector2_2
	local pixel = PixelUi.on()
	local v26 = Create("TextButton", {
		Name = "Featured",
		Position = UDim2.fromOffset(margin, 0),
		Size = UDim2.fromOffset(v25.X, v25.Y),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		ClipsDescendants = true,
		Text = "",
		Parent = parent
	})

	if not pixel then
		Create("UIStroke", {
			Color = color3,
			Thickness = 4,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v26
		})
	end

	local featured = {
		root = v26,
		slides = {},
		specs = self:featuredSpecs(),
		order = {},
		index = 1,
		timer = 0,
		hover = false
	}
	self.featured = featured
	featured.pixel = pixel

	if pixel then
		PixelUi.image("ui_card_edge", { Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = v26 })
	end

	for _, spec in featured.specs do
		featured.slides[spec.id] = self:createSlide(v26, spec)
	end

	featured.dots = Create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -16),
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = v26
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	featured.dotList = {}
	featured.dotImages = {}

	for _, v27 in { -1, 1 } do
		local parent2

		if pixel then
			parent2 = Create("TextButton", {
				AnchorPoint = Vector2.new(v27 < 0 and 0 or 1, 0.5),
				Position = UDim2.new(v27 < 0 and 0 or 1, v27 * -12, 0.5, 0),
				Size = UDim2.fromOffset(46, 46),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Selectable = false,
				Text = "",
				ZIndex = 8,
				Parent = v26
			})

			PixelUi.image("ui_card", {
				Size = UDim2.fromScale(1, 1),
				ImageTransparency = 0.25,
				ZIndex = 0,
				Parent = parent2
			})
		else
			parent2 = Create("TextButton", {
				AnchorPoint = Vector2.new(v27 < 0 and 0 or 1, 0.5),
				Position = UDim2.new(v27 < 0 and 0 or 1, v27 * -12, 0.5, 0),
				Size = UDim2.fromOffset(46, 46),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Selectable = false,
				Text = "",
				ZIndex = 8,
				Parent = v26
			}, { Create("UICorner", { CornerRadius = Style.radius.round }) })
		end

		StoreCards.text({
			Size = UDim2.fromScale(1, 1),
			FontFace = font.display,
			Text = v27 < 0 and "<" or ">",
			ZIndex = 9,
			Parent = parent2
		}, 30, 2.5)

		parent2.Activated:Connect(function()
			Sounds.play("UIClick")
			self:showSlide(featured.index + v27, v27)
		end)
	end

	v26.MouseEnter:Connect(function()
		featured.hover = true
	end)
	v26.MouseLeave:Connect(function()
		featured.hover = false
	end)
	v26.Activated:Connect(function()
		if featured.shown then
			self:slideAction(featured.shown.spec)
		end
	end)
end

function StoreWindow:createSlide(parent, spec)
	local v25 = vector2_2
	local v26 = Create("Frame", {
		Name = spec.id,
		Size = UDim2.fromOffset(v25.X, v25.Y),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		Visible = false,
		Parent = parent
	})

	local art = Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = v14[spec.id],
		ScaleType = Enum.ScaleType.Crop,
		Parent = v26
	})

	if
		not PixelUi.art(art, spec.pixelBanner or `banner_{spec.id}`, Enum.ScaleType.Crop)
		and spec.pixelBannerFallback
	then
		PixelUi.art(art, spec.pixelBannerFallback, Enum.ScaleType.Crop)
	end

	if art.ResampleMode == Enum.ResamplerMode.Pixelated then
		for _, v27 in {
			{ 0, 0.4, 0.5 },
			{ 0.4, 0.18, 0.75 }
		} do
			Create("Frame", {
				Position = UDim2.fromScale(v27[1], 0),
				Size = UDim2.fromScale(v27[2], 1),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = v27[3],
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = v26
			})
		end
	else
		Create("Frame", {
			Size = UDim2.fromScale(0.62, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v26
		}, { Create("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.42),
					NumberSequenceKeypoint.new(0.6, 0.72),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) })
	end

	local total = 20
	local parent2

	if PixelUi.on() then
		parent2 = PixelUi.image("ui_ribbon", {
			Position = UDim2.fromOffset(70, total + 22),
			Size = UDim2.fromOffset(0, compact2 and 42 or 30),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = color.accent,
			ZIndex = 4,
			Parent = v26
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
			Parent = parent2
		})
	else
		parent2 = Create("Frame", {
			Position = UDim2.fromOffset(70, total + 22),
			Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color.accent,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = v26
		}, {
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
		Text = spec.kicker,
		TextSize = textSize(17), -- inferred equivalent call
		TextColor3 = color.textDark,
		ZIndex = 5,
		Parent = parent2
	})

	if compact2 then
		total += 4
	end

	local text = StoreCards.text({
		Position = UDim2.fromOffset(70, total + (compact2 and 68 or 56)),
		Size = UDim2.fromOffset(520, 60),
		FontFace = font.display,
		Text = spec.title,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = v26
	}, 52, 4)

	local text2 = StoreCards.text
	local v27 = {
		Position = UDim2.fromOffset(70, total + (compact2 and 130 or 118)),
		Size = UDim2.fromOffset(470, compact2 and 38 or 28),
		FontFace = font.bold,
		Text = 0,
		TextXAlignment = 0,
		ZIndex = 4,
		Parent = 0
	}
	local text3

	if compact2 then
		text3 = spec.short or spec.line
	else
		text3 = spec.line
	end

	v27.Text = text3
	v27.TextXAlignment = Enum.TextXAlignment.Left

	v27.Parent = v26
	local line = text2(v27, textSize(21), 2) -- inferred equivalent call

	local v28 = total + (compact2 and 178 or 162)
	local slide = { frame = v26, spec = spec }

	if spec.pass then
		slide.buy = StoreCards.buyButton({
			Position = UDim2.fromOffset(70, v28),
			Size = UDim2.fromOffset(210, 58),
			TextSize = 32,
			IconSize = 32,
			ZIndex = 5,
			Parent = v26
		}, function()
			self:buyPass(spec.pass, "StoreFeatured")
		end)
		slide.buy.face.Selectable = false
		slide.owned = StoreCards.text({
			Position = UDim2.fromOffset(70, v28 + 4),
			Size = UDim2.fromOffset(220, 50),
			Text = "OWNED",
			TextColor3 = Color3.fromRGB(140, 255, 120),
			TextXAlignment = Enum.TextXAlignment.Left,
			Visible = false,
			ZIndex = 5,
			Parent = v26
		}, 40, 3)
	else
		local button = Kit.button({
			Position = UDim2.fromOffset(70, v28),
			Size = UDim2.fromOffset(210, 58),
			Text = "View",
			Kind = "accent",
			TextSize = 30,
			ZIndex = 5,
			OnClick = function()
				self:slideAction(slide.spec)
			end,
			Parent = v26
		})

		button.face.Selectable = false
	end

	slide.title = text
	slide.line = line
	slide.kicker = label
	slide.art = art
	return slide
end

function StoreWindow:slideAction(data)
	if data.pass then
		self:buyPass(data.pass, "StoreFeatured")
	elseif data.jump then
		self:selectTab(data.jump, nil, data.series)
	end
end

function StoreWindow:refreshFeatured()
	local featured = self.featured

	if not featured then
		return
	end

	local v25 = featured.order[featured.index]

	local randomItemsRestricted = Purchases.randomItemsRestricted()
	local v26 = {}
	local order = {}

	for _, spec in featured.specs do
		local slide = featured.slides[spec.id]

		if spec.series and randomItemsRestricted then
			continue
		end

		local visible

		if spec.pass == nil then
			visible = false
		else
			visible = self:owns(spec.pass)
		end

		local v27 = if visible then v26 else order
		table.insert(v27, spec.id)

		if not slide.buy then
			continue
		end

		slide.buy.root.Visible = not visible
		slide.buy.setText(StoreCards.priceText(spec.pass))
		slide.owned.Visible = visible
	end

	for _, v27 in v26 do
		table.insert(order, v27)
	end

	featured.order = order

	for _, dot in featured.dotList do
		dot:Destroy()
	end

	table.clear(featured.dotList)
	table.clear(featured.dotImages)

	for k in order do
		local parent

		if featured.pixel then
			parent = Create("TextButton", {
				Size = UDim2.fromOffset(18, 12),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Selectable = false,
				Text = "",
				LayoutOrder = k,
				ZIndex = 9,
				Parent = featured.dots
			})

			featured.dotImages[k] = PixelUi.image("ui_chip", {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0,
				Parent = parent
			})
		else
			parent = Create("TextButton", {
				Size = UDim2.fromOffset(14, 14),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Selectable = false,
				Text = "",
				LayoutOrder = k,
				ZIndex = 9,
				Parent = featured.dots
			}, {
				Create("UICorner", { CornerRadius = Style.radius.round }),
				Create("UIStroke", {
					Color = color3,
					Thickness = 2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				})
			})
		end

		parent.Activated:Connect(function()
			self:showSlide(k, k > featured.index and 1 or -1)
		end)
		table.insert(featured.dotList, parent)
	end

	self:showSlide(table.find(order, v25) or 1, 0)
end

function StoreWindow:showSlide(p: number, p2: number)
	local featured = self.featured
	local count = #featured.order

	if count == 0 then
		return
	end

	local v25 = (p - 1) % count + 1
	local shown = featured.shown
	local slide = featured.slides[featured.order[v25]]
	featured.index = v25
	featured.timer = 0
	featured.shown = slide

	for k, dot in featured.dotList do
		local dotImage = featured.dotImages[k]

		if dotImage then
			local imageColor

			if k == v25 then
				imageColor = color2
			else
				imageColor = Color3.fromRGB(110, 110, 120)
			end

			dotImage.ImageColor3 = imageColor
		else
			dot.BackgroundTransparency = k == v25 and 0 or 0.55
		end
	end

	for _, slide2 in featured.slides do
		if slide2 ~= shown and slide2 ~= slide then
			slide2.frame.Visible = false
		end
	end

	if p2 == 0 or not shown or shown == slide then
		if shown and shown ~= slide then
			shown.frame.Visible = false
		end

		slide.frame.Position = UDim2.new()
		slide.frame.Visible = true
	else
		local x = vector2_2.X
		slide.frame.Position = UDim2.fromOffset(x * p2, 0)
		slide.frame.Visible = true
		Kit.tween(shown.frame, 0.45, {
			Position = UDim2.fromOffset(-x * p2, 0)
		}, Enum.EasingStyle.Quart)

		Kit.tween(slide.frame, 0.45, { Position = UDim2.new() }, Enum.EasingStyle.Quart)
		task.delay(0.45, function()
			if featured.shown ~= shown then
				shown.frame.Visible = false
			end
		end)
	end
end

function StoreWindow:createOddsChip(parent, p: string?, callback)
	local v25 = PixelUi.on()
	local oddsChip = Create("TextButton", {
		Name = "CrateOdds",
		Size = UDim2.fromOffset(0, (self.compact or v12) and 34 or 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(20, 16, 32),
		BackgroundTransparency = v25 and 1 or 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = 2,
		ZIndex = 5,
		Visible = false,
		Parent = parent
	}, { Create("UIPadding", {
			PaddingLeft = UDim.new(0, v25 and 12 or 9),
			PaddingRight = UDim.new(0, v25 and 12 or 9)
		}) })

	local v26 = nil
	local v27 = nil

	if v25 then
		local v28 = {
			Size = UDim2.new(1, 24, 1, 0),
			Position = UDim2.fromOffset(-12, 0),
			ZIndex = 0,
			Parent = oddsChip
		}
		PixelUi.image("ui_pill", table.clone(v28))
		v27 = PixelUi.image("ui_card_edge", table.clone(v28))
		v27.Visible = false
	else
		v26 = Create("UIStroke", {
			Color = color3,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = oddsChip
		})
	end

	local text = StoreCards.text
	local v28 = {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = p or self.compact and "Odds ›" or "Crate odds ›",
		ZIndex = 6,
		Parent = oddsChip
	}
	local v29

	if v12 then
		v29 = v13.ODDS
	else
		v29 = not compact2 and 15 or v11.TEXT
	end

	text(v28, v29, 2)

	local function setHover(visible: boolean)
		if v27 then
			v27.Visible = visible
			return
		end

		local v30 = v26
		local color7 = if visible then color2 else color3
		v30.Color = color7
	end
	oddsChip.MouseEnter:Connect(function()
		if v27 then
			v27.Visible = true
		else
			v26.Color = color2
		end
	end)
	oddsChip.MouseLeave:Connect(function()
		if v27 then
			v27.Visible = false
		else
			v26.Color = color3
		end
	end)
	oddsChip.SelectionGained:Connect(function()
		if v27 then
			v27.Visible = true
		else
			v26.Color = color2
		end
	end)
	oddsChip.SelectionLost:Connect(function()
		if v27 then
			v27.Visible = false
		else
			v26.Color = color3
		end
	end)
	oddsChip.Activated:Connect(function()
		Sounds.play("UIClick")

		if callback then
			callback()
		else
			self:selectTab("Crates", nil, oddsChip:GetAttribute("Series"))
		end
	end)
	return oddsChip
end

function StoreWindow:createDealCard(parent, p: number)
	local compact = self.compact
	local card = StoreCards.card({
		Name = "DailyDeal",
		Position = UDim2.fromOffset(margin, p),
		Size = Vector2.new(width, v9),
		Theme = "orange",
		TagSize = tagSize(), -- inferred equivalent call
		Parent = parent,
		OnPress = function()
			self:buyDeal()
		end
	})

	table.insert(self.cardList, card)
	local inner = card.inner
	local innerSize = card.innerSize
	local art = StoreCards.art(card, {
		Center = Vector2.new(compact and 96 or 112, innerSize.Y / 2),
		Size = compact and 130 or 122,
		Icon = "dailyDeal"
	})

	StoreCards.tag(card, "TODAY'S DEAL", "left", color6, color2)
	local v25 = compact and 190 or 232
	local v26 = not compact and 360 or innerSize.X - v11.RIGHT_W - v25 - 10
	local v27 = compact and 26 or 14
	local text = StoreCards.text({
		Position = UDim2.fromOffset(v25, v27),
		Size = UDim2.fromOffset(v26, 42),
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = inner
	}, 36, 3.5)
	local v28 = compact and 36 or 26
	local rows = {}

	for i = 1, 3 do
		local v29 = Create("Frame", {
			Position = UDim2.fromOffset(v25, v27 + 44 + (i - 1) * v28),
			Size = UDim2.fromOffset(v26, v28),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = inner
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		rows[i] = {
			frame = v29,
			label = StoreCards.text({
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = font.bold,
				Text = "",
				LayoutOrder = 1,
				ZIndex = 4,
				Parent = v29
			}, textSize(21), 2) -- inferred equivalent call
		}
	end

	local oddsChip = self:createOddsChip(rows[1].frame)
	local v29 = v25 + v26 + (innerSize.X - v25 - v26) / 2
	local worthRow, worth, save = self:createWorthRow(inner, UDim2.fromOffset(v29, compact and 40 or 28))
	local v30 = compact and 96 or 80
	local buyButton = StoreCards.buyButton({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v29, v30),
		Size = UDim2.fromOffset(240, compact and 60 or 56),
		TextSize = 32,
		IconSize = 32,
		ZIndex = 4,
		Parent = inner
	}, function()
		self:buyDeal()
	end)
	buyButton.face.Selectable = false
	self.dealCard = {
		card = card,
		art = art,
		title = text,
		rows = rows,
		odds = oddsChip,
		worthRow = worthRow,
		worth = worth,
		save = save,
		buy = buyButton,
		bought = StoreCards.text({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v29, v30),
			Size = UDim2.fromOffset(not compact and 300 or v11.RIGHT_W - 10, 46),
			Text = compact and "BOUGHT!" or "BOUGHT TODAY!",
			TextColor3 = Color3.fromRGB(140, 255, 120),
			Visible = false,
			ZIndex = 5,
			Parent = inner
		}, 32, 3),
		clock = StoreCards.text({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v29, compact and 148 or 124),
			Size = UDim2.fromOffset(not compact and 320 or v11.RIGHT_W - 10, compact and 34 or 22),
			FontFace = font.bold,
			Text = "",
			ZIndex = 4,
			Parent = inner
		}, textSize(18), 2) -- inferred equivalent call
	}
end

function StoreWindow:todayDeal()
	local dealDay = Store.dealDay(serverNow())
	return Store.dealOf(dealDay, (self.profile.store or {}).dealCrates == true), dealDay
end

function StoreWindow:dealBought(p: number): boolean
	return (self.profile.store or {}).dealDay == p
end

function StoreWindow:buyDeal()
	local todayDeal, day = self:todayDeal()

	if self:dealBought(day) then
		return
	end

	Net.get("Request"):FireServer("DealIntent", { day = day, id = todayDeal.id })
	Purchases.prompt(Store.dealProduct, "StoreDeal")
end

function StoreWindow:refreshDeal()
	local dealCard = self.dealCard

	if not dealCard then
		return
	end

	local todayDeal, day = self:todayDeal()
	dealCard.day = day
	local dealSeries = Store.dealSeriesOf(day)
	dealCard.title.Text = Store.dealNameOf(todayDeal, dealSeries)
	Kit.setIcon(dealCard.art, Store.dealIconOf(todayDeal, dealSeries))
	dealCard.odds:SetAttribute("Series", dealSeries and dealSeries.id)
	local dealLines = Store.dealLines(todayDeal, dealSeries and dealSeries.name)

	for k, row in dealCard.rows do
		row.frame.Visible = dealLines[k] ~= nil
		row.label.Text = not dealLines[k] and "" or `+ {dealLines[k]}`
	end

	local v25

	if todayDeal.lootCrates then
		v25 = dealCard.rows[todayDeal.money and 2 or 1]
	end

	dealCard.odds.Visible = v25 ~= nil

	if v25 then
		dealCard.odds.Parent = v25.frame
	end

	local dealWorth = Store.dealWorth(todayDeal, Purchases.price)
	local price = Purchases.price(Store.dealProduct)
	dealCard.worth.Text = withCommas(dealWorth)
	dealCard.save.Text = `SAVE {math.floor((1 - price / math.max(dealWorth, 1)) * 100 + 0.5)}%`
	dealCard.worthRow.Visible = price < dealWorth
	local dealBought = self:dealBought(day)
	dealCard.buy.root.Visible = not dealBought
	dealCard.buy.setText(StoreCards.priceText(Store.dealProduct))
	dealCard.bought.Visible = dealBought
	self:refreshDealClock()
end

function StoreWindow:refreshDealClock()
	local dealCard = self.dealCard

	if not dealCard then
		return
	end

	local v25 = serverNow() -- inferred equivalent call

	if Store.dealDay(v25) ~= dealCard.day then
		self:refreshDeal()
		return
	end

	local clock = dealCard.clock
	local text

	if self.compact then
		text = `New in {durationText(86400 - v25 % 86400)}` -- inferred equivalent call
	else
		text = `New deal in {durationText(86400 - v25 % 86400)}` -- inferred equivalent call
	end

	clock.Text = text
end

function StoreWindow:createSeasonPage(parent)
	local card = StoreCards.card({
		Name = "SeasonPremium",
		Position = UDim2.fromOffset(margin, v3),
		Size = Vector2.new(width, v5),
		Theme = Season.current(serverNow()).cards or "purple",
		TagSize = tagSize(), -- inferred equivalent call
		Parent = parent,
		OnPress = function()
			self:seasonPremiumPressed()
		end
	})

	table.insert(self.cardList, card)
	local inner = card.inner
	local innerSize = card.innerSize
	local compact = self.compact
	StoreCards.art(card, {
		Center = Vector2.new(compact and 100 or 118, innerSize.Y / 2),
		Size = compact and 160 or 176,
		Icon = "seasonPass"
	})

	local current = Season.current(serverNow())
	local _, tagLabel = StoreCards.tag(card, string.upper(`{current.name}: {current.title}`), "left")
	local perkX = compact and 196 or 232
	local v25 = not compact and 380 or innerSize.X - v11.RIGHT_W - perkX - 10
	local perkStep = compact and 36 or v12 and 34 or 28
	local v26 = compact and 30 or 14
	StoreCards.text({
		Position = UDim2.fromOffset(perkX, v26),
		Size = UDim2.fromOffset(v25, 46),
		Text = "Season Pass Premium",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = inner
	}, 38, 3.5)

	local function perkRow(p: number, flag: boolean)
		local parent2 = Create("Frame", {
			Position = UDim2.fromOffset(perkX, v26 + 50 + (p - 1) * perkStep),
			Size = UDim2.fromOffset(v25, perkStep - 2),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = inner
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		local text = StoreCards.text
		local v27 = {
			Size = UDim2.fromScale(flag and 1 or 0, 1),
			AutomaticSize = 0,
			Fit = 0,
			FontFace = 0,
			Text = "",
			TextXAlignment = 0,
			LayoutOrder = 1,
			ZIndex = 4,
			Parent = 0
		}
		local automaticSize

		if flag then
			automaticSize = Enum.AutomaticSize.None
		else
			automaticSize = Enum.AutomaticSize.X
		end

		v27.AutomaticSize = automaticSize
		v27.Fit = flag and 10 or nil
		v27.FontFace = font.bold

		v27.TextXAlignment = Enum.TextXAlignment.Left

		v27.Parent = parent2
		local v28

		if v12 and not compact then
			v28 = v13.PERK
		else
			v28 = not compact2 and 21 or v11.TEXT
		end

		return parent2, (text(v27, v28, 2))
	end

	local v27, v28 = perkRow(1, false)
	local v29, v30 = perkRow(2, false)
	local v31, v32 = perkRow(3, true)
	local perkRows = { v27, v29, v31 }

	local oddsChip = self:createOddsChip(perkRows[1])
	local eggRow, eggPerk = perkRow(1, false)
	eggRow.Visible = false
	local oddsChip2 = self:createOddsChip(eggRow, "Odds ›", function()
		if self.lobbyView.menus.Eggs then
			self.lobbyView:openMenu("Eggs", "Star")
		end
	end)

	local v45 = perkX + v25 + (innerSize.X - perkX - v25) / 2
	local price, price2 = StoreCards.price(inner, UDim2.fromOffset(v45, compact and 86 or 92), 50)
	local text = StoreCards.text({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v45, 86),
		Size = UDim2.fromOffset(not compact and 320 or v11.RIGHT_W - 10, compact and 80 or 46),
		Text = compact and "UNLOCKED" or "PREMIUM UNLOCKED",
		TextColor3 = Color3.fromRGB(140, 255, 120),
		Visible = false,
		ZIndex = 5,
		Parent = inner
	}, 30, 3)

	local text2 = StoreCards.text({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v45, compact and 156 or 150),
		Size = UDim2.fromOffset(not compact and 320 or v11.RIGHT_W - 10, compact and 36 or 26),
		FontFace = font.bold,
		Text = "",
		ZIndex = 4,
		Parent = inner
	}, textSize(18), 2) -- inferred equivalent call
	self.seasonCard = {
		perks = { v28, v30, v32 },
		perkRows = perkRows,
		eggRow = eggRow,
		eggPerk = eggPerk,
		eggOdds = oddsChip2,
		perkTop = v26 + 50,
		perkStep = perkStep,
		perkX = perkX,
		odds = oddsChip,
		priceRow = price,
		price = price2,
		unlocked = text,
		hint = text2,
		card = card,
		tagLabel = tagLabel,
		tierCards = {}
	}

	for k, v47 in { "SeasonTier1", "SeasonTier10" } do
		self:createItemCard(parent, v47, Vector2.new(margin + (k - 1) * (v4 + 16), v3 + v5 + 16))
	end
end

function StoreWindow:seasonState()
	local current, v25 = Season.current(serverNow())
	local season = self.profile.season

	if season and season.id ~= current.id then
		season = nil
	end

	return current, v25, season
end

function StoreWindow:canBuySeason(p): boolean
	local _, v25, v26 = self:seasonState()

	if v25 ~= "active" then
		return false
	end

	if p.season == "premium" then
		return not (v26 and v26.premium)
	end

	if p.season == "tiers" and Purchases.randomItemsRestricted() then
		return false
	end

	return (not v26 and 1 or Season.tierOf(v26.xp)) + (p.seasonTiers or 0) <= Season.maxTier
end

function StoreWindow:seasonPremiumPressed()
	local _, _, v25 = self:seasonState()

	if v25 and v25.premium then
		self.lobbyView:openMenu("Events", "Season")
	elseif self:canBuySeason(Store.products.SeasonPremium) then
		Purchases.prompt("SeasonPremium", self.seasonUnlock and "SeasonLine" or "StoreSeason")
	end
end

function StoreWindow:refreshSeason()
	local seasonCard = self.seasonCard

	if not seasonCard then
		return
	end

	local seasonState, v25, v26 = self:seasonState()
	local visible

	if v26 == nil then
		visible = false
	else
		visible = v26.premium == true
	end

	local _, v27 = Season.premiumHighlights(seasonState)
	local v28 = v26 == nil or v26.swapCrates == true

	local premiumPerks, v29, v30 = StoreCards.premiumPerks(seasonState, v28)
	local v31 = Crates.series[v30]
	local v32 = v27 and Costumes.itemOf(v27)
	local perks = seasonState.perks

	local cards = seasonState.cards or "purple"
	seasonCard.card.setTheme(cards)

	for _, tierCard in seasonCard.tierCards do
		tierCard.setTheme(cards)
	end

	seasonCard.tagLabel.Text = string.upper(`{seasonState.name}: {seasonState.title}`)
	local visible2

	if premiumPerks == nil then
		visible2 = false
	else
		visible2 = not self.compact
	end

	seasonCard.eggRow.Visible = visible2
	seasonCard.eggPerk.Text = not premiumPerks and "" or `+ {premiumPerks}`
	seasonCard.eggOdds.Visible = visible2 and not visible
	local count = 0
	local function place(p) -- 2 equivalent calls inferred from this helper
		p.Position = UDim2.fromOffset(seasonCard.perkX, seasonCard.perkTop + count * seasonCard.perkStep)
		count += 1
	end

	if visible2 then
		place(seasonCard.eggRow) -- inferred equivalent call
	end

	for _, perkRow in seasonCard.perkRows do
		place(perkRow) -- inferred equivalent call
	end

	local perk = seasonCard.perks[1]
	local text

	if premiumPerks and self.compact then
		text = `+ {premiumPerks}, {v29}`
	else
		text = `+ {v29}`
	end

	perk.Text = text

	seasonCard.odds:SetAttribute("Series", v31.id)
	local perk2 = seasonCard.perks[2]
	local text2

	if perks and perks.signature then
		text2 = `+ {perks.signature}`
	elseif v32 then
		text2 = `+ {v32.name} costume set`
	else
		text2 = `+ {Season.maxTier} tiers of bonus rewards`
	end

	perk2.Text = text2
	local seasonUnlock

	if not (visible or v25 ~= "active" or not v26) then
		seasonUnlock = StoreCards.unlockNowText(seasonState, Season.tierOf(v26.xp), v28)
	end

	self.seasonUnlock = seasonUnlock
	local perk3 = seasonCard.perks[3]
	local text3

	if seasonUnlock then
		text3 = seasonUnlock
	elseif perks and perks.more then
		text3 = `+ {perks.more}`
	else
		text3 = self.compact and "+ Money, tickets, boosts" or "+ Money, Revive Tickets & Boosts"
	end

	perk3.Text = text3

	local perk4 = seasonCard.perks[3]
	local textColor = if seasonUnlock then color5 else color2
	perk4.TextColor3 = textColor

	if seasonUnlock and not self.unlockOffered then
		self.unlockOffered = true
		Purchases.log("Offer", "SeasonLine")
	end

	seasonCard.odds.Visible = not (v28 or visible)
	seasonCard.priceRow.Visible = not visible and v25 == "active"
	seasonCard.price.Text = StoreCards.priceText("SeasonPremium")
	seasonCard.unlocked.Visible = visible
	local compact = self.compact
	local hint = seasonCard.hint
	local text4

	if visible then
		text4 = compact and "See rewards" or "Tap to see your rewards"
	elseif v25 == "active" then
		text4 = `Ends in {durationText(seasonState.endsAt - Season.clock(serverNow()))}` -- inferred equivalent call
	else
		text4 = v25 == "upcoming" and (compact and "Starts soon" or "Season starts soon!")
			or compact and "Season over"
			or "This season has ended."
	end

	hint.Text = text4
end

function StoreWindow:createItemsPage(p, items)
	for k, item in items do
		local v25 = (k - 1) % 2
		local v26 = math.floor((k - 1) / 2)
		self:createItemCard(p, item, Vector2.new(margin + v25 * (v4 + 16), v3 + v26 * (v6 + 16)))
	end
end

function StoreWindow:createEggsPage(p)
	local starEggKeys = Pets.starEggKeys(serverNow())

	if #starEggKeys == 0 then
		return
	end

	self.eggPanels = {}

	for _, starEggKey in starEggKeys do
		local v25 = EggPanel.new(p, starEggKey, {
			Width = width,
			Position = UDim2.fromOffset(margin, v3),
			Mode = "store",
			TipParent = self.shop.window.root,
			OnOpenInEggs = function()
				self.lobbyView:openMenu("Eggs", starEggKey)
			end,
			OnBuyStar = function(p2: string)
				if self:canBuyEggs() then
					Purchases.prompt(p2, "StoreEggs", starEggKey)
				end
			end
		})

		v25:refresh(self.profile)
		table.insert(self.eggPanels, v25)
	end

	self.eggPanel = self.eggPanels[1]
	local frames = {}

	for _, eggPanel in self.eggPanels do
		table.insert(frames, eggPanel.frame)
	end

	self.eggPager = Pager.new(p, {
		position = Vector2.new(margin, v3),
		size = Vector2.new(width, EggPanel.HEIGHT),
		count = #self.eggPanels,
		hoverTargets = frames,
		onShow = function(p2: number)
			for k, eggPanel in self.eggPanels do
				eggPanel.frame.Visible = k == p2

				if k ~= p2 then
					eggPanel:hideTip()
				end
			end

			self.eggPanel = self.eggPanels[p2]
		end
	})
end

function StoreWindow.createStarSoonCard(p, parent, vector2_5: Vector2)
	local v25 = StoreCards.card({
		Name = "StarEggSoon",
		Position = UDim2.fromOffset(vector2_5.X, vector2_5.Y),
		Size = Vector2.new(v4, v6),
		Theme = "slate",
		TagSize = tagSize(), -- inferred equivalent call
		Parent = parent,
		OnPress = function() end
	})

	table.insert(p.cardList, v25)
	local inner = v25.inner
	local innerSize = v25.innerSize
	local art = StoreCards.art(v25, {
		Center = Vector2.new(p.compact and 70 or 78, innerSize.Y / 2),
		Size = p.compact and 110 or 120,
		Icon = "egg_Star"
	})

	PetArt.paintEgg(art, "Star:2", false)
	local v26 = p.compact and 132 or 152
	local v27 = innerSize.X - v26 - 10
	StoreCards.text({
		Position = UDim2.fromOffset(v26, p.compact and 20 or 12),
		Size = UDim2.fromOffset(v27, 40),
		Text = "COMING SOON",
		TextColor3 = Color3.fromRGB(255, 214, 92),
		ZIndex = 4,
		Parent = inner
	}, not p.compact and 31 or v11.TEXT, 3)

	StoreCards.text({
		Position = UDim2.fromOffset(v26, p.compact and 58 or 54),
		Size = UDim2.fromOffset(v27, innerSize.Y - (p.compact and 66 or 62)),
		FontFace = font.bold,
		Text = "Star Egg: more pets in a future update!",
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 4,
		Parent = inner
	}, textSize(21), 2) -- inferred equivalent call
end

function StoreWindow:createItemCard(parent, name: string, vector2_5: Vector2)
	local def = Store.get(name)
	local function buy()
		if def.season and not self:canBuySeason(def) or def.petEggs and not self:canBuyEggs() then
			return
		end

		Purchases.prompt(
			name,
			def.season and "StoreSeason" or def.money and "StoreMoney" or def.petEggs and "StoreEggs" or "StoreBoosts"
		)
	end
	local compact = self.compact
	local card = StoreCards.card
	local v25 = {
		Name = name,
		Position = UDim2.fromOffset(vector2_5.X, vector2_5.Y),
		Size = Vector2.new(v4, v6),
		Theme = 0,
		TagSize = 0,
		Parent = 0,
		OnPress = 0
	}
	local theme

	if def.season then
		theme = Season.current(serverNow()).cards or v22[name]
	else
		theme = v22[name]
	end

	v25.Theme = theme
	v25.TagSize = tagSize() -- inferred equivalent call
	v25.Parent = parent
	v25.OnPress = buy
	local card2 = card(v25)

	table.insert(self.cardList, card2)

	if def.season and self.seasonCard then
		table.insert(self.seasonCard.tierCards, card2)
	end

	local inner = card2.inner
	local innerSize = card2.innerSize
	local art = StoreCards.art(card2, {
		Center = Vector2.new(compact and 70 or 78, innerSize.Y / 2),
		Size = compact and 110 or 120,
		Icon = def.icon
	})

	if def.petEggs then
		PetArt.paintEgg(art, Pets.starEggKey(serverNow()) or "Star:2", false)
	end

	local tag

	if def.tag then
		tag = StoreCards.tag(card2, def.tag, "left")
	end

	local firstTag

	if def.firstDouble then
		firstTag = StoreCards.tag(card2, "FIRST BUY 2X", "right", color6, color2)
	end

	local odds

	if def.petEggs then
		odds = self:createOddsChip(card2.inner, "Odds ›", function()
			self.lobbyView:openMenu("Eggs", "Star")
		end)
		odds.AnchorPoint = Vector2.new(0, 1)
		odds.Position = UDim2.fromOffset(10, card2.innerSize.Y - 8)
		odds.Visible = true
	end

	local v26 = compact and 132 or 152
	local v27 = innerSize.X - v26 - 10
	local text = StoreCards.text
	local v28 = {
		Position = UDim2.fromOffset(v26, compact and 20 or v12 and 22 or 12),
		Size = UDim2.fromOffset(v27, 40),
		Text = "",
		ZIndex = 4,
		Parent = inner
	}
	local v29

	if compact then
		v29 = v11.TEXT
	else
		v29 = not v12 and 31 or v13.TITLE
	end

	local title = text(v28, v29, 3)

	local text2 = StoreCards.text
	local v30 = {
		Position = UDim2.fromOffset(v26, compact and 58 or v12 and 64 or 52),
		Size = UDim2.fromOffset(v27, compact and 34 or not v12 and 24 or v13.LINE + 6),
		FontFace = font.bold,
		RichText = true,
		Text = "",
		ZIndex = 4,
		Parent = inner
	}
	local v31

	if v12 then
		v31 = v13.LINE
	else
		v31 = not compact2 and 19 or v11.TEXT
	end

	local line = text2(v30, v31, 2)

	local buyButton = StoreCards.buyButton({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v26 + v27 / 2, innerSize.Y - 6),
		Size = UDim2.fromOffset(not compact and 250 or math.min(260, v27), 56),
		TextSize = 30,
		IconSize = 32,
		ZIndex = 4,
		Parent = inner
	}, buy)

	buyButton.face.Selectable = false
	self.cards[name] = {
		kind = "item",
		key = name,
		def = def,
		card = card2,
		title = title,
		line = line,
		buy = buyButton,
		tag = tag,
		firstTag = firstTag,
		odds = odds
	}
end

function StoreWindow:canBuyEggs(): boolean
	local store = self.profile.store or {}
	return Pets.starEggKey(serverNow()) ~= nil and store.petEggsBlocked ~= true
end

function StoreWindow:createGiftChip()
	if not Costumes2.itemOf("hat_bunnyears") then
		return
	end

	local header = self.shop.window.header
	local v25 = Create("TextButton", {
		Name = "FirstPurchaseGift",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -292, 0, 28),
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(32, 24, 52),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 4,
		Parent = header
	}, {
		Create("UIStroke", {
			Color = color3,
			Thickness = 2.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 12) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	local create = Create("ImageLabel", {
		Size = UDim2.fromOffset(34, 34),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 5,
		Parent = v25
	})

	if not (PixelUi.sprite("icon_item_hat_bunnyears") and PixelUi.art(create, "icon_item_hat_bunnyears")) then
		Kit.setIcon(create, Kit.hasIcon("wardrobe") and "wardrobe" or "events")
	end

	StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		Text = "First purchase gift",
		TextColor3 = Color3.fromRGB(255, 214, 96),
		LayoutOrder = 2,
		ZIndex = 5,
		Parent = v25
	}, v12 and 22 or 18, 2)

	local text = StoreCards.text({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 1, 6),
		Size = UDim2.fromOffset(0, 34),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		Text = "Your first Robux purchase comes with Bunny Ears",
		BackgroundColor3 = Color3.fromRGB(20, 16, 32),
		BackgroundTransparency = 0.05,
		Visible = false,
		ZIndex = 30,
		Parent = v25
	}, v12 and 22 or 18, 2)

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		Parent = text
	})
	local v26 = 0
	local function show(visible: boolean) -- 6 equivalent calls inferred from this helper
		text.Visible = visible
		v26 = not visible and 0 or os.clock() + 3
	end
	v25.MouseEnter:Connect(function()
		show(true) -- inferred equivalent call
	end)
	v25.MouseLeave:Connect(function()
		show(false) -- inferred equivalent call
	end)
	v25.SelectionGained:Connect(function()
		show(true) -- inferred equivalent call
	end)
	v25.SelectionLost:Connect(function()
		show(false) -- inferred equivalent call
	end)
	v25.Activated:Connect(function()
		show(not text.Visible) -- inferred equivalent call
	end)
	self.giftChip = v25
	self.giftTip = text
	self:createGiftSide()
	function self.giftTipHide()
		if text.Visible and v26 > 0 then
			local now = os.clock()

			if v26 <= now then
				show(false) -- inferred equivalent call
			end
		end
	end
end

local vector2_5 = Vector2.new(156, 330)

function StoreWindow:createGiftSide()
	if self.compact or v12 then
		return
	end

	local root = self.shop.window.root
	local v25 = Create("TextButton", {
		Name = "FirstPurchaseSide",
		Position = UDim2.new(1, 8, 0, 72),
		Size = UDim2.fromOffset(vector2_5.X, vector2_5.Y),
		BackgroundColor3 = Color3.fromRGB(58, 34, 102),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		Visible = false,
		ZIndex = 2,
		Parent = root
	}, {
		Create("UIStroke", {
			Color = color3,
			Thickness = 4,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 140, 170))
		})
	})

	StoreCards.text({
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 72),
		FontFace = font.display,
		Text = "FIRST PURCHASE GIFT!",
		TextWrapped = true,
		TextColor3 = Color3.fromRGB(255, 214, 96),
		ZIndex = 3,
		Parent = v25
	}, 22, 3)

	local parent = Create("Frame", {
		Position = UDim2.fromOffset(0, 80),
		Size = UDim2.new(1, 0, 0, 158),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = v25
	})

	Kit.stand(parent, UDim.new(0.5, 0), UDim.new(1, -14), 118, Color3.fromRGB(255, 200, 230))
	local create = Create("Frame", {
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = parent
	})

	local function giftLook() -- 1 equivalent call inferred from this helper
		local clone = table.clone(Look.get())
		clone.hat = "hat_bunnyears"
		clone.hatColor = nil
		return clone
	end

	local giftCharacter = CharacterArt.ui(create, giftLook(), 136) -- inferred equivalent call
	StoreCards.text({
		Position = UDim2.fromOffset(8, 240),
		Size = UDim2.new(1, -16, 0, 28),
		FontFace = font.heavy,
		Text = "Bunny Ears",
		ZIndex = 3,
		Parent = v25
	}, 22, 2)

	StoreCards.text({
		Position = UDim2.fromOffset(10, 270),
		Size = UDim2.new(1, -20, 0, 52),
		FontFace = font.bold,
		Text = "Comes with your first Robux purchase",
		TextWrapped = true,
		TextColor3 = Color3.fromRGB(235, 225, 250),
		ZIndex = 3,
		Parent = v25
	}, 16, 2)

	local create2 = Create("UIScale", { Parent = parent })
	v25.Activated:Connect(function()
		Sounds.play("UIClick")
		Kit.popIn(create2)
	end)
	self.giftSide = v25
	self.giftCharacter = giftCharacter
	self.giftLook = giftLook

	local root2 = self.shop.root
	local function measure()
		local scale = self.shop.window.scale.Scale
		self.giftSideFits = root.AbsolutePosition.X + root.AbsoluteSize.X + (8 + vector2_5.X) * scale <= root2.AbsoluteSize.X - 6
		self:refreshGiftSide()
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
	root:GetPropertyChangedSignal("AbsolutePosition"):Connect(measure)
	root2:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure)
	self.measureGiftSide = measure
end

function StoreWindow:refreshGiftSide()
	local v25 = (self.profile == nil or self.profile.costumes == nil or self.profile.costumes.hat_bunnyears ~= true)
		and Costumes2.itemOf("hat_bunnyears") ~= nil
	local visible

	if v25 then
		if self.giftSide == nil then
			visible = false
		else
			visible = self.giftSideFits == true
		end
	else
		visible = v25
	end

	if self.giftSide and self.giftSide.Visible ~= visible then
		self.giftSide.Visible = visible

		if visible and self.giftCharacter then
			self.giftCharacter:setLook(self.giftLook())
		end
	end

	if self.giftChip then
		self.giftChip.Visible = v25 and not visible
	end
end

function StoreWindow:dealShift()
	local total = 0

	if self.dealSection and self.dealSection.Visible then
		total += self.dealHeight + 22
	end

	return total
end

function StoreWindow:createStarterDealCard(parent, vector2_6: Vector2)
	local starterPack = Store.get("StarterPack")
	local compact = self.compact
	local card = StoreCards.card
	local starterDealCard = {
		Name = "StarterDealCard",
		Position = UDim2.fromOffset(vector2_6.X, vector2_6.Y),
		Size = 0,
		Theme = "orange",
		TagSize = 0,
		Parent = 0,
		OnPress = 0
	}
	local v25 = width
	local v26 = if compact then v11.STARTER_HEIGHT else v5
	starterDealCard.Size = Vector2.new(v25, v26)
	starterDealCard.TagSize = tagSize() -- inferred equivalent call
	starterDealCard.Parent = parent
	function starterDealCard.OnPress()
		if StarterDeal.active() then
			Purchases.prompt("StarterDeal", "StoreStarterDeal")
		end
	end

	local card2 = card(starterDealCard)

	table.insert(self.cardList, card2)
	card2.root.SelectionOrder = -2
	local inner = card2.inner
	local innerSize = card2.innerSize
	StoreCards.art(card2, {
		Center = Vector2.new(compact and 104 or 118, innerSize.Y / 2),
		Size = compact and 170 or 182,
		Medal = passMedal("StarterPack"), -- inferred equivalent call
		Icon = starterPack.icon
	})

	StoreCards.tag(card2, "STARTER DEAL", "left")
	local v27 = compact and 206 or 232
	local v28 = not compact and 380 or innerSize.X - v11.RIGHT_W - v27 - 10
	local v29 = compact and 34 or v12 and 32 or 28
	local v30 = compact and 30 or 14
	StoreCards.text({
		Position = UDim2.fromOffset(v27, v30),
		Size = UDim2.fromOffset(v28, 46),
		Text = starterPack.name,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = inner
	}, 40, 3.5)

	for k, perk in starterPack.perks do
		local text = StoreCards.text
		local v31 = {
			Position = UDim2.fromOffset(v27, v30 + 50 + (k - 1) * v29),
			Size = UDim2.fromOffset(v28, v29 - 2),
			FontFace = font.bold,
			Text = `+ {perk}`,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
			Parent = inner
		}
		local v32

		if v12 then
			v32 = v13.STARTER_PERK
		else
			v32 = not compact2 and 21 or v11.TEXT
		end

		text(v31, v32, 2)
	end

	local text = StoreCards.text
	local v31 = {
		Position = UDim2.fromOffset(v27, v30 + 52 + #starterPack.perks * v29),
		Size = UDim2.fromOffset(v28, v29 - 4),
		FontFace = font.bold,
		Text = starterPack.note or "",
		TextColor3 = Color3.fromRGB(255, 232, 200),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = inner
	}
	local v32

	if v12 then
		v32 = v13.PERK
	else
		v32 = not compact2 and 17 or v11.TEXT
	end

	local note = text(v31, v32, 2)

	local v39 = v27 + v28 + (innerSize.X - v27 - v28) / 2

	local text2 = StoreCards.text({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v39, compact and 34 or 26),
		Size = UDim2.fromOffset(0, (compact or v12) and 38 or 32),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = "",
		BackgroundColor3 = color6,
		BackgroundTransparency = 0,
		ZIndex = 6,
		Parent = inner
	}, (compact or v12) and 28 or 22, 2)

	text2.BackgroundColor3 = color6
	text2.BackgroundTransparency = 0
	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = text2
	})
	Create("UIStroke", {
		Color = color3,
		Thickness = 2.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = text2
	})

	local worthRow, worth, save = self:createWorthRow(
		inner,
		UDim2.fromOffset(v39, not compact and 78 or innerSize.Y / 2 - 6)
	)
	local udim = UDim2.fromOffset(v39, not compact and 144 or innerSize.Y / 2 + 52)
	local price, price2 = StoreCards.price(inner, udim, 50)
	self.starterDealCard = {
		card = card2,
		note = note,
		noteText = starterPack.note or "",
		timer = text2,
		worthRow = worthRow,
		worth = worth,
		save = save,
		priceRow = price,
		price = price2
	}
end

function StoreWindow:refreshStarterDeal()
	local starterDealCard = self.starterDealCard
	local v25

	if self.profile.costumes == nil then
		v25 = false
	else
		v25 = self.profile.costumes.hat_bunnyears == true
	end

	self:refreshGiftSide()

	if not (starterDealCard and self.dealSection) then
		return
	end

	local visible = StarterDeal.active() and not self:owns("StarterPack")
	self.dealSection.Visible = visible

	if not visible then
		return
	end

	local formatted = `Ends in {StarterDeal.text()}`

	if starterDealCard.timer.Text ~= formatted then
		starterDealCard.timer.Text = formatted
	end

	starterDealCard.note.Text = not v25 and "+ Bunny Ears (first purchase gift)" or starterDealCard.noteText
	local note = starterDealCard.note
	local textColor

	if v25 then
		textColor = Color3.fromRGB(255, 232, 200)
	else
		textColor = Color3.fromRGB(255, 236, 120)
	end

	note.TextColor3 = textColor
	local price = Purchases.price("StarterPack")
	local price2 = Purchases.price("StarterDeal")
	starterDealCard.price.Text = StoreCards.priceText("StarterDeal")
	starterDealCard.worthRow.Visible = price2 < price
	starterDealCard.worth.Text = withCommas(price)
	starterDealCard.save.Text = `SAVE {math.floor((1 - price2 / math.max(price, 1)) * 100 + 0.5)}%`
end

function StoreWindow:owns(p: string): boolean
	if
		p == "StarterPack"
		and (StarterDeal.bought() or Store.hasStarter and Store.hasStarter(self.profile.passes, self.profile.store))
	then
		return true
	end

	local passes = self.profile.passes
	return passes ~= nil and passes[p] == true
end

function StoreWindow:refreshCard(data)
	local key = data.key
	local def = data.def
	local store = self.profile.store or {}

	if data.kind == "pass" then
		local owns = self:owns(key)
		data.priceRow.Visible = not owns
		data.owned.Visible = owns
		data.price.Text = StoreCards.priceText(key)

		if data.worth then
			local v25 = Store.worth(def, Purchases.price) or 0
			local price = Purchases.price(key)
			local worthRow = data.worthRow
			worthRow.Visible = price < v25 and not owns
			data.worth.Text = withCommas(v25)
			data.save.Text = `SAVE {math.floor((1 - price / math.max(v25, 1)) * 100 + 0.5)}%`
		end
	else
		data.buy.setText(StoreCards.priceText(key))

		if def.money then
			local visible

			if def.firstDouble == true then
				visible = not (store.firstBuys and store.firstBuys[key])
			else
				visible = false
			end

			local v25

			if visible then
				v25 = def.money * 2
			else
				v25 = def.money
			end

			data.title.Text = `+{withCommas(v25)} Money`

			if data.firstTag then
				data.firstTag.Visible = visible
			end

			local packBonus = Store.packBonus(def)
			local compact = self.compact or v12
			local line = data.line
			local text

			if visible and compact then
				text = "<font color=\"#FFE14D\">2x first buy!</font>"
			elseif visible then
				text = `<font color="#FFE14D">2x first buy!</font> (normally {withCommas(def.money)})`
			elseif packBonus then
				text = `<font color="#FFE14D">+{packBonus}% BONUS</font>`
			else
				text = compact and "" or def.hint or ""
			end

			line.Text = text
		elseif def.revives then
			local ticketSaving = Store.ticketSaving(def, Purchases.price)

			if self.compact then
				data.title.Text = def.revives == 1 and "1 Revive" or `{def.revives} Revives`
				data.line.Text = not ticketSaving and "Get back up"
					or `<font color="#FFE14D">SAVE {ticketSaving}%</font>`
			else
				data.title.Text = def.revives == 1 and "1 Revive Ticket" or `{def.revives} Revive Tickets`
				local line = data.line
				local text

				if ticketSaving then
					text = `<font color="#FFE14D">SAVE {ticketSaving}%</font>`
				else
					text = Store.ticketPerks[1]
				end

				line.Text = text
			end
		elseif def.crates then
			data.title.Text = def.name
			local line = data.line
			local text

			if self.compact or PixelUi.on() then
				text = `+{withCommas(Store.crateDiamonds)} diamonds`
			else
				text = `+{withCommas(Store.crateDiamonds)} diamonds, anytime in a match`
			end

			line.Text = text
		elseif def.petEggs then
			local egg = Pets.eggOf(Pets.starEggKey(serverNow()) or "")
			local text = not egg and "Star Egg" or egg.name
			local title = data.title

			if def.petEggs ~= 1 then
				text = `{def.petEggs} {text}s`
			end

			title.Text = text
			data.line.Text = store.petEggsBlocked and "Get free Camp Eggs from Play Gifts"
				or egg and "Rare to Legendary pets inside"
				or "Coming with the next season"

			if data.odds then
				local odds = data.odds
				odds.Visible = egg ~= nil and not store.petEggsBlocked
			end

			data.buy.root.Visible = self:canBuyEggs()

			if data.tag then
				data.tag.Visible = data.buy.root.Visible
			end
		elseif def.season == "tiers" then
			local _, v25, v26 = self:seasonState()
			local v27 = not v26 and 1 or Season.tierOf(v26.xp)
			local canBuySeason = self:canBuySeason(def)
			data.title.Text = def.seasonTiers == 1 and "+1 Season Tier" or `+{def.seasonTiers} Season Tiers`
			local compact = self.compact
			local line = data.line
			local text

			if canBuySeason and compact then
				text = `Tier <font color="#FFE14D">{v27}</font> / {Season.maxTier}`
			elseif canBuySeason then
				text = `You're at tier <font color="#FFE14D">{v27}</font> / {Season.maxTier}`
			else
				text = v25 == "active"
					and (Purchases.randomItemsRestricted() and "Tier skips can't be bought on your account." or compact and "Near max tier" or "Not enough tiers left")
					or compact and "Season only"
					or "Only during the season"
			end

			line.Text = text

			data.buy.root.Visible = canBuySeason
		end
	end
end

function StoreWindow:refreshCards()
	for _, card in self.cards do
		self:refreshCard(card)
	end

	self:refreshFeatured()
	self:refreshDeal()
	self:refreshStarterDeal()
	self:refreshSeason()

	if self.ownedChip then
		local store = self.profile.store or {}
		local revives = store.revives or 0
		local crates = store.crates or 0
		self.ownedChip.tickets.Text = `<font color="#FFE14D">{revives}</font> {revives == 1 and "ticket" or "tickets"}`
		self.ownedChip.boosts.Text = `<font color="#FFE14D">{crates}</font> {crates == 1 and "boost" or "boosts"}`
	end

	for _, v25 in self.cratePanels or {} do
		v25:setProfile(self.profile)
	end
end

function StoreWindow:refresh()
	self.shop.setMoney(self.profile.money)

	if not self.built then
		return
	end

	self:refreshCards()
	self:refreshMoneyPick()

	for _, v25 in self.eggPanels or {} do
		v25:refresh(self.profile)
	end
end

function StoreWindow:moneyPackFor(p: number)
	local store = self.profile.store or {}
	local v25 = 1e999
	local v26 = nil

	for _, v27 in v20 do
		local v28 = Store.get(v27)
		local v29

		if v28.firstDouble == true then
			v29 = not (store.firstBuys and store.firstBuys[v27])
		else
			v29 = false
		end

		local v30

		if v29 then
			v30 = v28.money * 2
		else
			v30 = v28.money
		end

		local price = Purchases.price(v27)

		if not (p <= v30 and price < v25) then
			continue
		end

		v26 = v27
		v25 = price
	end

	return v26
end

function StoreWindow:setMoneyGoal(moneyGoal: number?)
	self.moneyGoal = moneyGoal
	self:refreshMoneyPick()
end

function StoreWindow:refreshMoneyPick()
	local v25 = not self.moneyGoal and 0 or self.moneyGoal - (self.profile.money or 0)
	local moneyPickKey

	if v25 > 0 then
		moneyPickKey = self:moneyPackFor(v25)
	end

	if moneyPickKey == self.moneyPickKey then
		return
	end

	if self.moneyPickRing then
		self.moneyPickRing:Destroy()
		self.moneyPickRing = nil
	end

	self.moneyPickKey = moneyPickKey
	local v26

	if moneyPickKey then
		v26 = self.cards[moneyPickKey]
	end

	if not v26 then
		return
	end

	local create = Create("UIStroke", {
		Color = color.selected,
		Thickness = 4,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	})

	self.moneyPickRing = Create("Frame", {
		Name = "MoneyPick",
		Position = UDim2.fromOffset(-6, -6),
		Size = UDim2.new(1, 12, 1, 12),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = v26.card.root
	}, { create })
	TweenService:Create(create, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Transparency = 0.5
	}):Play()
end

function StoreWindow:highlightTab(p: string)
	if self.lit == p then
		return
	end

	self.lit = p
	self.tab = p

	for k, tab in self.tabs do
		tab.setActive(k == p)
	end
end

function StoreWindow:visibleSection()
	local v25 = self.scroll.CanvasPosition.Y / math.max(self.shop.window.scale.Scale, 0.01) - self:dealShift()

	if self.maxScroll > 0 and v25 + self:dealShift() >= self.maxScroll + self:dealShift() - 4 then
		return self.sections[#self.sections].id
	end

	local id = self.sections[1].id

	for _, section in self.sections do
		if section.offset <= v25 + 120 then
			id = section.id
		end
	end

	return id
end

function StoreWindow:selectTab(scrollingTo: string, flag: boolean?, p: string?)
	if scrollingTo == "Crates" then
		self:showCrateSeries(p)
	end

	local v25 = nil

	if scrollingTo == "StarterDeal" then
		scrollingTo = self.sections[1].id
		v25 = 4
	else
		for _, section in self.sections do
			if section.id == scrollingTo then
				v25 = section.offset + self:dealShift()
			end
		end
	end

	if not v25 then
		return
	end

	local scroll = self.scroll
	local v26 = math.clamp(v25 - 4, 0, self.maxScroll + self:dealShift())
	local scale = self.shop.window.scale
	self:highlightTab(scrollingTo)

	if self.scrollTween then
		self.scrollTween:Cancel()
		self.scrollTween = nil
	end

	if flag or not self.shop.isOpen() then
		self.scrollingTo = scrollingTo
		self.jump = {
			y = v26,
			untilTime = self.time + 0.35
		}
		scroll.CanvasPosition = Vector2.new(0, v26 * scale.Scale)
	else
		self.jump = nil
		self.scrollingTo = scrollingTo

		local tween = TweenService:Create(
			scroll,
			TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{
				CanvasPosition = Vector2.new(0, v26 * scale.Scale)
			}
		)

		self.scrollTween = tween
		tween.Completed:Connect(function()
			if self.scrollTween == tween then
				self.scrollTween = nil
				self.scrollingTo = nil
			end
		end)
		tween:Play()
	end
end

function StoreWindow:refreshSeasonal()
	local v25 = self:refreshCrateSeries()
	local featured = self.featured

	if featured then
		for _, spec2 in self:featuredSpecs() do
			local slide = featured.slides[spec2.id]

			if not slide then
				continue
			end

			local spec = slide.spec

			if
				spec.title ~= spec2.title
				or spec.line ~= spec2.line
				or spec.kicker ~= spec2.kicker
				or spec.pixelBanner ~= spec2.pixelBanner
			then
				slide.title.Text = spec2.title
				local line = slide.line
				local text

				if compact2 then
					text = spec2.short or spec2.line
				else
					text = spec2.line
				end

				line.Text = text
				slide.kicker.Text = spec2.kicker

				if
					spec.pixelBanner ~= spec2.pixelBanner
					and not PixelUi.art(slide.art, spec2.pixelBanner or `banner_{spec2.id}`, Enum.ScaleType.Crop)
					and spec2.pixelBannerFallback
				then
					PixelUi.art(slide.art, spec2.pixelBannerFallback, Enum.ScaleType.Crop)
				end

				v25 = true
			end

			slide.spec = spec2
		end
	end

	if v25 and self.profile then
		self:refreshSeason()
		self:refreshDeal()
	end
end

function StoreWindow:update(p: number)
	self.time += p

	if self.starterDealCard and self.shop.isOpen() then
		self:refreshStarterDeal()
	end

	if self.giftTipHide then
		self.giftTipHide()
	end

	if self.giftSide and self.giftSide.Visible then
		self.giftCharacter:setPose(CharacterArt.class().idlePose(self.time))
	end

	local time = self.time
	local jump = self.jump

	if jump then
		self.scroll.CanvasPosition = Vector2.new(0, jump.y * self.shop.window.scale.Scale)

		if jump.untilTime <= time then
			self.jump = nil
			self.scrollingTo = nil
		end
	end

	if self.eggPanel and self.shop.isOpen() then
		self.eggPanel:update(time)
	end

	if self.cratePanel and self.shop.isOpen() then
		self.cratePanel:update(p)
	end

	if self.shop.isOpen() then
		self.seasonalTime = (self.seasonalTime or 0) + p

		if self.seasonalTime >= 30 then
			self.seasonalTime = 0
			self:refreshSeasonal()
		end

		StoreCards.update(self.cardList, time)
		self:updateRaidRing(p)
		local featured = self.featured

		if featured and #featured.order > 1 and not featured.hover then
			featured.timer += p

			if featured.timer >= 6 then
				self:showSlide(featured.index + 1, 1)
			end
		end

		self.clockTime = (self.clockTime or 0) + p

		if self.clockTime >= 1 then
			self.clockTime = 0
			self:refreshDealClock()
		end
	end
end

function StoreWindow:createReward(parent, p)
	local compact = Kit.compact()

	if compact then
		vector2 = Vector2.new(560, 440)
		v7 = 120
		v8 = 160
	end

	local overlay = Kit.overlay({
		Name = "StoreReward",
		Visible = false,
		ZIndex = 70,
		Parent = parent
	})
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 0,
		Edge = 3,
		Parent = overlay
	})

	local scale = Create("UIScale", { Parent = panel })
	Kit.fit(scale, parent, vector2, 20, 1.2, p)
	local ring

	if PixelUi.on() then
		ring = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			Parent = panel
		})
	end

	local glow = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v7),
		Size = UDim2.fromOffset(v8 * 1.6, v8 * 1.6),
		BackgroundTransparency = 1,
		Image = PixelUi.on() and "" or Fx.GLOW,
		ImageTransparency = 0.35,
		Parent = panel
	})

	local icon = Kit.icon("star", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v7),
		Size = UDim2.fromOffset(v8, v8),
		ZIndex = 3,
		Parent = panel
	})

	local iconScale = Create("UIScale", { Parent = icon })
	local sparks = {}

	for _ = 1, 10 do
		table.insert(
			sparks,
			Kit.icon("star", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(0, 0),
				ZIndex = 4,
				Parent = panel
			})
		)
	end

	local label = Kit.label({
		Position = UDim2.fromOffset(0, v7 + v8 / 2 + (compact and 10 or 14)),
		Size = UDim2.new(1, 0, 0, compact and 48 or 40),
		FontFace = font.display,
		Text = "Thank you!",
		TextSize = compact and 40 or 36,
		Outline = 2.5,
		ZIndex = 3,
		Parent = panel
	})

	local label2 = Kit.label({
		Position = UDim2.fromOffset(20, v7 + v8 / 2 + (compact and 62 or 58)),
		Size = UDim2.new(1, -40, 0, compact and 76 or 56),
		FontFace = font.heavy,
		Text = "",
		TextSize = compact and 30 or 22,
		Fit = compact and 20 or 15,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Outline = 2,
		ZIndex = 3,
		Parent = panel
	})

	local reward = {
		root = overlay,
		scale = scale,
		stroke = panel:FindFirstChildOfClass("UIStroke"),
		ring = ring,
		glow = glow,
		icon = icon,
		iconScale = iconScale,
		sparks = sparks,
		title = label,
		message = label2,
		loops = {
			TweenService:Create(glow, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				ImageTransparency = 0.6
			}),
			TweenService:Create(icon, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				Position = UDim2.new(0.5, 0, 0, v7 - 8)
			})
		}
	}

	local button = Kit.button
	local v25 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, compact and -14 or -20),
		Size = 0,
		Text = "Awesome!",
		Kind = "primary",
		TextSize = 0,
		ZIndex = 3,
		OnClick = 0,
		Parent = 0
	}
	local size

	if compact then
		size = UDim2.fromOffset(280, 64)
	else
		size = UDim2.fromOffset(240, 58)
	end

	v25.Size = size

	v25.TextSize = compact and 30 or 26

	function v25.OnClick()
		self:closeReward()
	end
	v25.Parent = panel
	button(v25)

	Gamepad.register(panel, {
		priority = 20,
		back = function()
			self:closeReward()
		end
	})

	return reward
end

function StoreWindow:celebrate(p: string, value: string?)
	local v25 = p == "StarterDeal" and "StarterPack" or p

	local v26 = Store.get(v25)

	if not v26 then
		return
	end

	local reward = self.reward
	local v27 = v24[v25] or color.accent
	Kit.setIcon(reward.icon, v26.icon)
	reward.glow.ImageColor3 = v27

	if reward.stroke then
		reward.stroke.Color = v27
	end

	if reward.ring then
		reward.ring.ImageColor3 = v27
	end

	reward.title.Text = v26.kind ~= "pass" and "Thank you!" or `{v26.name} unlocked!`

	if v26.kind == "pass" and (value == nil or value == reward.title.Text) then
		local v28 = v23[v25]

		if not v28 then
			if v26.perks then
				v28 = v26.perks[1] or value
			else
				v28 = value
			end
		end

		value = v28
	end

	reward.message.Text = value or ""
	reward.message.TextColor3 = v27:Lerp(color2, 0.35)
	reward.root.Visible = true
	Kit.popIn(reward.scale)
	reward.iconScale.Scale = 0.2
	Kit.tween(reward.iconScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
	reward.icon.Position = UDim2.new(0.5, 0, 0, v7)
	reward.glow.ImageTransparency = 0.35

	for _, loop in reward.loops do
		loop:Play()
	end

	local udim = UDim2.new(0.5, 0, 0, v7)

	for k, spark in reward.sparks do
		local v28 = k / #reward.sparks * 3.141592653589793 * 2 + math.random() * 0.4
		local v29 = v8 * 0.55 + math.random() * 60
		spark.Position = udim
		spark.Size = UDim2.fromOffset(30, 30)
		spark.ImageTransparency = 0
		Kit.tween(spark, 0.8 + math.random() * 0.3, {
			Position = UDim2.new(0.5, math.cos(v28) * v29, 0, v7 + math.sin(v28) * v29),
			Size = UDim2.fromOffset(10, 10),
			ImageTransparency = 1
		}, Enum.EasingStyle.Quart)
	end

	Sounds.play("WaveClear")
	Sounds.play("Purchase")
	Haptics.play("notify", 1)
	self:refresh()
end

function StoreWindow:closeReward()
	self.reward.root.Visible = false

	for _, loop in self.reward.loops do
		loop:Cancel()
	end
end

function StoreWindow:setProfile(profile)
	self.profile = profile

	if self.shop.isOpen() then
		self:refresh()
	end
end

function StoreWindow:open(p: string?, p2: string?, p3: number?)
	self.unlockOffered = nil
	self:build()
	self:refreshSeasonal()
	local moneyGoal

	if p == "Money" and p3 and p3 > 0 then
		moneyGoal = (self.profile.money or 0) + p3
	end

	self.moneyGoal = moneyGoal

	self:refresh()
	self.shop.open()

	if self.giftSide then
		self.giftCharacter:setLook(self.giftLook())
		self.measureGiftSide()
	end

	self:selectTab(p or self.sections[1].id, true, p2)

	if self.starterDealCard then
		self.starterDealCard.card.root.SelectionOrder = p == "StarterDeal" and -2 or 0
	end

	self:markSeen()
	local v25

	if p == "Money" then
		v25 = p3 and p3 > 0 and "GetMoney" or "MoneyPlus"
	else
		v25 = p == "Crates" and "CratesLink" or "Store"
	end

	Purchases.log("Open", v25)
end

function StoreWindow.hasNews(p): boolean
	local localPlayer = Players.LocalPlayer
	local store = p.store or {}
	local v25 = serverNow() -- inferred equivalent call
	local dealDay = Store.dealDay(v25)

	if
		Store.featuredOn
		and Store.dealAvailable(localPlayer)
		and store.dealSeen ~= dealDay
		and store.dealDay ~= dealDay
	then
		return true
	end

	if Season.available(localPlayer) then
		local current, v26 = Season.current(v25)

		if v26 == "active" and store.seasonSeen ~= current.id then
			return true
		end
	end

	return false
end

function StoreWindow:markSeen()
	if not StoreWindow.hasNews(self.profile) then
		return
	end

	local store = self.profile.store

	if store then
		local v25 = serverNow() -- inferred equivalent call
		store.dealSeen = Store.dealDay(v25)
		local current, v26 = Season.current(v25)

		if v26 == "active" and Season.available(Players.LocalPlayer) then
			store.seasonSeen = current.id
		end
	end

	Net.get("Request"):FireServer("ShopSeen")
	self.lobbyView.hud:setProfile(self.profile)
end

function StoreWindow:close()
	self:setMoneyGoal(nil)
	self.shop.close()
	self:closeReward()
end

function StoreWindow.isOpen(p)
	return p.shop.isOpen() or p.reward.root.Visible
end

return StoreWindow