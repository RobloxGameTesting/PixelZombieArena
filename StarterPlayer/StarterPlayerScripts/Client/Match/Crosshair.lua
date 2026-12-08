local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Create = require(script.Parent.Parent.UI.Create)
local Settings = require(script.Parent.Parent.Settings)
local Pool = require(script.Parent.Parent.Util.Pool)

local udim = UDim2.fromOffset(-100000, -100000)
local udim2 = UDim2.fromOffset(0, 0)

local color = Color3.fromRGB(20, 16, 28)

local color2 = Color3.new(1, 1, 1)

local v = {
	{ 1, 1 },
	{ 1, -1 },
	{ -1, 1 },
	{ -1, -1 }
}
local v2 = {
	{ 1, 0 },
	{ 0, -1 },
	{ 0, 1 },
	{ -1, 0 }
}

local color3 = Color3.fromRGB(255, 64, 64)

local Crosshair = {}
Crosshair.__index = Crosshair
Crosshair.CELL = 1

local function band(p: number) -- 2 equivalent calls inferred from this helper
	local v3 = -math.floor(p / 2)
	return v3, v3 + p - 1
end

local function addRect(list, p: number, p2: number, p3: number, p4: number)
	for i = p3, p4 do
		local v3 = list[i]

		if not v3 then
			v3 = {}
			list[i] = v3
		end

		for j = p, p2 do
			v3[j] = true
		end
	end
end

local function has(rows, p: number, p2: number): boolean -- 1 equivalent call inferred from this helper
	local v3 = rows[p2]
	return v3 ~= nil and v3[p] == true
end

local function drawRows(parent, items, p: number, color4: Color3, zIndex: number)
	for k, item in items do
		local v3 = {}

		for k2 in item do
			table.insert(v3, k2)
		end

		table.sort(v3)
		local v4 = 1

		while v4 <= #v3 do
			local v5 = v3[v4]
			local v6 = v5

			while v3[v4 + 1] == v6 + 1 do
				v4 += 1
				v6 = v3[v4]
			end

			Create("Frame", {
				Position = UDim2.fromOffset(v5 * p, k * p),
				Size = UDim2.fromOffset((v6 - v5 + 1) * p, p),
				BackgroundColor3 = color4,
				BorderSizePixel = 0,
				ZIndex = zIndex,
				Parent = parent
			})

			v4 += 1
		end
	end
end

local function addRing(p, p2: number, p3: number, flag: boolean)
	for i = -p2 - 1, p2 do
		for j = -p2 - 1, p2 do
			local v3 = j + 0.5
			local v4 = i + 0.5
			local v5

			if flag then
				v5 = math.abs(v3) + math.abs(v4)
			else
				v5 = math.sqrt(v3 * v3 + v4 * v4)
			end

			if p2 - p3 <= v5 and v5 < p2 then
				addRect(p, j, j, i, i)
			end
		end
	end
end

local function shapeOf(data)
	local style = data.style
	local v3 = math.max(1, (math.round(16 * data.size)))
	local v4 = math.max(1, (math.round(6 * data.thick)))
	local v5 = math.max(0, (math.round(8 * data.gap)))
	local v6 = math.max(4, (math.round(18 * data.size)))
	local v7 = math.max(1, (math.round(3 * data.thick)))
	local v8, v9 = band(v4) -- inferred equivalent call
	local result = {}
	local function arms()
		for _, dir in {
			{ 1, 0 },
			{ -1, 0 },
			{ 0, 1 },
			{ 0, -1 }
		} do
			local rows = {}

			if dir[2] == 0 then
				local v10

				if dir[1] > 0 then
					v10 = v5
				else
					v10 = -v5 - v3
				end

				addRect(rows, v10, v10 + v3 - 1, v8, v9)
			else
				local v10

				if dir[2] > 0 then
					v10 = v5
				else
					v10 = -v5 - v3
				end

				addRect(rows, v8, v9, v10, v10 + v3 - 1)
			end

			table.insert(result, { rows = rows, dir = dir })
		end
	end
	local function dot(p: number)
		local rows = {}
		local v10, v11 = band(p) -- inferred equivalent call
		addRect(rows, v10, v11, v10, v11)
		table.insert(result, { rows = rows })
	end
	local function ring(flag: boolean)
		local rows = {}
		addRing(rows, v6, v7, flag)
		table.insert(result, { rows = rows })
	end

	if style == 0 or style == 1 or style == 4 then
		arms()
	end

	if style == 1 or style == 5 or style == 6 then
		dot(v4)
	elseif style == 2 then
		dot(math.max(2, (math.round(8 * data.size * data.thick))))
	end

	if style == 3 or style == 4 or style == 7 then
		ring(false)
	elseif style == 6 then
		ring(true)
	end

	if style == 5 then
		local v10 = v5 + v3
		local v11 = math.max(v4 + 1, (math.round(10 * data.size)))

		for _, dir in {
			{ 1, 1 },
			{ -1, 1 },
			{ 1, -1 },
			{ -1, -1 }
		} do
			local v12 = {}
			addRect(v12, v10 - v11, v10 - 1, v10 - v4, v10 - 1)
			addRect(v12, v10 - v4, v10 - 1, v10 - v11, v10 - 1)
			local rows = {}

			for k, v13 in v12 do
				for k2 in v13 do
					if not (dir[1] > 0) then
						k2 = -1 - k2
					end

					local v14

					if dir[2] > 0 then
						v14 = k
					else
						v14 = -1 - k
					end

					addRect(rows, k2, k2, v14, v14)
				end
			end

			table.insert(result, { rows = rows, dir = dir })
		end

		return result
	else
		if style ~= 7 then
			return result
		end

		local v10 = math.max(1, (math.round(6 * data.size)))

		for _, dir in {
			{ 1, 0 },
			{ -1, 0 },
			{ 0, 1 },
			{ 0, -1 }
		} do
			local rows = {}

			if dir[2] == 0 then
				local v11

				if dir[1] > 0 then
					v11 = v6
				else
					v11 = -v6 - v10
				end

				addRect(rows, v11, v11 + v10 - 1, v8, v9)
			else
				local v11

				if dir[2] > 0 then
					v11 = v6
				else
					v11 = -v6 - v10
				end

				addRect(rows, v8, v9, v11, v11 + v10 - 1)
			end

			table.insert(result, { rows = rows, dir = dir })
		end

		return result
	end
