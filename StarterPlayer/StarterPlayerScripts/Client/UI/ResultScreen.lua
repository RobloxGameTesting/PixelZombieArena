local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")

local Cards = require(ReplicatedStorage.Shared.Defs.Cards)
local Emotes = require(ReplicatedStorage.Shared.Defs.Emotes)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Net = require(ReplicatedStorage.Shared.Net)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local TodayMap = require(ReplicatedStorage.Shared.Defs.TodayMap)
local Ultimates = require(ReplicatedStorage.Shared.Defs.Ultimates)
local Friends = require(script.Parent.Parent.Friends)
local Purchases = require(script.Parent.Parent.Purchases)
local PendingMenu = require(script.Parent.PendingMenu)
local Difficulty = require(ReplicatedStorage.Shared.Defs.Difficulty)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local shortNumber = require(ReplicatedStorage.Shared.Util.shortNumber)

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local EmoteMoves = require(script.Parent.Parent.Lobby.EmoteMoves)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Sounds = require(script.Parent.Parent.Sounds)
local formatTime = require(script.Parent.Parent.Util.formatTime)
local Create = require(script.Parent.Create)
local GuideCard = require(script.Parent.GuideCard)
local HolidayDeco = require(script.Parent.HolidayDeco)
local Holiday = require(ReplicatedStorage.Shared.Defs.Holiday)
local Kit = require(script.Parent.Kit)
local LowEnd = require(script.Parent.Parent.LowEnd)
local MerchantClock = require(script.Parent.Parent.MerchantClock)
local FriendIcon = require(script.Parent.FriendIcon)
local PetArt = require(script.Parent.PetArt)
local PixelUi = require(script.Parent.PixelUi)
local PlayGifts = require(script.Parent.PlayGifts)
local ResultThumb = require(script.Parent.ResultThumb)
local Thumbs = require(ReplicatedStorage.Shared.Defs.Thumbs)
local Haptics = require(script.Parent.Parent.Haptics)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(255, 208, 84)
local color4 = Color3.fromRGB(108, 195, 255)
local v = {
	color3,
	Color3.fromRGB(215, 221, 230),
	Color3.fromRGB(217, 149, 90),
	Color3.fromRGB(142, 154, 176)
}
local color5 = Color3.fromRGB(62, 90, 134)
local color6 = Color3.fromRGB(58, 42, 0)

local v2 = {
	Common = { edge = Color3.fromRGB(201, 208, 222), fill = Color3.fromRGB(59, 64, 76) },
	Rare = { edge = Color3.fromRGB(80, 160, 255), fill = Color3.fromRGB(29, 61, 120) },
	Epic = { edge = Color3.fromRGB(190, 92, 255), fill = Color3.fromRGB(74, 36, 121) },
	Legendary = { edge = Color3.fromRGB(255, 194, 46), fill = Color3.fromRGB(110, 74, 10) },
	Combo = { edge = Color3.new(1, 1, 1), fill = Color3.fromRGB(42, 40, 56), rainbow = true }
}

local v3 = {
	Legendary = 5,
	Combo = 4,
	Epic = 3,
	Rare = 2,
	Common = 1
}
local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 92, 92)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 166, 60)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 222, 80)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(96, 214, 110)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(86, 176, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 120, 255))
})

local color7 = Color3.fromRGB(38, 44, 60)
local color8 = Color3.fromRGB(27, 32, 44)
local color9 = Color3.fromRGB(214, 180, 112)

local v4 = {
	Color3.fromRGB(232, 196, 110),
	Color3.fromRGB(214, 128, 150),
	Color3.fromRGB(110, 180, 190),
	Color3.fromRGB(150, 190, 120),
	Color3.fromRGB(236, 226, 200)
}

local v5 = {
	big = { bursts = 4, sparks = 16, confetti = 34, spread = 2.4 },
	squad = { bursts = 3, sparks = 14, confetti = 24, spread = 2.2 },
	small = { bursts = 2, sparks = 14, confetti = 18, spread = 2 }
}

local ART_SCALE = PixelUi.ART_SCALE

local set = { [Enum.UserInputType.MouseButton1] = true, [Enum.UserInputType.Touch] = true }

local set2 = {
	[Enum.KeyCode.ButtonA] = true,
	[Enum.KeyCode.Return] = true,
	[Enum.KeyCode.KeypadEnter] = true,
	[Enum.KeyCode.Space] = true
}

local v6 = {
	MVP = "MVP",
	MostKills = "Most Kills",
	BestHealer = "Best Healer",
	MostRevives = "Most Revives",
	BestCombo = "Best Combo",
	MostSkills = "Most Skills Used",
	Builder = "Builder",
	BossHunter = "Boss Hunter",
	LastStanding = "Last Standing",
	TeamPlayer = "Team Player"
}

local v7 = { BestHealer = true, MostRevives = true }
local v8 = {
	{ 1 },
	{ 2, 1 },
	{ 2, 1, 3 },
	{ 2, 1, 3, 4 }
}

local set3 = {
	[Enum.KeyCode.Return] = true,
	[Enum.KeyCode.KeypadEnter] = true,
	[Enum.KeyCode.Space] = true
}

local v9 = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.KeypadOne] = 1,
	[Enum.KeyCode.KeypadTwo] = 2,
	[Enum.KeyCode.KeypadThree] = 3,
	[Enum.KeyCode.KeypadFour] = 4,
	[Enum.KeyCode.KeypadFive] = 5,
	[Enum.KeyCode.KeypadSix] = 6,
	[Enum.KeyCode.KeypadSeven] = 7,
	[Enum.KeyCode.KeypadEight] = 8
}

local ResultScreen = {}
ResultScreen.__index = ResultScreen

local function textButton(instance, fn)
	local v10 = Create("TextButton", {
		AnchorPoint = instance.AnchorPoint,
		Position = instance.Position,
		Size = instance.Size,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = instance.Parent
	})

	local label = Kit.label({
		Size = UDim2.new(1, 0, 1, -6),
		FontFace = font.heavy,
		Text = instance.Text,
		TextSize = instance.TextSize or 22,
		Fit = instance.Fit,
		TextColor3 = color.textDim,
		Outline = 1.5,
		Parent = v10
	})

	local line = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(0.8, 0, 0, 3),
		BackgroundColor3 = color.textDim,
		BorderSizePixel = 0,
		Parent = v10
	})

	local function paint(flag: boolean)
		local v11 = if flag then color2 else color.textDim
		label.TextColor3 = v11
		line.BackgroundColor3 = v11
	end
	v10.MouseEnter:Connect(function()
		local v11 = color2
		label.TextColor3 = v11
		line.BackgroundColor3 = v11
	end)
	v10.MouseLeave:Connect(function()
		local textDim = color.textDim
		label.TextColor3 = textDim
		line.BackgroundColor3 = textDim
	end)
	v10.SelectionGained:Connect(function()
		local v11 = color2
		label.TextColor3 = v11
		line.BackgroundColor3 = v11
	end)
	v10.SelectionLost:Connect(function()
		local textDim = color.textDim
		label.TextColor3 = textDim
		line.BackgroundColor3 = textDim
	end)
	v10.Activated:Connect(function()
		Sounds.play("UIClick")
		fn()
	end)
	return { root = v10, label = label, line = line }
end

function ResultScreen.new(matchView, handlers)
	local object = setmetatable({}, ResultScreen)
	object.handlers = handlers
	object.matchView = matchView
	object.shownAt = 0
	object.pressAt = -1e999
	object.time = 0
	object.timeLeft = 0
	object.wipe = false
	object.standLeft = 0
	object.standTotal = 1
	object.standHeld = false
	object.voted = false
	object.votes = 0
	object.needed = 1
	object.spots = {}
	object.thumbs = nil
	object.thumbWait = {}
	object.thumbGone = {}
	object.thumbPlus = 0
	object.thumbNoteUntil = 0
	object.showingDetails = false
	object.emoteAt = -1e999
	object.lobbyOnly = matchView.lobbyOnly == true
	local menuGui = matchView.view.menuGui
	object.gui = menuGui

	object.root = Kit.overlay({
		Name = "Result",
		BackgroundTransparency = 0.3,
		Visible = false,
		Parent = menuGui
	})
	object:buildResult(matchView)
	object:buildLastStand(matchView)

	table.insert(matchView.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if set[input.UserInputType] or set2[input.KeyCode] then
			object.pressAt = os.clock()
		end

		if not object.root.Visible or gameProcessed then
			return
		end

		if set3[input.KeyCode] and not (object.wipe or object.lobbyOnly) then
			object:activate(function()
				object:pressReady()
			end)
			return
		end

		local v10 = v9[input.KeyCode]

		if v10 then
			object:emote(v10)
		elseif input.KeyCode == Enum.KeyCode.B then
			object:toggleEmoteRow()
		end
	end))

	local disconnect = PlayGifts.onChanged(function()
		if object.root.Visible and not object.wipe then
			object:refreshLobbyHints()

			if object.showingDetails then
				object:refreshDetails()
			end
		end
	end)
	table.insert(matchView.connections, { Disconnect = disconnect })
	table.insert(matchView.connections, Players.PlayerRemoving:Connect(function()
		task.defer(function()
			object:refreshThumbs()
		end)
	end))

	matchView:refreshReviveOffer()
	return object
end

