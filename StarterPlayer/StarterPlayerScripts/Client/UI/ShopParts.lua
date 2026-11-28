local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Poison = require(ReplicatedStorage.Shared.Defs.Poison)
local Store = require(ReplicatedStorage.Shared.Defs.Store)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Purchases = require(script.Parent.Parent.Purchases)
local Create = require(script.Parent.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local GuideCard = require(script.Parent.GuideCard)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)

local color3 = Color3.fromRGB(92, 88, 70)

local color4 = Color3.fromRGB(26, 30, 42)
local color5 = Color3.fromRGB(150, 160, 184)

local color6 = Color3.fromRGB(196, 214, 244)

local vector2 = Vector2.new(440, 412)

local vector2_2 = Vector2.new(780, 366)

local v = nil
local v2 = nil

local v3 = nil

local ShopParts = {}
ShopParts.withCommas = withCommas

local function take(p, p2: string) -- 11 equivalent calls inferred from this helper
	local v4 = p[p2]
	p[p2] = nil
	return v4
end

function ShopParts.number(p: number)
	local v4 = math.round(p * 10) / 10

	if v4 % 1 == 0 then
		return withCommas(v4)
	end

	return string.format("%.1f", v4)
end

function ShopParts.window(parent, data)
	local fullScreen = data.FullScreen == true
	local overlay = Kit.overlay({
		Name = data.Name,
		Visible = false,
		ZIndex = 50,
		Holes = not fullScreen,
		BackgroundTransparency = fullScreen and 1 or nil,
		Parent = parent
	})

	local window = Kit.window({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = data.Size,
		Title = data.Title,
		Icon = data.Icon,
		OnClose = data.OnClose,
		Parent = overlay
	})
	local money

	if data.Money == false then
		money = nil
	else
		money = Kit.counter({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -68, 0, 28),
			Size = UDim2.fromOffset(212, 40),
			Icon = "money",
			IconSize = 32,
			TextSize = 27,
			Color = color.money,
			ZIndex = 4,
			Parent = window.header
		})

		Kit.fitText(money.label, 20)
	end

	Kit.fit(
		window.scale,
		parent,
		data.Size,
		(data.Compact or fullScreen) and 8 or 24,
		fullScreen and 1.6 or 1.2,
		data.Connections
	)

	local v4 = { root = overlay, window = window, body = window.body, money = money }
	function v4.setMoney(p: number)
		if money then
			money.label.Text = withCommas(p)
		end
	end
	function v4.open()
		overlay.Visible = true
		window.open()
	end
	function v4.close()
		ShopParts.closeConfirms(window.root)
		overlay.Visible = false
	end
	function v4.isOpen()
		return overlay.Visible
	end

	return v4
end

