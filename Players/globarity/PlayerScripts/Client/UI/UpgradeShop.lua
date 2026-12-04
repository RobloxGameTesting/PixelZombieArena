local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Daily = require(ReplicatedStorage.Shared.Defs.Daily)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local Create = require(script.Parent.Create)
local GuideCard = require(script.Parent.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Kit)
local ReforgePanel = require(script.Parent.ReforgePanel)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font

local Left = Enum.TextXAlignment.Left
local Right = Enum.TextXAlignment.Right

local v = {
	WINDOW = Vector2.new(1160, 640),
	PAD = 20,
	GAP = 14,
	LIST_W = 290,
	TAB = Vector2.new(140, 46),
	TAB_TEXT = 19,
	TAB_ICON = 30,
	TOP = 72,
	ROW_H = 56,
	ROW_TEXT = 18,
	SUB_TEXT = 14,
	DIVIDER_H = 26,
	DIVIDER_TEXT = 14,
	HEAD_TEXT = 22,
	STAT_TEXT = 18,
	STAT_ROW = 40,
	NOTE_TEXT = 16,
	NOTE_H = 24,
	ACTION_H = 62,
	ACTION_TEXT = 23
}

local v2 = {
	WINDOW = Vector2.new(1200, 440),
	PAD = 12,
	GAP = 10,
	LIST_W = 328,
	TAB = Vector2.new(160, 54),
	TAB_TEXT = 25,
	TAB_ICON = 32,
	TOP = 74,
	ROW_H = 64,
	ROW_TEXT = 27,
	SUB_TEXT = 21,
	DIVIDER_H = 34,
	DIVIDER_TEXT = 23,
	HEAD_TEXT = 27,
	STAT_TEXT = 25,
	STAT_ROW = 40,
	NOTE_TEXT = 22,
	NOTE_H = 28,
	ACTION_H = 62,
	ACTION_TEXT = 28
}

local clone = table.clone(Guns.list)
table.sort(clone, function(a, b): boolean
	if a.slot ~= b.slot then
		return a.slot < b.slot
	end

	local order = Guns.rarities[a.rarity].order
	local order2 = Guns.rarities[b.rarity].order

	if order ~= order2 then
		return order < order2
	end

	if (a.crate ~= nil) == (b.crate ~= nil) then
		return a.price < b.price
	end

	return b.crate ~= nil
end)

local v3 = {}
local v4 = {
	{ id = "Weapons", text = "Guns", icon = "pistol" },
	{ id = "Gear", text = "Skills", icon = "turret" }
}

local v5 = { "PISTOLS", "SHOTGUNS & SMGS", "RIFLES", "HEAVY GUNS" }
local v6 = { "Q", "E", "R" }
local v7 = false

for k in Classes do
	table.insert(v3, k)
end

table.sort(v3, function(a, b): boolean
	return Classes[a].order < Classes[b].order
end)

local UpgradeShop = {}
UpgradeShop.__index = UpgradeShop

local function windowSize(guiBase2d, touch: boolean)
	if not touch then
		return v.WINDOW
	end

	local v8

	if guiBase2d:IsA("GuiBase2d") and guiBase2d.AbsoluteSize.X > 0 then
		v8 = guiBase2d.AbsoluteSize
	else
		v8 = workspace.CurrentCamera.ViewportSize
	end

	if v8.X < 200 then
		return v2.WINDOW
	end

	local v9 = math.max(v8.X, v8.Y)
	local v10 = (math.min(v8.X, v8.Y) - math.max(Kit.topBarBottom(), 58) - 16) / (v9 - 16) * v2.WINDOW.X
	return Vector2.new(v2.WINDOW.X, (math.floor((math.clamp(v10, v2.WINDOW.Y, 640)))))
end

function UpgradeShop.new(p, lobbyView)
	local object = setmetatable({}, UpgradeShop)
	object.request = Net.get("Request")
	local profile = lobbyView.profile
	local today = Daily.today()
	object.profile = profile
	object.profileDay = today
	object.lobbyView = lobbyView
	object.tab = "Weapons"
	object.selectedGun = nil
	object.selectedClass = nil
	object.touch = Kit.isTouch()
	local v8 = if object.touch then v2 else v
	object.D = v8
	object.size = windowSize(p, object.touch)
	object.shop = ShopParts.window(p, {
		Name = "UpgradeShop",
		Title = "Upgrades",
		Icon = "upgrade",
		Size = object.size,
		Compact = object.touch,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body

	object.tabs = {}

	for k, v9 in v4 do
		object.tabs[v9.id] = Kit.button({
			Position = UDim2.fromOffset(v8.PAD + (k - 1) * (v8.LIST_W - v8.TAB.X), not object.touch and 14 or v8.PAD),
			Size = UDim2.fromOffset(v8.TAB.X, v8.TAB.Y),
			Text = v9.text,
			Icon = v9.icon,
			IconSize = v8.TAB_ICON,
			Kind = "secondary",
			TextSize = v8.TAB_TEXT,
			OnClick = function()
				object:selectTab(v9.id)
			end,
			Parent = body
		})
	end

	local inset = Kit.inset({
		Position = UDim2.fromOffset(v8.PAD, v8.TOP),
		Size = UDim2.new(0, v8.LIST_W, 1, -(v8.TOP + v8.PAD)),
		Parent = body
	})

	object.list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -12, 1, -16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = object.touch and 10 or 6,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		Parent = inset
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12)
		})
	})

	object.rows = {}
	object.listY = 0

	local v9 = v8.PAD * 2 + v8.LIST_W
	object.rightW = object.size.X - v9 - v8.PAD
	local create = Create("Frame", {
		Position = UDim2.fromOffset(v9, 0),
		Size = UDim2.new(0, object.rightW, 1, 0),
		BackgroundTransparency = 1,
		Parent = body
	})

	object:buildSkills(create)
	object:buildWeapons(create, body)

	return object
