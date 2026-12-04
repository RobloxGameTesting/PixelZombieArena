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

local touch = Kit.isTouch()
local textSize = touch and 24 or 15
local v2 = touch and 26 or 20
local v3 = { 5, -5, 4, -3, 0 }

local idSet = {}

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
	object.got = nil

	local v4 = math.ceil(#Emotes.list / 4)

	local v5 = v4 * 84 + 48 + (v4 - 1) * 8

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
		Size = UDim2.fromOffset(380, v5),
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
			elseif object.isOpen and v[input.KeyCode] then
				object:choose(v[input.KeyCode])
			elseif v[input.KeyCode] and object.actions.canOpen() and not UserInputService:GetFocusedTextBox() then
				local item = Emotes.list[v[input.KeyCode]]

				if item and object:isLocked(item) then
					object:deny(item)
				elseif item then
					object.actions.play(item.id)
				end
			end
		end
	end))

	table.insert(object.connections, UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode ~= b or not object.holdStart then
			return
		end

		local v6 = os.clock() - object.holdStart
		object.holdStart = nil

		if v6 >= 0.3 and object.isOpen then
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
	local v4 = (hovered - 1) % 4
	local v5 = math.floor((hovered - 1) / 4)
	local v6 = PixelUi.on()

	local v7 = not v6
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

	local v8 = Create("TextButton", {
		Name = data.id,
		Position = UDim2.fromOffset(v4 * 92 + 10, v5 * 92 + 38),
		Size = UDim2.fromOffset(84, 84),
		BackgroundColor3 = inset,
		BackgroundTransparency = v6 and 1 or 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		SelectionOrder = hovered == 1 and -1 or hovered,
		Parent = self.panel
	}, v7)
	local v9

	if v6 then
		v9 = PixelUi.image("ui_card", {
			Size = UDim2.fromScale(1, 1),
			ImageColor3 = color,
			ZIndex = 0,
			Parent = v8
		})
	else
		v9 = nil
	end

	local icon = Kit.icon
	local v10 = not Kit.hasIcon(data.icon) and "thumbUp" or data.icon
	local v11 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 7),
		Size = UDim2.fromOffset(46, 46),
		ImageColor3 = 0,
		Parent = 0
	}
	local imageColor

	if v6 or not Kit.hasIcon(data.icon) then
		imageColor = Color3.new(1, 1, 1)
	else
		imageColor = data.color
	end

	v11.ImageColor3 = imageColor
	v11.Parent = v8
	local v12 = icon(v10, v11)

	local iconScale = Create("UIScale", { Parent = v12 })
	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -5),
		Size = UDim2.new(1, -8, 0, 20),
		FontFace = Style.font.heavy,
		Text = data.name,
		TextSize = 15,
		Fit = 11,
		Parent = v8
	})

	local keyBadge = Kit.keyBadge
	local v13 = tostring(hovered)
	local v14 = { Position = UDim2.fromOffset(4, 4), Size = 0, TextSize = 0, Parent = 0 }
	local size

	if v6 then
		size = UDim2.fromOffset(26, 26)
	else
		size = UDim2.fromOffset(18, 18)
	end

	v14.Size = size
	v14.TextSize = v6 and 20 or 12
	v14.Parent = v8
	local tile = {
		button = v8,
		icon = v12,
		iconScale = iconScale,
		badge = keyBadge(v13, v14),
		name = label,
		lit = false
	}
	tile.home = v8.Position

	if data.thumbs then
		tile.lock = Kit.icon("lock", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 30),
			Size = UDim2.fromOffset(26, 26),
			ZIndex = 3,
			Visible = false,
			Parent = v8
		})

		tile.progress = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -5),
			Size = UDim2.new(1, -8, 0, v2),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = v8
		}, { Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })

		Kit.icon("thumbUp", {
			Size = UDim2.fromOffset(textSize + 3, textSize + 3),
			LayoutOrder = 1,
			Parent = tile.progress
		})

		tile.progressText = Kit.label({
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = Style.font.heavy,
			Text = "",
			TextSize = textSize,
			LayoutOrder = 2,
			Parent = tile.progress
		})
	end

	local function light(lit: boolean)
		if lit == tile.lit then
			return
		end

		tile.lit = lit

		if v9 then
			local v15 = v9
			local imageColor2 = if lit then color2 else color
			v15.ImageColor3 = imageColor2
		else
			local backgroundColor = if lit then header else inset
			v8.BackgroundColor3 = backgroundColor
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
	v8.MouseEnter:Connect(function()
		light(true)
	end)
	v8.MouseLeave:Connect(function()
		light(false)
	end)
	v8.SelectionGained:Connect(function()
		light(true)
	end)
	v8.SelectionLost:Connect(function()
		light(false)
	end)
	v8.Activated:Connect(function()
		self:choose(hovered)
	end)
	tile.light = light
	return tile
end

function EmotePicker:isLocked(p): boolean
	return p.thumbs ~= nil and (self.got or 0) < p.thumbs
end

function EmotePicker:setThumbs(p)
	local got = typeof(p) == "table" and tonumber(p.got) or 0
	local got2 = self.got
	self.got = got

	for k, item in Emotes.list do
		local tile = self.tiles[k]

		if not item.thumbs then
			continue
		end

		if got2 and got2 < item.thumbs and item.thumbs <= got then
			idSet[item.id] = true
			task.delay(3, function()
				if self.gui.Parent then
					self.actions.notify(string.format("New emote: %s!", item.name), true)
				end
			end)
		end

		local locked = self:isLocked(item)
		tile.icon.ImageTransparency = locked and 0.6 or 0
		local lock = tile.lock
		local progress = tile.progress
		local name = tile.name
		lock.Visible = locked
		progress.Visible = locked
		name.Visible = not locked
		tile.progressText.Text = `{math.min(got, item.thumbs)}/{item.thumbs}`
	end

	self:paintDots()
end

function EmotePicker:paintDots()
	Kit.redDot(self.anchor, next(idSet) ~= nil, 22)

	for k, item in Emotes.list do
		Kit.redDot(self.tiles[k].button, idSet[item.id] == true)
	end
end

function EmotePicker:deny(p)
	local v4 = math.min(self.got or 0, p.thumbs)
	self.actions.notify(string.format("Get %d thumbs up from other players! (%d/%d)", p.thumbs, v4, p.thumbs), false)
	Sounds.play("Denied")
	local tile = self.tiles[p.index]

	if self.isOpen and not tile.shaking then
		tile.shaking = true
		task.spawn(function()
			for _, v5 in v3 do
				tile.button.Position = tile.home + UDim2.fromOffset(v5, 0)
				task.wait(0.045)
			end

			tile.button.Position = tile.home
			tile.shaking = false
		end)
	end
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
	local v4 = math.max(anchor.AbsoluteSize.X, 1) / 84
	local v5 = anchor.AbsolutePosition - self.gui.AbsolutePosition
	self.panel.Position = UDim2.fromOffset(v5.X + anchor.AbsoluteSize.X, v5.Y - v4 * 10)
	return v4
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

	if next(idSet) then
		table.clear(idSet)
		self:paintDots()
	end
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

	if self:isLocked(item) then
		self:deny(item)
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