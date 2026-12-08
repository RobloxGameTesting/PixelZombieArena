local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local Crates = require(ReplicatedStorage.Shared.Defs.Crates)

local Sounds = require(script.Parent.Parent.Sounds)
local Music = require(script.Parent.Parent.Music)
local LowEnd = require(script.Parent.Parent.LowEnd)
local Fx = require(script.Parent.Parent.Fx)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Create = require(script.Parent.Create)
local HolidayDeco = require(script.Parent.HolidayDeco)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)
local TopBar = require(script.Parent.TopBar)

local color = Style.color
local font = Style.font
local color2 = Color3.fromRGB(14, 12, 20)
local color3 = Color3.fromRGB(255, 225, 90)
local color4 = Color3.fromRGB(0, 255, 110)

local color5 = Color3.fromRGB(120, 255, 150)

local TowerHud = {}
TowerHud.__index = TowerHud
local v = false

local v2 = { costume = "wardrobe", egg = "starterPack", tokens = "gingerbread", crate = "crate" }

local v3 = {
	fx_blizzard = { icon = "fxSnowflake", color = Color3.fromRGB(170, 225, 255) }
}

local function ladderIcon(p, data)
	local v4

	if data.kind == "costume" and typeof(data.item) == "string" then
		v4 = v3[data.item]
	end

	if v4 and Kit.hasIcon(v4.icon) then
		Kit.setIcon(p, v4.icon)
		p.ImageColor3 = v4.color
	else
		if data.kind == "tokens" then
			HolidayDeco.tokenIcon(p)
			return
		end

		local v5 = v2[data.kind] or "crate"

		if data.kind == "crate" and typeof(data.item) == "string" then
			local v6 = Crates.series[data.item]

			if v6 and v6.icon and Kit.hasIcon(v6.icon) then
				v5 = v6.icon
			end
		end

		Kit.setIcon(p, not Kit.hasIcon(v5) and "crate" or v5)
		p.ImageColor3 = Color3.new(1, 1, 1)
	end
end

function TowerHud.new(root, options)
	local object = setmetatable({}, TowerHud)
	object.root = root
	object.options = options
	object.compact = options.compact == true
	object.time = 0
	object.step = 0
	object.best = 0
	object.runStart = nil
	local touch = Kit.isTouch()
	object.touch = touch
	local v4 = touch and 62 or 64
	local v5 = Create("TextButton", {
		Name = "LeaveTower",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0.5, touch and -142 or -170, 0, 10),
		Size = UDim2.fromOffset(v4, v4),
		BackgroundColor3 = HolidayDeco.RED,
		BackgroundTransparency = 0.05,
		AutoButtonColor = false,
		Text = "",
		Parent = root
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", {
			Color = color2,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	Kit.icon("uiClose", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.floor(v4 * 0.5), (math.floor(v4 * 0.5))),
		Parent = v5
	})

	Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 2),
		Size = UDim2.fromOffset(v4 + 30, 22),
		FontFace = font.heavy,
		Text = "Leave",
		TextSize = touch and 22 or 18,
		Outline = 2,
		Parent = v5
	})

	Kit.keyBadge(nil, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(touch and 34 or 30, touch and 34 or 30),
		ZIndex = 3,
		Parent = v5
	}, Enum.KeyCode.ButtonB, true)
	v5.MouseEnter:Connect(function()
		v5.BackgroundColor3 = HolidayDeco.RED:Lerp(Color3.new(1, 1, 1), 0.2)
	end)
	v5.MouseLeave:Connect(function()
		v5.BackgroundColor3 = HolidayDeco.RED
	end)
	v5.Activated:Connect(function()
		Sounds.play("UIClick")
		object:confirmLeave()
	end)
	object.leaveButton = v5
	local textSize = touch and 62 or 66
	local textSize2 = touch and 28 or 26
	local v6 = Create("Frame", {
		Name = "TowerSteps",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(460, textSize + textSize2 + 18),
		BackgroundTransparency = 1,
		Parent = root
	})

	object.card = v6
	local v7 = touch and 250 or 300

	if PixelUi.on() then
		object.cardBack = PixelUi.image("ui_card", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 2),
			Size = UDim2.new(0, v7, 1, -2),
			ImageTransparency = 0.25,
			Parent = v6
		})

		object.hardEdge = PixelUi.image("ui_card_edge", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = Color3.fromRGB(220, 50, 60),
			Visible = false,
			ZIndex = 2,
			Parent = object.cardBack
		})
	else
		object.cardBack = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 2),
			Size = UDim2.new(0, v7, 1, -2),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.68,
			BorderSizePixel = 0,
			Parent = v6
		}, { Create("UICorner", { CornerRadius = UDim.new(0, 14) }) })
	end

	object.stepSmall = math.floor(textSize * 0.5)
	object.stepLabel = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(v7 - 24, textSize),
		FontFace = font.display,
		RichText = true,
		Text = "",
		TextSize = textSize,
		Fit = 30,
		Outline = 3.5,
		Parent = v6
	})

	Create("UIScale", { Parent = object.stepLabel })
	local v8 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, textSize + 6),
		Size = UDim2.fromOffset(v7 - 24, textSize2 + 8),
		BackgroundTransparency = 1,
		Parent = v6
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.bestLabel = Kit.label({
		Size = UDim2.fromOffset(0, textSize2 + 6),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		Text = "BEST 0",
		TextSize = textSize2,
		TextColor3 = color3,
		Outline = 2.5,
		LayoutOrder = 1,
		Parent = v8
	})

	Create("UIScale", { Parent = object.bestLabel })
	object.subRow = v8

	object.nextGift = Kit.label({
		Position = UDim2.new(0, 0, 1, 2),
		Size = UDim2.new(1, 0, 0, textSize2 + 4),
		FontFace = font.display,
		Text = "",
		TextSize = textSize2 - 4,
		Fit = 14,
		TextColor3 = Color3.new(1, 1, 1),
		Outline = 2,
		RichText = true,
		Visible = false,
		Parent = v6
	})

	object:writeStep(0)
	object:placeTop()

	local v9 = Create("Frame", {
		Name = "TowerGift",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.8),
		Size = UDim2.fromOffset(touch and 540 or 480, touch and 150 or 136),
		BackgroundColor3 = color.panelEdge,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 20,
		Parent = root
	}, { Create("UIStroke", {
			Color = color2,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = HolidayDeco.RED,
		BorderSizePixel = 0,
		ZIndex = 21,
		Parent = v9
	})
	local v10 = touch and 150 or 136
	local label = Kit.label({
		Position = UDim2.fromOffset(v10, 16),
		Size = UDim2.new(1, -(v10 + 16), 0, touch and 44 or 40),
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = font.display,
		Text = "GIFT!",
		TextSize = touch and 40 or 36,
		Fit = 20,
		TextColor3 = color3,
		Outline = 3,
		ZIndex = 22,
		Parent = v9
	})

	local v11 = v10 - 28
	object.giftView = {
		root = v9,
		title = label,
		icon = Kit.icon("crate", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 16, 0.5, 4),
			Size = UDim2.fromOffset(v11, v11),
			ZIndex = 22,
			Parent = v9
		}),
		name = Kit.label({
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, v10, 1, -14),
			Size = UDim2.new(1, -(v10 + 16), 0, touch and 54 or 48),
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = font.display,
			Text = "",
			TextSize = touch and 36 or 32,
			Fit = 18,
			Outline = 2.5,
			ZIndex = 22,
			Parent = v9
		}),
		scale = Create("UIScale", { Parent = v9 }),
		untilAt = 0
	}

	object.giftQueue = {}

	local v12 = Create("Frame", {
		Name = "TowerBanner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.76),
		Size = UDim2.fromOffset(touch and 760 or 700, touch and 150 or 130),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = root
	})

	object.bannerScale = Create("UIScale", { Parent = v12 })
	object.bannerIcon = Kit.icon("crate", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(0, 0),
		Visible = false,
		Parent = v12
	})

	object.bannerTitle = Kit.label({
		Size = UDim2.new(1, 0, 0, touch and 74 or 64),
		FontFace = font.display,
		Text = "",
		TextSize = touch and 66 or 58,
		Fit = 28,
		TextColor3 = color3,
		Outline = 4,
		Parent = v12
	})

	object.bannerSub = Kit.label({
		Position = UDim2.fromOffset(0, touch and 76 or 66),
		Size = UDim2.new(1, 0, 0, touch and 66 or 56),
		FontFace = font.heavy,
		Text = "",
		TextSize = touch and 34 or 28,
		Fit = 18,
		TextWrapped = true,
		Outline = 3,
		Parent = v12
	})

	object.banner = v12
	object.bannerUntil = 0
	object.bannerQueue = {}

	if touch then
		local actionCircle = Kit.actionCircle("TextButton", {
			Name = "JumpButton",
			ZIndex = 5,
			Parent = root
		})
		actionCircle.Size = UDim2.fromOffset(190, 190)
		actionCircle.AnchorPoint = Vector2.new(1, 1)
		actionCircle.Position = UDim2.new(1, -28, 1, -28)
		Kit.icon("play", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.42),
			Size = UDim2.fromOffset(68, 68),
			Rotation = -90,
			ZIndex = 6,
			Parent = actionCircle
		})

		Kit.label({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -26),
			Size = UDim2.fromOffset(190, 44),
			FontFace = font.display,
			Text = "JUMP",
			TextSize = 36,
			Outline = 3,
			ZIndex = 6,
			Parent = actionCircle
		})

		local uiStroke = actionCircle:FindFirstChildOfClass("UIStroke")
		actionCircle.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1 then
				actionCircle.BackgroundTransparency = 0.45

				if uiStroke then
					uiStroke.Transparency = 0.2
				end

				if options.onJump then
					options.onJump(true)
				end
			end
		end)
		actionCircle.InputEnded:Connect(function(input)
			local userInputType = input.UserInputType

			if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.MouseButton1 then
				actionCircle.BackgroundTransparency = 0.62

				if uiStroke then
					uiStroke.Transparency = 0.6
				end

				if options.onJump then
					options.onJump(false)
				end
			end
		end)
		object.jumpButton = actionCircle
	end

	object.restoreTopBar = TopBar.hideExcept(nil, { "menu", "dev" })

	if not v then
		v = true
		object:showMoveHint()
	end

	return object
