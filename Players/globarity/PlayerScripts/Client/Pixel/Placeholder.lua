local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enemies = require(ReplicatedStorage.Shared.Defs.Enemies)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Figures = require(script.Parent.Parent.Figures)
local PixelArt = require(script.Parent.Parent.PixelArt)

local v = { 24, 20, 37 }
local v2 = { 255, 255, 255 }

local unit = 20 / 9

local function rgb(color: Color3) -- 3 equivalent calls inferred from this helper
	return { math.round(color.R * 255), math.round(color.G * 255), (math.round(color.B * 255)) }
end

local function shade(list, p: number)
	return {
		math.clamp(math.round(list[1] * p), 0, 255),
		math.clamp(math.round(list[2] * p), 0, 255),
		(math.clamp(math.round(list[3] * p), 0, 255))
	}
end

local function px(p: number, value: number?) -- 31 equivalent calls inferred from this helper
	return (math.max(value or 1, (math.round(p / unit))))
end

local class = {}
class.__index = class

function class.new(p: number, p2: number)
	return (setmetatable({
		w = p,
		h = p2,
		data = buffer.create(p * p2 * 4)
	}, class))
end

function class:set(p: number, p2: number, list)
	if p < 0 or p2 < 0 or self.w <= p or self.h <= p2 then
		return self
	end

	local v3 = (p2 * self.w + p) * 4
	buffer.writeu8(self.data, v3, list[1])
	buffer.writeu8(self.data, v3 + 1, list[2])
	buffer.writeu8(self.data, v3 + 2, list[3])
	buffer.writeu8(self.data, v3 + 3, 255)
	return self
end

function class:opaque(p: number, p2: number): boolean
	if p < 0 or p2 < 0 or self.w <= p or self.h <= p2 then
		return false
	end

	return buffer.readu8(self.data, (p2 * self.w + p) * 4 + 3) > 0
end

function class:get(p: number, p2: number)
	if not self:opaque(p, p2) then
		return nil
	end

	local v3 = (p2 * self.w + p) * 4
	return { buffer.readu8(self.data, v3), buffer.readu8(self.data, v3 + 1), (buffer.readu8(self.data, v3 + 2)) }
end

function class:isInk(p: number, p2: number)
	return self:opaque(p, p2) and buffer.readu8(self.data, (p2 * self.w + p) * 4) == v[1]
end

function class:rect(p: number, p2: number, p3: number, p4: number, p5)
	for i = p2, p2 + p4 - 1 do
		for j = p, p + p3 - 1 do
			self:set(j, i, p5)
		end
	end

	return self
end

function class:ellipse(p: number, p2: number, p3: number, p4: number, p5)
	for i = math.floor(p2 - p4), math.ceil(p2 + p4) do
		for j = math.floor(p - p3), math.ceil(p + p3) do
			local v3 = (j + 0.5 - p) / p3
			local v4 = (i + 0.5 - p2) / p4

			if v3 * v3 + v4 * v4 <= 1 then
				self:set(j, i, p5)
			end
		end
	end

	return self
end

function class:outline(p)
	local w = self.w
	local h = self.h
	local data = self.data
	local v3 = {}

	for i = 0, h - 1 do
		for j = 0, w - 1 do
			local v4 = (i * w + j) * 4 + 3

			if buffer.readu8(data, v4) ~= 0 then
				continue
			end

			if not (j > 0 and buffer.readu8(data, v4 - 4) > 0 or j < w - 1 and buffer.readu8(data, v4 + 4) > 0 or i > 0 and buffer.readu8(data, v4 - w * 4) > 0 or i < h - 1 and buffer.readu8(data, v4 + w * 4) > 0) then
				continue
			end

			table.insert(v3, j)
			table.insert(v3, i)
		end
	end

	for i = 1, #v3, 2 do
		self:set(v3[i], v3[i + 1], p or v)
	end

	return self
end

function class:outlineOnly()
	local v3 = class.new(self.w, self.h)
	self:outline(v)

	for i = 0, self.h - 1 do
		for j = 0, self.w - 1 do
			if self:isInk(j, i) then
				v3:set(j, i, v)
			end
		end
	end

	return v3
end

function class:silhouette()
	local v3 = class.new(self.w, self.h)

	for i = 0, self.h - 1 do
		for j = 0, self.w - 1 do
			if self:opaque(j, i) then
				v3:set(j, i, v2)
			end
		end
	end

	return v3
end

function class:blit(data, p: number, p2: number)
	for i = 0, data.h - 1 do
		for j = 0, data.w - 1 do
			local v3 = (i * data.w + j) * 4
			local v4 = j + p
			local v5 = i + p2

			if not (buffer.readu8(data.data, v3 + 3) > 0 and v4 >= 0 and v5 >= 0 and v4 < self.w) then
				continue
			end

			if not (v5 < self.h) then
				continue
			end

			buffer.writeu32(self.data, (v5 * self.w + v4) * 4, (buffer.readu32(data.data, v3)))
		end
	end
end

function class:line(p: number, p2: number, p3: number, p4: number, p5: number, p6)
	local v3 = math.max(1, (math.ceil(math.max(math.abs(p3 - p), (math.abs(p4 - p2))) * 2)))
	local v4 = -(p4 - p2)
	local v5 = p3 - p
	local v6 = math.sqrt(v4 * v4 + v5 * v5)

	if v6 > 0 then
		v4 /= v6
		v5 /= v6
	end

	for i = 0, v3 do
		local v7 = i / v3
		local v8 = p + (p3 - p) * v7
		local v9 = p2 + (p4 - p2) * v7

		for j = -(p5 - 1) / 2, (p5 - 1) / 2 do
			self:set(math.floor(v8 + v4 * j), math.floor(v9 + v5 * j), p6)
		end
	end
end

local class2 = {}
class2.__index = class2

function class2.new(skip)
	return (setmetatable({
		skip = skip,
		skipped = 0,
		sheets = {},
		sprites = {},
		current = nil,
		cursorX = 0,
		cursorY = 0,
		rowHeight = 0
	}, class2))
end

