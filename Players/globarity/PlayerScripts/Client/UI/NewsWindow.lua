local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Cards = require(ReplicatedStorage.Shared.Defs.Cards)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Invite = require(ReplicatedStorage.Shared.Defs.Invite)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Missions = require(ReplicatedStorage.Shared.Defs.Missions)
local NewMobs = require(ReplicatedStorage.Shared.Defs.NewMobs)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local Merchant = require(ReplicatedStorage.Shared.Defs.Merchant)
local News = require(ReplicatedStorage.Shared.Defs.News)
local Net = require(ReplicatedStorage.Shared.Net)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local TodayMap = require(ReplicatedStorage.Shared.Defs.TodayMap)
local Ultimates = require(ReplicatedStorage.Shared.Defs.Ultimates)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local Towers = require(ReplicatedStorage.Shared.Defs.Towers)
local Character = require(script.Parent.Parent.Pixel.Character)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local ClassSelect = require(script.Parent.ClassSelect)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(14, 12, 20)
local color4 = Color3.fromRGB(255, 32, 32)
local color5 = Color3.fromRGB(20, 16, 32)
local vector2 = Vector2.new(920, 680)
local v = 20
local vector2_2 = Vector2.new(230, 48)
local v2 = 26
local v3 = 76

local v4 = vector2.X - v * 2 - 14
local v5 = math.floor(v4 * 290 / 962)
local v6 = 84
local v7 = 28
local v8 = 34
local textSize = 19
local vector2_3 = Vector2.new(240, 54)
local textSize2 = 16
local v9 = 22
local v10 = 28
local v11 = 32
local textSize3 = 21
local textSize4 = 16
local v12 = 26

local function useLayout(compact: boolean)
	if compact then
		vector2 = Vector2.new(1200, 440)
		v = 12
		vector2_2 = Vector2.new(280, 56)
		v2 = 16
		v3 = 14 + vector2_2.Y + 8
		v4 = vector2.X - v * 2 - 14
		v5 = 260
		v7 = 40
		v6 = v7 + 12 + 6 + 48 + 10
		v8 = 44
		textSize = 30
		vector2_3 = Vector2.new(340, 72)
		textSize2 = 30
		v9 = 30
		v10 = 40
		v11 = 48
		textSize3 = 30
		textSize4 = 30
		v12 = 36
	elseif Kit.isTouch() then
		textSize2 = 20
		textSize4 = 20
		textSize = 22
		v7 = 32
		v6 = 88
	end
end

local v13 = {
	{ id = "News", text = "News", icon = "news", theme = "orange" },
	{ id = "Notes", text = "Updates", icon = "patchNotes", theme = "cyan" }
}

local v14 = { Event = "purple", Notice = "gold", Update = "green" }

local NewsWindow = {}
NewsWindow.__index = NewsWindow

local function dimmed(color6: Color3, color7: Color3)
	return color6:Lerp(color.panel, 0.55), color7:Lerp(color.panel, 0.62)
end

