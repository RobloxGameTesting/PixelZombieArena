local Create = require(script.Parent.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Haptics = require(script.Parent.Parent.Haptics)
local Kit = require(script.Parent.Kit)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)
local LowEnd = require(script.Parent.Parent.LowEnd)
local PixelUi = require(script.Parent.PixelUi)
local Settings = require(script.Parent.Parent.Settings)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local vector2 = Vector2.new(560, 790)
local _ = { desktop = 92, compact = 132 }
local _ = { desktop = 100, compact = 120 }

local v = {
	WINDOW = Vector2.new(1200, 680),
	GRAPHICS_Y = 362,
	MARGIN = 8,
	ROW_TOP = 14,
	ROW_STEP = 116,
	COLUMN = 584,
	ICON = 64,
	TEXT = 30,
	LABEL_H = 40,
	SLIDER_Y = 50,
	SLIDER_H = 36
}

local v2 = {
	{ key = "master", icon = "speaker", name = "Master volume", test = "Buy" },
	{ key = "effects", icon = "sfx", name = "Game sounds", test = "Pistol" },
	{ key = "ui", icon = "tap", name = "Button sounds", test = "UIClick" },
	{ key = "music", icon = "music", name = "Music" },
	{ key = "vibration", icon = "vibration", name = "Vibration", buzz = "hit" },
	{ key = "shake", icon = "dizzy", name = "Screen shake", shake = 8 }
}

local SettingsWindow = {}
SettingsWindow.__index = SettingsWindow

function SettingsWindow.new(parent, object, options)
	local object2 = setmetatable({}, SettingsWindow)
	object2.options = options or {}
	object2.parent = parent
	local compact = Kit.compact() or Kit.isTouch()
	local v3 = if compact then v.WINDOW else vector2
	local v4 = compact and 100 or 74
	local size

	if object2.options.backToCamp then
		size = v3 + Vector2.new(0, v4)
	else
		size = v3 + Vector2.new(0, compact and 0 or 100)
	end

	object2.compact = compact
	object2.root = Kit.overlay({
		Name = "Settings",
		Visible = false,
		ZIndex = 50,
		Holes = true,
		Parent = parent
	})
	object2.window = Kit.window({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		Title = "Settings",
		Icon = "settings",
		OnClose = function()
			object2:close()
		end,
		Parent = object2.root
	})

	Kit.fit(object2.window.scale, parent, size, not compact and 24 or v.MARGIN, 1.2, object.connections)
	local body = object2.window.body

	object2.rows = {}

	for k, v5 in v2 do
		local v6 = 26 + (k - 1) * 88
		local parent2

		if compact then
			local v7 = math.ceil(#v2 / 2)
			local v8 = (k - 1) // v7
			parent2 = Create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(v8 * v.COLUMN, v.ROW_TOP + (k - 1) % v7 * v.ROW_STEP),
				Size = UDim2.fromOffset(v.COLUMN, v.ROW_STEP),
				Parent = body
			})
			v6 = 0
		else
			parent2 = body
		end

		local v7 = not compact and 52 or v.ICON
		local v8 = compact and 104 or 92
		Kit.icon(v5.icon, {
			Position = UDim2.fromOffset(24, v6 + (compact and 10 or 4)),
			Size = UDim2.fromOffset(v7, v7),
			Parent = parent2
		})

		Kit.label({
			Position = UDim2.fromOffset(v8, v6),
			Size = UDim2.fromOffset(compact and 330 or 300, not compact and 26 or v.LABEL_H),
			FontFace = font.heavy,
			Text = v5.name,
			TextSize = not compact and 20 or v.TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent2
		})

		local label = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -24, 0, v6),
			Size = UDim2.fromOffset(compact and 120 or 90, not compact and 26 or v.LABEL_H),
			FontFace = font.display,
			TextSize = not compact and 20 or v.TEXT,
			TextColor3 = color.accent,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = parent2
		})

		local slider = Kit.slider({
			Position = UDim2.fromOffset(v8, v6 + (not compact and 32 or v.SLIDER_Y)),
			Size = UDim2.new(1, -v8 - 24, 0, not compact and 28 or v.SLIDER_H),
			Value = Settings.get(v5.key),
			Connections = object.connections,
			OnChange = function(p: number)
				Settings.set(v5.key, p)
				label.Text = `{math.round(p * 100)}%`
			end,
			OnRelease = function()
				if v5.test then
					Sounds.play(v5.test)
				end

				if v5.buzz then
					Haptics.play(v5.buzz, 1)
				end

				if v5.shake and object.shake then
					object:shake(v5.shake)
				end
			end,
			Parent = parent2
		})

		object2.rows[v5.key] = { slider = slider, percent = label }
	end

	local v5

	if compact then
		v5 = v.GRAPHICS_Y
	else
		v5 = #v2 * 88 + 26
	end

	object2:createGraphics(body, v5, compact)
	local v6 = v5 + (compact and 132 or 92)

	local function holderAt(p: number, p2: number)
		if compact then
			return Create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(p * v.COLUMN, p2),
				Size = UDim2.fromOffset(v.COLUMN, v.ROW_STEP),
				Parent = body
			}), 0
		end

		return body, p2
	end

	local v7, v8 = holderAt(0, v6)
	object2:createAutoFire(v7, v8, compact, object)

	if not object2.options.backToCamp then
		local v9, v10 = holderAt(1, v6)

		if not compact then
			v10 = v6 + 92
		end

		object2:createCodes(v9, v10, compact, object)
	end

	if object2.options.backToCamp then
		object2.leaveButton = Kit.button({
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, compact and -14 or -16),
			Size = UDim2.fromOffset(compact and 420 or 280, compact and 72 or 50),
			Kind = "secondary",
			Text = "Leave Match",
			TextSize = not compact and 20 or v.TEXT,
			OnClick = function()
				object2:askBackToCamp()
			end,
			Parent = body
		})
	end

	object2:refresh()
	return object2
