local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Player = require(ReplicatedStorage.Shared.Defs.Player)
local Create = require(script.Parent.Parent.UI.Create)
local Sounds = require(script.Parent.Parent.Sounds)
local Glow = require(script.Parent.Parent.Pixel.Glow)
local TileStrip = require(script.Parent.Parent.Pixel.TileStrip)
local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Recolor = require(script.Parent.Parent.Pixel.Recolor)

local BeamViews = {}
BeamViews.__index = BeamViews

local color = Color3.fromRGB(255, 50, 50)
local color2 = Color3.fromRGB(255, 236, 230)

local v = {
	beam = "fx_lasergun_beam",
	cap = "fx_lasergun_end",
	muzzle = "fx_lasergun_muzzle",
	hit = "fx_lasergun_hit"
}
local v2 = {
	beam = "fx_laser_beam",
	cap = "fx_laser_end",
	muzzle = "fx_laser_muzzle",
	hit = "fx_laser_hit"
}

local function newBand(layer, color3: Color3)
	local glow = Create("Frame", {
		Name = "BeamGlow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color3,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ZIndex = 29,
		Visible = false,
		Parent = layer
	})

	local v3 = Create("Frame", {
		Name = "Beam",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color3,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 30,
		Visible = false,
		Parent = layer
	})

	return {
		band = v3,
		glow = glow,
		core = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 0.38),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,
			ZIndex = 31,
			Parent = v3
		}),
		color = color3,
		shown = false
	}
end

local function setShown(entry, flag: boolean) -- 8 equivalent calls inferred from this helper
	if entry.shown ~= flag then
		entry.shown = flag
		entry.band.Visible = flag
		entry.glow.Visible = flag
	end
end

local function place(entry, p: number, p2: number, p3: number, p4: number, p5: number)
	local v3 = p + math.cos(p3) * p4 / 2
	local v4 = p2 + math.sin(p3) * p4 / 2
	local rotation = math.deg(p3)
	entry.band.Position = UDim2.fromScale(v3, v4)
	entry.band.Size = UDim2.fromScale(p4, p5)
	entry.band.Rotation = rotation
	entry.glow.Position = UDim2.fromScale(v3, v4)
	entry.glow.Size = UDim2.fromScale(p4 + p5, p5 * 2.6)
	entry.glow.Rotation = rotation
end

function BeamViews.new(matchView)
	local object = setmetatable({}, BeamViews)
	object.matchView = matchView
	object.layer = matchView.view.layers.Effects
	object.sprites = matchView.pixel and matchView.pixel.sprites
	object.hands = {}
	object.lines = {}
	return object
end

local function artNames(sprites) -- 2 equivalent calls inferred from this helper
	if sprites:get(v.beam) then
		return v
	end

	if RunService:IsStudio() and workspace:GetAttribute("BeamArtPreview") == true and sprites:get(v2.beam) then
		return v2
	end

	return nil
end

function BeamViews.warmTint(p, color3: Color3)
	local sprites = p.sprites
	local v3

	if sprites then
		v3 = artNames(sprites) -- inferred equivalent call
	else
		v3 = sprites
	end

	if not v3 then
		return
	end

	for i = 1, 3 do
		local v4 = i == 1 and "" or tostring(i)
		Recolor.get(sprites, v3.beam .. v4, color3)
		Recolor.get(sprites, v3.cap .. v4, color3)
	end

	Recolor.get(sprites, v3.muzzle, color3)
	Recolor.get(sprites, v3.hit, color3)
end

local function newImage(parent, zIndex: number)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.ImageTransparency = 1
	imageLabel.ZIndex = zIndex
	imageLabel.Parent = parent
	return imageLabel
end

local function setSheet(sprites, cap, cap2) -- 1 equivalent call inferred from this helper
	local sheet = sprites.data.sheets[cap2.sheet]

	if sheet.content then
		cap.ImageContent = sheet.content
	else
		cap.Image = sheet.image
	end
end

local function destroyArt(art)
	if art then
		Glow.off(art.glowOwner)
		Glow.off(art.beamOwner)
		Glow.off(art.tailOwner)
		Glow.off(art.muzzleOwner)

		for _, markGlow in art.markGlows do
			Glow.off(markGlow)
		end

		art.holder:Destroy()
		art.hitHolder:Destroy()
	end
end