local function requirementMet(requires)
	if type(requires) == "table" then
		for _, v15 in requires do
			if not requirementMet(v15) then
				return false
			end
		end

		return true
	else
		local localPlayer = Players.LocalPlayer
		local v15 = tonumber(string.match(requires or "", "^season:(%d+)$"))

		if requires == "season" or v15 then
			if not Season.available(localPlayer) then
				return false
			end

			local current, v16 = Season.current(workspace:GetServerTimeNow())
			return v16 == "active" and (v15 == nil or current.id == v15)
		end

		if requires == "pixel" then
			return PixelUi.on()
		elseif requires == "oldart" then
			return not PixelUi.on()
		elseif requires == "powerCards" then
			return Cards.isEnabled(RunService:IsStudio())
		elseif requires == "mastery" then
			return Mastery.isEnabled()
		elseif requires == "pets" then
			return Pets.on()
		elseif requires == "raid" then
			return Raid.on()
		elseif requires == "merchant" then
			return Merchant.on()
		elseif requires == "moon" then
			return Pets.moonOn()
		elseif requires == "book" then
			return Pets.bookOn()
		elseif requires == "brawler" then
			return Missions.on(Classes.Brawler)
		elseif requires == "overseer" then
			return Raid.overseerOn()
		elseif requires == "raidShell" then
			return Raid.on() and Raid.late.on and Raid.late.kraken.shell.on
		elseif requires == "raidFloor" then
			return Raid.overseerOn() and Raid.late.on and Raid.late.overseer.floor.on
		elseif requires == "raidLate" then
			return Raid.late.on
		elseif requires == "ult" then
			return Ultimates.on()
		elseif requires == "holiday" then
			return CampEvent.state(workspace:GetServerTimeNow()) == "live"
		elseif requires == "towerHard" then
			return Towers.hardOn()
		elseif requires == "band" then
			return Plaza.band == true
		elseif requires == "reforge" then
			return Reforge.on()
		elseif requires == "classSelect" then
			return ClassSelect.on()
		elseif requires == "rotwing" then
			return NewMobs.rotwingOn()
		elseif requires == "burrower" then
			return NewMobs.burrowerOn()
		elseif requires == "squads" then
			return Leaderboards.squadsOn()
		elseif requires == "todayMap" then
			return TodayMap.on()
		elseif requires == "invite" then
			return Invite.on()
		end

		if requires == "outfits2" then
			if not PixelUi.on() then
				return false
			end

			if RunService:IsStudio() and workspace:GetAttribute("WardrobeShowPending") == true then
				return true
			end

			local Shared = Sprites.shared()

			for _, v16 in Costumes.wardrobe2 do
				if not Character.hasItem(Shared, v16[1], v16[2]) then
					return false
				end
			end

			return true
		end

		return requires ~= "crates" or Crates.available(localPlayer) and not Purchases.randomItemsRestricted()
	end
end

local function visible(items)
	local result = {}

	for _, item in items do
		if #result >= News.shown then
			break
		end

		if requirementMet(item.requires) then
			table.insert(result, item)
		end
	end

	return result
end

function NewsWindow.visiblePosts()
	return visible(News.posts)
end

function NewsWindow.visibleNotes()
	return visible(News.notes)
end

local function seenOf(profile, p: string) -- 1 equivalent call inferred from this helper
	local v15 = profile and profile.news

	if v15 then
		v15 = if p == "notes" then v15.notes else v15.seen
	end

	return if typeof(v15) == "number" then v15 else 0
end

local function unread(items, p: number, flag: boolean?): boolean -- 2 equivalent calls inferred from this helper
	for _, item in items do
		if p < item.id and (not flag or item.popup) then
			return true
		end
	end

	return false
end

function NewsWindow.hasUnread(p)
	local visiblePosts = NewsWindow.visiblePosts()
	local news = p and p.news
	local seen = news and news.seen
	local v15 = typeof(seen) ~= "number" and 0 or seen
	local flag = true
	local flag2

	for _, visiblePost in visiblePosts do
		if v15 < visiblePost.id then
			flag2 = true
			flag = false
			break
		end
	end

	if flag then
		flag2 = false
	end

	if flag2 then
		return flag2
	end

	local visibleNotes = NewsWindow.visibleNotes()
	local news2 = p and p.news
	local notes = news2 and news2.notes
	local v16 = typeof(notes) ~= "number" and 0 or notes

	for _, visibleNote in visibleNotes do
		if v16 < visibleNote.id then
			return true
		end
	end

	flag2 = false
	return false
end

function NewsWindow.popupTab(p): nil | string
	local visiblePosts = NewsWindow.visiblePosts()
	local news = p and p.news
	local seen = news and news.seen

	if unread(visiblePosts, typeof(seen) ~= "number" and 0 or seen, true) then -- inferred equivalent call
		return "News"
	end

	local visibleNotes = NewsWindow.visibleNotes()
	local news2 = p and p.news
	local notes = news2 and news2.notes

	if unread(visibleNotes, typeof(notes) ~= "number" and 0 or notes, true) then -- inferred equivalent call
		return "Notes"
	end

	return nil
end

local function timeText(p: number) -- 1 equivalent call inferred from this helper
	local v15 = math.max(0, (math.floor(p)))
	local v16 = v15 // 86400
	local v17 = v15 % 86400 // 3600
	local v18 = v15 % 3600 // 60

	if v16 > 0 then
		return `{v16}d {v17}h`
	end

	if v17 > 0 then
		return `{v17}h {v18}m`
	end

	return `{v18}m {v15 % 60}s`
