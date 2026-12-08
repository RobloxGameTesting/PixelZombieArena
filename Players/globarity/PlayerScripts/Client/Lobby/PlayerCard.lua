local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Daily = require(ReplicatedStorage.Shared.Defs.Daily)
local Thumbs = require(ReplicatedStorage.Shared.Defs.Thumbs)
local Net = require(ReplicatedStorage.Shared.Net)
local shortNumber = require(ReplicatedStorage.Shared.Util.shortNumber)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local Friends = require(script.Parent.Parent.Friends)
local Haptics = require(script.Parent.Parent.Haptics)
local InputMode = require(script.Parent.Parent.InputMode)
local Look = require(script.Parent.Parent.Look)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local FriendIcon = require(script.Parent.Parent.UI.FriendIcon)
local Kit = require(script.Parent.Parent.UI.Kit)
local PetArt = require(script.Parent.Parent.UI.PetArt)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font
local color2 = Color3.new(1, 1, 1)
local touch = Kit.isTouch()

local vector2 = Vector2.new(300, 242)

local v = Kit.WINDOW_HEADER + 8 + vector2.Y + 12
local v2 = 10 + vector2.X + 10
local v3 = 570 - v2 - 10 - 4

local v4 = { base = 686, min = 0.48, max = 1 }
local v5 = { base = 824, min = 0.75, max = 1.6 }
local v6 = touch and 44 or 24
local color3 = Color3.fromRGB(64, 222, 110)
local color4 = Color3.fromRGB(57, 67, 92)
local color5 = Color3.fromRGB(255, 122, 106)
local color6 = Color3.fromRGB(126, 224, 138)

local function numberText(p: number) -- 4 equivalent calls inferred from this helper
	if p >= 100000 then
		return (shortNumber(p))
	end

	return (withCommas(p))
end

local PlayerCard = {}
PlayerCard.__index = PlayerCard

function PlayerCard.new(lobbyView)
	local object = setmetatable({}, PlayerCard)
	object.lobbyView = lobbyView
	object.request = Net.get("Request")
	object.gui = lobbyView.view.hudGui
	object.time = 0
	object.touches = {}
	object.touchCount = 0
	object.stickAt = -1e999
	object.gaveNow = {}
	object.extra = {}
	object:build()
	object:connect()
	return object
end

function PlayerCard:build()
	local v7 = Create("Frame", {
		Name = "PlayerCard",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 24,
		Parent = self.gui
	})

	self.holder = v7
	self.scale = Create("UIScale", { Parent = v7 })
	self.window = Kit.window({
		OnClose = function()
			self:close()
		end,
		Size = Vector2.new(570, v),
		BackgroundTransparency = 0,
		Visible = false,
		Parent = v7
	})

	self.window.scale:SetAttribute("BaseScale", 1)
	self.window.title.Visible = false
	local header = self.window.header
	local body = self.window.body

	self.nameLine = Create("Frame", {
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(0, 100, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = header
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	self.vip = Kit.snapIcon(Kit.icon("vip", {
		Size = UDim2.fromOffset(28, 26),
		LayoutOrder = 1,
		Visible = false,
		ZIndex = 3,
		Parent = self.nameLine
	}))

	self.name = Kit.label({
		AutoLocalize = false,
		Size = UDim2.new(0, 100, 1, 0),
		FontFace = font.heavy,
		TextSize = 30,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Outline = 2,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = self.nameLine
	})

	self.medal = Kit.snapIcon(Kit.icon("medalGold", {
		Size = UDim2.fromOffset(26, 26),
		LayoutOrder = 3,
		Visible = false,
		ZIndex = 3,
		Parent = self.nameLine
	}))

	local size = FriendIcon.size()
	self.friendSpot = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -68, 0.5, -1),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = header
	})

	local v8 = {
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		ClipsDescendants = true,
		Parent = body
	}
	local v9

	if PixelUi.on() then
		v9 = PixelUi.image("ui_card", v8)
	else
		v9 = Kit.inset(v8)
	end

	self.stage = v9
	Kit.stand(v9, UDim.new(0.5, 18), UDim.new(1, -46), 150, Color3.fromRGB(255, 220, 140))
	self.stand = Create("Frame", {
		Position = UDim2.new(0.5, 18, 1, -46),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = v9
	})

	self.emblem = Kit.snapIcon(Kit.icon("classSurvivor", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(46, 46),
		ZIndex = 5,
		Parent = v9
	}))

	self:buildThumb(v9)

	local parent = Create(
		"Frame",
		{
			Position = UDim2.fromOffset(v2, 8),
			Size = UDim2.fromOffset(v3, vector2.Y),
			BackgroundTransparency = 1,
			Parent = body
		},
		{ Create("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) }
	)

	self.className = Kit.label({
		Size = UDim2.new(1, 0, 0, 36),
		FontFace = font.heavy,
		TextSize = 29,
		Fit = 23,
		LayoutOrder = 1,
		Parent = parent
	})

	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = color.textDim,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = parent
	})

	self.best = self:createRow(parent, 3, "Best wave", "trophy")
	self.hard = self:createRow(parent, 4, "Hard wave")
	self.kills = self:createRow(parent, 5, "Kills")
	self.hard.value.TextColor3 = color5
