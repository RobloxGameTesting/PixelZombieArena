local Sprites = require(script.Parent.Parent.Pixel.Sprites)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Pool = require(script.Parent.Parent.Util.Pool)

local color = Color3.fromRGB(255, 120, 160)

local color2 = Color3.fromRGB(236, 240, 248)

local color3 = Color3.fromRGB(62, 64, 80)
local color4 = Color3.fromRGB(166, 172, 190)

local v = { size = Vector2.new(7, 7), color = Color3.fromRGB(214, 220, 234), rotation = 45 }
local v2 = { size = Vector2.new(14, 3), color = Color3.fromRGB(70, 74, 90) }
local v3 = { shuriken = "fx_proj_star", kunai = "fx_proj_kunai", nail = "fx_proj_nail" }

local DojoViews = {}
DojoViews.__index = DojoViews

function DojoViews.new(matchView)
	local object = setmetatable({}, DojoViews)
	object.matchView = matchView
	object.stuck = {}
	object.kunai = {}
	object.popAt = -1e999
	object.popChain = 0
	object.links = {}
	local layers = matchView.view.layers
	object.shapePools = {}
	object.linkPool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(4, 4),
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = layers.Projectiles
		})
	end)

	return object
end

function DojoViews:visual(p: string, p2: number, p3: string)
	local matchView = self.matchView
	local pixel = matchView.pixel
	local v4 = v3[p]
	local v5

	if pixel and pixel.fx and v4 then
		v5 = pixel.sprites:get(v4)
	end

	if v5 then
		local sprites = pixel.sprites
		local poolFor = pixel.fx:poolFor(p3, `dojo{p3}`)
		local v6 = poolFor:acquire()
		v6.holder.ZIndex = 1
		v6.holder.Rotation = 0

		local v7 = not ((v5.directions or #v5.frames) >= 16) and 1 or math.round(math.deg(p2) / 22.5) % 16 + 1

		v6.slot.label.ImageColor3 = Color3.new(1, 1, 1)
		v6.slot.label.ImageTransparency = 0
		Sprites.reset(v6.slot)
		sprites:apply(v6.slot, v5, v7)
		return {
			set = function(p4: number, p5: number)
				v6.holder.Position = UDim2.fromScale(sprites:snap(p4), sprites:snap(p5))
			end,
			alpha = function(imageTransparency: number)
				v6.slot.label.ImageTransparency = imageTransparency
			end,
			release = function()
				poolFor:release(v6)
			end
		}
	else
		local v6

		if p == "kunai" or p == "nail" then
			v6 = v2
		else
			v6 = v
		end

		local formatted = `{p}{p3}`
		local v7 = self.shapePools[formatted]

		if not v7 then
			local layer = matchView.view.layers[p3]
			v7 = Pool.new(function()
				return Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(v6.size.X, v6.size.Y),
					BackgroundColor3 = v6.color,
					BorderSizePixel = 0,
					Parent = layer
				}, { Create("UIStroke", { Color = Color3.fromRGB(24, 20, 37), Thickness = 1 }) })
			end)

			self.shapePools[formatted] = v7
		end

		local v8 = v7:acquire()
		v8.Rotation = v6.rotation or math.deg(p2)
		v8.BackgroundTransparency = 0
		return {
			set = function(p4: number, p5: number)
				v8.Position = UDim2.fromScale(p4, p5)
			end,
			alpha = function(p4: number)
				v8.BackgroundTransparency = p4
				v8.UIStroke.Transparency = p4
			end,
			release = function()
				v7:release(v8)
			end
		}
	end
end

function DojoViews:stick(p: number, p2: number, p3: number, p4: string, flag: boolean)
	if #self.stuck >= 40 then
		table.remove(self.stuck, 1).visual.release()
	end

	local visual = self:visual(p4, p3, flag and "Aura" or "Projectiles")
	visual.set(p, p2)
	table.insert(self.stuck, { visual = visual, age = 0, shown = 0 })
end

function DojoViews:kunaiHit(enemy, p: number, p2: number, p3: number, data)
	if #self.kunai >= 48 then
		self:pop(table.remove(self.kunai, 1))
	end

	local visual = self:visual(data.projectile.icon, p3, "Projectiles")
	visual.set(p, p2)
	table.insert(self.kunai, {
		visual = visual,
		enemy = enemy,
		offsetX = p - enemy.x,
		offsetY = p2 - enemy.y,
		x = p,
		y = p2,
		groundY = enemy.y,
		at = self.matchView.time + data.popDelay,
		radius = data.popRadius,
		shown = 0
	})
end

