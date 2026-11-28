local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local v = {
	GameUnder = true,
	GameGround = true,
	GameView = true,
	Backdrop = true,
	Loading = true,
	Freecam = true
}

local v2 = { "push", "strafe", "back", "circle" }
local v3 = { "ButtonL1", "ButtonR1", "ButtonL2" }
local v4 = {
	{ 6, 9 },
	{ 8, 12 },
	{ 14, 20 }
}

local set = {}
local flag = false
local mouseIconEnabled = true

local function setChat(enabled: boolean)
	pcall(function()
		TextChatService.ChatWindowConfiguration.Enabled = enabled
		TextChatService.ChatInputBarConfiguration.Enabled = enabled
	end)
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Chat, enabled)
	pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", enabled)
end

local function cleanStep(devCleanScreen)
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui then
		return
	end

	for _, layerCollector in playerGui:GetChildren() do
		if
			not layerCollector:IsA("LayerCollector")
			or v[layerCollector.Name]
			or not (layerCollector.Name ~= "UltCutIn" or devCleanScreen == "world")
			or not layerCollector.Enabled
		then
			continue
		end

		layerCollector.Enabled = false
		set[layerCollector] = true
	end

	local gameView = playerGui:FindFirstChild("GameView")
	local dropArrows = gameView and gameView:FindFirstChild("DropArrows")

	if dropArrows and dropArrows:IsA("GuiObject") and dropArrows.Visible then
		dropArrows.Visible = false
		set[dropArrows] = true
	end

	UserInputService.MouseIconEnabled = false
end

local function cleanOff()
	for instance in set do
		if not instance.Parent then
			continue
		end

		if instance:IsA("LayerCollector") then
			instance.Enabled = true
		elseif instance:IsA("GuiObject") then
			instance.Visible = true
		end
	end

	table.clear(set)
	setChat(true)
	UserInputService.MouseIconEnabled = mouseIconEnabled
end

local v5 = {
	mode = nil,
	left = 0,
	goalX = nil,
	goalY = nil,
	turn = 1,
	dashAt = 2,
	presses = {},
	pressAt = 0,
	serial = 0,
	gearAt = { 2, 4, 7 },
	stuckX = 0,
	stuckY = 0,
	stuckAt = 0,
	owned = false
}

local function press(p: string) -- 2 equivalent calls inferred from this helper
	table.insert(v5.presses, p)
end

local function botOff()
	if not v5.owned then
		return
	end

	v5.owned = false
	local localPlayer = Players.LocalPlayer
	localPlayer:SetAttribute("DevPadStick", nil)
	localPlayer:SetAttribute("DevPadHold", nil)
	localPlayer:SetAttribute("DevPadPress", nil)
	localPlayer:SetAttribute("DevPad", nil)
	v5.mode = nil
	v5.goalX = nil
	v5.goalY = nil
end

local function threatOf(data, x: number, y: number)
	local total = 0
	local total2 = 0
	local count = 0

	for _, view in data.enemies.views do
		local v6 = view.x - x
		local v7 = view.y - y

		if not (v6 * v6 + v7 * v7 < 270400) then
			continue
		end

		total += view.x
		total2 += view.y
		count += 1
	end

	if count == 0 then
		return nil, nil
	end

	return total / count, total2 / count
end

