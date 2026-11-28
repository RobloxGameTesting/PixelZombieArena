local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Create = require(script.Parent.Parent.UI.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local PetFollow = require(script.Parent.Parent.PetFollow)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font

local v = {
	Armory = "pistol",
	UpgradeShop = "upgrade",
	ClassShop = "crown",
	Wardrobe = "wardrobe",
	Leaderboard = "trophy"
}

local Npcs = {}
Npcs.__index = Npcs

local function createBubble(text)
	local parent

	if PixelUi.on() then
		parent = PixelUi.image("ui_bubble", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(0, 28),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 1000002,
			Visible = false,
			Parent = text
		})

		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			Parent = parent
		})

		PixelUi.image("ui_bubble_tail", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, -PixelUi.ART_SCALE),
			ZIndex = 1000001,
			Parent = parent
		})

		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, -2 * PixelUi.ART_SCALE),
			Size = UDim2.fromOffset(5 * PixelUi.ART_SCALE, 2 * PixelUi.ART_SCALE),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 1000003,
			Parent = parent
		})
	else
		parent = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(250, 248, 240),
			BorderSizePixel = 0,
			ZIndex = 1000002,
			Visible = false,
			Parent = text
		}, {
			Create("UICorner", { CornerRadius = Style.radius.small }),
			Create("UIStroke", { Color = color.panelEdge, Thickness = 1.5, Transparency = 0.2 }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
		})

		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(9, 9),
			Rotation = 45,
			BackgroundColor3 = Color3.fromRGB(250, 248, 240),
			BorderSizePixel = 0,
			ZIndex = 1000001,
			Parent = parent
		})
	end

	return parent, (Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.bold,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(40, 36, 30),
		ZIndex = 1000003,
		Parent = parent
	}))
end

local function createPrompt(text, prompt: string)
	local parent, parent2

	if PixelUi.on() then
		parent = Create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(0, 30),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Selectable = false,
			ZIndex = 1000002,
			Visible = false,
			Parent = text
		})

		PixelUi.image("ui_tooltip", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1000002,
			Parent = parent
		})
		parent2 = Create("Frame", {
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 1000003,
			Parent = parent
		}, {
			Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 12) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})
	else
		parent2 = Create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = color.panel,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			Selectable = false,
			ZIndex = 1000002,
			Visible = false,
			Parent = text
		}, {
			Create("UICorner", { CornerRadius = Style.radius.small }),
			Create("UIStroke", { Color = color.selected, Thickness = 1.5 }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 10) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})
		parent = parent2
	end

	if not Kit.isTouch() then
		Kit.keyBadge("E", {
			Size = UDim2.fromOffset(18, 18),
			TextSize = 12,
			ZIndex = 1000003,
			LayoutOrder = 1,
			Parent = parent2
		}, InputMode.PAD.talk)
	end

	local label = Kit.label({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.heavy,
		TextSize = 12,
		Text = prompt,
		ZIndex = 1000003,
		LayoutOrder = 2,
		Parent = parent2
	})

	return parent, Create("UIScale", { Parent = parent }), label
end

Npcs.createPrompt = createPrompt