function ResultScreen:buildResult(p)
	local panel = Kit.panel({
		Name = "Results",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(960, 558),
		BackgroundTransparency = 0.02,
		Edge = 3,
		Visible = false,
		Parent = self.root
	})

	self.panel = panel
	self.panelScale = Create("UIScale", { Parent = panel })
	self.panelFit = Kit.fit(self.panelScale, self.gui, function()
		return Vector2.new(960, panel.Size.Y.Offset)
	end, 24, 1.25, p.connections)
	Gamepad.register(panel, { priority = 15 })

	self.headLabel = Kit.label({
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.new(1, 0, 0, 30),
		FontFace = font.heavy,
		Text = "WIPED OUT",
		TextSize = 28,
		TextColor3 = color.deny,
		Outline = 2,
		Parent = panel
	})

	self.waveLabel = Kit.label({
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 54),
		FontFace = font.display,
		TextSize = 50,
		TextColor3 = color.wave,
		Outline = 2.5,
		Fit = 30,
		Parent = panel
	})

	local v10 = Create("Frame", {
		Name = "YourBuild",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 14),
		Size = UDim2.fromOffset(240, 80),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = panel
	})

	Kit.label({
		Size = UDim2.new(1, 0, 0, 24),
		FontFace = font.heavy,
		Text = "YOUR BUILD",
		TextSize = 20,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = 2,
		Parent = v10
	})

	self.buildTiles = Create(
		"Frame",
		{
			Position = UDim2.fromOffset(0, 28),
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 1,
			Parent = v10
		},
		{ Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)

	self.buildStrip = v10
	self:buildRaidStrip(panel)

	local inset = Kit.inset({
		Name = "StageBox",
		Position = UDim2.fromOffset(30, 100),
		Size = UDim2.fromOffset(900, 356),
		BackgroundTransparency = 0.05,
		Parent = panel
	})

	self.stageBox = inset
	self.skyline = self:buildSkyline(inset)

	self.fxLayer = Create("Frame", {
		Name = "Celebration",
		Position = UDim2.fromOffset(PixelUi.ART_SCALE, PixelUi.ART_SCALE),
		Size = UDim2.new(1, -PixelUi.ART_SCALE * 2, 1, -PixelUi.ART_SCALE * 2),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = inset
	})

	self.fxParticles = {}
	self.fxPool = {}
	self.fxQueue = {}
	self.stage = Create("Frame", {
		Name = "Stage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = inset
	})

	local ART_SCALE2 = PixelUi.ART_SCALE
	local v11 = Create("Frame", {
		Name = "Floor",
		Position = UDim2.fromOffset(ART_SCALE2, 222),
		Size = UDim2.new(1, -ART_SCALE2 * 2, 0, 134 - ART_SCALE2),
		BackgroundColor3 = Color3.fromRGB(44, 50, 66),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Parent = self.stage
	})

	self.floor = v11
	Create("Frame", {
		Size = UDim2.new(1, 0, 0, ART_SCALE2),
		BackgroundColor3 = Color3.fromRGB(88, 98, 124),
		BorderSizePixel = 0,
		Parent = v11
	})

	self.rankedNote = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 12),
		Size = UDim2.fromOffset(240, 30),
		TextXAlignment = Enum.TextXAlignment.Right,
		FontFace = font.bold,
		Text = "Ranked by damage",
		TextSize = 24,
		TextColor3 = color.textDim,
		Visible = false,
		ZIndex = 2,
		Parent = self.stage
	})

	self.details = Create("Frame", {
		Name = "Details",
		Position = UDim2.fromOffset(30, 18),
		Size = UDim2.new(1, -60, 1, -30),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = inset
	})

	local button = Kit.button({
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(56, 56),
		Kind = "secondary",
		Icon = "emoteHaha",
		IconSize = 38,
		Text = "",
		ZIndex = 3,
		OnClick = function()
			self:toggleEmoteRow()
		end,
		Parent = inset
	})

	if button.icon and not PixelUi.on() then
		button.icon.ImageColor3 = Color3.fromRGB(255, 214, 70)
	end

	if not Kit.isTouch() then
		Kit.keyBadge("B", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(24, 24),
			ZIndex = 4,
			Parent = button.root
		}, nil)
	end

	self.emoteButton = button
	local touch = Kit.isTouch()

	local v12 = Create("Frame", {
		Name = "Weekend",
		Position = UDim2.fromOffset(24, 14),
		Size = UDim2.fromOffset(touch and 300 or 250, touch and 48 or 40),
		BackgroundColor3 = Color3.fromRGB(226, 60, 160),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
		Parent = panel
	}, { Create("UIStroke", {
			Color = Color3.fromRGB(255, 208, 84),
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	self.weekendChip = v12
	self.weekendChipText = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "",
		TextSize = touch and 24 or 20,
		TextColor3 = Color3.fromRGB(255, 236, 140),
		Outline = 2,
		Fit = 12,
		ZIndex = 4,
		Parent = v12
	})

	self.emoteRow = self:createEmoteRow(panel, Vector2.new(106, 109))

	local parent = Create("Frame", {
		Name = "BottomRow",
		Position = UDim2.new(0, 0, 1, -88),
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		Parent = panel
	})

	local icon = Kit.icon("money", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(40, 32),
		Size = UDim2.fromOffset(52, 46),
		Parent = parent
	})

	Kit.snapIcon(icon)
	self.moneyIcon = icon
	self.moneyLabel = Kit.label({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(100, 26),
		Size = UDim2.fromOffset(170, 40),
		FontFace = font.display,
		TextSize = 34,
		TextColor3 = color.money,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Fit = 22,
		Parent = parent
	})

	self.moneyCaption = Kit.label({
		Position = UDim2.fromOffset(100, 46),
		Size = UDim2.fromOffset(184, 20),
		Fit = 11,
		FontFace = font.bold,
		TextSize = 15,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Parent = parent
	})

	self.doubleOffer = textButton({
		Position = UDim2.fromOffset(96, (Kit.isTouch() and 6 or 10) + 32),
		Size = UDim2.fromOffset(190, Kit.isTouch() and 36 or 26),
		Text = "",
		TextSize = Kit.isTouch() and 21 or 15,
		Fit = Kit.isTouch() and 15 or 12,
		Parent = parent
	}, function()
		self:confirmShop(function()
			Purchases.log("Open", "ResultPass")
			PendingMenu.set("Store", "Passes")
			self:activate(self.handlers.onLobby)
		end)
	end)
	self.doubleOffer.root.Visible = false

	local touch2 = Kit.isTouch()
	local v13 = Create("Frame", {
		Name = "GingerLine",
		Position = UDim2.fromOffset(100, 46),
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local create = Create("ImageLabel", {
		Size = UDim2.fromOffset(touch2 and 26 or 18, touch2 and 26 or 18),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = v13
	})

	HolidayDeco.tokenIcon(create)
	local label = Kit.label({
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = touch2 and 21 or 15,
		TextColor3 = HolidayDeco.TOKEN_COLOR,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		LayoutOrder = 2,
		Parent = v13
	})

	self.gingerLine = v13
	self.gingerText = label

	self.doubleCaption = Kit.label({
		Position = UDim2.fromOffset(100, 46),
		Size = UDim2.fromOffset(170, 20),
		FontFace = font.bold,
		TextSize = Kit.isTouch() and 21 or 15,
		Fit = Kit.isTouch() and 15 or 12,
		TextColor3 = color.money,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Visible = false,
		Parent = parent
	})

	self.todayCaption = Kit.label({
		Position = UDim2.fromOffset(100, 46),
		Size = UDim2.fromOffset(170, 20),
		FontFace = font.bold,
		TextSize = Kit.isTouch() and 21 or 15,
		Fit = Kit.isTouch() and 15 or 12,
		TextColor3 = color.guide,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "Today's map +20%",
		Visible = false,
		Parent = parent
	})

	self.detailsButton = textButton({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(290, 32),
		Size = UDim2.fromOffset(140, 48),
		Text = "Details ›",
		TextSize = 26,
		Parent = parent
	}, function()
		self:setDetails(not self.showingDetails)
	end)

	local touch3 = Kit.isTouch()
	self.goalLine = Kit.label({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -40, 0, -16),
		Size = UDim2.fromOffset(touch3 and 484 or 300, touch3 and 34 or 30),
		FontFace = font.heavy,
		Text = "",
		TextSize = touch3 and 27 or 20,
		TextColor3 = color.guide,
		Outline = 2,
		Fit = touch3 and 20 or 15,
		Visible = false,
		Parent = parent
	})

	self.readyButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -40, 0, 0),
		Size = UDim2.fromOffset(250, 64),
		Kind = "primary",
		Text = "Play Again",
		TextSize = 27,
		OnClick = function()
			self:activate(function()
				self:pressReady()
			end)
		end,
		Parent = parent
	})

	self.readyButton.face.SelectionOrder = -1
	self.againText = "Play Again"
	self.lobbyButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -304, 0, 0),
		Size = UDim2.fromOffset(180, 64),
		Kind = "secondary",
		Text = "Lobby",
		TextSize = 27,
		OnClick = function()
			self:activate(self.handlers.onLobby)
		end,
		Parent = parent
	})

	if self.lobbyOnly then
		self.readyButton.root.Visible = false
		self.lobbyButton.root.Position = UDim2.new(1, -40, 0, 0)
		self.lobbyButton.root.Size = UDim2.fromOffset(250, 64)
		self.lobbyButton.face.SelectionOrder = -1
	end
end

function ResultScreen:createEmoteRow(parent, vector2: Vector2)
	local v10 = {}

	for k, item in Emotes.list do
		if not self.matchView:emoteLocked(item) then
			table.insert(v10, k)
		end
	end

	local emoteRow = Kit.inset({
		Name = "EmoteRow",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(vector2.X, vector2.Y),
		Size = UDim2.fromOffset(#v10 * 58 + 12, 58),
		Visible = false,
		ZIndex = 10,
		Parent = parent
	})

	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = emoteRow
	})

	for _, layoutOrder in v10 do
		local item = Emotes.list[layoutOrder]
		local button = Kit.button({
			Size = UDim2.fromOffset(52, 48),
			Kind = "secondary",
			Icon = not Kit.hasIcon(item.icon) and "thumbUp" or item.icon,
			IconSize = 36,
			Text = "",
			LayoutOrder = layoutOrder,
			ZIndex = 11,
			OnClick = function()
				self:emote(layoutOrder)
				self:toggleEmoteRow(false)
			end,
			Parent = emoteRow
		})

		if not button.icon or PixelUi.on() then
			continue
		end

		button.icon.ImageColor3 = item.color
	end

	return emoteRow
end

function ResultScreen:toggleEmoteRow(visible: boolean?)
	local emoteRow

	if not self.wipe then
		emoteRow = self.emoteRow
	end

	if not emoteRow then
		return
	end

	if visible == nil then
		visible = not emoteRow.Visible
	end

	emoteRow.Visible = visible
end

function ResultScreen:emote(p: number)
	local item = Emotes.list[p]

	if not item or not self.root.Visible or self.matchView:emoteLocked(item) then
		return
	end

	local now = os.clock()

	if now - self.emoteAt < Emotes.gap then
		return
	end

	self.emoteAt = now
	self:playEmote(self.mySlot, item.id)
	Net.get("Request"):FireServer("Emote", item.id)
end

function ResultScreen:playEmote(p: number?, p2: string)
	if not self.root.Visible or self.wipe then
		return
	end

	for _, spot in self.spots do
		if spot.slot == p then
			local emote = EmoteMoves.start(p2, spot.character.look and spot.character.look.face)

			if not emote then
				break
			end

			spot.emote = emote

			if spot.pet then
				spot.pet.hop()
			end

			local character = spot.character
			local v10

			if self.pixel then
				v10 = emote.pixelExpression
			else
				v10 = emote.expression
			end

			character:setExpression(v10)
			local v11 = Emotes.byId[p2]

			if not v11 then
				break
			end

			spot.bubble.Size = UDim2.fromOffset(#v11.name > 6 and 160 or 88, 40)
			spot.bubbleText.Text = v11.name
			spot.bubbleText.TextColor3 = (v11.textColor or v11.color):Lerp(Color3.new(0, 0, 0), 0.35)
			spot.bubble.Visible = true
			spot.bubbleUntil = self.time + 2.2
			spot.bubbleScale.Scale = 0.6
			Kit.tween(spot.bubbleScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
			break
		end
	end
end

function ResultScreen:setThumbs(p)
	if typeof(p) ~= "table" or typeof(p.mine) ~= "table" then
		return
	end

	local set4 = {}

	if typeof(p.ids) == "table" then
		for _, id in p.ids do
			set4[tonumber(id) or 0] = true
		end
	end

	self.thumbs = { mine = p.mine, ids = set4 }
	self:refreshThumbs()
end

function ResultScreen:thumbState(p: number?): nil | string
	local thumbs = self.thumbs

	if not thumbs or not p or p == Players.LocalPlayer.UserId then
		return nil
	end

	local mine = thumbs.mine
	local v10

	if self.thumbWait[p] == nil then
		if typeof(mine.gave) == "table" then
			v10 = mine.gave[tostring(p)] ~= nil
		else
			v10 = false
		end
	else
		v10 = true
	end

	if not thumbs.ids[p] then
		return nil
	end

	if v10 then
		return "gave"
	end

	if self.thumbGone[p] or not Players:GetPlayerByUserId(p) then
		return "left"
	end

	if mine.ready == false then
		return "new"
	end

	if mine.left == nil or not (mine.left <= 0) then
		return "can"
	end

	return "full"
end

function ResultScreen:refreshThumbs()
	local devThumbs = RunService:IsStudio() and workspace:GetAttribute("DevThumbs")
	local v10

	if typeof(devThumbs) == "string" then
		v10 = devThumbs:split(",")
	end

	local count = 0

	for _, spot in self.spots do
		if not spot.thumbAt then
			continue
		end

		count += 1
		local view = self.matchView.players:getView(spot.slot)
		local thumbUser = spot.thumbUser or view and view.userId
		spot.thumbUser = thumbUser
		local v11

		if v10 then
			v11 = v10[count] or "can"
		else
			v11 = self:thumbState(thumbUser)
		end

		if v11 and not spot.thumb then
			spot.thumb = ResultThumb.create(spot.holder, spot.thumbAt.X, spot.thumbAt.Y, function()
				self:activate(function()
					self:pressThumb(spot)
				end)
			end)

			if spot.friend and Kit.isTouch() then
				spot.friend.face.Position = UDim2.new(0.5, 0, 0.5, 16)
			end
		end

		if not spot.thumb then
			continue
		end

		spot.thumb.root.Visible = v11 ~= nil
		spot.thumb.set(v11 or "can")
	end
end

function ResultScreen:pressThumb(p)
	local state = p.thumb and p.thumb.state
	local thumbUser = p.thumbUser

	if state == "gave" then
		self:thumbNote("You already gave them a thumbs up today.", color.textDim)
	elseif state == "left" then
		self:thumbNote("They already left.", color.textDim)
	elseif state == "full" then
		self:thumbNote(Thumbs.text.cap, color.textDim)
	elseif state == "new" then
		self:thumbNote(Thumbs.text.new, color.textDim)
	elseif state == "can" then
		Sounds.play("RewardPop")
		Haptics.play("notify", 0.5)
		p.thumb.set("gave")
		p.thumb.pop()

		if thumbUser and self:thumbState(thumbUser) then
			local now = os.clock()
			self.thumbWait[thumbUser] = now
			Net.get("Request"):FireServer("ThumbsUp", thumbUser)
			task.delay(4, function()
				if self.thumbWait[thumbUser] == now then
					self.thumbWait[thumbUser] = nil
					self:refreshThumbs()
				end
			end)
		end
	end
end

function ResultScreen:onThumbsUp(data)
	if typeof(data) ~= "table" then
		return
	end

	local id = tonumber(data.id) or 0

	if self.thumbs and typeof(data.mine) == "table" then
		self.thumbs.mine = data.mine
	end

	if id == 0 then
		if typeof(data.notice) == "string" and data.notice ~= "" then
			self:thumbNote(data.notice, color3)
		end

		self:thumbReceived()
	else
		self.thumbWait[id] = nil

		if not data.ok then
			if data.why == "left" then
				self.thumbGone[id] = true
			end

			if typeof(data.message) == "string" and data.message ~= "" then
				Sounds.play("Denied")
				self:thumbNote(data.message, color.deny)
			end
		end
	end

	self:refreshThumbs()
end

function ResultScreen:thumbReceived()
	if not self.panel.Visible or self.showingDetails then
		return
	end

	for _, spot in self.spots do
		if spot.slot ~= self.mySlot then
			continue
		end

		if spot.plus and spot.plus.Parent then
			spot.plus:Destroy()
			self.thumbPlus += 1
		else
			self.thumbPlus = 1
		end

		spot.plus = ResultThumb.plus(
			spot.holder,
			spot.centerX,
			spot.head.crownY - (spot.crown and 42 or 18),
			self.thumbPlus
		)

		Sounds.play("ComboTier", 0.5, 1.35)
	end
end

function ResultScreen:thumbNote(text: string, textColor: Color3)
	local thumbNoteLabel = self.thumbNoteLabel

	if not thumbNoteLabel then
		thumbNoteLabel = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 8),
			Size = UDim2.fromOffset(470, 34),
			FontFace = font.heavy,
			TextSize = 24,
			Fit = 18,
			Outline = 2.5,
			Visible = false,
			ZIndex = 61,
			Parent = self.stage
		})

		self.thumbNoteLabel = thumbNoteLabel
	end

	thumbNoteLabel.Text = text
	thumbNoteLabel.TextColor3 = textColor
	thumbNoteLabel.Visible = true
	self.thumbNoteUntil = os.clock() + 2.2
