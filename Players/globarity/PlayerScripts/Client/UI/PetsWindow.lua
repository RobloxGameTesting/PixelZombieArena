local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Look = require(script.Parent.Parent.Look)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PetArt = require(script.Parent.PetArt)
local PetBook = require(script.Parent.PetBook)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(255, 213, 74)
local color4 = Color3.fromRGB(255, 120, 120)
local vector2 = Vector2.new(1200, 680)
local v = vector2.Y - 56

local textWrapped = Kit.isTouch()
local function T(p: number) -- 1 equivalent call inferred from this helper
	if textWrapped then
		return (math.floor(p * 1.3 + 0.5))
	end

	return p
end

local function S(p: number)
	if not textWrapped then
		return p
	end

	p = T(p) -- inferred equivalent call
	return (math.max(p, 27))
end

local PetsWindow = {}
PetsWindow.__index = PetsWindow

local function plate(p: string, instance, color5: Color3?)
	local button = Create(instance.ClassName or "Frame", {
		Name = instance.Name,
		Position = instance.Position,
		Size = instance.Size,
		LayoutOrder = instance.LayoutOrder,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = instance.ZIndex or 1,
		Parent = instance.Parent
	})

	if button:IsA("TextButton") then
		button.Text = ""
		button.AutoButtonColor = false
	end

	local v2 = color5 or color2

	if PixelUi.on() then
		local image = PixelUi.image
		local v3 = p == "inset" and "ui_inset" or "ui_card"
		local v4 = { Size = UDim2.fromScale(1, 1), ImageColor3 = 0, ZIndex = 0, Parent = 0 }
		local imageColor

		if color5 then
			imageColor = color2:Lerp(v2, 0.3)
		else
			imageColor = color2
		end

		v4.ImageColor3 = imageColor

		v4.Parent = button
		image(v3, v4)

		if color5 then
			PixelUi.image("ui_card_edge", {
				Name = "Edge",
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = v2,
				ZIndex = 0,
				Parent = button
			})
			return button
		end
	else
		button.BackgroundTransparency = 0
		local backgroundColor

		if p == "inset" then
			backgroundColor = color.header
		else
			backgroundColor = color.panel:Lerp(v2, 0.25)
		end

		button.BackgroundColor3 = backgroundColor

		if not color5 then
			v2 = color.panelEdge
		end

		Create("UIStroke", {
			Name = "Edge",
			Color = v2,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = button
		})
	end

	return button
end

local function gradeName(p, p2: number) -- 5 equivalent calls inferred from this helper
	if p2 > 0 then
		return `{Pets.gradeNames[p2]} {p.name}`
	end

	return p.name
end

local function totalOf(p) -- 5 equivalent calls inferred from this helper
	local total = 0

	for i = 0, Pets.maxGrade do
		total += Pets.countOf(p, i)
	end

	return total
end

local function listed(data, p, p2: number?)
	if data.event then
		return Pets.eventShown(data, totalOf(p[data.id]) > 0) -- inferred equivalent call
	else
		if not data.season then
			return true
		end

		local v2 = true

		if not (totalOf(p[data.id]) > 0) then -- inferred equivalent call
			return data.season == p2
		end

		return v2
	end
end

function PetsWindow.new(p, lobbyView)
	textWrapped = Kit.isTouch()
	local object = setmetatable({}, PetsWindow)
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.request = Net.get("Request")
	object.time = 0
	object.cells = {}
	object.selected = nil
	object.shop = ShopParts.window(p, {
		Name = "Pets",
		Title = "My Pets",
		Icon = Kit.hasIcon("pets") and "pets" or "emoteLove",
		Size = vector2,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	object.body = object.shop.body
	object:createPreview()
	object:createInfo()
	object:createGrid()
	object:createNest()
	object:createMergeAll()
	object:createRelease()
	object:createExtras()
	object:createTabs()
	return object
end

local v2 = { "Stage", "Info", "Grid", "Nest" }
function PetsWindow:createTabs()
	self.book = PetBook.new(self.body, Vector2.new(vector2.X, v), self)
	self.tab = "pets"
	local header = self.shop.window.header
	local v3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset((textWrapped and 221 or 170) * 2 + 10, header.Size.Y.Offset - 10),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = header
	})

	self.tabRow = v3
	self.tabButtons = {}

	for k, v4 in {
		{ id = "pets", text = "PETS" },
		{ id = "book", text = "BOOK" }
	} do
		local button = Kit.button({
			Position = UDim2.fromOffset((k - 1) * ((textWrapped and 221 or 170) + 10), 0),
			Size = UDim2.fromOffset(textWrapped and 221 or 170, header.Size.Y.Offset - 10),
			Kind = "secondary",
			Text = v4.text,
			TextSize = textWrapped and 26 or 20,
			ZIndex = 6,
			OnClick = function()
				self:setTab(v4.id)
			end,
			Parent = v3
		})

		button.label.FontFace = font.display
		self.tabButtons[v4.id] = button
	end
end

function PetsWindow:setTab(p: string)
	local visible = #Pets.bookPages() > 0
	local tab = p == "book" and not visible and "pets" or p

	if tab ~= self.tab then
		Sounds.play("UIClick")
	end

	self.tab = tab
	self.tabRow.Visible = visible

	for k, tabButton in self.tabButtons do
		tabButton.setKind(k == tab and "accent" or "secondary")
	end

	Kit.redDot(self.tabButtons.book.root, PetBook.hasReward(self.profile), 18)

	for _, childName in v2 do
		local child = self.body:FindFirstChild(childName)

		if child then
			child.Visible = tab == "pets"
		end
	end

	self.book:show(tab == "book")
end

function PetsWindow:createPreview()
	local v3 = plate("inset", {
		Name = "Stage",
		Position = UDim2.fromOffset(20, 20),
		Size = UDim2.fromOffset(400, 300),
		Parent = self.body
	})

	v3.ClipsDescendants = true
	Kit.stand(v3, UDim.new(0.5, 0), UDim.new(1, -24), 260, Color3.fromRGB(255, 220, 140))
	local create = Create("Frame", {
		Position = UDim2.new(0.5, -60, 1, -24),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = v3
	})

	self.character = CharacterArt.ui(create, Look.get(), CharacterArt.pixel() and 284 or 226)

	self.pet = PetArt.figure({
		AnchorPoint = Vector2.new(0.5, 11 / 12),
		Position = UDim2.new(0.5, 90, 1, -24),
		Size = 120,
		ZIndex = 3,
		Parent = v3
	})

	local character = self.character

	if character.rootScale then
		local function place(scale: number)
			self.pet.fit(scale)
			create.Position = UDim2.new(0.5, -math.round(scale * 13), 1, -24)
			self.pet.holder.Position = UDim2.new(0.5, math.round(scale * 13), 1, -24)
		end
		character.onFit = place
		place(character.rootScale.Scale)
	end

	self.equippedTag = Kit.label({
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(200, textWrapped and 36 or 28),
		FontFace = font.heavy,
		Text = "✔ With you",
		TextSize = not textWrapped and 19 or math.max(textWrapped and 25 or 19, 27),
		TextColor3 = color.guide,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
		ZIndex = 4,
		Parent = v3
	})

	self.stage = v3
