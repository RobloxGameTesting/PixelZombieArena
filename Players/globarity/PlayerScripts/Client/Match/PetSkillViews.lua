local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pets = require(ReplicatedStorage.Shared.Defs.Pets)
local Sounds = require(script.Parent.Parent.Sounds)
local Haptics = require(script.Parent.Parent.Haptics)
local TileStrip = require(script.Parent.Parent.Pixel.TileStrip)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local LowEnd = require(script.Parent.Parent.LowEnd)

local PetSkillViews = {}
PetSkillViews.__index = PetSkillViews

local v = {
	IaiSlash = { shake = 1.5, haptic = 0.25 },
	BigShuriken = { shake = 1.5, haptic = 0.25 },
	TongueLash = { shake = 2.5, haptic = 0.35 },
	FoxfireBurst = { shake = 2.5, haptic = 0.35 },
	ShadowStrike = { shake = 3.5, haptic = 0.5 },
	Swoop = { shake = 1.2, haptic = 0.2 },
	StarQuills = { shake = 1.2, haptic = 0.2 },
	EchoScreech = { shake = 2, haptic = 0.3 },
	EyeOrb = { shake = 2.2, haptic = 0.3 },
	CometRoll = { shake = 2, haptic = 0.3 },
	MoonHowl = { shake = 2.8, haptic = 0.4 },
	SnowballLob = { shake = 1.5, haptic = 0.25 },
	IceLane = { shake = 1.5, haptic = 0.25 },
	FrostBark = { shake = 2.5, haptic = 0.35 },
	BlizzardRoar = { shake = 2.5, haptic = 0.35 },
	FrostBreath = { shake = 3.5, haptic = 0.5 },
	GiftDrop = { shake = 0, haptic = 0.25 }
}

local color = Color3.fromRGB(180, 235, 255)

local color2 = Color3.fromRGB(225, 232, 255)
local color3 = Color3.fromRGB(255, 232, 140)
local color4 = Color3.fromRGB(170, 140, 255)

local color5 = Color3.fromRGB(245, 250, 255)
local color6 = Color3.fromRGB(200, 205, 225)
local color7 = Color3.fromRGB(90, 190, 255)
local color8 = Color3.fromRGB(255, 120, 165)
local color9 = Color3.fromRGB(150, 80, 230)
local color10 = Color3.fromRGB(40, 36, 52)

local color11 = Color3.fromRGB(130, 112, 170)

function PetSkillViews.new(matchView)
	local self = setmetatable({}, PetSkillViews)
	self.matchView = matchView
	self.fires = {}
	self.flying = {}
	self.tongues = {}
	self.pending = {}
	self.waves = {}
	self.orbs = {}

	self.lobs = {}
	self.lobShadows = {}
	self.shadowSets = {}
	self.lanes = {}
	self.storms = {}
	self.breaths = {}
	self.gifts = {}
	self.clock = 0
	return self
end

PetSkillViews.PET_FX_Z = 906000

local function petLayer(p)
	if p and p.layer then
		return p
	end

	local selected = not p and {} or table.clone(p)
	selected.layer = "Enemies"
	selected.z = 906000 + (selected.z or 1)
	return selected
end

function PetSkillViews:pixelFx()
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx

	if not fx then
		return nil
	end

	if self.fxOf ~= fx then
		self.fxOf = fx
		self.fxPet = setmetatable({
			play = function(_, p, p2, p3, state)
				if not (state and state.layer) then
					state = not state and {} or table.clone(state)
					state.layer = "Enemies"
					state.z = 906000 + (state.z or 1)
				end

				return fx:play(p, p2, p3, state)
			end,
			move = function(self, ...)
				return fx:move(...)
			end,
			stop = function(self, ...)
				return fx:stop(...)
			end
		}, {
			__index = function(_, p)
				return fx[p]
			end
		})
	end

	return self.fxPet
end

function PetSkillViews:petLayerFrame()
	return self.matchView.view.layers.Enemies
end

function PetSkillViews:hasSprite(p: string): boolean
	local pixelFx = self:pixelFx()
	return pixelFx ~= nil and pixelFx.sprites:get(p) ~= nil
end

function PetSkillViews:onScreen(p: number, p2: number): boolean
	local view = self.matchView.view
	local visibleSize, v2 = view:getVisibleSize()
	return math.abs(p - view.cameraX) <= visibleSize / 2 + 160 and math.abs(p2 - view.cameraY) <= v2 / 2 + 160
end

function PetSkillViews:playerView(p: number)
	local players = self.matchView.players
	return players and players.views[p]
end

function PetSkillViews:petAt(p: number, p2: number, p3: number)
	local playerView = self:playerView(p)
	local pet = playerView and playerView.pet

	if pet and pet.id and pet.placed then
		return pet.x, pet.y
	end

	return p2, p3
end

function PetSkillViews:enemyAt(p: number)
	local enemies = self.matchView.enemies
	local v2 = enemies and enemies.views[p]

	if v2 then
		return v2.x, v2.y - v2.radius * 0.6
	end

	return nil, nil
end

function PetSkillViews:aimFromPet(data, p: number, p2: number, p3: number, p4: number?, p5: number?)
	local angle = data.angle or 0
	local length = data.length or 160
	local v2 = p4 or (data.x or p) + math.cos(angle) * length
	local v3 = p5 or (data.y or p2 + p3) + math.sin(angle) * length - p3
	local v4 = v2 - p
	local v5 = v3 - p2
	local v6 = math.sqrt(v4 * v4 + v5 * v5)

	if v6 < 8 then
		return angle, length
	end

	return math.atan2(v5, v4), v6
end

local function sheetLabel(sprites, p: string, parent)
	local v2 = sprites:get(p)

	if not v2 then
		return nil, nil
	end

	local sheet = sprites.data.sheets[v2.sheet]
	local frame = v2.frames[1]
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)

	if sheet.content then
		imageLabel.ImageContent = sheet.content
	else
		imageLabel.Image = sheet.image
	end

	imageLabel.ImageRectOffset = Vector2.new(frame[1], frame[2])
	imageLabel.ImageRectSize = Vector2.new(frame[3], frame[4])
	imageLabel.Size = UDim2.fromOffset(frame[3], frame[4])
	imageLabel.Parent = parent
	return imageLabel, frame
end

local function flipRows(p, list, flag: boolean)
	if flag then
		p.ImageRectOffset = Vector2.new(list[1], list[2] + list[4])
		p.ImageRectSize = Vector2.new(list[3], -list[4])
	else
		p.ImageRectOffset = Vector2.new(list[1], list[2])
		p.ImageRectSize = Vector2.new(list[3], list[4])
	end
end

function PetSkillViews:play(p: string, p2: number, p3: number, p4, callback): boolean
	local pixelFx = self:pixelFx()

	if pixelFx and pixelFx:play(p, p2, p3, p4) then
		return true
	end

	if callback then
		callback()
	end

	return false
end

function PetSkillViews:hitSparks(options, color12: Color3, p: number, p2: string?)
	local effects = self.matchView.effects
	local count = 0

	for _, v2 in options or {} do
		if p <= count then
			break
		end

		local enemyAt, v3 = self:enemyAt(v2)

		if not enemyAt then
			continue
		end

		count += 1

		if not (p2 and self:play(p2, enemyAt, v3)) then
			effects:sparks(enemyAt, v3, math.random() * 3.141592653589793 * 2, color12, 3)
		end
	end
end

function PetSkillViews:flashHits(options, p: number, p2: number, p3: number, p4: number?)
	local enemies = self.matchView.enemies

	if not (enemies and enemies.petHit) then
		return
	end

	local v2 = p3 == self.matchView.slot

	for k, v3 in options or {} do
		if k > 16 then
			break
		end

		enemies:petHit(v3, p, p2, v2, p4)
	end
end

function PetSkillViews:feel(p: string, p2: number, value: number?)
	local v2 = v[p]

	if not v2 or p2 ~= self.matchView.slot then
		return
	end

	self.matchView:shake(v2.shake * (value or 1))
	Haptics.play("hit", v2.haptic * (value or 1))
end

function PetSkillViews:sound(p: string, p2: number, p3: number, p4: number, p5: number?, p6: number)
	local v2 = p6 == self.matchView.slot and 1 or 0.45
	Sounds.play(p, self.matchView:volumeAt(p2, p3) * p4 * v2, p5)
end

function PetSkillViews:petSound(p: string, p2: number, p3: number, p4: number, items, value: number?, p5: number?)
	if Sounds.has(p) then
		self:sound(p, p2, p3, value or 1, p5, p4)
	elseif items then
		for _, item in items do
			self:sound(item[1], p2, p3, item[2], item[3], p4)
		end
	end
end

local v2 = {}
local v3 = {}
local color12 = Color3.fromRGB(204, 170, 200)

function v2.IaiSlash(object, data, p)
	local petAt, v4 = object:petAt(data.slot, data.x, data.y)
	local aimFromPet, v5 = object:aimFromPet(data, petAt, v4 - 12, 12)
	object:launchWave(petAt, v4 - 12, aimFromPet, v5)
	object:hitSparks(data.ids, color5, 5)
	object:flashHits(data.ids, data.x, data.y, data.slot)
	object:feel("IaiSlash", data.slot)
	object:petSound("PetIaiWave", petAt, v4, data.slot, {
		{ "KatanaBig", 0.5, 1.4 },
		{ "Dash", 0.35, 1.6 }
	})

	if p and p.pet then
		p.pet:hop()
	end
end

