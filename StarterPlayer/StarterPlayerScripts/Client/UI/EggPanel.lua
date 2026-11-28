local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Purchases = require(script.Parent.Parent.Purchases)
local Sounds = require(script.Parent.Parent.Sounds)
local Fx = require(script.Parent.Parent.Fx)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PetArt = require(script.Parent.PetArt)
local PixelUi = require(script.Parent.PixelUi)
local StoreCards = require(script.Parent.StoreCards)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)

local EggPanel = {}
EggPanel.__index = EggPanel

EggPanel.HEIGHT = 330

local vector2 = Vector2.new(150, 146)

local v = {
	Common = { w = 104, h = 140, pet = 3, rings = 0 },
	Uncommon = {
		w = 116,
		h = 152,
		pet = 3,
		rings = 0,
		touchW = 128
	},
	Rare = { w = 122, h = 164, pet = 3, rings = 1 },
	Epic = { w = 134, h = 176, pet = 3, rings = 2 },
	Legendary = { w = 150, h = 190, pet = 4, rings = 2 }
}

local v2 = { 0.25, 0.65 }

local v3 = {
	Uncommon = { r = 10, alpha = 0.22 },
	Rare = { r = 13, alpha = 0.36 },
	Epic = { r = 16, alpha = 0.48, pulse = true },
	Legendary = { r = 18, alpha = 0.55, pulse = true }
}

local rect = Rect.new(127, 127, 129, 129)

local vector2_2 = Vector2.new(124, 50)

local vector2_3 = Vector2.new(190, 50)

local v4 = { 1, 3, 10 }
local v5 = { "StarEgg1", "StarEgg3", "StarEgg10" }

local v6 = {
	Camp = {
		edge = Color3.fromRGB(110, 200, 90),
		sky = Color3.fromRGB(150, 206, 246),
		ground = Color3.fromRGB(114, 172, 86),
		rays = Color3.fromRGB(255, 246, 200)
	},
	Moon = {
		edge = Color3.fromRGB(150, 176, 255),
		sky = Color3.fromRGB(28, 34, 84),
		ground = Color3.fromRGB(40, 50, 104),
		rays = Color3.fromRGB(214, 226, 255)
	},
	Star = {
		edge = Color3.fromRGB(170, 120, 240),
		sky = Color3.fromRGB(46, 36, 92),
		ground = Color3.fromRGB(70, 52, 120),
		rays = Color3.fromRGB(230, 200, 255)
	}
}

local v7 = Kit.isTouch()
local function T(p: number) -- 3 equivalent calls inferred from this helper
	if v7 then
		return (math.floor(p * 1.3 + 0.5))
	end

	return p
end

local function S(p: number)
	if not v7 then
		return p
	end

	p = T(p) -- inferred equivalent call
	return (math.max(p, 24))
end

local function cardFrame(instance, color3: Color3)
	local v8 = PixelUi.on()
	local button = Create(instance.ClassName or "Frame", {
		Name = instance.Name,
		Position = instance.Position,
		Size = instance.Size,
		AnchorPoint = instance.AnchorPoint,
		BackgroundColor3 = color2,
		BackgroundTransparency = v8 and 1 or 0,
		BorderSizePixel = 0,
		ZIndex = instance.ZIndex or 1,
		Parent = instance.Parent
	})

	if button:IsA("TextButton") then
		button.Text = ""
		button.AutoButtonColor = false
	end

	if v8 then
		PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color2:Lerp(color3, 0.3),
			ZIndex = 0,
			Parent = button
		})

		PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color3,
			ZIndex = 0,
			Parent = button
		})
	else
		Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(color.header:Lerp(color3, 0.2), color.panel:Lerp(color3, 0.42)),
			Parent = button
		})

		Create("UIStroke", {
			Color = color3:Lerp(color.panelEdge, 0.25),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = button
		})
	end

	return button
end

local function petsOf(key: string)
	local result = {}

	for _, v8 in Pets.odds(key) do
		local pet = Pets.byId[v8.id]

		if pet then
			table.insert(result, { pet = pet, chance = v8.chance })
		end
	end

	table.sort(result, function(a, b): boolean
		local order = Guns.rarities[a.pet.tier].order
		local order2 = Guns.rarities[b.pet.tier].order

		if order == order2 then
			return a.chance > b.chance
		end

		return order < order2
	end)

	return result