function DojoViews:pop(data)
	data.visual.release()
	local matchView = self.matchView
	local effects = matchView.effects
	local x = data.x
	local groundY = data.groundY
	local pixel = matchView.pixel
	local blasts = pixel and pixel.fx and pixel.fx.blasts
	local v4

	if pixel and pixel.fx then
		v4 = pixel.fx:play("fx_kunai_pop", x, groundY, { scale = 3 }) ~= nil
	else
		v4 = false
	end

	if not v4 and blasts then
		local v5, scale = blasts:pick({ "fx_boom_plasma" }, data.radius * 0.8)

		if v5 == nil then
			v4 = false
		else
			v4 = pixel.fx:play(v5, x, groundY, { scale = scale }) ~= nil
		end
	end

	if not v4 then
		effects:burst(x, groundY, data.radius * 0.5, color)
		effects:ring(x, groundY, data.radius * 0.9, color)
	end

	effects:sparks(x, groundY - 10, -1.5707963267948966, color, 3)
	local time = matchView.time
	self.popChain = not (time - self.popAt <= 0.12) and 0 or math.min(self.popChain + 1, 6)
	self.popAt = time
	Sounds.play("KunaiPop", matchView:volumeAt(x, groundY), 1 + self.popChain * 0.05)
end

function DojoViews.whirl(p, p2: number, p3: number, p4: number, p5: number)
	local effects = p.matchView.effects
	effects:ring(p2, p3, p4 * 0.9, color2)

	for i = 0, 3 do
		effects:sparks(p2, p3, p5 + i * 3.141592653589793 / 2, color2, 1)
	end

	Sounds.play("ChainSickle", p.matchView:volumeAt(p2, p3) * 0.45, 1.3)
end

local function fadeOf(age: number, p: number) -- 1 equivalent call inferred from this helper
	local v4 = (age - (p - 0.3)) / 0.3

	if v4 > 0 then
		return math.round(math.min(v4, 1) * 4) / 4
	end

	return 0
end

function DojoViews:updateChains()
	local matchView = self.matchView
	local view = matchView.view
	local visibleSize, v4 = view:getVisibleSize()
	local cameraX = view.cameraX
	local cameraY = view.cameraY
	local v5 = visibleSize / 2 + 80
	local v6 = v4 / 2 + 80
	local pixel = matchView.pixel
	local count = 0

	for _, item in matchView.bullets.list do
		local owner = item.owner or item.chainOwner

		if not owner or count >= 72 then
			continue
		end

		local view2 = matchView.players:getView(owner)

		if not (view2 and view2.ready) then
			continue
		end

		local character = view2.character
		local v7, v8

		if character and character.muzzleWorld then
			v7, v8 = character:muzzleWorld()
		end

		if not v7 then
			v7 = view2.x
			v8 = view2.y - item.lift
		end

		local x = item.x
		local y = item.y
		local midpoint = (v7 + x) / 2
		local midpoint2 = (v8 + y) / 2

		if v5 < math.abs(midpoint - cameraX) or v6 < math.abs(midpoint2 - cameraY) then
			continue
		end

		local v9 = x - v7
		local v10 = y - v8
		local v11 = math.min(math.floor(math.sqrt(v9 * v9 + v10 * v10) / 14), 72 - count)

		for i = 1, v11 do
			count += 1
			local v12 = self.links[count]

			if not v12 then
				v12 = self.linkPool:acquire()
				self.links[count] = v12
			end

			local v13 = i / (v11 + 1)
			local v14 = v7 + v9 * v13
			local v15 = v8 + v10 * v13

			if pixel then
				v14 = pixel.sprites:snap(v14)
				v15 = pixel.sprites:snap(v15)
			end

			v12.Position = UDim2.fromScale(v14, v15)
			local backgroundColor

			if i % 2 == 0 then
				backgroundColor = color4
			else
				backgroundColor = color3
			end

			v12.BackgroundColor3 = backgroundColor
		end
	end

	for i = #self.links, count + 1, -1 do
		self.linkPool:release(self.links[i])
		self.links[i] = nil
	end
end

function DojoViews:update(p: number)
	local stuck = self.stuck

	for i = #stuck, 1, -1 do
		local v4 = stuck[i]
		v4.age += p

		if v4.age >= 1 then
			v4.visual.release()
			table.remove(stuck, i)
		else
			local shown = fadeOf(v4.age, 1) -- inferred equivalent call

			if shown ~= v4.shown then
				v4.shown = shown
				v4.visual.alpha(shown)
			end
		end
	end

	local kunai = self.kunai

	if #kunai > 0 then
		local time = self.matchView.time
		local views = self.matchView.enemies.views
		local v4 = 1

		while v4 <= #kunai do
			local v5 = kunai[v4]
			local enemy = v5.enemy

			if views[enemy.id] == enemy then
				local v6 = enemy.x + v5.offsetX
				local v7 = enemy.y + v5.offsetY
				v5.x = v6
				v5.y = v7
				v5.groundY = enemy.y
				v5.visual.set(v5.x, v5.y)
			end

			if v5.at <= time then
				table.remove(kunai, v4)
				self:pop(v5)
			else
				local v6 = v5.at - time
				local shown = v6 <= 0.22 and math.floor(v6 / 0.06) % 2 == 0 and 0.6 or 0

				if shown ~= v5.shown then
					v5.shown = shown
					v5.visual.alpha(shown)
				end

				v4 += 1
			end
		end
	end

	if #self.links > 0 or self.matchView.bullets.returning > 0 then
		self:updateChains()
	end
end

return DojoViews