local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local Create = require(script.Parent.Create)
local GuideCard = require(script.Parent.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local vector2 = Vector2.new(1000, 640)

local vector2_2 = Vector2.new(160, 46)
local v = 16 + vector2_2.Y + 10

local v2 = {
	WINDOW = Vector2.new(1200, 440),
	PAD = 12,
	GAP = 8,
	TAB_W = 240,
	TAB_H = 60,
	GRID_W = 752,
	CELL = 136,
	DETAIL_ICON = 88,
	TEXT = 30,
	CHIP_H = 34,
	NOTE_H = 34,
	ACTION_H = 64,
	STAT_ROW = 38
}

local v3 = { "Q", "E", "R" }
local v4 = {
	{ id = "Weapons", text = "Weapons", icon = "pistol" },
	{ id = "Gear", text = "Skills", icon = "turret" }
}

local clone = table.clone(Guns.list)
table.sort(clone, function(a, b): boolean
	local order = Guns.rarities[a.rarity].order
	local order2 = Guns.rarities[b.rarity].order

	if order ~= order2 then
		return order < order2
	end

	if a.slot ~= b.slot then
		return a.slot < b.slot
	end

	if (a.crate ~= nil) == (b.crate ~= nil) then
		return a.price < b.price
	end

	return b.crate ~= nil
end)

local UpgradeShop = {}
UpgradeShop.__index = UpgradeShop

function UpgradeShop.new(p, p2)
	local object = setmetatable({}, UpgradeShop)
	object.request = Net.get("Request")
	object.profile = p2.profile
	object.tab = "Weapons"
	object.selectedGun = nil
	object.time = 0
	object.guideGun = nil
	object.highlights = {}
	object.selectedGear = nil
	object.cells = {}
	local compact = Kit.compact()
	object.compact = compact
	local window = ShopParts.window

	local size = if compact then v2.WINDOW else vector2
	object.shop = window(p, {
		Name = "UpgradeShop",
		Title = "Upgrades",
		Icon = "upgrade",
		Size = size,
		Compact = compact,
		OnClose = function()
			object:close()
		end,
		Connections = p2.connections
	})

	local body = object.shop.body

	object.tabs = {}

	for k, v5 in v4 do
		local tabs = object.tabs
		local id = v5.id
		local button = Kit.button
		local position

		if compact then
			position = UDim2.fromOffset(v2.PAD + (k - 1) * (v2.TAB_W + v2.GAP), v2.PAD)
		else
			position = UDim2.fromOffset(20 + (k - 1) * (vector2_2.X + 10), 14)
		end

		local size2

		if compact then
			size2 = UDim2.fromOffset(v2.TAB_W, v2.TAB_H)
		else
			size2 = UDim2.fromOffset(vector2_2.X, vector2_2.Y)
		end

		tabs[id] = button({
			Position = position,
			Size = size2,
			Text = v5.text,
			Icon = v5.icon,
			IconSize = compact and 40 or nil,
			Kind = "secondary",
			TextSize = not compact and 20 or v2.TEXT,
			OnClick = function()
				object:selectTab(v5.id)
			end,
			Parent = body
		})
	end

	local v5

	if compact then
		v5 = v2.PAD + v2.TAB_H + v2.GAP
	else
		v5 = v
	end

	local inset = Kit.inset
	local v6 = {
		Position = UDim2.fromOffset(not compact and 20 or v2.PAD, v5),
		Size = 0,
		Parent = 0
	}
	local size2

	if compact then
		size2 = UDim2.new(0, v2.GRID_W, 1, -(v5 + v2.PAD))
	else
		size2 = UDim2.new(0, 560, 1, -(v + 20))
	end

	v6.Size = size2

	v6.Parent = body
	local parent = inset(v6)

	local v7 = {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -14, 1, -20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = compact and 10 or 6,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		Parent = parent
	}
	local cellSize

	if compact then
		cellSize = UDim2.fromOffset(v2.CELL, v2.CELL)
	else
		cellSize = UDim2.fromOffset(164, 164)
	end

	object.grid = Create("ScrollingFrame", v7, {
		Create("UIGridLayout", {
			CellSize = cellSize,
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 4)
		})
	})

	if compact then
		object:buildCompactDetail(body)
	else
		object:buildWideDetail(body)
	end

	local moneyButton = ShopParts.moneyButton
	local v8 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, compact and -8 or -16),
		Size = 0,
		Kind = "primary",
		Price = 0,
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local size3

	if compact then
		size3 = UDim2.new(1, -20, 0, v2.ACTION_H)
	else
		size3 = UDim2.new(1, -32, 0, 64)
	end

	v8.Size = size3

	v8.TextSize = not compact and 24 or v2.TEXT
	function v8.OnClick()
		if object.cover then
			ShopParts.buyCover(object.cover, nil)
		elseif object.shortMoney then
			ShopParts.goGetMoney(object.shortMoney)
		elseif object.tab == "Gear" then
			if object.selectedGear then
				object.request:FireServer("UpgradeGear", object.selectedGear)
			end
		elseif object.selectedGun then
			object.request:FireServer("UpgradeWeapon", object.selectedGun)
		end
	end
	v8.Parent = object.detail
	object.upgradeButton = moneyButton(v8)

	object.setCoverPrice = ShopParts.priceChip(object.upgradeButton, not compact and 24 or v2.TEXT)

	return object