end

function TowerHud:showMoveHint()
	local touch = self.touch
	local gamepad = InputMode.isGamepad()
	local v4 = Create("Frame", {
		Name = "TowerMoveHint",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 25,
		Parent = self.root
	})

	local function pill(text: string, position: UDim2, anchorPoint: Vector2, p: string?)
		local parent = Create("Frame", {
			AnchorPoint = anchorPoint,
			Position = position,
			Size = UDim2.fromOffset(0, touch and 70 or 56),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(14, 20, 46),
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 25,
			Parent = v4
		}, {
			Create("UIStroke", {
				Color = color3,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})

		if p and Kit.hasIcon(p) then
			Kit.icon(p, {
				Size = UDim2.fromOffset(touch and 48 or 36, touch and 48 or 36),
				LayoutOrder = 1,
				ZIndex = 26,
				Parent = parent
			})
		end

		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			Text = text,
			TextSize = touch and 36 or 28,
			TextColor3 = Color3.new(1, 1, 1),
			Outline = 2.5,
			LayoutOrder = 2,
			ZIndex = 26,
			Parent = parent
		})

		return parent
	end

	if touch then
		pill("Drag here to move", UDim2.new(0.22, 0, 1, -120), Vector2.new(0.5, 1), "tap")

		if self.jumpButton then
			pill("Tap JUMP!", UDim2.new(1, -242, 1, -123), Vector2.new(1, 0.5))
		end
	elseif gamepad then
		local parent = pill("Move with the stick  ·  Jump", UDim2.new(0.5, 0, 1, -150), Vector2.new(0.5, 1))
		Kit.keyBadge(
			nil,
			{ Size = UDim2.fromOffset(40, 40), LayoutOrder = 3, ZIndex = 26, Parent = parent },
			Enum.KeyCode.ButtonA,
			true
		)
	else
		pill("Move: A  D   ·   Jump: Space", UDim2.new(0.5, 0, 1, -150), Vector2.new(0.5, 1))
	end

	self.moveHint = v4
	self.moveHintUntil = self.time + 8
end

function TowerHud:hideMoveHint()
	if self.moveHint then
		self.moveHint:Destroy()
		self.moveHint = nil
	end
end

function TowerHud.gutters(_): (number, number)
	return 0, 0
end

TowerHud.sideMargins = TowerHud.gutters

function TowerHud:clearBanners()
	table.clear(self.bannerQueue)
	self.banner.Visible = false
end

function TowerHud:writeStep(p: number)
	self.stepLabel.Text = `<font size="{self.stepSmall}" color="#FF8282">STEP </font>{p}`
end

local function pop(instance, scale: number)
	local uiScale = instance:FindFirstChildOfClass("UIScale")

	if not uiScale then
		return
	end

	uiScale.Scale = scale
	Kit.tween(uiScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
end

local color6 = Color3.fromRGB(200, 38, 50)
local color7 = Color3.fromRGB(220, 50, 60)
function TowerHud:setHard(flag: boolean)
	local v4 = flag == true

	if self.hard == v4 then
		return
	end

	self.hard = v4
	local cardBack = self.cardBack

	if not cardBack then
		return
	end

	if v4 and not self.hardChip then
		if not self.hardEdge then
			self.hardStroke = Create("UIStroke", {
				Color = color7,
				Thickness = 3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Parent = cardBack
			})
		end

		local touch = self.touch
		local v5 = touch and 32 or 26
		local hardChip = {
			Name = "HardChip",
			Size = UDim2.fromOffset(0, v5),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 0,
			ZIndex = 3,
			Parent = self.subRow
		}
		local v6

		if self.hardEdge then
			hardChip.ImageColor3 = color6
			v6 = PixelUi.image("ui_chip", hardChip)
		else
			hardChip.BackgroundColor3 = color6
			hardChip.BorderSizePixel = 0
			v6 = Create("Frame", hardChip, {
				Create("UIStroke", {
					Color = color2,
					Thickness = 2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				})
			})
		end

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, touch and 8 or 7),
			PaddingRight = UDim.new(0, touch and 10 or 9),
			Parent = v6
		})

		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = v6
		})
		local v7 = touch and 22 or 18
		Kit.icon("skull", {
			Size = UDim2.fromOffset(v7, v7),
			LayoutOrder = 1,
			ZIndex = 4,
			Parent = v6
		})
		Kit.label({
			Text = "HARD",
			FontFace = font.display,
			TextSize = touch and 24 or 19,
			Outline = 2,
			Size = UDim2.fromOffset(0, v5),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 4,
			Parent = v6
		})

		self.hardChip = v6
	end

	if self.hardChip then
		self.hardChip.Visible = v4
	end

	if self.hardEdge then
		self.hardEdge.Visible = v4
	end

	if self.hardStroke then
		self.hardStroke.Enabled = v4
	end
