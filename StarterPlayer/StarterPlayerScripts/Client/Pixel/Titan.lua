local Sprites = require(script.Parent.Sprites)

local v = { 23, 22 }
local v2 = { 22, 42 }
local color = Color3.fromRGB(179, 179, 179)
local color2 = Color3.new(1, 1, 1)
local v3 = {
	{ 2, -3 },
	{ 3, -2 }
}

local Titan = {}
Titan.__index = Titan

Titan.POD_ON = true

local function anchorOf(p) -- 2 equivalent calls inferred from this helper
	return math.round(p.anchor[1]), (math.round(p.anchor[2]))
end

local function corner(list, p: number, p2: number) -- 7 equivalent calls inferred from this helper
	return { list[1] - p, list[2] - p2 }
end

local function cell(list, p: number, p2: number) -- 3 equivalent calls inferred from this helper
	return { list[1] + 0.5 - p, list[2] + 0.5 - p2 }
end

local function multiply(color3: Color3, color4: Color3) -- 2 equivalent calls inferred from this helper
	return Color3.new(color3.R * color4.R, color3.G * color4.G, color3.B * color4.B)
end

local function freeRect(sprites, sheet: string, size)
	local frames = {}

	for _, sprite in sprites.data.sprites do
		if sprite.sheet ~= sheet then
			continue
		end

		for _, frame in sprite.frames do
			table.insert(frames, frame)
		end
	end

	local item = size[1]
	local item2 = size[2]

	for i = 0, item2 - 8, 8 do
		for j = item - 8, 0, -8 do
			local flag = true

			for _, v4 in frames do
				if j < v4[1] + v4[3] and v4[1] < j + 8 and i < v4[2] + v4[4] and v4[2] < i + 8 then
					flag = false
					break
				end
			end

			if flag then
				return {
					j + 2,
					i + 2,
					4,
					4
				}
			end
		end
	end

	return {
		item - 4,
		item2 - 4,
		4,
		4
	}
end

