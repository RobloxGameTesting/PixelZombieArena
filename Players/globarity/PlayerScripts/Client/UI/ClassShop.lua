local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Missions = require(ReplicatedStorage.Shared.Defs.Missions)
local MissionBars = require(script.Parent.MissionBars)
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
local color2 = Color3.new(1, 1, 1)
local vector2 = Vector2.new(1080, 640)

local v = vector2.X - 356 - 20

local v2 = Mastery.isEnabled() and 4 or 3

local v3 = math.floor((v - (v2 - 1) * 12) / v2)

local color3 = Color3.fromRGB(108, 195, 255)
local color4 = Color3.fromRGB(150, 215, 255)
local color5 = Color3.fromRGB(255, 214, 92)

local v4 = {}
local v5 = { "Q", "E", "R" }

for k in Classes do
	table.insert(v4, k)
end

table.sort(v4, function(a, b): boolean
	return Classes[a].order < Classes[b].order
end)

local function gearCostText(data)
	local v6

	if data.maxPrice then
		v6 = `{data.price}–{data.maxPrice}`
	else
		v6 = tostring(data.price)
	end

	local v8

	if data.followFree then
		v8 = `{v6} diamonds per combo`
	else
		v8 = `{v6} diamonds`
	end

	local v7 = { v8 }

	if data.priceStep and not data.maxPrice then
		table.insert(v7, `+{data.priceStep} each`)
	end

	if data.duration then
		table.insert(v7, `Lasts {data.duration}s`)
	end

	if data.charges and data.refillAll then
		table.insert(v7, `{data.charges} charges · refill in {data.chargeTime}s`)
	elseif data.charges then
		table.insert(v7, `{data.charges} charges · 1 every {data.chargeTime}s`)
	elseif data.cooldown and data.cooldown >= 1 then
		table.insert(v7, `Cooldown {data.cooldown}s`)
	elseif data.readyGap and data.readyGap > 0 then
		table.insert(v7, `Cooldown {data.readyGap}s`)
	end

	return table.concat(v7, " · ")
end

local function gearCostShort(p) -- 1 equivalent call inferred from this helper
	if p.maxPrice then
		return `{p.price}–{p.maxPrice}`
	end

	return (tostring(p.price))
end

local function card(p) -- 1 equivalent call inferred from this helper
	if PixelUi.on() then
		return PixelUi.image("ui_card", p)
	end

	return Kit.inset(p)
end

local function masteryBar(parent, position: UDim2, size: UDim2)
	local v6, fill

	if PixelUi.on() then
		v6 = PixelUi.image("ui_bar_frame", { Position = position, Size = size, Parent = parent })
		local v7 = PixelUi.ART_SCALE * 2
		local parent2 = Create("Frame", {
			Position = UDim2.fromOffset(v7, v7),
			Size = UDim2.new(1, -v7 * 2, 1, -v7 * 2),
			BackgroundTransparency = 1,
			Parent = v6
		})

		fill = PixelUi.image("ui_bar_fill", {
			Size = UDim2.fromScale(0, 1),
			ImageColor3 = color3,
			Parent = parent2
		})
	else
		v6 = Create("Frame", {
			Position = position,
			Size = size,
			BackgroundColor3 = color.inset,
			BorderSizePixel = 0,
			Parent = parent
		}, { Create("UICorner", { CornerRadius = Style.radius.bar }) })

		fill = Create(
			"Frame",
			{
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = color3,
				BorderSizePixel = 0,
				Parent = v6
			},
			{ Create("UICorner", { CornerRadius = Style.radius.bar }) }
		)
	end

	return { root = v6, fill = fill }
end

local compact = false
local function T(p: number)
	if compact then
		return (math.round(p * 1.3))
	end

	return p
end

local function tipWidth(): number -- 4 equivalent calls inferred from this helper
	return if compact then 380 else 300
end

local ClassShop = {}
ClassShop.__index = ClassShop

