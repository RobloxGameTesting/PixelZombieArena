local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Guns = require(ReplicatedStorage.Shared.Defs.Guns)
local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Glow = require(script.Parent.Pixel.Glow)
local Pool = require(script.Parent.Util.Pool)
local RainbowBody = require(script.Parent.Pixel.RainbowBody)
local Kit = require(script.Parent.UI.Kit)
local LowEnd = require(script.Parent.LowEnd)
local PixelUi = require(script.Parent.UI.PixelUi)
local Style = require(script.Parent.UI.Style)

local PetFollow = {}
PetFollow.__index = PetFollow

local v = { 60, 85 }
local v2 = { 1.2, 2.2 }

local color = Color3.fromRGB(18, 15, 28)

local v3 = {
	{
		sprite = "fx_pet_gold_sparkle",
		max = 2,
		gap = { 0.9, 1.8 },
		colors = { Color3.fromRGB(255, 232, 120) }
	},
	{
		sprite = "fx_pet_rainbow_sparkle",
		max = 3,
		gap = { 0.45, 0.9 },
		colors = {
			Color3.fromRGB(255, 96, 120),
			Color3.fromRGB(255, 196, 80),
			Color3.fromRGB(120, 255, 140),
			Color3.fromRGB(90, 200, 255),
			Color3.fromRGB(200, 120, 255)
		}
	}
}

local v4 = {
	Shadow = { color = Color3.fromRGB(150, 70, 255), size = 40, transparency = 0.38 }
}

local v5 = {
	Kitsune = {
		sprite = "fx_pet_foxfire",
		spots = {
			{ -8, -16 },
			{ 10, -10 }
		},
		headY = {
			0,
			0,
			1,
			1,
			1,
			0,
			0,
			0,
			0,
			-1,
			0,
			-1,
			0,
			-2,
			-1,
			0,
			1,
			1,
			2,
			1,
			2,
			2,
			2,
			1,
			1,
			2,
			1,
			-2,
			-4,
			-4,
			-2,
			1,
			0,
			0
		}
	}
}

local color2 = Color3.fromRGB(18, 15, 28)

local v6 = {
	default = { 17, 5 },
	Shadow = { 22, 5 },
	NinjaFrog = { 19, 5 },
	NinjaCat = { 20, 5 },
	BabyDragon = { 19, 5 },
	Shiba = { 19, 5 },
	MoonBat = { 21, 5 },
	Snowman = { 20, 5 },
	JingleFawn = { 19, 5 },
	Penguin = { 19, 5 },
	HuskyPup = { 18, 5 },
	YetiCub = { 19, 5 },
	GlacierDrake = { 20, 5 }
}

local v7 = {
	walk = { 1, 2, 3, 4 },
	sit = { 5, 6 },
	hop = { 7, 8 },
	idle = { 1 }
}
local v8 = {
	idle = 6,
	walk = 10,
	run = 12,
	sit = 4,
	wait = 3,
	happy = 12,
	sleep = 3,
	hop = 12
}
local v9 = {
	run = "walk",
	wait = "sit",
	sleep = "sit",
	happy = "hop",
	hop = "walk",
	sit = "walk",
	idle = "walk"
}

local v10 = {
	happy = true,
	hop = true,
	lash = true,
	gulp = true,
	slash = true,
	throw = true,
	charge = true
}

function PetFollow.new(layer, sprites)
	local self = setmetatable({}, PetFollow)
	self.layer = layer
	self.sprites = sprites
	self.id = nil
	self.grade = 0
	self.plain = false
	self.x = 0
	self.y = 0
	self.placed = false
	self.facing = 1
	self.flipSince = nil
	self.vx = 0
	self.vy = 0
	self.idleSince = nil
	self.wanderAt = 0
	self.wanderMoves = 0
	self.wanderX = nil
	self.wanderY = nil
	self.sitting = false
	self.sleeping = false
	self.running = false
	self.hopAt = nil
	self.hopTime = 0.42
	self.anim = nil
	self.animAt = 0
	self.frameTime = 0
	self.parked = true
	self.previewShadow = false
	return self
end

