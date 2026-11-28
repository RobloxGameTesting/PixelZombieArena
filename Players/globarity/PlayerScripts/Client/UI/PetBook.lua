local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Costumes = require(ReplicatedStorage.Shared.Defs.Costumes)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Fx = require(script.Parent.Parent.Fx)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local PetArt = require(script.Parent.PetArt)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(22, 19, 31)
local color4 = Color3.fromRGB(255, 213, 74)
local color5 = Color3.fromRGB(168, 160, 192)
local color6 = Color3.fromRGB(125, 255, 106)
local color7 = Color3.fromRGB(14, 12, 24)

local v = {
	hat_paw_beanie = "Paw Beanie",
	fx_paw_prints = "Paw Prints",
	hat_night_cap = "Night Cap",
	fx_moonlight = "Moonlight",
	hat_dojo_band = "Dojo Headband",
	hat_earmuffs = "Earmuffs",
	fx_snow_steps = "Snow Steps"
}

local v2 = { [0] = "All found", [1] = "All Gold", [2] = "All Rainbow" }

local v3 = { Camp = "Camp", Moon = "Moon", Dojo = "Star:2", Winter = "Star:3" }

local v4 = {
	Camp = { "egg_Camp_banner" },
	Moon = { "egg_Moon_banner" },
	Dojo = { "egg_Star_banner", "crate_Dojo_banner" },
	Winter = { "egg_Star3_banner", "crate_Frost_banner" },
	Raid = { "crate_Kraken_banner" }
}

local v5 = {
	Camp = Color3.fromRGB(96, 160, 80),
	Moon = Color3.fromRGB(32, 40, 96),
	Dojo = Color3.fromRGB(58, 40, 104),
	Raid = Color3.fromRGB(24, 70, 104),
	Winter = Color3.fromRGB(70, 120, 170)
}

local PetBook = {}
PetBook.__index = PetBook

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

local function plate(p: string, instance)
	local button = Create(instance.ClassName or "Frame", {
		Name = instance.Name,
		AnchorPoint = instance.AnchorPoint,
		Position = instance.Position,
		Size = instance.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = instance.ZIndex or 1,
		Parent = instance.Parent
	})

	if button:IsA("TextButton") then
		button.Text = ""
		button.AutoButtonColor = false
	end

	if PixelUi.on() then
		PixelUi.image(p, {
			Name = "Plate",
			Size = UDim2.fromScale(1, 1),
			ZIndex = button.ZIndex,
			Parent = button
		})
		return button
	end

	button.BackgroundTransparency = 0
	local backgroundColor

	if p == "ui_inset" then
		backgroundColor = color.header
	else
		backgroundColor = color.panel
	end

	button.BackgroundColor3 = backgroundColor
	Create("UIStroke", {
		Name = "Plate",
		Color = color.panelEdge,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = button
	})

	return button
end

local function edge(parent, zIndex: number)
	if PixelUi.on() then
		return PixelUi.image("ui_card_edge", {
			Name = "Edge",
			Size = UDim2.fromScale(1, 1),
			ZIndex = zIndex,
			Parent = parent
		})
	end

	local parent2 = Create("Frame", {
		Name = "Edge",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		Parent = parent
	})

	return Create("UIStroke", {
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent2
	})
end

local function paintEdge(instance, p: number, color8: Color3)
	if instance:IsA("ImageLabel") then
		instance.ImageTransparency = p >= 0 and 0 or 1
	elseif instance:IsA("UIStroke") then
		instance.Transparency = p >= 0 and 0 or 1
	end

	PetArt.paintGrade(instance, math.max(p, 0), color8)
end

local function glow(parent, data)
	return Create("ImageLabel", {
		Name = data.Name or "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = data.Position,
		Size = data.Size,
		BackgroundTransparency = 1,
		Image = Fx.GLOW,
		ImageColor3 = data.Color or color2,
		ImageTransparency = data.Transparency or 0.55,
		ZIndex = data.ZIndex or 1,
		Parent = parent
	})
end

local function rewardText(reward)
	local v6 = {}

	if reward.money then
		table.insert(v6, `{withCommas(reward.money)} Money`)
	end

	for k, v7 in reward.eggs or {} do
		local v8 = Pets.eggOf(Pets.bookEggKey(k, workspace:GetServerTimeNow()) or "") or Pets.eggs[k]
		local v9

		if v8 and v8.name then
			v9 = v8.name
		else
			v9 = `{k} Egg`
		end

		if v7 > 1 then
			v9 = `{v7} {v9}s`
		end

		table.insert(v6, v9)
	end

	if reward.costume then
		local item = Costumes.itemOf(reward.costume)
		table.insert(v6, item and item.name or v[reward.costume] or reward.costume)
	end

	return table.concat(v6, " + ")
end

