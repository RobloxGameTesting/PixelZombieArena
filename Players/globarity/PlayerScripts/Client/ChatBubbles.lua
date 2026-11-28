local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")

local Create = require(script.Parent.UI.Create)
local Kit = require(script.Parent.UI.Kit)
local PixelUi = require(script.Parent.UI.PixelUi)
local Style = require(script.Parent.UI.Style)

local vector2 = Vector2.new(12, 7)
local vector2_2 = Vector2.new(14, 8)
local udim = UDim.new(0, 10)

local color = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(40, 42, 52)
local color3 = Color3.new(0, 0, 0)

local v = 5 * PixelUi.ART_SCALE - PixelUi.ART_SCALE

local ChatBubbles = {}
ChatBubbles.__index = ChatBubbles

local v2 = nil
local flag = false

local function connect() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true
	TextChatService.MessageReceived:Connect(function(p)
		local textSource = p.TextSource

		if not textSource or not v2 or p.Text == "" then
			return
		end

		v2(textSource.UserId, p.Text)
	end)
end

function ChatBubbles.setHandler(p)
	connect() -- inferred equivalent call
	v2 = p
end

function ChatBubbles.new(layer)
	local self = setmetatable({}, ChatBubbles)
	self.layer = layer
	self.bubbles = {}
	return self
end

function ChatBubbles:show(p, text: string)
	self:remove(p)

	if #text > 120 then
		text = string.sub(text, 1, 120) .. "…"
	end

	local bold = Style.normalFont.bold
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Text = text
	getTextBoundsParams.Font = bold
	getTextBoundsParams.Size = 15
	getTextBoundsParams.Width = 200
	local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)

	if not success then
		textBoundsAsync = Vector2.new(200, 30)
	end

	local vector2_3 = Vector2.new(
		math.ceil(textBoundsAsync.X) + 4 + vector2.X * 2,
		math.ceil(textBoundsAsync.Y) + vector2.Y * 2
	)
	local pixel = PixelUi.on()

	local v3 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = 0,
		BackgroundTransparency = 1,
		ZIndex = 1000001,
		Parent = 0
	}
	local x = vector2_3.X
	local y = vector2_3.Y
	local v4 = if pixel then v else vector2_2.Y
	v3.Size = UDim2.fromOffset(x, y + v4)

	v3.Parent = self.layer
	local v5 = Create("Frame", v3)

	local create = Create("UIScale", { Scale = 0.5, Parent = v5 })
	Kit.tween(create, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)

	local shadow = nil
	local v6

	if pixel then
		v6 = PixelUi.image("ui_bubble", {
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			ZIndex = 1000002,
			Parent = v5
		})
	else
		shadow = Create("Frame", {
			Position = UDim2.fromOffset(0, 3),
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			BackgroundColor3 = color3,
			BackgroundTransparency = 0.72,
			BorderSizePixel = 0,
			ZIndex = 1000001,
			Parent = v5
		}, { Create("UICorner", { CornerRadius = udim }) })

		v6 = Create("Frame", {
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = 1000002,
			Parent = v5
		}, { Create("UICorner", { CornerRadius = udim }) })
	end

	local label = Create("TextLabel", {
		AutoLocalize = false,
		Position = UDim2.fromOffset(vector2.X, vector2.Y),
		Size = UDim2.fromOffset(vector2_3.X - vector2.X * 2, vector2_3.Y - vector2.Y * 2),
		BackgroundTransparency = 1,
		FontFace = bold,
		Text = text,
		TextSize = 15,
		TextColor3 = color2,
		TextWrapped = true,
		ZIndex = 1000003,
		Parent = v6
	})

	local joint = nil
	local v7

	if pixel then
		v7 = PixelUi.image("ui_bubble_tail", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(vector2_3.X / 2, vector2_3.Y - PixelUi.ART_SCALE),
			ZIndex = 1000002,
			Parent = v5
		})

		joint = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(vector2_3.X / 2, vector2_3.Y - 2 * PixelUi.ART_SCALE),
			Size = UDim2.fromOffset(5 * PixelUi.ART_SCALE, 2 * PixelUi.ART_SCALE),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = 1000003,
			Parent = v5
		})
	else
		v7 = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(vector2_3.X / 2, vector2_3.Y - 1),
			Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			BackgroundTransparency = 1,
			Image = "rbxassetid://82301549198138",
			ImageColor3 = color,
			ZIndex = 1000002,
			Parent = v5
		})
	end

	self.bubbles[p] = {
		root = v5,
		box = v6,
		label = label,
		shadow = shadow,
		tail = { v7 },
		joint = joint,
		age = 0,
		pixel = pixel
	}
end

function ChatBubbles.place(p, p2, p3: number, p4: number, flag2: boolean?)
	local bubble = p.bubbles[p2]

	if bubble then
		bubble.root.Position = UDim2.fromScale(p3, p4)
		bubble.root.Visible = flag2 ~= false
	end
end

local function setFade(bubble, p: number) -- 1 equivalent call inferred from this helper
	if bubble.pixel then
		bubble.box.ImageTransparency = p
	else
		bubble.box.BackgroundTransparency = p
	end

	bubble.label.TextTransparency = p

	if bubble.shadow then
		bubble.shadow.BackgroundTransparency = p * 0.28 + 0.72
	end

	for _, v3 in bubble.tail do
		v3.ImageTransparency = p
	end

	if bubble.joint then
		bubble.joint.BackgroundTransparency = p
	end
end

function ChatBubbles:update(p: number)
	for k, bubble in self.bubbles do
		bubble.age += p
		local v3 = 6 - bubble.age

		if v3 <= 0 then
			self:remove(k)
		elseif v3 < 0.5 then
			setFade(bubble, 1 - v3 / 0.5) -- inferred equivalent call
		end
	end
end

function ChatBubbles:remove(p)
	local bubble = self.bubbles[p]

	if bubble then
		bubble.root:Destroy()
		self.bubbles[p] = nil
	end
end

function ChatBubbles:destroy()
	for k in self.bubbles do
		self:remove(k)
	end
end

return ChatBubbles