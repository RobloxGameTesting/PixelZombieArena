local Create = require(script.Parent.UI.Create)
local Pool = require(script.Parent.Util.Pool)
local Shapes = require(script.Parent.Shapes)

local v = {}

local Ground = {}
Ground.__index = Ground

function Ground.new(parent, theme)
	local self = setmetatable({}, Ground)
	self.theme = theme
	self.chunks = {}
	self.range = nil
	self.loading = nil
	self.pool = Pool.new(function()
		return Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Parent = parent
		}, {
			Create("UICorner", {}),
			Create("UIStroke", { Enabled = false })
		})
	end)

	return self
end

function Ground:place(p: number, p2: number, p3: number, p4: number, backgroundColor: Color3, p5)
	local v2 = p5 or v
	local v3 = self.pool:acquire()
	v3.Position = UDim2.fromScale(p, p2)
	v3.Size = UDim2.fromOffset(p3, p4)
	v3.Rotation = v2.rotation or 0
	v3.BackgroundColor3 = backgroundColor
	v3.BackgroundTransparency = v2.transparency or 0
	v3.ZIndex = v2.z or 1
	local round = v2.round or (v2.corner or 0) > 0
	local uiCorner = v3.UICorner
	local cornerRadius

	if v2.round then
		cornerRadius = UDim.new(0.5, 0)
	else
		cornerRadius = UDim.new(0, v2.corner or 0)
	end

	uiCorner.CornerRadius = cornerRadius
	local uiStroke = v3.UIStroke
	local color = v2.stroke

	if not color then
		color = if v2.outline then Shapes.OUTLINE else nil
	end

	uiStroke.Enabled = color ~= nil

	if color then
		uiStroke.Color = color
		uiStroke.Thickness = v2.strokeThickness or not v2.outline and 2 or Shapes.LINE
		local lineJoinMode

		if round then
			lineJoinMode = Enum.LineJoinMode.Round
		else
			lineJoinMode = Enum.LineJoinMode.Miter
		end

		uiStroke.LineJoinMode = lineJoinMode
	end

	table.insert(self.loading, v3)
end

function Ground:placeGroup(p: number, p2: number, p3: number, items)
	local v2 = math.cos(p3)
	local v3 = math.sin(p3)
	local v4 = math.deg(p3)

	for _, item in items do
		local clone = table.clone(item.options or v)
		clone.rotation = v4 + (clone.rotation or 0)
		self:place(p + item.x * v2 - item.y * v3, p2 + item.x * v3 + item.y * v2, item.w, item.h, item.color, clone)
	end
end

function Ground:loadChunk(p: number, p2: number)
	self.loading = {}
	self.theme.decorate(self, p, p2, Random.new(p * 73856093 + p2 * 19349663))
	self.chunks[p * 100000 + p2] = { x = p, y = p2, pieces = self.loading }
	self.loading = nil
end

function Ground:update(p: number, p2: number, p3: number, p4: number)
	local chunkSize = self.theme.chunkSize
	local loadMargin = self.theme.loadMargin
	local v2 = math.floor((p - p3 / 2 - loadMargin) / chunkSize)
	local v3 = math.floor((p + p3 / 2 + loadMargin) / chunkSize)
	local v4 = math.floor((p2 - p4 / 2 - loadMargin) / chunkSize)
	local v5 = math.floor((p2 + p4 / 2 + loadMargin) / chunkSize)

	local range = self.range

	if range and range[1] == v2 and range[2] == v3 and range[3] == v4 and range[4] == v5 then
		return
	end

	self.range = { v2, v3, v4, v5 }

	for k, chunk in self.chunks do
		if not (chunk.x < v2 - 1) then
			local x = chunk.x

			if not (v3 + 1 < x or chunk.y < v4 - 1) then
				local y = chunk.y

				if not (v5 + 1 < y) then
					continue
				end
			end
		end

		for _, piece in chunk.pieces do
			self.pool:release(piece)
		end

		self.chunks[k] = nil
	end

	for i = v2, v3 do
		for j = v4, v5 do
			if not self.chunks[i * 100000 + j] then
				self:loadChunk(i, j)
			end
		end
	end
end

return Ground