local function paintReward(art, reward)
	for _, guiObject in art:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local offset = art.Size.X.Offset

	if reward.eggs then
		for k in reward.eggs do
			PetArt.egg(Pets.bookEggKey(k, workspace:GetServerTimeNow()) or k, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(offset, offset),
				ZIndex = art.ZIndex,
				Parent = art
			})

			return
		end
	end

	local v6

	if reward.money then
		v6 = Kit.hasIcon("moneyStack") and "moneyStack" or "money"
	else
		v6 = Kit.hasIcon("wardrobe") and "wardrobe" or "star"
	end

	Kit.snapIcon(Kit.icon(v6, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(offset, offset),
		ZIndex = art.ZIndex,
		Parent = art
	}))
end

local function paintPageEgg(p, p2)
	if PixelUi.art(p, p2.icon) then
		return
	end

	if Kit.hasIcon(p2.icon) then
		Kit.setIcon(p, p2.icon)
	elseif v3[p2.id] then
		PetArt.paintEgg(p, v3[p2.id], false)
	end
end

local function rarityColor(p) -- 2 equivalent calls inferred from this helper
	local rarity = Guns.rarities[p.tier]
	return if rarity then rarity.color else color2
end

local function paintKnown(p, flag: boolean)
	for _, guiObject in p.holder:GetDescendants() do
		if guiObject:IsA("ImageLabel") and guiObject.Name ~= "PetGlow" then
			local imageColor = if flag then color2 else color7
			guiObject.ImageColor3 = imageColor
		elseif guiObject:IsA("Frame") and guiObject.BackgroundTransparency < 1 then
			local bookColor = guiObject:GetAttribute("BookColor")

			if flag then
				if typeof(bookColor) == "Color3" then
					guiObject.BackgroundColor3 = bookColor
					guiObject:SetAttribute("BookColor", nil)
				end
			else
				if bookColor == nil then
					guiObject:SetAttribute("BookColor", guiObject.BackgroundColor3)
				end

				guiObject.BackgroundColor3 = color7
			end
		end
	end
end

function PetBook.new(parent, vector2: Vector2, window)
	textWrapped = Kit.isTouch()
	local self = setmetatable({}, PetBook)
	self.window = window
	self.request = Net.get("Request")
	self.page = nil
	self.pending = {}
	self.time = 0
	self.root = Create("Frame", {
		Name = "PetBook",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent
	})

	self.bodyH = vector2.Y
	self.rightX = 284
	self.rightW = vector2.X - self.rightX - 18
	self.countH = textWrapped and 130 or 100
	self.eggTop = 18 + self.countH + 10
	self.eggCards = {}
	self.cells = {}
	self.cellsTop = 148
	self.rewardH = textWrapped and 195 or 150
	self.cellH = self.bodyH - 18 - self.rewardH - 12 - self.cellsTop
	self.rewardTop = self.cellsTop + self.cellH + 12
	self:createCount()
	self:createHead()
	self:createRewards()
	self:createPreview()
	return self
end

function PetBook:createCount()
	local countH = self.countH
	local parent = plate("ui_card", {
		Name = "Count",
		Position = UDim2.fromOffset(18, 18),
		Size = UDim2.fromOffset(250, countH),
		Parent = self.root
	})

	self.countTitle = Kit.label({
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.fromOffset(226, textWrapped and 34 or 26),
		FontFace = font.display,
		Text = "PETS FOUND",
		TextSize = textWrapped and 25 or 19,
		Fit = 12,
		TextColor3 = color4,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = parent
	})
	local v6 = (textWrapped and 34 or 26) + 6 + 2

	self.countBar = Kit.bar({
		Position = UDim2.fromOffset(12, v6),
		Size = UDim2.fromOffset(226, textWrapped and 18 or 14),
		Color = Color3.fromRGB(120, 200, 255),
		ZIndex = 2,
		Parent = parent
	})
	local v7 = v6 + (textWrapped and 18 or 14) + 4

	self.countNext = Kit.label({
		Position = UDim2.fromOffset(12, v7),
		Size = UDim2.fromOffset(226, countH - v7 - 6),
		FontFace = font.bold,
		Text = "",
		TextSize = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
		Fit = not textWrapped and 11 or math.max(textWrapped and 14 or 11, 27),
		TextWrapped = true,
		TextColor3 = color5,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = parent
	})

	self.countClaim = Kit.button({
		Position = UDim2.fromOffset(12, v7),
		Size = UDim2.fromOffset(226, countH - v7 - 8),
		Kind = "primary",
		Text = "Claim",
		TextSize = textWrapped and 21 or 16,
		ZIndex = 3,
		OnClick = function()
			self:claim({ count = true }, "count")
		end,
		Parent = parent
	})
end

