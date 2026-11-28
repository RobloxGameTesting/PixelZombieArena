local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Rescue = require(ReplicatedStorage.Shared.Defs.Rescue)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local ClassTrial = require(ReplicatedStorage.Shared.Defs.ClassTrial)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local Create = require(script.Parent.Parent.UI.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local GuideCard = require(script.Parent.Parent.UI.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Parent.UI.Kit)
local Music = require(script.Parent.Parent.Music)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)
local UltButton = require(script.Parent.Parent.UI.UltButton)
local Tutorial = require(script.Parent.Tutorial)

local color = Style.color
local font = Style.font

local clone = table.clone(Guns.byId.Pistol)
clone.range = Rescue.npc.range + 60
local v = -Rescue.npc.muzzleHeight

local vector2 = Vector2.new(580, 520)

local v2 = { "Q", "E", "R" }

local vector2_2 = Vector2.new(190, 96)

local Rescue2 = {}
Rescue2.__index = Rescue2

Rescue2.characterClass = Tutorial.characterClass
Rescue2.createMarker = Tutorial.createMarker
Rescue2.updateMarker = Tutorial.updateMarker
Rescue2.clearMarker = Tutorial.clearMarker
Rescue2.ensureNpc = Tutorial.ensureNpc

function Rescue2.new(matchView, trial: string?)
	local object = setmetatable({}, Rescue2)
	object.matchView = matchView
	object.time = 0
	object.touch = Kit.isTouch()

	if trial and Classes[trial] then
		object.trial = trial
		object.npcId = ClassTrial.npc
		local hud = matchView.hud
		local phone = hud.phone == true
		local new = GuideCard.new
		local root = hud.root
		local anchorPoint

		if phone then
			anchorPoint = Vector2.new(0.5, 0)
		else
			anchorPoint = Vector2.new(0.5, 1)
		end

		local position

		if phone then
			position = UDim2.new(0.5, 0, 0, 144)
		else
			position = UDim2.new(0.5, 0, 1, -170 - (hud.ultLift or 0))
		end

		object.trialCard = new(root, {
			AnchorPoint = anchorPoint,
			Position = position,
			Width = phone and 760 or 560,
			ZIndex = 18,
			Phone = phone
		})

		object:createTrialLeave()

		if object.touch and not phone then
			object:placeTrialCard()
			table.insert(matchView.connections, hud.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				object:placeTrialCard()
			end))
		end
	end

	matchView.hud:setRescue(true, object.trial ~= nil)

	if object.trial then
		matchView.hud:setLocks({ Health = true, Gun = true })
	end

	return object
end

function Rescue2:createTrialLeave()
	local matchView = self.matchView
	local hud = matchView.hud
	local root = hud.skipButton.root
	local touch = self.touch
	local button = Kit.button
	local trialLeave = {
		Name = "TrialLeave",
		AnchorPoint = Vector2.new(0, 0),
		Position = root.Position - UDim2.fromOffset(0, root.Size.Y.Offset * root.AnchorPoint.Y),
		Size = 0,
		Kind = "secondary",
		Icon = "tent",
		IconSize = 0,
		Text = "Leave",
		TextSize = 0,
		OnClick = 0,
		Parent = 0
	}
	local size

	if touch then
		size = UDim2.fromOffset(vector2_2.X, vector2_2.Y)
	else
		size = root.Size
	end

	trialLeave.Size = size

	trialLeave.IconSize = touch and 40 or 26

	trialLeave.TextSize = touch and 30 or 20
	function trialLeave.OnClick()
		if not self.closed then
			self.closed = true
			Sounds.play("UIClick")
			matchView.handlers.onLobby()
		end
	end
	trialLeave.Parent = hud.root
	self.trialLeave = button(trialLeave)
end

function Rescue2:placeTrialCard()
	local root = self.matchView.hud.root
	local uiScale = root:FindFirstChildOfClass("UIScale")
	local v3 = root.AbsoluteSize.X / (not (uiScale and uiScale.Scale > 0) and 1 or uiScale.Scale)

	if v3 <= 0 then
		return
	end

	local root2 = self.trialCard.root
	local y = root2.Position.Y
	local position

	if v3 / 2 <= v3 - 850 then
		position = UDim2.new(UDim.new(0.5, 0), y)
	else
		position = UDim2.new(UDim.new(1, -850), y)
	end

	root2.Position = position
