local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require(ReplicatedStorage.Shared.Defs.Shop)
local Fx = require(script.Parent.Parent.Fx)
local Haptics = require(script.Parent.Parent.Haptics)
local Shapes = require(script.Parent.Parent.Shapes)
local Pool = require(script.Parent.Parent.Util.Pool)
local Sounds = require(script.Parent.Parent.Sounds)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Style = require(script.Parent.Parent.UI.Style)

local color = Color3.fromRGB(196, 186, 168)
local color2 = Color3.fromRGB(150, 255, 150)

local v = {
	heal = { icon = "health", color = Color3.fromRGB(110, 235, 120) },
	diamonds = { icon = "diamondCrate", color = Style.color.diamond },
	battery = { icon = "overclock", color = Color3.fromRGB(255, 210, 70) }
}

local color3 = Color3.fromRGB(255, 225, 110)

local DropViews = {}
DropViews.__index = DropViews

function DropViews.new(matchView)
	local object = setmetatable({}, DropViews)
	object.matchView = matchView
	object.view = matchView.view
	object.list = {}

	object.arrowLayer = Create("Frame", {
		Name = "DropArrows",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = matchView.view.gameGui
	})

	return object
end

function DropViews:spawn(data, p: number)
	if self.list[data.id] then
		return
	end

	local v2 = v[data.kind] or v.diamonds
	local layers = self.view.layers
	local x = data.x
	local y = data.y
	local v3 = {
		id = data.id,
		kind = data.kind,
		x = x,
		y = y,
		amount = data.amount,
		color = v2.color,
		landAt = p + (data.fall or 0),
		goneAt = p + (data.fall or 0) + (data.life or Shop.supply.life),
		landed = (data.fall or 0) <= 0,
		fall = math.max(data.fall or Shop.supply.fallTime, 0.01)
	}

	if data.pet then
		v3.petPack = true
		local petSkillViews = self.matchView.petSkillViews

		if petSkillViews then
			local petAt, fromY = petSkillViews:petAt(data.pet, x, y)
			v3.carry = { fromX = petAt, fromY = fromY, hold = 0 }
			local playerView = petSkillViews:playerView(data.pet)
			local pet = playerView and playerView.pet
			local hold = math.min(0.35, v3.fall * 0.5)

			if pet and pet.act and pet:act("carry", hold, x < petAt and -1 or 1) then
				v3.carry.hold = hold
			end
		end
	end

	if self.matchView.pixel then
		v3.shadow = PixelUi.flatGlow(PixelUi.worldUnit(), {
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromOffset(40, 14),
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = 0.65,
			Parent = layers.Marks
		})

		v3.pixelShadow = true
	else
		v3.shadow = Fx.shadow(layers.Marks, x, y, 40, 14, { round = true, alpha = 0.35 })
	end

	if self.matchView.pixel then
		local worldUnit = PixelUi.worldUnit()
		v3.glow = PixelUi.flatGlow(worldUnit, {
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromOffset(120, 66),
			ImageColor3 = v2.color,
			ImageTransparency = 0.6799999999999999,
			ZIndex = 1,
			Parent = layers.Enemies
		})

		v3.beam = PixelUi.flatGlow(worldUnit, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(x, y - 6),
			Size = UDim2.fromOffset(18, 170),
			ImageColor3 = v2.color,
			ImageTransparency = 0.7,
			ZIndex = 2,
			Parent = layers.Enemies
		}, true)
	else
		v3.glow = Fx.glow(layers.Enemies, x, y, 120, 66, v2.color, 0.32, 1)
		v3.beam = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(x, y - 6),
			Size = UDim2.fromOffset(34, 170),
			BackgroundTransparency = 1,
			Image = Fx.GLOW,
			ImageColor3 = v2.color,
			ImageTransparency = 0.7,
			ZIndex = 2,
			Parent = layers.Enemies
		})
	end

	local icon = Kit.icon
	local icon2 = v2.icon
	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(46, 46),
		ZIndex = not v3.landed and 50 or Shapes.depth(y),
		Parent = 0
	}
	local parent = if v3.landed then layers.Players else layers.Effects
	v4.Parent = parent
	v3.icon = icon(icon2, v4)

	v3.arrow = self:createArrow(v2)

	if not v3.landed then
		v3.glow.Visible = false
		v3.beam.Visible = false
	end

	self.list[data.id] = v3
	self:draw(v3, p)
