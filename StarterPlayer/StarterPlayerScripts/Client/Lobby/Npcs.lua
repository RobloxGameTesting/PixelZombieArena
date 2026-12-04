local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local CampEvent = require(ReplicatedStorage.Shared.Defs.CampEvent)
local Merchant = require(ReplicatedStorage.Shared.Defs.Merchant)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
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

local color2 = Color3.fromRGB(60, 56, 70)

local v = {
	{ name = "camp_MerchantRug", dx = 0, dy = 5, ground = true },
	{ name = "camp_MerchantLantern", dx = -82, dy = 24, shadow = 8 },
	{ name = "camp_MerchantChest", dx = -58, dy = 34, shadow = 12 },
	{ name = "camp_MerchantBundle", dx = -38, dy = 50, shadow = 12 }
}

local color3 = Color3.fromRGB(18, 15, 28)

local v2 = {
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

function Npcs.new(lobbyView, actions)
	local object = setmetatable({}, Npcs)
	object.lobbyView = lobbyView
	object.actions = actions
	object.views = {}
	object.active = nil
	object.fallback = nil
	local layers = lobbyView.view.layers
	object.Character = CharacterArt.class()

	local v3 = CampEvent.state(workspace:GetServerTimeNow()) == "live"
	local v4 = select(2, CampEvent.state(workspace:GetServerTimeNow()))

	for k, npc in Plaza.npcs do
		if not (not npc.event or v3 and v4 and v4.id == npc.event) then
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
		local v5 = {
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
			local v6

			if CharacterArt.pixel() then
				v6 = character.sprites
			end

			v5.pet = new(players, v6)
			v5.pet:setPet(npc.pet.id)
			v5.petX = npc.x + npc.pet.dx
			v5.petY = npc.y + npc.pet.dy
			v5.pet:setDepth(math.floor(v5.petY / 4) + 1000)
			v5.petHopAt = v5.breath % 6
		end

		prompt.Activated:Connect(function()
			object:interact(v5)
		end)
		table.insert(object.views, v5)
	end

	for _, interactable in Plaza.interactables do
		if
			interactable.livePrompt and v3
			or not (not interactable.event or v3 and v4 and v4.id == interactable.event)
		then
			continue
		end

		local prompt, promptScale = createPrompt(layers.Text, interactable.prompt)

		prompt.Position = UDim2.fromScale(interactable.promptX or interactable.x, interactable.promptY)
		local v5 = { npc = interactable, object = true, prompt = prompt, promptScale = promptScale }
		prompt.Activated:Connect(function()
			object:interact(v5)
		end)
		table.insert(object.views, v5)
	end

	if Plaza.merchant then
		object:createMerchant(layers)
	end

	table.insert(lobbyView.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.E then
			object:press()
		end
	end))

	local disconnect = InputMode.onPress(function(p, flag: boolean, flag2: boolean)
		if flag and not flag2 and p == InputMode.PAD.talk and not Gamepad.isFocused() then
			object:press(true)
		end
	end)
	table.insert(lobbyView.connections, { Disconnect = disconnect })

	if Kit.isTouch() then
		object:createTalkButton(lobbyView.hud.root)
		lobbyView.hud:placeActionButton(object.talk.button)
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

		local size, v3 = PixelUi.size("ui_stick_base")
		PixelUi.image("ui_stick_base", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size * 6, v3 * 6),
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
		Kit.setIcon(talk.icon, p.npc.icon or v2[p.npc.opens] or "shop")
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
	local v3

	if flag == true and actions.readyPlay ~= nil then
		v3 = actions.readyPlay()
	else
		v3 = false
	end

	if not v3 then
		if self.active then
			self:interact(self.active)
			return
		end

		if self.fallback then
			self.fallback.run()
			return
		end

		if flag == true and actions.play ~= nil then
			v3 = not actions.isBusy() and actions.play()
		else
			v3 = false
		end
	end

	if v3 then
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
					local v3 = nameLabel.AbsoluteSize.X / nameLabel.Size.X.Offset

					if v3 > 0 then
						nameDot2.Position = UDim2.new(0.5, (nameLabel.TextBounds.X / 2 + 4) / v3, 0.5, 0)
					end
				end

				place() -- inferred equivalent call
				nameLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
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

function Npcs:createMerchant(p)
	local merchant = Plaza.merchant
	local npc = Merchant.npc
	local npc2 = {
		id = "Merchant",
		name = npc.name,
		x = merchant.x,
		y = merchant.y,
		facing = merchant.facing,
		range = merchant.range,
		prompt = npc.prompt,
		opens = "Merchant",
		icon = Kit.hasIcon("merchant") and "merchant" or "shop",
		greeting = npc.greetings[1]
	}

	local nameLabel = Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(npc2.x, npc2.y + -66),
		Size = UDim2.fromOffset(160, 18),
		BackgroundTransparency = 1,
		FontFace = font.heavy,
		Text = npc2.name,
		TextSize = 14,
		TextColor3 = color.buy,
		TextStrokeTransparency = 0.4,
		ZIndex = 1000000,
		Visible = false,
		Parent = p.Text
	})

	local prompt, promptScale = createPrompt(p.Text, npc2.prompt)
	prompt.Position = UDim2.fromScale(npc2.x, npc2.y + -66)
	local bubble, bubbleText = createBubble(p.Text)
	bubble.Position = UDim2.fromScale(npc2.x, npc2.y + -66 - 30)
	local merchantView = {
		npc = npc2,
		nameLabel = nameLabel,
		prompt = prompt,
		promptScale = promptScale,
		bubble = bubble,
		bubbleText = bubbleText,
		bubbleTimer = 0,
		near = false,
		breath = 3.3,
		merchant = true,
		away = true,
		greetIndex = 0
	}

	prompt.Activated:Connect(function()
		self:interact(merchantView)
	end)
	table.insert(self.views, merchantView)
	self.merchantView = merchantView
	self.merchantLayer = p.Players