end

function ResultScreen:createSpot(p, p2: number, p3: number, flag: boolean, flag2: boolean, text: string?)
	local v10 = flag and 220 or 170
	local v11

	if p3 == 1 then
		v11 = not flag
	else
		v11 = false
	end

	local v12 = flag and 264 or v11 and 220 or 176
	local feet = flag and 262 or 236
	local v13 = Create("Frame", {
		Name = `Spot{p.slot}`,
		Position = UDim2.fromOffset(p2 - v10 / 2, 0),
		Size = UDim2.new(0, v10, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = v11 and 2 or 1,
		Parent = self.stage
	})

	if v11 or flag then
		local ellipse = PixelUi.ellipse(
			v13,
			56,
			12,
			Color3.fromRGB(255, 226, 150),
			Color3.fromRGB(255, 226, 150),
			PixelUi.ART_SCALE,
			0,
			0.8,
			0.9
		)

		ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
		ellipse.Position = UDim2.fromOffset(v10 / 2, feet)
	end

	local v14 = math.round(v12 * 0.3 / PixelUi.ART_SCALE)

	local ellipse = PixelUi.ellipse(
		v13,
		v14,
		4,
		Color3.new(0, 0, 0),
		Color3.new(0, 0, 0),
		PixelUi.ART_SCALE,
		1,
		0.55,
		0.7
	)
	ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
	ellipse.Position = UDim2.fromOffset(v10 / 2, feet)

	local stand = Create("Frame", {
		Position = UDim2.fromOffset(v10 / 2, feet),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = v13
	})

	local view = self.matchView.players:getView(p.slot)
	local look = view and view.character and view.character.look or Looks.DEFAULT
	local character = CharacterArt.ui(stand, look, v12)
	character:setPose(self.Character.idlePose(0))
	local crown

	if v11 then
		crown = Kit.icon("crown", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(48, 38),
			ZIndex = 40,
			Parent = v13
		})
	else
		crown = nil
	end

	local v15 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(88, 40),
		Visible = false,
		ZIndex = 41,
		Parent = v13
	}
	local v16

	if PixelUi.on() then
		v16 = PixelUi.image("ui_bubble", v15)
	else
		v15.BackgroundColor3 = color2
		v15.BorderSizePixel = 0
		v16 = Create("Frame", v15, {
			Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Create("UIStroke", { Color = color.panelEdge, Thickness = 2 })
		})
	end

	local label = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		TextSize = 26,
		Fit = 16,
		ZIndex = 42,
		Parent = v16
	})

	local bubbleScale = Create("UIScale", { Parent = v16 })

	local head = { crownY = 0 }
	local function placeHead(scale: number?)
		local v17

		if scale then
			v17 = feet - 33 * scale
		else
			v17 = feet - v12
		end

		local v18 = not scale and 4 or 3 * scale
		head.crownY = v17 + v18

		if crown then
			crown.Position = UDim2.fromOffset(v10 / 2, v17 + v18)
		end

		v16.Position = UDim2.fromOffset(v10 / 2 + 70, v17 - (scale or 4))
	end
	local rootScale = character.rootScale

	if self.pixel and rootScale then
		character.onFit = placeHead
		placeHead(rootScale.Scale)
	else
		local v17 = feet - v12

		head.crownY = v17 + 4

		if crown then
			crown.Position = UDim2.fromOffset(v10 / 2, v17 + 4)
		end

		v16.Position = UDim2.fromOffset(v10 / 2 + 70, v17 - 4)
	end

	local pet = view and view.pet
	local pet2

	if pet and pet.id then
		pet2 = PetArt.figure({
			Size = math.round(v12 * 0.43),
			AnchorPoint = Vector2.new(0.5, 11 / 12),
			Position = UDim2.fromOffset(v10 / 2 + math.round(v12 * 0.36), feet),
			ZIndex = 3,
			Parent = v13
		})

		pet2.pet.previewShadow = true
		pet2.set(pet.id, pet.grade, false, pet.plain)
		pet2.draw(0, 0, "sit", -1)
	end

	local v17 = feet + 10

	if not flag then
		Kit.label({
			Name = "Rank",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(v10 / 2, feet + 6),
			Size = UDim2.fromOffset(60, 32),
			FontFace = font.display,
			Text = tostring(p3),
			TextSize = 30,
			TextColor3 = v[p3] or v[4],
			Outline = 2,
			ZIndex = 4,
			Parent = v13
		})

		v17 = feet + 16 + 24
	end

	local udim = UDim2.fromOffset(v10 / 2, v17)
	local v18 = v10 + 40
	local v19 = {
		FontFace = font.heavy,
		Text = p.name or self.matchView.players:getName(p.slot),
		TextSize = 27,
		TextColor3 = 0,
		Outline = 1.5
	}

	local textColor = if flag2 then color.selected else color.text
	v19.TextColor3 = textColor
	local nameRow = self:nameRow(v13, udim, v18, 30, v19)

	if text then
		local v20 = text == "MVP" or text == "NEW BEST!"
		local image = PixelUi.image
		local v21 = {
			Position = UDim2.fromOffset(-3, v17 + 33),
			Size = UDim2.new(1, 6, 0, 38),
			ImageColor3 = 0,
			Parent = 0
		}
		local imageColor = if v20 then color3 else color5
		v21.ImageColor3 = imageColor
		v21.Parent = v13
		local parent = image("ui_chip", v21)

		local label2 = Kit.label
		local v22 = {
			Size = UDim2.fromScale(1, 1),
			FontFace = font.heavy,
			Text = text,
			TextSize = 25,
			TextColor3 = 0,
			Outline = 0,
			Fit = 22,
			Parent = 0
		}
		local textColor2 = if v20 then color6 else color2
		v22.TextColor3 = textColor2
		v22.Outline = not v20 and 1.5 or nil

		v22.Parent = parent
		label2(v22)
	end

	local friend

	if not flag then
		friend = self:friendButton(nameRow, p.slot)
	end

	local spot = {
		slot = p.slot,
		friend = friend,
		thumbAt = 0,
		holder = 0,
		stand = 0,
		crown = 0,
		head = 0,
		centerX = 0,
		feet = 0,
		character = 0,
		pet = 0,
		bubble = 0,
		bubbleText = 0,
		bubbleScale = 0,
		bubbleUntil = 0,
		poseAt = 0,
		emote = nil
	}
	local thumbAt

	if not (flag or flag2) then
		thumbAt = Vector2.new(v10 / 2 - 54, v17 - 2)
	end

	spot.thumbAt = thumbAt
	spot.holder = v13
	spot.stand = stand
	spot.crown = crown
	spot.head = head
	spot.centerX = v10 / 2
	spot.feet = feet
	spot.character = character
	spot.pet = pet2
	spot.bubble = v16
	spot.bubbleText = label
	spot.bubbleScale = bubbleScale
	return spot
end

function ResultScreen:nameRow(parent, position: UDim2, p: number, p2: number, p3)
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = position,
		Size = UDim2.fromOffset(0, p2),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	p3.AutoLocalize = false

	p3.Size = UDim2.new(0, p, 1, 0)
	p3.TextTruncate = Enum.TextTruncate.AtEnd
	p3.LayoutOrder = 1
	p3.Parent = parent2
	local label = Kit.label(p3)
	parent2:SetAttribute("NameMax", p)
	parent2:SetAttribute("NameAllowed", p)
	local function fit()
		local nameAllowed = parent2:GetAttribute("NameAllowed") or p
		local getTextBoundsParams = Instance.new("GetTextBoundsParams")
		getTextBoundsParams.Text = label.Text
		getTextBoundsParams.Font = label.FontFace
		getTextBoundsParams.Size = label.TextSize
		getTextBoundsParams.Width = 2000
		local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)
		local v10

		if success then
			v10 = math.ceil(textBoundsAsync.X) + 6
		else
			v10 = nameAllowed
		end

		if label.Parent then
			label.Size = UDim2.new(0, math.min(v10, nameAllowed), 1, 0)
		end
	end
	task.spawn(fit)
	parent2:GetAttributeChangedSignal("NameAllowed"):Connect(function()
		task.spawn(fit)
	end)
	return parent2
end

function ResultScreen:friendButton(instance, p: number, at: UDim2?)
	local view = self.matchView.players:getView(p)
	local userId = view and view.userId
	local localPlayer = Players.LocalPlayer
	local v10 = RunService:IsStudio() and workspace:GetAttribute("DevFriendButtons") == true

	if not v10 and (not userId or userId == localPlayer.UserId) then
		return nil
	end

	local playerByUserId

	if userId then
		playerByUserId = Players:GetPlayerByUserId(userId)
	end

	if not (v10 or playerByUserId) then
		return nil
	end

	local v11 = (not playerByUserId or playerByUserId == localPlayer) and "none"
		or Friends.status(playerByUserId.UserId)

	if v11 == "friend" then
		return nil
	end

	local nameMax = instance:GetAttribute("NameMax")

	if nameMax then
		instance:SetAttribute("NameAllowed", (math.max(40, nameMax - FriendIcon.size().X - 6)))
	end

	return FriendIcon.create(instance, playerByUserId, v11, { at = at })
end

function ResultScreen:clearSpots()
	for _, spot in self.spots do
		spot.character:destroy()

		if spot.pet then
			spot.pet.destroy()
		end

		spot.holder:Destroy()
	end

	table.clear(self.spots)
end