end

function Rescue2:showTrialBeat(data)
	local trialCard = self.trialCard

	if trialCard and (data.slot == 4 or data.gear == "ult" or data.beat == "U") then
		self:showTrialUlt(data)
		return
	end

	local v3 = Gear[data.gear]

	if not (trialCard and v3) then
		return
	end

	local slot = tonumber(data.slot) or 1
	local v4 = nil
	local keys

	if InputMode.isGamepad() then
		keys = { InputMode.PAD.gear[slot] }
	else
		keys = not self.touch and { v2[slot] } or v4
	end

	local v5 = { title = string.upper(v3.name), keys = keys, icon = 0, text = 0 }
	local icon

	if not keys then
		icon = v3.icon
	end

	v5.icon = icon
	v5.text = data.card or ""
	trialCard:show(v5)

	self:clearTrialHighlight()
	local hud = self.matchView.hud
	local v6 = hud.gearTiles and hud.gearTiles[slot]

	if v6 then
		self.trialHighlight = GuideCard.highlight(v6.root, nil, "left", nil, nil, hud.phone == true, v6.round)
		self.trialHighlightOff = self.time + 3.8
	end

	Sounds.play("ComboTier", 0.5, 1.2)
end

function Rescue2:showTrialUlt(p)
	local trialCard = self.trialCard
	local class = self.matchView.class
	local def = UltButton.def(class)
	local v3 = nil
	local keys

	if InputMode.isGamepad() then
		keys = { InputMode.PAD.ult }
	else
		keys = not self.touch and { "T" } or v3
	end

	local v4 = {
		title = string.upper(def and def.name or "Ultimate"),
		keys = keys,
		icon = 0,
		text = 0
	}
	local icon

	if not keys then
		icon = UltButton.iconOf(class)
	end

	v4.icon = icon
	v4.text = p.card or def and def.short or ""
	trialCard:show(v4)

	self:clearTrialHighlight()
	local hud = self.matchView.hud

	if hud.ult then
		self.trialHighlight = GuideCard.highlight(hud.ult.root, nil, "left", nil, 16, hud.phone == true, true)
		self.trialHighlightOff = self.time + 3.8
	end

	Sounds.play("ComboTier", 0.5, 1.2)
end

function Rescue2:clearTrialHighlight()
	if self.trialHighlight then
		self.trialHighlight.destroy()
		self.trialHighlight = nil
	end
end

function Rescue2:say(p: string)
	local line = Rescue.lines[p]
	local npc = self.npc

	if not (line and npc) then
		return
	end

	local v3 = line.text

	if InputMode.isGamepad() and line.pad then
		v3 = line.pad
	elseif self.touch and not InputMode.isGamepad() and line.touch then
		v3 = line.touch
	end

	npc.bubbles:show("npc", v3)

	if p == "W1Clear" or p == "W2Clear" or p == "FinalDown" or p == "Win" then
		Sounds.play("ComboTier", 0.6, 1.4)
	end
end