function PetFollow:clip(p: string)
	local sprite = self.sprite

	if not sprite then
		return nil
	end

	if p == "icon" then
		local clip = self:clip("idle")
		local v11 = self.id and Pets.byId[self.id]
		return { clip[math.clamp(math.floor(v11 and v11.iconFrame or 1), 1, #clip)] }, 0, true
	else
		local anims = sprite.anims or v7

		while p and not anims[p] do
			p = v9[p]
		end

		local v11 = p and anims[p] or anims.walk or { 1 }
		local v12

		if sprite.anims then
			local v13 = sprite.animFps

			if not v13 then
				if typeof(sprite.fps) == "table" then
					v13 = sprite.fps
				else
					v13 = nil
				end
			end

			v12 = v13 and v13[p] or v8[p] or 0
		elseif p == "walk" then
			v12 = 8
		elseif p == "sit" then
			v12 = 2
		elseif p == "hop" then
			v12 = 100 / 21
		else
			v12 = 0
		end

		local animLoop = sprite.animLoop
		local v13

		if animLoop and animLoop[p] ~= nil then
			v13 = animLoop[p] ~= false
		else
			v13 = not v10[p]
		end

		return v11, v12, v13
	end
end

function PetFollow:artHop(): boolean
	local anims = self.sprite and self.sprite.anims
	return anims ~= nil and anims.happy ~= nil
end

function PetFollow:build()
	if self.root then
		self.root:Destroy()
		self.root = nil
	end

	local v11 = self.id and Pets.byId[self.id]

	if not v11 then
		return
	end

	local pet = Instance.new("Frame")
	pet.Name = "Pet"
	pet.Size = UDim2.fromScale(1, 1)
	pet.BackgroundTransparency = 1
	pet.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	pet.Parent = self.layer
	self.root = pet
	self.slot = nil
	self.sprite = nil
	self.body = nil
	self.eyes = {}
	self.zzz = nil
	self.sparkles = nil
	self.shadowBig = nil
	self.shadowSmall = nil
	self.shadowState = nil
	self.shadowFacing = nil
	self.glowHolder = nil
	self.glow = nil
	self.glowAt = nil
	self.glowRetryAt = nil
	self.headFx = nil
	self.rainbow = nil
	local v12

	if self.grade >= 2 then
		v12 = not self.plain and self.sprites and self.sprites:get(`pet_{v11.id}_rainbow`)
	else
		v12 = false
	end

	local v13 = not v12

	if v13 then
		if self.grade > 0 then
			v13 = not self.plain and self.sprites and self.sprites:get(`pet_{v11.id}_gold`)
		else
			v13 = false
		end
	end

	local sprite = v13 or self.sprites and self.sprites:get(`pet_{v11.id}`)

	if sprite then
		local holder = self.sprites:holder(pet, 1)
		self.slot = self.sprites.slot(holder, 1)
		self.sprite = sprite

		if v12 then
			self:buildRainbow(v12)
		end

		self:buildShadow(v11.id)
	else
		local rarity = Guns.rarities[v11.tier]
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 1)
		frame.Size = UDim2.fromScale(32, 25.6)
		local backgroundColor

		if rarity then
			backgroundColor = rarity.color
		else
			backgroundColor = Color3.new(1, 1, 1)
		end

		frame.BackgroundColor3 = backgroundColor
		frame.BorderSizePixel = 0
		frame.Parent = pet
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.45, 0)
		uiCorner.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = color
		uiStroke.Thickness = 2
		uiStroke.Parent = frame

		for i = -1, 1, 2 do
			local frame2 = Instance.new("Frame")
			frame2.AnchorPoint = Vector2.new(0.5, 1)
			frame2.Position = UDim2.fromScale(i * 0.28 + 0.5, 0.12)
			frame2.Size = UDim2.fromScale(0.22, 0.3)
			frame2.BackgroundColor3 = frame.BackgroundColor3
			frame2.BorderSizePixel = 0
			frame2.Parent = frame
			local clone = uiStroke:Clone()
			clone.Parent = frame2
			local frame3 = Instance.new("Frame")
			frame3.AnchorPoint = Vector2.new(0.5, 0.5)
			frame3.Position = UDim2.fromScale(i * 0.15 + 0.62, 0.42)
			frame3.Size = UDim2.fromScale(0.12, 0.2)
			frame3.BackgroundColor3 = color
			frame3.BorderSizePixel = 0
			frame3.Parent = frame
			table.insert(self.eyes, { frame = frame3, side = i })
		end

		self.body = frame
	end

	self.parked = true
end

function PetFollow:buildRainbow(sprite)
	local rainbowBody = Instance.new("ImageLabel")
	rainbowBody.Name = "RainbowBody"
	rainbowBody.BackgroundTransparency = 1
	rainbowBody.ResampleMode = Enum.ResamplerMode.Pixelated
	rainbowBody.Size = UDim2.fromScale(1, 1)
	rainbowBody.ImageTransparency = 1
	rainbowBody.ZIndex = self.slot.label.ZIndex
	rainbowBody.Parent = self.slot.label
	RainbowBody.tint(rainbowBody)
	self.rainbow = {
		label = rainbowBody,
		sprite = sprite,
		sheet = nil,
		frame = nil,
		flipped = nil
	}
end

function PetFollow:drawRainbow(frame: number, flipped: boolean)
	local rainbow = self.rainbow

	if not rainbow or rainbow.frame == frame and rainbow.flipped == flipped then
		return
	end

	rainbow.frame = frame
	rainbow.flipped = flipped
	local sprite = rainbow.sprite
	local frame2 = sprite.frames[(frame - 1) % #sprite.frames + 1]
	local frame3 = self.sprite.frames[(frame - 1) % #self.sprite.frames + 1]
	local label = rainbow.label

	if
		frame2[3] ~= frame3[3]
		or frame2[4] ~= frame3[4]
		or (frame2[5] or 0) ~= (frame3[5] or 0)
		or (frame2[6] or 0) ~= (frame3[6] or 0)
	then
		label.ImageTransparency = 1
		return
	end

	if rainbow.sheet ~= sprite.sheet then
		rainbow.sheet = sprite.sheet
		local sheet = self.sprites.data.sheets[sprite.sheet]

		if sheet.content then
			label.ImageContent = sheet.content
		else
			label.Image = sheet.image
		end
	end

	local v11 = frame2[3]
	local v12 = frame2[4]

	if flipped then
		label.ImageRectOffset = Vector2.new(frame2[1] + v11, frame2[2])
		label.ImageRectSize = Vector2.new(-v11, v12)
	else
		label.ImageRectOffset = Vector2.new(frame2[1], frame2[2])
		label.ImageRectSize = Vector2.new(v11, v12)
	end

	label.ImageTransparency = 0
end

function PetFollow:buildShadow(p: string)
	local unit = self.sprites.unit
	local v11 = v6[p] or v6.default
	local function make(p2: number, p3: number) -- 2 equivalent calls inferred from this helper
		local petShadow = PixelUi.ellipse(self.root, p2, p3, color2, color2, unit, 0, 1, 1)
		petShadow.Name = "PetShadow"
		petShadow.AnchorPoint = Vector2.new(0.5, 0.5)
		return petShadow
	end

	self.shadowBig = make(v11[1], v11[2]) -- inferred equivalent call
	self.shadowSmall = make(math.max(4, v11[1] - 6), v11[2]) -- inferred equivalent call
	self.shadowState = nil
	self.shadowFacing = nil
end

local function paintShadow(instance, p: number)
	for _, child in instance:GetChildren() do
		PixelUi.paintRun(child, nil, p)
	end
end

function PetFollow:drawShadow(p: string, p2: number)
	local shadowBig = self.shadowBig
	local shadowSmall = self.shadowSmall

	if not (shadowBig and shadowSmall) then
		return
	end

	local shadowState = (self.inPreview and not self.previewShadow or LowEnd.low() or self.shadowOff) and "off"
		or (p2 > 4.8999999999999995 or p == "happy" and self:artHop()) and "small"
		or "big"

	if shadowState ~= self.shadowState then
		self.shadowState = shadowState
		paintShadow(shadowBig, shadowState == "big" and 0.6 or 1)
		paintShadow(shadowSmall, shadowState == "small" and 0.6 or 1)
	end

	local shadowFacing = self.facing < 0 and -1 or 1

	if shadowFacing ~= self.shadowFacing then
		self.shadowFacing = shadowFacing
		local unit = self.sprites.unit
		local v11 = shadowFacing * -1 * unit
		local v12 = 1 * unit
		shadowBig.Position = UDim2.fromOffset(v11, v12)
		shadowSmall.Position = UDim2.fromOffset(v11, v12)
	end
end

function PetFollow:setPet(id: string?, p, flag: boolean?)
	local v11

	if id == nil then
		v11 = false
	else
		v11 = Pets.byId[id] ~= nil
	end

	if not v11 then
		id = nil
	end

	local grade = not v11 and 0 or Pets.gradeOf(p)
	local plain

	if grade > 0 then
		plain = flag == true
	else
		plain = false
	end

	if id == self.id and grade == self.grade and plain == self.plain then
		return
	end

	self.id = id
	self.grade = grade
	self.plain = plain
	self.flier = id and Pets.byId[id].flier or nil
	self.flyHeight = nil
	self:build()
end

function PetFollow.paintedCenter(data, flag: boolean?)
	local id = data.id
	local v11 = id and data.sprites and data.sprites:get(`pet_{id}`)
	local v12 = v11 and v11.box
	local v13 = id and Pets.byId[id]

	if flag and v12 and v13 and v13.iconBox then
		v12 = v13.iconBox
	end

	if typeof(v12) ~= "table" or #v12 < 4 then
		return nil, nil
	end

	local unit = data.sprites.unit or 2.2222222
	local rest = data.flier and data.flier.rest or 0
	return (v12[1] + v12[3]) / 2 * unit, ((v12[2] + v12[4]) / 2 - rest) * unit
end

function PetFollow:flyLift(p: number, p2: number, flag: boolean)
	local flier = self.flier

	if not flier then
		return 0, false
	end

	local unit = self.sprites and self.sprites.unit or 2.2222222
	local v11 = flier.height * unit
	local v12

	if flag then
		v12 = flier.height
	else
		v12 = flier.rest or 0
	end

	local v13 = v12 * unit
	local flyHeight = self.flyHeight or v13
	local flyHeight2 = flyHeight + (v13 - flyHeight) * math.min(1, p * 6)

	if math.abs(v13 - flyHeight2) < 0.05 then
		flyHeight2 = v13
	end

	self.flyHeight = flyHeight2

	if flyHeight2 < 0.6 then
		return 0, false
	end

	return
		math.max(
			0,
			flyHeight2 + math.sin(p2 * 3.141592653589793 * 2 / (flier.bobTime or 0.8)) * (flier.bob or 0) * unit * math.min(1, flyHeight2 / math.max(v11, 1))
		),
		true
end

local v11 = { idle = true, sit = true, wait = true, sleep = true }
function PetFollow:flyAnim(p: string, flag: boolean)
	if flag and p == "sleep" and self.flier and (self.flier.rest or 0) > 0 and self:hasAnim("wait") then
		return "sleep"
	end

	if flag and v11[p] then
		if self.flier and (self.flier.rest or 0) > 0 then
			return "idle"
		end

		return "walk"
	end

	return p
end

function PetFollow:hop()
	self.hopPending = true
end

function PetFollow:hasAnim(p: string): boolean
	local anims = self.sprite and self.sprite.anims
	return anims ~= nil and anims[p] ~= nil
end

function PetFollow:act(actName: string, p: number?, p2: number?): boolean
	local anims = self.sprite and self.sprite.anims

	if not (anims and anims[actName]) then
		return false
	end

	local clip, v12 = self:clip(actName)
	self.actName = actName
	self.actSeconds = p or not (v12 > 0) and 0.3 or #clip / v12
	self.actPending = true
	self.actAt = nil

	if p2 and p2 ~= 0 then
		self.facing = p2 < 0 and -1 or 1
	end

	return true
end

function PetFollow:startHop(hopAt: number)
	self.hopPending = false

	if not self.root or self.hopAt and hopAt - self.hopAt < 0.42 then
		return
	end

	self.hopAt = hopAt
	self.sitting = false
	self.sleeping = false
	self.idleSince = nil
	self.hopTime = 0.42
	local v12 = 0

	if self:artHop() then
		local clip, v13 = self:clip("happy")

		if clip and v13 > 0 then
			self.hopTime = #clip / v13
			v12 = 1 / v13
		end
	end

	local fxHeart = self.sprites and self.sprites:get("fx_heart")

	if fxHeart then
		self.heartFx = self.heartFx or self:fxSlot()
		self.heartFx.sprite = fxHeart
		self.heartFx.slot.label.ImageTransparency = 1
		self.heartFxAt = hopAt + v12
	else
		local heart = Kit.icon("emoteLove", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED),
			ImageTransparency = 1,
			Parent = self.root
		})

		heart.Name = "Heart"
		task.delay(v12 + 0.9, function()
			heart:Destroy()
		end)
		local heartAt = hopAt + v12
		self.heart = heart
		self.heartAt = heartAt
	end
end

function PetFollow:skillPath(legs, holdUntil: number, holdAnim: string?, facing: number?)
	self.path = {
		legs = legs,
		index = 1,
		holdUntil = holdUntil,
		holdAnim = holdAnim,
		facing = facing
	}
	self.walkBack = nil
end

function PetFollow:stepPath(p: number, p2: number): boolean
	local path = self.path
	local v12 = path.legs[path.index]

	while v12 and v12.t1 <= p2 do
		local x = v12.x
		local y = v12.y
		self.x = x
		self.y = y
		path.index += 1
		path.from = nil
		v12 = path.legs[path.index]
	end

	if v12 then
		if not path.from then
			path.from = { self.x, self.y, p2 }
		end

		local v13 = path.from[1]
		local v14 = path.from[2]
		local v15 = path.from[3]
		local v16 = math.clamp((p2 - v15) / math.max(v12.t1 - v15, 0.001), 0, 1)

		if not v12.linear then
			v16 = v16 * v16 * (3 - v16 * 2)
		end

		local v17 = v13 + (v12.x - v13) * v16
		local v18 = v14 + (v12.y - v14) * v16

		if p > 0 then
			local vx = (v17 - self.x) / p
			local vy = (v18 - self.y) / p
			self.vx = vx
			self.vy = vy
		end

		self.x = v17
		self.y = v18

		if math.abs(v12.x - v13) > 2 then
			self.facing = v13 < v12.x and 1 or -1
		end

		self.pathAnim = v12.anim or "run"
		return true
	elseif p2 < path.holdUntil then
		self.vx = 0
		self.vy = 0

		if path.facing and path.facing ~= 0 then
			self.facing = path.facing < 0 and -1 or 1
		end

		self.pathAnim = path.holdAnim or "idle"
		return true
	else
		self.path = nil
		self.walkBack = true
		self.idleSince = nil
		self.sitting = false
		self.sleeping = false
		self.wanderX = nil
		self.wanderMoves = 0
		return false
	end
end

function PetFollow:park()
	if self.root and not self.parked then
		self.parked = true
		self.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end
end

function PetFollow:steer(p: number, p2: number?, p3: number?, p4: number?)
	local v12 = 0
	local v13 = 0

	if p2 and p3 and p4 then
		local v14 = p2 - self.x
		local v15 = p3 - self.y
		local v16 = math.sqrt(v14 * v14 + v15 * v15)

		if v16 > 0.5 then
			local v17 = math.min(p4, v16 * 10, (math.sqrt(v16 * 1760)))
			v12 = v14 / v16 * v17
			v13 = v15 / v16 * v17
		end
	end

	local v14 = v12 - self.vx
	local v15 = v13 - self.vy
	local v16 = math.sqrt(v14 * v14 + v15 * v15)
	local v17 = p * 1100

	if v17 < v16 then
		v14 = v14 / v16 * v17
		v15 = v15 / v16 * v17
	end

	self.vx += v14
	self.vy += v15
	self.x += self.vx * p
	self.y += self.vy * p
end

function PetFollow:update(p: number, p2: number, data, callback)
	if not self.root then
		return
	end

	local mode = data.mode or "follow"

	if self.hopPending and mode ~= "hidden" then
		self:startHop(p2)
	end

	if mode == "hidden" then
		self:park()
		self.placed = false
		self.vx = 0
		self.vy = 0
		self.path = nil
		self.walkBack = nil
	else
		self.feet = data.feet
		local v12 = self.x - data.x
		local v13 = self.y - data.y
		local v14 = (self.path or self.walkBack) and 840 or 420
		local v15, v16

		if self.placed then
			local v17 = v12 * v12 + v13 * v13

			if v14 * v14 < v17 then
				self.placed = true
				v15 = data.x - (data.facing or 1) * 70
				v16 = data.y + 4
				self.x = v15
				self.y = v16
				self.vx = 0
				self.vy = 0
				self.sitting = false
				self.idleSince = nil
				self.walkBack = nil
				v12 = self.x - data.x
				v13 = self.y - data.y
			end
		else
			self.placed = true
			v15 = data.x - (data.facing or 1) * 70
			v16 = data.y + 4
			self.x = v15
			self.y = v16
			self.vx = 0
			self.vy = 0
			self.sitting = false
			self.idleSince = nil
			self.walkBack = nil
			v12 = self.x - data.x
			v13 = self.y - data.y
		end

		if self.path then
			if mode == "follow" then
				if self:stepPath(p, p2) then
					self:present(p, p2, callback, self.pathAnim or "idle", false)
					return
				end
			else
				self.path = nil
			end

			v12 = self.x - data.x
			v13 = self.y - data.y
		end

		local v17 = math.sqrt(v12 * v12 + v13 * v13)

		if self.walkBack and (mode ~= "follow" or v17 <= 76) then
			self.walkBack = nil
		end

		local v18 = nil
		local v19 = nil
		local v20 = nil

		if mode == "wait" then
			self.sitting = true
			self.sleeping = false
			self.running = false
			self.idleSince = nil
		elseif data.moving then
			self.idleSince = nil
			self.sitting = false
			self.sleeping = false
			self.wanderMoves = 0
			self.wanderX = nil

			if v17 > 125 and not self.walkBack then
				self.running = true
			elseif v17 < 95 or self.walkBack then
				self.running = false
			end

			if v17 > 70 then
				v18 = data.x + v12 / v17 * 70
				v19 = data.y + v13 / v17 * 70
				v20 = if self.running then 420 else 280
			end
		elseif self.walkBack then
			self.idleSince = nil
			self.running = false
			self.sitting = false
			self.sleeping = false
			v18 = data.x + v12 / v17 * 70
			v19 = data.y + v13 / v17 * 70
			v20 = 280
		else
			self.idleSince = self.idleSince or p2
			self.running = false

			if self.sitting and not self.sleeping and p2 - self.idleSince >= 12 then
				self.sleeping = true
			end

			if not self.sitting and p2 - self.idleSince >= 1.2 and not self.wanderX and self.wanderAt <= p2 then
				if self.wanderMoves > 2 then
					self.sitting = true
				elseif self.wanderMoves == 2 then
					local v21 = self.x >= data.x and 1 or -1
					local wanderX = data.x + v21 * 48
					local wanderY = data.y + 6
					self.wanderX = wanderX
					self.wanderY = wanderY
					self.wanderMoves += 1
				else
					local v21 = math.random() * 3.141592653589793 * 2
					local v22 = v[1] + math.random() * (v[2] - v[1])

					local wanderX = data.x + math.cos(v21) * v22
					local wanderY = data.y + math.sin(v21) * v22 * 0.6
					self.wanderX = wanderX
					self.wanderY = wanderY

					self.wanderMoves += 1
				end
			end

			if self.wanderX then
				v18 = self.wanderX
				v19 = self.wanderY
				v20 = 55
			elseif not self.sitting and v17 > 70 then
				v18 = data.x + v12 / v17 * 70
				v19 = data.y + v13 / v17 * 70
				v20 = 280
			end
		end

		self:steer(p, v18, v19, v20)

		if self.wanderX then
			local v21 = self.wanderX - self.x
			local v22 = self.wanderY - self.y

			if v21 * v21 + v22 * v22 <= 9 then
				self.wanderX = nil
				local wanderAt

				if self.wanderMoves > 2 then
					wanderAt = p2
				else
					wanderAt = p2 + v2[1] + math.random() * (v2[2] - v2[1])
				end

				self.wanderAt = wanderAt
			end
		end

		local v21 = math.sqrt(self.vx * self.vx + self.vy * self.vy) > 14

		local v22 = nil
		local facing

		if math.abs(self.vx) > 30 then
			facing = self.vx > 0 and 1 or -1
		else
			facing = not v21
				and (self.sitting or data.moving)
				and math.abs(data.x - self.x) > 6
				and (data.x > self.x and 1 or -1)
				or v22
		end

		if facing and facing ~= self.facing then
			self.flipSince = self.flipSince or p2

			if p2 - self.flipSince >= 0.18 then
				self.facing = facing
				self.flipSince = nil
			end
		else
			self.flipSince = nil
		end

		local v23 = mode ~= "wait" and (v21 or data.moving or self.wanderX ~= nil)

		self:present(
			p,
			p2,
			callback,
			mode == "wait" and "wait" or self.sleeping and "sleep" or self.sitting and "sit" or v21 and (self.running and "run" or "walk") or "idle",
			v23
		)
	end
end

function PetFollow:present(p: number, actAt: number, callback, p2: string, flag: boolean)
	local root = self.root
	local hopState, v12 = self:hopState(actAt)
	local flyLift, v13 = self:flyLift(p, actAt, flag)
	local v14 = v12 + flyLift

	local x = self.x
	local drawnY = self.y + (self.feet or 0)

	if self.sprites then
		x = self.sprites:snap(x)
		drawnY = self.sprites:snap(drawnY)
	end

	if self.parked or self.drawnX ~= x or self.drawnY ~= drawnY then
		self.parked = false
		self.drawnX = x
		self.drawnY = drawnY
		root.Position = UDim2.fromScale(x, drawnY)
	end

	self:setDepth(callback(self.y))

	if self.actPending then
		self.actPending = false
		self.actAt = actAt
		self.anim = nil
	end

	local v15

	if self.actAt and actAt - self.actAt < self.actSeconds then
		v15 = self.actName
	else
		v15 = hopState and "happy" or p2
	end

	self:draw(p, actAt, self:flyAnim(v15, v13), v14)
end

function PetFollow:hopState(p: number)
	if not self.hopAt then
		return false, 0
	end

	local v12 = p - self.hopAt

	if self.hopTime <= v12 then
		self.hopAt = nil
		return false, 0
	end

	if self:artHop() then
		return true, 0
	end

	return true, math.sin(v12 / self.hopTime * 3.141592653589793) * 14
end

function PetFollow:setDepth(zIndex: number)
	local root = self.root

	if root and root.ZIndex ~= zIndex then
		root.ZIndex = zIndex
		local shadowBig = self.shadowBig
		local shadowSmall = self.shadowSmall

		for _, guiObject in root:GetDescendants() do
			if not (guiObject:IsA("GuiObject") and guiObject.Name ~= "Heart" and guiObject.Name ~= "Fx" and guiObject.Name ~= "PetGlow") then
				continue
			end

			if not ((not shadowBig or guiObject ~= shadowBig and not guiObject:IsDescendantOf(shadowBig)) and (not shadowSmall or guiObject ~= shadowSmall and not guiObject:IsDescendantOf(shadowSmall))) then
				continue
			end

			guiObject.ZIndex = zIndex
		end
	end
end

function PetFollow:draw(p: number, animAt: number, p2: string, p3: number)
	local zIndex = self.root.ZIndex
	local v12 = p2 == "sleep"
	local anim = v12 and "wait" or p2
	self:drawZzz(animAt, v12, p3, zIndex)

	if self.grade > 0 then
		self:drawSparkles(animAt, p3, zIndex)
	end

	local v13 = v4[self.id] ~= nil

	if v13 and not self.inPreview or not v13 and self.grade >= 2 then
		self:drawGlow(animAt, p3, zIndex)
	end

	local heartFx = self.heartFxAt and self.heartFx

	if heartFx then
		local v14 = animAt - self.heartFxAt
		local label = heartFx.slot.label

		if v14 >= 0.9 then
			label.ImageTransparency = 1
			self.heartFxAt = nil
		elseif v14 >= 0 then
			heartFx.holder.ZIndex = zIndex + 1
			label.ZIndex = zIndex + 1
			label.ImageTransparency = math.floor(math.clamp((v14 - 0.45) / 0.45, 0, 1) * 3) / 3
			self.sprites:apply(heartFx.slot, heartFx.sprite, 1, false, nil, 0, -self.sprites:px(p3 + 46 + v14 * 18))
		end
	end

	if self.heart then
		local v14 = animAt - (self.heartAt or animAt)

		if self.heart.Parent then
			if v14 >= 0 then
				self.heart.ZIndex = zIndex + 1
				self.heart.Position = UDim2.fromScale(0, -46 - p3 - v14 * 18)
				self.heart.ImageTransparency = math.clamp((v14 - 0.45) / 0.45, 0, 1)
			end
		else
			self.heart = nil
		end
	end

	self.frameTime += p

	if anim ~= self.anim then
		self.anim = anim
		self.animAt = animAt
	end

	if self.slot then
		local clip, v14, v15 = self:clip(anim)
		local v16 = not (v14 > 0) and 0 or math.floor((animAt - self.animAt) * v14)
		local v17

		if v15 then
			v17 = v16 % #clip + 1
		else
			v17 = math.min(v16 + 1, #clip)
		end

		self.sprites:apply(self.slot, self.sprite, clip[v17], self.facing < 0, nil, 0, -self.sprites:px(p3))
		self:drawRainbow(clip[v17], self.facing < 0)
		self:drawShadow(anim, p3)

		if not self.inPreview and v5[self.id] then
			self:drawHeadFx(animAt, clip[v17], p3, zIndex)
		end
	elseif self.body then
		local v14 = anim ~= "walk" and anim ~= "run" and 0 or math.abs((math.sin(self.frameTime * 12))) * 3
		local v15 = (anim == "sit" or anim == "wait") and 0.82 or 1
		self.body.Size = UDim2.fromScale(32, v15 * 25.6)
		self.body.Position = UDim2.fromScale(0, -v14 - p3)
		local v16 = self.facing < 0 and 0.38 or 0.62

		for _, eye in self.eyes do
			eye.frame.Position = UDim2.fromScale(v16 + eye.side * 0.13, 0.42)
		end
	end
end

function PetFollow:setHeadFx(flag: boolean)
	self.headFxOff = not flag
end

function PetFollow:drawHeadFx(p: number, p2: number, p3: number, p4: number)
	local v12 = v5[self.id]
	local headFx = self.headFx

	if headFx == false then
		return
	end

	if not headFx then
		local sprite = self.sprites and self.sprites:get(v12.sprite)

		if not sprite then
			self.headFx = false
			return
		end

		headFx = {
			sprite = sprite,
			fps = self.sprites.fps(sprite, nil, 7),
			items = {},
			z = nil,
			shown = false
		}

		for k in v12.spots do
			headFx.items[k] = self:fxSlot()
		end

		self.headFx = headFx
	end

	local shown = not self.headFxOff

	if headFx.shown ~= shown then
		headFx.shown = shown

		for _, item in headFx.items do
			item.slot.label.ImageTransparency = shown and 0 or 1
		end
	end

	if not shown then
		return
	end

	if headFx.z ~= p4 then
		headFx.z = p4

		for _, item in headFx.items do
			item.holder.ZIndex = p4 + 1
			item.slot.label.ZIndex = p4 + 1
		end
	end

	local v13 = v12.headY[p2] or 0
	local v14 = self.sprites:px(p3)
	local count = #headFx.sprite.frames

	for k, spot in v12.spots do
		local v15 = (k - 1) * 0.5
		local v16 = math.floor(p * headFx.fps + v15 * count) % count + 1
		local v17 = math.round((math.sin((p / 1.6 + v15) * 3.141592653589793 * 2)))
		self.sprites:apply(
			headFx.items[k].slot,
			headFx.sprite,
			v16,
			false,
			nil,
			spot[1] * self.facing,
			spot[2] + v13 + v17 - v14
		)
	end
end

function PetFollow:fxSlot()
	local fx = self.sprites:holder(self.root, 1)
	fx.Name = "Fx"
	local slot = self.sprites.slot(fx, 1)
	slot.label.Name = "Fx"
	slot.label.ImageTransparency = 1
	return { holder = fx, slot = slot }
end

function PetFollow:drawZzz(p: number, flag: boolean, p2: number, p3: number)
	local zzz = self.zzz

	if flag then
		if not zzz then
			zzz = { letters = {} }
			local fxPetZzz = self.sprites and self.sprites:get("fx_pet_zzz")

			if fxPetZzz then
				local fxSlot = self:fxSlot()
				local holder = fxSlot.holder
				local slot = fxSlot.slot
				zzz.holder = holder
				zzz.slot = slot
				zzz.sprite = fxPetZzz
				zzz.fps = self.sprites.fps(fxPetZzz, nil, 4)
			else
				for i = 1, 3 do
					local fx = Instance.new("TextLabel")
					fx.Name = "Fx"
					fx.AnchorPoint = Vector2.new(0.5, 1)
					fx.Size = UDim2.fromScale(12, 12)
					fx.BackgroundTransparency = 1
					fx.FontFace = Style.font.display
					fx.Text = "z"
					fx.TextSize = 10
					fx.TextColor3 = Color3.new(1, 1, 1)
					fx.TextStrokeColor3 = color
					fx.TextTransparency = 1
					fx.TextStrokeTransparency = 1
					fx.Parent = self.root
					zzz.letters[i] = fx
				end
			end

			self.zzz = zzz
		end

		zzz.shown = true
		local v12 = -self.facing * 8

		if zzz.slot then
			zzz.holder.ZIndex = p3 + 1
			zzz.slot.label.ZIndex = p3 + 1
			zzz.slot.label.ImageTransparency = 0
			local v13 = math.floor(p * zzz.fps) % #zzz.sprite.frames + 1
			self.sprites:apply(zzz.slot, zzz.sprite, v13, false, nil, self.sprites:px(v12), -self.sprites:px(p2 + 38))
		else
			for k, letter in zzz.letters do
				local v13 = (p / 2.4 + (k - 1) / #zzz.letters) % 1
				local v14 = math.clamp(math.min(v13 / 0.2, (1 - v13) / 0.3), 0, 1)
				letter.ZIndex = p3 + 1
				letter.TextTransparency = 1 - v14
				letter.TextStrokeTransparency = 1 - v14 * 0.8
				letter.TextSize = math.round(10 + v13 * 6)
				letter.Position = UDim2.fromScale(v12 - self.facing * v13 * 8, -(p2 + 38 + v13 * 14))
			end
		end
	elseif zzz and zzz.shown then
		zzz.shown = false

		if zzz.slot then
			zzz.slot.label.ImageTransparency = 1
		end

		for _, letter in zzz.letters do
			letter.TextTransparency = 1
			letter.TextStrokeTransparency = 1
		end
	end
end

function PetFollow:drawGlow(glowAt: number, p: number, p2: number)
	if not self.sprites then
		return
	end

	if not self.glow then
		if self.glowRetryAt and glowAt < self.glowRetryAt then
			return
		end

		if not self.glowHolder then
			local petGlow = self.sprites:holder(self.root, 0)
			petGlow.Name = "PetGlow"
			self.glowHolder = petGlow
		end

		local v12 = v4[self.id]
		local attach = Glow.attach
		local glowHolder = self.glowHolder

		local v13 = not v12 and 34 or v12.size
		local v14

		if v12 then
			v14 = v12.color
		else
			v14 = Color3.new(1, 1, 1)
		end

		self.glow = attach(glowHolder, "pet", v13, v14, 0, -9)

		if self.glow then
			if v12 then
				self.glow.ImageTransparency = v12.transparency
			end
		else
			self.glowRetryAt = glowAt + 2
			return
		end
	end

	if self.glowHolder.ZIndex ~= p2 - 1 then
		self.glowHolder.ZIndex = p2 - 1
	end

	local glowLift = -self.sprites:px(p)

	if self.glowLift ~= glowLift then
		self.glowLift = glowLift
		self.glow.Position = UDim2.fromOffset(0, -9 + glowLift)
	end

	if v4[self.id] then
		return
	end

	if not self.glowAt or glowAt - self.glowAt >= 1 / 15 then
		self.glowAt = glowAt
		self.glow.ImageColor3 = Color3.fromHSV(glowAt / 4 % 1, 0.55, 1)
	end
end

function PetFollow:drawSparkles(at: number, p: number, p2: number)
	local sparkles = self.sparkles

	if not sparkles then
		local style = v3[self.grade] or v3[1]
		sparkles = {
			nextAt = at + 0.4,
			items = {},
			style = style,
			colorIndex = 0
		}
		local sprite = self.sprites and self.sprites:get(style.sprite)

		for i = 1, style.max do
			local v12 = {}

			if sprite then
				local fxSlot = self:fxSlot()
				local holder = fxSlot.holder
				local slot = fxSlot.slot
				v12.holder = holder
				v12.slot = slot
				v12.sprite = sprite
				v12.fps = self.sprites.fps(sprite, nil, 12)
				v12.life = #sprite.frames / v12.fps
			else
				local fx = Instance.new("Frame")
				fx.Name = "Fx"
				fx.Size = UDim2.fromScale(0, 0)
				fx.BackgroundTransparency = 1
				fx.Parent = self.root
				v12.bars = {}

				for j = 1, 2 do
					local fx2 = Instance.new("Frame")
					fx2.Name = "Fx"
					fx2.AnchorPoint = Vector2.new(0.5, 0.5)
					fx2.BackgroundColor3 = style.colors[1]
					fx2.BackgroundTransparency = 1
					fx2.BorderSizePixel = 0
					fx2.Parent = fx
					v12.bars[j] = fx2
				end

				v12.center = fx
				v12.life = 0.5
			end

			sparkles.items[i] = v12
		end

		self.sparkles = sparkles
	end

	if sparkles.nextAt <= at then
		local style = sparkles.style

		for _, item in sparkles.items do
			if not item.at then
				item.at = at
				item.x = (math.random() * 2 - 1) * 16
				item.y = -(8 + math.random() * 24)

				if item.bars then
					sparkles.colorIndex = sparkles.colorIndex % #style.colors + 1

					for _, bar in item.bars do
						bar.BackgroundColor3 = style.colors[sparkles.colorIndex]
					end
				end

				break
			end
		end

		sparkles.nextAt = at + style.gap[1] + math.random() * (style.gap[2] - style.gap[1])
	end

	for _, item in sparkles.items do
		if not item.at then
			continue
		end

		local v12 = at - item.at

		if item.life <= v12 then
			item.at = nil

			if item.slot then
				item.slot.label.ImageTransparency = 1
			else
				for _, bar in item.bars do
					bar.BackgroundTransparency = 1
				end
			end
		elseif item.slot then
			item.holder.ZIndex = p2 + 1
			item.slot.label.ZIndex = p2 + 1
			item.slot.label.ImageTransparency = 0
			local v13 = math.min(math.floor(v12 * item.fps) + 1, #item.sprite.frames)
			self.sprites:apply(
				item.slot,
				item.sprite,
				v13,
				false,
				nil,
				self.sprites:px(item.x),
				self.sprites:px(item.y - p)
			)
		else
			local v13 = math.sin(v12 / item.life * 3.141592653589793)
			local v14 = v13 * 10 + 3
			item.center.Position = UDim2.fromScale(item.x, item.y - p)
			item.bars[1].Size = UDim2.fromScale(3, v14)
			item.bars[2].Size = UDim2.fromScale(v14, 3)

			for _, bar in item.bars do
				bar.ZIndex = p2 + 1
				bar.BackgroundTransparency = (1 - v13) * 0.5 + 0.1
			end
		end
	end
end

function PetFollow.previewLayer(parent, scale: number)
	local petPreview = Instance.new("Frame")
	petPreview.Name = "PetPreview"
	petPreview.Size = UDim2.fromOffset(1, 1)
	petPreview.BackgroundTransparency = 1
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = scale
	uiScale.Parent = petPreview
	petPreview.Parent = parent
	return petPreview
end

function PetFollow:preview(p: number, p2: number, drawnX: number, drawnY: number, p3: string, value: number?, flag: boolean?)
	if not self.root then
		return
	end

	if self.hopPending then
		self:startHop(p2)
	end

	self.inPreview = flag ~= true
	self.facing = value or 1
	self.sitting = p3 == "sit"
	local hopState, v12 = self:hopState(p2)

	local flyLift, v13 = self:flyLift(p, p2, p3 == "walk" or p3 == "run")
	local v14 = v12 + flyLift

	if self.parked or self.drawnX ~= drawnX or self.drawnY ~= drawnY then
		self.parked = false
		self.drawnX = drawnX
		self.drawnY = drawnY
		self.root.Position = UDim2.fromScale(drawnX, drawnY)
	end

	self:draw(p, p2, hopState and "happy" or self:flyAnim(p3, v13), v14)
end

function PetFollow:destroy()
	if self.root then
		self.root:Destroy()
		self.root = nil
	end
end

return PetFollow