function PetSkillViews:launchWave(p: number, p2: number, angle: number, length: number)
	local pixelFx = self:pixelFx()

	if not pixelFx then
		return
	end

	local v4 = "fx_pet_slash_wave"
	local v5 = pixelFx.sprites:get(v4)
	local v6 = math.cos(angle) < 0
	local rotation = math.deg(angle) - (v6 and 180 or 0)

	local frames = v5 and #v5.frames or nil
	local v7

	if v5 then
		v7 = {
			first = 1,
			count = 1,
			loop = true,
			z = 3,
			flipped = v6,
			rotation = rotation
		}
	else
		local fxProjCrescent = pixelFx.sprites:get("fx_proj_crescent")

		if not fxProjCrescent then
			return
		end

		local directions = fxProjCrescent.directions or #fxProjCrescent.frames
		v7 = {
			first = math.round(math.deg(angle) / (360 / directions)) % directions + 1,
			count = 1,
			z = 3,
			life = 10,
			color = color5
		}
		v4 = "fx_proj_crescent"
	end

	local entry = pixelFx:play(v4, p, p2, v7)

	if entry then
		table.insert(self.waves, {
			x = p,
			y = p2,
			angle = angle,
			length = length,
			travelled = 0,
			entry = entry,
			frames = frames,
			frame = 1,
			flip = v6,
			rotation = rotation
		})
	end
end

function PetSkillViews:launchStrip(name: string, p: number, p2: number, angle: number, length: number, speed: number): boolean
	local pixelFx = self:pixelFx()
	local v4 = pixelFx and pixelFx.sprites:get(name)

	if not v4 then
		return false
	end

	local v5 = math.cos(angle) < 0
	local rotation = math.deg(angle) - (v5 and 180 or 0)
	local entry = pixelFx:play(name, p, p2, {
		first = 1,
		count = 1,
		loop = true,
		z = 3,
		flipped = v5,
		rotation = rotation
	})

	if not entry then
		return false
	end

	table.insert(self.waves, {
		x = p,
		y = p2,
		angle = angle,
		length = length,
		travelled = 0,
		entry = entry,
		frames = #v4.frames,
		frame = 1,
		flip = v5,
		rotation = rotation,
		name = name,
		speed = speed
	})

	return true
end

function v2.BigShuriken(object, data, data2)
	local x = data.x
	local y = data.y

	if data2 then
		x = data2.x
		y = data2.y
	end

	local petAt, v4 = object:petAt(data.slot, x, y)
	local aimFromPet, length = object:aimFromPet(data, petAt, v4 - 12, 12)
	local v5 = {
		x = petAt,
		y = v4 - 12,
		angle = aimFromPet,
		length = length,
		travelled = 0,
		ids = data.ids or {},
		sparked = 0,
		slot = data.slot,
		hits = {},
		hang = data.hang or 0.15,
		back = nil,
		backHits = {}
	}

	for _, id in v5.ids do
		local enemyAt, v6 = object:enemyAt(id)

		if not enemyAt then
			continue
		end

		local v7 = (enemyAt - v5.x) * math.cos(v5.angle) + (v6 - v5.y) * math.sin(v5.angle)
		table.insert(v5.hits, { along = math.max(0, v7), id = id })
	end

	table.sort(v5.hits, function(a, b): boolean
		return a.along > b.along
	end)

	local pixelFx = object:pixelFx()
	local v6 = object:hasSprite("fx_pet_shuriken") and "fx_pet_shuriken" or nil

	if pixelFx and v6 then
		v5.entry = pixelFx:play(v6, v5.x, v5.y, { loop = true })
	end

	if not v5.entry then
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Size = UDim2.fromOffset(44, 44)
		frame.BackgroundColor3 = color6
		frame.BorderSizePixel = 0
		frame.ZIndex = 906060
		local frame2 = Instance.new("Frame")
		frame2.AnchorPoint = Vector2.new(0.5, 0.5)
		frame2.Position = UDim2.fromScale(0.5, 0.5)
		frame2.Size = UDim2.fromScale(1, 1)
		frame2.Rotation = 45
		frame2.BackgroundColor3 = color6
		frame2.BorderSizePixel = 0
		frame2.Parent = frame
		frame.Position = UDim2.fromScale(v5.x, v5.y)
		frame.Parent = object:petLayerFrame()
		v5.frame = frame
	end

	table.insert(object.flying, v5)
	object:petSound("PetShurikenSpin", x, y, data.slot, {
		{ "Throw", 0.9, 0.85 },
		{ "ShurikenStorm", 0.35, 0.8 }
	})
	object:feel("BigShuriken", data.slot)

	if data2 and data2.pet and not data2.pet:hasAnim("throw") then
		data2.pet:hop()
	end
end

