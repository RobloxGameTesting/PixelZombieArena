local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Holiday = require(ReplicatedStorage.Shared.Defs.Holiday)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Net = require(ReplicatedStorage.Shared.Net)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local CratePanel = require(script.Parent.CratePanel)
local HolidayDeco = require(script.Parent.HolidayDeco)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local StoreCards = require(script.Parent.StoreCards)
local TowerBannerRun = require(script.Parent.TowerBannerRun)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font

local color2 = Color3.fromRGB(240, 176, 112)

local v = {
	BANNER_H = 190,
	BANNER_TITLE = 60,
	CLIMB_BTN = Vector2.new(300, 92),
	PAIR_BTN = Vector2.new(150, 76),
	PAD = 20,
	GAP = 16,
	TOP_H = 50,
	TOP_TEXT = 26,
	TOKEN_TEXT = 32,
	TOWER_H = 262,
	TOWER_LEFT = 380,
	TITLE = 32,
	BEST = 62,
	SMALL = 22,
	BODY = 24,
	CLIMB = Vector2.new(210, 62),
	TOP = Vector2.new(130, 62),
	NODE = 50,
	NODE_LABEL = 22,
	SECTION_H = 44,
	SECTION_TEXT = 28,
	CELL = Vector2.new(66, 104),
	CELL_GAP = 6,
	CELL_ICON = 38,
	CELL_TEXT = 22,
	CLAIM = Vector2.new(230, 48),
	NOTE = 22,
	SHOP_H = 214,
	SHOP_ICON = 64,
	SHOP_BUY = Vector2.new(0, 50)
}

local v2 = {
	BANNER_H = 150,
	BANNER_TITLE = 60,
	CLIMB_BTN = Vector2.new(320, 100),
	PAIR_BTN = Vector2.new(200, 106),
	PAD = 10,
	GAP = 14,
	TOP_H = 52,
	TOP_TEXT = 30,
	TOKEN_TEXT = 36,
	TOWER_H = 300,
	TOWER_LEFT = 460,
	TITLE = 36,
	BEST = 72,
	SMALL = 30,
	BODY = 30,
	CLIMB = Vector2.new(250, 76),
	TOP = Vector2.new(190, 76),
	NODE = 62,
	NODE_LABEL = 26,
	SECTION_H = 52,
	SECTION_TEXT = 32,
	CELL = Vector2.new(76, 120),
	CELL_GAP = 6,
	CELL_ICON = 46,
	CELL_TEXT = 26,
	CLAIM = Vector2.new(320, 60),
	NOTE = 26,
	SHOP_H = 230,
	SHOP_ICON = 84,
	SHOP_BUY = Vector2.new(0, 66)
}

local HolidayTab = {}
HolidayTab.__index = HolidayTab

local function iconName(p: string?, value: string?)
	if p and Kit.hasIcon(p) then
		return p
	end

	return value or "star"
end

local function tokenIcon(p) -- 1 equivalent call inferred from this helper
	local icon = Kit.icon(Kit.hasIcon("gingerbread") and "gingerbread" or "star", p)

	if not Kit.hasIcon("gingerbread") then
		icon.ImageColor3 = color2
	end

	return icon
end