function Rescue2:onEvent(data)
	local step = data.step

	if step == "Start" then
		self:ensureNpc(data.npcX, data.npcY)
		local npc = self.npc
		local npc2 = self.npc
		local npcX = data.npcX
		local npcY = data.npcY
		npc.targetX = npcX
		npc2.targetY = npcY
		self.npc.kick = 0

		if data.x and data.y then
			self:createMarker(data.x, data.y)
		end
	elseif step == "Door" then
		self:doorBurst(data)
	elseif step == "Collapse" then
		self:collapse(data)
	elseif step == "Win" then
		self.won = {
			gift = data.gift or 0,
			kills = data.kills or 0
		}
		Music.sting("VictorySting")
		task.delay(0.9, function()
			if not self.closed then
				self:showWin()
			end
		end)
	elseif step == "TrialIntro" then
		self:ensureNpc(data.npcX, data.npcY)
		local npc = self.npc
		local npc2 = self.npc
		local npcX = data.npcX
		local npcY = data.npcY
		npc.targetX = npcX
		npc2.targetY = npcY
		self.npc.kick = 0
		local class = Classes[data.class]
		local hud = self.matchView.hud

		local wave = color.wave
		local introTime = ClassTrial.introTime
		local v3

		if class then
			v3 = string.upper(class.name)
		end

		hud:bigBanner("CLASS TRIAL", wave, introTime, v3)

		Sounds.play("LevelUp", 0.7)
	elseif step == "TrialBeat" then
		self:showTrialBeat(data)
	elseif step == "TrialNpc" then
		if self.npc then
			self.npc.downed = data.down == true
		end
	elseif step == "TrialComplete" then
		if self.trialCard then
			self.trialCard:hide()
		end

		if self.trialLeave then
			self.trialLeave.root.Visible = false
		end

		self:clearTrialHighlight()
		self.matchView.hud:bigBanner("TRIAL COMPLETE!", color.clear, ClassTrial.completeTime + ClassTrial.campDelay)
		self.matchView:shake(5)
		Music.sting("VictorySting")
		Sounds.play("LevelUp")
		Sounds.play("ComboTier", 0.9, 1.3)
	end

	if data.say then
		if data.say == "FinalGift" then
			self.gifted = true
		end

		self:say(data.say)
	end

	if data.text and self.npc then
		self.npc.bubbles:show("npc", data.text)
	end
end

function Rescue2.onWave(object, _)
	object:clearMarker()
end

function Rescue2.onGunsmith(object, data)
	local npc = object.npc

	if not npc then
		object:ensureNpc(data.x, data.y)
		npc = object.npc
		npc.kick = 0
	end

	local x = data.x
	local y = data.y
	npc.targetX = x
	npc.targetY = y
	npc.targetAim = data.aim
	npc.moving = data.moving == true
end

function Rescue2:onShot(p: number, p2: number, p3: number)
	local matchView = self.matchView
	local npc = self.npc
	local v3, v4

	if npc then
		npc.aim = p3
		npc.targetAim = p3
		npc.kick = 8
		self:poseNpc(0)
		local character = npc.character

		if character.muzzleWorld then
			v3, v4 = character:muzzleWorld()

			if v3 then
				if not v4 then
					v4 = p2
					v3 = p
				end
			else
				v4 = p2
				v3 = p
			end
		else
			v4 = p2
			v3 = p
		end
	else
		v4 = p2
		v3 = p
	end

	if matchView:shotOnScreen(v3, v4, p3, clone.range) then
		matchView.bullets:spawn(v3, v4, p3, clone, nil, nil, nil, nil, v)
		matchView.effects:muzzleFlash(v3, v4, p3, clone.flash * 0.8, false, nil, clone)
	end

	Sounds.play(clone.sound, matchView:volumeAt(p, p2) * 0.4, 1.05)
end

function Rescue2:doorBurst(p)
	local matchView = self.matchView
	matchView:shake(9)
	matchView.effects:ring(p.x, p.y, 90, Color3.fromRGB(255, 120, 80))
	matchView.effects:burst(p.x, p.y, 60, Color3.fromRGB(150, 130, 110))
	Sounds.play("Explosion", 0.6, 0.7)
	Sounds.play("MechAlarm", 0.5, 0.8)
end

function Rescue2:collapse(p)
	local matchView = self.matchView
	matchView:shake(12)
	matchView.effects:ring(p.x, p.y, 240, Color3.new(1, 1, 1))
	matchView.effects:ring(p.x, p.y, 150, color.wave)
	Sounds.play("MultiKill", 1)
	Sounds.play("SmallExplosion", 0.8, 0.8)
end

function Rescue2:onGameOver(p)
	if not self.won then
		self.won = {
			gift = 0,
			kills = p and p.teamKills or 0
		}
		self:showWin()
	end
end

