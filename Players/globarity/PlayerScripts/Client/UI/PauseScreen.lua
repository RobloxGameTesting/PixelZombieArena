local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Create = require(script.Parent.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Kit)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Style)

local color = Style.color
local font = Style.font

local color2 = Color3.fromRGB(8, 10, 20)

local _ = { desktop = 882, touch = 695 }

local PauseScreen = {}
PauseScreen.__index = PauseScreen

function PauseScreen.new(options)
	local object = setmetatable({}, PauseScreen)
	object.options = options or {}
	object.connections = {}
	local touch = Kit.isTouch()
	object.touch = touch
	object.gui = Create("ScreenGui", {
		Name = "PauseScreen",
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 10,
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	object.dim = Create("TextButton", {
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color2,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Active = true,
		Selectable = false,
		Parent = object.gui
	})

	object.box = Create("Frame", {
		Name = "Box",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = object.gui
	})

	object.scales = {}
	local function holder(parent, p: number, p2: number, p3: number)
		local parent2 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, p),
			Size = UDim2.fromOffset(p2, p3),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = parent
		})

		table.insert(object.scales, Create("UIScale", { Parent = parent2 }))
		return parent2
	end

	Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "PAUSED",
		TextSize = 96,
		Fit = 40,
		Outline = 4,
		ZIndex = 3,
		Parent = holder(object.box, touch and 0.37 or 0.28, 720, 140)
	})

	local parent = holder(object.box, touch and 0.68 or 0.72, 340, 110)
	local vector2

	if touch then
		vector2 = Vector2.new(340, 104)
	else
		vector2 = Vector2.new(300, 88)
	end

	object.resumeButton = Kit.button({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		Kind = "primary",
		Text = "Resume",
		TextSize = touch and 42 or 36,
		ZIndex = 3,
		OnClick = function()
			object:resume()
		end,
		Parent = parent
	})

	object.resumeButton.face.SelectionOrder = -5

	if not touch then
		Kit.keyBadge("P", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, -vector2.X / 2 + 4, 0.5, -vector2.Y / 2 + 4),
			Size = UDim2.fromOffset(34, 34),
			TextSize = 18,
			ZIndex = 8,
			Parent = parent
		}, InputMode.PAD.players)
	end

	object.awayText = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.bold,
		Text = "Gone for 17 min? You'll go back to camp with your rewards.",
		TextSize = touch and 22 or 20,
		Fit = touch and 18 or 15,
		Outline = 2,
		TextColor3 = color.text,
		ZIndex = 3,
		Parent = holder(object.box, touch and 0.875 or 0.8, 900, 40)
	})

	object.countHolder = holder(object.gui, 0.5, 400, 320)
	object.countHolder.Visible = false
	object.countPop = Create("UIScale", {})
	object.countText = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		FontFace = font.display,
		Text = "3",
		TextSize = 100,
		TextColor3 = color.accent,
		Outline = 4,
		ZIndex = 4,
		Parent = object.countHolder
	})

	object.countPop.Parent = object.countText
	object:layout()
	table.insert(object.connections, object.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		object:layout()
	end))

	table.insert(object.connections, RunService.RenderStepped:Connect(function()
		object:update()
	end))

	object.unregisterPad = Gamepad.register(object.box, {
		priority = 9,
		back = function()
			object:resume()
		end,
		when = function(): boolean
			return object.state == "paused"
		end
	})

	return object
end

function PauseScreen:layout()
	local y = self.gui.AbsoluteSize.Y

	if y <= 0 then
		return
	end

	local scale2 = math.clamp(y / (self.touch and 695 or 882), 0.45, 1.6)

	for _, scale in self.scales do
		scale.Scale = scale2
	end
end

function PauseScreen:resume()
	if self.state ~= "paused" then
		return
	end

	if self.options.onResume then
		self.options.onResume()
	end
end

function PauseScreen:show()
	if self.state == "paused" then
		return
	end

	self.state = "paused"
	self.dim.Visible = true
	self.box.Visible = true
	self.countHolder.Visible = false
	self.gui.Enabled = true
	Sounds.play("UIOpen")
end

function PauseScreen:count(p: number)
	if self.state ~= "count" then
		Sounds.play("UIClose")
	end

	self.state = "count"
	self.countEnd = os.clock() + math.max(0, p)
	self.countShown = nil
	self.dim.Visible = false
	self.box.Visible = false
	self.countHolder.Visible = true
	self.gui.Enabled = true
	self:update()
end

function PauseScreen:hide()
	self.state = nil
	self.gui.Enabled = false
	self.countHolder.Visible = false
end

function PauseScreen:setAway(p: number?)
	local awayEnd

	if p then
		awayEnd = os.clock() + p
	end

	self.awayEnd = awayEnd
	self.awayText.Visible = p ~= nil
	self.awayShown = nil
	self:updateAway()
end

function PauseScreen:updateAway()
	if not self.awayEnd then
		return
	end

	local v = math.max(0, (math.ceil(self.awayEnd - os.clock())))
	local awayShown = not (v <= 60) and -1 or v

	if awayShown == self.awayShown then
		return
	end

	self.awayShown = awayShown

	if awayShown < 0 then
		self.awayText.Text = "Gone for 17 min? You'll go back to camp with your rewards."
		self.awayText.TextColor3 = color.text
	else
		self.awayText.Text = string.format("Back to camp in %d:%02d", awayShown // 60, awayShown % 60)
		local awayText = self.awayText
		local textColor

		if awayShown <= 10 then
			textColor = color.deny
		else
			textColor = color.accent
		end

		awayText.TextColor3 = textColor

		if awayShown <= 10 and awayShown > 0 then
			Sounds.play("Ping")
		end
	end
end

function PauseScreen.isOpen(p): boolean
	return p.state ~= nil
end

function PauseScreen:update()
	if self.state == "paused" then
		self:updateAway()
		return
	end

	if self.state ~= "count" then
		return
	end

	local now = os.clock()
	local countShown = math.max(1, (math.ceil(self.countEnd - now - 0.001)))

	if countShown ~= self.countShown then
		self.countShown = countShown
		self.countPopAt = now
		self.countText.Text = tostring(countShown)
		Sounds.play("Ping")
	end

	local v = math.clamp((now - (self.countPopAt or now)) / 0.18, 0, 1)
	local v2 = (1 - v) * 0.35 * (1 - v) + 1
	self.countPop.Scale = v2 * 2
end

function PauseScreen:destroy()
	for _, connection in self.connections do
		connection:Disconnect()
	end

	table.clear(self.connections)
	self.unregisterPad()
	self.gui:Destroy()
	self.state = nil
end

return PauseScreen