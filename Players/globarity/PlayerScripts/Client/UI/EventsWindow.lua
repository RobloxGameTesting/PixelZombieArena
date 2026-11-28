local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Daily = require(ReplicatedStorage.Shared.Defs.Daily)
local Net = require(ReplicatedStorage.Shared.Net)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local PlayGifts = require(script.Parent.PlayGifts)
local SeasonPass = require(script.Parent.SeasonPass)
local ShopParts = require(script.Parent.ShopParts)
local StoreCards = require(script.Parent.StoreCards)
local WeekendTab = require(script.Parent.WeekendTab)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(14, 12, 20)
local available = Season.available(Players.LocalPlayer)
local vector2

if available then
	vector2 = Vector2.new(1100, 640)
else
	vector2 = Vector2.new(880, 470)
end

local vector2_2 = Vector2.new(230, 48)

local vector2_3 = Vector2.new(110, 150)

local v = {}

local v2 = {
	WINDOW = Vector2.new(1200, 440),
	TAB = Vector2.new(320, 60),
	TAB_GAP = 16,
	PAD = 12,
	CONTENT_TOP = 80,
	TILE_GAP = 8,
	TEXT = 30,
	CLAIM = Vector2.new(420, 68)
}

local v3 = { id = "Season", text = "Season Pass", icon = "seasonPass", theme = "purple" }
local v4 = { id = "Login", text = "Daily Rewards", icon = "daily", theme = "gold" }

local v5 = { id = "Gifts", text = "Play Gifts", icon = "playGift", theme = "cyan" }

local v6 = { id = "Weekend", text = "Weekend", icon = "events", theme = "red" }

local EventsWindow = {}
EventsWindow.__index = EventsWindow

local function classFor(p, p2) -- 3 equivalent calls inferred from this helper
	return Daily.classOf(p2, p.classes, Classes)
end

function EventsWindow.tomorrowClass(p)
	local daily = p and p.daily

	if daily and not daily.loginReady and not ((daily.days or 0) < 1) and p.classes then
		return classFor(p, Daily.loginReward(daily.days + 1))
	end

	return nil
end

local function shownDayOf(p) -- 2 equivalent calls inferred from this helper
	if p.loginReady then
		return p.days + 1
	end

	return (math.max(1, p.days))
end

local function roundOf(daily) -- 2 equivalent calls inferred from this helper
	local loginRound = Daily.loginRound

	if typeof(loginRound) ~= "function" then
		return 1
	end

	return (loginRound(shownDayOf(daily))) -- inferred equivalent call
end

local function loginCrateOf(daily) -- 2 equivalent calls inferred from this helper
	local selected = daily.loginCrate and Crates.series[daily.loginCrate]
	return if selected and not daily.loginSwap then selected else nil
end

local function untilNewDay() -- 2 equivalent calls inferred from this helper
	local v7 = Daily.DAY_SECONDS - workspace:GetServerTimeNow() % Daily.DAY_SECONDS
	local v8 = v7 // 3600
	local v9 = v7 % 3600 // 60

	if v8 >= 1 then
		return `{v8}h {v9}m`
	end

	return `{math.max(1, v9)}m`
end

local function rewardLook(p, data)
	if data.seasonCrates then
		local daily = p.daily or {}
		local v7 = daily.loginCrate and Crates.series[daily.loginCrate]

		if v7 and not daily.loginSwap then
			return v7.icon or "crate", v7.name
		end

		return "money", withCommas(data.seasonCrates * Season.crateSwapMoney)
	elseif data.class then
		local v7 = classFor(p, data) -- inferred equivalent call

		if v7 then
			return Classes[v7].emblem, `{Classes[v7].name} Class`
		end

		return "money", withCommas((data.money or 0) + Daily.classMoney(data))
	else
		if data.money and data.revives then
			return "money", `{withCommas(data.money)} + {data.revives} tickets`
		end

		if data.money then
			return "money", withCommas(data.money)
		end

		if not data.revives then
			return "diamondBoost", "Diamond Boost"
		end

		local v7 = "reviveTicket"

		if data.revives == 1 then
			return v7, "1 Revive Ticket"
		end

		return v7, `{data.revives} Revive Tickets`
	end