function ClassShop.new(p, lobbyView)
	local object = setmetatable({}, ClassShop)
	compact = Kit.isTouch()
	object.request = Net.get("Request")
	object.profile = lobbyView.profile
	object.lobbyView = lobbyView
	object.selectedId = object.profile.class
	object.time = 0
	object.guideClass = nil
	object.seenClasses = {}
	object.highlights = {}
	object.confirming = false
	object.shop = ShopParts.window(p, {
		Name = "ClassShop",
		Title = "Classes",
		Icon = "crown",
		Size = vector2,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body

	local list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(16, 12),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = color.textDim,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = body
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4)
		})
	})

	list.Size = UDim2.new(0, 308 + list.ScrollBarThickness, 1, -24)
	object.list = list
	object.rows = {}

	for k, v6 in v4 do
		object.rows[v6] = object:createRow(list, v6, k)
	end

	local parent = card({ -- inferred equivalent call
		Position = UDim2.fromOffset(356, 16),
		Size = UDim2.fromOffset(104, 104),
		Parent = body
	})

	object.emblem = Kit.snapIcon(Kit.icon("classSurvivor", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(84, 84),
		Parent = parent
	}))

	object.lock = Kit.icon("lock", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(32, 32),
		Visible = false,
		Parent = parent
	})

	local v6 = vector2.X - 20 - 478

	local parent2 = Create(
		"Frame",
		{
			Position = UDim2.fromOffset(478, 14),
			Size = UDim2.fromOffset(v6, 44),
			BackgroundTransparency = 1,
			Parent = body
		},
		{ Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)

	object.className = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = 36,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Parent = parent2
	})

	object.levelChip = Create("Frame", {
		Size = UDim2.fromOffset(0, compact and 42 or 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color3:Lerp(color.inset, 0.35),
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Visible = false,
		Parent = parent2
	}, { Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })

	object.levelText = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = compact and 29 or 22,
		Outline = 1.5,
		Parent = object.levelChip
	})

	local parent3 = Create("Frame", {
		Position = UDim2.fromOffset(478, 62),
		Size = UDim2.fromOffset(v6, compact and 34 or 26),
		BackgroundTransparency = 1,
		Parent = body
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.chipHolder = Create("Frame", {
		Size = UDim2.fromOffset(0, compact and 34 or 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = parent3
	})

	object.roleLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = compact and 26 or 20,
		TextColor3 = color.textDim,
		LayoutOrder = 2,
		Parent = parent3
	})

	local v7 = (compact and 84 or 78) + 16
	object.tagline = Kit.label({
		Position = UDim2.fromOffset(478, v7),
		Size = UDim2.fromOffset(v6, 30),
		FontFace = font.bold,
		TextSize = compact and 29 or 22,
		Fit = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = body
	})

	local v8 = Create("Frame", {
		Position = UDim2.fromOffset(478, v7),
		Size = UDim2.fromOffset(v6, 30),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = body
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local bar = masteryBar(
		Create("Frame", {
			Size = UDim2.fromOffset(300, 24),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = v8
		}),
		UDim2.new(),
		UDim2.fromScale(1, 1)
	)
	local icon = Kit.icon("starSilver", {
		Size = UDim2.fromOffset(compact and 26 or 20, compact and 26 or 20),
		ImageColor3 = color4,
		LayoutOrder = 2,
		Parent = v8
	})

	local label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = compact and 23 or 18,
		TextColor3 = color.textDim,
		LayoutOrder = 3,
		Parent = v8
	})

	local v9 = Create("Frame", {
		Size = UDim2.fromOffset(compact and 52 or 40, compact and 34 or 26),
		BackgroundColor3 = color5,
		BorderSizePixel = 0,
		LayoutOrder = 4,
		Visible = false,
		Parent = v8
	}, { Create("UIStroke", { Color = Color3.fromRGB(5, 4, 9), Thickness = 2 }) })

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		TextSize = compact and 23 or 18,
		TextColor3 = Color3.fromRGB(5, 4, 9),
		Text = "2x",
		Parent = v9
	})

	object.xpView = {
		root = v8,
		bar = bar,
		nextIcon = icon,
		nextText = label,
		doubleXp = v9
	}

	object.tip = object:createTooltip(body)
	object.gearCards = {}

	object.gearCards[1] = object:createGearCard(body, 1)
	object.gearCards[2] = object:createGearCard(body, 2)
	object.gearCards[3] = object:createGearCard(body, 3)

	if v2 == 4 then
		object:createMasteryCard(body)
	end

	object:createBottom(body)
	object:refresh()
	return object
end

