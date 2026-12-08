local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Net = require(ReplicatedStorage.Shared.Net)
local Friends = require(script.Parent.Parent.Friends)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Create)
local Kit = require(script.Parent.Kit)
local Style = require(script.Parent.Style)

local color = Style.color
local vector2 = Vector2.new(480, 470)

local touch = Kit.isTouch()
local v = touch and 50 or 44
local textSize = touch and 21 or 18
local textSize2 = touch and 20 or 15
local v2 = touch and 38 or 34
local v3 = touch and 96 or 86
local vector2_2

if touch then
	vector2_2 = Vector2.new(86, 40)
else
	vector2_2 = Vector2.new(76, 34)
end

local v4 = vector2.X - 32 - 10 - 32 - 110 - v3
local vector2_3

if touch then
	vector2_3 = Vector2.new(42, 40)
else
	vector2_3 = Vector2.new(36, 34)
end

local v5 = {
	long = "WWWWWMMMMMWWWWWMMMMM",
	server = "MilaInAnotherCampXX",
	away = "ZoeZombieHunter2017"
}
local function devRows()
	local devFriendRows

	if RunService:IsStudio() then
		devFriendRows = workspace:GetAttribute("DevFriendRows")
	end

	local result = {}

	if typeof(devFriendRows) == "string" and devFriendRows ~= "" then
		for k, v6 in string.split(devFriendRows, ",") do
			table.insert(result, {
				key = v6,
				userId = -1000 - k
			})
		end
	end

	return result
end

local v6 = { server = Color3.fromRGB(34, 118, 140), match = Color3.fromRGB(150, 62, 44) }

local function statusChip(parent, p: string, value: number?, flag: boolean?)
	local udim = UDim.new(0, flag and 4 or 8)
	local parent2 = Create("Frame", {
		Size = UDim2.fromOffset(0, textSize2 + 10),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = v6[p] or v6.server,
		BorderSizePixel = 0,
		LayoutOrder = value or 0,
		Parent = parent
	}, {
		Create("UIPadding", { PaddingLeft = udim, PaddingRight = udim }),
		Create("UIStroke", {
			Color = Color3.fromRGB(14, 12, 20),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		})
	})

	Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.heavy,
		Text = p == "match" and "In a match" or "Other camp",
		TextSize = flag and touch and 18 or textSize2,
		TextColor3 = Color3.new(1, 1, 1),
		Parent = parent2
	})

	return parent2
end

local PlayerList = {}
PlayerList.__index = PlayerList

function PlayerList.new(list, data)
	local object = setmetatable({}, PlayerList)
	object.myId = Players.LocalPlayer.UserId
	object.friendsMode = data ~= nil and data.friends == true
	object.onRow = data and data.onRow
	object.rowBlock = data and data.rowBlock
	object.friendInfo = {}
	object.askedAt = {}
	object.request = Net.get("Request")
	object.gui = Create("ScreenGui", {
		Name = "PlayerList",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 11,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	object.window = Kit.window({
		Title = "Players",
		Icon = "party",
		OnClose = function()
			object.window.close()
		end,
		Size = vector2,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = false,
		Parent = object.gui
	})

	Kit.fit(object.window.scale, object.gui, vector2, 16, 1.1, list)
	object.list = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(16, 72),
		Size = UDim2.new(1, -32, 1, -88),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = color.textDim,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = object.window.root
	}, { Create("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.list.Size = UDim2.new(1, -32 + object.list.ScrollBarThickness - 6, 1, -88)

	object.note = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -8),
		Size = UDim2.new(1, -16, 0, 44),
		BackgroundColor3 = Color3.fromRGB(16, 18, 28),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 6,
		Parent = object.window.root
	})

	object.noteText = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = Style.font.heavy,
		Text = "",
		TextSize = textSize,
		TextColor3 = color.deny,
		TextXAlignment = Enum.TextXAlignment.Center,
		Fit = 12,
		ZIndex = 7,
		Parent = object.note
	})

	object.noteToken = 0
	object.rows = {}
	object.friendCells = {}
	table.insert(list, Friends.onChanged(function()
		object:refreshFriends()
	end))

	table.insert(list, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.Tab then
			object:toggle()
		end
	end))

	return object
