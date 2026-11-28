local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Net = require(ReplicatedStorage.Shared.Net)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font
local vector2 = Vector2.new(880, 356)

local vector2_2 = Vector2.new(400, 180)

local vector2_3 = Vector2.new(56, 84)

local color2 = Color3.fromRGB(246, 247, 251)
local color3 = Color3.fromRGB(88, 96, 118)
local color4 = Color3.fromRGB(20, 17, 28)
local color5 = Color3.fromRGB(74, 70, 98)

local function unlocked(boss, profile) -- 3 equivalent calls inferred from this helper
	local v = Admins.canCheat(Players.LocalPlayer) and workspace:GetAttribute("RaidLockPreview") ~= true
	return Raid.bossUnlocked(boss.id, profile and profile.bestWave or 0, v)
end

local function unlockText(boss) -- 1 equivalent call inferred from this helper
	return Raid.bossLockedText(boss.id)
end

local RaidSetup = {}
RaidSetup.__index = RaidSetup

local function arrow(parent, position: UDim2, p: number, fn)
	local parent2 = Create("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Image = "",
		ZIndex = 3,
		Parent = parent
	})

	local icon = Kit.icon("play", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(54, 54),
		ZIndex = 3,
		Parent = parent2
	})

	if p < 0 then
		Kit.flipIcon(icon)
	end

	parent2.Activated:Connect(function()
		Sounds.play("UIClick")
		fn()
	end)
	return parent2
end

