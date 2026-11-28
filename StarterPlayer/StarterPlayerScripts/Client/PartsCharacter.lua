local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterParts = require(ReplicatedStorage.Shared.Defs.CharacterParts)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Create = require(script.Parent.UI.Create)
local IconAtlas = require(script.Parent.UI.IconAtlas)

local atlasScale = CharacterParts.atlasScale
local color = Color3.new(1, 1, 1)
local pose2 = {}

local v = {
	sleeveR = { name = "weaponBack", bone = "handR", mirror = false },
	sleeveL = { name = "weaponL", bone = "handL", mirror = false }
}

local v2 = { weapon = true, weaponBack = true, weaponL = true }

local v3 = { "armL", "sleeveL", "hairOver" }

local v4 = { flipFast = 0.3, flipHeavy = 1.5, arm = 0.4, lean = 0.15 }
local v5 = { flipFast = 0.2, flipHeavy = 0.7, arm = 0.4, lean = 0.32 }
local v6 = { armL = "handL", armR = "handR" }

local v7 = {
	armL = "leftArm",
	armR = "rightArm",
	legL = "leftLeg",
	legR = "rightLeg",
	head = "head"
}
local v8 = { "face", "hair", "outfit", "boots", "hat" }

local v9 = { skin = "skinColor", iris = "eyeColor", accent = "hatColor" }

local random = Random.new()

local v10 = {}
local function kitPart(p: string) -- 3 equivalent calls inferred from this helper
	local v11 = v10[p]

	if not v11 then
		local part = CharacterParts.parts[p]
		v11 = {
			image = CharacterParts.atlases[part.atlas],
			rect = part.rect,
			pivot = part.pivot,
			scale = 1 / atlasScale
		}
		v10[p] = v11
	end

	return v11
end

local v11 = {}
local function iconWeapon(icon: string, hold)
	local v12 = v11[icon]

	if v12 then
		return v12
	end

	local icon2 = IconAtlas.icons[icon]

	if not icon2 then
		return nil
	end

	v12 = {
		part = `icon:{icon}`,
		tilt = hold.tilt or 0,
		support = hold.support and {
			(hold.support[1] - hold.grip[1]) * hold.scale,
			(hold.support[2] - hold.grip[2]) * hold.scale
		} or nil,
		data = {
			image = IconAtlas.atlases[icon2.atlas],
			rect = icon2.rect,
			pivot = hold.grip,
			scale = hold.scale
		}
	}

	v11[icon] = v12

	return v12
end

local PartsCharacter = {}
PartsCharacter.__index = PartsCharacter

local function multiply(color2: Color3, tint: Color3?) -- 2 equivalent calls inferred from this helper
	if tint then
		return Color3.new(color2.R * tint.R, color2.G * tint.G, color2.B * tint.B)
	end

	return color2
end

local function localAim(p: number, p2: number)
	if p2 ~= 1 then
		p = 3.141592653589793 - p
	end

	return (math.atan2(math.sin(p), (math.cos(p))))
end

function PartsCharacter.new(parent, p, p2: number)
	local object = setmetatable({}, PartsCharacter)
	object.look = table.clone(p)
	object.facing = 1
	object.faceOverride = nil
	object.tint = nil
	object.pose = pose2
	object.aimAngle = 0
	object.kick = 0
	object.kickHeavy = 1
	object.kickHand = nil
	object.kickArm = nil
	object.kickFlip = 0
	object.weapon = nil
	object.dual = false
	object.twoHanded = false
	object.reach = 1
	object.lying = false
	object.blinking = false
	object.blinkUntil = 0
	object.nextBlink = os.clock() + random:NextNumber(2.2, 5)
	object.world = {}

	for _, bone in CharacterParts.bones do
		object.world[bone.name] = { x = 0, y = 0, angle = 0 }
	end

	object.root = Create("Frame", {
		Name = "PartsCharacter",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = parent
	})

	object.uiScale = Create("UIScale", {
		Scale = p2 / CharacterParts.height,
		Parent = object.root
	})

	object.shadow = Create("Frame", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(470, 120),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = object.root
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.72, 0.68),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0
		}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	})

	object.slots = {}
	local count = 0
	local function addSlot(def)
		count += 1
		object.slots[def.name] = {
			def = def,
			frame = Create("Frame", {
				Name = def.name,
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				ZIndex = count * 4,
				Parent = object.root
			}),
			label = nil,
			part = nil,
			tinted = false,
			overlays = {}
		}
	end

	for _, slot in CharacterParts.slots do
		addSlot(slot)

		if v[slot.name] then
			addSlot(v[slot.name])
		end
	end

	for _, v12 in v3 do
		local slot = object.slots[v12]

		if not slot then
			continue
		end

		count += 1
		slot.frame.ZIndex = count * 4
	end

	object:refreshParts()
	object:setPose(nil)
	return object