function v2.TongueLash(object, data, data2)
	local x = data.x
	local y = data.y

	if data2 then
		x = data2.x
		y = data2.y
	end

	local petAt, v4 = object:petAt(data.slot, x, y)
	local fromY = v4 - 10
	local v5, v6

	if data.endId then
		v5, v6 = object:enemyAt(data.endId)
	end

	local aimFromPet, length = object:aimFromPet(data, petAt, fromY, 10, v5, v6)
	local v7 = {
		fromX = petAt,
		fromY = fromY,
		angle = aimFromPet,
		length = length,
		age = 0
	}
	local petLayerFrame = object:petLayerFrame()
	local pixelFx = object:pixelFx()
	local sprites = pixelFx and pixelFx.sprites

	if sprites and sprites:get("fx_pet_tongue") then
		local holder = sprites:holder(petLayerFrame, 906055)
		holder.Position = UDim2.fromScale(petAt, fromY)
		local tip, tipRect = sheetLabel(sprites, "fx_pet_tongue_tip", holder)
		local flip = math.cos(aimFromPet) < 0

		if tip then
			tip.ZIndex = 2
			flipRows(tip, tipRect, flip)
		end

		local strip = TileStrip.new(holder, 1)
		local fxPetTongue = sprites:get("fx_pet_tongue")
		v7.holder = holder
		v7.strip = strip
		v7.bodySprite = fxPetTongue
		v7.sprites = sprites
		v7.flip = flip
		local unit = sprites.unit
		v7.tip = tip
		v7.tipRect = tipRect
		v7.unit = unit
	else
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0, 0.5)
		frame.Size = UDim2.fromOffset(0, 9)
		frame.BackgroundColor3 = color8
		frame.BorderSizePixel = 0
		frame.ZIndex = 906055
		frame.Position = UDim2.fromScale(petAt, fromY)
		frame.Parent = petLayerFrame
		v7.frame = frame
	end

	table.insert(object.tongues, v7)
	local pet = data2 and data2.pet
	local v8 = pet and pet:act("lash", 0.36, (math.cos(aimFromPet)))

	if data.pull then
		object.matchView.dropViews:pull(data.pull.id, data.pull.x, data.pull.y, object.matchView.time, 0.15, 0.35)
	end

	object:hitSparks(data.ids, color8, 7, "fx_pet_tongue_hit")

	if pet and not v8 then
		pet:hop()
	end

	object:later(0.36, function()
		if pet and pet.placed then
			pet:act("gulp")
			local petAt2, v9 = object:petAt(data.slot, x, y)
			object:petSound("PetGulp", petAt2, v9, data.slot)
		end
	end)
	object:petSound("PetTongue", x, y, data.slot, {
		{ "Dash", 0.6, 1.5 }
	})
	object:later(0.12, function()
		local v9, v10

		if data.endId then
			v9, v10 = object:enemyAt(data.endId)
		end

		if v9 and not object:play("fx_pet_tongue_hit", v9, v10, { scale = 1.5 }) then
			object.matchView.effects:sparks(v9, v10, math.random() * 3.141592653589793 * 2, color8, 5)
		end

		object:flashHits(data.ids, petAt, fromY, data.slot, 0.05)
		object:feel("TongueLash", data.slot)

		if not Sounds.has("PetSlap") then
			object:sound("Impact", x, y, 0.7, 1.2, data.slot)

			return
		end

		local v11 = v9 or x
		local v12 = v10 or y
		object:sound("PetSlap", v11, v12, 1.4, 0.9, data.slot)

		for i = 1, math.min(#(data.ids or {}) - 1, 3) do
			object:later(i * 0.05, function()
				object:sound("PetSlap", v11, v12, 1, i * 0.06 + 1, data.slot)
			end)
		end
	end)
end

function PetSkillViews:smoke(p: number, p2: number, delay: number?)
	if
		self:play("fx_pet_smoke", p, p2 - 10, delay and { delay = delay } or nil)
		or self:play("fx_blink", p, p2 - 10, { color = color11, delay = delay })
	then
		return
	end

	if not delay then
		self.matchView.effects:puff(p, p2 - 12, 20, color10, 0.35)
	end
end

function PetSkillViews:shadowAppear(p, p2: number, p3: number, p4: number, p5: number)
	local pet = p and p.pet
	local pixelFx = self:pixelFx()

	if not (pet and pet.id and pixelFx) then
		return
	end

	local v4 = `pet_{pet.id}`

	if (pet.grade or 0) > 0 and not pet.plain and pixelFx.sprites:get(`{v4}_gold`) then
		v4 ..= "_gold"
	end

	local v5 = pixelFx.sprites:get(v4)
	local happy = v5 and v5.anims and v5.anims.happy

	if not happy then
		return
	end

	pixelFx:play(v4, p2, p3, {
		first = happy[1],
		count = #happy,
		fps = #happy / p5,
		flipped = p4 < 0,
		z = 3
	})

	for i = 1, 2 do
		local v6 = (i / 2 + math.random() * 0.15) * 3.141592653589793 * 2
		local v7 = 18 + math.random() * 26
		self:play("fx_pet_shadow_spark", p2 + math.cos(v6) * v7, p3 - 12 + math.sin(v6) * v7 * 0.7, {
			z = 3
		})
	end
end

function PetSkillViews:shadowSpin(data, p: number, flag: boolean)
	local v4 = p % 2 == 0
	local effects = self.matchView.effects
	local count = 0

	for _, v5 in data.ids or {} do
		if count >= 8 then
			break
		end

		local enemyAt, v6 = self:enemyAt(v5)

		if not enemyAt then
			continue
		end

		count += 1

		local v7 = (math.deg((math.atan2(v6 - data.y, enemyAt - data.x))) + 90) % 180
		local flipped = (math.abs(v7 - 135) > math.abs(v7 - 45)) ~= v4
		local v8 = v6 - 12

		if not self:play("fx_pet_shadow_slash", enemyAt, v8, { flipped = flipped, z = 3 }) then
			effects:sparks(enemyAt, v8, math.random() * 3.141592653589793 * 2, color9, 3)
		end

		self:play("fx_pet_shadow_hit", enemyAt, v8, { z = 4 })
	end

	self:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
	self:feel("ShadowStrike", data.slot, flag and 1.15 or 0.85)
	self:petSound("PetShadowSwing", data.x, data.y, data.slot, {
		{ "KatanaBig", 0.55, v4 and 0.95 or 0.82 }
	}, 1, v4 and 1 or 0.92)

	if flag then
		self:sound("AbomSmash", data.x, data.y, 0.8, 0.85, data.slot)
	end
end

function PetSkillViews:later(p: number, fn)
	table.insert(self.pending, {
		at = self.clock + p,
		fn = fn
	})
end

function v2.ShadowStrike(object, data, p)
	local shadowStrike = Pets.skills.ShadowStrike
	local spins = shadowStrike.spins or 1
	local v4 = shadowStrike.windup + (spins - 1) * shadowStrike.spinGap + 0.35
	local petAt, v5 = object:petAt(data.slot, data.fromX or data.x, data.fromY or data.y)
	local v6 = data.x < petAt and -1 or 1
	object:smoke(petAt, v5)
	object:smoke(data.x, data.y)
	object:smoke(petAt, v5, v4)
	object:shadowAppear(p, data.x, data.y, v6, v4)

	for i = 1, spins do
		object:later(shadowStrike.windup + (i - 1) * shadowStrike.spinGap, function()
			object:shadowSpin(data, i, i == spins)
		end)
	end

	if p then
		p.petAwayUntil = object.matchView.time + v4
	end

	object:petSound("PetShadowPoof", petAt, v5, data.slot, {
		{ "NinjaPoof", 0.6 }
	})

	if Sounds.has("PetShadowPoof") then
		object:later(v4, function()
			object:sound("PetShadowPoof", petAt, v5, 0.8, 1.08, data.slot)
		end)
	end
end

function v2.FoxfireBurst(object, data, data2)
	local v4 = data.fromX or data.x
	local v5 = data.fromY or data.y

	if data2 then
		v4 = data2.x
		v5 = data2.y
	end

	local effects = object.matchView.effects
	local r = data.r or 130
	local whirl = data.whirl or 0
	effects:arcPiece(v4, v5 - 12, data.x, data.y - 12, color7, 5, 0.15)

	if whirl > 0 and not object:play("fx_foxfire_whirl", data.x, data.y - 6, { z = 3 }) then
		for i = 1, 4 do
			local v6 = i / 4 * 3.141592653589793 * 2
			object:play("fx_pet_foxfire", data.x + math.cos(v6) * r * 0.45, data.y - 6 + math.sin(v6) * r * 0.3, {
				life = whirl,
				z = 3
			})
		end
	end

	object:petSound("PetFoxWhirl", data.x, data.y, data.slot, {
		{ "FrostBurst", 0.3, 1.7 }
	})

	local grade = data2 and data2.pet and data2.pet.grade or 0

	local v6 = grade >= 2 and "fx_foxfire_burst_rainbow" or grade == 1 and "fx_foxfire_burst_gold" or "fx_foxfire_burst"

	local v7 = not object:hasSprite(v6) and "fx_foxfire_burst" or v6

	object:later(whirl, function()
		object:play(v7, data.x, data.y, { z = 3 }, function()
			effects:ring(data.x, data.y - 6, r, color7)
		end)
		object:play("fx_foxfire_scorch", data.x, data.y, { layer = "Marks" })
		object:hitSparks(data.ids, color7, 6, "fx_foxfire_hit")
		object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
		local enemies = object.matchView.enemies

		if data.burn and enemies and enemies.blueBurn then
			for _, v8 in data.ids or {} do
				enemies:blueBurn(v8, data.burn)
			end
		end

		object:feel("FoxfireBurst", data.slot)
		object:petSound("PetFoxBurst", data.x, data.y, data.slot, {
			{ "PlasmaPop", 1, 0.7 },
			{ "FrostBurst", 0.35, 1.1 }
		})
	end)
end

function v2.TentacleSnare(object, data, p)
	local r = data.r or 120
	object:play("fx_pet_snare", data.x, data.y, { z = 3 }, function()
		local effects = object.matchView.effects
		effects:ring(data.x, data.y - 6, r, color12)
		effects:ring(data.x, data.y - 6, r * 0.6, color12)
	end)
	object:hitSparks(data.ids, color12, 6, "fx_pet_snare_hit")
	object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
	object:feel("FoxfireBurst", data.slot)
	object:petSound("PetSnare", data.x, data.y, data.slot, {
		{ "AbomSmash", 0.5, 1.4 },
		{ "FrostBurst", 0.25, 0.8 }
	})

	if p and p.pet then
		p.pet:act("happy")
	end
end

local function line(object, petAt: number, p: number, aimFromPet: number, p2: number, color13: Color3, p3: number) -- 2 equivalent calls inferred from this helper
	object.matchView.effects:arcPiece(
		petAt,
		p,
		petAt + math.cos(aimFromPet) * p2,
		p + math.sin(aimFromPet) * p2,
		color13,
		p3,
		0.18
	)
end

function v2.Swoop(object, data, p)
	local petAt, v4 = object:petAt(data.slot, data.x, data.y)
	local aimFromPet, v5 = object:aimFromPet(data, petAt, v4 - 12, 12)

	if not object:launchStrip("fx_pet_swoop", petAt, v4 - 12, aimFromPet, v5, 1000) then
		line(object, petAt, v4 - 12, aimFromPet, v5, color2, 6) -- inferred equivalent call
	end

	object:hitSparks(data.ids, color2, 5)
	object:flashHits(data.ids, data.x, data.y, data.slot)
	object:feel("Swoop", data.slot)
	object:petSound("PetSwoop", petAt, v4, data.slot, {
		{ "Dash", 0.45, 1.3 }
	})

	if p and p.pet then
		p.pet:hop()
	end
end

function v2.StarQuills(object, data, p)
	local petAt, v4 = object:petAt(data.slot, data.x, data.y)
	local r = data.r or 100
	object:play("fx_pet_quills", petAt, v4 - 8, { z = 3 }, function()
		object.matchView.effects:ring(petAt, v4 - 6, r, color3)
	end)
	object:hitSparks(data.ids, color3, 5)
	object:flashHits(data.ids, data.x, data.y, data.slot)
	object:feel("StarQuills", data.slot)
	object:petSound("PetQuills", petAt, v4, data.slot, {
		{ "PierceDing", 0.4, 1.3 }
	})

	if p and p.pet then
		p.pet:hop()
	end
end

function v2.EchoScreech(object, data, p)
	local petAt, v4 = object:petAt(data.slot, data.x, data.y)
	local length = data.length or 170
	local aimFromPet = object:aimFromPet(data, petAt, v4 - 12, 12)
	local flipped = math.cos(aimFromPet) < 0
	local v5 = {
		z = 3,
		flipped = flipped,
		rotation = math.deg(aimFromPet) - (flipped and 180 or 0)
	}
	object:play("fx_pet_echo", petAt, v4 - 12, v5, function()
		local effects = object.matchView.effects

		for i = 1, 3 do
			local v6 = length * i / 3
			effects:ring(
				petAt + math.cos(aimFromPet) * v6 * 0.5,
				v4 + math.sin(aimFromPet) * v6 * 0.5,
				v6 * 0.4,
				color4
			)
		end
	end)
	object:hitSparks(data.ids, color4, 6)
	object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
	object:feel("EchoScreech", data.slot)
	object:petSound("PetEcho", petAt, v4, data.slot, {
		{ "Laser", 0.35, 1.8 }
	})

	if p and p.pet then
		p.pet:hop()
	end
end

local color13 = Color3.fromRGB(255, 60, 60)
function v2.EyeOrb(object, data, p)
	local petAt, v4 = object:petAt(data.slot, data.fromX or data.x, data.fromY or data.y)
	local fromY = v4 - 12
	local x = data.x
	local y = data.y
	local time = math.max(0.05, tonumber(data.time) or 0.3)
	local pixelFx = object:pixelFx()
	local v5 = math.atan2(y - fromY, x - petAt)

	local entry = pixelFx and pixelFx:play("fx_watcher_orb", petAt, fromY, {
		loop = true,
		always = true,
		fps = 12,
		z = 4,
		rotation = math.deg(v5),
		glow = "orb",
		glowColor = color13
	})

	table.insert(object.orbs, {
		entry = entry,
		fromX = petAt,
		fromY = fromY,
		toX = x,
		toY = y,
		start = object.clock,
		time = time,
		slot = data.slot,
		radius = data.r or 115
	})

	object:petSound("PetEyeSweep", petAt, fromY, data.slot, {
		{ "PlasmaPop", 0.35, 0.7 }
	})

	if p and p.pet then
		p.pet:hop()
	end
end

function PetSkillViews:updateOrbs()
	local pixelFx = self:pixelFx()

	for i = #self.orbs, 1, -1 do
		local orb = self.orbs[i]
		local v4 = (self.clock - orb.start) / orb.time

		if v4 >= 1 then
			if orb.entry and pixelFx then
				pixelFx:stop(orb.entry)
			end

			table.remove(self.orbs, i)
			self:orbPop(orb)
		elseif orb.entry and pixelFx then
			pixelFx:move(orb.entry, orb.fromX + (orb.toX - orb.fromX) * v4, orb.fromY + (orb.toY - orb.fromY) * v4)
		end
	end
end

function PetSkillViews:orbPop(data)
	local matchView = self.matchView
	local toX = data.toX
	local toY = data.toY

	if not self:onScreen(toX, toY) then
		return
	end

	self:play("fx_watcher_pop", toX, toY, { fps = 16, life = 0.3125, z = 6 }, function()
		matchView.effects:burst(toX, toY, data.radius * 0.6, color13)
		matchView.effects:ring(toX, toY, data.radius, color13)
	end)
	self:feel("EyeOrb", data.slot)
	self:petSound("PetEyeOrbPop", toX, toY, data.slot, {
		{ "SmallExplosion", 0.5, 0.85 }
	})
end

function v2.CometRoll(object, data, _)
	local petAt, v4 = object:petAt(data.slot, data.x, data.y)
	local aimFromPet, v5 = object:aimFromPet(data, petAt, v4 - 6, 6)
	local speed = data.speed or 720

	if not object:launchStrip("fx_pet_comet", petAt, v4 - 6, aimFromPet, v5, speed) then
		line(object, petAt, v4 - 6, aimFromPet, v5, color3, 10) -- inferred equivalent call
	end

	for k, v6 in data.ids or {} do
		if k > 8 then
			break
		end

		local enemyAt, v7 = object:enemyAt(v6)

		if enemyAt then
			object:later(
				math.max(0, (enemyAt - petAt) * math.cos(aimFromPet) + (v7 - v4) * math.sin(aimFromPet)) / speed,
				function()
					object.matchView.effects:sparks(enemyAt, v7 - 10, aimFromPet, color3, 3)
				end
			)
		end
	end

	object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
	object:feel("CometRoll", data.slot)
	object:petSound("PetComet", petAt, v4, data.slot, {
		{ "Dash", 0.4, 0.7 },
		{ "Impact", 0.3, 1.2 }
	})
end

function v2.MoonHowl(object, data, _)
	local r = data.r or 100
	object:play("fx_pet_moonbeam", data.x, data.y, { z = 3 }, function()
		local effects = object.matchView.effects
		effects:ring(data.x, data.y - 6, r, color2)
		effects:arcPiece(data.x, data.y - 6, data.x, data.y - 160, color2, 14, 0.25)
	end)
	object:hitSparks(data.ids, color2, 6)
	object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
	object:feel("MoonHowl", data.slot, (data.pillar or 1) == 1 and 1 or 0.5)
	object:petSound("PetMoonbeam", data.x, data.y, data.slot, {
		{ "ThunderStrike", 0.3, 1.4 }
	})
end

local color14 = Color3.fromRGB(18, 15, 28)
local v4 = { 0.82, 0.55 }

local v5 = { 0.05, 0.09, 0.2 }

local v6 = {
	{ "fx_frost_flake_s", 0.25 },
	{ "fx_frost_flake_m", 0.4 },
	{ "fx_frost_flake_l", 0.35 }
}

local function gradeOf(p) -- 6 equivalent calls inferred from this helper
	return p and p.pet and p.pet.grade or 0
end

function PetSkillViews:graded(p: string, p2: number)
	local pixelFx = self:pixelFx()

	if not pixelFx then
		return p
	end

	if p2 >= 2 and pixelFx.sprites:get(p .. "_rainbow") then
		return p .. "_rainbow"
	end

	if p2 >= 1 and pixelFx.sprites:get(p .. "_gold") then
		return p .. "_gold"
	end

	return p
end

function PetSkillViews:frostHits(options, p: number, p2: number)
	local graded = self:graded("fx_pet_frost_hit", p)
	local count = 0

	for _, v7 in options or {} do
		if p2 <= count then
			break
		end

		local enemyAt, v8 = self:enemyAt(v7)

		if not (enemyAt and self:onScreen(enemyAt, v8)) then
			continue
		end

		count += 1

		if not self:play(graded, enemyAt, v8, { z = 4 }) then
			self.matchView.effects:sparks(enemyAt, v8, math.random() * 3.141592653589793 * 2, color, 3)
		end
	end
end

function PetSkillViews:moveToSpot(p, data, p2: number, p3: string?, options)
	local pet = p and p.pet

	if not (pet and pet.id and data.spotX) then
		return
	end

	local time = self.matchView.time
	local v7 = {
		{
			x = data.spotX,
			y = data.spotY - 14,
			t1 = time + (data.windup or 0.25),
			anim = "run"
		}
	}

	for _, v8 in options or {} do
		table.insert(v7, v8)
	end

	pet:skillPath(v7, time + p2, p3, (math.cos(data.angle or 0)))
end

local function petAct(p, items, p2: number, p3: number?)
	local pet = p and p.pet

	if not pet then
		return
	end

	for _, item in items do
		if pet:act(item, p2, p3) then
			return
		end
	end

	pet:hop()
end

function PetSkillViews:groundCircle(p: number, p2: number, p3: number, imageColor: Color3, imageTransparency: number)
	local pixel = self.matchView.pixel

	if not pixel then
		return nil
	end

	local unit = pixel.unit
	return PixelUi.flatGlow(unit, {
		Position = UDim2.fromScale(math.round(p / unit) * unit, math.round(p2 / unit) * unit),
		Size = UDim2.fromOffset(p3 * 2, p3 * 2),
		ImageColor3 = imageColor,
		ImageTransparency = imageTransparency,
		ZIndex = 18,
		Parent = self.matchView.view.layers.Aura
	}, false, 1)
end

function v3.SnowballLob(object, data, p)
	local points = data.points or {}
	local clock = object.clock
	local windup = data.windup or 0.25
	local gap = data.gap or 0.2
	local time = data.time or 0.5
	local v7 = {}

	for i = 1, #points // 2 do
		local groundCircle = object:groundCircle(points[i * 2 - 1], points[i * 2], data.r or 50, color14, v4[1])

		if groundCircle then
			v7[i] = {
				frame = groundCircle,
				from = clock,
				land = clock + windup + (i - 1) * gap + time
			}
		end
	end

	object.lobShadows[data.slot] = v7
	table.insert(object.shadowSets, v7)

	if p and p.pet then
		p.pet:act("charge", windup, nil)
	end
end

function v2.SnowballLob(object, data, p)
	local petAt, v7 = object:petAt(data.slot, data.fromX or data.x, data.fromY or data.y)
	local fromY = v7 + 14
	local time = math.max(0.05, tonumber(data.time) or 0.5)
	local lobShadow = object.lobShadows[data.slot]
	local shadow = lobShadow and lobShadow[data.ball or 1]

	if shadow then
		lobShadow[data.ball or 1] = nil
	else
		local groundCircle = object:groundCircle(data.x, data.y, data.r or 50, color14, v4[2])
		shadow = groundCircle and {
			frame = groundCircle,
			from = object.clock,
			land = object.clock + time
		}
	end

	local pixelFx = object:pixelFx()
	local entry = pixelFx and pixelFx:play("fx_pet_snowball", petAt, fromY - 16, {
		loop = true,
		always = true,
		z = 6
	})
	local frame

	if not entry then
		frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Size = UDim2.fromOffset(14, 14)
		frame.BackgroundColor3 = Color3.fromRGB(240, 248, 255)
		frame.BorderSizePixel = 0
		frame.ZIndex = 906060
		frame.Position = UDim2.fromScale(petAt, fromY - 16)
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = frame
		frame.Parent = object:petLayerFrame()
	end

	local v8 = data.x - petAt
	local v9 = data.y - fromY
	table.insert(object.lobs, {
		entry = entry,
		ball = frame,
		shadow = shadow,
		fromX = petAt,
		fromY = fromY,
		toX = data.x,
		toY = data.y,
		start = object.clock,
		time = time,
		arc = math.max(60, math.sqrt(v8 * v8 + v9 * v9) * 0.35),
		slot = data.slot,
		radius = data.r or 50,
		grade = p and p.pet and p.pet.grade or 0
	})

	petAct(p, { "throw" }, 0.2, data.x < petAt and -1 or 1)
	object:petSound("PetSnowThrow", petAt, v7, data.slot, {
		{ "Throw", 0.35, 1.3 }
	})
end

function PetSkillViews:updateLobs()
	local pixelFx = self:pixelFx()

	for i = #self.lobs, 1, -1 do
		local lob = self.lobs[i]
		local v7 = math.clamp((self.clock - lob.start) / lob.time, 0, 1)

		if v7 >= 1 then
			if lob.entry and pixelFx then
				pixelFx:stop(lob.entry)
			end

			if lob.ball then
				lob.ball:Destroy()
			end

			if lob.shadow then
				lob.shadow.frame:Destroy()
				lob.shadow.done = true
			end

			table.remove(self.lobs, i)
			self:lobSplat(lob)
		else
			local v8 = lob.fromX + (lob.toX - lob.fromX) * v7
			local v9 = lob.fromY + (lob.toY - lob.fromY) * v7
			local v10 = 4 * lob.arc * v7 * (1 - v7) + (1 - v7) * 16

			if lob.entry and pixelFx then
				pixelFx:move(lob.entry, v8, v9 - v10)
			elseif lob.ball then
				lob.ball.Position = UDim2.fromScale(v8, v9 - v10)
			end
		end
	end

	for i = #self.shadowSets, 1, -1 do
		local v7 = false

		for _, v8 in self.shadowSets[i] do
			if v8.done then
				continue
			end

			if self.clock > v8.land + 0.5 then
				v8.frame:Destroy()
				v8.done = true
			else
				local v9 = math.clamp((self.clock - v8.from) / math.max(v8.land - v8.from, 0.001), 0, 1)
				v8.frame.ImageTransparency = v4[1] + (v4[2] - v4[1]) * v9
				v7 = true
			end
		end

		if not v7 then
			table.remove(self.shadowSets, i)
		end
	end
end

function PetSkillViews:lobSplat(data)
	local toX = data.toX
	local toY = data.toY

	if not self:onScreen(toX, toY) then
		return
	end

	self:play(self:graded("fx_pet_snowball_splat", data.grade or 0), toX, toY, { z = 3 }, function()
		local effects = self.matchView.effects
		effects:burst(toX, toY, data.radius * 0.7, color)
		effects:ring(toX, toY, data.radius * 0.55, color)
	end)
	self:feel("SnowballLob", data.slot, 0.6)
	self:petSound("PetSnowSplat", toX, toY, data.slot, {
		{ "Impact", 0.25, 1.3 }
	})
end

function v2.SnowballHit(object, data, p)
	object:frostHits(data.ids, gradeOf(p), 6) -- inferred equivalent call
	object:flashHits(data.ids, data.x, data.y, data.slot)
end

function v3.IceLane(object, data, p)
	local time = object.matchView.time
	local windup = data.windup or 0.25
	local speed = data.speed or 300
	local length = data.length or 300
	local angle = data.angle or 0
	local t1 = time + windup + length / speed
	object:moveToSpot(p, data, windup + length / speed + 0.2, "idle", {
		{
			x = data.spotX + math.cos(angle) * length,
			y = data.spotY + math.sin(angle) * length - 14,
			t1 = t1,
			anim = "slide",
			linear = true
		}
	})
end

function v2.IceLane(object, data, p)
	local x = data.x
	local y = data.y
	local angle = data.angle or 0
	local length = data.length or 300
	local speed = data.speed or 300
	local width = (data.width or 30) * 2
	local v7 = {
		x = x,
		y = y,
		angle = angle,
		length = length,
		speed = speed,
		width = width,
		trail = data.trail or 1.5,
		start = object.clock,
		sprayAt = 0,
		slot = data.slot,
		grade = p and p.pet and p.pet.grade or 0
	}

	local pixelFx = object:pixelFx()
	local sprites = pixelFx and pixelFx.sprites
	local v8 = gradeOf(p) -- inferred equivalent call
	local sprite = sprites and sprites:get(object:graded("fx_pet_ice_lane", v8))

	if sprite then
		local holder = sprites:holder(object.matchView.view.layers.Marks, 3)
		holder.Position = UDim2.fromScale(x, y)
		local strip = TileStrip.new(holder, 1)
		v7.holder = holder
		v7.strip = strip
		v7.sprite = sprite
		v7.sprites = sprites
		v7.strip:setTransparency(0.38)
		v7.flip = math.cos(angle) < 0
	else
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundColor3 = color
		frame.BackgroundTransparency = 0.45
		frame.BorderSizePixel = 0
		frame.ZIndex = 3
		frame.Rotation = math.deg(angle)
		frame.Size = UDim2.fromOffset(0, width)
		frame.Position = UDim2.fromScale(x, y)
		frame.Parent = object.matchView.view.layers.Marks
		v7.frame = frame
	end

	table.insert(object.lanes, v7)
	local v9 = math.cos(angle)
	local v10 = math.sin(angle)

	for k, v11 in data.ids or {} do
		local enemyAt, v12 = object:enemyAt(v11)

		if enemyAt then
			object:later(math.min(math.max(0, (enemyAt - x) * v9 + (v12 - y) * v10), length) / speed, function()
				if k <= 6 then
					object:frostHits({ v11 }, v8, 1)
				end

				object:flashHits({ v11 }, x, y, data.slot)
			end)
		end
	end

	object:feel("IceLane", data.slot)
	object:petSound("PetSlide", x, y, data.slot, {
		{ "Dash", 0.4, 1.2 }
	})
end

function PetSkillViews:slideSnow(state, p: number)
	local pixelFx = self:pixelFx()

	if not pixelFx or state.noSnow then
		return false
	end

	local playerView = self:playerView(state.slot)
	local pet = playerView and playerView.pet
	local v7 = state.x + math.cos(state.angle) * p
	local v8 = state.y + math.sin(state.angle) * p
	local snowFacing = math.cos(state.angle) < 0 and -1 or 1

	if pet and pet.id and pet.placed then
		v7 = pet.x
		v8 = pet.y + 14
		snowFacing = if (pet.facing or snowFacing) < 0 then -1 else 1
	end

	local unit = pixelFx.sprites.unit or 2
	local v9 = v7 + snowFacing * 13 * unit
	local v10 = v7 - snowFacing * 12 * unit

	if state.spray == nil and state.dust == nil then
		local graded = self:graded("fx_pet_slide_spray", state.grade or 0)
		local graded2 = self:graded("fx_pet_slide_dust", state.grade or 0)

		if not (pixelFx.sprites:get(graded) or pixelFx.sprites:get(graded2)) then
			state.noSnow = true
			return false
		end

		local flipped = snowFacing < 0
		state.snowFacing = snowFacing
		state.spray = pixelFx:play(graded, v9, v8, {
			loop = true,
			always = true,
			z = 4,
			flipped = flipped,
			see = 0.38
		}) or false

		state.dust = pixelFx:play(graded2, v10, v8, {
			loop = true,
			always = true,
			z = 2,
			flipped = flipped,
			see = 0.38
		}) or false

		return true
	elseif state.snowFacing == snowFacing then
		if state.spray then
			pixelFx:move(state.spray, v9, v8)
		end

		if state.dust then
			pixelFx:move(state.dust, v10, v8)
		end

		return true
	else
		self:endSlideSnow(state)
		state.spray = nil
		state.dust = nil
		return self:slideSnow(state, p)
	end
end

function PetSkillViews:endSlideSnow(state)
	local pixelFx = self:pixelFx()

	if pixelFx then
		if state.spray then
			pixelFx:stop(state.spray)
		end

		if state.dust then
			pixelFx:stop(state.dust)
		end
	end

	if state.spray ~= nil or state.dust ~= nil then
		state.spray = false
		state.dust = false
	end
end

function PetSkillViews:updateLanes()
	for i = #self.lanes, 1, -1 do
		local lane = self.lanes[i]
		local v7 = self.clock - lane.start
		local v8 = math.min(lane.length, v7 * lane.speed)
		local v9 = v7 - lane.length / lane.speed

		if lane.length <= v8 and (lane.spray or lane.dust) then
			self:endSlideSnow(lane)
		end

		if lane.trail <= v9 then
			self:endSlideSnow(lane)

			if lane.holder then
				lane.holder:Destroy()
			end

			if lane.frame then
				lane.frame:Destroy()
			end

			table.remove(self.lanes, i)
		else
			local v10 = v9 - (lane.trail - 0.5)

			if lane.strip then
				local drawnFrame = v10 > 0.25 and 3 or v10 > 0 and 2 or 1
				local drawnPx = lane.sprites:px(v8)

				if lane.drawnPx ~= drawnPx or lane.drawnFrame ~= drawnFrame then
					lane.drawnPx = drawnPx
					lane.drawnFrame = drawnFrame
					lane.strip:draw(lane.sprites, lane.sprite, drawnFrame, drawnPx, math.deg(lane.angle), lane.flip)
				end
			elseif lane.frame then
				local v11 = math.cos(lane.angle)
				local v12 = math.sin(lane.angle)
				lane.frame.Size = UDim2.fromOffset(v8, lane.width)
				lane.frame.Position = UDim2.fromScale(lane.x + v11 * v8 / 2, lane.y + v12 * v8 / 2)
				lane.frame.BackgroundTransparency = not (v10 > 0) and 0.45 or 0.45 + 0.55 * v10 / 0.5
			end

			if v8 < lane.length and self:slideSnow(lane, v8) then
				lane.sprayAt = 1e999
			end

			if v8 < lane.length and lane.sprayAt <= v7 then
				lane.sprayAt = v7 + 0.08
				local v11 = lane.x + math.cos(lane.angle) * v8
				local v12 = lane.y + math.sin(lane.angle) * v8

				if self:onScreen(v11, v12) then
					self.matchView.effects:sparks(v11, v12 - 4, lane.angle + 3.141592653589793, color, 1)
				end
			end
		end
	end
end

function v3.FrostBark(object, p, p2)
	object:moveToSpot(p2, p, (p.windup or 0.3) + 0.55, "idle")
end

function v2.FrostBark(object, data, p)
	local x = data.x
	local y = data.y
	local r = data.r or 170
	local grow = data.grow or 0.35
	local pixelFx = object:pixelFx()
	local grade = p and p.pet and p.pet.grade or 0

	local graded = object:graded("fx_pet_frost_bark", grade)
	local v7 = pixelFx and pixelFx.sprites:get(graded)

	if v7 then
		pixelFx:play(graded, x, y, {
			z = 3,
			fps = #v7.frames / grow
		})
	else
		object.matchView.effects:pulse(x, y, r, color, grow)
	end

	local v8 = data.slot == object.matchView.slot

	for k, v9 in data.ids or {} do
		local enemyAt, v10 = object:enemyAt(v9)

		if enemyAt then
			object:later(math.min(math.sqrt((enemyAt - x) ^ 2 + (v10 - y) ^ 2), r) / r * grow, function()
				if k <= 8 then
					object:frostHits({ v9 }, grade, 1)
				end

				local enemies = object.matchView.enemies

				if enemies and enemies.petHit and k <= 16 then
					enemies:petHit(v9, x, y, v8, 0.05)
				end
			end)
		end
	end

	petAct(p, { "bark" }, 0.4)
	object:feel("FrostBark", data.slot)
	object:petSound("PetBark", x, y, data.slot, {
		{ "Shockwave", 0.35, 1.5 }
	})
end

function v3.BlizzardRoar(object, p, p2)
	object:moveToSpot(p2, p, (p.windup or 0.3) + (p.last or 2) + 0.1, "idle")
end

function v2.BlizzardRoar(object, data, p)
	local x = data.x
	local y = data.y
	local r = data.r or 170
	local last = data.last or 2
	local v7 = {
		x = x,
		y = y,
		radius = r,
		start = object.clock,
		last = last,
		flakes = {}
	}
	local pixelFx = object:pixelFx()
	local graded = object:graded("fx_pet_blizzard", p and p.pet and p.pet.grade or 0)
	local v8 = pixelFx and pixelFx.sprites:get(graded)
	local pixel = object.matchView.pixel

	if v8 and pixel then
		local v9 = math.abs(v8.frames[1][3] / 2 * pixel.unit - r)

		if r * 0.06 < v9 then
			v8 = nil
		end
	end

	v7.entry = v8 and pixelFx:play(graded, x, y, {
		loop = true,
		always = true,
		z = 2,
		layer = "Aura",
		see = 0.15
	})

	if not v7.entry then
		v7.ring = object:groundCircle(x, y, r, color, 0.78)

		if pixelFx then
			local v9 = LowEnd.pick(12, 8, 4)

			for i = 1, v9 do
				local entry = pixelFx:play(i % 2 == 0 and "fx_frost_flake_m" or "fx_frost_flake_s", x, y, {
					loop = true,
					z = 5
				})

				if entry then
					table.insert(v7.flakes, {
						entry = entry,
						angle = (i - 1) / v9 * 3.141592653589793 * 2,
						distance = r * (0.35 + 0.6 * (i * 7 % v9) / v9)
					})
				end
			end
		end
	end

	table.insert(object.storms, v7)
	petAct(p, { "roar" }, 0.45)
	object:feel("BlizzardRoar", data.slot, 0.6)
	object:petSound("PetRoar", x, y, data.slot, {
		{ "Abomination", 0.3, 1.6 }
	})
end

function v2.BlizzardHit(object, data, p)
	object:frostHits(data.ids, gradeOf(p), 6) -- inferred equivalent call
	object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)

	if data.final then
		object:feel("BlizzardRoar", data.slot)
	end
