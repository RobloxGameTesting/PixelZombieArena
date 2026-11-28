local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Cards = require(ReplicatedStorage.Shared.Defs.Cards)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Create = require(script.Parent.Parent.UI.Create)
local Fx = require(script.Parent.Parent.Fx)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Sounds = require(script.Parent.Parent.Sounds)
local StoreCards = require(script.Parent.Parent.UI.StoreCards)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font

local v = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3 }

local v2 = {
	Common = { frame = "ui_pcard_common", color = Color3.fromRGB(201, 208, 222), glow = 0.8 },
	Rare = { frame = "ui_pcard_rare", color = Color3.fromRGB(80, 160, 255), glow = 0.45 },
	Epic = { frame = "ui_pcard_epic", color = Color3.fromRGB(190, 92, 255), glow = 0.4 },
	Legendary = { frame = "ui_pcard_legend", color = Color3.fromRGB(255, 194, 46), glow = 0.3 },
	Combo = { frame = "ui_pcard_combo", color = Color3.fromRGB(255, 120, 210), glow = 0.35 }
}

local v3 = {
	Gun = "#FF5A4E",
	Body = "#4CD964",
	Skill = "#B65CFF",
	Fire = "#FF8A2A",
	Blast = "#FFB13B",
	Bolt = "#5FD0FF",
	Bounce = "#FFE14D",
	Gravity = "#C38BFF",
	Time = "#4FE3C8"
}

local v4 = {
	Color3.fromRGB(255, 92, 92),
	Color3.fromRGB(255, 166, 60),
	Color3.fromRGB(255, 222, 80),
	Color3.fromRGB(96, 214, 110),
	Color3.fromRGB(86, 176, 255),
	Color3.fromRGB(170, 120, 255)
}

local CardPicker = {}
CardPicker.__index = CardPicker

local function isCombo(p): boolean -- 3 equivalent calls inferred from this helper
	return p ~= nil and (p.rarity == "Combo" or p.combo ~= nil)
end

local function rainbowText(p: string)
	local count = 0
	local v5 = {}

	for _, v6 in utf8.codes(p) do
		local v7 = utf8.char(v6)

		if v7 == " " then
			table.insert(v5, " ")
		else
			count += 1
			table.insert(v5, `<font color="#{v4[(count - 1) % #v4 + 1]:ToHex()}">{v7}</font>`)
		end
	end

	return table.concat(v5)
end

