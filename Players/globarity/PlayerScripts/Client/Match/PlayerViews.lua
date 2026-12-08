local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GunFeel = require(ReplicatedStorage.Shared.GunFeel)
local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local EmoteMoves = require(script.Parent.Parent.Lobby.EmoteMoves)
local GunMotion = require(script.Parent.Parent.Pixel.GunMotion)
local Recoil = require(script.Parent.Parent.Pixel.Recoil)
local Pool = require(script.Parent.Parent.Util.Pool)
local LowEnd = require(script.Parent.Parent.LowEnd)
local SnapLerp = require(script.Parent.Parent.Util.SnapLerp)
local ChatBubbles = require(script.Parent.Parent.ChatBubbles)
local PetFollow = require(script.Parent.Parent.PetFollow)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local SheetWarm = require(script.Parent.Parent.Pixel.SheetWarm)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)

local v = {
	SnowballLob = { "fx_pet_snowball", "fx_pet_frost_hit" },
	IceLane = { "fx_pet_ice_lane", "fx_pet_slide_spray" },
	FrostBark = { "fx_pet_frost_bark", "fx_pet_frost_hit" },
	BlizzardRoar = { "fx_pet_blizzard", "fx_pet_frost_hit" },
	FrostBreath = { "fx_pet_frost_breath", "fx_pet_frost_hit" }
}

local function warmPetSkill(pet: string?)
	local v2 = pet and Pets.byId[pet]
	local v3 = v2 and v2.skill and v[v2.skill.id]

	if not v3 then
		return
	end

	local success, result = pcall(Sprites.shared)

	if not (success and result) then
		return
	end

	for _, v4 in v3 do
		local v5 = result:get(v4)

		if v5 and v5.sheet then
			SheetWarm.keep(v5.sheet)
		end
	end
end
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local PartsCharacter = require(script.Parent.Parent.PartsCharacter)
local Style = require(script.Parent.Parent.UI.Style)

local color = Color3.fromRGB(255, 150, 150)
local color2 = Color3.fromRGB(150, 150, 165)
local color3 = Color3.fromRGB(110, 104, 150)
local color4 = Color3.fromRGB(255, 196, 196)

local udim = UDim.new(0, 2)

local vector2 = Vector2.new(58, 24)

local color5 = Color3.fromRGB(255, 255, 255)

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()
local function meSetting(attributeName: string) -- 1 equivalent call inferred from this helper
	if isStudio then
		return (workspace:GetAttribute(attributeName))
	end

	return nil
end

local hp = Style.color.hp
local color6 = Color3.fromRGB(244, 204, 62)
local hpLow = Style.color.hpLow
local color7 = Color3.fromRGB(255, 168, 150)

local color8 = Color3.fromRGB(255, 232, 196)

local color9 = Color3.fromRGB(30, 35, 48)
local v2 = { 0.25, 0.5, 0.75 }
local v3 = { Color3.fromRGB(26, 30, 40), Color3.fromRGB(24, 28, 38), Color3.fromRGB(22, 25, 34) }
local color10 = Color3.new(0, 0, 0)
local color11 = Color3.new(1, 1, 1)
local color12 = Color3.fromRGB(240, 244, 255)

local color13 = Color3.fromRGB(255, 214, 96)
local vector2_2 = Vector2.new(78, 100)

local v4 = {
	jab = 0.13,
	hook = 0.16,
	upper = 0.22,
	spin = 0.3,
	ki = 0.24
}

local function strikeCurve(p: number): number -- 1 equivalent call inferred from this helper
	if p < 0.15 then
		return -0.35
	end

	return if p < 0.72 then 1 else 0
end

local _ = { near = 30, far = 48 }
local comboWindow = Gear.ComboStrike and Gear.ComboStrike.comboWindow or 1.2
local v5 = { spin = 0.12, ki = 0.15, upper = 0.15 }

local v6 = {
	jab = {
		{ -1, 0 },
		{ 2, 0 }
	},
	hook = {
		{ -1, 0 },
		{ 1, 0 }
	},
	upper = {
		{ 0, 0 },
		{ 1, 0 }
	},
	ki = {
		{ -2, 0 },
		{ 2, 0 }
	}
}

local v7 = nil
local v8 = false
local RunService2 = game:GetService("RunService")

if RunService2:IsStudio() then
	local function readPose()
		local brawlPose = workspace:GetAttribute("BrawlPose")

		if typeof(brawlPose) ~= "string" or brawlPose == "" then
			brawlPose = nil
		end

		v7 = brawlPose
		v8 = workspace:GetAttribute("BrawlPlainLook") == true
	end

	local brawlPose = workspace:GetAttribute("BrawlPose")

	if typeof(brawlPose) == "string" and brawlPose ~= "" then
		v7 = brawlPose
	else
		v7 = nil
	end

	v8 = workspace:GetAttribute("BrawlPlainLook") == true

	workspace:GetAttributeChangedSignal("BrawlPose"):Connect(readPose)
	workspace:GetAttributeChangedSignal("BrawlPlainLook"):Connect(readPose)
end

local v9 = {
	squat = {
		{ -2, 0 },
		{ 3, 0 }
	},
	tuck = {
		{ -1, -3 },
		{ 2, -4 }
	}
}

local v10 = { 5, -7 }

local PlayerViews = {}
PlayerViews.__index = PlayerViews

local function petDepth(p: number)
	return math.floor(p / 4) + 1000
end

function PlayerViews.dashPose(p: number, flag: boolean?)
	local time = Player.dash.time

	if p < 0 or time + 0.12 <= p then
		return nil
	end

	local v11 = p < time
	return {
		walk = 0.2,
		emote = {
			lean = v11 and 2 or 1,
			body = v11 and 1 or 0,
			near = flag and 40 or 120,
			far = flag and 150 or nil
		}
	}