end

local function percentText(chance: number) -- 1 equivalent call inferred from this helper
	local v8 = chance * 100

	if math.abs(v8 - math.floor(v8 + 0.5)) < 0.001 then
		return `{math.floor(v8 + 0.5)}%`
	end

	return `{string.format("%.1f", v8)}%`
end

local function ownedTotal(p) -- 2 equivalent calls inferred from this helper
	local total = 0

	for i = 0, Pets.maxGrade do
		total += Pets.countOf(p, i)
	end

	return total
end

local function onSale(key: string)
	if key == "Camp" then
		return true
	end

	if key == "Moon" then
		local moonOn = Pets.moonOn
		return typeof(moonOn) == "function" and moonOn()
	else
		local sellsStarEgg = Pets.sellsStarEgg

		if typeof(sellsStarEgg) == "function" then
			return sellsStarEgg(key, workspace:GetServerTimeNow())
		end

		return key == Pets.starEggKey(workspace:GetServerTimeNow())
	end
end

function EggPanel.new(parent, p: string, options)
	v7 = Kit.isTouch()
	local object = setmetatable({}, EggPanel)
	object.key = p
	object.kind = p ~= "Camp" and p ~= "Moon" and "Star" or p
	object.money = object.kind ~= "Star"
	object.options = options
	object.mode = options.Mode or "window"
	object.width = options.Width or 1160
	object.cards = {}
	object.neons = {}
	local width = object.width
	local v8 = v6[object.kind]
	local v9 = Create("Frame", {
		Name = `EggPanel_{p}`,
		Position = options.Position or UDim2.new(),
		Size = UDim2.fromOffset(width, EggPanel.HEIGHT),
		LayoutOrder = options.LayoutOrder or 0,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = parent
	})

	object.frame = v9

	local parent2 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = v9
	})
	Create("Frame", {
		Size = UDim2.fromScale(1, 0.44),
		BackgroundColor3 = v8.sky,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = parent2
	})

	Create("Frame", {
		Position = UDim2.fromScale(0, 0.44),
		Size = UDim2.fromScale(1, 0.56),
		BackgroundColor3 = v8.ground,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = parent2
	})

	local create = Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 1,
		Parent = v9
	})

	local egg = Pets.eggOf(p)
	local art = PixelUi.art
	local v10

	if egg and egg.icon then
		v10 = egg.icon
	else
		v10 = "egg_" .. object.kind
	end

	local visible = art(create, `{v10}_banner`, Enum.ScaleType.Crop)
		or PixelUi.art(create, `egg_{object.kind}_banner`, Enum.ScaleType.Crop)

	if not visible then
		if object.kind == "Star" then
			visible = PixelUi.art(create, "crate_Dojo_banner", Enum.ScaleType.Crop)
		else
			visible = false
		end
	end

	create.Visible = visible
	parent2.Visible = not visible

	if PixelUi.on() then
		PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = v8.edge,
			ZIndex = 2,
			Parent = v9
		})
	else
		Create("UIStroke", {
			Color = v8.edge,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v9
		})
	end

	local parent3 = Create("Frame", {
		Size = UDim2.fromOffset(306, EggPanel.HEIGHT),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = v9
	})

	object.rays = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector2.X, vector2.Y),
		Size = UDim2.fromOffset(256, 256),
		BackgroundTransparency = 1,
		Image = StoreCards.SUNBURST,
		ImageColor3 = v8.rays,
		ImageTransparency = 0.5,
		ZIndex = 2,
		Parent = parent3
	})

	if PixelUi.art(object.rays, "store_sunburst") then
		local frames, raysFps = PixelUi.frames("store_sunburst")
		object.raysFrames = frames
		object.raysFps = raysFps
	end

	object.name = Kit.label({
		Position = UDim2.fromOffset(8, 10),
		Size = UDim2.fromOffset(284, v7 and 49 or 38),
		FontFace = font.display,
		Text = "",
		TextSize = v7 and 39 or 30,
		Fit = v7 and 26 or 20,
		Outline = 3,
		ZIndex = 4,
		Parent = v9
	})
	object.season = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(vector2.X, (v7 and 49 or 38) + 10),
		Size = UDim2.fromOffset(0, (not v7 and 14 or math.max(v7 and 18 or 14, 24)) + 8),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 196, 64),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
		Parent = v9
	}, {
		Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
	})
	object.seasonLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		Text = "",
		TextSize = not v7 and 14 or math.max(v7 and 18 or 14, 24),
		TextColor3 = color.textDark,
		ZIndex = 6,
		Parent = object.season
	})

	object.egg = PetArt.egg(p, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector2.X, vector2.Y),
		Size = UDim2.fromOffset(128, 128),
		ZIndex = 3,
		Parent = v9
	})

	object.eggBase = object.egg.Position
	object.have = Kit.label({
		Position = UDim2.fromOffset(8, 224),
		Size = UDim2.fromOffset(284, (not v7 and 18 or math.max(v7 and 23 or 18, 24)) + 6),
		FontFace = font.heavy,
		RichText = true,
		Text = "",
		TextSize = not v7 and 18 or math.max(v7 and 23 or 18, 24),
		Fit = not v7 and 13 or math.max(v7 and 17 or 13, 24),
		Outline = 2,
		ZIndex = 4,
		Parent = v9
	})

	local v11 = EggPanel.HEIGHT - 14 - vector2_2.Y
	object.openButtons = {}
	local v12 = v7 and 140 or vector2_2.X

	if object.mode == "window" then
		for i = 1, 2 do
			local button = Kit.button({
				Position = UDim2.fromOffset(16 + (i - 1) * (v12 + 10), v11),
				Size = UDim2.fromOffset(v12, vector2_2.Y),
				Kind = "primary",
				Text = "Open 1",
				TextSize = v7 and 26 or 20,
				ZIndex = 5,
				OnClick = function()
					local v13 = object.openCounts and object.openCounts[i]

					if v13 and options.OnOpen then
						options.OnOpen(v13)
					end
				end,
				Parent = v9
			})

			button.label.FontFace = font.display
			object.openButtons[i] = button
		end
	else
		object.openInEggs = Kit.button({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(vector2.X, v11),
			Size = UDim2.fromOffset(240, vector2_2.Y),
			Kind = "secondary",
			Text = "Open in Eggs  ›",
			TextSize = v7 and 26 or 20,
			ZIndex = 5,
			OnClick = function()
				if options.OnOpenInEggs then
					options.OnOpenInEggs()
				end
			end,
			Parent = v9
		})

		object.openInEggs.label.FontFace = font.display
	end

	object.ribbon = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(vector2.X, vector2.Y + 64 - 8),
		Size = UDim2.fromOffset(v7 and 182 or 140, v7 and 39 or 30),
		BackgroundColor3 = color.guide,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 7,
		Parent = v9
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	object.ribbonLabel = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.heavy,
		Text = "",
		TextSize = v7 and 23 or 18,
		TextColor3 = color.textDark,
		ZIndex = 8,
		Parent = object.ribbon
	})

	object.ribbonScale = Create("UIScale", { Parent = object.ribbon })

	local rightW = width - 300 - 32
	object.rightX = 316
	object.rightW = rightW
	object.plate = Create("Frame", {
		Position = UDim2.fromOffset(316, 8),
		Size = UDim2.fromOffset(rightW, 196),
		BackgroundColor3 = Color3.fromRGB(24, 20, 40),
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = v9
	})
	local v13 = v7 and 31 or 24
	local v14 = #v4 * vector2_3.X + (#v4 - 1) * 12
	local v15 = EggPanel.HEIGHT - 14 - vector2_3.Y - v13
	object.buyRow = Create("Frame", {
		Position = UDim2.fromOffset(width - 20 - v14, v15),
		Size = UDim2.fromOffset(v14, v13 + vector2_3.Y),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 4,
		Parent = v9
	})

	object.buyButtons = {}

	for k, v16 in v4 do
		local v17 = (k - 1) * (vector2_3.X + 12)
		Kit.label({
			Position = UDim2.fromOffset(v17, 0),
			Size = UDim2.fromOffset(vector2_3.X, v13 - 2),
			FontFace = font.display,
			Text = `Hatch {v16}`,
			TextSize = not v7 and 18 or math.max(v7 and 23 or 18, 24),
			Outline = 2,
			ZIndex = 5,
			Parent = object.buyRow
		})
		local v18

		if object.kind == "Star" then
			local v19 = v5[k]
			v18 = StoreCards.buyButton({
				Position = UDim2.fromOffset(v17, v13),
				Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
				TextSize = 24,
				ZIndex = 5,
				Parent = object.buyRow
			}, function()
				if options.OnBuyStar then
					options.OnBuyStar(v19)
				end
			end)
		else
			v18 = Kit.button({
				Position = UDim2.fromOffset(v17, v13),
				Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
				Kind = "info",
				Icon = "money",
				IconSize = 32,
				Text = withCommas(Pets.eggs[object.kind].price * v16),
				TextSize = 24,
				ZIndex = 5,
				OnClick = function()
					if object.kind == "Moon" and options.OnBuyMoney then
						options.OnBuyMoney("Moon", v16)
					elseif options.OnBuyCamp then
						options.OnBuyCamp(v16)
					end
				end,
				Parent = object.buyRow
			})

			v18.label.FontFace = font.display
		end

		object.buyButtons[k] = v18
	end

	object.blocked = Kit.label({
		Position = UDim2.fromOffset(316, v15),
		Size = UDim2.fromOffset(rightW, v13 + vector2_3.Y),
		FontFace = font.heavy,
		Text = "",
		TextSize = v7 and 23 or 18,
		Fit = not v7 and 13 or math.max(v7 and 17 or 13, 24),
		TextWrapped = true,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Right,
		Visible = false,
		ZIndex = 5,
		Parent = v9
	})

	object:createTooltip(options.TipParent or v9)
	object:buildCards()
	return object