end

function PlayerCard:createRow(parent, layoutOrder: number, text: string, p: string?)
	local v7 = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = parent
	})
	local v8 = p and 40 or 0
	local icon

	if p then
		icon = Kit.snapIcon(Kit.icon(p, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(30, 34),
			Parent = v7
		}))
	end

	return {
		root = v7,
		label = Kit.label({
			Position = UDim2.fromOffset(v8, 0),
			Size = UDim2.new(0, 132, 1, 0),
			FontFace = font.heavy,
			Text = text,
			TextSize = 26,
			Fit = 23,
			TextColor3 = color.textDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = v7
		}),
		value = Kit.label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(1, -v8 - 132, 1, 0),
			FontFace = font.heavy,
			TextSize = 26,
			Fit = 23,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = v7
		}),
		icon = icon
	}
end

function PlayerCard:buildThumb(parent)
	local v7 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -35, 1, -35),
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = Color3.fromRGB(27, 34, 51),
		BackgroundTransparency = 0.06,
		ZIndex = 6,
		Parent = parent
	}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	local stroke = Create("UIStroke", {
		Color = color3,
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = v7
	})

	local scale = Create("UIScale", { Parent = v7 })
	local snapIcon = Kit.snapIcon(Kit.icon("thumbUp", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(34, 34),
		ZIndex = 7,
		Parent = v7
	}))

	local bar = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, -15, 1, -7),
		Size = UDim2.fromOffset(0, 5),
		BackgroundColor3 = color3,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 8,
		Parent = v7
	})

	local label = Kit.label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -70, 1, -35),
		Size = UDim2.fromOffset(84, 34),
		FontFace = font.heavy,
		TextSize = 26,
		Fit = 23,
		TextXAlignment = Enum.TextXAlignment.Right,
		Outline = 2.5,
		ZIndex = 6,
		Parent = parent
	})

	local v8 = {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = 0,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		SelectionOrder = -1,
		ZIndex = 10,
		Parent = 0
	}
	local size

	if touch then
		size = UDim2.fromOffset(94, 94)
	else
		size = UDim2.fromOffset(72, 72)
	end

	v8.Size = size

	v8.Parent = parent
	local hit = Create("TextButton", v8)

	self.thumb = {
		face = v7,
		stroke = stroke,
		scale = scale,
		icon = snapIcon,
		bar = bar,
		count = label,
		hit = hit
	}

	hit.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.ButtonA
		then
			self.pressedAt = os.clock()
		end
	end)
	hit.Activated:Connect(function(p)
		local v9 = self.pressedAt
		self.pressedAt = nil

		if not v9 and p and p.KeyCode == Enum.KeyCode.ButtonA then
			v9 = os.clock()
		end

		if v9 and (self.unlockAt or 1e999) <= v9 then
			self:giveThumb()
		end
	end)
end