end

function PetsWindow:createInfo()
	local v3 = v - 20 - 336
	local v4 = plate("card", {
		Name = "Info",
		Position = UDim2.fromOffset(20, 336),
		Size = UDim2.fromOffset(400, v3),
		Parent = self.body
	})

	self.infoName = Kit.label({
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.fromOffset(364, textWrapped and 47 or 36),
		FontFace = font.display,
		Text = "",
		TextSize = textWrapped and 36 or 28,
		Fit = 18,
		Outline = 2.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = v4
	})
	local v5 = (textWrapped and 47 or 36) + 12 + 6

	self.tierChip = Create("Frame", {
		Position = UDim2.fromOffset(18, v5),
		Size = UDim2.fromOffset(0, (not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27)) + 8),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v4
	}, {
		Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
	})
	self.tierLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27),
		TextColor3 = color.textDark,
		ZIndex = 3,
		Parent = self.tierChip
	})
	local v6 = v5 + (not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27)) + 16
	local v7

	if textWrapped then
		v7 = (not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27)) * 2 + 2
	else
		v7 = (not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27)) + 6
	end

	local label = Kit.label
	local v8 = {
		Position = UDim2.fromOffset(18, v6),
		Size = UDim2.fromOffset(364, v7),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27),
		Fit = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		TextWrapped = textWrapped,
		TextYAlignment = 0,
		TextColor3 = 0,
		TextXAlignment = 0,
		ZIndex = 2,
		Parent = 0
	}
	local textYAlignment

	if textWrapped then
		textYAlignment = Enum.TextYAlignment.Top
	else
		textYAlignment = Enum.TextYAlignment.Center
	end

	v8.TextYAlignment = textYAlignment
	v8.TextColor3 = Color3.fromRGB(232, 224, 248)
	v8.TextXAlignment = Enum.TextXAlignment.Left

	v8.Parent = v4
	self.powerLabel = label(v8)

	local twoY = v6 + v7
	local v9 = v3 - (textWrapped and 12 or 18) - 56 - 6 - twoY
	self.skillSpots = {
		oneY = v6 + (not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27)) + 6,
		twoY = twoY,
		bottom = twoY + v9
	}

	if textWrapped then
		self.powerLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
			self:placeSkill()
		end)
	end

	self.skillLabel = Kit.label({
		Position = UDim2.fromOffset(18, twoY),
		Size = UDim2.fromOffset(364, v9),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
		Fit = not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27),
		TextWrapped = true,
		TextColor3 = Color3.fromRGB(224, 200, 255),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 2,
		Parent = v4
	})
	local v10 = textWrapped and 44 or 40
	local v11 = textWrapped and 299 or 230
	self.lookOn = Kit.button({
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(v11, v10),
		Kind = "gold",
		Text = "Gold look: ON",
		TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
		ZIndex = 5,
		OnClick = function()
			self:setLook(false)
		end,
		Parent = self.stage
	})
	self.lookOff = Kit.button({
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(v11, v10),
		Kind = "secondary",
		Text = "Gold look: OFF",
		TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
		ZIndex = 5,
		OnClick = function()
			self:setLook(true)
		end,
		Parent = self.stage
	})

	local v12 = v3 - (textWrapped and 12 or 18) - 56
	self.equipButton = Kit.button({
		Position = UDim2.fromOffset(18, v12),
		Size = UDim2.fromOffset(144, 56),
		Kind = "primary",
		Text = "Equip",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 3,
		OnClick = function()
			self:equip()
		end,
		Parent = v4
	})

	self.equipButton.label.FontFace = font.display
	self.equipButton.face.SelectionOrder = -1
	self.mergeButton = Kit.button({
		Position = UDim2.fromOffset(172, v12),
		Size = UDim2.fromOffset(144, 56),
		Kind = "purple",
		Text = `Merge {Pets.mergeCount}`,
		TextSize = textWrapped and 29 or 22,
		ZIndex = 3,
		OnClick = function()
			self:merge()
		end,
		Parent = v4
	})

	self.mergeButton.label.FontFace = font.display

	local icon = Kit.hasIcon("trash")
	local function trashButton(kind: string)
		local button = Kit.button({
			Position = UDim2.fromOffset(326, v12),
			Size = UDim2.fromOffset(56, 56),
			Kind = kind,
			Text = "",
			Icon = kind == "danger" and Kit.hasIcon("trashWhite") and "trashWhite" or icon and "trash" or nil,
			IconSize = 30,
			ZIndex = 3,
			OnClick = function()
				self:openRelease()
			end,
			Parent = v4
		})

		if icon then
			return button
		end

		local face = button.face
		local zIndex = face.ZIndex + 2

		for _, v13 in {
			{ 0.5, 0.26, 26, 4 },
			{ 0.5, 0.2, 10, 3 },
			{ 0.5, 0.58, 20, 22 }
		} do
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(v13[1], v13[2]),
				Size = UDim2.fromOffset(v13[3], v13[4]),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				ZIndex = zIndex,
				Parent = face
			}, { Create("UIStroke", { Color = color.panelEdge, Thickness = 1.5 }) })
		end

		return button
	end

	self.releaseButton = trashButton("danger")
	self.releaseButtonDim = trashButton("secondary")
	local icon2 = self.releaseButtonDim.icon

	if icon2 and icon2:IsA("ImageLabel") then
		icon2.ImageTransparency = 0.55
	end

	self.emptyInfo = Kit.label({
		Position = UDim2.fromOffset(18, 20),
		Size = UDim2.fromOffset(364, v3 - 40),
		FontFace = font.heavy,
		Text = "No pets yet!\nHatch an egg at the nest to get your first buddy.",
		TextSize = not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27),
		Fit = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		TextWrapped = true,
		Visible = false,
		ZIndex = 2,
		Parent = v4
	})

	self.info = v4
end