function ResultScreen:fill(data, mySlot: number, flag: boolean)
	self.results = data
	self.resultWave = data.wave
	self.mySlot = mySlot
	self.pixel = CharacterArt.pixel()
	self.Character = CharacterArt.class()
	local v10 = nil

	for _, player in data.players do
		if player.slot == mySlot then
			v10 = player
		end
	end

	local mine = v10 or { kills = 0, money = 0, multiplier = 1 }
	self.mine = mine
	local v11

	if data.difficulty == nil then
		v11 = false
	else
		v11 = data.difficulty ~= "Normal"
	end

	local v12 = mine.multiplier or 1
	local todayMap = mine.todayMap == true

	local money = v11 and Difficulty.get(data.difficulty).money or 1

	if todayMap then
		v12 = (v12 / money - TodayMap.bonus) * money
	end

	local v13 = math.floor(v12 * 100 + 0.5) / 100
	local v14 = v12 > 1.001
	local moneyCaption = self.moneyCaption
	local text

	if v11 then
		text = `Hard mode x{v13}`
	else
		text = not v14 and "" or `x{v13} boost`
	end

	moneyCaption.Text = text

	local v15 = typeof(mine.doubleMoney) ~= "number" and 0 or mine.doubleMoney
	local v16 = typeof(mine.doubleOffer) ~= "number" and 0 or mine.doubleOffer
	local visible = v15 > 0
	self.doubleCaption.Visible = visible

	if visible then
		self.doubleCaption.Text = `2x Money: +{withCommas(v15)}`
	end

	local visible2

	if v16 > 0 then
		visible2 = not (visible or self.wipe)
	else
		visible2 = false
	end

	self.doubleOffer.root.Visible = visible2

	if visible2 then
		local label = self.doubleOffer.label

		if label then
			label.Text = `With 2x Money: +{withCommas(v16)} ›`
		end

		if self.offeredDouble ~= data then
			self.offeredDouble = data
			Purchases.log("Offer", "ResultPass")
		end
	end

	self.todayCaption.Visible = todayMap
	self.todayCaption.Text = `Today's map +{math.floor(TodayMap.bonus * 100 + 0.5)}%`

	local holiday = mine.holiday
	local v17 = (data.raid ~= nil or typeof(holiday) ~= "table" or typeof(holiday.tokens) ~= "number") and 0
		or holiday.tokens
	local visible3 = v17 > 0
	self.gingerLine.Visible = visible3

	if visible3 then
		local v18 = holiday.double == true or Holiday.doubleScale(workspace:GetServerTimeNow()) > 1
		self.gingerText.Text = `+{withCommas(v17)}{v18 and " x2" or ""}{holiday.capped and " · today's max" or ""}`
	end

	local touch = Kit.isTouch()
	local v18 = #`+{withCommas(mine.money or 0)}` * self.moneyLabel.TextSize * 0.6
	local v19 = (touch and 26 or 18) + 4 + #self.gingerText.Text * self.gingerText.TextSize * 0.56
	local v20 = visible3 and 100 + v18 + 10 + v19 <= 284
	local v21

	if todayMap then
		if self.moneyCaption.Text == "" then
			v21 = false
		elseif visible or visible2 then
			v21 = touch or visible3 and not v20
		else
			v21 = visible2
		end
	else
		v21 = todayMap
	end

	if v21 then
		self.moneyCaption.Text ..= ` · Today +{math.floor(TodayMap.bonus * 100 + 0.5)}%`
		self.todayCaption.Visible = false
	end

	local v22 = {}

	if self.moneyCaption.Text ~= "" then
		table.insert(v22, { gui = self.moneyCaption, h = 20 })
	end

	if visible then
		table.insert(v22, { gui = self.doubleCaption, h = 20 })
	elseif visible2 then
		table.insert(v22, {
			gui = self.doubleOffer.root,
			h = self.doubleOffer.root.Size.Y.Offset,
			x = 96
		})
	end

	if todayMap and not v21 then
		table.insert(v22, { gui = self.todayCaption, h = 20 })
	end

	if visible3 and not v20 then
		table.insert(v22, { gui = self.gingerLine, h = 20 })
	end

	local v23 = #v22 >= 3
	self.moneyLabel.Position = UDim2.fromOffset(100, 32 - (v23 and 14 or 6))
	local v24 = (v23 and 4 or 14) + 32
	local v25 = v23 and 17 or 18

	for _, v26 in v22 do
		v26.gui.Position = UDim2.fromOffset(v26.x or 100, (math.round(v24 - (v26.h - 20) / 2)))
		v24 += v25
	end

	local line = self.doubleOffer.line
	line.Visible = #v22 > 0 and v22[#v22].gui == self.doubleOffer.root

	if v20 then
		local v26 = 32 - (v23 and 14 or 6)
		self.gingerLine.Position = UDim2.fromOffset(math.round(100 + v18 + 10), (math.round(v26 - 10)))
	end

	local moneyCaption2 = self.moneyCaption
	local textColor = if v11 then color.deny else color.selected
	moneyCaption2.TextColor3 = textColor
	local waveLabel = self.waveLabel
	local text2

	if v11 then
		text2 = `HARD · WAVE {data.wave}`
	else
		text2 = `WAVE {data.wave}`
	end

	waveLabel.Text = text2
	local waveLabel2 = self.waveLabel
	local textColor2 = if v11 then color.deny else color.wave
	waveLabel2.TextColor3 = textColor2
	self:fillBuild(self.matchView.cardLevels)
	self:fillRaid(data.raid, mine.raid, flag, mine.holiday)
	local money2 = mine.money or 0

	if flag then
		self:countUp(self.moneyLabel, money2)
	else
		self.moneyLabel.Text = `+{withCommas(money2)}`
	end

	self:clearSpots()
	local clone = table.clone(data.players)
	table.sort(clone, function(a, b): boolean
		if (a.rank or 99) ~= (b.rank or 99) then
			return (a.rank or 99) < (b.rank or 99)
		end

		if (a.damage or 0) == (b.damage or 0) then
			return (a.kills or 0) > (b.kills or 0)
		end

		return (a.damage or 0) > (b.damage or 0)
	end)

	local v26 = math.min(#clone, 4)
	local v27 = v26 <= 1
	local v28 = (v27 and 262 or 236) - 14
	self.floor.Position = UDim2.fromOffset(PixelUi.ART_SCALE, v28)
	self.floor.Size = UDim2.new(1, -PixelUi.ART_SCALE * 2, 0, 356 - v28 - PixelUi.ART_SCALE)
	self.skyline.Position = UDim2.fromOffset(PixelUi.ART_SCALE, v28)
	local v29 = v8[math.max(v26, 1)]
	local v30 = v27 and 220 or 170
	local v31 = (900 - (#v29 * v30 + (#v29 - 1) * 36)) / 2 + v30 / 2
	local prevBest = self.matchView.prevBest or 0

	for k, v32 in v29 do
		local v42 = clone[v32]

		if not v42 then
			continue
		end

		local v43

		if v27 then
			v43 = prevBest > 0 and prevBest < data.wave and "NEW BEST!" or nil
		else
			v43 = v6[v42.title or ""] or v32 == 1 and "MVP" or nil
		end

		local spot = self:createSpot(v42, v31 + (k - 1) * (v30 + 36), v32, v27, v42.slot == mySlot, v43)

		spot.autoEmote = v32 == 1 and (not v27 or v43 ~= nil) and "Yay" or v7[v42.title or ""] and "Love" or "Hi"

		spot.autoAt = 0.45 + (k - 1) * 0.18
		table.insert(self.spots, spot)
	end

	self:refreshThumbs()
	self.rankedNote.Visible = not v27
	self.spotsAge = 0
	self.fxLevel = v27 and (prevBest > 0 and prevBest < data.wave and "big" or "small") or "squad"
	self.fxFirstX = v31 + ((table.find(v29, 1) or 1) - 1) * (v30 + 36)

	if self.showingDetails then
		self:refreshDetails()
	end
end

local color10 = Color3.fromRGB(110, 235, 245)
local v10 = {
	Kraken = {
		Land = "LANDING",
		Board = "BOARDING",
		T1 = "TENTACLES I",
		Lull = "TENTACLES",
		T2 = "TENTACLES II",
		T3 = "TENTACLES III",
		Head = "THE KRAKEN",
		Clear = "THE KRAKEN"
	},
	Overseer = {
		Cell1 = "CELL BLOCK 1",
		Hall = "THE HALL",
		Cell2 = "CELL BLOCK 2",
		Arms = "THE ARMS",
		Eye = "THE OVERSEER",
		Clear = "THE OVERSEER"
	}
}

local function raidBossTitle(boss: string?) -- 1 equivalent call inferred from this helper
	local v11 = Raid.byBoss[boss or Raid.defaultBoss] or Raid.byBoss[Raid.defaultBoss]

	if v11 and v11.name then
		return (string.upper(v11.name))
	end

	return "THE KRAKEN"
end

local function setRaidMedalIcon(p, boss: string?)
	local v11 = Raid.byBoss[boss or Raid.defaultBoss]
	local medalIcon = v11 and v11.medalIcon or "krakenMedal"

	if Kit.hasIcon(medalIcon) then
		Kit.setIcon(p, medalIcon)
		p.ImageColor3 = Color3.new(1, 1, 1)
		Kit.snapIcon(p)
	else
		Kit.setIcon(p, "medalSilver")
		p.ImageColor3 = color10
	end
end

function ResultScreen:buildRaidStrip(parent)
	local v11 = Create("Frame", {
		Name = "RaidRewards",
		Position = UDim2.fromOffset(24, 14),
		Size = UDim2.fromOffset(240, 80),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	})

	Kit.label({
		Size = UDim2.new(1, 0, 0, 24),
		FontFace = font.heavy,
		Text = "YOU GOT",
		TextSize = 20,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Parent = v11
	})

	local function item(p: number, p2: string, color11: Color3?)
		return Kit.icon(p2, {
			Position = UDim2.fromOffset(p, 30),
			Size = UDim2.fromOffset(44, 44),
			ImageColor3 = color11 or color2,
			Parent = v11
		}), (Kit.label({
			Position = UDim2.fromOffset(p + 50, 30),
			Size = UDim2.fromOffset(64, 44),
			FontFace = font.display,
			TextSize = 30,
			Fit = 20,
			TextColor3 = color2,
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 2,
			Parent = v11
		}))
	end

	local icon = Kit.hasIcon("krakenMedal")
	local v12

	if not icon then
		v12 = color10
	end

	local medalIcon, medal = item(0, icon and "krakenMedal" or "medalSilver", v12)

	if icon then
		Kit.snapIcon(medalIcon)
	end

	local crateIcon, crate = item(122, "crate", Color3.fromRGB(150, 225, 240))
	self.raidStrip = {
		root = v11,
		medalIcon = medalIcon,
		medal = medal,
		crateIcon = crateIcon,
		crate = crate
	}
	self:buildRaidRewards(parent, icon)
end

function ResultScreen:buildRaidRewards(parent, flag: boolean)
	local v11 = Create("Frame", {
		Name = "RaidRewardRow",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 464),
		Size = UDim2.fromOffset(0, 100),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 34),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local function item(layoutOrder: number, textColor: Color3)
		local v12 = Create("Frame", {
			Size = UDim2.fromOffset(0, 100),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			Visible = false,
			Parent = v11
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		local scale = Create("UIScale", { Parent = v12 })
		local icon = Create("ImageLabel", {
			Size = UDim2.fromOffset(72, 72),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			LayoutOrder = 1,
			Parent = v12
		})

		local parent2 = Create("Frame", {
			Size = UDim2.fromOffset(0, 100),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Parent = v12
		}, { Create("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		local label = Kit.label({
			Size = UDim2.fromOffset(0, 50),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			TextSize = 44,
			TextColor3 = textColor,
			TextXAlignment = Enum.TextXAlignment.Left,
			Outline = 2.5,
			LayoutOrder = 1,
			Parent = parent2
		})

		local touch = Kit.isTouch()
		return {
			holder = v12,
			scale = scale,
			icon = icon,
			value = label,
			note = Kit.label({
				Size = UDim2.fromOffset(0, touch and 30 or 22),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = font.heavy,
				TextSize = touch and 26 or 18,
				TextColor3 = color.textDim,
				TextXAlignment = Enum.TextXAlignment.Left,
				Outline = 1.5,
				Visible = false,
				LayoutOrder = 2,
				Parent = parent2
			})
		}
	end

	local crate = item(1, color2)

	if not PixelUi.art(crate.icon, Crates.artOf(Crates.series.Kraken or { id = "Kraken" })) then
		Kit.setIcon(crate.icon, Kit.hasIcon("krakenCrate") and "krakenCrate" or "crate")
	end

	crate.note.Text = "Open in camp"
	crate.note.Visible = true
	local medal = item(2, Color3.fromRGB(127, 227, 240))
	Kit.setIcon(medal.icon, flag and "krakenMedal" or "medalSilver")

	if flag then
		Kit.snapIcon(medal.icon)
	else
		medal.icon.ImageColor3 = color10
	end

	local money = item(3, color.money)
	Kit.setIcon(money.icon, "money")
	Kit.snapIcon(money.icon)
	local xp = item(4, color4)
	Kit.setIcon(xp.icon, Kit.hasIcon("star") and "star" or "trophy")

	local ginger = item(5, HolidayDeco.TOKEN_COLOR)
	HolidayDeco.tokenIcon(ginger.icon)
	self.raidRewards = {
		row = v11,
		crate = crate,
		medal = medal,
		money = money,
		xp = xp,
		ginger = ginger,
		token = 0
	}
end

function ResultScreen:showRaidRewards(p, data, flag: boolean?, p2)
	local raidRewards = self.raidRewards

	if not raidRewards then
		return
	end

	raidRewards.token += 1
	local token = raidRewards.token
	local v11 = {}

	local boss = p and p.boss or Raid.defaultBoss
	setRaidMedalIcon(raidRewards.medal.icon, boss)
	local crateSeries = (Raid.byBoss[boss] or {}).crateSeries

	if crateSeries and Crates.series[crateSeries] then
		PixelUi.art(raidRewards.crate.icon, Crates.artOf(Crates.series[crateSeries]))
	end

	local v12 = data and data.crate or 0
	local v13 = data and data.medals or 0
	local v14 = data and data.money or 0
	local v15 = self.masteryData and self.masteryData.gained or 0

	if p == nil then
		v12 = 0
		v13 = 0
		v14 = 0
		v15 = 0
	end

	if v12 > 0 then
		raidRewards.crate.value.Text = `×{v12}`
		table.insert(v11, { view = raidRewards.crate, sound = "LevelUp" })
	end

	if v13 > 0 then
		local value = raidRewards.medal.value
		local text

		if data and data.weekend then
			text = `+{v13} 2x`
		else
			text = `+{v13}`
		end

		value.Text = text
		table.insert(v11, { view = raidRewards.medal, sound = "Buy" })
	end

	if v14 > 0 then
		raidRewards.money.value.Text = `+{withCommas(v14)}`
		table.insert(v11, { view = raidRewards.money, sound = "Buy" })
	end

	if v15 > 0 then
		raidRewards.xp.value.Text = `+{withCommas(v15)} XP`
		table.insert(v11, { view = raidRewards.xp, sound = "Buy" })
	end

	local v16 = (typeof(p2) ~= "table" or typeof(p2.tokens) ~= "number") and 0 or p2.tokens

	if v16 > 0 and p ~= nil then
		raidRewards.ginger.value.Text = `+{withCommas(v16)}`
		raidRewards.ginger.note.Text = p2.capped and "Gingerbread · today's max" or "Gingerbread"
		raidRewards.ginger.note.Visible = true
		table.insert(v11, { view = raidRewards.ginger, sound = "Buy" })
	end

	for _, v17 in {
		raidRewards.crate,
		raidRewards.medal,
		raidRewards.money,
		raidRewards.xp,
		raidRewards.ginger
	} do
		v17.holder.Visible = false
	end

	local visible = #v11 > 0
	raidRewards.row.Visible = visible
	local visible2 = p == nil
	self.moneyIcon.Visible = visible2
	self.moneyLabel.Visible = visible2
	self.moneyCaption.Visible = visible2

	if not visible2 then
		self.todayCaption.Visible = false
	end

	self.rewardExtra = visible and 112 or 0
	self.panel.Size = UDim2.fromOffset(960, 558 + (self.goalExtra or 0) + self.rewardExtra)
	self.panelFit()

	for k, v17 in v11 do
		local function reveal()
			if raidRewards.token ~= token then
				return
			end

			v17.view.holder.Visible = true

			if not flag then
				v17.view.scale.Scale = 1

				return
			end

			v17.view.scale.Scale = 0.3
			Kit.tween(v17.view.scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
			Sounds.play(v17.sound, 0.8, 1 + k * 0.05)
		end

		if flag then
			task.delay(0.25 + (k - 1) * 0.32, reveal)
		else
			reveal()
		end
	end
end

function ResultScreen:fillRaid(data, p, flag: boolean?, p2)
	local raidStrip = self.raidStrip
	self.againText = data and "Raid Again" or "Play Again"
	raidStrip.root.Visible = false
	self:showRaidRewards(data, p, flag, p2)

	if data then
		local v11 = data.result == "Clear"
		self.headLabel.Text = v11 and "RAID CLEAR!" or "RAID FAILED"
		local headLabel = self.headLabel
		local textColor = if v11 then color3 else color.deny
		headLabel.TextColor3 = textColor
		local text = (v10[data.boss or Raid.defaultBoss] or {})[data.result] or raidBossTitle(data.boss) -- inferred equivalent call
		setRaidMedalIcon(raidStrip.medalIcon, data.boss)
		local waveLabel = self.waveLabel

		if v11 and data.time then
			text = `{text} · {formatTime(data.time)}`
		end

		waveLabel.Text = text
		local waveLabel2 = self.waveLabel
		local textColor2 = if v11 then color.wave else color.text
		waveLabel2.TextColor3 = textColor2
		self.buildStrip.Visible = false
		local medals = p and p.medals or 0
		raidStrip.medal.Text = `+{medals}`
		raidStrip.medalIcon.ImageTransparency = medals > 0 and 0 or 0.6
		local medal = raidStrip.medal
		local textColor3 = if medals > 0 then color2 else color.textDim
		medal.TextColor3 = textColor3

		local crate = p and p.crate or 0
		local visible = v11 or data.result == "Head"
		raidStrip.crateIcon.Visible = visible
		raidStrip.crate.Visible = visible
		raidStrip.crate.Text = `×{crate}`
		raidStrip.crateIcon.ImageTransparency = crate > 0 and 0 or 0.6
		local crate2 = raidStrip.crate
		local textColor4 = if crate > 0 then color2 else color.textDim
		crate2.TextColor3 = textColor4
	else
		self.headLabel.Text = "WIPED OUT"
		self.headLabel.TextColor3 = color.deny
	end
end

function ResultScreen:countUp(p, p2: number)
	local numberValue = Instance.new("NumberValue")
	local function format(p3: number) -- 2 equivalent calls inferred from this helper
		return `+{withCommas((math.floor(p3 + 0.5)))}`
	end

	numberValue.Changed:Connect(function(p3)
		p.Text = format(p3) -- inferred equivalent call
	end)
	p.Text = `+{withCommas(0)}`
	local tween = TweenService:Create(numberValue, TweenInfo.new(0.9, Enum.EasingStyle.Quad), {
		Value = p2
	})
	tween.Completed:Connect(function()
		p.Text = format(p2) -- inferred equivalent call
		numberValue:Destroy()
	end)
	tween:Play()
end

function ResultScreen:fillBuild(options)
	for _, guiObject in self.buildTiles:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local v11 = {}

	for k, level in options or {} do
		local card = Cards.byId[k]

		if card and level > 0 then
			table.insert(v11, { card = card, level = level })
		end
	end

	table.sort(v11, function(a, b): boolean
		local v12 = v3[a.card.rarity] or 0
		local v13 = v3[b.card.rarity] or 0

		if v12 == v13 then
			return a.card.id < b.card.id
		end

		return v13 < v12
	end)

	self.buildStrip.Visible = #v11 > 0

	for k, v12 in v11 do
		if (#v11 > 5 and 4 or 5) < k then
			Kit.label({
				LayoutOrder = k,
				Size = UDim2.fromOffset(48, 40),
				FontFace = font.display,
				TextSize = 22,
				Text = `+{#v11 - k + 1}`,
				Outline = 2,
				Parent = self.buildTiles
			})
			break
		end

		local v13 = v2[v12.card.rarity] or v2.Common
		local image = PixelUi.image("ui_card_tint", {
			Name = v12.card.id,
			LayoutOrder = k,
			Size = UDim2.fromOffset(40, 40),
			ImageColor3 = v13.fill,
			Parent = self.buildTiles
		})

		local image2 = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = v13.edge,
			ZIndex = 2,
			Parent = image
		})

		if v13.rainbow then
			Create("UIGradient", { Color = colorSequence, Rotation = 45, Parent = image2 })
		end

		local icon = Kit.icon
		local v14

		if Kit.hasIcon(v12.card.icon) then
			v14 = v12.card.icon
		else
			v14 = v12.card.fallback
		end

		icon(v14, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(34, 34),
			ZIndex = 3,
			Parent = image
		})

		if v12.card.max > 1 then
			Kit.label({
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, 2, 1, 4),
				Size = UDim2.fromOffset(20, 20),
				FontFace = font.display,
				TextSize = 18,
				Text = tostring(v12.level),
				Outline = 2,
				ZIndex = 4,
				Parent = image
			})
		end
	end
end

function ResultScreen:setDetails(flag: boolean)
	self.showingDetails = flag
	self.details.Visible = flag
	self.stage.Visible = not flag
	self.skyline.Visible = not flag
	self.emoteButton.root.Visible = not flag
	self.detailsButton.label.Text = flag and "‹ Squad" or "Details ›"

	if flag then
		self:toggleEmoteRow(false)
		self:refreshDetails()
	end
end

function ResultScreen:refreshDetails()
	local results = self.results

	if not results then
		return
	end

	for _, child in self.details:GetChildren() do
		child:Destroy()
	end

	local total = 0
	local function line(text: string, text2: string, color11: Color3?)
		Kit.label({
			Position = UDim2.fromOffset(0, total),
			Size = UDim2.new(0.68, 0, 0, 30),
			FontFace = font.bold,
			Text = text,
			TextSize = 21,
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Fit = 14,
			Parent = self.details
		})

		Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, total),
			Size = UDim2.new(0.32, 0, 0, 30),
			FontFace = font.display,
			RichText = true,
			Text = text2,
			TextSize = 23,
			TextColor3 = color11 or color.text,
			TextXAlignment = Enum.TextXAlignment.Right,
			Fit = 14,
			Parent = self.details
		})

		total += 36
	end

	local v11 = 0

	for _, player in results.players do
		if player.slot == self.mySlot then
			v11 = player.kills or 0
		end
	end

	line("Survived", formatTime(results.time or 0))
	line("Team kills  ·  My kills", `{withCommas(results.teamKills or 0)}  ·  {withCommas(v11)}`)
	local goal = PlayGifts.nextGoal()

	if goal and not self.goalLine.Visible then
		local v12

		if goal.chip then
			v12 = goal.chip
		elseif goal.stars then
			v12 = `★ +{goal.stars}`
		else
			v12 = not goal.reward and "" or `+{withCommas(goal.reward)}`
		end

		local v13 = not ((goal.goal or 0) > 1 and (goal.count or 0) > 0) and ""
			or `  {withCommas((math.min(goal.count, goal.goal)))}/{withCommas(goal.goal)}`

		line(`Next goal: {goal.text}{v13}`, v12, color.guide)
	end

	local seasonData = self.seasonData

	if seasonData then
		local v12 = seasonData.weekend and "<font color=\"#FFD65C\" size=\"17\">2x</font>  " or ""
		line(
			`Season tier {Season.tierOf(seasonData.after)}`,
			`{v12}+{seasonData.gained} XP`,
			Color3.fromRGB(255, 120, 214)
		)
	end

	local masteryData = self.masteryData

	if masteryData and (masteryData.gained or 0) > 0 then
		local class = Classes[masteryData.class]
		local level = Mastery.levelOf(masteryData.after or 0)
		local v12

		if typeof(masteryData.scale) == "number" and masteryData.scale > 1 then
			v12 = `{masteryData.scale}x`
		else
			v12 = masteryData.double and masteryData.weekend and "3x"
				or (masteryData.double or masteryData.weekend) and "2x"
				or nil
		end

		local formatted = `{not v12 and "" or `<font color="#FFD65C" size="17">{v12}</font>  `}+{masteryData.gained} XP`
		line(`{not class and "Class" or class.name} Mastery Lv {level}`, formatted, color4)
		line(`Camp Lv {Mastery.levelOf(masteryData.campAfter or 0, Mastery.campMaxLevel)}`, formatted, color3)
	end

	if #results.players <= 1 then
		return
	end

	total += 8
	Create("Frame", {
		Position = UDim2.fromOffset(0, total),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = color.panelEdge,
		BorderSizePixel = 0,
		Parent = self.details
	})

	total += 12
	local v12 = {
		{ "Damage", "damage", 0.5 },
		{ "Kills", "kills", 0.64 },
		{ "Healed", "healed", 0.82 },
		{ "Revives", "revives", 1 }
	}

	local function cell(text: string, p: number, p2: number, textColor: Color3, flag: boolean)
		local label = Kit.label
		local v13 = {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(p, 0, 0, p2),
			Size = UDim2.fromOffset(150, 28),
			FontFace = 0,
			Text = 0,
			TextSize = 0,
			Fit = 12,
			TextColor3 = 0,
			TextXAlignment = 0,
			Parent = 0
		}
		local fontFace = if flag then font.bold else font.display
		v13.FontFace = fontFace
		v13.Text = text
		v13.TextSize = flag and 18 or 21

		v13.TextColor3 = textColor
		v13.TextXAlignment = Enum.TextXAlignment.Right
		v13.Parent = self.details
		label(v13)
	end

	for _, v13 in v12 do
		local text = v13[1]
		local v14 = v13[3]
		local v15 = total
		cell(text, v14, v15, color.textDim, true)
	end

	total += 30
	local clone = table.clone(results.players)
	table.sort(clone, function(a, b): boolean
		return (a.rank or 99) < (b.rank or 99)
	end)

	for _, v13 in clone do
		local textColor

		if v13.slot == self.mySlot then
			textColor = color.selected
		else
			textColor = color.text
		end

		Kit.label({
			AutoLocalize = false,
			Position = UDim2.fromOffset(0, total),
			Size = UDim2.new(0.36, 0, 0, 28),
			FontFace = font.heavy,
			Text = v13.name or self.matchView.players:getName(v13.slot),
			TextSize = 21,
			TextColor3 = textColor,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = self.details
		})

		for _, v14 in v12 do
			local v15 = math.floor((v13[v14[2]] or 0) + 0.5)
			local devBigNumbers

			if RunService:IsStudio() then
				devBigNumbers = workspace:GetAttribute("DevBigNumbers")
			end

			if v14[2] == "damage" and typeof(devBigNumbers) == "number" then
				v15 *= devBigNumbers
			end

			local v16

			if v15 >= 10000000 then
				v16 = shortNumber(v15)
			else
				v16 = withCommas(v15)
			end

			cell(v16, v14[3], total, textColor, false)
		end

		total += 32
	end
end

function ResultScreen:buildLastStand(p)
	local panel = Kit.panel({
		Name = "LastStand",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(760, 494),
		BackgroundTransparency = 0.02,
		Edge = 3,
		Visible = false,
		Parent = self.root
	})

	self.stand = panel
	self.standScale = Create("UIScale", { Parent = panel })
	self.standFit = Kit.fit(self.standScale, self.gui, function()
		return Vector2.new(760, panel.Size.Y.Offset)
	end, 24, 1.25, p.connections)
	Gamepad.register(panel, { priority = 15 })
	Kit.label({
		Position = UDim2.fromOffset(0, 18),
		Size = UDim2.new(1, 0, 0, 58),
		FontFace = font.display,
		Text = "LAST STAND",
		TextSize = 54,
		TextColor3 = color.deny,
		Outline = 3,
		Parent = panel
	})

	self.standSub = Kit.label({
		Position = UDim2.fromOffset(0, 78),
		Size = UDim2.new(1, 0, 0, 30),
		FontFace = font.heavy,
		Text = "",
		TextSize = 28,
		Outline = 1.5,
		Parent = panel
	})

	self.standCount = Kit.label({
		Position = UDim2.fromOffset(0, 112),
		Size = UDim2.new(1, 0, 0, 104),
		FontFace = font.display,
		Text = "",
		TextSize = 96,
		Outline = 3,
		Parent = panel
	})

	self.standBar = Kit.bar({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 222),
		Size = UDim2.fromOffset(320, 14),
		Color = color.deny,
		Trail = false,
		Parent = panel
	})

	self.standInfo = Kit.label({
		Position = UDim2.fromOffset(20, 250),
		Size = UDim2.new(1, -40, 0, 34),
		FontFace = font.heavy,
		Text = "",
		TextSize = 27,
		TextColor3 = color.wave,
		Outline = 1.5,
		Fit = 16,
		Parent = panel
	})

	self.standFaces = Kit.inset({
		Name = "Faces",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 296),
		Size = UDim2.fromOffset(680, 150),
		BackgroundTransparency = 0.05,
		Visible = false,
		Parent = panel
	})

	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 18),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.standFaces
	})

	self.faceViews = {}

	local reviveButton = p.hud:createReviveButton(panel, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -106),
		Size = UDim2.fromOffset(440, 88),
		TextSize = 34,
		BigPrice = true
	}, function()
		self:activate(self.handlers.onRevive)
	end)
	table.insert(p.hud.reviveButtons, reviveButton)
	self.reviveButton = reviveButton

	self.reviveNote = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(440, 30),
		FontFace = font.bold,
		Text = "",
		TextSize = 24,
		TextColor3 = color.textDim,
		Outline = 1.5,
		Fit = 21,
		Visible = false,
		Parent = panel
	})

	local function giveUp()
		self:activate(function()
			self:pressReady()
		end)
	end

	if Kit.isTouch() then
		Create("TextButton", {
			Name = "GiveUpPad",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -8),
			Size = UDim2.fromOffset(340, 94),
			BackgroundTransparency = 1,
			Text = "",
			Selectable = false,
			Parent = panel
		}).Activated:Connect(giveUp)
	end

	self.giveUp = Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(280, 64),
		Kind = "secondary",
		Text = "Give up",
		TextSize = 27,
		ZIndex = 2,
		OnClick = giveUp,
		Parent = panel
	})

	self.giveUp.face.SelectionOrder = 5
