local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Achievements = require(ReplicatedStorage.Shared.Defs.Achievements)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Daily = require(ReplicatedStorage.Shared.Defs.Daily)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Net = require(ReplicatedStorage.Shared.Net)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local Stars = require(ReplicatedStorage.Shared.Defs.Stars)
local PetArt = require(script.Parent.PetArt)
local Weekly = require(ReplicatedStorage.Shared.Defs.Weekly)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Sounds = require(script.Parent.Parent.Sounds)
local AchievementsWindow = require(script.Parent.AchievementsWindow)
local Create = require(script.Parent.Create)
local HolidayDeco = require(script.Parent.HolidayDeco)
local FirstWeekWindow = require(script.Parent.FirstWeekWindow)
local HolidayTab = require(script.Parent.HolidayTab)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(14, 12, 20)
local color4 = Color3.fromRGB(255, 208, 84)
local color5 = Color3.fromRGB(255, 233, 168)

local vector2 = Vector2.new(1240, 600)

local v = vector2.X - 40
local vector2_2 = Vector2.new(270, 56)

local vector2_3 = Vector2.new(46, 90)
local v2 = 210 + vector2_3.X + 8
local v3 = v - v2 - vector2_3.X - 8

local v4 = v3 / 6.5

local v5 = vector2.Y - Kit.WINDOW_HEADER - 216
local v6 = vector2.Y - Kit.WINDOW_HEADER - 72 - 16

local vector2_4 = Vector2.new(280, 54)
local achBottom = vector2_4.Y + 16
local v7 = v5 - achBottom

local vector2_5 = Vector2.new(180, 52)
local vector2_6 = Vector2.new(120, 50)

local color6 = Color3.fromRGB(200, 196, 220)

local panel = color.panel

local v8 = { id = "Holiday", text = "Holiday", icon = "starterPack", theme = "red" }

local v9 = { id = "Week", text = "7-Day", icon = "daily", theme = "purple" }
local color7 = Color3.fromRGB(240, 176, 112)

local v10 = {
	{ id = "Daily", text = "Daily", icon = "missions", theme = "orange" },
	{ id = "Weekly", text = "Weekly", icon = "clock", theme = "green" },
	{ id = "Achievements", text = "Achievements", icon = "trophy", theme = "gold" }
}

local v11 = {
	matches = "play",
	runs = "trophy",
	kills = "zombie",
	waves = "shield",
	wave = "trophy",
	combo = "fire",
	squad = "party",
	bosses = "skull",
	gear = "upgrade",
	drops = "diamondCrate",
	maps = "pin",
	hardWave = "warning",
	tower = "upgrade",
	raid = "skull"
}

local function iconOr(p: string, p2: string) -- 6 equivalent calls inferred from this helper
	return if Kit.hasIcon(p) then p else p2
end

local function setText(p, text: string) -- 21 equivalent calls inferred from this helper
	if p.Text ~= text then
		p.Text = text
	end
end

local function short(money: number) -- 1 equivalent call inferred from this helper
	if not (money >= 1000) then
		return (tostring(money))
	end

	local v12 = math.floor(money / 100) / 10

	if v12 == math.floor(v12) then
		return `{math.floor(v12)}K`
	end

	return `{v12}K`
end

local function ring(inset, color8: Color3?)
	if PixelUi.on() then
		return PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color8 or color.guide,
			Visible = color8 ~= nil,
			ZIndex = 0,
			Parent = inset
		})
	end

	return Create("UIStroke", {
		Color = color8 or color.guide,
		Thickness = color8 and 4 or 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Enabled = color8 ~= nil,
		Parent = inset
	})
end

local function setRing(uiStroke, flag: boolean, p: number) -- 5 equivalent calls inferred from this helper
	if uiStroke:IsA("UIStroke") then
		uiStroke.Enabled = flag
		uiStroke.Thickness = p * 3 + 2
	else
		uiStroke.Visible = flag
		uiStroke.ImageTransparency = (1 - p) * 0.55
	end
end

local function setDim(root, flag: boolean) -- 2 equivalent calls inferred from this helper
	if PixelUi.on() then
		root.ImageTransparency = flag and 0.55 or 0.2
	else
		root.BackgroundTransparency = flag and 0.55 or 0.2
	end
end

local function costumeId(data) -- 5 equivalent calls inferred from this helper
	return data.wing or data.hat or data.extra or data.effect
end

local function costumeName(data) -- 1 equivalent call inferred from this helper
	local v12 = costumeId(data) -- inferred equivalent call
	local v13 = v12 and (Looks.EXTRAS[v12] or Looks.item(v12))

	if v13 and v13.name then
		return v13.name
	end

	return if data.wing then "Wings" else "a special item"
end

local v12 = { fx_gold_stars = "goldStars" }

local function effectIcon(data)
	local v13 = data and costumeId(data) -- inferred equivalent call
	return iconOr(v13 and v12[v13] or "fxStar", iconOr("fxStar", "wardrobe")) -- inferred equivalent call
end

local function costumeArt(reward) -- 1 equivalent call inferred from this helper
	local v13 = costumeId(reward) or "" -- inferred equivalent call

	if reward.hat then
		return `char_hat_{v13}`
	end

	return `char_extra_{v13}`
end

local freeCrateSwapMoney = Season.freeCrateSwapMoney or Season.crateSwapMoney

local function slotLook(reward, flag: boolean)
	local eggs = Stars.eggsOf(reward)

	if eggs > 0 then
		return "egg", `x{eggs}`
	end

	if reward.crates then
		if not flag then
			return "crate", `x{reward.crates}`
		end

		local v13 = "money"
		local v14 = freeCrateSwapMoney * reward.crates + (reward.money or 0)

		if not (v14 >= 1000) then
			return v13, (tostring(v14))
		end

		local v15 = math.floor(v14 / 100) / 10

		if v15 == math.floor(v15) then
			return v13, `{math.floor(v15)}K`
		end

		return v13, `{v15}K`
	else
		if reward.boosts and not reward.money then
			return "diamondBoost", `x{reward.boosts}`
		end

		if reward.revives and not reward.money then
			return "reviveTicket", `x{reward.revives}`
		end

		local v13 = "money"
		local money = reward.money or 0

		if not (money >= 1000) then
			return v13, (tostring(money))
		end

		local v14 = math.floor(money / 100) / 10

		if v14 == math.floor(v14) then
			return v13, `{math.floor(v14)}K`
		end

		return v13, `{v14}K`
	end
end

local function rewardText(reward, flag: boolean)
	if costumeId(reward) then -- inferred equivalent call
		return costumeName(reward) -- inferred equivalent call
	else
		local v13 = {}
		local money = reward.money or 0

		if reward.crates and flag then
			money += freeCrateSwapMoney * reward.crates
		end

		if money > 0 then
			table.insert(v13, `{withCommas(money)} money`)
		end

		if reward.boosts then
			table.insert(v13, reward.boosts == 1 and "1 Diamond Boost" or `{reward.boosts} Diamond Boosts`)
		end

		if reward.revives then
			table.insert(v13, reward.revives == 1 and "1 Revive Ticket" or `{reward.revives} Revive Tickets`)
		end

		if reward.crates and not flag then
			table.insert(v13, reward.crates == 1 and "1 Crate" or `{reward.crates} Crates`)
		end

		local eggs = Stars.eggsOf(reward)

		if eggs > 0 then
			table.insert(v13, eggs == 1 and "1 Camp Egg" or `{eggs} Camp Eggs`)
		end

		return table.concat(v13, " + ")
	end