end

function PetSkillViews:updateStorms()
	local pixelFx = self:pixelFx()

	for i = #self.storms, 1, -1 do
		local storm = self.storms[i]
		local v7 = self.clock - storm.start

		if storm.last <= v7 then
			if storm.entry and pixelFx then
				pixelFx:stop(storm.entry)
			end

			if storm.ring then
				storm.ring:Destroy()
			end

			for _, flake in storm.flakes do
				pixelFx:stop(flake.entry)
			end

			table.remove(self.storms, i)
		else
			if storm.ring then
				local v8 = math.clamp((v7 - (storm.last - 0.2)) / 0.2, 0, 1)
				storm.ring.ImageTransparency = v8 * 0.22 + 0.78
			end

			if storm.entry and (storm.flakeAt or 0) <= v7 then
				storm.flakeAt = v7 + LowEnd.pick(v5[1], v5[2], v5[3])
				local v8 = math.random() * 3.141592653589793 * 2
				local v9 = storm.radius * (0.25 + 0.65 * math.random())
				local v10 = 6.283185307179586 * v9 / 2.4
				self:winterFlake(
					storm.x + math.cos(v8) * v9,
					storm.y + math.sin(v8) * v9,
					-math.sin(v8) * v10,
					math.cos(v8) * v10,
					(math.min(0.6, storm.last - v7 + 0.25))
				)
			end

			local v8 = v7 / 2.4 * 3.141592653589793 * 2

			for _, flake in storm.flakes do
				local v9 = flake.angle + v8
				pixelFx:move(
					flake.entry,
					storm.x + math.cos(v9) * flake.distance,
					storm.y + math.sin(v9) * flake.distance
				)
			end
		end
	end