function ShopParts:card()
	local onPress = take(self, "OnPress") -- inferred equivalent call
	local lighten = take(self, "Lighten") -- inferred equivalent call
	local rarity = Guns.rarities[take(self, "Rarity") or ""] -- inferred equivalent call
	local color7 = rarity and rarity.color
	self.BackgroundColor3 = color2
	self.BorderSizePixel = 0
	self.AutoButtonColor = false
	self.Text = ""
	local v4 = PixelUi.on()

	if v4 then
		self.BackgroundTransparency = 1
	end

	local v5 = Create("TextButton", self, { Create("UICorner", {
			CornerRadius = Style.radius.medium
		}) })

	local v6 = nil
	local v7 = nil
	local v8 = nil
	local v9 = nil
	local v10 = nil

	if v4 then
		v8 = PixelUi.image("ui_card", { Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = v5 })

		if lighten then
			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -12, 1, -12),
				BackgroundColor3 = color6,
				BackgroundTransparency = 1 - lighten,
				BorderSizePixel = 0,
				ZIndex = 0,
				Parent = v5
			})
		end

		v9 = PixelUi.image("ui_card_edge", { Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = v5 })
		v10 = PixelUi.image("ui_card_selected", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			Parent = v5
		})
	else
		v6 = Create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = v5 })
		v7 = Create("UIGradient", { Rotation = 90, Parent = v5 })
	end

	local v11 = { button = v5, selected = false, hover = false }
	local function paint()
		if v4 then
			local imageColor

			if color7 then
				imageColor = color2:Lerp(color7, 0.3)
			else
				imageColor = color2
			end

			local v12 = v8

			if not v11.hover then
				imageColor = imageColor:Lerp(Color3.new(0, 0, 0), 0.1)
			end

			v12.ImageColor3 = imageColor
			local v13 = v9
			local imageColor2 = if color7 then color7 else color5
			v13.ImageColor3 = imageColor2
			v10.Visible = v11.selected
		else
			local v12 = if v11.selected then color3 else color.header
			local panel = color.panel

			if color7 then
				v12 = v12:Lerp(color7, 0.07)
				panel = panel:Lerp(color7, 0.22)
			end

			if v11.hover then
				v12 = v12:Lerp(color2, 0.12)
			end

			v7.Color = ColorSequence.new(v12, panel)

			if v11.selected then
				local v13 = v6
				local v14 = v6
				v6.Color = color.selected
				v13.Thickness = 3
				v14.Transparency = 0
			elseif color7 then
				local v13 = v6
				local v14 = v6
				v6.Color = color7:Lerp(color.panelEdge, 0.35)
				v13.Thickness = 2
				v14.Transparency = 0
			else
				local v13 = v6
				local v14 = v6
				v6.Color = color.panelEdge
				v13.Thickness = 2
				v14.Transparency = 0.3
			end
		end
	end
	function v11.setSelected(selected: boolean)
		v11.selected = selected
		paint()
	end
	v5.MouseEnter:Connect(function()
		v11.hover = true
		paint()
	end)
	v5.MouseLeave:Connect(function()
		v11.hover = false
		paint()
	end)
	v5.SelectionGained:Connect(function()
		v11.hover = true
		paint()
	end)
	v5.SelectionLost:Connect(function()
		v11.hover = false
		paint()
	end)

	if onPress then
		v5.Activated:Connect(function()
			Sounds.play("UIClick")
			onPress()
		end)
	end

	paint()
	return v11
end

function ShopParts.rarityChip(p: string, p2)
	local rarity = Guns.rarities[p]
	local textSize = take(p2, "TextSize") or Kit.touchSize(13, 18) -- inferred equivalent call
	p2.Size = p2.Size or UDim2.fromOffset(0, not (textSize > 13) and 22 or textSize + 6)
	p2.AutomaticSize = Enum.AutomaticSize.X
	p2.BackgroundColor3 = rarity.color
	p2.BorderSizePixel = 0
	local parent

	if PixelUi.on() and not Kit.smoothText() then
		p2.BackgroundColor3 = nil
		p2.BackgroundTransparency = 1
		p2.ImageColor3 = rarity.color
		parent = PixelUi.image("ui_chip", p2)
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			Parent = parent
		})
	else
		parent = Create("Frame", p2, {
			Create("UICorner", { CornerRadius = Style.radius.small }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
		})
	end

	Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = rarity.name,
		TextSize = textSize,
		TextColor3 = color.textDark,
		ZIndex = parent.ZIndex,
		Parent = parent
	})

	return parent
end

local function statValue(p: number, format: string?)
	if format == "percent" then
		return `+{math.round(p * 100)}%`
	elseif format == "seconds" then
		return `{ShopParts.number(p)}s`
	elseif format == "perSecond" then
		return `{ShopParts.number(p)}/s`
	elseif format == "count" then
		return (tostring((math.floor(p + 0.5))))
	end

	return ShopParts.number(p)
end

