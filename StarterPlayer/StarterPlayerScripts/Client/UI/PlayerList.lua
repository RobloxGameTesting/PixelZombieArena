local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Net = require(ReplicatedStorage.Shared.Net)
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

local v5 = { "PlayerFriendedEvent", "PlayerUnfriendedEvent" }

local function friendStatus(p) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return Players.LocalPlayer:GetFriendStatus(p)
	end)

	return if success then result else Enum.FriendStatus.Unknown
end

local v6 = { server = Color3.fromRGB(34, 118, 140), match = Color3.fromRGB(150, 62, 44) }

local function statusChip(parent, p: string, value: number?)
	local parent2 = Create("Frame", {
		Size = UDim2.fromOffset(0, textSize2 + 10),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = v6[p] or v6.server,
		BorderSizePixel = 0,
		LayoutOrder = value or 0,
		Parent = parent
	}, {
		Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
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
		Text = p == "match" and "In a match" or "In another camp",
		TextSize = textSize2,
		TextColor3 = Color3.new(1, 1, 1),
		Parent = parent2
	})

	return parent2
end

local PlayerList = {}
PlayerList.__index = PlayerList

function PlayerList.new(connections, p)
	local object = setmetatable({}, PlayerList)
	object.myId = Players.LocalPlayer.UserId
	object.friendsMode = p ~= nil and p.friends == true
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

	Kit.fit(object.window.scale, object.gui, vector2, 16, 1.1, connections)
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
	object.rows = {}
	object.friendCells = {}
	object:watchFriends(connections)
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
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
	table.clear(self.friendInfo)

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

	self:build()
	self:scrollFriends()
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
		local create = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = parent
		}, {
			Create("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		})

		statusChip(create, "match")
		return create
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

function PlayerList:watchFriends(connections)
	task.spawn(function()
		local set = {}

		for _ = 1, 5 do
			for _, v7 in v5 do
				if set[v7] then
					continue
				end

				local success, core = pcall(StarterGui.GetCore, StarterGui, v7)

				if not (success and typeof(core) == "Instance" and core:IsA("BindableEvent")) then
					continue
				end

				set[v7] = true
				table.insert(connections, core.Event:Connect(function()
					self:refreshFriends()
				end))
			end

			if set[v5[1]] and set[v5[2]] then
				break
			end

			task.wait(2)
		end
	end)
end

function PlayerList:refreshFriends()
	for _, friendCell in self.friendCells do
		if friendCell.player.Parent then
			friendCell.set(friendStatus(friendCell.player)) -- inferred equivalent call
		end
	end
end

local function createFriendCell(object, row, playerByUserId)
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(v3 - 8, v),
		BackgroundTransparency = 1,
		Parent = row
	})

	local friendCell = { player = playerByUserId }
	local button = Kit.button({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
		Kind = "primary",
		Text = "+",
		TextSize = 24,
		OnClick = function()
			if pcall(StarterGui.SetCore, StarterGui, "PromptSendFriendRequest", playerByUserId) then
				friendCell.set(Enum.FriendStatus.FriendRequestSent)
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
		v7 = object:createAction(parent, playerByUserId.UserId, object.friendInfo[playerByUserId.UserId])
	else
		v7 = nil
	end

	function friendCell.set(p)
		local visible = p == Enum.FriendStatus.Friend
		button.root.Visible = not visible and p ~= Enum.FriendStatus.FriendRequestSent
		label.Visible = p == Enum.FriendStatus.FriendRequestSent
		icon.Visible = visible and v7 == nil

		if v7 then
			v7.Visible = visible
		end
	end
	friendCell.set(friendStatus(playerByUserId)) -- inferred equivalent call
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

	local bestWave = data.bestWave or 0

	if bestWave > 0 then
		Kit.label({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12 - v3, 0.5, 0),
			Size = UDim2.fromOffset(52, v),
			FontFace = Style.font.display,
			Text = tostring(bestWave),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Right,
			Outline = 1.5,
			Parent = row
		})

		Kit.icon("trophy", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -68 - v3, 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			Parent = row
		})
	end

	return row
end

function PlayerList:setEntries(entries)
	self.entries = entries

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

	for _, row in self.rows do
		row:Destroy()
	end

	table.clear(self.rows)
	table.clear(self.friendCells)
	local clone = table.clone(entries)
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
		local playerByUserId = not v8 and Players:GetPlayerByUserId(v7.userId)

		if playerByUserId then
			table.insert(self.friendCells, createFriendCell(self, row, playerByUserId))
		end
	end

	if self.friendsMode then
		local userIdSet = {}

		for _, v7 in clone do
			userIdSet[v7.userId] = true
		end

		local count = #clone
		local v7 = {}

		for k, info in self.friendInfo do
			if userIdSet[k] or not (info.state == "server" or info.state == "match") then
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
				Size = UDim2.new(1, -(v2 + 16) - v3 - 6, 1, 0),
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

			local v9 = (info.state == "match" and 10 or 15) * textSize2 * 0.56 + 16 + 8
			Create("UISizeConstraint", {
				MaxSize = Vector2.new(math.max(40, 448 - (v2 + 16) - v3 - 6 - 10 - v9), 1e999),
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
end

function PlayerList.destroy(p)
	p.gui:Destroy()
end

return PlayerList