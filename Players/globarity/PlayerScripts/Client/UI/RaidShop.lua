local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Net = require(ReplicatedStorage.Shared.Net)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Purchases = require(script.Parent.Parent.Purchases)
local Create = require(script.Parent.Create)
local CratePanel = require(script.Parent.CratePanel)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.fromRGB(110, 235, 245)

local color3 = Color3.fromRGB(150, 240, 120)

local v = {
	PAD = 24,
	SUB_Y = 8,
	SUB_H = 36,
	SUB_TEXT = 20,
	TAB_W = 190,
	TAB_ICON = 30,
	GRID_Y = 52,
	CHIP = Vector2.new(170, 40),
	CHIP_TEXT = 26
}

local v2 = {
	PAD = 24,
	SUB_Y = 8,
	SUB_H = 40,
	SUB_TEXT = 26,
	TAB_W = 230,
	TAB_ICON = 34,
	GRID_Y = 54,
	CHIP = Vector2.new(190, 44),
	CHIP_TEXT = 30
}

local function medalIcon(p)
	local medalIcon2 = p and p.medalIcon or "krakenMedal"

	if Kit.hasIcon(medalIcon2) then
		return medalIcon2
	end

	if p and p.id ~= Raid.defaultBoss or not Kit.hasIcon("raidMedal") then
		return "medalSilver"
	end

	return "raidMedal"
end

local function medalTint(boss) -- 3 equivalent calls inferred from this helper
	local medalIcon2 = boss and boss.medalIcon or "krakenMedal"

	if (not Kit.hasIcon(medalIcon2) and ((boss and boss.id ~= Raid.defaultBoss or not Kit.hasIcon("raidMedal")) and "medalSilver" or "raidMedal") or medalIcon2) ~= "medalSilver" then
		return nil
	end

	if boss and boss.id ~= Raid.defaultBoss then
		return color3
	end

	return color2
end

local function shortName(data) -- 2 equivalent calls inferred from this helper
	local tab = data.tab or data.name or data.id
	return (string.gsub(tab, "^The ", ""))
end

local function medalName(boss) -- 4 equivalent calls inferred from this helper
	return boss.medalName or `{shortName(boss)} Medals` -- inferred equivalent call
end

local function cratePrice(p) -- 2 equivalent calls inferred from this helper
	local shop = p.shop or Raid.shop

	if type(shop) == "table" and type(shop.crate) == "number" then
		return shop.crate
	end

	return 10
end

local RaidShop = {}
RaidShop.__index = RaidShop

