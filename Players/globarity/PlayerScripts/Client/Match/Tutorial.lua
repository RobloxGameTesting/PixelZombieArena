local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local Onboarding = require(ReplicatedStorage.Shared.Defs.Onboarding)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local ChatBubbles = require(script.Parent.Parent.ChatBubbles)
local Create = require(script.Parent.Parent.UI.Create)
local Gamepad = require(script.Parent.Parent.Gamepad)
local GuideCard = require(script.Parent.Parent.UI.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Kit = require(script.Parent.Parent.UI.Kit)
local PartsCharacter = require(script.Parent.Parent.PartsCharacter)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Shapes = require(script.Parent.Parent.Shapes)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)

local color = Style.color
local font = Style.font

local vector2 = Vector2.new(120, 72)
local vector2_2 = Vector2.new(36, 30)

local v = { "Health", "Gun", 1, 2, 3 }

local v2 = {
	Move = "Help! Over here! I'm trapped!",
	Shoot = "They've got me cornered! Shoot them!",
	Upgrade = "Phew, thanks! I'm out of ammo... Grab a Shotgun with those diamonds!",
	Shotgun = "Blast them before they swarm us!",
	Gear = "Take my turret! Drop it right here!",
	Defend = "Ha! Look at it go!",
	Horde = "This is the big one! Hold the line!",
	Victory = "We made it! Come with me, our Survivor Camp is close!",
	Onward = "More are coming! I'll get the truck ready. Hold the roof!"
}

local v3 = {
	Move = {
		title = "MOVE",
		keys = { "W", "A", "S", "D" },
		text = "Someone is calling for help! Walk to the glowing marker",
		touchText = "Someone is calling for help! Drag on the left side of the screen to walk",
		touchIcon = "tap",
		padKeys = { Enum.KeyCode.Thumbstick1 },
		padText = "Someone is calling for help! Push the left stick to walk to the glowing marker"
	},
	Shoot = {
		title = "SAVE THE GUNSMITH",
		icon = "uiFire",
		text = "Zombies have the Gunsmith cornered! Aim with the mouse and hold the left button to fire",
		touchText = "Zombies have the Gunsmith cornered! Hold the fire button. It aims for you",
		padKeys = { InputMode.PAD.fire },
		padText = "Zombies have the Gunsmith cornered! Hold the right trigger to fire. It aims for you"
	},
	Upgrade = {
		title = "UPGRADE YOUR GUN",
		keys = { "V" },
		text = "Kills drop diamonds. Press V to buy the Shotgun",
		touchText = "Kills drop diamonds! Spend them on a Shotgun",
		padKeys = { InputMode.PAD.nextGun },
		padText = "Kills drop diamonds. Press this button to buy the Shotgun"
	},
	Shotgun = {
		title = "BLAST THEM",
		icon = "shotgun",
		text = "The Shotgun hits everything in front of you. Clear the roof!"
	},
	Gear = {
		title = "CLASS SKILLS",
		keys = { "R" },
		text = "Press R to drop %s at your feet",
		touchText = "Drop %s at your feet. It shoots for you!",
		padKeys = { InputMode.PAD.gear[3] },
		padText = "Press the left trigger to drop %s at your feet"
	},
	Defend = {
		title = "HOLD THE ROOF",
		icon = "turret",
		text = "Your turret shoots on its own. Fight right next to it!"
	},
	Horde = {
		title = "LAST PUSH!",
		icon = "warning",
		color = color.deny,
		text = "A big wave and a BRUTE! Use everything you've learned"
	},
	Onward = {
		title = "SURVIVE!",
		keys = { "C" },
		text = "Zombies can hurt you now! Press C to heal. How many waves can you last?",
		touchText = "Zombies can hurt you now! Tap the heart tile to heal. How many waves can you last?",
		touchIcon = "health",
		padKeys = { InputMode.PAD.health },
		padText = "Zombies can hurt you now! Press this button to heal. How many waves can you last?"
	}
}

local Tutorial = {}
Tutorial.__index = Tutorial

function Tutorial:characterClass()
	local pixel = self.matchView.pixel
	return if pixel then pixel.Character else PartsCharacter