end

function UpgradeShop:buildHeader(parent)
	if self.touch then
		return nil
	end

	return {
		icon = Kit.icon("pistol", {
			Position = UDim2.fromOffset(0, 10),
			Size = UDim2.fromOffset(54, 54),
			Parent = parent
		}),
		label = Kit.label({
			Position = UDim2.fromOffset(66, 14),
			Size = UDim2.new(1, -66, 0, 46),
			FontFace = font.display,
			TextSize = 30,
			Fit = 20,
			Outline = 2,
			TextXAlignment = Left,
			Parent = parent
		})
	}
end

function UpgradeShop:buildSkills(parent)
	local d = self.D
	self.skillsPage = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = parent
	})
	self.skillsHeader = self:buildHeader(self.skillsPage)
	local v8 = if self.touch then d.PAD else d.TOP
	self.skillCards = Create("Frame", {
		Position = UDim2.fromOffset(0, v8),
		Size = UDim2.new(1, 0, 1, -(v8 + d.PAD)),
		BackgroundTransparency = 1,
		Parent = self.skillsPage
	})
end

function UpgradeShop:buildWeapons(parent, overlay)
	local d = self.D
	self.weaponsPage = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = parent
	})
	self.weaponsHeader = self:buildHeader(self.weaponsPage)
	local v8 = if self.touch then d.PAD else d.TOP
	local width = math.floor((self.rightW - d.GAP) / 2)

	local inset = Kit.inset({
		Position = UDim2.fromOffset(0, v8),
		Size = UDim2.new(0, width, 1, -(v8 + d.PAD)),
		Parent = self.weaponsPage
	})

	local v9 = self.touch and 44 or 40
	local pipWidth = self.touch and 18 or 22
	local marks = Reforge.on()
	self.gunHead = Kit.label({
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.new(1, -(Reforge.gunMax() * (pipWidth + 6) + 34), 0, v9),
		FontFace = font.heavy,
		Text = "UPGRADE",
		TextSize = d.HEAD_TEXT,
		Fit = self.touch and 19 or 14,
		TextColor3 = color.accent,
		TextXAlignment = Left,
		Parent = inset
	})

	self.pips = ShopParts.levelPips({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0, v9 / 2 + 8 + (marks and 7 or 0)),
		PipWidth = pipWidth,
		PipHeight = self.touch and 16 or 12,
		Marks = marks,
		Parent = inset
	})

	local v10 = v9 + 16
	self.statsBottom = v10 + d.NOTE_H + d.ACTION_H + 24
	self.stats = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(16, v10),
		Size = UDim2.new(1, -26, 1, -self.statsBottom),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = self.touch and 8 or 5,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Selectable = false,
		Parent = inset
	})

	self.note = Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -(d.ACTION_H + 14)),
		Size = UDim2.new(1, -28, 0, d.NOTE_H),
		FontFace = font.bold,
		TextSize = d.NOTE_TEXT,
		Fit = self.touch and 17 or 12,
		TextColor3 = color.textDim,
		Parent = inset
	})

	self.opens = Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -(d.ACTION_H + 13)),
		Size = UDim2.new(1, -28, 0, d.NOTE_H),
		FontFace = font.heavy,
		TextSize = d.NOTE_TEXT + 2,
		Fit = self.touch and 17 or 12,
		TextColor3 = Color3.fromRGB(155, 232, 255),
		Visible = false,
		Parent = inset
	})

	self.rangeH = self.touch and 52 or 44
	self.rangeButton = Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.new(1, -24, 0, self.rangeH),
		Kind = "secondary",
		Text = "Try at Range",
		TextSize = self.touch and 25 or 18,
		Visible = false,
		OnClick = function()
			local selectedGun = self.selectedGun

			if selectedGun then
				self.lobbyView:tryAtRange(selectedGun, { menu = "UpgradeShop", id = selectedGun })
			end
		end,
		Parent = inset
	})

	self.rangeScale = Create("UIScale", { Parent = self.rangeButton.root })
	self.upgradeButton = ShopParts.moneyButton({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -24, 0, d.ACTION_H),
		Kind = "primary",
		Price = 0,
		TextSize = d.ACTION_TEXT,
		OnClick = function()
			local upgradePrice = self.upgradePrice
			local v11 = self.selectedGun and Guns.byId[self.selectedGun]

			if not (upgradePrice and v11) then
				return
			end

			local v12 = self.profile.levels[v11.id] or 0

			if upgradePrice <= self.profile.money then
				self:upgrade("UpgradeWeapon", v11.id, v12)
			else
				self:confirmShort("Gun", v11.icon, v11.name, v11.rarity, v12, upgradePrice, function()
					self:upgrade("UpgradeWeapon", v11.id, v12)
				end)
			end
		end,
		Parent = inset
	})

	self.sidePanel = Kit.inset({
		Position = UDim2.fromOffset(width + d.GAP, v8),
		Size = UDim2.new(0, width, 1, -(v8 + d.PAD)),
		Parent = self.weaponsPage
	})

	if Reforge.on() then
		self.reforge = ReforgePanel.new({
			parent = self.sidePanel,
			width = width,
			profileDay = function()
				return self.profileDay
			end,
			onNotice = function(p: string)
				task.delay(0.6, function()
					if self:isOpen() and self.lobbyView.toast then
						self.lobbyView.toast:show(p, color.accent)
					end
				end)
			end,
			height = self.size.Y - 56 - v8 - d.PAD,
			overlay = overlay,
			overlayHeight = self.size.Y - 56,
			overlayWidth = self.size.X,
			touch = self.touch,
			request = self.request,
			onShown = function()
				self:refresh()
			end,
			onFirstElement = function()
				self:pulseRange()
			end,
			onOpenGun = function(selectedGun: string)
				self.selectedGun = selectedGun
				self:refresh()
			end
		})
	end

	self.showcase = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = self.sidePanel
	})
	local v11 = self.touch and 200 or 260
	self.showcaseIcon = Kit.icon("pistol", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -30),
		Size = UDim2.fromOffset(v11, v11),
		Parent = self.showcase
	})

	self.chipHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = self.showcase
	})