end

function v3.FrostBreath(object, p, p2)
	object:moveToSpot(p2, p, (p.windup or 0.3) + (p.last or 0.8) + 0.1, "idle")
end

local v7 = { -0.8, -0.4, 0, 0.4, 0.8 }

local v8 = {
	GlacierDrake = { 8, -11 }
}

function PetSkillViews:mouthOf(p: string, p2: number, p3: number, p4: number)
	local pixel = self.matchView.pixel
	local unit = pixel and pixel.unit

	if not unit then
		return p2, p3
	end

	local pixelFx = self:pixelFx()
	local v9 = pixelFx and pixelFx.sprites:get("pet_" .. p)
	local v10 = v9 and v9.points and v9.points.mouth
	local v11, v12

	if v10 then
		if type(v10[1]) == "table" then
			v10 = v10[1]
		end

		local anchor = v9.anchor or { 0, 0 }
		v11 = v10[1] - anchor[1]
		v12 = v10[2] - anchor[2]

		return p2 + p4 * v11 * unit, p3 + v12 * unit
	else
		local v13 = v8[p]

		if not v13 then
			return p2, p3
		end

		v11 = v13[1]
		v12 = v13[2]

		return p2 + p4 * v11 * unit, p3 + v12 * unit
	end
end

function v2.FrostBreath(object, data, p)
	local angle = data.angle or 0
	local length = data.length or 260
	local cone = data.cone or 55
	local glacierDrake, v9 = object:mouthOf("GlacierDrake", data.x, data.y, math.cos(angle) < 0 and -1 or 1)
	local last = data.last or 0.8

	local v10 = {
		x = glacierDrake,
		y = v9,
		angle = angle,
		length = length,
		cone = cone,
		start = object.clock,
		last = last,
		puffAt = 0
	}
	local pixelFx = object:pixelFx()
	local graded = object:graded("fx_pet_frost_breath", p and p.pet and p.pet.grade or 0)
	local v11 = pixelFx and pixelFx.sprites:get(graded)
	local pixel = object.matchView.pixel

	if v11 and pixel then
		local frame = v11.frames[1]
		local anchor = v11.anchor
		local v12 = math.abs((frame[3] - (not anchor and 0 or anchor[1])) * pixel.unit - length)

		if length * 0.15 < v12 then
			v11 = nil
		end
	end

	if v11 then
		local v12 = math.cos(angle) < 0
		local count = #v11.frames
		local rotation = math.deg(angle) - (v12 and 180 or 0)
		v10.name = graded
		v10.flip = v12
		v10.rotation = rotation
		v10.endFrames = not (count > 4) and 0 or count - 4
		v10.entry = pixelFx:play(graded, glacierDrake, v9, {
			loop = true,
			always = true,
			z = 3,
			flipped = v12,
			rotation = v10.rotation,
			count = math.min(count, 4),
			see = 0.15
		})
	else
		v10.streams = true
	end

	table.insert(object.breaths, v10)
	petAct(p, { "breath", "puff" }, last, math.cos(angle))
	object:feel("FrostBreath", data.slot, 0.6)
	object:petSound("PetFrostBreath", glacierDrake, v9, data.slot, {
		{ "CryoHiss", 0.4, 1.1 }
	})
