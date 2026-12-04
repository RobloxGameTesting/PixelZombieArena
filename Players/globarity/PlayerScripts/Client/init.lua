local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Net = require(ReplicatedStorage.Shared.Net)

local fn
local fn2
Net.get("Snapshot").OnClientEvent:Connect(function(buf: buffer)
	if fn then
		fn(buf)
	end
end)
Net.get("LobbySnapshot").OnClientEvent:Connect(function(buf: buffer)
	if fn2 then
		fn2(buf)
	end
end)
local Places = require(ReplicatedStorage.Shared.Defs.Places)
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
local NoticeBanner = require(script.UI.NoticeBanner)
local SheetWarm = require(script.Pixel.SheetWarm)
local Settings = require(script.Settings)
local Sounds = require(script.Sounds)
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

local v2 = "none"
local function logSwitch(value: string, p: number)
	local fps = math.round((os.clock() - p) * 1000)
	local from = v2
	v2 = string.lower(value)
	pcall(function()
		request:FireServer("PerfLog", {
			scene = "Switch:" .. value,
			fps = fps,
			tier = LowEnd.tier(),
			from = from
		})
	end)
end

AfkPing.start(request)

FriendsOnline.start(request)

Look.onChanged(function(p)
	request:FireServer("SetLook", p)
end)

local v3 = nil
local v4 = nil

LowEnd.frameBuilds = PixelUi.frameBuilds
LowEnd.startAuto()

local function closeViews() -- 5 equivalent calls inferred from this helper
	LowEnd.setScene(nil)
	LowEnd.hold()

	if v3 then
		v3:destroy()
		v3 = nil
	end

	if v4 then
		v4:destroy()
		v4 = nil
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
	local v5 = count
	local v6 = groundLabels()

	if firstScreenReady(v6) then -- inferred equivalent call
		v:hide()
		return
	end

	local lastTime = os.clock()
	task.spawn(function()
		while count == v5 do
			if firstScreenReady(v6) or not (os.clock() - lastTime < 3) then -- inferred equivalent call
				break
			end

			task.wait(0.1)
		end

		if count == v5 then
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

local v5 = false
local function reportReady() -- 2 equivalent calls inferred from this helper
	if not v5 then
		v5 = true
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
		local v6 = item[1]
		local v7 = item[2]
		forwardGifts(v6, v7)

		if v6 == "LobbyEnter" then
			print(`[Loading] camp received ({string.format("%.1f", time())}s)`)

			local lastTime = os.clock()
			closeViews() -- inferred equivalent call
			script:SetAttribute("LastCloseViews", math.round((os.clock() - lastTime) * 10000) / 10)
			Look.load(v7.profile.look)
			applyFont() -- inferred equivalent call
			SheetWarm.warmRaid(false)
			v3 = Lobby.new(v7)
			logSwitch("Camp", lastTime)
			Sounds.warmCamp()

			SheetWarm.warmClass(true, function(): boolean
				return not v:isUp()
			end, v7.profile and v7.profile.class)

			v3:prebuildMenus(function()
				return v:isUp()
			end)

			LowEnd.hold()
			LowEnd.setScene("Camp")
			DevPanel.setMode("Lobby")
			hideLoading()
			reportReady() -- inferred equivalent call
		elseif v6 == "Deploying" then
			print(`[Loading] teleporting to a match server ({string.format("%.1f", time())}s)`)
			closeViews() -- inferred equivalent call
			showLoading("Teleporting") -- inferred equivalent call
		elseif v6 == "LoadStage" then
			onLoadStage(v7) -- inferred equivalent call
		elseif v3 then
			v3:onEvent(v6, v7)
		end
	end
end)

fn2 = function(buf: buffer)
	if v3 then
		v3:onSnapshot(buf)
	end
end