function Titan.new(sprites, p, options)
	local titanBody = sprites:get("titan_body")
	local titanArm = sprites:get("titan_arm")
	local titanLegNear = sprites:get("titan_leg_near")
	local titanLegFar = sprites:get("titan_leg_far")
	local points = titanBody and titanBody.points

	if not (titanBody and titanArm and titanLegNear and titanLegFar and points and points.nearSocket and points.farSocket and points.nearHip and points.farHip) then
		return nil
	end

	local object = setmetatable({}, Titan)
	object.sprites = sprites
	object.unit = sprites.unit
	object.options = options
	object.feetOffset = options.feetOffset
	object.Character = p.pixel.Character
	local titanHip = sprites:get("titan_hip")
	object.bodySprite = titanBody
	object.armSprite = titanArm
	object.hipSprite = titanHip
	object.legSprites = { titanLegNear, titanLegFar }
	object.hotArm = sprites:get("titan_arm_hot")
	local ax, ay = anchorOf(titanBody) -- inferred equivalent call
	object.ax = ax
	object.ay = ay
	object.top = -ay
	object.nearSocket = corner(points.nearSocket, ax, ay) -- inferred equivalent call
	object.farSocket = corner(points.farSocket, ax, ay) -- inferred equivalent call
	local v4 = corner(points.nearHip, ax, ay) -- inferred equivalent call
	object.hips = { v4, corner(points.farHip, ax, ay) } -- inferred equivalent call
	object.hipShade = points.hipShade and corner(points.hipShade, ax, ay) -- inferred equivalent call
	object.pod = cell(points.pod or points.nearSocket, ax, ay) -- inferred equivalent call

	local titanPod = sprites:get("titan_pod")

	if Titan.POD_ON and titanPod and points.pod then
		local v5, v6 = anchorOf(titanPod) -- inferred equivalent call
		local points2 = titanPod.points or {}
		local podHoles = {}

		while points2[`hole{#podHoles + 1}`] do
			table.insert(podHoles, cell(points2[`hole{#podHoles + 1}`], v5, v6)) -- inferred equivalent call
		end

		object.podSprite = titanPod
		object.podFarSprite = sprites:get("titan_pod_far")
		object.podMount = corner(points.pod, ax, ay) -- inferred equivalent call
		local podMountFar

		if points.pod2 then
			podMountFar = corner(points.pod2, ax, ay) -- inferred equivalent call
		else
			podMountFar = {
				object.podMount[1] + (object.farSocket[1] - object.nearSocket[1]),
				object.podMount[2] + (object.farSocket[2] - object.nearSocket[2])
			}
		end

		object.podMountFar = podMountFar

		object.podHoles = podHoles
		local dir = points2.dir

		if dir then
			local v7 = math.sqrt(dir[1] * dir[1] + dir[2] * dir[2])

			if v7 > 0.001 then
				object.podDir = { dir[1] / v7, dir[2] / v7 }
			end
		end
	end

	local points2 = titanArm.points or {}
	local shoulder = points2.shoulder or titanArm.anchor
	local muzzle = points2.muzzle or { titanArm.frames[1][3], shoulder[2] }
	object.muzzleVector = { muzzle[1] + 0.5 - shoulder[1], muzzle[2] + 0.5 - shoulder[2] }
	object.armTilt = math.deg((math.atan2(object.muzzleVector[2], object.muzzleVector[1])))

	if points.cockpit then
		local radius = math.max(2, (points.cockpitRadius or 8) - 2)
		local cx = points.cockpit[1]
		local cy = points.cockpit[2]
		local frame = titanBody.frames[1]
		local v5 = {}

		for i = -radius, radius do
			v5[i] = math.floor((math.sqrt(radius * radius + radius - i * i)))
		end

		local covers = {}
		local function addCover(p2: number, p3: number, p4: number, p5: number)
			local v6 = math.min(p2 + p4, frame[3])
			local v7 = math.min(p3 + p5, frame[4])
			local v8 = math.max(p2, 0)
			local v9 = math.max(p3, 0)

			if v8 < v6 and v9 < v7 then
				table.insert(covers, {
					v8,
					v9,
					v6 - v8,
					v7 - v9
				})
			end
		end
		local v6 = -radius

		while v6 <= radius do
			local v7 = v5[v6]
			local v8 = v6

			while v8 < radius and v5[v8 + 1] == v7 do
				v8 += 1
			end

			if v7 < radius then
				addCover(cx - radius, cy + v6, radius - v7, v8 - v6 + 1)
				addCover(cx + v7 + 1, cy + v6, radius - v7, v8 - v6 + 1)
			end

			v6 = v8 + 1
		end

		object.window = { cx = cx, cy = cy, radius = radius, covers = covers }
		object.cockpitPoint = cell(points.cockpit, ax, ay) -- inferred equivalent call
	end

	local sheet = sprites.data.sheets[titanBody.sheet]
	object.sheet = sheet
	object.image = sheet.image
	object.warmRect = freeRect(sprites, titanBody.sheet, sheet.size)
	return object
end

local function holderFrame(pixelTitan, zIndex: number, name: string) -- 2 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = UDim2.fromOffset(0, 0)
	frame.BackgroundTransparency = 1
	frame.ZIndex = zIndex
	frame.Parent = pixelTitan
	return frame
end

function Titan:goldSkin()
	local sprites = self.sprites
	local titanBodyGold = sprites:get("titan_body_gold")

	if titanBodyGold then
		return {
			body = titanBodyGold,
			arm = sprites:get("titan_arm_gold") or self.armSprite,
			hip = sprites:get("titan_hip_gold") or self.hipSprite,
			legs = {
				sprites:get("titan_leg_near_gold") or self.legSprites[1],
				sprites:get("titan_leg_far_gold") or self.legSprites[2]
			},
			pod = sprites:get("titan_pod_gold") or self.podSprite,
			podFar = sprites:get("titan_pod_far_gold") or self.podFarSprite
		}
	end

	return nil
end

