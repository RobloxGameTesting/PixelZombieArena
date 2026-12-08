local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Difficulty = require(ReplicatedStorage.Shared.Defs.Difficulty)
local Maps = require(ReplicatedStorage.Shared.Defs.Maps)
local TodayMap = require(ReplicatedStorage.Shared.Defs.TodayMap)
local Net = require(ReplicatedStorage.Shared.Net)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Create = require(script.Parent.Parent.UI.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Kit = require(script.Parent.Parent.UI.Kit)
local MapPoster = require(script.Parent.Parent.UI.MapPoster)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)

local function playableMaps()
	local enabled = PixelArt.enabled()
	local maps = {}

	for _, map in Maps do
		if map.hidden or not (not enabled or PixelArt.MAPS[map.id]) then
			continue
		end

		table.insert(maps, map)
	end

	return maps
end

local color = Style.color
local font = Style.font
local vector2 = Vector2.new(520, 496)
local vector2_2 = Vector2.new(520, 348)

local vector2_3 = Vector2.new(880, 412)
local vector2_4 = Vector2.new(400, 180)

local vector2_5 = Vector2.new(84, 38)

local color2 = Color3.fromRGB(246, 247, 251)
local color3 = Color3.fromRGB(88, 96, 118)
local color4 = Color3.fromRGB(20, 17, 28)
local color5 = Color3.fromRGB(10, 14, 40)

local color6 = Color3.fromRGB(255, 120, 108)
local color7 = Color3.fromRGB(10, 40, 24)
local vector2_6 = Vector2.new(400, 150)
local vector2_7 = Vector2.new(500, 180)
local vector2_8 = Vector2.new(96, 40)

local v = {
	W = vector2_7.X,
	H = vector2_7.Y,
	ICON = 34,
	TITLE_X = 58,
	TITLE_H = 34,
	TITLE_TEXT = 21,
	SLOT_Y = 52,
	SLOT_H = 40,
	NAME_TEXT = 15,
	TEXT_Y = 104,
	TEXT_H = 54,
	TEXT_SIZE = 20,
	START = Vector2.new(260, 60),
	START_TEXT = 26,
	WAIT_ROW = 26,
	WAIT_TEXT = 17,
	FILL_ROW = 46,
	FILL_TEXT = 18,
	LEAVE = vector2_8,
	LEAVE_TEXT = 18,
	TUNE_ROW = 52,
	MAP_ROW = 52,
	MAP_TEXT = 20,
	MAP_NAME_TEXT = 26,
	TOGGLE = Vector2.new(80, 32),
	TOGGLE_TEXT = 16,
	COUNT = Vector2.new(44, 38),
	COUNT_STEP = 48,
	COUNT_TEXT = 20,
	MARGIN = 16,
	HEIGHT_SHARE = 0.45
}

local v2 = {
	W = 980,
	H = 216,
	ICON = 44,
	TITLE_X = 72,
	TITLE_H = 56,
	TITLE_TEXT = 30,
	SLOT_Y = 76,
	SLOT_H = 56,
	NAME_TEXT = 26,
	TEXT_Y = 142,
	TEXT_H = 64,
	TEXT_SIZE = 30,
	START = Vector2.new(360, 64),
	START_TEXT = 36,
	WAIT_ROW = 36,
	WAIT_TEXT = 24,
	FILL_ROW = 60,
	FILL_TEXT = 26,
	LEAVE = Vector2.new(150, 56),
	LEAVE_TEXT = 30,
	TUNE_ROW = 66,
	MAP_ROW = 64,
	MAP_TEXT = 30,
	MAP_NAME_TEXT = 38,
	TOGGLE = Vector2.new(150, 52),
	TOGGLE_TEXT = 26,
	COUNT = Vector2.new(64, 56),
	COUNT_STEP = 72,
	COUNT_TEXT = 30,
	MARGIN = 8,
	HEIGHT_SHARE = 0.5
}

local vector2_9 = Vector2.new(56, 84)

local v3 = { accent = "ui_toggle_on", danger = "ui_button_danger" }

local function toggleSize(p: string, vector2_10: Vector2, p2: number) -- 2 equivalent calls inferred from this helper
	local v4 = p == "Normal" and 4 or math.floor(p2 * 1.1) + 8
	return UDim2.fromOffset(vector2_10.X + v4, vector2_10.Y)
end

local PartyPanel = {}
PartyPanel.__index = PartyPanel

local function paintMapArt(label, shade, id: string, night: boolean)
	local formatted = `card_{id}`
	local v4 = night and PixelUi.sprite(`{formatted}_night`) ~= nil
	local art = PixelUi.art

	if v4 then
		formatted = `{formatted}_night`
	end

	art(label, formatted, Enum.ScaleType.Crop)
	shade.Visible = night and not v4
end

local function createMapArt(parent, id: string)
	local parent2 = Create("ImageLabel", {
		Name = id,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = parent
	})

	return parent2, (Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color5,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Visible = false,
		Parent = parent2
	}))
end

local class = {}
class.__index = class

function class.new(parent, p)
	local self = setmetatable({
		id = p.art or p.id,
		night = false
	}, class)
	local mapArt, shade2 = createMapArt(parent, p.id)
	self.label = mapArt
	self.shade = shade2
	local label = self.label
	local shade = self.shade
	local formatted = `card_{self.id}`
	PixelUi.art(label, formatted, Enum.ScaleType.Crop)
	shade.Visible = false

	return self
end

function class:setVisible(visible: boolean)
	self.label.Visible = visible
end

function class:setNight(night: boolean)
	if night == self.night then
		return
	end

	self.night = night
	paintMapArt(self.label, self.shade, self.id, night)
end

function class:animate(_: number) end

local function createDots(parent, p: number, p2: number, p3: number, position: UDim2)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(p * p2 + (p - 1) * p3, p2),
		BackgroundTransparency = 1,
		Parent = parent
	})

	local result = {}

	for i = 1, p do
		result[i] = Create("Frame", {
			Position = UDim2.fromOffset((i - 1) * (p2 + p3), 0),
			Size = UDim2.fromOffset(p2, p2),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			Parent = parent2
		}, { Create("UIStroke", { Color = color4, Thickness = 2 }) })
	end

	return parent2, result
