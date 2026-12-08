local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Pool = require(script.Parent.Parent.Util.Pool)
local Style = require(script.Parent.Parent.UI.Style)
local TouchTap = require(script.Parent.Parent.UI.TouchTap)

local set = { [Enum.UserInputState.End] = true, [Enum.UserInputState.Cancel] = true }

local lerped = Style.color.danger:Lerp(Color3.new(1, 1, 1), 0.55)

local _ = { size = 120, offsetX = -170, offsetY = -70, hitScale = 1.2 }

local _ = { height = 2, transparency = 0.35 }

local v = {
	{ Enum.KeyCode.W, 0, -1 },
	{ Enum.KeyCode.Up, 0, -1 },
	{ Enum.KeyCode.S, 0, 1 },
	{ Enum.KeyCode.Down, 0, 1 },
	{ Enum.KeyCode.A, -1, 0 },
	{ Enum.KeyCode.Left, -1, 0 },
	{ Enum.KeyCode.D, 1, 0 },
	{ Enum.KeyCode.Right, 1, 0 }
}

local Controls = {}
Controls.__index = Controls

local function pixelSize(p: string, p2: number) -- 5 equivalent calls inferred from this helper
	local size, v2 = PixelUi.size(p)
	return UDim2.fromOffset(size * p2, v2 * p2)
end

local function createStick(gui, imageColor: Color3)
	if PixelUi.on() then
		local v2 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(120, 120),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = gui
		})

		PixelUi.image("ui_stick_base", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = pixelSize("ui_stick_base", 4), -- inferred equivalent call
			ImageTransparency = 0.2,
			ZIndex = 1,
			Parent = v2
		})

		local knob = PixelUi.image("ui_stick_knob", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = pixelSize("ui_stick_knob", 4), -- inferred equivalent call
			ImageColor3 = imageColor,
			ImageTransparency = 0.1,
			ZIndex = 2,
			Parent = v2
		})

		return {
			input = nil,
			origin = Vector2.zero,
			delta = Vector2.zero,
			base = v2,
			knob = knob
		}
	else
		local v2 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(120, 120),
			BackgroundColor3 = Style.color.overlay,
			BackgroundTransparency = 0.7,
			Visible = false,
			Parent = gui
		}, {
			Create("UICorner", { CornerRadius = Style.radius.round }),
			Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 3, Transparency = 0.45 })
		})

		local knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(54, 54),
			BackgroundColor3 = imageColor,
			BackgroundTransparency = 0.1,
			Parent = v2
		}, {
			Create("UICorner", { CornerRadius = Style.radius.round }),
			Create("UIStroke", { Color = Style.color.panelEdge, Thickness = 2, Transparency = 0.3 }),
			Create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 200))
			})
		})

		return {
			input = nil,
			origin = Vector2.zero,
			delta = Vector2.zero,
			base = v2,
			knob = knob
		}
	end
end

function Controls.new(gui, connections, p)
	local object = setmetatable({}, Controls)
	object.gui = gui
	object.moveOnly = p ~= nil and p.moveOnly == true
	object.moveStick = createStick(gui, Color3.new(1, 1, 1))
	object.fire = nil
	object.dash = nil
	object.onDash = nil
	object.mouseFiring = false
	object.devTouch = RunService:IsStudio() and Players.LocalPlayer:GetAttribute("DevTouch") == true
	object.usingTouch = Kit.isTouch()

	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		object:onInputBegan(input, gameProcessed)
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		object:onInputChanged(input)
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		object:onInputEnded(input)
	end))

	table.insert(connections, GuiService.MenuOpened:Connect(function()
		object:release()
	end))

	table.insert(connections, UserInputService.WindowFocusReleased:Connect(function()
		object:release()
	end))

	return object
end

