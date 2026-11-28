local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Emotes = require(ReplicatedStorage.Shared.Defs.Emotes)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Style = require(script.Parent.Parent.UI.Style)

local b = Enum.KeyCode.B
local v = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.KeypadOne] = 1,
	[Enum.KeyCode.KeypadTwo] = 2,
	[Enum.KeyCode.KeypadThree] = 3,
	[Enum.KeyCode.KeypadFour] = 4,
	[Enum.KeyCode.KeypadFive] = 5,
	[Enum.KeyCode.KeypadSix] = 6,
	[Enum.KeyCode.KeypadSeven] = 7,
	[Enum.KeyCode.KeypadEight] = 8
}

local inset = Style.color.inset
local header = Style.color.header

local color = Color3.fromRGB(230, 230, 230)
local color2 = Color3.new(1, 1, 1)

local EmotePicker = {}
EmotePicker.__index = EmotePicker

function EmotePicker.new(p, actions)
	local object = setmetatable({}, EmotePicker)
	object.actions = actions
	object.anchor = actions.anchor
	object.connections = p.connections
	object.isOpen = false
	object.hovered = nil
	object.holdStart = nil
	object.tiles = {}

	local v2 = math.ceil(#Emotes.list / 4)

	local v3 = v2 * 84 + 48 + (v2 - 1) * 8

	object.gui = Create("ScreenGui", {
		Name = "EmotePicker",
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 14,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	object.panel = Kit.panel({
		Name = "Panel",
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(380, v3),
		Visible = false,
		Active = true,
		Parent = object.gui
	})

	object.scale = Create("UIScale", { Parent = object.panel })

	Kit.label({
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -20, 0, 24),
		FontFace = Style.font.heavy,
		Text = "Emotes",
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = object.panel
	})

	for k, item in Emotes.list do
		object.tiles[k] = object:createTile(k, item)
	end

	Gamepad.register(object.panel, {
		priority = 12,
		back = function()
			object:close()
		end
	})

	table.insert(object.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		local userInputType = input.UserInputType

		if
			object.isOpen
			and (userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch)
		then
			local vector2 = Vector2.new(input.Position.X, input.Position.Y)

			if not (object:contains(object.panel, vector2) or object:contains(object.anchor, vector2)) then
				object:close()
			end
		else
			if gameProcessed then
				return
			end

			if input.KeyCode == b then
				if object.isOpen then
					object:close()
				elseif object.actions.canOpen() then
					object:show()
					object.holdStart = os.clock()
				end
			else
				if object.isOpen and v[input.KeyCode] then
					object:choose(v[input.KeyCode])
					return
				end

				local v4 = v[input.KeyCode]
					and object.actions.canOpen()
					and not UserInputService:GetFocusedTextBox()
					and Emotes.list[v[input.KeyCode]]

				if v4 then
					object.actions.play(v4.id)
				end
			end
		end
	end))

	table.insert(object.connections, UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode ~= b or not object.holdStart then
			return
		end

		local v4 = os.clock() - object.holdStart
		object.holdStart = nil

		if v4 >= 0.3 and object.isOpen then
			if object.hovered then
				object:choose(object.hovered)
			else
				object:close()
			end
		end
	end))

	return object
end

