local TileStrip = {}
TileStrip.__index = TileStrip

local function newPiece(parent, sheet, zIndex: number) -- 2 equivalent calls inferred from this helper
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
	imageLabel.AnchorPoint = Vector2.zero
	imageLabel.ZIndex = zIndex
	imageLabel.ImageTransparency = 1

	if sheet.content then
		imageLabel.ImageContent = sheet.content
	else
		imageLabel.Image = sheet.image
	end

	imageLabel.Parent = parent
	return imageLabel
end

local function setSheet(label, sheet) -- 1 equivalent call inferred from this helper
	if sheet.content then
		label.ImageContent = sheet.content
	else
		label.Image = sheet.image
	end
end

function TileStrip.new(parent, value: number?)
	local tileStrip = Instance.new("Frame")
	tileStrip.Name = "TileStrip"
	tileStrip.BackgroundTransparency = 1
	tileStrip.Size = UDim2.fromOffset(0, 0)
	tileStrip.ZIndex = value or 1
	tileStrip.Parent = parent
	return (setmetatable({ rot = tileStrip, pieces = {}, transparency = 0, shown = false }, TileStrip))
end

function TileStrip:draw(p, data, p2: number, p3: number, rotation: number, flag: boolean?)
	local rot = self.rot

	if rot.Rotation ~= rotation then
		rot.Rotation = rotation
	end

	local frame = data.frames[(p2 - 1) % #data.frames + 1]
	local v = frame[3]
	local v2 = frame[4]
	local v3

	if data.anchor then
		v3 = data.anchor[2]
	else
		v3 = math.floor(v2 / 2)
	end

	local v4 = flag == true

	if v4 then
		v3 = v2 - v3
	end

	local sheet = p.data.sheets[data.sheet]
	local formatted = `{data.sheet}:{frame[1]}:{frame[2]}:{v}:{v2}:{v4}`
	local v5 = math.max(0, (math.floor(p3)))
	local v6 = math.ceil(v5 / v)
	local pieces = self.pieces

	for i = 1, math.max(v6, #pieces) do
		local v7 = pieces[i]

		if i <= v6 then
			if v7 then
				if v7.sheet ~= sheet then
					v7.sheet = sheet
					setSheet(v7.label, sheet) -- inferred equivalent call
				end
			else
				v7 = { label = 0, sheet = 0, on = false }
				v7.label = newPiece(rot, sheet, 1) -- inferred equivalent call
				v7.sheet = sheet
				pieces[i] = v7
			end

			local v8 = math.min(v, v5 - (i - 1) * v)

			if v7.key ~= formatted or v7.w ~= v8 then
				v7.key = formatted
				v7.w = v8
				local label = v7.label
				local imageRectOffset

				if v4 then
					imageRectOffset = Vector2.new(frame[1], frame[2] + v2)
				else
					imageRectOffset = Vector2.new(frame[1], frame[2])
				end

				label.ImageRectOffset = imageRectOffset
				local v9

				if v4 then
					v9 = -v2
				else
					v9 = v2
				end

				label.ImageRectSize = Vector2.new(v8, v9)
				label.Size = UDim2.fromOffset(v8, v2)
				label.Position = UDim2.fromOffset((i - 1) * v, -v3)
			end

			if not v7.on then
				v7.on = true
				v7.label.ImageTransparency = self.transparency
			end
		elseif v7 and v7.on then
			v7.on = false
			v7.label.ImageTransparency = 1
		end
	end

	self.shown = v6 > 0
end

function TileStrip:setTransparency(p: number)
	if self.transparency == p then
		return
	end

	self.transparency = p

	for _, piece in self.pieces do
		if piece.on then
			piece.label.ImageTransparency = p
		end
	end
end

function TileStrip:hide()
	for _, piece in self.pieces do
		if not piece.on then
			continue
		end

		piece.on = false
		piece.label.ImageTransparency = 1
	end

	self.shown = false
end

function TileStrip.destroy(p)
	p.rot:Destroy()
	table.clear(p.pieces)
end

local class = {}
class.__index = class

function TileStrip.area(parent, p, sprite, p2: number, p3: number, value: number?, value2: number?)
	local frame = sprite.frames[1]
	local v = frame[3]
	local v2 = frame[4]
	local v3 = math.max(1, (math.round(p2)))
	local v4 = math.max(1, (math.round(p3)))
	local tileArea = Instance.new("Frame")
	tileArea.Name = "TileArea"
	tileArea.BackgroundTransparency = 1
	tileArea.Size = UDim2.fromOffset(v3, v4)
	tileArea.ZIndex = value or 1
	tileArea.Parent = parent
	local sheet = p.data.sheets[sprite.sheet]
	local cells = {}

	for i = 0, math.ceil(v4 / v2) - 1 do
		for j = 0, math.ceil(v3 / v) - 1 do
			local v5 = math.min(v, v3 - j * v)
			local v6 = math.min(v2, v4 - i * v2)
			local imageLabel = newPiece(tileArea, sheet, 1) -- inferred equivalent call
			imageLabel.Size = UDim2.fromOffset(v5, v6)
			imageLabel.Position = UDim2.fromOffset(j * v, i * v2)
			imageLabel.ImageRectSize = Vector2.new(v5, v6)
			imageLabel.ImageRectOffset = Vector2.new(frame[1], frame[2])
			imageLabel.ImageTransparency = value2 or 0
			table.insert(cells, imageLabel)
		end
	end

	return (setmetatable({ frame = tileArea, cells = cells, sprite = sprite, index = 1 }, class))
end

function class:setFrame(p: number)
	local frames = self.sprite.frames
	local v = (p - 1) % #frames + 1

	if v == self.index then
		return
	end

	self.index = v
	local frame = frames[v]
	local vector2 = Vector2.new(frame[1], frame[2])

	for _, cell in self.cells do
		cell.ImageRectOffset = vector2
	end
end

function class.setTransparency(p, imageTransparency: number)
	for _, cell in p.cells do
		cell.ImageTransparency = imageTransparency
	end
end

return TileStrip