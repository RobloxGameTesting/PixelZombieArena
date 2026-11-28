local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local InputMode = {}

InputMode.PAD = {
	fire = Enum.KeyCode.ButtonR2,
	nextGun = Enum.KeyCode.ButtonX,
	health = Enum.KeyCode.ButtonY,
	gear = { Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonL2 },
	bunker = Enum.KeyCode.ButtonA,
	dash = Enum.KeyCode.ButtonB,
	skip = Enum.KeyCode.DPadUp,
	settings = Enum.KeyCode.DPadDown,
	boost = Enum.KeyCode.DPadRight,
	gifts = Enum.KeyCode.DPadLeft,
	autoFire = Enum.KeyCode.ButtonR3,
	ult = Enum.KeyCode.DPadLeft,
	players = Enum.KeyCode.ButtonSelect,
	talk = Enum.KeyCode.ButtonA,
	menu = Enum.KeyCode.ButtonY,
	profile = Enum.KeyCode.DPadUp,
	emote = Enum.KeyCode.ButtonX
}

InputMode.PAD_FOR_KEY = {
	C = InputMode.PAD.health,
	V = InputMode.PAD.nextGun,
	Q = InputMode.PAD.gear[1],
	E = InputMode.PAD.gear[2],
	R = InputMode.PAD.gear[3],
	F = InputMode.PAD.bunker,
	Z = InputMode.PAD.boost,
	Shift = InputMode.PAD.dash,
	T = InputMode.PAD.ult,
	X = InputMode.PAD.autoFire
}

local set = {
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true
}

local set2 = {
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.MouseButton2] = true,
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.MouseWheel] = true,
	[Enum.UserInputType.Keyboard] = true
}

local set3 = { [Enum.KeyCode.Thumbstick1] = true, [Enum.KeyCode.Thumbstick2] = true }

local v = {
	[Enum.KeyCode.ButtonA] = "A",
	[Enum.KeyCode.ButtonB] = "B",
	[Enum.KeyCode.ButtonX] = "X",
	[Enum.KeyCode.ButtonY] = "Y",
	[Enum.KeyCode.ButtonL1] = "LB",
	[Enum.KeyCode.ButtonR1] = "RB",
	[Enum.KeyCode.ButtonL2] = "LT",
	[Enum.KeyCode.ButtonR2] = "RT",
	[Enum.KeyCode.ButtonSelect] = "View",
	[Enum.KeyCode.ButtonStart] = "Menu",
	[Enum.KeyCode.Thumbstick1] = "LS",
	[Enum.KeyCode.Thumbstick2] = "RS",
	[Enum.KeyCode.DPadUp] = "Up",
	[Enum.KeyCode.DPadDown] = "Down",
	[Enum.KeyCode.DPadLeft] = "Left",
	[Enum.KeyCode.DPadRight] = "Right"
}

local v2 = "mouse"
local flag = false
local v3 = {}
local v4 = {}
local v5 = { [Enum.KeyCode.Thumbstick1] = Vector2.zero, [Enum.KeyCode.Thumbstick2] = Vector2.zero }
local v6 = {}
local v7 = {}
local v8 = { on = false, sticks = {}, held = {} }

local function deadZone(p) -- 3 equivalent calls inferred from this helper
	local vector2 = Vector2.new(p.X, p.Y)

	if vector2.Magnitude < 0.2 then
		return Vector2.zero
	end

	local v9 = math.min(1, (vector2.Magnitude - 0.2) / 0.8)
	return vector2.Unit * v9
end

local function setMode(p: string)
	if v8.on and p ~= "gamepad" or p == v2 then
		return
	end

	v2 = p

	if p ~= "gamepad" then
		table.clear(v6)
	end

	for _, callback in table.clone(v3) do
		task.spawn(callback, p)
	end
end

local function emitPress(p, flag2: boolean, flag3: boolean)
	for _, callback in table.clone(v4) do
		task.spawn(callback, p, flag2, flag3)
	end
end

function InputMode.get()
	return v2
end

function InputMode.isGamepad(): boolean
	return v2 == "gamepad"
end

function InputMode.isDev()
	return v8.on
end

function InputMode.tenFoot()
	local success, result = pcall(GuiService.IsTenFootInterface, GuiService)
	return success and result == true
end

function InputMode.onChanged(callback)
	table.insert(v3, callback)
	return function()
		local index = table.find(v3, callback)

		if index then
			table.remove(v3, index)
		end
	end
end

function InputMode.onPress(callback)
	table.insert(v4, callback)
	return function()
		local index = table.find(v4, callback)

		if index then
			table.remove(v4, index)
		end
	end
end