end

function TowerHud:setSteps(step: number, p: number)
	if self.peak == nil then
		self.peak = p
	elseif self.peak < step then
		local v4 = step // 100 * 100

		if self.peak < v4 and v4 >= 100 then
			self:celebrate(v4)
		end

		for _, v5 in self.options.checkpoints or {} do
			if self.peak < v5 and v5 <= step then
				self:checkpointUnlocked(v5)
			end
		end
	end

	self.peak = math.max(self.peak, p, step)
	self:setCheckpoint(self:checkpointFor(step, self.peak))

	if step < self.step and self.banner.Visible then
		self:clearBanners()
	end

	if step ~= self.step then
		self:writeStep(step)

		if self.step < step then
			pop(self.stepLabel, 1.12)
		end

		self.step = step
		self:placeLadderMarker()
		self:refreshNextChip()
	end

	if p ~= self.best then
		local v4 = self.best > 0
		self.bestLabel.Text = `BEST {p}`

		if v4 and self.best < p then
			pop(self.bestLabel, 1.3)
			self.bestLabel.TextColor3 = color4
			self.bestFlashUntil = self.time + 0.8
		end

		self.best = p
	end
end

local color8 = Color3.fromRGB(214, 40, 52)
local color9 = Color3.fromRGB(250, 246, 240)
local color10 = Color3.fromRGB(255, 200, 70)
local color11 = Color3.fromRGB(70, 76, 96)

local function rewardArt(icon, ladder)
	local v4 = {}

	if ladder.kind == "costume" and typeof(ladder.item) == "string" then
		table.insert(v4, "icon_item_" .. ladder.item)
	elseif ladder.kind == "egg" and typeof(ladder.item) == "string" then
		table.insert(v4, "icon_egg_" .. string.gsub(ladder.item, ":", ""))
	end

	local v5

	if ladder.kind == "costume" and typeof(ladder.item) == "string" then
		v5 = v3[ladder.item] ~= nil
	else
		v5 = false
	end

	if typeof(ladder.icon) == "string" and not v5 then
		table.insert(v4, ladder.icon)
	end

	for _, v6 in v4 do
		if PixelUi.sprite(v6) and PixelUi.art(icon, v6) then
			icon.ImageColor3 = Color3.new(1, 1, 1)
			return
		end
	end

	icon.ResampleMode = Enum.ResamplerMode.Default

	if typeof(ladder.icon) ~= "string" or ({ wardrobe = true })[ladder.icon] or not Kit.hasIcon(ladder.icon) then
		ladderIcon(icon, ladder)
		return
	end

	Kit.setIcon(icon, ladder.icon)
	icon.ImageColor3 = Color3.new(1, 1, 1)
end

function TowerHud:designHeight()
	local uiScale = self.root:FindFirstChildOfClass("UIScale")
	local y = self.root.AbsoluteSize.Y

	if uiScale and uiScale.Scale > 0 and y > 0 then
		return y / uiScale.Scale
	end

	return if self.touch then 720 else 1000
end

function TowerHud:placeTop()
	if not self.touch then
		return
	end

	local uiScale = self.root:FindFirstChildOfClass("UIScale")

	if not uiScale or uiScale.Scale <= 0 then
		return
	end

	local v4 = Kit.topBarBottom() / uiScale.Scale
	self.leaveButton.Position = UDim2.new(0.5, -142, 0, 10 - v4)
	self.card.Position = UDim2.new(0.5, 0, 0, 6 - v4)
end

function TowerHud:fitCenterCards()
	if not self.touch then
		return
	end

	self:placeTop()
	local uiScale = self.root:FindFirstChildOfClass("UIScale")
	local x = self.root.AbsoluteSize.X

	if not uiScale or uiScale.Scale <= 0 or x <= 0 then
		return
	end

	local v4 = x / uiScale.Scale - 460
	self.banner.Size = UDim2.fromOffset(math.clamp(v4, 420, 760), self.banner.Size.Y.Offset)
	self.giftView.root.Size = UDim2.fromOffset(math.clamp(v4, 420, 540), self.giftView.root.Size.Y.Offset)
end

function TowerHud:refitLadder()
	local ladder = self.ladder

	if not ladder or math.abs(self:designHeight() - ladder.designH) < 2 then
		return
	end

	local ladderList = self.ladderList
	self:buildLadder(ladder.total)

	if ladderList then
		self:setLadder(ladderList)
	end

	self:placeLadderMarker()
	self:refreshNextChip()
end