end

local function shortLook(p, data)
	local v7, v8 = rewardLook(p, data)

	if data.class then
		if classFor(p, data) then -- inferred equivalent call
			return v7, "CLASS"
		end

		return v7, v8
	elseif data.seasonCrates then
		if v7 == "money" then
			return "money", v8
		end

		return v7, "CRATE"
	else
		if data.money and data.revives then
			return v7, `{withCommas(data.money)}+{data.revives}`
		end

		if data.money then
			return v7, v8
		end

		return v7, `x{data.revives or 1}`
	end
end

function EventsWindow.new(p, lobbyView)
	local object = setmetatable({}, EventsWindow)
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.request = Net.get("Request")
	object.time = 0
	object.tabs = {}

	if available then
		local current = Season.current(workspace:GetServerTimeNow())
		v3.theme = current.cards or "purple"
		object.seasonId = current.id
		object.seasonCheckAt = 0
		table.insert(object.tabs, v3)
	end

	table.insert(object.tabs, v4)
	table.insert(object.tabs, v5)

	if WeekendTab.shown() then
		table.insert(object.tabs, v6)
	end

	object.tab = object.tabs[1].id
	object.compact = Kit.compact()
	local windowSize = if object.compact then v2.WINDOW else vector2
	object.windowSize = windowSize
	object.shop = ShopParts.window(p, {
		Name = "Events",
		Title = "Events",
		Icon = "events",
		Size = object.windowSize,
		Compact = object.compact,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	object:styleWindow()
	local body = object.shop.body

	if PixelUi.on() then
		StoreCards.pixelPattern({
			ImageColor3 = Color3.fromRGB(170, 150, 255),
			ImageTransparency = 0.95,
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
			ImageTransparency = 0.95,
			Parent = body
		})
	end

	object.tabViews = {}
	object.pages = {}

	for k, tab in object.tabs do
		object.tabViews[tab.id] = object:createTab(body, tab, k)
		local v7 = not object.compact and 76 or v2.CONTENT_TOP
		object.pages[tab.id] = Create("Frame", {
			Name = tab.id,
			Position = UDim2.fromOffset(not object.compact and 0 or v2.PAD, v7),
			Size = UDim2.new(1, not object.compact and 0 or -v2.PAD * 2, 1, -v7 - (not object.compact and 0 or v2.PAD)),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = body
		})
	end

	object:buildLogin(object.pages.Login)

	PlayGifts.setOpener(function()
		lobbyView:openMenu("Events", "Gifts")
	end)

	local disconnect = PlayGifts.onChanged(function()
		if object.tabViews.Gifts then
			Kit.redDot(object.tabViews.Gifts.root, PlayGifts.hasReady())
		end
	end)
	table.insert(lobbyView.connections, { Disconnect = disconnect })
	object:selectTab(object.tab)
	return object
end

function EventsWindow.styleWindow(p)
	StoreCards.styleWindow(p.shop, p.windowSize)
end

function EventsWindow:createTab(parent, data, p: number)
	local v7 = StoreCards.THEMES[data.theme]
	local v8 = PixelUi.on()
	local v9 = if self.compact then v2.TAB else vector2_2
	local v10 = not self.compact and 26 or v2.TAB_GAP
	local v11 = not self.compact and 20 or v2.PAD

	local v12 = Kit.isTouch() and not self.compact and #self.tabs >= 4
	local v13 = v12 and 14 or v10
	local v14 = math.floor((self.windowSize.X - v11 * 2 - v13 * (#self.tabs - 1)) / #self.tabs)

	if v14 < v9.X or v12 then
		v9 = Vector2.new(v14, v9.Y)
	end

	local v15 = Create("TextButton", {
		Name = data.id .. "Tab",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v11 + (p - 1) * (v9.X + v13) + v9.X / 2, 10 + v9.Y / 2),
		Size = UDim2.fromOffset(v9.X, v9.Y),
		BackgroundColor3 = color2,
		BackgroundTransparency = v8 and 1 or 0,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = parent
	})
	local v16, v17

	if v8 then
		v16 = nil
		v17 = nil
	else
		v16 = Create("UIGradient", { Rotation = 90, Parent = v15 })
		v17 = Create("UIStroke", {
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v15
		})
	end

	local create = Create("UIScale", { Parent = v15 })
	local v18

	if v8 then
		v18 = StoreCards.pixelTab(v15, v7)
	else
		v18 = nil
	end

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, v9.Y),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = v15
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local v19 = self.compact and 40 or 34
	local v20 = not self.compact and (v12 and 30 or 26) or v2.TEXT
	local icon = Kit.icon(data.icon, {
		Size = UDim2.fromOffset(v19, v19),
		Visible = not v12,
		LayoutOrder = 1,
		Parent = parent2
	})

	local text = StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = data.text,
		LayoutOrder = 2,
		Parent = parent2
	}, v20)

	StoreCards.fitTabText(v15, icon, text, v20)
	local tab = { root = v15, active = false, hover = false }
	local function paint()
		if v18 then
			v18(tab.active, tab.hover)
		else
			local top = v7.top
			local bottom = v7.bottom

			if not tab.active then
				top = top:Lerp(color.panel, 0.55)
				bottom = bottom:Lerp(color.panel, 0.62)
			end

			if tab.hover then
				top = top:Lerp(color2, 0.15)
			end

			v16.Color = ColorSequence.new(top, bottom)
			local v21 = v17
			local color4 = if tab.active then color2 else color3
			v21.Color = color4
		end

		create.Scale = tab.active and not v18 and 1.05 or 1
		v15.ZIndex = tab.active and 3 or tab.hover and 2 or 1
	end
	function tab.setActive(active: boolean)
		tab.active = active
		paint()
	end
	local function setHover(hover: boolean) -- 4 equivalent calls inferred from this helper
		tab.hover = hover
		paint()
	end
	v15.MouseEnter:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	v15.MouseLeave:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	v15.SelectionGained:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	v15.SelectionLost:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	v15.Activated:Connect(function()
		Sounds.play("UIClick")
		self:selectTab(data.id)
	end)
	paint()
	return tab
end

function EventsWindow:buildLogin(parent)
	if self.compact then
		self:buildCompactLogin(parent)
		return
	end

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -10),
		Size = UDim2.fromOffset(880, 296),
		BackgroundTransparency = 1,
		Parent = parent
	})

	Create("UIScale", {
		Scale = available and 1.2 or 1,
		Parent = parent2
	})
	local text = StoreCards.text({
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -40, 0, 38),
		FontFace = font.display,
		Text = "DAILY REWARDS",
		Parent = parent2
	}, 32, 3)

	Create("UIGradient", {
		Rotation = 90,
		Color = PixelUi.gradient(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 176, 40)),
		Parent = text
	})

	self.roundChip = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.5, 168, 0, 19),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 196, 64),
		BorderSizePixel = 0,
		Visible = false,
		Parent = parent2
	}, {
		Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
	})

	self.roundLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "ROUND 2",
		TextSize = 18,
		TextColor3 = color.textDark,
		Parent = self.roundChip
	})

	self.loginNote = Kit.label({
		Position = UDim2.fromOffset(20, 42),
		Size = UDim2.new(1, -40, 0, 22),
		FontFace = font.medium,
		Text = "Log in on 7 days to unlock a new class. Missed days don't reset your progress.",
		TextSize = Kit.touchSize(16, 18),
		Fit = 12,
		TextColor3 = color.textDim,
		Parent = parent2
	})

	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 76),
		Size = UDim2.fromOffset(vector2_3.X * 7 + 60, vector2_3.Y),
		BackgroundTransparency = 1,
		Parent = parent2
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.tiles = {}
	local v7 = PixelUi.on()

	for i = 1, 7 do
		local inset = Kit.inset({
			LayoutOrder = i,
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			Parent = parent3
		})
		local stroke = nil
		local edge = nil

		if v7 then
			edge = PixelUi.image("ui_card_edge", {
				Size = UDim2.fromScale(1, 1),
				Visible = false,
				ZIndex = 0,
				Parent = inset
			})
		else
			stroke = Create("UIStroke", {
				Thickness = 2,
				Color = color.panelEdge,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Parent = inset
			})
		end

		local label = Kit.label({
			Position = UDim2.fromOffset(0, 6),
			Size = UDim2.new(1, 0, 0, 22),
			FontFace = font.heavy,
			TextSize = Kit.touchSize(16, 18),
			Fit = 12,
			Parent = inset
		})

		local snapIcon = Kit.snapIcon(Kit.icon("money", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 32),
			Size = UDim2.fromOffset(64, 64),
			Parent = inset
		}))

		local label2 = Kit.label({
			Position = UDim2.fromOffset(4, 102),
			Size = UDim2.new(1, -8, 0, 40),
			FontFace = font.bold,
			TextSize = Kit.touchSize(15, 17),
			Fit = 12,
			TextWrapped = true,
			Parent = inset
		})

		local icon = Kit.icon("check", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -4, 0, 4),
			Size = UDim2.fromOffset(30, 30),
			ZIndex = 3,
			Visible = false,
			Parent = inset
		})

		local snapIcon2 = Kit.snapIcon(Kit.icon("classSurvivor", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 26),
			Size = UDim2.fromOffset(78, 78),
			Visible = false,
			Parent = inset
		}))

		self.tiles[i] = {
			root = inset,
			stroke = stroke,
			edge = edge,
			day = label,
			icon = snapIcon,
			classIcon = snapIcon2,
			amount = label2,
			check = icon
		}
	end

	self.claimButton = Kit.button({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 244),
		Size = UDim2.fromOffset(300, 52),
		Kind = "primary",
		Text = "Claim",
		TextSize = 22,
		OnClick = function()
			self.request:FireServer("DailyClaim")
		end,
		Parent = parent2
	})

	self.claimButton.face.SelectionOrder = -5
