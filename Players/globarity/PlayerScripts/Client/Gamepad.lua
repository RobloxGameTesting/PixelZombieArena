local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local InputMode = require(script.Parent.InputMode)
local Sounds = require(script.Parent.Sounds)

local v = Enum.ContextActionPriority.High.Value + 50

local color = Color3.fromRGB(255, 255, 255)
local color2 = Color3.fromRGB(20, 20, 26)

local v2 = {}
local count = 0
local v3 = nil
local flag = false
local playerGui = nil
local v4 = nil

local function isShown(instance): boolean
	if not (instance and playerGui and instance:IsDescendantOf(playerGui)) then
		return false
	end

	while instance and instance ~= playerGui do
		if instance:IsA("GuiObject") then
			if not instance.Visible then
				return false
			end
		elseif instance:IsA("LayerCollector") and not instance.Enabled then
			return false
		end

		instance = instance.Parent
	end

	return true
end

local Gamepad = {
	["isShown"] = isShown,
	register = function(self, options)
		local v5 = options or {}
		count += 1
		local v6 = {
			root = self,
			back = v5.back,
			priority = v5.priority or 10,
			when = v5.when,
			order = count,
			shown = false,
			shownOrder = 0
		}

		self.SelectionGroup = true
		self.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
		self.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
		self.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
		self.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
		table.insert(v2, v6)
		return function()
			local index = table.find(v2, v6)

			if index then
				table.remove(v2, index)
			end
		end
	end,
	isFocused = function()
		return v3 ~= nil and InputMode.isGamepad()
	end
}

local function backAction(_, p)
	if p == Enum.UserInputState.Begin and v3 and v3.back then
		Sounds.play("UIClick")
		task.spawn(v3.back)
	end

	return Enum.ContextActionResult.Sink
end

local function bindBack(flag2: boolean) -- 2 equivalent calls inferred from this helper
	if flag2 then
		ContextActionService:BindActionAtPriority("GamepadBack", backAction, false, v, Enum.KeyCode.ButtonB)
	else
		ContextActionService:UnbindAction("GamepadBack")
	end
end

local function pick()
	local v5 = nil

	for i = #v2, 1, -1 do
		local v6 = v2[i]

		if v6.root.Parent then
			local shown = isShown(v6.root) and (v6.when == nil or v6.when())

			if shown and not v6.shown then
				count += 1
				v6.shownOrder = count
				v6.lastCenter = nil
			end

			v6.shown = shown

			if
				shown
				and (v5 == nil or v6.priority > v5.priority or v6.priority == v5.priority and v6.shownOrder > v5.shownOrder)
			then
				v5 = v6
			end
		else
			table.remove(v2, i)
		end
	end

	return v5
end

local function nearestButton(folder, lastCenter: Vector2)
	local v5 = 1e999
	local v6 = nil

	for _, button in folder:GetDescendants() do
		if not (button:IsA("GuiButton") and button.Selectable and isShown(button)) then
			continue
		end

		local magnitude = (button.AbsolutePosition + button.AbsoluteSize / 2 - lastCenter).Magnitude

		if not (magnitude < v5) then
			continue
		end

		v6 = button
		v5 = magnitude
	end

	return v6
end

local v5 = 0

local function update()
	if not InputMode.isGamepad() then
		local now = os.clock()

		if now < v5 then
			return
		end

		v5 = now + 0.25
	end

	local v6 = pick()

	if v6 ~= v3 then
		v3 = v6
		local v7

		if v6 == nil or v6.back == nil then
			v7 = false
		else
			v7 = InputMode.isGamepad()
		end

		if v7 then
			ContextActionService:BindActionAtPriority("GamepadBack", backAction, false, v, Enum.KeyCode.ButtonB)
		else
			bindBack() -- inferred equivalent call
		end
	end

	if InputMode.isGamepad() then
		if v6 then
			if v4 then
				v4.Transparency = math.sin(os.clock() * 5) * 0.15 + 0.15
			end

			local selectedObject = GuiService.SelectedObject

			if not (selectedObject and selectedObject:IsDescendantOf(v6.root) and isShown(selectedObject)) then
				local selectedObject3

				if v6.lastCenter then
					selectedObject3 = nearestButton(v6.root, v6.lastCenter)
				end

				if selectedObject3 then
					GuiService.SelectedObject = selectedObject3
				else
					GuiService:Select(v6.root)
				end

				local selectedObject2 = GuiService.SelectedObject

				if selectedObject2 and not selectedObject2:IsDescendantOf(v6.root) then
					GuiService.SelectedObject = nil
				end
			end
		elseif GuiService.SelectedObject then
			GuiService.SelectedObject = nil
		end
	elseif GuiService.SelectedObject then
		GuiService.SelectedObject = nil
	end
end

function Gamepad.start()
	if flag then
		return
	end

	flag = true
	playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	pcall(function()
		GuiService.AutoSelectGuiEnabled = false
	end)

	local gamepadCursor = Instance.new("Frame")
	gamepadCursor.Name = "GamepadCursor"
	gamepadCursor.BackgroundTransparency = 1
	gamepadCursor.Position = UDim2.fromOffset(-4, -4)
	gamepadCursor.Size = UDim2.new(1, 8, 1, 8)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.Thickness = 3
	uiStroke.LineJoinMode = Enum.LineJoinMode.Miter
	uiStroke.Parent = gamepadCursor
	v4 = uiStroke
	local edge = Instance.new("Frame")
	edge.Name = "Edge"
	edge.BackgroundTransparency = 1
	edge.Position = UDim2.fromOffset(-3, -3)
	edge.Size = UDim2.new(1, 6, 1, 6)
	edge.Parent = gamepadCursor
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Color = color2
	uiStroke2.Thickness = 2
	uiStroke2.Transparency = 0.25
	uiStroke2.LineJoinMode = Enum.LineJoinMode.Miter
	uiStroke2.Parent = edge
	playerGui.SelectionImageObject = gamepadCursor

	GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
		local selectedObject = GuiService.SelectedObject

		if selectedObject and v3 and selectedObject:IsDescendantOf(v3.root) then
			v3.lastCenter = selectedObject.AbsolutePosition + selectedObject.AbsoluteSize / 2
		end

		if selectedObject and InputMode.isGamepad() then
			Sounds.play("UIClick", 0.35, 1.4)
		end
	end)
	InputMode.onChanged(function()
		local v6

		if v3 == nil or v3.back == nil then
			v6 = false
		else
			v6 = InputMode.isGamepad()
		end

		if v6 then
			ContextActionService:BindActionAtPriority("GamepadBack", backAction, false, v, Enum.KeyCode.ButtonB)
		else
			bindBack() -- inferred equivalent call
		end
	end)

	InputMode.onPress(function(p, flag2: boolean)
		if flag2 and p == Enum.KeyCode.ButtonB and InputMode.isDev() then
			if Enum.UserInputState.Begin == Enum.UserInputState.Begin and v3 and v3.back then
				Sounds.play("UIClick")
				task.spawn(v3.back)
			end

			local _sink = Enum.ContextActionResult.Sink
		end
	end)
	RunService.RenderStepped:Connect(update)
end

return Gamepad