function ShopParts.gunStats(data, p: number, p2: number?)
	local v4 = not (data.pellets > 1) and "" or ` × {data.pellets}`
	local function damage(p3: number) -- 2 equivalent calls inferred from this helper
		return `{ShopParts.number(Guns.damageAt(data, p3))}{v4}`
	end

	local function perSecond(p3: number) -- 2 equivalent calls inferred from this helper
		return ShopParts.number(Guns.damageAt(data, p3) * data.pellets / data.interval)
	end

	local v5 = { name = "Damage", value = damage(p), nextValue = 0 } -- inferred equivalent call
	local nextValue

	if p2 then
		nextValue = damage(p2) -- inferred equivalent call
	end

	v5.nextValue = nextValue
	local v6 = { name = "DPS", value = perSecond(p), nextValue = 0 } -- inferred equivalent call
	local nextValue2

	if p2 then
		nextValue2 = perSecond(p2) -- inferred equivalent call
	end

	v6.nextValue = nextValue2
	local v7

	if data.spinUp then
		v7 = `{ShopParts.number(1 / data.spinUp.from)}–{ShopParts.number(1 / data.interval)}/s`
	else
		v7 = `{ShopParts.number(1 / data.interval)}/s`
	end

	local result = {
		v5,
		v6,
		{ name = "Fire rate", value = v7 },
		{ name = "Range", value = withCommas(data.range) },
		{
			name = "Pierce",
			value = data.pierce >= 50 and "All" or not (data.pierce > 0) and "None" or `+{data.pierce}`
		}
	}

	local v8 = Guns.at(data, p)
	local v9

	if p2 then
		v9 = Guns.at(data, p2)
	end

	for _, v10 in data.upgrades or {} do
		local v11 = statValue(v8[v10.stat], v10.format)
		local nextValue3

		if v9 then
			nextValue3 = statValue(v9[v10.stat], v10.format)
		end

		local v12 = nil

		for _, v13 in result do
			if v13.name == v10.label then
				v12 = v13
				break
			end
		end

		if v12 then
			v12.value = v11
			v12.nextValue = nextValue3
		else
			table.insert(result, { name = v10.label, value = v11, nextValue = nextValue3 })
		end
	end

	if data.burnDps then
		table.insert(result, {
			name = "Burn time",
			value = `{ShopParts.number(data.burnTime)}s`
		})
	end

	if data.dual then
		table.insert(result, { name = "Hands", value = "Two guns" })
	end

	return result
end