end

function EggPanel:createTooltip(parent)
	local v8 = v7 and 338 or 260
	local v9

	if PixelUi.on() then
		v9 = PixelUi.image("ui_tooltip", {
			Name = "PetTooltip",
			Size = UDim2.fromOffset(v8, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 60,
			Parent = parent
		})

		Create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 13),
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			Parent = v9
		})
	else
		v9 = Create("Frame", {
			Name = "PetTooltip",
			Size = UDim2.fromOffset(v8, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = color.panelEdge,
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 60,
			Parent = parent
		}, { Create("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 9),
				PaddingLeft = UDim.new(0, 11),
				PaddingRight = UDim.new(0, 11)
			}) })
	end

	Create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = v9
	})
	local function line(layoutOrder: number, fontFace, textSize: number, textColor: Color3)
		local label = Kit.label
		local v10 = {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = fontFace,
			RichText = true,
			Text = "",
			TextSize = 0,
			TextColor3 = 0,
			TextWrapped = true,
			TextXAlignment = 0,
			LayoutOrder = 0,
			ZIndex = 61,
			Parent = 0
		}

		if v7 then
			textSize = T(textSize) -- inferred equivalent call
			textSize = math.max(textSize, 24)
		end

		v10.TextSize = textSize
		v10.TextColor3 = textColor

		v10.TextXAlignment = Enum.TextXAlignment.Left
		v10.LayoutOrder = layoutOrder

		v10.Parent = v9
		return label(v10)
	end

	local tip = {
		frame = v9,
		parent = parent,
		stroke = 0,
		name = 0,
		kind = 0,
		power = 0,
		skill = 0,
		pet = nil,
		hideAt = nil
	}
	local stroke

	if not PixelUi.on() then
		stroke = Create("UIStroke", { Thickness = 2, Parent = v9 })
	end

	tip.stroke = stroke
	tip.name = line(1, font.heavy, 18, color2)
	tip.kind = line(2, font.bold, 15, color.textDim)
	tip.power = line(3, font.heavy, 15, Color3.fromRGB(232, 226, 248))
	tip.skill = line(4, font.heavy, 15, Color3.fromRGB(224, 200, 255))
	self.tip = tip
