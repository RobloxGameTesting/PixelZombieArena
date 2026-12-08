local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local GuiShown = require(script.Parent.Parent.Util.GuiShown)

local TouchTap = {}

local v = {
	{ 0.15, "T1" },
	{ 0.3, "T2" },
	{ 1e999, "T3" }
}

local v2 = {}
local v3 = {}
local object = setmetatable({}, { __mode = "k" })
local v4 = 0
local flag = false
local v5 = nil
local v6 = nil

local set = { [Enum.UserInputState.End] = true, [Enum.UserInputState.Cancel] = true }

function TouchTap.isTouch(instance): boolean
	return instance ~= nil and typeof(instance) == "Instance" and instance.UserInputType == Enum.UserInputType.Touch
end

local function contains(p, vector3: Vector3): boolean -- 2 equivalent calls inferred from this helper
	local absolutePosition = p.AbsolutePosition
	local absoluteSize = p.AbsoluteSize
	return vector3.X >= absolutePosition.X
		and vector3.X <= absolutePosition.X + absoluteSize.X
		and vector3.Y >= absolutePosition.Y
		and vector3.Y <= absolutePosition.Y + absoluteSize.Y
end

local function onTop(instance, vector3: Vector3): boolean
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui then
		return false
	end

	for _, v7 in playerGui:GetGuiObjectsAtPosition(vector3.X, vector3.Y) do
		if v7 == instance or v7:IsDescendantOf(instance) then
			return true
		end

		if v7.Active and not instance:IsDescendantOf(v7) then
			return false
		end
	end

	return false
end

local function overChat(position: Vector3): boolean
	local success, core = pcall(StarterGui.GetCore, StarterGui, "ChatActive")

	if success and core == false then
		return false
	end

	for _, className in { "ChatWindowConfiguration", "ChatInputBarConfiguration" } do
		local firstChildOfClass = TextChatService:FindFirstChildOfClass(className)

		if not firstChildOfClass then
			continue
		end

		local success2, result, v7 = pcall(function()
			return firstChildOfClass.AbsolutePosition, firstChildOfClass.AbsoluteSize
		end)

		if
			success2
			and v7.X > 0
			and v7.Y > 0
			and position.X >= result.X
			and position.X <= result.X + v7.X
			and position.Y >= result.Y
			and position.Y <= result.Y + v7.Y
		then
			return true
		end
	end

	return false
end

local function buttonAt(position: Vector3)
	GuiShown.newFrame()

	for k in v2 do
		if k.Parent and contains(k, position) and GuiShown.check(k) and onTop(k, position) then -- inferred equivalent call
			return k
		end
	end

	return nil
end

local function forget(p) -- 2 equivalent calls inferred from this helper
	if v3[p] then
		v3[p] = nil
		v4 -= 1
	end
end

local function dropLost()
	for k in v3 do
		if set[k.UserInputState] or v4 > 16 then
			forget(k) -- inferred equivalent call
		end
	end
end

function TouchTap.began(p)
	if p.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	dropLost()

	if GuiService.MenuIsOpen or overChat(p.Position) then
		return
	end

	local button = buttonAt(p.Position)

	if button then
		if not v3[p] then
			v4 += 1
		end

		local absolutePosition = button.AbsolutePosition
		local absoluteSize = button.AbsoluteSize
		v3[p] = {
			button = button,
			at = os.clock(),
			x = p.Position.X,
			y = p.Position.Y,
			moved = 0,
			left = absolutePosition.X,
			top = absolutePosition.Y,
			right = absolutePosition.X + absoluteSize.X,
			bottom = absolutePosition.Y + absoluteSize.Y,
			cx = p.Position.X,
			cy = p.Position.Y
		}
	end
end

function TouchTap.changed(p)
	local v7 = v3[p]

	if not v7 then
		return
	end

	local x = p.Position.X
	local y = p.Position.Y
	v7.cx = x
	v7.cy = y
	local v8 = p.Position.X - v7.x
	local v9 = p.Position.Y - v7.y
	local moved = math.sqrt(v8 * v8 + v9 * v9)

	if v7.moved < moved then
		v7.moved = moved
	end
end

function TouchTap.claim(value)
	if value ~= nil and typeof(value) ~= "string" then
		object[value] = true
	end
end

function TouchTap.ended(p)
	local v7 = object[p] == true
	object[p] = nil
	local v8 = v3[p]

	if not v8 then
		return
	end

	TouchTap.changed(p)
	forget(p) -- inferred equivalent call
	local button = v8.button

	if p.UserInputState ~= Enum.UserInputState.End or not button.Parent then
		return
	end

	GuiShown.newFrame()

	if not (contains(button, p.Position) and GuiShown.check(button)) then -- inferred equivalent call
		return
	end

	local lastTime = os.clock()
	local v9 = lastTime - v8.at
	local absoluteSize = button.AbsoluteSize
	local v10 = math.min(absoluteSize.X, absoluteSize.Y) * 0.3
	local v11 = ""

	for _, v12 in v do
		if v9 <= v12[1] then
			v11 = v12[2]
			break
		end
	end

	if v7 then
		v11 ..= "S"
	end

	task.spawn(function()
		RunService.Heartbeat:Wait()
		RunService.Heartbeat:Wait()
		local v12 = 0.15 - (os.clock() - lastTime)

		if v12 > 0 then
			task.wait(v12)
		end

		local v13 = v2[button]

		if not v13 or v13.firedAt >= v8.at or not button.Parent then
			return
		end

		local v14

		if v9 > 0.45 then
			v14 = "Long"
		else
			v14 = v10 < v8.moved and "Moved" or nil
		end

		if v14 then
			if v6 then
				v6(v13.key, v14)
			end
		else
			v13.press()

			if v5 then
				v5(v13.key, v11)
			end
		end
	end)
end

local function connect()
	if flag then
		return
	end

	flag = true
	UserInputService.InputBegan:Connect(TouchTap.began)
	UserInputService.InputChanged:Connect(TouchTap.changed)
	UserInputService.InputEnded:Connect(TouchTap.ended)

	local function forgetAll()
		table.clear(v3)
		table.clear(object)
		v4 = 0
	end
	GuiService.MenuOpened:Connect(forgetAll)
	UserInputService.WindowFocusReleased:Connect(forgetAll)
end

function TouchTap.heldOn(p)
	local v7 = nil

	for k, v8 in v3 do
		if v8.button ~= p or set[k.UserInputState] or not (not v7 or v8.at < v7.at) then
			continue
		end

		v7 = v8
	end

	if not v7 then
		return nil, false
	end

	local v8 = v7.cx >= v7.left and v7.cx <= v7.right and v7.cy >= v7.top and v7.cy <= v7.bottom
	return os.clock() - v7.at, v8
end

function TouchTap.setOnFill(callback)
	v5 = callback
end

function TouchTap.setOnSkip(callback)
	v6 = callback
end

function TouchTap.bind(instance, press, p: string?)
	connect()
	local v7 = { press = press, key = p, firedAt = -1e999 }
	v2[instance] = v7
	instance.Activated:Connect(function()
		v7.firedAt = os.clock()
	end)
	instance.Destroying:Connect(function()
		v2[instance] = nil
	end)
end

return TouchTap