local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GearLevels = require(ReplicatedStorage.Shared.GearLevels)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Poison = require(ReplicatedStorage.Shared.Defs.Poison)
local Reforge = require(ReplicatedStorage.Shared.Defs.Reforge)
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

local function take(p, p2: string) -- 13 equivalent calls inferred from this helper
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

local v4 = {
	Heavy = "+%s damage",
	Rapid = "+%s fire rate",
	Longshot = "+%s range",
	Steady = "-%s spread",
	Punchy = "+%s push",
	Lucky = "%s for 2x damage",
	Piercing = "+%s pierce",
	Slayer = "+%s vs bosses"
}

function ShopParts.totalText(p, p2, p3: string)
	local v5 = Reforge.byId[p3]
	local v6 = v4[p3]

	if not (v5 and v6) then
		return nil
	end

	local shown, v7 = Reforge.shown(p, p3, Reforge.total(p, p2, p3))
	local v8

	if v5.percent then
		v8 = `{math.round(shown * 100)}%`
	else
		v8 = tostring(shown)
	end

	return string.gsub(v6, "%%s", (string.gsub(v8, "%%", "%%%%"))) .. (v7 and " (max)" or "")
end

local function totalRows(data, options)
	local v5 = {}
	local ids = {}
	local result = {}

	for _, v6 in options or {} do
		if not v4[v6.id] then
			continue
		end

		if not v5[v6.id] then
			v5[v6.id] = 0
			table.insert(ids, v6.id)
		end

		local id = v6.id
		v5[id] += 1
	end

	for _, v6 in ids do
		local v7

		if v5[v6] >= 2 then
			v7 = ShopParts.totalText(data, options, v6)
		end

		if not v7 then
			continue
		end

		local v8 = Reforge.byId[v6]
		table.insert(result, { name = `{v8.name} ×{v5[v6]}`, value = v7, color = v8.uiColor })
	end

	return result
end