end

function PlayerViews.dashAim(p: number)
	return (math.rad(p >= 0 and 30 or 150))
end

function PlayerViews.new(matchView)
	local object = setmetatable({}, PlayerViews)
	object.matchView = matchView
	object.layer = matchView.view.layers.Players
	local character

	if matchView.pixel then
		character = matchView.pixel.Character
	else
		character = PartsCharacter
	end

	object.Character = character
	object.views = {}

	object.bubbles = ChatBubbles.new(object.layer)
	ChatBubbles.setHandler(function(p: number, p2: string)
		if not object.layer.Parent then
			return
		end

		for k, view in object.views do
			if view.userId == p then
				object.bubbles:show(k, p2)
				break
			end
		end
	end)
	return object
end

local function createBar(layer, p: number, p2: number, hp2: Color3, unit: number?)
	local v11 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = 0,
		BackgroundColor3 = 0,
		BorderSizePixel = 0,
		ZIndex = 1000000,
		Visible = false,
		Parent = 0
	}
	local size

	if unit then
		size = UDim2.fromScale(math.round(p / unit) * unit, 3 * unit)
	else
		size = UDim2.fromOffset(p, p2)
	end

	v11.Size = size

	v11.BackgroundColor3 = Style.color.inset

	v11.Parent = layer
	local v12

	if not unit then
		v12 = Create("UICorner", { CornerRadius = udim })
	end

	local parent = Create("Frame", v11, {
		v12,
		Create("UIStroke", {
			Color = Style.color.panelEdge,
			Thickness = unit or 1,
			Transparency = unit and 0 or 0.2
		})
	})

	local v13 = {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = hp2,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = parent
	}
	local v14

	if not unit then
		v14 = Create("UICorner", { CornerRadius = udim })
	end

	local fill = Create("Frame", v13, { v14 })

	if not unit then
		return parent, fill
	end

	local cells = math.round(p / unit)
	local function row(parent2, p3: number, backgroundColor: Color3, value: number?)
		return Create("Frame", {
			Name = "Row" .. p3,
			Position = UDim2.fromScale(0, (p3 - 1) / 3),
			Size = UDim2.fromScale(1, 1 / 3),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = value or 1,
			Parent = parent2
		})
	end

	row(parent, 1, color9)
	local trail = Create("Frame", {
		Name = "Trail",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = color8,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = parent
	})

	row(trail, 3, color8:Lerp(color10, 0.18), 2)
	local v15 = {
		fill = fill,
		trail = trail,
		cells = cells,
		top = row(fill, 1, hp2, 3),
		bottom = row(fill, 3, hp2, 3),
		ticks = {}
	}

	for k, v16 in v2 do
		local parent2 = Create("Frame", {
			Name = "Tick",
			Position = UDim2.fromScale(math.round(v16 * cells) / cells, 0),
			Size = UDim2.fromScale(1 / cells, 1),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = parent
		})

		v15.ticks[k] = {
			at = math.round(v16 * cells),
			rows = { row(parent2, 1, v3[1], 4), row(parent2, 2, v3[2], 4), row(parent2, 3, v3[3], 4) }
		}
	end

	return parent, fill, v15
end

PlayerViews.createBar = createBar

function PlayerViews:createView(data)
	local isLocal = data.slot == self.matchView.slot
	local character = self.Character.new(self.layer, data.look, 76)

	if character.setGround then
		local layers = self.matchView.view.layers
		local marks = layers.Marks
		local v11

		if self.matchView.night then
			v11 = layers.Night
		end

		character:setGround(marks, v11)
	end

	character:setWeapon("pistol")
	character.root.Visible = false
	local view = {
		slot = data.slot,
		userId = data.userId,
		name = data.name,
		isLocal = isLocal,
		character = character,
		ready = false,
		x = 0,
		y = 0,
		fromX = 0,
		fromY = 0,
		toX = 0,
		toY = 0,
		t = 1,
		aim = 0,
		hp = 0,
		maxHp = 1,
		downed = false,
		walkPhase = 0,
		hurtTimer = 0,
		hurtFaceTimer = 0,
		kick = 0,
		kickRate = 10,
		kickHeavy = 1,
		kickHand = "R",
		kickNext = 0,
		kickNextHand = "R",
		kickGesture = nil,
		kickNextGesture = nil,
		shotAt = nil,
		kickFresh = false,
		lift = 0,
		mech = false,
		hidden = false,
		gun = nil,
		firing = false,
		dashPoseAt = nil,
		dashFacing = 1
	}

	local bar, hpFill, hpPixel = createBar(
		self.layer,
		44,
		6,
		Style.color.hp,
		self.matchView.pixel and self.matchView.pixel.unit
	)
	view.hpBar = bar
	view.hpFill = hpFill
	view.hpPixel = hpPixel

	local new = PetFollow.new
	local layer = self.layer
	local v11

	if self.matchView.pixel then
		v11 = character.sprites
	end

	view.pet = new(layer, v11)
	view.pet:setPet(data.pet, data.petGrade, data.petPlain)
	warmPetSkill(data.pet)

	if isLocal then
		return view
	end

	view.nameLabel = Create("TextLabel", {
		AutoLocalize = false,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(160, 18),
		BackgroundTransparency = 1,
		FontFace = Style.font.heavy,
		Text = data.name,
		TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.4,
		ZIndex = 1000000,
		Visible = false,
		Parent = self.layer
	})

	local nameLabel = view.nameLabel
	view.classIcon = Kit.snapIcon(Kit.icon("classSurvivor", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0.5, -2, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		ZIndex = 1000000,
		Parent = nameLabel
	}))

	for _, propertyName in { "TextBounds", "AbsoluteSize" } do
		nameLabel:GetPropertyChangedSignal(propertyName):Connect(function()
			self:placeClassIcon(view)
		end)
	end

	self:setClassIcon(view, data.class)

	return view
