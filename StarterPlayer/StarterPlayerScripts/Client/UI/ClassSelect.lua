local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Missions = require(ReplicatedStorage.Shared.Defs.Missions)
local Net = require(ReplicatedStorage.Shared.Net)
local Fx = require(script.Parent.Parent.Fx)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Sounds = require(script.Parent.Parent.Sounds)
local SheetWarm = require(script.Parent.Parent.Pixel.SheetWarm)
local Create = require(script.Parent.Create)
local FullScreen = require(script.Parent.FullScreen)
local Kit = require(script.Parent.Kit)
local MissionBars = require(script.Parent.MissionBars)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local GuideCard = require(script.Parent.GuideCard)
local Style = require(script.Parent.Style)
local TopBar = require(script.Parent.TopBar)
local UltButton = require(script.Parent.UltButton)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)

local ClassSelect = {}
ClassSelect.__index = ClassSelect

ClassSelect.enabled = true

function ClassSelect.on()
	if RunService:IsStudio() and workspace:GetAttribute("ClassSelectOff") == true then
		return false
	end

	local enabled = ClassSelect.enabled

	if enabled == true then
		return true
	elseif enabled == "studio" then
		return (RunService:IsStudio())
	else
		return false
	end
end

local vector2 = Vector2.new(1600, 900)

local v = { 1.3, 1.2 }

local panelTop = 84
local panelBottom = 888

local v2 = 290
local v3 = 672

local v4 = 768
local bigH = 108

local v5 = 900
local v6 = 0

local color3 = Color3.fromRGB(0, 0, 6)

local v7 = { "Q", "E", "R" }

local color4 = Color3.fromRGB(108, 195, 255)
local color5 = Color3.fromRGB(255, 214, 64)

local compact = false
local function T(p: number)
	if compact then
		return (math.round(p * 1.35))
	end

	return p
end

local v8 = {}

for k in Classes do
	table.insert(v8, k)
end

table.sort(v8, function(a, b): boolean
	return Classes[a].order < Classes[b].order
end)

local function colorOf(p: string) -- 3 equivalent calls inferred from this helper
	local class = Classes[p]
	local v9 = class and Guns.rarities[class.rarity]
	return class and class.color or v9 and v9.color or color2
end

local function gearCostText(data)
	local v9

	if data.maxPrice then
		v9 = `{data.price}–{data.maxPrice}`
	else
		v9 = tostring(data.price)
	end

	local v10

	if data.followFree then
		v10 = `{v9} diamonds per combo`
	else
		v10 = `{v9} diamonds`
	end

	local v11 = { v10 }

	if data.priceStep and not data.maxPrice then
		table.insert(v11, `+{data.priceStep} each`)
	end

	if data.duration then
		table.insert(v11, `Lasts {data.duration}s`)
	end

	if data.charges and data.refillAll then
		table.insert(v11, `{data.charges} charges · refill in {data.chargeTime}s`)
	elseif data.charges then
		table.insert(v11, `{data.charges} charges · 1 every {data.chargeTime}s`)
	elseif data.cooldown and data.cooldown >= 1 then
		table.insert(v11, `Cooldown {data.cooldown}s`)
	elseif data.readyGap and data.readyGap > 0 then
		table.insert(v11, `Cooldown {data.readyGap}s`)
	end

	return table.concat(v11, " · ")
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

function ClassSelect.new(p, lobbyView)
	local object = setmetatable({}, ClassSelect)
	compact = Kit.isTouch()

	if compact then
		panelTop = 76
		panelBottom = 788
		v6 = -10
		v2 = 196
		v3 = 576
		v4 = 672
		bigH = 104
		v5 = 796
	end

	object.request = Net.get("Request")
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.selectedId = object.profile.class or "Survivor"
	object.time = 0
	object.seenClasses = {}
	object.guideClass = nil
	object.highlights = {}
	object.confirming = false

	local layer = FullScreen.layer("ClassSelectScreen", p, lobbyView.connections)
	local v9 = Create("Frame", {
		Name = "ClassSelect",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		Visible = false,
		ZIndex = 50,
		Parent = layer
	})

	object.root = v9
	TopBar.cover(v9)

	object.backTint = Create("Frame", {
		Position = UDim2.fromOffset(-400, -400),
		Size = UDim2.new(1, 800, 1, 800),
		BackgroundColor3 = Color3.fromRGB(14, 12, 22),
		BorderSizePixel = 0,
		ZIndex = 50,
		Parent = v9
	})

	object.backArt = Create("ImageLabel", {
		Position = UDim2.fromOffset(-400, -400),
		Size = UDim2.new(1, 800, 1, 800),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = 50,
		Parent = v9
	})

	object.glow = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageTransparency = 0.45,
		ZIndex = 51,
		Parent = v9
	})

	Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, -400, 1, 400),
		Size = UDim2.new(1, 800, 0.35, 400),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 51,
		Parent = v9
	}, { Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.35) }) })

	object.artShadow = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ScaleType = Enum.ScaleType.Fit,
		ImageColor3 = color3,
		ImageTransparency = 0.55,
		Visible = false,
		ZIndex = 52,
		Parent = v9
	})

	object.art = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 52,
		Parent = v9
	})

	local v10 = Create("Frame", {
		Name = "Board",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 1,
		ZIndex = 60,
		Parent = v9
	})

	object.board = v10
	object.scale = Create("UIScale", { Parent = v10 })
	object.fit = Kit.fit(object.scale, p, vector2, 0, 1.6, lobbyView.connections)
	local v11 = Create("Frame", {
		Name = "Left",
		Size = UDim2.fromOffset(400, vector2.Y),
		BackgroundTransparency = 1,
		ZIndex = 53,
		Parent = v9
	})

	object.leftBoard = v11
	object.leftScale = Create("UIScale", { Parent = v11 })
	local v12 = Create("Frame", {
		Name = "Right",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(vector2.X - 1068, vector2.Y),
		BackgroundTransparency = 1,
		ZIndex = 53,
		Parent = v9
	})

	object.rightBoard = v12
	object.rightScale = Create("UIScale", { Parent = v12 })
	local create = Create("Frame", {
		Position = UDim2.fromOffset(-1068, 0),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 1,
		ZIndex = 53,
		Parent = v12
	})

	object.bigEmblem = Kit.icon("classSurvivor", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageTransparency = 0.15,
		Visible = false,
		ZIndex = 52,
		Parent = v9
	})

	object.fade = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 90,
		Parent = v9
	})

	object:createHeader(v11, create)
	object:createList(v11)
	object:createInfo(create)
	object.tip = object:createTooltip(create)
	table.insert(lobbyView.connections, v9:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		object:layoutArt()
	end))

	table.insert(lobbyView.connections, GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
		object:layoutArt()
	end))

	object.unregisterPad = Gamepad.register(v9, {
		back = function()
			object:close()
		end
	})

	object:refresh()
	return object