function Npcs.new(data, actions)
	local object = setmetatable({}, Npcs)
	object.actions = actions
	object.views = {}
	object.active = nil
	object.fallback = nil
	local layers = data.view.layers
	object.Character = CharacterArt.class()

	local v2 = CampEvent.state(workspace:GetServerTimeNow()) == "live"
	local v3 = select(2, CampEvent.state(workspace:GetServerTimeNow()))

	for k, npc in Plaza.npcs do
		if not (not npc.event or v2 and v3 and v3.id == npc.event) then
			continue
		end

		local character = object.Character.new(layers.Players, npc.look, 76)
		character:setFacing(npc.facing)
		character:setPosition(UDim2.fromScale(npc.x, npc.y + 14))
		character:setDepth(math.floor(npc.y / 4) + 1000)
		local nameLabel = Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(npc.x, npc.y + -66),
			Size = UDim2.fromOffset(160, 18),
			BackgroundTransparency = 1,
			FontFace = font.heavy,
			Text = npc.name,
			TextSize = 14,
			TextColor3 = color.buy,
			TextStrokeTransparency = 0.4,
			ZIndex = 1000000,
			Parent = layers.Text
		})

		local prompt, promptScale = createPrompt(layers.Text, npc.prompt)
		prompt.Position = UDim2.fromScale(npc.x, npc.y + -66)
		local bubble, bubbleText = createBubble(layers.Text)
		bubble.Position = UDim2.fromScale(npc.x, npc.y + -66 - 30)
		local v4 = {
			npc = npc,
			character = character,
			nameLabel = nameLabel,
			prompt = prompt,
			promptScale = promptScale,
			bubble = bubble,
			bubbleText = bubbleText,
			bubbleTimer = 0,
			near = false,
			breath = k * 1.7
		}

		if npc.pet then
			local new = PetFollow.new
			local players = layers.Players
			local v5

			if CharacterArt.pixel() then
				v5 = character.sprites
			end

			v4.pet = new(players, v5)
			v4.pet:setPet(npc.pet.id)
			v4.petX = npc.x + npc.pet.dx
			v4.petY = npc.y + npc.pet.dy
			v4.pet:setDepth(math.floor(v4.petY / 4) + 1000)
			v4.petHopAt = v4.breath % 6
		end

		prompt.Activated:Connect(function()
			object:interact(v4)
		end)
		table.insert(object.views, v4)
	end

	for _, interactable in Plaza.interactables do
		if
			interactable.livePrompt and v2
			or not (not interactable.event or v2 and v3 and v3.id == interactable.event)
		then
			continue
		end

		local prompt, promptScale = createPrompt(layers.Text, interactable.prompt)

		prompt.Position = UDim2.fromScale(interactable.promptX or interactable.x, interactable.promptY)
		local v4 = { npc = interactable, object = true, prompt = prompt, promptScale = promptScale }
		prompt.Activated:Connect(function()
			object:interact(v4)
		end)
		table.insert(object.views, v4)
	end

	table.insert(data.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.E then
			object:press()
		end
	end))

	local disconnect = InputMode.onPress(function(p, flag: boolean, flag2: boolean)
		if flag and not flag2 and p == InputMode.PAD.talk and not Gamepad.isFocused() then
			object:press(true)
		end
	end)
	table.insert(data.connections, { Disconnect = disconnect })

	if Kit.isTouch() then
		object:createTalkButton(data.hud.root)
		data.hud:placeActionButton(object.talk.button)
	end

	return object
end

function Npcs:createTalkButton(parent)
	local actionCircle = Kit.actionCircle("TextButton", {
		Name = "TalkButton",
		Visible = false,
		Parent = parent
	})

	if PixelUi.on() and actionCircle:FindFirstChildOfClass("UIStroke") then
		actionCircle.BackgroundTransparency = 1

		for _, child in actionCircle:GetChildren() do
			if child:IsA("UICorner") or child:IsA("UIStroke") then
				child:Destroy()
			end
		end

		local size, v2 = PixelUi.size("ui_stick_base")
		PixelUi.image("ui_stick_base", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size * 6, v2 * 6),
			ZIndex = 0,
			Parent = actionCircle
		})
	end

	local icon = Kit.icon("pistol", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.46, 0.46),
		Parent = actionCircle
	})

	local label = Kit.label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.75),
		Size = UDim2.new(0.9, 0, 0, 30),
		FontFace = font.heavy,
		TextSize = 22,
		Fit = 14,
		Text = "",
		Outline = 2,
		Parent = actionCircle
	})

	local scale = Create("UIScale", { Parent = actionCircle })
	actionCircle.Activated:Connect(function()
		self:press()
	end)
	self.talk = { button = actionCircle, icon = icon, label = label, scale = scale }
end