local function rainbowSequence()
	local colorSequenceKeypoints = {}

	for k, v5 in v4 do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new((k - 1) / (#v4 - 1), v5))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

local function rainbowPiece(p: string, p2: string, p3)
	if PixelUi.sprite(p) then
		return PixelUi.image(p, p3)
	end

	p3.ImageColor3 = Color3.new(1, 1, 1)
	local image = PixelUi.image(p2, p3)
	Create("UIGradient", { Color = rainbowSequence(), Rotation = 45, Parent = image })
	return image
end

local function comboPartner(p: string, cardLevels)
	for _, item in Cards.list do
		local combo = item.combo

		if not (combo and (cardLevels[item.id] or 0) <= 0) then
			continue
		end

		local v5

		if combo[1] == p then
			v5 = combo[2]
		elseif combo[2] == p then
			v5 = combo[1]
		end

		if v5 and (cardLevels[v5] or 0) > 0 then
			return Cards.byId[v5], item
		end
	end

	return nil, nil
end

local function sound(p: string, p2: string?, value: number?, value2: number?)
	if Sounds.has(p) then
		Sounds.play(p, value or 1, value2 or 1)
	elseif p2 then
		Sounds.play(p2, value or 1, value2 or 1)
	end
end

local function backOut(p: number) -- 2 equivalent calls inferred from this helper
	local v5 = p - 1
	return v5 * 2.70158 * v5 * v5 + 1 + v5 * 1.70158 * v5
end

local function hex(color2: Color3) -- 1 equivalent call inferred from this helper
	return "#" .. color2:ToHex()
end

local function highlight(value: string)
	return (string.gsub(value, "[%+%-]?%d+%%?", function(p)
		return `<font color="#FFD23F">{p}</font>`
	end, 1))
end

local function levelLine(p, p2: number)
	local modifiers = p.modifiers

	if p2 <= 0 or not modifiers or #modifiers ~= 1 or not modifiers[1].mult or p.effect then
		return nil
	end

	local mult = modifiers[1].mult
	local function percent(p3: number) -- 2 equivalent calls inferred from this helper
		local v5 = math.floor(math.abs(p3) * 100 + 0.5)
		return `{p3 < 0 and "-" or "+"}{v5}%`
	end
	return `<font color="#8E97AB">Now {percent(mult * p2)} →</font> <font color="#FFD23F">{percent(mult * (p2 + 1))}</font>` -- inferred equivalent call
end

function CardPicker.new(matchView)
	local self = setmetatable({}, CardPicker)
	self.matchView = matchView
	self.root = nil
	self.connections = {}
	self.cards = {}
	self.particles = {}
	self.flights = {}
	return self
end

function CardPicker.isOpen(p): boolean
	return p.root ~= nil
end

function CardPicker:open(data)
	self:close()
	local matchView = self.matchView
	local root = matchView.hud.root
	self.data = data
	self.windowId = data.id
	self.timeLeft = data.timeLeft or data.limit or Cards.limit
	self.limit = data.limit or Cards.limit
	self.age = 0
	self.picked = data.mine
	self.hover = 0
	self.going = data.closing ~= nil
	self.cards = {}
	self.shownSeconds = nil
	self.particles = {}
	self.shakeUntil = 0
	self.bannerAt = nil

	self.overlay = Create("Frame", {
		Name = "CardOverlay",
		Position = UDim2.fromOffset(-600, -600),
		Size = UDim2.new(1, 1200, 1, 1200),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 0.36,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 60,
		Parent = root
	})

	local v5 = Create("Frame", {
		Name = "CardPicker",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 62,
		Parent = root
	})

	self.root = v5

	local wavePanel = matchView.hud.wavePanel
	local v6 = wavePanel.Position.Y.Offset + wavePanel.Size.Y.Offset + 14
	local uiScale = root:FindFirstChildOfClass("UIScale")
	local v7 = root.AbsoluteSize.Y / (not uiScale and 1 or uiScale.Scale)
	self.rootWidth = root.AbsoluteSize.X / (not uiScale and 1 or uiScale.Scale)
	local cards

	if typeof(data.cards) == "table" and not self.going then
		cards = data.cards
	end

	local v8 = typeof(data.waiting) ~= "table" and {} or data.waiting
	local v9 = #v8 > 1
	local hintText = self:hintText()
	local v10 = (hintText and 34 or 0) + 52 + (v9 and 80 or 0) + 54 + 288
	local v11 = v6 + math.max(0, (math.floor((v7 - v6 - 70 - v10) / 2)))

	self.title = Kit.label({
		Name = "Title",
		Position = UDim2.fromOffset(0, v11),
		Size = UDim2.new(1, 0, 0, 50),
		FontFace = font.display,
		TextSize = 48,
		TextColor3 = color.text,
		Text = "PICK A CARD!",
		Outline = 3,
		Fit = 30,
		ZIndex = 2,
		Parent = v5
	})

	local cardsY = v11 + 52
	local label = Kit.label
	local hint = {
		Name = "Hint",
		Position = UDim2.fromOffset(0, cardsY),
		Size = UDim2.new(1, 0, 0, 30),
		FontFace = font.heavy,
		TextSize = 24,
		TextColor3 = 0,
		Text = 0,
		Visible = 0,
		Outline = 2,
		Fit = 21,
		ZIndex = 2,
		Parent = 0
	}

	local textColor = if data.first then color.guide else color.alert
	hint.TextColor3 = textColor
	hint.Text = hintText or ""
	hint.Visible = hintText ~= nil

	hint.Parent = v5
	self.hintLabel = label(hint)

	if hintText then
		cardsY += 34
	end

	self.faces = {}

	if v9 then
		self:createFaces(v8, cardsY + 2)
		cardsY += 80
	end

	local v12 = Create("Frame", {
		Name = "Timer",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, cardsY + 6),
		Size = UDim2.fromOffset(520, 22),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = v5
	})

	self.timer = v12
	self.bar = Kit.bar({
		Size = UDim2.fromScale(1, 1),
		Color = color.accent,
		Trail = false,
		ZIndex = 2,
		Parent = v12
	})

	Kit.icon("clock", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0, -10, 0.5, 0),
		Size = UDim2.fromOffset(38, 38),
		ZIndex = 3,
		Parent = v12
	})

	self.seconds = Kit.label({
		Name = "Seconds",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, 12, 0.5, 0),
		Size = UDim2.fromOffset(60, 40),
		FontFace = font.display,
		TextSize = 34,
		TextColor3 = color.wave,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Outline = 2,
		ZIndex = 3,
		Parent = v12
	})

	cardsY += 54
	self.cardsY = cardsY

	self.status = Kit.label({
		Name = "Status",
		Position = UDim2.fromOffset(0, cardsY + 288 + 24),
		Size = UDim2.new(1, 0, 0, 32),
		FontFace = font.heavy,
		TextSize = 24,
		TextColor3 = color.text,
		Text = "",
		Outline = 2,
		Fit = 21,
		ZIndex = 2,
		Parent = v5
	})

	self.goLabel = Kit.label({
		Name = "Go",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, cardsY + 144),
		Size = UDim2.fromOffset(900, 140),
		FontFace = font.display,
		TextSize = 120,
		TextColor3 = color.wave,
		Text = "",
		Visible = false,
		Outline = 4,
		Fit = 60,
		ZIndex = 5,
		Parent = v5
	})

	self.goScale = Create("UIScale", { Parent = self.goLabel })

	self.banner = Create("Frame", {
		Name = "LegendBanner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, v11 + 25),
		Size = UDim2.fromOffset(700, 90),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 6,
		Parent = v5
	})

	self.bannerRays = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(520, 520),
		BackgroundTransparency = 1,
		Image = StoreCards.SUNBURST,
		ImageColor3 = v2.Legendary.color,
		ImageTransparency = 0.4,
		ZIndex = 6,
		Parent = self.banner
	})

	self.bannerText = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		TextSize = 72,
		TextColor3 = Color3.fromRGB(255, 226, 122),
		RichText = true,
		Text = "LEGENDARY!",
		Outline = 4,
		Fit = 40,
		ZIndex = 7,
		Parent = self.banner
	})

	self.bannerScale = Create("UIScale", { Parent = self.banner })

	self.legendary = false
	self.readyAt = Cards.tapGuard

	if cards then
		local index

		if self.picked then
			index = table.find(cards, self.picked)
		end

		for k, card in cards do
			local card2 = self:createCard(k, card, data.levels and data.levels[card] or 0, #cards)
			self.cards[k] = card2

			if card2.legendary then
				self.legendary = true
			end

			if index then
				card2.revealAt = -1
			end
		end

		if not index then
			for _, card in self.cards do
				self.readyAt = math.max(self.readyAt, card.revealAt + 0.2)
			end
		end

		if index then
			self:showPicked(index, false)
		end

		if not self.picked then
			self.unregister = Gamepad.register(v5, {
				priority = 12,
				back = function() end
			})
		end
	end

	table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		local v13 = v[input.KeyCode]

		if v13 and not gameProcessed then
			self:choose(v13)
		end
	end))

	self:refreshStatus(data.picked)
	self:update(0)
	Sounds.play("UIOpen", 1, 1.1)
end

function CardPicker:hintText()
	local data = self.data

	if data.first and not self.picked then
		if Kit.isTouch() then
			return "Tap a card to get stronger!"
		end

		if InputMode.isGamepad() then
			return "Pick a card to get stronger!"
		end

		return "Click a card to get stronger!"
	elseif data.leftover and data.leftover > 0 then
		return `{data.leftover} zombies waiting!`
	else
		return nil
	end
end

