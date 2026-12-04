local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Create = require(script.Parent.Parent.UI.Create)
local ClassShop = require(script.Parent.Parent.UI.ClassShop)
local CratesWindow = require(script.Parent.Parent.UI.CratesWindow)
local EventsWindow = require(script.Parent.Parent.UI.EventsWindow)
local PlayGifts = require(script.Parent.Parent.UI.PlayGifts)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local StoreWindow = require(script.Parent.Parent.UI.StoreWindow)
local StarterDeal = require(script.Parent.Parent.UI.StarterDeal)
local UpgradeShop = require(script.Parent.Parent.UI.UpgradeShop)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local LowEnd = require(script.Parent.Parent.LowEnd)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font

local color2 = Color3.fromRGB(255, 32, 32)

local color3 = Color3.fromRGB(255, 214, 70)

local LobbyHud = {}
LobbyHud.__index = LobbyHud

local function outlineLabel(p)
	Create("UIStroke", {
		Color = Color3.new(0, 0, 0),
		Thickness = 2,
		Transparency = 0.35,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		Parent = p.label
	})
end

local v = {
	{
		menu = "Armory",
		text = "Guns",
		icon = "pistol",
		width = 232,
		kind = "info"
	},
	{
		action = "goToPads",
		text = "Play",
		icon = "play",
		width = 280,
		kind = "primary"
	},
	{
		menu = "UpgradeShop",
		text = "Upgrades",
		icon = "upgrade",
		width = 232,
		kind = "gold"
	}
}

local v2 = { UpgradeShop = 300 }

local v3 = {
	{ Enum.KeyCode.Thumbstick1, "Move" },
	{ InputMode.PAD.talk, "Talk" },
	{ InputMode.PAD.menu, "Menu" },
	{ InputMode.PAD.emote, "Emotes" },
	{ InputMode.PAD.players, "Players" }
}

LobbyHud.HINT_SPACE = 44
LobbyHud.BOTTOM_SPACE = 84

local v4 = {
	{
		menu = "Store",
		text = "Shop",
		icon = "shopBasket",
		news = true,
		kind = "accent"
	},
	{
		menu = "Crates",
		text = "Crates",
		icon = "crate",
		count = true,
		crates = true,
		kind = "gold"
	},
	{
		menu = "Pets",
		text = "Pets",
		icon = "pets",
		fallbackIcon = "emoteLove",
		pets = true,
		kind = "primary"
	},
	{
		menu = "Events",
		text = "Events",
		icon = "events",
		dot = true,
		kind = "info"
	},
	{ menu = "ClassShop", text = "Classes", icon = "crown", kind = "danger" }
}

local function sideLabel(text: string, p: number, parent)
	local label = Kit.label({
		Position = UDim2.fromOffset(-20, p),
		Size = UDim2.fromOffset(124, 26),
		FontFace = font.display,
		Text = text,
		TextSize = 20,
		TextScaled = true,
		Outline = 2.5,
		ZIndex = 5,
		Parent = parent
	})

	Create("UITextSizeConstraint", { MaxTextSize = 20, Parent = label })
	return label
end