function ClassShop:createRow(parent, selectedId: string, layoutOrder: number)
	local class = Classes[selectedId]
	local card2 = ShopParts.card({
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, 92),
		Rarity = class.rarity,
		OnPress = function()
			self.selectedId = selectedId

			if self:isNew(selectedId) then
				self.seenClasses[selectedId] = true
				self.request:FireServer("ClassSeen", selectedId)
			end

			self:refresh()
		end,
		Parent = parent
	})

	Kit.snapIcon(Kit.icon(class.emblem, {
		Position = UDim2.fromOffset(10, 14),
		Size = UDim2.fromOffset(64, 64),
		ImageTransparency = class.comingSoon and 0.4 or 0,
		Parent = card2.button
	}))

	Kit.label({
		Position = UDim2.fromOffset(84, 10),
		Size = UDim2.new(1, -92, 0, 30),
		FontFace = font.heavy,
		Text = class.name,
		TextSize = compact and 29 or 22,
		Fit = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card2.button
	})

	local v6 = Create("Frame", {
		Position = UDim2.fromOffset(84, 48),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color.inset,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Parent = card2.button
	}, {
		Create("UIPadding", {
			Name = "Pad",
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 8)
		}),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	return {
		card = card2,
		chip = v6,
		chipIcon = Kit.icon("money", {
			Size = UDim2.fromOffset(22, 22),
			LayoutOrder = 1,
			Parent = v6
		}),
		chipText = Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.bold,
			TextSize = compact and 25 or 19,
			LayoutOrder = 2,
			Parent = v6
		})
	}
end

function ClassShop:createGearCard(parent, p: number)
	local v6 = (p - 1) * (v3 + 12) + 356
	local v7 = Create("TextButton", {
		Position = UDim2.fromOffset(v6, 148),
		Size = UDim2.fromOffset(v3, 320),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = parent
	})

	Kit.inset({ Size = UDim2.fromScale(1, 1), Parent = v7 })
	Kit.keyBadge(v5[p], {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(compact and 39 or 30, compact and 39 or 30),
		TextSize = compact and 23 or 18,
		ZIndex = 3,
		Parent = v7
	}, InputMode.PAD.gear[p])
	local snapIcon = Kit.snapIcon(Kit.icon("barricade", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 26 or 36),
		Size = UDim2.fromOffset(compact and 76 or 96, compact and 76 or 96),
		ZIndex = 2,
		Parent = v7
	}))

	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 112 or 146),
		Size = UDim2.new(1, -12, 0, compact and 34 or 30),
		FontFace = font.heavy,
		TextSize = compact and 29 or 22,
		Fit = 15,
		ZIndex = 2,
		Parent = v7
	})

	local label2 = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 150 or 180),
		Size = UDim2.new(1, -12, 0, compact and 110 or 70),
		FontFace = font.bold,
		TextSize = compact and 26 or 18,
		Fit = 13,
		TextWrapped = true,
		TextColor3 = color.textDim,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 2,
		Parent = v7
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = v7
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local icon = Kit.icon("diamond", {
		Size = UDim2.fromOffset(26, 26),
		LayoutOrder = 1,
		ZIndex = 2,
		Parent = parent2
	})

	local gearCard = {
		button = v7,
		icon = snapIcon,
		name = label,
		short = label2,
		cost = Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			TextSize = 24,
			TextColor3 = color.diamond,
			Outline = 1.5,
			LayoutOrder = 2,
			ZIndex = 2,
			Parent = parent2
		}),
		costIcon = icon
	}

	v7.MouseEnter:Connect(function()
		if not Kit.isTouch() then
			self:showTip(p)
		end
	end)
	v7.MouseLeave:Connect(function()
		if not Kit.isTouch() then
			self:hideTip(p)
		end
	end)
	v7.SelectionGained:Connect(function()
		self:showTip(p)
	end)
	v7.SelectionLost:Connect(function()
		self:hideTip(p)
	end)
	v7.Activated:Connect(function()
		if not Kit.isTouch() then
			return
		end

		if self.tip.index == p and self.tip.frame.Visible then
			self:hideTip(p)
			return
		end

		self:showTip(p)
		self.tip.closeAt = self.time + 4
	end)
	return gearCard
end