function CardPicker:createFaces(p, p2: number)
	local players = self.matchView.players
	local slot = self.matchView.slot
	local clone = table.clone(p)
	table.sort(clone, function(a, b): boolean
		if (a == slot) == (b == slot) then
			return a < b
		end

		return a == slot
	end)

	local v5 = #clone * 48 + (#clone - 1) * 30

	for k, v6 in clone do
		local v7 = -v5 / 2 + (k - 1) * 78
		local v8 = Create("Frame", {
			Name = `Face{v6}`,
			Position = UDim2.new(0.5, v7, 0, p2),
			Size = UDim2.fromOffset(48, 48),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = self.root
		})

		PixelUi.image("ui_circle", { Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = v8 })
		local create = Create("Frame", {
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = v8
		})

		local v9 = players.getLook and players:getLook(v6)

		if v9 and CharacterArt.pixel() then
			CharacterArt.pixelCard(create, v9, "head", Vector2.new(40, 40), 1, 3)
		end

		local v10 = Create("Frame", {
			Name = "Done",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -4, 1, -4),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = color.primary,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 5,
			Parent = v8
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIStroke", { Color = color.panelEdge, Thickness = 3 })
		})

		Kit.icon("check", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(20, 20),
			ZIndex = 6,
			Parent = v10
		})

		local thinking = Create("TextLabel", {
			Name = "Thinking",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -6, 1, -2),
			Size = UDim2.fromOffset(34, 20),
			BackgroundColor3 = color.secondaryLip,
			BorderSizePixel = 0,
			FontFace = font.heavy,
			TextSize = 16,
			TextColor3 = color.text,
			Text = "•••",
			ZIndex = 5,
			Parent = v8
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Create("UIStroke", {
				Color = color.panelEdge,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		local label = Kit.label
		local name = {
			AutoLocalize = false,
			Name = "Name",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(74, 26),
			FontFace = font.heavy,
			TextSize = 21,
			TextColor3 = 0,
			Text = 0,
			TextTruncate = 0,
			Outline = 2,
			ZIndex = 3,
			Parent = 0
		}
		local textColor

		if v6 == slot then
			textColor = color.selected
		else
			textColor = color.text
		end

		name.TextColor3 = textColor
		name.Text = v6 == slot and "You" or players:getName(v6)
		name.TextTruncate = Enum.TextTruncate.AtEnd

		name.Parent = v8
		label(name)

		local ring = Create("Frame", {
			Name = "LegendRing",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(60, 60),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 1,
			Parent = v8
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIStroke", { Color = v2.Legendary.color, Thickness = 4 })
		})

		self.faces[v6] = { done = v10, thinking = thinking, ring = ring, holder = v8 }
	end
end

function CardPicker:createCard(p: number, id: string, level: number, p2: number)
	local def = Cards.byId[id]
	local rarityName = def and def.rarity or "Common"
	local rarity = v2[rarityName] or v2.Common
	local legendary = rarityName == "Legendary"
	local combo = isCombo(def) -- inferred equivalent call

	if combo then
		rarity = v2.Combo
		rarityName = "Combo"
	end

	local v5 = -(p2 * 270 + (p2 - 1) * 34) / 2 + (p - 1) * 304
	local v6 = Create("TextButton", {
		Name = `Card{p}`,
		Position = UDim2.new(0.5, v5, 0, self.cardsY - 70),
		Size = UDim2.fromOffset(270, 288),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		SelectionOrder = p == 2 and -5 or p,
		ZIndex = 3,
		Parent = self.root
	})

	local card = {
		id = id,
		index = p,
		def = def,
		legendary = legendary,
		combo = combo,
		button = v6,
		pop = Create("UIScale", { Scale = 0.85, Parent = v6 }),
		revealAt = combo and 0.85 or legendary and 0.75 or (p - 1) * 0.08 + 0.3,
		front = false,
		x = v5,
		level = level,
		rarity = rarity,
		rarityName = rarityName,
		hover = 0,
		dealt = false,
		flipped = false
	}

	if legendary then
		card.rays = Create("ImageLabel", {
			Name = "Rays",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(460, 460),
			BackgroundTransparency = 1,
			Image = StoreCards.SUNBURST,
			ImageColor3 = v2.Legendary.color,
			ImageTransparency = 1,
			ZIndex = 1,
			Parent = v6
		})

		card.aura = Create("ImageLabel", {
			Name = "Aura",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(360, 378),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageColor3 = v2.Legendary.color,
			ImageTransparency = 1,
			ZIndex = 1,
			Parent = v6
		})
	end

	if combo then
		card.aura = Create("ImageLabel", {
			Name = "Aura",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(370, 388),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageTransparency = 1,
			ZIndex = 1,
			Parent = v6
		}, { Create("UIGradient", { Color = rainbowSequence(), Rotation = 30 }) })

		card.flyers = {}

		for k, v7 in def.combo or {} do
			local v8 = Cards.byId[v7]

			if not v8 then
				continue
			end

			local flyers = card.flyers
			local icon = Kit.icon
			local v9

			if Kit.hasIcon(v8.icon) then
				v9 = v8.icon
			else
				v9 = v8.fallback
			end

			flyers[k] = icon(v9, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.45),
				Size = UDim2.fromOffset(64, 64),
				Visible = false,
				ZIndex = 12,
				Parent = v6
			})
		end
	end

	local v7 = Create("Frame", {
		Name = "Lift",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = v6
	})

	card.lift = v7
	card.liftScale = Create("UIScale", { Parent = v7 })
	card.edgeLine = Create("Frame", {
		Name = "Edge",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(0, 8, 1, 0),
		BackgroundColor3 = Color3.fromRGB(236, 240, 250),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
		Parent = v7
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local v8 = Create("Frame", {
		Name = "Flip",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = v7
	})

	card.flip = v8

	local image = PixelUi.image("ui_pcard_back", {
		Name = "Back",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(270, 288),
		ZIndex = 2,
		Parent = v8
	})

	PixelUi.image("icon_pcard_backmark", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 3,
		Parent = image
	})
	local backEdge

	if combo then
		backEdge = rainbowPiece("ui_pcard_combo_edge", "ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 4,
			Parent = image
		})
	else
		backEdge = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = rarity.color,
			ZIndex = 4,
			Parent = image
		})
	end

	card.backEdge = backEdge

	card.back = image

	local image2 = PixelUi.image(rarity.frame, {
		Name = "Front",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(270, 288),
		Visible = false,
		ZIndex = 2,
		Parent = v8
	})

	card.frontFace = image2

	if combo and not PixelUi.sprite(rarity.frame) then
		image2.Image = ""
		PixelUi.paint(image2, "ui_card_tint")
		image2.ImageColor3 = Color3.fromRGB(42, 40, 56)
		rainbowPiece("ui_pcard_combo_edge", "ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3,
			Parent = image2
		})
	end

	local v9 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(135, 76),
		Size = UDim2.fromOffset(200, 150),
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageColor3 = 0,
		ImageTransparency = 0,
		ZIndex = 3,
		Parent = 0
	}
	local imageColor

	if combo then
		imageColor = Color3.new(1, 1, 1)
	else
		imageColor = rarity.color
	end

	v9.ImageColor3 = imageColor
	v9.ImageTransparency = rarity.glow

	v9.Parent = image2
	card.glow = Create("ImageLabel", v9)

	if combo then
		Create("UIGradient", { Color = rainbowSequence(), Rotation = 30, Parent = card.glow })
	end

	local v10

	if def and Kit.hasIcon(def.icon) then
		v10 = def.icon
	else
		v10 = not def and "star" or def.fallback
	end

	Kit.icon(v10, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(135, 76),
		Size = UDim2.fromOffset(96, 96),
		ZIndex = 4,
		Parent = image2
	})

	if legendary or combo then
		card.sparkles = {}

		for _, v11 in { Vector2.new(52, 98), Vector2.new(222, 44), Vector2.new(212, 118) } do
			local sparkles = card.sparkles
			local icon = Kit.icon
			local v12 = Kit.hasIcon("starSmall") and "starSmall" or "star"
			local v13 = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(v11.X, v11.Y),
				Size = UDim2.fromOffset(18, 18),
				ImageColor3 = 0,
				ZIndex = 5,
				Parent = 0
			}
			local imageColor2

			if combo then
				imageColor2 = v4[#card.sparkles * 2 + 1]
			else
				imageColor2 = Color3.new(1, 1, 1)
			end

			v13.ImageColor3 = imageColor2

			v13.Parent = image2
			table.insert(sparkles, icon(v12, v13))
		end
	end

	local parent = Create("Frame", {
		Name = "TextBox",
		Position = UDim2.fromOffset(24, 128),
		Size = UDim2.fromOffset(222, 136),
		BackgroundColor3 = color.panelEdge,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = image2
	})

	local label = Kit.label
	local cardName = {
		Name = "CardName",
		Position = UDim2.fromOffset(4, 2),
		Size = UDim2.fromOffset(214, 32),
		FontFace = font.display,
		TextSize = 30,
		TextColor3 = 0,
		Text = 0,
		Outline = 2,
		Fit = 22,
		ZIndex = 4,
		Parent = 0
	}
	local textColor

	if legendary then
		textColor = Color3.fromRGB(255, 226, 122)
	else
		textColor = color.text
	end

	cardName.TextColor3 = textColor
	local text2 = if def then def.name else id
	cardName.Text = text2

	cardName.Parent = parent
	label(cardName)

	local branch = def and def.branch or ""
	local v11

	if def and not combo then
		v11 = comboPartner(id, self.matchView.cardLevels or {})
	end

	local text3 = `<font color="{hex(rarity.color)}">{rarityName}</font> <font color="#8E97AB">·</font> <font color="{v3[branch] or "#8E97AB"}">{string.upper(branch)}</font>` -- inferred equivalent call

	if combo then
		text3 = `{rainbowText("COMBO")} <font color="#8E97AB">·</font> <font color="{v3[branch] or "#8E97AB"}">{string.upper(branch)}</font>`
	elseif v11 then
		text3 = rainbowText(`Combo with {v11.name}`)
	end

	Kit.label({
		Name = "Kind",
		Position = UDim2.fromOffset(4, 34),
		Size = UDim2.fromOffset(214, 22),
		FontFace = font.heavy,
		TextSize = 21,
		RichText = true,
		Text = text3,
		Outline = 2,
		Fit = 17,
		ZIndex = 4,
		Parent = parent
	})
	local text4

	if def then
		local text = def.text
		text4 = string.gsub(text, "[%+%-]?%d+%%?", function(p3)
			return `<font color="#FFD23F">{p3}</font>`
		end, 1) or ""
	else
		text4 = ""
	end

	local v12 = def and levelLine(def, level)
	local label2 = Kit.label
	local cardText = {
		Name = "CardText",
		Position = UDim2.fromOffset(4, 58),
		Size = UDim2.fromOffset(214, 48),
		FontFace = font.bold,
		TextSize = 21,
		TextColor3 = color.text,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		RichText = true,
		Text = 0,
		Outline = 2,
		Fit = 17,
		ZIndex = 4,
		Parent = 0
	}

	if v12 then
		text4 = `{text4}\n{v12}`
	end

	cardText.Text = text4

	cardText.Parent = parent
	label2(cardText)

	local max = def and def.max or 1

	if max > 1 then
		local v13 = max * 16 + (max - 1) * 5
		local parent2 = Create("Frame", {
			Name = "Levels",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -4),
			Size = UDim2.fromOffset(v13 + 8 + 76, 22),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = parent
		})

		for i = 1, max do
			local v14 = {
				Position = UDim2.fromOffset((i - 1) * 21, 3),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = 0,
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = 0
			}
			local backgroundColor

			if i <= level then
				backgroundColor = color.accent
			elseif i == level + 1 then
				backgroundColor = color.text
			else
				backgroundColor = Color3.fromRGB(38, 43, 56)
			end

			v14.BackgroundColor3 = backgroundColor

			v14.Parent = parent2
			local color2

			if i == level + 1 then
				color2 = color.accent
			else
				color2 = color.panelEdge
			end

			local nextPip = Create("Frame", v14, { Create("UIStroke", {
					Color = color2,
					Thickness = i == level + 1 and 3 or 2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				}) })

			if i == level + 1 then
				card.nextPip = nextPip
			end
		end

		Kit.label({
			Position = UDim2.fromOffset(v13 + 8, 0),
			Size = UDim2.fromOffset(76, 22),
			FontFace = font.bold,
			TextSize = 21,
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = `Lv {level + 1}/{max}`,
			ZIndex = 5,
			Parent = parent2
		})
	end

	if legendary or combo then
		local parent2 = Create("Frame", {
			Name = "Shine",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = image2
		})

		card.shine = Create("UIGradient", {
			Rotation = 20,
			Offset = Vector2.new(-1.2, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.44, 1),
				NumberSequenceKeypoint.new(0.5, 0.2),
				NumberSequenceKeypoint.new(0.56, 1),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Parent = parent2
		})

		card.flash = Create("Frame", {
			Name = "Flash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(255, 246, 214),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 7,
			Parent = image2
		})
	end

	card.decor = {}

	if legendary then
		table.insert(card.decor, PixelUi.image("ui_pcard_legend_top", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0, PixelUi.ART_SCALE),
			Visible = false,
			ZIndex = 6,
			Parent = v7
		}))
	end

	local text = combo and "COMBO!" or not (level > 0) and "NEW" or `LV {level + 1}`
	local v13 = {
		Position = UDim2.fromOffset(166, -16),
		Size = UDim2.fromOffset(112, 34),
		ImageColor3 = 0,
		Visible = false,
		ZIndex = 6,
		Parent = 0
	}
	local imageColor2

	if level > 0 then
		imageColor2 = Color3.fromRGB(95, 208, 255)
	else
		imageColor2 = Color3.new(1, 1, 1)
	end

	v13.ImageColor3 = imageColor2

	v13.Parent = v7
	local parent2

	if combo then
		parent2 = rainbowPiece("ui_ribbon_rainbow", "ui_ribbon", v13)
	else
		parent2 = PixelUi.image("ui_ribbon", v13)
	end

	Kit.label({
		Size = UDim2.new(1, 0, 1, -4),
		FontFace = font.display,
		TextSize = 21,
		TextColor3 = color.textDark,
		Text = text,
		ZIndex = 7,
		Parent = parent2
	})

	table.insert(card.decor, parent2)

	if v11 then
		local v14 = Create("Frame", {
			Name = "ComboPartner",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(8, 4),
			Size = UDim2.fromOffset(56, 56),
			BackgroundColor3 = Color3.fromRGB(42, 40, 56),
			Visible = false,
			ZIndex = 6,
			Parent = v7
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

		if PixelUi.sprite("ui_ring_rainbow") then
			PixelUi.image("ui_ring_rainbow", {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 7,
				Parent = v14
			})
		else
			Create("UIStroke", { Thickness = 5, Color = Color3.new(1, 1, 1), Parent = v14 }, {
				Create("UIGradient", { Color = rainbowSequence(), Rotation = 45 })
			})
		end

		local icon = Kit.icon
		local v15

		if Kit.hasIcon(v11.icon) then
			v15 = v11.icon
		else
			v15 = v11.fallback
		end

		icon(v15, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(32, 32),
			ZIndex = 8,
			Parent = v14
		})

		card.partnerRing = v14
		table.insert(card.decor, v14)
	end

	if combo and def.combo then
		local parent3 = Create("Frame", {
			Name = "ComboParts",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, 8),
			Size = UDim2.fromOffset(120, 46),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 6,
			Parent = v7
		})

		for k, v14 in def.combo do
			local v15 = Cards.byId[v14]
			local v16 = v15 and v2[v15.rarity] or v2.Common
			local image3 = PixelUi.image("ui_card_tint", {
				Position = UDim2.fromOffset((k - 1) * 74, 0),
				Size = UDim2.fromOffset(46, 46),
				ImageColor3 = Color3.fromRGB(30, 34, 48),
				ZIndex = 6,
				Parent = parent3
			})

			PixelUi.image("ui_card_edge", {
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = v16.color,
				ZIndex = 7,
				Parent = image3
			})

			if not v15 then
				continue
			end

			local icon = Kit.icon
			local v17

			if Kit.hasIcon(v15.icon) then
				v17 = v15.icon
			else
				v17 = v15.fallback
			end

			icon(v17, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(38, 38),
				ZIndex = 8,
				Parent = image3
			})
		end

		Kit.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(28, 28),
			FontFace = font.display,
			TextSize = 26,
			Text = "+",
			Outline = 2,
			ZIndex = 8,
			Parent = parent3
		})

		table.insert(card.decor, parent3)
	end

	card.hoverEdge = PixelUi.image("ui_card_edge", {
		Position = UDim2.fromOffset(-6, -6),
		Size = UDim2.new(1, 12, 1, 12),
		ImageColor3 = Color3.new(1, 1, 1),
		Visible = false,
		ZIndex = 8,
		Parent = v7
	})

	card.pickedEdge = PixelUi.image("ui_card_selected", {
		Position = UDim2.fromOffset(-6, -6),
		Size = UDim2.new(1, 12, 1, 12),
		Visible = false,
		ZIndex = 8,
		Parent = v7
	})

	card.pickFlash = Create("Frame", {
		Name = "PickFlash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = v7
	})

	card.dim = Create("Frame", {
		Name = "Dim",
		Position = UDim2.fromOffset(-8, -20),
		Size = UDim2.new(1, 16, 1, 28),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 9,
		Parent = v6
	})

	if not (Kit.isTouch() or InputMode.isGamepad()) then
		card.key = Kit.keyBadge(tostring(p), {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, combo and 62 or 14),
			Size = UDim2.fromOffset(40, 40),
			TextSize = 22,
			ZIndex = 4,
			Parent = v6
		})
	end

	table.insert(self.connections, v6.Activated:Connect(function()
		self:choose(p)
	end))

	table.insert(self.connections, v6.MouseEnter:Connect(function()
		card.centerX = v6.AbsolutePosition.X + v6.AbsoluteSize.X / 2
		card.halfWidth = v6.AbsoluteSize.X / 2
		self:setHover(p)
	end))

	table.insert(self.connections, v6.MouseLeave:Connect(function()
		if self.hover == p then
			self:showHover(0)
		end
	end))

	table.insert(self.connections, v6.SelectionGained:Connect(function()
		self:setHover(p)
	end))

	return card
