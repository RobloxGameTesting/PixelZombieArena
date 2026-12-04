local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
local Create = require(script.Parent.Create)
local GuideCard = require(script.Parent.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ReforgePanel = require(script.Parent.ReforgePanel)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color

local font = Style.font
local vector2 = Vector2.new(1040, 780)

local function noteHeight(): number -- 2 equivalent calls inferred from this helper
	return if PixelUi.on() then 52 else 22
end

local v = {
	WINDOW = Vector2.new(1200, 440),
	PAD = 12,
	GAP = 8,
	SLOT_W = 132,
	SLOT_H = 84,
	GRID_W = 600,
	CELL = 136,
	DETAIL_ICON = 88,
	TEXT = 30,
	CHIP_H = 34,
	NOTE_H = 60,
	ACTION_H = 64,
	STAT_ROW = 38
}

local Armory = {}
Armory.__index = Armory

function Armory.new(p, lobbyView)
	local object = setmetatable({}, Armory)
	object.request = Net.get("Request")
	object.profile = lobbyView.profile
	object.lobbyView = lobbyView
	object.slot = 1
	object.selected = {}
	object.cells = {}
	object.highlights = {}
	object.time = 0
	object.guideGun = nil
	object.seenGuns = {}
	object.confirming = false
	object.compact = Kit.compact()
	local window = ShopParts.window

	local size = if object.compact then v.WINDOW else vector2
	object.shop = window(p, {
		Name = "Armory",
		Title = "Guns",
		Icon = "pistol",
		Size = size,
		Compact = object.compact,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body

	if object.compact then
		object:buildCompact(body)
		return object
	end

	object:buildWide(body)

	return object
end

function Armory:buildWide(parent)
	local v2 = (vector2.X - 958) / 2
	self.slotViews = {}

	for i = 1, 4 do
		local v3 = v2 + (i - 1) * 248
		local card = ShopParts.card({
			Position = UDim2.fromOffset(v3, 16),
			Size = UDim2.fromOffset(214, 124),
			OnPress = function()
				self:selectSlot(i)
			end,
			Parent = parent
		})

		Kit.keyBadge(tostring(i), {
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(24, 24),
			TextSize = Kit.touchSize(15, 19),
			Parent = card.button
		})

		local label = Kit.label
		local v4 = {
			Position = UDim2.fromOffset(42, 10),
			Size = UDim2.new(1, -52, 0, 24),
			FontFace = font.bold,
			Text = 0,
			TextSize = 0,
			Fit = 12,
			TextColor3 = 0,
			TextXAlignment = 0,
			Parent = 0
		}
		local text

		if PixelUi.on() then
			text = string.gsub(Guns.slots[i].name, " / ", "/")
		else
			text = `{Guns.slots[i].name} slot`
		end

		v4.Text = text

		v4.TextSize = Kit.touchSize(15, 21)

		v4.TextColor3 = color.textDim
		v4.TextXAlignment = Enum.TextXAlignment.Left
		v4.Parent = card.button
		label(v4)

		local icon = Kit.icon("pistol", {
			Position = UDim2.fromOffset(8, 46),
			Size = UDim2.fromOffset(64, 64),
			Parent = card.button
		})

		local label2 = Kit.label({
			Position = UDim2.fromOffset(80, 38),
			Size = UDim2.new(1, -88, 0, 48),
			FontFace = font.heavy,
			TextSize = Kit.touchSize(18, 22),
			Fit = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextWrapped = true,
			Parent = card.button
		})

		local chipHolder = Create("Frame", {
			Position = UDim2.fromOffset(80, 90),
			Size = UDim2.fromOffset(110, 22),
			BackgroundTransparency = 1,
			Parent = card.button
		})

		self.slotViews[i] = { card = card, icon = icon, name = label2, chipHolder = chipHolder }

		if i < 4 then
			Kit.icon("play", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(v3 + 214 + 17, 78),
				Size = UDim2.fromOffset(24, 24),
				ImageTransparency = 0.35,
				Parent = parent
			})
		end
	end

	self.slotTitle = Kit.label({
		Position = UDim2.fromOffset(24, 150),
		Size = UDim2.fromOffset(400, 30),
		FontFace = font.heavy,
		TextSize = 21,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	self.slotHint = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 150),
		Size = UDim2.fromOffset(560, 30),
		FontFace = font.medium,
		TextSize = Kit.touchSize(15, 21),
		Fit = 12,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = parent
	})

	local inset = Kit.inset({
		Position = UDim2.fromOffset(20, 190),
		Size = UDim2.new(1, -416, 1, -210),
		Parent = parent
	})

	self.grid = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -14, 1, -20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		Parent = inset
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.fromOffset(140, 140),
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 4)
		})
	})

	local inset2 = Kit.inset({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 190),
		Size = UDim2.new(0, 360, 1, -210),
		Parent = parent
	})

	self.detailIcon = Kit.icon("pistol", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(116, 116),
		Parent = inset2
	})

	self.recommendTag = self:recommendBadge(inset2, UDim2.fromOffset(10, 10), Vector2.zero)
	self.detailName = Kit.label({
		Position = UDim2.fromOffset(10, 128),
		Size = UDim2.new(1, -20, 0, 32),
		FontFace = font.heavy,
		TextSize = 26,
		Fit = 17,
		Parent = inset2
	})

	self.chipHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 164),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = inset2
	})

	self.description = Kit.label({
		Position = UDim2.fromOffset(18, 194),
		Size = UDim2.new(1, -36, 0, 54),
		FontFace = font.medium,
		TextSize = Kit.touchSize(15, 20),
		Fit = 12,
		TextColor3 = color.textDim,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = inset2
	})

	self.statsHolder = Create("Frame", {
		Position = UDim2.fromOffset(18, 252),
		Size = UDim2.new(1, -36, 0, 0),
		BackgroundTransparency = 1,
		Parent = inset2
	})

	self.note = Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -80),
		Size = UDim2.new(1, -32, 0, noteHeight()), -- inferred equivalent call
		FontFace = font.bold,
		TextSize = Kit.touchSize(15, 20),
		TextWrapped = PixelUi.on(),
		Fit = 12,
		TextColor3 = color.textDim,
		Parent = inset2
	})

	self.actionHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.new(1, -32, 0, 60),
		BackgroundTransparency = 1,
		Parent = inset2
	})