end

local function setDots(mapDots, p: number) -- 1 equivalent call inferred from this helper
	for k, item in mapDots do
		local backgroundColor = if k == p then color2 else color3
		item.BackgroundColor3 = backgroundColor
	end
end

local function createMapArrow(parent, position: UDim2, p: number, fn, value: number?, vector2_10: Vector2?)
	local v4 = vector2_10 or vector2_9
	local v5 = Create("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(v4.X, v4.Y),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Image = "",
		ZIndex = 3,
		Parent = parent
	})

	local icon = Kit.icon("play", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(value or 54, value or 54),
		ZIndex = 3,
		Parent = v5
	})

	if p < 0 then
		Kit.flipIcon(icon)
	end

	local create = Create("UIScale", { Parent = icon })
	local function hover(flag: boolean) -- 4 equivalent calls inferred from this helper
		Kit.tween(create, 0.12, {
			Scale = flag and 1.12 or 1
		})
	end
	v5.MouseEnter:Connect(function()
		hover(true) -- inferred equivalent call
	end)
	v5.MouseLeave:Connect(function()
		hover(false) -- inferred equivalent call
	end)
	v5.SelectionGained:Connect(function()
		hover(true) -- inferred equivalent call
	end)
	v5.SelectionLost:Connect(function()
		hover(false) -- inferred equivalent call
	end)
	v5.Activated:Connect(function()
		Sounds.play("UIClick")
		create.Scale = 0.88
		Kit.tween(create, 0.2, { Scale = 1.12 }, Enum.EasingStyle.Back)
		fn()
	end)
	return { root = v5 }
end