end

local function timeLeft(p: number) -- 2 equivalent calls inferred from this helper
	local v13 = math.max(0, p)
	local v14 = v13 // 86400
	local v15 = v13 % 86400 // 3600
	local v16 = v13 % 3600 // 60

	if v14 >= 1 then
		return `{v14}d {v15}h`
	end

	if v15 >= 1 then
		return `{v15}h {v16}m`
	end

	return `{math.max(1, v16)}m`
end

local function questsOf(p, p2: string) -- 2 equivalent calls inferred from this helper
	local selected = if p2 == "Daily" then p.daily else p.weekly

	if p2 == "Daily" then
		return selected, Daily.questById
	end

	return selected, Weekly.questById
end

local function starsView(p) -- 7 equivalent calls inferred from this helper
	return Stars.view(p and p.stars or {})
end

local function readyCount(p, p2: string)
	if not p then
		return 0
	end

	if p2 == "Board" then
		local v13 = starsView(p) -- inferred equivalent call
		return v13.ready + (v13.repeatsReady > 0 and 1 or 0)
	end

	if p2 == "Achievements" then
		local count = 0

		for _, row in Achievements.view(p).rows do
			if row.ready > 0 then
				count += 1
			end
		end

		return count
	else
		local v13, v14 = questsOf(p, p2) -- inferred equivalent call

		if not (v13 and v13.quests) then
			return 0
		end

		local count = 0

		for _, quest in v13.quests do
			local v15 = v14[quest.id]

			if not v15 or quest.claimed or not (quest.progress >= v15.goal) then
				continue
			end

			count += 1
		end

		return count
	end
end

local QuestsWindow = {}
QuestsWindow.__index = QuestsWindow

function QuestsWindow.new(p, lobbyView)
	local object = setmetatable({}, QuestsWindow)
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.request = Net.get("Request")
	object.time = 0
	object.clock = 0
	object.tab = "Daily"
	object.pending = {}
	object.achBottom = achBottom
	object.shop = ShopParts.window(p, {
		Name = "Quests",
		Title = "Quests",
		Icon = "missions",
		Size = vector2,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	StoreCards.styleWindow(object.shop, vector2)
	object.built = false
	return object
end

function QuestsWindow:build()
	if self.built then
		return
	end

	self.built = true
	local lobbyView = self.lobbyView
	local body = self.shop.body

	if PixelUi.on() then
		StoreCards.pixelPattern({
			ImageColor3 = Color3.fromRGB(170, 150, 255),
			ImageTransparency = 0.95,
			Parent = body
		})
	end

	self.tabViews = {}
	self.pages = {}
	self.tabs = table.clone(v10)

	if HolidayTab.dataOf(self.profile) then
		table.insert(self.tabs, 1, v8)
	end

	local firstWeek = lobbyView.menus.FirstWeek

	if firstWeek and typeof(self.profile) == "table" and typeof(self.profile.firstWeek) == "table" then
		table.insert(self.tabs, 1, v9)
	end

	self.tabW = #self.tabs >= 5 and 176 or #self.tabs >= 4 and 222 or vector2_2.X

	for k, tab in self.tabs do
		self.tabViews[tab.id] = self:createTab(body, tab, k)
		self.pages[tab.id] = Create("Frame", {
			Name = tab.id,
			Position = UDim2.fromOffset(0, 216),
			Size = UDim2.new(1, 0, 1, -216),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = body
		})
	end

	self.timerTop = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 10),
		Size = UDim2.fromOffset(260, 28),
		FontFace = font.medium,
		TextSize = 24,
		Fit = 14,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = body
	})

	self.timerValue = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 38),
		Size = UDim2.fromOffset(260, 32),
		FontFace = font.display,
		TextSize = 28,
		Fit = 14,
		Outline = 1.5,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = body
	})

	self.board = self:buildBoard(body)
	self.views = {}

	for _, v13 in { "Daily", "Weekly" } do
		self.views[v13] = self:buildQuestPage(self.pages[v13], v13)
	end

	self.achievements = AchievementsWindow.new(self.pages.Achievements, lobbyView, self)

	local list = self.achievements.list
	list.ScrollBarThickness = 14
	list.ScrollBarImageColor3 = color6
	list.ScrollBarImageTransparency = 0.15

	self.achClaimAll = self:createClaimAll(self.pages.Achievements, "Achievements")
	self.achievements:setProfile(self.profile)

	if self.pages.Holiday then
		self.views.Holiday = self:buildHolidayPage(body, self.pages.Holiday)
	end

	if self.pages.Week then
		self.week = {
			menu = firstWeek,
			columns = Create("Frame", {
				Name = "WeekColumns",
				Position = UDim2.fromOffset(20, 72),
				Size = UDim2.fromOffset(v, v6),
				BackgroundTransparency = 1,
				Visible = false,
				Parent = body
			}),
			opens = nil
		}
	end
end

function QuestsWindow:refreshWeek()
	local week = self.week

	if not week then
		return
	end

	local menu = week.menu
	local columns = week.columns
	local function fn()
		if self:isOpen() and self.tab == "Week" then
			self:refreshWeek()
		end
	end

	local v13

	if self.profile then
		v13 = self.profile.firstWeek or false
	else
		v13 = false
	end

	week.opens = menu:drawColumns(columns, v, v6, fn, v13)
end

function QuestsWindow:removeWeekTab()
	if not (self.tabViews and self.tabViews.Week) then
		return
	end

	self.tabViews.Week.root:Destroy()
	self.tabViews.Week = nil

	if self.pages.Week then
		self.pages.Week:Destroy()
		self.pages.Week = nil
	end

	if self.week then
		self.week.columns:Destroy()
		self.week = nil
	end

	for k, tab in self.tabs do
		if tab.id == "Week" then
			table.remove(self.tabs, k)
			break
		end
	end

	for k, tab in self.tabs do
		local tabView = self.tabViews[tab.id]

		if tabView then
			tabView.root.Position = UDim2.fromOffset(
				20 + (k - 1) * (self.tabW + 12) + self.tabW / 2,
				10 + vector2_2.Y / 2
			)
		end
	end

	if self.tab == "Week" then
		self:selectTab("Daily")
	end
end

