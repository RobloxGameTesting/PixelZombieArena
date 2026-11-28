local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Figure = require(script.Parent.Parent.Figure)
local Figures = require(script.Parent.Parent.Figures)
local Fx = require(script.Parent.Parent.Fx)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local IconAtlas = require(script.Parent.Parent.UI.IconAtlas)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Pool = require(script.Parent.Parent.Util.Pool)
local SnapLerp = require(script.Parent.Parent.Util.SnapLerp)
local EnemyViews = require(script.Parent.EnemyViews)
local Glow = require(script.Parent.Parent.Pixel.Glow)

local color = Color3.fromRGB(176, 96, 255)
local v = { 3.4, 3 }

local MinionFlag = Snapshot.MinionFlag
local Abomination = MinionFlag.Abomination
local Attack = MinionFlag.Attack
local FaceLeft = MinionFlag.FaceLeft
local Hurt = MinionFlag.Hurt
local RaiseDead = Gear.RaiseDead
local abomination = Gear.Abomination

local color2 = Color3.fromRGB(176, 120, 255)
local color3 = Color3.fromRGB(226, 200, 255)
local color4 = Color3.fromRGB(236, 220, 255)

local color5 = Color3.fromRGB(150, 132, 176)

local v2 = { Color3.fromRGB(150, 146, 136), Color3.fromRGB(110, 106, 98), Color3.fromRGB(150, 98, 222) }
local v3 = { Color3.fromRGB(238, 228, 204), Color3.fromRGB(206, 192, 164), Color3.fromRGB(150, 98, 222) }
local color6 = Color3.fromRGB(150, 80, 255)

local color7 = Color3.fromRGB(26, 16, 34)
local color8 = Color3.fromRGB(14, 8, 18)
local color9 = Color3.fromRGB(186, 124, 255)
local udim = UDim.new(0, 2)

local color10 = Color3.fromRGB(160, 90, 255)

local color11 = Color3.fromRGB(236, 226, 202)
local color12 = Color3.fromRGB(150, 90, 236)
local color13 = Color3.fromRGB(238, 226, 255)

local color14 = Color3.fromRGB(196, 150, 255)

local color15 = Color3.fromRGB(210, 120, 255)

local color16 = Color3.fromRGB(150, 96, 230)

local skullShell = IconAtlas.icons.skullShell

local NecroViews = {}
NecroViews.__index = NecroViews

local function isRaiser(class: string): boolean
	local class2 = Classes[class]

	for _, v4 in not class2 and {} or class2.gears do
		local v5 = Gear[v4]

		if v5 and v5.kind == "Raise" then
			return true
		end
	end

	return false
end