function PartyPanel.new(lobbyView)
	local object = setmetatable({}, PartyPanel)
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.myId = Players.LocalPlayer.UserId
	object.setupZone = nil
	object.maps = playableMaps()
	object.mapIndex = 1
	object.maxPlayers = 4
	object.difficulty = "Normal"
	object.posters = {}
	object.time = 0
	object.inParty = false
	object.statusBase = 1
	object.pixel = PixelUi.on()
	local v4 = if Kit.compact() then v2 else v
	object.g = v4
	local g = object.g
	local menuGui = lobbyView.view.menuGui

	local function cancel()
		if object.setupZone then
			object.request:FireServer("ZoneCancel", object.setupZone)
			object:closeSetup()
		end
	end

	object.showCard = not object.pixel or #object.maps > 1

	local showCard = object.pixel and object.showCard
	object.wide = showCard
	local size

	if object.pixel then
		size = if showCard then vector2_3 else vector2_2
	else
		size = vector2
	end

	object.setup = Kit.window({
		Name = "PartySetup",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		Title = "",
		Icon = "party",
		OnClose = cancel,
		BackgroundTransparency = 0,
		Visible = false,
		Parent = menuGui
	})

	local body = object.setup.body
	local parent

	if showCard then
		parent = Create("Frame", {
			Size = UDim2.fromOffset(520, size.Y - Kit.WINDOW_HEADER),
			BackgroundTransparency = 1,
			Parent = body
		})
	else
		parent = body
	end

	local v5 = if showCard then vector2_4 else vector2_6
	local v6 = showCard and 12 or 16
	local inset = Kit.inset({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v6),
		Size = UDim2.fromOffset(v5.X + 8, v5.Y + 8),
		Parent = parent
	})

	object.posterHolder = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v5.X, v5.Y),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = inset
	}, { Create("UICorner", { CornerRadius = Style.radius.small }) })
	local v7

	if showCard then
		v7 = Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundColor3 = Color3.fromRGB(12, 12, 22),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = object.posterHolder
		})
	end

	local v8 = {
		AnchorPoint = Vector2.new(0.5, showCard and 0.5 or 0),
		Position = 0,
		Size = 0,
		AutomaticSize = 0,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = 0
	}
	local position

	if showCard then
		position = UDim2.fromScale(0.5, 0.5)
	else
		position = UDim2.new(0.5, 0, 0, vector2_6.Y + 32)
	end

	v8.Position = position
	v8.Size = UDim2.fromOffset(0, showCard and 34 or 30)
	v8.AutomaticSize = Enum.AutomaticSize.X

	v8.Parent = v7 or body
	local parent2 = Create("Frame", v8, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	Kit.icon("pin", {
		Size = UDim2.fromOffset(26, 26),
		LayoutOrder = 1,
		ZIndex = 3,
		Parent = parent2
	})
	object.mapName = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = showCard and 26 or 24,
		Outline = showCard,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = parent2
	})

	local v9 = v6 + v5.Y + 8 + 34
	local label = Kit.label
	local position2

	if showCard then
		position2 = UDim2.fromOffset(30, v9)
	else
		position2 = UDim2.fromOffset(0, vector2_6.Y + 64)
	end

	local size2

	if showCard then
		size2 = UDim2.fromOffset(460, 46)
	else
		size2 = UDim2.new(1, 0, 0, 18)
	end

	object.mapInfo = label({
		Position = position2,
		Size = size2,
		FontFace = font.medium,
		TextSize = showCard and 18 or 15,
		TextWrapped = showCard,
		Fit = showCard and 14 or 12,
		TextColor3 = color.textDim,
		Parent = parent
	})

	object.todayTag = Create("Frame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color.guide,
		BorderSizePixel = 0,
		ZIndex = 3,
		Visible = false,
		Parent = object.posterHolder
	}, {
		Create("UIStroke", { Color = color7, Thickness = 2 }),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	Kit.icon("money", {
		Size = UDim2.fromOffset(22, 22),
		LayoutOrder = 1,
		ZIndex = 4,
		Parent = object.todayTag
	})
	Kit.label({
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "TODAY'S MAP",
		TextSize = 17,
		TextColor3 = color7,
		LayoutOrder = 2,
		ZIndex = 4,
		Parent = object.todayTag
	})

	local label2 = Kit.label
	local position3

	if showCard then
		position3 = UDim2.fromOffset(30, v9 + 44)
	else
		position3 = UDim2.fromOffset(0, vector2_6.Y + 82)
	end

	local size3

	if showCard then
		size3 = UDim2.fromOffset(460, 20)
	else
		size3 = UDim2.new(1, 0, 0, 18)
	end

	object.todayLine = label2({
		Position = position3,
		Size = size3,
		FontFace = font.heavy,
		TextSize = showCard and 17 or 15,
		Fit = 12,
		TextColor3 = color.guide,
		Text = `+{math.floor(TodayMap.bonus * 100 + 0.5)}% money today`,
		Visible = false,
		Parent = parent
	})

	local v10 = v6 + 4 + v5.Y / 2
	object.previousMap = createMapArrow(parent, UDim2.fromOffset(34, v10), -1, function()
		object:selectMap(object.mapIndex - 1)
	end)
	object.nextMap = createMapArrow(parent, UDim2.new(1, -34, 0, v10), 1, function()
		object:selectMap(object.mapIndex + 1)
	end)

	if showCard then
		local _, mapDots = createDots(parent, #object.maps, 14, 10, UDim2.fromOffset(260, v6 + v5.Y + 8 + 16))
		object.mapDots = mapDots
		object.hardTag = PixelUi.image("ui_button_danger", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.fromOffset(92, 30),
			ZIndex = 3,
			Visible = false,
			Parent = object.posterHolder
		})

		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			Parent = object.hardTag
		})

		Kit.icon("skull", { Size = UDim2.fromOffset(18, 18), ZIndex = 4, Parent = object.hardTag })
		Kit.label({
			Size = UDim2.fromOffset(0, 26),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.heavy,
			Text = "HARD",
			TextSize = 17,
			Outline = true,
			ZIndex = 4,
			Parent = object.hardTag
		})

		Create("Frame", {
			Position = UDim2.fromOffset(510, 16),
			Size = UDim2.new(0, 2, 1, -32),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.91,
			BorderSizePixel = 0,
			Parent = body
		})
	end

	if not object.showCard then
		inset.Visible = false
		parent2.Visible = false
		object.mapInfo.Visible = false
		object.mapArrowsHidden = true
	end

	local v11 = if showCard then vector2_5 else v.TOGGLE
	local textSize = showCard and 20 or v.TOGGLE_TEXT
	local parent3

	if object.pixel then
		local label3 = Kit.label
		local position4

		if showCard then
			position4 = UDim2.fromOffset(528, 12)
		else
			position4 = UDim2.fromOffset(28, 16)
		end

		label3({
			Position = position4,
			Size = UDim2.fromOffset(110, v11.Y),
			FontFace = font.heavy,
			Text = "Difficulty",
			TextSize = showCard and 21 or 19,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = body
		})

		local image = PixelUi.image
		local position5

		if showCard then
			position5 = UDim2.fromOffset(642, 12)
		else
			position5 = UDim2.fromOffset(148, 16)
		end

		parent3 = image("ui_toggle", {
			Name = "DifficultySwitch",
			Position = position5,
			Size = UDim2.fromOffset(0, v11.Y + 6),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 2,
			Parent = body
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3),
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			Parent = parent3
		})

		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = parent3
		})
	else
		parent3 = Create("Frame", {
			Name = "DifficultySwitch",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -10, 1, -10),
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = inset
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })
	end

	object.difficultyButtons = {}

	for k, v12 in Difficulty.order do
		local v13 = Kit.button({
			LayoutOrder = k,
			Size = toggleSize(v12, v11, textSize), -- inferred equivalent call
			Kind = "secondary",
			Icon = v12 ~= "Normal" and "skull" or nil,
			IconSize = math.floor(textSize * 1.1),
			Text = Difficulty.list[v12].name,
			TextSize = textSize,
			OnClick = function()
				object:selectDifficulty(v12)
			end,
			Parent = parent3
		})

		if object.pixel then
			local imageLabel = v13.face:FindFirstChildOfClass("ImageLabel")

			if imageLabel then
				imageLabel.Visible = false
			end

			v13.toggle = PixelUi.image("ui_toggle_on", {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1,
				Visible = false,
				Parent = v13.face
			})
		end

		object.difficultyButtons[v12] = v13
	end

	local v12 = size.X - 528 - 24
	local label3 = Kit.label
	local position4

	if showCard then
		position4 = UDim2.fromOffset(528, 60)
	else
		position4 = UDim2.fromOffset(0, object.pixel and 66 or vector2_6.Y + 86)
	end

	local size4

	if showCard then
		size4 = UDim2.fromOffset(v12, 44)
	else
		size4 = UDim2.new(1, 0, 0, 18)
	end

	local v13 = {
		Position = position4,
		Size = size4,
		FontFace = font.medium,
		TextSize = showCard and 17 or 15,
		TextWrapped = showCard,
		TextXAlignment = 0,
		TextYAlignment = 0,
		Fit = 0,
		TextColor3 = 0,
		Text = "",
		Parent = 0
	}
	local textXAlignment

	if showCard then
		textXAlignment = Enum.TextXAlignment.Left
	else
		textXAlignment = Enum.TextXAlignment.Center
	end

	v13.TextXAlignment = textXAlignment
	local textYAlignment

	if showCard then
		textYAlignment = Enum.TextYAlignment.Top
	else
		textYAlignment = Enum.TextYAlignment.Center
	end

	v13.TextYAlignment = textYAlignment
	v13.Fit = showCard and 13 or 12
	v13.TextColor3 = color.textDim

	v13.Parent = body
	object.difficultyNote = label3(v13)

	local countY = showCard and 140 or object.pixel and 100 or vector2_6.Y + 116
	object.countY = countY
	local label4 = Kit.label
	local position5

	if showCard then
		position5 = UDim2.fromOffset(528, 104)
	else
		position5 = UDim2.fromOffset(28, countY)
	end

	local size5

	if showCard then
		size5 = UDim2.fromOffset(v12, 32)
	else
		size5 = UDim2.fromOffset(110, 52)
	end

	label4({
		Position = position5,
		Size = size5,
		FontFace = font.heavy,
		Text = "Squad size",
		TextSize = showCard and 21 or 19,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = body
	})

	object.campOnly = false
	object.crossOn = false

	if showCard then
		object.campButton = Kit.button({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromOffset(528 + v12, 100),
			Size = UDim2.fromOffset(206, 36),
			Kind = "accent",
			Icon = "party",
			IconSize = 22,
			Text = "Matchmaking: ON",
			TextSize = 17,
			OnClick = function()
				object:setCampOnly(not object.campOnly)
			end,
			Parent = body
		})

		object.campButton.root.Visible = false

		object.campNote = Kit.label({
			Position = UDim2.fromOffset(528, countY + 50 + 3),
			Size = UDim2.fromOffset(v12, 24),
			FontFace = font.medium,
			TextSize = 16,
			Fit = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = color.textDim,
			Text = "",
			Visible = false,
			Parent = body
		})
	end

	object.fillOn = false

	if showCard then
		object.fillButton = Kit.button({
			Position = UDim2.fromOffset(528, countY + 50 + 8),
			Size = UDim2.fromOffset(v12, 38),
			Kind = "secondary",
			Text = "Wait for a full squad",
			TextSize = 18,
			OnClick = function()
				object:setFill(not object.fillOn)
			end,
			Parent = body
		})

		object.fillButton.root.Visible = false
	end

	object.countButtons = {}
	local v14 = showCard and 84 or 86
	local v15 = showCard and 528 or 148

	for i = 1, 4 do
		object.countButtons[i] = Kit.button({
			Position = UDim2.fromOffset(v15 + (i - 1) * v14, countY),
			Size = UDim2.fromOffset(76, showCard and 50 or 54),
			Kind = "secondary",
			Text = tostring(i),
			TextSize = showCard and 28 or 26,
			OnClick = function()
				object:selectCount(i)
			end,
			Parent = body
		})

		object.countButtons[i].label.FontFace = font.display
	end

	local button = Kit.button
	local v16 = {
		AnchorPoint = Vector2.new(0, 1),
		Position = 0,
		Size = 0,
		Kind = "secondary",
		Text = "Cancel",
		TextSize = 22,
		OnClick = 0,
		Parent = 0
	}
	local position6

	if showCard then
		position6 = UDim2.new(0, 528, 1, -20)
	else
		position6 = UDim2.new(0, 24, 1, -20)
	end

	v16.Position = position6
	v16.Size = UDim2.fromOffset(showCard and 104 or 160, 64)

	v16.OnClick = cancel
	v16.Parent = body
	button(v16)

	object.formButton = Kit.button({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -20),
		Size = UDim2.fromOffset(not showCard and 292 or v12 - 114, 64),
		Kind = "primary",
		Icon = "check",
		IconSize = showCard and 28 or 32,
		Text = "Create Squad",
		TextSize = showCard and 22 or 24,
		OnClick = function()
			if object.setupZone then
				local request = object.request
				local v17 = {
					zone = object.setupZone,
					map = object.maps[object.mapIndex].id,
					maxPlayers = object.maxPlayers,
					difficulty = object.difficulty,
					campOnly = object.crossOn and object.maxPlayers > 1 and object.campOnly or nil,
					fill = 0
				}
				local fill

				if object.fillButton and object.maxPlayers > 1 then
					fill = object.fillOn
				end

				v17.fill = fill
				request:FireServer("ZoneConfigure", v17)

				object:closeSetup()
			end
		end,
		Parent = body
	})

	object.fitSetup = Kit.fit(object.setup.scale, menuGui, size, 16, 1.1, lobbyView.connections, function()
		local hud = lobbyView.hud

		if hud and hud.side and hud.emote then
			return math.max(
				hud.side.AbsolutePosition.X + hud.side.AbsoluteSize.X,
				menuGui.AbsoluteSize.X - hud.emote.AbsolutePosition.X
			) + 12
		end

		return 0
	end)

	object.status = Kit.panel({
		Name = "PartyStatus",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(g.W, g.H),
		BackgroundTransparency = 0,
		Active = true,
		Visible = false,
		Parent = menuGui
	})

	object.statusScale = Create("UIScale", { Parent = object.status })
	Kit.icon("party", {
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.fromOffset(g.ICON, g.ICON),
		Parent = object.status
	})

	object.statusTitle = Kit.label({
		RichText = true,
		Position = UDim2.fromOffset(g.TITLE_X, 10),
		Size = UDim2.new(1, -(g.TITLE_X + 16) - g.LEAVE.X - 8, 0, g.TITLE_H),
		FontFace = font.heavy,
		TextSize = g.TITLE_TEXT,
		Fit = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = object.status
	})

	object.todayChipWidth = math.floor(g.TITLE_TEXT * 3.8)
	object.todayChip = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -(16 + g.LEAVE.X + 8), 0, 10),
		Size = UDim2.fromOffset(object.todayChipWidth, g.TITLE_H),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = object.status
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon("money", {
		Size = UDim2.fromOffset(g.TITLE_TEXT, g.TITLE_TEXT),
		LayoutOrder = 1,
		Parent = object.todayChip
	})

	Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = g.TITLE_TEXT - 2,
		TextColor3 = color.guide,
		Outline = true,
		Text = `+{math.floor(TodayMap.bonus * 100 + 0.5)}%`,
		LayoutOrder = 2,
		Parent = object.todayChip
	})

	local parent4 = Create(
		"Frame",
		{
			Position = UDim2.fromOffset(16, g.SLOT_Y),
			Size = UDim2.new(1, -32, 0, g.SLOT_H),
			BackgroundTransparency = 1,
			Parent = object.status
		},
		{ Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)

	object.slots = {}

	for i = 1, 4 do
		local inset2 = Kit.inset({
			Size = UDim2.new(0.25, -6, 1, 0),
			LayoutOrder = i,
			Parent = parent4
		})

		local icon = Kit.icon("crown", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(8, 2),
			Size = UDim2.fromOffset(24, 24),
			Rotation = -20,
			ZIndex = 3,
			Visible = false,
			Parent = inset2
		})

		local label5 = Kit.label({
			AutoLocalize = false,
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -12, 1, 0),
			TextSize = g.NAME_TEXT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = inset2
		})

		object.slots[i] = { frame = inset2, crown = icon, name = label5 }
	end

	object.statusText = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, g.TEXT_Y),
		Size = UDim2.new(1, 0, 0, g.TEXT_H),
		FontFace = font.heavy,
		TextSize = g.TEXT_SIZE,
		Fit = 15,
		TextColor3 = color.selected,
		Parent = object.status
	})

	object.startButton = Kit.button({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, g.TEXT_Y - 2),
		Size = UDim2.fromOffset(g.START.X, g.START.Y),
		Kind = "primary",
		Icon = "play",
		IconSize = math.floor(g.START_TEXT * 1.15),
		Text = "Start!",
		TextSize = g.START_TEXT,
		Visible = false,
		OnClick = function()
			if object.myZone then
				object.request:FireServer("ZoneStart", object.myZone.index)
			end
		end,
		Parent = object.status
	})

	object.startButton.face.SelectionOrder = -1

	Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(g.LEAVE.X, g.LEAVE.Y),
		Kind = "danger",
		Text = "Leave",
		TextSize = g.LEAVE_TEXT,
		OnClick = function()
			object.request:FireServer("ZoneLeave")
		end,
		Parent = object.status
	})

	if object.pixel then
		object:createTune()
	end

	object.waitLine = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, g.H),
		Size = UDim2.new(1, -32, 0, g.WAIT_ROW - 4),
		FontFace = font.heavy,
		TextSize = g.WAIT_TEXT,
		Fit = 12,
		Text = "Finding players from other camps...",
		TextColor3 = Color3.fromRGB(127, 227, 240),
		Visible = false,
		Parent = object.status
	})

	object.statusExtra = 0
	object.tuneExtra = 0

	Gamepad.register(object.status, {
		priority = 2,
		back = function()
			object.request:FireServer("ZoneLeave")
		end
	})

	local function fitStatus()
		local absoluteSize = menuGui.AbsoluteSize

		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			object.statusBase = math.min(
				1.1,
				(absoluteSize.X - g.MARGIN * 2) / g.W,
				absoluteSize.Y * g.HEIGHT_SHARE / (g.H + object.statusExtra)
			)
			object.statusScale.Scale = object.statusBase

			if object.inParty then
				lobbyView.hud:setPartyMode(object:footprint())
			end
		end
	end
	object.fitStatus = fitStatus
	fitStatus()
	table.insert(lobbyView.connections, menuGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitStatus))

	object:selectMap(1, true)
	object:selectCount(4)
	return object