end

function PlayerViews:setClassIcon(state, value: string?)
	if not state.classIcon then
		return
	end

	local v11 = Classes[value or "Survivor"] or Classes.Survivor

	if state.classShown ~= v11.emblem then
		state.classShown = v11.emblem
		Kit.setIcon(state.classIcon, v11.emblem)
	end

	self:placeClassIcon(state)
end

function PlayerViews:placeClassIcon(p)
	local classIcon = p.classIcon
	local nameLabel = p.nameLabel

	if not (classIcon and nameLabel) then
		return
	end

	local x = nameLabel.AbsoluteSize.X
	local v11

	if x > 0 then
		v11 = nameLabel.TextBounds.X * nameLabel.Size.X.Offset / x
	else
		v11 = nameLabel.TextBounds.X
	end

	local v12 = -v11 / 2 - 2 - 7
	classIcon.Position = UDim2.new(0.5, math.round(v12), 0.5, 0)
end

function PlayerViews:destroyView(data)
	data.character:destroy()
	data.pet:destroy()
	data.hpBar:Destroy()

	if data.aura then
		data.aura:Destroy()
	end

	if data.shield then
		data.shield:Destroy()
	end

	if data.nameLabel then
		data.nameLabel:Destroy()
	end

	self.bubbles:remove(data.slot)
end

function PlayerViews:setRoster(items)
	local slotSet = {}

	for _, item in items do
		slotSet[item.slot] = true
		local view = self.views[item.slot]

		if view then
			view.name = item.name

			if view.nameLabel then
				view.nameLabel.Text = item.name
			end

			self:setClassIcon(view, item.class)
			view.character:setLook(item.look)
			view.pet:setPet(item.pet, item.petGrade, item.petPlain)
			warmPetSkill(item.pet)
		else
			self.views[item.slot] = self:createView(item)
		end
	end

	for k, view in self.views do
		if slotSet[k] then
			continue
		end

		self:destroyView(view)
		self.views[k] = nil
	end
end

local function heldWeapon(gun: number)
	local item = Guns.list[gun]

	if item and (item.hold or item.gesture) then
		return { icon = item.icon, hold = item.hold }, false
	end

	if item and item.dual == true then
		return { icon = item.icon }, true
	end

	return "pistol", false
end

PlayerViews.heldWeapon = heldWeapon

function PlayerViews.apply(p, p2: number, serverX: number, serverY: number, aim: number, hp2: number, p3: number, p4: number, gun: number)
	local view = p.views[p2]

	if not view then
		return
	end

	if gun ~= view.gun then
		view.gun = gun
		GunMotion.reset(view, view.character)
		view.character:setWeapon(heldWeapon(gun))
	end

	local downed = bit32.band(p4, Snapshot.PlayerFlag.Downed) ~= 0

	if view.ready and hp2 < view.hp then
		view.hurtTimer = 0.15
		view.hurtFaceTimer = 0.45
		p.matchView.effects:damageNumber(view.x, view.y + 14 - 76, view.hp - hp2, color4, "-")
	end

	if view.ready then
		if not view.isLocal then
			SnapLerp.target(view, serverX, serverY, p.matchView.serverTime)
		end
	else
		view.x = serverX
		view.y = serverY
		SnapLerp.place(view, serverX, serverY)
		local serverTime = p.matchView.serverTime
		view.serverX = serverX
		view.serverY = serverY
		view.serverT = serverTime
		view.ready = true
		view.character.root.Visible = true
	end

	view.aim = aim
	view.firing = bit32.band(p4, Snapshot.PlayerFlag.Firing) ~= 0
	local maxHp = math.max(1, p3)
	view.hp = hp2
	view.maxHp = maxHp
	view.downed = downed

	view.ninjaHidden = bit32.band(p4, Snapshot.PlayerFlag.Hidden) ~= 0
	local sheltered2 = bit32.band(p4, Snapshot.PlayerFlag.Sheltered) ~= 0

	if sheltered2 ~= view.sheltered then
		local sheltered = view.sheltered == true
		view.sheltered = sheltered2

		if sheltered2 then
			view.x = serverX
			view.y = serverY
			SnapLerp.place(view, serverX, serverY)
		elseif sheltered and view.isLocal then
			view.mePop = true
		end
	end
end