end

function PartsCharacter:wantedParts()
	local result = {}
	local result2 = {}
	local function add(p: string?)
		local v12 = p and CharacterParts.items[p]

		local v13 = not v12 and p and (Looks.HAIRS[p] or Looks.PIXEL_ITEMS[p])

		if v13 then
			local oldHair = v13.oldHair or v13.oldItem

			if oldHair then
				v12 = CharacterParts.items[oldHair]
			else
				v12 = nil
			end
		end

		if not v12 then
			return
		end

		for k, piece in v12.pieces do
			result[k] = piece
			result2[k] = v12.tint == true
		end

		if self.blinking and v12.blink then
			for k, v14 in v12.blink do
				result[k] = v14
			end
		end
	end
	add("Base")

	for _, v12 in v8 do
		local v13

		if v12 == "face" and self.faceOverride then
			v13 = self.faceOverride
		else
			v13 = self.look[v12]
		end

		add(v13)
	end

	if self.expression then
		for k, v12 in self.expression do
			result[k] = v12
		end
	end

	if not self.weapon then
		return result, result2
	end

	if self.dual then
		result.weaponBack = self.weapon.part
		result.weaponL = self.weapon.part
		return result, result2
	elseif self.twoHanded then
		result.weaponL = self.weapon.part
		return result, result2
	else
		result.weapon = self.weapon.part
	end

	return result, result2
end

function PartsCharacter:partInfo(p: string)
	local weapon = self.weapon

	if weapon and weapon.data and p == weapon.part then
		return weapon.data
	end

	return kitPart(p) -- inferred equivalent call
end

function PartsCharacter:refreshParts()
	local wantedParts, v12 = self:wantedParts()

	for k, slot in self.slots do
		local wantedPart = wantedParts[k]

		if wantedPart ~= slot.part then
			slot.part = wantedPart

			if slot.label then
				slot.label:Destroy()
				slot.label = nil
			end

			for k2, overlay in slot.overlays do
				overlay.label:Destroy()
				slot.overlays[k2] = nil
			end

			if wantedPart then
				local partInfo = self:partInfo(wantedPart)
				slot.label = Create("ImageLabel", {
					Size = UDim2.fromOffset(partInfo.rect[3] * partInfo.scale, partInfo.rect[4] * partInfo.scale),
					BackgroundTransparency = 1,
					Image = partInfo.image,
					Visible = not (self.lying and v2[k]),
					Parent = slot.frame
				})

				self:layoutLabel(slot)

				self:layoutSlot(k, slot)
			end
		end

		slot.tinted = v12[k] == true

		if not slot.label then
			continue
		end

		self:refreshOverlays(slot)
		self:colorLabel(slot)
	end
end

function PartsCharacter:refreshOverlays(data)
	local v12 = data.part and CharacterParts.parts[data.part]

	for k, v13 in v9 do
		local part

		if v12 and self.look[v13] then
			part = v12[k] or nil
		end

		local overlay = data.overlays[k]

		if overlay and overlay.part ~= part then
			overlay.label:Destroy()
			data.overlays[k] = nil
			overlay = nil
		end

		if not part or overlay then
			continue
		end

		local v14 = kitPart(part) -- inferred equivalent call
		local v15 = {
			part = part,
			label = Create("ImageLabel", {
				Size = UDim2.fromOffset(v14.rect[3] * v14.scale, v14.rect[4] * v14.scale),
				BackgroundTransparency = 1,
				Image = v14.image,
				ZIndex = 2,
				Parent = data.frame
			})
		}

		data.overlays[k] = v15
		self:placeImage(v15.label, v14, data.def.mirror ~= (self.facing == -1), data.stretch)
	end