function Rescue2:showWin()
	if self.winPanel or self.closed then
		return
	end

	Players.LocalPlayer:SetAttribute("RescueGiftShown", true)
	Players.LocalPlayer:SetAttribute("RescueGreet", true)
	local matchView = self.matchView
	local won = self.won
	local hudGui = matchView.view.hudGui
	local localPlayer = matchView.localPlayer

	for i = 1, 6 do
		local v3 = i / 6 * 3.141592653589793 * 2
		matchView.effects:burst(
			localPlayer.x + math.cos(v3) * 70,
			localPlayer.y - 40 + math.sin(v3) * 34,
			44,
			color.wave
		)
	end

	matchView:shake(6)
	Sounds.play("LevelUp")
	Sounds.play("ComboTier", 0.9, 1.3)
	local overlay = Kit.overlay({ Name = "RescueWin", ZIndex = 55, Parent = hudGui })
	overlay.BackgroundTransparency = 0.45
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		BackgroundTransparency = 1,
		ZIndex = 56,
		Parent = overlay
	})

	local create = Create("UIScale", { Parent = parent })
	local absoluteSize = hudGui.AbsoluteSize
	create.Scale = math.clamp(math.min(absoluteSize.X / (vector2.X + 80), absoluteSize.Y / (vector2.Y + 60)), 0.55, 1.4)
	local panel = Kit.panel({ Size = UDim2.fromScale(1, 1), ZIndex = 56, Parent = parent })
	local create2 = Create("UIScale", { Scale = 0.6, Parent = panel })
	Kit.tween(create2, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	local create3 = Create("UIScale", {
		Scale = 1.6,
		Parent = Kit.label({
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 62),
			FontFace = font.display,
			TextSize = 54,
			TextColor3 = color.wave,
			Text = `WAVE {Rescue.finalWave} CLEAR!`,
			Outline = 3,
			ZIndex = 57,
			Parent = panel
		})
	})
	Kit.tween(create3, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	Kit.label({
		Position = UDim2.fromOffset(20, 92),
		Size = UDim2.new(1, -40, 0, 32),
		FontFace = font.heavy,
		TextSize = 26,
		Text = "You survived! Let's head to camp.",
		Fit = 18,
		ZIndex = 57,
		Parent = panel
	})

	Kit.label({
		Position = UDim2.fromOffset(20, 132),
		Size = UDim2.new(1, -40, 0, 26),
		FontFace = font.bold,
		TextSize = 21,
		TextColor3 = color.textDim,
		Text = `Zombies defeated: {withCommas(won.kills)}`,
		Fit = 16,
		ZIndex = 57,
		Parent = panel
	})

	local inset = Kit.inset({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 176),
		Size = UDim2.new(1, -56, 0, 130),
		ZIndex = 57,
		Parent = panel
	})

	Kit.label({
		Position = UDim2.fromOffset(0, 10),
		Size = UDim2.new(1, 0, 0, 28),
		FontFace = font.display,
		TextSize = 26,
		TextColor3 = color.wave,
		Text = "WELCOME GIFT",
		Outline = 2,
		ZIndex = 58,
		Parent = inset
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 44),
		Size = UDim2.fromOffset(0, 70),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 58,
		Parent = inset
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10)
		}) })

	Kit.icon("money", { Size = UDim2.fromOffset(64, 64), ZIndex = 59, Parent = parent2 })
	self.giftFill = {
		label = Kit.label({
			Size = UDim2.fromOffset(0, 70),
			AutomaticSize = Enum.AutomaticSize.X,
			FontFace = font.display,
			TextSize = 58,
			TextColor3 = color.money,
			Text = "+0",
			Outline = 3,
			ZIndex = 59,
			Parent = parent2
		}),
		amount = won.gift,
		start = self.time + 0.35
	}
	Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -74),
		Size = UDim2.fromOffset(320, 70),
		Kind = "primary",
		Icon = "tent",
		Text = "Go to Camp",
		TextSize = 30,
		ZIndex = 58,
		OnClick = function()
			self:goToCamp()
		end,
		Parent = panel
	})

	Kit.label({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.new(1, -32, 0, 34),
		FontFace = font.heavy,
		TextSize = self.touch and 28 or 22,
		RichText = true,
		Text = `<font color="#{color.wave:ToHex()}">Next:</font> buy the Dual Pistols, then Play!`,
		Fit = 16,
		Outline = 2,
		ZIndex = 57,
		Parent = panel
	})

	self.winPanel = overlay

	if matchView.lookAfter and not matchView.lookAfterShown then
		matchView.lookAfterAt = matchView.time + 3.5
	end

	self.unregisterPad = Gamepad.register(panel, { priority = 15 })
	table.insert(matchView.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if
			not gameProcessed
			and (input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter)
			and not matchView.lookWardrobeOpen
		then
			self:goToCamp()
		end
	end))