function ShopParts.gunStats(data, p: number, p2: number?, p3)
	local combined

	if p3 then
		combined = Reforge.combine(data, p3.traits or { p3 })
	end

	local v5 = {}

	for _, v6 in not combined and {} or combined.traits do
		v5[v6.id] = Reforge.byId[v6.id].uiColor:ToHex()
	end

	local v6 = not (combined and combined.damage) and 1 or combined.damage
	local v7 = 1 + (not (combined and combined.fireRate) and 0 or combined.fireRate)
	local v8 = 1 + (not (combined and combined.gunRange) and 0 or combined.gunRange)
	local v9 = data.pierce + (not (combined and combined.pierce) and 0 or combined.pierce)
	local function plus(p4: number) -- 4 equivalent calls inferred from this helper
		if p4 == 1 then
			return nil
		end

		return `+{math.round((p4 - 1) * 1000) / 10}%`
	end

	local v10 = not (data.pellets > 1) and "" or ` × {data.pellets}`
	local function damage(p4: number) -- 2 equivalent calls inferred from this helper
		return `{ShopParts.number(Guns.damageAt(data, p4) * v6)}{v10}`
	end

	local function perSecond(p4: number) -- 2 equivalent calls inferred from this helper
		return ShopParts.number(Guns.damageAt(data, p4) * v6 * data.pellets / data.interval * v7)
	end

	local v11 = {
		name = "Damage",
		value = damage(p), -- inferred equivalent call
		nextValue = 0,
		bonus = 0,
		bonusColor = 0
	}
	local nextValue

	if p2 then
		nextValue = damage(p2) -- inferred equivalent call
	end

	v11.nextValue = nextValue
	v11.bonus = plus(v6) -- inferred equivalent call
	v11.bonusColor = v5.Heavy

	local v12 = {
		name = "DPS",
		value = perSecond(p), -- inferred equivalent call
		nextValue = 0,
		bonus = 0,
		bonusColor = 0
	}
	local nextValue2

	if p2 then
		nextValue2 = perSecond(p2) -- inferred equivalent call
	end

	v12.nextValue = nextValue2
	v12.bonus = plus(v6 * v7) -- inferred equivalent call
	v12.bonusColor = v5.Heavy or v5.Rapid
	local v13

	if data.spinUp then
		v13 = `{ShopParts.number(v7 / data.spinUp.from)}–{ShopParts.number(v7 / data.interval)}/s`
	else
		v13 = `{ShopParts.number(v7 / data.interval)}/s`
	end

	local v14 = { name = "Fire rate", value = v13, bonus = plus(v7), bonusColor = v5.Rapid } -- inferred equivalent call

	local v15 = {
		name = "Range",
		value = withCommas((math.round(data.range * v8))),
		bonus = plus(v8), -- inferred equivalent call
		bonusColor = v5.Longshot
	}

	local v16 = {
		name = "Pierce",
		value = data.pierce >= 50 and "All" or not (v9 > 0) and "None" or `+{v9}`,
		bonus = 0,
		bonusColor = 0
	}
	local bonus

	if data.pierce < v9 then
		bonus = `+{v9 - data.pierce}`
	end

	v16.bonus = bonus
	v16.bonusColor = v5.Piercing
	local result = { v11, v12, v14, v15, v16 }

	local v17 = Guns.at(data, p)
	local v18

	if p2 then
		v18 = Guns.at(data, p2)
	end

	for _, v19 in data.upgrades or {} do
		local v20

		if v19.stat == "range" then
			v20 = v8
		else
			v20 = v19.stat ~= "burnDps" and 1 or v6
		end

		local v21 = statValue(v17[v19.stat] * v20, v19.format)
		local nextValue3

		if v18 and v18[v19.stat] ~= v17[v19.stat] then
			nextValue3 = statValue(v18[v19.stat] * v20, v19.format)
		end

		local v22 = nil

		for _, v23 in result do
			if v23.name == v19.label then
				v22 = v23
				break
			end
		end

		if v22 then
			v22.value = v21
			v22.nextValue = nextValue3
		else
			local v23 = {
				name = v19.label,
				value = v21,
				nextValue = nextValue3,
				bonus = 0,
				bonusColor = 0
			}
			local bonus2

			if v19.stat == "burnDps" and v6 ~= 1 then
				bonus2 = `+{math.round((v6 - 1) * 1000) / 10}%`
			end

			v23.bonus = bonus2
			v23.bonusColor = v5.Heavy
			table.insert(result, v23)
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

	local v19

	if p3 then
		v19 = p3.traits
	end

	for _, v20 in totalRows(data, v19) do
		table.insert(result, v20)
	end

	return result
end