function BeamViews:handArt(state)
	local art = state.art

	if art and art.retryAt and self.matchView.time >= art.retryAt and art.retries < 12 then
		destroyArt(art)
		state.retries = art.retries + 1
		state.art = nil
	end

	if state.art ~= nil then
		return state.art or nil
	end

	local sprites = self.sprites
	local v3

	if sprites then
		v3 = artNames(sprites) -- inferred equivalent call
	else
		v3 = sprites
	end

	if not v3 then
		state.art = false
		return nil
	end

	local tint = state.tint
	local flag = false
	local function pick(p: string) -- 4 equivalent calls inferred from this helper
		local v4 = sprites:get(p)

		if not (v4 and tint) then
			return v4
		end

		local v5 = Recolor.get(sprites, p, tint)

		if not v5 then
			flag = true
		end

		return v5 or v4
	end

	local stages = {}
	local caps = {}

	for i = 1, 3 do
		local v4 = i == 1 and "" or tostring(i)
		stages[i] = pick(v3.beam .. v4) or stages[i - 1] -- inferred equivalent call
		caps[i] = pick(v3.cap .. v4) or caps[i - 1] -- inferred equivalent call
	end

	local holder = sprites:holder(self.layer, 32)
	local holder2 = sprites:holder(self.layer, 33)
	local strip = TileStrip.new(holder, 1)
	strip.rot.Name = "BeamBody"
	local muzzleSprite = pick(v3.muzzle) -- inferred equivalent call
	local hitSprite = pick(v3.hit) -- inferred equivalent call
	local imageLabel

	if caps[1] then
		local rot = strip.rot
		imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.ImageTransparency = 1
		imageLabel.ZIndex = 2
		imageLabel.Parent = rot
	end

	if imageLabel then
		imageLabel.AnchorPoint = Vector2.zero
	end

	local art2 = {
		tail = Create("Frame", {
			Name = "BeamTail",
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(0, 2),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = strip.rot
		}),
		holder = holder,
		hitHolder = holder2,
		stages = stages,
		caps = caps,
		strip = strip,
		cap = imageLabel,
		muzzleSprite = muzzleSprite,
		muzzleSlot = 0,
		hitSprite = 0,
		hitSlot = 0,
		glowOwner = 0,
		beamOwner = 0,
		tailOwner = 0,
		muzzleOwner = 0,
		markGlows = 0,
		shown = false,
		retryAt = 0,
		retries = 0
	}
	local muzzleSlot

	if muzzleSprite then
		muzzleSlot = Sprites.slot(holder, 3)
	end

	art2.muzzleSlot = muzzleSlot
	art2.hitSprite = hitSprite
	local hitSlot

	if hitSprite then
		hitSlot = Sprites.slot(holder2, 1)
	end

	art2.hitSlot = hitSlot
	art2.glowOwner = { glow = Glow.label(holder2, 0) }
	art2.beamOwner = { glow = Glow.label(strip.rot, 0) }
	art2.tailOwner = { glow = Glow.label(strip.rot, 0) }
	art2.muzzleOwner = { glow = Glow.label(holder, 0) }
	art2.markGlows = {}
	local retryAt

	if flag then
		retryAt = self.matchView.time + 1
	end

	art2.retryAt = retryAt
	art2.retries = state.retries or 0

	state.art = art2
	return art2
end

local function hideArt(art)
	if not (art and art.shown) then
		return
	end

	art.shown = false
	art.strip:hide()

	if art.cap then
		art.cap.ImageTransparency = 1
	end

	art.tail.BackgroundTransparency = 1
	art.tailPx = nil

	if art.muzzleSlot then
		art.muzzleSlot.label.ImageTransparency = 1
	end

	if art.hitSlot then
		art.hitSlot.label.ImageTransparency = 1
	end

	if art.marks then
		for _, mark in art.marks do
			mark.label.ImageTransparency = 1
		end
	end

	Glow.off(art.glowOwner)
	Glow.off(art.beamOwner)
	Glow.off(art.tailOwner)
	Glow.off(art.muzzleOwner)

	for _, markGlow in art.markGlows do
		Glow.off(markGlow)
	end
end