end

function DropViews:createArrow(p)
	local v2 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = Color3.fromRGB(20, 24, 32),
		BackgroundTransparency = 0.25,
		Visible = false,
		Parent = self.arrowLayer
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		Create("UIStroke", { Color = p.color, Thickness = 2, Transparency = 0.1 })
	})

	if PixelUi.on() then
		v2.BackgroundTransparency = 1
		v2:FindFirstChildOfClass("UICorner"):Destroy()
		v2:FindFirstChildOfClass("UIStroke"):Destroy()

		PixelUi.image("ui_circle", {
			Name = "PixelDisc",
			Size = UDim2.fromScale(1, 1),
			ImageTransparency = 0.25,
			ZIndex = 0,
			Parent = v2
		})
	end

	local scale = Create("UIScale", { Parent = v2 })
	Kit.icon(p.icon, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
		Parent = v2
	})

	local v3 = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = v2
	})

	Kit.icon("play", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(30.360000000000003, 0),
		Size = UDim2.fromOffset(19.32, 19.32),
		ImageColor3 = p.color,
		Parent = v3
	})

	return { root = v2, scale = scale, pivot = v3 }
end

function DropViews.taken(p, data)
	local item = p.list[data.id]

	if not item then
		return
	end

	local effects = p.matchView.effects
	local v2 = data.slot == p.matchView.slot
	local volumeAt = p.matchView:volumeAt(item.x, item.y)
	local fx = p.matchView.pixel and p.matchView.pixel.fx

	if item.kind == "heal" then
		effects:healPlus(item.x, item.y - 24, 5)

		local numbers = fx and fx.numbers

		if data.amount > 0 and not (numbers and numbers:number(item.x, item.y - 24 - 30, data.amount, color2, "+")) then
			effects:word({
				text = `+{data.amount} HP`,
				x = item.x,
				y = item.y - 24 - 30,
				size = 22,
				color = color2,
				vy = -40,
				drag = 1.2,
				life = 1
			})
		end

		Sounds.play("Buff", volumeAt)
	elseif item.kind == "battery" then
		local numbers = fx and fx.numbers

		if data.amount > 0 and not (numbers and numbers:number(item.x, item.y - 24 - 30, data.amount, color3, "+")) then
			effects:word({
				text = `+{data.amount} ULT`,
				x = item.x,
				y = item.y - 24 - 30,
				size = 22,
				color = color3,
				vy = -40,
				drag = 1.2,
				life = 1
			})
		end

		if not (fx and fx:play("fx_pickup", item.x, item.y - 12)) then
			effects:ring(item.x, item.y - 12, 40, item.color)
		end

		Sounds.play("Overclock", volumeAt)
	else
		effects:diamondPopup(item.x, item.y, data.amount)

		if not (fx and fx:play("fx_pickup", item.x, item.y - 12)) then
			effects:ring(item.x, item.y - 12, 40, item.color)
		end

		Sounds.play("Buy", volumeAt)
		Sounds.play("ComboTier", volumeAt * 0.6)
	end

	if v2 then
		Haptics.play("notify", 0.5)
	end

	item.poppedAt = os.clock()
	Pool.hide(item.arrow.root)
end

function DropViews.gone(p, p2: number)
	local item = p.list[p2]

	if item and not item.poppedAt then
		item.fadingAt = os.clock()
		Pool.hide(item.arrow.root)
	end
end

local function setShadowAlpha(state, p: number) -- 2 equivalent calls inferred from this helper
	if state.pixelShadow then
		state.shadow.ImageTransparency = p
	else
		state.shadow.BackgroundTransparency = p
	end
end

local function destroy(data) -- 2 equivalent calls inferred from this helper
	data.shadow:Destroy()
	data.glow:Destroy()
	data.beam:Destroy()
	data.icon:Destroy()
	data.arrow.root:Destroy()
