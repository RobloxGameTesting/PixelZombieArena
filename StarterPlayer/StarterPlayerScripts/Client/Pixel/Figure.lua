local LowEnd = require(script.Parent.Parent.LowEnd)
local Pool = require(script.Parent.Parent.Util.Pool)

local Figure = {}
Figure.held = 0
Figure.heldAt = nil

local function clock() -- 6 equivalent calls inferred from this helper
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

local v2 = false
local v3 = -1e999
local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()
local function walkSpeed(p: number): number -- 1 equivalent call inferred from this helper
	if p - v3 >= 0.5 then
		v3 = p
		local v4 = LowEnd.deep()

		if v4 then
			v4 = not isStudio or workspace:GetAttribute("LowWalkOff") ~= true
		end

		v2 = v4
	end

	return if v2 then 0.5 else 1
end

local udim = UDim2.fromOffset(-100000, -100000)
local function stowFlash(flash) -- 3 equivalent calls inferred from this helper
	flash.sprite = nil
	local label = flash.label
	label.ImageTransparency = 1

	if label.Position ~= udim then
		label.Position = udim
	end
end
local v4 = { 0.45, 0.7 }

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
	local v5 = names.shadow and sprites:get(names.shadow)

	if v5 then
		local slot = sprites.slot(object.root, 1)
		slot.label.ImageTransparency = 0.6
		sprites:apply(slot, v5, 1, false, 1, 0, sprites:px(recipe.shadow and recipe.shadow.y or 0))
	end

	object.body = sprites.slot(object.root, 2)
	object.flash = sprites.slot(object.root, 3)

	object.flash.label.Visible = true
	stowFlash(object.flash) -- inferred equivalent call
	object:setPalette(nil)
	object:paint()
	return object
end

function Figure:paint()
	local sprites = self.sprites
	local v5 = self.facing == -1
	local v6 = self.scaleValue * (self.baseScale or 1)
	local v7

	if self.scaleAtFeet then
		v7 = self.feet
	else
		v7 = math.round(self.feet * v6)
	end

	local v8 = v7 - (self.liftPx or 0)
	local v9 = self.sprite
	local v10 = self.flashSprite

	if self.showingAttack then
		v9 = self:attackSprite() or v9
		local v11 = not self.clip and self:actionAttack()
		local v12

		if self.clip then
			v12 = `{self.names.normal}_{self.clip}_flash`
		elseif v11 then
			v12 = `{v11}_flash`
		else
			v12 = self.names.attackFlash
		end

		v10 = v12 and sprites:get(v12)
	end

	sprites:apply(self.body, v9, self.frame, v5, v6, 0, v8)
	self:squashLabel(self.body.label)

	if self.glowSlots then
		local v11

		if self.eliteGlow then
			v11 = v10
		end

		for k, glowSlot in self.glowSlots do
			local v12 = v[k]
			sprites:apply(glowSlot, v11, self.frame, v5, v6, v12[1], v8 + v12[2])
		end

		local trail = self.trail

		for k, trailSlot in self.trailSlots do
			local v12 = trail and trail[k]
			local v13

			if v12 then
				v13 = v11
			end

			sprites:apply(trailSlot, v13, self.frame, v5, v6, not v12 and 0 or v12[1], v8 + (not v12 and 0 or v12[2]))
		end
	end

	local eliteParts = self.eliteParts

	if eliteParts then
		local v11 = sprites:get(self.names.normal)
		local points = v11 and v11.points
		local v12 = not v11 and 0 or math.round(v11.anchor[1])
		local v13 = not v11 and 0 or math.round(v11.anchor[2])
		local v14 = v5 and -1 or 1

		for k, elitePart in eliteParts do
			local partSlot = self.partSlots[k]
			local v15 = points and points[elitePart.x]
			local v16 = points and points[elitePart.y]
			local v17 = v15 and v16 and sprites:get(elitePart.name)

			if v17 then
				local v18 = math.round((v15[1] + (elitePart.dx or 0) - v12) * v6) * v14
				local v19 = v8 + math.round((v16[2] + (elitePart.dy or 0) - v13) * v6)
				sprites:apply(partSlot, v17, 1, v5, v6 * (self.partScale or 1), v18, v19)
			else
				sprites:apply(partSlot, nil, 1)
			end
		end
	end

	local overlays = self.overlays

	if overlays then
		local v11 = self.bodyNames[v9] or self.clip and `{self.names.normal}_{self.clip}`

		for k, overlay in overlays do
			sprites:apply(overlay, v11 and sprites:get(`{v11}_{k}`), self.frame, v5, v6, 0, v8)
		end
	end

	if self.tint and v10 then
		sprites:apply(self.flash, v10, self.frame, v5, v6, 0, v8)
		self.flash.label.ImageTransparency = 1 - (self.tintMix or 1)
		self:squashLabel(self.flash.label)
	elseif self.flash.sprite then
		stowFlash(self.flash) -- inferred equivalent call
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

		local v5

		if self.palette == "blood" then
			v5 = names.attackBlood
		elseif self.palette == "ghoul" then
			v5 = names.attackGhoul
		end

		return v5 and sprites:get(v5) or self:variantSprite(names.attack)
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