function Controls:createFireButton(parent)
	if self.moveOnly or not self.usingTouch or self.fire then
		return
	end

	local v2 = PixelUi.on()
	local ring = nil
	local size

	if v2 then
		size = PixelUi.size("ui_circle") * 7
	else
		size = Kit.ACTION_SIZE
	end

	local v3

	if v2 then
		v3 = Create("Frame", {
			Name = "FireButton",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -186, 1, -16),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Parent = parent
		})

		ring = PixelUi.image("ui_circle", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = pixelSize("ui_circle", 7), -- inferred equivalent call
			ImageTransparency = 0.4,
			ZIndex = 0,
			Parent = v3
		})
	else
		v3 = Kit.actionCircle("Frame", {
			Name = "FireButton",
			BackgroundTransparency = 0.62,
			Parent = parent
		})
	end

	local icon = Kit.icon("uiFire", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.46, 0.46),
		ImageTransparency = 0.12,
		Parent = v3
	})
	local knob

	if v2 then
		knob = PixelUi.image("ui_stick_knob", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = pixelSize("ui_stick_knob", 4), -- inferred equivalent call
			ImageTransparency = 0.3,
			ZIndex = 2,
			Visible = false,
			Parent = v3
		})
	else
		knob = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(78, 78),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.72,
			Visible = false,
			Parent = v3
		}, {
			Create("UICorner", { CornerRadius = Style.radius.round }),
			Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.35 })
		})
	end

	self.fire = {
		base = v3,
		ring = ring,
		stroke = v3:FindFirstChildOfClass("UIStroke"),
		glyph = icon,
		knob = knob,
		size = size,
		right = v2 and 186 or Kit.ACTION_RIGHT,
		bottom = v2 and 16 or Kit.ACTION_BOTTOM,
		lifted = false,
		input = nil,
		origin = Vector2.zero,
		radius = 1,
		delta = Vector2.zero,
		manual = false
	}
end

function Controls:createDashButton(parent, p)
	local fire = self.fire or p

	if not self.usingTouch or self.dash or not fire then
		return
	end

	local pixel = PixelUi.on()

	local v2 = not pixel and 1 or math.max(1, (math.round(120 / PixelUi.size("ui_circle"))))
	local size = not pixel and 120 or PixelUi.size("ui_circle") * v2
	local v3 = Create("Frame", {
		Name = "DashButton",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -(fire.right + fire.size / 2) + -170, 1, -(fire.bottom + fire.size / 2) + -70),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent
	})

	local scale = Create("UIScale", { Parent = v3 })

	local function circle(state)
		state.AnchorPoint = Vector2.new(0.5, 0)
		state.Position = UDim2.fromScale(0.5, 0)

		if pixel then
			state.Size = pixelSize("ui_circle", v2) -- inferred equivalent call
			state.ImageColor3 = state.BackgroundColor3
			state.ImageTransparency = state.BackgroundTransparency
			state.BackgroundColor3 = nil
			state.BackgroundTransparency = nil
			return PixelUi.image("ui_circle", state)
		end

		state.Size = UDim2.fromOffset(size, size)
		state.BorderSizePixel = 0
		return Create("Frame", state, { Create("UICorner", { CornerRadius = Style.radius.round }) })
	end

	local backgroundColor

	if pixel then
		backgroundColor = Color3.new(1, 1, 1)
	else
		backgroundColor = Style.color.overlay
	end

	local v4 = circle({
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = pixel and 0.4 or 0.62,
		ZIndex = 0,
		Parent = v3
	})

	if not pixel then
		Create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			Transparency = 0.6,
			Parent = v4
		})
	end

	Kit.icon(Kit.hasIcon("uiDash") and "uiDash" or "skip", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.5, 0.5),
		ImageTransparency = 0.12,
		ZIndex = 1,
		Parent = v3
	})

	local v5 = Create("Frame", {
		Name = "Cooldown",
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
		Visible = false,
		Parent = v3
	})

	circle({
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.35,
		ZIndex = 2,
		Parent = v5
	})
	self.dash = {
		base = v3,
		scale = scale,
		ring = v4,
		cover = v5,
		edge = Create("Frame", {
			Name = "Edge",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = v5
		}),
		pop = circle({
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = v3
		}),
		pixel = pixel,
		size = size,
		ringTransparency = pixel and 0.4 or 0.62,
		placed = nil,
		shown = 1,
		usable = true,
		popUntil = nil
	}