end

function CardPicker:setHover(sentHover: number)
	if self.picked or self.going then
		return
	end

	self:showHover(sentHover)

	if self.sentHover == sentHover then
		return
	end

	self.sentHover = sentHover
	self.matchView.request:FireServer("CardHover", { id = self.windowId, index = sentHover })
end

function CardPicker:showHover(hover: number)
	if hover ~= 0 and hover ~= self.hover and self.cards[hover] and self.cards[hover].front then
		local v5 = hover * 0.04 + 1

		if Sounds.has("CardHover") then
			Sounds.play("CardHover", 0.6, v5 or 1)
		end
	end

	self.hover = hover

	for k, card in self.cards do
		local hoverEdge = card.hoverEdge
		hoverEdge.Visible = k == hover and card.front and not self.picked
	end
end

function CardPicker:choose(p: number)
	if self.picked or self.going or not (self.root and self.cards[p]) then
		return
	end

	if self.age < self.readyAt then
		return
	end

	self.picked = self.data.cards[p]
	self.matchView.request:FireServer("CardPick", { id = self.windowId, index = p })

	if Sounds.has("CardPick") then
		Sounds.play("CardPick", 1, 1.15)
	else
		Sounds.play("Buy", 1, 1.15)
	end

	self:showPicked(p, true)
	self:refreshStatus()