function QuestsWindow:buildHolidayPage(parent, parent2)
	local holidayPage = { tab = "Holiday", holiday = true }
	local inset = Kit.inset({
		Name = "HolidayHeader",
		Position = UDim2.fromOffset(20, 72),
		Size = UDim2.fromOffset(v, 138),
		Visible = false,
		Parent = parent
	})

	local icon = Kit.icon(iconOr("gingerbread", "star"), { -- inferred equivalent call
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(64, 64),
		Parent = inset
	})

	if not Kit.hasIcon("gingerbread") then
		icon.ImageColor3 = color7
	end

	Kit.label({
		Position = UDim2.fromOffset(100, 18),
		Size = UDim2.fromOffset(v - 100 - 20, 40),
		FontFace = font.heavy,
		Text = "Earn Gingerbread every day!",
		TextSize = 30,
		Fit = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inset
	})

	holidayPage.note = Kit.label({
		Position = UDim2.fromOffset(100, 64),
		Size = UDim2.fromOffset(v - 100 - 20, 56),
		FontFace = font.medium,
		Text = "",
		TextSize = 26,
		Fit = 16,
		TextWrapped = true,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = inset
	})

	Create("Frame", {
		Name = "Red",
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(0, 6, 1, -6),
		BackgroundColor3 = HolidayDeco.RED,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = inset
	})

	holidayPage.header = inset
	local v13 = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.fromOffset(v, v7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 14,
		ScrollBarImageColor3 = color6,
		ScrollBarImageTransparency = 0.15,
		Parent = parent2
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 16)
		})
	})

	holidayPage.list = v13
	local function title(layoutOrder: number, text: string)
		return Kit.label({
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 36),
			FontFace = font.display,
			Text = text,
			TextSize = 28,
			Fit = 16,
			TextColor3 = color5,
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 1.5,
			Parent = v13
		})
	end

	holidayPage.todayTitle = title(0, "GINGERBREAD MISSIONS")

	holidayPage.dayRow = Kit.inlineRow({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.55, 1),
		TextSize = 24,
		MinSize = 12,
		Align = "right",
		Parent = holidayPage.todayTitle
	})

	holidayPage.onceTitle = title(300, "EVENT MISSIONS")
	holidayPage.rows = {}

	for i = 1, 8 do
		local row = self:createRow(v13, "Holiday", i)

		local imageLabel = row.chip:FindFirstChildWhichIsA("ImageLabel")

		if imageLabel then
			Kit.setIcon(imageLabel, iconOr("gingerbread", "star")) -- inferred equivalent call

			if not Kit.hasIcon("gingerbread") then
				imageLabel.ImageColor3 = color7
			end
		end

		row.stars.TextColor3 = color7

		if i > 3 then
			local v14 = Create("Frame", {
				Name = "StepPips",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0, 38, 1, -3),
				Size = UDim2.fromOffset(40, 8),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 4,
				Parent = row.root
			}, { Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 4)
				}) })

			row.pips = {}

			for j = 1, 3 do
				row.pips[j] = Create("Frame", {
					Size = UDim2.fromOffset(8, 8),
					BackgroundColor3 = color5,
					BorderSizePixel = 0,
					LayoutOrder = j,
					ZIndex = 4,
					Parent = v14
				}, { Create("UIStroke", { Color = color.panelEdge, Thickness = 1.5 }) })
			end

			row.pipRoot = v14
		end

		if i <= 3 then
			row.swap = Kit.button({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -(12 + vector2_5.X + 16 + vector2_6.X + 10), 0.5, -2),
				Size = UDim2.fromOffset(52, 48),
				Kind = "secondary",
				Icon = "retry",
				IconSize = 30,
				Visible = false,
				OnClick = function()
					self:rerollHoliday(i)
				end,
				Parent = row.root
			})

			row.text.Size -= UDim2.fromOffset(60, 0)
			row.bar.root.Size -= UDim2.fromOffset(60, 0)
			row.progress.Position -= UDim2.fromOffset(60, 0)
		end

		holidayPage.rows[i] = row
	end

	holidayPage.claimAll = self:createClaimAll(parent2, "Holiday")
	return holidayPage
end

function QuestsWindow:holidayQuest(p: number)
	local data = HolidayTab.dataOf(self.profile)
	local quests = data and data.quests

	if not quests then
		return nil, nil, nil
	end

	if p <= 3 then
		return (quests.daily or {})[p], "daily", p
	end

	return (quests.once or {})[p - 3], "once", p - 3
end

function QuestsWindow:rerollHoliday(p: number)
	local formatted = `HolidaySwap{p}`

	if self:isPending(formatted) then
		return
	end

	self.pending[formatted] = os.clock()
	self.request:FireServer("HolidayReroll", p)
	self:refresh()
end

function QuestsWindow:refreshHolidayRows(data)
	local v13 = HolidayTab.dataOf(self.profile) or {}
	local quests = v13.quests or {}
	setText(data.note, "Spend it at the Holiday Shop by the sleigh. Today's quests reset daily, event quests stay.") -- inferred equivalent call
	data.dayRow.set(HolidayTab.dayParts(v13) or {})
	local count = 0

	for k, row in data.rows do
		local holidayQuest, v14 = self:holidayQuest(k)
		row.root.Visible = holidayQuest ~= nil

		if not holidayQuest then
			continue
		end

		local v15 = math.max(1, holidayQuest.goal or 1)
		local progress = holidayQuest.progress or 0
		local v16 = math.min(progress, v15)
		local v17 = v15 <= progress
		local v18 = self:isPending(`Holiday{k}`) or self:isPending("AllHoliday")
		local ready = v17 and not (holidayQuest.claimed or v18)

		if v17 and not holidayQuest.claimed then
			count += 1
		end

		local v19 = v14 == "daily" and 0 or 300
		local root = row.root
		local v20

		if v17 and not holidayQuest.claimed then
			v20 = k
		elseif holidayQuest.claimed then
			v20 = 200 + k
		else
			v20 = math.floor((1 - v16 / v15) * 90) + 100
		end

		root.LayoutOrder = v19 + v20

		setDim(row.root, holidayQuest.claimed == true) -- inferred equivalent call
		local setIcon = Kit.setIcon
		local icon = row.icon
		local v21 = v11[holidayQuest.stat or ""] or "missions"
		setIcon(icon, not Kit.hasIcon(v21) and "missions" or v21)
		row.icon.ImageTransparency = holidayQuest.claimed and 0.45 or 0
		setText(row.text, holidayQuest.text or holidayQuest.id or "") -- inferred equivalent call
		local text = row.text
		local textColor

		if holidayQuest.claimed then
			textColor = color.textDim
		else
			textColor = color.text
		end

		text.TextColor3 = textColor
		row.bar.root.Visible = not holidayQuest.claimed
		local set = row.bar.set
		local v22 = math.clamp(v16 / v15, 0, 1)
		local v23 = if v17 then color.clear else color.wave
		set(v22, v23)
		row.progress.Visible = not holidayQuest.claimed
		setText(row.progress, `{withCommas(v16)}/{withCommas(v15)}`) -- inferred equivalent call
		local v24

		if (holidayQuest.crate or 0) > 0 then
			v24 = (holidayQuest.tokens or 0) <= 0
		else
			v24 = false
		end

		if v24 then
			local v25 = Crates.series[holidayQuest.crateSeries or "Holiday"] or Crates.series.Holiday
			local setIcon2 = Kit.setIcon
			local chipIcon = row.chipIcon
			local icon2 = v25 and v25.icon
			setIcon2(chipIcon, not Kit.hasIcon(icon2) and "crate" or icon2)
			row.chipIcon.ImageColor3 = Color3.new(1, 1, 1)
			setText(row.stars, `×{holidayQuest.crate}`) -- inferred equivalent call
		else
			HolidayDeco.tokenIcon(row.chipIcon)
			setText(row.stars, `+{holidayQuest.tokens or 0}`) -- inferred equivalent call
		end

		local stars = row.stars
		local textColor2

		if holidayQuest.claimed then
			textColor2 = color.textDim
		else
			textColor2 = if v24 then color.text else color7
		end

		stars.TextColor3 = textColor2
		row.done.Visible = holidayQuest.claimed == true

		if row.pipRoot then
			local steps = tonumber(holidayQuest.steps) or 0
			local step = tonumber(holidayQuest.step) or 0
			row.pipRoot.Visible = steps > 1

			for k2, pip in row.pips do
				pip.Visible = k2 <= steps
				local v25

				if k2 < step then
					v25 = true
				elseif k2 == step then
					v25 = holidayQuest.claimed == true
				else
					v25 = false
				end

				local backgroundColor

				if v25 then
					backgroundColor = color5
				elseif k2 == step then
					backgroundColor = color.text
				else
					backgroundColor = Color3.fromRGB(60, 64, 90)
				end

				pip.BackgroundColor3 = backgroundColor
			end
		end

		row.button.root.Visible = v17 and not holidayQuest.claimed
		row.button.setText(v18 and "..." or "Claim")
		row.button.setEnabled(ready)
		Kit.redDot(row.button.root, ready)
		row.ready = ready
		setRing(row.edge, ready, 1) -- inferred equivalent call

		if not row.swap then
			continue
		end

		local root2 = row.swap.root
		local visible = not (v17 or holidayQuest.claimed)

		if visible then
			if (quests.rerolls or 0) > 0 then
				visible = not self:isPending(`HolidaySwap{k}`)
			else
				visible = false
			end
		end

		root2.Visible = visible
	end

	self:setClaimAll(data.claimAll, count >= 1, "AllHoliday")
