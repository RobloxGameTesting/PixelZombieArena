local Shapes = require(script.Parent.Parent.Shapes)
local Create = require(script.Parent.Parent.UI.Create)
local Kit = require(script.Parent.Parent.UI.Kit)
local PixelUi = require(script.Parent.Parent.UI.PixelUi)
local Pool = require(script.Parent.Parent.Util.Pool)
local Glow = require(script.Parent.Parent.Pixel.Glow)

local color = Color3.fromRGB(110, 255, 190)

local DroneViews = {}
DroneViews.__index = DroneViews

function DroneViews.new(matchView)
	local object = setmetatable({}, DroneViews)
	object.matchView = matchView
	object.counts = {}
	object.visuals = {}
	local layers = matchView.view.layers
	local sprites = matchView.pixel and matchView.pixel.sprites
	local structDrone = sprites and sprites:get("struct_Drone")

	if structDrone then
		object.sprites = sprites
		object.sprite = structDrone
	end

	object.pool = Pool.new(function()
		local shadow

		if structDrone then
			local unit = sprites.unit
			local color2 = Color3.new(0, 0, 0)
			shadow = PixelUi.ellipse(
				layers.Marks,
				math.max(4, (math.round(18 / unit))),
				math.max(2, (math.round(7.199999999999999 / unit))),
				color2,
				color2,
				unit,
				1,
				0.7,
				0.7
			)

			shadow.AnchorPoint = Vector2.new(0.5, 0.5)
		else
			shadow = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(18, 7.199999999999999),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.7,
				BorderSizePixel = 0,
				Parent = layers.Marks
			}, { Create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		end

		if not structDrone then
			return {
				shadow = shadow,
				icon = Kit.icon("drone", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(30, 30),
					Parent = layers.Players
				})
			}
		end

		local holder = sprites:holder(layers.Players)
		Glow.attach(holder, "orbLight", 18, color)
		return { shadow = shadow, icon = holder, slot = sprites.slot(holder, 1) }
	end, function(p, visible)
		p.shadow.Visible = visible
		p.icon.Visible = visible
	end, function(p)
		p.shadow.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
		p.icon.Position = UDim2.fromScale(Pool.PARKED, Pool.PARKED)
	end)
	return object
end

function DroneViews.setCount(p, p2: number, p3: number)
	p.counts[p2] = p3
end

function DroneViews.update(data, p: number)
	local players = data.matchView.players

	for k, count in data.counts do
		local v = data.visuals[k]

		if not v then
			v = {}
			data.visuals[k] = v
		end

		while #v < count do
			table.insert(v, data.pool:acquire())
		end

		while count < #v do
			data.pool:release(table.remove(v))
		end

		local view = players:getView(k)

		if not (count ~= 0 and view and view.ready) then
			continue
		end

		for k2, v2 in v do
			local v3 = p * 1.6 + (k2 - 1) / count * 3.141592653589793 * 2
			local v4 = view.x + math.cos(v3) * 46
			local v5 = view.y + math.sin(v3) * 46 * 0.6
			local v6 = math.sin(p * 5 + k2 * 1.7) * 2.5

			if data.sprite then
				local sprites = data.sprites
				local sprite = data.sprite
				v2.icon.Position = UDim2.fromScale(sprites:snap(v4), sprites:snap(v5 - 30 + v6))
				v2.icon.ZIndex = Shapes.depth(v5)
				v2.shadow.Position = UDim2.fromScale(sprites:snap(v4), sprites:snap(v5))
				local v7 = math.floor(p * sprites.fps(sprite, nil, 16) + k2) % #sprite.frames + 1
				sprites:apply(v2.slot, sprite, v7)
			else
				v2.icon.Position = UDim2.fromScale(v4, v5 - 30 + v6)
				v2.icon.ZIndex = Shapes.depth(v5)
				v2.shadow.Position = UDim2.fromScale(v4, v5)
			end
		end
	end
end

return DroneViews