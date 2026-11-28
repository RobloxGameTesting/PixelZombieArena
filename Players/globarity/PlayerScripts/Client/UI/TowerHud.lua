local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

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

local TowerHud = {}
TowerHud.__index = TowerHud
local v = false

local v2 = { costume = "wardrobe", egg = "starterPack", tokens = "gingerbread", crate = "crate" }
local function ladderIcon(p, data)
	if data.kind == "tokens" then
		HolidayDeco.tokenIcon(p)
		return
	end

	local v3 = v2[data.kind] or "crate"

	if data.kind == "crate" and typeof(data.item) == "string" then
		local v4 = Crates.series[data.item]

		if v4 and v4.icon and Kit.hasIcon(v4.icon) then
			v3 = v4.icon
		end
	end

	Kit.setIcon(p, not Kit.hasIcon(v3) and "crate" or v3)
	p.ImageColor3 = Color3.new(1, 1, 1)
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
	local v3 = touch and 62 or 64
	local v4 = Create("TextButton", {
		Name = "LeaveTower",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0.5, touch and -142 or -170, 0, 10),
		Size = UDim2.fromOffset(v3, v3),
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
		Size = UDim2.fromOffset(math.floor(v3 * 0.5), (math.floor(v3 * 0.5))),
		Parent = v4
	})

	Kit.label({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 2),
		Size = UDim2.fromOffset(v3 + 30, 22),
		FontFace = font.heavy,
		Text = "Leave",
		TextSize = touch and 22 or 18,
		Outline = 2,
		Parent = v4
	})

	Kit.keyBadge(nil, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(touch and 34 or 30, touch and 34 or 30),
		ZIndex = 3,
		Parent = v4
	}, Enum.KeyCode.ButtonB, true)
	v4.MouseEnter:Connect(function()
		v4.BackgroundColor3 = HolidayDeco.RED:Lerp(Color3.new(1, 1, 1), 0.2)
	end)
	v4.MouseLeave:Connect(function()
		v4.BackgroundColor3 = HolidayDeco.RED
	end)
	v4.Activated:Connect(function()
		Sounds.play("UIClick")
		object:confirmLeave()
	end)
	object.leaveButton = v4
	local textSize = touch and 62 or 66
	local textSize2 = touch and 28 or 26
	local v5 = Create("Frame", {
		Name = "TowerSteps",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.fromOffset(460, textSize + textSize2 + 18),
		BackgroundTransparency = 1,
		Parent = root
	})

	object.card = v5
	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 2),
		Size = UDim2.new(0, touch and 250 or 300, 1, -2),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.68,
		BorderSizePixel = 0,
		Parent = v5
	}, { Create("UICorner", { CornerRadius = UDim.new(0, 14) }) })

	object.stepSmall = math.floor(textSize * 0.5)
	object.stepLabel = Kit.label({
		Size = UDim2.new(1, 0, 0, textSize + 4),
		FontFace = font.display,
		RichText = true,
		Text = "",
		TextSize = textSize,
		Fit = 30,
		Outline = 3.5,
		Parent = v5
	})

	Create("UIScale", { Parent = object.stepLabel })
	local parent = Create("Frame", {
		Position = UDim2.fromOffset(0, textSize + 6),
		Size = UDim2.new(1, 0, 0, textSize2 + 8),
		BackgroundTransparency = 1,
		Parent = v5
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
		Parent = parent
	})

	Create("UIScale", { Parent = object.bestLabel })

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
		Parent = v5
	})

	object:writeStep(0)

	local v6 = Create("Frame", {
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
		Parent = v6
	})
	local v7 = touch and 150 or 136
	local label = Kit.label({
		Position = UDim2.fromOffset(v7, 16),
		Size = UDim2.new(1, -(v7 + 16), 0, touch and 44 or 40),
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = font.display,
		Text = "GIFT!",
		TextSize = touch and 40 or 36,
		Fit = 20,
		TextColor3 = color3,
		Outline = 3,
		ZIndex = 22,
		Parent = v6
	})

	local v8 = v7 - 28
	object.giftView = {
		root = v6,
		title = label,
		icon = Kit.icon("crate", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 16, 0.5, 4),
			Size = UDim2.fromOffset(v8, v8),
			ZIndex = 22,
			Parent = v6
		}),
		name = Kit.label({
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, v7, 1, -14),
			Size = UDim2.new(1, -(v7 + 16), 0, touch and 54 or 48),
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = font.display,
			Text = "",
			TextSize = touch and 36 or 32,
			Fit = 18,
			Outline = 2.5,
			ZIndex = 22,
			Parent = v6
		}),
		scale = Create("UIScale", { Parent = v6 }),
		untilAt = 0
	}

	object.giftQueue = {}

	local v9 = Create("Frame", {
		Name = "TowerBanner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.76),
		Size = UDim2.fromOffset(touch and 760 or 700, touch and 150 or 130),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = root
	})

	object.bannerScale = Create("UIScale", { Parent = v9 })
	object.bannerIcon = Kit.icon("crate", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(0, 0),
		Visible = false,
		Parent = v9
	})

	object.bannerTitle = Kit.label({
		Size = UDim2.new(1, 0, 0, touch and 74 or 64),
		FontFace = font.display,
		Text = "",
		TextSize = touch and 66 or 58,
		Fit = 28,
		TextColor3 = color3,
		Outline = 4,
		Parent = v9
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
		Parent = v9
	})

	object.banner = v9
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
	local v3 = Create("Frame", {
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
			Parent = v3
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

	self.moveHint = v3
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

function TowerHud:setSteps(step: number, p: number)
	if self.peak == nil then
		self.peak = p
	elseif self.peak < step then
		local v3 = step // 100 * 100

		if self.peak < v3 and v3 >= 100 then
			self:celebrate(v3)
		end
	end

	self.peak = math.max(self.peak, p, step)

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
		local v3 = self.best > 0
		self.bestLabel.Text = `BEST {p}`

		if v3 and self.best < p then
			pop(self.bestLabel, 1.3)
			self.bestLabel.TextColor3 = color4
			self.bestFlashUntil = self.time + 0.8
		end

		self.best = p
	end
end

local color5 = Color3.fromRGB(214, 40, 52)
local color6 = Color3.fromRGB(250, 246, 240)
local color7 = Color3.fromRGB(255, 200, 70)
local color8 = Color3.fromRGB(70, 76, 96)

local function rewardArt(icon, ladder)
	local v3 = {}

	if ladder.kind == "costume" and typeof(ladder.item) == "string" then
		table.insert(v3, "icon_item_" .. ladder.item)
	elseif ladder.kind == "egg" and typeof(ladder.item) == "string" then
		table.insert(v3, "icon_egg_" .. string.gsub(ladder.item, ":", ""))
	end

	if typeof(ladder.icon) == "string" then
		table.insert(v3, ladder.icon)
	end

	for _, v4 in v3 do
		if PixelUi.sprite(v4) and PixelUi.art(icon, v4) then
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

function TowerHud:fitCenterCards()
	if not self.touch then
		return
	end

	local uiScale = self.root:FindFirstChildOfClass("UIScale")
	local x = self.root.AbsoluteSize.X

	if not uiScale or uiScale.Scale <= 0 or x <= 0 then
		return
	end

	local v3 = x / uiScale.Scale - 460
	self.banner.Size = UDim2.fromOffset(math.clamp(v3, 420, 760), self.banner.Size.Y.Offset)
	self.giftView.root.Size = UDim2.fromOffset(math.clamp(v3, 420, 540), self.giftView.root.Size.Y.Offset)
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
	local v3 = touch and 74 or 84
	local v4 = self.jumpButton and 270 or 40
	local designHeight = self:designHeight()
	local height = designHeight - v3 - v4
	local visible

	if touch then
		visible = math.min(5, total2)
	else
		visible = total2
	end

	local pitch = height / visible
	local slot = math.floor((math.min(pitch - 16, touch and 80 or 78)))
	local ropeX = slot / 2 + 6
	local v5 = slot + 12
	local v6 = Create("Frame", {
		Name = "TowerLadder",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -(touch and 30 or 40), 0, v3),
		Size = UDim2.fromOffset(v5, height),
		BackgroundTransparency = 1,
		Parent = self.root
	})
	local v7 = touch and 8 or 12
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromOffset(ropeX, 0),
		Size = UDim2.new(0, v7, 1, 0),
		BackgroundColor3 = color6,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = v6
	}, { Create("UIStroke", { Color = color2, Thickness = 2 }) })

	if PixelUi.sprite("tower_rope") ~= nil then
		parent.BackgroundTransparency = 1
		local uiStroke = parent:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke:Destroy()
		end

		local v8 = v7 * 1.6
		local total = 0

		while total < height do
			local create = Create("ImageLabel", {
				Position = UDim2.fromOffset(0, total),
				Size = UDim2.fromOffset(v7, v8),
				BackgroundTransparency = 1,
				Parent = parent
			})

			PixelUi.art(create, "tower_rope", Enum.ScaleType.Stretch)
			total += v8
		end
	else
		local v8 = touch and 10 or 14

		for i = 0, height, v8 * 2 do
			Create("Frame", {
				Position = UDim2.fromOffset(0, i),
				Size = UDim2.new(1, 0, 0, v8),
				BackgroundColor3 = color5,
				BorderSizePixel = 0,
				Parent = parent
			})
		end
	end

	local fill = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = color7,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = parent
	})

	local rows = {}

	for i = 1, visible do
		local centerY = height - (i - 0.5) * pitch
		local v8 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(ropeX, centerY),
			Size = UDim2.fromOffset(slot, slot),
			BackgroundColor3 = Color3.fromRGB(28, 32, 52),
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = v6
		})

		local stroke = Create("UIStroke", {
			Color = color8,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = v8
		})

		Create("Frame", {
			Position = UDim2.fromOffset(2, 2),
			Size = UDim2.new(1, -4, 1, -4),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = v8
		}, { Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Transparency = 0.8,
				Thickness = 1
			}) })
		local slotArt

		if PixelUi.sprite("tower_slot") then
			v8.BackgroundTransparency = 1
			stroke.Enabled = false

			Create("Frame", {
				Position = UDim2.fromScale(0.1, 0.1),
				Size = UDim2.fromScale(0.8, 0.8),
				BackgroundColor3 = Color3.fromRGB(22, 24, 52),
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = v8
			})

			slotArt = Create("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 5,
				Parent = v8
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
			Parent = v8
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
			Parent = v8
		})

		local v9 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(math.floor(slot * 0.42), (math.floor(slot * 0.42))),
			BackgroundColor3 = color7,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 7,
			Parent = v8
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
			Parent = v9
		})

		rows[i] = {
			root = v8,
			stroke = stroke,
			icon = icon,
			step = label,
			check = v9,
			scale = Create("UIScale", { Parent = v8 }),
			centerY = centerY,
			slotArt = slotArt
		}
	end

	local infoW = touch and 250 or 210
	local v8 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(infoW, touch and 76 or 74),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = v6
	})

	Create("Frame", {
		Position = UDim2.fromOffset(-10, -4),
		Size = UDim2.new(1, 16, 1, 8),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = v8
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
		Parent = v8
	})
	local v9 = touch and 10 or 12
	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, touch and 36 or 32),
		Size = UDim2.new(1, 0, 0, v9),
		BackgroundColor3 = Color3.fromRGB(20, 22, 36),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = v8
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
		Position = UDim2.new(1, 0, 0, (touch and 36 or 32) + v9 + 2),
		Size = UDim2.new(1, 0, 0, touch and 28 or 22),
		FontFace = font.display,
		RichText = true,
		Text = "",
		TextSize = touch and 26 or 20,
		Fit = touch and 20 or 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = 2,
		ZIndex = 5,
		Parent = v8
	})
	local v10 = touch and 34 or 46
	local v11 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(v10, v10),
		BackgroundColor3 = Color3.fromRGB(40, 46, 70),
		BorderSizePixel = 0,
		ZIndex = 9,
		Parent = v6
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", {
			Color = color5,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	local Players = game:GetService("Players")
	local v12

	if Players.LocalPlayer then
		local Players2 = game:GetService("Players")
		v12 = Players2.LocalPlayer.UserId or 1
	else
		v12 = 1
	end

	Create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = `rbxthumb://type=AvatarHeadShot&id={math.max(1, v12)}&w=60&h=60`,
		ZIndex = 10,
		Parent = v11
	}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

	self.ladder = {
		designH = designHeight,
		root = v6,
		rows = rows,
		fill = fill,
		marker = v11,
		info = v8,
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
		local v3 = offset + i
		local ladder2 = ladderList[v3]
		local row = ladder.rows[i]
		row.step.Text = tostring(ladder2.step)
		rewardArt(row.icon, ladder2)
		local got = ladder2.got == true

		if got and ladderList2 and ladderList2[v3] and ladderList2[v3].got ~= true then
			row.scale.Scale = 1.35
			Kit.tween(row.scale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		end

		row.check.Visible = got and row.slotArt == nil

		if row.slotArt then
			PixelUi.art(row.slotArt, "tower_slot", Enum.ScaleType.Stretch, v3 == ladderNext and 2 or got and 3 or 1)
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
		local color9 = if got then color7 else color8
		stroke.Color = color9
		local step = row.step
		local textColor

		if got then
			textColor = color7
		else
			textColor = Color3.fromRGB(200, 206, 222)
		end

		step.TextColor3 = textColor

		if v3 ~= ladderNext then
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
	local v3 = p - ladder.offset

	if v3 < 1 or ladder.visible < v3 then
		return nil
	end

	return ladder.rows[v3]
end

function TowerHud:refreshNextInfo()
	local ladder = self.ladder
	local ladderList = self.ladderList

	if not (ladder and ladderList) then
		return
	end

	local ladderNext = self.ladderNext
	local v3 = ladderNext and ladderList[ladderNext]
	local v4 = ladder.ropeX - ladder.slot / 2 - 14

	if v3 then
		local v5 = self:ladderRow(ladderNext) or ladder.rows[1]

		v5 = self.touch and ladder.rows[ladder.visible] or v5
		ladder.info.Position = UDim2.fromOffset(v4, v5.centerY)
		ladder.infoName.Text = v3.text or v3.name or `Step {v3.step}`
		local v6 = not (ladderNext > 1) and 0 or ladderList[ladderNext - 1].step
		local step = self.step or 0
		local v7 = math.clamp((step - v6) / math.max(1, v3.step - v6), 0, 1)
		ladder.barFill.Size = UDim2.fromScale(v7, 1)
		local v8 = math.max(0, v3.step - step)
		ladder.infoLeft.Text = not (v8 > 0) and "Grab it!" or `{v8} <font color="#C8D2F0">to go</font>`
	else
		local row = ladder.rows[ladder.visible]
		ladder.info.Position = UDim2.fromOffset(v4, row.centerY)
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
		local v3 = p - ladder.offset

		if v3 < 1 then
			return ladder.height
		end

		if ladder.visible < v3 then
			return 0
		end

		return ladder.rows[v3].centerY
	end

	local step = self.step or 0
	local v3

	if step <= ladderList[1].step then
		v3 = ladder.height + (centerOf(1) - ladder.height) * math.clamp(step / math.max(1, ladderList[1].step), 0, 1) -- inferred equivalent call
	else
		v3 = centerOf(#ladderList) -- inferred equivalent call

		for i = 1, #ladderList - 1 do
			local step2 = ladderList[i].step
			local step3 = ladderList[i + 1].step

			if step <= step3 then
				v3 = centerOf(i) + (centerOf(i + 1) - centerOf(i)) * ((step - step2) / math.max(1, step3 - step2)) -- inferred equivalent call
				break
			end
		end
	end

	local v4 = math.clamp(v3, 0, ladder.height)
	ladder.marker.Position = UDim2.fromOffset(ladder.ropeX + ladder.slot / 2 + 4, v4)
	ladder.fill.Size = UDim2.fromScale(1, (math.clamp((ladder.height - v4) / math.max(1, ladder.height), 0, 1)))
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

function TowerHud:showBanner(title: string, value: string?, icon: string?, color9: Color3?)
	table.insert(self.bannerQueue, {
		title = title,
		sub = value or "",
		icon = icon,
		color = color9 or color3
	})

	if not (self.banner.Visible or self.giftView.root.Visible) then
		self:nextBanner()
	end
end

function TowerHud:nextBanner()
	local v3 = table.remove(self.bannerQueue, 1)

	if not v3 then
		self.banner.Visible = false
		return
	end

	local touch = self.touch
	local v4 = v3.icon and (touch and 96 or 84) or 0
	self.bannerIcon.Visible = v3.icon ~= nil

	if v3.icon then
		Kit.setIcon(self.bannerIcon, v3.icon)
	end

	self.bannerIcon.Size = UDim2.fromOffset(v4, v4)
	local v5 = not v3.icon and 0 or v4 + 4
	self.bannerTitle.Position = UDim2.fromOffset(0, v5)
	self.bannerSub.Position = UDim2.fromOffset(0, v5 + self.bannerTitle.Size.Y.Offset + 2)
	self.bannerTitle.Text = v3.title
	self.bannerTitle.TextColor3 = v3.color
	self.bannerSub.Text = v3.sub
	self.bannerSub.Visible = v3.sub ~= ""

	self.banner.Position = UDim2.fromScale(0.5, v3.icon and 0.72 or 0.76)
	self.banner.Visible = true
	self.bannerUntil = self.time + 2.2
	self.bannerScale.Scale = 0.6
	Kit.tween(self.bannerScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

function TowerHud:nextGiftCard()
	local v3 = table.remove(self.giftQueue, 1)
	local giftView = self.giftView

	if not v3 then
		giftView.root.Visible = false
		return
	end

	giftView.title.Text = v3.title
	giftView.name.Text = v3.name

	if v3.ladder and v3.ladder.kind == "tokens" or v3.icon == HolidayDeco.TOKEN_ICON then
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
	elseif v3.ladder then
		rewardArt(giftView.icon, v3.ladder)
	else
		giftView.icon.ResampleMode = Enum.ResamplerMode.Default

		if v3.icon and Kit.hasIcon(v3.icon) then
			Kit.setIcon(giftView.icon, v3.icon)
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

	for _, v3 in self.ladderList or {} do
		if v3.step == p then
			ladder = v3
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

function TowerHud:welcomeBack(p: number)
	self:showBanner("Welcome back!", `You're on step {p}.`, nil, Color3.fromRGB(150, 220, 255))
end

function TowerHud:confirmLeave()
	if self.confirm then
		return
	end

	local touch = self.touch
	local v3 = Create("TextButton", {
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
		Parent = v3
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
		Text = "You'll start from the bottom next time. Your best stays.",
		TextSize = touch and 30 or 24,
		Fit = 18,
		TextWrapped = true,
		TextColor3 = color.textDim,
		ZIndex = 52,
		Parent = panel
	})

	local v4 = nil
	local function close() -- 1 equivalent call inferred from this helper
		self.confirm = nil

		if v4 then
			v4()
			v4 = nil
		end

		v3:Destroy()
	end

	local v5 = touch and 270 or 230
	local v6 = touch and 76 or 60
	local button = Kit.button({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0.5, -8, 1, -18),
		Size = UDim2.fromOffset(v5, v6),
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
		Size = UDim2.fromOffset(v5, v6),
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

	v3.Activated:Connect(close)

	v4 = Gamepad.register(panel, { priority = 20, back = close })
	Kit.popIn(create)
	self.confirm = v3
end

function TowerHud:setBoardPrompt(flag: boolean)
	if not self.boardPrompt then
		local touch = self.touch
		local v3 = touch and 72 or 52
		local v4 = Create("TextButton", {
			Name = "BoardPrompt",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, touch and -40 or -60),
			Size = UDim2.fromOffset(0, v3),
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
				Size = UDim2.fromOffset(v3 - 14, v3 - 14),
				LayoutOrder = 1,
				ZIndex = 21,
				Parent = v4
			}, Enum.KeyCode.ButtonY)
		end

		Kit.icon("trophy", {
			Size = UDim2.fromOffset(v3 - 18, v3 - 18),
			LayoutOrder = 2,
			ZIndex = 21,
			Parent = v4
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
			Parent = v4
		})

		v4.Activated:Connect(function()
			if self.options.onBoard then
				Sounds.play("UIClick")
				self.options.onBoard()
			end
		end)
		self.boardPrompt = v4
	end

	self.boardPrompt.Visible = flag == true
end

function TowerHud.isConfirming(p): boolean
	return p.confirm ~= nil
end

function TowerHud:setEdgeWarnings(p)
	self.edgeViews = self.edgeViews or {}
	local v3 = typeof(p) ~= "table" and {} or p

	for k, v4 in v3 do
		local v5 = self.edgeViews[k]

		if not v5 then
			local v6 = Create("Frame", {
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
				Parent = v6
			})

			local icon = Kit.icon("play", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(30, 30),
				ZIndex = 9,
				Parent = v6
			})

			icon.ImageColor3 = Color3.fromRGB(255, 90, 90)
			v5 = {
				root = v6,
				arrow = icon,
				scale = Create("UIScale", { Parent = v6 }),
				side = nil
			}
			self.edgeViews[k] = v5
		end

		local v6 = v4.side == "left"

		local designHeight = self:designHeight()
		local v7 = designHeight - (self.jumpButton and 262 or 70)
		local v8 = math.clamp((tonumber(v4.y) or 0.5) * designHeight, 150, (math.max(150, v7)))

		local v9 = not self.ladder and 52 or self.ladder.root.Size.X.Offset + (self.touch and 30 or 40) + 48

		v5.root.Position = UDim2.new(v6 and 0 or 1, v6 and 52 or -v9, 0, v8)

		if v5.side ~= v4.side then
			v5.side = v4.side
			v5.arrow.Position = UDim2.new(v6 and 0 or 1, v6 and -16 or 16, 0.5, 0)
			v5.arrow.Rotation = v6 and 180 or 0
		end

		v5.urgent = v4.urgent == true
		v5.root.Visible = true
	end

	for i = #v3 + 1, #self.edgeViews do
		self.edgeViews[i].root.Visible = false
	end
end

local v3 = {
	Color3.fromRGB(214, 40, 52),
	Color3.fromRGB(250, 246, 240),
	Color3.fromRGB(255, 214, 96),
	Color3.fromRGB(90, 210, 120),
	Color3.fromRGB(120, 190, 255)
}

local v4 = {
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
	local v5

	if absoluteSize.Y > 0 then
		v5 = designHeight * absoluteSize.X / absoluteSize.Y
	else
		v5 = designHeight * 16 / 9
	end

	return v5, designHeight
end

function TowerHud:allGiftsBelow(p: number): boolean
	for _, v5 in self.ladderList or {} do
		if (v5.step or 0) < p and not v5.got then
			return false
		end
	end

	return true
end

function TowerHud:celebrate(p: number)
	local v5 = p == 400 and "top" or p < 400 and "hundred" or "endless"
	local v6 = v4[v5]
	self:endCheer()
	local designSize, v7 = self:designSize()
	local touch = self.touch
	local v8 = Create("Frame", {
		Name = "TowerCheer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 30,
		Parent = self.root
	})

	local v9 = v5 == "top" and 0.32 or 0.3
	local textSize = if touch then v6.size[2] else v6.size[1]
	local glow

	if v5 ~= "endless" then
		glow = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, v9),
			Size = UDim2.fromOffset(textSize * 12, textSize * 4),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageColor3 = Color3.fromRGB(255, 210, 110),
			ImageTransparency = 0.5,
			ZIndex = 30,
			Parent = v8
		})
	end

	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, v9),
		Size = UDim2.fromOffset(math.min(designSize - 80, 980), textSize * 2.3),
		BackgroundTransparency = 1,
		ZIndex = 32,
		Parent = v8
	})

	local create = Create("UIScale", { Scale = 0.4, Parent = parent })
	local v10 = nil
	local text

	if v5 == "top" then
		text = self:allGiftsBelow(400) and "All gifts collected!" or "You reached the top!"
	else
		text = v5 == "hundred" and "Keep climbing!" or v10
	end

	local label = Kit.label
	local v11 = {
		Size = UDim2.new(1, 0, 0, textSize * 1.2),
		FontFace = font.display,
		Text = v5 == "top" and "TOP OF THE TOWER!" or `STEP {p}!`,
		TextSize = textSize,
		Fit = math.floor(textSize * 0.5),
		TextColor3 = 0,
		Outline = 0,
		ZIndex = 33,
		Parent = 0
	}
	local textColor

	if v5 == "endless" then
		textColor = Color3.fromRGB(150, 255, 220)
	else
		textColor = color3
	end

	v11.TextColor3 = textColor
	v11.Outline = v5 == "endless" and 3 or 4

	v11.Parent = parent
	label(v11)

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
			Parent = v8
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

	local v12 = touch and 10 or 8
	local v13 = v7 * v9

	for i = 1, LowEnd.pick(v6.confetti[1], v6.confetti[2], v6.confetti[3]) do
		piece(
			math.random() * designSize,
			-20 - math.random() * v7 * 0.3,
			(math.random() - 0.5) * 120,
			80 + math.random() * 160,
			v12,
			v6.time + 0.6,
			60,
			v3[i % #v3 + 1]
		)
	end

	for i = 1, LowEnd.pick(v6.bursts[1], v6.bursts[2], v6.bursts[3]) do
		local v14 = designSize * (0.15 + 0.7 * math.random())
		local v15 = v7 * (0.12 + 0.3 * math.random())
		local backgroundColor = v3[i % #v3 + 1]
		local v16 = LowEnd.pick(16, 12, 8)
		task.delay((i - 1) * 0.35, function()
			if self.cheer == nil or self.cheer.layer ~= v8 then
				return
			end

			Sounds.play("ResultFirework")

			for j = 1, v16 do
				local v17 = j / v16 * 3.141592653589793 * 2
				local v18 = 220 + math.random() * 80
				piece(v14, v15, math.cos(v17) * v18, math.sin(v17) * v18, v12 - 2, 0.9, 140, backgroundColor)
			end
		end)
	end

	for i = 1, v6.sparks do
		local v14 = i / v6.sparks * 3.141592653589793 * 2
		piece(
			designSize / 2 + math.cos(v14) * textSize * 2,
			v13 + math.sin(v14) * textSize * 0.6,
			math.cos(v14) * 90,
			math.sin(v14) * 60,
			v12 - 2,
			0.8,
			0,
			Color3.fromRGB(150, 255, 220)
		)
	end

	self.cheer = {
		layer = v8,
		particles = particles,
		glow = glow,
		age = 0,
		time = v6.time
	}

	if v5 == "top" then
		Music.sting("VictorySting")
		Sounds.play("WaveClear")
	else
		Sounds.play("ComboTier", nil, v5 == "endless" and 1.2 or 1)
	end

	if self.options.onCheer then
		self.options.onCheer(p, v5)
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

	local v5 = math.clamp((cheer.time - cheer.age) / 0.4, 0, 1)

	if cheer.glow then
		cheer.glow.ImageTransparency = 1 - (math.sin(cheer.age * 6) * 0.15 + 0.35) * v5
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
				v5,
				(math.clamp((particle.life - particle.age) / 0.3, 0, 1))
			)
		end
	end

	for _, label in not (v5 < 1) and {} or cheer.layer:GetDescendants() do
		if not label:IsA("TextLabel") then
			continue
		end

		label.TextTransparency = 1 - v5
		local uiStroke = label:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Transparency = 1 - v5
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

	for _, v5 in self.edgeViews or {} do
		if not v5.root.Visible then
			continue
		end

		local v6 = v5.urgent and 14 or 6
		v5.scale.Scale = (math.sin(self.time * v6) * 0.5 + 0.5) * 0.12 + 1
	end

	if self.bestFlashUntil and self.time >= self.bestFlashUntil then
		self.bestFlashUntil = nil
		self.bestLabel.TextColor3 = color3
	end

	if self.ladder and self.ladderNext then
		local ladderRow = self:ladderRow(self.ladderNext)
		local v5 = math.sin(self.time * 5) * 0.5 + 0.5

		if ladderRow then
			ladderRow.stroke.Transparency = v5 * 0.5
			ladderRow.scale.Scale = v5 * 0.06 + 1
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
end

function TowerHud.headTag(parent, value: number?)
	local textSize = value or 16
	local v5 = Create("Frame", {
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
		Parent = v5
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
		Parent = v5
	})

	local v6 = { root = v5 }
	local v7 = nil
	function v6.setStep(p: number)
		if p ~= v7 then
			v7 = p
			label.Text = `{p}`
		end
	end
	function v6.newBest(p: number)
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
	return v6
end

return TowerHud