function ClassShop:createTooltip(parent)
	local v6

	if PixelUi.on() then
		v6 = PixelUi.image("ui_tooltip", {
			Size = UDim2.fromOffset(tipWidth(), 0), -- inferred equivalent call
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 30,
			Parent = parent
		})
	else
		v6 = Create("Frame", {
			Size = UDim2.fromOffset(tipWidth(), 0), -- inferred equivalent call
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = color.panelEdge,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 30,
			Parent = parent
		})
	end

	Create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 13),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		Parent = v6
	})

	Create("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = v6
	})
	return {
		frame = v6,
		text = Kit.label({
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = font.bold,
			TextSize = compact and 23 or 18,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
			ZIndex = 31,
			Parent = v6
		}),
		cost = Kit.label({
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = font.bold,
			TextSize = compact and 22 or 17,
			TextWrapped = true,
			TextColor3 = color.diamond,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
			ZIndex = 31,
			Parent = v6
		}),
		index = nil,
		closeAt = nil
	}
end

function ClassShop:showTip(p: number)
	local class = Classes[self.selectedId]
	local v6 = class and class.gears[p]
	local v7 = v6 and Gear[v6]
	local tip = self.tip

	if not v7 then
		tip.frame.Visible = false
		return
	end

	tip.index = p
	tip.closeAt = nil
	tip.text.Text = v7.description or ""
	tip.cost.Text = gearCostText(self:gearDefOf(self.selectedId, v6))
	local v8 = math.clamp((p - 1) * (v3 + 12) + 356 + v3 / 2 - tipWidth() / 2, 348, vector2.X - 20 - tipWidth()) -- inferred equivalent call
	tip.frame.AnchorPoint = Vector2.new(0, 1)
	tip.frame.Position = UDim2.fromOffset(v8, 142)
	tip.frame.Visible = true
end

function ClassShop:hideTip(p: number?)
	local tip = self.tip

	if p == nil or tip.index == p then
		tip.frame.Visible = false
		tip.index = nil
		tip.closeAt = nil
	end
end

function ClassShop:createMasteryCard(parent)
	local v6 = (v3 + 12) * 3 + 356
	local v7 = Create("TextButton", {
		Position = UDim2.fromOffset(v6, 148),
		Size = UDim2.fromOffset(v3, 320),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = parent
	})

	local inset = Kit.inset({ Size = UDim2.fromScale(1, 1), Parent = v7 })
	local edge = Create("UIStroke", {
		Color = color.guide,
		Thickness = 4,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Enabled = false,
		Parent = v7
	})

	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.new(1, -12, 0, 26),
		FontFace = font.heavy,
		Text = "SKILL TREE",
		TextSize = compact and 25 or 19,
		Fit = 13,
		ZIndex = 2,
		Parent = v7
	})

	local snapIcon = Kit.snapIcon(Kit.icon("star", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 50 or 58),
		Size = UDim2.fromOffset(compact and 64 or 72, compact and 64 or 72),
		ZIndex = 2,
		Parent = v7
	}))

	local icon = Kit.icon("lock", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, (compact and 50 or 58) + 44),
		Size = UDim2.fromOffset(40, 40),
		ZIndex = 3,
		Parent = v7
	})

	local v8 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 140 or 160),
		Size = UDim2.new(1, -20, 0, compact and 47 or 36),
		BackgroundColor3 = Color3.fromRGB(10, 12, 18),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v7
	}, {
		Create("UIStroke", { Color = color4, Thickness = 2 }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	Kit.icon("starSilver", {
		Size = UDim2.fromOffset(compact and 29 or 22, compact and 29 or 22),
		ImageColor3 = color4,
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = v8
	})

	local label2 = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = compact and 25 or 19,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = v8
	})

	local label3 = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 140 or 160),
		Size = UDim2.new(1, -16, 0, compact and 110 or 70),
		FontFace = font.bold,
		TextSize = compact and 22 or 17,
		Fit = 12,
		TextWrapped = true,
		TextColor3 = color.textDim,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "Unlock the class to level up",
		ZIndex = 2,
		Parent = v7
	})

	local button = Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.new(1, -20, 0, compact and 64 or 56),
		Kind = "primary",
		Icon = "star",
		IconSize = compact and 34 or 26,
		Text = "Open",
		TextSize = compact and 36 or 24,
		OnClick = function()
			self.lobbyView:openMastery(self.selectedId)
		end,
		Parent = v7
	})

	v7.Activated:Connect(function()
		if self.masteryCard.openable then
			self.lobbyView:openMastery(self.selectedId)
		end
	end)
	self.masteryCard = {
		button = v7,
		back = inset,
		edge = edge,
		title = label,
		star = snapIcon,
		lock = icon,
		points = v8,
		pointsText = label2,
		lockedText = label3,
		open = button,
		openable = false
	}
end