end

function PlayerList:toggle()
	if self.window.isOpen() then
		self.window.close()
		return
	end

	if self.dirty then
		self.dirty = false
		self:build()
	end

	self:refreshFriends()
	self.window.open()
	self:pollFriends()
end

function PlayerList:showNote(text: string)
	Sounds.play("Denied")
	self.noteToken += 1
	local noteToken = self.noteToken
	self.noteText.Text = text
	self.note.Visible = true
	task.delay(2.5, function()
		if self.noteToken == noteToken then
			self.note.Visible = false
		end
	end)
end

function PlayerList.isOpen(p)
	return p.window.isOpen()
end

function PlayerList:openFriends()
	self.scrollToFriends = true

	if self.window.isOpen() then
		self:scrollFriends()
	else
		self:toggle()
	end
end

function PlayerList:scrollFriends()
	local friendsHeader = self.friendsHeader

	if not self.scrollToFriends or not friendsHeader or friendsHeader.Parent ~= self.list then
		return
	end

	self.scrollToFriends = false
	task.defer(function()
		if friendsHeader.Parent == self.list then
			local v7 = friendsHeader.AbsolutePosition.Y - self.list.AbsolutePosition.Y + self.list.CanvasPosition.Y
			self.list.CanvasPosition = Vector2.new(0, (math.max(0, v7)))
		end
	end)
end

function PlayerList:pollFriends()
	if self.friendsMode and not self.polling then
		self.polling = true
		task.spawn(function()
			while self.window.isOpen() and self.gui.Parent do
				self.request:FireServer("FriendStatus")
				task.wait(5)
			end

			self.polling = false
		end)
	end
end

function PlayerList:setFriendStatus(items)
	local friendInfo = self.friendInfo
	self.friendInfo = {}

	if typeof(items) == "table" then
		for k, item in items do
			local v7 = tonumber(k)

			if not (v7 and typeof(item) == "table" and typeof(item.state) == "string") then
				continue
			end

			self.friendInfo[v7] = item
		end
	end

	if not self.window.isOpen() then
		self.dirty = true
		return
	end

	if not self:sameFriends(friendInfo) then
		self:build()
	end

	self:scrollFriends()
end

function PlayerList:sameFriends(items): boolean
	for k, v7 in self.friendInfo do
		local item = items[k]

		if not item or item.state ~= v7.state or item.zone ~= v7.zone or item.name ~= v7.name then
			return false
		end

		local v8 = self.askedAt[k]

		if v8 and os.clock() - v8 >= 30 then
			self.askedAt[k] = nil
			return false
		end
	end

	for k in items do
		if not self.friendInfo[k] and k > 0 then
			return false
		end
	end

	return true
end

function PlayerList:friendAction(p: number, p2: string)
	if p2 == "camp" then
		if self.askedAt[p] and os.clock() - self.askedAt[p] < 30 then
			return
		end

		self.askedAt[p] = os.clock()
		self.request:FireServer("FriendAsk", p)
		self:build()
	else
		self.request:FireServer("FriendJoin", p)
		self.window.close()
	end
end