function Figure:holdAttackFrame(value: number): boolean
	self.clip = nil
	local attackSprite = self:attackSprite()

	if not attackSprite then
		return false
	end

	local v5 = math.clamp(value, 1, #attackSprite.frames)
	self.clipFps = nil
	self.attackSequence = nil
	self.attackAt = clock() -- inferred equivalent call
	self.attackFrom = v5
	self.attackHold = v5
	self.frame = 0
	return true
end

function Figure.setOverlayAlpha(p, p2: string, value: number)
	local v5 = p.overlays and p.overlays[p2]

	if v5 then
		v5.label.ImageTransparency = 1 - math.clamp(value, 0, 1)
	end
end

function Figure:releaseHold()
	if self.attackAt and self.attackHold then
		self.attackAt = nil
		self.attackHold = nil
		self.showingAttack = false
		self.frame = 0
	end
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
	local v5 = p and p.points and p.points[p2]

	if not v5 then
		return nil, nil
	end

	local scaleValue = self.scaleValue
	local unit = self.sprites.unit
	local v6

	if self.scaleAtFeet then
		v6 = self.feet
	else
		v6 = math.round(self.feet * scaleValue)
	end

	local v7 = (v5[1] - math.round(p.anchor[1])) * scaleValue
	local v8 = (v5[2] - math.round(p.anchor[2])) * scaleValue
	return v7 * (p3 or self.facing) * unit, (v8 + v6) * unit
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
			local v5 = clock() - self.attackAt -- inferred equivalent call
			local v6 = #attackSequence.first / attackSequence.firstFps

			if v5 < v6 then
				frame = attackSequence.first[math.floor(v5 * attackSequence.firstFps) + 1] or 1
			else
				local loop = attackSequence.loop
				frame = loop[math.floor((v5 - v6) * attackSequence.loopFps) % #loop + 1]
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

	local v5

	if self.lastX == nil then
		v5 = false
	else
		v5 = math.abs(lastX - self.lastX) + math.abs(lastY - self.lastY) > 0.05
	end

	self.lastX = lastX
	self.lastY = lastY
	local sprite = self.sprite
	local frame = self.stillFrame or 1

	if not self.stillFrame and (v5 or self.idleAnimate) and sprite and #sprite.frames > 1 then
		local v6 = clock() -- inferred equivalent call
		local v7

		if self.idleAnimate or self.fullSpeed then
			v7 = 1
		else
			v7 = walkSpeed(v6) -- inferred equivalent call
		end

		local v8 = (typeof(sprite.fps) ~= "number" and 8 or sprite.fps) * v7
		frame = math.floor((v6 + self.phase) * v8) % #sprite.frames + 1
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

	local v5 = squashPx * self.scaleValue
	local size = state.Size
	local position = state.Position
	state.Size = UDim2.fromOffset(size.X.Offset, (math.max(1, size.Y.Offset - v5)))
	state.Position = UDim2.fromOffset(position.X.Offset, position.Y.Offset + v5)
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

	local v5 = self.scaleValue * (self.baseScale or 1)

	return (math.round(sprite.head or sprite.anchor[2]) * p * v5 - math.round(self.feet * v5) + (self.liftPx or 0)) * self.sprites.unit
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
	elseif self.flash.sprite then
		stowFlash(self.flash) -- inferred equivalent call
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
	local v5

	if self.action then
		v5 = `{names.normal}_{self.action}`
	else
		v5 = names.normal
	end

	local tint = names.tint
	local v6

	if palette == "blood" then
		v6 = sprites:get(`{v5}_blood`) or sprites:get(names.blood)
	elseif palette == "ghoul" then
		v6 = sprites:get(names.ghoul)
	else
		local variant = self.variant
		v6 = variant and sprites:get(`{v5}_{variant}`)

		if not v6 then
			v6 = sprites:get(v5)
			local v7

			if variant then
				v7 = self.placeholder
			end

			tint = multiply(tint, v7) -- inferred equivalent call
		end
	end

	local sprite = v6 or sprites:get(names.normal)
	self.flashSprite = sprites:get(`{v5}_flash`) or sprites:get(names.flash)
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

		for _, v5 in { normal, `{normal}_smash` } do
			local v6 = self.sprites:get(v5)

			if v6 then
				self.bodyNames[v6] = v5
			end
		end
	end

	local v5 = overlays[p]

	if flag == (v5 ~= nil) then
		return
	end

	if flag then
		overlays[p] = self.sprites.slot(self.root, 4)
	else
		v5.label:Destroy()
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

		for k, imageTransparency in v4 do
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