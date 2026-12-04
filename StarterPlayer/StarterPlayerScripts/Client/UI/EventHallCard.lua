local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Net = require(ReplicatedStorage.Shared.Net)
local EventRsvp = require(script.Parent.Parent.EventRsvp)
local GuiShown = require(script.Parent.Parent.Util.GuiShown)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local HolidayDeco = require(script.Parent.HolidayDeco)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font

local v = {
	pad = 18,
	bannerH = 230,
	title = 30,
	left = 46,
	line = 18,
	button = Vector2.new(220, 56),
	buttonText = 22,
	gift = 150,
	rowH = 100,
	gap = 10,
	icon = 72,
	rowTitle = 26,
	rowLine = 18,
	thumb = 76,
	width = 760
}

local v2 = {
	pad = 18,
	bannerH = 290,
	title = 42,
	left = 60,
	line = 30,
	button = Vector2.new(320, 76),
	buttonText = 32,
	gift = 190,
	rowH = 150,
	gap = 10,
	icon = 96,
	rowTitle = 38,
	rowLine = 30,
	thumb = 104,
	width = 1180
}

local v3 = {
	Xmas2026 = {
		{
			icon = "holidayCrate",
			title = "Christmas Surprise",
			line = "New prizes are all wrapped up. What's inside?",
			color = Color3.fromRGB(255, 120, 150),
			silhouette = true,
			thumbs = {
				{ sprite = "icon_item_hat_santa" },
				{ crate = "Holiday", item = "SnowmanLauncher" },
				{ sprite = "icon_item_top_santa" }
			}
		},
		{
			icon = "classFrostbreaker",
			title = "Season 3",
			line = "New class Frostbreaker and a snowy winter camp!",
			color = Color3.fromRGB(130, 210, 255),
			thumbs = {
				{ icon = "classFrostbreaker" },
				{ icon = "frostCrate" },
				{ sprite = "icon_egg_Star3" }
			}
		}
	}
}

local v4 = { Xmas2026 = "A Christmas surprise arrives with Season 3!" }

local EventHallCard = {}
EventHallCard.__index = EventHallCard

local function thumbReady(thumb)
	if thumb.sprite then
		return PixelUi.sprite(thumb.sprite) ~= nil
	end

	if thumb.icon then
		return Kit.hasIcon(thumb.icon)
	end

	if not thumb.crate then
		return false
	end

	local v5 = Crates.series[thumb.crate]
	return v5 ~= nil and v5.byItem ~= nil and v5.byItem[thumb.item] ~= nil
end

local function paintThumb(p, data)
	if data.sprite then
		PixelUi.art(p, data.sprite)
		return
	end

	if data.icon then
		Kit.setIcon(p, data.icon)
	else
		Kit.setIcon(p, Crates.iconOf(Crates.series[data.crate].byItem[data.item]))
	end

	Kit.snapIcon(p)
end