function Npcs:showTalkButton(p)
	local talk = self.talk

	if not talk then
		return
	end

	local fallback

	if not p then
		fallback = self.fallback
	end

	talk.button.Visible = p ~= nil or fallback ~= nil

	if p then
		Kit.setIcon(talk.icon, p.npc.icon or v[p.npc.opens] or "shop")
		talk.label.Text = p.npc.prompt
	else
		if not fallback then
			return
		end

		Kit.setIcon(talk.icon, fallback.icon)
		talk.label.Text = fallback.label
	end

	talk.scale.Scale = 0.6
	Kit.tween(talk.scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
end

function Npcs:setFallback(fallback)
	self.fallback = fallback

	if not self.active then
		self:showTalkButton(nil)
	end
end

function Npcs:press(flag: boolean?)
	local actions = self.actions
	local v2

	if flag == true and actions.readyPlay ~= nil then
		v2 = actions.readyPlay()
	else
		v2 = false
	end

	if not v2 then
		if self.active then
			self:interact(self.active)
			return
		end

		if self.fallback then
			self.fallback.run()
			return
		end

		if flag == true and actions.play ~= nil then
			v2 = not actions.isBusy() and actions.play()
		else
			v2 = false
		end
	end

	if v2 then
		Sounds.play("UIClick")
	end
end

function Npcs:say(state, text: string)
	state.bubbleText.Text = text
	state.bubble.Visible = true
	state.bubbleTimer = 2.8
end

function Npcs.setDot(p, p2: string, visible: boolean)
	for _, view in p.views do
		if view.object and view.npc.opens == p2 and view.prompt then
			Kit.redDot(view.prompt, visible, 14)

			local redDot = view.prompt:FindFirstChild("RedDot")

			if redDot and redDot:IsA("GuiObject") then
				local zIndex = view.prompt.ZIndex

				for _, guiObject in view.prompt:GetDescendants() do
					if not guiObject:IsA("GuiObject") or guiObject == redDot or guiObject:IsDescendantOf(redDot) then
						continue
					end

					zIndex = math.max(zIndex, guiObject.ZIndex)
				end

				redDot.ZIndex = zIndex + 1

				for _, guiObject in redDot:GetDescendants() do
					if guiObject:IsA("GuiObject") then
						guiObject.ZIndex = zIndex + 2
					end
				end
			end
		elseif view.npc.opens == p2 and view.nameLabel then
			local nameDot = view.nameDot

			if visible and not nameDot then
				local nameLabel = view.nameLabel
				local nameDot2 = Create("Frame", {
					Name = "NameDot",
					AnchorPoint = Vector2.new(0, 0.5),
					Size = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					Parent = nameLabel
				})

				local function place() -- 1 equivalent call inferred from this helper
					nameDot2.Position = UDim2.new(0.5, nameLabel.TextBounds.X / 2 + 3, 0.5, 0)
				end

				place() -- inferred equivalent call
				nameLabel:GetPropertyChangedSignal("TextBounds"):Connect(place)
				Kit.redDot(nameDot2, true, 12)

				local redDot = nameDot2:FindFirstChild("RedDot")

				if redDot then
					redDot.Position = UDim2.fromScale(0.5, 0.5)
				end

				view.nameDot = nameDot2
			elseif nameDot then
				nameDot.Visible = visible
			end
		end
	end
end

function Npcs:call(p: string, p2: string)
	for _, view in self.views do
		if not view.object and view.npc.id == p then
			self:say(view, p2)
			view.bubbleTimer = 5
			break
		end
	end
end

function Npcs:interact(p)
	if self.actions.isBusy() then
		return
	end

	Sounds.play("UIClick")

	if p.bubble then
		p.bubble.Visible = false
	end

	self.actions.open(p.npc.opens, p.npc.tab)
end

function Npcs:update(p: number, poseAt: number, p2)
	local v2 = 1e999
	local active = nil

	for _, view in self.views do
		local npc = view.npc
		local v3 = p2.x - npc.x
		local v4 = p2.y - npc.y
		local v5 = math.sqrt(v3 * v3 + v4 * v4)

		if v5 < (npc.range or 100) and v5 < v2 then
			active = view
			v2 = v5
		end

		if view.object then
			continue
		end

		local near = v5 < 170

		if near and not view.near then
			local v6 = npc.greeting

			if npc.id == "Gunsmith" and Players.LocalPlayer:GetAttribute("RescueGreet") then
				Players.LocalPlayer:SetAttribute("RescueGreet", nil)
				v6 = "Told you we'd make it! Grab some new guns from me."
			end

			self:say(view, v6)
		end

		view.near = near
		local character = view.character
		local v6

		if near and math.abs(v3) > 8 then
			v6 = v3 > 0 and 1 or -1
		else
			v6 = npc.facing
		end

		character:setFacing(v6)

		if poseAt - (view.poseAt or -1e999) >= 1 / 15 then
			view.poseAt = poseAt
			view.character:setPose(self.Character.idlePose(poseAt + view.breath))
		end

		if view.pet then
			if view.petHopAt <= poseAt then
				view.petHopAt = poseAt + 6 + math.random() * 3
				view.pet:hop()
			end

			view.pet:preview(p, poseAt, view.petX, view.petY + 14, "sit", npc.pet.facing, true)
		end

		if not (view.bubbleTimer > 0) then
			continue
		end

		view.bubbleTimer -= p

		if view.bubbleTimer <= 0 then
			view.bubble.Visible = false
		end
	end

	if self.actions.isBusy() then
		active = nil
	end

	if active ~= self.active then
		if self.active then
			self.active.prompt.Visible = false

			if self.active.nameLabel then
				self.active.nameLabel.Visible = true
			end
		end

		if active then
			active.prompt.Visible = not active.npc.promptOnBoard and active.npc.id ~= "RaidRanks"

			if active.nameLabel then
				active.nameLabel.Visible = false
			end

			active.promptScale.Scale = 0.6
			Kit.tween(active.promptScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
		end

		self.active = active
		self:showTalkButton(active)

		if self.onActiveChanged then
			self.onActiveChanged(active and active.npc.id or nil)
		end
	end
end

return Npcs