end

function PartsCharacter:placeImage(p, data, flag: boolean, value: number?)
	local v12 = data.rect[1]
	local v13 = data.rect[2]
	local v14 = data.rect[3]
	local v15 = data.rect[4]
	local v16 = data.pivot[1]
	local v17 = data.pivot[2]
	local scale = data.scale
	local v18 = value or 1
	p.Size = UDim2.fromOffset(v14 * scale, v15 * scale * v18)

	if flag then
		p.Position = UDim2.fromOffset(-(v14 - v16) * scale, -v17 * scale * v18)
		p.ImageRectOffset = Vector2.new(v12 + v14, v13)
		p.ImageRectSize = Vector2.new(-v14, v15)
	else
		p.Position = UDim2.fromOffset(-v16 * scale, -v17 * scale * v18)
		p.ImageRectOffset = Vector2.new(v12, v13)
		p.ImageRectSize = Vector2.new(v14, v15)
	end
end

function PartsCharacter:layoutLabel(data)
	local v12 = data.def.mirror ~= (self.facing == -1)
	self:placeImage(data.label, self:partInfo(data.part), v12, data.stretch)

	for _, overlay in data.overlays do
		self:placeImage(overlay.label, kitPart(overlay.part), v12, data.stretch) -- inferred equivalent call
	end
end

function PartsCharacter:colorLabel(data)
	local imageColor

	if data.tinted then
		imageColor = self.look.hairColor or color
	else
		imageColor = color
	end

	local label = data.label
	imageColor = multiply(imageColor, self.tint) -- inferred equivalent call
	label.ImageColor3 = imageColor

	for k, overlay in data.overlays do
		local label2 = overlay.label
		label2.ImageColor3 = multiply(self.look[v9[k]] or color, self.tint) -- inferred equivalent call
	end
end

function PartsCharacter:setLook(p)
	self.look = table.clone(p)
	self:refreshParts()
end

function PartsCharacter:setFace(faceOverride: string?)
	if faceOverride ~= self.faceOverride then
		self.faceOverride = faceOverride
		self:refreshParts()
	end
end

function PartsCharacter:setExpression(expression)
	if expression ~= self.expression then
		self.expression = expression
		self:refreshParts()
	end
end

function PartsCharacter:setTilt(tilt: number)
	if tilt == (self.tilt or 0) then
		return
	end

	self.tilt = tilt
	self:applyRotation()
end

function PartsCharacter:applyRotation()
	local v12 = (self.tilt or 0) * self.facing
	local root = self.root
	local rotation

	if self.lying then
		rotation = -90 * self.facing
	else
		rotation = v12
	end

	root.Rotation = rotation
	self.shadow.Rotation = self.lying and 0 or -v12
end

function PartsCharacter:setFacing(facing: number)
	if facing == self.facing then
		return
	end

	self.facing = facing

	for _, slot in self.slots do
		if slot.label then
			self:layoutLabel(slot)
		end
	end

	if self.tilt then
		self:applyRotation()
	end

	self:setPose(self.pose)
end

function PartsCharacter:setTint(tint: Color3?)
	if tint == self.tint then
		return
	end

	self.tint = tint

	for _, slot in self.slots do
		if slot.label then
			self:colorLabel(slot)
		end
	end
end

function PartsCharacter:gunArmAim()
	local aimAngle = self.aimAngle

	if self.facing ~= 1 then
		aimAngle = 3.141592653589793 - aimAngle
	end

	return (math.clamp(math.atan2(math.sin(aimAngle), (math.cos(aimAngle))), -0.7853981633974483, 1.9198621771937625))
end

function PartsCharacter:gunAim()
	local aimAngle = self.aimAngle

	if self.facing ~= 1 then
		aimAngle = 3.141592653589793 - aimAngle
	end

	return (math.clamp(math.atan2(math.sin(aimAngle), (math.cos(aimAngle))), -1.9198621771937625, 1.9198621771937625))
end