function RaidSetup.new(lobbyView)
	local object = setmetatable({}, RaidSetup)
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.pad = nil
	object.bosses = Raid.bosses
	object.bossIndex = 1
	object.maxPlayers = 4
	local menuGui = lobbyView.view.menuGui
	local function cancel()
		if object.pad then
			object.request:FireServer("RaidCancel", object.pad)
			object:close()
		end
	end
	object.window = Kit.window({
		Name = "RaidSetup",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = vector2,
		Title = "New Raid",
		Icon = "party",
		OnClose = cancel,
		BackgroundTransparency = 0,
		Visible = false,
		Parent = menuGui
	})

	local body = object.window.body
	local parent = Create("Frame", {
		Size = UDim2.fromOffset(520, vector2.Y - Kit.WINDOW_HEADER),
		BackgroundTransparency = 1,
		Parent = body
	})

	local inset = Kit.inset({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.fromOffset(vector2_2.X + 8, vector2_2.Y + 8),
		Parent = parent
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
		BackgroundColor3 = Color3.fromRGB(16, 30, 52),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = inset
	})

	object.bossArt = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -16),
		Size = UDim2.fromOffset(vector2_2.Y - 40, vector2_2.Y - 40),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 2,
		Parent = parent2
	})

	object.lockIcon = Kit.icon("lock", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -16),
		Size = UDim2.fromOffset(72, 72),
		ZIndex = 3,
		Visible = false,
		Parent = parent2
	})

	local parent3 = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Color3.fromRGB(12, 12, 22),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = parent2
	})

	object.bossName = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = font.heavy,
		TextSize = 26,
		Fit = 18,
		Outline = true,
		ZIndex = 5,
		Parent = parent3
	})

	local v = 16 + vector2_2.Y / 2
	object.previous = arrow(parent, UDim2.fromOffset(34, v), -1, function()
		object:selectBoss(object.bossIndex - 1)
	end)
	object.nextButton = arrow(parent, UDim2.new(1, -34, 0, v), 1, function()
		object:selectBoss(object.bossIndex + 1)
	end)

	local count = #object.bosses
	local parent4 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(260, 12 + vector2_2.Y + 8 + 16),
		Size = UDim2.fromOffset(count * 14 + (count - 1) * 10, 14),
		BackgroundTransparency = 1,
		Parent = parent
	})

	object.dots = {}

	for i = 1, count do
		object.dots[i] = Create("Frame", {
			Position = UDim2.fromOffset((i - 1) * 24, 0),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			Parent = parent4
		}, { Create("UIStroke", { Color = color4, Thickness = 2 }) })
	end

	parent4.Visible = count > 1
	object.bossInfo = Kit.label({
		Position = UDim2.fromOffset(30, 12 + vector2_2.Y + 8 + 34),
		Size = UDim2.fromOffset(460, 46),
		FontFace = font.medium,
		TextSize = 18,
		TextWrapped = true,
		Fit = 14,
		TextColor3 = color.textDim,
		Parent = parent
	})

	Create("Frame", {
		Position = UDim2.fromOffset(510, 16),
		Size = UDim2.new(0, 2, 1, -32),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.91,
		BorderSizePixel = 0,
		Parent = body
	})

	local v2 = vector2.X - 528 - 24
	Kit.label({
		Position = UDim2.fromOffset(528, 12),
		Size = UDim2.fromOffset(v2, 32),
		FontFace = font.heavy,
		Text = "Raid size",
		TextSize = 21,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = body
	})

	object.countButtons = {}
	local total = 528

	for i = 1, 4 do
		local v3 = i == 1 and 96 or 68
		local button = Kit.button({
			Position = UDim2.fromOffset(total, 52),
			Size = UDim2.fromOffset(v3, 54),
			Kind = "secondary",
			Text = i == 1 and "Solo" or tostring(i),
			TextSize = i == 1 and 22 or 28,
			OnClick = function()
				object:selectCount(i)
			end,
			Parent = body
		})

		button.label.FontFace = font.display
		object.countButtons[i] = button
		total += v3 + 8
	end

	object.countNote = Kit.label({
		Position = UDim2.fromOffset(528, 112),
		Size = UDim2.fromOffset(v2, 26),
		FontFace = font.medium,
		TextSize = 18,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Fit = 14,
		TextColor3 = color.textDim,
		Parent = body
	})

	object.campOnly = false
	object.campButton = Kit.button({
		Position = UDim2.fromOffset(528, 146),
		Size = UDim2.fromOffset(v2, 44),
		Kind = "secondary",
		Icon = "party",
		IconSize = 24,
		Text = "Matchmaking: ON",
		TextSize = 20,
		OnClick = function()
			object:setCampOnly(not object.campOnly)
		end,
		Parent = body
	})

	Kit.button({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 528, 1, -20),
		Size = UDim2.fromOffset(104, 64),
		Kind = "secondary",
		Text = "Cancel",
		TextSize = 22,
		OnClick = cancel,
		Parent = body
	})

	object.startButton = Kit.button({
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -20),
		Size = UDim2.fromOffset(v2 - 114, 64),
		Kind = "primary",
		Icon = "play",
		IconSize = 28,
		Text = "Start",
		TextSize = 24,
		OnClick = function()
			object:start()
		end,
		Parent = body
	})

	object.startButton.face.SelectionOrder = -1

	object.fit = Kit.fit(object.window.scale, menuGui, vector2, 16, 1.1, lobbyView.connections, function()
		local hud = lobbyView.hud

		if hud and hud.side and hud.emote then
			return math.max(
				hud.side.AbsolutePosition.X + hud.side.AbsoluteSize.X,
				menuGui.AbsoluteSize.X - hud.emote.AbsolutePosition.X
			) + 12
		end

		return 0
	end)

	object:selectCount(4)
	return object
end

local function clearsOf(profile, id: string)
	local raid = profile and profile.raid

	if type(raid) ~= "table" then
		return 0
	end

	local v

	if type(raid.bosses) == "table" then
		v = raid.bosses[id]
	end

	if type(v) ~= "table" and id == Raid.defaultBoss then
		v = raid
	end

	if type(v) == "table" then
		return (math.max(0, (math.floor(tonumber(v.clears) or 0))))
	end

	return 0
end