end

function Armory:buildCompact(parent)
	self.slotViews = {}

	for i = 1, 4 do
		local card = ShopParts.card({
			Position = UDim2.fromOffset(v.PAD, v.PAD + (i - 1) * (v.SLOT_H + v.GAP)),
			Size = UDim2.fromOffset(v.SLOT_W, v.SLOT_H),
			OnPress = function()
				self:selectSlot(i)
			end,
			Parent = parent
		})

		Kit.keyBadge(tostring(i), {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.fromOffset(34, 34),
			TextSize = v.TEXT,
			Parent = card.button
		})

		local icon = Kit.icon("pistol", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(v.SLOT_H - 16, v.SLOT_H - 16),
			Parent = card.button
		})

		self.slotViews[i] = { card = card, icon = icon }
	end

	local v2 = v.PAD * 2 + v.SLOT_W
	local inset = Kit.inset({
		Position = UDim2.fromOffset(v2, v.PAD),
		Size = UDim2.new(0, v.GRID_W, 1, -v.PAD * 2),
		Parent = parent
	})

	self.grid = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -14, 1, -20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 10,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		Parent = inset
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.fromOffset(v.CELL, v.CELL),
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 4)
		})
	})

	local v3 = v2 + v.GRID_W + v.PAD
	local inset2 = Kit.inset({
		Position = UDim2.fromOffset(v3, v.PAD),
		Size = UDim2.new(1, -(v3 + v.PAD), 1, -v.PAD * 2),
		Parent = parent
	})

	self.detailIcon = Kit.icon("pistol", {
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.fromOffset(v.DETAIL_ICON, v.DETAIL_ICON),
		Parent = inset2
	})

	self.recommendTag = self:recommendBadge(inset2, UDim2.fromOffset(10, 10), Vector2.zero)
	local v4 = v.DETAIL_ICON + 20
	self.detailName = Kit.label({
		Position = UDim2.fromOffset(v4, 6),
		Size = UDim2.new(1, -(v4 + 10), 0, 40),
		FontFace = font.heavy,
		TextSize = v.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Fit = 17,
		Parent = inset2
	})

	self.chipHolder = Create("Frame", {
		Position = UDim2.fromOffset(v4, 48),
		Size = UDim2.fromOffset(0, v.CHIP_H),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = inset2
	})

	local v5 = v.DETAIL_ICON + 16
	local v6 = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, v5),
		Size = UDim2.new(1, -16, 1, -(v5 + v.NOTE_H + v.ACTION_H + 22)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 10,
		ScrollBarImageColor3 = color.textDim,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		Parent = inset2
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", { PaddingRight = UDim.new(0, 14) })
	})

	self.info = v6
	self.description = Kit.label({
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = font.medium,
		TextSize = v.TEXT,
		TextColor3 = color.textDim,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = 1,
		Parent = v6
	})

	self.statsHolder = Create("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = v6
	})

	self.note = Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -(v.ACTION_H + 14)),
		Size = UDim2.new(1, -20, 0, v.NOTE_H),
		FontFace = font.bold,
		TextSize = v.TEXT,
		TextWrapped = true,
		Fit = 14,
		TextColor3 = color.textDim,
		Parent = inset2
	})

	self.actionHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(1, -20, 0, v.ACTION_H),
		BackgroundTransparency = 1,
		Parent = inset2
	})