function EventHallCard.new(p, lobbyView)
	local object = setmetatable({}, EventHallCard)
	object.lobbyView = lobbyView
	object.timer = 0
	object.time = 0
	object.rsvpAt = -1e999
	object.rsvpId = nil
	object.rsvpStatus = nil
	object.prompting = false

	local touch = Kit.isTouch()
	object.compact = touch
	local v5 = if touch then v2 else v
	object.g = v5

	local v6 = 56 + v5.pad + v5.bannerH + v5.pad + 2 * v5.rowH + 1 * v5.gap + v5.pad
	object.shop = ShopParts.window(p, {
		Name = "EventHall",
		Title = "Coming Soon",
		Icon = "events",
		Size = Vector2.new(v5.width, v6),
		Money = false,
		Compact = Kit.compact(),
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body
	local width = v5.width - v5.pad * 2
	object.width = width
	object:buildBanner(body, width)
	object.rowViews = {}
	object.rowsTop = v5.pad + v5.bannerH + v5.pad
	return object
end

function EventHallCard:buildBanner(parent, p: number)
	local g = self.g
	local bannerH = g.bannerH
	local v5 = Create("Frame", {
		Name = "Banner",
		Position = UDim2.fromOffset(g.pad, g.pad),
		Size = UDim2.fromOffset(p, bannerH),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = parent
	}, {
		Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.fromRGB(34, 40, 92), Color3.fromRGB(16, 18, 40))
		}),
		Create("UIStroke", {
			Color = HolidayDeco.OUTLINE,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	self.banner = v5
	self.snow = HolidayDeco.snowfall(v5, nil, 1)
	Create("Frame", {
		Size = UDim2.new(0, 6, 1, 0),
		BackgroundColor3 = HolidayDeco.RED,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = v5
	})

	local v6 = p * 0.62 + p * 0.38 / 2

	if Kit.hasIcon("glow") then
		local create = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(v6, bannerH / 2),
			Size = UDim2.fromOffset(g.gift * 1.6, g.gift * 1.6),
			BackgroundTransparency = 1,
			ImageColor3 = HolidayDeco.GOLD,
			ImageTransparency = 0.6,
			ZIndex = 2,
			Parent = v5
		})

		Kit.setIcon(create, "glow")
	end

	local v7 = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v6, bannerH / 2 + 6),
		Size = UDim2.fromOffset(g.gift, g.gift),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 3,
		Parent = v5
	})

	if not (PixelUi.sprite("icon_holidayCrate") and PixelUi.art(v7, "icon_holidayCrate")) then
		Kit.setIcon(v7, "events")
	end

	self.giftScale = Create("UIScale", { Parent = v7 })
	self.gift = v7
	self.giftY = bannerH / 2 + 6
	Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.58),
		Size = UDim2.fromScale(0.6, 0.6),
		FontFace = font.display,
		Text = "?",
		TextSize = math.floor(g.gift * 0.5),
		TextColor3 = Color3.new(1, 1, 1),
		Outline = 4,
		ZIndex = 4,
		Parent = v7
	})

	local v8 = math.floor(p * 0.62) - 30
	self.textBlock = Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 24, 0.5, 0),
		Size = UDim2.fromOffset(v8, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = v5
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.title = Kit.label({
		Size = UDim2.fromOffset(v8, g.title + 8),
		FontFace = font.display,
		Text = "",
		TextSize = g.title,
		TextColor3 = color.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 3,
		Fit = 14,
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = self.textBlock
	})

	self.left = Kit.label({
		Size = UDim2.fromOffset(v8, g.left + 10),
		FontFace = font.display,
		Text = "",
		TextSize = g.left,
		TextColor3 = HolidayDeco.GOLD,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 3,
		Fit = 16,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = self.textBlock
	})

	self.hint = Kit.label({
		Size = UDim2.fromOffset(v8, (math.ceil(g.line * 2.6))),
		FontFace = font.heavy,
		Text = "",
		TextSize = g.line,
		TextColor3 = Color3.fromRGB(210, 220, 245),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Outline = 2,
		Fit = 12,
		LayoutOrder = 3,
		ZIndex = 3,
		Parent = self.textBlock
	})

	self.notify = Kit.button({
		Size = UDim2.fromOffset(g.button.X, g.button.Y),
		Kind = "primary",
		Icon = "events",
		IconSize = math.floor(g.button.Y * 0.55),
		Text = "Notify Me",
		TextSize = g.buttonText,
		Visible = false,
		LayoutOrder = 4,
		ZIndex = 4,
		OnClick = function()
			self:prompt()
		end,
		Parent = self.textBlock
	})

	self.status = Kit.label({
		Size = UDim2.fromOffset(v8, g.button.Y),
		FontFace = font.display,
		Text = "You're on the list!",
		TextSize = g.buttonText,
		TextColor3 = color.guide,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Fit = 12,
		Visible = false,
		LayoutOrder = 5,
		ZIndex = 4,
		Parent = self.textBlock
	})
end

function EventHallCard:buildRows(rowsFor: string?)
	if self.rowsFor == rowsFor then
		return
	end

	self.rowsFor = rowsFor

	for _, rowView in self.rowViews do
		rowView:Destroy()
	end

	table.clear(self.rowViews)
	local v5 = rowsFor and v3[rowsFor]

	if not v5 then
		return
	end

	local g = self.g
	local body = self.shop.body

	for k, v6 in v5 do
		local inset = Kit.inset({
			Position = UDim2.fromOffset(g.pad, self.rowsTop + (k - 1) * (g.rowH + g.gap)),
			Size = UDim2.fromOffset(self.width, g.rowH),
			Parent = body
		})

		table.insert(self.rowViews, inset)
		Create("Frame", {
			Size = UDim2.new(0, 6, 1, 0),
			BackgroundColor3 = v6.color,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = inset
		})

		local icon = Kit.icon("events", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 18, 0.5, 0),
			Size = UDim2.fromOffset(g.icon, g.icon),
			ZIndex = 2,
			Parent = inset
		})

		Kit.setIcon(icon, not Kit.hasIcon(v6.icon) and "events" or v6.icon)
		Kit.snapIcon(icon)

		local thumbs = {}

		for _, thumb in v6.thumbs do
			if thumbReady(thumb) then
				table.insert(thumbs, thumb)
			end
		end

		local v7 = #thumbs * g.thumb + math.max(0, #thumbs - 1) * 8

		for k2, v8 in thumbs do
			local parent = Create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -(12 + (#thumbs - k2) * (g.thumb + 8)), 0.5, 0),
				Size = UDim2.fromOffset(g.thumb, g.thumb),
				BackgroundColor3 = Color3.fromRGB(22, 24, 52),
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = inset
			}, { Create("UIStroke", {
					Color = v6.color,
					Thickness = 2,
					Transparency = 0.2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				}) })

			local create = Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(math.floor(g.thumb * 0.82), (math.floor(g.thumb * 0.82))),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 3,
				Parent = parent
			})

			paintThumb(create, v8)

			if not v6.silhouette then
				continue
			end

			create.ImageColor3 = Color3.fromRGB(6, 6, 14)
			create.ImageTransparency = 0.1
			Kit.label({
				Size = UDim2.fromScale(1, 1),
				FontFace = font.display,
				Text = "?",
				TextSize = math.floor(g.thumb * 0.5),
				TextColor3 = v6.color,
				Outline = 3,
				ZIndex = 4,
				Parent = parent
			})
		end

		local v8 = 18 + g.icon + 16
		local v9 = self.width - v8 - (not (v7 > 0) and 16 or v7 + 24)
		Kit.label({
			Position = UDim2.fromOffset(v8, (math.floor(g.rowH * 0.1))),
			Size = UDim2.fromOffset(v9, g.rowTitle + 8),
			FontFace = font.display,
			Text = v6.title,
			TextSize = g.rowTitle,
			TextColor3 = v6.color:Lerp(Color3.new(1, 1, 1), 0.25),
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 2.5,
			Fit = 14,
			ZIndex = 2,
			Parent = inset
		})

		local v10 = math.floor(g.rowH * 0.1) + g.rowTitle + 8
		Kit.label({
			Position = UDim2.fromOffset(v8, v10),
			Size = UDim2.fromOffset(v9, g.rowH - v10 - 8),
			FontFace = font.heavy,
			Text = v6.line,
			TextSize = g.rowLine,
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			Outline = 1.5,
			Fit = 12,
			ZIndex = 2,
			Parent = inset
		})
	end