local function evenOddsText()
	local holiday = Crates.series.Holiday
	local items = holiday and holiday.items or {}
	local weight = items[1] and items[1].weight

	for _, item in items do
		if item.weight ~= weight then
			return "Odds are on each card"
		end
	end

	if #items == 0 then
		return ""
	end

	local v3 = math.floor(1000 / #items + 0.5) / 10
	local v4

	if v3 == math.floor(v3) then
		v4 = tostring((math.floor(v3)))
	else
		v4 = tostring(v3)
	end

	return `Every prize: {v4}%`
end

local function untilText(p: number) -- 1 equivalent call inferred from this helper
	local v3 = math.max(0, p)
	local v4 = v3 // 86400
	local v5 = v3 % 86400 // 3600
	local v6 = v3 % 3600 // 60

	if v4 >= 1 then
		return `{v4}d {v5}h`
	end

	if v5 >= 1 then
		return `{v5}h {v6}m`
	end

	return `{math.max(1, v6)}m`
end

function HolidayTab.dayText(data)
	if not data or typeof(data.dayCap) ~= "number" or data.dayCap <= 0 then
		return nil
	end

	local dayGot = data.dayGot or 0

	if data.dayCap <= dayGot then
		return "Matches: done for today. More tomorrow!"
	end

	return `From matches today: {dayGot}/{data.dayCap}{data.double and " · 2x!" or ""}`
end

function HolidayTab.dayParts(data, flag: boolean?, flag2: boolean?)
	if not data or typeof(data.dayCap) ~= "number" or data.dayCap <= 0 then
		return nil
	end

	local v3 = math.min(data.dayGot or 0, data.dayCap)

	local result = {
		{
			text = flag and "Today" or "Matches today",
			color = Color3.fromRGB(200, 210, 240)
		}
	}

	if flag2 then
		table.insert(result, {
			text = `{v3}/{data.dayCap}`,
			display = true,
			color = HolidayDeco.TOKEN_COLOR
		})
	else
		for _, v4 in HolidayDeco.tokenParts(`{v3}/{data.dayCap}`) do
			table.insert(result, v4)
		end
	end

	if data.dayCap <= v3 then
		table.insert(result, {
			text = flag and "Done!" or "Done for today!",
			color = Color3.fromRGB(110, 230, 120)
		})
		return result
	end

	if data.double then
		table.insert(result, { text = "2x!", color = HolidayDeco.GOLD })
	end

	return result
end

function HolidayTab.preview()
	local serverTimeNow = workspace:GetServerTimeNow()
	local cells = {
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil,
		nil
	}

	for i = 1, 14 do
		if i == 1 then
			cells[1] = { kind = "costume", icon = "wardrobe", short = "Hat", crate = 1 }
		elseif i == 14 then
			cells[14] = { kind = "tokens", amount = 100 }
		elseif i == 7 then
			cells[7] = { kind = "tokens", amount = 30, money = 3000 }
		else
			cells[i] = { kind = "tokens", amount = 30 }
		end
	end

	return {
		id = 2026,
		endsAt = serverTimeNow + 2332800 + 14400,
		tokens = 1240,
		dayGot = 46,
		dayCap = 120,
		calendar = { got = 2, ready = true, cells = cells },
		crate = { price = 160, dupTokens = 65 },
		shop = {},
		quests = {
			rerolls = 1,
			daily = {
				{
					id = "H_Matches1",
					stat = "matches",
					text = "Play 1 match",
					goal = 1,
					progress = 1,
					tokens = 10,
					xp = 100,
					claimed = true
				},
				{
					id = "H_Matches3",
					stat = "matches",
					text = "Play 3 matches",
					goal = 3,
					progress = 3,
					tokens = 20,
					xp = 150
				},
				{
					id = "H_Wave25",
					stat = "wave",
					text = "Reach wave 25",
					goal = 25,
					progress = 17,
					tokens = 30,
					xp = 200
				}
			},
			once = {
				{
					id = "H_Wave30",
					stat = "wave",
					text = "Reach wave 30",
					goal = 30,
					progress = 23,
					tokens = 100,
					xp = 500
				},
				{
					id = "H_Squad5",
					stat = "squad",
					text = "Play 5 squad matches",
					goal = 5,
					progress = 2,
					tokens = 100,
					xp = 500
				},
				{
					id = "H_Tower100",
					stat = "tower",
					text = "Climb 100 steps in the Gift Tower",
					goal = 100,
					progress = 132,
					tokens = 100,
					xp = 500,
					claimed = true
				}
			}
		},
		tower = {
			id = "gift2026",
			best = 132,
			rank = 412,
			gifts = { 10, 25, 50, 75, 100 },
			milestones = {
				{ step = 10, kind = "tokens", amount = 20 },
				{ step = 25, kind = "tokens", amount = 30 },
				{ step = 50, kind = "crate", item = "Frost" },
				{ step = 75, kind = "tokens", amount = 40 },
				{ step = 100, kind = "tokens", amount = 50 },
				{ step = 150, kind = "tokens", amount = 60 },
				{ step = 200, kind = "egg", icon = "egg_Star3" },
				{ step = 250, kind = "tokens", amount = 80 },
				{ step = 300, kind = "crate", item = "Holiday" },
				{ step = 350, kind = "crate", item = "Frost" },
				{
					step = 400,
					kind = "costume",
					item = "hat_reindeer",
					icon = "wardrobe",
					short = "Antlers"
				}
			}
		}
	}
end

function HolidayTab.hasMissionReward(p): boolean
	local quests = p and p.quests

	if typeof(quests) ~= "table" then
		return false
	end

	for _, v3 in { "daily", "once" } do
		for _, v4 in quests[v3] or {} do
			if typeof(v4) == "table" and not v4.claimed and (v4.progress or 0) >= math.max(1, v4.goal or 1) then
				return true
			end
		end
	end

	return false
end

function HolidayTab.hasDot(p)
	local holiday = p and p.holiday

	if typeof(holiday) ~= "table" then
		return false
	end

	local price

	if typeof(holiday.crate) == "table" then
		price = holiday.crate.price or nil
	end

	if price and price <= (holiday.tokens or 0) then
		return true
	end

	return HolidayTab.hasMissionReward(holiday) or holiday.shopSeen ~= true
end

function HolidayTab.dataOf(p)
	local holiday = p and p.holiday

	if holiday then
		return holiday
	end

	if not RunService:IsStudio() or workspace:GetAttribute("HolidayPreview") ~= true then
		return nil
	end

	if not Leaderboards.tower then
		Leaderboards.tower = {
			id = "tower",
			tower = true,
			title = "Gift Tower",
			sign = "GIFT TOWER",
			icon = "crate",
			column = "STEPS",
			about = "Top 100 climbers by highest step · ties go to the faster climb"
		}
	end

	return HolidayTab.preview()
end

function HolidayTab.questsReady(p)
	local data = HolidayTab.dataOf(p)
	local quests = data and data.quests

	if not quests then
		return 0
	end

	local count = 0

	for _, v3 in { quests.daily or {}, quests.once or {} } do
		for _, v4 in v3 do
			if v4.claimed or not ((v4.progress or 0) >= (v4.goal or 1)) then
				continue
			end

			count += 1
		end
	end

	return count
end

function HolidayTab.new(parent, lobbyView, compact: boolean, data)
	local self = setmetatable({}, HolidayTab)
	self.lobbyView = lobbyView
	self.request = Net.get("Request")
	self.compact = compact
	local v3 = if compact then v2 else v
	self.g = v3
	self.time = 0
	self.tokenLabel = data and data.tokenLabel
	self.onClimb = data and data.onClimb
	self.endsLabel = data and data.endsLabel
	self.onOpenCrate = data and data.onOpenCrate
	local g = self.g

	self.snow = HolidayDeco.snowfall(parent, nil, 0)
	self.scroll = Create("ScrollingFrame", {
		Name = "Holiday",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = compact and 10 or 6,
		ScrollBarImageColor3 = color.textDim,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = parent
	}, {
		Create("UIListLayout", {
			Padding = UDim.new(0, g.GAP),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, g.PAD),
			PaddingLeft = UDim.new(0, g.PAD),
			PaddingRight = UDim.new(0, g.PAD)
		})
	})
	return self