end

function ResultScreen:fillFaces(p)
	for _, faceView in self.faceViews do
		faceView.character:destroy()
		faceView.root:Destroy()
	end

	table.clear(self.faceViews)

	if not p or #p.players <= 1 then
		self.standFaces.Visible = false
		return
	end

	self.standFaces.Visible = true

	for k, player in p.players do
		local v11 = Create("Frame", {
			Size = UDim2.fromOffset(140, 126),
			BackgroundTransparency = 1,
			LayoutOrder = k,
			Parent = self.standFaces
		})

		local parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(84, 84),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = v11
		})

		local view = self.matchView.players:getView(player.slot)
		local look = view and view.character and view.character.look or Looks.DEFAULT
		local character

		if CharacterArt.pixel() then
			character = CharacterArt.pixelCard(parent, look, "head", Vector2.new(84, 84), 2)
		else
			local create = Create("Frame", {
				Position = UDim2.fromOffset(42, 150),
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				Parent = parent
			})

			character = CharacterArt.ui(create, look, 160)
		end

		character:setExpression(nil)
		local udim = UDim2.fromOffset(75, 92)
		local v12 = {
			FontFace = font.bold,
			Text = player.name or self.matchView.players:getName(player.slot),
			TextSize = 27,
			TextColor3 = 0
		}
		local textColor

		if player.slot == self.mySlot then
			textColor = color.selected
		else
			textColor = color.textDim
		end

		v12.TextColor3 = textColor
		self:nameRow(v11, udim, 166, 34, v12)

		self:friendButton(v11, player.slot, UDim2.fromOffset(112, 6))
		table.insert(self.faceViews, { root = v11, character = character })
	end