function PlayerList:createAction(parent, p: number, p2)
	if not p2 then
		return nil
	end

	if p2.state == "match" then
		local parent2 = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = parent
		}, {
			Create("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		})

		statusChip(parent2, "match", nil, true)
		return parent2
	else
		local v7

		if p2.state == "camp" and self.askedAt[p] ~= nil then
			v7 = os.clock() - self.askedAt[p] < 30
		else
			v7 = false
		end

		return Kit.button({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			Kind = v7 and "secondary" or p2.state == "camp" and "accent" or "primary",
			Text = v7 and "Asked" or p2.state == "camp" and "Ask" or "Join",
			TextSize = touch and 20 or 18,
			OnClick = function()
				self:friendAction(p, p2.state)
			end,
			Parent = parent
		}).root
	end
end

function PlayerList:refreshFriends()
	for _, friendCell in self.friendCells do
		if not friendCell.player or friendCell.player.Parent then
			friendCell.set()
		end
	end
end

function PlayerList:friendState(p: number)
	if p < 0 then
		for _, v7 in devRows() do
			if v7.userId == p then
				if v7.key == "none" or v7.key == "long" then
					return "none"
				end

				return if v7.key == "sent" then "sent" else "friend"
			end
		end
	end

	if self.friendInfo[p] then
		return "friend"
	end

	return (Friends.status(p))
end

local function createFriendCell(object, row, userId: number, player)
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(v3 - 8, v),
		BackgroundTransparency = 1,
		Parent = row
	})

	local friendCell = { userId = userId, player = player }
	local button = Kit.button({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
		Kind = "primary",
		Text = "+",
		TextSize = 24,
		OnClick = function()
			if player and pcall(StarterGui.SetCore, StarterGui, "PromptSendFriendRequest", player) then
				Friends.markSent(userId)
				friendCell.set()
			end
		end,
		Parent = parent
	})

	local label = Kit.label({
		Size = UDim2.fromScale(1, 1),
		FontFace = Style.font.heavy,
		Text = "Sent",
		TextSize = textSize2,
		TextColor3 = color.textDim,
		Visible = false,
		Parent = parent
	})

	local icon = Kit.icon("check", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(26, 26),
		Visible = false,
		Parent = parent
	})
	local v7

	if object.friendsMode then
		v7 = object:createAction(parent, userId, object.friendInfo[userId])
	else
		v7 = nil
	end

	function friendCell.set()
		local friendState = object:friendState(userId)
		button.root.Visible = friendState == "none"
		label.Visible = friendState == "sent"
		icon.Visible = friendState == "friend" and v7 == nil

		if v7 then
			v7.Visible = friendState == "friend"
		end
	end
	friendCell.set()
	return friendCell
end

local function createRow(parent, data, k: number, flag: boolean)
	local row = Kit.inset({
		Size = UDim2.new(1, -(4 + parent.ScrollBarThickness), 0, v),
		LayoutOrder = k,
		BackgroundTransparency = flag and 0.05 or 0.25,
		Parent = parent
	})

	local v7 = Classes[data.class or "Survivor"] or Classes.Survivor
	Kit.snapIcon(Kit.icon(v7.emblem, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		Parent = row
	}))

	local parent2 = Create(
		"Frame",
		{
			Position = UDim2.fromOffset(48, 0),
			Size = UDim2.new(0, v4, 1, 0),
			BackgroundTransparency = 1,
			Parent = row
		},
		{ Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)
	local v8

	if data.medal then
		v8 = Leaderboards.medalById[data.medal]
	end

	local label = Kit.label
	local v9 = {
		AutoLocalize = false,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Style.font.heavy,
		Text = 0,
		RichText = 0,
		TextSize = 0,
		TextColor3 = 0,
		TextXAlignment = 0,
		TextTruncate = 0,
		LayoutOrder = 1,
		Parent = 0
	}
	local v10 = data.vip and "<font color=\"#FFD054\">[VIP]</font> " or ""
	local v11

	if flag then
		v11 = `{data.name} (You)`
	else
		v11 = data.name
	end

	v9.Text = v10 .. v11
	v9.RichText = data.vip == true
	v9.TextSize = textSize
	local textColor = if flag then color.selected else color.text
	v9.TextColor3 = textColor
	v9.TextXAlignment = Enum.TextXAlignment.Left
	v9.TextTruncate = Enum.TextTruncate.AtEnd

	v9.Parent = parent2
	local parent3 = label(v9)

	Create("UISizeConstraint", {
		MaxSize = Vector2.new(v4 - (v8 and 28 or 0), 1e999),
		Parent = parent3
	})

	if v8 then
		Kit.icon(v8.icon, { Size = UDim2.fromOffset(24, 24), LayoutOrder = 2, Parent = parent2 })
	end

	local v12

	if data.nameHard == true then
		v12 = (data.hardWave or 0) > 0
	else
		v12 = false
	end

	local v13

	if v12 then
		v13 = data.hardWave
	else
		v13 = data.bestWave or 0
	end

	if not (v13 > 0) then
		return row
	end

	local label2 = Kit.label
	local v14 = {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12 - v3, 0.5, 0),
		Size = UDim2.fromOffset(52, v),
		FontFace = Style.font.display,
		Text = tostring(v13),
		TextSize = 20,
		TextColor3 = 0,
		TextXAlignment = 0,
		Outline = 1.5,
		Parent = 0
	}
	local textColor2

	if v12 then
		textColor2 = Color3.fromRGB(255, 150, 140)
	end

	v14.TextColor3 = textColor2
	v14.TextXAlignment = Enum.TextXAlignment.Right

	v14.Parent = row
	label2(v14)

	local icon = Kit.icon("trophy", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -68 - v3, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		Parent = row
	})

	Kit.setTrophy(icon, v12)

	return row