function class2:newSheet()
	local formatted = `placeholder{#self.sheets + 1}`
	local canvas = class.new(1024, 1024)
	table.insert(self.sheets, { name = formatted, canvas = canvas, usedH = 0 })
	self.current = self.sheets[#self.sheets]
	self.cursorX = 0
	self.cursorY = 0
	self.rowHeight = 0
end

function class2:place(p)
	if not self.current then
		self:newSheet()
	end

	if self.cursorX + p.w > 1024 then
		self.cursorX = 0
		self.cursorY += self.rowHeight + 2
		self.rowHeight = 0
	end

	if self.cursorY + p.h > 1024 then
		self:newSheet()
	end

	local cursorX = self.cursorX
	local cursorY = self.cursorY
	self.current.canvas:blit(p, cursorX, cursorY)
	self.current.usedH = math.max(self.current.usedH, cursorY + p.h)
	self.cursorX += p.w + 2
	self.rowHeight = math.max(self.rowHeight, p.h)
	return self.current.name, { cursorX, cursorY, p.w, p.h }
end

function class2:wants(p: string): boolean
	return not (self.skip and self.skip[p])
end

function class2:add(p: string, callback, anchor, options)
	local result = { frames = {}, anchor = anchor }

	if not self:wants(p) then
		self.skipped += 1
		return result
	end

	if type(callback) == "function" then
		local v3
		callback, v3 = callback()
		result.anchor = v3 or anchor
	end

	local v3 = callback[1]
	local v4 = math.ceil(#callback * (v3.w + 2) / 1024) + 1

	if self.current and self.cursorY + v4 * (v3.h + 2) > 1024 then
		self:newSheet()
	end

	for _, v5 in callback do
		local place, v6 = self:place(v5)

		if result.sheet and result.sheet ~= place then
			warn(`[Pixel] placeholder {p} spans two sheets`)
		end

		result.sheet = place
		table.insert(result.frames, v6)
	end

	for k, v5 in options or {} do
		result[k] = v5
	end

	self.sprites[p] = result
	return result
end

function class2:finish(palettes)
	local sheets = {}

	for _, sheet in self.sheets do
		local v3 = sheet.canvas

		local v4 = math.clamp(sheet.usedH, 1, v3.h)

		if v4 < v3.h then
			local v5 = class.new(v3.w, v4)
			buffer.copy(v5.data, 0, v3.data, 0, v3.w * v4 * 4)
			v3 = v5
		end

		local vector2 = Vector2.new(v3.w, v3.h)
		local editable, v5 = PixelArt.newEditable(vector2, "Sheets")

		if not editable then
			for _, v6 in sheets do
				v6.editable:Destroy()
			end

			error(v5, 0)
		end

		editable:WritePixelsBuffer(Vector2.zero, vector2, v3.data)
		sheets[sheet.name] = {
			editable = editable,
			size = { v3.w, v3.h },
			unit = unit
		}
	end

	return { sheets = sheets, sprites = self.sprites, palettes = palettes, placeholder = true }
end

local function zombieLayout(p)
	local minValue = 1e999
	local maxValue = -1e999
	local minValue2 = 1e999
	local maxValue2 = -1e999

	for _, part in p.parts do
		minValue = math.min(minValue, part.x - part.w / 2)
		maxValue = math.max(maxValue, part.x + part.w / 2)
		minValue2 = math.min(minValue2, part.y - part.h / 2)
		maxValue2 = math.max(maxValue2, part.y + part.h / 2)
	end

	local v3 = math.ceil((maxValue - minValue) / unit) + 4
	local v4 = math.ceil((maxValue2 - minValue2) / unit) + 5
	local v5 = v3 + v3 % 2
	local v6 = math.floor(v5 / 2)
	local v7 = math.round(-minValue2 / unit) + 2 + 1
	return v5, v4, v6, v7, { v6, v7 + math.round(p.pivotY / unit) }
end

local function zombieFrames(p, flag: boolean)
	local v3, v4, v5, v6 = zombieLayout(p)
	local result = {}

	for i = 1, 4 do
		local v7 = class.new(v3, v4)
		local v8 = i == 2 and 1 or i == 4 and -1 or 0
		local v9 = v8 == 0 and 0 or -1

		for _, part in p.parts do
			local v10 = part.walk and v8 ~= 0 and (part.walk == v8 and -2 or 0) or v9

			local v11 = v5 + math.round((part.x - part.w / 2) / unit)
			local v12 = v6 + math.round((part.y - part.h / 2) / unit) + v10
			local v13 = math.max(1, (math.round(part.w / unit)))
			local v14 = math.max(1, (math.round(part.h / unit)))
			local v15 = rgb(part.color) -- inferred equivalent call

			if part.round then
				v7:ellipse(v11 + v13 / 2, v12 + v14 / 2, v13 / 2, v14 / 2, v15)
			else
				v7:rect(v11, v12, v13, v14, v15)
			end
		end

		v7:outline(v)

		if flag then
			v7 = v7:silhouette()
		end

		table.insert(result, v7)
	end

	return result
end

local function addZombies(object)
	for k in Enemies do
		if not pcall(Figures.get, k) then
			continue
		end

		local _, _, _, _, v3 = zombieLayout(Figures.get(k))
		object:add(`zombie_{k}`, function()
			return zombieFrames(Figures.get(k), false)
		end, v3, { fps = 8 })

		if object:wants(`zombie_{k}_flash`) then
			object:add(`zombie_{k}_flash`, zombieFrames(Figures.get(k), true), v3, { fps = 8 })
		end

		if object:wants(`zombie_{k}_blood`) then
			object:add(`zombie_{k}_blood`, zombieFrames(Figures.blood(k), false), v3, { fps = 8 })
		end

		if object:wants(`zombie_{k}_ghoul`) then
			object:add(`zombie_{k}_ghoul`, zombieFrames(Figures.ghoul(k), false), v3, { fps = 8 })
		end

		local shadow = Figures.get(k).shadow
		local v4 = math.max(4, (math.round(shadow.w / unit)))
		local v5 = math.max(2, (math.round(shadow.h / unit)))
		object:add(`zombie_{k}_shadow`, function()
			return { class.new(v4, v5):ellipse(v4 / 2, v5 / 2, v4 / 2, v5 / 2, { 0, 0, 0 }) }
		end, { math.floor(v4 / 2), (math.floor(v5 / 2)) })
	end
end

local charAnchor = { 22, 42 }
local _ = {
	light = "fcdcc3",
	mid = "f0c09c",
	dark = "e1ac8e",
	mouth = "d98a7a",
	blush = "ffb6d5"
}
local v3 = { light = "b07a52", mid = "8a5a3c", dark = "5e3c28" }
local _ = { light = "fdd85a", dark = "d9922e" }

local v4 = {
	{ 6, 15 },
	{ 3, 17 },
	{ 2, 18 },
	{ 1, 19 },
	{ 1, 19 },
	{ 0, 20 },
	{ 0, 20 },
	{ 0, 20 },
	{ 0, 20 },
	{ 0, 20 },
	{ 0, 21 },
	{ 0, 21 },
	{ 0, 21 },
	{ 1, 21 },
	{ 2, 20 },
	{ 4, 20 },
	{ 7, 18 }
}

local v5 = { 19, 23 }
local v6 = { 29, 23 }
local v7 = { 25, 28 }
local v8 = { 18, 27 }
local charPoses = {
	idle = {
		{
			body = 0,
			feet = {
				{ 0, 0 },
				{ 0, 0 }
			},
			hands = { 0, 0 }
		},
		{
			body = 0,
			feet = {
				{ 0, 0 },
				{ 0, 0 }
			},
			hands = { 0, 0 }
		},
		{
			body = 1,
			feet = {
				{ 0, 0 },
				{ 0, 0 }
			},
			hands = { 0, 0 }
		},
		{
			body = 1,
			feet = {
				{ 0, 0 },
				{ 0, 0 }
			},
			hands = { 0, 0 }
		}
	},
	walk = {
		{
			body = 1,
			feet = {
				{ -1, 0 },
				{ 1, 0 }
			},
			hands = { 1, -1 }
		},
		{
			body = 0,
			feet = {
				{ 0, -1 },
				{ 0, 0 }
			},
			hands = { 0, 0 }
		},
		{
			body = 1,
			feet = {
				{ 1, 0 },
				{ -1, 0 }
			},
			hands = { -1, 1 }
		},
		{
			body = 0,
			feet = {
				{ 0, 0 },
				{ 0, -1 }
			},
			hands = { 0, 0 }
		}
	},
	sit = {
		body = 2,
		legs = { 3, 1 }
	},
	lie = { lift = 9 }
}

local function hexColor(p: string) -- 18 equivalent calls inferred from this helper
	return rgb(Color3.fromHex(p)) -- inferred equivalent call
end

local function inHead(p: number, i: number): boolean -- 3 equivalent calls inferred from this helper
	local v9 = v4[i - 13 + 1]
	return v9 ~= nil and 11 + v9[1] <= p and p <= 11 + v9[2]
end

local function addPart(object, p: string, object2, options, p2)
	local v9 = object:add(p, { object2 }, charAnchor, p2)
	local masks = {}

	for _, v10 in options or {} do
		local values = {}

		for _, hex in v10.hexes do
			local v11 = hexColor(hex) -- inferred equivalent call
			local v12 = class.new(object2.w, object2.h)
			local flag = false

			for i = 0, object2.h - 1 do
				for j = 0, object2.w - 1 do
					local v13 = (i * object2.w + j) * 4

					if not (object2:opaque(j, i) and buffer.readu8(object2.data, v13) == v11[1]) then
						continue
					end

					if not (buffer.readu8(object2.data, v13 + 1) == v11[2] and buffer.readu8(object2.data, v13 + 2) == v11[3]) then
						continue
					end

					v12:set(j, i, v2)
					flag = true
				end
			end

			if not flag then
				continue
			end

			local formatted = `{p}_{v10.palette}_{hex}`
			object:add(formatted, { v12 }, charAnchor)
			values[hex] = formatted
		end

		table.insert(masks, { palette = v10.palette, shades = values })
	end

	v9.masks = masks
	return v9
end

local v9 = {
	palette = "skin",
	hexes = { "fcdcc3", "f0c09c", "e1ac8e", "d98a7a", "ffb6d5" }
}
local v10 = {
	palette = "hair",
	hexes = { "b07a52", "8a5a3c", "5e3c28" }
}
local v11 = {
	palette = "eye",
	hexes = { "fdd85a", "d9922e" }
}

local function hairTone(p: number)
	return hexColor(p <= 13 and "b07a52" or p >= 19 and "5e3c28" or "8a5a3c") -- inferred equivalent call
end

local function drawEye(object, p: number, p2: number)
	object:rect(p, p2, 2, 1, v)
	object:rect(p, p2 + 1, 2, 1, hexColor("d9922e")) -- inferred equivalent call
	object:rect(p, p2 + 2, 2, 1, hexColor("fdd85a")) -- inferred equivalent call
end

local function addCharacter(object)
	local v12 = class.new(44, 44)
	local v13 = #v4 + 13 - 1

	for i = 13, v13 do
		local v14 = v4[i - 13 + 1]

		for j = 11 + v14[1], 11 + v14[2] do
			v12:set(
				j,
				i,
				hexColor(i == v13 and "e1ac8e" or (11 + v14[2] - 1 <= j or v13 - 2 <= i) and "f0c09c" or "fcdcc3") -- inferred equivalent call
			)
		end
	end

	v12:outline(v)
	drawEye(v12, v5[1], v5[2])
	drawEye(v12, v6[1], v6[2])
	v12:set(v7[1], v7[2], hexColor("d98a7a")) -- inferred equivalent call
	v12:set(v8[1], v8[2], hexColor("ffb6d5")) -- inferred equivalent call
	v12:set(v8[1] + 1, v8[2], hexColor("ffb6d5")) -- inferred equivalent call
	addPart(object, "char_face_face_basic", v12, { v9, v11 })

	local function expression(p: string, p2, p3)
		local v14 = class.new(44, 44)

		for _, v15 in { v5, v6 } do
			v14:rect(v15[1], v15[2], 2, 3, hexColor("fcdcc3")) -- inferred equivalent call
		end

		for _, v15 in { p2, p3 } do
			for _, v16 in v15 do
				v14:set(v16[1], v16[2], v)
			end
		end

		addPart(object, `char_expr_{p}`, v14, { v9 })
	end
	local v14 = v5[1]
	local v15 = v5[2]
	local v16 = v6[1]
	local v17 = v6[2]
	expression("blink", {
		{ v14 - 1, v15 + 2 },
		{ v14, v15 + 2 },
		{ v14 + 1, v15 + 2 }
	}, {
		{ v16, v17 + 2 },
		{ v16 + 1, v17 + 2 }
	})

	expression("hurt", {
		{ v14, v15 },
		{ v14 + 1, v15 + 1 },
		{ v14, v15 + 2 }
	}, {
		{ v16 + 1, v17 },
		{ v16, v17 + 1 },
		{ v16 + 1, v17 + 2 }
	})

	expression("happy", {
		{ v14, v15 + 1 },
		{ v14 + 1, v15 + 1 },
		{ v14 - 1, v15 + 2 },
		{ v14 + 2, v15 + 2 }
	}, {
		{ v16, v17 + 1 },
		{ v16 + 1, v17 + 1 },
		{ v16 - 1, v17 + 2 },
		{ v16 + 2, v17 + 2 }
	})

	local v18 = class.new(44, 44)
	v18:rect(8, 17, 7, 15, hexColor("5e3c28")) -- inferred equivalent call
	v18:outline(v)
	addPart(object, "char_hair_hair_wolf_back", v18, { v10 })
	local v19 = class.new(44, 44)

	for i = 11, 19 do
		for j = 9, 34 do
			local v20

			if i <= 12 and j >= 16 and j <= 28 then
				v20 = true
			elseif i >= 13 and i <= 18 then
				v20 = inHead(j, i) -- inferred equivalent call

				if not v20 then
					v20 = inHead(j - 1, i) -- inferred equivalent call

					if not v20 then
						v20 = inHead(j + 1, i) -- inferred equivalent call

						if not v20 then
							if i == 19 then
								v20 = j == 21 or j == 25 or j == 29
							else
								v20 = false
							end
						end
					end
				end
			elseif i == 19 then
				v20 = j == 21 or j == 25 or j == 29
			else
				v20 = false
			end

			if not v20 then
				continue
			end

			local v21

			if i <= 13 then
				v21 = v3.light
			else
				v21 = if i >= 19 then v3.dark else v3.mid
			end

			v19:set(j, i, hexColor(v21)) -- inferred equivalent call
		end
	end

	v19:rect(10, 19, 4, 8, hexColor("5e3c28")) -- inferred equivalent call
	v19:outline(v)
	addPart(object, "char_hair_hair_wolf_front", v19, { v10 })
	local v20 = class.new(44, 44)
	v20:set(22, 10, hexColor(v3.light)):set(23, 9, hexColor(v3.light)):set(24, 8, hexColor(v3.light)):set( -- inferred equivalent call
		24,
		9,
		hexColor(v3.light) -- inferred equivalent call
	)
	v20:outline(v)
	addPart(object, "char_hair_hair_wolf_ahoge", v20, { v10 })

	local v21 = class.new(44, 44)
	v21:rect(18, 29, 10, 1, { 128, 156, 214 })
	v21:rect(17, 30, 12, 5, { 96, 128, 190 })
	v21:rect(17, 30, 2, 5, { 70, 96, 150 })
	v21:outline(v)
	addPart(object, "char_top_top_hoodie", v21)

	local v22 = class.new(44, 44)
	v22:rect(17, 35, 12, 1, { 60, 48, 40 })
	v22:rect(17, 36, 12, 2, { 70, 74, 96 })
	v22:outline(v)
	addPart(object, "char_bottom_bottom_shorts_upper", v22)

	for _, v23 in {
		{ "legFar", 18, 3 },
		{ "legNear", 23, 4 }
	} do
		local v24 = class.new(44, 44)
		v24:rect(v23[2], 38, v23[3], 1, hexColor("f0c09c")) -- inferred equivalent call
		v24:outline(v)
		addPart(object, `char_bottom_bottom_shorts_{v23[1]}`, v24, { v9 })
	end

	local v23 = { 84, 56, 40 }
	local v24 = { 120, 84, 60 }
	local v25 = class.new(44, 44)
	v25:rect(17, 39, 5, 3, v23)
	v25:rect(17, 39, 5, 1, v24)
	v25:outline(v)
	addPart(object, "char_shoes_shoes_boots_far", v25)
	local v26 = class.new(44, 44)
	v26:rect(22, 39, 6, 3, v23)
	v26:rect(28, 41, 1, 1, v23)
	v26:rect(22, 39, 6, 1, v24)
	v26:outline(v)
	addPart(object, "char_shoes_shoes_boots_near", v26)

	local function hand(p: string, p2: number, p3: number, items, grip)
		local v27 = class.new(44, 44)

		for k, item in items do
			for i = 1, #item do
				local v28 = string.sub(item, i, i)

				if v28 == "o" then
					v27:set(p2 + i - 1, p3 + k - 1, v)
				elseif v28 == "s" then
					v27:set(p2 + i - 1, p3 + k - 1, hexColor("fcdcc3")) -- inferred equivalent call
				end
			end
		end

		addPart(object, p, v27, { v9 }, {
			points = { grip = grip }
		})
	end
	hand("char_hand_far", 14, 35, { ".o.", "oso", ".o." }, { 15, 36 })
	hand("char_hand_near", 26, 35, { ".oo.", "osso", ".oo." }, { 27, 36 })
	local v27 = px(36, 4) -- inferred equivalent call
	local v28 = px(12, 2) -- inferred equivalent call
	object:add("char_shadow", { (class.new(v27, v28):ellipse(v27 / 2, v28 / 2, v27 / 2, v28 / 2, { 0, 0, 0 })) }, {
		math.floor(v27 / 2),
		(math.floor(v28 / 2))
	})
end

local v12 = {
	pistol = {
		length = 18,
		width = 6,
		color = { 70, 74, 84 }
	},
	shotgun = {
		length = 34,
		width = 6,
		color = { 96, 66, 44 }
	}
}

local function addGuns(object)
	for k, v13 in v12 do
		local v14 = math.round(v13.length / unit)
		local v15 = math.max(2, (math.round(v13.width / unit)))
		local v16 = class.new(v14 + 6, v15 + 6)
		v16:rect(1, 2, v14 + 2, v15, v13.color)
		v16:rect(3, v15 + 2, 2, 2, shade(v13.color, 0.7))
		v16:outline(v)
		object:add(`gun_{k}`, { v16 }, { 3, 3 }, {
			points = {
				grip = { 3, 3 },
				muzzle = { v14 + 4, 3 }
			}
		})
	end
end

local v13 = {
	{
		floor = { 134, 132, 124 },
		joint = { 106, 104, 98 },
		lip = { 176, 172, 160 },
		facade = { 128, 78, 62 }
	},
	{
		floor = { 150, 140, 118 },
		joint = { 122, 112, 92 },
		lip = { 188, 180, 158 },
		facade = { 88, 98, 112 }
	},
	{
		floor = { 100, 108, 100 },
		joint = { 80, 86, 80 },
		lip = { 156, 160, 148 },
		facade = { 104, 76, 66 }
	}
}

local function box(p: number, p2: number, p3: number, p4, p5)
	local v14 = px(p) -- inferred equivalent call
	local v15 = px(p2) -- inferred equivalent call
	local v16 = px(p3) -- inferred equivalent call
	local v17 = class.new(v14 + 2, v15 + 2)
	v17:rect(1, 1, v14, v16, p5)
	v17:rect(1, v16 + 1, v14, v15 - v16, p4)
	v17:outline(v)
	return v17, { 1, v15 + 1 }
end

local function addTiles(object)
	local random = Random.new(3)
	local v14 = px(40) -- inferred equivalent call

	for k, v15 in v13 do
		local rect = class.new(v14, v14):rect(0, 0, v14, v14, v15.floor)

		if k == 1 then
			rect:rect(0, 0, v14, 1, v15.joint):rect(0, 0, 1, v14, v15.joint)
		elseif k == 2 then
			rect:rect(0, math.floor(v14 / 2), v14, 1, v15.joint)
		else
			for _ = 1, math.round(v14 * v14 / 22) do
				rect:set(random:NextInteger(0, v14 - 1), random:NextInteger(0, v14 - 1), v15.joint)
			end
		end

		for _ = 1, 4 do
			rect:set(random:NextInteger(0, v14 - 1), random:NextInteger(0, v14 - 1), shade(v15.floor, 1.08))
		end

		object:add(`tile_roof{k}_floor`, { rect }, { 0, 0 })
		local v16 = math.max(2, (math.round(6 / unit)))
		local v17 = px(4) -- inferred equivalent call
		local v18 = math.max(2, (math.round(8 / unit)))

		object:add(
			`tile_roof{k}_lip_n`,
			{ class.new(v14, v16 + v17):rect(0, 0, v14, v16, v15.lip):rect(0, v16, v14, v17, shade(v15.lip, 0.66)) },
			{ 0, 0 }
		)
		object:add(
			`tile_roof{k}_lip_s`,
			{ class.new(v14, v18):rect(0, 0, v14, v18 - 1, v15.lip):rect(0, v18 - 1, v14, 1, v) },
			{ 0, 0 }
		)

		object:add(
			`tile_roof{k}_lip_w`,
			{ class.new(v18, v14):rect(0, 0, v18 - 1, v14, v15.lip):rect(v18 - 1, 0, 1, v14, shade(v15.lip, 0.7)) },
			{ 0, 0 }
		)
		object:add(
			`tile_roof{k}_lip_e`,
			{ class.new(v18, v14):rect(1, 0, v18 - 1, v14, v15.lip):rect(0, 0, 1, v14, shade(v15.lip, 0.7)) },
			{ 0, 0 }
		)

		local rect2 = class.new(v14, v14):rect(0, 0, v14, v14, v15.facade)
		local v19 = math.max(2, (math.round(v14 * 0.25)))
		local v20 = math.max(2, (math.round(v14 * 0.3)))
		local v21 = math.round(v14 * 0.25)
		rect2:rect(math.round(v14 * 0.2), v21, v19, v20, { 34, 40, 52 })
		rect2:rect(math.round(v14 * 0.6), v21, v19, v20, { 34, 40, 52 })

		if random:NextNumber() < 0.3 then
			rect2:rect(math.round(v14 * 0.2), v21, v19, v20, { 226, 190, 120 })
		end

		object:add(`tile_roof{k}_facade`, { rect2 }, { 0, 0 })
	end

	local rect = class.new(v14, v14):rect(0, 0, v14, v14, { 132, 100, 66 })

	for i = 0, v14 - 1, math.max(3, (math.round(14 / unit))) do
		rect:rect(i, 0, 1, v14, { 86, 62, 40 })
	end

	object:add("tile_bridge", { rect }, { 0, 0 })

	local rect2 = class.new(v14, v14):rect(0, 0, v14, v14, { 22, 26, 36 })
	rect2:rect(0, math.floor(v14 / 2), v14, 1, { 30, 34, 46 })
	object:add("tile_void", { rect2 }, { 0, 0 })
	local rect3 = class.new(v14, v14):rect(0, 0, v14, v14, { 22, 26, 36 })
	rect3:rect(math.floor(v14 / 2) - 1, math.floor(v14 / 2) - 1, 2, 2, { 226, 190, 120 })
	object:add("tile_void_lit", { rect3 }, { 0, 0 })

	local v15, v16 = box(72, 96, 28, { 150, 144, 132 }, { 110, 106, 98 })
	v15:rect(
		math.max(1, (math.round(26 / unit))),
		math.max(1, (math.round(60 / unit))),
		math.max(1, (math.round(20 / unit))),
		math.max(1, (math.round(36 / unit))),
		{ 70, 56, 50 }
	):set(
		math.max(1, (math.round(36 / unit))),
		math.max(1, (math.round(54 / unit))),
		{ 240, 70, 50 }
	)
	object:add("prop_StairHut_S", { v15 }, v16)
	local v17, v18 = box(72, 96, 28, { 150, 144, 132 }, { 110, 106, 98 })
	v17:rect(
		math.max(1, (math.round(60 / unit))),
		math.max(1, (math.round(52 / unit))),
		math.max(1, (math.round(10 / unit))),
		math.max(1, (math.round(36 / unit))),
		{ 70, 56, 50 }
	):set(
		math.max(1, (math.round(64 / unit))),
		math.max(1, (math.round(46 / unit))),
		{ 240, 70, 50 }
	)
	object:add("prop_StairHut_E", { v17 }, v18)
	object:add("prop_Penthouse_S", function()
		local v19, v20 = box(192, 254, 80, { 196, 186, 168 }, { 84, 128, 92 })
		v19:rect(px(80), px(200), px(32), px(54), { 70, 56, 50 }) -- inferred equivalent call
		v19:rect(px(24), px(120), px(36), px(28), { 34, 40, 52 }) -- inferred equivalent call
		v19:rect(px(132), px(120), px(36), px(28), { 34, 40, 52 }) -- inferred equivalent call
		v19:rect(px(120), px(12), px(36), math.max(1, (math.round(36 / unit))), { 70, 110, 160 }) -- inferred equivalent call
		return { v19 }, v20
	end)

	local v19, v20 = box(72, 63, 24, { 176, 180, 184 }, { 140, 144, 150 })
	object:add("prop_AirCon_Low", { v19 }, v20)
	local v21, v22 = box(72, 89, 44, { 176, 180, 184 }, { 140, 144, 150 })
	v21:ellipse(
		math.max(1, (math.round(38 / unit))),
		math.max(1, (math.round(24 / unit))),
		math.max(1, (math.round(16 / unit))),
		math.max(1, (math.round(16 / unit))),
		{ 50, 54, 60 }
	)
	object:add("prop_AirCon_Fan", { v21 }, v22)
	local v23, v24 = box(72, 70, 20, { 146, 108, 66 }, { 176, 134, 86 })
	v23:rect(1, math.max(1, (math.round(44 / unit))), math.max(1, (math.round(72 / unit))), 1, { 98, 70, 42 })
	object:add("prop_Crates", { v23 }, v24)
	local v25 = math.max(3, (math.round(24 / unit)))
	local v26 = math.max(2, (math.round(16 / unit)))
	local v27 = class.new(math.max(1, (math.round(172 / unit))) + 2, math.max(1, (math.round(28 / unit))) + 2)

	for i = 1, v27.w - v25, v25 do
		v27:ellipse(i + v25 / 2, v27.h - v26 / 2 - 1, v25 / 2, v26 / 2, { 178, 158, 114 })
	end

	for i = v25 / 2 + 1, v27.w - v25 * 1.5, v25 do
		v27:ellipse(i + v25 / 2, v27.h - v26 - 1, v25 / 2, v26 / 2, { 204, 186, 142 })
	end

	v27:outline(v)
	object:add("prop_Sandbags", { v27 }, { 1, v27.h - 1 })

	object:add("decor_Helipad", function()
		local v28 = math.max(1, (math.round(170 / unit)))

		local v29 = class.new(v28 * 2, v28 * 2)
		v29:ellipse(v28, v28, v28, v28, { 78, 80, 84 })
		v29:ellipse(v28, v28, v28 * 0.86, v28 * 0.86, { 232, 232, 224 }):ellipse(v28, v28, v28 * 0.83, v28 * 0.83, {
			78,
			80,
			84
		})
		local v30 = math.max(2, (math.round(v28 * 0.13)))
		v29:rect(math.round(v28 * 0.66), math.round(v28 * 0.56), v30, math.round(v28 * 0.88), { 232, 232, 224 })
		v29:rect(math.round(v28 * 1.2), math.round(v28 * 0.56), v30, math.round(v28 * 0.88), { 232, 232, 224 })
		v29:rect(math.round(v28 * 0.66), math.round(v28 * 0.93), math.round(v28 * 0.6), v30, { 232, 232, 224 })
		return { v29 }, { v28, v28 }
	end)
end

local function addEffects(object)
	local v14 = px(28, 6) -- inferred equivalent call
	local v15 = px(22, 5) -- inferred equivalent call
	local v16 = {}

	for i = 1, 3 do
		local v17 = class.new(v14, v15)
		local v18 = math.floor(v15 / 2)
		local v19 = math.max(2, (math.round(v14 * (1 - i * 0.22))))
		local v20 = math.max(1, (math.round(v15 * 0.27)))
		v17:rect(0, v18 - math.floor(v20 / 2), v19, v20, { 255, 196, 64 })
		v17:rect(1, v18, math.max(1, v19 - 2), 1, { 255, 250, 210 })
		local v21 = math.max(1, (math.round(v15 * (0.9 - i * 0.2))))
		v17:rect(
			math.max(1, (math.round(v14 * 0.15))),
			v18 - math.floor(v21 / 2),
			math.max(1, (math.round(v14 * 0.12))),
			v21,
			{ 255, 160, 48 }
		)

		table.insert(v16, v17)
	end

	object:add("fx_muzzle", v16, { 0, (math.floor(v15 / 2)) }, { fps = 30 })
	local v17 = px(22, 7) -- inferred equivalent call
	local v18 = v17 + (1 - v17 % 2)
	local v19 = v18 / 2
	local v20 = {}

	for i = 0, 15 do
		local v21 = math.rad(i * 22.5)
		local v22 = class.new(v18, v18)
		local v23 = math.cos(v21)
		local v24 = math.sin(v21)
		local v25 = v19 - 1
		v22:line(v19 - v23 * v25, v19 - v24 * v25, v19 + v23 * v25 * 0.4, v19 + v24 * v25 * 0.4, 1.6, { 200, 200, 200 })

		v22:line(v19 + v23 * v25 * 0.3, v19 + v24 * v25 * 0.3, v19 + v23 * v25, v19 + v24 * v25, 1.6, v2)
		table.insert(v20, v22)
	end

	object:add("fx_bullet", v20, { math.floor(v19), (math.floor(v19)) })
	local v21 = px(72, 12) -- inferred equivalent call
	local v22 = v21 / 2
	local v23 = {}

	for i = 1, 6 do
		local v24 = class.new(v21, v21)
		local v25 = v21 * (i * 0.066 + 0.14)

		if i <= 4 then
			v24:ellipse(v22, v22, v25, v25, i <= 2 and { 255, 240, 170 } or { 255, 160, 48 })
			v24:ellipse(v22, v22, v25 * 0.55, v25 * 0.55, { 255, 255, 230 })
		else
			for j = 0, 7 do
				local v26 = j * 3.141592653589793 / 4
				local v27 = math.max(1, v21 * 0.07)
				v24:ellipse(v22 + math.cos(v26) * v25, v22 + math.sin(v26) * v25, v27, v27, { 90, 86, 84 })
			end
		end

		table.insert(v23, v24)
	end

	object:add("fx_boom", v23, { math.floor(v22), (math.floor(v22)) }, { fps = 18 })
	local v24 = px(48, 8) -- inferred equivalent call
	local v25 = v24 / 2
	local v26 = {}

	for i = 1, 5 do
		local v27 = class.new(v24, v24)
		local v28 = v24 * (i * 0.075 + 0.12)
		local v29 = math.max(1, v24 * (0.13 - i * 0.02))

		for j = 0, 5 do
			local v30 = j * 3.141592653589793 / 3 + i * 0.3
			v27:ellipse(v25 + math.cos(v30) * v28, v25 + math.sin(v30) * v28 * 0.7, v29, v29, { 170, 166, 160 })
		end

		if i == 1 then
			v27:ellipse(v25, v25, v24 * 0.25, v24 * 0.25, v2)
		end

		table.insert(v26, v27)
	end

	object:add("fx_dust", v26, { math.floor(v25), (math.floor(v25)) }, { fps = 16 })
end

local function gridCanvas(list, p, p2)
	local v14 = p2 and 1 or 0
	local v15 = class.new(#list[1] + v14 * 2, #list + v14 * 2)

	for k, item in list do
		for i = 1, #item do
			local v16 = p[string.sub(item, i, i)]

			if v16 then
				v15:set(i - 1 + v14, k - 1 + v14, v16)
			end
		end
	end

	if p2 then
		v15:outline(p2)
	end

	return v15
end

local function frostCrystal(object, p: number, p2: number, p3: number, p4: number, p5: number)
	p3 = math.floor(p3)
	local v14 = math.max(1, (math.floor(p3 * p5)))
	local v15 = { 238, 250, 255 }
	local v16 = { 176, 226, 252 }
	local v17 = { 86, 160, 232 }

	for i = 0, p3 - 1 do
		local v18 = p2 - p3 + i
		local v19

		if i < v14 then
			v19 = math.max(0, (math.floor(p4 * (i + 1) / v14)))
		else
			v19 = p4
		end

		for j = p - v19, p + v19 do
			local v20

			if j == p then
				v20 = v15
			else
				v20 = if j < p then v16 else v17
			end

			object:set(j, v18, v20)
		end
	end
end

local v14 = { 24, 36, 84 }

local function drawGlacier()
	local v15 = class.new(52, 76)
	frostCrystal(v15, 26, 75, 74, 23, 0.45)
	frostCrystal(v15, 9, 75, 40.7, 7, 0.5)
	frostCrystal(v15, 43, 75, 44.4, 7, 0.5)
	v15:outline(v14)
	return { v15 }, { 26, 75 }
end

local function drawWyrm()
	local v15 = { 176, 226, 252 }
	local v16 = { 86, 160, 232 }
	local v17 = { 238, 250, 255 }

	local result = {}

	for _, v18 in { 3, 12, 24, 12 } do
		local v19 = class.new(78, 44)

		for i = 0, 9 do
			local v20 = i / 9

			local v21 = math.sin(v20 * 3.141592653589793 * 1.6) * 4 + 24
			local v22 = v20 * 6 + 2
			local v23 = if i % 2 == 0 then v16 else v15
			v19:ellipse(v20 * 54 + 4, v21, v22, v22 * 0.8, v23)
		end

		v19:line(34, 20, 44, v18, 5, v16)
		v19:line(44, v18, 54, 20, 3, v15)
		v19:line(30, 21, 44, v18 + 2, 2, v15)
		v19:ellipse(64, 20, 9, 7, v15)
		v19:rect(68, 21, 8, 4, v15)
		v19:rect(66, 25, 9, 2, v17)
		v19:rect(64, 13, 2, 3, v17)
		v19:rect(60, 12, 2, 3, v17)
		v19:set(66, 18, { 120, 255, 255 })
		v19:set(67, 18, { 120, 255, 255 })
		v19:outline(v14)
		table.insert(result, v19)
	end

	return result, { 39, 24 }
end

local function addFrostFx(object)
	object:add("fx_glacier", drawGlacier)
	object:add("fx_frost_wyrm", drawWyrm, nil, {
		fps = 10,
		points = {
			mouth = { 76, 24 },
			eye = { 66, 18 }
		}
	})
end

local function addExtrasFx(object)
	local v15 = { 255, 255, 255 }
	local v16 = {
		L = { 190, 130, 255 },
		W = v15
	}
	local v17 = gridCanvas({ ".....", ".....", "..L..", ".....", "....." }, v16)
	local v18 = gridCanvas({ ".....", "..L..", ".LWL.", "..L..", "....." }, v16)
	object:add("fx_extra_sparkle", {
		v17,
		v18,
		gridCanvas({ "..L..", "..W..", "LWWWL", "..W..", "..L.." }, v16),
		v18,
		v17
	}, { 2, 2 })
	object:add("fx_extra_heart", { gridCanvas({ ".P.P.", "PHPPP", "PPPPP", ".PPP.", "..P.." }, {
			P = { 255, 92, 160 },
			H = { 255, 206, 228 }
		}, { 110, 30, 72 }) }, { 3, 3 })
	object:add("fx_extra_snow", { gridCanvas({ "..S..", "S.S.S", ".SWS.", "S.S.S", "..S.." }, {
			S = { 196, 226, 255 },
			W = v15
		}, { 48, 70, 118 }) }, { 3, 3 })

	local v19 = {
		M = { 168, 188, 255 },
		W = v15
	}
	local v20 = gridCanvas({ ".....", ".....", "..M..", ".....", "....." }, v19)
	local v21 = gridCanvas({ ".....", "..M..", ".MWM.", "..M..", "....." }, v19)
	object:add("fx_extra_moonstar", {
		v20,
		v21,
		gridCanvas({ "..M..", "..W..", "MWWWM", "..W..", "..M.." }, v19),
		v21,
		v20
	}, { 2, 2 })
	object:add("fx_extra_moon", { gridCanvas({
			"..MMM.",
			".MWM..",
			"MWM...",
			"MWM...",
			".MWM..",
			"..MMM."
		}, {
			M = { 236, 236, 206 },
			W = { 255, 255, 240 }
		}, { 60, 70, 128 }) }, { 4, 4 })
	object:add("fx_extra_paw", { gridCanvas({ ".P.P.", "P...P", ".PPP.", "PPPPP", ".PPP." }, {
			P = { 226, 120, 168 }
		}) }, { 2, 2 })

	object:add("fx_extra_neon_1", { gridCanvas({ "GG.GGG.", "GG.GGGG", "GG.GGG." }, {
			G = { 235, 235, 235 }
		}) }, { 3, 1 })

	object:add("camp_Snowman", { gridCanvas({
			"....WWW....",
			"...WWWWW...",
			"..WWEWEWW..",
			"..WWWOOWW..",
			"...WWWWW...",
			"..WWWWWWW..",
			".WWWWEWWWW.",
			"WWWWWWWWWWW",
			"WWWWWEWWWWW",
			"WWWWWWWWWWS",
			".SWWWWWWWS.",
			"..SSSSSSS.."
		}, {
			W = { 240, 246, 255 },
			S = { 182, 202, 232 },
			E = v,
			O = { 255, 140, 40 }
		}, { 48, 70, 118 }) }, { 6, 13 })
	object:add("camp_snow", { gridCanvas({ ".W.", "WWW", ".W." }, {
			W = { 255, 255, 255 }
		}) }, { 1, 1 })
end

local function rotatedFrames(object, p: number, p2: number)
	local maxValue = 0

	for _, v15 in {
		{ 0, 0 },
		{ object.w, 0 },
		{ 0, object.h },
		{ object.w, object.h }
	} do
		maxValue = math.max(maxValue, (math.sqrt((v15[1] - p) ^ 2 + (v15[2] - p2) ^ 2)))
	end

	local v15 = math.ceil(maxValue) + 1
	local v16 = v15 * 2
	local result = {}

	for i = 0, 15 do
		local v17 = math.rad(i * 22.5)
		local v18 = math.cos(v17)
		local v19 = math.sin(v17)
		local v20 = class.new(v16, v16)

		for j = 0, v16 - 1 do
			for k = 0, v16 - 1 do
				local v21 = k + 0.5 - v15
				local v22 = j + 0.5 - v15
				local v23 = object:get(math.floor(p + v21 * v18 + v22 * v19), (math.floor(p2 - v21 * v19 + v22 * v18)))

				if v23 then
					v20:set(k, j, v23)
				end
			end
		end

		result[i + 1] = v20
	end

	return result, { v15, v15 }
end

local function withLegend(legend, legend2) -- 3 equivalent calls inferred from this helper
	local clone = table.clone(legend)

	for k, v15 in legend2 or {} do
		clone[k] = v15
	end

	return clone
end

local function addDojo(object)
	local DojoArt = require(script.Parent.DojoArt)

	for k, weapon in DojoArt.weapons do
		local clone = withLegend(DojoArt.legend, weapon.legend) -- inferred equivalent call
		local v15 = gridCanvas(weapon.rows, clone)
		object:add(`gun_{k}`, { v15 }, weapon.grip, {
			points = { grip = weapon.grip, muzzle = weapon.muzzle, support = weapon.support },
			hands = weapon.hands,
			flash = "s"
		})

		object:add(`icon_{k}`, { gridCanvas(weapon.rows, clone) }, { math.floor(v15.w / 2), (math.floor(v15.h / 2)) }, {
			scale = 3
		})
	end

	for k, projectile in DojoArt.projectiles do
		object:add(k, function()
			local clone = withLegend(DojoArt.legend, projectile.legend) -- inferred equivalent call
			local result = {}

			for _, frame in projectile.frames do
				table.insert(result, gridCanvas(frame, clone))
			end

			if projectile.rotate then
				return rotatedFrames(result[1], projectile.anchor[1], projectile.anchor[2])
			end

			return result
		end, projectile.anchor, { fps = projectile.fps })
	end

	local NinjaArt = require(script.Parent.NinjaArt)

	for k, icon in NinjaArt.icons do
		local v15 = gridCanvas(icon, NinjaArt.legend)
		object:add(`icon_{k}`, { v15 }, { math.floor(v15.w / 2), (math.floor(v15.h / 2)) }, {
			scale = 3
		})
	end

	local v15 = gridCanvas(NinjaArt.icons.shurikenStorm, NinjaArt.legend)
	object:add("icon_classNinja", { v15 }, { math.floor(v15.w / 2), (math.floor(v15.h / 2)) }, {
		scale = 3
	})

	for k, v16 in NinjaArt.fx do
		local v17 = {}

		for _, frame in v16.frames do
			table.insert(v17, gridCanvas(frame, NinjaArt.legend))
		end

		object:add(k, v17, v16.anchor, { fps = v16.fps })
	end

	local crateIcon = DojoArt.crateIcon
	local v16 = gridCanvas(crateIcon.rows, withLegend(DojoArt.legend, crateIcon.legend)) -- inferred equivalent call
	object:add("icon_dojoCrate", { v16 }, { math.floor(v16.w / 2), (math.floor(v16.h / 2)) }, {
		scale = 3
	})
end

local function addHud(object)
	local v15 = class.new(9, 8)
	v15:rect(1, 0, 3, 1, { 228, 59, 68 }):rect(5, 0, 3, 1, { 228, 59, 68 }):rect(0, 1, 9, 3, { 228, 59, 68 })
	v15:rect(1, 4, 7, 1, { 228, 59, 68 }):rect(2, 5, 5, 1, { 228, 59, 68 }):rect(3, 6, 3, 1, { 228, 59, 68 })
	v15:set(4, 7, { 162, 38, 51 }):rect(1, 1, 2, 1, { 255, 160, 160 })
	object:add("hud_heart", { v15 }, { 0, 0 })
	local v16 = class.new(9, 9)

	for i = 0, 8 do
		local v17 = 4 - math.abs(i - 4)
		v16:rect(4 - v17, i, v17 * 2 + 1, 1, i < 4 and { 100, 230, 255 } or { 0, 153, 219 })
	end

	v16:set(3, 2, v2)
	object:add("hud_diamond", { v16 }, { 0, 0 })

	local rect = class.new(12, 12):rect(0, 0, 12, 12, v):rect(1, 1, 10, 10, { 58, 68, 102 }):rect(2, 2, 8, 8, {
		38,
		43,
		68
	})
	rect:rect(1, 1, 10, 1, { 90, 105, 136 })
	object:add("hud_slot", { rect }, { 0, 0 }, {
		slice = { 3, 3, 9, 9 }
	})
	object:add("hud_bar", { (class.new(8, 6):rect(0, 0, 8, 6, v):rect(1, 1, 6, 4, { 38, 43, 68 })) }, { 0, 0 }, {
		slice = { 2, 2, 6, 4 }
	})
end

local function drawWall()
	local v15 = px(44) -- inferred equivalent call
	local v16 = math.round(v15 * 0.42)
	local v17 = class.new(v15 + 2, v15 + 1)
	v17:rect(1, 1, v15, v16, { 150, 112, 70 }):rect(1, v16 + 1, v15, v15 - v16 - 1, { 118, 86, 54 })

	for i = 2, v15, math.max(3, (math.round(v15 / 4.5))) do
		v17:rect(i, 1, 1, v16, { 98, 70, 42 })
	end

	local v18 = math.max(1, (math.round(v15 * 0.09)))
	v17:rect(1, v16 + 1 + math.round((v15 - v16) * 0.35), v15, math.max(1, (math.round(v15 * 0.08))), { 86, 62, 40 })

	v17:rect(math.round(v15 * 0.08) + 1, v16 + 1, v18, v15 - v16 - 1, { 70, 52, 34 })
	v17:rect(v15 - math.round(v15 * 0.08) - v18 + 1, v16 + 1, v18, v15 - v16 - 1, { 70, 52, 34 })
	v17:outline(v)
	return { v17 }, { math.floor((v15 + 2) / 2), v15 }
end

local function drawTurretBase()
	local v15 = px(40, 6) -- inferred equivalent call
	local v16 = px(22, 4) -- inferred equivalent call
	local v17 = class.new(v15 + 2, v16 + 2)
	v17:rect(1, math.round(v16 * 0.25) + 1, v15, v16 - math.round(v16 * 0.25), { 80, 86, 96 }):rect(
		1,
		1,
		v15,
		math.round(v16 * 0.3),
		{ 112, 120, 132 }
	):outline(v)
	return { v17 }, { math.floor((v15 + 2) / 2), v16 + 1 }
end

local function drawTurretHeads()
	local v15 = px(52, 9) -- inferred equivalent call
	local v16 = v15 / 2
	local result = {}

	for i = 0, 15 do
		local v17 = math.rad(i * 22.5)
		local v18 = class.new(v15, v15)
		v18:ellipse(v16, v16, v15 * 0.19, v15 * 0.19, { 120, 128, 140 })
		v18:line(
			v16,
			v16,
			v16 + math.cos(v17) * v15 * 0.42,
			v16 + math.sin(v17) * v15 * 0.42,
			math.max(2, (math.round(v15 * 0.11))),
			{ 60, 64, 72 }
		)

		v18:outline(v)
		table.insert(result, v18)
	end

	return result, { math.floor(v16), (math.floor(v16)) }
end

local function addStructures(object) -- 1 equivalent call inferred from this helper
	object:add("struct_Wall_wood", drawWall)
	object:add("struct_Turret_base", drawTurretBase)
	object:add("struct_Turret_head", drawTurretHeads)
end

local function mix(list, list2, p: number)
	return {
		math.round(list[1] + (list2[1] - list[1]) * p),
		math.round(list[2] + (list2[2] - list[2]) * p),
		(math.round(list[3] + (list2[3] - list[3]) * p))
	}
end

local function ramp(color: Color3)
	local mid = rgb(color) -- inferred equivalent call
	return {
		light = { math.min(255, mid[1] + 34), math.min(255, mid[2] + 30), (math.min(255, mid[3] + 24)) },
		mid = mid,
		dark = shade(mid, 0.68)
	}
end

local function palettes()
	local v15 = { hair = {}, skin = {}, eye = {} }

	for _, v16 in Looks.HAIR_COLORS do
		local v17 = ramp(v16.color)
		v15.hair[v16.name] = { b07a52 = v17.light, ["8a5a3c"] = v17.mid, ["5e3c28"] = v17.dark }
	end

	for _, v16 in Looks.SKIN_TONES do
		local v17 = ramp(v16.color)
		v15.skin[v16.name] = {
			["fcdcc3"] = v17.light,
			f0c09c = v17.mid,
			e1ac8e = v17.dark,
			d98a7a = mix(v17.dark, { 190, 70, 70 }, 0.45),
			ffb6d5 = mix(v17.light, { 255, 140, 170 }, 0.5)
		}
	end

	for _, v16 in Looks.EYE_COLORS do
		local v17 = ramp(v16.color)
		v15.eye[v16.name] = { ["fdd85a"] = v17.light, d9922e = v17.dark }
	end

	return v15
end

return {
	build = function(p: number?, p2)
		local lastTime = os.clock()
		local pixelUnit = workspace:GetAttribute("PixelUnit")
		unit = p or (typeof(pixelUnit) ~= "number" or not (pixelUnit > 0)) and 20 / 9 or pixelUnit
		local v15 = class2.new(p2)
		addCharacter(v15)
		addGuns(v15)
		addZombies(v15)
		addTiles(v15)
		addEffects(v15)
		addExtrasFx(v15)
		addFrostFx(v15)
		addDojo(v15)
		addHud(v15)
		addStructures(v15) -- inferred equivalent call
		local v16 = v15:finish(palettes())
		v16.charAnchor = charAnchor
		v16.charPoses = charPoses
		v16.charFps = { idle = 4, walk = 7 }
		v16.charAim = {
			near = {
				pivot = { 25, 34 },
				r = 6
			},
			far = {
				pivot = { 19, 34 },
				r = 4
			},
			upBehind = -35
		}
		v16.charBase = {
			hair = "hair_wolf",
			face = "face_basic",
			top = "top_hoodie",
			bottom = "bottom_shorts",
			shoes = "shoes_boots"
		}

		print(`[Pixel] placeholder art at {unit} world per art px: {#v15.sheets} sheet(s), {v15.skipped} covered by art, {string.format("%.0f", (os.clock() - lastTime) * 1000)} ms`)

		return v16
	end
}