function PetsWindow:createGrid()
	local v3 = vector2.X - 20 - 436
	local v4 = v - 40 - 74 - 16
	local parent = plate("inset", {
		Name = "Grid",
		Position = UDim2.fromOffset(436, 20),
		Size = UDim2.fromOffset(v3, v4),
		Parent = self.body
	})
	local v5 = textWrapped and 72 or 42
	local v6 = textWrapped and 273 or 210
	local v7 = textWrapped and 182 or 140
	local v8 = v3 - 58 - v6 - v7
	local v9 = not textWrapped and (textWrapped and 153 or 118) or v8
	local label = Kit.label
	local v10 = {
		Position = UDim2.fromOffset(16, 6),
		Size = 0,
		FontFace = 0,
		Text = "MY PETS",
		TextSize = 0,
		Fit = 16,
		TextColor3 = 0,
		Outline = 2,
		TextXAlignment = 0,
		ZIndex = 2,
		Parent = 0
	}
	local v11

	if textWrapped then
		v11 = (textWrapped and 29 or 22) + 4
	else
		v11 = v5 - 8
	end

	v10.Size = UDim2.fromOffset(v9, v11)
	v10.FontFace = font.display

	v10.TextSize = textWrapped and 29 or 22

	v10.TextColor3 = color3

	v10.TextXAlignment = Enum.TextXAlignment.Left

	v10.Parent = parent
	self.gridTitle = label(v10)

	local label2 = Kit.label
	local position

	if textWrapped then
		position = UDim2.fromOffset(16, (textWrapped and 29 or 22) + 6 + 4)
	else
		position = UDim2.fromOffset(16 + v9 + 8, 6)
	end

	if not textWrapped then
		v8 = v8 - v9 - 8
	end

	local v12

	if textWrapped then
		v12 = (not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)) + 4
	else
		v12 = v5 - 8
	end

	self.foundLabel = label2({
		Position = position,
		Size = UDim2.fromOffset(v8, v12),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		TextColor3 = Color3.fromRGB(168, 160, 192),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = parent
	})
	self.mergeAllButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 6),
		Size = UDim2.fromOffset(v6, v5 - 8),
		Kind = "accent",
		Text = "Merge All",
		TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27),
		ZIndex = 3,
		OnClick = function()
			self:openMergeAll()
		end,
		Parent = parent
	})

	self.mergeAllButton.label.FontFace = font.display
	self.extrasButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14 - v6 - 10, 0, 6),
		Size = UDim2.fromOffset(v7, v5 - 8),
		Kind = "secondary",
		Icon = Kit.hasIcon("trash") and "trash" or nil,
		IconSize = 26,
		Text = "Extras",
		TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
		ZIndex = 3,
		OnClick = function()
			self:openExtras()
		end,
		Parent = parent
	})

	local cellW = math.floor((v3 - 24 - 12 - 40) / 5)
	self.cellW = cellW
	self.grid = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(12, v5 + 4),
		Size = UDim2.new(1, -24, 1, -(v5 + 12)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = color.textDim,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 2,
		Parent = parent
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.fromOffset(cellW, textWrapped and 161 or 124),
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6)
		})
	})

	self.emptyGrid = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
		Parent = parent
	})

	PetArt.egg("Camp", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(96, 96),
		ZIndex = 3,
		Parent = self.emptyGrid
	})
	Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, 12),
		Size = UDim2.new(1, -40, 0, (not textWrapped and 22 or math.max(textWrapped and 29 or 22, 27)) + 8),
		FontFace = font.display,
		Text = "No pets yet! Hatch an egg at the Nest.",
		TextSize = not textWrapped and 22 or math.max(textWrapped and 29 or 22, 27),
		Fit = not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27),
		Outline = 2,
		ZIndex = 3,
		Parent = self.emptyGrid
	})
end

function PetsWindow:createNest()
	local v3 = vector2.X - 20 - 436
	local parent = plate("card", {
		Name = "Nest",
		Position = UDim2.fromOffset(436, v - 20 - 74),
		Size = UDim2.fromOffset(v3, 74),
		Parent = self.body
	})

	PetArt.egg("Camp", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(54, 54),
		ZIndex = 2,
		Parent = parent
	})

	self.nestTitle = Kit.label({
		Position = UDim2.fromOffset(80, 10),
		Size = UDim2.fromOffset(v3 - 80 - 250, 30),
		FontFace = font.display,
		Text = "Hatch eggs to get new pets",
		TextSize = textWrapped and 30 or 23,
		Fit = 16,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = parent
	})
	self.nestNote = Kit.label({
		Position = UDim2.fromOffset(80, 40),
		Size = UDim2.fromOffset(v3 - 80 - 250, (not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27)) + 2),
		FontFace = font.bold,
		Text = "Or visit the Egg Nest in camp",
		TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
		Fit = not textWrapped and 13 or math.max(textWrapped and 17 or 13, 27),
		TextColor3 = Color3.fromRGB(200, 192, 216),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = parent
	})

	self.nestButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(220, 52),
		Kind = "primary",
		Text = "Hatch Eggs  ›",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 3,
		OnClick = function()
			self:openEggs()
		end,
		Parent = parent
	})

	self.nestButton.label.FontFace = font.display
end

local v3 = vector2.Y - 40
local function modalList(modal)
	return (Create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 14),
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Color3.fromRGB(150, 146, 180),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 43,
		Parent = modal.content
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 16)
		})
	}))
end

local function fitList(list, p: number, p2: number) -- 2 equivalent calls inferred from this helper
	local v4 = math.min(p + 8, v3 - p2)
	list.Size = UDim2.new(1, 0, 0, v4)
	list.CanvasPosition = Vector2.zero
	return v4
end

function PetsWindow:createModal(name: string, width: number)
	local v4 = Create("TextButton", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		Visible = false,
		ZIndex = 40,
		Parent = self.shop.window.root
	})

	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, 300),
		BackgroundTransparency = 0,
		Edge = 3,
		Active = true,
		ZIndex = 41,
		Parent = v4
	})

	local modal = { cover = v4, panel = panel, width = width }
	modal.scale = Create("UIScale", { Parent = panel })
	modal.title = Kit.label({
		Position = UDim2.fromOffset(20, 12),
		Size = UDim2.new(1, -90, 0, 40),
		FontFace = font.display,
		Text = "",
		TextSize = 30,
		Outline = 2.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 42,
		Parent = panel
	})

	local button = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(42, 42),
		Kind = "danger",
		Text = "X",
		TextSize = 30,
		ZIndex = 43,
		OnClick = function()
			modal.hide()
		end,
		Parent = panel
	})

	button.face.SelectionOrder = 100
	modal.content = Create("Frame", {
		Position = UDim2.fromOffset(16, 62),
		Size = UDim2.new(1, -32, 1, -78),
		BackgroundTransparency = 1,
		ZIndex = 42,
		Parent = panel
	})

	function modal.show(p: number)
		panel.Size = UDim2.fromOffset(width, p)
		v4.Visible = true
		Kit.popIn(modal.scale)
	end
	function modal.hide()
		v4.Visible = false
	end
	v4.Activated:Connect(modal.hide)
	local disconnect = Gamepad.register(panel, { priority = 18, back = modal.hide })
	table.insert(self.lobbyView.connections, { Disconnect = disconnect })
	return modal
end