end

function Armory:recommendBadge(parent, position: UDim2, anchorPoint: Vector2)
	local v2 = PixelUi.on()
	local parent2

	if v2 then
		parent2 = PixelUi.image("ui_ribbon", {
			AnchorPoint = anchorPoint,
			Position = position,
			Size = UDim2.fromOffset(112, 20),
			ImageColor3 = color.guide,
			ZIndex = 4,
			Visible = false,
			Parent = parent
		})
	else
		parent2 = Create("Frame", {
			AnchorPoint = anchorPoint,
			Position = position,
			Size = UDim2.fromOffset(112, 20),
			BackgroundColor3 = color.guide,
			BorderSizePixel = 0,
			ZIndex = 4,
			Visible = false,
			Parent = parent
		}, { Create("UIStroke", { Color = color.panelEdge, Thickness = 2 }) })
	end

	local label = Kit.label
	local position2

	if v2 then
		position2 = UDim2.fromOffset(PixelUi.ART_SCALE * 2, 0)
	end

	local size

	if v2 then
		size = UDim2.new(1, -PixelUi.ART_SCALE * 4, 1, 0)
	else
		size = UDim2.fromScale(1, 1)
	end

	label({
		Position = position2,
		Size = size,
		FontFace = font.heavy,
		Text = "RECOMMENDED",
		TextSize = 12,
		Fit = 9,
		TextColor3 = color.textDark,
		ZIndex = 5,
		Parent = parent2
	})

	return parent2
end

function Armory:owns(p): boolean
	if RunService:IsStudio() and Players.LocalPlayer:GetAttribute("DevNotOwned") == p.id then
		return false
	end

	return self.profile.weapons[p.id] == true
end

function Armory:levelOf(p)
	return self.profile.levels[p.id] or 0
end

function Armory:gunTitle(p)
	local level = self:levelOf(p)

	if self:owns(p) and level > 0 then
		return `{p.name} +{level}`
	end

	return p.name
end

function Armory:traitOf(p)
	local reforge = self.profile.reforge
	local selected = reforge and reforge.guns[p.id]

	if selected and Reforge.byId[selected.id] then
		return selected
	end

	return nil
end

function Armory:guide()
	local selected = self.guideGun and Guns.byId[self.guideGun]

	if selected and not self:owns(selected) then
		return selected
	end

	return nil
end

function Armory:setGuide(guideGun: string?)
	if self.guideGun == guideGun then
		return
	end

	self.closeGuide = self.guideGun ~= nil and guideGun == nil and self:isOpen()
	self.guideGun = guideGun

	if self:isOpen() then
		self:refresh()
	end
