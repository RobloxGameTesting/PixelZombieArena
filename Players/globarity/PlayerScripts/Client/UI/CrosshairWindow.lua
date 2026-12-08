local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local Create = require(script.Parent.Create)
local Crosshair = require(script.Parent.Parent.Match.Crosshair)
local Kit = require(script.Parent.Kit)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)
local PixelUi = require(script.Parent.PixelUi)
local Settings = require(script.Parent.Parent.Settings)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Color3.fromRGB(20, 16, 28)
local color2 = Color3.new(1, 1, 1)
local color3 = Color3.fromRGB(255, 80, 70)

local v = {
	[0] = "XS",
	[1] = "S",
	[2] = "M",
	[3] = "L",
	[4] = "XL"
}
local v2 = { [0] = "Normal", [1] = "Big", [2] = "Huge" }
local v3 = { "crossStyle", "crossColor", "crossSize", "crossThick", "crossGap", "crossOutline" }
local v4 = { "markColor", "markSize" }

local v5 = {
	desktop = {
		window = Vector2.new(1040, 640),
		text = 20,
		label = 120,
		row = 46,
		tab = 44,
		tabW = 190,
		preview = 420,
		tile = 62,
		tileGap = 10,
		chip = 44,
		chipGap = 6,
		arrow = 40,
		pip = 20,
		pipGap = 5,
		switchW = 72,
		switchH = 34,
		buttonH = 50
	},
	compact = {
		window = Vector2.new(1040, 520),
		text = 28,
		label = 150,
		row = 60,
		tab = 52,
		tabW = 260,
		preview = 400,
		tile = 76,
		tileGap = 12,
		chip = 52,
		chipGap = 8,
		arrow = 52,
		pip = 26,
		pipGap = 6,
		switchW = 92,
		switchH = 44,
		buttonH = 64
	}
}

local v6 = { Enemies = 24, Players = 40 }

local v7 = { Effects = true, Projectiles = true, Text = true }

local function lightClone(world, vector2: Vector2, vector2_2: Vector2)
	local instances = {}
	local function hide(instance) -- 3 equivalent calls inferred from this helper
		if instance.Archivable then
			instance.Archivable = false
			table.insert(instances, instance)
		end
	end
	local function inside(guiObject): boolean -- 1 equivalent call inferred from this helper
		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize = guiObject.AbsoluteSize
		return absolutePosition.X + absoluteSize.X >= vector2.X
			and absolutePosition.X <= vector2_2.X
			and absolutePosition.Y + absoluteSize.Y >= vector2.Y
			and absolutePosition.Y <= vector2_2.Y
	end

	local midpoint = (vector2 + vector2_2) / 2

	local function isGroup(guiObject): boolean
		local children = guiObject:GetChildren()

		if #children <= 8 then
			return false
		end

		local count = 0

		for _, guiObject2 in children do
			if not (guiObject2:IsA("GuiObject") and guiObject2.AbsoluteSize.X <= 1 and guiObject2.AbsoluteSize.Y <= 1) then
				continue
			end

			count += 1
		end

		return count * 2 > #children
	end

	local function visit(guiObject, list, p: number, flag: boolean)
		for _, guiObject2 in guiObject:GetChildren() do
			if not guiObject2:IsA("GuiObject") then
				continue
			end

			local absoluteSize = guiObject2.AbsoluteSize
			local v8

			if absoluteSize.X <= 1 then
				v8 = absoluteSize.Y <= 1
			else
				v8 = false
			end

			if v8 and p < 4 then
				local v9

				if flag then
					v9 = isGroup(guiObject2)
				else
					v9 = #guiObject2:GetChildren() > 0
				end

				if v9 then
					visit(guiObject2, list, p + 1, flag)
					continue
				end
			end

			if inside(guiObject2) then -- inferred equivalent call
				table.insert(list, {
					object = guiObject2,
					distance = (guiObject2.AbsolutePosition + absoluteSize / 2 - midpoint).Magnitude
				})
			else
				hide(guiObject2) -- inferred equivalent call
			end
		end
	end

	for _, guiObject in world:GetChildren() do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		if v7[guiObject.Name] then
			for _, child in guiObject:GetChildren() do
				hide(child) -- inferred equivalent call
			end
		else
			local v8 = {}
			local v9 = v6[guiObject.Name] or 1e999
			visit(guiObject, v8, 0, v6[guiObject.Name] ~= nil)

			if v9 < #v8 then
				table.sort(v8, function(a, b): boolean
					return a.distance < b.distance
				end)

				for i = v9 + 1, #v8 do
					hide(v8[i].object) -- inferred equivalent call
				end
			end
		end
	end

	local success, result = pcall(function()
		return world:Clone()
	end)

	for _, v8 in instances do
		v8.Archivable = true
	end

	return if success then result else nil