function Titan:squadSkin()
	local sprites = self.sprites
	local titanBodySquad = sprites:get("titan_body_squad")

	if titanBodySquad then
		return {
			body = titanBodySquad,
			arm = sprites:get("titan_arm_squad") or self.armSprite,
			hip = sprites:get("titan_hip_squad") or self.hipSprite,
			legs = {
				sprites:get("titan_leg_near_squad") or self.legSprites[1],
				sprites:get("titan_leg_far_squad") or self.legSprites[2]
			},
			pod = sprites:get("titan_pod_squad") or self.podSprite,
			podFar = sprites:get("titan_pod_far_squad")
		}
	end

	return nil
end

function Titan:build(p, p2, flag: boolean?, data)
	local sprites = self.sprites
	local skin

	if flag then
		skin = self:goldSkin()
	else
		skin = nil
	end

	local tint = nil

	if data and data.squad then
		skin = self:squadSkin()

		if not skin then
			tint = data.tint
		end
	end

	local pixelTitan = sprites:holder(p, 1)
	pixelTitan.Name = "PixelTitan"
	local function arm(zIndex: number, color3: Color3)
		local pivot = holderFrame(pixelTitan, zIndex, "Arm") -- inferred equivalent call
		local slot = Sprites.slot(pivot, 1)
		slot.label.ImageColor3 = color3
		return { pivot = pivot, slot = slot, image = slot.label, kick = 0 }
	end

	local function leg(p3: number, p4: number, color3: Color3)
		local slot = Sprites.slot(pixelTitan, p3)
		slot.label.ImageColor3 = color3
		local v4 = { slot = slot, image = slot.label, sprite = 0, hip = 0 }
		local sprite

		if skin then
			sprite = skin.legs[p4]
		else
			sprite = self.legSprites[p4]
		end

		v4.sprite = sprite
		v4.hip = self.hips[p4]
		return v4
	end

	local far = arm(1, color)
	local slot = Sprites.slot(pixelTitan, 2)
	local v4 = leg(3, 2, color)
	local v5 = leg(6, 1, color2)
	local bodyGroup = holderFrame(pixelTitan, 5, "Body") -- inferred equivalent call
	local slot2 = Sprites.slot(bodyGroup, 1)
	local cockpit = self:buildCockpit(bodyGroup, p2, data and data.noPilot)

	if skin and skin.body then
		cockpit.bodySprite = skin.body
		local sheet = sprites.data.sheets[skin.body.sheet]

		for _, cover in cockpit.covers do
			if sheet.content then
				cover.ImageContent = sheet.content
			else
				cover.Image = sheet.image
			end
		end
	end

	local podSlot

	if self.podSprite then
		podSlot = Sprites.slot(bodyGroup, 4)
	end

	local podFarSlot

	if self.podSprite then
		podFarSlot = Sprites.slot(pixelTitan, 0)
	end

	if podFarSlot and (not self.podFarSprite or data and data.squad and skin and not skin.podFar) then
		podFarSlot.label.ImageColor3 = color
	end

	local near = arm(7, color2)

	if tint then
		local imageColor = multiply(tint, color) -- inferred equivalent call
		slot2.label.ImageColor3 = tint
		slot.label.ImageColor3 = tint
		near.image.ImageColor3 = tint
		v5.image.ImageColor3 = tint
		v4.image.ImageColor3 = imageColor
		far.image.ImageColor3 = imageColor

		for _, cover in cockpit.covers do
			cover.ImageColor3 = tint
		end

		if podSlot then
			podSlot.label.ImageColor3 = tint
		end

		if podFarSlot then
			podFarSlot.label.ImageColor3 = imageColor
		end
	end

	return {
		body = slot2.label,
		underlay = slot.label,
		far = far,
		near = near,
		legs = { v5, v4 },
		cockpit = cockpit,
		pixel = {
			bodyGroup = bodyGroup,
			bodySlot = slot2,
			hipSlot = slot,
			podSlot = podSlot,
			podFarSlot = podFarSlot,
			facing = nil,
			sink = nil,
			skin = skin
		}
	}
end