end

function EventsWindow:buildCompactLogin(parent)
	local vector2_4 = Vector2.new(v2.WINDOW.X - v2.PAD * 2, v2.WINDOW.Y - 56 - v2.CONTENT_TOP - v2.PAD)
	local v7 = math.floor((vector2_4.X - v2.TILE_GAP * 6) / 7)
	local v8 = vector2_4.Y - v2.CLAIM.Y - 12
	local parent2 = Create(
		"Frame",
		{
			Size = UDim2.fromOffset(vector2_4.X, v8),
			BackgroundTransparency = 1,
			Parent = parent
		},
		{ Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, v2.TILE_GAP),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)

	self.tiles = {}

	for i = 1, 7 do
		local inset = Kit.inset({
			LayoutOrder = i,
			Size = UDim2.fromOffset(v7, v8),
			Parent = parent2
		})

		local image = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			ZIndex = 0,
			Parent = inset
		})
		local label = Kit.label({
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 0, 38),
			FontFace = font.heavy,
			TextSize = v2.TEXT,
			Parent = inset
		})

		local snapIcon = Kit.snapIcon(Kit.icon("money", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 4),
			Size = UDim2.fromOffset(84, 84),
			Parent = inset
		}))

		local label2 = Kit.label({
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 4, 1, -8),
			Size = UDim2.new(1, -8, 0, 38),
			FontFace = font.display,
			TextSize = v2.TEXT,
			Parent = inset
		})

		local icon = Kit.icon("check", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -4, 0, 4),
			Size = UDim2.fromOffset(36, 36),
			ZIndex = 3,
			Visible = false,
			Parent = inset
		})

		self.tiles[i] = {
			root = inset,
			edge = image,
			day = label,
			icon = snapIcon,
			amount = label2,
			check = icon
		}
	end

	self.claimButton = Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromOffset(v2.CLAIM.X, v2.CLAIM.Y),
		Kind = "primary",
		Text = "Claim",
		TextSize = v2.TEXT,
		OnClick = function()
			self.request:FireServer("DailyClaim")
		end,
		Parent = parent
	})

	self.claimButton.face.SelectionOrder = -5