end

function HolidayTab:build(p: number)
	if self.built then
		return
	end

	self.built = true
	self.contentW = p - self.g.PAD * 2 - (self.compact and 12 or 8)

	if self.tokenLabel then
		self.capLabel = Kit.label({ Text = "", Visible = false, Parent = self.scroll })
		self:buildTowerBanner(1)
	else
		self:buildTop(1)
	end

	self:buildDouble(1.5)
	self:buildCrate(4)
end

function HolidayTab.section(data, layoutOrder: number, text: string, p: string?)
	local g = data.g
	local parent = Create("Frame", {
		Name = "Section" .. layoutOrder,
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(data.contentW, g.SECTION_H),
		BackgroundTransparency = 1,
		Parent = data.scroll
	})

	local parent2 = Create(
		"Frame",
		{
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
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

	if p then
		Kit.icon(p, {
			Size = UDim2.fromOffset(g.SECTION_H - 6, g.SECTION_H - 6),
			LayoutOrder = 1,
			Parent = parent2
		})
	end

	StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = text,
		LayoutOrder = 2,
		Parent = parent2
	}, g.SECTION_TEXT)
	return parent, (Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) }))
end

function HolidayTab:buildTop(layoutOrder: number)
	local g = self.g
	local parent = Create("Frame", {
		Name = "Top",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(self.contentW, g.TOP_H),
		BackgroundColor3 = color.panelEdge,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Parent = self.scroll
	})

	Create("Frame", {
		Size = UDim2.new(0, 6, 1, 0),
		BackgroundColor3 = HolidayDeco.RED,
		BorderSizePixel = 0,
		Parent = parent
	})

	self.endsLabel = Kit.label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(0.6, -14, 1, 0),
		FontFace = font.heavy,
		RichText = true,
		Text = "",
		TextSize = g.TOP_TEXT,
		Fit = self.compact and 22 or 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Parent = parent
	})

	if self.tokenLabel then
		self.capLabel = Kit.label({ Text = "", Visible = false, Parent = parent })
		return
	end

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	tokenIcon({ -- inferred equivalent call
		Size = UDim2.fromOffset(g.TOP_H - 4, g.TOP_H - 4),
		LayoutOrder = 1,
		Parent = parent2
	})
	self.tokenLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = "0",
		TextSize = g.TOKEN_TEXT,
		TextColor3 = color2,
		Outline = 3,
		LayoutOrder = 2,
		Parent = parent2
	})

	Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 2,
		Parent = parent2
	}).Activated:Connect(function()
		Sounds.play("UIClick")
		local toast = self.lobbyView and self.lobbyView.toast

		if toast then
			toast:show(
				"Gingerbread: earn it from matches, missions and raids. Leftover Gingerbread becomes Money when the event ends.",
				color2
			)
		end
	end)
	self.capLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		Text = "",
		TextSize = self.compact and 24 or 16,
		TextColor3 = color.textDim,
		Outline = 2,
		LayoutOrder = 3,
		Parent = parent2
	})
