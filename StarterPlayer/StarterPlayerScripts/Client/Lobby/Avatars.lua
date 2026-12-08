local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Leaderboards = require(ReplicatedStorage.Shared.Defs.Leaderboards)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Pool = require(script.Parent.Parent.Util.Pool)
local ChatBubbles = require(script.Parent.Parent.ChatBubbles)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local Style = require(script.Parent.Parent.UI.Style)
local CharacterArt = require(script.Parent.Parent.CharacterArt)
local EmoteMoves = require(script.Parent.EmoteMoves)
local PlayerViews = require(script.Parent.Parent.Match.PlayerViews)
local PetFollow = require(script.Parent.Parent.PetFollow)
local GunMotion = require(script.Parent.Parent.Pixel.GunMotion)
local Recoil = require(script.Parent.Parent.Pixel.Recoil)

local v = 12 * Player.lobbyMoveSpeed / Player.baseStats.moveSpeed

local color = Color3.fromRGB(18, 15, 28)

local udim = UDim2.fromScale(Pool.PARKED, Pool.PARKED)

local Avatars = {}
Avatars.__index = Avatars

local function petDepth(p: number)
	return math.floor(p / 4) + 1000
end

local function pixelTruckSeats(pixel)
	if not pixel then
		return nil
	end

	local result = {}
	local campTruck = pixel:get("camp_Truck")
	local seats = campTruck and campTruck.points and campTruck.points.seats

	if seats then
		for _, v2 in Plaza.props do
			if v2.kind ~= "Truck" then
				continue
			end

			local gridX = pixel:gridX(v2.x)
			local gridY = pixel:gridY(v2.y)

			for k, seat in Plaza.zones[v2.zone].seats do
				local seat2 = seats[k]

				if not seat2 then
					continue
				end

				local v3, v4 = pixel:at("camp_Truck", seat2[1], seat2[2])
				table.insert(result, {
					x = seat.x,
					y = seat.y,
					feetX = gridX + v3,
					feetY = gridY + v4
				})
			end
		end
	end

	return if #result > 0 then result else nil
end

function Avatars.new(lobbyView)
	local object = setmetatable({}, Avatars)
	object.lobbyView = lobbyView
	object.layer = lobbyView.view.layers.Players
	object.views = {}

	object.pixel = CharacterArt.pixel()
	object.Character = CharacterArt.class(object.pixel)
	object.truckSeats = pixelTruckSeats(lobbyView.plaza and lobbyView.plaza.pixel)
	object.auraViews = {}
	object.auraCandidates = {}

	object.bubbles = ChatBubbles.new(object.layer)
	ChatBubbles.setHandler(function(p: number, p2: string)
		object:onChat(p, p2)
	end)
	return object
end

function Avatars:onChat(p: number, p2: string)
	if not self.layer.Parent then
		return
	end

	for k, view in self.views do
		if view.userId == p then
			self.bubbles:show(k, p2)
			break
		end
	end
end