function NecroViews.new(matchView)
	local object = setmetatable({}, NecroViews)
	object.matchView = matchView
	object.raiser = isRaiser(matchView.class)
	object.views = {}
	object.pools = {}
	object.snapshotIndex = 0
	object.claws = 0
	object.mine = { ghouls = 0, aboms = 0 }
	object.corpses = {}
	object.raisable = 0
	object.wraiths = {}
	object.puffs = 0
	object.eyes = 0
	object.ghoulCount = {}
	object.ghoulCountNext = {}
	object.time = 0
	local layers = matchView.view.layers
	object.layer = layers.Enemies

	object.auraPools = {}
	function object.makeAura()
		if matchView.pixel then
			return PixelUi.flatGlow(PixelUi.worldUnit(), {
				ImageColor3 = color2,
				ZIndex = 3,
				Parent = layers.Aura
			})
		end

		return Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageColor3 = color2,
			ZIndex = 3,
			Parent = layers.Aura
		})
	end

	local unit

	if matchView.pixel then
		unit = matchView.pixel.unit
	else
		unit = nil
	end

	object.pixelUnit = unit
	object.barPool = Pool.new(function()
		local v4 = {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = 0,
			BackgroundColor3 = 0,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 950001,
			Parent = 0
		}
		local size

		if unit then
			size = UDim2.fromScale(math.round(66 / unit) * unit, EnemyViews.PIXEL_BAR_ROWS * unit)
		else
			size = UDim2.fromOffset(66, 6)
		end

		v4.Size = size

		v4.BackgroundColor3 = color7
		v4.BackgroundTransparency = unit and 0 or 0.1

		v4.Parent = layers.Enemies
		local v5

		if not unit then
			v5 = Create("UICorner", { CornerRadius = udim })
		end

		local v6 = Create("Frame", v4, {
			v5,
			Create("UIStroke", {
				Color = color8,
				Thickness = unit or 1,
				Transparency = unit and 0 or 0.15
			})
		})

		local v7 = {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v6
		}
		local v8

		if not unit then
			v8 = Create("UICorner", { CornerRadius = udim })
		end

		return {
			root = v6,
			fill = Create("Frame", v7, {
				v8,
				Create("UIGradient", {
					Rotation = 90,
					Color = EnemyViews.barColors(color9, unit ~= nil)
				})
			}),
			share = 1
		}
	end, function(p, visible)
		p.root.Visible = visible
	end, function(p)
		p.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)

	object.corpsePool = Pool.new(function()
		local v4 = Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = layers.Aura
		})

		local scale = Create("UIScale", { Parent = v4 })
		local glow = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.fromOffset(70, 34),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageColor3 = color10,
			ZIndex = 1,
			Parent = v4
		})

		local bones = {}

		for _, rotation in { 28, -28 } do
			table.insert(bones, Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(0, 3),
				Size = UDim2.fromOffset(24, 5),
				Rotation = rotation,
				BackgroundColor3 = color11,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = v4
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Create("UIStroke", { Color = color12, Thickness = 1.5 })
			}))
		end

		return {
			root = v4,
			scale = scale,
			glow = glow,
			bones = bones,
			skull = Kit.icon("skull", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(0, -4),
				Size = UDim2.fromOffset(18, 18),
				ImageColor3 = color13,
				ZIndex = 3,
				Parent = v4
			})
		}
	end, function(p, visible)
		p.root.Visible = visible
	end, function(p)
		p.root.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)
	object.wraithPool = Pool.new(function()
		return Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(42, 42),
			BackgroundTransparency = 1,
			Image = IconAtlas.atlases[skullShell.atlas],
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 6,
			Parent = layers.Projectiles
		})
	end)

	object.bigWraithPool = Pool.new(function()
		return Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(63, 63),
			BackgroundTransparency = 1,
			Image = IconAtlas.atlases[skullShell.atlas],
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 6,
			Parent = layers.Projectiles
		})
	end)

	return object
end

function NecroViews:raiseDef()
	return self.matchView:gearDefFor(self.matchView.slot, "RaiseDead") or RaiseDead
end

function NecroViews:sizeScale(p: number)
	local pixelStep = self.matchView.view.pixelStep

	if self.pixelUnit and pixelStep and pixelStep % 1 == 0 then
		return math.max(pixelStep + 1, (math.round(pixelStep * p))) / pixelStep
	end

	return p
end

function NecroViews.setRoster(_, items)
	for _, item in items do
		if isRaiser(item.class) then
			Figure.warm()
			break
		end
	end
end

function NecroViews:getPool(p: string, flag: boolean, p2: string?)
	local pool = self.pools[p]

	if pool then
		return pool
	end

	local layer = self.layer
	local v4

	if flag then
		v4 = Figures.get("Abomination")
	else
		v4 = Figures.ghoul(p2)
	end

	pool = Pool.new(function()
		return Figure.new(layer, v4)
	end, function(object, p3)
		object:setVisible(p3)
	end, function(object)
		object:setPosition(Pool.PARKED, Pool.PARKED)
	end)
	self.pools[p] = pool

	return pool
end

function NecroViews:volumeOf(p: number, p2: number, p3: number)
	if p == self.matchView.slot then
		return 1
	end

	return self.matchView:volumeAt(p2, p3)
end

function NecroViews:shakeAt(p: number, p2: number, p3: number, flag: boolean)
	local matchView = self.matchView

	if flag then
		matchView:shake(p3)
		return
	end

	local localPlayer = matchView.localPlayer
	local v4 = p - localPlayer.x
	local v5 = p2 - localPlayer.y
	local v6 = 1 - math.clamp(math.sqrt(v4 * v4 + v5 * v5) / 600, 0, 1)

	if v6 > 0 then
		matchView:shake(p3 * v6 * 0.5)
	end
end

function NecroViews:beginSnapshot()
	self.snapshotIndex += 1
	self.claws = 0
	self.mineGhouls = 0
	self.mineAboms = 0
	table.clear(self.ghoulCountNext)
end