end

function QuestsWindow:createTab(parent, data, p: number)
	local v13 = StoreCards.THEMES[data.theme]
	local v14 = PixelUi.on()
	local v15 = Create("TextButton", {
		Name = data.id .. "Tab",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(20 + (p - 1) * (self.tabW + 12) + self.tabW / 2, 10 + vector2_2.Y / 2),
		Size = UDim2.fromOffset(self.tabW, vector2_2.Y),
		BackgroundColor3 = color2,
		BackgroundTransparency = v14 and 1 or 0,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = parent
	})
	local v16, v17

	if v14 then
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

	if v14 then
		v18 = StoreCards.pixelTab(v15, v13)
	else
		v18 = nil
	end

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, vector2_2.Y),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = v15
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local icon = data.icon
	local baseIcon = not Kit.hasIcon(icon) and "star" or icon

	local icon2 = Kit.icon(baseIcon, {
		Size = UDim2.fromOffset(36, 36),
		LayoutOrder = 1,
		Parent = parent2
	})
	local text = StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = data.text,
		LayoutOrder = 2,
		Parent = parent2
	}, 30)

	StoreCards.fitTabText(v15, icon2, text, 30)

	text.AutomaticSize = Enum.AutomaticSize.None
	text.Size = UDim2.fromOffset(1000, vector2_2.Y)
	local x = text.AbsoluteSize.X
	local v19

	if x > 0 then
		v19 = text.TextBounds.X / x * 1000
	else
		v19 = #data.text * 30 * 0.62
	end

	text.Size = UDim2.new(0, math.ceil(v19) + 14, 1, 0)
	Kit.fitText(text, 18)
	local tab = {
		root = v15,
		icon = icon2,
		baseIcon = baseIcon,
		active = false,
		hover = false
	}
	local function paint()
		if v18 then
			v18(tab.active, tab.hover)
		else
			local top = v13.top
			local bottom = v13.bottom

			if not tab.active then
				top = top:Lerp(color.panel, 0.55)
				bottom = bottom:Lerp(color.panel, 0.62)
			end

			if tab.hover then
				top = top:Lerp(color2, 0.15)
			end

			v16.Color = ColorSequence.new(top, bottom)
			local v20 = v17
			local color8 = if tab.active then color2 else color3
			v20.Color = color8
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

function QuestsWindow:createClaimAll(parent, p: string)
	return Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.fromOffset(vector2_4.X, vector2_4.Y),
		Kind = "primary",
		Text = "Claim All",
		TextSize = 30,
		OnClick = function()
			self:claimAll(p)
		end,
		Parent = parent
	})
end

function QuestsWindow:buildQuestPage(parent, tab: string)
	local questPage = { tab = tab }
	local list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.fromOffset(v, v7),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 14,
		ScrollBarImageColor3 = color6,
		ScrollBarImageTransparency = 0.15,
		Parent = parent
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 16)
		})
	})

	questPage.list = list
	questPage.rows = {}
	local v13

	if tab == "Daily" then
		v13 = #Daily.tiers
	else
		v13 = #Weekly.tiers * Weekly.perTier
	end

	for i = 1, v13 do
		questPage.rows[i] = self:createRow(list, tab, i)
	end

	questPage.claimAll = self:createClaimAll(parent, tab)
	return questPage
end