function PlayerViews:update(p: number, p2: number)
	local localPlayer = self.matchView.localPlayer

	self.frameCount = (self.frameCount or 0) + 1
	local deep = LowEnd.deep()

	for _, view in self.views do
		if not view.ready then
			continue
		end

		local v11, v12, angle2, moving

		if view.isLocal then
			v11 = localPlayer.x
			v12 = localPlayer.y
			angle2 = localPlayer.aim
			moving = localPlayer.moving
		else
			v11, v12 = SnapLerp.step(view, p)
			local dash = view.dash

			if dash then
				local v13 = math.clamp((p2 - dash.start) / dash.duration, 0, 1)
				v11 = dash.fromX + (dash.toX - dash.fromX) * v13
				v12 = dash.fromY + (dash.toY - dash.fromY) * v13

				if v13 >= 1 then
					view.dash = nil
					SnapLerp.place(view, v11, v12)
				end
			end

			angle2 = view.aim
			local v13 = v11 - view.x
			local v14 = v12 - view.y
			local v15 = math.sqrt(v13 * v13 + v14 * v14)
			moving = p * 25 < v15
		end

		view.x = v11
		view.y = v12
		view.walkPhase = (not moving or view.downed) and 0 or (view.walkPhase + p * 12) % 6.283185307179586

		view.hurtTimer = math.max(0, view.hurtTimer - p)
		view.hurtFaceTimer = math.max(0, view.hurtFaceTimer - p)

		local character = view.character
		local downed = view.downed

		local raidViews = self.matchView.raidViews
		view.boarded = raidViews ~= nil and raidViews.isBoarded ~= nil and raidViews:isBoarded(view.slot)
		local sheltered = view.sheltered or view.mech or view.boarded or self.matchView.ninja:isCutting(view.slot)

		if sheltered ~= view.hidden then
			view.hidden = sheltered

			if sheltered then
				Pool.hide(character.root)
			else
				character.position = nil
				Pool.show(character.root)
			end
		end

		local v13 = downed and 0 or view.lift
		local v14

		if view.dashPoseAt then
			v14 = PlayerViews.dashPose(p2 - view.dashPoseAt)

			if not v14 then
				view.dashPoseAt = nil
			end

			local v15

			if view.isLocal then
				v15 = localPlayer.firing
			else
				v15 = view.firing
			end

			if v15 or downed or sheltered or not self.matchView.pixel then
				v14 = nil
			end
		end

		if v14 then
			character:setFacing(view.dashFacing)
		elseif not downed then
			character:setFacing(math.cos(angle2) >= 0 and 1 or -1)
		end

		if view.isLocal and v8 and not view.devPlain then
			view.devPlain = true
			character:setLook(Looks.DEFAULT)
		end

		if view.isLocal and v7 then
			local kind, v15 = string.match(v7, "^(%a+):([%d%.]+)$")

			if kind and v4[kind] then
				view.brawl = {
					kind = kind,
					angle = angle2,
					start = p2 - v4[kind] * math.min(0.999, tonumber(v15) or 0),
					hold = 1
				}
			end
		end

		local brawl = view.brawl
		local v15 = 0
		local v16 = 0
		local lean = 0
		local flag = false
		local v17 = nil
		local v18 = 0
		local near = nil
		local far = nil
		local feetOverride = nil

		if brawl then
			local v19 = p2 - brawl.start
			local length = brawl.length or v4[brawl.kind] or 0.2
			local v20

			if view.isLocal then
				v20 = localPlayer.firing
			else
				v20 = view.firing
			end

			if downed or sheltered or length <= v19 and (v20 or v14 or length + (brawl.hold or 0) <= v19) then
				view.brawl = nil
			elseif length <= v19 then
				far = 48
				near = 30
			else
				local v21 = v19 / length
				local v22 = strikeCurve(v21) -- inferred equivalent call
				local v23 = v21 < 0.15
				local v24 = v21 < 0.72
				local v25 = math.cos(brawl.angle)
				local v26 = math.sin(brawl.angle)
				local v27

				if math.cos(brawl.angle) >= 0 then
					v27 = brawl.angle
				else
					local angle = brawl.angle
					v27 = 3.141592653589793 - angle
				end

				local v28 = math.clamp(math.deg((math.atan2(math.sin(v27), (math.cos(v27))))), -80, 80)

				near = 30
				far = 48

				if not v23 then
					feetOverride = v6[brawl.kind]
				end

				if brawl.kind == "jab" then
					v15 = v25 * 10 * v22
					v16 = v26 * 10 * v22
					lean = v23 and -1 or 2

					if v23 then
						far = 73
					else
						far = if v24 then v28 else 48
					end
				elseif brawl.kind == "hook" then
					v15 = (v25 * 0.4 + v26 * 0.9) * 9 * v22
					v16 = (v26 * 0.4 - v25 * 0.9) * 9 * v22
					lean = v23 and -1 or 3

					if v23 then
						near = 165
					elseif v21 < 0.3 then
						near = 70
					else
						near = if v24 then -10 else 30
					end
				elseif brawl.kind == "upper" then
					v15 = v25 * 14 * v22
					v16 = v26 * 14 * v22
					lean = v23 and -1 or 2

					if not v23 and v24 then
						v13 += 5
					end

					if v23 then
						far = 110
						near = 120
					elseif v24 then
						near = v28 + 6
						far = v28
					end
				elseif brawl.kind == "spin" then
					character:setFacing(math.floor(v19 / 0.04) % 2 == 0 and 1 or -1)

					feetOverride = {
						v10,
						{ 0, 0 }
					}
					v13 += v24 and not v23 and 4 or 0
					far = 165
					lean = -1
					near = -10
				elseif brawl.kind == "stomp" then
					local fire = brawl.fire or 0.8

					local v29 = fire * 0.15
					local v30 = fire * 0.5
					local v31 = fire * 0.6875
					lean = 0

					if v19 < v29 then
						v16 = math.min(1, v19 / v29 * 2) * 7

						feetOverride = v9.squat
						far = 110
						lean = -1
						near = 120
					elseif v19 < v30 then
						local v32 = (v19 - v29) / (v30 - v29)
						v18 = 300 * (1 - (1 - v32) * (1 - v32))

						feetOverride = v9.tuck
						far = -65
						near = -55
					elseif v19 < v31 then
						v17 = math.min(3, (math.floor((v19 - v30) / (v31 - v30) * 4))) * 90

						feetOverride = v9.tuck
						far = 30
						v18 = 300
						near = 40
					elseif v19 < fire then
						local v32 = (v19 - v31) / math.max(0.01, fire - v31)
						v18 = 300 * (1 - v32 * v32)
						far = 60
						lean = 2
						near = 50
					else
						feetOverride = v9.squat
						far = 90
						lean = 2
						v16 = 7
						near = 80
					end
				elseif brawl.kind == "ki" then
					flag = true
					lean = v23 and -1 or 2
					v15 = v25 * 6 * v22
					v16 = v26 * 6 * v22

					if v23 then
						far = 110
						near = 120
					else
						near = v28 + 4
						far = v28
					end
				end
			end
		end

		if character.setGunHidden then
			character:setGunHidden(far ~= nil)
		end

		local v19 = v13 + v18

		if character.setSpin then
			local v20

			if v17 then
				v20 = v17 * (character.facing or 1)
			end

			character:setSpin(v20, 14)
		end

		if view.isLocal then
			self.matchView.cameraLift = v18 * 0.5
		end

		local v20

		if v14 then
			v20 = v14
		elseif view.walkPhase == 0 then
			v20 = self.Character.idlePose(p2)
		else
			v20 = self.Character.walkPose(view.walkPhase)
		end

		if far then
			v20 = table.clone(v20)
			v20.emote = {
				lean = lean,
				body = lean > 0 and 1 or 0,
				near = near,
				far = far
			}
			v20.feetOverride = feetOverride
		end

		local v21 = view.hurtFaceTimer > 0

		if v21 and not downed then
			v20.head = (v20.head or 0) - 8
			v20.leftArm = (v20.leftArm or 0) + 14
		end

		character:setFace((downed or v21) and "face_hurt" or nil)
		local v22

		if downed then
			v22 = color2
		elseif view.hurtTimer > 0 then
			v22 = color
		elseif view.ninjaHidden then
			v22 = color3
		end

		character:setTint(v22)

		if view.kickFresh then
			view.kickFresh = false
		else
			view.kick *= math.exp(-view.kickRate * p)
		end

		local v23 = not (view.kick > 0.3) and 0 or view.kick

		local viewFrame = Recoil.viewFrame(view)

		if v14 then
			angle2 = PlayerViews.dashAim(view.dashFacing)
			v23 = 0
			viewFrame = nil
		elseif flag then
			angle2 = PlayerViews.dashAim(character.facing)
			v23 = 0
			viewFrame = nil
		end

		view.poseDt = (view.poseDt or 0) + p

		if not deep or view.isLocal or not view.posed or (self.frameCount + view.slot) % 2 ~= 1 then
			GunMotion.apply(view, character, os.clock(), view.poseDt)
			view.poseDt = 0
			character:setPoseAim(v20, angle2, v23, view.kickHeavy, view.kickHand, view.kickGesture, viewFrame)
			view.posed = true
		end

		if character.setFlash then
			local v24 = (view.flashUntil or 0) - p2

			if v24 > 0 and not (downed or sheltered) then
				character:setFlash(0.5 + 0.5 * (1 - v24 / view.flashTime))
				view.flashing = true
			elseif view.flashing then
				character:setFlash(1)
				view.flashing = false
			end
		end

		local v24 = not (downed or sheltered or self.matchView.over)

		if character.setHaloLive then
			character:setHaloLive(v24)
		end

		if character.stepAura then
			character:stepAura(p, 0.5, view.isLocal and v24 and 3 or 0, v11, v12 + 14, moving and (view.lift or 0) <= 0)
		end

		if view.kickNext > 0 then
			view.kick = math.max(view.kick, view.kickNext)
			view.kickHand = view.kickNextHand
			view.kickGesture = view.kickNextGesture
			view.kickNext = 0
			view.kickFresh = true
		end

		local emotePending = view.emotePending

		if emotePending and emotePending.at <= p2 then
			view.emotePending = nil
			self:startEmote(view, emotePending.id, true)
		end

		if view.emote and view.emote.cheer and not downed and not sheltered and self.matchView.pixel then
			local _, v25 = EmoteMoves.pixelPose(view.emote, p2, false)
			v19 += v25
		end

		local v25

		if downed then
			v25 = v11 + 34 * character.facing
		else
			v25 = v11 + v15
		end

		local v26 = v12 + v16 + 14 - v19
		local v27 = v12 + 14 + 4 - v19
		local v28

		if self.matchView.pixel then
			local sprites = character.sprites
			local snapped = sprites:snap(v12)
			v26 = snapped + sprites:snap(v26 - v12)
			v28 = sprites:snap(v11)
			v27 = snapped + sprites:snap(v27 - v12)
		else
			v28 = v11
		end

		character:setLift(v19)

		if not sheltered then
			character:setPosition(UDim2.fromScale(v25, v26))
		end

		character:setDepth(math.floor(v12 / 4) + 1000)
		local emote = view.emote

		if emote then
			local advance = EmoteMoves.advance
			local v29

			if emote.cheer then
				v29 = p * 2
			else
				v29 = p
			end

			advance(emote, v29)

			if EmoteMoves.finished(emote) or downed or sheltered or self.matchView.over then
				self:stopEmote(view)
			elseif self:isOnScreen(v11, v12) then
				EmoteMoves.emit(emote, self.matchView.effects, v25, v26, character.facing, view.isLocal)
			else
				EmoteMoves.skip(emote)
			end
		end

		view.pet:update(p, p2, {
			x = v11,
			y = v12,
			moving = moving,
			facing = character.facing,
			mode = (sheltered or view.ninjaHidden or view.petAwayUntil and self.matchView.time < view.petAwayUntil) and "hidden" or downed and "wait" or "follow",
			feet = 14
		}, petDepth)

		if downed or sheltered then
			Pool.hide(view.hpBar)
		else
			Pool.show(view.hpBar)
			view.hpBar.Position = UDim2.fromScale(v28, v27)
		end

		if view.shieldStripUntil and view.shieldStripUntil <= p2 then
			view.shieldShare = 0
			view.shieldStripUntil = nil
		end

		local v29 = math.clamp(view.hp / view.maxHp, 0, 1)

		local v30 = math.min(view.shieldShare or 0, 1)

		if view.hpPixel then
			self:updatePixelBar(view, v29, p, p2, v29)
		else
			view.hpFill.Size = UDim2.fromScale(v29, 1)
			local hpFill = view.hpFill
			local backgroundColor

			if v29 < 0.3 then
				backgroundColor = Style.color.hpLow
			else
				backgroundColor = Style.color.hp
			end

			hpFill.BackgroundColor3 = backgroundColor
		end

		if v30 > 0 or view.shieldCell then
			local shieldCell = self:shieldCell(view)
			local visible

			if v30 > 0.001 then
				visible = not downed
			else
				visible = false
			end

			if shieldCell.Visible ~= visible then
				shieldCell.Visible = visible
			end

			if visible then
				local v31 = v29 + v30 > 1

				if v31 then
					v29 = 1 - v30
				end

				if view.hpPixel then
					local cells = view.hpPixel.cells
					local v32 = math.max(1, (math.round(v30 * cells)))
					local v41

					if v31 then
						v41 = cells - v32
					else
						v41 = view.hpPixel.filled or math.round(v29 * cells)
					end

					local v42 = math.min(v32, cells - v41)
					v29 = v41 / cells
					v30 = v42 / cells
				end

				shieldCell.Position = UDim2.fromScale(v29, 0)
				shieldCell.Size = UDim2.fromScale(v30, 1)
				local shieldFaded

				if (not view.shieldEndAt and 1e999 or view.shieldEndAt - p2) < 1 then
					shieldFaded = math.floor(p2 * 8) % 2 == 1
				else
					shieldFaded = false
				end

				if view.shieldFaded ~= shieldFaded then
					view.shieldFaded = shieldFaded
					local backgroundTransparency = shieldFaded and 0.75 or 0
					shieldCell.BackgroundTransparency = backgroundTransparency

					for _, frame in shieldCell:GetChildren() do
						if frame:IsA("Frame") then
							frame.BackgroundTransparency = backgroundTransparency
						end
					end
				end
			end
		end

		local v31

		if view.buffUntil == nil or not (p2 < view.buffUntil) then
			v31 = false
		else
			v31 = not (downed or sheltered)
		end

		if v31 and self.matchView.pixel then
			local unit = self.matchView.pixel.unit

			if not view.aura then
				view.aura = PixelUi.ellipse(
					self.matchView.view.layers.Aura,
					math.round(vector2.X / unit),
					math.round(vector2.Y / unit),
					view.buffColor,
					view.buffColor,
					unit
				)

				view.aura.AnchorPoint = Vector2.new(0.5, 0.5)
				view.auraColor = nil
			end

			local auraEdge = math.round(((math.sin(p2 * 6) * 0.5 + 0.5) * 0.3 + 0.1) * 10) / 10

			if view.auraColor ~= view.buffColor or view.auraEdge ~= auraEdge then
				view.auraColor = view.buffColor
				view.auraEdge = auraEdge

				for _, child in view.aura:GetChildren() do
					PixelUi.paintRun(child, view.buffColor, child.Name == "Fill" and 0.75 or auraEdge)
				end
			end

			view.aura.Position = UDim2.fromScale(
				math.round(v11 / unit) * unit,
				math.round((v12 + 14 - 2) / unit) * unit
			)
		elseif v31 then
			if not view.aura then
				view.aura = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(vector2.X, vector2.Y),
					BackgroundTransparency = 0.75,
					BorderSizePixel = 0,
					Parent = self.matchView.view.layers.Aura
				}, { Create("UICorner", { CornerRadius = Style.radius.round }), Create("UIStroke", {
						Thickness = 3
					}) })
			end

			local v32 = math.sin(p2 * 6) * 0.5 + 0.5
			view.aura.BackgroundColor3 = view.buffColor
			view.aura.UIStroke.Color = view.buffColor
			view.aura.UIStroke.Transparency = v32 * 0.3 + 0.1
			view.aura.Size = UDim2.fromOffset(vector2.X * (0.08 * v32 + 1), vector2.Y * (0.08 * v32 + 1))
			view.aura.Position = UDim2.fromScale(v11, v12 + 14 - 2)
		end

		if view.isLocal and character.setOutline then
			local v32 = meSetting("MeHighlight") -- inferred equivalent call
			local v40 = v32 == nil or v32

			if view.mePop then
				view.mePop = nil

				if not downed then
					view.mePopUntil = p2 + 1.5
					view.meGlow = 1
					self.matchView.effects:puff(v11, v12 - 18, 22, color5, 0.3)
				end
			end

			local v41 = false

			if v40 == "always" or p2 < (view.mePopUntil or 0) then
				v41 = true
			elseif v40 == true and not (downed or sheltered) then
				if (view.crowdCheckAt or 0) <= p2 then
					view.crowdCheckAt = p2 + 0.25
					local countNear = self.matchView.enemies:countNear(v11, v12, 170)
					local crowded

					if view.crowded then
						crowded = countNear >= 6
					else
						crowded = countNear >= 12
					end

					view.crowded = crowded
				end

				v41 = view.crowded == true
			end

			if downed or sheltered then
				v41 = false
			end

			local meGlow = view.meGlow or 0
			local meGlow2

			if v41 then
				meGlow2 = math.min(1, meGlow + p / 0.25)
			else
				meGlow2 = math.max(0, meGlow - p / 1.2)
			end

			view.meGlow = meGlow2

			if meGlow2 > 0 then
				local v43 = 1 - meGlow2 * (0.85 + (math.sin(p2 * 3) * 0.5 + 0.5) * 0.15)
				character:setOutline(color5, math.round(v43 * 20) / 20, 1)

				if not view.flashing and character.setFlash then
					character:setFlash(1 - 0.19999999999999996 * meGlow2)
					view.meBright = true
				end

				view.outlined = true
			elseif view.outlined then
				character:setOutline(nil)

				if view.meBright and not view.flashing and character.setFlash then
					character:setFlash(1)
				end

				view.meBright = false
				view.outlined = false
			end

			local v43 = meGlow2 >= 0.5
			local root = character.root

			if v43 then
				local effects = self.matchView.view.layers.Effects

				if root.Parent ~= effects then
					root.Parent = effects
				end

				character:setDepth(4900)
			elseif root.Parent ~= self.layer then
				root.Parent = self.layer
			end
		end

		if view.aura then
			if v31 then
				Pool.show(view.aura)
			else
				Pool.hide(view.aura)
			end
		end

		local v32 = not view.shieldUntil and 0 or view.shieldUntil - p2
		local v40

		if v32 > 0 then
			v40 = not (downed or sheltered)
		else
			v40 = false
		end

		if v40 and not view.shield then
			view.shield = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = color13,
				BackgroundTransparency = 0.8,
				BorderSizePixel = 0,
				Parent = self.matchView.view.layers.Effects
			}, {
				Create("UICorner", { CornerRadius = Style.radius.round }),
				Create("UIStroke", { Color = color13, Thickness = 3 })
			})
		end

		if view.shield then
			if v40 then
				Pool.show(view.shield)
				view.shield.Visible = v32 > 1 or math.floor(p2 * 8) % 2 == 0
			else
				Pool.hide(view.shield)
			end

			if v40 then
				local v41 = math.sin(p2 * 5) * 0.5 + 0.5
				view.shield.Size = UDim2.fromOffset(vector2_2.X * (0.05 * v41 + 1), vector2_2.Y * (0.05 * v41 + 1))
				view.shield.Position = UDim2.fromScale(v11, v12 + 14 - 38 - v19)
				view.shield.UIStroke.Transparency = v41 * 0.3 + 0.1
			end
		end

		local v41

		if downed then
			v41 = v12 - 38
		elseif view.mech then
			v41 = v12 + 14 - (self.matchView.pixel and 185 or 158) - v19
		else
			local v42 = v12 + 14 - 76 - 4 - v19
			local v43

			if self.matchView.pixel then
				local nameLift = Looks.nameLift
				local look = character.look
				local v44

				if character.haloLive == true then
					v44 = character.haloSprite ~= nil
				else
					v44 = false
				end

				v43 = nameLift(look, v44) * self.matchView.pixel.unit
			else
				v43 = 0
			end

			v41 = v42 - v43
		end

		self.bubbles:place(view.slot, v11, v41 - (view.nameLabel and 20 or 2), not (view.sheltered or view.boarded))

		local nameLabel = view.nameLabel

		if not nameLabel then
			continue
		end

		if view.sheltered or view.boarded then
			Pool.hide(nameLabel)
		else
			Pool.show(nameLabel)
			nameLabel.Position = UDim2.fromScale(v11, v41)
		end

		local text

		if downed then
			text = `{view.name} (Down)`
		else
			text = view.name
		end

		nameLabel.Text = text
		local textColor

		if downed then
			textColor = Style.color.deny
		else
			textColor = Style.color.text
		end

		nameLabel.TextColor3 = textColor
	end

	self.bubbles:update(p)