function PetBook:buildEggCards(list)
	local ids = {}

	for _, item in list do
		table.insert(ids, item.id)
	end

	local joined = table.concat(ids, ",")

	if joined == self.eggLayout then
		return
	end

	self.eggLayout = joined

	for _, eggCard in self.eggCards do
		eggCard.button:Destroy()
	end

	table.clear(self.eggCards)
	local v6 = self.bodyH - 18 - self.eggTop
	local v7 = math.min(textWrapped and 135 or 104, (math.floor((v6 - (#list - 1) * 8) / math.max(#list, 1))))

	for k, item in list do
		local v8 = plate("ui_card", {
			Name = `Egg{item.id}`,
			ClassName = "TextButton",
			Position = UDim2.fromOffset(18, self.eggTop + (k - 1) * (v7 + 8)),
			Size = UDim2.fromOffset(250, v7),
			Parent = self.root
		})

		local selected = edge(v8, 2)
		local v9 = math.min(v7 - 18, 66)
		paintPageEgg(Create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(v9, v9),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 3,
			Parent = v8
		}), item)
		local v10 = v9 + 10 + 10
		local v11 = 250 - v10 - 12
		local v12 = textWrapped and 31 or 24
		local label = Kit.label({
			Position = UDim2.fromOffset(v10, 8),
			Size = UDim2.fromOffset(v11, v12),
			FontFace = font.display,
			Text = item.from,
			TextSize = textWrapped and 21 or 16,
			Fit = 10,
			Outline = 2,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
			Parent = v8
		})

		local v13 = v12 + 8 + 4
		local bar = Kit.bar({
			Position = UDim2.fromOffset(v10 + 2, v13),
			Size = UDim2.fromOffset(v11 - 4, textWrapped and 16 or 12),
			Color = color4,
			ZIndex = 3,
			Parent = v8
		})
		local v14 = v13 + (textWrapped and 16 or 12) + 3

		local label2 = Kit.label({
			Position = UDim2.fromOffset(v10, v14),
			Size = UDim2.fromOffset(
				v11,
				(math.max(v7 - v14 - 4, not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)))
			),
			FontFace = font.heavy,
			Text = "",
			TextSize = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
			Fit = not textWrapped and 11 or math.max(textWrapped and 14 or 11, 27),
			TextColor3 = color5,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
			Parent = v8
		})

		v8.Activated:Connect(function()
			self:selectPage(item.id)
		end)
		table.insert(self.eggCards, {
			id = item.id,
			button = v8,
			selected = selected,
			name = label,
			bar = bar,
			count = label2
		})
	end
end

function PetBook:createHead()
	local v6 = Create("Frame", {
		Name = "Head",
		Position = UDim2.fromOffset(self.rightX, 18),
		Size = UDim2.fromOffset(self.rightW, 118),
		BackgroundColor3 = v5.Camp,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = self.root
	}, { Create("UIStroke", {
			Color = color3,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	self.head = v6
	self.headArt = Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 1,
		Parent = v6
	})

	Create("Frame", {
		Size = UDim2.fromScale(0.75, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = v6
	}, { Create("UIGradient", {
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
		}) })

	glow(v6, {
		Position = UDim2.fromOffset(70, 59),
		Size = UDim2.fromOffset(150, 150),
		Color = Color3.fromRGB(255, 244, 192),
		Transparency = 0.45,
		ZIndex = 3
	})

	self.headEgg = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(70, 59),
		Size = UDim2.fromOffset(96, 96),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 4,
		Parent = v6
	})

	self.headTitle = Kit.label({
		Position = UDim2.fromOffset(136, 14),
		Size = UDim2.fromOffset(self.rightW - 136 - 14, textWrapped and 52 or 40),
		FontFace = font.display,
		Text = "",
		TextSize = textWrapped and 42 or 32,
		Fit = 18,
		Outline = 3,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = v6
	})
	self.headSub = Kit.label({
		Position = UDim2.fromOffset(138, (textWrapped and 52 or 40) + 14 + 4),
		Size = UDim2.fromOffset(self.rightW - 136 - 14, textWrapped and 34 or 26),
		FontFace = font.heavy,
		Text = "",
		TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = v6
	})
end

function PetBook:buildCells(cellsPage: string)
	if self.cellsPage == cellsPage then
		return
	end

	self.cellsPage = cellsPage

	for _, cell in self.cells do
		cell.figure.destroy()
		cell.frame:Destroy()
	end

	table.clear(self.cells)
	local pagePets = Pets.pagePets(cellsPage)
	local v6 = math.min(#pagePets, 6)
	local v7 = math.floor((self.rightW - 60) / 6)
	local v8 = v6 * v7 + (v6 - 1) * 12
	local v9 = self.rightX + math.floor((self.rightW - v8) / 2)
	local cellH = self.cellH
	local v10 = textWrapped and 36 or 28
	local v11 = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)

	local size = math.floor((math.min(v7 + 4, (cellH - v10 - v11 - 14) * 1.1)))
	local v12 = cellH - v10 - 10

	for k, pagePet in pagePets do
		if k > 6 then
			break
		end

		local v13 = plate("ui_card", {
			Name = pagePet.id,
			ClassName = "TextButton",
			Position = UDim2.fromOffset(v9 + (k - 1) * (v7 + 12), self.cellsTop),
			Size = UDim2.fromOffset(v7, cellH),
			Parent = self.root
		})

		v13.ClipsDescendants = true
		local light = glow(v13, {
			Position = UDim2.new(0.5, 0, 0, v12 - size * 0.4),
			Size = UDim2.fromOffset(v7 * 1.9, cellH * 1.1),
			Transparency = 0.32,
			ZIndex = 2
		})

		local figure = PetArt.figure({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(v7 / 2, v12 + math.floor(size * 0.05)),
			Size = size,
			ZIndex = 3,
			Parent = v13
		})

		local label = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, v12 - size * 0.3),
			Size = UDim2.fromOffset(v7 - 8, (math.floor(size * 0.5))),
			FontFace = font.display,
			Text = "?",
			TextSize = math.floor(size * 0.38),
			TextColor3 = Color3.fromRGB(216, 210, 240),
			Outline = 3,
			ZIndex = 5,
			Parent = v13
		})
		local label2 = Kit.label({
			Position = UDim2.fromOffset(8, 7),
			Size = UDim2.fromOffset(v7 - 16, v11),
			FontFace = font.heavy,
			Text = "",
			TextSize = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
			Fit = 9,
			Outline = 1.5,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
			Parent = v13
		})

		local v14 = Create("Frame", {
			Position = UDim2.fromOffset(6, v11 + 7 + 3),
			Size = UDim2.fromOffset(textWrapped and 60 or 46, textWrapped and 29 or 22),
			BackgroundColor3 = Color3.fromRGB(255, 42, 42),
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 6,
			Parent = v13
		}, { Create("UIStroke", {
				Color = color3,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}) })

		Kit.label({
			Size = UDim2.fromScale(1, 1),
			FontFace = font.display,
			Text = "NEW",
			TextSize = textWrapped and 18 or 14,
			Fit = 9,
			Outline = 1.5,
			ZIndex = 7,
			Parent = v14
		})

		local label3 = Kit.label({
			Position = UDim2.fromOffset(4, cellH - v10 - 8),
			Size = UDim2.fromOffset(v7 - 8, v10),
			FontFace = font.display,
			Text = pagePet.name,
			TextSize = textWrapped and 23 or 18,
			Fit = 10,
			Outline = 2,
			ZIndex = 5,
			Parent = v13
		})

		local border = edge(v13, 4)
		v13.Activated:Connect(function()
			self:openPreview(pagePet.id)
		end)
		table.insert(self.cells, {
			pet = pagePet,
			frame = v13,
			light = light,
			figure = figure,
			question = label,
			chip = label2,
			newTag = v14,
			name = label3,
			border = border
		})
	end