end

function Tutorial.new(matchView)
	local object = setmetatable({}, Tutorial)
	object.matchView = matchView
	object.time = 0
	object.step = nil
	object.touch = Kit.isTouch()
	object.targetMarks = {}
	local hud = matchView.hud
	hud:setTutorial(true)
	local root = hud.root
	local phone = hud.phone == true
	object.phone = phone

	local v4 = Create("Frame", {
		Name = "TutorialColumn",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(phone and 1000 or 640, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 20,
		Parent = root
	}, { Create("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	object.column = v4
	object.card = GuideCard.new(v4, {
		Position = UDim2.new(),
		AnchorPoint = Vector2.zero,
		ZIndex = 21,
		Width = phone and 1000 or nil,
		Phone = phone
	})

	object.card.root.LayoutOrder = 1
	local size

	if phone then
		size = UDim2.fromOffset(420, 64)
	else
		size = UDim2.fromOffset(180, 30)
	end

	object.skip = Create("TextButton", {
		Name = "SkipTutorial",
		Size = size,
		BackgroundColor3 = color.panel,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		FontFace = font.heavy,
		Text = "Skip tutorial  ›",
		TextSize = phone and 40 or 16,
		TextColor3 = color.textDim,
		LayoutOrder = 3,
		ZIndex = 22,
		Visible = false,
		Parent = v4
	})

	if PixelUi.on() then
		object.skip.BackgroundTransparency = 1
		PixelUi.image("ui_pill", {
			Size = UDim2.fromScale(1, 1),
			ImageTransparency = 0.35,
			ZIndex = 21,
			Parent = object.skip
		})

		object.skip.TextTransparency = 1
		local create = Create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			FontFace = font.heavy,
			Text = object.skip.Text,
			TextSize = object.skip.TextSize,
			TextColor3 = color.textDim,
			ZIndex = 22,
			Parent = object.skip
		})

		object.skip:GetPropertyChangedSignal("Text"):Connect(function()
			create.Text = object.skip.Text
		end)
	end

	object.skip.Activated:Connect(function()
		object:finish()
	end)

	local v5 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = 0,
		BackgroundTransparency = 1,
		ScaleType = 0,
		ZIndex = 23,
		Visible = false,
		Parent = 0
	}
	local size2

	if phone then
		size2 = UDim2.fromOffset(48, 48)
	else
		size2 = UDim2.fromOffset(24, 24)
	end

	v5.Size = size2

	v5.ScaleType = Enum.ScaleType.Fit

	v5.Parent = object.skip
	object.skipGlyph = Create("ImageLabel", v5)

	object.stopInput = InputMode.onChanged(function()
		object:onInputChanged()
	end)
	table.insert(matchView.connections, { Disconnect = object.stopInput })
	object:createOpening()
	object:applyLocks()
	object:onInputChanged()
	return object
end

function Tutorial:onInputChanged()
	local image = not InputMode.isGamepad() and "" or InputMode.image(InputMode.PAD.players)
	self.skipGlyph.Image = image
	self.skipGlyph.Visible = image ~= ""
	self.skip.Text = image == "" and "Skip tutorial  ›" or "      Skip tutorial  ›"

	if self.shownStep and self.card:isVisible() then
		self:showStep(self.shownStep, self.shownGear)
	end

	if self.actionSpec then
		self:showAction(self.actionSpec)
	end
end

function Tutorial:showAction(actionSpec)
	self.actionSpec = actionSpec

	if self.action then
		self.action.root:Destroy()
		self.action = nil
	end

	if not actionSpec or InputMode.isGamepad() then
		return
	end

	local button = Kit.button
	local size

	if self.phone then
		size = UDim2.fromOffset(620, 100)
	else
		size = UDim2.fromOffset(340, 66)
	end

	self.action = button({
		Name = "TutorialAction",
		Size = size,
		Text = actionSpec.text,
		Icon = actionSpec.icon,
		TextSize = self.phone and 44 or nil,
		IconSize = self.phone and 60 or nil,
		Kind = "primary",
		LayoutOrder = 2,
		ZIndex = 22,
		Parent = self.column,
		OnClick = actionSpec.run
	})
end

function Tutorial:skipFromPad()
	if self.skip.Visible then
		Sounds.play("UIClick")
		self:finish()
	end
end

function Tutorial:allows(p)
	if self.released then
		return true
	end

	local matchView = self.matchView

	if p == "Gun" and self.step == "Upgrade" and matchView.hud:tierOf(matchView.me.gun) >= 2 then
		return false
	end

	return Onboarding.bootCampAllowed(self.step, p)
end

function Tutorial:blocks(p): boolean
	if self:allows(p) then
		return false
	end

	if self.time - (self.lastNudge or -1e999) >= 1.2 then
		self.lastNudge = self.time
		Sounds.play("Denied")
		self.matchView.hud:toast("Not yet! Follow the guide first", color.deny)
		self.card:bump()
	end

	return true
end

function Tutorial:applyLocks()
	local v4 = {}

	for _, v5 in v do
		v4[v5] = not Onboarding.bootCampAllowed(self.step, v5)
	end

	self.matchView.hud:setLocks(v4)
end

function Tutorial:createOpening()
	local hudGui = self.matchView.view.hudGui
	local black = Create("Frame", {
		Name = "TutorialOpening",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 60,
		Parent = hudGui
	})

	local v4 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(900, 220),
		BackgroundTransparency = 1,
		ZIndex = 61,
		Parent = hudGui
	})

	local scale = math.min(1, hudGui.AbsoluteSize.X * 0.96 / 900)
	local create = Create("UIScale", {
		Scale = scale * 0.8,
		Parent = v4
	})
	Kit.label({
		Size = UDim2.new(1, 0, 0, 110),
		FontFace = font.display,
		TextSize = 96,
		TextColor3 = color.wave,
		Text = "TRAINING",
		Outline = 5,
		ZIndex = 62,
		Parent = v4
	})

	Kit.label({
		Position = UDim2.fromOffset(0, 110),
		Size = UDim2.new(1, 0, 0, 40),
		FontFace = font.heavy,
		TextSize = 30,
		Text = "RADIO: \"Is anyone out there? I'm trapped on the roof!\"",
		Outline = 3,
		ZIndex = 62,
		Parent = v4
	})

	Kit.tween(create, 0.5, { Scale = scale }, Enum.EasingStyle.Back)
	self.opening = { black = black, title = v4, labels = v4:GetChildren() }
	Sounds.play("MechAlarm", 0.45, 0.8)