function ShopParts.gearStats(p: string, p2: number, p3: number?)
	local v4 = Gear[p]
	local v5 = GearLevels.at(p, p2)
	local v6

	if p3 then
		v6 = GearLevels.at(p, p3)
	end

	local function upgradeValue(p4, p5)
		local value = GearLevels.valueOf(p4, p5)

		if p5.stat == "burstDamage" and p4.stackScale then
			return `{math.round(value * p4.stackScale[1])}–{math.round(value * p4.stackScale[math.min(Poison.maxStacks, #p4.stackScale)])}`
		end

		if p5.format ~= "boost" then
			return statValue(value, p5.format)
		end

		local v7 = v4[p5.stat]
		return `+{math.round((((not v7 or v7 == 0) and 1 or value / v7) - 1) * 100)}%`
	end

	local statSet = {}
	local result = {}

	for _, v7 in v4.upgrades or {} do
		if v7.stat then
			statSet[v7.stat] = true
		end

		local v8 = { name = v7.label, value = upgradeValue(v5, v7), nextValue = 0 }
		local nextValue

		if v6 then
			nextValue = upgradeValue(v6, v7)
		end

		v8.nextValue = nextValue
		table.insert(result, v8)
	end

	if v4.kind == "Turret" or v4.kind == "Tesla" then
		table.insert(result, {
			name = "Fire rate",
			value = `{ShopParts.number(1 / v4.interval)}/s`
		})
		table.insert(result, { name = "Health", value = withCommas(v4.hp) })
	elseif v4.kind == "Medic" or v4.kind == "Cryo" then
		if v4.frostDps and not statSet.frostDps then
			table.insert(result, {
				name = "Frost",
				value = `{ShopParts.number(v4.frostDps)}/s`
			})
		end

		table.insert(result, { name = "Health", value = withCommas(v4.hp) })
	elseif v4.kind == "Vent" then
		table.insert(result, {
			name = "Puff every",
			value = `{ShopParts.number(v4.interval)}s`
		})
		table.insert(result, { name = "Health", value = withCommas(v4.hp) })
	elseif v4.kind == "Buff" then
		for _, modifier in v4.modifiers do
			if modifier.stat == "pierce" and modifier.add then
				table.insert(result, { name = "Pierce", value = `+{modifier.add}` })
			elseif modifier.stat == "moveSpeed" and modifier.mult then
				table.insert(result, {
					name = "Move speed",
					value = `{math.round(modifier.mult * 100)}%`
				})
			end
		end
	elseif v4.charges then
		table.insert(result, { name = "Charges", value = tostring(v4.charges) })
		table.insert(result, {
			name = v4.refillAll and "Full refill" or "Recharge",
			value = `{ShopParts.number(v4.chargeTime)}s`
		})
	elseif v4.cooldown then
		table.insert(result, {
			name = "Cooldown",
			value = `{ShopParts.number(v4.cooldown)}s`
		})
	elseif v4.readyGap then
		table.insert(result, {
			name = "Cooldown",
			value = `{ShopParts.number(v4.readyGap)}s`
		})
	elseif v4.useInterval then
		if v4.kind == "Freeze" and v4.damage and not statSet.damage then
			table.insert(result, { name = "Damage", value = ShopParts.number(v4.damage) })
		end

		table.insert(result, { name = "Cooldown", value = "None" })
	end

	if v4.maxCount then
		table.insert(result, { name = "Max at once", value = tostring(v4.maxCount) })
	end

	local v7 = PixelUi.on()
	local v8 = v7 and "" or " diamonds"
	local v9 = `{withCommas(v4.price)}{v8}`

	if v4.maxPrice then
		v9 = `{withCommas(v4.price)}–{withCommas(v4.maxPrice)}{v8}`
	end

	if v4.priceStep then
		v9 ..= ` (+{v4.priceStep} each)`
	end

	if v4.followFree then
		v9 ..= " per combo"
	end

	table.insert(result, {
		name = v7 and "Diamond cost" or "Cost in match",
		value = v9
	})
	return result
end