end

function PartyPanel:createTune()
	local g = self.g
	self.tuneMapRow = not (#self.maps > 1) and 0 or g.MAP_ROW

	if self.tuneMapRow > 0 then
		self:createTuneMap()
	end

	local v4 = Create("Frame", {
		Position = UDim2.fromOffset(16, g.TEXT_Y + self.tuneMapRow),
		Size = UDim2.new(1, -32, 0, g.TUNE_ROW - 8),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.status
	})

	self.tune = v4
	local image = PixelUi.image("ui_toggle", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(0, g.TOGGLE.Y + 6),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = v4
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 3),
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 3),
		Parent = image
	})

	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = image
	})

	self.tuneDifficulty = {}

	for k, difficulty in Difficulty.order do
		local v5 = Kit.button({
			LayoutOrder = k,
			Size = toggleSize(difficulty, g.TOGGLE, g.TOGGLE_TEXT), -- inferred equivalent call
			Kind = "secondary",
			Icon = difficulty ~= "Normal" and "skull" or nil,
			IconSize = math.floor(g.TOGGLE_TEXT * 1.1),
			Text = Difficulty.list[difficulty].name,
			TextSize = g.TOGGLE_TEXT,
			OnClick = function()
				if not self:canPick(difficulty) then
					Kit.popIn(self.statusScale)
				elseif self.myZone then
					self.request:FireServer("ZoneTune", {
						zone = self.myZone.index,
						difficulty = difficulty
					})
				end
			end,
			Parent = image
		})

		local imageLabel = v5.face:FindFirstChildOfClass("ImageLabel")

		if imageLabel then
			imageLabel.Visible = false
		end

		v5.toggle = PixelUi.image("ui_toggle_on", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			Visible = false,
			Parent = v5.face
		})

		self.tuneDifficulty[difficulty] = v5
	end

	Kit.label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(4 * g.COUNT_STEP + 4), 0.5, 0),
		Size = UDim2.fromOffset(math.floor(g.COUNT_STEP * 1.25), g.TOGGLE.Y),
		FontFace = font.heavy,
		Text = "Size",
		TextSize = g.TOGGLE_TEXT,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = v4
	})

	self.tuneCounts = {}

	for i = 1, 4 do
		self.tuneCounts[i] = Kit.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(4 - i) * g.COUNT_STEP, 0.5, 0),
			Size = UDim2.fromOffset(g.COUNT.X, g.COUNT.Y),
			Kind = "secondary",
			Text = tostring(i),
			TextSize = g.COUNT_TEXT,
			OnClick = function()
				local myZone = self.myZone

				if myZone and i >= #myZone.memberIds then
					self.request:FireServer("ZoneTune", { zone = myZone.index, maxPlayers = i })
				end
			end,
			Parent = v4
		})
	end

	self.tuneFill = Kit.button({
		Position = UDim2.fromOffset(16, g.TEXT_Y + self.tuneMapRow + g.TUNE_ROW - 4),
		Size = UDim2.new(1, -32, 0, g.FILL_ROW - 8),
		Kind = "secondary",
		Text = "Wait for a full squad",
		TextSize = g.FILL_TEXT,
		Visible = false,
		OnClick = function()
			local myZone = self.myZone

			if myZone then
				self.request:FireServer("ZoneTune", {
					zone = myZone.index,
					fill = myZone.fill ~= true
				})
			end
		end,
		Parent = self.status
	})

	self.tuneCamp = Kit.button({
		Position = UDim2.fromOffset(16, g.TEXT_Y - 2),
		Size = UDim2.fromOffset(g.W - 32 - g.START.X - 10, g.START.Y),
		Kind = "accent",
		Icon = "party",
		IconSize = g.TOGGLE_TEXT + 6,
		Text = "Matchmaking: ON",
		TextSize = g.TOGGLE_TEXT + 2,
		Visible = false,
		OnClick = function()
			local myZone = self.myZone

			if myZone then
				self.request:FireServer("ZoneTune", {
					zone = myZone.index,
					campOnly = myZone.campOnly ~= true
				})
			end
		end,
		Parent = self.status
	})