function NecroViews:apply(id: number, p: number, owner: number, flags: number, p2: number, p3: number, life: number)
	local v4 = self.views[id]
	local abom = bit32.band(flags, Abomination) ~= 0

	if v4 then
		SnapLerp.target(v4, p2, p3, self.matchView.serverTime)
	else
		local enemyType = Snapshot.enemyTypes[p]

		if not (abom or enemyType and Enemies[enemyType]) then
			return
		end

		local recipeId = abom and "Abomination" or "ghoul:" .. enemyType
		local figure = self:getPool(recipeId, abom, enemyType):acquire()
		figure:setTint(nil)
		figure:setScale(1)
		figure:setPosition(p2, p3)
		local radius

		if abom then
			radius = abomination.radius
		else
			radius = Enemies[enemyType].radius
		end

		local aura = self:auraPoolFor(radius):acquire()
		aura.Size = UDim2.fromOffset(radius * 3.4, radius * 1.4)

		local tree = self.matchView:gearDefFor(owner, abom and "Abomination" or "RaiseDead")

		if not tree then
			tree = if abom then abomination else RaiseDead
		end

		local mastery = tree.mastery or {}
		local v5

		if abom and mastery.behemoth then
			v5 = mastery.behemoth.size
		else
			v5 = (abom or not mastery.graveLords) and 1 or mastery.graveLords.size
		end

		local size = v5 == 1 and 1 or self:sizeScale(v5)

		if figure.setBaseScale then
			figure:setBaseScale(size)
		end

		if abom and mastery.behemoth and figure.setOverlay then
			figure:setOverlay("glow", true)
		end

		v4 = {
			id = id,
			owner = owner,
			abom = abom,
			recipeId = recipeId,
			figure = figure,
			aura = aura,
			radius = radius,
			x = p2,
			y = p3,
			fromX = p2,
			fromY = p3,
			toX = p2,
			toY = p3,
			t = 1,
			serverX = p2,
			serverY = p3,
			serverT = self.matchView.serverTime,
			speed = 0,
			facing = 1,
			flags = 0,
			lunge = 0,
			flash = 0,
			rise = abom and 0.4 or 0.42,
			landed = false,
			life = life,
			phase = math.random() * 3.141592653589793 * 2,
			onScreen = nil,
			tree = tree,
			mastery = mastery,
			size = size,
			lord = not abom and mastery.graveLords ~= nil,
			armor = 0
		}
		local armor

		if abom then
			armor = mastery.boneArmor
		end

		v4.armor = armor

		if abom then
			v4.bar = self.barPool:acquire()
			v4.bar.share = -1

			if self.matchView.pixel then
				local neon = {
					glow = Glow.label(self.matchView.view.layers.Aura, 2)
				}
				neon.glow.ImageColor3 = color
				neon.glow.Size = UDim2.fromOffset(radius * v[1], radius * v[2])
				v4.neon = neon
			end
		end

		self.views[id] = v4
	end

	v4.facing = bit32.band(flags, FaceLeft) == 0 and 1 or -1

	if bit32.band(flags, Attack) ~= 0 and bit32.band(v4.flags, Attack) == 0 then
		local figure = v4.figure

		if v4.abom or not (figure.playAttack and figure:playAttack()) then
			v4.lunge = 0.22
		end

		self:attackFx(v4)
	end

	if bit32.band(flags, Hurt) ~= 0 and self.time - (v4.flashAt or -1e999) >= 0.3 then
		v4.flashAt = self.time
		v4.flash = 0.08
	end

	v4.flags = flags
	v4.life = life
	v4.seenAt = self.snapshotIndex

	if owner == self.matchView.slot then
		if abom then
			self.mineAboms += 1
		else
			self.mineGhouls += 1
		end
	end

	if not abom then
		self.ghoulCountNext[owner] = (self.ghoulCountNext[owner] or 0) + 1
	end
end

function NecroViews:endSnapshot()
	for k, view in self.views do
		if view.seenAt == self.snapshotIndex then
			continue
		end

		if view.onScreen then
			self:endFx(view)
		end

		self:release(view)
		self.views[k] = nil
	end

	local mine = self.mine
	local mine2 = self.mine
	local mineGhouls = self.mineGhouls
	local mineAboms = self.mineAboms
	mine.ghouls = mineGhouls
	mine2.aboms = mineAboms
	local ghoulCountNext = self.ghoulCountNext
	local ghoulCount = self.ghoulCount
	self.ghoulCount = ghoulCountNext
	self.ghoulCountNext = ghoulCount
end

function NecroViews:auraPoolFor(p: number)
	local v4 = self.auraPools[p]

	if not v4 then
		v4 = Pool.new(self.makeAura)
		self.auraPools[p] = v4
	end

	return v4
end