end

function Tutorial:updateOpening()
	local opening = self.opening

	if not opening then
		return
	end

	local backgroundTransparency = math.clamp((self.time - 0.4) / 1, 0, 1)
	opening.black.BackgroundTransparency = backgroundTransparency
	local textTransparency = math.clamp((self.time - 2.1) / 0.5, 0, 1)

	for _, label in opening.labels do
		if not label:IsA("TextLabel") then
			continue
		end

		label.TextTransparency = textTransparency
		local uiStroke = label:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Transparency = textTransparency * 0.75 + 0.25
		end
	end

	if backgroundTransparency >= 1 and textTransparency >= 1 then
		opening.black:Destroy()
		opening.title:Destroy()
		self.opening = nil
	end
end

function Tutorial:showStep(shownStep: string, shownGear: string?)
	local v4 = v3[shownStep]

	if not v4 then
		self.card:hide()
		return
	end

	self.shownStep = shownStep
	self.shownGear = shownGear
	local gamepad = InputMode.isGamepad()
	local text

	if gamepad and v4.padText then
		text = v4.padText
	elseif self.touch and v4.touchText then
		text = v4.touchText
	else
		text = v4.text
	end

	if shownGear then
		text = string.format(text, shownGear)
	end

	local keys

	if gamepad then
		keys = v4.padKeys
	elseif not self.touch then
		keys = v4.keys
	end

	local card = self.card
	local v5 = {
		title = v4.title,
		text = text,
		keys = keys,
		icon = 0,
		color = 0
	}
	local icon

	if not keys then
		if self.touch and not gamepad and v4.touchIcon then
			icon = v4.touchIcon
		else
			icon = v4.icon
		end
	end

	v5.icon = icon
	v5.color = v4.color
	card:show(v5)