function ClassShop:createBottom(parent)
	self.note = Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(360, 564),
		Size = UDim2.fromOffset(v - 248 - 24, 72),
		FontFace = font.bold,
		TextSize = compact and 26 or 20,
		Fit = 14,
		TextWrapped = true,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	local v6 = vector2.X - 20 - 248

	self.action = ShopParts.moneyButton({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(v6, 564),
		Size = UDim2.fromOffset(248, 72),
		Kind = "primary",
		Price = 0,
		TextSize = compact and 32 or 24,
		OnClick = function()
			self:onAction()
		end,
		Parent = parent
	})

	self.missionBars = MissionBars.new({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(360, 564),
		Size = Vector2.new(v - 248 - 24, 92),
		TextSize = compact and 25 or 19,
		Compact = compact,
		Visible = false,
		Parent = parent
	})

	self.trialButton = Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(v6 - 12 - 150, 564),
		Size = UDim2.fromOffset(150, 72),
		Kind = "secondary",
		Icon = "play",
		Text = "Try it",
		TextSize = compact and 32 or 24,
		Visible = false,
		OnClick = function()
			local selectedId = self.selectedId

			if selectedId then
				self.request:FireServer("ClassTrial", selectedId)
				self:close()
			end
		end,
		Parent = parent
	})

	if Admins.canCheat(Players.LocalPlayer) then
		self.tryButton = Kit.button({
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(v6, 16),
			Size = UDim2.fromOffset(248, 34),
			Kind = "secondary",
			Text = "Dev: try in next match",
			TextSize = 15,
			Visible = false,
			OnClick = function()
				self.request:FireServer("Dev", `Class:{self.selectedId}`)
				self.lobbyView.toast:show(
					`Dev test: you play as {Classes[self.selectedId].name} for this session`,
					color.info
				)
			end,
			Parent = parent
		})
	end
end

function ClassShop:onAction()
	local selectedId = self.selectedId
	local class = Classes[selectedId]
	local profile = self.profile

	if class.crate and not profile.classes[selectedId] then
		self.lobbyView:openMenu("Crates", class.crate)
		return
	end

	if
		Missions.isMission(class) and not profile.classes[selectedId]
		or (class.comingSoon or profile.class == selectedId)
	then
		return
	end

	if profile.classes[selectedId] then
		self.request:FireServer("SelectClass", selectedId)
		return
	end

	self:setConfirming(true)
	ShopParts.confirm(self.shop.window.root, {
		Place = "Class",
		Icon = class.emblem,
		Rarity = class.rarity,
		Name = class.name,
		Description = `{class.description}. It is selected as soon as you buy it.`,
		Price = class.price,
		Money = profile.money,
		Guide = selectedId == self.guideClass,
		OnConfirm = function()
			self.request:FireServer("BuyClass", selectedId)
		end,
		OnClosed = function()
			self:setConfirming(false)
		end
	})
end

function ClassShop:isNew(p: string): boolean
	local newClasses = self.profile.newClasses
	return typeof(newClasses) == "table" and newClasses[p] == true and not self.seenClasses[p]
end

function ClassShop:masteryOf(p: string)
	local mastery = self.profile.mastery

	if typeof(mastery) ~= "table" or not self.profile.classes[p] then
		return nil
	end

	local v6

	if typeof(mastery.classes) == "table" then
		v6 = mastery.classes[p]
	end

	return Mastery.classSummary(p, v6)
end

function ClassShop:hasTreeWindow()
	local lobbyView = self.lobbyView
	return lobbyView.hasMenu ~= nil and lobbyView:hasMenu("Mastery")
end

function ClassShop:gearDefOf(p: string, p2: string)
	local v6 = self.profile.gearLevels[p2] or 0
	local v7 = GearLevels.at(p2, v6) or Gear[p2]
	local mastery = self.profile.mastery
	local v8

	if typeof(mastery) == "table" and typeof(mastery.classes) == "table" then
		v8 = mastery.classes[p]
	end

	if v8 and typeof(v8.picks) == "table" then
		return (Mastery.applyGear(v7, p2, p, v8.picks))
	end

	return v7
end

function ClassShop.masteryLearnable(p)
	local mastery = p and p.mastery

	if typeof(mastery) ~= "table" or not script.Parent:FindFirstChild("MasteryTree") then
		return false
	end

	local class = p.class or "Survivor"

	if not Mastery.treeOf(class) then
		return false
	end

	local v6

	if typeof(mastery.classes) == "table" then
		v6 = mastery.classes[class]
	end

	return Mastery.classSummary(class, v6).learnable