function RaidShop.new(p, lobbyView)
	local object = setmetatable({}, RaidShop)
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.compact = Kit.compact()
	local v3 = if object.compact then v2 else v
	object.g = v3
	object.profile = lobbyView.profile
	local g = object.g
	object.bosses = {}

	for _, boss in Raid.bosses do
		if not boss.locked then
			table.insert(object.bosses, boss)
		end
	end

	object.boss = object.bosses[1] or Raid.byBoss[Raid.defaultBoss]

	object.entries = {}

	for _, boss in object.bosses do
		local series = Crates.series[boss.crateSeries or boss.id == Raid.defaultBoss and Raid.crateSeries or ""]

		if series then
			table.insert(object.entries, { boss = boss, series = series })
		end
	end

	object.multi = #object.entries > 1
	object.series = object.entries[1] and object.entries[1].series

	local panelSize = CratePanel.sizeOf(object.compact)

	for _, entry in object.entries do
		panelSize = Vector2.new(
			math.max(panelSize.X, CratePanel.widthFor(#entry.series.items, object.compact)),
			panelSize.Y
		)
	end

	object.panelSize = panelSize

	local v4 = math.max(1, #object.entries)
	local stackH = panelSize.Y * v4 + (v4 - 1) * 16
	local listH

	if object.multi and (object.compact or Kit.isTouch()) then
		listH = math.floor(panelSize.Y * 1.35)
	else
		listH = stackH
	end

	object.stackH = stackH
	object.listH = listH
	local listTop = if object.multi then g.PAD else g.GRID_Y
	object.listTop = listTop
	local vector2 = Vector2.new(panelSize.X + g.PAD * 2, 56 + listTop + listH + g.PAD)

	local window = ShopParts.window

	local boss = object.boss
	local medalIcon2 = boss and boss.medalIcon or "krakenMedal"
	object.shop = window(p, {
		Name = "RaidShop",
		Title = "RAID SHOP",
		Icon = not Kit.hasIcon(medalIcon2) and (boss and boss.id ~= Raid.defaultBoss and "medalSilver" or Kit.hasIcon("raidMedal") and "raidMedal" or "medalSilver") or medalIcon2,
		Size = vector2,
		Money = false,
		Compact = object.compact,
		Connections = lobbyView.connections,
		OnClose = function()
			object:close()
		end
	})

	local window2 = object.shop.window

	local counter = Kit.counter
	local v5 = {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -68, 0, 28),
		Size = UDim2.fromOffset(g.CHIP.X, g.CHIP.Y),
		Icon = 0,
		IconSize = 0,
		TextSize = 0,
		Color = 0,
		ZIndex = 4,
		Parent = 0
	}
	local boss2 = object.boss
	local medalIcon3 = boss2 and boss2.medalIcon or "krakenMedal"
	v5.Icon = not Kit.hasIcon(medalIcon3)
		and (boss2 and boss2.id ~= Raid.defaultBoss and "medalSilver" or Kit.hasIcon("raidMedal") and "raidMedal" or "medalSilver")
		or medalIcon3
	v5.IconSize = math.floor(g.CHIP.Y * 0.8)
	v5.TextSize = g.CHIP_TEXT
	v5.Color = color2

	v5.Parent = window2.header
	object.chip = counter(v5)

	if medalTint(object.boss) then -- inferred equivalent call
		local icon = object.chip.icon
		icon.ImageColor3 = medalTint(object.boss) -- inferred equivalent call
	end

	object.chip.root.Visible = not object.multi
	object.currency = Kit.label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(68 + g.CHIP.X + 10), 0, 28),
		Size = UDim2.fromOffset(math.floor(g.SUB_TEXT * 8), g.CHIP.Y),
		FontFace = font.heavy,
		TextSize = g.SUB_TEXT - 2,
		Fit = math.floor(g.SUB_TEXT * 0.6),
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = medalName(object.boss), -- inferred equivalent call
		Visible = not object.multi,
		ZIndex = 4,
		Parent = window2.header
	})

	local body = object.shop.body

	if not object.multi then
		object:createTabs(body)
	end

	local list

	if object.listH < object.stackH then
		list = Create("ScrollingFrame", {
			Position = UDim2.fromOffset(0, listTop),
			Size = UDim2.new(1, 0, 0, object.listH),
			CanvasSize = UDim2.fromOffset(0, object.stackH),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 10,
			ScrollBarImageColor3 = color.textDim,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Parent = body
		})
	else
		list = Create("Frame", {
			Position = UDim2.fromOffset(0, listTop),
			Size = UDim2.new(1, 0, 0, object.stackH),
			BackgroundTransparency = 1,
			Parent = body
		})
	end

	object.list = list

	for k, entry in object.entries do
		local boss3 = entry.boss
		local new = CratePanel.new
		local id = entry.series.id
		local v6 = {
			Compact = object.compact,
			QuietRobux = true,
			Width = panelSize.X,
			OnBuy = function(p2: string)
				Purchases.prompt(p2, "RaidShop")
			end,
			Medals = 0
		}
		local medalIcon4 = boss3 and boss3.medalIcon or "krakenMedal"
		v6.Medals = {
			icon = not Kit.hasIcon(medalIcon4) and ((boss3 and boss3.id ~= Raid.defaultBoss or not Kit.hasIcon("raidMedal")) and "medalSilver" or "raidMedal") or medalIcon4,
			tint = medalTint(boss3), -- inferred equivalent call
			name = medalName(boss3), -- inferred equivalent call
			price = cratePrice(boss3), -- inferred equivalent call
			showHave = object.multi,
			get = function()
				return object:medals(boss3)
			end,
			empty = function()
				if object:bossOpen(boss3) then
					return nil
				end

				return {
					text = Raid.bossLockedText(boss3.id),
					line = `Earn {medalName(boss3)} in Raids`,
					icon = "lock",
					enabled = false
				} -- inferred equivalent call
			end,
			onOpen = function(p2)
				object:openWithMedals(boss3, p2)
			end
		}
		entry.panel = new(list, id, v6)

		entry.panel.root.Position = UDim2.fromOffset(g.PAD, (k - 1) * (panelSize.Y + 16))
	end

	object.panel = object.entries[1] and object.entries[1].panel
	object:refresh()
	return object
end

function RaidShop:bossOpen(p)
	local v3 = Admins.canCheat(Players.LocalPlayer) and workspace:GetAttribute("RaidLockPreview") ~= true
	return Raid.bossUnlocked(p.id, self.profile and self.profile.bestWave or 0, v3)
end