end

local CrosshairWindow = {}
CrosshairWindow.__index = CrosshairWindow

function CrosshairWindow.new(parent, view)
	local object = setmetatable({}, CrosshairWindow)
	object.parent = parent
	object.view = view
	object.phone = Kit.isTouch()
	local v8 = if object.phone then v5.compact else v5.desktop
	object.L = v8
	object.tab = object.phone and "mark" or "cross"
	object.request = Net.get("Request")
	object.root = Kit.overlay({
		Name = "CrosshairWindow",
		Visible = false,
		ZIndex = 60,
		Parent = parent
	})
	local window = object.L.window
	object.window = Kit.window({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = window,
		Title = object.phone and "Target Marker" or "Crosshair",
		Icon = "target",
		OnClose = function()
			object:close()
		end,
		Parent = object.root
	})

	Kit.fit(object.window.scale, parent, window, object.phone and 8 or 24, 1.2, view.connections)
	object.body = object.window.body
	table.insert(view.connections, Settings.changed:Connect(function()
		if object.root.Visible then
			object:refresh()
		end
	end))

	return object
end

function CrosshairWindow.isOpen(p)
	return p.root.Visible
end

local function snapshot(items)
	local v8 = {}

	for _, item in items do
		table.insert(v8, (tostring(Settings.get(item))))
	end

	return table.concat(v8, ":")
end

function CrosshairWindow:open()
	self.startCross = snapshot(v3)
	self.startMark = snapshot(v4)
	self.root.Visible = true
	self:buildPreview()
	self:refresh()
	self.window.open()
end

function CrosshairWindow:close()
	if not self.root.Visible then
		return
	end

	self.root.Visible = false

	if self.previewFrame then
		self.previewFrame:Destroy()
		self.previewFrame = nil
	end

	local v8 = snapshot(v3)
	local v9 = snapshot(v4)

	local v10 = {}

	if v8 ~= self.startCross then
		v10.style = Settings.get("crossStyle")
		v10.cross = Settings.get("crossColor")
	end

	if v9 ~= self.startMark then
		v10.mark = Settings.get("markColor")
	end

	if next(v10) then
		self.request:FireServer("CrosshairLog", v10)
	end

	if self.onClosed then
		self.onClosed()
	end
end