end

function EventsWindow:checkSeason()
	if not self.seasonId then
		return
	end

	local current = Season.current(workspace:GetServerTimeNow())

	if current.id == self.seasonId then
		return
	end

	self.seasonId = current.id
	v3.theme = current.cards or "purple"
	self.tabViews.Season.root:Destroy()
	self.tabViews.Season = self:createTab(self.shop.body, v3, table.find(self.tabs, v3) or 1)

	if self.season then
		self.season:destroy()
		self.season = nil
	end

	self.pages.Season:ClearAllChildren()
	self:selectTab(self.tab)
	self:refresh()
end

function EventsWindow:ensureSeason()
	if not self.season and self.pages.Season then
		self.season = SeasonPass.new(self.pages.Season, self.shop.window.scale, self.lobbyView)
		self.season:refresh(self.profile)
	end
end

function EventsWindow:selectTab(tab: string)
	if not self.pages[tab] then
		return
	end

	if tab == "Season" and self:isOpen() then
		self:ensureSeason()
	end

	self.tab = tab

	for k, tabView in self.tabViews do
		tabView.setActive(k == tab)
		self.pages[k].Visible = k == tab
	end

	if self.season then
		self.season:setOpen(self:isOpen() and tab == "Season")

		if tab == "Season" and self:isOpen() then
			self.season:onOpen()
		end
	end

	if tab == "Gifts" and not self.giftsBuilt then
		self.giftsBuilt = true
		local gifts = self.pages.Gifts
		local v7 = self.windowSize.X + self.shop.body.Size.X.Offset + gifts.Size.X.Offset
		local v8 = self.windowSize.Y + self.shop.body.Size.Y.Offset + gifts.Size.Y.Offset
		local TAB_SIZE = PlayGifts.TAB_SIZE
		PlayGifts.buildTab(gifts, (math.clamp(math.min((v7 - 28) / TAB_SIZE.X, (v8 - 28) / TAB_SIZE.Y), 0.7, 1.4)))
	end

	PlayGifts.setTabOpen(self:isOpen() and tab == "Gifts")

	if tab == "Weekend" then
		if self.weekend then
			self.weekend.refresh()
		else
			local weekend = self.pages.Weekend
			local v7 = self.windowSize.X + self.shop.body.Size.X.Offset + weekend.Size.X.Offset
			local v8 = self.windowSize.Y + self.shop.body.Size.Y.Offset + weekend.Size.Y.Offset
			self.weekend = WeekendTab.build(weekend, self.compact, v7 - 16, v8 - 16, {
				profile = function()
					return self.profile
				end,
				play = function()
					self:close()
					self.lobbyView:play()
				end
			})
		end

		if self:isOpen() and WeekendTab.notice(self.profile) then
			WeekendTab.markSeen(self.profile)
			Kit.redDot(self.tabViews.Weekend.root, false)
			local hud = self.lobbyView.hud

			if hud and hud.refreshGifts then
				hud:refreshGifts()
			end
		end
	end