end

function EggPanel:showTip(pet, p)
	local tip = self.tip
	local rarity = Guns.rarities[pet.tier]
	tip.pet = pet
	tip.hideAt = nil

	if tip.stroke then
		tip.stroke.Color = rarity.color
	else
		tip.frame.ImageColor3 = rarity.color:Lerp(color2, 0.3)
	end

	tip.name.Text = pet.name
	tip.name.TextColor3 = rarity.color:Lerp(color2, 0.25)
	local profile = self.profile or {}
	local v8 = profile.pets and profile.pets.owned and profile.pets.owned[pet.id]
	local kind = tip.kind
	local text

	if ownedTotal(v8) > 0 then -- inferred equivalent call
		text = `{rarity.name} · <font color="#00FF6E">You have it</font>`
	else
		text = `{rarity.name} · Not yet`
	end

	kind.Text = text

	tip.power.Text = Pets.powerText(pet.id, 0)
	local skillText = Pets.skillText
	tip.skill.Text = typeof(skillText) ~= "function" and "" or skillText(pet.id, 0)
	tip.skill.Visible = tip.skill.Text ~= ""

	local parent = tip.parent
	local v9 = not (parent.Size.X.Offset > 0) and 1 or parent.AbsoluteSize.X / parent.Size.X.Offset
	local v10 = not (v9 > 0) and 1 or v9
	local v11 = (p.AbsolutePosition - parent.AbsolutePosition) / v10
	local v12 = p.AbsoluteSize / v10
	local v13 = (v7 and 338 or 260) / 2
	local v14

	if parent.Size.X.Offset > 0 then
		v14 = parent.Size.X.Offset
	else
		v14 = parent.AbsoluteSize.X / v10
	end

	local v15 = math.clamp(v11.X + v12.X / 2, v13 + 8, v14 - v13 - 8)
	tip.frame.AnchorPoint = Vector2.new(0.5, 0)
	tip.frame.Position = UDim2.fromOffset(v15, v11.Y + v12.Y + 6)
	tip.frame.Visible = true
	local v16

	if parent.Size.Y.Offset > 0 then
		v16 = parent.Size.Y.Offset
	else
		v16 = parent.AbsoluteSize.Y / v10
	end

	local v17 = tip.frame.AbsoluteSize.Y / v10
	local v18 = v11.Y + v12.Y + 6 + v17

	if v16 - 8 < v18 then
		tip.frame.AnchorPoint = Vector2.new(0.5, 1)
		tip.frame.Position = UDim2.fromOffset(v15, (math.max(v11.Y - 6, v17 + 8)))
	end