function QuestsWindow:addFades(parent, instance, p: string, color8: Color3?)
	local v13 = { 0.8, 0.55, 0.3 }
	local function edge(flag: boolean)
		local parent2 = Create("Frame", {
			BackgroundTransparency = 1,
			ZIndex = 8,
			Visible = false,
			Parent = parent
		})

		for k, backgroundTransparency in v13 do
			local v14

			if flag then
				v14 = (k - 1) * 10
			else
				v14 = (#v13 - k) * 10
			end

			local position

			if p == "Y" then
				position = UDim2.fromOffset(0, v14)
			else
				position = UDim2.fromOffset(v14, 0)
			end

			local size

			if p == "Y" then
				size = UDim2.new(1, 0, 0, 10)
			else
				size = UDim2.new(0, 10, 1, 0)
			end

			Create("Frame", {
				Position = position,
				Size = size,
				BackgroundColor3 = color8 or panel,
				BackgroundTransparency = backgroundTransparency,
				BorderSizePixel = 0,
				ZIndex = 8,
				Parent = parent2
			})
		end

		return parent2
	end

	local v14 = edge(false)
	local v15 = edge(true)
	local v16 = #v13 * 10
	local function place()
		local position = instance.Position
		local size = instance.Size
		local v17 = p == "Y" and 18 or 0

		if p == "Y" then
			v14.Position = position
			v14.Size = UDim2.new(size.X.Scale, size.X.Offset - v17, 0, v16)
			v15.Position = position + UDim2.new(0, 0, size.Y.Scale, size.Y.Offset - v16)
		else
			v14.Position = position
			v14.Size = UDim2.new(0, v16, size.Y.Scale, size.Y.Offset)
			v15.Position = position + UDim2.new(size.X.Scale, size.X.Offset - v16, 0, 0)
		end

		v15.Size = v14.Size
	end
	local function refresh() -- 1 equivalent call inferred from this helper
		local absoluteWindowSize = instance.AbsoluteWindowSize
		local absoluteCanvasSize = instance.AbsoluteCanvasSize
		local canvasPosition = instance.CanvasPosition

		if p == "Y" then
			v14.Visible = canvasPosition.Y > 2
			v15.Visible = canvasPosition.Y + absoluteWindowSize.Y < absoluteCanvasSize.Y - 2
		else
			v14.Visible = canvasPosition.X > 2
			v15.Visible = canvasPosition.X + absoluteWindowSize.X < absoluteCanvasSize.X - 2
		end
	end
	place()

	for _, propertyName in { "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize" } do
		table.insert(self.lobbyView.connections, instance:GetPropertyChangedSignal(propertyName):Connect(refresh))
	end

	table.insert(self.lobbyView.connections, instance:GetPropertyChangedSignal("Size"):Connect(function()
		place()
		refresh() -- inferred equivalent call
	end))

	return { refresh = refresh }
end

function QuestsWindow:buildBoard(parent)
	local inset = Kit.inset({
		Position = UDim2.fromOffset(20, 72),
		Size = UDim2.fromOffset(v, 138),
		Parent = parent
	})

	local snapIcon = Kit.snapIcon(Kit.icon("star", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(64, 64),
		Parent = inset
	}))

	local label = Kit.label({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 86, 0.5, 0),
		Size = UDim2.fromOffset(118, 64),
		FontFace = font.display,
		TextSize = 54,
		Fit = 28,
		TextColor3 = color5,
		Outline = 2.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inset
	})

	Create("UIScale", { Parent = label })

	local v13 = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(v2, 0),
		Size = UDim2.fromOffset(v3, 138),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(v4 * (#Stars.board + 1), 0),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Parent = inset
	})

	local centers = {}

	for i = 1, #Stars.board + 1 do
		centers[i] = v4 * (i - 0.5)
	end

	local v14 = centers[#Stars.board]
	local bar = Kit.bar({
		Position = UDim2.fromOffset(0, 88),
		Size = UDim2.fromOffset(v14, 16),
		Color = color4,
		Trail = false,
		Parent = v13
	})

	local slots = {}

	for i = 1, #Stars.board + 1 do
		local v15 = Stars.board[i]
		local v16

		if v15 == nil then
			v16 = false
		else
			v16 = v15.big == true
		end

		local v17 = i == #Stars.board and 82 or v16 and 74 or 56
		local inset2 = Kit.inset({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(centers[i], 82),
			Size = UDim2.fromOffset(v17, v17),
			BackgroundTransparency = 0.05,
			Parent = v13
		})
		local frame

		if v16 then
			frame = ring(inset2, color4)
		end

		local edge = ring(inset2)

		local icon2 = nil

		if v16 then
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -10, 1, -10),
				BackgroundColor3 = Color3.fromRGB(104, 94, 136),
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = inset2
			})
		end

		if v16 and v15 then
			local create = Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(v17 - 10, v17 - 10),
				BackgroundTransparency = 1,
				ZIndex = 2,
				Parent = inset2
			})

			if PixelUi.art(create, costumeArt(v15.reward)) then -- inferred equivalent call
				icon2 = Kit.snapIcon(create)
			else
				create:Destroy()
			end
		end

		local badge = nil

		if not icon2 then
			local snapIcon2 = Kit.snapIcon
			local icon = Kit.icon
			local v18

			if v16 then
				local reward = v15 and v15.reward
				local v19 = reward and costumeId(reward) -- inferred equivalent call
				v18 = v19 and v12[v19] or "fxStar"
				v18 = iconOr(v18, iconOr("fxStar", "wardrobe")) -- inferred equivalent call
			else
				v18 = "money"
			end

			icon2 = snapIcon2(icon(v18, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 4),
				Size = UDim2.fromOffset(v17 - 22, v17 - 22),
				ZIndex = 2,
				Parent = inset2
			}))
		end

		if not v16 then
			badge = Kit.label({
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, 2),
				Size = UDim2.new(1, 10, 0, 28),
				FontFace = font.display,
				TextSize = 26,
				Fit = 14,
				Outline = 2,
				ZIndex = 3,
				Parent = inset2
			})
		end

		local icon = Kit.icon("check", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 4, 0, -4),
			Size = UDim2.fromOffset(28, 28),
			ZIndex = 4,
			Visible = false,
			Parent = inset2
		})

		local label2 = Kit.label
		local v18 = {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(centers[i], 106),
			Size = UDim2.fromOffset(v4 - 6, 30),
			FontFace = font.display,
			Text = 0,
			TextSize = 26,
			Fit = 14,
			TextColor3 = 0,
			Outline = 1.5,
			Parent = 0
		}
		local text

		if v15 then
			text = tostring(v15.stars)
		else
			text = `Every {Stars.repeating.every}`
		end

		v18.Text = text

		v18.TextColor3 = color5

		v18.Parent = v13
		local starsLabel = label2(v18)

		Create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 6,
			Parent = inset2
		}).Activated:Connect(function()
			self:onSlot(i)
		end)
		slots[i] = {
			root = inset2,
			frame = frame,
			edge = edge,
			icon = icon2,
			badge = badge,
			check = icon,
			starsLabel = starsLabel
		}
	end

	local function arrow(p: number, p2: number)
		local button = Kit.button({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(p, 69),
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			Kind = "secondary",
			Icon = "play",
			IconSize = 26,
			Text = "",
			OnClick = function()
				self:scrollBoard(p2)
			end,
			Parent = inset
		})

		if p2 < 0 then
			Kit.flipIcon(button.icon or button.root:FindFirstChildWhichIsA("ImageLabel", true))
		end

		return button
	end

	local left = arrow(212, -1)
	local right = arrow(v - vector2_3.X - 4, 1)
	self:addFades(inset, v13, "X", color.inset)
	table.insert(self.lobbyView.connections, v13:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		self:refreshArrows()
	end))

	return {
		root = inset,
		star = snapIcon,
		count = label,
		scroll = v13,
		bar = bar,
		centers = centers,
		slots = slots,
		left = left,
		right = right
	}
end

function QuestsWindow:boardRatio()
	local scroll = self.board.scroll

	if scroll.AbsoluteSize.X > 0 then
		return scroll.AbsoluteSize.X / v3
	end

	return 1
end