end

function ResultScreen:confirmShop(callback)
	if self.shopAsk then
		return
	end

	local touch = Kit.isTouch()
	local parent = Create("TextButton", {
		Name = "ShopAsk",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 50,
		Parent = self.panel
	})

	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(touch and 620 or 440, touch and 230 or 170),
		ZIndex = 51,
		Parent = parent
	})

	Kit.label({
		Position = UDim2.fromOffset(20, 16),
		Size = UDim2.new(1, -40, 0, touch and 84 or 60),
		FontFace = font.heavy,
		Text = "Go to camp and open the Shop?",
		TextSize = touch and 34 or 24,
		Fit = touch and 24 or 16,
		TextWrapped = true,
		ZIndex = 52,
		Parent = panel
	})

	local function close() -- 1 equivalent call inferred from this helper
		if self.shopAsk then
			self.shopAsk()
		end
	end

	local v11 = touch and 84 or 60
	local button = Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -18),
		Size = UDim2.new(0.5, -30, 0, v11),
		Kind = "secondary",
		Text = "Stay",
		TextSize = touch and 32 or 22,
		OnClick = close,
		Parent = panel
	})

	local button_2 = Kit.button({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -18),
		Size = UDim2.new(0.5, -30, 0, v11),
		Kind = "primary",
		Text = "Go",
		TextSize = touch and 32 or 22,
		OnClick = function()
			close() -- inferred equivalent call
			callback()
		end,
		Parent = panel
	})

	button_2.face.SelectionOrder = -1
	button.face.SelectionOrder = 0
	local v12 = Gamepad.register(parent, { back = close, priority = 20 })
	parent.Activated:Connect(close)
	Kit.popIn(Create("UIScale", { Parent = panel }))
	function self.shopAsk()
		self.shopAsk = nil
		v12()
		parent:Destroy()
	end
end

function ResultScreen:activate(callback)
	if callback and self.root.Visible and self.pressAt >= self.shownAt then
		callback()
	end
end

function ResultScreen:pressReady()
	if self.lobbyOnly and not self.wipe then
		return
	end

	if self.wipe then
		if self.voted then
			return
		end

		self.voted = true
		self.votes += 1
		self:refreshWipe()
	end

	self.handlers.onReady()
end

function ResultScreen:openRoot()
	if not self.root.Visible then
		self.shownAt = os.clock()
		self.root.Visible = true
	end
end

function ResultScreen:showWipe(data, mySlot: number, solo: boolean)
	local v11 = not self.stand.Visible
	self.wipe = true
	self.weekendChip.Visible = false

	if data.results then
		solo = #data.results.players <= 1
	elseif self.solo ~= nil then
		solo = self.solo
	end

	self.solo = solo
	self.mySlot = mySlot

	if data.results then
		self.voted = false
		self.votes = 0
		self.needed = #data.results.players
		self:fillFaces(data.results)
		self.standTotal = math.max(data.time or 1, 1)
		self.standWave = data.results.wave

		local v12 = data.offers and data.offers[tostring(mySlot)]
		self.standBest = v12 and v12.best
	end

	if data.gaveUp then
		self.votes = math.max(data.gaveUp, self.voted and 1 or 0)
	end

	self.needed = data.needed or self.needed
	self.standLeft = data.time or 0
	self.standHeld = data.held == true
	self.standSub.Text = solo and "You're down!" or "Whole squad is down!"
	local standWave = self.standWave
	local standBest = self.standBest
	local v12

	if standWave then
		if standBest then
			if standBest > 0 and standBest - standWave >= 0 and standBest - standWave <= 2 then
				v12 = not self.matchView.raidViews
			else
				v12 = false
			end
		else
			v12 = standBest
		end
	else
		v12 = standWave
	end

	self.standInfo.Text = self.standHeld and "Time paused while a revive is being bought..."
		or not v12 and (solo and "Revive to keep going!" or "Anyone can revive to save the run")
		or `Wave {standWave} · Your best: {standBest}`

	self:layoutWipe()
	self:refreshWipe()
	self:updateStandClock()
	self.panel.Visible = false
	self.stand.Visible = true
	self:openRoot()

	if v11 then
		self.standFit()
		Kit.popIn(self.standScale)
		Sounds.play("StandAlarm")
	end
end

function ResultScreen:layoutWipe()
	local storeState = self.matchView.storeState
	local wipePaid

	if storeState.free <= 0 then
		wipePaid = storeState.revives <= 0
	else
		wipePaid = false
	end

	self.wipePaid = wipePaid
	local v11 = wipePaid and 34 or 0
	self.stand.Size = UDim2.fromOffset(760, (self.solo and 494 or 658) + v11)
	local v12 = v11 + 106
	self.reviveButton.button.root.Position = UDim2.new(0.5, 0, 1, -v12)
	self.reviveNote.Position = UDim2.new(0.5, 0, 1, 4 - v12)
	self.reviveNote.Visible = wipePaid and self.standWave ~= nil
	self.reviveNote.Text = not self.standWave and "" or `Keep going from wave {self.standWave}`
end