end

function DropViews:land(state)
	state.landed = true
	state.icon.Parent = self.view.layers.Players
	state.icon.ZIndex = Shapes.depth(state.y)
	state.glow.Visible = true
	state.beam.Visible = true
	local effects = self.matchView.effects

	if state.carry and state.carry.hidden then
		state.carry.hidden = false
		state.icon.ImageTransparency = 0
	end

	local fx = self.matchView.pixel and self.matchView.pixel.fx

	if state.petPack then
		if not (fx and fx:play("fx_pet_supply_spark", state.x, state.y - 12)) then
			effects:ring(state.x, state.y, 28, state.color)
		end

		Sounds.play("Place", self.matchView:volumeAt(state.x, state.y) * 0.6, 1.3)
	else
		effects:dust(state.x, state.y, 56, color)
		effects:ring(state.x, state.y, 44, state.color)
		Sounds.play("PlaceMetal", self.matchView:volumeAt(state.x, state.y))
	end
end

function DropViews.pull(p, p2: number, toX: number, toY: number, p3: number, p4: number, duration: number)
	local item = p.list[p2]

	if item and item.landed and not (item.poppedAt or item.fadingAt) then
		item.pullMove = {
			fromX = item.x,
			fromY = item.y,
			toX = toX,
			toY = toY,
			start = p3 + p4,
			duration = duration
		}
	end
end

function DropViews:moved(data)
	local item = self.list[data.id]

	if item then
		item.pullMove = nil
		self:place(item, data.x, data.y)
	end
end

function DropViews:place(state, p: number, p2: number)
	state.x = p
	state.y = p2
	state.glow.Position = UDim2.fromScale(p, p2)
	state.beam.Position = UDim2.fromScale(p, p2 - 6)

	if state.pixelShadow then
		state.shadow.Position = UDim2.fromScale(p, p2)
	else
		state.shadow.Visible = false
	end

	state.icon.ZIndex = Shapes.depth(p2)
end

function DropViews:draw(state, p: number): boolean
	local pullMove = state.pullMove

	if pullMove and pullMove.start <= p then
		local v2 = math.clamp((p - pullMove.start) / pullMove.duration, 0, 1)
		local v3 = v2 * v2
		self:place(
			state,
			pullMove.fromX + (pullMove.toX - pullMove.fromX) * v3,
			pullMove.fromY + (pullMove.toY - pullMove.fromY) * v3
		)

		if v2 >= 1 then
			state.pullMove = nil
		end
	end

	local v2 = state.x
	local v3 = state.y
	local now = os.clock()

	if state.poppedAt or state.fadingAt then
		local v4 = state.poppedAt ~= nil

		local imageTransparency = math.clamp((now - (state.poppedAt or state.fadingAt)) / (v4 and 0.25 or 0.4), 0, 1)
		local v5

		if v4 then
			v5 = imageTransparency * 0.6 + 1
		else
			v5 = 1 - imageTransparency * 0.5
		end

		local v6 = v5 * 46
		state.icon.Size = UDim2.fromOffset(v6, v6)
		state.icon.ImageTransparency = imageTransparency
		state.glow.ImageTransparency = 1 - (1 - imageTransparency) * 0.32
		state.beam.ImageTransparency = 1 - (1 - imageTransparency) * 0.3
		setShadowAlpha(state, 1 - (1 - imageTransparency) * 0.35) -- inferred equivalent call
		return imageTransparency >= 1
	elseif state.landed then
		local v4 = p - state.landAt
		local v5 = not (v4 < 0.22) and 0 or 0.28 * (1 - v4 / 0.22)
		local v6 = math.sin(now * 3.2 + state.id) * 3
		state.icon.Size = UDim2.fromOffset(46 * (1 + v5), 46 * (1 - v5))
		state.icon.Position = UDim2.fromScale(v2, v3 - 24 + v6 + 46 * v5 * 0.5)
		local v7 = math.sin(now * 2.4 + state.id) * 0.15 + 0.85
		state.glow.ImageTransparency = 1 - v7 * 0.32
		state.beam.ImageTransparency = 1 - v7 * 0.3

		local v8 = state.goneAt - p
		local blink = Shop.supply.blink

		local v9 = v8 < blink and math.sin(now * (3 + (1 - math.max(v8, 0) / blink) * 7) * 3.141592653589793 * 2) > 0.3

		state.icon.ImageTransparency = v9 and 0.75 or 0
		return false
	else
		local v4 = math.clamp(1 - (state.landAt - p) / state.fall, 0, 1)
		local v5 = (1 - v4 * v4) * 420
		local carry = state.carry

		if carry then
			local hold = carry.hold
			local v6 = math.clamp((v4 * state.fall - hold) / math.max(state.fall - hold, 0.01), 0, 1)
			local hidden

			if hold > 0 then
				hidden = v4 * state.fall < hold
			else
				hidden = false
			end

			if hidden ~= carry.hidden then
				carry.hidden = hidden
				state.icon.ImageTransparency = hidden and 1 or 0
			end

			v2 = carry.fromX + (v2 - carry.fromX) * v6
			v3 = carry.fromY + (v3 - carry.fromY) * v6

			v5 = (hold > 0 and 22 or 0) * (1 - v6) + math.sin(v6 * 3.141592653589793) * 40
		end

		state.icon.Position = UDim2.fromScale(v2, v3 - 24 - v5)
		state.icon.Rotation = math.sin(now * 11) * 9 * (1 - v4)
		local v6 = v4 * 0.65 + 0.35
		state.shadow.Size = UDim2.fromOffset(v6 * 40, v6 * 14)
		setShadowAlpha(state, 1 - (v4 * 0.23 + 0.12)) -- inferred equivalent call

		if state.landAt <= p then
			state.icon.Rotation = 0
			self:land(state)
		end

		return false
	end