function CrosshairWindow:buildPreview()
	if self.previewFrame then
		self.previewFrame:Destroy()
	end

	local l = self.L
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local topY = self:topY()
	local v8 = l.window.Y - 56
	local inset = Kit.inset({
		Position = UDim2.fromOffset(20, topY),
		Size = UDim2.fromOffset(l.preview, v8 - topY - 20),
		ClipsDescendants = true,
		Parent = self.body
	})

	self.previewFrame = inset
	local parent = Create("Frame", {
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundColor3 = Color3.fromRGB(30, 30, 36),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = inset
	})

	local currentCamera = workspace.CurrentCamera
	local v9

	if currentCamera then
		v9 = currentCamera.ViewportSize
	else
		v9 = Vector2.new(1280, 720)
	end

	local view = self.view and self.view.view

	if view and view.getScreenSize then
		v9 = view:getScreenSize()
	end

	local v10 = v9 / 2
	local v11 = false
	local enemies = self.view and self.view.enemies

	if enemies and enemies.views and view and view.worldToScreen then
		local worldToScreens = {}

		for _, view2 in enemies.views do
			if not (typeof(view2) == "table" and typeof(view2.x) == "number" and typeof(view2.y) == "number") then
				continue
			end

			local worldToScreen = view:worldToScreen(view2.x, view2.y - 14)

			if not (worldToScreen.X > 40 and worldToScreen.Y > 40 and worldToScreen.X < v9.X - 40 and worldToScreen.Y < v9.Y - 40) then
				continue
			end

			table.insert(worldToScreens, worldToScreen)
		end

		local v12 = -1

		for _, v13 in worldToScreens do
			local count = 0

			for _, v14 in worldToScreens do
				if (v13 - v14).Magnitude < 160 then
					count += 1
				end
			end

			if not (v12 < count) then
				continue
			end

			v10 = v13
			v12 = count
			v11 = true
		end
	end

	if not v11 then
		v10 += Vector2.new(110, 20)
	end

	local parent2 = Create("Frame", {
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = parent
	})

	Create("UIScale", {
		Scale = 1 / math.max(0.05, self.window.scale.Scale),
		Parent = parent2
	})
	local parent3 = Create("Frame", {
		Position = UDim2.fromOffset(-v10.X, -v10.Y),
		Size = UDim2.fromOffset(v9.X, v9.Y),
		BackgroundTransparency = 1,
		Parent = parent2
	})

	local v12 = Vector2.new(l.preview - 8, v8 - topY - 28) * self.window.scale.Scale / 2 + Vector2.new(80, 80)

	for _, childName in { "GameUnder", "GameGround", "GameView" } do
		local screenGui = playerGui:FindFirstChild(childName)
		local world = screenGui and screenGui:FindFirstChild("World")

		if not (world and screenGui:IsA("ScreenGui")) then
			continue
		end

		local v13

		if screenGui.IgnoreGuiInset then
			v13 = Vector2.zero
		else
			v13 = GuiService:GetGuiInset()
		end

		local v14 = lightClone(world, v10 - v13 - v12, v10 - v13 + v12)

		if v14 then
			v14.Parent = parent3
		end
	end

	local cell = self:cell()

	if not v11 then
		local image = PixelUi.image("zombie_Walker", {
			AnchorPoint = Vector2.new(0.5, 0.75),
			ZIndex = 5,
			Parent = parent2
		})
		local size, v13 = PixelUi.size("zombie_Walker")

		if size > 0 then
			image.Size = UDim2.fromOffset(size * cell, v13 * cell)
		end
	end

	self.previewAt = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = parent2
	})

	Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -8),
		Size = UDim2.fromOffset(200, 24),
		Text = "Preview",
		FontFace = Style.font.heavy,
		TextSize = self.phone and 22 or 18,
		TextColor3 = Style.color.textDim,
		Outline = 2,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
		Parent = parent
	})
end

function CrosshairWindow:topY()
	if self.phone then
		return 18
	end

	return 14 + self.L.tab + 18
end

function CrosshairWindow:cell()
	local view = self.view
	return (math.max(1, (math.round(view and view.view and view.view.pixelStep or 3))))
end

function CrosshairWindow:refreshPreview()
	local previewAt = self.previewAt

	if not previewAt then
		return
	end

	previewAt:ClearAllChildren()

	if self.tab ~= "mark" then
		Crosshair.draw(previewAt, Settings.cross(), Crosshair.CELL, 11)

		return
	end

	local v8 = Settings.mark()
	local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	local world = playerGui and playerGui:FindFirstChild("GameView") and playerGui.GameView:FindFirstChild("World")
	local uiScale = world and world:FindFirstChildWhichIsA("UIScale")
	local v9 = math.round(40 * v8.scale * (not uiScale and 1 or uiScale.Scale))
	Kit.icon("uiFire", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, -v9 * 0.15),
		Size = UDim2.fromOffset(v9, v9),
		ImageColor3 = v8.color,
		ImageTransparency = 0.15,
		ZIndex = 11,
		Parent = previewAt
	})
end

