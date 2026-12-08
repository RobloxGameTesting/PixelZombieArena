local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local InputMode = require(script.Parent.Parent.InputMode)
local PixelUi = require(script.Parent.PixelUi)
local Style = require(script.Parent.Style)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Sounds = require(script.Parent.Parent.Sounds)

local color = Color3.new(0, 0, 0)

local color2 = Color3.fromRGB(236, 236, 236)
local color3 = Color3.new(1, 1, 1)

local udim = UDim.new(1, 0)

local v = {
	profile = { text = "Profile", icon = "uiProfile" },
	quests = { text = "Quests", icon = "uiMissions" },
	news = { text = "News", icon = "uiNews" },
	players = { text = "Players", icon = "uiPlayers" },
	settings = { text = "Settings", icon = "uiSettings" },
	feedback = { text = "Feedback", icon = "uiFeedback" }
}

local TopBar = {}

local parent = nil
local parent2 = nil
local v2 = nil
local v3 = {}
local v4 = {}
local v5 = {}
local v6 = {}
local v7 = {}
local menu = nil
local parent3 = nil
local v8 = nil
local buttons = {}
local udims = {}
local v9 = false
local v10 = {}
local scale = 1
local v11 = 1
local v12 = 0
local v13 = false
local v14 = {}
local v15 = nil

local v16 = {}
local v17 = false
local v18 = false

local function paintCircle(p, flag: boolean)
	local v19 = v14[p]

	if not (v13 and v19) then
		p.BackgroundTransparency = flag and 0.15 or 0.3

		return
	end

	local imageColor = if flag then color3 else color2
	v19.ImageColor3 = imageColor
end

local function styleCircle(button)
	local v19 = v14[button]

	if v19 then
		v19.Visible = false
		button.BackgroundTransparency = 0.3
	end

	local v20 = v14[button]

	if v13 and v20 then
		v20.ImageColor3 = color2
	else
		button.BackgroundTransparency = 0.3
	end
end

local function padHint(parent4, settings)
	Kit.keyBadge(nil, {
		Name = "PadHint",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.1, 0.1),
		Size = UDim2.fromScale(0.42, 0.42),
		ZIndex = parent4.ZIndex + 3,
		Parent = parent4
	}, settings, true)
end

local function createButton(name: string, layoutOrder: number, p: string?)
	local button = Create("TextButton", {
		Name = name,
		LayoutOrder = layoutOrder,
		BackgroundColor3 = color,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = parent2
	}, { Create("UICorner", { CornerRadius = udim }) })

	if v13 then
		styleCircle(button)
	end

	local create = Create("UIScale", { Parent = button })

	if p then
		v6[name] = p
		v5[name] = Kit.icon(p, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Parent = button
		})
	end

	button.MouseEnter:Connect(function()
		local parent4 = button
		local v19 = v14[parent4]

		if v13 and v19 then
			v19.ImageColor3 = color3
		else
			parent4.BackgroundTransparency = 0.15
		end
	end)
	button.MouseLeave:Connect(function()
		local parent4 = button
		local v19 = v14[parent4]

		if v13 and v19 then
			v19.ImageColor3 = color2
		else
			parent4.BackgroundTransparency = 0.3
		end

		create.Scale = 1
	end)
	button.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			create.Scale = 0.9
		end
	end)
	button.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			task.delay(0.06, function()
				create.Scale = 1
			end)
		end
	end)
	button.Activated:Connect(function()
		local v19 = v3[name] or v4[name]

		if v19 then
			Sounds.play("UIClick")
			v19()
		end
	end)
	return button
end

local function contains(data, vector2: Vector2): boolean -- 2 equivalent calls inferred from this helper
	if not (data and data.Visible) then
		return false
	end

	local absolutePosition = data.AbsolutePosition
	local absoluteSize = data.AbsoluteSize
	return vector2.X >= absolutePosition.X
		and vector2.X <= absolutePosition.X + absoluteSize.X
		and vector2.Y >= absolutePosition.Y
		and vector2.Y <= absolutePosition.Y + absoluteSize.Y
end

