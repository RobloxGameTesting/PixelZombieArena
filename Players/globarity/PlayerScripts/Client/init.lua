local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Net = require(ReplicatedStorage.Shared.Net)
local DevPanel = require(script.Dev.DevPanel)
local Figure = require(script.Figure)
local Gamepad = require(script.Gamepad)
local AfkPing = require(script.AfkPing)
local FriendsOnline = require(script.FriendsOnline)
local Glow = require(script.Pixel.Glow)
local InputMode = require(script.InputMode)
local Kit = require(script.UI.Kit)
local LoadingScreen = require(script.UI.LoadingScreen)
local Lobby = require(script.Lobby)
local Look = require(script.Look)
local LowEnd = require(script.LowEnd)
local Match = require(script.Match)
local PixelArt = require(script.PixelArt)
local PixelText = require(script.UI.PixelText)
local PixelUi = require(script.UI.PixelUi)
local Platform = require(script.Platform)
local PlayGifts = require(script.UI.PlayGifts)
local SheetWarm = require(script.Pixel.SheetWarm)
local Settings = require(script.Settings)
local Style = require(script.UI.Style)
local TopBar = require(script.UI.TopBar)

local backdrop = Instance.new("ScreenGui")
backdrop.Name = "Backdrop"
backdrop.DisplayOrder = -100
backdrop.IgnoreGuiInset = true
backdrop.ScreenInsets = Enum.ScreenInsets.None
backdrop.ResetOnSpawn = false
local frame = Instance.new("Frame")
frame.Size = UDim2.fromScale(1, 1)
frame.BackgroundColor3 = Color3.new(0, 0, 0)
frame.BorderSizePixel = 0
frame.Parent = backdrop
backdrop.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

Figure.setHost(backdrop)
local function warmOldArt() -- 1 equivalent call inferred from this helper
	if Players.LocalPlayer:GetAttribute("PixelArt") ~= nil and not PixelArt.enabled() then
		Figure.warm()
	end
end

warmOldArt() -- inferred equivalent call
Players.LocalPlayer:GetAttributeChangedSignal("PixelArt"):Connect(warmOldArt)

SheetWarm.start(backdrop)

local success, result = pcall(function()
	local TeleportService2 = game:GetService("TeleportService")
	return TeleportService2:GetLocalPlayerTeleportData()
end)

if success and typeof(result) == "table" and result.kind == "Raid" then
	SheetWarm.warmRaid(true)
end

local v = LoadingScreen.new(Players.LocalPlayer:WaitForChild("PlayerGui"))

pcall(TeleportService.SetTeleportGui, TeleportService, v.gui)

TopBar.start()

PlayGifts.start()

InputMode.start()
Gamepad.start()

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
task.spawn(function()
	local playerModule = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 10)

	if playerModule then
		local module = require(playerModule)
		module:GetControls():Disable()
	end
end)
workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable

local Lighting = game:GetService("Lighting")
Lighting.GlobalShadows = false

for _, child in Lighting:GetChildren() do
	if child:IsA("PostEffect") then
		child.Enabled = false
	elseif child:IsA("Atmosphere") then
		child.Parent = nil
	end
end

workspace.CurrentCamera.CFrame = CFrame.new(0, 10000, 0) * CFrame.Angles(1.5707963267948966, 0, 0)

local request = Net.get("Request")

AfkPing.start(request)

FriendsOnline.start(request)

Look.onChanged(function(p)
	request:FireServer("SetLook", p)
end)

local v2 = nil
local v3 = nil

LowEnd.startAuto()

local function closeViews() -- 5 equivalent calls inferred from this helper
	LowEnd.setScene(nil)
	LowEnd.hold()

	if v2 then
		v2:destroy()
		v2 = nil
	end

	if v3 then
		v3:destroy()
		v3 = nil
	end

	Glow.sweep()
end

local function applyFont() -- 2 equivalent calls inferred from this helper
	Style.setPixelFont(PixelUi.on() and not Kit.smoothText())

	if PixelUi.on() then
		PixelText.start(Players.LocalPlayer.PlayerGui)
	end