end

function PetBook:createRewards()
	local rewardH = self.rewardH
	local v6 = plate("ui_inset", {
		Name = "Rewards",
		Position = UDim2.fromOffset(self.rightX, self.rewardTop),
		Size = UDim2.fromOffset(self.rightW, rewardH),
		Parent = self.root
	})

	Kit.label({
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.fromOffset(textWrapped and 286 or 220, textWrapped and 31 or 24),
		FontFace = font.display,
		Text = "PAGE REWARDS",
		TextSize = textWrapped and 21 or 16,
		Fit = 11,
		TextColor3 = color4,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = v6
	})

	self.rewardBox = v6
	local v7

	if textWrapped then
		v7 = (not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27)) * 2 + 2
	else
		v7 = (not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)) + 4
	end

	local v8 = (not textWrapped and 13 or math.max(textWrapped and 17 or 13, 27)) + 4

	self.trackY = math.floor((rewardH - (v7 + 70 + v8)) / 2 + 35) + 6
	self.trackX = textWrapped and 143 or 110
	self.trackW = self.rightW - self.trackX - (textWrapped and 156 or 120)
	self.track = Kit.bar({
		Position = UDim2.fromOffset(self.trackX - (textWrapped and 117 or 90), self.trackY - 8),
		Size = UDim2.fromOffset(self.trackW + (textWrapped and 117 or 90), 16),
		Color = color6,
		ZIndex = 2,
		Parent = v6
	})

	self.nodes = {}
	local v9

	if textWrapped then
		v9 = math.floor(self.trackW / 3) - 8
	else
		v9 = textWrapped and 286 or 220
	end

	for i = 0, 2 do
		local v10 = plate("ui_card", {
			Name = `Node{i}`,
			ClassName = "TextButton",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, self.trackY),
			Size = UDim2.fromOffset(70, 70),
			ZIndex = 4,
			Parent = v6
		})

		local light = glow(v6, {
			Position = UDim2.fromOffset(0, self.trackY),
			Size = UDim2.fromOffset(140, 140),
			Color = color6,
			Transparency = 0.45,
			ZIndex = 3
		})

		local art = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(48, 48),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = v10
		})

		local ring = edge(v10, 6)
		local label = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 6, 0, -10),
			Size = UDim2.fromOffset(30, 30),
			FontFace = font.display,
			Text = "✓",
			TextSize = 26,
			TextColor3 = color6,
			Outline = 2,
			ZIndex = 7,
			Parent = v10
		})
		local label2 = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(0, self.trackY + 35 + 4),
			Size = UDim2.fromOffset(v9, v7),
			FontFace = font.heavy,
			Text = "",
			TextSize = not textWrapped and 14 or math.max(textWrapped and 18 or 14, 27),
			Fit = not textWrapped and 10 or math.max(textWrapped and 13 or 10, 27),
			TextWrapped = textWrapped,
			Outline = 1.5,
			ZIndex = 4,
			Parent = v6
		})
		local label3 = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(0, self.trackY + 35 + 4 + v7),
			Size = UDim2.fromOffset(v9, v8),
			FontFace = font.bold,
			Text = "",
			TextSize = not textWrapped and 13 or math.max(textWrapped and 17 or 13, 27),
			Fit = not textWrapped and 10 or math.max(textWrapped and 13 or 10, 27),
			TextColor3 = color5,
			ZIndex = 4,
			Parent = v6
		})

		v10.Activated:Connect(function()
			if self.page and Pets.pageState(self:pets(), self.page, i) == "ready" then
				self:claim({ page = self.page, grade = i }, `{self.page}:{i}`)
			end
		end)
		self.nodes[i] = {
			button = v10,
			light = light,
			art = art,
			ring = ring,
			check = label,
			label = label2,
			sub = label3
		}
	end