end

local function chip(text: string, color6: Color3, flag: boolean?, layoutOrder: number, parent)
	local parent2

	if PixelUi.on() then
		parent2 = PixelUi.image("ui_chip", {
			Size = UDim2.fromOffset(0, v7),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = color6,
			LayoutOrder = layoutOrder,
			Parent = parent
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 11),
			PaddingRight = UDim.new(0, 11),
			Parent = parent2
		})
	else
		parent2 = Create("Frame", {
			Size = UDim2.fromOffset(0, v7),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color6,
			BorderSizePixel = 0,
			LayoutOrder = layoutOrder,
			Parent = parent
		}, {
			Create("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }),
			Create("UIStroke", {
				Color = color3,
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})
	end

	local label = Kit.label
	local v15 = {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = text,
		TextSize = textSize2,
		TextColor3 = 0,
		Outline = 0,
		Parent = 0
	}

	local textColor = if flag then color.textDark else color2
	v15.TextColor3 = textColor
	v15.Outline = not flag and 2 or nil
	v15.Parent = parent2
	local uiStroke = label(v15):FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Color = color3
		uiStroke.Transparency = 0
	end

	return parent2
end

local function line(data, layoutOrder: number, parent)
	local parent2 = Create("Frame", {
		Size = UDim2.new(1, 0, 0, v8),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Selectable = true,
		LayoutOrder = layoutOrder,
		Parent = parent
	})

	if data.icon then
		Kit.icon(not Kit.hasIcon(data.icon) and "star" or data.icon, {
			Size = UDim2.fromOffset(v8, v8),
			ImageColor3 = data.color or color2,
			Parent = parent2
		})
	end

	Kit.label({
		Position = UDim2.fromOffset(v8 + 12, 0),
		Size = UDim2.new(1, -(v8 + 12), 0, v8),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = font.bold,
		Text = data.text,
		TextSize = textSize,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent2
	})

	return parent2
end

local function actionButton(action) -- 1 equivalent call inferred from this helper
	local button = Kit.button(action)
	local uiStroke = button.face:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		uiStroke.Color = color3
		uiStroke.Thickness = 3
		uiStroke.Transparency = 0
	end

	local uiStroke2 = button.label:FindFirstChildOfClass("UIStroke")

	if uiStroke2 then
		uiStroke2.Color = color3
		uiStroke2.Thickness = 2
	end

	return button
end

local function scroller(name: string, parent)
	return Create("ScrollingFrame", {
		Name = name,
		Position = UDim2.fromOffset(v - 4, -4),
		Size = UDim2.new(1, -v * 2 + 4, 1, -v + 4),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = color.textDim,
		Selectable = false,
		Parent = parent
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 14),
			PaddingBottom = UDim.new(0, 8)
		})
	})
end