function Avatars:createView(data)
	local v2 = data.slot == self.lobbyView.slot
	local character = self.Character.new(self.layer, data.look, 76)

	if character.setGround then
		character:setGround(self.lobbyView.view.layers.Marks)
	end

	local view = {
		slot = data.slot,
		userId = data.userId,
		isLocal = v2,
		character = character,
		ready = v2,
		x = 0,
		y = 0,
		fromX = 0,
		fromY = 0,
		toX = 0,
		toY = 0,
		t = 1,
		facing = 1,
		moving = false,
		seated = false,
		walkPhase = 0
	}

	local new = PetFollow.new
	local layer = self.layer
	local v3

	if self.pixel then
		v3 = character.sprites
	end

	view.pet = new(layer, v3)
	view.pet:setPet(data.pet, data.petGrade, data.petPlain)
	character.root.Visible = v2

	view.nameLabel = Create("Frame", {
		Name = v2 and "MyNameTag" or "NameTag",
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 1000000,
		Visible = v2,
		Parent = self.layer
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	view.vip = Kit.snapIcon(Kit.icon("vip", {
		Size = UDim2.fromOffset(28, 26),
		LayoutOrder = 1,
		ZIndex = 1000000,
		Visible = false,
		Parent = view.nameLabel
	}))

	local v4 = {
		AutoLocalize = false,
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Style.font.heavy,
		Text = data.name,
		TextSize = 14,
		TextColor3 = 0,
		LayoutOrder = 2,
		ZIndex = 1000000,
		Parent = 0
	}
	local textColor

	if v2 then
		textColor = Style.color.selected
	else
		textColor = Style.color.text
	end

	v4.TextColor3 = textColor

	v4.Parent = view.nameLabel
	Create("TextLabel", v4, { Create("UIStroke", {
			Color = color,
			Thickness = 28 / 19
		}) })

	view.medal = Kit.snapIcon(Kit.icon("medalGold", {
		Size = UDim2.fromOffset(19, 19),
		LayoutOrder = 3,
		ZIndex = 1000000,
		Visible = false,
		Parent = view.nameLabel
	}))

	view.badge = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 1000000,
		Visible = v2,
		Parent = self.layer
	}, { Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder
		}) })

	view.emblem = Kit.snapIcon(Kit.icon("classSurvivor", {
		Size = UDim2.fromOffset(28, 28),
		LayoutOrder = 1,
		ZIndex = 1000000,
		Parent = view.badge
	}))

	view.trophy = Kit.snapIcon(Kit.icon("trophy", {
		Size = UDim2.fromOffset(22, 25),
		LayoutOrder = 2,
		ZIndex = 1000000,
		Parent = view.badge
	}))

	view.wave = Create("TextLabel", {
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = Style.font.display,
		TextSize = 16,
		TextColor3 = Style.color.text,
		LayoutOrder = 3,
		ZIndex = 1000000,
		Parent = view.badge
	}, { Create("UIStroke", {
			Color = color,
			Thickness = 28 / 19
		}) })

	self:setBadge(view, data)
	return view
end

local color2 = Color3.fromRGB(255, 150, 140)

function Avatars:setBadge(data, data2)
	local v2 = Classes[data2.class or "Survivor"] or Classes.Survivor
	Kit.setIcon(data.emblem, v2.emblem)
	data.vip.Visible = data2.vip == true
	local v3

	if data2.medal then
		v3 = Leaderboards.medalById[data2.medal]
	end

	data.medal.Visible = v3 ~= nil

	if v3 then
		Kit.setIcon(data.medal, v3.icon)
	end

	local v4

	if data2.nameHard == true then
		v4 = (data2.hardWave or 0) > 0
	else
		v4 = false
	end

	local v5

	if v4 then
		v5 = data2.hardWave
	else
		v5 = data2.bestWave or 0
	end

	Kit.setTrophy(data.trophy, v4)
	data.trophy.Visible = v5 > 0
	data.wave.Visible = v5 > 0
	data.wave.Text = tostring(v5)
	local wave = data.wave
	local textColor = if v4 then color2 else Style.color.text
	wave.TextColor3 = textColor
end

function Avatars:setRoster(items)
	local slotSet = {}

	for _, item in items do
		slotSet[item.slot] = true
		local view = self.views[item.slot]

		if view then
			view.character:setLook(item.look)
			self:setBadge(view, item)
			view.pet:setPet(item.pet, item.petGrade, item.petPlain)
		else
			self.views[item.slot] = self:createView(item)
		end
	end

	for k, view in self.views do
		if slotSet[k] then
			continue
		end

		if view.seated and view.ready and not view.isLocal then
			self.lobbyView.plaza:boardPassenger(view.character.root)
		end

		view.character:destroy()
		view.pet:destroy()
		view.nameLabel:Destroy()
		view.badge:Destroy()
		self.bubbles:remove(k)
		self.views[k] = nil
	end
end

function Avatars.board(p, items, p2: number)
	for _, item in items do
		local view = p.views[item]

		if view then
			view.boardAt = os.clock() + p2
		end
	end
end

function Avatars.unboard(p, p2: number)
	local view = p.views[p2]

	if view then
		view.boardAt = nil
	end
end