end

function UpgradeShop:buildWideDetail(parent)
	local inset = Kit.inset({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 16),
		Size = UDim2.new(0, 380, 1, -36),
		Parent = parent
	})

	self.detailIcon = Kit.icon("pistol", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.fromOffset(136, 136),
		Parent = inset
	})

	self.detailName = Kit.label({
		Position = UDim2.fromOffset(8, 142),
		Size = UDim2.new(1, -16, 0, 32),
		FontFace = font.heavy,
		TextSize = 26,
		Fit = 18,
		Parent = inset
	})

	self.chipHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 178),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = inset
	})

	self.pips = ShopParts.levelPips({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 210),
		PipWidth = 44,
		PipHeight = 12,
		Parent = inset
	})

	self.statsHolder = Create("Frame", {
		Position = UDim2.fromOffset(20, 236),
		Size = UDim2.new(1, -40, 0, 150),
		BackgroundTransparency = 1,
		Parent = inset
	})

	self.note = Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -86),
		Size = UDim2.new(1, -32, 0, 22),
		FontFace = font.bold,
		TextSize = Kit.touchSize(15, 20),
		Fit = 12,
		TextColor3 = color.textDim,
		Parent = inset
	})

	self.detail = inset
end

function UpgradeShop:buildCompactDetail(parent)
	local v5 = v2.PAD * 2 + v2.GRID_W
	local inset = Kit.inset({
		Position = UDim2.fromOffset(v5, v2.PAD),
		Size = UDim2.new(1, -(v5 + v2.PAD), 1, -v2.PAD * 2),
		Parent = parent
	})

	self.detail = inset
	self.detailIcon = Kit.icon("pistol", {
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.fromOffset(v2.DETAIL_ICON, v2.DETAIL_ICON),
		Parent = inset
	})

	local v6 = v2.DETAIL_ICON + 20
	self.detailName = Kit.label({
		Position = UDim2.fromOffset(v6, 6),
		Size = UDim2.new(1, -(v6 + 10), 0, 40),
		FontFace = font.heavy,
		TextSize = v2.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 18,
		Parent = inset
	})

	self.chipHolder = Create("Frame", {
		Position = UDim2.fromOffset(v6, 50),
		Size = UDim2.fromOffset(0, v2.CHIP_H),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = inset
	})

	self.pips = ShopParts.levelPips({
		Position = UDim2.fromOffset(10, v2.DETAIL_ICON + 16),
		PipWidth = 52,
		PipHeight = 16,
		Parent = inset
	})

	local v7 = v2.DETAIL_ICON + 44
	local v8 = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, v7),
		Size = UDim2.new(1, -16, 1, -(v7 + v2.NOTE_H + v2.ACTION_H + 22)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 10,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		Parent = inset
	}, { Create("UIPadding", { PaddingRight = UDim.new(0, 14) }) })

	self.info = v8
	self.statsHolder = Create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = v8
	})

	self.note = Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -(v2.ACTION_H + 14)),
		Size = UDim2.new(1, -20, 0, v2.NOTE_H),
		FontFace = font.bold,
		TextSize = v2.TEXT,
		Fit = 14,
		TextColor3 = color.textDim,
		Parent = inset
	})