end

function ClassSelect:createHeader(parent, parent2)
	local button = Kit.button({
		Position = UDim2.fromOffset(20, 4),
		Size = UDim2.fromOffset(72, 68),
		Kind = "secondary",
		Text = "‹",
		TextSize = 40,
		OnClick = function()
			self:close()
		end,
		Parent = parent
	})

	if compact then
		button.root.ZIndex = 2
		self.backHit = ClassSelect.touchHitArea("BackHit", parent, function()
			self:close()
		end)
	end

	Kit.label({
		Position = UDim2.fromOffset(108, 10),
		Size = UDim2.fromOffset(320, 56),
		FontFace = font.display,
		Text = "CLASSES",
		TextSize = compact and 49 or 36,
		Outline = 3,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	local counter = Kit.counter({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(vector2.X - 104, 4),
		Size = UDim2.fromOffset(250, 68),
		Icon = "money",
		IconSize = 36,
		TextSize = compact and 38 or 28,
		Color = color.money,
		Parent = parent2
	})

	Kit.fitText(counter.label, 18)
	self.money = counter
	local button2 = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(vector2.X - 20, 4),
		Size = UDim2.fromOffset(72, 68),
		Kind = "danger",
		Text = "X",
		TextSize = 30,
		OnClick = function()
			self:close()
		end,
		Parent = parent2
	})

	if compact then
		button2.root.ZIndex = 3
		self.closeHit = ClassSelect.touchHitArea("CloseHit", parent2, function()
			self:close()
		end)
	end

	if Admins.canCheat(Players.LocalPlayer) then
		self.devTry = Kit.button({
			Position = UDim2.fromOffset(1074, 18),
			Size = UDim2.fromOffset(170, 40),
			Kind = "secondary",
			Text = "Dev: try next",
			TextSize = 15,
			Visible = false,
			OnClick = function()
				self.request:FireServer("Dev", `Class:{self.selectedId}`)
				self.lobbyView.toast:show(
					`Dev test: you play as {Classes[self.selectedId].name} for this session`,
					color.info
				)
			end,
			Parent = parent2
		})
	end
end

function ClassSelect:createList(parent)
	local v9 = Create("TextButton", {
		Position = UDim2.fromOffset(16, 80),
		Size = UDim2.fromOffset(340, 44),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = parent
	})

	local label = Kit.label({
		Size = UDim2.new(0, 170, 1, 0),
		FontFace = font.heavy,
		TextSize = compact and 26 or 19,
		Fit = 13,
		TextColor3 = Color3.fromRGB(200, 255, 208),
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Parent = v9
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(160, 18),
		BackgroundColor3 = color.inset,
		BorderSizePixel = 0,
		Parent = v9
	}, { Create("UIStroke", { Color = color.panelEdge, Thickness = 2 }) })

	local fill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Color3.fromRGB(120, 230, 120),
		BorderSizePixel = 0,
		Parent = parent2
	})

	v9.Activated:Connect(function()
		if self.nextId then
			self:select(self.nextId)
		end
	end)
	self.next = { root = v9, label = label, fill = fill }

	local list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 128),
		Size = UDim2.fromOffset(372, vector2.Y - 132 - 8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = color.textDim,
		CanvasSize = UDim2.new(),
		Parent = parent
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4)
		})
	})

	self.list = list
	self.rows = {}

	for k, v10 in v8 do
		self.rows[v10] = self:createRow(list, v10, k)
	end
end

function ClassSelect:createRow(parent, p: string, layoutOrder: number)
	local class = Classes[p]
	local rarity = Guns.rarities[class.rarity]
	local v9 = Create("TextButton", {
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(340, 92),
		BackgroundColor3 = Color3.fromRGB(30, 27, 46),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = parent
	})

	local v10 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		Visible = false,
		Parent = v9
	})

	local bandGradient = Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.7, 0.3),
			NumberSequenceKeypoint.new(1, 0.85)
		}),
		Parent = v10
	})

	Create("Frame", {
		Size = UDim2.new(0, 6, 1, 0),
		BackgroundColor3 = rarity and rarity.color or color2,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v9
	})

	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(14, 4),
		Size = UDim2.fromOffset(84, 84),
		BackgroundColor3 = Color3.fromRGB(18, 16, 28),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v9
	})

	local snapIcon = Kit.snapIcon(Kit.icon(class.emblem, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(72, 72),
		ZIndex = 3,
		Parent = parent2
	}))

	local icon = Kit.icon("lock", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 2, 1, 2),
		Size = UDim2.fromOffset(28, 28),
		ZIndex = 4,
		Parent = parent2
	})

	local label = Kit.label({
		Position = UDim2.fromOffset(110, 8),
		Size = UDim2.fromOffset(222, 40),
		FontFace = font.heavy,
		Text = class.name,
		TextSize = compact and 34 or 25,
		Fit = 15,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = v9
	})

	local parent3 = Create("Frame", {
		Position = UDim2.fromOffset(110, 50),
		Size = UDim2.fromOffset(222, 34),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = v9
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local icon2 = Kit.icon("money", {
		Size = UDim2.fromOffset(26, 26),
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = parent3
	})
	local label2 = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = compact and 27 or 20,
		Outline = 1.5,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = parent3
	})

	v9.Activated:Connect(function()
		self:select(p)
	end)
	return {
		button = v9,
		band = v10,
		bandGradient = bandGradient,
		emblem = snapIcon,
		lock = icon,
		name = label,
		subIcon = icon2,
		subText = label2
	}
end