end

function Rescue2:goToCamp()
	if self.closed then
		return
	end

	local matchView = self.matchView

	if matchView.lookAfter and not matchView.lookAfterShown then
		matchView.lookAfterAt = nil
		matchView:openLookAfter()
	else
		self.closed = true
		Sounds.play("UIClick")
		self.matchView.handlers.onLobby()
	end
end

local function lerpAngle(aim: number, targetAim: number, p: number) -- 1 equivalent call inferred from this helper
	return aim + ((targetAim - aim + 3.141592653589793) % 6.283185307179586 - 3.141592653589793) * p
end

function Rescue2:poseNpc(p: number)
	local npc = self.npc
	local characterClass = self:characterClass()
	local moving = npc.moving == true
	npc.walkPhase = not moving and 0 or (npc.walkPhase + p * 12) % 6.283185307179586
	local v3

	if moving then
		v3 = characterClass.walkPose(npc.walkPhase)
	else
		v3 = characterClass.idlePose(self.time)
	end

	local character = npc.character

	if character.setLying then
		character:setLying(npc.downed == true)
	end

	character:setFacing(math.cos(npc.aim) >= 0 and 1 or -1)
	character:setPoseAim(v3, npc.aim, npc.kick or 0)
	character:setPosition(UDim2.fromScale(npc.x, npc.y + 14))
	character:setDepth(math.floor(npc.y / 4) + 1000)
end

function Rescue2:updateNpc(p: number)
	local npc = self.npc

	if not npc then
		return
	end

	local targetX = npc.targetX
	local targetY = npc.targetY

	if targetX and targetY then
		local v3 = targetX - npc.x
		local v4 = targetY - npc.y

		if v3 * v3 + v4 * v4 > 40000 then
			npc.x = targetX
			npc.y = targetY
		else
			local v5 = 1 - math.exp(p * -16)
			npc.x += v3 * v5
			npc.y += v4 * v5
		end
	end

	if npc.targetAim then
		npc.aim = lerpAngle(npc.aim, npc.targetAim, 1 - math.exp(p * -18)) -- inferred equivalent call
	end

	npc.kick = math.max(0, (npc.kick or 0) - p * 60)
	self:poseNpc(p)
	local v3 = npc.y + 14 - 76 - 4
	npc.nameLabel.Position = UDim2.fromScale(npc.x, v3)
	npc.bubbles:place("npc", npc.x, v3 - 20)
	npc.bubbles:update(p)
end

function Rescue2:update(p: number)
	self.time += p
	self:updateMarker()
	self:updateNpc(p)

	if self.trialCard then
		self.trialCard:update(p)
	end

	if self.trialHighlight then
		if self.time >= self.trialHighlightOff then
			self:clearTrialHighlight()
		else
			self.trialHighlight.update(self.time)
		end
	end

	local giftFill = self.giftFill

	if giftFill and self.time >= giftFill.start then
		local v3 = math.clamp((self.time - giftFill.start) / 0.9, 0, 1)
		local v4 = 1 - (1 - v3) ^ 3
		giftFill.label.Text = `+{withCommas((math.round(giftFill.amount * v4)))}`

		if v3 >= 1 then
			self.giftFill = nil
			Sounds.play("Buy", 0.7, 1.1)
		end
	end
end

function Rescue2:destroy()
	self.closed = true
	self:clearTrialHighlight()

	if self.unregisterPad then
		self.unregisterPad()
		self.unregisterPad = nil
	end
end

return Rescue2