function Titan:buildCockpit(parent, p, flag: boolean?)
	local window = self.window
	local v4 = not window and 0 or window.radius * 2 + 1
	local cockpit = Instance.new("Frame")
	cockpit.Name = "Cockpit"
	cockpit.Size = UDim2.fromOffset(v4, v4)
	cockpit.BackgroundTransparency = 1
	cockpit.ClipsDescendants = true
	cockpit.ZIndex = 2
	cockpit.Visible = false
	cockpit.Parent = parent
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = self.options.glassColor
	frame.BackgroundTransparency = self.options.glassAlpha
	frame.BorderSizePixel = 0
	frame.ZIndex = 2
	frame.Parent = cockpit
	local cockpit2 = {
		group = cockpit,
		pilot = nil,
		glass = frame,
		glints = {},
		covers = {},
		flashAt = nil
	}

	if not window then
		return cockpit2
	end

	if not flag then
		local character = self.Character.new(cockpit, p, 0)
		character.rootScale.Scale = 1
		character.root.ZIndex = 1
		character.shadow.label.Visible = false
		character:setWeapon(nil)
		cockpit2.pilot = character
	end

	for k in v3 do
		local frame2 = Instance.new("Frame")
		frame2.Size = UDim2.fromOffset(1, 1)
		frame2.BackgroundColor3 = color2
		frame2.BackgroundTransparency = 0.35
		frame2.BorderSizePixel = 0
		frame2.ZIndex = 3
		frame2.Parent = cockpit
		cockpit2.glints[k] = frame2
	end

	local sheet = self.sheet

	for k in window.covers do
		local cockpitCover = Instance.new("ImageLabel")
		cockpitCover.Name = "CockpitCover"
		cockpitCover.BackgroundTransparency = 1
		cockpitCover.ResampleMode = Enum.ResamplerMode.Pixelated

		if sheet.content then
			cockpitCover.ImageContent = sheet.content
		else
			cockpitCover.Image = sheet.image
		end

		cockpitCover.ZIndex = 3
		cockpitCover.Parent = parent
		cockpit2.covers[k] = cockpitCover
	end

	return cockpit2
end

function Titan:placeCockpit(data, p: number)
	local window = self.window

	if not window then
		return
	end

	local ax = self.ax
	local ay = self.ay
	local radius = window.radius
	local v4

	if p > 0 then
		v4 = window.cx - radius - ax
	else
		v4 = -(window.cx + radius + 1 - ax)
	end

	data.group.Position = UDim2.fromOffset(v4, window.cy - radius - ay)
	local frame = (data.bodySprite or self.bodySprite).frames[1]

	for k, cover in window.covers do
		local cover2 = data.covers[k]
		local v5 = cover[1]
		local v6 = cover[2]
		local v7 = cover[3]
		local v8 = cover[4]
		cover2.Size = UDim2.fromOffset(v7, v8)

		if p > 0 then
			cover2.Position = UDim2.fromOffset(v5 - ax, v6 - ay)
			cover2.ImageRectOffset = Vector2.new(frame[1] + v5, frame[2] + v6)
			cover2.ImageRectSize = Vector2.new(v7, v8)
		else
			cover2.Position = UDim2.fromOffset(-(v5 + v7 - ax), v6 - ay)
			cover2.ImageRectOffset = Vector2.new(frame[1] + v5 + v7, frame[2] + v6)
			cover2.ImageRectSize = Vector2.new(-v7, v8)
		end
	end

	for k, v5 in v3 do
		data.glints[k].Position = UDim2.fromOffset(radius + v5[1] * p, radius + v5[2])
	end

	local pilot = data.pilot

	if not pilot then
		return
	end

	local charAnchor = self.sprites.data.charAnchor or v2
	pilot:setFacing(p)
	pilot.root.Position = UDim2.fromOffset(
		radius + 0.5 - (v[1] + 0.5 - charAnchor[1]) * p,
		radius - (v[2] - charAnchor[2])
	)
end

local function facingOf(p)
	local facing = p.pixel.facing

	if facing then
		return facing
	end

	return if p.facing < 0 then -1 else 1
end