end

function UpgradeShop:selectTab(tab: string)
	if self.tab ~= tab then
		self.tab = tab
		self.grid.CanvasPosition = Vector2.zero
		self:refresh()
	end
end

function UpgradeShop:owns(p): boolean
	return if self.profile.weapons[p.id] then true else false
end

function UpgradeShop:fillCard(p, p2: string, text: string, p3: number, flag: boolean)
	local icon = Kit.icon
	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, self.compact and 8 or 12),
		Size = 0,
		ImageTransparency = 0,
		Parent = 0
	}
	local size

	if self.compact then
		size = UDim2.fromOffset(84, 84)
	else
		size = UDim2.fromOffset(92, 92)
	end

	v5.Size = size
	v5.ImageTransparency = flag and 0.6 or 0
	v5.Parent = p.button
	icon(p2, v5)

	if self.compact then
		if flag then
			Kit.icon("lock", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 96),
				Size = UDim2.fromOffset(30, 30),
				Parent = p.button
			})
		end
	else
		local label = Kit.label
		local v6 = {
			Position = UDim2.fromOffset(4, 104),
			Size = UDim2.new(1, -8, 0, 24),
			FontFace = font.heavy,
			Text = 0,
			TextSize = 0,
			Fit = 13,
			TextColor3 = 0,
			TextTruncate = 0,
			Parent = 0
		}

		if p3 > 0 then
			text = `{text} +{p3}`
		end

		v6.Text = text
		v6.TextSize = Kit.touchSize(18, 22)

		local textColor = if flag then color.textDim else color.text
		v6.TextColor3 = textColor
		v6.TextTruncate = Enum.TextTruncate.AtEnd
		v6.Parent = p.button
		label(v6)
	end
end

function UpgradeShop:createGunCell(data, layoutOrder: number)
	local owns = self:owns(data)
	local v5 = self.profile.levels[data.id] or 0
	local card = ShopParts.card({
		LayoutOrder = layoutOrder,
		Rarity = data.rarity,
		OnPress = function()
			self.selectedGun = data.id
			self:refresh()
		end,
		Parent = self.grid
	})

	card.setSelected(data.id == self.selectedGun)

	if owns and self.profile.loadout[data.slot] == data.id then
		local keyBadge = Kit.keyBadge
		local slot = tostring(data.slot)
		local v6 = {
			Position = UDim2.fromOffset(8, 8),
			Size = 0,
			TextSize = 0,
			ZIndex = 3,
			Parent = 0
		}
		local size

		if self.compact then
			size = UDim2.fromOffset(34, 34)
		else
			size = UDim2.fromOffset(22, 22)
		end

		v6.Size = size
		local textSize

		if self.compact then
			textSize = v2.TEXT
		else
			textSize = Kit.touchSize(14, 19)
		end

		v6.TextSize = textSize

		v6.Parent = card.button
		keyBadge(slot, v6)
	end

	self:fillCard(card, data.icon, data.name, v5, not owns)

	if owns then
		ShopParts.levelPips({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, self.compact and 104 or 136),
			PipWidth = self.compact and 20 or 24,
			PipHeight = self.compact and 16 or 10,
			Parent = card.button
		}).set(v5)
	elseif not self.compact then
		local v6 = data.crate and Crates.seriesOf(data.crate)
		Kit.label({
			Position = UDim2.fromOffset(4, 130),
			Size = UDim2.new(1, -8, 0, 20),
			FontFace = font.bold,
			Text = not v6 and "Buy in Guns" or v6.name,
			TextSize = Kit.touchSize(14, 19),
			Fit = 12,
			TextColor3 = color.textDim,
			Parent = card.button
		})
	end

	return card.button
end