end

function HolidayTab:buildTowerBanner(layoutOrder: number)
	local g = self.g
	local BANNER_H = g.BANNER_H
	local v3 = Create("TextButton", {
		Name = "TowerBanner",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(self.contentW, BANNER_H),
		BackgroundColor3 = Color3.fromRGB(22, 30, 58),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		ClipsDescendants = true,
		Parent = self.scroll
	}, { Create("UIStroke", {
			Color = HolidayDeco.OUTLINE,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	self.bannerRun = TowerBannerRun.new(
		v3,
		self.contentW,
		BANNER_H,
		self.contentW - 24 - math.max(g.CLIMB_BTN.X, g.PAIR_BTN.X * 2 + 12),
		1,
		3
	)

	if not self.bannerRun then
		local create = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 1,
			Parent = v3
		})

		if not (PixelUi.sprite("banner_GiftTower") and PixelUi.art(create, "banner_GiftTower", Enum.ScaleType.Crop)) then
			create:Destroy()
			self:drawTowerPlaceholder(v3, BANNER_H)
		end
	end

	Create("Frame", {
		Size = UDim2.fromScale(0.62, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v3
	}, { Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.7, 0.2),
				NumberSequenceKeypoint.new(1, 1)
			})
		}) })

	Create("Frame", {
		Size = UDim2.new(0, 6, 1, 0),
		BackgroundColor3 = HolidayDeco.RED,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = v3
	})

	StoreCards.text({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 26, 0.5, 0),
		Size = UDim2.new(0.55, -26, 0, g.BANNER_TITLE + 16),
		Text = "GIFT TOWER",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = v3
	}, g.BANNER_TITLE)

	self.endsLabel = self.endsLabel or Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 8),
		Size = UDim2.new(0.38, -16, 0, g.SMALL + 8),
		FontFace = font.heavy,
		RichText = true,
		Text = "",
		TextSize = g.SMALL,
		Fit = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = 2,
		ZIndex = 3,
		Parent = v3
	})

	local function climb(flag: boolean?) -- 3 equivalent calls inferred from this helper
		if self.onClimb then
			self.onClimb(flag)
		elseif self.lobbyView and self.lobbyView.climbTower then
			self.lobbyView:climbTower(flag)
		end
	end
	self.climbButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -24, 0.5, 0),
		Size = UDim2.fromOffset(g.CLIMB_BTN.X, g.CLIMB_BTN.Y),
		Kind = "primary",
		Text = "Climb!",
		TextSize = self.compact and 48 or 42,
		ZIndex = 4,
		OnClick = function()
			climb(false) -- inferred equivalent call
		end,
		Parent = v3
	})

	self.hardButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -24, 0.5, 0),
		Size = UDim2.fromOffset(g.PAIR_BTN.X, g.PAIR_BTN.Y),
		Kind = "danger",
		Icon = "skull",
		IconSize = self.compact and 40 or 34,
		Text = "Hard",
		TextSize = self.compact and 44 or 38,
		ZIndex = 4,
		OnClick = function()
			if self.hardOpen then
				climb(true) -- inferred equivalent call
			elseif self.lobbyView and self.lobbyView.toast then
				Sounds.play("Denied")
				self.lobbyView.toast:show(`Reach step {200} on Normal to unlock Hard`, Style.color.accent)
			end
		end,
		Parent = v3
	})

	self.hardButton.label.RichText = true
	self.hardButton.root.Visible = false
	v3.Activated:Connect(function()
		Sounds.play("UIClick")
		climb(false) -- inferred equivalent call
	end)

	v3.Selectable = false

	if self.climbButton.face then
		self.climbButton.face.SelectionOrder = -2
	end

	self.towerBanner = v3