end

function PartyPanel:selectMap(p: number, flag: boolean?)
	local mapIndex = (p - 1) % #self.maps + 1
	self.mapIndex = mapIndex
	local map = self.maps[mapIndex]

	if not (self.posters[mapIndex] or flag) then
		local posters = self.posters
		local v4

		if self.pixel and PixelUi.sprite(`card_{map.art or map.id}`) then
			v4 = class.new(self.posterHolder, map)
		else
			v4 = MapPoster.new(self.posterHolder, map, vector2_6)
		end

		posters[mapIndex] = v4
	end

	for k, poster in self.posters do
		poster:setVisible(k == mapIndex)
		poster:setNight(self.difficulty ~= "Normal")
	end

	self.mapName.Text = map.name
	self.mapInfo.Text = map.description
	local visible

	if self.todayMap == nil or map.id ~= self.todayMap then
		visible = false
	else
		visible = self.showCard
	end

	self.todayTag.Visible = visible
	self.todayLine.Visible = visible

	if self.mapDots then
		setDots(self.mapDots, mapIndex) -- inferred equivalent call
	end

	local root = self.previousMap.root
	root.Visible = #self.maps > 1 and not self.mapArrowsHidden
	local root2 = self.nextMap.root
	root2.Visible = #self.maps > 1 and not self.mapArrowsHidden