end

function Armory:isNew(p: string): boolean
	local newGuns = self.profile.newGuns
	return typeof(newGuns) == "table" and newGuns[p] == true and not self.seenGuns[p]
end

function Armory:slotHasNew(p: number): boolean
	for _, v2 in Guns.bySlot[p] do
		if self:isNew(v2.id) then
			return true
		end
	end

	return false
end

function Armory:selectSlot(slot: number)
	self.slot = slot
	self.grid.CanvasPosition = Vector2.zero
	self:refresh()
end

local function statusLabel(text: string, textColor: Color3, layoutOrder: number, parent, flag: boolean?, p: number?)
	local label = Kit.label
	local v2 = {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = 0,
		Text = 0,
		TextSize = 0,
		TextColor3 = 0,
		LayoutOrder = 0,
		Parent = 0
	}
	local fontFace = if flag then font.display else font.heavy
	v2.FontFace = fontFace
	v2.Text = text
	v2.TextSize = p or Kit.touchSize(flag and 16 or 14, 20)
	v2.TextColor3 = textColor
	v2.LayoutOrder = layoutOrder
	v2.Parent = parent
	local v3 = label(v2)

	Kit.fixAutoWidth(v3)
	return v3
end

function Armory:createCell(data, layoutOrder: number, flag: boolean, _)
	local profile = self.profile
	local owns = self:owns(data)
	local card = ShopParts.card({
		LayoutOrder = layoutOrder,
		Rarity = data.rarity,
		OnPress = function()
			self.selected[self.slot] = data.id

			if self:isNew(data.id) then
				self.seenGuns[data.id] = true
				self.request:FireServer("GunSeen", data.id)
			end

			self:refresh()
		end,
		Parent = self.grid
	})

	card.setSelected(flag)
	local button = card.button
	Kit.redDot(button, self:isNew(data.id))

	local v2 = PixelUi.on()

	if self.compact then
		Kit.icon(data.icon, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 8),
			Size = UDim2.fromOffset(84, 84),
			Parent = button
		})
	else
		local icon = Kit.icon
		local icon2 = data.icon
		local v3 = {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, v2 and 4 or 10),
			Size = 0,
			Parent = 0
		}
		local size

		if v2 then
			size = UDim2.fromOffset(60, 60)
		else
			size = UDim2.fromOffset(80, 80)
		end

		v3.Size = size
		v3.Parent = button
		icon(icon2, v3)
	end

	Kit.label({
		Visible = not self.compact,
		Position = UDim2.fromOffset(4, v2 and 64 or 90),
		Size = UDim2.new(1, -8, 0, v2 and 50 or 22),
		FontFace = font.heavy,
		Text = self:gunTitle(data),
		TextSize = Kit.touchSize(16, 22),
		TextWrapped = v2 and true or nil,
		Fit = 11,
		Parent = button
	})

	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, self.compact and 96 or v2 and 116 or 113),
		Size = UDim2.fromOffset(0, self.compact and 34 or Kit.touchSize(20, 24)),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = button
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local v3 = self.compact and 30 or nil
	local v4 = self.compact and 30 or 20

	if profile.loadout[data.slot] == data.id then
		Kit.icon("check", { Size = UDim2.fromOffset(v4, v4), LayoutOrder = 1, Parent = parent })

		if not self.compact then
			statusLabel("Equipped", color.selected, 2, parent)
		end
	elseif owns then
		if not self.compact then
			statusLabel("Owned", color.textDim, 1, parent)
		end
	elseif data.crate then
		local series = Crates.seriesOf(data.crate)
		Kit.icon(series.icon, { Size = UDim2.fromOffset(v4, v4), LayoutOrder = 1, Parent = parent })

		if not self.compact then
			statusLabel(v2 and "Crate" or series.name, color.textDim, 2, parent)
		end
	else
		Kit.icon("money", { Size = UDim2.fromOffset(v4, v4), LayoutOrder = 1, Parent = parent })

		local text = ShopParts.withCommas(data.price)
		local v5

		if profile.money >= data.price then
			v5 = color.money
		else
			v5 = color.textDim
		end

		statusLabel(text, v5, 2, parent, true, v3)
	end

	local v5 = owns and self:traitOf(data)

	if v5 then
		local items = ReforgePanel.itemsOf(v5, self:levelOf(data))
		local v6 = #items > 1 and 26 or self.compact and 32 or Kit.touchSize(26, 30)

		for k, item in items do
			local icon = ReforgePanel.iconOf(Reforge.byId[item.id])

			if not icon then
				continue
			end

			local snapIcon = Kit.snapIcon
			local icon2 = Kit.icon
			local v7 = {
				AnchorPoint = Vector2.new(k == 3 and 0 or 1, 0),
				Position = 0,
				Size = 0,
				ZIndex = 3,
				Parent = 0
			}
			local position

			if k == 3 then
				position = UDim2.fromOffset(6, 6)
			else
				position = UDim2.new(1, -6, 0, 6 + (k - 1) * (v6 + 2))
			end

			v7.Position = position

			v7.Size = UDim2.fromOffset(v6, v6)

			v7.Parent = button
			snapIcon(icon2(icon, v7))
		end
	end

	if not owns then
		Kit.icon("lock", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -6, 0, 6),
			Size = UDim2.fromOffset(22, 22),
			ImageTransparency = 0.2,
			Parent = button
		})
	end

	return button