function EmotePicker:createTile(hovered: number, data)
	local v2 = (hovered - 1) % 4
	local v3 = math.floor((hovered - 1) / 4)
	local v4 = PixelUi.on()

	local v5 = not v4
		and {
			Create("UICorner", { CornerRadius = Style.radius.medium }),
			Create("UIStroke", {
				Color = Style.color.panelEdge,
				Thickness = 2,
				Transparency = 0.2,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			})
		}
		or nil

	local v6 = Create("TextButton", {
		Name = data.id,
		Position = UDim2.fromOffset(v2 * 92 + 10, v3 * 92 + 38),
		Size = UDim2.fromOffset(84, 84),
		BackgroundColor3 = inset,
		BackgroundTransparency = v4 and 1 or 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		SelectionOrder = hovered == 1 and -1 or hovered,
		Parent = self.panel
	}, v5)
	local v7

	if v4 then
		v7 = PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color,
			ZIndex = 0,
			Parent = v6
		})
	else
		v7 = nil
	end

	local icon = Kit.icon(data.icon, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 7),
		Size = UDim2.fromOffset(46, 46),
		ImageColor3 = data.color,
		Parent = v6
	})

	local iconScale = Create("UIScale", { Parent = icon })
	Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -5),
		Size = UDim2.new(1, -8, 0, 20),
		FontFace = Style.font.heavy,
		Text = data.name,
		TextSize = 15,
		Fit = 11,
		Parent = v6
	})

	local keyBadge = Kit.keyBadge
	local v8 = tostring(hovered)
	local v9 = { Position = UDim2.fromOffset(4, 4), Size = 0, TextSize = 0, Parent = 0 }
	local size

	if v4 then
		size = UDim2.fromOffset(26, 26)
	else
		size = UDim2.fromOffset(18, 18)
	end

	v9.Size = size
	v9.TextSize = v4 and 20 or 12
	v9.Parent = v6
	local tile = {
		button = v6,
		icon = icon,
		iconScale = iconScale,
		badge = keyBadge(v8, v9),
		lit = false
	}
	local function light(lit: boolean)
		if lit == tile.lit then
			return
		end

		tile.lit = lit

		if v7 then
			local v10 = v7
			local imageColor = if lit then color2 else color
			v10.ImageColor3 = imageColor
		else
			local backgroundColor = if lit then header else inset
			v6.BackgroundColor3 = backgroundColor
		end

		Kit.tween(iconScale, 0.14, {
			Scale = lit and 1.16 or 1
		}, Enum.EasingStyle.Back)

		if lit then
			self.hovered = hovered
		elseif self.hovered == hovered then
			self.hovered = nil
		end
	end
	v6.MouseEnter:Connect(function()
		light(true)
	end)
	v6.MouseLeave:Connect(function()
		light(false)
	end)
	v6.SelectionGained:Connect(function()
		light(true)
	end)
	v6.SelectionLost:Connect(function()
		light(false)
	end)
	v6.Activated:Connect(function()
		self:choose(hovered)
	end)
	tile.light = light
	return tile
end

function EmotePicker:contains(data, vector2: Vector2): boolean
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

function EmotePicker:place()
	local anchor = self.anchor
	local v2 = math.max(anchor.AbsoluteSize.X, 1) / 84
	local v3 = anchor.AbsolutePosition - self.gui.AbsolutePosition
	self.panel.Position = UDim2.fromOffset(v3.X + anchor.AbsoluteSize.X, v3.Y - v2 * 10)
	return v2
end

function EmotePicker:show()
	if self.isOpen then
		return
	end

	self.isOpen = true
	self.hovered = nil
	local visible = InputMode.get() == "mouse"

	for _, tile in self.tiles do
		tile.light(false)
		tile.badge.Visible = visible
	end

	local place = self:place()
	self.panel.Visible = true
	self.scale.Scale = place * 0.85
	Kit.tween(self.scale, 0.16, { Scale = place }, Enum.EasingStyle.Back)
	Sounds.play("UIOpen")
end

function EmotePicker:close()
	if not self.isOpen then
		return
	end

	self.isOpen = false
	self.holdStart = nil
	self.hovered = nil
	self.panel.Visible = false
end

function EmotePicker:toggle()
	if self.isOpen then
		self:close()
	else
		self:show()
	end
end

function EmotePicker:choose(p: number)
	local item = Emotes.list[p]

	if not (item and self.isOpen) then
		return
	end

	self:close()

	if self.actions.play(item.id) then
		Sounds.play("UIClick")
	end
end

function EmotePicker.destroy(p)
	p.gui:Destroy()
end

return EmotePicker