function RaidShop:createTabs(parent)
	local g = self.g
	self.tabs = {}
	local pad = g.PAD
	local function tab(data)
		local card = ShopParts.card({
			Position = UDim2.fromOffset(pad, g.SUB_Y),
			Size = UDim2.fromOffset(g.TAB_W, g.SUB_H),
			OnPress = function()
				if not data then
					self.lobbyView.toast:show("More bosses are coming soon!", color.accent)
				end
			end,
			Parent = parent
		})

		pad += g.TAB_W + 8
		local create = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(g.TAB_ICON, g.TAB_ICON),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,
			Parent = card.button
		})

		if data then
			local formatted = `ui_boss_{data.id}_tab`
			local formatted2 = `ui_boss_{data.id}`

			if PixelUi.sprite(formatted) then
				PixelUi.paint(create, formatted)
				create.ResampleMode = Enum.ResamplerMode.Pixelated
			elseif PixelUi.sprite(formatted2) then
				PixelUi.paint(create, formatted2)
				local imageRectOffset = create.ImageRectOffset
				local imageRectSize = create.ImageRectSize
				local v3 = math.min(g.TAB_ICON, imageRectSize.X, imageRectSize.Y)
				create.ImageRectOffset = imageRectOffset + Vector2.new(math.floor((imageRectSize.X - v3) / 2), 0)
				create.ImageRectSize = Vector2.new(v3, v3)
				create.ResampleMode = Enum.ResamplerMode.Pixelated
			elseif PixelUi.sprite("zombie_KrakenHead") then
				PixelUi.paint(create, "zombie_KrakenHead")
			end
		else
			Kit.setIcon(create, "lock")
		end

		local label = Kit.label
		local v3 = {
			Position = UDim2.fromOffset(12 + g.TAB_ICON, 0),
			Size = UDim2.new(1, -(18 + g.TAB_ICON), 1, 0),
			FontFace = font.heavy,
			TextSize = 0,
			Fit = 0,
			TextColor3 = 0,
			TextXAlignment = 0,
			Text = 0,
			Outline = 0,
			ZIndex = 2,
			Parent = 0
		}
		local textSize

		if data then
			textSize = g.SUB_TEXT + 2
		else
			textSize = g.SUB_TEXT
		end

		v3.TextSize = textSize
		v3.Fit = math.floor(g.SUB_TEXT * 0.7)
		local textColor = if data then color.text else color.textDim
		v3.TextColor3 = textColor
		v3.TextXAlignment = Enum.TextXAlignment.Left
		local text

		if data then
			text = shortName(data) -- inferred equivalent call
		else
			text = "Coming soon"
		end

		v3.Text = text
		v3.Outline = data ~= nil

		v3.Parent = card.button
		label(v3)

		card.setSelected(data ~= nil and data == self.boss)
		table.insert(self.tabs, card)
	end

	for _, boss in self.bosses do
		tab(boss)
	end

	tab(nil)
	local x = self.panelSize.X
	self.sub = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -g.PAD, 0, g.SUB_Y),
		Size = UDim2.fromOffset(x + g.PAD - pad - 8, g.SUB_H),
		FontFace = font.heavy,
		TextSize = g.SUB_TEXT,
		Fit = math.floor(g.SUB_TEXT * 0.7),
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "",
		Parent = parent
	})
end

function RaidShop:bossRecord(p)
	local raid = self.profile and self.profile.raid

	if type(raid) ~= "table" then
		return nil
	end

	local id = (p or self.boss) and (p or self.boss).id or "Kraken"

	if type(raid.bosses) == "table" and type(raid.bosses[id]) == "table" then
		return raid.bosses[id]
	end

	return if id == "Kraken" then raid else nil
end

function RaidShop:medals(p)
	local bossRecord = self:bossRecord(p)

	if bossRecord then
		return (math.max(0, (math.floor(tonumber(bossRecord.medals) or 0))))
	end

	return 0
end

function RaidShop:refresh()
	local medals = self:medals()
	self.chip.label.Text = tostring(medals)
	local bossRecord = self:bossRecord()
	local v3 = not bossRecord and 0 or math.max(0, (math.floor(tonumber(bossRecord.clears) or 0)))

	if self.sub then
		local sub = self.sub
		local text

		if v3 > 0 then
			text = `Raids cleared: {v3}`
		else
			text = `Earn {medalName(self.boss)} in Raids!` -- inferred equivalent call
		end

		sub.Text = text
	end

	for _, entry in self.entries do
		if not entry.panel then
			continue
		end

		if self.profile then
			entry.panel:setProfile(self.profile)
		else
			entry.panel:refresh()
		end
	end
end

function RaidShop:openWithMedals(p, value)
	local v3 = p or self.boss

	if self:medals(v3) < cratePrice(v3) then -- inferred equivalent call
		Sounds.play("Denied")
	else
		self.request:FireServer("RaidShop", {
			item = "Crate",
			boss = v3.id,
			count = value or 1
		})
	end
end

function RaidShop.onBought(p, p2): boolean
	local series = p2 and p2.series or p.series and p.series.id

	if series and p.lobbyView.menus.Crates then
		p.lobbyView:openMenu("Crates", series, (math.max(1, (math.floor(tonumber(p2 and p2.count) or 1)))))
		return true
	end

	return false
end

function RaidShop:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function RaidShop:open()
	self.profile = self.lobbyView.profile or self.profile
	self:refresh()
	self.shop.open()

	self.openToken = (self.openToken or 0) + 1
	local openToken = self.openToken
	task.spawn(function()
		local v3 = os.clock()

		while self.openToken == openToken and self:isOpen() and self.shop.root.Parent do
			task.wait()
			local now = os.clock()

			for _, entry in self.entries do
				if entry.panel then
					entry.panel:update(now - v3)
				end
			end

			v3 = now
		end
	end)
end

function RaidShop:close()
	self.openToken = (self.openToken or 0) + 1
	self.shop.close()
end

function RaidShop.isOpen(p)
	return p.shop.isOpen()
end

return RaidShop