end

function UpgradeShop:selectTab(tab: string)
	if self.tab ~= tab then
		self.tab = tab
		self.list.CanvasPosition = Vector2.zero
		self:focusPending()
		self:refresh()
	end
end

function UpgradeShop:focusPending()
	local pending = self.reforge and self.profile.reforge and self.profile.reforge.pending

	if pending and self.tab == "Weapons" and Guns.byId[pending.gun] then
		self.selectedGun = pending.gun
	end
end

function UpgradeShop:owns(p): boolean
	return if self.profile.weapons[p.id] then true else false
end

function UpgradeShop:addDivider(text: string)
	local d = self.D
	local label = Kit.label({
		Size = UDim2.new(1, 0, 0, d.DIVIDER_H),
		LayoutOrder = #self.rows + 1,
		Text = text,
		FontFace = font.heavy,
		TextSize = d.DIVIDER_TEXT,
		TextColor3 = color.textDim,
		TextXAlignment = Left,
		Parent = self.list
	})

	table.insert(self.rows, label)
	self.listY += d.DIVIDER_H + 8
end

function UpgradeShop:addRow(data)
	local d = self.D
	local ROW_H = d.ROW_H
	local card = ShopParts.card({
		Size = UDim2.new(1, 0, 0, ROW_H),
		LayoutOrder = #self.rows + 1,
		Rarity = data.rarity,
		OnPress = data.onPress,
		Parent = self.list
	})

	card.setSelected(data.selected)

	if data.selected then
		self.selectedY = self.listY
		card.button.SelectionOrder = -1
	end

	local v8 = ROW_H - (data.snap and 18 or 14)
	local icon = Kit.icon(data.icon, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(v8, v8),
		ImageTransparency = data.dim and 0.6 or 0,
		Parent = card.button
	})

	if data.snap then
		Kit.snapIcon(icon)
	end

	local v9

	if data.value then
		v9 = self.touch and 72 or 54
	else
		v9 = data.dim and 40 or 10
	end

	local v10 = v8 + 16
	local powers = data.powers or {}
	local v11 = self.touch and 28 or 24
	local v12 = d.LIST_W - 30 - (v10 + v9 + 8)
	local v13

	if #powers > 0 then
		v13 = v12 < #data.title * d.ROW_TEXT * 0.44 * 0.95 + #powers * (v11 + 4) + 2
	else
		v13 = false
	end

	local sub

	if not v13 then
		sub = data.sub
	end

	local label = Kit.label
	local v14 = {
		Position = UDim2.fromOffset(v10, (sub or v13) and 5 or 0),
		Size = UDim2.new(1, -(v10 + v9 + 8), (sub or v13) and 0.54 or 1, (sub or v13) and -5 or 0),
		Text = data.title,
		FontFace = font.heavy,
		TextSize = d.ROW_TEXT,
		Fit = self.touch and 19 or 12,
		TextXAlignment = Left,
		TextColor3 = 0,
		Parent = 0
	}

	local textColor = if data.dim then color.textDim else color.text
	v14.TextColor3 = textColor
	v14.Parent = card.button
	local v15 = label(v14)

	if v13 then
		local v16 = self.touch and 26 or 22
		local v17

		if data.sub then
			Kit.icon("check", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, v10, 0.76, -2),
				Size = UDim2.fromOffset(v16, v16),
				Parent = card.button
			})

			v17 = v10 + (v16 + 6)
		else
			v17 = v10
		end

		ReforgePanel.itemRow(powers, v16, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, v17, 0.76, -2),
			Parent = card.button
		})
	elseif #powers > 0 then
		ReforgePanel.nameIcons(v15, powers, v11)
	end

	if sub then
		local label2 = Kit.label
		local v16 = {
			Position = UDim2.new(0, v10, 0.54, 0),
			Size = UDim2.new(1, -(v10 + v9 + 8), 0.46, -4),
			Text = sub,
			FontFace = font.bold,
			TextSize = d.SUB_TEXT,
			Fit = self.touch and 18 or 12,
			TextXAlignment = Left,
			TextColor3 = 0,
			Parent = 0
		}
		local textColor2

		if data.dim then
			textColor2 = color.textDim
		else
			textColor2 = color.accent
		end

		v16.TextColor3 = textColor2
		v16.Parent = card.button
		label2(v16)
	end

	if data.value then
		Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, data.ready and 5 or 0),
			Size = UDim2.new(0, v9, data.ready and 0.54 or 1, data.ready and -5 or 0),
			Text = data.value,
			FontFace = font.display,
			TextSize = d.ROW_TEXT - 1,
			Fit = self.touch and 18 or 12,
			TextXAlignment = Right,
			TextColor3 = data.valueColor or color.textDim,
			Parent = card.button
		})

		if data.ready then
			Kit.label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0.54, 0),
				Size = UDim2.new(0, v9, 0.46, -4),
				Text = "Ready",
				FontFace = font.bold,
				TextSize = d.SUB_TEXT,
				Fit = self.touch and 18 or 12,
				TextXAlignment = Right,
				TextColor3 = color.clear,
				Parent = card.button
			})
		end
	elseif data.dim then
		Kit.icon("lock", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			Parent = card.button
		})
	end

	table.insert(self.rows, card.button)
	self.listY += ROW_H + 8