function TowerHud:buildLadder(total2: number)
	if not self.ladderWatch then
		self.ladderWatch = self.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			self:fitCenterCards()
			self:refitLadder()
		end)
	end

	self:fitCenterCards()

	if self.ladder then
		self.ladder.root:Destroy()
	end

	local touch = self.touch
	local v4 = touch and 10 or 84
	local v5 = self.jumpButton and 270 or 40
	local designHeight = self:designHeight()

	local height = math.max(1, designHeight - v4 - v5)
	local visible

	if touch then
		visible = math.min(5, total2)
	else
		visible = total2
	end

	local pitch = height / visible
	local slot = math.floor((math.min(pitch - 16, touch and 80 or 78)))
	local ropeX = slot / 2 + 6
	local v6 = slot + 12
	local v7 = Create("Frame", {
		Name = "TowerLadder",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -(touch and 30 or 40), 0, v4),
		Size = UDim2.fromOffset(v6, height),
		BackgroundTransparency = 1,
		Parent = self.root
	})
	local v8 = touch and 8 or 12
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(ropeX, 0),
		Size = UDim2.new(0, v8, 1, 0),
		BackgroundColor3 = color9,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = v7
	}, { Create("UIStroke", { Color = color2, Thickness = 2 }) })

	if PixelUi.sprite("tower_rope") ~= nil then
		parent.BackgroundTransparency = 1
		local uiStroke = parent:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke:Destroy()
		end

		local v9 = v8 * 1.6
		local total = 0

		while total < height do
			local create = Create("ImageLabel", {
				Position = UDim2.fromOffset(0, total),
				Size = UDim2.fromOffset(v8, v9),
				BackgroundTransparency = 1,
				Parent = parent
			})

			PixelUi.art(create, "tower_rope", Enum.ScaleType.Stretch)
			total += v9
		end
	else
		local v9 = touch and 10 or 14

		for i = 0, height, v9 * 2 do
			Create("Frame", {
				Position = UDim2.fromOffset(0, i),
				Size = UDim2.new(1, 0, 0, v9),
				BackgroundColor3 = color8,
				BorderSizePixel = 0,
				Parent = parent
			})
		end
	end

	local fill = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = color10,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = parent
	})

	local rows = {}

	for i = 1, visible do
		local centerY = height - (i - 0.5) * pitch
		local v9 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(ropeX, centerY),
			Size = UDim2.fromOffset(slot, slot),
			BackgroundColor3 = Color3.fromRGB(28, 32, 52),
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = v7
		})

		local stroke = Create("UIStroke", {
			Color = color11,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v9
		})

		Create("Frame", {
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = v9
		}, { Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Transparency = 0.8,
				Thickness = 1
			}) })
		local slotArt

		if PixelUi.sprite("tower_slot") then
			v9.BackgroundTransparency = 1
			stroke.Enabled = false

			Create("Frame", {
				Position = UDim2.fromScale(0.1, 0.1),
				Size = UDim2.fromScale(0.8, 0.8),
				BackgroundColor3 = Color3.fromRGB(22, 24, 52),
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = v9
			})

			slotArt = Create("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 5,
				Parent = v9
			})

			PixelUi.art(slotArt, "tower_slot", Enum.ScaleType.Stretch, 1)
		end

		local icon = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(slotArt and 0.72 or 0.8, slotArt and 0.72 or 0.8),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 4,
			Parent = v9
		})

		local label = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(slot, touch and 28 or 22),
			FontFace = font.display,
			Text = "",
			TextSize = touch and 26 or 20,
			Fit = touch and 18 or 10,
			TextColor3 = color3,
			Outline = 2,
			ZIndex = 6,
			Parent = v9
		})

		local v10 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(math.floor(slot * 0.42), (math.floor(slot * 0.42))),
			BackgroundColor3 = color10,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 7,
			Parent = v9
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIStroke", {
				Color = color2,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		})

		Kit.icon("check", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.75, 0.75),
			ZIndex = 8,
			Parent = v10
		})

		rows[i] = {
			root = v9,
			stroke = stroke,
			icon = icon,
			step = label,
			check = v10,
			scale = Create("UIScale", { Parent = v9 }),
			centerY = centerY,
			slotArt = slotArt
		}
	end

	local infoW = touch and 250 or 210
	local v9 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(infoW, touch and 76 or 74),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = v7
	})

	Create("Frame", {
		Position = UDim2.fromOffset(-10, -4),
		Size = UDim2.new(1, 16, 1, 8),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = v9
	}, { Create("UICorner", { CornerRadius = Style.radius.small }) })

	local label = Kit.label({
		Size = UDim2.new(1, 0, 0, touch and 32 or 28),
		FontFace = font.display,
		RichText = true,
		Text = "",
		TextSize = touch and 30 or 24,
		Fit = touch and 22 or 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = 2.5,
		ZIndex = 5,
		Parent = v9
	})
	local v10 = touch and 10 or 12
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, touch and 36 or 32),
		Size = UDim2.new(1, 0, 0, v10),
		BackgroundColor3 = Color3.fromRGB(20, 22, 36),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = v9
	}, {
		Create("UICorner", { CornerRadius = Style.radius.bar }),
		Create("UIStroke", { Color = color2, Thickness = 2 })
	})

	local barFill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = color4,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = parent2
	}, { Create("UICorner", { CornerRadius = Style.radius.bar }) })

	local label2 = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, (touch and 36 or 32) + v10 + 2),
		Size = UDim2.new(1, 0, 0, touch and 28 or 22),
		FontFace = font.display,
		RichText = true,
		Text = "",
		TextSize = touch and 26 or 20,
		Fit = touch and 20 or 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = 2,
		ZIndex = 5,
		Parent = v9
	})
	local v11 = touch and 34 or 46
	local v12 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(v11, v11),
		BackgroundColor3 = Color3.fromRGB(40, 46, 70),
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = v7
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", {
			Color = color8,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	local Players2 = game:GetService("Players")
	local v13

	if Players2.LocalPlayer then
		local Players3 = game:GetService("Players")
		v13 = Players3.LocalPlayer.UserId or 1
	else
		v13 = 1
	end

	Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = `rbxthumb://type=AvatarHeadShot&id={math.max(1, v13)}&w=60&h=60`,
		ZIndex = 10,
		Parent = v12
	}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

	self.ladder = {
		designH = designHeight,
		root = v7,
		rows = rows,
		fill = fill,
		marker = v12,
		info = v9,
		infoName = label,
		infoLeft = label2,
		barFill = barFill,
		height = height,
		pitch = pitch,
		slot = slot,
		total = total2,
		visible = visible,
		offset = 0,
		ropeX = ropeX,
		infoW = infoW
	}
end

