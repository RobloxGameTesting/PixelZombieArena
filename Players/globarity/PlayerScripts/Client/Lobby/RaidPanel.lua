local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Admins = require(ReplicatedStorage.Shared.Admins)
local Net = require(ReplicatedStorage.Shared.Net)
local Raid = require(ReplicatedStorage.Shared.Defs.Raid)
local Create = require(script.Parent.Parent.UI.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local Kit = require(script.Parent.Parent.UI.Kit)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local ShopParts = require(script.Parent.Parent.UI.ShopParts)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font

local color2 = Color3.fromRGB(110, 225, 255)
local HttpService = game:GetService("HttpService")

local function lookText(look) -- 1 equivalent call inferred from this helper
	local success, result = pcall(HttpService.JSONEncode, HttpService, look)
	return if success then result else ""
end

local v = {
	W = 900,
	H = 206,
	PAD = 12,
	ICON = 26,
	TITLE_Y = 6,
	TITLE_H = 30,
	TITLE_TEXT = 20,
	LEAVE = Vector2.new(92, 30),
	LEAVE_TEXT = 17,
	BOSS_Y = 40,
	BOSS_H = 58,
	BOSS_GAP = 8,
	BOSS_MAIN_W = 400,
	BOSS_ART = 50,
	BOSS_NAME = 21,
	BOSS_SUB = 16,
	SEAT_Y = 104,
	SEAT_H = 72,
	SEAT_GAP = 8,
	FACE = 48,
	NAME_TEXT = 18,
	SUB_TEXT = 15,
	BTN_W = 170,
	GO_TEXT = 26,
	FOOT_TEXT = 16,
	FOOT_H = 22,
	JOIN_TEXT = 18,
	JOIN_H = 38,
	MARGIN = 16,
	HEIGHT_SHARE = 0.36
}

local color3 = Color3.fromRGB(74, 70, 98)
local color4 = Color3.fromRGB(150, 144, 172)

local function bossOpen(p, profile) -- 2 equivalent calls inferred from this helper
	local bossUnlocked = Raid.bossUnlocked

	if typeof(bossUnlocked) ~= "function" then
		return true
	end

	local v2 = Admins.canCheat(Players.LocalPlayer) and workspace:GetAttribute("RaidLockPreview") ~= true
	return bossUnlocked(p.id, profile and profile.bestWave or 0, v2)
end

local function unlockText(p) -- 2 equivalent calls inferred from this helper
	return Raid.bossLockedText(p.id)
end

local function bossList()
	local result = {}
	local bosses = Raid.bosses

	if type(bosses) == "table" then
		if #bosses > 0 then
			for _, boss in bosses do
				table.insert(result, boss)
			end
		else
			for k, boss in bosses do
				local clone = table.clone(boss)
				clone.id = clone.id or k
				table.insert(result, clone)
			end

			table.sort(result, function(a, b): boolean
				return (a.order or 0) < (b.order or 0)
			end)
		end
	end

	if #result == 0 then
		result[1] = { id = "Kraken", name = "The Kraken" }
	end

	return result
end

local v2 = {}

for k, v3 in v do
	if typeof(v3) == "number" and k ~= "HEIGHT_SHARE" then
		v3 = math.floor(v3 * 1.4)
	elseif typeof(v3) == "Vector2" then
		v3 *= 1.4
	end

	v2[k] = v3
end

local RaidPanel = {}
RaidPanel.__index = RaidPanel

function RaidPanel.new(lobbyView)
	local object = setmetatable({}, RaidPanel)
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.myId = Players.LocalPlayer.UserId
	object.pixel = PixelUi.on()
	local v3 = if Kit.compact() then v2 else v
	object.g = v3
	object.base = 1
	object.shown = false
	object.leaving = false
	object.time = 0
	object.known = {}
	object.newUntil = {}
	object.joinUntil = 0
	object.searching = 0
	local g = object.g
	local menuGui = lobbyView.view.menuGui

	object.root = Kit.panel({
		Name = "RaidQueue",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(g.W, g.H),
		BackgroundTransparency = 0,
		Active = true,
		Visible = false,
		Parent = menuGui
	})

	object.scale = Create("UIScale", { Parent = object.root })

	Kit.icon("party", {
		Position = UDim2.fromOffset(g.PAD, g.TITLE_Y + (g.TITLE_H - g.ICON) / 2),
		Size = UDim2.fromOffset(g.ICON, g.ICON),
		Parent = object.root
	})

	local v4 = g.PAD + g.ICON + 8
	local v5 = math.floor(g.TITLE_TEXT * 7.2)
	local v6 = g.PAD + g.LEAVE.X + 10
	Kit.label({
		Position = UDim2.fromOffset(v4, g.TITLE_Y),
		Size = UDim2.new(1, -(v4 + v6 + v5 + 8), 0, g.TITLE_H),
		FontFace = font.heavy,
		TextSize = g.TITLE_TEXT,
		Fit = math.floor(g.TITLE_TEXT * 0.7),
		Text = "CHOOSE A BOSS",
		TextXAlignment = Enum.TextXAlignment.Left,
		Outline = true,
		Parent = object.root
	})

	object.timer = Kit.label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -v6, 0, g.TITLE_Y),
		Size = UDim2.fromOffset(v5, g.TITLE_H),
		FontFace = font.display,
		TextSize = g.TITLE_TEXT,
		Fit = math.floor(g.TITLE_TEXT * 0.7),
		TextColor3 = color.selected,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = true,
		Parent = object.root
	})

	object.leaveButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -g.PAD, 0, g.TITLE_Y),
		Size = UDim2.fromOffset(g.LEAVE.X, g.LEAVE.Y),
		Kind = "danger",
		Text = "Leave",
		TextSize = g.LEAVE_TEXT,
		OnClick = function()
			object:leave()
		end,
		Parent = object.root
	})

	object:createBosses()

	local v7 = math.floor((g.W - g.PAD * 2 - g.BTN_W - 10 - g.SEAT_GAP * 3) / 4)
	object.seats = {}

	for i = 1, 4 do
		local inset = Kit.inset({
			Position = UDim2.fromOffset(g.PAD + (i - 1) * (v7 + g.SEAT_GAP), g.SEAT_Y),
			Size = UDim2.fromOffset(v7, g.SEAT_H),
			Parent = object.root
		})

		local v8 = math.floor((g.SEAT_H - g.FACE) / 2)
		local v9 = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, v8, 0.5, 0),
			Size = UDim2.fromOffset(g.FACE, g.FACE),
			BackgroundColor3 = Color3.fromRGB(56, 52, 78),
			BorderSizePixel = 0,
			Parent = inset
		}, { Create("UIStroke", { Color = color.panelEdge, Thickness = 2 }) })

		local face = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = v9
		})

		local v10 = v8 + g.FACE + 6
		local v11 = math.floor(g.NAME_TEXT * 1.25)
		local v12 = math.floor(g.SUB_TEXT * 1.25)
		local v13 = math.floor((g.SEAT_H - v11 - v12) / 2)
		local label = Kit.label({
			AutoLocalize = false,
			Position = UDim2.fromOffset(v10, v13),
			Size = UDim2.new(1, -(v10 + 4), 0, v11),
			FontFace = font.heavy,
			TextSize = g.NAME_TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = inset
		})

		local label2 = Kit.label({
			Position = UDim2.fromOffset(v10, v13 + v11),
			Size = UDim2.new(1, -(v10 + 4), 0, v12),
			FontFace = font.heavy,
			TextSize = g.SUB_TEXT,
			Fit = math.floor(g.SUB_TEXT * 0.75),
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = inset
		})

		local label3 = Kit.label({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -8, 0, (math.floor(g.NAME_TEXT * 1.4))),
			FontFace = font.heavy,
			TextSize = g.NAME_TEXT,
			Fit = math.floor(g.NAME_TEXT * 0.75),
			TextColor3 = color.textDim,
			Text = "Searching",
			Visible = false,
			Parent = inset
		})

		local label4 = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -4, 0, 1),
			Size = UDim2.fromOffset(math.floor(g.SUB_TEXT * 3.2), (math.floor(g.SUB_TEXT * 1.3))),
			FontFace = font.heavy,
			TextSize = g.SUB_TEXT,
			TextColor3 = color.guide,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "NEW!",
			Outline = true,
			ZIndex = 3,
			Visible = false,
			Parent = inset
		})

		local edge = Create("UIStroke", {
			Color = color.guide,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Enabled = false,
			Parent = inset
		})

		object.seats[i] = {
			frame = inset,
			faceBox = v9,
			face = face,
			name = label,
			sub = label2,
			searching = label3,
			newTag = label4,
			edge = edge,
			id = nil
		}
	end

	object.goButton = Kit.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -g.PAD, 0, g.SEAT_Y),
		Size = UDim2.fromOffset(g.BTN_W, g.SEAT_H),
		Kind = "primary",
		Icon = "play",
		IconSize = math.floor(g.GO_TEXT * 1.1),
		Text = "Go now!",
		TextSize = g.GO_TEXT,
		OnClick = function()
			if not object.leaving then
				object.request:FireServer("RaidGo")
			end
		end,
		Parent = object.root
	})

	object.goButton.face.SelectionOrder = -1

	object.foot = Kit.label({
		Position = UDim2.fromOffset(g.PAD + 2, g.SEAT_Y + g.SEAT_H + 6),
		Size = UDim2.new(1, -(g.PAD * 2 + 4), 0, g.FOOT_H),
		FontFace = font.heavy,
		TextSize = g.FOOT_TEXT,
		Fit = math.floor(g.FOOT_TEXT * 0.75),
		TextColor3 = color.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = object.root
	})

	object.join = Kit.panel({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromOffset(0, g.JOIN_H),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		Visible = false,
		Parent = object.root
	})

	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
		Parent = object.join
	})
	object.joinScale = Create("UIScale", { Parent = object.join })
	object.joinLabel = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = g.JOIN_TEXT,
		TextColor3 = color2,
		Outline = true,
		Parent = object.join
	})

	Gamepad.register(object.root, {
		priority = 2,
		back = function()
			object:leave()
		end
	})

	object.gui = menuGui
	local function fit() -- 1 equivalent call inferred from this helper
		object:place()

		if object.shown then
			lobbyView.hud:setPartyMode(object:footprint(), true)
		end
	end

	fit() -- inferred equivalent call
	table.insert(lobbyView.connections, menuGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	return object
end

local v3 = { Kraken = "zombie_KrakenHead" }
local v4 = { "zombie_Giant", "zombie_FrostGiant" }
function RaidPanel:createBosses()
	local g = self.g
	local v5 = bossList()
	local v6 = {}

	for _, v7 in v5 do
		if not v7.locked then
			table.insert(v6, v7)
		end
	end

	local v7 = math.max(3, #v6)
	local v8 = g.W - g.PAD * 2
	local v9 = v7 - #v6
	local v10

	if v9 > 0 and #v6 < 2 then
		v10 = g.BOSS_MAIN_W
	else
		v10 = math.floor((v8 - g.BOSS_GAP * (v7 - 1)) / v7)
	end

	local v11 = not (v9 > 0) and 0 or math.floor((v8 - #v6 * (v10 + g.BOSS_GAP) - g.BOSS_GAP * (v9 - 1)) / v9)

	self.bossCards = {}
	local pad = g.PAD
	local function art(button, p: string?, p2: string?, flag: boolean)
		local v12 = {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(g.BOSS_ART, g.BOSS_ART),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ImageColor3 = 0,
			ZIndex = 2,
			Parent = 0
		}
		local imageColor

		if flag then
			imageColor = color3
		else
			imageColor = Color3.new(1, 1, 1)
		end

		v12.ImageColor3 = imageColor

		v12.Parent = button
		local create = Create("ImageLabel", v12)

		if p and PixelUi.sprite(p) then
			p2 = p
		elseif not (p2 and PixelUi.sprite(p2)) then
			p2 = nil
		end

		if not p2 then
			return create
		end

		PixelUi.paint(create, p2)

		if p2 == p then
			local size, v13 = PixelUi.size(p2)
			create.AnchorPoint = Vector2.new(0.5, 1)
			create.Position = UDim2.new(0, 6 + g.BOSS_ART / 2, 0.5, g.BOSS_ART / 2)
			create.Size = UDim2.fromOffset(size, v13)
			create.ResampleMode = Enum.ResamplerMode.Pixelated
			Kit.snapIcon(create)
			return create
		end

		create.ResampleMode = Enum.ResamplerMode.Default

		return create
	end

	for i = 1, v7 do
		local boss = v6[i]
		local v12 = if boss then v10 else v11
		local card = ShopParts.card({
			Position = UDim2.fromOffset(pad, g.BOSS_Y),
			Size = UDim2.fromOffset(v12, g.BOSS_H),
			OnPress = function()
				self:pickBoss(boss)
			end,
			Parent = self.root
		})

		pad += v12 + g.BOSS_GAP
		local v13 = 6 + g.BOSS_ART + 8

		if boss then
			local v14 = art(card.button, `ui_boss_{boss.id}`, v3[boss.id] or boss.art, false)
			local icon = Kit.icon("lock", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(28, 28),
				ZIndex = 3,
				Visible = false,
				Parent = v14
			})

			local label = Kit.label({
				Position = UDim2.fromOffset(v13, 6),
				Size = UDim2.new(1, -(v13 + 6), 0, (math.floor(g.BOSS_NAME * 1.25))),
				FontFace = font.heavy,
				TextSize = g.BOSS_NAME,
				Fit = math.floor(g.BOSS_NAME * 0.7),
				Text = string.upper(boss.name or boss.id),
				TextXAlignment = Enum.TextXAlignment.Left,
				Outline = true,
				ZIndex = 2,
				Parent = card.button
			})

			local label2 = Kit.label({
				Position = UDim2.fromOffset(v13, math.floor(g.BOSS_NAME * 1.25) + 6),
				Size = UDim2.new(1, -(v13 + 6), 0, (math.floor(g.BOSS_SUB * 1.3))),
				FontFace = font.heavy,
				TextSize = g.BOSS_SUB,
				Fit = math.floor(g.BOSS_SUB * 0.75),
				TextColor3 = color2,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 2,
				Parent = card.button
			})

			table.insert(self.bossCards, {
				boss = boss,
				card = card,
				name = label,
				sub = label2,
				art = v14,
				lock = icon
			})
		else
			local v14 = v4[(i - #v6 - 1) % #v4 + 1]
			local parent = art(card.button, "ui_boss_locked", v14, true)
			Kit.icon("lock", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(28, 28),
				ZIndex = 3,
				Parent = parent
			})

			Kit.label({
				Position = UDim2.fromOffset(v13, 0),
				Size = UDim2.new(1, -(v13 + 6), 1, 0),
				FontFace = font.heavy,
				TextSize = g.BOSS_SUB + 2,
				Fit = math.floor(g.BOSS_SUB * 0.75),
				TextColor3 = color4,
				Text = "Coming soon",
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 2,
				Parent = card.button
			})
		end
	end

	self.boss = not v6[1] and "Kraken" or v6[1].id
	self:refreshBosses()
end

function RaidPanel:refreshBosses()
	local raid = self.lobbyView.profile and self.lobbyView.profile.raid

	for _, bossCard in self.bossCards do
		local id = bossCard.boss.id
		local v5

		if type(raid) == "table" and type(raid.bosses) == "table" then
			v5 = raid.bosses[id]
		else
			v5 = false
		end

		local v6

		if type(v5) == "table" then
			v6 = tonumber(v5.clears) or 0
		else
			v6 = type(raid) == "table" and id == "Kraken" and tonumber(raid.clears) or 0
		end

		local v7 = math.max(0, (math.floor(v6)))
		local v8 = bossOpen(bossCard.boss, self.lobbyView.profile) -- inferred equivalent call
		local art = bossCard.art
		local imageColor

		if v8 then
			imageColor = Color3.new(1, 1, 1)
		else
			imageColor = color3
		end

		art.ImageColor3 = imageColor
		bossCard.lock.Visible = not v8
		local sub = bossCard.sub
		local text

		if v8 then
			text = v7 == 1 and "Cleared once!" or not (v7 > 1) and "Not cleared yet" or `Cleared {v7} times!`
		else
			text = unlockText(bossCard.boss) -- inferred equivalent call
		end

		sub.Text = text

		bossCard.card.setSelected(id == self.boss)
	end
end

function RaidPanel:pickBoss(p)
	if p then
		if p.id == self.boss or self.leaving then
			return
		end

		if bossOpen(p, self.lobbyView.profile) then -- inferred equivalent call
			self.request:FireServer("RaidBoss", { boss = p.id })
			return
		end

		self.lobbyView.toast:show(unlockText(p), color.accent) -- inferred equivalent call
	else
		self.lobbyView.toast:show("More bosses are coming soon!", color.accent)
	end

	Sounds.play("Denied", 0.6)
end

function RaidPanel:place()
	local g = self.g
	local absoluteSize = self.gui.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local v5 = math.min(1.1, (absoluteSize.X - g.MARGIN * 2) / g.W, absoluteSize.Y * g.HEIGHT_SHARE / g.H)
	local margin = g.MARGIN
	local side = self.lobbyView.hud and self.lobbyView.hud.side

	if side and side.Visible and side.AbsoluteSize.X > 0 then
		local v6 = side.AbsoluteSize.X / math.max(side.Size.X.Offset, 1)
		margin = math.max(margin, side.AbsolutePosition.X + side.AbsoluteSize.X + 20 * v6 + 8)
	end

	local v6 = absoluteSize.X - g.MARGIN
	local v7 = g.W * v5
	local center = absoluteSize.X / 2

	if center - v7 / 2 < margin then
		if v6 - margin < v7 then
			v5 = math.max(0.1, (v6 - margin) / g.W)
			v7 = g.W * v5
		end

		center = margin + v7 / 2
	end

	self.base = v5
	self.center = center
	self.scale.Scale = v5
	self.root.Position = UDim2.new(0, center, 1, -16)
end

function RaidPanel:footprint()
	local v5 = self.g.W * self.base
	local v6 = v5 / 2
	local absoluteSize = self.gui.AbsoluteSize

	if self.center and absoluteSize.X > 0 then
		v6 = math.max(
			math.abs(self.center - v5 / 2 - absoluteSize.X / 2),
			(math.abs(self.center + v5 / 2 - absoluteSize.X / 2))
		)
	end

	return Vector2.new(v6 * 2, self.g.H * self.base + 16)
end

function RaidPanel.isOpen(p)
	return p.shown
end

function RaidPanel:leave()
	if self.shown and not self.leaving then
		self.request:FireServer("RaidStand")
	end
end

function RaidPanel:setShown(flag: boolean)
	if flag == self.shown then
		return
	end

	self.shown = flag

	if flag then
		self.leaving = false
		self.goButton.setEnabled(true)
		self.leaveButton.setEnabled(true)
		self:place()
		Kit.popIn(self.scale)
	else
		self.known = {}
		self.newUntil = {}
		self.joinUntil = 0
		self.join.Visible = false
	end

	self.root.Visible = flag
	local hud = self.lobbyView.hud
	local v5

	if flag then
		v5 = self:footprint()
	end

	hud:setPartyMode(v5, true)
end

local function seatSub(p, flag: boolean)
	if flag then
		return "You", color.selected
	end

	if p.remote then
		return "Other camp", color2
	end

	return "This camp", color.textDim
end

function RaidPanel:onQueue(data)
	if type(data) ~= "table" or data.off then
		self:setShown(false)
		return
	end

	local v5 = type(data.seats) ~= "table" and {} or data.seats

	if type(data.boss) == "string" and data.boss ~= self.boss then
		self.boss = data.boss
	end

	self:refreshBosses()
	local v6 = not self.shown
	self:setShown(true)
	local v7 = math.clamp(tonumber(data.max) or 4, 1, 4)
	local time = self.time

	self.searching = 0
	local idSet = {}
	local v8 = nil

	for k, seat in self.seats do
		local v9 = v5[k]
		local visible = k <= v7
		seat.frame.Visible = visible
		local id = v9 and tonumber(v9.id)

		if id then
			idSet[id] = true

			if not v6 and not self.known[id] and v9.remote then
				self.newUntil[id] = time + 3
				v8 = v8 or tostring(v9.name or "")
			end
		end

		local look = v9 and v9.look
		local v10

		if look == nil then
			v10 = false
		else
			v10 = CharacterArt.pixel()
		end

		local lookKey

		if id then
			local v11

			if v10 then
				v11 = lookText(look) -- inferred equivalent call
			else
				v11 = "-"
			end

			lookKey = `{id}:{v11}`
		end

		if seat.lookKey ~= lookKey then
			seat.lookKey = lookKey

			if seat.character then
				seat.character:destroy()
				seat.character = nil
			end

			if seat.stand then
				seat.stand:Destroy()
				seat.stand = nil
			end

			if v10 then
				local stand = Create("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					ZIndex = 2,
					Parent = seat.faceBox
				})

				seat.stand = stand
				seat.character = CharacterArt.pixelCard(
					stand,
					look,
					"head",
					Vector2.new(self.g.FACE, self.g.FACE),
					1,
					3
				)
			end

			seat.face.Image = (not id or not (id > 0) or v10) and ""
				or string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", id)
		end

		if seat.id ~= id then
			seat.id = id
			seat.face.Image = (not id or not (id > 0) or v10) and ""
				or string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", id)
		end

		local visible2 = id ~= nil
		seat.faceBox.Visible = visible2
		seat.name.Visible = visible2
		seat.sub.Visible = visible2
		seat.searching.Visible = visible and not visible2

		if not visible2 and visible then
			self.searching += 1
		end

		if self.pixel then
			seat.frame.ImageTransparency = visible2 and 0.1 or 0.55
		else
			seat.frame.BackgroundTransparency = visible2 and 0.1 or 0.55
		end

		if visible2 then
			local v11 = id == self.myId
			seat.name.Text = tostring(v9.name or "")
			local name = seat.name
			local textColor = if v11 then color.selected else color.text
			name.TextColor3 = textColor
			local textColor2, text

			if v11 then
				textColor2 = color.selected
				text = "You"
			elseif v9.remote then
				textColor2 = color2
				text = "Other camp"
			else
				textColor2 = color.textDim
				text = "This camp"
			end

			seat.sub.Text = text
			seat.sub.TextColor3 = textColor2
		end

		self:refreshNew(seat)
	end

	self.known = idSet

	for k in self.newUntil do
		if not idSet[k] then
			self.newUntil[k] = nil
		end
	end

	if v8 then
		self:showJoin(v8)
	end

	local count = #v5
	local v9 = math.max(0, (math.floor(tonumber(data.left) or 0)))
	local v10 = math.max(1, (math.floor(tonumber(data.camps) or 1)))

	if not self.leaving then
		local campOnly = data.campOnly == true
		self.campOnly = campOnly
		self.timer.Text = campOnly and "Press Go now" or `Leaving in {v9}s`
		local foot = self.foot
		local text

		if campOnly then
			text = `Server only · {count}/{v7}`
		elseif data.full or v7 <= count then
			text = `Squad full! Taking off in {v9}s`
		elseif v10 > 1 then
			text = `Raiders from {v10} camps · {count}/{v7}`
		elseif data.cross == true then
			text = `Finding raiders from other camps · {count}/{v7}`
		else
			text = `Waiting for raiders · {count}/{v7}`
		end

		foot.Text = text
	end

	self:updateDots()
end

function RaidPanel:onMatched(p)
	if not self.shown then
		return
	end

	self.leaving = true
	self.goButton.setEnabled(false)
	self.leaveButton.setEnabled(false)
	self.timer.Text = "Taking off!"
	local v5 = type(p) ~= "table" and 1 or math.max(1, (math.floor(tonumber(p.camps) or 1)))
	self.foot.Text = not (v5 > 1) and "Squad ready · Hold on tight!" or `Squad ready from {v5} camps · Hold on tight!`

	Sounds.play("UIOpen")
end

function RaidPanel:refreshNew(data)
	local v5

	if data.id == nil then
		v5 = false
	else
		v5 = (self.newUntil[data.id] or 0) > self.time
	end

	if data.newTag.Visible ~= v5 then
		data.newTag.Visible = v5
		data.edge.Enabled = v5
	end
end

function RaidPanel:showJoin(p: string)
	self.joinLabel.Text = `{p} joined from another camp!`
	self.join.Visible = true
	self.joinUntil = self.time + 2.6
	Kit.popIn(self.joinScale)
	Sounds.play("Ping", 0.7, 1.15)
end

function RaidPanel:updateDots()
	local v5 = string.rep(".", math.floor(self.time / 0.4) % 3 + 1)
	local text

	if self.campOnly then
		text = `Waiting for friends{v5}`
	else
		text = `Searching{v5}`
	end

	for _, seat in self.seats do
		if seat.searching.Visible and seat.searching.Text ~= text then
			seat.searching.Text = text
		end
	end
end

function RaidPanel:update(p: number)
	self.time += p

	if not self.shown then
		return
	end

	if self.searching > 0 then
		self:updateDots()
	end

	for _, seat in self.seats do
		if seat.newTag.Visible then
			self:refreshNew(seat)
		end
	end

	if self.join.Visible and self.time >= self.joinUntil then
		self.join.Visible = false
	end
end

return RaidPanel