end

function UpgradeShop:refresh()
	local canvasPosition = self.list.CanvasPosition
	self.shop.setMoney(self.profile.money)

	for k, tab in self.tabs do
		tab.setKind(k == self.tab and "accent" or "secondary")
	end

	for _, row in self.rows do
		row:Destroy()
	end

	table.clear(self.rows)
	self.listY = 4
	self.selectedY = 0
	local visible = self.tab == "Gear"
	self.skillsPage.Visible = visible
	self.weaponsPage.Visible = not visible

	if visible then
		self:refreshSkills()
	else
		self:refreshWeapons()
	end

	self.list.CanvasPosition = canvasPosition
	self:hideGuide()
end

function UpgradeShop:setAction(upgradePrice: number?, flag: boolean, text: string?, text2: string, p: number?)
	local upgradeButton = self.upgradeButton
	local d = self.D
	local visible

	if p == nil then
		visible = false
	else
		visible = not (flag or text)
	end

	local v8 = not visible and 0 or d.NOTE_H
	self.opens.Visible = visible

	if visible then
		self.opens.Text = `and opens slot {p}!`
	end

	self.note.Position = UDim2.new(0, 14, 1, -(d.ACTION_H + 14 + v8))
	local v9 = not self.rangeButton.root.Visible and 0 or self.rangeH + 8
	self.rangeButton.root.Position = UDim2.new(0.5, 0, 1, -(d.ACTION_H + 14 + d.NOTE_H + 4 + v8))
	self.stats.Size = UDim2.new(1, -26, 1, -(self.statsBottom + v8 + v9))
	self.upgradePrice = upgradePrice
	upgradeButton.setKind("primary")

	if text then
		self.upgradePrice = nil
		self.note.Text = text
		self.note.TextColor3 = color.deny
		upgradeButton.setIcon("lock")
		upgradeButton.setText("LOCKED")
		upgradeButton.setEnabled(false)
	elseif flag or not upgradePrice then
		self.note.Text = "Fully upgraded"
		self.note.TextColor3 = color.selected
		upgradeButton.setIcon(nil)
		upgradeButton.setText("MAX LEVEL")
		upgradeButton.setEnabled(false)
	else
		local v10 = upgradePrice - self.profile.money
		local note = self.note

		if v10 > 0 then
			text2 = `You need {ShopParts.withCommas(v10)} more money`
		end

		note.Text = text2
		local note2 = self.note
		local textColor

		if v10 > 0 then
			textColor = color.deny
		else
			textColor = color.textDim
		end

		note2.TextColor3 = textColor
		upgradeButton.setIcon("money")
		upgradeButton.setKind(v10 > 0 and "secondary" or "primary")
		upgradeButton.setText(ShopParts.priceText(upgradePrice, "  Upgrade"))
		upgradeButton.setEnabled(v10 <= 0 or ShopParts.canGetMoney())
	end
end

function UpgradeShop:confirmShort(place: string, icon: string, p: string, rarity: string, p2: number, price: number, onConfirm)
	ShopParts.confirm(self.shop.window.root, {
		Place = place,
		Icon = icon,
		Name = `{p} +{p2 + 1}`,
		Rarity = rarity,
		Description = `Upgrade to level {p2 + 1}`,
		Price = price,
		Money = self.profile.money,
		OnConfirm = onConfirm
	})
end

function UpgradeShop:readyGun()
	local profile = self.profile
	local v8 = nil
	local v9 = nil

	for _, v10 in profile.loadout do
		local v11 = Guns.byId[v10]
		local v12 = profile.levels[v10] or 0

		if not (v11 and self:owns(v11) and v12 < Reforge.gunMax()) then
			continue
		end

		local upgradePrice = Guns.upgradePrice(v11, v12)

		if not (upgradePrice <= profile.money and (not v8 or upgradePrice < v8)) then
			continue
		end

		v9 = v10
		v8 = upgradePrice
	end

	return v9
end

function UpgradeShop:addGunRow(data, flag: boolean, ready: boolean)
	local owns = self:owns(data)
	local v8 = self.profile.levels[data.id] or 0
	local v9 = data.crate and Crates.seriesOf(data.crate)
	local sub

	if owns then
		sub = flag and "EQUIPPED" or nil
	else
		sub = not v9 and "Buy in Guns" or v9.name
	end

	local v10 = {
		icon = data.icon,
		title = data.name,
		sub = sub,
		powers = self:itemsOf(data),
		value = 0,
		valueColor = 0,
		ready = 0,
		dim = 0,
		selected = 0,
		rarity = 0,
		onPress = 0
	}
	local v11

	if owns then
		v11 = `+{v8}`
	end

	v10.value = v11
	local valueColor

	if Reforge.gunMax() <= v8 then
		valueColor = color.selected
	end

	v10.valueColor = valueColor
	v10.ready = ready
	v10.dim = not owns
	v10.selected = data.id == self.selectedGun
	v10.rarity = data.rarity
	function v10.onPress()
		self.selectedGun = data.id
		self:refresh()
	end

	self:addRow(v10)
