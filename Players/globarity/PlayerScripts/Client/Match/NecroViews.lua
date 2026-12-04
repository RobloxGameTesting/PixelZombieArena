local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Classes = require(ReplicatedStorage.Shared.Defs.Classes)
local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local Gear = require(ReplicatedStorage.Shared.Defs.Gear)
local GhoulMath = require(ReplicatedStorage.Shared.GhoulMath)
local Snapshot = require(ReplicatedStorage.Shared.Snapshot)
local Figure = require(script.Parent.Parent.Figure)
local Figures = require(script.Parent.Parent.Figures)
local Fx = require(script.Parent.Parent.Fx)
local Haptics = require(script.Parent.Parent.Haptics)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local IconAtlas = require(script.Parent.Parent.UI.IconAtlas)
local Kit = require(script.Parent.Parent.UI.Kit)
local LowEnd = require(script.Parent.Parent.LowEnd)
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

local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()

local color2 = Color3.fromRGB(176, 120, 255)
local color3 = Color3.fromRGB(226, 200, 255)
local color4 = Color3.fromRGB(236, 220, 255)

local color5 = Color3.fromRGB(150, 132, 176)

local v2 = { Color3.fromRGB(150, 146, 136), Color3.fromRGB(110, 106, 98), Color3.fromRGB(150, 98, 222) }
local v3 = { Color3.fromRGB(238, 228, 204), Color3.fromRGB(206, 192, 164), Color3.fromRGB(150, 98, 222) }
local color6 = Color3.fromRGB(150, 80, 255)

local color7 = Color3.fromRGB(196, 160, 255)
local color8 = Color3.fromRGB(236, 222, 255)
local v4 = {
	color = color7,
	edgeColor = color8,
	fill = 0.9,
	edge = 0.45,
	z = 2
}

local v5 = {
	color = color7,
	edgeColor = color3,
	fill = 0.92,
	edge = 0.5,
	z = 2
}

local color9 = Color3.fromRGB(214, 186, 146)

local color10 = Color3.fromRGB(196, 150, 255)

local _ = {
	fieldDraw = "fx_mind_field_draw",
	gather = "fx_mind_gather",
	fieldBurst = "fx_mind_field_burst",
	fieldFade = "fx_mind_field_fade",
	ghostFlare = "fx_mind_ghost_flare",
	wave = "fx_mind_wave",
	flash = "fx_mind_flash",
	hit = "fx_mind_hit",
	shard = "fx_mind_shard_",
	mark = "fx_mind_mark",
	claw = "fx_mind_claw",
	snap = "fx_mind_snap"
}

local v6 = { 10, 6, 3 }
local v7 = { 24, 14, 6 }

local v8 = {
	{ 0.035, 0.3 },
	{ 0.07, 0.55 }
}
local color11 = Color3.fromRGB(196, 160, 255)

local color12 = Color3.fromRGB(26, 16, 34)
local color13 = Color3.fromRGB(14, 8, 18)
local color14 = Color3.fromRGB(186, 124, 255)
local udim = UDim.new(0, 2)

local color15 = Color3.fromRGB(160, 90, 255)

local color16 = Color3.fromRGB(236, 226, 202)
local color17 = Color3.fromRGB(150, 90, 236)
local color18 = Color3.fromRGB(238, 226, 255)

local color19 = Color3.fromRGB(196, 150, 255)

local color20 = Color3.fromRGB(210, 120, 255)

local color21 = Color3.fromRGB(150, 96, 230)

local skullShell = IconAtlas.icons.skullShell

local NecroViews = {}
NecroViews.__index = NecroViews

local function isRaiser(class: string) -- 2 equivalent calls inferred from this helper
	return GhoulMath.isRaiser(Classes[class])
end