end

function CardPicker:showPicked(pickedIndex: number, flag: boolean)
	self.pickedIndex = pickedIndex

	for k, card in self.cards do
		local v5 = k == pickedIndex
		card.pickedEdge.Visible = v5
		card.hoverEdge.Visible = false
		card.pickAt = not flag and -99 or self.age
		card.mine = v5

		if card.key then
			card.key.Visible = false
		end

		if v5 then
			local parent = Create("Frame", {
				Name = "Picked",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -18, 1, -18),
				Size = UDim2.fromOffset(56, 56),
				BackgroundColor3 = color.primary,
				BorderSizePixel = 0,
				ZIndex = 10,
				Parent = card.button
			}, {
				Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				Create("UIStroke", { Color = color.panelEdge, Thickness = 4 })
			})

			Kit.icon("check", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(36, 36),
				ZIndex = 11,
				Parent = parent
			})

			if flag then
				local create = Create("UIScale", { Scale = 2.2, Parent = parent })
				Kit.tween(create, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
				card.pickFlash.BackgroundTransparency = 0.15
				Kit.tween(card.pickFlash, 0.22, { BackgroundTransparency = 1 })
				local cardCenter, v6 = self:cardCenter(card)
				self:burst(cardCenter, v6, card.rarity.color, 14, 520)
				self:burst(cardCenter, v6, Color3.new(1, 1, 1), 6, 380)

				if card.level > 0 then
					self:levelUp(card)
				end

				if card.combo then
					self:comboBanner(card)
				elseif card.legendary then
					self:legendBanner()
				end
			end
		else
			card.dim.Visible = true
			card.dim.BackgroundTransparency = flag and 1 or 0.4
		end
	end
end

function CardPicker:levelUp(p)
	if Sounds.has("CardLevelUp") then
		Sounds.play("CardLevelUp", 1, 1.3)
	else
		Sounds.play("ComboTier", 1, 1.3)
	end

	if p.nextPip then
		p.nextPip.BackgroundColor3 = Color3.new(1, 1, 1)
		Kit.tween(p.nextPip, 0.35, { BackgroundColor3 = color.accent })
	end

	local label = Kit.label({
		Name = "LevelUp",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -24),
		Size = UDim2.fromOffset(310, 44),
		FontFace = font.display,
		TextSize = 36,
		TextColor3 = color.accent,
		Text = "LEVEL UP!",
		Outline = 3,
		ZIndex = 12,
		Parent = p.button
	})

	local create = Create("UIScale", { Scale = 0.4, Parent = label })
	Kit.tween(create, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
	Kit.tween(label, 0.9, { Position = UDim2.new(0.5, 0, 0, -64), TextTransparency = 1 })
	local uiStroke = label:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		Kit.tween(uiStroke, 0.9, { Transparency = 1 })
	end
end

function CardPicker:legendBanner()
	self.title.Visible = false
	self.banner.Visible = true
	self.bannerAt = self.age
	self.bannerScale.Scale = 0.3
	Kit.tween(self.bannerScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	self.shakeUntil = self.age + 0.35

	if Sounds.has("CardLegendary") then
		Sounds.play("CardLegendary", 1, 1.1)
	else
		Sounds.play("ComboTier", 1, 1.1)
	end
end

function CardPicker:comboBanner(p)
	self.title.Visible = false
	self.banner.Visible = true
	self.bannerAt = self.age
	self.bannerText.Text = `{rainbowText("COMBO!")} {rainbowText(string.upper(p.def.name) .. "!")}`
	self.bannerRays.ImageColor3 = Color3.new(1, 1, 1)
	self.bannerScale.Scale = 0.3
	Kit.tween(self.bannerScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	self.shakeUntil = self.age + 0.35
	local cardCenter, v5 = self:cardCenter(p)

	self:burst(cardCenter, v5, v4[2], 6, 560)
	self:burst(cardCenter, v5, v4[4], 6, 560)
	self:burst(cardCenter, v5, v4[6], 6, 560)

	if Sounds.has("CardCombo") then
		Sounds.play("CardCombo", 1, 1.15)
	else
		Sounds.play("CardLegendary", 1, 1.15)
	end
end

function CardPicker:cardCenter(p)
	return self.rootWidth / 2 + p.x + 135, self.cardsY + 144
end

function CardPicker:burst(p: number, p2: number, backgroundColor: Color3, p3: number, p4: number)
	for _ = 1, p3 do
		if #self.particles >= 40 then
			break
		end

		local v5 = math.random() * 3.141592653589793 * 2
		local v6 = p4 * (0.45 + math.random() * 0.55)
		local v7 = math.random() < 0.3 and 12 or 8
		local frame = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(p, p2),
			Size = UDim2.fromOffset(v7, v7),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = 20,
			Parent = self.root
		})

		table.insert(self.particles, {
			frame = frame,
			x = p,
			y = p2,
			vx = math.cos(v5) * v6,
			vy = math.sin(v5) * v6 - 160,
			age = 0,
			life = 0.45 + math.random() * 0.3
		})
	end
end

function CardPicker:updateParticles(p: number)
	local particles = self.particles

	for i = #particles, 1, -1 do
		local particle = particles[i]
		particle.age += p

		if particle.age >= particle.life then
			particle.frame:Destroy()
			particles[i] = particles[#particles]
			particles[#particles] = nil
		else
			particle.vy += p * 900
			particle.x += particle.vx * p
			particle.y += particle.vy * p
			particle.frame.Position = UDim2.fromOffset(particle.x, particle.y)
			particle.frame.BackgroundTransparency = particle.age / particle.life
		end
	end
end

function CardPicker:setStatus(p)
	if p.id == self.windowId then
		self:refreshStatus(p.picked)
	end
end

function CardPicker:refreshStatus(pickedSlots)
	if not self.root then
		return
	end

	if typeof(pickedSlots) == "table" then
		self.pickedSlots = pickedSlots
	end

	local set = {}

	for _, v5 in self.pickedSlots or {} do
		set[v5] = true
	end

	if self.picked then
		set[self.matchView.slot] = true
	end

	for k, face in self.faces do
		face.done.Visible = set[k] == true
		face.thinking.Visible = not set[k]
	end

	local text = ""

	if self.going then
		text = self.status.Text
	elseif self.picked and self.data.auto then
		local v5 = Cards.byId[self.picked]
		local v6 = if v5 then v5.name else self.picked
		text = `Picked for you: {v6}`
	elseif self.picked or not self.data.cards then
		local v5 = {}

		for _, v6 in typeof(self.data.waiting) ~= "table" and {} or self.data.waiting do
			if set[v6] or v6 == self.matchView.slot then
				continue
			end

			table.insert(v5, self.matchView.players:getName(v6))
		end

		if #v5 == 1 then
			text = `Waiting for {v5[1]}…`
		elseif #v5 > 1 then
			text = `Waiting for {#v5} players…`
		else
			text = "Get ready…"
		end
	end

	self.status.Text = text
end

function CardPicker:go(data)
	if not self.root or data.id ~= self.windowId then
		return
	end

	self.going = true

	if self.unregister then
		self.unregister()
		self.unregister = nil
	end

	self:flyToBuild(data)

	for _, card in self.cards do
		card.button.Visible = false
	end

	for _, face in self.faces do
		face.thinking.Visible = false
	end

	local hud = self.matchView.hud

	for k, v5 in data.picks or {} do
		local v6 = tonumber(k)
		local v7 = Cards.byId[v5]

		if not v6 or v6 == self.matchView.slot or not v7 or v7.rarity ~= "Legendary" and not isCombo(v7) then -- inferred equivalent call
			continue
		end

		if hud.teamLegendary then
			hud:teamLegendary(v6, v5)
		end

		local face = self.faces[v6]

		if not face then
			continue
		end

		face.ring.Visible = true

		if not isCombo(v7) or face.ring:FindFirstChildOfClass("UIGradient") then -- inferred equivalent call
			continue
		end

		local uiStroke = face.ring:FindFirstChildOfClass("UIStroke")

		if not uiStroke then
			continue
		end

		uiStroke.Color = Color3.new(1, 1, 1)
		Create("UIGradient", { Color = rainbowSequence(), Rotation = 45, Parent = uiStroke })
	end

	self.timer.Visible = false
	self.hintLabel.Visible = false
	self.title.Visible = false

	if self.bannerAt then
		self.banner.Visible = true
	end

	self.goLabel.Text = data.ready and "GET READY!" or "GO!"
	local goLabel = self.goLabel
	local textColor = if data.ready then color.alert else color.wave
	goLabel.TextColor3 = textColor
	self.goLabel.Visible = true
	self.goScale.Scale = 1.6
	Kit.tween(self.goScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	local v5 = data.picks and data.picks[tostring(self.matchView.slot)]
	local v6 = v5 and Cards.byId[v5]
	local status = self.status
	local text

	if v6 and not self.picked then
		text = `Picked for you: {v6.name}`
	else
		text = not v6 and "" or v6.name
	end

	status.Text = text
	self.status.Position = UDim2.fromOffset(0, self.cardsY + 144 + 80)
	Sounds.play("ComboTier", 1, 1.2)
end

function CardPicker:flyToBuild(p)
	local v5 = p.picks and p.picks[tostring(self.matchView.slot)]
	local v6 = v5 and Cards.byId[v5]
	local hud = self.matchView.hud

	if not (v6 and hud.buildTileCenter) then
		return
	end

	local tileCenter, v7 = hud:buildTileCenter(v5)

	if not tileCenter then
		return
	end

	local v8 = nil

	for _, card in self.cards do
		if card.id == v5 then
			v8 = card
		end
	end

	local v9, v10

	if v8 then
		v9, v10 = self:cardCenter(v8)
	else
		v9 = self.rootWidth / 2
		v10 = self.cardsY + 144
	end

	local v11

	if v8 == nil then
		v11 = false
	else
		v11 = v8.level > 0
	end

	local v12 = v2[v6.rarity] or v2.Common
	local parent = Create("Frame", {
		Name = "CardFly",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(v9, v10),
		Size = UDim2.fromOffset(96, 96),
		BackgroundTransparency = 1,
		ZIndex = 68,
		Parent = hud.root
	})

	Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.9, 1.9),
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageColor3 = v12.color,
		ImageTransparency = 0.25,
		Parent = parent
	})

	local icon = Kit.icon
	local v13 = if Kit.hasIcon(v6.icon) then v6.icon else v6.fallback
	icon(v13, { Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = parent })

	local v14 = os.clock() + 0.12
	local renderSteppedConnection = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local v15 = (os.clock() - v14) / 0.45

		if v15 < 0 then
			return
		end

		if v15 >= 1 then
			renderSteppedConnection:Disconnect()
			self.flights[renderSteppedConnection] = nil
			parent:Destroy()

			if Sounds.has("CardSlot") then
				Sounds.play("CardSlot", 1, 1)
			end

			hud:popBuildTile(v5, v11)
		else
			local v16 = v15 * v15 * (3 - 2 * v15)
			local v17 = v9 + (tileCenter - v9) * v16
			local v18 = v10 + (v7 - v10) * v16 - 480 * v15 * (1 - v15)
			local v19 = 96 + -60 * v16
			parent.Position = UDim2.fromOffset(v17, v18)
			parent.Size = UDim2.fromOffset(v19, v19)
		end
	end)
	self.flights[renderSteppedConnection] = parent
