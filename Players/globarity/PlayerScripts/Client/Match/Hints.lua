local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Onboarding = require(ReplicatedStorage.Shared.Defs.Onboarding)
local Shop = require(ReplicatedStorage.Shared.Defs.Shop)
local withCommas = require(ReplicatedStorage.Shared.Util.withCommas)
local GuideCard = require(script.Parent.Parent.UI.GuideCard)
local InputMode = require(script.Parent.Parent.InputMode)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local Sounds = require(script.Parent.Parent.Sounds)
local Style = require(script.Parent.Parent.UI.Style)
local UltButton = require(script.Parent.Parent.UI.UltButton)

local color = Style.color

local v = { Turret = true, Flame = true, Tesla = true }
local v2 = { "Q", "E", "R" }

local guidedMove = Onboarding.guidedMove

local _ = {
	move = 8,
	shoot = 8,
	shotgun = 8,
	turret = 8,
	supply = 8
}

local vector2 = Vector2.new(500, 80)

local v3 = { [2] = true }
local v4 = { [2] = true, [3] = true, [4] = true }

local vector2_2 = Vector2.new(176, 120)

local vector2_3 = Vector2.new(96, 40)

local function article(name: string): string
	local v5 = string.sub(name, 1, 1)
	local v6

	if string.upper(name) == name then
		v6 = string.find("FHLMNRSX", v5, 1, true) ~= nil
	else
		v6 = false
	end

	return if string.find("AEIOU", v5, 1, true) or v6 then "an" else "a"
end

local Hints = {}
Hints.__index = Hints