function NewsWindow.new(p, lobbyView)
	local object = setmetatable({}, NewsWindow)
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.request = Net.get("Request")
	object.clock = 0
	local compact = Kit.compact()
	object.compact = compact
	useLayout(compact)
	object.shop = ShopParts.window(p, {
		Name = "News",
		Title = "News",
		Icon = "news",
		Size = vector2,
		Compact = compact,
		Money = false,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local v15 = PixelUi.on()
	StoreCards.styleWindow(object.shop, vector2)
	local body = object.shop.body

	if v15 then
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

	for k, v16 in v13 do
		object.tabViews[v16.id] = object:createTab(body, v16, k)
		object.pages[v16.id] = Create("Frame", {
			Name = v16.id,
			Position = UDim2.fromOffset(0, v3),
			Size = UDim2.new(1, 0, 1, -v3),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = body
		})
	end

	object.postScroll = scroller("Posts", object.pages.News)
	object.noteScroll = scroller("Notes", object.pages.Notes)

	object.cards = {}
	object.noteCards = {}

	if RunService:IsStudio() and workspace:GetAttribute("EagerLoadOld") == true then
		for _, post in News.posts do
			object.cards[post.id] = object:createPost(post)
		end

		for _, note in News.notes do
			object.noteCards[note.id] = object:createNote(note)
		end
	end

	object.tab = "News"
	return object
end

function NewsWindow:createTab(parent, data, selectionOrder: number)
	local v15 = StoreCards.THEMES[data.theme]
	local v16 = PixelUi.on()
	local v17 = Create("TextButton", {
		Name = data.id .. "Tab",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(
			v + (selectionOrder - 1) * (vector2_2.X + v2) + vector2_2.X / 2,
			14 + vector2_2.Y / 2
		),
		Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
		BackgroundColor3 = color2,
		BackgroundTransparency = v16 and 1 or nil,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		SelectionOrder = selectionOrder,
		Parent = parent
	})

	local v18 = nil
	local v19 = nil
	local v20 = nil
	local v21 = nil

	if v16 then
		v21 = StoreCards.pixelTab(v17, v15)
	else
		v18 = Create("UIGradient", { Rotation = 90, Parent = v17 })
		v19 = Create("UIStroke", {
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v17
		})
		v20 = Create("UIScale", { Parent = v17 })
	end

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, vector2_2.Y),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = v17
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local icon = Kit.icon(data.icon, {
		Size = UDim2.fromOffset(34, 34),
		LayoutOrder = 1,
		Parent = parent2
	})
	local text = StoreCards.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = data.text,
		LayoutOrder = 2,
		Parent = parent2
	}, v9)

	StoreCards.fitTabText(v17, icon, text, v9)
	local tab = { root = v17, active = false, hover = false }
	local function paint()
		local top = v15.top
		local bottom = v15.bottom

		if not tab.active then
			top = top:Lerp(color.panel, 0.55)
			bottom = bottom:Lerp(color.panel, 0.62)
		end

		if tab.hover then
			top = top:Lerp(color2, 0.15)
		end

		if v21 then
			v21(tab.active, tab.hover)
			v17.ZIndex = tab.active and 3 or tab.hover and 2 or 1
		else
			v18.Color = ColorSequence.new(top, bottom)
			local v22 = v19
			local color6 = if tab.active then color2 else color3
			v22.Color = color6
			v20.Scale = tab.active and 1.05 or 1
			v17.ZIndex = tab.active and 3 or tab.hover and 2 or 1
		end
	end
	function tab.setActive(active: boolean)
		tab.active = active
		paint()
	end
	local function setHover(hover: boolean) -- 4 equivalent calls inferred from this helper
		tab.hover = hover
		paint()
	end
	v17.MouseEnter:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	v17.MouseLeave:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	v17.SelectionGained:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	v17.SelectionLost:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	v17.Activated:Connect(function()
		Sounds.play("UIClick")
		self:selectTab(data.id)
	end)
	paint()
	return tab
end