end

function PetBook:createPreview()
	local v6 = self.bodyH - 36
	local v7 = plate("ui_card", {
		Name = "Preview",
		ClassName = "TextButton",
		Position = UDim2.fromOffset(self.rightX, 18),
		Size = UDim2.fromOffset(self.rightW, v6),
		ZIndex = 20,
		Parent = self.root
	})

	v7.Visible = false
	local v8 = math.floor(self.rightW * 0.48)
	local v9 = v6 - 32
	local v10 = Create("Frame", {
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(v8, v9),
		BackgroundColor3 = v5.Camp,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 21,
		Parent = v7
	}, { Create("UIStroke", {
			Color = color3,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	self.previewArt = Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 21,
		Parent = v10
	})

	self.previewGlow = glow(v10, {
		Position = UDim2.fromScale(0.5, 0.6),
		Size = UDim2.fromOffset(v8 * 1.5, v9 * 0.9),
		Transparency = 0.25,
		ZIndex = 22
	})

	local size = math.floor((math.min(v8 * 0.68, v9 * 0.62)))
	self.previewFigure = PetArt.figure({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(v8 / 2, v9 - math.floor(v9 * 0.14) + math.floor(size * 0.05)),
		Size = size,
		Grounded = true,
		ZIndex = 23,
		Parent = v10
	})

	self.previewEdge = edge(v10, 24)
	self.previewStage = v10
	local v11 = v8 + 16 + 18
	local v12 = self.rightW - v11 - 16
	local total = 18
	local function line(p: number, p2)
		p2.Position = UDim2.fromOffset(v11, total)
		p2.Size = UDim2.fromOffset(v12, p)
		p2.TextXAlignment = Enum.TextXAlignment.Left
		p2.ZIndex = 22
		p2.Parent = v7
		total += p + 4
		return Kit.label(p2)
	end

	self.previewName = line(textWrapped and 55 or 42, {
		FontFace = font.display,
		TextSize = textWrapped and 42 or 32,
		Fit = 16,
		Outline = 3
	})
	self.previewTier = line((not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27)) + 6, {
		FontFace = font.heavy,
		TextSize = not textWrapped and 18 or math.max(textWrapped and 23 or 18, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		Outline = 1.5
	})
	self.previewFrom = line((not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27)) + 6, {
		FontFace = font.bold,
		TextSize = not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		TextColor3 = color5
	})
	total += 10
	self.previewPower = line((not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27)) * 2 + 10, {
		FontFace = font.heavy,
		TextSize = not textWrapped and 17 or math.max(textWrapped and 22 or 17, 27),
		Fit = not textWrapped and 12 or math.max(textWrapped and 16 or 12, 27),
		TextWrapped = true,
		TextColor3 = color4,
		Outline = 1.5,
		TextYAlignment = Enum.TextYAlignment.Top
	})
	local v13 = textWrapped and 60 or 46
	local v14 = textWrapped and 170 or 180
	local v15 = v6 - 16 - v13 - 10 - v14
	self.previewSkill = line(
		math.max(v15 - 10 - total, not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27)),
		{
			FontFace = font.bold,
			TextSize = not textWrapped and 15 or math.max(textWrapped and 20 or 15, 27),
			Fit = not textWrapped and 11 or math.max(textWrapped and 14 or 11, 27),
			TextWrapped = true,
			TextColor3 = color2,
			TextYAlignment = Enum.TextYAlignment.Top
		}
	)

	local v16 = math.floor((v12 - 16) / 3)
	local v17 = textWrapped and 31 or 24
	local size2 = math.floor((math.min(v16 - 14, v14 - v17 - 22)))
	self.previewGrades = {}

	for i = 0, 2 do
		local v18 = plate("ui_inset", {
			Position = UDim2.fromOffset(v11 + i * (v16 + 8), v15),
			Size = UDim2.fromOffset(v16, v14),
			ZIndex = 22,
			Parent = v7
		})

		local figure = PetArt.figure({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(v16 / 2, v14 - v17 - 8 + math.floor(size2 * 0.05)),
			Size = size2,
			ZIndex = 23,
			Parent = v18
		})

		local label = Kit.label({
			Position = UDim2.fromOffset(4, v14 - v17 - 6),
			Size = UDim2.fromOffset(v16 - 8, v17),
			FontFace = font.display,
			Text = "",
			TextSize = textWrapped and 21 or 16,
			Fit = 10,
			Outline = 1.5,
			ZIndex = 24,
			Parent = v18
		})
		local label2 = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -6, 0, 4),
			Size = UDim2.fromOffset(v16 - 12, (not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27)) + 4),
			FontFace = font.display,
			Text = "",
			TextSize = not textWrapped and 16 or math.max(textWrapped and 21 or 16, 27),
			Fit = not textWrapped and 11 or math.max(textWrapped and 14 or 11, 27),
			Outline = 1.5,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 24,
			Parent = v18
		})

		local border = edge(v18, 25)
		self.previewGrades[i] = {
			card = v18,
			mini = figure,
			label = label,
			count = label2,
			border = border
		}
	end

	Kit.button({
		Position = UDim2.fromOffset(v11, v6 - 16 - v13),
		Size = UDim2.fromOffset(v12, v13),
		Kind = "secondary",
		Text = "Back to page",
		TextSize = textWrapped and 23 or 18,
		ZIndex = 23,
		OnClick = function()
			self:closePreview()
		end,
		Parent = v7
	})

	self.preview = v7