end

function UpgradeShop:refreshWeapons()
	local d = self.D
	local profile = self.profile

	if not (self.selectedGun and Guns.byId[self.selectedGun]) then
		self.selectedGun = profile.loadout[1]

		if not (self.selectedGun and Guns.byId[self.selectedGun]) then
			for _, v8 in clone do
				if self:owns(v8) then
					self.selectedGun = v8.id
					break
				end
			end
		end
	end

	local readyGun = self:readyGun()

	for k, v8 in v5 do
		local v9 = profile.loadout[k]
		local v10 = false
		local function add(p, p2) -- 2 equivalent calls inferred from this helper
			if not v10 then
				v10 = true
				self:addDivider(v8)
			end

			self:addGunRow(p, p2, p.id == readyGun)
		end
		local v11 = v9 and Guns.byId[v9]

		if v11 and self:owns(v11) then
			add(v11, true) -- inferred equivalent call
		end

		for _, v12 in clone do
			if v12.slot == k and self:owns(v12) and v12 ~= v11 then
				add(v12, false) -- inferred equivalent call
			end
		end
	end

	local v8 = {}

	for _, v9 in clone do
		if self:owns(v9) or Crates.hidesGun(v9, Players.LocalPlayer, false) then
			continue
		end

		table.insert(v8, v9)
	end

	if #v8 > 0 then
		self:addDivider(`NOT OWNED ({#v8})`)

		for _, v9 in v8 do
			self:addGunRow(v9, false, false)
		end
	end

	local v9 = Guns.byId[self.selectedGun]

	if not v9 then
		return
	end

	local owns = self:owns(v9)
	local v10 = profile.levels[v9.id] or 0
	local v11 = Reforge.gunMax() <= v10

	if self.weaponsHeader then
		Kit.setIcon(self.weaponsHeader.icon, v9.icon)
		self:refreshTitle()
	else
		self.gunHead.Text = v9.name
	end

	self.pips.set(v10)
	local pending = profile.reforge and profile.reforge.pending
	local root = self.rangeButton.root
	local visible = owns

	if visible then
		visible = not pending or pending.gun ~= v9.id
	end

	root.Visible = visible

	for _, guiObject in self.stats:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local statList = ShopParts.statList
	local gunStats = ShopParts.gunStats
	local v12

	if not (v11 or not owns) then
		v12 = v10 + 1
	end

	statList(gunStats(v9, v10, v12, self:powerOf(v9)), {
		Size = UDim2.new(1, self.touch and -20 or -14, 0, 0),
		RowHeight = d.STAT_ROW,
		TextSize = d.STAT_TEXT,
		Split = 0.42,
		Parent = self.stats
	})

	if self.shownGun ~= v9.id then
		self.shownGun = v9.id
		self.stats.CanvasPosition = Vector2.zero
	end

	local v13

	if self.reforge == nil then
		v13 = false
	else
		v13 = profile.reforge ~= nil
	end

	local v14 = { `damage +{math.round(Guns.damagePerLevel * 100)}%` }
	local v15 = Guns.at(v9, v10)
	local v16 = Guns.at(v9, v10 + 1)

	for _, v17 in v9.upgrades or {} do
		if v15[v17.stat] == v16[v17.stat] then
			continue
		end

		local v18 = math.round(v17.step * 100)
		table.insert(v14, `{string.lower(v17.label)} {v18 < 0 and "-" or "+"}{math.abs(v18)}%`)
	end

	local v17

	if not v11 then
		v17 = Guns.upgradePrice(v9, v10)
	end

	local v18

	if not owns then
		if v9.crate then
			v18 = `Get the {v9.name} from the {Crates.seriesOf(v9.crate).name} to upgrade it`
		else
			v18 = `Buy the {v9.name} in Guns to upgrade it`
		end
	end

	local formatted = `+{v10 + 1}: {table.concat(v14, ", ")}`
	local v19

	if v13 then
		v19 = table.find(Reforge.slotLevels, v10 + 1)
	end

	self:setAction(v17, v11, v18, formatted, v19)

	self.showcase.Visible = not v13

	if v13 then
		self.reforge:set(profile, v9, v10, owns)
		return
	end

	Kit.setIcon(self.showcaseIcon, v9.icon)
	self.showcaseIcon.ImageTransparency = owns and 0 or 0.5
	self.chipHolder:ClearAllChildren()
	ShopParts.rarityChip(v9.rarity, {
		TextSize = self.touch and 24 or 16,
		Parent = self.chipHolder
	})
end

function UpgradeShop:itemsOf(p)
	if self.reforge and self.profile.reforge and self:owns(p) then
		return ReforgePanel.itemsOf(self:powerOf(p), self.profile.levels[p.id] or 0, true)
	end

	return {}
end

function UpgradeShop:powerOf(p)
	if self.reforge and self.reforge:isHiding(p) then
		return self.reforge.before
	end

	local reforge = Reforge.on() and self.profile.reforge

	if reforge and self:owns(p) then
		return reforge.guns[p.id]
	end

	return nil
end

function UpgradeShop:refreshTitle()
	local v8 = Guns.byId[self.selectedGun]

	if not (self.weaponsHeader and v8) then
		return
	end

	local v9 = self.profile.levels[v8.id] or 0
	local power = self:powerOf(v8)
	local text

	if power then
		text = Reforge.gunName(v8, power.traits or power.id)
	else
		text = v8.name
	end

	local label = self.weaponsHeader.label

	if v9 > 0 then
		text = `{text} +{v9}`
	end

	label.Text = text
	ReforgePanel.nameIcons(self.weaponsHeader.label, ReforgePanel.itemsOf(power, v9), 30)