function NecroViews:eyesOff(p)
	if p.eyes then
		local fx = self.matchView.pixel and self.matchView.pixel.fx

		if fx then
			fx:stop(p.eyes)
		end

		p.eyes = nil
		self.eyes -= 1
	end
end

function NecroViews:release(state)
	self:eyesOff(state)
	local figure = state.figure

	if figure.setBaseScale then
		figure:setBaseScale(1)
	end

	if figure.setOverlay then
		figure:setOverlay("glow", false)
		figure:setOverlay("bone", false)
	end

	state.figure:setScale(1)
	state.figure:setTilt(0)
	self:getPool(state.recipeId, state.abom):release(state.figure)
	self:auraPoolFor(state.radius):release(state.aura)

	if state.neon then
		Glow.off(state.neon)
		state.neon.glow:Destroy()
		state.neon = nil
	end

	if state.bar then
		state.bar.fill.Visible = true
		self.barPool:release(state.bar)
		state.bar = nil
	end
end

function NecroViews:attackFx(data)
	if not data.onScreen then
		return
	end

	local matchView = self.matchView
	local effects = matchView.effects
	local v4 = data.owner == matchView.slot

	if data.abom then
		local tree = data.tree
		local v5 = data.x + data.facing * tree.smashReach
		local v6 = data.y + data.radius * 0.4
		effects:dust(v5, v6, tree.smashRadius * 0.9, color5)
		effects:ring(v5, v6, tree.smashRadius * 0.55, color2)
		effects:gibs(v5, v6, v2, 6, 0.9)
		Sounds.play("AbomSmash", self:volumeOf(data.owner, data.x, data.y) * (v4 and 0.9 or 0.6))
		self:shakeAt(v5, v6, 3.5, v4)

		if v4 then
			Haptics.play("stomp", 0.35)
		end
	else
		if self.claws >= 8 then
			return
		end

		self.claws += 1
		effects:claw(data.x + data.facing * (data.radius + 10), data.y - data.radius * 0.7, data.facing, color3)

		if v4 then
			Sounds.play("Hit", 0.3, 1.45)
		end
	end
end