function PetsWindow:createMergeAll()
	local modal = self:createModal("MergeAll", 640)
	modal.title.Text = "Merge All"
	modal.question = Kit.label({
		Size = UDim2.new(1, 0, 0, (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 8),
		FontFace = font.heavy,
		Text = "Merge every set of 3 into a better pet?",
		TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27),
		Fit = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		TextColor3 = Color3.fromRGB(232, 224, 248),
		ZIndex = 43,
		Parent = modal.content
	})

	modal.list = modalList(modal)
	modal.note = Kit.label({
		Size = UDim2.new(1, 0, 0, (not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)) + 8),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		TextColor3 = color.guide,
		ZIndex = 43,
		Parent = modal.content
	})

	modal.cancel = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(200, 56),
		Kind = "secondary",
		Text = "Cancel",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 43,
		OnClick = function()
			modal.hide()
		end,
		Parent = modal.content
	})

	modal.confirm = Kit.button({
		Size = UDim2.fromOffset(200, 56),
		Kind = "accent",
		Text = "Merge All",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 43,
		OnClick = function()
			modal.hide()
			self.pendingMergeAll = true
			self.request:FireServer("PetMergeAll")
		end,
		Parent = modal.content
	})

	modal.confirm.face.SelectionOrder = -1
	modal.list.SelectionOrder = 10
	self.mergeAllModal = modal
end

local function resultChip(parent, i: number, p: number, count: number)
	local parent2 = Create("Frame", {
		LayoutOrder = count,
		Size = UDim2.fromOffset(0, (not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27)) + 8),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 44,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local label = Kit.label
	local v4 = {
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, (not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27)) + 8),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = 0,
		TextSize = 0,
		Outline = 2,
		ZIndex = 45,
		Parent = 0
	}
	local text

	if i > 0 then
		text = `{Pets.gradeNames[i]} x{p}`
	else
		text = `x{p}`
	end

	v4.Text = text
	v4.TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27)

	v4.Parent = parent2
	local v5 = label(v4)

	PetArt.paintGrade(v5, i)
	return parent2, v5
end

function PetsWindow:openMergeAll()
	local petsData, v4 = self:petsData()
	local mergeAllPlan, v5 = Pets.mergeAllPlan(petsData)

	if #mergeAllPlan == 0 then
		return
	end

	local mergeAllModal = self.mergeAllModal

	for _, guiObject in mergeAllModal.list:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local v6 = math.max(56, (not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27)) + 26)
	local count = 0

	for _, item in Pets.list do
		local v7 = petsData[item.id]
		local v8 = v5[item.id]
		local v9 = nil
		local v10 = {}

		for i = 0, Pets.maxGrade - 1 do
			local count2 = Pets.countOf(v7, i)

			if not (Pets.countOf(v8, i) < count2) then
				continue
			end

			v9 = v9 or i
			local v11

			if i == 0 then
				v11 = `x{count2}`
			else
				v11 = `{Pets.gradeNames[i]} x{count2}`
			end

			table.insert(v10, v11)
		end

		if not v9 then
			continue
		end

		count += 1
		local parent = plate(
			"card",
			{
				LayoutOrder = count,
				Size = UDim2.new(1, 0, 0, v6),
				ZIndex = 43,
				Parent = mergeAllModal.list
			},
			Color3.fromRGB(150, 146, 180)
		)
		local figure = PetArt.figure({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = 44,
			ZIndex = 44,
			Parent = parent
		})

		figure.set(item.id, v9, false, self:plainLook(item.id))
		figure.still()
		Kit.label({
			Position = UDim2.fromOffset(64, 0),
			Size = UDim2.new(0, 191, 1, 0),
			FontFace = font.heavy,
			Text = `{item.name} {table.concat(v10, " + ")}`,
			TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
			Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
			TextWrapped = true,
			Outline = 1.5,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 44,
			Parent = parent
		})

		Kit.label({
			Position = UDim2.fromOffset(255, 0),
			Size = UDim2.new(0, 30, 1, 0),
			FontFace = font.display,
			Text = "→",
			TextSize = textWrapped and 29 or 22,
			TextColor3 = color3,
			Outline = 2,
			ZIndex = 44,
			Parent = parent
		})

		local parent2 = Create("Frame", {
			Position = UDim2.fromOffset(291, 0),
			Size = UDim2.new(1, -299, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 44,
			Parent = parent
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })
		local count2 = 0

		for i = Pets.maxGrade, 1, -1 do
			local v11 = Pets.countOf(v8, i) - Pets.countOf(v7, i)

			if not (v11 > 0) then
				continue
			end

			count2 += 1
			resultChip(parent2, i, v11, count2)
		end
	end

	local text = ""

	if v4 then
		local v7 = Pets.gradeOf(v4)
		local v8 = v7

		for _, v9 in mergeAllPlan do
			if v9.id == v4.id and v7 < v9.grade then
				v7 = v9.grade
			end
		end

		local v9 = Pets.byId[v4.id]

		if v9 and v8 < v7 then
			text = `Your equipped {gradeName(v9, v8)} becomes {gradeName(v9, v7)}.` -- inferred equivalent call
		end
	end

	local v7 = text == "" and 0 or (not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)) + 14
	local v8 = fitList( -- inferred equivalent call
		mergeAllModal.list,
		count * (v6 + 6),
		(not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 62 + 14 + 8 + v7 + 56 + 20
	)
	local v9 = (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 14 + v8 + 8

	mergeAllModal.note.Text = text
	mergeAllModal.note.Visible = text ~= ""
	mergeAllModal.note.Position = UDim2.fromOffset(0, v9)

	if text ~= "" then
		v9 += (not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)) + 14
	end

	mergeAllModal.cancel.root.Position = UDim2.fromOffset(296, v9)
	mergeAllModal.confirm.root.Position = UDim2.fromOffset(312, v9)
	mergeAllModal.show(v9 + 62 + 56 + 20)
end

function PetsWindow:createRelease()
	local modal = self:createModal("Release", 560)
	modal.title.Text = "Release Pets"

	modal.figure = PetArt.figure({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = 110,
		ZIndex = 44,
		Parent = modal.content
	})
	modal.name = Kit.label({
		Position = UDim2.fromOffset(0, 112),
		Size = UDim2.new(1, 0, 0, (not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27)) + 8),
		FontFace = font.display,
		Text = "",
		TextSize = not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27),
		Fit = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		Outline = 2,
		ZIndex = 44,
		Parent = modal.content
	})
	modal.warn = Kit.label({
		Position = UDim2.fromOffset(0, (not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27)) + 112 + 10),
		Size = UDim2.new(1, 0, 0, (not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27)) + 8),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		TextColor3 = color4,
		Outline = 1.5,
		ZIndex = 44,
		Parent = modal.content
	})
	local v4 = (not textWrapped and 20 or math.max(textWrapped and 26 or 20, 27)) + 112 + 10 + (not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27)) + 16

	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, v4),
		Size = UDim2.fromOffset(528, 52),
		BackgroundTransparency = 1,
		ZIndex = 44,
		Parent = modal.content
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local function stepButton(layoutOrder: number, text: string, p: number, fn)
		local button = Kit.button({
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(p, 52),
			Kind = "secondary",
			Text = text,
			TextSize = textWrapped and 34 or 26,
			ZIndex = 45,
			OnClick = fn,
			Parent = parent
		})

		button.label.FontFace = font.display
		return button
	end

	modal.minus = stepButton(1, "−", 60, function()
		self:setReleaseCount(self.releaseCount - 1)
	end)
	local parent2 = plate("inset", {
		LayoutOrder = 2,
		Size = UDim2.fromOffset(110, 52),
		ZIndex = 45,
		Parent = parent
	})
	modal.count = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "1",
		TextSize = textWrapped and 36 or 28,
		Outline = 2,
		ZIndex = 46,
		Parent = parent2
	})

	modal.plus = stepButton(3, "+", 60, function()
		self:setReleaseCount(self.releaseCount + 1)
	end)
	modal.max = stepButton(4, "Max", textWrapped and 109 or 84, function()
		self:setReleaseCount(self.releaseMax)
	end)
	modal.max.label.TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)
	modal.money = Kit.label({
		Position = UDim2.fromOffset(0, v4 + 52 + 10),
		Size = UDim2.new(1, 0, 0, (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 8),
		FontFace = font.display,
		Text = "",
		TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27),
		TextColor3 = Color3.fromRGB(142, 228, 112),
		Outline = 2,
		ZIndex = 44,
		Parent = modal.content
	})
	modal.undo = Kit.label({
		Position = UDim2.fromOffset(
			0,
			v4 + 52 + 10 + (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 10
		),
		Size = UDim2.new(1, 0, 0, (not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)) + 8),
		FontFace = font.heavy,
		Text = "Released pets leave for good. This can't be undone.",
		TextSize = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		Fit = not textWrapped and 11 or math.max(textWrapped and 14 or 11, 27),
		TextColor3 = Color3.fromRGB(200, 192, 216),
		ZIndex = 44,
		Parent = modal.content
	})
	local v5 = v4 + 52 + 10 + (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 10 + (not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)) + 20

	modal.cancel = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(256, v5),
		Size = UDim2.fromOffset(200, 56),
		Kind = "secondary",
		Text = "Cancel",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 44,
		OnClick = function()
			modal.hide()
		end,
		Parent = modal.content
	})

	modal.confirm = Kit.button({
		Position = UDim2.fromOffset(272, v5),
		Size = UDim2.fromOffset(200, 56),
		Kind = "danger",
		Text = "Release 1",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 44,
		OnClick = function()
			self:confirmRelease()
		end,
		Parent = modal.content
	})

	modal.confirm.label.FontFace = font.display
	modal.cancel.face.SelectionOrder = -1
	modal.height = v5 + 62 + 56 + 20
	self.releaseModal = modal
	self.releaseCount = 1
	self.releaseMax = 1