end

function PlayerViews:updatePixelBar(state, hpShown: number, p: number, p2: number, p3: number?)
	local hpPixel = state.hpPixel
	local cells = hpPixel.cells
	local v11 = not (hpShown > 0) and 0 or math.max(1, (math.round(hpShown * cells)))

	local hpShown2 = state.hpShown or hpShown

	if hpShown < hpShown2 then
		state.hpTrail = math.max(state.hpTrail or 0, hpShown2)
		state.hpTrailDelay = 0.25
	end

	state.hpShown = hpShown
	local hpTrail = state.hpTrail or 0

	if hpShown < hpTrail then
		if (state.hpTrailDelay or 0) > 0 then
			state.hpTrailDelay -= p
		else
			hpTrail = math.max(hpShown, hpTrail - p * 1.8)
		end
	else
		hpTrail = hpShown
	end

	state.hpTrail = hpTrail
	local trailCells = math.max(v11, (math.round(hpTrail * cells)))
	local v12 = p3 or hpShown
	local v13

	if v12 >= 0.5 then
		v13 = hp
	elseif v12 >= 0.3 then
		v13 = color6
	elseif math.floor(p2 / 0.3) % 2 == 1 then
		v13 = color7
	else
		v13 = hpLow
	end

	if v11 ~= hpPixel.filled then
		hpPixel.filled = v11
		hpPixel.fill.Size = UDim2.fromScale(v11 / cells, 1)
	end

	if trailCells ~= hpPixel.trailCells then
		hpPixel.trailCells = trailCells
		hpPixel.trail.Size = UDim2.fromScale(trailCells / cells, 1)
	end

	if v13 ~= hpPixel.color or v11 ~= hpPixel.tickFilled then
		local v14 = v13 ~= hpPixel.color
		hpPixel.color = v13
		hpPixel.tickFilled = v11

		if v14 then
			hpPixel.fill.BackgroundColor3 = v13
			hpPixel.top.BackgroundColor3 = v13:Lerp(color11, 0.5)
			hpPixel.bottom.BackgroundColor3 = v13:Lerp(color10, 0.28)
		end

		local lerped = v13:Lerp(color10, 0.38)
		local lerped2 = v13:Lerp(color10, 0.45)

		for _, tick in hpPixel.ticks do
			local v15 = tick.at < v11
			local row = tick.rows[1]
			local backgroundColor = if v15 then lerped else v3[1]
			row.BackgroundColor3 = backgroundColor
			local row2 = tick.rows[2]
			local backgroundColor2 = if v15 then lerped else v3[2]
			row2.BackgroundColor3 = backgroundColor2
			local row3 = tick.rows[3]
			local backgroundColor3 = if v15 then lerped2 else v3[3]
			row3.BackgroundColor3 = backgroundColor3
		end
	end
