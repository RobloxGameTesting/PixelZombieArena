local Pool = require(script.Parent.Parent.Util.Pool)

local Figure = {}
Figure.held = 0
Figure.heldAt = nil

local function clock() -- 5 equivalent calls inferred from this helper
	local heldAt = Figure.heldAt

	if heldAt then
		return heldAt - Figure.held
	end

	return os.clock() - Figure.held
end

function Figure.hold(flag: boolean)
	if flag and not Figure.heldAt then
		Figure.heldAt = os.clock()
	elseif not flag and Figure.heldAt then
		Figure.held += os.clock() - Figure.heldAt
		Figure.heldAt = nil
	end
end
Figure.__index = Figure

local v = {
	{ 1, 0 },
	{ -1, 0 },
	{ 0, 1 },
	{ 0, -1 }
}
local v2 = { 0.45, 0.7 }

function Figure.new(sprites, p, recipe, names)
	local object = setmetatable({}, Figure)
	object.sprites = sprites
	object.recipe = recipe
	object.names = names
	object.sprite = sprites:get(names.normal)
	object.flashSprite = sprites:get(names.flash)
	object.facing = 1
	object.scaleValue = 1
	object.phase = math.random() * 10
	object.frame = 1
	object.lastX = nil
	object.lastY = nil
	object.feet = sprites:px(recipe.pivotY or 0)
	object.tint = nil
	object.tintMix = nil
	object.palette = "normal"
	object.attackAt = nil
	object.showingAttack = false

	object.root = sprites:holder(p)
	local v3 = names.shadow and sprites:get(names.shadow)

	if v3 then
		local slot = sprites.slot(object.root, 1)
		slot.label.ImageTransparency = 0.6
		sprites:apply(slot, v3, 1, false, 1, 0, sprites:px(recipe.shadow and recipe.shadow.y or 0))
	end

	object.body = sprites.slot(object.root, 2)
	object.flash = sprites.slot(object.root, 3)
	object.flash.label.ImageTransparency = 1
	object:setPalette(nil)
	object:paint()
	return object
end

function Figure:paint()
	local sprites = self.sprites
	local v3 = self.facing == -1
	local v4 = self.scaleValue * (self.baseScale or 1)
	local v5

	if self.scaleAtFeet then
		v5 = self.feet
	else
		v5 = math.round(self.feet * v4)
	end

	local v6 = v5 - (self.liftPx or 0)
	local v7 = self.sprite
	local v8 = self.flashSprite

	if self.showingAttack then
		v7 = self:attackSprite() or v7
		local v9 = not self.clip and self:actionAttack()
		local v10

		if self.clip then
			v10 = `{self.names.normal}_{self.clip}_flash`
		elseif v9 then
			v10 = `{v9}_flash`
		else
			v10 = self.names.attackFlash
		end

		v8 = v10 and sprites:get(v10)
	end

	sprites:apply(self.body, v7, self.frame, v3, v4, 0, v6)
	self:squashLabel(self.body.label)

	if self.glowSlots then
		local v9

		if self.eliteGlow then
			v9 = v8
		end

		for k, glowSlot in self.glowSlots do
			local v10 = v[k]
			sprites:apply(glowSlot, v9, self.frame, v3, v4, v10[1], v6 + v10[2])
		end

		local trail = self.trail

		for k, trailSlot in self.trailSlots do
			local v10 = trail and trail[k]
			local v11

			if v10 then
				v11 = v9
			end

			sprites:apply(trailSlot, v11, self.frame, v3, v4, not v10 and 0 or v10[1], v6 + (not v10 and 0 or v10[2]))
		end
	end

	local eliteParts = self.eliteParts

	if eliteParts then
		local v9 = sprites:get(self.names.normal)
		local points = v9 and v9.points
		local v10 = not v9 and 0 or math.round(v9.anchor[1])
		local v11 = not v9 and 0 or math.round(v9.anchor[2])
		local v12 = v3 and -1 or 1

		for k, elitePart in eliteParts do
			local partSlot = self.partSlots[k]
			local v13 = points and points[elitePart.x]
			local v14 = points and points[elitePart.y]
			local v15 = v13 and v14 and sprites:get(elitePart.name)

			if v15 then
				local v16 = math.round((v13[1] + (elitePart.dx or 0) - v10) * v4) * v12
				local v17 = v6 + math.round((v14[2] + (elitePart.dy or 0) - v11) * v4)
				sprites:apply(partSlot, v15, 1, v3, v4 * (self.partScale or 1), v16, v17)
			else
				sprites:apply(partSlot, nil, 1)
			end
		end
	end

	local overlays = self.overlays

	if overlays then
		local v9 = self.bodyNames[v7] or self.clip and `{self.names.normal}_{self.clip}`

		for k, overlay in overlays do
			sprites:apply(overlay, v9 and sprites:get(`{v9}_{k}`), self.frame, v3, v4, 0, v6)
		end
	end

	if self.tint then
		if v8 then
			sprites:apply(self.flash, v8, self.frame, v3, v4, 0, v6)
			self.flash.label.ImageTransparency = 1 - (self.tintMix or 1)
			self:squashLabel(self.flash.label)
		else
			self.flash.label.ImageTransparency = 1
		end
	end