end

function PetsWindow:createExtras()
	local modal = self:createModal("ReleaseExtras", 640)
	modal.title.Text = "Release Extras"
	modal.question = Kit.label({
		Size = UDim2.new(1, 0, 0, (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 8),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27),
		Fit = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		TextColor3 = Color3.fromRGB(232, 224, 248),
		ZIndex = 43,
		Parent = modal.content
	})

	modal.list = modalList(modal)
	modal.warn = Kit.label({
		Size = UDim2.new(1, 0, 0, (not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)) + 8),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		TextColor3 = color4,
		ZIndex = 43,
		Parent = modal.content
	})
	modal.note = Kit.label({
		Size = UDim2.new(1, 0, 0, (not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)) + 8),
		FontFace = font.heavy,
		Text = "Only pets you already have a Rainbow of. Rainbows stay.",
		TextSize = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		Fit = not textWrapped and 11 or math.max(textWrapped and 14 or 11, 27),
		TextColor3 = Color3.fromRGB(200, 192, 216),
		ZIndex = 43,
		Parent = modal.content
	})

	modal.cancel = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(200, 56),
		Kind = "secondary",
		Text = "Cancel",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 43,
		OnClick = function()
			modal.hide()
		end,
		Parent = modal.content
	})

	modal.confirm = Kit.button({
		Size = UDim2.fromOffset(200, 56),
		Kind = "danger",
		Text = "Release All",
		TextSize = textWrapped and 29 or 22,
		ZIndex = 43,
		OnClick = function()
			if self.extrasReadyAt and os.clock() < self.extrasReadyAt then
				return
			end

			modal.hide()
			self.request:FireServer("PetReleaseExtras")
		end,
		Parent = modal.content
	})

	modal.confirm.label.FontFace = font.display
	modal.cancel.face.SelectionOrder = -1
	modal.list.SelectionOrder = 10
	self.extrasModal = modal
end

function PetsWindow:openExtras()
	local extrasPlan, v4 = Pets.extrasPlan(self.profile.pets)

	if #extrasPlan == 0 then
		return
	end

	local extrasModal = self.extrasModal

	for _, guiObject in extrasModal.list:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local v5 = math.max(52, (not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27)) + 24)
	local total = 0
	local visible = false

	for k, v6 in extrasPlan do
		local v7 = Pets.byId[v6.id]
		total += v6.count
		visible = visible or v6.grade > 0
		local parent = plate(
			"card",
			{
				LayoutOrder = k,
				Size = UDim2.new(1, 0, 0, v5),
				ZIndex = 43,
				Parent = extrasModal.list
			},
			Color3.fromRGB(150, 146, 180)
		)
		local figure = PetArt.figure({
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = 44,
			ZIndex = 44,
			Parent = parent
		})

		figure.set(v6.id, v6.grade, false, self:plainLook(v6.id))
		figure.still()
		local v8 = Kit.label({
			Position = UDim2.fromOffset(64, 0),
			Size = UDim2.new(0.62, -64, 1, 0),
			FontFace = font.heavy,
			Text = `{gradeName(v7, v6.grade)} x{v6.count}`,
			TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
			Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
			Outline = 1.5,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 44,
			Parent = parent
		}) -- inferred equivalent call

		PetArt.paintGrade(v8, v6.grade)
		Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 0),
			Size = UDim2.new(0.38, -14, 1, 0),
			FontFace = font.display,
			Text = `+{withCommas(v6.money)}`,
			TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
			Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
			TextColor3 = Color3.fromRGB(142, 228, 112),
			Outline = 2,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 44,
			Parent = parent
		})
	end

	extrasModal.question.Text = `Release {total} {total == 1 and "pet" or "pets"} for +{withCommas(v4)} Money?`
	local v6 = fitList( -- inferred equivalent call
		extrasModal.list,
		#extrasPlan * (v5 + 6),
		(not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 62 + 14 + 6 + (not visible and 0 or (not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)) + 10) + (not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)) + 16 + 56 + 20
	)
	local v7 = (not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 14 + v6 + 6

	extrasModal.warn.Text = visible and "This includes Gold pets!" or ""
	extrasModal.warn.Visible = visible
	extrasModal.warn.Position = UDim2.fromOffset(0, v7)

	if visible then
		v7 += (not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)) + 10
	end

	extrasModal.note.Position = UDim2.fromOffset(0, v7)
	local v8 = v7 + ((not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)) + 16)

	extrasModal.cancel.root.Position = UDim2.fromOffset(296, v8)
	extrasModal.confirm.root.Position = UDim2.fromOffset(312, v8)

	if visible then
		extrasModal.confirm.setEnabled(false)
		self.extrasReadyAt = os.clock() + 1
	else
		extrasModal.confirm.setEnabled(true)
		self.extrasReadyAt = nil
	end

	extrasModal.show(v8 + 62 + 56 + 20)