Net.get("MatchEvents").OnClientEvent:Connect(function(items)
	for _, item in items do
		local v6 = item[1]
		local v7 = item[2]
		forwardGifts(v6, v7)

		if v6 == "MatchStart" then
			print(`[Loading] match received ({string.format("%.1f", time())}s)`)

			local now = os.clock()
			closeViews() -- inferred equivalent call
			PixelArt.noteMatch()
			applyFont() -- inferred equivalent call
			v4 = Match.new(v7, {
				onLobby = leaveMatch,
				onReady = function()
					request:FireServer("Ready")
				end
			})

			logSwitch("Match", now)
			LowEnd.hold()
			DevPanel.setMode("Match", {
				raid = v7.raid ~= nil
			})
			SheetWarm.warmClass(false)
			SheetWarm.warmTheme(nil)
			SheetWarm.warmRaid(v7.raid ~= nil)
			hideLoading()
			reportReady() -- inferred equivalent call
		elseif v6 == "Profile" then
			Settings.load(v7.settings)
			Look.load(v7.look)
		elseif v6 == "Gather" then
			if not v4 then
				v:setStatus(not (v7.need > 1) and "Getting ready" or `Waiting for your squad {v7.have}/{v7.need}`)
			end
		elseif v6 == "ToLobby" then
			print(`[Loading] returning to camp ({string.format("%.1f", time())}s)`)
			closeViews() -- inferred equivalent call
			showLoading("Returning to camp") -- inferred equivalent call
		elseif v6 == "LoadStage" then
			onLoadStage(v7) -- inferred equivalent call
		elseif v4 then
			v4:onEvent(v6, v7)
		end
	end
end)

fn = function(buf: buffer)
	if v4 then
		v4:onSnapshot(buf)
	end
end

NoticeBanner.start({
	scene = function(): string
		if v4 then
			return "match"
		end

		return if v3 then "camp" else "none"
	end,
	isLoading = function()
		return v:isUp()
	end,
	bannerUp = function()
		return v4 ~= nil and v4.hud ~= nil and v4.hud:isBannerUp()
	end,
	overlayUp = function()
		if not v4 then
			return false
		end

		local results = v4.results

		if results and results.root and results.root.Visible then
			return true
		end

		return v4.cardPicker ~= nil and v4.cardPicker:isOpen()
	end
})

Net.get("Announce").OnClientEvent:Connect(NoticeBanner.show)

task.spawn(function()
	local shownAt = nil
	local lastTime = 0
	local count2 = 0
	local v6 = false

	while true do
		task.wait(1)

		if v:isUp() then
			if v.shownAt ~= shownAt then
				shownAt = v.shownAt
				lastTime = 0
				count2 = 0
				v6 = false
			end

			local v7 = os.clock() - shownAt
			local v8 = v:isTeleporting() and 45 or 15

			if v8 <= v7 and os.clock() - lastTime >= 10 then
				lastTime = os.clock()
				count2 += 1

				loadLog(`still loading after {math.floor(v7)}s ({v.statusText or "Loading"}), asking the server again #{count2}`) -- inferred equivalent call

				request:FireServer("Resync")
			end

			if not v6 and v8 + 25 <= v7 then
				print(`[Loading] showing Rejoin ({string.format("%.1f", time())}s)`)

				v:showRejoin(function()
					print(`[Loading] rejoining ({string.format("%.1f", time())}s)`)

					local success2, result2 = pcall(
						TeleportService.Teleport,
						TeleportService,
						Places.start,
						Players.LocalPlayer
					)

					if not success2 then
						loadLog(`rejoin failed: {result2}`) -- inferred equivalent call
					end
				end)
				v6 = true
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
		return v4
	end)
end

RunService.RenderStepped:Connect(function(dt)
	local lastTime = os.clock()

	if v3 then
		v3:update(dt)
	elseif v4 then
		v4:update(dt)
	end

	if isStudio and (v3 or v4) then
		script:SetAttribute("UpdateMs", (os.clock() - lastTime) * 1000)
	end
end)