local function botStep(data, p: number)
	local localPlayer = Players.LocalPlayer
	local localPlayer2 = data.localPlayer

	if not localPlayer2 or data.over then
		return
	end

	v5.owned = true
	localPlayer:SetAttribute("DevPad", true)
	localPlayer:SetAttribute("DevPadHold", "ButtonR2")
	local x = localPlayer2.x
	local y = localPlayer2.y
	local geometry = data.geometry
	local v6, v7 = threatOf(data, x, y)
	local v8 = 1
	local v9 = 0
	local v10

	if v6 and v7 then
		local v11 = v6 - x
		local v12 = v7 - y
		v10 = math.sqrt(v11 * v11 + v12 * v12)

		if v10 > 1 then
			v8 = v11 / v10
			v9 = v12 / v10
		end
	else
		v10 = 1e999
	end

	local v11 = 0
	local v12 = 0
	local devBotHome = workspace:GetAttribute("DevBotHome")

	if typeof(devBotHome) == "string" then
		local v13, v14 = string.match(devBotHome, "^%s*(-?[%d%.]+)%s*,%s*(-?[%d%.]+)%s*$")

		if v13 and v14 then
			v11 = tonumber(v13)
			v12 = tonumber(v14)
		end
	end

	local devBotLeash = workspace:GetAttribute("DevBotLeash")
	local v13 = (typeof(devBotLeash) ~= "number" or not (devBotLeash > 50)) and 420 or devBotLeash
	local function home(p2: number, p3: number) -- 3 equivalent calls inferred from this helper
		local v14 = p2 - v11
		local v15 = p3 - v12
		local v16 = math.clamp((math.sqrt(v14 * v14 + v15 * v15) - v13 * 0.6) / v13, 0, 0.75)
		return p2 - v14 * v16, p3 - v15 * v16
	end

	local function stand(p2: number, p3: number)
		local v14, v15 = home(p2, p3) -- inferred equivalent call

		if geometry:canStand(v14, v15, localPlayer2.radius) then
			return v14, v15
		end

		local nearestStand, v16 = geometry:nearestStand(v14, v15, localPlayer2.radius, 240)

		if nearestStand and v16 then
			return nearestStand, v16
		end

		return x, y
	end

	v5.stuckAt += p

	if v5.stuckAt > 0.7 then
		local v14 = math.abs(x - v5.stuckX) + math.abs(y - v5.stuckY)
		v5.stuckX = x
		v5.stuckY = y
		v5.stuckAt = 0

		if v14 < 25 and v5.mode ~= "circle" then
			v5.left = 0
		end
	end

	v5.left -= p
	local v14 = v5.goalX == nil

	if v5.goalX and v5.goalY then
		local v15 = v5.goalX - x
		local v16 = v5.goalY - y
		v14 = v15 * v15 + v16 * v16 < 256
	end

	if v5.left <= 0 or v14 and v5.mode ~= "circle" then
		local v15 = v2[math.random(#v2)]

		if v15 == v5.mode then
			v15 = v2[table.find(v2, v15) % #v2 + 1]
		end

		local mode = v15 == "push" and v10 < 180 and "strafe" or v15

		local v16 = nil
		local v17 = nil

		if mode == "push" then
			local v18 = math.min(170 + math.random() * 80, (math.max(v10 - 160, 60)))
			v16 = x + v8 * v18
			v17 = y + v9 * v18
		elseif mode == "strafe" then
			local v18 = math.random() < 0.5 and -1 or 1
			local v19 = 190 + math.random() * 90
			local v20 = math.random() * 60 - 20
			v16 = x - v9 * v18 * v19 + v8 * v20
			v17 = y + v8 * v18 * v19 + v9 * v20
		elseif mode == "back" then
			local v18 = 130 + math.random() * 80
			v16 = x - v8 * v18
			v17 = y - v9 * v18
		else
			v5.turn = math.random() < 0.5 and -1 or 1
		end

		if v16 and v17 then
			local goalX, goalY = home(v16, v17) -- inferred equivalent call

			if not geometry:canStand(goalX, goalY, localPlayer2.radius) then
				goalX, goalY = geometry:nearestStand(goalX, goalY, localPlayer2.radius, 240)

				if goalX then
					if not goalY then
						goalY = y
						goalX = x
					end
				else
					goalY = y
					goalX = x
				end
			end

			v5.goalX = goalX
			v5.goalY = goalY
		end

		v5.mode = mode
		v5.left = 1.3 + math.random() * 1.4

		if mode ~= "circle" and math.random() < 0.4 then
			v5.dashAt = math.min(v5.dashAt, 0.05 + math.random() * 0.25)
		end
	end

	if v5.mode == "circle" then
		local v15 = v6 or x
		local v16 = v7 or y
		local v17 = math.clamp(v10, 200, 320)
		local v18 = math.atan2(y - v16, x - v15) + v5.turn * 0.6
		local goalX, goalY = home(v15 + math.cos(v18) * v17, v16 + math.sin(v18) * v17) -- inferred equivalent call

		if not geometry:canStand(goalX, goalY, localPlayer2.radius) then
			goalX, goalY = geometry:nearestStand(goalX, goalY, localPlayer2.radius, 240)

			if goalX then
				if not goalY then
					goalY = y
					goalX = x
				end
			else
				goalY = y
				goalX = x
			end
		end

		v5.goalX = goalX
		v5.goalY = goalY
	end

	local v15 = 0
	local v16 = 0

	if v5.goalX and v5.goalY then
		local v17 = v5.goalX - x
		local v18 = v5.goalY - y
		local v19 = math.sqrt(v17 * v17 + v18 * v18)

		if v19 > 4 then
			v15 = v17 / v19
			v16 = v18 / v19
		end
	end

	localPlayer:SetAttribute("DevPadStick", string.format("%.3f,%.3f,0,0", v15, -v16))
	v5.dashAt -= p

	if v5.dashAt <= 0 then
		v5.dashAt = 2 + math.random() * 2

		if v15 ~= 0 or v16 ~= 0 then
			press("ButtonB") -- inferred equivalent call
		end
	end

	local devBotGear = workspace:GetAttribute("DevBotGear")
	local v17 = typeof(devBotGear) ~= "string" and "qer" or string.lower(devBotGear)
	local devBotGearScale = workspace:GetAttribute("DevBotGearScale")
	local v18 = (typeof(devBotGearScale) ~= "number" or not (devBotGearScale > 0)) and 1 or devBotGearScale

	for k, v19 in v3 do
		v5.gearAt[k] -= p

		if not (v5.gearAt[k] <= 0) then
			continue
		end

		local v20 = v4[k]
		v5.gearAt[k] = (v20[1] + math.random() * (v20[2] - v20[1])) * v18

		if not string.find(v17, string.sub("qer", k, k), 1, true) then
			continue
		end

		press(v19) -- inferred equivalent call
	end

	v5.pressAt -= p

	if v5.pressAt <= 0 and #v5.presses > 0 then
		v5.pressAt = 0.12
		v5.serial += 1
		localPlayer:SetAttribute("DevPadPress", `{table.remove(v5.presses, 1)}#{v5.serial}`)
	end
end

return {
	start = function(callback)
		if not RunService:IsStudio() then
			return
		end

		RunService:BindToRenderStep("DevTrailer", Enum.RenderPriority.Last.Value + 10, function(p: number)
			local devCleanScreen = workspace:GetAttribute("DevCleanScreen")

			if devCleanScreen == true or devCleanScreen == "world" then
				if not flag then
					flag = true
					mouseIconEnabled = UserInputService.MouseIconEnabled
					setChat(false)
				end

				cleanStep(devCleanScreen)
			elseif flag then
				flag = false
				cleanOff()
			end

			if workspace:GetAttribute("DevBot") == true then
				local v6 = callback()

				if v6 then
					local success, result = pcall(botStep, v6, p)

					if not success then
						warn("[Trailer] bot failed: " .. tostring(result))
						workspace:SetAttribute("DevBot", nil)
					end
				end
			else
				botOff()
			end
		end)
	end
}