function Hints.new(matchView, data)
	local object = setmetatable({}, Hints)
	object.matchView = matchView
	object.full = data.full
	object.boostTip = data.boostTip
	object.guided = data.guided == true
	object.rescue = data.rescue == true
	object.rescueReady = {}
	object.dashFrom = object.rescue and 3 or 2
	local _rescue = object.rescue
	object.dashLatest = 3
	object.quiet = object.full == true and not object.guided

	object.nudge = data.vNudge == true and (object.rescue or not object.guided)
	object.nudgeTouchOnly = data.vNudgeTouchOnly == true
	object.nudgeShows = {}
	object.nudgeHiddenAt = {}
	object.nudgeAffordAt = nil
	object.nudgeAffordSlot = nil
	object.nudgeSlot = nil
	object.boostUsed = false
	object.wave = 0
	object.dashCue = false
	object.dashed = false
	object.supplyDrops = {}
	object.touch = Kit.isTouch()
	object.phone = matchView.hud.phone == true
	local anchorPoint

	if object.phone then
		anchorPoint = Vector2.new(0.5, 0)
	else
		anchorPoint = Vector2.new(0.5, 1)
	end

	local udim

	if object.phone then
		udim = UDim2.new(0.5, 0, 0, 144)
	else
		udim = UDim2.new(0.5, 0, 1, -170 - (matchView.hud.ultLift or 0))
	end

	local v5 = object.phone and 760 or 560

	if object.guided or object.nudge then
		object.column = Create("Frame", {
			Name = "GuideColumn",
			AnchorPoint = anchorPoint,
			Position = udim,
			Size = UDim2.fromOffset(v5, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 18,
			Parent = matchView.hud.root
		}, { Create("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			}) })
	end

	local new = GuideCard.new
	local column = object.column or matchView.hud.root

	if object.column then
		anchorPoint = Vector2.zero
	end

	if object.column then
		udim = UDim2.new()
	end

	object.card = new(column, {
		AnchorPoint = anchorPoint,
		Position = udim,
		Width = v5,
		ZIndex = 18,
		Phone = object.phone
	})

	object.card.root.LayoutOrder = 1
	object.cardWidth = v5

	if object.touch and not object.phone then
		object:placeCard()
		local root = matchView.hud.root
		local uiScale = root:FindFirstChildOfClass("UIScale")
		local propertyChangedSignals = { root:GetPropertyChangedSignal("AbsoluteSize") }

		if uiScale then
			table.insert(propertyChangedSignals, uiScale:GetPropertyChangedSignal("Scale"))
		end

		for _, v6 in propertyChangedSignals do
			table.insert(matchView.connections, v6:Connect(function()
				object:placeCard()
			end))
		end
	end

	object.walked = 0
	object.walkX = nil
	object.walkY = nil
	object.shotgunShows = 0
	object.moveShows = 0
	object.shotgunHiddenAt = -1e999
	object.action = nil
	object.actionSpec = nil

	if object.guided or object.nudge then
		object.stopInput = InputMode.onChanged(function()
			object:refreshInput()
		end)

		table.insert(matchView.connections, { Disconnect = object.stopInput })
	end

	object.shown = {}
	object.healthShownAt = -1e999
	object.time = 0
	object.checkTimer = 0.5
	object.current = nil
	object.event = false
	object.hideAt = 0
	object.highlight = nil
	object.turretIndex = nil

	for k, gear in Classes[matchView.class].gears do
		local v6 = Gear[gear]

		if v6 and v[v6.kind] then
			object.turretIndex = k
			return object
		end
	end

	return object
end

function Hints:placeCard()
	local root = self.matchView.hud.root
	local uiScale = root:FindFirstChildOfClass("UIScale")
	local v5 = root.AbsoluteSize.X / (not (uiScale and uiScale.Scale > 0) and 1 or uiScale.Scale)

	if v5 <= 0 then
		return
	end

	local v6 = 570 + self.cardWidth / 2
	local column = self.column or self.card.root
	local y = column.Position.Y
	local position

	if v5 / 2 <= v5 - v6 then
		position = UDim2.new(UDim.new(0.5, 0), y)
	else
		position = UDim2.new(UDim.new(1, -v6), y)
	end

	column.Position = position
end

function Hints:keys(p: string, p2)
	if InputMode.isGamepad() then
		return { p2 }
	end

	if self.touch then
		return nil
	end

	return { p }
end

function Hints:say(p: string, p2: string, p3: string)
	if InputMode.isGamepad() then
		return p
	end

	return if self.touch then p2 else p3
end

function Hints:candidates()
	local matchView = self.matchView
	local me = matchView.me
	local result = {}

	if me.downed or matchView.over then
		return result
	end

	local hud = matchView.hud
	local nudgeCandidate = self:nudgeCandidate()

	if nudgeCandidate then
		table.insert(result, nudgeCandidate)
	end

	if self.boostTip and not self.boostUsed and self.time >= 2 and hud.boostTile.root.Visible then
		local boosts = hud.boosts
		table.insert(result, {
			"boost",
			hud.boostTile,
			"right",
			{
				title = boosts == 1 and "YOU HAVE A DIAMOND BOOST" or `YOU HAVE {boosts} DIAMOND BOOSTS`,
				keys = self:keys("Z", InputMode.PAD.boost),
				icon = self.touch and not InputMode.isGamepad() and "diamondBoost" or nil,
				color = color.diamond,
				text = self.phone and "Tap it for +1,000 diamonds!" or self:say(
					"Press this button for +1,000 diamonds. Use them anytime, as many as you like",
					"Tap the glowing tile for +1,000 diamonds. Use them anytime",
					"Press Z for +1,000 diamonds. Use them anytime, as many as you like"
				)
			}
		})
	end

	if not self.full then
		return result
	end

	if self.quiet then
		return self:quietCandidates(result)
	end

	if self.guided and self.dashCue and not self.dashed then
		table.insert(result, self:dashCandidate())
	end

	if self.guided then
		self:guidedCandidates(result)
	end

	local healthLevel = me.healthLevel or 0

	if
		me.maxHp > 0
		and me.hp / me.maxHp < 0.4
		and healthLevel < Shop.maxHealthLevel
		and me.diamonds >= Shop.healthPrice(healthLevel)
	then
		table.insert(result, {
			"health",
			hud.healthTile,
			"right",
			{
				title = "LOW HEALTH",
				keys = self:keys("C", InputMode.PAD.health),
				icon = self.touch and not InputMode.isGamepad() and "health" or nil,
				color = color.hpLow,
				text = self.phone and "Tap the glowing tile to heal" or self:say(
					"Press this button to buy +20 max health. It heals you too",
					"Tap the glowing tile for +20 max health. It heals you too",
					"Press C to buy +20 max health. It heals you too"
				)
			}
		})
	end

	local tier = hud:tierOf(me.gun)
	local item = Guns.list[matchView.loadout[tier + 1]]

	if tier < #Guns.slots and item and me.diamonds >= Guns.slots[tier + 1].price and (not self.guided or tier ~= 1) then
		local v5 = "gun" .. tier
		local gunTile = hud.gunTile

		local v6 = {
			title = "STRONGER GUN READY",
			keys = self:keys("V", InputMode.PAD.nextGun),
			icon = 0,
			text = 0
		}
		local icon

		if self.touch and not InputMode.isGamepad() then
			icon = item.icon
		end

		v6.icon = icon
		v6.text = self.phone and "Tap it for a better gun!"
			or self:say(
				`Press this button to buy the {item.name}`,
				`Tap the glowing tile to buy the {item.name}`,
				`Press V to buy the {item.name}`
			)
		table.insert(result, { v5, gunTile, "right", v6 })
	end

	local turretIndex = self.turretIndex

	if turretIndex and not self.guided then
		local v5 = matchView:gearStatus()[turretIndex]

		if v5 and v5.count == 0 and me.diamonds >= v5.price then
			local v6 = Gear[Classes[matchView.class].gears[turretIndex]]

			local gearTile = hud.gearTiles[turretIndex]

			local v7 = {
				title = "BUILD A TURRET",
				keys = self:keys(v2[turretIndex], InputMode.PAD.gear[turretIndex]),
				icon = 0,
				text = 0
			}
			local icon

			if self.touch and not InputMode.isGamepad() then
				icon = v6.icon
			end

			v7.icon = icon
			v7.text = self.phone and "It shoots zombies for you!"
				or self:say(
					`Press this button to build the {v6.name} at your feet. It shoots zombies on its own`,
					`Tap the glowing tile to build the {v6.name}. It shoots zombies on its own`,
					`Press {v2[turretIndex]} to build the {v6.name} at your feet. It shoots zombies on its own`
				)
			table.insert(result, { "turret", gearTile, "left", v7 })
		end
	end

	if not self.guided then
		return result
	end

	for k, v5 in result do
		if v5[1] == "health" then
			table.remove(result, k)
			table.insert(result, v5)
			return result
		end
	end

	return result
end

function Hints:quietCandidates(list)
	local matchView = self.matchView
	local me = matchView.me
	local hud = matchView.hud
	local tier = hud:tierOf(me.gun)
	local item = Guns.list[matchView.loadout[tier + 1]]

	if
		tier < #Guns.slots
		and item
		and me.diamonds >= Guns.slots[tier + 1].price
		and not self:nudgeSlotOn(tier + 1, self.touch and not InputMode.isGamepad())
	then
		table.insert(list, { "gun" .. tier, hud.gunTile, "none" })
	end

	for k, v5 in matchView:gearStatus() do
		local gearTile = hud.gearTiles[k]

		if
			not gearTile
			or v5.blocked
			or not ((v5.cooldown or 0) <= 0)
			or v5.maxCount and (v5.count or 0) >= v5.maxCount
		then
			continue
		end

		if not (me.diamonds >= v5.price) then
			continue
		end

		table.insert(list, { "gear" .. k, gearTile, "none" })
	end

	return list
end

function Hints:nudgeSlotOn(p: number, flag: boolean)
	if not self.nudge then
		return false
	end

	if self.rescue then
		local rescue = self.matchView.rescue

		if flag then
			if p == 3 and rescue ~= nil then
				flag = rescue.gifted == true
			else
				flag = false
			end
		end

		return flag
	elseif flag then
		return v4[p] == true
	else
		return not self.nudgeTouchOnly and v3[p] == true
	end
end

function Hints:nudgeCandidate()
	local matchView = self.matchView

	if not self.nudge or matchView.cardWindow ~= nil then
		return nil
	end

	local me = matchView.me
	local hud = matchView.hud
	local tier = hud:tierOf(me.gun)
	local slot = Guns.slots[tier + 1]
	local item = Guns.list[matchView.loadout[tier + 1]]
	local gamepad = InputMode.isGamepad()
	local nearFire = self.touch and not gamepad

	if nearFire and matchView.ult and matchView.ult.unlocked then
		return nil
	end

	if not (self:nudgeSlotOn(tier + 1, nearFire) and slot and item and me.diamonds >= slot.price) then
		return nil
	end

	local formatted = `{article(item.name)} {item.name}`
	local gunTile

	if not self.rescue then
		gunTile = hud.gunTile
	end

	local v5

	if not (gamepad or self.rescue) then
		v5 = { title = 0, icon = 0 }
		local title

		if nearFire then
			title = `Tap for {formatted}!`
		else
			title = `Press V for {formatted}!`
		end

		v5.title = title
		v5.icon = item.icon
	end

	local v6 = {
		time = 8,
		slot = tier + 1,
		action = 0
	}
	local action

	if nearFire or gamepad then
		action = {
			text = item.name,
			icon = item.icon,
			padKey = InputMode.PAD.nextGun,
			nearFire = nearFire,
			price = 0,
			run = 0
		}
		local price

		if nearFire then
			price = slot.price
		end

		action.price = price
		function action.run()
			matchView:buy("Gun")
		end
	end

	v6.action = action
	return { "nudge", gunTile, "right", v5, v6 }
end

function Hints:dashCandidate()
	local matchView = self.matchView
	local gamepad = InputMode.isGamepad()
	local v5 = self.touch and not gamepad
	local dash = matchView.controls.dash
	local v6

	if v5 and dash then
		v6 = { root = dash.base, round = true }
	else
		v6 = matchView.hud.dashTile
	end

	local keys

	if gamepad then
		keys = { InputMode.PAD.dash }
	else
		keys = not self.touch and { "Shift" } or nil
	end

	return {
		"dash",
		v6,
		"left",
		{
			title = "DASH!",
			keys = keys,
			icon = v5 and (Kit.hasIcon("uiDash") and "uiDash" or "skip") or nil,
			text = self:say(
				"Press this button to dash through zombies",
				"Tap the dash button to slip away!",
				"Press Shift to dash through zombies"
			)
		}
	}
end

function Hints:dashTime()
	local v5 = self.guided and not (self.dashCue or self.dashed)

	if v5 then
		if self.wave >= self.dashFrom then
			return self.shown.turret or not self.turretIndex or self.wave >= self.dashLatest
		end

		return false
	end

	return v5
end

function Hints:onHurt()
	if self:dashTime() then
		self.dashCue = true
	end
end

function Hints:enemyNear(): boolean
	local localPlayer = self.matchView.localPlayer
	local x = localPlayer.x
	local y = localPlayer.y

	for _, view in self.matchView.enemies.views do
		local v5 = 120 + view.radius
		local v6 = view.x - x
		local v7 = view.y - y

		if v6 * v6 + v7 * v7 <= v5 * v5 then
			return true
		end
	end

	return false
end

function Hints:enemyOnScreen(): boolean
	for _, view in self.matchView.enemies.views do
		if view.onScreen then
			return true
		end
	end

	return false
end

function Hints:guidedCandidates(list)
	local matchView = self.matchView
	local me = matchView.me
	local hud = matchView.hud
	local gamepad = InputMode.isGamepad()
	local v5 = self.touch and not gamepad
	local supplyDrop = self.supplyDrops[1]

	if supplyDrop then
		table.insert(list, {
			`supply{supplyDrop}`,
			nil,
			nil,
			{
				title = "SUPPLY DROP!",
				icon = "diamondCrate",
				color = color.diamond,
				text = "Grab it!"
			},
			{ time = 8 }
		})
	end

	if self.time >= 1 and self.walked < guidedMove then
		local keys

		if gamepad then
			keys = { Enum.KeyCode.Thumbstick1 }
		else
			keys = not self.touch and { "W", "A", "S", "D" } or nil
		end

		local v6 = {
			title = "MOVE",
			keys = keys,
			icon = v5 and "tap" or nil,
			text = self:say("Push the left stick to move", "Drag on the left side to move", "Use W A S D to move")
		}
		table.insert(list, {
			"move",
			nil,
			nil,
			v6,
			{ time = 8 }
		})
	end

	if
		(matchView.myKills or 0) == 0
		and not self.rescueReady.shotgun
		and (guidedMove <= self.walked or self:enemyOnScreen())
	then
		local fire = matchView.controls.fire
		table.insert(list, {
			"shoot",
			v5 and fire and { root = fire.base, round = true } or nil,
			"left",
			{
				title = "SHOOT",
				keys = gamepad and { InputMode.PAD.fire } or nil,
				icon = not gamepad and "uiFire" or nil,
				text = self:say(
					"Hold the right trigger to fire. It aims for you",
					"Hold FIRE. It aims for you!",
					"Aim with the mouse and hold the left button to fire"
				)
			},
			{ time = 8 }
		})
	end

	local tier = hud:tierOf(me.gun)
	local item = Guns.list[matchView.loadout[tier + 1]]

	if tier == 1 and item and (me.diamonds >= Guns.slots[2].price or self.rescueReady.shotgun) then
		local gunTile = hud.gunTile

		local v7 = {
			title = `GET THE {string.upper(item.name)}`,
			keys = self:keys("V", InputMode.PAD.nextGun),
			icon = 0,
			text = 0
		}
		local icon

		if v5 then
			icon = item.icon
		end

		v7.icon = icon
		v7.text = self:say(
			`Kills drop diamonds! Press this button to buy the {item.name}`,
			"Spend your diamonds on it!",
			`Kills drop diamonds! Press V to buy the {item.name}`
		)
		local v6 = {
			"shotgun",
			gunTile,
			"right",
			v7,
			{
				time = 8,
				action = {
					text = `Buy {item.name}`,
					icon = item.icon,
					padKey = InputMode.PAD.nextGun,
					run = function()
						matchView:buy("Gun")
					end
				}
			}
		}
		table.insert(list, v6)
	end

	local turretIndex = self.turretIndex

	if turretIndex and tier >= 2 then
		local v6 = matchView:gearStatus()[turretIndex]

		if v6 and v6.count == 0 and (me.diamonds >= v6.price or self.rescueReady.turret) then
			local v7 = Gear[Classes[matchView.class].gears[turretIndex]]
			local v8 = v2[turretIndex]
			local padKey = InputMode.PAD.gear[turretIndex]

			local gearTile = hud.gearTiles[turretIndex]

			local v9 = {
				title = "BUILD A TURRET",
				keys = self:keys(v8, padKey),
				icon = 0,
				text = 0
			}
			local icon

			if v5 then
				icon = v7.icon
			end

			v9.icon = icon
			v9.text = self:say(
				padKey == Enum.KeyCode.ButtonL2 and "Press the left trigger to build a turret. It shoots on its own" or "Press this button to build a turret. It shoots on its own",
				"It shoots zombies for you!",
				`Press {v8} to build a turret at your feet. It shoots on its own`
			)
			local v10 = {
				"turret",
				gearTile,
				"left",
				v9,
				{
					time = 8,
					action = {
						text = `Drop {v7.name}`,
						icon = v7.icon,
						padKey = padKey,
						run = function()
							matchView:useGear(turretIndex)
						end
					}
				}
			}
			table.insert(list, v10)
		end
	end
end

function Hints:showAction(actionSpec)
	self.actionSpec = actionSpec

	if self.action then
		self.action.root:Destroy()
		self.action = nil
		self.actionPulse = nil
	end

	local controls = self.matchView.controls
	local fire

	if actionSpec and actionSpec.nearFire and self.column then
		fire = controls.fire
	end

	local ult = self.matchView.hud.ult

	if ult then
		ult:setCovered(fire ~= nil)
	end

	if not (actionSpec and self.column) then
		return
	end

	local gamepad = InputMode.isGamepad()
	local image = not (gamepad and actionSpec.padKey) and "" or InputMode.image(actionSpec.padKey)

	local vector2_4 = nil
	local udim = nil
	local udim2 = UDim2.fromOffset(340, 66)

	if fire then
		local touchCenter, v5 = UltButton.touchCenter(fire)
		vector2_4 = Vector2.new(0.5, 0.5)
		udim = UDim2.new(1, -touchCenter, 1, -v5)
		udim2 = UDim2.fromOffset(vector2_2.X, vector2_2.Y)
	elseif self.phone then
		vector2_4 = Vector2.new(0.5, 1)
		udim = UDim2.new(0.5, 0, 1, -128)
		udim2 = UDim2.fromOffset(vector2.X, vector2.Y)
	end

	local v5 = fire ~= nil or self.phone
	local button = Kit.button
	local guideAction = {
		Name = "GuideAction",
		AnchorPoint = vector2_4,
		Position = udim,
		Size = udim2,
		Text = fire and "" or actionSpec.text,
		Icon = 0,
		TextSize = 0,
		IconSize = 0,
		Kind = "primary",
		LayoutOrder = 2,
		ZIndex = 19,
		Parent = 0,
		OnClick = 0
	}
	local icon2

	if not (fire or image ~= "") then
		icon2 = actionSpec.icon
	end

	guideAction.Icon = icon2
	guideAction.TextSize = v5 and 40 or nil
	guideAction.IconSize = v5 and 52 or nil

	local parent = if v5 then self.matchView.hud.root else self.column
	guideAction.Parent = parent
	local onClick

	if not gamepad then
		onClick = actionSpec.run
	end

	guideAction.OnClick = onClick
	self.action = button(guideAction)

	if fire then
		Kit.icon(actionSpec.icon, {
			Name = "GunIcon",
			Position = UDim2.fromOffset(10, 8),
			Size = UDim2.fromOffset(56, 56),
			ZIndex = 21,
			Parent = self.action.root
		})

		Kit.label({
			Name = "GunName",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.fromOffset(vector2_2.X - 12, 50),
			FontFace = Style.font.heavy,
			Text = actionSpec.text,
			TextSize = 30,
			TextWrapped = true,
			Fit = 20,
			Outline = 2.5,
			ZIndex = 21,
			Parent = self.action.root
		})
	end

	if actionSpec.price then
		local inset = Kit.inset({
			Name = "Price",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -6, 0, 12),
			Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
			BackgroundTransparency = 0.05,
			ZIndex = 21,
			Parent = self.action.root
		})

		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = inset
		})

		Kit.icon("diamond", {
			Size = UDim2.fromOffset(28, 28),
			LayoutOrder = 1,
			ZIndex = 22,
			Parent = inset
		})

		Kit.label({
			Size = UDim2.fromOffset(vector2_3.X - 40, vector2_3.Y),
			FontFace = Style.font.display,
			Text = withCommas(actionSpec.price),
			TextSize = 30,
			TextColor3 = color.diamond,
			Outline = 2,
			Fit = 20,
			LayoutOrder = 2,
			ZIndex = 22,
			Parent = inset
		})
	end

	if image ~= "" then
		local icon = self.action.icon
		icon.Image = image
		local size

		if self.phone then
			size = UDim2.fromOffset(60, 60)
		else
			size = UDim2.fromOffset(48, 48)
		end

		icon.Size = size
		icon.Visible = true
		self.action.face.Active = false
		self.action.face.Selectable = false
		self.actionPulse = Create("UIScale", { Parent = self.action.root })
	end
end

function Hints:sameCandidate(list): boolean
	if list[1] == self.current then
		return self.current ~= "nudge" or (list[5] and list[5].slot) == self.nudgeSlot
	end

	return false
end

function Hints:refreshInput()
	if not self.current then
		return
	end

	for _, v5 in self:candidates() do
		if self:sameCandidate(v5) then
			if v5[4] then
				self.card:show(v5[4])
			else
				self.card:hide()
			end

			local v6 = v5[5]
			self:showAction(v6 and v6.action)
			break
		end
	end
end

function Hints:ready(p: string): boolean
	if p == "health" then
		return self.time - self.healthShownAt >= 40
	end

	if p == "shotgun" then
		return self.shotgunShows < 2 and self.time - self.shotgunHiddenAt >= 8
	else
		if p == "move" and self.rescue then
			return self.moveShows < 2
		end

		if p ~= "nudge" then
			return not self.shown[p]
		end

		local nudgeAffordSlot = self.nudgeAffordSlot

		return nudgeAffordSlot ~= nil
			and (self.nudgeShows[nudgeAffordSlot] or 0) < 2
			and self.time - (self.nudgeHiddenAt[nudgeAffordSlot] or -1e999) >= 20
			and self.nudgeAffordAt ~= nil
			and self.time - self.nudgeAffordAt >= 3
	end
end

function Hints:show(current: string, p, p2, p3: string?, flag: boolean?, data)
	self:hide()
	self.current = current
	self.event = flag == true
	self.hideAt = self.time + (data and data.time or 6)
	self.cardless = current ~= "nudge" and (self.quiet or current == "boost")

	if self.cardless then
		self.shown[current] = true
		self.hideAt = self.time + 3.8
		local highlight

		if p2 then
			highlight = GuideCard.highlight(p2.root, nil, "none", nil, nil, self.phone, p2.round)
		end

		self.highlight = highlight

		self.highlightOffAt = self.hideAt
	else
		if current == "health" then
			self.healthShownAt = self.time
		elseif current == "shotgun" then
			self.shotgunShows += 1
		elseif current == "move" and self.rescue then
			self.moveShows += 1
		elseif current == "nudge" then
			self.nudgeSlot = data and data.slot

			if self.nudgeSlot then
				self.nudgeShows[self.nudgeSlot] = (self.nudgeShows[self.nudgeSlot] or 0) + 1
			end

			self.matchView:sendRequest("GuideLog", not self.nudgeSlot and "NudgeShown" or `NudgeShown:{self.nudgeSlot}`)
		else
			self.shown[current] = true
		end

		if self.phone then
			local bossBar = self.matchView.hud.bossBar;
			(self.column or self.card.root).Position = UDim2.new(0.5, 0, 0, bossBar.Visible and 214 or 144)
		end

		if p then
			self.card:show(p)
		else
			self.card:hide()
		end

		self:showAction(data and data.action)
		local highlight

		if p2 then
			highlight = GuideCard.highlight(p2.root, nil, p3, nil, nil, self.phone, p2.round)
		end

		self.highlight = highlight
		self.highlightOffAt = self.time + 3.8

		if current ~= "nudge" then
			Sounds.play("ComboTier", 0.5, 1.2)
		end
	end
end

function Hints:hide()
	if self.current == "shotgun" then
		self.shotgunHiddenAt = self.time
	elseif self.current == "nudge" then
		if self.nudgeSlot then
			self.nudgeHiddenAt[self.nudgeSlot] = self.time
		end

		local matchView = self.matchView

		if self.nudgeSlot and matchView.hud:tierOf(matchView.me.gun) + 1 > self.nudgeSlot then
			matchView:sendRequest("GuideLog", "NudgeBought")
		end

		self.nudgeSlot = nil
	end

	self:showAction(nil)
	self.card:hide()

	if self.highlight then
		self.highlight.destroy()
		self.highlight = nil
	end

	self.current = nil
	self.event = false
	self.cardless = false
end

function Hints:setPauseCover(flag: boolean)
	local column = self.column or self.card.root

	if flag then
		if column.Visible then
			self.pauseHidden = column
			column.Visible = false
		end
	elseif self.pauseHidden then
		self.pauseHidden.Visible = true
		self.pauseHidden = nil
	end
end

function Hints.onDrop(p, p2)
	if p.guided and p2.guide then
		table.insert(p.supplyDrops, p2.id)
	end
end

function Hints.dropEnded(p, p2: number)
	local index = table.find(p.supplyDrops, p2)

	if index then
		table.remove(p.supplyDrops, index)
	end
end

function Hints:onWave(p)
	self.wave = p.wave or self.wave

	if self.full and not self.quiet and p.boss and not self.shown.boss then
		self:show("boss", {
			title = "BOSS WAVE!",
			icon = "skull",
			color = color.deny,
			text = self.phone and "Keep moving and keep shooting!" or "A boss is coming. Keep moving so it can't corner you, and pour your fire into it"
		}, nil, nil, true)
	end
end

function Hints:onWaveCleared(p)
	if self.rescue and self.guided then
		local v5 = p.wave >= 1 and not self.rescueReady.shotgun

		if not v5 then
			if p.wave >= 2 then
				v5 = not self.rescueReady.turret
			else
				v5 = false
			end
		end

		self.rescueReady.shotgun = self.rescueReady.shotgun or p.wave >= 1
		self.rescueReady.turret = self.rescueReady.turret or p.wave >= 2

		if v5 and self.current ~= "shotgun" and self.current ~= "turret" and self.current ~= "dash" then
			for _, v6 in self:candidates() do
				if v6[1] == "shotgun" or v6[1] == "turret" then
					self:hide()
					break
				end
			end
		end

		self.checkTimer = 0
	elseif
		self.full
		and not self.quiet
		and not self.rescue
		and p.wave >= 3
		and not (self.shown.skip or self.current)
	then
		local gamepad = InputMode.isGamepad()
		self:show("skip", {
			title = "TOO EASY?",
			icon = not gamepad and "skip" or nil,
			keys = gamepad and { InputMode.PAD.skip } or nil,
			text = gamepad and "Press up on the D-pad to turn on Skip: waves come faster for +20% diamonds. Everyone in the squad has to agree" or self.phone and "Tap Skip for +20% diamonds" or "Turn on Skip at the top: waves come faster for +20% diamonds. Everyone in the squad has to agree"
		}, nil, nil, true)
	end
end

function Hints:update(p: number)
	self.time += p
	self.card:update(p)

	if self.highlight then
		if self.time >= self.highlightOffAt or self.matchView.cardWindow ~= nil then
			self.highlight.destroy()
			self.highlight = nil
		else
			self.highlight.update(self.time)
		end
	end

	if self.guided and self.walked < guidedMove then
		local localPlayer = self.matchView.localPlayer

		if self.walkX then
			local v5 = math.sqrt((localPlayer.x - self.walkX) ^ 2 + (localPlayer.y - self.walkY) ^ 2)

			if v5 < 60 then
				self.walked += v5
			end
		end

		local x = localPlayer.x
		local y = localPlayer.y
		self.walkX = x
		self.walkY = y
	end

	local v5 = self.matchView.cardWindow ~= nil

	if self.phone and self.current and not self.cardless then
		local visible = not (self.matchView.hud:isBannerUp() or v5)

		if self.card.root.Visible ~= visible then
			self.card.root.Visible = visible
		end
	elseif not (self.phone or self.cardless) then
		local visible = not (self.matchView.hud.bunkerButton.root.Visible or v5)
		local v6 = self.column

		if not v6 then
			v6 = if self.current then self.card.root else nil
		end

		if v6 and v6.Visible ~= visible then
			v6.Visible = visible
		end
	end

	if self.actionPulse then
		self.actionPulse.Scale = math.max(0, (math.sin(self.time * 4))) * 0.05 + 1
	end

	self.checkTimer -= p

	if self.checkTimer > 0 then
		return
	end

	self.checkTimer = 0.5

	if self:dashTime() and self.full and not self.matchView.me.downed and self:enemyNear() then
		self.dashCue = true
	end

	if self.nudge then
		local v6

		if not self.matchView.me.downed then
			v6 = self:nudgeCandidate()
		end

		local slot

		if v6 then
			slot = v6[5].slot
		end

		if slot ~= self.nudgeAffordSlot then
			self.nudgeAffordSlot = slot
			local nudgeAffordAt

			if slot then
				nudgeAffordAt = self.time
			end

			self.nudgeAffordAt = nudgeAffordAt
		end
	end

	if self.current then
		local v6 = self.time >= self.hideAt

		if not (v6 or self.event) then
			local v7 = self.rescue and self.current == "move"
			v6 = true

			for _, v8 in self:candidates() do
				if v7 and v8[1] == "shoot" then
					v6 = true
					break
				elseif self:sameCandidate(v8) then
					v6 = false

					if not v7 then
						break
					end
				end
			end
		end

		if v6 then
			self:hide()
		end
	else
		for _, v6 in self:candidates() do
			if (v6[2] or v6[5]) and self:ready(v6[1]) then
				self:show(v6[1], v6[4], v6[2], v6[3], nil, v6[5])
				return
			end
		end
	end
end

return Hints