end

local count = 0
local function showLoading(p: string) -- 3 equivalent calls inferred from this helper
	count += 1
	v:show(p)
end

local function groundLabels()
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local imageSet = {}
	local images = {}

	for _, childName in { "GameGround", "GameUnder" } do
		local folder = playerGui and playerGui:FindFirstChild(childName)

		if not folder then
			continue
		end

		for _, image in folder:GetDescendants() do
			if not image:IsA("ImageLabel") or image.Image == "" or not image.Visible or imageSet[image.Image] then
				continue
			end

			imageSet[image.Image] = true
			table.insert(images, image)
		end
	end

	return images
end

local function firstScreenReady(items): boolean -- 2 equivalent calls inferred from this helper
	if not SheetWarm.ready() then
		return false
	end

	for _, item in items do
		if item.Parent and not item.IsLoaded then
			return false
		end
	end

	return true
end

local function hideLoading()
	count += 1
	local v4 = count
	local v5 = groundLabels()

	if firstScreenReady(v5) then -- inferred equivalent call
		v:hide()
		return
	end

	local lastTime = os.clock()
	task.spawn(function()
		while count == v4 do
			if firstScreenReady(v5) or not (os.clock() - lastTime < 3) then -- inferred equivalent call
				break
			end

			task.wait(0.1)
		end

		if count == v4 then
			v:hide()
		end
	end)
end

local function leaveMatch()
	print("[Loading] leaving the match")
	closeViews() -- inferred equivalent call
	showLoading("Returning to camp") -- inferred equivalent call
	request:FireServer("Leave")
end

local function deviceKind()
	if GuiService:IsTenFootInterface() or Platform.console() then
		return Platform.console() or "Console"
	end

	if not UserInputService.TouchEnabled or UserInputService.KeyboardEnabled then
		return "PC"
	end

	local viewportSize = workspace.CurrentCamera.ViewportSize

	if math.min(viewportSize.X, viewportSize.Y) < 600 then
		return "Phone"
	end

	return "Tablet"
end

local v4 = false
local function reportReady() -- 2 equivalent calls inferred from this helper
	if not v4 then
		v4 = true
		request:FireServer("ClientReady", time(), deviceKind())
	end
end

local function loadLog(p: string) -- 3 equivalent calls inferred from this helper
	print(`[Loading] {p} ({string.format("%.1f", time())}s)`)
end

print(`[Loading] waiting for the server ({string.format("%.1f", time())}s)`)

local function onLoadStage(p) -- 2 equivalent calls inferred from this helper
	loadLog(`server says: {(typeof(p) ~= "table" or typeof(p.stage) ~= "string") and "?" or p.stage}`) -- inferred equivalent call
end

local function forwardGifts(p: string, p2)
	local success2, result2 = pcall(PlayGifts.onEvent, p, p2)

	if not success2 then
		warn(`[PlayGifts] {p} event failed: {result2}`)
	end

	local success3, result3 = pcall(FriendsOnline.onEvent, p, p2)

	if not success3 then
		warn(`[FriendsOnline] {p} event failed: {result3}`)
	end
end

Net.get("LobbyEvents").OnClientEvent:Connect(function(items)
	for _, item in items do
		local v5 = item[1]
		local v6 = item[2]
		forwardGifts(v5, v6)

		if v5 == "LobbyEnter" then
			print(`[Loading] camp received ({string.format("%.1f", time())}s)`)
			closeViews() -- inferred equivalent call
			Look.load(v6.profile.look)
			applyFont() -- inferred equivalent call
			SheetWarm.warmRaid(false)
			v2 = Lobby.new(v6)

			SheetWarm.warmClass(true, function(): boolean
				return not v:isUp()
			end)

			LowEnd.hold()
			LowEnd.setScene("Camp")
			DevPanel.setMode("Lobby")
			hideLoading()
			reportReady() -- inferred equivalent call
		elseif v5 == "Deploying" then
			print(`[Loading] teleporting to a match server ({string.format("%.1f", time())}s)`)
			closeViews() -- inferred equivalent call
			showLoading("Teleporting") -- inferred equivalent call
		elseif v5 == "LoadStage" then
			onLoadStage(v6) -- inferred equivalent call
		elseif v2 then
			v2:onEvent(v5, v6)
		end
	end
end)