function Avatars.apply(p, p2: number, p3: number, p4: number, p5: number)
	local view = p.views[p2]

	if not view or view.isLocal then
		return
	end

	if view.ready then
		local x = view.x
		local y = view.y
		view.fromX = x
		view.fromY = y
	else
		view.x = p3
		view.y = p4
		view.fromX = p3
		view.fromY = p4
		view.ready = true
		view.character.root.Visible = true
		view.nameLabel.Visible = true
		view.badge.Visible = true
	end

	view.toX = p3
	view.toY = p4
	view.t = 0
	view.facing = bit32.band(p5, Snapshot.LobbyFlag.FacingRight) == 0 and -1 or 1
	view.moving = bit32.band(p5, Snapshot.LobbyFlag.Moving) ~= 0
	view.firing = bit32.band(p5, Snapshot.LobbyFlag.Firing) ~= 0
	view.inHeli = bit32.band(p5, Snapshot.LobbyFlag.Hidden) ~= 0
	local seated = bit32.band(p5, Snapshot.LobbyFlag.Seated) ~= 0

	if seated ~= view.seated then
		view.seated = seated
		view.x = p3
		view.y = p4
		view.fromX = p3
		view.fromY = p4
	end
end

function Avatars.setDashPose(p, p2: number, dashPoseAt: number, p3: number)
	local view = p.views[p2]

	if view then
		view.dashPoseAt = dashPoseAt
		view.dashFacing = p3 > 1 and 1 or p3 < -1 and -1 or view.facing
	end
end

function Avatars:playEmote(p: number, p2: string)
	local view = self.views[p]

	if not view or not view.ready or view.armedGun then
		return
	end

	local emote = EmoteMoves.start(p2, view.character.look.face)

	if not emote then
		return
	end

	self:stopEmote(view)
	view.emote = emote
	view.emoteSeated = view.seated
	view.pet:hop()
	local character = view.character
	local v2

	if self.pixel then
		v2 = emote.pixelExpression
	else
		v2 = emote.expression
	end

	character:setExpression(v2)
end

function Avatars:stopEmote(state)
	if not state.emote then
		return
	end

	state.emote = nil
	local character = state.character
	character:setExpression(nil)
	character:setTilt(0)
	character:setLift(0)
	state.drawnX = nil
	state.poseAt = nil
end

function Avatars:setArmed(p: number, armedGun: number?, value: number?)
	local view = self.views[p]

	if not view then
		return
	end

	if value then
		view.aimTo = value

		if not view.armedGun or view.isLocal then
			view.aim = value
		end
	end

	if armedGun == view.armedGun then
		return
	end

	GunMotion.reset(view, view.character)
	view.armedGun = armedGun
	view.poseAt = nil

	if not armedGun then
		view.character:setWeapon(nil)

		return
	end

	self:stopEmote(view)
	view.aim = view.aim or value or 0
	view.kick = 0
	view.kickNext = 0
	view.kickRate = 10
	view.kickHeavy = 1
	view.kickHand = "R"
	view.kickNextHand = "R"
	view.shotAt = nil
	view.character:setWeapon(PlayerViews.heldWeapon(armedGun))
end

function Avatars.kick(p, p2: number, p3: number, value: number?, p4: string?, kickNextGesture: string?)
	local view = p.views[p2]

	if not (view and view.armedGun) then
		return
	end

	local v2 = value or 0.6
	view.kickNext = math.max(view.kickNext, p3)
	view.kickNextHand = p4 or view.kickNextHand == "R" and "L" or "R"
	view.kickNextGesture = kickNextGesture
	Recoil.record(view, p3, v2, kickNextGesture)
	local item = Guns.list[view.armedGun]

	if item then
		GunMotion.shot(view, GunFeel.of(item), os.clock())
	end

	view.kickRate = math.clamp(1.5 / v2, 10, 30)
	view.kickHeavy = math.clamp((v2 - 0.1) / 0.3, 0, 1)
end