end

function PlayerList:createRowHit(parent, p)
	local create = Create("TextButton", {
		Size = UDim2.new(1, -v3, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 3,
		Parent = parent
	})

	local function lit(flag: boolean) -- 1 equivalent call inferred from this helper
		create.BackgroundTransparency = flag and 0.9 or 1
	end

	for k, v7 in {
		[create.MouseEnter] = true,
		[create.MouseLeave] = false,
		[create.SelectionGained] = true,
		[create.SelectionLost] = false
	} do
		k:Connect(function()
			lit(v7) -- inferred equivalent call
		end)
	end

	create.Activated:Connect(function()
		local v7 = self.rowBlock and self.rowBlock(p)

		if v7 then
			self:showNote(v7)
			return
		end

		Sounds.play("UIClick")
		self.window.close()
		self.onRow(p)
	end)
end

function PlayerList:setEntries(entries)
	self.entries = entries

	if not self.friendsMode then
		for _, entry in entries do
			if entry.userId and entry.userId ~= self.myId and Players:GetPlayerByUserId(entry.userId) then
				Friends.status(entry.userId)
			end
		end
	end

	if self.window.isOpen() then
		self:build()
	else
		self.dirty = true
	end
end

function PlayerList:sectionHeader(text: string, layoutOrder: number, flag: boolean)
	local v7 = Create("Frame", {
		Size = UDim2.new(1, -(4 + self.list.ScrollBarThickness), 0, textSize2 + (flag and 30 or 14)),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = self.list
	})

	if flag then
		self.friendsHeader = v7
		Create("Frame", {
			Position = UDim2.fromOffset(0, 6),
			Size = UDim2.new(1, 0, 0, 3),
			BackgroundColor3 = color.selected,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Parent = v7
		})
	end

	Kit.label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 6, 1, -2),
		Size = UDim2.new(1, -12, 0, textSize2 + 6),
		FontFace = Style.font.heavy,
		Text = text,
		TextSize = textSize2 + 2,
		TextColor3 = color.selected,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = v7
	})

	table.insert(self.rows, v7)
	return v7
end

