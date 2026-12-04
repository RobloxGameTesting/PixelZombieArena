local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Feedback = require(ReplicatedStorage.Shared.Defs.Feedback)
local News = require(ReplicatedStorage.Shared.Defs.News)
local Net = require(ReplicatedStorage.Shared.Net)
local Create = require(script.Parent.Create)
local Haptics = require(script.Parent.Parent.Haptics)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Kit)
local PixelUi = require(script.Parent.PixelUi)
local ShopParts = require(script.Parent.ShopParts)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font
local vector2 = Vector2.new(760, 528)

local vector2_2 = Vector2.new(270, 92)

local vector2_3 = Vector2.new(200, 56)

local v = {
	WINDOW = Vector2.new(1200, 440),
	PAD = 16,
	TEXT = 30,
	THUMB = Vector2.new(264, 100),
	RIGHT_X = 584,
	BOX_TOP = 100,
	BOX_HEIGHT = 196,
	SEND = Vector2.new(240, 64)
}

local FeedbackWindow = {}
FeedbackWindow.__index = FeedbackWindow

local function trimmed(text: string) -- 2 equivalent calls inferred from this helper
	return string.match(text, "^%s*(.-)%s*$") or ""
end

function FeedbackWindow.new(p, lobbyView)
	local object = setmetatable({}, FeedbackWindow)
	object.lobbyView = lobbyView
	object.profile = lobbyView.profile
	object.request = Net.get("Request")
	object.rating = 0
	object.sending = false
	object.sentAt = 0
	local compact = Kit.compact()
	object.compact = compact
	local window = ShopParts.window

	local size = if compact then v.WINDOW else vector2
	object.shop = window(p, {
		Name = "Feedback",
		Title = "Feedback",
		Icon = "feedback",
		Size = size,
		Compact = compact,
		Money = false,
		OnClose = function()
			object:close()
		end,
		Connections = lobbyView.connections
	})

	local body = object.shop.body

	local v2 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = body
	})
	object.form = v2
	local label = Kit.label
	local position

	if compact then
		position = UDim2.fromOffset(v.PAD, 8)
	else
		position = UDim2.fromOffset(28, 14)
	end

	local size2

	if compact then
		size2 = UDim2.new(1, -v.PAD * 2, 0, 40)
	else
		size2 = UDim2.new(1, -56, 0, 32)
	end

	label({
		Position = position,
		Size = size2,
		FontFace = font.heavy,
		Text = `Enjoying {News.GAME_NAME}?`,
		TextSize = not compact and 25 or v.TEXT,
		Fit = not compact and 18 or v.TEXT,
		Parent = v2
	})

	Kit.label({
		Visible = not compact,
		Position = UDim2.fromOffset(28, 48),
		Size = UDim2.new(1, -56, 0, 22),
		FontFace = font.medium,
		Text = "Tell us what you think. We read every message!",
		TextSize = 17,
		TextColor3 = color.textDim,
		Fit = 13,
		Parent = v2
	})

	local v3 = vector2_2.X * 2 + 28
	local function thumb(p2: number, icon: string, text: string, p3: number)
		if compact then
			p3 = v.PAD + (not (-v3 / 2 < p3) and 0 or v.THUMB.X + v.PAD)
		end

		local button = Kit.button
		local position2

		if compact then
			position2 = UDim2.fromOffset(p3, 60)
		else
			position2 = UDim2.new(0.5, p3, 0, 84)
		end

		local size3

		if compact then
			size3 = UDim2.fromOffset(v.THUMB.X, v.THUMB.Y)
		else
			size3 = UDim2.fromOffset(vector2_2.X, vector2_2.Y)
		end

		return button({
			Position = position2,
			Size = size3,
			Kind = "secondary",
			Icon = icon,
			IconSize = compact and 56 or 62,
			Text = text,
			TextSize = not compact and 24 or v.TEXT,
			OnClick = function()
				object:setRating(object.rating == p2 and 0 or p2)
			end,
			Parent = v2
		})
	end

	object.up = thumb(1, "thumbUp", "I like it!", -v3 / 2)
	object.down = thumb(-1, "thumbDown", "Not really", -v3 / 2 + vector2_2.X + 28)

	local v4 = not compact and 28 or v.RIGHT_X
	local v5 = not compact and 222 or v.BOX_TOP
	local v6 = not compact and 150 or v.BOX_HEIGHT
	local v7 = not compact and 28 or v.PAD
	local label2 = Kit.label
	local position2

	if compact then
		position2 = UDim2.fromOffset(v4, v5 - 44)
	else
		position2 = UDim2.fromOffset(28, 192)
	end

	local size3

	if compact then
		size3 = UDim2.fromOffset(420, 40)
	else
		size3 = UDim2.fromOffset(420, 24)
	end

	label2({
		Position = position2,
		Size = size3,
		FontFace = font.bold,
		Text = "Tell us more (optional)",
		TextSize = not compact and 18 or v.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = v2
	})

	object.counter = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -v7, 0, v5 - (compact and 44 or 30)),
		Size = UDim2.fromOffset(160, compact and 40 or 24),
		FontFace = font.medium,
		TextSize = not compact and 16 or v.TEXT,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = v2
	})

	local inset = Kit.inset({
		Position = UDim2.fromOffset(v4, v5),
		Size = UDim2.new(1, -v4 - v7, 0, v6),
		Parent = v2
	})

	if not PixelUi.on() then
		Create("UIStroke", {
			Color = color.panelEdge,
			Thickness = 2,
			Transparency = 0.2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = inset
		})
	end

	object.textBox = Create("TextBox", {
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 1, -20),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		FontFace = Style.normalFont.medium,
		TextSize = compact and 28 or 19,
		TextColor3 = color.text,
		PlaceholderText = "What do you like? What should we fix or add?",
		PlaceholderColor3 = color.textDim,
		Text = "",
		Parent = inset
	})

	table.insert(lobbyView.connections, object.textBox:GetPropertyChangedSignal("Text"):Connect(function()
		object:onTextChanged()
	end))

	local label3 = Kit.label
	local position3

	if compact then
		position3 = UDim2.fromOffset(v.PAD, 60 + v.THUMB.Y + 16)
	else
		position3 = UDim2.fromOffset(28, 394)
	end

	local size4

	if compact then
		size4 = UDim2.fromOffset(v.RIGHT_X - v.PAD * 2, 120)
	else
		size4 = UDim2.new(1, -84 - vector2_3.X, 0, 44)
	end

	object.info = label3({
		Position = position3,
		Size = size4,
		FontFace = font.medium,
		TextSize = not compact and 16 or v.TEXT,
		Fit = compact and 20 or 12,
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Parent = v2
	})

	local button = Kit.button
	local v8 = {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -v7, 0, v5 + v6 + (compact and 10 or 16)),
		Size = 0,
		Kind = "primary",
		Text = "Send",
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local size5

	if compact then
		size5 = UDim2.fromOffset(v.SEND.X, v.SEND.Y)
	else
		size5 = UDim2.fromOffset(vector2_3.X, vector2_3.Y)
	end

	v8.Size = size5

	v8.TextSize = not compact and 22 or v.TEXT
	function v8.OnClick()
		object:submit()
	end
	v8.Parent = v2
	object.send = button(v8)

	local v9 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = body
	})
	object.thanks = v9
	Kit.icon("feedback", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 16 or 56),
		Size = UDim2.fromOffset(120, 120),
		Parent = v9
	})

	Kit.label({
		Position = UDim2.fromOffset(28, compact and 146 or 196),
		Size = UDim2.new(1, -56, 0, compact and 50 or 46),
		FontFace = font.display,
		Text = "Thank you!",
		TextSize = 40,
		TextColor3 = color.wave,
		Outline = 2,
		Parent = v9
	})

	Kit.label({
		Position = UDim2.fromOffset(28, compact and 204 or 250),
		Size = UDim2.new(1, -56, 0, compact and 80 or 52),
		FontFace = font.medium,
		Text = "We read every message. It helps us make the game better!",
		TextSize = not compact and 19 or v.TEXT,
		TextColor3 = color.textDim,
		TextWrapped = true,
		Parent = v9
	})

	local button2 = Kit.button
	local v10 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, compact and 296 or 330),
		Size = 0,
		Kind = "primary",
		Text = "Done",
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local size6

	if compact then
		size6 = UDim2.fromOffset(260, 64)
	else
		size6 = UDim2.fromOffset(220, 58)
	end

	v10.Size = size6

	v10.TextSize = not compact and 22 or v.TEXT
	function v10.OnClick()
		object:close()
	end
	v10.Parent = v9
	button2(v10)

	object:refresh()
	return object