function LobbyHud.new(p, actions)
	local object = setmetatable({}, LobbyHud)
	object.actions = actions
	local hudGui = p.view.hudGui
	local screenRoot = Kit.screenRoot(hudGui, p.connections, "LobbyHudRoot")
	object.root = screenRoot
	local v5 = PixelUi.on()
	local touch = Kit.isTouch()
	object.touch = touch

	object.money = Kit.currency({
		Name = "Money",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -16),
		Size = UDim2.fromOffset(300, 60),
		Icon = "money",
		IconSize = 58,
		TextSize = 42,
		Color = color.money,
		OnPlus = function()
			actions.openMenu("Store", "Money")
		end,
		Parent = screenRoot
	})

	local available = Crates.available(Players.LocalPlayer)
	local v6 = Pets.on()
	local v7 = {}

	for _, v8 in v4 do
		if (not v8.crates or available) and (not v8.pets or v6) then
			table.insert(v7, v8)
		end
	end

	local sideHeight = #v7 * 110 + (#v7 - 1) * 10
	local v8 = Create("Frame", {
		Name = "SideButtons",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(84, sideHeight),
		BackgroundTransparency = 1,
		Parent = screenRoot
	})

	object.side = v8
	object.sideHeight = sideHeight
	object.sideScale = Create("UIScale", { Parent = v8 })
	object.sideItems = {}

	for k, v9 in v7 do
		local v10 = (k - 1) * 120
		local button = Kit.button
		local v11 = {
			Name = v9.menu .. "Button",
			Position = UDim2.fromOffset(0, v10),
			Size = UDim2.fromOffset(84, 84),
			Kind = v9.kind or "secondary",
			Icon = 0,
			IconSize = 52,
			Text = "",
			OnClick = 0,
			Parent = 0
		}
		local icon

		if v9.fallbackIcon and not Kit.hasIcon(v9.icon) then
			icon = v9.fallbackIcon
		else
			icon = v9.icon
		end

		v11.Icon = icon

		function v11.OnClick()
			actions.toggleMenu(v9.menu)
		end
		v11.Parent = v8
		local v12 = button(v11)

		if v9.dot then
			object.dotButton = v12.root
		end

		if v9.news then
			object.newsButton = v12.root
		end

		if v9.pets then
			object.petsButton = v12.root
		end

		if v9.menu == "ClassShop" then
			object.classesButton = v12.root
		end

		if v9.count then
			local v13

			if v5 then
				v13 = PixelUi.image("ui_chip", {
					Name = "CountBadge",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(1, -6, 0, 6),
					Size = UDim2.fromOffset(32, 32),
					AutomaticSize = Enum.AutomaticSize.X,
					ImageColor3 = color2,
					Visible = false,
					ZIndex = 20,
					Parent = v12.root
				})

				Create("UIPadding", {
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
					Parent = v13
				})
			else
				v13 = Create("Frame", {
					Name = "CountBadge",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(1, -6, 0, 6),
					Size = UDim2.fromOffset(32, 32),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = color2,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 20,
					Parent = v12.root
				}, {
					Create("UICorner", { CornerRadius = Style.radius.round }),
					Create("UIPadding", {
						PaddingLeft = UDim.new(0, 6),
						PaddingRight = UDim.new(0, 6)
					})
				})
			end

			object.countBadge = v13
			object.countLabel = Kit.label({
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = font.display,
				Text = "",
				TextSize = 20,
				Outline = 1.5,
				ZIndex = 21,
				Parent = v13
			})
		end

		local label = sideLabel(v9.text, v10 + 84, v8)
		table.insert(object.sideItems, { button = v12.root, label = label })
	end

	local v9 = Create("Frame", {
		Name = "Emotes",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(84, 110),
		BackgroundTransparency = 1,
		Parent = screenRoot
	})

	local button = Kit.button({
		Name = "EmoteButton",
		Size = UDim2.fromOffset(84, 84),
		Kind = "purple",
		Icon = "emoteHaha",
		IconSize = 52,
		Text = "",
		OnClick = function()
			actions.toggleEmotes()
		end,
		Parent = v9
	})

	local icon = button.icon
	local imageColor

	if v5 then
		imageColor = Color3.new(1, 1, 1)
	else
		imageColor = color3
	end

	icon.ImageColor3 = imageColor
	object.emoteKey = Kit.keyBadge("B", {
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.fromOffset(24, 24),
		TextSize = 15,
		ZIndex = 20,
		Parent = button.root
	}, InputMode.PAD.emote)
	sideLabel("Emotes", 84, v9)
	object.emote = v9
	object:createStarterDeal(screenRoot, p, actions)
	object.emoteAnchor = button.face

	local v10 = Create("Frame", {
		Name = "Shortcuts",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(0, 68),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = screenRoot
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}) })

	for k, v11 in v do
		local button2 = Kit.button
		local v12 = {
			Name = (v11.menu or v11.action) .. "Button",
			LayoutOrder = k,
			Size = 0,
			Kind = 0,
			Icon = 0,
			IconSize = 38,
			Text = 0,
			TextSize = 32,
			OnClick = 0,
			Parent = 0
		}
		local v13

		if touch then
			v13 = v2[v11.menu] or v11.width
		else
			v13 = v11.width
		end

		v12.Size = UDim2.fromOffset(v13, 68)
		v12.Kind = v11.kind
		v12.Icon = v11.icon

		v12.Text = v11.text

		function v12.OnClick()
			if v11.action then
				actions[v11.action]()
			else
				actions.toggleMenu(v11.menu)
			end
		end
		v12.Parent = v10
		local v14 = button2(v12)

		if v11.action == "goToPads" then
			v14.face.SelectionOrder = -10
			object.playButton = v14

			Kit.keyBadge(nil, {
				Name = "PadPlay",
				Position = UDim2.fromOffset(6, 6),
				Size = UDim2.fromOffset(28, 28),
				ZIndex = 20,
				Parent = v14.root
			}, InputMode.PAD.talk, true)
		end

		if v11.menu == "Armory" then
			object.gunsButton = v14
		elseif v11.menu == "UpgradeShop" then
			object.upgradesButton = v14
		end

		v14.label.FontFace = font.display
		v14.label.TextColor3 = Color3.new(1, 1, 1)
		outlineLabel(v14)
	end

	local inset = Kit.inset({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -94),
		Size = UDim2.fromOffset(0, 34),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.35,
		Radius = Style.radius.medium,
		Visible = false,
		Parent = screenRoot
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 16),
		Parent = inset
	})
	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = inset
	})

	for k, v11 in v3 do
		Kit.keyBadge(nil, {
			Size = UDim2.fromOffset(24, 24),
			LayoutOrder = k * 2 - 1,
			Parent = inset
		}, v11[1])
		local label = Kit.label
		local v12 = {
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.medium,
			Text = 0,
			TextSize = 15,
			TextColor3 = 0,
			LayoutOrder = 0,
			Parent = 0
		}
		local text

		if k < #v3 then
			text = `{v11[2]}   `
		else
			text = v11[2]
		end

		v12.Text = text

		v12.TextColor3 = color.text
		v12.LayoutOrder = k * 2
		v12.Parent = inset
		label(v12)
	end

	object.padHint = inset

	object.menuFocus = false
	local disconnect = Gamepad.register(screenRoot, {
		priority = 1,
		when = function()
			return object.menuFocus
		end,
		back = function()
			object:setMenuFocus(false)
		end
	})

	local disconnect2 = InputMode.onChanged(function()
		object:refreshHints()
	end)
	table.insert(p.connections, { Disconnect = disconnect })
	table.insert(p.connections, { Disconnect = disconnect2 })
	object.mainRow = v10

	Kit.addOverlayHole(v8)
	Kit.addOverlayHole(v10)
	Kit.addOverlayHole(v9)
	table.insert(p.connections, {
		Disconnect = function()
			Kit.removeOverlayHole(v8)
			Kit.removeOverlayHole(v10)
			Kit.removeOverlayHole(v9)
		end
	})

	object:createReady(screenRoot)
	object.partyBlock = nil
	object.actionButton = nil
	object:refreshHints()
	object:relayout()
	local function relayout()
		object:relayout()
	end
	table.insert(p.connections, screenRoot:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout))
	local disconnect3 = PlayGifts.onChanged(function()
		object:refreshGifts()
	end)
	table.insert(p.connections, { Disconnect = disconnect3 })
	table.insert(p.connections, v10:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout))
	return object