end

function Tutorial:createMarker(p: number, p2: number)
	local layers = self.matchView.view.layers

	if self.matchView.pixel then
		local worldUnit = PixelUi.worldUnit()
		local ellipse = PixelUi.ellipse(
			layers.Aura,
			math.round(vector2.X / worldUnit),
			math.round(vector2.Y / worldUnit),
			color.guide,
			color.guide,
			worldUnit,
			5,
			0.7,
			0.1
		)

		ellipse.AnchorPoint = Vector2.new(0.5, 0.5)
		ellipse.Position = UDim2.fromScale(p, p2 + 14)
		local arrow = Create("Frame", {
			Position = UDim2.fromScale(p, p2),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 50,
			Parent = layers.Text
		})

		local arrowDown = PixelUi.arrowDown(arrow, color.guide, color.panelEdge, worldUnit, 50, 8)
		arrowDown.AnchorPoint = Vector2.new(0.5, 1)
		arrowDown.Position = UDim2.fromOffset(0, -90 + vector2_2.Y + 8)
		self.marker = {
			x = p,
			y = p2,
			ring = ellipse,
			ringScale = Create("UIScale", { Parent = ellipse }),
			arrow = arrow,
			pointer = PixelUi.chevron(layers.Text, color.guide, Shapes.OUTLINE, worldUnit, 50),
			pixel = true
		}
	else
		local v4 = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(p, p2 + 14),
			Size = UDim2.fromOffset(vector2.X, vector2.Y),
			BackgroundColor3 = color.guide,
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
			ZIndex = 5,
			Parent = layers.Aura
		}, {
			Create("UICorner", { CornerRadius = Style.radius.round }),
			Create("UIStroke", { Color = color.guide, Thickness = 3, Transparency = 0.1 })
		})

		local arrow = Create("Frame", {
			Position = UDim2.fromScale(p, p2),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 50,
			Parent = layers.Text
		})

		Shapes.isosceles(arrow, 0, -90, vector2_2.X + 8, -(vector2_2.Y + 8), color.panelEdge, {
			z = 50
		})

		Shapes.isosceles(arrow, 0, -87, vector2_2.X, -vector2_2.Y, color.guide, { z = 51 })

		local chevron = Shapes.chevron(layers.Text, {
			arm = 22,
			thickness = 7,
			color = color.guide,
			z = 50
		})
		self.marker = {
			x = p,
			y = p2,
			ring = v4,
			ringScale = Create("UIScale", { Parent = v4 }),
			arrow = arrow,
			pointer = chevron
		}
	end
end

function Tutorial:clearMarker()
	if self.marker then
		self.marker.ring:Destroy()
		self.marker.arrow:Destroy()
		self.marker.pointer:Destroy()
		self.marker = nil
	end
end

function Tutorial:updateMarker()
	local marker = self.marker

	if not marker then
		return
	end

	local v4 = math.sin(self.time * 5) * 0.5 + 0.5
	marker.ringScale.Scale = v4 * 0.15 + 0.9
	marker.arrow.Position = UDim2.new(marker.x, 0, marker.y, -math.abs((math.sin(self.time * 5))) * 14)

	local localPlayer = self.matchView.localPlayer
	local v5 = marker.x - localPlayer.x
	local v6 = marker.y - localPlayer.y
	local v7 = math.sqrt(v5 * v5 + v6 * v6)
	marker.pointer.Visible = v7 > 170

	if v7 > 170 then
		local v8 = math.atan2(v6, v5)
		local v9 = math.sin(self.time * 6) * 6 + 64
		marker.pointer.Position = UDim2.fromScale(
			localPlayer.x + math.cos(v8) * v9,
			localPlayer.y + 7 + math.sin(v8) * v9 * 0.6
		)

		if marker.pixel then
			PixelUi.pointChevron(marker.pointer, (math.deg(v8)))
		else
			marker.pointer.Rotation = math.deg(v8)
		end
	end