function BeamViews:drawArt(state, p: number, p2: number, p3: number, p4: number, p5: number, p6: number, color3: Color3, list, p7: number?)
	local sprites = self.sprites
	local snapped = sprites:snap(p)
	local snapped2 = sprites:snap(p2)
	local v3 = p3 - snapped
	local v4 = p4 - snapped2
	local v5 = math.max(1, (math.round(math.sqrt(v3 * v3 + v4 * v4) / sprites.unit)))
	local v6 = math.atan2(v4, v3)
	local v7 = math.cos(v6)
	local v8 = math.sin(v6)
	local v9 = math.clamp(math.floor(p5 * 3) + 1, 1, 3)
	local stage = state.stages[v9]
	local frame2 = math.floor(p6 * Sprites.fps(stage, nil, 16)) % #stage.frames + 1

	if stage ~= state.beam or frame2 ~= state.frame then
		state.beam = stage
		state.frame = frame2
		local cap = state.caps[v9]

		if state.cap and cap then
			local frame = cap.frames[(frame2 - 1) % #cap.frames + 1]

			if cap ~= state.capSprite then
				setSheet(sprites, state.cap, cap) -- inferred equivalent call
				state.capSprite = cap
			end

			state.cap.ImageRectOffset = Vector2.new(frame[1], frame[2])
			state.cap.ImageRectSize = Vector2.new(frame[3], frame[4])
			local capW = frame[3]
			local capRows = frame[4]
			local capAnchorRow = cap.anchor[2]
			state.capW = capW
			state.capRows = capRows
			state.capAnchorRow = capAnchorRow
		end
	end

	local v10 = not (state.cap and state.capW) and 0 or math.min(state.capW, (math.max(0, v5 - 2)))
	local v11 = math.max(1, v5 - v10)
	state.holder.Position = UDim2.fromScale(snapped, snapped2)
	state.strip:draw(sprites, stage, frame2, v11, (math.deg(v6)))

	if state.cap and state.capW then
		state.cap.Size = UDim2.fromOffset(v10, state.capRows)
		state.cap.Position = UDim2.fromOffset(v11, -state.capAnchorRow)
	end

	local tailPx = not p7 and 0 or math.round(p7 / sprites.unit) - v5

	if tailPx >= 2 then
		if state.tailPx == tailPx and state.tailColor == color3 then
			if state.tail.Position.X.Offset ~= v5 then
				state.tail.Position = UDim2.fromOffset(v5, 0)
			end
		else
			state.tailPx = tailPx
			state.tailColor = color3
			state.tail.Position = UDim2.fromOffset(v5, 0)
			state.tail.Size = UDim2.fromOffset(tailPx, 2)
			state.tail.BackgroundColor3 = color3
		end

		state.tail.BackgroundTransparency = 0.5
		local tailOwner = state.tailOwner

		if tailOwner.glowOn or Glow.take(tailOwner, "handTail") then
			tailOwner.glow.Size = UDim2.fromOffset(tailPx + 10, 10)
			tailOwner.glow.Position = UDim2.fromOffset(v5 + tailPx / 2, 0)
			tailOwner.glow.ImageColor3 = color3
			tailOwner.glow.ImageTransparency = Glow.KINDS.handTail.alpha
		end
	elseif state.tailPx then
		state.tailPx = nil
		state.tail.BackgroundTransparency = 1
		Glow.off(state.tailOwner)
	end

	if state.muzzleSlot then
		local v12 = #state.muzzleSprite.frames
		sprites:apply(
			state.muzzleSlot,
			state.muzzleSprite,
			math.floor(p6 * Sprites.fps(state.muzzleSprite, nil, 16)) % v12 + 1
		)
	end

	local muzzleOwner = state.muzzleOwner

	if not muzzleOwner.glowOn and Glow.take(muzzleOwner, "handMuzzle") then
		Glow.round(muzzleOwner, 16, color3)
	end

	state.hitHolder.Position = UDim2.fromScale(sprites:snap(p3), sprites:snap(p4))

	if state.hitSlot then
		local count = #state.hitSprite.frames
		local v12 = math.floor(p6 * Sprites.fps(state.hitSprite, nil, 16)) % count + 1
		sprites:apply(state.hitSlot, state.hitSprite, v12)
		state.hitSlot.label.Rotation = math.deg(v6)

		state.marks = state.marks or {}

		for i = 1, 6 do
			local v13 = list and list[i]
			local v14 = state.marks[i]
			local v15 = (v12 + i * 2 - 1) % count + 1

			if v13 then
				if not v14 then
					v14 = Sprites.slot(state.holder, 2)
					state.marks[i] = v14
				end

				local v16 = v13 / sprites.unit
				local v17 = math.round(v7 * v16)
				local v18 = math.round(v8 * v16)
				sprites:apply(v14, state.hitSprite, v15, false, 1, v17, v18)
				v14.label.Rotation = math.deg(v6)
				local v19 = state.markGlows[i]

				if not v19 then
					v19 = { glow = Glow.label(state.holder, 0) }
					state.markGlows[i] = v19
				end

				if v19.glowOn or Glow.take(v19, "handMark") then
					Glow.round(v19, 14, color3, v17, v18)
				end
			elseif v14 then
				sprites:apply(v14, nil, 0)

				if state.markGlows[i] then
					Glow.off(state.markGlows[i])
				end
			end
		end
	end

	if not state.glowOwner.glowOn and Glow.take(state.glowOwner, "laserHit") then
		Glow.round(state.glowOwner, 18, color3)
	end

	local beamOwner = state.beamOwner

	if beamOwner.glowOn or Glow.take(beamOwner, "handBeam") then
		local glow = beamOwner.glow
		glow.Size = UDim2.fromOffset(v5 + 18, 18)
		glow.Position = UDim2.fromOffset(v5 / 2, 0)
		glow.ImageColor3 = color3
		glow.ImageTransparency = Glow.KINDS.handBeam.alpha - p5 * 0.16
	end

	if not state.shown then
		state.shown = true

		if state.cap then
			state.cap.ImageTransparency = state.capW and 0 or 1
		end

		if state.muzzleSlot then
			state.muzzleSlot.label.ImageTransparency = 0
		end

		if state.hitSlot then
			state.hitSlot.label.ImageTransparency = 0
		end

		for _, v12 in state.marks or {} do
			v12.label.ImageTransparency = 0
		end
	end
end

function BeamViews.hold(data, p: number, gun)
	local matchView = data.matchView
	local time = matchView.time
	local v3 = data.hands[p]

	if not v3 or v3.gun.id ~= gun.id or v3.tint ~= gun.beamColor then
		if v3 then
			v3.entry.band:Destroy()
			v3.entry.glow:Destroy()
			destroyArt(v3.art)
		end

		v3 = {
			gun = gun,
			untilTime = 0,
			since = time,
			entry = newBand(data.layer, gun.beamColor or gun.color or color),
			tint = gun.beamColor,
			sparkAt = 0,
			soundAt = -1e999
		}

		data.hands[p] = v3
	end

	v3.gun = gun
	local v4 = v3.untilTime < time

	if v4 then
		v3.since = time
	end

	v3.untilTime = time + 0.22

	if Sounds.has("PhotonLoop") then
		if v4 and Sounds.has("PhotonOn") then
			local view = matchView.players:getView(p)
			local v5 = not view and 1 or matchView:volumeAt(view.x, view.y)
			Sounds.play("PhotonOn", v5 * (p == matchView.slot and 1 or 0.6))
		end
	elseif time - v3.soundAt >= 0.3 then
		v3.soundAt = time
		local view = matchView.players:getView(p)
		local v5 = not view and 1 or matchView:volumeAt(view.x, view.y)
		Sounds.play(gun.sound or "Laser", v5 * (p == matchView.slot and 0.8 or 0.5), gun.pitch or 1)
	end
end

function BeamViews.line(data, p, x1: number, y1: number, x2: number, y2: number, width: number, p2: number, color3: Color3?)
	local v3 = data.lines[p]
	local v4 = color3 or color

	if v3 then
		if v3.entry.color ~= v4 then
			v3.entry.color = v4
			v3.entry.band.BackgroundColor3 = v4
			v3.entry.glow.BackgroundColor3 = v4
		end
	else
		v3 = { entry = newBand(data.layer, v4), sparkAt = 0 }
		data.lines[p] = v3
	end

	v3.x1 = x1
	v3.y1 = y1
	v3.x2 = x2
	v3.y2 = y2
	v3.width = width
	v3.untilTime = data.matchView.time + p2
end

local v3 = {}
local v4 = {}
function BeamViews:hitStop(p: number, p2: number, p3: number, p4: number, p5: number, p6: number)
	table.clear(v4)
	local enemies = self.matchView.enemies

	if not (enemies and enemies.views) then
		return nil
	end

	local v5 = math.cos(p3)
	local v6 = math.sin(p3)
	table.clear(v3)

	for _, view in enemies.views do
		if view.dead or not view.x then
			continue
		end

		local radius = view.radius or 14
		local v7 = view.x - p
		local v8 = view.y - p2
		local v9 = v7 * v5 + v8 * v6

		if not (-radius <= v9 and v9 <= p5 + radius and math.abs(v7 * v6 - v8 * v5) <= p4 + radius) then
			continue
		end

		table.insert(v3, v9)
	end

	table.sort(v3)

	for i = 2, math.min(#v3, p6) do
		v4[i - 1] = v3[i]
	end

	return v3[1]
end

function BeamViews:blockedLength(state, p: number, p2: number, blockedAt: number, p3: number)
	local v5 = state.shownLength

	if not v5 then
		state.blockedAt = blockedAt - 0
		v5 = 0
	end

	if p <= v5 + 24 then
		state.blockedAt = blockedAt
		v5 = p
	elseif blockedAt - (state.blockedAt or blockedAt) >= 0 then
		v5 = math.min(p, v5 + p3 * 3000)

		if p <= v5 then
			state.blockedAt = blockedAt
		end
	end

	local shownLength = math.min(v5, p2)
	state.shownLength = shownLength
	return shownLength
end

function BeamViews:reach(p: number, p2: number, p3: number, p4: number)
	local geometry = self.matchView.geometry

	if not geometry then
		return p4
	end

	local v5 = math.cos(p3)
	local v6 = math.sin(p3)
	local v7 = 0

	while v7 < p4 do
		local v8 = math.min(p4, v7 + 20)

		if geometry:isSolid(p + v5 * v8, p2 + v6 * v8) then
			break
		end

		v7 = v8
	end

	return v7
end

function BeamViews:onScreen(p: number, p2: number, p3: number, p4: number): boolean
	local view = self.matchView.view
	local visibleSize, v5 = view:getVisibleSize()
	local v6 = view.cameraX - visibleSize / 2 - 80
	local v7 = view.cameraX + visibleSize / 2 + 80
	local v8 = view.cameraY - v5 / 2 - 80
	local v9 = view.cameraY + v5 / 2 + 80
	return v6 <= math.max(p, p3) and math.min(p, p3) <= v7 and v8 <= math.max(p2, p4) and math.min(p2, p4) <= v9
end

function BeamViews:spark(p, p2: number, p3: number, p4: number, p5: number, color3: Color3)
	if p.sparkAt <= p5 then
		p.sparkAt = p5 + 0.07
		local effects = self.matchView.effects

		if effects then
			effects:sparks(p2, p3, p4 + 3.141592653589793, color3, 2)
		end
	end
end

function BeamViews:update(p: number)
	local matchView = self.matchView
	local time = matchView.time
	local has = Sounds.has("PhotonLoop")
	local loopVolume = 0

	for k, hand in self.hands do
		local entry = hand.entry
		local view = matchView.players:getView(k)

		if hand.untilTime <= time or not view or view.downed then
			setShown(entry, false) -- inferred equivalent call
			hideArt(hand.art)
			hand.shownAim = nil
			hand.shownLength = nil
		else
			local gun = hand.gun
			local v5 = k == matchView.slot
			local localPlayer = matchView.localPlayer
			local v6

			if v5 then
				v6 = localPlayer and localPlayer.aim
			else
				v6 = view.aim
			end

			local v7 = v6 or hand.shownAim

			if typeof(v7) == "number" then
				local shownAim = hand.shownAim or v7
				local shownAim2 = shownAim + ((v7 - shownAim + 3.141592653589793) % 6.283185307179586 - 3.141592653589793) * math.min(1, p * 22)
				hand.shownAim = shownAim2
				local v8

				if v5 then
					v8 = localPlayer and localPlayer.spin or 0
				else
					v8 = math.clamp((time - hand.since) / (gun.spinTime or 1), 0, 1)
				end

				local beam = gun.beam
				local v9 = beam.width + (beam.widthMax - beam.width) * v8
				local muzzle = gun.muzzle or Player.muzzleDistance
				local muzzleHeight = gun.muzzleHeight or Player.muzzleHeight
				local reach = self:reach(view.x, view.y, shownAim2, muzzle + (gun.range or 500))
				local v10 = reach - muzzle
				table.clear(v4)
				local v11 = beam.hits and self:hitStop(view.x, view.y, shownAim2, v9, reach, beam.hits)

				if v11 then
					v10 = math.max(math.min(v10, v11 - muzzle), 10)
				end

				local blockedLength = self:blockedLength(hand, v10, reach - muzzle, time, p)

				if blockedLength <= 2 then
					setShown(entry, false) -- inferred equivalent call
					hideArt(hand.art)
				else
					local v12 = math.cos(shownAim2)
					local v13 = math.sin(shownAim2)
					local v14 = view.x + v12 * muzzle
					local v15 = view.y + muzzleHeight + v13 * muzzle
					local character = view.character

					if character and character.muzzleWorld then
						local muzzleWorld, v16 = character:muzzleWorld()

						if muzzleWorld then
							v15 = v16
							v14 = muzzleWorld
						end
					end

					local v16 = v14 + v12 * blockedLength
					local v17 = v15 + v13 * blockedLength

					if self:onScreen(v14, v15, v16, v17) then
						if has then
							local v18 = matchView:volumeAt(view.x, view.y) * (v5 and 1 or 0.6)

							if loopVolume < v18 then
								loopVolume = v18
							end
						end

						local beamColor = gun.beamColor or gun.color or color
						local handArt = self:handArt(hand)

						if handArt then
							setShown(entry, false) -- inferred equivalent call
							local v18 = nil

							for k2, v19 in v4 do
								v4[k2] = math.clamp(v19 - muzzle, 0, reach - muzzle)
								v18 = math.max(v18 or 0, v4[k2])
							end

							if v11 and blockedLength < v11 - muzzle - 24 then
								v18 = nil
							end

							self:drawArt(handArt, v14, v15, v16, v17, v8, time, beamColor, v4, v18)

							if not handArt.hitSprite then
								self:spark(hand, v16, v17, shownAim2, time, beamColor)
							end
						else
							if beam.drawWidth then
								v9 = beam.drawWidth + ((beam.drawWidthMax or beam.drawWidth) - beam.drawWidth) * v8
							end

							place(
								entry,
								v14,
								v15,
								shownAim2,
								blockedLength,
								v9 * 2 * (1 + (math.random() - 0.5) * 0.12)
							)
							setShown(entry, true) -- inferred equivalent call
							self:spark(hand, v16, v17, shownAim2, time, beamColor)
						end
					else
						setShown(entry, false) -- inferred equivalent call
						hideArt(hand.art)
					end
				end
			else
				setShown(entry, false) -- inferred equivalent call
				hideArt(hand.art)
			end
		end
	end

	if has then
		if loopVolume > 0.02 then
			Sounds.loop("photonLanceLoop", "PhotonLoop", loopVolume)
			self.loopVolume = loopVolume
		elseif self.loopVolume then
			Sounds.stopLoop("photonLanceLoop", 0.12)

			if Sounds.has("PhotonOff") then
				Sounds.play("PhotonOff", self.loopVolume)
			end

			self.loopVolume = nil
		end
	end

	for k, line in self.lines do
		local entry = line.entry

		if line.untilTime <= time then
			entry.band:Destroy()
			entry.glow:Destroy()
			self.lines[k] = nil
		else
			if self:onScreen(line.x1, line.y1, line.x2, line.y2) then
				local v5 = line.x2 - line.x1
				local v6 = line.y2 - line.y1
				local v7 = math.sqrt(v5 * v5 + v6 * v6)

				if not (v7 <= 1) then
					local v8 = math.atan2(v6, v5)
					place(entry, line.x1, line.y1, v8, v7, line.width * (1 + (math.random() - 0.5) * 0.12))
					setShown(entry, true) -- inferred equivalent call
					self:spark(line, line.x2, line.y2, v8, time, entry.color)
					continue
				end
			end

			setShown(entry, false) -- inferred equivalent call
		end
	end
end

function BeamViews:destroy()
	if self.loopVolume then
		Sounds.stopLoop("photonLanceLoop", 0.12)
		self.loopVolume = nil
	end

	for _, hand in self.hands do
		hand.entry.band:Destroy()
		hand.entry.glow:Destroy()
		destroyArt(hand.art)
	end

	for _, line in self.lines do
		line.entry.band:Destroy()
		line.entry.glow:Destroy()
	end

	table.clear(self.hands)
	table.clear(self.lines)
end

return BeamViews