end

function ClassShop:setConfirming(confirming: boolean)
	self.confirming = confirming

	for _, highlight in self.highlights do
		highlight.setVisible(not confirming)
	end
end

function ClassShop:guideHighlight(p, p2: number)
	local v6 = GuideCard.highlight(p, nil, "none", 0, p2)
	v6.setVisible(not self.confirming)
	table.insert(self.highlights, v6)
end

function ClassShop:setGuide(guideClass: string?)
	if self.guideClass == guideClass then
		return
	end

	self.guideClass = guideClass

	if self:isOpen() then
		self:refresh()
	end
end

local function setChip(row, p: string?, text: string, textColor: Color3, color6: Color3?, flag: boolean?)
	row.chipIcon.Visible = p ~= nil

	if p then
		Kit.setIcon(row.chipIcon, p)
	end

	row.chipText.Text = text
	row.chipText.TextColor3 = textColor
	local chipText = row.chipText
	local fontFace = if p == "money" then font.display else font.bold
	chipText.FontFace = fontFace
	row.chip.BackgroundColor3 = color6 or color.inset
	row.chip.BackgroundTransparency = flag and 1 or 0.15
	local pad = row.chip:FindFirstChild("Pad")

	if pad then
		pad.PaddingLeft = UDim.new(0, flag and 0 or 6)
	end
end