end

function EventsWindow:refresh()
	local profile = self.profile
	self.shop.setMoney(profile.money)

	if self.tabViews.Season then
		if self.season then
			self.season:refresh(profile)
		end

		Kit.redDot(self.tabViews.Season.root, SeasonPass.claimable(profile) > 0)
	end

	if self.weekend then
		self.weekend.refresh()
	end

	if self.tabViews.Weekend then
		Kit.redDot(self.tabViews.Weekend.root, WeekendTab.notice(profile) ~= nil)
	end

	local daily = profile.daily

	if not daily then
		return
	end

	local tomorrowClass = EventsWindow.tomorrowClass(profile)

	local v7 = not daily.loginReady

	if v7 then
		if (daily.days or 0) >= 1 and Daily.loginReward(daily.days + 1).seasonCrates ~= nil then
			v7 = loginCrateOf(daily) ~= nil -- inferred equivalent call
		else
			v7 = false
		end
	end

	local v8

	if tomorrowClass or v7 then
		v8 = daily.days + 1
	end

	self:refreshLoginNote(tomorrowClass)

	local v9 = (shownDayOf(daily) - 1) // 7 * 7 -- inferred equivalent call
	local v10 = roundOf(daily) -- inferred equivalent call

	if self.roundChip then
		self.roundChip.Visible = v10 >= 2
		self.roundLabel.Text = `ROUND {v10}`
	end

	for k, tile in self.tiles do
		local v11 = v9 + k
		local loginReward = Daily.loginReward(v11)
		local v12 = if self.compact then shortLook else rewardLook
		local v13, text = v12(profile, loginReward)
		Kit.setIcon(tile.icon, v13)
		tile.day.Text = `Day {v11}`
		tile.amount.Text = text
		local visible = v11 <= daily.days
		local ready = daily.loginReady and v11 == daily.days + 1
		tile.check.Visible = visible

		if tile.edge then
			tile.root.ImageTransparency = visible and 0.55 or 0.2
		else
			tile.root.BackgroundTransparency = visible and 0.55 or 0.2
		end

		tile.icon.ImageTransparency = visible and 0.5 or 0
		local v14

		if loginReward.seasonCrates == nil then
			v14 = false
		else
			v14 = loginCrateOf(daily) ~= nil -- inferred equivalent call
		end

		local visible2

		if tile.classIcon == nil then
			visible2 = false
		else
			visible2 = loginReward.class ~= nil and classFor(profile, loginReward) ~= nil or v14 -- inferred equivalent call
		end

		if tile.classIcon then
			tile.classIcon.Visible = visible2

			if visible2 then
				Kit.setIcon(tile.classIcon, v13)
				tile.classIcon.ImageTransparency = tile.icon.ImageTransparency
			end
		end

		tile.icon.Visible = not visible2

		local tomorrow = not self.compact and v8 == v11
		tile.day.Text = tomorrow and "TOMORROW" or `Day {v11}`
		local day = tile.day
		local textColor

		if ready or tomorrow then
			textColor = color.selected
		else
			textColor = if visible then color.textDim else color.text
		end

		day.TextColor3 = textColor
		tile.ready = ready
		tile.tomorrow = tomorrow

		if tile.edge then
			tile.edge.Visible = ready or loginReward.class ~= nil or loginReward.seasonCrates ~= nil
			tile.edge.ImageTransparency = 0
			local edge = tile.edge
			local imageColor

			if ready or tomorrow then
				imageColor = color.selected
			else
				imageColor = color.accent:Lerp(color.panelEdge, 0.3)
			end

			edge.ImageColor3 = imageColor
		else
			local stroke = tile.stroke
			local color4

			if ready or tomorrow then
				color4 = color.selected
			elseif loginReward.class or loginReward.seasonCrates then
				color4 = color.accent:Lerp(color.panelEdge, 0.3)
			else
				color4 = color.panelEdge
			end

			stroke.Color = color4

			tile.stroke.Thickness = (ready or loginReward.class or loginReward.seasonCrates) and 3 or 2
		end

		Kit.redDot(tile.root, ready)
	end

	Kit.redDot(self.tabViews.Login.root, daily.loginReady == true)
	Kit.redDot(self.tabViews.Gifts.root, PlayGifts.hasReady())

	if daily.loginReady then
		self.claimButton.setText(`Claim Day {daily.days + 1}`)
		self.claimButton.setKind("primary")
		self.claimButton.setEnabled(true)
		Kit.redDot(self.claimButton.root, true)
	else
		Kit.redDot(self.claimButton.root, false)
		self.claimButton.setText(profile.matches == 0 and "Play a match first" or "Come back tomorrow!")
		self.claimButton.setKind("secondary")
		self.claimButton.setEnabled(false)
	end