end

function PlayerViews:playEmote(p: number, id: string, p2: number?, flag: boolean?)
	local view = self.views[p]

	if not view or not view.ready or view.downed then
		return
	end

	if p2 and p2 > 0 then
		local v11 = not flag and 0 or (p - 1) % 4 * 0.12
		view.emotePending = {
			id = id,
			at = self.matchView.time + p2 + v11
		}
	else
		self:startEmote(view, id, flag)
	end
end

function PlayerViews:startEmote(state, p: string, flag: boolean?)
	if state.downed then
		return
	end

	local look = state.character.look
	local emote = EmoteMoves.start(p, look and look.face)

	if not emote then
		return
	end

	emote.cheer = flag == true
	state.emote = emote
	local character = state.character
	local v11

	if self.matchView.pixel then
		v11 = emote.pixelExpression
	else
		v11 = emote.expression
	end

	character:setExpression(v11)
end

function PlayerViews:stopEmote(p)
	p.emote = nil
	p.character:setExpression(nil)
end

function PlayerViews:isOnScreen(p: number, p2: number): boolean
	local view = self.matchView.view
	local visibleSize, v11 = view:getVisibleSize()
	return math.abs(p - view.cameraX) <= visibleSize / 2 + 80 and math.abs(p2 - view.cameraY) <= v11 / 2 + 80