end

function SettingsWindow:askBackToCamp(flag: boolean?)
	if self.confirm or flag and self.options.canLeave and not self.options.canLeave() then
		return
	end

	local compact = self.compact
	local vector2_2

	if compact then
		vector2_2 = Vector2.new(860, 380)
	else
		vector2_2 = Vector2.new(540, 270)
	end

	local v3 = {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color.overlay,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Selectable = false,
		ZIndex = 60,
		Parent = 0
	}

	local parent = if flag then self.parent else self.root
	v3.Parent = parent
	local v4 = Create("TextButton", v3)

	self.confirm = v4
	local panel = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
		BackgroundTransparency = 0,
		Active = true,
		ZIndex = 61,
		Parent = v4
	})

	local v5 = {}
	Kit.fit(Create("UIScale", { Parent = panel }), self.root, vector2_2, 16, compact and 1.2 or 1, v5)
	local function close() -- 1 equivalent call inferred from this helper
		if self.confirm == v4 then
			self.confirm = nil
		end

		v4:Destroy()
	end
	v4.Destroying:Connect(function()
		for _, connection in v5 do
			if not (typeof(connection) == "RBXScriptConnection" or typeof(connection) == "table" and connection.Disconnect) then
				continue
			end

			connection:Disconnect()
		end
	end)
	Kit.label({
		Position = UDim2.fromOffset(24, compact and 20 or 18),
		Size = UDim2.new(1, -48, 0, compact and 52 or 38),
		FontFace = font.display,
		Text = "Leave this match?",
		TextSize = compact and 44 or 30,
		Outline = 2,
		Fit = 20,
		ZIndex = 62,
		Parent = panel
	})

	local v6 = self.options.squad and self.options.squad()
	Kit.label({
		Position = UDim2.fromOffset(28, compact and 86 or 64),
		Size = UDim2.new(1, -56, 0, compact and 130 or 90),
		FontFace = font.bold,
		Text = v6 and "Your squad keeps playing. You keep what you've earned so far." or "You keep the money and XP you've earned so far.",
		TextSize = not compact and 20 or v.TEXT,
		TextWrapped = true,
		TextColor3 = color.text,
		Fit = 14,
		ZIndex = 62,
		Parent = panel
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, compact and -22 or -18),
		Size = UDim2.fromOffset(0, compact and 80 or 54),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 62,
		Parent = panel
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, compact and 20 or 14),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	local button = Kit.button({
		Size = UDim2.fromOffset(compact and 360 or 230, compact and 80 or 54),
		Kind = "primary",
		Text = "Keep Playing",
		TextSize = compact and 32 or 22,
		LayoutOrder = 1,
		OnClick = close,
		Parent = parent2
	})

	button.face.SelectionOrder = -5
	Kit.button({
		Size = UDim2.fromOffset(compact and 360 or 230, compact and 80 or 54),
		Kind = "secondary",
		Text = "Leave Match",
		TextSize = compact and 32 or 22,
		LayoutOrder = 2,
		OnClick = function()
			close() -- inferred equivalent call
			self:close()

			if self.options.backToCamp then
				self.options.backToCamp()
			end
		end,
		Parent = parent2
	})

	Gamepad.register(panel, { priority = 20, back = close })
end