function InputMode.stick(p)
	if v8.on and v8.sticks[p] then
		return v8.sticks[p]
	end

	return v5[p] or Vector2.zero
end

function InputMode.screenStick(p)
	local stick = InputMode.stick(p)
	return Vector2.new(stick.X, -stick.Y)
end

function InputMode.isHeld(p)
	return v6[p] == true or v8.on and v8.held[p] == true
end

function InputMode.image(p)
	local v9 = v7[p]

	if v9 == nil then
		local success, imageForKeyCode = pcall(UserInputService.GetImageForKeyCode, UserInputService, p)
		v9 = (not success or typeof(imageForKeyCode) ~= "string") and "" or imageForKeyCode
		v7[p] = v9
	end

	return v9
end

function InputMode.shortName(p)
	return v[p] or p.Name
end

local function readDevPad(localPlayer)
	v8.on = localPlayer:GetAttribute("DevPad") == true
	table.clear(v8.sticks)
	local devPadStick = localPlayer:GetAttribute("DevPadStick")

	if typeof(devPadStick) == "string" then
		local v9 = {}

		for k in string.gmatch(devPadStick, "[-%d%.]+") do
			table.insert(v9, tonumber(k) or 0)
		end

		local sticks = v8.sticks
		local thumbstick1 = Enum.KeyCode.Thumbstick1
		sticks[thumbstick1] = deadZone(Vector2.new(v9[1] or 0, v9[2] or 0)) -- inferred equivalent call
		local sticks2 = v8.sticks
		local thumbstick2 = Enum.KeyCode.Thumbstick2
		sticks2[thumbstick2] = deadZone(Vector2.new(v9[3] or 0, v9[4] or 0)) -- inferred equivalent call
	end

	local held = v8.held
	v8.held = {}
	local devPadHold = localPlayer:GetAttribute("DevPadHold")

	if typeof(devPadHold) == "string" then
		for k in string.gmatch(devPadHold, "[%w]+") do
			local success, result = pcall(function()
				return Enum.KeyCode[k]
			end)

			if success and result then
				v8.held[result] = true
			end
		end
	end

	if v8.on then
		for k in v8.held do
			if not held[k] then
				emitPress(k, true, false)
			end
		end

		for k in held do
			if not v8.held[k] then
				emitPress(k, false, false)
			end
		end

		setMode("gamepad")
	end
end

function InputMode.start()
	if flag then
		return
	end

	flag = true

	if InputMode.tenFoot() or UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then
		v2 = "gamepad"
	elseif UserInputService.TouchEnabled and (not UserInputService.MouseEnabled or RunService:IsStudio()) then
		v2 = "touch"
	end

	UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		local userInputType = input.UserInputType

		if set[userInputType] then
			if not set3[input.KeyCode] then
				v6[input.KeyCode] = true
				setMode("gamepad")
				emitPress(input.KeyCode, true, gameProcessed)
			end
		elseif userInputType == Enum.UserInputType.Touch then
			setMode("touch")
		elseif set2[userInputType] then
			setMode("mouse")
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		local userInputType = input.UserInputType

		if set[userInputType] then
			if set3[input.KeyCode] then
				local keyCode = input.KeyCode
				v5[keyCode] = deadZone(input.Position) -- inferred equivalent call

				if Vector2.new(input.Position.X, input.Position.Y).Magnitude > 0.5 then
					setMode("gamepad")
				end
			end
		elseif userInputType == Enum.UserInputType.MouseMovement then
			setMode("mouse")
		end
	end)
	UserInputService.InputEnded:Connect(function(input, gameProcessed: boolean)
		if set[input.UserInputType] and not set3[input.KeyCode] then
			v6[input.KeyCode] = nil
			emitPress(input.KeyCode, false, gameProcessed)
		end
	end)

	UserInputService.GamepadConnected:Connect(function()
		table.clear(v7)
	end)

	if RunService:IsStudio() then
		local localPlayer = Players.LocalPlayer
		readDevPad(localPlayer)
		local v9 = nil
		localPlayer.AttributeChanged:Connect(function(p: string)
			if p == "DevPad" or p == "DevPadStick" or p == "DevPadHold" then
				readDevPad(localPlayer)
			elseif p == "DevPadPress" and v8.on then
				local devPadPress = localPlayer:GetAttribute("DevPadPress")

				if typeof(devPadPress) == "string" then
					local v10 = string.match(devPadPress, "^(%w+)#?%d*$")

					if v10 and devPadPress ~= v9 then
						v9 = devPadPress
						local success, result = pcall(function()
							return Enum.KeyCode[v10]
						end)

						if success and result then
							emitPress(result, true, false)
							emitPress(result, false, false)
						end
					end
				end
			end
		end)
	end
end

return InputMode