function PlayerList:build()
	local entries = self.entries or {}
	local canvasPosition = self.list.CanvasPosition

	for _, row in self.rows do
		row:Destroy()
	end

	table.clear(self.rows)
	table.clear(self.friendCells)
	local clone = table.clone(entries)
	local userIdSet = {}

	for _, v7 in devRows() do
		local key = v7.key
		userIdSet[v7.userId] = true

		if key ~= "server" and key ~= "away" then
			table.insert(clone, {
				userId = v7.userId,
				name = v5[key] or `{key}Friend`,
				class = "Medic",
				bestWave = 128
			})
		end

		if
			self.friendsMode
			and (key == "truck" or key == "camp" or key == "match" or key == "server" or key == "away")
		then
			self.friendInfo[v7.userId] = {
				state = key == "away" and "match" or key,
				name = v5[key],
				zone = 1
			}
		end
	end

	table.sort(clone, function(a, b)
		local v7 = a.userId == self.myId

		if v7 == (b.userId == self.myId) then
			return string.lower(a.name or "") < string.lower(b.name or "")
		end

		return v7
	end)

	if self.friendsMode then
		self:sectionHeader(`In this camp ({#clone})`, 0, false)
	end

	for k, v7 in clone do
		local v8 = v7.userId == self.myId
		local row = createRow(self.list, v7, k, v8)
		table.insert(self.rows, row)

		if self.onRow then
			self:createRowHit(row, v7)
		end

		local playerByUserId = not v8 and Players:GetPlayerByUserId(v7.userId)

		if playerByUserId or userIdSet[v7.userId] then
			table.insert(self.friendCells, createFriendCell(self, row, v7.userId, playerByUserId or nil))
		end
	end

	if self.friendsMode then
		local userIdSet2 = {}

		for _, v7 in clone do
			userIdSet2[v7.userId] = true
		end

		local count = #clone
		local v7 = {}

		for k, info in self.friendInfo do
			if userIdSet2[k] or not (info.state == "server" or info.state == "match") then
				continue
			end

			table.insert(v7, { userId = k, info = info })
		end

		table.sort(v7, function(a, b): boolean
			if (a.info.state == "server") == (b.info.state == "server") then
				return string.lower(a.info.name or "") < string.lower(b.info.name or "")
			end

			return a.info.state == "server"
		end)

		if #v7 > 0 then
			count += 1
			self:sectionHeader(`Friends online ({#v7})`, count, true)
		end

		for _, v8 in v7 do
			local userId = v8.userId
			local info = v8.info

			local v9 = info.state == "match" and 0 or v3
			count += 1
			local inset = Kit.inset({
				Size = UDim2.new(1, -(4 + self.list.ScrollBarThickness), 0, v),
				LayoutOrder = count,
				BackgroundTransparency = 0.35,
				Parent = self.list
			})

			Create("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = UDim2.fromOffset(v2, v2),
				BackgroundColor3 = Color3.fromRGB(46, 52, 78),
				Image = `rbxthumb://type=AvatarHeadShot&id={userId}&w=48&h=48`,
				Parent = inset
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Create("UIStroke", { Color = Color3.fromRGB(14, 12, 20), Thickness = 2 })
			})

			local parent = Create("Frame", {
				Position = UDim2.fromOffset(v2 + 16, 0),
				Size = UDim2.new(1, -(v2 + 16) - v9 - 6, 1, 0),
				BackgroundTransparency = 1,
				Parent = inset
			}, { Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder
				}) })

			statusChip(parent, info.state, 2)
			local label = Kit.label({
				AutoLocalize = false,
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				FontFace = Style.font.heavy,
				Text = info.name or "Friend",
				TextSize = textSize,
				TextColor3 = color.text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 1,
				Parent = parent
			})

			local v10 = textSize2 * 10 * 0.56 + 16 + 8
			Create("UISizeConstraint", {
				MaxSize = Vector2.new(math.max(40, 448 - (v2 + 16) - v9 - 6 - 10 - v10), 1e999),
				Parent = label
			})

			if info.state ~= "match" then
				self:createAction(Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(v3 - 8, v),
					BackgroundTransparency = 1,
					Parent = inset
				}), userId, info)
			end

			table.insert(self.rows, inset)
		end
	end

	self.window.title.Text = `Players ({#clone})`

	if canvasPosition.Y > 0 then
		self.list.CanvasPosition = canvasPosition
		task.defer(function()
			if self.list.Parent and not self.scrollToFriends then
				self.list.CanvasPosition = canvasPosition
			end
		end)
	end
end

function PlayerList.destroy(p)
	p.gui:Destroy()
end

return PlayerList