function ClassSelect:createInfo(parent)
	Create("Frame", {
		Position = UDim2.fromOffset(1068, panelTop),
		Size = UDim2.fromOffset(528, panelBottom - panelTop),
		BackgroundColor3 = Color3.fromRGB(14, 12, 24),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = parent
	}, { Create("UIStroke", { Color = color.panelEdge, Thickness = 3 }) })

	self.emblem = Kit.snapIcon(Kit.icon("classSurvivor", {
		Position = UDim2.fromOffset(1080, v6 + 100),
		Size = UDim2.fromOffset(96, 96),
		Parent = parent
	}))

	self.className = Kit.label({
		Position = UDim2.fromOffset(1188, v6 + 96),
		Size = UDim2.fromOffset(392, 58),
		FontFace = font.display,
		TextSize = compact and 62 or 46,
		Fit = 24,
		Outline = 3,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	self.tagLine = Kit.label({
		Position = UDim2.fromOffset(1190, v6 + 152),
		Size = UDim2.fromOffset(390, 28),
		FontFace = font.heavy,
		TextSize = compact and 26 or 19,
		Fit = 13,
		Outline = 1.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	self.statusLine = Kit.label({
		Position = UDim2.fromOffset(1190, v6 + 180),
		Size = UDim2.fromOffset(390, 28),
		FontFace = font.bold,
		TextSize = compact and 26 or 19,
		Fit = 13,
		Outline = 1.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	self.tagline = Kit.label({
		Position = UDim2.fromOffset(1080, 214),
		Size = UDim2.fromOffset(504, 64),
		FontFace = font.bold,
		TextSize = compact and 30 or 22,
		Fit = 15,
		TextWrapped = true,
		Outline = 1.5,
		TextColor3 = Color3.fromRGB(216, 210, 236),
		Visible = not compact,
		Parent = parent
	})

	self.skillRows = {}

	for i = 1, 4 do
		self.skillRows[i] = self:createSkillRow(parent, i)
	end

	self.smallLeft = Kit.button({
		Position = UDim2.fromOffset(1080, v3),
		Size = UDim2.fromOffset(246, 86),
		Kind = "purple",
		Text = "",
		TextSize = compact and 30 or 22,
		OnClick = function()
			self:onSmall(1)
		end,
		Parent = parent
	})

	self.smallRight = Kit.button({
		Position = UDim2.fromOffset(1338, v3),
		Size = UDim2.fromOffset(246, 86),
		Kind = "info",
		Icon = "star",
		Text = "Mastery Tree",
		TextSize = compact and 30 or 22,
		OnClick = function()
			self:onSmall(2)
		end,
		Parent = parent
	})

	self.missionBars = MissionBars.new({
		Position = UDim2.fromOffset(1080, v3 - 6),
		Size = Vector2.new(504, 92),
		TextSize = compact and 24 or 18,
		Compact = compact,
		Visible = false,
		Parent = parent
	})

	self.big = Kit.button({
		Position = UDim2.fromOffset(1080, v4),
		Size = UDim2.fromOffset(504, bigH),
		Kind = "primary",
		Text = "",
		TextSize = compact and 51 or 38,
		OnClick = function()
			self:onBig()
		end,
		Parent = parent
	})

	self.big.label.FontFace = font.display
	self.big.label.RichText = true
	self.smallLeft.label.RichText = true
end

function ClassSelect:createSkillRow(parent, p: number)
	local v9 = v2 + (p - 1) * 94
	local v10 = Create("TextButton", {
		Position = UDim2.fromOffset(1080, v9),
		Size = UDim2.fromOffset(504, 88),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = parent
	})

	local back = card({ Size = UDim2.fromScale(1, 1), Parent = v10 }) -- inferred equivalent call
	local strip = Create("Frame", {
		Position = UDim2.fromOffset(4, 6),
		Size = UDim2.new(0, 5, 1, -12),
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v10
	})

	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(20, 6),
		Size = UDim2.fromOffset(76, 76),
		BackgroundColor3 = Color3.fromRGB(20, 18, 32),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v10
	})

	local snapIcon = Kit.snapIcon(Kit.icon("barricade", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(64, 64),
		ZIndex = 3,
		Parent = parent2
	}))

	local v11 = not (p <= 3) and "T" or v7[p]
	local keyBadge = Kit.keyBadge
	local v12 = {
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.fromOffset(compact and 38 or 28, compact and 38 or 28),
		TextSize = compact and 23 or 17,
		ZIndex = 4,
		Parent = v10
	}
	local v13

	if p <= 3 then
		v13 = InputMode.PAD.gear[p]
	end

	keyBadge(v11, v12, v13)

	local label = Kit.label({
		Position = UDim2.fromOffset(110, 6),
		Size = UDim2.fromOffset(394 - (p == 4 and Kit.isTouch() and 200 or 120), 40),
		FontFace = font.heavy,
		TextSize = compact and 34 or 25,
		Fit = 15,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = v10
	})

	local label2 = Kit.label
	local v14 = {
		Position = UDim2.fromOffset(110, p == 4 and 42 or 46),
		Size = UDim2.fromOffset(386, p == 4 and 44 or 38),
		FontFace = font.bold,
		TextSize = 0,
		TextWrapped = 0,
		LineHeight = 0,
		Fit = 14,
		Outline = 1.5,
		TextColor3 = 0,
		TextXAlignment = 0,
		ZIndex = 3,
		Parent = 0
	}
	local textSize

	if p == 4 then
		textSize = compact and 26 or 19
	else
		textSize = compact and 28 or 21
	end

	v14.TextSize = textSize
	v14.TextWrapped = p == 4
	v14.LineHeight = p == 4 and 0.9 or 1

	v14.TextColor3 = Color3.fromRGB(216, 210, 236)
	v14.TextXAlignment = Enum.TextXAlignment.Left

	v14.Parent = v10
	local short = label2(v14)

	local v15 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 10),
		Size = UDim2.fromOffset(0, 36),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = v10
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon("diamond", {
		Size = UDim2.fromOffset(28, 28),
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = v15
	})
	local label3 = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = compact and 32 or 24,
		TextColor3 = color.diamond,
		Outline = 1.5,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = v15
	})

	v10.MouseEnter:Connect(function()
		if not Kit.isTouch() then
			self:showTip(p)
		end
	end)
	v10.MouseLeave:Connect(function()
		if not Kit.isTouch() then
			self:hideTip(p)
		end
	end)
	v10.SelectionGained:Connect(function()
		self:showTip(p)
	end)
	v10.SelectionLost:Connect(function()
		self:hideTip(p)
	end)
	v10.Activated:Connect(function()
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
	local ultTag

	if p == 4 then
		ultTag = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 8),
			Size = UDim2.fromOffset(260, 40),
			FontFace = font.display,
			TextSize = compact and 30 or 22,
			Fit = 14,
			Outline = 1.5,
			TextXAlignment = Enum.TextXAlignment.Right,
			Visible = false,
			ZIndex = 3,
			Parent = v10
		})
	end

	return {
		button = v10,
		back = back,
		strip = strip,
		icon = snapIcon,
		name = label,
		short = short,
		costRow = v15,
		cost = label3,
		ultTag = ultTag
	}
end