function TowerHud:setLadder(ladderList)
	if typeof(ladderList) ~= "table" or #ladderList == 0 then
		return
	end

	if not self.ladder or self.ladder.total ~= #ladderList then
		self:buildLadder(#ladderList)
	end

	local ladder = self.ladder
	local ladderList2 = self.ladderList
	self.ladderList = ladderList
	local ladderNext = nil

	for k, ladder2 in ladderList do
		if ladder2.got ~= true then
			ladderNext = k
			break
		end
	end

	self.ladderNext = ladderNext

	local offset = not (ladder.visible < #ladderList) and 0
		or math.clamp((ladderNext or #ladderList) - 2, 0, #ladderList - ladder.visible)

	ladder.offset = offset

	for i = 1, ladder.visible do
		local v4 = offset + i
		local ladder2 = ladderList[v4]
		local row = ladder.rows[i]
		row.step.Text = tostring(ladder2.step)
		rewardArt(row.icon, ladder2)
		local got = ladder2.got == true

		if got and ladderList2 and ladderList2[v4] and ladderList2[v4].got ~= true then
			row.scale.Scale = 1.35
			Kit.tween(row.scale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		end

		row.check.Visible = got and row.slotArt == nil

		if row.slotArt then
			PixelUi.art(row.slotArt, "tower_slot", Enum.ScaleType.Stretch, v4 == ladderNext and 2 or got and 3 or 1)
		end

		row.icon.ImageTransparency = got and 0 or 0.45
		local root = row.root
		local backgroundColor

		if got then
			backgroundColor = Color3.fromRGB(110, 80, 30)
		else
			backgroundColor = Color3.fromRGB(28, 32, 52)
		end

		root.BackgroundColor3 = backgroundColor
		local stroke = row.stroke
		local color12 = if got then color10 else color11
		stroke.Color = color12
		local step = row.step
		local textColor

		if got then
			textColor = color10
		else
			textColor = Color3.fromRGB(200, 206, 222)
		end

		step.TextColor3 = textColor

		if v4 ~= ladderNext then
			continue
		end

		row.icon.ImageTransparency = 0
		row.stroke.Color = Color3.new(1, 1, 1)
		row.step.TextColor3 = color3
	end

	self.nextGift.Visible = false
	self:placeLadderMarker()
	self:refreshNextInfo()
end

function TowerHud:ladderRow(p: number)
	local ladder = self.ladder
	local v4 = p - ladder.offset

	if v4 < 1 or ladder.visible < v4 then
		return nil
	end

	return ladder.rows[v4]
end

function TowerHud:refreshNextInfo()
	local ladder = self.ladder
	local ladderList = self.ladderList

	if not (ladder and ladderList) then
		return
	end

	local ladderNext = self.ladderNext
	local v4 = ladderNext and ladderList[ladderNext]
	local v5 = ladder.ropeX - ladder.slot / 2 - 14

	if v4 then
		local v6 = self:ladderRow(ladderNext) or ladder.rows[1]

		v6 = self.touch and ladder.rows[ladder.visible] or v6
		ladder.info.Position = UDim2.fromOffset(v5, v6.centerY)
		ladder.infoName.Text = v4.text or v4.name or `Step {v4.step}`
		local v7 = not (ladderNext > 1) and 0 or ladderList[ladderNext - 1].step
		local step = self.step or 0
		local v8 = math.clamp((step - v7) / math.max(1, v4.step - v7), 0, 1)
		ladder.barFill.Size = UDim2.fromScale(v8, 1)
		local v9 = math.max(0, v4.step - step)
		ladder.infoLeft.Text = not (v9 > 0) and "Grab it!" or `{v9} <font color="#C8D2F0">to go</font>`
	else
		local row = ladder.rows[ladder.visible]
		ladder.info.Position = UDim2.fromOffset(v5, row.centerY)
		ladder.infoName.Text = "<font color=\"#FFE15A\">ALL GIFTS!</font>"
		ladder.infoLeft.Text = "Keep climbing!"
		ladder.barFill.Size = UDim2.fromScale(1, 1)
	end
end
TowerHud.refreshNextChip = TowerHud.refreshNextInfo

function TowerHud:placeLadderMarker()
	local ladder = self.ladder
	local ladderList = self.ladderList

	if not (ladder and ladderList) then
		return
	end

	local function centerOf(p: number) -- 5 equivalent calls inferred from this helper
		local v4 = p - ladder.offset

		if v4 < 1 then
			return ladder.height
		end

		if ladder.visible < v4 then
			return 0
		end

		return ladder.rows[v4].centerY
	end

	local step = self.step or 0
	local v4

	if step <= ladderList[1].step then
		v4 = ladder.height + (centerOf(1) - ladder.height) * math.clamp(step / math.max(1, ladderList[1].step), 0, 1) -- inferred equivalent call
	else
		v4 = centerOf(#ladderList) -- inferred equivalent call

		for i = 1, #ladderList - 1 do
			local step2 = ladderList[i].step
			local step3 = ladderList[i + 1].step

			if step <= step3 then
				v4 = centerOf(i) + (centerOf(i + 1) - centerOf(i)) * ((step - step2) / math.max(1, step3 - step2)) -- inferred equivalent call
				break
			end
		end
	end

	local v5 = math.clamp(v4, 0, (math.max(0, ladder.height)))
	ladder.marker.Position = UDim2.fromOffset(ladder.ropeX + ladder.slot / 2 + 4, v5)
	ladder.fill.Size = UDim2.fromScale(1, (math.clamp((ladder.height - v5) / math.max(1, ladder.height), 0, 1)))
end

function TowerHud.setNextGift(p, p2: number?, p3: string?)
	if not p2 then
		p.nextGift.Visible = false
		return
	end

	local nextGift = p.nextGift
	local text

	if p3 and p3 ~= "" then
		text = `<font color="#FF5A5A">NEXT GIFT</font>  {p2}  ·  {p3}`
	else
		text = `<font color="#FF5A5A">NEXT GIFT</font>  {p2}`
	end

	nextGift.Text = text

	p.nextGift.Visible = p.ladder == nil
end

function TowerHud:setRunStart(runStart: number?)
	self.runStart = runStart
end

function TowerHud:showBanner(title: string, value: string?, icon: string?, color12: Color3?)
	table.insert(self.bannerQueue, {
		title = title,
		sub = value or "",
		icon = icon,
		color = color12 or color3
	})

	if not (self.banner.Visible or self.giftView.root.Visible) then
		self:nextBanner()
	end
end

function TowerHud:nextBanner()
	local v4 = table.remove(self.bannerQueue, 1)

	if not v4 then
		self.banner.Visible = false
		return
	end

	local touch = self.touch
	local v5 = v4.icon and (touch and 96 or 84) or 0
	self.bannerIcon.Visible = v4.icon ~= nil

	if v4.icon then
		Kit.setIcon(self.bannerIcon, v4.icon)
	end

	self.bannerIcon.Size = UDim2.fromOffset(v5, v5)
	local v6 = not v4.icon and 0 or v5 + 4
	self.bannerTitle.Position = UDim2.fromOffset(0, v6)
	self.bannerSub.Position = UDim2.fromOffset(0, v6 + self.bannerTitle.Size.Y.Offset + 2)
	self.bannerTitle.Text = v4.title
	self.bannerTitle.TextColor3 = v4.color
	self.bannerSub.Text = v4.sub
	self.bannerSub.Visible = v4.sub ~= ""

	self.banner.Position = UDim2.fromScale(0.5, v4.icon and 0.72 or 0.76)
	self.banner.Visible = true
	self.bannerUntil = self.time + 2.2
	self.bannerScale.Scale = 0.6
	Kit.tween(self.bannerScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

function TowerHud:nextGiftCard()
	local v4 = table.remove(self.giftQueue, 1)
	local giftView = self.giftView

	if not v4 then
		giftView.root.Visible = false
		return
	end

	giftView.title.Text = v4.title
	giftView.name.Text = v4.name

	if v4.ladder and v4.ladder.kind == "tokens" or v4.icon == HolidayDeco.TOKEN_ICON then
		Kit.setIcon(giftView.icon, not Kit.hasIcon(HolidayDeco.TOKEN_ICON) and "star" or HolidayDeco.TOKEN_ICON)
		local icon = giftView.icon
		local imageColor

		if Kit.hasIcon(HolidayDeco.TOKEN_ICON) then
			imageColor = Color3.new(1, 1, 1)
		else
			imageColor = HolidayDeco.TOKEN_COLOR
		end

		icon.ImageColor3 = imageColor

		giftView.icon.ResampleMode = Enum.ResamplerMode.Pixelated
	elseif v4.ladder then
		rewardArt(giftView.icon, v4.ladder)
	else
		giftView.icon.ResampleMode = Enum.ResamplerMode.Default

		if v4.icon and Kit.hasIcon(v4.icon) then
			Kit.setIcon(giftView.icon, v4.icon)
		else
			Kit.setIcon(giftView.icon, "crate")
		end

		giftView.icon.ImageColor3 = Color3.new(1, 1, 1)
	end

	giftView.root.Visible = true
	giftView.untilAt = self.time + 1.6
	giftView.scale.Scale = 0.5
	Kit.tween(giftView.scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	pop(giftView.icon, 1.25)
end

function TowerHud:gift(p: number, name: string, icon: string?, flag: boolean?)
	Sounds.play("RewardPop")
	local ladder = nil

	for _, v4 in self.ladderList or {} do
		if v4.step == p then
			ladder = v4
			break
		end
	end

	table.insert(self.giftQueue, {
		title = not flag and "GIFT!" or `{p} STEPS!`,
		name = name,
		icon = icon,
		ladder = ladder
	})

	if self.banner.Visible then
		self.banner.Visible = false
	end

	if not self.giftView.root.Visible then
		self:nextGiftCard()
	end

	if flag then
		self:showBanner("The Aurora Sky never ends.", "Keep climbing!", nil, Color3.fromRGB(150, 255, 220))
	end
end

function TowerHud:checkpointFor(p: number, p2: number)
	local v4 = nil

	for _, v5 in self.options.checkpoints or {} do
		if typeof(v5) == "number" and v5 <= p2 and (v4 == nil or v4 < v5) then
			v4 = v5
		end
	end

	return if v4 and p < v4 then v4 else nil
end

function TowerHud:setCheckpoint(checkpointStep: number?)
	if checkpointStep == self.checkpointStep then
		return
	end

	self.checkpointStep = checkpointStep

	if checkpointStep then
		local checkpointButton = self.checkpointButton or self:buildCheckpoint()
		checkpointButton.button.setText(`Go to {checkpointStep}`)

		if not checkpointButton.root.Visible then
			checkpointButton.root.Visible = true
			checkpointButton.scale.Scale = 0.6
			TweenService:Create(checkpointButton.scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), {
				Scale = 1
			}):Play()
		end
	elseif self.checkpointButton then
		self.checkpointButton.root.Visible = false
	end
end

function TowerHud:barHolder()
	if self.barFrame then
		return self.barFrame
	end

	local v4 = Create("ScreenGui", {
		Name = "TowerCheckpointBar",
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 15,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	local v5 = Create("Frame", {
		Name = "Row",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Parent = v4
	})

	local create = Create("UIScale", { Parent = v5 })

	local uiScale = self.root:FindFirstChildOfClass("UIScale")
	local function layout()
		local topbarInset = GuiService.TopbarInset
		local v6 = not (topbarInset.Height > 0) and 44 or topbarInset.Height
		local v7 = math.clamp(v6 - 10, 28, 36)
		local scale = not (uiScale and uiScale.Scale > 0) and 1 or uiScale.Scale
		create.Scale = scale

		v5.Position = UDim2.fromOffset(4, math.max(topbarInset.Max.Y, v6) + 6 + v7 / 2)
		v5.Size = UDim2.fromOffset(math.floor(v7 * 6 / scale), (math.floor(v7 / scale)))
	end
	layout()
	self.barWatch = GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(layout)

	if uiScale then
		self.barScaleWatch = uiScale:GetPropertyChangedSignal("Scale"):Connect(layout)
	end

	self.barGui = v4
	self.barFrame = v5
	return v5
end

function TowerHud:buildCheckpoint()
	local touch = self.touch
	local v4

	if touch then
		v4 = self:barHolder()
	end

	local v5 = not v4 and 48 or v4.Size.Y.Offset
	local v6 = not v4 and 170 or math.floor(v5 * 3.3)
	local anchorPoint

	if v4 then
		anchorPoint = Vector2.new(0, 0.5)
	else
		anchorPoint = Vector2.new(0, 0)
	end

	local position

	if v4 then
		position = UDim2.fromScale(0, 0.5)
	else
		position = UDim2.fromOffset(16, 96)
	end

	local v7 = Create("Frame", {
		Name = "TowerCheckpoint",
		AnchorPoint = anchorPoint,
		Position = position,
		Size = UDim2.fromOffset(v6, v5),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
		Parent = v4 or self.root
	})

	local scale = Create("UIScale", { Parent = v7 })
	local button = Kit.button({
		Size = UDim2.fromScale(1, 1),
		Kind = "primary",
		Text = "Go to 100",
		TextSize = not v4 and 20 or math.floor(v5 * 0.48),
		ZIndex = 5,
		OnClick = function()
			if self.options.onCheckpoint and self.checkpointStep then
				Sounds.play("UIClick")
				self.options.onCheckpoint(self.checkpointStep)
			end
		end,
		Parent = v7
	})

	local v8 = not v4 and 20 or math.floor(v5 * 0.48)
	local parent = Create("Frame", {
		Size = UDim2.fromOffset(v8, v8),
		BackgroundTransparency = 1,
		LayoutOrder = 0,
		Parent = button.label.Parent
	})

	Kit.icon("play", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(v8, v8),
		Rotation = -90,
		ZIndex = 3,
		Parent = parent
	})

	Kit.keyBadge("C", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.fromOffset(not v4 and 24 or math.floor(v5 * 0.55), not v4 and 24 or math.floor(v5 * 0.55)),
		ZIndex = 8,
		Parent = v7
	}, Enum.KeyCode.ButtonY, touch)
	self.checkpointButton = { root = v7, scale = scale, button = button }
	return self.checkpointButton
end

function TowerHud:checkpointUnlocked(p: number)
	local checkpointNote = self.checkpointNote

	if not checkpointNote then
		local v4

		if self.touch then
			v4 = self:barHolder()
		end

		local v5 = not v4 and 36 or v4.Size.Y.Offset
		local label = Kit.label
		local anchorPoint

		if v4 then
			anchorPoint = Vector2.new(0, 0.5)
		else
			anchorPoint = Vector2.new(0, 0)
		end

		local position

		if v4 then
			position = UDim2.fromScale(0, 0.5)
		else
			position = UDim2.fromOffset(16, 96)
		end

		checkpointNote = label({
			Name = "CheckpointNote",
			AnchorPoint = anchorPoint,
			Position = position,
			Size = UDim2.fromOffset(not v4 and 320 or math.floor(v5 * 7), v5),
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = font.display,
			Text = "",
			TextSize = not v4 and 22 or math.floor(v5 * 0.55),
			Fit = v4 and 11 or 18,
			TextColor3 = color5,
			Outline = v4 and 2 or 3,
			ZIndex = 22,
			Parent = v4 or self.root
		})

		self.checkpointNote = checkpointNote
	end

	checkpointNote.Text = `Checkpoint unlocked: {p}`
	checkpointNote.Visible = true
	self.checkpointNoteUntil = self.time + 3
end

function TowerHud:welcomeBack(p: number)
	self:showBanner("Welcome back!", `You're on step {p}.`, nil, Color3.fromRGB(150, 220, 255))
end

function TowerHud:confirmLeave()
	if self.confirm then
		return
	end

	local touch = self.touch
	local v4 = Create("TextButton", {
		Name = "LeaveConfirm",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 50,
		Parent = self.root
	})

	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(touch and 640 or 560, touch and 300 or 260),
		ZIndex = 51,
		Parent = v4
	})

	local create = Create("UIScale", { Parent = panel })
	Kit.label({
		Position = UDim2.fromOffset(24, 18),
		Size = UDim2.new(1, -48, 0, touch and 48 or 40),
		FontFace = font.display,
		Text = "Leave the tower?",
		TextSize = touch and 42 or 34,
		Fit = 20,
		Outline = 2,
		ZIndex = 52,
		Parent = panel
	})

	Kit.label({
		Position = UDim2.fromOffset(24, touch and 76 or 64),
		Size = UDim2.new(1, -48, 0, touch and 100 or 84),
		FontFace = font.heavy,
		Text = "Your best and checkpoints stay.",
		TextSize = touch and 30 or 24,
		Fit = 18,
		TextWrapped = true,
		TextColor3 = color.textDim,
		ZIndex = 52,
		Parent = panel
	})

	local v5 = nil
	local function close() -- 1 equivalent call inferred from this helper
		self.confirm = nil

		if v5 then
			v5()
			v5 = nil
		end

		v4:Destroy()
	end

	local v6 = touch and 270 or 230
	local v7 = touch and 76 or 60
	local button = Kit.button({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0.5, -8, 1, -18),
		Size = UDim2.fromOffset(v6, v7),
		Kind = "primary",
		Text = "Stay",
		TextSize = touch and 32 or 26,
		ZIndex = 52,
		OnClick = close,
		Parent = panel
	})

	button.face.SelectionOrder = -1
	Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, 8, 1, -18),
		Size = UDim2.fromOffset(v6, v7),
		Kind = "danger",
		Text = "Leave",
		TextSize = touch and 32 or 26,
		ZIndex = 52,
		OnClick = function()
			close() -- inferred equivalent call

			if self.options.onLeave then
				self.options.onLeave()
			end
		end,
		Parent = panel
	})

	v4.Activated:Connect(close)

	v5 = Gamepad.register(panel, { priority = 20, back = close })
	Kit.popIn(create)
	self.confirm = v4
end

function TowerHud:setBoardPrompt(flag: boolean)
	if not self.boardPrompt then
		local touch = self.touch
		local v4 = touch and 72 or 52
		local v5 = Create("TextButton", {
			Name = "BoardPrompt",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, touch and -40 or -60),
			Size = UDim2.fromOffset(0, v4),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(16, 18, 40),
			BackgroundTransparency = 0.2,
			AutoButtonColor = false,
			Text = "",
			Visible = false,
			ZIndex = 20,
			Parent = self.root
		}, {
			Create("UIStroke", {
				Color = HolidayDeco.GOLD,
				Thickness = 2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 18) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})

		if not touch then
			Kit.keyBadge("E", {
				Size = UDim2.fromOffset(v4 - 14, v4 - 14),
				LayoutOrder = 1,
				ZIndex = 21,
				Parent = v5
			}, Enum.KeyCode.ButtonY)
		end

		Kit.icon("trophy", {
			Size = UDim2.fromOffset(v4 - 18, v4 - 18),
			LayoutOrder = 2,
			ZIndex = 21,
			Parent = v5
		})

		Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			Text = "View Top 100",
			TextSize = touch and 32 or 26,
			Outline = 2,
			LayoutOrder = 3,
			ZIndex = 21,
			Parent = v5
		})

		v5.Activated:Connect(function()
			if self.options.onBoard then
				Sounds.play("UIClick")
				self.options.onBoard()
			end
		end)
		self.boardPrompt = v5
	end

	self.boardPrompt.Visible = flag == true