function SettingsWindow:createGraphics(parent, p: number, flag: boolean)
	local v3 = flag and 104 or 92
	local x = if flag then v.WINDOW.X else vector2.X
	Kit.icon(PixelUi.sprite("icon_graphics") and "graphics" or "fxStar", {
		Position = UDim2.fromOffset(24, p + (flag and 10 or 4)),
		Size = UDim2.fromOffset(not flag and 52 or v.ICON, not flag and 52 or v.ICON),
		Parent = parent
	})

	local parent2 = Create("Frame", {
		Name = "GraphicsHead",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(v3, p),
		Size = UDim2.new(1, -v3 - 24 - (flag and 250 or 150), 0, not flag and 26 or v.LABEL_H),
		Parent = parent
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, flag and 24 or 16),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	Kit.label({
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		LayoutOrder = 1,
		FontFace = font.heavy,
		Text = "Graphics",
		TextSize = not flag and 20 or v.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent2
	})

	local label = Kit.label({
		Name = "GraphicsHint",
		Size = UDim2.fromScale(0, 1),
		LayoutOrder = 2,
		FontFace = font.bold,
		Text = "Low: fewer effects, less lag",
		TextSize = flag and 26 or 17,
		Fit = flag and 20 or 13,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent2
	})

	Create("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill, Parent = label })
	self.graphicsNow = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, p),
		Size = UDim2.fromOffset(flag and 250 or 150, not flag and 26 or v.LABEL_H),
		FontFace = font.display,
		TextSize = not flag and 20 or v.TEXT,
		Fit = 14,
		TextColor3 = color.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = parent
	})
	local v4 = flag and 16 or 8
	local v5 = (x - v3 - 24 - v4 * 3) / 4
	self.graphicsButtons = {}

	for k, text in LowEnd.CHOICES do
		self.graphicsButtons[text] = Kit.button({
			Position = UDim2.fromOffset(v3 + (k - 1) * (v5 + v4), p + (flag and 50 or 32)),
			Size = UDim2.fromOffset(v5, flag and 76 or 42),
			Kind = "secondary",
			Text = text,
			TextSize = not flag and 18 or v.TEXT,
			OnClick = function()
				Settings.set("graphics", LowEnd.valueOf(text))
				self:refreshGraphics()
			end,
			Parent = parent
		})
	end
end

function SettingsWindow:createAutoFire(parent, p: number, flag: boolean, p2)
	local v3 = flag and 104 or 92
	Kit.icon("uiFire", {
		Position = UDim2.fromOffset(24, p + (flag and 10 or 4)),
		Size = UDim2.fromOffset(not flag and 52 or v.ICON, not flag and 52 or v.ICON),
		ImageColor3 = color.accent,
		Parent = parent
	})

	Kit.label({
		Position = UDim2.fromOffset(v3, p),
		Size = UDim2.fromOffset(flag and 330 or 200, not flag and 26 or v.LABEL_H),
		FontFace = font.heavy,
		Text = "Auto Fire",
		TextSize = not flag and 20 or v.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})

	if not flag then
		Kit.label({
			Position = UDim2.fromOffset(v3, p + 28),
			Size = UDim2.fromOffset(210, 34),
			FontFace = font.bold,
			Text = "Shoots your gun at zombies in range",
			TextSize = 15,
			TextWrapped = true,
			Fit = 12,
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = parent
		})
	end

	local v4 = flag and 16 or 8
	local v5 = not flag and 96 or math.floor((v.COLUMN - v3 - 24 - v4) / 2)

	self.autoFireButtons = {}
	local v6 = flag and 62 or 42

	for k, text in { "Off", "On" } do
		self.autoFireButtons[text] = Kit.button({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -24 - (2 - k) * (v5 + v4), 0, p + (not flag and 4 or v.SLIDER_Y - 8)),
			Size = UDim2.fromOffset(v5, v6),
			Kind = "secondary",
			Text = text,
			TextSize = not flag and 18 or v.TEXT,
			OnClick = function()
				Settings.set("autoFire", text == "On" and 1 or 0)
			end,
			Parent = parent
		})
	end

	table.insert(p2.connections, Settings.changed:Connect(function(p3)
		if p3 == nil or p3 == "autoFire" then
			self:refreshAutoFire()
		end
	end))

	self:refreshAutoFire()
end