function UpgradeShop:createGearCell(selectedGear: string, layoutOrder: number)
	local v5 = Gear[selectedGear]
	local profile = self.profile
	local usable = GearLevels.usable(selectedGear, profile.classes)
	local v6 = profile.gearLevels[selectedGear] or 0
	local card = ShopParts.card({
		LayoutOrder = layoutOrder,
		Rarity = v5.rarity,
		OnPress = function()
			self.selectedGear = selectedGear
			self:refresh()
		end,
		Parent = self.grid
	})

	card.setSelected(selectedGear == self.selectedGear)
	local class = Classes[profile.class]
	local index = class and table.find(class.gears, selectedGear)

	if index then
		local keyBadge = Kit.keyBadge
		local v7 = v3[index]
		local v8 = {
			Position = UDim2.fromOffset(8, 8),
			Size = 0,
			TextSize = 0,
			ZIndex = 3,
			Parent = 0
		}
		local size

		if self.compact then
			size = UDim2.fromOffset(34, 34)
		else
			size = UDim2.fromOffset(22, 22)
		end

		v8.Size = size
		local textSize

		if self.compact then
			textSize = v2.TEXT
		else
			textSize = Kit.touchSize(14, 19)
		end

		v8.TextSize = textSize

		v8.Parent = card.button
		keyBadge(v7, v8, InputMode.PAD.gear[index])
	end

	self:fillCard(card, v5.icon, v5.name, v6, not usable)

	if usable then
		ShopParts.levelPips({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, self.compact and 104 or 136),
			PipWidth = self.compact and 20 or 24,
			PipHeight = self.compact and 16 or 10,
			Parent = card.button
		}).set(v6)
	elseif not self.compact then
		local class2 = GearLevels.classOf(selectedGear)

		if PixelUi.on() and class2 then
			local parent = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 126),
				Size = UDim2.fromOffset(0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Parent = card.button
			}, { Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder
				}) })

			Kit.snapIcon(Kit.icon(Classes[class2].emblem, {
				Size = UDim2.fromOffset(26, 26),
				LayoutOrder = 1,
				Parent = parent
			}))

			Kit.label({
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = font.bold,
				Text = "Class",
				TextSize = Kit.touchSize(14, 19),
				TextColor3 = color.textDim,
				LayoutOrder = 2,
				Parent = parent
			})
		else
			Kit.label({
				Position = UDim2.fromOffset(4, 130),
				Size = UDim2.new(1, -8, 0, 20),
				FontFace = font.bold,
				Text = not class2 and "Locked" or `{Classes[class2].name} class`,
				TextSize = Kit.touchSize(14, 19),
				Fit = 12,
				TextColor3 = color.textDim,
				Parent = card.button
			})
		end
	end

	return card.button
end

function UpgradeShop:setGuide(guideGun: string?)
	if self.guideGun == guideGun then
		return
	end

	self.guideGun = guideGun

	if self:isOpen() then
		self:refresh()
	end
end

function UpgradeShop:refresh()
	local canvasPosition = self.grid.CanvasPosition
	self.shop.setMoney(self.profile.money)

	for _, highlight in self.highlights do
		highlight.destroy()
	end

	table.clear(self.highlights)

	for k, tab in self.tabs do
		tab.setKind(k == self.tab and "accent" or "secondary")
	end

	for _, cell in self.cells do
		cell:Destroy()
	end

	table.clear(self.cells)
	self.upgradeButton.face.SelectionOrder = 0

	if self.tab == "Gear" then
		self:refreshGear()
	else
		self:refreshWeapons()
	end

	self.grid.CanvasPosition = canvasPosition
end