function PartsCharacter:solve()
	local pose = self.pose
	local world = self.world
	local kickArm, kickFlip, v12, v13, v14

	if self.weapon and self.kick > 0 then
		local v15 = if self.twoHanded then v5 else v4
		kickArm = (self.twoHanded or self.dual and self.kickHand == "L") and "armL" or "armR"
		kickFlip = self.kick * (v15.flipFast + (v15.flipHeavy - v15.flipFast) * self.kickHeavy)
		v12 = kickFlip * v15.arm
		v13 = self.kick * v15.lean
		v14 = self.kick * 5.5
	else
		kickFlip = 0
		v12 = 0
		v13 = 0
		v14 = 0
	end

	self.kickArm = kickArm
	self.kickFlip = kickFlip

	for _, bone in CharacterParts.bones do
		local rest = bone.rest or 0
		local v15 = pose[v7[bone.name]] or 0
		local v16

		if self.twoHanded then
			v16 = bone.name == "armL"
		else
			v16 = bone.name == "armR" or self.dual and bone.name == "armL"
		end

		if self.weapon and v16 then
			v15 = (math.deg((self:gunArmAim())) - 90 - rest) * 0.8

			if bone.name == kickArm then
				v15 -= v12
			end
		end

		local x = bone.x
		local y = bone.y

		if bone.name == "torso" then
			y += pose.bob or 0
			v15 -= v13
		end

		local angle = math.rad(rest + v15)
		local v17 = world[bone.name]
		local v18 = bone.parent and world[bone.parent]

		if v18 then
			local v19 = math.cos(v18.angle)
			local v20 = math.sin(v18.angle)
			v17.x = v18.x + x * v19 - y * v20
			v17.y = v18.y + x * v20 + y * v19
			v17.angle = v18.angle + angle
		else
			v17.x = x
			v17.y = y
			v17.angle = angle
		end
	end

	if kickArm then
		local gunAim = self:gunAim()
		local v15 = -math.cos(gunAim) * v14
		local v16 = -math.sin(gunAim) * v14
		local v17 = world[kickArm]
		local v18 = world[v6[kickArm]]
		v17.x += v15
		v17.y += v16
		v18.x += v15
		v18.y += v16
	end

	if self.twoHanded then
		self:reachSupport()
	end
end

local v12 = 286

for _, bone in CharacterParts.bones do
	if bone.name == "handR" then
		v12 = math.sqrt(bone.x * bone.x + bone.y * bone.y)
	end
end

function PartsCharacter:reachSupport()
	local world = self.world
	local handL = world.handL
	local support = self.weapon.support
	local v13 = self:gunAim() + math.rad(self.weapon.tilt - self.kickFlip)
	local v14 = math.cos(v13)
	local v15 = math.sin(v13)
	local v16 = handL.x + support[1] * v14 - support[2] * v15
	local v17 = handL.y + support[1] * v15 + support[2] * v14
	local armR = world.armR
	local v18 = v16 - armR.x
	local v19 = v17 - armR.y
	armR.angle = math.atan2(-v18, v19)
	self.reach = math.clamp(math.sqrt(v18 * v18 + v19 * v19) / v12, 0.8, 1.25)
	local handR = world.handR
	handR.x = armR.x - math.sin(armR.angle) * v12 * self.reach
	handR.y = armR.y + math.cos(armR.angle) * v12 * self.reach
	handR.angle = armR.angle
end

function PartsCharacter:layoutSlot(p: string, state)
	local facing = self.facing
	local v13 = self.world[state.def.bone]
	local x = v13.x
	local y = v13.y
	local v14 = math.deg(v13.angle)

	if v2[p] then
		local v15 = (not self.kickArm or state.def.bone ~= v6[self.kickArm]) and 0 or self.kickFlip

		v14 = math.deg((self:gunAim())) - v15 + (self.weapon and self.weapon.tilt or 0)
	end

	state.frame.Position = UDim2.fromOffset(x * facing, y)
	state.frame.Rotation = v14 * facing

	if state.def.bone == "armR" and state.label then
		local stretch = not self.twoHanded and 1 or self.reach

		if math.abs(stretch - (state.stretch or 1)) > 0.001 then
			state.stretch = stretch
			self:layoutLabel(state)
		end
	end