function QuestsWindow:scrollTo(value: number, flag: boolean)
	local scroll = self.board.scroll
	local boardRatio = self:boardRatio()
	local v13 = math.max(0, v4 * (#Stars.board + 1) - v3)
	local vector2_7 = Vector2.new(math.clamp(value, 0, v13) * boardRatio, 0)

	if flag then
		TweenService:Create(scroll, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CanvasPosition = vector2_7
		}):Play()
	else
		scroll.CanvasPosition = vector2_7
	end
end

function QuestsWindow:scrollBoard(p: number)
	Sounds.play("UIClick")
	self:scrollTo(self.board.scroll.CanvasPosition.X / self:boardRatio() + p * v4 * 3, true)
end

function QuestsWindow:centerBoard()
	local v13 = starsView(self.profile) -- inferred equivalent call
	local v14 = #Stars.board + 1

	for k, slot in v13.slots do
		if slot == "ready" then
			v14 = k
			break
		end
	end

	if v14 == #Stars.board + 1 and v13.repeatsReady == 0 then
		for k, slot in v13.slots do
			if slot == "locked" then
				v14 = k
				break
			end
		end
	end

	self:scrollTo(self.board.centers[v14] - v3 / 2, false)
end

function QuestsWindow:refreshArrows()
	local board = self.board
	local scroll = board.scroll
	local x = scroll.CanvasPosition.X
	board.left.setEnabled(x > 2)
	board.right.setEnabled(x < scroll.AbsoluteCanvasSize.X - scroll.AbsoluteWindowSize.X - 2)
end

function QuestsWindow:createRow(parent, p: string, layoutOrder: number)
	local inset = Kit.inset({
		Size = UDim2.new(1, 0, 0, 66),
		LayoutOrder = layoutOrder,
		Parent = parent
	})
	local edge = ring(inset)

	local v13 = 12 + vector2_5.X + 16 + vector2_6.X + 10

	local snapIcon = Kit.snapIcon(Kit.icon("missions", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(52, 52),
		Parent = inset
	}))

	local label = Kit.label({
		Position = UDim2.fromOffset(78, 1),
		Size = UDim2.new(1, -(78 + v13 + 4), 0, 38),
		FontFace = font.heavy,
		TextSize = 30,
		Fit = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inset
	})

	local bar = Kit.bar({
		Position = UDim2.fromOffset(78, 42),
		Size = UDim2.new(1, -(78 + v13 + 120 + 8), 0, 14),
		Color = color.wave,
		Trail = false,
		Parent = inset
	})

	local label2 = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -v13, 0, 34),
		Size = UDim2.fromOffset(120, 30),
		FontFace = font.bold,
		TextSize = 26,
		Fit = 14,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inset
	})

	local inset2 = Kit.inset({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(12 + vector2_5.X + 16), 0.5, 0),
		Size = UDim2.fromOffset(vector2_6.X, vector2_6.Y),
		Parent = inset
	})

	local icon = Kit.icon("star", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		Parent = inset2
	})

	Kit.snapIcon(icon)
	return {
		root = inset,
		edge = edge,
		icon = snapIcon,
		text = label,
		bar = bar,
		progress = label2,
		chip = inset2,
		chipIcon = icon,
		stars = Kit.label({
			Position = UDim2.fromOffset(46, 0),
			Size = UDim2.new(1, -52, 1, 0),
			FontFace = font.display,
			TextSize = 28,
			Fit = 16,
			Outline = 1.5,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = inset2
		}),
		done = Kit.icon("check", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -(12 + vector2_5.X / 2), 0.5, 0),
			Size = UDim2.fromOffset(44, 44),
			Visible = false,
			Parent = inset
		}),
		button = Kit.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, -2),
			Size = UDim2.fromOffset(vector2_5.X, vector2_5.Y),
			Kind = "primary",
			Text = "Claim",
			TextSize = 30,
			Visible = false,
			OnClick = function()
				self:claim(p, layoutOrder)
			end,
			Parent = inset
		})
	}
end

function QuestsWindow:refreshWallet()
	local money = self.shop.money
	local profile = self.profile

	if not (money and profile) then
		return
	end

	local v13

	if self.tab == "Holiday" then
		v13 = HolidayTab.dataOf(profile)
	end

	if v13 then
		HolidayDeco.tokenIcon(money.icon)
		money.label.Text = withCommas(v13.tokens or 0)
		money.label.TextColor3 = HolidayDeco.TOKEN_COLOR
	else
		Kit.setIcon(money.icon, "money")
		money.icon.ImageColor3 = Color3.new(1, 1, 1)
		money.label.Text = withCommas(profile.money or 0)
		money.label.TextColor3 = Style.color.money
	end
end

function QuestsWindow:selectTab(tab: string)
	self.tab = tab
	self:refreshWallet()

	for k, tabView in self.tabViews do
		tabView.setActive(k == tab)
		self.pages[k].Visible = k == tab
	end

	if tab == "Achievements" then
		self.achievements:open()
	end

	if self.views.Holiday then
		self.views.Holiday.header.Visible = tab == "Holiday"
	end

	local root = self.board.root
	root.Visible = tab ~= "Holiday" and tab ~= "Week"

	if self.week then
		self.week.columns.Visible = tab == "Week"
	end

	local view = self.views[tab]

	if view then
		view.list.CanvasPosition = Vector2.zero
	end

	self:refresh()
end

function QuestsWindow:isPending(p: string): boolean
	local v13 = self.pending[p]
	return v13 ~= nil and os.clock() - v13 < 4
end

function QuestsWindow:claim(p: string, p2: number)
	local formatted = `{p}{p2}`

	if self:isPending(formatted) then
		return
	end

	self.pending[formatted] = os.clock()
	local row = self.views[p].rows[p2]
	self.flyFrom = row.button.root.AbsolutePosition + row.button.root.AbsoluteSize / 2

	if p == "Holiday" then
		local _, kind, v13 = self:holidayQuest(p2)
		self.flyFrom = nil
		self.request:FireServer("HolidayQuest", { kind = kind, index = v13 })
		self:refresh()
	else
		self.request:FireServer(p == "Daily" and "QuestClaim" or "WeeklyClaim", p2)
		self:refresh()
	end
end

function QuestsWindow:claimAll(p: string)
	local formatted = `All{p}`

	if self:isPending(formatted) then
		return
	end

	self.pending[formatted] = os.clock()
	local v13

	if p == "Achievements" then
		v13 = self.achClaimAll
	else
		v13 = self.views[p].claimAll
	end

	self.flyFrom = v13.root.AbsolutePosition + v13.root.AbsoluteSize / 2

	if p == "Holiday" then
		self.flyFrom = nil
		self.request:FireServer("HolidayQuest", { kind = "all" })
	else
		self.request:FireServer("QuestClaimAll", p)
	end

	self:refresh()
end

function QuestsWindow:onSlot(p: number)
	local profile = self.profile
	local v13 = starsView(profile) -- inferred equivalent call
	local v14 = profile and profile.stars and profile.stars.swapCrates == true
	local repeating = Stars.repeating

	if #Stars.board < p then
		if v13.repeatsReady > 0 then
			if self:isPending("Repeat") then
				return
			end

			self.pending.Repeat = os.clock()
			self.request:FireServer("StarRepeat")
			self:refresh()
		else
			Sounds.play("UIClick")
			self.lobbyView.toast:show(
				`After {Stars.lastStars()} stars, every {repeating.every} more: {withCommas(repeating.money)} money (a crate every {repeating.every * repeating.crateEvery})`,
				color.textDim
			)
		end
	else
		local v15 = Stars.board[p]
		local slot = v13.slots[p]

		if slot == "ready" then
			local formatted = `Bar{p}`

			if self:isPending(formatted) then
				return
			end

			self.pending[formatted] = os.clock()
			self.request:FireServer("StarBar", p)
			self:refresh()
		else
			Sounds.play("UIClick")
			local v16 = rewardText(v15.reward, v14)

			if slot == "got" then
				self.lobbyView.toast:show(`Got it! {v15.stars} stars: {v16}`, color.textDim)
				return
			end

			local v17 = v15.stars - v13.total
			self.lobbyView.toast:show(`{v17} more {v17 == 1 and "star" or "stars"}: {v16}`, color.textDim)
		end
	end