local function refreshMenuDot()
	local v19 = false

	for _, v20 in menu or {} do
		v19 = v19 or v7[v20] == true
	end

	Kit.redDot(parent2.menu, v19 and not v9, 14)
end

local function fitMenu() -- 2 equivalent calls inferred from this helper
	local offset = parent3.Size.Y.Offset
	local v19 = parent.AbsoluteSize.Y - v12 - 8
	local v20

	if offset > 0 and v19 > 0 then
		v20 = math.min(v11, v19 / offset)
	else
		v20 = v11
	end

	scale = v20

	if not v9 then
		v8.Scale = scale
	end
end

local function arrangeMenu()
	local total = 8
	local v19 = true

	for _, v20 in buttons do
		v20.root.Visible = false
	end

	for _, v20 in menu or {} do
		local v21 = buttons[v20]

		if not v21 then
			continue
		end

		v21.root.Visible = true
		udims[v20] = UDim2.fromOffset(8, total)
		v21.root.Position = udims[v20]
		v21.face.SelectionOrder = v19 and -1 or 0

		total += 54
		v19 = false
	end

	parent3.Size = UDim2.fromOffset(210, total - 6 + 8)
	fitMenu() -- inferred equivalent call
end

local function layout()
	local success, result = pcall(function()
		return GuiService.TopbarInset
	end)

	if not success then
		result = Rect.new(0, 0, 0, 0)
	end

	local v19 = not (result.Height > 0) and 58 or result.Height
	local v20 = math.clamp(v19 - 14, 30, 44)
	local x

	if result.Max.X > 0 then
		x = result.Max.X
	else
		x = parent.AbsoluteSize.X
	end

	parent2.Position = UDim2.fromOffset(x - 12, result.Min.Y + v19 / 2)
	parent2.Size = UDim2.fromOffset(0, v20)

	for _, guiObject in parent2:GetChildren() do
		if guiObject:IsA("TextButton") then
			guiObject.Size = UDim2.fromOffset(v20, v20)
		elseif guiObject:IsA("Frame") and guiObject:GetAttribute("TopBarSlot") then
			guiObject.Size = UDim2.fromOffset(0, v20)
		end
	end

	for k, v21 in v5 do
		local v22 = math.floor(v20 * (k == "menu" and 0.5 or 0.58))
		local imageRectSize = v21.ImageRectSize

		if v13 and imageRectSize.Y > 0 then
			local v23 = math.max(1, (math.floor(v22 / math.max(math.abs(imageRectSize.X), imageRectSize.Y) + 0.5)))
			v21.Size = UDim2.fromOffset(math.abs(imageRectSize.X) * v23, imageRectSize.Y * v23)
		else
			v21.Size = UDim2.fromOffset(v22, v22)
		end
	end

	v11 = v13 and 1 or v20 / 44
	v12 = result.Min.Y + v19 + 6
	parent3.Position = UDim2.fromOffset(x - 12, v12)
	fitMenu() -- inferred equivalent call
end

local function setMenuOpen(flag: boolean) -- 6 equivalent calls inferred from this helper
	if v9 == flag or not parent3 then
		return
	end

	v9 = flag
	Kit.setIcon(v5.menu, flag and "uiClose" or "uiMenu")
	refreshMenuDot()

	for _, v19 in v10 do
		v19()
	end

	if not flag then
		parent3.Visible = false
		return
	end

	parent3.Visible = true
	v8.Scale = scale * 0.85
	Kit.tween(v8, 0.16, { Scale = scale }, Enum.EasingStyle.Back)
	local count = 0

	for _, v19 in menu or {} do
		local v20 = buttons[v19]
		local position = udims[v19]

		if not (v20 and position) then
			continue
		end

		v20.root.Position = position - UDim2.fromOffset(0, 14)
		task.delay(count * 0.035, function()
			if v9 then
				Kit.tween(v20.root, 0.14, { Position = position }, Enum.EasingStyle.Back)
			else
				v20.root.Position = position
			end
		end)
		count += 1
	end

	Sounds.play("UIOpen")
end