end

function v2.BreathHit(object, data, p)
	object:frostHits(data.ids, gradeOf(p), 8) -- inferred equivalent call
	object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
	object:feel("FrostBreath", data.slot, data.final and 1 or 0.6)
end

function PetSkillViews:winterFlake(p: number, p2: number, p3: number, p4: number, p5: number)
	local frostViews = self.matchView.frostViews

	if frostViews and self:onScreen(p, p2) then
		local v9 = math.random()
		local v10 = nil

		for _, v11 in v6 do
			v10 = v11[1]
			v9 -= v11[2]

			if v9 <= 0 then
				break
			end
		end

		frostViews:snowFlake(p, p2, p3, p4, p5, v10)
	end
end

function PetSkillViews:breathDots(data)
	local effects = self.matchView.effects
	local v9 = math.rad(data.cone) / 2
	local v10 = data.length / 0.32

	for _, v11 in v7 do
		local v12 = data.angle + v11 * v9 + (math.random() - 0.5) * 0.06
		local v13 = math.random() * 12
		local v14 = {
			x = data.x + math.cos(v12) * v13,
			y = data.y + math.sin(v12) * v13,
			vx = math.cos(v12) * v10,
			vy = math.sin(v12) * v10,
			w = 3,
			h = 3,
			color = 0,
			life = 0
		}
		local color15

		if math.random() < 0.5 then
			color15 = color
		else
			color15 = Color3.new(1, 1, 1)
		end

		v14.color = color15
		v14.life = 0.32 * (1 - v13 / data.length)
		effects:particle(v14)
	end

	local v11 = data.angle + (math.random() * 2 - 1) * v9
	local v12 = v10 * (0.45 + math.random() * 0.25)
	effects:particle({
		x = data.x,
		y = data.y,
		vx = math.cos(v11) * v12,
		vy = math.sin(v11) * v12,
		w = 5,
		h = 5,
		color = color,
		life = data.length / v12 * 0.9
	})
end

function PetSkillViews:updateBreaths()
	local pixelFx = self:pixelFx()
	local v9 = 0.025 * LowEnd.pick(1, 1.5, 3)

	for i = #self.breaths, 1, -1 do
		local breath = self.breaths[i]
		local v10 = self.clock - breath.start

		if breath.last <= v10 then
			if breath.entry and pixelFx then
				pixelFx:stop(breath.entry)

				if breath.endFrames > 0 then
					pixelFx:play(breath.name, breath.x, breath.y, {
						z = 3,
						flipped = breath.flip,
						rotation = breath.rotation,
						first = 5,
						count = breath.endFrames,
						see = 0.15
					})
				end
			end

			table.remove(self.breaths, i)
		elseif breath.streams and breath.puffAt <= v10 and self:onScreen(breath.x, breath.y) then
			breath.puffAt = v10 + v9
			self:breathDots(breath)
		elseif breath.entry and (breath.flakeAt or 0) <= v10 then
			breath.flakeAt = v10 + LowEnd.pick(v5[1], v5[2], v5[3])
			local v11 = breath.angle + (math.random() * 2 - 1) * math.rad(breath.cone) / 2
			local v12 = 8 + math.random() * 14
			local v13 = 0.45 + math.random() * 0.15
			local v14 = (breath.length - v12) / v13
			self:winterFlake(
				breath.x + math.cos(v11) * v12,
				breath.y + math.sin(v11) * v12,
				math.cos(v11) * v14,
				math.sin(v11) * v14,
				v13
			)
		end
	end
end

function PetSkillViews:onFrost(p)
	local count = 0

	for _, v9 in p.ids or {} do
		if count >= 6 then
			break
		end

		local enemyAt, v10 = self:enemyAt(v9)

		if not (enemyAt and self:onScreen(enemyAt, v10)) then
			continue
		end

		count += 1

		if not self:play("fx_pet_frost_touch", enemyAt, v10, { z = 4 }) then
			self.matchView.effects:sparks(enemyAt, v10, math.random() * 3.141592653589793 * 2, color, 3)
		end
	end

	local playerView = self:playerView(p.slot)

	if count > 0 and playerView and p.slot == self.matchView.slot then
		self:petSound("PetFrostTouch", playerView.x, playerView.y, p.slot, {
			{ "IceShatter", 0.25, 1.4 }
		})
	end
end