end

function PetsWindow:releasable(p)
	local petsData, v4 = self:petsData()
	local count = Pets.countOf(petsData[p.id], p.grade)
	local v5

	if v4 == nil or v4.id ~= p.id then
		v5 = false
	else
		v5 = Pets.gradeOf(v4) == p.grade
	end

	return (math.max(0, count - (v5 and 1 or 0)))
end

function PetsWindow:openRelease()
	local selected = self.selected

	if not selected then
		return
	end

	local v4 = Pets.byId[selected.id]
	local releasable = self:releasable(selected)

	if not v4 then
		return
	end

	if releasable <= 0 then
		local toast = self.lobbyView.toast

		if toast then
			toast:show("Unequip it first", color.deny)
		end

		Sounds.play("Denied")
	else
		local releaseModal = self.releaseModal
		local petsData = self:petsData()
		local count = Pets.countOf(petsData[v4.id], selected.grade)
		self.releaseChoice = { id = selected.id, grade = selected.grade }
		self.releaseMax = releasable
		releaseModal.figure.set(v4.id, selected.grade, false, self:plainLook(v4.id))
		releaseModal.figure.still()
		local name = releaseModal.name
		name.Text = `{gradeName(v4, selected.grade)}  ·  You have {count}` -- inferred equivalent call
		PetArt.paintGrade(releaseModal.name, selected.grade)
		self:setReleaseCount(1)
		releaseModal.show(releaseModal.height)
	end
end

function PetsWindow:setReleaseCount(value: number)
	local releaseModal = self.releaseModal
	local releaseChoice = self.releaseChoice

	if not releaseChoice then
		return
	end

	local releaseCount = math.clamp(value, 1, self.releaseMax)
	self.releaseCount = releaseCount
	releaseModal.count.Text = tostring(releaseCount)
	releaseModal.minus.setEnabled(releaseCount > 1)
	releaseModal.plus.setEnabled(releaseCount < self.releaseMax)
	releaseModal.max.setEnabled(releaseCount < self.releaseMax)
	releaseModal.confirm.setText(`Release {releaseCount}`)
	local v4 = Pets.byId[releaseChoice.id]
	local text = ""

	if totalOf(self:petsData()[releaseChoice.id]) - releaseCount <= 0 then -- inferred equivalent call
		text = `This is your last {v4.name}!`
	elseif releaseChoice.grade > 0 then
		text = `This is a {Pets.gradeNames[releaseChoice.grade]} pet!`
	end

	releaseModal.warn.Text = text
	local releaseMoney = Pets.releaseMoney
	local v5 = typeof(releaseMoney) ~= "function" and 0 or releaseMoney(releaseChoice.id, releaseChoice.grade)
	releaseModal.money.Text = not (v5 > 0) and "" or `+{withCommas(v5 * releaseCount)} Money`

	if text == "" then
		self.releaseReadyAt = nil
		releaseModal.confirm.setEnabled(true)
	else
		releaseModal.confirm.setEnabled(false)
		self.releaseReadyAt = os.clock() + 1
	end
end

function PetsWindow:confirmRelease()
	local releaseChoice = self.releaseChoice

	if releaseChoice and not (self.releaseReadyAt and os.clock() < self.releaseReadyAt) then
		self.releaseModal.hide()
		self.request:FireServer("PetRelease", {
			id = releaseChoice.id,
			grade = releaseChoice.grade,
			count = self.releaseCount
		})
	end
end

function PetsWindow:createCell(pet, grade: number, layoutOrder: number)
	local rarity = Guns.rarities[pet.tier]
	local v4 = plate(
		"card",
		{
			ClassName = "TextButton",
			Name = `{pet.id}_{grade}`,
			LayoutOrder = layoutOrder,
			Parent = self.grid
		},
		rarity.color
	)

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -16, 0, 4),
		BackgroundColor3 = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = 0
	}
	local backgroundColor = if grade == 2 then color2 else rarity.color
	v5.BackgroundColor3 = backgroundColor

	v5.Parent = v4
	local parent = Create("Frame", v5)

	if grade == 2 then
		Create("UIGradient", { Color = PetArt.RAINBOW, Parent = parent })
	end

	local cell = {
		pet = pet,
		grade = grade,
		cell = v4,
		figure = PetArt.figure({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 8),
			Size = textWrapped and 83 or 64,
			ZIndex = 2,
			Parent = v4
		}),
		name = Kit.label({
			Position = UDim2.fromOffset(4, (textWrapped and 83 or 64) + 10),
			Size = UDim2.new(1, -8, 0, (textWrapped and 161 or 124) - (textWrapped and 83 or 64) - 22),
			FontFace = font.heavy,
			Text = "",
			TextSize = textWrapped and 27 or 17,
			Fit = textWrapped and 27 or 13,
			TextWrapped = textWrapped,
			Outline = 1.5,
			ZIndex = 3,
			Parent = v4
		}),
		count = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 6),
			Size = UDim2.fromOffset(
				textWrapped and 73 or 56,
				(not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 2
			),
			FontFace = font.display,
			Text = "",
			TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27),
			Outline = 2,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
			Parent = v4
		}),
		check = Kit.label({
			Position = UDim2.fromOffset(8, 6),
			Size = UDim2.fromOffset(textWrapped and 31 or 24, textWrapped and 29 or 22),
			FontFace = font.display,
			Text = "✔",
			TextSize = textWrapped and 26 or 20,
			TextColor3 = color.guide,
			Outline = 2,
			Visible = false,
			ZIndex = 3,
			Parent = v4
		}),
		tint = rarity.color
	}

	v4.Activated:Connect(function()
		if cell.known then
			Sounds.play("UIClick")
			self:select({ id = pet.id, grade = grade })
		end
	end)
	return cell
end

function PetsWindow:petsData()
	local pets = self.profile.pets
	return pets and pets.owned or {}, pets and pets.equip
end

function PetsWindow:plainLook(p: string?): boolean
	local pets = self.profile.pets

	if not pets then
		return false
	end

	local v4 = p and pets.owned and pets.owned[p]

	if v4 and v4.plain ~= nil then
		return v4.plain == true
	end

	return pets.goldLook == false
end