end

function LobbyHud:setMenuFocus(menuFocus: boolean)
	self.menuFocus = menuFocus
end

function LobbyHud:refreshHints()
	local v5

	if self.partyBlock == nil then
		v5 = not (self.hintsHidden or self.rowCovered)
	else
		v5 = false
	end

	local gamepad = InputMode.isGamepad()

	self.padHint.Visible = v5 and gamepad
	self.emoteKey.Visible = InputMode.get() ~= "touch"
	self:placeReady()
end

local v5 = 84 + LobbyHud.HINT_SPACE + 40

function LobbyHud:createReady(parent)
	local panel = Kit.panel({
		Name = "ReadyStrip",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -v5),
		Size = UDim2.fromOffset(0, 64),
		AutomaticSize = Enum.AutomaticSize.X,
		Active = true,
		Visible = false,
		ZIndex = 5,
		Parent = parent
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 10),
		Parent = panel
	})
	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = panel
	})

	Kit.label({
		Name = "ReadyText",
		Size = UDim2.fromOffset(120, 48),
		FontFace = font.display,
		Text = "Ready?",
		TextSize = 32,
		Outline = 2.5,
		Fit = 20,
		LayoutOrder = 1,
		ZIndex = 6,
		Parent = panel
	})

	local button = Kit.button({
		Name = "ReadyPlay",
		Size = UDim2.fromOffset(160, 48),
		Kind = "primary",
		Icon = "play",
		Text = "Play",
		TextSize = 26,
		LayoutOrder = 2,
		ZIndex = 6,
		OnClick = function()
			self:readyChoice("play")
		end,
		Parent = panel
	})

	button.label.FontFace = font.display
	button.label.TextColor3 = Color3.new(1, 1, 1)
	outlineLabel(button)
	local button2 = Kit.button({
		Name = "ReadyStay",
		Size = UDim2.fromOffset(220, 48),
		Kind = "secondary",
		Text = "Stay in camp",
		TextSize = 24,
		LayoutOrder = 3,
		ZIndex = 6,
		OnClick = function()
			self:readyChoice("stay")
		end,
		Parent = panel
	})

	for _, v6 in {
		{ button, InputMode.PAD.talk },
		{ button2, InputMode.PAD.dash }
	} do
		Kit.keyBadge(nil, {
			Name = "PadKey",
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.fromOffset(24, 24),
			ZIndex = 20,
			Parent = v6[1].root
		}, v6[2], true)
	end

	self.ready = panel
	self.readyScale = Create("UIScale", { Parent = panel })
	self.readyOn = nil