function PlayerCard:place()
	local absoluteSize = self.gui.AbsoluteSize

	if absoluteSize.Y <= 0 then
		return
	end

	local v7 = if touch then v4 else v5
	local scale = math.clamp(absoluteSize.Y / v7.base * (InputMode.tenFoot() and 1.15 or 1), v7.min, v7.max)
	self.scale.Scale = scale
	local side = self.lobbyView.hud.side
	local v8 = side.AbsolutePosition.X - self.gui.AbsolutePosition.X + side.AbsoluteSize.X
	local v9

	if touch then
		v9 = 2
	else
		local v10 = absoluteSize.Y * 0.33
		local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		local success, core = pcall(StarterGui.GetCore, StarterGui, "ChatActive")

		if
			chatWindowConfiguration
			and chatWindowConfiguration.Enabled
			and success
			and core == true
			and chatWindowConfiguration.AbsoluteSize.Y > 0
		then
			v10 = math.max(
				v10,
				chatWindowConfiguration.AbsolutePosition.Y + chatWindowConfiguration.AbsoluteSize.Y + 12
			)
		end

		v9 = math.max(2, (math.min(v10, absoluteSize.Y - (v + 92) * scale)))
	end

	self.holder.Position = UDim2.fromOffset(math.floor(v8 + (touch and 10 or 16)), (math.floor(v9)))
end

function PlayerCard:placeBlock(): nil | string
	local lobbyView = self.lobbyView
	local me = lobbyView.me

	if lobbyView.tower ~= nil then
		return "Leave the tower to open profiles"
	end

	if me.boarding == true or me.seated == true and not me.bench then
		return "Get off to open profiles"
	end

	if lobbyView.range == nil or lobbyView.range.active ~= true then
		return nil
	end

	return "Leave the range to open profiles"
end

function PlayerCard:blocked()
	local lobbyView = self.lobbyView
	return self:placeBlock() ~= nil
		or lobbyView:getOpenMenu() ~= nil
		or (lobbyView.party:isSetupOpen() or lobbyView.raidSetup ~= nil and lobbyView.raidSetup:isOpen() or lobbyView.playerList:isOpen())
end

function PlayerCard:origin()
	return self.lobbyView.view.gameGui.AbsolutePosition
end

function PlayerCard:personAt(vector2_2: Vector2)
	local lobbyView = self.lobbyView
	local view = lobbyView.view
	local origin = self:origin()

	local function inside(x: number, y: number, p: number, p2: number): boolean -- 3 equivalent calls inferred from this helper
		local v7 = math.max(0, (v6 - (p - x)) / 2)
		local v8 = math.max(0, (v6 - (p2 - y)) / 2)
		local x2 = vector2_2.X

		if x - v7 <= x2 and vector2_2.X <= p + v7 then
			local y2 = vector2_2.Y

			if y - v8 <= y2 then
				return vector2_2.Y <= p2 + v8
			end

			return false
		end

		return false
	end

	local height = lobbyView.avatars.Character.height or 76
	local v7 = -1e999
	local v8 = nil

	for k, view2 in lobbyView.avatars.views do
		if not view2.ready or view2.parked or not view2.drawnX then
			continue
		end

		local worldToScreen = view:worldToScreen(view2.drawnX - 17, view2.drawnY - height * 0.9)
		local worldToScreen2 = view:worldToScreen(view2.drawnX + 17, view2.drawnY)
		local v9 = inside(worldToScreen.X, worldToScreen.Y, worldToScreen2.X, worldToScreen2.Y) -- inferred equivalent call

		if not v9 then
			for _, v10 in { view2.nameLabel, view2.badge } do
				local v11 = v10.AbsolutePosition - origin
				local absoluteSize = v10.AbsoluteSize

				if not (absoluteSize.X > 4 and v10.Visible and inside( -- inferred equivalent call
					v11.X,
					v11.Y,
					v11.X + absoluteSize.X,
					v11.Y + absoluteSize.Y
				)) then
					continue
				end

				v9 = true
			end
		end

		local pet = view2.pet

		if not v9 and pet and pet.id and not pet.parked then
			local worldToScreen3 = view:worldToScreen(pet.x - 13, pet.y - 26)
			local worldToScreen4 = view:worldToScreen(pet.x + 13, pet.y)
			v9 = inside(worldToScreen3.X, worldToScreen3.Y, worldToScreen4.X, worldToScreen4.Y) -- inferred equivalent call
		end

		if not (v9 and v7 < view2.drawnY) then
			continue
		end

		v7 = view2.drawnY
		v8 = k
	end

	return v8
end