function ShopParts.statList(list, p)
	local v4 = take(p, "RowHeight") or 28 -- inferred equivalent call

	local textSize = Kit.touchSize(take(p, "TextSize") or 16, (math.min(v4 - 4, 22))) -- inferred equivalent call
	local v5 = take(p, "Split") or 0.45 -- inferred equivalent call

	p.BackgroundTransparency = 1
	p.Size = UDim2.new(p.Size and p.Size.X or UDim.new(1, 0), UDim.new(0, v4 * #list))
	local parent = Create("Frame", p, { Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	for k, item in list do
		local parent2 = Create("Frame", {
			Size = UDim2.new(1, 0, 0, v4),
			BackgroundTransparency = 1,
			LayoutOrder = k,
			Parent = parent
		})

		if k > 1 then
			Create("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = color2,
				BackgroundTransparency = 0.93,
				BorderSizePixel = 0,
				Parent = parent2
			})
		end

		Kit.label({
			Size = UDim2.fromScale(v5, 1),
			FontFace = font.medium,
			Text = item.name,
			TextSize = textSize,
			Fit = math.max(10, textSize - 4),
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent2
		})
		local text

		if item.nextValue then
			text = `{item.value}  <font color="#7CE08A">→ {item.nextValue}</font>`
		else
			text = item.value
		end

		Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(1 - v5, 1),
			FontFace = font.heavy,
			RichText = true,
			Text = text,
			TextSize = textSize,
			Fit = math.max(10, textSize - 4),
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = parent2
		})
	end

	return parent
end

function ShopParts:levelPips()
	local v4 = take(self, "PipWidth") or 26 -- inferred equivalent call
	local v5 = take(self, "PipHeight") or 8 -- inferred equivalent call

	self.BackgroundTransparency = 1
	self.Size = UDim2.fromOffset(Guns.maxLevel * (v4 + 6) - 6, v5)
	local v6 = Create("Frame", self, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	local v7 = PixelUi.on()
	local v8 = {}
	local v9 = {}

	for i = 1, Guns.maxLevel do
		v8[i] = Create("UIStroke", { Thickness = 2, Color = color5 })
		local v10 = {
			Size = UDim2.fromOffset(v4, v5),
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = v6
		}
		local cornerRadius

		if v7 then
			cornerRadius = UDim.new(0, 0)
		else
			cornerRadius = Style.radius.bar
		end

		v9[i] = Create("Frame", v10, { Create("UICorner", { CornerRadius = cornerRadius }), v8[i] })
	end

	local v10 = { root = v6 }
	function v10.set(p: number)
		for k, v11 in v9 do
			local v12 = k <= p
			local backgroundColor

			if v12 then
				backgroundColor = color.selected
			else
				backgroundColor = color4
			end

			v11.BackgroundColor3 = backgroundColor
			local v13 = v8[k]
			local color7 = if v12 then color.panelEdge else color5
			v13.Color = color7
		end
	end
	v10.set(0)
	return v10
end

function ShopParts.priceText(p: number, value: string?)
	if Style.font.display.Family == "rbxasset://fonts/families/FredokaOne.json" then
		return `<font family="rbxasset://fonts/families/FredokaOne.json">{withCommas(p)}</font>{value or ""}`
	end

	return `{withCommas(p)}{value or ""}`
end

function ShopParts:moneyButton()
	local price = take(self, "Price") -- inferred equivalent call
	local suffix = take(self, "Suffix") -- inferred equivalent call
	self.Icon = "money"
	self.IconSize = self.IconSize or 30
	self.Kind = self.Kind or "info"
	local button = Kit.button(self)
	button.label.RichText = true
	button.setText(ShopParts.priceText(price, suffix))
	return button
end

function ShopParts.closeConfirms(instance)
	for _, child in instance:GetChildren() do
		if child.Name == "ConfirmCover" then
			child:Destroy()
		end
	end
end

function ShopParts.setGetMoney(callback, callback2)
	v = callback
	v2 = callback2
	v3 = nil
end

function ShopParts.coverPack(p: number)
	local v4 = v2 and v2()

	if not v4 or p <= 0 then
		return nil
	end

	local coverPack = Store.coverPack(p, v4.store, v4.passes)

	if coverPack then
		return {
			key = coverPack.key,
			money = coverPack.money,
			price = Purchases.price(coverPack.key),
			first = coverPack.double,
			starter = coverPack.key == "StarterPack"
		}
	end

	return nil
end

function ShopParts.coverText(p)
	if p.starter then
		return "Starter Pack"
	end

	return `+{withCommas(p.money)}`
end

function ShopParts.coverNote(p)
	if p.starter then
		local starterPack = Store.passes.StarterPack
		return `{withCommas(starterPack.money)} Money + {starterPack.revives} tickets + {starterPack.crates} boost`
	end

	return if p.first then "2x first buy!" else nil
end

function ShopParts.priceChip(p, textSize: number)
	local v4 = math.floor(textSize * 1.3)
	local parent

	if PixelUi.on() then
		parent = PixelUi.image("ui_chip", {
			Size = UDim2.fromOffset(0, math.ceil(v4 / PixelUi.ART_SCALE) * PixelUi.ART_SCALE),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = Color3.fromRGB(28, 32, 44),
			ImageTransparency = 0.2,
			LayoutOrder = 3,
			Visible = false,
			Parent = p.label.Parent
		})
	else
		parent = Create("Frame", {
			Size = UDim2.fromOffset(0, v4),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Visible = false,
			Parent = p.label.Parent
		}, { Create("UICorner", { CornerRadius = Style.radius.small }) })
	end

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
		Parent = parent
	})
	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent
	})

	local v5 = math.floor(textSize * 0.9)
	local create = Create("ImageLabel", {
		Size = UDim2.fromOffset(v5, v5),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = parent
	})

	Purchases.paintRobux(create)
	local label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = "",
		TextSize = textSize,
		Outline = 1.5,
		LayoutOrder = 2,
		Parent = parent
	})

	return function(p2: number?)
		parent.Visible = p2 ~= nil
		label.Text = not p2 and "" or tostring(p2)
	end