local function isCovering(instance) -- 1 equivalent call inferred from this helper
	if instance.Visible and instance:IsDescendantOf(game) then
		local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
		return screenGui == nil or screenGui.Enabled
	end

	return false
end

local function applyCover()
	v18 = false
	local flag = false

	for k in v16 do
		if isCovering(k) then -- inferred equivalent call
			flag = true
			break
		end
	end

	if flag == v17 or not parent2 then
		return
	end

	v17 = flag

	if flag then
		setMenuOpen(false) -- inferred equivalent call
	end

	parent2.Visible = not flag
end

local function queueCover() -- 2 equivalent calls inferred from this helper
	if not v18 then
		v18 = true
		task.defer(applyCover)
	end
end

local color4 = Color3.fromRGB(60, 200, 100)
local color5 = Color3.fromRGB(14, 12, 20)
local v19 = nil
local v20 = nil
local v21 = 0
local count = 0
local v22 = nil
local v23 = nil

local function headshot(p: number) -- 2 equivalent calls inferred from this helper
	return `rbxthumb://type=AvatarHeadShot&id={p}&w=48&h=48`
end

local function friendHead(p: number, layoutOrder: number, parent4)
	local parent5

	if v13 then
		parent5 = PixelUi.image("ui_inset", {
			Size = UDim2.fromOffset(p, p),
			LayoutOrder = layoutOrder,
			ZIndex = 22,
			Parent = parent4
		})
	else
		parent5 = Create("Frame", {
			Size = UDim2.fromOffset(p, p),
			BackgroundColor3 = Color3.fromRGB(30, 34, 52),
			BorderSizePixel = 0,
			LayoutOrder = layoutOrder,
			ZIndex = 22,
			Parent = parent4
		}, { Create("UIStroke", { Color = color5, Thickness = 2 }) })
	end

	local create = Create("ImageLabel", {
		Name = "Face",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ZIndex = 23,
		Parent = parent5
	})

	local v24 = math.max(6, ((math.floor)(p * 0.3)))
	Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.92, 0.92),
		Size = UDim2.fromOffset(v24, v24),
		BackgroundColor3 = color4,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = parent5
	}, { Create("UIStroke", { Color = color5, Thickness = 1.5 }) })

	return create
end