function ClassSelect:createTooltip(parent)
	local v9

	if PixelUi.on() then
		v9 = PixelUi.image("ui_tooltip", {
			Size = UDim2.fromOffset(420, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 30,
			Parent = parent
		})
	else
		v9 = Create("Frame", {
			Size = UDim2.fromOffset(420, 0),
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
		Parent = v9
	})

	Create("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = v9
	})
	return {
		frame = v9,
		text = Kit.label({
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = font.bold,
			TextSize = compact and 27 or 20,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
			ZIndex = 31,
			Parent = v9
		}),
		cost = Kit.label({
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = font.bold,
			TextSize = compact and 24 or 18,
			TextWrapped = true,
			TextColor3 = color.diamond,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
			ZIndex = 31,
			Parent = v9
		}),
		index = nil,
		closeAt = nil
	}
end

function ClassSelect:showTip(p: number)
	local class = Classes[self.selectedId]
	local v9 = class and class.gears[p]
	local v10 = v9 and Gear[v9]
	local tip = self.tip
	local v11

	if p == 4 and UltButton.on() then
		v11 = UltButton.def(self.selectedId)
	end

	if v11 then
		local mastery = self:masteryOf(self.selectedId)
		local v12 = UltButton.unlockLevel()
		local v13

		if mastery == nil then
			v13 = false
		else
			v13 = v12 <= mastery.level
		end

		tip.index = p
		tip.closeAt = nil
		tip.text.Text = v11.description or v11.short or ""
		local cost = tip.cost
		local text

		if v13 then
			text = InputMode.isGamepad() and "Fills up in battle · D-pad left when full"
				or Kit.isTouch() and "Fills up in battle · tap the button when full"
				or "Fills up in battle · press T when it's full"
		else
			text = `Unlocks at Mastery Lv {v12} · fills up in battle`
		end

		cost.Text = text

		tip.frame.AnchorPoint = Vector2.new(1, 0.5)
		tip.frame.Position = UDim2.fromOffset(1060, v2 + (p - 1) * 94 + 44)
		tip.frame.Visible = true
	else
		if not v10 then
			tip.frame.Visible = false
			return
		end

		tip.index = p
		tip.closeAt = nil
		tip.text.Text = v10.description or ""
		tip.cost.Text = gearCostText(self:gearDefOf(self.selectedId, v9))

		tip.frame.AnchorPoint = Vector2.new(1, 0.5)
		tip.frame.Position = UDim2.fromOffset(1060, v2 + (p - 1) * 94 + 44)
		tip.frame.Visible = true
	end
end

function ClassSelect:hideTip(p: number?)
	local tip = self.tip

	if p == nil or tip.index == p then
		tip.frame.Visible = false
		tip.index = nil
		tip.closeAt = nil
	end
end

function ClassSelect:gearDefOf(p: string, p2: string)
	local v9 = self.profile.gearLevels[p2] or 0
	local v10 = GearLevels.at(p2, v9) or Gear[p2]
	local mastery = self.profile.mastery
	local v11

	if typeof(mastery) == "table" and typeof(mastery.classes) == "table" then
		v11 = mastery.classes[p]
	end

	if v11 and typeof(v11.picks) == "table" then
		return (Mastery.applyGear(v10, p2, p, v11.picks))
	end

	return v10
end

function ClassSelect:masteryOf(p: string)
	local mastery = self.profile.mastery

	if typeof(mastery) ~= "table" or not self.profile.classes[p] then
		return nil
	end

	local v9

	if typeof(mastery.classes) == "table" then
		v9 = mastery.classes[p]
	end

	return Mastery.classSummary(p, v9)
end

function ClassSelect:hasTreeWindow()
	local lobbyView = self.lobbyView
	return lobbyView.hasMenu ~= nil and lobbyView:hasMenu("Mastery")
end

function ClassSelect:isNew(p: string): boolean
	local newClasses = self.profile.newClasses
	return typeof(newClasses) == "table" and newClasses[p] == true and not self.seenClasses[p]
end

function ClassSelect.canTry(p, p2: string)
	local classTrial = ReplicatedStorage.Shared.Defs:FindFirstChild("ClassTrial")

	if not classTrial then
		return false
	end

	local success, result = pcall(function()
		local module = require(classTrial)
		return module.canTry(p2, p.profile, Players.LocalPlayer)
	end)

	return success and result == true
end

function ClassSelect:select(selectedId: string)
	if self.selectedId ~= selectedId then
		Sounds.play("UIClick")
	end

	self.selectedId = selectedId

	if self:isNew(selectedId) then
		self.seenClasses[selectedId] = true
		self.request:FireServer("ClassSeen", selectedId)
	end

	self:hideTip()
	self:refresh()
	self:slideArt()
end

function ClassSelect:paintArt()
	local selectedId = self.selectedId
	local class = Classes[selectedId]
	local imageColor = colorOf(selectedId) -- inferred equivalent call
	local art = PixelUi.art(self.art, `class_{selectedId}`, Enum.ScaleType.Fit)
	self.artWaiting = art and FullScreen.fadeIn(self.art, 0)

	local artSize = self.art.ImageRectSize

	if not (art and artSize.X > 0 and artSize.Y > 0) then
		artSize = Vector2.new(148, 199)
	end

	if artSize ~= self.artSize then
		self.artSize = artSize
		self:layoutArt()
	end

	self.art.Visible = art
	local artShadow = self.artShadow
	artShadow.Visible = art

	if art then
		artShadow.Image = self.art.Image
		artShadow.ImageRectOffset = self.art.ImageRectOffset
		artShadow.ImageRectSize = self.art.ImageRectSize
		FullScreen.fadeIn(artShadow, 0.55)
	end

	self.hasArt = art
	self.bigEmblem.Visible = not art

	if not art then
		Kit.setIcon(self.bigEmblem, class.emblem)
	end

	local visible = FullScreen.paintBack(self.backArt, selectedId)
	self.backArt.Visible = visible
	self.backTint.BackgroundColor3 = Color3.fromRGB(10, 9, 16):Lerp(imageColor, 0.12)
	self.glow.ImageColor3 = imageColor
	self.glow.Visible = not visible
end

function ClassSelect.metrics(vector2_2: Vector2, p: number)
	local available = vector2_2.Y - p
	local v9 = available / vector2.Y

	if vector2_2.X < vector2.X * v9 then
		v9 = vector2_2.X / vector2.X
	end

	local margin = compact and 10 or math.round(28 * v9)
	local topGap = compact and 0 or math.round(12 * v9)
	local v10 = compact and 6 or topGap
	local v11 = vector2_2.Y - v10
	local sR = math.min(v11 / v5, v9 * vector2.Y / v5 * v11 / available)

	if not compact then
		sR *= 0.97
	end

	local rightW = (vector2.X - 1068) * sR
	local sL

	if compact then
		sL = v9
	else
		sL = v9 * 0.88
	end

	if compact then
		for _, v12 in v do
			if vector2_2.X - margin * 2 - rightW - 400 * v9 * v12 >= 266.40000000000003 then
				sL = v9 * v12
				break
			end
		end
	end

	return {
		available = available,
		s = v9,
		sL = sL,
		sR = sR,
		margin = margin,
		topGap = topGap,
		rightW = rightW,
		vTop = v10 + math.clamp(math.floor((v11 - v5 * sR) / 2), 0, 14)
	}