end

function Crosshair.new()
	local object = setmetatable({}, Crosshair)
	object.gui = Create("ScreenGui", {
		Name = "Crosshair",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 5,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	})

	object.root = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = object.gui
	})

	object.parts = Create("Frame", {
		Name = "Parts",
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Parent = object.root
	})

	object.moving = {}
	object.spread = 0
	object.shown = false
	object:applyStyle()

	object.settingsConnection = Settings.changed:Connect(function(value)
		if value == nil or typeof(value) == "string" and string.sub(value, 1, 5) == "cross" then
			object:applyStyle()
		end
	end)

	object.hitRoot = Create("Frame", {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = object.root
	})

	object.hitCells = {}
	local hitInner = object.hitInner or 15

	for k, v3 in v do
		for i = 1, 2 do
			local v4 = hitInner + (i - 1) * 4
			local udim3 = UDim2.fromOffset(v3[1] * v4, v3[2] * v4)
			local edge = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = udim3,
				Size = UDim2.fromOffset(10, 10),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = 1,
				Parent = object.hitRoot
			})

			local fill = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = udim3,
				Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = color2,
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = object.hitRoot
			})

			table.insert(object.hitCells, { edge = edge, fill = fill, step = i, corner = k })
		end
	end

	object:placeHit(0)
	object.hitUntil = 0
	object.hitKill = nil
	object.hitFrames = 0
	return object
end

function Crosshair:hit(flag: boolean)
	if not self.shown then
		return
	end

	local now = os.clock()
	local v3 = now < self.hitUntil

	if not v3 and not flag and now < self.hitUntil + 0.06 then
		return
	end

	local v4 = v3 and self.hitKill == true
	local hitKill = flag or v4
	local hitUntil = self.hitUntil
	self.hitUntil = math.max(hitUntil, now + 0.025)

	if hitKill ~= self.hitKill then
		self.hitKill = hitKill
		local v5 = 2

		for _, hitCell in self.hitCells do
			local v6 = hitCell.step <= v5
			hitCell.edge.BackgroundTransparency = v6 and 0 or 1
			hitCell.fill.BackgroundTransparency = v6 and 0 or 1
			local fill = hitCell.fill
			local backgroundColor = if hitKill then color3 else color2
			fill.BackgroundColor3 = backgroundColor
		end
	end

	if not v3 then
		self.hitFrames = 0
	end

	self.hitShown = true
	Pool.show(self.hitRoot, udim2)
end

function Crosshair:kick(p: number)
	self.spread = math.min(14, self.spread + p * 0.45)
end