function Avatars:pickAuras(p: number, p2: number, p3: number, p4: number)
	local auraViews = self.auraViews
	local auraCandidates = self.auraCandidates
	table.clear(auraViews)
	table.clear(auraCandidates)

	for _, view in self.views do
		if not (view.ready and (view.character.auraEffect or view.character.trailEffect) and math.abs(view.x - p) <= p3 + (view.character.haloSprite and 110 or 0)) then
			continue
		end

		if not (math.abs(view.y - p2) <= p4 + (view.character.haloSprite and 110 or 0)) then
			continue
		end

		table.insert(auraCandidates, view)
	end

	if #auraCandidates > 12 then
		table.sort(auraCandidates, function(a, b): boolean
			return (a.x - p) ^ 2 + (a.y - p2) ^ 2 < (b.x - p) ^ 2 + (b.y - p2) ^ 2
		end)
	end

	for i = 1, math.min(#auraCandidates, 12) do
		auraViews[auraCandidates[i]] = true
	end
end

function Avatars:truckSeatAt(p: number, p2: number)
	local v2 = 24
	local v3 = nil

	for _, truckSeat in self.truckSeats do
		local v4 = math.max(math.abs(truckSeat.x - p), (math.abs(truckSeat.y - p2)))

		if not (v4 < v2) then
			continue
		end

		v3 = truckSeat
		v2 = v4
	end

	return v3
end

function Avatars:update(p: number, p2: number, data)
	local view = self.lobbyView.view
	local visibleSize, v2 = view:getVisibleSize()
	local v3 = visibleSize / 2 + 160
	local v4 = v2 / 2 + 160
	local cameraX = view.cameraX
	local cameraY = view.cameraY

	if self.pixel then
		self:pickAuras(cameraX, cameraY, visibleSize / 2, v2 / 2)
	end

	for _, view2 in self.views do
		if not view2.ready then
			continue
		end

		if view2.isLocal then
			local x = data.x
			local y = data.y
			view2.x = x
			view2.y = y
			local facing = data.facing
			local moving = data.moving
			view2.facing = facing
			view2.moving = moving
			view2.seated = data.seated == true
			view2.inHeli = data.heli == true
		else
			view2.t = math.min(1, view2.t + p / 0.13)
			view2.x = view2.fromX + (view2.toX - view2.fromX) * view2.t
			view2.y = view2.fromY + (view2.toY - view2.fromY) * view2.t
		end

		local emote = view2.emote

		if emote then
			EmoteMoves.advance(emote, p)

			if EmoteMoves.finished(emote) or view2.seated ~= view2.emoteSeated or view2.moving and emote.age > 0.25 then
				self:stopEmote(view2)
				emote = nil
			end
		end

		view2.walkPhase = (not view2.moving or emote) and 0 or (view2.walkPhase + v * p) % 6.283185307179586

		local drawnNameX = view2.x
		local v5 = view2.y + 14 + (view2.seated and 6 or 0)
		local v6 = view2.y
		local v7

		if view2.seated and self.truckSeats then
			v7 = self:truckSeatAt(view2.x, view2.y)
		end

		if v7 then
			drawnNameX = v7.feetX
			v5 = v7.feetY
			v6 = v7.feetY - 14
		end

		local drawnName = v5 - (self.Character.height or 76) - 4

		if self.pixel then
			drawnName -= Looks.nameLift(view2.character.look, true) * view2.character.sprites.unit
		end

		local v8 = view2.inHeli

		if not v8 then
			if view2.boardAt == nil then
				v8 = false
			else
				v8 = os.clock() >= view2.boardAt
			end
		end

		if v8 or v3 < math.abs(view2.x - cameraX) or v4 < math.abs(view2.y - cameraY) then
			view2.poseAt = nil

			if not view2.parked then
				view2.parked = true
				view2.drawnX = nil
				view2.character:setPosition(udim)
				view2.nameLabel.Position = udim
				view2.badge.Position = udim
				self.bubbles:place(view2.slot, Pool.PARKED, Pool.PARKED)
				view2.pet:park()
			end

			if view2.character.releaseBake then
				view2.character:releaseBake()
				view2.character:clearAura()
			end

			if emote then
				EmoteMoves.skip(emote)
			end
		else
			view2.parked = false
			local character = view2.character
			local v9

			if view2.armedGun == nil then
				v9 = false
			else
				v9 = not view2.seated
			end

			if v9 then
				if not view2.isLocal and view2.aimTo then
					local v10 = (view2.aimTo - view2.aim + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
					view2.aim += v10 * math.min(1, p * 18)
				end

				view2.facing = math.cos(view2.aim) >= 0 and 1 or -1
			end

			character:setFacing(view2.facing)
			local v10 = 0
			local v11 = 0
			local v12

			if view2.dashPoseAt then
				v12 = PlayerViews.dashPose(p2 - view2.dashPoseAt, not v9)

				if not v12 then
					view2.dashPoseAt = nil
				end

				local range = self.lobbyView.range
				local v13

				if v9 then
					if view2.isLocal then
						v13 = not (range == nil) and range.firing
					else
						v13 = view2.firing
					end
				else
					v13 = v9
				end

				if v13 or view2.seated or not self.pixel then
					v12 = nil
				end
			end

			if v12 then
				view2.poseAt = nil
				character:setFacing(view2.dashFacing)

				if v9 then
					character:setPoseAim(v12, PlayerViews.dashAim(view2.dashFacing), 0)
				else
					character:setPose(v12)
				end
			elseif emote then
				view2.poseAt = nil
				local v13, v14

				if self.pixel then
					v13, v10, v11 = EmoteMoves.pixelPose(emote, p2, view2.seated)
					v14 = 0
				else
					local v15

					if view2.seated then
						v15 = self.Character.sitPose(p2)
					else
						v15 = self.Character.idlePose(p2)
					end

					v13, v10, v14, v11 = EmoteMoves.pose(emote, v15, view2.seated)
				end

				character:setPose(v13)
				character:setTilt(v14)
				character:setLift(v10)

				EmoteMoves.emit(emote, self.lobbyView.effects, drawnNameX, v5, view2.facing, view2.isLocal)
			elseif v9 then
				view2.poseAt = nil
				local v13

				if view2.walkPhase == 0 then
					v13 = self.Character.idlePose(p2)
				else
					v13 = self.Character.walkPose(view2.walkPhase)
				end

				if view2.kickFresh then
					view2.kickFresh = false
				else
					view2.kick *= math.exp(-view2.kickRate * p)
				end

				local v14 = not (view2.kick > 0.3) and 0 or view2.kick
				GunMotion.apply(view2, character, os.clock(), p)
				character:setPoseAim(
					v13,
					view2.aim,
					v14,
					view2.kickHeavy,
					view2.kickHand,
					view2.kickGesture,
					Recoil.viewFrame(view2)
				)

				if view2.kickNext > 0 then
					view2.kick = math.max(view2.kick, view2.kickNext)
					view2.kickHand = view2.kickNextHand
					view2.kickGesture = view2.kickNextGesture
					view2.kickNext = 0
					view2.kickFresh = true
				end
			elseif view2.walkPhase == 0 then
				if not view2.poseAt or p2 - view2.poseAt >= 1 / 15 then
					local poseAt

					if view2.poseAt then
						poseAt = p2
					else
						poseAt = p2 - math.random() * (1 / 15)
					end

					view2.poseAt = poseAt
					local v13

					if view2.seated then
						v13 = self.Character.sitPose(p2)
					else
						v13 = self.Character.idlePose(p2)
					end

					character:setPose(v13)
				end
			else
				view2.poseAt = nil
				character:setPose(self.Character.walkPose(view2.walkPhase))
			end

			character:setSeated(view2.seated)

			if character.stepAura then
				character:stepAura(
					p,
					1,
					self.auraViews[view2] and 4 or 0,
					drawnNameX,
					v5,
					view2.moving and not view2.seated
				)
			end

			local drawnX = drawnNameX + v11 * view2.facing
			local drawnY = v5 - v10

			if self.pixel and not v7 then
				local sprites = character.sprites
				local snapped = sprites:snap(view2.y)
				drawnY = snapped + sprites:snap(drawnY - view2.y)

				drawnNameX = sprites:snap(drawnNameX)
				drawnName = snapped + sprites:snap(drawnName - view2.y)
			end

			local bodyKick = character.bodyKick

			if
				view2.drawnX ~= drawnX
				or view2.drawnY ~= drawnY
				or view2.drawnNameX ~= drawnNameX
				or view2.drawnName ~= drawnName
				or view2.drawnKick ~= bodyKick
			then
				view2.drawnX = drawnX
				view2.drawnY = drawnY
				view2.drawnNameX = drawnNameX
				view2.drawnName = drawnName
				view2.drawnKick = bodyKick

				character:setPosition(UDim2.fromScale(drawnX, drawnY))
				character:setDepth(math.floor(v6 / 4) + 1000)
				view2.nameLabel.Position = UDim2.fromScale(drawnNameX, drawnName)
				view2.badge.Position = UDim2.fromScale(drawnNameX, drawnName - 22)
			end

			self.bubbles:place(view2.slot, drawnNameX, drawnName - 22 - 28 + 2, view2.character.root.Visible)

			view2.pet:update(p, p2, {
				x = view2.x,
				y = view2.y,
				moving = view2.moving,
				facing = view2.facing,
				mode = v7 and "hidden" or "follow",
				feet = 14
			}, petDepth)
		end
	end

	self.bubbles:update(p)
end

return Avatars