function ClassShop:refresh()
	local profile = self.profile
	self.shop.setMoney(profile.money)

	for _, highlight in self.highlights do
		highlight.destroy()
	end

	table.clear(self.highlights)
	local guideClass

	if self.guideClass and not profile.classes[self.guideClass] then
		guideClass = self.guideClass
	end

	if guideClass and self.rows[guideClass] and self.selectedId ~= guideClass then
		self:guideHighlight(self.rows[guideClass].card.button, -4)
	end

	for k, row in self.rows do
		local class = Classes[k]
		local v6 = not Crates.hides(class, Players.LocalPlayer)

		if row.shown ~= v6 then
			row.shown = v6
			row.card.button.Visible = v6
		end

		row.card.setSelected(k == self.selectedId)
		local mastery = self:masteryOf(k)
		local v7

		if Mastery.treeOf(k) == nil then
			v7 = false
		else
			v7 = self:hasTreeWindow()
		end

		local redDot = Kit.redDot
		local button = row.card.button
		local v8 = self:isNew(k)

		if not v8 then
			if mastery == nil then
				v8 = false
			else
				v8 = v7 and mastery.learnable
			end
		end

		redDot(button, v8)

		if class.crate and not profile.classes[k] then
			local series = Crates.seriesOf(class.crate)
			setChip(row, series.icon, series.name, series.tint:Lerp(color2, 0.35))
		elseif class.comingSoon then
			setChip(row, "lock", "Coming soon", color.textDim)
		elseif Missions.isMission(class) and not profile.classes[k] then
			setChip(row, "lock", "Mission", color.wave)
		elseif mastery then
			local formatted = `Lv {mastery.level}`
			local lerped = color3:Lerp(color2, 0.15)
			row.chipIcon.Visible = false

			row.chipText.Text = formatted
			row.chipText.TextColor3 = lerped
			row.chipText.FontFace = font.bold
			row.chip.BackgroundColor3 = color.inset
			row.chip.BackgroundTransparency = 1
			local pad = row.chip:FindFirstChild("Pad")

			if pad then
				pad.PaddingLeft = UDim.new(0, 0)
			end
		elseif profile.class == k then
			setChip(row, "check", "Selected", color.selected)
		elseif profile.classes[k] then
			setChip(row, "check", "Owned", color.clear)
		else
			setChip(row, "money", ShopParts.withCommas(class.price), color.money)
		end
	end

	local selectedId = self.selectedId
	local class = Classes[selectedId]
	self.className.Text = class.name
	self.chipHolder:ClearAllChildren()
	ShopParts.rarityChip(class.rarity, {
		TextSize = compact and 24 or 13,
		Size = UDim2.fromOffset(0, compact and 29 or 22),
		Parent = self.chipHolder
	})

	self.roleLabel.Text = class.role
	Kit.setIcon(self.emblem, class.emblem)
	self.emblem.ImageTransparency = class.comingSoon and 0.4 or 0
	self.lock.Visible = class.comingSoon == true
	self.tagline.Text = class.tagline or class.description or ""

	local action = self.action
	local v6 = profile.classes[selectedId] == true
	action.face.SelectionOrder = selectedId == guideClass and not v6 and -5 or 0
	local v7 = class.price - profile.money

	local classTrial = ReplicatedStorage.Shared.Defs:FindFirstChild("ClassTrial")
	local visible

	if classTrial and not v6 then
		local success, result = pcall(function()
			local module = require(classTrial)
			return module.canTry(selectedId, profile, Players.LocalPlayer)
		end)
		visible = success and result == true
	else
		visible = false
	end

	self.trialButton.root.Visible = visible
	self.note.Size = UDim2.fromOffset(v - 248 - 24 - (visible and 162 or 0), 72)

	if self.tryButton then
		self.tryButton.root.Visible = not (v6 or class.comingSoon or visible)
	end

	local mastery = self:masteryOf(selectedId)
	local v8

	if Mastery.treeOf(selectedId) == nil then
		v8 = false
	else
		v8 = self:hasTreeWindow()
	end

	self.levelChip.Visible = mastery ~= nil
	self.xpView.root.Visible = mastery ~= nil
	self.tagline.Visible = mastery == nil

	if mastery then
		self.levelText.Text = `Lv {mastery.level}`
		local xpView = self.xpView
		xpView.bar.fill.Size = UDim2.fromScale(
			not (mastery.xpNext > 0) and 1 or math.clamp(mastery.xpInLevel / mastery.xpNext, 0, 1),
			1
		)
		local v9 = mastery.xpNext <= 0
		xpView.nextIcon.Visible = not v9
		xpView.nextText.Text = v9 and "Max level" or `+1 at Lv {mastery.level + 1}`
		local passes = profile.passes
		local doubleXp = xpView.doubleXp
		doubleXp.Visible = typeof(passes) == "table" and passes.DoubleXp == true
	end

	local masteryCard = self.masteryCard

	if masteryCard then
		if mastery == nil then
			v8 = false
		end

		local enabled = v8 and mastery.points > 0
		masteryCard.openable = v8
		masteryCard.edge.Enabled = enabled
		masteryCard.star.ImageTransparency = v8 and 0 or 0.65
		masteryCard.lock.Visible = not v8
		masteryCard.points.Visible = v8
		masteryCard.lockedText.Visible = not v8
		masteryCard.open.root.Visible = v8
		local title = masteryCard.title
		local textColor

		if v8 then
			textColor = Color3.fromRGB(207, 232, 255)
		else
			textColor = color.textDim
		end

		title.TextColor3 = textColor
		masteryCard.lockedText.Text = v6 and "Coming soon" or "Unlock the class to level up"

		if v8 then
			masteryCard.pointsText.Text = mastery.points == 1 and "1 point" or `{mastery.points} points`
			local pointsText = masteryCard.pointsText
			local textColor2

			if mastery.points > 0 then
				textColor2 = color2
			else
				textColor2 = color.textDim
			end

			pointsText.TextColor3 = textColor2
		end

		Kit.redDot(masteryCard.button, enabled and mastery.learnable)
	end

	action.setIcon(nil)
	local textColor = color.textDim
	local text

	if class.crate and not v6 then
		local series = Crates.seriesOf(class.crate)
		action.setIcon(series.icon)
		action.setText(`Open {series.name}s`)
		action.setKind("accent")
		action.setEnabled(true)
		text = `Only from the {series.name} (1% per crate, guaranteed by your 100th)`
	elseif Missions.isMission(class) and not v6 then
		action.setText("Mission")
		action.setKind("accent")
		action.setEnabled(false)
		local lines, v9 = Missions.lines(profile, class)
		text = `{lines} · {v9}`
	elseif class.comingSoon and v6 then
		action.setText("Coming soon")
		action.setEnabled(false)
		textColor = color.selected
		text = "You own this class. You can play it when it's ready"
	elseif class.comingSoon then
		action.setText("Coming soon")
		action.setEnabled(false)
		text = `Unlocks for {ShopParts.withCommas(class.price)} money (coming soon)`
	elseif profile.class == selectedId then
		action.setText("✔ Selected")
		action.setKind("accent")
		action.setEnabled(false)
		textColor = color.selected
		text = "You play this class next match"
	elseif v6 then
		action.setText("Select")
		action.setKind("primary")
		action.setEnabled(true)
		text = "You own this class"
	else
		if selectedId == guideClass then
			self:guideHighlight(action.root, 4)
		end

		action.setIcon("money")
		action.setText(ShopParts.priceText(class.price, "  Buy"))
		action.setKind("info")
		action.setEnabled(true)

		if v7 > 0 then
			text = `Need {ShopParts.withCommas(v7)} more money`
			textColor = color.deny
		else
			text = "Selected as soon as you buy it"
		end
	end

	if mastery and not class.comingSoon then
		text = class.tagline or class.description or ""
		textColor = color.text
	end

	self.note.Text = text
	self.note.TextColor3 = textColor

	local v9 = Missions.isMission(class) and not v6
	self.missionBars:setVisible(v9)

	if v9 then
		self.missionBars:set(profile, class)
	end

	self.note.Visible = not v9
	action.root.Visible = not v9
	local v10 = vector2.X - 20 - 248
	local root = self.trialButton.root

	if not v9 then
		v10 = v10 - 12 - 150
	end

	root.Position = UDim2.fromOffset(v10, 564)
	self.trialButton.root.Size = UDim2.fromOffset(v9 and 248 or 150, 72)

	for k, gearCard in self.gearCards do
		local gear = class.gears[k]
		local v11 = gear and Gear[gear]

		if v11 then
			Kit.setIcon(gearCard.icon, v11.icon)
			gearCard.icon.ImageTransparency = 0
			local v12 = profile.gearLevels[gear] or 0
			local name = gearCard.name
			local text2

			if v12 > 0 then
				text2 = `{v11.name} +{v12}`
			else
				text2 = v11.name
			end

			name.Text = text2
			gearCard.short.Text = v11.short or v11.description or ""
			local cost = gearCard.cost
			cost.Text = gearCostShort(self:gearDefOf(selectedId, gear)) -- inferred equivalent call
			gearCard.costIcon.Visible = true
		else
			Kit.setIcon(gearCard.icon, "lock")
			gearCard.icon.ImageTransparency = 0.3
			gearCard.name.Text = class.plannedGears and class.plannedGears[k] or ""
			gearCard.short.Text = "Coming soon"
			gearCard.cost.Text = ""
			gearCard.costIcon.Visible = false
		end
	end

	if self.tip.index then
		self:showTip(self.tip.index)
	end