end

function TowerHud.isConfirming(p): boolean
	return p.confirm ~= nil
end

function TowerHud:setEdgeWarnings(p)
	self.edgeViews = self.edgeViews or {}
	local v4 = typeof(p) ~= "table" and {} or p

	for k, v5 in v4 do
		local v6 = self.edgeViews[k]

		if not v6 then
			local v7 = Create("Frame", {
				Name = "EdgeWarning",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(52, 52),
				BackgroundColor3 = HolidayDeco.RED,
				BorderSizePixel = 0,
				ZIndex = 8,
				Parent = self.root
			}, {
				Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				Create("UIStroke", {
					Color = color2,
					Thickness = 3,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				})
			})

			Kit.label({
				Size = UDim2.fromScale(1, 1),
				FontFace = font.display,
				Text = "!",
				TextSize = 40,
				Outline = 2.5,
				ZIndex = 9,
				Parent = v7
			})

			local icon = Kit.icon("play", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(30, 30),
				ZIndex = 9,
				Parent = v7
			})

			icon.ImageColor3 = Color3.fromRGB(255, 90, 90)
			v6 = {
				root = v7,
				arrow = icon,
				scale = Create("UIScale", { Parent = v7 }),
				side = nil
			}
			self.edgeViews[k] = v6
		end

		local v7 = v5.side == "left"

		local designHeight = self:designHeight()
		local v8 = designHeight - (self.jumpButton and 262 or 70)
		local v9 = math.clamp((tonumber(v5.y) or 0.5) * designHeight, 150, (math.max(150, v8)))

		local v10 = not self.ladder and 52 or self.ladder.root.Size.X.Offset + (self.touch and 30 or 40) + 48

		v6.root.Position = UDim2.new(v7 and 0 or 1, v7 and 52 or -v10, 0, v9)

		if v6.side ~= v5.side then
			v6.side = v5.side
			v6.arrow.Position = UDim2.new(v7 and 0 or 1, v7 and -16 or 16, 0.5, 0)
			v6.arrow.Rotation = v7 and 180 or 0
		end

		v6.urgent = v5.urgent == true
		v6.root.Visible = true
	end

	for i = #v4 + 1, #self.edgeViews do
		self.edgeViews[i].root.Visible = false
	end