end

function Tutorial:updateTargets()
	local targetMarks = self.targetMarks
	local views

	if self.step == "Shoot" then
		views = self.matchView.enemies.views
	end

	for k, targetMark in targetMarks do
		if views and views[k] then
			continue
		end

		targetMark.reticle:Destroy()
		targetMark.arrow:Destroy()
		targetMarks[k] = nil
	end

	if not views then
		return
	end

	local layers = self.matchView.view.layers
	local v4 = math.abs((math.sin(self.time * 5))) * 10
	local v5 = math.sin(self.time * 8) * 0.12 + 1

	for k, view in views do
		local v6 = targetMarks[k]

		if not v6 then
			v6 = {
				reticle = Kit.icon("lockReticle", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					ZIndex = 6,
					Parent = layers.Aura
				}),
				arrow = 0
			}
			local arrow

			if self.matchView.pixel then
				arrow = PixelUi.chevron(layers.Text, color.guide, Shapes.OUTLINE, PixelUi.worldUnit(), 50)
			else
				arrow = Shapes.chevron(layers.Text, {
					arm = 16,
					thickness = 6,
					color = color.guide,
					z = 50
				})
			end

			v6.arrow = arrow

			if self.matchView.pixel then
				PixelUi.pointChevron(v6.arrow, 90)
			else
				v6.arrow.Rotation = 90
			end

			targetMarks[k] = v6
			Sounds.play("Ping", 0.4, 1.3)
		end

		local v7 = view.radius * 5 * v5
		v6.reticle.Size = UDim2.fromOffset(v7, v7 * 0.45)
		v6.reticle.Position = UDim2.fromScale(view.x, view.y + view.radius * 0.55)
		v6.arrow.Position = UDim2.fromScale(view.x, view.y - view.radius * 2.6 - v4)
	end
end

function Tutorial:setHighlight(p, p2: string?)
	if self.highlight then
		self.highlight.destroy()
		self.highlight = nil
	end

	if self.spotlight then
		self.spotlight.destroy()
		self.spotlight = nil
	end

	if p then
		self.highlight = GuideCard.highlight(p.root, nil, p2, nil, nil, self.phone)
		local pad = { 16, 16, 16, 16 }

		if p2 == "right" then
			pad[3] = 80
		elseif p2 == "left" then
			pad[1] = 80
		else
			pad[2] = 80
		end

		self.spotlight = GuideCard.spotlight(self.matchView.view.hudGui, {
			{ target = p.root, pad = pad },
			{
				target = self.column,
				pad = { 8, 8, 8, 8 }
			}
		})
	end
end

function Tutorial:onEvent(data)
	local step = data.step
	self.step = step
	self:applyLocks()
	self:clearMarker()
	self:setHighlight(nil)
	self:showAction(nil)

	if data.npcX and data.npcY then
		self:ensureNpc(data.npcX, data.npcY)
	end

	self:npcSay(step)

	if step ~= "Intro" then
		local skip = self.skip
		skip.Visible = step ~= "Victory" and step ~= "Onward"
	end

	local hud = self.matchView.hud

	if step == "Intro" then
		self.card:hide()
		return
	end

	if step == "Move" then
		self:createMarker(data.x, data.y)
	elseif step == "Upgrade" then
		self:setHighlight(hud.gunTile, "right")
		self:showAction({
			text = "Buy Shotgun",
			icon = "shotgun",
			run = function()
				self.matchView:buy("Gun")
			end
		})
	elseif step == "Gear" then
		self:setHighlight(hud.gearTiles[data.slot], "left")
		local v4 = Gear[data.gear]
		local v5 = not v4 and "turret" or v4.name
		local v6 = {
			text = "Drop " .. v5,
			icon = 0,
			run = 0
		}
		local icon

		if v4 then
			icon = v4.icon
		end

		v6.icon = icon
		function v6.run()
			self.matchView:useGear(data.slot)
		end

		self:showAction(v6)

		self:showStep("Gear", (string.find(v5, "^[AEIOUaeiou]") and "an " or "a ") .. v5)
		Sounds.play("ComboTier", 0.7, 1.15)
		return
	elseif step == "Horde" then
		hud:showBanner("LAST PUSH!", color.deny, 2.2)
		self.matchView:shake(10)
		Sounds.play("MechAlarm", 0.8, 0.7)
	elseif step == "Onward" then
		self:release(data)
		return
	elseif step == "Victory" then
		self.card:hide()
		self.skip.Visible = false
		local gift = data.gift or 0
		task.delay(1.2, function()
			if not self.finished then
				self:showVictory(gift)
			end
		end)
		return
	end

	self:showStep(step)

	if step ~= "Horde" then
		Sounds.play("ComboTier", 0.7, 1.15)
	end