end

function Controls.fireSlot(_)
	if PixelUi.on() then
		return {
			right = 186,
			bottom = 16,
			size = PixelUi.size("ui_circle") * 7
		}
	end

	return { right = Kit.ACTION_RIGHT, bottom = Kit.ACTION_BOTTOM, size = Kit.ACTION_SIZE }
end

function Controls.placeFire(p, right: number, bottom: number, lifted: boolean)
	local fire = p.fire

	if not fire or fire.right == right and fire.bottom == bottom then
		return
	end

	fire.right = right
	fire.bottom = bottom
	fire.lifted = lifted
	fire.base.Position = UDim2.new(1, -right, 1, -bottom)
end

function Controls.placeDash(p, data, p2: string, flag: boolean)
	local dash = p.dash

	if not dash then
		return
	end

	local v2 = -(data.right + data.size / 2)
	local v3 = -(data.bottom + data.size / 2)

	if p2 == "beside" then
		v2 += -170
		v3 += -70
	elseif p2 == "above" then
		v3 -= data.size / 2 + 16 + dash.size / 2
	end

	local formatted = `{v2},{v3},{flag}`

	if formatted == dash.placed then
		return
	end

	dash.placed = formatted
	dash.base.Position = UDim2.new(1, v2, 1, v3)
	local v4

	if flag then
		v4 = dash.pixel and 0.1 or 0.35
	else
		v4 = dash.pixel and 0.4 or 0.62
	end

	if v4 ~= dash.ringTransparency then
		dash.ringTransparency = v4

		if dash.usable then
			if dash.pixel then
				dash.ring.ImageTransparency = v4
			else
				dash.ring.BackgroundTransparency = v4
			end
		end
	end
end