end

function HolidayTab:drawTowerPlaceholder(parent, p: number)
	Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(40, 56, 110), Color3.fromRGB(16, 22, 46)),
		Parent = parent
	})

	local v3 = self.contentW * 0.72

	for k, v4 in {
		{ 120, 0.3 },
		{ 96, 0.48 },
		{ 72, 0.64 },
		{ 50, 0.78 }
	} do
		local v5 = math.floor(p * (1 - v4[2]))
		local v6 = {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(v3, v5),
			Size = UDim2.fromOffset(v4[1], math.floor(p * 0.18) + 2),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = 0
		}
		local backgroundColor

		if k % 2 == 1 then
			backgroundColor = HolidayDeco.RED
		else
			backgroundColor = Color3.fromRGB(40, 140, 90)
		end

		v6.BackgroundColor3 = backgroundColor

		v6.Parent = parent
		Create("Frame", v6, { Create("UIStroke", { Color = HolidayDeco.OUTLINE, Thickness = 2 }) })
	end

	Kit.icon("star", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v3, math.floor(p * 0.22) + 4),
		Size = UDim2.fromOffset(40, 40),
		ZIndex = 1,
		Parent = parent
	})

	Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, (math.floor(p * 0.12))),
		BackgroundColor3 = HolidayDeco.SNOW,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = parent
	})
end