function ResultScreen:refreshWipe()
	if self.solo or self.needed <= 1 then
		self.giveUp.setText(self.voted and "Ending run..." or "Give up")
		return
	end

	local formatted = `{self.votes}/{self.needed}`
	local setText = self.giveUp.setText
	local v11

	if self.voted then
		v11 = `Waiting ({formatted})`
	else
		v11 = `Give up ({formatted})`
	end

	setText(v11)
end

function ResultScreen:updateStandClock()
	local standLeft = math.ceil(self.standLeft)

	if standLeft ~= self.standSeconds then
		self.standSeconds = standLeft
		self.standCount.Text = tostring(standLeft)
		local standCount = self.standCount
		local textColor = if standLeft <= 5 then color.deny else color2
		standCount.TextColor3 = textColor

		if standLeft >= 1 and standLeft <= 5 and not self.standHeld then
			Sounds.play("StandTick", 1, (5 - standLeft) * 0.06 + 1)
		end
	end

	self.standBar.set((math.clamp(self.standLeft / self.standTotal, 0, 1)))
end

function ResultScreen:hideWipe()
	if self.shopAsk then
		self.shopAsk()
	end

	self:clearCelebration()
	self.wipe = false
	self.voted = false
	self.stand.Visible = false
	self.root.Visible = false
end

function ResultScreen:show(data, p: number)
	if self.shopAsk then
		self.shopAsk()
	end

	local visible = self.stand.Visible
	self.wipe = false
	self.voted = false
	self:refreshWeekendChip()
	self:setDetails(false)
	self:toggleEmoteRow(false)
	self:fill(data, p, true)
	self.timeLeft = data.timeout or 0
	self:setReadyVotes({
		slots = data.ready or {},
		needed = #data.players,
		timeLeft = self.timeLeft,
		startAt = data.startAt,
		split = data.split
	})

	self:refreshLobbyHints()
	self:openRoot()
	local function reveal() -- 1 equivalent call inferred from this helper
		self.stand.Visible = false
		self.panel.Visible = true
		Kit.popIn(self.panelScale)
		self.shownAt = os.clock()
		Sounds.play("ResultOpen")
		self:startCelebration()
	end

	if visible then
		Kit.tween(self.standScale, 0.3, { Scale = 0.01 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.3, reveal)
	else
		reveal() -- inferred equivalent call
	end

	if self.seasonData then
		self:announceSeason()
	end

	if self.masteryData then
		self:announceMastery()
	end
end

function ResultScreen:showLeft(p, p2: number, options)
	local v11 = options or {}

	if v11.lobbyOnly and not self.lobbyOnly then
		self.lobbyOnly = true
		self.readyButton.root.Visible = false
		self.lobbyButton.face.SelectionOrder = -1
	end

	self:show(p, p2)
	self.headLabel.Text = "YOU LEFT THE MATCH"
	self.headLabel.TextColor3 = color.selected

	if not self.leftNote then
		self.leftNote = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 12),
			Size = UDim2.fromOffset(300, 64),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			FontFace = font.bold,
			Text = "Your squad is still fighting!",
			TextSize = 26,
			TextColor3 = color.text,
			Outline = 2,
			Fit = 18,
			ZIndex = 2,
			Parent = self.stage
		})
	end

	self.leftNote.Visible = v11.squad == true
end

function ResultScreen:setReadyVotes(data)
	local ready = table.find(data.slots, self.mySlot) ~= nil
	self.timeLeft = data.timeLeft
	local startAt

	if data.needed > 1 and typeof(data.startAt) == "number" then
		startAt = data.startAt
	end

	self.startAt = startAt
	self.readyCount = `{#data.slots}/{data.needed}`
	self.split = data.split == true

	if data.needed <= 1 then
		self.readyButton.setText(ready and "Ready" or self.againText)
	else
		local formatted = `{#data.slots}/{data.needed}`
		local setText = self.readyButton.setText
		local v11

		if ready then
			v11 = `Ready {formatted}`
		else
			v11 = `{self.againText} {formatted}`
		end

		setText(v11)
	end

	self.readyButton.setKind(ready and "accent" or "primary")
	self.ready = ready
	self.lobbySeconds = nil
	self:updateLobbyCountdown()

	if self.root.Visible and not self.wipe then
		self.goalText = nil
		self:refreshLobbyHints()
	end
end

function ResultScreen:updateLobbyCountdown()
	local lobbySeconds = math.max(0, (math.ceil(self.timeLeft)))

	if lobbySeconds ~= self.lobbySeconds then
		self.lobbySeconds = lobbySeconds
		self.lobbyButton.setText(`Lobby · {lobbySeconds}`)
	end
end

function ResultScreen:refreshLobbyHints()
	Kit.redDot(self.lobbyButton.root, PlayGifts.hasReady())
	local goal = PlayGifts.nextGoal()
	local v11

	if goal == nil or goal.camp ~= true then
		v11 = false
	else
		v11 = goal.guide == true
	end

	if v11 and not self.lobbyGuide then
		self.lobbyGuide = GuideCard.highlight(self.lobbyButton.root, nil, "none")
	elseif not v11 and self.lobbyGuide then
		self.lobbyGuide.destroy()
		self.lobbyGuide = nil
	end

	local v12

	if goal == nil or goal.camp == true or goal.reward == nil then
		v12 = false
	else
		v12 = not self.lobbyOnly
	end

	local v13 = ""
	local v14

	if v12 then
		v14 = `Next goal: {string.lower((string.sub(goal.text, 1, 1))) .. string.sub(goal.text, 2)} · +{withCommas(goal.reward)}`
	else
		v14 = not self.lobbyOnly and (self:nextLine(goal) or "") or v13
	end

	local v15

	if self.startAt then
		v15 = self.startText or v14
	else
		v15 = self.split and not self.ready and "Your squad started! Play Again to join them" or v14
	end

	if v15 == self.goalText then
		return
	end

	self.goalText = v15

	if self.playGuide then
		self.playGuide.destroy()
		self.playGuide = nil
	end

	local visible = v15 ~= ""
	self.goalLine.Text = v15
	self.goalLine.Visible = visible
	local v16 = visible and 300 or 250
	local v17 = visible and 170 or 180
	self.readyButton.root.Size = UDim2.fromOffset(v16, 64)
	self.lobbyButton.root.Size = UDim2.fromOffset(v17, 64)
	self.lobbyButton.root.Position = UDim2.new(1, -40 - v16 - 14, 0, 0)

	if self.lobbyOnly then
		self.lobbyButton.root.Position = UDim2.new(1, -40, 0, 0)
		self.lobbyButton.root.Size = UDim2.fromOffset(250, 64)
	end

	if Kit.isTouch() then
		self.goalLine.Size = UDim2.fromOffset(v16 + 14 + v17, 34)
	else
		self.goalLine.Size = UDim2.fromOffset(v16, 30)
	end

	self.goalExtra = visible and 40 or 0
	self.panel.Size = UDim2.fromOffset(960, 558 + self.goalExtra + (self.rewardExtra or 0))
	self.panelFit()

	if v12 then
		self.playGuide = GuideCard.highlight(self.readyButton.root, nil, "none")
	end
end

function ResultScreen:nextLine(data)
	local state, v11 = MerchantClock.state()

	if state == "here" then
		return `The Mystery Merchant is in camp · leaves in {MerchantClock.timeText(v11)}`
	end

	local results = self.results

	if results and results.raid then
		return nil
	end

	local mine = self.mine or {}

	if
		typeof(mine.masteryNeed) == "number"
		and typeof(mine.runXp) == "number"
		and mine.runXp > 0
		and mine.masteryNeed > 0
	then
		local v12 = math.ceil(mine.masteryNeed / mine.runXp)

		if v12 <= 1 then
			return "Ultimate unlocks next run!"
		end

		if v12 <= 3 then
			return `Ultimate unlocks in {v12} more runs!`
		end
	end

	local masteryData = self.masteryData

	if
		mine.masteryNeed == nil
		and masteryData
		and Ultimates.on()
		and Ultimates.of(masteryData.class)
		and (masteryData.gained or 0) > 0
	then
		local unlockLevel = Ultimates.unlockLevel

		if (masteryData.levelAfter or 0) < unlockLevel then
			local v12 = math.ceil((Mastery.totalXp(unlockLevel) - (masteryData.after or 0)) / masteryData.gained)

			if v12 <= 1 then
				return "Ultimate unlocks next run!"
			end

			if v12 <= 3 then
				return `Ultimate unlocks in {v12} more runs!`
			end
		end
	end

	local soon, v12 = PlayGifts.nextSoon(600)

	if soon then
		return `Next Play Gift: {soon} in {v12} min`
	end

	local v13

	if typeof(mine.prevBest) == "number" then
		v13 = mine.prevBest
	elseif typeof(mine.bestBefore) == "number" then
		v13 = mine.bestBefore
	else
		v13 = self.matchView.prevBest or 0
	end

	local resultWave = self.resultWave or 0

	if v13 > 0 and resultWave < v13 and v13 - resultWave <= 5 then
		local v14 = v13 - resultWave
		return `{v14} more {v14 == 1 and "wave" or "waves"} to beat your best (W{v13})!`
	end

	if not data or data.camp == true or data.reward ~= nil or not data.text then
		return nil
	end

	local v14 = (typeof(data.count) ~= "number" or typeof(data.goal) ~= "number") and ""
		or ` · {withCommas(data.count)}/{withCommas(data.goal)}`

	return `Next: {data.text}{v14}`
end

function ResultScreen:updateStartLine()
	local startText = nil

	if self.startAt then
		local v11 = math.ceil(self.startAt - workspace:GetServerTimeNow())

		if v11 > 0 then
			startText = `Starting in {v11}s · {self.readyCount or ""} ready`
		end
	end

	if startText == self.startText then
		return
	end

	self.startText = startText
	self.startShown = startText ~= nil
	self.goalText = nil
	self:refreshLobbyHints()
end

function ResultScreen:refreshWeekendChip()
	local raid = self.mine and self.mine.raid
	local text

	if self.seasonData and self.seasonData.weekend then
		text = "WEEKEND 2x SEASON XP!"
	elseif self.masteryData and self.masteryData.weekend then
		text = "WEEKEND 2x MASTERY XP!"
	elseif typeof(raid) == "table" and raid.weekend then
		text = "WEEKEND 2x RAID MEDALS!"
	else
		text = nil
	end

	local visible

	if text == nil then
		visible = false
	else
		visible = not self.wipe
	end

	if visible then
		self.weekendChipText.Text = text
	end

	if self.weekendChip.Visible ~= visible then
		self.weekendChip.Visible = visible
	end
end

function ResultScreen:setSeason(seasonData)
	self.seasonData = seasonData
	self:refreshWeekendChip()
	self.seasonAnnounced = false

	if self.panel.Visible then
		self:announceSeason()

		if self.showingDetails then
			self:refreshDetails()
		end
	end
end

function ResultScreen:announceSeason()
	local seasonData = self.seasonData

	if not seasonData or self.seasonAnnounced then
		return
	end

	self.seasonAnnounced = true
	local tier = Season.tierOf(seasonData.before)
	local tier2 = Season.tierOf(seasonData.after)

	if tier < tier2 then
		self.matchView.hud:toast(`TIER UP! Season tier {tier2}`, color3)
		Sounds.play("LevelUp", 0.8)
	end
end

function ResultScreen:setMastery(masteryData)
	self.masteryData = masteryData
	self:refreshWeekendChip()
	self.masteryAnnounced = false

	if self.root.Visible and not self.wipe then
		self.goalText = nil
		self:refreshLobbyHints()
	end

	if self.panel.Visible then
		self:announceMastery()

		if self.showingDetails then
			self:refreshDetails()
		end
	end
end