function v2.ShurikenBack(object, p)
	for i = #object.flying, 1, -1 do
		local v9 = object.flying[i]

		if v9.slot == p.slot then
			local v10 = math.cos(v9.angle)
			local v11 = math.sin(v9.angle)

			for _, id in p.ids or {} do
				local enemyAt, v12 = object:enemyAt(id)

				if enemyAt then
					table.insert(v9.backHits, {
						along = math.max(0, (enemyAt - v9.x) * v10 + (v12 - v9.y) * v11),
						id = id
					})
				end
			end

			table.sort(v9.backHits, function(a, b): boolean
				return a.along < b.along
			end)
			break
		end
	end
end

function v3.IaiSlash(object, data, p)
	local petAt, v9 = object:petAt(data.slot, data.x, data.y)

	if p and p.pet then
		p.pet:act("slash", Pets.skills.IaiSlash.windup, (math.cos(data.angle or 0)))
	end

	object:play("fx_pet_shadow_spark", petAt, v9 - 14, { color = color5, z = 3 })
	object:petSound("PetIaiDraw", petAt, v9, data.slot, {
		{ "KatanaBig", 0.22, 1.9 }
	})
end

function v3.BigShuriken(object, data, p)
	local petAt, v9 = object:petAt(data.slot, data.x, data.y)
	object:play("fx_pet_shadow_spark", petAt, v9 - 16, { color = color6, z = 3 })

	if p and p.pet and not p.pet:act("throw", Pets.skills.BigShuriken.windup, (math.cos(data.angle or 0))) then
		p.pet:hop()
	end
end

function v3.TongueLash(object, data, p)
	local petAt, v9 = object:petAt(data.slot, data.x, data.y)

	if p and p.pet then
		p.pet:act("charge", Pets.skills.TongueLash.windup, (math.cos(data.angle or 0)))
	end

	object:play("fx_pet_shadow_spark", petAt, v9 - 10, { color = color8, z = 3 })
	object:sound("Dash", petAt, v9, 0.3, 0.7, data.slot)
end

function v3.EyeOrb(object, data, p)
	local petAt, v9 = object:petAt(data.slot, data.x, data.y)

	if p and p.pet and not p.pet:act("charge", Pets.skills.EyeOrb.windup, (math.cos(data.angle or 0))) then
		p.pet:hop()
	end

	object:play("fx_pet_shadow_spark", petAt, v9 - 12, {
		color = Color3.fromRGB(255, 70, 70),
		z = 3
	})
end

function v3.TentacleSnare(object, data, p)
	if p and p.pet and not p.pet:act("charge", Pets.skills.TentacleSnare.windup) then
		p.pet:hop()
	end

	object:play("fx_pet_snare_pool", data.x, data.y, { layer = "Marks" }, function()
		object.matchView.effects:ring(data.x, data.y, (data.r or 120) * 0.6, color12)
	end)
end

for k, color15 in {
	Swoop = color2,
	StarQuills = color3,
	EchoScreech = color4,
	CometRoll = color3,
	MoonHowl = color2
} do
	v3[k] = function(object, data, p)
		local petAt, v9 = object:petAt(data.slot, data.x, data.y)
		local windup = Pets.skills[k].windup

		if p and p.pet and not p.pet:act("charge", windup, (math.cos(data.angle or 0))) then
			p.pet:hop()
		end

		object:play("fx_pet_shadow_spark", petAt, v9 - 12, { color = color15, z = 3 })
	end
end

local color15 = Color3.fromRGB(255, 240, 190)
local v9 = { 0.82, 0.6 }
local v10 = { 0.85, 0.55 }
local v11 = { 6, 18 }

local color16 = Color3.fromRGB(255, 214, 90)
local color17 = Color3.fromRGB(70, 170, 90)

function PetSkillViews:dropGift(slot: number, p: number, p2: number, p3: number, p4: number, p5: number, grade: number)
	local groundCircle = self:groundCircle(p, p2, p3, color15, v9[1])
	local groundCircle2 = self:groundCircle(p, p2, v11[1] / 2, color14, v10[1])

	if groundCircle2 then
		groundCircle2.Parent = self:petLayerFrame()
		groundCircle2.ZIndex = 906000
	end

	table.insert(self.gifts, {
		slot = slot,
		x = p,
		y = p2,
		from = self.clock,
		start = self.clock + p4,
		land = self.clock + p4 + p5,
		ring = groundCircle,
		shadow = groundCircle2,
		grade = grade
	})
end

function PetSkillViews:clearGift(data)
	local pixelFx = self:pixelFx()

	if data.entry and pixelFx then
		pixelFx:stop(data.entry)
	end

	for _, v12 in { data.box, data.ring, data.shadow } do
		if v12 then
			v12:Destroy()
		end
	end
end

function PetSkillViews:updateGifts()
	local pixelFx = self:pixelFx()

	for i = #self.gifts, 1, -1 do
		local gift = self.gifts[i]

		if self.clock > gift.land + 0.5 then
			self:clearGift(gift)
			table.remove(self.gifts, i)
		else
			local v12 = math.clamp((self.clock - gift.from) / math.max(gift.land - gift.from, 0.001), 0, 1)

			if gift.ring then
				gift.ring.ImageTransparency = v9[1] + (v9[2] - v9[1]) * v12
			end

			local v13 = math.clamp((self.clock - gift.start) / math.max(gift.land - gift.start, 0.001), 0, 1)

			if gift.shadow then
				local v14 = v11[1] + (v11[2] - v11[1]) * v13
				gift.shadow.Size = UDim2.fromOffset(v14, v14 * 0.5)
				gift.shadow.ImageTransparency = v10[1] + (v10[2] - v10[1]) * v13
			end

			if not (self.clock < gift.start) then
				local v14 = (1 - v13 * v13) * 170
				local v15 = math.sin(self.clock * 14) * 4 * (1 - v13)
				local v16 = gift.x + v15
				local v17 = gift.y - v14

				if not (gift.entry or gift.box) then
					gift.entry = pixelFx
						and pixelFx:play(self:graded("fx_pet_gift", gift.grade), v16, v17, {
							loop = true,
							always = true,
							z = 6
						})

					if not gift.entry then
						local frame = Instance.new("Frame")
						frame.AnchorPoint = Vector2.new(0.5, 1)
						frame.Size = UDim2.fromOffset(16, 16)
						frame.BackgroundColor3 = color17
						frame.BorderSizePixel = 0
						frame.ZIndex = 906060
						local frame2 = Instance.new("Frame")
						frame2.AnchorPoint = Vector2.new(0.5, 0)
						frame2.Position = UDim2.fromScale(0.5, 0)
						frame2.Size = UDim2.new(0, 4, 1, 0)
						frame2.BackgroundColor3 = color16
						frame2.BorderSizePixel = 0
						frame2.ZIndex = 906061
						frame2.Parent = frame
						frame.Parent = self:petLayerFrame()
						gift.box = frame
					end
				end

				if gift.entry and pixelFx then
					pixelFx:move(gift.entry, v16, v17)
				elseif gift.box then
					gift.box.Position = UDim2.fromScale(v16, v17)
					gift.box.Rotation = v15 * 3
				end
			end
		end
	end
end

function v3.GiftDrop(object, data, p)
	local giftDrop = Pets.skills.GiftDrop
	local petAt, v12 = object:petAt(data.slot, data.x, data.y)
	petAct(p, { "ring" }, data.windup or giftDrop.windup, data.x < petAt and -1 or 1)
	object:petSound("PetGiftBell", petAt, v12, data.slot, {
		{ "Ping", 0.3, 1.4 }
	})
	object:dropGift(
		data.slot,
		data.x,
		data.y,
		data.r or giftDrop.radius[1],
		data.windup or giftDrop.windup,
		data.fall or giftDrop.fall,
		gradeOf(p) -- inferred equivalent call
	)
end

function v2.GiftDrop(object, data, p)
	for k, gift in object.gifts do
		if gift.slot == data.slot then
			object:clearGift(gift)
			table.remove(object.gifts, k)
			break
		end
	end

	local r = data.r or Pets.skills.GiftDrop.radius[1]
	object:play(object:graded("fx_pet_gift_pop", gradeOf(p)), data.x, data.y, { z = 4 }, function() -- inferred equivalent call
		local effects = object.matchView.effects
		effects:burst(data.x, data.y, r * 0.6, color16)
		effects:ring(data.x, data.y, r * 0.5, color15)
	end)
	object:hitSparks(data.ids, color16, 6)
	object:flashHits(data.ids, data.x, data.y, data.slot, 0.05)
	object:feel("GiftDrop", data.slot)
	object:petSound("PetGiftPop", data.x, data.y, data.slot, {
		{ "PlasmaPop", 0.35, 1.2 }
	})
end

function PetSkillViews:hiddenMate(p: number?)
	local otherFx = self.matchView.otherFx
	return otherFx ~= nil and not otherFx:mine(p) and otherFx.off()
end

function PetSkillViews:onCharge(data)
	local v12 = v3[data.kind]

	if v12 and not self:hiddenMate(data.slot) and self:onScreen(data.x or 0, data.y or 0) then
		v12(self, data, self:playerView(data.slot))
	end
end

function PetSkillViews:onSkill(data)
	local v12 = v2[data.kind]

	if not v12 or self:hiddenMate(data.slot) then
		return
	end

	local playerView = self:playerView(data.slot)
	local x = data.x
	local y = data.y

	if x and not (self:onScreen(x, y) or data.fromX and self:onScreen(data.fromX, data.fromY)) then
		return
	end

	v12(self, data, playerView)
end

