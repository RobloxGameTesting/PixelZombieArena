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
local v5 = {}
local v6 = nil
local v7 = {}
local v8 = {}
local v9 = { on = false, sticks = {}, held = {} }

local function deadZone(p) -- 3 equivalent calls inferred from this helper
	local vector2 = Vector2.new(p.X, p.Y)

	if vector2.Magnitude < 0.2 then
		return Vector2.zero
	end

	local v10 = math.min(1, (vector2.Magnitude - 0.2) / 0.8)
	return vector2.Unit * v10
end

local function setMode(p: string)
	if v9.on and p ~= "gamepad" or p == v2 then
		return
	end

	v2 = p

	if p ~= "gamepad" then
		table.clear(v7)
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

local function letGo(p)
	if p then
		v5[p] = nil
	else
		table.clear(v5)
	end

	local v10 = {}

	for k, v11 in v7 do
		if not p or v11 == p then
			table.insert(v10, k)
		end
	end

	for _, v11 in v10 do
		v7[v11] = nil
		emitPress(v11, false, true)
	end
end

function InputMode.get()
	return v2
end

function InputMode.isGamepad(): boolean
	return v2 == "gamepad"
end

function InputMode.isDev()
	return v9.on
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
	if v9.on and v9.sticks[p] then
		return v9.sticks[p]
	end

	local v10 = v6 and v5[v6]
	return v10 and v10[p] or Vector2.zero
end

function InputMode.screenStick(p)
	local stick = InputMode.stick(p)
	return Vector2.new(stick.X, -stick.Y)
end

function InputMode.isHeld(p)
	return v7[p] ~= nil or v9.on and v9.held[p] == true
end

function InputMode.image(p)
	local v10 = v8[p]

	if v10 == nil then
		local success, imageForKeyCode = pcall(UserInputService.GetImageForKeyCode, UserInputService, p)
		v10 = (not success or typeof(imageForKeyCode) ~= "string") and "" or imageForKeyCode
		v8[p] = v10
	end

	return v10
end

function InputMode.shortName(p)
	return v[p] or p.Name
end

local function readDevPad(localPlayer)
	v9.on = localPlayer:GetAttribute("DevPad") == true
	table.clear(v9.sticks)
	local devPadStick = localPlayer:GetAttribute("DevPadStick")

	if typeof(devPadStick) == "string" then
		local v10 = {}

		for k in string.gmatch(devPadStick, "[-%d%.]+") do
			table.insert(v10, tonumber(k) or 0)
		end

		local sticks = v9.sticks
		local thumbstick1 = Enum.KeyCode.Thumbstick1
		sticks[thumbstick1] = deadZone(Vector2.new(v10[1] or 0, v10[2] or 0)) -- inferred equivalent call
		local sticks2 = v9.sticks
		local thumbstick2 = Enum.KeyCode.Thumbstick2
		sticks2[thumbstick2] = deadZone(Vector2.new(v10[3] or 0, v10[4] or 0)) -- inferred equivalent call
	end

	local held = v9.held
	v9.held = {}
	local devPadHold = localPlayer:GetAttribute("DevPadHold")

	if typeof(devPadHold) == "string" then
		for k in string.gmatch(devPadHold, "[%w]+") do
			local success, result = pcall(function()
				return Enum.KeyCode[k]
			end)

			if success and result then
				v9.held[result] = true
			end
		end
	end

	if v9.on then
		for k in v9.held do
			if not held[k] then
				emitPress(k, true, false)
			end
		end

		for k in held do
			if not v9.held[k] then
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
				v7[input.KeyCode] = userInputType
				v6 = userInputType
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
				local v10 = v5[userInputType]

				if not v10 then
					v10 = {}
					v5[userInputType] = v10
				end

				local v11 = v10[input.KeyCode]
				local v12 = deadZone(input.Position) -- inferred equivalent call
				v10[input.KeyCode] = v12
				local v13 = Vector2.new(input.Position.X, input.Position.Y).Magnitude > 0.5

				if v6 == nil or v13 and (v11 == nil or v11.Magnitude <= 0.37499999999999994) then
					v6 = userInputType
				end

				if v13 then
					setMode("gamepad")
				end
			end
		elseif userInputType == Enum.UserInputType.MouseMovement then
			setMode("mouse")
		end
	end)
	UserInputService.InputEnded:Connect(function(input, gameProcessed: boolean)
		if set[input.UserInputType] and not set3[input.KeyCode] then
			v7[input.KeyCode] = nil
			emitPress(input.KeyCode, false, gameProcessed)
		end
	end)

	UserInputService.GamepadConnected:Connect(function()
		table.clear(v8)
	end)
	UserInputService.GamepadDisconnected:Connect(function(p)
		letGo(p)

		if v6 == p then
			v6 = nil
		end
	end)
	GuiService.MenuOpened:Connect(function()
		letGo(nil)
	end)
	GuiService.MenuClosed:Connect(function()
		table.clear(v5)
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		letGo(nil)
	end)

	if RunService:IsStudio() then
		local localPlayer = Players.LocalPlayer
		readDevPad(localPlayer)
		local v10 = nil
		localPlayer.AttributeChanged:Connect(function(p: string)
			if p == "DevPad" or p == "DevPadStick" or p == "DevPadHold" then
				readDevPad(localPlayer)
			elseif p == "DevPadPress" and v9.on then
				local devPadPress = localPlayer:GetAttribute("DevPadPress")

				if typeof(devPadPress) == "string" then
					local v11 = string.match(devPadPress, "^(%w+)#?%d*$")

					if v11 and devPadPress ~= v10 then
						v10 = devPadPress
						local success, result = pcall(function()
							return Enum.KeyCode[v11]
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