end

function ClassSelect.columns()
	return {
		designW = vector2.X,
		x = 1080,
		width = 504,
		panelTop = panelTop,
		panelBottom = panelBottom,
		smallH = 86,
		bigH = bigH,
		hitMin = 48
	}
end

function ClassSelect.touchHitArea(name: string, parent, callback)
	local create = Create("TextButton", {
		Name = name,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		ZIndex = name == "BackHit" and 1 or 2,
		Parent = parent
	})

	create.Activated:Connect(function()
		Sounds.play("UIClick")
		callback()
	end)
	return create
end

function ClassSelect:placeTouchHits(p, data, p2: number, vector2_2: Vector2, vector2_3: Vector2, vector2_4: Vector2)
	local sR = data.sR
	local v9 = vector2_2.X - data.margin - vector2.X * sR
	local v10 = v9 + (vector2.X - 92) * sR
	local v11 = data.vTop + 4 * sR
	local v12 = v10 - 2
	local v13 = -vector2_3.Y
	local v14 = math.max(v11 + 68 * sR + 8, 48)
	self.Position = UDim2.fromOffset((v12 - v9) / sR, (v13 - data.vTop) / sR)
	self.Size = UDim2.fromOffset((vector2_4.X - vector2_3.X - v12) / sR, (v14 - v13) / sR)

	local sL = data.sL
	local v15 = p2 + data.topGap
	local v16 = -vector2_3.X
	local v17 = data.margin + 100 * sL
	local v18 = math.max(v15 + 76 * sL, p2 + 48)
	p.Position = UDim2.fromOffset((v16 - data.margin) / sL, (p2 - v15) / sL)
	p.Size = UDim2.fromOffset((v17 - v16) / sL, (v18 - p2) / sL)
end

function ClassSelect:layoutArt()
	local root = self.root
	local absoluteSize = root.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local topBarBottom = Kit.topBarBottom()
	local metrics = ClassSelect.metrics(absoluteSize, topBarBottom)
	local available = metrics.available
	local s = metrics.s
	local sL = metrics.sL
	local sR = metrics.sR
	local margin = metrics.margin
	local topGap = metrics.topGap
	local rightW = metrics.rightW
	self.leftScale.Scale = sL
	self.leftBoard.Position = UDim2.fromOffset(margin, topBarBottom + topGap)
	local v9 = (available - topGap) / sL
	self.leftBoard.Size = UDim2.fromOffset(400, v9)
	self.list.Size = UDim2.fromOffset(372, (math.max(100, v9 - 132 - 8)))
	self.listScale = sL
	self.rightScale.Scale = sR
	self.rightBoard.Size = UDim2.fromOffset(vector2.X - 1068, v5)
	self.rightBoard.Position = UDim2.fromOffset(absoluteSize.X - margin, metrics.vTop)
	local layerCollector = self.closeHit and root:FindFirstAncestorWhichIsA("LayerCollector")

	if layerCollector then
		ClassSelect.placeTouchHits(
			self.closeHit,
			self.backHit,
			metrics,
			topBarBottom,
			absoluteSize,
			root.AbsolutePosition - layerCollector.AbsolutePosition,
			layerCollector.AbsoluteSize
		)
	end

	local v10 = margin + 400 * sL
	local v11 = absoluteSize.X - margin - rightW
	local v12, v13

	if self.artSize then
		v12 = self.artSize.X
		v13 = self.artSize.Y
	else
		v13 = 199
		v12 = 148
	end

	local v14 = math.max(148, v11 - v10)
	local v15 = math.round((v10 + v11) / 2)

	local v16 = 40 * s
	local artK = math.min(math.max(1, (available - v16 * 2) / v13), (math.max(1, v14 * 1.2 / 148)))
	local v17 = math.round(v12 * artK)
	local v18 = math.round(v13 * artK)
	self.artBase = UDim2.fromOffset(v15, (math.round(topBarBottom + available - v16 - v18)))
	self.art.Size = UDim2.fromOffset(v17, v18)
	self.art.Position = self.artBase
	self.artMovedBase = nil
	self.artK = artK
	self.artShadow.Size = self.art.Size
	self.artShadow.Position = self.artBase + self:shadowOffset()
	local v19 = math.floor((math.min(v14 * 0.8, available * 0.55)))
	self.emblemBase = UDim2.fromOffset(v15, topBarBottom + math.round(available * 0.5))
	self.bigEmblem.Size = UDim2.fromOffset(v19, v19)
	self.bigEmblem.Position = self.emblemBase
	local v20 = math.max(artK * 148, v19) * 1.9
	self.glow.Position = UDim2.fromOffset(v15, topBarBottom + available * 0.45)
	self.glow.Size = UDim2.fromOffset(v20, v20)
end

function ClassSelect:shadowOffset()
	local artK = self.artK or 1
	return UDim2.fromOffset(math.round(6 * artK), (math.round(3 * artK)))
end

function ClassSelect:moveArt()
	local artBase = self.artBase

	if not (artBase and self.hasArt) then
		return
	end

	local artK = self.artK or 1
	local v9 = self.time - (self.slideStart or -100)
	local artDx

	if v9 < 0.2 then
		local v10 = math.clamp(v9 / 0.2, 0, 1)
		artDx = math.round((1 - v10) * 60 * (1 - v10))
	else
		artDx = 0
	end

	local v10 = 0
	local v11 = v9 - 0.2

	if v11 >= 0 and v11 < 0.22 then
		v10 = math.sin(3.141592653589793 * v11 / 0.22) * 0
	elseif v11 >= 0.22 then
		v10 = (1 - math.cos((v11 - 0.22) / 2.8 * 2 * 3.141592653589793)) * 2 / 2
	end

	local artDy = -math.round(v10 * artK)

	if artDx == self.artDx and artDy == self.artDy and artBase == self.artMovedBase then
		return
	end

	self.artDx = artDx
	self.artDy = artDy
	self.artMovedBase = artBase
	self.art.Position = artBase + UDim2.fromOffset(artDx, artDy)
	self.artShadow.Position = artBase + self:shadowOffset() + UDim2.fromOffset(artDx, artDy)
end