function UpgradeShop:setAction(p: number?, flag: boolean, text: string?, text2: string)
	local upgradeButton = self.upgradeButton
	self.shortMoney = nil
	self.cover = nil
	self.setCoverPrice(nil)
	upgradeButton.setKind("primary")

	if text then
		self.note.Text = text
		self.note.TextColor3 = color.deny
		upgradeButton.setIcon("lock")
		upgradeButton.setText("LOCKED")
		upgradeButton.setEnabled(false)
	elseif flag or not p then
		self.note.Text = "Fully upgraded"
		self.note.TextColor3 = color.selected
		upgradeButton.setIcon(nil)
		upgradeButton.setText("MAX LEVEL")
		upgradeButton.setEnabled(false)
	else
		local shortMoney = p - self.profile.money
		local note = self.note

		if shortMoney > 0 then
			text2 = `You need {ShopParts.withCommas(shortMoney)} more money`
		end

		note.Text = text2
		local note2 = self.note
		local textColor

		if shortMoney > 0 then
			textColor = color.deny
		else
			textColor = color.textDim
		end

		note2.TextColor3 = textColor
		upgradeButton.setIcon("money")

		local formatted = `Costs {ShopParts.withCommas(p)} · You need {ShopParts.withCommas(shortMoney)} more`
		local cover

		if shortMoney > 0 and ShopParts.canGetMoney() then
			cover = ShopParts.coverPack(shortMoney)
		end

		if cover then
			self.cover = cover
			local coverNote = ShopParts.coverNote(cover)
			local note3 = self.note

			if coverNote then
				formatted = `{formatted} · {coverNote}`
			end

			note3.Text = formatted
			upgradeButton.setKind("buy")
			upgradeButton.setIcon(cover.starter and "starterPack" or "money")
			upgradeButton.setText(ShopParts.coverText(cover))
			self.setCoverPrice(cover.price)
			upgradeButton.setEnabled(true)
			ShopParts.offerCover(cover)
		elseif shortMoney > 0 and ShopParts.canGetMoney() then
			self.shortMoney = shortMoney
			self.note.Text = formatted
			upgradeButton.setKind("buy")
			upgradeButton.setText("Get Money")
			upgradeButton.setEnabled(true)
		else
			upgradeButton.setText(ShopParts.priceText(p, "  Upgrade"))
			upgradeButton.setEnabled(shortMoney <= 0)
		end
	end
end

function UpgradeShop:showStats(p)
	self.statsHolder:ClearAllChildren()
	ShopParts.statList(p, {
		Size = UDim2.fromScale(1, 0),
		RowHeight = not self.compact and 30 or v2.STAT_ROW,
		Split = self.compact and 0.38 or nil,
		TextSize = not self.compact and 17 or v2.TEXT,
		Parent = self.statsHolder
	})

	if self.info then
		self.info.CanvasPosition = Vector2.zero
	end
end

function UpgradeShop:refreshWeapons()
	local profile = self.profile

	if not (self.selectedGun and Guns.byId[self.selectedGun]) then
		for _, v5 in clone do
			if self:owns(v5) then
				self.selectedGun = v5.id
				break
			end
		end
	end

	local guideGun

	if self.guideGun and profile.weapons[self.guideGun] then
		guideGun = self.guideGun
	end

	for k, v5 in clone do
		if Crates.hidesGun(v5, Players.LocalPlayer, self:owns(v5)) then
			continue
		end

		local gunCell = self:createGunCell(v5, k)
		table.insert(self.cells, gunCell)

		if v5.id == guideGun and v5.id ~= self.selectedGun then
			table.insert(self.highlights, GuideCard.highlight(gunCell, nil, "none", 0, -4))
		end
	end

	local v5 = Guns.byId[self.selectedGun]

	if not v5 then
		return
	end

	local owns = self:owns(v5)
	local v6 = profile.levels[v5.id] or 0
	local v7 = Guns.maxLevel <= v6

	if v5.id == guideGun and not v7 then
		table.insert(self.highlights, GuideCard.highlight(self.upgradeButton.root, nil, "none", 0, 4))
		self.upgradeButton.face.SelectionOrder = -5
	end

	Kit.setIcon(self.detailIcon, v5.icon)
	self.detailIcon.ImageTransparency = owns and 0 or 0.5
	local detailName = self.detailName
	local text

	if v6 > 0 then
		text = `{v5.name} +{v6}`
	else
		text = v5.name
	end

	detailName.Text = text
	self.chipHolder:ClearAllChildren()
	local rarityChip = ShopParts.rarityChip
	local rarity = v5.rarity
	local size

	if self.compact then
		size = UDim2.fromOffset(0, v2.CHIP_H)
	end

	local textSize

	if self.compact then
		textSize = v2.TEXT
	end

	rarityChip(rarity, { Size = size, TextSize = textSize, Parent = self.chipHolder })

	self.pips.set(v6)
	local gunStats = ShopParts.gunStats
	local v8

	if not (v7 or not owns) then
		v8 = v6 + 1
	end

	self:showStats(gunStats(v5, v6, v8))

	local v9 = { `damage +{math.round(Guns.damagePerLevel * 100)}%` }

	for _, v10 in v5.upgrades or {} do
		local v11 = math.round(v10.step * 100)
		table.insert(v9, `{string.lower(v10.label)} {v11 < 0 and "-" or "+"}{math.abs(v11)}%`)
	end

	local v10

	if not v7 then
		v10 = Guns.upgradePrice(v5, v6)
	end

	local v11

	if not owns then
		if v5.crate then
			v11 = `Get the {v5.name} from the {Crates.seriesOf(v5.crate).name} to upgrade it`
		else
			v11 = `Buy the {v5.name} in Guns to upgrade it`
		end
	end

	self:setAction(v10, v7, v11, `+{v6 + 1}: {table.concat(v9, ", ")}`)