function NewsWindow:createShell(data)
	local v15 = StoreCards.THEMES[data.theme] or StoreCards.THEMES.purple
	local v16 = PixelUi.on()
	local v17

	if v16 then
		v17 = PixelUi.image("ui_panel", {
			Name = data.name,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			Parent = data.parent
		})

		Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = v17 })
	else
		v17 = Create("Frame", {
			Name = data.name,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			Visible = false,
			Parent = data.parent
		}, {
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(color.panelTop, color.inset)
			}),
			Create("UIStroke", {
				Color = color3,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder })
		})
	end

	local v18 = Create("TextButton", {
		Name = "Head",
		Size = UDim2.new(1, 0, 0, v6),
		BackgroundColor3 = color2,
		BackgroundTransparency = v16 and 1 or nil,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = 1,
		Parent = v17
	})

	local v19 = nil
	local v20 = nil
	local v21

	if v16 then
		v20 = PixelUi.image("ui_tab_tint_selected", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			Parent = v18
		})
		v21 = StoreCards.pixelPattern({
			ImageColor3 = color2,
			ImageTransparency = 0.88,
			ZIndex = 0,
			Parent = v18
		})
	else
		v19 = Create("UIGradient", { Rotation = 90, Parent = v18 })
		v21 = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = StoreCards.PATTERN,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(64, 64),
			ImageTransparency = 0.88,
			Parent = v18
		})
	end

	local line2

	if v16 then
		line2 = PixelUi.image("ui_divider", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, PixelUi.ART_SCALE * 2),
			ZIndex = 2,
			Parent = v18
		})
	else
		line2 = Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 3),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v18
		})
	end

	local v22 = Create("Frame", {
		Position = UDim2.fromOffset(14, 12),
		Size = UDim2.new(1, -70, 0, v7),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = v18
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	for k, chip2 in data.chips do
		chip(chip2.text, chip2.color, false, k, v22)
	end

	if data.date then
		StoreCards.text({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = data.date,
			LayoutOrder = 10,
			Parent = v22
		}, textSize2, 2)
	end

	StoreCards.text({
		Position = UDim2.fromOffset(14, v7 + 12 + 6),
		Size = UDim2.new(1, -70, 0, v11),
		FontFace = font.display,
		Text = data.title,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = v18
	}, v10, 2.5)

	local icon = Kit.icon("play", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -30, 0.5, 0),
		Size = UDim2.fromOffset(v12, v12),
		ZIndex = 3,
		Parent = v18
	})

	local v23 = Create("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = v17
	}, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })

	if v16 then
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, PixelUi.ART_SCALE * 2),
			PaddingRight = UDim.new(0, PixelUi.ART_SCALE * 2),
			Parent = v23
		})
	end

	local shell = {
		card = v17,
		head = v18,
		chips = v22,
		body = v23,
		arrow = icon,
		line = line2,
		expanded = true
	}
	local v24 = false

	function shell.paint()
		local top = v15.top
		local bottom = v15.bottom

		if not shell.expanded then
			top = top:Lerp(color.panel, 0.55)
			bottom = bottom:Lerp(color.panel, 0.62)
		end

		if v24 then
			top = top:Lerp(color2, 0.15)
		end

		if v16 then
			PixelUi.paint(v20, shell.expanded and "ui_tab_tint_selected" or "ui_card_tint")
			v20.ImageColor3 = top:Lerp(bottom, 0.4)

			if v21 then
				v21.ImageTransparency = shell.expanded and 0.88 or 0.94
			end
		else
			v19.Color = ColorSequence.new(top, bottom)
			v21.ImageTransparency = shell.expanded and 0.88 or 0.94
		end
	end
	local function setHover(flag: boolean) -- 4 equivalent calls inferred from this helper
		v24 = flag
		shell.paint()
	end
	v18.MouseEnter:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	v18.MouseLeave:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	v18.SelectionGained:Connect(function()
		setHover(true) -- inferred equivalent call
	end)
	v18.SelectionLost:Connect(function()
		setHover(false) -- inferred equivalent call
	end)
	v18.Activated:Connect(function()
		Sounds.play("UIClick")
		self:setExpanded(shell, not shell.expanded)
	end)
	shell.paint()
	return shell
end

function NewsWindow:setExpanded(state, flag: boolean)
	state.expanded = flag
	state.body.Visible = flag
	state.line.Visible = flag
	state.arrow.Rotation = flag and -90 or 90
	state.paint()
end

local function textBlock(layoutOrder: number, body)
	local v15 = not PixelUi.on() and 18 or 18 - PixelUi.ART_SCALE * 2
	return Create("Frame", {
		Name = "Text",
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = body
	}, {
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, v15),
			PaddingRight = UDim.new(0, v15),
			PaddingTop = UDim.new(0, 16),
			PaddingBottom = UDim.new(0, 18)
		}),
		Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	})
end