function ClassSelect:slideArt()
	if not self.artBase then
		return
	end

	local v9 = if self.hasArt then self.art else self.bigEmblem

	if v9 == self.art then
		local artWaiting = self.artWaiting
		self.slideStart = self.time
		self:moveArt()

		if not artWaiting then
			self.art.ImageTransparency = 1
			Kit.tween(self.art, 0.2, { ImageTransparency = 0 }, Enum.EasingStyle.Quad)
			self.artShadow.ImageTransparency = 1
			Kit.tween(self.artShadow, 0.2, { ImageTransparency = 0.55 }, Enum.EasingStyle.Quad)
		end
	else
		local emblemBase = self.emblemBase or self.bigEmblem.Position
		self.bigEmblem.Position = emblemBase + UDim2.fromOffset(60, 0)
		self.bigEmblem.ImageTransparency = 1
		Kit.tween(self.bigEmblem, 0.2, { Position = emblemBase, ImageTransparency = 0.15 }, Enum.EasingStyle.Quad)
	end
end

function ClassSelect:nextClass()
	local v9 = 1e999
	local class = nil

	for _, v10 in v8 do
		local class2 = Classes[v10]

		if self.profile.classes[v10] or class2.crate or class2.comingSoon or Missions.isMission(class2) then
			continue
		end

		if not ((class2.price or 0) > 0) or not (class2.price < v9) or Crates.hides(class2, Players.LocalPlayer) then
			continue
		end

		v9 = class2.price
		class = v10
	end

	return class
end

local function setSub(row, icon: string?, name: string, textColor: Color3) -- 1 equivalent call inferred from this helper
	row.subIcon.Visible = icon ~= nil

	if icon then
		Kit.setIcon(row.subIcon, icon)
	end

	row.subText.Text = name
	row.subText.TextColor3 = textColor
	local subText = row.subText
	local fontFace = if icon == "money" then font.display else font.bold
	subText.FontFace = fontFace
end