end

function UpgradeShop:classProgress(p: string)
	local total = 0
	local total2 = 0

	for _, gear in Classes[p].gears do
		if not (Gear[gear] and Gear[gear].upgrades) then
			continue
		end

		total += self.profile.gearLevels[gear] or 0
		total2 += GearLevels.maxLevel
	end

	return total, total2
end

function UpgradeShop:addClassRow(selectedClass: string, flag: boolean, flag2: boolean)
	local class = Classes[selectedClass]
	local classProgress, v8 = self:classProgress(selectedClass)
	local v9 = {
		icon = class.emblem,
		title = class.name,
		sub = flag and "IN USE" or nil,
		value = 0,
		valueColor = 0,
		dim = 0,
		selected = 0,
		rarity = 0,
		snap = true,
		onPress = 0
	}
	local v10

	if flag2 then
		v10 = v8 <= classProgress and "MAX" or `{classProgress}/{v8}`
	end

	v9.value = v10
	local valueColor

	if v8 <= classProgress then
		valueColor = color.selected
	end

	v9.valueColor = valueColor
	v9.dim = not flag2
	v9.selected = selectedClass == self.selectedClass
	v9.rarity = class.rarity

	function v9.onPress()
		self.selectedClass = selectedClass
		self:refresh()
	end

	self:addRow(v9)
end