function PetSkillViews:onBlock(data)
	if data.burns and self.matchView.enemies then
		for _, burn in data.burns do
			self.matchView.enemies:blueBurn(burn, data.burn or 1)
		end
	end

	if self:hiddenMate(data.slot) then
		return
	end

	local points = data.points or {}
	local effects = self.matchView.effects

	for i = 1, math.min(#points, 12), 2 do
		local point = points[i]
		local point2 = points[i + 1]

		if
			not self:onScreen(point, point2)
			or (self:play("fx_foxfire_block", point, point2) or self:play("fx_foxfire_hit", point, point2))
		then
			continue
		end

		effects:sparks(point, point2, math.random() * 3.141592653589793 * 2, color7, 4)
	end

	if #points > 0 then
		self:petSound("PetFoxBlock", points[1], points[2], data.slot, {
			{ "FrostBurst", 0.35, 1.6 }
		})
	end
end

function PetSkillViews:updateFires(p: number)
	local matchView = self.matchView
	local players = matchView.players
	local set = {}
	local v12 = not matchView.rescue and not matchView.tutorial and (matchView.wave or 0) >= Pets.skillFromWave

	if players then
		for k, view in players.views do
			local pet = view.pet

			if not (view.ready and pet and pet.id == "Kitsune") then
				continue
			end

			local v13 = v12 and Pets.skillParams("Kitsune", pet.grade)
			local downed = view.downed or view.hidden or view.ninjaHidden
			pet:setHeadFx(not v13 or downed)

			if not v13 or downed then
				continue
			end

			set[k] = true
			local v14 = self.fires[k]

			if not v14 or #v14.entries ~= v13.fires then
				self:clearFires(k)
				v14 = { entries = {} }
				self.fires[k] = v14
				local pixelFx = self:pixelFx()

				for i = 1, v13.fires do
					local v15 = pixelFx
						and (pixelFx:play("fx_foxfire_orb", view.x, view.y, { loop = true }) or pixelFx:play("fx_pet_foxfire", view.x, view.y, {
							loop = true,
							scale = 2
						}))

					if not v15 then
						local frame = Instance.new("Frame")
						frame.AnchorPoint = Vector2.new(0.5, 0.5)
						frame.Size = UDim2.fromOffset(12, 12)
						frame.BackgroundColor3 = color7
						frame.BorderSizePixel = 0
						frame.ZIndex = 906058
						local uiCorner = Instance.new("UICorner")
						uiCorner.CornerRadius = UDim.new(0.5, 0)
						uiCorner.Parent = frame
						frame.Parent = self:petLayerFrame()
						v15 = { frame = frame }
					end

					v14.entries[i] = v15
				end
			end

			for k2, entry in v14.entries do
				local foxfireAt, v15 = Pets.foxfireAt(k2, #v14.entries, p)
				local v16 = view.x + foxfireAt
				local v17 = view.y + v15

				if entry.frame then
					entry.frame.Position = UDim2.fromScale(v16, v17 - 14)
				else
					self:pixelFx():move(entry, v16, v17 - 6)
				end
			end
		end
	end

	for k in self.fires do
		if not set[k] then
			self:clearFires(k)
		end
	end
end

function PetSkillViews:clearFires(p: number)
	local fire = self.fires[p]

	if not fire then
		return
	end

	local pixelFx = self:pixelFx()

	for _, entry in fire.entries do
		if entry.frame then
			entry.frame:Destroy()
		elseif pixelFx then
			pixelFx:stop(entry)
		end
	end

	self.fires[p] = nil
end

function PetSkillViews:update(p: number, p2: number)
	local v12 = self.matchView.paused and 0 or p

	self:updateFires(p2)
	self:updateOrbs()
	self:updateLobs()
	self:updateLanes()
	self:updateStorms()
	self:updateBreaths()
	self:updateGifts()

	self.clock += v12
	local pending = self.pending

	if #pending > 0 then
		local v13 = {}

		for i = #pending, 1, -1 do
			if pending[i].at <= self.clock then
				table.insert(v13, 1, table.remove(pending, i))
			end
		end

		for _, v14 in v13 do
			v14.fn()
		end
	end

	local pixelFx = self:pixelFx()

	for i = #self.waves, 1, -1 do
		local wave = self.waves[i]
		wave.travelled += (wave.speed or 900) * v12
		local v13 = math.min(wave.travelled, wave.length)
		local v14 = wave.x + math.cos(wave.angle) * v13
		local v15 = wave.y + math.sin(wave.angle) * v13

		if pixelFx and wave.frames then
			local v16 = math.clamp(math.floor(v13 / wave.length * wave.frames) + 1, 1, wave.frames)

			if v16 ~= wave.frame then
				wave.frame = v16
				pixelFx:stop(wave.entry)
				wave.entry = pixelFx:play(wave.name or "fx_pet_slash_wave", v14, v15, {
					first = v16,
					count = 1,
					loop = true,
					z = 3,
					flipped = wave.flip,
					rotation = wave.rotation
				}) or wave.entry
			end
		end

		if pixelFx then
			pixelFx:move(wave.entry, v14, v15)

			if wave.rider then
				pixelFx:move(wave.rider, v14, v15 + (wave.riderLift or 0))
			end
		end

		if not (wave.travelled >= wave.length) then
			continue
		end

		if pixelFx then
			pixelFx:stop(wave.entry)

			if wave.rider then
				pixelFx:stop(wave.rider)
			end
		end

		self.waves[i] = self.waves[#self.waves]
		self.waves[#self.waves] = nil
	end

	for i = #self.flying, 1, -1 do
		local v13 = self.flying[i]

		v13.travelled += v12 * 900
		local v14 = math.min(v13.travelled, v13.length)
		local v15 = math.max(0, v13.travelled - v13.length - v13.hang * 900)
		local v16 = v14 - math.min(v15, v13.length)
		local v17 = v13.x + math.cos(v13.angle) * v16
		local v18 = v13.y + math.sin(v13.angle) * v16

		if v13.entry then
			pixelFx:move(v13.entry, v17, v18)
		elseif v13.frame then
			v13.frame.Position = UDim2.fromScale(v17, v18)
			v13.frame.Rotation = (v13.frame.Rotation + v12 * 900) % 360
		end

		local hits = v13.hits

		while hits and #hits > 0 and hits[#hits].along <= v14 do
			self:flashHits({ table.remove(hits).id }, v17, v18, v13.slot)
			self:petSound("PetShurikenHit", v17, v18, v13.slot, {
				{ "Impact", 0.35, 1.5 }
			})
		end

		local backHits = v13.backHits

		while #backHits > 0 and v16 <= backHits[#backHits].along and v15 > 0 do
			self:flashHits({ table.remove(backHits).id }, v17, v18, v13.slot)
			self:petSound("PetShurikenHit", v17, v18, v13.slot, {
				{ "Impact", 0.35, 1.5 }
			})
		end

		if not v13.turned and v13.travelled >= v13.length then
			v13.turned = true
			self:play("fx_pet_shuriken_hit", v17, v18)
			self:petSound("PetShurikenSpin", v17, v18, v13.slot, {
				{ "ShurikenStorm", 0.3, 0.9 }
			}, 1, 0.92)
		end

		if not (v13.length <= v15) then
			continue
		end

		self:play("fx_pet_shuriken_hit", v17, v18)
		local playerView = self:playerView(v13.slot)

		if playerView and playerView.pet then
			playerView.pet:act("throw", 0.3)
		end

		if v13.entry then
			pixelFx:stop(v13.entry)
		end

		if v13.frame then
			v13.frame:Destroy()
		end

		self.flying[i] = self.flying[#self.flying]
		self.flying[#self.flying] = nil
	end

	for i = #self.tongues, 1, -1 do
		local tongue = self.tongues[i]
		tongue.age += v12
		local age = tongue.age
		local v13

		if age < 0.15 then
			v13 = age / 0.15
		else
			v13 = age < 0.21 and 1 or 1 - (age - 0.15 - 0.06) / 0.15
		end

		if v13 <= 0 and age > 0.15 then
			(tongue.holder or tongue.frame):Destroy()
			self.tongues[i] = self.tongues[#self.tongues]
			self.tongues[#self.tongues] = nil
		else
			local v14 = tongue.length * math.clamp(v13, 0, 1)

			if tongue.holder then
				local v15 = math.max(0, (math.round(v14 / tongue.unit)))
				local v16 = math.cos(tongue.angle)
				local v17 = math.sin(tongue.angle)
				local angle = math.deg(tongue.angle)
				tongue.strip:draw(tongue.sprites, tongue.bodySprite, 1, v15, angle, tongue.flip)

				if tongue.tip then
					local v18 = v15 + tongue.tipRect[3] / 2
					tongue.tip.Position = UDim2.fromOffset(v16 * v18, v17 * v18)
					tongue.tip.Rotation = angle
				end
			else
				local v15 = tongue.fromX + math.cos(tongue.angle) * v14 / 2
				local v16 = tongue.fromY + math.sin(tongue.angle) * v14 / 2
				tongue.frame.AnchorPoint = Vector2.new(0.5, 0.5)
				tongue.frame.Position = UDim2.fromScale(v15, v16)
				tongue.frame.Size = UDim2.fromOffset(v14, 9)
				tongue.frame.Rotation = math.deg(tongue.angle)
			end
		end
	end
end

function PetSkillViews:destroy()
	table.clear(self.pending)

	for k in self.fires do
		self:clearFires(k)
	end

	for _, v12 in self.flying do
		if v12.frame then
			v12.frame:Destroy()
		end
	end

	for _, tongue in self.tongues do
		(tongue.holder or tongue.frame):Destroy()
	end

	table.clear(self.flying)
	table.clear(self.tongues)
	table.clear(self.waves)
	table.clear(self.orbs)

	for _, lob in self.lobs do
		if lob.ball then
			lob.ball:Destroy()
		end
	end

	for _, shadowSet in self.shadowSets do
		for _, v12 in shadowSet do
			if not v12.done then
				v12.frame:Destroy()
			end
		end
	end

	for _, lane in self.lanes do
		(lane.holder or lane.frame):Destroy()
	end

	for _, storm in self.storms do
		if storm.ring then
			storm.ring:Destroy()
		end
	end

	table.clear(self.lobs)
	table.clear(self.lobShadows)
	table.clear(self.shadowSets)
	table.clear(self.lanes)
	table.clear(self.storms)
	table.clear(self.breaths)

	for _, gift in self.gifts do
		for _, v12 in { gift.box, gift.ring, gift.shadow } do
			if v12 then
				v12:Destroy()
			end
		end
	end

	table.clear(self.gifts)
end

return PetSkillViews