function NecroViews.new(matchView)
	local object = setmetatable({}, NecroViews)
	object.matchView = matchView
	object.raiser = isRaiser(matchView.class) -- inferred equivalent call
	object.raisers = 1
	object.views = {}
	object.pools = {}
	object.snapshotIndex = 0
	object.claws = 0
	object.mine = { ghouls = 0, aboms = 0 }
	object.corpses = {}
	object.boneSpots = {}
	object.raisable = 0
	object.wraiths = {}
	object.charmRings = {}
	object.bossBoxes = {}
	object.slams = {}
	object.charmMarks = {}
	object.shards = {}
	object.shardSlots = {}
	object.charmMarkCount = 0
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
		local v9 = {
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

		v9.Size = size

		v9.BackgroundColor3 = color12
		v9.BackgroundTransparency = unit and 0 or 0.1

		v9.Parent = layers.Enemies
		local v10

		if not unit then
			v10 = Create("UICorner", { CornerRadius = udim })
		end

		local v11 = Create("Frame", v9, {
			v10,
			Create("UIStroke", {
				Color = color13,
				Thickness = unit or 1,
				Transparency = unit and 0 or 0.15
			})
		})

		local v12 = {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = v11
		}
		local v13

		if not unit then
			v13 = Create("UICorner", { CornerRadius = udim })
		end

		return {
			root = v11,
			fill = Create("Frame", v12, {
				v13,
				Create("UIGradient", {
					Rotation = 90,
					Color = EnemyViews.barColors(color14, unit ~= nil)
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
		local v9 = Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = layers.Aura
		})

		local scale = Create("UIScale", { Parent = v9 })
		local glow = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.fromOffset(70, 34),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageColor3 = color15,
			ZIndex = 1,
			Parent = v9
		})

		local bones = {}

		for _, rotation in { 28, -28 } do
			table.insert(bones, Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(0, 3),
				Size = UDim2.fromOffset(24, 5),
				Rotation = rotation,
				BackgroundColor3 = color16,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = v9
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Create("UIStroke", { Color = color17, Thickness = 1.5 })
			}))
		end

		return {
			root = v9,
			scale = scale,
			glow = glow,
			bones = bones,
			skull = Kit.icon("skull", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(0, -4),
				Size = UDim2.fromOffset(18, 18),
				ImageColor3 = color18,
				ZIndex = 3,
				Parent = v9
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

function NecroViews:setRoster(items)
	local count = 0

	for _, item in items do
		if isRaiser(item.class) then -- inferred equivalent call
			count += 1
		end
	end

	self.raisers = count

	if count > 0 then
		Figure.warm()
	end
end

function NecroViews.ghoulCap(p, p2)
	return GhoulMath.cap(p2, p.raisers)
end

function NecroViews:getPool(p: string, flag: boolean, p2: string?)
	local pool = self.pools[p]

	if pool then
		return pool
	end

	local layer = self.layer
	local v9

	if flag then
		v9 = Figures.get("Abomination")
	else
		v9 = Figures.ghoul(p2)
	end

	pool = Pool.new(function()
		return Figure.new(layer, v9)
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
	local v9 = p - localPlayer.x
	local v10 = p2 - localPlayer.y
	local v11 = 1 - math.clamp(math.sqrt(v9 * v9 + v10 * v10) / 600, 0, 1)

	if v11 > 0 then
		matchView:shake(p3 * v11 * 0.5)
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
	local v9 = self.views[id]
	local abom = bit32.band(flags, Abomination) ~= 0

	if v9 then
		SnapLerp.target(v9, p2, p3, self.matchView.serverTime)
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
		local v10

		if abom and mastery.behemoth then
			v10 = mastery.behemoth.size
		else
			v10 = (abom or not mastery.graveLords) and 1 or mastery.graveLords.size
		end

		local size = v10 == 1 and 1 or self:sizeScale(v10)

		if figure.setBaseScale then
			figure:setBaseScale(size)
		end

		if abom and mastery.behemoth and figure.setOverlay then
			figure:setOverlay("glow", true)
		end

		v9 = {
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
			["id"] = nil,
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
			rise = abom and 0.4 or 0.42
		}
		local bone

		if not abom then
			bone = self:takeBoneSpot(p2, p3, self.time) or nil
		end

		v9.bone = bone
		v9.landed = false
		v9.life = life
		v9.phase = math.random() * 3.141592653589793 * 2
		v9.onScreen = nil
		v9.tree = tree
		v9.mastery = mastery
		v9.size = size
		v9.lord = not abom and mastery.graveLords ~= nil
		local armor

		if abom then
			armor = mastery.boneArmor
		end

		v9.armor = armor

		if abom then
			v9.bar = self.barPool:acquire()
			v9.bar.share = -1

			if self.matchView.pixel then
				local neon = {
					glow = Glow.label(self.matchView.view.layers.Aura, 2)
				}
				neon.glow.ImageColor3 = color
				neon.glow.Size = UDim2.fromOffset(radius * v[1], radius * v[2])
				v9.neon = neon
			end
		end

		self.views[id] = v9
	end

	v9.facing = bit32.band(flags, FaceLeft) == 0 and 1 or -1

	if bit32.band(flags, Attack) ~= 0 and bit32.band(v9.flags, Attack) == 0 then
		local figure = v9.figure

		if v9.abom or not (figure.playAttack and figure:playAttack()) then
			v9.lunge = 0.22
		end

		self:attackFx(v9)
	end

	if bit32.band(flags, Hurt) ~= 0 and self.time - (v9.flashAt or -1e999) >= 0.3 then
		v9.flashAt = self.time
		v9.flash = 0.08
	end

	v9.flags = flags
	v9.life = life
	v9.seenAt = self.snapshotIndex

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
	local v9 = self.auraPools[p]

	if not v9 then
		v9 = Pool.new(self.makeAura)
		self.auraPools[p] = v9
	end

	return v9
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

	if state.slamming and figure.releaseHold then
		figure:releaseHold()
	end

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
	local v9 = data.owner == matchView.slot

	if data.abom then
		local tree = data.tree
		local v10 = data.x + data.facing * tree.smashReach
		local v11 = data.y + data.radius * 0.4
		effects:dust(v10, v11, tree.smashRadius * 0.9, color5)
		effects:ring(v10, v11, tree.smashRadius * 0.55, color2)
		effects:gibs(v10, v11, v2, 6, 0.9)
		Sounds.play("AbomSmash", self:volumeOf(data.owner, data.x, data.y) * (v9 and 0.9 or 0.6))
		self:shakeAt(v10, v11, 3.5, v9)

		if v9 then
			Haptics.play("stomp", 0.35)
		end
	else
		if self.claws >= 8 then
			return
		end

		self.claws += 1
		effects:claw(data.x + data.facing * (data.radius + 10), data.y - data.radius * 0.7, data.facing, color3)

		if v9 then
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

function NecroViews:collectBosses(p: number, p2: number, p3: number, p4: number)
	local bossBoxes = self.bossBoxes
	table.clear(bossBoxes)

	for _, view in self.matchView.enemies.views do
		if not (view.def.boss and math.abs(view.x - p) <= p3 and math.abs(view.y - p2) <= p4) then
			continue
		end

		local figure = view.figure
		local top

		if figure and figure.heightAt then
			top = figure:heightAt(1)
		else
			top = view.radius * 3
		end

		table.insert(bossBoxes, {
			x = view.x,
			y = view.y,
			half = view.radius * 1.2,
			top = top
		})
	end
end

function NecroViews:behindBoss(p: number, p2: number, p3: number): boolean
	for _, bossBox in self.bossBoxes do
		if p2 < bossBox.y and bossBox.y - bossBox.top < p2 and math.abs(p - bossBox.x) < bossBox.half + p3 then
			return true
		end
	end

	return false
end

function NecroViews:updateViews(p: number, p2: number)
	local view = self.matchView.view
	local visibleSize, v9 = view:getVisibleSize()
	local v10 = visibleSize / 2 + 80
	local v11 = v9 / 2 + 80
	local cameraX = view.cameraX
	local cameraY = view.cameraY
	self:collectBosses(cameraX, cameraY, v10, v11)

	for _, view2 in self.views do
		local v12, v13 = SnapLerp.step(view2, p)
		local v14 = math.sqrt((v12 - view2.x) ^ 2 + (v13 - view2.y) ^ 2)
		local speed

		if p > 0 then
			speed = view2.speed + (v14 / p - view2.speed) * math.min(1, p * 10)
		else
			speed = view2.speed
		end

		view2.speed = speed
		view2.x = v12
		view2.y = v13
		view2.lunge = math.max(0, view2.lunge - p)
		view2.flash = math.max(0, view2.flash - p)
		local v15 = view2.rise > 0

		if v15 then
			view2.rise = math.max(0, view2.rise - p)
		end

		local v16 = view2.radius * 3
		local v17

		if math.abs(v12 - cameraX) <= v10 + v16 then
			v17 = math.abs(v13 - cameraY) <= v11 + v16
		else
			v17 = false
		end

		if v17 ~= view2.onScreen then
			view2.onScreen = v17
			view2.figure:setVisible(v17)
			view2.aura.Visible = v17

			if not v17 then
				self:eyesOff(view2)
			end

			if view2.neon and not v17 then
				Glow.off(view2.neon)
			end

			if view2.bar then
				view2.bar.root.Visible = v17
			end
		end

		if not v17 then
			continue
		end

		local figure = view2.figure
		figure:setFacing(view2.facing)

		local v18 = nil
		local v19 = nil

		if view2.flash > 0 then
			v18 = Color3.new(1, 1, 1)
			v19 = 0.5
		elseif not view2.abom and view2.life < 0.15 and math.floor(p2 * 14) % 2 == 0 then
			v18 = color4
			v19 = 0.6
		end

		figure:setTint(v18, v19)

		local recipe = figure.recipe
		local v20 = not (view2.lunge > 0) and 0 or math.sin((1 - view2.lunge / 0.22) * 3.141592653589793)
		local v21 = view2.speed > 30
		local v22 = math.sin(p2 * 9 + view2.phase) * recipe.wobble
		local v23 = recipe.lean * view2.facing + v22 + (not v21 and 0 or 9 * view2.facing) + view2.facing * v20 * 20

		local v24 = 0
		local v25

		if v15 then
			local v26 = 1 - view2.rise / (view2.abom and 0.4 or 0.42)

			if view2.abom then
				if v26 < 0.62 then
					local v27 = v26 / 0.62
					v25 = 0.25 + 1.05 * v27
					v24 = -math.sin(v27 * 3.141592653589793) * 26
				else
					v25 = 1.3 - 0.3 * (v26 - 0.62) / 0.38
				end

				if v26 >= 0.62 and not view2.landed then
					view2.landed = true
					self:abomLanded(view2)
				end
			elseif view2.bone then
				local v27 = 1 - (1 - v26) ^ 3
				v25 = 0.35 + 0.65 * v27
				v24 = (1 - v27) * 14
			else
				local v27 = 1 - (1 - v26) ^ 3
				v23 += view2.facing * (84 * (1 - v27) - math.sin(v26 * 3.141592653589793) * 8 * v26)
				v25 = 0.85 + 0.15 * v27
			end
		else
			v25 = 1
		end

		if not figure.setBaseScale then
			v25 *= view2.size
		end

		figure:setScale(v25)
		figure:setTilt(v23)
		figure:setPosition(v12 + view2.facing * v20 * view2.radius * 0.55, v13 + v24)
		local v26 = #self.bossBoxes > 0 and self:behindBoss(v12, v13, view2.radius)
		figure:setDepth(((self.minionOld or v26) and 100000 or 904000) + math.floor(v13 / 4))
		local armor = view2.armor

		if armor and figure.setOverlay then
			local armorOn = view2.life < armor.below

			if armorOn ~= view2.armorOn then
				view2.armorOn = armorOn
				figure:setOverlay("bone", armorOn)
			end
		end

		local aura = view2.aura
		local v27 = view2.lord and 0.2 or 0
		local packFrenzy = not view2.abom and view2.mastery.packFrenzy

		if packFrenzy and (self.ghoulCount[view2.owner] or 0) > packFrenzy.count then
			v27 += 0.15
		end

		aura.Position = UDim2.fromScale(v12, v13 + view2.radius * 0.55)
		aura.ImageTransparency = 1 - (v27 + 0.42 + math.sin(p2 * 4 + view2.phase) * 0.1)

		if view2.lord then
			local fx = self.matchView.pixel and self.matchView.pixel.fx

			if fx and figure.heightAt then
				local v28 = v12 + view2.facing * 6 * self.pixelUnit * view2.size
				local v29 = v13 - figure:heightAt(0.62) + v24

				if view2.eyes or not (self.eyes < 24) then
					if view2.eyes then
						fx:move(view2.eyes, v28, v29)
					end
				else
					view2.eyes = fx:play("fx_ghoul_eyes", v28, v29, {
						loop = true,
						z = 6,
						flipped = view2.facing < 0,
						glow = "ghoulEyes",
						glowColor = color20,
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
			neon.glow.Position = UDim2.fromScale(v12, v13 - view2.radius * 0.8 + v24)
			neon.glow.ImageTransparency = neon.glowSpec.alpha + math.sin(p2 * 2 + view2.phase) * 0.08
		end

		local bar = view2.bar

		if not bar then
			continue
		end

		local v28

		if figure.top then
			v28 = figure:top() + 5
		else
			v28 = view2.radius * 2.05
		end

		local pixelUnit = self.pixelUnit

		if pixelUnit then
			bar.root.Position = UDim2.fromScale(
				math.round(v12 / pixelUnit) * pixelUnit,
				math.round((v13 - v28 + v24) / pixelUnit) * pixelUnit
			)
		else
			bar.root.Position = UDim2.fromScale(v12, v13 - v28 + v24)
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
	local v9 = data.owner == matchView.slot
	effects:dust(data.x, data.y + data.radius * 0.5, data.radius * 3.2, color5)
	effects:ring(data.x, data.y, data.radius * 2.8, color3)
	effects:gibs(data.x, data.y, v2, 10, 1.1)
	self:shakeAt(data.x, data.y, 8, v9)

	if v9 then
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
			local v9 = table.remove(corpses, 1)
			data.corpsePool:release(v9.visual)
		end

		local enemyType = Snapshot.enemyTypes[list[i + 3]]
		local v9 = enemyType and Enemies[enemyType]
		local visual = data.corpsePool:acquire()
		local item = list[i + 1]
		local item2 = list[i + 2]
		visual.root.Position = UDim2.fromScale(item, item2 + 4)
		visual.scale.Scale = math.clamp((not v9 and 20 or v9.radius) / 20, 0.8, 1.6)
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
	local v9 = 1 - p

	for _, bone in visual.bones do
		bone.BackgroundTransparency = v9
		bone.UIStroke.Transparency = v9
	end

	visual.skull.ImageTransparency = v9
end

function NecroViews:updateCorpses()
	local corpses = self.corpses

	if #corpses == 0 then
		self.raisable = 0
		return
	end

	local time = self.time
	local localPlayer = self.matchView.localPlayer
	local v9 = self:raiseDef()
	local corpseTime = v9.corpseTime
	local v10 = v9.radius * v9.radius
	local v11 = 1
	local count = 0

	while v11 <= #corpses do
		local corps = corpses[v11]
		local v12 = time - corps.at

		if corpseTime <= v12 then
			self.corpsePool:release(corps.visual)
			table.remove(corpses, v11)
		else
			v11 += 1
			local v13 = math.clamp(v12 / 0.25, 0, 1)
			local v14 = math.clamp((corpseTime - v12) / 1.5, 0, 1)

			local v15 = corps.x - localPlayer.x
			local v16 = corps.y - localPlayer.y
			local v17 = v15 * v15 + v16 * v16 <= v10
			local alpha = math.min(v13, v14) * (v17 and 1 or 0.5)

			if math.abs(alpha - corps.alpha) > 0.02 or alpha >= 1 and corps.alpha < 1 then
				corps.alpha = alpha
				setCorpseAlpha(corps.visual, alpha) -- inferred equivalent call
			end

			local v18 = not v17 and 0.3 or math.sin(time * 6 + corps.id) * 0.12 + 0.62

			corps.visual.glow.ImageTransparency = 1 - v18 * alpha

			if v17 then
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

function NecroViews:takeBoneSpot(p: number, p2: number, p3: number): boolean
	local boneSpots = self.boneSpots

	for i = #boneSpots, 1, -1 do
		local boneSpot = boneSpots[i]

		if p3 - boneSpot.at > 0.6 then
			table.remove(boneSpots, i)
		elseif math.abs(boneSpot.x - p) <= 6 and math.abs(boneSpot.y - p2) <= 6 then
			table.remove(boneSpots, i)
			return true
		end
	end

	return false
end

function NecroViews:raise(data)
	local bones = data.bones

	if bones then
		local effects = self.matchView.effects

		for i = 1, #bones - 1, 2 do
			local bone = bones[i]
			local bone2 = bones[i + 1]
			effects:summon(bone, bone2, 0)
			effects:gibs(bone, bone2, v3, 3, 0.6)
			local v9 = false

			for _, view in self.views do
				if
					not view.abom
					and not view.bone
					and view.rise > -0.18
					and math.abs(view.x - bone) <= 6
					and math.abs(view.y - bone2) <= 6
				then
					view.bone = true
					view.rise = 0.42
					v9 = true
					break
				end
			end

			if not v9 then
				table.insert(self.boneSpots, { x = bone, y = bone2, at = self.time })
			end
		end
	end

	local matchView = self.matchView
	local effects = matchView.effects
	local v9 = data.slot == matchView.slot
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
				color = color19,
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

		if v9 then
			matchView.hud:flashTint(color6, 0.45)
			matchView:shake(5)
			Haptics.play("boom", 0.45)
		end
	end
end

function NecroViews:summon(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v9 = data.slot == matchView.slot
	effects:pulse(data.x, data.y, 110, color2)
	effects:ring(data.x, data.y, 80, color3)
	effects:burst(data.x, data.y, 44, color2)
	effects:gibs(data.x, data.y, v3, 8, 1)
	Sounds.play("Abomination", self:volumeOf(data.slot, data.x, data.y))

	if v9 then
		matchView.hud:flashTint(color6, 0.4)
	end
end

function NecroViews:march(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v9 = data.slot == matchView.slot
	local wraiths = data.wraiths or {}
	local v10 = math.max(1, data.speed or 760)
	local set = {}

	for _, v11 in data.big or {} do
		set[v11] = true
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
		local v11 = math.sqrt((wraith3 - wraith) ^ 2 + (wraith4 - wraith2) ^ 2)
		table.insert(self.wraiths, {
			fromX = wraith,
			fromY = wraith2,
			toX = wraith3,
			toY = wraith4,
			launchAt = launchAt,
			arriveAt = launchAt + v11 / v10,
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

	local v11 = matchView:gearDefFor(data.slot, "DeathMarch") or Gear.DeathMarch
	effects:pulse(data.x, data.y, (v11.spread or 70) + 40, color2)
	Sounds.play("DeathMarch", self:volumeOf(data.slot, data.x, data.y))

	if v9 then
		matchView.hud:flashTint(color6, 0.55)
		matchView:shake(7)
		Haptics.play("boom", 0.6)
	end
end

function NecroViews:charm(data)
	local matchView = self.matchView
	local effects = matchView.effects
	local v9 = data.slot == matchView.slot
	local x = data.x
	local y = data.y
	local r = data.r or 140
	local delay = data.delay or 0.4
	local mindPlay = self:mindPlay("fx_mind_field_draw", x, y, {
		layer = "Marks",
		z = 2,
		span = delay,
		life = delay + 0.3
	})
	local mindPlay2 = self:mindPlay("fx_mind_gather", x, y, {
		z = 3,
		span = delay,
		life = delay + 0.3
	})
	local fx = mindPlay2 and self.matchView.pixel.fx

	if fx then
		fx:glowPulse(x, y, 70, color11, delay + 0.05)
	end

	if not mindPlay2 then
		effects:puff(x, y, 30, color7, 0.5)
		effects:soul(x, y - 8, 40)
		effects:soul(x - 18, y + 4, 26, 0.08)
		effects:soul(x + 18, y + 4, 26, 0.12)
	end

	local floor

	if not mindPlay then
		floor = matchView:floorRing(x, y, r, v4)
	end

	if floor or mindPlay or mindPlay2 then
		table.insert(self.charmRings, {
			floor = floor,
			field = mindPlay,
			ghost = mindPlay2,
			slot = data.slot,
			x = x,
			y = y,
			dropAt = self.time + delay + 1
		})
	end

	if not (floor or mindPlay) then
		effects:pulse(x, y, r, color7, delay)
	end

	Sounds.play("DeathMarch", self:volumeOf(data.slot, x, y) * 0.7, 0.85)

	if v9 then
		matchView.hud:flashTint(color6, 0.35)
	end
end

function NecroViews:charmed(data)
	local matchView = self.matchView
	local effects = matchView.effects

	if data.jump then
		return
	end

	if data.chain then
		self:chainPulse(data)
		return
	end

	local x = data.x
	local y = data.y
	local r = data.r or 140
	local v9 = false
	local v10 = false

	for i = #self.charmRings, 1, -1 do
		local charmRing = self.charmRings[i]

		if charmRing.slot == data.slot and math.abs(charmRing.x - x) < 2 and math.abs(charmRing.y - y) < 2 then
			charmRing.dropAt = math.min(charmRing.dropAt, self.time + 0.15)
			v9 = self:mindStop(charmRing.field)
			v10 = self:mindStop(charmRing.ghost)
			charmRing.field = nil
			charmRing.ghost = nil
			break
		end
	end

	local mindPlay = self:mindPlay("fx_mind_field_burst", x, y, { layer = "Marks", z = 3 })

	if mindPlay then
		self:mindPlay("fx_mind_field_fade", x, y, {
			layer = "Marks",
			z = 2,
			delay = mindPlay.length
		})
	elseif not v9 then
		effects:pulse(x, y, r, color7, 0.25)
	end

	if self:mindPlay("fx_mind_flash", x, y, { z = 3 }) then
		matchView.pixel.fx:glowPulse(x, y, 330, color11, 0.35)
	else
		effects:burst(x, y, 36, color7)
	end

	if self:mindPlay("fx_mind_wave", x, y, { z = 4 }) then
		matchView.pixel.fx:glowPulse(x, y, 520, color11, 0.4)
	else
		effects:ring(x, y, r, color8)
	end

	local mindPlay2 = self:mindPlay("fx_mind_ghost_flare", x, y, { z = 5 })
	self:mindHits(x, y, r)

	if self:mindArt("fx_mind_shard_1") then
		self:mindShards(x, y, r)
	elseif not (v10 or mindPlay2) then
		for _ = 1, 3 do
			local v11 = math.random() * 3.141592653589793 * 2
			effects:soul(x + math.cos(v11) * r * 0.5, y + math.sin(v11) * r * 0.35, 22, math.random() * 0.15)
		end
	end

	Sounds.play("WraithBurst", self:volumeOf(data.slot, x, y), 0.8)

	if data.slot == matchView.slot then
		Haptics.play("boom", 0.5)
	end
end

function NecroViews:chainPulse(data)
	local matchView = self.matchView
	local x = data.x
	local y = data.y
	local r = data.r or 70

	if not self:mindPlay("fx_charm_pulse_s", x, y, { z = 4 }) then
		local floorRing = matchView:floorRing(x, y, r, v4)

		if floorRing then
			table.insert(self.charmRings, {
				floor = floorRing,
				slot = data.slot,
				x = x,
				y = y,
				dropAt = self.time + 0.3
			})
		else
			matchView.effects:ring(x, y, r, color8)
		end
	end

	if self.time >= (self.chainSoundAt or 0) then
		self.chainSoundAt = self.time + 0.12
		Sounds.play("WraithBurst", self:volumeOf(data.slot, x, y) * 0.45, 1.25)
	end
end

function NecroViews:charmSnap(p: number)
	self:dropMark(p)
	local view = self.matchView.enemies.views[p]

	if view and view.onScreen and not self:mindPlay("fx_mind_snap", view.x, view.y - view.radius, {
		z = 4
	}) then
		self.matchView.effects:puff(view.x, view.y - view.radius, 14, color8, 0.3)
	end
end

function NecroViews:charmClaws(list, list2)
	local effects = self.matchView.effects

	if list2 then
		local count = 0

		for i = 1, #list2 - 1, 2 do
			if count >= 6 then
				break
			end

			count += 1
			local item = list2[i]
			local item2 = list2[i + 1]
			local v9 = math.random() < 0.5 and -1 or 1

			if not self:mindPlay("fx_mind_claw", item, item2 - 14, {
				z = 4,
				flipped = v9 < 0
			}) then
				effects:claw(item, item2 - 14, v9, color7)
			end

			effects:dust(item, item2, 34, color5)
			effects:ring(item, item2, 60, color3)
		end

		if count > 0 and self.time >= (self.smashSoundAt or 0) then
			self.smashSoundAt = self.time + 0.3
			Sounds.play("AbomSmash", 0.35, 1.15)
		end
	end

	local count = 0

	for i = 1, #list - 1, 2 do
		if count >= 12 then
			break
		end

		count += 1
		local v9 = math.random() < 0.5 and -1 or 1

		if self:mindPlay("fx_mind_claw", list[i], list[i + 1] - 14, {
			z = 4,
			flipped = v9 < 0
		}) then
			continue
		end

		effects:claw(list[i], list[i + 1] - 14, v9, color7)
	end
end

function NecroViews:updateCharmRings(p: number)
	local charmRings = self.charmRings

	for i = #charmRings, 1, -1 do
		local charmRing = charmRings[i]

		if not (charmRing.dropAt <= p) then
			continue
		end

		if charmRing.floor then
			self.matchView:dropFloorRing(charmRing.floor)
		end

		self:mindStop(charmRing.field)
		self:mindStop(charmRing.ghost)
		table.remove(charmRings, i)
	end
end

function NecroViews:mindArt(p: string)
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local selected = fx and fx.sprites:get(p)

	if selected then
		return fx, selected
	end

	return nil
end

function NecroViews:mindPlay(p: string, p2: number, p3: number, options)
	local mindArt, v9 = self:mindArt(p)

	if not mindArt then
		return nil
	end

	local v10 = options or {}
	local count = #v9.frames

	if v10.span and v10.span > 0 then
		v10.fps = count / v10.span
	end

	local entry = mindArt:play(p, p2, p3, v10)

	if entry then
		return {
			entry = entry,
			serial = entry.serial,
			length = count / entry.fps
		}
	end

	return nil
end

function NecroViews:mindStop(p): boolean
	if not p then
		return false
	end

	local entry = p.entry
	local fx = entry.serial == p.serial and not entry.released and self.matchView.pixel and self.matchView.pixel.fx

	if fx then
		fx:stop(entry)
	end

	return true
end

function NecroViews:dropMark(p: number)
	local charmMark = self.charmMarks[p]

	if charmMark then
		self:mindStop(charmMark)
		self.charmMarks[p] = nil
		self.charmMarkCount -= 1
	end
end

function NecroViews:updateMarks(p: number)
	local enemies = self.matchView.enemies
	local charmed = enemies.charmed

	for k in self.charmMarks do
		local view = enemies.views[k]
		local v9 = charmed[k]

		if not (view and view.onScreen and v9 and p < v9) then
			self:dropMark(k)
		end
	end

	if not next(charmed) then
		return
	end

	for k, v9 in charmed do
		if v9 <= p then
			charmed[k] = nil
		end
	end

	local mindArt = self:mindArt("fx_mind_mark")

	if not mindArt then
		return
	end

	local unit = self.matchView.pixel.unit
	local v9 = LowEnd.pick(40, 20, 8)

	for k in charmed do
		local view = enemies.views[k]

		if not (view and view.onScreen) then
			continue
		end

		local figure = view.figure
		local v10

		if figure and figure.heightAt then
			v10 = figure:heightAt(1)
		else
			v10 = view.radius * 2
		end

		local x = view.x
		local v11 = view.y - v10 - 3 * unit
		local charmMark = self.charmMarks[k]

		if charmMark then
			mindArt:move(charmMark.entry, x, v11)
		elseif self.charmMarkCount < v9 then
			local mindPlay = self:mindPlay("fx_mind_mark", x, v11, { loop = true, z = 5 })

			if mindPlay then
				self.charmMarks[k] = mindPlay
				self.charmMarkCount += 1
			end
		end
	end
end

function NecroViews:mindHits(p: number, p2: number, p3: number)
	if not self:mindArt("fx_mind_hit") then
		return
	end

	local v9 = LowEnd.pick(v7[1], v7[2], v7[3])
	local v10 = p3 * p3
	local count = 0

	for _, view in self.matchView.enemies.views do
		if v9 <= count then
			break
		end

		if not view.onScreen then
			continue
		end

		local v11 = view.x - p
		local v12 = view.y - p2

		if not (v11 * v11 + v12 * v12 <= v10) then
			continue
		end

		local figure = view.figure
		local v13

		if figure and figure.heightAt then
			v13 = figure:heightAt(0.5)
		else
			v13 = view.radius
		end

		if not self:mindPlay("fx_mind_hit", view.x, view.y - v13, {
			z = 4,
			delay = math.random() * 0.06
		}) then
			continue
		end

		count += 1
	end
end

function NecroViews:mindShards(p: number, p2: number, p3: number)
	if not self:mindArt("fx_mind_shard_1") then
		return
	end

	local v9 = LowEnd.pick(v6[1], v6[2], v6[3])
	local v10 = p3 / self.matchView.pixel.unit
	local time = self.time

	for i = 1, v9 do
		table.insert(self.shards, {
			x = p,
			y = p2,
			born = time,
			angle = (i - 1) / v9 * 3.141592653589793 * 2 + math.rad(math.random() * 20 - 10),
			bend = (math.random() * 2 - 1) * 0.2,
			reach = v10 - (8 + math.random() * 12),
			speed = 0.85 + math.random() * 0.3,
			phase = math.random() * 3.141592653589793 * 2,
			slots = nil
		})
	end
end

local function shardAt(shard, p: number, unit: number)
	local v9 = math.max(0, p) * shard.speed
	local v10 = 6 + (shard.reach - 14) * (1 - math.exp(-v9 / 0.11)) + 16 * v9
	local v11 = shard.angle + shard.bend * math.min(1, p / 0.4)
	local v12 = math.round((math.sin(p * 26 + shard.phase)))
	local v13 = math.cos(v11)
	local v14 = math.sin(v11)
	local v15 = (v13 * v10 - v14 * v12) * unit
	local v16 = (v14 * v10 + v13 * v12) * unit
	return shard.x + v15, shard.y + v16, v11
end

local function shardDirection(p: number, p2: number) -- 1 equivalent call inferred from this helper
	return math.round(math.atan2(p2, p) % 6.283185307179586 / 0.39269908169872414) % 16 + 1
end

local function shardFrame(p, p2: number)
	if p2 >= 1 then
		return nil
	end

	local v9 = 1

	for k, v10 in p.fadeSteps or { 0 } do
		if v10 <= p2 then
			v9 = k
		end
	end

	return v9
end

function NecroViews:shardSlotsTake()
	local v9 = table.remove(self.shardSlots)

	if v9 then
		return v9
	end

	local sprites = self.matchView.pixel.fx.sprites
	local effects = self.matchView.view.layers.Effects
	local result = {}

	for i = 1, #v8 + 1 do
		local holder = sprites:holder(effects, 6 - i)
		result[i] = { holder = holder, slot = sprites.slot(holder, 1) }
	end

	return result
end

function NecroViews:shardSlotsGive(items)
	local sprites = self.matchView.pixel.fx.sprites

	for _, item in items do
		sprites:apply(item.slot, nil, 1)
		Pool.hide(item.holder)
	end

	table.insert(self.shardSlots, items)
end

function NecroViews:updateShards(p: number)
	local pixel = self.matchView.pixel
	local fx = pixel and pixel.fx

	if fx then
		local sprites = fx.sprites
		local unit = pixel.unit
		local v9 = LowEnd.low() and 0 or #v8

		for i = #self.shards, 1, -1 do
			local shard = self.shards[i]
			local v10 = p - shard.born

			if v10 >= 0.78 or v10 < 0 then
				if shard.slots then
					self:shardSlotsGive(shard.slots)
				end

				table.remove(self.shards, i)
			else
				shard.slots = shard.slots or self:shardSlotsTake()
				local v11 = math.clamp((v10 - 0.3) / 0.48000000000000004, 0, 1)

				for j = 1, #v8 + 1 do
					local slot = shard.slots[j]
					local v12 = j == 1 and 0 or v8[j - 1][1]
					local v13 = j == 1 and 0 or v8[j - 1][2]
					local v14 = v10 - v12
					local v15, v16

					if j == 1 or j - 1 <= v9 and v14 > 0 then
						local v17, v18 = shardAt(shard, v14, unit)
						local v19, v20 = shardAt(shard, v14 - 0.01, unit)
						v15 = sprites:get("fx_mind_shard_" .. shardDirection(v17 - v19, v18 - v20)) -- inferred equivalent call

						if v15 then
							local v21 = v11 + v13

							if v21 >= 1 then
								v16 = v15
								v15 = nil
							else
								v16 = v15
								local v22 = 1

								for k, v23 in v15.fadeSteps or { 0 } do
									if v23 <= v21 then
										v22 = k
									end
								end

								v15 = v22
							end
						else
							v16 = v15
						end

						if v15 then
							local udim2 = UDim2.fromScale(sprites:snap(v17), sprites:snap(v18))

							if slot.holder.Position ~= udim2 then
								Pool.show(slot.holder, udim2)
							end
						end
					end

					if v15 then
						sprites:apply(slot.slot, v16, v15, false, 1)
					else
						sprites:apply(slot.slot, nil, 1)
					end
				end
			end
		end
	else
		for _, shard in self.shards do
			if shard.slots then
				self:shardSlotsGive(shard.slots)
			end
		end

		table.clear(self.shards)
	end
end

function NecroViews.endWraithNear(p, p2: number, p3: number, p4: number)
	local v9 = p4 * p4
	local v10 = nil

	for k, wraith in p.wraiths do
		if not wraith.visual then
			continue
		end

		local v11 = wraith.x - p2
		local v12 = wraith.y - p3
		local v13 = v11 * v11 + v12 * v12

		if not (v13 <= v9) then
			continue
		end

		v10 = k
		v9 = v13
	end

	if v10 then
		local v11 = table.remove(p.wraiths, v10)
		v11.pool:release(v11.visual)
	end
end

function NecroViews.wraithBack(p, p2)
	local wraiths = p2.wraiths or {}
	local v9 = math.max(1, p2.speed or 760)

	for i = 1, #wraiths - 3, 4 do
		if #p.wraiths >= 64 then
			break
		end

		local wraith = wraiths[i]
		local wraith2 = wraiths[i + 1]
		local wraith3 = wraiths[i + 2]
		local wraith4 = wraiths[i + 3]
		local v10 = math.sqrt((wraith3 - wraith) ^ 2 + (wraith4 - wraith2) ^ 2)
		table.insert(p.wraiths, {
			fromX = wraith,
			fromY = wraith2,
			toX = wraith3,
			toY = wraith4,
			launchAt = p.time,
			arriveAt = p.time + v10 / v9,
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

function NecroViews.abomSlam(data, data2)
	local view = data.views[data2.id]
	local slamming = {
		id = data2.id,
		x = data2.x,
		y = data2.y,
		r = data2.r,
		startAt = data.time,
		boomAt = data.time + (view and view.tree.slamWindup or 0.5)
	}

	if view and view.onScreen then
		slamming.floor = data.matchView:floorRing(data2.x, data2.y, data2.r, v5)
		local figure = view.figure

		if figure.holdAttackFrame then
			figure:holdAttackFrame(2)
		end

		view.slamming = slamming
	end

	table.insert(data.slams, slamming)
end

function NecroViews:slamHits(data, flag: boolean)
	local enemies = self.matchView.enemies
	local fx = self.matchView.pixel and self.matchView.pixel.fx
	local v9 = data.r * data.r
	local count = 0
	local count2 = 0

	for k, view in enemies.views do
		if count >= 24 then
			break
		end

		local v10 = view.x - data.x
		local v11 = view.y - data.y

		if not (v10 * v10 + v11 * v11 <= v9) or (view.def.boss or view.def.anchored or enemies:isCharmed(k)) then
			continue
		end

		view.dizzyUntil = enemies.time + 0.8

		if not view.onScreen then
			continue
		end

		count += 1
		enemies:petHit(k, data.x, data.y, flag)

		if not (fx and count2 < 10) then
			continue
		end

		count2 += 1
		fx:play("fx_bonecrack", view.x, view.y - view.radius * 0.8, { z = 5 })
	end
end

function NecroViews:slamBoom(state, state2)
	local matchView = self.matchView
	local effects = matchView.effects
	local x = state2.x
	local y = state2.y
	local r = state2.r
	local v9 = state.owner == matchView.slot
	local figure = state.figure

	if figure.stopClip then
		figure:stopClip()
	end

	if figure.holdAttackFrame and figure:holdAttackFrame(4) then
		state2.downUntil = self.time + 0.2
	end

	state.flash = 0.05
	local fx = matchView.pixel and matchView.pixel.fx

	if fx and fx:play("fx_slam_crack", x, y, {
		layer = "Aura",
		z = 2,
		life = 0.9,
		fade = 0.4,
		scale = 2,
		color = color10
	}) then
		fx:play("fx_sporepod_dust", x, y, {
			z = 3,
			scale = 3,
			fps = 300 / 29,
			color = color9
		})
	else
		effects:dust(x, y, r * 0.9, color5)
		effects:gibs(x, y, v3, 10, 1.1)
	end

	effects:shape(effects.ringPool, x, y, Vector2.new(r * 0.3, r * 0.3), Vector2.new(r * 2, r * 2), {
		color = color2,
		duration = 0.16,
		ring = true,
		transparency = 0.1
	})

	self:slamHits(state2, v9)

	if self.time >= (self.slamSoundAt or 0) then
		self.slamSoundAt = self.time + 0.3
		local volume = self:volumeOf(state.owner, x, y)
		Sounds.play("AbomSmash", volume * 1.2, 0.85)
		Sounds.play("Shockwave", volume * 0.5, 0.7)
	end

	if v9 then
		Haptics.play("stomp", 0.3)
	end
end

function NecroViews:slamGlow(p, p2: number?)
	local figure = p.figure

	if not figure.setOverlay then
		return
	end

	local v9 = p.mastery.behemoth ~= nil

	if p2 == nil then
		figure:setOverlay("glow", v9)

		if v9 and figure.setOverlayAlpha then
			figure:setOverlayAlpha("glow", 1)
		end
	else
		figure:setOverlay("glow", true)

		if figure.setOverlayAlpha then
			figure:setOverlayAlpha("glow", p2)
		end
	end
end

function NecroViews:updateSlams(p: number)
	local slams = self.slams

	for i = #slams, 1, -1 do
		local slam = slams[i]
		local view = self.views[slam.id]
		local v9

		if view == nil then
			v9 = false
		else
			v9 = view.slamming == slam
		end

		if v9 and not slam.boomed then
			if slam.boomAt <= p then
				slam.boomed = true

				if slam.floor then
					self.matchView:dropFloorRing(slam.floor)
					slam.floor = nil
				end

				if view.onScreen then
					self:slamBoom(view, slam)
				end
			else
				local v10 = p - slam.startAt

				if v10 >= 0.06 then
					if not slam.raised then
						slam.raised = true
						local figure = view.figure

						if not (figure.playClip and figure:playClip("raise", true)) and figure.holdAttackFrame then
							figure:holdAttackFrame(2)
						end
					end

					local v11 = v10 - 0.06
					self:slamGlow(view, math.min(1, v11 / 0.3) * (math.sin(31.41592653589793 * v11) * 0.45 + 0.55))
				end
			end
		end

		if v9 and slam.boomed then
			local v10 = (slam.downUntil or slam.boomAt) - p

			if v10 > 0 then
				self:slamGlow(view, v10 / 0.2)
			else
				if view.figure.releaseHold then
					view.figure:releaseHold()
				end

				self:slamGlow(view, nil)
				view.slamming = nil
			end
		end

		if not (not v9 or view.slamming == nil) then
			continue
		end

		if slam.floor then
			self.matchView:dropFloorRing(slam.floor)
		end

		if view and view.slamming == slam then
			view.slamming = nil
		end

		table.remove(slams, i)
	end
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

	local v9 = math.max(1, count / 8) * 0.035
	local v10 = 1

	while v10 <= #wraiths do
		local wraith = wraiths[v10]

		if p < wraith.launchAt then
			v10 += 1
		else
			local v11 = (p - wraith.launchAt) / math.max(0.05, wraith.arriveAt - wraith.launchAt)

			if v11 >= 1 then
				if wraith.visual then
					wraith.pool:release(wraith.visual)
				end

				table.remove(wraiths, v10)
			else
				v10 += 1
				local v12 = wraith.toX - wraith.fromX
				local v13 = wraith.toY - wraith.fromY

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

					local v14 = v12 < 0
					local rect = skullShell.rect
					local v15

					if v14 then
						v15 = rect[1] + rect[3]
					else
						v15 = rect[1]
					end

					visual.ImageRectOffset = Vector2.new(v15, rect[2])
					local v16

					if v14 then
						v16 = -rect[3]
					else
						v16 = rect[3]
					end

					visual.ImageRectSize = Vector2.new(v16, rect[4])
					wraith.angle = math.deg((math.atan2(v13, v12))) - (v14 and 180 or 0)
					wraith.visual = visual

					if not wraith.faint and self.puffs < 5 then
						self.puffs += 1
						effects:puff(wraith.fromX, wraith.fromY, 16, color21, 0.35)
					end
				end

				local v14 = math.max(0.001, (math.sqrt(v12 * v12 + v13 * v13)))
				local v15 = math.sin(v11 * 3.141592653589793 * 3 + wraith.phase) * 5 * math.sin(v11 * 3.141592653589793)
				local v16 = wraith.fromX + v12 * v11 - v13 / v14 * v15
				local v17 = wraith.fromY + v13 * v11 + v12 / v14 * v15
				wraith.x = v16
				wraith.y = v17
				local visual = wraith.visual
				visual.Position = UDim2.fromScale(v16, v17)
				visual.Rotation = wraith.angle

				if wraith.smokeAt <= p and self.puffs < 5 then
					wraith.smokeAt = p + v9
					self.puffs += 1
					effects:puff(v16 - v12 / v14 * 42 * 0.35, v17 - v13 / v14 * 42 * 0.35, 9, color21, 0.32)
				end
			end
		end
	end
end

function NecroViews:shiftFrozen(p: number, p2: number)
	local matchView = self.matchView
	local worldFreezeUntil = matchView.worldFreezeUntil

	if not worldFreezeUntil then
		return
	end

	local v9 = math.min(p2, worldFreezeUntil) - math.max(p, matchView.worldFreezeFrom or 0)

	if v9 <= 0 then
		return
	end

	for _, charmRing in self.charmRings do
		if p2 < charmRing.dropAt then
			charmRing.dropAt += v9
		end
	end

	local charmed = matchView.enemies.charmed

	for k, v10 in charmed do
		if p2 < v10 then
			charmed[k] = v10 + v9
		end
	end
end

function NecroViews:update(p: number, time: number)
	local time2 = self.time or time
	self.time = time
	self:shiftFrozen(time2, time)
	self.minionOld = isStudio and workspace:GetAttribute("MinionLayerOff") == true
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

	if #self.charmRings > 0 then
		self:updateCharmRings(time)
	end

	if #self.slams > 0 then
		self:updateSlams(time)
	end

	self:updateMarks(time)

	if #self.shards > 0 then
		self:updateShards(time)
	end
end

return NecroViews