function UpgradeShop:refreshSkills()
	local profile = self.profile

	if not (self.selectedClass and Classes[self.selectedClass]) then
		local selectedClass

		if Classes[profile.class] then
			selectedClass = profile.class
		else
			selectedClass = v3[1]
		end

		self.selectedClass = selectedClass
	end

	local v8 = {}
	local v9 = {}
	local v10 = {}

	for _, v11 in v3 do
		local classProgress, v12 = self:classProgress(v11)

		if not (v12 ~= 0 and v11 ~= profile.class) then
			continue
		end

		if profile.classes[v11] then
			local v13 = if v12 <= classProgress then v8 else v9
			table.insert(v13, v11)
		elseif not Crates.hides(Classes[v11], Players.LocalPlayer) then
			table.insert(v10, v11)
		end
	end

	if Classes[profile.class] then
		self:addClassRow(profile.class, true, true)
	end

	for _, v11 in v9 do
		self:addClassRow(v11, false, true)
	end

	for _, v11 in v8 do
		self:addClassRow(v11, false, true)
	end

	if #v10 > 0 then
		self:addDivider(`NOT OWNED ({#v10})`)

		for _, v11 in v10 do
			self:addClassRow(v11, false, false)
		end
	end

	local class = Classes[self.selectedClass]
	local v11 = profile.classes[self.selectedClass] and true or false

	if self.skillsHeader then
		Kit.setIcon(self.skillsHeader.icon, class.emblem)
		Kit.snapIcon(self.skillsHeader.icon)
		self.skillsHeader.label.Text = class.name
	end

	self.skillCards:ClearAllChildren()
	self.skillButtons = {}
	local gap = self.D.GAP
	local v12 = math.floor((self.rightW - gap * (#v6 - 1)) / #v6)

	for k, gear in class.gears do
		if Gear[gear] and Gear[gear].upgrades then
			self:createSkillCard(gear, k, class, v11, (k - 1) * (v12 + gap), v12)
		end
	end
end

function UpgradeShop:createSkillCard(p: string, p2: number, p3, flag: boolean, p4: number, p5: number)
	local d = self.D
	local touch = self.touch
	local profile = self.profile
	local v8 = Gear[p]
	local v9 = profile.gearLevels[p] or 0
	local v10 = GearLevels.maxLevel <= v9
	local button = ShopParts.card({
		Position = UDim2.fromOffset(p4, 0),
		Size = UDim2.new(0, p5, 1, 0),
		Rarity = v8.rarity,
		Selectable = false,
		Parent = self.skillCards
	}).button
	local v11 = touch and 76 or 110
	local icon = Kit.icon
	local icon2 = v8.icon
	local anchorPoint

	if touch then
		anchorPoint = Vector2.zero
	else
		anchorPoint = Vector2.new(0.5, 0)
	end

	local position

	if touch then
		position = UDim2.fromOffset(40, 12)
	else
		position = UDim2.new(0.5, 0, 0, 14)
	end

	icon(icon2, {
		AnchorPoint = anchorPoint,
		Position = position,
		Size = UDim2.fromOffset(v11, v11),
		ImageTransparency = flag and 0 or 0.5,
		Parent = button
	})
	local v12 = touch and 34 or 26
	Kit.keyBadge(v6[p2], {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(v12, v12),
		TextSize = touch and 24 or 16,
		ZIndex = 4,
		Parent = button
	}, InputMode.PAD.gear[p2])
	local label = Kit.label
	local position2

	if touch then
		position2 = UDim2.fromOffset(122, 8)
	else
		position2 = UDim2.fromOffset(8, 128)
	end

	local size

	if touch then
		size = UDim2.new(1, -130, 0, 84)
	else
		size = UDim2.new(1, -16, 0, 32)
	end

	local text

	if v9 > 0 then
		text = `{v8.name} +{v9}`
	else
		text = v8.name
	end

	local v13 = {
		Position = position2,
		Size = size,
		Text = text,
		FontFace = font.heavy,
		TextSize = touch and 28 or 22,
		TextWrapped = touch,
		Fit = touch and 21 or 14,
		TextXAlignment = 0,
		Parent = 0
	}
	local textXAlignment

	if touch then
		textXAlignment = Left
	else
		textXAlignment = Enum.TextXAlignment.Center
	end

	v13.TextXAlignment = textXAlignment
	v13.Parent = button
	label(v13)

	ShopParts.levelPips({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, touch and 100 or 170),
		PipWidth = touch and 42 or 36,
		PipHeight = touch and 16 or 12,
		Count = GearLevels.maxLevel,
		Parent = button
	}).set(v9)

	local gearStats = ShopParts.gearStats
	local v14

	if not (v10 or not flag) then
		v14 = v9 + 1
	end

	local v15 = gearStats(p, v9, v14)
	local v16 = touch and 126 or 198
	local v17 = d.NOTE_H + d.ACTION_H + 22
	local parent = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(14, v16),
		Size = UDim2.new(1, -20, 1, -(v16 + v17)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = touch and 6 or 4,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Selectable = false,
		Parent = button
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", { PaddingRight = UDim.new(0, 8) })
	})
	local v18 = touch and 28 or 22
	local v19 = touch and 34 or 28

	for i = 1, math.min(#v8.upgrades, #v15) do
		local v20 = v15[i]
		local parent2 = Create("Frame", {
			Size = UDim2.new(1, 0, 0, v18 + v19),
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Parent = parent
		})

		Kit.label({
			Size = UDim2.new(1, 0, 0, v18),
			FontFace = font.medium,
			Text = v20.name,
			TextSize = touch and 23 or 16,
			Fit = touch and 19 or 12,
			TextColor3 = color.textDim,
			TextXAlignment = Left,
			Parent = parent2
		})

		local label2 = Kit.label
		local v21 = {
			Position = UDim2.fromOffset(0, v18),
			Size = UDim2.new(1, 0, 0, v19),
			FontFace = font.heavy,
			RichText = true,
			Text = 0,
			TextSize = 0,
			Fit = 0,
			TextXAlignment = 0,
			Parent = 0
		}
		local text2

		if v20.nextValue then
			text2 = `{v20.value}  <font color="#7CE08A">→ {v20.nextValue}</font>`
		else
			text2 = v20.value
		end

		v21.Text = text2
		v21.TextSize = touch and 28 or 21
		v21.Fit = touch and 20 or 13
		v21.TextXAlignment = Left
		v21.Parent = parent2
		label2(v21)
	end

	local text2 = ""
	local textColor = color.textDim
	local price

	if v10 or not flag then
		price = nil
	else
		price = GearLevels.upgradePrice(v8, v9)
	end

	local v20 = not price and 0 or price - profile.money

	if flag then
		if v10 then
			textColor = color.selected
			text2 = "Fully upgraded"
		elseif v20 > 0 then
			text2 = `Need {ShopParts.withCommas(v20)} more`
			textColor = color.deny
		end
	else
		text2 = `Unlock {p3.name} first`
		textColor = color.deny
	end

	Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -(d.ACTION_H + 16)),
		Size = UDim2.new(1, -20, 0, d.NOTE_H),
		FontFace = font.bold,
		Text = text2,
		TextSize = d.NOTE_TEXT,
		Fit = touch and 17 or 12,
		TextColor3 = textColor,
		Parent = button
	})

	local moneyButton = ShopParts.moneyButton({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.new(1, -24, 0, d.ACTION_H),
		Kind = v20 > 0 and "secondary" or "primary",
		Price = price or 0,
		TextSize = d.ACTION_TEXT,
		OnClick = function()
			if not price then
				return
			end

			if v20 <= 0 then
				self:upgrade("UpgradeGear", p, v9)
			else
				self:confirmShort("Skill", v8.icon, v8.name, v8.rarity, v9, price, function()
					self:upgrade("UpgradeGear", p, v9)
				end)
			end
		end,
		Parent = button
	})

	if price and v20 <= 0 then
		table.insert(self.skillButtons, { root = moneyButton.root, price = price })
	end

	if flag then
		if v10 then
			moneyButton.setIcon(nil)
			moneyButton.setText("MAX LEVEL")
			moneyButton.setEnabled(false)
		elseif v20 > 0 and not ShopParts.canGetMoney() then
			moneyButton.setEnabled(false)
		end
	else
		moneyButton.setIcon("lock")
		moneyButton.setText("LOCKED")
		moneyButton.setEnabled(false)
	end
end

function UpgradeShop:upgrade(p: string, id: string, level: number)
	local now = os.clock()

	if self.upgradeSent and now - self.upgradeSent < 4 or now - (self.upgradeDone or 0) < 0.8 then
		return
	end

	local v8

	if p == "UpgradeWeapon" then
		v8 = self.profile.levels[id]
	else
		v8 = self.profile.gearLevels[id]
	end

	if (v8 or 0) ~= level then
		return
	end

	self.guide = nil
	self:hideGuide()
	self.upgradeSent = now
	self.request:FireServer(p, { id = id, level = level })
end

function UpgradeShop:onUpgradeResult()
	if self.upgradeSent then
		local now = os.clock()
		self.upgradeSent = nil
		self.upgradeDone = now
	end
end

function UpgradeShop:setProfile(profile)
	local v8 = self.profile and UpgradeShop.firstReforge(self.profile)
	local today = Daily.today()
	self.profile = profile
	self.profileDay = today

	if self:isOpen() then
		if v8 or not UpgradeShop.firstReforge(profile) then
			if self.guide and self.guide.kind == "reforge" and not UpgradeShop.firstReforge(profile) then
				self.guide = nil
			end
		else
			self.guide = { kind = "reforge" }
		end

		self:refresh()
	end
end