end

function EventHallCard:refresh()
	local serverTimeNow = workspace:GetServerTimeNow()
	local _, v5 = CampEvent.state(serverTimeNow)
	self.ended = false

	if v5 then
		self.shop.window.title.Text = "Coming Soon"
		self.title.Text = "Something's coming..."
		self.hint.Text = v4[v5.id] or "A new holiday event is coming to camp!"
		local leftText = CampEvent.leftText(v5.opensAt - serverTimeNow - CampEvent.studioShift())
		self.left.Text = not leftText and "Opening soon!" or `Opens in {leftText}`
		self:buildRows(v5.id)
	else
		local lastEnded = CampEvent.lastEnded(serverTimeNow)
		self.ended = lastEnded ~= nil
		self.shop.window.title.Text = not lastEnded and "Events" or lastEnded.endTitle or lastEnded.title
		self.title.Text = not lastEnded and "Nothing new right now"
			or lastEnded.endLine
			or `{lastEnded.title} has ended.`
		self.left.Text = ""
		self.hint.Text = ""
		self:buildRows(nil)
	end
end

function EventHallCard:refreshRsvp()
	local v5

	if self.rsvpId == nil then
		v5 = false
	else
		v5 = not self.ended
	end

	self.notify.root.Visible = v5 and self.rsvpStatus == "None"
	self.status.Visible = v5 and self.rsvpStatus == "Going"
end

function EventHallCard:checkRsvp()
	if self.prompting then
		return
	end

	self.rsvpAt = os.clock()
	task.spawn(function()
		local current, rsvpStatus = EventRsvp.current()

		if self.prompting then
			return
		end

		self.rsvpId = current
		self.rsvpStatus = rsvpStatus
		self:refreshRsvp()
	end)
end

function EventHallCard:prompt()
	local rsvpId = self.rsvpId

	if not rsvpId or self.prompting then
		return
	end

	self.prompting = true
	self.notify.root.Visible = false
	local request = Net.get("Request")
	task.spawn(function()
		local prompt = EventRsvp.prompt(rsvpId, function()
			request:FireServer("EventRsvp", { step = "Shown", id = rsvpId, from = "Hall" })
		end)
		self.prompting = false

		if prompt then
			request:FireServer("EventRsvp", { step = prompt, id = rsvpId, from = "Hall" })
		end

		if prompt == "Going" then
			self.rsvpStatus = "Going"
			Sounds.play("Buy")
		end

		self:refreshRsvp()
	end)
end

function EventHallCard:open()
	self:refresh()
	self:refreshRsvp()
	self.shop.open()

	if os.clock() - self.rsvpAt > 20 or self.rsvpId == nil then
		self:checkRsvp()
	end
end

function EventHallCard.close(p)
	p.shop.close()
end

function EventHallCard.isOpen(p)
	return p.shop.isOpen()
end

function EventHallCard:update(p: number)
	self.timer += p

	if self.timer >= 1 then
		self.timer = 0
		self:refresh()
	end

	GuiShown.newFrame()

	if not GuiShown.check(self.banner) then
		return
	end

	self.time += p
	HolidayDeco.updateSnow(self.snow, p, self.time)

	local v5 = math.sin(self.time * 2) * 3
	local v6 = self.time % 3.2
	local v7 = not (v6 < 0.35) and 0 or math.sin(v6 / 0.35 * 3.141592653589793)
	self.gift.Position = UDim2.fromOffset(self.gift.Position.X.Offset, self.giftY + v5 - v7 * 10)
	self.gift.Rotation = not (v6 < 0.35) and 0 or math.sin(v6 / 0.35 * 3.141592653589793 * 3) * 6
	self.giftScale.Scale = v7 * 0.06 + 1
end

function EventHallCard.setProfile(_, _) end

return EventHallCard