local Figures = require(script.Parent.Parent.Figures)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sprites = require(script.Parent.Sprites)

local udim = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
local color = Color3.new(1, 1, 1)

local color2 = Color3.fromRGB(120, 210, 255)

local color3 = Color3.fromRGB(196, 170, 236)

local Status = {}
Status.__index = Status

local function proxy(p, p2)
	return (setmetatable({}, {
		__index = p,
		__newindex = function(_, p3, p4)
			local v = p2[p3]

			if v then
				v(p4)
			end
		end
	}))
end

local v = proxy({}, {})

local function frameAt(p, p2: number, p3: number) -- 4 equivalent calls inferred from this helper
	local v2 = math.floor(p2 * Sprites.fps(p, nil, p3)) + 1

	if p.loop == false then
		return (math.clamp(v2, 1, #p.frames))
	end

	return (v2 - 1) % #p.frames + 1
end

local function newPiece(sprites, p, p2: number?)
	local holder = sprites:holder(p, p2)
	holder.Position = udim
	local piece = { holder = holder, slot = Sprites.slot(holder, 1), x = nil, y = nil }

	function piece.at(p3: number, p4: number)
		local snapped = sprites:snap(p3)
		local snapped2 = sprites:snap(p4)

		if snapped ~= piece.x or snapped2 ~= piece.y then
			piece.x = snapped
			piece.y = snapped2
			holder.Position = UDim2.fromScale(snapped, snapped2)
		end
	end
	function piece.place(udim2: UDim2)
		piece.at(udim2.X.Scale, udim2.Y.Scale)
	end
	function piece.park()
		piece.x = nil
		piece.y = nil
		holder.Position = udim
	end
	return piece
end

local function paintLabel(sprites, image, fxPetSupply)
	local sheet = sprites.data.sheets[fxPetSupply.sheet]

	if sheet.content then
		image.ImageContent = sheet.content
	else
		image.Image = sheet.image
	end

	local frame = fxPetSupply.frames[1]
	image.ImageRectOffset = Vector2.new(frame[1], frame[2])
	image.ImageRectSize = Vector2.new(frame[3], frame[4])
	image.ScaleType = Enum.ScaleType.Fit
	image.ResampleMode = Enum.ResamplerMode.Pixelated
end

function Status.new(sprites, matchView)
	local self = setmetatable({}, Status)
	self.sprites = sprites
	self.matchView = matchView
	self:installEnemies(matchView.enemies)
	self:installShields(matchView.players)
	self:installLocks()
	self:installTutorial(matchView.tutorial)
	self:installDrops(matchView.dropViews)
	self:installNecro(matchView.necro)
	return self
end

function Status:installEnemies(p)
	local sprites = self.sprites
	local layers = self.matchView.view.layers
	local fxFire = sprites:get("fx_fire")
	local fxFireBig = sprites:get("fx_fire_big")

	if fxFire then
		local v2 = {}

		for _, sprite in { fxFire, fxFireBig } do
			for i = 1, 2 do
				table.insert(v2, {
					sprite = sprite,
					scale = i,
					height = sprite.frames[1][4] * sprites.unit * i
				})
			end
		end

		local fxFoxfireBurn = sprites:get("fx_foxfire_burn") or sprites:get("fx_pet_foxfire")
		local v3 = {}

		if fxFoxfireBurn then
			for i = 1, 4 do
				table.insert(v3, {
					sprite = fxFoxfireBurn,
					scale = i,
					height = fxFoxfireBurn.frames[1][4] * sprites.unit * i
				})
			end
		end

		local function pick(list, p2: number)
			local v4 = p2 * 2.7
			local v5 = list[1]
			local v6 = 1e999

			for _, item in list do
				local v7 = math.abs(item.height - v4) + (item.scale - 1) * 10

				if not (v7 < v6) then
					continue
				end

				v5 = item
				v6 = v7
			end

			return v5
		end

		local enemies = layers.Enemies

		p.firePool = Pool.new(function()
			local piece = newPiece(sprites, enemies)
			local v4 = v2[1]
			local v5 = 0
			local v6 = nil
			local v7 = 20
			local v8 = false
			local v9 = math.random() * 10
			local root = proxy({}, {
				Position = function(udim2: UDim2)
					piece.place(udim2)

					local v10 = frameAt(v4.sprite, os.clock() + v9, 10) -- inferred equivalent call
					sprites:apply(piece.slot, v4.sprite, v10, false, v4.scale, 0, v5)
				end,
				ZIndex = function(zIndex: number)
					if zIndex ~= v6 then
						v6 = zIndex
						piece.holder.ZIndex = zIndex
					end
				end,
				Visible = function(visible: boolean)
					piece.holder.Visible = visible
				end
			})

			local function choose() -- 2 equivalent calls inferred from this helper
				local v10 = if v8 and #v3 > 0 then v3 else v2
				v4 = pick(v10, v7)
			end
			local scale = proxy({}, {
				Scale = function(p2: number)
					v7 = p2 * 20
					choose() -- inferred equivalent call
					v5 = -sprites:px(v7 * 0.9)
				end
			})

			local function tint(flag: boolean)
				v8 = flag
				choose() -- inferred equivalent call

				if #v3 == 0 then
					local label = piece.slot.label
					local imageColor

					if flag then
						imageColor = color2
					else
						imageColor = Color3.new(1, 1, 1)
					end

					label.ImageColor3 = imageColor
				end
			end
			return {
				root = root,
				scale = scale,
				tongues = {},
				emberTimer = 1e999,
				piece = piece,
				tint = tint
			}
		end, function(p2, visible)
			p2.piece.holder.Visible = visible
		end, function(p2)
			p2.piece.park()
		end)
	end

	local fxDizzy = sprites:get("fx_dizzy")

	if fxDizzy then
		local text = layers.Text

		p.dizzyPool = Pool.new(function()
			local piece = newPiece(sprites, text, 900000)
			local v2 = math.random() * 10
			local v3 = false
			sprites:apply(piece.slot, fxDizzy, 1)
			local function follow(data): boolean
				local figure = data.figure

				if figure.top and figure.sprite then
					v3 = true
					piece.at(data.x, data.y - figure:top())
					return true
				end

				return false
			end

			local function park()
				v3 = false
				piece.park()
			end
			return proxy({ piece = piece, follow = follow, park = park }, {
				Position = function(udim2: UDim2)
					if not v3 then
						piece.place(udim2)
					end
				end,
				Rotation = function()
					sprites:apply(piece.slot, fxDizzy, frameAt(fxDizzy, os.clock() + v2, 10)) -- inferred equivalent call
				end,
				Visible = function(visible: boolean)
					piece.holder.Visible = visible
				end
			})
		end, function(p2, visible)
			p2.piece.holder.Visible = visible
		end, function(p2)
			p2.park()
		end)
		self.followDizzy = true
	end
end

function Status:updateDizzy()
	local enemies = self.matchView.enemies

	if enemies.dizzyTotal <= 0 then
		return
	end

	for _, view in enemies.views do
		local dizzy = view.dizzy

		if dizzy and view.onScreen then
			dizzy.follow(view)
		end
	end
end

function Status:installShields(state)
	local sprites = self.sprites
	local fxShield = sprites:get("fx_shield")

	if not fxShield then
		return
	end

	local effects = self.matchView.view.layers.Effects
	local function newShield()
		local v2 = newPiece(sprites, effects)
		v2.holder.Visible = false
		local v3 = math.random() * 10

		local v4 = {
			UIStroke = v,
			Visible = false,
			Position = nil,
			Destroy = function()
				v2.holder:Destroy()
			end
		}

		return proxy(v4, {
			Visible = function(visible: boolean)
				if visible ~= v4.Visible then
					v4.Visible = visible
					v2.holder.Visible = visible
				end
			end,
			Position = function(position: UDim2)
				v4.Position = position
				v2.place(position)
				sprites:apply(v2.slot, fxShield, frameAt(fxShield, os.clock() + v3, 8)) -- inferred equivalent call
			end
		})
	end

	local createView = state.createView
	function state.createView(p, p2)
		local view = createView(p, p2)
		view.shield = newShield()
		return view
	end

	for _, view in state.views do
		if not view.shield then
			view.shield = newShield()
		end
	end
end

function Status:installLocks()
	local sprites = self.sprites
	local fxLock = sprites:get("fx_lock")

	if not fxLock then
		return
	end

	local text = self.matchView.view.layers.Text
	self.matchView.lockReticles = Pool.new(function()
		local piece = newPiece(sprites, text, 900001)
		local v2 = nil
		local function park()
			v2 = nil
			piece.park()
		end
		return proxy({ piece = piece, park = park }, {
			Position = function(udim2: UDim2)
				local now = os.clock()
				v2 = v2 or now
				piece.place(udim2)
				sprites:apply(piece.slot, fxLock, frameAt(fxLock, now - v2, 12)) -- inferred equivalent call
			end
		})
	end, function(p, visible)
		p.piece.holder.Visible = visible
	end, function(p)
		p.park()
	end)
end

function Status:installTutorial(p)
	local sprites = self.sprites
	local fxLock = sprites:get("fx_lock")

	if not (p and fxLock) then
		return
	end

	local matchView = self.matchView
	local aura = matchView.view.layers.Aura
	local v2 = fxLock.frames[1][3] * sprites.unit
	local updateTargets = p.updateTargets
	function p.updateTargets(p2)
		updateTargets(p2)
		local views = matchView.enemies.views
		local v3

		if math.sin(p2.time * 8) > 0 then
			v3 = #fxLock.frames - 1
		else
			v3 = #fxLock.frames
		end

		for k, targetMark in p2.targetMarks do
			local view = views[k]

			if not view then
				continue
			end

			local pixel = targetMark.pixel

			if not pixel then
				pixel = newPiece(sprites, aura, 6)
				targetMark.pixel = pixel
				targetMark.reticle.Visible = false
				targetMark.reticle.Destroying:Once(function()
					pixel.holder:Destroy()
				end)
			end

			pixel.place(UDim2.fromScale(view.x, view.y - view.radius * 0.7))
			local v4 = math.max(1, (math.round(view.radius * 3.3 / v2)))
			sprites:apply(pixel.slot, fxLock, v3, false, v4)
		end
	end
end

local v2 = { heal = "drop_health", diamonds = "drop_diamond", battery = "drop_battery" }

function Status:pixelizeDrop(state)
	state.pixelized = true
	local sprites = self.sprites

	local fxPetSupply = state.petPack and sprites:get("fx_pet_supply") or sprites:get(v2[state.kind] or "drop_diamond")

	if not fxPetSupply then
		return
	end

	local icon = state.icon
	local v3 = newPiece(sprites, icon.Parent, icon.ZIndex)

	local frame = fxPetSupply.frames[1]
	sprites:apply(v3.slot, fxPetSupply, 1, false, 1, 0, (math.floor(fxPetSupply.anchor[2] - frame[4] / 2 + 0.5)))
	local v4 = 0
	icon:Destroy()
	state.icon = proxy({
		Destroy = function()
			v3.holder:Destroy()
		end
	}, {
		Position = v3.place,
		ImageTransparency = function(p: number)
			local imageTransparency = math.round(p * 4) / 4

			if imageTransparency ~= v4 then
				v4 = imageTransparency
				v3.slot.label.ImageTransparency = imageTransparency
			end
		end,
		Parent = function(parent)
			v3.holder.Parent = parent
		end,
		ZIndex = function(zIndex: number)
			v3.holder.ZIndex = zIndex
		end
	})

	for _, image in state.arrow.root:GetChildren() do
		if image:IsA("ImageLabel") and image.Name ~= "PixelDisc" then
			paintLabel(sprites, image, fxPetSupply)
		end
	end
end

function Status:installDrops(state)
	if not (self.sprites:get("drop_health") or self.sprites:get("drop_diamond")) then
		return
	end

	local draw = state.draw
	function state.draw(p, p2, p3: number)
		if not p2.pixelized then
			self:pixelizeDrop(p2)
		end

		return draw(p, p2, p3)
	end

	for _, item in state.list do
		if not item.pixelized then
			self:pixelizeDrop(item)
		end
	end
end

local function addSmash(sprites, state)
	function state.setScale(_, _: number) end
	local zombieAbominationSmash = sprites:get("zombie_Abomination_smash")

	if not zombieAbominationSmash then
		return
	end

	local zombieAbominationSmashFlash = sprites:get("zombie_Abomination_smash_flash")
	local sprite = state.sprite
	local flashSprite = state.flashSprite
	local setPosition = state.setPosition
	function state:smash()
		self.smashAt = os.clock()
		self.frame = 0
	end
	function state:setPosition(lastX: number, lastY: number)
		if self.smashAt then
			local frame = math.floor((os.clock() - self.smashAt) * Sprites.fps(zombieAbominationSmash, nil, 10)) + 1

			if frame <= #zombieAbominationSmash.frames and lastX ~= Pool.PARKED then
				self.sprite = zombieAbominationSmash
				self.flashSprite = zombieAbominationSmashFlash or flashSprite
				local snapped = sprites:snap(lastX)
				local snapped2 = sprites:snap(lastY)

				if snapped ~= self.drawX or snapped2 ~= self.drawY then
					self.drawX = snapped
					self.drawY = snapped2
					self.root.Position = UDim2.fromScale(snapped, snapped2)
				end

				self.lastX = lastX
				self.lastY = lastY

				if frame ~= self.frame then
					self.frame = frame
					self:paint()
				end

				return
			end

			self.smashAt = nil
			self.sprite = sprite
			self.flashSprite = flashSprite
			self.frame = 0
		end

		setPosition(self, lastX, lastY)
	end
end

function Status:installNecro(state)
	local sprites = self.sprites
	local matchView = self.matchView
	local pixel = matchView.pixel
	local layers = matchView.view.layers

	local getPool = state.getPool
	function state.getPool(p, p2: string, flag: boolean, p3: string?)
		local pool = p.pools[p2]

		if pool then
			return pool
		end

		local v3 = flag and "Abomination" or p3
		local v4 = v3 and pixel and pixel:figureFactory(v3)

		if not (v4 and (flag or sprites:get(`zombie_{p3}_ghoul`))) then
			return getPool(p, p2, flag, p3)
		end

		local v5

		if flag then
			v5 = Figures.get("Abomination")
		else
			v5 = Figures.ghoul(p3)
		end

		local layer = p.layer
		local v6 = Pool.new(function()
			local v6 = v4(layer, v5)

			if flag then
				addSmash(sprites, v6)
				return v6
			end

			v6:setPalette(v5)

			return v6
		end, function(object, p4)
			object:setVisible(p4)
		end, function(object)
			object:setPosition(Pool.PARKED, Pool.PARKED)
		end)
		p.pools[p2] = v6
		return v6
	end

	local attackFx = state.attackFx
	function state.attackFx(p, p2)
		if p2.abom and p2.figure.smash then
			p2.figure:smash()
		end

		attackFx(p, p2)
	end

	local markCorpse = sprites:get("mark_corpse")

	if markCorpse then
		local aura = layers.Aura
		state.corpsePool = Pool.new(function()
			local piece = newPiece(sprites, aura, 2)
			local v3 = false
			local v4 = 1
			local v5 = 0
			local v6 = color
			local function paint() -- 3 equivalent calls inferred from this helper
				sprites:apply(piece.slot, markCorpse, 1, v3, v4)
			end

			paint() -- inferred equivalent call
			return {
				piece = piece,
				bones = {},
				glow = v,
				root = proxy({}, {
					Position = piece.place,
					Rotation = function(p: number)
						v3 = p < 0
						paint() -- inferred equivalent call
					end,
					Visible = function(visible: boolean)
						piece.holder.Visible = visible
					end
				}),
				scale = proxy({}, {
					Scale = function(p: number)
						v4 = p * 20 > 30 and 2 or 1
						paint() -- inferred equivalent call
					end
				}),
				skull = proxy({}, {
					ImageTransparency = function(p: number)
						local imageTransparency = math.round(p * 4) / 4

						if imageTransparency ~= v5 then
							v5 = imageTransparency
							piece.slot.label.ImageTransparency = imageTransparency
						end
					end
				}),
				pulse = function(flag: boolean)
					local imageColor

					if flag then
						imageColor = color
					else
						imageColor = color3
					end

					if imageColor ~= v6 then
						v6 = imageColor
						piece.slot.label.ImageColor3 = imageColor
					end
				end
			}
		end, function(p, visible)
			p.piece.holder.Visible = visible
		end, function(p)
			p.piece.park()
		end)

		local updateCorpses = state.updateCorpses
		function state.updateCorpses(object)
			updateCorpses(object)
			local localPlayer = matchView.localPlayer
			local radius = object:raiseDef().radius
			local v3 = radius * radius

			for _, corps in object.corpses do
				local pulse = corps.visual.pulse

				if not pulse then
					continue
				end

				local v4 = corps.x - localPlayer.x
				local v5 = corps.y - localPlayer.y
				pulse(v3 < v4 * v4 + v5 * v5 or math.sin(object.time * 6 + corps.id) > 0)
			end
		end
	end

	local function wraithPool(p: string)
		local v3 = sprites:get(p)

		if not v3 then
			return nil
		end

		local projectiles = layers.Projectiles
		return Pool.new(function()
			local piece = newPiece(sprites, projectiles, 6)
			local v4 = false
			sprites:apply(piece.slot, v3, 1)
			return proxy({ piece = piece }, {
				ImageRectSize = function(vector2: Vector2)
					v4 = vector2.X < 0
					sprites:apply(piece.slot, v3, 1, v4)
				end,
				ImageTransparency = function(p2: number)
					piece.slot.label.ImageTransparency = math.round(p2 * 4) / 4
				end,
				Position = piece.place
			})
		end, function(p2, visible)
			p2.piece.holder.Visible = visible
		end, function(p2)
			p2.piece.park()
		end)
	end

	state.wraithPool = wraithPool("fx_proj_skull") or state.wraithPool
	state.bigWraithPool = wraithPool("fx_wraith_big") or state.bigWraithPool
end

function Status:update(_: number)
	if self.followDizzy then
		self:updateDizzy()
	end
end

function Status.destroy(_) end

return Status