end

function Tutorial:release(p)
	self.released = true
	self.skip.Visible = false
	self:setHighlight(nil)
	local matchView = self.matchView
	matchView.hud:setTutorial(false)
	matchView.hud:setAutoFireShown(matchView:autoFireAllowed())
	matchView.hud:setLocks(nil)
	matchView.hud:showBanner("THE REAL FIGHT BEGINS!", color.wave, 2.6)
	matchView:shake(6)
	Sounds.play("MechAlarm", 0.6, 0.9)
	self.column.Position = UDim2.new(0.5, 0, 0, 150)
	self:showStep("Onward")
	self.cardHideAt = self.time + 7
	local npc = self.npc

	if npc and p.doorX and p.doorY then
		npc.exitAt = self.time + 1.8
		local doorX = p.doorX
		local doorY = p.doorY
		npc.exitX = doorX
		npc.exitY = doorY
	end
end

function Tutorial:removeNpc()
	local npc = self.npc

	if not npc then
		return
	end

	self.npc = nil
	npc.character:destroy()
	npc.nameLabel:Destroy()
	npc.bubbles:destroy()
end

function Tutorial:showVictory(p: number)
	local matchView = self.matchView
	local hudGui = matchView.view.hudGui
	local localPlayer = matchView.localPlayer

	for i = 1, 5 do
		local v4 = i / 5 * 3.141592653589793 * 2
		matchView.effects:burst(
			localPlayer.x + math.cos(v4) * 60,
			localPlayer.y - 40 + math.sin(v4) * 30,
			40,
			color.wave
		)
	end

	matchView:shake(6)
	Sounds.play("MultiKill", 1)
	Sounds.play("ComboTier", 0.9, 1.3)
	local overlay = Kit.overlay({ Name = "TutorialVictory", ZIndex = 55, Parent = hudGui })
	overlay.BackgroundTransparency = 0.45
	local parent = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(560, 430),
		BackgroundTransparency = 1,
		ZIndex = 56,
		Parent = overlay
	})

	local create = Create("UIScale", { Parent = parent })
	local absoluteSize = hudGui.AbsoluteSize
	create.Scale = math.clamp(math.min(absoluteSize.X / 640, absoluteSize.Y / 520), 0.55, 1.4)
	local panel = Kit.panel({ Size = UDim2.fromScale(1, 1), ZIndex = 56, Parent = parent })

	local create2 = Create("UIScale", { Scale = 0.6, Parent = panel })
	Kit.tween(create2, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	Kit.label({
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 56),
		FontFace = font.display,
		TextSize = 46,
		TextColor3 = color.wave,
		Text = "TRAINING COMPLETE!",
		Outline = 3,
		ZIndex = 57,
		Parent = panel
	})

	local parent2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 92),
		Size = UDim2.fromOffset(0, 70),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 57,
		Parent = panel
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10)
		}) })

	Kit.icon("money", { Size = UDim2.fromOffset(64, 64), ZIndex = 58, Parent = parent2 })
	Kit.label({
		Size = UDim2.fromOffset(0, 70),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = font.display,
		TextSize = 58,
		TextColor3 = color.money,
		Text = `+{withCommas(p)}`,
		Outline = 3,
		ZIndex = 58,
		Parent = parent2
	})

	Kit.label({
		Position = UDim2.fromOffset(0, 164),
		Size = UDim2.new(1, 0, 0, 26),
		FontFace = font.heavy,
		TextSize = 21,
		Text = "Welcome gift! Spend it on your first gun at camp",
		ZIndex = 57,
		Parent = panel
	})

	local inset = Kit.inset({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 206),
		Size = UDim2.new(1, -48, 0, 104),
		ZIndex = 57,
		Parent = panel
	})

	Kit.icon("tent", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(88, 88),
		ZIndex = 58,
		Parent = inset
	})

	Kit.label({
		Position = UDim2.fromOffset(110, 12),
		Size = UDim2.new(1, -122, 0, 28),
		FontFace = font.display,
		TextSize = 26,
		TextColor3 = color.wave,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "NEXT STOP: SURVIVOR CAMP",
		Outline = 2,
		ZIndex = 58,
		Parent = inset
	})

	Kit.label({
		Position = UDim2.fromOffset(110, 42),
		Size = UDim2.new(1, -122, 0, 52),
		FontFace = font.bold,
		TextSize = 18,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "Buy new guns from the Gunsmith, unlock classes and team up with other survivors!",
		ZIndex = 58,
		Parent = inset
	})

	Kit.button({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -22),
		Size = UDim2.fromOffset(300, 64),
		Kind = "primary",
		Icon = "tent",
		Text = "Go to Camp",
		TextSize = 28,
		ZIndex = 58,
		OnClick = function()
			self:finish()
		end,
		Parent = panel
	})

	Gamepad.register(panel, { priority = 15 })