end

function ClassShop:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function ClassShop:open(scrollTo: string?)
	local selectedId = self.guideClass

	if scrollTo and Classes[scrollTo] then
		selectedId = scrollTo
	elseif not selectedId or self.profile.classes[selectedId] then
		selectedId = self.profile.class
	end

	self.selectedId = selectedId

	self:hideTip()
	self:refresh()
	self.shop.open()

	if not (scrollTo and Classes[scrollTo]) then
		scrollTo = nil
	end

	self.scrollTo = scrollTo
	self.scrollUntil = self.time + 0.5

	for k, row in self.rows do
		row.card.button.SelectionOrder = k == self.scrollTo and -1 or 0
	end

	self.request:FireServer("MenuOpened", "Classes")
end

function ClassShop:close()
	self:hideTip()
	self.shop.close()
end

function ClassShop.isOpen(p)
	return p.shop.isOpen()
end

function ClassShop:update(p: number)
	self.time += p

	for _, highlight in self.highlights do
		highlight.update(self.time)
	end

	local tip = self.tip

	if tip.closeAt and self.time >= tip.closeAt then
		self:hideTip()
	end

	if self.scrollTo then
		self:scrollToRow(self.scrollTo)

		if self.time >= self.scrollUntil then
			self.scrollTo = nil
		end
	end
end

function ClassShop:scrollToRow(p: string)
	local row = self.rows[p]
	local list = self.list
	local button = row and row.card.button

	if not (list and button and button.Visible) then
		return
	end

	local v6 = list.AbsolutePosition.Y - list.CanvasPosition.Y
	local v7 = button.AbsolutePosition.Y - v6
	local y = list.AbsoluteWindowSize.Y
	local v8 = math.max(0, list.AbsoluteCanvasSize.Y - y)
	local v9 = math.clamp(v7 - (y - button.AbsoluteSize.Y) / 2, 0, v8)
	list.CanvasPosition = Vector2.new(0, v9)
end

return ClassShop