end

local v4 = {
	Color3.fromRGB(214, 40, 52),
	Color3.fromRGB(250, 246, 240),
	Color3.fromRGB(255, 214, 96),
	Color3.fromRGB(90, 210, 120),
	Color3.fromRGB(120, 190, 255)
}

local v5 = {
	top = {
		time = 3,
		size = { 64, 80 },
		confetti = { 70, 40, 16 },
		bursts = { 5, 3, 1 },
		sparks = 0
	},
	hundred = {
		time = 2.2,
		size = { 52, 64 },
		confetti = { 30, 18, 8 },
		bursts = { 0, 0, 0 },
		sparks = 0
	},
	endless = {
		time = 1.6,
		size = { 40, 50 },
		confetti = { 0, 0, 0 },
		bursts = { 0, 0, 0 },
		sparks = 10
	}
}

function TowerHud:designSize()
	local designHeight = self:designHeight()
	local absoluteSize = self.root.AbsoluteSize
	local v6

	if absoluteSize.Y > 0 then
		v6 = designHeight * absoluteSize.X / absoluteSize.Y
	else
		v6 = designHeight * 16 / 9
	end

	return v6, designHeight
end

function TowerHud:allGiftsBelow(p: number): boolean
	for _, v6 in self.ladderList or {} do
		if (v6.step or 0) < p and not v6.got then
			return false
		end
	end

	return true
end