end

function Tutorial:finish()
	if self.finished then
		return
	end

	self.finished = true
	self.matchView.request:FireServer("TutorialEnd")
end

function Tutorial:ensureNpc(p: number, p2: number)
	if self.npc then
		return
	end

	local npcId = self.npcId or "Gunsmith"
	local look = nil

	for _, npc in Plaza.npcs do
		if npc.id == npcId then
			look = npc.look
		end
	end

	local layers = self.matchView.view.layers
	local character = self:characterClass().new(layers.Players, look, 76)
	character:setWeapon("pistol")
	self.npc = {
		character = character,
		nameLabel = Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(160, 18),
			BackgroundTransparency = 1,
			FontFace = font.heavy,
			Text = npcId,
			TextSize = 14,
			TextColor3 = color.buy,
			TextStrokeTransparency = 0.4,
			ZIndex = 1000000,
			Parent = layers.Text
		}),
		bubbles = ChatBubbles.new(layers.Text),
		x = p,
		y = p2,
		aim = 3.141592653589793,
		walkPhase = 0,
		trail = {},
		lastLine = nil,
		lineTimer = 0,
		flinchTimer = 0,
		hurtTimer = 0
	}
end

function Tutorial:npcSay(p: string)
	local npc = self.npc
	local lastLine = v2[p]

	if not (npc and lastLine) then
		return
	end

	npc.lastLine = lastLine
	npc.lineTimer = 0
	npc.bubbles:show("npc", lastLine)

	if p == "Upgrade" or p == "Victory" or p == "Onward" then
		Sounds.play("ComboTier", 0.6, 1.4)
	end
end

function Tutorial:npcTrapped(): boolean
	local step = self.step
	return step == nil or step == "Intro" or step == "Move" or step == "Shoot"
end

function Tutorial:nearestZombieAngle(p: number, p2: number, p3: number)
	local v4 = p3 * p3
	local v5 = nil

	for _, view in self.matchView.enemies.views do
		local v6 = view.x - p
		local v7 = view.y - p2
		local v8 = v6 * v6 + v7 * v7

		if not (v8 < v4) then
			continue
		end

		v5 = math.atan2(v7, v6)
		v4 = v8
	end

	return v5
end