function NewsWindow:createPost(data)
	local v15 = News.tags[data.tag] or News.tags.Update
	local shell = self:createShell({
		name = `Post{data.id}`,
		theme = v14[data.tag] or "purple",
		chips = {
			{ text = v15.text, color = color5 }
		},
		date = data.date,
		title = data.title,
		parent = self.postScroll
	})

	local post = {
		shell = shell,
		card = shell.card,
		newChip = chip("NEW", color4, false, 2, shell.chips)
	}
	local body = shell.body
	local parent

	if data.banner or data.pixelBanner then
		parent = Create("Frame", {
			Name = "Banner",
			Size = UDim2.new(1, 0, 0, v5),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			LayoutOrder = 1,
			Parent = body
		})

		local create = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			Image = data.banner or "",
			ScaleType = Enum.ScaleType.Crop,
			Parent = parent
		})

		if
			data.pixelBanner
			and not PixelUi.art(create, data.pixelBanner, Enum.ScaleType.Crop)
			and data.pixelBannerFallback
		then
			PixelUi.art(create, data.pixelBannerFallback, Enum.ScaleType.Crop)
		end

		Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 3),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = parent
		})

		if data.countdown then
			local v16

			if PixelUi.on() then
				v16 = PixelUi.image("ui_pill", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -14, 0, 14),
					Size = UDim2.fromOffset(0, v7 + 4),
					AutomaticSize = Enum.AutomaticSize.X,
					ImageTransparency = 0.1,
					ZIndex = 3,
					Parent = parent
				})

				Create("UIPadding", {
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 12),
					Parent = v16
				})
				Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 6),
					SortOrder = Enum.SortOrder.LayoutOrder,
					Parent = v16
				})
			else
				v16 = Create("Frame", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -14, 0, 14),
					Size = UDim2.fromOffset(0, v7 + 4),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = color5,
					BackgroundTransparency = 0.1,
					BorderSizePixel = 0,
					ZIndex = 3,
					Parent = parent
				}, {
					Create("UIStroke", {
						Color = color3,
						Thickness = 2.5,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					}),
					Create("UIPadding", {
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 12)
					}),
					Create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
						SortOrder = Enum.SortOrder.LayoutOrder
					})
				})
			end

			Kit.icon("clock", {
				Size = UDim2.fromOffset(textSize4 + 6, textSize4 + 6),
				LayoutOrder = 1,
				ZIndex = 4,
				Parent = v16
			})

			post.timer = v16
			post.timerLabel = Kit.label({
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = font.heavy,
				Text = "",
				TextSize = textSize4,
				LayoutOrder = 2,
				ZIndex = 4,
				Parent = v16
			})
		end
	end

	local parent2 = textBlock(2, body)
	local count = 0
	local function nextOrder() -- 3 equivalent calls inferred from this helper
		count += 1
		return count
	end

	post.lines = {}

	for _, v16 in data.lines or {} do
		local lines = post.lines
		local v17 = {
			row = line(v16, nextOrder(), parent2), -- inferred equivalent call
			requires = v16.requires
		}
		table.insert(lines, v17)
	end

	if data.footer then
		Kit.label({
			Size = UDim2.new(1, 0, 0, 26),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = font.heavy,
			Text = data.footer,
			TextSize = textSize,
			TextColor3 = color.wave,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = nextOrder(), -- inferred equivalent call
			Parent = parent2
		})
	end

	if not data.action then
		return post
	end

	local parent3

	if parent then
		parent3 = parent
	else
		parent3 = Create("Frame", {
			Size = UDim2.new(1, 0, 0, vector2_3.Y + 4),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(), -- inferred equivalent call
			Parent = parent2
		})
	end

	local action = {
		Name = "Action",
		AnchorPoint = Vector2.new(1, 1),
		Position = 0,
		Size = 0,
		Kind = "primary",
		Text = 0,
		TextSize = 0,
		ZIndex = 4,
		OnClick = 0,
		Parent = 0
	}
	local position

	if parent then
		position = UDim2.new(1, -16, 1, -16)
	else
		position = UDim2.fromScale(1, 1)
	end

	action.Position = position
	action.Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y)

	action.Text = data.action.text
	action.TextSize = textSize3

	function action.OnClick()
		self:runAction(data.action.open)
	end
	action.Parent = parent3
	post.action = actionButton(action) -- inferred equivalent call

	return post
end

function NewsWindow:createNote(data)
	local shell = self:createShell({
		name = `Note{data.id}`,
		theme = "cyan",
		chips = {
			{ text = `VERSION {data.version}`, color = color5 }
		},
		date = data.date,
		title = data.title,
		parent = self.noteScroll
	})

	local note = {
		shell = shell,
		card = shell.card,
		newChip = chip("NEW", color4, false, 2, shell.chips)
	}
	local parent = textBlock(1, shell.body)
	local count = 0
	local function nextOrder() -- 2 equivalent calls inferred from this helper
		count += 1
		return count
	end

	note.lines = {}
	note.headings = {}

	for _, section in data.sections do
		local v15 = News.sections[section.kind] or News.sections.New
		local frame = Create("Frame", {
			Size = UDim2.new(1, 0, 0, v7 + 4),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(), -- inferred equivalent call
			Parent = parent
		})

		local v16 = chip(section.title or v15.text, v15.color, false, 1, frame)
		v16.AnchorPoint = Vector2.new(0, 1)
		v16.Position = UDim2.fromScale(0, 1)
		local rows = {}

		for _, line2 in section.lines do
			local v17 = {
				row = line(line2, nextOrder(), parent), -- inferred equivalent call
				requires = line2.requires
			}
			table.insert(note.lines, v17)
			table.insert(rows, v17)
		end

		table.insert(note.headings, { frame = frame, rows = rows })
	end

	return note