local function friendPill(name: string, p: number, p2: string, color6: Color3?, parent4)
	local parent5 = Create("TextButton", {
		Name = name,
		Size = UDim2.fromOffset(0, p),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color6 or Color3.fromRGB(22, 24, 38),
		BackgroundTransparency = v13 and 1 or 0,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 20,
		Parent = parent4
	})

	if v13 then
		PixelUi.image(p2, {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color6 or Color3.new(1, 1, 1),
			ZIndex = 21,
			Parent = parent5
		})
	else
		local color7

		if color6 then
			color7 = color5
		else
			color7 = Color3.fromRGB(170, 178, 200)
		end

		Create("UIStroke", {
			Color = color7,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent5
		})
	end

	return parent5, (Create("Frame", {
		Size = UDim2.fromOffset(0, p),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 22,
		Parent = parent5
	}, {
		Create("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 10) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}))
end

local function paintFriendRow() -- 2 equivalent calls inferred from this helper
	if not v20 then
		return
	end

	v20.root.Visible = count > 0

	if v23 then
		v20.head.Image = headshot(v23) -- inferred equivalent call
		v20.text.Text = `{count} online`
	end
end

local function openFriends()
	if v19 then
		v19.root.Visible = false

		if v19.tail then
			v19.tail.Visible = false
		end
	end

	setMenuOpen(false) -- inferred equivalent call
	TopBar.setDot("players", false)

	if v22 then
		v22("Online:Open")
	end

	local friends = v3.friends or v3.players

	if friends then
		friends()
	end
end

local function buildFriendViews()
	local players = buttons.players

	if v19 and v19.root.Parent == parent and (not players or v20 and v20.root.Parent == players.root) then
		return
	end

	if v19 then
		v19.root:Destroy()

		if v19.tail then
			v19.tail:Destroy()
		end
	end

	local root, parent4 = friendPill("FriendChip", 30, "ui_tooltip", nil, parent)
	root.AnchorPoint = Vector2.new(1, 0)
	local head = friendHead(22, 1, parent4)
	local label = Kit.label({
		AutoLocalize = false,
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.heavy,
		Text = "",
		TextSize = 15,
		TextColor3 = Color3.new(1, 1, 1),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Outline = 2,
		LayoutOrder = 2,
		ZIndex = 23,
		Parent = parent4
	})

	Create("UISizeConstraint", { MaxSize = Vector2.new(120, 30), Parent = label })
	local tail

	if v13 then
		tail = PixelUi.image("ui_bubble_tail", {
			AnchorPoint = Vector2.new(0.5, 1),
			Rotation = 180,
			ImageColor3 = Color3.fromRGB(170, 178, 200),
			Visible = false,
			ZIndex = 20,
			Parent = parent
		})
	end

	root.Activated:Connect(openFriends)
	v19 = { root = root, head = head, name = label, tail = tail }

	if players then
		local root2, parent5 = friendPill("FriendsOnline", 30, "ui_chip", Color3.fromRGB(40, 150, 80), players.root)
		root2.AnchorPoint = Vector2.new(1, 0.5)
		root2.Position = UDim2.new(0, -14, 0.5, 0)
		root2.ZIndex = 8
		v20 = {
			root = root2,
			head = friendHead(20, 1, parent5),
			text = Kit.label({
				Size = UDim2.fromOffset(0, 30),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = Style.font.heavy,
				Text = "",
				TextSize = 15,
				TextColor3 = Color3.new(1, 1, 1),
				Outline = 2,
				LayoutOrder = 2,
				ZIndex = 23,
				Parent = parent5
			})
		}

		root2.Activated:Connect(openFriends)
	end

	paintFriendRow() -- inferred equivalent call
end

local function placeFriendChip()
	local menu2 = parent2 and parent2:FindFirstChild("menu")

	if not (menu2 and v19) then
		return
	end

	local guiInset = GuiService:GetGuiInset()
	local v24 = menu2.AbsolutePosition.Y + menu2.AbsoluteSize.Y + guiInset.Y + 8
	v19.root.Position = UDim2.fromOffset(menu2.AbsolutePosition.X + menu2.AbsoluteSize.X, v24)

	if v19.tail then
		v19.tail.Position = UDim2.fromOffset(menu2.AbsolutePosition.X + menu2.AbsoluteSize.X / 2, v24 + 2)
	end
end

local function showFriendChip(visible: boolean) -- 4 equivalent calls inferred from this helper
	if not v19 then
		return
	end

	v19.root.Visible = visible

	if v19.tail then
		v19.tail.Visible = visible
	end
end

function TopBar.setFriendLog(callback)
	v22 = callback
end

function TopBar.setFriends(options)
	if not (parent and parent3) then
		return
	end

	local v24 = nil
	count = 0

	for _, v25 in options or {} do
		if not (typeof(v25) == "table" and typeof(v25.id) == "number") then
			continue
		end

		count += 1
		v24 = v24 or v25
	end

	local v25

	if v24 then
		v25 = v24.id
	end

	v23 = v25
	buildFriendViews()
	paintFriendRow() -- inferred equivalent call
end

function TopBar.friendJoined(data)
	if not parent or not parent3 or typeof(data) ~= "table" or typeof(data.id) ~= "number" then
		return
	end

	if not (menu and table.find(menu, "players")) then
		return
	end

	buildFriendViews()
	TopBar.setDot("players", true)

	if v9 or v17 then
		return
	end

	v19.head.Image = headshot(data.id) -- inferred equivalent call
	v19.name.Text = tostring(data.name or data.userName or "Friend")
	placeFriendChip()
	showFriendChip(true) -- inferred equivalent call
	local now = os.clock()
	v21 = now

	if v22 then
		v22("Online:Bubble")
	end

	task.delay(3, function()
		if v21 == now then
			showFriendChip(false) -- inferred equivalent call
		end
	end)
end

table.insert(v10, function()
	if v9 then
		showFriendChip(false) -- inferred equivalent call

		if parent3 and v19 then
			buildFriendViews()
		end

		if v7.players then
			TopBar.setDot("players", false)
		end
	end
end)

local function choose(k: string) -- 1 equivalent call inferred from this helper
	setMenuOpen(false) -- inferred equivalent call
	local v24 = v3[k]

	if v24 then
		v24()
	end
end

local function buildMenu()
	parent3 = Kit.panel({
		Name = "Menu",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(210, 48),
		Visible = false,
		Active = true,
		Parent = parent
	})

	v8 = Create("UIScale", { Parent = parent3 })

	for k, v24 in v do
		local button = Kit.button({
			Name = k,
			Size = UDim2.fromOffset(194, 48),
			Kind = "secondary",
			Icon = v24.icon,
			IconSize = 26,
			Text = v24.text,
			TextSize = 20,
			OnClick = function()
				choose(k) -- inferred equivalent call
			end,
			Parent = parent3
		})

		local frame = button.face:FindFirstChildOfClass("Frame")
		local uiListLayout = frame and frame:FindFirstChildOfClass("UIListLayout")

		if uiListLayout then
			uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			uiListLayout.Padding = UDim.new(0, 12)
			Create("UIPadding", { PaddingLeft = UDim.new(0, 14), Parent = frame })
		end

		local size, v25 = PixelUi.size(`icon_{v24.icon}`)

		if button.icon and size > 0 and v25 > 0 then
			local v26 = math.max(1, (math.round(26 / math.max(size, v25))))
			local icon = button.icon

			local parent4 = Create("Frame", {
				Name = "IconSlot",
				Size = UDim2.fromOffset(30, 30),
				BackgroundTransparency = 1,
				LayoutOrder = icon.LayoutOrder,
				Parent = icon.Parent
			})

			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
			icon.Size = UDim2.fromOffset(size * v26, v25 * v26)
			icon.Parent = parent4
			Kit.snapIcon(icon)
		end

		buttons[k] = button
	end

	v15 = Gamepad.register(parent3, {
		priority = 12,
		back = function()
			if v9 ~= false then
				if not parent3 then
					return
				end

				v9 = false
				Kit.setIcon(v5.menu, "uiMenu")
				refreshMenuDot()

				for _, v24 in v10 do
					v24()
				end

				parent3.Visible = false
			end
		end
	})
end

local function createMenu() -- 1 equivalent call inferred from this helper
	buildMenu()

	UserInputService.InputBegan:Connect(function(input)
		local userInputType = input.UserInputType

		if not v9 or userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
			return
		end

		local vector2 = Vector2.new(input.Position.X, input.Position.Y)

		if not contains(parent3, vector2) and not contains(parent2.menu, vector2) and v9 ~= false then -- inferred equivalent call
			if not parent3 then
				return
			end

			v9 = false
			Kit.setIcon(v5.menu, "uiMenu")
			refreshMenuDot()

			for _, v24 in v10 do
				v24()
			end

			parent3.Visible = false
		end
	end)
end

local function refreshInviteGlyph() -- 2 equivalent calls inferred from this helper
	local invite = v5.invite

	if not invite then
		return
	end

	local icon = Kit.hasIcon("uiInvite")
	v6.invite = icon and "uiInvite" or "uiPlayers"
	Kit.setIcon(invite, v6.invite)
	local plus = invite:FindFirstChild("Plus")

	if plus then
		plus.Visible = not icon
	end
end

local function refreshLeaveGlyph()
	local leave = parent2 and parent2:FindFirstChild("leave")

	if not leave then
		return
	end

	local icon = Kit.hasIcon("uiLeave")
	local leave2 = v5.leave

	if icon and not leave2 then
		v6.leave = "uiLeave"
		v5.leave = Kit.icon("uiLeave", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Parent = leave
		})
	elseif leave2 then
		Kit.setIcon(leave2, "uiLeave")
	end

	local doorFallback = leave:FindFirstChild("DoorFallback")

	if icon then
		if doorFallback then
			doorFallback:Destroy()
		end
	else
		if doorFallback then
			return
		end

		local parent4 = Create("Frame", {
			Name = "DoorFallback",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.62, 0.62),
			BackgroundTransparency = 1,
			Parent = leave
		})

		Create(
			"Frame",
			{
				Position = UDim2.fromScale(0.08, 0.04),
				Size = UDim2.fromScale(0.5, 0.92),
				BackgroundTransparency = 1,
				Parent = parent4
			},
			{ Create("UIStroke", {
					Color = Color3.new(1, 1, 1),
					Thickness = 2.5,
					LineJoinMode = Enum.LineJoinMode.Miter
				}) }
		)

		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.46, 0.55),
			Size = UDim2.fromScale(0.1, 0.1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = parent4
		})

		Create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1.08, 0.48),
			Size = UDim2.fromScale(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Style.font.heavy,
			Text = "›",
			TextScaled = true,
			TextColor3 = Color3.new(1, 1, 1),
			Parent = parent4
		})
	end