function SettingsWindow:createCodes(parent, p: number, flag: boolean, p2)
	local v3 = flag and 104 or 92
	Kit.icon("events", {
		Position = UDim2.fromOffset(24, p + (flag and 10 or 4)),
		Size = UDim2.fromOffset(not flag and 52 or v.ICON, not flag and 52 or v.ICON),
		Parent = parent
	})

	Kit.label({
		Position = UDim2.fromOffset(v3, p),
		Size = UDim2.fromOffset(flag and 200 or 120, not flag and 26 or v.LABEL_H),
		FontFace = font.heavy,
		Text = "Codes",
		TextSize = not flag and 20 or v.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent
	})
	local v4 = flag and 170 or 120
	local v5 = flag and 62 or 42
	local v6 = p + (not flag and 30 or v.SLIDER_Y - 8)
	local parent2 = Create("Frame", {
		Position = UDim2.fromOffset(v3, v6),
		Size = UDim2.new(1, -(v3 + 24 + v4 + 12), 0, v5),
		BackgroundColor3 = Color3.fromRGB(14, 17, 28),
		BorderSizePixel = 0,
		Parent = parent
	}, { Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}) })

	local codeInput = Create("TextBox", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Style.normalFont.heavy,
		TextSize = not flag and 20 or v.TEXT,
		TextColor3 = color.text,
		PlaceholderText = "Enter a code",
		PlaceholderColor3 = color.textDim,
		Text = "",
		Parent = parent2
	})

	local codeButton = nil
	local function send()
		local v7 = string.upper((string.gsub(codeInput.Text, "%s", "")))

		if v7 == "" or self.codeSending then
			return
		end

		self.codeSending = os.clock()
		codeButton.setEnabled(false)
		self.codeRequest:FireServer("Code", v7)
		task.delay(4, function()
			if self.codeSending and os.clock() - self.codeSending >= 3.95 then
				self.codeSending = nil
				codeButton.setEnabled(true)
			end
		end)
	end
	codeButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, v6),
		Size = UDim2.fromOffset(v4, v5),
		Kind = "primary",
		Text = "Redeem",
		TextSize = not flag and 18 or v.TEXT,
		OnClick = send,
		Parent = parent
	})

	table.insert(p2.connections, codeInput:GetPropertyChangedSignal("Text"):Connect(function()
		local text = string.upper(codeInput.Text)
		local v7 = utf8.len(text) and utf8.offset(text, 41)

		if v7 then
			text = string.sub(text, 1, v7 - 1)
		end

		if text ~= codeInput.Text then
			codeInput.Text = text
		end
	end))

	table.insert(p2.connections, codeInput.FocusLost:Connect(function(flag2: boolean)
		if flag2 then
			send()
		end
	end))

	self.codeRequest = Net.get("Request")
	self.codeInput = codeInput
	self.codeButton = codeButton
end

function SettingsWindow:onCodeResult(p, object)
	self.codeSending = nil

	if self.codeButton then
		self.codeButton.setEnabled(true)
	end

	local v3

	if typeof(p) == "table" then
		v3 = p.ok == true
	else
		v3 = false
	end

	local v4 = (typeof(p) ~= "table" or typeof(p.message) ~= "string") and "Try again in a moment." or p.message

	if v3 and self.codeInput then
		self.codeInput.Text = ""
	end

	if object then
		local v5 = if v3 then color.guide else color.deny
		object:show(v4, v5)
	end

	Sounds.play(v3 and "Buy" or "Denied")

	if v3 then
		Haptics.play("notify", 0.5)
	end
end

function SettingsWindow:refreshAutoFire()
	local v3 = Settings.get("autoFire") >= 0.5
	self.autoFireButtons.On.setKind(v3 and "primary" or "secondary")
	self.autoFireButtons.Off.setKind(v3 and "secondary" or "primary")
end

function SettingsWindow:refreshGraphics()
	local choice = LowEnd.choice()

	for k, graphicsButton in self.graphicsButtons do
		graphicsButton.setKind(k == choice and "primary" or "secondary")
	end

	local text = LowEnd.NAMES[LowEnd.tier()]
	local graphicsNow = self.graphicsNow

	if choice == "Auto" then
		text = `Auto ({text})`
	end

	graphicsNow.Text = text
end

function SettingsWindow:refresh()
	for k, row in self.rows do
		local v3 = Settings.get(k)
		row.slider.set(v3)
		row.percent.Text = `{math.round(v3 * 100)}%`
	end

	self:refreshGraphics()
	self:refreshAutoFire()
end

function SettingsWindow:open()
	self:refresh()

	if self.leaveButton then
		self.leaveButton.root.Visible = not self.options.canLeave or self.options.canLeave()
	end

	if not self.tierConnection then
		self.tierConnection = LowEnd.changed:Connect(function()
			self:refreshGraphics()
		end)
	end

	self.root.Visible = true
	self.window.open()
end

function SettingsWindow:close()
	if self.confirm then
		self.confirm:Destroy()
		self.confirm = nil
	end

	if self.tierConnection then
		self.tierConnection:Disconnect()
		self.tierConnection = nil
	end

	self.root.Visible = false
end

function SettingsWindow.isOpen(p)
	return p.root.Visible
end

return SettingsWindow