end

function CardPicker:update(p: number)
	if not self.root then
		return
	end

	self.age += p
	local age = self.age

	if not self.going then
		self.timeLeft = math.max(0, self.timeLeft - p)
		self.bar.set(self.timeLeft / math.max(self.limit - Cards.barHold, 0.01))
		local timeLeft = math.ceil(self.timeLeft)

		if timeLeft ~= self.shownSeconds then
			if
				self.shownSeconds
				and timeLeft < self.shownSeconds
				and timeLeft <= 3
				and timeLeft > 0
				and not self.picked
			then
				local v5 = (3 - timeLeft) * 0.08 + 1

				if Sounds.has("CardTick") then
					Sounds.play("CardTick", 0.8, v5 or 1)
				end
			end

			self.shownSeconds = timeLeft
			self.seconds.Text = tostring(timeLeft)
			local seconds = self.seconds
			local textColor

			if timeLeft <= 3 then
				textColor = color.deny
			else
				textColor = color.wave
			end

			seconds.TextColor3 = textColor
		end
	end

	local x

	if not (self.hover == 0 or InputMode.isGamepad()) then
		x = UserInputService:GetMouseLocation().X
	end

	for _, card in self.cards do
		self:animateCard(card, age, p, x)
	end

	self:updateParticles(p)

	if age < self.shakeUntil then
		local v5 = 7 * (self.shakeUntil - age) / 0.35
		self.root.Position = UDim2.fromOffset((math.random() - 0.5) * 2 * v5, (math.random() - 0.5) * 2 * v5)
	elseif self.root.Position ~= UDim2.new() then
		self.root.Position = UDim2.new()
	end

	if self.bannerAt then
		self.bannerRays.Rotation = age * 18 * 2 % 360

		if age - self.bannerAt > 1.1 and not self.going then
			self.bannerAt = nil
			self.banner.Visible = false
			self.title.Visible = true
		end
	end