function Titan:pose(data)
	local pixel = data.pixel
	local sprites = self.sprites
	local facing = data.facing < 0 and -1 or 1
	local v4 = facing < 0
	local sink = -math.round(data.bob / self.unit) + (data.crouch or 0)
	local lean = data.lean or 0

	if facing ~= pixel.facing then
		pixel.facing = facing
		local bodySlot = pixel.bodySlot
		local v5

		if pixel.skin then
			v5 = pixel.skin.body
		else
			v5 = self.bodySprite
		end

		sprites:apply(bodySlot, v5, 1, v4)
		self:placeCockpit(data.cockpit, facing)
		pixel.sink = nil
	end

	if lean ~= pixel.lean then
		pixel.lean = lean
		pixel.bodyGroup.Position = UDim2.fromOffset(lean, pixel.sink or sink)
	end

	if sink ~= pixel.sink then
		pixel.sink = sink
		pixel.bodyGroup.Position = UDim2.fromOffset(lean, sink)

		if self.hipSprite and self.hipShade then
			local hipSlot = pixel.hipSlot
			local v5

			if pixel.skin then
				v5 = pixel.skin.hip
			else
				v5 = self.hipSprite
			end

			sprites:apply(hipSlot, v5, 1, v4, 1, self.hipShade[1] * facing, self.hipShade[2] + sink)
		end

		if data.countdown then
			data.countdown.Position = UDim2.fromOffset(0, (self.top + sink) * self.unit - 6)
		end
	end

	if pixel.podSlot then
		local podEmpty = data.podEmpty or 0
		local v5 = #self.podSprite.frames - 1

		for k, v6 in { pixel.podSlot, pixel.podFarSlot } do
			local podKick = (data.podSide or 1) == k and data.podKick or 0
			local v7

			if k == 1 then
				v7 = math.ceil(podEmpty / 2)
			else
				v7 = math.floor(podEmpty / 2)
			end

			local v8 = math.min(v7, v5) + 1
			local v9 = k == 2
			local formatted = `{facing}:{podKick}:{v8}:{not v9 and 0 or lean}:{not v9 and 0 or sink}`

			if not (v6 and pixel[`podKey{k}`] ~= formatted) then
				continue
			end

			pixel[`podKey{k}`] = formatted

			if v9 then
				local podMountFar = self.podMountFar
				local v10

				if pixel.skin then
					v10 = pixel.skin.podFar or pixel.skin.pod
				else
					v10 = self.podFarSprite or self.podSprite
				end

				sprites:apply(v6, v10, v8, v4, 1, podMountFar[1] * facing + lean, podMountFar[2] + podKick + sink)
			else
				local podMount = self.podMount
				local v10

				if pixel.skin then
					v10 = pixel.skin.pod
				else
					v10 = self.podSprite
				end

				sprites:apply(v6, v10, v8, v4, 1, podMount[1] * facing, podMount[2] + podKick)
			end
		end
	end

	local walkBlend = data.walkBlend

	for k, leg in data.legs do
		local v5, v6

		if walkBlend > 0 then
			local v7 = data.walkPhase + (k - 1) * 3.141592653589793
			v5 = math.round(-math.cos(v7) * walkBlend * 2)
			v6 = math.round(math.max(0, (math.sin(v7))) * walkBlend * 2)
		else
			v5 = 0
			v6 = 0
		end

		sprites:apply(leg.slot, leg.sprite, 1, v4, 1, (leg.hip[1] + v5) * facing, leg.hip[2] - v6)
	end
end

function Titan:armDegrees(p: number, p2: number)
	if not (p2 > 0) then
		p = 3.141592653589793 - p
	end

	return p2 * math.round((math.deg((math.atan2(math.sin(p), (math.cos(p))))) - self.armTilt) / 22.5) * 22.5
end