function CrosshairWindow:refresh()
	if self.controls then
		self.controls:Destroy()
	end

	local l = self.L
	local v8 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = self.body
	})
	self.controls = v8
	local v9 = l.window.Y - 56

	if not self.phone then
		self:createTabs(v8, 20, 14)
	end

	local topY = self:topY()
	local v10 = 20 + l.preview + 26
	local v11 = l.window.X - v10 - 22

	if self.tab == "cross" then
		self:createCrossControls(v8, v10, topY, v11)
	else
		self:createMarkControls(v8, v10, topY, v11)
	end

	local v12 = math.floor((v11 - 14) / 2)
	Kit.button({
		Position = UDim2.fromOffset(v10, v9 - 20 - l.buttonH),
		Size = UDim2.fromOffset(v12, l.buttonH),
		Kind = "secondary",
		Text = "Reset",
		TextSize = l.text,
		OnClick = function()
			local v13 = if self.tab == "cross" then v3 else v4

			for _, v14 in v13 do
				Settings.set(v14, Settings.DEFAULTS[v14])
			end
		end,
		Parent = v8
	})

	Kit.button({
		Position = UDim2.fromOffset(v10 + v12 + 14, v9 - 20 - l.buttonH),
		Size = UDim2.fromOffset(v12, l.buttonH),
		Kind = "primary",
		Text = "Done",
		TextSize = l.text,
		SelectionOrder = -1,
		OnClick = function()
			self:close()
		end,
		Parent = v8
	})

	self:refreshPreview()
end

function CrosshairWindow:createTabs(parent, p: number, p2: number)
	local l = self.L
	local v8 = self.phone and { "mark" } or { "cross", "mark" }
	local image = PixelUi.image("ui_toggle", {
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(0, l.tab + 6),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 3,
		Parent = parent
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 3),
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 3),
		Parent = image
	})

	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = image
	})

	for k, tab in v8 do
		local visible = tab == self.tab
		local button = Kit.button({
			LayoutOrder = k,
			Size = UDim2.fromOffset(l.tabW, l.tab),
			Kind = "secondary",
			Text = tab == "cross" and "Crosshair" or "Target marker",
			TextSize = l.text,
			ZIndex = 4,
			OnClick = function()
				if self.tab ~= tab then
					self.tab = tab
					self:refresh()
				end
			end,
			Parent = image
		})

		local imageLabel = button.face:FindFirstChildOfClass("ImageLabel")

		if imageLabel then
			imageLabel.Visible = false
		end

		PixelUi.image("ui_toggle_on", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			Visible = visible,
			Parent = button.face
		})
		local label = button.label
		local textColor

		if visible then
			textColor = Color3.new(1, 1, 1)
		else
			textColor = Style.color.textDim
		end

		label.TextColor3 = textColor
	end
end

function CrosshairWindow:rowLabel(parent, text: string, p: number, p2: number, p3: number?)
	Kit.label({
		Position = UDim2.fromOffset(p, p2),
		Size = UDim2.fromOffset(self.L.label, p3 or self.L.row),
		Text = text,
		FontFace = Style.font.heavy,
		TextSize = self.L.text,
		Fit = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})
end

local function selectRing(parent)
	PixelUi.image("ui_card_selected", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 12, 1, 12),
		ZIndex = 6,
		Parent = parent
	})
end

local function hitButton(parent, fn)
	local create = Create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Selectable = true,
		ZIndex = 8,
		Parent = parent
	})

	create.Activated:Connect(function()
		Sounds.play("UIClick")
		fn()
	end)
	return create
end

function CrosshairWindow:swatches(parent, p: string, p2: number, p3: number, p4: number, color4: Color3)
	local l = self.L
	local v8 = Settings.MAX[p] + 1
	local v9 = math.min(l.chip, (math.floor((p4 - l.chipGap * (v8 - 1)) / v8)))
	local v10 = Settings.get(p)

	for i = 0, v8 - 1 do
		local v11 = Settings.CROSS_COLORS[i]
		local parent2 = Create("Frame", {
			Position = UDim2.fromOffset(p2 + i * (v9 + l.chipGap), p3 + (l.row - v9) // 2),
			Size = UDim2.fromOffset(v9, v9),
			BackgroundTransparency = 1,
			Parent = parent
		})

		local image = PixelUi.image("ui_chip", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = v11.color or Color3.new(1, 1, 1),
			ZIndex = 2,
			Parent = parent2
		})

		if not v11.color then
			Create("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.501, color4),
					ColorSequenceKeypoint.new(1, color4)
				}),
				Parent = image
			})

			Kit.label({
				Size = UDim2.fromScale(1, 1),
				Text = "A",
				FontFace = Style.font.display,
				TextSize = math.floor(v9 * 0.5),
				Outline = 2,
				ZIndex = 4,
				Parent = parent2
			})
		end

		if i == v10 then
			selectRing(parent2)
			Create("UIScale", { Scale = 1.1, Parent = parent2 })
		end

		hitButton(parent2, function()
			Settings.set(p, i)
		end)
	end