end

function NewsWindow:runAction(p: string)
	if p == "notes" then
		self:selectTab("Notes")
	elseif p == "season" then
		self.lobbyView:openMenu("Events", "Season")
	elseif p == "crates" then
		self.lobbyView:openMenu("Store", "Crates")
	elseif p == "outfits" then
		self.lobbyView:openMenu("Wardrobe", "top")
	elseif p == "mastery" then
		local profile = self.lobbyView.profile
		local class = profile and profile.class
		local v15 = not Mastery.treeOf(class) and "Survivor" or class

		if self.lobbyView:hasMenu("Mastery") then
			self.lobbyView:openMastery(v15)
		else
			self.lobbyView:openMenu("ClassShop")
		end
	elseif p == "eggs" then
		self.lobbyView:openMenu("Eggs")
	elseif p == "book" then
		self.lobbyView:openMenu("Pets", "book")
	elseif p == "brawler" then
		self.lobbyView:openMenu("ClassShop", "Brawler")
	elseif p == "tower" then
		self.lobbyView:climbTower()
	elseif p == "towerHard" then
		local holiday = self.profile and self.profile.holiday
		local hard = holiday and holiday.tower and holiday.tower.hard

		if typeof(hard) == "table" and hard.open == true then
			self.lobbyView:climbTower(true)
			return
		end

		self.lobbyView:climbTower()

		if self.lobbyView.toast then
			self.lobbyView.toast:show("Reach step 200 to unlock Hard")
		end
	elseif p == "classes" then
		self.lobbyView:openMenu("ClassShop")
	end
end

function NewsWindow:selectTab(tab: string)
	self.tab = tab

	for k, tabView in self.tabViews do
		tabView.setActive(k == tab)
		self.pages[k].Visible = k == tab
	end

	self:markSeen(tab == "Notes" and "notes" or "posts")
	self:refreshDots()
end

function NewsWindow:markSeen(p: string)
	local v15

	if p == "notes" then
		v15 = NewsWindow.visibleNotes()
	else
		v15 = NewsWindow.visiblePosts()
	end

	local maxId = 0

	for _, v16 in v15 do
		maxId = math.max(maxId, v16.id)
	end

	if maxId <= seenOf(self.profile, p) or not self.profile then -- inferred equivalent call
		return
	end

	local news = self.profile.news or {}

	if p == "notes" then
		news.notes = maxId
	else
		news.seen = maxId
	end

	self.profile.news = news
	self.request:FireServer("NewsSeen", { [p] = maxId })

	if self.lobbyView.onNewsSeen then
		self.lobbyView:onNewsSeen()
	end
end

function NewsWindow:refreshDots()
	local redDot = Kit.redDot
	local root = self.tabViews.News.root
	local visiblePosts = NewsWindow.visiblePosts()
	local profile = self.profile
	local news = profile and profile.news
	local seen = news and news.seen
	local v15 = typeof(seen) ~= "number" and 0 or seen
	local flag = true
	local v16

	for _, visiblePost in visiblePosts do
		if v15 < visiblePost.id then
			v16 = true
			flag = false
			break
		end
	end

	if flag then
		v16 = false
	end

	redDot(root, v16, 18)
	local redDot2 = Kit.redDot
	local root2 = self.tabViews.Notes.root
	local visibleNotes = NewsWindow.visibleNotes()
	local profile2 = self.profile
	local news2 = profile2 and profile2.news
	local notes = news2 and news2.notes
	local v17 = typeof(notes) ~= "number" and 0 or notes
	local flag2 = true
	local v18

	for _, visibleNote in visibleNotes do
		if v17 < visibleNote.id then
			v18 = true
			flag2 = false
			break
		end
	end

	if flag2 then
		v18 = false
	end

	redDot2(root2, v18, 18)