function ClassSelect:refresh()
	local profile = self.profile
	self.money.label.Text = ShopParts.withCommas(profile.money or 0)
	local selectedId = self.selectedId

	local class = self:nextClass()
	self.nextId = class
	self.next.root.Visible = class ~= nil

	if class then
		local price = Classes[class].price
		self.next.label.Text = `Next: {Classes[class].name}`
		self.next.fill.Size = UDim2.fromScale(math.clamp((profile.money or 0) / math.max(price, 1), 0, 1), 1)
	end

	local count = 0

	for k, row in self.rows do
		local class2 = Classes[k]
		local visible = not Crates.hides(class2, Players.LocalPlayer)
		row.button.Visible = visible

		if visible then
			count += 1
		end

		local v9 = profile.classes[k] == true
		local visible2 = k == selectedId
		local v10 = colorOf(k) -- inferred equivalent call
		row.band.Visible = visible2

		if visible2 then
			row.bandGradient.Color = ColorSequence.new(v10:Lerp(color2, 0.3), v10)
		end

		row.button.BackgroundTransparency = visible2 and 1 or 0.45
		row.emblem.ImageTransparency = (v9 or visible2) and 0 or 0.45
		row.lock.Visible = not v9
		local name = row.name
		local textColor

		if visible2 then
			textColor = color2
		elseif v9 then
			textColor = Color3.fromRGB(232, 228, 244)
		else
			textColor = color.textDim
		end

		name.TextColor3 = textColor
		local mastery = self:masteryOf(k)
		local v11

		if Mastery.treeOf(k) == nil then
			v11 = false
		else
			v11 = self:hasTreeWindow()
		end

		local redDot = Kit.redDot
		local button = row.button
		local v12 = self:isNew(k)

		if not v12 then
			if mastery == nil then
				v12 = false
			else
				v12 = v11 and mastery.learnable
			end
		end

		redDot(button, v12)

		if class2.crate and not v9 then
			local series = Crates.seriesOf(class2.crate)
			setSub(row, series.icon, series.name, series.tint:Lerp(color2, 0.4)) -- inferred equivalent call
		elseif class2.comingSoon then
			local textDim = color.textDim
			row.subIcon.Visible = false

			row.subText.Text = "Coming soon"
			row.subText.TextColor3 = textDim
			row.subText.FontFace = font.bold
		elseif Missions.isMission(class2) and not v9 then
			local wave = color.wave
			row.subIcon.Visible = true

			Kit.setIcon(row.subIcon, "missions")

			row.subText.Text = "Mission"
			row.subText.TextColor3 = wave
			row.subText.FontFace = font.bold
		elseif profile.class == k then
			local text = not mastery and "In use" or `In use · Lv {mastery.level}`
			local color6 = Color3.fromRGB(255, 246, 200)
			row.subIcon.Visible = true

			Kit.setIcon(row.subIcon, "check")

			row.subText.Text = text
			row.subText.TextColor3 = color6
			row.subText.FontFace = font.bold
		elseif mastery then
			local formatted = `Owned · Lv {mastery.level}`
			local lerped = color4:Lerp(color2, 0.15)
			row.subIcon.Visible = false

			row.subText.Text = formatted
			row.subText.TextColor3 = lerped
			row.subText.FontFace = font.bold
		elseif v9 then
			local clear = color.clear
			row.subIcon.Visible = true

			Kit.setIcon(row.subIcon, "check")

			row.subText.Text = "Owned"
			row.subText.TextColor3 = clear
			row.subText.FontFace = font.bold
		else
			local text = ShopParts.withCommas(class2.price)
			local money = color.money
			row.subIcon.Visible = true

			Kit.setIcon(row.subIcon, "money")

			row.subText.Text = text
			row.subText.TextColor3 = money
			row.subText.FontFace = font.display
		end

		if visible2 then
			row.subText.TextColor3 = color2
		end
	end

	self.list.CanvasSize = UDim2.fromOffset(0, count * 100 + 8 - 8)

	local class2 = Classes[selectedId]
	local v9 = profile.classes[selectedId] == true
	local v10 = colorOf(selectedId) -- inferred equivalent call
	local rarity = Guns.rarities[class2.rarity]
	Kit.setIcon(self.emblem, class2.emblem)
	self.className.Text = string.upper(class2.name)
	self.className.TextColor3 = v10:Lerp(color2, 0.55)
	self.tagLine.Text = `{string.upper(rarity and rarity.name or class2.rarity)} · {class2.role or ""}`
	self.tagLine.TextColor3 = rarity and rarity.color or color2
	self.tagline.Text = class2.description or class2.tagline or ""
	local mastery = self:masteryOf(selectedId)
	local textColor = color.textDim
	local text

	if class2.crate and not v9 then
		local series = Crates.seriesOf(class2.crate)
		text = `1% in {series.name}`
		textColor = series.tint:Lerp(color2, 0.5)
	elseif Missions.isMission(class2) and not v9 then
		textColor = color.wave
		text = "Unlock with missions"
	elseif class2.comingSoon then
		text = "Coming soon"
	elseif mastery then
		text = `Mastery Lv {mastery.level}`
		textColor = color4
	elseif v9 then
		textColor = color.clear
		text = "Owned"
	else
		local v11 = class2.price - (profile.money or 0)

		if v11 > 0 then
			text = `{ShopParts.withCommas(class2.price)} money · need {ShopParts.withCommas(v11)} more`
		else
			text = `{ShopParts.withCommas(class2.price)} money`
		end

		textColor = color.money
	end

	self.statusLine.Text = text
	self.statusLine.TextColor3 = textColor

	for k, skillRow in self.skillRows do
		local v11

		if k <= 3 then
			v11 = class2.gears[k]
		end

		local v12 = v11 and Gear[v11]
		skillRow.strip.BackgroundColor3 = v10:Lerp(color2, 0.2)
		skillRow.strip.Visible = v12 ~= nil
		local v13

		if k == 4 and UltButton.on() then
			v13 = UltButton.def(selectedId)
		end

		if skillRow.ultTag then
			skillRow.ultTag.Visible = v13 ~= nil
		end

		if v13 then
			local v14 = UltButton.unlockLevel()
			local v15 = v14 <= (mastery and mastery.level or 0)
			skillRow.strip.Visible = true
			skillRow.strip.BackgroundColor3 = color5
			Kit.setIcon(skillRow.icon, UltButton.iconOf(selectedId))
			skillRow.icon.ImageTransparency = v15 and 0 or 0.35
			skillRow.name.Text = v13.name or "Ultimate"
			local name = skillRow.name
			local textColor2 = if v15 then color5 else color2
			name.TextColor3 = textColor2

			skillRow.short.Text = compact and "" or v13.short or ""

			if compact then
				skillRow.name.Position = UDim2.fromOffset(110, 24)
				skillRow.ultTag.Position = UDim2.new(1, -14, 0, 24)
			end

			skillRow.short.TextColor3 = Color3.fromRGB(216, 210, 236)
			skillRow.costRow.Visible = false
			skillRow.ultTag.Text = v15 and "Unlocked" or `Mastery Lv {v14}`
			local ultTag = skillRow.ultTag
			local textColor3 = if v15 then color5 else color.textDim
			ultTag.TextColor3 = textColor3
		elseif v12 then
			Kit.setIcon(skillRow.icon, v12.icon)
			skillRow.icon.ImageTransparency = 0
			local v14 = profile.gearLevels[v11] or 0
			local name = skillRow.name
			local text2

			if v14 > 0 then
				text2 = `{v12.name} +{v14}`
			else
				text2 = v12.name
			end

			name.Text = text2
			skillRow.name.TextColor3 = color2
			skillRow.short.Text = v12.short or v12.description or ""
			skillRow.short.TextColor3 = Color3.fromRGB(216, 210, 236)
			local cost = skillRow.cost
			cost.Text = gearCostShort(self:gearDefOf(selectedId, v11)) -- inferred equivalent call
			skillRow.costRow.Visible = true
		else
			Kit.setIcon(skillRow.icon, "lock")
			skillRow.icon.ImageTransparency = 0.3
			skillRow.name.Text = k == 4 and "Ultimate" or class2.plannedGears and class2.plannedGears[k] or ""
			skillRow.name.TextColor3 = color.textDim
			skillRow.short.Text = "Coming soon"
			skillRow.short.TextColor3 = color.textDim
			skillRow.costRow.Visible = false
		end
	end

	if self.tip.index then
		self:showTip(self.tip.index)
	end

	local canTry = self:canTry(selectedId)
	local v11

	if Mastery.treeOf(selectedId) == nil then
		v11 = false
	else
		v11 = self:hasTreeWindow()
	end

	local v12 = Missions.isMission(class2) and not v9

	local v13 = not (v9 or class2.crate or v12 or class2.comingSoon)
	local big = self.big
	local smallLeft = self.smallLeft
	local smallRight = self.smallRight
	self.bigAction = nil
	self.leftAction = nil
	big.setIcon(nil)

	if class2.comingSoon then
		big.setText("Coming soon")
		big.setKind("secondary")
		big.setEnabled(false)
	elseif v9 and profile.class == selectedId then
		big.setText("✔ Selected")
		big.setKind("secondary")
		big.setEnabled(false)
	elseif v9 then
		big.setText("Select")
		big.setKind("primary")
		big.setEnabled(true)
		self.bigAction = "select"
	elseif v13 then
		local v14 = class2.price - (profile.money or 0)
		big.setIcon("money")
		local setText = big.setText
		local v15

		if v14 > 0 then
			v15 = `Need {ShopParts.withCommas(v14)} more`
		else
			v15 = ShopParts.priceText(class2.price, "  Buy")
		end

		setText(v15)

		big.setKind(v14 > 0 and "secondary" or "buy")
		big.setEnabled(true)
		self.bigAction = "buy"
	elseif canTry then
		big.setIcon("play")
		big.setText("Try it")
		big.setKind("primary")
		big.setEnabled(true)
		self.bigAction = "try"
	elseif class2.crate then
		big.setIcon(Crates.seriesOf(class2.crate).icon)
		big.setText("View Crate")
		big.setKind("purple")
		big.setEnabled(true)
		self.bigAction = "crate"
	elseif v12 then
		big.setText("Mission")
		big.setKind("secondary")
		big.setEnabled(false)
	else
		big.setIcon("money")
		big.setText(ShopParts.priceText(class2.price, "  Buy"))
		big.setKind("info")
		big.setEnabled(true)
		self.bigAction = "buy"
	end

	if (v9 or v13) and canTry then
		smallLeft.setIcon("play")
		smallLeft.setText("Try it")
		smallLeft.setKind("secondary")
		self.leftAction = "try"
	elseif not v9 and canTry and class2.crate then
		smallLeft.setIcon(Crates.seriesOf(class2.crate).icon)
		smallLeft.setText("View Crate")
		smallLeft.setKind("purple")
		self.leftAction = "crate"
	end

	local visible

	if self.leftAction == nil then
		visible = false
	else
		visible = not v12
	end

	local visible2 = v9 and v11
	smallLeft.root.Visible = visible
	smallRight.root.Visible = visible2

	smallLeft.root.Size = UDim2.fromOffset(visible2 and 190 or 504, 86)
	smallRight.root.Position = UDim2.fromOffset(visible and 1282 or 1080, v3)
	smallRight.root.Size = UDim2.fromOffset(visible and 302 or 504, 86)
	Kit.redDot(smallRight.root, mastery ~= nil and mastery.learnable)
	self.missionBars:setVisible(v12)

	if v12 then
		self.missionBars:set(profile, class2)
	end

	if self.devTry then
		self.devTry.root.Visible = not (v9 or class2.comingSoon)
	end

	self:paintArt()
	self:refreshGuide()