end

function Npcs:merchantPoof(p: number, p2: number, p3)
	local lobbyView = self.lobbyView

	if not (lobbyView.pixelFx and lobbyView.pixelFx:play("fx_decoy_poof", p, p2 + 14)) and lobbyView.effects then
		lobbyView.effects:puff(p, p2 + 14 - 30, 64, color2, 0.6)
	end

	if p3 and math.abs(p3.x - p) + math.abs(p3.y - p2) < 700 then
		Sounds.play(Sounds.has("NinjaPoof") and "NinjaPoof" or "Substitution")
	end
end

function Npcs:buildMerchantStall(p)
	self:clearMerchantStall()
	local plaza = self.lobbyView.plaza
	local pixel = plaza and plaza.pixel

	if not pixel then
		return
	end

	local layers = self.lobbyView.view.layers
	local npc = p.npc
	local unit = pixel.unit
	local merchantStall = { guis = {}, animated = {}, camp = pixel }

	for _, v3 in v do
		local sprite = pixel:get(v3.name)
		local v4 = if v3.ground then layers.Marks else layers.Players

		if not (sprite and v4) then
			continue
		end

		local v5 = npc.x + v3.dx
		local v6 = npc.y + v3.dy
		local v7 = v3.ground and 2 or math.floor(v6 / 4) + 1000
		local place = pixel:place(v4, v3.name, v5, v6, v7)
		table.insert(merchantStall.guis, place.label.Parent)

		if #sprite.frames >= 2 then
			table.insert(merchantStall.animated, { slot = place, sprite = sprite })
		end

		if not (v3.shadow and layers.Marks) then
			continue
		end

		local merchantStallShadow = PixelUi.ellipse(layers.Marks, v3.shadow, 3, color3, color3, unit, 1, 0.6, 0.6)

		merchantStallShadow.Name = "MerchantStallShadow"
		merchantStallShadow.Position = UDim2.fromScale(pixel:gridX(v5) - v3.shadow / 2 * unit, pixel:gridY(v6) - unit)
		table.insert(merchantStall.guis, merchantStallShadow)
	end

	if #merchantStall.guis > 0 then
		self.merchantStall = merchantStall
	end