function PetsWindow:entries()
	local petsData, v4 = self:petsData()
	local starEggKey = Pets.starEggKey(workspace:GetServerTimeNow())
	local v5 = starEggKey and tonumber(string.match(starEggKey, "(%d+)$"))
	local count = 0
	local count2 = 0
	local result = {}

	for k, item in Pets.list do
		local v6

		if item.event then
			v6 = Pets.eventShown(item, totalOf(petsData[item.id]) > 0) -- inferred equivalent call
		elseif item.season then
			local v7 = petsData[item.id]
			local total = 0
			v6 = true

			for i = 0, Pets.maxGrade do
				total += Pets.countOf(v7, i)
			end

			if not (total > 0) then
				v6 = item.season == v5
			end
		else
			v6 = true
		end

		if not v6 then
			continue
		end

		count += 1
		local v7 = petsData[item.id]
		local mergeable = false

		for i = 0, Pets.maxGrade - 1 do
			if Pets.countOf(v7, i) >= Pets.mergeCount then
				mergeable = true
			end
		end

		if not (totalOf(v7) > 0) then -- inferred equivalent call
			continue
		end

		count2 += 1

		for i = Pets.maxGrade, 0, -1 do
			local count3 = Pets.countOf(v7, i)

			if not (count3 > 0) then
				continue
			end

			local v8 = {
				pet = item,
				grade = i,
				n = count3,
				known = true,
				index = k,
				mergeable = mergeable,
				equipped = v4 ~= nil and v4.id == item.id and Pets.gradeOf(v4) == i
			}
			table.insert(result, v8)
		end
	end

	table.sort(result, function(a, b)
		if (a.equipped == true) ~= (b.equipped == true) then
			return a.equipped == true
		end

		if a.known ~= b.known then
			return a.known
		end

		local order = Guns.rarities[a.pet.tier].order
		local order2 = Guns.rarities[b.pet.tier].order

		if order ~= order2 then
			return order2 < order
		end

		if (a.mergeable == true) ~= (b.mergeable == true) then
			return a.mergeable == true
		end

		if a.index == b.index then
			return a.grade > b.grade
		end

		return a.index < b.index
	end)

	return result, count2, count
end

function PetsWindow:refreshGrid()
	local entries, v4, v5 = self:entries()
	self.gridTitle.Text = "MY PETS"
	self.foundLabel.Text = `{v4} / {v5} found`
	self.emptyGrid.Visible = #entries == 0
	local v6 = {}

	for _, entry in entries do
		table.insert(v6, `{entry.pet.id}_{entry.grade}_{entry.known and 1 or 0}`)
	end

	local joined = table.concat(v6, ",")

	if joined ~= self.layout then
		self.layout = joined

		for _, cell in self.cells do
			cell.figure.destroy()
			cell.cell:Destroy()
		end

		table.clear(self.cells)

		for k, entry in entries do
			self.cells[v6[k]] = self:createCell(entry.pet, entry.grade, k)
		end
	end

	for k, entry in entries do
		local cell = self.cells[v6[k]]
		local plainLook = self:plainLook(entry.pet.id)
		cell.known = entry.known
		cell.figure.set(entry.pet.id, entry.grade, not entry.known, plainLook)
		cell.figure.still()

		cell.name.Text = not entry.known and "???" or entry.pet.name
		local paintGrade = PetArt.paintGrade
		local name = cell.name
		local v7 = not entry.known and 0 or entry.grade
		local v8

		if entry.known then
			v8 = color2
		else
			v8 = Color3.fromRGB(111, 104, 144)
		end

		paintGrade(name, v7, v8)

		cell.count.Text = not (entry.n > 1) and "" or `×{entry.n}`
		cell.check.Visible = entry.equipped == true
		local v9 = self.selected

		if v9 then
			if self.selected.id == entry.pet.id then
				v9 = self.selected.grade == entry.grade
			else
				v9 = false
			end
		end

		cell.cell.SelectionOrder = v9 and -1 or 0

		local edge = cell.cell:FindFirstChild("Edge")

		if edge then
			local paintGrade2 = PetArt.paintGrade

			local v10 = (v9 or not entry.known) and 0 or entry.grade
			local v11 = if v9 then color2 else cell.tint
			paintGrade2(edge, v10, v11)
		end

		cell.cell.BackgroundTransparency = PixelUi.on() and 1 or entry.known and 0 or 0.4
	end

	local mergeAllPlan = Pets.mergeAllPlan((self:petsData()))
	local total = 0

	for _, v7 in mergeAllPlan do
		total += v7.count
	end

	self.mergeAllButton.setText(not (total > 0) and "Merge All" or `Merge All ({total})`)
	self.mergeAllButton.root.Visible = total > 0
	Kit.redDot(self.mergeAllButton.root, total > 0, 20)
	local extrasPlan = Pets.extrasPlan(self.profile.pets)
	self.extrasButton.root.Visible = #extrasPlan > 0
end

function PetsWindow:hasVariant(p): boolean
	local petsData = self:petsData()
	return p ~= nil and Pets.countOf(petsData[p.id], p.grade) > 0
end

function PetsWindow:defaultChoice()
	local _, v4 = self:petsData()

	if v4 then
		local v5 = { id = v4.id, grade = Pets.gradeOf(v4) }

		if self:hasVariant(v5) then
			return v5
		end
	end

	for _, v5 in self:entries(), nil, nil do
		if v5.known then
			return { id = v5.pet.id, grade = v5.grade }
		end
	end

	return nil
end

function PetsWindow:select(selected)
	self.selected = selected
	self:refreshInfo()
	self:refreshGrid()
	self.pet.hop()
end