end

function EventsWindow:refreshLoginNote(p: string?)
	if not self.loginNote then
		return
	end

	local daily = self.profile and self.profile.daily
	local v7

	if daily then
		v7 = roundOf(daily) -- inferred equivalent call
	else
		v7 = 1
	end

	local v8

	if daily then
		v8 = daily.loginCrate and Crates.series[daily.loginCrate]

		if not v8 or daily.loginSwap then
			v8 = nil
		end
	end

	local v9

	if v7 >= 2 and daily and not daily.loginReady and (daily.days or 0) >= 1 then
		v9 = Daily.loginReward(daily.days + 1).seasonCrates and v8 or nil
	end

	local v10 = p ~= nil or v9 ~= nil
	local loginNote = self.loginNote
	local text

	if p then
		text = `Tomorrow: {Classes[p].name} class FREE! New day in {untilNewDay()}` -- inferred equivalent call
	elseif v9 then
		text = `Tomorrow: {v9.name} FREE! New day in {untilNewDay()}` -- inferred equivalent call
	elseif v7 >= 2 and v8 then
		text = `Round {v7}: days 2 and 7 give a {v8.name}. Missed days don't reset.`
	else
		text = not (v7 >= 2) and "Log in on 7 days to unlock a new class. Missed days don't reset your progress."
			or `Round {v7}: keep logging in for more rewards. Missed days don't reset.`
	end

	loginNote.Text = text

	local loginNote2 = self.loginNote
	local textColor = if v10 then color.selected else color.textDim
	loginNote2.TextColor3 = textColor
	local noteClockAt

	if v10 then
		noteClockAt = self.time + 30
	end

	self.noteClockAt = noteClockAt