end

function EggPanel:hideTip(p)
	local tip = self.tip

	if p == nil or tip.pet == p then
		tip.frame.Visible = false
		tip.pet = nil
		tip.hideAt = nil
	end
end

function EggPanel:buildCards()
	local v8 = petsOf(self.key)
	local v9 = {}
	local total = 0

	for k, v10 in v8 do
		local v11 = v[v10.pet.tier] or v.Common
		v9[k] = v11
		local v12 = if v7 and v11.touchW then v11.touchW else v11.w
		total += v12
	end

	local v10 = total + math.max(#v8 - 1, 0) * 10
	local v11 = self.rightW - 24
	local v12 = not (v11 < v10) and 1 or v11 / v10
	local v13 = math.floor((self.rightW - math.min(v10, v11)) / 2)

	local sprites = PetArt.sprites()
	local unit = sprites and sprites.unit or 0

	for k, v14 in v8 do
		local pet = v14.pet
		local v15 = v9[k]
		local rarity = Guns.rarities[pet.tier]
		local v16 = if v7 and v15.touchW then v15.touchW else v15.w
		local v17 = math.floor(v16 * v12)
		local h = v15.h
		local v18 = v15.pet - 3
		local v19 = v3[pet.tier]

		if v19 then
			local v20 = 3 * v15.rings + v19.r
			local label = Create("ImageLabel", {
				Position = UDim2.fromOffset(v13 - v20, 190 - h - v20),
				Size = UDim2.fromOffset(v17 + v20 * 2, h + v20 * 2),
				BackgroundTransparency = 1,
				Image = Fx.GLOW,
				ImageColor3 = rarity.color,
				ImageTransparency = 1,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = rect,
				SliceScale = v20 / 127,
				ZIndex = 3,
				Parent = self.plate
			})

			table.insert(self.neons, {
				label = label,
				alpha = v19.alpha,
				pulse = v19.pulse == true,
				phase = k * 0.7
			})
		end

		for i = v15.rings, 1, -1 do
			Create("Frame", {
				Position = UDim2.fromOffset(v13 - i * 3, 190 - h - i * 3),
				Size = UDim2.fromOffset(v17 + i * 3 * 2, h + i * 3 * 2),
				BackgroundColor3 = rarity.color,
				BackgroundTransparency = v2[i] or 0.65,
				BorderSizePixel = 0,
				ZIndex = 4,
				Parent = self.plate
			})
		end

		local v20 = cardFrame({
			ClassName = "TextButton",
			Name = pet.id,
			Position = UDim2.fromOffset(v13, 190 - h),
			Size = UDim2.fromOffset(v17, h),
			ZIndex = 4,
			Parent = self.plate
		}, rarity.color)
		v13 += v17 + 10
		local textSize = not v7 and 14 or math.max(v7 and 18 or 14, 24)

		local v21 = textSize + 6
		Kit.label({
			Position = UDim2.fromOffset(1, 3),
			Size = UDim2.new(1, -2, 0, v21),
			FontFace = font.heavy,
			Text = rarity.name,
			TextSize = textSize,
			Fit = v7 and 22 or 11,
			TextColor3 = rarity.color:Lerp(color2, 0.35),
			Outline = 1.5,
			ZIndex = 5,
			Parent = v20
		})

		local textSize2 = T(22 + v18 * 4) -- inferred equivalent call
		local v22 = textSize2 + 4
		Kit.label({
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 2, 1, -4),
			Size = UDim2.new(1, -4, 0, v22),
			FontFace = font.display,
			Text = percentText(v14.chance), -- inferred equivalent call
			TextSize = textSize2,
			Fit = v7 and 21 or 16,
			Outline = 2,
			ZIndex = 5,
			Parent = v20
		})

		local v23 = h - 4 - v22

		if not v7 then
			v23 -= 17
			Kit.label({
				Position = UDim2.fromOffset(2, v23),
				Size = UDim2.new(1, -4, 0, 17),
				FontFace = font.heavy,
				Text = pet.name,
				TextSize = 13,
				Fit = 10,
				Outline = 1.5,
				ZIndex = 5,
				Parent = v20
			})
		end

		local size

		if unit > 0 then
			size = math.ceil(v15.pet * 48 / unit)
		else
			size = v15.pet * 30
		end

		local figure = PetArt.figure({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, (math.floor((v21 + 3 + v23) / 2))),
			Size = size,
			ZIndex = 5,
			Parent = v20
		})

		figure.set(pet.id, 0, false)
		figure.still()
		local icon = Kit.icon("check", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -4, 0, v21 + 4),
			Size = UDim2.fromOffset(v7 and 26 or 20, v7 and 26 or 20),
			Visible = false,
			ZIndex = 6,
			Parent = v20
		})

		self.cards[pet.id] = { card = v20, owned = icon }

		v20.MouseEnter:Connect(function()
			if not Kit.isTouch() then
				self:showTip(pet, v20)
			end
		end)
		v20.MouseLeave:Connect(function()
			if not Kit.isTouch() then
				self:hideTip(pet)
			end
		end)
		v20.SelectionGained:Connect(function()
			self:showTip(pet, v20)
		end)
		v20.SelectionLost:Connect(function()
			self:hideTip(pet)
		end)
		v20.Activated:Connect(function()
			if not Kit.isTouch() then
				return
			end

			if self.tip.pet == pet and self.tip.frame.Visible then
				self:hideTip(pet)
				return
			end

			Sounds.play("UIClick")
			self:showTip(pet, v20)
			self.tip.hideAt = os.clock() + 4
		end)
	end