end

function LobbyHud:placeReady()
	local ready = self.ready

	if ready then
		ready.Visible = self.readyOn ~= nil and self.mainRow.Visible
		ready.Position = UDim2.new(0.5, 0, 1, -(self.readyLift or v5))
	end
end

function LobbyHud:showReady(onPlay, onStay)
	local v6 = self.readyOn == nil
	self.readyOn = { onPlay = onPlay, onStay = onStay }
	self:placeReady()

	if v6 and self.ready.Visible then
		self.readyScale.Scale = 0.6
		Kit.tween(self.readyScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

function LobbyHud:hideReady()
	self.readyOn = nil
	self.ready.Visible = false
end

function LobbyHud:isReadyShown()
	return self.readyOn ~= nil and self.ready.Visible
end

function LobbyHud:readyChoice(p: string)
	local readyOn = self.readyOn

	if not readyOn then
		return
	end

	self:hideReady()
	local v6 = if p == "play" then readyOn.onPlay else readyOn.onStay

	if v6 then
		v6()
	end
end

function LobbyHud:readyBack(): boolean
	if not self:isReadyShown() then
		return false
	end

	self:readyChoice("stay")
	return true
end

function LobbyHud:setHintsHidden(hintsHidden: boolean)
	if self.hintsHidden == hintsHidden then
		return
	end

	self.hintsHidden = hintsHidden
	self:refreshHints()
end

function LobbyHud:placeActionButton(actionButton)
	self.actionButton = actionButton
	self:relayout()
end

function LobbyHud:setPartyMode(partyBlock: Vector2?, flag: boolean?)
	self.partyBlock = partyBlock
	self.partyHideMoney = partyBlock ~= nil and flag == true
	local mainRow = self.mainRow
	mainRow.Visible = partyBlock == nil and not self.rowCovered
	self:refreshHints()
	self:relayout()
end

function LobbyHud.toastBottom(data, p: number?)
	local v6 = data.mainRow.AbsoluteSize.Y / 68

	if data.partyBlock and v6 > 0 then
		return (p or data.partyBlock.Y) / v6 + 12
	end

	if data.mainRow.Visible then
		return 96 + (not data.padHint.Visible and 0 or LobbyHud.HINT_SPACE)
	end

	return 0
end

function LobbyHud:setRowCovered(rowCovered: boolean)
	if self.rowCovered == rowCovered then
		return
	end

	self.rowCovered = rowCovered
	local mainRow = self.mainRow
	mainRow.Visible = self.partyBlock == nil and not rowCovered
	self.money.root.Visible = not (rowCovered or self.moneyTucked)
	self:refreshHints()
end

function LobbyHud:relayout()
	local root = self.root
	local mainRow = self.mainRow
	local v6 = mainRow.AbsoluteSize.Y / 68

	if v6 <= 0 then
		return
	end

	local absoluteSize = root.AbsoluteSize
	local x, v7, above, v8

	if self.partyBlock then
		x = self.partyBlock.X
		v7 = self.partyBlock.Y
		above = v7 / v6 + 8
		v8 = above
	else
		x = mainRow.AbsoluteSize.X
		v7 = 84 * v6
		above = 96
		v8 = above + 34 + 8
	end

	local v9 = (absoluteSize.X - x) / 2
	local v10 = v9 + x
	local v11 = absoluteSize.Y - v7

	local v12 = 316 * v6
	local v13 = v9 - 8 * v6 < v12

	local moneyTucked = v13 and self.partyHideMoney == true

	if moneyTucked then
		v13 = false
	end

	if self.moneyTucked ~= moneyTucked then
		self.moneyTucked = moneyTucked
		self.money.root.Visible = not (self.rowCovered or moneyTucked)
	end

	local root2 = self.money.root
	local position

	if v13 then
		position = UDim2.new(0, 16, 1, -v8)
	else
		position = UDim2.new(0, 16, 1, -16)
	end

	root2.Position = position

	local v14 = absoluteSize.X - 120 * v6 < v10 + 8 * v6
	local emote = self.emote
	local position2

	if v14 then
		position2 = UDim2.new(1, -16, 1, -v8)
	else
		position2 = UDim2.new(1, -16, 1, -16)
	end

	emote.Position = position2

	local v15 = absoluteSize.Y / v6
	local v16 = v15 - (not v13 and 16 or v8) - 60 - 8
	local v17 = v16 - 16
	local count = #self.sideItems
	local sideGap = v17 < self.sideHeight and 6 or 10
	local v18 = count * 110 + math.max(count - 1, 0) * sideGap

	if self.sideGap ~= sideGap then
		self.sideGap = sideGap

		for k, sideItem in self.sideItems do
			local v19 = (k - 1) * (sideGap + 110)
			sideItem.button.Position = UDim2.fromOffset(0, v19)
			sideItem.label.Position = UDim2.fromOffset(-20, v19 + 84)
		end

		self.side.Size = UDim2.fromOffset(84, v18)
	end

	local v19 = math.min(v18, v17)
	local v20

	if self.touch then
		v20 = v19 / 2 + 16
	else
		v20 = math.clamp(v15 / 2, v19 / 2 + 16, v16 - v19 / 2)
	end

	self.sideScale.Scale = v19 / v18
	self.side.Position = UDim2.fromOffset(16, v20)

	self.rowLayout = {
		width = absoluteSize.X / v6,
		height = absoluteSize.Y / v6,
		left = v9 / v6,
		right = v10 / v6,
		top = v11 / v6,
		above = above
	}

	local actionButton = self.actionButton

	if actionButton then
		local liftAboveRow = self:liftAboveRow(Kit.ACTION_RIGHT, Kit.ACTION_BOTTOM, Kit.ACTION_SIZE)
		actionButton.Position = UDim2.new(1, -Kit.ACTION_RIGHT, 1, -liftAboveRow)
	end

	local v21 = (absoluteSize.X / v6 - 552) / 2
	local readyLift = v5

	if v13 and v21 < 324 then
		readyLift = math.max(readyLift, v8 + 60 + 8)
	end

	self.readyLift = readyLift
	self:placeReady()
end

function LobbyHud:liftAboveRow(p: number, p2: number, p3: number)
	local rowLayout = self.rowLayout

	if not rowLayout then
		return p2
	end

	local v6 = p3 / 2
	local v7 = rowLayout.width - p - v6
	local v8 = rowLayout.height - p2 - v6
	local v9 = math.clamp(v7, rowLayout.left, rowLayout.right)
	local v10 = math.clamp(v8, rowLayout.top, rowLayout.height)

	if (v7 - v9) ^ 2 + (v8 - v10) ^ 2 < (v6 + 6) ^ 2 then
		return (math.max(p2, rowLayout.above))
	end

	return p2
end

function LobbyHud:setProfile(profile)
	StarterDeal.setProfile(profile)
	self:refreshStarterDeal()
	self.money.label.Text = withCommas(profile.money or 0)

	if self.dotButton then
		Kit.redDot(self.dotButton, EventsWindow.hasReward(profile), 22)
	end

	if self.newsButton then
		Kit.redDot(self.newsButton, StoreWindow.hasNews(profile), 22)
	end

	self.profile = profile
	self:refreshGifts()

	if self.gunsButton then
		Kit.redDot(self.gunsButton.root, typeof(profile.newGuns) == "table" and next(profile.newGuns) ~= nil)
	end

	if self.upgradesButton then
		Kit.redDot(self.upgradesButton.root, UpgradeShop.firstReforge(profile) ~= nil)
	end

	if self.classesButton then
		local v6 = typeof(profile.newClasses) == "table" and next(profile.newClasses) ~= nil
		Kit.redDot(self.classesButton, v6 or ClassShop.masteryLearnable(profile), 22)
	end

	if self.petsButton then
		local total = 0

		for _, v6 in profile.pets and profile.pets.eggs or {} do
			total += v6
		end

		local v6 = false
		pcall(function()
			v6 = Pets.bookClaimable(profile.pets)
		end)
		Kit.redDot(self.petsButton, total > 0 or v6 == true, 22)
	end

	if self.countBadge then
		local owned = CratesWindow.owned(profile)
		self.countBadge.Visible = owned > 0
		self.countLabel.Text = owned > 99 and "99+" or tostring(owned)
	end
end

function LobbyHud:refreshGifts()
	if self.dotButton and self.profile then
		Kit.redDot(self.dotButton, EventsWindow.hasReward(self.profile), 22)
	end
end

local v6 = false

local v7 = nil
local v8 = false
local function dealRays()
	if v7 or v8 then
		return v7
	end

	local editable = PixelArt.newEditable(Vector2.new(42, 42), "StarterDealRays")

	if not editable then
		v8 = true
		return nil
	end

	local buf = buffer.create(7056)

	for i = 0, 41 do
		for j = 0, 41 do
			local v9 = j - 20.5
			local v10 = i - 20.5
			local v11 = math.sqrt(v9 * v9 + v10 * v10)
			local v12 = 0

			if v11 <= 20.5 then
				local v13 = math.atan2(v10, v9) % 0.4487989505128276 < 0.15259164317436139
				local v14 = 1 - v11 / 20.5

				if v13 then
					v12 = math.floor((v14 * 0.6 + 0.35) * 4) / 4
				end

				if v11 < 6.1499999999999995 then
					v12 = math.max(v12, 0.5)
				end
			end

			local v13 = (i * 42 + j) * 4
			buffer.writeu8(buf, v13, 255)
			buffer.writeu8(buf, v13 + 1, v11 < 6.1499999999999995 and 236 or 214)
			buffer.writeu8(buf, v13 + 2, v11 < 6.1499999999999995 and 150 or 74)
			buffer.writeu8(buf, v13 + 3, (math.round(v12 * 255)))
		end
	end

	editable:WritePixelsBuffer(Vector2.zero, Vector2.new(42, 42), buf)
	v7 = editable
	return editable
end

local function dealSparkle(parent, p: number, color4: Color3)
	if PixelUi.sprite("fx_deal_sparkle") then
		return PixelUi.image("fx_deal_sparkle", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(p, p),
			ImageColor3 = color4,
			ZIndex = 3,
			Parent = parent
		})
	end

	local v9 = math.max(2, ((math.round)(p / 5)))
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(v9 * 5, v9 * 5),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent
	})

	Create("Frame", {
		Position = UDim2.fromOffset(v9 * 2, 0),
		Size = UDim2.fromOffset(v9, v9 * 5),
		BackgroundColor3 = color4,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = parent2
	})

	Create("Frame", {
		Position = UDim2.fromOffset(0, v9 * 2),
		Size = UDim2.fromOffset(v9 * 5, v9),
		BackgroundColor3 = color4,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = parent2
	})

	Create("Frame", {
		Position = UDim2.fromOffset(v9 * 2, v9 * 2),
		Size = UDim2.fromOffset(v9, v9),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent2
	})

	return parent2