end

function Armory:showAction(data, p)
	local parent = self.actionHolder
	parent:ClearAllChildren()
	local profile = self.profile
	local owns = self:owns(data)

	if not owns and data.crate ~= "Dojo" then
		Kit.button({
			Name = "TryButton",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.46, 1),
			Kind = "secondary",
			Text = "Try at Range",
			TextSize = 20,
			OnClick = function()
				self:close()
				self.request:FireServer("RangeTry", data.id)
			end,
			Parent = parent
		})

		parent = Create("Frame", {
			Name = "Main",
			Size = UDim2.new(0.54, -8, 1, 0),
			BackgroundTransparency = 1,
			Parent = parent
		})
	end

	self.note.TextColor3 = color.textDim

	if profile.loadout[data.slot] == data.id then
		self.note.Text = data.slot == 1 and "Every match starts with this gun" or `Equipped in slot {data.slot}`
		local inset = Kit.inset({
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 0.1,
			Parent = parent
		})

		if PixelUi.on() then
			PixelUi.image("ui_card_selected", {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0,
				Parent = inset
			})
		else
			Create("UIStroke", {
				Color = color.selected,
				Thickness = 2,
				Transparency = 0.2,
				Parent = inset
			})
		end

		local parent2 = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = inset
		}, {
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})

		Kit.icon("check", { Size = UDim2.fromOffset(28, 28), LayoutOrder = 1, Parent = parent2 })
		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			Text = "Equipped",
			TextSize = 22,
			TextColor3 = color.selected,
			LayoutOrder = 2,
			Parent = parent2
		})
	elseif owns then
		self.note.Text = `Swap it into slot {data.slot}`
		Kit.button({
			Size = UDim2.fromScale(1, 1),
			Kind = "primary",
			Text = "Equip",
			TextSize = 24,
			OnClick = function()
				self.request:FireServer("EquipWeapon", data.id)
			end,
			Parent = parent
		})
	elseif data.crate then
		local series = Crates.seriesOf(data.crate)
		self.note.Text = `Only from the {series.name}`
		Kit.button({
			Size = UDim2.fromScale(1, 1),
			Kind = "secondary",
			Icon = series.icon,
			IconSize = 40,
			Text = series.name,
			TextSize = 21,
			OnClick = function()
				self.lobbyView:openMenu("Crates", series.id)
			end,
			Parent = parent
		})
	else
		local v2 = data.price - profile.money

		if v2 > 0 then
			self.note.Text = `You need {ShopParts.withCommas(v2)} more money`
			self.note.TextColor3 = color.deny
		else
			self.note.Text = `Equips to slot {data.slot} right away`
		end

		local moneyButton = ShopParts.moneyButton({
			Size = UDim2.fromScale(1, 1),
			Kind = v2 <= 0 and "info" or "secondary",
			Price = data.price,
			TextSize = 24,
			OnClick = function()
				self:confirmBuy(data)
			end,
			Parent = parent
		})

		if p and p.id == data.id then
			moneyButton.face.SelectionOrder = -5
			local v3 = GuideCard.highlight(moneyButton.root, nil, "none", 0, 4)
			v3.setVisible(not self.confirming)
			table.insert(self.highlights, v3)
		end
	end