function TowerHud:celebrate(p: number)
	local v6 = p == 400 and "top" or p < 400 and "hundred" or "endless"
	local v7 = v5[v6]
	self:endCheer()
	local designSize, v8 = self:designSize()
	local touch = self.touch
	local v9 = Create("Frame", {
		Name = "TowerCheer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 30,
		Parent = self.root
	})

	local v10 = v6 == "top" and 0.32 or 0.3
	local textSize = if touch then v7.size[2] else v7.size[1]
	local glow

	if v6 ~= "endless" then
		glow = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, v10),
			Size = UDim2.fromOffset(textSize * 12, textSize * 4),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageColor3 = Color3.fromRGB(255, 210, 110),
			ImageTransparency = 0.5,
			ZIndex = 30,
			Parent = v9
		})
	end

	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, v10),
		Size = UDim2.fromOffset(math.min(designSize - 80, 980), textSize * 2.3),
		BackgroundTransparency = 1,
		ZIndex = 32,
		Parent = v9
	})

	local create = Create("UIScale", { Scale = 0.4, Parent = parent })
	local v11 = nil
	local text

	if v6 == "top" then
		text = self:allGiftsBelow(400) and "All gifts collected!" or "You reached the top!"
	else
		text = v6 == "hundred" and "Keep climbing!" or v11
	end

	local label = Kit.label
	local v12 = {
		Size = UDim2.new(1, 0, 0, textSize * 1.2),
		FontFace = font.display,
		Text = v6 == "top" and "TOP OF THE TOWER!" or `STEP {p}!`,
		TextSize = textSize,
		Fit = math.floor(textSize * 0.5),
		TextColor3 = 0,
		Outline = 0,
		ZIndex = 33,
		Parent = 0
	}
	local textColor

	if v6 == "endless" then
		textColor = Color3.fromRGB(150, 255, 220)
	else
		textColor = color3
	end

	v12.TextColor3 = textColor
	v12.Outline = v6 == "endless" and 3 or 4

	v12.Parent = parent
	label(v12)

	if text then
		Kit.label({
			Position = UDim2.fromOffset(0, textSize * 1.2),
			Size = UDim2.new(1, 0, 0, textSize * 0.75),
			FontFace = font.heavy,
			Text = text,
			TextSize = math.floor(textSize * 0.5),
			Fit = 16,
			TextColor3 = Color3.new(1, 1, 1),
			Outline = 3,
			ZIndex = 33,
			Parent = parent
		})
	end

	Kit.tween(create, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)

	local particles = {}
	local function piece(p2: number, p3: number, vx: number, vy: number, p4: number, life: number, gravity: number, backgroundColor: Color3)
		local gui = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(p2, p3),
			Size = UDim2.fromOffset(p4, p4),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = 31,
			Parent = v9
		})

		table.insert(particles, {
			gui = gui,
			x = p2,
			y = p3,
			vx = vx,
			vy = vy,
			life = life,
			age = 0,
			gravity = gravity
		})
	end

	local v13 = touch and 10 or 8
	local v14 = v8 * v10

	for i = 1, LowEnd.pick(v7.confetti[1], v7.confetti[2], v7.confetti[3]) do
		piece(
			math.random() * designSize,
			-20 - math.random() * v8 * 0.3,
			(math.random() - 0.5) * 120,
			80 + math.random() * 160,
			v13,
			v7.time + 0.6,
			60,
			v4[i % #v4 + 1]
		)
	end

	for i = 1, LowEnd.pick(v7.bursts[1], v7.bursts[2], v7.bursts[3]) do
		local v15 = designSize * (0.15 + 0.7 * math.random())
		local v16 = v8 * (0.12 + 0.3 * math.random())
		local backgroundColor = v4[i % #v4 + 1]
		local v17 = LowEnd.pick(16, 12, 8)
		task.delay((i - 1) * 0.35, function()
			if self.cheer == nil or self.cheer.layer ~= v9 then
				return
			end

			Sounds.play("ResultFirework")

			for j = 1, v17 do
				local v18 = j / v17 * 3.141592653589793 * 2
				local v19 = 220 + math.random() * 80
				piece(v15, v16, math.cos(v18) * v19, math.sin(v18) * v19, v13 - 2, 0.9, 140, backgroundColor)
			end
		end)
	end

	for i = 1, v7.sparks do
		local v15 = i / v7.sparks * 3.141592653589793 * 2
		piece(
			designSize / 2 + math.cos(v15) * textSize * 2,
			v14 + math.sin(v15) * textSize * 0.6,
			math.cos(v15) * 90,
			math.sin(v15) * 60,
			v13 - 2,
			0.8,
			0,
			Color3.fromRGB(150, 255, 220)
		)
	end

	self.cheer = {
		layer = v9,
		particles = particles,
		glow = glow,
		age = 0,
		time = v7.time
	}

	if v6 == "top" then
		Music.sting("VictorySting")
		Sounds.play("WaveClear")
	else
		Sounds.play("ComboTier", nil, v6 == "endless" and 1.2 or 1)
	end

	if self.options.onCheer then
		self.options.onCheer(p, v6)
	end
end

function TowerHud:endCheer()
	if self.cheer then
		self.cheer.layer:Destroy()
		self.cheer = nil
	end
end

function TowerHud:updateCheer(p: number)
	local cheer = self.cheer
	cheer.age += p

	if cheer.age >= cheer.time then
		self:endCheer()
		return
	end

	local v6 = math.clamp((cheer.time - cheer.age) / 0.4, 0, 1)

	if cheer.glow then
		cheer.glow.ImageTransparency = 1 - (math.sin(cheer.age * 6) * 0.15 + 0.35) * v6
	end

	for i = #cheer.particles, 1, -1 do
		local particle = cheer.particles[i]
		particle.age += p

		if particle.age >= particle.life then
			particle.gui:Destroy()
			table.remove(cheer.particles, i)
		else
			particle.vy += particle.gravity * p
			particle.x += particle.vx * p
			particle.y += particle.vy * p
			particle.gui.Position = UDim2.fromOffset(math.round(particle.x), (math.round(particle.y)))
			particle.gui.BackgroundTransparency = 1 - math.min(
				v6,
				(math.clamp((particle.life - particle.age) / 0.3, 0, 1))
			)
		end
	end

	for _, label in not (v6 < 1) and {} or cheer.layer:GetDescendants() do
		if not label:IsA("TextLabel") then
			continue
		end

		label.TextTransparency = 1 - v6
		local uiStroke = label:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Transparency = 1 - v6
		end
	end
end

function TowerHud:update(p: number)
	self.time += p

	if self.moveHint and (self.time >= self.moveHintUntil or self.step > 0) then
		self:hideMoveHint()
	end

	if self.cheer then
		self:updateCheer(p)
	end

	for _, v6 in self.edgeViews or {} do
		if not v6.root.Visible then
			continue
		end

		local v7 = v6.urgent and 14 or 6
		v6.scale.Scale = (math.sin(self.time * v7) * 0.5 + 0.5) * 0.12 + 1
	end

	if self.checkpointNoteUntil and self.time >= self.checkpointNoteUntil then
		self.checkpointNoteUntil = nil
		self.checkpointNote.Visible = false
	end

	if self.bestFlashUntil and self.time >= self.bestFlashUntil then
		self.bestFlashUntil = nil
		self.bestLabel.TextColor3 = color3
	end

	if self.ladder and self.ladderNext then
		local ladderRow = self:ladderRow(self.ladderNext)
		local v6 = math.sin(self.time * 5) * 0.5 + 0.5

		if ladderRow then
			ladderRow.stroke.Transparency = v6 * 0.5
			ladderRow.scale.Scale = v6 * 0.06 + 1
		end
	end

	if self.banner.Visible and self.time >= self.bannerUntil and not self.giftView.root.Visible then
		self:nextBanner()
	end

	if self.giftView.root.Visible and self.time >= self.giftView.untilAt then
		self:nextGiftCard()

		if not (self.giftView.root.Visible or self.banner.Visible) then
			self:nextBanner()
		end
	end
end

function TowerHud:destroy()
	self:hideMoveHint()
	self:endCheer()

	if self.restoreTopBar then
		self.restoreTopBar()
		self.restoreTopBar = nil
	end

	if self.confirm then
		self.confirm:Destroy()
		self.confirm = nil
	end

	if self.barWatch then
		self.barWatch:Disconnect()
		self.barWatch = nil
	end

	if self.barScaleWatch then
		self.barScaleWatch:Disconnect()
		self.barScaleWatch = nil
	end

	if self.barGui then
		self.barGui:Destroy()
		self.barGui = nil
		self.barFrame = nil
	end
end

function TowerHud.headTag(parent, value: number?)
	local textSize = value or 16
	local v6 = Create("Frame", {
		Name = "TowerStep",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromOffset(160, textSize + 4),
		BackgroundTransparency = 1,
		Parent = parent
	})

	local label = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "",
		TextSize = textSize,
		TextColor3 = Color3.fromRGB(200, 225, 255),
		Outline = 2,
		Parent = v6
	})

	local label2 = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -textSize * 3),
		Size = UDim2.fromOffset(260, textSize + 10),
		FontFace = font.display,
		Text = "",
		TextSize = textSize + 6,
		TextColor3 = color4,
		Outline = 2.5,
		Visible = false,
		Parent = v6
	})

	local v7 = { root = v6 }
	local v8 = nil
	function v7.setStep(p: number)
		if p ~= v8 then
			v8 = p
			label.Text = `{p}`
		end
	end
	function v7.newBest(p: number)
		label2.Text = `NEW BEST {p}!`
		label2.Visible = true
		label2.TextTransparency = 0
		label2.Position = UDim2.new(0.5, 0, 0, -textSize * 3)
		local tween = TweenService:Create(label2, TweenInfo.new(2.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, 0, 0, -textSize * 5),
			TextTransparency = 1
		})

		tween.Completed:Connect(function()
			label2.Visible = false
		end)
		tween:Play()
	end
	return v7
end

return TowerHud