end

function PlayerViews.setBuff(p, p2: number, buffColor: Color3, buffUntil: number)
	local view = p.views[p2]

	if view then
		view.buffColor = buffColor
		view.buffUntil = buffUntil
	end
end

function PlayerViews.setShieldStrip(p, p2: number, p3: number, value: number?, _: Color3?, p4: number?)
	local view = p.views[p2]

	if not view then
		return
	end

	local v11 = math.clamp(tonumber(p3) or 0, 0, 1)
	local v12 = v11 > 0.001
	view.shieldShare = not v12 and 0 or v11
	view.shieldStripUntil = v12 and (value or 1e999) or nil
	local shieldEndAt

	if v12 then
		shieldEndAt = p4 or value
	end

	view.shieldEndAt = shieldEndAt
end

function PlayerViews:shieldCell(state)
	if state.shieldCell then
		return state.shieldCell
	end

	local v11 = Create("Frame", {
		Name = "ShieldCell",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = color12,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
		Parent = state.hpBar
	})

	if state.hpPixel then
		for k, backgroundColor in { color12:Lerp(color11, 0.6), color12, color12:Lerp(color10, 0.22) } do
			Create("Frame", {
				Position = UDim2.fromScale(0, (k - 1) / 3),
				Size = UDim2.fromScale(1, 1 / 3),
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = v11
			})
		end
	end

	state.shieldCell = v11
	return v11