function PlayerCard:connect()
	local connections = self.lobbyView.connections
	local function pointOf(p) -- 5 equivalent calls inferred from this helper
		return Vector2.new(p.Position.X, p.Position.Y) - self:origin()
	end

	local v7 = nil
	local function begin(input, touch2: boolean, gameProcessed: boolean)
		v7 = nil

		if gameProcessed or self:blocked() then
			return
		end

		local point = pointOf(input) -- inferred equivalent call
		v7 = {
			input = input,
			at = os.clock(),
			point = point,
			slot = self:personAt(point),
			touch = touch2,
			bad = touch2 and (self.touchCount > 1 or os.clock() - self.stickAt < 0.3 or self.lobbyView.controls:hitsDashButton(Vector2.new(input.Position.X, input.Position.Y)))
		}
	end
	local function forget() -- 1 equivalent call inferred from this helper
		table.clear(self.touches)
		self.touchCount = 0
		v7 = nil
	end
	local function finish(input)
		local v8 = v7
		v7 = nil

		if not v8 or v8.bad or self:blocked() then
			return
		end

		local v9 = pointOf(input) -- inferred equivalent call

		if (v9 - v8.point).Magnitude > 8 or v8.touch and os.clock() - v8.at > 0.25 then
			return
		end

		local personAt = self:personAt(v9)

		if v8.slot and personAt == v8.slot then
			self:openSlot(personAt, v8.touch and "Tap" or "Click")
		elseif not (v8.slot or personAt) then
			self:close()
		end
	end
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		if input.UserInputType == Enum.UserInputType.Touch then
			for k in self.touches do
				if not (k.UserInputState == Enum.UserInputState.End or k.UserInputState == Enum.UserInputState.Cancel) then
					continue
				end

				self.touches[k] = nil
				self.touchCount = math.max(0, self.touchCount - 1)

				if v7 and v7.input == k then
					v7 = nil
				end
			end

			if not self.touches[input] then
				self.touches[input] = {
					at = os.clock(),
					point = pointOf(input), -- inferred equivalent call
					moved = false,
					ui = gameProcessed
				}
				self.touchCount += 1
			end

			if v7 then
				v7.bad = true
			else
				begin(input, true, gameProcessed)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not touch then
			v7 = nil

			if not gameProcessed then
				if self:blocked() then
					return
				end

				local point = pointOf(input) -- inferred equivalent call
				v7 = {
					input = input,
					at = os.clock(),
					point = point,
					slot = self:personAt(point),
					touch = false,
					bad = false
				}
			end
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		local touch2 = self.touches[input]

		if touch2 and not touch2.moved and (pointOf(input) - touch2.point).Magnitude > 8 then -- inferred equivalent call
			touch2.moved = true

			if v7 and v7.input == input then
				v7.bad = true
			end
		end
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			local touch2 = self.touches[input]

			if v7 and v7.input == input then
				finish(input)
			end

			if touch2 then
				self.touches[input] = nil
				self.touchCount = math.max(0, self.touchCount - 1)

				if not touch2.ui and (touch2.moved or os.clock() - touch2.at > 0.25) then
					self.stickAt = os.clock()
				end
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and v7 and not v7.touch then
			finish(input)
		end
	end))

	table.insert(connections, UserInputService.WindowFocusReleased:Connect(forget))
	table.insert(connections, GuiService.MenuOpened:Connect(function()
		forget() -- inferred equivalent call
		self:close()
	end))

	table.insert(connections, self.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if self.entry then
			self:place()
		end
	end))

	table.insert(connections, Friends.onChanged(function()
		if self.entry then
			self:refreshFriend()
		end
	end))
end

function PlayerCard:openSlot(p: number, from: string)
	local entry = self.lobbyView.rosterBySlot and self.lobbyView.rosterBySlot[p]

	if not entry then
		return
	end

	self:ring(p)
	Sounds.play("UIClick")

	if entry.userId == Players.LocalPlayer.UserId then
		self:close()
		self.lobbyView:openMenu("Profile")
	else
		if self.entry and self.entry.userId == entry.userId then
			return
		end

		self.pending = {
			entry = entry,
			from = from,
			at = os.clock() + 0.15
		}
	end
end

function PlayerCard:entryBlock(p)
	if p.userId == Players.LocalPlayer.UserId then
		return nil
	end

	return (self:placeBlock())
end