function ShopParts.gearStats(p: string, p2: number, p3: number?)
	local v5 = Gear[p]
	local v6 = GearLevels.at(p, p2)
	local v7

	if p3 then
		v7 = GearLevels.at(p, p3)
	end

	local function upgradeValue(p4, p5)
		local value = GearLevels.valueOf(p4, p5)

		if p5.stat == "burstDamage" and p4.stackScale then
			return `{math.round(value * p4.stackScale[1])}–{math.round(value * p4.stackScale[math.min(Poison.maxStacks, #p4.stackScale)])}`
		end

		if p5.format ~= "boost" then
			return statValue(value, p5.format)
		end

		local v8 = v5[p5.stat]
		return `+{math.round((((not v8 or v8 == 0) and 1 or value / v8) - 1) * 100)}%`
	end

	local statSet = {}
	local result = {}

	for _, v8 in v5.upgrades or {} do
		if v8.stat then
			statSet[v8.stat] = true
		end

		local v9 = { name = v8.label, value = upgradeValue(v6, v8), nextValue = 0 }
		local nextValue

		if v7 then
			nextValue = upgradeValue(v7, v8)
		end

		v9.nextValue = nextValue
		table.insert(result, v9)
	end

	if v5.kind == "Turret" or v5.kind == "Tesla" then
		table.insert(result, {
			name = "Fire rate",
			value = `{ShopParts.number(1 / v5.interval)}/s`
		})
		table.insert(result, { name = "Health", value = withCommas(v5.hp) })
	elseif v5.kind == "Medic" or v5.kind == "Cryo" then
		if v5.frostDps and not statSet.frostDps then
			table.insert(result, {
				name = "Frost",
				value = `{ShopParts.number(v5.frostDps)}/s`
			})
		end

		table.insert(result, { name = "Health", value = withCommas(v5.hp) })
	elseif v5.kind == "Vent" then
		table.insert(result, {
			name = "Puff every",
			value = `{ShopParts.number(v5.interval)}s`
		})
		table.insert(result, { name = "Health", value = withCommas(v5.hp) })
	elseif v5.kind == "Buff" then
		for _, modifier in v5.modifiers do
			if modifier.stat == "pierce" and modifier.add then
				table.insert(result, { name = "Pierce", value = `+{modifier.add}` })
			elseif modifier.stat == "moveSpeed" and modifier.mult then
				table.insert(result, {
					name = "Move speed",
					value = `{math.round(modifier.mult * 100)}%`
				})
			end
		end
	elseif v5.charges then
		table.insert(result, { name = "Charges", value = tostring(v5.charges) })
		table.insert(result, {
			name = v5.refillAll and "Full refill" or "Recharge",
			value = `{ShopParts.number(v5.chargeTime)}s`
		})
	elseif v5.cooldown then
		table.insert(result, {
			name = "Cooldown",
			value = `{ShopParts.number(v5.cooldown)}s`
		})
	elseif v5.readyGap and v5.readyGap > 0 then
		table.insert(result, {
			name = "Cooldown",
			value = `{ShopParts.number(v5.readyGap)}s`
		})
	elseif v5.useInterval then
		if v5.kind == "Freeze" and v5.damage and not statSet.damage then
			table.insert(result, { name = "Damage", value = ShopParts.number(v5.damage) })
		end

		table.insert(result, { name = "Cooldown", value = "None" })
	end

	if v5.maxCount then
		table.insert(result, { name = "Max at once", value = tostring(v5.maxCount) })
	end

	local v8 = PixelUi.on()
	local v9 = v8 and "" or " diamonds"
	local v10 = `{withCommas(v5.price)}{v9}`

	if v5.maxPrice then
		v10 = `{withCommas(v5.price)}–{withCommas(v5.maxPrice)}{v9}`
	end

	if v5.priceStep then
		v10 ..= ` (+{v5.priceStep} each)`
	end

	if v5.followFree then
		v10 ..= " per combo"
	end

	table.insert(result, {
		name = v8 and "Diamond cost" or "Cost in match",
		value = v10
	})
	return result
end