end

function PetBook:pets()
	local profile = self.window.profile
	return profile and profile.pets or {}
end

function PetBook:selectPage(page: string)
	self:closePreview()

	if self.page == page then
		return
	end

	self:markSeen()
	self.page = page
	Sounds.play("UIClick")
	self:refresh()
end

function PetBook:markSeen()
	local dexNew = self:pets().dexNew

	if not self.page or typeof(dexNew) ~= "table" then
		return
	end

	for _, v6 in Pets.pagePets(self.page) do
		if dexNew[v6.id] then
			self.request:FireServer("PetBookSeen", v6.id)
		end
	end
end

function PetBook:claim(p, p2: string)
	if self.pending[p2] then
		return
	end

	self.pending[p2] = os.clock()
	Sounds.play("UIClick")
	self.request:FireServer("PetBookClaim", p)
	self:refresh()
	task.delay(4, function()
		if self.pending[p2] then
			self.pending[p2] = nil
			self:refresh()
		end
	end)
end

function PetBook.hasReward(p)
	local pets = p and p.pets
	local success, result = pcall(Pets.bookClaimable, pets)
	return success and result == true
end

function PetBook:openPreview(previewId: string)
	local v6 = Pets.byId[previewId]
	local v7 = self.page and Pets.pageById[self.page]

	if not (v6 and v7) then
		return
	end

	if not self.preview.Visible then
		Sounds.play("UIClick")
	end

	local pets = self:pets()
	local dexGrade = Pets.dexGrade(pets, previewId)
	local visible = dexGrade >= 0
	local v8 = rarityColor(v6) -- inferred equivalent call
	self.previewId = previewId
	self.previewFigure.set(previewId, math.max(dexGrade, 0), false, false)
	paintKnown(self.previewFigure, visible)
	self:paintBanner(self.previewArt, self.previewStage, v7.id)
	self.previewGlow.ImageColor3 = v8
	self.previewGlow.Visible = visible
	paintEdge(self.previewEdge, dexGrade, v8)
	local previewName = self.previewName
	local text

	if visible then
		if dexGrade > 0 then
			text = `{Pets.gradeNames[dexGrade]} {v6.name}`
		else
			text = v6.name
		end
	else
		text = "???"
	end

	previewName.Text = text

	PetArt.paintGrade(self.previewName, not visible and 0 or dexGrade, color2)
	local rarity = Guns.rarities[v6.tier]
	self.previewTier.Text = string.upper(rarity and rarity.name or v6.tier)
	self.previewTier.TextColor3 = v8
	self.previewFrom.Text = `From {v7.from}`
	local success, result = pcall(Pets.powerText, previewId, (math.max(dexGrade, 0)))
	self.previewPower.Text = not visible and "Hatch it to see its power!" or not success and "" or result
	local success2, result2 = pcall(Pets.skillText, previewId, (math.max(dexGrade, 0)))
	self.previewSkill.Text = (not visible or not success2 or typeof(result2) ~= "string") and "" or result2
	local v9

	if typeof(pets.owned) == "table" then
		v9 = pets.owned[previewId]
	end

	for k, previewGrade in self.previewGrades do
		local v10 = k <= dexGrade
		local v11 = typeof(v9) == "table" and tonumber(v9[Pets.gradeKeys[k]]) or 0
		previewGrade.mini.set(previewId, k, false, false)
		previewGrade.mini.still()
		paintKnown(previewGrade.mini, v10)
		previewGrade.label.Text = `{v10 and "✓ " or ""}{Pets.gradeNames[k] or "Normal"}`

		if v10 then
			PetArt.paintGrade(previewGrade.label, k, color6)
		else
			PetArt.paintGrade(previewGrade.label, 0, color5)
		end

		previewGrade.count.Text = not (v11 > 0) and "" or `x{v11}`
		paintEdge(previewGrade.border, not v10 and -1 or k, v8)
	end

	self.preview.Visible = true
	local dexNew = pets.dexNew

	if typeof(dexNew) == "table" and dexNew[previewId] then
		self.request:FireServer("PetBookSeen", previewId)
	end
