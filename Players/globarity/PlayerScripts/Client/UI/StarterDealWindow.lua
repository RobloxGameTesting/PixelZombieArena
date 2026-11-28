local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Look = require(script.Parent.Parent.Look)
local LowEnd = require(script.Parent.Parent.LowEnd)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local StarterDeal = require(script.Parent.StarterDeal)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)

local font = Style.font
local color = Color3.fromRGB(20, 16, 28)

local _ = { x = 24, y = 70, w = 488, h = 446 }
local _ = { x = 4, y = 66 }
local _ = { x = 536, y = 104, row = 70 }

local StarterDealWindow = {}
StarterDealWindow.__index = StarterDealWindow

local v = {
	{ 138, 82, 168 },
	{ 108, 64, 146 },
	{ 82, 52, 122 },
	{ 60, 44, 98 },
	{ 42, 40, 76 },
	{ 30, 34, 62 }
}

local v2 = nil
local v3 = false
local function bakeBackdrop(x: number, y: number)
	if v2 or v3 then
		return v2
	end

	local editable = PixelArt.newEditable(Vector2.new(122, 111), "StarterDealBackdrop")

	if not editable then
		v3 = true
		return nil
	end

	local buf = buffer.create(54168)
	local v4 = x / 4
	local v5 = y / 4

	for i = 0, 110 do
		for j = 0, 121 do
			local v6 = (j - v4) / 75.64
			local v7 = (i - v5) / 86.58
			local v8 = math.min(0.999, (math.sqrt(v6 * v6 + v7 * v7))) * (#v - 0.5)
			local v9 = math.floor(v8)

			if v8 - v9 > 0.55 and (j + i) % 2 == 0 then
				v9 += 1
			end

			local v10 = v[math.min(#v, v9 + 1)]
			local v11 = (i * 122 + j) * 4
			buffer.writeu8(buf, v11, v10[1])
			buffer.writeu8(buf, v11 + 1, v10[2])
			buffer.writeu8(buf, v11 + 2, v10[3])
			buffer.writeu8(buf, v11 + 3, 255)
		end
	end

	editable:WritePixelsBuffer(Vector2.zero, Vector2.new(122, 111), buf)
	v2 = editable
	return editable
end

local function art(p: string, p2)
	local sprite = PixelUi.sprite(p)

	if not sprite then
		return nil
	end

	local frame = sprite.frames[1]
	local anchor = sprite.anchor or { 0, 0 }
	local image = PixelUi.image(p, p2)
	image.Size = UDim2.fromOffset(frame[3] * 4, frame[4] * 4)
	image.AnchorPoint = Vector2.new(anchor[1] / frame[3], anchor[2] / frame[4])
	image.ScaleType = Enum.ScaleType.Stretch
	return image
end

local function pointOf(p: string, key: string) -- 3 equivalent calls inferred from this helper
	local sprite = PixelUi.sprite(p)
	local v4 = sprite and sprite.points and sprite.points[key]

	if typeof(v4) == "table" and v4[1] then
		return v4[1], v4[2]
	end

	return 60, 40
end

function StarterDealWindow.new(p, lobbyView)
	local self = setmetatable({}, StarterDealWindow)
	self.lobbyView = lobbyView
	self.connections = lobbyView.connections
	self.touch = Kit.isTouch()
	self.time = 0
	self:build(p)
	return self
end

function StarterDealWindow:build(parent)
	local touch = self.touch
	local overlay = Kit.overlay({
		Name = "StarterDeal",
		Visible = false,
		ZIndex = 50,
		Parent = parent
	})
	self.overlay = overlay

	Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		Parent = overlay
	}).Activated:Connect(function()
		self:close()
	end)
	local v4 = Create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(880, 588),
		BackgroundTransparency = 1,
		Active = true,
		Parent = overlay
	})

	self.root = v4
	local scale = Create("UIScale", { Parent = v4 })
	self.scale = scale
	Kit.fit(scale, overlay, Vector2.new(880, 596), touch and 6 or 16, touch and 1.6 or 1.15, self.connections)

	local parent2 = Create("Frame", {
		Name = "Panel",
		Position = UDim2.fromOffset(4, 52),
		Size = UDim2.fromOffset(872, 532),
		BackgroundColor3 = Color3.fromRGB(28, 32, 51),
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = v4
	}, { Create("UIStroke", {
			Color = color,
			Thickness = 7,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	Create("Frame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = parent2
	}, { Create("UIStroke", {
			Color = Color3.fromRGB(232, 184, 74),
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local parent3 = Create("Frame", {
		Name = "Stage",
		Position = UDim2.fromOffset(20, 66),
		Size = UDim2.fromOffset(488, 446),
		BackgroundColor3 = Color3.fromRGB(35, 42, 68),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = parent2
	})
	local v5, v6 = pointOf("deal_popup_body", "mouth") -- inferred equivalent call
	local vector2 = Vector2.new(4 + v5 * 4, 66 + v6 * 4)
	self.mouth = vector2
	local v7 = bakeBackdrop(vector2.X, vector2.Y)

	if v7 then
		local create = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ResampleMode = Enum.ResamplerMode.Pixelated,
			ZIndex = 1,
			Parent = parent3
		})

		create.ImageContent = Content.fromObject(v7)
	end

	local v8 = art("deal_popup_rays", {
		Position = UDim2.fromOffset(vector2.X, vector2.Y),
		ZIndex = 2,
		Parent = parent3
	})
	self.rays = v8
	self.raysScale = v8 and Create("UIScale", { Parent = v8 })

	self.body = art("deal_popup_body", {
		Position = UDim2.fromOffset(244, 382),
		ZIndex = 4,
		Parent = parent3
	})

	local lid = art("deal_popup_lid", { ZIndex = 5, Parent = parent3 })

	if lid then
		lid.Position = UDim2.fromOffset(408, 382)
	end

	self.lid = lid
	self.lidRest = lid and lid.Position

	self.items = {}

	for _, v9 in {
		{ key = "money", icon = "icon_money" },
		{ key = "ticket", icon = "icon_reviveTicket" },
		{ key = "boost", icon = "icon_diamondBoost" }
	} do
		local v10, v11 = pointOf("deal_popup_body", v9.key) -- inferred equivalent call
		local vector2_2 = Vector2.new(4 + v10 * 4, 66 + v11 * 4)
		local v12 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			Size = UDim2.fromOffset(96, 96),
			BackgroundColor3 = Color3.fromRGB(58, 38, 92),
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = parent3
		}, { Create("UICorner", { CornerRadius = Style.radius.round }) })

		local v13 = art(v9.icon, { Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = v12 })

		if v13 then
			v13.AnchorPoint = Vector2.new(0.5, 0.5)
		end

		table.insert(self.items, {
			holder = v12,
			spot = vector2_2,
			scale = Create("UIScale", { Parent = v12 })
		})
	end

	local v9, v10 = pointOf("deal_popup_body", "stand") -- inferred equivalent call
	self.stand = Create("Frame", {
		Position = UDim2.fromOffset(4 + v9 * 4, 66 + v10 * 4),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = parent3
	})

	self.burstLayer = Create("Frame", {
		Name = "Burst",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = v4
	})

	local parent4 = art("deal_ribbon", {
		Position = UDim2.fromOffset(440, 52),
		ZIndex = 3,
		Parent = v4
	})
	local sprite = PixelUi.sprite("deal_ribbon")
	local text = sprite and sprite.points and sprite.points.text

	if parent4 and typeof(text) == "table" then
		StoreCards.text({
			Position = UDim2.fromOffset(text.x * 4, text.y * 4 - 4),
			Size = UDim2.fromOffset(text.w * 4, text.h * 4 + 8),
			FontFace = font.display,
			Text = "STARTER DEAL",
			TextColor3 = Color3.fromRGB(255, 226, 122),
			Fit = 20,
			ZIndex = 2,
			Parent = parent4
		}, 38, 4)
	else
		StoreCards.text({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(440, 52),
			Size = UDim2.fromOffset(420, 56),
			FontFace = font.display,
			Text = "STARTER DEAL",
			TextColor3 = Color3.fromRGB(255, 226, 122),
			ZIndex = 3,
			Parent = v4
		}, 40, 4)
	end

	local parent5 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(440, 128),
		Size = UDim2.fromOffset(touch and 240 or 210, touch and 44 or 38),
		BackgroundColor3 = Color3.fromRGB(227, 38, 58),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = v4
	}, { Create("UIStroke", {
			Color = color,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	self.timer = StoreCards.text({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "",
		Fit = 14,
		ZIndex = 4,
		Parent = parent5
	}, touch and 30 or 24, 3)

	local parent6 = Create("TextButton", {
		Position = UDim2.fromOffset(814, 66),
		Size = UDim2.fromOffset(touch and 56 or 46, touch and 56 or 46),
		BackgroundColor3 = Color3.fromRGB(227, 38, 58),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		SelectionOrder = 100,
		ZIndex = 4,
		Parent = v4
	}, { Create("UIStroke", {
			Color = color,
			Thickness = 4,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	if touch then
		parent6.Position = UDim2.fromOffset(806, 62)
	end

	StoreCards.text({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "X",
		ZIndex = 5,
		Parent = parent6
	}, touch and 38 or 32, 3)

	parent6.Activated:Connect(function()
		Sounds.play("UIClick")
		self:close()
	end)

	self:buildList(v4)
	Gamepad.register(v4, {
		back = function()
			self:close()
		end,
		priority = 12
	})
end

function StarterDealWindow:buildList(parent)
	local touch = self.touch
	local v4 = touch and 40 or 32
	local v5 = touch and 22 or 16

	for k, v6 in {
		{ qty = "15,000", name = "Money", icon = "icon_money", scale = 4 },
		{ qty = "x3", name = "Revive Tickets", icon = "icon_reviveTicket", scale = 3 },
		{ qty = "x1", name = "Diamond Boost", icon = "icon_diamondBoost", scale = 3 },
		{
			qty = "Bunny Ears",
			name = "FREE · first purchase gift",
			icon = "icon_item_hat_bunnyears",
			scale = 2,
			gift = true
		}
	} do
		local v7 = 152 + (k - 1) * 70
		local v8 = {
			Position = UDim2.fromOffset(536, v7),
			Size = UDim2.fromOffset(320, 62),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = 0
		}
		local backgroundColor

		if v6.gift then
			backgroundColor = Color3.fromRGB(74, 42, 114)
		else
			backgroundColor = Color3.fromRGB(38, 46, 74)
		end

		v8.BackgroundColor3 = backgroundColor

		v8.Parent = parent
		local parent2 = Create("Frame", v8, {
			Create("UIStroke", {
				Color = color,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		local v9 = {
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.new(1, -6, 0, 5),
			BackgroundColor3 = 0,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = 0
		}
		local backgroundColor2

		if v6.gift then
			backgroundColor2 = Color3.fromRGB(106, 62, 156)
		else
			backgroundColor2 = Color3.fromRGB(50, 59, 94)
		end

		v9.BackgroundColor3 = backgroundColor2

		v9.Parent = parent2
		Create("Frame", v9)

		local sprite = PixelUi.sprite(v6.icon)

		if sprite then
			local frame = sprite.frames[1]
			local image = PixelUi.image(v6.icon, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(40, 31),
				Size = UDim2.fromOffset(frame[3] * v6.scale, frame[4] * v6.scale),
				ZIndex = 4,
				Parent = parent2
			})

			image.ScaleType = Enum.ScaleType.Stretch
		end

		local text = StoreCards.text
		local v10 = {
			Position = UDim2.fromOffset(80, 2),
			Size = UDim2.fromOffset(232, touch and 38 or 34),
			FontFace = font.display,
			Text = v6.qty,
			TextColor3 = 0,
			TextXAlignment = 0,
			Fit = 18,
			ZIndex = 4,
			Parent = 0
		}
		local textColor

		if v6.gift then
			textColor = Color3.fromRGB(255, 208, 230)
		else
			textColor = Color3.new(1, 1, 1)
		end

		v10.TextColor3 = textColor
		v10.TextXAlignment = Enum.TextXAlignment.Left

		v10.Parent = parent2
		local v11

		if v6.gift then
			v11 = v4 - 6
		else
			v11 = v4
		end

		local giftQty = text(v10, v11, 3)

		local text2 = StoreCards.text
		local v12 = {
			Position = UDim2.fromOffset(80, 36),
			Size = UDim2.fromOffset(232, touch and 24 or 20),
			FontFace = font.bold,
			Text = v6.name,
			TextColor3 = 0,
			TextXAlignment = 0,
			Fit = 12,
			ZIndex = 4,
			Parent = 0
		}
		local textColor2

		if v6.gift then
			textColor2 = Color3.fromRGB(255, 226, 122)
		else
			textColor2 = Color3.fromRGB(201, 196, 222)
		end

		v12.TextColor3 = textColor2
		v12.TextXAlignment = Enum.TextXAlignment.Left

		v12.Parent = parent2
		local giftName = text2(v12, v5, 2)

		if not v6.gift then
			continue
		end

		self.giftName = giftName
		self.giftQty = giftQty
	end

	local v6 = Create("Frame", {
		Position = UDim2.fromOffset(536, 442),
		Size = UDim2.fromOffset(320, 34),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = parent
	})

	self.worthRow = v6
	StoreCards.text({
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.fromOffset(120, 34),
		FontFace = font.bold,
		Text = "Normally",
		TextColor3 = Color3.fromRGB(201, 196, 222),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 4,
		Parent = v6
	}, self.touch and 24 or 20, 3)
	local text = StoreCards.text({
		Position = UDim2.fromOffset(160, 0),
		Size = UDim2.fromOffset(62, 34),
		FontFace = font.display,
		Text = "",
		TextColor3 = Color3.fromRGB(201, 196, 222),
		ZIndex = 4,
		Parent = v6
	}, self.touch and 28 or 24, 3)
	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.9, 0, 0, 4),
		BackgroundColor3 = Color3.fromRGB(255, 58, 74),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = text
	})

	self.worth = text
	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(230, 0),
		Size = UDim2.fromOffset(90, 34),
		BackgroundColor3 = Color3.fromRGB(227, 38, 58),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = v6
	}, { Create("UIStroke", {
			Color = color,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	self.save = StoreCards.text({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.heavy,
		Text = "",
		Fit = 11,
		ZIndex = 5,
		Parent = parent2
	}, 17, 2)

	local buyButton = StoreCards.buyButton({
		Position = UDim2.fromOffset(536, 488),
		Size = UDim2.fromOffset(320, 76),
		TextSize = 42,
		IconSize = 42,
		SelectionOrder = -5,
		ZIndex = 3,
		Parent = parent
	}, function()
		if StarterDeal.active() then
			Purchases.prompt("StarterDeal", "StarterDeal")
		end
	end)
	self.buy = buyButton
	buyButton.face.ClipsDescendants = true
	self.shine = Create("Frame", {
		Position = UDim2.fromOffset(-40, 0),
		Size = UDim2.new(0, 22, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = buyButton.face
	})
end

function StarterDealWindow:giftLook()
	local clone = table.clone(Look.get())
	local v4

	if self.profile == nil or self.profile.costumes == nil then
		v4 = false
	else
		v4 = self.profile.costumes.hat_bunnyears == true
	end

	if not v4 and Costumes.itemOf("hat_bunnyears") ~= nil then
		clone.hat = "hat_bunnyears"
		clone.hatColor = nil
	end

	return clone
end

function StarterDealWindow:refresh()
	local formatted = `Ends in {StarterDeal.text()}`

	if self.timer.Text ~= formatted then
		self.timer.Text = formatted
	end

	local price = Purchases.price("StarterPack")
	local price2 = Purchases.price("StarterDeal")
	local priceText = StoreCards.priceText("StarterDeal")

	if self.buy.label.Text ~= priceText then
		self.buy.setText(priceText)
	end

	self.worthRow.Visible = price2 < price
	self.worth.Text = withCommas(price)
	self.save.Text = `SAVE {math.floor((1 - price2 / math.max(price, 1)) * 100 + 0.5)}%`
	local v4

	if self.profile == nil or self.profile.costumes == nil then
		v4 = false
	else
		v4 = self.profile.costumes.hat_bunnyears == true
	end

	if self.giftName then
		self.giftName.Text = v4 and "Already yours" or "FREE · first purchase gift"
	end
end

function StarterDealWindow:playOpen()
	self.openedAt = self.time
	local mouth = self.mouth

	if self.raysScale then
		self.raysScale.Scale = 0
		Kit.tween(self.raysScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	if self.lid and self.lidRest then
		self.lid.Position = UDim2.fromOffset(mouth.X + 20, mouth.Y - 16)
		self.lid.Rotation = -20
		task.delay(0.12, function()
			Kit.tween(
				self.lid,
				0.32,
				{ Position = self.lidRest, Rotation = 0 },
				Enum.EasingStyle.Back,
				Enum.EasingDirection.Out
			)
		end)
	end

	for k, item in self.items do
		item.holder.Position = UDim2.fromOffset(mouth.X, mouth.Y)
		item.scale.Scale = 0
		task.delay(0.18 + k * 0.1, function()
			if not self:isOpen() then
				return
			end

			Sounds.play("UIOpen", 0.35, 1 + k * 0.12)
			Kit.tween(
				item.holder,
				0.3,
				{
					Position = UDim2.fromOffset(item.spot.X, item.spot.Y)
				},
				Enum.EasingStyle.Back,
				Enum.EasingDirection.Out
			)

			Kit.tween(item.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end)
	end

	Sounds.play("Purchase", 0.45, 1.1)
	task.delay(0.25, function()
		if self:isOpen() then
			self:confettiBurst()
		end
	end)
end

function StarterDealWindow:confettiBurst()
	local burstLayer = self.burstLayer

	local vector2 = Vector2.new(24 + self.mouth.X, 118 + self.mouth.Y)
	local low = LowEnd.low()
	local v4 = low and 16 or 44
	local frames = PixelUi.frames("deal_popup_confetti")

	for i = 1, v4 + (low and 4 or 12) do
		local v5 = v4 < i
		local v6

		if v5 then
			v6 = art("fx_deal_sparkle", { ZIndex = 1, Parent = burstLayer })

			if v6 then
				v6.Size = UDim2.fromOffset(i % 2 == 0 and 28 or 21, i % 2 == 0 and 28 or 21)
				v6.AnchorPoint = Vector2.new(0.5, 0.5)
				local imageColor

				if i % 2 == 0 then
					imageColor = Color3.fromRGB(255, 226, 122)
				else
					imageColor = Color3.new(1, 1, 1)
				end

				v6.ImageColor3 = imageColor
			end
		else
			v6 = art("deal_popup_confetti", { ZIndex = 1, Parent = burstLayer })

			if v6 then
				PixelUi.paint(v6, "deal_popup_confetti", (i - 1) % math.max(1, frames) + 1)
				v6.AnchorPoint = Vector2.new(0.5, 0.5)
			end
		end

		if not v6 then
			continue
		end

		v6.Position = UDim2.fromOffset(vector2.X, vector2.Y)
		local v7 = math.random()

		local v8 = vector2.Y - v7 * (vector2.Y - -10) - math.random() * 30
		local v9 = 40 + v7 * 320
		local v10 = math.clamp(vector2.X + (math.random() * 2 - 1) * v9, 8, 872)
		local v11 = 0.38 + math.random() * 0.18
		local v12 = 0.28 + math.random() * 0.12
		Kit.tween(v6, v11, { Position = UDim2.fromOffset(v10, v8) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		task.delay(v11, function()
			if v6.Parent then
				Kit.tween(v6, v12, {
					Position = UDim2.fromOffset(v10 + (math.random() * 2 - 1) * 20, v8 + 40 + math.random() * 30)
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
		end)
		task.delay(v11 + v12, function()
			if not v6.Parent then
				return
			end

			if v5 and PixelUi.frames("fx_deal_sparkle") >= 3 then
				PixelUi.paint(v6, "fx_deal_sparkle", 2)
				task.wait(0.08)
				PixelUi.paint(v6, "fx_deal_sparkle", 3)
				task.wait(0.08)
			else
				local size = v6.Size
				v6.Size = UDim2.fromOffset(math.round(size.X.Offset * 2 / 3), (math.round(size.Y.Offset * 2 / 3)))
				task.wait(0.08)
				v6.Size = UDim2.fromOffset(math.round(size.X.Offset / 3), (math.round(size.Y.Offset / 3)))
				task.wait(0.08)
			end

			v6:Destroy()
		end)
	end
end

function StarterDealWindow:open()
	if not StarterDeal.active() then
		return
	end

	if self.character and self.character.destroy then
		self.character:destroy()
	end

	for _, child in self.stand:GetChildren() do
		child:Destroy()
	end

	self.character = CharacterArt.ui(self.stand, self:giftLook(), 168)
	self:refresh()
	self.overlay.Visible = true
	Kit.popIn(self.scale)
	self:playOpen()
end

function StarterDealWindow:close()
	if not self.overlay.Visible then
		return
	end

	self.overlay.Visible = false

	for _, child in self.burstLayer:GetChildren() do
		child:Destroy()
	end
end

function StarterDealWindow:isOpen()
	return self.overlay.Visible
end

function StarterDealWindow:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		if StarterDeal.active() then
			self:refresh()
		else
			self:close()
		end
	end
end

function StarterDealWindow:update(p: number)
	self.time += p

	if not self.overlay.Visible then
		return
	end

	if not StarterDeal.active() then
		self:close()
		return
	end

	if self.rays then
		local rotation = math.floor(self.time * 10) * 3 % 360

		if self.rays.Rotation ~= rotation then
			self.rays.Rotation = rotation
		end
	end

	self.refreshClock = (self.refreshClock or 0) + p

	if self.refreshClock >= 0.25 then
		self.refreshClock = 0
		self:refresh()
	end

	local v4 = self.time % 2.6 / 0.55
	self.shine.Position = UDim2.new(not (v4 <= 1) and 2 or v4, -40 + (not (v4 <= 1) and 0 or v4 * 40), 0, 0)

	self.poseClock = (self.poseClock or 0) + p

	if self.poseClock >= 0.1 and self.character and self.character.setPose then
		self.poseClock = 0
		local class = CharacterArt.class()

		if class and class.idlePose then
			self.character:setPose(class.idlePose(self.time))
		end
	end
end

return StarterDealWindow