end

function QuestsWindow:refresh()
	local profile = self.profile

	if not profile then
		return
	end

	self:refreshWallet()
	local v13

	if profile then
		local v14 = starsView(profile) -- inferred equivalent call
		v13 = v14.ready + (v14.repeatsReady > 0 and 1 or 0)
	else
		v13 = 0
	end

	for _, v14 in { "Daily", "Weekly", "Achievements" } do
		Kit.redDot(self.tabViews[v14].root, readyCount(profile, v14) + v13 > 0)
	end

	if self.tabViews.Holiday then
		Kit.redDot(self.tabViews.Holiday.root, HolidayTab.questsReady(profile) > 0)
	end

	if self.tabViews.Week then
		Kit.redDot(self.tabViews.Week.root, FirstWeekWindow.hasReward(profile))
	end

	if self.tab == "Week" then
		self:refreshWeek()
	end

	self:refreshBoard()
	local view = self.views[self.tab]

	if view and view.holiday then
		self:refreshHolidayRows(view)
	elseif view then
		self:refreshRows(view)
	elseif self.tab == "Achievements" then
		local count

		if profile then
			count = 0

			for _, row in Achievements.view(profile).rows do
				if row.ready > 0 then
					count += 1
				end
			end
		else
			count = 0
		end

		local v14 = count + v13

		self:setClaimAll(self.achClaimAll, v14 >= 1, "AllAchievements")
	end

	self:refreshClock()
end