function Titan:placeArm(data, state, p: number, p2: number)
	local pixel = data.pixel
	local facing = data.pixel.facing or data.facing < 0 and -1 or 1
	local v4

	if state == data.near then
		v4 = self.nearSocket
	else
		v4 = self.farSocket
	end

	local v5 = v4[1] * facing + (pixel.lean or 0)
	local v6 = v4[2] + (pixel.sink or 0)

	if v5 ~= state.x or v6 ~= state.y then
		state.x = v5
		state.y = v6
		state.pivot.Position = UDim2.fromOffset(v5, v6)
	end

	local armDegrees = self:armDegrees(p, facing)

	if armDegrees ~= state.degrees then
		state.degrees = armDegrees
		state.pivot.Rotation = armDegrees
	end

	local v7

	if data.hot and self.hotArm then
		v7 = self.hotArm
	else
		v7 = if pixel.skin then pixel.skin.arm else self.armSprite
	end

	self.sprites:apply(state.slot, v7, 1, facing < 0, 1, -math.round(p2 / self.unit) * facing, 0)
end

function Titan:origin(data)
	local sprites = self.sprites
	return sprites:snap(data.x), sprites:snap(data.y + self.feetOffset - data.lift)
end

function Titan.snapped(p, p2: number, p3: number)
	return UDim2.fromScale(p.sprites:snap(p2), p.sprites:snap(p3))
end

function Titan:bodyPoint(p, list)
	local origin, v4 = self:origin(p)
	local unit = self.unit
	local pixel = p.pixel
	return
		origin + (list[1] * (p.pixel.facing or p.facing < 0 and -1 or 1) + (pixel.lean or 0)) * unit,
		v4 + (list[2] + (pixel.sink or 0)) * unit
end

function Titan:socketAt(p, p2)
	local v4 = if p2 == p.near then self.nearSocket else self.farSocket
	return self:bodyPoint(p, v4)
end

function Titan:cockpitAt(p)
	return self:bodyPoint(p, self.cockpitPoint or self.pod)
end

function Titan:podAt(p, value: number?)
	local podHoles = self.podHoles

	if not (podHoles and #podHoles > 0) then
		return self:bodyPoint(p, self.pod)
	end

	local v4 = value or 1
	local v5 = v4 % 2 == 1
	local podHole = podHoles[(math.ceil(v4 / 2) - 1) % #podHoles + 1]
	local v6 = if v5 then self.podMount else self.podMountFar
	local bodyPoint, v7 = self:bodyPoint(p, { v6[1] + podHole[1], v6[2] + podHole[2] + (p.pixel.podKick or 0) })
	local podDir = self.podDir

	if podDir then
		return bodyPoint, v7, podDir[1] * (p.pixel.facing or p.facing < 0 and -1 or 1), podDir[2]
	end

	return bodyPoint, v7
end

function Titan:muzzleAt(p, p2, p3: number)
	local socketAt, v4 = self:socketAt(p, p2)
	local facing = p.pixel.facing or p.facing < 0 and -1 or 1

	local v5 = math.rad((self:armDegrees(p3, facing)))
	local v6 = self.muzzleVector[1] * facing
	local v7 = self.muzzleVector[2]
	local v8 = math.cos(v5)
	local v9 = math.sin(v5)
	local unit = self.unit
	return socketAt + (v6 * v8 - v7 * v9) * unit, v4 + (v6 * v9 + v7 * v8) * unit
end

function Titan.updatePilot(player, p, p2: number)
	local pilot = p.cockpit.pilot

	if pilot then
		pilot:setPose(player.Character.idlePose(p2))
	end
end

function Titan.setAlarm(_, data, flag: boolean, color3: Color3)
	local imageColor = if flag then color3 else color2
	local imageColor2

	if flag then
		imageColor2 = multiply(color3, color) -- inferred equivalent call
	else
		imageColor2 = color
	end

	data.body.ImageColor3 = imageColor

	for _, cover in data.cockpit.covers do
		cover.ImageColor3 = imageColor
	end

	data.near.image.ImageColor3 = imageColor

	if data.pixel.podSlot then
		data.pixel.podSlot.label.ImageColor3 = imageColor
	end

	data.legs[1].image.ImageColor3 = imageColor
	data.legs[2].image.ImageColor3 = imageColor2
	data.far.image.ImageColor3 = imageColor2
end

return Titan