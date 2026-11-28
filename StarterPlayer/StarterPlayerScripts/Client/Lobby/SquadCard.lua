local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local Style = require(script.Parent.Parent.UI.Style)

local font = Style.font
local color = Color3.fromRGB(255, 208, 84)

local v = Enum.ContextActionPriority.High.Value + 20

local SquadCard = {}
SquadCard.__index = SquadCard

function SquadCard.new(parent)
	local object = setmetatable({}, SquadCard)
	local touch = Kit.isTouch()
	object.request = Net.get("Request")
	local vector2

	if touch then
		vector2 = Vector2.new(700, 168)
	else
		vector2 = Vector2.new(580, 136)
	end

	local v2 = touch and 120 or 96
	local panel = Kit.panel({
		Name = "SquadCard",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, touch and 84 or 72),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 0.02,
		Visible = false,
		Active = true,
		ZIndex = 20,
		Parent = parent
	})

	Create("UIStroke", {
		Color = color,
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = panel
	})
	object.card = panel
	object.scale = Create("UIScale", { Parent = panel })

	object.head = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, -4),
		Size = UDim2.fromOffset(v2, v2),
		BackgroundColor3 = Color3.fromRGB(46, 52, 78),
		Image = "",
		ZIndex = 21,
		Parent = panel
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }), Create("UIStroke", {
			Color = color,
			Thickness = 3
		}) })

	local v3 = v2 + 14 + 16
	object.text = Kit.label({
		AutoLocalize = false,
		Position = UDim2.fromOffset(v3, 10),
		Size = UDim2.new(1, -v3 - 14, 0, touch and 46 or 38),
		FontFace = font.heavy,
		Text = "",
		TextSize = touch and 32 or 26,
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = 2,
		Fit = touch and 24 or 18,
		ZIndex = 21,
		Parent = panel
	})

	local parent2 = Create("Frame", {
		Position = UDim2.new(0, v3, 1, touch and -86 or -70),
		Size = UDim2.fromOffset(0, touch and 66 or 52),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 21,
		Parent = panel
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.yes = Kit.button({
		Size = UDim2.fromOffset(touch and 230 or 190, touch and 66 or 52),
		Kind = "primary",
		Text = "Join",
		Icon = "party",
		TextSize = touch and 32 or 24,
		LayoutOrder = 1,
		OnClick = function()
			object:choose(true)
		end,
		Parent = parent2
	})

	object.no = Kit.button({
		Size = UDim2.fromOffset(touch and 190 or 150, touch and 66 or 52),
		Kind = "secondary",
		Text = "Later",
		TextSize = touch and 30 or 22,
		LayoutOrder = 2,
		OnClick = function()
			object:choose(false)
		end,
		Parent = parent2
	})

	object.yes.face.SelectionOrder = -1

	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = Color3.fromRGB(20, 18, 30),
		BorderSizePixel = 0,
		ZIndex = 21,
		Parent = panel
	})

	object.timeBar = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 22,
		Parent = parent3
	})

	Kit.keyBadge(nil, {
		Position = UDim2.fromOffset(-10, -10),
		Size = UDim2.fromOffset(touch and 34 or 30, touch and 34 or 30),
		TextSize = 16,
		ZIndex = 25,
		Parent = object.yes.root
	}, Enum.KeyCode.ButtonY, true)

	object.menuOpened = GuiService.MenuOpened:Connect(function()
		if object.card.Visible then
			object:choose(false)
		end
	end)
	panel.Destroying:Connect(function()
		object.menuOpened:Disconnect()
		ContextActionService:UnbindAction("SquadCardPad")
	end)
	return object
end

function SquadCard:show(kind: string, p)
	self.kind = kind
	self.data = p
	self.text.Text = `{p.name or "A friend"} wants to squad up!`
	local from = tonumber(p.from)
	self.head.Image = not from and "" or `rbxthumb://type=AvatarHeadShot&id={from}&w=150&h=150`
	self.yes.setText("Join")
	self.no.setText("Later")
	self.untilTime = workspace:GetServerTimeNow() + 20
	local v2 = not self.card.Visible
	self.card.Visible = true
	self:bindPad(true)

	if v2 then
		self.scale.Scale = 0.6
		Kit.tween(self.scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		Sounds.play("UIOpen", 0.6)
	end
end

function SquadCard:bindPad(flag: boolean)
	if flag then
		ContextActionService:BindActionAtPriority("SquadCardPad", function(_, p, p2)
			if p ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Sink
			end

			Sounds.play("UIClick")
			self:choose(p2.KeyCode == Enum.KeyCode.ButtonY)
			return Enum.ContextActionResult.Sink
		end, false, v, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonB)
	else
		ContextActionService:UnbindAction("SquadCardPad")
	end
end

function SquadCard:hide()
	self.card.Visible = false
	self:bindPad(false)
	self.kind = nil
	self.data = nil
end

function SquadCard:choose(flag: boolean)
	local kind = self.kind
	local data = self.data

	if not kind then
		return
	end

	self:hide()

	if kind == "ask" and flag and data and data.from then
		self.request:FireServer("FriendJoin", data.from)
	end
end

function SquadCard:update()
	if not (self.card.Visible and self.untilTime) then
		return
	end

	local v2 = self.untilTime - workspace:GetServerTimeNow()

	if v2 <= 0 then
		self:hide()
		return
	end

	local v3 = math.clamp(v2 / 20, 0, 1)

	if math.abs(self.timeBar.Size.X.Scale - v3) > 0.004 then
		self.timeBar.Size = UDim2.fromScale(v3, 1)
	end
end

return SquadCard