function Controls.setDash(p, p2: number, flag: boolean)
	local dash = p.dash

	if not dash then
		return
	end

	local shown = not flag and 0 or math.floor(p2 * 40) / 40

	if shown ~= dash.shown then
		if shown >= 1 then
			dash.popUntil = os.clock() + 0.25
			dash.scale.Scale = 1.15
			Kit.tween(dash.scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end

		dash.shown = shown
		dash.cover.Size = UDim2.fromScale(1, 1 - shown)
		dash.cover.Visible = shown < 1
	end

	if flag ~= dash.usable then
		dash.usable = flag
		local v2 = not flag and 0.75 or dash.ringTransparency

		if dash.pixel then
			dash.ring.ImageTransparency = v2
		else
			dash.ring.BackgroundTransparency = v2
		end

		dash.edge.Visible = flag
	end

	if dash.popUntil then
		local v2 = dash.popUntil - os.clock()
		local v3 = not (v2 > 0) and 1 or 0.35 + 0.65 * (1 - v2 / 0.25)

		if dash.pixel then
			dash.pop.ImageTransparency = v3
		else
			dash.pop.BackgroundTransparency = v3
		end

		if v2 <= 0 then
			dash.popUntil = nil
		end
	end
end

function Controls:hitsDashButton(vector2: Vector2): boolean
	local dash = self.dash

	if not (dash and dash.base.Visible) then
		return false
	end

	local absoluteSize = dash.base.AbsoluteSize
	local v2 = (vector2 - (dash.base.AbsolutePosition + absoluteSize / 2)).Magnitude / math.max(1, absoluteSize.X / 2)

	if v2 > 1.2 then
		return false
	end

	local fire = self.fire

	if fire and fire.base.Visible then
		local absoluteSize2 = fire.base.AbsoluteSize
		return v2 <= (vector2 - (fire.base.AbsolutePosition + absoluteSize2 / 2)).Magnitude / math.max(1, absoluteSize2.X / 2)
	end

	return true
end

local function startStick(moveStick, input, origin: Vector2)
	moveStick.input = input
	moveStick.origin = origin
	moveStick.delta = Vector2.zero
	Pool.show(moveStick.base)
	moveStick.base.Position = UDim2.fromOffset(origin.X, origin.Y)
	moveStick.knob.Position = UDim2.fromScale(0.5, 0.5)
end

local function moveStick(moveStick2, vector2: Vector2)
	local delta = vector2 - moveStick2.origin

	if delta.Magnitude > 60 then
		moveStick2.origin = vector2 - delta.Unit * 60
		delta = vector2 - moveStick2.origin
		moveStick2.base.Position = UDim2.fromOffset(moveStick2.origin.X, moveStick2.origin.Y)
	end

	moveStick2.knob.Position = UDim2.new(0.5, delta.X, 0.5, delta.Y)
	moveStick2.delta = delta
end

local function releaseStick(moveStick2) -- 2 equivalent calls inferred from this helper
	moveStick2.input = nil
	moveStick2.delta = Vector2.zero
	Pool.hide(moveStick2.base)
end

function Controls:hitsFireButton(vector2: Vector2): boolean
	local fire = self.fire

	if not (fire and fire.base.Visible) then
		return false
	end

	local absoluteSize = fire.base.AbsoluteSize

	if (vector2 - (fire.base.AbsolutePosition + absoluteSize / 2)).Magnitude > absoluteSize.X / 2 * 1.25 then
		return false
	end

	fire.radius = math.max(1, absoluteSize.X / 2)
	return true
end

function Controls:moveFire(vector2: Vector2)
	local fire = self.fire
	local delta = vector2 - fire.origin

	if delta.Magnitude > fire.radius then
		delta = delta.Unit * fire.radius
	end

	fire.delta = delta

	local v2 = delta.Magnitude / fire.radius

	if v2 > 0.51 then
		fire.manual = true
	elseif v2 < 0.28 then
		fire.manual = false
	end

	local v3 = fire.size / 2 / fire.radius
	fire.knob.Position = UDim2.new(0.5, delta.X * v3, 0.5, delta.Y * v3)
end

function Controls:setFireHeld(input, vector2: Vector2?)
	local fire = self.fire
	fire.input = input
	fire.origin = vector2 or Vector2.zero
	fire.delta = Vector2.zero
	fire.manual = false

	if input then
		Pool.show(fire.knob, UDim2.fromScale(0.5, 0.5))
	else
		Pool.hide(fire.knob)
	end

	if fire.ring then
		fire.ring.ImageTransparency = input and 0.1 or 0.4
		local ring = fire.ring
		local imageColor

		if input then
			imageColor = lerped
		else
			imageColor = Color3.new(1, 1, 1)
		end

		ring.ImageColor3 = imageColor
	else
		fire.base.BackgroundTransparency = input and 0.45 or 0.62
		local stroke = fire.stroke
		local color

		if input then
			color = Style.color.danger
		else
			color = Color3.new(1, 1, 1)
		end

		stroke.Color = color
		fire.stroke.Transparency = input and 0.2 or 0.6
	end
end

function Controls:touchBegan(input, origin: Vector2)
	if self:hitsDashButton(origin) then
		if self.onDash then
			self.onDash()
		end
	elseif not self.moveOnly and self.fire and not self.fire.input and self:hitsFireButton(origin) then
		self:setFireHeld(input, origin)
	elseif (self.moveOnly or origin.X < self.gui.AbsoluteSize.X / 2) and not self.moveStick.input then
		startStick(self.moveStick, input, origin)
		TouchTap.claim(input)
	end
end

function Controls:touchMoved(p, vector2: Vector2)
	if self.fire and p == self.fire.input then
		self:moveFire(vector2)
	elseif p == self.moveStick.input then
		moveStick(self.moveStick, vector2)
	end
end

function Controls:touchEnded(p)
	if self.fire and p == self.fire.input then
		self:setFireHeld(nil)
	elseif p == self.moveStick.input then
		releaseStick(self.moveStick) -- inferred equivalent call
	end
end

local function positionOf(p)
	return Vector2.new(p.Position.X, p.Position.Y)
end

function Controls:onInputBegan(p, flag: boolean)
	if flag then
		return
	end

	if p.UserInputType == Enum.UserInputType.MouseButton1 then
		if self.devTouch then
			self:touchBegan("mouse", positionOf(p))
			return
		end

		self.usingTouch = false
		self.mouseFiring = true
	elseif p.UserInputType == Enum.UserInputType.Touch then
		self.usingTouch = true
		self:touchBegan(p, positionOf(p))
	end
end

function Controls:onInputChanged(p)
	if p.UserInputType == Enum.UserInputType.MouseMovement then
		if self.devTouch then
			self:touchMoved("mouse", positionOf(p))
		else
			self.usingTouch = false
		end
	elseif p.UserInputType == Enum.UserInputType.Touch then
		self:touchMoved(p, positionOf(p))
	end
end

function Controls:onInputEnded(p)
	if p.UserInputType == Enum.UserInputType.MouseButton1 then
		if self.devTouch then
			self:touchEnded("mouse")
		else
			self.mouseFiring = false
		end
	elseif p.UserInputType == Enum.UserInputType.Touch then
		self:touchEnded(p)
	end
end

function Controls.isAssisted(p)
	return p.usingTouch or InputMode.isGamepad()
end

function Controls:dropLost()
	local input = self.moveStick.input or false
	local v2

	if self.fire then
		v2 = self.fire.input or false
	else
		v2 = false
	end

	for _, v3 in { input, v2 } do
		if typeof(v3) == "InputObject" and set[v3.UserInputState] then
			self:touchEnded(v3)
		end
	end
end

function Controls:getMove()
	self:dropLost()
	local total = 0
	local total2 = 0

	for _, v2 in v do
		if not UserInputService:IsKeyDown(v2[1]) then
			continue
		end

		total += v2[2]
		total2 += v2[3]
	end

	if total ~= 0 or total2 ~= 0 then
		local v2 = math.sqrt(total * total + total2 * total2)
		return total / v2, total2 / v2
	end

	if InputMode.isGamepad() then
		if Gamepad.isFocused() then
			return 0, 0
		end

		local screenStick = InputMode.screenStick(Enum.KeyCode.Thumbstick1)

		if screenStick.Magnitude > 0 then
			local v2 = math.min(1, screenStick.Magnitude / 0.85)
			return screenStick.Unit.X * v2, screenStick.Unit.Y * v2
		end

		return 0, 0
	else
		local delta = self.moveStick.delta

		if delta.Magnitude > 8 then
			local unit = delta.Unit
			return unit.X, unit.Y
		end

		return 0, 0
	end
end

function Controls.getAim(data, vector2: Vector2)
	local fire = data.fire

	if fire and fire.input then
		if fire.manual then
			return math.atan2(fire.delta.Y, fire.delta.X), true, true
		end

		return nil, true, false
	elseif InputMode.isGamepad() then
		local selected = InputMode.isHeld(InputMode.PAD.fire) and not Gamepad.isFocused()
		local screenStick = InputMode.screenStick(Enum.KeyCode.Thumbstick2)

		if screenStick.Magnitude > 0.35 then
			return math.atan2(screenStick.Y, screenStick.X), selected, true
		end

		return nil, selected, false
	else
		if data.usingTouch then
			return nil, false, false
		end

		local mouseLocation = UserInputService:GetMouseLocation()
		return math.atan2(mouseLocation.Y - vector2.Y, mouseLocation.X - vector2.X), data.mouseFiring, true
	end
end

function Controls:setCombat(flag: boolean, p)
	self.moveOnly = not flag

	if flag then
		self:createFireButton(p)
	else
		self.mouseFiring = false
	end

	self:setFireVisible(flag, true)
end

function Controls:setFireVisible(visible: boolean, flag: boolean?)
	local fire = self.fire

	if fire and fire.base.Visible ~= visible then
		fire.base.Visible = visible

		if not visible and fire.input then
			self:setFireHeld(nil)
		end
	end

	local dash = self.dash

	if dash and not flag and dash.base.Visible ~= visible then
		dash.base.Visible = visible
	end
end

function Controls:release()
	self.mouseFiring = false
	releaseStick(self.moveStick) -- inferred equivalent call

	if self.fire and self.fire.input then
		self:setFireHeld(nil)
	end
end

return Controls