end

function EggPanel.setFocus(p, flag: boolean)
	local v8 = nil

	for _, v9 in p.openButtons or {} do
		if v9.root.Visible then
			v8 = v9
			break
		end
	end

	if not v8 then
		for _, v9 in p.buyButtons or {} do
			if v9.root.Visible then
				v8 = v9
				break
			end
		end
	end

	for _, v9 in { p.openButtons or {}, p.buyButtons or {} } do
		for _, v10 in v9 do
			v10.face.SelectionOrder = flag and v10 == v8 and -2 or 0
		end
	end
end

function EggPanel:refresh(profile)
	self.profile = profile
	local key = self.key
	local egg = Pets.eggOf(key)
	local v8 = (profile.pets and profile.pets.eggs or {})[key] or 0
	local petEggsBlocked = (profile.store or {}).petEggsBlocked == true
	PetArt.paintEgg(self.egg, key, false)
	self.name.Text = not egg and "Egg" or egg.name
	local season = self.season
	season.Visible = egg ~= nil and egg.season ~= nil
	self.seasonLabel.Text = not (egg and egg.season) and "" or `SEASON {egg.season}`
	self.have.Text = not (v8 > 0) and "You have no eggs yet"
		or `You have <font color="#FFCA48">{v8}</font> {v8 == 1 and "egg" or "eggs"}`

	if self.mode == "window" then
		local openCounts = {}

		if v8 > 0 then
			table.insert(openCounts, 1)

			if v8 > 1 then
				table.insert(openCounts, (math.min(v8, Pets.maxHatch)))
			end
		end

		self.openCounts = openCounts

		for k, openButton in self.openButtons do
			local v9 = openCounts[k]
			openButton.root.Visible = v9 ~= nil

			if not v9 then
				continue
			end

			local setText = openButton.setText
			local v10

			if k == 2 and v9 == v8 then
				v10 = `Open All {v9}`
			else
				v10 = `Open {v9}`
			end

			setText(v10)
		end

		if self.openButtons[1] then
			Kit.redDot(self.openButtons[1].root, v8 > 0, 20)
		end
	elseif self.openInEggs then
		self.openInEggs.root.Visible = v8 > 0
		Kit.redDot(self.openInEggs.root, v8 > 0, 20)
	end

	local owned = profile.pets and profile.pets.owned or {}

	for k, card in self.cards do
		local owned2 = card.owned
		owned2.Visible = ownedTotal(owned[k]) > 0 -- inferred equivalent call
	end

	local visible = not petEggsBlocked

	if visible then
		if egg == nil then
			visible = false
		else
			visible = onSale(key)
		end
	end

	self.buyRow.Visible = visible
	self.blocked.Visible = not visible
	self.blocked.Text = petEggsBlocked and self.kind == "Moon" and "Fill Pet Book pages to get free Moon Eggs!"
		or petEggsBlocked and "Get free Camp Eggs from Play Gifts!"
		or visible and ""
		or "Open the ones you have!"

	if visible and self.kind == "Star" then
		for k, v9 in v5 do
			self.buyButtons[k].setText(withCommas(Purchases.price(v9)))
		end
	end