end

function ClassSelect:onBig()
	local selectedId = self.selectedId
	local bigAction = self.bigAction

	if bigAction == "select" then
		self.request:FireServer("SelectClass", selectedId)
	elseif bigAction == "try" then
		self.request:FireServer("ClassTrial", selectedId)
		self:close()
	elseif bigAction == "crate" then
		self.lobbyView:openMenu("Crates", Classes[selectedId].crate)
	elseif bigAction == "buy" then
		self:buy()
	end
end

function ClassSelect:onSmall(p: number)
	local selectedId = self.selectedId

	if p == 2 then
		self.lobbyView:openMastery(selectedId)
	elseif self.leftAction == "try" then
		self.request:FireServer("ClassTrial", selectedId)
		self:close()
	elseif self.leftAction == "crate" then
		self.lobbyView:openMenu("Crates", Classes[selectedId].crate)
	elseif self.leftAction == "buy" then
		self:buy()
	end
end

function ClassSelect:buy()
	local selectedId = self.selectedId
	local class = Classes[selectedId]
	self:setConfirming(true)
	ShopParts.confirm(self.board, {
		Place = "Class",
		FullScreen = true,
		Icon = class.emblem,
		Rarity = class.rarity,
		Name = class.name,
		Description = `{class.description}. It is selected as soon as you buy it.`,
		Price = class.price,
		Money = self.profile.money,
		Guide = selectedId == self.guideClass,
		OnConfirm = function()
			self.request:FireServer("BuyClass", selectedId)
		end,
		OnClosed = function()
			self:setConfirming(false)
		end
	})
end

function ClassSelect:setConfirming(confirming: boolean)
	self.confirming = confirming

	for _, highlight in self.highlights do
		highlight.setVisible(not confirming)
	end
end

function ClassSelect:guideHighlight(p, p2: number)
	local v9 = GuideCard.highlight(p, nil, "none", 0, p2)
	v9.setVisible(not self.confirming)
	table.insert(self.highlights, v9)
end

function ClassSelect:refreshGuide()
	for _, highlight in self.highlights do
		highlight.destroy()
	end

	table.clear(self.highlights)
	local guideClass = self.guideClass

	if not guideClass or self.profile.classes[guideClass] or not self.root.Visible then
		return
	end

	if self.selectedId == guideClass then
		local v9

		if self.bigAction == "buy" then
			v9 = self.big
		elseif self.leftAction == "buy" then
			v9 = self.smallLeft
		end

		if v9 and v9.root.Visible then
			self:guideHighlight(v9.root, 4)
		end
	else
		local row = self.rows[guideClass]

		if row and row.button.Visible then
			self:guideHighlight(row.button, -4)
		end
	end
end

function ClassSelect:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function ClassSelect:setGuide(guideClass: string?)
	if self.guideClass == guideClass then
		return
	end

	self.guideClass = guideClass

	if self:isOpen() then
		self:refresh()
	end
end

local function warmSheets() -- 1 equivalent call inferred from this helper
	SheetWarm.warmClassNow()
end

function ClassSelect:open(selectedId: string?)
	warmSheets() -- inferred equivalent call
	local mastery = self.lobbyView.menus and self.lobbyView.menus.Mastery

	if mastery and mastery.warmAll then
		mastery:warmAll()
	end

	local guideClass = self.guideClass

	if not (selectedId and Classes[selectedId]) then
		selectedId = (not guideClass or self.profile.classes[guideClass]) and (self.profile.class or "Survivor")
			or guideClass
	end

	self.selectedId = selectedId

	self:hideTip()
	self.root.Visible = true
	self:refresh()
	self:layoutArt()
	self:slideArt()

	self.fade.BackgroundTransparency = 0
	Kit.tween(self.fade, 0.15, { BackgroundTransparency = 1 })
	local opened = self.root.Visible and self.opened
	self.opened = true
	self.scrollTo = self.selectedId
	self.scrollUntil = self.time + 1
	self.scrollFrames = 45

	for _, duration in { 0.05, 0.3 } do
		task.delay(duration, function()
			if self:isOpen() then
				self:scrollToRow(self.selectedId)
			end
		end)
	end

	for k, row in self.rows do
		row.button.SelectionOrder = k == self.selectedId and -1 or 0
	end

	local selectedObject = GuiService.SelectedObject
	local row = self.rows[self.selectedId]

	if opened and row and row.button.Visible and selectedObject and selectedObject:IsDescendantOf(self.root) then
		GuiService.SelectedObject = row.button
	end

	self.request:FireServer("MenuOpened", "Classes")
end

function ClassSelect:close()
	self.opened = false
	self:hideTip()
	ShopParts.closeConfirms(self.board)
	self.root.Visible = false
end

function ClassSelect:isOpen()
	return self.root.Visible
end

function ClassSelect:update(p: number)
	self.time += p

	for _, highlight in self.highlights do
		highlight.update(self.time)
	end

	local tip = self.tip

	if tip.closeAt and self.time >= tip.closeAt then
		self:hideTip()
	end

	if self.root.Visible then
		self:moveArt()
	end

	if self.scrollTo then
		self:scrollToRow(self.scrollTo)
		self.scrollFrames = (self.scrollFrames or 0) - 1

		if self.time >= self.scrollUntil and self.scrollFrames <= 0 then
			self.scrollTo = nil
		end
	end
end

function ClassSelect:scrollToRow(p: string)
	local list = self.list
	local row = self.rows[p]

	if not (list and row and row.button.Visible) then
		return
	end

	local count = 0

	for _, v9 in v8 do
		local row2 = self.rows[v9]

		if not (row2 and row2.button.Visible) then
			continue
		end

		if v9 == p then
			break
		end

		count += 1
	end

	local listScale = self.listScale or 1
	local y = list.AbsoluteWindowSize.Y
	local v9 = (count * 100 + 4) * listScale
	local v10 = math.max(0, list.CanvasSize.Y.Offset * listScale - y)
	list.CanvasPosition = Vector2.new(0, (math.clamp(v9 - (y - 92 * listScale) / 2, 0, v10)))
end

return ClassSelect