function PlayerCard:openEntry(p)
	if p.userId == Players.LocalPlayer.UserId then
		self.lobbyView:openMenu("Profile")
		return
	end

	if self:blocked() then
		return
	end

	for k, view in self.lobbyView.avatars.views do
		if view.userId ~= p.userId or not view.ready or view.parked then
			continue
		end

		self:ring(k)
	end

	self:show(p, "List")
end

function PlayerCard:ring(p: number)
	local view = self.lobbyView.avatars.views[p]

	if not (view and view.drawnX) then
		return
	end

	local sprites = view.character.sprites
	local v7 = not sprites and 2 or sprites.unit
	local ellipse = PixelUi.ellipse(self.lobbyView.view.layers.Marks, 30, 13, color3, color3, v7, 5, 0.75, 0)
	ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
	ellipse.Position = UDim2.fromScale(view.drawnX, view.drawnY - v7)
	task.delay(0.35, function()
		ellipse:Destroy()
	end)
end

function PlayerCard:isOpen(): boolean
	return self.entry ~= nil
end

function PlayerCard:show(entry, p: string)
	self.pending = nil
	local v7 = self.entry ~= nil
	self.entry = entry
	self.unlockAt = os.clock() + 0.5
	self.pressedAt = nil
	self:place()

	if v7 then
		Kit.popIn(self.window.scale)
		Sounds.play("UIOpen")
	else
		self.window.open()
	end

	self:refresh()
	self.request:FireServer("GuideLog", `Card:Open:{p}`)
end

function PlayerCard:close()
	self.pending = nil

	if not self.entry then
		return
	end

	self.entry = nil
	self.window.close()

	if self.character then
		self.character:destroy()
		self.character = nil
	end

	if self.pet then
		self.pet.destroy()
		self.pet = nil
	end

	self.petKey = nil

	if self.friendIcon then
		self.friendIcon.root:Destroy()
		self.friendIcon = nil
	end

	self.friendKey = nil
end

function PlayerCard:refresh()
	local entry = self.entry

	if not entry then
		return
	end

	local v7 = Classes[entry.class or "Survivor"] or Classes.Survivor
	Kit.setIcon(self.emblem, v7.emblem)
	self.className.Text = v7.name
	local look = entry.look or Look.get()

	if self.character then
		self.character:setLook(look)
	else
		self.character = CharacterArt.ui(self.stand, look, 180, true)
	end

	self.character:setPose(CharacterArt.class().idlePose(self.time))
	self:refreshPet()

	local bestWave = tonumber(entry.bestWave) or 0
	local hardWave = tonumber(entry.hardWave) or 0
	local v8

	if bestWave <= 0 then
		v8 = hardWave <= 0
	else
		v8 = false
	end

	self.best.root.Visible = v8 or bestWave > 0
	self.best.icon.Visible = not v8
	self.best.label.Position = UDim2.fromOffset(v8 and 0 or 40, 0)
	local label = self.best.label
	local size

	if v8 then
		size = UDim2.fromScale(1, 1)
	else
		size = UDim2.new(0, 132, 1, 0)
	end

	label.Size = size
	local label2 = self.best.label
	local textXAlignment

	if v8 then
		textXAlignment = Enum.TextXAlignment.Center
	else
		textXAlignment = Enum.TextXAlignment.Left
	end

	label2.TextXAlignment = textXAlignment
	self.best.label.Text = v8 and "New survivor" or "Best wave"
	local label3 = self.best.label
	local textColor = if v8 then color6 else color.textDim
	label3.TextColor3 = textColor
	local value = self.best.value
	local text

	if v8 then
		text = ""
	else
		text = numberText(bestWave) -- inferred equivalent call
	end

	value.Text = text
	self.hard.root.Visible = hardWave > 0
	local value2 = self.hard.value
	value2.Text = numberText(hardWave) -- inferred equivalent call
	local kills = tonumber(entry.kills) or 0
	local root = self.kills.root
	root.Visible = kills > 0 and not v8
	local value3 = self.kills.value
	value3.Text = numberText(kills) -- inferred equivalent call
	self:refreshFriend()
	self:refreshName()
	self:refreshThumb()
end