end

function Figure:attackSprite()
	local names = self.names
	local sprites = self.sprites

	if self.clip then
		return self:variantSprite(`{names.normal}_{self.clip}`)
	end

	local actionAttack = self:actionAttack()

	if actionAttack then
		return self.palette == "blood" and sprites:get(`{actionAttack}_blood`) or self:variantSprite(actionAttack)
	else
		if not names.attack then
			return nil
		end

		local v3

		if self.palette == "blood" then
			v3 = names.attackBlood
		elseif self.palette == "ghoul" then
			v3 = names.attackGhoul
		end

		return v3 and sprites:get(v3) or self:variantSprite(names.attack)
	end
end

function Figure:actionAttack()
	local action = self.action

	if not (action and self.names.attack) then
		return nil
	end

	local formatted = `{self.names.normal}_{action}_attack`
	return if self.sprites:get(formatted) then formatted else nil
end

function Figure:variantSprite(p: string)
	local sprites = self.sprites
	local variant = self.variant
	return variant and sprites:get(`{p}_{variant}`) or sprites:get(p)
end

function Figure:setVariant(variant: string?, placeholder: Color3?)
	if variant == self.variant and placeholder == self.placeholder then
		return
	end

	self.variant = variant
	self.placeholder = placeholder
	self:setPalette(self.paletteRecipe)
end

function Figure:setAction(action: string?)
	if action == self.action then
		return
	end

	self.action = action
	self:setPalette(self.paletteRecipe)
end

function Figure:playClip(clip: string, flag: boolean?, p: number?): boolean
	self.clip = clip
	local attackSprite = self:attackSprite()

	if not attackSprite then
		self.clip = nil
		return false
	end

	local clipFps

	if p and p > 0 then
		clipFps = #attackSprite.frames / p
	end

	self.clipFps = clipFps
	self.attackAt = clock() -- inferred equivalent call
	self.attackFrom = 1
	self.attackHold = flag and #attackSprite.frames or nil
	self.attackSequence = nil
	self.frame = 0
	return true
end