end

function FeedbackWindow:savedRating()
	local feedback = self.profile and self.profile.feedback
	local rating = feedback and feedback.rating
	return if rating == 1 or rating == -1 then rating else 0
end

function FeedbackWindow:left()
	local feedback = self.profile and self.profile.feedback
	local v2 = math.floor(workspace:GetServerTimeNow() / 86400)
	local v3 = (not feedback or feedback.day ~= v2) and 0 or feedback.sent
	return (math.max(0, Feedback.perDay - v3))
end

function FeedbackWindow:setRating(rating: number)
	self.rating = rating
	self.up.setKind(rating == 1 and "primary" or "secondary")
	self.down.setKind(rating == -1 and "danger" or "secondary")
	self:refresh()
end

function FeedbackWindow:onTextChanged()
	local text = self.textBox.Text
	local v2 = utf8.len(text)

	if v2 and Feedback.maxText < v2 then
		self.textBox.Text = string.sub(text, 1, (utf8.offset(text, Feedback.maxText + 1) or #text + 1) - 1)
	else
		self:refresh()
	end
end

function FeedbackWindow:refresh()
	local v2 = utf8.len(self.textBox.Text) or #self.textBox.Text
	self.counter.Text = `{v2} / {Feedback.maxText}`
	local left = self:left()
	local savedRating = self:savedRating()
	local v3

	if trimmed(self.textBox.Text) == "" then -- inferred equivalent call
		if self.rating == 0 then
			v3 = false
		else
			v3 = self.rating ~= savedRating
		end
	else
		v3 = true
	end

	local v4 = savedRating == 1 and "You said: \"I like it!\" "
		or savedRating == -1 and "You said: \"Not really\" "
		or ""

	if left <= 0 then
		self.info.Text = `{v4}You sent {Feedback.perDay} today. Thank you! You can send more tomorrow.`
	elseif v3 then
		self.info.Text = `{v4}You can send {left} more today.`
	elseif savedRating == 0 then
		self.info.Text = "Pick a thumb or write a message."
	else
		self.info.Text = `{v4}Pick the other thumb or write a message.`
	end

	if self.sending then
		self.send.setText("Sending...")
		self.send.setEnabled(false)
	else
		self.send.setText("Send")
		self.send.setEnabled(v3 and left > 0)
	end
end

function FeedbackWindow:submit()
	local text = trimmed(self.textBox.Text) -- inferred equivalent call

	if self.sending or self.rating == 0 and text == "" or self:left() <= 0 then
		return
	end

	local v2 = InputMode.get()
	self.sending = true
	self.sentAt = os.clock()
	self.request:FireServer("Feedback", {
		rating = self.rating,
		text = text,
		input = v2 == "gamepad" and "pad" or v2 == "touch" and "touch" or "pc"
	})

	self:refresh()
end

function FeedbackWindow:onResult(p)
	self.sending = false

	if typeof(p) == "table" and p.ok then
		self.textBox.Text = ""

		self.form.Visible = false
		self.thanks.Visible = true
		Sounds.play("Buy")
		Haptics.play("notify", 0.5)
	else
		local v2 = (typeof(p) ~= "table" or typeof(p.message) ~= "string") and "Couldn't send. Please try again."
			or p.message

		self.lobbyView.toast:show(v2, color.deny)
		Sounds.play("Denied")
	end

	self:refresh()
end

function FeedbackWindow:setProfile(profile)
	self.profile = profile

	if self:isOpen() then
		self:refresh()
	end
end

function FeedbackWindow:update()
	if self.sending and os.clock() - self.sentAt > 10 then
		self.sending = false
		self:refresh()
	end
end

function FeedbackWindow:open()
	self.form.Visible = true
	self.thanks.Visible = false

	if not self.sending then
		self:setRating(self:savedRating())
	end

	self:refresh()
	self.shop.open()
end

function FeedbackWindow.close(p)
	p.textBox:ReleaseFocus()
	p.shop.close()
end

function FeedbackWindow.isOpen(p)
	return p.shop.isOpen()
end

return FeedbackWindow