function NecroViews:endFx(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local x = data.x
	local y = data.y

	if data.abom then
		effects:burst(x, y - data.radius * 0.5, data.radius * 1.4, color2)
		effects:ring(x, y, data.radius * 2.6, color2)
		effects:ring(x, y, data.radius * 1.5, color3)
		effects:gibs(x, y, v3, 12, 1.2)
		effects:soulBurst(x, y - data.radius, data.radius * 2.4, 4)
		local volume = self:volumeOf(data.owner, x, y)
		Sounds.play("SkullBurst", volume * 0.8, 0.75)
		Sounds.play("AbomSmash", volume * 0.6, 0.7)
		self:shakeAt(x, y, 6, data.owner == matchView.slot)
	else
		effects:soul(x, y - data.radius * 0.8, data.radius)
		effects:burst(x, y - data.radius * 0.4, data.radius * 0.8, color2)
		effects:gibs(x, y, v3, 3, 0.7)
	end
end

function NecroViews:updateViews(p: number, p2: number)
	local view = self.matchView.view
	local visibleSize, v4 = view:getVisibleSize()
	local v5 = visibleSize / 2 + 80
	local v6 = v4 / 2 + 80
	local cameraX = view.cameraX
	local cameraY = view.cameraY

	for _, view2 in self.views do
		local v7, v8 = SnapLerp.step(view2, p)
		local v9 = math.sqrt((v7 - view2.x) ^ 2 + (v8 - view2.y) ^ 2)
		local speed

		if p > 0 then
			speed = view2.speed + (v9 / p - view2.speed) * math.min(1, p * 10)
		else
			speed = view2.speed
		end

		view2.speed = speed
		view2.x = v7
		view2.y = v8
		view2.lunge = math.max(0, view2.lunge - p)
		view2.flash = math.max(0, view2.flash - p)
		local v10 = view2.rise > 0

		if v10 then
			view2.rise = math.max(0, view2.rise - p)
		end

		local v11 = view2.radius * 3
		local v12

		if math.abs(v7 - cameraX) <= v5 + v11 then
			v12 = math.abs(v8 - cameraY) <= v6 + v11
		else
			v12 = false
		end

		if v12 ~= view2.onScreen then
			view2.onScreen = v12
			view2.figure:setVisible(v12)
			view2.aura.Visible = v12

			if not v12 then
				self:eyesOff(view2)
			end

			if view2.neon and not v12 then
				Glow.off(view2.neon)
			end

			if view2.bar then
				view2.bar.root.Visible = v12
			end
		end

		if not v12 then
			continue
		end

		local figure = view2.figure
		figure:setFacing(view2.facing)

		local v13 = nil
		local v14 = nil

		if view2.flash > 0 then
			v13 = Color3.new(1, 1, 1)
			v14 = 0.5
		elseif not view2.abom and view2.life < 0.15 and math.floor(p2 * 14) % 2 == 0 then
			v13 = color4
			v14 = 0.6
		end

		figure:setTint(v13, v14)

		local recipe = figure.recipe
		local v15 = not (view2.lunge > 0) and 0 or math.sin((1 - view2.lunge / 0.22) * 3.141592653589793)
		local v16 = view2.speed > 30
		local v17 = math.sin(p2 * 9 + view2.phase) * recipe.wobble
		local v18 = recipe.lean * view2.facing + v17 + (not v16 and 0 or 9 * view2.facing) + view2.facing * v15 * 20

		local v19 = 0
		local v20

		if v10 then
			local v21 = 1 - view2.rise / (view2.abom and 0.4 or 0.42)

			if view2.abom then
				if v21 < 0.62 then
					local v22 = v21 / 0.62
					v20 = 0.25 + 1.05 * v22
					v19 = -math.sin(v22 * 3.141592653589793) * 26
				else
					v20 = 1.3 - 0.3 * (v21 - 0.62) / 0.38
				end

				if v21 >= 0.62 and not view2.landed then
					view2.landed = true
					self:abomLanded(view2)
				end
			else
				local v22 = 1 - (1 - v21) ^ 3
				v18 += view2.facing * (84 * (1 - v22) - math.sin(v21 * 3.141592653589793) * 8 * v21)
				v20 = 0.85 + 0.15 * v22
			end
		else
			v20 = 1
		end

		if not figure.setBaseScale then
			v20 *= view2.size
		end

		figure:setScale(v20)
		figure:setTilt(v18)
		figure:setPosition(v7 + view2.facing * v15 * view2.radius * 0.55, v8 + v19)
		figure:setDepth(math.floor(v8 / 4) + 100000)
		local armor = view2.armor

		if armor and figure.setOverlay then
			local armorOn = view2.life < armor.below

			if armorOn ~= view2.armorOn then
				view2.armorOn = armorOn
				figure:setOverlay("bone", armorOn)
			end
		end

		local aura = view2.aura
		local v21 = view2.lord and 0.2 or 0
		local packFrenzy = not view2.abom and view2.mastery.packFrenzy

		if packFrenzy and (self.ghoulCount[view2.owner] or 0) > packFrenzy.count then
			v21 += 0.15
		end

		aura.Position = UDim2.fromScale(v7, v8 + view2.radius * 0.55)
		aura.ImageTransparency = 1 - (v21 + 0.42 + math.sin(p2 * 4 + view2.phase) * 0.1)

		if view2.lord then
			local fx = self.matchView.pixel and self.matchView.pixel.fx

			if fx and figure.heightAt then
				local v22 = v7 + view2.facing * 6 * self.pixelUnit * view2.size
				local v23 = v8 - figure:heightAt(0.62) + v19

				if view2.eyes or not (self.eyes < 24) then
					if view2.eyes then
						fx:move(view2.eyes, v22, v23)
					end
				else
					view2.eyes = fx:play("fx_ghoul_eyes", v22, v23, {
						loop = true,
						z = 6,
						flipped = view2.facing < 0,
						glow = "ghoulEyes",
						glowColor = color15,
						glowSize = 30
					})

					if view2.eyes then
						self.eyes += 1
					end
				end
			end
		end

		local neon = view2.neon

		if neon and Glow.take(neon, "minion") then
			neon.glow.Position = UDim2.fromScale(v7, v8 - view2.radius * 0.8 + v19)
			neon.glow.ImageTransparency = neon.glowSpec.alpha + math.sin(p2 * 2 + view2.phase) * 0.08
		end

		local bar = view2.bar

		if not bar then
			continue
		end

		local v22

		if figure.top then
			v22 = figure:top() + 5
		else
			v22 = view2.radius * 2.05
		end

		local pixelUnit = self.pixelUnit

		if pixelUnit then
			bar.root.Position = UDim2.fromScale(
				math.round(v7 / pixelUnit) * pixelUnit,
				math.round((v8 - v22 + v19) / pixelUnit) * pixelUnit
			)
		else
			bar.root.Position = UDim2.fromScale(v7, v8 - v22 + v19)
		end

		local share = math.clamp(view2.life, 0, 1)

		if not (math.abs(share - bar.share) >= 0.005) then
			continue
		end

		bar.share = share
		bar.fill.Size = UDim2.fromScale(share, 1)
		bar.fill.Visible = share > 0.001
	end
end

function NecroViews:abomLanded(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v4 = data.owner == matchView.slot
	effects:dust(data.x, data.y + data.radius * 0.5, data.radius * 3.2, color5)
	effects:ring(data.x, data.y, data.radius * 2.8, color3)
	effects:gibs(data.x, data.y, v2, 10, 1.1)
	self:shakeAt(data.x, data.y, 8, v4)

	if v4 then
		Haptics.play("boom", 0.6)
	end
end

function NecroViews.addCorpses(data, list)
	if not data.raiser then
		return
	end

	local corpses = data.corpses

	for i = 1, #list - 3, 4 do
		if #corpses >= 60 then
			local v4 = table.remove(corpses, 1)
			data.corpsePool:release(v4.visual)
		end

		local enemyType = Snapshot.enemyTypes[list[i + 3]]
		local v4 = enemyType and Enemies[enemyType]
		local visual = data.corpsePool:acquire()
		local item = list[i + 1]
		local item2 = list[i + 2]
		visual.root.Position = UDim2.fromScale(item, item2 + 4)
		visual.scale.Scale = math.clamp((not v4 and 20 or v4.radius) / 20, 0.8, 1.6)
		visual.root.Rotation = (math.random() - 0.5) * 30
		table.insert(corpses, {
			id = list[i],
			x = item,
			y = item2,
			at = data.time,
			visual = visual,
			alpha = -1
		})
	end
end

local function setCorpseAlpha(visual, p: number) -- 1 equivalent call inferred from this helper
	local v4 = 1 - p

	for _, bone in visual.bones do
		bone.BackgroundTransparency = v4
		bone.UIStroke.Transparency = v4
	end

	visual.skull.ImageTransparency = v4
end

function NecroViews:updateCorpses()
	local corpses = self.corpses

	if #corpses == 0 then
		self.raisable = 0
		return
	end

	local time = self.time
	local localPlayer = self.matchView.localPlayer
	local v4 = self:raiseDef()
	local corpseTime = v4.corpseTime
	local v5 = v4.radius * v4.radius
	local v6 = 1
	local count = 0

	while v6 <= #corpses do
		local corps = corpses[v6]
		local v7 = time - corps.at

		if corpseTime <= v7 then
			self.corpsePool:release(corps.visual)
			table.remove(corpses, v6)
		else
			v6 += 1
			local v8 = math.clamp(v7 / 0.25, 0, 1)
			local v9 = math.clamp((corpseTime - v7) / 1.5, 0, 1)

			local v10 = corps.x - localPlayer.x
			local v11 = corps.y - localPlayer.y
			local v12 = v10 * v10 + v11 * v11 <= v5
			local alpha = math.min(v8, v9) * (v12 and 1 or 0.5)

			if math.abs(alpha - corps.alpha) > 0.02 or alpha >= 1 and corps.alpha < 1 then
				corps.alpha = alpha
				setCorpseAlpha(corps.visual, alpha) -- inferred equivalent call
			end

			local v13 = not v12 and 0.3 or math.sin(time * 6 + corps.id) * 0.12 + 0.62

			corps.visual.glow.ImageTransparency = 1 - v13 * alpha

			if v12 then
				count += 1
			end
		end
	end

	self.raisable = count
end

function NecroViews:removeCorpses(list)
	local set = {}

	for i = 1, #list - 2, 3 do
		set[list[i]] = true
	end

	local corpses = self.corpses

	for i = #corpses, 1, -1 do
		if not set[corpses[i].id] then
			continue
		end

		self.corpsePool:release(corpses[i].visual)
		table.remove(corpses, i)
	end
end

function NecroViews:raise(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v4 = data.slot == matchView.slot
	local corpses = data.corpses or {}

	if self.raiser then
		self:removeCorpses(corpses)
	end

	if data.feast then
		for i = 1, #corpses - 2, 3 do
			local corps = corpses[i + 1]
			local corps2 = corpses[i + 2]
			effects:arcPiece(data.x, data.y - 40, corps, corps2 - 12, color2, 5, 0.28)
			effects:burst(corps, corps2, 18, color2)
			effects:soul(corps, corps2 - 14, 18, 0.08)
		end

		Sounds.play("RaiseDead", self:volumeOf(data.slot, data.x, data.y) * 0.35, 1.2)
	else
		effects:pulse(data.x, data.y, data.radius, color2)
		effects:ring(data.x, data.y, 60, color3)

		for i = 1, #corpses - 2, 3 do
			local corps = corpses[i + 1]
			local corps2 = corpses[i + 2]
			effects:arcPiece(data.x, data.y - 40, corps, corps2 - 12, color2, 5, 0.28)
			effects:shape(effects.rectPool, corps, corps2 + 6, Vector2.new(22, 30), Vector2.new(6, 110), {
				color = color14,
				duration = 0.38,
				transparency = 0.25,
				anchor = Vector2.new(0.5, 1)
			})

			effects:burst(corps, corps2, 20, color2)
			effects:ring(corps, corps2, 34, color3)
			effects:gibs(corps, corps2, v3, 4, 0.7)
			effects:soul(corps, corps2 - 14, 22, 0.08)
		end

		Sounds.play("RaiseDead", self:volumeOf(data.slot, data.x, data.y))

		if v4 then
			matchView.hud:flashTint(color6, 0.45)
			matchView:shake(5)
			Haptics.play("boom", 0.45)
		end
	end
end

function NecroViews:summon(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v4 = data.slot == matchView.slot
	effects:pulse(data.x, data.y, 110, color2)
	effects:ring(data.x, data.y, 80, color3)
	effects:burst(data.x, data.y, 44, color2)
	effects:gibs(data.x, data.y, v3, 8, 1)
	Sounds.play("Abomination", self:volumeOf(data.slot, data.x, data.y))

	if v4 then
		matchView.hud:flashTint(color6, 0.4)
	end
end

function NecroViews:march(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v4 = data.slot == matchView.slot
	local wraiths = data.wraiths or {}
	local v5 = math.max(1, data.speed or 760)
	local set = {}

	for _, v6 in data.big or {} do
		set[v6] = true
	end

	for i = 1, #wraiths - 4, 5 do
		if #self.wraiths >= 64 then
			break
		end

		local wraith = wraiths[i]
		local wraith2 = wraiths[i + 1]
		local wraith3 = wraiths[i + 2]
		local wraith4 = wraiths[i + 3]
		local launchAt = self.time + wraiths[i + 4]
		local v6 = math.sqrt((wraith3 - wraith) ^ 2 + (wraith4 - wraith2) ^ 2)
		table.insert(self.wraiths, {
			fromX = wraith,
			fromY = wraith2,
			toX = wraith3,
			toY = wraith4,
			launchAt = launchAt,
			arriveAt = launchAt + v6 / v5,
			phase = math.random() * 3.141592653589793 * 2,
			smokeAt = 0,
			big = set[(i - 1) // 5 + 1] == true
		})
	end

	local view = matchView.players:getView(data.slot)

	if view then
		effects:burst(view.x, view.y - 24, 40, color2)
		effects:ring(view.x, view.y, 90, color3)
	end

	local v6 = matchView:gearDefFor(data.slot, "DeathMarch") or Gear.DeathMarch
	effects:pulse(data.x, data.y, v6.spread + 40, color2)
	Sounds.play("DeathMarch", self:volumeOf(data.slot, data.x, data.y))

	if v4 then
		matchView.hud:flashTint(color6, 0.55)
		matchView:shake(7)
		Haptics.play("boom", 0.6)
	end
end

function NecroViews.endWraithNear(p, p2: number, p3: number, p4: number)
	local v4 = p4 * p4
	local v5 = nil

	for k, wraith in p.wraiths do
		if not wraith.visual then
			continue
		end

		local v6 = wraith.x - p2
		local v7 = wraith.y - p3
		local v8 = v6 * v6 + v7 * v7

		if not (v8 <= v4) then
			continue
		end

		v5 = k
		v4 = v8
	end

	if v5 then
		local v6 = table.remove(p.wraiths, v5)
		v6.pool:release(v6.visual)
	end
end

function NecroViews.wraithBack(p, p2)
	local wraiths = p2.wraiths or {}
	local v4 = math.max(1, p2.speed or 760)

	for i = 1, #wraiths - 3, 4 do
		if #p.wraiths >= 64 then
			break
		end

		local wraith = wraiths[i]
		local wraith2 = wraiths[i + 1]
		local wraith3 = wraiths[i + 2]
		local wraith4 = wraiths[i + 3]
		local v5 = math.sqrt((wraith3 - wraith) ^ 2 + (wraith4 - wraith2) ^ 2)
		table.insert(p.wraiths, {
			fromX = wraith,
			fromY = wraith2,
			toX = wraith3,
			toY = wraith4,
			launchAt = p.time,
			arriveAt = p.time + v5 / v4,
			phase = math.random() * 3.141592653589793 * 2,
			smokeAt = 1e999,
			faint = true
		})
	end
end

function NecroViews.boneBurst(p, data)
	local matchView = p.matchView

	if not matchView:shotOnScreen(data.x, data.y, 0, 0) then
		return
	end

	local effects = matchView.effects
	effects:burst(data.x, data.y - 10, data.radius * 0.5, color2)
	effects:ring(data.x, data.y, data.radius, color3)
	effects:gibs(data.x, data.y, v3, 6, 0.9)
	Sounds.play("Break", matchView:volumeAt(data.x, data.y) * 0.35, 1.3)
end

function NecroViews.roar(p, p2)
	local view = p.views[p2.id]

	if not (view and view.onScreen) then
		return
	end

	local effects = p.matchView.effects
	effects:ring(view.x, view.y, view.tree.tauntRadius * 0.5, color2)
	effects:pulse(view.x, view.y, view.tree.tauntRadius * 0.35, color3)
end

function NecroViews:updateWraiths(p: number)
	local wraiths = self.wraiths
	local effects = self.matchView.effects
	local count = 0

	for _, wraith in wraiths do
		if wraith.visual then
			count += 1
		end
	end

	local v4 = math.max(1, count / 8) * 0.035
	local v5 = 1

	while v5 <= #wraiths do
		local wraith = wraiths[v5]

		if p < wraith.launchAt then
			v5 += 1
		else
			local v6 = (p - wraith.launchAt) / math.max(0.05, wraith.arriveAt - wraith.launchAt)

			if v6 >= 1 then
				if wraith.visual then
					wraith.pool:release(wraith.visual)
				end

				table.remove(wraiths, v5)
			else
				v5 += 1
				local v7 = wraith.toX - wraith.fromX
				local v8 = wraith.toY - wraith.fromY

				if not wraith.visual then
					local pool

					if wraith.big then
						pool = self.bigWraithPool
					else
						pool = self.wraithPool
					end

					wraith.pool = pool
					local visual = pool:acquire()
					visual.ImageTransparency = wraith.faint and 0.5 or 0

					local v9 = v7 < 0
					local rect = skullShell.rect
					local v10

					if v9 then
						v10 = rect[1] + rect[3]
					else
						v10 = rect[1]
					end

					visual.ImageRectOffset = Vector2.new(v10, rect[2])
					local v11

					if v9 then
						v11 = -rect[3]
					else
						v11 = rect[3]
					end

					visual.ImageRectSize = Vector2.new(v11, rect[4])
					wraith.angle = math.deg((math.atan2(v8, v7))) - (v9 and 180 or 0)
					wraith.visual = visual

					if not wraith.faint and self.puffs < 5 then
						self.puffs += 1
						effects:puff(wraith.fromX, wraith.fromY, 16, color16, 0.35)
					end
				end

				local v9 = math.max(0.001, (math.sqrt(v7 * v7 + v8 * v8)))
				local v10 = math.sin(v6 * 3.141592653589793 * 3 + wraith.phase) * 5 * math.sin(v6 * 3.141592653589793)
				local v11 = wraith.fromX + v7 * v6 - v8 / v9 * v10
				local v12 = wraith.fromY + v8 * v6 + v7 / v9 * v10
				wraith.x = v11
				wraith.y = v12
				local visual = wraith.visual
				visual.Position = UDim2.fromScale(v11, v12)
				visual.Rotation = wraith.angle

				if wraith.smokeAt <= p and self.puffs < 5 then
					wraith.smokeAt = p + v4
					self.puffs += 1
					effects:puff(v11 - v7 / v9 * 42 * 0.35, v12 - v8 / v9 * 42 * 0.35, 9, color16, 0.32)
				end
			end
		end
	end
end

function NecroViews:update(p: number, time: number)
	self.time = time
	self.puffs = 0

	if next(self.views) then
		self:updateViews(p, time)
	end

	if self.raiser then
		self:updateCorpses()
	end

	if #self.wraiths > 0 then
		self:updateWraiths(time)
	end
end

return NecroViews