end

local pause2 = {
	"####...####",
	"####...####",
	"####...####",
	"####...####",
	"####...####",
	"####...####",
	"####...####",
	"####...####",
	"####...####",
	"####...####",
	"####...####"
}

local resume = {
	"##.......",
	"####.....",
	"######...",
	"########.",
	"#########",
	"#########",
	"#########",
	"########.",
	"######...",
	"####.....",
	"##......."
}

local v24 = false
local v25 = nil
local v26 = nil

local function pixelGlyph(pause, list)
	local parent4 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(#list[1] * 2, #list * 2),
		BackgroundTransparency = 1,
		Parent = pause
	})

	for k, item in list do
		local v27 = 1

		while v27 <= #item do
			if string.sub(item, v27, v27) == "#" then
				local v28 = v27

				while string.sub(item, v28 + 1, v28 + 1) == "#" do
					v28 += 1
				end

				Create("Frame", {
					Position = UDim2.fromOffset((v27 - 1) * 2, (k - 1) * 2),
					Size = UDim2.fromOffset((v28 - v27 + 1) * 2, 2),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					Parent = parent4
				})

				v27 = v28 + 1
			else
				v27 += 1
			end
		end
	end

	return parent4
end

local function refreshPauseGlyph()
	local pause = parent2 and parent2:FindFirstChild("pause")

	if not pause then
		return
	end

	if not v26 then
		v26 = {
			wait = Create("TextLabel", {
				Name = "Wait",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.9, 0.9),
				BackgroundTransparency = 1,
				FontFace = Style.font.heavy,
				Text = "",
				TextSize = 20,
				TextColor3 = Color3.new(1, 1, 1),
				Visible = false,
				ZIndex = 3,
				Parent = pause
			}, { Create("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2 }) })
		}
	end

	for k, v27 in { pause = pause2, resume = resume } do
		local v28 = k == "pause" and "uiPause" or "uiResume"
		local icon = Kit.hasIcon(v28)
		local v29 = v26[k]

		if v29 and v29.art ~= icon then
			v29.view:Destroy()
			v5[v28] = nil
			v29 = nil
		end

		if not v29 then
			local view

			if icon then
				view = Kit.icon(v28, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Parent = pause
				})

				v5[v28] = view
				v6[v28] = v28
			else
				view = pixelGlyph(pause, v27)
			end

			v29 = { view = view, art = icon }
			v26[k] = v29
		end

		v29.view.Visible = (k == "resume") == v24
	end

	local visible

	if v25 == nil then
		visible = false
	else
		visible = not v24
	end

	v26.wait.Visible = visible
	v26.wait.Text = not visible and "" or tostring(v25)
	local v27 = visible and 0.65 or 0
	local view = v26.pause.view

	if v26.pause.art then
		view.ImageTransparency = v27
		return
	end

	for _, frame in view:GetChildren() do
		if frame:IsA("Frame") then
			frame.BackgroundTransparency = v27
		end
	end
end

local function syncTheme()
	local v27 = PixelUi.on()

	if v27 == v13 then
		return
	end

	v13 = v27

	for _, button in parent2:GetChildren() do
		if not button:IsA("TextButton") then
			continue
		end

		styleCircle(button)
		local redDot = button:FindFirstChild("RedDot")

		if redDot then
			redDot:Destroy()
		end
	end

	for k, v28 in v5 do
		Kit.setIcon(v28, v6[k])
	end

	refreshInviteGlyph() -- inferred equivalent call
	refreshLeaveGlyph()
	refreshPauseGlyph()
	setMenuOpen(false) -- inferred equivalent call

	if v15 then
		v15()
	end

	parent3:Destroy()
	table.clear(buttons)
	table.clear(udims)
	buildMenu()
	layout()
end

function TopBar.start()
	if parent then
		return
	end

	v13 = PixelUi.on()
	parent = Create("ScreenGui", {
		Name = "TopBar",
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 15,
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	parent2 = Create("Frame", {
		Name = "Right",
		AnchorPoint = Vector2.new(1, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local button_2 = createButton("invite", 1, "uiPlayers")
	button_2.Visible = false
	Kit.icon("fxPlus", {
		Name = "Plus",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.95, 0.85),
		Size = UDim2.fromScale(0.55, 0.55),
		ImageColor3 = Color3.fromRGB(110, 235, 110),
		Parent = v5.invite
	})
	refreshInviteGlyph() -- inferred equivalent call
	local button_3 = createButton("quests", 2, "uiMissions")
	button_3.Visible = false
	createButton("players", 3, "uiPlayers")
	padHint(createButton("settings", 4, "uiSettings"), InputMode.PAD.settings)

	local button_4 = createButton("leave", 2.5, nil)
	button_4.Visible = false
	refreshLeaveGlyph()

	local button_5 = createButton("pause", 3.5, nil)
	button_5.Visible = false
	refreshPauseGlyph()
	local button = createButton("menu", 5, "uiMenu")
	button.Visible = false
	padHint(button, InputMode.PAD.settings)
	function v4.menu()
		setMenuOpen(not v9)
	end

	createMenu() -- inferred equivalent call
	layout()
	pcall(function()
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(layout)
	end)
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
end

function TopBar.addDevButton(dev)
	if not parent2 or parent2:FindFirstChild("dev") then
		return
	end

	local button = createButton("dev", -1, nil)
	button.BackgroundColor3 = Color3.fromRGB(200, 52, 46)
	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = Style.font.heavy,
		Text = "DEV",
		TextScaled = true,
		Parent = button
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0.16, 0),
		PaddingRight = UDim.new(0.16, 0),
		PaddingTop = UDim.new(0.3, 0),
		PaddingBottom = UDim.new(0.3, 0),
		Parent = button
	})

	v4.dev = dev
	layout()
end

function TopBar.addGiftButton(gifts)
	if not parent2 then
		return nil
	end

	local gifts2 = parent2:FindFirstChild("gifts") or createButton("gifts", 0, "uiPlayGift")
	v4.gifts = gifts
	layout()
	return gifts2
end

function TopBar.addSlot(childName: string, layoutOrder: number)
	if not parent2 then
		return nil
	end

	local frame = parent2:FindFirstChild(childName)

	if frame and frame:IsA("Frame") then
		return frame
	end

	local create = Create("Frame", {
		Name = childName,
		LayoutOrder = layoutOrder,
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = parent2
	})

	create:SetAttribute("TopBarSlot", true)
	layout()
	return create
end

function TopBar.rowLeft()
	if parent2 and parent and parent.Enabled and parent2.Parent then
		return parent2.AbsolutePosition.X
	end

	return nil
end

function TopBar.onRowMoved(callback)
	if parent2 and parent then
		return {
			parent2:GetPropertyChangedSignal("AbsolutePosition"):Connect(callback),
			parent:GetPropertyChangedSignal("Enabled"):Connect(callback)
		}
	end

	return {}
end

function TopBar.glyph(p: string)
	return v5[p]
end

function TopBar.bind(p, data, p2)
	v2 = p
	v3 = data
	menu = p2 and p2.menu or nil
	table.clear(v7)
	showFriendChip(false) -- inferred equivalent call

	if parent then
		syncTheme()
		setMenuOpen(false) -- inferred equivalent call
		parent.Enabled = true
		local visible = menu ~= nil
		parent2.menu.Visible = visible

		parent2.quests.Visible = data.quests ~= nil
		parent2.players.Visible = not visible and data.players ~= nil
		parent2.settings.Visible = not visible and data.settings ~= nil
		parent2.leave.Visible = false
		parent2.pause.Visible = false
		v24 = false
		v25 = nil
		refreshPauseGlyph()
		parent2.invite.Visible = false

		for childName, v27 in buttons do
			Kit.redDot(v27.root, false, 14)
			local child = parent2:FindFirstChild(childName)

			if child then
				Kit.redDot(child, false, 14)
			end
		end

		if visible then
			arrangeMenu()
		end

		refreshMenuDot()
	end
end

function TopBar.setButtonVisible(p, childName: string, visible: boolean)
	if not parent2 or v2 ~= p then
		return
	end

	local child = parent2:FindFirstChild(childName)

	if child and child.Visible ~= visible then
		child.Visible = visible
		layout()
	end
end

function TopBar.setPaused(p, flag: boolean)
	if not parent2 or v2 ~= p or v24 == flag then
		return
	end

	v24 = flag
	refreshPauseGlyph()
	layout()
end

function TopBar.setPauseWait(p, p2: number?)
	local v27

	if p2 and p2 > 0 then
		v27 = math.ceil(p2)
	end

	if not parent2 or v2 ~= p or v25 == v27 then
		return
	end

	v25 = v27
	refreshPauseGlyph()
end

function TopBar.hideExcept(p, list)
	local v27 = p or v2

	if not parent2 or v2 ~= v27 then
		return function() end
	end

	local buttons2 = {}

	for _, button in parent2:GetChildren() do
		if not button:IsA("GuiButton") or not button.Visible or table.find(list, button.Name) then
			continue
		end

		button.Visible = false
		table.insert(buttons2, button)
	end

	layout()
	return function()
		if v2 ~= v27 then
			return
		end

		for _, v28 in buttons2 do
			v28.Visible = true
		end

		layout()
	end
end

function TopBar.setDot(childName: string, flag: boolean)
	v7[childName] = flag
	local child = parent2 and parent2:FindFirstChild(childName)

	if child then
		Kit.redDot(child, flag, 14)
	end

	local v27 = buttons[childName]

	if v27 then
		Kit.redDot(v27.root, flag, 14)
	end

	if parent2 then
		refreshMenuDot()
	end
end

function TopBar.toggleMenu()
	if menu and parent and parent.Enabled and not v17 then
		setMenuOpen(not v9)
	end
end

function TopBar.cover(instance)
	v16[instance] = true
	local connections = {
		instance:GetPropertyChangedSignal("Visible"):Connect(queueCover),
		instance.AncestryChanged:Connect(queueCover)
	}

	local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")

	if screenGui then
		table.insert(connections, screenGui:GetPropertyChangedSignal("Enabled"):Connect(queueCover))
	end

	instance.Destroying:Once(function()
		v16[instance] = nil

		for _, connection in connections do
			connection:Disconnect()
		end

		queueCover() -- inferred equivalent call
	end)
	queueCover() -- inferred equivalent call
end

function TopBar.closeMenu()
	if v9 ~= false then
		if not parent3 then
			return
		end

		v9 = false
		Kit.setIcon(v5.menu, "uiMenu")
		refreshMenuDot()

		for _, v27 in v10 do
			v27()
		end

		parent3.Visible = false
	end
end

function TopBar.isMenuOpen()
	return v9
end

function TopBar.onMenuChanged(callback)
	table.insert(v10, callback)
end

function TopBar.unbind(p)
	if v2 ~= p then
		return
	end

	v2 = nil
	v3 = {}
	menu = nil
	setMenuOpen(false) -- inferred equivalent call

	if parent then
		parent.Enabled = false
	end
end

return TopBar