function QuestsWindow:refreshBoard()
	local board = self.board
	local profile = self.profile
	local v13 = starsView(profile) -- inferred equivalent call
	local v14

	if profile.stars == nil then
		v14 = false
	else
		v14 = profile.stars.swapCrates == true
	end

	local total = v13.total
	setText(board.count, withCommas(total)) -- inferred equivalent call
	local v15 = 0
	local v16 = 0
	local v17 = 0

	for k, v18 in Stars.board do
		v17 = board.centers[k]

		if v18.stars <= total then
			v16 = v18.stars
			v15 = v17
		else
			v17 = v15 + (v17 - v15) * math.max(0, total - v16) / (v18.stars - v16)
			break
		end
	end

	board.bar.set((math.clamp(v17 / board.centers[#Stars.board], 0, 1)))

	for k, slot in board.slots do
		local v18 = Stars.board[k]
		local v19, ready

		if v18 then
			v19 = v13.slots[k]

			if v19 == "ready" then
				ready = not self:isPending(`Bar{k}`)
			else
				ready = false
			end

			if slot.badge then
				local v20, text = slotLook(v18.reward, v14)

				if v20 == "egg" then
					PetArt.paintEgg(slot.icon, "Camp", false)
				else
					Kit.setIcon(slot.icon, v20)
				end

				setText(slot.badge, text) -- inferred equivalent call
			end
		else
			if v13.repeatsReady > 0 then
				ready = not self:isPending("Repeat")
			else
				ready = false
			end

			v19 = v13.repeatsReady > 0 and "ready" or "locked"
			Kit.setIcon(slot.icon, "money")

			local badge = slot.badge
			local v20

			if v13.repeatsReady > 0 then
				v20 = `x{v13.repeatsReady}`
			else
				v20 = short(Stars.repeating.money) -- inferred equivalent call
			end

			setText(badge, v20) -- inferred equivalent call
		end

		slot.ready = ready
		slot.check.Visible = v19 == "got"

		if PixelUi.on() then
			slot.root.ImageTransparency = v19 == "got" and 0.55 or 0.05
		else
			slot.root.BackgroundTransparency = v19 == "got" and 0.55 or 0.05
		end

		slot.icon.ImageTransparency = v19 == "got" and 0.5 or v19 == "locked" and 0.35 or 0
		Kit.redDot(slot.root, ready)
		setRing(slot.edge, ready, 1) -- inferred equivalent call

		if not slot.frame then
			continue
		end

		if slot.frame:IsA("UIStroke") then
			slot.frame.Enabled = not ready
		else
			slot.frame.Visible = not ready
		end
	end

	self:refreshArrows()
end

function QuestsWindow:refreshRows(data)
	local profile = self.profile
	local tab = data.tab
	local v13, v14 = questsOf(profile, tab) -- inferred equivalent call
	local v15 = not (v13 and v13.quests) and {} or v13.quests
	local count = 0

	for k, row in data.rows do
		local v16 = v15[k]
		local v17 = v16 and v14[v16.id]
		row.root.Visible = v17 ~= nil

		if not v17 then
			continue
		end

		local goal = v17.goal
		local v18 = math.min(v16.progress, goal)
		local v19 = goal <= v16.progress
		local v20 = self:isPending(`{tab}{k}`) or self:isPending(`All{tab}`)
		local ready = v19 and not (v16.claimed or v20)

		if v19 and not v16.claimed then
			count += 1
		end

		local root = row.root

		if not v19 or v16.claimed then
			if v16.claimed then
				k = 200 + k
			else
				k = math.floor((1 - v18 / goal) * 90) + 100
			end
		end

		root.LayoutOrder = k

		setDim(row.root, v16.claimed) -- inferred equivalent call
		local setIcon = Kit.setIcon
		local icon = row.icon
		local v21 = v11[v17.stat] or "missions"
		setIcon(icon, not Kit.hasIcon(v21) and "missions" or v21)
		row.icon.ImageTransparency = v16.claimed and 0.45 or 0
		setText(row.text, v17.text) -- inferred equivalent call
		local text = row.text
		local textColor

		if v16.claimed then
			textColor = color.textDim
		else
			textColor = color.text
		end

		text.TextColor3 = textColor
		row.bar.root.Visible = not v16.claimed
		local set = row.bar.set
		local v22 = math.clamp(v18 / goal, 0, 1)
		local v23 = if v19 then color.clear else color.wave
		set(v22, v23)
		row.progress.Visible = not v16.claimed
		setText(row.progress, `{withCommas(v18)}/{withCommas(goal)}`) -- inferred equivalent call
		setText(row.stars, `+{v17.stars}`) -- inferred equivalent call
		local stars = row.stars
		local textColor2 = if v16.claimed then color.textDim else color2
		stars.TextColor3 = textColor2
		row.done.Visible = v16.claimed
		row.button.root.Visible = v19 and not v16.claimed
		row.button.setText(v20 and "..." or "Claim")
		row.button.setEnabled(ready)
		Kit.redDot(row.button.root, ready)
		row.ready = ready
		setRing(row.edge, ready, 1) -- inferred equivalent call
	end

	local v16

	if profile then
		local v17 = starsView(profile) -- inferred equivalent call
		v16 = v17.ready + (v17.repeatsReady > 0 and 1 or 0)
	else
		v16 = 0
	end

	local v17 = count + v16

	self:setClaimAll(data.claimAll, v17 >= 1, `All{tab}`)
end

function QuestsWindow:setClaimAll(p, flag: boolean, p2: string)
	local v13 = flag and not self:isPending(p2)
	p.setEnabled(v13)
	Kit.redDot(p.root, v13)
end

function QuestsWindow:refreshClock()
	local now = Daily.now()
	local tab = self.tab

	if tab == "Daily" or tab == "Holiday" then
		setText(self.timerTop, "New quests in") -- inferred equivalent call
		setText(self.timerValue, timeLeft((Daily.today() + 1) * Daily.DAY_SECONDS - now)) -- inferred equivalent call
	elseif tab == "Week" then
		local firstWeek = self.profile and self.profile.firstWeek
		local week = self.week

		if typeof(firstWeek) == "table" and week then
			local count = 0

			for i = 1, 7 do
				local dayCount, v13 = FirstWeekWindow.dayCount(firstWeek, i)

				if v13 > 0 and v13 <= dayCount then
					count += 1
				end
			end

			setText(self.timerTop, "7-Day Quest") -- inferred equivalent call
			setText(self.timerValue, `{count} of 7 days done`) -- inferred equivalent call
			week.menu:tickOpens(week.opens)
		else
			setText(self.timerTop, "") -- inferred equivalent call
			setText(self.timerValue, "") -- inferred equivalent call
		end
	elseif tab == "Weekly" then
		local weekly = self.profile and self.profile.weekly
		local v13

		if weekly and weekly.ends then
			v13 = weekly.ends
		else
			v13 = Weekly.weekEnds(Weekly.weekOf(now))
		end

		setText(self.timerTop, "New week in") -- inferred equivalent call
		setText(self.timerValue, timeLeft(v13 - now)) -- inferred equivalent call
	else
		setText(self.timerTop, "Earn stars to unlock") -- inferred equivalent call
		setText(self.timerValue, "WINGS!") -- inferred equivalent call
	end
end

function QuestsWindow:setProfile(profile)
	self.profile = profile
	table.clear(self.pending)

	if not self.built then
		return
	end

	self.achievements:setProfile(profile)

	if self.week and (typeof(profile) ~= "table" or typeof(profile.firstWeek) ~= "table") then
		self:removeWeekTab()
	end

	if self:isOpen() then
		self:refresh()
	end
end

function QuestsWindow:flyStar(vector2_7: Vector2)
	local body = self.shop.body
	local v13 = body.AbsoluteSize.X / vector2.X

	if v13 <= 0 then
		return
	end

	local star = self.board.star
	local v14 = star.AbsolutePosition + star.AbsoluteSize / 2
	local absolutePosition = body.AbsolutePosition
	local v15 = (vector2_7 - absolutePosition) / v13
	local v16 = (v14 - absolutePosition) / v13
	local icon = Kit.icon("star", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v15.X, v15.Y),
		Size = UDim2.fromOffset(48, 48),
		ZIndex = 30,
		Parent = body
	})

	local tween = TweenService:Create(icon, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.fromOffset(v16.X, v16.Y),
		Size = UDim2.fromOffset(30, 30)
	})

	tween.Completed:Connect(function()
		icon:Destroy()
		local uiScale = self.board.count:FindFirstChildOfClass("UIScale")

		if uiScale then
			uiScale.Scale = 1.3
			Kit.tween(uiScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	tween:Play()
end

function QuestsWindow:onClaimed(data)
	if typeof(data) ~= "table" then
		return
	end

	if typeof(data.text) == "string" and data.text ~= "" then
		self.lobbyView.toast:show(data.text, color.clear)
	end

	Sounds.play("RewardPop")

	if (data.stars or 0) + (data.achStars or 0) > 0 and self:isOpen() and self.flyFrom then
		self:flyStar(self.flyFrom)
	end

	self.flyFrom = nil
end

function QuestsWindow:onAchievementClaimed(p)
	if not self.built then
		AchievementsWindow.onClaimed({ lobbyView = self.lobbyView }, p)
		return
	end

	self.achievements:onClaimed(p)

	if (typeof(p) == "table" and p.list and #p.list or 0) > 0 and self:isOpen() then
		local body = self.shop.body
		self:flyStar(body.AbsolutePosition + body.AbsoluteSize * Vector2.new(0.75, 0.6))
	end
end

function QuestsWindow:update(p: number)
	self.time += p

	if not self:isOpen() then
		return
	end

	local v13 = math.sin(self.time * 5) * 0.5 + 0.5

	for _, slot in self.board.slots do
		if slot.ready then
			setRing(slot.edge, true, v13) -- inferred equivalent call
		end
	end

	local view = self.views[self.tab]

	if view then
		for _, row in view.rows do
			if row.ready then
				setRing(row.edge, true, v13) -- inferred equivalent call
			end
		end
	elseif self.tab == "Achievements" then
		self.achievements:update(p)
	end

	self.clock -= p

	if self.clock <= 0 then
		self.clock = 1
		self:refreshClock()
	end
end

function QuestsWindow:open(p: string?)
	self:build()
	local profile = self.profile

	if not (p and self.pages[p]) then
		if self.pages.Week and FirstWeekWindow.hasReward(profile) then
			p = "Week"
		elseif self.pages.Holiday and HolidayTab.questsReady(profile) > 0 then
			p = "Holiday"
		elseif readyCount(profile, "Daily") > 0 then
			p = "Daily"
		elseif readyCount(profile, "Weekly") > 0 then
			p = "Weekly"
		else
			local count

			if profile then
				count = 0

				for _, row in Achievements.view(profile).rows do
					if row.ready > 0 then
						count += 1
					end
				end
			else
				count = 0
			end

			if count > 0 then
				p = "Achievements"
			else
				p = "Daily"
			end
		end
	end

	self.shop.open()
	self:selectTab(p)
	self.request:FireServer("MenuOpened", `Quests:{p}`)
	self:centerBoard()
	task.delay(0.3, function()
		if self:isOpen() then
			self:centerBoard()
		end
	end)
end

function QuestsWindow.close(p)
	ShopParts.closeConfirms(p.shop.window.root)
	p.shop.close()
end

function QuestsWindow.isOpen(p)
	return p.shop.isOpen()
end

function QuestsWindow.hasReward(p): boolean
	if not p then
		return false
	end

	if FirstWeekWindow.hasReward(p) then
		return true
	end

	local v13 = readyCount(p, "Daily") + HolidayTab.questsReady(p) + readyCount(p, "Weekly")
	local count

	if p then
		count = 0

		for _, row in Achievements.view(p).rows do
			if row.ready > 0 then
				count += 1
			end
		end
	else
		count = 0
	end

	local v14 = v13 + count
	local v15

	if p then
		local v16 = starsView(p) -- inferred equivalent call
		v15 = v16.ready + (v16.repeatsReady > 0 and 1 or 0)
	else
		v15 = 0
	end

	return v14 + v15 > 0
end

return QuestsWindow