local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Plaza = require(ReplicatedStorage.Shared.Defs.Plaza)
local Shapes = require(script.Parent.Parent.Shapes)
local PixelArt = require(script.Parent.Parent.PixelArt)
local Glow = require(script.Parent.Glow)
local Sprites = require(script.Parent.Sprites)

local v = {
	"camp_fence_plazaLeft",
	"camp_fence_plazaRight",
	"camp_fence_hall",
	"camp_fence_yardLeft",
	"camp_fence_yardRight",
	"camp_fence_heliport",
	"camp_fence_heliportTop",
	"camp_fence_rangeTop",
	"camp_fence_rangeBottom"
}

local v2 = { Crates = true, Sandbags = true }

local color = Color3.fromRGB(255, 213, 130)
local v3 = {
	camp_ClassHall = {
		{ 12, 60.5, Color3.fromRGB(252, 220, 140), 22 },
		{ 27, 60.5, Color3.fromRGB(252, 220, 140), 22 },
		{ 89, 60.5, Color3.fromRGB(252, 220, 140), 22 },
		{ 104, 60.5, Color3.fromRGB(252, 220, 140), 22 },
		{ 36, 67.5, color, 16 },
		{ 79, 67.5, color, 16 }
	},
	camp_ClassHall_v1 = {
		{ 29, 45.5, color, 16 },
		{ 68, 45.5, color, 16 }
	},
	camp_Workshop = {
		{ 86.5, 44, Color3.fromRGB(250, 214, 150), 26 },
		{ 40, 51.5, color, 20 }
	},
	camp_Tailor = {
		{ 71, 35.5, color, 16 }
	},
	camp_GunContainer = {
		{ 45, 30, Color3.fromRGB(255, 226, 150), 28 }
	},
	camp_TailorTent = {
		{ 8, 33, Color3.fromRGB(255, 224, 140), 20 }
	},
	camp_Workbench = {
		{ 60, 23, Color3.fromRGB(255, 226, 150), 20 }
	},
	camp_Lamp = {
		{ 14, 9, Color3.fromRGB(255, 244, 200), 24 }
	}
}

local Camp = {}
Camp.__index = Camp

local function floorOf(object)
	local mapCampFloor = object:get("map_Camp_floor")

	for _, v4 in { Plaza.layout, Plaza.layoutFallback } do
		if mapCampFloor and mapCampFloor.layout == v4 then
			return mapCampFloor, "map_Camp_floor", v4
		end

		local formatted = `map_Camp_floor_{v4}`
		local v5 = object:get(formatted)

		if v5 and v5.world and v5.layout == v4 then
			return v5, formatted, v4
		end
	end

	return mapCampFloor, "map_Camp_floor", nil
end

function Camp.new(view)
	if not PixelArt.enabled() then
		return nil
	end

	local Shared = Sprites.shared()
	local floor, floorName, layout = floorOf(Shared)

	if not (floor and floor.world) then
		return nil
	end

	local object = setmetatable({}, Camp)
	object.sprites = Shared
	object.unit = Shared.unit
	object.view = view
	object.layers = view.layers
	object.floor = floor
	object.floorName = floorName
	object.layout = layout
	object.layoutFloor = layout ~= nil
	local x0 = floor.world[1]
	local y0 = floor.world[2]
	object.x0 = x0
	object.y0 = y0
	local snapped = Shared:snap(object.x0)
	local snapped2 = Shared:snap(object.y0)
	object.originX = snapped
	object.originY = snapped2
	return object
end

function Camp:gridX(p: number)
	return self.originX + math.floor((p - self.x0) / self.unit + 0.5) * self.unit
end

function Camp:gridY(p: number)
	return self.originY + math.floor((p - self.y0) / self.unit + 0.5) * self.unit
end

function Camp:get(p: string)
	return self.sprites:get(p)
end

function Camp:at(p: string, p2: number, p3: number)
	local v4 = self.sprites:get(p)
	return (p2 - math.round(v4.anchor[1])) * self.unit, (p3 - math.round(v4.anchor[2])) * self.unit
end

function Camp:rect(p: string, list)
	local v4, v5 = self:at(p, list[1], list[2])
	local v6, v7 = self:at(p, list[3] + 1, list[4] + 1)
	return v4, v5, v6, v7
end

local function fill(p, p2, name: string, flag: boolean?, value: number?, value2: number?)
	local slot = Sprites.slot(p2, 1)
	slot.label.Name = name
	local v4 = (value or 0) + (flag and 1 or 0)
	local v5 = p.sprites:get(name)
	p.sprites:apply(slot, v5, 1, flag == true, 1, v4, value2 or 0)
	local v6 = v3[name]

	if not (v6 and v5) then
		return slot
	end

	local v7 = math.round(v5.anchor[1])
	local v8 = math.round(v5.anchor[2])

	for _, v9 in v6 do
		local v10 = v9[1] + 0.5 - v7
		local attach = Glow.attach

		local v11 = name == "camp_Lamp" and "campLight" or "campWindow"
		local v12 = v9[4]
		local v13 = v9[3]

		if flag then
			v10 = 1 - v10
		end

		attach(p2, v11, v12, v13, (value or 0) + v10, (value2 or 0) + v9[2] + 0.5 - v8)
	end

	return slot
end

function Camp:place(p, p2: string, p3: number, p4: number, p5: number, flag: boolean?)
	local holder = self.sprites:holder(p, p5)
	holder.Position = UDim2.fromScale(self:gridX(p3), self:gridY(p4))
	return fill(self, holder, p2, flag)
end

function Camp:object(p, p2: number, p3: number, p4: number)
	return Shapes.group(p, self:gridX(p2), self:gridY(p3), p4)
end