function PetsWindow:refreshInfo()
	local selected = self.selected
	local petsData, v4 = self:petsData()
	local v5 = selected and Pets.byId[selected.id]
	local v6 = v5 and petsData[v5.id]
	local visible

	if v5 == nil or v6 == nil then
		visible = false
	else
		visible = Pets.countOf(v6, selected.grade) > 0
	end

	for _, v7 in { self.infoName, self.tierChip, self.powerLabel, self.skillLabel } do
		v7.Visible = visible
	end

	self.equipButton.root.Visible = visible
	self.mergeButton.root.Visible = visible
	self.releaseButton.root.Visible = visible
	self.releaseButtonDim.root.Visible = false
	self.emptyInfo.Visible = not visible
	local visible2 = self:plainLook(selected and selected.id)
	local set = self.pet.set
	local v7

	if visible then
		v7 = selected.id
	end

	set(v7, not visible and 0 or selected.grade, false, visible2)
	self.pet.holder.Visible = visible

	if visible then
		local grade = selected.grade
		local rarity = Guns.rarities[v5.tier]
		local infoName = self.infoName
		infoName.Text = gradeName(v5, grade) -- inferred equivalent call
		PetArt.paintGrade(self.infoName, grade)
		self.tierChip.BackgroundColor3 = rarity.color
		self.tierLabel.Text = rarity.name
		local count = Pets.countOf(v6, grade)
		self.powerLabel.Text = Pets.powerText(v5.id, grade)

		if textWrapped then
			local v8 = Pets.guardOf and Pets.guardOf({ id = v5.id, grade = grade })
			local v9 = Pets.supplyOf and Pets.supplyOf({ id = v5.id, grade = grade })

			if v8 then
				self.powerLabel.Text = `Guard: {math.floor(v8.share * 1000 + 0.5) / 10}% shield / {v8.every}s`
			elseif v9 then
				self.powerLabel.Text = `Supply: heal pack / {v9.every}s`
			end
		end

		local v8 = grade >= 2 and "Rainbow" or "Gold"
		self.lookOn.setText(`{v8} look: ON`)
		self.lookOff.setText(`{v8} look: OFF`)
		local root = self.lookOn.root
		root.Visible = grade > 0 and not visible2
		local root2 = self.lookOff.root

		if not (grade > 0) then
			visible2 = false
		end

		root2.Visible = visible2
		local v9

		if v4 == nil or v4.id ~= v5.id then
			v9 = false
		else
			v9 = Pets.gradeOf(v4) == grade
		end

		self.equippedTag.Visible = false

		local skillText = Pets.skillText
		local skillParams = Pets.skillParams
		local v10

		if textWrapped and typeof(skillParams) == "function" then
			v10 = skillParams(v5.id, grade)
		end

		local skillLabel = self.skillLabel
		local text

		if v10 and v10.def and v10.def.name and v10.cooldown then
			text = `{v10.def.name} · every {math.floor(v10.cooldown * 10 + 0.5) / 10}s`
		else
			text = typeof(skillText) ~= "function" and "" or skillText(v5.id, grade)
		end

		skillLabel.Text = text

		self.skillLabel.Visible = self.skillLabel.Text ~= ""
		self:placeSkill()
		self.equipButton.setText(v9 and "✔ Equipped" or "Equip")
		self.equipButton.setEnabled(not v9)

		self.equipButton.face.SelectionOrder = v9 and 5 or -2
		self.mergeButton.setEnabled(grade < Pets.maxGrade and Pets.mergeCount <= count)

		local visible3 = self:releasable(selected) > 0
		self.releaseButton.root.Visible = visible3
		self.releaseButtonDim.root.Visible = not visible3
	else
		self.equippedTag.Visible = false
		self.lookOn.root.Visible = false
		self.lookOff.root.Visible = false
	end
end

function PetsWindow:refreshNest()
	local total = 0

	for _, v4 in self.profile.pets and self.profile.pets.eggs or {} do
		total += v4
	end

	self.nestTitle.Text = not (total > 0) and "Hatch eggs to get new pets"
		or `You have {total} {total == 1 and "egg" or "eggs"} to hatch!`

	Kit.redDot(self.nestButton.root, total > 0, 20)
end

function PetsWindow:refresh()
	self.shop.setMoney(self.profile.money or 0)

	if not self:hasVariant(self.selected) then
		self.selected = self:defaultChoice()
	end

	self:refreshGrid()
	self:refreshInfo()
	self:refreshNest()
end

function PetsWindow:equip()
	local selected = self.selected

	if selected and self:hasVariant(selected) then
		self.request:FireServer("PetEquip", { id = selected.id, grade = selected.grade })
	end
end

function PetsWindow:merge()
	local selected = self.selected
	local petsData = self:petsData()

	if
		not selected
		or selected.grade >= Pets.maxGrade
		or Pets.countOf(petsData[selected.id], selected.grade) < Pets.mergeCount
	then
		return
	end

	self.pendingMerge = {
		id = selected.id,
		grade = selected.grade + 1
	}
	self.request:FireServer("PetMerge", { id = selected.id, grade = selected.grade })
end

function PetsWindow:setLook(flag: boolean)
	local selected = self.selected

	if not selected then
		return
	end

	self.request:FireServer("PetLook", {
		id = selected.id,
		plain = not flag
	})
end

function PetsWindow:placeSkill()
	local skillSpots = self.skillSpots

	if not (textWrapped and skillSpots) then
		return
	end

	local powerLabel = self.powerLabel
	local v4

	if powerLabel.AbsoluteSize.Y > 0 then
		v4 = powerLabel.TextBounds.Y > powerLabel.AbsoluteSize.Y * 0.6
	else
		v4 = false
	end

	local v5 = if v4 then skillSpots.twoY else skillSpots.oneY

	if self.skillLabel.Position.Y.Offset ~= v5 then
		self.skillLabel.Position = UDim2.fromOffset(self.skillLabel.Position.X.Offset, v5)
		self.skillLabel.Size = UDim2.fromOffset(self.skillLabel.Size.X.Offset, skillSpots.bottom - v5)
	end
end

function PetsWindow:openEggs()
	self.lobbyView:openMenu("Eggs", "Star")
end

function PetsWindow:onPetResult(p)
	if p.kind == "PetBookClaim" then
		self.book:onPetResult(p)
		return
	end

	if not (self.shop.isOpen() and p.ok) then
		return
	end

	if p.kind == "PetMerge" and self.pendingMerge then
		self.selected = self.pendingMerge
		self.pendingMerge = nil
		self:refresh()
		self.pet.hop()
		Sounds.play("RewardPop", 1, 1.2)
	elseif p.kind == "PetMergeAll" and self.pendingMergeAll then
		self.pendingMergeAll = nil
		self.selected = nil
		self:refresh()
		self.pet.hop()
		Sounds.play("RewardPop", 1, 1.2)
	elseif p.kind == "PetEquip" then
		self.pet.hop()
		Sounds.play("Equip")
	end
end

function PetsWindow:setProfile(profile)
	self.profile = profile

	if self.shop.isOpen() then
		self:refresh()
		Kit.redDot(self.tabButtons.book.root, PetBook.hasReward(profile), 18)

		if self.tab == "book" then
			self.book:refresh()
		end
	end
end

function PetsWindow:open(p: string?)
	self.character:setLook(Look.get())
	self.selected = nil
	self.mergeAllModal.hide()
	self.releaseModal.hide()
	self.extrasModal.hide()
	self:refresh()
	self:setTab(p == "book" and "book" or "pets")
	self.shop.open()
	self.pet.hop()
end

function PetsWindow.close(data)
	data.book:show(false)
	data.mergeAllModal.hide()
	data.releaseModal.hide()
	data.extrasModal.hide()
	data.shop.close()
end

function PetsWindow.isOpen(p)
	return p.shop.isOpen()
end

function PetsWindow:update(p: number)
	self.time += p
	self.character:setPose(CharacterArt.class().idlePose(self.time))

	local v4 = self.time % 6
	self.pet.draw(p, self.time, v4 < 4.5 and "sit" or "walk", -1)
	self.book:update(p)

	if self.releaseReadyAt and os.clock() >= self.releaseReadyAt then
		self.releaseReadyAt = nil
		self.releaseModal.confirm.setEnabled(true)
	end

	if self.extrasReadyAt and os.clock() >= self.extrasReadyAt then
		self.extrasReadyAt = nil
		self.extrasModal.confirm.setEnabled(true)
	end
end

return PetsWindow