local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Admins = require(ReplicatedStorage.Shared.Admins)
local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local Crates = require(ReplicatedStorage.Shared.Defs.Crates)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Towers = require(ReplicatedStorage.Shared.Defs.Towers)
local Mastery = require(ReplicatedStorage.Shared.Defs.Mastery)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Emotes = require(ReplicatedStorage.Shared.Defs.Emotes)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local MapGeometry = require(ReplicatedStorage.Shared.MapGeometry)
local Net = require(ReplicatedStorage.Shared.Net)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Profiler = require(ReplicatedStorage.Shared.Util.Profiler)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Store = require(ReplicatedStorage.Shared.Defs.Store)

local Controls = require(script.Parent.Match.Controls)
local DashViews = require(script.Parent.Match.DashViews)
local Effects = require(script.Parent.Effects)
local Gamepad = require(script.Parent.Gamepad)
local Haptics = require(script.Parent.Haptics)
local InputMode = require(script.Parent.InputMode)
local Ground = require(script.Parent.Ground)
local Music = require(script.Parent.Music)
local PixelArt = require(script.Parent.PixelArt)
local Season = require(ReplicatedStorage.Shared.Defs.Season)
local LowEnd = require(script.Parent.LowEnd)
local SheetWarm = require(script.Parent.Pixel.SheetWarm)
local Sounds = require(script.Parent.Sounds)
local Themes = require(script.Parent.Themes)
local View = require(script.Parent.View)
local Armory = require(script.Parent.UI.Armory)
local ClassShop = require(script.Parent.UI.ClassShop)
local ClassSelect = require(script.Parent.UI.ClassSelect)
local CratesWindow = require(script.Parent.UI.CratesWindow)
local EventHallCard = require(script.Parent.UI.EventHallCard)
local PetEggs = require(script.Parent.UI.PetEggs)
local PetsWindow = require(script.Parent.UI.PetsWindow)
local Create = require(script.Parent.UI.Create)
local Kit = require(script.Parent.UI.Kit)
local EventsWindow = require(script.Parent.UI.EventsWindow)
local Invite = require(script.Parent.Invite)
local QuestsWindow = require(script.Parent.UI.QuestsWindow)
local Leaderboard = require(script.Parent.UI.Leaderboard)
local FeedbackWindow = require(script.Parent.UI.FeedbackWindow)
local NewsWindow = require(script.Parent.UI.NewsWindow)
local Profile = require(script.Parent.UI.Profile)
local Purchases = require(script.Parent.Purchases)
local Recoil = require(script.Parent.Pixel.Recoil)
local Settings = require(script.Parent.Settings)
local StoreWindow = require(script.Parent.UI.StoreWindow)
local SettingsWindow = require(script.Parent.UI.SettingsWindow)
local ShopParts = require(script.Parent.UI.ShopParts)
local Style = require(script.Parent.UI.Style)
local PlayerList = require(script.Parent.UI.PlayerList)
local Toast = require(script.Parent.UI.Toast)
local FirstSteps = require(script.FirstSteps)
local RejoinCard = require(script.RejoinCard)
local LastRunCard = require(script.LastRunCard)
local TopBar = require(script.Parent.UI.TopBar)
local FriendsOnline = require(script.Parent.FriendsOnline)
local UpgradeShop = require(script.Parent.UI.UpgradeShop)
local Wardrobe = require(script.Parent.UI.Wardrobe)

local Avatars = require(script.Avatars)
local EmotePicker = require(script.EmotePicker)
local ThumbPops = require(script.ThumbPops)
local HallOfFame = require(script.HallOfFame)
local RaidRanks = require(script.RaidRanks)
local RaidSetup = require(script.RaidSetup)
local LobbyHud = require(script.LobbyHud)
local PlayerCard = require(script.PlayerCard)
local SquadCard = require(script.SquadCard)
local Npcs = require(script.Npcs)
local PartyPanel = require(script.PartyPanel)
local RaidPanel = require(script.RaidPanel)
local HolidayShop = require(script.Parent.UI.HolidayShop)
local HolidayTab = require(script.Parent.UI.HolidayTab)
local PendingMenu = require(script.Parent.UI.PendingMenu)
local StarterDealWindow = require(script.Parent.UI.StarterDealWindow)
local FirstWeekWindow = require(script.Parent.UI.FirstWeekWindow)
local FirstWeek = require(ReplicatedStorage.Shared.Defs.FirstWeek)
local TowerSummary = require(script.Parent.UI.TowerSummary)
local RaidShop = require(script.Parent.UI.RaidShop)
local MerchantWindow = require(script.Parent.UI.MerchantWindow)
local MerchantChip = require(script.MerchantChip)
local RestartChip = require(script.RestartChip)
local MerchantClock = require(script.Parent.MerchantClock)
local PlayPicker = require(script.Parent.UI.PlayPicker)
local PlazaView = require(script.PlazaView)
local Range = require(script.Range)
local Seats = require(script.Seats)

local set = { [Enum.KeyCode.LeftShift] = true, [Enum.KeyCode.RightShift] = true }

local function clampCamera(value: number, p: number, p2: number, p3: number, p4: number, p5: number?) -- 2 equivalent calls inferred from this helper
	local v = p - p4 + p3 / 2
	local v2 = p2 + (p5 or p4) - p3 / 2

	if v2 < v then
		return (p + p2) / 2
	end

	return (math.clamp(value, v, v2))
end

local function hasNew(p, p2: string): boolean -- 3 equivalent calls inferred from this helper
	return p ~= nil and typeof(p[p2]) == "table" and next(p[p2]) ~= nil
end

local function raidLocked(p): boolean
	if Raid.on() then
		local RunService2 = game:GetService("RunService")

		if RunService2:IsStudio() and workspace:GetAttribute("RaidLockPreview") == true then
			return true
		end
	end

	if Raid.on() and not Raid.devOpen(Admins.canCheat(Players.LocalPlayer)) then
		return (p and p.bestWave or 0) < Raid.unlockWave
	end

	return false
end

local function refreshNpcDots(npcs, p)
	npcs:setDot("Armory", hasNew(p, "newGuns")) -- inferred equivalent call
	npcs:setDot("ClassShop", hasNew(p, "newClasses")) -- inferred equivalent call
	npcs:setDot("Wardrobe", hasNew(p, "newCostumes")) -- inferred equivalent call

	local total = 0
	local pets = p and p.pets

	if typeof(pets) == "table" and typeof(pets.eggs) == "table" then
		for _, egg in pets.eggs do
			if typeof(egg) == "number" then
				total += egg
			end
		end
	end

	npcs:setDot("Pets", total > 0)
	npcs:setDot("Eggs", total > 0)

	npcs:setDot("HolidayShop", HolidayTab.hasDot(p))
end

local Lobby = {}
Lobby.__index = Lobby