function PlayerCard:refreshPet()
	local entry = self.entry
	local formatted = `{entry.pet or ""}:{entry.petGrade or 0}:{entry.petPlain == true}`

	if formatted == self.petKey then
		return
	end

	self.petKey = formatted

	if self.pet then
		self.pet.destroy()
		self.pet = nil
	end

	if entry.pet then
		self.pet = PetArt.figure({
			Size = 88,
			Position = UDim2.new(0, 2, 1, -92),
			ZIndex = 4,
			Grounded = true,
			Parent = self.stage
		})

		self.pet.set(entry.pet, entry.petGrade or 0, false, entry.petPlain == true)
	end
end

function PlayerCard:refreshFriend()
	local entry = self.entry
	local playerByUserId

	if entry.userId > 0 then
		playerByUserId = Players:GetPlayerByUserId(entry.userId)
	end

	local v7 = RunService:IsStudio() and entry.userId < 0
	local v8 = not playerByUserId and (v7 and "none" or "friend") or Friends.status(entry.userId)
	local friendKey = (v8 == "friend" or v8 == "wait") and "none" or `{entry.userId}:{v8}`

	if friendKey == self.friendKey then
		return
	end

	self.friendKey = friendKey

	if self.friendIcon then
		self.friendIcon.root:Destroy()
		self.friendIcon = nil
	end

	if friendKey ~= "none" then
		local create = FriendIcon.create
		local friendSpot = self.friendSpot
		local hit

		if touch then
			hit = UDim2.new(1, 36, 1, 50)
		else
			hit = UDim2.new(1, 8, 1, 14)
		end

		local hitAt

		if touch then
			hitAt = UDim2.new(0.5, -16, 0.5, 0)
		end

		self.friendIcon = create(friendSpot, playerByUserId, v8, {
			snap = true,
			hit = hit,
			hitAt = hitAt,
			tipBelow = true,
			onSent = function()
				self.request:FireServer("GuideLog", "Card:Friend")
			end
		})
	end

	self:refreshName()
end

function PlayerCard:refreshName()
	local entry = self.entry
	local v7

	if entry.medal then
		v7 = Leaderboards.medalById[entry.medal]
	end

	self.vip.Visible = entry.vip == true
	self.medal.Visible = v7 ~= nil

	if v7 then
		Kit.setIcon(self.medal, v7.icon)
	end

	local v8 = 486

	if self.friendIcon then
		v8 -= FriendIcon.size().X + 10
	end

	self.nameLine.Size = UDim2.new(0, v8, 1, 0)

	if entry.vip then
		v8 -= 34
	end

	if v7 then
		v8 -= 32
	end

	local name = entry.name or ""
	self.name.Text = name
	task.spawn(function()
		local v9 = 30
		local v10

		while true do
			local getTextBoundsParams = Instance.new("GetTextBoundsParams")
			getTextBoundsParams.Text = name
			getTextBoundsParams.Font = font.heavy
			getTextBoundsParams.Size = v9
			getTextBoundsParams.Width = 10000
			local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)

			if success then
				v10 = math.ceil(textBoundsAsync.X * 1.06) + 4
			else
				v10 = v8
			end

			if v10 <= v8 or v9 <= 23 then
				break
			end

			v9 -= 1
		end

		if self.entry == entry then
			self.name.TextSize = v9
			self.name.Size = UDim2.new(0, math.min(v10, v8), 1, 0)
		end
	end)
end

function PlayerCard:thumbState(): nil | string
	local profile = self.lobbyView.profile
	local thumbs = profile and profile.thumbs

	if typeof(thumbs) ~= "table" then
		return nil
	end

	local userId = self.entry.userId
	local v7 = thumbs.day == nil or thumbs.day == Daily.today()
	local gave

	if v7 then
		gave = thumbs.gave
	end

	if v7 and self.gaveNow[userId] or typeof(gave) == "table" and gave[tostring(userId)] then
		return "gave"
	end

	if self.waitFor == userId and os.clock() < (self.waitUntil or 0) then
		return "wait"
	end

	if thumbs.ready == false then
		return "new"
	end

	if v7 and thumbs.left ~= nil and thumbs.left <= 0 then
		return "full"
	end

	return "can"
end