end

function Armory:showDetail(data, p)
	Kit.setIcon(self.detailIcon, data.icon)
	ReforgePanel.nameIcons(
		self.detailName,
		not self:owns(data) and {} or ReforgePanel.itemsOf(self:traitOf(data), self:levelOf(data)),
		24
	)

	self.detailName.Text = self:gunTitle(data)
	self.chipHolder:ClearAllChildren()
	local rarityChip = ShopParts.rarityChip
	local rarity = data.rarity
	local size

	if self.compact then
		size = UDim2.fromOffset(0, v.CHIP_H)
	end

	local textSize

	if self.compact then
		textSize = v.TEXT
	end

	rarityChip(rarity, { Size = size, TextSize = textSize, Parent = self.chipHolder })

	self.recommendTag.Visible = false
	local v2

	if self:owns(data) then
		v2 = self:traitOf(data)
	end

	self.description.RichText = true

	local v3 = not v2 and {} or ReforgePanel.itemsOf(v2, self:levelOf(data))
	local v4 = {}
	local v5 = {}

	for _, v6 in v3 do
		v4[v6.id] = (v4[v6.id] or 0) + 1
	end

	for _, v6 in v3 do
		local v7 = Reforge.byId[v6.id]
		local v8 = v4[v6.id]

		if not v8 then
			continue
		end

		v4[v6.id] = nil
		local v9

		if v8 > 1 then
			v9 = `{v7.name} ×{v8}`
		elseif #v2.traits > 1 then
			v9 = Reforge.label(v6.id, v6.tier)
		else
			v9 = `{v7.name}: {Reforge.text(data, v6.id, v6.tier)}`
		end

		table.insert(v5, `<font color="#{v7.uiColor:ToHex()}">{v9}</font>`)
	end

	local description = self.description
	local text

	if #v5 > 0 then
		text = `{table.concat(v5, "  ")}\n{data.description}`
	else
		text = data.description
	end

	description.Text = text
	self.statsHolder:ClearAllChildren()
	local gunStats = ShopParts.gunStats(data, not self:owns(data) and 0 or self:levelOf(data), nil, v2)

	if self.compact then
		ShopParts.statList(gunStats, {
			Size = UDim2.fromScale(1, 0),
			RowHeight = v.STAT_ROW,
			Split = 0.4,
			TextSize = v.TEXT,
			Parent = self.statsHolder
		})

		self.info.CanvasPosition = Vector2.zero
		self:showAction(data, p)
	else
		local rowHeight = math.clamp(
			math.floor((vector2.Y - 56 - 190 - 20 - 252 - (noteHeight() + 80) - 6) / #gunStats), -- inferred equivalent call
			20,
			27
		)
		ShopParts.statList(gunStats, {
			Size = UDim2.fromScale(1, 0),
			RowHeight = rowHeight,
			TextSize = rowHeight < 24 and 15 or 16,
			Parent = self.statsHolder
		})

		self:showAction(data, p)
	end
end

function Armory:setConfirming(confirming: boolean)
	self.confirming = confirming

	for _, highlight in self.highlights do
		highlight.setVisible(not confirming)
	end
end

function Armory:confirmBuy(data)
	self:setConfirming(true)
	ShopParts.confirm(self.shop.window.root, {
		Place = "Armory",
		Icon = data.icon,
		Name = data.name,
		Rarity = data.rarity,
		Description = `{data.description}. Equips to slot {data.slot} right away.`,
		Price = data.price,
		Money = self.profile.money,
		Guide = self:guide() ~= nil and self:guide().id == data.id,
		OnConfirm = function()
			self.request:FireServer("BuyWeapon", data.id)
		end,
		OnClosed = function()
			self:setConfirming(false)
		end
	})
end

function Armory:refresh()
	local profile = self.profile
	self.shop.setMoney(profile.money)

	for k, slotView in self.slotViews do
		local v2 = Guns.byId[profile.loadout[k]]
		slotView.card.setSelected(k == self.slot)
		Kit.redDot(slotView.card.button, self:slotHasNew(k))
		Kit.setIcon(slotView.icon, v2.icon)

		if not slotView.name then
			continue
		end

		slotView.name.Text = self:gunTitle(v2)
		slotView.chipHolder:ClearAllChildren()
		ShopParts.rarityChip(v2.rarity, { Parent = slotView.chipHolder })
	end

	local price = Guns.slots[self.slot].price
	local guide = self:guide()

	if self.slotTitle then
		self.slotTitle.Text = `Slot {self.slot} · {Guns.slots[self.slot].name}`
		local v2 = ShopParts.withCommas(price)
		local slotHint = self.slotHint
		local text

		if self.slot == 1 then
			text = "Every match starts with your slot 1 gun"
		elseif PixelUi.on() and InputMode.get() == "mouse" then
			text = `Press V in a match for this slot: {v2} diamonds`
		elseif InputMode.get() == "mouse" then
			text = `In a match, press V to switch to this slot for {v2} diamonds`
		else
			text = `In a match, switch to this slot for {v2} diamonds`
		end

		slotHint.Text = text

		self.slotHint.TextColor3 = color.textDim

		if guide and guide.slot == self.slot then
			local slotHint2 = self.slotHint
			local text2

			if self.slot == 1 then
				text2 = `Your first gun: {guide.name}! Every match starts with slot 1`
			else
				text2 = `Your first gun: {guide.name}!`
			end

			slotHint2.Text = text2

			self.slotHint.TextColor3 = color.wave
		else
			guide = nil
		end

		self:refreshCells(guide)
	else
		if not guide or guide.slot ~= self.slot then
			guide = nil
		end

		self:refreshCells(guide)
	end
end

function Armory:refreshCells(p)
	local profile = self.profile

	for _, highlight in self.highlights do
		highlight.destroy()
	end

	table.clear(self.highlights)

	local canvasPosition = self.grid.CanvasPosition

	for _, cell in self.cells do
		cell:Destroy()
	end

	table.clear(self.cells)

	local v2 = {}

	for _, v3 in Guns.bySlot[self.slot] do
		if Crates.hidesGun(v3, Players.LocalPlayer, self:owns(v3)) then
			continue
		end

		table.insert(v2, v3)
	end

	local v3 = Guns.byId[self.selected[self.slot] or ""]

	if not (v3 and table.find(v2, v3)) then
		v3 = Guns.byId[profile.loadout[self.slot]] or v2[1]
		self.selected[self.slot] = v3.id
	end

	for k, v4 in v2 do
		local cell = self:createCell(v4, k, v4.id == v3.id, p)
		table.insert(self.cells, cell)

		if not (p and p.id == v4.id and v4.id ~= v3.id) then
			continue
		end

		local v5 = GuideCard.highlight(cell, nil, "none", 0, -4)
		v5.setVisible(not self.confirming)
		table.insert(self.highlights, v5)
	end

	self.grid.CanvasPosition = canvasPosition
	self:showDetail(v3, p)
	local closeButton = self.shop.window.closeButton

	if self.closeGuide and closeButton then
		table.insert(self.highlights, GuideCard.highlight(closeButton.root, nil, "left"))
	end
end

function Armory:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function Armory:open()
	local guide = self:guide()

	if guide then
		self.slot = guide.slot
		self.selected[guide.slot] = guide.id
	end

	self.grid.CanvasPosition = Vector2.zero
	self:refresh()
	self.shop.open()
end

function Armory:update(p: number)
	self.time += p

	for _, highlight in self.highlights do
		highlight.update(self.time)
	end
end

function Armory:close()
	self.closeGuide = false
	self.shop.close()
end

function Armory.isOpen(p)
	return p.shop.isOpen()
end

return Armory