end

function PlayerViews.setShield(p, p2: number, shieldUntil: number)
	local view = p.views[p2]

	if view then
		view.shieldUntil = shieldUntil
	end
end

function PlayerViews.startDash(p, p2: number, toX: number, toY: number, duration: number, start: number)
	local view = p.views[p2]

	if view and view.ready and not view.isLocal then
		view.dash = {
			fromX = view.x,
			fromY = view.y,
			toX = toX,
			toY = toY,
			start = start,
			duration = duration
		}
	end
end

function PlayerViews.setDashPose(p, p2: number, dashPoseAt: number, p3: number)
	local view = p.views[p2]

	if view then
		view.dashPoseAt = dashPoseAt
		view.dashFacing = p3 > 1 and 1 or p3 < -1 and -1 or view.character.facing or 1
	end
end

function PlayerViews.setDashFlash(p, p2: number, flashUntil: number, p3: number)
	local view = p.views[p2]

	if view then
		view.flashUntil = flashUntil
		view.flashTime = math.max(p3, 0.01)
	end
end

function PlayerViews.kick(p, p2: number, p3: number, value: number?, p4: string?, kickNextGesture: string?)
	local view = p.views[p2]

	if not view then
		return
	end

	local v11 = value or 0.6
	view.kickNext = math.max(view.kickNext, p3)
	view.kickNextHand = p4 or view.kickNextHand == "R" and "L" or "R"
	view.kickNextGesture = kickNextGesture
	Recoil.record(view, p3, v11, kickNextGesture)
	local v12

	if kickNextGesture == nil then
		v12 = p.matchView:juice()
	end

	if v12 then
		v12:light(p2, v11, view.shotHeavy == true, view.aim)
	end

	local gunOfSlot = p.matchView:gunOfSlot(p2)

	if gunOfSlot then
		GunMotion.shot(view, GunFeel.of(gunOfSlot), os.clock())
	end

	view.kickRate = math.clamp(1.5 / v11, 10, 30)
	view.kickHeavy = math.clamp((v11 - 0.1) / 0.3, 0, 1)
end

function PlayerViews.brawlMove(p, p2: number, kind: string, angle: number, start: number, value: number?)
	local view = p.views[p2]

	if kind == "stomp" then
		if view then
			local fire = value or 0.7
			view.brawl = {
				kind = "stomp",
				angle = angle,
				start = start,
				hold = 0,
				fire = fire,
				length = fire + 0.2
			}
		end
	elseif view then
		local v11

		if kind == "jab" or kind == "hook" then
			v11 = comboWindow - (v4[kind] or 0)
		else
			v11 = v5[kind] or 0
		end

		view.brawl = { kind = kind, angle = angle, start = start, hold = math.max(0, v11) }
	end
end

function PlayerViews.petHop(p, p2: number?)
	for k, view in p.views do
		if p2 == nil or k == p2 then
			view.pet:hop()
		end
	end
end

function PlayerViews.getView(p, p2: number)
	return p.views[p2]
end

function PlayerViews.getLook(p, p2: number)
	local view = p.views[p2]
	return view and view.character.look
end

function PlayerViews.getName(p, p2: number)
	local view = p.views[p2]
	return if view then view.name else "?"
end

return PlayerViews