function Lobby.new(data)
	local object = setmetatable({}, Lobby)

	local v = { at = os.clock(), list = {} }
	local function buildMark(p: string)
		local now = os.clock()
		table.insert(v.list, `{p} {string.format("%.1f", (now - v.at) * 1000)}`)
		v.at = now
	end
	object.slot = data.slot

	object.builtPhase = CampEvent.state(workspace:GetServerTimeNow()) or "none"
	object.profile = data.profile
	Settings.load(data.profile.settings)
	Music.play("LobbyMusic")
	Music.warm({ "TowerMusic" })
	object.geometry = MapGeometry.new(Plaza)
	object.remote = Net.get("ClientState")
	object.connections = {}
	object.time = 0

	object.boards = {}

	object.me = {
		x = data.x,
		y = data.y,
		facing = 1,
		moving = false,
		seated = false,
		bench = nil,
		heli = nil
	}
	local onboarding = data.profile and data.profile.onboarding
	local celebrate = onboarding and onboarding.celebrate or {}

	if table.find(celebrate, "Welcome") or table.find(celebrate, "WelcomeDressed") then
		for _, v2 in Plaza.props do
			if v2.kind == "ClassHall" then
				object.introPan = { x = v2.x, y = v2.y, time = 0 }
			end
		end
	end

	object.sendTimer = 0

	local theme = Themes[Plaza.theme]

	object.view = View.new({
		vignette = PixelArt.enabled() and 1 or 0.8
	})
	object.view:setBackgroundColor(theme.background)

	if PixelArt.enabled() then
		local Sprites = require(script.Parent.Pixel.Sprites)
		local Shared = Sprites.shared()

		local Render = require(script.Parent.Pixel.Render)
		object.pixelRender = Render.attach(object.view, Shared.unit, Shared.data.zoom, 1.3)

		object.campTheme = Season.campTheme(workspace:GetServerTimeNow())
		Shared:setTheme(object.campTheme)

		if object.campTheme == "winter" then
			object.geometry:setExtraSolids("winter", Plaza.winterSolids())
		end
	end

	object:updateEventSolids(0)
	object.ground = Ground.new(object.view.layers.Ground, theme)
	object.plaza = PlazaView.new(object)

	if object.plaza.pixel then
		function object.ground.update() end
	end

	object.effects = Effects.new(object)

	if object.pixelRender then
		local Sprites = require(script.Parent.Pixel.Sprites)
		local Shared = Sprites.shared()
		local Fx = require(script.Parent.Pixel.Fx)
		local pixelFx = Fx.new(Shared, object)
		object.pixelFx = pixelFx
		local FxBits = require(script.Parent.Pixel.FxBits)
		object.pixelBits = FxBits.new(pixelFx)
		object.pixelBits:install(object.effects)
	end

	object.avatars = Avatars.new(object)
	local now = os.clock()
	table.insert(v.list, `view+plaza {string.format("%.1f", (now - v.at) * 1000)}`)
	v.at = now

	object.controls = Controls.new(object.view.hudGui, object.connections, { moveOnly = true })
	local function openMenu(p: string, ...)
		object:openMenu(p, ...)
	end

	ShopParts.setGetMoney(function(p: number)
		object:openMenu("Store", "Money", nil, p)
	end, function()
		return object.profile
	end)

	object.hud = LobbyHud.new(object, {
		openMenu = openMenu,
		toggleMenu = function(p: string)
			object:toggleMenu(p)
		end,
		goToPads = function()
			object:play()
		end,
		goToRaid = function()
			object:goToRaid()
		end,
		isRaidLocked = function()
			return object:isRaidLocked()
		end,
		toggleEmotes = function()
			object:toggleEmotes()
		end
	})

	object.party = PartyPanel.new(object)
	object.squadCard = SquadCard.new(object.hud.root, function()
		return object:cardBlocked()
	end)
	local raidSetup

	if Raid.on() then
		raidSetup = RaidSetup.new(object)
	end

	object.raidSetup = raidSetup
	object.raidQueue = RaidPanel.new(object)
	object.playerList = PlayerList.new(object.connections, {
		friends = true,
		onRow = function(p)
			object.playerCard:openEntry(p)
		end,
		rowBlock = function(p)
			return object.playerCard:entryBlock(p)
		end
	})

	object.menuGui = Create("ScreenGui", {
		Name = "LobbyMenus",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 12,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	object.toast = Toast.new(object.menuGui, object.connections, function(): boolean
		return object:getOpenMenu() ~= nil
	end, function()
		local hud = object.hud
		local v2

		if object.party.inParty then
			v2 = object.party:footprint().Y
		end

		return hud:toastBottom(v2)
	end)
	local now2 = os.clock()
	table.insert(v.list, `hud+panels {string.format("%.1f", (now2 - v.at) * 1000)}`)
	v.at = now2

	object.menuFactories = {}
	object.menuOrder = {}
	local function menu(p: string, fn) -- 23 equivalent calls inferred from this helper
		object.menuFactories[p] = fn
		table.insert(object.menuOrder, p)
	end
	object.menus = setmetatable({}, {
		__index = function(_, p)
			return object:buildMenu(p)
		end
	})

	local function fn()
		return StoreWindow.new(object.menuGui, object)
	end

	menu("Store", fn) -- inferred equivalent call

	local function fn2()
		return EventsWindow.new(object.menuGui, object)
	end

	menu("Events", fn2) -- inferred equivalent call

	local function fn3()
		return QuestsWindow.new(object.menuGui, object)
	end

	menu("Quests", fn3) -- inferred equivalent call

	local function fn4()
		local v2 = if ClassSelect.on() then ClassSelect else ClassShop
		return v2.new(object.menuGui, object)
	end

	menu("ClassShop", fn4) -- inferred equivalent call

	local function fn5()
		return Armory.new(object.menuGui, object)
	end

	menu("Armory", fn5) -- inferred equivalent call

	local function fn6()
		return UpgradeShop.new(object.menuGui, object)
	end

	menu("UpgradeShop", fn6) -- inferred equivalent call

	local function fn7()
		return Wardrobe.new(object.menuGui, object.connections, object.profile, {
			full = true,
			notify = function(p: string, color: Color3)
				if object.toast then
					object.toast:show(p, color)
				end
			end
		})
	end

	menu("Wardrobe", fn7) -- inferred equivalent call

	local function fn8()
		return NewsWindow.new(object.menuGui, object)
	end

	menu("News", fn8) -- inferred equivalent call

	local function fn9()
		return Profile.new(object.menuGui, object)
	end

	menu("Profile", fn9) -- inferred equivalent call

	local function fn10()
		return Leaderboard.new(object.menuGui, object)
	end

	menu("Leaderboard", fn10) -- inferred equivalent call

	local function fn11()
		return SettingsWindow.new(object.menuGui, object)
	end

	menu("Settings", fn11) -- inferred equivalent call

	local function fn12()
		return FeedbackWindow.new(object.menuGui, object)
	end

	menu("Feedback", fn12) -- inferred equivalent call

	local function fn13()
		return StarterDealWindow.new(object.menuGui, object)
	end

	menu("StarterDeal", fn13) -- inferred equivalent call

	if FirstWeek.on() then
		local function fn14()
			return FirstWeekWindow.new(object.menuGui, object)
		end

		menu("FirstWeek", fn14) -- inferred equivalent call
	end

	if Raid.on() then
		local function fn14()
			return RaidShop.new(object.menuGui, object)
		end

		menu("RaidShop", fn14) -- inferred equivalent call

		local function fn15()
			return PlayPicker.new(object.menuGui, object)
		end

		menu("PlayPicker", fn15) -- inferred equivalent call
	end

	local masteryTree = script.Parent.UI:FindFirstChild("MasteryTree")

	if Mastery.isEnabled() and masteryTree then
		function object.menuFactories.Mastery()
			local module = require(masteryTree)
			return module.new(object.menuGui, object)
		end

		table.insert(object.menuOrder, "Mastery")
	end

	if MerchantClock.on() or Admins.canCheat(Players.LocalPlayer) then
		local function fn14()
			return MerchantWindow.new(object.menuGui, object)
		end

		menu("Merchant", fn14) -- inferred equivalent call
		object.merchantChip = MerchantChip.new(object)
	end

	object.restartChip = RestartChip.new(object)

	if Crates.available(Players.LocalPlayer) then
		local function fn14()
			return CratesWindow.new(object.menuGui, object)
		end

		menu("Crates", fn14) -- inferred equivalent call
	end

	if Plaza.eventHall then
		local function fn14()
			return EventHallCard.new(object.menuGui, object)
		end

		menu("EventHall", fn14) -- inferred equivalent call

		local function fn15()
			return HolidayShop.new(object.menuGui, object)
		end

		menu("HolidayShop", fn15) -- inferred equivalent call

		local function fn16()
			return TowerSummary.new(object.menuGui, object)
		end

		menu("TowerSummary", fn16) -- inferred equivalent call
	end

	if Pets.on() then
		local function fn14()
			return PetEggs.new(object.menuGui, object)
		end

		menu("Eggs", fn14) -- inferred equivalent call

		local function fn15()
			return PetsWindow.new(object.menuGui, object)
		end

		menu("Pets", fn15) -- inferred equivalent call
	end

	if RunService:IsStudio() and workspace:GetAttribute("EagerLoadOld") == true then
		for _, v2 in object.menuOrder do
			object:buildMenu(v2, true)
		end
	end

	local function isBusy()
		return object:getOpenMenu() ~= nil or (object.party:isSetupOpen() or object.tower ~= nil)
	end

	local now3 = os.clock()
	table.insert(v.list, `windows {string.format("%.1f", (now3 - v.at) * 1000)}`)
	v.at = now3

	object.npcs = Npcs.new(object, {
		open = function(self: string, p, ...)
			if self == "Leaderboard" and object.hall and object.hall:owns(p) then
				openMenu("Leaderboard", p, object.hall:viewMap(p), "hall")
			elseif self == "ClanHallSoon" then
				object.toast:show("Clans are coming soon!", Style.color.accent)
				Net.get("Request"):FireServer("GuideLog", "Tease:ClanHall")
			elseif self == "ClanKeeperSoon" then
				object:clanKeeperTalk()
				Net.get("Request"):FireServer("GuideLog", "Tease:ClanKeeper")
			elseif self == "EventHall" and CampEvent.state(workspace:GetServerTimeNow()) == "live" then
				openMenu("HolidayShop")
			else
				openMenu(self, p, ...)
			end
		end,
		isBusy = isBusy,
		play = function(): boolean
			if object.hud.mainRow.Visible and not object.range.active then
				object:play()
				return true
			end

			return false
		end,
		readyPlay = function(): boolean
			if not object.hud:isReadyShown() then
				return false
			end

			object.hud:readyChoice("play")
			return true
		end
	})

	object.hall = HallOfFame.new(object, {
		open = function(self: string, ...)
			if object:getOpenMenu() == nil and not object.party:isSetupOpen() and object.tower == nil then
				openMenu(self, ...)
			end
		end
	})

	object.raidRanks = RaidRanks.new(object.plaza, {
		open = function(self: string, ...)
			if object:getOpenMenu() == nil and not object.party:isSetupOpen() and object.tower == nil then
				openMenu(self, ...)
			end
		end,
		teamSize = function(p: number)
			object:setRaidTeam(p)
		end
	})

	function object.npcs.onActiveChanged(p: string?)
		if object.raidRanks then
			object.raidRanks:setNear(p == "RaidRanks")
		end

		if object.hall then
			object.hall:setNear(p)
		end
	end

	local now4 = os.clock()
	table.insert(v.list, `npcs+hall+raid {string.format("%.1f", (now4 - v.at) * 1000)}`)
	v.at = now4

	object.seats = Seats.new(object, { isBusy = isBusy })

	object.dashReadyAt = 0
	object.dashing = nil
	object.dashHost = object:createDashHost()
	object.dashViews = DashViews.new(object.dashHost)
	function object.controls.onDash()
		object:dash()
	end
	object.controls:createDashButton(object.hud.root, {
		right = Kit.ACTION_RIGHT,
		bottom = Kit.ACTION_BOTTOM,
		size = Kit.ACTION_SIZE
	})

	table.insert(object.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		if not gameProcessed and set[input.KeyCode] then
			object:dash()
		end
	end))

	object.emotes = EmotePicker.new(object, {
		anchor = object.hud.emoteAnchor,
		play = function(p: string)
			return object:playEmote(p)
		end,
		notify = function(p: string, flag: boolean)
			local toast = object.toast
			local v2

			if flag then
				v2 = Style.color.clear
			else
				v2 = Style.color.accent
			end

			toast:show(p, v2)
		end,
		canOpen = function(): boolean
			return object:getOpenMenu() == nil and not (object.range and object.range.active or object.tower)
		end
	})

	object.emotes:setThumbs(data.profile and data.profile.thumbs)
	object.thumbPops = ThumbPops.new(object)
	object.playerCard = PlayerCard.new(object)
	object.range = Range.new(object)

	TopBar.bind(object, {
		players = function()
			TopBar.setDot("players", false)
			object.playerList:toggle()
		end,
		friends = function()
			object.playerList:openFriends()
		end,
		settings = function()
			object:toggleMenu("Settings")
		end,
		profile = function()
			object:toggleMenu("Profile")
		end,
		quests = function()
			object:toggleMenu("Quests")
		end,
		news = function()
			object:toggleMenu("News")
		end,
		feedback = function()
			object:toggleMenu("Feedback")
		end,
		invite = function()
			Invite.prompt("Camp")
		end
	}, {
		menu = { "profile", "news", "players", "settings", "feedback" }
	})

	TopBar.setFriendLog(FriendsOnline.log)
	TopBar.setFriends(FriendsOnline.list())
	table.insert(object.connections, {
		Disconnect = FriendsOnline.onNew(TopBar.friendJoined)
	})
	local v2 = {}
	table.insert(object.connections, {
		Disconnect = FriendsOnline.onChanged(function(options)
			if #v2 == 0 then
				TopBar.setFriends(options)
				return
			end

			local clone = table.clone(v2)

			for _, v3 in options or {} do
				table.insert(clone, v3)
			end

			TopBar.setFriends(clone)
		end)
	})

	local RunService2 = game:GetService("RunService")

	if RunService2:IsStudio() then
		local Players2 = game:GetService("Players")
		local localPlayer = Players2.LocalPlayer
		table.insert(object.connections, localPlayer:GetAttributeChangedSignal("DevFriendChip"):Connect(function()
			local devFriendChip = localPlayer:GetAttribute("DevFriendChip")
			local v3, name = string.match(tostring(devFriendChip or ""), "^(%d+):(.+)$")

			if v3 then
				local v4 = { id = tonumber(v3), name = name }
				table.clear(v2)
				table.insert(v2, v4)
				table.insert(v2, {
					id = localPlayer.UserId > 0 and localPlayer.UserId or 1
				})
				TopBar.setFriends(v2)
				TopBar.friendJoined(v4)
			end
		end))
	end

	TopBar.setButtonVisible(object, "invite", Invite.available(function(flag: boolean)
		TopBar.setButtonVisible(object, "invite", flag)
	end))

	TopBar.setDot("quests", QuestsWindow.hasReward(data.profile))
	object.plaza:setQuestMark(QuestsWindow.hasReward(data.profile))
	object.plaza:setRaidLocked(raidLocked(data.profile), data.profile and data.profile.bestWave)
	object:onNewsSeen()

	table.insert(object.connections, Purchases.onPolicy(function()
		object:onNewsSeen()
	end))

	local disconnect = InputMode.onPress(function(p, flag: boolean, flag2: boolean)
		if flag and not flag2 then
			object:onPadPress(p)
		end
	end)
	table.insert(object.connections, { Disconnect = disconnect })

	object.hud:setProfile(data.profile)
	refreshNpcDots(object.npcs, data.profile)
	local now5 = os.clock()
	table.insert(v.list, `rest {string.format("%.1f", (now5 - v.at) * 1000)}`)
	v.at = now5

	object.rejoinCard = RejoinCard.new()
	object.lastRunCard = LastRunCard.new()
	object.firstSteps = FirstSteps.new(object)
	object.firstSteps:setProfile(data.profile)

	local v3, v4 = PendingMenu.take()

	if v3 then
		object.firstSteps.autoOpened = true
		task.delay(1.2, function()
			if object.menus and object.menus[v3] and not object.destroyed then
				object:openMenu(v3, v4)
			end
		end)
	end

	local now6 = os.clock()
	table.insert(v.list, `firstSteps {string.format("%.1f", (now6 - v.at) * 1000)}`)
	v.at = now6

	object.profiler = Profiler.new(script.Parent)

	for k, v5 in {
		Avatars = object.avatars,
		Dash = object.dashViews,
		Effects = object.effects,
		PixelFx = object.pixelFx,
		PixelBits = object.pixelBits,
		Seats = object.seats,
		Npcs = object.npcs,
		Plaza = object.plaza,
		Hall = object.hall,
		Party = object.party,
		FirstSteps = object.firstSteps,
		Range = object.range
	} do
		object.profiler:wrap(`camp{k}`, v5, "update")
	end

	object.profiler:wrap("campCamera", object, "updateCamera")
	object:updateCamera()

	local RunService3 = game:GetService("RunService")

	if RunService3:IsStudio() then
		local localPlayer = Players.LocalPlayer
		table.insert(object.connections, localPlayer:GetAttributeChangedSignal("DevOpenMenu"):Connect(function()
			local devOpenMenu = localPlayer:GetAttribute("DevOpenMenu")

			if typeof(devOpenMenu) == "string" and devOpenMenu ~= "" then
				local v5, id = string.match(devOpenMenu, "^([^:]+):?(.*)$")
				localPlayer:SetAttribute("DevOpenMenu", nil)

				if v5 == "TryAtRange" then
					object:tryAtRange(id, { menu = "UpgradeShop", id = id })
				elseif v5 then
					if id == "" then
						id = nil
					end

					object:openMenu(v5, id)
				end
			end
		end))

		table.insert(object.connections, localPlayer:GetAttributeChangedSignal("DevTower"):Connect(function()
			local devTower = localPlayer:GetAttribute("DevTower")

			if typeof(devTower) == "string" and devTower ~= "" then
				localPlayer:SetAttribute("DevTower", nil)
				object:enterTower(devTower)
			end
		end))
	end

	local now7 = os.clock()
	table.insert(v.list, `tail {string.format("%.1f", (now7 - v.at) * 1000)}`)
	v.at = now7

	local joined = table.concat(v.list, " | ")
	script:SetAttribute("LastCampBuild", joined)

	if RunService:IsStudio() and workspace:GetAttribute("CampBuildLog") == true then
		print(`[CampBuild] {joined}`)
	end

	return object
end

function Lobby:onPadPress(p)
	if self.tower or self.range:onPadPress(p) then
		return
	end

	if p == InputMode.PAD.menu then
		if not self:getOpenMenu() then
			self.hud:setMenuFocus(not self.hud.menuFocus)
		end
	elseif p == InputMode.PAD.players then
		self.playerList:toggle()
	elseif p == InputMode.PAD.settings and not Gamepad.isFocused() then
		TopBar.toggleMenu()
	elseif p == InputMode.PAD.profile and not Gamepad.isFocused() then
		self:toggleMenu("Profile")
	elseif p == InputMode.PAD.emote and not self:getOpenMenu() then
		self.emotes:toggle()
	elseif p == InputMode.PAD.dash and not (Gamepad.isFocused() or self.hud:readyBack()) then
		self:dash()
	end
end

function Lobby:createDashHost()
	local dashHost = {
		time = self.time,
		view = self.view,
		effects = self.effects,
		players = {
			getView = function(_, p: number)
				return self.avatars.views[p]
			end,
			startDash = function() end,
			setDashFlash = function() end,
			setDashPose = function(_, p: number, p2: number, p3: number)
				self.avatars:setDashPose(p, p2, p3)
			end
		}
	}

	function dashHost.volumeAt(_, p: number, p2: number)
		local v = p - self.me.x
		local v2 = p2 - self.me.y
		return (math.clamp(1 - math.sqrt(v * v + v2 * v2) / 900, 0, 1))
	end

	return dashHost
end

function Lobby:placeDash()
	local controls = self.controls
	local dash = controls.dash

	if not dash then
		return
	end

	local fire = controls.fire

	if fire and fire.base.Visible then
		controls:placeDash(fire, fire.lifted and "above" or "beside", false)
		return
	end

	local talk = self.npcs.talk

	if talk and talk.button.Visible then
		local position = talk.button.Position
		controls:placeDash({
			right = -position.X.Offset,
			bottom = -position.Y.Offset,
			size = Kit.ACTION_SIZE
		}, "beside", true)
	else
		local v = controls:fireSlot()
		local v2 = (v.size - dash.size) / 2
		local right = v.right + v2
		controls:placeDash({
			right = right,
			bottom = self.hud:liftAboveRow(right, v.bottom + v2, dash.size),
			size = dash.size
		}, "corner", true)
	end
end

function Lobby:canDash()
	local me = self.me
	local v = not (me.seated or me.bench or me.boarding)

	if v then
		if self:getOpenMenu() == nil then
			return not (self.party:isSetupOpen() or self.tower)
		end

		return false
	end

	return v
end

function Lobby:dash()
	local me = self.me

	if self.dashing or os.clock() < self.dashReadyAt or not self:canDash() then
		return
	end

	local move, v = self.controls:getMove()
	local v2 = math.sqrt(move * move + v * v)
	local dx, dy

	if v2 < 0.001 then
		local v3

		if self.range.active then
			v3 = self.range.aim
		else
			v3 = me.facing == 1 and 0 or 3.141592653589793
		end

		dx = math.cos(v3)
		dy = math.sin(v3)
	else
		dx = move / v2
		dy = v / v2
	end

	local dash = Player.dash
	local toX, toY = self.geometry:walkLine(me.x, me.y, dx, dy, dash.distance, Player.radius, 8)

	if (toX - me.x) ^ 2 + (toY - me.y) ^ 2 < 16 then
		return
	end

	self.dashing = {
		fromX = me.x,
		fromY = me.y,
		toX = toX,
		toY = toY,
		start = self.time
	}
	self.dashReadyAt = os.clock() + dash.cooldown

	if math.abs(dx) > 0.1 then
		me.facing = dx > 0 and 1 or -1
	end

	Net.get("Request"):FireServer("Dash", { x = me.x, y = me.y, dx = dx, dy = dy })
	self.dashHost.time = self.time
	self.dashViews:play(self.slot, me.x, me.y, toX, toY, true)
end

function Lobby:onNewsSeen()
	TopBar.setDot("news", NewsWindow.hasUnread(self.profile))
end

function Lobby:toggleEmotes()
	if self.range.active then
		return
	end

	if self.emotes.isOpen then
		self.emotes:close()
		return
	end

	local openMenu = self:getOpenMenu()

	if openMenu then
		openMenu:close()
	end

	self.emotes:show()
end

function Lobby:playEmote(p: string): boolean
	if self.range.active then
		return false
	end

	local now = os.clock()

	if now - (self.emoteAt or -1e999) < Emotes.gap then
		return false
	end

	self.emoteAt = now
	self.avatars:playEmote(self.slot, p)
	Net.get("Request"):FireServer("Emote", p)
	return true
end

local function boardCache(p, p2: string, value: number?, value2: string?) -- 2 equivalent calls inferred from this helper
	local formatted = `{p2}:{value or "current"}:{value2 or "all"}`
	local v = p.boards[formatted]

	if not v then
		v = { data = nil, at = -1e999, askedAt = -1e999 }
		p.boards[formatted] = v
	end

	return v
end

function Lobby.leaderboardData(p, p2: string, value: number?, value2: string?)
	return boardCache(p, p2, value, value2).data -- inferred equivalent call
end

function Lobby.requestLeaderboard(p, board: string, season: number?, value: string?, from: string?)
	local v = boardCache(p, board, season, value) -- inferred equivalent call
	local now = os.clock()

	if now - v.at < 30 or now - v.askedAt < 3 then
		return
	end

	v.askedAt = now
	Net.get("Request"):FireServer("Leaderboard", {
		board = board,
		season = season,
		map = value,
		from = from
	})
end

local v = {
	Store = "Shop",
	StarterDeal = "Shop",
	Armory = "Guns",
	UpgradeShop = "Upgrades",
	ClassShop = "Classes",
	Mastery = "Classes",
	Wardrobe = "Outfits",
	Crates = "Crates",
	Pets = "Pets",
	Eggs = "Pets",
	Events = "Events",
	Quests = "Quests"
}

function Lobby:openMenu(p: string, ...)
	local v2 = self.menus[p]

	if not v2 then
		return
	end

	self.controls:release()

	if self.emotes then
		self.emotes:close()
	end

	for k, v3 in self.menus do
		if k ~= p and v3:isOpen() then
			v3:close()
		end
	end

	v2:open(...)

	local v3 = v[p]

	if v3 then
		Net.get("Request"):FireServer("LastAction", v3)
	end
end

function Lobby:openMastery(p: string)
	self:openMenu("Mastery", p)
end

function Lobby.masteryRequest(_, p: string, p2)
	Net.get("Request"):FireServer(`Mastery{p}`, p2)
end

function Lobby:toggleMenu(p: string)
	local v2 = self.menus[p]

	if v2 and v2:isOpen() then
		v2:close()
	else
		self:openMenu(p)
	end
end

function Lobby:play()
	local openMenu = self:getOpenMenu()

	if openMenu then
		openMenu:close()
	end

	if self.menus.PlayPicker and Plaza.raid and not (self:isRaidLocked() or self.me.seated or self.me.boarding) then
		self:openMenu("PlayPicker")
	else
		self:playSurvival()
	end
end

function Lobby:playSurvival()
	Net.get("Request"):FireServer("GoToPads")
end

function Lobby.playRaid(_)
	Net.get("Request"):FireServer("RaidJoin")
end

function Lobby:goToRaid()
	if not Plaza.raid then
		return
	end

	local openMenu = self:getOpenMenu()

	if openMenu then
		openMenu:close()
	end

	Net.get("Request"):FireServer("GoToRaid")
end

function Lobby:isRaidLocked()
	return raidLocked(self.profile)
end

function Lobby:tryAtRange(p: string, p2)
	local reforge = self.profile.reforge
	local pending = reforge and reforge.pending

	if pending and pending.gun == p then
		self.toast:show("Choose Keep or Swap first", Style.color.accent)
		return
	end

	local openMenu = self:getOpenMenu()

	if openMenu then
		openMenu:close()
	end

	self.range:expectTry(p, p2)
	Net.get("Request"):FireServer("RangeTry", p)
end

function Lobby:getOpenMenu()
	for _, v2 in self.menus do
		if v2:isOpen() then
			return v2
		end
	end

	return nil
end

function Lobby:cardBlocked()
	local v2

	if self.tower == nil and self.me.boarding ~= true and self:getOpenMenu() == nil then
		v2 = self.party:isSetupOpen() or self.raidSetup ~= nil and self.raidSetup:isOpen() or self.playerList:isOpen()

		if not v2 then
			if self.firstSteps == nil then
				return false
			end

			return (self.firstSteps:cardShown())
		end
	else
		return true
	end

	return v2
end

function Lobby:onSnapshot(buf: buffer)
	local avatars = self.avatars
	local range = self.range

	if typeof(buf) ~= "buffer" then
		return
	end

	local v2 = {}
	local success, result = pcall(
		Snapshot.decodeLobby,
		buf,
		function(p: number, p2: number, p3: number, p4: number, p5: number?, p6: number?)
			table.insert(v2, { p, p2, p3, p4, p5, p6 })
		end
	)

	if success then
		for _, v3 in v2 do
			avatars:apply(v3[1], v3[2], v3[3], v3[4])
			range:apply(v3[1], v3[4], v3[5], v3[6])
		end
	elseif not self.badSnapshotWarned then
		self.badSnapshotWarned = true
		warn(`[Lobby] dropped a bad lobby snapshot ({buffer.len(buf)} bytes): {result}`)
	end
end

function Lobby:onEvent(p: string, profile)
	if p == "LobbyRoster" then
		self.rosterBySlot = {}

		for _, v2 in profile do
			self.rosterBySlot[v2.slot] = v2
		end

		self.avatars:setRoster(profile)
		self.playerList:setEntries(profile)
		self.playerCard:setRoster(profile)
		self.plaza:setRosterLooks(profile)
	elseif p == "SquadAsk" then
		if typeof(profile) == "table" and profile.from then
			self.squadCard:show("ask", profile)
		end
	elseif p == "ThumbsUp" then
		self.playerCard:onThumbs(profile)
		self.emotes:setThumbs(self.profile and self.profile.thumbs)
	elseif p == "ThumbPop" then
		self.thumbPops:pop(profile.slot)
	elseif p == "FriendStatus" then
		self.playerList:setFriendStatus(profile)
	elseif p == "TowerStart" then
		self:enterTower(profile.id, profile)
	elseif p == "SleighDeparture" or p == "SleighArrival" then
		self:onSleigh(p, profile)
	elseif p == "TowerEnd" then
		self:leaveTower()
		local me = self.me
		local me2 = self.me
		local x = profile.x
		local y = profile.y
		me.x = x
		me2.y = y
		self.me.moving = false
		self:updateCamera()

		if typeof(profile.summary) == "table" and self.menus.TowerSummary then
			local summary = profile.summary
			task.delay(1.1, function()
				if self.menuGui and self.menuGui.Parent and not self.tower then
					self:openMenu("TowerSummary", summary)
				end
			end)
		end
	elseif p == "TowerPeers" or p == "TowerBest" or p == "TowerGift" or p == "TowerWarp" then
		if self.tower and self.tower.onEvent then
			self.tower:onEvent(p, profile)
		end
	elseif p == "RaidQueue" then
		self.raidQueue:onQueue(profile)
	elseif p == "RaidMatched" then
		self.raidQueue:onMatched(profile)
	elseif p == "RaidPad" then
		self.plaza:setRaidPad(profile)
	elseif p == "HeliDeparture" then
		if table.find(profile.slots or {}, self.slot) then
			self.me.boarding = true
			self.me.moving = false
			self.dashing = nil
			self.controls:release()
		end

		self.plaza:heliDeparture(profile)
		self.avatars:board(profile.slots or {}, self.plaza:heliBoardDelay())
	elseif p == "Zones" then
		self.plaza:setZones(profile)
		self.party:setZones(profile)
	elseif p == "Teleport" then
		self.dashing = nil
		local me = self.me
		local me2 = self.me
		local x = profile.x
		local y = profile.y
		me.x = x
		me2.y = y
		self.me.moving = false
		self:updateCamera()
		Sounds.play("UIOpen")
	elseif p == "Seat" then
		self.dashing = nil
		local me = self.me
		local me2 = self.me
		local x = profile.x
		local y = profile.y
		me.x = x
		me2.y = y
		self.me.facing = profile.facing
		self.me.moving = false
		self.me.seated = true
		self.me.bench = profile.bench
		self.me.heli = profile.heli == true

		if self.me.heli then
			SheetWarm.warmRaid(true)
		end

		if profile.bench then
			self.seats:onSeated()
		end

		self.controls:release()
		self:updateCamera()
		Sounds.play("Place", 0.6, 1.3)
	elseif p == "Unseat" then
		self.dashing = nil
		local me = self.me
		local me2 = self.me
		local x = profile.x
		local y = profile.y
		me.x = x
		me2.y = y
		self.me.seated = false
		self.me.bench = nil

		if self.me.heli then
			SheetWarm.warmRaid(false)
		end

		self.me.heli = nil
		self.seats:onUnseated()
		self:updateCamera()
	elseif p == "RangeTry" then
		self.range:onTry(profile)
	elseif p == "Benches" then
		self.seats:setTaken(profile)
	elseif p == "Dash" then
		if profile.slot ~= self.slot then
			self.dashHost.time = self.time
			self.dashViews:play(profile.slot, profile.x, profile.y, profile.toX, profile.toY, false)
		end
	elseif p == "Leaderboard" then
		local board = profile.board or "wave"
		local v2

		if not profile.current then
			v2 = profile.season
		end

		local formatted = `{board}:{v2 or "current"}:{profile.map or "all"}`
		local v3 = self.boards[formatted]

		if not v3 then
			v3 = { data = nil, at = -1e999, askedAt = -1e999 }
			self.boards[formatted] = v3
		end

		v3.data = profile
		v3.at = profile.status ~= "ok" and -1e999 or os.clock()
		self.menus.Leaderboard:setBoard(profile)

		if (board == "tower" or board == "towerHard") and self.tower and self.tower.setBoardData then
			self.tower:setBoardData(profile, board)
		end

		if board == "wave" and profile.current then
			self.menus.Profile:setBoard(profile)
		end
	elseif p == "HallOfFame" then
		self.hall:setData(profile)
	elseif p == "RaidRanks" then
		if self.raidRanks then
			self.raidRanks:setData(profile)
		end
	elseif p == "TrialDone" then
		self.firstSteps:setTrialDone(profile)
	elseif p == "RejoinOffer" then
		self.firstSteps:setRejoin(profile)
	elseif p == "AwayRun" then
		self.firstSteps:setAwayRun(profile)
	elseif p == "Emote" then
		self.avatars:playEmote(profile.slot, profile.id)
	elseif p == "RaidSetup" then
		if self.raidSetup then
			if typeof(profile) ~= "table" or not profile.off then
				self.raidSetup:open(profile)
			elseif self.raidSetup:isOpen() then
				self.raidSetup:close()
			end
		end
	elseif p == "ZoneSetup" then
		self.party:openSetup(profile.zone, profile.today, profile.cross)
	elseif p == "Profile" then
		self.profile = profile
		self.hud:setProfile(profile)
		refreshNpcDots(self.npcs, profile)
		ShopParts.onProfile(profile)
		TopBar.setDot("quests", QuestsWindow.hasReward(profile))
		self.plaza:setQuestMark(QuestsWindow.hasReward(profile))
		self.plaza:setRaidLocked(raidLocked(profile), profile and profile.bestWave)
		self:onNewsSeen()
		self.firstSteps:setProfile(profile)
		self.playerCard:setProfile(profile)
		self.emotes:setThumbs(profile.thumbs)
		self.range:onProfile()

		for _, v2 in self.menus do
			if v2.setProfile then
				v2:setProfile(profile)
			end
		end
	elseif p == "AchievementClaimed" then
		self.menus.Quests:onAchievementClaimed(profile)
	elseif p == "FirstWeekClaimed" then
		if self.menus.FirstWeek then
			self.menus.FirstWeek:onClaimed(profile)
		end
	elseif p == "QuestClaimed" then
		self.menus.Quests:onClaimed(profile)
	elseif p == "CodeResult" then
		self.menus.Settings:onCodeResult(profile, self.toast)
	elseif p == "FeedbackResult" then
		self.menus.Feedback:onResult(profile)
	elseif p == "CrateResults" then
		if self.menus.HolidayShop and self.menus.HolidayShop:onResults(profile) then
			return
		end

		if self.menus.Crates then
			self.menus.Crates:onResults(profile)
		end
	elseif p == "CrateFailed" then
		if self.menus.HolidayShop and self.menus.HolidayShop:onFailed(profile) then
			return
		end

		if self.menus.Crates and self.menus.Crates.onFailed then
			self.menus.Crates:onFailed(profile)
		end
	elseif p == "RestartSoon" then
		RestartChip.set(profile.at, profile.failed)

		if self.restartChip then
			self.restartChip:refresh()
		end
	elseif p == "Announcement" then
		local rarity = Guns.rarities[profile.rarity or ""]
		local toast = self.toast
		local message = profile.message
		local v2

		if rarity then
			v2 = rarity.color
		else
			v2 = Style.color.accent
		end

		toast:show(message, v2)
		Sounds.play("ComboTier", 0.6, 1.3)
	elseif p == "AccountResult" then
		if profile.kind == "Purchase" and profile.item then
			local v2 = Store.get(profile.item)

			local firstGift = profile.firstGift

			if not firstGift then
				if typeof(profile.extra) == "table" then
					firstGift = profile.extra.firstGift or nil
				else
					firstGift = nil
				end
			end

			local v3 = firstGift and "+ Bunny Ears (first purchase gift)! Find it in Outfits" or nil

			if v3 and (v2 and v2.lootSeries and self.menus.Crates or v2 and v2.petEggs and self.menus.Eggs) then
				task.delay(1.5, function()
					if self.toast then
						self.toast:show(v3, Style.color.accent)
					end
				end)
			end

			if v2 and v2.lootSeries and self.menus.Crates then
				self:openMenu("Crates", v2.lootSeries, v2.lootCount)
				Sounds.play("Purchase")
				Haptics.play("notify", 1)
			elseif v2 and v2.petEggs and self.menus.Eggs then
				self:openMenu("Eggs", "Star", v2.petEggs)
				Sounds.play("Purchase")
				Haptics.play("notify", 1)
			else
				local store = self.menus.Store
				local item = profile.item
				local v4

				if v3 then
					v4 = (profile.message or "") .. "\n" .. v3
				else
					v4 = profile.message
				end

				store:celebrate(item, v4)
			end
		else
			if
				profile.kind == "Notice"
				and self.merchantChip
				and typeof(profile.message) == "string"
				and string.sub(profile.message, 1, 20) == "The Mystery Merchant"
				and self.merchantChip:announce(profile.message)
			then
				return
			end

			if
				profile.kind == "MerchantBuy"
				and profile.ok
				and self.menus.Merchant
				and self.menus.Merchant:onBought(profile)
			then
				Sounds.play("Buy")
				return
			end

			if profile.kind == "UpgradeWeapon" or profile.kind == "UpgradeGear" then
				self.menus.UpgradeShop:onUpgradeResult()
			end

			if
				(profile.kind == "ReforgeRoll" or profile.kind == "ReforgePick")
				and self.menus.UpgradeShop:onReforgeResult(profile)
				and profile.ok
			then
				return
			end

			if
				profile.kind == "RaidShop"
				and profile.ok
				and self.menus.RaidShop
				and self.menus.RaidShop:onBought(profile)
			then
				Sounds.play("Purchase")
				Haptics.play("notify", 1)
			else
				if
					string.sub(profile.kind or "", 1, 7) == "Mastery"
					and self.menus.Mastery
					and self.menus.Mastery.onResult
				then
					self.menus.Mastery:onResult(profile)
				end

				if string.sub(profile.kind or "", 1, 3) == "Pet" then
					for _, v2 in self.menus do
						if typeof(v2) == "table" and v2.onPetResult then
							v2:onPetResult(profile)
						end
					end
				end

				if profile.message == nil then
					return
				end

				if
					not profile.reforgeUnlocked
					or not self.menus.UpgradeShop:isOpen()
					or string.find(profile.message, "GOAL", 1, true)
				then
					local toast = self.toast
					local message = profile.message
					local v2

					if profile.ok then
						v2 = Style.color.clear
					else
						v2 = Style.color.deny
					end

					toast:show(message, v2)
				end

				if profile.kind ~= "SeasonClaim" then
					Sounds.play(profile.ok and (profile.kind == "Claim" and "RewardPop" or profile.kind == "Notice" and "Ping" or "Buy") or "Denied")
				end

				if profile.ok then
					Haptics.play("notify", 0.5)
				end
			end
		end
	end
end

local _ = { after = 10, lead = 300, low = 60 }

function Lobby:warmNextTheme()
	if not self.pixelRender or self.time < 10 then
		return
	end

	local v2 = LowEnd.low() and 60 or 300
	local campTheme = Season.campTheme(workspace:GetServerTimeNow() + v2)
	local warmTheme = SheetWarm.warmTheme

	if campTheme == self.campTheme then
		campTheme = nil
	end

	warmTheme(campTheme)
end

function Lobby:updateEventSolids(p: number)
	self.eventSolidsWait = (self.eventSolidsWait or 0) - p

	if self.eventSolidsWait > 0 then
		return
	end

	self.eventSolidsWait = 1
	self:warmNextTheme()
	local eventSolidsPhase = CampEvent.state(workspace:GetServerTimeNow()) or "none"

	if eventSolidsPhase ~= self.eventSolidsPhase then
		self.eventSolidsPhase = eventSolidsPhase
		self.geometry:setExtraSolids("event", Plaza.eventPhaseSolids(eventSolidsPhase))
	end
end

function Lobby.campStale(p): boolean
	return (CampEvent.state(workspace:GetServerTimeNow()) or "none") ~= p.builtPhase
end

function Lobby:update(p: number)
	local v2 = math.min(p, 0.1)
	self.time += v2
	self:updateEventSolids(v2)
	self.squadCard:update(v2)
	self.playerCard:update(v2)
	local me = self.me

	if self.tower then
		local openMenu = self:getOpenMenu()

		if openMenu and openMenu.update then
			openMenu:update(v2)
		end

		local success, result = pcall(self.tower.update, self.tower, v2)

		if not (success or self.towerErrorWarned) then
			self.towerErrorWarned = true
			warn("[Tower] update failed (shown once): " .. tostring(result))
		end

		self.profiler:frame(v2)
	else
		local v3 = 0
		local v4 = 0
		local openMenu = self:getOpenMenu()

		if openMenu then
			if openMenu.update then
				openMenu:update(v2)
			end
		elseif me.bench then
			local move, v5 = self.controls:getMove()

			if move ~= 0 or v5 ~= 0 then
				self.seats:stand()
			end
		elseif not (me.seated or me.boarding) then
			v3, v4 = self.controls:getMove()
		end

		me.moving = v3 ~= 0 or v4 ~= 0

		if v3 > 0.1 then
			me.facing = 1
		elseif v3 < -0.1 then
			me.facing = -1
		end

		local lobbyMoveSpeed = Player.lobbyMoveSpeed
		local dashing = self.dashing

		if dashing then
			local v5 = math.min(1, (self.time - dashing.start) / Player.dash.time)
			me.x = dashing.fromX + (dashing.toX - dashing.fromX) * v5
			me.y = dashing.fromY + (dashing.toY - dashing.fromY) * v5
			me.moving = true

			if v5 >= 1 then
				self.dashing = nil
			end
		elseif not me.seated then
			local player, v5 = self.geometry:resolvePlayer(
				me.x + v3 * lobbyMoveSpeed * v2,
				me.y + v4 * lobbyMoveSpeed * v2,
				Player.radius
			)
			me.x = player
			me.y = v5
		end

		self.range:update(v2)
		self.sendTimer -= v2
		local clientState, sentFiring, v5 = self.range:clientState()

		if self.sendTimer <= 0 or sentFiring ~= self.sentFiring then
			self.sendTimer = 0.1
			self.sentFiring = sentFiring
			local v6 = clientState or me.facing == 1 and 0 or 3.141592653589793
			pcall(self.remote.FireServer, self.remote, me.x, me.y, v6, sentFiring, v5)
		end

		self.avatars:update(v2, self.time, me)
		self.thumbPops:update()
		self.dashHost.time = self.time
		self.dashViews:update()
		local cooldown = Player.dash.cooldown
		self.controls:setDash(math.clamp(1 - (self.dashReadyAt - os.clock()) / cooldown, 0, 1), self:canDash())
		self.effects:update(v2)

		if self.pixelFx then
			self.pixelFx:update(v2)
		end

		if self.pixelBits then
			self.pixelBits:update(v2)
		end

		self.seats:update(me)
		self.npcs:update(v2, self.time, me)
		self:placeDash()
		local active = self.npcs.active
		self.plaza:setQuestNear(active ~= nil and active.npc.id == "QuestBoard")
		self.plaza:update(v2, me)
		self.hall:update(v2, self.time)

		if self.raidRanks then
			self.raidRanks:update(v2, self.time)
		end

		self.party:update(v2)
		self.raidQueue:update(v2)
		self.firstSteps:update(v2, me)

		if self.introPan then
			self.introPan.time += v2
		end

		self:updateCamera()
		self.profiler:frame(v2)
	end
end

function Lobby:touchCameraOffset(p: number)
	local screenSize = self.view:getScreenSize()

	if self.touchCameraFor ~= screenSize then
		self.touchCameraFor = screenSize
		local side = self.hud and self.hud.side
		self.touchCameraShift = (not (side and side.Visible) and 0 or side.AbsolutePosition.X + side.AbsoluteSize.X) / 2 / self.view.scale
	end

	local v2 = self.touchCameraShift or 0
	local v3 = p * 0.1
	local pixelUnit = self.view.pixelUnit

	if pixelUnit then
		v2 = math.round(v2 / pixelUnit) * pixelUnit
		v3 = math.round(v3 / pixelUnit) * pixelUnit
	end

	return v2, v3
end

function Lobby:updateCamera()
	local introPan = self.introPan
	local now = os.clock()
	self:updateRaidLift((math.min(now - (self.raidLiftAt or now), 0.1)))
	self.raidLiftAt = now
	local cameraAt, v2, v3, v4 = self:cameraAt(true)

	if introPan and introPan.time >= 1.8 then
		self.introPan = nil
	end

	if self.cameraKickState and self.pixelRender then
		local cameraOffset, v5 = Recoil.cameraOffset(
			self.cameraKickState,
			self.range.sprites.unit,
			Settings.get("shake")
		)
		cameraAt += cameraOffset
		v2 += v5
	end

	self.view:setCamera(cameraAt, v2)
	self.ground:update(cameraAt, v2, v3, v4)
end

function Lobby:setRaidTeam(raidTeamCount: number)
	if raidTeamCount == self.raidTeamCount then
		return
	end

	self.raidTeamCount = raidTeamCount
	self.geometry:setExtraSolids("raidTeam", Plaza.raidTeamSolids(raidTeamCount))
	self:freeFromSolids()
end

function Lobby:freeFromSolids()
	local me = self.me

	if not me or me.seated or me.boarding or self.dashing then
		return
	end

	local radius = Player.radius

	if self.geometry:canStand(me.x, me.y, radius) then
		return
	end

	local nearestStand, v2 = self.geometry:nearestStand(me.x, me.y, radius, 240)

	if nearestStand and v2 then
		me.x = nearestStand
		me.y = v2
	end
end

function Lobby:setHallPlinths(p: string, p2: number)
	self.hallPlinthCounts = self.hallPlinthCounts or {}

	if self.hallPlinthCounts[p] == p2 then
		return
	end

	self.hallPlinthCounts[p] = p2
	self.geometry:setExtraSolids("hall:" .. p, Plaza.hallSolids(p, p2))
	self:freeFromSolids()
end

function Lobby:updateRaidLift(p: number)
	local team = Plaza.raid and Plaza.raid.team

	if not team then
		return
	end

	local cameraZone = team.cameraZone
	local v2

	if self.me.x >= cameraZone.minX and self.me.x <= cameraZone.maxX and self.me.y >= cameraZone.minY then
		v2 = self.me.y <= cameraZone.maxY
	else
		v2 = false
	end

	local v3

	if v2 then
		local _, v4 = self.view:getVisibleSize()
		local touch = Kit.isTouch()
		local y = self.me.y

		if touch then
			local _, v5 = self:touchCameraOffset(v4)
			y -= v5
		end

		local cameraFit = team.cameraFit
		local ranks = Plaza.raid.ranks

		local raidBoardLimit = ranks.y - ranks.h / 2 - cameraFit.topMargin - Kit.topBarBottom() / self.view.scale
		self.raidBoardLimit = raidBoardLimit
		local v5 = y - (raidBoardLimit + v4 / 2)
		local v6

		if touch then
			v6 = cameraFit.feetFromBottom.touch
		else
			v6 = cameraFit.feetFromBottom.pc
		end

		v3 = math.clamp(v5, 0, (math.max(0, y - (self.me.y + v4 * v6 - v4 / 2))))
	else
		v3 = 0
	end

	local v4 = math.min(1, p * 5)
	local raidLift = self.raidLift or 0
	local raidLift2 = raidLift + (v3 - raidLift) * v4

	if math.abs(v3 - raidLift2) < 0.5 then
		raidLift2 = v3
	end

	self.raidLift = raidLift2

	local raidShow = self.raidShow or 0
	local v5 = raidShow + ((v2 and 1 or 0) - raidShow) * v4
	self.raidShow = math.abs(v5 - (v2 and 1 or 0)) < 0.002 and (v2 and 1 or 0) or v5
end

function Lobby:cameraKick(angle: number, gap: number)
	self.cameraKickState = { at = os.clock(), angle = angle, gap = gap }
end

function Lobby:cameraAt(flag: boolean, p)
	local bounds = Plaza.bounds
	local visibleSize, v2 = self.view:getVisibleSize()
	local v3 = if p then p.x else self.me.x
	local y = if p then p.y else self.me.y

	if Kit.isTouch() then
		local touchCameraOffset, v4 = self:touchCameraOffset(v2)
		v3 -= touchCameraOffset
		y -= v4
	end

	local v4 = p and 0 or self.raidLift or 0
	local v5 = y - v4
	local v6, v7, v8

	if p then
		v6 = 0
		v7 = 0
		v8 = 0
	else
		v6, v7, v8 = self.range:cameraFocus()
	end

	if v6 > 0 then
		v3 += (v7 - v3) * v6
		v5 += (v8 - v5) * v6
	end

	local introPan

	if flag then
		introPan = self.introPan
	end

	if introPan then
		local v9 = math.clamp((introPan.time - 0.8) / 1, 0, 1)
		local v10 = v9 * v9 * (3 - v9 * 2)
		v3 = introPan.x + (v3 - introPan.x) * v10
		v5 = introPan.y + (v5 - introPan.y) * v10
	end

	local v9 = clampCamera(v3, bounds.minX, bounds.maxX, visibleSize, 150) -- inferred equivalent call
	local v10 = self.pixelRender and (self.view.pixelPhoneZoom and 70 or 120) or 170

	local v11 = bounds.minY
	local v12

	if Plaza.raid then
		local v13 = math.clamp((v3 - (Plaza.raid.yard.minX - 150)) / 150, 0, 1)
		local v14 = math.clamp((v3 - 900) / 150, 0, 1) * 70
		local v15 = Plaza.campTop - 40
		local v16 = bounds.minY - 40 - v14 - v4
		local v17 = p and 0 or self.raidShow or 0
		local raidBoardLimit = self.raidBoardLimit

		if v17 > 0 and raidBoardLimit then
			v16 = math.min(v16, v16 + (raidBoardLimit - v16) * v17)
		end

		v11 = v15 + (v16 - v15) * v13
		v12 = 0
	else
		v12 = 40
	end

	return v9, clampCamera(v5, v11, bounds.maxY, v2, v12, v10), visibleSize, v2 -- inferred equivalent call
end

function Lobby:enterTower(p: string, p2)
	if
		self.tower
		or not p2 and (not Towers.on() or self.me.seated or self.me.bench or self.me.boarding or self.range.active)
	then
		return
	end

	if self:getOpenMenu() then
		self:getOpenMenu():close()
	end

	self.me.moving = false
	self.dashing = nil
	self.me.boarding = false
	local Tower = require(script.Parent.Tower)
	self.tower = Tower.new(self, p, function()
		self:leaveTower()
	end, p2)

	Music.play("TowerMusic")
end

function Lobby:climbTower(flag: boolean?)
	if self.tower or self.me.boarding then
		return
	end

	if self:getOpenMenu() then
		self:getOpenMenu():close()
	end

	Net.get("Request"):FireServer("TowerEnter", flag and { hard = true } or nil)
end

function Lobby:onSleigh(p: string, p2)
	local slot

	if typeof(p2) == "table" then
		slot = tonumber(p2.slot) or nil
	else
		slot = nil
	end

	if not slot then
		return
	end

	local v2 = slot == self.slot

	if p == "SleighDeparture" then
		self.plaza:sleighFly(self.effects)
		self.avatars:board({ slot }, 0.25)

		if v2 then
			self.me.boarding = true
			self.me.moving = false
			self.dashing = nil
			self.controls:release()
		end
	else
		self.avatars:board({ slot }, 0)

		if v2 then
			self.me.boarding = true
			self.me.moving = false
		end

		self.plaza:sleighReturn(self.effects, function()
			self.avatars:unboard(slot)

			if v2 then
				self.me.boarding = false
			end
		end)
	end
end

function Lobby.lookOfSlot(p, p2: number)
	local v2 = p.rosterBySlot and p.rosterBySlot[p2]
	return v2 and v2.look
end

function Lobby.petOfSlot(p, p2: number?)
	return p2 and p.rosterBySlot and p.rosterBySlot[p2]
end

function Lobby.nameOfSlot(p, p2: number)
	local v2 = p.rosterBySlot and p.rosterBySlot[p2]
	local v3

	if not v2 then
		return ""
	end

	v3 = v2.display or v2.name
	return v3 or ""
end

function Lobby:leaveTower(flag: boolean?)
	local tower = self.tower

	if tower then
		self.tower = nil
		tower:destroy()
		self:updateCamera()

		if not flag then
			Music.play("LobbyMusic")
		end
	end
end

function Lobby:clanKeeperTalk()
	local lines = nil

	for _, npc in Plaza.npcs do
		if npc.id == "ClanKeeper" then
			lines = npc.lines
		end
	end

	if typeof(lines) ~= "table" then
		return
	end

	self.keeperTalk = (self.keeperTalk or 0) + 1
	local keeperTalk = self.keeperTalk

	for k, line in lines do
		task.delay((k - 1) * 2.6, function()
			if self.destroyed or self.keeperTalk ~= keeperTalk then
				return
			end

			self.npcs:call("ClanKeeper", line)
		end)
	end
end

function Lobby:destroy()
	self.destroyed = true
	self.rejoinCard:destroy()
	self.lastRunCard:destroy()
	self:leaveTower(true)
	ShopParts.setGetMoney(nil)

	for _, connection in self.connections do
		connection:Disconnect()
	end

	TopBar.unbind(self)
	self.plaza:stopSounds()
	self.range:destroy()

	if self.hall and self.hall.stopPad then
		self.hall.stopPad()
	end

	self.hud:destroy()
	self.emotes:destroy()
	self.playerList:destroy()
	self.menuGui:Destroy()

	if self.pixelRender then
		self.pixelRender:Disconnect()
	end

	if self.campTheme then
		local Sprites = require(script.Parent.Pixel.Sprites)
		Sprites.shared():setTheme(nil)
	end

	self.view:destroy()
end

function Lobby:buildMenu(p: string, flag: boolean?)
	local v2 = rawget(self.menus, p)

	if v2 then
		return v2
	end

	local menuFactory = self.menuFactories[p]

	if not menuFactory or self.destroyed then
		return nil
	end

	self.menuBuilding = self.menuBuilding or {}

	if self.menuBuilding[p] then
		return nil
	end

	self.menuBuilding[p] = true
	local success, result = pcall(menuFactory)
	self.menuBuilding[p] = nil

	if success then
		rawset(self.menus, p, result)

		if result.setProfile and self.profile and not flag then
			result:setProfile(self.profile)
		end

		local v3 = self.menuGuides and self.menuGuides[p]

		if v3 ~= nil and result.setGuide then
			result:setGuide(v3)
		end

		return result
	end

	warn(`[Lobby] menu {p} build failed: {result}`)
	self.menuFactories[p] = nil
	return nil
end

function Lobby.builtMenu(p, p2: string)
	return (rawget(p.menus, p2))
end

function Lobby.hasMenu(p, p2: string): boolean
	return rawget(p.menus, p2) ~= nil or p.menuFactories[p2] ~= nil
end

function Lobby:menuGuide(p: string, p2)
	self.menuGuides = self.menuGuides or {}
	local menuGuide = self.menuGuides[p]
	self.menuGuides[p] = p2
	local v2 = rawget(self.menus, p)

	if v2 and v2.setGuide and (menuGuide ~= p2 or p2 ~= nil) then
		v2:setGuide(p2)
	end
end

function Lobby:prebuildMenus(callback)
	task.spawn(function()
		local lastTime = nil

		while not self.destroyed do
			if callback() then
				lastTime = nil
			elseif lastTime then
				if os.clock() - lastTime >= 3 then
					break
				end
			else
				lastTime = os.clock()
			end

			RunService.Heartbeat:Wait()
		end

		for _, v2 in self.menuOrder do
			if self.destroyed then
				break
			end

			if rawget(self.menus, v2) then
				continue
			end

			self:buildMenu(v2)
			RunService.Heartbeat:Wait()
		end
	end)
end

return Lobby