end

function PetBook:closePreview()
	self.preview.Visible = false
	self.previewId = nil
end

function PetBook:paintBanner(p, p2, p3: string)
	p2.BackgroundColor3 = v5[p3] or v5.Camp
	p.Image = ""
	p.ImageRectSize = Vector2.zero

	for _, v6 in v4[p3] or {} do
		if PixelUi.art(p, v6, Enum.ScaleType.Crop) then
			break
		end
	end
end

function PetBook:refresh()
	local pets = self:pets()
	local bookPages = Pets.bookPages()
	self:buildEggCards(bookPages)

	if #bookPages == 0 then
		return
	end

	if not (self.page and Pets.pageById[self.page]) then
		self.page = bookPages[1].id
	end

	local v6 = Pets.pageById[self.page]
	local dexNew = pets.dexNew or {}

	local bookCount, v7 = Pets.bookCount(pets)
	local v8 = Pets.bookSteps()[Pets.bookCountGot(pets) + 1]
	self.countTitle.Text = `PETS FOUND  {bookCount} / {v7}`
	self.countBar.set(not (v7 > 0) and 0 or math.clamp(bookCount / v7, 0, 1))
	local visible

	if v8 == nil or not (v8.need <= bookCount) then
		visible = false
	else
		visible = not self.pending.count
	end

	self.countClaim.root.Visible = visible

	if v8 then
		self.countClaim.setText(`Claim {rewardText(v8.reward)}`)
	end

	Kit.redDot(self.countClaim.root, visible, 16)
	self.countNext.Visible = not visible
	self.countNext.Text = not v8 and "You got every collection reward!"
		or `Next: {v8.need} pets → {rewardText(v8.reward)}`

	for _, eggCard in self.eggCards do
		local pageProgress, v9 = Pets.pageProgress(pets, eggCard.id, 0)
		local v10 = false

		for i = 0, Pets.maxGrade do
			if Pets.pageState(pets, eggCard.id, i) == "ready" then
				v10 = true
			end
		end

		local flag = false

		for _, v11 in Pets.pagePets(eggCard.id) do
			if dexNew[v11.id] then
				flag = true
			end
		end

		eggCard.count.Text = `{pageProgress} / {v9}{flag and "  · NEW!" or ""}`
		local count = eggCard.count
		local textColor

		if flag then
			textColor = Color3.fromRGB(255, 120, 120)
		else
			textColor = color5
		end

		count.TextColor3 = textColor
		eggCard.bar.set(not (v9 > 0) and 0 or pageProgress / v9)
		paintEdge(eggCard.selected, eggCard.id == self.page and 0 or -1, color4)
		Kit.redDot(eggCard.button, v10, 18)
	end

	self:paintBanner(self.headArt, self.head, v6.id)
	paintPageEgg(self.headEgg, v6)
	self.headTitle.Text = v6.title or `{string.upper(v6.from)} PETS`
	local pageProgress, v9 = Pets.pageProgress(pets, v6.id, 0)
	local count = 0

	for _, v10 in Pets.pagePets(v6.id) do
		if dexNew[v10.id] then
			count += 1
		end
	end

	self.headSub.Text = `{pageProgress} of {v9} found{not (count > 0) and "" or ` · {count} new!`}`

	self:buildCells(v6.id)

	for _, cell in self.cells do
		local dexGrade = Pets.dexGrade(pets, cell.pet.id)
		local visible2 = dexGrade >= 0
		local imageColor = rarityColor(cell.pet) -- inferred equivalent call
		cell.figure.set(cell.pet.id, math.max(dexGrade, 0), false, false)
		cell.figure.still()
		paintKnown(cell.figure, visible2)
		cell.question.Visible = not visible2
		cell.light.Visible = visible2
		cell.light.ImageColor3 = imageColor
		cell.name.Text = not visible2 and "???" or cell.pet.name
		local name = cell.name
		local textColor

		if visible2 then
			textColor = color2
		else
			textColor = Color3.fromRGB(143, 136, 170)
		end

		name.TextColor3 = textColor
		local rarity = Guns.rarities[cell.pet.tier]
		local chip = cell.chip
		local v10

		if dexGrade > 0 then
			v10 = Pets.gradeNames[dexGrade]
		else
			v10 = rarity and rarity.name or cell.pet.tier
		end

		chip.Text = string.upper(v10)
		local paintGrade = PetArt.paintGrade
		local chip2 = cell.chip
		local v11 = math.max(dexGrade, 0)
		local v12

		if visible2 then
			v12 = imageColor
		else
			v12 = Color3.fromRGB(110, 104, 136)
		end

		paintGrade(chip2, v11, v12)
		paintEdge(cell.border, dexGrade, imageColor)
		local visible3 = dexNew[cell.pet.id] == true
		cell.newTag.Visible = visible3
	end

	local v10 = {}

	if v6.rewards[0] then
		table.insert(v10, 0)
	end

	if v6.rewards[1] then
		table.insert(v10, 1)
	end

	if v6.rewards[2] then
		table.insert(v10, 2)
	end

	local flag = true
	local v11 = 0
	local v12 = 0

	for k, v13 in v10 do
		local node = self.nodes[v13]
		local v14 = k / #v10
		local v15 = self.trackX + self.trackW * v14
		node.button.Position = UDim2.fromOffset(v15, self.trackY)
		node.light.Position = UDim2.fromOffset(v15, self.trackY)
		node.label.Position = UDim2.fromOffset(v15, node.label.Position.Y.Offset)
		node.sub.Position = UDim2.fromOffset(v15, node.sub.Position.Y.Offset)
		local reward = v6.rewards[v13]
		local pageState = Pets.pageState(pets, v6.id, v13)
		local pageProgress2, v16 = Pets.pageProgress(pets, v6.id, v13)
		local v17 = self.pending[`{v6.id}:{v13}`] ~= nil
		local visible2

		if pageState == "ready" then
			visible2 = not v17
		else
			visible2 = false
		end

		if node.reward ~= reward then
			node.reward = reward
			paintReward(node.art, reward)
		end

		node.light.Visible = visible2
		paintEdge(node.ring, visible2 and 0 or -1, color6)
		node.check.Visible = pageState == "claimed"
		node.button.Visible = true
		node.label.Visible = true
		node.sub.Visible = true
		node.label.Text = `{v2[v13]}: {rewardText(reward)}`
		local label = node.label
		local textColor

		if pageState == "claimed" or visible2 then
			textColor = color2
		else
			textColor = color5
		end

		label.TextColor3 = textColor
		node.sub.Text = pageState == "claimed" and "Claimed"
			or visible2 and "Tap to claim!"
			or v17 and "..."
			or `{pageProgress2} / {v16}`
		local sub = node.sub
		local textColor2 = if visible2 then color6 else color5
		sub.TextColor3 = textColor2
		Kit.redDot(node.button, visible2, 16)

		for _, image in node.art:GetDescendants() do
			if image:IsA("ImageLabel") then
				image.ImageTransparency = pageState == "claimed" and 0.5 or 0
			end
		end

		if not flag then
			continue
		end

		if v16 > 0 and v16 <= pageProgress2 then
			v12 = v14
			v11 = v12
		else
			v12 = v11 + (v14 - v11) * (not (v16 > 0) and 0 or pageProgress2 / v16)
			flag = false
		end
	end

	for i = 0, 2 do
		if v6.rewards[i] then
			continue
		end

		local node = self.nodes[i]
		node.button.Visible = false
		node.light.Visible = false
		node.label.Visible = false
		node.sub.Visible = false
	end

	local v13 = (textWrapped and 117 or 90) / (self.trackW + (textWrapped and 117 or 90))
	self.track.set(v12 <= 0 and 0 or v13 + (1 - v13) * v12)

	if self.previewId then
		self:openPreview(self.previewId)
	end
end

function PetBook:onPetResult(p)
	if p.kind ~= "PetBookClaim" then
		return
	end

	table.clear(self.pending)

	if p.ok then
		Sounds.play("LevelUp")
	end

	if self.root.Visible then
		self:refresh()
	end
end

function PetBook:show(visible: boolean)
	if not visible and self.root.Visible then
		self:markSeen()
		self:closePreview()
	end

	self.root.Visible = visible

	if visible then
		self:refresh()
	end
end

function PetBook:update(p: number)
	if not self.root.Visible then
		return
	end

	self.time += p

	if self.preview.Visible then
		local v6 = self.time % 5
		self.previewFigure.draw(p, self.time, v6 < 3.5 and "idle" or "walk", 1)
	end

	local imageTransparency = math.sin(self.time * 4) * 0.15 + 0.4

	for _, node in self.nodes do
		if node.light.Visible then
			node.light.ImageTransparency = imageTransparency
		end
	end
end

return PetBook