end

function Npcs:clearMerchantStall()
	local merchantStall = self.merchantStall

	if not merchantStall then
		return
	end

	self.merchantStall = nil

	for _, v3 in merchantStall.guis do
		v3:Destroy()
	end
end

function Npcs:animateMerchantStall(p: number)
	local merchantStall = self.merchantStall

	if not merchantStall then
		return
	end

	for _, v3 in merchantStall.animated do
		local v4 = math.floor(p * Sprites.fps(v3.sprite, nil, 2)) + 1
		merchantStall.camp.sprites:apply(v3.slot, v3.sprite, v4, false, 1, 0, 0)
	end
end

function Npcs:updateMerchant(p: number, p2)
	local merchantView = self.merchantView

	if not merchantView or p < (self.merchantCheckAt or -1e999) then
		return
	end

	self.merchantCheckAt = p + 0.5
	local v3 = Players.LocalPlayer:GetAttribute("MerchantDev") ~= nil
	local serverTimeNow = workspace:GetServerTimeNow()
	local _, v4, v5 = Merchant.visit(serverTimeNow, v3)
	local v6 = v4 and (Merchant.on() or v3)
	local npc = merchantView.npc

	if v6 and merchantView.away then
		local clone = table.clone(Merchant.npc.look)
		local hat

		if Sprites.shared():get(`char_hat_{Merchant.npcHat}`) then
			hat = Merchant.npcHat
		else
			hat = Merchant.npcHatFallback
		end

		clone.hat = hat
		local character = self.Character.new(self.merchantLayer, clone, 76)
		character:setFacing(npc.facing)
		character:setPosition(UDim2.fromScale(npc.x, npc.y + 14))
		character:setDepth(math.floor(npc.y / 4) + 1000)
		merchantView.character = character
		merchantView.away = false
		merchantView.near = false
		merchantView.saidBye = false
		merchantView.poseAt = nil
		merchantView.nameLabel.Visible = true
		self:buildMerchantStall(merchantView)

		if self.merchantStarted then
			self:merchantPoof(npc.x, npc.y, p2)
		end
	elseif not (v6 or merchantView.away) then
		self:merchantPoof(npc.x, npc.y, p2)
		self:clearMerchantStall()
		merchantView.character:destroy()
		merchantView.character = nil
		merchantView.away = true
		merchantView.nameLabel.Visible = false
		merchantView.bubble.Visible = false
		merchantView.bubbleTimer = 0
	end

	self.merchantStarted = true

	if v6 and not merchantView.away and merchantView.near and not merchantView.saidBye and v5 - serverTimeNow <= 4 then
		merchantView.saidBye = true
		self:say(merchantView, Merchant.npc.leaving)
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
	self:updateMerchant(poseAt, p2)
	self:animateMerchantStall(poseAt)
	local v3 = 1e999
	local active = nil

	for _, view in self.views do
		if view.away then
			continue
		end

		local npc = view.npc
		local v4 = p2.x - npc.x
		local v5 = p2.y - npc.y
		local v6 = math.sqrt(v4 * v4 + v5 * v5)

		if v6 < (npc.range or 100) and v6 < v3 then
			active = view
			v3 = v6
		end

		if view.object then
			continue
		end

		local near = v6 < 170

		if near and not view.near then
			local v7 = npc.greeting

			if view.merchant then
				local greetings = Merchant.npc.greetings
				view.greetIndex += 1
				v7 = greetings[(view.greetIndex - 1) % #greetings + 1]
			end

			if npc.id == "Gunsmith" and Players.LocalPlayer:GetAttribute("RescueGreet") then
				Players.LocalPlayer:SetAttribute("RescueGreet", nil)
				v7 = "Told you we'd make it! Grab some new guns from me."
			end

			self:say(view, v7)
		end

		view.near = near
		local character = view.character
		local v7

		if near and math.abs(v4) > 8 then
			v7 = v4 > 0 and 1 or -1
		else
			v7 = npc.facing
		end

		character:setFacing(v7)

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
				self.active.nameLabel.Visible = not self.active.away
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