end

function CrosshairWindow:stepper(parent, p: string, p2: number, p3: number, p4)
	local l = self.L
	local v8 = Settings.MAX[p]
	local v9 = Settings.get(p)
	local function arrow(p5: number, p6: number)
		local v10

		if p6 < 0 and v9 > 0 then
			v10 = true
		elseif p6 > 0 then
			v10 = v9 < v8
		else
			v10 = false
		end

		local button = Kit.button({
			Position = UDim2.fromOffset(p5, p3 + (l.row - l.arrow) // 2),
			Size = UDim2.fromOffset(l.arrow, l.arrow),
			Kind = v10 and "secondary" or "disabled",
			Text = "",
			OnClick = function()
				Settings.set(p, (math.clamp(v9 + p6, 0, v8)))
			end,
			Parent = parent
		})

		local icon = Kit.icon("play", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(math.floor(l.arrow * 0.5), (math.floor(l.arrow * 0.5))),
			ImageTransparency = v10 and 0 or 0.5,
			ZIndex = 5,
			Parent = button.face
		})

		if p6 < 0 then
			Kit.flipIcon(icon)
		end
	end
	arrow(p2, -1)
	local v10 = p2 + l.arrow + 10

	for i = 0, v8 do
		local v11 = i <= v9
		local v12 = {
			Position = UDim2.fromOffset(v10 + i * (l.pip + l.pipGap), p3 + (l.row - l.pip) // 2),
			Size = UDim2.fromOffset(l.pip, l.pip),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Parent = parent
		}

		local v13 = {
			Position = UDim2.fromOffset(3, 3),
			Size = UDim2.new(1, -6, 1, -6),
			BackgroundColor3 = 0,
			BorderSizePixel = 0
		}
		local backgroundColor

		if v11 then
			backgroundColor = Style.color.accent
		else
			backgroundColor = Color3.fromRGB(58, 56, 80)
		end

		v13.BackgroundColor3 = backgroundColor
		local parent2 = Create("Frame", v12, { Create("Frame", v13, { Create("Frame", {
					Size = UDim2.new(1, 0, 0, 3),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = v11 and 0.55 or 0.9,
					BorderSizePixel = 0
				}) }) })

		local hitButton_2 = hitButton(parent2, function()
			Settings.set(p, i)
		end)
		hitButton_2.Selectable = false
	end

	local v11 = v10 + (v8 + 1) * (l.pip + l.pipGap) - l.pipGap + 10
	arrow(v11, 1)

	if p4 then
		Kit.label({
			Position = UDim2.fromOffset(v11 + l.arrow + 12, p3),
			Size = UDim2.fromOffset(self.phone and 130 or 90, l.row),
			Text = p4[v9] or "",
			FontFace = Style.font.display,
			TextSize = l.text,
			Fit = 12,
			TextColor3 = Style.color.accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent
		})
	end
end

function CrosshairWindow:switch(parent, p: string, p2: number, p3: number)
	local l = self.L
	local v8 = Settings.get(p) >= 1
	local image = PixelUi.image
	local v9 = {
		Position = UDim2.fromOffset(p2, p3 + (l.row - l.switchH) // 2),
		Size = UDim2.fromOffset(l.switchW, l.switchH),
		ImageColor3 = 0,
		Parent = 0
	}
	local imageColor

	if v8 then
		imageColor = Color3.fromRGB(120, 255, 150)
	else
		imageColor = Color3.new(1, 1, 1)
	end

	v9.ImageColor3 = imageColor
	v9.Parent = parent
	local parent2 = image("ui_toggle", v9)

	PixelUi.image("ui_toggle_on", {
		AnchorPoint = Vector2.new(v8 and 1 or 0, 0.5),
		Position = UDim2.new(v8 and 1 or 0, v8 and -3 or 3, 0.5, 0),
		Size = UDim2.fromOffset(l.switchH - 2, l.switchH - 6),
		ZIndex = 2,
		Parent = parent2
	})

	local label = Kit.label
	local v10 = {
		Position = UDim2.fromOffset(p2 + l.switchW + 10, p3),
		Size = UDim2.fromOffset(60, l.row),
		Text = v8 and "On" or "Off",
		FontFace = Style.font.heavy,
		TextSize = l.text - 2,
		TextColor3 = 0,
		TextXAlignment = 0,
		Parent = 0
	}
	local textColor

	if v8 then
		textColor = Color3.new(1, 1, 1)
	else
		textColor = Style.color.textDim
	end

	v10.TextColor3 = textColor
	v10.TextXAlignment = Enum.TextXAlignment.Left
	v10.Parent = parent
	label(v10)

	hitButton(parent2, function()
		Settings.set(p, v8 and 0 or 1)
	end)
end

function CrosshairWindow:styleTiles(parent, p: number, p2: number)
	local l = self.L
	local crossStyle = Settings.get("crossStyle")
	local cross = Settings.cross()

	for i = 0, 7 do
		local v8 = i % 4
		local v9 = i // 4
		local parent2 = Create("Frame", {
			Position = UDim2.fromOffset(p + v8 * (l.tile + l.tileGap), p2 + v9 * (l.tile + l.tileGap)),
			Size = UDim2.fromOffset(l.tile, l.tile),
			BackgroundTransparency = 1,
			Parent = parent
		})

		PixelUi.image("ui_card", { Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = parent2 })
		local create = Create("Frame", {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = parent2
		})

		local draw = Crosshair.draw
		local v10 = {
			style = i,
			colorIndex = cross.colorIndex,
			color = 0,
			size = 0,
			thick = 0,
			gap = 0,
			outline = 0
		}
		local color4

		if i == crossStyle then
			color4 = cross.color
		else
			color4 = Color3.new(1, 1, 1)
		end

		v10.color = color4
		v10.size = Settings.CROSS_SIZES[2]
		v10.thick = Settings.CROSS_THICKS[1]
		v10.gap = Settings.CROSS_GAPS[1]
		v10.outline = cross.outline
		draw(create, v10, Crosshair.CELL, 3)

		if i == crossStyle then
			selectRing(parent2)
		end

		hitButton(parent2, function()
			Settings.set("crossStyle", i)
		end)
	end

	return 2 * l.tile + l.tileGap
end

function CrosshairWindow:createCrossControls(p, p2: number, p3: number, p4: number)
	local l = self.L
	local v8 = 2 * l.tile + l.tileGap
	self:rowLabel(p, "Style", p2, p3, v8)
	self:styleTiles(p, p2 + l.label, p3)
	local v9 = p3 + (v8 + 12)
	self:rowLabel(p, "Color", p2, v9)
	self:swatches(p, "crossColor", p2 + l.label, v9, p4 - l.label, color2)
	local v10 = v9 + (l.row + 6)
	self:rowLabel(p, "Size", p2, v10)
	self:stepper(p, "crossSize", p2 + l.label, v10, v)
	local v11 = v10 + (l.row + 2)
	self:rowLabel(p, "Thickness", p2, v11)
	self:stepper(p, "crossThick", p2 + l.label, v11)
	local v12 = v11 + (l.row + 2)
	self:rowLabel(p, "Gap", p2, v12)
	self:stepper(p, "crossGap", p2 + l.label, v12)
	local v13 = v12 + (l.row + 2)
	self:rowLabel(p, "Outline", p2, v13)
	self:switch(p, "crossOutline", p2 + l.label, v13)
end

function CrosshairWindow:createMarkControls(parent, p: number, total: number, p2: number)
	local l = self.L

	if self.phone then
		Kit.label({
			Position = UDim2.fromOffset(p, total),
			Size = UDim2.fromOffset(p2, 70),
			Text = "Your aim is automatic on phones. This marks the zombie you're aiming at.",
			FontFace = Style.font.bold,
			TextSize = 24,
			TextWrapped = true,
			Fit = 16,
			TextColor3 = Style.color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent
		})

		total += 82
	end

	self:rowLabel(parent, "Color", p, total)
	self:swatches(parent, "markColor", p + l.label, total, p2 - l.label, color3)
	local v8 = total + (l.row + 14)
	self:rowLabel(parent, "Size", p, v8)
	self:stepper(parent, "markSize", p + l.label, v8, v2)
end

return CrosshairWindow