function Crosshair.hitInnerOf(data)
	local v3 = data.outline == true and 2 or 0
	local v4 = {}
	local v5 = 0

	for _, v6 in shapeOf(data) do
		for k, row in v6.rows do
			for k2 in row do
				local v7 = math.abs(k2 + 0.5)
				local v8 = math.abs(k + 0.5)
				table.insert(v4, { v7, v8 })

				if math.abs(v7 - v8) <= 4 then
					v5 = math.max(v5, (math.min(v7, v8)))
				end
			end
		end
	end

	local v6 = data.style == 5
	local v7 = v3 + 5 + 1
	local function clear(p: number): boolean
		for i = 1, 2 do
			local v8 = p + (i - 1) * 4
			local v9 = v6 and 0 or v8

			for _, v10 in v4 do
				if
					math.abs(v10[1] - v8) < v7 + 0.5 and math.abs(v10[2] - v9) < v7 + 0.5
					or v6 and math.abs(v10[2] - v8) < v7 + 0.5 and math.abs(v10[1] - v9) < v7 + 0.5
				then
					return false
				end
			end
		end

		return true
	end

	if v6 then
		local v8 = math.max(1, (math.round(16 * data.size)))
		local v9 = math.max(1, (math.round(6 * data.thick)))
		v5 = math.max(0, (math.round(8 * data.gap))) + v8 - math.ceil(v9 / 2) - 4
	end

	local v8 = math.max(15, (math.ceil(v5)))

	while v8 < 95 and not clear(v8) do
		v8 += 1
	end

	return v8, v6
end

function Crosshair.draw(parent, p, p2: number, value: number?)
	local zIndex = value or 1
	local result = {}

	for _, v3 in shapeOf(p) do
		if p.outline == true then
			local v4 = {}

			for k, row in v3.rows do
				for k2 in row do
					for i = -2, 2 do
						for j = -2, 2 do
							if not has(v3.rows, k2 + j, k + i) then -- inferred equivalent call
								addRect(v4, k2 + j, k2 + j, k + i, k + i)
							end
						end
					end
				end
			end

			local frame = Create("Frame", {
				Size = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				ZIndex = zIndex,
				Parent = parent
			})

			drawRows(frame, v4, p2, color, zIndex)
			table.insert(result, { frame = frame, dir = v3.dir })
		end

		local frame = Create("Frame", {
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ZIndex = zIndex + 1,
			Parent = parent
		})

		drawRows(frame, v3.rows, p2, p.color, zIndex + 1)
		table.insert(result, { frame = frame, dir = v3.dir })
	end

	return result
end

function Crosshair:applyStyle()
	local cross = Settings.cross()
	local formatted = `{cross.style}:{cross.colorIndex}:{cross.size}:{cross.thick}:{cross.gap}:{cross.outline}`

	if formatted == self.styleKey then
		return
	end

	self.styleKey = formatted
	self.parts:ClearAllChildren()
	self.moving = {}
	local hitInner, hitAxes = Crosshair.hitInnerOf(cross)
	self.hitInner = hitInner
	self.hitAxes = hitAxes
	self.hitFollow = cross.style == 5
	self:placeHit(0)
	self.armOffset = nil

	for _, v3 in Crosshair.draw(self.parts, cross, Crosshair.CELL) do
		if v3.dir then
			table.insert(self.moving, v3)
		end
	end

	self:placeArms()
end

function Crosshair:placeHit(p: number)
	if not self.hitCells then
		return
	end

	for _, hitCell in self.hitCells do
		local v3 = self.hitInner + (hitCell.step - 1) * 4 + p
		local v4 = if self.hitAxes then v2 else v
		local v5 = v4[hitCell.corner]
		local udim3 = UDim2.fromOffset(v5[1] * v3, v5[2] * v3)
		hitCell.edge.Position = udim3
		hitCell.fill.Position = udim3
	end
end

function Crosshair:placeArms()
	local armOffset = math.round(self.spread / Crosshair.CELL) * Crosshair.CELL

	if armOffset == self.armOffset then
		return
	end

	self.armOffset = armOffset

	for _, v3 in self.moving do
		v3.frame.Position = UDim2.fromOffset(v3.dir[1] * armOffset, v3.dir[2] * armOffset)
	end

	if self.hitFollow then
		self:placeHit(armOffset)
	end
end

function Crosshair:update(p: number, shown: boolean, vector2: Vector2?)
	if shown ~= self.shown then
		self.shown = shown

		if shown then
			Pool.show(self.root)
		else
			Pool.hide(self.root)
		end

		UserInputService.MouseIconEnabled = not shown
	end

	if not shown then
		return
	end

	local v3 = vector2 or UserInputService:GetMouseLocation()
	self.root.Position = UDim2.fromOffset(v3.X, v3.Y)

	if self.hitShown then
		self.hitFrames += 1

		if os.clock() >= self.hitUntil and self.hitFrames > 1 then
			self.hitShown = false
			Pool.hide(self.hitRoot, udim)
		end
	end

	if self.spread > 0.05 then
		self.spread *= math.exp(p * -12)

		if self.spread <= 0.05 then
			self.spread = 0
		end

		self:placeArms()
	end
end

function Crosshair.destroy(p)
	UserInputService.MouseIconEnabled = true
	p.settingsConnection:Disconnect()
	p.gui:Destroy()
end

return Crosshair