end

function NewsWindow:arrange(items, items2, p: number, callback)
	local idSet = {}

	for k, item in items2 do
		local v15 = items[item.id]

		if not v15 then
			v15 = callback(item)
			items[item.id] = v15
		end

		idSet[item.id] = true
		v15.card.LayoutOrder = k
		v15.card.Visible = true
		local visible2 = p < item.id
		v15.newChip.Visible = visible2
		self:setExpanded(v15.shell, k == 1 or visible2)
		v15.shell.head.SelectionOrder = k == 1 and -1 or k

		for _, line2 in v15.lines do
			line2.row.Visible = requirementMet(line2.requires)
		end

		for _, v16 in v15.headings or {} do
			local visible3 = false

			for _, row in v16.rows do
				visible3 = visible3 or row.row.Visible
			end

			v16.frame.Visible = visible3
		end
	end

	for k, item in items do
		if not idSet[k] then
			item.card.Visible = false
		end
	end
end

function NewsWindow:refresh()
	local cards = self.cards
	local visiblePosts = NewsWindow.visiblePosts()
	local profile = self.profile
	local news = profile and profile.news
	local seen = news and news.seen
	self:arrange(cards, visiblePosts, typeof(seen) ~= "number" and 0 or seen, function(p)
		return self:createPost(p)
	end)

	local noteCards = self.noteCards
	local visibleNotes = NewsWindow.visibleNotes()
	local profile2 = self.profile
	local news2 = profile2 and profile2.news
	local notes = news2 and news2.notes
	self:arrange(noteCards, visibleNotes, typeof(notes) ~= "number" and 0 or notes, function(p)
		return self:createNote(p)
	end)

	self:refreshCountdowns()
end

function NewsWindow:refreshCountdowns()
	local serverTimeNow = workspace:GetServerTimeNow()
	local current, v15 = Season.current(serverTimeNow)

	for _, card in self.cards do
		if not card.timerLabel then
			continue
		end

		local visible2 = v15 == "active"
		card.timer.Visible = visible2

		if not visible2 then
			continue
		end

		local timerLabel = card.timerLabel
		timerLabel.Text = `Ends in {timeText(current.endsAt - Season.clock(serverTimeNow))}` -- inferred equivalent call
	end
end

function NewsWindow:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refreshDots()
	end
end

function NewsWindow:update(p: number)
	self.clock -= p

	if self.clock <= 0 then
		self.clock = 1
		self:refreshCountdowns()
	end
end

function NewsWindow:open(p: string?)
	if p ~= "News" and p ~= "Notes" then
		local visiblePosts = NewsWindow.visiblePosts()
		local profile = self.profile
		local news = profile and profile.news
		local seen = news and news.seen
		local v15 = typeof(seen) ~= "number" and 0 or seen
		local flag = true
		local v16

		for _, visiblePost in visiblePosts do
			if v15 < visiblePost.id then
				v16 = true
				flag = false
				break
			end
		end

		if flag then
			v16 = false
		end

		local v17 = not v16

		if v17 then
			local visibleNotes = NewsWindow.visibleNotes()
			local profile2 = self.profile
			local news2 = profile2 and profile2.news
			local notes = news2 and news2.notes
			local v18 = typeof(notes) ~= "number" and 0 or notes
			local flag2 = true

			for _, visibleNote in visibleNotes do
				if v18 < visibleNote.id then
					v17 = true
					flag2 = false
					break
				end
			end

			if flag2 then
				v17 = false
			end
		end

		p = if v17 then "Notes" else "News"
	end

	self:refresh()
	self.shop.open()
	self:selectTab(p)

	local function toTop() -- 1 equivalent call inferred from this helper
		self.postScroll.CanvasPosition = Vector2.zero
		self.noteScroll.CanvasPosition = Vector2.zero
	end

	toTop() -- inferred equivalent call
	task.defer(toTop)
end

function NewsWindow.close(p)
	p.shop.close()
end

function NewsWindow.isOpen(p)
	return p.shop.isOpen()
end

return NewsWindow