end

function CardPicker:animateCard(state, p: number, p2: number, p3: number?)
	local revealAt = state.revealAt

	local v5 = revealAt < 0 and 1 or math.clamp((p - (state.index - 1) * 0.08) / 0.3, 0, 1)

	if v5 > 0 and not state.dealt then
		state.dealt = true

		if revealAt >= 0 then
			local v6 = 1 + state.index * 0.06

			if Sounds.has("CardDeal") then
				Sounds.play("CardDeal", 0.8, v6 or 1)
			end
		end
	end

	local width, flag

	if revealAt < 0 or revealAt + 0.2 <= p then
		width = 1
		flag = true
	elseif p < revealAt then
		width = 1
		flag = false
	elseif p < revealAt + 0.1 then
		width = 1 - (p - revealAt) / 0.1
		flag = false
	else
		width = (p - revealAt - 0.1) / 0.1
		flag = true
	end

	if revealAt >= 0 and revealAt <= p and not state.flipped then
		state.flipped = true
		local v6 = 1 + state.index * 0.05

		if Sounds.has("CardFlip") then
			Sounds.play("CardFlip", 0.8, v6 or 1)
		end
	end

	if width ~= state.width then
		state.width = width
		state.flip.Size = UDim2.fromScale(math.max(width, 0.02), 1)
		local edgeLine = state.edgeLine
		edgeLine.Visible = width < 0.14 and revealAt <= p and p < revealAt + 0.2
	end

	if flag ~= state.front then
		state.front = flag
		state.back.Visible = not flag
		state.frontFace.Visible = flag

		for _, v6 in state.decor do
			v6.Visible = flag
		end

		if flag and revealAt >= 0 then
			self:reveal(state)
		end

		if flag and self.hover == state.index then
			self:showHover(state.index)
		end
	end

	local v6

	if self.hover == state.index then
		v6 = flag and not self.picked
	else
		v6 = false
	end

	state.hover += ((v6 and 1 or 0) - state.hover) * math.min(1, p2 * 14)
	local hover = state.hover
	local v7 = (not flag or self.picked) and 0 or math.sin(p * 2.4 + state.index * 1.9) * 2

	local v8 = not (v6 and p3 and state.centerX) and 0
		or math.clamp((p3 - state.centerX) / math.max(state.halfWidth or 1, 1), -1, 1) * 2.5

	local v9 = 1
	local v10 = 0

	if state.pickAt then
		local v11 = p - state.pickAt

		if state.mine then
			if v11 < 0.06 then
				v9 = 1 - 0.06 * (v11 / 0.06)
			elseif v11 < 0.16 then
				v9 = 0.94 + 0.18 * ((v11 - 0.06) / 0.1)
			elseif v11 < 0.3 then
				v9 = 1.12 - 0.04 * ((v11 - 0.16) / 0.14)
			else
				v9 = 1.08
			end
		else
			local v12 = math.clamp(v11 / 0.25, 0, 1)
			v10 = v12 * 46
			state.dim.BackgroundTransparency = 1 - v12 * 0.6
		end
	end

	local v11 = (self.picked or self.going or not (self.timeLeft <= 3 and flag)) and 1
		or math.max(0, (math.sin(p * 12))) * 0.03 + 1

	local v12 = not state.revealPopAt and 1 or math.max(0, 1 - (p - state.revealPopAt) / 0.25) * 0.08 + 1

	local pop = state.pop
	pop.Scale = (backOut(v5) * 0.15 + 0.85) * v9 * v11 * v12 -- inferred equivalent call
	local button = state.button
	button.Position = UDim2.new(0.5, state.x, 0, self.cardsY - (1 - backOut(v5)) * 70 + v10) -- inferred equivalent call
	state.lift.Position = UDim2.fromOffset(0, -10 * hover + v7)
	state.liftScale.Scale = 1 + 0.05 * hover
	state.lift.Rotation = v8 * hover
	state.glow.ImageTransparency = state.rarity.glow - 0.3 * hover * (math.sin(p * 7) * 0.5 + 0.5)

	if state.combo then
		self:animateCombo(state, p, flag)
		return
	end

	if not state.legendary then
		return
	end

	if flag or not (p >= 0.3) then
		if flag and state.button.Rotation ~= 0 then
			state.button.Rotation = 0
		end
	else
		if not state.charging then
			state.charging = true

			if Sounds.has("CardLegendaryCharge") then
				Sounds.play("CardLegendaryCharge", 1, 1)
			end
		end

		local v13 = math.clamp((p - 0.3) / (revealAt - 0.3), 0, 1)
		state.button.Rotation = math.sin(p * 55) * 4 * v13
		state.backEdge.ImageColor3 = v2.Legendary.color:Lerp(Color3.new(1, 1, 1), v13 * 0.6)
		state.aura.ImageTransparency = 1 - v13 * 0.6
	end

	if flag then
		local v13 = revealAt < 0 and 99 or p - revealAt - 0.1
		state.flash.BackgroundTransparency = math.clamp(v13 / 0.45, 0, 1)
		state.rays.ImageTransparency = 0.55 - math.clamp(1 - v13 / 0.6, 0, 1) * 0.35
		state.rays.Rotation = p * 18 % 360
		state.aura.ImageTransparency = 0.55
		local v14 = p % 2.6 / 0.5
		state.shine.Offset = Vector2.new(not (v14 < 1) and 1.2 or v14 * 2.4 + -1.2, 0)

		for k, sparkle in state.sparkles do
			sparkle.ImageTransparency = 0.5 - math.cos(p * 4 + k * 2.1) * 0.5
		end
	end