function RaidSetup:selectBoss(p: number)
	local count = #self.bosses
	local bossIndex = (p - 1) % count + 1
	self.bossIndex = bossIndex
	local boss = self.bosses[bossIndex]
	local locked = boss.locked == true
	local v = not locked and not unlocked(boss, self.lobbyView.profile) -- inferred equivalent call

	for k, dot in self.dots do
		local backgroundColor

		if k == bossIndex then
			backgroundColor = color2
		else
			backgroundColor = color3
		end

		dot.BackgroundColor3 = backgroundColor
	end

	self.previous.Visible = count > 1
	self.nextButton.Visible = count > 1
	self.lockIcon.Visible = locked or v
	self.bossArt.Visible = not locked
	local bossArt = self.bossArt
	local imageColor

	if v then
		imageColor = color5
	else
		imageColor = Color3.new(1, 1, 1)
	end

	bossArt.ImageColor3 = imageColor

	if not locked then
		local formatted = `ui_boss_{boss.id}`

		if not (PixelUi.art(self.bossArt, formatted) or PixelUi.art(self.bossArt, boss.art or "zombie_KrakenHead")) then
			self.bossArt.Image = ""
		end
	end

	self.bossName.Text = locked and "Coming soon" or string.upper(boss.name or boss.id)
	local bossName = self.bossName
	local textColor = if locked then color.textDim else color.text
	bossName.TextColor3 = textColor

	if locked then
		self.bossInfo.Text = "More bosses are coming soon!"
	elseif v then
		self.bossInfo.Text = unlockText(boss) -- inferred equivalent call
	else
		local v2 = clearsOf(self.lobbyView.profile, boss.id)
		local v3

		if boss.crateSeries then
			v3 = `{boss.crateSeries} Crates and Medals`
		else
			v3 = boss.medalName or "Raid Medals"
		end

		local bossInfo = self.bossInfo
		local text

		if v2 > 0 then
			text = `You cleared it {v2} {v2 == 1 and "time" or "times"}`
		else
			text = `Beat it for {v3}!`
		end

		bossInfo.Text = text
	end

	self.startButton.setEnabled(not (locked or v))
end

function RaidSetup:selectCount(maxPlayers: number)
	self.maxPlayers = maxPlayers

	for k, countButton in self.countButtons do
		countButton.setKind(k == maxPlayers and "accent" or "secondary")
	end

	self.campButton.root.Visible = maxPlayers > 1
	self:refreshNote()
end

function RaidSetup:setCampOnly(campOnly: boolean)
	self.campOnly = campOnly

	self.campButton.setKind(campOnly and "secondary" or "accent")
	self.campButton.setText(campOnly and "Matchmaking: OFF" or "Matchmaking: ON")
	self:refreshNote()
end

function RaidSetup:refreshNote()
	self.countNote.Text = self.maxPlayers == 1 and "Go alone, no matchmaking"
		or self.campOnly and "Only players in this server can join"
		or "Team up with players from other servers"
end

function RaidSetup:start()
	local boss = self.bosses[self.bossIndex]

	if self.pad and boss and not boss.locked and unlocked(boss, self.lobbyView.profile) then -- inferred equivalent call
		self.request:FireServer("RaidConfigure", {
			pad = self.pad,
			boss = boss.id,
			maxPlayers = self.maxPlayers,
			campOnly = self.maxPlayers > 1 and self.campOnly
		})

		self:close()
		return
	end

	Sounds.play("Denied")
end

function RaidSetup:open(p)
	self.pad = tonumber(p and p.pad) or 1
	local v = 1

	for k, boss in self.bosses do
		if not p or boss.id ~= p.boss or boss.locked or not unlocked(boss, self.lobbyView.profile) then -- inferred equivalent call
			continue
		end

		v = k
	end

	self:selectBoss(v)
	self:setCampOnly(false)
	self:selectCount(4)
	self.fit()
	self.lobbyView.hud:setRowCovered(true)
	self.window.open()
end

function RaidSetup:close()
	self.pad = nil
	self.window.close()
	self.lobbyView.hud:setRowCovered(false)
end

function RaidSetup.isOpen(p)
	return p.window.isOpen()
end

return RaidSetup