end

function EggPanel.setRibbon(p, text: string?)
	p.ribbon.Visible = text ~= nil

	if text then
		p.ribbonLabel.Text = text
	end
end

function EggPanel:update(p: number)
	self.egg.Position = self.eggBase + UDim2.fromOffset(0, -math.round(math.sin(p * 1.8) * 5))

	if self.raysFrames and self.raysFrames > 1 then
		local raysFrame = math.floor(p * (self.raysFps or 6)) % self.raysFrames + 1

		if raysFrame ~= self.raysFrame then
			self.raysFrame = raysFrame
			PixelUi.paint(self.rays, "store_sunburst", raysFrame)
		end
	elseif not self.raysFrames then
		self.rays.Rotation = p * 14 % 360
	end

	if self.ribbon.Visible then
		self.ribbonScale.Scale = math.sin(p * 7) * 0.05 + 1
	end

	local v8 = not LowEnd.low() and Glow.enabled()

	for _, neon in self.neons do
		local v9

		if v8 then
			if neon.pulse then
				v9 = neon.alpha * (math.sin(p * 2.2 + neon.phase) * 0.25 + 0.75)
			else
				v9 = neon.alpha
			end
		else
			v9 = 0
		end

		local imageTransparency = 1 - v9

		if math.abs(neon.label.ImageTransparency - imageTransparency) > 0.01 then
			neon.label.ImageTransparency = imageTransparency
		end
	end

	if self.tip.hideAt and os.clock() >= self.tip.hideAt then
		self:hideTip()
	end
end

function EggPanel.destroy(p)
	p.tip.frame:Destroy()
	p.frame:Destroy()
end

return EggPanel