end

function LobbyHud:createStarterDeal(parent, lobbyView, p)
	local v9 = Create("Frame", {
		Name = "StarterDeal",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -24, 0.5, -10),
		Size = UDim2.fromOffset(128, 150),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	})

	local v10 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = v9
	})
	local pop = Create("UIScale", { Parent = v10 })

	local rays = Create("ImageLabel", {
		Name = "Rays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(64, 70),
		Size = UDim2.fromOffset(168, 168),
		BackgroundTransparency = 1,
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ImageTransparency = 0.05,
		ZIndex = 1,
		Parent = v10
	})

	if not (PixelUi.sprite("fx_deal_rays") and PixelUi.art(rays, "fx_deal_rays")) then
		local v11 = dealRays()

		if v11 then
			rays.ImageContent = Content.fromObject(v11)
		else
			rays.Visible = false
		end
	end

	local parent2 = Create("TextButton", {
		Name = "StarterDealButton",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(64, 70),
		Size = UDim2.fromOffset(108, 108),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 2,
		Parent = v10
	})

	local create = Create("UIScale", { Parent = parent2 })
	Kit.snapIcon(Kit.icon("starterPack", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(84, 84),
		ZIndex = 2,
		Parent = parent2
	}))

	parent2.MouseEnter:Connect(function()
		Kit.tween(create, 0.12, { Scale = 1.08 })
	end)
	parent2.MouseLeave:Connect(function()
		Kit.tween(create, 0.12, { Scale = 1 })
	end)
	parent2.Activated:Connect(function()
		Sounds.play("UIClick")
		Purchases.log("Open", "StarterDeal")
		p.openMenu("StarterDeal")
	end)

	local timer = {
		Name = "Timer",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(64, 20),
		Size = 0,
		BackgroundColor3 = 0,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = 0
	}
	local size

	if Kit.isTouch() then
		size = UDim2.fromOffset(118, 40)
	else
		size = UDim2.fromOffset(96, 30)
	end

	timer.Size = size
	timer.BackgroundColor3 = Color3.fromRGB(227, 38, 58)

	timer.Parent = v10
	local v11 = Create("Frame", timer, {
		Create("UIStroke", {
			Color = Color3.fromRGB(20, 16, 28),
			Thickness = 2.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	local label = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "",
		TextSize = Kit.isTouch() and 30 or 22,
		Fit = Kit.isTouch() and 20 or 15,
		Outline = 2,
		ZIndex = 7,
		Parent = v11
	})

	local timerScale = Create("UIScale", { Parent = v11 })

	local parent3 = Create("Frame", {
		Name = "Ribbon",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(64, 106),
		Size = UDim2.fromOffset(146, 28),
		BackgroundColor3 = Color3.fromRGB(123, 44, 196),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = v10
	})

	Create("UIStroke", {
		Color = Color3.fromRGB(20, 16, 28),
		Thickness = 2.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent3
	})

	Create("Frame", {
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 0, 5),
		BackgroundColor3 = Color3.fromRGB(166, 91, 234),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = parent3
	})

	for _, v12 in { -1, 1 } do
		Create("Frame", {
			AnchorPoint = Vector2.new(v12 < 0 and 1 or 0, 0),
			Position = UDim2.new(v12 < 0 and 0 or 1, v12 * -2, 0, 8),
			Size = UDim2.fromOffset(12, 26),
			BackgroundColor3 = Color3.fromRGB(84, 28, 140),
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = parent3
		}, { Create("UIStroke", {
				Color = Color3.fromRGB(20, 16, 28),
				Thickness = 2.5,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })
	end

	local label2 = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "STARTER DEAL",
		TextSize = Kit.touchSize(18, 20),
		Fit = 12,
		TextColor3 = Color3.fromRGB(255, 226, 122),
		Outline = 2,
		ZIndex = 6,
		Parent = parent3
	})

	local v12 = {
		{ -0.42, -0.28 },
		{ 0.44, -0.4 },
		{ 0.48, 0.16 },
		{ -0.44, 0.26 }
	}
	local sparkles = {}

	for i = 1, LowEnd.low() and 2 or #v12 do
		local v13 = v12[i]
		local v14

		if i % 2 == 0 then
			v14 = Color3.fromRGB(255, 243, 176)
		else
			v14 = Color3.new(1, 1, 1)
		end

		local v15 = dealSparkle(v10, 14, v14)

		v15.Position = UDim2.fromOffset(64 + v13[1] * 168, 70 + v13[2] * 168)
		table.insert(sparkles, {
			gui = v15,
			phase = i * 0.37,
			scale = Create("UIScale", { Parent = v15 })
		})
	end

	self.deal = {
		holder = v9,
		float = v10,
		timer = label,
		pill = v11,
		timerScale = timerScale,
		label = label2,
		rays = rays,
		sparkles = sparkles,
		offered = false,
		pop = pop,
		lobbyView = lobbyView
	}

	Kit.addOverlayHole(v9)
	local total = 0
	local total2 = 0
	local total3 = 0
	local count = 0
	table.insert(lobbyView.connections, RunService.Heartbeat:Connect(function(dt: number)
		total += dt
		total2 += dt

		if v9.Visible then
			local v13 = math.round(math.sin(total * 3.141592653589793) * 3)

			if v10.Position.Y.Offset ~= v13 then
				v10.Position = UDim2.fromOffset(0, v13)
			end

			total3 += dt

			if total3 >= 0.1 then
				total3 = 0
				rays.Rotation = (rays.Rotation + 3) % 360
			end

			for _, sparkle in self.deal.sparkles do
				local scale = math.floor(((math.sin((total + sparkle.phase) * 2.4) + 1) / 2 * 0.85 + 0.25) * 4 + 0.5) / 4

				if sparkle.scale.Scale ~= scale then
					sparkle.scale.Scale = scale
				end
			end

			local scale = not (StarterDeal.left() < 300) and 1 or (math.sin(total * 5) + 1) * 0.06 / 2 + 1

			if math.abs(timerScale.Scale - scale) > 0.005 then
				timerScale.Scale = scale
			end
		end

		if total2 >= 0.25 then
			total2 = 0
			self:refreshStarterDeal()
			count += 1

			if count >= 20 then
				count = 0
				self:refreshGifts()
			end
		end
	end))
end

function LobbyHud:dealBurst()
	local deal = self.deal
	Sounds.play("Purchase", 0.55, 1.15)
	local v9 = LowEnd.low() and 4 or 8

	for i = 1, v9 do
		local v10 = (i - 1) / v9 * 3.141592653589793 * 2 + 0.3

		local float = deal.float
		local v11 = i % 2 == 0 and 21 or 14
		local v12

		if i % 2 == 0 then
			v12 = Color3.fromRGB(255, 226, 122)
		else
			v12 = Color3.new(1, 1, 1)
		end

		local image = dealSparkle(float, v11, v12)

		image.Position = UDim2.fromOffset(64, 70)
		image.ZIndex = 7

		Kit.tween(image, 0.55, {
			Position = UDim2.fromOffset(math.cos(v10) * 92.4 + 64, math.sin(v10) * 92.4 + 70)
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		task.delay(0.55, function()
			local frames = PixelUi.frames("fx_deal_sparkle")

			if image:IsA("ImageLabel") and frames >= 3 then
				PixelUi.art(image, "fx_deal_sparkle", nil, 2)
				task.wait(0.08)
				PixelUi.art(image, "fx_deal_sparkle", nil, 3)
				task.wait(0.08)
			else
				local create = Create("UIScale", { Scale = 0.66, Parent = image })
				task.wait(0.08)
				create.Scale = 0.33
				task.wait(0.08)
			end

			image:Destroy()
		end)
	end
end

function LobbyHud:refreshStarterDeal()
	local deal = self.deal

	if not deal then
		return
	end

	local active = StarterDeal.active()

	if active and not deal.holder.Visible then
		deal.holder.Visible = true
		deal.leaving = false
		Kit.popIn(deal.pop)

		if not v6 then
			v6 = true
			self:dealBurst()
		end
	elseif not active and deal.holder.Visible and not deal.leaving then
		deal.leaving = true
		Kit.tween(deal.pop, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.27, function()
			if deal.leaving then
				deal.holder.Visible = false
				deal.pop.Scale = 1
			end
		end)
	end

	if not active then
		return
	end

	self:placeStarterDeal()

	if not deal.offered then
		deal.offered = true
		Purchases.log("Offer", "StarterDeal")
	end

	local text = StarterDeal.text()

	if deal.timer.Text ~= text then
		deal.timer.Text = text
	end
end

function LobbyHud:placeStarterDeal()
	local deal = self.deal
	local parent = deal.holder.Parent

	if not parent then
		return
	end

	local absolutePosition = parent.AbsolutePosition
	local absoluteSize = parent.AbsoluteSize
	local v9 = deal.holder.AbsoluteSize.Y / 150

	if v9 <= 0 then
		return
	end

	local v10 = 128 * v9
	local v11 = 150 * v9

	local v12 = absoluteSize.Y * 0.5 - 10 * v9
	local v13 = absoluteSize.X - 24 * v9 - v10
	local firstSteps = deal.lobbyView and deal.lobbyView.firstSteps
	local v14 = {}

	if firstSteps then
		for _, v15 in {
			firstSteps.panel,
			firstSteps.showTab and firstSteps.showTab.root,
			firstSteps.hideButton and firstSteps.hideButton.root
		} do
			if not (v15 and v15.Visible and v15:IsDescendantOf(parent)) then
				continue
			end

			local v16 = v15.AbsolutePosition - absolutePosition
			table.insert(v14, {
				x0 = v16.X,
				y0 = v16.Y,
				x1 = v16.X + v15.AbsoluteSize.X,
				y1 = v16.Y + v15.AbsoluteSize.Y
			})
		end
	end

	local v15 = 14 * v9

	local v16 = absoluteSize.Y - 120 * v9
	local v17 = v12 - v11 / 2

	for _, v18 in v14 do
		if not (v13 < v18.x1 and v13 + v10 > v18.x0 and v17 < v18.y1 + v15 and v17 + v11 > v18.y0 - v15) then
			continue
		end

		if v18.y1 + v15 + v11 <= v16 then
			v17 = v18.y1 + v15
		else
			v13 = v18.x0 - v15 - v10
		end
	end

	local udim = UDim2.fromOffset(math.round((v13 + v10) / v9), (math.round((v17 + v11 / 2) / v9)))

	if deal.holder.AnchorPoint ~= Vector2.new(1, 0.5) then
		deal.holder.AnchorPoint = Vector2.new(1, 0.5)
	end

	if deal.holder.Position ~= udim then
		deal.holder.Position = udim
	end
end

function LobbyHud.destroy(_) end

return LobbyHud