function ShopParts.statList(list, p)
	local v5 = take(p, "RowHeight") or 28 -- inferred equivalent call

	local textSize = Kit.touchSize(take(p, "TextSize") or 16, (math.min(v5 - 4, 22))) -- inferred equivalent call
	local v6 = take(p, "Split") or 0.45 -- inferred equivalent call

	p.BackgroundTransparency = 1
	p.Size = UDim2.new(p.Size and p.Size.X or UDim.new(1, 0), UDim.new(0, v5 * #list))
	local parent = Create("Frame", p, { Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	for k, item in list do
		local parent2 = Create("Frame", {
			Size = UDim2.new(1, 0, 0, v5),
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
			Size = UDim2.fromScale(v6, 1),
			FontFace = font.medium,
			Text = item.name,
			TextSize = textSize,
			Fit = math.max(10, textSize - 4),
			TextColor3 = item.color or color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent2
		})
		local text

		if item.nextValue then
			text = `{item.value}  <font color="#7CE08A">→ {item.nextValue}</font>`
		else
			text = item.value
		end

		if item.bonus then
			text = `{text}  <font color="#{item.bonusColor or "FFFFFF"}">({item.bonus})</font>`
		end

		Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(1 - v6, 1),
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
	local v5 = take(self, "PipWidth") or 26 -- inferred equivalent call
	local v6 = take(self, "PipHeight") or 8 -- inferred equivalent call

	local v7 = take(self, "Count") or Reforge.gunMax() -- inferred equivalent call
	local marks = take(self, "Marks") -- inferred equivalent call
	self.BackgroundTransparency = 1
	self.Size = UDim2.fromOffset(v7 * (v5 + 6) - 6, v6)
	local v8 = Create("Frame", self, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	})

	local v9 = PixelUi.on()
	local v10 = {}
	local v11 = {}
	local v12 = {}

	for i = 1, v7 do
		v10[i] = Create("UIStroke", { Thickness = 2, Color = color5 })
		local v13 = {
			Size = UDim2.fromOffset(v5, v6),
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = v8
		}
		local cornerRadius

		if v9 then
			cornerRadius = UDim.new(0, 0)
		else
			cornerRadius = Style.radius.bar
		end

		v11[i] = Create("Frame", v13, { Create("UICorner", { CornerRadius = cornerRadius }), v10[i] })
	end

	if marks then
		for _, slotLevel in Reforge.slotLevels do
			if not v11[slotLevel] then
				continue
			end

			v12[slotLevel] = Create("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Thickness = 2
			})

			Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 0, -8),
				Size = UDim2.fromOffset(10, 10),
				BackgroundColor3 = Color3.fromRGB(20, 18, 29),
				BorderSizePixel = 0,
				Parent = v11[slotLevel]
			}, { v12[slotLevel] })
		end
	end

	local v13 = { root = v8 }
	function v13.set(p: number)
		for k, v14 in v12 do
			local color7

			if k <= p then
				color7 = Color3.fromRGB(155, 232, 255)
			else
				color7 = Color3.fromRGB(104, 112, 134)
			end

			v14.Color = color7
		end

		for k, v14 in v11 do
			local v15 = k <= p
			local backgroundColor

			if v15 then
				backgroundColor = color.selected
			else
				backgroundColor = color4
			end

			v14.BackgroundColor3 = backgroundColor
			local v16 = v10[k]
			local color7 = if v15 then color.panelEdge else color5
			v16.Color = color7
		end
	end
	v13.set(0)
	return v13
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
	local v5 = v2 and v2()

	if not v5 or p <= 0 then
		return nil
	end

	local coverPack = Store.coverPack(p, v5.store, v5.passes)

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
	local v5 = math.floor(textSize * 1.3)
	local parent

	if PixelUi.on() then
		parent = PixelUi.image("ui_chip", {
			Size = UDim2.fromOffset(0, math.ceil(v5 / PixelUi.ART_SCALE) * PixelUi.ART_SCALE),
			AutomaticSize = Enum.AutomaticSize.X,
			ImageColor3 = Color3.fromRGB(28, 32, 44),
			ImageTransparency = 0.2,
			LayoutOrder = 3,
			Visible = false,
			Parent = p.label.Parent
		})
	else
		parent = Create("Frame", {
			Size = UDim2.fromOffset(0, v5),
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

	local v6 = math.floor(textSize * 0.9)
	local create = Create("ImageLabel", {
		Size = UDim2.fromOffset(v6, v6),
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

local function shortPlace(value: string?) -- 2 equivalent calls inferred from this helper
	return `Shortfall{value or "Other"}`
end

function ShopParts.buyCover(p, p2, value: string?)
	v3 = p2 and { parent = p2.parent, options = p2.options, at = os.clock() } or nil
	Purchases.prompt(p.key, shortPlace(value)) -- inferred equivalent call
end

local set = {}
function ShopParts.offerCover(p, value: string?)
	local v5 = shortPlace(value) -- inferred equivalent call

	if set[v5 .. p.key] then
		return
	end

	set[v5 .. p.key] = true
	Purchases.log("Offer", v5, p.key)
end

function ShopParts.resetShopOffers()
	table.clear(set)
end

function ShopParts.onProfile(p)
	local v5 = v3

	if not v5 then
		return
	end

	local parent = v5.parent
	local v6 = not parent.Parent or parent:IsA("GuiObject") and not parent.Visible

	if os.clock() - v5.at > 120 or v6 then
		v3 = nil
		return
	end

	local money = p.money or 0

	if v5.options.Price <= money then
		v3 = nil
		local clone = table.clone(v5.options)
		clone.Money = money
		ShopParts.confirm(v5.parent, clone)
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
	local v5 = options.FullScreen and 4000 or 0
	local parent = Create("TextButton", {
		Name = "ConfirmCover",
		Position = UDim2.fromOffset(-v5, -v5),
		Size = UDim2.new(1, v5 * 2, 1, v5 * 2),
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
	local v6 = if compact then vector2_2 else vector2
	local v7 = options.Price - options.Money
	local v8

	if v7 > 0 and v then
		v8 = ShopParts.coverPack(v7)
	else
		v8 = nil
	end

	local text = v8 and ShopParts.coverNote(v8)

	if text then
		v6 += Vector2.new(0, 28)
	end

	local v9 = v7 > 0 and v and (compact and 46 or 40) or 0
	local v10 = v6 + Vector2.new(0, v9)
	ShopParts.resetShopOffers()
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v10.X, v10.Y),
		BackgroundTransparency = 0,
		Active = true,
		Parent = parent
	})

	local create = Create("UIScale", { Parent = panel })

	if Kit.isTouch() and not compact then
		local v11

		if guiObject:IsA("GuiObject") then
			v11 = guiObject.Size
		else
			v11 = UDim2.new()
		end

		local minValue = 1.5

		if v11.X.Scale == 0 and v11.X.Offset > 0 then
			minValue = math.min(minValue, v11.X.Offset * 0.94 / v10.X)
		end

		if v11.Y.Scale == 0 and v11.Y.Offset > 0 then
			minValue = math.min(minValue, v11.Y.Offset * 0.94 / v10.Y)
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

		if v9 > 0 then
			priceRow(panel, 246, v9, options.Price, options.Money, true)
		end

		local label = Kit.label
		local v11 = {
			Position = UDim2.fromOffset(18, v9 + 246),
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

		if v7 > 0 then
			text2 = `You need {withCommas(v7)} more money`
		else
			text2 = `Money left: {withCommas(options.Money - options.Price)}`
		end

		v11.Text = text2

		local textColor = if v7 > 0 then color.deny else color.textDim
		v11.TextColor3 = textColor
		v11.TextXAlignment = Enum.TextXAlignment.Left
		v11.Parent = panel
		label(v11)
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
		local v11 = {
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

		v11.TextYAlignment = textYAlignment
		v11.Parent = panel
		label(v11)

		if v9 > 0 then
			priceRow(panel, 290, v9, options.Price, options.Money, false)
		end

		local label2 = Kit.label
		local v12 = {
			Position = UDim2.fromOffset(0, v9 + 290),
			Size = UDim2.new(1, 0, 0, 22),
			FontFace = font.bold,
			Text = 0,
			TextSize = 15,
			TextColor3 = 0,
			Parent = 0
		}
		local text2

		if v7 > 0 then
			text2 = `You need {withCommas(v7)} more money`
		else
			text2 = `Money left: {withCommas(options.Money - options.Price)}`
		end

		v12.Text = text2

		local textColor = if v7 > 0 then color.deny else color.textDim
		v12.TextColor3 = textColor
		v12.Parent = panel
		label2(v12)
	end

	local button = Kit.button
	local v11 = {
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

	v11.Size = size

	v11.TextSize = compact and 30 or 22
	v11.OnClick = close
	v11.Parent = panel
	button(v11)
	local udim

	if compact then
		udim = UDim2.fromOffset(v10.X - 280, 64)
	else
		udim = UDim2.fromOffset(vector2.X - 210, 62)
	end

	if v8 then
		local textSize = compact and 28 or 22
		local button2 = Kit.button({
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -20, 1, -18),
			Size = udim,
			Kind = "buy",
			Icon = v8.starter and "starterPack" or "money",
			IconSize = compact and 34 or 28,
			Text = ShopParts.coverText(v8),
			TextSize = textSize,
			OnClick = function()
				close() -- inferred equivalent call
				ShopParts.buyCover(v8, { parent = guiObject, options = options }, options.Place)
			end,
			Parent = panel
		})

		ShopParts.priceChip(button2, textSize)(v8.price)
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

		ShopParts.offerCover(v8, options.Place)
		Gamepad.register(panel, { priority = 20, back = close })
		return close
	elseif v7 > 0 and v then
		local v12 = v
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
				v12(v7)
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

		moneyButton.setEnabled(v7 <= 0)
		moneyButton.face.SelectionOrder = v7 <= 0 and -1 or 1

		if options.Guide and v7 <= 0 then
			local v12 = GuideCard.highlight(moneyButton.root, nil, "none", 0, 8)
			local lastTime = os.clock()
			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				v12.update(os.clock() - lastTime)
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