end

function UpgradeShop:refreshGear()
	local profile = self.profile

	if not (self.selectedGear and Gear[self.selectedGear]) then
		local class = Classes[profile.class]
		local selectedGear

		if class and class.gears[1] then
			selectedGear = class.gears[1]
		else
			selectedGear = GearLevels.order[1]
		end

		self.selectedGear = selectedGear
	end

	for k, v5 in GearLevels.order do
		local class = GearLevels.classOf(v5)

		if not (class and Crates.hides(Classes[class], Players.LocalPlayer)) then
			table.insert(self.cells, self:createGearCell(v5, k))
		end
	end

	local selectedGear = self.selectedGear
	local v5 = Gear[selectedGear]

	if not v5 then
		return
	end

	local usable = GearLevels.usable(selectedGear, profile.classes)
	local v6 = profile.gearLevels[selectedGear] or 0
	local v7 = GearLevels.maxLevel <= v6
	Kit.setIcon(self.detailIcon, v5.icon)
	self.detailIcon.ImageTransparency = usable and 0 or 0.5
	local detailName = self.detailName
	local text

	if v6 > 0 then
		text = `{v5.name} +{v6}`
	else
		text = v5.name
	end

	detailName.Text = text
	self.chipHolder:ClearAllChildren()
	local rarityChip = ShopParts.rarityChip
	local rarity = v5.rarity
	local size

	if self.compact then
		size = UDim2.fromOffset(0, v2.CHIP_H)
	end

	local textSize

	if self.compact then
		textSize = v2.TEXT
	end

	rarityChip(rarity, { Size = size, TextSize = textSize, Parent = self.chipHolder })

	self.pips.set(v6)
	local gearStats = ShopParts.gearStats
	local v8

	if not (v7 or not usable) then
		v8 = v6 + 1
	end

	self:showStats(gearStats(selectedGear, v6, v8))
	local class = GearLevels.classOf(selectedGear)
	local v9 = v5.upgrades and v5.upgrades[1]
	local v10

	if not v7 then
		v10 = GearLevels.upgradePrice(v5, v6)
	end

	local v11

	if not usable then
		v11 = `Unlock the {not class and "" or Classes[class].name} class to upgrade`
	end

	self:setAction(v10, v7, v11, not v9 and "" or `+{v6 + 1}: {string.lower(v9.label)} +{math.round(v9.step * 100)}%`)
end

function UpgradeShop:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function UpgradeShop:open(selectedGun: string?)
	ShopParts.resetShopOffers()

	if not selectedGun and self.guideGun and self.profile.weapons[self.guideGun] then
		selectedGun = self.guideGun
	end

	if selectedGun then
		self.tab = "Weapons"
		self.selectedGun = selectedGun
	end

	self:refresh()
	self.shop.open()
end

function UpgradeShop:update(p: number)
	self.time += p

	for _, highlight in self.highlights do
		highlight.update(self.time)
	end
end

function UpgradeShop.close(p)
	p.shop.close()
end

function UpgradeShop.isOpen(p)
	return p.shop.isOpen()
end

return UpgradeShop