local CharacterBake = require(script.Parent.CharacterBake)
local PixelArt = require(script.Parent.Parent.PixelArt)

local Recolor = {}

local v = nil
local set = {}

local function sheetFor(sprites)
	if v and v.sprites == sprites then
		return v
	end

	local editable = PixelArt.newEditable(Vector2.new(512, 512), "Recolor")
	v = {
		sprites = sprites,
		image = editable,
		x = 0,
		y = 0,
		row = 0
	}

	if editable then
		sprites.data.sheets.recolor = {
			editable = editable,
			content = Content.fromObject(editable),
			size = { 512, 512 },
			unit = sprites.unit
		}
	end

	return v
end

local function paint(buf: buffer, p: number, color: Color3, p2: number?)
	local v2 = color.R * 255
	local v3 = color.G * 255
	local v4 = color.B * 255

	for i = 0, (p - 1) * 4, 4 do
		if not (buffer.readu8(buf, i + 3) > 0) then
			continue
		end

		local v5 = buffer.readu8(buf, i)
		local v6 = buffer.readu8(buf, i + 1)
		local v7 = buffer.readu8(buf, i + 2)
		local v8 = math.max(v5, v6, v7)

		if not (v8 > 0) then
			continue
		end

		local v9 = v8 / 255

		if p2 and v9 > 0.3 then
			v9 ^= p2
		end

		local v10 = math.clamp((math.min(v5, v6, v7) / v8 - 0.15) / 0.85, 0, 1)
		buffer.writeu8(buf, i, (math.round((v2 + (255 - v2) * v10) * v9)))
		buffer.writeu8(buf, i + 1, (math.round((v3 + (255 - v3) * v10) * v9)))
		buffer.writeu8(buf, i + 2, (math.round((v4 + (255 - v4) * v10) * v9)))
	end
end

local function bake(sprites, p: string, p2: string, color: Color3, p3: number?)
	local v2 = sheetFor(sprites)
	local v3 = sprites:get(p)

	if not (v2.image and v3) then
		return
	end

	local lastTime = os.clock()
	local v4 = CharacterBake.sheetImage(sprites, v3.sheet)

	while not v4 and os.clock() - lastTime < 20 do
		task.wait(0.2)
		v4 = CharacterBake.sheetImage(sprites, v3.sheet)
	end

	if not v4 then
		return
	end

	local clones = {}

	for k, frame in v3.frames do
		if k % 6 == 0 then
			task.wait()
		end

		local v5 = frame[3]
		local v6 = frame[4]

		if v2.x + v5 > 512 then
			local v7 = v2.y + v2.row + 1
			v2.x = 0
			v2.y = v7
			v2.row = 0
		end

		if v2.y + v6 > 512 then
			return
		end

		local pixelsBuffer = v4:ReadPixelsBuffer(Vector2.new(frame[1], frame[2]), Vector2.new(v5, v6))
		paint(pixelsBuffer, v5 * v6, color, p3)
		v2.image:WritePixelsBuffer(Vector2.new(v2.x, v2.y), Vector2.new(v5, v6), pixelsBuffer)
		local clone = table.clone(frame)
		local x = v2.x
		local y = v2.y
		clone[1] = x
		clone[2] = y
		clones[k] = clone
		v2.x += v5 + 1
		v2.row = math.max(v2.row, v6)
	end

	local clone = table.clone(v3)
	clone.sheet = "recolor"
	clone.frames = clones
	sprites.data.sprites[p2] = clone
end

function Recolor.key(p: string, color: Color3)
	return `{p}_{color:ToHex()}`
end

function Recolor:get(p: string, color: Color3, p2: number?)
	local key = Recolor.key(p, color)
	local v2 = self:get(key)

	if v2 then
		return v2
	end

	if not set[key] and self:get(p) then
		set[key] = true
		task.spawn(function()
			local success, result = pcall(bake, self, p, key, color, p2)

			if not success then
				warn(`[Recolor] {p}: {result}`)
			end
		end)
	end

	return nil
end

return Recolor