end

function ShopParts.buyCover(p, p2)
	v3 = p2 and { parent = p2.parent, options = p2.options, at = os.clock() } or nil
	Purchases.prompt(p.key, "Shortfall")
end

local set = {}
function ShopParts.offerCover(p)
	if set[p.key] then
		return
	end

	set[p.key] = true
	Purchases.log("Offer", "Shortfall", p.key)
end

function ShopParts.resetShopOffers()
	table.clear(set)
end

function ShopParts.onProfile(p)
	local v4 = v3

	if not v4 then
		return
	end

	local parent = v4.parent
	local v5 = not parent.Parent or parent:IsA("GuiObject") and not parent.Visible

	if os.clock() - v4.at > 120 or v5 then
		v3 = nil
		return
	end

	local money = p.money or 0

	if v4.options.Price <= money then
		v3 = nil
		local clone = table.clone(v4.options)
		clone.Money = money
		ShopParts.confirm(v4.parent, clone)
	end
end

function ShopParts.canGetMoney(): boolean
	return v ~= nil
end

function ShopParts.goGetMoney(p: number)
	if v then
		v(p)
	end
end

local function priceRow(panel, p: number, p2: number, price: number, money: number, flag: boolean)
	local textSize = flag and 38 or 28
	local parent = Create("Frame", {
		Name = "PriceRow",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, p),
		Size = UDim2.new(1, -24, 0, p2 - 4),
		BackgroundTransparency = 1,
		Parent = panel
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.icon("money", {
		Size = UDim2.fromOffset(textSize + 4, textSize + 4),
		LayoutOrder = 1,
		Parent = parent
	})

	Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.display,
		Text = withCommas(price),
		TextSize = textSize,
		Outline = 2,
		LayoutOrder = 2,
		Parent = parent
	})

	Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		Text = `  You have {withCommas(money)}`,
		TextSize = flag and 26 or 16,
		TextColor3 = color.textDim,
		LayoutOrder = 3,
		Parent = parent
	})
end