function Figure:playSequence(p: string, p2: string, p3: string): boolean
	if not self:playClip(p, true) then
		return false
	end

	local attackSprite = self:attackSprite()
	local anims = attackSprite and attackSprite.anims

	if not anims or typeof(anims[p2]) ~= "table" or typeof(anims[p3]) ~= "table" or not (#anims[p3] > 0) then
		return true
	end

	local fps = attackSprite.fps
	local animFps = attackSprite.animFps
	local function rate(p4: string) -- 2 equivalent calls inferred from this helper
		if typeof(animFps) == "table" and typeof(animFps[p4]) == "number" then
			return animFps[p4]
		end

		if typeof(fps) == "table" and typeof(fps[p4]) == "number" then
			return fps[p4]
		end

		return if typeof(fps) == "number" then fps else 10
	end

	self.attackSequence = {
		first = anims[p2],
		loop = anims[p3],
		firstFps = rate(p2), -- inferred equivalent call
		loopFps = rate(p3) -- inferred equivalent call
	}

	return true
end

function Figure:playAttack(flag: boolean?, flag2: boolean?): boolean
	local clip = self.clip
	self.clip = nil
	local attackSprite = self:attackSprite()

	if not attackSprite then
		self.clip = clip
		return false
	end

	local attackHold = math.clamp(attackSprite.hit or 3, 1, #attackSprite.frames)
	self.clipFps = nil
	self.attackAt = clock() -- inferred equivalent call
	self.attackFrom = not flag and 1 or attackHold

	if not flag2 then
		attackHold = nil
	end

	self.attackHold = attackHold
	self.frame = 0
	return true
end

function Figure.isAttacking(p): boolean
	return p.attackAt ~= nil
end

function Figure:stopClip()
	if self.clip and self.attackAt then
		self.attackAt = nil
		self.clip = nil
		self.showingAttack = false
		self.frame = 0
	end
end

function Figure:hitDelay()
	local attackSprite = self:attackSprite()

	if attackSprite then
		return (math.clamp(attackSprite.hit or 3, 1, #attackSprite.frames) - 1) / (typeof(attackSprite.fps) ~= "number" and 10 or attackSprite.fps)
	end

	return 0
end

function Figure:attackPoint(p: string, p2: number?)
	return self:pointIn(self:attackSprite(), p, p2)
end

function Figure:spritePoint(p: string, p2: string?, p3: number?)
	return self:pointIn(self.sprites:get(p2 or self.names.normal), p, p3)
end

function Figure:pointIn(p, p2: string, p3: number?)
	local v3 = p and p.points and p.points[p2]

	if not v3 then
		return nil, nil
	end

	local scaleValue = self.scaleValue
	local unit = self.sprites.unit
	local v4

	if self.scaleAtFeet then
		v4 = self.feet
	else
		v4 = math.round(self.feet * scaleValue)
	end

	local v5 = (v3[1] - math.round(p.anchor[1])) * scaleValue
	local v6 = (v3[2] - math.round(p.anchor[2])) * scaleValue
	return v5 * (p3 or self.facing) * unit, (v6 + v4) * unit
end

function Figure:setPosition(lastX: number, lastY: number)
	local sprites = self.sprites
	local snapped = sprites:snap(lastX)
	local snapped2 = sprites:snap(lastY)

	if (snapped ~= self.drawX or snapped2 ~= self.drawY) and not self.hidden then
		self.drawX = snapped
		self.drawY = snapped2
		self.root.Position = UDim2.fromScale(snapped, snapped2)
	end

	if self.attackAt then
		local attackSprite = self:attackSprite()
		local frame = 0
		local attackSequence = self.attackSequence

		if attackSprite and lastX > -100000 and attackSequence and self.clip then
			local v3 = clock() - self.attackAt -- inferred equivalent call
			local v4 = #attackSequence.first / attackSequence.firstFps

			if v3 < v4 then
				frame = attackSequence.first[math.floor(v3 * attackSequence.firstFps) + 1] or 1
			else
				local loop = attackSequence.loop
				frame = loop[math.floor((v3 - v4) * attackSequence.loopFps) % #loop + 1]
			end
		elseif attackSprite and lastX > -100000 then
			local clipFps = self.clipFps or typeof(attackSprite.fps) ~= "number" and 10 or attackSprite.fps
			frame = self.attackFrom + math.floor((clock() - self.attackAt) * clipFps) -- inferred equivalent call

			if self.attackHold and self.attackHold < frame then
				frame = self.attackHold
			elseif #attackSprite.frames < frame then
				frame = not (self.clip and attackSprite.loop) and 0 or (frame - 1) % #attackSprite.frames + 1
			end
		end

		if frame > 0 then
			self.lastX = lastX
			self.lastY = lastY

			if not self.showingAttack or frame ~= self.frame then
				self.showingAttack = true
				self.frame = frame
				self:paint()
			end

			return
		end

		self.attackAt = nil
		self.clip = nil
		self.showingAttack = false
		self.frame = 0
	end

	local v3

	if self.lastX == nil then
		v3 = false
	else
		v3 = math.abs(lastX - self.lastX) + math.abs(lastY - self.lastY) > 0.05
	end

	self.lastX = lastX
	self.lastY = lastY
	local sprite = self.sprite
	local frame = self.stillFrame or 1

	if not self.stillFrame and (v3 or self.idleAnimate) and sprite and #sprite.frames > 1 then
		frame = math.floor((clock() + self.phase) * (typeof(sprite.fps) ~= "number" and 8 or sprite.fps)) % #sprite.frames + 1 -- inferred equivalent call
	end

	if frame ~= self.frame then
		self.frame = frame
		self:paint()
	end
end

function Figure:setStillFrame(stillFrame: number?)
	if stillFrame == self.stillFrame then
		return
	end

	self.stillFrame = stillFrame

	if not self.showingAttack then
		self.frame = stillFrame or 1
		self:paint()
	end
end

function Figure:setFacing(facing: number)
	if facing ~= self.facing then
		self.facing = facing
		self:paint()
	end
end

function Figure:setSquash(squashPx: number)
	if squashPx ~= (self.squashPx or 0) then
		self.squashPx = squashPx
		self.sprites.reset(self.body)
		self.sprites.reset(self.flash)
		self:paint()
	end
end

function Figure:squashLabel(state)
	local squashPx = self.squashPx

	if not squashPx or squashPx == 0 then
		return
	end

	local v3 = squashPx * self.scaleValue
	local size = state.Size
	local position = state.Position
	state.Size = UDim2.fromOffset(size.X.Offset, (math.max(1, size.Y.Offset - v3)))
	state.Position = UDim2.fromOffset(position.X.Offset, position.Y.Offset + v3)
end

function Figure.hasAction(p, p2: string): boolean
	return p.sprites:get(`{p.names.normal}_{p2}`) ~= nil
end

function Figure:setLift(p: number)
	local liftPx = self.sprites:px(p)

	if liftPx ~= (self.liftPx or 0) then
		self.liftPx = liftPx
		self:paint()
	end
end

function Figure.setTilt(_, _: number) end

function Figure.setWalkPhase(_, _: number) end

function Figure:top()
	return self:heightAt(1)
end

function Figure:heightAt(p: number)
	local sprite = self.sprite

	if not sprite then
		return 0
	end

	local v3 = self.scaleValue * (self.baseScale or 1)

	return (math.round(sprite.head or sprite.anchor[2]) * p * v3 - math.round(self.feet * v3) + (self.liftPx or 0)) * self.sprites.unit
end

function Figure:setTint(color: Color3?, tintMix: number?)
	if color == self.tint and tintMix == self.tintMix then
		return
	end

	self.tint = color
	self.tintMix = tintMix
	local label = self.flash.label

	if color and self.flashSprite then
		label.ImageColor3 = color
		self:paint()
	else
		label.ImageTransparency = 1
	end
end

local color = Color3.new(1, 1, 1)
local function multiply(tint: Color3?, color2: Color3?) -- 1 equivalent call inferred from this helper
	if tint and color2 then
		return Color3.new(tint.R * color2.R, tint.G * color2.G, tint.B * color2.B)
	end

	return tint or color2
end

function Figure:setPalette(paletteRecipe)
	self.paletteRecipe = paletteRecipe
	local names = self.names
	local sprites = self.sprites
	local palette = (not paletteRecipe or paletteRecipe.palette ~= "blood" and paletteRecipe.palette ~= "ghoul")
		and "normal"
		or paletteRecipe.palette

	self.palette = palette
	local v3

	if self.action then
		v3 = `{names.normal}_{self.action}`
	else
		v3 = names.normal
	end

	local tint = names.tint
	local v4

	if palette == "blood" then
		v4 = sprites:get(`{v3}_blood`) or sprites:get(names.blood)
	elseif palette == "ghoul" then
		v4 = sprites:get(names.ghoul)
	else
		local variant = self.variant
		v4 = variant and sprites:get(`{v3}_{variant}`)

		if not v4 then
			v4 = sprites:get(v3)
			local v5

			if variant then
				v5 = self.placeholder
			end

			tint = multiply(tint, v5) -- inferred equivalent call
		end
	end

	local sprite = v4 or sprites:get(names.normal)
	self.flashSprite = sprites:get(`{v3}_flash`) or sprites:get(names.flash)
	local imageColor = tint or color

	if self.body.label.ImageColor3 ~= imageColor then
		self.body.label.ImageColor3 = imageColor
	end

	if sprite ~= self.sprite then
		self.sprite = sprite
		self:paint()
	end
end

function Figure:setBaseScale(baseScale: number)
	if baseScale ~= (self.baseScale or 1) then
		self.baseScale = baseScale
		self:paint()
	end
end

function Figure:setOverlay(p: string, flag: boolean)
	local overlays = self.overlays

	if not overlays then
		if not flag then
			return
		end

		overlays = {}
		self.overlays = overlays
		self.bodyNames = {}
		local normal = self.names.normal

		for _, v3 in { normal, `{normal}_smash` } do
			local v4 = self.sprites:get(v3)

			if v4 then
				self.bodyNames[v4] = v3
			end
		end
	end

	local v3 = overlays[p]

	if flag == (v3 ~= nil) then
		return
	end

	if flag then
		overlays[p] = self.sprites.slot(self.root, 4)
	else
		v3.label:Destroy()
		overlays[p] = nil
	end

	self:paint()
end

function Figure:setElite(eliteGlow: Color3?, eliteParts, value: number?)
	self.partScale = value or 1

	if eliteGlow == self.eliteGlow and eliteParts == self.eliteParts then
		return
	end

	local sprites = self.sprites
	self.eliteGlow = eliteGlow

	if eliteGlow and not self.glowSlots then
		self.glowSlots = {}
		self.trailSlots = {}

		for i = 1, #v do
			self.glowSlots[i] = sprites.slot(self.root, 1)
		end

		for k, imageTransparency in v2 do
			local slot = sprites.slot(self.root, 1)
			slot.label.ImageTransparency = imageTransparency
			self.trailSlots[k] = slot
		end
	end

	if self.glowSlots then
		for _, glowSlot in self.glowSlots do
			glowSlot.label.ImageColor3 = eliteGlow or Color3.new(1, 1, 1)
		end

		for _, trailSlot in self.trailSlots do
			trailSlot.label.ImageColor3 = eliteGlow or Color3.new(1, 1, 1)
		end
	end

	if not eliteGlow then
		self.trail = nil
	end

	local partSlots = self.partSlots

	if partSlots then
		for _, partSlot in partSlots do
			sprites:apply(partSlot, nil, 1)
		end
	end

	self.eliteParts = eliteParts

	if eliteParts then
		local partSlots2 = partSlots or {}

		for i = #partSlots2 + 1, #eliteParts do
			partSlots2[i] = sprites.slot(self.root, 4)
		end

		self.partSlots = partSlots2
	end

	self:paint()
end

function Figure:setTrail(trail)
	if not self.glowSlots then
		return
	end

	local trail2 = self.trail

	if trail == nil and trail2 == nil then
		return
	end

	if
		trail
		and trail2
		and trail[1][1] == trail2[1][1]
		and trail[1][2] == trail2[1][2]
		and trail[2][1] == trail2[2][1]
		and trail[2][2] == trail2[2][2]
	then
		return
	end

	self.trail = trail
	self:paint()
end

function Figure:setScale(p: number, flag: boolean?)
	local scaleValue = not (p > 1.25 or p < 0.8) and 1 or p
	local scaleAtFeet = flag == true

	if scaleValue ~= self.scaleValue or scaleAtFeet ~= self.scaleAtFeet then
		self.scaleValue = scaleValue
		self.scaleAtFeet = scaleAtFeet
		self:paint()
	end
end

function Figure:setDepth(p: number)
	if p ~= self.depth then
		self.depth = p
		self.root.ZIndex = p
	end
end

function Figure:setVisible(flag: boolean)
	if flag == not self.hidden then
		return
	end

	self.hidden = not flag

	if not flag then
		Pool.hide(self.root)

		return
	end

	self.drawX = nil
	self.drawY = nil
	Pool.show(self.root)
end

function Figure.destroy(p)
	p.root:Destroy()
end

return Figure