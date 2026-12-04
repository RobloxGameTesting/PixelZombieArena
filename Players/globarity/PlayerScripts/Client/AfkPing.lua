local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local now = os.clock()

local success, result = pcall(function()
	return TeleportService:GetLocalPlayerTeleportData()
end)

local v = success
	and typeof(result) == "table"
	and (result.kind == "Afk" or result.kind == "Lobby" and typeof(result.away) == "table")
	and -1e999
	or now

local flag = false

local function mark()
	v = os.clock()
end

local AfkPing = {}

function AfkPing.idleFor()
	return os.clock() - v
end

function AfkPing.waiting(): boolean
	return v == -1e999
end

function AfkPing.markAway()
	v = -1e999
end

function AfkPing.start(object)
	if flag then
		return
	end

	flag = true
	UserInputService.InputBegan:Connect(mark)
	UserInputService.InputChanged:Connect(function(input)
		local userInputType = input.UserInputType
		local v2 = userInputType == Enum.UserInputType.MouseMovement
			or userInputType == Enum.UserInputType.MouseWheel
			or userInputType == Enum.UserInputType.Touch
		local v3

		if string.sub(userInputType.Name, 1, 7) == "Gamepad" then
			v3 = input.Position.Magnitude > 0.2
		else
			v3 = false
		end

		if v2 or v3 then
			v = os.clock()
		end
	end)
	UserInputService.TextBoxFocused:Connect(mark)
	local lastTime = -1e999
	task.spawn(function()
		while true do
			task.wait(2)

			if not (lastTime < v and os.clock() - lastTime >= 30) then
				continue
			end

			lastTime = os.clock()
			object:FireServer("Alive", math.floor((lastTime - v) * 10) / 10)
		end
	end)
end

return AfkPing