Net.get("LobbySnapshot").OnClientEvent:Connect(function(buf: buffer)
	if v2 then
		v2:onSnapshot(buf)
	end
end)

Net.get("MatchEvents").OnClientEvent:Connect(function(items)
	for _, item in items do
		local v5 = item[1]
		local v6 = item[2]
		forwardGifts(v5, v6)

		if v5 == "MatchStart" then
			print(`[Loading] match received ({string.format("%.1f", time())}s)`)
			closeViews() -- inferred equivalent call
			PixelArt.noteMatch()
			applyFont() -- inferred equivalent call
			v3 = Match.new(v6, {
				onLobby = leaveMatch,
				onReady = function()
					request:FireServer("Ready")
				end
			})

			LowEnd.hold()
			DevPanel.setMode("Match", {
				raid = v6.raid ~= nil
			})
			SheetWarm.warmClass(false)
			SheetWarm.warmRaid(v6.raid ~= nil)
			hideLoading()
			reportReady() -- inferred equivalent call
		elseif v5 == "Profile" then
			Settings.load(v6.settings)
			Look.load(v6.look)
		elseif v5 == "Gather" then
			if not v3 then
				v:setStatus(not (v6.need > 1) and "Getting ready" or `Waiting for your squad {v6.have}/{v6.need}`)
			end
		elseif v5 == "ToLobby" then
			print(`[Loading] returning to camp ({string.format("%.1f", time())}s)`)
			closeViews() -- inferred equivalent call
			showLoading("Returning to camp") -- inferred equivalent call
		elseif v5 == "LoadStage" then
			onLoadStage(v6) -- inferred equivalent call
		elseif v3 then
			v3:onEvent(v5, v6)
		end
	end
end)

Net.get("Snapshot").OnClientEvent:Connect(function(buf: buffer)
	if v3 then
		v3:onSnapshot(buf)
	end
end)

task.spawn(function()
	local shownAt = nil
	local lastTime = 0
	local count2 = 0
	local v5 = false

	while true do
		task.wait(1)

		if v:isUp() then
			if v.shownAt ~= shownAt then
				shownAt = v.shownAt
				lastTime = 0
				count2 = 0
				v5 = false
			end

			local v6 = os.clock() - shownAt
			local v7 = v:isTeleporting() and 45 or 15

			if v7 <= v6 and os.clock() - lastTime >= 10 then
				lastTime = os.clock()
				count2 += 1

				loadLog(`still loading after {math.floor(v6)}s ({v.statusText or "Loading"}), asking the server again #{count2}`) -- inferred equivalent call

				request:FireServer("Resync")
			end

			if not v5 and v7 + 25 <= v6 then
				print(`[Loading] showing Rejoin ({string.format("%.1f", time())}s)`)

				v:showRejoin(function()
					print(`[Loading] rejoining ({string.format("%.1f", time())}s)`)

					local success2, result2 = pcall(
						TeleportService.Teleport,
						TeleportService,
						game.PlaceId,
						Players.LocalPlayer
					)

					if not success2 then
						loadLog(`rejoin failed: {result2}`) -- inferred equivalent call
					end
				end)
				v5 = true
			end
		else
			shownAt = nil
		end
	end
end)

local isStudio = RunService:IsStudio()

if Admins.canCheat(Players.LocalPlayer) then
	DevPanel.start()
end

if isStudio then
	local Trailer = require(script.Dev.Trailer)
	Trailer.start(function()
		return v3
	end)
end

RunService.RenderStepped:Connect(function(dt)
	local lastTime = os.clock()

	if v2 then
		v2:update(dt)
	elseif v3 then
		v3:update(dt)
	end

	if isStudio and (v2 or v3) then
		script:SetAttribute("UpdateMs", (os.clock() - lastTime) * 1000)
	end
end)