end

function EventsWindow:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function EventsWindow:update(p: number)
	self.time += p
	local v7 = math.sin(self.time * 5) * 0.5 + 0.5
	local v8 = math.sin(self.time * 2) * 0.5 + 0.5
	local v9 = if self.tab == "Login" then self.tiles else v

	for _, v10 in v9 do
		if v10.tomorrow then
			if v10.edge then
				v10.edge.ImageTransparency = (1 - v8) * 0.6
			else
				v10.stroke.Thickness = v8 * 2 + 2
			end
		elseif v10.ready then
			if v10.edge then
				v10.edge.ImageTransparency = (1 - v7) * 0.55
			else
				v10.stroke.Thickness = v7 * 3 + 2
			end
		end
	end

	if self.noteClockAt and self.time >= self.noteClockAt and self:isOpen() then
		self:refreshLoginNote(self.profile and EventsWindow.tomorrowClass(self.profile))
	end

	if self.seasonCheckAt and self.time >= self.seasonCheckAt then
		self.seasonCheckAt = self.time + 1
		self:checkSeason()
	end

	if self.season and self.tab == "Season" then
		self.season:update(p)
	end

	if self.weekend and self.tab == "Weekend" and self:isOpen() then
		self.weekend.update(p)
	end
end

function EventsWindow:open(p: string?)
	if not (p and self.pages[p]) then
		local profile = self.profile
		local daily = profile and profile.daily

		if daily and daily.loginReady then
			p = "Login"
		elseif PlayGifts.hasReady() then
			p = "Gifts"
		elseif self.tabViews.Season and SeasonPass.claimable(profile) > 0 then
			p = "Season"
		elseif self.tabViews.Weekend and WeekendTab.notice(profile) then
			p = "Weekend"
		else
			p = self.tabs[1].id
		end
	end

	self:checkSeason()
	self:refresh()
	self.shop.open()
	self:selectTab(p)
end

function EventsWindow.close(p)
	p.shop.close()
	PlayGifts.setTabOpen(false)

	if p.season then
		p.season:setOpen(false)
	end
end

function EventsWindow.isOpen(p)
	return p.shop.isOpen()
end

function EventsWindow.hasReward(p): boolean
	local daily = p and p.daily

	if daily ~= nil and daily.loginReady == true or PlayGifts.hasReady() or WeekendTab.notice(p) then
		return true
	end

	return SeasonPass.claimable(p) > 0
end

return EventsWindow