function ResultScreen:announceMastery()
	local masteryData = self.masteryData

	if not masteryData or self.masteryAnnounced then
		return
	end

	self.masteryAnnounced = true
	local class = Classes[masteryData.class]
	local v11 = (masteryData.levelAfter or 0) > (masteryData.levelBefore or 0)
	local level = Mastery.levelOf(masteryData.campBefore or 0, Mastery.campMaxLevel)
	local level2 = Mastery.levelOf(masteryData.campAfter or 0, Mastery.campMaxLevel)
	local v12 = nil

	for _, campPerk in Mastery.campPerks do
		if level < campPerk.level and campPerk.level <= level2 then
			v12 = campPerk
		end
	end

	local v13 = {}

	if v11 then
		table.insert(v13, `MASTERY UP! {not class and "Class" or class.name} Lv {masteryData.levelAfter}`)
	end

	if level < level2 then
		local v14

		if v12 then
			v14 = `CAMP LV {level2}: {v12.label}`
		else
			v14 = `CAMP LV {level2}!`
		end

		table.insert(v13, v14)
	end

	if #v13 == 0 then
		return
	end

	if v11 and not v12 then
		table.insert(v13, "new points in Camp")
	end

	local seasonData = self.seasonData
	local v14 = seasonData and Season.tierOf(seasonData.after) > Season.tierOf(seasonData.before)
	task.delay(v14 and 1.6 or 0, function()
		local hud = self.matchView.hud
		local joined = table.concat(v13, " · ")
		local v15 = if v11 then color4 else color3
		hud:toast(joined, v15)
		Sounds.play("LevelUp", 0.8)
	end)
end

function ResultScreen:buildSkyline(parent)
	local ART_SCALE2 = PixelUi.ART_SCALE
	local v11 = 900 - ART_SCALE2 * 2
	local skyline = Create("Frame", {
		Name = "Skyline",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(ART_SCALE2, 222),
		Size = UDim2.fromOffset(v11, 200),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 1,
		Parent = parent
	})

	local v12 = math.ceil(v11 / ART_SCALE2) + 8
	local parent2 = Create("Frame", {
		Name = "Art",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromOffset(v12, (math.ceil(200 / ART_SCALE2))),
		BackgroundTransparency = 1,
		Parent = skyline
	})

	local create = Create("UIScale", { Scale = ART_SCALE2, Parent = parent2 })
	local random = Random.new(20261030)
	local function cell(p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, zIndex: number, value: number?)
		Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, p, 1, -p2),
			Size = UDim2.fromOffset(p3, p4),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = value or 0,
			BorderSizePixel = 0,
			ZIndex = zIndex,
			Parent = parent2
		})
	end
	local function row(p: number, p2: number, color11: Color3, p3: number, p4: number)
		local v13 = -random:NextInteger(0, 6)

		while v13 < v12 do
			local integer = random:NextInteger(9, 22)
			local integer2 = random:NextInteger(p, p2)
			cell(v13, 0, integer, integer2, color11, p3)

			local number = random:NextNumber()

			if number < 0.18 then
				cell(v13 + random:NextInteger(1, integer - 5), integer2, 4, 3, color11, p3)
			elseif number < 0.3 then
				cell(v13 + random:NextInteger(2, integer - 2), integer2, 1, random:NextInteger(4, 7), color11, p3)
			end

			for i = 4, integer2 - 5, 5 do
				for j = 2, integer - 3, 4 do
					if random:NextNumber() < p4 then
						cell(v13 + j, i, 2, 3, color9, p3 + 1, 0.72)
					end
				end
			end

			v13 += integer + random:NextInteger(0, 2)
		end
	end
	row(18, 38, color7, 1, 0.03)
	row(9, 22, color8, 3, 0.045)
	PixelUi.follow(skyline, function(p: number)
		create.Scale = math.max(1, (math.round(ART_SCALE2 * p))) / p
	end)
	return skyline
end

function ResultScreen:raise(data, p: number)
	local character = data.character

	if not (self.pixel and character.sprites and character.rootScale) then
		return
	end

	local v11 = character.sprites:px(p) * character.rootScale.Scale
	data.stand.Position = UDim2.fromOffset(data.centerX, data.feet - v11)

	if data.crown then
		data.crown.Position = UDim2.fromOffset(data.centerX, data.head.crownY - v11)
	end
end

local function snapFx(p: number) -- 4 equivalent calls inferred from this helper
	return math.round(p / ART_SCALE) * ART_SCALE
end

function ResultScreen:takeParticle()
	local selected = table.remove(self.fxPool)
		or Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = self.fxLayer
		})

	selected.Visible = true
	return selected
end

function ResultScreen:clearCelebration()
	for _, fxParticle in self.fxParticles do
		fxParticle.frame.Visible = false
		table.insert(self.fxPool, fxParticle.frame)
	end

	table.clear(self.fxParticles)
	table.clear(self.fxQueue)
	self.fxConfettiLeft = 0
end

function ResultScreen:startCelebration()
	self:clearCelebration()
	local v11 = v5[self.fxLevel or "small"] or v5.small
	local v12 = LowEnd.pick(1, 0.75, 0.375)
	self.fxSparks = math.max(6, (math.round(v11.sparks * v12)))
	self.fxConfettiLeft = math.round(v11.confetti * v12)
	self.fxConfettiRate = self.fxConfettiLeft / v11.spread
	self.fxConfettiBudget = 0
	self.fxAge = 0
	local v13 = 900 - ART_SCALE * 2

	for i = 1, v11.bursts do
		local v14

		if i == 1 and self.fxLevel == "squad" and self.fxFirstX then
			v14 = self.fxFirstX + (math.random() - 0.5) * 60
		else
			v14 = v13 * ((i % 2 == 0 and 0.22 or 0.78) + (math.random() - 0.5) * 0.16)
		end

		table.insert(self.fxQueue, {
			at = (i - 1) * 0.55 + 0.3 + math.random() * 0.12,
			x = v14,
			y = 38 + math.random() * 34
		})
	end
end

function ResultScreen:addParticle(kind: string, p: number, p2: number, vx: number, vy: number, life: number, size: number)
	local frame = self:takeParticle()
	frame.BackgroundColor3 = v4[math.random(#v4)]
	frame.BackgroundTransparency = 0.1
	frame.Size = UDim2.fromOffset(size, size)
	table.insert(self.fxParticles, {
		frame = frame,
		kind = kind,
		x = p,
		y = p2,
		vx = vx,
		vy = vy,
		age = 0,
		life = life,
		size = size,
		phase = math.random() * 3.141592653589793 * 2
	})
end

function ResultScreen:burst(p: number, p2: number)
	local backgroundColor = v4[math.random(#v4)]
	self:addParticle("flash", p, p2, 0, 0, 0.16, ART_SCALE * 5)
	Sounds.play("ResultFirework")
	local fxSparks = self.fxSparks

	for i = 1, fxSparks do
		local v11 = i / fxSparks * 3.141592653589793 * 2 + (math.random() - 0.5) * 0.3
		local v12 = 120 + math.random() * 70
		self:addParticle(
			"spark",
			p,
			p2,
			math.cos(v11) * v12,
			math.sin(v11) * v12,
			0.8 + math.random() * 0.35,
			ART_SCALE * 2
		)

		self.fxParticles[#self.fxParticles].frame.BackgroundColor3 = backgroundColor
	end
end

function ResultScreen:stepCelebration(p: number)
	self.fxAge = (self.fxAge or 0) + p

	for i = #self.fxQueue, 1, -1 do
		local v11 = self.fxQueue[i]

		if not (self.fxAge >= v11.at) then
			continue
		end

		table.remove(self.fxQueue, i)
		self:burst(v11.x, v11.y)
	end

	if (self.fxConfettiLeft or 0) > 0 and self.fxAge >= 0.3 then
		self.fxConfettiBudget += p * self.fxConfettiRate
		local v11 = 900 - ART_SCALE * 2

		while self.fxConfettiBudget >= 1 and self.fxConfettiLeft > 0 do
			self.fxConfettiBudget -= 1
			self.fxConfettiLeft -= 1
			local v12 = math.random() * v11

			if self.fxLevel == "squad" and self.fxFirstX and math.random() < 0.35 then
				v12 = self.fxFirstX + (math.random() - 0.5) * 200
			end

			self:addParticle(
				"confetti",
				v12,
				-8,
				(math.random() - 0.5) * 30,
				50 + math.random() * 40,
				2.6,
				ART_SCALE * 2
			)
		end
	end

	for i = #self.fxParticles, 1, -1 do
		local fxParticle = self.fxParticles[i]
		fxParticle.age += p
		local frame = fxParticle.frame

		if fxParticle.age >= fxParticle.life then
			frame.Visible = false
			table.insert(self.fxPool, frame)
			table.remove(self.fxParticles, i)
		else
			local v11 = fxParticle.age / fxParticle.life

			if fxParticle.kind == "flash" then
				local v12 = snapFx(fxParticle.size * (1 - v11 * 0.6)) -- inferred equivalent call
				frame.Size = UDim2.fromOffset(v12, v12)
				frame.BackgroundColor3 = color2
				frame.BackgroundTransparency = 0.2 + v11 * 0.8
			elseif fxParticle.kind == "spark" then
				fxParticle.vx *= 1 - p * 1.6
				fxParticle.vy = fxParticle.vy * (1 - p * 1.6) + p * 91
				fxParticle.x += fxParticle.vx * p
				fxParticle.y += fxParticle.vy * p
				frame.BackgroundTransparency = not (v11 > 0.55) and 0.1 or 0.1 + (v11 - 0.55) / 0.45 * 0.9
			else
				fxParticle.y += fxParticle.vy * p
				fxParticle.x += (fxParticle.vx + math.sin(fxParticle.age * 3 + fxParticle.phase) * 26) * p
				local v12 = math.abs((math.cos(fxParticle.age * 5 + fxParticle.phase)))
				frame.Size = UDim2.fromOffset(math.max(ART_SCALE, snapFx(fxParticle.size * 1.5 * v12)), fxParticle.size) -- inferred equivalent call
				frame.BackgroundTransparency = not (v11 > 0.75) and 0.1 or 0.1 + (v11 - 0.75) / 0.25 * 0.9
			end

			frame.Position = UDim2.fromOffset(snapFx(fxParticle.x), snapFx(fxParticle.y)) -- inferred equivalent call
		end
	end
end

function ResultScreen:update(p: number)
	if not self.root.Visible then
		return
	end

	self.time += p

	if self.lobbyGuide then
		self.lobbyGuide.update(self.time)
	end

	if self.playGuide then
		self.playGuide.update(self.time)
	end

	if self.wipe then
		if not self.standHeld then
			self.standLeft = math.max(0, self.standLeft - p)
		end

		self:updateStandClock()
		local storeState = self.matchView.storeState
		local v11

		if storeState.free <= 0 then
			v11 = storeState.revives <= 0
		else
			v11 = false
		end

		if v11 ~= self.wipePaid then
			self:layoutWipe()
			self.standFit()
		end
	else
		self.timeLeft = math.max(0, self.timeLeft - p)
		self:updateLobbyCountdown()

		if self.startAt or self.startShown then
			self:updateStartLine()
		end

		if self.panel.Visible and (#self.fxParticles > 0 or #self.fxQueue > 0 or (self.fxConfettiLeft or 0) > 0) then
			self:stepCelebration(p)
		end

		if self.thumbNoteLabel and self.thumbNoteLabel.Visible and os.clock() >= self.thumbNoteUntil then
			self.thumbNoteLabel.Visible = false
		end

		if not self.panel.Visible or self.showingDetails then
			return
		end

		self.spotsAge = (self.spotsAge or 0) + p

		for k, spot in self.spots do
			if spot.autoEmote and self.spotsAge >= spot.autoAt then
				local autoEmote = spot.autoEmote
				spot.autoEmote = nil
				self:playEmote(spot.slot, autoEmote)

				Sounds.play("ResultPop", 1, 1 + (k - 1) * 0.06)

				if autoEmote == "Yay" then
					Sounds.play("ResultBest")
				end
			end

			local character = spot.character
			local emote = spot.emote

			if emote then
				EmoteMoves.advance(emote, p)

				if EmoteMoves.finished(emote) then
					spot.emote = nil
					character:setExpression(nil)
					character:setLift(0)
					self:raise(spot, 0)
				else
					local v11, v12

					if self.pixel then
						v11, v12 = EmoteMoves.pixelPose(emote, self.time, false)
					else
						v11, v12 = EmoteMoves.pose(emote, self.Character.idlePose(self.time), false)
					end

					character:setPose(v11)
					local v13 = v12 * 0.75
					character:setLift(v13)
					self:raise(spot, v13)
				end
			elseif self.time >= spot.poseAt then
				spot.poseAt = self.time + 1 / 15
				character:setPose(self.Character.idlePose(self.time))
			end

			if spot.pet then
				spot.pet.draw(p, self.time, "sit", -1)
			end

			if spot.bubble.Visible and self.time >= spot.bubbleUntil then
				spot.bubble.Visible = false
			end
		end
	end
end

return ResultScreen