function Camp:sprite(p, name: string, p2: number, flag: boolean?, p3: number?, p4: number?)
	return fill(self, self.sprites:holder(p, p2), name, flag, p3, p4)
end

function Camp:drawGround()
	local world = self.floor.world
	local background = self.floor.background or { 128, 112, 92 }
	local color2 = Color3.fromRGB(background[1], background[2], background[3])
	self.view:setBackgroundColor(color2)
	local v4 = world[1]
	local v5 = world[2]
	local v6 = world[3]
	local v7 = world[4]

	local formatted = `{self.floorName}_east`
	local v8 = self.sprites:get(formatted)

	if v8 and v8.world then
		v6 = math.max(v6, v8.world[3])
		v5 = math.min(v5, v8.world[2])
		v7 = math.max(v7, v8.world[4])
	else
		v8 = nil
	end

	Shapes.rect(self.layers.Ground, (v4 + v6) / 2, (v5 + v7) / 2, v6 - v4 + 3200, v7 - v5 + 3200, color2, {
		z = 48
	})

	self:drawWaste(v4 - 1600, v5 - 1600, v6 + 1600, v7 + 1600)
	self:place(self.layers.Ground, self.floorName, v4, world[2], 50)

	if v8 then
		self:place(self.layers.Ground, formatted, v8.world[1], v8.world[2], 50)
	end

	local set = {}

	for _, frontFence in Plaza.border.frontFences do
		set[`camp_fence_{frontFence.name}`] = true
	end

	for _, v9 in v do
		if not set[v9] then
			continue
		end

		if self.layout and self.sprites:get(`{v9}_{self.layout}`) then
			v9 = `{v9}_{self.layout}`
		end

		local v10 = self.sprites:get(v9)

		if not (v10 and v10.world) then
			continue
		end

		local v11 = v10.world[2]
		self:place(self.layers.Players, v9, v10.world[1], v11, Shapes.depth(v11))
	end
end

function Camp:drawWaste(p: number, p2: number, p3: number, p4: number)
	local wasteTile = self.floor.wasteTile
	local v4 = wasteTile and self.sprites:get(wasteTile.sprite)
	local v5 = v4 and self.sprites.data.sheets[v4.sheet]

	if not v5 or not v5.image or v5.image == "" then
		return
	end

	local v6 = (wasteTile.size or v4.frames[1][3]) * self.unit
	local origin = wasteTile.origin or { 0, 0 }
	local v7 = origin[1] * self.unit
	local v8 = origin[2] * self.unit
	local v9 = v7 + math.floor((p - v7) / v6) * v6
	local v10 = v8 + math.floor((p2 - v8) / v6) * v6
	local v11 = math.ceil((p3 - v9) / v6)
	local v12 = math.ceil((p4 - v10) / v6)

	local frame = v4.frames[1]
	local v13 = v5.size

	if v13 then
		if frame[1] == 0 and frame[2] == 0 and frame[3] == v5.size[1] then
			v13 = frame[4] == v5.size[2]
		else
			v13 = false
		end
	end

	if v13 then
		local campWaste = Instance.new("ImageLabel")
		campWaste.Name = "CampWaste"
		campWaste.BackgroundTransparency = 1
		campWaste.Image = v5.image
		campWaste.ScaleType = Enum.ScaleType.Tile
		campWaste.ResampleMode = Enum.ResamplerMode.Pixelated
		campWaste.Position = UDim2.fromScale(v9, v10)
		campWaste.Size = UDim2.fromScale(v11 * v6, v12 * v6)
		campWaste.TileSize = UDim2.fromScale(1 / v11, 1 / v12)
		campWaste.ZIndex = 49
		campWaste.Parent = self.layers.Ground
	else
		for i = 0, v11 - 1 do
			for j = 0, v12 - 1 do
				local campWaste = Instance.new("ImageLabel")
				campWaste.Name = "CampWaste"
				campWaste.BackgroundTransparency = 1
				campWaste.Image = v5.image
				campWaste.ImageRectOffset = Vector2.new(frame[1], frame[2])
				campWaste.ImageRectSize = Vector2.new(frame[3], frame[4])
				campWaste.ResampleMode = Enum.ResamplerMode.Pixelated
				campWaste.Position = UDim2.fromScale(v9 + i * v6, v10 + j * v6)
				campWaste.Size = UDim2.fromScale(v6, v6)
				campWaste.ZIndex = 49
				campWaste.Parent = self.layers.Ground
			end
		end
	end
end

function Camp:standing(data, p: string, options)
	local v4 = options or {}
	local v5 = data.y + data.h / 2
	local x = data.x
	local v6 = self.sprites:get(p)

	if v6 and v2[data.kind] then
		x -= (v6.frames[1][3] - 2) * self.unit / 2
	end

	return self:place(v4.layer or self.layers.Players, p, x, v5 + (v4.dy or 0), v4.z or Shapes.depth(v5), v4.flipped)
end

function Camp:fire(p, p2: string)
	local v4 = self.sprites:get(p2)
	local fire = v4.points.fire
	local ox = fire[1] - math.round(v4.anchor[1])
	local oy = fire[2] - math.round(v4.anchor[2])
	return {
		slot = self:sprite(p, "fx_fire_big", 2, false, ox, oy),
		ox = ox,
		oy = oy
	}
end

function Camp.animateFire(p, data, p2: number)
	local flame = data.flame
	local fxFireBig = p.sprites:get("fx_fire_big")
	local v4 = math.floor((p2 + data.phase) * Sprites.fps(fxFireBig, nil, 9)) + 1
	p.sprites:apply(flame.slot, fxFireBig, v4, false, 1, flame.ox, flame.oy)
	data.glow.ImageTransparency = 1 - (math.sin(p2 * 3.1 + data.phase) * 0.12 + 1) * 0.2
end

return Camp