end

function PartyPanel:canPick(p: string)
	local profile = self.lobbyView.profile
	return Admins.canCheat(Players.LocalPlayer) or Difficulty.unlocked(p, profile and profile.bestWave or 0)
end

function PartyPanel:selectDifficulty(difficulty: string)
	if not self:canPick(difficulty) then
		Kit.popIn(self.setup.scale)
		return
	end

	self.difficulty = difficulty
	self:refreshDifficulty()
end

local function setDifficultyKind(p, p2: string) -- 2 equivalent calls inferred from this helper
	p.setKind(p2)
	local toggle = p.toggle

	if toggle then
		local v4 = v3[p2]
		toggle.Visible = v4 ~= nil

		if v4 then
			PixelUi.paint(toggle, v4)
		end
	end
end

function PartyPanel:createTuneMap()
	local g = self.g
	local v4 = g.MAP_ROW - 8
	local v5 = Create("Frame", {
		Position = UDim2.fromOffset(16, g.TEXT_Y),
		Size = UDim2.new(1, -32, 0, v4),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.status
	})

	self.tuneMap = v5
	local function step(p: number)
		local myZone = self.myZone

		if not myZone then
			return
		end

		local v6 = 1

		for k, map in self.maps do
			if map.id == myZone.map then
				v6 = k
			end
		end

		local map = self.maps[(v6 - 1 + p) % #self.maps + 1]
		self.request:FireServer("ZoneTune", { zone = myZone.index, map = map.id })
	end

	local v6 = math.floor(g.MAP_TEXT * 2.7)
	Kit.label({
		Size = UDim2.new(0, v6, 1, 0),
		FontFace = font.heavy,
		Text = "Map",
		TextSize = g.TOGGLE_TEXT + 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = v5
	})

	local v7 = math.floor(v4 * 0.75)
	local vector2_10 = Vector2.new(math.floor(v4 * 0.95), v4)
	createMapArrow(v5, UDim2.new(0, v6 + vector2_10.X / 2, 0.5, 0), -1, function()
		step(-1)
	end, v7, vector2_10)
	createMapArrow(v5, UDim2.new(1, -vector2_10.X / 2, 0.5, 0), 1, function()
		step(1)
	end, v7, vector2_10)

	self.tuneMapName = Kit.label({
		Position = UDim2.fromOffset(v6 + vector2_10.X, 0),
		Size = UDim2.new(1, -(v6 + vector2_10.X * 2), 1, 0),
		FontFace = font.heavy,
		TextSize = g.MAP_NAME_TEXT,
		Fit = g.MAP_TEXT,
		Outline = true,
		Text = "",
		Parent = v5
	})
end

function PartyPanel:refreshTune(data)
	if self.tuneMapName then
		self.tuneMapName.Text = data.mapName or ""

		local tuneMapName = self.tuneMapName
		local textColor

		if (data.difficulty or "Normal") == "Normal" then
			textColor = color.text
		else
			textColor = color6
		end

		tuneMapName.TextColor3 = textColor
	end

	for k, v4 in self.tuneDifficulty do
		local canPick = self:canPick(k)

		setDifficultyKind( -- inferred equivalent call
			v4,
			canPick and (k == (data.difficulty or "Normal") and (k == "Normal" and "accent" or "danger") or "secondary") or "disabled"
		)

		if k ~= "Normal" then
			v4.setIcon(canPick and "skull" or "lock")
		end
	end

	for k, tuneCount in self.tuneCounts do
		tuneCount.setKind(k < #data.memberIds and "disabled" or k == data.maxPlayers and "accent" or "secondary")
	end

	local v4 = self.g.TEXT_Y - 2 + self.tuneExtra
	local tuneFill = self.tuneFill

	if tuneFill and tuneFill.root.Visible then
		local fill = data.fill == true
		tuneFill.setKind(fill and "primary" or "secondary")
		tuneFill.setIcon(fill and "check" or nil)
	end

	local tuneCamp = self.tuneCamp
	local visible

	if tuneCamp == nil or data.cross ~= true then
		visible = false
	else
		visible = (data.maxPlayers or 1) > 1
	end

	if tuneCamp then
		tuneCamp.root.Visible = visible
		tuneCamp.root.Position = UDim2.fromOffset(16, v4)

		if visible then
			local campOnly = data.campOnly == true
			tuneCamp.setKind(campOnly and "secondary" or "accent")
			tuneCamp.setText(campOnly and "Matchmaking: OFF" or "Matchmaking: ON")
		end
	end

	local root = self.startButton.root
	local anchorPoint

	if visible then
		anchorPoint = Vector2.new(1, 0)
	else
		anchorPoint = Vector2.new(0.5, 0)
	end

	root.AnchorPoint = anchorPoint
	local root2 = self.startButton.root
	local position

	if visible then
		position = UDim2.new(1, -16, 0, v4)
	else
		position = UDim2.new(0.5, 0, 0, v4)
	end

	root2.Position = position
end

function PartyPanel:refreshDifficulty()
	if not self:canPick(self.difficulty) then
		self.difficulty = "Normal"
	end

	for k, difficultyButton in self.difficultyButtons do
		local canPick = self:canPick(k)
		local v4 = k == self.difficulty

		setDifficultyKind( -- inferred equivalent call
			difficultyButton,
			canPick and (v4 and (k == "Normal" and "accent" or "danger") or "secondary") or "disabled"
		)

		if k ~= "Normal" then
			difficultyButton.setIcon(canPick and "skull" or "lock")
		end
	end

	local hard = Difficulty.list.Hard
	local profile = self.lobbyView.profile
	local bestWave = profile and profile.bestWave or 0

	if self.difficulty == "Hard" then
		self.difficultyNote.Text = `Night siege · {hard.money}x money · Blood Moon boss waves · Best: wave {profile and profile.bestWaveHard or 0}`
		self.difficultyNote.TextColor3 = color6
	else
		if self:canPick("Hard") then
			self.difficultyNote.Text = `Your best: wave {bestWave}`
		else
			self.difficultyNote.Text = `Your best: wave {bestWave} · Hard unlocks at wave {hard.unlockWave}`
		end

		self.difficultyNote.TextColor3 = color.textDim
	end

	for _, poster in self.posters do
		poster:setNight(self.difficulty ~= "Normal")
	end

	if self.hardTag then
		self.hardTag.Visible = self.difficulty ~= "Normal"
	end
end

function PartyPanel:selectCount(maxPlayers: number)
	self.maxPlayers = maxPlayers

	for k, countButton in self.countButtons do
		countButton.setKind(k == maxPlayers and "accent" or "secondary")
	end

	if self.campButton then
		self.campButton.root.Visible = self.crossOn and maxPlayers > 1
		self.campNote.Visible = self.campButton.root.Visible
	end

	if self.fillButton then
		self.fillButton.root.Visible = maxPlayers > 1
		local v4 = not (self.campNote == nil) and self.campNote.Visible
		self.fillButton.root.Position = UDim2.fromOffset(528, self.countY + 50 + (v4 and 32 or 8))
	end
end

function PartyPanel:setFill(fillOn: boolean)
	self.fillOn = fillOn

	if self.fillButton then
		self.fillButton.setKind(fillOn and "primary" or "secondary")
		self.fillButton.setIcon(fillOn and "check" or nil)
	end
end

function PartyPanel:setCampOnly(campOnly: boolean)
	self.campOnly = campOnly

	if self.campButton then
		self.campButton.setKind(campOnly and "secondary" or "accent")
		self.campButton.setText(campOnly and "Matchmaking: OFF" or "Matchmaking: ON")
		self.campNote.Text = campOnly and "Only players in this camp can join"
			or "Players from other camps can join too"
	end
end

function PartyPanel:openSetup(setupZone: number, todayMap: string?, flag: boolean?)
	self.setupZone = setupZone
	self.crossOn = flag == true
	self:setCampOnly(false)
	self:setFill(self.fillOn)
	self:selectCount(self.maxPlayers)
	self.todayMap = todayMap
	self.mapIndex = 1
	self.setup.title.Text = "New Squad"
	self:selectMap(self.mapIndex, not self.showCard)
	self:refreshDifficulty()
	self.fitSetup()
	self.lobbyView.hud:setRowCovered(true)
	self.setup.open()
end

function PartyPanel:closeSetup()
	self.setupZone = nil
	self.setup.close()
	self.lobbyView.hud:setRowCovered(false)
end

function PartyPanel.isSetupOpen(p)
	return p.setup.isOpen()
end

function PartyPanel:footprint()
	return Vector2.new(self.g.W * self.statusBase, (self.g.H + self.statusExtra) * self.statusBase + 16)
end

function PartyPanel:setZones(items)
	local myZone = nil

	for _, item in items do
		if table.find(item.memberIds, self.myId) then
			myZone = item
		end
	end

	self.myZone = myZone

	local g = self.g
	local v4

	if myZone == nil then
		v4 = false
	else
		v4 = myZone.hostId == self.myId
	end

	local v5 = not (self.tuneFill and v4 and (myZone.maxPlayers or 1) > 1) and 0 or g.FILL_ROW
	local tuneExtra = not (self.tune and v4) and 0 or g.TUNE_ROW + self.tuneMapRow + v5
	local v6 = not (v4 and (myZone.waitMore or myZone.fill)) and 0 or g.WAIT_ROW
	local statusExtra = tuneExtra + v6

	if statusExtra ~= self.statusExtra or tuneExtra ~= self.tuneExtra then
		self.statusExtra = statusExtra
		self.tuneExtra = tuneExtra

		if self.tune then
			self.tune.Visible = tuneExtra > 0
		end

		if self.tuneMap then
			self.tuneMap.Visible = tuneExtra > 0
		end

		self.status.Size = UDim2.fromOffset(g.W, g.H + statusExtra)
		self.statusText.Position = UDim2.new(0.5, 0, 0, g.TEXT_Y + tuneExtra)
		self.startButton.root.AnchorPoint = Vector2.new(0.5, 0)
		self.startButton.root.Position = UDim2.new(0.5, 0, 0, g.TEXT_Y - 2 + tuneExtra)
		self.waitLine.Position = UDim2.new(0.5, 0, 0, g.TEXT_Y - 2 + tuneExtra + g.START.Y + 4)
		self.waitLine.Visible = v6 > 0

		if self.tuneCamp and tuneExtra == 0 then
			self.tuneCamp.root.Visible = false
		end

		if self.tuneFill then
			self.tuneFill.root.Visible = v5 > 0
		end

		self.fitStatus()

		if self.inParty then
			self.lobbyView.hud:setPartyMode(self:footprint())
		end
	end

	if self.tuneExtra > 0 then
		self:refreshTune(myZone)
	end

	if self.setupZone and (not myZone or myZone.index ~= self.setupZone or myZone.state ~= "Selecting") then
		self:closeSetup()
	end

	local v7

	if myZone == nil then
		v7 = false
	else
		v7 = myZone.state == "Open" or myZone.state == "Starting"
	end

	if v7 and not self.status.Visible then
		Kit.popIn(self.statusScale)
	end

	self.status.Visible = v7

	if v7 ~= self.inParty then
		self.inParty = v7
		local hud = self.lobbyView.hud
		local v8

		if v7 then
			v8 = self:footprint()
		end

		hud:setPartyMode(v8)
	end

	if not v7 then
		self.remoteSeen = 0
		return
	end

	local v8 = myZone.hostId == self.myId
	local v9 = (not myZone.difficulty or myZone.difficulty == "Normal") and ""
		or ` · <font color="#{color6:ToHex()}">{string.upper(Difficulty.get(myZone.difficulty).name)}</font>`

	local v10 = typeof(myZone.remote) ~= "table" and {} or myZone.remote

	if #v10 > (self.remoteSeen or 0) then
		local v11 = v10[#v10]
		self.joinNotice = (#v10 - (self.remoteSeen or 0) ~= 1 or typeof(v11.name) ~= "string")
			and "Players from other camps joined!"
			or `{v11.name} joined from another camp!`

		self.joinNoticeUntil = self.time + 2.5
	end

	self.remoteSeen = #v10
	self.titleText = `Squad · {myZone.mapName or ""}{v9}  ({#myZone.memberIds + #v10}/{myZone.maxPlayers})`
	local statusTitle = self.statusTitle
	local text

	if self.joinNotice and self.time < (self.joinNoticeUntil or 0) then
		text = `<font color="#7FE3F0">{self.joinNotice}</font>`
	else
		text = self.titleText
	end

	statusTitle.Text = text

	local today = myZone.today == true

	if self.todayChip.Visible ~= today then
		self.todayChip.Visible = today
		self.statusTitle.Size = UDim2.new(
			1,
			-(g.TITLE_X + 16) - g.LEAVE.X - 8 - (not today and 0 or self.todayChipWidth + 6),
			0,
			g.TITLE_H
		)
	end

	for k, slot in self.slots do
		local v11 = myZone.memberIds[k]
		local v12

		if not v11 then
			v12 = v10[k - #myZone.memberIds]
		end

		local visible = k <= myZone.maxPlayers
		slot.frame.Visible = visible
		local name = slot.name
		local text2

		if v11 then
			text2 = myZone.memberNames[k] or ""
		else
			text2 = not v12 and "Open slot" or tostring(v12.name or "Survivor")
		end

		name.Text = text2

		local name2 = slot.name
		local textColor

		if v11 == self.myId then
			textColor = color.selected
		elseif v11 then
			textColor = color.text
		elseif v12 then
			textColor = Color3.fromRGB(127, 227, 240)
		else
			textColor = color.textDim
		end

		name2.TextColor3 = textColor

		if not v11 then
			v11 = if v12 then v12.id else nil
		end

		if self.pixel then
			slot.frame.ImageTransparency = v11 and 0.1 or 0.55
		else
			slot.frame.BackgroundTransparency = v11 and 0.1 or 0.55
		end

		local crown = slot.crown
		crown.Visible = v11 ~= nil and v11 == myZone.hostId and v12 == nil
	end

	local v11 = math.max(0, myZone.countdown or 0)

	if v8 then
		self.statusText.Visible = false
		self.startButton.root.Visible = true

		self.startButton.setText(myZone.matching and "Finding players..." or `Start! ({v11})`)

		if myZone.fill and not myZone.matching then
			local waitLine = self.waitLine
			local text2

			if #myZone.memberIds + #v10 >= myZone.maxPlayers then
				text2 = `Squad full! Starting in {v11}s`
			else
				text2 = `Waiting for a full squad · {v11}s`
			end

			waitLine.Text = text2
		elseif myZone.waitMore then
			self.waitLine.Text = "Finding players from other camps..."
		end
	else
		local statusText = self.statusText
		local text2

		if myZone.matching then
			text2 = "Finding players from other camps..."
		elseif myZone.waitMore then
			text2 = `Finding players from other camps... Starting in {v11}s`
		elseif myZone.fill and #myZone.memberIds + #v10 < myZone.maxPlayers then
			text2 = `Waiting for a full squad · {v11}s`
		elseif #myZone.memberIds + #v10 >= myZone.maxPlayers then
			text2 = `Squad full! Starting in {v11}s`
		else
			text2 = `Starting in {v11}s · more can still join`
		end

		statusText.Text = text2

		self.statusText.Visible = true
		self.startButton.root.Visible = false
	end
end

function PartyPanel:update(p: number)
	self.time += p

	if self.joinNotice and self.time >= (self.joinNoticeUntil or 0) then
		self.joinNotice = nil

		if self.titleText then
			self.statusTitle.Text = self.titleText
		end
	end

	local v4 = self.setup.isOpen() and self.posters[self.mapIndex]

	if v4 then
		v4:animate(self.time)
	end
end

return PartyPanel