function PlayerCard:refreshThumb()
	local entry = self.entry
	local thumb = self.thumb

	if not entry then
		return
	end

	local thumbState = self:thumbState()
	local v7 = math.max(tonumber(entry.thumbs) or 0, self.extra[entry.userId] or 0)
	thumb.face.Visible = thumbState ~= nil or v7 > 0
	thumb.hit.Visible = thumbState ~= nil
	local count = thumb.count
	local text

	if v7 > 0 then
		text = numberText(v7) -- inferred equivalent call
	else
		text = ""
	end

	count.Text = text
	local v8 = thumbState == "can" or thumbState == "wait"
	local v9 = os.clock() < (self.unlockAt or 0)
	local stroke = thumb.stroke
	local color7 = if v8 then color3 else color4
	stroke.Color = color7
	thumb.icon.ImageTransparency = v8 and (v9 and 0.5 or 0) or 0.55
	local count2 = thumb.count
	local textColor = if v8 then color2 else color.textDim
	count2.TextColor3 = textColor
	thumb.bar.Visible = v8 and v9
end

function PlayerCard:giveThumb()
	local entry = self.entry
	local v7 = entry and self:thumbState()

	if v7 == "can" then
		local userId = entry.userId
		local waitUntil = os.clock() + 4
		self.waitFor = userId
		self.waitUntil = waitUntil
		self.request:FireServer("ThumbsUp", entry.userId)
		Sounds.play("UIClick")
		self:refreshThumb()
	elseif v7 == "full" or v7 == "new" then
		Sounds.play("Denied")
		local toast = self.lobbyView.toast
		local v8

		if v7 == "full" then
			v8 = Thumbs.text.cap
		else
			v8 = Thumbs.text.new
		end

		toast:show(v8, color.deny)
	end
end

function PlayerCard:onThumbs(data)
	if typeof(data) ~= "table" then
		return
	end

	local id = tonumber(data.id)

	if self.waitFor == id then
		self.waitFor = nil
	end

	if typeof(data.mine) == "table" and self.lobbyView.profile then
		local thumbs = self.lobbyView.profile.thumbs

		if typeof(thumbs) ~= "table" or thumbs.day ~= data.mine.day then
			table.clear(self.gaveNow)
		end

		self.lobbyView.profile.thumbs = data.mine
		local builtMenu = self.lobbyView:builtMenu("Profile")

		if builtMenu then
			builtMenu:setProfile(self.lobbyView.profile)
		end
	end

	local entry = self.entry

	if data.ok and id then
		self.gaveNow[id] = true

		if entry and entry.userId == id then
			self.extra[id] = tonumber(data.thumbs) or (tonumber(entry.thumbs) or 0) + 1
			Sounds.play("RewardPop")
			Haptics.play("notify", 0.5)
			self.thumb.scale.Scale = 1.4
			Kit.tween(self.thumb.scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	elseif typeof(data.message) == "string" and data.message ~= "" then
		self.lobbyView.toast:show(data.message, color.deny)
	end

	self:refreshThumb()
end

function PlayerCard:setRoster(items)
	table.clear(self.extra)
	local pending = self.pending
	local entry = self.entry
	local v7 = entry == nil or entry.userId < 0
	local v8 = false

	for _, item in items do
		if pending and item.userId == pending.entry.userId then
			pending.entry = item
			v8 = true
		end

		if not (entry and item.userId == entry.userId) then
			continue
		end

		self.entry = item
		self:refresh()
		v7 = true
	end

	if pending and not v8 then
		self.pending = nil
	end

	if not v7 then
		self:close()
	end
end

function PlayerCard:setProfile(p)
	if p and typeof(p.thumbs) == "table" then
		table.clear(self.gaveNow)
	end

	self:refreshThumb()
end

function PlayerCard:update(p: number)
	self.time += p
	local pending = self.pending

	if pending and os.clock() >= pending.at then
		self.pending = nil

		if not self:blocked() then
			self:show(pending.entry, pending.from)
		end
	end

	if not self.entry then
		return
	end

	if self:blocked() then
		self:close()
		return
	end

	self.character:setPose(CharacterArt.class().idlePose(self.time))

	if self.pet then
		self.pet.draw(p, self.time, "idle", 1)
	end

	local v7 = (self.unlockAt or 0) - os.clock()

	if v7 > 0 then
		self.thumb.bar.Size = UDim2.fromOffset(math.floor(30 * (1 - v7 / 0.5)), 5)
	elseif self.thumb.bar.Visible then
		self:refreshThumb()
	end

	if self.waitFor and os.clock() >= (self.waitUntil or 0) then
		self.waitFor = nil
		self:refreshThumb()
	end
end

return PlayerCard