function HolidayTab:buildDouble(layoutOrder: number)
	local g = self.g
	local v3 = Create("Frame", {
		Name = "Double",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(self.contentW, g.TOP_H),
		BackgroundColor3 = Color3.fromRGB(200, 40, 50),
		BorderSizePixel = 0,
		Visible = false,
		Parent = self.scroll
	}, { Create("UIStroke", {
			Color = Color3.fromRGB(14, 12, 20),
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	StoreCards.text(
		{ Size = UDim2.fromScale(1, 1), Text = "2x GINGERBREAD from matches today!", Parent = v3 },
		g.TOP_TEXT + 2
	)
	self.doubleBand = v3
end

function HolidayTab:buildCrate(p: number)
	local g = self.g

	if not Crates.series.Holiday then
		self.crateMissing = Kit.label({
			LayoutOrder = p + 0.5,
			Size = UDim2.fromOffset(self.contentW, 60),
			FontFace = font.heavy,
			Text = "Holiday Crate coming soon",
			TextSize = g.BODY,
			TextColor3 = color.textDim,
			Parent = self.scroll
		})
		return
	end

	local create = Create("Frame", {
		Name = "Crate",
		LayoutOrder = p + 0.5,
		Size = UDim2.fromOffset(self.contentW, 10),
		BackgroundTransparency = 1,
		Parent = self.scroll
	})

	local cratePrice = self:cratePrice()
	local crateMedals = {
		icon = Kit.hasIcon("gingerbread") and "gingerbread" or "star",
		tint = 0,
		price = 0,
		noMax = true,
		openText = 0,
		hintText = 0,
		hintIcon = "uiMissions",
		hintShort = "Missions",
		priceAlways = true,
		hintDot = 0,
		hintPress = 0,
		get = 0,
		lineRows = 2,
		lineParts = 0,
		onOpen = 0
	}
	local tint

	if not Kit.hasIcon("gingerbread") then
		tint = color2
	end

	crateMedals.tint = tint
	crateMedals.price = cratePrice

	crateMedals.openText = `{cratePrice} Open`

	crateMedals.hintText = self.compact and "Gingerbread\nMissions" or "Gingerbread Missions"

	function crateMedals.hintDot()
		return HolidayTab.hasMissionReward(HolidayTab.dataOf(self.profile))
	end

	function crateMedals.hintPress()
		if self.lobbyView and self.lobbyView.openMenu then
			self.lobbyView:openMenu("Quests", "Holiday")
		end
	end
	function crateMedals.get()
		local data = HolidayTab.dataOf(self.profile)
		return data and data.tokens or 0
	end

	function crateMedals.lineParts(p2: number, p3: number, flag: boolean)
		local v3 = evenOddsText()
		local v4 = { self.compact and v3 == "Odds are on each card" and "Odds on cards" or v3 }

		if flag or not self.compact then
			if not flag then
				v4 = { "Need" }

				for _, v5 in HolidayDeco.tokenParts(withCommas(p3)) do
					table.insert(v4, v5)
				end

				if not self.compact then
					table.insert(v4, " · Have")
					table.insert(v4, {
						text = withCommas(p2),
						display = true,
						color = HolidayDeco.TOKEN_COLOR
					})
				end
			end
		else
			v4 = { "Earn in Missions!" }
		end

		local dayParts = HolidayTab.dayParts(HolidayTab.dataOf(self.profile), self.compact, true)

		if dayParts then
			return { v4, dayParts }
		end

		return { v4 }
	end

	function crateMedals.onOpen()
		if self.onOpenCrate then
			self.onOpenCrate()
		else
			self.request:FireServer("HolidayCrate")
		end
	end

	self.crateMedals = crateMedals

	local cratePanel = CratePanel.new(create, "Holiday", {
		Compact = self.compact,
		QuietRobux = true,
		Width = self.contentW,
		OnBuy = function(p2: string)
			Purchases.prompt(p2, "HolidayShop")
		end,
		Medals = self.crateMedals
	})

	create.Size = UDim2.fromOffset(self.contentW, cratePanel.size.Y)
	self.cratePanel = cratePanel
	local label = Kit.label
	local v3 = {
		LayoutOrder = p + 0.6,
		Size = 0,
		FontFace = 0,
		Text = "Gingerbread crates open right away. Robux and gift crates go to My Crates. Repeat outfits and guns give Gingerbread or Money back.",
		TextSize = 0,
		Fit = 0,
		TextWrapped = true,
		TextColor3 = 0,
		Outline = 2,
		Parent = 0
	}

	local contentW = self.contentW
	local v4

	if self.compact then
		v4 = g.NOTE * 2 + 12
	else
		v4 = g.NOTE + 8
	end

	v3.Size = UDim2.fromOffset(contentW, v4)
	v3.FontFace = font.bold

	v3.TextSize = g.NOTE
	v3.Fit = self.compact and 20 or 14

	v3.TextColor3 = color.textDim

	v3.Parent = self.scroll
	self.crateNote = label(v3)
end

function HolidayTab:noteText(p)
	local crate = p and p.crate
	local v3 = (typeof(crate) ~= "table" or not crate.dupTokens) and 100 or crate.dupTokens
	local allCollected = HolidayTab.allCollected(self.profile)
	local v4 = allCollected and "You have them all! " or ""
	local endsAt = p and p.endsAt

	if typeof(endsAt) == "number" and endsAt - workspace:GetServerTimeNow() <= 604800 then
		return `{v4}Leftover Gingerbread becomes Money when the event ends ({Holiday.endMoney or 20} each).`
	end

	if allCollected then
		return `You have them all! Repeats give {v3} Gingerbread back (My Crates: Money). Jingle Fawn can still drop.`
	end

	return "Gingerbread crates open right away. Robux and gift crates go to My Crates. Repeat outfits and guns give Gingerbread or Money back."
end

function HolidayTab.allCollected(p): boolean
	local holiday = Crates.series.Holiday

	if not (holiday and p) then
		return false
	end

	local count = 0

	for _, v3 in holiday.items or {} do
		if v3.kind == "pet" then
			continue
		end

		for _, v4 in v3.kind == "group" and (v3.items or {}) or { v3 } do
			count += 1

			if not Crates.owns(p, v4) then
				return false
			end
		end
	end

	return count > 0
end

function HolidayTab:cratePrice()
	local data = HolidayTab.dataOf(self.profile or self.lobbyView and self.lobbyView.profile)
	local crate = data and data.crate

	if crate and type(crate.price) == "number" then
		return crate.price
	end

	return 160
end

function HolidayTab:setProfile(profile)
	self.profile = profile

	if self.built then
		self:refresh()
	end
end

function HolidayTab:refreshTowerButtons(p)
	local hard

	if typeof(p) == "table" then
		hard = p.hard or nil
	end

	local visible = typeof(hard) == "table"
	local hardOpen = visible and hard.open == true
	local g = self.g
	local climbButton = self.climbButton
	local hardButton = self.hardButton

	if not (climbButton and hardButton) then
		return
	end

	if visible then
		climbButton.root.Size = UDim2.fromOffset(g.PAIR_BTN.X, g.PAIR_BTN.Y)
		climbButton.root.Position = UDim2.new(1, -24 - g.PAIR_BTN.X - 12, 0.5, 0)
	else
		climbButton.root.Size = UDim2.fromOffset(g.CLIMB_BTN.X, g.CLIMB_BTN.Y)
		climbButton.root.Position = UDim2.new(1, -24, 0.5, 0)
	end

	hardButton.root.Visible = visible

	if not visible or self.hardOpen == hardOpen then
		return
	end

	self.hardOpen = hardOpen
	hardButton.setIcon(hardOpen and "skull" or "lock")
	local v3 = self.compact and 32 or 20
	hardButton.setText(hardOpen and "Hard" or `Hard\n<font size="{v3}">Step {200}</font>`)

	local imageLabel = hardButton.face and hardButton.face:FindFirstChildOfClass("ImageLabel")

	if imageLabel then
		imageLabel.ImageTransparency = hardOpen and 0 or 0.4
	end

	hardButton.label.TextTransparency = hardOpen and 0 or 0.2
end

function HolidayTab:refresh()
	local data = HolidayTab.dataOf(self.profile)

	if not (data and self.built) then
		return
	end

	self.tokenLabel.Text = withCommas(data.tokens or 0)
	self.capLabel.Text = ""

	if self.towerBanner then
		local tower = data.tower or {}

		local resume = tower.resume
		local v3 = typeof(resume) == "table"
			and typeof(resume.step) == "number"
			and resume.step > 0
			and typeof(resume.untilAt) == "number"
			and resume.untilAt > workspace:GetServerTimeNow()
		self.climbButton.setText(v3 and "Continue!" or "Climb!")
		self:refreshTowerButtons(tower)
	end

	if self.doubleBand then
		self.doubleBand.Visible = data.double == true
	end

	if self.cratePanel then
		local cratePrice = self:cratePrice()
		self.crateMedals.price = cratePrice
		self.crateMedals.openText = `{cratePrice} Open`
		self.cratePanel:setProfile(self.profile or {})
	end

	if self.crateNote then
		self.crateNote.Text = self:noteText(data)
	end
end

function HolidayTab:update(p: number)
	if not self.built then
		return
	end

	self.time += p
	local data = HolidayTab.dataOf(self.profile)

	if data and data.endsAt then
		local v3 = data.endsAt - workspace:GetServerTimeNow()
		local endsLabel = self.endsLabel
		local text

		if v3 <= 0 then
			text = "Event ended"
		else
			text = `Ends in {untilText(v3)}` -- inferred equivalent call
		end

		endsLabel.Text = text
	else
		self.endsLabel.Text = ""
	end

	HolidayDeco.updateSnow(self.snow, p, self.time)

	if self.bannerRun then
		self.bannerRun:update(p)
	end

	if self.cratePanel then
		self.cratePanel:update(p)
	end
end

return HolidayTab