end

function DropViews:drawArrow(data, vector2: Vector2)
	local arrow = data.arrow

	if data.poppedAt or data.fadingAt then
		Pool.hide(arrow.root)
		return
	end

	local worldToScreen = self.view:worldToScreen(data.x, data.y - 24)
	local v2 = vector2.Y / 1000
	local v3 = 150 * v2
	local v4 = 130 * v2
	local v5 = 150 * v2
	local v6 = vector2.X - v3
	local v7 = vector2.Y - v5

	if v3 <= worldToScreen.X and worldToScreen.X <= v6 and v4 <= worldToScreen.Y and worldToScreen.Y <= v7 then
		Pool.hide(arrow.root)
		return
	end

	local vector2_2 = Vector2.new(vector2.X / 2, (v4 + v7) / 2)
	local v8 = worldToScreen - vector2_2
	local v9

	if v8.X == 0 then
		v9 = 1e999
	else
		local v10

		if v8.X > 0 then
			v10 = v6 - vector2_2.X
		else
			v10 = v3 - vector2_2.X
		end

		v9 = v10 / v8.X
	end

	local v10

	if v8.Y == 0 then
		v10 = 1e999
	else
		local v11

		if v8.Y > 0 then
			v11 = v7 - vector2_2.Y
		else
			v11 = v4 - vector2_2.Y
		end

		v10 = v11 / v8.Y
	end

	local v11 = vector2_2 + v8 * math.min(v9, v10)
	Pool.show(arrow.root)
	arrow.root.Position = UDim2.fromOffset(v11.X, v11.Y)
	arrow.pivot.Rotation = math.deg((math.atan2(v8.Y, v8.X)))
	arrow.scale.Scale = v2 * (math.sin(os.clock() * 5) * 0.06 + 1)
end

function DropViews:update(p: number)
	local screenSize = self.view:getScreenSize()

	for k, item in self.list do
		if self:draw(item, p) then
			destroy(item) -- inferred equivalent call
			self.list[k] = nil
		else
			self:drawArrow(item, screenSize)
		end
	end
end

function DropViews.destroy(p)
	for k, item in p.list do
		destroy(item) -- inferred equivalent call
		p.list[k] = nil
	end

	p.arrowLayer:Destroy()
end

return DropViews