function UpgradeShop.onReforgeResult(p, p2)
	return p.reforge ~= nil and p.reforge:onResult(p2)
end

function UpgradeShop.firstReforge(p)
	local reforge = Reforge.on() and p and p.reforge

	if not reforge or reforge.pending or next(reforge.guns) ~= nil or typeof(reforge.first) ~= "table" then
		return nil
	end

	for _, v8 in p.loadout do
		if reforge.first[v8] then
			return v8
		end
	end

	return (next(reforge.first))
end

local function weekGoalOpen(profile, p: string): boolean
	for _, v8 in profile.firstWeek and profile.firstWeek.goals or {} do
		if v8.stat == p and v8.open and not v8.done then
			return true
		end
	end

	return false
end

function UpgradeShop:startGuide(p: string?, p2: string?)
	self.guide = nil
	local tab = self.tab
	local function showTab(tab2: string) -- 4 equivalent calls inferred from this helper
		self.tab = tab2

		if tab ~= tab2 then
			self.list.CanvasPosition = Vector2.zero
		end
	end

	if p == "skillUpgrade" then
		showTab("Gear") -- inferred equivalent call
		local selectedClass

		if Classes[self.profile.class] then
			selectedClass = self.profile.class
		else
			selectedClass = self.selectedClass
		end

		self.selectedClass = selectedClass
		self.guide = { kind = "skill" }
	else
		local reforge = self.reforge and self.profile.reforge

		if reforge and reforge.pending then
			if p then
				showTab("Weapons") -- inferred equivalent call
				self:focusPending()
			end
		else
			local selectedGun

			if not p then
				selectedGun = UpgradeShop.firstReforge(self.profile)
			end

			if selectedGun then
				if not (p2 or v7) then
					v7 = true
					showTab("Weapons") -- inferred equivalent call
					self.selectedGun = selectedGun
				end

				if self.tab == "Weapons" and self.selectedGun and self.profile.reforge.first[self.selectedGun] then
					self.guide = { kind = "reforge" }
				end
			elseif p == "gunUpgrade" or not p2 and weekGoalOpen(self.profile, "gunUpgrade") then
				local readyGun = self:readyGun()

				if p then
					showTab("Weapons") -- inferred equivalent call
				end

				if self.tab == "Weapons" and readyGun then
					self.selectedGun = readyGun
					self.guide = { kind = "upgrade" }
				end
			end
		end
	end
end

function UpgradeShop:pulseRange()
	task.spawn(function()
		for _ = 1, 2 do
			if not (self:isOpen() and self.rangeButton.root.Visible) then
				break
			end

			Kit.tween(self.rangeScale, 0.18, { Scale = 1.07 })
			task.wait(0.2)
			Kit.tween(self.rangeScale, 0.25, { Scale = 1 })
			task.wait(0.3)
		end
	end)
end

function UpgradeShop:hideGuide()
	if self.guideView then
		self.guideView.destroy()
		self.guideView = nil
		self.guideOn = nil
	end
end

function UpgradeShop:guideTarget()
	local kind = self.guide.kind

	if kind == "skill" then
		local v8 = nil

		for _, v9 in self.tab == "Gear" and self.skillButtons or {} do
			if not v8 or v9.price < v8.price then
				v8 = v9
			end
		end

		return v8 and v8.root
	else
		if self.tab ~= "Weapons" then
			return nil
		end

		if kind == "reforge" then
			return self.reforge and self.reforge:freeButton()
		end

		local upgradePrice = self.upgradePrice

		if upgradePrice and upgradePrice <= self.profile.money then
			return self.upgradeButton.root
		end

		return nil
	end
end

function UpgradeShop:updateGuide(p: number)
	if not self.guide then
		return
	end

	local guideTarget = self:guideTarget()

	if not guideTarget then
		self:hideGuide()
		return
	end

	if self.guideOn ~= guideTarget then
		self:hideGuide()
	end

	if not self.guideView then
		self.guideView = GuideCard.highlight(guideTarget, nil, "none", 0, -12)
		self.guideOn = guideTarget
	end

	local time = (self.guide.time or 0) + p
	self.guide.time = time

	if time > 3.8 then
		self.guide = nil
		self:hideGuide()
	else
		self.guideView.update(time)
	end
end

function UpgradeShop:open(p: string?)
	ShopParts.resetShopOffers()
	local selectedGun

	if p and Guns.byId[p] then
		selectedGun = p
	end

	if selectedGun then
		self.tab = "Weapons"
		self.selectedGun = selectedGun
	else
		self:focusPending()
	end

	if p ~= "gunUpgrade" and p ~= "skillUpgrade" then
		p = nil
	end

	self:startGuide(p, selectedGun)
	self:refresh()
	self.shop.open()

	if selectedGun then
		task.delay(0.4, function()
			if self:isOpen() and self.tab == "Weapons" then
				local v8 = self.list.AbsoluteSize.X / (self.D.LIST_W - 12)
				local v9 = self.selectedY * v8

				if v9 + self.D.ROW_H * v8 > self.list.AbsoluteSize.Y then
					self.list.CanvasPosition = Vector2.new(0, v9 - self.list.AbsoluteSize.Y / 2)
				end
			end
		end)
	end
end

function UpgradeShop:update(p: number)
	if self.reforge then
		self.reforge:update(p)
	end

	self:updateGuide(p)
end

function UpgradeShop:close()
	self.guide = nil
	self:hideGuide()

	if self.reforge then
		self.reforge:close()
	end

	self.shop.close()
end

function UpgradeShop.isOpen(p)
	return p.shop.isOpen()
end

return UpgradeShop