function ShopParts.confirm(guiObject, options)
	local v4 = options.FullScreen and 4000 or 0
	local parent = Create("TextButton", {
		Name = "ConfirmCover",
		Position = UDim2.fromOffset(-v4, -v4),
		Size = UDim2.new(1, v4 * 2, 1, v4 * 2),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		ZIndex = 20,
		Parent = guiObject
	}, { Create("UICorner", { CornerRadius = Style.radius.large }) })

	local function close() -- 3 equivalent calls inferred from this helper
		parent:Destroy()
	end

	if options.OnClosed then
		parent.Destroying:Connect(options.OnClosed)
	end

	local compact = Kit.compact()
	local v5 = if compact then vector2_2 else vector2
	local v6 = options.Price - options.Money
	local v7

	if v6 > 0 and v then
		v7 = ShopParts.coverPack(v6)
	else
		v7 = nil
	end

	local text = v7 and ShopParts.coverNote(v7)

	if text then
		v5 += Vector2.new(0, 28)
	end

	local v8 = v6 > 0 and v and (compact and 46 or 40) or 0
	local v9 = v5 + Vector2.new(0, v8)
	ShopParts.resetShopOffers()
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v9.X, v9.Y),
		BackgroundTransparency = 0,
		Active = true,
		Parent = parent
	})

	local create = Create("UIScale", { Parent = panel })

	if Kit.isTouch() and not compact then
		local v10

		if guiObject:IsA("GuiObject") then
			v10 = guiObject.Size
		else
			v10 = UDim2.new()
		end

		local minValue = 1.5

		if v10.X.Scale == 0 and v10.X.Offset > 0 then
			minValue = math.min(minValue, v10.X.Offset * 0.94 / v9.X)
		end

		if v10.Y.Scale == 0 and v10.Y.Offset > 0 then
			minValue = math.min(minValue, v10.Y.Offset * 0.94 / v9.Y)
		end

		create:SetAttribute("BaseScale", (math.max(1, minValue)))
	end

	Kit.popIn(create)
	Sounds.play("UIOpen")

	if compact then
		local inset = Kit.inset({
			Position = UDim2.fromOffset(18, 18),
			Size = UDim2.fromOffset(220, 220),
			ClipsDescendants = options.Preview ~= nil,
			Parent = panel
		})

		if options.Preview then
			options.Preview(inset)
		else
			Kit.icon(options.Icon, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(180, 180),
				Parent = inset
			})
		end

		Kit.label({
			Position = UDim2.fromOffset(256, 14),
			Size = UDim2.new(1, -274, 0, 48),
			FontFace = font.heavy,
			Text = options.Name,
			TextSize = 40,
			Fit = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = panel
		})

		local total = 66

		if options.Rarity then
			ShopParts.rarityChip(options.Rarity, {
				Position = UDim2.fromOffset(256, total),
				Size = UDim2.fromOffset(0, 34),
				TextSize = 30,
				Parent = panel
			})

			total += 42
		end

		Kit.label({
			Position = UDim2.fromOffset(256, total),
			Size = UDim2.new(1, -274, 0, 238 - total),
			FontFace = font.medium,
			Text = options.Description or "",
			TextSize = 30,
			Fit = 14,
			TextColor3 = color.textDim,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = panel
		})

		if v8 > 0 then
			priceRow(panel, 246, v8, options.Price, options.Money, true)
		end

		local label = Kit.label
		local v10 = {
			Position = UDim2.fromOffset(18, v8 + 246),
			Size = UDim2.new(1, -36, 0, 30),
			FontFace = font.bold,
			Text = 0,
			TextSize = 30,
			Fit = 14,
			TextColor3 = 0,
			TextXAlignment = 0,
			Parent = 0
		}
		local text2

		if v6 > 0 then
			text2 = `You need {withCommas(v6)} more money`
		else
			text2 = `Money left: {withCommas(options.Money - options.Price)}`
		end

		v10.Text = text2

		local textColor = if v6 > 0 then color.deny else color.textDim
		v10.TextColor3 = textColor
		v10.TextXAlignment = Enum.TextXAlignment.Left
		v10.Parent = panel
		label(v10)
	else
		local inset = Kit.inset({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 18),
			Size = UDim2.fromOffset(vector2.X - 40, 132),
			ClipsDescendants = options.Preview ~= nil,
			Parent = panel
		})

		if options.Preview then
			options.Preview(inset)
		else
			Kit.snapIcon(Kit.icon(options.Icon, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(120, 120),
				Parent = inset
			}))
		end

		Kit.label({
			Position = UDim2.fromOffset(12, 160),
			Size = UDim2.new(1, -24, 0, 32),
			FontFace = font.heavy,
			Text = options.Name,
			TextSize = 26,
			Fit = 18,
			Parent = panel
		})

		if options.Rarity then
			ShopParts.rarityChip(options.Rarity, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 196),
				Parent = panel
			})
		end

		local label = Kit.label
		local v10 = {
			Position = UDim2.fromOffset(24, options.Rarity and 224 or 196),
			Size = UDim2.new(1, -48, 0, options.Rarity and 62 or 80),
			FontFace = font.medium,
			Text = options.Description or "",
			TextSize = 16,
			Fit = 12,
			TextColor3 = color.textDim,
			TextWrapped = true,
			TextYAlignment = 0,
			Parent = 0
		}
		local textYAlignment

		if options.Rarity then
			textYAlignment = Enum.TextYAlignment.Center
		else
			textYAlignment = Enum.TextYAlignment.Top
		end

		v10.TextYAlignment = textYAlignment
		v10.Parent = panel
		label(v10)

		if v8 > 0 then
			priceRow(panel, 290, v8, options.Price, options.Money, false)
		end

		local label2 = Kit.label
		local v11 = {
			Position = UDim2.fromOffset(0, v8 + 290),
			Size = UDim2.new(1, 0, 0, 22),
			FontFace = font.bold,
			Text = 0,
			TextSize = 15,
			TextColor3 = 0,
			Parent = 0
		}
		local text2

		if v6 > 0 then
			text2 = `You need {withCommas(v6)} more money`
		else
			text2 = `Money left: {withCommas(options.Money - options.Price)}`
		end

		v11.Text = text2

		local textColor = if v6 > 0 then color.deny else color.textDim
		v11.TextColor3 = textColor
		v11.Parent = panel
		label2(v11)
	end

	local button = Kit.button
	local v10 = {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -18),
		Size = 0,
		Kind = "secondary",
		Text = "Cancel",
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local size

	if compact then
		size = UDim2.fromOffset(220, 64)
	else
		size = UDim2.fromOffset(150, 62)
	end

	v10.Size = size

	v10.TextSize = compact and 30 or 22
	v10.OnClick = close
	v10.Parent = panel
	button(v10)
	local udim

	if compact then
		udim = UDim2.fromOffset(v9.X - 280, 64)
	else
		udim = UDim2.fromOffset(vector2.X - 210, 62)
	end

	if v7 then
		local textSize = compact and 28 or 22
		local button2 = Kit.button({
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -20, 1, -18),
			Size = udim,
			Kind = "buy",
			Icon = v7.starter and "starterPack" or "money",
			IconSize = compact and 34 or 28,
			Text = ShopParts.coverText(v7),
			TextSize = textSize,
			OnClick = function()
				close() -- inferred equivalent call
				ShopParts.buyCover(v7, { parent = guiObject, options = options })
			end,
			Parent = panel
		})

		ShopParts.priceChip(button2, textSize)(v7.price)
		button2.face.SelectionOrder = -1

		if text then
			Kit.label({
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 20, 1, -(18 + udim.Y.Offset + 4)),
				Size = UDim2.new(1, -40, 0, 24),
				FontFace = font.bold,
				Text = text,
				TextSize = compact and 28 or 18,
				Fit = 13,
				TextColor3 = color.wave,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = panel
			})
		end

		ShopParts.offerCover(v7)
		Gamepad.register(panel, { priority = 20, back = close })
		return close
	elseif v6 > 0 and v then
		local v11 = v
		local button_2 = Kit.button({
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -20, 1, -18),
			Size = udim,
			Kind = "buy",
			Icon = "money",
			IconSize = compact and 34 or 30,
			Text = "Get Money",
			TextSize = compact and 30 or 24,
			OnClick = function()
				close() -- inferred equivalent call
				v11(v6)
			end,
			Parent = panel
		})

		button_2.face.SelectionOrder = -1
		Gamepad.register(panel, { priority = 20, back = close })
		return close
	else
		local moneyButton = ShopParts.moneyButton({
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -20, 1, -18),
			Size = udim,
			Kind = "primary",
			Price = options.Price,
			TextSize = compact and 30 or 24,
			OnClick = function()
				close() -- inferred equivalent call
				options.OnConfirm()
			end,
			Parent = panel
		})

		moneyButton.setEnabled(v6 <= 0)
		moneyButton.face.SelectionOrder = v6 <= 0 and -1 or 1

		if options.Guide and v6 <= 0 then
			local v11 = GuideCard.highlight(moneyButton.root, nil, "none", 0, 8)
			local lastTime = os.clock()
			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				v11.update(os.clock() - lastTime)
			end)
			parent.Destroying:Connect(function()
				heartbeatConnection:Disconnect()
			end)
		end

		Gamepad.register(panel, { priority = 20, back = close })
		return close
	end
end

return ShopParts