end

function CardPicker:animateCombo(state, p: number, flag: boolean)
	local revealAt = state.revealAt

	if flag or not (revealAt >= 0 and p >= 0.3) then
		if flag then
			if state.button.Rotation ~= 0 then
				state.button.Rotation = 0
			end

			for _, flyer in state.flyers do
				flyer.Visible = false
			end

			local v5 = revealAt < 0 and 99 or p - revealAt - 0.1
			state.flash.BackgroundTransparency = math.clamp(v5 / 0.45, 0, 1)
			state.aura.ImageTransparency = 0.5
			state.aura.Rotation = p * 30 % 360
			local v6 = p % 2.6 / 0.5
			state.shine.Offset = Vector2.new(not (v6 < 1) and 1.2 or v6 * 2.4 + -1.2, 0)

			for k, sparkle in state.sparkles do
				sparkle.ImageTransparency = 0.5 - math.cos(p * 4 + k * 2.1) * 0.5
			end

			if state.partnerRing then
				state.partnerRing.Rotation = 0
			end
		end
	else
		local v5 = math.clamp((p - 0.3) / (revealAt - 0.3), 0, 1)
		state.button.Rotation = math.sin(p * 50) * 3 * v5
		state.aura.ImageTransparency = 1 - v5 * 0.6
		local v6 = math.clamp((p - (revealAt - 0.42)) / 0.42, 0, 1)

		for k, flyer in state.flyers do
			flyer.Visible = v6 > 0 and v6 < 1
			local v7 = k == 1 and -1 or 1
			flyer.Position = UDim2.new(0.5, v7 * 230 * (1 - v6 * v6), 0.45, 0)
		end

		if v6 >= 1 and not state.clashed then
			state.clashed = true
			local cardCenter, v7 = self:cardCenter(state)
			self:burst(cardCenter, v7 - 18, Color3.new(1, 1, 1), 10, 480)

			if Sounds.has("CardComboClash") then
				Sounds.play("CardComboClash", 1, 1)
			end
		end
	end
end

function CardPicker:reveal(state)
	local rarityName = state.rarityName
	local cardCenter, v5 = self:cardCenter(state)

	if rarityName == "Rare" then
		self:burst(cardCenter, v5, state.rarity.color, 10, 420)

		if Sounds.has("CardShineRare") then
			Sounds.play("CardShineRare", 1, 1)
		end
	elseif rarityName == "Epic" then
		self:burst(cardCenter, v5, state.rarity.color, 16, 520)
		state.revealPopAt = self.age

		if Sounds.has("CardShineEpic") then
			Sounds.play("CardShineEpic", 1, 1)
		end
	elseif rarityName == "Combo" then
		for i = 1, #v4 do
			self:burst(cardCenter, v5, v4[i], 4, 600)
		end

		if Sounds.has("CardCombo") then
			Sounds.play("CardCombo", 1, 1)
		else
			Sounds.play("CardLegendary", 1, 1)
		end
	elseif rarityName == "Legendary" then
		self:burst(cardCenter, v5, state.rarity.color, 22, 640)

		if Sounds.has("CardLegendary") then
			Sounds.play("CardLegendary", 1, 1)
		else
			Sounds.play("ComboTier", 1, 1)
		end
	end
end

function CardPicker:close()
	for _, connection in self.connections do
		connection:Disconnect()
	end

	table.clear(self.connections)

	if self.unregister then
		self.unregister()
		self.unregister = nil
	end

	if self.root then
		self.root:Destroy()
		self.root = nil
	end

	if self.overlay then
		self.overlay:Destroy()
		self.overlay = nil
	end

	self.cards = {}
	self.faces = {}
	self.particles = {}
	self.data = nil
	self.sentHover = nil
	self.pickedSlots = nil
	self.pickedIndex = nil
	self.bannerAt = nil
end

function CardPicker:destroy()
	self:close()

	for connection, flight in self.flights do
		connection:Disconnect()
		flight:Destroy()
	end

	table.clear(self.flights)
end

return CardPicker