function Tutorial:updateNpc(p: number)
	local npc = self.npc

	if not npc then
		return
	end

	local localPlayer = self.matchView.localPlayer
	local flag = false

	if npc.exitX then
		if self.time < npc.exitAt then
			npc.aim = math.atan2(localPlayer.y - npc.y, localPlayer.x - npc.x)
		else
			local v4 = npc.exitX - npc.x
			local v5 = npc.exitY - npc.y
			local v6 = math.sqrt(v4 * v4 + v5 * v5)
			local v7 = p * 300

			if v6 <= v7 then
				self:removeNpc()
				return
			end

			npc.x += v4 / v6 * v7
			npc.y += v5 / v6 * v7
			npc.aim = math.atan2(v5, v4)
			flag = true
		end
	elseif self:npcTrapped() then
		local nearestZombieAngle = self:nearestZombieAngle(npc.x, npc.y, 200)
		npc.aim = nearestZombieAngle or math.atan2(localPlayer.y - npc.y, localPlayer.x - npc.x)

		if nearestZombieAngle and self.step == "Shoot" then
			npc.flinchTimer -= p

			if npc.flinchTimer <= 0 then
				npc.flinchTimer = 0.75
				npc.hurtTimer = 0.3
			end
		end

		npc.lineTimer += p

		if npc.lastLine and npc.lineTimer >= 5 and self.step ~= "Intro" then
			npc.lineTimer = 0
			npc.bubbles:show("npc", npc.lastLine)
		end
	else
		local trail = npc.trail
		local v4 = trail[#trail]

		if not v4 or (localPlayer.x - v4[1]) ^ 2 + (localPlayer.y - v4[2]) ^ 2 >= 576 then
			table.insert(trail, { localPlayer.x, localPlayer.y })

			if #trail > 80 then
				table.remove(trail, 1)
			end
		end

		local v5 = math.sqrt((localPlayer.x - npc.x) ^ 2 + (localPlayer.y - npc.y) ^ 2)

		if v5 > 85 and #trail > 0 then
			local v6 = math.min(p * 230, v5 - 85)

			while v6 > 0 and #trail > 0 do
				local v7 = trail[1]
				local v8 = v7[1] - npc.x
				local v9 = v7[2] - npc.y
				local v10 = math.sqrt(v8 * v8 + v9 * v9)

				if v10 <= v6 then
					local v11 = v7[1]
					local v12 = v7[2]
					npc.x = v11
					npc.y = v12
					v6 -= v10
					table.remove(trail, 1)
				else
					npc.x += v8 / v10 * v6
					npc.y += v9 / v10 * v6
					npc.aim = math.atan2(v9, v8)
					v6 = 0
				end

				flag = true
			end
		end

		if not flag then
			npc.aim = self:nearestZombieAngle(npc.x, npc.y, 500)
				or math.atan2(localPlayer.y - npc.y, localPlayer.x - npc.x)
		end
	end

	npc.hurtTimer = math.max(0, npc.hurtTimer - p)
	npc.walkPhase = not flag and 0 or (npc.walkPhase + p * 12) % 6.283185307179586
	local character = npc.character
	local characterClass = self:characterClass()
	local v4

	if flag then
		v4 = characterClass.walkPose(npc.walkPhase)
	else
		v4 = characterClass.idlePose(self.time)
	end

	local v5 = npc.hurtTimer > 0

	if v5 then
		v4.head = (v4.head or 0) - 8
		v4.leftArm = (v4.leftArm or 0) + 14
	end

	character:setFacing(math.cos(npc.aim) >= 0 and 1 or -1)
	character:setPose(v4)
	character:setFace((v5 or self.step == "Shoot") and "face_hurt" or nil)
	character:setAim(npc.aim)
	character:setPosition(UDim2.fromScale(npc.x, npc.y + 14))
	character:setDepth(math.floor(npc.y / 4) + 1000)
	local v6 = npc.y + 14 - 76 - 4
	npc.nameLabel.Position = UDim2.fromScale(npc.x, v6)
	npc.bubbles:place("npc", npc.x, v6 - 20)
	npc.bubbles:update(p)
end

function Tutorial:update(p: number)
	self.time += p
	self:updateOpening()
	self.card:update(p)

	if self.cardHideAt and self.time >= self.cardHideAt then
		self.cardHideAt = nil
		self.card:hide()

		if self.released then
			self.matchView:startRunHints()
		end
	end

	self:updateMarker()
	self:updateTargets()

	if self.highlight then
		self.highlight.update(self.time)
	end

	self:updateNpc(p)
end

return Tutorial