end

function PartsCharacter:layoutSlots()
	for k, slot in self.slots do
		if slot.label then
			self:layoutSlot(k, slot)
		end
	end
end

function PartsCharacter:updateBlink()
	local now = os.clock()

	if self.nextBlink <= now then
		self.blinkUntil = now + 0.12
		self.nextBlink = now + random:NextNumber(2.2, 5)
	end

	local blinking = now < self.blinkUntil

	if blinking ~= self.blinking then
		self.blinking = blinking
		self:refreshParts()
	end
end

function PartsCharacter:setPose(p)
	self.pose = p or pose2
	self:updateBlink()
	self:solve()
	self:layoutSlots()
end

function PartsCharacter:setWeapon(value, flag: boolean?)
	local weapon = nil

	if typeof(value) == "string" then
		weapon = CharacterParts.weapons[value]
	elseif typeof(value) == "table" then
		weapon = value.hold and iconWeapon(value.icon, value.hold) or CharacterParts.weapons.pistol
	end

	local dual

	if weapon == nil then
		dual = false
	else
		dual = flag == true
	end

	if weapon == self.weapon and dual == self.dual then
		return
	end

	self.weapon = weapon
	self.dual = dual
	self.twoHanded = weapon ~= nil and weapon.support ~= nil and not dual
	self.reach = 1
	self:refreshParts()
	self:setPose(self.pose)
end

function PartsCharacter:setAim(aimAngle: number)
	if aimAngle == self.aimAngle then
		return
	end

	self.aimAngle = aimAngle

	if self.weapon then
		self:setPose(self.pose)
	end
end

function PartsCharacter:setPoseAim(p, aimAngle: number, kick: number, value: number?, kickHand: string?)
	self.pose = p or pose2
	self.aimAngle = aimAngle
	self.kick = kick
	self.kickHeavy = value or 1
	self.kickHand = kickHand
	self:updateBlink()
	self:solve()
	self:layoutSlots()
end

function PartsCharacter.setPosition(p, position: UDim2)
	p.root.Position = position
end

function PartsCharacter:setLying(lying: boolean)
	if lying == self.lying then
		return
	end

	self.lying = lying
	self:applyRotation()
	self.shadow.Visible = not lying

	for k in v2 do
		local slot = self.slots[k]

		if slot and slot.label then
			slot.label.Visible = not lying
		end
	end
end

function PartsCharacter:setSeated(seated: boolean)
	if seated == (self.seated == true) then
		return
	end

	self.seated = seated
	self.shadow.Visible = not (seated or self.lying)
end

function PartsCharacter:setLift(lift: number)
	if lift == (self.lift or 0) then
		return
	end

	self.lift = lift
	local v13 = 1 - math.clamp(lift / 220, 0, 0.45)
	self.shadow.Position = UDim2.fromOffset(0, lift / self.uiScale.Scale)
	self.shadow.Size = UDim2.fromOffset(v13 * 470, v13 * 120)
end

function PartsCharacter:setDepth(p: number)
	if p ~= self.depth then
		self.depth = p
		self.root.ZIndex = p
	end
end

function PartsCharacter.destroy(p)
	p.root:Destroy()
end

function PartsCharacter.walkPose(p: number)
	local v13 = math.sin(p)
	return {
		leftLeg = v13 * 14,
		rightLeg = v13 * -14,
		leftArm = v13 * -10,
		rightArm = v13 * 10,
		head = v13 * 2,
		bob = math.abs(v13) * -12
	}
end

function PartsCharacter.idlePose(p: number)
	local v13 = math.sin(p * 2.4)
	return {
		leftArm = v13 * 2,
		rightArm = v13 * -2,
		head = v13 * 1.2,
		bob = (v13 + 1) * -5
	}
end

function PartsCharacter.sitPose(p: number)
	local idlePose = PartsCharacter.idlePose(p)
	local v13 = math.sin(p * 1.7)
	idlePose.leftLeg = v13 * 4 + -76
	idlePose.rightLeg = -86 - v13 * 4
	return idlePose
end

return PartsCharacter